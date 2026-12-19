-- EpochSniff: encounter-focused data collection for WoW 3.3.5a.
local f = CreateFrame("Frame")
local DEBUG_LIMIT = 10
local debugRemaining = 0
local selftest
local damageSeen = {}
local zone, mapId
local combatStartedAt
local combatIndex = 0
local bossHealth = {}
local selectedBossGUID
local trackedBosses = 0
local MAX_BOSSES = 8

EpochSniffDB = type(EpochSniffDB) == "table" and EpochSniffDB or {}
EpochSniffDB.events = type(EpochSniffDB.events) == "table" and EpochSniffDB.events or {}
EpochSniffDB.raw = type(EpochSniffDB.raw) == "table" and EpochSniffDB.raw or {}
-- Never resume recording/raw/debug automatically after a reload or login.
EpochSniffDB.enabled = false
EpochSniffDB.rawEnabled = false
EpochSniffDB.debug = nil
EpochSniffDB.selftestFrame = nil
EpochSniffDB.selftest = nil

local detailedEvents = {
	SPELL_CAST_START = true, SPELL_CAST_SUCCESS = true, SPELL_CAST_FAILED = true,
	SPELL_AURA_APPLIED = true, SPELL_AURA_REMOVED = true,
	SPELL_AURA_APPLIED_DOSE = true, SPELL_AURA_REMOVED_DOSE = true,
	SPELL_AURA_REFRESH = true, SPELL_SUMMON = true, SPELL_CREATE = true,
	SPELL_INSTAKILL = true,
}
local discoveryEvents = {
	SPELL_DAMAGE = true, SPELL_PERIODIC_DAMAGE = true,
	SPELL_MISSED = true, SPELL_PERIODIC_MISSED = true, RANGE_DAMAGE = true,
	RANGE_MISSED = true,
}

local function cidFromGUID(guid)
	if type(guid) ~= "string" then return 0 end
	local guidType = tonumber(guid:sub(5, 5), 16)
	if guidType ~= 3 and guidType ~= 5 then return 0 end
	return tonumber(guid:sub(8, 12), 16) or 0
end

local function updateZone()
	zone, mapId = GetRealZoneText(), GetCurrentMapAreaID()
end

local function stopRecording()
	EpochSniffDB.enabled = false
	debugRemaining = 0
	combatStartedAt = nil
	bossHealth, trackedBosses = {}, 0
end

local function record(entry)
	entry.t = date("%H:%M:%S")
	entry.elapsed = GetTime() - EpochSniffDB.startedAt
	entry.session = EpochSniffDB.session
	entry.combat = combatIndex
	if combatStartedAt then entry.combatElapsed = GetTime() - combatStartedAt end
	entry.zone, entry.mapId = zone, mapId
	table.insert(EpochSniffDB.events, entry)
end

-- Raw mode: store the complete combat-log payload untouched, one entry per event.
-- args keeps an explicit n because {...} truncates at the first nil in Lua 5.1.
local function recordRaw(...)
	local args = {}
	local n = select("#", ...)
	for i = 1, n do args[i] = select(i, ...) end
	args.n = n
	local entry = {ev = "CLEU", args = args}
	entry.t = date("%H:%M:%S")
	if EpochSniffDB.startedAt then entry.elapsed = GetTime() - EpochSniffDB.startedAt end
	entry.session = EpochSniffDB.session
	entry.zone, entry.mapId = zone, mapId
	table.insert(EpochSniffDB.raw, entry)
end

local function sampleBossHealth(unit)
	if not EpochSniffDB.enabled or not unit or not UnitExists(unit) then return end
	local guid = UnitGUID(unit)
	local cid = cidFromGUID(guid)
	if cid == 0 then return end
	local state = bossHealth[guid]
	if not state then
		if guid ~= selectedBossGUID then
			if not combatStartedAt or not UnitCanAttack("player", unit) then return end
			if UnitClassification(unit) ~= "worldboss" and UnitLevel(unit) ~= -1 then return end
		end
		if trackedBosses >= MAX_BOSSES then return end
		local maximum = UnitHealthMax(unit)
		if not maximum or maximum <= 0 then return end
		state = {name = UnitName(unit), cid = cid}
		bossHealth[guid] = state
		trackedBosses = trackedBosses + 1
	end
	local maximum, health = UnitHealthMax(unit), UnitHealth(unit)
	if not maximum or maximum <= 0 or not health then return end
	local percent = math.max(0, math.min(100, health / maximum * 100))
	local bucket = math.ceil(percent / 5) * 5
	if not state.lowest then
		state.lowest = bucket
		record({ev = "BOSS_HEALTH", dst = state.name, dstGUID = guid, dstCId = state.cid,
			health = health, maxHealth = maximum, hp = percent, initial = true})
	elseif bucket < state.lowest then
		-- Record crossed thresholds once, even if damage skips several buckets.
		local previous = state.lowest
		state.lowest = bucket
		for threshold = previous - 5, bucket, -5 do
			if not EpochSniffDB.enabled then break end
			record({ev = "BOSS_HEALTH", dst = state.name, dstGUID = guid, dstCId = state.cid,
				health = health, maxHealth = maximum, hp = percent, threshold = threshold})
		end
	end
end

local function scanBossTargets()
	sampleBossHealth("target")
	for i = 1, GetNumRaidMembers() do sampleBossHealth("raid" .. i .. "target") end
	for i = 1, GetNumPartyMembers() do sampleBossHealth("party" .. i .. "target") end
end

local function startCombat(alreadyInCombat)
	if combatStartedAt then return end
	combatStartedAt = GetTime()
	combatIndex = combatIndex + 1
	bossHealth, trackedBosses = {}, 0
	record({ev = "COMBAT_START", scope = "player", alreadyInCombat = alreadyInCombat or nil})
	scanBossTargets()
end

local function dumpArgs(...)
	local parts = {}
	for i = 1, math.min(select("#", ...), 24) do
		local v = select(i, ...)
		parts[i] = tostring(v) .. " (" .. type(v) .. ")"
	end
	return table.concat(parts, " | ")
end

local function handleEvent(ev, ...)
	if ev == "PLAYER_ENTERING_WORLD" or ev == "ZONE_CHANGED_NEW_AREA" then
		updateZone()
		return
	end
	if ev == "COMBAT_LOG_EVENT_UNFILTERED" then
		if selftest then
			selftest.n = selftest.n + 1
			if not selftest.first then selftest.first = dumpArgs(...) end
		end
		if debugRemaining > 0 then
			print("[sniff-raw] " .. dumpArgs(...))
			debugRemaining = debugRemaining - 1
		end
		if EpochSniffDB.rawEnabled then
			recordRaw(...)
		end
	end
	if not EpochSniffDB.enabled then return end
	if ev == "PLAYER_REGEN_DISABLED" then
		startCombat(false)
		return
	elseif ev == "PLAYER_REGEN_ENABLED" then
		if combatStartedAt then record({ev = "COMBAT_END", scope = "player"}) end
		combatStartedAt = nil
		bossHealth, trackedBosses = {}, 0
		return
	elseif ev == "UNIT_HEALTH" or ev == "UNIT_MAXHEALTH" then
		sampleBossHealth(...)
		return
	elseif ev == "PLAYER_TARGET_CHANGED" then
		sampleBossHealth("target")
		return
	elseif ev == "UNIT_TARGET" then
		local unit = ...
		if unit then sampleBossHealth(unit .. "target") end
		return
	end
	if ev ~= "COMBAT_LOG_EVENT_UNFILTERED" then
		local msg, sender = ...
		record({ev = ev, msg = msg, src = sender})
		return
	end

	-- Native 3.3.5: timestamp, event, srcGUID/name/flags, dstGUID/name/flags,
	-- spellId/name/school, extras. Also accept servers using the newer layout.
	local timestamp, sub, srcGUID, srcName, srcFlags, dstGUID, dstName, dstFlags,
		spellId, spellName, spellSchool, extra1, extra2, extra3, extra4 = ...
	if type(srcGUID) == "boolean" then
		local hideCaster, srcFlags2, dstFlags2
		timestamp, sub, hideCaster, srcGUID, srcName, srcFlags, srcFlags2, dstGUID, dstName, dstFlags,
			dstFlags2, spellId, spellName, spellSchool, extra1, extra2, extra3, extra4 = ...
	end
	if type(sub) ~= "string" then return end
	local srcCId, dstCId = cidFromGUID(srcGUID), cidFromGUID(dstGUID)
	if sub == "UNIT_DIED" or sub == "UNIT_DESTROYED" then
		record({ev = sub, timestamp = timestamp, dst = dstName, dstGUID = dstGUID, dstCId = dstCId})
		return
	end
	local interaction = sub == "SPELL_INTERRUPT" or sub == "SPELL_DISPEL" or sub == "SPELL_STOLEN"
	if srcCId == 0 and not (interaction and dstCId ~= 0) then return end
	if not detailedEvents[sub] and not discoveryEvents[sub] and not interaction then return end
	if type(spellId) ~= "number" then return end
	if discoveryEvents[sub] then
		-- Discover damage-only mechanics without logging every tick/raid target.
		local key = srcCId .. ":" .. spellId .. ":" .. sub
		if damageSeen[key] then return end
		damageSeen[key] = true
	end
	local entry = {
		ev = sub, timestamp = timestamp, spellId = spellId, spellName = spellName,
		src = srcName, srcGUID = srcGUID, srcCId = srcCId,
		dst = dstName, dstGUID = dstGUID, dstCId = dstCId,
	}
	if sub == "SPELL_AURA_APPLIED_DOSE" or sub == "SPELL_AURA_REMOVED_DOSE" then
		entry.amount = extra2
	elseif interaction then
		entry.extraSpellId, entry.extraSpellName = extra1, extra2
	end
	if discoveryEvents[sub] then entry.sample = true end
	record(entry)
end

for _, event in ipairs({
	"COMBAT_LOG_EVENT_UNFILTERED", "CHAT_MSG_MONSTER_YELL", "CHAT_MSG_MONSTER_EMOTE",
	"CHAT_MSG_RAID_BOSS_EMOTE", "PLAYER_ENTERING_WORLD", "ZONE_CHANGED_NEW_AREA",
	"PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED", "UNIT_HEALTH", "UNIT_MAXHEALTH",
	"PLAYER_TARGET_CHANGED", "UNIT_TARGET",
}) do
	f:RegisterEvent(event)
end

f:SetScript("OnEvent", function(_, ev, ...)
	local ok, err = pcall(handleEvent, ev, ...)
	if not ok then
		EpochSniffDB.errors = (EpochSniffDB.errors or 0) + 1
		EpochSniffDB.lastError = tostring(err)
		EpochSniffDB.lastErrorArgs = ev .. " :: " .. dumpArgs(...)
		stopRecording()
		EpochSniffDB.rawEnabled = false
		selftest = nil
		print("EpochSniff: recording stopped after error: " .. tostring(err))
	end
end)

local function count()
	print(("EpochSniff: %d events recorded (enabled=%s), %d raw combat-log entries (raw=%s)"):format(#EpochSniffDB.events, tostring(EpochSniffDB.enabled), #EpochSniffDB.raw, tostring(EpochSniffDB.rawEnabled)))
end

local function rawOn()
	if EpochSniffDB.rawEnabled then
		print("EpochSniff: raw mode already on")
		return
	end
	if not EpochSniffDB.enabled then
		-- Raw mode works standalone; give it its own session clock if normal recording is off.
		EpochSniffDB.session = (EpochSniffDB.session or 0) + 1
		EpochSniffDB.startedAt = GetTime()
	end
	updateZone()
	EpochSniffDB.rawEnabled = true
	print("EpochSniff: raw combat log ON (every event, unfiltered); /sniff raw off to stop")
end

SlashCmdList["EPOCHSNIFF"] = function(msg)
	msg = (msg or ""):lower():match("^%s*(.-)%s*$")
	if msg == "on" or msg == "on noraw" then
		if EpochSniffDB.enabled then
			print("EpochSniff: already recording")
		else
			updateZone()
			damageSeen = {}
			EpochSniffDB.session = (EpochSniffDB.session or 0) + 1
			EpochSniffDB.startedAt = GetTime()
			EpochSniffDB.enabled = true
			combatIndex = 0
			bossHealth, trackedBosses = {}, 0
			if UnitAffectingCombat("player") then startCombat(true) end
			-- Raw combat log is on by default; "on noraw" opts out.
			EpochSniffDB.rawEnabled = msg ~= "on noraw"
			if EpochSniffDB.rawEnabled then
				print("EpochSniff: recording ON with raw combat log; /sniff off after the encounter")
			else
				print("EpochSniff: recording ON (raw off); /sniff off after the encounter")
			end
		end
	elseif msg == "boss" then
		local guid = UnitGUID("target")
		if cidFromGUID(guid) == 0 or not UnitCanAttack("player", "target") then
			print("EpochSniff: target a hostile boss first")
		else
			selectedBossGUID = guid
			sampleBossHealth("target")
			print("EpochSniff: health tracking selected for " .. tostring(UnitName("target")))
		end
	elseif msg == "off" then
		stopRecording()
		EpochSniffDB.rawEnabled = false
		print("EpochSniff: recording OFF (raw also off)")
	elseif msg == "raw on" then
		rawOn()
	elseif msg == "raw off" then
		EpochSniffDB.rawEnabled = false
		print("EpochSniff: raw combat log OFF")
	elseif msg == "clear" then
		stopRecording()
		EpochSniffDB.rawEnabled = false
		EpochSniffDB.events = {}
		EpochSniffDB.raw = {}
		EpochSniffDB.errors, EpochSniffDB.lastError, EpochSniffDB.lastErrorArgs = nil, nil, nil
		selftest, damageSeen = nil, {}
		selectedBossGUID = nil
		print("EpochSniff: cleared; recording and raw OFF")
	elseif msg == "count" then
		count()
		if EpochSniffDB.lastError then print("EpochSniff last error: " .. EpochSniffDB.lastError) end
	elseif msg == "debug" then
		debugRemaining = debugRemaining > 0 and 0 or DEBUG_LIMIT
		print("EpochSniff: raw debug limited to the next " .. debugRemaining .. " events")
	elseif msg == "dump" then
		local evs = EpochSniffDB.events
		for i = #evs, math.max(1, #evs - 19), -1 do
			local e = evs[i]
			print(("%s %s id=%s %s src=%s dst=%s"):format(tostring(e.t), tostring(e.ev), tostring(e.spellId), tostring(e.spellName or e.msg or ""), tostring(e.src), tostring(e.dst)))
		end
	elseif msg == "test" then
		selftest = {n = 0}
		print("EpochSniff: attack/cast once, then /sniff testresult")
	elseif msg == "testresult" then
		if selftest then
			print(("EpochSniff: %d events received; first: %s"):format(selftest.n, tostring(selftest.first)))
			selftest = nil
		else
			print("EpochSniff: run /sniff test first")
		end
	elseif msg == "copy" or msg == "" then
		count()
		print("EpochSniff: /sniff off, /reload, then copy WTF/Account/<ACCOUNT>/SavedVariables/EpochSniff.lua")
	else
		print("EpochSniff: /sniff on [noraw]|off|raw on|raw off|boss|clear|count|copy|debug|dump|test|testresult")
	end
end
SLASH_EPOCHSNIFF1 = "/sniff"

print("EpochSniff: recording OFF; /sniff on before a pull (raw combat log included unless \"on noraw\"). No event limit; export and /sniff clear regularly.")

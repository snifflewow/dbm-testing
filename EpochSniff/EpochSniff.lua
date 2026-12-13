-- EpochSniff: records combat-log spell events and monster yells/emotes into
-- EpochSniffDB (SavedVariables). After a fight, /reload and copy
-- WTF/Account/<ACCOUNT>/SavedVariables/EpochSniff.lua — it is plain Lua.
-- Slash commands: /sniff on|off|clear|count|copy

local f = CreateFrame("Frame")

EpochSniffDB = EpochSniffDB or {events = {}, enabled = false} -- default OFF; /sniff on before a pull

local function cidFromGUID(guid)
	if type(guid) ~= "string" then return 0 end
	return tonumber(guid:sub(8, 12), 16) or 0
end

local function record(entry)
	entry.t = date("%H:%M:%S")
	tinsert(EpochSniffDB.events, entry)
end

f:RegisterEvent("COMBAT_LOG_EVENT_UNFILTERED")
f:RegisterEvent("CHAT_MSG_MONSTER_YELL")
f:RegisterEvent("CHAT_MSG_MONSTER_EMOTE")
f:RegisterEvent("CHAT_MSG_RAID_BOSS_EMOTE")
-- NOTE: no standalone UNIT_DIED registration — on 3.3.5a UNIT_DIED only exists inside
-- the combat log, where its payload has no spellId (destGUID is arg 8, destName arg 9).

local function handleEvent(ev, ...)
	if not EpochSniffDB.enabled then return end
	if ev == "COMBAT_LOG_EVENT_UNFILTERED" then
		-- 3.3.5a payload: timestamp, subEvent, hideCaster, srcGUID, srcName, srcFlags, srcFlags2,
		-- dstGUID, dstName, dstFlags, dstFlags2, spellId, spellName, spellSchool, ...
		local _, sub, _, srcGUID, srcName, _, _, dstGUID, dstName, _, _, spellId, spellName = ...
		if type(sub) ~= "string" then return end
		if sub == "UNIT_DIED" then
			record({ev = sub, dst = dstName, dstCId = cidFromGUID(dstGUID), zone = GetRealZoneText(), mapId = GetCurrentMapAreaID()})
		elseif sub:find("^SPELL_") or sub:find("^RANGE_") or sub:find("^SWING_") then
			record({
				ev = sub,
				spellId = spellId,
				spellName = spellName,
				src = srcName,
				srcCId = cidFromGUID(srcGUID),
				dst = dstName,
				dstCId = cidFromGUID(dstGUID),
				zone = GetRealZoneText(),
				mapId = GetCurrentMapAreaID(),
			})
		end
	else -- yells / emotes
		local msg, sender = ...
		record({ev = ev, msg = msg, src = sender, zone = GetRealZoneText(), mapId = GetCurrentMapAreaID()})
	end
end

local function dumpArgs(...)
	local n = select("#", ...)
	local parts = {}
	for i = 1, n do
		local v = select(i, ...)
		parts[i] = tostring(v) .. " (" .. type(v) .. ")"
	end
	return table.concat(parts, " | ")
end

f:SetScript("OnEvent", function(_, ev, ...)
	if EpochSniffDB.debug and ev == "COMBAT_LOG_EVENT_UNFILTERED" then
		-- raw payload dump: timestamp|subEvent|... in event order
		print(("[sniff-raw] %s :: %s"):format(tostring(select(2, ...)), dumpArgs(...)))
	end
	local ok, err = pcall(handleEvent, ev, ...)
	if not ok then
		EpochSniffDB.errors = (EpochSniffDB.errors or 0) + 1
		EpochSniffDB.lastError = tostring(err)
		-- keep the offending raw args in the export so we can see exactly what broke it
		EpochSniffDB.lastErrorArgs = ev .. " :: " .. dumpArgs(...)
		print("EpochSniff error #" .. EpochSniffDB.errors .. ": " .. tostring(err))
	end
end)

local function count()
	print(("EpochSniff: %d events recorded (enabled=%s)"):format(#EpochSniffDB.events, tostring(EpochSniffDB.enabled)))
end

SlashCmdList["EPOCHSNIFF"] = function(msg)
	msg = (msg or ""):lower():trim()
	if msg == "on" then
		EpochSniffDB.enabled = true
		print("EpochSniff: recording ON")
	elseif msg == "off" then
		EpochSniffDB.enabled = false
		print("EpochSniff: recording OFF")
	elseif msg == "clear" then
		EpochSniffDB.events = {}
		EpochSniffDB.errors = nil
		EpochSniffDB.lastError = nil
		EpochSniffDB.lastErrorArgs = nil
		if EpochSniffDB.selftestFrame then
			EpochSniffDB.selftestFrame:UnregisterAllEvents()
			EpochSniffDB.selftestFrame = nil
		end
		EpochSniffDB.selftest = nil
		print("EpochSniff: cleared (events, errors, selftest)")
	elseif msg == "count" then
		count()
		if EpochSniffDB.errors then
			print(("EpochSniff: %d errors, last: %s"):format(EpochSniffDB.errors, tostring(EpochSniffDB.lastError)))
			print("args: " .. tostring(EpochSniffDB.lastErrorArgs))
		end
	elseif msg == "debug" then
		EpochSniffDB.debug = not EpochSniffDB.debug
		print("EpochSniff: debug " .. (EpochSniffDB.debug and "ON (raw combat-log payloads to chat)" or "OFF"))
	elseif msg == "dump" then
		-- print all recorded events to chat, newest first, compact one-liners
		local evs = EpochSniffDB.events
		print(("EpochSniff: dumping %d events (newest first)"):format(#evs))
		for i = #evs, math.max(1, #evs - 200), -1 do
			local e = evs[i]
			if e.spellId then
				print(("%s %s id=%s %s src=%s(%s) dst=%s(%s)"):format(tostring(e.t), tostring(e.ev), tostring(e.spellId), tostring(e.spellName), tostring(e.src), tostring(e.srcCId), tostring(e.dst), tostring(e.dstCId)))
			else
				print(("%s %s %s src=%s dst=%s(%s)"):format(tostring(e.t), tostring(e.ev), tostring(e.msg), tostring(e.src), tostring(e.dst), tostring(e.dstCId)))
			end
		end
	elseif msg == "test" then
		-- self-test: does the combat-log event stream deliver anything at all?
		-- attack anything (or cast a spell) once after running this
		EpochSniffDB.selftest = {n = 0, first = nil}
		local tf = CreateFrame("Frame")
		tf:RegisterEvent("COMBAT_LOG_EVENT_UNFILTERED")
		tf:SetScript("OnEvent", function(_, _, sub, ...)
			local s = EpochSniffDB.selftest
			s.n = s.n + 1
			if not s.first then
				s.first = tostring(sub) .. " :: " .. dumpArgs(...)
			end
		end)
		print("EpochSniff selftest: attack or cast something once, then /sniff testresult")
		EpochSniffDB.selftestFrame = tf -- keep reference so it isn't GC'd
	elseif msg == "testresult" then
		local s = EpochSniffDB.selftest
		if not s then
			print("EpochSniff: no selftest running — run /sniff test first")
		else
			print(("EpochSniff selftest: %d combat-log events received; first: %s"):format(s.n, tostring(s.first)))
			if s.n == 0 then
				print("EpochSniff: COMBAT_LOG_EVENT_UNFILTERED is NOT firing — server/client issue, not addon")
			end
		end
	elseif msg == "copy" or msg == "" then
		count()
		print("EpochSniff: /reload, then copy WTF/Account/<ACCOUNT>/SavedVariables/EpochSniff.lua")
	end
end
SLASH_EPOCHSNIFF1 = "/sniff"

-- auto-print map id once on login so the toc X-DBM-Mod-MapID can be set
local login = CreateFrame("Frame")
login:RegisterEvent("PLAYER_ENTERING_WORLD")
login:SetScript("OnEvent", function()
	print(("EpochSniff: zone=%s mapId=%s — set X-DBM-Mod-MapID in the DBM toc to this number if different"):format(GetRealZoneText(), tostring(GetCurrentMapAreaID())))
	if not EpochSniffDB.enabled then
		print("EpochSniff: recording is OFF — /sniff on before a boss pull, /sniff off after")
	end
	print("EpochSniff: /sniff test to verify the combat log delivers events on this server")
	login:UnregisterAllEvents()
end)

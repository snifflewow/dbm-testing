-- EpochSniff: records combat-log spell events and monster yells/emotes into
-- EpochSniffDB (SavedVariables). After a fight, /reload and copy
-- WTF/Account/<ACCOUNT>/SavedVariables/EpochSniff.lua — it is plain Lua.
-- Slash commands: /sniff on|off|clear|count|copy

local f = CreateFrame("Frame")

EpochSniffDB = EpochSniffDB or {events = {}, enabled = false} -- default OFF; /sniff on before a pull

local function cidFromGUID(guid)
	return guid and tonumber(guid:sub(8, 12), 16) or 0
end

local function nameFromGUID(guid)
	if not guid then return end
	local t = {strsplit("-", guid)}
	-- player GUIDs have no creature id; just return the raw guid
	return t[1]
end

local function record(entry)
	entry.t = date("%H:%M:%S")
	tinsert(EpochSniffDB.events, entry)
end

f:RegisterEvent("COMBAT_LOG_EVENT_UNFILTERED")
f:RegisterEvent("CHAT_MSG_MONSTER_YELL")
f:RegisterEvent("CHAT_MSG_MONSTER_EMOTE")
f:RegisterEvent("CHAT_MSG_RAID_BOSS_EMOTE")
f:RegisterEvent("UNIT_DIED")

local function handleEvent(ev, ...)
	if not EpochSniffDB.enabled then return end
	if ev == "COMBAT_LOG_EVENT_UNFILTERED" then
		-- 3.3.5a payload: timestamp, subEvent, hideCaster, srcGUID, srcName, srcFlags, srcFlags2,
		-- dstGUID, dstName, dstFlags, dstFlags2, spellId, spellName, spellSchool, ...
		local _, sub, _, srcGUID, srcName, _, _, dstGUID, dstName, _, _, spellId, spellName = ...
		if type(sub) == "string" and (sub:find("^SPELL_") or sub:find("^RANGE_") or sub:find("^SWING_")) then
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
	elseif ev == "UNIT_DIED" then
		-- UNIT_DIED is also delivered via COMBAT_LOG_EVENT_UNFILTERED; this standalone
		-- registration is a fallback for clients that only fire it as a unit event.
		local _, _, _, guid, name = ...
		record({ev = "UNIT_DIED", dst = name, dstCId = cidFromGUID(guid), zone = GetRealZoneText(), mapId = GetCurrentMapAreaID()})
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
		print("EpochSniff: cleared")
	elseif msg == "count" then
		count()
		if EpochSniffDB.errors then
			print(("EpochSniff: %d errors, last: %s"):format(EpochSniffDB.errors, tostring(EpochSniffDB.lastError)))
			print("args: " .. tostring(EpochSniffDB.lastErrorArgs))
		end
	elseif msg == "debug" then
		EpochSniffDB.debug = not EpochSniffDB.debug
		print("EpochSniff: debug " .. (EpochSniffDB.debug and "ON (raw combat-log payloads to chat)" or "OFF"))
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
	login:UnregisterAllEvents()
end)

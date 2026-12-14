# DBM-MoltenCore — Epoch encounter data how-to

This addon targets **Project Epoch (Reborn)**, not stock Classic. Vanilla spell/NPC IDs
are only a starting point — Epoch removes and adds abilities (e.g. Sulfuron is gone,
Moltara and Magmaw are new). Everything boss-specific must be collected from the live
server and written into the files here.

## 1. Collect the data in-game (3.3.5a client)

### Map ID (do this once, inside Molten Core)
```lua
/run print(GetCurrentMapAreaID(), GetRealZoneText())
```
Put the number into `X-DBM-Mod-MapID` in `DBM-MoltenCore.toc` if it is not `409`.
`X-DBM-Mod-LoadZone: Molten Core` is already set as the name-based fallback.

### Boss / add creature IDs
Target the mob, then:
```lua
/run print(UnitName("target"), UnitGUID("target"))
-- creature entry = 6th dash-separated field of the GUID:
/run print((select(6, strsplit("-", UnitGUID("target")))))
```
Use the boss entry in `mod:SetCreatureID(...)`, add entries in `UNIT_DIED`/`GetCIDFromGUID` checks.

### Spell IDs, names, targets, yells — combat log
Enable the combat log file:
```
/combatlog
```
Fight the boss, then read `WTF\Logs\WoWCombatLog.txt`. Every line with
`SPELL_CAST_START`, `SPELL_AURA_APPLIED`, etc. contains the spellId and spellName you
need for `mod:RegisterEventsInCombat(...)` and the `New*` constructors.

Or print casts live to chat with a one-liner:
```lua
/run local f=CreateFrame("Frame") f:RegisterEvent("COMBAT_LOG_EVENT_UNFILTERED") f:SetScript("OnEvent",function(_,_,sub,_,src,_,_,dst,_,_,_,id,name) if sub:find("^SPELL_") then print(sub,id,name,src,"->",dst) end end)
```
Monster yells/emotes arrive as chat events; with `/combatlog` on they also land in the
log file. Hook them to copy the exact text (used for phase triggers like Onyxia's):
```lua
/run local f=CreateFrame("Frame") f:RegisterEvent("CHAT_MSG_MONSTER_YELL") f:RegisterEvent("CHAT_MSG_MONSTER_EMOTE") f:SetScript("OnEvent",function(_,e,msg) print(e,msg) end)
```

### Encounter-focused helper addon (already in this repo)
`EpochSniff/` at the repo root is a ready-made collector. Copy the folder into
`Interface/AddOns/`, run `/sniff on` just before the pull, fight the boss, then:
```
/sniff off        -- stop recording
/reload
```
Copy `WTF/Account/<ACCOUNT>/SavedVariables/EpochSniff.lua` (plain Lua) and paste it here.
It records NPC casts, aura changes/stacks, summons, interrupts/dispels against NPCs,
deaths and monster yells/emotes, with precise timing, spell IDs, GUIDs and creature
IDs. Damage/miss events are sampled once per spell/event/NPC type per session;
player attacks, healing and melee swings are excluded. Recording stops at 20,000
events and always starts off after reload. Export and clear between attempts.
See `EpochSniff/README.md` for filtering details and commands.

### Timings and health thresholds
Watch the chat/log timestamps: first cast delay and repeat interval go into
`NewCDTimer`/`NewTimer` first values. Phase changes by health are done with
`UNIT_HEALTH` + `GetUnitCreatureId` (see `BaronGeddon.lua` / `Golemagg.lua` for the
2% / 10% pattern) — note the percentage from in-game observation.

## 2. Write the data into the mod

| Data | Where it goes |
|---|---|
| New boss file | new `<Boss>.lua`, added to `DBM-MoltenCore.toc` (backslash-free, flat list) |
| Boss removed | delete the `.lua`, remove its line from the `.toc` |
| Creature ID | `mod:SetCreatureID(<id>)` |
| Spell IDs | `mod:RegisterEventsInCombat("SPELL_CAST_START 123 ...", ...)` and the `*_ID` locals at the top |
| Announcements / timers / yells / icons | `mod:NewSpecialWarning*`, `NewCDTimer`, `NewYell`, `AddSetIconOption(...)` — copy the pattern from `Onyxia.lua` / `Volchan.lua` |
| Display text | a `DBM:GetModLocalization("<ModName>")` block in `localization.en.lua`; mod name must match `DBM:NewMod("<ModName>", ...)` exactly |
| Phase yells | `CHAT_MSG_MONSTER_YELL` handler + `L.Yell*` strings, like `Onyxia.lua` |
| Sounds | `:Play("key")` — key must exist as `DBM-VPVEM/<key>.ogg` (e.g. `runout`, `watchfeet`, `trannow`, `pushbackincoming`, `bigmobsoon`) |

Rules that bite (see root `AGENTS.md`):
- Mod names are global and must be unique across **all** addons (`DBM:NewMod` errors on dupes).
- Every new file must be listed in the `.toc` or the client never loads it.
- Unknown localization keys fall back to the key name in-game — visible, not an error.
- Code cannot run outside the game; only syntax-check locally.

### Worked example: add a Geddon ability that fires 30 s after his yell

Say Epoch adds a yell, and 30 s later Geddon casts a new AoE (spell ID `99999` from
EpochSniff). In `DBM-MoltenCore/BaronGeddon.lua`:

```lua
-- top, with the other IDs
local NEW_AOE_ID = 99999
local YELL_TO_AOE_DELAY = 30

-- after RegisterEventsInCombat, add the yell + the new spell to the event list:
mod:RegisterEventsInCombat(
	"SPELL_CAST_START 20475 19695 19659 99999",   -- add 99999
	...
	"CHAT_MSG_MONSTER_YELL"
)

-- with the other announcements/timers
local warnNewAoE   = mod:NewSpecialWarningSpell(NEW_AOE_ID, nil, nil, nil, 3, 2)
local timerNewAoE  = mod:NewTimer(YELL_TO_AOE_DELAY, L.TimerNewAoE, nil, nil, nil, 3)

-- handler: yell starts the countdown, the cast shows the warning
function mod:CHAT_MSG_MONSTER_YELL(msg)
	if msg:find(L.YellNewAoE) then          -- exact text from EpochSniff
		self:SendSync("YellNewAoE")          -- let other DBM users see it too
		timerNewAoE:Start()
	end
end

function mod:SPELL_CAST_START(args)
	if args.spellId == NEW_AOE_ID then
		warnNewAoE:Show()
		warnNewAoE:Play("watchfeet")
		timerNewAoE:Stop()
	end
	-- ...existing branches...
end

function mod:OnSync(msg)
	if not self:IsInCombat() then return end
	if msg == "YellNewAoE" and not timerNewAoE:IsStarted() then
		timerNewAoE:Start()
	end
end
```

And in `localization.en.lua`, inside the `BaronGeddon` block:

```lua
L:SetWarningLocalization({ ..., WarnNewAoE = "New AoE incoming" })
L:SetTimerLocalization({  ..., TimerNewAoE = "New AoE" })
L:SetMiscLocalization({   ..., YellNewAoE = "<exact yell text>" })
```

Key APIs (all on the mod object): `mod:ScheduleMethod(30, "FuncName", args)` /
`mod:UnscheduleMethod("FuncName")` for one-shot delayed calls, `mod:NewTimer(...)` for a
visible bar, `self:SendSync("tag", ...)` + `mod:OnSync` for raid-wide triggers (see
`Onyxia.lua`), `timer:IsStarted()` to avoid double-starting. Cancel timers in
`mod:OnCombatEnd` if the fight can reset.

### Worked example: Geddon summons adds on a fixed timer

Say Epoch makes Geddon summon adds 45 s into the fight and every 45 s after (spell ID
`88888` from EpochSniff). Add to `BaronGeddon.lua`:

```lua
local SUMMON_ADDS_ID = 88888
local ADDS_TIMER = 45

-- event list gains the summon spell:
mod:RegisterEventsInCombat(
	"SPELL_CAST_START 20475 19695 19659 88888",
	"SPELL_SUMMON 88888",          -- optional: also catches the actual spawn
	...
)

-- announcements/timers
local warnAdds      = mod:NewSpecialWarningAdds(SUMMON_ADDS_ID, nil, nil, nil, 2, 2) -- "Adds incoming - switch target"
local timerAdds     = mod:NewAddsTimer(ADDS_TIMER, SUMMON_ADDS_ID, nil, nil, nil, 2) -- bar that counts down to the adds
-- variant: NewCDTimer(ADDS_TIMER, SUMMON_ADDS_ID, ...) if it repeats on a cooldown,
--          NewTimer(ADDS_TIMER, L.TimerAdds, ...) for a one-shot bar with custom text.

-- start it with the other openers
function mod:OnCombatStart()
	timerBomb:Start(BOMB_CD)
	timerInferno:Start(INFERNO_CD)
	timerIgnite:Start(IGNITE_CD)
	timerAdds:Start()              -- first adds at 45 s
end

function mod:SPELL_CAST_START(args)
	if args.spellId == SUMMON_ADDS_ID then
		warnAdds:Show()
		warnAdds:Play("bigmob")    -- exists in DBM-VPVEM
		timerAdds:Start()          -- restart the 45 s cycle on every summon
	end
	-- ...existing branches...
end

-- if the adds can also spawn without the cast (e.g. at a health threshold),
-- restart/announce there too, same pattern as UNIT_HEALTH below.
```

Localization: add `TimerAdds = "Adds"` to `SetTimerLocalization` in the `BaronGeddon`
block (the `NewSpecialWarningAdds` text is automatic). If the timer should only appear
for one role, pass e.g. `"Tank"` as the 2nd arg of `NewSpecialWarningAdds`.

### Adding a whole new boss

1. `DBM-MoltenCore.toc`: add `<Boss>.lua` to the file list (flat, after `localization.en.lua`).
2. New `<Boss>.lua`: copy `Moltara.lua` as the skeleton, set `DBM:NewMod("<Boss>", "DBM-MoltenCore")`
   and `mod:SetCreatureID(<sniffed id>)`.
3. `localization.en.lua`: add a `DBM:GetModLocalization("<Boss>")` block — the mod name
   string must match `NewMod` exactly.
4. Syntax check (below), then in-game: enter the zone, `/dbm` → find the boss in the
   list, pull, and watch for errors in chat.

## 3. Verify locally (no game needed)

```sh
# syntax-check the whole repo (Lua 5.1; luac -p is broken on some boxes, use loadfile)
lua -e 'for f in io.popen("find . -name \"*.lua\""):lines() do assert(loadfile(f), f) end print("all OK")'
```

## 4. Checklist for the Epoch-specific bosses

- [x] Confirm in-game map ID: 409 works (addon activates on entering MC)
- [x] Sulfuron: deleted (`Sulfuron.lua` removed, toc + localization updated)
- [x] All bosses except BaronGeddon stubbed to placeholders (creature IDs kept)
- [ ] Moltara / Magmaw: fill from sniffed data (creature ID, spell IDs, yells, timings)
- [ ] Re-check the other stubbed bosses against the log when data arrives
- [ ] `lua` syntax check passes on all files
- [ ] In-game smoke test: `/dbm test` (core test mod) then pull each boss and watch bars/announces

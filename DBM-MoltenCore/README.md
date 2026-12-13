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

### Sniff-everything helper addon (already in this repo)
`EpochSniff/` at the repo root is a ready-made collector. Copy the folder into
`Interface/AddOns/`, log in once (it prints `zone=... mapId=...` on entering world),
fight the boss, then:
```
/sniff off        -- stop recording
/reload
```
Copy `WTF/Account/<ACCOUNT>/SavedVariables/EpochSniff.lua` (plain Lua) and paste it here.
It records every `SPELL_*`/`SWING_`/`RANGE_` combat-log event with spellId, spellName,
source/target names **and creature IDs**, plus `UNIT_DIED`, monster yells/emotes —
each row tagged with zone and mapId. Commands: `/sniff on|off|clear|count`.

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

## 3. Verify locally (no game needed)

```sh
# syntax-check the whole repo (Lua 5.1; luac -p is broken on some boxes, use loadfile)
lua -e 'for f in io.popen("find . -name \"*.lua\""):lines() do assert(loadfile(f), f) end print("all OK")'
```

## 4. Checklist for the Epoch-specific bosses

- [ ] Confirm in-game map ID; update `X-DBM-Mod-MapID` if needed
- [x] Sulfuron: deleted (`Sulfuron.lua` removed, toc + localization updated)
- [ ] Moltara: fill `Moltara.lua` + localization block from sniffed data
- [ ] Magmaw: fill `Magmaw.lua` + localization block from sniffed data
- [ ] Moltara: creature ID, spell IDs, yells, timings, thresholds → `Moltara.lua` + localization
- [ ] Magmaw: same → `Magmaw.lua` + localization
- [ ] Re-check the other 9 bosses against the log: changed/removed/added spell IDs, changed CDs
- [ ] `lua` syntax check passes on all files
- [ ] In-game smoke test: `/dbm test` (core test mod) then pull each boss and watch bars/announces

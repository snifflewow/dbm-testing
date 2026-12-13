# EpochSniff

Dev-only addon that records combat-log spell events and monster yells/emotes to a
SavedVariables file, so boss data for DBM mods (spell IDs, creature IDs, timers,
phase yells) can be collected from the live Project Epoch server and pasted into the
mod files. **Not needed in-game for DBM itself — install it only while sniffing.**

## Install

Copy this folder into the client's `Interface/AddOns/` so the layout is:

```
Interface/AddOns/EpochSniff/EpochSniff.toc
Interface/AddOns/EpochSniff/EpochSniff.lua
Interface/AddOns/EpochSniff/README.md   (ignored by the game)
```

Restart the client (not just `/reload`) when adding a new addon.

## Usage

1. Log in. On entering the world it prints `zone=... mapId=...` — if you are inside
   an instance whose map ID differs from the DBM toc's `X-DBM-Mod-MapID`, update the
   toc with the printed number.
2. Recording is **off by default**. Right before the pull:
   ```
   /sniff on
   ```
   Fight the boss/encounter you want data for.
3. When done:
   ```
   /sniff off
   /reload
   ```
4. Copy `WTF/Account/<ACCOUNT>/SavedVariables/EpochSniff.lua` — it is plain Lua —
   and paste it to whoever is writing the DBM mod (or open an issue/PR with it).

Slash commands: `/sniff on | off | clear | count | debug | dump | test | testresult`
(default state is **off**; the login message reminds you).

- `/sniff debug` prints every raw `COMBAT_LOG_EVENT_UNFILTERED` payload to chat —
  spammy, use briefly to diagnose an error. Errors are also counted and the offending
  raw payload kept in `EpochSniffDB.lastErrorArgs` (survives into the export);
  `/sniff count` prints both.
- `/sniff dump` prints the last ~200 recorded events to chat (newest first) — handy
  for checking in-game without relogging.
- `/sniff test` starts a self-test: attack/cast once, then `/sniff testresult` shows
  how many combat-log events the client actually delivered. If that is 0, the
  combat-log event stream itself is broken server/client-side and no addon can
  sniff — compare with `/combatlog` file output to confirm.

## What gets recorded

Each row in `EpochSniffDB.events` is a table with a timestamp `t` plus:

| field | meaning |
|---|---|
| `ev` | combat-log sub-event (`SPELL_CAST_START`, `SPELL_AURA_APPLIED`, `UNIT_DIED`, ...) or `CHAT_MSG_MONSTER_YELL` / `CHAT_MSG_MONSTER_EMOTE` / `CHAT_MSG_RAID_BOSS_EMOTE` |
| `spellId`, `spellName` | spell event IDs/names (nil for `UNIT_DIED`) |
| `src`, `srcCId` | source name and creature ID parsed from its GUID |
| `dst`, `dstCId` | target name and creature ID (0 for players) |
| `msg` | yell/emote text (chat events only) |
| `zone`, `mapId` | zone name and map ID where it happened |

Only `SPELL_*`, `RANGE_*`, `SWING_*` and `UNIT_DIED` are kept from the combat log;
damage/heal spam is ignored.

## Notes

- Creature IDs use the same GUID parsing as DBM-Core (`guid:sub(8,12)` hex), so the
  numbers drop straight into `mod:SetCreatureID(...)`.
- `/sniff clear` wipes the buffer mid-session; data only persists after `/reload` or
  logout writes the SavedVariables file.
- The addon has no dependencies and does not touch DBM. Delete the folder after
  sniffing if you don't want it active.

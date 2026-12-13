# AGENTS.md — DBM (Epoch, WoW 3.3.5a addon)

Deadly Boss Mods fork for WoW Classic Era/Epoch (`## Interface: 30300`). Pure Lua; there is **no build, no test suite, no CI, no package manager**. The game client loads each top-level directory as one addon via its `.toc` manifest.

## Layout — one directory = one addon

| Dir | Role |
|---|---|
| `DBM-Core/` | Core engine + bundled libs (`Libs/Ace3`, LibStub, LibRangeCheck, etc.), sounds, textures. Hard dependency of everything else. |
| `DBM-StatusBarTimers/` | `DBT` bar-timer library. `## Dependencies: DBM-StatusBarTimers` in Core's toc — must stay loadable. |
| `DBM-GUI/` | Options GUI (`Dependencies: DBM-Core`, LoadOnDemand). |
| `DBM-Azeroth/`, `DBM-Onyxia/`, `DBM-Party-Classic/`, `DBM-MoltenCore/` | Boss mods. `LoadOnDemand: 1`, `RequiredDeps: DBM-Core`, `X-DBM-Mod*` toc metadata (map id, sort, name). Boss files live in subdirs named by dungeon. |
| `DBM-VPVEM/` | Voice pack: only `.ogg` files + toc (`X-DBM-Voice: 1`). No code. |
| `EpochSniff/` | Dev-only data collector (see `DBM-MoltenCore/README.md`): logs combat-log spells + monster yells to `EpochSniffDB`, `/sniff` to control. Not needed in-game for DBM itself. |

## Rules that are easy to miss

- **Every new/changed file must be listed in its addon's `.toc`**, or the client will not load it. `.toc` file lists use backslashes and are load-order sensitive: in `DBM-Core.toc`, `modules\Modules.lua` and the "Pre-core modules" load *before* `DBM-Core.lua`; localization files load before the code that reads them.
- **Boss mod skeleton** (see `DBM-Onyxia/Onyxia.lua`): `local mod = DBM:NewMod("Onyxia", "DBM-Onyxia")`, `local L = mod:GetLocalizedStrings()`, then `SetRevision` (timestamp string), `SetCreatureID`, `RegisterCombat`, `RegisterEventsInCombat(...)`, and timer/warning constructors (`NewCDTimer`, `NewSpecialWarningSpell`, `NewTargetNoFilterAnnounce`, ...). Mod names must be globally unique — `DBM:NewMod` errors on duplicates.
- **Localization is a separate file per addon** (`localization.en.lua`): `L = DBM:GetModLocalization("ModName")` then `SetGeneralLocalization` / `SetWarningLocalization` / `SetTimerLocalization` / `SetMiscLocalization`. Unknown keys fall back to the key name itself (metatable in `DBM-Core/modules/objects/Localization.lua`), so a missing string is visible in-game, not an error. Only `localization.en.lua` exists in the mod dirs here; other locales live in `DBM-Core/`.
- **No WoW API outside the game.** `CreateFrame`, `DBM`, etc. are runtime globals — code cannot be executed standalone, only syntax-checked.

## Verification (the only check available)

Syntax-check changed Lua files with the system Lua/LuaJIT (Lua 5.1, matches the client):

```sh
lua -e "assert(loadfile('DBM-Onyxia/Onyxia.lua'))"
# whole repo:
lua -e 'for f in io.popen("find . -name \"*.lua\""):lines() do assert(loadfile(f), f) end print("all OK")'
```

Note: `luac -p` on this box exits 255 even for valid files — use `lua`/`luajit -bl` instead. XML files (`DBM-BossHealth.xml`, `DBM-TimerTracker.xml`, AceGUI/AceComm) are plain WoW frame XML, not validated locally.

## Conventions

- Tabs for indentation; `local` upvalues at file top; comments in `--`.
- Version strings: Core/GUI use `10.1.13_*`; boss mods use revision timestamps via `mod:SetRevision(...)`. Bump the toc `## Version` when shipping a change.
- Vendored libs under `DBM-Core/Libs/` — do not edit; patch Core code instead.

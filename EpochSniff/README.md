# EpochSniff

Standalone, dev-only WoW 3.3.5a addon for collecting DBM encounter data. No DBM
dependency and no changes to combat, targeting, or raid marks.

EpochSniff collects filtered encounter data, not a complete combat log. Use the
client's `/combatlog` separately for full logging to `Logs/WoWCombatLog.txt`.
Raw capture and `/sniff raw` commands are no longer supported. Existing raw saved
data is left untouched until you explicitly run `/sniff clear`; export it first
if you need to keep it.

## Install and record

Copy `EpochSniff/` into `Interface/AddOns/` and restart the client when first installing.

1. Export any previous recordings before clearing them.
2. `/sniff clear` to start with an empty buffer (also stops recording).
3. `/sniff on` immediately before the pull.
4. `/sniff off` immediately after the fight or wipe.
5. `/reload`, then copy `WTF/Account/<ACCOUNT>/SavedVariables/EpochSniff.lua`.

Recordings survive reload/logout, but recording always starts **off** after loading.
Each `/sniff on` starts a new session without deleting previous events. Repeating it
while already recording does not reset the session. Recording is manual: it does not
automatically detect a boss pull, wipe, or kill.

## What is recorded

- NPC-originated casts (start/success/failure), aura applications/removals/refreshes
  and stack changes, summons, creation events, and instant kills.
- NPC-originated spell/ranged damage and misses: **only the first sample per NPC
  creature ID, spell ID, and event type per session**. This discovers damage-only
  mechanics without recording every tick or target. Samples are marked `sample = true`;
  they are **not suitable for calculating repeat damage intervals**.
- Interrupts, dispels, and steals originating from NPCs or targeting NPCs; includes
  the affected spell ID/name.
- Deaths/destruction (including player deaths, useful for understanding wipes).
- Monster yells/emotes and raid-boss emotes, with their exact text.

Player/pet attacks, player heals/buffs, melee swings, and healing/energize spam are
not recorded. Player dispels targeting players are also excluded. NPC aura events
are retained individually so multi-target mechanics and stack timings remain useful.
Trash NPCs are included if recording is left on outside the encounter; start/stop
close to the pull to avoid collecting them.

The parser supports the native eight-field 3.3.5 combat-log header used by this
repository's DBM Core, plus the newer header with `hideCaster` and raid flags.
NPC GUIDs use the same hex creature-ID extraction as DBM, with a type check to
avoid interpreting player/pet GUIDs as NPC IDs.

## Export fields

Each event includes `ev`, wall-clock `t`, numeric session-relative `elapsed`,
`session`, `zone`, and `mapId`. Combat events also include the original numeric
`timestamp`, source/target names, GUIDs and NPC creature IDs where applicable.
Spell events have `spellId`/`spellName`, stack events have `amount`, interrupts and
dispels have `extraSpellId`/`extraSpellName`, and chat events have `msg`.

Use numeric timestamps or `elapsed` for sub-second timings. Sessions have separate
elapsed-time origins; do not compare elapsed values across different sessions.
Events within player combat also have `combat` (attempt number within the session)
and `combatElapsed` (seconds since the combat marker).
Zone/map values are cached at recording start and on zone transitions. The client
map API can report a selected/stale map, so confirm map IDs in-game before using
them in an addon manifest.

## Long fights and safety

- Hard limit: **20,000 events total**, including previous sessions. At the limit,
  recording stops and preserves existing data; it never overwrites the beginning.
- No per-frame polling, no unlimited raw-event buffer, and no per-hit damage log.
- On a handler error, recording/debug/self-test stops; the last error and raw payload
  remain in the export. This prevents repeated combat-log errors flooding chat.
- Long fights with many NPC aura changes can still reach the limit. Check `/sniff count`.
  Export and clear between attempts when practical; `/reload` can pause the client
  while SavedVariables are written, so do this outside combat.

## Combat markers and boss health

`COMBAT_START` and `COMBAT_END` mark **your player's** combat entry/exit, not a
guaranteed boss pull/kill. Use `combatElapsed` to compare ability timing within an
attempt. If `/sniff on` is used while already in combat, the start marker has
`alreadyInCombat = true`: the true pull was missed and its timing is unknown.
Recording continues after combat ends until `/sniff off`.

Boss health is discovered through your/party/raid targets during combat, for hostile
NPCs classified as `worldboss` or level `-1`. For custom Epoch bosses not flagged
this way, target the boss and run `/sniff boss` (before or during recording).
`/sniff clear` clears that selection. At most eight boss GUIDs are tracked per combat.

`BOSS_HEALTH` records an initial snapshot and descending **95%, 90%, ... 0%**
thresholds, each at most once per boss per combat. Fields include `hp` (observed
percentage), `health`, `maxHealth`, `dstGUID`, `dstCId`, and `threshold`; the first
snapshot has `initial = true` instead of a threshold. Healing does not repeatedly
log the same thresholds. If health jumps over several thresholds, they share the
observation time; this is not an exact timestamp for each crossed percentage.

Sampling uses health/target events, not per-frame polling. Health is only observable
while the client exposes a unit token (usually someone's target); untargeted bosses
can have gaps. Discovery midway through a fight starts at the observed HP and does
not fabricate earlier thresholds. Compare health samples with casts/yells to
investigate time-based versus HP-based triggers.

## Commands

- `/sniff on`, `/sniff off`, `/sniff clear`, `/sniff count`, `/sniff copy`.
- `/sniff boss`: select your hostile NPC target for health tracking, even without
  the client's boss classification.
- `/sniff debug`: print at most the next **10** raw combat-log payloads; repeat to
  disable early. Use outside a boss fight when possible.
- `/sniff dump`: print only the most recent **20** saved events.
- `/sniff test`: begin a lightweight event-delivery test. Attack/cast once, then
  `/sniff testresult` to report the count/first payload and stop the test. Repeating
  `/sniff test` resets the same test rather than creating more event listeners.

The collector cannot capture abilities the server does not expose through combat
logs or monster messages. Health sampling is coarse and depends on visible unit
tokens; the addon deliberately does not continuously log health/positions.

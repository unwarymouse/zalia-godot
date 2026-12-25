# SHARED-TILE SPAWNS — research + plan (room ≠ tile)

> **STATUS: ✅ SHIPPED (2026-07-08) — all 4 phases built + verified.** Suite 7/7
> green + a runtime proof. Leader (runtime) + 1 Opus teammate (extractor). See the
> "SHIPPED" block directly below; the research/plan that follows is retained for the
> record.
>
> ### ✅ SHIPPED — all 4 phases (2026-07-08)
> - **Phase 0 (main.gd, current_room reliability):** death re-entry preserves the
>   real room (`_death_room` snapshot in death_refresh → restored after the
>   `_show_scene` rebuild, before spawns populate); `_room_for_scene` now prefers the
>   extractor-designated owner (`tiles[scene].room`) so boot/`--scene`/load resolve
>   deterministically. Behavior-neutral.
> - **Phase 1 (extract_spawns.py, teammate):** all 4 handlers (data_spawn/_2a/Elev/
>   Platform) emit NON-owner shared-tile rows to `rooms[rm].spawns`; `set_rm_data`
>   seeds `[]` for empty non-owner rooms; dk_bind rebound per-room. Diff-gated:
>   **tiles byte-identical, +816 rows across 153 rooms** (leader-verified independently).
> - **Phase 2 (main._populate_spawns):** selects `rooms[current_room].spawns` by
>   PRESENCE (`has("spawns")`) + tile-match guard — so authored-empty non-owner rooms
>   show nothing instead of leaking the owner's NPC.
> - **Phase 3 (main.gd + save_game.gd + crystal_holder.gd):** `_room_key()`
>   (=current_room) now keys the ~10 `scene_key` sites + `_dead_key` + the `is_consumed`
>   reads; crystal_holder split into scene_key(room) + save_scene(scene); save bumped
>   to **v2** with a load-branch that clean-resets consumed+explored on older saves
>   (scalars kept — user-approved).
> - **Runtime proof** (temp `--room=` hook, since removed): Rauru owner → SHIELD via
>   TILE; Saria/Darunia/OldKasuto → LIFE/REFLECT/THUNDER via ROOM; EastA_012 owner →
>   16 enemies, cave `_EastA_91` → its own 8 via ROOM; leaking-empty `_TownA_51` →
>   n=0, no leak. **The four broken town wizards now teach the correct spell.**
> - Verify: import 0, suite 7/7 (services/player/enemy_ai/palace/overworld/load_all/
>   ui), load_all 0 failed. DEFERRED item closed.
>
> Scratchpad census artifacts: `census_dropped.json` / `census_classify.json`;
> Phase-1 diff baseline `spawns.p1.before.json`.

## The problem (leader summary)

The port loads a scene by its TILE FILE and reads that scene's spawns from
`spawns.json → tiles[scene].spawns`. But in GM, MANY rooms share one tile file
(the basement tileset, a reused cave interior, a repeated palace room), each with
DIFFERENT authored spawns. The extractor keys spawns by tile, so it keeps only the
tile OWNER's spawns (`room_of_tile[tile] == rm`) and DROPS every other room's
(`extract_spawns.py:843` guard). At runtime every room sharing a tile shows the
owner's NPCs/enemies/items.

Session 23 special-cased ONE object (the NPC_6 down/up-thrust masters) — attributed
per-room to `rooms[rm].spawns` and had `main._populate_spawns` prefer a room's own
list via `current_room`. This proves the mechanism works; the task is to generalize
it safely to every shared-tile room.

## Blast radius (leader census, 2026-07-08 — `spawns.json`)

- 790 rooms across 635 tile files. **81 tiles are shared by >1 room; 236 rooms
  (30%) live on a shared tile** and currently show the tile owner's spawns.
- Rooms-per-shared-tile: 52×2, 13×3, 6×4, 6×5, 1×7, 2×8, **1×16** (`EastA_012` —
  16 rooms, a reused cave interior).
- Spans all content families: TOWN basements (`TownA_096/068/064/066` — masters,
  wizards, gossips), PALACE repeats (`PalcG_002/003/006` ×5), OVERWORLD/CAVE
  interiors (`EastA_012` ×16, `WestA_239/021`, `DthMt_001`, `EastA_002`).
- CAVEAT: 236 is the rooms-with-a-shared-tile count. The rows currently DROPPED
  (= rooms with their OWN distinct spawns being collapsed) is a SUBSET — some
  shared-tile rooms are empty or genuinely duplicate. Teammate C quantifies the
  real recover-count + classifies distinct-vs-duplicate.

## Current port data model (leader, verified)

- `spawns.json = { "tiles": {scene: {room, spawns[]}}, "rooms": {rid: {tile, exits[]}} }`.
  Spawns live under `tiles` (tile-keyed); `rooms` holds tile + exits (+ the NPC_6
  per-room spawns session 23 added). `main._populate_spawns` (main.gd:2025) reads
  `tiles[scenes[idx]].spawns`.
- `current_room` is set at THREE sites: main.gd:474 (`_room_for_scene(scenes[idx])`
  default), :887, :1396 (`dest_room` on a transition). It is already trusted for
  per-room EXITS (`rooms[current_room].exits`) inside `_populate_spawns`.
- **Hidden risk (leader):** the consumed/challenge/kakusu/explored/area-dead SAVE
  keys are `(scene, spawn_i)` — `SaveGame.is_consumed/challenge_done/kakusu_defeated
  /mark_explored` + `main._dead_key(spawn_i)`. Shared-tile rooms therefore ALREADY
  collide in those maps (room A spawn 0 and room B spawn 0 → same key), and moving
  spawns to per-room lists SHIFTS `spawn_i`, which can break existing saves + the
  consumed/killed/challenge tracking. This must change in lockstep (teammate D).

## Sources
- GM (prefer the GitHub source, cleaner per-object): `ZALiA-src/scripts/*.gml`
  (rm_data_init_*, set_rm_data, data_spawn, change_room_1a, g_Room_Start, f.reen).
  Fallback: `extracted/code/gml_Script_*.gml`.
- Port: `godot/scripts/main.gd` (_populate_spawns, current_room, _show_scene,
  _room_for_scene, exits, PRXM, _dead_key), `save_game.gd`, `scripts/extract_spawns.py`.

---

## Research angle A — GM authoring + runtime room model *(teammate A — VERIFIED)*
**GM keys spawns by ROOM name, never tile.** `data_spawn(rm+STR_PRIO, obj, ver, x, y,…)`
→ `data_spawn_3a.gml:22-31`: key = `_SPAWN_DATA(=rm_name+trigger) + hex_str(_spawn_idx)`
where `_spawn_idx` is a counter scoped to `rm_name+trigger` (`+STR_Count`), starting 0
PER ROOM; `:41` stamps the room name on the record. The tile file NEVER enters the key
→ in GM there is no cross-room collision; the port's `(tile, spawn_i)` collisions are a
pure extractor artifact. **Tile is a (room,quest)→file render property** (`set_rm_data.gml
:214-221,373` → `set_rm_data_1a.gml:9,19` keys the file by scene+quest; the room is never
a property of the tile). **Runtime "current room" = `rm_name`**: `f.reen` (an exit name) →
`g_Room_Start.gml:123-125` parses `area_name/rm_num/rm_name`; spawns load by rm_name
(`:490-491,1071` via `get_spawn_datakey`), tile derives from (rm_name,quest) (`:466-469`).
**Death/continue funnels through the SAME `f.reen→rm_name` path** (`update_change_room_1a
.gml:19-35`). **Quest-2 is a per-SPAWN tag** (`data_spawn.gml:334-371` `_Qualified_Quest_
Nums`, default "0102"), NOT a separate room — orthogonal to tile-sharing; the port already
filters it per-row (`spawn_quest_ok`, main.gd:2102). VERIFIED: read `data_spawn_3a.gml`
myself — key construction is room-scoped as claimed.

## Research angle B — port current_room lifecycle *(teammate B — VERIFIED)*
`scenes[idx]` is a TILE FILE, not a room. `current_room` (main.gd:71) is set at THREE
sites: :474 `_show_scene`←`_room_for_scene(scenes[idx])` (the FUZZY area-preferred tile
OWNER), :887 `_travel_from_ow`←`access_room[slot]` (EXACT), :1396 `_travel`←`_dest_room
(goto)` (EXACT, exit-owner). Reliability matrix: **EXACT on every real transition** —
walked exit, door UP, OW cave/town, encounter (paths b/c/d/d′, via `_dest_room`/
`access_room`, always set before `_populate_spawns`). **FUZZY (= tile owner) on the three
reconstruct-from-tile paths**: (e) DEATH re-entry — `death_refresh` sets only `_death_cell`,
the rebuild re-runs `_show_scene`:474 which CLOBBERS current_room to the owner; (a) boot/
HOME_SCENE; (g) `--scene=`/PageUp-Dn/F9-load (save stores scene not room). Ordering is
clean everywhere (current_room always set before populate) — the bug is the VALUE on
e/a/g, not timing. The existing `rinf.tile == scenes[idx]` guard (main.gd:2058) is the
safety net that stops a stale current_room from a *different* tile leaking spawns — KEEP
it. Fix: snapshot the room across death re-entry; make `_room_for_scene` prefer
`tiles[scene].room`; persist room in saves. VERIFIED: confirmed the death rebuild path
(:629-641→:474) clobbers current_room.

## Research angle C — extractor census + classification *(teammate C — VERIFIED)*
Extractor is tile-keyed: `set_rm_data` sets `room_of_tile[tile]` to the FIRST-declared
room (extract_spawns.py:727); the four spawn handlers (`data_spawn` :843, `data_Elev`
:808, `data_spawn_2a` :913, `data_Platform` :959) DROP any row where `room_of_tile[tile]
!= rm`. **Census (instrumented copy, output byte-identical to shipped): 816 dropped rows;
140 rooms with ≥1 dropped row** (reconciles: 81 owners + 155 non-owners = the leader's 236).
Classification of the 155 non-owner rooms: **121 DISTINCT (recover), 5 pos-same-extra-diff
(4 = TownA_096 spell wizards teaching the WRONG spell → recover; 1 raw-text artifact →
dup), 14 DUPLICATE (byte-identical → recovery is a safe no-op), 13 EMPTY (but 9 currently
LEAK the owner's NPC into an empty room → need an explicit empty list to REMOVE the leak),
2 NPC_6 done.** **Net ~134 rooms need a fix.** No room-level duplicate/quest flag exists —
dup-ness is only detectable by content comparison. Dropped by family: EastA 247 rows/36
rooms, PalcG 152/29, WestA 163/26, PalcE 66/6, DthMt 60/8, PalcD 36/5, PalcB 25/3, PalcC
20/2, TownA 19/18, MazIs 14/4, PalcF 12/2, PalcH 2/1. **34 ElevA dropped → broken shaft
nav.** Concrete losses: EastA_012 ×16 caves show the owner's heavy 16-enemy set instead of
their 8; PalcG_002/003/006 lose 4 distinct encounters + their elevators; TownA_096 wizards
teach the wrong spell. VERIFIED: confirmed the 8 NPC_7 wizards (DK0700-0707, SPL_PRTC…THUN)
in rm_data_init_Town_A.gml.

## Research angle D — consumer + save-key audit *(teammate D — VERIFIED)*
**The persistence layer is 100% tile-keyed today** — every consumer's `scene_key =
scenes[idx]` (main.gd:2344/2353/2360/2396/2407/2439/2448/2463/2489/2500) and `_dead_key`
= `"scenes[idx]|spawn_i"` (main.gd:1704-1705). So shared-tile rooms ALREADY collide in
consumed/kakusu/challenge/_area_dead (proven: EastA_012 room A's item at index 3 marks
consumed for room B too) — a pre-existing latent bug; the spawn fix makes it VISIBLE.
**Only `consumed`+`explored` serialize to disk** (save_game.gd:108,148-149, VERIFIED);
challenges/kakusu/pushables/barriers/_area_dead/PRXM are RAM-only → self-heal on restart.
Lockstep re-key: switch `scene_key` (≈10 main.gd sites) + `_dead_key` from `scenes[idx]`
→ `current_room` (consumers need no internal change — main hands them the key); split
`crystal_holder`'s `SaveGame.save(scene_key)` arg (that one must stay a real scene name).
Save-compat = a ~6-line VERSIONED load-branch that clears `consumed`+`explored` and keeps
the scalars (hp/xp/items/keys/spells/levels), mirroring the existing keys migration
(save_game.gd:129-137); alpha → clean-reset of those two is acceptable. **Leave
music/backdrop/dark-class scene-keyed** (the tileset look IS shared by design); leave
`explored` scene-keyed for now (cosmetic edge only, not save-breaking).

---

## Recommended solution (leader synthesis)

**Make spawns ROOM-keyed, matching GM exactly** — generalize the session-23 NPC_6
mechanism to every object + every shared-tile room, key the save/kill maps by room, and
make `current_room` authoritative on the three reconstruct-from-tile paths. Four coupled
changes; land them in the phase order below (not all at once):

1. **current_room reliability (Phase 0 — behavior-neutral, ship first).** Fix the death
   re-entry clobber: snapshot the room in `death_refresh` (a `_death_room` beside
   `_death_cell`) and restore `current_room` from it AFTER `_show_scene`'s :474 rebuild,
   before `_respawn_player_at`. Make `_room_for_scene` deterministic (prefer
   `tiles[scene].room`, the extractor-designated owner, then area tiebreak) for boot/dev/
   load. This is safe and correct on its own (it only sharpens which room id we resolve).
2. **Extractor per-room emission (Phase 1 — data).** In all FOUR handlers, replace the
   `room_of_tile != rm → continue` DROP with an append to `rooms[rm]["spawns"]`. Init
   `rooms[rm]["spawns"] = []` at `set_rm_data` for shared-tile non-owner rooms so an
   authored-empty room has an authoritative empty list (kills the 9 leaks). Rebind
   `dk_bind`/`pending_dk` to `(rm, len(rooms[rm]["spawns"]))`. Keep the OWNER's rows in
   the tile list (least churn) — one authoritative list per room, no double-count. Diff-
   gate the regen: expect +~816 rows landing in `rooms[]`, `tiles[]` unchanged.
3. **Loader presence-based selection (Phase 2 — the behavior flip).** In
   `_populate_spawns`, select `entry = rooms[current_room]` when `rooms[current_room]
   .has("spawns")` (PRESENCE, not non-empty — drop the `is_empty()` check at :2059) AND
   `rooms[current_room].tile == scenes[idx]`; else fall back to `tiles[scene]`. Keep the
   tile-match guard as the safety net.
4. **Save-key re-key + migration (Phase 3 — lockstep with the index shift).** Switch the
   ≈10 `scene_key` assigns + `_dead_key` to `current_room`; split crystal_holder's save-
   scene arg; add a `"ver"` field + a load-branch that clears `consumed`+`explored` on an
   older/absent version. Quest filtering (A) is orthogonal — no change (recovered rows
   carry their `quest` tag; `spawn_quest_ok` already gates).

## Blast-radius table (from C's census)

| Family | dropped rows | rooms w/ dropped | notable content recovered |
|---|---|---|---|
| EastA | 247 | 36 | the 16× `EastA_012` caves (correct lighter enemy set) |
| PalcG | 152 | 29 | 4 distinct encounters + per-room elevators |
| WestA | 163 | 26 | cave/OW interior enemies |
| DthMt | 60 | 8 | Death-Mountain cave enemies |
| PalcE | 66 | 6 | palace enemies |
| PalcD | 36 | 5 | palace enemies + elevators |
| PalcB/C | 45 | 5 | palace enemies + elevators |
| TownA | 19 | 18 | **the spell wizards (correct spell per house)** + masters (done) |
| MazIs/PalcF/PalcH | 28 | 7 | maze/palace enemies |
| **TOTAL** | **816** | **140** | 121 DISTINCT + 4 wizards + 9 leak-fix ≈ **134 rooms** |

(34 of the 816 are ElevA → broken shaft navigation in those rooms. data_spawn_2a /
data_Platform drop 0 today but get the same treatment for future-proofing.)

## Phased / gated rollout

- **Phase 0 — current_room reliability** (main.gd only, behavior-neutral). Gate: suite
  7/7, a death soak in a shared-tile room shows the room keeps its identity, boot/`--scene`
  resolve to `tiles[scene].room`.
- **Phase 1 — extractor per-room emission** (extract_spawns.py + regen spawns.json).
  Gate: diff-gated regen (+816 into `rooms[]`, `tiles[]` byte-unchanged), `--headless
  --import`, probe_load_all green.
- **Phase 2 — loader presence-selection** (main._populate_spawns). Gate: suite 7/7 +
  per-family soaks (EastA_012 cave, a PalcG repeat, a TownA wizard house, a leaking-EMPTY
  basement) + the eyeball list (correct enemies/NPCs/elevators per room; no owner leak).
- **Phase 3 — save re-key + migration** (main.gd sites + save_game.gd). Gate: probe the
  consumed/`_dead_key` now room-qualified (two shared-tile rooms no longer alias); a
  save→reload cycle clears consumed+explored cleanly and keeps scalars.

Standard project gates throughout (z2-change-control): read GML don't guess, diff-gate the
data regen, suite 7/7 after every phase, soaks, no-display → per-family eyeball list.

## Risks + open questions

1. **current_room correctness is the linchpin** — Phase 0 MUST land and be verified on all
   paths before Phase 2 flips the loader, else death/boot/load in a shared-tile room
   regresses to the owner's spawns (the existing tile-match guard prevents cross-tile
   leaks but not owner-fallback within the same tile).
2. **Authoritative-list discipline** — owner rows stay ONLY in the tile list, non-owners
   ONLY in `rooms[rm]`; never both, or the owner double-counts. The presence-based loader
   selection handles this.
3. **Save-compat** — clean-reset of consumed+explored is proposed (alpha). Confirm the
   user is OK re-collecting already-grabbed pickups / re-revealing map pages once.
4. **explored map left scene-keyed** — a cosmetic edge only if a shared-tile *dungeon*
   pair exists; not save-breaking. Revisit only if a case surfaces.
5. **DUPLICATE(14) + the 1 raw-text artifact** — recovering them is a safe no-op; no
   special handling needed.
6. **RESOLVED (2026-07-08, from data): the town wizards ARE broken today.** The port's
   spawn data holds only 6 of GM's 8 NPC_7 wizards; the four sharing `TownA_096`
   (LIFE/REFLECT/ENIGMA/THUNDER — Saria/Darunia/New-Kasuto/Old-Kasuto) are DROPPED and
   those houses show the tile owner's **SHIELD** wizard (Rauru). SHIELD/JUMP/FAIRY/FIRE
   work because each is its own tile owner (TownA_096/100/099/097). Unnoticed in the
   session-21 playtest because the broken four are all later-game towns. This is the
   clearest player-visible proof the fix is needed. **User: clean-reset of consumed+
   explored APPROVED** (port has one save file, no slots yet — versioned clear or a fresh
   save).
7. **Non-room scenes (overworld/title) unaffected** — they never call `_populate_spawns`;
   current_room is stale-but-unread during OW and re-set fresh on the next room entry.

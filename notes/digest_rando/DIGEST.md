# RANDO seed walk digest (#201, session 37c, 2026-07-17 — bridge, editor godot@d56c)

Seed 777 ($309), generated LIVE in-editor via `--rando-gen=777` (both
quests, 362 spoiler lines -> seed777_spoiler.txt here; the run's sidecars
were removed from the live slot afterwards).

| # | check | result |
|---|---|---|
| 1 | boot log | `RANDO generated: slot 1 seed $00000309 quests [1, 2]` + `RANDO overlay loaded (750 rows, quest 1)` ✔ |
| 2 | tile override LIVE | game_eval in the running game: `current_room=_WestA_40`, `SceneLoader.quest_tile_file("WestA_046")="WestA_002"` — the generated `_FileName_Quest01` row resolves in-game ✔ (01_WestA_046_seed777_geometry.png) |
| 3 | placements | in the overlay + spoiler (item pickups stay vanilla in-game until the metamorphosis consumer — DEFERRED "Randomizer R1 residue" row) |
| 4 | zero errors | both runs clean (the editor Errors tab showed only the long-standing lint warnings — audio_sets `tr` shadowing etc.) |

Determinism/solver evidence lives in probe_services (rn_ pins: byte-equal
overlay, 8 seeds x 6 palaces + 15 progression items completable).

# Misplaced-elevator investigation → the MazIs ghost-lift fix (2026-07-17)

Origin: the standing user report "misplaced elevators in Palace 2" (DEFERRED
`[~] Elevator INVESTIGATED` row — headless repro failed in PalcB, parked on
user repro details). A full-data placement audit found the likely culprit —
in Maze Island, not PalcB.

STATUS: `[ ]` open · `[~]` coded, unverified · `[x]` verified.

## The audit (all ~130 ElevA rows, spawns.json tiles branch vs room solids)

Every lift matches its class pattern (exit-40 lifts park tucked into the
ceiling band with a clear run below; exit-80 park above a floor with a clear
run up; 4080 sit mid-shaft; the TownA basement six are identical) — EXCEPT
four rows with tiny unaligned coords and NO exit_data key:

| tile | room | raw row | GML source |
|---|---|---|---|
| MazIs_131 | _MazIs_83 | x54, y96 | rm_data_init_MazIs_A_2.gml:132 (clm6=54, row5=96) |
| MazIs_131 | _MazIs_83 | x10, y60 | :140 (clm3=10, row5=60) |
| MazIs_136 | _MazIs_88 | x16, y82 | :263 |
| MazIs_141 | _MazIs_8D | x52, y52 | :399 |

**Correction to R7 #191 en route**: that census scanned the spawns.json
`rooms` branch (34 ElevA rows) — the full set lives under `tiles` (~130).
Decorative lifts DO exist: the 2 PalcZ_020 ones (`exit_data: ""`), exactly
the pair the session-19 `_decorative_snap` was built and probe-pinned
against. #191's outcome (no code owed) stands, but for the session-19
reason, not "zero decorative lifts game-wide".

## GM ground truth

- ALL elevator spawn coords are CELLS: Elevator_init2.gml:4-5 does
  `spawn_xl = (dm_spawn[_x] << 3) − ww_`, `spawn_yt = dm_spawn[_y] << 3`.
- The MazIs_A_2 idiom (`data_spawn(rm+"_PRIO", 196, 1, clm, row)` + post-hoc
  `_dk + "_Elevator_Spawn_Row_Exit01/02"` map writes) authors a lift with NO
  `_ExitData` key → Elevator_init2:13 is FALSE → **neither the decorative
  snap nor the exit-registration branch runs**; the :81-102 block parks the
  cage at the authored per-exit row on room entry. This idiom exists ONLY in
  rm_data_init_MazIs_A_2 (4 lifts; the 2 EastA `196`s are x-coordinates).
- data_Elev ITSELF calls data_spawn(196) internally and sets `_ExitData` on
  the returned datakey (data_Elev.gml:5-6; _ExitData=0 = the decorative
  form). MazIs_131's x432/y192 (54<<3, 24<<3) and x80/y792 (10<<3, 99<<3)
  rows are its data_Elev transit lifts. **The 4 bare rows are NOT duplicates
  of those — they are 4 ADDITIONAL real cages** (a second lift per shaft
  column in room 131; the ONLY lift in rooms 136/141, which author no
  data_Elev at all — GML :263/:399). They must SPAWN, at cell<<3, ridable,
  with no snap and no exit transit.

## The port defect

main.gd ElevA dispatch reads `str(s.get("exit_data", ""))` — the ABSENT key
(idiom ghost) collapses to "" = the decorative marker → the 4 ghosts spawn
at their raw CELL coords as pixels (top-left corner, in the wall) and then
`_decorative_snap` relocates them beside the player: **a misplaced elevator
appearing near Link in _MazIs_83/_88/_8D**. (User-visible; plausibly the
"misplaced elevators" report — tall palace-style shaft rooms on the P4
island.)

## The fix

- [x] **F1.** main.gd ElevA dispatch: rows WITHOUT an exit_data key spawn at
      CELL<<3 coords with `Elevator.no_snap = true` (ridable in place; no
      decorative snap, no exit transit — _board_elevator never picks a lift
      without exit_data). Rows WITH `exit_data: ""` (PalcZ_020 ×2) keep the
      decorative snap. The original "skip them" idea was WRONG — rooms
      _MazIs_88/_8D would have lost their only lift.
- [x] **F2.** Verify: suite 7/7; soaks MazIs_131/136/141 scenes; DEFERRED
      rows corrected (the `[~]` Elevator row + the R7 #191 wording); HANDOFF
      + memory note. Recorded (not fixed): the port keeps its established
      one-lift-per-data_Elev-record model — GM's per-exit
      `_Elevator_Spawn_Row` park rows (63/27/etc.) are a finer entry nuance
      than the port's entry-edge snap; revisit only if playtest flags the
      MazIs shaft rooms.


## Verification (2026-07-17, post-coding)

- 4 new el_ pins in probe_palace: the bare no_snap cage stays at its
  authored spot with a player beside it; spawns.json invariants (exactly 4
  bare rows across the 3 MazIs tiles; MazIs_131 keeps its data_Elev pair;
  PalcZ_020's decorative pair keeps the explicit "" key). Initial pin run
  caught the model error (136/141 have NO keyed lift — the bare cage is
  their only elevator), which is what turned F1 from "skip" into "spawn
  properly".
- Suite 7/7 zero SCRIPT ERROR; soaks MazIs_131/136/141 + PalcZ_020 +
  PalcB_005 clean; build exported 2026-07-17 2:42 AM.
- Recorded simplification: GM's per-exit `_Elevator_Spawn_Row` entry park
  rows (Elevator_init2:81-102 — cage meets you at an authored row when you
  enter via a wired exit) are not modeled; the bare cages simply hold their
  authored spot. Revisit only if playtest flags the MazIs shaft rooms.

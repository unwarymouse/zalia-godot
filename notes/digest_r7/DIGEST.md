# R7 visual digest (task #192, 2026-07-17) — self-eyeball via the godot-ai bridge

Machine-eyeball of the R7 batch (#188-191) live in the editor-run game.
Zero code changes this session; all shots = real game framebuffer saved via
`game_eval` → `get_viewport().get_texture().get_image().save_png(...)`.
User eyeball still owns feel/timing/audio (playtest #155).

## Lane 1 — Burnable bushes, MazIs_217 (#188) ✅

- `01_mazis217_bushes_boot.png` — boot: the bush cluster (green #70BC3C /
  red-brown #9F271F palette splice) on the stone terrace right of Link.
- `02_mazis217_ignite.png` — after ONE FIRE-buffed stab (cast FIRE, then the
  sword swing's Flame1): fire chewing the lower-right arm; the big upper
  stack already burned away, REVEALING a red column decoration.
- `03_mazis217_spread.png` — aftermath: every bush gone. Live counts matched
  the probe census exactly (141 core / 42 deco at boot → 0 / 0 after; the
  fire peaked at 21+ simultaneous cells). The red column deco swept away
  with its supporting block (the 3x3 deco sweep).
- Pace note for the playtest: one connected thicket burns fully in ~10 s —
  GM's 50%/frame 3x3 spread is genuinely that fast.

## Lane 2 — Ver-4 waterfall extinguish, MazIs_156 (#188 dependent) ✅

Correction to the task text: the ver-4 Challenge_SwitchB rooms are
**MazIs_156 and MazIs_167** (both burnable rooms), not 217/219.

- Two active falls (x176-208, x256-288, y280-512, cur_w=32). 8 bush cells
  sit inside the right stream.
- Ignited one in-stream cell + one control cell outside. Result: the control
  fire spread across the whole left field (306 → 108 cores) and **the
  waterfall acted as a firebreak** — the right thicket survived untouched.
- The pixel-free proof (`04/05/06_mazis156_*.png` + live reads): the 3
  stream cells the spread reached read `burn_val=0` (snuffed, can't
  re-light) with **art=true on all 8** (tiles still in the layer) — snuff
  instantly, art stays, exactly the `_ver4_extinguish` spec.

## Lane 3 — Wheep flutter, EastA_014 (#190) ✅

- `07/08_easta014_wheep_*.png` + `zz_wheep_zoom_A/B.png` (4x crops):
  shot A at gcounter1&8==0, shot B at ==8. The Wheep sprite mirrors between
  the phases (asymmetric dot pattern + the bottom mouth flips) and both
  Wheeps in frame share the same phase. Before #190 this sprite was fully
  static. Hover wobble on the global counter also live (y values drift ±1).

## Lane 4 — Grunt poke phase-sync, MazIs_068 (#190) ✅

- `09_mazis068_grunts_a.png` (g&16==16): THREE grunts in frame, all with
  spears extended in the identical pose.
- `10_mazis068_grunts_b.png` (g&16==0): both visible grunts in the other
  (raised/march) pose together. Room-global pose sync confirmed — poke
  boxes pulse room-wide, per the GM-fidelity ruling.

## Lane 5 — The fixed MazIs elevators (#191 / ELEVATOR_GHOSTS_FIX) ✅

- MazIs_131 live: 4 lifts — keyed exit-80 at (418,192), keyed exit-40 at
  (66,792), and the 2 bare cages at **(418,768)** and **(66,480)** =
  exactly cell<<3 − ww, `no_snap=true`, `exit_data=""`. Nothing snapped
  beside Link (the old defect).
- `12_mazis131_bare_cage.png` — Link STANDING on the (418,768) bare cage,
  `riding=true`, cage still at its authored spot; the keyed exit-40 lift
  visible parked across the room. Ridable-in-place proven.
- `13_mazis141_cage.png` — MazIs_141's ONLY lift = the bare cage at
  (402,416); Link spawned onto its floor plate and it holds him. This room
  would have had no elevator at all under the retracted "skip" fix.
- Test-artifact note (NOT a defect): teleporting the PC downward past a
  lift's floor plate in the same shaft column trips that lift's `crossed`
  anti-tunnel catch and re-pins him — impossible in real play.

## Lane 6 — GEE re-eyeball (session 33 shader fix) ✅

- `14_mazis068_gee_on.png` vs `09/10` (same room, GEE off): GEE renders
  through the full-window pipeline (1440x810 vs the flat 480x270 blit) with
  the shadow-mask/dither texturing over the bricks and torch bloom visible.
  The chain demonstrably renders; CRT feel judgment = user eyeball.

## Defect found en route → FIXED same-day (user-directed)

- **Missing sprites `spr_Rising_XP_text_0..9_0.png`** —
  `game_obj.gd:814 @ death_paint` logged "Resource file not found" x8 on
  a run's first enemy death; the rising XP text never drew. The frames
  existed in `extracted/sprites/` (and sprites_all) all along — death_paint
  loads them FLAT from `assets/enemies/`, where they'd never been copied.
  Fix: copied the 10 digit frames in + `--headless --import`. Verified
  live (`15_xp_text_fix.png`): two forced kills, zero resource errors,
  and a 50-XP award ran the pipeline through to the LEVEL UP menu.
  Shipped alongside (user-directed): **`--god` / `--fly` boot flags**
  (Player.debug_invincible / new Player.debug_fly armed at arg-parse,
  before any spawn) — Link had been dying to spawn-on-top enemies and
  spawn-in-air falls before the first eval could protect him. Use both
  on all future unattended bridge runs; omit `--fly` when the test
  wants real falling. Suite 7/7 after.

## Bridge ops lessons (game_eval)

- Eval code MUST use TAB indentation — spaces inside blocks parse-fail
  against the wrapper ("Mixed use of tabs and spaces").
- Do NOT use `await` in evals — the await wrapper itself parse-fails and
  parks the game at a debugger break (recover: project_manage stop).
- Keep the PC alive for unattended runs:
  `Player.debug_invincible = true; Player.lives = 99; Player.hp = Player.HP_MAX`
  in the FIRST eval (invincibility doesn't cover pits/drowning), and use
  `--spawncell` at launch when the default drop is hazardous.
- gcounter1-phase screenshots: sample `GameObj.gcounter1 & MASK` in the
  same eval as the save; retry until the wanted phase lands (50% per try).

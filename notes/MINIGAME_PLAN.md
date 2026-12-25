# MiniGameA shooting gallery + `_Target_Game_Order` (task #206, session 39b)

STATUS: `[ ]` open · `[~]` coded, unverified · `[x]` verified.

## M0 — Ground truth (read pass, all cited)

> **SUPERSEDED 2026-12-20 (port audit Wave 3 Q3):** the headline is wrong. MiniGameA IS
> reachable: NPC_B (obj 147) spawns in `_TownA_90` (TownA_255, ver 1) and `_TownA_91`
> (TownA_252, ver 3), sets `MINIGAME_OBJ = 268` (NPC_B_init.gml:53-54 ver 1, :103-104 ver 2)
> and creates it at `NPC_B_update.gml:85`. The M0 census below missed it because the
> creator is `GameObject_create(..., MINIGAME_OBJ, ...)` with a variable, not a literal 268
> or `instance_create`. The NPC_B port is Wave 4 task H2.

**HEADLINE: MiniGameA is CUT/DEV CONTENT in ZALiA 1.7.12 — unreachable in
the shipped game.** Evidence (exhaustive):
- Objects: 268 `MiniGame_A` (GObjData:489-494, vers 01/02, scripts
  1190/1191/1192/-/1193/1189) and 216 `MiniGame_Target_A` (:495-500, vers
  01 sword-reactive / 02 proj-reactive + gravity).
- ZERO `data_spawn` rows with obj 268 or 216 anywhere in rm_data_init
  (the "268" grep hits are x-coordinates); ZERO placed instances in the 11
  rooms of rooms.json; ZERO `instance_create` sites. MiniGameB_init/
  update/draw are 0-line EMPTY files. The Fireball2 class of dead code.
- MiniGameA_init even embeds the DEV COURSE DUMPER (`sdm(...)` emitting
  formatted `ds_grid_set` source, init:2470-2666) and a random-course
  generator (case 14) — the tool that generated the unrolled cases.
- `_Target_Game_Order` readers = FileSelect_Step (writer) + MiniGameA_init
  (dead consumer) ONLY.

**BUT the `_Target_Game_Order` WRITER is live GM behavior**
(FileSelect_Step.gml:131-159, runs at quest start, latched by
`_Target_Game_Order_Set` in dm_quests): base list q1 =
[2,6,9,9,10,11,11,4,5,8] / q2 = [4,4,5,5,8,8,8,3,7,13]; the list is
shuffled 8 TIMES, each pass appending all 10 values as hex_str -> a
160-char order string, stored under `_Target_Game_Order` AND
`_Target_Game_Order_Reset` (the refill backup). Seeded by the rando file
seed when `_Quest_Seed`-qualified else randomize() (:104-118 context).

**The minigame itself (would-be behavior, MiniGameA_update.gml 219 lines)**:
- FSM ST_SUB1_ PRE1..4 / PLY1..2 / PST1..3 / NPC1 / END1
  (init_vars_MiniGame; state ids 1..11).
- PRE1: grounded PC snap (yb-16, or -8 as cucco), fairy/cucco form
  cancelled (:5-11), pc_lock all. PRE2: WalkTo the stand x (HSPD_MAX1);
  arrive -> pc_lock = ~pc_allow (ver 1 allows bits 48 = attack+jump only;
  ver 2 allows 318), camera pinned at (x - viewW_, viewYT), view_lock 3.
  PRE3: `_Encounter_Enter` fanfare, room music stopped. PRE4: wait the
  fanfare out, then the `_Minigame01` theme loops; tmr_next = 64.
- PLY1 (:67-137): every `delay` frames spawn the next course target.
  VER 1: dir from col 1; XL = viewXC + (viewW_+8)*(-dir) - 8 + dir (fully
  off-view on the far side); YT from col 2 (Y_08 = GROUND_Y-16 / Y_09 =
  GROUND_Y-32); hspd = (col3 * dir) & 255; vspd col4; palette PI_MOB_PUR;
  art 228/229 = **spr_Moby1/2** (flap via GOB_udp_1(8)); TARGET_NUM =
  idx+1. VER 2: XL = stand.x ± (col2+5)<<3 - 8 (columns), YT = 216, hspd
  = (col3 * -dir)&255, vspd = col4 (VSPD_A..H = -1..-8 launch, gravity 1,
  yScale flips at apex, udp:8-19); art 90/91 = **spr_Bagin_1a/1b**, ORG.
- Target (obj 216, Target_init/TargetA_*): BVR_STRT (off-view) ->
  BVR_VULN once on-camera (ocsH1) -> hit: ver 1 = the SWORD
  (GOB_body_collide_pc_sword, cs & 96), ver 2 = the BEAM
  (GOB_body_collide_pc_proj); hit -> `source_inst.points++`, explode
  (state_EXPLODE, explosion_DURATION1). Off-view again (v1) / fallen past
  cam_yb_max+24 (v2) -> BVR_FAIL (silent despawn). No damage to the PC.
- PLY2: wait until every target resolved. PST1: `_Encounter_Leave` +
  `_StrikeEnemy`, music stop. PST2/3: waits; room music re-enabled.
  NPC1: waits while a GUI is open (`g.gui_state`; no NPC exists — pass).
  END1: targets purged, view/pc unlocked, self-destroy.
- Score: "NN" (2-digit) drawn at (stand.x centred, viewYT + 128)
  (draw:1-12; POINTS_Y_OFF = 128 in ver-1 init:26). The per-target number
  overlay (draw:13-24) shows only under the `g.TargetGame_case` dev
  override (g_Create:95 = 0). **NO PRIZE/PAYOUT exists anywhere — score
  display only.**
- Course consumption (init:44-58): `_CASE = g.TargetGame_case` (dev
  override) else PEEL 2 hex chars off `_Target_Game_Order` (write the
  remainder back); empty -> refill from `_Reset`. The case picks the
  course: `default:` (ids outside 2..14) + cases 2..13 = 13 authored
  ~30-target courses (dir/Y/speed-tier/delay-tier rows); case 14 = the
  dev random generator + dumper (never in the order lists — dev-only).
- Constants (init_vars_MiniGame): HSPD_0..8 = 0,8..64; HSPD_A/B = -1/-2;
  VSPD_A..H = -1..-8; DELAY_0..7 = 0,5,10,16,32,64,128,192. SPAWN_COUNT
  30 / PROP_COUNT 6 (ver 1). Ver-2: 32 targets, POINTS_MAX = 32.

**Port ruling (recorded)**: behavior-exact scope = port the REAL code +
the live writer; GM has NO in-world entry point, so the port exposes the
gallery through a DEBUG boot flag (`--minigame[=2]`, the --god/--fly
lane) that spawns the stand at the PC's start position in the booted
scene. An authored door/NPC entry + any prize would be NEW content — left
as a user-decision DEFERRED row.

## Execution

- [x] M1 `_Target_Game_Order` writer (SHIPPED session 39b):
      SaveGame.target_game_order() (lazy `_Set`-latched, 8 shuffles x 10
      ids = 160 hex chars + `_Reset`, quests-persisted) +
      target_game_next_case() (2-char peel, remainder written back;
      exhausted -> refill AND case 0 = the default course, GM :55-58).
- [x] M2 extractor (SHIPPED session 39b): extract_minigame_courses.py ->
      data/minigame_courses.json — 13 ver-1 courses x30 rows + the 32-row
      ver-2 course; symbols resolved (incl. `HSPD_n + k` arithmetic);
      the init:69 choose() kept as a list; full assertion battery
      (counts, Y/VSPD domains, order-id coverage) green.
- [x] M3 runtime (SHIPPED session 39b): minigame_a.gd — the PRE/PLY/PST/
      NPC/END FSM verbatim, Target inner class (Moby/PUR sword-hit flap
      v1; Bagin/ORG gravity yScale-flip beam-hit v2; explode 37f
      Explosion1A/1B + points++), camera pin via cutscene_cam_x (the
      normal-path pin honors it — gameplay continues), score "NN" at
      viewYT+128, `--minigame[=2]` + `--minigamecase=N` boot flags,
      spawn at the first populate. Recorded dialects in the header
      (fixed fanfare waits; ver-1 input mask -> x-snap; no music
      auto-resume post-game).
- [x] M4 verify (session 39b): 13 mg_ pins (6 ui: writer shape/multiset/
      peel/drain/refill/q2-list; 7 palace: course census + choose row +
      case override + the full FSM drive with a live target's 4.4 motion
      + the wrap/camera release); suite 7/7 ZERO SCRIPT ERROR; soaks
      --minigame + --minigame=2 (TownA_000) + vanilla PalcA_016 all
      clean; build re-exported (2026-07-17 23:49); DEFERRED:607 ticked +
      the entry-point user-decision row added.

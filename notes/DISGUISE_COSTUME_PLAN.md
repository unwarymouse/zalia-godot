# Player DISGUISE (town costume) + the Halloween flag — task #179

User-set (2026-07-16): "do the Disguise/cucco systems first" (the HALLOWEEN
dependency). Research = 4 Opus agents (consumers / moveset / draw+art /
scope+seams), leader-verified on every load-bearing claim (the draw math, the
pose clamp, the unqualified attack block, the atlas row-3 census). Leader
plans + codes.

STATUS: `[ ]` open · `[~]` coded, unverified · `[x]` verified (suite 7/7 + soaks).

## The scope ruling (the headline finding)

"Disguise" and "cucco" are SEPARATE systems that only intersect for a player
who has ALSO cast the cucco-transform spell:
- **The DISGUISE (town costume)** — `pc.Disguise_enabled`, recomputed every
  room start, NEVER saved — is a pure draw-row swap + pose clamp + attack
  block on the NORMAL human skin path. **This is all Halloween needs. Ships
  now.**
- **The CUCCO player mode** (`is_cucco` = mod_PC_CUCCO_1 && spell bit 8 via
  CuccoSpell2): the crouch-dash/slow-fall/thrust moveset, the rage/fury
  swarm, the 15-sprite chicken compositor, the enemy-disguise flip-book, the
  half-height CS tables — a full alternate player character. **Stays parked**
  (DEFERRED:459 quest-2 bundle; DevDash stays dim). The Halloween
  `(!Disguise_enabled || Halloween1_enabled)` guards live INSIDE is_cucco
  code — a no-op without the spell. The complete constant tables are banked
  in the agent research (this plan's history) if it ever un-parks.
- **The Bulblin/MASK arm** (items bit 512 arming the disguise in `_Bulblin`,
  enemy-suppression/door/music/"???" deltas): TownB — already CLOSED
  out-of-scope (DEFERRED:267-274). Only the Halloween 7-town arming ships.

## GM ground truth (leader-verified where marked ✔)

- **Arming** (g_Room_Start.gml:239-255): `Disguise_enabled = 0` every room
  start; then `_ROOM_A` + town_name gates — `_Bulblin` + items&512 (OUT), or
  `Halloween1_enabled` + town ∈ {_Rauru, _Ruto, _Saria, _Mido, _Nabooru,
  _Darunia, _New_Kasuto} → 1.
- **Disarm** (g_Room_Start.gml:788-804): a room whose tile-depth layer names
  contain `BREAK_` or `BURNABLE` drops the disguise (combat/puzzle rooms).
- **Mid-room resets** (GameObject_create.gml:77,120-125): spawning a
  non-hold ITEM or an ancestor-147/149 projectile drops it. With the attack
  blocked the PC can't shoot; item spawns in towns = the gag/candy drops —
  handled with the Halloween slice (recorded below).
- **Head variant** (PC_Room_Start.gml:88): `Disguise_Head_idx =
  irandom(Disguise_Head_COUNT-1)`, COUNT = 2 (PC_init.gml:176) — re-rolled
  per room entry.
- **Pose clamp** ✔ (PC_udp.gml:10-14, non-rando branch): while disguised,
  `Draw_behavior ∉ Disguise_dl_behaviors` → forced `behavior_CROUCH`.
  Disguise_dl_behaviors = [IDLE, WALK1, WALK2, WALK3, CROUCH]
  (PC_init.gml:177-182) = skin columns 0-4.
- **Attack block** ✔ (PC_update_attack_1.gml:14-17): `if (Disguise_enabled)
  exit` — UNQUALIFIED (human Link in costume cannot attack; the port's
  NPC-talk path is upstream of the player attack and unaffected).
- **The draw** ✔ (draw_pc_skin.gml:44-66 atlas branch; :87+ file branch is
  parallel):
  - shield row SKIPPED (`if (!_USE_DISGUISE)` guards the shield draw);
  - body from `_Row_Body0(1 + sign(_USE_DISGUISE))` → **Body02 (atlas row
    3)** at the (clamped) behavior column 0-4;
  - the HEAD overlay: same Body02 row, column `5 + Disguise_Head_idx*5 +
    behavior_col` → cols 5-9 = head style 0, 10-14 = head style 1;
  - sword row still drawn (unconditional).
- **Atlas census** ✔ (leader PIL pass): the port's shipped
  pc_skin_link01.png row 3 is FULLY populated — body poses cols 0-4
  (173-213 px), head-0 cols 5-9 (102 px), head-1 cols 10-14 (137 px).
  **Zero asset work.** Custom skins share the 16x7 layout → the same row
  math applies to file-backed sheets.
- **Palette**: GM swaps the PC palette to `PI_DISGUISE_PC`
  (update_Pallete_1a.gml:41-50), a data-resolved room-palette slot
  (p_init.gml:139-141). The port draws the skin TRUE-COLOR through the 5
  W/R/B/G/Y channels (`_pal_mat`, player.gd:1096-1154) — the GM
  palette-string pipeline for the PC was deliberately replaced. The costume
  renders with the standard PC channels. **Documented deviation [P]**
  (upgrade path: resolve the DISGUISE_PC slice from the scene pal data if a
  playtest wants the tint).

## Port design

- **`scripts/halloween.gd`** (H1 of HALLOWEEN_THEME_PLAN pulled forward so
  the costume is user-testable): `class_name Halloween`, `static var
  enabled`, the GM date default (`Time.get_date_dict_from_system()`:
  month == 10 && day == 31, g_Create.gml:55), pref `_Halloween01` with the
  ABSENT-KEY-KEEPS-DATE-DEFAULT semantics (load_game_pref.gml:133-137), and
  the OTHER row "IT'S HALLOWEEN?" YES/NO, desc "THIS MAY BE SLIGHTLY
  SPOOKY", after the dbljump row (GM order has the parked ANARKHYA row
  between — recorded deviation), eager save, no live re-theme.
- **player.gd**: `disguise_enabled := false` (static? no — instance, reset
  per room entry by main), `disguise_head_idx := 0`; the attack gate at the
  attack_1 entry; the draw-time pose clamp + the row swap + head overlay in
  `_draw` (both the atlas and the PCSkins file-backed path — the column/row
  math is layout-shared).
- **main.gd arming**: at side-scroll room entry (the populate seam), mirror
  g_Room_Start: reset to 0; if `Halloween.enabled` and the scene is a street
  /house room of one of the 7 towns → 1 + re-roll head idx; then the
  BREAK_/BURNABLE disarm via the scene's break/burn grids (the port's
  extracted equivalents of the layer-name scan). Town identity from the
  port's existing town mapping (resolved at coding time from the music/NPC
  town tables).
- **Mid-room resets**: the item-spawn reset lands with the Halloween
  candy-house slice (the only town item spawner); recorded open here.

## The changes
- [x] D1. scripts/halloween.gd (flag + date default) + the OTHER row +
      pref `_Halloween01` (absent-key semantics) + save/load/apply wiring.
- [x] D2. player.gd: disguise fields + attack gate + draw (pose clamp, row
      swap, head overlay; atlas + custom-skin paths).
- [x] D3. main.gd: per-room-entry arming (7 towns, Halloween-gated) +
      head-idx re-roll + the BREAK_/BURNABLE disarm.
- [x] P. pins: hw_ date-default + pref-absent semantics; dg_ pose-clamp
      table (the 5 allowed behaviors), the head-column math (5 + idx*5 +
      col), the attack block, the disarm rule, the arming town list, the
      atlas row-3 population census.
- [x] V. imports + suite 7/7 + soaks (TownA street w/ flag forced:
      costumed Link walks/crouches, can't stab, talks fine; flag off = zero
      delta; a BREAK-tile room disarms) + export + DEFERRED (tick the
      "Halloween PC arm" defer INTO this ship + record the cucco-mode
      boundary + the palette [P]) + HANDOFF + memory.

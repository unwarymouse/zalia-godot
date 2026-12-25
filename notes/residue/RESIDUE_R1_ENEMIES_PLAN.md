# Residue sweep R1 — enemy/boss leftovers (plan of record)

Researched + coded 2026-07-10 (session 28 tail, R1 agent). Six DEFERRED items:
Tyell intro, Wosu far-cull, and four Batch-3 boss-draw sub-gaps (DEFERRED.md:30,
:60, :66 tail). Fence: this run owns enemy_tyell.gd, enemy_ground.gd,
boss_rebonack.gd, boss_gooma.gd, boss_shadowlonk.gd, boss_barba.gd,
boss_thunderbird.gd + this doc. main.gd / probes / DEFERRED.md edits are
PROPOSED in the run report, never applied here.

Change class: fidelity batch (class 1) — every item FELT; eyeball list in the
run report. All GML citations re-read from `extracted/code/` this run.

---

## Item 1 — Tyell intro (Great-Palace camouflaged bricks)

**STATUS: SHIPPED (IDL1 128f intro gate PARKED — probe-fence conflict, exact
patches in the run report).**

Ledger: DEFERRED.md:30 "Great-Palace Tyell intro sequence." Port shipped a
Phase-E approximation (PORT_GAP_AUDIT.md:207-217) with documented deviations;
this item closes the intro/camouflage gaps.

### GML ground truth

- `Tyell_init1.gml` — sub-state enum IDLE1(1)/LAUNCH_COUNTDOWN(2)/AIM(3,
  unused)/ATK1(4)/ATK2(5)/BREAK(6)/DONE1(7)/DONE(8); `UNIQUE = 160` (:16);
  `IDL1_DUR = 128` (:20); `ATK_DELAY1_DUR = 16` (:23);
  `LaunchCountdown_DUR = 80 + irandom(64)` (:24); `AIM_SPD = 16` (:31);
  `AGRO_DIST = 192` (:32); `ATCK_SPD = 48` (:33); `ATK_LEVEL = irandom(1)`
  (:34); `DEPTH_BG = 128` (:3). RISE_*/HOVR/aim_* (:26-30) are dead vars —
  never read by Tyell_update.
- `Tyell_init2.gml` — (:1-4) `with (TyellManager) other.AGRO_DIST = AGRO_DIST`
  → **a manager overrides the Tyell's AGRO_DIST to the manager's 256**
  (TyellManager_init1:2). (:12-28) `_Data01<n>` spawn extra overrides DEPTH_BG
  (EastA_022 rows carry `_Data01144`). (:29-41) dg_anim: frame durs/ts/tsrc =
  [1, ts7, "90919293"], [8, ts7, "94959697"], [8, ts7, "4F4F5F5F"],
  [1, ts0, 0]; hex strings pack little-endian per byte (:42-60) so quadrant i
  gets byte i: intact = 0x90,0x91,0x92,0x93 (atlas col 0-3, row 9 of
  background 7 = `ts_Man_made_1a_WRB`, extracted/meta/backgrounds.json),
  cracked = 0x94-0x97, dust = 0x4F/0x4F/0x5F/0x5F. (:61-72) THE DISGUISE:
  4× `tile_change_1a(DEPTH_BG, xl|xl+8, yt|yt+8, 7, tsrc_i, SOLID=1,
  UNIQUE=160, HIDDEN=1)` — writes dg_solid=1 + dg_RmTile_Break=160 + the real
  brick tile art (hidden-in-dark). (:73) `timer = IDL1_DUR`.
- `tile_change_1a.gml` — solid write (:20-23), break-registry write for code
  160 (:32-36), tile art add (:44-52), hidden flag (:53-56) →
  `tile_visibility.gml`: hide-bit1 = invisible only in DARK rooms.
- `TyellManager_init1.gml` — `AGRO_DIST = 256`, `Activated_MAX = 1`.
- `TyellManager_update.gml` — per frame: count live LAUNCH_COUNTDOWN Tyells
  within 256 of the pc (:9-24, pruning dead/launched from dl_inst); if
  count < 1, collect IDLE1 candidates that are **fully on-screen**
  (`ocsHV4` = ocs==0, ocsH3+ocsV3) and within 256, **shuffle**, promote
  (:33-57). A LAUNCHED Tyell leaves the count immediately (pruned on
  sub_state != LAUNCH_COUNTDOWN) → the next brick can arm while one flies.
- `Tyell_update.gml` — (:2-10) while IDLE1/COUNTDOWN: if
  `dg_RmTile_Break[xl>>3, yt>>3] & 255 != 160` (the disguise tile was smashed
  by the normal break-block pipeline) → timer=0, DONE1 (silent death, no poof:
  DONE1→ GOB_update_data_defeated → DONE → state=0, :174-195). (:11-58) while
  ATK1/ATK2: leave-room check `rectInRect(xl,yt,ww,hh, cam rect)` → DONE1;
  `cs & 112` (body 16 / sword 32 / proj 64) → if body, damage the PC
  (enemy_collide_pc_body), stop `_StrikeEnemy`, play `_BlockBreak`, BREAK
  (:19-32); ATK2 additionally scans its 9 body sample points
  (3×3 over 16×16, border cells excluded) — **a solid cell that is NOT in the
  break registry** shatters it (:33-58: flying Tyells pass THROUGH breakable
  bricks). (:72-106) COUNTDOWN: gated on `timer` (the IDL1 128) AND
  dist ≤ AGRO_DIST (countdown PAUSES out of range, never resets), then
  LaunchCountdown_timer-- to 0 → aim: ver 1/3 vertical, ver 2 horizontal
  (`AIM_SPD * -sign_(axis diff)`; ver 3's hspd line is dead code after
  `break`), `Tyell_update_1()` clears the disguise (art + solid; the 160
  break value is left STALE — inert because solid=0 gates the smash),
  can_draw_self=1, timer=AGRO_DUR(0), ATK1. (:107-143) ATK1: glide 1 px/f on
  the aim axis until **exact equality** with the target
  (`!((target - pos) * sign8b(spd))` is an ==0 test → overshoot = it keeps
  flying and exits the room: dodgeable); horizontal case snaps x=pc.x; then
  perpendicular charge at 48 (3 px/f) armed with a 16f delay; vertical target
  = `pc.y - 8 (+16 if ATK_LEVEL)`. (:144-157) ATK2 flies straight.
  (:158-173) BREAK: dg_anim frame ladder 1/8/8/1 → timer=32 → DONE1.
- `Tyell_udp.gml` — can_draw_self only in ATK1/ATK2/BREAK.
- `Tyell_draw.gml` — 4 8×8 quadrants of the current anim frame from ts 7,
  `pal_swap_set(palidx)`; quadrant offsets (drawX−8|+0, drawY−8|+0) with
  drawX/drawY = centre (placement 531 spr_Placement_16x16, origin 8,8).
- Data rows: `GameObjectData_Create.gml:1310-1313` — Tyell01/02: atk_lvl 1,
  hp_idx HPbf(31), respawn RSPd(3), react_sword SWDa(255), **react_proj 0**
  (beams pass through), xp 0 (combat.json "Tyell").
- Spawns: 28 Tyell + 3 TyellManager, all PRIO — EastA_022 (ver 1, pal BGR2,
  `_Data01144`), PalcG_031/035 (ver 1, pal BGR1) (godot/data/spawns.json).

### Port gaps found (enemy_tyell.gd, verified this run)

1. Disguise = invented spr_Block_02a + private solid footprint + self-detected
   glove smash — NOT the real tile registry. GM camouflage art (ts7 0x90-93),
   the real break pipeline (TileWorld.write_tile / tick_break / smash_block —
   all public, FallingBlock precedent), and the smash-detection via the break
   grid are all available.
2. AGRO_DIST 192 (manager override 256 missing — all 3 rooms have managers).
3. Promote = nearest-idle + counts ALL non-idle (GM: random shuffle among
   fully-on-screen candidates; count = COUNTDOWN-state within 256 only, so a
   flying brick frees the slot immediately).
4. ATK1 crossing = reached/passed (GM: exact equality — overshoot dodgeable).
5. Flying brick: sword/body contact does NOT break it (only walls do); body
   contact damages but never shatters. GM cs&112 → both break.
6. Break visual = generic GameObj poof (GM: 3-frame brick crumble drawn by the
   Tyell itself + 32f invisible corpse + SILENT removal — no poof, no XP).
7. ATK2 wall scan = cs-based (GM: 9-point scan skipping break-registry cells).
8. Off-room exit uses ±32 fudge (GM: exact room-rect overlap).
9. z_index 20 (draws UNDER the runtime tile layer 40; GM depth −26 = sprite
   band) → 48.
10. react_proj unset (GameObj default) → set 0 per the data row.
11. IDL1_DUR 128 intro gate missing (no launch in the first 128f after spawn).

### Intended change (enemy_tyell.gd rewrite)

- With a TileWorld (`get_parent().get("world")`): disguise via 4×
  `write_tile(px, py, "ts_Man_made_1a_WRB", 0x90..0x93, 1, 160)`;
  IDLE/COUNTDOWN self-check `world.break_tiles[top-left] & 255 != 160` →
  silent defeat (record_kill + free, no poof). Launch clears solid via
  `write_tile(px,py,"",0,0,0)` (break value left stale = GM) + art via
  `world._erase_runtime_cell` (underscore call flagged in the report).
  Detached fallback (probes, no world): current footprint + glove
  sword-scan smash model retained.
- Manager pass (GM TyellManager_update) run once per frame by the group's
  first live member: count/candidates/shuffle per GML; AGRO 256; detached
  fallback = self-promote on dist ≤ 256 (no view ⇒ on-screen).
- COUNTDOWN pause out of range; launch aim per ver; ATK1 equality crossing +
  x snap; ATK2 16f delay + straight flight; contact (sword/body) and the
  9-point wall scan (skip break cells, skip border cells) → BREAK with
  `_BlockBreak`; GM crumble frames [1× 0x90-93, 8× 0x94-97, 8× dust, done]
  self-drawn from the TileDB atlas with the room bgr1 material; 32f corpse →
  silent removal. Off-room = exact rect.
- **PARKED**: `timer = IDL1_DUR (128)` at spawn — the existing probe literal
  (probe_enemy_ai.gd:1490-1493 launches on the tick after `countdown = 0`)
  would go red, and probe files are fenced. Exact probe patch + the 1-line
  init are in the run report for the leader to land atomically.
- **Deviations kept (documented)**: spawn `pal` (BGR2 in EastA_022) and
  `_Data01144` depth are not threaded by main.gd (fenced) — disguise + brick
  draw use the room bgr1 material / single runtime layer, like FallingBlock;
  exact 1-line main.gd thread proposed in the report. Dark-room hidden-bit1
  on the disguise tile not modeled (runtime layer has no hide meta;
  pre-existing FallingBlock convention).

Probe pins to PROPOSE (report): AGRO 256, equality-overshoot, break-registry
disguise, crumble timing 1/8/8/+32.

---

## Item 2 — Wosu far-cull

**STATUS: SHIPPED.**

Ledger: DEFERRED.md:60 — off-screen Wosu keep counting against the spawner
cap 4; streams stall.

### GML ground truth

- `Wosu_update.gml:2` calls `GOB_update_2()` every frame.
- `GOB_update_2.gml:13-22` — when NOT on-screen (`ocsHV1` false: ocsH1 &&
  ocs<224), runs `GOB_update_2b()`.
- `GOB_update_2b.gml:1-4` — `is_ancestor(object_index, 23)` (GOB1 = all
  enemies) && (dk_spawn undefined OR no "_PRIO" in it) && `in_despawn_dist(id)`
  → `GOB_despawn(id)` (state=0 → slot freed; `_Spawn_Permission` re-armed for
  datakeyed spawns).
- `in_despawn_dist.gml` — `x < g.view_xl_og - 352 || x > g.view_xr_og + 352`;
  `update_view_og.gml:3-4`: view_xl_og = clamp(pc.x − 128, cam_xl_min,
  cam_xr_max − 256), view_xr_og = view_xl_og + 255.
- Wosu x = xl + 8 (spr_Wosu1/2 origin 8,16, extracted/meta/sprites.json);
  pc.x = pc.xl + 8.
- Spawner cap: `Spawner_Wosu_update.gml:1-13` — instance_number(WosuA) ≥ 4 or
  live-state count ≥ 4 blocks the stream. The despawn is what frees it.

### Port gap + intended change (enemy_ground.gd)

`_tick_wosu` has no far-cull. Add the GM band check at the top of the Wosu
tick for **spawner-fed Wosu only** (`spawn_idx < 0`): data-spawn Wosu are
PRIO (exempt in GM) or PRXM (owned by main's `_tick_prxm` despawn/re-arm
bookkeeping at 592 — freeing those here would mis-record rt-0/2 kills in
`_area_dead`). Cull = `queue_free()` (the spawner's group count and
`_live_children` prune see it; ≤1-frame slack, same as GM's ≤4-frame corpse).

Probe pin to PROPOSE: band literals (pc.x−480 / +479 unclamped edges).

---

## Item 3 — Rebonack phase-2 riderless horse

**STATUS: SHIPPED (explosion mirror scaled to the port knight's actual poof —
see note).**

Ledger: DEFERRED.md:66 tail — "behavior=1 keeps hovering + mirrors the
knight's explosion, RebonackA_draw:34-52 — port hides it."

### GML ground truth

- Dismount (`RebonackA_update.gml:143-179`): at hp < HP_CUE the knight (obj
  30) spawns; the RebonackA instance becomes the horse:
  `hspd = (16 * facing_dir) & 255` (:174 — 1 px/f drift), `behavior = 1`
  (:175), `phase = 2`, hp = 1.
- Phase-2 tick (:38-50): update_EF11 + `GOB_shield_collision_1a()` (the horse
  still CLANKS sword hits) + `RebonackA_update_hover()` (
  `get_hover_y_adj(2)`: every 4th frame y += sign_(counter1 & 16) — ±1, a
  32f triangle bob) + `updateX()` while the knight is alive-normal. NO body
  damage to the PC in phase 2 (:51-57 is phase-1 only).
- Off-screen park (:181-184): `!ocsH1(id)` (all 6 x points off: with ww_=16,
  fully off = x+16 ≤ viewXL or x−16 ≥ viewXR) && phase 2 → phase 3 (hidden:
  udp `can_draw_self = phase == 1 || 2`; no path back to 2).
- Removal (:185-205): knight state_DROP timer 1 (death chain finishing) or no
  ArenaGate → phase 4 → pc_lock 0, defeated, state 0.
- `RebonackA_udp.gml:16-30` — behavior 1 ⇒ `Back_sprite = Back_SPRITE2` (316
  spr_Rebonack_2b, empty saddle) and `Rider_sprite = 0` (no rider).
- Draw (`RebonackA_draw.gml:11-34`): phase 2 draws (riderless) while
  `ocsH1 && reboB alive-normal`, or while the knight explodes with
  `reboB.timer >= g.BOSS_DEATH_FLASH_CUE` (104, g_Create:1948) — and only
  while `Explode_counter < Explode_DURATION >> 1` (32 >> 1 = 16,
  RebonackA_init2:13).
- Explosion mirror (:35-53): while the knight is state_EXPLODE and
  `Explode_counter < 32`, every live BossExplosion anchored to the knight is
  re-drawn at the horse's position with the same relative offset, at BOTH
  xScale +1 and −1; Explode_counter += 1 per exploding frame.

### Port gap + intended change (boss_rebonack.gd)

`_dismount()` calls `hide()`; the dismounted branch waits for the knuckle and
frees. Change: keep the horse VISIBLE — riderless art (2b asset exists),
GM hover bob, 1 px/f drift while the knuckle lives, sword-clank (no damage
either way), park when fully off the port view (480 wide, pc-centred clamp —
the port view model), and at the knight's death mirror **the knight's actual
explosion** for up to 32 frames (body hidden after 16). Port note: the
port's dismounted knight is a plain EnemyWalker whose death is the standard
13-37f enemy poof, NOT GM's 255f boss shower — the mirror mechanism is
GM-exact but its duration is bounded by the knight's real explosion; the
missing knight boss-ceremony is recorded in the report as a proposed new
DEFERRED entry.

---

## Item 4 — Gooma ver-2 overlay sprite 365

**STATUS: ALREADY-CLOSED (dead code in GM — no port work; ledger correction
proposed).**

Ledger: DEFERRED.md:66 tail — "Gooma ver-2 overlay 365 (mod_Gooma_Projectile_1)".

Evidence: the overlay draw (`Gooma_draw.gml:9-30` — flame sprite 365 on the
flail ball, flickering mirror `sign_(counter1 & 4)`, PI_MOB_ORG) is gated on
`g.mod_Gooma_Projectile_1`, and the shipped build sets
`mod_Gooma_Projectile_1 = 0` (`init_mod_control_props.gml:185`; source
comment `ZALiA-src/scripts/init_mod_control_props.gml:485` — "OG, no
projectile", the 1/2 variants commented out). No other assignment exists in
the extraction (full grep this run). The same gate kills the ver-2 throw
logic (`Gooma_update.gml:55+`) and init (`Gooma_init2.gml:51+`). The port's
missing overlay is therefore GM-exact. boss_gooma.gd untouched.

---

## Item 5 — ShadowLonk stun strobe

**STATUS: SHIPPED (stun mechanism + strobe + GM death-fall; the invented
explosion-ceremony death removed — FELT).**

Ledger: DEFERRED.md:66 tail — "ShadowLonk stun strobe (ShadowBoss_udp:12-17)";
boss_shadowlonk.gd:161-162 documents the gap in-code.

### GML ground truth

- Strobe (`ShadowBoss_udp.gml:9-16`): while `g.boss_stun_timer` runs, palidx
  alternates every 2 frames (`(t >> 1) & 1`) between `PI_MOB_BLU` and
  palidx_def (PI_MOB_RED, ShadowBoss_init2:3).
- Hit (`ShadowBoss_update.gml:229-249`): sword-vs-body → `hp--` (one point
  per hit regardless of sword power; hp = dl_HP_DEFAULT[6] = **8**,
  ShadowBoss_init2:13-14 + init_data_hp.gml row 6 + its ds_list_copy tail —
  the port's `set_vitals(16, …)` ÷ sword_power model is corrected to 8 unit
  hits); hp left ⇒ `g.boss_stun_timer = 24` + `timer3 = 56` (re-hit lockout);
  hp 0 ⇒ `boss_stun_timer = 255` (the DEATH). Both: knockback
  `hspd = (10 * -dir_to_pc) & 255` (0.625 px/f away), `vspd = 253` (−3
  whole-px launch, updateY2 space), ogr = 2, attack cancelled, sound
  `_PC_Damage` (NOT _StrikeEnemy — he takes PC sounds).
- Stunned frames (`ShadowBoss_update.gml:31-46`): behavior = the PC DAMAGE
  pose; physics only via `ShadowBoss_update_1` (face the pc, updateX,
  `updateY2(GRAV_ADD=60, TERMINAL_VELOCITY=4)` — **no ground collision**, so
  the 255 death-stun falls THROUGH the floor); while `(t & 143) == 128`
  (t = 240,224,…,128) `_PC_Damage` repeats; `yt >= max(256, rm_h)` →
  defeated + state 0 — **no explosion, no music stop, no XP** (the
  Triforce cutscene owns what follows — W8's scope).
- `boss_stun_timer` decrements once per gameplay frame
  (update_game_timers.gml:30-32).

### Port gap + intended change (boss_shadowlonk.gd)

No stun exists; hits go through `hurt()` (_StrikeEnemy + white flash) and
death runs the invented is_boss 127+255 explosion ceremony. Change: manual
hit handling per GML (bypass hurt()): stun 24 / death 255, knockback bytes
verbatim, `_PC_Damage`, re-hit lockout 56 (hurt_cd), stun frames = damage
pose (atlas col 10, player.gd:972) + face-the-pc + updateX + update_y2(60,4)
with no ground clip + no contact damage, strobe = material swap to a
MOB_BLU-mapped skin material every 2 frames (`(stun_t >> 1) & 1`), death fall
off the room → silent removal (dead + free; gates_enabled is already false).
The 1000-XP grant and explosion are removed per the GML (report: FELT).
Port notes: the atlas' 5th coding color (#FFFF00) folds to BLU slot 1 in the
strobe material (GM palettes are 4-slot); the port's normal-path gravity
(72, 5) is a pre-existing deviation outside this item (GM uses 60, 4 — the
stun path uses the GM values).

---

## Item 6 — Node2D bosses miss the dark-room mob material

**STATUS: SHIPPED for boss_barba.gd + boss_thunderbird.gd (boss_ganon*.gd
carry the same gap — fenced to W7; report note).**

Ledger: DEFERRED.md:66 tail — "Node2D bosses use the LIT mob material (no
dark-room dimming path)."

### Ground truth

- GM dims EVERY GOB in dark rooms: `GO_add_palidx_set` appends PI_LIT1/PI_DRK1
  to every palette index unless `GO_pal_qual_lit()` (EXPLODE/DROP or the
  always-bright families: Blaze/Item/ElevA/LoDoA/ReFaA/FiRoA/Torch/Fireball/
  Flame — LIGHTING_DARK_ROOMS_PLAN.md §1.3 [V]). Bosses are NOT exempt.
- Both rooms are dark class 1 (godot/data/dark_palettes.json scene_dark:
  PalcF_033=1 Barba, PalcG_021=1 Thunderbird), so with the candle the fight
  runs at brightness 1 → GameObj bosses dim, Node2D bosses today stay lit.
- Port mechanism: `GameObj.room_dark_level` static (main.gd:2384) +
  `game_obj.gd::apply_mob_palette` builds dark materials from
  `Palette.dark_mob_colors(lvl, idx)` with the brightness-1 nuance
  `dark[0] = lit pal[1]` (update_scene_palette:6-12 citation in-code). The
  main re-apply sweep (main.gd:2395-2399) only reaches GameObjs, so the
  Node2D bosses must poll — the TileWorld `_process` brightness-poll pattern
  is the established precedent.

### Intended change (boss_barba.gd, boss_thunderbird.gd)

Per-file: `_pal_idx` ("ORG" / "RED"→"BLU" on wound), `_mob_mat_for(idx, lvl)`
static (lvl < 0 → `Palette.mob_material(idx)`; else a cached ShaderMaterial
from `Palette.dark_mob_colors` with the b1 W←lit-R nuance), a light poll at
the top of tick re-selecting the material when `GameObj.room_dark_level`
changes. Thunderbird's wound flip routes through the same helper. The death
ceremony draws LIT (GM GO_pal_qual_lit exempts EXPLODE/DROP).

---

## Verification record (2026-07-10, this run)

Full 7-probe suite, zero `SCRIPT ERROR` lines, all tokens printed, 0 FAILs
(`failed loads: 0` in probe_load_all is the summary line, not a check):

| probe | verdict | OK lines |
|---|---|---|
| probe_enemy_ai | ALL ENEMY-AI CHECKS PASSED | 593 |
| probe_palace | ALL PALACE CHECKS PASSED | 347 |
| probe_services | PROBE_SERVICES_OK | 97 |
| probe_player | PROBE_PLAYER_OK | 96 |
| probe_overworld | ALL OVERWORLD CHECKS PASSED | 163 |
| probe_load_all | PROBE_OK (663 scenes, 0 failed, 0 unresolved) | — |
| probe_ui | PROBE_UI_OK | 220 |

Soaks (`--scene=X --play --frames=600/700`), all QUIT lines present, zero
script errors: PalcG_031 + EastA_022 (Tyell disguise through the real
pipeline; markers=0, enemies 13/19), PalcA_005 (SpWoA Wosu stream + far-cull
path), TownA_007, PalcF_033 (Barba dark), PalcG_021 (Thunderbird dark),
PalcG_064 (ShadowLonk spawn + set_combat), PalcC_012 (Rebonack). Every
spawned Godot PID reaped by WaitForExit (no strays; concurrent agents' runs
untouched).

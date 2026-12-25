# Dripper host mechanic: Drop landing -> Bot + rando pool (task #204, session 40 — SHIPPED)

STATUS: `[ ]` open · `[~]` coded, unverified · `[x]` verified.

## D0 — Ground truth (read pass, all cited)

### The spawner (obj 123 `SpDrA`, parent SpawnerHostile; Spawner_Drop_*)
- Census (data/spawns.json): **84 rows in 38 rooms** — 80 ver 1, 2 ver 2,
  2 ver 3 (EastA_135 + 1 more). MazIs/PalcZ heavy. **NO `_Luck` data is
  authored anywhere** -> luck = 0 game-wide (clamp 0..1, init2:124-145).
- init2: TIMING = 64 (ver 2: 256, counter pre-advanced to TIMING-64 so the
  first flame fires 64f in, :183-191); ver switch (:158-168): ver 1 (default)
  -> projectile obj 235 `Drop`, ver 2 -> obj 238 **`Flame1`** (a dripping
  floor-flame), ver 3 -> per-shot 50/50 (update:28-40, irandom(1)).
  Activation: `_PRIO` dk instant, else spawn-distance rect / qual_spawn_3a
  (:192-210) — the port keeps its existing spawner proximity proxy
  (recorded family dialect).
- update: counter++ each frame; fire when `!(counter & (TIMING-1))`; needs a
  free GOC slot (avail_uidx_goc(32)); `_RAND = rand()` (the per-frame
  dl_RandomOG table via update_idx -> port `GmRandom`), `_CHANCE = (8 >>
  luck) - 1` = 7; `!(_RAND & (_CHANCE << 1))` (& 14, 1/8) -> counter +=
  TIMING >> luck (a cadence hiccup, :20-25). Spawn at `(xl+4, yt + 2 +
  ((xl+4)&255 < 4))` with hspd = 0, vspd = 0, is_from_spawner, and — **Drop
  only** — `control = _RAND & _CHANCE` (:41-52). control==0 is 1-in-8.
- The 4-tile drip-source overdraw (init2:1-123 TILESET/_ts_nums +
  Spawner_Drop_draw) is a cosmetic layer over the room art -> **DEFERRED**
  (new row; the port draws no spawner body today).

### The Drop projectile (obj 235, parent ProjectileHostile)
- Data row (GameObjectData_Create:1404-1406 + combat.json): sprite 382
  `spr_Drop1` (asset already in assets/sprites_all), atk_lvl **1**, react
  all 0 (sword-inert), shield class **PSa4** (0x010101 — same as flame1).
  Palette: **RED while control != 0, BLU when 0** (usd_Drop:3-10 — the blue
  drips are the live ones). init_Drop: vspd_adj = 1 (gravity), control = 7
  (non-spawner default; unreachable — obj 235 has ZERO data spawns).
- update_Drop:131-144 (falling): vspd = (vspd+1)&255, move, despawn when
  off-view-H or `(yt+8) > cam_yb_max()`; hazard via Projectile_collision_1a.
- **Landing** (`collisionProjCS(0,0)` = the centre cell goes solid, :1-130):
  - Convert when `!control && available_update_idx_gob(32) != -1 &&
    from_spawner_count() < 6` (from_spawner_count = live GameObjectB with
    is_from_spawner, gml_Script_from_spawner_count).
    - Target: obj 52 `Bot_A` ver 1; under `_Randomize_Enemy_Spawner` the
      `_Dripper_Difficulty` tier ladder re-rolls it (:7-33) — **verbatim ==
      `RandoData.pool_roll("dripper_tiers")`** (shipped #203; same 1/128,
      1/64, 1/8 gates + COUNT>1 keep-vanilla).
    - Placement (:35-70): the generic spawner-entry block runs first (edge
      xl from Input.heldH/rand — matters only for the facing), then is
      overridden: `_xl = drop.xl`, `_yt = get_ground_y(drop.x, drop.y, -1,
      drop_row) - hh` — the -1 scan runs UP out of the embedded floor cell
      and returns **the floor surface** (GML `>0.5` truthiness: for
      DIR=-1 the inner branch is `_is_in_solid`, so the first solid->air
      transition returns `(row+1)<<3`; sign_(-1) = -1). Facing: vanilla =
      dir_to_pc from the screen-edge intermediate (== toward the PC from
      the held/rolled view edge); rando = `dir_to_pc_` at the final spot +
      exact-x `set_xy(other.x, y)` (:63-70).
    - Velocities (:71-107): Ra__A family (obj 84) gets its homing-dive
      entry; everything else NOT in dl_RandoEnemy_OBJVER2 (g_Create:1994-
      2001: Boon0101, BubbA01/02/08, GiruA01, Moa_A01/02, Moa_B01, MobyA01,
      Ra__A01/02/03) and not FokuA(61)/WosuA(96) hops: hspd = (8*facing)&255,
      vspd = 224; `!uses_vspd_sub` -> 254 (census: only LowdA + MegmA in the
      roster, Lowder_init2:4/Megmat_init2:4); MegmA(77) override 251 +
      (rand()&1).
    - Family overrides (:108-119): Bot_A(52): HP_IDX = 4 -> hp =
      **live dl_HP[4]** (= 4 vanilla; the R4a live ladder under stat rando)
      + counter = 255; StalA(88): spawn anchor = landing spot, counter = 1.
    - Then the Drop despawns silently (state = 0).
  - Else (control != 0, or no slot, or >= 6 from-spawner): state_EXPLODE,
    disintegrate_counter = **242** (the 14f flash; port start_disint(242)).

### Port dialects (recorded)
- Spawner activation = the port proximity proxy (existing family dialect);
  no per-spawner child cap for the drop lane (GM has none — the GOC pool +
  the <6 conversion gate are the caps). SPAWNER_MAP cfg cap/interval unused.
- `available_update_idx_gob(32)` -> live GameObj count in "enemies" < 32.
- `from_spawner_count()` -> new "from_spawner" group: tagged on every
  spawner-emitted **GameObj** (the existing drop_class=0 sites) + dripper
  conversions. Projectiles (goc) never counted, GM-true.
- Ra__A homing-dive entry velocities SKIPPED — the port Ra brain re-derives
  its cycle on tick 1; transient-frame dialect (rando-only path).
- Bot `counter = 255` / StalA `counter = 1` map to the port brains' own
  cadence fields where exposed; recorded as dialect if not.
- The vanilla facing's Input.heldH edge pick uses GameInput.held L/R + a
  GmRandom bit (the townsfolk-spawner idiom).

## Execution

- [x] D1 (SHIPPED session 40) projectile.gd: new kind `"dripdrop"` — spr_Drop1 art, RED/BLU by
      `control` (mob materials), vspd_adj gravity fall (GM order: land-check
      FIRST, else gravity+move), atk 1 + PSa4 shield row, despawn below
      camera; landing -> host `dripper_convert(self)` when control==0 (drop
      then frees silently) else start_disint(242). (Conversion
      gating detail: the <6/32 gates fall through to disint — dripper_convert
      returns false -> flash.)
- [x] D2 (SHIPPED session 40) spawner.gd: `_tick_drop(player)` GM-verbatim (TIMING 64/256 by
      emit_ver + the ver-2 counter pre-advance, GOC gate, GmRandom _RAND,
      &14 cadence hiccup, ver 1/2/3 projectile pick, spawn offsets, zero
      speeds, control roll); the old `"drop"` placeholder branch removed
      from _emit ("bubble" stays). (Also: "from_spawner"
      group tags on the GameObj emit sites.)
- [x] D3 (SHIPPED session 40) main.gd: `dripper_convert(drop) -> bool` +
      the probe-testable statics `drip_entry_velocity` / `drip_ground_y` — gates (enemies<32,
      from_spawner<6), vanilla Bot_A/1, rando `_Randomize_Enemy_Spawner` ->
      pool_roll("dripper_tiers"), ground placement via the solid grid
      up-scan, facing (vanilla edge / rando dir_to_pc_), the velocity
      block (OBJVER2 + FokuA/WosuA skip, LowdA 254, MegmA 251+bit, others
      224/hspd 8), Bot hp=StatTables live dl_HP[4] + hop counter, StalA
      anchor, "from_spawner"+"spawned" tags.
- [x] D4 verify (DONE session 40): probe pins (probe_enemy_ai dp_): spawner cadence fire +
      hiccup, control roll, flame1 drip ver-2 zero-hspd, ver-3 pick domain,
      drop fall/land -> EnemyBot hp 4 on the floor at drop x, control!=0 ->
      disint 242, from_spawner 6-cap, rando pool gate. Suite 7/7 zero
      SCRIPT ERROR; soak a drip room (PalcZ_002 + EastA_135 ver-3);
      export; DEFERRED:576 tick + new cosmetic drip-source row; HANDOFF +
      memory. SHIP RECORD: 19 dp_ pins green (velocity policy x6, ground
      scan x3, pool data, cadence/control/GOC x6, landing handshake x3);
      suite 7/7 ZERO SCRIPT ERROR (the one "FAIL" grep hit = the pol_ zora
      message text); soaks (--quit-after 2700 + --play — NOTE: without
      --play a --scene boot is the map VIEWER, no gameplay; and `timeout`-
      killed runs LOSE buffered stdout — use --quit-after): MazIs_077 =
      6 DRIP converts then the 6-cap visibly holds (god-mode Bots never
      die), EastA_135 ver-3 = 3 converts, PalcG_002 ver-2 = 0 converts
      (fire-drips only, correct), PalcA_016 regression clean; build
      re-exported 2026-07-18 01:24.

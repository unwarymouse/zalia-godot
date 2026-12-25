# R7 batch — burnables system + crackles + anim-sync p2 + elevator census
# (tasks #188-191, user-set 2026-07-16)

Leader-researched directly in the GML (no agents). Every claim cited
file:line. STATUS: `[ ]` open · `[~]` coded, unverified · `[x]` verified.

## Headline corrections found during research

- **The burnables are NOT a palace system.** All 8 rooms that author a
  BURNABLE layer are outdoor forest/town rooms: MazIs_144/156/167/217/219,
  TownA_085/097, WestA_100 (census over godot/data/rm_tile_data — every
  layer is `FG02xx/FG04xx, BURNABLE_01`, all art in ts_Natural_1a_WRB).
  These are burnable BUSHES. The DEFERRED "palace system" framing was wrong.
- **#191 closes as dead data**: all 34 ElevA spawns game-wide (both quests,
  spawns.json census) carry non-empty exit_data ('40'/'80'/'4080') — zero
  decorative lifts exist. elevator.gd::_decorative_snap stays
  faithful-but-latent, like GM's unconditional Elevator_init2:15-30 code.
- **Wheep's flutter is missing, not merely desynced**: spr_Wheep_1a ships ONE
  frame; the port's `(counter & 8)` frame toggle is inert (_tex_b null). GM's
  flutter is an X-FLIP on the global counter (Wheep_udp:2
  `facing_dir = sign_(g.counter1 & 8)`).
- **Fireball2 is never spawned in shipped data** (object referenced only by
  GameObjectData_Create vuln lists) — its update_Fireball2:3 crackle is dead
  data; nothing to port. HANDOFF's "Fireball1/2" reduces to Fireball1.
- **The Pushable slide sound is a LOOP in GM**: Pushable_update:167-170
  re-triggers `_ElevatorMove` whenever it isn't playing; the port latches it
  once (`_slide_snd`). Fixed here alongside the :166 crackle.

## §1 GM burnable-system census (the ground truth)

### 1.1 Data ingest — scene_enter_add_tiles.gml
- :577-606 layer tag scan: a drawn-layer name containing `BURNABLE` with
  type suffix "01"/"02" marks each nonzero cell in `dg_RmTile_Burnable`
  (+ `_def`) with `(_depth_idx << 8) | val`.
  - :587-594 `val` from the tile's atlas cell (`_tsrc = tile_data & 255`,
    :344): **1** if tsrc ∈ {80,81,82,83,152,153,168,169,177} (the core
    bush-block art), else **3** (decoration).
  - :584 `_Burnable_pi = val(dm_tile_file[layer+"_pal_idx"], prev)` — the
    LAST burnable layer's palette index wins (default PI_BGR4 = 3,
    BurnableMgr_Create:19). Port: the layer-name digits (FG02**03** → pi 2),
    same source Palette.layer_palette parses.
- :822-855 post-pass over val==1 cells: not already solid → set
  `dg_solid`/`_def` = 1 (the bush ADDS collision); already solid →
  **downgrade the grid val to 2** (art-over-authored-solid: burning removes
  the ART but never the collision).
- :100-102 (+ BurnableMgr_Room_Start): both grids + the live-fire grid fully
  reset per room entry. The port rebuilds scenes from JSON per entry
  (SceneLoader.build_scene has no cache) — reset is free.

### 1.2 Palette — BurnableMgr_Create:19-29 + p_Room_Start:273-279
Rooms with burnables splice a FIXED palette over column `Burnable_pi` of the
room palette (every consumer of that column, clouds included — GM-verbatim):
`build_pal(W,R,B,G, Y=W,M=R,K=B,C=G)` with GM BGR ints
W=3980528→**#70BC3C**, R=2041887→**#9F271F**, B=3368551→**#676633**,
G=C_BLK1→**#010101**.

### 1.3 Ignition — BurnableMgr_update.gml:1-20 + update_1a
- :4-20: every PC projectile in `g.go_mgr.dl_goc2` (the ProjectileFriendly
  pool — the FIRE flame is the only member with `type_bits & BIT_FIR1`,
  PCProj_init_vars:12; enemy fire does NOT ignite) with state_NORMAL whose
  centre cell (`x>>3, y>>3`) has grid val ∈ {1,2} → `update_1a(clm,row,1)`
  and the projectile dies (`state = 0`, no disintegrate).
- update_1a: grid cell zeroed; a fire row appended:
  col2 counter = `176 + irandom(16)·sign_(irandom(1))` (DUR1/DUR2, Create:6-7)
  col3 spread-delay = `irandom(32) + 16` (DUR3 = min(32+16,176-16)−16 = 32)
  col5/6 x,y = cell centre `(c<<3)+4` each `± irandom(1)` jitter
  col7 sprite = spr_Flame1 (365) if `!irandom(3) || USE_BIG` else spr_Flame2
  (366); + `aud_play_fire(1)` (:36 — the #188 crackle site).
  `sign_` = two-valued (sign_.gml: >0 → 1, else −1).

### 1.4 Burn tick — BurnableMgr_update.gml:21-113
- :26-39 trailing-zero grid trim (bookkeeping only).
- :44-48 rows with counter==0 idle (art stays — this is the extinguished
  state; cell already 0 so it can never re-light).
- :51-54 live rows: counter−1, draw-flag set. (`_can_play_sound` at :40/:54
  is a DEAD local — computed, never consumed. The burn itself does not
  keep the crackle alive; only ignition/spread events pulse it. Verbatim.)
- :55-84 counter hits 0 (natural burn-out only): `tile_change_1a(depth,
  x,y, 0, 0, _val)` deletes the tile art; `_val` = **0 for type 1** (clears
  dg_solid) / **−1 for type 2/3** (collision untouched). Then the 3x3
  neighbour sweep: any grid val==3 neighbour has its art deleted instantly
  + cell zeroed (:71-84) — decorations vanish with their block.
- :86-110 spread: after col3 hits 0, every frame each 3x3 neighbour with
  val ∈ {1,2} ignites when `counter <= 16 || !irandom(1)` (50%/frame,
  guaranteed in the last 16).

### 1.5 Draw — BurnableMgr_Draw.gml
Per drawn-flag row: sprite = col7 while `counter >= 32` (SMALL_SPR_CUE) else
spr_Flame_Small_1a (592); at `(x, y − ((spr_h − 8) >> 1))`; x-scale =
`sign_(counter & 4)` (flip flickers every 4f); palette PI_MOB_ORG; depth =
tile depth − 1 (one slot NEARER than the burnable layer).

### 1.6 The two dependents
- **Challenge ver-4 waterfall extinguish** (Challenge_SwitchB_update:184-220):
  every frame (NOT only while receding), for each ACTIVE fall with
  `Current_Width > 8`: any fire whose (x,y) is inside the fall's CURRENT
  rect gets col2/col3/col4 zeroed — flame + spread die instantly, art stays,
  cell stays burned-out. Rooms: the two MazIs ver-4 challenge rooms
  (PALACE_OBJECTS_PLAN:231 — ver 4 ×2 in MazIs; the same rooms that author
  burnables).
- **Pushable slide** (Pushable_update:161-170): while sliding horizontally
  (`moving_dir & 3`), every frame: `aud_play_fire(1)` (:166) + re-trigger
  `_ElevatorMove` when not playing (:167-170 — a loop, not a one-shot).

## §2 Port design (#188)

Home = TileWorld (owns grids + tile mutation) + SceneLoader (ingest) + a
flames draw node. GM step order preserved: PC flames tick (main:1934) →
burnable tick (inside tick_break, main:1946, before tick_anims) — mirrors
g_Step_A2:48-54 (update_pc_proj → BurnableMgr_update → update_tile_anims).

- [x] **B1. SceneLoader ingest.** `_mark_hazards` grows a `burn` grid +
      BURNABLE tag handling: val 1/3 by atlas-local index ∈
      {80,81,82,83,152,153,168,169,177} (gid − firstgid; 16-col sheets so
      local == GM tsrc). Post-pass (val1 → solid=1 or downgrade 2,
      :822-855) after the layer loop. Palette: pre-scan for BURNABLE layers
      (last one's pi wins, :584); patch `pal_table[pi]` = the §1.2 colors
      BEFORE any layer material is built (= the p_Room_Start:277 splice;
      hits every column consumer incl. CloudLayer, GM-verbatim). TileWorld
      gets `burn`, `burn_def`-equivalent (rebuild-per-entry = free, no def
      needed), and the burnable TileMapLayer node(s) recorded.
- [x] **B2. TileWorld burn runtime.** `ignite(cx, cy, big:=false) -> bool`
      (§1.3: jitter via randi() — the port's standing RNG stance for visual
      rolls; `GameAudio.fire_request()` per ignition), `tick_burnables()`
      (§1.4: decrement, natural-zero → erase art from the burnable layers +
      solid clear for type 1 only + the 3x3 type-3 sweep; spread per §1.4;
      externally-zeroed fires dropped silently, art stays),
      `extinguish_in_rect(r)` (§1.6 zeroing), and a `BurnableFlames`
      child Node2D drawing §1.5 (z = burnable layer z + 1; PI_MOB_ORG =
      mob-field ORG material via the Palette shader; flip on
      `(cnt & 4) == 0`; small sprite under 32).
- [x] **B3. Flame hookup + wiring.** In tick_break (before tick_anims):
      scan group "player_flames" — live flame centre over grid val 1/2 →
      `ignite(..., true)` + `flame.extinguish()` (GM state=0, no
      disintegrate). Runs only when the burn grid is nonempty.
- [x] **B4. Dependents.** challenge_switch.gd ver-4 tick calls
      `TileWorld.extinguish_in_rect` per active fall with cur_w > 8 EVERY
      frame (§1.6 — not gated on receding). pushable.gd `_slide`: per-frame
      `GameAudio.fire_request()` + `_ElevatorMove` via GameAudio.keepalive
      (replacing the `_slide_snd` one-shot latch).

## §3 Fire-crackle one-liners (#189)

GM census (who actually crackles in shipped data):
- update_Fireball1:3 — `ver == 2` only. Sole shipped ver-2 spawner = the
  Ache family (Ache_init2:13 `projectile_VER = 2`; Aneru/Bago/Balshot vers
  are all 1). Port site: enemy_ambush.gd Acheman apex `_shoot`.
- update_Flame1:1-4 — crackle while `timer >= FADE_CUE2 (56)`
  (init_Flame1:5-7, timer from 255 = the port's `life`).
- update_Flame2:6 — during Launch_timer (the port spawns flame2v1 already
  launched — no parked phase exists; recorded, nothing to add) and :20-23 —
  landed ver 1 while `counter >= FADE_CUE (32)`.
- update_Fireball2:3 — dead data (never spawned). "flame2" (Atta/Fokkeru
  arc) = flight phase only, which never crackles in GM — nothing to add.

- [x] **C1.** projectile.gd: `proj_ver` field (default 1); enemy_ambush sets
      2 on the Ache shot (Ache_init2:13). tick: "fireball1" crackles when
      proj_ver == 2; "flame1" crackles while `life >= 56` (checked at frame
      start like GM :1); "flame2v1" landed branch crackles while
      `_counter >= 32`. All via GameAudio.fire_request().

## §4 Anim-sync part 2 (#190)

All four sites move from instance counters to `GameObj.gcounter1` (the C3.2
GM g.counter1 mirror). Rulings follow the standing session-30 patrol-wave
precedent: GM fidelity wins on behavior-adjacent counters; flag for playtest.

- [x] **D1. Duel wander wave** — enemy_walker.gd:922 `_duel_move`:
      `Engine.get_physics_frames() & 64` → `GameObj.gcounter1 & 64`
      (Geru_update:160; shared by the Moblin FSM). BEHAVIOR-adjacent: all
      duelists in a room now wander in phase + the wave freezes/resets with
      the sim (physics_frames did neither).
- [x] **D2. Grunt pose + legs** — enemy_walker.gd:715 `_grunt_pose` →
      `3 + ((GameObj.gcounter1 & 16) >> 4)` (Grunt_udp:2); :728 legs toggle →
      `gcounter1 & 8` (Grunt_udp:11-17). BEHAVIOR-adjacent: the pose gates
      the spear poke box (:437) — poke timing goes room-global like GM.
- [x] **D3. Wheep flutter + hover** — enemy_ground.gd: draw flip =
      `(GameObj.gcounter1 & 8) == 0` (Wheep_udp:2 sign_ → −1 when clear;
      replaces the inert single-frame toggle); hover bob keyed to gcounter1
      (get_hover_y_adj(3): step on `gcounter1 & 7 == 0`, direction
      `sign_(gcounter1 & 32)` — Wheep_update:6).
- [x] **D4. NPC walk frame + door descent** — npc.gd:1632 walk-frame mask
      test on `GameObj.gcounter1` (NPC_get_sub_sprite_idx:1); :1050 come-out
      descent beat → `(GameObj.gcounter1 & 15) == 0` (NPC_4_update:198).
      → **VERIFIED D1-D4**: r7_ pins (wave bit, pose/legs bits, wheep
      flip+bob, NPC frame/descent beats all read gcounter1), suite 7/7.

## §5 Decorative elevator census (#191)

- [x] **E1.** Census run (2026-07-17): 34/34 ElevA rows in the spawns.json
      `rooms` branch carry exit_data. **CORRECTED SAME DAY
      (ELEVATOR_GHOSTS_FIX.md): that branch is a subset — the full set lives
      under `tiles` (~130 rows), which DOES contain the 2 PalcZ_020
      decorative lifts (the session-19 snap was built + pinned against
      exactly them, so no code was owed here either way) AND exposed 4
      mis-handled bare mid-shaft cages in MazIs (a real defect, fixed in the
      follow-up).** Lesson: spawns.json census scripts must scan BOTH
      branches.

## §6 Verify

- [x] **V1.** `--headless --import` (new class file: burnable flames node if
      split out); suite 7/7 zero SCRIPT ERROR; soaks: a MazIs burnable room
      (+ the ver-4 waterfall room), TownA_085 lane, DthMt/PalcA regression
      lanes; export build; DEFERRED/HANDOFF/memory updates + eyeball list.


## Verification (2026-07-17, post-coding)

- 35 new pins, all green: 23 bn_ (probe_palace `_r7_burnable_pins` — MazIs_217
  ingest: 108 core-over-air + 33 over-solid = 141 core / 42 deco, solid
  post-pass, layer capture, the #70BC3C palette splice; synthetic runtime:
  ignite/consume/crackle, counter+spread windows, big-sprite force, type-1
  solid clear vs type-2 keep, deco sweep, last-16 guaranteed spread,
  extinguish-keeps-art, PC-flame ignite+die) + 9 r7_ in probe_enemy_ai
  (fireball1 ver gate both ways, flame1 bright/fade, flame2v1 landed
  crackle/fade, duel wave bit-64, grunt pose global) + 3 r7_ in probe_ui
  (NPC walk frame masks 8/16 + talk/stop freeze, via the new
  npc.gd::walk_frame_b seam).
- 2 pre-existing grunt-poke pins updated (they drove the INSTANCE counter to
  reach the poke pose; now they set GameObj.gcounter1 = 16 per Grunt_udp:2) —
  their assertions (parry shove / crouched-guard hit) unchanged and green.
  The existing WHEEP bob pin now advances gcounter1 by hand (probes have no
  Main frame spine).
- Suite 7/7 green (services/player/enemy_ai/palace/overworld/load_all/ui),
  zero SCRIPT ERROR.
- Soaks (--scene=X --play --frames=600, zero SCRIPT ERROR): MazIs_217 +
  MazIs_219 (burnables + the ver-4 waterfall rooms), TownA_085, WestA_100,
  and regression lanes TownA_007 / DthMt_006 / PalcA_016.
- Build exported: build/ZALiA.exe 2026-07-17 12:36 AM (~330 MB).
- Not pinned (soak/eyeball-covered, recorded): the Wheep draw FLIP itself and
  the NPC door-descent beat (both draw/tick-internal one-line bit-source
  swaps sharing the pinned gcounter1 mechanism); the pushable slide
  crackle/_ElevatorMove loop; the challenge ver-4 -> TileWorld wiring (the
  extinguish MECHANISM is pinned; the 6-line call site is soak-covered).

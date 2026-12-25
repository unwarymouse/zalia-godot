# PORT GAP AUDIT — full GM-vs-Godot coverage sweep + phased completion plan

Date: 2026-07-06 (session 19). Research-only pass: no code was changed.
Method: (1) machine cross-reference of every spawn row in `godot/data/spawns.json`
against the main.gd dispatch chain (`_populate_spawns` / `_make_regular_enemy` /
`_make_ai_enemy`, read at lines 106–2224); (2) sweep of `extracted/code` for
objects created FROM CODE (`GameObject_create` literals + `instance_create`);
(3) GML deep-reads for the user-named defects (Iron Knuckle, Moby/forest,
overworld speed + camera); (4) fidelity skims of every generic-fallback enemy.
Scratch tooling: `coverage_matrix.py` / `code_creation_sweep.py` (session
scratchpad — logic documented here, re-derivable from this file).

The GM room files (`extracted/rooms/rooms.json`, 11 rooms) hold only UI
bootstrap screens — **every gameplay object arrives via data (`data_spawn*`)
or code**, so spawns.json + the code-creation sweep together are the complete
coverage universe. Quest-2-only rows excluded throughout (out of scope).

---

## 1. Coverage matrix (quest-1 spawn rows)

| class | objs | rows | meaning |
|---|---|---|---|
| DEDICATED | 38 | 1709 | bespoke ported class |
| FAITHFUL-AI | 27 | 751 | `_make_ai_enemy` GML-ported brain |
| NAMED-GENERIC | 8 | 551 | EnemyWalker/Float `.make` w/ GML-derived config |
| SPAWNER | 9 | 150 | Spawner kinds |
| DB-GENERIC | 6 | 147 | `make_generic` — **approximate behavior** |
| ITEM / NPC | 39 | 286 | ItemPickup / NPC |
| **MARKER (gap)** | **17** | **~90 q1** | **falls to SpawnMarker — absent from gameplay** |

### 1a. The marker gaps (ranked, quest-1 counts)

| obj | q1 rows | where | GM behavior (script read) |
|---|---|---|---|
| Tyell (+TyellManager) | 28 (+3) | PalcG_031/035, EastA_022 | camouflaged living brick: sits disguised as a breakable tile (`dg_RmTile_Break` UNIQUE check, Tyell_update:1-10), manager (TyellManager_update) caps simultaneous launchers by `AGRO_DIST`, shuffles idle candidates → LAUNCH_COUNTDOWN → flies at Link, breaks on wall/PC hit |
| SpNPA (Spawner_NPC) | 18 | TownA ×18 | every 256f, while live NPCs < LIMIT, spawns a wandering townsfolk `NPC_2` (ver rand 1–4) at the view edge ahead of Link, ground-snapped (`get_ground_y`) — **this is why port towns feel empty/static** |
| SpikeTrapD | 12 | MazIs_161/162/168/169 | sliding spike ROW: COOLDOWN (creep home to spawn) → ATTACK (dash `Attack_SPEED` along axis, `Attack_DIST`), writes/clears `g.dg_RmTile_Spike` cells so the SPIKE TILES THEMSELVES move |
| SmasherTrap01 (+Manager) | 5 | MazIs_154/155/164 | Thwomp: PC-under-trigger HB (feet band) → DELAY → TELL → ATTACK smash; `update_go_xy_on_moving_platform` carries riders; Manager also code-creates traps (SmasherTrapManager_init2) |
| Balshot01 | 5 | MazIs_149/150/151 | fixed turret: fires `projectile_obj` on `Shoot_cooldown` through the GOC pool, `despawn_offscreen_hor=0` |
| Spawner_Boggnipp | 4 | EastA_052/103/169 | Moby-pattern edge spawner: every 128 global frames, cap 3 live, spawns Boggnipp (obj 49) at view edge in `sub_state_CHARGE`; EastA_052 is a SWAMP ENCOUNTER scene (strong row) |
| BlckB | 4 | MazIs_156, PalcF_028, TownA_111 | parent GOB2, sprite `spr_Block_02a`; **binding not in GameObjectData_Create — needs one focused lookup** (likely a pushable/decorative block sibling) |
| Eyenocc | 3 | MazIs_143/158/218 | stab-sequence eye: opens when on-camera, each sword hit migrates it to the next authored `_Sequence<n>_X/_Y` waypoint (persistent `_Sequence_Num` in `f.dm_quests`) — a MazIs progression puzzle |
| Challenge_IntermittentPlatformSequence | 2 | EastA_109, WestA_071 | timed appear/disappear platform sequences (`dg_platform` state grid, restart rects re-arm when Link crosses them); also code-creates ElevatorB via TogglingPathDirectionB |
| Zelda | 1 | WestA_059 | ver 1 = the sleeping Zelda shrine tableau (North Palace); NPC-like, dialogue + quest flags |
| Kakusu001 / 009 / 011 | 3 | DthMt_015, TownA_111, EastA_087 | unshipped Kakusu variants (001 = platform-related per kakusu.gd note; 009/011 need their GM `_Data` rows read) |
| Challenge_Secret01 | 1 | WestA_056 | stand-still-at-headstone secret (counter accumulates while idle inside the headstone rect) |
| Challenge_PushableMatching1 | 1 | EastA_138 | push-block matching puzzle |
| Challenge_BlockConfiguration | 1 | PalcF_028 | block-arrangement puzzle (pairs with the BlckB + Kakusu014 room) |

### 1b. DB-GENERIC — ported but wrong-brained

| obj | rows | GM truth (read) | port today |
|---|---|---|---|
| Aneru01 | 52 | `Aneru_update` = **literally `Octorok_update()`** (one line) — Octorok brain, palace skin | make_generic walk | 
| Blaze01 | 42 | bouncing flame that drops damaging EMBER TRAIL "kids" (`dg_kids` grid, 4×4 px contact vs PC), ver 1/2 bounce vs ver 6 float | generic float — no trail, no bounce |
| Moa_B | 21 | = **FieryMoa** (`data_go_prop1(79,"FieryMoa",531)`): patrol Moa that SPITS FIREBALLS (obj 238), authored `_Reset_y` waypoint data | generic float |
| Snaraa | 15 | lunge snake: IDLE (face-PC + agro range + Y-band) → AGRO windup → accelerating dash `HSPD_MIN..MAX` with path-distance landing calc | generic float |
| Boggnipp01 | 13 | charging hopper (`sub_state_CHARGE` from its spawner); has real init/update | generic hop |
| BoBoA | 4 | = **BossBot** (`data_go_prop1(54,"BossBot",539)`): giant Bot, chase + widened attack band, on low HP **splits into Bot_A children** (BossBot_update_2) | generic hop |

### 1c. Code-created objects the spawn pipeline never sees

From the `GameObject_create`/`instance_create` sweep — port must handle these
via their creator, not spawns.json: `NPC_2` (← Spawner_NPC), `Rebonack01B`
(← RebonackA_update, dismount), `HelmetheadHead01` (← Helmethead_update, flying
head), `Bot_A` (← BossBot_update_2 split + Ganon3_SlimeSpawn), `ElevatorB`
(← TogglingPathDirectionB — auto-ferry), `SmasherTrap01` (← its Manager),
`LoDoA` keyless doors (← Challenge_DefeatAllA / LightTorchesA / SwitchA/B/C/D
inits), `Cutscene_ShadowBoss_2` (← Cutscene_ShadowBoss_1), `ItmE0/F0/D0` (drops
from statues/secrets/steps). **Never-spawned-anywhere families**: Platform /
PlatformA/B/Cloud/Raft, TogglingPathDirection(A/B), SpBlA, SpTrC, SwchA, TargA,
StfnA, Slog, CappA, Growkke, TonnA, MnGmA, FiRoA, FaBlA — most are quest-2 or
unused; verify per-object with a 1-line data check before porting anything.
`ShadowBoss_init2/udp` + `Cutscene_ShadowBoss_1/2` = the Shadow fight chain in
PalcH (creation source unresolved — see Phase I).

---

## 2. User-named defect root causes (GML citations)

### 2a. Iron Knuckle animations (IrKnA, 59 rows; also Rebonack's mount)

Port state: `EnemyWalker.make("IrKnA")` + `_brain_irkn` — the FSM skeleton is
right, but the RENDER model is wrong and several constants drift:

1. **Body sprites are SHIELD-STANCE poses, not anim frames** (`Fokka_udp`):
   grounded+moving picks `SPR_WALK2` when shield HIGH else `SPR_WALK1`
   (idle → `IDLE2`/`IDLE1`); the walk "animation" is the walk↔idle TOGGLE on
   `g.counter1 & (4 << (abs8b(hspd) < HSPD_CHASE))` (8f chase / 16f pace);
   airborne = `SPR_JUMP1` (=WALK2). Port loads only Walk1/Idle1 → high-guard
   body never shows, walk cycle wrong.
2. **Arm overlay** (IronKnuckle_init2:60-92 + Fokka_udp:36-62): sprite by
   behavior (189 DRWH / 190 ATKH / 191 DRWL / 192 ATKL), X-offset from
   `dg_Arm_XOFF[col][row]`: col = (LOW attack? +1)(facing −1? +2), row = 0-2
   windup / 3-5 stab phases advanced at `timer <= CUE_ATK_PHASE2(12)` and
   `<= CUE_ATK_PHASE3(2)` — the thrust EXTENDS (e.g. col0 rows 3-5: 9→16→8).
   Port draws the arm un-offset. **GM draws arm BEFORE body** (behind);
   port draws it on top.
3. **DUR_ATK_DRAW = 24** (init2:23) — port uses 16.
4. **Reactive shield** (IronKnuckle_update_ShieldHB_idx, mod_ShieldAI=0):
   shield tracks PC Y (`pc.yt+10 >= yt` → LOW else HIGH); on the SAME floor it
   reads `Input.Attack_pressed` + `Input.dHeld` with a rand gate
   (`rand() & (3 >> is_ver(71,1))` — ver 1 reacts more) — the famous
   "IK reads your buttons". Port never updates shield_idx.
5. **Ver 3 + Rebonack**: `abilities |= 32` → ATTACK_DIST 96 (not 28) and the
   attack fires **projectile 248 ver 1 (sword beam)** via GOC instead of the
   melee stab (IronKnuckle_update:9-15). 17 ver-3 rows (PalcE/F) + the mount.
6. Misc: `GOB_shield_collision_1a()` blocking exits the whole update
   (line 41-44); despawn when `yt >= cam_yb_max()+24`; mod_* defaults are all
   the LAST assignment in init_mod_control_props = AggroAI **3**, AggroAI2 1,
   AggroAI3 1, ShieldAI 0, AttackAI 0 → aggro band = `inRange(yt-pc.yt,-7,47)`
   (not [0,41]) and aggro needs `ocsH2` + facing-or-near gate.

### 2b. Moby / forest+desert spawners

The port's SpMoA spawner math itself matches `enemy_spawn_2` (view-centre ±88,
viewYT−16, vspd 32, dir_to_pc). The real defect is **encounter-type selection**:

- Forest/swamp `SpMoA` rows are **STRONG-encounter rows** (WestA_040 forest,
  WestA_048 swamp; WestA_039 has SpGrA). Weak entries never contain the bird
  spawner.
- GM blob-type table (`dg_enc_obj_id_spawn_data_2`, Overworld_Create:293-314),
  columns = chance-ladder result, rows consumed 3→0 as blobs place:
  col0 [W,S,W,W] col1 [W,W,W,S] col2 [S,W,S,W] col3 [W,F,W,F].
  **There is NO "none" column — every roll spawns blobs, strong appears in 3
  of 4 columns, fairies only in col 3.** Port maps ladder idx 3 → no-spawn
  (~37% of rolls discarded) and only idx 1 → strong → strong encounters are
  drastically underrepresented → the user never meets the Moby pack.
- GM spawns UP TO 3-4 blobs per pass (the `_a=3` slot loop with `rand&3`
  skips); port spawns 1 per cooldown.
- GM placement: ±2 tiles (+32px) on a **biome axis** (FIELD/DESER/SWAMP/BEACH
  → x-axis; FORES/CEMET/VOLCA → y-axis) — 32-64px away. Port: random angle at
  100-140px (often pruned, rarely touches).
- GM blob movement (enc_inst_update, VER 2): re-aim every 16f
  (`!(counter1 & 15)`), home toward PC when within 2 tiles on an axis, else
  RandomOG-driven axis walk; blobs live in SCREEN space (`+move_x/move_y`
  compensation). Rolls come from `dl_RandomOG` (the NES LFSR), not `randi()`.
- Cadence: biome cooldown counts STEPS (`pc_step_counter`), spawning gated to
  step completion; `_WestA_01` (start zone) is a hard no-spawn area.
- Also: `Spawner_Boggnipp` (a strong swamp-encounter row, EastA_052) is a
  MARKER — even correct typing would spawn nothing there today.

### 2c. Overworld speed (CONFIRMED) + camera jerk

- **Speed**: GM `move_SYS = 1` (Overworld_Create:89) → move-frame test is
  `!(g.counter1 & (move_spd - 1))` (Overworld_Step:285) with `MOVE_SPD_1 = 1`
  → **1px EVERY frame = 1.0 px/f**; swamp tiles (tsrc 56-59) use MOVE_SPD_2=2
  → 0.5 px/f. Port `ow_player.gd:7` = `SPEED := 0.75` (swamp 0.375) —
  **Link is 25% slow everywhere, exactly the complaint.**
- **Camera**: GM has NO free camera — Link is pinned at screen centre and the
  TILE LAYER scrolls (`tile_layer_shift`, Overworld_Step:658-677) by integer
  1px steps only on move-frames; direction changes while stationary move
  nothing. Port: `cam.position = ow_player.position + (8,8)` where `position =
  pos.floor()` and pos steps by `d.normalized() * 0.75` — floor() of a
  0.75-stepper yields a 1-0-1-1 pixel cadence AND biases differently moving
  left vs right (15.25→15, 14.5→14 vs 0.75→0, 1.5→1), so reversals visibly
  hitch. Fix shape: integer position, 1px-per-move-frame stepping, camera
  derived from the same integer (or just port move_SYS=1 verbatim + snap Link
  to centre).
- GML-truthiness gotcha for the ports above: `!x` in GML is `x <= 0.5`, so
  `!(-1) = 1` — `enemy_spawn_1`'s `viewW() * !facing_dir` picks the RIGHT edge
  for facing −1. Don't transliterate `!` on possibly-negative ints.

---

## STATUS — Phases A, B, C SHIPPED (2026-07-06, session 19; suite 7/7 green)

- **Phase A DONE** — `ow_player.gd` runs the GM move_SYS=1 cadence (1.0 px/f,
  swamp 0.5, integer stepping; camera derived from the integer position, killing
  the direction-switch hitch); `main.gd` blob system rewritten faithfully
  (`_ENC_TABLE` 4x4 with no "none" outcome, GmRandom chance ladder, up-to-4-blob
  passes with the slot-skip, biome-axis ±32/64 placement, 16f re-aim + 2-tile
  homing over `ow_monster.gd`, step-based cooldown in 21-frame slow-ticks, entry
  8 + post-battle +2 grace). probe_overworld: cadence 16f/tile + swamp 32f,
  type table, catch box, homing/wander/fairy.
- **Phase B DONE** — `enemy_walker.gd` IrKn: adopted GM's exact BVR numbering,
  4 shield-stance body sprites + walk↔idle toggle, arm overlay via the 6-phase
  `IRKN_ARM_XOFF` table drawn behind the body, DUR_ATK_DRAW 24, reactive
  `_irkn_shield` (ShieldAI 0), aggro band −7..47, ver-3 sword-beam attack.
  21 probe checks.
- **Phase C DONE** — six ex-generics on real AI: Aneru→Octorok route
  (`make_octorok`); new `enemy_blaze.gd` (v1 floor flame / v2 ember-hopper /
  v6 sized), `enemy_fierymoa.gd` (edge strafer + fireball), `enemy_boggnipp.gd`
  (flying charge-hopper), `enemy_bossbot.gd` (brute → 5-Bot burst),
  `enemy_snaraa.gd` (lunge FSM). 16 probe checks; 5-room soaks clean.
  **Deferrals (documented in-file):** Snaraa's exact path-grid landing math
  (approximated as a wall-reversing lunge) + its BGR-palette wall camouflage;
  Blaze vers 3/4/5 (no quest-1 spawns); FieryMoa's exact counter&3 cross-time
  estimate (fixed WAIT instead); IrKn `ocsH2`/`_IN_DIST_X1` on-screen gates
  (approximated as within-256px, since the port only ticks nearby enemies);
  Blaze ver-6 `_Size` from extras (defaults to 2).

## STATUS — Phases D, E, F SHIPPED (2026-07-06, session 19; suite 7/7 green)

- **Phase D (MazIs hazards) — 3 of 6 shipped (21 of 31 rows).** New classes:
  `spike_trap_d.gd` (spike BAR that jabs out 16px on a 96f/64f cadence, live
  spikes hurt at full extent, procedural spike draw + self-contact damage),
  `enemy_balshot.gd` (wall ball turret, fires a straight bolt every
  Shoot_cooldown), `block_b.gd` (static solid-footprint wall block). Extras
  decode (_Spike_Count/_Attack_Direction/_Cooldown/_Direction) verified in
  probe_palace (12 checks). **DEFERRED — need extractor work first (the captured
  spawn rows lack the data):** SmasherTrap01 (`_Trap_Data` head start/end coords
  not extracted), Eyenocc (`_Sequence<n>_X/Y` waypoints not extracted),
  Challenge_IntermittentPlatformSequence (data_spawn_2a HIDDEN, x/y = 0). These
  three (10 rows) stay markers until the extractor captures their hex data.
- **Phase E (Tyell) — SHIPPED (28 Tyell rows).** `enemy_tyell.gd`: a brick
  camouflaged as a wall block that the manager promotes ONE at a time
  (Activated_MAX 1, enforced across the "tyells" group by nearest-idle) once the
  PC is within AGRO_DIST; after a random LaunchCountdown it launches to line up
  the PC on one axis (ver 1/3 vertical, ver 2 horizontal) then CHARGES the
  perpendicular axis at ATCK_SPD, shattering on any wall; a glove sword-smash
  breaks an idle brick first. TyellManager rows are skipped (self-coordinating).
  6 probe checks; EastA_022 soak markers=0. **Deviations (documented in-file):**
  the tile-art disguise is a block sprite + solid footprint (not a real
  dg_RmTile_Break tile); manager promote range uses Tyell's 192 (not the
  manager's 256).
- **Phase F (living towns) — SpNPA SHIPPED (18 rows, the "dead towns" fix).**
  New Spawner kind `townsfolk` (SPAWNER_MAP) + `main.spawn_townsperson`: every
  256 frames, while live townsfolk < 8, a wandering NPC walks in from a view
  edge and paces the town (reuses the NPC class, which already wanders + talks
  on the attack button). TownA_000 soak clean (the 1 marker is the SpNPA spawner
  itself, like SpDrA). **DEFERRED (1 row each):** Zelda North-Palace tableau
  (no sleep sprite extracted), Kakusu009 (special Kakusu_update branch, needs
  its own port). TownA BlckB is covered by Phase D. **t4 recheck fix (2026-07-06):** wandering townsfolk now speak the town-gossip
  lines (`02_5X_`, the port's only extracted gossip set) instead of a
  hash-picked RANDOM quest dialogue -- that bug gave them the river guard's Bagu
  note and the map-seller's 5-page spiel (which also blew the dialogue box up to
  full-screen). **t4 door ceremony — SHIPPED (2026-07-06):** `npc.gd` now runs the full
  NPC_4_update choreography as a `Cerem` state machine (IDLE pace near the door →
  GREET while the box is up → TO_DOOR → OPENING (door_state CLOSE/OPEN1/OPEN2) →
  STEP_IN (walk in + rise, vanish) → INSIDE (entry_open ~62f: press UP to be
  served / take the interior exit; door shuts behind) → COME_OUT (reappear, door
  cycles, walk back to the floor) → IDLE). 8 probe checks (probe_enemy_ai
  `_door_ceremony_checks`); TownA_001 soak clean. **Deviations:** door art is a
  procedural dark opening (no `spr_525`/`TownDoor1` extracted); NPC_5 interior
  entry stays via the always-available co-located exit (not gated behind the
  ceremony) so entry can't break — the ceremony is the visual/served layer.
  **t4 DialogueBox pagination — SHIPPED (2026-07-06):** `dialogue_box.gd` now
  shows ONE page per prompt (`open_pages(pages)` + `advance()`; each page
  auto-fits its own small window, blinking ▼ when more follow), and Main's
  dialogue button advances/closes page-by-page. NPC passes `talk_pages` (the raw
  dict pages) instead of `" ".join(...)`; service NPCs still show page A on talk
  + page B on entry. No more full-screen boxes for multi-page shop/seller/story
  dialogues. probe_ui `DIALOGUE PAGINATION` (8 checks). **All t4 items resolved.**

---

## STATUS — Phase G SHIPPED (2026-07-06, session 20; palace probe + load_all green)

Research revised the Phase-G universe (spawns live in `tiles[<tile>].spawns`,
not per-room). Findings:

- **Challenge_Secret01 — SHIPPED (WestA_056).** New `challenge_secret.gd`
  (Node2D, "enemies" tick): the stand-still-at-the-headstone ghost. Stand
  perfectly still (`hspd==0 && vspd==0 && !(held&15)`) inside the 18x48 box on
  the headstone for DURATION1 (1800f) -> the spr_NPC_B ghost reveals (128f
  flicker), drifts +160px at 0.25 px/f through 4 waypoints, drops the reward
  P-bag (GM obj 191 "Bag_Points" ver 10 -> the port's `ItmF0`/`_PBAG`), and
  latches `SaveGame.challenge_done`; moving mid-drift resets it to the
  headstone. 6 probe checks (probe_palace PHASE G); WestA_056 soak markers=0.
  **Deviations:** ghost drawn centred on its GM origin (no per-sprite offset);
  the ver-10 value tier maps to the single port P-bag; a claimed secret simply
  doesn't respawn the ghost (once-only via challenge_done).
- **NEVER-SPAWNED in quest 1 (0 rows each) — moved to the Phase J ledger, NOT
  ported:** Challenge_DefeatAllA, Challenge_LightTorchesA, Challenge_SwitchA,
  Challenge_SwitchC, Challenge_SpellSequence(A). The audit's "keyless-LoDoA
  reward chain" (DefeatAll/LightTorches) has no quest-1 spawn row — the LoDoA
  class exists but nothing drives it in quest 1.
- **DEFERRED (in DEFERRED.md, with GML citations):**
  - **Challenge_SwitchB ver 4** (MazIs_156/167) — plate-controlled WATERFALL
    recede: reads `LIQUID_03` tile layers + extinguishes `BurnableMgr` torches
    in the water column (Challenge_SwitchB_init/update ver-4 branch). The port
    doesn't model liquid tile-layers; v1/v3 (door/exit) are already shipped.
  - **Challenge_BlockConfiguration ver 2** (PalcF_028) — break-tile SHAPE-match:
    an 11x8 config compared against `dg_RmTile_Break` (isVal 160/168) built by
    the falling-block spawner; on match, turns the spawner off + crumbles the
    BlckB. Deeply tile-accretion-bound; the room's Kakusu014 switch + spawner
    are shipped, only the win-condition detector is deferred.
  - **Challenge_PushableMatching1 ver 1** (EastA_138) — push blocks onto marked
    floor cells to open a block-wall door. Reuses the shipped Pushable system,
    but the switch positions come from a datakey the extractor captured
    ambiguously (`5AE5A155A295A30` doesn't parse to sane row/col via the GML
    `[row2][col2]` format) and the default layout needs the room's `rm_row0`
    page origin the port doesn't expose. Blocked on an extractor slice.
  - **Kakusu001** (DthMt_015) — invisible 5-platform TRAVERSAL sequence
    (`dg_platform` grid pinned to room solids; jump the platforms in order to
    reveal). **Kakusu011** (EastA_087) — inert `SUB_STATE_SEQU` until externally
    advanced (advance trigger unresolved). Both are niche treasure-map
    collectibles feeding `get_kakusu_count`; low gameplay impact, high room-grid
    coupling.

---

## STATUS — Phase H partial: FIRE-wake SHIPPED (2026-07-06, session 20; palace + load_all green)

- **FIRE spell / Flame1 fireball — SHIPPED.** New `player_flame.gd` (the GM
  Flame1, init_Flame1/update_Flame1): when the FIRE spell (bit 16) is active and
  Link stabs, `main._fire_flame()` launches a fireball from the blade tip
  instead of the (suppressed) sword beam. It rolls forward at the 4.4 launch
  speed, sheds 1 hspd unit every 8f (friction), hops off the floor, lives 255f
  and dims after FADE_CUE2, and damages live enemies (react_proj). Player gate
  moved to `player.gd:967` (FIRE -> flame at any HP; else full-HP -> beam);
  `main.gd` consumes `flame_request` + ticks the "player_flames" group.
- **DORMANT bubble wake — SHIPPED.** `enemy_bubble.gd._tick_dormant` now scans
  the "player_flames" group; on a Flame1 body overlap the bubble wakes
  (`_wake()`: random horizontal + upward launch, gravity off, becomes a live
  killable bouncer) and the flame is extinguished — exactly Bubble_update:21-42.
  This un-gates MazIs_084 (a floor full of 37 dormant bubbles that were
  permanent invincible hazards). 4 probe checks (probe_palace PHASE H).
  **Deviations:** the fireball's launch speed/gravity are HostileFire defaults
  the port approximates (HostileFire_init_1 is palette-only; the exact PC-proj
  launch lives in update_pc_proj_1a); fire damages via the beam's sword-power
  path; the fire palette permutations render as a single orange tint.
- **DEFERRED (DEFERRED.md):** BubbA **CLING** wall-crawler (dg_cling 9x9
  corner-tracking + rotation draw — still the bouncer approximation, 14 q1
  spawns); **THUNDER** spell (bit 128) — not in the port's 6-spell progression
  (SHIELD/JUMP/LIFE/FAIRY/FIRE/REFLECT); adding it needs the learn-order +
  pause-menu slot + the screen-clear react_thunder pass.

---

## STATUS — Phase I audited: boss chain substantially COMPLETE (2026-07-06, session 20)

Audit finding: the boss system is far more complete than the audit assumed. All
nine bosses are ported AND dispatched from `main.gd` (Barba, Thunderbird, Ganon,
Carock, Gooma, Rebonack, Helmethead, Horsehead, **ShadowLonk**), each on the
shared `BossDirector` (WAITING/SEALING/INTRO/DUEL). The named Phase-I items:

- **ShadowBoss (Dark-Link) fight — ALREADY PORTED** (`boss_shadowlonk.gd`): the
  mirror duel with PC-style physics (whole-pixel vertical, 4.4 horizontal), the
  player skin atlas in a dark palette, approach/jump/stab + frontal-block.
- **Rebonack01B dismount add — DONE**: `boss_rebonack.gd._dismount()` at half HP
  hides the mount and spawns an IrKnA ver-3 (the dismounted sword-beam knight).
- **HelmetheadHead01 — DONE (visual)**: `boss_helmethead.gd` pops a helmet head
  every 4 HP (max 3, brief invuln), heads fly up-away. GM's HelmetheadHead01
  Create is EMPTY (behavior is the pop/fly, not a separate hazard) — the port
  matches. Ganon1/2/3 are ported (`boss_ganon.gd`).
- **THE ONE GAP — Shadow spawn TRIGGER (unresolved, documented in DEFERRED):**
  GM never `data_spawn`s ShadowBoss (obj 35); it's created by a
  `Cutscene_ShadowBoss` object (`Cutscene_ShadowBoss_init`: BOSS_OBJ=35,
  TK_OBJ=146) that is NOT in `data_spawn*` or `rm_data_init_*` — a room-placed
  cutscene the extractor didn't capture. So the port's Shadow is reachable only
  via the **debug summon (KEY_L)**, not from its Great-Palace room. Wiring a real
  trigger needs the room-object extraction (the cutscene's placement); guessing
  the room would risk a wrong hardcode, so it stays debug-summoned + cited.
- Remaining boss FIDELITY polish stays in BOSS_CHAIN_PLAN §4-8 (HP-bar/anchor
  audit, death exactness, Node2D boss unification, draw sweep) — unchanged.
  Verified: probe_palace boss checks green; load_all 0 failed loads.

---

## STATUS — Phase J SHIPPED + census done (2026-07-06, session 20; load_all green)

Census of every named "never-spawned" family (quest-1 tile rows):
**Platform / PlatformA/B/Cloud / Raft / TogglingPathDirection(A/B) / ElevatorB /
SpBlA / SpTrC / SwchA / TargA / StfnA / Slog / CappA / Growkke / TonnA / MnGmA /
FiRoA / FaBlA = 0 rows each** — confirmed never-spawned in quest 1 (quest-2 or
unused; several already in DEFERRED as rare palace minis). No port needed;
documented here as the definitive answer to "do these ever spawn?".

- **Spawner_Boggnipp — SHIPPED** (the one real gap the census surfaced; 4 rows
  EastA_052/103/169, incl. the EastA_052 swamp encounter). Phase C had ported the
  Boggnipp01 enemy but NOT its Moby-pattern edge spawner, so those rooms were
  missing their charge-hoppers. New Spawner kind `boggnipp_edge` +
  `SPAWNER_MAP["Spawner_Boggnipp"]` = ["boggnipp_edge","Boggnipp01",3,128]:
  every 128f, cap 3 live, one Boggnipp spawns at the screen edge (far side from
  the PC when the view is at a room edge, else random) already CHARGING inward
  (`_make_regular_enemy`->EnemyBoggnipp, state=CHARGE). Verified: EastA_052 soak
  now reports **spawners=2 markers=0** (was a marker), load_all 0 failed loads.
  The SPAWNED report now prints `spawners=N` separately from markers.
- Bot_A (289 rows) confirmed already dispatched (EnemyBot); the remaining
  undispatched objects with rows are the already-deferred markers (SmasherTrap01,
  Eyenocc, Challenge_IntermittentPlatformSequence, Kakusu001/009/011, Zelda,
  Spawner rows now covered) — see the Phase D/G STATUS blocks + DEFERRED.md.

---

## STATUS — Extractor slice: PushableMatching1 SHIPPED, rest = loop-unrolling (2026-07-06, session 20)

Investigated the deferred datakeys. Findings:

- **Challenge_PushableMatching1 (EastA_138) — SHIPPED, no extractor change.** The
  extracted datakey looked mangled (`5AE5A155A295A30`) because the extractor's
  `hex_str` lacks GM's **even-length padding** (GM `hex_str.gml:39` pads odd hex
  to 2 chars: `hex_str(14)` -> `"0E"`, extractor -> `"E"`). Decoding it (row
  0x5A, cols 0E/15/29/30) shows it just reproduces the GML DEFAULT switch layout,
  and the room's `row0` is derivable from the spawn Y (`y=(row0+20)<<3`). So NEW
  `challenge_pushmatch.gd` uses the default layout directly: push the 4 bracelet
  blocks onto cols 14/21/41/48 @ row row0+26 -> the 3x(2x2) door wall at col 6 /
  rows row0+12+2i clears. 4 probe checks; EastA_138 soak markers=0.
  (A global `hex_str` even-pad fix was NOT applied: it would re-key every area's
  rooms 1-15 — high blast radius for one datakey. Left as a noted latent bug.)
- **SmasherTrap01 / Eyenocc / Challenge_IntermittentPlatformSequence — still
  DEFERRED; need EXTRACTOR LOOP-UNROLLING.** Their per-instance data (`_Trap_Data`
  head coords, `_Sequence<n>_X/Y` waypoints) is built with `+=` string
  accumulation INSIDE `for` loops (e.g. MazIs_A_2:697-715 spawns a 12-high thwomp
  COLUMN via `for _i<12`). The extractor is a line-interpreter that neither
  unrolls loops nor handles `+=`, so it emits one row at the `_i=0` values with a
  null datakey. Full capture = a real extractor overhaul (execute the deterministic
  spawn loops + accumulate `+=`), which changes spawn COUNTS game-wide and needs a
  full re-validation pass — a focused future project, not a slice.

---

## STATUS — Shadow-fight TRIGGER WIRED (2026-07-06, session 20; suite green)

The Phase-I "unresolved trigger" is SOLVED. obj 35 IS data-spawned — as
`ShadowLonk01` (not "ShadowBoss") in `rm_data_init_Palc_G:1408` (PalcG_064,
x576 y432, `_Arena_x200`). The row was dropped because that ONE room game-wide
declares its tile via a VARIABLE (`var _file = area_PG + "064"; set_rm_data(...,
"_Tile" + _file, ...)`) and the extractor only matched literal tile forms. Fix:
`extract_spawns.py` now resolves `"_Tile" + <tracked-string-var>` (4 lines,
surgical — PalcG_064 is the only affected room; every existing tile unchanged).
Then `main.gd` gained a `ShadowLonk01` boss dispatch branch (BossDirector +
"boss" group + `arena_x` from the extra) and a PRXM exclusion so it seals on
room entry rather than roam-streaming. PalcG_064 soak: `SPAWNED enemies=2
markers=0` + `BOSS_SEAL arena_x=512`. The Dark-Link fight now triggers from its
Great-Palace room; the debug KEY_L summon stays as a convenience.

---

## 3. Phased plan (impact-ordered; research → probes → code → soak each)

> **PROGRESS (session 19, 2026-07-06): Phases A, B, C, E DONE; D partial
> (3/6); F = SpNPA DONE + the t4 town follow-ups (townsfolk gossip, NPC_4/5
> door ceremony, DialogueBox pagination) DONE. See the STATUS blocks above §3
> for exactly what shipped + every deviation. NEXT UP = Phase G, then H/I/J,
> PLUS an EXTRACTOR slice to unlock the D/E/F deferrals.** The phase text below
> is the original plan; the STATUS blocks are the source of truth for "done".

Standing rules apply to every phase: read the GML first, 4.4 byte math, probe
per feature, `--headless --import` after new class_name, end with an eyeball
list. Cross-reference DEFERRED.md and strike entries as phases land.

**Phase A — Overworld feel (user defects #3/#4 + Moby prerequisite)**
1. OW speed: port move_SYS=1 cadence verbatim (1.0 px/f, swamp 0.5) — integer
   stepping, kill the float SPEED const.
2. OW camera: integer-locked scroll (Link centred; view moves only on
   move-frames) — eliminates the direction-switch jerk.
3. Blob system faithful rewrite: type table [cols above] + chance ladder over
   GmRandom, multi-blob passes, biome-axis placement (±32/64px), 16f re-aim +
   2-tile homing, step-based cooldowns, start-zone suppression, fairy heal.
   Probe: ladder distribution + type table; soak: forest/desert walk.

**Phase B — Iron Knuckle & Fokka-family render/AI correctness (user defect #1)**
1. Body pose = shield stance (4 sprites) + walk↔idle toggle on the GM gate +
   jump pose; arm overlay with `dg_Arm_XOFF` phases, drawn BEHIND the body.
2. Reactive shield (ShieldAI 0 incl. the input-read), DUR_ATK_DRAW 24,
   mod-default aggro band (−7..47 + ocsH2/facing gates, AggroAI=3).
3. Ver-3/Rebonack sword-beam attack (proj 248, dist 96) + shield-block early
   exit + bottom despawn. Fokka/Fokkeru inherit the same udp fixes.
   Probe: pose selection, arm offset table rows, beam fire. (COMBAT_FIDELITY_
   PLAN owns the sword-vs-shield HB pipeline — coordinate, don't duplicate.)

**Phase C — Wrong-brained generics (147 rows)**
1. Aneru01 → route through the Octorok path (one-line GM truth) with Aneru
   init2 stats/sprites. 2. Blaze01 real AI (bounce + ember-trail kids grid).
3. Moa_B = FieryMoa (fireball patrol + _Reset_y data). 4. Snaraa lunge FSM.
5. Boggnipp01 charge behavior + Spawner_Boggnipp (Moby-pattern). 6. BoBoA =
   BossBot (chase + Bot_A split). Probe each vs its GML constants.

**Phase D — Maze Island hazard suite (MazIs is the gap hotspot: 29 rows)**
SpikeTrapD (moving spike-tile row), SmasherTrap01+Manager (trigger/TELL/smash
+ rider carry), Balshot01 turret, Eyenocc sequence-eye (persistent waypoint
state), BlckB (resolve binding first), Challenge_IntermittentPlatformSequence
(+ TogglingPathDirection/ElevatorB ferry chain — ELEVATOR_B research from
PALACE_OBJECTS_PLAN Phase-E notes applies).

**Phase E — Tyell + TyellManager (PalcG bricks, 31 rows)**
Disguise tile handshake (dg_RmTile_Break UNIQUE), manager launch caps,
launch/break states, break-tile writeback.

**Phase F — Living towns (19 rows + fidelity)**
SpNPA wandering-townsfolk spawner (NPC_2 vers 1-4, ground snap, view-edge
entry), Zelda shrine tableau (WestA_059), Kakusu009 (TownA_111), TownA BlckB.

> **TOWN GM-CODE REFERENCE (read these to continue town work):**
> - `extracted/code/gml_Script_Spawner_NPC_update.gml` + `_init2` — the
>   townsfolk spawner (LIMIT 8, every 256f, VER 1-4 sprite/pal/speed/dialogue
>   "02_0X_", view-edge + `get_ground_y` snap). Port = `main.spawn_townsperson`
>   + Spawner "townsfolk" kind.
> - `gml_Script_NPC_4_update.gml` — the door-service CEREMONY (counter phases
>   -1 / 1-127 / 128 / 129-176; door_draw_state CLOSE/OPEN1/OPEN2; pc_can_enter
>   + `door_exit_inst.open`). Port = `npc.gd` `Cerem` state machine.
> - `gml_Script_NPC_init2.gml` — DOOR_XC/DoorHB/GROUND_Y geometry (:19-20,
>   :176-205) + the `spr_525` opening / `TownDoor1_SPR` leaf (NOT extracted —
>   port draws a procedural dark opening).
> - `gml_Script_NPC_draw_door.gml` — the door art states.
> - `gml_Script_update_Dialogue.gml` / `_1a` + `gml_Script_g_Create.gml:315-317`
>   (CHAR_BLANK `_`, CHAR_END_LINE1/2 `<`/`>`) — dialogue control chars + the
>   page/prompt model. Port = `dialogue_box.gd` `open_pages`/`advance`.
> - `godot/data/dialogue.json` — dict pages A/B/C…; gossip = `02_5X_` (the only
>   extracted gossip set; regular `02_0X_` NOT extracted); shops/sellers =
>   `0B_/0D_` multi-page (the `-P` is literal prompt text).
> - `gml_Script_NPC_data_init.gml` — the per-character name→sprite/pal table
>   (Zoey/Jill/Barb…, sprite indices 385-402 → spr_NPC_A..J).
> **Town DEFERRED:** Zelda ver-1 tableau (`gml_Script_Zelda_init2.gml`, SPR_SLEP
> — no sleep sprite extracted); Kakusu009 (`gml_Script_Kakusu_update.gml:2,53`
> special branch); the shop/mini-game BRANCH logic (NPC_9 picks a contextual
> page — the port paginates all pages instead).

**Phase G — Challenge family completion**
Challenge_SwitchB ver 2/4 (deferred in tail slice), Challenge_DefeatAll(A) /
LightTorches(A) (keyless-LoDoA reward chain — LoDoA class exists),
Challenge_Secret01 (stand-still), PushableMatching1, BlockConfiguration
(PalcF_028 pairs with Kakusu014 room), remaining Kakusu 001/011.

**Phase H — Spell tail + BubbA 100%**
FIRE/THUNDER spells (react_sword/react_thunder masks; wakes DORMANT bubbles —
Bubble_update:21-42 Flame1 scan) + BubbA CLING crawler (dg_cling 9×9 —
RESEARCH ALREADY DONE this session: Bubble_cling_init/1a/2a/3a/4a fully read;
corner-tracking grid, rotation draw at `rotation*90°`, GML-truthiness note).

**Phase I — Boss-chain remainder (BOSS_CHAIN_PLAN §4-8) + Shadow fight**
HelmetheadHead01 / Rebonack01B code-created adds audit, Ganon1/2/3 verify,
resolve the Cutscene_ShadowBoss_1 creation source (PalcH) and port the
ShadowBoss (Dark-Link) fight; Node2D boss unification.

**Phase J — sweep the never-spawned families** (Platform*, SpBlA, SpTrC,
SwchA, TargA, StfnA, Slog, CappA, Growkke, TonnA, MnGmA, FiRoA, FaBlA):
one data-presence check each; port only what quest-1 actually reaches
(several are already in DEFERRED.md as rare palace minis).

---

## 4. Fidelity self-markers worth revisiting (from the code's own comments)
enemy_emplace.gd:265 (ledge pace → stationary), enemy_float.gd:169 (Moa band
simplified), enemy_bumper.gd:251 (cooldown flicker approx), player.gd:528/546
(spike scan simplified), player.gd:610/1079 (rescue targets spawn cell, not
nearest platform), projectile.gd:5 (shield HBs simplified), hud.gd:131
(xpNext placeholder table). Each is a candidate micro-slice after Phases A-C.

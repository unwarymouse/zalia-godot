# CUCCO player mode + TownB (Bulblin/MASK) — tasks #181-#183

User-unparked (2026-07-16): "started on 1 and 2. Research, plan, code!" —
research = 4 Opus agents (moveset / draw+swarm / TownB rooms+extraction /
MASK+Bulblin deltas), leader-verified on every load-bearing claim below.
Leader codes.

STATUS: `[ ]` open · `[~]` coded, unverified · `[x]` verified (suite 7/7 + soaks).

## The headline corrections (leader-verified ✔)

1. ✔ **There is no cucco spell. Bit 8 IS the FAIRY spell reinterpreted.**
   `pc_is_cucco() = g.mod_PC_CUCCO_1 && (g.spells_active & 8)`
   (pc_is_cucco.gml:1); `mod_PC_CUCCO_1` ships **1** (last-write-wins,
   init_mod_control_props.gml:117-118 ✔ read directly). `pc_is_fairy()
   = !pc_is_cucco() && bit8` → the fairy FORM is unreachable in the shipped
   GM game. **The port's current bit-8 fairy transform is itself the
   deviation**; this batch makes bit 8 = cucco (GM-exact). The drown-RESCUE
   fairy (items bit 256) is a separate system and stays untouched.
2. ✔ **The TownB_096 wizard teaches SUMMON (bit 256), not cucco**
   (Town_B.gml:204 `"_Spell_ID"+hex_str(256)`; g_Create.gml:1876). SUMMON is
   already ported (the Ganon1 ritual gate); its cast effect is NOTHING —
   update_spell_effects.gml:5-8 just clears the bit ✔ (read directly; grep
   confirms no other `spells_active & 256` consumer). Cost = flat 96 at
   every magic level (init_data_spells_1a.gml:93-102 ✔). This batch retires
   the port's "wizards teach next-in-order" deviation for SUMMON — the
   authentic Bulblin wizard becomes the teacher.
3. ✔ **The CuccoSpell2 upgrade wizard is in EAST_A, not TownB**:
   rm_data_init_East_A.gml:1780 ✔ — `_EastA_71` (rm_num 113, tile
   TownA_095, MUS_HOUSE1), NPC_7 **ver 2**, `_Sprite_Adam`, DK0708
   (dialogue.json `07_08_` present ✔), `_Spell_ID` 8. Already in
   spawns.json ✔ (`_EastA_71` at :6541) — zero extraction work for it.
4. ✔ **TownB is quest-1 reachable.** OW cell (193,213) = OWRC 54721 ✔
   (Overworld_init_data_2.gml:157-170, 213*256+193) is already in the
   port's ow_world.json with open:1; no quest_num gate exists on it. The
   "second-quest town" classification in DEFERRED:449/460 was wrong — the
   town was only ever an EXTRACTION hole.
5. ✔ **The extraction hole root cause** (extract_spawns.py:869-879 ✔ read
   directly): the 3 street rooms are the only rooms in the game authored as
   `"_Tile" + area + "00N"` (bare tracked `area`, Town_B.gml:31/74/113 ✔
   grep = exactly 3 hits). Resolver pattern 3 matches but
   `syms.get("area")` is never populated (`area` lives in a Python local).
   Same bug in extract_music.py:159. scene_view/scene_backdrop use the
   looser digit-grab and already carry all 10 TownB scenes ✔; all 10
   godot/data/rm_tile_data/TownB/*.json exist ✔. Missing = spawns.json
   (3 street rooms), music.json (3 street tiles), room_area_names.json
   (BULBLIN rows).
6. ✔ **DEFERRED:268-271 "no Bulblin _Map_Area_Name authored" is WRONG** —
   "BULBLIN" is authored on every TownB room (Town_B.gml:22 + every
   set_rm_data). The pause-map "???" (PauseMenu_update.gml:59-62) is an
   explicit UNDISGUISED override; disguised shows BULBLIN.

## Scope ruling

- **IN**: extractor fix + regen (diff-gated); TownB town runtime (Bulblin
  MASK arm + the 6 world deltas); MASK item; the full cucco player mode
  (moveset, draw compositor, disguise flip-book, CuccoSpell2 upgrade,
  saves/prefs); the authentic SUMMON teacher.
- **OUT (GM-dead, recorded)**: the rage/fury swarm — `mod_PC_CUCCO_3 = 0`
  ships (init_mod_control_props.gml:120) AND `dg_Cucco_rage` has **no draw
  path anywhere** (agent grep, cut feature); `mod_PC_CUCCO_2` damage bonus
  (=0, :119); `mod_CuccoUpDownThrustHB` IS 1 (:111-112) so its up-thrust
  trim is IN. The fairy FORM becomes unreachable exactly as in GM — the
  port keeps PStateFairy for the RESCUE flight only.
- **Deviation [P]**: GM PI_CUCCO1 / dg_PI_SEQ / PI_DISGUISE_PC palette
  slots — the port draws the PC true-color through its channel material
  (the recorded #179 deviation extends to the cucco sprites: they're _WRB
  palette-swap art drawn with the standard channels).

## GM ground truth (file:line, all in extracted/code)

### The cucco form lifecycle
- Flags: `is_cucco` recomputed per frame `= pc_is_cucco()` (PC_update_1:8).
  `CuccoSpell2_Option=1 / _Acquired=0 / _Active=0` defaults
  (g_Create.gml:61-64).
- cast_spell.gml bit-8 block (:17-69): without the upgrade = plain cast
  (bit set for the room, like any spell). With `_Acquired && _Option`:
  TOGGLES `_Active` (:22); to-human clears bit (`spells_active &= -9`,
  :37), nudges up 8px (:35), headroom check `find_row_solid` ≤4 tiles →
  `TransformHumanClipCorrect_timer = 24` (:31-33). Cast FX = the standard
  spell flash quartet (:9-16); sound `_Cast_Spell`. NO poof sprite.
- Costs (get_spell_cost.gml:2-15): upgraded toggle = **16** MP when
  turning OFF, **32** when turning ON; un-upgraded = the normal FAIRY
  table 160/160/120/120/80/80/80/80/60 (init_data_spells_1a.gml:42-51).
- Room persistence (g_Room_Start.gml:712-737): every A/C room start zeroes
  `spells_active`, then re-ORs bit 8 iff `mod_PC_CUCCO_1 &&
  CuccoSpell2_Acquired && _Active && _Option`.
- Saves: file `_Skill_Cucco` = f.Cucco_skills, `_Cucco_Spell02_Acquired`
  (file_save.gml:77-78 / file_load.gml:35-36); pref
  `_Cucco_Spell02_Preference` = Option (save_game_pref.gml:20 /
  load_game_pref.gml:98-101). `_Active` NOT saved → load = human.
- Reset path (g_Room_Start.gml:1020-1022): Option=1, Acquired=0, Active=0.

### Moveset (all PC_*)
- Speeds (PC_init.gml:337-345): `Cucco_HSPD_MAX1 = 24` (= human walk),
  `_MAX1_DASH = 38`, `_MAX2 = 12` (crouch), `_MAX2_DASH = 19`; the DASH
  variants apply only when `DevDash_state == 2` (the dev-pref, separate
  from the mod flag). Accel/jump launch = shared human values.
- Crouch-dash: `PC_update_horizontal.gml:6-7` — cucco may accelerate while
  Down held (`abs8b(hspd) <= hspd_max`). Cap + CS row from
  PC_update_1.gml:357-384: `_C1 = dHeld && !ogr && cs&4 && (!Disguise ||
  Halloween)`, `_C2 = cs&4 && cs&8 && (…)` → hspd_max 12/19, `cs_off_idx =
  Cucco_CS_OFF_IDX2`, `Cucco_crouching_state = 1 + ((_C1 && hspd) || _C2)`.
- Glide ✔ (PC_update_vertical.gml:89-129 read directly): terminal 3 (:92);
  while `vspd < 128` weaker `GRAVITY1`; Jump_held (+ not stunned, no
  down-thrust qual, disguise guard, `!(pc_lock & 8)`) → `Cucco_is_
  slowfalling = 1`, `vspd = vspd_prev - 1` while `vspd>1 && vspd_prev in
  (1,128)` else `vspd = !vspd_prev` (hover at 0/1); release cancels
  (:117-129: vspd=0 + vspd_grav=256-_grav_add, or vspd=1). Non-glide
  branch sets `Cucco_counter2 = 17` (wing anim seed).
- Collision: rows (PC_init.gml:411-416) `Cucco_CS_OFF_IDX1 = 2` (top 0 /
  btm 16 = half height), `_IDX2 = 3` (top 7 / btm 16, init_cs_points_
  data.gml:59-80); `cs_off_idx` set at PC_update_1a.gml:26 + the crouch
  override; BodyHB rows 29/30 via `Cucco_crouching_state`
  (PC_update_body_offsets.gml:1-7, PC_init.gml:421-422); own shield row
  (PC_init.gml:428,457-466); enemy-facing pose index (port
  player.gd:975 idx ladder) — GM cucco uses its own; resolve at coding.
- Attack: sword HB 7×4 base (PC_init.gml:476-479, PC_update_1a.gml:46-48);
  up/down thrust restore width, up-thrust −4 (mod_CuccoUpDownThrustHB=1,
  PC_update_1a.gml:28-44); thrust/beam/fire/break all skill-gated:
  `CuccoSkill_THRUST_D=1/_U=2/_BREAK1=4/_PROJ1=8/_PROJ2=16`
  (f_init.gml:103-114) × `CUCCO_CAN_*=1` (g_Create.gml:65-69); no skills →
  `spawn_pc_proj` returns -4 (:14-29); block-break gate PC_update_2b:85;
  fire-spell pass gate update_spell_effects.gml:150-155. Thrust-stab
  rotation 90/270 (PC_draw_get_cucco_rot.gml). Crouch-state-2 changes
  stab_type (PC_update_attack_1.gml:25,31).
- Damage: stun 26 vs 32, knockback 12 vs 13
  (PC_take_damage.gml:62-77, CUCCO_KNOCKBACK_REDUCTION=1).
- Water minigame seat −8 (MiniGameA_update.gml:16); held-item X mirror
  (Item_update.gml:56-66); wall-slide correction skipped
  (GO_update_cs.gml:4); NO overworld sprite change (agent grep of all
  Overworld_*).

### Draw (PC_draw.gml:12-44 + PC_udp_cucco.gml)
- 15 sprites (PC_init.gml:187-200): bodies 603-610, legs 611-614, wings
  615-616 (all 32×16 or 16×16, origin center) + damage 617 (32×32, whole).
  All 16 PNGs exist in extracted/sprites, NONE in godot/assets ✔ (agent) —
  copy 16.
- Composition: legs-first iff body ∈ {BODY4, BODY5} (PC_udp.gml:29); eye =
  1 black px at per-body offset table (PC_udp_cucco.gml:124-191, blink via
  `Cucco_counter4 & 256 && (&255) > 248`); wing last at per-body yoff
  (:247-283, flap toggles via counter2/vspd&128 airborne, random preen
  `_TIMING=256` idle).
- Body select (PC_udp_cucco.gml:30-83): damage→617 whole; hold-item→
  BODY1/LEGS1/WING2; head-fwd walk→BODY2; crouch→BODY4/5, crouch-state-2→
  BODY7/8; attack→BODY3; drawback stab_type 1→BODY6. Legs frame:
  walk_frame+1 grounded; airborne 1, slow-falling `(Cucco_counter1>>2)+1`
  cycling 0-11; map 0→L1 1→L4 2→L3 3→L2 (:84-123).
- Disguise flip-book (PC_init.gml:218-228, PC_udp_cucco.gml:21-27): grid
  {Octorok 234/235, Aneru 79/80, Lowder 195/196}, column = `irandom(2)`
  per room entry (PC_Room_Start.gml:90), frame = `!(g.counter1 & 16)`,
  drawn WHOLE (no legs/eye/wing). All 6 PNGs already in
  godot/assets/enemies ✔.
- Fall-scene (draw_falling_scene.gml:40-50): BODY1+LEGS4+WING2 + 1px eye.

### TownB world (the 6 deltas + data)
- Arm ✔ (g_Room_Start.gml:239-256 read directly): `_Bulblin` + `f.items &
  512` → 1; **mutually exclusive** (`else if`) with the Halloween 7-town
  arm. BREAK_/BURNABLE disarm shared (:788-804, shipped).
- Deltas: enemy suppression ✔ (GameObject_create.gml:156-159 read: town
  `_Bulblin` + disguised + `is_ancestor(object_index, 23)` → `state = 0`);
  Grunt spawner off while disguised (Spawner_Grunt_init2.gml:1-5); NPC
  spawner + individual NPCs off while UNdisguised (Spawner_NPC_init2.gml:
  2-6, NPC_init2.gml:1-5); music ✔ `_Battle02` while undisguised
  (Audio_Room_Start.gml:34-37 read); doors forced shut while undisguised
  (Exit_construct.gml:68-73: `open=0`, TownDoor1 sprite, yoff −8);
  pause-map `???` while undisguised (PauseMenu_update.gml:59-62).
- Disguise drop mid-room (shipped in #179/#180? VERIFY at coding): non-hold
  item spawn (GameObject_create.gml:75-78; MASK is hold=1 → safe), player
  projectile ancestors 147/149 (:120-126). Consequences all defer to next
  room start.
- MASK: obj 165 "ItmAD", sprite 459, bit 512 → `f.items`
  (GameObjectData_Create.gml:559-562, g_Create.gml:1507-1521,
  Item_update_1.gml:88-92, jingle `_GetItem01`, no text). Spawn:
  `_EastA_A8` (rm_data_init_East_A.gml:2630) — already in spawns.json ✔.
- Rooms: streets `_TownB_00/01/02` (tiles 000/001/002, 1024×256, backdrop
  C_CYN4, music slot = `_town_name1` convention); buildings
  `_TownB_40-43/50/60/64` (already extracted). OW entry = `_TownB_02`
  entry 0. town_num 9. Spawn census per agent (streets: SpGrA + 3×GeruB
  ver2 + Moa flock + SpNPA + NPC_0/1/3/4/5 rows; `_TownB_60` = the SUMMON
  wizard row w/ `_Sprite_Zant`, DK0740).
- Fast-travel: warp-grid row "DRAGMIRE TOWN" (Overworld_Create.gml:
  458-460); torch palette Bulblin → PI_BGR3 (g_Room_Start.gml:853-854) —
  check the port's FastTravel town table at coding.

## Port design

- **extract_spawns.py**: at the `area = areas[...]` tracking site also set
  `syms["area"] = area` (pattern 3 then resolves; mirrors the PalcG_064
  precedent). Same one-liner idea in extract_music.py (or extend its regex
  ladder). Regen BOTH with diff gates: every pre-existing entry
  byte-identical; additions = exactly the 3 street rooms/tiles (+
  room_area_names BULBLIN rows if that extractor consumes set_rm_data —
  check which script emits room_area_names.json).
- **player.gd**: `is_cucco` (replaces the is_fairy transform assignment;
  `is_fairy` stays for RESCUE only), the moveset deltas (caps, crouch-dash,
  glide, CS/BodyHB/shield rows, sword HB, knockback/stun), the draw
  compositor (16 textures + point eye + flip-book), `Cucco_skills` +
  `CuccoSpell2_*` statics, thrust/beam/fire/break gates.
- **main.gd**: cast pass bit-8 block (toggle/costs/clip-correct), room-start
  re-apply, Bulblin disguise arm (+ mutual exclusion with the Halloween
  arm), the 6 town deltas at their existing seams (populate enemy
  suppression, spawner gating, music hook, exit-construct door lock,
  pause-map name), MASK pickup (likely free via the generic ItmA handler —
  verify), SUMMON teacher via the extracted wizard row (retire the
  next-in-order note).
- **Saves/prefs**: file `_Skill_Cucco`, `_Cucco_Spell02_Acquired`; pref
  `_Cucco_Spell02_Preference`; `_Active` volatile.
- **Assets**: copy 16 chicken PNGs; sprite 459 MASK art (check present).
- **Soak flags**: `--cucco` (grant bit 8 + skills), `--mask` (items|=512).

## The changes
- [x] X1. Extractor fix (spawns + music) + regen + diff-gate + BULBLIN
      area-name rows.
- [x] X2. TownB runtime: Bulblin arm + enemy suppression + spawner gating
      + door lock + `_Battle02` + pause-map `???`/BULBLIN + MASK pickup
      + SUMMON teacher authentic + fast-travel row check.
- [x] X3. Cucco core: flags/cast/costs/persistence/saves + moveset
      (caps, crouch-dash, glide, CS rows, damage deltas, skill gates).
- [x] X4. Cucco draw: 16 assets + compositor + eye/wing/legs anim +
      disguise flip-book + fall-scene + damage pose.
- [x] X5. Upgrade wizard `_EastA_71` ver-2 gating + skill grant + DK0708.
- [x] P. Probe pins: cc_ (speeds/rows/glide decay/skill gates/costs/
      persistence), tb_ (arm exclusivity, deltas, BULBLIN name, extraction
      counts), mk_ (MASK bit/hold).
- [x] V. Imports + suite 7/7 + soaks (TownB entry disguised/undisguised,
      cucco tour w/ upgrade toggle, MASK pickup, Mido wizard still FAIRY-
      teaches-cucco) + export + DEFERRED (tick :449/:460 TownB rows w/
      corrections, tick the cucco parked row, RECORD: rage swarm GM-dead,
      fairy form GM-unreachable, palette [P]) + HANDOFF + memory.

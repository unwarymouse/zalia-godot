# ZALiA → Godot Port — Progress Log

## Session 15 (2026-07-03) — spawners 1-3, boss rewards, spell learning

- **Spawner emitters** (SPAWNER_PLAN.md; phases 1-3): `spawner.gd` — activates near
  camera, emits on a cadence, per-spawner child cap (replaces GM's shared 32-GOC pool).
  SPAWNER_MAP wires 9 Sp** types: enemy spawners (SpGrA→MoblA, SpBaA→Bot, SpMoA/SpMaA→
  Moa, SpWoA→Wosu) reuse _make_regular_enemy (extracted helper); projectile/drop/bubble
  spawners (SpRoA/SpBuA/SpDrA/SpPoA) reuse Projectile (horizontal bolt / falling drop /
  rising bubble). Children get drop_class 0 (is_from_spawner). Live-verified caps hold
  (EastA_135: 5 alive from 2 spawners; DthMt_005: 4 from 3). SpTr traps + SpNP friendly
  still markers (phase 4 pending). Added Projectile top-despawn (yt<-48) for bubbles.
- **Boss rewards**: HP_MAX/MP_MAX now static vars (were const). Heart container (ItmB0)
  = permanent +16 max HP (cap 128) + refill; magic container (ItmB1) = +16 max MP;
  _1UP = +life; _CRYSTAL = palace++. Boss-defeat edge detection in main (boss group
  empties → _on_boss_defeated): palaces_done++, full heal, _Fanfare, "PALACE COMPLETE"
  banner, autosave. Live-verified (PalcA_012: palace 0→1 on boss removal). HUD shows
  x<lives> P<palaces>.
- **Spell learning**: spells_learned bitmask starts with SHIELD(1) only; NPC_7 wizards
  teach the next spell in order (SHIELD/JUMP/LIFE/FAIRY/FIRE/REFLECT) on talk (once).
  _cast_spell + _cycle_spell (Tab) gated on learned; HUD greys unlearned spells "(?)".
  P key = debug learn-next. Save persists hp_max/mp_max/lives/palaces/spells/atk.
- probe_player +8 (containers, spell bits/gate); both probes green.
- **EXPORTED WINDOWS BUILD**: `build/ZALiA.exe` (163MB, embed_pck single-file).
  Installed Godot 4.7 export templates (downloaded 1.28GB .tpz → %APPDATA%/Godot/
  export_templates/4.7.stable). export_presets.cfg = Windows Desktop x86_64 embed.
  **EXPORT GOTCHA (fixed)**: TileDB enumerated res://assets/tilesets/*.png via
  DirAccess.get_files() — fails in an exported PCK (source PNGs become .ctex, only
  load()-by-path remaps). First export rendered `cells:0 skip:1886` (no tiles).
  Fix: generated data/tilesets_manifest.json (51 names) + TileDB reads it (DirAccess
  fallback for editor). Re-export → `cells:1886 skip:0`, tiles render. Scene JSONs
  enumerate fine (not imported). Verified: exe boots headless + renders PalcA_016
  (notes/exported_build2.png) standalone. Both probes still green with manifest TileDB.

---

## Session 13 (2026-07-03) — ALL BOSSES, FAIRY/REFLECT, 30-enemy roster, real dialogue (tasks 33-36 DONE)

- **BARBA** (PalcF_033): lava serpent — pits auto-derived from the scene's liquid grid
  (surface runs → pit centers); HIDE→RISE→ATTACK(fire breath ×2)→SINK cycle, pit choice
  50% nearest/50% random; head-only weak point, segments ding. 16hp/500xp.
- **THUNDERBIRD** (PalcG_021): sweeps the arena top with wing-bob, dives when above
  Link, fireball rain; face reveals + turns blue after first damage; face = weak point.
  24hp/700xp. **On death spawns SHADOW LONK** (authentic sequence).
- **SHADOW LONK** (`boss_shadowlonk.gd` + L debug key): dark Link from the SAME skin
  atlas w/ dark palette; PC-style physics (update_y2), fencing spacing (close/back off),
  mirror jumps (jumps when you jump!), stab windows, blocks frontal hits when grounded.
  16hp/1000xp.
- **GANON** (PalcH, Ganon1/2/3 spawns): the GANON SKULL — layered main/horns/eyes/mouth
  sprites, drift pursuit + sine wobble, fireball spit, **teleports when struck**.
  32hp/1000xp; death plays _GannonLaugh.
- **FAIRY spell** (16mp): transform to 8×16 fairy — free 4-dir flight at HSPD_FAIRY=24,
  gentle sink when idle, no attacks, reverts on scene change. **REFLECT** (8mp):
  crouch-blocked bolts return as `reflected` shots that damage BOSSES (the Carock
  mechanic — a reflected bolt hurts any boss for 4).
- **30-enemy roster** (`extract_enemies.py` → enemies.json): sprites auto-derived from
  objects.json + naming-convention frame pairs (52 sprites); archetypes walk/hop/float
  on make_generic() paths (Megmat, Ache, Geldarm, Stalfos, Deeler, Goriya, Tektite,
  Wosu, Daira, Leever, Zora, Wizard, Fokka, Doomknocker...). **TorchA (663 spawns) =
  animated torch decoration.** Only spawner objects (Sp**) remain as markers.
- **Real NPC dialogue**: data_spawn `"_Dialogue" + DK var` extra args extracted (DK
  string constants seeded from RoomData_Create) → 111 bound spawns, 93 resolving to
  real text; NPCs prefer their bound text over the positional fallback.
- Gotcha: multi-step python patch scripts — an assert midway loses earlier replaces
  (write-at-end). Patch via Edit tool per hunk instead.
- All probes green. **All 8 boss types + Ganon done. Enemy roster ~complete.**

---

## Session 12 (2026-07-03) — saves, spells, CAROCK + GOOMA (tasks 30-32 DONE)

- **Save/load** (`save_game.gd`): user://save.json — player stats/items/mp, current
  scene, and per-scene consumed set (collected pickups stay gone on revisit; doors
  TODO same treatment). F5 save / F9 load.
- **Spells**: MP meter (64, cyan HUD bars; jars now restore MP), Tab cycles
  SHIELD(8)/JUMP(8)/LIFE(16), C casts. SHIELD halves damage (PC_take_damage >>1),
  JUMP switches to the VSPD_JUMP2 high-arc cases (now implemented in _set_jump),
  LIFE heals 32. Spells clear on scene change (authentic). FAIRY form deferred.
- **CAROCK** (`boss_carock.gd`, PalcD_025 + EastA_077 v2): teleport cycle
  (150f visible / 50f hidden, reappears near player's side), magic bolts at
  fixed cadence, vulnerable only briefly after appearing (v1 stand-in for the
  REFLECT-spell mechanic — noted). PUR palette, 12hp.
- **GOOMA** (`boss_gooma.gd`, PalcE_006 + PalcG_029 v2): paces, ball-and-chain
  flail (drawn ball+chain links) orbits idle and lashes on 15f swings; armored
  during swing, vulnerable otherwise; 20hp. ORG palette.
- All probes green. Screenshots: boss_gooma.png, boss_carock.png.
- **5 of 8 bosses done.** Remaining: Barba, Thunderbird, ShadowLonk (+ Ganon 1-3).

---

## Session 11 (2026-07-03) — inventory/raft, REBONACK, town NPCs (tasks 27-29 DONE)

- **Quest-item inventory**: f.items bit flags extracted into items.json (RAFT=4,
  GLOVE=2, BOOTS=8, HAMMER=64, SWORD=32768...); pickups set bits; HUD draws owned
  item icons. **Raft works**: 7 raft routes extracted from OW `_Raft` objects
  (paired by 4-digit route ids); stepping on a dock with the raft glides Link
  across the water to the paired dock (input locked). I key = debug raft.
- **REBONACK** (`boss_rebonack.gd`, PalcC_012/PalcF): phase 1 hovering mech-horse
  charges with vertical sway, rider = weak point (body dings); at 0 HP he
  DISMOUNTS into a blue Iron Knuckle fencer (phase 2, reuses EnemyWalker); killing
  it ends the boss (300 XP). Sprites 314-317 (horse halves + rider).
- **Town NPCs + dialogue**: NPC_0..E spawns become wandering townsfolk (walk/pause
  cycles, A-E sprite variants, palette-varied); stand close + Up = **Zelda II
  dialogue box** (typed text, `<`-code line breaks). 152 dialogue texts extracted
  (dialogue.json) — selection is positional/hashed for now; proper per-NPC quest
  binding (spawn datakeys + quest state) is a later pass.
- All probes green. Screenshots: boss_rebonack.png, town_npcs.png.

---

## Session 10 (2026-07-03) — scene-jump, ITEMS, stat tables, HELMETHEAD (tasks 23-26 DONE)

- **G key** = scene-jump prompt (prefix match on scene names).
- **Items live**: item spawns were hiding in ASSIGNMENT-form calls (`_dk = data_spawn(...)`)
  — extractor now normalizes those, recovering **172 item spawns** (+82 more exits,
  1516 total). Item registry decoded from g_Create dm_ITEM blocks →
  godot/data/items.json (34 objects: ItmD0=_KEY spr 469, ItmE0=_JAR, ItmF0=_PBAG,
  ItmB0=_HEART, quest items _CANDLE/_RAFT/_HAMMER/...; 28 sprites copied to
  assets/items). ItemPickup node: KEY +1, PBAG +50xp, JAR +16hp, HEART full heal,
  quest items = chime+collect (inventory system later).
- **Real stat tables** → godot/data/stats.json: dg_enemy_damage 16×9, dl_HP (40),
  dl_XP (37). They VALIDATE the hand-set v1 values (dmg lvl1=16 ✓ dl_HP[3]=3 ✓).
  Per-object HP_IDX/XP_IDX extraction (init2 switches) still TODO.
- **HELMETHEAD** (`boss_helmethead.gd`, PalcB_016): paces, fires sinking fireballs
  every 128f, **pops a helmet head every 2 sword hits** (head flies up-away, boss
  invulnerable 96f + shield dings), 3 heads then vulnerable; 16hp, 300xp, BLU palette.
- All probes green. Screenshot notes/boss_helmethead.png.
- UMT one-liner note: UndertaleModCli sometimes hangs after ScriptMessage — wrap in
  `timeout` and re-run; output file lands before the hang.

---

## Session 9 (2026-07-03) — OW feel/encounters, HP/HUD, doors, HORSEHEAD (tasks 19-22 DONE)

- **OW grid movement**: committed 8px half-cell steps (Zelda II feel); roaming
  encounter blobs (spr_OW_enc_char_1/2, weak/strong) chase in grid steps; catching the
  player pulls into a random `_Encounter`-tagged room of the nearest area (32 encounter
  rooms extracted via set_rm_data "_Encounter" tag). Blobs are slower than walking —
  they only catch you when you stop (authentic).
- **HP/XP/HUD**: Player statics hp(64)/xp/keys; touch damage 16 (dg_enemy_damage lvl1),
  death → respawn + full heal + _PC_Death. Enemies: GameObj vitals (hurt() with 16f
  per-swing cooldown + white hit-flash; sword power 2); HP per type (Bot 3, Octorok 3,
  Myu 2, Moa 4, Giru 6, Geru/Moblin 8, IrKn 16) with XP awards. HUD strip: LIFE bars,
  XP, KEYS, boss bar. NOTE: dg_enemy_damage (9×16) + dl_HP/dl_XP tables are in
  data_stat_damage/init_data_hp/init_data_xp — full extraction pending; v1 values hand-set.
- **Doors/keys**: LoDoA locked doors (32 spawns) = 8×32 solid barrier written into the
  solid grid; touch with a key → consume, rise open, clear cells. K key = debug key
  grant (item pickups NOT in spawn tables — items flow through another system; TODO).
- **HORSEHEAD** (`boss_horsehead.gd`): layered sprites (legs/body A-C/mace/head),
  IDLE→DRAWBACK(15f)→SWING(15f mace hitbox)→IDLE, paces to DISTANCE1=32, 16hp
  (8 head-hits at sword 2), **head-only weak point** (body dings), 200 XP. Spawns from
  real data (PalcA_012, PalcE_018). Boss HP bar in HUD. Quest-2 mace projectiles TODO.
- Probe updated for multi-hit enemies (kill loops re-press attack); ALL GREEN.
- Screenshot: notes/boss_horsehead.png (Link vs Horsehead + full HUD).

---

## Session 8 (2026-07-03) — overworld walking mode (task 18 DONE)

- OW↔scene links live in the OW map's OBJECT PROPERTIES: `_Exit_*` objectgroups have
  `_RmName`/`_Open` custom props (cell = x/16, y/16); `_Scene_OWRC` objects bind rooms
  to OW cells for position display AND scene→OW drop points. Extracted to
  godot/data/ow_map.json (268 exits, 316 scene_owrc entries) — NOTE Tiled props use
  padded room hex ("_EastA_02") vs GM's unpadded keys ("_EastA_2"); normalized.
- `ow_player.gd`: top-down 4-dir walker (0.75 px/f), corner-sampled collision vs the
  16px `_Solid` grid, sprite = skin atlas ROW 6 cols 0/1 (the 8×16 overworld Link),
  PC palette swap reused.
- main.gd: OW mode — scene exits with goto=OW → `_travel_to_ow()` (drop at the room's
  scene_owrc cell, guard cell prevents instant re-entry); walking onto an open `_Exit_*`
  cell → `_travel_from_ow()` (enter room at its OW-connected exit spawn). ENTER on the
  overworld view spawns the OW walker. `--shotdelay=N` test flag for delayed captures.
- Verified: EastA_002 → walk left → overworld at cell (143,141) → walking the East
  Hyrule roads (notes/ow_walk2.png). Both probes green.
- TODO next: OW encounters (roaming monsters → battle scenes), raft/boulder specials,
  Zelda II grid-step OW movement feel (current: free movement), OW area music variants.

---

## Session 7 (2026-07-03) — palettes, exits, enemy wave, fencing (tasks 14-17 DONE)

- **MOB palettes** (task 14): PAL_MOB_SET1/2 decoded into palettes.json (mob_field/
  mob_dungeon, W/R/B/G slots); GameObj.apply_mob_palette(idx) cached materials.
  Bot ver1=BLU ver2=RED ver4=PUR; Octorok ver3=PUR; IrKn ver3=BLU. Verified visually.
- **Exits** (task 15): data_exit decoded (name = area+rm+hex2(num); num bits 16R/32L/
  64D/128U; goto = 10th arg: 0=OW, exit-name expr). extract_spawns.py gained a string-
  expression evaluator (ev_str: literals/area vars/EX??_/hex_str()/rm_num_/tracked vars)
  + sequential RoomData_Create seeding (viewW/H()=480/270). spawns.json now
  {tiles:{...}, rooms:{room:{tile, exits[]}}}: **1434 exits, 925 room-resolved, 490 OW,
  15 unresolved**. Viewer: walking off map edge resolves the matching directional exit →
  _travel loads dest tile + places player at dest exit spawn cell. Test hooks:
  --walk=R/L, --spawncell=X,Y (GameInput.force_held). Verified DthMt_015→016 headless.
- **Enemy wave** (task 16): EnemyFloat (BUBBLE bounce+sword-immune, MOA float-tracker,
  GIRU hover-crawler) + Myu (slow walker) + IrKnA (chase walker). Sprites resolved via
  UMT (Skull/Moa/Girubokku/Myu/Iron_Knuckle sets).
- **Fencing + projectiles** (task 17): Projectile class (4.4 arc, vspd_adj=2, shield
  rule: frontal block when guard height matches — stand=high, crouch=low); Moblin
  throws spears (128px range, 64f cooldown); Geru/IrKn are `fencer`s: shield blocks
  frontal sword hits (ding) unless mid-stab; periodic 20f stab windows with blade
  hitbox; re-face only every 64 ticks (frame-by-frame re-facing made them unkillable —
  caught by probe).
- probe_player: **33 checks, ALL PASS** (adds fencer frontal-block + rear-kill).

---

## Session 6 (2026-07-03) — scene music (task 13 DONE)

- `scripts/extract_music.py` → `godot/data/music.json`: per-room music theme from
  set_rm_data arg 2 (MUS_* consts / "_Theme" literals; palace default _Dungeon1,
  else _Battle1) + theme→file map from Audio_Create _Default entries **incl. intro+body
  pairs** (e.g. Parapa dungeon = assets 16 intro + 17 body) and the registry's loop
  idioms (`_theme = "_Dungeon"+hex_str(++_a)`, town `_theme = _town_name`).
  634 rooms mapped, 12 themes used, 10 OGG/WAVs copied to godot/assets/music.
- Viewer: AudioStreamPlayer at -6dB, plays intro once → body looped
  (AudioStreamOggVorbis.loop at runtime), switches on scene change, overworld theme on O.
- Regression green (27 checks). NOTE: music correctness is ear-verified by the user;
  headless run only proves no errors.

---

## Session 5 (2026-07-03) — walker enemies + SFX (tasks 11-12 DONE)

- **EnemyWalker** (`enemy_walker.gd`, extends GameObj): parameterized walker —
  Octorok (full Octorok_update port: patrol hspd 8, wall-turn, re-face on counter
  cycle, hop pulse vspd=224 every 128f) + GeruA/B and MoblA as simplified
  approach-walkers (real speeds; shield-fencing/spear AI later). Sprites resolved via
  UMT (Octorok 234-237, Geru 165-168, Moblin 222-227) → godot/assets/enemies/.
  Wired into _populate_spawns; verified in EastA_002 (two Gerus converge on Link).
- **SFX system** (`game_audio.gd` + `scripts/` audio extraction inline): Audio_Create's
  _Default set parsed → godot/data/audio_themes.json (59 themes → files, index into
  sounds.json = SOND asset id); 59 wavs copied to godot/assets/sounds. GameAudio.play
  ("_Stab"/"_PC_Damage"/"_StrikeEnemy") with 8-player pool; stab sound timing matches GM
  (crouch stabs at start, stand stabs at phase 2). Pool re-hosts safely after host free.
- probe_player now 27 checks (adds octorok patrol/bounds/grounded-fraction/sword-kill);
  ALL PASS. Music deferred to task #13 (MUS_ args in set_rm_data, big oggs).
- Session interrupted by a Claude Code app restart mid-task — no state lost (notes,
  tasks, disk artifacts all present; stale session-2 monitors reported themselves closed).

---

## Session 4 (2026-07-03) — GameObj refactor + real spawn tables (tasks 9-10 DONE)

- **GameObj base class** (`game_obj.gd`): byte helpers, grids, sensor tables,
  step_x_44/step_y_44 (4.4 both axes for GOs), update_y2 (PC whole-px),
  update_cs_base, solid_clip_correction, oneway_uses_vsub flag (GO vs PC one-way
  qualification). Player + EnemyBot slimmed onto it; all 22 probe checks unchanged.
- **Spawn tables decoded**: placements are NOT in GameObjectData_Create (that's the
  per-object PROPERTY db: HB/CS/HP/XP/palette codes). Real placements live in
  `rm_data_init_<Area>.gml` as `data_spawn(rm+"_PRXM"|"_PRIO", obj_asset_id, ver, x, y)`
  inside per-room blocks (`rm_num = N; set_rm_data(area+hex_str(rm_num), ..., "_Tile"+area+"NNN")`).
  Logical rooms are 2-hex keys (_EastA_0E); tile files are the 3-digit names; the _Tile
  arg links them. `scripts/extract_spawns.py` = mini GML expression interpreter
  (assignments, + - * << >>, parens, name++) → `godot/data/spawns.json`:
  **2551 spawns across 470 scenes** (304 args still unresolved — function-call args, torch
  strips mostly). Object asset id → name via `extracted/meta/objects_order.txt` (UMT --line).
- Viewer `_populate_spawns()`: Bot_A spawns real EnemyBots at authentic coordinates;
  other objects show as magenta markers. Verified in DthMt_002 (bots + Moblin markers,
  notes/spawns_dthmt002.png).
- Top spawned objects (port order guide): TorchA 625, Bot_A 239, BubbA 136, Octorok01 131,
  Moa_A 84, GiruA 79, Myu_A 75, MegmA 54, IrKnA 53, SpDrA 51, Ache01 45, GeldA 44.
- NEXT: #11 walker enemies (MoblA/Octorok/Geru), #12 audio autoload, doors/exits
  (data_exit lines already in rm_data_init — same interpreter can extract them).

---

## Session 3 (2026-07-03) — sprites, hazards, first enemy (tasks 6-8 DONE)

- **Link renders for real**: skin sheets are 16 cols (behavior poses, `_Clm` table in
  PC_init) × 7 rows (shield1/2, body, disguise, sword1/2 (+heads)) of 64×64 frames; pose
  art at (24,16)-(40,48), feet y=48. Default = asset 19 `spr_PCSkin_KazunobuShimizu_Link01`
  → assembled to `godot/assets/pc_skin_link01.png` (16×7 atlas). Draw = body+shield+sword
  rows layered at behavior column, mirrored around bbox center. PC palette PAL_PC_1 =
  W→#FCBCB0 skin, R→#4CDC48 tunic, B→#887000 hair, G→#010101, Y→#FCFCFC sword (corrected 2026-12-24: C_SWDH = C_WHT1)
  (p_init:753 build_pal(C_RED1, C_GRN2, C_YLW3, C_BLK1, C_SWDH)) via swap shader.
- **Hazards**: layer tags → grids (SPIKE01/02=208/209, BREAK_01..04=160/163/168/171,
  LIQUID_01..03=172/173/174; value low byte, stored per nonzero cell of tagged layer).
  Player: liquid-172 at feet point while airborne → death respawn; spikes in hitbox →
  knockback (hspd=±10, vspd=254, stun 32, iframes 4, PC_take_damage no-inst path).
  Crumble/BREAK behavior + TempSolid + HIDDEN reveal still TODO.
- **First enemy — Bot** (`enemy_bot.gd`, self-contained): GO physics = 4.4 fixed on BOTH
  axes (updateY w/ sub carry), gravity VSPD_INC=2/frame, term 80, hop INIT_VEL=229(-27),
  HSPD_JUMP=16, 1-in-128/frame hop-toward-player, 16×16 body (CS_OFF idx 2 sensors).
  Touch → player.take_damage_from (pushback 13 away). Sword hitbox (STAB_STAND yt+9 /
  STAB_CROUCH yt+17, 16×5 front) kills it. Sprites spr_Bot_Norm/Squish/Ball + eyes.
- probe_player.gd now 22 checks, ALL PASS (movement, jump, wall, spike, lava-respawn,
  bot hop/AI/touch/sword-kill). Screenshot notes/player_bot_palace.png.
- Viewer keys: ENTER player, B bot, ESC despawn. Gotchas hit: landing resets attack_phase
  (so stab-after-knockback needs grounding); test bots hop off open map edges (GM uses
  GOB_despawn — not yet ported).
- NEXT: #9 spawn tables (GameObjectData_Create → JSON), #10 GameObj base-class refactor,
  then audio autoload (498 sounds ready), scene transitions/doors, more enemies.

---

## Session 2 (2026-07-03) — player port (Godot now 4.7: Q:\godot_v4.7)

Decoded the player engine from GML — it's NES-exact byte physics:
- `hspd`: signed byte, **4.4 fixed point** (24 = 1.5 px/f), `hspd_sub` subpixel carry (updateX).
- `vspd`: signed byte, whole px/f; `vspd_grav` fractional accumulator (updateY2).
  Jump: vspd=252(-4)/251(-5), grav accum start 240/128/0 by run speed; rising grav 48 (held) / 72; terminal 5.
- `cs` bits: 1 right, 2 left, 4 ground, 8 ceiling — from 8 sensor points (dg_CS_OFF idx 0,
  bbox 16×32: Top(4,0)(12,0) Btm(4,32)(12,32) Rgt(15,6)(15,26) Lft(1,6)(1,26) + PC mid probes).
- `ogr`: 0 grounded / 1 jumped / 2 fell. Landing snaps feet to 8px grid (solid_clip_correction).
- Tile collision = `global.dg_solid` grid: marker-bank tile index = solid_type (1 solid, 2 one-way).
  One-way qualifies when falling and (footY - tiletop)&7 < 4 (csBtm_qual_oneway).
- Attack: phases 1..4, timers 6/6/6/32 (decrement in update_game_timers), stab_type stand/crouch,
  phase-4 cancel on A/R/L/D. Grounded attack roots (GM `!ogr` = grounded — inverted-logic trap!).
- Input bits (Input_Create): R=1 L=2 D=4 U=8 B=64 A=128.

Godot side: `player.gd` (faithful transliteration, placeholder rect visuals),
`game_input.gd` (NES pad emu: arrows + X jump + Z attack), solids grid meta in scene_loader,
viewer integration (ENTER spawn at camera, ESC despawn, camera follow).
`tests/probe_player.gd` = deterministic physics probe (synthetic input).

Deferred: cucco/fairy forms, drown/rescue/spikes/break tiles (PC_update_1c hazards),
sword hitboxes vs enemies, real sprites (skins are runtime-assembled 64×64 pose atlases
via dev_create_pc_skin_sprite — 19K LOC generator; PCSkin_DEFAULT_SPRITE=19).

**RESULT: player controller VERIFIED.** `tests/probe_player.gd` all 13 checks pass:
settle+grid snap, accel to hspd=24 exactly (78px/64 ticks), friction stop, 35px jump
with pixel-exact ground return, wall stop (cs) without embedding. Screenshot
`notes/final_player_palace.png` = player grounded on Palace 1 floor. All-maps
regression still green. Attack phases (1-4, stab/crouch-stab) ported too.
Viewer: ENTER spawns player at camera / ESC back to fly cam; arrows + X jump + Z attack;
`--play --shot=` for automated visual checks. Probe gotchas: EastA_014's bottom-left
pocket is enclosed (walk test hit real cliff) and left map edges are open exits — the
runway finder now scans multiple maps with 10-row headroom.

Session-2 environment note: **Godot upgraded to 4.7 (Q:\godot_v4.7\Godot_v4.7-stable_win64.exe)**;
project features bumped; NOTE — a stale hung `--import` (from the 4.6→4.7 cache migration)
must be killed before headless runs, second import run was clean+fast.

---

# (Session 1 log below)

## Session 1 (2026-07-02)

### Done
1. **Extraction** (UndertaleModTool CLI 0.9.1.1, custom headless script `scripts/extract_all.csx`):
   - 2066 code entries decompiled, **0 failures** → `extracted/code/*.gml` (167K LOC)
   - 727 sprites (6391 padded frame PNGs + origins/bbox in `meta/sprites.json`)
   - 498 sounds incl. audiogroup .dat contents (302MB) + volumes in `meta/sounds.json`
   - 51 tileset banks, 8 shaders, objects/rooms/scripts metadata JSONs
   - Rerun: `tools/UTMT_CLI/UndertaleModCli.exe load game/data.win --scripts scripts/extract_all.csx`
2. **Architecture** documented in `ARCHITECTURE.md` (master tick, layer-name DSL,
   TSRC/palette systems, spawn data in generated GML, randomizer).
3. **Godot project** at `godot/` (480×270, viewport+integer stretch, gl_compatibility):
   - `TileDB` builds TileSets at runtime from the 51 banks (8×8 scenes / 16×16 overworld);
     palette-suffix tsx names alias to base art (verified: TSRC registry only knows base names).
   - `SceneLoader` loads the original Tiled JSONs verbatim (shipped in `godot/data/`),
     classifies layers by the name-DSL, paints cells (flips honored), builds merged-rect
     collision from SOLIDS, stores data layers as meta.
   - **Palette system ported** (`palette.gd`): per-map 4×8 color table decoded from the
     `palette` layer (v3 list + v4 color-grid paths), per-layer palette index from
     BG/FG name digits, PERMUT_ reorders, canvas_item swap shader.
   - Viewer `main.tscn`: WASD fly, PgUp/PgDn cycle all 663 scenes, O = overworld,
     F12/--shot screenshots, --scene=NAME.
   - Headless probe `tests/probe_load_all.gd`: **all 663 scenes + overworld load;
     2.02M cells; 0 unresolved tilesets; 0 failures** (~2.5s).
   - Visual verification: Palace 1 silver bricks + black bg, East Hyrule forest,
     pixel-exact palette swap repro (`--debugpal` mode).

### Key debugging lessons
- Godot 4 canvas_item fragment: `COLOR` arrives **pre-multiplied by the texture sample**;
  use a `varying` captured in `vertex()` for pure modulate. (Symptom: colors multiplied
  by source art — `#B2B2B2` → `#B20000` on red-keyed pixels.)
- New `class_name` scripts need a `--headless --import` pass before `-s`/run sees them.
- GM `.txt` caches = GM binary serialization in hex (`ds_map` magic 402, `ds_list` 302);
  all regenerable from Tiled JSONs — decoding not required for rendering.
- GM color ints are BGR. NES-palette colors live in `dl_COLOR`/`dl_COLOR01` literals
  in `p_init.gml` → extracted by `scripts/extract_palettes.py` → `godot/data/palettes.json`.

### Next (session 2+)
1. **Player port** (`p_init` 1164 LOC, `PC_update_1/2`, hitboxes) — task #5, started not begun.
   Entry chain: `g_Step` → `g_Step_A2` → `PC_update_*`. Use decompiled GML as spec.
2. Scene BG fill color (GM room clear / BGWALL fills) — some areas expect colored backwall.
3. Liquid/BREAK/HIDDEN layer behaviors (tags already parsed into meta).
4. Entity spawns: convert `GameObjectData_Create` + `rm_data_init_*` tables → JSON.
5. Enemy/GameObject framework mirroring GOB hierarchy; Audio autoload (498 sounds ready).
6. Overworld mode (16×16 set + objectgroups already loading).
7. Dark palettes (PI_DRK1 pairs), scene transitions, quest-2 name remapping
   (`get_scene_tile_file_name`), randomizer later.

### Open questions
- Solid-color swatch tiles drawn as-is — matches probe evidence, but compare a few rooms
  against the real game when convenient.
- `ts_Man_made_5a_WRB` / `Bricks_*` / `ts_text_1a` referenced by maps but absent from
  TSRC registry and never hit by drawn cells — believed editor-only. Watch for gaps.

# Global variables, macros & constants

Areas **5** (globals), **7** (macros), **8** (constants) of the
[docs/gm](README.md) set. All `[V]` from the cited sources; registry
inventories are mechanically generated from the create scripts.

---

## §1 Global variables

GM globals live in three places: `global.*` variables, and — far more —
**fields on five persistent manager instances** referenced by their object
names: `g` (game state), `f` (save/file state), `p` (palette/presentation),
`Input`, `Audio`. `global.pc` (the Lonk instance) and `g.go_mgr` (the
GameObjectMgr instance) are instance handles stored globally. Creation order
and ownership: [ENGINE_SPINE.md](ENGINE_SPINE.md) §1.2.

### 1.1 `g` — game state (`gml_Script_g_Create.gml`, 2,101 lines; depth −283)

Registry census (mechanically extracted): **28 ds_maps · 37 ds_lists ·
27 ds_grids · 91 ALL_CAPS pseudo-constants.**

**ds_maps** — `dm_ITEM` (item registry, §SAVE_INVENTORY), `dm_NPC`,
`dm_Spell` (spell bits + town mapping), `dm_TILE_DEPTH`, `dm_cut_scene`,
`dm_dungeon`, `dm_exit_leave_history`, `dm_go_prop` (per-object props),
`dm_go_scr` (script bindings `"_ini1"+name` …), `dm_hidden_tiles`, `dm_rm`
(room/exit registry), `dm_room_history` (256-entry ring), `dm_scene_wall_data`,
`dm_scene_wh`, `dm_spawn` + `dm_spawn_DEFAULT` (spawn tables + permission
defaults), `dm_tile`, `dm_tile_layer_data`, `dm_tileset`, `dm_town`, plus
rando/dev maps (`dm_RandoEnemy`, `dm_RandoHints(+Recorder)`,
`dm_randomized_tiles01`, `dm_scene_rando`, `DropSpawner_dm`,
`DungeonLayoutRandoTesting_dm`, `FileCleaning01_dm`).

**ds_lists** — stat rows `dl_HP`/`dl_XP` (+`_DEFAULT`s), `dl_XP_DRAIN`,
`dl_TILE_DEPTHS` + `dl_TILE_DEPTH_NAMES` (16 depth slots, §PRESENTATION_UI),
`dl_exit_dirs`, `dl_AREA_NAME`, `dl_Enemy_OBJVER`, `dl_MenuFrame_TSRC`,
`dl_game_font`, `dl_spell_history`, `dl_Spell_STR`, `dl_niao`,
`dl_solid_inst`, `dl_hidden_tiles`, `dl_ceiling_bottom_rc`,
`dl_cont_spr_hp/mp`, `dl_HeartPiece_SPR`, `dl_Fairy_SPRITES`,
`dl_rising_xp_spr`, `dl_WalkAnim_DURATION`, `dl_pal_swap_depths`,
`dl_MapItem_ITEM_IDS`, StarSky/rando/dev lists.

**ds_grids** — collision & tiles: `dg_solid`(+`_def`),
`dg_RmTile_Current/Break/Liquid/Spike`(+`_def`s), `dg_RmTile_TempSolid`,
`dg_tile_anim`, `dg_anim_liquid`, `dg_anim_clouds`; combat tables:
`dg_BODY_HB`, `dg_ShieldHB`, `dg_CS_OFF`, `dg_enemy_damage`(+`_DEFAULT`),
`dg_chain`; spawning: `dg_spawn_prio`, `dg_spawn_prxm`; spells:
`dg_spell_cost`(+`_DEFAULT`) (`g_Create:1902` — `SPELL_COUNT+1` × 9 rows,
filled per spell/level by `gml_Script_init_data_spells_1a.gml`); NPC art
`dg_NPC_SPR`; presentation `dg_StarSky_data`, `dg_YxY_`.

**Scalar field groups** (assignments throughout `g_Create` + runtime):

| group | representative fields |
|---|---|
| view/camera | `VIEW_W 480`, `VIEW_H 270`, `VIEW_W_/H_` (halves), `VIEW_CLMS/ROWS`, `view_lock`, `view_lock_rm`, `view_lock_boss`, `view_x/y_page_min/max`, `ViewCatchUp_*` |
| room geometry | `rm_w/h`(+`_`halves), `rm_clms/rows`, `rm_tile_count`, `rm_clm0/row0`, `rm_pages_x/y`, `rm_brightness` |
| identity | `area_name`, `rm_name`, `rm_num`, `dungeon_num/name`, `town_num/name`, `coming_from` (FILE 1/CONT 2/DEAD 3/RM_A 4/RM_C 5) |
| counters/timers | `counter0` (every unpaused frame), `counter1` (gameplay only; reset per room — ENGINE_SPINE §2.5), `timer_a1/a2/a3`, `timer_b`/`timer_b1` (21-frame slow units), `boss_stun_timer`, `control1_timer`, `EnterRoom_control_timer`, `EnterRoom_SpawnGO_timer`, `ChangeRoom_timer`, `FallScene_timer`, `ScreenShake_timer`, `WalkAnim_timer` |
| encounters | `encounter_type`, `ENC_WEAK 1`, `ENC_STRG 2`, `ENC_FARY 4`, `in_safe_encounter` |
| exits | `EXIT_DIR_MID 0 / RIGHT 16 / LEFT 32 / DOWN 64 / UP 128`; `EXIT_TYPE_STANDARD 0 / DOOR 16 / ELEVATOR 32 / PIPE 64`; `exit_enter` |
| spawning | `SPAWN_DIST1_X/Y`, `SPAWN_DIST2_X/Y`, spawn grids above |
| GUI/game flow | `gui_state` (+`gui_state_NONE/DIALOGUE1/2/3/…`), `gamePaused`, `app_paused`, `app_adv_frame`, `pc_lock`, `cutscene`, `game_end_state`, `spell_cast_this_frame`, `dialogue_started_this_frame` |
| HUD/art ids | `SPR_ICON_ATK 669 / MAG 670 / LIF 671`, `HUD_state`, item sprite ids (`SPR_ITEM_*`) |
| debug/dev | `can_show_debug_overlay`, `can_draw_hb/cs/Exit_hb`, `use_StabToCheat`, `DevTools_state`, `RenderFrameDelay_state` |
| mods/rando | `mod_*` feature flags, `CuccoSpell2_*`, `global.randomized`, `global.*Rando*_enabled`, `global.Rain_*`, `global.use_pal_swap`, `global.RetroShaders_enabled` |

### 1.2 `f` — save/file state (`gml_Script_f_init.gml`, 183 lines; depth −279)

Registries: **19 maps** (`dm_quests`, `dm_kakusu`, `dm_keys`(+`_DEFAULT`),
`dm_openedLocks`, `dm_jars`(+`_DEFAULT`), `dm_PBags`(+`_DEFAULT`),
`dm_1up_doll`(+`_DEFAULT`), `dm_explored`, `dm_challenges`, `dm_rando*`,
`dm_save_file*` globals) · **3 lists** (file names/prefixes/save names) ·
**2 grids** (`dg_xp_next`(+`_DEFAULT`)).

Key scalars: `file_num` (−1 none / 1-3), `quest_num`, `death_count`,
`game_completed_count`, `level_atk/mag/lif` (1–9), `hp`/`mp`,
`cont_pieces_hp/mp` (hex-pair piece strings), `spells`/`items`/`skills`/
`Cucco_skills` (bitfields), `crystals`, `xp`/`xpPending`/`xpNext`/`xpDrain`,
`lives` (`LIVES_MAX 99`), `key_count`, `kakusu_count`,
`reen`/`reen_new_run` (`REEN_NEW_FILE = "_WestA_0000"`, `f_init:178`),
`cont_run_dngn_num`/`cont_run_town_num`.

**The XP threshold table** (`f_init:143-173`, `dg_xp_next` 3×10 —
column 0 Attack, 1 Magic, 2 Life; row = current level − 1):

| lvl→next | Attack | Magic | Life |
|---|---|---|---|
| 1→2 | 100 | 70 | 30 |
| 2→3 | 200 | 100 | 50 |
| 3→4 | 500 | 300 | 150 |
| 4→5 | 1000 | 700 | 400 |
| 5→6 | 2000 | 1200 | 800 |
| 6→7 | 3000 | 2200 | 1500 |
| 7→8 | 5000 | 3500 | 2500 |
| 8→9 | 8000 | 6000 | 4000 |
| 9 cap | 9900 | 9500 | 9000 |
| ceiling | 9999 | 9999 | 9999 |

### 1.3 `p` — palette/presentation (`gml_Script_p_init.gml`; **not** the player)

Registries: 6 maps (`dm_pi` palette-index registry, `dm_pal_data`,
`dm_scene_palette`, `dm_depth_pi`, `FallScene_dm`, `dm`) · 10 lists
(`dl_BASE_COLORS`, `dl_PAL_POS`, `dl_COLOR*`, clock lists) · 6 grids
(`dg_PI_SEQ` strobe, `dg_pal_seq`, `dg_pal_rm_dark`, `dg_color_seq`,
`dg_depth_pi`, `dg_pi_permuts`) · **235 ALL_CAPS constants** — the `C_*`
color ladder (`C_WHT0 16777215`, `C_RED0 255`, `C_BLU0 16711680`,
`C_GRN0 65280`, `C_YLW0 65535`, `C_MGN0 16711935`, `C_CYN0 16776960`,
`C_BLK0 0`, each with 1–4 tint tiers) and palette-geometry constants
(`PAL_PER_SET`, `PAL_SETS_PER_SCENE 2` lit/dark, `SET_IDX_LIT 0/DRK 1`,
`global.COLORS_PER_PALETTE 8`, `global.PAL_CHAR_PER_COLOR 6`). PI_* palette
indices (`PI_BASE/GUI1-4/PC1-3/DISGUISE_PC/SPELL_PC1-3/CUCCO1-3/BGR1-5/
MOB_ORG-RED-BLU-PUR/DARKLONK/…`) register into `global.dm_pi`.
Pipeline detail: [PRESENTATION_UI.md](PRESENTATION_UI.md) §1.

### 1.4 Other globals

`global.pc` (Lonk instance), `g.go_mgr`, `global.OVERWORLD`;
`global.Pal_Shader` + `global.palette_image*`; delta/frame counters
(`global.delta_target/actual/multiplier`, `App/Room_frame_count*` —
`obj_start_Create:11-21`); `global.dm_save_file(_data/_settings)`;
`global.LAST_APP_SESSION_*`; rando/rain/retro-shader toggles.

---

## §2 Macros — what survived compilation

GM 1.4 macros are **inlined at compile time**; the decompiler cannot recover
them as symbols. What remains, and how to read it:

1. **Init-time pseudo-constants**: ALL_CAPS instance fields assigned once in
   `*_Create`/`*_init` scripts (91 on g, 22 on f, 235 on p, dozens on the
   PC). These behave as constants and are documented in §3. Bit-progression
   builders (`_a = 1; NAME = _a; _a = _a << 1; …` — `f_init:103-113`) are
   the hand-rolled enum idiom.
2. **Bare literals that were macros**: recurring magic numbers appear
   inlined at use sites (255 byte masks, 240/16 nibble masks, sprite ids,
   object indices in `is_ancestor(object_index, 23)`). Object/sprite indices
   resolve through `extracted/meta/objects.json` / `sprites_order.txt`
   (see [OBJECTS_SCRIPTS.md](OBJECTS_SCRIPTS.md)).
3. **Per-instance "constants" that vary by family**: `state_*` values are
   assigned per object in `init_vars_go_1a` and specialized by family —
   they are protocol values (see §3.2), not global macros.

---

## §3 Constants

### 3.1 Engine/view/exits (`gml_Script_g_Create.gml`)

`VIEW_W 480 · VIEW_H 270` (halves/cols/rows derived);
`EXIT_DIR_MID 0, RIGHT 16, LEFT 32, DOWN 64, UP 128`;
`EXIT_TYPE_STANDARD 0, DOOR 16, ELEVATOR 32, PIPE 64`;
`ENC_WEAK 1, ENC_STRG 2, ENC_FARY 4`;
`coming_from_FILE 1, CONT 2, DEAD 3, RM_A 4, RM_C 5`;
go_mgr pools `32 GOB1 / 32 GOC1 / 6 GOC2`
(`gml_Script_GameObjectMgr_Create.gml:11-25`).

### 3.2 GameObject state protocol (`gml_Script_init_vars_go_1a.gml`)

`state_NORMAL 1 · state_DROP 64 · state_DEATH1 232 · state_EXPLODE 233`;
`state 0` = dead-slot (go_mgr destroys it on the 4-frame cleanup —
ENGINE_SPINE §2.4). The PC adds its own set (§3.3). `state` doubles as a
liveness flag and a death-pipeline phase — reading order matters.

### 3.3 PC states & behaviors (`gml_Script_PC_init.gml:310-345`)

States: `state_NULL −1 · SPAWN 0 · NORMAL 1 · RESCUE 16 · DROWN 224 ·
DEAD 255`. Behaviors (17, dispatch detail in
[PLAYER_AI.md](PLAYER_AI.md)): WALK1/2/3, IDLE, DRAWBACK, STAB_STAND,
CROUCH, STAB_CROUCH, STAB_UP, STAB_DOWN, DAMAGE, HOLD_ITEM1–5, POSE1.

### 3.4 PC movement constants — re-derived in canon units
(`gml_Script_PC_init.gml:339-405`)

**Horizontal = 4.4 signed byte** (value/16 px per frame):

| constant | byte | px/frame |
|---|---|---|
| `HSPD_MAX1` | 24 | 1.5 |
| `HSPD_MAX1_DASH` | 40 (`MAX1+16`) | 2.5 |
| `HSPD_ENTRY` | 16 | 1.0 |
| `HSPD_JUMP_HIGH` | 19 | 1.1875 (run-jump qualification threshold) |
| `HSPD_FAIRY` | 24 | 1.5 |
| `Cucco_HSPD_MAX2` | 12 | 0.75 |

**Vertical = whole px/frame signed byte** (the PC uses `updateY2`:
whole-pixel vspd + fractional gravity accumulator — GM_ARCHITECTURE §2,
port `Motion44.step_y_whole`):

| constant | byte | px/frame |
|---|---|---|
| `VSPD_JUMP1` | 252 | −4 (jump) |
| `VSPD_JUMP2` | 251 | −5 (high jump) |
| `VSPD_DAMAGE` | 254 | −2 (hurt pop) |
| `VSPD_DAMAGE2` | 255 | −1 |
| `VSPD_BOUNCE1/2` | 254/253 | −2/−3 (pogo) |
| `TERMINAL_VELOCITY` | 5 | +5 clamp |

**Gravity = accumulator add rates** (x/256 px/f gained per frame;
`vspd_grav += G; vspd += (vspd_grav > 255); vspd_grav &= 255`):

| constant | add | effect |
|---|---|---|
| `GRAVITY_JUMP1` | 240 | rise decay, jump phase 1 (~0.94 px/f²) |
| `GRAVITY_JUMP1_RUN` | 128 | run-jump phase 1 (0.5) — floatier |
| `GRAVITY_JUMP2` | 128 | phase 2 (0.5) |
| `GRAVITY_JUMP2_RUN` | 0 | run-jump phase 2 — **no decay** (long arc) |
| `GRAVITY1` | 48 | falling, slow ramp (0.1875) |
| `GRAVITY2` | 72 | falling, default ramp (0.28125) |

The earlier "8.8 fixed point" gloss is **wrong** — horizontal is 4.4,
vertical is whole-px; both are signed bytes (canon #1).

### 3.5 PC combat/feel timers (`gml_Script_PC_init.gml`)

`attack_phase_DURATION1 6` (windup) · `_DURATION2 32` (active/recovery) ·
`StabFrenzy_charge_counter_DURATION 50` (= 3·6+32) ·
`dl_ATTACK_DAMAGE = [1,2,3,4,6,9,12,18,24,28]` (per attack level 1–9 + cap)
· `Pushback_DURATION 24` · `DamageFlash_DURATION 32` ·
`Stun_DURATION1 32 / Stun_DURATION2 26` · `LANDING_DURATION 8` ·
`HoldItem_DURATION 112` · `Rescue_SPEED_X/Y 8` ·
**`jump_tokens = 1 + ((f.items & 134217728) != 0)`** — the `_FEATHER` item
bit doubles jumps (`PC_init:397`).

### 3.6 Save/vitals constants (`gml_Script_f_init.gml:62-77`)

`CONT_MIN 3 · CONT_MAX 9 · CONT_PIECE_PER 3 · CONT_PIECE_MAX 27` (mirrored
for HP/MP) · `HP_MAX = MP_MAX = 9·32 = 288` · default piece strings =
`"111213212223313233"` (3 containers × 3 pieces, hex pairs `<cont><piece>`,
built `f_init:78-97`) · `LIVES_MAX 99` · XP table §1.2.

### 3.7 Item / spell / skill bitfields (`gml_Script_g_Create.gml:1311+`)

`f.items` bits (mechanically extracted from the `dm_ITEM` builder):

| item | bit | item | bit |
|---|---|---|---|
| _CANDLE | 1 | _NOTE | 65536 |
| _GLOVE | 2 | _MIRROR | 131072 |
| _RAFT | 4 | _TROPHY | 262144 |
| _BOOTS | 8 | _FLOWER | 524288 |
| _FLUTE | 16 | _CHILD | 1048576 |
| _CROSS | 32 | _BOTTLE | 2097152 |
| _HAMMER | 64 | _ALLKEY | 4194304 (magical key) |
| _BRACELET | 128 | _MAP1 | 8388608 |
| _RFAIRY | 256 | _MAP2 | 16777216 |
| _MASK | 512 | _SHIELD | 33554432 |
| _BOOK | 1024 | _MELODY | 67108864 |
| _MEAT | 2048 | _FEATHER | 134217728 (double jump) |
| _RING | 8192 | _SPELL | 4294967296 (2³²) |
| _PENDANT | 16384 | _SWORD | 32768 (master sword) |

(`_HEART/_MAGIC/_KEY/_JAR/_PBAG/_1UP/_TRIFORCE` carry bit 0 — they are
tracked by their own maps/strings, not the bitfield; see
[SAVE_INVENTORY.md](SAVE_INVENTORY.md).)

`f.spells` bits (`dm_Spell`, `g_Create`): `_PROTECT 1 · _JUMP 2 · _HEAL 4 ·
_FAIRY 8 · _FIRE 16 · _REFLECT 32 · _ENIGMA 64 · _THUNDER 128 · _SUMMON
256`, each mapped to its teaching town (`_Rauru, _Ruto, _Saria, _Mido,
_Nabooru, _Darunia, _New_Kasuto, _Old_Kasuto, _Bulblin`).

Cucco skill bits (`f_init:103-113`): `THRUST_D 1 · THRUST_U 2 · BREAK1 4 ·
PROJ1 8 · PROJ2 16`.

### 3.8 Depth constants

`dl_TILE_DEPTHS = [128,144,160,176,224,240,256,272,
−128,−144,−160,−176,−224,−240,−256,−272]` (8 BG + 8 FG slots,
`g_Create`); manager depths: g −283, Audio −281, f −279 (`f_init:4`);
GOB −26/−16, clouds +280, PC shadow 127 (`PC_init:309`). Full draw model:
[PRESENTATION_UI.md](PRESENTATION_UI.md) + GM_ARCHITECTURE §1.

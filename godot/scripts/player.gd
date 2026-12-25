class_name Player
extends GameObj
## ZALiA player character — faithful transliteration of the decompiled GML
## (PC_init / PC_update_1 / PC_update_horizontal / PC_update_vertical /
## PC_set_jump / updateX / updateY2 / GO_update_cs / solid_clip_correction).
##
## NES-style byte physics:
##  - hspd: signed byte, 4.4 fixed point (24 = 1.5 px/frame), hspd_sub carry.
##  - vspd: signed byte, WHOLE px/frame; vspd_grav is the fractional
##    accumulator (adds 1 px/frame when it overflows 255).
##  - cs bitmask: 1=right wall, 2=left wall, 4=ground, 8=ceiling.
##  - ogr: 0=grounded, 1=jumped, 2=walked off a ledge.
## Scope: NORMAL state (walk/jump/crouch/facing). No cucco/fairy/attack yet.

# --- constants from PC_init ---
const HSPD_MAX1 := 24
const HSPD_MAX1_DASH := 40       # PC_init.gml:328 HSPD_MAX1 + 16 (DevDash_state 2)
const HSPD_ENTRY := 16           # PC_init.gml:329 / PC_update_1.gml:488
const HSPD_JUMP_HIGH := 19
const VSPD_JUMP1 := 252          # -4 px/frame
const VSPD_JUMP2 := 251          # -5 px/frame (jump spell)
const TERMINAL_VELOCITY := 5
const LANDING_DURATION := 8
const GRAVITY_JUMP1 := 240
const GRAVITY_JUMP1_RUN := 128
const GRAVITY_JUMP2 := 128
const GRAVITY_JUMP2_RUN := 0
const GRAVITY1 := 48             # rising with jump held
const GRAVITY2 := 72

# hitbox: 16 x 32, sensor offsets from dg_CS_OFF index 0 (init_cs_points_data)
const WW := 16
const HH := 32
const CS_TOP := [Vector2i(4, 0), Vector2i(12, 0)]
const CS_BTM := [Vector2i(4, 32), Vector2i(12, 32)]
const CS_RGT := [Vector2i(15, 6), Vector2i(15, 26)]
const CS_LFT := [Vector2i(1, 6), Vector2i(1, 26)]

enum Behavior { IDLE, WALK1, WALK2, WALK3, CROUCH, DAMAGE, STAB_DOWN, STAB_UP,
	DRAWBACK, STAB_STAND, STAB_CROUCH, HOLD1, HOLD3, HOLD5 }

## GM PC `state` axis (world mode) — PC_init:310-316. The port pins this to
## NORMAL today; SPAWN/DROWN/RESCUE/DEAD are scaffold for later FSM slices
## (the higher rungs of the PC_update_1 dispatch ladder, see _select_state).
enum PC_state { NULL = -1, SPAWN = 0, NORMAL = 1, RESCUE = 16, DROWN = 224, DEAD = 255 }

const ATTACK_PHASE_DURATION1 := 6
const ATTACK_PHASE_DURATION2 := 32

# --- state (byte-physics core lives in GameObj) ---
var hspd_dir := 1      # -1/+1
var hspd_impel := 0
var hyper_hspd_friction := 0.0
var hspd_max := HSPD_MAX1
var vspd_prev := 0
var jump_tokens := 0
var attack_phase := 0
# StabFrenzy charge (PC_init:324-325): climbs 1/frame while Attack held (with
# the SWORD item); at DURATION with the attack idle it latches to 128+DUR1 --
# ">128" = frenzying. Each auto-restab drains 1 (PC_update_attack_1:32-35).
var stab_frenzy_counter := 0
var landing_timer := 0
# stun_timer inherited from GameObj (shared: PC damage-stun / enemy hit-stun)
var walk_frame := 0
var walk_anim_timer := 0
var x_scale := 1       # facing
var behavior: int = Behavior.IDLE
var state: int = PC_state.NORMAL  # GM world-mode axis (see PC_state / _select_state)
var is_dead := false              # GM PC is_dead: set on hp==0; main opens the DEATH screen
# --- FSM modes (the PC_update_1 dispatch ladder; created in _init) ---
var _cur_state: PlayerState = null
var _st_normal: PlayerState
var _st_stun: PlayerState
var _st_fairy: PlayerState
var _st_entry_walk: PlayerState
var _st_drown: PlayerState
var _st_rescue: PlayerState
var _st_hold_item: PlayerState
var _st_locked: PlayerState
var _st_pipe: PlayerState
## GM g.pc_lock, the bitfield (g_Create.gml:1841; cleared at g_Room_Start
## :222/:1015, g_Room_End:11). Each bit blocks one PC action -- 1 horizontal
## input (PC_update_horizontal:7), 2|4 jump (PC_set_jump:1), 4 the Y update
## (PC_update_vertical:131), 8 the cucco glide (:100), 16/32 stand/crouch
## attack (PC_update_attack_1:6), 64/128 down/up thrust (:67/:160), 256 spell
## cast (update_cast_spell:1), 512 the pause menu (update_menus:25), 1024/2048
## beam/fire projectile (spawn_pc_proj:27-34), 4096 the frenzy charge
## (PC_update_stab_frenzy_1:6) -- and the whole value PC_LOCK_ALL is the full
## freeze (PC_update_1:224 `g.pc_lock == 16777215` -> the LOCKED mode).
const PC_LOCK_ALL := 16777215
var pc_lock_bits := 0
## The boolean view every existing writer/reader uses: true <-> PC_LOCK_ALL
## (`g.pc_lock = 16777215`), false <-> 0 (`g.pc_lock = 0`). Reading it answers
## the PC_update_1:224 full-lock test, so a partial mask (MiniGameA
## `16777215 ^ pc_allow`, MiniGameA_update.gml:32) reads false here and
## gates per bit instead. Same storage, no second lock.
var pc_lock: bool:
	get:
		return pc_lock_bits == PC_LOCK_ALL
	set(v):
		pc_lock_bits = PC_LOCK_ALL if v else 0
## GM PC WalkTo_*: a scripted walk another object arms while it holds the full
## lock (PC_update_1.gml:224-238). WalkTo_x is a CENTRE x.
var walk_to_active := false
var walk_to_x := 0
var walk_to_hspd_max := 0
var drown_liquid_y := 0            # DrownLiquid_y: liquid surface Y when sinking
## Spell-cast flash (GM cast_spell: SpellFlash_PC_timer = SpellFlash_DURATION1
## 32, p_init:667): Link strobes dg_PI_SEQ row 4 indexed (timer-1)&3 — the
## damage-strobe palette family at EVERY-FRAME cadence (damage uses >>1).
## Background flash (Flash_Bgr) is only for spell bits &480, none castable here.
var spell_flash_timer := 0
# hold-item ceremony (PC_update_hold_item)
const HOLD_ITEM_DURATION := 112
var hold_item_timer := 0
var hold_item_tex: Texture2D = null
var hold_item_type := ""
# fairy-spell rescue flight (PC_update_1 RESCUE branch)
const RESCUE_DUR_MIN := 16
const RESCUE_DUR_MAX := 48
const RESCUE_DIST2 := 3
var rescue_x_start := 0
var rescue_y_start := 0
var rescue_x_end := 0
var rescue_y_end := 0
var rescue_x_time := 0
var rescue_y_time := 0
var drop_y := 0
var attack_timer := 0
var stab_type := 1
var iframes_timer := 0
var control1_timer := 0           # Pushback_DURATION: input-locked after a hit
var entry_walk := 0               # g.EnterRoom_control_timer: Link walks in by himself
var entry_side := 0               # exit_enter.side: 1 right, 2 left, 4 bottom, 8 top, 0 a door
static var last_x_scale := 1      # g.last_pc_xscale
static var last_dist := Vector2i.ZERO   # g.last_dist_from_view_x / _y, of his centre
## True while main steps him: main then owns update_game_timers, PC_update_hitboxes_1a
## after the view and PC_update_2, each at its own place in the frame. A bare tick()
## runs them itself.
var live := false
var x_prev := 0                   # xl / yt / x_scale as PC_update_1 began (:1-3)
var y_prev := 0
var x_scale_prev := 1
var _in_h := 0                    # Input.hHeld / Input.dHeld: read only while Link obeys
var _in_v := 0                    # Input.vHeld
var depth_z := RenderLayers.PC    # depth_def
var _in_down := false             # the pad (PC_update_1.gml:343-346 / :501-504)
## Down a pipe (PC_update_1.gml:209-222): the frames left until he is gone.
var pipe_sink_timer := 0
var pc_ocs := 0                   # GO_update_ocs as of the end of his last frame
var did_1c := false               # PC_update_1c ran to its end this frame: main does the rest of it
## PC control bits (PC_init.gml:419-424), set by the shallow water he stands in.
const CONTROL_MOVE1 := 1
const CONTROL_MOVE2 := 2
const CONTROL_DRAW1 := 16
const CONTROL_SOUND1 := 256
var control := 0
static var _water_steps := 0      # Audio.walk_water_played_count
## g.view_lock_boss (3 while an arena holds the view), written by main.
var view_lock_boss := 0
## The arena the boss lock holds him in (Boss.arena_xl / arena_x / arena_xr).
var arena_x := Vector3i(-1, -1, -1)
## colliding_elevator: the lift that holds him this frame.
var elevator: Node2D = null
var break_def: PackedInt32Array   # g.dg_RmTile_Break_def
# --- RescueDropOff_*: where the fairy sets him down (PC_update_1.gml:239-341)
var rescue_rc := -1               # row << 8 | column (x is Link's centre), -1 = none
var rescue_elev: Node2D = null
var rescue_inst: GameObj = null
var rescue_fairy := false         # RescueFairy_sprite != 0
var spawn_xl := 0                 # GM spawn_xl / spawn_yt
var spawn_yt := 0
# --- PC_update_2a latches: what the enemies' step sees of the sword
var _shown := true                # PC_udp ran (can_draw_self)
var _shadow_x := 0                # Shadow_xoff, 0 = Shadow_can_draw is off
var _fairy_node: Sprite2D = null
var liquid_z := 60                # z_index of the room's liquid layer
var _ab := 0                      # attack_bits
var _sw_on := false               # SwordHB_collidable
var _sw_y := 0                    # SwordHB_y_base
var _view_dx := 0                 # view_xl_dist
var _hb_sword := Rect2()
var _hb_sword2 := Rect2()
var _hb_shield := NO_BOX
var _hb_body := Rect2()
const NO_BOX := Rect2(-99999, -99999, 0, 0)
var spawn_cell := Vector2i.ZERO   # respawn point (cell coords of feet)

# --- stats: GM 32-per-container scale (f_init.gml:62-99) ---------------------
# get_stat_max = cont_cnt * 32; cont_cnt = cont_piece_cnt div CONT_PIECE_PER(=3).
# New quest-1 file = CONT_MIN(=3) containers = 9 pieces = 96 HP/MP; cap CONT_MAX
# (=9) = 288. Each _HEART/_MAGIC item is ONE PIECE (spr_..Container_Piece_HP),
# so 3 pickups earn +32. combat.json enemy_damage is the GM 32-scale table, so
# this is the durability the damage rows were authored against (row4 col0 = 96 =
# one full container of the 3 you start with — survivable, as in GM).
const CONT_PIECE_PER := 3        # f_init.gml:64
const CONT_MIN := 3              # f_init.gml:62 (start containers)
const CONT_MAX := 9              # f_init.gml:63 (cap)
const CONT_PIECE_MAX := CONT_MAX * CONT_PIECE_PER   # 27 pieces
const STAT_RESTORE_DUR1 := 48    # g_Create.gml:1845 (LIFE spell seed)
static var cont_pieces_hp := CONT_MIN * CONT_PIECE_PER   # 9 = 3 containers
static var cont_pieces_mp := CONT_MIN * CONT_PIECE_PER
static var HP_MAX := CONT_MIN * 32   # 96 (get_stat_max at CONT_MIN containers)
const TOUCH_DAMAGE := 16
static var lives := 3            # 1UP dolls
static var crystals := 0         # f.crystals: bit n-1 = palace n's crystal is placed
## bitCount(f.crystals); writing n places the first n.
static var palaces_done: int:
	get:
		var n := 0
		for i in 6:
			n += (crystals >> i) & 1
		return n
	set(v):
		crystals = (1 << v) - 1
const SWORD_POWER := 2      # DEPRECATED: enemies still read this; phase 3 -> sword_power()
static var atk_level := 1   # f.level_atk; sword damage = attack_damage[atk_level]
static var level_lif := 1   # f.level_lif; defense level (1-9), raised by the
							# LevelUpMenu (apply_level) and saved/loaded.
static var skills := 0      # bit1 downthrust, bit2 upthrust (learned from town masters; debug: press I)
# OTHER-page mod options (OptionsMenu_Other_update; both OFF by default and
# persisted via prefs). STAB FRENZY additionally requires the SWORD item
# (items & 32768); DOUBLE JUMP requires the FEATHER (items & 134217728).
static var mod_stab_frenzy := false      # g.mod_StabFrenzy (_Frenzy_Stab)
static var double_jump_opt := false      # g.DoubleJump_state (_DoubleJump_State)
## sword damage from the real attack table (dl_ATTACK_DAMAGE[atk_level])
static func sword_power() -> int:
	return CombatData.attack_damage(atk_level)
static var hp := HP_MAX
static var xp := 0

# --- leveling (GM f.level_mag / xp fields, f_init.gml:60,139-142) ------------
static var level_mag := 1        # f.level_mag (magic level 1..9; sword=atk_level, def=level_lif)
static var xp_pending := 0       # f.xpPending: kill awards land here, drain into xp
static var xp_next := 0          # f.xpNext: the NEXT target (MUST be inited -- see below)
static var xp_drain := 0         # f.xpDrain: drains out of xp (shops, the draining enemies)
const OPTION_CANCEL := 3         # LevelUpMenu_Create.gml:77

# dg_xp_next: ds_grid(3,10), [stat][level] -- values VERBATIM (f_init.gml:144-173).
# stat 0=ATK 1=MAG 2=LIF; row = current stat level (row 0 unused, min level 1).
const DG_XP_NEXT := [
	[100,  200,  500, 1000, 2000, 3000, 5000, 8000, 9900, 9999],  # ATK (f_init:144-153)
	[ 70,  100,  300,  700, 1200, 2200, 3500, 6000, 9500, 9999],  # MAG (f_init:154-163)
	[ 30,   50,  150,  400,  800, 1500, 2500, 4000, 9000, 9999],  # LIF (f_init:164-173)
]

# The LIVE table: GM's f.dg_xp_next is a mutable grid seeded from the
# defaults — the randomizer's `_Level_Cost` rows overwrite cells at load
# (file_load.gml:170-183, RandoData.apply_on_load). Non-rando play never
# touches it, so it stays == DG_XP_NEXT.
static var dg_xp_next: Array = []

static func reset_xp_table() -> void:
	dg_xp_next = Balance.level_costs(DG_XP_NEXT)

## get_xp_next(stat): threshold at the stat's CURRENT level (get_xp_next.gml).
static func xp_next_for(stat: int) -> int:
	if dg_xp_next.is_empty():
		reset_xp_table()
	match stat:
		0: return dg_xp_next[0][clampi(atk_level, 0, 9)]
		1: return dg_xp_next[1][clampi(level_mag, 0, 9)]
		2: return dg_xp_next[2][clampi(level_lif, 0, 9)]
	return 9999

## update_LevelUp_1b(a0,a1,a2): xpNext = min over the flagged stats' thresholds
## (VERBATIM incl. the >= tie order 2,1,0 -> ties resolve to ATK). Also the
## post-apply recompute.
static func recompute_xp_next(a0: int, a1: int, a2: int) -> void:
	if a0 == 0 and a1 == 0 and a2 == 0:
		a0 = 1; a1 = 1; a2 = 1
	xp_next = 9999
	if a2 != 0 and xp_next >= xp_next_for(2): xp_next = xp_next_for(2)
	if a1 != 0 and xp_next >= xp_next_for(1): xp_next = xp_next_for(1)
	if a0 != 0 and xp_next >= xp_next_for(0): xp_next = xp_next_for(0)

## BOOT / SAVE-LOAD init of xpNext (g_Room_Start.gml:392-415). Smallest threshold
## strictly greater than current xp (so a CANCEL-raised threshold survives reload
## and the menu does NOT insta-pop); fresh xp=0 -> min = 50. Call at run-start and
## after SaveGame sets xp/levels. f_init leaves xpNext=0, so this is mandatory.
static func recompute_xp_next_on_load() -> void:
	xp_next = 0
	if xp != 0:
		var nexts := [xp_next_for(0), xp_next_for(1), xp_next_for(2)]
		nexts.sort()
		for n in nexts:
			if xp < n:
				xp_next = n
				break
	if xp_next == 0:
		xp_next = mini(xp_next_for(0), mini(xp_next_for(1), xp_next_for(2)))

## update_xp.gml: drain xpPending->xp (10/frame if >10 else 1), else xpDrain->xp
## (10 if >=10 else 1 -- the >10 vs >=10 asymmetry is GM-exact). The auto-pop
## trigger lives in MenuDirector (checks xp>=xp_next). Runs every live frame.
static func update_xp() -> void:
	var c1 := xp_pending > 0
	var c2 := xp_drain > 0 and xp > 0
	if c1:
		var amt := 10 if xp_pending > 10 else 1
		xp_pending -= amt
		xp += amt
	elif c2:
		var amt := 10 if xp_drain >= 10 else 1
		xp_drain -= amt
		xp -= amt
	else:
		xp_drain = 0
	if c1 or c2:
		xp = clampi(xp, 0, 9999)
		GameAudio.keepalive("_XPTick")         # :32-35, again whenever it has run out

## A level past the ninth is a life; in Hard, which has none, full health and magic, as a doll gives.
static func _beyond_nine() -> void:
	if HardMode.on():
		restore_timer_hp = HP_MAX
		restore_timer_mp = MP_MAX
	else:
		lives = clampi(lives + 1, 1, 99)     # f.LIVES_MAX = 99 (f_init:137)


## update_LevelUp_1a.gml. Returns which meter to refill: 0 none / 1 MP / 2 HP.
## (The _LevelUp sfx + StatRestore ceremony are driven by level_up_menu.gd.)
static func apply_level(idx: int) -> int:
	if idx == OPTION_CANCEL:
		# recompute over stats whose threshold is still > the current xpNext (:3)
		recompute_xp_next(int(xp_next_for(0) > xp_next),
			int(xp_next_for(1) > xp_next), int(xp_next_for(2) > xp_next))
		return 0
	xp -= xp_next_for(idx)                 # subtract at the OLD level (:6, before ++)
	match idx:
		0:
			if atk_level < 9: atk_level += 1
			else: _beyond_nine()
		1:
			if level_mag < 9: level_mag += 1
			else: _beyond_nine()
		2:
			if level_lif < 9: level_lif += 1
			else: _beyond_nine()
	recompute_xp_next(1, 1, 1)             # :40
	if idx == 1:
		restore_timer_mp = (cont_pieces_mp / CONT_PIECE_PER) << 4      # :41-43
		return 1
	if idx == 2:
		restore_timer_hp = (cont_pieces_hp / CONT_PIECE_PER) << 4      # :45-47
		return 2
	return 0
## GM keys are PER-DUNGEON (get_key_count: f.dm_keys _KEY<d><i> flags;
## HUD shows the CURRENT dungeon's count only — UI plan addendum A2).
static var keys_by_dungeon := {}       # dungeon int -> held count
static var keys_acquired_by_dungeon := {}  # monotone pickups (GM `_KEY<d><i>
	# _Acquired` flags; the hold-Y keys view's left column). Persisted.
static var current_dungeon := 0        # g.dungeon_num (set by Main per scene)
static var items := 0   # f.items quest-item bitmask (bits from items.json)

const MAGIC_KEY_BIT := 4194304   # f.items bit 22 "MAGICAL_KEY" (HUD_Step:34)


static func key_count(dungeon: int = -1) -> int:
	if dungeon < 0:
		dungeon = current_dungeon
	return int(keys_by_dungeon.get(dungeon, 0))


static func add_key(dungeon: int = -1) -> void:
	if dungeon < 0:
		dungeon = current_dungeon
	keys_by_dungeon[dungeon] = int(keys_by_dungeon.get(dungeon, 0)) + 1
	keys_acquired_by_dungeon[dungeon] = \
		int(keys_acquired_by_dungeon.get(dungeon, 0)) + 1


## Spend one key of the current dungeon; the Magic Key opens without
## consuming (LockedDoor_update:60). Returns true when the door may open.
static func use_key() -> bool:
	if items & MAGIC_KEY_BIT:
		return true
	if key_count() > 0:
		keys_by_dungeon[current_dungeon] = key_count() - 1
		return true
	return false
static var MP_MAX := CONT_MIN * 32   # 96
static var mp := MP_MAX

# --- StatRestore central loop (update_stat_restore.gml) ----------------------
# GM runs this every gameplay frame (g_Step_A2, before update_xp; under the
# NONE/DIALOGUE gui-states). Two timers seed a gradual +2/frame refill; the
# PENDANT (items & 16384) trickles MP passively. counter0/counter1 both tick
# (c+1)&255 per frame and are phase-locked, so GameObj.gcounter1 serves both the
# HP/MP parity (&1) and the PENDANT 128-cadence (&127).
static var restore_timer_hp := 0
static var restore_timer_mp := 0

## get_stat_max: HP_MAX/MP_MAX = (pieces div 3) * 32. Call after any piece
## change or on load; clamps live hp/mp down if the cap dropped (migration).
static func recompute_stat_max() -> void:
	HP_MAX = (cont_pieces_hp / CONT_PIECE_PER) * 32
	MP_MAX = (cont_pieces_mp / CONT_PIECE_PER) * 32
	hp = mini(hp, HP_MAX)
	mp = mini(mp, MP_MAX)


## get_spell_cost.gml: the upgraded cucco spell costs 32, 16 to change back.
static func spell_cost(bit: int) -> int:
	if bit == 8 and cucco2_acquired and cucco2_option:
		return 16 if cucco2_active else 32
	return StatTables.spell_cost_for(bit, level_mag)


## update_stat_restore.gml (whole file). PENDANT passive MP regen + the two
## gradual timer refills + the _CursorSpellMenu keepalive chime. Called from the
## main gameplay tick (runs during dialogue, frozen by the pause menu) and by the
## level-up menu once a stat is picked.
static func update_stat_restore() -> void:
	# :2 and :17-20 with mod_STAT_RESTORE_1 = 1 (init_mod_control_props.gml:56): counter0,
	# which runs on through room changes and the level-up menu
	var c := GameObj.gcounter0
	# PENDANT (items & 16384): trickle +2 MP while idle, every 128 frames
	if (items & 16384) and restore_timer_mp == 0 and mp < MP_MAX and (c & 127) == 0:
		if (c & 255) == 0 or (mp & 4) != 0:
			mp = mini(MP_MAX, mp + 2)
	if restore_timer_hp == 0 and restore_timer_mp == 0:
		return
	# keepalive chime while restoring (GM: if !audio_is_playing(track) play)
	GameAudio.keepalive("_CursorSpellMenu")
	if (c & 1) != 0 and restore_timer_hp > 0:      # HP on odd frames
		hp = mini(HP_MAX, hp + 2)
		restore_timer_hp = 0 if hp == HP_MAX else restore_timer_hp - 1
	if (c & 1) == 0 and restore_timer_mp > 0:      # MP on even frames
		mp = mini(MP_MAX, mp + 2)
		restore_timer_mp = 0 if mp == MP_MAX else restore_timer_mp - 1


const SELF_HEAL_FRAMES := 30   # 1 hp every 30 frames = 2 a second (user, 2026-12-25)
static var _self_heal_clock := 0


## SELF-HEALING on the DEV TOOLS page (the port's own, not in GM): silent, once per frame in which the game runs.
static func self_heal() -> void:
	if not DevFlags.heals() or hp <= 0 or hp >= HP_MAX:
		_self_heal_clock = 0
		return
	_self_heal_clock += 1
	if _self_heal_clock >= SELF_HEAL_FRAMES:
		_self_heal_clock = 0
		hp += 1


static var spells_active := 0  # bit1 SHIELD, bit2 JUMP, bit8 FAIRY, bit16 FIRE, bit32 REFLECT
static var spells_learned := 0  # no spells at start (debug start); wizards teach them

# GM g.dl_spell_history (cast_spell.gml:12: ds_list_add(dl_spell_history,_SPELL_CAST)):
# every spell cast in this room. g_Room_Start.gml:720-722 starts it again with one
# 0 in every other "A" room (main._swap). NPC_C spell-sequence tablets read its
# tail (spell_sequence_is_complete.gml). See record_spell_cast().
static var spell_history: Array[int] = []


## Record one successful spell cast (GM cast_spell.gml:12). Call from the cast
## choke point (main.gd:_cast_spell, after the MP spend / effect apply, where GM
## calls cast_spell()). `bit` = the spell bit that was cast (1 PROTECT / 2 JUMP /
## 4 HEAL / 8 FAIRY / 16 FIRE / 32 REFLECT / 64 ENIGMA / 128 THUNDER).
static func record_spell_cast(bit: int) -> void:
	spell_history.append(bit)
static var debug_invincible := false  # debug menu INV: enemies can't damage (lava/water still kill)
## Debug FLY (--fly / test hook): gravity off, U/D floats the PC vertically.
## Protects unattended soak/bridge runs from unintended falls (spawn-in-air
## rooms scroll the scene before a test can reposition). No collision while
## floating — a debug hack, not gameplay.
static var debug_fly := false
const HSPD_FAIRY := 24         # PC_init: HSPD_FAIRY = HSPD_MAX1
var is_fairy := false
## The town DISGUISE costume (pc.Disguise_enabled — DISGUISE_COSTUME_PLAN):
## recomputed every room entry by main.populate (g_Room_Start.gml:239-255
## default 0; Halloween arms it in the 7 quest-1 towns). NOT saved. While
## on: attacking is blocked (PC_update_attack_1.gml:14-17), the draw swaps
## to the Body02 costume row + head overlay, and poses clamp to
## IDLE/WALK1-3/CROUCH (PC_udp.gml:10-14). The cucco moveset interplay
## stays parked with the cucco spell (scope ruling in the plan).
var disguise_enabled := false
var disguise_head_idx := 0        # irandom(Disguise_Head_COUNT-1=1), re-rolled
                                  # per room entry (PC_Room_Start.gml:88)
static var _fairy_tex_a: Texture2D
static var _fairy_tex_b: Texture2D

# ===== CUCCO player mode (CUCCO_TOWNB_PLAN X3/X4) ==========================
# GM ships mod_PC_CUCCO_1 = 1 (init_mod_control_props.gml:117-118, last write
# wins): spell bit 8 (FAIRY) transforms Link into a CUCCO. pc_is_fairy()
# (bit 8 && !cucco, pc_is_fairy.gml:1) is unreachable in the shipped game —
# the port keeps the fairy mode for structure parity only (dead, like GM).
const MOD_PC_CUCCO_1 := true
var is_cucco := false               # pc_is_cucco(): recomputed per frame
static var cucco_skills := 0        # f.Cucco_skills: 1 THRUST_D / 2 THRUST_U /
                                    # 4 BREAK1 / 8 PROJ1 beam / 16 PROJ2 fire
                                    # (f_init.gml:103-114; save "_Skill_Cucco")
static var cucco2_acquired := false # CuccoSpell2_Acquired (saved)
static var cucco2_active := false   # CuccoSpell2_Active (VOLATILE, never saved:
                                    # load = human; g_Room_Start:712-737 re-ORs
                                    # bit 8 per room only while this is on)
static var cucco2_option := true    # CuccoSpell2_Option (pref
                                    # "_Cucco_Spell02_Preference", default 1)
const CUCCO_HSPD_MAX1 := 24         # PC_init.gml:342 (= human walk cap)
const CUCCO_HSPD_MAX1_DASH := 38    # :343 (only while DevDash_state == 2)
const CUCCO_HSPD_MAX2 := 12         # :344 (crouch)
const CUCCO_HSPD_MAX2_DASH := 19    # :345
# dg_CS_OFF rows 2/3 (init_cs_points_data.gml:58-89): half-height chicken box
const CUCCO_CS_TOP := [Vector2i(5, 0), Vector2i(11, 0)]
const CUCCO_CS_BTM := [Vector2i(5, 16), Vector2i(11, 16)]
const CUCCO_CS_RGT := [Vector2i(13, 4), Vector2i(13, 12)]
const CUCCO_CS_LFT := [Vector2i(3, 4), Vector2i(3, 12)]
const CUCCO2_CS_TOP := [Vector2i(5, 7), Vector2i(11, 7)]   # crouch-dash box
const CUCCO2_CS_BTM := [Vector2i(5, 16), Vector2i(11, 16)]
const CUCCO2_CS_RGT := [Vector2i(13, 12), Vector2i(13, 12)]
const CUCCO2_CS_LFT := [Vector2i(3, 12), Vector2i(3, 12)]
var cucco_crouching_state := 0      # 0 / 1 crouched / 2 moving-crouched|low-ceiling
var cucco_is_slowfalling := false
var cucco_slowfall_prev := false
var cucco_counter1 := 0             # glide legs cycle (PC_udp_cucco:104-112)
var cucco_counter2 := 0             # wing flap driver (:199-220)
var cucco_counter3 := 0             # idle preen roll (:225-241)
var cucco_counter4 := 0             # eye blink roll (:127-135)
var cucco_disguise_idx := 0         # dg_Cucco_DISGUISE_SPRITES column,
                                    # re-rolled per room entry (PC_Room_Start:90)

const STUN_DURATION1 := 32
const STUN_DURATION2 := 26        # PC_init.gml:410: the cucco's (CUCCO_KNOCKBACK_REDUCTION)
const VSPD_DAMAGE := 254  # -2
## PC_take_damage.gml:60 iframes_timer = 4. It counts in units of g.timer_b
## (update_game_timers.gml:1-13), one every 21 frames: 64-84 frames in all.
const IFRAMES_HIT := 4
## dl_XP_DRAIN (init_data_xp.gml:39-42): what a touch takes from the experience.
const XP_DRAIN := [0, 5, 10, 20]


func _init() -> void:
	cs_top = CS_TOP
	cs_btm = CS_BTM
	cs_rgt = CS_RGT
	cs_lft = CS_LFT
	oneway_uses_vsub = false  # PC compares whole-pixel vspd for one-ways
	_st_normal = PStateNormal.new(self)
	_st_stun = PStateStun.new(self)
	_st_fairy = PStateFairy.new(self)
	_st_entry_walk = PStateEntryWalk.new(self)
	_st_drown = PStateDrown.new(self)
	_st_rescue = PStateRescue.new(self)
	_st_hold_item = PStateHoldItem.new(self)
	_st_locked = PStateLocked.new(self)
	_st_pipe = PStatePipe.new(self)

## dl_WalkAnim_DURATION (g_Create.gml:1835-1839), by speed.
const WALK_ANIM_DURATION := [8, 7, 5, 4]


func update_cs() -> void:
	update_cs_base(hspd_dir)
	var right := hspd_dir > 0
	var pts := cs_rgt if right else cs_lft
	var side := 1 if right else 2
	# GO_update_cs.gml:4-22: two more side points at the middle of Link's body
	if not (cs & 3) and not is_cucco and (inst_collide_solid_type(xl + pts[0].x, yt + pts[0].y + 8) \
			| inst_collide_solid_type(xl + pts[1].x, yt + pts[0].y + 16)) & 1:
		cs |= side
	# :25-66: an arena holds him inside the view
	if view_lock_boss != 0 and entry_walk == 0:
		var edge := 0
		if xl + cs_rgt[0].x >= GmView.xr():
			edge |= 1
		if xl + cs_lft[0].x < GmView.xl:
			edge |= 2
		edge &= view_lock_boss & 3
		if edge == side:
			cs |= edge
	# :67-92: half out of the room on a lift, his side points stay at the room's edge
	if elevator != null and is_instance_valid(elevator) and (yt < 0 or yt + hh() > GmView.rm_h):
		for o in pts:
			if inst_collide_solid_type(xl + o.x, clampi(yt + o.y, 0, GmView.rm_h - 1)) & 1:
				cs |= side
	# :93-129: the whole of the big Moai is a wall to him, not only its body box
	var g: GameObj = GameObj.ganon1
	if GameObj._inst_live(g) and not g.get("pc_is_inside"):
		if _in_moai(g, pts[0]) or _in_moai(g, pts[1]):
			cs |= side
		if _in_moai(g, cs_top[0]) or _in_moai(g, cs_top[1]):
			cs |= 8
		if yt + cs_btm[0].y <= g.yt + 2 and (_in_moai(g, cs_btm[0]) or _in_moai(g, cs_btm[1])):
			cs |= 4


func _in_moai(g: GameObj, o: Vector2i) -> bool:
	var d := gm_dims(g)
	return point_in_rect(xl + o.x, yt + o.y, g.xl, g.yt, d.x, d.y)


## GO_update_cs looking the way the platform goes; his own direction stays
func _ride_scan(dir: int) -> void:
	var d := hspd_dir
	hspd_dir = dir
	update_cs()
	hspd_dir = d


## Link's height: the cucco's box is 16x16 (PC_update_1a.gml:14-19).
func hh() -> int:
	return 16 if is_cucco else HH


## GM y: the centre of his box.
func cy() -> int:
	return yt + (hh() >> 1)


# ============================ movement =====================================
## updateX (PC alias for the shared 4.4 step)
func update_x() -> void:
	step_x_44()


## walk_pc_to_x.gml: one frame of the scripted walk to centre `target_x`. Faces
## the target, steps hspd by 1 (signed) toward hspd_cap * dir, moves, and snaps
## to the target on reaching or crossing it. Returns true only when called with
## the PC already there (nothing is touched then).
func walk_pc_to_x(target_x: int, hspd_cap: int) -> bool:
	var w_ := WW >> 1
	var dir := signi(target_x - (xl + w_))
	if dir == 0:
		return true
	x_scale = dir
	if hspd != ((hspd_cap * dir) & 255):
		var cur := abs8b(hspd) * byte_dir(hspd)
		hspd = (cur + signi(hspd_cap * dir - cur)) & 255
	hspd_dir = byte_dir(hspd)
	update_x()
	if dir != signi(target_x - (xl + w_)):
		xl = target_x - w_
	_update_walk()
	position = Vector2(xl, yt)
	return false


## PC_update_1's per-frame dispatch. Pick the active MODE via the ladder, then run that
## mode's chain. `locked` = the frame runs under a dialogue, which holds g.pc_lock.
func tick(locked := false) -> void:
	did_1c = false
	if not live:
		update_game_timers(GameObj.step_timer_b())
	x_prev = xl
	y_prev = yt
	x_scale_prev = x_scale
	# pc_is_cucco / pc_is_fairy (pc_is_cucco.gml:1 / pc_is_fairy.gml:1): the
	# same bit 8; with the shipped mod the cucco always wins the bit.
	update_form()
	if human_clip_timer > 0:
		human_clip_timer -= 1
		if human_clip_timer == 0 and not is_cucco:
			var mn := get_tree().get_first_node_in_group("main") if is_inside_tree() else null
			if mn != null and mn.has_method("cast_spell"):
				mn.cast_spell(8)
				update_form()
	hspd_impel = 0
	if rescue_fairy:
		GameAudio.keepalive("_FairyFly", self)     # :19-22 aud_play_fairy1
	var st := _select_state(locked)
	if st != _st_drown and st != _st_rescue and st != _st_pipe:
		if not (pc_lock or locked):
			walk_to_active = false             # PC_update_1.gml:235-238
			_update_rescue_drop_off()
	if st != _cur_state:
		_cur_state = st
		st.enter()
	_tick_spell_flash()                    # GM: the A2 head, whatever the mode
	st.tick()
	if not GameInput.attack_held and stab_frenzy_counter < 128:
		stab_frenzy_counter = 0            # PC_update_1e.gml:7-10
	last_x_scale = x_scale
	if st != _st_rescue:
		# PC_update_1e.gml:1-4; he drowns a pixel deeper right after it (PC_update_1.gml:147-149)
		last_dist = Vector2i(xl + 8 - GmView.xl,
			(y_prev if st == _st_drown else yt) + (hh() >> 1) - GmView.yt)
	update_hitboxes()
	if not live:
		update_2()
	_refresh_palette()                     # PC_udp.gml:44-60: shield/ring/dark/flash/stun


## update_game_timers.gml: g_Step runs it ahead of everything Link does, under a dialogue
## too. `slow` = g.timer_b wrapped on this frame.
func update_game_timers(slow: bool) -> void:
	if slow and iframes_timer > 0:
		iframes_timer -= 1
	if stun_timer > 0:
		stun_timer -= 1
	if attack_timer > 0:
		attack_timer -= 1
	if entry_walk > 0:
		entry_walk -= 1
	if control1_timer > 0:
		control1_timer -= 1
	if walk_anim_timer > 0:
		walk_anim_timer -= 1


## PC_update_2 (g_Step_A2.gml:55-58, the last thing of the frame). The sword-against-wall
## half (_2b) is TileWorld.tick_break, right behind it.
func update_2() -> void:
	if landing_timer > 0:
		landing_timer -= 1
		if hold_item_timer == 0:
			behavior = Behavior.CROUCH
	_update_2a()


## PC_update_2a: PC_udp, skipped every other frame in the last two units after a hit --
## that is his blinking -- then the sword's pose for the next frame.
func _update_2a() -> void:
	position = Vector2(xl, yt)         # update_draw_xy, after the objects that carry him
	_shown = not (iframes_timer >= 1 and iframes_timer <= 2 and (GameObj.gcounter1 & 1))
	if _shown:
		if is_cucco and visible:       # PC_update_2a.gml:1-4: not while he is inside a house
			_ck_pic = _udp_cucco()
		_udp_rescue_fairy()
	_shadow_x = 0
	if _shown and is_inside_tree() and not get_tree().get_nodes_in_group("boss").is_empty():
		_shadow_x = boss_shadow_xoff(get_tree().get_nodes_in_group("enemies"), xl + 8)
	_view_dx = xl + 8 - GmView.xl
	pc_ocs = GmView.ocs(xl + 8, cy(), WW, hh())
	_ab = _pose_bits()
	# PC_update_SwordHB_xy.gml:31-76
	var x_off := 0
	_sw_y = yt
	if _ab & 3:
		x_off = 4 + 20 * x_scale
		_sw_y += 16 if _ab & 2 else 0
	elif _ab & 4:
		x_off = 8
		_sw_y += 33
	elif _ab & 8:
		x_off = 12 if x_scale > 0 else 0
		_sw_y -= 4
	if is_cucco and (_ab & 6):
		_sw_y -= 16
	_sw_on = _ab != 0 and xl + x_off >= GmView.xl and xl + x_off < GmView.xr()
	# PC_udp.gml:70-81: he sinks behind the liquid's own tiles
	if live:
		if state == PC_state.DROWN:
			z_index = mini(RenderLayers.PC, liquid_z - 1)
		else:
			z_index = -1 if pipe_sink_timer > 0 else depth_z
	_show_rescue_fairy()
	queue_redraw()


## PC_udp.gml:110-121: a boss that explodes, once the flash is on, throws Link's black shadow
## 8 px to the side away from it on every second frame. 0 = no shadow.
static func boss_shadow_xoff(objs: Array, pc_x: int) -> int:
	for b in objs:
		if not is_instance_valid(b) or b.is_queued_for_deletion() or not b.get("is_boss"):
			continue
		var t: int = b._boss_explo if b is GameObj else b.director.exploding    # GM `timer`
		if t <= 0 or t >= GameObj.BOSS_FLASH_CUE:
			continue
		if not (GameObj.gcounter1 & 1):
			return 0
		var x: int = b.xl + 16                                                  # Thunderbird
		if b is GameObj:
			x = b.xl + int(b._anchor().x)
		elif b.has_method("gm_xy"):
			x = b.gm_xy().x
		return 8 if x < pc_x else -8                                            # dir_to_pc_.gml
	return 0


## PC_draw.gml:3-6 / PC_udp.gml:98-116: the fairy that carries him, behind him and half a
## body over his head.
func _show_rescue_fairy() -> void:
	if not rescue_fairy and _fairy_node == null:
		return
	if _fairy_node == null:
		_fairy_node = Sprite2D.new()
		_fairy_node.centered = false
		_fairy_node.show_behind_parent = true
		_fairy_node.material = Palette.mob_material("RED", GameObj.dungeon_scene)
		add_child(_fairy_node)
	_fairy_node.visible = rescue_fairy and _shown
	_fairy_node.texture = load("res://assets/items/spr_Fairy%s_0.png"
		% ("B" if GameObj.gcounter1 & 4 else "A"))
	_fairy_node.position = Vector2(4, fairy_yoff(4) - 7)


## PC_udp.gml:86-97 RescueFairy_sprite.
func _udp_rescue_fairy() -> void:
	if state == PC_state.RESCUE:
		rescue_fairy = true
	elif not (items & 256) or (state == PC_state.DROWN and hp <= 0) \
			or (state != PC_state.DROWN and iframes_timer == 0):
		rescue_fairy = false


## The PC_update_1 dispatch ladder: drown -> rescue -> full lock -> hold-item -> fairy ->
## stun -> entry walk -> normal. PC_spawn is main's room entry.
func _select_state(locked := false) -> PlayerState:
	if state == PC_state.DROWN:
		return _st_drown
	if state == PC_state.RESCUE:
		return _st_rescue
	if pipe_sink_timer > 0:
		return _st_pipe
	if pc_lock or locked:
		return _st_locked
	if hold_item_timer > 0 and not is_fairy:
		return _st_hold_item
	if is_fairy:
		return _st_fairy
	if stun_timer > 0:
		return _st_stun
	if entry_walk > 0:
		return _st_entry_walk
	return _st_normal


## Spell/item-get flash strobe (GM SpellFlash_PC_timer, update_Pallete_1a:29-39):
## 4-palette cycle at EVERY-FRAME cadence for 32f. Player.tick runs it once per
## frame ahead of every mode: update_Pallete_1a.gml:86-101 counts it before
## PC_update_1 (g_Step_A2.gml:10-18) and tests neither g.pc_lock nor the PC
## state (Ganon1's SUMMON2 waits for it under the full lock). The damage strobe
## of PStateStun, set after it, wins (PC_udp.gml:44).
func _tick_spell_flash() -> void:
	_flash_idx = (spell_flash_timer - 1) & 3 if spell_flash_timer > 0 else -1
	spell_flash_timer = maxi(0, spell_flash_timer - 1)
	_refresh_palette()


func _refresh_palette() -> void:
	if _pal_mat != null and (_pal_variant() != _pal_key or _pal_rando != RandoData.pc_palette
			or _pal_skin != PCSkins.current):
		_apply_palette()


## pc_is_cucco / pc_is_fairy, then PC_update_1a: on every step, and at once when a
## spell is cast (cast_spell.gml:43-46; Link may be locked in a dialogue then). A new height
## keeps GM y, his centre (PC_update_1a.gml:14-18, :98-102 set_xy(id, x, y)).
func update_form() -> void:
	var was := hh()
	is_cucco = MOD_PC_CUCCO_1 and (spells_active & 8) != 0
	is_fairy = (not is_cucco) and (spells_active & 8) != 0
	var up := (was - hh()) >> 1
	yt += up
	y_prev += up
	_update_1a()
	queue_redraw()


## PC_Room_Start.gml leaves these alone: they run on through a room change.
func carry_out() -> Dictionary:
	return {"iframes_timer": iframes_timer, "stun_timer": stun_timer,
		"attack_timer": attack_timer, "control1_timer": control1_timer,
		"walk_anim_timer": walk_anim_timer, "stab_frenzy_counter": stab_frenzy_counter,
		"cucco_counter1": cucco_counter1, "cucco_counter2": cucco_counter2,
		"cucco_counter3": cucco_counter3, "cucco_counter4": cucco_counter4}


func carry_in(d: Dictionary) -> void:
	for k in d:
		set(k, d[k])


## cast_spell.gml:20-68, the upgraded spell taking the cucco form off. With 4 rows or less
## between ceiling and floor it comes back 24 frames later (PC_update_1.gml:9-16).
var human_clip_timer := 0

func turn_human() -> void:
	var clm := (xl + 8) >> 3
	var under := (yt + hh()) >> 3
	var c := find_rc_solid(3, clm, under, 0, 1)
	if c.y >= 0:
		under = c.y
	c = find_rc_solid(1, clm, under - 1, 0, -1)
	if under - maxi(c.y, 0) <= 4:
		human_clip_timer = 24
	yt -= 8
	if human_clip_timer == 0:
		update_cs()
		var b1 := Vector2i(xl, yt) + (cs_btm[0] as Vector2i)
		var b2 := Vector2i(xl, yt) + (cs_btm[1] as Vector2i)
		if sensors._probe(self, cs_rgt) != 0:
			if collide_solid_grid(b2.x, b2.y) != 0 and collide_solid_grid(b2.x, b2.y - 8) != 0:
				xl -= (b2.x & 7) + 1
				update_cs()
		elif sensors._probe(self, cs_lft) != 0:
			if collide_solid_grid(b1.x, b1.y) != 0 and collide_solid_grid(b1.x, b1.y - 8) != 0:
				xl += 8 - (b1.x & 7)
				update_cs()
	position = Vector2(xl, yt)


## PC_update_1a: the speed cap and the sensor row (dg_CS_OFF 0, or 2 for the cucco).
func _update_1a() -> void:
	cucco_slowfall_prev = is_cucco and cucco_is_slowfalling
	cucco_is_slowfalling = false
	var dash2: bool = DevFlags.dash == 2          # DevDash_state == 2
	if not is_cucco:
		cs_top = CS_TOP
		cs_btm = CS_BTM
		cs_rgt = CS_RGT
		cs_lft = CS_LFT
		hspd_max = HSPD_MAX1_DASH if dash2 else HSPD_MAX1
		return
	hspd_max = CUCCO_HSPD_MAX1_DASH if dash2 else CUCCO_HSPD_MAX1
	cs_top = CUCCO_CS_TOP
	cs_btm = CUCCO_CS_BTM
	cs_rgt = CUCCO_CS_RGT
	cs_lft = CUCCO_CS_LFT


## PC_update_1.gml:356-398: the cucco ducks with Down or under a low ceiling. Returns
## whether it does; nothing here runs during the walk into a room.
func _cucco_crouch() -> bool:
	var dash2: bool = DevFlags.dash == 2
	var dis_ok := (not disguise_enabled) or Halloween.enabled
	var c1 := _in_down and ogr == 0 and (cs & 4) != 0 and dis_ok
	var c2 := (cs & 4) != 0 and (cs & 8) != 0 and dis_ok
	cucco_crouching_state = 0
	if not (c1 or c2):
		return false
	hspd_max = CUCCO_HSPD_MAX2_DASH if dash2 else CUCCO_HSPD_MAX2
	cs_top = CUCCO2_CS_TOP                    # cs_off_idx = Cucco_CS_OFF_IDX2
	cs_btm = CUCCO2_CS_BTM
	cs_rgt = CUCCO2_CS_RGT
	cs_lft = CUCCO2_CS_LFT
	cucco_crouching_state = 1 + (1 if ((c1 and hspd != 0) or c2) else 0)
	return true


## PC_update_1.gml:501-512 (cucco :343-354): read the pad, face the way it points.
func _read_pad() -> void:
	_in_h = GameInput.held & 3
	_in_v = GameInput.held & 12
	_in_down = (GameInput.held & GameInput.D) != 0
	if _in_h == GameInput.R:
		x_scale = 1
	elif _in_h == GameInput.L:
		x_scale = -1


## The shared frenzy gate `_C1 = mod_StabFrenzy && counter > 128 && Attack_held`
## (PC_update_attack_1:1 / PC_update_1:517 / PC_update_horizontal:1).
func _frenzy() -> bool:
	return Player.mod_stab_frenzy and stab_frenzy_counter > 128 \
		and GameInput.attack_held


## PC_update_stab_frenzy_1 (whole file): release resets; with the SWORD item
## the counter climbs to DURATION = ATK_DUR1*3 + ATK_DUR2, then latches to
## 128 + ATK_DUR1 when the attack is idle (phase 0/4). Runs on the NORMAL
## spine only (GM calls it from PC_update_1 at :355/:534, the live path).
func _update_stab_frenzy_1() -> void:
	if not GameInput.attack_held:
		stab_frenzy_counter = 0
		return
	if (Player.items & 32768) != 0 and not (pc_lock_bits & 4096):   # :6
		var dur := ATTACK_PHASE_DURATION1 * 3 + ATTACK_PHASE_DURATION2
		if stab_frenzy_counter < dur:
			stab_frenzy_counter += 1
			return
		if stab_frenzy_counter == dur and (attack_phase == 0 or attack_phase == 4):
			stab_frenzy_counter = 128 + ATTACK_PHASE_DURATION1


## PC_update_attack_1.
func _update_attack_1() -> void:
	var fz := _frenzy()
	if not GameInput.attack_pressed and not fz:
		return
	if (not _in_down and (pc_lock_bits & 16)) or (_in_down and (pc_lock_bits & 32)):
		return
	if ogr == 0 and control1_timer == 0 and not fz:
		hspd = 0                                # :10-13 the swing roots him
	if disguise_enabled:
		return                                  # :14-17 the costume forbids attacking
	var phase0 := attack_phase == 0
	var phase4 := attack_phase == 4
	if not phase0 and not phase4:
		return
	# a held button strikes again from the second frame of phase 4 on
	if not GameInput.attack_pressed \
			and not (phase0 or attack_timer < ATTACK_PHASE_DURATION2 - 1):
		return
	var low := _in_down or cucco_crouching_state == 2
	# the standing stab sounds at phase 2 instead (PC_update_attack_2)
	if phase4 or low:
		GameAudio.play("_Stab", self)
	attack_phase = 1 + (1 if phase4 else 0)
	attack_timer = ATTACK_PHASE_DURATION1
	stab_type = 0 if low else 1
	if fz:
		stab_frenzy_counter -= 1


## PC_update_attack_2: phase sequencing + stab poses
func _update_attack_2() -> void:
	if attack_phase == 0:
		return
	if attack_timer > 0:
		if stab_type == 1:
			match attack_phase:
				1, 4:
					behavior = Behavior.DRAWBACK
				2:
					behavior = Behavior.STAB_STAND
				3:
					behavior = Behavior.IDLE
		else:
			match attack_phase:
				1:
					behavior = Behavior.STAB_CROUCH
				2:
					behavior = Behavior.CROUCH
	elif (stab_type == 1 and attack_phase == 4) or (stab_type == 0 and attack_phase == 2):
		attack_phase = 0
		if ogr == 0:
			hspd = 0
	else:
		attack_phase += 1
		attack_timer = ATTACK_PHASE_DURATION2 if attack_phase == 4 else ATTACK_PHASE_DURATION1
		if stab_type == 1 and attack_phase == 2:
			GameAudio.play("_Stab", self)


## PC_update_1 fairy branch: free 4-dir flight at HSPD_FAIRY, slow drift down
## when idle, no attacking. Reverts when spells clear (scene change).
func _tick_fairy() -> void:
	attack_phase = 0
	# GM PC_update_1:822-865: the fairy HOVERS in place when idle and moves ONLY
	# while a direction is held -- there is no auto-sink and no floor clip-correction.
	# (The old port sank at vspd=8 every frame -> "pushed down unless up", and a
	# solid_clip_correction(1) on floor-overlap walked the fairy up walls to the roof.)
	hspd = 0
	vspd = 0
	var hv := GameInput.held & 15                # dir bits: L1 R2 D4 U8 (GM Input.heldHV)
	if hv != 0:
		var dx := bit_dir(GameInput.held & 3)
		var dy := bit_dir((GameInput.held >> 2) & 3)
		hspd = (HSPD_FAIRY * dx) & 255
		vspd = (HSPD_FAIRY * dy) & 255           # VSPD_FAIRY == HSPD_FAIRY (PC_init:616)
		if dx > 0:
			x_scale = 1
		elif dx < 0:
			x_scale = -1
		update_cs()
		# GM: if !(cs & Input.held) -> updateX + updateY. The cs sensor bits align
		# with the dir bits (left1 right2 bottom4 top8), so a held direction that is
		# blocked stops ALL movement that frame -- no push-through, no correction.
		if not (cs & hv):
			step_x_44()
			step_y_44()
	_update_1c()
	position = Vector2(xl, yt)
	queue_redraw()


## PC_update_1b: one step of updateX. In shallow water he only moves on every other frame
## and his steps splash.
func _update_1b() -> void:
	if (control & CONTROL_SOUND1) and hspd != 0 and (GameObj.gcounter1 & 7) == 1:
		_water_steps += 1
		GameAudio.play("_WalkWater02" if _water_steps & 1 else "_WalkWater01", self)
	var timing := 1 if control & CONTROL_MOVE1 else (3 if control & CONTROL_MOVE2 else 0)
	if not (GameObj.gcounter1 & timing):
		update_x()


## PC_update_horizontal.
func _update_horizontal() -> void:
	# frenzy (:1-4): half the speed cap, and the swing no longer roots him
	var fz := _frenzy()
	var cap := hspd_max >> (1 if fz else 0)
	var h := byte_to_int(hspd)
	if ogr != 0 or attack_phase == 0 or control1_timer > 0 or fz:
		# :7: the ducking cucco still runs up to its cap
		var cucco_dash := is_cucco and abs8b(hspd) <= hspd_max and _in_down
		if not (pc_lock_bits & 1) and _in_h != 0 and (not _in_down or cucco_dash) \
				and (not fz or attack_phase == 2):
			var held_dir := bit_dir(_in_h)
			var turning := held_dir != hspd_dir
			var max_l := mini(h, -cap)
			var max_r := maxi(h, cap)
			var amount := 1
			if absi(h) > cap and (ogr == 0 or turning):
				if ogr == 0:
					hyper_hspd_friction += amount / 2.0
				if turning:
					hyper_hspd_friction += amount
				amount = int(hyper_hspd_friction) * -hspd_dir
				hyper_hspd_friction -= int(hyper_hspd_friction)
			else:
				amount += 1 if turning else 0
				amount *= held_dir
			hspd = clampi(h + amount, max_l, max_r) & 255
			hspd_impel = held_dir
		elif ogr == 0 and hspd != 0:
			hspd = (hspd - hspd_dir) & 255
		if not (cs & 3):
			_update_1b()
		_update_walk()
		if _in_down and ogr == 0 and cs & 4:
			behavior = Behavior.CROUCH
	if absi(h) <= cap:
		hyper_hspd_friction = 0.0


## PC_update_walk (walk anim + idle/walk behavior)
func _update_walk() -> void:
	var val := 1
	if ogr == 0:
		val = hspd
		if cs & 3 and stun_timer == 0 and entry_walk == 0:
			val = 5 if (GameInput.held & 3) else 0
		if val != 0 and walk_anim_timer == 0:
			walk_anim_timer = WALK_ANIM_DURATION[(abs8b(val) >> 3) & 3]
			var h := abs8b(hspd)
			if h > HSPD_MAX1:
				walk_anim_timer -= int(walk_anim_timer * float(h - HSPD_MAX1) / HSPD_MAX1)
				walk_anim_timer = maxi(1, walk_anim_timer)
			walk_frame = walk_frame + 1 if walk_frame < 2 else 0
	if ogr == 0 and val == 0:
		behavior = Behavior.IDLE
	else:
		behavior = Behavior.WALK1 + walk_frame


## PC_update_vertical.gml:23-31 / PC_set_jump.gml:44-55: the part of a moving solid's speed
## that Link loses as he lands on it and gains as he jumps off it.
func _ride_hspd(gain: int) -> void:
	if btm_inst == null or btm_inst.solid_type == 0 or btm_inst.hspd == 0:
		return
	var b := btm_inst.hspd
	var v := maxi(abs8b(b) - 4, mini(b, 4)) * byte_dir(b) * gain
	hspd = clampi(byte_to_int((hspd + v) & 255), -hspd_max, hspd_max) & 255
	hspd_dir = byte_dir(hspd)


## PC_update_vertical.
func _update_vertical() -> void:
	# Debug FLY: no gravity/landing; U/D floats 2px/f. Grounded-state (ogr 0,
	# vspd 0) keeps attacks/walk anim sane. Early-out skips the whole GM
	# vertical pipe — intentional (test hook, not gameplay).
	if Player.debug_fly:
		ogr = 0
		vspd = 0
		if GameInput.held & GameInput.U:
			yt -= 2
		elif GameInput.held & GameInput.D:
			yt += 2
		position.y = yt
		return
	if elevator != null and is_instance_valid(elevator):
		(elevator as Elevator).ride(self)          # :1-9
		return
	var cs4 := cs & 4
	var vspd_copy := vspd
	var ogr_copy := ogr
	# :12 while he holds an item up or walks into a room he only falls
	var obeys := hold_item_timer == 0 and entry_walk == 0
	var tokens := 1 + (1 if Player.double_jump_opt and (Player.items & 134217728) != 0 else 0)
	if cs4:
		var is_landing := 0
		if ogr != 0 and vspd < 128:
			is_landing = 1
			landing_timer = LANDING_DURATION * (1 if vspd >= TERMINAL_VELOCITY else 0)
			ogr = 0
			vspd = 0
			attack_phase = 0
			_ride_hspd(-1)
		if vspd_copy < 128:
			jump_tokens = tokens
			solid_clip_correction(is_landing)
			if obeys:
				_set_jump(is_landing)
	elif ogr == 0:
		# he walked off a ledge: only the FEATHER still lets him jump
		ogr = 2
		jump_tokens = tokens - 1
	elif obeys:
		_set_jump(0)

	var airborne := (ogr_copy != 0 and vspd_copy & 128) or ogr == 1 or cs4 == 0
	var downthrust := _in_down and (skills & 1) != 0 and not (pc_lock_bits & 64) \
		and not disguise_enabled and (not is_cucco or (cucco_skills & 1) != 0)
	if airborne:
		var grav_add := GRAVITY2
		if GameInput.jump_held and vspd & 128 and obeys:
			grav_add = GRAVITY1
		if vspd & 128 and cs & 8:
			# ceiling bonk: kill ascent
			if vspd != 255:
				vspd = 255
				vspd_grav = 0
			vspd_grav += grav_add
			vspd += 1 if vspd_grav > 255 else 0
			vspd_grav &= 255
			vspd &= 255
		else:
			var term := 3 if is_cucco else TERMINAL_VELOCITY
			if is_cucco and vspd < 128:         # falling chicken (:94-116)
				grav_add = GRAVITY1
				if GameInput.jump_held and stun_timer == 0 and not downthrust \
						and ((not disguise_enabled) or Halloween.enabled) \
						and obeys and not (pc_lock_bits & 8):
					# the glide (:100-110): bleed 1 fall-unit/frame toward hover
					cucco_is_slowfalling = true
					if vspd > 1 and vspd_prev > 1 and vspd_prev < 128:
						vspd = vspd_prev - 1
					else:
						vspd = 1 if vspd_prev == 0 else 0   # GM `!vspd_prev`
				else:
					cucco_counter2 = 17          # wing flap seed (:114)
			# glide release-cancel (:117-129)
			if is_cucco and stun_timer == 0 and GameInput.jump_released \
					and cucco_slowfall_prev:
				if vspd_prev != 0:
					vspd = 0
					vspd_grav = 256 - grav_add
				else:
					vspd = 1
					vspd_grav = 0
			vspd_prev = vspd
			if not (pc_lock_bits & 4):           # PC_update_vertical:131
				update_y2(grav_add, term)
		y_change = 0
	if ogr == 0:
		drop_y = yt
	if obeys and airborne:
		if ogr != 2:
			if vspd & 128:  # rising
				if (GameInput.held & GameInput.U) and (skills & 2) \
						and not (pc_lock_bits & 128) and not disguise_enabled \
						and (not is_cucco or (cucco_skills & 2) != 0):
					behavior = Behavior.STAB_UP
				else:
					behavior = Behavior.CROUCH
			else:
				behavior = Behavior.WALK3    # falling pose
		if downthrust:
			behavior = Behavior.STAB_DOWN


## PC_set_jump.
func _set_jump(carry: int) -> void:
	if not GameInput.jump_pressed or jump_tokens == 0 \
			or (pc_lock_bits & 4) or (pc_lock_bits & 2):   # PC_set_jump.gml:1
		return
	var jcase := 0
	if spells_active & 2:  # JUMP spell -> high arc
		jcase = 2
	if not (cs & 4) and ogr == 1:
		jcase = 0          # :11-14 the second jump in the air is a plain one
	if abs8b(hspd) + carry >= HSPD_JUMP_HIGH:   # :16-22 mod_PCJumpDirBalancing (ships 1)
		jcase += 1
	match jcase:
		0:
			vspd = VSPD_JUMP1
			vspd_grav = GRAVITY_JUMP1
		1:
			vspd = VSPD_JUMP1
			vspd_grav = GRAVITY_JUMP1_RUN
		2:
			vspd = VSPD_JUMP2
			vspd_grav = GRAVITY_JUMP2
		3:
			vspd = VSPD_JUMP2
			vspd_grav = GRAVITY_JUMP2_RUN
	_ride_hspd(1)
	attack_phase = 0
	landing_timer = 0
	cucco_counter2 = 17
	# PC_set_jump:60-70: a GROUND jump latches the frenzy charge to 128 while
	# Attack stays held (resumes on landing), else clears it
	if ogr == 0:
		stab_frenzy_counter = 128 if GameInput.attack_held else 0
	jump_tokens -= 1
	ogr = 1


## PC_update_1d: recompute dirs, hazards/cs, stop on side collision.
func _update_1d() -> void:
	if hspd & 128:
		hspd_dir = -1
	elif hspd != 0:
		hspd_dir = 1
	_update_1c()
	if cs & 3:
		hspd = 0
	position = Vector2(xl, yt)


func _liquid_at(px: int, py: int) -> int:
	var cx := px >> 3
	var row := py >> 3
	if liquid.is_empty() or cx < 0 or row < 0 or cx >= solid_w or row >= solid_h:
		return 0
	return liquid[row * solid_w + cx] & 255


## PC_update_1c: sensors, deep liquid, spikes, shallow water. The crumbling floor
## (TileWorld.tick_crumble) and the exits (main) follow right behind the step.
func _update_1c() -> void:
	update_cs()
	control = 0
	# cp1 = (xl+7, yt+hh) — the feet-level body point (setCSOffsets)
	var feet := yt + hh()
	if _liquid_at(xl + 7, feet) == 172 and not (cs & 4):
		_start_drown(feet >> 3)
		return
	if iframes_timer == 0 and _on_spike():
		take_damage_no_inst()
		return
	if _liquid_at(xl + 7, feet - 4) == 173:
		control = CONTROL_MOVE1 | CONTROL_DRAW1 | CONTROL_SOUND1
	did_1c = true


## PC_update_1c.gml:6-31: the fall into a deep liquid costs everything, or 64 with the
## FAIRY item (f.items & 256), and is paid on the way in.
func _start_drown(row: int) -> void:
	GameAudio.play("_PC_Damage", self)
	var dmg := 64 if items & 256 else HP_MAX
	if debug_invincible:
		dmg = 0
	hp = clampi(hp - dmg, 0, HP_MAX)
	if (items & 256) and hp > 0:
		rescue_fairy = true
	drown_liquid_y = row << 3
	stun_timer = 16
	state = PC_state.DROWN


## PC_update_1c.gml:33-69: spike tiles (208 / 209) under any point of the 8 px mesh
## between his sensors.
func _on_spike() -> bool:
	if spike.is_empty() or debug_invincible:
		return false
	var x1: int = xl + cs_top[0].x
	var x2: int = xl + cs_top[1].x
	var y1: int = yt + cs_top[0].y
	var y2: int = yt + cs_btm[0].y
	for i in ((x2 - x1) >> 3) + 2:
		for j in ((y2 - y1) >> 3) + 2:
			var cx := mini(x2 - 1, x1 + (i << 3)) >> 3
			var row := mini(y2, y1 + (j << 3)) >> 3
			if cx < 0 or row < 0 or cx >= solid_w or row >= solid_h:
				continue
			var v := spike[row * solid_w + cx] & 255
			if v == 208 or v == 209:
				return true
	return false


## PC_update_1.gml:239-341 RescueDropOff_*: the last safe floor he stood on, kept while he
## owns the FAIRY item.
func _update_rescue_drop_off() -> void:
	if not (items & 256):
		rescue_rc = -1
		rescue_elev = null
		rescue_inst = null
		return
	var clm_lo := ((GmView.cam_xl_min() + 8) >> 3) + 1
	var clm_hi := ((GmView.cam_xr_max() - 8) >> 3) - 1
	var row_lo := (GmView.cam_yt_min() + hh()) >> 3
	var row_hi := GmView.cam_yb_max() >> 3
	var feet := yt + hh()
	if elevator != null and is_instance_valid(elevator):
		var ex := int(elevator.get("cx")) >> 3
		if rescue_elev != elevator or rescue_rc < 0 or (rescue_rc & 255) != ex:
			rescue_rc = (gm_clamp(feet >> 3, row_lo + 2, row_hi - 2) << 8) \
				| gm_clamp(ex, clm_lo, clm_hi)
		rescue_elev = elevator
	else:
		rescue_elev = null
		if ogr == 0:
			_rescue_floor(clm_lo, clm_hi, row_lo, row_hi)
	if view_lock_boss != 0:
		var clm := rescue_rc & 255
		var row := (rescue_rc >> 8) & 255
		if rescue_rc < 0:
			clm = (arena_x.y if arena_x.y >= 0 else GmView.rm_w >> 1) >> 3
			row = GmView.yc() >> 3
		if arena_x.y >= 0:
			clm = gm_clamp(clm, ((arena_x.x + 8) >> 3) + 1, ((arena_x.z - 8) >> 3) - 1)
		rescue_rc = (gm_clamp(row, row_lo, row_hi - 1) << 8) | gm_clamp(clm, clm_lo, clm_hi)


## :257-303 a solid tile that can't break or vanish, else the moving solid under him.
func _rescue_floor(clm_lo: int, clm_hi: int, row_lo: int, row_hi: int) -> void:
	var row: int = (yt + cs_btm[0].y) >> 3
	var clm1: int = (xl + cs_btm[0].x) >> 3
	var clm2: int = (xl + cs_btm[1].x) >> 3
	var hit1 := collide_solid_grid(xl + cs_btm[0].x, yt + cs_btm[0].y) != 0
	var hit2 := collide_solid_grid(xl + cs_btm[1].x, yt + cs_btm[1].y) != 0
	if hit1 or hit2:
		if not _floor_breaks(clm1, row) and not _floor_breaks(clm2, row):
			var clm := (xl + 8) >> 3 if hit1 and hit2 else (clm1 if hit1 else clm2)
			rescue_rc = (gm_clamp((yt + hh()) >> 3, row_lo, row_hi - 1) << 8) \
				| gm_clamp(clm, clm_lo, clm_hi)
		rescue_inst = null
	elif btm_inst != null and btm_inst.solid_type != 0:
		rescue_inst = btm_inst
		var w8: int = GameObj.gm_dims(btm_inst).x
		var c0: int = btm_inst.xl >> 3
		rescue_rc = (row << 8) \
			| (gm_clamp((xl + 8) >> 3, c0 + 1, ((btm_inst.xl + w8) >> 3) - 1) - c0)


## dg_RmTile_Break_def 160 / 163 / 168 / 171, or one of the blocks that come and go
## (dg_RmTile_TempSolid, Challenge_IntermittentPlatformSequence).
func _floor_breaks(clm: int, row: int) -> bool:
	if clm < 0 or row < 0 or clm >= solid_w or row >= solid_h:
		return false
	var i := row * solid_w + clm
	if break_def.size() == solid.size() and (break_def[i] & 255) in [160, 163, 168, 171]:
		return true
	return temp_solid.has(i)


## The SHIELD-halving path for callers that pass a raw damage figure (not an enemy
## attack_level).
func _apply_damage(dmg: int) -> void:
	if spells_active & 1:  # SHIELD spell halves damage (PC_take_damage)
		dmg = maxi(1, dmg >> 1)
	_apply_damage_raw(dmg)


## Apply already-mitigated damage (take_damage_from does its own SHIELD/RING
## reduction from the enemy_damage table, so it must NOT be halved again here).
func _apply_damage_raw(dmg: int) -> void:
	hp = maxi(0, hp - dmg)
	if hp == 0:
		_start_death()


## f.death_count (f_init.gml:58) — bumped once per death.
static var death_count := 0

## DeathScreen_Step.gml:6-7 — the life+count mutation at the end of the death
## strobe. Driven by the DEATH screen chain (or the detached fallback below).
static func on_death() -> void:
	death_count += 1
	lives = 0 if HardMode.on() else lives - 1

## Enter the GM death flow (PC_take_damage:68 is_dead=1). In-game main sees is_dead
## once the damage-stun expires and opens the DeathScreen chain; the jingle + music
## stop happen there. Detached/probe contexts (no MenuDirector) fall back to the
## old immediate respawn so nothing hangs.
func _start_death() -> void:
	is_dead = true
	if MenuDirector._inst == null:
		GameAudio.play("_PC_Death", self)
		on_death()
		hp = HP_MAX
		is_dead = false
		_die_respawn()


## PC_take_damage(-4, 16): the spikes (PC_update_1c.gml:62). No attacker, so the SHIELD
## spell doesn't halve it.
func take_damage_no_inst() -> void:
	if iframes_timer > 0 or debug_invincible:
		return
	_apply_damage_raw(TOUCH_DAMAGE)
	_hurt(true)
	GameAudio.play("_PC_Damage", self)


## PC_take_damage.gml:56-90: the timers, the shove (away from `from_x`; without an attacker
## 10 against the way he faces) and the hop. A hop starts from the ground: the next vertical
## step finds the floor gone and takes his jumps away.
func _hurt(no_inst: bool, from_x := 0) -> void:
	attack_phase = 0
	iframes_timer = IFRAMES_HIT
	stun_timer = STUN_DURATION2 if is_cucco else STUN_DURATION1
	if not no_inst:
		pushback(from_x, 12 if is_cucco else 13)
	elif (x_scale > 0 and not (cs & 2)) or (x_scale < 0 and not (cs & 1)):
		hspd = (10 * -x_scale) & 255
	if hold_item_timer == 0 and not DialogueBox.is_open and not is_fairy:
		cs &= ~4
		vspd = VSPD_DAMAGE


## GM death re-enters the scene fresh (NextLife -> f.reen -> g_Room_Start):
## every room system re-inits (gates, boss, camera). Route through the
## SceneDirector's full rebuild (BOSS_CHAIN_PLAN §6.3); standalone probes and
## detached players keep the old teleport fallback.
func _die_respawn() -> void:
	if is_inside_tree():
		var mn: Node = get_tree().current_scene
		if mn != null and mn.has_method("death_refresh"):
			mn.death_refresh()
			return
	place_at(spawn_cell.x, spawn_cell.y)
	stun_timer = 0
	iframes_timer = IFRAMES_HIT
	pc_lock = false


## Start the overhead item-get ceremony (Item_update.gml:22-37). Called by ItemPickup when a
## hold-class item is collected; Link stands for HOLD_ITEM_DURATION frames with the item
## over his head. `wide` = the item is more than 8 px wide: both arms up.
func begin_hold_item(tex: Texture2D, type := "") -> void:
	hold_item_timer = HOLD_ITEM_DURATION
	hold_item_tex = tex
	hold_item_type = type
	vspd = 0


## PC_update_1.gml:41-133: the fairy's flight from where he sank to the drop-off spot.
func _begin_rescue() -> void:
	rescue_x_start = xl
	rescue_y_start = yt
	rescue_x_end = xl
	rescue_y_end = yt
	var h2 := hh()
	if rescue_inst != null and is_instance_valid(rescue_inst):
		_rescue_to_inst()
	elif rescue_rc >= 0:
		xl = ((rescue_rc & 255) << 3) - 8
		yt = ((((rescue_rc >> 8) & 255) << 3) - (h2 >> 1)) / 8 * 8 - (h2 >> 1)
		if rescue_elev != null and is_instance_valid(rescue_elev):
			rescue_elev.call("set_center_y", yt + (h2 >> 1))
			xl = int(rescue_elev.get("cx")) - 8
		else:
			# :72-90 off a ledge's edge, then out of a wall
			if collide_solid_grid(xl + 1, yt + h2) == 0:
				xl += 8
			if collide_solid_grid(xl + 15, yt + h2) == 0:
				xl -= 8
			if collide_solid_grid(xl + 1, yt + cs_lft[1].y) != 0:
				xl += 8
			if collide_solid_grid(xl + 15, yt + cs_rgt[1].y) != 0:
				xl -= 8
		rescue_rc = (((yt + h2) >> 3) << 8) | ((xl + 8) >> 3)
		rescue_x_end = xl
		rescue_y_end = yt
	else:
		# :104-131 no floor yet: the way he came in
		var sx := spawn_xl
		var sy := spawn_yt
		if GmView.view_lock & 3:
			sx = gm_clamp(sx, GmView.xl, GmView.xr() - WW)
		if GmView.view_lock & 12:
			sy = gm_clamp(sy, GmView.yt, GmView.yb() - h2 - 8)
		rescue_x_end = (sx >> 3) << 3
		rescue_y_end = (sy >> 3) << 3
	xl = rescue_x_start
	yt = rescue_y_start
	hspd = 0
	vspd = 0
	rescue_x_time = 0
	rescue_y_time = 0
	iframes_timer = 2
	state = PC_state.RESCUE


## :44-49 / :157-161: a moving solid carries the drop-off spot along.
func _rescue_to_inst() -> void:
	var x0: int = rescue_inst.xl
	var x := gm_clamp(x0 + ((rescue_rc & 255) << 3), x0 + 8, x0 + GameObj.gm_dims(rescue_inst).x - 8)
	rescue_x_end = x - 8
	rescue_y_end = rescue_inst.yt - hh()


## Quadratic ease-in-out (GM ease_in_out): position along [start, start+distance]
## at `time`/`duration`. Used by the RESCUE flight.
static func _ease_in_out(start: float, distance: float, time: float, duration: float) -> float:
	var t := time / (duration / 2.0)
	if t < 1.0:
		return (distance / 2.0) * t * t + start
	t -= 1.0
	return (-distance / 2.0) * (t * (t - 2.0) - 1.0) + start


var dead_flag := false  # future: death sequence


## attack_bits from behavior (PC_update_SwordHB_xy): 1 stand, 2 crouch, 4 down, 8 up.
func _pose_bits() -> int:
	match behavior:
		Behavior.STAB_STAND: return 1
		Behavior.STAB_CROUCH: return 2
		Behavior.STAB_DOWN: return 4
		Behavior.STAB_UP: return 8
	return 0


## GM pc.attack_bits: set at the end of a frame (PC_update_2a), so the enemies react to the
## stab the player saw last.
func attack_bits() -> int:
	return _ab if live else _pose_bits()


## SwordHB as PC_update_hitboxes_1a left it. Without a running room it is worked out on the
## spot from the current pose.
func sword_box() -> Rect2:
	return _hb_sword if live else _calc_sword_box(_pose_bits(), xl + 8,
		yt + _sword_y_base(_pose_bits()), x_scale, xl)


func _sword_y_base(bits: int) -> int:
	var y: int = {1: 0, 2: 16, 4: 33, 8: -4}.get(bits, 0)
	return y - (16 if is_cucco and (bits & 6) else 0)


## SwordHB_w (PC_update_1a.gml:24-73 / :121-139): 15, with the SWORD item 3 more (2 while
## Shadow Lonk lives: mod_PCSword2 ships 3); the cucco 7, its thrusts 15 (up 11).
func _sword_w(bits: int) -> int:
	var more := 0
	if items & 32768:
		more = 3
		if is_inside_tree():
			for b in get_tree().get_nodes_in_group("boss"):
				if b is BossShadowLonk:
					more = 2
	if not is_cucco:
		return 15 + more
	if (cucco_skills & 1) and (bits & 4):
		return 15
	if (cucco_skills & 2) and (bits & 8):
		return 15 - 4                            # mod_CuccoUpDownThrustHB ships 1
	return 7 + (more if cucco2_active else 0)


## PC_update_sword_hb.gml:1-46. The box hangs on GM x, his centre; `prev_xl` is where he
## stood when the frame began.
func _calc_sword_box(bits: int, cx: int, y_base: int, face: int, prev_xl: int) -> Rect2:
	if bits == 0:
		return Rect2()
	var w := _sword_w(bits)
	var w_ := w >> 1
	var xoff := 0
	if bits & 3:
		xoff = (8 + w_) * face - w_
	elif bits & 4:
		xoff = -1 - w_
	else:
		xoff = (3 if face > 0 else -9) - w_
	# qual_SwordHB_xoff_bug: 2 px further to the right near a page's left edge, a quirk of
	# the NES game that the SWORD item ends
	if face > 0 and ((prev_xl + 8) & 255) < 24 and not (items & 32768):
		xoff += 2
	var thrust := behavior == Behavior.STAB_DOWN or behavior == Behavior.STAB_UP
	return Rect2(cx + xoff, y_base + (0 if thrust else 7), w, 4)


## Graphic-point box (SwordHB2, PC_update_sword_hb.gml:47-76): only the standing and the low
## stab have it; it picks up items. It hangs on GM y, his centre.
func sword_box2() -> Rect2:
	return _hb_sword2 if live else _calc_sword_box2(_pose_bits(), xl + 8, cy(), x_scale)


func _calc_sword_box2(bits: int, cx: int, cy_prev: int, face: int) -> Rect2:
	if not (bits & 3):
		return Rect2()
	var w := 7 if is_cucco else 15
	var w_ := w >> 1
	var y := cy_prev - 5                         # SwordHB2_YOFF
	if bits & 2:
		y += 10 - 3
	return Rect2(cx + (8 + w_) * face - w_, y, w, 4 + 3)


## Back-compat alias (existing enemies call sword_hitbox()).
func sword_hitbox() -> Rect2:
	return sword_box()


## Input.dHeld, or the pad itself without a running room.
func _down_held() -> bool:
	return _in_down if live else (GameInput.held & GameInput.D) != 0


## Input.dHeld / Input.hHeld for the enemies that watch what Link does: the pad as Link last took
## it in his own step. While he is thrown back or locked it keeps that value; only a room start
## clears it (PC_Room_Start.gml:133, PC_spawn.gml:71-72).
func down_held() -> bool:
	return _down_held()


func h_held() -> int:
	return _in_h if live else GameInput.held & 3


## PC combat box (PC_update_body_offsets): BodyHB row 26 standing, 27 while Down is held, 28
## as a fairy, 29 / 30 as the standing / ducking cucco. This is what enemies test against
## for a touch, not the 16x32 sprite.
func body_box() -> Rect2:
	return _hb_body if live else _calc_body_box()


func _calc_body_box() -> Rect2:
	var idx := 27 if _down_held() else 26
	if is_cucco:
		idx = 30 if cucco_crouching_state != 0 else 29
	elif is_fairy:
		idx = 28
	var r: Array = CombatData.body_hb(idx)
	return Rect2(xl + int(r[0]), yt + int(r[1]), int(r[2]), int(r[3]))


## PC_update_hitboxes_1a, again after the view has moved (g_Step_A2.gml:29-32). Body and
## shield follow the step he just took; the sword keeps the pose, the height and the place
## in the view that the last frame ended with.
func update_hitboxes() -> void:
	_hb_body = _calc_body_box()
	_hb_shield = _calc_shield_box()
	_hb_sword = _calc_sword_box(_ab, GmView.xl + _view_dx,
		_sw_y, x_scale_prev, x_prev) if _sw_on else Rect2()
	_hb_sword2 = _calc_sword_box2(_ab, GmView.xl + _view_dx,
		y_prev + (hh() >> 1), x_scale_prev) if _sw_on else Rect2()


## PC ShieldHB (PC_init.gml:426-448 with `_adj1 = -1`): 5x12, at x 13 facing right and -2
## facing left, 2 down standing and 17 with Down held (PC_update_shield_hb.gml). Blocks
## enemy blades (GOB_sword_collision_2a) and shield-reactive projectiles. The cucco has none
## except in front of its beak while it stabs: 12 wide, 12 or 7 high.
func shield_box() -> Rect2:
	return _hb_shield if live else _calc_shield_box()


func _calc_shield_box() -> Rect2:
	if is_cucco:
		if not (attack_bits() & 3):
			return NO_BOX
		var low := cucco_crouching_state != 0
		return Rect2(xl + 8 + 10 * x_scale - 6, yt + (7 if low else 2), 12, 7 if low else 12)
	return Rect2(xl + (13 if x_scale > 0 else -2), yt + (17 if _down_held() else 2), 5, 12)


const VSPD_BOUNCE := 254   # PC_set_bounce vspd_bounce (-2px pogo)

## The sword's solid test point (PC_update_2b SCS_x/y). World px, or (-1,-1) when it can't
## touch anything.
func sword_scan_point() -> Vector2i:
	if live and (not _sw_on or entry_walk > 0):
		return Vector2i(-1, -1)
	var cx := xl + 8
	var back := (15 - _sword_w(attack_bits())) * -x_scale if is_cucco else 0
	match _pose_bits():
		1: return Vector2i(cx + 20 * x_scale + back, yt + 3)     # stand
		2: return Vector2i(cx + 20 * x_scale + back, yt + (11 if is_cucco else 19))
		4: return Vector2i(cx + 4, yt + (20 if is_cucco else 36))
		8: return Vector2i(cx - 2 + 4 * hspd_dir, yt - 4)
	return Vector2i(-1, -1)


## spawn_pc_proj_2a.gml:1-4: the one frame of a stab that lets go of a beam or a flame.
func pc_proj_ready() -> bool:
	return attack_phase - 1 == stab_type and attack_timer == ATTACK_PHASE_DURATION1 - 1

## Debug NO-KNOCKBACK (--noshieldknockback / test hook): pushback() is the
## single funnel for every external shove — shield/parry blocks
## (GOB_sword_collision reactions), bumpers, door shoves, and the damage
## path — so gating here keeps Link EXACTLY where a test placed him for
## screenshot stability (shield blocks still shove an invincible Link).
static var debug_no_knockback := false

## pushback_pc: shove away from `from_x` by `amount`, unless it would push Link
## into a wall (GM: skip if from_x<x & cs&1, or from_x>=x & cs&2).
func pushback(from_x: int, amount: int) -> void:
	if Player.debug_no_knockback or amount == 0:
		return
	var cx := xl + (WW >> 1)
	if from_x < cx and (cs & 1):
		return
	if from_x >= cx and (cs & 2):
		return
	# pushback_pc.gml:15 `hspd = abs8b(amt) * sign_(x - from_x)`; sign_.gml
	# returns -1 for 0, so equal x pushes LEFT. hspd_dir follows in PC_update_1d.
	hspd = (abs8b(amount) * (1 if cx > from_x else -1)) & 255

## Downstab pogo: Link bounces up off a struck enemy (PC_set_bounce, default
## variant "set"). Call when a STAB_DOWN box connects.
func pogo_bounce() -> void:
	vspd = VSPD_BOUNCE
	vspd_grav = 0
	ogr = 1

## Upstab connect stalls Link's vertical motion (GOB_body_collide_pc_sword).
func upstab_stall() -> void:
	vspd = 0

## Upstab whiff rule: an up-thrust does NOT hit an enemy whose top is at/below
## Link's top (`behavior_STAB_UP && pc.yt < enemy.yt` -> skip).
func upstab_hits(enemy_yt: int) -> bool:
	return not (behavior == Behavior.STAB_UP and yt < enemy_yt)

## PC_take_damage with an attacker. Only the invulnerability after a hit stops it.
## `is_boss` adds the boss-class launch (GOB_sword_collision_1a): vspd doubled
## and hspd flung 24 away.
## `raw_dmg` >= 0 = GM's `*alt damage` argument (PC_take_damage.gml:1,37-40):
## the figure is applied AS-IS — no enemy_damage table lookup and no
## SHIELD/RING mitigation (the alt-damage path skips both). Ganon2's crush
## (get_stat_max("_Heart"), Ganon2_update_battle.gml:301-304) uses it.
## `inst` = the attacker: its touch_drain starts taking experience (:15-18), or stops a drain
## that is still running.
func take_damage_from(from_x: int, is_boss := false, atk_lvl := 1, raw_dmg := -1,
		inst: Object = null) -> void:
	if iframes_timer > 0:
		return
	if inst != null:
		var di = inst.get("touch_drain")
		var row := clampi(int(di) if di != null else 0, 0, 3)
		Player.xp_drain = Balance.number(["drain", row - 1], XP_DRAIN[row], 0, 9999)
	if debug_invincible:   # debug INV: enemy contact/projectiles do nothing (drown still kills)
		return
	# base = dg_enemy_damage[atk_lvl][level_lif-1], reduced by SHIELD (SPL_PRTC) /
	# RING (both -> third, one -> half), floor 1.
	var dmg := raw_dmg if raw_dmg >= 0 else CombatData.enemy_damage(atk_lvl, level_lif)
	if dmg > 0 and raw_dmg < 0:
		var mit := (1 if (spells_active & 1) else 0) + (1 if (items & RING_BIT) else 0)
		if mit == 1:
			dmg = dmg >> 1
		elif mit >= 2:
			dmg = FixedMath.gm_round(dmg * 0.33)      # :39, a half goes to the even number
		dmg = maxi(1, dmg)
	_apply_damage_raw(dmg)
	_hurt(false, from_x)
	if is_boss:
		vspd = (vspd << 1) & 255           # doubled launch
		hspd = (24 * (1 if (xl + 8) > from_x else -1)) & 255
	GameAudio.play("_PC_Damage", self)


# ============================ skin-atlas visuals ===========================
## Atlas layout (draw_pc_skin/PC_init): 16 behavior columns x 7 rows of 64x64
## frames; rows 0/1=shield L1/L2, 2=body, 3=disguise body, 4/5=sword L1/L2.
## Pose art occupies (24,16)-(40,48) in each frame: feet at y=48, centered.
const SKIN_ATLAS := "res://assets/pc_skin_link01.png"
## behavior -> atlas column (dm_skins "_Clm" table in PC_init)
const BEHAVIOR_COL := {
	Behavior.IDLE: 0, Behavior.CROUCH: 1,
	Behavior.WALK1: 2, Behavior.WALK2: 3, Behavior.WALK3: 4,
	Behavior.DRAWBACK: 5, Behavior.STAB_STAND: 6, Behavior.STAB_CROUCH: 7,
	Behavior.STAB_DOWN: 8, Behavior.STAB_UP: 9, Behavior.DAMAGE: 10,
	# hold-item poses (PC_init.gml:60-64): both arms up, one arm up, the finale's
	Behavior.HOLD1: 12, Behavior.HOLD3: 11, Behavior.HOLD5: 14,
}
static var _skin_tex: Texture2D
static var _skin_idx := 0        # tracked so a skin cycle drops the cache

## PAL_PC_1 (p_init:753): W->C_RED1 skin, R->C_GRN2 tunic, B->C_YLW3 hair,
## G->C_BLK1, Y->C_SWDH sword highlight. (GM BGR ints converted to RGB hex.) M, K and C
## are -2 there: they take the colours of R, B and G (build_pal.gml:77-106).
## Link's own look; that of the skin chosen is palette_colors(0, false).
const PC_PALETTE := {
	"#FFFFFF": "#FCBCB0",  # W: skin tan
	"#FF0000": "#4CDC48",  # R: tunic green
	"#0000FF": "#887000",  # B: hair brown
	"#00FF00": "#010101",  # G: outline black
	"#FFFF00": "#FCFCFC",  # Y: sword white (C_SWDH = C_WHT1, p_init.gml:928)
	"#FF00FF": "#4CDC48",  # M
	"#000000": "#887000",  # K
	"#00FFFF": "#010101",  # C
}

## Dark-room state comes from GameObj.room_dark_level (Player extends GameObj).
const RING_BIT := 8192          # f.items bit 13 (update_Pallete_1a:23)

var _pal_mat: ShaderMaterial = null
var _pal_key := -999
var _flash_idx := -1             # dg_PI_SEQ row 4 column of this frame's spell flash

## dg_PI_SEQ row 4 (p_init.gml:1061-1064) = PAL_PC_6, 4, 5, 4 as W R B G Y; a -2
## slot 5 takes the W colour (build_pal.gml:88-90).
const SPELL_FLASH_PALS := [
	["#2038EC", "#FCFCFC", "#FCFCFC", "#010101", "#2038EC"],
	["#3CBCFC", "#24188C", "#24188C", "#010101", "#3CBCFC"],
	["#FCFCFC", "#A8E4FC", "#A8E4FC", "#010101", "#FCFCFC"],
	["#3CBCFC", "#24188C", "#24188C", "#010101", "#3CBCFC"],
]
## dg_PI_SEQ rows 0/1, columns 1-3 (p_init.gml:1054-1060): the mob palettes.
const STUN_PALS := ["", "ORG", "RED", "BLU"]


## The PC's live palette material (the PI_PC1 swap, rebuilt on variant
## change) -- read by projectiles that draw under the PC palette.
func pc_palette_material() -> Material:
	return _pal_mat


## GM PC palette rule (update_Pallete_1a:23,62): PC1 + sign(ring) +
## sign(shield); the dark set swaps in PAL_PC_7/A/B (+PI_DRK1). PC1 keeps
## the SKIN palette (GM replaces only the PC1 slot, p_Room_Start:162-164);
## SUPERSEDED: not only PC1 -- the skin brings PC1 to PC3 (get_pc_skin_palette.gml:28-30);
## the costume and all dark variants are the fixed extracted palettes.
## A stun (columns 1-3) wins over the spell flash; stun column 0 is the current
## palette for Link and PI_CUCCO1 for the cucco. Keys 20-23 flash, 31-33 stun.
func _pal_variant() -> int:
	if stun_timer > 0:
		var i := (stun_timer >> 1) & 3
		if i > 0:
			return 30 + i
		if is_cucco:
			return 10
	if _flash_idx >= 0:
		return 20 + _flash_idx
	# CUCCO rows (update_Pallete_1a:39-62): disguised-cucco draws with
	# PI_DISGUISE_CUCCO (= PAL_CUC5, the flip-book row too); otherwise
	# PI_CUCCO1 + sign(ring) + sign(shield) — the same tier offsets as the
	# tunic. Keys 10-13 here. In a dark room (+PI_DRK1) they are Link's dark rows:
	# p_init.gml PAL_SET_CUC2 = PAL_SET_PC_2, the disguise the second one.
	var dark := room_dark_level >= 0 and stun_timer == 0     # PC_udp.gml:61-67
	if is_cucco:
		if disguise_enabled:
			return 4 if dark else 13
		var t := 0
		if spells_active & 1:
			t += 1
		if items & RING_BIT:
			t += 1
		return (3 if dark else 10) + t
	if disguise_enabled:
		return 4 if dark else 14              # PI_DISGUISE_PC, no tunic colours
	var n := 0
	if spells_active & 1:
		n += 1
	if items & RING_BIT:
		n += 1
	return n + (3 if dark else 0)


var _pal_rando := -1                  # RandoData.pc_palette as applied
var _pal_skin := -1                   # PCSkins.current as applied


func _apply_palette() -> void:
	_pal_key = _pal_variant()
	_pal_rando = RandoData.pc_palette
	_pal_skin = PCSkins.current
	var to_arr := palette_colors(_pal_key, is_cucco)
	if not to_arr.is_empty():
		_pal_mat.set_shader_parameter("c_to", to_arr)


## The eight colours W R B G Y M K C of a _pal_variant() key; empty when the palette data is
## missing. Where p_init.gml gives -2, Y M K C are W R B G again (build_pal.gml:77-106).
static func palette_colors(key: int, cucco: bool) -> PackedColorArray:
	var to_arr := PackedColorArray()
	if key >= 20:
		var src: Array = SPELL_FLASH_PALS[key - 20] if key < 30 \
			else Palette.mob_colors(STUN_PALS[key - 30], GameObj.dungeon_scene)
		# PC_Room_Start.gml:5-30: the cucco's flash is permuted "BWRGKYMC", its stun "RWBGMYKC";
		# with Y M K C = W R B G that is the same order twice
		var order := [0, 1, 2, 3]
		if cucco:
			order = [2, 0, 1, 3] if key < 30 else [1, 0, 2, 3]
		for i in order:
			to_arr.append(Color(str(src[i])))
	elif key == 14:
		# PAL_PC_C = build_pal(C_RED1, C_RED3, C_BLK1, C_BLK1, C_SWDH, -2, -2, -2) (p_init.gml:756)
		for h in ["#FCBCB0", "#D82800", "#010101", "#010101", "#FCFCFC"]:
			to_arr.append(Color(h))
	elif key >= 10:
		# the cucco _WRB art (bodies/legs/wings/damage + the disguise
		# flip-book): W/R/B/G -> the authored PAL_CUC row (palettes.json
		# "pc_cucco", p_init.gml:763-766)
		var rows := ["cucco1", "cucco2", "cucco3", "disguise"]
		var pal: Array = Palette._config().get("pc_cucco", {}).get(rows[key - 10], [])
		if pal.is_empty():
			return PackedColorArray()
		for c in pal:
			to_arr.append(Color(str(c)))
		# R4f rando cucco tiers (p_Room_Start_palette_rando:73-77 splices
		# PI_CUCCO1..3 = keys 10-12; the disguise row 13 stays authored):
		# W=legs R=body B=accent_i, G stays black
		if key <= 12:
			var ct := RandoData.pc_tunic_tier("_Palette_Cucco01", key - 10)
			if ct.size() >= 3:
				for ci in 3:
					to_arr[ci] = Color(str(ct[ci]))
	elif key <= 2:
		# PI_PC1 to PI_PC3 (= the ring/shield tunic tiers) come from the skin:
		# build_pal(W, R, B, C_BLK1, C_SWDH, -2, -2, -2) (p_Draw_1.gml:134)
		to_arr.append_array(PCSkins.palette(PCSkins.current, key))
		to_arr.append(Color("#010101"))
		to_arr.append(Color("#FCFCFC"))
	else:
		# the dark set = GM PAL_PC_7/A/B, whatever the skin and the tunics (PAL_SET_PC_2)
		var pal: Array = Palette.dark_db().get("pc", {}).get("dark%d" % (key - 2), [])
		if pal.is_empty():
			return PackedColorArray()
		for c in pal:
			to_arr.append(Color(str(c)))
	for i in range(to_arr.size(), 8):
		to_arr.append(to_arr[i - 4])
	if key <= 2:
		_rando_tunic(to_arr, key)              # after M has got the skin's own R
	return to_arr


## The `_Palette_PC01` tunic tiers. p_Room_Start.gml:240-247 lays the skin's
## palettes over the spliced rows again, with only the "R" colour taken from them
## (get_pc_skin_palette.gml:39-61): the rows' other slots, -2 included, never show.
static func _rando_tunic(to_arr: PackedColorArray, tier: int) -> void:
	var t := RandoData.pc_tunic_tier("_Palette_PC01", tier)
	if t.size() >= 3:
		to_arr[1] = Color(str(t[1]))


func _ready() -> void:
	_pal_mat = make_palette_material()
	material = _pal_mat
	_apply_palette()


static func make_palette_material() -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = Palette.swap_shader()
	mat.set_shader_parameter("c_from", base_colors())
	return mat


## The colours the art is painted in, W R B G Y M K C, for the shader. GM swaps only what is
## exactly equal (shd_pal_swapper), ours all within 0.0037: moved a little below zero, K takes
## #000000 but leaves C_BLK1 #010101 alone.
static func base_colors() -> PackedColorArray:
	var out := PackedColorArray()
	for k in PC_PALETTE:
		out.append(Color(k) if k != "#000000" else Color(-0.002, -0.002, -0.002))
	return out


# ===== cucco draw (PC_draw.gml:12-44 + PC_udp_cucco.gml, X4) ================
static var _ck_body: Array = []      # BODY1..8 = sprites 603-610
static var _ck_legs: Array = []      # LEGS1..4 = 611-614
static var _ck_wing: Array = []      # WING1..2 = 615-616
static var _ck_damage: Texture2D     # 617 (32x32, origin 16,16)
static var _ck_disguise: Array = []  # dg_Cucco_DISGUISE_SPRITES pairs


static func _ck_load() -> void:
	if not _ck_body.is_empty():
		return
	for n in ["spr_chicken_1a_body_1a_1_WRB", "spr_chicken_1a_body_2a_1_v3_WRB",
			"spr_chicken_1a_body_3a_1_WRB", "spr_chicken_1a_body_4a_1_WRB",
			"spr_chicken_1a_body_5a_1_WRB", "spr_chicken_1a_body_6a_1_WRB",
			"spr_chicken_1a_body_7a_1_WRB", "spr_chicken_1a_body_7b_1_WRB"]:
		_ck_body.append(load("res://assets/cucco/%s_0.png" % n))
	for n in ["spr_chicken_1a_legs_1a_1_WRB", "spr_chicken_1a_legs_1a_2_v2_WRB",
			"spr_chicken_1a_legs_1a_3_v3_WRB", "spr_chicken_1a_legs_1a_4_WRB"]:
		_ck_legs.append(load("res://assets/cucco/%s_0.png" % n))
	for n in ["spr_chicken_1a_wing_1a_1_WRB", "spr_chicken_1a_wing_1a_2_WRB"]:
		_ck_wing.append(load("res://assets/cucco/%s_0.png" % n))
	_ck_damage = load("res://assets/cucco/spr_chicken_1a_damage_1a_0.png")
	for pair in [["spr_Octorok_Idle", "spr_Octorok_Mouth"],
			["spr_Aneru1", "spr_Aneru2"], ["spr_Lowder1", "spr_Lowder2"]]:
		_ck_disguise.append([load("res://assets/enemies/%s_0.png" % pair[0]),
			load("res://assets/enemies/%s_0.png" % pair[1])])


# per-body eye offsets (PC_udp_cucco.gml:139-173) — index = body idx 0-7
const _CK_EYE := [Vector2i(2, -5), Vector2i(3, -5), Vector2i(9, 0),
	Vector2i(3, -1), Vector2i(4, -1), Vector2i(1, -4), Vector2i(4, 1),
	Vector2i(5, 1)]
# WING1 per-body y offsets (:256-282)
const _CK_WING_YOFF := [0, -1, -1, 1, 0, 1, 1, 0]
# legs frame map 0/1/2/3 -> LEGS1/LEGS4/LEGS3/LEGS2 (:109-123), as array idx
const _CK_LEGS_MAP := [0, 3, 2, 1]


## PC_udp.gml:138-145 Draw_xscale1. With an item over his head the cucco keeps the way it
## looks (PC_udp_cucco.gml:36-41); disguised or hurt that line is not reached (:21-32) and the
## right of PC_update_hold_item.gml:35 stays.
func _cucco_faces_right() -> bool:
	return x_scale >= 0 or (_holding_pose() and (disguise_enabled or behavior == Behavior.DAMAGE))


## What PC_draw puts together: the sprites PC_udp_cucco chooses, verbatim, and the turn of a
## thrust (PC_draw_get_cucco_rot). "eye" is a pixel and "wing_yoff" a shift of the picture as it
## is seen, after the turn (PC_draw.gml:35-43). It counts and rolls dice: once a step, by
## _update_2a, never by a draw.
var _ck_pic := {}

func _udp_cucco() -> Dictionary:
	_ck_load()
	var facing_right := _cucco_faces_right()
	# --- whole-sprite paths (Cucco_sprite_is_whole, PC_udp.gml:28) ---
	if disguise_enabled:
		# the enemy flip-book (:21-27): column re-rolled per room entry,
		# frames alternate every 16 global frames
		var fidx := 0 if (GameObj.gcounter1 & 16) else 1   # `!(g.counter1 & 16)`
		var dpair: Array = _ck_disguise[cucco_disguise_idx % 3]
		return {"right": facing_right, "whole": dpair[fidx]}      # 16x16, origin (8,8)
	if behavior == Behavior.DAMAGE:
		return {"right": facing_right, "whole": _ck_damage}       # 32x32, origin (16,16)
	# --- selection (PC_udp_cucco:1-107) ---
	var head_fwrd := hspd != 0 and walk_frame == 0
	var attacking := behavior == Behavior.STAB_STAND or behavior == Behavior.STAB_CROUCH \
		or (behavior == Behavior.STAB_DOWN and (cucco_skills & 1) != 0) \
		or (behavior == Behavior.STAB_UP and (cucco_skills & 2) != 0)
	var body := 0                                   # BODY1
	var eye_can := true
	var eye := Vector2i(2, -5)
	var legs := 0                                   # LEGS1
	var wing := 1                                   # WING2 for the hold pose
	var wing_yoff := 0
	if _holding_pose():
		# hold-item pose (:36-47): BODY1 + LEGS1 + WING2, eye (2,-5)
		pass
	else:
		if head_fwrd and ogr == 0:
			body = 1                                # BODY2
		if cucco_crouching_state != 0:
			if cucco_crouching_state == 2:
				body = 7 if head_fwrd else 6        # BODY8 / BODY7
			else:
				body = 4 if head_fwrd else 3        # BODY5 / BODY4
		if attacking:
			body = 2                                # BODY3
		if behavior == Behavior.DRAWBACK and attack_phase > 0 \
				and attack_phase < 4 and stab_type == 1:
			body = 5                                # BODY6
		# legs frame (:84-123)
		var frame := 0
		if ogr == 0:
			if cucco_crouching_state != 0 or behavior == Behavior.WALK1 \
					or behavior == Behavior.WALK2 or behavior == Behavior.WALK3:
				frame = walk_frame + 1
		else:
			frame = 1
			if cucco_is_slowfalling:
				cucco_counter1 = cucco_counter1 + 1 if cucco_counter1 < 11 else 0
				frame = (cucco_counter1 >> 2) + 1
		legs = _CK_LEGS_MAP[frame & 3]
		# idle eye blink (:124-136)
		if ogr == 0 and attack_phase == 0 and hspd == 0 and behavior == Behavior.IDLE:
			if (cucco_counter4 & 255) == 0:
				cucco_counter4 += GmEngineRng.irandom(192)
			cucco_counter4 = (cucco_counter4 + 1) & 1023
			if (cucco_counter4 & 256) and (cucco_counter4 & 255) > 248:
				eye_can = false
		eye = _CK_EYE[body]
		if body == 2:                               # BODY3 thrust overrides (:174-187)
			if behavior == Behavior.STAB_UP:
				eye = Vector2i(0, -10)
			elif behavior == Behavior.STAB_DOWN:
				eye = Vector2i(-1, 9)
		# wing (:192-246)
		wing = 0                                    # WING1
		if behavior == Behavior.STAB_STAND or behavior == Behavior.STAB_CROUCH:
			wing = 1                                # WING2
		else:
			if ogr != 0:                            # airborne
				cucco_counter2 += 1
				wing = 1
				if (vspd & 128) and (cucco_counter2 & 4):
					wing = 0
				elif cucco_is_slowfalling and (cucco_counter2 & 16) \
						and (cucco_counter2 & 4):
					wing = 0
			else:
				cucco_counter2 = 17
			if ogr == 0 and (body == 0 or body == 1):
				# random idle preen (:225-241), _TIMING = 256
				if cucco_counter3 == 0:
					cucco_counter3 = GmEngineRng.irandom(256 >> 2)
				cucco_counter3 = (cucco_counter3 + 1) & 255
				if cucco_counter3 == 240 and GmEngineRng.irandom(4) == 0:
					cucco_counter3 += 8
				if cucco_counter3 >= 240 and (cucco_counter3 & 4):
					wing = 1
			else:
				cucco_counter3 = 0
		# wing y offset (:247-283)
		if wing == 0:
			wing_yoff = -1 if attacking else _CK_WING_YOFF[body]
	# --- rotation (PC_draw_get_cucco_rot; GM angles are CCW) ---
	var rot_gm := 0
	var thr_d := behavior == Behavior.STAB_DOWN and (cucco_skills & 1) != 0
	var thr_u := behavior == Behavior.STAB_UP and (cucco_skills & 2) != 0
	if thr_d or thr_u:
		if (thr_d and not facing_right) or (thr_u and facing_right):
			rot_gm = 90
		else:
			rot_gm = 270
	if not facing_right:
		eye.x = -eye.x - 1                          # :188-189, GML !(-1) = 1
	return {"right": facing_right, "rot": rot_gm, "body": body, "legs": legs, "wing": wing,
		"wing_yoff": wing_yoff, "eye": eye, "eye_shown": eye_can}


## PC_draw.gml:14-44 around local (8, 8), feet at yt+16: legs first under the ducking bodies,
## the eye, the wing last. The _WRB art rides the PC channel material.
func _draw_cucco(pic: Dictionary, yoff: int, ink: Color) -> void:
	var scl := Vector2(1 if pic.right else -1, 1)
	if pic.has("whole"):
		var tex: Texture2D = pic.whole
		if tex != null:
			_xf(Vector2(8, 8 + yoff), 0.0, scl)
			draw_texture(tex, -tex.get_size() * 0.5, ink)
			_xf(Vector2.ZERO)
		return
	var rot := -deg_to_rad(pic.rot)
	_xf(Vector2(8, 8 + yoff), rot, scl)
	var parts := [_ck_body[pic.body], _ck_legs[pic.legs]]
	if pic.body == 3 or pic.body == 4:              # BODY4/BODY5 (PC_udp.gml:29)
		parts.reverse()
	for tex in parts:
		if tex != null:
			draw_texture(tex, Vector2(-16, -8), ink)
	if pic.eye_shown:
		_xf(Vector2(8, 8 + yoff))
		draw_rect(Rect2(pic.eye, Vector2.ONE), Color.BLACK)
	var wing_tex: Texture2D = _ck_wing[pic.wing]
	if wing_tex != null:
		_xf(Vector2(8, 8 + yoff + pic.wing_yoff), rot, scl)
		draw_texture(wing_tex, Vector2(-8, -8), ink)
	_xf(Vector2.ZERO)


## get_fairy_yoff.gml.
static func fairy_yoff(shift: int) -> int:
	var v := GameObj.gcounter1 >> shift
	return -((v & 3) ^ 3) if v & 4 else -((v & 3) + 1)


## Draw_set_transform on top of the joke's (SecretJokes); the identity without it
var _draw_base := Transform2D.IDENTITY

func _xf(pos: Vector2, rot := 0.0, scl := Vector2.ONE) -> void:
	draw_set_transform_matrix(_draw_base * Transform2D(rot, scl, 0.0, pos))


## PC_draw.gml:59-68: his picture, and before it the same in black as the shadow.
func _draw() -> void:
	var pic := _ck_pic if is_cucco else {}
	if not _shown or (is_cucco and pic.is_empty()):       # PC_udp has not run yet
		return
	if _shadow_x != 0:
		_draw_self(pic, _shadow_x, Color("#010101"))          # C_BLK1
	_draw_self(pic, 0, Color.WHITE)
	if is_cucco or not is_fairy:
		_draw_held_item()


func _draw_self(pic: Dictionary, xoff: int, ink: Color) -> void:
	var col: int = BEHAVIOR_COL.get(behavior, 0)
	var joke := SecretJokes.link_scrambled()
	_draw_base = Transform2D(0.0, Vector2(xoff, 0))
	if joke:
		col = SecretJokes.CLM[SecretJokes.link_map[SecretJokes.CLM.find(col)]]
	# PC_udp.gml:16-24 / :98-116 draw_yoff: 4 up in the rising pose; in shallow water he
	# bobs as he wades
	var in_costume_pose := not disguise_enabled or behavior in [Behavior.IDLE,
		Behavior.CROUCH, Behavior.WALK1, Behavior.WALK2, Behavior.WALK3]
	var yoff := 0
	if ogr != 0 and (col == 1 if joke else (behavior == Behavior.CROUCH or not in_costume_pose)):
		yoff = -4
	if not is_cucco:
		if is_fairy:
			yoff = fairy_yoff(3)
		elif (control & CONTROL_DRAW1) and hspd != 0:
			yoff = fairy_yoff(4)
		yoff += 1                          # DRAW_YOFF (PC_update_1a.gml:85/:114)
	if joke:
		_draw_base *= SecretJokes.link_xform(SecretJokes.CLM.find(col),
			Vector2(8, (8 if is_cucco else 16) + yoff))
	_xf(Vector2(0, yoff))
	# the CUCCO supersedes every skin path (PC_draw.gml:12 `if (is_cucco)`)
	if is_cucco:
		_draw_cucco(pic, yoff, ink)
		_draw_base = Transform2D.IDENTITY
		_xf(Vector2.ZERO)
		return
	if is_fairy:
		if _fairy_tex_a == null:
			_fairy_tex_a = load("res://assets/items/spr_FairyA_0.png")
			_fairy_tex_b = load("res://assets/items/spr_FairyB_0.png")
		var ft := _fairy_tex_a if not (GameObj.gcounter1 & 4) else _fairy_tex_b
		if ft != null:
			draw_texture(ft, Vector2(4, 8), ink)
		return
	# PLAYER SKIN (Phase C): skin 0 = the shipped default atlas (identical
	# art, zero-risk path); any other idx = the extracted GM sheet
	# (PC_draw.gml:57 -> draw_pc_skin — the GM PC always draws this way).
	if _skin_idx != PCSkins.current:
		_skin_idx = PCSkins.current
		_skin_tex = null
	if _skin_tex == null:
		_skin_tex = load(SKIN_ATLAS) if _skin_idx == 0 else PCSkins.texture(_skin_idx)
	if _skin_tex == null:
		draw_rect(Rect2(0, 0, WW, HH), Color(0.9, 0.5, 0.2))
		return
	# the hold-item pose draws at a FIXED xscale (+1): PC_udp:40-42,138-141
	# Draw_xscale1 = HoldItem_X_SCALE = 1 (PC_init:389) — never mirrored
	# (round 3 §6.14: the "triforce grab" pose faced the walk direction)
	var mirrored := x_scale < 0 and not _holding_pose()
	if mirrored:
		# mirror around the bbox center (local x = 8)
		_xf(Vector2(16, yoff), 0.0, Vector2(-1, 1))
	# frame (24,16) must land on bbox (0,0)
	var dst := Rect2(-24, -16, 64, 64)
	# GM composite rows (draw_pc_skin.gml:49-64): the Shield02/Sword02 rows
	# switch in with the _SHIELD (4096) / sword (32768) items — Phase C also
	# fixed the port always drawing the L1 rows.
	if disguise_enabled:
		# the costume draw (draw_pc_skin.gml:44-66): NO shield row; body from
		# Row_Body02 (atlas row 3); the disguise-head overlay at column
		# 5 + head_idx*5 + col (head style 0 = cols 5-9, style 1 = 10-14);
		# the sword row still draws. Pose clamp (PC_udp.gml:10-14): behaviors
		# outside IDLE/WALK1-3/CROUCH draw the CROUCH column.
		if not joke and behavior != Behavior.IDLE and behavior != Behavior.CROUCH \
				and behavior != Behavior.WALK1 and behavior != Behavior.WALK2 \
				and behavior != Behavior.WALK3:
			col = BEHAVIOR_COL[Behavior.CROUCH]
		draw_texture_rect_region(_skin_tex, dst, Rect2(col * 64, 3 * 64, 64, 64), ink)
		draw_texture_rect_region(_skin_tex, dst,
			Rect2((5 + disguise_head_idx * 5 + col) * 64, 3 * 64, 64, 64), ink)
		draw_texture_rect_region(_skin_tex, dst,
			Rect2(col * 64, (5 if (items & 32768) else 4) * 64, 64, 64), ink)
	else:
		for row in PCSkins.rows_for(items):
			draw_texture_rect_region(_skin_tex, dst,
				Rect2(col * 64, row * 64, 64, 64), ink)
	_draw_base = Transform2D.IDENTITY
	_xf(Vector2.ZERO)


## PC_udp.gml:151-159: with an item over his head he always looks the same way.
func _holding_pose() -> bool:
	return hold_item_timer > 0 or behavior in [Behavior.HOLD1, Behavior.HOLD3, Behavior.HOLD5]


## Item_update.gml:52-71 (sub_state_HELD): the item's centre sits half its height over his
## head; one narrower than 16 px hangs half its width to the left (the cucco: behind it).
func _draw_held_item() -> void:
	if hold_item_timer <= 0 or hold_item_tex == null:
		return
	var iw := hold_item_tex.get_width()
	var ih := hold_item_tex.get_height()
	var x := 8 - (iw >> 1)
	if iw < 16:
		x -= (iw >> 1) * (x_scale if is_cucco else 1)
	var y := 1 - ih - (1 if is_cucco else 0)
	if hold_item_type == "_RFAIRY":
		y += fairy_yoff(3)
	var tex := ItemPickup.held_picture(hold_item_type, hold_item_timer, hold_item_tex)
	draw_texture(Palette.recolored(tex.resource_path, held_item_colors(hold_item_type)), Vector2(x, y))


## An item keeps its own palette over his head (Item_draw.gml, the last line): as on the ground
## (ItemPickup.apply_item_palette), the doll PI_PC1.
static func held_item_colors(type: String) -> Array:
	if type == "_1UP":
		return Array(palette_colors(0, false))
	var pal := "ORG"
	var reg := ItemPickup.registry()
	for obj in reg:
		if reg[obj].get("type") == type and CombatData.obj(obj, 1).get("pal"):
			pal = CombatData.obj(obj, 1).pal
	return Palette.mob_colors(pal, GameObj.dungeon_scene).slice(0, 4).map(func(c): return Color(str(c)))


## PC_spawn.gml:36-102, at the spawn_xl / spawn_yt main has worked out. `lift` = the one he
## stands on.
func enter_room(lift: Elevator, face: int) -> void:
	state = PC_state.NORMAL
	xl = spawn_xl
	yt = spawn_yt
	position = Vector2(xl, yt)
	x_scale = face
	hspd_dir = face
	hspd = 0
	vspd = 0
	vspd_grav = GRAVITY2                       # PC_Room_Start.gml:119-125
	ogr = 0
	attack_phase = 0
	behavior = Behavior.IDLE
	_in_h = 0
	_in_down = false
	if lift != null:
		_in_v = 0
	var row := gm_clamp((yt + hh()) >> 3, ((GmView.cam_yt_min() + hh()) >> 3) + 2,
		(GmView.cam_yb_max() >> 3) - 2)
	var clm := gm_clamp((xl + 8) >> 3, ((GmView.cam_xl_min() + 8) >> 3) + 1,
		((GmView.cam_xr_max() - 8) >> 3) - 1)
	rescue_rc = (row << 8) | clm
	rescue_inst = null
	rescue_elev = lift if lift != null and lift.body_rect().intersects(body_box()) else null
	pc_ocs = GmView.ocs(xl + 8, cy(), WW, hh())
	visible = true


func place_at(cell_x: int, cell_y: int) -> void:
	xl = cell_x << 3
	yt = (cell_y << 3) - HH
	spawn_xl = xl
	spawn_yt = yt
	position = Vector2(xl, yt)
	vspd = 0
	hspd = 0
	ogr = 2
	spawn_cell = Vector2i(cell_x, cell_y)


# ============================ FSM modes ====================================
## The PC_update_1 dispatch ladder realized as one object per world-mode
## (PLAYER_AI §1.2/§1.4). A "mode" is the GM `state` axis + the early-exit timer
## gates; the `behavior` pose enum stays a Player field driven by the sub-
## scripts inside NORMAL. Each mode owns its per-frame chain composition — which
## of the PC_update_* steps run, and in what order (checklist item 2). The steps
## themselves stay on Player (they ARE the PC_update_* sub-scripts).
class PlayerState extends RefCounted:
	var pc: Player
	func _init(owner: Player) -> void:
		pc = owner
	## One-shot on becoming the active mode (no-op for the ported modes).
	func enter() -> void:
		pass
	## The mode's per-frame chain — mutates pc exactly as its PC_update_1 branch.
	func tick() -> void:
		pass


## NORMAL: gameplay (PC_update_1.gml:501-541; the cucco's own branch :341-423).
class PStateNormal extends PlayerState:
	func tick() -> void:
		pc._read_pad()
		var crouched := false
		if pc.is_cucco:
			pc._update_stab_frenzy_1()
			crouched = pc._cucco_crouch()
		else:
			# attack_phase 4 cancel on new directional/attack input (PC_update_1 L514)
			if pc.attack_phase == 4:
				# frenzying narrows the cancel set to A|D -- held L/R walk does NOT
				# break the auto-restab chain (PC_update_1:517-520)
				var cancel_bits := GameInput.A | GameInput.R | GameInput.L | GameInput.D
				if pc._frenzy():
					cancel_bits = GameInput.A | GameInput.D
				if GameInput.held & cancel_bits:
					pc.attack_phase = 0
					if pc.ogr == 0:
						pc.hspd = 0
			pc._update_stab_frenzy_1()
		pc._update_attack_1()
		pc._update_horizontal()
		if crouched:
			pc.behavior = Player.Behavior.CROUCH
		pc._update_vertical()
		pc._update_attack_2()
		if pc.is_cucco and pc.attack_phase > 2:
			pc.attack_phase = 0
		pc._update_1d()


## STUN (DAMAGE behavior): the knockback plays out under a 4-palette strobe
## (PC_update_1.gml:469-481). Link doesn't read the pad; the cucco still turns and ducks
## (:343-398).
class PStateStun extends PlayerState:
	func tick() -> void:
		if pc.is_cucco and pc.entry_walk == 0:
			pc._read_pad()
			pc._cucco_crouch()
		pc._update_vertical()
		if not (pc.cs & 3):
			pc._update_1b()
			pc._update_walk()
		pc.behavior = Player.Behavior.DAMAGE
		pc._update_1d()
		pc.stab_frenzy_counter = 0


## FAIRY: the spell's flight mini-brain (PC_update_1 :425-467). A parallel
## machine — sword off, own facing. Delegates to the existing _tick_fairy.
class PStateFairy extends PlayerState:
	func tick() -> void:
		# fairy-flight keepalive (PC_update_1.gml:427 -> aud_play_fairy1:
		# retrigger _FairyFly whenever it isn't playing; tail rings out on exit)
		GameAudio.keepalive("_FairyFly", pc)
		pc._tick_fairy()


## ENTRY WALK (PC_update_1.gml:484-500, g.EnterRoom_control_timer): 1 px a frame toward the
## middle of the room, through the door frame if need be while a part of him is off the
## screen. He can't jump, strike or turn. A lift carries him instead.
class PStateEntryWalk extends PlayerState:
	func tick() -> void:
		if pc.elevator == null:
			pc.hspd = (Player.HSPD_ENTRY * (-1 if pc.xl + 8 > GmView.rm_w >> 1 else 1)) & 255
			pc.hspd_impel = GameObj.byte_dir(pc.hspd)
			if not (pc.cs & 3) or not GmView.ocs_h3(pc.pc_ocs):
				pc._update_1b()
			pc._update_walk()
		pc._update_vertical()
		pc._update_1d()


## FULL-LOCK (GM PC_update_1 :224, pc_lock == 0xFFFFFF): total control lock —
## no input, no gravity, just an armed WalkTo step (:226-229), the tile-hazard
## pass and the frame tail. Set by the boss-room intro seal (main.gd), mirroring
## GM's ArenaGate/pc_lock beat.
class PStateLocked extends PlayerState:
	func tick() -> void:
		if pc.walk_to_active:
			pc.walk_pc_to_x(pc.walk_to_x, pc.walk_to_hspd_max)
		pc._update_1d()


## PC_update_1.gml:209-222: down the pipe, a pixel a frame.
class PStatePipe extends PlayerState:
	func tick() -> void:
		pc.pipe_sink_timer -= 1
		if pc.pipe_sink_timer > 0:
			pc.yt += 1
			pc.position = Vector2(pc.xl, pc.yt)
			pc.behavior = Player.Behavior.CROUCH


## DROWN (state_DROWN=224, PC_update_1.gml:28-151): he sinks 1 px a frame in the hurt pose.
## 16 px under the surface, or 24 px above the foot of the view, it is over: with the FAIRY
## item and life left the fairy fetches him, else he is dead. PC_update_death opens the
## death screen as soon as the 16 frames of stun are out; until then he sinks on.
class PStateDrown extends PlayerState:
	var over := false

	func enter() -> void:
		over = false

	func tick() -> void:
		pc.behavior = Player.Behavior.DAMAGE
		if over and pc.stun_timer == 0 and not pc.live:
			over = false
			pc.state = Player.PC_state.NORMAL
			pc._start_death()   # a bare Player has no screen to open: back to the start
			return
		if pc.yt >= pc.drown_liquid_y + 16 or pc.yt >= GmView.yb() - 24:
			if (Player.items & 256) and Player.hp > 0:
				pc._begin_rescue()
				return
			over = true
			if pc.live:
				pc.is_dead = true
		pc.yt += 1
		pc.position = Vector2(pc.xl, pc.yt)


## HOLD-ITEM: the overhead item-get freeze (PC_update_hold_item, 112f). On the ground he
## stands, in the air he falls on until he lands.
class PStateHoldItem extends PlayerState:
	func tick() -> void:
		if pc.ogr == 0:
			pc.hspd = 0
		if not (pc.cs & 3):
			pc._update_1b()
		if pc.ogr != 0:
			pc._update_vertical()
		pc._update_1d()
		pc.hold_item_timer -= 1
		if not pc.is_cucco:
			# :24-33 a narrow item goes up in one hand
			var wide := pc.hold_item_tex == null or pc.hold_item_tex.get_width() > 8
			pc.behavior = Player.Behavior.HOLD1 if wide else Player.Behavior.HOLD3


## RESCUE (state_RESCUE=16, PC_update_1.gml:152-205): the fairy carries Link to the drop-off
## spot along an ease-in-out arc, following a moving solid, then hands back to NORMAL.
class PStateRescue extends PlayerState:
	func tick() -> void:
		pc.iframes_timer = 2
		if pc.rescue_inst != null and is_instance_valid(pc.rescue_inst):
			pc._rescue_to_inst()
		var dist_x := pc.rescue_x_end - pc.rescue_x_start
		var dist_y := pc.rescue_y_end - pc.rescue_y_start
		var dur_x := clampi(absi(dist_x) / Player.RESCUE_DIST2, Player.RESCUE_DUR_MIN, Player.RESCUE_DUR_MAX)
		var dur_y := clampi(absi(dist_y) / Player.RESCUE_DIST2, Player.RESCUE_DUR_MIN, Player.RESCUE_DUR_MAX)
		dur_x = maxi(dur_x, dur_y)
		dur_y = int(dur_x * 0.9)
		if pc.rescue_x_time < dur_x or pc.rescue_y_time < dur_y:
			if pc.rescue_x_time < dur_x:
				pc.xl = floori(Player._ease_in_out(pc.rescue_x_start, dist_x, pc.rescue_x_time, dur_x))
				pc.rescue_x_time += 1
			if pc.rescue_y_time < dur_y:
				pc.yt = floori(Player._ease_in_out(pc.rescue_y_start, dist_y, pc.rescue_y_time, dur_y))
				pc.rescue_y_time += 1
		else:
			pc.xl = pc.rescue_x_end
			pc.yt = pc.rescue_y_end
			pc.behavior = Player.Behavior.IDLE
			pc.state = Player.PC_state.NORMAL
		pc.position = Vector2(pc.xl, pc.yt)

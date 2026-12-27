class_name BossDirector
extends RefCounted
## The shared GM boss frame (BOSS_CHAIN_PLAN §1; sources: Boss_update_start/
## 1/4, Boss_init_1/2/2a). Owned by each boss (facade pattern like Motion44).
## Phases 1-3 scope: WAITING → SEALING (camera pin + gates + pc_lock) →
## INTRO (per-boss start_timer) → DUEL. The death arc (DYING 127f / room
## chain-kill / gate ceremony) is Phase 6 — bosses keep the port death path.
##
## Per-boss skeleton (Horsehead_update:1-20): the boss's tick calls
## `frame_gate(self, player)` after its death checks; false = only the
## presentation tail runs (GM update_EF11 ≈ vitals_tick + redraw).

enum St { WAITING, SEALING, INTRO, DUEL }

var st := St.WAITING
var view_locked := false          # g.view_lock_boss: the camera pin flag
var start_timer := 0              # per-boss intro delay (Boss_update_start:12-26)
var quiet := false                # an item guard (ItemGuard): the fight without the frame
var gates_enabled := true         # false for Thunderbird/ShadowLonk/Ganon (34/35/36)
var arena_x := -1                 # spawn "_Arena_x" prop, else the boss spawn x
var arena_xl := 0
var arena_xr := 0
var arena_w := 0
var ground_y := 0
var _gate_y := 0            # the boss's y when it was made: the gates are made there
var gates: Array = []             # the ArenaGate pair, from the seal on
var _held: Array = []             # the pair before it: hold_gates()
var cam_x_override := -1.0        # probe seam: fake camera centre (detached tests)
## Battle-music theme (Boss_init_1.gml:43: MusicBattle_THEME = STR_Boss+"01";
## per-boss inits override -- ShadowBoss_init2.gml:60-62 = "_ShadowBoss01/02").
var battle_theme := "_Boss01"


## The update_1/update_4/start_timer head. Returns true when the per-boss
## brain should run this frame. The three tests follow each other in one frame
## (Boss_update_1.gml:1-8, Horsehead_update.gml:1-17, Thunderbird_update.gml:1-10).
func frame_gate(boss: Node, player: Player) -> bool:
	if st == St.WAITING:
		# Boss_update_start.gml:5-8: `if ((viewXC() >> 3) != ((arena_x >> 3)
		# - !g.view_dir_x)) exit;` -- the GM view centre's 8px column
		# reaches arena_x's (one column earlier while the view last moved
		# left: GML !(-1) = 1, !1 = 0)
		if arena_x < 0:
			# no _Arena_x prop: arena_x = g.rm_w_ (Boss_init_2.gml:1); a
			# detached boss (no room grid) has no rm_w -> its own spawn
			var bw := int(boss.get("solid_w")) if boss.get("solid_w") != null else 0
			arena_x = ((bw << 3) >> 1) if bw > 0 else boss.xl + 8
		var cx := int(cam_x_override)
		if cam_x_override < 0:
			var mn := boss.get_parent()
			cx = GmView.xc() if (mn != null and "player" in mn and mn.player != null) else -1
		if cx >= 0 and (cx >> 3) == (arena_x >> 3) - (0 if GmView.view_dir_x > 0 else 1):
			_start_seal(boss, player)
		if st == St.WAITING:
			return false
	if st == St.SEALING:
		# Boss_update_4.gml: control returns when the gates finish closing
		for g in gates:
			if is_instance_valid(g) and not g.is_done():
				return false
		if player != null and gates_enabled:
			player.pc_lock = false
		st = St.INTRO
	if st == St.INTRO:
		if start_timer > 0:
			start_timer -= 1
			return false
		st = St.DUEL
	return true


## Boss_update_start: camera pin + arena computation + gate pair + player
## full-lock + battle music (all one-shot).
func _start_seal(boss: Node, player: Player) -> void:
	st = St.SEALING
	view_locked = true
	if arena_w == 0:
		# GM computes the arena ONCE, at init2 (Boss_init_2) -- when the boss's
		# spawn anchor already ran prepare_arena() this is a no-op.
		_compute_arena(boss)
	print("BOSS_SEAL arena_x=", arena_x, " xl=", arena_xl, " xr=", arena_xr, " ground=", ground_y)
	if gates_enabled:
		_spawn_gates(boss)
		if player != null:
			player.pc_lock = true             # g.pc_lock = 0xFFFFFF
			_clamp_rescue(player)
	var mn := boss.get_parent()
	if mn != null and mn.has_method("_play_music"):
		mn._play_music(battle_theme)          # Boss_play_battle_music (Boss_init_1.gml:43 default)


## Boss_update_start.gml:36-49: the fairy sets Link down inside the arena, also when he is
## already drowning (else Link's own step says the same as soon as the lock is off).
func _clamp_rescue(player: Player) -> void:
	var clm := player.rescue_rc & 255
	var row := (player.rescue_rc >> 8) & 255
	if player.rescue_rc < 0:
		clm = arena_x >> 3
		row = GmView.yc() >> 3
	clm = GameObj.gm_clamp(clm, ((arena_xl + 8) >> 3) + 1, ((arena_xr - 8) >> 3) - 1)
	clm = GameObj.gm_clamp(clm, ((GmView.cam_xl_min() + 8) >> 3) + 1,
		((GmView.cam_xr_max() - 8) >> 3) - 1)
	row = GameObj.gm_clamp(row, (GmView.cam_yt_min() + player.hh()) >> 3,
		(GmView.cam_yb_max() >> 3) - 1)
	player.rescue_rc = (row << 8) | clm


## Boss_init_2 (default branch), GM-exact scan order (Boss_init_2.gml:13-29):
##   _row = find_row_solid(SOLID1, arena_x>>3, viewYC()>>3, -1, 0, rm_rows-2)+1
##          (the CEILING above the view centre; not found -> viewYT()>>3)
##   arena_xl = find_clm_solid(SOLID1, arena_x>>3, _row, -1) -- the LEFT WALL
##          along the row just under the ceiling; not found -> arena_x-viewW_()
##   clamp [arena_x-240, arena_x-8]; arena_w = min(dist<<1, viewW()=480);
##   re-centre arena_xl/xr about arena_x.
## (The old port heuristic wall-scanned a row near the boss's FEET, which
## collapsed the arena to 16px when that row landed ON the floor slab --
## Helmethead PalcB_016, W3 polish-B fix.) `view_yc` = the camera-centre proxy
## at init2 time; -1 reads GmView.yc() (the view is placed before objects).
func _compute_arena(boss: Node, view_yc: int = -1) -> void:
	var w: int = boss.solid_w
	var h: int = boss.solid_h
	var grid: PackedInt32Array = boss.solid
	if view_yc < 0:
		view_yc = GmView.yc()                    # Boss_init_2.gml:10 viewYC()
	var bh = boss.get("hh")
	_gate_y = boss.yt + ((int(bh) if bh != null else 32) >> 1)
	var none := h - 2
	var row := TileWorld.find_row_solid(grid, w, h, 1, arena_x >> 3, view_yc >> 3, -1, 0, none) + 1
	if row >= none:
		row = maxi(0, (view_yc - (GmView.h >> 1)) >> 3)          # :13 viewYT()
	# :15 a wall at or right of this column (it hangs on the view, not on the arena) counts as none
	none = (GmView.xr() >> 3) - 2
	var clm := TileWorld.find_clm_solid(grid, w, h, 1, arena_x >> 3, row, -1, 0, none)
	arena_xl = arena_x - (GmView.w >> 1) if clm >= none else (clm + 1) << 3
	arena_xl = GameObj.gm_clamp(arena_xl, arena_x - (GmView.w >> 1), arena_x - 8)   # :25
	arena_w = mini((arena_x - arena_xl) << 1, GmView.w)             # :26 viewW()
	arena_xl = arena_x - (arena_w >> 1)
	arena_xr = arena_xl + arena_w
	ground_y = init2_ground_y(boss, arena_x, view_yc) - 24          # Boss_init_2a


# ---- init2-time anchor helpers (W3 polish-B boss anchor audit) --------------
## GM runs Boss_init_2/2a/2b at OBJECT CREATION (room load), not at seal; the
## per-boss anchor_spawn() paths call these from _ready(). Once-only: the seal
## skips its recompute when the arena is already built (arena_w > 0).
func prepare_arena(boss: Node, view_yc: int = -1) -> void:
	if arena_w > 0 or arena_x < 0:
		return
	_compute_arena(boss, view_yc)
	if boss.is_inside_tree():
		hold_gates(boss)


## Boss_init_2.gml:41-50, its end: the two gates are made together with the boss, before his own things and before what the
## room has behind him, and each takes a place in dl_gob2 (GameObject_create.gml:101-116). By its place an object reads the
## random table (rand.gml). Until the seal they do nothing (SUB_STATE_OPEN), so as long they are his children and go with him.
func hold_gates(boss: Node) -> void:
	if not gates_enabled or quiet or not _held.is_empty():
		return
	for i in 2:
		var g := ArenaGate.new()
		boss.add_child(g)
		GameObj.gm_slot_register(g, "ArenaGateA")
		_held.append(g)


## Boss_init_2b.gml (whole file, X ONLY -- Y is never touched):
##   if (argument0 == -1) argument0 = abs(x - arena_x);   // keep authored dist
##   var _DIR = sign_(global.pc.x < arena_x);
##   set_xy(id, arena_x + (argument0*_DIR), y);
## sign_(0) == -1 (trap #3): PC strictly LEFT of arena_x -> boss on the RIGHT;
## PC at/right of centre -> boss on the LEFT. Returns the new instance CENTRE x
## (GM x); callers convert with their placement-sprite ww_.
func init_2b_xc(spawn_xc: int, pc_x: int, dist: int = -1) -> int:
	var d := dist
	if d == -1:
		d = absi(spawn_xc - arena_x)
	var dir := 1 if pc_x < arena_x else -1
	return arena_x + d * dir


## get_ground_y(x, y_start, -1, y_start) as Boss_init_2a.gml:4-6 /
## Carock_init2.gml:37-38 use it: scan UP from y_start for the top of the solid
## run at/below it; not found -> y_start. Mirrors get_ground_y.gml: the initial
## in-solid test is `& $FF` (any tile code), transitions test TID_SOLID1, and a
## wrong-phase start flips once and keeps scanning.
func ground_scan_up(boss: Node, x: int, y_start: int) -> int:
	var grid: PackedInt32Array = boss.solid
	var w: int = boss.solid_w
	var h: int = boss.solid_h
	if h <= 0 or w <= 0:
		return y_start
	var clm := clampi(x >> 3, 0, w - 1)
	var row := clampi(y_start >> 3, 0, h - 1)
	var in_solid := (grid[row * w + clm] & 0xFF) != 0
	var i := 0
	while i < h:
		row -= 1
		if row < 0:
			return y_start                       # out of the grid -> _DEFAULT
		var v := grid[row * w + clm] & 1         # & TID_SOLID1
		if (v != 0) != in_solid:
			if in_solid:
				return (row + 1) << 3            # (_search_row + !_SEARCH_DIR)<<3
			in_solid = v != 0                    # phase flip ("should only happen once")
			i = 0
			continue
		i += 1
	return y_start


## Boss_init_2a GROUND_Y start row: ((viewYC()>>8)+1)<<8 - ($3<<3) -- the
## bottom of the 256-page containing the view centre, minus 24. `view_yc` is
## the camera-centre proxy at spawn (player-clamped, like spawner.gd _view_yt).
func init2_ground_y(boss: Node, x: int, view_yc: int) -> int:
	var start := (((view_yc >> 8) + 1) << 8) - 24
	return ground_scan_up(boss, x, start)


# ---- Phase 4: the boss-side HP bar (Boss_HPBar_udp/draw, plan §1.6) -------
## Drawn from the boss's _draw once the seal has fired (GM: HPBar_udp runs
## after update_1 passes = view-locked). Vertical stack of 8 units (8×5 at
## 7px pitch, +1 on the last) at viewXL + max(0,(viewW−arena_w)>>1) + 16,
## viewYT + 110; full = C_RED3 (#D82800), recently-hit strobe C_ORG4
## (#7C0800) while HPBar_timer & 4, empty = C_WHT1.
var hpbar_timer := 0
var _hp_prev := -1

const _BAR_RED := Color("#D82800")    # C_RED3
const _BAR_ORG := Color("#7C0800")    # C_ORG4
const _BAR_WHT := Color("#FCFCFC")    # C_WHT1


## units_full = hp div (max div 8), clamped 1..8 while alive (Boss_HPBar_udp)
static func hp_bar_units(hp: int, hp_max: int) -> int:
	return clampi(hp / maxi(1, hp_max / 8), 1, 8)


func draw_hp_bar(boss: Node2D) -> void:
	if st == St.WAITING or quiet:
		return
	if "dead" in boss and boss.dead:
		return
	var hp: int = boss.cur_hp if "cur_hp" in boss else 0
	var mx: int = boss.max_hp if "max_hp" in boss else 8
	# Boss_HPBar_udp:16-23's ShadowLonk/Ganon3 DEFAULT-ladder branch needs no
	# special case here: those two set vitals via set_vitals_default (their HP
	# is rando-immune, ShadowBoss_init2:14 / Ganon3_init2:73), so max_hp is
	# already the DEFAULT value; everyone else's max_hp is the LIVE value.
	if _hp_prev >= 0 and hp < _hp_prev:
		hpbar_timer = 8
	_hp_prev = hp
	if hpbar_timer > 0:
		hpbar_timer -= 1
	var mn := boss.get_parent()
	if mn == null or not ("player" in mn) or mn.player == null:
		return
	# Boss_HPBar_draw.gml:10-11: _X = viewXL() + HPBar_XOFF, _Y = viewYT() +
	# HPBar_YOFF -- the GM view (GmView), not the shaken Camera2D centre
	var bx := float(GmView.xl) + maxf(0.0, (480.0 - arena_w) / 2.0) + 16.0 - boss.position.x
	var by := float(GmView.yt) + 110.0 - boss.position.y
	var units := hp_bar_units(hp, mx)
	var full_col := _BAR_ORG if (hpbar_timer & 4) else _BAR_RED
	for i in 8:
		boss.draw_rect(Rect2(bx, by + i * 7 + (1 if i == 7 else 0), 8, 5),
			full_col if i < units else _BAR_WHT)


## Boss_init_2's GM-exact pair: (arena_xl − 8, arena_xr). Round 3 nudged
## them inside the view because the OLD arena scan (from the frozen boss yt)
## gave a view-wide arena; with the raw boss spawn the scan yields
## xl=160/xr=608 and the GM positions sit visibly in-frame (152-160 /
## 608-616 on the pinned camera) — the user's "one tile off" (round 4 §7).
func _spawn_gates(boss: Node) -> void:
	var mn := boss.get_parent()
	if mn == null:
		return
	hold_gates(boss)                          # nobody has called prepare_arena(): only now
	var wrld = mn.world if ("world" in mn) else null
	for gx in [arena_xl - 8, arena_xr]:
		# ArenaGateA_init2.gml: from the doorway's floor up to its lintel
		var gate_floor: int = ground_y + 24
		var door_top: int = gate_floor - 48
		if wrld != null and wrld.w > 0 and wrld.h > 0:
			gate_floor = ground_scan_up(boss, gx + 4, (((_gate_y >> 8) + 1) << 8) - 24)
			door_top = (TileWorld.find_row_solid(wrld.solid, wrld.w, wrld.h, 1, gx >> 3,
				(gate_floor >> 3) - 1, -1, 0, _gate_y >> 3) << 3) + 8
		var g: ArenaGate = _held.pop_front()
		boss.remove_child(g)
		g.setup(gx, door_top, gate_floor, wrld, boss)
		g.z_index = 49
		g.add_to_group("gates")
		g.add_to_group("spawned")
		mn.add_child(g)
		gates.append(g)
	for g in gates:
		g.trigger()


# ---- Phase 6: screen shake (g.ScreenShake_*, Surface_Step.gml:38-74) ------
## One set for the whole game, as in GM: THUNDER, boss explosions, the Ganons and
## the Smasher write timer and strengths; main steps it once per updating frame,
## in every room type and under every menu. Two gates:
##  - mod_ScreenShake (content default 1, init_mod_control_props.gml:14) — always on.
##  - ScreenShake_user_pref (user setting, default 1, g_Create.gml:247) — the
##    Options toggle `screen_shake_enabled`.
const SHAKE_CONTENT_ON := true       # mod_ScreenShake default 1
const SHAKE_FLASH_CUE := 104         # BOSS_DEATH_FLASH_CUE (state_EXPLODE_step:28)
static var screen_shake_enabled := true   # ScreenShake_user_pref (g_Create.gml:247)
static var shake_timer := 0
static var shake_sx := 0
static var shake_sy := 0
static var shake_off := Vector2i.ZERO     # g.ScreenShake_xoff / _yoff


## A strength of -1 leaves that axis as it is: some setters write one axis only.
static func set_shake(t: int, sx: int, sy: int) -> void:
	shake_timer = t
	if sx >= 0:
		shake_sx = sx
	if sy >= 0:
		shake_sy = sy


static func clear_shake() -> void:
	set_shake(0, 0, 0)


## state_EXPLODE_step.gml:25-34, every frame of a boss explosion.
static func tick_explosion_shake(explo_timer: int) -> void:
	clear_shake()
	if SHAKE_CONTENT_ON and explo_timer < (SHAKE_FLASH_CUE - 8) and (explo_timer & 1) \
			and explo_timer > 15:
		var strength := 2 + (1 if (explo_timer & 15) == 1 else 0)
		set_shake(1, strength, strength)


## Surface_Step.gml:40-73: while the user pref is on and the timer runs, count it
## and roll each axis with a strength to (irandom(strength - 1) + 1) * choose(1, -1);
## the offset of the frame the timer reaches 0 still draws. Otherwise clear all.
static func step_shake() -> void:
	if screen_shake_enabled and shake_timer > 0:
		shake_timer -= 1
		if shake_sx > 0:
			shake_off.x = (GmEngineRng.irandom(shake_sx - 1) + 1) \
				* int(GmEngineRng.choose([1, -1]))
		if shake_sy > 0:
			shake_off.y = (GmEngineRng.irandom(shake_sy - 1) + 1) \
				* int(GmEngineRng.choose([1, -1]))
	else:
		clear_shake()
		shake_off = Vector2i.ZERO


# ---- Phase 7: the boss death ceremony for the Node2D bosses ---------------
## Mirrors GameObj.boss_death_tick for the Node2D bosses (Barba/Thunderbird)
## that can't ride the GameObj path -- the same GM timeline:
##  * start_death() = Boss_update_5.gml:3-6 (a kill inside the boss update):
##    pending_death, timer 255, stun_timer EXPLODE_DELAY1 127. Each later
##    frame pumps timer-- and checks `!stun_timer` before update_EF11's
##    stun-- (Boss_update_1.gml:9-12, Boss_update_end.gml:1), so the strobe
##    runs 127 frames and state_EXPLODE starts with timer 127.
##  * Boss_update_end.gml:3-29: despawn_all_goc, _StrikeEnemy, music stop,
##    chain-kill every live gob + Spawner.
##  * state_EXPLODE_step.gml boss branch until the pumped timer hits 0, then
##    state_DROP with timer XP_RISE_DURATION 32 (:3-13): rise y -= g.counter1
##    & 1, then pay xp (state_DROP_step.gml:4-18), no key (mod_NoBossKeyDrop
##    = 1), state 0 -> destroy (GameObjectB_step.gml:30-106). The gate opens
##    on `boss.dead` = GM `!boss.state` (ArenaGateA_update.gml:47).
##  * start_explode_direct() = damage_gob.gml:15-16 from OUTSIDE the update
##    (THUNDER): state_EXPLODE timer 37, no strobe, no Boss_update_end.
const _DEATH_STROBE := 127      # EXPLODE_DELAY1 (init_vars_gob_1a.gml:5)
const DEATH_TIMER := 255        # Boss_update_5.gml:5
const _DEATH_DIRECT := 37       # explosion_DURATION1 (damage_gob.gml:15)
const _DEATH_FLASH_CUE := 104   # g_Create:1948 BOSS_DEATH_FLASH_CUE
const _XP_RISE := 32            # g_Create.gml:1925 XP_RISE_DURATION
var pending := false            # pending_death (GM state NORMAL, strobing)
var dying := 0                  # pending_death stun_timer
var exploding := 0              # the GM timer while state_EXPLODE
var dropping := false           # state_DROP
var drop_timer := 0
var drop_rise := 0              # px risen so far (set_xy y - (g.counter1 & 1))
var xp_award := 0               # the boss xp, paid at the DROP end
var death_timer := 0            # the GM timer through pending_death
var _body_shown := false        # can_draw_self: update_EF11 ran on this dying step
var _spawners_override: Array = []   # probe seam (group scans are dead under -s _init)
static var _xp_digits: Array = []


## Boss_update_5: the boss's HP hit 0 inside its own update.
func start_death() -> void:
	if not death_active():
		pending = true
		dying = _DEATH_STROBE
		death_timer = DEATH_TIMER


## Boss_update_5.gml:1-7 run by the boss update after its collisions: a
## kill that damage_gob just turned into state_EXPLODE becomes pending_death.
func boss_update_5() -> void:
	if exploding > 0 or dropping:
		exploding = 0
		dropping = false
		pending = true
		dying = _DEATH_STROBE
		death_timer = DEATH_TIMER


## damage_gob from outside the update (a pending boss is still state NORMAL,
## so a THUNDER during the strobe lands here too and cuts it short).
func start_explode_direct() -> void:
	if exploding > 0 or dropping:
		return
	pending = false
	dying = 0
	exploding = _DEATH_DIRECT


func death_active() -> bool:
	return pending or exploding > 0 or dropping


## GM `timer` of a dying boss.
func gm_timer() -> int:
	return death_timer if pending else exploding


func _dying_udp(boss: Node2D) -> void:
	_body_shown = true
	if boss.has_method("udp"):
		boss.udp()
	boss.queue_redraw()


## Drive the ceremony. Returns true while dying (the boss skips its AI). The
## boss still sets `position` + `queue_redraw()` around this.
func death_tick(boss: Node2D) -> bool:
	_body_shown = false                              # set_go_can_draw_self(false)
	if pending:
		if death_timer > 0:
			death_timer -= 1                       # the GameObjectMgr pump
		if dying > 0:
			dying -= 1                             # update_EF11 stun--
			_dying_udp(boss)
			Palette.flash(boss, Palette.flash_phase(dying))
			return true
		pending = false
		exploding = death_timer
		GameAudio.play("_StrikeEnemy")
		var mn := boss.get_parent()
		if mn != null and "music_player" in mn:
			mn.music_player.stop()
			mn._music_theme = ""
		if boss.is_inside_tree():
			for p in boss.get_tree().get_nodes_in_group("goc"):
				if is_instance_valid(p):
					p.remove_from_group("goc")
					p.remove_from_group("enemies")
					p.queue_free()                 # despawn_all_goc (:3)
			for e in boss.get_tree().get_nodes_in_group("enemies"):
				if e != boss and e is GameObj and (e as GameObj).dstate == GameObj.DState.NORMAL \
						and not (e as GameObj).is_boss:
					(e as GameObj).die_start()
		# Boss_update_end.gml:23 `with(Spawner)`: also kill every live
		# Spawner (the gob loop above misses them — they're not "enemies").
		var sps: Array = _spawners_override
		if sps.is_empty() and boss.is_inside_tree():
			sps = boss.get_tree().get_nodes_in_group("spawners")
		for sp in sps:
			if is_instance_valid(sp):
				sp.queue_free()
		_dying_udp(boss)                           # his script's update_EF11 still follows
		return true
	if dropping:
		if drop_timer > 0:
			drop_timer -= 1
		if drop_timer > 0:
			drop_rise += GameObj.gcounter1 & 1     # state_DROP_step.gml:6-9
		else:
			if xp_award > 0:
				Player.xp_pending += HardMode.award(xp_award)      # state_DROP_step.gml:12-18
			dropping = false
			if "dead" in boss:
				boss.dead = true                   # GM state 0: the gate opens
			boss.queue_free()
		boss.queue_redraw()
		return true
	if exploding > 0:
		exploding -= 1
		BossDirector.tick_explosion_shake(exploding)   # state_EXPLODE_step:28 shake
		if exploding == _DEATH_FLASH_CUE:
			GameAudio.play("_Boss_Explode")
			var mn := boss.get_parent()
			if mn != null and mn.has_method("boss_explode_flash"):
				mn.boss_explode_flash()
		if exploding >= _DEATH_FLASH_CUE:
			_dying_udp(boss)                       # state_EXPLODE_step.gml:52-53
		if exploding > 0:                   # state_EXPLODE_step.gml:3-13: no puff at 0
			# :39-46 one pooled BossExplosion GOC per even g.counter1 around
			# the GM origin (boss.gm_xy()), offsets RandomOG[1/2 + update_idx]
			var gxy: Vector2i = boss.gm_xy() if boss.has_method("gm_xy") \
				else Vector2i(int(boss.position.x), int(boss.position.y))
			var uidx: int = int(boss.get_meta("update_idx", -1)) \
				if boss.get("update_idx") == null else int(boss.get("update_idx"))
			var fd = boss.get("facing")
			Projectile.spawn_boss_explosion(boss.get_parent(), gxy.x, gxy.y, uidx,
				int(fd) if fd != null else 1)
		else:
			BossDirector.clear_shake()
			dropping = true
			drop_timer = _XP_RISE
			drop_rise = 0
		boss.queue_redraw()
		return true
	return false


## GOB_draw_rising_xp.gml (state_DROP rise frames only, state_DROP_step.gml:6-8):
## digits of xp at (drawX - n * (RisingXP_SPR_W >> 1), yt), drawX/yt given in
## the boss's LOCAL canvas space before the rise.
func draw_rising_xp(ci: CanvasItem, draw_x: float, yt_local: float) -> void:
	if not dropping or drop_timer <= 0 or xp_award <= 0:
		return
	if _xp_digits.is_empty():
		for i in 10:
			_xp_digits.append(load("res://assets/enemies/spr_Rising_XP_text_%d_0.png" % i))
	var s := str(HardMode.award(xp_award))
	var x := draw_x - s.length() * 2                 # RisingXP_SPR_W 4
	for i in s.length():
		var d: Texture2D = _xp_digits[int(s[i])]
		if d != null:
			ci.draw_texture(d, Vector2(x + i * 4, yt_local - drop_rise))


## The explosion shower is drawn by the pooled BossExplosion GOCs that
## death_tick spawns (Projectile "bossexplosion"). Returns true if the boss
## should SKIP its body draw (exploding and past the flash cue). Call from
## the boss `_draw`.
func death_draw(_boss: Node2D) -> bool:
	return dropping or (exploding > 0 and exploding < _DEATH_FLASH_CUE and not _body_shown)

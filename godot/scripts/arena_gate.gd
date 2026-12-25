class_name ArenaGate
extends Node2D
## The boss-arena gate (GM object 221 ArenaGateA, parent ArenaGate -> GOB2;
## BOSS_CHAIN_PLAN §1.3). Ported whole from ArenaGateA_init1/init2/update/
## step/draw plus the non-boss state_EXPLODE_step branch and
## GOB_draw_death_explosions.
##
## Frame order (update_GameObjectMgr.gml:9-27, the dl_gob2 pump): `if (timer)
## timer--` runs BEFORE scr_step (ArenaGateA_step). tick() is that pump slot:
## decrement first, then GameObjectB_step (NORMAL -> ArenaGateA_update,
## EXPLODE -> state_EXPLODE_step), then the ArenaGateA_step.gml:6-40 tail.
## Ladder (ArenaGateA_update.gml): OPEN -> TRIG (Boss_update_start.gml:34) ->
## CLOS (timer = (DOOR_ROWS<<1<<TIMING)+1: one 4px piece + clank on every
## timer value divisible by 8, i.e. exactly DOOR_ROWS*2 clanks) -> CLSD (8f)
## -> DONE (BossDirector reads is_done()) -> boss gone / state 0 -> DSTR (32f)
## -> tiles off, g.pc_lock = 16777215, door + death sounds, state_EXPLODE with
## timer = explosion_DURATION1 (37) -> ST_CTRL at timer <= 1 (36 frames later):
## view_lock back to the room lock, ViewCatchUp_init, pc_lock = 0 only while
## no catch-up is armed (VER 2), room music allowed, destroyed
## (mod_destroy_go_on_death = 1, init_mod_control_props.gml:132).
## Art: stacked 8x4 pieces (GATE_SPR 17 spr_arena_gate_piece_1a_WRB) under
## PIa = PI_MOB_ORG (GameObjectData_Create:69,363). HEAD_SPR 16 is defined in
## init1 but never drawn.

enum Sub { OPEN, TRIG, CLOS, CLSD, DONE, DSTR }
## GameObjectB `state` values the gate uses: 0 = gone, NORMAL, EXPLODE and
## ST_CTRL (ArenaGateA_init1.gml:4 ST_CTRL = state_DROP + 1).
enum GState { NONE, NORMAL, EXPLODE, CTRL }

const TIMING := 3                 # ArenaGateA_init1.gml:19
const GATE_SPR_H := 4             # sprite_get_height(17) (ArenaGateA_init1.gml:7)
const EXPLO_DUR := 37             # explosion_DURATION1 (init_vars_go_2a.gml:3)
const VIEW_LOCK_BOSS := 3         # g.view_lock_boss (Boss_update_start.gml:10)
## The 8x16 placement sprite 529 (GameObjectData_Create.gml:363 ->
## GameObject_create_3a.gml:2-4): sprite_index_xoff 4 / yoff 8, so drawX =
## x = xl + 4 and y = DOOR_Y + 8 (ArenaGateA_init2.gml:9).
const DRAW_XOFF := 4

var state: int = GState.NORMAL
var sub_state: int = Sub.OPEN
var timer := 0
var counter := 0                  # pieces currently shown
var door_y := 0                   # DOOR_Y (top of the gate)
var ground_y := 0                 # GROUND_Y (bottom)
var rows := 0                     # DOOR_ROWS solid tile rows
var pieces := 0                   # DOOR_ROWS << 1 visual 4px pieces
var hh := 0                       # ArenaGateA_init2.gml:8 hh = GROUND_Y - DOOR_Y
var xl := 0
var _world: TileWorld = null
var _boss_ref: WeakRef = null
## state_EXPLODE_step.gml:56-75 (non-boss) visuals, consumed by _draw.
var can_draw_self := true
var stun_timer := 0
var pal_flash := 0                # the stun value palidx was computed from (0 = none)
var explosion_can_draw_self := false
var explosion_count := 0
var explosion_sprite := 377
var explosion_yscale := 1

static var _tex_piece: Texture2D
var _pieces: Node2D = null
static var _tex_explo: Dictionary = {}


func setup(px: int, top_y: int, floor_y: int, wrld, boss: Node) -> void:
	xl = px
	door_y = top_y
	ground_y = floor_y
	rows = maxi(1, (ground_y - door_y) >> 3)
	pieces = rows << 1
	hh = ground_y - door_y
	_world = wrld
	_boss_ref = weakref(boss) if boss != null else null
	position = Vector2(xl, door_y)
	# sprite band (enemies 45-50): without this the doorway's background
	# tiles (z 0+) painted OVER the gate — the round-2 "no doors drawn" fix
	z_index = 49
	if _tex_piece == null:
		_tex_piece = load("res://assets/ui/spr_arena_gate_piece_1a_WRB_0.png")
	material = Palette.mob_material("ORG", true)   # PIa, dungeon set
	if _pieces == null:
		_pieces = Node2D.new()
		_pieces.show_behind_parent = true
		_pieces.draw.connect(_draw_pieces)
		add_child(_pieces)
	_pieces.material = material


## Boss_update_start.gml:30-34 `with (ArenaGate) sub_state = SUB_STATE_TRIG`.
func trigger() -> void:
	if sub_state != Sub.OPEN:
		return
	sub_state = Sub.TRIG


func is_done() -> bool:
	return sub_state >= Sub.DONE


func _set_solid(on: bool) -> void:
	if _world == null:
		return
	var cx := xl >> 3
	for i in rows:
		_world.set_solid_cell(cx, (door_y >> 3) + i, on)


## ArenaGateA_update.gml:47 `is_undefined(boss) || !instance_exists(boss) ||
## !boss.state`. Port bosses leave the tree (queue_free) where GM destroys
## them, and raise `dead` where GM sets state = 0 without destroying.
func _boss_gone() -> bool:
	if _boss_ref == null:
		return true
	var b = _boss_ref.get_ref()
	if b == null or not is_instance_valid(b) or b.is_queued_for_deletion():
		return true
	return "dead" in b and bool(b.dead)


## The dl_gob2 pump slot: update_GameObjectMgr.gml:20-24 then ArenaGateA_step.
func tick(player: Player) -> void:
	if state == GState.NONE:
		return
	if timer > 0:
		timer -= 1                                   # update_GameObjectMgr.gml:23
	explosion_can_draw_self = false
	match state:                                     # GameObjectB_step.gml:8-18
		GState.NORMAL:
			_update(player)
		GState.EXPLODE:
			_explode_step()
	# ArenaGateA_step.gml:6-9
	if state == GState.EXPLODE and timer <= 1:
		state = GState.CTRL
	if state == GState.CTRL:
		_release(player)
	queue_redraw()
	if _pieces != null:
		_pieces.queue_redraw()


## ArenaGateA_update.gml (whole script; update_EF11 at :1 only matters while
## stun_timer is set, which the gate never does in NORMAL).
func _update(player: Player) -> void:
	match sub_state:
		Sub.TRIG:
			if timer:
				return
			_set_solid(true)                             # :15-18
			timer = (rows << 1 << TIMING) + 1            # :19
			sub_state = Sub.CLOS
		Sub.CLOS:
			if timer:
				if not (timer & ((1 << TIMING) - 1)):   # :25-29
					counter += 1
					# aud_play_combo1(2) = _BridgeCrumble + _CursorSpellMenu
					GameAudio.play("_BridgeCrumble", self)
					GameAudio.play("_CursorSpellMenu", self)
				return
			timer = 8                                    # :32
			sub_state = Sub.CLSD
		Sub.CLSD:
			if timer:
				return
			sub_state = Sub.DONE                         # :40
		Sub.DONE:
			if timer:
				return
			if _boss_gone():                             # :47
				timer = 32
				sub_state = Sub.DSTR
		Sub.DSTR:
			if timer:
				return
			_set_solid(false)                            # :58-61
			if player != null:
				player.pc_lock = true                    # :62 g.pc_lock = 16777215
			GameAudio.play("_Open_LockedDoor", self)    # :63
			GameAudio.play("_EnemyDeath", self)         # :64
			timer = EXPLO_DUR                            # :65
			state = GState.EXPLODE                       # :66


## state_EXPLODE_step.gml:3-13 (timer 0 -> DROP never happens here: the gate
## leaves EXPLODE at timer <= 1) and :56-75, the non-boss visual branch.
func _explode_step() -> void:
	explosion_count = maxi(hh >> 4, 1)               # :56
	var c1 := timer >= 24                            # :58
	if c1:
		stun_timer = timer                           # :59-62
	# :63 update_EF11: stun_timer-- (update_EF11.gml:1-4), then palidx from
	# GO_update_pal_flash(stun_timer, 2) while it is still set (:13-16)
	if stun_timer:
		stun_timer -= 1
	pal_flash = stun_timer
	Palette.flash(_pieces, Palette.flash_phase(pal_flash))
	stun_timer = 0                                   # :64
	can_draw_self = c1                               # :65
	explosion_can_draw_self = true                   # :66
	explosion_sprite = 379 if (timer >= 8 and timer <= 23) else 377   # :67-74
	explosion_yscale = 1 if (GameObj.gcounter1 & 4) else -1          # :75 sign_


## ArenaGateA_step.gml:10-39 (ST_CTRL). The pin's `view_lock = rm | 3`
## (main._gm_view_update) is the g.view_lock_boss = 3 bit pair.
func _release(player: Player) -> void:
	GmView.view_lock &= ~VIEW_LOCK_BOSS                  # :12
	GmView.view_lock |= GmView.view_lock_rm               # :13
	if player != null:
		# :15 ViewCatchUp_init (pc.x/pc.y = the PC centre, as main passes it)
		GmView.catchup_init(player.xl + (Player.WW >> 1), player.cy())
		if GmView.catchup_state == 0:
			player.pc_lock = false                       # :27-31 (VER 2)
	# :34 Audio.can_play_mus_rm_body = 1
	var mn: Node = get_tree().current_scene if is_inside_tree() else null
	if mn != null and mn.has_method("resume_room_music"):
		mn.resume_room_music()
	state = GState.NONE                                   # :35
	queue_free()                                          # :36-39 GO_destroy_1a


## ArenaGateA_draw.gml:10-14: centre-origin (4,2) pieces at DOOR_Y + GATE_SPR_H/2 + i*H
## -> top-left (0, i*4), under the explosions and flashing on their own.
func _draw_pieces() -> void:
	if can_draw_self and _tex_piece != null:
		for i in counter:
			_pieces.draw_texture(_tex_piece, Vector2(0, i * GATE_SPR_H))


## GameObjectB_draw_1.gml:1 GOB_draw_death_explosions.
func _draw() -> void:
	if not explosion_can_draw_self:
		return
	# GOB_draw_death_explosions.gml:7-12: explosion_y = drawY - yoffset(sprite
	# 529 = 8) + 8 = DOOR_Y + 8 (local 8); each 16px band draws the
	# origin-(8,8) half-art sprite twice, xscale +1 and -1, yscale ±1.
	var t: Texture2D = _explo_tex(explosion_sprite)
	if t == null:
		return
	for i in explosion_count:
		var cy := 8 + (i << 4)
		for sx in [1, -1]:
			draw_set_transform(Vector2(DRAW_XOFF, cy), 0.0, Vector2(sx, explosion_yscale))
			draw_texture(t, Vector2(-8, -8))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


static func _explo_tex(spr: int) -> Texture2D:
	if not _tex_explo.has(spr):
		var nm := "spr_Explosion1B_0" if spr == 379 else "spr_Explosion1A_0"
		_tex_explo[spr] = load("res://assets/enemies/%s.png" % nm)
	return _tex_explo[spr]

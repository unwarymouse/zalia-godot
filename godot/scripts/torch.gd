class_name Torch
extends Node2D
## Palace torch mount (GM obj 219 TorchA; LIGHTING_DARK_ROOMS_PLAN Phase 0).
## Sources (read 2026-07-05):
##   TorchA_init1 — base sprite 562 spr_Torch_1a; flame overlay sprite 365
##                  spr_Flame1 under PI_MOB_ORG at FIRE_YOFF
##                  = −(hh_ + flame_h/2) − 1; is_lit = 0.
##   TorchA_init2 — ver 3 -> sprite 563 spr_Torch_2a; spawn "_Lit"
##                  pre-lights; BRIGHTNESS clamp 1..2.
##   TorchA_update — unlit ignition, evaluated in GM order each frame:
##                  (1) GOB_update_2 latches cs 64 (a PC projectile whose
##                  type_bits meet react_proj PRJb = 2 = BIT_FIR1: the FIRE
##                  flame, never the beam) and cs 32 (PC sword blade on the
##                  body, react_sword SWDe ver 1/3; ver 2 is 0 = inert);
##                  _C1 = cs & 64 || (cs & 32 && candle). (2) candle walk-by
##                  (method 1 only). (3) hostile fire objects 236-239 body vs
##                  body. (4) FiRoA fire ropes (FIRE_ROPE_GROUP). (5) a live
##                  Blaze (obj 48) body vs body. All tests use the torch
##                  BodyHB = row HBac 41 = (xl+1, yt−8, 6, 26)
##                  (init_body_hb_data.gml:150-155). Torch_ignite: is_lit,
##                  brightness = BRIGHTNESS, react_proj = react_sword = 0,
##                  cs &= ~96.
## Base draws under the scene BGR1 palette (PIe = PI_BGR1,
## GameObjectData_Create:73,476); the flame child carries PI_MOB_ORG.
## Rooms stay bright until lighting Phase 1 (brightness feeds the future
## rm_brightness recompute); the GM fire-sound loop is lighting Phase 2.

## Options "TORCH LIGHTING" (g.torch_lighting_method, g_Create.gml:463-464):
## 0 = STAB only, 1 = AUTO (touch or stab). Default 1; Options writes it (W4).
static var lighting_method := 1

var ver := 1
var pre_lit := false
var is_lit := false
var brightness := 0
var BRIGHTNESS := 1
var base_material: Material = null   # scene bgr1_material, set by Main
var solid: PackedInt32Array          # for the pedestal art snap
var solid_w := 0
var _art_yoff := 0                   # art bottom snapped to the support top

## Fire-sound loop keepalive after a runtime ignition (TorchA_init1.gml:11
## FireSound_DUR; armed at ignition, counted down while lit -- TorchA_update:56/61-65).
const FIRE_SOUND_DUR := 20
## TorchA_udp.gml:2 fire_xscale = sign_(g.counter1 & 4): +1 while the GLOBAL
## counter1 bit 2 is set, -1 otherwise (sign_.gml: -1 for anything not > 0).
## Latched only on lit frames (update_EF11 -> scr_udp runs in the is_lit
## branch, TorchA_update.gml:66-67); TorchA_init1.gml:10 starts it at 1.
var fire_xscale := 1
## damage_gob.gml:7 stun_timer = STUN_DURATION1 (48, init_vars_go_2a.gml:2)
## on a FIRE/BEAM hit; Torch_ignite.gml:5 zeroes it the same frame.
var stun_timer := 0
const STUN_DURATION1 := 48
var _fire_sound_tmr := 0
var _flame: Node2D = null

## GM cs bits the torch carries between frames: 32 = PC sword contact latch
## (GOB_body_collide_pc_sword.gml:65-76), 64 = PC projectile hit latch
## (GOB_body_collide_pc_proj.gml:21-29; also set by the hostile-fire scan,
## TorchA_update.gml:24). The low terrain bits stay 0: TorchA_update runs no
## terrain-collision pass, so the torch's cs & 4 is never set.
var cs := 0
## data_go_prop2 TorchA rows (GameObjectData_Create.gml:476-478, via
## combat.json): react_sword SWDe = 0xFF0000FF (ver 1/3) / 0 (ver 2),
## react_proj PRJb = 2, BodyHB HBac = 41. Loaded on first use.
var react_sword := 0
var react_proj := 0
var _hb_row: Array = []
var _combat_loaded := false

## PC projectile type bits (PCProj_init_vars.gml:11-12).
const BIT_BEM1 := 1
const BIT_FIR1 := 2
## ProjectileHostile objects 236-239 (TorchA_update.gml:22 is_ancestor_; none
## has descendants, objects.json) -> the port Projectile kinds that ARE those
## objects.
const HOSTILE_FIRE_KINDS := {
	"fireball1": "Fireball1", "fireball2": "Fireball2", "fireball2v2": "Fireball2",
	"fireball2v3": "Fireball2", "flame1": "Flame1",
	"flame2v1": "Flame2", "flame2v2": "Flame2",
}
## FiRoA (obj 217) fire ropes: FireRope.make puts every rope in this group;
## TorchA_update.gml:30-40 `with (FiRoA)` -> state NORMAL &&
## colliding_FireRope(id, BodyHB) (fire_rope.gd).
const FIRE_ROPE_GROUP := "fire_ropes"

static var _tex_base: Dictionary = {}
static var _tex_flame: Texture2D


func _ready() -> void:
	var key := "spr_Torch_2a" if ver == 3 else "spr_Torch_1a"
	if not _tex_base.has(key):
		_tex_base[key] = load("res://assets/enemies/%s_0.png" % key)
	if _tex_flame == null:
		_tex_flame = load("res://assets/enemies/spr_Flame1_0.png")
	if base_material != null:
		material = base_material
	# pedestal snap (round 4 §5): torch spawns are authored 8px into their
	# support (PalcA_006: spawn 192..208, pedestal top 200); GM renders the
	# stand ON the support — lift the ART so its base meets the solid top
	if solid_w > 0:
		var cx := int(position.x) >> 3
		var row := (int(position.y) + 15) >> 3
		var rows_total := solid.size() / solid_w
		while row < rows_total - 1 and not (solid[row * solid_w + cx] & 1):
			row += 1
		_art_yoff = clampi((row << 3) - (int(position.y) + 16), -8, 0)
	if pre_lit:
		_ignite()


## Room lighting hook (Main._apply_room_light): the torch is NOT in GM's
## always-bright families — its base darkens with the room's BGR1 palette
## (GO_pal_qual_lit has Items/Elev/Doors/Fairy/fire — not 218/219).
func set_room_light(lvl: int, dclass: int) -> void:
	if lvl >= 0:
		var m := Palette.dark_layer_material(dclass, lvl, 0, "WRBGYMKC")
		if m != null:
			material = m
	elif base_material != null:
		material = base_material
	queue_redraw()


func tick(player: Player) -> void:
	fire_xscale = 1 if (GameObj.gcounter1 & 4) != 0 else -1      # TorchA_udp.gml:2, lit or not
	if _flame != null:
		_flame.queue_redraw()
	if is_lit:
		# TorchA_update.gml:59-65 (is_lit branch): FireSound_tmr--, then
		# aud_play_fire(sign(FireSound_tmr)) — the loop is requested while the
		# DECREMENTED timer is nonzero (19 frames after the ignition frame's
		# own request). Pre-lit torches never arm the timer (TorchA_init2 sets
		# is_lit directly), so they stay silent.
		if _fire_sound_tmr > 0:
			_fire_sound_tmr -= 1
			if _fire_sound_tmr > 0:
				GameAudio.fire_request()
		# :66-67 GO_update_cam_vars; update_EF11 (stun_timer-- :1-4)
		if stun_timer > 0:
			stun_timer -= 1
		return
	if player == null:
		return
	var pc_projs: Array = []
	var hostiles: Array = []
	var gobs: Array = []
	var ropes: Array = []
	if is_inside_tree():     # detached (probes) -> drive ignition_check directly
		var tree := get_tree()
		pc_projs = tree.get_nodes_in_group("beams") + tree.get_nodes_in_group("player_flames")
		hostiles = tree.get_nodes_in_group("goc")
		gobs = tree.get_nodes_in_group("enemies")
		ropes = tree.get_nodes_in_group(FIRE_ROPE_GROUP)
	if ignition_check(player, pc_projs, hostiles, gobs, ropes):
		_ignite(true)        # TorchA_update.gml:52-57


## TorchA_update.gml:1-51 for an unlit torch: returns _C1 (true = ignite this
## frame). Split from tick so probes can pass the candidate node lists.
func ignition_check(player: Player, pc_projs: Array, hostiles: Array,
		gobs: Array, ropes: Array) -> bool:
	_load_combat()
	var hb := body_hb()
	# GOB_update_2 -> GOB_update_2a (GOB_update_2a.gml:3-4): PC projectile
	# first, then PC sword. The on-screen gates (ocsHV1/ocsHV2) are not
	# modelled: the sword and PC flame only exist near the PC.
	_collide_pc_proj(hb, pc_projs)
	_collide_pc_sword(player, hb)
	# :8 _C1 = cs & 64 || (cs & 32 && f.items & 1)
	var c1 := (cs & 64) != 0 or ((cs & 32) != 0 and (Player.items & 1) != 0)
	# :9-17 candle walk-by, method 1 only. rectInRect args are TOP-LEFT + size:
	# the probe box is exactly (pc.x − 3, pc.y − 4, 6, 6) (round-2 fix: an
	# extra −3 here treated y−4 as a centre and missed floor mounts by 1px).
	if not c1 and (Player.items & 1) != 0 and lighting_method == 1:
		var pcx := player.xl + (Player.WW >> 1)
		var pcy := player.cy()
		if hb.intersects(Rect2(pcx - 3, pcy - 4, 6, 6)):
			c1 = true
	# :18-29 hostile fire (objects 236-239) in state NORMAL, BodyHB vs BodyHB
	if not c1:
		for p in hostiles:
			if not is_instance_valid(p) or not (p is Projectile) or p.is_queued_for_deletion():
				continue
			var pr := p as Projectile
			if not HOSTILE_FIRE_KINDS.has(pr.kind) or pr._disint >= 0:
				continue                    # not 236-239 / state_EXPLODE
			if hb.intersects(hostile_fire_hb(pr)):
				cs |= 64                    # :24 other.cs |= 64
				c1 = true
				break
	# :30-40 FiRoA fire ropes
	if not c1:
		for fr in ropes:
			if not is_instance_valid(fr) or not (fr is FireRope) or fr.is_queued_for_deletion():
				continue
			var rope := fr as FireRope
			if rope.dstate == GameObj.DState.NORMAL and rope.colliding_FireRope(
					int(hb.position.x), int(hb.position.y), int(hb.size.x), int(hb.size.y)):
				c1 = true
				break
	# :41-51 a live Blaze (is_ancestor(object_index, 48) = Blaze01 only) in
	# state NORMAL, BodyHB vs BodyHB (GameObj.body_box = the GM BodyHB row)
	if not c1:
		for e in gobs:
			if not is_instance_valid(e) or not (e is EnemyBlaze) or e.is_queued_for_deletion():
				continue
			var bz := e as EnemyBlaze
			if bz.dead or bz.dstate != GameObj.DState.NORMAL:
				continue
			if hb.intersects(bz.body_box()):
				c1 = true
				break
	return c1


func _load_combat() -> void:
	if _combat_loaded:
		return
	_combat_loaded = true
	var o := CombatData.obj("TorchA", ver)
	react_sword = int(o.get("react_sword", 0))
	react_proj = int(o.get("react_proj", 0))
	_hb_row = CombatData.body_hb(int(o.get("body_hb", 0)))
	if is_lit:                      # Torch_ignite.gml:6-7 already ran
		react_sword = 0
		react_proj = 0


## The torch BodyHB (update_body_hb.gml: xl + xoff, yt + yoff, w, h); torch
## position is its TOP-LEFT (canon #2). Row 41 = (1, −8, 6, 26).
func body_hb() -> Rect2:
	_load_combat()
	return Rect2(int(position.x) + int(_hb_row[0]), int(position.y) + int(_hb_row[1]),
		int(_hb_row[2]), int(_hb_row[3]))


## A hostile fire projectile's BodyHB from its GM object's data row (all of
## 236-239 use row 48 = (2, 7, 4, 3), init_body_hb_data.gml:178-182) at the
## projectile's top-left (xl, yt).
static func hostile_fire_hb(pr: Projectile) -> Rect2:
	var o := CombatData.obj(str(HOSTILE_FIRE_KINDS[pr.kind]), 1)
	var r: Array = CombatData.body_hb(int(o.get("body_hb", 0)))
	return Rect2(pr.xl + int(r[0]), pr.yt + int(r[1]), int(r[2]), int(r[3]))


## GOB_body_collide_pc_proj.gml for the torch. collide_pc_proj.gml scans the
## PC projectile slots dl_goc2[5..0] and takes the FIRST state-NORMAL one
## overlapping the BodyHB; new projectiles fill the lowest free slot
## (spawn_pc_proj_2a.gml:38-64), so the highest slot is the newest live one.
## The port has no slot list: the newest node (highest sibling index) stands in.
func _collide_pc_proj(hb: Rect2, pc_projs: Array) -> void:
	if react_proj == 0:
		return                          # :1-4
	if stun_timer > 0:
		return                          # :5-8 (Torch_ignite zeroes it the hit frame)
	var hit: Node = null
	for q in pc_projs:
		if not is_instance_valid(q) or q.is_queued_for_deletion() \
				or not q.has_method("in_state_normal") or not q.in_state_normal():
			continue
		if not hb.intersects(q.body_rect()):
			continue
		if hit == null or q.get_index() > hit.get_index():
			hit = q
	if hit == null:
		cs &= ~64                       # :14-19
		return
	var bits := int(hit.call("type_bits")) & (BIT_BEM1 | BIT_FIR1)
	if (react_proj & bits) != 0 and (cs & 96) == 0:
		# :25-29 cs |= 64 + damage_gob(id, dl_ATTACK_DAMAGE[level_atk], 1)
		cs |= 64
		# damage_gob.gml:7 stun 48; :9 hp -= dmg against hp_idx 31 = dl_HP[31]
		# = 255 (init_data_hp.gml:32) with dmg <= 28 (dl_ATTACK_DAMAGE max):
		# never lethal, and Torch_ignite.gml:3-4 restores hp the same frame,
		# so the hp write is not tracked. :18-28 pushback_pc_and_go(id, 0):
		# _PC_AMT 0 (no PC shove), the GO shove lands on a body with no motion.
		# :33 the strike sound always plays.
		stun_timer = STUN_DURATION1
		GameAudio.play("_StrikeEnemy", self)
	# :31-37 react_proj >> 8 is 0 for PRJb: a torch never stops a projectile.
	# :38-41 the pushback lands on a body that never moves (no TorchA motion).


## GOB_body_collide_pc_sword.gml for the torch (react_sword SWDe 0xFF0000FF:
## low byte 0xFF = every stance reacts, clank byte 0, >>24 byte 0xFF = react
## WITHOUT damage). The pogo/upstab-stall PC reactions are GM's.
func _collide_pc_sword(player: Player, hb: Rect2) -> void:
	var sw: Rect2 = player.sword_box()
	if sw.size.x <= 0 or react_sword == 0:
		cs &= ~32                       # :1-6 !SwordHB_collidable || !react_sword
		return
	# :10-17 the SwordHB2 band needs the GOB's cs & 4, never set on a torch,
	# so only the blade box (collide_pc_sword) can connect
	if not hb.intersects(sw):
		cs &= ~32                       # :18-23
		return
	var atk: int = player.attack_bits()
	# :25-37 clank: (react_sword >> 8) & 0xFF is 0 for every TorchA row
	if (react_sword & atk) == 0:
		cs &= ~32                       # :38-44 no reacting stance
		return
	# :45-49 the Item (151) stun gate: TorchA is not an Item
	if not player.upstab_hits(int(position.y)):
		cs &= ~32                       # :50-55 STAB_UP && pc.yt < yt
		return
	if player.behavior == Player.Behavior.STAB_UP:
		player.upstab_stall()           # :61-64 pc.vspd = 0
	if (cs & 32) == 0:
		cs |= 32                        # :65-76
		if player.behavior == Player.Behavior.STAB_DOWN:
			player.pogo_bounce()        # PC_set_bounce
		# (react_sword >> 24) & react bits != 0 -> no damage_gob


func _ignite(with_sound := false) -> void:
	is_lit = true
	brightness = clampi(BRIGHTNESS, 1, 2)
	stun_timer = 0                      # Torch_ignite.gml:5
	# Torch_ignite.gml:6-8 — no more sword/projectile reactions, latches cleared
	react_proj = 0
	react_sword = 0
	cs &= ~96
	if with_sound:
		# TorchA_update:52-56 -- a runtime ignition plays the fire whoosh and arms the
		# loop; Torch_ignite() itself is silent (Torch_ignite.gml), so pre-lit torches
		# (with_sound == false) make no sound.
		GameAudio.fire_request()
		_fire_sound_tmr = FIRE_SOUND_DUR
	if _flame == null:
		_flame = Node2D.new()
		_flame.material = Palette.mob_material("ORG", true)  # FIRE_PI
		_flame.draw.connect(_draw_flame)
		add_child(_flame)


func _draw_flame() -> void:
	if _tex_flame == null:
		return
	var fw := _tex_flame.get_width()
	var fh := _tex_flame.get_height()
	# flame CENTRE sits at (body centre x, −flame_h/2 − 1): FIRE_YOFF =
	# −(hh_ + fh/2) − 1 from the 8×16 body's centre (TorchA_init1); rides
	# the pedestal art snap. TorchA_draw.gml:8 draws at fire_xscale (the
	# global-counter flip latched in tick), mirrored around that centre.
	var centre := Vector2(4, -(fh >> 1) - 1 + _art_yoff)
	_flame.draw_set_transform(centre, 0.0, Vector2(fire_xscale, 1))
	_flame.draw_texture(_tex_flame, Vector2(-(fw >> 1), -(fh >> 1)))
	_flame.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw() -> void:
	var base: Texture2D = _tex_base.get("spr_Torch_2a" if ver == 3 else "spr_Torch_1a")
	if base != null:
		# centre on the 8×16 body horizontally; vertically the art bottom
		# meets the support top (_art_yoff, round 4 §5)
		draw_texture(base, Vector2(4 - (base.get_width() >> 1),
			8 - (base.get_height() >> 1) + _art_yoff))

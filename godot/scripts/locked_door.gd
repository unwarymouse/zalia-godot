class_name LockedDoor
extends GameObj
## Locked door (obj 198 LoDoA). LockedDoor_init2 puts it on the floor whatever its row says:
## its TOP is GROUND_Y - 48. It is no wall: it shoves Link back like an enemy's touch, on the
## frames its update slot may touch him, and enemies and shots pass. Palette PI_MOB_ORG; art =
## 8x16 thirds: spr_Locked_Door1A at both ends, the face between them.
## Ver 1 opens with the Magical Key (no consume) or one key of the current dungeon, ver 2 from
## the side its button is on, ver 3 when its owner writes counter = -1.

const MAGIC_KEY := 0x400000    # f.items bit 22 (probe_palace uses this)
const DOOR_H := 48
const SWITCH_XOFF := 12        # LockedDoor_init2:10 SWITCH_XOFF
const YOFF := 16               # LockedDoor_init2:7 YOFF (button y within the body)

var ww := 8
var hh := 16                  # GM's own size: the top third
var opened := false
## LockedDoor_update.gml:2-33 open ceremony: 18 counted frames, a Link who touched it under
## g.pc_lock = 16777215 with hspd/vspd zeroed (:103-107); then the spark, pc_lock 0, and gone.
var counter := 0
var udp_open := YOFF           # openYOff (LockedDoor_udp.gml), before this step's count
var ver := 1                   # LockedDoor_udp: 1 = keyed (keyhole mid), 2/3 = plain
## GM ver 2 (LockedDoor_init2:24-43): the "switch door". `switch_side` (from the
## `_SideN` spawn extra, &3) names which side(s) you may press it from — 1 = the
## button is on the RIGHT (open from the right), 2 = LEFT, 3 = either. No key: it
## opens on contact from the allowed side while grounded (LockedDoor_update:86).
var switch_side := 0
# respawn_type (from the `_RespawnNN` extra): 0 = permanent openedLocks latch,
# 1 = per-area Spawn_Permission only (re-closes on a fresh area visit).
var scene_key := ""            # for persistence
var guard_room := ""           # Hard: shut as long as the guard of this room lives (ItemGuard)
var spawn_i := -1

# LockedDoor_init2/udp/draw: SPR_2A = Locked_Door1A is the TOP+BOTTOM pair;
# the MIDDLE is Locked_Door1B (keyhole, ver 1) or Locked_Door_2a (ver 2/3).
# The ver-2 switch buttons (SPR_3A = 714 = spr_Locked_Door_2b) draw on the
# switch_side side(s) while closed (LockedDoor_draw:9-19).
static var _tex_end: Texture2D
static var _tex_key: Texture2D
static var _tex_plain: Texture2D
static var _tex_switch: Texture2D


func _init() -> void:
	respawn_type = 0


## LockedDoor_init2:19-43: scan the spawn's `_Data` extras for `_SideN` (button
## side gate) and `_RespawnNN` (respawn type), str_hex of the trailing digits.
func apply_extras(extras) -> void:
	if extras == null:
		return
	for e in extras:
		var s := str(e)
		var p := s.find("_Side")
		if p >= 0:
			switch_side = _hex(s.substr(p + 5)) & 3     # str_hex(...) & 3
		p = s.find("_Respawn")
		if p >= 0:
			respawn_type = _hex(s.substr(p + 8))


static func _hex(s: String) -> int:
	return s.hex_to_int() if s != "" else 0


func place_px(px: int, py: int) -> void:
	xl = px
	# GM ground-snap via get_ground_y semantics [V]: a leading solid run is
	# SKIPPED (in-solid -> open resets the search), then the next solid's
	# top is the floor. Doors are often authored INSIDE the wall above
	# their gap (PalcA_041: row 15 solid, gap 21-26, floor 27 — §6.16).
	var cx := px >> 3
	var row := py >> 3
	var rows_total := (solid.size() / solid_w) if solid_w > 0 else 0
	while row < rows_total - 1 and (solid[row * solid_w + cx] & 1):
		row += 1                                   # exit the starting wall
	while row < rows_total - 1 and not (solid[row * solid_w + cx] & 1):
		row += 1                                   # fall to the floor
	yt = (row << 3) - DOOR_H
	position = Vector2(xl, yt)
	if _tex_end == null:
		_tex_end = load("res://assets/enemies/spr_Locked_Door1A_0.png")
		_tex_key = load("res://assets/enemies/spr_Locked_Door1B_0.png")
		_tex_plain = load("res://assets/enemies/spr_Locked_Door_2a_0.png")
		_tex_switch = load("res://assets/enemies/spr_Locked_Door_2b_0.png")  # SPR_3A=714
	var respawn := respawn_type            # the extras count last (LockedDoor_init2.gml:18-38)
	set_combat("LoDoA", ver)
	respawn_type = respawn
	material = Palette.mob_material("ORG", GameObj.dungeon_scene)  # PI_MOB_ORG


## LockedDoor_update.gml.
func tick(player: Player) -> void:
	if opened:
		return
	udp_open = YOFF - maxi(counter, 0)     # :1 GOB_update_2: update_EF11, then the touch
	queue_redraw()
	var touch := player != null and touches_pc(player, body_box())
	if ItemGuard.shut(self, player, touch):
		return
	if counter > 0:                        # -1 is no "true" in GML
		counter += 1
		if counter >= 18:                  # :5 — ceremony complete
			opened = true                  # state = 0: the door vanishes
			# open spark (LockedDoor_update:7-14): GOC 229 spawned straight in
			# state_EXPLODE at counter 240 at (xl, yt+16-3)
			var mn := get_parent()
			if mn != null:
				var sp := Projectile.spark(xl, yt + 16 - 3)
				sp.z_index = 47
				sp.add_to_group("enemies")   # rides the enemy pump for ticks
				sp.add_to_group("spawned")
				mn.add_child(sp)
			# :15 g.pc_lock = 0 UNCONDITIONALLY -- also the lock an owner set
			# (NPC_D_update.gml:84 pays and locks; the door frees the PC here)
			if player != null:
				player.pc_lock = false
		queue_redraw()
		return
	if touch:
		if not pc_is_fairy():              # :38-41 pushback_pc_and_go
			player.control1_timer = 24
			player.pushback(xl + 4, 4)
	elif ver != 3:
		return
	match ver:
		1:
			if not Player.use_key():       # the magic key opens w/o consuming (:60)
				return
		2:
			if not _switch_ok(player):
				return
		3:
			if counter != -1:
				return
	counter = 1
	if touch:                              # :103-107
		player.hspd = 0
		player.vspd = 0
		player.pc_lock = true
	# :109-123: respawn_type 0 stays open for good (f.dm_openedLocks), 1 (_Respawn01,
	# MazIs_144) writes only a per-area Spawn_Permission: closed again on a fresh visit
	if spawn_i >= 0 and respawn_type == 0:
		SaveGame.mark_consumed(scene_key, spawn_i)
	GameAudio.play("_Open_LockedDoor", self)   # :124


## pc_is_fairy.gml: !pc_is_cucco() && g.spells_active & 8, with
## pc_is_cucco.gml = g.mod_PC_CUCCO_1 && spells_active & 8 -- so false
## whenever mod_PC_CUCCO_1 is on (the shipped value, Player.MOD_PC_CUCCO_1).
static func pc_is_fairy() -> bool:
	var bit8 := (Player.spells_active & 8) != 0
	return bit8 and not (Player.MOD_PC_CUCCO_1 and bit8)


## LockedDoor_update:86 (ver 2): Link stands on the floor on the button's side (3 = either;
## 1 = right of the door; 2 = left of it).
func _switch_ok(player: Player) -> bool:
	var pc_cx := player.xl + (Player.WW >> 1)
	return (player.cs & 4) != 0 and (switch_side == 3
		or (switch_side == 1 and xl + 4 < pc_cx) or (switch_side == 2 and xl + 4 >= pc_cx))


func _draw() -> void:
	if opened or _tex_end == null:
		return                               # counter >= 18: state 0, door gone
	# GM LockedDoor_draw:5-7 + _udp:15-19: the two SPR_2A end-halves draw at
	# drawY ∓ openYOff with the face (keyhole on ver 1) static between them,
	# face drawn LAST (on top). openYOff = YOFF(16) − counter, so the open
	# ceremony slides the halves INTO the middle over the 18 frames — a
	# converge-and-pop, not a rise.
	draw_texture(_tex_end, Vector2(0, 16 - udp_open))     # top half
	draw_texture(_tex_end, Vector2(0, 16 + udp_open))     # bottom half
	draw_texture(_tex_key if ver == 1 and not ItemGuard.holds(guard_room) else _tex_plain, Vector2(0, 16))
	# ver-2 switch buttons (LockedDoor_draw:9-19): SPR_3A on the switch_side
	# side(s), ±SWITCH_XOFF from the door centre, at +YOFF; GM hides them once
	# the ceremony starts (`counter < 2`).
	if ver == 2 and switch_side != 0 and counter < 2 and _tex_switch != null:
		if switch_side & 1:
			draw_texture(_tex_switch, Vector2(SWITCH_XOFF, YOFF))    # right
		if switch_side & 2:
			draw_texture(_tex_switch, Vector2(-SWITCH_XOFF, YOFF))   # left

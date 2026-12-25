class_name FallingBlock
extends GameObj
## GM obj 203 FallingBlock — the masonry block Spawner_FallingBlock rains from
## just above the camera (FallingBlock_init2/update/udp). It falls under gravity
## (vspd_grav 2); touching Link's body damages him and starts a 17-frame
## break-crumble — THE HEAD CLUNK (update:29-37 cs&16 → enemy_collide_pc_body); so does his
## sword, without harm (cs&32: react_sword 0xFF0000FF takes every stance, no hit points).
## Landing (cs&4) converts it into a 2×2 solid, strike-breakable (code 160)
## block through TileWorld.write_tile, so blocks PILE UP and can be re-smashed
## (update:42-58).

const VSPD_GRAV := 2
const BREAK_DUR := 17                    # counter 1..16 sink, despawn at 17
const LAND_BG := "ts_Man_made_1a_WRB"    # GM background 7 (block masonry art)
const LAND_TSRC := [0x90, 0x91, 0x92, 0x93]   # "90919293" (atlas row 9 cols 0-3)

# dg_CS_OFF 16x16 (row 2) — the block is a 16px body, needs ground (cs&4).
const OFF_16 := {
	"top": [Vector2i(5, 0), Vector2i(11, 0)], "btm": [Vector2i(5, 16), Vector2i(11, 16)],
	"rgt": [Vector2i(13, 4), Vector2i(13, 12)], "lft": [Vector2i(3, 4), Vector2i(3, 12)],
}

var ww := 16
var hh := 16
var counter := 0            # 0 falling; 1..16 break-fall; despawns at 17
var dead := false
var world_ref: TileWorld    # for the landing tile write
var _tex: Array = []        # [552 fall, 553 crack, 554 debris]


## `area_atk` = the PalcG runtime override, or <= 0 for the data-grid base.
## Base tier = combat.json FaBlA 01 atk_lvl = 1 (GameObjectData_Create
## data_go_prop2 line 370; row recovered by extractor-v2);
## FallingBlock_init2.gml:17 overrides to $03 in PalcG at RUNTIME (an area
## switch, not data), so the spawner passes that override through.
static func make(bgr1_mat: Material, area_atk := 0) -> FallingBlock:
	var b := FallingBlock.new()
	b.attack_level = area_atk if area_atk > 0 \
		else int(CombatData.obj("FaBlA", 1).get("atk_lvl", 1))
	b.cs_top = OFF_16.top
	b.cs_btm = OFF_16.btm
	b.cs_rgt = OFF_16.rgt
	b.cs_lft = OFF_16.lft
	b.oneway_uses_vsub = true
	b.set_combat("FaBlA", 1)
	if area_atk > 0:
		b.attack_level = area_atk
	b.ogr = 2
	b.vspd_grav = VSPD_GRAV
	b.vspd = 16                          # spawner: 1 px/f initial fall
	b.death_body_size = Vector2i(16, 16)
	b.z_index = RenderLayers.GOB2
	if bgr1_mat != null:
		b.material = bgr1_mat            # sprite is palette-indexed (PI_BGR1)
	b._tex = [
		load("res://assets/enemies/spr_Block_01a_0.png"),
		load("res://assets/enemies/spr_Block_01b_0.png"),
		load("res://assets/enemies/spr_Block_01c_0.png"),
	]
	return b


func place_px(px: int, py: int) -> void:
	xl = px
	yt = py
	position = Vector2(xl, yt)


func tick(player: Player) -> void:
	if dead:
		return
	# break-fall (FallingBlock_update:2-15): sink 1 px/f, despawn at 17
	if counter != 0:
		yt += 1
		counter += 1
		if counter >= BREAK_DUR:
			dead = true
			queue_free()
			return
		position = Vector2(xl, yt)
		queue_redraw()
		return

	_update_y()                          # updateY: vspd 4.4 + gravity
	update_cs_base(1)

	# FallingBlock_update.gml:18: despawn at yt >= cam_yb_max() + 24
	if yt >= GmView.cam_yb_max() + 24:
		dead = true
		queue_free()
		return

	if player != null and not player.dead_flag:
		var hit := resolve_sword_hit(player, body_box())
		if hit == CLANKED:                   # no update_EF11: the picture stays where it was
			return
		var touch: bool = touches_pc(player, body_box(), true)
		if touch:
			player.take_damage_from(xl + (ww >> 1), false, attack_level, -1, self)
		if touch or hit != 0:
			GameAudio.play("_BlockBreak")
			counter = 1

	# landing (cs&4) → become a 2×2 solid, re-breakable masonry block
	if cs & 4:
		_land()
		return

	position = Vector2(xl, yt)
	queue_redraw()


## updateY: apply the 4.4 vspd, then add gravity with the sign clamp
## (grav > 0 keeps a positive vspd from wrapping negative).
func _update_y() -> void:
	if vspd == 0:
		vspd = (vspd + VSPD_GRAV) & 255
		return
	step_y_44()
	var prev := vspd
	vspd = (vspd + VSPD_GRAV) & 255
	if prev < 128:
		vspd = clampi(vspd, 0, 127)


## FallingBlock_update:44-57 — write the 2×2 masonry block into the world:
## solid + break-code-160 (re-smashable) + the ts_Man_made_1a_WRB art.
func _land() -> void:
	if world_ref != null and is_instance_valid(world_ref):
		var clm := xl >> 3
		var row := yt >> 3
		for i in 4:
			var px := (clm + (i & 1)) << 3
			var py := (row + (1 if i > 1 else 0)) << 3
			world_ref.write_tile(px, py, LAND_BG, LAND_TSRC[i], 1, 160)
	GameAudio.play("_BridgeCrumble")
	dead = true
	queue_free()


func _draw() -> void:
	if _tex.is_empty():
		return
	# FallingBlock_udp: 552 falling, 553 counter<8 (cracking), 554 after (debris)
	var t: Texture2D
	if counter == 0:
		t = _tex[0]
	elif counter < 8:
		t = _tex[1]
	else:
		t = _tex[2]
	if t != null:
		draw_texture(t, Vector2.ZERO)

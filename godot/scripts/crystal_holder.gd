class_name CrystalHolder
extends Node2D
## CrHoA (obj 200), the palace statue's crystal: CrystalHolder_init2.gml, _update.gml and
## _udp.gml. Link standing in its column places the palace's crystal (f.crystals): he is
## held still, it rises from his height into the socket, the fanfare plays, HP and MP run
## full, and his XP fills up to the next level. Nothing is saved here.

enum St { DONE, IDLE, RISING, FANFARE, REFILL }      # GM `counter` 0..4

const WW := 8                # spr_Crystal_1a
const HH := 16
const FLASH_DUR := 98        # init2:7
const FANFARE_PAD := 8       # init2:32
## dl_COLOR_ID (init2:9-13): C_VLT3, C_WHT1, C_GRN2, C_RED3 (p_init.gml:50-93)
const MIDTONES := ["#2038EC", "#FCFCFC", "#4CDC48", "#D82800"]

var xl := 0
var yt := 0                  # the socket
var state: int = St.IDLE
var crystal_y := 0           # the crystal's yt
var can_draw_crystal := false      # canDrawCrystal: set by its first step up
var udp_y := -1              # CrystalHolder_udp.gml: drawY, -1 = nothing to see
var flash_timer := 0
var fanfare_failsafe := 0
var dungeon := 0             # DUNGEON_NUM (init2:3)
var update_idx := 0
var solid: PackedInt32Array
var solid_w := 0
var solid_h := 0

static var _tex: Texture2D


func place_px(px: int, py: int) -> void:
	xl = px
	# init2:18-21: 78 above the floor of its page
	var page := (((py >> 8) + 1) << 8) - 24
	yt = GameObj.get_ground_y(solid, solid_w, solid_h, xl + (WW >> 1), page, -1, page) - 78
	crystal_y = yt
	can_draw_crystal = false
	udp_y = -1
	position = Vector2(xl, yt)
	if _tex == null:
		_tex = load("res://assets/items/spr_Crystal_1a_0.png")
	material = Palette.mob_material("ORG", true)
	var fan := GameAudio.resolve_stream("_PlaceCrystal")
	fanfare_failsafe = (RandoGen._gm_round(fan.get_length() * 60.0) if fan != null else 0) \
		+ FANFARE_PAD
	state = St.DONE if dungeon > 0 and Player.crystals & (1 << (dungeon - 1)) else St.IDLE


func tick(player: Player) -> void:
	Palette.flash(self, GameObj.gcounter1 & 3)          # udp:7
	udp_y = crystal_y if can_draw_crystal or state == St.DONE else -1      # udp:1-6
	queue_redraw()
	if state == St.DONE:
		return
	if flash_timer > 0:
		flash_timer -= 1
		_set_midtone(flash_timer)
	if player == null:
		return
	match state:
		St.IDLE:
			if _touched(player):
				player.pc_lock = true
				player.behavior = Player.Behavior.IDLE
				crystal_y = player.yt
				Player.crystals |= 1 << (dungeon - 1)
				GameAudio.play("_Sword_Beam", self)
				var mn := _main()
				if mn != null and "music_player" in mn:   # audio_group_stop_all(1)
					mn.music_player.stop()
					mn._music_theme = ""
				state = St.RISING
		St.RISING:
			crystal_y -= 1
			can_draw_crystal = true
			if crystal_y <= yt:
				crystal_y = yt
				flash_timer = FLASH_DUR
				player.hspd = 0
				GameAudio.play("_StrikeSolid", self)
				GameAudio.play("_PlaceCrystal", self)
				state = St.FANFARE
		St.FANFARE:
			if fanfare_failsafe > 0:
				fanfare_failsafe -= 1
			if fanfare_failsafe == 0 or not _fanfare_playing():
				Player.restore_timer_mp = Player.MP_MAX
				Player.restore_timer_hp = Player.HP_MAX
				state = St.REFILL
		St.REFILL:
			if Player.restore_timer_mp == 0 and Player.restore_timer_hp == 0:
				player.pc_lock = false
				if not HardMode.on():
					Player.xp_pending = Player.xp_next - Player.xp
				var mn := _main()
				if mn != null and mn.has_method("resume_room_music"):
					mn.resume_room_music()
				state = St.DONE


## update:22-30: wholly in view, then GOB_body_collide_pc_body_1a.gml with Link grounded.
## BodyHB row 21 of dg_BODY_HB: 3 wide, 113 high.
func _touched(player: Player) -> bool:
	if player.ogr != 0 or player.dead_flag or dungeon <= 0 \
			or GmView.ocs(xl + (WW >> 1), yt + (HH >> 1), WW, HH) != 0 \
			or not SpinTrap.can_collide_this_frame(update_idx) \
			or GmView.ocs(player.xl + (Player.WW >> 1), player.cy(),
				Player.WW, player.hh()) & 4:
		return false
	return Rect2(xl + 3, yt + 3, 3, 113).intersects(player.body_box())


## update:6-18: the R colour of the room's PI_BGR2 palette runs through four others.
var _midtone_mats: Dictionary = {}


func _set_midtone(t: int) -> void:
	var mn := _main()
	var room = mn.get("current") if mn != null else null
	if room == null or GameObj.room_dark_level >= 0:
		return
	if t <= 0:
		for l in _midtone_mats:
			if is_instance_valid(l):
				l.material = _midtone_mats[l]
		_midtone_mats.clear()
		return
	var base := str(Palette._config().base_order)
	for l in room.get_children():
		if not (l is CanvasItem) or int(l.get_meta("pal_pi", -1)) != 1 \
				or not (l.material is ShaderMaterial):
			continue
		if not _midtone_mats.has(l):
			# not duplicate(): without a renderer it drops the shader parameters
			var was: ShaderMaterial = l.material
			var own := ShaderMaterial.new()
			own.shader = was.shader
			own.set_shader_parameter("c_from", was.get_shader_parameter("c_from"))
			_midtone_mats[l] = was
			l.material = own
		var order := str(l.get_meta("pal_order", base))
		var to: PackedColorArray = _midtone_mats[l].get_shader_parameter("c_to").duplicate()
		for k in to.size():
			if (order[k] if k < order.length() else base[k]) == "R":
				to[k] = Color(MIDTONES[t & 3])
		l.material.set_shader_parameter("c_to", to)


func _main() -> Node:
	return get_tree().current_scene if is_inside_tree() else null


## audio_is_playing(Fanfare_MUSIC). _PlaceCrystal is a mus_* jingle, which plays on
## Main's music player (`jingle_active` until it finishes). Off-tree (probes) no
## audio plays, so GM's `!audio_is_playing` is true.
func _fanfare_playing() -> bool:
	var mn := _main()
	if mn != null and GameAudio.is_jingle("_PlaceCrystal") and "jingle_active" in mn:
		return bool(mn.get("jingle_active"))
	return false


func _draw() -> void:
	if _tex != null and udp_y >= 0:
		draw_texture(_tex, Vector2(0, udp_y - yt))

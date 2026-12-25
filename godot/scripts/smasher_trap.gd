class_name SmasherTrap
extends GameObj
## GM SmasherTrap01 (obj 227, SmasherTrap01_update / _update_ATTACK / init1-3): a
## wall crusher. It sits camouflaged until the PC's grounded feet enter its trigger
## box, then runs IDLE -> DELAY -> TELL -> ATTACK -> DONE. ATTACK is a cubic-ease
## slam along ONE axis: progress = min(1, time/ACCEL_TIME), speed = speed_MAX *
## progress^3, and the head advances floor(speed) px/frame until it hits a solid (or
## another trap), which plays the impact combo, a screen shake, and ends in DONE.
## Crushing the PC against a solid deals full-heart (lethal) damage.
##
## Config comes entirely from the spawn extras (the data x,y are 0,0):
##   _Speed, _Delay (DELAY_timer), _Trigger_Type/_Position/_Size, and _Trap_Data —
## 10 packed 4-hex fields: ww, hh, x head start (x,y), x head end (x,y),
## y head start (x,y), y head end (x,y) (SmasherTrap01_init2:151-179 + init3).
##
## Ver 2 (SmasherTrap01_init2 case 2) rebuilds the FGWALL tile source into
## Wall_dg_tsrc so the crusher looks like a moving slab of the wall it emerges
## from: it samples the FGWALL layer's tiles across the trap body (wrapping the
## off-room columns/rows back inside via the COUNT1 fold) and draws THOSE tiles
## at the moving position instead of the Block06 sprite, with the wall's palette
## material. Ported here (_build_wall_camo).
##
## The whole body is a solid object (GameObj.solid_insts), idle or not; who stands on it is
## carried by its step (SmasherTrap01_update.gml:46). A sideways slam pushes Link along and
## hurts him once his far side meets something solid; a vertical one hurts him when his head
## meets it while he stands, or his feet meet it under a ceiling.
##
## A slam arms the shared screen shake (SmasherTrap01_update_ATTACK:214-227):
## $10 frames, strength 1 on the slam axis. BossDirector.step_shake runs it.
##
## Still skipped: the SmasherTrapManager coordinator — port traps self-trigger.

const SPEED_MAX := 3             # SmasherTrap01_init1:69 attack_*_speed_MAX
const ACCEL_TIME := 60.0         # ROOM_SPEED_BASE * 1.0 (init1:70)
const TELL_DUR := 0x30           # init1:53 — 48
const TRIG_OFFSET := -2          # init1:34 Trigger_OFFSET1

enum Sub { IDLE, DELAY, TELL, ATTACK, DONE }

var ver := 1                     # ver 2 = FGWALL tile-camouflage (init2 case 2)
var ww := 32                     # Block06 default; _Trap_Data W/H may override
var hh := 32
var sub_state: int = Sub.IDLE
var delay_timer := 0
var tell_timer := TELL_DUR
var trigger_state := 0
var trigger_type := 1
var trigger_xl := -1
var trigger_yt := -1
var trigger_hb_w := 0x20
var trigger_hb_h := 0x10

var attack_x_direction := 0
var attack_y_direction := 0
var attack_x_head_x := 0
var attack_y_head_y := 0
var attack_x_time := 0
var attack_y_time := 0
var spawn_xl := 0
var spawn_yt := 0

var _tex: Texture2D
var bgr_material: Material = null

# ver-2 wall camouflage: [local_pos(Vector2i), texture, atlas_region] per body cell
var _wall_cells: Array = []
var _wall_cut: Array[Vector2i] = []
const WALL_DEFAULT_TEX := "res://assets/tilesets/ts_Man_made_4a_WRB.png"   # loaded when it is needed: before that a mod may bring its own
var _wall_tried := false

var _x_step := 0                 # this frame's head move
var _y_step := 0
var _shake := Vector2i.ZERO      # SmasherTrap01_udp draw_xoff / draw_yoff
# type-2 trigger: the plate is cut out of its tile layer and drawn 2 px higher until pressed
var trigger_depth := 0
var _row_depth := false          # a `_Depth` option beats the wall's
var _plate: TileMapLayer = null

# slam screen shake (g.ScreenShake_*, SmasherTrap01_update_ATTACK:214-227):
# timer $10, strength 1 on the slam axis; consumed as a +-1 whole-frame offset
# per axis while the timer runs (Surface_Step:44-51)
const SHAKE_TIMER := 0x10        # update_ATTACK:217


static func make(s: Dictionary) -> SmasherTrap:
	var t := SmasherTrap.new()
	t.z_index = RenderLayers.GOB2
	t._row_depth = s.has("depth")
	t.ver = int(s.get("ver", 1))
	var trap_data := ""
	for e in s.get("extras", []):
		var es := str(e)
		if es.begins_with("_Delay"):
			t.delay_timer = _hx(es.substr(6))
		elif es.begins_with("_Trap_Data"):
			trap_data = es.substr(10)
		elif es.begins_with("_Trigger_Type"):
			t.trigger_type = _hx(es.substr(13))
		elif es.begins_with("_Trigger_Position"):
			var v := es.substr(17)
			t.trigger_xl = _hx(v.substr(0, 4))
			t.trigger_yt = _hx(v.substr(4, 4))
		elif es.begins_with("_Trigger_Size"):
			var v2 := es.substr(13)
			t.trigger_hb_w = _hx(v2.substr(0, 4))
			t.trigger_hb_h = _hx(v2.substr(4, 4))
		elif es.begins_with("_Trigger_Depth"):
			t.trigger_depth = int(es.substr(14))
	# --- _Trap_Data: 10 packed 4-hex fields (init2:151-179) ---
	if trap_data.length() >= 40:
		var f: Array = []
		for i in 10:
			f.append(_hx(trap_data.substr(i * 4, 4)))
		if f[0] != 0:
			t.ww = f[0]
		if f[1] != 0:
			t.hh = f[1]
		var xs := Vector2i(f[2], f[3])   # x-attack head start
		var xe := Vector2i(f[4], f[5])   # x-attack head end
		var ys := Vector2i(f[6], f[7])   # y-attack head start
		var ye := Vector2i(f[8], f[9])   # y-attack head end
		# init3: pick the moving axis; sign_(end>start) = +1 / -1
		if xe.x != xs.x:
			t.attack_x_direction = 1 if xe.x > xs.x else -1
			t.attack_x_head_x = xs.x
		if ye.y != ys.y:
			t.attack_y_direction = 1 if ye.y > ys.y else -1
			t.attack_y_head_y = ys.y
		var ww_ := t.ww >> 1
		var hh_ := t.hh >> 1
		if t.attack_x_direction != 0:
			t.spawn_xl = (xs.x + (ww_ * -t.attack_x_direction)) - ww_
			t.spawn_yt = xs.y - hh_
		else:
			t.spawn_xl = ys.x - ww_
			t.spawn_yt = (ys.y + (hh_ * -t.attack_y_direction)) - hh_
	# default trigger box (type 1): 32x16 at (Trigger_xl, Trigger_yt-2)
	if t.trigger_type != 2:
		t.trigger_hb_w = 0x20
		t.trigger_hb_h = 0x10
	t._tex = load("res://assets/enemies/spr_Block06_0.png")
	return t


static func _hx(s: String) -> int:
	if s == "":
		return 0
	return ("0x" + s).hex_to_int()


func place_px(_px: int, _py: int) -> void:
	# the data (x,y) are 0,0 — the real spawn comes from _Trap_Data (init2:529)
	xl = spawn_xl
	yt = spawn_yt
	position = Vector2(xl, yt)
	add_to_solid_insts(1)              # no body row: its box comes with the first update


func _ready() -> void:
	if bgr_material != null:
		material = bgr_material


func body_box() -> Rect2:
	return Rect2(xl, yt, ww, hh)


## SmasherTrap01_update
func tick(player: Player) -> void:
	if not _wall_tried:
		_wall_tried = true
		if ver == 2:
			_build_wall_camo()
		if trigger_type == 2:
			_build_plate()
	var x_prev := xl
	var y_prev := yt
	hspd = 0
	vspd = 0
	match sub_state:
		Sub.IDLE:
			_tick_idle(player)
		Sub.DELAY:
			if delay_timer > 0:
				delay_timer -= 1
			else:
				sub_state = Sub.TELL
		Sub.TELL:
			if tell_timer > 0:
				tell_timer -= 1
			else:
				sub_state = Sub.ATTACK
		Sub.ATTACK:
			if not _tick_attack(player):
				return
	solid_box = Rect2i(xl, yt, ww, hh)
	carry_riders(xl - x_prev, yt - y_prev, player)
	# SmasherTrap01_udp: it shivers along its way before it goes
	_shake = Vector2i.ZERO
	if sub_state == Sub.TELL and tell_timer & 3 == 0:
		var d := 1 if tell_timer & 8 else -1
		_shake = Vector2i(d if attack_x_direction != 0 else 0, d if attack_y_direction != 0 else 0)
	position = Vector2(xl, yt)
	queue_redraw()


func _tick_idle(player: Player) -> void:
	if trigger_state != 0 or trigger_xl < 0 or trigger_yt < 0:
		return
	if player == null or player.ogr != 0:      # !global.pc.ogr — must be grounded
		return
	# PC's grounded feet inside the trigger box (SmasherTrap01_update:26)
	var b0 := player.cs_btm[0] as Vector2i
	var b1 := player.cs_btm[1] as Vector2i
	var feet := Rect2(player.xl + b0.x, player.yt + b0.y - trigger_hb_h, b1.x - b0.x, trigger_hb_h)
	var trig := Rect2(trigger_xl, trigger_yt + TRIG_OFFSET, trigger_hb_w, trigger_hb_h)
	if feet.intersects(trig):
		trigger_state = 1
		if is_instance_valid(_plate):
			_plate.position = Vector2.ZERO
		if trigger_type == 2:
			GameAudio.play("_BridgeCrumble", self)          # aud_play_combo1(19)
			GameAudio.play("_Boomerang", self)
		sub_state = Sub.DELAY


## SmasherTrap01_update_ATTACK. False once it has left the room.
func _tick_attack(player: Player) -> bool:
	var hit := false
	_x_step = 0
	_y_step = 0
	if attack_x_direction != 0:
		var dir := attack_x_direction
		var prev := attack_x_head_x
		attack_x_head_x += _pace(attack_x_time) * dir
		attack_x_time += 1
		xl = attack_x_head_x - (ww if dir > 0 else 0)
		var moved := absi(attack_x_head_x - prev)
		if moved != 0:
			for i in maxi(2, moved >> 3):
				var x := clampi(prev + (i << 3) * dir, mini(prev, attack_x_head_x), maxi(prev, attack_x_head_x))
				if _wall_at(x + dir, yt, 0, 8, hh >> 3):
					xl = (((x - (ww >> 1) * dir) >> 3) << 3) - (ww >> 1)
					hit = true
					break
			var o := _trap_at(Rect2(attack_x_head_x + dir, yt, moved, hh)) if not hit else null
			if o != null:
				xl = o.xl + (o.ww >> 1) - ((o.ww >> 1) + (ww >> 1)) * dir - (ww >> 1)
				hit = true
		attack_x_head_x = xl + (ww >> 1) + (ww >> 1) * dir
		_x_step = attack_x_head_x - prev
		hspd = ((absi(_x_step) << 4) * dir) & 255
	if attack_y_direction != 0:
		var dir := attack_y_direction
		var prev := attack_y_head_y
		attack_y_head_y += _pace(attack_y_time) * dir
		attack_y_time += 1
		yt = attack_y_head_y - (hh if dir > 0 else 0)
		var moved := absi(attack_y_head_y - prev)
		if moved != 0 and not hit:
			for i in maxi(2, moved >> 3):
				var y := clampi(prev + (i << 3) * dir, mini(prev, attack_y_head_y), maxi(prev, attack_y_head_y))
				if _wall_at(xl, y + dir, 8, 0, ww >> 3):
					yt = (((y - (hh >> 1) * dir) >> 3) << 3) - (hh >> 1)
					hit = true
					break
			var o := _trap_at(Rect2(xl, attack_y_head_y + dir, ww, moved)) if not hit else null
			if o != null:
				yt = o.yt + (o.hh >> 1) - ((o.hh >> 1) + (hh >> 1)) * dir - (hh >> 1)
				hit = true
		attack_y_head_y = yt + (hh >> 1) + (hh >> 1) * dir
		_y_step = attack_y_head_y - prev
		vspd = ((absi(_y_step) << 4) * dir) & 255
	if not body_box().intersects(Rect2(0, 0, solid_w << 3, solid_h << 3)):
		queue_free()
		return false
	solid_box = Rect2i(xl, yt, ww, hh)
	if player != null:
		if _x_step != 0:
			_push(player)
		if _y_step != 0:
			_squash(player)
	if hit:
		_slam()
	return true


## floor(speed_MAX * progress^3)
func _pace(time: int) -> int:
	var p := minf(1.0, time / ACCEL_TIME)
	return floori(SPEED_MAX * (p * p * p))


## A solid tile on one of `n` points from (x, y) on.
func _wall_at(x: int, y: int, dx: int, dy: int, n: int) -> bool:
	for i in n:
		if collide_solid_grid(x + dx * i, y + dy * i) != 0:
			return true
	return false


## The slam (SmasherTrap01_update_ATTACK:214-227): impact combo +
## g.ScreenShake_timer = $10 with strength 1 on the slam axis, then DONE.
func _slam() -> void:
	GameAudio.play_file("snd_ZeldaII_BassNote01.wav", 1.0, self)     # aud_play_combo1(15)
	GameAudio.play_file("snd_SuperMarioBros3_CanonFiring_2ndPart.wav", 0.7, self)
	GameAudio.play_file("snd_Break_Block_1a.wav", 0.4, self)
	GameAudio.play_file("snd_Z1_Step_1a.wav", 1.0, self)
	BossDirector.shake_timer = SHAKE_TIMER   # :217 — $10
	if attack_x_direction != 0:
		BossDirector.shake_sx = 1   # :220 ScreenShake_strength_x = 1
	else:
		BossDirector.shake_sy = 1   # :224 ScreenShake_strength_y = 1
	sub_state = Sub.DONE                   # :226


## The first other trap in the way (`with (SmasherTrap01)`).
func _trap_at(probe: Rect2) -> SmasherTrap:
	if is_inside_tree():
		for o in get_tree().get_nodes_in_group("smashers"):
			if o != self and o is SmasherTrap and probe.intersects((o as SmasherTrap).body_box()):
				return o
	return null


## :120-218 the sideways slam against Link. GML truth: `if (_x_change)` is true for a move to
## the right only.
func _push(player: Player) -> void:
	var rgt := player.cs_rgt
	var lft := player.cs_lft
	var l1y: int = player.yt + lft[0].y
	if not (l1y < yt + hh and player.yt + lft[1].y >= yt):          # hINh
		return
	var near := lft if _x_step > 0 else rgt
	var shift := 0
	if _holds(player, near[0]) or _holds(player, near[1]):
		shift = attack_x_head_x - (player.xl + near[0].x)
	if shift == 0:
		return
	player.xl += shift
	player.position.x = player.xl
	if Player.hp <= 0 or player.iframes_timer > 0:
		return
	var far := rgt if shift > 0 else lft
	var pinned := false
	for o in far:
		var x: int = player.xl + o.x
		var y: int = player.yt + o.y
		pinned = pinned or collide_solid_grid(x, y) != 0 or _other_solid(x, y)
	if pinned:
		var dmg := Player.HP_MAX
		if player.yt + player.hh() - yt < 4:                         # cp1Y, his feet: he may get on top
			dmg >>= 1
		player.take_damage_from(xl + (ww >> 1), false, attack_level, dmg, self)


func _holds(player: Player, o: Vector2i) -> bool:
	return solid_box.has_point(Vector2i(player.xl + o.x, player.yt + o.y))


## Any other live solid object at the pixel, whatever its type.
func _other_solid(x: int, y: int) -> bool:
	for n in GameObj.solid_insts:
		if GameObj._inst_live(n) and n != self and (n as GameObj).solid_box.has_point(Vector2i(x, y)):
			return true
	return false


## :219-231 the vertical slam against Link.
func _squash(player: Player) -> void:
	if Player.hp <= 0 or player.iframes_timer > 0:
		return
	var t0: int = player.cs_top[0].x
	var span: int = player.cs_top[1].x - t0
	if not (player.xl + t0 < xl + ww and player.xl + t0 + span > xl):  # wINw
		return
	var top: int = player.yt + player.cs_top[0].y
	var btm: int = player.yt + player.cs_btm[0].y
	if (top >= yt and top <= yt + hh - 1 and player.cs & 4) \
			or (btm >= yt and btm <= yt + hh - 1 and player.cs & 8):
		var dmg := Player.HP_MAX
		var x := player.xl + 8
		var cx := xl + (ww >> 1)
		if (1 if x < cx else -1) == player.x_scale and absi(x - cx) >= (ww >> 1) + ((span >> 1) - 4):
			dmg >>= 1
		player.take_damage_from(cx, false, attack_level, dmg, self)


## Find the scene's FGWALL tile layer (scene_loader names it "L..._..._FGWALL..").
func _find_fgwall() -> TileMapLayer:
	var mn := get_parent()
	if mn == null:
		return null
	var scene = mn.get("current")
	if scene == null or not (scene is Node):
		return null
	for c in (scene as Node).get_children():
		if c is TileMapLayer and "FGWALL" in c.name:
			return c as TileMapLayer
	return null


## SmasherTrap01_init2 case 2: sample the FGWALL tiles across the trap body into a
## per-cell draw list. Off-room columns/rows fold back inside via the COUNT1 wrap
## (sign_(<0) picks the fold direction). The trap then draws these tiles at its
## moving position so it reads as a slab of the wall it emerges from.
func _build_wall_camo() -> void:
	var fg := _find_fgwall()
	if fg == null or fg.tile_set == null:
		return
	var rm_w := solid_w << 3
	var rm_h := solid_h << 3
	var clms0 := ww >> 3
	var rows0 := hh >> 3
	var count1: int
	if attack_x_direction != 0:
		count1 = mini(4, clms0 - 2) & 14
	else:
		count1 = mini(4, rows0 - 2) & 14
	# anchor col/row, clamped into the body span (:219-231 `g.rm_w * !attack_x_direction`:
	# GML's ! is true for -1, so a slab that goes left or up counts from the far edge)
	var clma := 0
	var rowa := 0
	if attack_x_direction != 0:
		clma = absi(clampi(rm_w if attack_x_direction < 0 else 0, spawn_xl, spawn_xl + ww) - spawn_xl) >> 3
	else:
		rowa = absi(clampi(rm_h if attack_y_direction < 0 else 0, spawn_yt, spawn_yt + hh) - spawn_yt) >> 3
	var clmb := (spawn_xl + (clma << 3)) >> 3
	var rowb := (spawn_yt + (rowa << 3)) >> 3
	var src_cache := {}
	_wall_cells.clear()
	for i in clms0:
		for j in rows0:
			var wx0 := spawn_xl + (i << 3)
			var wx := wx0
			if (wx0 < 0 or wx0 >= rm_w) and count1 > 0:
				var cn := count1 - (absi(i - clma) % count1)
				wx = (clmb << 3) + ((cn << 3) * (1 if wx0 < 0 else -1))
			var wy0 := spawn_yt + (j << 3)
			var wy := wy0
			if (wy0 < 0 or wy0 >= rm_h) and count1 > 0:
				var rn := count1 - (absi(j - rowa) % count1)
				wy = (rowb << 3) + ((rn << 3) * (1 if wy0 < 0 else -1))
			if wx0 >= 0 and wx0 < rm_w and wy0 >= 0 and wy0 < rm_h:
				_wall_cut.append(Vector2i(wx0 >> 3, wy0 >> 3))
			var cell := Vector2i(wx >> 3, wy >> 3)
			var sid := fg.get_cell_source_id(cell)
			if sid < 0:                               # Wall_DEFAULT_TSRC: tileset 10, tile 180
				_wall_cells.append([Vector2i(i << 3, j << 3), load(WALL_DEFAULT_TEX), Rect2(32, 88, 8, 8)])
				continue
			if not src_cache.has(sid):
				src_cache[sid] = fg.tile_set.get_source(sid) as TileSetAtlasSource
			var src: TileSetAtlasSource = src_cache[sid]
			if src == null:
				continue
			var region := src.get_tile_texture_region(fg.get_cell_atlas_coords(cell))
			_wall_cells.append([Vector2i(i << 3, j << 3), src.texture, Rect2(region)])
	if fg.material != null:
		material = fg.material          # render with the wall's palette
	var nm := str(fg.name)
	var depth := int(SpikeTrapD.TILE_DEPTH_NAME.get(nm.substr(maxi(nm.find("BG0"), nm.find("FG0")), 4), 0))
	if depth != 0 and not _row_depth:    # GO_depth_init(FGWALL_depth - 3)
		z_index = SpikeTrapD.z_for_gm_depth(fg.get_parent(), depth - 3, z_index)
	# SmasherTrap01_draw: the wall's own tiles go when the slab is first drawn, after every
	# trap has copied its piece
	_cut_wall.call_deferred(fg)


func _cut_wall(fg: TileMapLayer) -> void:
	if is_instance_valid(fg):
		for cell in _wall_cut:
			fg.erase_cell(cell)


## The plate of a type-2 trigger (init2 case 2 + draw): its tiles move from their layer to one
## of their own, 2 px higher until it is stepped on.
func _build_plate() -> void:
	var mn := get_parent()
	var scene = mn.get("current") if mn != null else null
	if trigger_depth == 0 or not (scene is Node):
		return
	for n in (scene as Node).get_children():
		var nm := str(n.name)
		var at := maxi(nm.find("BG0"), nm.find("FG0"))
		if not (n is TileMapLayer) or at < 0 \
				or int(SpikeTrapD.TILE_DEPTH_NAME.get(nm.substr(at, 4), 0)) != trigger_depth:
			continue
		var from := n as TileMapLayer
		_plate = TileMapLayer.new()
		_plate.tile_set = from.tile_set
		_plate.material = from.material
		_plate.z_index = z_index                        # the trap itself draws it
		for i in trigger_hb_w >> 3:
			for j in trigger_hb_h >> 3:
				var cell := Vector2i((trigger_xl >> 3) + i, (trigger_yt >> 3) + j)
				_plate.set_cell(cell, from.get_cell_source_id(cell), from.get_cell_atlas_coords(cell),
					from.get_cell_alternative_tile(cell))
				from.erase_cell(cell)
		_plate.position = Vector2(0, TRIG_OFFSET)
		(scene as Node).add_child(_plate)
		return


func _draw() -> void:
	if ver == 2:
		for c in _wall_cells:
			draw_texture_rect_region(c[1], Rect2(Vector2(c[0]) + Vector2(_shake), Vector2(8, 8)), c[2])
		return
	draw_gm(_tex, false, Vector2(_shake))

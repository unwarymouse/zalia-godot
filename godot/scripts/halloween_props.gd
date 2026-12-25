class_name HalloweenProps
extends Node2D
## The placed Halloween decor (HALLOWEEN_THEME_PLAN H4): Jackolantern1 (niao
## init 1344, ver 1), Skull1 (init 1352, ver 2) and the AdditionalBGGraphics
## TROPHY -> pumpkin swap (init 1350 rows whose sprite arg is
## SPR_ITEM_TROPHY 473, AdditionalBGGraphics_init.gml:83-99). All three
## families SELF-DESTRUCT at init when Halloween1_enabled is off
## (Jackolantern1_init.gml:4-20 ver 1, Skull1_init.gml:2-18 ver 2, the swap
## gate :83) — so this node is only created while Halloween.enabled (wired in
## main.populate from data/niao.json).
##
## Jackolantern: sprites 633/634/635 16x16, PI_MOB_ORG, GM x,y = CENTRE
## (_Data01/02; _Data03 = depth, default 159). The candle flicker
## (Jackolantern1_draw.gml): _TIME = counter1 & 127; frames 0-63 -> 633;
## 64+ -> 635 when ((_TIME - 63) div 21.3333...) == 1, else 634.
## Skull: sprite 10 spr_Skull04 16x16, static, PI_MOB_ORG, depth 159 default.
## Trophy swap: the pumpkin spawns at (trophy_x - 8, trophy_y - 8) as its
## CENTRE (init:97); the trophy xy comes from the ABG _Data04 hex-pair string
## (4 hex x + 4 hex y per position; left-pad to a multiple of 8 — the
## extractor's ev_str drops leading zeros).
##
## GM depth -> port z via the session-32b SpikeTrapD.z_for_gm_depth ladder
## (depth 159 sits between the BG02/BG03 tile layers).

const FLICK_DIV := 21.333333333333332   # Jackolantern1_draw.gml:9

var props: Array = []                   # {kind, x, y, z} (x,y = CENTRE)
static var _jack_tex: Array = []
static var _skull_tex: Texture2D
static var _mat: Material


## `rows` = the scene's niao.json rows; `scene_root` = mn.current (z ladder).
func setup(rows: Array, scene_root: Node) -> void:
	z_index = 0                          # per-prop z on the draw calls
	if _jack_tex.is_empty():
		for n in ["spr_Jackolantern01_1_0.png", "spr_Jackolantern01_2_0.png",
				"spr_Jackolantern01_3_0.png"]:
			_jack_tex.append(load("res://assets/enemies/" + n))
	if _skull_tex == null:
		_skull_tex = load("res://assets/enemies/spr_Skull04_0.png")
	if _mat == null:
		_mat = Palette.mob_material("ORG", false)   # GO_init_palidx(PI_MOB_ORG)
	material = _mat
	props.clear()
	for r in rows:
		var init := int(r.get("init", 0))
		var data: Array = r.get("data", [])
		if init == 1344 and int(r.get("ver", 1)) == 1 and data.size() >= 2:
			props.append({"kind": "jack", "x": int(data[0]), "y": int(data[1]),
				"z": SpikeTrapD.z_for_gm_depth(scene_root,
					int(data[2]) if data.size() > 2 else 159)})
		elif init == 1352 and int(r.get("ver", 1)) == 2 and data.size() >= 2:
			props.append({"kind": "skull", "x": int(data[0]), "y": int(data[1]),
				"z": SpikeTrapD.z_for_gm_depth(scene_root,
					int(data[2]) if data.size() > 2 else 159)})
		elif init == 1350 and data.size() >= 4:
			var spr := str(data[0])
			if spr != "SPR_ITEM_TROPHY":
				continue
			var hexs := str(data[3])
			for i in range(0, hexs.length(), 8):
				var tx := ("0x" + hexs.substr(i, 4)).hex_to_int()
				var ty := ("0x" + hexs.substr(i + 4, 4)).hex_to_int()
				# NIAO_create2(x - 8, y - 8, 1, 1344) (ABG_init:97)
				props.append({"kind": "jack", "x": tx - 8, "y": ty - 8,
					"z": SpikeTrapD.z_for_gm_depth(scene_root, 159)})
	if not props.is_empty():
		z_index = int(props[0]["z"])     # shared node z (props share the band)


func tick(_player: Player) -> void:
	queue_redraw()


func _jack_frame() -> int:
	# Jackolantern1_draw.gml:5-12: 128-frame loop; 0-63 solid, then the flicker
	var t := GameObj.gcounter1 & 127
	if t < 64:
		return 0
	return 2 if int((t - 63) / FLICK_DIV) == 1 else 1


func _draw() -> void:
	var jf := _jack_frame()
	for p in props:
		var cx := float(int(p["x"]))
		var cy := float(int(p["y"]))
		if str(p["kind"]) == "jack":
			var t: Texture2D = _jack_tex[jf] if jf < _jack_tex.size() else null
			if t != null:
				draw_texture(t, Vector2(cx - 8.0, cy - 8.0))   # origin (8,8)
		else:
			if _skull_tex != null:
				draw_texture(_skull_tex, Vector2(cx - 8.0, cy - 8.0))

class_name OWHiddenExits
extends Node2D
## MARK HIDDEN OVERWORLD EXITS (OptionsMenu_Other_update:75-87,
## g.HiddenExitIndicator_enabled — the OTHER-page option, default OFF).
## GM sparkles a pop animation over every cell of the OW Tiled JSON's authored
## `_Hidden_Exits_Help` layer (Overworld_init_data_1:701-708 builds the dg;
## data/ow_hidden_exits.json = the extracted 29 cells).
##
## Anim = Overworld_udp:229-297, ported verbatim:
##  - counter (c+1)&255 per OW frame; visible only while `counter & 32`.
##  - window-entry beats `!(counter & 31)` re-roll a shared jitter
##    xoff/yoff ∈ {0,1,-1} (GM choose).
##  - blink: _val = counter & 31; draw when `_val < 24 || !(_val & 1)`
##    (24 solid frames, then 8 alternating).
##  - sprite ladder by _val: <8 spr_pop01_1, <16 _2, else _3 (620-622);
##    at _val>=16 xscale flips on `_val & 4`, yscale on `_val & 8`.
##  - OFF-window randomizer: at a 32-boundary outside the window, 50%
##    (!irandom(1)) skips the counter ahead +16.
## Draw (Overworld_Draw:26-40): subimage 0 at the cell centre (clm*16+8 + xoff,
## row*16+8 + yoff); pop sprites are 8x8 origin (4,4) (sprites.json) so the
## texture top-left = centre - (4,4); flips mirror about the centre.
## The GM per-cell rectInView cull maps to a camera-window test in _draw.

const POPS := ["res://assets/enemies/spr_pop01_1_0.png",
	"res://assets/enemies/spr_pop01_2_0.png",
	"res://assets/enemies/spr_pop01_3_0.png"]

## The OTHER-page flag (g.HiddenExitIndicator_enabled; pref
## `_Overworld_Mark_Hidden_Exit`, save_game_pref:21; default 0, g_Create:84).
static var enabled := false

var cells: Array = []                # [[clm,row], ...] (ow_hidden_exits.json)
var counter := 0                     # HiddenExitIndicator_counter
var xoff := 0                        # shared jitter (all cells, GM globals)
var yoff := 0
static var _tex: Array = []


func _init() -> void:
	z_index = 47                     # GM draws it before the boots hint (:26 vs :80)
	var f := ModFiles.open("res://data/ow_hidden_exits.json")
	if f != null:
		var d = JSON.parse_string(f.get_as_text())
		if d is Dictionary:
			cells = d.get("cells", [])
	if _tex.is_empty():
		for p in POPS:
			_tex.append(load(p))


## Per-OW-frame update (Overworld_udp:233-297). The `_C1 = room_type == "C"`
## half of the gate = this node only ticks in OW mode (main's sparkle spot);
## GM's `!exit_owrc` (mid-transition) matches main gating the tick off while a
## scene change is pending.
func tick() -> void:
	if not enabled:
		queue_redraw()               # clears any leftover frame
		return
	counter = (counter + 1) & 255
	if (counter & 32) != 0:
		if (counter & 31) == 0:      # window-entry beat: re-roll the jitter
			xoff = int(GmEngineRng.choose([0, 1, -1]))
			yoff = int(GmEngineRng.choose([0, 1, -1]))
	elif (counter & 31) == 0 and GmEngineRng.irandom(1) == 0:
		counter = (counter + 16) & 255   # 50% skip-ahead (udp:294-296)
	queue_redraw()


## The frame's draw decision (split out for the probe): returns the sprite
## index 0..2, or -1 when nothing draws this frame.
func frame_sprite() -> int:
	if not enabled or (counter & 32) == 0:
		return -1
	var v := counter & 31
	if not (v < 24 or (v & 1) == 0):
		return -1                    # the 8-frame alternating blink's off frame
	if v < 8:
		return 0                     # spr_pop01_1 (620)
	elif v < 16:
		return 1                     # spr_pop01_2 (621)
	return 2                         # spr_pop01_3 (622)


## Scale flips for _val >= 16 (udp:281-290).
func frame_flips() -> Vector2i:
	var v := counter & 31
	if v >= 16:
		return Vector2i(-1 if (v & 4) else 1, -1 if (v & 8) else 1)
	return Vector2i.ONE


func _draw() -> void:
	var si := frame_sprite()
	if si < 0:
		return
	var t: Texture2D = _tex[si]
	if t == null:
		return
	var fl := frame_flips()
	# camera-window cull (GM rectInView): the OW camera is the parent main's
	var cam: Camera2D = get_viewport().get_camera_2d() if is_inside_tree() else null
	var vr := Rect2(-1e9, -1e9, 2e18, 2e18)
	if cam != null:
		vr = Rect2(cam.get_screen_center_position() - Vector2(248, 143),
			Vector2(496, 286))       # 480x270 view + a tile of slack
	for c in cells:
		var cx := (int(c[0]) << 4) + 8 + xoff     # cell centre + jitter
		var cy := (int(c[1]) << 4) + 8 + yoff
		if not vr.has_point(Vector2(cx, cy)):
			continue
		if fl == Vector2i.ONE:
			draw_texture(t, Vector2(cx - 4, cy - 4))
		else:
			# mirror about the centre (GM draw_sprite_ origin 4,4 + xscale/yscale)
			draw_set_transform(Vector2(cx, cy), 0.0, Vector2(fl))
			draw_texture(t, Vector2(-4, -4))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

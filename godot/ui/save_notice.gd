class_name SaveNotice
extends CanvasLayer
## The port's own message that a save or a randomizer file could not be written. The original
## says nothing. SaveGame opens it for whoever wanted to save. It hangs on the root of the
## tree, so it outlives a change of screen, and has no part in the game: no keys, no dice, no
## counter of the game.

const LINES := ["SAVE FAILED", "THE FILE COULD NOT BE WRITTEN"]
const SECONDS := 4.0
const CLMS := 33                     # the longer line and two tiles on each side
const ROWS := 4
const YT := 0                        # above the menus of FileSelect (32) and CONTINUE (51)

static var _now: SaveNotice = null   # the one that is up

var _left := SECONDS


## A second failure while it is up only starts its time again. Nothing without a running game.
static func open() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or tree.current_scene == null:
		return
	if is_instance_valid(_now) and not _now.is_queued_for_deletion():
		_now._left = SECONDS
		return
	_now = SaveNotice.new()
	tree.root.add_child.call_deferred(_now)      # the root may be busy with the main scene


func _init() -> void:
	layer = RenderLayers.CL_UI + 1               # over everything, the screen effects too
	process_mode = Node.PROCESS_MODE_ALWAYS
	var pic := Node2D.new()
	pic.draw.connect(_draw_on.bind(pic))
	add_child(pic)


## Real time. A frame that took long, as after building a world, counts as a short one.
func _process(delta: float) -> void:
	_left -= minf(delta, 0.1)
	if _left <= 0.0:
		queue_free()


## White on black in the frame of the game's menus, readable on any picture.
func _draw_on(pic: Node2D) -> void:
	var mid := int(pic.get_viewport_rect().size.x) >> 1
	var at := Vector2i(mid - CLMS * 4, YT)
	pic.draw_rect(Rect2(at, Vector2(CLMS, ROWS) * 8), Color("#010101"))
	var ts := Palette.recolored(Palette.MENU_TILES, Palette.GUI1)
	for i in ROWS:
		for j in CLMS:
			var side := j == 0 or j == CLMS - 1
			var edge := i == 0 or i == ROWS - 1
			if side or edge:
				var t := 0x22 if side and edge else (0x21 if side else 0x20)
				pic.draw_texture_rect_region(ts, Rect2(at + Vector2i(j, i) * 8, Vector2(8, 8)),
					Rect2((t & 15) << 3, (t >> 4) << 3, 8, 8))
	for i in LINES.size():
		UIFont.draw_2slot(pic, mid - LINES[i].length() * 4, at.y + 8 + 8 * i, LINES[i],
			Palette.GUI1[0], Palette.GUI1[2])

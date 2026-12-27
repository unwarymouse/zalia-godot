class_name OWView
extends Control
## The overworld in the middle of its page (more/overworld.gd): its picture, and on it what the mouse does, with the tools
## of a room (RoomView), or what the tab in front takes hold of (`hand`). The picture is what the game makes of the map,
## OWBook.tables(), so a town stands where the layer of the ground has nothing. While a stroke goes on only its own tiles
## are drawn, to have them on the screen at once; it is put into the map when it is done.

signal chosen                                  # another tool, or something else to draw with

const Tool := RoomView.Tool
const ZOOMS := [0.125, 0.15625, 0.1875, 0.25, 0.5, 1.0, 2.0, 3.0, 4.0]
const TILE := OWBook.TILE
const SIZE := OWBook.SIZE
const NOWHERE := Vector2i(-1, -1)
const HAND := 8.0                              # a click whose hand shakes less than this is still a click
const WALL := Color(1, 0.25, 0.2, 0.45)         # RoomView.WALL_COLORS
const BOOTS := Color(0.75, 1, 1, 0.55)
## Stripes over a mask with a point for each tile: a plain colour is not seen on every ground. They keep their width and
## stay on their tiles when the map moves.
const STRIPES := """shader_type canvas_item;
uniform vec4 colour;
uniform vec4 between;
uniform float way;
uniform float side;                            // of the whole map on the screen
void fragment() {
	vec2 at = UV * side;
	float d = mod(at.x + way * at.y, 13.0);
	vec4 c = d < 3.5 ? colour : (d < 4.7 || d > 11.8 ? vec4(0.0, 0.0, 0.0, 0.7) : between);
	COLOR = vec4(c.rgb, texture(TEXTURE, UV).a > 0.0 ? c.a : 0.0);
}"""
const ENTRANCE := Color(0.35, 1, 0.45)         # as the doors of a room
const THING := Color(1, 0.75, 0.25)
const SHUFFLED := Color(0.8, 0.8, 0.85)
const TOOL_KEYS := {KEY_B: Tool.PAINT, KEY_E: Tool.ERASE, KEY_G: Tool.FILL, KEY_R: Tool.BOX, KEY_I: Tool.PICK, KEY_S: Tool.SELECT}
const ONE := {"w": 1, "h": 1, "on": [true], "boots": [false]}
const ONLY_GROUND := "Tiles are chosen and copied in the tab Ground."
const GHOST := 1024                            # a brush with more tiles is shown as a frame only

var ed: Editor
var p: ModProject:
	get:
		return ed.p
var ground := TileMapLayer.new()
var over := Control.new()
var _wall_lines := TextureRect.new()
var _boots_lines := TextureRect.new()
var zoom := 2.0
var pan := Vector2.ZERO
## Where Link comes out: {cell, dir (as OWBook.entrances has it)}, until the next click. {} = nothing
var marked := {}
var tool := Tool.PAINT
var what := OWBook.GROUND                      # is drawn on. WALLS: Link cannot walk there, BOOTS: the water for the boots
var with_wall := true                          # the ground brings its wall along: OWBook.usual_wall
var area_name := -1                            # what NAMES is drawn with: its number in OWMapTables.AREA_NAMES, -1 = nothing chosen yet
## What the ground is drawn with: {w, h, tiles: what RoomBook.code says of each, [] = deep water}, {} = nothing chosen yet.
## A copy with its walls also has walls and boots: is there one on each?
var brush := {}
## The same for walls and for marks: one of them, or what was cut, {w, h, on: is there one?, boots: a wall with a mark?}
var piece: Dictionary = ONE
## What was copied or cut last, until the next time: {what: it is drawn on, tiles: a brush or a piece}
var _clip := {}
## func(cell: Vector2i): gets the next click on the map, which then draws nothing
var pick := Callable():
	set(then):
		pick = then
		over.queue_redraw()
## The tab that takes hold of things on the map with the left button, null = it draws
var hand: OWPanels.Hand:
	set(new):
		hand = new
		_box = Rect2i()
		over.queue_redraw()
var from_room := ""                            # whose entrance has its name beside it
var _pictures: TileSet                         # of the ground, with smaller copies: the whole map is seen at an eighth
var _made_of: TileSet                          # TileDB.ow_set at that time: File, "Look for new tile pictures" makes another
var _blank := {}                               # tiles that the picture of the ground does not have
var _icons := {}                               # tile -> its picture for a button
var _shown: OWMapTables                        # what is on the screen
var _things := {}                              # place -> what stands there (OWBook.things), without the scenes: nothing is seen of them
var _said := ""                                # the line at the bottom, as long as it is from here
var _of_keys := false                          # _tell
var _size := Vector2.ZERO
var _drag := ""                                # what the held button does: pan, stroke, box, select, hand
var _now := Vector2.ZERO
var _from := Vector2.ZERO                      # where it was pressed,
var _held := Vector2.ZERO                      # ... here on the map (on_map),
var _first := Vector2i.ZERO                    # ... on this tile,
var _last := Vector2i.ZERO                     # ... and how far the mouse has come since
var _moved := false                            # further than a shaking hand
var _box := Rect2i()                           # selected tiles
var _work := {}                                # what the stroke has changed so far: layer -> {place -> number}
var _early := {}                               # ... and which of its places are on the screen already
var _raws := {}                                # tile -> its number in this map
var _looks := {}                               # number in this map -> that in OWMapTables.tiles
var _codes := {}                               # number in this map -> tile
var _usual := {}                               # tile -> the number of its wall
var _left_out := {}                            # places that cannot have the mark for the boots
var _walls := Image.create_empty(SIZE, SIZE, false, Image.FORMAT_RGBA8)    # a point for each tile: red where there is a wall
var _boots := Image.create_empty(SIZE, SIZE, false, Image.FORMAT_RGBA8)    # the same for water for the boots
var _walls_shown := ImageTexture.create_from_image(_walls)
var _boots_shown := ImageTexture.create_from_image(_boots)
var _points := false                           # one of the two is not on the screen yet
var _names := Image.create_empty(SIZE, SIZE, false, Image.FORMAT_RGBA8)    # the names of the pause menu, each in its colour
var _names_shown := ImageTexture.create_from_image(_names)
var _named: PackedInt32Array = []              # ... of this OWMapTables.area_of
var _patches := []                             # [name, places] of what hangs together, only every fourth tile across and down
var _labels := []                              # [name, where on the screen],
var _labels_of := []                           # ... as long as the map is there
var _flags := []                               # the switches at the top, as they were drawn


func _init(editor: Editor) -> void:
	ed = editor
	clip_contents = true
	mouse_default_cursor_shape = CURSOR_CROSS
	ground.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
	add_child(ground)
	_stripe(_wall_lines, _walls_shown, Color(1, 0.12, 0.12, 0.95), Color(1, 0.1, 0.1, 0.25), 1.0)
	_stripe(_boots_lines, _boots_shown, Color(1, 1, 1, 0.95), Color(1, 1, 1, 0.15), -1.0)
	over.mouse_filter = MOUSE_FILTER_IGNORE
	over.set_anchors_preset(PRESET_FULL_RECT)
	over.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	over.draw.connect(_draw_over)
	add_child(over)
	resized.connect(func() -> void:            # what is in the middle stays there, also when there was no size yet
		pan += ((size - _size) / 2).round()
		_size = size
		_place())
	chosen.connect(func() -> void:             # what a click or a key does now is something else
		piece = ONE
		if not pick.is_valid() and _of_keys and _said == ed._status.text:
			_tell(_of_box(), true))


func _stripe(r: TextureRect, mask: Texture2D, colour: Color, between: Color, way: float) -> void:
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = STRIPES
	m.set_shader_parameter("colour", colour)
	m.set_shader_parameter("between", between)
	m.set_shader_parameter("way", way)
	r.material = m
	r.texture = mask
	r.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.mouse_filter = MOUSE_FILTER_IGNORE
	r.visible = false
	add_child(r)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.13, 0.14, 0.17))


# ------------------------------------------------------------------ the picture
## The screen as the adventure is now
func refresh() -> void:
	if _made_of != TileDB.ow_set:
		_make_pictures()
	var t := OWBook.tables(p)
	if is_same(t, _shown):
		return
	var was := _shown
	_shown = t
	# Taken back, or done again: the line speaks of what is not there any more, and so may a click that is waited for.
	if not (was != null and no_pick()) and marked.is_empty():
		_tell(_of_box(), true)
	_things.clear()
	for e: Dictionary in OWBook.things(p):
		if e.kind != "scene":
			_things[e.cell] = _things.get(e.cell, []) + [e]
	if was == null:
		for at in SIZE * SIZE:
			_as_shown(_cell_of(at))
	else:
		for at: int in OWBook.unlike(was.tiles, t.tiles):
			_as_shown(_cell_of(at))
		for at: int in OWBook.unlike(was.walls, t.walls):
			_as_shown(_cell_of(at))
		if was.boots != t.boots:
			for c: Vector2i in was.boots.merged(t.boots):
				_as_shown(c)
	for c: Vector2i in _early:                 # something else has changed the map in the middle of a stroke
		_show(c)
	_say_where()
	over.queue_redraw()


## A tile as the game has it
func _as_shown(c: Vector2i) -> void:
	_set_tile(c, _shown.tiles[c.x * SIZE + c.y])
	_set_points(c, _shown.walls[c.x * SIZE + c.y] != 0, _shown.boots.has(c))


func _set_points(c: Vector2i, wall: bool, boots: bool) -> void:
	_walls.set_pixelv(c, WALL if wall and not boots else Color.TRANSPARENT)
	_boots.set_pixelv(c, BOOTS if boots else Color.TRANSPARENT)
	_points = true


## OWMapTables has the map column by column
static func _cell_of(at: int) -> Vector2i:
	return Vector2i(at >> 8, at & 255)


func _set_tile(c: Vector2i, code: int) -> void:
	ground.set_cell(c, code >> 8, Vector2i(code & 15, (code & 255) >> 4))


## The two pictures of the game, each under the number that it has in OWMapTables. An adventure can have its own.
func _make_pictures() -> void:
	TileDB.build()
	_made_of = TileDB.ow_set
	_shown = null
	_icons.clear()
	_blank.clear()
	_pictures = TileSet.new()
	_pictures.tile_size = Vector2i(TILE, TILE)
	for n: String in OWMapTables.PICTURES:
		var from := TileDB.ow_set.get_source(TileDB.resolve(n, true)[0]) as TileSetAtlasSource
		var theirs := from.texture.get_image()
		theirs.convert(Image.FORMAT_RGBA8)
		var img := Image.create_empty(16 * TILE, 16 * TILE, false, Image.FORMAT_RGBA8)      # one of an adventure can have another size
		img.blit_rect(theirs, Rect2i(Vector2i.ZERO, theirs.get_size()), Vector2i.ZERO)
		if n == OWBook.PICTURE:
			for i in SIZE:
				if _is_blank(img.get_region(_place_in(i))):
					_blank[i] = true
		img.generate_mipmaps()
		var to := TileSetAtlasSource.new()
		to.use_texture_padding = false
		to.texture = ImageTexture.create_from_image(img)
		to.texture_region_size = Vector2i(TILE, TILE)
		for i in SIZE:
			to.create_tile(Vector2i(i & 15, i >> 4))
		_pictures.add_source(to, OWMapTables.PICTURES[n])
	ground.tile_set = _pictures


## Where a tile is in its picture
static func _place_in(i: int) -> Rect2i:
	return Rect2i((i & 15) * TILE, (i >> 4) * TILE, TILE, TILE)


## The original has its colour for nothing there, in another picture there may be nothing at all.
static func _is_blank(img: Image) -> bool:
	var first := img.get_pixel(0, 0)
	return (first.a == 0 or first.is_equal_approx(Color8(244, 120, 252))) and img.get_used_rect().size in [Vector2i.ZERO, img.get_size()] \
		and range(TILE * TILE).all(func(i: int) -> bool: return img.get_pixel(i % TILE, i / TILE) == first)


## The picture that a tile is in, [] = deep water
func texture_of(code: Array) -> Texture2D:
	return (_pictures.get_source(OWMapTables.PICTURES.get(code[0] if not code.is_empty() else OWBook.WATER, 4)) as TileSetAtlasSource).texture


static func _index(code: Array) -> int:
	return int(code[1]) & 255 if not code.is_empty() else OWMapTables.WATER & 255


## One tile, half as large again as in the game
func icon(code: Array) -> Texture2D:
	if not _icons.has(code):
		var img := texture_of(code).get_image().get_region(_place_in(_index(code)))
		img.clear_mipmaps()
		img.resize(TILE * 3, TILE * 3, Image.INTERPOLATE_NEAREST)
		img.resize(TILE * 3 / 2, TILE * 3 / 2, Image.INTERPOLATE_BILINEAR)
		_icons[code] = ImageTexture.create_from_image(img)
	return _icons[code]


# ------------------------------------------------------------------ what stands on the map
func things_at(c: Vector2i) -> Array:
	return _things.get(c, [])


## Has something that stands there a picture, so that the ground below is not seen?
func _is_covered(c: Vector2i) -> bool:
	return _things.has(c) and things_at(c).any(func(e: Dictionary) -> bool: return e.gid != 0 and not OWBook.is_hidden(p, e.gid))


## What stands there, or somewhere, by its id. {} = it is gone
func thing(id: int) -> Dictionary:
	for c: Vector2i in _things:
		for e: Dictionary in _things[c]:
			if e.id == id:
				return e
	return {}


## The same in words, "" = nothing
func words_at(c: Vector2i) -> String:
	return words_of(things_at(c))


func words_of(things: Array) -> String:
	var rooms := PackedStringArray()
	var out := PackedStringArray()
	for e: Dictionary in things:
		if e.kind == "entrance":
			var t := ed.room_title(e.room) + ("" if e.open else " (shut)")
			if not t in rooms:
				rooms.append(t)
		elif e.kind != "scene":
			out.append({"boulder": "a boulder", "dock": "a dock of the raft", "monster": "the River Devil"}[e.kind])
	if not rooms.is_empty():
		out.append(("the entrance to " if rooms.size() == 1 else "the entrances to ") + " and ".join(rooms))
	return " and ".join(out)


static func _sentence(t: String) -> String:
	return t.left(1).to_upper() + t.substr(1)


func _get_tooltip(at: Vector2) -> String:
	var c := cell(at)
	if _drag == "" and hand != null and hand.tip(c) != "":
		return hand.tip(c)
	if _drag != "" or not _things.has(c):
		return ""
	return _sentence(words_at(c)) + (", for the shuffle of items only" if _is_shuffled(c) else ". It is not seen in the game" if not _is_covered(c) else "")


## Is there an entrance for the shuffle of items? In an ordinary game a mountain stands there, whatever else is on the tile,
## but not below the boulder near Rauru.
func _is_shuffled(c: Vector2i) -> bool:
	return _shown.shuffled.has(c) and c != _shown.rauru_pass


## The line at the bottom. "" = what was said from here goes. `of_keys`: it is about what a click or a key does, and so not
## true any more with another tool or ground
func _tell(t: String, of_keys := false) -> void:
	if t != "" or ed._status.text == _said:
		ed.say(t)
	_said = t
	_of_keys = of_keys


## What the keys do to the selected tiles. "" = there are none
func _of_box() -> String:
	if not _box.has_area():
		return ""
	var keys: String = {OWBook.GROUND: "Ctrl+X cuts, Del makes them Water.",
		OWBook.WALLS: "Ctrl+X cuts the walls, Del takes the walls away.",
		OWBook.BOOTS: "Ctrl+X cuts the Water for the boots, Del makes it plain Water."}[what]
	return "%d x %d tiles selected. Ctrl+C copies, %s%s" % [_box.size.x, _box.size.y, keys,
		" Their walls stay (\"With wall\" is off)." if what == OWBook.GROUND and not with_wall else ""]


## After drawing, for the places `on`, where something stands that may not be seen in the game: which of them Link can
## reach now, only with the boots, or not at all, where it was different before. A wall that the hammer or the flute takes
## away does not keep him out.
func _reach(on: Array, was: OWMapTables) -> String:
	var way := func(t: OWMapTables, c: Vector2i) -> String:
		return "boots" if t.boots.has(c) else "wall" if t.walls[c.x * SIZE + c.y] != 0 else "free"
	var out: PackedStringArray = []
	for k: Array in [["Link cannot get to %s now", ["free", "boots"], "wall"], ["With the boots Link gets to %s now", ["wall"], "boots"],
			["Link gets to %s only with the boots now", ["free"], "boots"], ["There is no Water for the boots at %s any more", ["boots"], "free"],
			["There is no wall at %s any more", ["wall"], "free"]]:
		var t := _of_places(k[0], on.filter(func(c: Vector2i) -> bool: return way.call(was, c) in k[1] and way.call(_shown, c) == k[2] and not (k[2] == "wall" and OWBook.opens(_shown, c))))
		if t != "":
			out.append(t)
	return " ".join(out)


## `t` with what stands on these places in it, "" = there are none. Of many it names three.
func _of_places(t: String, cells: Array) -> String:
	if cells.is_empty():
		return ""
	if cells.size() == 1:
		return t % words_at(cells[0]) + "."
	var doors := cells.all(func(c: Vector2i) -> bool: return things_at(c).all(func(e: Dictionary) -> bool: return e.kind == "entrance"))
	var some := cells.slice(0, 3).map(func(c: Vector2i) -> String: return words_at(c).trim_prefix("the entrance to ").trim_prefix("the entrances to "))
	return t % ("%d %s" % [cells.size(), "entrances" if doors else "places"]) + ": " + ", ".join(some) \
		+ (" and %d more." % (cells.size() - 3) if cells.size() > 3 else ".")


## The same if nothing of this kind has happened: one may have meant to change what stands there. `walls`: those drawn
func _below(on: Array, layer: String, walls: Dictionary) -> String:
	if layer == OWBook.WALLS:
		on = on.filter(func(c: Vector2i) -> bool: return walls.has(c) and (walls[c] != 0) != (_shown.walls[c.x * SIZE + c.y] != 0))
	if on.is_empty() or layer in [OWBook.BOOTS, OWBook.NAMES]:
		return ""
	var t: String = "%d places with something on them." % on.size()
	if on.size() == 1:
		t = _sentence(words_at(on[0]))
		t += " stand here." if " and " in t else " stands here."
	return t + (" Only the ground below has changed." if layer == OWBook.GROUND else " The wall below does not count.")


func px(at: Vector2) -> Vector2:
	return pan + at * TILE * zoom


## A place on the screen as one on the map, in tiles
func on_map(at: Vector2) -> Vector2:
	return (at - pan) / (TILE * zoom)


func cell(at: Vector2) -> Vector2i:
	return Vector2i(on_map(at).floor())


func box_of(r: Rect2i) -> Rect2:
	return Rect2(px(r.position), Vector2(r.size) * TILE * zoom)


func _place() -> void:
	ground.position = pan
	ground.scale = Vector2(zoom, zoom)
	var all := box_of(Rect2i(0, 0, SIZE, SIZE))
	for r: TextureRect in [_wall_lines, _boots_lines]:
		r.position = all.position
		r.size = all.size
		r.material.set_shader_parameter("side", all.size.x)
	_say_where()
	over.queue_redraw()


## Larger or smaller by so many steps
func zoom_step(d: int, around := size / 2) -> void:
	zoom_to(ZOOMS[clampi(ZOOMS.find(zoom) + d, 0, ZOOMS.size() - 1)], around)


func zoom_to(z: float, around := size / 2) -> void:
	var at := (around - pan) / zoom
	zoom = z
	pan = (around - at * zoom).round()
	_place()


func look_at_cell(c: Vector2i) -> void:
	pan = (size / 2 - (Vector2(c) + Vector2(0.5, 0.5)) * TILE * zoom).round()
	_place()


## All of the map
func fit() -> void:
	zoom = ZOOMS[0]
	for z: float in ZOOMS:
		if SIZE * TILE * z <= minf(size.x, size.y):
			zoom = z
	pan = ((size - Vector2(SIZE, SIZE) * TILE * zoom) / 2).round()
	_place()


## Is one of the switches at the top on (Editor._top)? They count for the rooms and for this map.
func shows(flag: String) -> bool:
	return ed.view.get(flag)


func _process(_delta: float) -> void:
	var flags := ["show_walls", "show_grid", "show_things", "show_view"].map(shows) + [what]
	if flags != _flags:
		_flags = flags
		_wall_lines.visible = flags[0] or what == OWBook.WALLS
		_boots_lines.visible = flags[0] or what in [OWBook.WALLS, OWBook.BOOTS]
		over.queue_redraw()


# ------------------------------------------------------------------ drawing on top
## The picture of a thing by its number in the map, if the game draws it
func draw_picture(gid: int, box: Rect2, colour := Color(1, 1, 1, 0.75)) -> void:
	var t := OWBook._tile(p, gid)
	if t.y > OWMapTables.MARKER:
		over.draw_texture_rect_region((_pictures.get_source(t.y) as TileSetAtlasSource).texture, box, _place_in(t.x), colour)


func width_of(t: String) -> float:
	return get_theme_default_font().get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x


func _text(at: Vector2, t: String, c := Color.WHITE) -> void:
	var f := get_theme_default_font()
	over.draw_string_outline(f, at, t, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, 4, Color.BLACK)
	over.draw_string(f, at, t, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, c)


func _draw_over() -> void:
	if _points:
		_points = false
		_walls_shown.update(_walls)
		_boots_shown.update(_boots)
		_names_shown.update(_names)
	if what == OWBook.NAMES:
		_draw_names()
	if shows("show_grid") and zoom >= 1:
		_draw_grid()
	over.draw_rect(box_of(Rect2i(0, 0, SIZE, SIZE)).grow(1), Color(1, 1, 1, 0.6), false, 1.0)
	if shows("show_things"):
		_draw_things()
	if shows("show_view"):
		over.draw_rect(Rect2(px(Vector2(cell(_now)) + Vector2(0.5, 0.5)) - RoomView.SCREEN / 2 * zoom, RoomView.SCREEN * zoom), Color(0.5, 1, 1, 0.8), false, 1.0)
	if hand != null and not pick.is_valid():
		hand.draw_on()
	else:
		_draw_brush()
	if not marked.is_empty():
		_draw_marked()


## The lines on the screen only
func _draw_grid() -> void:
	var from := cell(Vector2.ZERO).clamp(Vector2i.ZERO, Vector2i(SIZE, SIZE))
	var to := (cell(size) + Vector2i.ONE).clamp(Vector2i.ZERO, Vector2i(SIZE, SIZE))
	var a := px(from)
	var b := px(to)
	for c in range(from.x, to.x + 1):
		var x := px(Vector2(c, 0)).x
		over.draw_line(Vector2(x, a.y), Vector2(x, b.y), Color(1, 1, 1, 0.4 if c % 16 == 0 else 0.12))
	for r in range(from.y, to.y + 1):
		var y := px(Vector2(0, r)).y
		over.draw_line(Vector2(a.x, y), Vector2(b.x, y), Color(1, 1, 1, 0.4 if r % 16 == 0 else 0.12))


## Frames around everything that stands there, from afar points
func _draw_things() -> void:
	var sight := Rect2(Vector2.ZERO, size)
	for c: Vector2i in _things:
		var box := box_of(Rect2i(c, Vector2i.ONE))
		if not sight.intersects(box):
			continue
		var is_entrance: bool = things_at(c).any(func(e: Dictionary) -> bool: return e.kind == "entrance")
		var colour := ENTRANCE if is_entrance else THING
		if _is_shuffled(c):                    # as in an ordinary game: a mountain
			colour = SHUFFLED
			if zoom >= 1:
				over.draw_texture_rect_region(texture_of([OWBook.PICTURE, 0x10, 0]), box, _place_in(0x10), Color(1, 1, 1, 0.65))
		var hidden := not _is_covered(c)
		if zoom < 1:                           # one that is not seen in the game has a hole
			over.draw_rect(box.grow(1), Color.BLACK)
			over.draw_rect(box if zoom > 0.125 else box.grow(0.5), colour)
			if hidden and zoom > 0.125:
				over.draw_rect(box.grow(-box.size.x / 3), Color.BLACK)
		else:                                  # green on a field is seen by its black edge
			over.draw_rect(box.grow(1), Color.BLACK, false, 1.0 if zoom < 2 else 4.0)
			if hidden:                         # ... and only the corners of a frame
				_draw_corners(box, colour, 1.0 if zoom < 2 else 2.0)
			else:
				over.draw_rect(box, colour, false, 1.0 if zoom < 2 else 2.0)
		if is_entrance and from_room != "" and things_at(c).any(func(e: Dictionary) -> bool: return e.get("room") == from_room):
			over.draw_rect(box.grow(3), Color.WHITE, false, 2.0)
			_text(Vector2(box.end.x + 8, box.get_center().y + 4), ed.room_title(from_room))


## Each name in its own colour, and in every patch of it that is in sight the name itself
func _draw_names() -> void:
	if _named != _shown.area_of:
		if _named.is_empty():
			_named.resize(SIZE * SIZE)
			_named.fill(-1)
		for at: int in OWBook.unlike(_named, _shown.area_of):
			_names.set_pixelv(_cell_of(at), colour_of(_shown.area_of[at]))
		_named = _shown.area_of
		_names_shown.update(_names)
		_find_patches()
		_labels_of = []
	over.draw_texture_rect(_names_shown, box_of(Rect2i(0, 0, SIZE, SIZE)), false)
	if _labels_of != [pan, zoom, size]:
		_labels_of = [pan, zoom, size]
		_place_labels()
	for l: Array in _labels:
		_text(l[1], l[0])


## No name has none. The same name can have two numbers.
static func colour_of(number: int) -> Color:
	if number < 0 or OWMapTables.AREA_NAMES[number] == "???":
		return Color.TRANSPARENT
	var i := OWMapTables.AREA_NAMES.find(OWMapTables.AREA_NAMES[number])
	return Color.from_hsv(fposmod(i * 0.381966, 1.0), 0.8 if i % 2 else 0.5, 1.0, 0.6)


func _find_patches() -> void:
	const N := SIZE / 4
	_patches.clear()
	var name_of := PackedInt32Array()          # the first number with this name
	for n: String in OWMapTables.AREA_NAMES:
		name_of.append(OWMapTables.AREA_NAMES.find(n) if n != "???" else -1)
	var left := PackedInt32Array()
	for x in N:
		for y in N:
			var n := _named[(x * 4 + 2) * SIZE + y * 4 + 2]
			left.append(name_of[n] if n >= 0 else -1)
	for from in left.size():
		var n := left[from]
		if n < 0:
			continue
		var all: Array[Vector2] = []
		var next: PackedInt32Array = [from]
		left[from] = -1
		while not next.is_empty():
			var at := next[-1]
			next.remove_at(next.size() - 1)
			@warning_ignore("integer_division")
			var c := Vector2i(at / N, at % N)
			all.append(Vector2(c * 4) + Vector2(2.5, 2.5))
			for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var to := c + d
				if Rect2i(0, 0, N, N).has_point(to) and left[to.x * N + to.y] == n:
					left[to.x * N + to.y] = -1
					next.append(to.x * N + to.y)
		_patches.append([OWMapTables.AREA_NAMES[n].capitalize(), all])
	_patches.sort_custom(func(a: Array, b: Array) -> bool: return a[1].size() > b[1].size())


## The largest patches first; a name that would lie on another one, or is far larger than its patch, is not there.
func _place_labels() -> void:
	_labels.clear()
	var taken: Array[Rect2] = []
	var sight := Rect2(-pan / (TILE * zoom), size / (TILE * zoom))
	for p0: Array in _patches:
		var seen: Array = p0[1].filter(func(c: Vector2) -> bool: return sight.has_point(c))
		var wide := width_of(p0[0])
		if seen.is_empty() or sqrt(seen.size()) * 4 * TILE * zoom < wide / 3:
			continue
		var mid := Vector2.ZERO
		for c: Vector2 in seen:
			mid += c / seen.size()
		var best: Vector2 = seen[0]
		for c: Vector2 in seen:                # the middle of a bay is not in the bay
			if c.distance_squared_to(mid) < best.distance_squared_to(mid):
				best = c
		var at := (px(best) + Vector2(-wide / 2, 4)).round()
		at.x = clampf(at.x, 4, maxf(4, size.x - wide - 4))
		var box := Rect2(at - Vector2(3, 12), Vector2(wide + 6, 17))
		if not taken.any(func(r: Rect2) -> bool: return r.intersects(box)):
			taken.append(box)
			_labels.append([p0[0], at])


func _draw_corners(box: Rect2, colour: Color, wide: float) -> void:
	var by := box.size.x / 3
	for x: int in [0, 1]:
		for y: int in [0, 1]:
			var at := box.position + box.size * Vector2(x, y)
			over.draw_line(at, at + Vector2(by * (1 - 2 * x), 0), colour, wide)
			over.draw_line(at, at + Vector2(0, by * (1 - 2 * y)), colour, wide)


func _draw_brush() -> void:
	if _box.has_area():
		over.draw_rect(box_of(_box), Color(0.4, 0.9, 1), false, 2.0)
	var c := cell(_now)
	if pick.is_valid():                        # the next click draws nothing
		if OWBook.inside(c):
			over.draw_rect(box_of(Rect2i(c, Vector2i.ONE)).grow(1), Color(0.3, 1, 0.3, 0.4))
			over.draw_rect(box_of(Rect2i(c, Vector2i.ONE)).grow(1), Color(0.3, 1, 0.3), false, 2.0)
		return
	if _drag in ["box", "select"]:
		over.draw_rect(box_of(_area(_first, _last)), Color(1, 1, 0, 0.35))
	elif tool == Tool.PAINT and what != OWBook.GROUND:
		if OWBook.inside(c):
			var all := Rect2i(c, Vector2i(piece.w, piece.h))
			for at: Vector2i in _cells(all) if all.get_area() <= GHOST else []:
				if piece.on[(at.y - c.y) * all.size.x + at.x - c.x]:
					over.draw_rect(box_of(Rect2i(at, Vector2i.ONE)), colour_of(area_name) if what == OWBook.NAMES else WALL if what == OWBook.WALLS else BOOTS)
			over.draw_rect(box_of(all), Color(1, 1, 0, 0.9), false, 1.0)
	elif tool == Tool.PAINT and not brush.is_empty():
		var r := Rect2i(c, Vector2i(brush.w, brush.h))
		if _drag == "" and r.get_area() <= GHOST:
			for i: int in brush.tiles.size():
				var at := c + Vector2i(i % int(brush.w), i / int(brush.w))
				if OWBook.inside(at):
					over.draw_texture_rect_region(texture_of(brush.tiles[i]), box_of(Rect2i(at, Vector2i.ONE)), _place_in(_index(brush.tiles[i])), Color(1, 1, 1, 0.6))
		over.draw_rect(box_of(r), Color(1, 1, 0, 0.9), false, 1.0)
	elif OWBook.inside(c):
		over.draw_rect(box_of(Rect2i(c, Vector2i.ONE)), Color(1, 1, 0, 0.9), false, 1.0)


func _draw_marked() -> void:
	var box := box_of(Rect2i(marked.cell, Vector2i.ONE)).grow(3)
	over.draw_rect(box, Color.BLACK, false, 5.0)
	over.draw_rect(box, Color.YELLOW, false, 3.0)
	var i := OWBook.WALKS.find(marked.dir)
	if i >= 0:                                 # an arrow to where he looks
		var way := Vector2([Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN, Vector2i.UP][i])
		var tip := box.get_center() + way * (box.size.x / 2 + 16)
		var side := way.orthogonal() * 8
		over.draw_colored_polygon(PackedVector2Array([tip, tip - way * 12 + side, tip - way * 12 - side]), Color.YELLOW)
	_text(Vector2(box.position.x, box.position.y - 24 if i == 3 else box.position.y - 6), "Link comes out here", Color.YELLOW)


# ------------------------------------------------------------------ mouse
func _gui_input(ev: InputEvent) -> void:
	if not ev is InputEventMouse:
		return
	var was := _now
	_now = ev.position
	if ev is InputEventMouseButton:
		match ev.button_index:
			MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN:
				if ev.pressed:
					_wheel(1 if ev.button_index == MOUSE_BUTTON_WHEEL_UP else -1, ev)
			MOUSE_BUTTON_MIDDLE:               # does nothing while the left one has hold of something
				if ev.pressed and _drag == "":
					_drag = "pan"
				elif not ev.pressed and _drag == "pan":
					_drag = ""
			MOUSE_BUTTON_RIGHT:
				if ev.pressed and _drag == "" and not no_pick() and hand == null:
					_pick(cell(_now))
			MOUSE_BUTTON_LEFT:
				if ev.pressed:
					finish()                   # let go outside the window, or the middle one is still held
					_press(ev.double_click)
				else:
					_move()
					if _drag == "hand":        # only here is it put down
						_drag = ""
						hand.let_go(_moved)
					finish()
		accept_event()
	else:
		if held() and not ev.button_mask & MOUSE_BUTTON_MASK_LEFT:      # let go outside the window
			finish()
		if _drag == "pan" and not ev.button_mask & (MOUSE_BUTTON_MASK_LEFT | MOUSE_BUTTON_MASK_MIDDLE):      # a window got the letting go
			_drag = ""
		if _drag == "pan":
			pan += _now - was
			_place()
		_move()
		_say_where()
	over.queue_redraw()


## As in the room (RoomView._button): larger and smaller around the mouse, with Shift or Ctrl to the side or up and down
func _wheel(up: int, ev: InputEventMouseButton) -> void:
	if ev.shift_pressed or ev.is_command_or_control_pressed():
		pan += (Vector2(80, 0) if ev.shift_pressed else Vector2(0, 80)) * up
		_place()
		_moved = _moved or _drag == "hand"     # another tile is below the mouse now
	else:
		zoom_step(up, ev.position)
	if _drag == "hand" and _moved:             # what it has hold of comes along
		hand.over()


func _press(twice := false) -> void:
	unmark()
	_from = _now
	_held = on_map(_now)
	_first = cell(_now)
	_last = _first
	_moved = false
	if Input.is_key_pressed(KEY_SPACE):
		_drag = "pan"
	elif pick.is_valid():
		if OWBook.inside(_first):
			var then := pick
			pick = Callable()                  # before the call: it may ask for the next place
			_tell("")                          # nobody waits any more, also if a window that opens now is closed again
			then.call(_first)
	elif hand != null:
		_tell("")                              # about what was done last
		_drag = "hand" if hand.press(twice) else "pan" if is_visible_in_tree() else ""      # it may have opened a room
	elif tool == Tool.SELECT:
		_drag = "select"
	elif tool == Tool.PICK:
		_pick(_first)
	elif tool != Tool.ERASE and what == OWBook.GROUND and brush.is_empty():
		_tell("Choose a ground first.", true)
	elif tool != Tool.ERASE and what == OWBook.NAMES and area_name < 0:
		_tell("Choose a name first.", true)
	elif tool == Tool.BOX:
		_drag = "box"
	elif tool == Tool.FILL:
		_fill(_first)
	else:
		_drag = "stroke"
		_begin("Draw" if tool == Tool.PAINT else "Erase")
		_stamp(_first)


## The mouse has hold of something, and is somewhere else now.
func _move() -> void:
	_moved = _moved or _now.distance_to(_from) > HAND
	if _drag == "hand" and _moved:
		hand.over()
		return
	var c := cell(_now)
	if not held() or not _moved or c == _last:
		return
	if _drag == "stroke":
		_stroke_to(c)
	_last = c


## Here Link comes out, and `t` says so at the bottom, until the next click
func mark(c: Vector2i, dir: int, t: String) -> void:
	marked = {"cell": c, "dir": dir}
	look_at_cell(c)
	_tell(t)


func unmark() -> void:
	if not marked.is_empty():
		_tell("")
	marked = {}


## The page is closed: nothing goes on that one does not see any more.
func leave() -> void:
	finish()
	_tell("")
	no_pick()
	unmark()
	_box = Rect2i()


## The click that was waited for will not come. false = none was
func no_pick() -> bool:
	if not pick.is_valid():
		return false
	pick = Callable()
	_tell("Nothing was chosen.")
	return true


## Does the held button do something that is not done yet?
func held() -> bool:
	return _drag in ["stroke", "box", "select", "hand"]


## The button was let go, or something else comes in between: what was drawn so far counts. A thing that the mouse has hold
## of stays where it was.
func finish() -> void:
	var was := _drag
	_drag = ""
	match was:
		"hand":
			hand.give_up()
			if _moved:
				_tell("Nothing is changed.")
		"stroke":
			_end()
		"box":
			_begin("Fill box")
			var r := _area(_first, _last)
			for c: Vector2i in _cells(r):
				_dab(c, _in_pattern(c - r.position))
			_end()
		"select":
			_box = _area(_first, _last).intersection(Rect2i(0, 0, SIZE, SIZE))
			_tell(_of_box(), true)
	over.queue_redraw()


## Esc: as if it had not begun
func give_up() -> void:
	var was := _drag
	_drag = ""
	if was == "stroke":
		_work.clear()
		p.commit()
		_as_before()
	elif was == "hand":
		hand.give_up()
	_tell("Nothing is changed.")
	over.queue_redraw()


func _notification(n: int) -> void:
	if n in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_WM_WINDOW_FOCUS_OUT] and held():
		finish()


## The keys of the map. True = used
func key(ev: InputEventKey) -> bool:
	var ctrl := ev.is_command_or_control_pressed()
	if ev.keycode in [KEY_CTRL, KEY_SHIFT, KEY_ALT, KEY_META]:
		return false
	if held():                                 # the mouse has hold of something: that comes first
		if ev.keycode == KEY_ESCAPE:
			give_up()
		elif ctrl and not ev.keycode in [KEY_Z, KEY_Y] or ev.alt_pressed or ev.keycode in [KEY_F5, KEY_F6]:
			finish()                           # saving and playing take what is there
			return false
		return true
	if hand != null and not ev.keycode in [KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN]:
		return _hand_key(ev, ctrl)
	if what == OWBook.NAMES and (ev.keycode in [KEY_DELETE, KEY_BACKSPACE] or ev.keycode in ([KEY_A, KEY_C, KEY_X, KEY_V] if ctrl else [KEY_S])):
		_tell(ONLY_GROUND)
		return true
	match ev.keycode:
		KEY_ESCAPE:
			if no_pick():
				return true
			if not _box.has_area():
				return false                   # goes back to the room
			_box = Rect2i()
			_tell("")
		KEY_DELETE, KEY_BACKSPACE:
			_empty("Empty", _box)
		KEY_C when ctrl:
			copy()
		KEY_X when ctrl:
			cut()
		KEY_V when ctrl:
			_paste()
		KEY_A when ctrl:
			tool = Tool.SELECT
			_box = Rect2i(0, 0, SIZE, SIZE)
			chosen.emit()
		KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN:
			pan -= {KEY_LEFT: Vector2.LEFT, KEY_RIGHT: Vector2.RIGHT, KEY_UP: Vector2.UP, KEY_DOWN: Vector2.DOWN}[ev.keycode] * 64
			_place()
		_:
			if ctrl or ev.alt_pressed or not TOOL_KEYS.has(ev.keycode):
				return false
			tool = TOOL_KEYS[ev.keycode]
			chosen.emit()
	over.queue_redraw()
	return true


## Nothing is drawn while a tab is in front that takes hold of things. The keys for tiles say so (they are in the menu Edit
## as well), those of the tools do nothing.
func _hand_key(ev: InputEventKey, ctrl: bool) -> bool:
	if ev.keycode == KEY_ESCAPE:
		return no_pick() or hand.key(ev)
	if hand.key(ev):
		return true
	if ctrl and ev.keycode in [KEY_A, KEY_C, KEY_X, KEY_V]:
		_tell(ONLY_GROUND)
		return true
	return false


# ------------------------------------------------------------------ tiles
static func _area(a: Vector2i, b: Vector2i) -> Rect2i:
	return Rect2i(a.min(b), (a - b).abs() + Vector2i.ONE)


## The places of a rectangle that are on the map
static func _cells(r: Rect2i) -> Array:
	r = r.intersection(Rect2i(0, 0, SIZE, SIZE))
	return range(r.get_area()).map(func(i: int) -> Vector2i: return r.position + Vector2i(i % r.size.x, i / r.size.x))


## The tiles of a layer as they are in the map
func _data(layer: String) -> Array:
	var i := OWBook.layer(p, layer)
	if i >= 0:
		return OWBook.map(p).layers[i].data
	var own: Array = p.own(OWBook.PATH).layers # as in the game
	return own[own.find_custom(func(l: Dictionary) -> bool: return l.name == layer)].data


## The number in a layer at `c`, as the stroke has it by now
func _number_at(layer: String, c: Vector2i) -> int:
	var drawn: Dictionary = _work.get(layer, {})
	return drawn[c] if drawn.has(c) else int(_data(layer)[c.y * SIZE + c.x])


func _code_at(c: Vector2i) -> Array:
	var n := _number_at(OWBook.GROUND, c) & SceneLoader.GID_MASK
	if not _codes.has(n):
		_codes[n] = RoomBook.code(RoomBook.banks(OWBook.map(p)), n)
	return _codes[n]


func _begin(label: String) -> void:
	p.begin(label)
	_forget()
	_left_out.clear()


## The numbers of this map: undo, or Tiled, can have changed them since.
func _forget() -> void:
	for known: Dictionary in [_work, _raws, _looks, _codes, _usual]:
		known.clear()


## `layer`: what was drawn on; `words`: what to say of it, else it is said what became of the things that stand there
func _end(layer := what, words := "") -> void:
	var on := _things.keys().filter(func(c: Vector2i) -> bool:
		return _work.keys().any(func(l: String) -> bool: return _work[l].has(c) and _work[l][c] != int(_data(l)[c.y * SIZE + c.x])))
	var walls: Dictionary = _work.get(OWBook.WALLS, {})
	var was := _shown
	var of_keys := words != ""
	for l: String in _work:
		OWBook.put_tiles(p, l, _work[l])
	_work = {}
	p.commit()
	refresh()
	_as_before()                               # where something stands the game may show something else
	if not _left_out.is_empty():
		words += (" " if words != "" else "") + "Water for the boots goes only on Water: not on Shallow water, land or docks. %s left out." \
			% ("1 tile is" if _left_out.size() == 1 else "%d tiles are" % _left_out.size())
	var reach := _reach(on, was)
	if reach != "":
		words += (" " if words != "" else "") + reach
	_tell(words if words != "" else _below(on, layer, walls), of_keys and reach == "")


## What the stroke has put on the screen goes: there is the map again.
func _as_before() -> void:
	for c: Vector2i in _early:
		_as_shown(c)
		_names.set_pixelv(c, colour_of(_shown.area_of[c.x * SIZE + c.y]))
	_early.clear()


func _put(layer: String, c: Vector2i, number: int) -> void:
	if not _work.has(layer):
		_work[layer] = {}
	_work[layer][c] = number


## The number of a tile in this map
func _raw(code: Array) -> int:
	if not _raws.has(code):
		_raws[code] = RoomBook.raw(p, OWBook.PATH, code)
	return _raws[code]


## The number of the wall that belongs to this ground, 0 = none
func _wall_of(code: Array) -> int:
	if not _usual.has(code):
		_usual[code] = OWBook.usual_wall(p, _raw(code))
	return _usual[code]


## Water that Link cannot walk through
func _is_deep(code: Array) -> bool:
	return (code.is_empty() or code[0] == OWBook.WATER) and _wall_of(code) != 0


## One tile of the brush, by its place in it. The eraser leaves deep water, no wall, water that needs no boots.
func _dab(c: Vector2i, i: int) -> void:
	if not OWBook.inside(c) or what != OWBook.GROUND and tool != Tool.ERASE and not piece.on[i]:
		return
	match what:
		OWBook.GROUND:
			_lay(c, [] if tool == Tool.ERASE else brush.tiles[i], i)
		OWBook.WALLS:
			_put(OWBook.WALLS, c, _raw([OWBook.MARKS, 1, 0]) if tool != Tool.ERASE else 0)
			_mark(c, tool != Tool.ERASE and piece.boots[i] and _is_deep(_code_at(c)))
		OWBook.NAMES:
			_put(OWBook.NAMES, c, _raw([OWBook.MARKS, 160 + area_name, 0]) if tool != Tool.ERASE else 0)
		OWBook.BOOTS when tool == Tool.ERASE:
			_mark(c, false)
		OWBook.BOOTS when _is_deep(_code_at(c)) and not _is_covered(c):
			_put(OWBook.WALLS, c, _wall_of(_code_at(c)))       # without one he would not need them
			_mark(c, true)
		_:
			_left_out[c] = true
	if _drag == "stroke":                      # everything else is done at once and seen after that
		_show(c)


## This ground on this tile. A copy has its walls with it, other ground the one that belongs to it. On what is not deep
## water any more nothing is left of the mark: with the boots it would be water again.
func _lay(c: Vector2i, code: Array, i: int) -> void:
	_put(OWBook.GROUND, c, _raw(code))
	var copied: bool = with_wall and tool != Tool.ERASE and brush.has("walls")
	if with_wall:
		_put(OWBook.WALLS, c, (_raw([OWBook.MARKS, 1, 0]) if brush.walls[i] else 0) if copied else _wall_of(code))
	if copied and brush.boots[i] and _is_covered(c):
		_left_out[c] = true
	_mark(c, brush.boots[i] if copied else _number_at(OWBook.BOOTS, c) != 0 and _is_deep(code))


## Water for the boots, or not. With them the game puts water there: a dock would not be seen any more.
func _mark(c: Vector2i, on: bool) -> void:
	on = on and not _is_covered(c)
	if on != (_number_at(OWBook.BOOTS, c) != 0):
		_put(OWBook.BOOTS, c, _raw([OWBook.WATER, OWMapTables.WATER & 255, 0]) if on else 0)


## A tile as the stroke has it. What stands there stays, and may have a word on whether there is a wall: that is seen
## when the stroke is done.
func _show(c: Vector2i) -> void:
	_early[c] = true
	if what == OWBook.NAMES:
		_names.set_pixelv(c, colour_of(area_name) if tool != Tool.ERASE else Color.TRANSPARENT)
		_points = true
	if _is_covered(c):
		return
	var n := _number_at(OWBook.GROUND, c)
	if not _looks.has(n):
		var t := OWMapTables._tile(n, OWMapTables._tilesets(OWBook.map(p)))
		_looks[n] = t.y << 8 | t.x if t.y > OWMapTables.MARKER else OWMapTables.WATER
	_set_tile(c, _looks[n])
	_set_points(c, _number_at(OWBook.WALLS, c) != 0, _number_at(OWBook.BOOTS, c) != 0)


## The place in the brush for one that is so far from where its pattern begins
func _in_pattern(by: Vector2i) -> int:
	var b := _in_hand()
	return posmod(by.y, int(b.h)) * int(b.w) + posmod(by.x, int(b.w))


## What a click puts down: {w, h, ...}
func _in_hand() -> Dictionary:
	return ONE if tool == Tool.ERASE else brush if what == OWBook.GROUND else piece


func _stamp(c: Vector2i) -> void:
	var b := _in_hand()
	for i: int in int(b.w) * int(b.h):
		_dab(c + Vector2i(i % int(b.w), i / int(b.w)), i)


func _stroke_to(c: Vector2i) -> void:
	var n := maxi(absi(c.x - _last.x), absi(c.y - _last.y))
	var step := Vector2i(_in_hand().w, _in_hand().h)
	for i in range(1, n + 1):
		var at := Vector2i((Vector2(_last).lerp(c, float(i) / n)).round())
		if (at.x - _first.x) % step.x == 0 and (at.y - _first.y) % step.y == 0:
			_stamp(at)


## The same ground as at `c`, as far as it goes without a gap, or the same name
func _fill(c: Vector2i) -> void:
	if not OWBook.inside(c):
		return
	_begin("Fill")
	for at: int in _like(c):
		var to := Vector2i(at & 255, at >> 8)
		_dab(to, _in_pattern(to - c))
	_end()


## The places, row by row, that hang together with `c` and have the same ground, and for walls also as much of a wall
func _like(c: Vector2i) -> PackedInt32Array:
	var data := _data(OWBook.GROUND if what != OWBook.NAMES else OWBook.NAMES)
	var walls := _data(OWBook.WALLS)
	var from := c.y * SIZE + c.x
	var free := PackedByteArray()              # with an edge around the map, so that nobody has to look for it
	free.resize((SIZE + 2) * (SIZE + 2))
	for at in SIZE * SIZE:
		if data[at] == data[from] and (what != OWBook.WALLS or walls[at] == walls[from]):
			free[at + (at >> 8) * 2 + SIZE + 3] = 1
	var out: PackedInt32Array = []
	var next: PackedInt32Array = [from + c.y * 2 + SIZE + 3]
	free[next[0]] = 0
	var i := 0
	while i < next.size():
		var at := next[i]
		i += 1
		@warning_ignore("integer_division")
		out.append((at / (SIZE + 2) - 1) * SIZE + at % (SIZE + 2) - 1)
		for to: int in [at - 1, at + 1, at - SIZE - 2, at + SIZE + 2]:
			if free[to] == 1:
				free[to] = 0
				next.append(to)
	return out


## One wants to draw with this.
func take(new: Dictionary) -> void:
	brush = new
	if tool in [Tool.ERASE, Tool.PICK, Tool.SELECT]:
		tool = Tool.PAINT
	over.queue_redraw()
	chosen.emit()


## The ground of this tile becomes the brush, or its name is drawn with.
func _pick(c: Vector2i) -> void:
	if OWBook.inside(c) and what == OWBook.NAMES:
		area_name = _shown.area_of[c.x * SIZE + c.y]
		tool = Tool.PAINT
		chosen.emit()
		if area_name < 0:
			_tell("There is no name here. Choose one.", true)
	elif OWBook.inside(c):
		_forget()
		what = OWBook.GROUND
		tool = Tool.PAINT
		take({"w": 1, "h": 1, "tiles": [_code_at(c)]})
		if _is_covered(c):
			_tell("This is the ground below %s." % words_at(c), true)


## The selected tiles become the brush, whatever is drawn on; their walls and marks go along if "With wall" is on.
## false = there are none
func copy(done := "Copied") -> bool:
	if not _box.has_area():
		_tell("Select tiles first (tool Select, key S).", true)
		return false
	_forget()
	var cells := _cells(_box)
	var new := {"w": _box.size.x, "h": _box.size.y, "tiles": cells.map(_code_at)}
	for k: Array in [["walls", OWBook.WALLS], ["boots", OWBook.BOOTS]] if with_wall else []:
		var data := _data(k[1])
		new[k[0]] = cells.map(func(c: Vector2i) -> bool: return data[c.y * SIZE + c.x] != 0)
	_box = Rect2i()                            # as in a room: Del would empty tiles that may be out of sight
	_clip = {"what": OWBook.GROUND, "tiles": new}
	what = OWBook.GROUND
	tool = Tool.PAINT
	take(new)
	pick = Callable()                          # the next click is for them
	_tell("%s: %d x %d tiles, %s%s. A click puts them down." % [done, brush.w, brush.h,
		"with their walls" if with_wall else "without their walls (\"With wall\" is off)",
		", without what stands on them" if cells.any(func(c: Vector2i) -> bool: return _things.has(c)) else ""], true)
	return true


## A copy is in the hand as soon as it is made. So this only says it, and takes it up again if something else was used since.
func _paste() -> void:
	if _clip.is_empty():
		_tell("Copy tiles first: tool Select (key S), then Ctrl+C.", true)
		return
	_box = Rect2i()
	what = _clip.what
	tool = Tool.PAINT
	if what == OWBook.GROUND:
		take(_clip.tiles)
	else:
		chosen.emit()                          # it lets go of a piece
		piece = _clip.tiles
	pick = Callable()                          # the next click is for them
	_tell("Copied tiles go down with the next click." if what == OWBook.GROUND else "What was cut goes down with the next click.", true)


## The ground, or only the walls, or only the marks: what is drawn on
func cut() -> void:
	var r := _box
	if what == OWBook.GROUND or not r.has_area():
		if copy("Cut"):
			_empty("Cut", r, _said)
		return
	var there := func(layer: String) -> Array:
		var data := _data(layer)
		return _cells(r).map(func(c: Vector2i) -> bool: return data[c.y * SIZE + c.x] != 0)
	var on: Array = there.call(what)
	var walls := what == OWBook.WALLS
	if not true in on:
		_tell("There are no walls in it." if walls else "There is no Water for the boots in it.")
		return
	tool = Tool.PAINT
	chosen.emit()
	piece = {"w": r.size.x, "h": r.size.y, "on": on, "boots": there.call(OWBook.BOOTS)}
	_clip = {"what": what, "tiles": piece}
	_empty("Cut", r, "Cut: the %s of %d x %d tiles. A click puts %s down." % ["walls" if walls else "Water for the boots", r.size.x, r.size.y,
		"them" if walls else "it"])


## The eraser over all of it. A cut (`words`) of the ground takes the marks along, where the eraser leaves water as it is.
func _empty(label: String, r: Rect2i, words := "") -> void:
	if not r.has_area():
		return
	_begin(label)
	var was := tool
	tool = Tool.ERASE
	for c: Vector2i in _cells(r):
		_dab(c, 0)
		if words != "" and what == OWBook.GROUND and with_wall:
			_mark(c, false)
	tool = was
	_end(what, words)
	_box = Rect2i()


## Below at the right: the tile under the mouse, and the name that the pause menu has for it
func _say_where() -> void:
	if _shown == null or not is_visible_in_tree():
		return
	var c := cell(_now)
	var number := _shown.area_of[c.x * SIZE + c.y] if OWBook.inside(c) else -1
	ed._where.text = "%s   %s%s %%" % [OWMapTables.AREA_NAMES[number].capitalize() if number >= 0 else "Overworld",
		"%d, %d   " % [c.x, c.y] if OWBook.inside(c) else "", roundi(zoom * 100)]

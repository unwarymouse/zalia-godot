extends "res://tests/sweep/pass2/editor_values.gd"
## A piece of ground brings its wall along.

var v: RoomView
var w: int
var ground: Array                              # a tile that is a wall in the original ...
var plain: Array                               # ... one that is not
var ledge := ["ts_DungeonA01", 0, 0]           # ... and one that is a platform


func run() -> void:
	var fresh_view := RoomView.new()
	eq("GROUND", "it is on from the start", fresh_view.wall_with, RoomView.Wall.USUAL)
	fresh_view.free()
	eq("GROUND", "a picture under its other name is the same ground", range(256).filter(func(n: int) -> bool: return RoomView.usual(["ts_Natural_1a_BWR", n, 0]) != RoomView.usual(["ts_Natural_1a_WRB", n, 0])), [])
	eq("GROUND", "... and there is ground in it", range(256).any(func(n: int) -> bool: return RoomView.usual(["ts_Natural_1a_BWR", n, 0]) == 1), true)
	eq("GROUND", "no tile is no ground, nor is one of a picture of one's own", [RoomView.usual([]), RoomView.usual(["ts_mine", 5, 0])], [0, 0])
	await fresh()
	await room("_PalcA_3")
	var bank: String = v._banks.filter(func(b: Array) -> bool: return range(256).any(func(n: int) -> bool: return RoomView.usual([b[1], n, 0]) == 1))[0][1]
	ground = [bank, range(256).filter(func(n: int) -> bool: return RoomView.usual([bank, n, 0]) == 1)[0], 0]
	plain = [bank, range(256).filter(func(n: int) -> bool: return RoomView.usual([bank, n, 0]) == 0)[0], 0]
	ledge[1] = range(256).filter(func(n: int) -> bool: return RoomView.usual([ledge[0], n, 0]) == 2)[0]
	await strokes()
	await kinds()
	await painted_over()
	await no_ground()
	await what_is_left()
	await only_the_picture()
	await in_mid_stroke()
	await edges()
	await fills()
	await two_layers()
	await copy_over_ground()
	await copies()
	await passage()
	await cut_and_back()
	await in_front()
	await no_walls()
	await smaller_room()
	await the_list()
	await done()


## The room, with the layer farthest behind Link chosen
func room(n: String) -> void:
	ed.open_room(n)
	await tab(0)
	v = ed.view
	v.wall_with = RoomView.Wall.USUAL
	w = v._size.x
	v.layer = behind()[0]


func behind() -> Array:
	return v._layer_of.filter(func(i: int) -> bool: return str(v.map().layers[i].name).begins_with("BG"))


func wall(c: Vector2i) -> int:
	return RoomBook.walls_of(v.map())[c.y * w + c.x]


func walls(a: Vector2i, n: int) -> Array:
	return range(n).map(func(i: int) -> int: return wall(a + Vector2i(i, 0)))


func tile(i: int, c: Vector2i) -> Array:
	return RoomBook.code(RoomBook.banks(v.map()), int(v.map().layers[i].data[c.y * w + c.x]))


func take(code: Array) -> void:
	v.brush = {"w": 1, "h": 1, "parts": {-1: [code]}}
	v.tool = RoomView.Tool.PAINT


## Free places in a row of the room, and in `deep` rows below it
func free_place(n: int, deep := 1) -> Vector2i:
	for r in range(4, v._size.y - 4 - deep):
		for c in range(4, w - n - 4):
			if range(n * deep).all(func(i: int) -> bool: return wall(Vector2i(c + i % n, r + i / n)) == 0):
				return Vector2i(c, r)
	return Vector2i(-1, -1)


## Undo until nothing is left; how many steps there were
func back() -> int:
	var n := 0
	while ed.p.can_undo():
		ed.p.undo()
		n += 1
	return n


func strokes() -> void:
	var a := free_place(6)
	var b := a + Vector2i(5, 0)
	var before: Dictionary = v.map().duplicate(true)
	take(ground)
	await drag(on(a), on(b))
	eq("GROUND", "a stroke of ground is a floor", walls(a, 6), [1, 1, 1, 1, 1, 1])
	eq("GROUND", "... in the picture of the walls as well", [v._walls[a.y * w + a.x], v._walls[b.y * w + b.x]], [1, 1])
	take(plain)
	await click(on(a))
	eq("GROUND", "a tile that is no ground, drawn over the floor, takes its wall away", walls(a, 2), [0, 1])
	take(ground)
	await click(on(a))
	v.tool = RoomView.Tool.ERASE
	await click(on(b))
	eq("GROUND", "erased with its wall", [wall(b), wall(b - Vector2i(1, 0))], [0, 1])
	for i in 4:
		await press(KEY_Z, true)
	eq("GROUND", "four steps back: picture and walls as before", [v.map() == before, ed.p.can_undo()], [true, false])
	take(ground)
	v.tool = RoomView.Tool.BOX
	await drag(on(a), on(b))
	eq("GROUND", "a box", [wall(a), wall(b)], [1, 1])
	await press(KEY_Z, true)
	v.brush = {"w": 2, "h": 1, "parts": {-1: [ground, plain]}}
	v.tool = RoomView.Tool.PAINT
	await drag(on(a), on(b))
	eq("GROUND", "of several tiles in the brush each has its own", walls(a, 6), [1, 0, 1, 0, 1, 0])
	await press(KEY_X)
	await press(KEY_Y)
	eq("GROUND", "the brush is turned over both ways", [v.brush.parts[-1][1][1], v.brush.parts[-1][1][2]], [ground[1], SceneLoader.FLIP_H | SceneLoader.FLIP_V])
	await click(on(a))
	eq("GROUND", "ground turned over is ground", [tile(v.layer, a + Vector2i(1, 0)) == v.brush.parts[-1][1], walls(a, 2)], [true, [0, 1]])
	eq("GROUND", "each was one step", [back(), v.map() == before], [2, true])


func kinds() -> void:
	var a := free_place(2)
	for k in [[RoomView.Wall.NONE, ground, 0], [RoomView.Wall.PLATFORM, plain, 2], [RoomView.Wall.WALL, plain, 1], [RoomView.Wall.PLATFORM, ground, 2], [RoomView.Wall.USUAL, ground, 1]]:
		v.wall_with = k[0]
		take(k[1])
		await click(on(a))
		eq("GROUND", "%s" % RoomView.Wall.keys()[k[0]], wall(a), k[2])
	v.wall_with = RoomView.Wall.NONE
	v.tool = RoomView.Tool.ERASE
	await click(on(a))
	eq("GROUND", "erasing leaves the wall if only the picture is wanted", [tile(v.layer, a), wall(a)], [[], 1])
	v.wall_with = RoomView.Wall.WALL
	await click(on(a))
	eq("GROUND", "... so does erasing where there is no picture", wall(a), 1)
	take(plain)
	await click(on(a))
	v.tool = RoomView.Tool.ERASE
	await click(on(a))
	eq("GROUND", "erasing takes a wall that was asked for", wall(a), 0)
	v.wall_with = RoomView.Wall.USUAL
	take(ground)
	v.layer = RoomBook.walls_layer(v.map())
	take([RoomBook.MARKER, 2, 0])
	await click(on(a))
	eq("GROUND", "the walls themselves are drawn as before", wall(a), 2)
	v.tool = RoomView.Tool.ERASE
	await click(on(a))
	eq("GROUND", "... and erased", wall(a), 0)
	v.layer = behind()[0]
	back()


## `code` over the places from `a` on, `deep` rows of `n`, with this tool
func put_over(code: Array, a: Vector2i, n: int, deep: int, how: RoomView.Tool) -> void:
	take(code)
	v.tool = how
	match how:
		RoomView.Tool.PAINT:
			v.brush = {"w": 1, "h": deep, "parts": {-1: range(deep).map(func(_i: int) -> Array: return code)}}
			await drag(on(a), on(a + Vector2i(n - 1, 0)))
		RoomView.Tool.BOX:
			await drag(on(a), on(a + Vector2i(n - 1, deep - 1)))
		RoomView.Tool.FILL:
			await click(on(a))


func block(a: Vector2i) -> Array:
	return walls(a, 3) + walls(a + Vector2i(0, 1), 3)


## Undo once: was it the whole of what was done since `before`?
func one_step(before: Dictionary) -> bool:
	ed.p.undo()
	return v.map() == before


## A block that is drawn over with back wall is gone
func painted_over() -> void:
	var a := free_place(3, 2)
	var l := behind()
	for how: RoomView.Tool in [RoomView.Tool.PAINT, RoomView.Tool.BOX, RoomView.Tool.FILL]:
		var named: String = RoomView.Tool.keys()[how]
		v.layer = l[0]
		await put_over(ground, a, 3, 2, RoomView.Tool.BOX)
		var before: Dictionary = v.map().duplicate(true)
		await put_over(plain, a, 3, 2, how)
		eq("GROUND", "%s: drawn over with what is no ground, the walls are gone" % named, [tile(l[0], a + Vector2i(2, 1)), block(a)], [plain, [0, 0, 0, 0, 0, 0]])
		eq("GROUND", "... in one step", one_step(before), true)
		for other: Array in [[ground, 1], [ledge, 2]]:
			v.layer = l[1]
			await put_over(other[0], a, 3, 2, RoomView.Tool.BOX)
			v.layer = l[0]
			await put_over(ground, a, 3, 2, RoomView.Tool.BOX)
			before = v.map().duplicate(true)
			await put_over(plain, a, 3, 2, how)
			var k: int = other[1]
			eq("GROUND", "%s: ground of kind %d on another layer keeps its own wall" % [named, k], [tile(l[0], a), block(a)], [plain, [k, k, k, k, k, k]])
			eq("GROUND", "... in one step", one_step(before), true)
			ed.p.undo()
			ed.p.undo()
		back()


## What is no ground and replaces none changes no wall
func no_ground() -> void:
	var a := free_place(3)
	var l := behind()
	take(ground)
	await click(on(a))
	v.layer = l[1]
	take(plain)
	await click(on(a))
	eq("GROUND", "a bush on a layer of its own leaves the floor alone", [tile(l[1], a), wall(a)], [plain, 1])
	v.tool = RoomView.Tool.ERASE
	await click(on(a))
	eq("GROUND", "... and erased as well", [tile(l[1], a), wall(a)], [[], 1])
	v.layer = RoomBook.walls_layer(v.map())
	take([RoomBook.MARKER, 1, 0])
	await click(on(a + Vector2i(2, 0)))
	v.layer = l[1]
	var got := []
	for i in 2:
		take(plain)
		await click(on(a + Vector2i(2, 0)))
		got.append(wall(a + Vector2i(2, 0)))
	v.tool = RoomView.Tool.ERASE
	await click(on(a + Vector2i(2, 0)))
	eq("GROUND", "a wall drawn by hand stays where no ground was", got + [wall(a + Vector2i(2, 0))], [1, 1, 1])
	v.layer = l[0]
	back()


## Whatever goes, the wall of the ground behind it stays, and is of its kind
func what_is_left() -> void:
	var a := free_place(2)
	var l := behind()
	for other: Array in [[ground, 1], [ledge, 2]]:
		var k: int = other[1]
		for kind: RoomView.Wall in [RoomView.Wall.WALL, RoomView.Wall.PLATFORM, RoomView.Wall.USUAL]:
			var named := "%s before ground of kind %d" % [RoomView.Wall.keys()[kind], k]
			v.wall_with = RoomView.Wall.USUAL
			v.layer = l[0]
			take(other[0])
			await drag(on(a), on(a + Vector2i(1, 0)))
			v.wall_with = kind
			v.layer = l[1]
			take(ledge if k == 1 else ground)
			await drag(on(a), on(a + Vector2i(1, 0)))
			var before: Dictionary = v.map().duplicate(true)
			var now: int = {RoomView.Wall.WALL: 1, RoomView.Wall.PLATFORM: 2, RoomView.Wall.USUAL: 3 - k}[kind]
			eq("GROUND", "%s: the wall that was asked for" % named, walls(a, 2), [now, now])
			v.tool = RoomView.Tool.ERASE
			await click(on(a))
			eq("GROUND", "... erased: that of the ground is left", [tile(l[1], a), walls(a, 2)], [[], [k, now]])
			eq("GROUND", "... in one step", one_step(before), true)
			await select(a, 2)
			await press(KEY_DELETE)
			eq("GROUND", "... Del", [tile(l[1], a), walls(a, 2)], [[], [k, k]])
			eq("GROUND", "... in one step", one_step(before), true)
			v.off_layers = {l[0]: true}
			v.show_layers()
			for shown: bool in [false, true]:
				v.show_walls = shown
				await select(a, 2)
				await press(KEY_X, true)
				eq("GROUND", "... cut, the ground hidden, the walls %s" % ("shown" if shown else "not"), [tile(l[1], a), v.brush.parts.SOLIDS[0][1], walls(a, 2)], [[], now, [k, k]])
				eq("GROUND", "... in one step", one_step(before), true)
			v.show_walls = false
			v.off_layers = {}
			v.show_layers()
			back()
	v.wall_with = RoomView.Wall.USUAL
	var tiles := [ground, ledge, ground]
	for i in 3:
		v.layer = l[i]
		take(tiles[i])
		await click(on(a))
	v.tool = RoomView.Tool.ERASE
	await click(on(a))
	eq("GROUND", "two other layers with ground: the one nearer to Link counts", [tile(l[2], a), wall(a)], [[], 2])
	v.layer = l[0]
	back()


## "Nothing, only the picture": no wall changes, whatever is done
func only_the_picture() -> void:
	var a := free_place(8)
	var b := a + Vector2i(4, 0)
	var l := behind()
	take(ground)
	await drag(on(a), on(a + Vector2i(1, 0)))
	await select(a, 2)
	await press(KEY_C, true)
	var copy: Dictionary = v.brush.duplicate(true)
	v.wall_with = RoomView.Wall.NONE
	await click(on(b))
	eq("GROUND", "a copy made with walls, put down without them", [copy.parts.has("SOLIDS"), tile(l[0], b), walls(b, 2)], [true, ground, [0, 0]])
	v.wall_with = RoomView.Wall.USUAL
	await click(on(b))
	eq("GROUND", "... and with them", walls(b, 2), [1, 1])
	v.wall_with = RoomView.Wall.NONE
	take(plain)
	await click(on(b))
	v.tool = RoomView.Tool.ERASE
	await click(on(b + Vector2i(1, 0)))
	eq("GROUND", "drawn over and erased, the walls stay", [tile(l[0], b), tile(l[0], b + Vector2i(1, 0)), walls(b, 2)], [plain, [], [1, 1]])
	v.show_walls = true
	await select(a, 2)
	await press(KEY_X, true)
	eq("GROUND", "cut: they stay and are not in the copy, shown or not", [tile(l[0], a), v.brush.parts.has("SOLIDS"), walls(a, 2)], [[], false, [1, 1]])
	v.show_walls = false
	await press(KEY_Z, true)
	v.layer = RoomBook.walls_layer(v.map())
	await select(a, 2)
	await press(KEY_X, true)
	eq("GROUND", "the layer Walls itself chosen: they are cut", [v.brush.parts.SOLIDS, walls(a, 2)], [[[RoomBook.MARKER, 1, 0], [RoomBook.MARKER, 1, 0]], [0, 0]])
	await click(on(a))
	eq("GROUND", "... and put down again", walls(a, 2), [1, 1])
	v.layer = l[0]
	v.wall_with = RoomView.Wall.USUAL
	back()


func in_mid_stroke() -> void:
	var a := free_place(4)
	var before: Dictionary = v.map().duplicate(true)
	take(ground)
	var from := on(a)
	move(from)
	button(from, true)
	move(on(a + Vector2i(1, 0)))
	await press(KEY_Z, true)
	move(on(a + Vector2i(3, 0)))
	button(on(a + Vector2i(3, 0)), false)
	await frames()
	eq("GROUND", "Ctrl+Z in the middle of a stroke does nothing to it", [walls(a, 4), range(4).map(func(i: int) -> bool: return tile(v.layer, a + Vector2i(i, 0)) == ground)], [[1, 1, 1, 1], [true, true, true, true]])
	eq("GROUND", "... and it stays one step", [back(), v.map() == before], [1, true])


## A box over the right edge of the room
func edges() -> void:
	var before: Dictionary = v.map().duplicate(true)
	take(ground)
	v.tool = RoomView.Tool.BOX
	v.look_at_px(Vector2(w * 8, 80))
	var at := func(c: Vector2i) -> Vector2: return v.global_position + v.pan + (Vector2(c) + Vector2(0.5, 0.5)) * 8 * v.zoom
	await drag(at.call(Vector2i(w - 3, 10)), at.call(Vector2i(w + 4, 11)))
	var new := range(v._walls.size()).filter(func(i: int) -> bool: return int(v.map().layers[v.layer].data[i]) != int(before.layers[v.layer].data[i]))
	eq("GROUND", "a box over the edge ends at the edge, with its walls", [new, walls(Vector2i(w - 3, 10), 3), walls(Vector2i(w - 3, 11), 3)],
		[[11 * w - 3, 11 * w - 2, 11 * w - 1, 12 * w - 3, 12 * w - 2, 12 * w - 1], [1, 1, 1], [1, 1, 1]])
	var s := RoomBook.walls_layer(before)
	eq("GROUND", "... and nothing else is a wall now", range(v._walls.size()).filter(func(i: int) -> bool: return v.map().layers[s].data[i] != before.layers[s].data[i] and not i in new), [])
	eq("GROUND", "... in one step", [back(), v.map() == before], [1, true])
	# the eraser, down over the lower edge
	var h := v._size.y
	v.look_at_px(Vector2(80, h * 8))
	v.wall_with = RoomView.Wall.WALL
	take(ground)
	await click(at.call(Vector2i(10, h - 1)))
	v.tool = RoomView.Tool.ERASE
	await drag(at.call(Vector2i(10, h - 1)), at.call(Vector2i(10, h + 3)))
	eq("GROUND", "the eraser over the edge ends at the edge, the floor of the room is another layer's", [tile(v.layer, Vector2i(10, h - 1)), wall(Vector2i(10, h - 1)), ed.p._depth], [[], 1, 0])
	eq("GROUND", "... all taken back", [back() > 0, v.map() == before], [true, true])
	v.wall_with = RoomView.Wall.USUAL
	v.fit()


func fills() -> void:
	var a := free_place(4, 3)
	var before: Dictionary = v.map().duplicate(true)
	take(plain)
	v.tool = RoomView.Tool.BOX
	await drag(on(a), on(a + Vector2i(3, 2)))
	take(ground)
	v.tool = RoomView.Tool.FILL
	await click(on(a + Vector2i(1, 1)))
	var s := RoomBook.walls_layer(before)
	var new := range(v._walls.size()).filter(func(i: int) -> bool: return v.map().layers[s].data[i] != before.layers[s].data[i])
	eq("GROUND", "filled with ground: walls there and nowhere else", new, range(12).map(func(i: int) -> int: return (a.y + i / 4) * w + a.x + i % 4))
	eq("GROUND", "... in one step", [back(), v.map() == before], [2, true])
	# as large as can be: the whole of the largest room, up to its edges
	var most := largest()
	await room(most)
	before = v.map().duplicate(true)
	ed.p.put(v.path(), ["layers", v.layer, "data"], RoomBook.empty_data(before))
	take(ground)
	v.tool = RoomView.Tool.FILL
	var took := {}
	for k: RoomView.Wall in [RoomView.Wall.NONE, RoomView.Wall.USUAL]:
		v.wall_with = k
		var t := Time.get_ticks_msec()
		v._fill(Vector2i(0, 0))
		took[k] = Time.get_ticks_msec() - t
		if k == RoomView.Wall.NONE:
			ed.p.undo()
	eq("GROUND", "a whole room of ground", [v._walls.count(1), RoomBook.walls_of(v.map()).count(1)], [v._walls.size(), v._walls.size()])
	take(plain)
	v.tool = RoomView.Tool.FILL
	var t := Time.get_ticks_msec()
	v._fill(Vector2i(0, 0))
	t = Time.get_ticks_msec() - t
	note("%s, %d tiles filled in %d ms, with walls %d ms, walls taken away %d ms" % [most, v._walls.size(), took[RoomView.Wall.NONE], took[RoomView.Wall.USUAL], t])
	var others := behind().slice(1)
	eq("GROUND", "... filled with what is no ground: only the ground of other layers has walls", range(v._walls.size()).filter(func(i: int) -> bool:
		return (v._walls[i] != 0) != others.any(func(l: int) -> bool: return RoomView.usual(tile(l, Vector2i(i % w, i / w))) != 0)), [])
	eq("GROUND", "... taken back", [back(), v.map() == before], [3, true])
	await room("_PalcA_3")


## The largest map of the original is 96 x 128 tiles
func largest() -> String:
	for r: String in RoomBook.all(ed.p):
		var m := RoomBook.map(ed.p, r)
		if int(m.get("width", 0)) * int(m.get("height", 0)) == 96 * 128:
			return r
	return ""


## Ground on two layers at one place: the wall belongs to both
func two_layers() -> void:
	var a := free_place(1)
	var l := behind()
	take(ground)
	for i: int in l.slice(0, 2):
		v.layer = i
		await click(on(a))
	v.tool = RoomView.Tool.ERASE
	await click(on(a))
	eq("GROUND", "one of two pieces of ground erased: the other one is still a floor", [tile(l[1], a), tile(l[0], a), wall(a)], [[], ground, 1])
	v.layer = l[0]
	await click(on(a))
	eq("GROUND", "... the other one as well: no floor", [tile(l[0], a), wall(a)], [[], 0])
	back()


## A piece of back wall, copied and put down over ground
func copy_over_ground() -> void:
	var a := free_place(8)
	var b := a + Vector2i(4, 0)
	var l := behind()
	v.layer = l[0]
	take(plain)
	await drag(on(a), on(a + Vector2i(1, 0)))
	await select(a, 2)
	await press(KEY_C, true)
	var copy: Dictionary = v.brush
	take(ground)
	await drag(on(b), on(b + Vector2i(1, 0)))
	var before: Dictionary = v.map().duplicate(true)
	v.brush = copy
	await click(on(b))
	eq("GROUND", "a copy of back wall over ground: its walls are gone", [tile(l[0], b), walls(b, 2)], [plain, [0, 0]])
	eq("GROUND", "... in one step", one_step(before), true)
	v.layer = l[1]
	take(ledge)
	await click(on(b))
	before = v.map().duplicate(true)
	v.brush = copy
	await click(on(b))
	eq("GROUND", "... but that of the ground on another layer stays", [tile(l[0], b), tile(l[1], b), walls(b, 2)], [plain, ledge, [2, 0]])
	eq("GROUND", "... in one step", one_step(before), true)
	v.wall_with = RoomView.Wall.WALL
	v.layer = l[0]
	take(plain)
	await click(on(a + Vector2i(6, 0)))
	v.brush = copy
	await click(on(a + Vector2i(6, 0)))
	eq("GROUND", "a copy takes no wall away that was not that of ground, whatever is asked for", walls(a + Vector2i(6, 0), 2), [1, 0])
	back()
	# a floor that the table does not know, before a hidden backdrop
	v.wall_with = RoomView.Wall.WALL
	v.layer = l[1]
	take(plain)
	await click(on(a))
	v.wall_with = RoomView.Wall.USUAL
	v.layer = l[0]
	await click(on(a))
	v.off_layers = {l[0]: true}
	v.show_layers()
	await select(a, 1)
	await press(KEY_X, true)
	eq("GROUND", "a hidden backdrop has no wall, so a cut floor before it has its own", [v.brush.parts.get("SOLIDS"), wall(a)], [[[RoomBook.MARKER, 1, 0]], 0])
	v.off_layers = {}
	v.show_layers()
	v.layer = l[0]
	back()


## Copied with the walls, although they are not to be seen
func copies() -> void:
	var before: Dictionary = v.map().duplicate(true)
	var a := free_place(8, 2)
	var l := behind()
	take(ground)
	v.layer = l[0]
	await drag(on(a), on(a + Vector2i(1, 0)))
	var with_floor: Dictionary = v.map().duplicate(true)
	await select(a, 2)
	await press(KEY_C, true)
	eq("GROUND", "a copy has the walls, although they are not shown", [v.show_walls, v.brush.parts.get("SOLIDS")], [false, [[RoomBook.MARKER, 1, 0], [RoomBook.MARKER, 1, 0]]])
	eq("GROUND", "... which the line at the bottom says", ed._status.text, "Copied: 2 x 1 tiles of all layers that are shown, with their walls. A click puts them down.")
	await click(on(a + Vector2i(4, 1)))
	eq("GROUND", "... so ground put down again is ground", [walls(a + Vector2i(3, 1), 4), tile(l[0], a + Vector2i(4, 1))], [[0, 1, 1, 0], ground])
	await press(KEY_Z, true)
	v.wall_with = RoomView.Wall.NONE
	await select(a, 2)
	await press(KEY_C, true)
	eq("GROUND", "only the picture is wanted: a copy without walls", [v.brush.parts.has("SOLIDS"), "walls" in ed._status.text], [false, false])
	v.wall_with = RoomView.Wall.USUAL
	# a bush on another layer before the floor, which is not shown
	take(plain)
	v.layer = l[1]
	await click(on(a))
	var with_bush: Dictionary = v.map().duplicate(true)
	v.off_layers[l[0]] = true
	v.show_layers()
	await select(a, 2)
	await press(KEY_C, true)
	eq("GROUND", "a copy of what stands on ground that is hidden: without that ground's wall", [v.brush.parts.has("SOLIDS"), v.brush.parts.values().any(func(c: Array) -> bool: return c[0] == plain)], [false, true])
	await select(a, 2)
	await press(KEY_X, true)
	eq("GROUND", "... cut: the hidden ground keeps its wall", [tile(l[1], a), tile(l[0], a), walls(a, 2)], [[], ground, [1, 1]])
	await press(KEY_Z, true)
	v.show_walls = true
	await select(a, 2)
	await press(KEY_X, true)
	eq("GROUND", "... the walls shown: they are in the copy, and stay under the ground", [v.brush.parts.has("SOLIDS"), walls(a, 2)], [true, [1, 1]])
	await press(KEY_Z, true)
	v.show_walls = false
	v.layer = RoomBook.walls_layer(v.map())
	await select(a, 2)
	await press(KEY_X, true)
	eq("GROUND", "... the layer Walls itself chosen: they are cut as well", [v.brush.parts.has("SOLIDS"), walls(a, 2)], [true, [0, 0]])
	await press(KEY_Z, true)
	v.layer = l[1]
	eq("GROUND", "... taken back", v.map() == with_bush, true)
	v.off_layers = {l[1]: true}
	v.show_layers()
	await select(a, 2)
	await press(KEY_X, true)
	eq("GROUND", "the bush hidden and the ground cut: its wall goes with it", [tile(l[1], a), tile(l[0], a), walls(a, 2)], [plain, [], [0, 0]])
	await press(KEY_Z, true)
	await press(KEY_Z, true)
	v.off_layers.clear()
	v.show_layers()
	await select(a, 2)
	await press(KEY_X, true)
	eq("GROUND", "ground that is shown is cut with its wall", [tile(l[0], a), walls(a, 2)], [[], [0, 0]])
	await press(KEY_Z, true)
	eq("GROUND", "... taken back", v.map() == with_floor, true)
	v.layer = l[0]
	await select(a, 2)
	await press(KEY_DELETE)
	eq("GROUND", "Del empties the chosen layer, with the walls", [tile(l[0], a), walls(a, 2)], [[], [0, 0]])
	await press(KEY_ESCAPE)
	back()
	eq("GROUND", "all as before", v.map() == before, true)


func select(a: Vector2i, n: int) -> void:
	v.tool = RoomView.Tool.SELECT
	await drag(on(a), on(a + Vector2i(n - 1, 0)))


## Ground without a wall, made on purpose: nothing that goes away before it puts one there
func passage() -> void:
	var a := free_place(2)
	var l := behind()
	for kind: RoomView.Wall in [RoomView.Wall.USUAL, RoomView.Wall.WALL, RoomView.Wall.PLATFORM]:
		v.wall_with = RoomView.Wall.NONE
		for i: int in l.slice(0, 2):
			v.layer = i
			take(ground)
			await drag(on(a), on(a + Vector2i(1, 0)))
		var before: Dictionary = v.map().duplicate(true)
		v.wall_with = kind
		var named: String = RoomView.Wall.keys()[kind]
		v.tool = RoomView.Tool.ERASE
		await click(on(a))
		eq("GROUND", "%s: ground before a passage erased: it stays one" % named, [tile(l[1], a), tile(l[0], a), walls(a, 2)], [[], ground, [0, 0]])
		eq("GROUND", "... in one step", one_step(before), true)
		await select(a, 2)
		await press(KEY_DELETE)
		eq("GROUND", "... Del", [tile(l[1], a), walls(a, 2)], [[], [0, 0]])
		eq("GROUND", "... in one step", one_step(before), true)
		if kind == RoomView.Wall.USUAL:
			take(plain)
			await click(on(a))
			eq("GROUND", "... drawn over with what is no ground", [tile(l[1], a), walls(a, 2)], [plain, [0, 0]])
			eq("GROUND", "... in one step", one_step(before), true)
			take(ground)
			v.layer = l[2]
			await click(on(a))
			eq("GROUND", "... but new ground brings its wall", walls(a, 2), [1, 0])
		back()
	v.wall_with = RoomView.Wall.USUAL
	v.layer = l[0]


## Cut and put down again at the same place, the map is as it was
func cut_and_back() -> void:
	var a := free_place(6, 2)
	var l := behind()
	# on two layers: solid before a platform, a platform before solid, a passage, a bush before ground; and ground alone
	for one: Array in [[[ledge, ground], RoomView.Wall.USUAL], [[ground, ledge], RoomView.Wall.USUAL], [[ground, ground], RoomView.Wall.NONE], [[ground, plain], RoomView.Wall.USUAL], [[ground, []], RoomView.Wall.USUAL]]:
		v.wall_with = one[1]
		for i in 2:
			v.layer = l[i]
			if not one[0][i].is_empty():
				take(one[0][i])
				await click(on(a))
		a.x += 1
	a.x -= 5
	eq("GROUND", "ground on two layers", walls(a, 6), [1, 2, 0, 1, 1, 0])
	v.layer = l[0]
	var before: Dictionary = v.map().duplicate(true)
	for kind: RoomView.Wall in RoomView.Wall.values():
		for off: int in [-1, l[0], l[1]]:
			v.wall_with = kind
			v.off_layers = {off: true} if off >= 0 else {}
			v.layer = l[1] if off == l[0] else l[0]    # on a hidden one nothing is put down
			v.show_layers()
			await select(a, 6)
			await press(KEY_X, true)
			var gone: bool = v.map() != before
			await click(on(a))
			eq("GROUND", "%s, %s: cut and put back" % [RoomView.Wall.keys()[kind], "all layers" if off < 0 else "layer %d hidden" % off], [gone, v.map() == before, v._walls == RoomBook.walls_of(before)], [true, true, true])
			ed.p.undo()
			ed.p.undo()
	v.off_layers = {}
	v.show_layers()
	v.wall_with = RoomView.Wall.USUAL
	await press(KEY_A, true)
	await press(KEY_X, true)
	var left := v._walls.size() - v._walls.count(0)
	await click(on(Vector2i(0, 0)))
	eq("GROUND", "the whole room", [left, v.map() == before], [0, true])
	back()


## Before Link nothing is a wall
func in_front() -> void:
	await room("_WestA_3")
	var a := free_place(2)
	take(ground)
	v.layer = v._layer_of.filter(func(i: int) -> bool: return str(v.map().layers[i].name).begins_with("FG"))[0]
	await click(on(a))
	eq("GROUND", "ground in front of Link is only a picture", [tile(v.layer, a), wall(a)], [ground, 0])
	v.wall_with = RoomView.Wall.WALL
	await click(on(a + Vector2i(1, 0)))
	eq("GROUND", "... whatever is asked for", [tile(v.layer, a + Vector2i(1, 0)), wall(a + Vector2i(1, 0))], [ground, 0])
	v.wall_with = RoomView.Wall.USUAL
	v.layer = behind()[0]
	await click(on(a))
	var was := wall(a)
	v.tool = RoomView.Tool.ERASE
	await click(on(a))
	eq("GROUND", "... so it keeps no wall when the ground behind Link is erased", [was, wall(a)], [1, 0])
	back()
	await room("_PalcA_3")


## A map from another program may lack them
func no_walls() -> void:
	var a := free_place(3)
	var m: Dictionary = v.map()
	var s := RoomBook.walls_layer(m)
	var rest: Array = m.layers.duplicate(true)
	var none: Array = rest[s].data.map(func(_n: float) -> float: return 0.0)
	rest.remove_at(s)
	ed.p.put(v.path(), ["layers"], rest)
	await frames()
	v.layer = behind()[0]
	ed._panels[0].refresh()
	var want: Dictionary = v.map().duplicate(true)
	take(ground)
	await drag(on(a), on(a + Vector2i(2, 0)))
	eq("GROUND", "no layer for walls: the picture is drawn all the same", [range(3).map(func(i: int) -> bool: return tile(v.layer, a + Vector2i(i, 0)) == ground), ed._panels[0]._with.disabled], [[true, true, true], true])
	for i in 3:
		want.layers[v.layer].data[a.y * w + a.x + i] = v.map().layers[v.layer].data[a.y * w + a.x + i]
	eq("GROUND", "... and nothing else", v.map() == want, true)
	await select(a, 3)
	await press(KEY_X, true)
	eq("GROUND", "... and cut", [tile(v.layer, a), ed.p._depth], [[], 0])
	back()
	# the walls are there, but empty, and the map does not name the picture with their marks
	ed.p.begin("")
	ed.p.put(v.path(), ["layers", s, "data"], none)
	ed.p.put(v.path(), ["tilesets"], v.map().tilesets.filter(func(b: Dictionary) -> bool: return not RoomBook.MARKER in b.source))
	ed.p.commit()
	await frames()
	v.layer = behind()[0]
	var before: Dictionary = v.map().duplicate(true)
	take(ground)
	await click(on(a))
	eq("GROUND", "the picture with the marks is added to a map that lacks it", [v.map().tilesets.size() - before.tilesets.size(), walls(a, 3)], [1, [1, 0, 0]])
	v.layer = s
	await click(on(a), MOUSE_BUTTON_RIGHT)
	eq("GROUND", "... and known at once: the right button takes a wall", v.brush.parts[-1][0], [RoomBook.MARKER, 1, 0])
	await press(KEY_Z, true)
	eq("GROUND", "... both taken back in one step", v.map() == before, true)
	back()
	v.layer = behind()[0]


## The selection ends where the room does, also when the room gets smaller under it
func smaller_room() -> void:
	var h := v._size.y
	var whole := Rect2i(0, 0, w, h)
	var sizes: RoomPanel = ed._panels[3]
	v.tool = RoomView.Tool.SELECT
	await press(KEY_A, true)
	eq("GROUND", "everything selected", v._box, whole)
	sizes._resize(w - 32, h - 8)
	await frames()
	eq("GROUND", "the room made smaller: the selection as well", [v._size, v._box], [Vector2i(w - 32, h - 8), Rect2i(0, 0, w - 32, h - 8)])
	await press(KEY_C, true)
	eq("GROUND", "... a copy has the new size", [v.brush.w, v.brush.h, v.brush.parts.values().all(func(c: Array) -> bool: return c.size() == (w - 32) * (h - 8))], [w - 32, h - 8, true])
	var before: Dictionary = v.map().duplicate(true)
	for k: Key in [KEY_X, KEY_DELETE]:
		await press(KEY_A, true)
		v._box = v._box.intersection(Rect2i(8, 8, w, h))
		sizes._resize(w - 64, h - 12)
		await frames()
		var had: Array = v.map().layers[v.layer].data.duplicate()
		await press(k, k == KEY_X)
		var now: Array = v.map().layers[v.layer].data
		var inside := func(i: int) -> bool: return i % (w - 64) >= 8 and i / (w - 64) >= 8
		eq("GROUND", "... %s empties what is left of it, and nothing else" % ("Ctrl+X" if k == KEY_X else "Del"), [ed.p._depth, had != now, now.size(), range(now.size()).filter(func(i: int) -> bool:
			return now[i] != (0.0 if inside.call(i) else had[i]))], [0, true, (w - 64) * (h - 12), []])
		ed.p.undo()
		ed.p.undo()
		await frames()
		eq("GROUND", "... taken back", v.map() == before, true)
	ed.p.undo()
	await frames()
	sizes._resize(w + 32, h + 32)
	await frames()
	await press(KEY_A, true)
	await press(KEY_Z, true)
	eq("GROUND", "a larger size taken back: the selection as well", [v._size, v._box], [Vector2i(w, h), whole])
	v._box = Rect2i(w - 4, 10, 4, 2)
	sizes._resize(w - 32, h)
	await frames()
	var was := v.brush.duplicate(true)
	await press(KEY_C, true)
	eq("GROUND", "a selection that lies wholly outside now is none", [v._box.has_area(), v.brush == was, ed._status.text], [false, true, "Select tiles first (tool Select, key S)."])
	await press(KEY_ESCAPE)
	back()
	await frames()


## The list under the pictures
func the_list() -> void:
	var picker: TilePicker = ed._panels[0]
	picker.refresh()
	var o: OptionButton = picker._with
	eq("GROUND", "the list says what is chosen, behind Link it can be used", [o.get_selected_metadata(), o.disabled], [RoomView.Wall.USUAL, false])
	for i in o.item_count:
		o.select(i)
		o.item_selected.emit(i)
		eq("GROUND", "chosen: " + o.get_item_text(i), v.wall_with, o.get_item_metadata(i))
	v.wall_with = RoomView.Wall.WALL
	picker.refresh()
	eq("GROUND", "chosen elsewhere: the list follows", o.get_selected_metadata(), RoomView.Wall.WALL)
	picker._choose_layer(RoomBook.walls_layer(v.map()))
	eq("GROUND", "on the walls themselves it has nothing to say", o.disabled, true)
	picker._choose_layer(behind()[0])
	eq("GROUND", "... behind Link it has", o.disabled, false)
	v.wall_with = RoomView.Wall.USUAL

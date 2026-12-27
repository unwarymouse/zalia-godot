extends "res://tests/sweep/pass2/editor_values.gd"
## The layers of a copy or a piece in a room that numbers its own otherwise (RoomView.targets)

const B2 := preload("res://tests/sweep/pass2/base.gd")

var v: RoomView
var own: Array                                 # the layers that the room really has


func run() -> void:
	await fresh()
	at_home()
	ed.open_room("_PalcA_4")
	await tab(0)
	v = ed.view
	own = v.map().layers.duplicate(true)
	same_place()
	nearest()
	in_order()
	what_it_does()
	hidden_ones()
	walls()
	ed.p.undo()
	await with_the_mouse()
	await as_a_piece()
	await after_undo()
	await odd_ids()
	await done()


## The room with these layers, from back to front; its walls and tables stay where they are
func make(names: Array) -> void:
	while ed.p.can_undo():
		ed.p.undo()
	var list := names.map(func(n: String) -> Dictionary: return RoomBook.new_layer(v.map(), n))
	ed.p.put(v.path(), ["layers"], list + own.filter(func(l: Dictionary) -> bool: return not RoomBook.is_drawn(l)))


## Where the parts of a brush go in a room with these layers, by their names there; "-" = nowhere. `hidden` = the numbers
## of the layers that are not shown
func into(names: Array, parts: Array, hidden := []) -> Array:
	make(names)
	v.off_layers = {}
	for i: int in hidden:
		v.off_layers[i] = true
	var brush := {}
	for k in parts:
		brush[k] = [[]]
	var to := v.targets(brush)
	eq("LAYER", "every part is asked for", to.keys(), parts)
	return to.values().map(func(i: int) -> String: return str(v.map().layers[i].name) if i >= 0 else "-")


## Back into the room it was copied from: each part to its own layer, in whatever room
func at_home() -> void:
	var rooms := RoomBook.all(ed.p)
	var bad := []
	v = ed.view
	for n in rooms.size():
		if n % 15 != 0 and rooms[n] != "_WestA_3":
			continue
		v.open(ed.p, rooms[n])
		var brush := {}
		for i: int in v._layer_of + [RoomBook.walls_layer(v.map())]:
			brush[RoomView._key_of(v.map(), i)] = [[]]
		if v.targets(brush).values() != v._layer_of + [RoomBook.walls_layer(v.map())] or v.remarks(v.targets(brush)) != "":
			bad.append(rooms[n])
	eq("LAYER", "in its own room every part goes where it was", bad, [])
	v.open(ed.p, "_PalcA_4")
	own = v.map().layers.duplicate(true)
	eq("LAYER", "... two layers of one name as well", into(["BG0704", "BG0704", "FG0201"], ["BG0704", "BG0704\n1", "FG0201"]), ["BG0704", "BG0704", "FG0201"])
	eq("LAYER", "... each to its own", v.targets({"BG0704\n1": [[]], "BG0704": [[]]}).values(), [1, 0])


func same_place() -> void:
	eq("LAYER", "the same name first, whatever comes before it in the copy", into(["BG0701", "BG0301", "BG0302"], ["BG0304", "BG0301", "BG0302", "BG0701"]), ["-", "BG0301", "BG0302", "BG0701"])
	eq("LAYER", "then the same place, though the colours are others", into(["BG0701", "BG0402", "BG0301"], ["BG0401"]), ["BG0402"])
	eq("LAYER", "two at one place do not go onto one layer", into(["BG0701", "BG0304", "BG0101"], ["BG0301", "BG0302"]), ["BG0304", "BG0101"])
	eq("LAYER", "... one has no place if there is no other", into(["BG0304", "FG0101"], ["BG0301", "BG0302"]), ["BG0304", "-"])
	eq("LAYER", "... nor, with one of them full of spikes, into those", into(["BG0701", "BG0303", "BG0304, SPIKE01_01"], ["BG0301", "BG0302"]), ["BG0303", "BG0701"])
	eq("LAYER", "two of one name where only one is", into(["BG0704", "BG0201"], ["BG0704", "BG0704\n1"]), ["BG0704", "BG0201"])
	eq("LAYER", "only the second of them", into(["BG0701", "BG0201"], ["BG0704\n1"]), ["BG0701"])
	eq("LAYER", "... where two are at that place: the second", into(["BG0701", "BG0702"], ["BG0704\n1"]), ["BG0702"])


func nearest() -> void:
	eq("LAYER", "the nearest depth", [into(["BG0801", "BG0401", "BG0201"], ["BG0501"]), into(["BG0801", "BG0401", "BG0201"], ["BG0701"]), into(["BG0801", "BG0401", "BG0201"], ["BG0101"])], [["BG0401"], ["BG0801"], ["BG0201"]])
	eq("LAYER", "equally near: the same colours", [into(["BG0601", "BG0402"], ["BG0502"]), into(["BG0601", "BG0402"], ["BG0501"])], [["BG0402"], ["BG0601"]])
	eq("LAYER", "... 01 and 05 are the same", into(["BG0602", "BG0401"], ["BG0505"]), ["BG0401"])
	eq("LAYER", "... but not if they stand in another order", into(["BG0601, PERMUT_02", "BG0401"], ["BG0501"]), ["BG0401"])
	eq("LAYER", "... colours do not make up for a larger distance", into(["BG0702", "BG0401"], ["BG0502"]), ["BG0401"])
	eq("LAYER", "equally near, no colours to tell them apart: the one farther back", into(["BG0601", "BG0401"], ["BG0502"]), ["BG0601"])
	eq("LAYER", "behind Link stays behind him, before him before him", into(["BG0501", "FG0501"], ["FG0401", "BG0401"]), ["FG0501", "BG0501"])
	eq("LAYER", "... or has no place", [into(["BG0501", "BG0401"], ["FG0401"]), into(["FG0501"], ["BG0501"])], [["-"], ["-"]])


func in_order() -> void:
	eq("LAYER", "what is farther back stays so, even if other colours were nearer", into(["BG0601", "BG0402"], ["BG0502", "BG0201"]), ["BG0601", "BG0402"])
	eq("LAYER", "... all of them together as near as can be", into(["BG0901", "BG0601", "BG0501", "BG0201"], ["BG0701", "BG0401", "BG0301"]), ["BG0601", "BG0501", "BG0201"])
	eq("LAYER", "... also beside those that have their own place", into(["BG0601", "BG0701", "BG0201"], ["BG0701", "BG0501"]), ["BG0701", "BG0201"])
	eq("LAYER", "... but better out of order than nowhere", into(["BG0601", "BG0501"], ["BG0701", "BG0601"]), ["BG0501", "BG0601"])
	eq("LAYER", "more parts than layers: as many as there is room for", into(["BG0701", "BG0201"], ["BG0901", "BG0801", "BG0301"]), ["-", "BG0701", "BG0201"])


## Water, spikes and the like: Link would drown in a bush
func what_it_does() -> void:
	var water := "FG0403, LIQUID_01 DIR_01 SPEED_02"
	eq("LAYER", "a bush does not go into the water, however near", into([water, "FG0801"], ["FG0501"]), ["FG0801"])
	for n: String in [water, "FG0401, SPIKE01_01", "FG0401,  BREAK__02", "FG0401, HIDDEN_01", "FG0401, BURNABLE_01", "FG0401, VISIBLE_00"]:
		eq("LAYER", "... rather nowhere: " + n.substr(7).strip_edges(), into([n], ["FG0501"]), ["-"])
	eq("LAYER", "... what only says what it shows does no harm", into(["FG0401, PILLAR01_01"], ["FG0501"]), ["FG0401, PILLAR01_01"])
	eq("LAYER", "... nor onto spikes at its own depth", [into(["BG0304, SPIKE01_01", "BG0303"], ["BG0301"]), into(["BG0304, SPIKE01_01", "BG0101"], ["BG0301"]), into(["BG0304, SPIKE01_01"], ["BG0301"])],
		[["BG0303"], ["BG0101"], ["-"]])
	eq("LAYER", "... nor into the water there", [into([water, "FG0501"], ["FG0402"]), into([water], ["FG0402"])], [["FG0501"], ["-"]])
	eq("LAYER", "spikes go onto spikes there, and onto a layer of the same name in any case", [into(["BG0702", "BG0304, SPIKE01_01"], ["BG0301, SPIKE01_01"]), into(["FG0501", water], [water])],
		[["BG0304, SPIKE01_01"], [water]])
	eq("LAYER", "the second layer of a name does the same as the first", into(["BG0701, SPIKE01_01", "BG0201"], ["BG0304, SPIKE01_01\n1"]), ["BG0701, SPIKE01_01"])
	eq("LAYER", "... in the same colours", into(["BG0601", "BG0401, PERMUT_02"], ["BG0501, PERMUT_02\n1"]), ["BG0401, PERMUT_02"])
	eq("LAYER", "water goes to water, though another layer is nearer", into(["FG0601", water], ["FG0701, LIQUID_01 DIR_02 SPEED_08"]), [water])
	eq("LAYER", "... or is only a picture", into(["FG0601", "FG0403, SPIKE01_01"], ["FG0701, LIQUID_01 DIR_02 SPEED_08"]), ["FG0601"])


## Tiles that land on a hidden layer are not to be seen: only if there is no other, or if it has the same name
func hidden_ones() -> void:
	eq("LAYER", "a hidden layer is worse than one that is shown", [into(["BG0601", "BG0401"], ["BG0501"], [0]), into(["BG0601", "BG0101"], ["BG0501"], [0])], [["BG0401"], ["BG0101"]])
	eq("LAYER", "... though it is at the same depth", into(["BG0701", "BG0402"], ["BG0401"], [1]), ["BG0701"])
	eq("LAYER", "... or the order is another then", into(["BG0601", "BG0701", "BG0201"], ["BG0701", "BG0501"], [2]), ["BG0701", "BG0601"])
	eq("LAYER", "... but better than none", [into(["BG0701", "BG0402"], ["BG0701", "BG0401"], [1]), v.remarks({"BG0701": 0, "BG0401": 1})], [["BG0701", "BG0402"], "1 layer lands on a hidden one."])
	eq("LAYER", "the same name counts, hidden or not, and that is said", [into(["BG0701", "BG0402"], ["BG0402"], [1]), v.remarks({"BG0402": 1})], [["BG0402"], "1 layer lands on a hidden one."])
	eq("LAYER", "both, in words", [into(["BG0701", "BG0402"], ["BG0601", "BG0501"], [0, 1]), v.remarks({"BG0601": 0, "BG0501": 1})],
		[["BG0701", "BG0402"], "2 layers lie at another depth here. 2 layers land on hidden ones."])
	v.off_layers = {}


func walls() -> void:
	var s: String = own.filter(func(l: Dictionary) -> bool: return str(l.name).begins_with("SOLIDS"))[0].name
	var table: String = own.filter(func(l: Dictionary) -> bool: return str(l.name).begins_with("palette"))[0].name
	eq("LAYER", "walls to the walls, and nothing else into them or into a table", into(["BG0701"], ["BG0701", "BG0601", table, "XX99", "SOLIDS"]), ["BG0701", "-", "-", "-", s])
	v.layer = 0
	eq("LAYER", "a tile from the list goes onto the chosen layer", [v.targets({-1: [[]]}), v.remarks({-1: 0})], [{-1: 0}, ""])
	make(["BG0701", "BG0601"])
	eq("LAYER", "... which is taken then", v.targets({"BG0701": [[]], -1: [[]]}), {"BG0701": 1, -1: 0})
	make(["BG0701"])
	ed.p.put(v.path(), ["layers"], v.map().layers.filter(func(l: Dictionary) -> bool: return RoomBook.is_drawn(l)))
	eq("LAYER", "no layer for walls: they have no place", v.targets({"SOLIDS": [[]], "BG0601": [[]]}), {"SOLIDS": -1, "BG0601": 0})
	eq("LAYER", "how many lie at another depth, in words", [v.remarks({"SOLIDS": -1, "BG0702": 0}), v.remarks({"BG0601": 0}), v.remarks({"BG0601": 0, "BG0501": 0, "BG0401": -1})],
		["", "1 layer lies at another depth here.", "2 layers lie at another depth here."])
	make([])


func tile(i: int, c: Vector2i) -> Array:
	return RoomBook.code(RoomBook.banks(v.map()), int(v.map().layers[i].data[c.y * v._size.x + c.x]))


func with_the_mouse() -> void:
	make(["BG0801", "BG0402", "FG0301"])
	await frames()
	v.wall_with = RoomView.Wall.NONE
	var pic: String = v._banks[0][1]
	var codes := [[pic, 17, 0], [pic, 18, 0], [pic, 19, 0]]
	var before: Dictionary = v.map().duplicate(true)
	var put := func(names: Array) -> void:
		v.brush = {"w": 1, "h": 1, "parts": {}}
		for i in names.size():
			v.brush.parts[names[i]] = [codes[i]]
		v.tool = RoomView.Tool.PAINT
	var a := Vector2i(12, 8)
	put.call(["BG0701", "BG0301", "FG0301"])
	move(on(a))
	await frames()
	eq("LAYER", "the brush shows all of them, in the colours of the layers here", v._ghost.get_children().map(func(l: TileMapLayer) -> Array: return [l.material, l.get_cell_atlas_coords(Vector2i.ZERO)]),
		range(3).map(func(i: int) -> Array: return [v.colors_of(i), Vector2i(1 + i, 1)]))
	await click(on(a))
	eq("LAYER", "a click puts each on its layer", range(3).map(func(i: int) -> Array: return tile(i, a)), codes)
	eq("LAYER", "... and says that two have another depth", ed._status.text, "2 layers lie at another depth here.")
	await press(KEY_Z, true)
	eq("LAYER", "... in one step", [v.map() == before, ed.p.can_undo()], [true, true])
	put.call(["BG0701", "XX99"])
	await click(on(a))
	eq("LAYER", "one without a place, one at another depth: both are said", ["1 layer of the copy" in ed._status.text, "1 layer lies at another depth here." in ed._status.text], [true, true])
	await press(KEY_Z, true)
	put.call(["BG0801", "BG0402"])
	ed.say("")
	await click(on(a))
	eq("LAYER", "all as it was: nothing to say", ed._status.text, "")
	await press(KEY_Z, true)
	put.call(["BG0701"])
	v.layer = 1
	move(on(a))
	await frames()
	var on_layer := func() -> int: return range(3).filter(func(i: int) -> bool: return (v._ghost.get_child(0) as TileMapLayer).material == v.colors_of(i))[0]
	var first: int = on_layer.call()
	ed._panels[0]._hide(0)
	await frames()
	eq("LAYER", "a layer is hidden: the brush goes to another one, and shows it", [first, on_layer.call()], [0, 1])
	await click(on(a))
	eq("LAYER", "... and so does the click", [tile(0, a), tile(1, a)], [[], codes[0]])
	await press(KEY_Z, true)
	ed._panels[0]._hide(0)
	v.layer = 0
	v.tool = RoomView.Tool.BOX
	await drag(on(a), on(a + Vector2i(1, 0)))
	eq("LAYER", "a box takes the part that belongs to the chosen layer here", [tile(0, a), tile(0, a + Vector2i(1, 0))], [codes[0], codes[0]])
	await press(KEY_Z, true)
	put.call(["BG0701"])
	move(on(a))
	await frames()
	var list: Array = v.map().layers.duplicate(true)
	list[0].name = "BG0804"
	ed.p.put(v.path(), ["layers"], list)
	await frames()
	eq("LAYER", "the layer gets other colours: so does the brush", v._ghost.get_child(0).material == v.colors_of(0), true)
	# the second layer of the room is the first of the brush
	make(["BG0601", "BG0701"])
	var pics := v.pictures_of({"w": 1, "h": 1, "parts": {"BG0701": [codes[0]], "BG0601": [codes[1]]}})
	eq("LAYER", "drawn in the order that they have here", pics.map(func(l: TileMapLayer) -> Material: return l.material), [v.colors_of(0), v.colors_of(1)])
	for l in pics:
		l.free()
	while ed.p.can_undo():
		ed.p.undo()


## The window of the pieces says it before anything is put down.
func as_a_piece() -> void:
	PieceBook.file = SaveGame.dir + "pieces.json"
	make(["BG0801", "BG0402"])
	var part: Object = ed.more.get("pieces")
	var code := [v._banks[0][1], 17, 0]
	PieceBook.keep("Two", {"w": 1, "h": 1, "parts": {"BG0701": [code], "BG0301": [code]}})
	PieceBook.keep("Three", {"w": 1, "h": 1, "parts": {"BG0801": [code], "BG0601": [["ts_Nowhere", 5, 0]], "BG0401": [code], "FG0101": [code]}})
	await choose("Edit", "Pieces...")
	eq("LAYER", "a piece: the window says it", part._text.text, "Without walls. 2 layers lie at another depth here.")
	part.use()
	eq("LAYER", "... and Use", ed._status.text, "A click puts Two down. 2 layers lie at another depth here.")
	v.off_layers = {0: true}
	part._show()
	eq("LAYER", "... and that one of them is hidden", part._text.text, "Without walls. 2 layers lie at another depth here. 1 layer lands on a hidden one.")
	v.off_layers = {}
	part.list.select(1)
	part._show()
	eq("LAYER", "a layer without a place, and one with tiles that nobody knows: it takes no place away", part._text.text,
		"Without walls. This room has no place for 1 of its 4 layers. The tiles of ts_Nowhere are left out: this adventure does not have that picture.")
	# with the unknown one BG0601 would have to go to BG0402, without it it goes to BG0801
	PieceBook.keep("Four", {"w": 1, "h": 1, "parts": {"BG0701": [["ts_Nowhere", 5, 0]], "BG0601": [code]}})
	part.fill()
	part.list.select(2)
	part._show()
	var shown: Array = part._pic.get_children().slice(1).map(func(l: TileMapLayer) -> Array: return [l.material, l.get_used_cells().size()])
	part.window.hide()
	part.use()
	await click(on(Vector2i(12, 8)))
	eq("LAYER", "a click puts the known layer down here", [tile(0, Vector2i(12, 8)), tile(1, Vector2i(12, 8))], [code, []])
	eq("LAYER", "... and the window shows it there, and no other", shown, [[v.colors_of(0), 1]])
	while ed.p.can_undo():
		ed.p.undo()


## The layer that is drawn on and the hidden ones, by their names; "walls" = that one is chosen or hidden
func chosen_and_hidden() -> Array:
	var name_of := func(i: int) -> String: return "walls" if i == RoomBook.walls_layer(v.map()) else str(v.map().layers[i].name) if i >= 0 else "none"
	return [name_of.call(v.layer), v.off_layers.keys().map(name_of)]


## In a map written by hand a layer may have a word as its id, or none.
func odd_ids() -> void:
	const L := "E4"
	var errs := B2.Errs.new()
	ed.open_room("_PalcA_3")
	ed.open_room("_WestA_3")
	await tab(0)
	var names: Array = v._layer_of.map(func(i: int) -> String: return str(v.map().layers[i].name))
	var layer_named := func(n: String) -> int: return v.map().layers.find_custom(func(l: Dictionary) -> bool: return str(l.name) == n)
	var list: Array = v.map().layers.duplicate(true)
	list[layer_named.call(names[0])].id = "5"
	list[layer_named.call(names[1])].id = 5
	list[layer_named.call(names[2])].erase("id")
	OS.add_logger(errs)
	ed.p.put(v.path(), ["layers"], list)
	await frames()
	var picker: TilePicker = ed._panels[0]
	for k in 3:
		v.off_layers.clear()
		picker._choose_layer(layer_named.call(names[k]))
		picker._hide(layer_named.call(names[(k + 1) % 3]))
		var more: Array = v.map().layers.duplicate()
		more.insert(0, RoomBook.new_layer(v.map(), "BG0901"))
		ed.p.put(v.path(), ["layers"], more)
		await frames()
		eq(L, "%s is chosen, another one hidden, and a layer comes before them" % names[k], chosen_and_hidden(), [names[k], [names[(k + 1) % 3]]])
		await press(KEY_Z, true)
		eq(L, "... taken back", chosen_and_hidden(), [names[k], [names[(k + 1) % 3]]])
	var fewer: Array = v.map().layers.duplicate()
	fewer.remove_at(layer_named.call(names[0]))
	v.off_layers.clear()
	picker._hide(layer_named.call(names[0]))
	ed.p.put(v.path(), ["layers"], fewer)
	await frames()
	eq(L, "the one with the word 5 is hidden and deleted: the one with the number 5 is not hidden for it", chosen_and_hidden()[1], [])
	OS.remove_logger(errs)
	eq(L, "... all without a script error", errs.take(), [])
	while ed.p.can_undo():
		ed.p.undo()


## The numbers of the layers change with every new, deleted or moved one. What was chosen or hidden is still that layer.
func after_undo() -> void:
	const L := "G3-03"
	ed.open_room("_PalcA_3")                   # away and back: nothing is chosen or hidden there
	ed.open_room("_WestA_3")
	await tab(0)
	var picker: TilePicker = ed._panels[0]
	var names: Array = v._layer_of.map(func(i: int) -> String: return str(v.map().layers[i].name))
	var layer_named := func(n: String) -> int: return v.map().layers.find_custom(func(l: Dictionary) -> bool: return str(l.name) == n)
	eq(L, "(the layers of the room)", [names.size() > 2, names.all(func(n: String) -> bool: return names.count(n) == 1)], [true, true])
	var low: String = names[0]
	var top: String = names[-1]
	var seen := func() -> Array: return range(v._drawn.size()).filter(func(k: int) -> bool: return not v._drawn[k].visible).map(func(k: int) -> String: return str(v.map().layers[v._layer_of[k]].name))
	var change := func(depth: int) -> void:
		picker._ask_layer(true)
		picker._new.depth.value = depth
		picker._dialog.hide()
		picker._make_layer()
	# changed: it moves among the others
	var second: String = names[1]
	picker._choose_layer(layer_named.call(second))
	change.call(9)
	await frames()
	var moved: String = chosen_and_hidden()[0]
	eq(L, "a layer gets another depth: it is still the chosen one", [moved.substr(0, 4), moved.substr(4), v.layer < names.size()], [second.left(2) + "09", second.substr(4), true])
	await press(KEY_Z, true)
	eq(L, "... after Ctrl+Z too", chosen_and_hidden(), [second, []])
	await press(KEY_Y, true)
	eq(L, "... and after Ctrl+Y", chosen_and_hidden(), [moved, []])
	await press(KEY_Z, true)
	# a new one, with another one hidden
	picker._choose_layer(layer_named.call(low))
	picker._hide(layer_named.call(top))
	var fresh_one := func(depth: int) -> void:
		picker._ask_layer()
		picker._new.place.select(0)
		picker._new.depth.value = depth
		picker._new.colors.value = 1
		picker._new.what.select(0)
		picker._dialog.hide()
		picker._make_layer()
	fresh_one.call(9)
	await frames()
	eq(L, "a new layer: it is chosen, and the hidden one stays hidden", [chosen_and_hidden(), seen.call()], [["BG0901", [top]], [top]])
	picker._hide(layer_named.call(low))
	await press(KEY_Z, true)
	eq(L, "... taken back: the layer from before is chosen, the same ones are hidden, and not the walls", [chosen_and_hidden(), seen.call()], [[low, [top, low]], [low, top]])
	eq(L, "... and that is what the list says", range(picker._layers.item_count).filter(func(k: int) -> bool: return picker._layers.get_item_text(k).ends_with("(hidden)")).map(func(k: int) -> String: return str(v.map().layers[picker._of[k]].name)).filter(func(n: String) -> bool: return not n.begins_with("SOLIDS")), [top, low])
	await press(KEY_Y, true)
	eq(L, "... made again: it is chosen again", [chosen_and_hidden(), seen.call()], [["BG0901", [top, low]], [low, top]])
	picker._hide(v.layer)
	await press(KEY_Z, true)
	await press(KEY_Y, true)
	eq(L, "a hidden one that is taken back and made again is hidden again", chosen_and_hidden()[1].has("BG0901"), true)
	await press(KEY_Z, true)
	fresh_one.call(9)
	await frames()
	eq(L, "... a new one in its place is shown", [v.layer, chosen_and_hidden()], [layer_named.call("BG0901"), ["BG0901", [top, low]]])
	await press(KEY_Z, true)
	picker._hide(layer_named.call(low))
	picker._hide(layer_named.call(top))
	# deleted
	picker._choose_layer(layer_named.call(top))
	picker._choose_layer(layer_named.call(low))
	picker._hide(layer_named.call(second))
	picker._delete()
	await frames()
	eq(L, "the chosen one is deleted: another one is, the same one is hidden", [layer_named.call(low), chosen_and_hidden(), seen.call()], [-1, [top, [second]], [second]])
	await press(KEY_Z, true)
	eq(L, "... it is there again, and chosen", [chosen_and_hidden(), seen.call()], [[low, [second]], [second]])
	await press(KEY_Y, true)
	eq(L, "... deleted again", chosen_and_hidden(), [top, [second]])
	await press(KEY_Z, true)
	# the walls
	picker._choose_layer(RoomBook.walls_layer(v.map()))
	var m: Dictionary = v.map()
	var list: Array = m.layers.duplicate()
	list.insert(0, RoomBook.new_layer(m, "BG0901"))
	ed.p.put(v.path(), ["layers"], list)
	await frames()
	eq(L, "the walls are chosen: they stay so", chosen_and_hidden(), ["walls", [second]])
	await press(KEY_Z, true)
	eq(L, "... after Ctrl+Z too", chosen_and_hidden(), ["walls", [second]])
	# drawing goes where the list says
	v.off_layers.clear()
	v.show_layers()
	picker._choose_layer(layer_named.call(second))
	change.call(9)
	await press(KEY_Z, true)
	var pic: String = v._banks[0][1]
	v.brush = {"w": 1, "h": 1, "parts": {-1: [[pic, 17, 0]]}}
	v.tool = RoomView.Tool.PAINT
	var c := Vector2i(12, 8)
	await click(on(c))
	eq(L, "a stroke after that goes onto the same layer", v._layer_of.filter(func(i: int) -> bool: return tile(i, c) == [pic, 17, 0]).map(func(i: int) -> String: return str(v.map().layers[i].name)), [second])
	ed.open_room("_PalcA_3")
	eq(L, "another room begins with its own", [chosen_and_hidden()[1], v._wanted, v.layer], [[], [], v._layer_of[-1]])
	while ed.p.can_undo():
		ed.p.undo()

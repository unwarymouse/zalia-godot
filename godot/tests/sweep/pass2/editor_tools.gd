extends "res://tests/sweep/pass2/editor_values.gd"
## The tool in use is blue (the user, 2026-12-25), and so is what goes into the walls.

var picker: TilePicker


func run() -> void:
	await fresh()
	ed.open_room("_WestA_00")
	await tab(0)
	picker = ed.find_children("*", "TilePicker", true, false)[0]
	await frames()
	var v := ed.view
	var names := {RoomView.Tool.PAINT: "Draw", RoomView.Tool.ERASE: "Erase", RoomView.Tool.FILL: "Fill", RoomView.Tool.BOX: "Box", RoomView.Tool.PICK: "Pick", RoomView.Tool.SELECT: "Select"}
	eq("TOOLS", "from the start one is blue: the one in use", blue(), [names[v.tool]])
	var place: Array = picker._tools.values().map(func(b: Button) -> Rect2: return b.get_global_rect())
	for t in names:
		await click(picker._tools[t].get_global_rect().get_center())
		eq("TOOLS", "%s, by the mouse" % names[t], [v.tool, blue()], [t, [names[t]]])
		await click(picker._tools[t].get_global_rect().get_center())
		eq("TOOLS", "%s, clicked again: still in use" % names[t], [v.tool, blue()], [t, [names[t]]])
	eq("TOOLS", "none of them moves or grows", picker._tools.values().map(func(b: Button) -> Rect2: return b.get_global_rect()), place)
	for k in {KEY_B: "Draw", KEY_E: "Erase", KEY_G: "Fill", KEY_R: "Box", KEY_I: "Pick", KEY_S: "Select"}.keys():
		v.grab_focus()
		await press(k)
		eq("TOOLS", "%s, by its key" % OS.get_keycode_string(k), blue(), [names[v.tool]])
	v.layer = v._layer_of[0]
	picker.refresh()
	v.tool = RoomView.Tool.PICK
	v._pick(Vector2i(90, 28))
	await frames()
	eq("TOOLS", "a tile was picked: Draw is in use by itself", [v.tool, blue()], [RoomView.Tool.PAINT, ["Draw"]])
	# into the walls
	picker._choose_layer(RoomBook.walls_layer(v.map()))
	await frames()
	eq("TOOLS", "the walls chosen: Wall goes into them", kinds(), ["Wall"])
	await click(picker._walls.get_child(1).get_global_rect().get_center())
	eq("TOOLS", "Platform", [kinds(), v.brush.parts[-1][0][1]], [["Platform"], 2])
	await click(picker._walls.get_child(1).get_global_rect().get_center())
	eq("TOOLS", "clicked again: still chosen", kinds(), ["Platform"])
	await click(picker._walls.get_child(0).get_global_rect().get_center())
	eq("TOOLS", "Wall again", [kinds(), v.brush.parts[-1][0][1]], [["Wall"], 1])
	await done()


## What a button is drawn with now, and whether that is a blue that tells itself from the buttons at rest
func is_blue(b: Button) -> bool:
	for hover: String in ["", "hover_"]:
		var box := b.get_theme_stylebox(hover + "pressed" if b.button_pressed else ("hover" if hover != "" else "normal")) as StyleBoxFlat
		if box == null or box.bg_color.a < 1.0 or box.bg_color.b < 0.6 or box.bg_color.b < box.bg_color.r + 0.3:
			return false
		var ink := b.get_theme_color("font_hover_pressed_color" if hover != "" else "font_pressed_color")
		if 1.05 / (box.bg_color.srgb_to_linear().get_luminance() + 0.05) < 4.5 or ink != Color.WHITE:
			return false
	return true


func blue() -> Array:
	return picker._tools.values().filter(is_blue).map(func(b: Button) -> String: return b.text)


func kinds() -> Array:
	return picker._walls.get_children().filter(is_blue).map(func(b: Button) -> String: return b.text)

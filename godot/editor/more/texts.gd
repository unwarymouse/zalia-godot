extends RefCounted
## Values, "Texts": what people say, to read, change and write anew, with the box as the game draws it. What the signs in
## a text mean, and who says it, stands in TextBook.

var ed: Editor
var page: Page


func _init(editor: Editor) -> void:
	ed = editor
	page = Page.new(ed)
	ed.add_page("texts", page)
	ed.menu.add("Values", [["Texts", ed.open_page.bind("texts")]])


## The page with the text of this number
func open(id: String) -> void:
	ed.open_page("texts")
	page.show_id(id)


## The box with all of a text in it, three times as large as in the game (DialogueBox._draw; the box itself needs a
## running game).
class Picture extends Control:
	const BIG := 3
	const WIDE := DialogueBox.CLMS * DialogueBox.CELL
	var text := ""                             # as it stands in the table, with the price
	var framed := true                         # Zelda speaks without the box ...
	var middle := false                        # ... in the second quest with each line in the middle
	var shop := false                          # with YES and NO
	var arrow := -1                            # that of a sign
	var ground := Color.BLACK                  # the colour behind the room
	var _cursor: Texture2D = load("res://assets/ui/spr_Menu_Selector_arrow_1a_0.png")      # kept: one that only _draw knows is gone when it is shown

	func _init() -> void:
		texture_filter = TEXTURE_FILTER_NEAREST
		clip_contents = true
		size_flags_horizontal = SIZE_EXPAND_FILL      # what is too long is to be seen beside the frame
		size_flags_vertical = SIZE_SHRINK_BEGIN

	func rows() -> int:
		return DialogueBox.ROWS_SHOP if shop else DialogueBox.ROWS

	func show_text(t: String) -> void:
		text = t
		custom_minimum_size = Vector2(WIDE, rows() * DialogueBox.CELL) * BIG
		queue_redraw()

	func _draw() -> void:
		var high := rows() * DialogueBox.CELL
		draw_set_transform(Vector2.ZERO, 0, Vector2(BIG, BIG))
		draw_rect(Rect2(0, 0, WIDE if framed else int(size.x) / BIG, high), ground)
		if framed:
			var tiles := Palette.recolored(Palette.MENU_TILES, Palette.GUI1)
			var cell := Vector2(DialogueBox.CELL, DialogueBox.CELL)
			for row in rows():
				for clm in DialogueBox.CLMS:
					var t := DialogueBox.frame_tile(clm, row, shop)
					if t >= 0:
						draw_texture_rect_region(tiles, Rect2(Vector2(clm, row) * cell, cell), Rect2(Vector2(t, 2) * cell, cell))
		var lines := TextBook.lines(text)
		for i in lines.size():
			var x := DialogueBox.TEXT_OFF if not middle else int(size.x) / BIG / 2 - lines[i].length() * UIFont.GLYPH_W / 2
			UIFont.draw(self, x, TextBook.top(text) + i * DialogueBox.LINE_H, lines[i], DialogueBox.WHITE)
		if shop:
			UIFont.draw(self, DialogueBox.ACCEPT_X, high - 16, DialogueBox.TEXT_ACCEPT, DialogueBox.WHITE)
			UIFont.draw(self, DialogueBox.DECLIN_X, high - 16, DialogueBox.TEXT_DECLIN, DialogueBox.WHITE)
			draw_texture(_cursor, Vector2(DialogueBox.CURSOR_X_L - 1, high - 16))
		if arrow >= 0:
			draw_set_transform_matrix(Transform2D().scaled(Vector2(BIG, BIG)) * DialogueBox.arrow_pose(arrow).translated(Vector2(WIDE / 2, high - 14)))
			draw_texture(Palette.recolored(DialogueBox.SIGN_ARROW, Palette.GUI1), Vector2(-4, -4))
		draw_set_transform_matrix(Transform2D.IDENTITY)


class Page extends VBoxContainer:
	const LATER := "Said later: after a gift, or when Link comes again"
	const ORANGE := Color(1, 0.7, 0.4)
	var ed: Editor
	var id := ""                               # the one that is shown
	var ids: Array = []                        # those in the list
	var who := {}                              # TextBook.said ...
	var asked := {}                            # ... and the numbers that stand with people
	var cards := {}                            # part -> {field, picture, hint}
	var list := Tree.new()
	var _find := LineEdit.new()
	var _copy: Button
	var _back: Button
	var _why := Label.new()                    # why that button is grey
	var _head := VBoxContainer.new()
	var _body := VBoxContainer.new()
	var _listed = null
	var _shown = null
	var _filling := false

	func _init(editor: Editor) -> void:
		ed = editor
		var top := HBoxContainer.new()
		add_child(top)
		top.add_child(ed.button("Back to the room", ed.close_values, "Esc"))
		var hint: Label = ed.label("Green: changed by you, or your own.")
		hint.add_theme_color_override("font_color", Color(1, 1, 1, 0.6))
		top.add_child(hint)
		var split := HSplitContainer.new()
		split.size_flags_vertical = SIZE_EXPAND_FILL
		add_child(split)
		var left := VBoxContainer.new()
		left.custom_minimum_size.x = 350
		left.size_flags_horizontal = SIZE_EXPAND_FILL
		left.size_flags_stretch_ratio = 0.55
		split.add_child(left)
		_find.placeholder_text = "Search: number, words, room"
		_find.clear_button_enabled = true
		_find.text_changed.connect(func(_t: String) -> void: _fill())
		left.add_child(_find)
		list.columns = 3
		list.hide_root = true
		list.select_mode = Tree.SELECT_ROW
		list.focus_mode = FOCUS_NONE
		list.size_flags_vertical = SIZE_EXPAND_FILL
		list.column_titles_visible = true
		for c: Array in [[0, "Number", 74], [1, "Text", 100], [2, "Said in", 140]]:
			list.set_column_title(c[0], c[1])
			list.set_column_title_alignment(c[0], HORIZONTAL_ALIGNMENT_LEFT)
			list.set_column_custom_minimum_width(c[0], c[2])
			list.set_column_clip_content(c[0], true)
			list.set_column_expand(c[0], c[0] > 0)
			list.set_column_expand_ratio(c[0], 3 if c[0] == 1 else 1)
		list.item_selected.connect(func() -> void:
			if not _filling:                   # later: the list may have to be filled anew, not inside its own signal
				show_id.call_deferred(list.get_selected().get_metadata(0)))
		left.add_child(list)
		var row := HBoxContainer.new()
		left.add_child(row)
		row.add_child(ed.button("New text", new_text, "Then choose it for a person: click them in a room, tab Entities"))
		_copy = ed.button("Copy", copy, "One more like this, to change. It has the same parts")
		_back = ed.button("Delete", take_back)
		row.add_child(_copy)
		row.add_child(_back)
		_why.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_why.add_theme_color_override("font_color", Color(1, 1, 1, 0.6))
		left.add_child(_why)
		var right := VBoxContainer.new()
		right.size_flags_horizontal = SIZE_EXPAND_FILL
		right.add_theme_constant_override("separation", 8)
		split.add_child(right)
		right.add_child(_head)
		var scroll := ScrollContainer.new()
		scroll.size_flags_vertical = SIZE_EXPAND_FILL
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		_body.size_flags_horizontal = SIZE_EXPAND_FILL
		scroll.add_child(_body)
		right.add_child(scroll)
		ed.values._note(right, "The box has room for %d lines of %d letters. Longer pause (%s): at the end of this line the game waits for half a second. Quiet blank (%s): a blank without the sound of typing, and several in a row come at once; signs move their words to the middle with them."
			% [DialogueBox.MAX_LINES, TextBook.WIDTH, TextBook.PAUSE, TextBook.QUIET])

	# -------------------------------------------------------------- the list
	## The adventure's own first
	func _order() -> Array:
		var all := TextBook.all(ed.p).keys().filter(func(i: String) -> bool: return not TextBook.entry(ed.p, i).is_empty())
		var is_new := func(i: String) -> bool: return TextBook.built_in(ed.p, i).is_empty()
		all.sort_custom(func(a: String, b: String) -> bool: return a < b if is_new.call(a) == is_new.call(b) else is_new.call(a))
		return all

	func _rooms(i: String) -> Array:
		var out := []
		for at: Array in who.get(i, []):
			if not at[0] in out:
				out.append(at[0])
		return out

	## Those that are said at Halloween in place of others: the numbers of the others
	func _instead_of(i: String) -> Array:
		var spooky = ed.p.data(TextBook.SPOOKY)
		return spooky.keys().filter(func(k: String) -> bool: return spooky[k] == i) if spooky is Dictionary else []

	func _fill() -> void:
		_filling = true
		list.clear()
		ids.clear()
		var top := list.create_item()
		var words := Array(_find.text.to_lower().split(" ", false))
		for i: String in _order():
			var e := TextBook.entry(ed.p, i)
			var rooms := _rooms(i).map(ed.room_title)
			var where := "Halloween" if rooms.is_empty() and not _instead_of(i).is_empty() else ""
			if not rooms.is_empty():
				where = rooms[0] if rooms.size() == 1 else "%s + %d" % [rooms[0], rooms.size() - 1]
			var text := " ".join(TextBook.parts(e).map(func(part: String) -> String: return TextBook.plain(str(e[part]))))
			var t := " ".join([i, text, " ".join(rooms), where]).to_lower()
			if not words.all(func(w: String) -> bool: return w in t):
				continue
			ids.append(i)
			var item := list.create_item(top)
			item.set_metadata(0, i)
			for c in 3:
				item.set_text(c, [i, TextBook.words(e), where][c])
				if mine(i):
					item.set_custom_color(c, Editor.MINE)
			item.set_tooltip_text(1, text)
			item.set_tooltip_text(2, ", ".join(rooms))
		_filling = false
		_select()

	## The entry of the text that is shown, null = the search hides it
	func _item() -> TreeItem:
		return list.get_root().get_child(ids.find(id)) if id in ids else null

	func _select() -> void:
		var item := _item()
		if item != null and item != list.get_selected():
			_filling = true
			item.select(0)
			_filling = false
			_scroll.call_deferred()

	## A moment later, when the list has its size. By then it can have been filled anew: the entry is looked up again.
	func _scroll() -> void:
		var item := _item()
		if item != null:
			list.scroll_to_item(item)

	## Is it the adventure's own, or changed by it?
	func mine(i: String) -> bool:
		return TextBook.entry(ed.p, i) != TextBook.built_in(ed.p, i)

	func show_id(i: String) -> void:
		if i != id:
			ed._commit_line()                  # what is still being typed belongs to the text before
		if not TextBook.entry(ed.p, i).is_empty():
			id = i
		if not id in ids:                      # the search line hides it
			_find.text = ""
			_listed = null
		_look()

	## Called when the page is opened, and when the adventure has changed
	func refresh() -> void:
		asked = {}
		who = TextBook.said(ed.p, asked)
		_look()

	func _look() -> void:
		var all := TextBook.all(ed.p)
		if TextBook.entry(ed.p, id).is_empty():
			var at := ids.find(id)             # deleted: the one after it, else the one before it
			var before := ids.slice(0, maxi(at, 0))
			before.reverse()
			var near := ids.slice(at + 1) + before
			near = near.filter(func(i: String) -> bool: return not TextBook.entry(ed.p, i).is_empty())
			id = near[0] if not near.is_empty() else _order()[0]
		var key := [all, who]
		if _listed != key:
			_listed = key.duplicate(true)
			_fill()
		else:
			_select()
		var had := not TextBook.built_in(ed.p, id).is_empty()
		var used := asked.has(id) or who.has(id)
		_back.text = "As in the original" if had else "Delete"
		_back.disabled = not mine(id) if had else used
		_why.text = "" if not _back.disabled else ("Text %s is as in the original." % id if had else "%s cannot be deleted while somebody has it. Choose another text for them first." % id)
		_show()

	# -------------------------------------------------------------- new, copy, delete
	func new_text() -> void:
		_add({"A": "NEW TEXT"})

	func copy() -> void:
		_add(TextBook.entry(ed.p, id).duplicate(true))

	func _add(e: Dictionary) -> void:
		var i := TextBook.free_id(ed.p)
		ed.p.begin("New text")
		ed.p.put(TextBook.FILE, [i], e)
		ed.p.commit()
		show_id(i)
		var parts := TextBook.parts(e)
		if not parts.is_empty():               # the empty ones of the original have only a mark
			var f: TextEdit = cards[parts[0]].field
			f.grab_focus()
			f.select_all()
		ed.say("Text %s is made. Choose it for a person: click them in a room, tab Entities." % i)

	func take_back() -> void:
		var had := TextBook.built_in(ed.p, id)
		ed.p.begin("As in the original" if not had.is_empty() else "Delete a text")
		ed.p.put(TextBook.FILE, [id], had if not had.is_empty() else ModProject.GONE)
		ed.p.commit()

	# -------------------------------------------------------------- the text that is shown
	## Who says it. At Halloween those who say another one otherwise
	func _people() -> Array:
		var out: Array = who.get(id, []).duplicate()
		if out.is_empty():
			for i: String in _instead_of(id):
				out.append_array(who.get(i, []))
		return out

	func _show() -> void:
		var e := TextBook.entry(ed.p, id)
		var key := [id, TextBook.parts(e), _people()]
		if _shown != key:                      # else the fields stay, also the one that is being typed in
			_shown = key.duplicate(true)
			_build()
		for part: String in cards:
			var f: TextEdit = cards[part].field
			if not f.has_focus():
				_write_in(f, TextBook.shown(str(e[part])))
			ValuesPage._color(f, e[part] != TextBook.built_in(ed.p, id).get(part))
			var room: String = cards[part].room
			if room != "":
				cards[part].picture.ground = Color(str(ed.p.at(RoomBook.SKY, [room], ed.p.at(RoomBook.SKY, [RoomBook.tile(ed.p, room)], "#010101"))))
			_typed(part)

	func _build() -> void:
		for box: Control in [_head, _body]:
			for c in box.get_children():
				box.remove_child(c)
				c.queue_free()
		cards.clear()
		var people := _people()
		var line := HFlowContainer.new()
		_head.add_child(line)
		line.add_child(ed.heading("Text %s" % id))
		if not people.is_empty():
			line.add_child(ed.label("  Said in:"))
		for at: Array in people:
			line.add_child(ed.button("%s: %s" % [ed.room_title(at[0]), EntityBook.title(str(at[2].get("obj", "")))], go.bind(at[0], at[1]), "Opens the room, with this one selected"))
		var others := _instead_of(id)
		var spooky = ed.p.at(TextBook.SPOOKY, [id])
		if not others.is_empty():
			ed.values._note(_head, "Only at Halloween, in place of %s." % ", ".join(others))
		elif people.is_empty():
			ed.values._note(_head, TextBook.ELSEWHERE.get(id, "Nobody says this text. To use it, click a person in a room and choose it in the tab Entities."))
		if spooky is String:
			ed.values._note(_head, "At Halloween text %s is said in its place." % spooky)
		for part: String in TextBook.parts(TextBook.entry(ed.p, id)):
			_card(part, people)

	## When this part is said, "" = never
	func _when(part: String, people: Array) -> String:
		if people.is_empty():
			return "What is said first" if part == "A" else LATER
		var last: String = TextBook.parts(TextBook.entry(ed.p, id))[-1]
		var out := []
		for at: Array in people:
			var t := TextBook.when(at[2], part, last)
			if t != "" and not t in out:
				out.append(t)
		return ". Or: ".join(out)

	func _card(part: String, people: Array) -> void:
		var when := _when(part, people)
		# The picture is that of the first one, but of one who offers something with it before all others: there a price
		# and YES and NO have to fit in.
		var at: Array = people[0] if not people.is_empty() else ["", 0, {}]
		for other: Array in people:
			if TextBook.asks(other[2], part):
				at = other
				break
		var one: Dictionary = at[2]
		var card := PanelContainer.new()
		_body.add_child(card)
		var box := VBoxContainer.new()
		card.add_child(box)
		var title: Label = ed.heading("%s: %s" % [part, when if when != "" else ("Never said in the game. " + TextBook.why_never(str(one.get("obj", "")))).strip_edges()])
		title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		box.add_child(title)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		box.add_child(row)
		var left := VBoxContainer.new()
		left.custom_minimum_size.x = 250
		row.add_child(left)
		var f := TextEdit.new()
		f.name = "text_" + part
		f.custom_minimum_size.y = 132
		f.editable = when != ""
		f.focus_exited.connect(_count.bind(f, id, part))
		f.text_changed.connect(_typed.bind(part))
		left.add_child(f)
		var signs := HBoxContainer.new()
		left.add_child(signs)
		for s: Array in [["Longer pause", longer_pause, "The game waits for half a second at the end of the line with the cursor. Once more takes it away"],
				["Quiet blank", quiet_blank, "A blank at the cursor that comes without the sound of typing. Several in a row come at once"]]:
			var b: Button = ed.button(s[0], s[1].bind(part), s[2])
			b.disabled = when == ""
			signs.add_child(b)
		var hint := Label.new()
		hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		hint.add_theme_color_override("font_color", ORANGE)
		left.add_child(hint)
		var pic := Picture.new()
		pic.framed = one.get("obj") != "Zelda"
		pic.middle = not pic.framed and part != "A"
		pic.shop = TextBook.asks(one, part)
		if one.get("obj") == "NPC_0" and RoomBook.number(one, "ver", 1) == 2:      # only a sign (DialogueBox.arrow_of)
			pic.arrow = RoomBook.number(one, "arrow", -1)
		row.add_child(pic)
		cards[part] = {"field": f, "picture": pic, "hint": hint, "row": one, "room": at[0]}

	## The picture follows what is typed; the adventure has it when the field loses the focus (_count).
	func _typed(part: String) -> void:
		if not cards.has(part):                # it comes a moment after the last letter
			return
		var c: Dictionary = cards[part]
		var t := TextBook.raw(c.field.text)
		c.picture.show_text(TextBook.priced(c.row, part, t))
		var wrong := TextBook.faults(c.picture.text if t != "" else "", c.picture.framed)
		var gone := TextBook.lost(c.field.text)
		if gone != "":
			wrong.append("The game cannot write %s, so that is left out." % gone)
		c.hint.text = "\n".join(wrong) if c.field.editable else ""

	## What stands in the field counts now. One that somebody wrote into the file otherwise (small letters) stays as it is
	## unless it is changed here.
	func _count(f: TextEdit, of: String, part: String) -> void:
		var e := TextBook.entry(ed.p, of)
		if not e.has(part) or not f.editable:
			return
		var t := TextBook.raw(f.text)
		if t != TextBook.raw(TextBook.shown(str(e[part]))):
			ed.p.begin("Text")
			ed.p.put(TextBook.FILE, [of, part], t)
			ed.p.commit()
		_write_in(f, TextBook.shown(str(TextBook.entry(ed.p, of).get(part, ""))))

	## Another text for the field. If that is only what was typed, as the game writes it, the field keeps as many lines as it
	## has: those begun at its end count only when a letter stands in them. The cursor stays behind the same letter.
	static func _write_in(f: TextEdit, t: String) -> void:
		var line := f.get_caret_line()
		var clm := f.get_caret_column()
		if TextBook.raw(f.text) == TextBook.raw(t):
			t += "\n".repeat(maxi(0, f.text.count("\n") - t.count("\n")))
			clm = TextBook.shown(TextBook.raw(f.get_line(line).left(clm))).length()
		if f.text == t:
			return
		f.text = t
		f.set_caret_line(mini(line, f.get_line_count() - 1))
		f.set_caret_column(mini(clm, f.get_line(f.get_caret_line()).length()))

	func longer_pause(part: String) -> void:
		var f: TextEdit = cards[part].field
		var l := f.get_caret_line()
		var t := f.get_line(l)
		f.deselect()
		if t == "" and l > 0 and l == f.get_line_count() - 1:      # a line just begun: the pause comes before it
			t = f.get_line(l - 1)
			f.set_line(l - 1, t.replace(TextBook.PAUSE, "") if TextBook.PAUSE in t else t + TextBook.PAUSE)
		elif TextBook.PAUSE in t:
			f.set_line(l, t.replace(TextBook.PAUSE, ""))
		else:
			f.set_caret_column(t.length())     # the last line gets one after it: the pause comes between two
			f.insert_text_at_caret(TextBook.PAUSE + ("\n" if l == f.get_line_count() - 1 else ""))
		f.grab_focus()
		_typed(part)

	func quiet_blank(part: String) -> void:
		var f: TextEdit = cards[part].field
		f.insert_text_at_caret(TextBook.QUIET)
		f.grab_focus()
		_typed(part)

	## The room, with the one who says it selected
	func go(room: String, place: int) -> void:
		ed.open_room(room)
		ed.show_tab(ed._modes.find(RoomView.Mode.THINGS))
		var v := ed.view
		var rows := RoomBook.rows(ed.p, room)
		if v.room != room or place >= rows.size():
			return
		if not v.show_things:
			ed.show_what("show_things", true)
		v.placing = ""
		v.sel.assign([place])
		v.look_at_px(EntityBook.area(rows[place]).get_center().clamp(Vector2.ZERO, Vector2(v._size * 8)))
		v.over.queue_redraw()
		v.chosen.emit()

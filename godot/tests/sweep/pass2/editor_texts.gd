extends "res://tests/sweep/pass2/editor_values.gd"
## What people say: how a text is written in the table and in a field, what the box of the game makes of it, who says
## it, and the page where it is changed.

const T := "res://data/dialogue.json"
const TOO_LONG := ["00_26_A", "0Z_01_01", "0Z_01_02"]      # in the original: nobody says the first, Zelda speaks without a box
var part: RefCounted
var tx: Control                                # the page


func run() -> void:
	place = ProjectSettings.globalize_path(SaveGame.dir) + "place"
	put_away(place)
	ModInfo.place = place
	EntityBook.load_all()
	writing()
	the_box()
	who()
	numbers()
	wise_men()
	what_is_wrong()
	when_said()
	await like_the_game()
	await fresh()
	part = ed.more.texts
	tx = part.page
	await the_page()
	await typing_in()
	await two_buttons()
	await new_ones()
	await the_picture()
	await to_the_person()
	await at_the_person()
	await in_the_adventure()
	await done()


## Every part of every text of the original: [number, part, text]
func parts() -> Array:
	var out := []
	var d: Dictionary = built_in(T)
	for id: String in d:
		for part: String in TextBook.parts(d[id]):
			out.append([id, part, d[id][part]])
	return out


# ------------------------------------------------------------------ without the window
func writing() -> void:
	var all := parts()
	var off := []
	var signs := []
	var wrong := []
	for e: Array in all:
		var s := TextBook.shown(e[2])
		if TextBook.raw(s) != e[2]:
			off.append(e)
		if "<" in s or ">" in s or "_" in s:
			signs.append(e)
		if not TextBook.faults(e[2]).is_empty():
			wrong.append(e[0] + e[1])
	eq("TEXT", "%d texts of the original shown and written again: all as they were" % all.size(), [off, all.size()], [[], 275])
	eq("TEXT", "none is shown with the signs of the table", signs, [])
	eq("TEXT", "nothing is wrong with them, but for those that are too long for the box", wrong, TOO_LONG)
	var p := TextBook.PAUSE
	var q := TextBook.QUIET
	eq("TEXT", "a line is a line, the signs for pause and blank can be seen", TextBook.shown("OH DEAR.>IT<_AGAIN"), "OH DEAR.%s\nIT\n%sAGAIN" % [p, q])
	eq("TEXT", "small letters, and what other programs make of an apostrophe or three dots", TextBook.raw("it’s\there…"), "IT'S HERE...")
	eq("TEXT", "the signs of the table are not taken over when somebody types them", TextBook.raw("a<b>c_d"), "ABCD")
	eq("TEXT", "... and are named", [TextBook.lost("a<b>c_d<"), TextBook.lost("abc")], ["< > _", ""])
	eq("TEXT", "the pause counts for its line, wherever it stands in it", TextBook.raw("A%sB\nC" % p), "AB>C")
	eq("TEXT", "... and behind the last line for nothing", TextBook.raw("AB\nC%s" % p), "AB<C")
	eq("TEXT", "empty lines at the end are no lines", [TextBook.raw("AB\n\n"), TextBook.raw("AB%s\n\n" % p), TextBook.raw("\n")], ["AB", "AB>", ""])
	eq("TEXT", "too long by one and by three", TextBook.faults("ABCDEFGHIJKL<ABC<ABCDEFGHIJKLMN"), PackedStringArray(["Line 1 is 1 letter too long.", "Line 3 is 3 letters too long."]))
	eq("TEXT", "... blanks at the end do not count, those in front do", TextBook.faults(" ABCDEFGHIJK<ABCDEFGHIJK__ "), PackedStringArray(["Line 1 is 1 letter too long."]))
	eq("TEXT", "the blank in front of a sign's text is there", TextBook.lines(" WELCOME<__ TO"), PackedStringArray([" WELCOME", "   TO"]))
	eq("TEXT", "five lines", TextBook.faults("A<B<C<D<E"), PackedStringArray(["There are 5 lines, the box has room for 4: the rest is written behind the fourth."]))
	eq("TEXT", "letters that the game does not have", TextBook.faults("GRÜSSE;Ü"), PackedStringArray(["The game does not have Ü ; and shows a sign for a wrong letter."]))
	eq("TEXT", "the signs for pause and blank are no letters that a keyboard has, and the font of the editor has them",
		[TextBook.raw("a»b\nc·d"), TextBook.faults("A»B<C·D"), "»·◊‡†•¬¦".contains(p) or "»·◊‡†•¬¦".contains(q), p in ThemeDB.fallback_font.get_supported_chars(), q in ThemeDB.fallback_font.get_supported_chars()],
		["A»B<C·D", PackedStringArray(["The game does not have » · and shows a sign for a wrong letter."]), false, true, true])
	eq("TEXT", "nothing at all", [TextBook.faults(""), TextBook.faults(" ")], [PackedStringArray(["There is nothing in it: the box says UNDEFINED."]), PackedStringArray(["There is nothing in it: the box says UNDEFINED."])])
	eq("TEXT", "without the box a line can be longer, but there are no more of them", [TextBook.faults("LINK, BE BRAVE<AND", false), TextBook.faults("A<B<C<D<E", false).size()], [PackedStringArray(), 1])
	eq("TEXT", "on one line, for a list", [TextBook.words({"A_skip": "TOEND", "A": "THERE IS<A_ SECRET>AT"}), TextBook.words({}), TextBook.words(null)], ["THERE IS A SECRET AT", "", ""])


## The lines and their height are those of the box itself.
func the_box() -> void:
	var box := DialogueBox.new()
	var off := []
	for t: String in parts().map(func(e: Array) -> String: return e[2]) + ["A<B<C<D<E>F", "", " ", "  A_<B ", "A<", "<<A"]:
		box.open_text(t)
		box.reveal_all()
		if [box._lines_out, box._text_y_off()] != [TextBook.lines(t), TextBook.top(t)]:
			off.append([t, box._lines_out, box._text_y_off(), TextBook.lines(t), TextBook.top(t)])
		box.shut()
	eq("TEXT", "lines and height as the box has them", off, [])
	eq("TEXT", "a line of the box has room for 11 letters", TextBook.WIDTH, 11)
	box.free()


func project() -> ModProject:
	var p := ModProject.new()
	put_away(place + "/mods/texts")
	p.open("texts")
	return p


func who() -> void:
	var p := project()
	var at := TextBook.speakers(p)
	eq("TEXT", "who says it: one room, several, the second map of a house", [at["01_01_"], at["04_00_"], at["0D_01_"]], [["_TownA_E"], ["_TownA_2", "_TownA_5", "_TownA_8", "_TownA_B"], ["_TownA_89"]])
	eq("TEXT", "the people in the streets of the towns", [at["02_00_"], at["02_07_"], at["02_43_"]],
		[["_TownA_1", "_TownA_2", "_TownA_4", "_TownA_5", "_TownA_7", "_TownA_8", "_TownA_9", "_TownA_A", "_TownA_B", "_TownA_18"],
		["_TownA_C", "_TownA_D", "_TownA_E", "_TownA_F", "_TownA_10", "_TownA_11", "_TownA_12", "_TownA_13"], ["_TownB_00", "_TownB_1", "_TownB_2"]])
	eq("TEXT", "Zelda, who has no number for one of hers", [at["0Z_00_"], at["0Z_01_"]], [["_WestA_3B"], ["_WestA_00"]])
	eq("TEXT", "every text that is asked for is there", at.keys().filter(func(id: String) -> bool: return TextBook.entry(p, id).is_empty()), [])
	var spooky: Array = built_in("res://data/halloween_dialogue_remap.json").values()
	eq("TEXT", "said by nobody, not even at Halloween", TextBook.all(p).keys().filter(func(id: String) -> bool: return not at.has(id) and not id in spooky),
		["00_13_", "00_0B_", "00_26_", "00_27_", "00_28_", "00_10_", "00_11_", "01_12_", "01_43_", "09_12_"])
	var off := []
	var found := TextBook.said(p)
	for id: String in found:
		for e: Array in found[id]:
			if RoomBook.rows(p, e[0])[e[1]] != e[2]:
				off.append(e)
	eq("TEXT", "each with its place in the list of the room", off, [])


func numbers() -> void:
	var p := project()
	eq("TEXT", "a number for a new text", TextBook.free_id(p), "MY_01_")
	p.put(T, ["MY_01_"], {"A": "HELLO"})
	eq("TEXT", "... the next one", TextBook.free_id(p), "MY_02_")
	var rows := RoomBook.rows(p, "_TownA_E").duplicate(true)
	var i: int = TextBook.said(p)["01_01_"][0][1]
	rows[i] = EntityBook.with(rows[i], "dialogue", "MY_02_")
	RoomBook.put_rows(p, "_TownA_E", rows)
	eq("TEXT", "... but not one that somebody asks for already", TextBook.free_id(p), "MY_03_")


## All wise men with the same spell say the text of the last of them.
func wise_men() -> void:
	var p := project()
	var row: Dictionary = TextBook.said(p)["07_00_"][0][2].duplicate(true)
	eq("TEXT", "the original's say what stands with them", TextBook.row_fault(p, "_TownA_60", row), "")
	p.put(T, ["MY_01_"], {"A": "HELLO"})
	var room := RoomBook.new_room(p, "TownA", "_TownA_1", false)
	RoomBook.put_rows(p, room, [EntityBook.with(row, "dialogue", "MY_01_")])
	var at := TextBook.speakers(p)
	eq("TEXT", "a second one for the same spell: both say his", [at["MY_01_"], at.has("07_00_")], [[room, "_TownA_60"], false])
	var asked := {}
	var said := TextBook.said(p, asked)
	eq("TEXT", "... the other text still stands with the first one, the people in the streets have none in their row", [said.has("07_00_"), asked.has("07_00_"), said.has("02_00_"), asked.has("02_00_")], [false, true, true, false])
	eq("TEXT", "... which the first one is told", TextBook.row_fault(p, "_TownA_60", row), "In the game this wise man says text MY_01_: all who teach the same spell say the same. Change that text, or give him another spell.")


func what_is_wrong() -> void:
	var p := project()
	var f := func(row: Dictionary, room := "_TownA_1") -> String: return TextBook.row_fault(p, room, row)
	eq("TEXT", "a person without a text, one whose text is not there, one who is all right",
		[f.call({"obj": "NPC_1"}), f.call({"obj": "NPC_1", "dialogue": "MY_09_"}), f.call({"obj": "NPC_1", "dialogue": "01_01_"}), f.call({"obj": "IrKnA"})],
		["Choose a text: without one the box says UNDEFINED.", "There is no text MY_09_: the box says UNDEFINED. Choose another one.", "", ""])
	eq("TEXT", "a game host with an ordinary text", f.call({"obj": "NPC_B", "dialogue": "01_01_"}).begins_with("Text 01_01_ has no part B, C, D, E: there the box says UNDEFINED."), true)
	eq("TEXT", "a tablet, whose words the game makes", f.call({"obj": "NPC_C", "dialogue": "0C_00_"}), TextBook.why_never("NPC_C"))
	eq("TEXT", "Zelda", [f.call({"obj": "Zelda", "ver": 1, "dialogue": "01_01_"}, "_WestA_3B"), f.call({"obj": "Zelda", "ver": 1, "dialogue": "0Z_00_"}, "_WestA_3B"), f.call({"obj": "Zelda", "ver": 1, "dialogue": "0Z_00_"})],
		["Zelda always says text 0Z_00_.", "", "Zelda does not speak in this room."])
	var off := []
	for room: String in RoomBook.all(p):
		for row: Dictionary in RoomBook.rows(p, room):
			if row.get("obj") != "NPC_C" and TextBook.row_fault(p, room, row) != "":
				off.append([room, row.obj])
	eq("TEXT", "nothing is wrong with anybody in the original", off, [])


func when_said() -> void:
	var p := project()
	var never := []
	var found := TextBook.said(p)
	for id: String in found:
		var all := TextBook.parts(TextBook.entry(p, id))
		for part: String in all:
			if found[id].all(func(e: Array) -> bool: return TextBook.when(e[2], part, all[-1]) == ""):
				never.append(id + part)
	var men := ["07_00_", "07_01_", "07_02_", "07_03_", "07_04_", "07_05_", "07_06_", "07_07_", "07_08_"]
	var want := ["06_00_C", "06_01_C", "0D_00_F", "0D_01_F", "07_40_C", "07_40_D"]      # too little magic, a third price, what Bulblin's never needs
	for id: String in men:
		want.append_array([id + "B", id + "C", id + "D"])
	for id: String in ["0C_00_", "0C_01_", "0C_02_"]:
		want.append_array([id + "A", id + "B"])
	never.sort()
	want.sort()
	eq("TEXT", "the parts that the game never says", never, want)
	eq("TEXT", "in a house the last part, if there is more than one", [TextBook.when({"obj": "NPC_4"}, "B", "B"), TextBook.when({"obj": "NPC_4"}, "A", "A")], ["In the house", "In front of the house and in it"])
	eq("TEXT", "the price: before the offer of a host, in that of a shop, half of it after eight times NO",
		[TextBook.priced({"obj": "NPC_B", "ver": 3}, "A", "-P. TRY"), TextBook.priced({"obj": "NPC_D", "ver": 2}, "A", "NOW<-P"), TextBook.priced({"obj": "NPC_D", "ver": 2}, "E", "-P?"), TextBook.priced({"obj": "NPC_B", "ver": 1}, "B", "P!"), TextBook.priced({"obj": "NPC_1"}, "A", "-P")],
		["80-P. TRY", "NOW<2000-P", "1000-P?", "P!", "-P"])
	var off := []
	for id: String in ["0B_00_", "0B_01_", "0D_00_", "0D_01_"]:
		for part: String in TextBook.parts(TextBook.entry(p, id)):
			if not TextBook.faults(TextBook.priced(found[id][0][2], part, TextBook.entry(p, id)[part])).is_empty():
				off.append(id + part)
	eq("TEXT", "the original's offers fit with their prices", off, [])


## The game itself, room by room: what each one has to say when he is made is what the book says of him.
func like_the_game() -> void:
	var p := project()
	var found := TextBook.said(p)
	ModInfo.edit = false
	var main := boot_main()
	var off := []
	var rooms := ["_TownA_1", "_TownA_4C", "_TownA_60", "_TownA_62", "_EastA_25", "_TownA_89", "_TownA_90", "_TownB_2", "_TownA_45"]
	var met := {}
	Player.items |= 512                        # the mask: without it the people of Bulblin fight
	for room: String in rooms:
		enter(main, room)
		settle(main)
		for who_is: NPC in in_group("townsfolk"):
			if who_is.spawn_i < 1:
				continue
			met[room] = true
			if not found.get(who_is.dialogue_dk, []).any(func(e: Array) -> bool: return e[0] == room and e[1] == who_is.spawn_i - 1):
				off.append([room, who_is.obj_name, who_is.dialogue_dk])
	eq("TEXT", "the people of nine rooms say what the book says of them", [off, met.keys()], [[], rooms])
	for town: String in ["_TownA_1", "_TownA_12", "_TownB_1"]:
		enter(main, town)
		settle(main)
		for vr in range(1, 5):
			main.spawn_townsperson(200, 100, 1, vr)
			var last: NPC = in_group("townsfolk")[-1]
			if last.dialogue_dk != TextBook.gossip(main.current_town)[vr - 1]:
				off.append([town, vr, last.dialogue_dk])
	eq("TEXT", "... and so do the people in the streets", off, [])
	main.queue_free()
	await process_frame


# ------------------------------------------------------------------ the page
## The entry of the list with this number, null = it is not shown
func item(id: String) -> TreeItem:
	for i: TreeItem in tx.list.get_root().get_children():
		if i.get_text(0) == id:
			return i
	return null


## A click on it, as somebody does it who has scrolled there
func pick_text(id: String) -> void:
	tx.list.scroll_to_item(item(id))
	await frames()
	await click(tx.list.global_position + tx.list.get_item_area_rect(item(id)).get_center())
	await frames()


func field(p := "A") -> TextEdit:
	return tx.cards[p].field


func letters(t: String) -> void:
	for ch in t:
		var e := InputEventKey.new()
		if ch == "\n":
			e.keycode = KEY_ENTER
		else:
			e.unicode = ch.unicode_at(0)
			e.keycode = ch.to_upper().unicode_at(0) as Key
		e.pressed = true
		get_root().push_input(e)
	await frames()


func press_button(t: String, under: Node) -> void:
	for b: Button in under.find_children("*", "Button", true, false):
		if b.text == t and b.is_visible_in_tree():
			await click(await at_mid(b))
			await frames()
			return
	eq("TEXT", "there is a button " + t, false, true)


func the_page() -> void:
	await choose("Values", "Texts")
	eq("TEXT", "Values, Texts: the page is open", [ed.page_now() == tx, ed._split.visible], [true, false])
	eq("TEXT", "every text is in the list", tx.list.get_root().get_child_count(), TextBook.all(ed.p).size())
	var i := item("01_01_")
	eq("TEXT", "number, words, room", [i.get_text(0), i.get_text(1), i.get_text(2)], ["01_01_", "WITH BOOTS I COULD WALK ON THE WATER.", ed.room_title("_TownA_E")])
	eq("TEXT", "... several rooms, Halloween, nobody", [item("04_00_").get_text(2), item("01_50_").get_text(2), item("01_43_").get_text(2)], [ed.room_title("_TownA_2") + " + 3", "Halloween", ""])
	await pick_text("05_01_")
	eq("TEXT", "a click shows a text with its parts", [tx.id, tx.cards.keys(), field().text, field("B").text], ["05_01_", ["A", "B"], "GORIYA OF\nTANTARI\nSTOLE OUR\nTROPHY.", "YOU SAVED\nTHE TROPHY%s\nCOME SEE\nMY UNCLE." % TextBook.PAUSE])
	tx._find.text = "tropHy ruto"
	tx._find.text_changed.emit(tx._find.text)
	eq("TEXT", "searched by words and town", tx.ids, ["05_01_"])
	tx.show_id("01_01_")
	eq("TEXT", "one that the search hides is shown all the same", [tx.id, tx._find.text, item("01_01_").is_selected(0)], ["01_01_", "", true])
	var over := []
	for id: String in TextBook.all(ed.p):
		tx.show_id(id)
		await process_frame
		if tx.get_combined_minimum_size().x > 988:
			over.append(id)
		for p: String in tx.cards:
			var c: Dictionary = tx.cards[p]
			if c.hint.text != "" and not id in ["00_26_"]:
				over.append([id, p, c.hint.text])
	eq("TEXT", "every one fits into the smallest window, and nothing is wrong with it but with 00_26_", over, [])
	eq("TEXT", "nothing was changed by looking", [ed.p.can_undo(), ed.p.unsaved()], [false, false])


func typing_in() -> void:
	tx.show_id("01_0D_")
	await frames()
	await click(await at_mid(field()))
	field().select_all()
	await letters("dig here\nor there")
	eq("TEXT", "the picture follows what is typed", tx.cards.A.picture.text, "DIG HERE<OR THERE")
	eq("TEXT", "... the adventure does not have it yet", [TextBook.entry(ed.p, "01_0D_").A, ed.p.can_undo()], ["ITS A<SECRET TO<EVERYBODY.", false])
	await click(tx.global_position + Vector2(tx.size.x - 5, 8))
	eq("TEXT", "a click beside it: now it counts", [TextBook.entry(ed.p, "01_0D_").A, field().text], ["DIG HERE<OR THERE", "DIG HERE\nOR THERE"])
	eq("TEXT", "... and is green, in the list too", [field().get_theme_color("font_color"), item("01_0D_").get_custom_color(0), item("01_0D_").get_text(1)], [Editor.MINE, Editor.MINE, "DIG HERE OR THERE"])
	ed.p.undo()
	await frames()
	eq("TEXT", "one step for undo", [ed.p.can_undo(), field().text, item("01_0D_").get_custom_color(0) == Editor.MINE], [false, "ITS A\nSECRET TO\nEVERYBODY.", false])
	ed.p.redo()
	await frames()
	await click(await at_mid(field()))
	field().set_caret_line(1)
	field().set_caret_column(8)
	await letters("is a <treasure>")
	eq("TEXT", "too long, and signs that nobody can write: said at once", tx.cards.A.hint.text, "Line 2 is 10 letters too long.\nThe game cannot write < >, so that is left out.")
	await pick_text("01_02_")
	eq("TEXT", "another one chosen while typing: it counts for the one before", [TextBook.entry(ed.p, "01_0D_").A, TextBook.entry(ed.p, "01_02_") == TextBook.built_in(ed.p, "01_02_"), tx.id], ["DIG HERE<OR THEREIS A TREASURE", true, "01_02_"])
	await pick_text("01_0D_")
	await press_button("As in the original", tx)
	eq("TEXT", "as in the original", [TextBook.entry(ed.p, "01_0D_"), tx._back.disabled, tx._why.text], [TextBook.built_in(ed.p, "01_0D_"), true, "Text 01_0D_ is as in the original."])
	await click(await at_mid(field()))
	await letters("x")
	ed.save()
	eq("TEXT", "only what is changed stands in the file", saved("data/dialogue.json").keys(), ["01_0D_"])
	ed.undo()
	ed.save()
	eq("TEXT", "... and no file when nothing is", FileAccess.file_exists(mod_dir + "/data/dialogue.json"), false)


func two_buttons() -> void:
	tx.show_id("01_02_")
	await frames()
	await click(await at_mid(field()))
	field().select_all()
	await letters("one\ntwo\nthree")
	field().set_caret_line(1)
	field().set_caret_column(1)
	await press_button("Longer pause", tx)
	eq("TEXT", "a longer pause at the end of the line with the cursor, wherever it is in it", [field().text, tx.cards.A.picture.text, field().has_focus()], ["ONE\nTWO%s\nTHREE" % TextBook.PAUSE, "ONE<TWO>THREE", true])
	field().set_caret_line(1)
	await press_button("Longer pause", tx)
	eq("TEXT", "... once more: it is gone", tx.cards.A.picture.text, "ONE<TWO<THREE")
	field().set_caret_line(2)
	field().set_caret_column(5)
	await press_button("Longer pause", tx)
	await letters("four")
	eq("TEXT", "behind the last line: a new one comes after it, to go on writing", tx.cards.A.picture.text, "ONE<TWO<THREE>FOUR")
	field().set_caret_line(0)
	field().set_caret_column(0)
	await press_button("Quiet blank", tx)
	await press_button("Quiet blank", tx)
	eq("TEXT", "quiet blanks at the cursor", [field().text.left(5), tx.cards.A.picture.text], [TextBook.QUIET.repeat(2) + "ONE", "__ONE<TWO<THREE>FOUR"])
	ed._commit_line()
	eq("TEXT", "... in the adventure", TextBook.entry(ed.p, "01_02_").A, "__ONE<TWO<THREE>FOUR")
	# in a line that has just been begun
	await type_anew("one\n")
	await press_button("Quiet blank", tx)
	await letters("two")
	eq("TEXT", "a quiet blank at the beginning of a new line", tx.cards.A.picture.text, "ONE<_TWO")
	ed._commit_line()
	eq("TEXT", "... in the adventure", TextBook.entry(ed.p, "01_02_").A, "ONE<_TWO")
	await type_anew("one\n\n")
	await press_button("Quiet blank", tx)
	await letters("two")
	eq("TEXT", "... with an empty one before it", tx.cards.A.picture.text, "ONE<<_TWO")
	await type_anew("one\n")
	await click(tx.global_position + Vector2(tx.size.x - 5, 8))
	eq("TEXT", "a click beside the field: the line that was begun is still there, with the cursor", [field().text, field().get_caret_line(), TextBook.entry(ed.p, "01_02_").A], ["ONE\n", 1, "ONE"])
	await press_button("Quiet blank", tx)
	await letters("two")
	eq("TEXT", "... and the blank goes into it", tx.cards.A.picture.text, "ONE<_TWO")
	await type_anew("one\n")
	await press_button("Longer pause", tx)
	eq("TEXT", "a longer pause right after a new line belongs to the line before", [field().text, field().get_caret_line()], ["ONE%s\n" % TextBook.PAUSE, 1])
	await letters("two")
	eq("TEXT", "... and writing goes on in the new one", tx.cards.A.picture.text, "ONE>TWO")
	await type_anew("one\n")
	await press_button("Longer pause", tx)
	await press_button("Longer pause", tx)
	eq("TEXT", "... once more: it is gone", [field().text, tx.cards.A.picture.text], ["ONE\n", "ONE"])
	await type_anew("it…")
	await press_button("Quiet blank", tx)
	await letters("a")
	eq("TEXT", "behind letters that become more", tx.cards.A.picture.text, "IT..._A")
	await type_anew("one\n_")
	await press_button("Quiet blank", tx)
	await letters("two")
	eq("TEXT", "in a new line that holds only a sign that is left out", tx.cards.A.picture.text, "ONE<_TWO")
	await type_anew("one\n" + TextBook.PAUSE)
	await press_button("Quiet blank", tx)
	await letters("two")
	eq("TEXT", "... or only a pause", tx.cards.A.picture.text, "ONE<_TWO")
	while ed.p.can_undo():
		ed.p.undo()
	await frames()


func type_anew(t: String) -> void:
	await click(await at_mid(field()))
	field().select_all()
	await letters(t)


func new_ones() -> void:
	await press_button("New text", tx)
	eq("TEXT", "a new text, first in the list, ready to be typed over", [tx.id, tx.ids[0], field().has_focus(), field().get_selected_text()], ["MY_01_", "MY_01_", true, "NEW TEXT"])
	await letters("hi")
	await pick_text("05_01_")
	eq("TEXT", "... written", TextBook.entry(ed.p, "MY_01_"), {"A": "HI"})
	await press_button("Copy", tx)
	eq("TEXT", "a copy has all parts", [tx.id, TextBook.entry(ed.p, "MY_02_")], ["MY_02_", TextBook.built_in(ed.p, "05_01_")])
	await press_button("Delete", tx)
	eq("TEXT", "an own one can be deleted", [TextBook.all(ed.p).has("MY_02_"), tx.id != "MY_02_"], [false, true])
	eq("TEXT", "... in one step", [ed.p.undo(), TextBook.all(ed.p).has("MY_02_")], ["Delete a text", true])
	await frames()
	tx.show_id("MY_02_")
	var next: String = tx.ids[2]
	await press_button("Delete", tx)
	eq("TEXT", "... then the one after it is shown, not the first", [tx.ids[0], tx.id], ["MY_01_", next])
	ed.p.undo()
	await frames()
	tx.show_id("MY_02_")
	await press_button("Copy", tx)
	ed.p.put(TextBook.FILE, ["MY_09_"], {"A_skip": "NONE"})
	tx.show_id("MY_09_")
	ed.say("")
	await press_button("Copy", tx)
	eq("G4-10", "a copy of a text without a part, as a file written by hand can have it: made, and said", [TextBook.entry(ed.p, "MY_04_"), "MY_04_" in ed._status.text], [{"A_skip": "NONE"}, true])
	ed.p.undo()
	ed.p.undo()
	await frames()
	tx.show_id("MY_03_")
	tx._find.text = "my_"
	tx._find.text_changed.emit(tx._find.text)
	eq("TEXT", "searched for the own ones, the last is chosen", [tx.ids, tx.id], [["MY_01_", "MY_02_", "MY_03_"], "MY_03_"])
	await press_button("Delete", tx)
	eq("TEXT", "... deleted: the one before it is shown", tx.id, "MY_02_")
	tx._find.text = ""
	tx._fill()
	while ed.p.can_undo():
		ed.p.undo()
	await frames()


func the_picture() -> void:
	var look := func(id: String, p := "A") -> Array:
		tx.show_id(id)
		var c: Dictionary = tx.cards[p]
		return [c.picture.text, c.picture.framed, c.picture.middle, c.picture.shop, c.picture.arrow, c.field.editable]
	eq("TEXT", "an ordinary box", look.call("01_02_"), ["GET CANDLE<IN PARAPA<PALACE.<GO WEST.", true, false, false, -1, true])
	eq("TEXT", "an offer with its price, YES and NO", look.call("0D_01_"), ["WANNA BUY<THIS MAP<I FOUND?<2000-P", true, false, true, -1, true])
	eq("TEXT", "... what follows is asked no more", look.call("0D_01_", "B")[3], false)
	eq("TEXT", "a sign with an arrow", look.call("00_20_").slice(4), [0, true])
	eq("TEXT", "Zelda without a box, and in the middle", [look.call("0Z_00_").slice(1, 3), look.call("0Z_01_", "02").slice(1, 3)], [[false, false], [false, true]])
	eq("TEXT", "what the game never says cannot be typed in", [look.call("07_00_", "D")[5], look.call("0C_00_")[5]], [false, false])
	tx.show_id("01_02_")
	await frames()
	var pic: Control = tx.cards.A.picture
	eq("TEXT", "three times as large, with room beside it for what is too long", [pic.custom_minimum_size, pic.size.x > 336 + 6 * 24], [Vector2(336, 240), true])
	eq("TEXT", "... in the colour of the room", pic.ground, Color(str(ed.p.at(RoomBook.SKY, ["_TownA_1"], ed.p.at(RoomBook.SKY, ["TownA_000"])))))
	ed.close_values()
	ed.p.begin("Colour")
	ed.p.put(RoomBook.SKY, ["_TownA_1"], "#112233")
	ed.p.commit()
	ed.open_page("texts")
	await frames()
	eq("TEXT", "... also when that was changed meanwhile", tx.cards.A.picture.ground, Color("#112233"))
	# the same text for somebody who comes before the shop keeper, and an arrow for one who is no sign
	var rows := RoomBook.rows(ed.p, "_TownA_1").duplicate(true)
	for row: Dictionary in rows:
		if row.get("dialogue") == "01_02_":
			row.arrow = 2
	rows.append({"obj": "NPC_1", "ver": 1, "x": 100, "y": 184, "dialogue": "0D_01_"})
	ed.p.begin("Rows")
	RoomBook.put_rows(ed.p, "_TownA_1", rows)
	ed.p.commit()
	await frames()
	eq("TEXT", "a text that a shop keeper and somebody before him have: shown as his offer", [tx.who["0D_01_"][0][0], look.call("0D_01_")], ["_TownA_1", ["WANNA BUY<THIS MAP<I FOUND?<2000-P", true, false, true, -1, true]])
	eq("TEXT", "an arrow only for a sign", look.call("01_02_")[4], -1)
	while ed.p.can_undo():
		ed.p.undo()
	await frames()


func to_the_person() -> void:
	tx.show_id("01_01_")
	await frames()
	await press_button("%s: %s" % [ed.room_title("_TownA_E"), EntityBook.title("NPC_1")], tx)
	var rows := RoomBook.rows(ed.p, "_TownA_E")
	eq("TEXT", "a click on the room: it is open, and the one who says it is selected", [ed.page_now(), ed.view.room, ed.view.mode, ed.view.sel.size(), rows[ed.view.sel[0]].get("dialogue")], [null, "_TownA_E", RoomView.Mode.THINGS, 1, "01_01_"])


func at_the_person() -> void:
	var tab_box: Control = ed._panels[1]
	eq("TEXT", "beside the person: the words, also of a text with a skip type before them", [tab_box._text("01_01_"), tab_box._text("01_03_"), tab_box._text(null), tab_box._text("XX")],
		["WITH BOOTS I COULD WALK ON THE WATER.", "EYES OF GANON ARE EVERYWHERE BE CAREFUL", "(choose)", "XX (not there)"])
	await press_button("Edit...", tab_box)
	eq("TEXT", "Edit...: the page with this text", [ed.page_now() == tx, tx.id], [true, "01_01_"])
	await click(await at_mid(field()))
	field().select_all()
	await letters("changed")
	await press(KEY_ESCAPE)
	eq("TEXT", "back at the person: the new words", [ed.page_now(), tab_box.find_children("*", "Button", true, false).any(func(b: Button) -> bool: return b.text == "CHANGED")], [null, true])
	ed.p.undo()
	await frames()
	eq("TEXT", "nothing to complain about", tab_box.find_child("text_fault", true, false) == null, true)
	tab_box._put(EntityBook.with(tab_box._now(), "dialogue", "MY_77_"))
	await frames()
	var l: Label = tab_box.find_child("text_fault", true, false)
	eq("TEXT", "a text that is not there: said beside the field", l.text if l != null else "", "There is no text MY_77_: the box says UNDEFINED. Choose another one.")
	ed.p.undo()
	await frames()


## A new text, chosen for a person, is what they say in the game.
func in_the_adventure() -> void:
	tx.show_id("01_02_")
	ed.open_page("texts")
	await press_button("New text", tx)
	await letters("a new land.")
	field().set_caret_column(11)
	await press_button("Longer pause", tx)
	await letters("go east")
	ed.close_values()
	var i: int = TextBook.said(ed.p)["01_02_"][0][1]
	tx.go("_TownA_1", i)
	await frames()
	var b: Button = ed._panels[1].find_children("*", "Button", true, false).filter(func(x: Button) -> bool: return x.text == "GET CANDLE IN PARAPA PALACE. GO WEST.")[0]
	await click(await at_mid(b))
	ed.chooser.find.text = "new land"
	ed.chooser._fill()
	ed.chooser._done()
	await frames()
	eq("TEXT", "chosen for a person from the list", RoomBook.rows(ed.p, "_TownA_1")[i].dialogue, "MY_01_")
	part.open("MY_01_")
	eq("TEXT", "it cannot be deleted any more, and the page says why", [tx._back.disabled, tx._why.text], [true, "MY_01_ cannot be deleted while somebody has it. Choose another text for them first."])
	eq("TEXT", "saved", [ed.save(), saved("data/dialogue.json")], [true, {"MY_01_": {"A": "A NEW LAND.>GO EAST"}}])
	ModFiles.set_roots([mod_dir])
	NPC._dialogue = {}
	ModInfo.edit = false
	var main := boot_main()
	enter(main, "_TownA_1")
	settle(main)
	var who_is: Array = in_group("townsfolk").filter(func(n: NPC) -> bool: return n.spawn_i == i + 1)
	eq("TEXT", "in the game this person says it", who_is.map(func(n: NPC) -> String: return n.greet_text), ["A NEW LAND.>GO EAST"])
	who_is[0].talk(null)
	var box: DialogueBox = get_nodes_in_group("dialogue_ui")[0]
	eq("TEXT", "... in the box", [DialogueBox.talk_line(), box._raw], ["A NEW LAND.>GO EAST", "A NEW LAND.>GO EAST"])
	box.shut()
	main.queue_free()
	NPC._dialogue = {}
	await process_frame

class_name TextBook
extends RefCounted
## What people say (data/dialogue.json): how a text is shown in a field, what the box of the game makes of it, and who
## says it. In the table < ends a line, > ends one with a longer pause, _ is a blank without the sound of typing.

const FILE := "res://data/dialogue.json"
## Two signs that are on no keyboard and that the font of the editor has: nobody types one by accident
const PAUSE := "҂"                             # U+0482, shown at the end of a line that ends with >
const QUIET := "‗"                             # U+2017, shown for _
const WIDTH := (DialogueBox.CLMS * DialogueBox.CELL - DialogueBox.TEXT_OFF - DialogueBox.CELL) / UIFont.GLYPH_W      # letters between the text's left edge and the frame
const SIGNS := "<>_"                           # mean something in the table, so they cannot be written
## What a keyboard or another program writes, and the game does not have
const TYPED := {"\t": " ", "\r": "", "’": "'", "‘": "'", "…": "...", "–": "-", "—": "-"}
const NEW := "MY_%02d_"                        # the numbers of new texts
const SPOOKY := "res://data/halloween_dialogue_remap.json"      # number -> the one that is said at Halloween in its place
const LAST_ROOM := "_WestA_3B"                 # where the game ends
const FAIRY := 8                               # spells
const SUMMON := 256
const SHOP := ["A", "D", "E", "F"]             # the offers of a shop keeper
## Texts of the original that nobody has in a room and that the game says all the same
const ELSEWHERE := {"00_13_": "The signs of Old Kasuto say this when the randomizer has moved the towns."}
const NEEDS := {"NPC_B": ["A", "B", "C", "D", "E"], "NPC_D": ["A", "B", "C", "E"]}      # parts for which these two have no other
## Kind, or kind:version, -> part -> when it is said (npc.gd _pick_ver, _lesson_page; npc_merchant.gd; zelda.gd)
const WHEN := {
	"NPC_4": {"A": "In front of the house"},
	"NPC_5": {"A": "Until her quest is done", "B": "When her quest is done"},
	"NPC_6": {"A": "When he teaches his stab", "B": "When Link knows it already"},
	"NPC_7": {"A": "When he teaches his spell"},
	"NPC_8": {"A": "Until Link has the fairy", "B": "When Link has the fairy"},
	"NPC_9:2": {"A": "Until Link has Bagu's note", "B": "When Link has Bagu's note"},
	"NPC_9:4": {"A": "At first", "B": "From the fourth time on"},
	"NPC_9:5": {"A": "At first", "B": "From the fourth time on"},
	"NPC_9:6": {"A": "At first", "B": "When Link has talked with Error's friend (version 7)"},
	"NPC_9:8": {"A": "At first", "B": "When version 15 has been asked seven times"},
	"NPC_9:11": {"A": "At first", "B": "When Link has talked with version 10"},
	"NPC_9:12": {"A": "At first", "B": "When Link gets the item beside this person (version 11 has sent him)", "C": "When the item is gone"},
	"NPC_9:15": {"A": "At first", "B": "From the fourth time on", "C": "From the seventh time on"},
	"NPC_B": {"A": "The offer. The game writes the price in front of it", "B": "When Link has too few points", "C": "When he has won", "D": "When he has lost", "E": "After that"},
	"NPC_C": {"": ""},                         # never
	"NPC_D": {"A": "The offer. The game writes the price where -P stands", "B": "When Link has too few points", "C": "When he has bought it",
		"D": "The offer when the randomizer has shuffled the items, with the price where -P stands", "E": "The offer when he has said NO eight times, at half the price", "G": "When he has bought it, with shuffled items"},
	"Zelda:1": {"A": "At the end of the game"},
	"Zelda:2": {"01": "When Link has the bottle", "02": "When she gives him the bottle, in the second quest"}}


# ------------------------------------------------------------------ how it is written
## As it stands in a field: a new line is a new line.
static func shown(t: String) -> String:
	return t.replace("_", QUIET).replace(">", PAUSE + "\n").replace("<", "\n")


## As it stands in the table. The pause belongs to the end of its line, so there it goes, wherever it is.
static func raw(t: String) -> String:
	for s: String in TYPED:
		t = t.replace(s, TYPED[s])
	for s in SIGNS:
		t = t.replace(s, "")
	var out := ""
	var rows := t.split("\n")
	for i in rows.size():
		out += rows[i].replace(PAUSE, "").replace(QUIET, "_").to_upper()
		if i < rows.size() - 1:
			out += ">" if PAUSE in rows[i] else "<"
	return out.rstrip("<")


## The signs in a field that raw() leaves out, "" = none
static func lost(t: String) -> String:
	return " ".join(Array(SIGNS.split("")).filter(func(s: String) -> bool: return s in t))


## The parts of an entry in order: "A" is what is said first, "A_skip" and the like are none
static func parts(e: Variant) -> Array:
	var out: Array = e.keys().filter(func(k: Variant) -> bool: return not str(k).ends_with("_skip")) if e is Dictionary else []
	out.sort()
	return out


## The first part of an entry on one line, for lists
static func words(e: Variant) -> String:
	var names := parts(e)
	return plain(str(e[names[0]])) if not names.is_empty() else ""


static func plain(t: String) -> String:
	return " ".join(t.replace("<", " ").replace(">", " ").replace("_", " ").split(" ", false))


# ------------------------------------------------------------------ what the box makes of it
## What DialogueBox.open_text begins with
static func _typed(t: String) -> String:
	return t if t.strip_edges() != "" else DialogueBox.DIALOGUE_DEF


## The lines as DialogueBox._put writes them: a fifth goes on behind the fourth.
static func lines(t: String) -> PackedStringArray:
	var out: PackedStringArray = [""]
	for c in _typed(t):
		if c != "<" and c != ">":
			out[-1] += " " if c == "_" else c
		elif out.size() < DialogueBox.MAX_LINES:
			out.append("")
	return out


## How far below the upper edge of the box the first line stands (DialogueBox._text_y_off)
static func top(t: String) -> int:
	var n := _ends(_typed(t)) + 1
	return DialogueBox.TEXT_OFF + (-4 if n == DialogueBox.MAX_LINES else (2 if n == DialogueBox.MAX_LINES - 1 else 4))


static func _ends(t: String) -> int:
	return t.count("<") + t.count(">")


## What is wrong with a text as it stands in the table. Without the frame (`framed`: Zelda) a line may be longer.
static func faults(t: String, framed := true) -> PackedStringArray:
	if t.strip_edges() == "":
		return ["There is nothing in it: the box says %s." % DialogueBox.DIALOGUE_DEF]
	var out: PackedStringArray = []
	var rows := _typed(t).replace(">", "<").split("<")
	if rows.size() > DialogueBox.MAX_LINES:
		out.append("There are %d lines, the box has room for %d: the rest is written behind the fourth." % [rows.size(), DialogueBox.MAX_LINES])
	for i in mini(rows.size(), DialogueBox.MAX_LINES) if framed else 0:
		var over := rows[i].rstrip(" _").length() - WIDTH
		if over > 0:
			out.append("Line %d is %d letter%s too long." % [i + 1, over, "s" if over > 1 else ""])
	var unknown := {}
	for c in t.to_upper():
		if not c in UIFont.CHARSET and not c in SIGNS:
			unknown[c] = true
	if not unknown.is_empty():
		out.append("The game does not have %s and shows a sign for a wrong letter." % " ".join(unknown.keys()))
	return out


# ------------------------------------------------------------------ the texts of the adventure
static func all(p: ModProject) -> Dictionary:
	var d = p.data(FILE)
	return d if d is Dictionary else {}


## The entry with this number, {} = there is none
static func entry(p: ModProject, id: Variant) -> Dictionary:
	var e = all(p).get(id) if id is String else null
	return e if e is Dictionary else {}


## The one of the original, {} = it has none
static func built_in(p: ModProject, id: String) -> Dictionary:
	var e = p.own_at(FILE, [id])
	return e if e is Dictionary else {}


## A number for a new text. Those of the original, also those that the game puts together itself (the people in the
## streets, main.gd spawn_townsperson; Halloween; the randomizer's hints), begin with two signs out of 0 to 9 and A to Z
## and "_"; these cannot be mistaken for one of them. One that somebody in a room still asks for is not free either.
static func free_id(p: ModProject) -> String:
	var used := {}
	said(p, used)
	used.merge(all(p))
	var n := 1
	while used.has(NEW % n):
		n += 1
	return NEW % n


# ------------------------------------------------------------------ who says it
## The people whom a SpNPA lets walk through the streets have their texts from the town (main.gd spawn_townsperson).
static func gossip(town: String) -> Array:
	var first := 40 if town == "_Bulblin" else (4 if town in ["_Nabooru", "_Darunia", "_New_Kasuto", "_Old_Kasuto"] else 0)
	return range(first, first + 4).map(func(n: int) -> String: return "02_%02d_" % n)


## Spell (-1: the second lesson of the spell FAIRY) -> the text of the last wise man who teaches it. All who teach it say
## that one (main.gd _teacher_dialogue).
static func teachers(p: ModProject) -> Dictionary:
	var out := {}
	for part: String in ["rooms", "tiles"]:
		var all_of = p.at(RoomBook.ROOMS, [part])
		for k: String in all_of if all_of is Dictionary else {}:
			for row: Dictionary in RoomBook.tables(p.at(RoomBook.ROOMS, [part, k, "spawns"])):
				if row.get("obj") == "NPC_7":
					out[-1 if RoomBook.number(row, "ver", 1) == 2 else RoomBook.number(row, "spell_id")] = str(row.get("dialogue", ""))
	return out


## The numbers of what the entity of this row says in the game. That need not be the one that stands in the row.
static func of_row(p: ModProject, room: String, row: Dictionary, taught: Dictionary) -> Array:
	var obj := str(row.get("obj", ""))
	var ver := RoomBook.number(row, "ver", 1)
	match obj:
		"SpNPA":
			return gossip(str(p.at(RoomBook.ROOMS, ["towns", room], "")))
		"Zelda":                               # cutscene_gameend_1b.gd _zelda_line, main.gd _populate_spawns
			return ["0Z_00_"] if ver == 1 and room == LAST_ROOM else (["0Z_01_"] if ver == 2 and room != LAST_ROOM else [])
		"NPC_7":
			var spell := RoomBook.number(row, "spell_id")
			return [taught.get(-1 if ver == 2 and spell == FAIRY else spell, str(row.get("dialogue", "")))]
	return [row.dialogue] if obj.begins_with("NPC_") and row.get("dialogue") is String else []


## Number -> [[room, place in RoomBook.rows, the row], ...], in the order of the rooms. `asked` gets the numbers that stand
## in the rows, whether they are said (of_row) or not.
static func said(p: ModProject, asked := {}) -> Dictionary:
	var out := {}
	var taught := teachers(p)
	for room: String in RoomBook.all(p):
		var rows := RoomBook.rows(p, room)
		for i in rows.size():
			if rows[i].get("dialogue") is String:
				asked[rows[i].dialogue] = true
			for id: String in of_row(p, room, rows[i], taught):
				out.get_or_add(id, []).append([room, i, rows[i]])
	return out


## Number -> the rooms where somebody says it
static func speakers(p: ModProject) -> Dictionary:
	var out := {}
	var who := said(p)
	for id: String in who:
		out[id] = []
		for at: Array in who[id]:
			if not at[0] in out[id]:
				out[id].append(at[0])
	return out


## When the one of this row says this part of a text, "" = never. `last` = the last part of the text
static func when(row: Dictionary, part: String, last := "") -> String:
	var obj := str(row.get("obj", ""))
	var ver := RoomBook.number(row, "ver", 1)
	var spell := RoomBook.number(row, "spell_id")
	if obj == "NPC_4" and part == last:        # npc.gd enter_text
		return "In the house" if part != "A" else "In front of the house and in it"
	if obj == "NPC_7" and part == "B" and spell == SUMMON or obj == "NPC_7" and part == "E" and spell == FAIRY:
		return "When Link knows the spell already" if part == "B" else "When the spell went wrong"
	var says: Dictionary = WHEN.get("%s:%d" % [obj, ver], WHEN.get(obj, {}))
	return says.get(part, "What is said" if part == "A" and says.is_empty() else "")


## Why the game never says a part of what this kind says, for the kinds where one might wonder
static func why_never(obj: String) -> String:
	return {"NPC_7": "When Link knows the spell already, the game itself writes a hint to the circle of boulders.",
		"NPC_C": "The game makes up the words of a stone tablet by itself."}.get(obj, "")


## Does the box ask YES or NO with it?
static func asks(row: Dictionary, part: String) -> bool:
	return row.get("obj") == "NPC_B" and part == "A" or row.get("obj") == "NPC_D" and part in SHOP


## The text with the price that the game writes into it: a game host has his in front of everything, a shop keeper
## where -P stands (npc_merchant.gd).
static func priced(row: Dictionary, part: String, t: String) -> String:
	var ver := RoomBook.number(row, "ver", 1)
	if not asks(row, part):
		return t
	if row.obj == "NPC_B":
		return str(NpcMerchant.GAME_COST.get(ver, 0)) + t
	var cost := int(NPC.SHOP_COST.get(ver, 10))
	return NPC._insert_cost(t, maxi(NpcMerchant.BARGAIN_MIN, cost >> 1) if part == "E" else cost)


## Why the one of this row does not say what it should, "" = nothing is wrong
static func row_fault(p: ModProject, room: String, row: Dictionary) -> String:
	var obj := str(row.get("obj", ""))
	var id = row.get("dialogue")
	if obj == "NPC_C":
		return why_never(obj)
	if obj == "Zelda":
		var hers := of_row(p, room, row, {})
		return "" if id in hers or id == null else ("Zelda always says text %s." % hers[0] if not hers.is_empty() else "Zelda does not speak in this room.")
	if not obj.begins_with("NPC_"):
		return ""
	if id == null:
		return "Choose a text: without one the box says %s." % DialogueBox.DIALOGUE_DEF
	var e := entry(p, id)
	if e.is_empty():
		return "There is no text %s: the box says %s. Choose another one." % [id, DialogueBox.DIALOGUE_DEF]
	if obj == "NPC_7":
		var real: String = of_row(p, room, row, teachers(p))[0]
		if real != str(id):
			return "In the game this wise man says text %s: all who teach the same spell say the same. Change that text, or give him another spell." % real
	var gone: Array = NEEDS.get(obj, []).filter(func(part: String) -> bool: return not e.has(part))
	if not gone.is_empty():
		return "Text %s has no part %s: there the box says %s. On the page Texts, copy one that a %s has and change the copy." % [id, ", ".join(gone), DialogueBox.DIALOGUE_DEF, EntityBook.title(obj).to_lower()]
	return ""

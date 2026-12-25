extends "res://tests/sweep/pass2/editor_kinds.gd"
## Every enemy, boss and trap of data/entity_values.json (tools/entity_values.gd) made by the game itself, in an
## outdoor room and in the Great Palace, where the code changes many of them: first as in the original, then with
## numbers of an adventure, which have to win over every table and everything the code sets.

const VALUES := "res://data/entity_values.json"
## Their init2 scripts set the colour after the table: an adventure cannot change it (Snaraa_init1.gml:4, Blooby_init2.gml:47-50,
## Bubble_init2.gml:41, FieryMoa_init2.gml:1)
const KEEP := {"Snaraa:1": "BLU", "Blooby:1": "PUR", "Blooby:2": "RED", "BubbA:1": "BLU", "Moa_B:1": "ORG"}
const PLACES := ["_WestA_3", "_PalcG_00"]
const MINE := {"hp": 77, "xp": 33, "attack": 5, "sword": true, "beam": true, "fire": false, "thunder": 1, "drop": 2, "colour": "PUR", "speed": 5}
## These need not be there three steps after their row: two bosses are no GameObj, three come in the middle of a
## fight, and two come from a source some time later
const NEVER := ["Barba01:1", "Thunderbird01:1", "HelmetheadHead01:1", "Rebonack01B:1", "Rebonack01B:2", "Bago01:2", "FaBlA:1"]
## health, strength, experience as GML has them: data_go_prop2(version, palette, body, sensors, HP_IDX, strength, XP_IDX, ...)
## in GameObjectData_Create.gml (line), HP_IDX and XP_IDX counted from 0 in init_data_hp.gml and init_data_xp.gml
const GML := {
	"Horsehead01:1": [32, 3, 100],             # :827   15, 3, 21
	"Ache01:2": [8, 3, 10],                    # :962   6, 3, 10
	"Aneru01:3": [12, 5, 30],                  # :970   8, 5, 14
	"Atta01:1": [32, 2, 25],                   # :982   15, 2, 13
	"Boon01:1": [8, 2, 50],                    # :1033  6, 2, 16
	"DairA:1": [18, 3, 70],                    # :1086  11, 3, 18
	"DairA:2": [24, 3, 100],                   # :1087  13, 3, 21
	"DoomA:1": [32, 4, 100],                   # :1101  15, 4, 21
	"FokkA:1": [48, 6, 150],                   # :1106  17, 6, 22
	"FokkA:2": [96, 6, 250],                   # :1107  22, 6, 24
	"GoriA:3": [18, 2, 30],                    # :1154  11, 2, 14
	"IrKnA:1": [16, 3, 50],                    # :1171  10, 3, 16
	"IrKnA:2": [24, 4, 100],                   # :1172  13, 4, 21
	"IrKnA:3": [56, 4, 150],                   # :1173  18, 4, 22
	"LowdA:1": [4, 1, 3],                      # :1186  4, 1, 3
	"MagoA:1": [32, 4, 200],                   # :1198  15, 4, 23
	"MegmA:1": [4, 2, 5],                      # :1209  4, 2, 5
	"Ra__A:3": [96, 4, 30],                    # :1269  22, 4, 14
	"StalA:2": [12, 2, 50],                    # :1290  8, 2, 16
	"Stallakk:1": [10, 3, 25],                 # :1296  7, 3, 13
}
## The versions that enemies.json has numbers of their own for ("ver_stats"): health and experience by the same lines
const VERSIONS := {
	"Ache01:2": [8, 10],                       # :962   6, 10
	"Aneru01:3": [12, 30],                     # :970   8, 14
	"Bagin01:2": [3, 7],                       # :992   3, 7
	"DairA:2": [24, 100],                      # :1087  13, 21
	"DeelA:2": [4, 3],                         # :1095  4, 3
	"FokkA:2": [96, 250],                      # :1107  22, 24
	"GlzmA:2": [8, 40],                        # :1125  6, 15
	"GoriA:2": [14, 20],                       # :1153  9, 12
	"GoriA:3": [18, 30],                       # :1154  11, 14
	"Ra__A:2": [56, 20],                       # :1268  18, 12
	"Ra__A:3": [96, 30],                       # :1269  22, 14
	"StalA:2": [12, 50],                       # :1290  8, 16
}
var orig := {}


func run() -> void:
	ModInfo.place = ProjectSettings.globalize_path(SaveGame.dir) + "place"
	var p := ModProject.new()
	p.open("numbers")
	EntityBook.load_all()
	orig = JSON.parse_string(ModFiles.read(VALUES))
	var all := {}
	for k: String in orig:
		var o := k.get_slice(":", 0)
		if not all.has(o):
			all[o] = {}
		var m := MINE.duplicate()
		all[o][k.get_slice(":", 1)] = m
	var main := boot_main()
	var seen := {}
	var odd := pass_over(main, p, false, seen)
	eq("NUM", "%d kinds and versions seen in the original: their numbers are the ones the editor shows" % seen.size(), [odd, missing(seen)], [{}, []])
	var other := {}
	for k: String in GML:
		var shown := [orig[k].hp, orig[k].attack, orig[k].xp]
		if shown != GML[k].map(func(n: int) -> Array: return [float(n)]):
			other[k] = shown
	eq("V41", "%d of them against the tables of GML" % GML.size(), other, {})
	versions_of_their_own(main, p)
	p.put(Balance.FILE, ["enemies"], all)
	eq("NUM", "numbers for all of them are saved", p.save(), "")
	ModFiles.set_roots([p.folder])
	seen = {}
	odd = pass_over(main, p, true, seen)
	eq("NUM", "%d with the numbers of an adventure: every one has them, those with a colour of their own keep it" % seen.size(),
		[odd, missing(seen), KEEP.keys().filter(func(k: String) -> bool: return not seen.has(k))], [{}, [], []])
	var shots := {}
	for k: String in Projectile.ATK_LV:
		if Projectile.GM_OBJ.has(k) and k != "spear":
			var s := Projectile.make(k, 0, 0, 1, 512)
			if s.attack_level != MINE.attack:
				shots[k] = s.attack_level
			s.free()
	eq("NUM", "every shot has its strength", shots, {})
	errs.take()
	main.queue_free()
	put_away(ModInfo.place)
	ModFiles.set_roots([])
	await process_frame


## However a row says that it comes, always there or when Link gets near, its version has its numbers and its colour
func versions_of_their_own(main: Node, p: ModProject) -> void:
	var home: Dictionary = main.spawn_db.rooms[PLACES[0]]
	home.erase("spawns")
	var ground := RoomBook.floor_at(RoomBook.map(p, PLACES[0]), 20) * 8
	var colours := {}
	for trigger in ["PRXM", "PRIO"]:
		var got := {}
		colours[trigger] = {}
		for k: String in VERSIONS:
			var row := EntityBook.new_row(k.get_slice(":", 0), Vector2(200, ground))
			row.ver = int(k.get_slice(":", 1))
			row.erase("pal")
			row.trigger = trigger
			main.spawn_db.tiles[home.tile].spawns = [ModProject.as_json(row)]
			enter(main, PLACES[0])
			settle(main)
			step(main, 3)
			for c in main.find_children("*", "Node2D", true, false):
				if c is GameObj and not c.is_queued_for_deletion() and c.own_of == k:
					got[k] = [c.max_hp, c.xp_award]
					colours[trigger][k] = c._mob_idx
		eq("V43", "%s: health and experience of %d versions as in GML" % [trigger, VERSIONS.size()], got, VERSIONS)
	eq("V43", "... and the same colour both ways", colours.PRIO, colours.PRXM)


## What of the table was not made (the shots are looked at by themselves)
func missing(seen: Dictionary) -> Array:
	return orig.keys().filter(func(k: String) -> bool: return not seen.has(k) and not k in NEVER and not orig[k].get("shot", false))


## Makes everything; what is otherwise than expected comes back
func pass_over(main: Node, p: ModProject, mine: bool, seen: Dictionary) -> Dictionary:
	var odd := {}
	for room: String in PLACES:
		var ground := RoomBook.floor_at(RoomBook.map(p, room), 20) * 8
		var home: Dictionary = main.spawn_db.rooms[room]
		var tile: Dictionary = main.spawn_db.tiles[home.tile]
		home.erase("spawns")
		for o: String in EntityBook.kinds:
			if not orig.keys().any(func(k: String) -> bool: return k.get_slice(":", 0) == o):
				continue
			for ver: String in EntityBook.kinds[o].vers:
				var row := EntityBook.new_row(o, Vector2(200, ground))
				row.ver = int(ver)
				row.erase("pal")
				if o == "Boon01":
					row.trigger = "PRIO"           # begins too high above Link to come by itself
				tile.spawns = [ModProject.as_json(row)]
				Player.items = 0
				Player.hp = Player.HP_MAX
				enter(main, room)
				settle(main)
				step(main, 3)
				for c in main.find_children("*", "Node2D", true, false):
					if c is GameObj and not c.is_queued_for_deletion() and not c is Projectile and orig.has(c.own_of) and c.dstate == GameObj.DState.NORMAL:
						seen[c.own_of] = true
						var bad := check(c, orig[c.own_of], mine)
						if bad != "":
							odd[c.own_of] = "%s: %s" % [room, bad]
				errs.take()
	return odd


func check(c: GameObj, was: Dictionary, mine: bool) -> String:
	var got := {"hp": c.max_hp, "xp": c.xp_award, "attack": c.attack_level}
	if not mine:
		for f: String in got:
			if not float(got[f]) in was[f]:
				return "%s is %d" % [f, got[f]]
		return ""
	if KEEP.has(c.own_of) and c._mob_idx != KEEP[c.own_of]:
		return "colour is %s, which is not GameMaker's" % c._mob_idx
	var r: Array = c._react if c is EnemyBubble and c.is_dormant else [c.react_sword, c.react_proj, c.react_thunder]
	got.merge({"drop": c.drop_class, "sword": r[0] == 255, "beam": r[1] & 0x101 == 1, "fire": r[1] & 2 != 0, "thunder": r[2],
		"colour": c._mob_idx, "speed": c.get("walk_hspd")})
	for f: String in ValuesPage.fields_of(c.own_of.get_slice(":", 0), was):
		if got[f] != MINE[f]:
			return "%s is %s" % [f, got[f]]
	if "hp" in ValuesPage.fields_of(c.own_of.get_slice(":", 0), was) and c.cur_hp < c.max_hp and c.cur_hp > 1:
		return "health now is %d" % c.cur_hp
	return ""

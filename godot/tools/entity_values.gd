extends "res://tests/sweep/pass2/base.gd"
## What the game gives each enemy, boss and trap in the original -> data/entity_values.json, for the editor's page of
## values: "<object>:<version>" -> {hp, xp, attack: [every value that was seen, by area], sword, beam, fire, thunder,
## drop, colour, speed}. Read off the running game, because many of these numbers are in the code and not in a table.
##   Godot --headless --path godot -s tools/entity_values.gd                    four areas, some minutes
##   ... -- --area=0 --out=FILE   one of them (0-3); then   -- --join=FILE,FILE,FILE,FILE

const OUT := "res://data/entity_values.json"
const ROOMS := ["_WestA_3", "_EastA_", "_PalcA_", "_PalcG_"]
const SKIP := ["People", "Items", "Doors, lifts, platforms"]
const NO_GAME_OBJ := {"BossBarba": "Barba01:1", "BossThunderbird": "Thunderbird01:1"}
var got := {}


func run() -> void:
	var areas := ROOMS
	var file := OUT
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--area="):
			areas = [ROOMS[int(a.trim_prefix("--area="))]]
		elif a.begins_with("--out="):
			file = a.trim_prefix("--out=")
		elif a.begins_with("--join="):
			for f in a.trim_prefix("--join=").split(","):
				var part: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(f))
				for k: String in part:
					if not got.has(k):
						got[k] = part[k].duplicate()
						for list in ["hp", "xp", "attack"]:
							got[k][list] = {}
					for list in ["hp", "xp", "attack"]:
						for n in part[k].get(list, []):
							got[k][list][int(n)] = true
			write(OUT)
			return
	measure(areas)
	write(file)
	await process_frame


func measure(areas: Array) -> void:
	ModInfo.place = ProjectSettings.globalize_path(SaveGame.dir) + "place"
	var p := ModProject.new()
	p.open("values")
	EntityBook.load_all()
	var main := boot_main()
	for room: String in areas:
		if room.ends_with("_"):
			var some := RoomBook.all(p).filter(func(r: String) -> bool: return r.begins_with(room) and RoomBook.map(p, r).get("height") == 32 and RoomBook.floor_at(RoomBook.map(p, r), 20) in range(20, 29))
			room = some[0]
		note(room)
		var ground := RoomBook.floor_at(RoomBook.map(p, room), 20) * 8
		var home: Dictionary = main.spawn_db.rooms[room]
		var tile: Dictionary = main.spawn_db.tiles[home.tile]
		home.erase("spawns")
		for o: String in EntityBook.kinds:
			var group: String = EntityBook.kinds[o].group
			if group in SKIP:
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
				for i in (12 if group == "Enemy sources" else 2):
					step(main, 10)
					look(main)
	main.queue_free()


func write(file: String) -> void:
	for k: String in Projectile.ATK_LV:
		if Projectile.GM_OBJ.has(k):
			got["%s:%d" % Projectile.GM_OBJ[k]] = {"attack": {Projectile.ATK_LV[k]: true}, "shot": true}
	# these come in the middle of a fight (boss_rebonack.gd _knuckle, enemy_fenser.gd: the heads of Helmethead)
	for v in [["Rebonack01B:1", 17, 25], ["Rebonack01B:2", 27, 28], ["HelmetheadHead01:1", 28, 0]]:
		var o := CombatData.obj(v[0].get_slice(":", 0), int(v[0].get_slice(":", 1)))
		got[v[0]] = {"hp": {StatTables.DL_HP_DEFAULT[v[1]]: true}, "xp": {StatTables.DL_XP_DEFAULT[v[2]]: true}, "attack": {int(o.atk_lvl): true}, "boss": true}
	for k: String in ["Barba01:1", "Thunderbird01:1"]:
		if got.has(k):
			got[k].xp = {StatTables.DL_XP_DEFAULT[29 if k[0] == "B" else 32]: true}
			if k[0] == "B":
				got[k].attack = {6: true}      # Thunderbird hurts by his shots only
	var out := {}
	var names := got.keys()
	names.sort()
	for k: String in names:
		out[k] = got[k]
		for f in ["hp", "xp", "attack"]:
			if got[k].has(f):
				out[k][f] = got[k][f].keys()
				out[k][f].sort()
	var f := FileAccess.open(file, FileAccess.WRITE)
	var lines := []
	for k: String in out:
		lines.append(" %s: %s" % [JSON.stringify(k), JSON.stringify(out[k], "", false)])
	f.store_string("{\n%s\n}\n" % ",\n".join(lines))
	f.close()
	note("%d written" % out.size())


func look(main: Node) -> void:
	for c in main.find_children("*", "Node2D", true, false):
		if c.is_queued_for_deletion():
			continue
		var key := ""
		if c is GameObj and not c is Projectile:
			key = c.own_of
		elif c.get_script() != null:
			key = NO_GAME_OBJ.get(c.get_script().get_global_name(), "")
		if key == "" or EntityBook.kinds.get(key.get_slice(":", 0), {}).get("group", "") in SKIP:
			continue
		if not got.has(key):
			got[key] = {"hp": {}, "xp": {}, "attack": {}}
			if c is GameObj:
				var r: Array = c._react if c is EnemyBubble and c.is_dormant else [c.react_sword, c.react_proj, c.react_thunder]
				# no colour for those that set their own in init2: it is not to be changed
				got[key].merge({"sword": r[0], "proj": r[1], "thunder": r[2], "drop": c.drop_class, "colour": c._mob_idx if c.pal_override == "" else "", "boss": c.is_boss})
				if "walk_hspd" in c and not "speed" in Balance.NO_EFFECT.get(key.get_slice(":", 0), []):
					got[key].speed = c.walk_hspd
			else:
				got[key].boss = true
		if c is GameObj:
			if c.dstate != GameObj.DState.NORMAL:
				continue
			got[key].hp[c.max_hp] = true
			got[key].xp[c.xp_award] = true
			got[key].attack[c.attack_level] = true
		else:
			got[key].hp[c.max_hp] = true

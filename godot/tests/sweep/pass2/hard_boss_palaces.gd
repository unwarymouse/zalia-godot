extends "hard_bosses.gd"
## OWN_ERRORS (script errors are checked at the end)
## HARD with shuffled bosses: the helpers are enemies of the palace the boss stands in (the user, 2026-12-25). Each of the
## six arenas in each of the five other palaces, with the row the shuffle writes for it (rando_gen.gd, randomize_dungeon_boss),
## in both quests.
## After `--`: names of arenas, to run only those; "shuffle" for the file with every shuffle on.

## palace -> [at the start, at half health]
const THERE := {
	1: [["StalA01:8", "StalA01:8"], ["IrKnA01:16", "IrKnA01:16"]],
	2: [["Aneru01:12", "Aneru01:12"], ["StalA:12", "StalA:12"]],
	3: [["IrKnA01:16", "IrKnA01:16"], ["IrKnA02:24", "IrKnA02:24"]],
	4: [["Myu_A:3", "Myu_A:3"], ["WizaA:1", "WizaA:1"]],
	5: [["Aneru01:12", "Aneru01:12"], ["Myu_A:3", "Myu_A:3"]],
	6: [["StalA:12", "StalA:12"], ["WizaA:1", "WizaA:1"]],
}
## Barba: one alone, at half health
const ONE := {1: "Bot_A:3", 2: "StalA:12", 3: "Myu_A:3", 4: "WizaA:1", 5: "Aneru01:12"}
const ARENAS := {"_PalcA_D": 1, "_PalcB_14": 2, "_PalcC_E": 3, "_PalcD_D": 4, "_PalcE_6": 5, "_PalcF_16": 6}


func expected(room: String, palace: int) -> Array:
	match room:
		"_PalcD_D":
			return [["Moa_B:16", "Moa_B:16"], THERE[palace][1]]      # Carock's Moas go with him: the user's order
		"_PalcF_16":
			return [[], [ONE[palace]]]
	return THERE[palace]


func moved(room: String, palace: int, quest: int) -> void:
	var tag := "%s in palace %d%s" % [room, palace, ", second quest" if quest == 2 else ""]
	var want := expected(room, palace)
	RandoData.overlay = {room + "_Dungeon_Num": palace, room + "_Dungeon_Area": "_Palc%s_" % "ABCDEF"[palace - 1]}
	var b := await fight(room, quest)
	if not eq("HARD", tag + ": the fight begins", b != null, true):
		return
	eq("HARD", tag + ": the palace", Player.current_dungeon, palace)
	var hard: HardBoss = m._hard_boss
	var dir: BossDirector = b.director
	await frames(2)
	var first := brought()
	eq("HARD", tag + ": who comes at the start", kinds(first), want[0])
	if room != "_PalcD_D":
		check_way(tag + " start", first, dir)
		await stay(tag + " start", first, dir)
	for e in hard.alive_helpers():
		e.queue_free()
	await frames(2)
	if b is BossHelmethead:
		b.heads_popped = 2
	elif b is BossRebonack:
		b.cur_hp = 7
	else:
		b.cur_hp = b.max_hp >> 1
	await wait(func(): return not brought().is_empty(), 60)
	var second := brought()
	eq("HARD", tag + ": who comes at half health", kinds(second), want[1])
	check_way(tag + " half", second, dir)
	await stay(tag + " half", second, dir)


## Ten seconds: nobody hurts them, so all must still live, in the arena and not under its floor.
func stay(tag: String, l: Array, dir: BossDirector) -> void:
	var out := 0
	var gone_at := -1
	for i in 600:
		await frames(1)
		for e in l:
			if not is_instance_valid(e) or e.dstate != GameObj.DState.NORMAL:
				gone_at = i if gone_at < 0 else gone_at
				continue
			var d := GameObj.gm_dims(e)
			out += int(e.xl < dir.arena_xl - 2 or e.xl + d.x > dir.arena_xr + 2 or e.yt + d.y > dir.ground_y + 40)
	eq("HARD", tag + ": they stay, all of them [frames outside, first one gone at]", [out, gone_at], [0, -1])


## A file with every shuffle on, as --rando-gen sets it up: each arena belongs to the palace the generator wrote down,
## and the first one that moved is played.
func by_the_generator() -> void:
	var setts := RandoGen.debug_lane_settings()
	RandoGen.generate_for_slot(1, 777, [1], setts, false)
	RandoData.debug_file = RandoData.sidecar_path(1)
	RandoData.debug_settings = setts
	SaveGame.quest_num = 1
	RandoData.load_for_slot(1, 1)
	var to := {}
	for room in ARENAS:
		var host := str(RandoData.rd("_Boss_Scene_Name%s_Normal" % room, room))     # the arena it stands in for
		to[room] = ARENAS[host]
		eq("SHUFFLE", room + ": its palace", HardBoss.moved_to(room), 0 if host == room else ARENAS[host])
	var seen: Array = to.values()
	seen.sort()
	eq("SHUFFLE", "one arena for each palace", seen, [1, 2, 3, 4, 5, 6])
	note("shuffled: %s" % to)
	for room in ["_PalcA_D", "_PalcB_14", "_PalcC_E"]:
		if to[room] == ARENAS[room]:
			continue
		var b := await fight(room)
		await frames(2)
		eq("SHUFFLE", "%s in palace %d: who comes at the start" % [room, to[room]], [b != null, kinds(brought())], [true, THERE[to[room]][0]])
		break
	RandoData.debug_file = ""
	RandoData.debug_settings = {}


func run() -> void:
	await boot(20)
	make_file(1)
	await title_to_select()
	await play_slot(1)
	Player.atk_level = 8
	Player.level_mag = 8
	Player.level_lif = 8
	Player.xp_next = 9999
	HardMode.forced = 1
	var a := OS.get_cmdline_user_args()
	for quest in [1, 2]:
		for room in ARENAS.keys().filter(func(r: String) -> bool: return a.is_empty() or r in a):
			# Carock's room has another map in the second quest (PalcD_026), with a bridge of blocks that crumble over lava. Where
			# Link stands on it, it breaks under a helper too, who falls to his death, as he should: "they stay" is not true there.
			if quest == 2 and room == "_PalcD_D":
				continue
			for palace in THERE:
				if palace != ARENAS[room]:
					await moved(room, palace, quest)
	SaveGame.quest_num = 1
	RandoData.clear()
	for room in ARENAS:
		eq("HARD", room + ": not moved without a shuffle", HardBoss.moved_to(room), 0)
	if a.is_empty() or "shuffle" in a:
		await by_the_generator()
	RandoData.clear()
	HardMode.forced = -1
	eq("HARD", "script errors", errs.take(), [])

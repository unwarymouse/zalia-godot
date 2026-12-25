extends "res://tests/sweep/pass2/base.gd"
## Third pass of the bug sweep: T01 to T05 and T09, each check with its line of the original.
##   run_tests.ps1 -Only third_pass
## P3_ONLY=T01,T03 in the environment runs a part. End line P3_REPRO_OK:checks=N only when every check of the parts that
## were asked for ran and passed, else P3_REPRO_FAIL:checks=N failed=M.
## Checks marked (guard) hold today and must still hold after a repair.
const PLAN := {"T01": 6, "T02": 13, "T03": 6, "T04": 5, "T05": 7, "T09": 3}

func run() -> void:
	var only := OS.get_environment("P3_ONLY")
	var parts: Array = PLAN.keys() if only == "" else Array(only.split(","))
	m = boot_main()
	await process_frame
	var want := 0
	for p in parts:
		want += PLAN[p]
		var before := _pass + _fail
		await call("part_" + p)
		if _pass + _fail - before != PLAN[p]:
			print("NOTE %s ran %d checks of %d" % [p, _pass + _fail - before, PLAN[p]])
	if _fail == 0 and _pass == want:
		print("P3_REPRO_OK:checks=%d" % want)
	else:
		print("P3_REPRO_FAIL:checks=%d of %d failed=%d" % [_pass + _fail, want, _fail])

# ------------------------------------------------------------------ playing
## n steps of the game; the engine frees between them what was given up, as in play.
func steps(n := 1, held := 0) -> void:
	for i in n:
		Player.xp = 0                            # no level-up menu in between
		Player.xp_pending = 0
		step(m, 1, held)
		await process_frame

func arrived(most := 600) -> bool:
	var row := 0
	for i in most:
		await steps()
		row = row + 1 if m.mode == m.Mode.SIDE_SCROLL and m.player != null and m._change_timer <= 0 \
			and not m._leaving.is_valid() and not m._room_spawn_due and m.player.entry_walk == 0 else 0
		if row == 3:
			return true
	return false

func begin(room: String, ex := "") -> void:       # a run starts in this room
	Player.debug_invincible = true
	enter(m, room, ex, true)
	await arrived()

## Out by the exit `ex` and back in by the door he came through.
func out_and_in(ex: String) -> bool:
	var home: String = m.current_room
	m._travel(m._find_exit(home, ex))
	await arrived()
	var away: String = m.current_room
	m._travel(m._exit_enter)
	await arrived()
	if away == home or m.current_room != home:
		note("out_and_in %s %s: went to %s, now in %s" % [home, ex, away, m.current_room])
		return false
	return true

## Out of the palace to the overworld and in again: the area starts anew (g_Room_Start.gml:431-438).
func new_visit(gate: String, gate_exit: String, room: String) -> void:
	m._enter_room(gate, gate_exit)
	await arrived()
	m._travel_to_ow({"name": gate_exit})
	for i in 400:
		await steps()
		if m.mode == m.Mode.OVERWORLD and m._change_timer <= 0:
			break
	m._travel_from_ow(gate, gate_exit)
	await arrived()
	if room != gate:
		m._enter_room(room, "")
		await arrived()

func put(x: int, y: int) -> void:
	m.player.xl = x
	m.player.yt = y
	m.player.vspd = 0
	m.player.hspd = 0
	Player.hp = Player.HP_MAX

## Carries Link there at a pace the view can keep: what is off the view does not act.
func walk_to(x: int, y: int) -> void:
	var at: int = m.player.xl
	while at != x:
		at = move_toward(at, x, 3)
		put(at, y)
		await steps()
	put(x, y)
	await steps(20)

func first(c: Callable) -> Variant:
	for e in in_group("spawned"):
		if c.call(e):
			return e
	return null

func fairy() -> Variant:
	return first(func(e): return e is RestoreFairy)

func statue() -> Variant:
	return first(func(e): return e is StabStatue)

func jar() -> Variant:
	return first(func(e): return e is ItemPickup and e.obj_name == "ItmE0" and not e.collected)

func ambusher() -> Variant:
	return first(func(e): return e is GameObj and e.combat_objver in ["IrKnA02", "FokkA01"])

func kill(e: GameObj) -> void:
	e.stun_timer = 0
	if e.dstate == GameObj.DState.NORMAL:
		e.damage_from_sword(9999, m.player, e.xl)
		e.die_start()

# ------------------------------------------------------------------ T01
## RestoreFairy_update.gml:22-26 `state = 0` without GOB_despawn; GOB_rm_end_clean_up_1.gml:30-33 gives the row back only
## while `state` holds; go_spawn_priorities.gml:61 leaves out a row without permission. Respawn type 2.
func part_T01() -> void:
	await begin("_PalcA_7")
	var ok := fairy() != null
	await out_and_in("_PalcA_720")
	eq("T01", "(guard) a fairy that was not touched is there at the next entry", ok and fairy() != null, true)
	var f = fairy()
	Player.hp = 16
	for i in 900:
		if not is_instance_valid(f) or f.is_queued_for_deletion():
			break
		if f.sub_state == RestoreFairy.Sub.IDLE:
			m.player.xl = int(f.position.x)
			m.player.yt = int(f.position.y)
		await steps()
	eq("T01", "(guard) she fills the hearts and is gone", Player.hp == Player.HP_MAX and fairy() == null, true)
	eq("T01", "(guard) Link is free again", m.player.pc_lock, false)
	await out_and_in("_PalcA_720")
	eq("T01", "used: she is not there at the next entry", fairy() == null, true)
	await new_visit("_PalcA_00", "_PalcA_0020", "_PalcA_7")
	eq("T01", "(guard) she is back after the palace was left", fairy() != null, true)
	await begin("_PalcA_7")
	eq("T01", "(guard) she is there when a run starts", fairy() != null, true)

# ------------------------------------------------------------------ T02
## Link lands to the left of it, steps up to it and strikes: standing, kneeling and from a jump, until `done`.
func stab_at(at: Callable, done: Callable) -> bool:
	await walk_to(at.call().x - 40, at.call().y - 24)
	for gap in [22, 18, 26]:
		for how in ["stand", "kneel", 2, 8, 14, 20, 26]:
			var p: Vector2i = at.call()
			put(p.x - gap - 4, p.y - 24)
			m.player.x_scale = 1
			await steps(40)
			for i in 12:
				if m.player.xl >= p.x - gap:
					break
				await steps(1, GameInput.R)
			var held: int = GameInput.D if str(how) == "kneel" else 0
			await steps(6, held)
			if how is int:
				await steps(how, GameInput.A)
			await steps(1, GameInput.B | held)
			for i in 30:
				if done.call():
					return true
				await steps(1, held)
	return done.call()

func open_statue() -> void:
	var s = statue()
	var by_sword := await stab_at(func(): return Vector2i(s.xl, s.yt), func(): return s.fired or s.dead)
	if not by_sword:
		note("the sword did not reach the statue in %s, struck by force_stab" % m.current_room)
		s.force_stab(m.player)

## SpawnByStab_update.gml:53: irandom(99) > 14 is a jar. Seeds whose first draw is an ambusher.
func open_for_ambusher() -> Variant:
	for sd in range(1, 400):
		GmEngineRng.set_seed(sd)
		if GmEngineRng.irandom(99) > 14:
			continue
		var s = statue()
		if s == null:
			return null
		await walk_to(s.xl - 60, s.yt - 12)
		s.force_stab(m.player)
		GmEngineRng.set_seed(sd)
		await steps(2)
		if ambusher() != null:
			return ambusher()
		await out_and_in("_MazIs_7810")           # a jar left lying: the statue comes back
	return null

func part_T02() -> void:
	await begin("_PalcA_00", "_PalcA_0020")
	Player.items |= 2                            # the glove: the statue stands in a block (SpawnByStab_update.gml:14-20)
	await out_and_in("_PalcA_0010")
	eq("T02", "(guard) an unused statue is there at the next entry", statue() != null, true)
	await open_statue()
	await steps(3)
	eq("T02", "(guard) version 1 gives a jar", jar() != null, true)
	await steps(40)
	await out_and_in("_PalcA_0010")
	# SpStA still has its state: GOB_rm_end_clean_up_1.gml:30-33
	eq("T02", "(guard) jar left lying: the statue is there at the next entry", statue() != null and not statue().dead, true)
	await open_statue()
	await steps(60)
	var j = jar()
	eq("T02", "(guard) and gives its jar again", j != null, true)
	var mp0: int = Player.restore_timer_mp
	Player.mp = 0
	var took := false
	if j != null:
		took = await stab_at(func(): return Vector2i(jar().position) if jar() != null else Vector2i.ZERO, func(): return jar() == null)
	await steps(30)
	note("jar: taken %s, magic %d, refill %d, Link at %d,%d" % [took, Player.mp, Player.restore_timer_mp, m.player.xl, m.player.yt])
	eq("T02", "(guard) the sword takes the jar and the magic runs in", took and (Player.mp > 0 or Player.restore_timer_mp > mp0), true)
	await out_and_in("_PalcA_0010")
	# GO_destroy_1a.gml:26-36: the jar takes the statue with it, state 0, the row stays used up
	eq("T02", "jar taken: the statue gives nothing at the next entry", statue() == null, true)
	await new_visit("_PalcA_00", "_PalcA_0020", "_PalcA_00")
	eq("T02", "(guard) it is back after the palace was left", statue() != null, true)
	await begin("_MazIs_78", "_MazIs_7820")
	var a = await open_for_ambusher()
	eq("T02", "(guard) version 2 can send an ambusher", a != null, true)
	await steps(30)
	await out_and_in("_MazIs_7810")
	eq("T02", "(guard) ambusher left alive: the statue is there at the next entry", statue() != null and not statue().dead, true)
	a = await open_for_ambusher()
	var came: bool = a != null
	await steps(10)
	if came:
		m._enigma_transform()
	await steps(5)
	var turned: bool = came and not is_instance_valid(a)
	await out_and_in("_MazIs_7810")
	# update_spell_effects.gml:88-89 state = 0, no GO_destroy_1a; update_GameObjectMgr.gml:80-87 plain instance_destroy
	eq("T02", "(guard) ambusher turned by ENIGMA: the statue is there at the next entry", turned and statue() != null, true)
	a = await open_for_ambusher()
	came = a != null
	await steps(30)
	if is_instance_valid(a):
		kill(a)
	await steps(120)
	eq("T02", "(guard) the ambusher dies", came and not is_instance_valid(a), true)
	await out_and_in("_MazIs_7810")
	eq("T02", "ambusher killed: the statue gives nothing at the next entry", statue() == null, true)
	await begin("_MazIs_78", "_MazIs_7820")
	eq("T02", "(guard) it is there when a run starts", statue() != null, true)

# ------------------------------------------------------------------ T03, T04
## qual_spawn_3a.gml, written from the original. SPAWN_DIST1 8, SPAWN_DIST2 24 (g_Create.gml:1174-1177).
static func in_rect(px: int, py: int, x: int, y: int, w: int, h: int) -> bool:
	return px >= x and px < x + w and py >= y and py < y + h

static func gm_qual(xl: int, w_: int, yt: int, h_: int, type1: bool) -> bool:
	if (GmView.view_lock & 15) == 15:
		return false
	var xc := xl + w_
	var yc := yt + h_
	var x := GmView.xl - w_
	var y := GmView.yt - h_
	var w := GmView.w + w_ * 2
	var h := GmView.h + h_ * 2
	if type1:
		x -= 24
		w += 48
		y -= 24
		h += 48
	if in_rect(xc, yc, x, y, w, h) or not in_rect(xc, yc, x - 8, y - 8, w + 16, h + 16):
		return false
	var right := xc >= x + w
	var left := not right and xc <= x
	var down := yc >= y + h
	var up := not down and yc <= y
	var dx: bool = GmView.view_dir_x > 0.5
	var dy: bool = GmView.view_dir_y > 0.5
	if right and dx and not GmView.view_lock & 1:
		return xc >> 3 >= (x + w) >> 3 and xc >> 3 <= (x + w + 8) >> 3
	if left and not dx and not GmView.view_lock & 2:
		return xc >> 3 >= (x - 8) >> 3 and xc >> 3 <= x >> 3
	if down and dy and not GmView.view_lock & 4:
		return yc >> 3 >= (y + h) >> 3 and yc >> 3 <= (y + h + 8) >> 3
	if up and not dy and not GmView.view_lock & 8:
		return yc >> 3 >= (y - 8) >> 3 and yc >> 3 <= y >> 3
	return false

func alive_at(ord: int) -> Variant:
	return first(func(e): return e is GameObj and e.spawn_idx == ord and e.dstate == GameObj.DState.NORMAL)

## Moves Link by (dx, dy) a step. [steps on which the original makes the row again, whether the port had it on the first]
func scroll(row: Dictionary, ord: int, dx: int, dy: int, n: int, hold_y := -1) -> Array:
	var x: int = m.player.xl
	var y: int = m.player.yt
	var due := 0
	var there := false
	var off_view := true
	for i in n:
		x += dx
		y += dy
		put(x, y if hold_y < 0 else hold_y)
		var had := alive_at(ord) != null
		await steps()
		if not had and due == 0 and gm_qual(int(row.x), 8, int(row.y), 8, true):
			due = i + 1
			there = alive_at(ord) != null
			off_view = not in_rect(int(row.x) + 8, int(row.y) + 8, GmView.xl, GmView.yt, GmView.w, GmView.h)
	return [due, there, off_view]

func part_T03() -> void:
	# the port's gate itself against the script, with random views, directions and locks
	var keep := [GmView.xl, GmView.yt, GmView.view_dir_x, GmView.view_dir_y, GmView.view_lock]
	var r := RandomNumberGenerator.new()
	r.seed = 3
	var differ := 0
	var hits := 0
	for i in 60000:
		GmView.xl = r.randi_range(0, 544)
		GmView.yt = r.randi_range(0, 240)
		GmView.view_dir_x = r.randi_range(0, 1)
		GmView.view_dir_y = r.randi_range(0, 1)
		GmView.view_lock = [0, 0, 3, 12, 15, r.randi_range(0, 15)][r.randi_range(0, 5)]
		var x: int = GmView.xl + [r.randi_range(-60, -20), r.randi_range(GmView.w - 10, GmView.w + 50)][r.randi_range(0, 1)]
		var y := GmView.yt + r.randi_range(-60, GmView.h + 50)
		var want := gm_qual(x, 8, y, 8, true)
		hits += int(want)
		differ += int(want != m.qual_spawn_3a(x, 8, y, 8, 1))
	GmView.xl = keep[0]
	GmView.yt = keep[1]
	GmView.view_dir_x = keep[2]
	GmView.view_dir_y = keep[3]
	GmView.view_lock = keep[4]
	eq("T03", "(guard) the view test is the original's (60000 views, %s)" % ("many hits" if hits > 500 else "FEW HITS %d" % hits), differ if hits > 500 else -1, 0)
	# a shaft: GameObjectB_step.gml:92-95 + GOB_despawn.gml:5, then only the view decides
	await begin("_PalcC_11", "_PalcC_1140")
	var rows := rows_of(m, "_PalcC_11")
	put(200, 440)
	await steps(5)
	var o := 21
	var row: Dictionary = rows[o - 1]
	note("shaft: row %d %s" % [o, row])
	var e = alive_at(o)
	var was: bool = e != null
	if was:
		kill(e)
	for i in 120:
		put(200, 440)
		await steps()
	eq("T03", "(guard) killed in view: not back while its place is in view", was and alive_at(o) == null, true)
	await scroll(row, o, 0, -2, 200)
	var back: Array = await scroll(row, o, 0, 2, 200)
	note("shaft: the rule holds on step %d of the way back, place out of the view %s" % [back[0], back[2]])
	eq("T03", "shaft: back on the step the view test of the original holds", back[0] > 0 and back[1] and back[2], true)
	# a wide room: turned back before 300 px
	var w := ["_MazIs_9", 5, rows_of(m, "_MazIs_9")[4]]    # Bot_A at (624,128), one page high
	await begin(w[0])
	row = w[2]
	o = w[1]
	var hy: int = int(row.y) - 16
	put(int(row.x) - 100, hy)
	for i in 60:
		put(int(row.x) - 100, hy)
		await steps()
	put(int(row.x) - 285, hy)                    # the view stands so that he comes in from the right
	await scroll(row, o, 2, 0, 90, hy)
	e = alive_at(o)
	note("wide: %s row %d %s, enemy there %s" % [w[0], o, row, e != null])
	if e != null:
		kill(e)
	for i in 120:
		put(m.player.xl, hy)
		await steps()
	var left := 0                               # until the place has left the view and its margins, then back at once
	while left < 400 and int(row.x) + 8 < GmView.xl + GmView.w + 48:
		put(m.player.xl - 2, hy)
		await steps()
		left += 1
	var far: int = absi(int(row.x) - m.player.xl)
	back = await scroll(row, o, 2, 0, 60, hy)
	note("wide: he turned at %d px, the rule holds on step %d" % [far, back[0]])
	eq("T03", "wide room, turned back at less than 300 px: back on the step the view test holds", far < 300 and back[0] > 0 and back[1] and back[2], true)
	# killed at the edge while the view stands still, looking his way: the test holds at once, 24 px outside the picture
	e = alive_at(o)
	if e == null:                                # today: not back yet; make him come as the original would
		await begin(w[0])
		put(int(row.x) - 330, hy)
		await steps(5)
		await scroll(row, o, 2, 0, 60, hy)
		e = alive_at(o)
	while e != null and gm_qual(int(row.x), 8, int(row.y), 8, true) == false and m.player.xl > int(row.x) - 330:
		put(m.player.xl - 1, hy)
		await steps()
	var at: int = m.player.xl
	put(at - 24, hy)
	await steps()
	for i in 200:                                # sweep right until the place is in the strip, then stand
		put(m.player.xl + 1, hy)
		await steps()
		if gm_qual(int(row.x), 8, int(row.y), 8, true):
			break
	at = m.player.xl
	e = alive_at(o)
	if e != null:
		kill(e)
	var gone := -1
	var again := -1
	for i in 160:
		put(at, hy)
		await steps()
		if gone < 0 and not is_instance_valid(e):
			gone = i
		if again < 0 and gone >= 0 and alive_at(o) != null:
			again = i
	var holds := gm_qual(int(row.x), 8, int(row.y), 8, true)
	note("edge: dead on step %d, there again on step %d, the rule holds: %s" % [gone, again, holds])
	eq("T03", "killed at the edge, view at rest: there again as soon as he is dead, as the test holds", holds and gone >= 0 and again >= 0 and again - gone <= 1, true)
	# the next entry of the room
	await begin("_PalcG_50", "_PalcG_5040")
	e = first(func(x): return x is GameObj and x.spawn_idx >= 0 and x.respawn_type == 1 and x.react_spell > 0)
	was = e != null
	o = e.spawn_idx if was else -1
	if was:
		kill(e)
	await steps(110)
	await out_and_in("_PalcG_5040")
	await steps(3)
	eq("T03", "(guard) a killed type 1 is there at the next entry", was and alive_at(o) != null, true)

## update_spell_effects.gml:88-89: `timer = 0; state = 0;`, no GOB_despawn: the row stays used up until the area starts anew,
## or for respawn type 3 until the next entry (g_Room_Start_1a.gml:31-35).
func part_T04() -> void:
	await begin("_PalcG_50", "_PalcG_5040")
	var e = first(func(x): return x is GameObj and x.spawn_idx >= 0 and x.respawn_type == 1 and x.react_spell > 0)
	var was: bool = e != null
	var o: int = e.spawn_idx if was else -1
	m._enigma_transform()
	await steps(3)
	var turned: bool = was and not is_instance_valid(e)
	await out_and_in("_PalcG_5040")
	await steps(3)
	eq("T04", "type 1 turned by ENIGMA: not there at the next entry", turned and alive_at(o) == null, true)
	# the same visit: the repair of T03 alone would bring it back here
	await begin("_PalcC_11", "_PalcC_1140")
	var row: Dictionary = rows_of(m, "_PalcC_11")[20]
	put(200, 440)
	await steps(5)
	e = alive_at(21)
	was = e != null
	m._enigma_transform()
	await steps(3)
	turned = was and not is_instance_valid(e)
	await scroll(row, 21, 0, -2, 200)
	var back: Array = await scroll(row, 21, 0, 2, 200)
	eq("T04", "(guard) type 1 turned by ENIGMA: not back in the same visit either", turned and back[0] > 0 and alive_at(21) == null, true)
	# type 2 made with the room (_PRIO): the one such row
	await begin("_MazIs_7E", "_MazIs_7E20")
	e = alive_at(3)
	was = e != null
	if was:
		put(e.xl - 60, m.player.yt)
		await steps(2)
	m._enigma_transform()
	await steps(3)
	turned = was and not is_instance_valid(e)
	await out_and_in("_MazIs_7E20")
	eq("T04", "type 2 of the room's own list (Moa_B, _MazIs_7E) turned by ENIGMA: not there at the next entry", turned and alive_at(3) == null, true)
	# type 3: LowdA
	await begin("_MazIs_4F", "_MazIs_4F20")
	e = alive_at(2)
	was = e != null
	m._enigma_transform()
	await steps(3)
	turned = was and not is_instance_valid(e)
	await out_and_in("_MazIs_4F20")
	eq("T04", "(guard) type 3 turned by ENIGMA: there at the next entry", turned and alive_at(2) != null, true)
	await new_visit("_PalcC_00", "_PalcC_0020", "_PalcC_11")
	put(200, 440)
	await steps(5)
	eq("T04", "(guard) type 1 turned by ENIGMA: back after the palace was left", alive_at(21) != null, true)

# ------------------------------------------------------------------ T05
## Another program holds `path` so that nobody else can open it. Lets go when `free` appears.
func hold_file(path: String) -> bool:
	var d := ProjectSettings.globalize_path(SaveGame.dir)
	for f in ["held.flag", "free.flag", "freed.flag"]:
		if FileAccess.file_exists(SaveGame.dir + f):
			DirAccess.remove_absolute(SaveGame.dir + f)
	OS.create_process("pwsh", ["-NoProfile", "-NonInteractive", "-Command",
		"$h=[IO.File]::Open('%s','Open','Read','None'); Set-Content '%sheld.flag' x; for($i=0;$i -lt 900 -and -not (Test-Path '%sfree.flag');$i++){Start-Sleep -Milliseconds 50}; $h.Close(); Set-Content '%sfreed.flag' x" % [
			ProjectSettings.globalize_path(path), d, d, d]])
	return await flag("held.flag")

func flag(n: String) -> bool:
	for i in 800:
		if FileAccess.file_exists(SaveGame.dir + n):
			return true
		OS.delay_msec(50)
	return false

func let_file_go() -> bool:
	write_text(SaveGame.dir + "free.flag", "x")
	return await flag("freed.flag")

func part_T05() -> void:
	m.queue_free()
	await process_frame
	await process_frame
	played_file(1, 1000)
	Player.xp = 2000
	SaveGame.save("WestA_000")                    # the file 2000, its .bak 1000
	var disk := read_text(SaveGame.slot_path(1))
	await boot(4)
	eq("T05", "(guard) the file screen is up", await title_to_select(), true)
	eq("T05", "(guard) another program holds the file", await hold_file(SaveGame.slot_path(1)), true)
	eq("T05", "held: the card does not offer the older game", SaveGame.read_slot_card(1).created, false)
	Player.xp = 0
	m._fsel.main_cursor = 0
	await press(KEY_ENTER)
	var played := await wait(func(): return m.mode == m.Mode.SIDE_SCROLL and m.player != null, 600)
	note("held, ENTER on the file: a run began %s, XP %d" % [played, Player.xp])
	eq("T05", "held: ENTER does not begin a run with the older game", played, false)
	await let_file_go()
	SaveGame.load_save()
	eq("T05", "(guard) let go: the newer game is there, its file untouched", [Player.xp, read_text(SaveGame.slot_path(1)) == disk], [2000, true])
	# what must not change: a file that can be opened but not read as a game takes .bak; held preferences too
	write_text(SaveGame.slot_path(1), disk.left(200))
	SaveGame.load_save()
	eq("T05", "(guard) a damaged file still takes its .bak", Player.xp, 1000)
	OptionsMenu.snd_vol = 3
	OptionsMenu.save_prefs()
	OptionsMenu.snd_vol = 4
	OptionsMenu.save_prefs()
	OptionsMenu.snd_vol = 5                       # the value a program starts with
	await hold_file(OptionsMenu.prefs_path)
	OptionsMenu.load_prefs()
	var vol: int = OptionsMenu.snd_vol
	await let_file_go()
	eq("T05", "(guard) held preferences: the last but one, not the factory settings", vol, 3)

# ------------------------------------------------------------------ T09
## update_spell_effects.gml:70-86 goes through dl_gob1 only. SpStA is a Spawner, a GOB2 (GameObject_create.gml:103-118 puts it
## in dl_gob2), so ENIGMA never reaches it, although its row in the property table carries ReactEnigma 1.
func part_T09() -> void:
	await begin("_PalcA_00", "_PalcA_0020")
	var s = statue()
	put(s.xl - 100, s.yt)
	await steps(5)
	var seen: bool = GmView.ocs_hv3(m.gm_ocs(s))
	var bots := func() -> int: return in_group("spawned").filter(func(e): return e is GameObj and e.combat_objver.begins_with("Bot_A")).size()
	var before: int = bots.call()
	m._enigma_transform()
	await steps(3)
	eq("T09", "ENIGMA with an unused statue in view: the statue stays", seen and statue() != null, true)
	eq("T09", "and no Bot comes out of it", bots.call() - before, 0)
	await begin("_PalcG_50", "_PalcG_5040")
	before = bots.call()
	var old := in_group("spawned").filter(func(e): return e is GameObj and e.react_spell > 0)
	m._enigma_transform()
	await steps(3)
	eq("T09", "(guard) an enemy in view is still turned", before > 0 and old.filter(func(e): return is_instance_valid(e)).is_empty(), true)

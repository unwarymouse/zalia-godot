extends "res://tests/sweep/pass1/base.gd"
## JumpReach (the editor's idea of Link's jumps) against the game: the same path frame by frame, no place where a
## player who presses at random stands that it does not know, and every jump ends where the game says. In rooms made
## here also what `next` makes of it: low walls, holes, ledges, doors.

const GROUND := 28                             # row of the ground in the rooms made here, 128 x 32 tiles
const NOWHERE := Vector2i(-1, -1)              # he finds no ground


func run() -> void:
	var m := boot_main()
	Player.debug_invincible = true
	enter(m, "_WestA_3")
	settle(m)
	for c: Array in [[false, 1, 40, false], [false, -1, 3, false], [true, 1, 40, false], [true, 1, 40, true], [false, 1, 40, true]]:
		path(m, c)
	for room in ["_PalcA_3", "_PalcC_2", "_DthMt_3"]:
		player_at_random(m, room)
	for room in ["_PalcA_3", "_WestA_3", "_DthMt_3"]:
		every_jump(m, room)
	enter(m, "_WestA_3")
	settle(m)
	low_walls(m)
	between_blocks(m)
	holes(m)
	ledges(m)
	doors_with_up()
	ponds(m)
	no_place_in_a_wall(m)
	Player.spells_active = 0
	Player.debug_invincible = false


## `c` = the arguments of JumpReach.arc: running, side, frames that jump is held, spell
func path(m: Node, c: Array) -> void:
	for e in in_group("enemies"):
		e.queue_free()
	var pl: Player = m.player
	pl.place_at(20, 27)
	pl.hspd_sub = 0
	step(m, 6)
	var side: int = GameInput.R if c[1] > 0 else GameInput.L
	pl.hspd_dir = c[1]
	if c[0]:
		step(m, 40, side)
	Player.spells_active = 2 if c[3] else 0
	var from := Vector2i(pl.xl, pl.yt)
	var sim := JumpReach.arc(c[0], c[1], c[2], c[3], 120, pl.hspd_sub)
	var bad := []
	var n := 0
	for i in 90:
		step(m, 1, side | (GameInput.A if i < c[2] else 0))
		if i > 5 and pl.ogr == 0:
			break
		n += 1
		if Vector2i(sim[i]) != Vector2i(pl.xl, pl.yt) - from:
			bad.append(i)
	eq("ARC", "running %s, side %d, held %d, spell %s: %d frames in the air" % (c + [n]), [bad, n > 10], [[], true])


func player_at_random(m: Node, room: String) -> void:
	Player.spells_active = 0
	enter(m, room)
	settle(m)
	step(m, 20)
	var pl: Player = m.player
	var size := Vector2i(pl.solid_w, pl.solid_h)
	var walls := PackedInt32Array()
	for v in pl.solid:
		walls.append(v & 3)
	var got := JumpReach.places(walls, size, [stands(pl)])
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var stood := {}
	var odd := {}
	var held := 0
	for i in 2500:
		if i % 12 == 0:
			held = [GameInput.R, GameInput.L, 0, GameInput.R, GameInput.L][rng.randi() % 5] | (GameInput.A if rng.randf() < 0.6 else 0)
		step(m, 1, held)
		if m.current_room != room or m.mode != m.Mode.SIDE_SCROLL or m._change_timer > 0:
			break                              # he has left
		if pl.ogr == 0 and pl.cs & 4 and pl.elevator == null and pl.yt % 8 == 0:
			var c := stands(pl)
			stood[c] = true
			if not range(-1, 2).any(func(d: int) -> bool: return got.has(c + Vector2i(d, 0))):
				odd[c] = true
	eq("REACH", "%s: %d places known, he stood on %d" % [room, got.size(), stood.size()], [odd.keys(), stood.size() > 2], [[], true])


static func stands(pl: Player) -> Vector2i:
	return Vector2i(floori((pl.xl + 4) / 8.0), pl.yt / 8 + 4)


## Jumps from every fifth column of the room, each from standing and running, held for long and short, also back
func every_jump(m: Node, room: String) -> void:
	enter(m, room)
	settle(m)
	step(m, 20)
	var size := Vector2i(m.player.solid_w, m.player.solid_h)
	var walls := PackedInt32Array()
	for v in m.player.solid:
		walls.append(v & 3)
	var wall := func(x: int, y: int) -> bool: return y >= 0 and walls[y * size.x + x] == 1
	var n := 0
	var roof := 0
	var deep := 0
	var other := []
	for x in range(16, size.x - 16, 5):        # not out of the room at its sides
		for y in range(5, size.y):
			if walls[y * size.x + x] == 0 or range(1, 5).any(func(i: int) -> bool: return range(-1, 2).any(func(d: int) -> bool: return wall.call(x + d, y - i))):
				continue
			for spell in [false, true]:
				# running, side at the start, side held in the air, frames that jump is held
				for c: Array in [[false, 0, 0, 8], [false, 1, 1, 60], [false, -1, -1, 1], [true, 1, 1, 60], [true, -1, -1, 8], [true, 1, -1, 60]]:
					var at := body(Vector2i(x, y))
					var there := lands_at(m, room, at, c, spell)
					if there == JumpReach.OUT:
						continue
					var got: Array[Vector2i] = []
					JumpReach._fly(walls, size, at, JumpReach._start(c[0], c[1], spell), c[2], c[3], got)
					n += 1
					roof += int(range(5, 9).any(func(i: int) -> bool: return wall.call(x, y - i)))
					deep += int(there == NOWHERE)
					if got != ([] if there == NOWHERE else [there]):
						other.append([Vector2i(x, y), c, spell, there, got])
	eq("JUMP", "%s: %d jumps, %d of them close under a ceiling, %d into a pit, end where the game says" % [room, n, roof, deep], [other, n > 200], [[], true])


# ------------------------------------------------------------------ rooms made here
## A wall one tile high at each height of his body, and one of 2 x 2, from both sides: how far does he walk?
func low_walls(m: Node) -> void:
	for r: Rect2i in [Rect2i(60, 24, 1, 1), Rect2i(60, 25, 1, 1), Rect2i(60, 26, 1, 1), Rect2i(60, 27, 1, 1), Rect2i(60, 25, 2, 2), Rect2i(60, 23, 2, 1)]:
		var walls := made([r])
		var got := []
		var game := []
		for dir: int in [1, -1]:
			var c := Vector2i(60 - 6 * dir, GROUND)
			put(m, body(c), dir, walls)
			step(m, 120, GameInput.R if dir > 0 else GameInput.L)
			game.append(clampi((m.player.xl + 4) >> 3, 54, 66))
			while absi(c.x - 60) <= 6 and JumpReach.next(walls, Vector2i(128, 32), c).has(c + Vector2i(dir, 0)):
				c.x += dir
			got.append(clampi(c.x, 54, 66))
		eq("NEXT", "a wall of %d x %d, %d rows above the ground: he walks as far as in the game" % [r.size.x, r.size.y, GROUND - r.end.y], got, game)


## Among single tiles of wall that hang in the air at random: all that `next` says of a place, and nothing else, is what
## the game makes of the same steps and jumps.
func between_blocks(m: Node) -> void:
	var size := Vector2i(128, 32)
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var n := 0
	var others := 0
	var other := []
	for k in 6:
		var list := []
		for i in 45:
			list.append(Rect2i(20 + rng.randi() % 88, 13 + rng.randi() % 14, 1, 1))
		var walls := made(list)
		for x in range(24, 104, 7):
			var c := Vector2i(x, GROUND)
			if range(24, 28).any(func(y: int) -> bool: return walls[y * 128 + x] + walls[y * 128 + x + 1] != 0):
				continue
			var spell := n % 2 == 1
			var game := []
			for dir: int in [-1, 1]:           # a step
				put(m, body(c), dir, walls)
				for i in 40:
					step(m, 1, GameInput.R if dir > 0 else GameInput.L)
					if (m.player.xl + 4) >> 3 != x:
						game.append(c + Vector2i(dir, 0))
						break
			for dir: int in [-1, 0, 1]:
				for held in JumpReach.HELD:
					for how: Array in [[false, dir, dir, held]] + ([[true, dir, dir, held], [true, dir, -dir, held]] if dir != 0 else []):
						var there := lands_at(m, "_WestA_3", body(c), how, spell, walls)
						if not there in game:
							game.append(there)
			var got := JumpReach.next(walls, size, c, spell)
			n += 1
			for to in game + got:
				if not to in game or not to in got:
					others += 1
					if other.size() < 6:
						other.append("%s to %s: %s" % [c, to, "not in the game" if to in got else "only in the game"])
	eq("NEXT", "among hanging blocks: %d places, all that the game does and nothing else" % n, [others, other, n > 40], [0, [], true])


## The widest hole that he gets over, to the right and to the left
func holes(m: Node) -> void:
	for spell in [false, true]:
		for wide: int in [10, 11, 12] if spell else [7, 8, 9]:
			var walls := made([])
			for y in range(GROUND, 32):
				for x in range(50, 50 + wide):
					walls[y * 128 + x] = 0
			var game := []
			var got := []
			for dir: int in [1, -1]:
				var over := func(to: Vector2i) -> bool: return to.y == GROUND and (to.x >= 49 + wide if dir > 0 else to.x <= 49)
				var edge := 49 * 8 + 3 if dir > 0 else (50 + wide) * 8 - 12      # the last pixel on which he stands
				game.append(range(0, 16).any(func(i: int) -> bool:
					return over.call(lands_at(m, "_WestA_3", Vector2i(edge - i * dir, GROUND * 8 - 32), [true, dir, dir, 60], spell, walls))))
				got.append(range(0, 6).any(func(i: int) -> bool:
					return JumpReach.next(walls, Vector2i(128, 32), Vector2i((49 if dir > 0 else 49 + wide) - i * dir, GROUND), spell).any(over)))
			eq("NEXT", "a hole of %d tiles, to the right and to the left%s: as in the game" % [wide, " with JUMP" if spell else ""], [got, game], [game, [wide % 10 % 7 < 2, wide % 10 % 7 < 2]])


## He walks over the edge of a ledge, to both sides, and goes on, lets go or turns: he comes down where he does in the game.
func ledges(m: Node) -> void:
	var walls := made([Rect2i(50, 14, 14, 1)])
	for dir: int in [1, -1]:
		var c := Vector2i(63 if dir > 0 else 49, 14)
		var game := {}
		for steer: int in [-1, 0, 1]:
			for i in 8:                        # each pixel of a tile once
				put(m, body(Vector2i(56, 14)) + Vector2i(i, 0), dir, walls)
				var pl: Player = m.player
				while pl.cs & 4 and pl.yt < 14 * 8:
					step(m, 1, GameInput.R if dir > 0 else GameInput.L)
				for k in 100:
					step(m, 1, [GameInput.L, 0, GameInput.R][steer + 1])
					if pl.cs & 4:
						break
				game[Vector2i((pl.xl + 4) >> 3, (pl.yt + 32) >> 3)] = true
		var got: Array = JumpReach.next(walls, Vector2i(128, 32), c, false)
		var jumps: Array = []                  # these end on the ground as well
		for start in [body(c), body(c) + Vector2i(7, 0)]:
			for held in JumpReach.HELD:
				for how: Array in [[false, 0, 0, held], [false, 1, 1, held], [false, -1, -1, held], [true, 1, 1, held], [true, 1, -1, held], [true, -1, -1, held], [true, -1, 1, held]]:
					jumps.append(lands_at(m, "_WestA_3", start, how, false, walls))
		var falls := got.filter(func(to: Vector2i) -> bool: return to.y == GROUND and not to in jumps)
		eq("NEXT", "over the edge to the %s: he comes down where the game says" % ("right" if dir > 0 else "left"),
			[falls.filter(func(to: Vector2i) -> bool: return not game.has(to)), falls.size() > 0], [[], true])


## A door that needs Up can be walked past; one that takes him at once cannot.
func doors_with_up() -> void:
	var size := Vector2i(128, 32)
	var walls := made([Rect2i(39, 0, 1, 28), Rect2i(80, 0, 1, 28)])
	var door := Rect2(60 * 8, 24 * 8, 16, 32)
	var beyond := func(all: Dictionary) -> bool: return all.keys().any(func(c: Vector2i) -> bool: return c.x > 70)
	var high := Rect2(60 * 8, 0, 16, 28 * 8)
	var at_once := JumpReach.places(walls, size, [Vector2i(45, GROUND)], false, [high])
	var up := JumpReach.places(walls, size, [Vector2i(45, GROUND)], false, [], [door])
	eq("DOOR", "one that takes him at once: he does not get past it", [beyond.call(at_once), JumpReach.stuck(at_once).size()], [false, 0])
	eq("DOOR", "one that needs Up: he does, and gets out from everywhere", [beyond.call(up), JumpReach.stuck(up).size()], [true, 0])


## Deep water before him, narrow and wide, flat and deep: of all steps and jumps those are left that do not drown him in
## the game.
func ponds(m: Node) -> void:
	var size := Vector2i(128, 32)
	var walls := made([])
	for pond: Rect2i in [Rect2i(60, 27, 2, 1), Rect2i(60, 26, 5, 2), Rect2i(60, 24, 12, 4)]:
		var water := PackedByteArray()
		water.resize(128 * 32)
		var liquid := PackedInt32Array()
		liquid.resize(128 * 32)
		for y in range(pond.position.y, pond.end.y):
			for x in range(pond.position.x, pond.end.x):
				water[y * 128 + x] = 1
				liquid[y * 128 + x] = 172
		var bad := []
		var drowned := 0
		for x: int in [50, 55, 57, 58, 59, pond.end.x - 1]:      # the last one: on the ground in it
			var c := Vector2i(x, GROUND)
			var game := []
			var list := [[false, 1, 1, 0], [false, -1, -1, 0]]       # a step to each side
			for dir: int in [-1, 0, 1]:
				for held in JumpReach.HELD:
					list.append_array([[false, dir, dir, held]] + ([[true, dir, dir, held], [true, dir, -dir, held]] if dir != 0 else []))
			for how: Array in list:
				put(m, body(c), how[1], walls)
				var pl: Player = m.player
				pl.liquid = liquid
				pl.hspd = (Player.HSPD_MAX1 * how[1]) & 255 if how[0] else 0
				pl.hspd_sub = 0
				var side: int = [GameInput.L, 0, GameInput.R][how[2] + 1]
				var to := NOWHERE
				for i in 200:
					step(m, 1, side | (GameInput.A if i < how[3] else 0))
					if pl.state == Player.PC_state.DROWN:
						break
					if how[3] == 0 and (pl.xl + 4) >> 3 != x or how[3] > 0 and i > 0 and pl.cs & 4 and pl.vspd < 128:
						to = Vector2i((pl.xl + 4) >> 3, GROUND)
						break
				if to == NOWHERE:
					drowned += 1
					enter(m, "_WestA_3")
					settle(m)
					step(m, 40)                # until nothing of it is left in him
				elif not to in game:
					game.append(to)
			var got := JumpReach.next(walls, size, c, false, [], [], water)
			for to in game + got:
				if not to in game or not to in got:
					bad.append("%s to %s: %s" % [c, to, "not in the game" if to in got else "only in the game"])
		eq("G3-07", "deep water of %d x %d: he drowned %d times, and gets where he does in the game" % [pond.size.x, pond.size.y, drowned], [bad, drowned > 0], [[], true])


## Beside a wall and on a step he does not get into it: else he would climb it from there, row by row.
func no_place_in_a_wall(m: Node) -> void:
	for room: Array in [["_MazIs_9B", 100], ["_PalcA_8", 200], ["_MazIs_F1", 400]]:
		enter(m, room[0])
		settle(m)
		var size := Vector2i(m.player.solid_w, m.player.solid_h)
		var walls := PackedInt32Array()
		for v in m.player.solid:
			walls.append(v & 3)
		var all := JumpReach.places(walls, size, [stands(m.player)], true)
		var bad := all.keys().filter(func(c: Vector2i) -> bool: return range(c.y - 4, c.y).any(func(y: int) -> bool: return y >= 0 and range(c.x, c.x + 2).any(func(x: int) -> bool: return x >= 0 and x < size.x and walls[y * size.x + x] == 1)))
		eq("NEXT", "%s: %d places, none of them in a wall" % [room[0], all.size()], [bad.slice(0, 5), all.size() > 5 and all.size() < room[1]], [[], true])


## The ground and `list` of walls
func made(list: Array) -> PackedInt32Array:
	var walls := PackedInt32Array()
	walls.resize(128 * 32)
	for r: Rect2i in list + [Rect2i(0, GROUND, 128, 32 - GROUND)]:
		for y in range(r.position.y, r.end.y):
			for x in range(r.position.x, r.end.x):
				walls[y * 128 + x] = 1
	return walls


## The upper left corner of his body at a place
static func body(c: Vector2i) -> Vector2i:
	return Vector2i(c.x * 8 - 4, c.y * 8 - 32)


## He stands still with his body at `at` and looks to `look`, in a room with other walls if some are given
func put(m: Node, at: Vector2i, look: int, walls := PackedInt32Array()) -> void:
	for e in in_group("enemies"):
		e.queue_free()
	var pl: Player = m.player
	if not walls.is_empty():
		pl.solid = walls
		pl.liquid = PackedInt32Array()
		pl.spike = PackedInt32Array()
	Player.spells_active = 0
	pl.xl = at.x
	pl.yt = at.y
	pl.vspd = 0
	pl.hspd = 0
	pl.hspd_sub = 0
	pl.ogr = 0
	pl.hspd_dir = -1 if look < 0 else 1        # only the side he looks to is looked at
	pl.update_cs()
	step(m, 2)


## Where he comes down in the game after the jump `c` (every_jump), OUT = he has left the room, NOWHERE = no ground
func lands_at(m: Node, room: String, at: Vector2i, c: Array, spell: bool, walls := PackedInt32Array()) -> Vector2i:
	put(m, at, c[1], walls)
	var pl: Player = m.player
	Player.spells_active = 2 if spell else 0
	pl.hspd = (Player.HSPD_MAX1 * c[1]) & 255 if c[0] else 0
	pl.hspd_sub = 0
	var side: int = [GameInput.L, 0, GameInput.R][c[2] + 1]
	for i in 300:
		step(m, 1, side | (GameInput.A if i < c[3] else 0))
		if m.current_room != room or m._change_timer > 0 or m.mode != m.Mode.SIDE_SCROLL:
			enter(m, room)
			settle(m)
			return JumpReach.OUT
		if pl.yt > pl.solid_h * 8:
			break
		if i > 0 and pl.cs & 4 and pl.vspd < 128:
			var x := (pl.xl + 4) >> 3
			step(m, 1, side)                   # only now he is put onto the ground
			return Vector2i(x, (pl.yt + 32) >> 3)
	return NOWHERE

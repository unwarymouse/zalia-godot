class_name JumpReach
## Where Link gets by walking, jumping and falling. The arithmetic is that of player.gd (_set_jump, _update_vertical,
## _update_horizontal, update_cs, GameObj.update_y2 and solid_clip_correction) with its own constants. Lifts, moving
## platforms, the fairy and what enemies do to him are not in it. And only samples are tried: he starts at one or two
## pixels of a place, holds jump as in HELD and one side from start to end. So "not reached" means "not in a plain way":
## a player who changes sides in the air may still get there.

const HELD := [1, 8, 60]                       # frames that jump is held
const MOST := 400                              # frames until a fall is given up
const OUT := Vector2i(-9999, -9999)            # the place he is at when he has left by a door
const OFF := Vector2i(-1, -1)                  # no place: there is no ground


## His path from a standing place without walls: the pixels he is away from it after each frame. `run` = he comes at
## full speed, `dir` = the side held in the air (-1, 0, 1), `held` = frames that jump is held, `spell` = with JUMP
static func arc(run: bool, dir: int, held: int, spell: bool, frames := 120, sub := 0) -> PackedVector2Array:
	var out := PackedVector2Array()
	var m := _start(run, dir, spell)
	m.hspd_sub = sub
	var at := Vector2i.ZERO
	for i in frames:
		at += _step(m, dir, i < held, dir)
		out.append(at)
	return out


static func _start(run: bool, dir: int, spell: bool) -> Motion44:
	var m := Motion44.new()
	m.hspd = (Player.HSPD_MAX1 * dir) & 255 if run else 0
	var fast := FixedMath.abs8b(m.hspd) >= Player.HSPD_JUMP_HIGH
	m.vspd = Player.VSPD_JUMP2 if spell else Player.VSPD_JUMP1
	if spell:
		m.vspd_grav = Player.GRAVITY_JUMP2_RUN if fast else Player.GRAVITY_JUMP2
	else:
		m.vspd_grav = Player.GRAVITY_JUMP1_RUN if fast else Player.GRAVITY_JUMP1
	return m


## One frame in the air: speed to the side first, then the way down, then the way to the side. `look` = the side he
## moves to, or did last. `head` = it was in a ceiling after the frame before: he rises no further, and hangs there until
## gravity has used up the rest. `stop` = his side was in a wall.
static func _step(m: Motion44, dir: int, jump_held: bool, look: int, head := false, stop := false) -> Vector2i:
	if dir != 0:
		m.hspd = clampi(FixedMath.byte_to_int(m.hspd) + dir * (1 if dir == look else 2), -Player.HSPD_MAX1, Player.HSPD_MAX1) & 255
	var x := m.step_x() if not stop else 0
	var pull := Player.GRAVITY1 if jump_held and m.vspd & 128 else Player.GRAVITY2
	if not head or not m.vspd & 128:
		return Vector2i(x, m.step_y_whole(pull, Player.TERMINAL_VELOCITY))
	if m.vspd != 255:                          # only once: the pull adds up from here on
		m.vspd = 255
		m.vspd_grav = 0
	m.vspd_grav += pull
	m.vspd = (m.vspd + (1 if m.vspd_grav > 255 else 0)) & 255
	m.vspd_grav &= 255
	return Vector2i(x, 0)


## All places where he can stand when he starts at one of `from`. A place is [column, row]: the tile under the left
## one of his two feet, and the row of the ground. `walls` = RoomBook.walls_of, `size` in tiles, `doors` =
## RoomBook.exit_area of each that takes him at once, `up` = of each that needs the key Up, so that he can also walk past.
## Returns place -> the places that lead on from it; with OUT among them he can leave.
static func places(walls: PackedInt32Array, size: Vector2i, from: Array, spell := false, doors := [], up := []) -> Dictionary:
	var seen := {}
	var todo := from.duplicate()
	while not todo.is_empty():
		var c: Vector2i = todo.pop_back()
		if seen.has(c) or c == OUT:
			continue
		seen[c] = next(walls, size, c, spell, doors, up)
		todo.append_array(seen[c])
	return seen


## The places in `all` (from places()) from which no way leads out
static func stuck(all: Dictionary) -> Array:
	var back := {}
	for c in all:
		for to in all[c]:
			back.get_or_add(to, []).append(c)
	var free := {}
	var todo: Array = back.get(OUT, []).duplicate()
	while not todo.is_empty():
		var c: Vector2i = todo.pop_back()
		if not free.has(c):
			free[c] = true
			todo.append_array(back.get(c, []))
	return all.keys().filter(func(c: Vector2i) -> bool: return not free.has(c))


## The places that one step, one fall or one jump leads to. `water` = for each tile whether deep water is there, empty = none.
## `or_drown` = whoever drowns is not stuck: that counts as OUT too
static func next(walls: PackedInt32Array, size: Vector2i, c: Vector2i, spell := false, doors := [], up := [], water := PackedByteArray(), or_drown := false) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var at := body(c)
	if _leaves(at, doors + up):
		out.append(OUT)
		if _leaves(at, doors):
			return out
	for dir: int in [-1, 1]:
		var to := c + Vector2i(dir, 0)
		if has_room(walls, size, to):
			if _ground(walls, size, body(to)):
				out.append(to)
			else:                              # over the edge: he falls, and can steer
				for steer: int in [-1, 0, 1]:
					var m := Motion44.new()
					m.hspd = (Player.HSPD_MAX1 * dir) & 255
					_fly(walls, size, last_pixel(walls, size, c, dir) + Vector2i(dir, 0), m, steer, 0, out, doors, water, or_drown)
	for dir: int in [-1, 0, 1]:
		var starts := [at]
		if last_pixel(walls, size, c, dir) != at:
			starts.append(last_pixel(walls, size, c, dir))
		for from: Vector2i in starts:
			for held: int in HELD:
				_fly(walls, size, from, _start(false, dir, spell), dir, held, out, doors, water, or_drown)
				if can_run(walls, size, from, dir):
					_fly(walls, size, from, _start(true, dir, spell), dir, held, out, doors, water, or_drown)
					_fly(walls, size, from, _start(true, dir, spell), -dir, held, out, doors, water, or_drown)
	return out


## The upper left corner of his 16 x 32 pixels at a place: the first pixel on which he belongs to it
static func body(c: Vector2i) -> Vector2i:
	return Vector2i(c.x * 8 - 4, c.y * 8 - 32)


## Where he stands when he is let go at `c`, OFF = there is no ground below. Where he has no room, the nearest place
## counts where he has: a click into the ground means its top, one half in a wall the place beside it.
static func ground_at(walls: PackedInt32Array, size: Vector2i, c: Vector2i) -> Vector2i:
	c = c.clamp(Vector2i(0, 1), size - Vector2i.ONE)      # row 0 would be on top of the room
	for n in size.y + 1:
		for dx: int in [0, -1, 1] if n > 0 else [0]:
			for dy: int in [absi(dx) - n, n - absi(dx)]:
				var to := c + Vector2i(dx, dy)
				if to.x < 0 or to.x >= size.x or to.y < 1 or to.y >= size.y or not has_room(walls, size, to):
					continue
				while to.y < size.y and not _ground(walls, size, body(to)):
					to.y += 1
				return to if to.y < size.y else OFF
	return OFF


## No wall in the four rows above the ground, where his two feet are: there the game looks at his sides as well
## (player.gd update_cs)
static func has_room(walls: PackedInt32Array, size: Vector2i, c: Vector2i) -> bool:
	for y in range(c.y - 4, c.y):
		for x in [c.x, c.x + 1]:
			if _at(walls, size, Vector2i(x, y) * 8) == 1:
				return false
	return true


## From where he jumps widest to a side: body(c), but at an edge on the right he stands on its last pixel. On the left
## body(c) is that already.
static func last_pixel(walls: PackedInt32Array, size: Vector2i, c: Vector2i, dir: int) -> Vector2i:
	var to := c + Vector2i(1, 0)
	return body(c) + (Vector2i(7, 0) if dir > 0 and has_room(walls, size, to) and not _ground(walls, size, body(to)) else Vector2i.ZERO)


## Is there ground behind him for a run-up?
static func can_run(walls: PackedInt32Array, size: Vector2i, at: Vector2i, dir: int) -> bool:
	return dir != 0 and _ground(walls, size, at - Vector2i(16 * dir, 0))


## A jump or a fall from `at` to its end, in the order of player.gd: he moves, then his feet, his sides and his head are
## looked at, and what they touch counts in the next frame.
static func _fly(walls: PackedInt32Array, size: Vector2i, at: Vector2i, m: Motion44, dir: int, held: int, out: Array[Vector2i], doors := [], water := PackedByteArray(), or_drown := false) -> void:
	var look := FixedMath.byte_dir(m.hspd) if m.hspd != 0 else dir
	var stop := _side(walls, size, at, look)       # beside a wall at the left body() is in it with three pixels
	var head := false
	for i in MOST:
		at += _step(m, dir, i < held, look, head, stop)
		if m.hspd != 0:
			look = FixedMath.byte_dir(m.hspd)
		if _lands(walls, size, at, m.vspd):
			var c := _put_down(walls, size, at)
			if not c in out:
				out.append(c)
			return
		if _drowns(water, size, at):
			if or_drown and not OUT in out:
				out.append(OUT)
			return
		stop = _side(walls, size, at, look)
		if stop:
			m.hspd = 0
		head = _at(walls, size, at + Vector2i(4, 0)) == 1 or _at(walls, size, at + Vector2i(12, 0)) == 1
		if _leaves(at, doors):
			if not OUT in out:
				out.append(OUT)
			return
		if at.y > size.y * 8 or at.x < -16 or at.x > size.x * 8:
			return


## The place where he comes to stand (GameObj.solid_clip_correction): on top of the tile that his feet are in, or of the
## one above it, if that is a wall as well. So he gets onto a step whose edge he has only just missed.
static func _put_down(walls: PackedInt32Array, size: Vector2i, at: Vector2i) -> Vector2i:
	var c := Vector2i((at.x + 4) >> 3, (at.y + 32) >> 3)
	if at.y & 7 == 0 and (_at(walls, size, at + Vector2i(4, 31)) | _at(walls, size, at + Vector2i(12, 31))) != 0:
		c.y -= 1
	var above := c.y * 8 - 1
	if _at(walls, size, Vector2i(at.x + 4, above)) == 1 or _at(walls, size, Vector2i(at.x + 12, above)) == 1:
		c.y -= 1
	return c


## Do his feet stop here? In a wall always, on a platform only near its top (cs_sensors.gd _qual_oneway): so he gets onto
## one whose edge his feet are a little below at the top of a jump.
static func _lands(walls: PackedInt32Array, size: Vector2i, at: Vector2i, vspd: int) -> bool:
	if vspd & 128:
		return false
	var v := _at(walls, size, at + Vector2i(4, 32)) | _at(walls, size, at + Vector2i(12, 32))
	var deep := (at.y + 32) & 7
	return v & 1 != 0 or v & 2 != 0 and (deep < 4 or deep - 1 <= vspd)


## Does his body touch a door?
static func _leaves(at: Vector2i, doors: Array) -> bool:
	var him := Rect2(at, Vector2(16, 32))
	return doors.any(func(d: Rect2) -> bool: return d.intersects(him))


## Does he drown? The middle of his feet is in deep water (player.gd _update_1c). On ground that lies under it he does
## not: there his feet count as in the ground.
static func _drowns(water: PackedByteArray, size: Vector2i, at: Vector2i) -> bool:
	var c := Vector2i((at.x + 7) >> 3, (at.y + 32) >> 3)
	return not water.is_empty() and c.x >= 0 and c.x < size.x and c.y >= 0 and c.y < size.y and water[c.y * size.x + c.x] != 0


## What stands at a pixel. Beside and above the room nothing does.
static func _at(walls: PackedInt32Array, size: Vector2i, px: Vector2i) -> int:
	if px.x < 0 or px.y < 0 or px.x >= size.x * 8 or px.y >= size.y * 8:
		return 0
	return walls[(px.y >> 3) * size.x + (px.x >> 3)]


static func _ground(walls: PackedInt32Array, size: Vector2i, at: Vector2i) -> bool:
	return at.y % 8 == 0 and (_at(walls, size, at + Vector2i(4, 32)) != 0 or _at(walls, size, at + Vector2i(12, 32)) != 0)


## Is his side in a wall? The four points of player.gd: CS_RGT, CS_LFT and the two between them in update_cs
static func _side(walls: PackedInt32Array, size: Vector2i, at: Vector2i, dir: int) -> bool:
	for y in [6, 14, 22, 26]:
		if _at(walls, size, at + Vector2i(15 if dir > 0 else 1, y)) == 1:
			return true
	return false

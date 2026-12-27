class_name HardBoss
extends RefCounted
## Hard: bosses heal, and call helpers. One per room visit, made by main at the end of its spawns.
## A boss is what stands in the group "boss"; an item guard does not (ItemGuard takes him out of it).
##
## What a subclass can use: heal() each frame while its boss fights, call_helpers(), flash(),
## alive_helpers(), remove_helpers(), and step_helpers() once in each frame.

const MEND := 60                 # frames for one point of health
const MEND_CAROCK := 600         # only his own waves hurt him, 2 a time: at one a second nobody beats him
const WARNING := 32              # so long a helper flashes and is harmless, and a boss flashes before he calls
const KEEP_FREE := 3             # enemy slots that are never taken: Helmethead's heads need them
const AWAY := 48                 # px between Link and a helper that comes
const INSIDE := 40               # px between the gate and the place where a helper drops
const FLY_UP := 56               # px over the floor where one flies in
const FOLLOW := 128              # frames between two that fly through the view
const NOWHERE := Vector2i(-1, -1)

## A helper: "obj" and "ver"; "hp" its health (missing: what the kind has); "way" it comes in: "drop" from the
## ceiling, "fade" in where it stands, "fly" in from the side, "cross": it flies through the view by itself; "ends": only on the ground at the arena's two ends;
## "size": of its body, if not 16x16; "bots": the health of the Bots a big one bursts into.
const BOT := {"obj": "Bot_A", "ver": 1, "hp": 3}
const MYU := {"obj": "Myu_A", "ver": 1, "hp": 3}
const MYU2 := {"obj": "Myu_A", "ver": 1, "hp": 6}
const STALFOS := {"obj": "StalA", "ver": 2, "hp": 12, "size": Vector2i(16, 32)}          # blue
const STALFOS_RED := {"obj": "StalA", "ver": 1, "size": Vector2i(16, 32)}
const KNUCKLE := {"obj": "IrKnA", "ver": 1, "size": Vector2i(16, 32)}                     # orange
const KNUCKLE_RED := {"obj": "IrKnA", "ver": 2, "size": Vector2i(16, 32)}
const ANERU := {"obj": "Aneru01", "ver": 1, "hp": 12}
const WIZARD := {"obj": "WizaA", "ver": 1, "hp": 1, "way": "fade", "size": Vector2i(16, 32)}
const WIZARD_ENDS := {"obj": "WizaA", "ver": 1, "hp": 1, "way": "fade", "size": Vector2i(16, 32),
	"ends": true}
const MOA := {"obj": "Moa_B", "ver": 1, "way": "cross", "size": Vector2i(16, 16)}      # drops fire
const BIG_BOT := {"obj": "BoBoA", "ver": 1, "bots": 4, "size": Vector2i(32, 32)}

## Who comes to whom: enemies of the palace the boss is at home in, at the start and at half health. No Bubbles:
## they drain the magic without which Carock and Thunderbird cannot be beaten.
## Ganon and Shadow Link are not here: they do not heal and call nobody.
## Horsehead, Helmethead and Rebonack: the user's lists of 2026-12-25, who had found them too easy.
const CALLS := {
	"BossHorsehead": [[STALFOS_RED, STALFOS_RED], [KNUCKLE, KNUCKLE]],
	"BossHelmethead": [[ANERU, ANERU], [STALFOS, STALFOS]],
	"BossRebonack": [[KNUCKLE, KNUCKLE], [KNUCKLE_RED, KNUCKLE_RED]],
	"BossCarock": [[MOA, MOA], [WIZARD, WIZARD]],    # the Moas: the user's order
	"BossCarock2": [[MOA, MOA], [MYU, MYU]],         # his walls of fire begin at half health as well
	"BossGooma": [[ANERU, ANERU], [MYU, MYU]],
	"BossBarba": [[], [WIZARD_ENDS]],                # a push off a platform is the lava
	"BossThunderbird": [[MYU2, MYU2], [BIG_BOT]],
}
## With shuffled bosses: who comes to a boss who stands in another palace, by its number (the user, 2026-12-25:
## "enemies fit the palace they are in"). A boss whom no shuffle has moved has his row above, the ones before the
## Cross and before Thunderbird too: his helpers live there as well.
const PALACES := {
	1: [[STALFOS_RED, STALFOS_RED], [KNUCKLE, KNUCKLE]],
	2: [[ANERU, ANERU], [STALFOS, STALFOS]],
	3: [[KNUCKLE, KNUCKLE], [KNUCKLE_RED, KNUCKLE_RED]],
	4: [[MYU, MYU], [WIZARD, WIZARD]],
	5: [[ANERU, ANERU], [MYU, MYU]],
	6: [[STALFOS, STALFOS], [WIZARD, WIZARD]],
}
## Barba's arena goes with him, and there a push is the lava: one alone, and it stays on the ground at one end.
const BARBA := {1: BOT, 2: STALFOS, 3: MYU, 4: WIZARD, 5: ANERU}

var helpers: Array = []          # GameObj; some may be freed: alive_helpers()
var _arena: BossDirector = null  # of the boss who called last
var _mends := {}                 # boss (instance id) -> frames since his last point
var _flashes := {}               # who (instance id) -> frames left
var _warned := {}                # helper (instance id) -> harmless frames left
var _stands := {}                # helper (instance id) -> the places a caster may appear at
var _grounds := {}               # helper (instance id) -> the leftmost and rightmost x it may have, if not the arena's
var _bots := {}                  # helper (instance id) -> health of the Bots it bursts into
var _calls := {}                 # boss (instance id) -> [first wave came, second: -1 not yet, else frames until it comes]


static func for_room(main: Node) -> HardBoss:
	return ShadowPhases.new() if str(main.get("current_room")) == ShadowPhases.ROOM else HardBoss.new()


## Each frame, after everything has moved.
func tick(player: Player, main: Node) -> void:
	step_helpers(main, player)
	for boss in main.get_tree().get_nodes_in_group("boss"):
		if not boss.is_queued_for_deletion() and CALLS.has(call_key(boss)):
			_fight(main, player, boss)


## The row of CALLS for this boss.
static func call_key(boss: Node) -> String:
	if boss is BossCarock and (boss as BossCarock).ver == 2:
		return "BossCarock2"
	return str((boss.get_script() as Script).get_global_name())


## The number of the palace this arena has been moved to by the shuffle of the bosses; 0 = it is where it belongs.
static func moved_to(room: String) -> int:
	var num: Variant = RandoData.rd(room + "_Dungeon_Num")
	return int(num) if num != null and PALACES.has(int(num)) else 0


## Who comes to this boss in this room: [at the start, at half health].
static func waves_for(boss: Node, room: String) -> Array:
	var own: Array = CALLS[call_key(boss)]
	var palace := moved_to(room)
	if palace == 0:
		return own
	if boss is BossCarock:
		return [own[0], PALACES[palace][1]]      # the Moas are the user's order for him, wherever he stands
	if boss is BossBarba:
		var one: Dictionary = BARBA[palace].duplicate()
		one["ends"] = true
		return [own[0], [one]]
	return PALACES[palace]


func _fight(main: Node, player: Player, boss: Node) -> void:
	var who := fighter(boss)
	if is_ending(who):
		remove_helpers(main)
		return
	if boss.director.st != BossDirector.St.DUEL or not is_fighting(who):
		return
	heal(who)
	if boss is BossThunderbird and not (boss as BossThunderbird).revealed:
		return                               # until THUNDER he cannot be hurt, and Link needs the magic for it
	var id := boss.get_instance_id()
	if not _calls.has(id):
		_calls[id] = [false, -1]
	var c: Array = _calls[id]
	var waves := waves_for(boss, str(main.get("current_room")))
	if not c[0]:
		c[0] = true
		call_helpers(main, player, boss, waves[0])
	if c[1] == -1 and is_half(boss):
		c[1] = WARNING
		flash(who, WARNING)
	elif c[1] > 0:
		c[1] -= 1
		if c[1] == 0:
			call_helpers(main, player, boss, waves[1])


## The one who fights: Rebonack's rider, once he has got off.
static func fighter(boss: Node) -> Node:
	if boss is BossRebonack and (boss as BossRebonack).dismounted:
		var k = (boss as BossRebonack)._knuckle
		return k if is_instance_valid(k) else null
	return boss


## Helmethead's health starts anew with each helmet, Rebonack gets off below his half.
static func is_half(boss: Node) -> bool:
	if boss is BossRebonack:
		return (boss as BossRebonack).dismounted
	if boss is BossHelmethead:
		return (boss as BossHelmethead).heads_popped >= 2
	return int(boss.cur_hp) * 2 <= int(boss.max_hp)


## Alive, and the death blow has not fallen.
static func is_fighting(boss: Node) -> bool:
	if boss == null or bool(boss.get("dead")) or int(boss.cur_hp) <= 0:
		return false
	if boss is GameObj:
		return (boss as GameObj).dstate == GameObj.DState.NORMAL
	return not (boss.director as BossDirector).death_active()


## The flashing after the death blow is over: from here on the room is cleared for him.
static func is_ending(boss: Node) -> bool:
	if boss == null:
		return true
	if boss is GameObj:
		var g := boss as GameObj
		return g._boss_dying == 0 if g._boss_pending else g.dstate != GameObj.DState.NORMAL
	var d := boss.director as BossDirector
	return d.dying <= 0 if d.pending else d.death_active()


## Call it each frame: one point of health in a second (Carock: in ten), never above the top, never after the death blow.
func heal(boss: Node) -> void:
	if not is_fighting(boss):
		return
	var id := boss.get_instance_id()
	var n: int = _mends.get(id, 0) + 1
	var full := MEND_CAROCK if boss is BossCarock else MEND
	_mends[id] = n % full
	if n == full and int(boss.cur_hp) < int(boss.max_hp):
		boss.cur_hp += 1


## He flashes for so many frames as when he is wounded. step_helpers() goes on with it.
func flash(boss: CanvasItem, frames: int) -> void:
	_flashes[boss.get_instance_id()] = frames


## Brings the helpers of `list` (see BOT) into the arena of `boss`: the first at the end further from Link, the
## next at the other. One that finds no place or no free slot does not come. Gives back those that came.
func call_helpers(main: Node, player: Player, boss: Node, list: Array) -> Array[GameObj]:
	var came: Array[GameObj] = []
	_arena = arena_of(boss)
	if _arena == null or player == null:
		return came
	var side := 1 if player.xl + (Player.WW >> 1) < _arena.arena_x else -1
	for h in list:
		if free_slots() <= KEEP_FREE:
			break
		var way := str(h.get("way", "drop"))
		if way == "cross":
			var f := _bring_flyer(main, h, came.size())
			if f == null:
				break
			came.append(f)
			continue
		var size: Vector2i = h.get("size", Vector2i(16, 16))
		var stands := places(player, size, way, h.get("ends", false))
		var free := stands
		for o in came:
			free = free.filter(func(p: Vector2i) -> bool: return absi(p.x - o.xl) >= 24)
		var edge := 0 if way == "fly" else INSIDE
		var at := nearest(player, free, size.x,
			_arena.arena_xl + edge if side < 0 else _arena.arena_xr - edge - size.x)
		if at == NOWHERE:
			continue
		var e := HardMode.bring(main, str(h.obj), int(h.ver), at.x, at.y, {"dir": -side})
		if e == null:
			break
		if h.has("hp"):
			own_health(e, int(h.hp))
		if h.get("ends", false):
			_grounds[e.get_instance_id()] = _ground_of(stands, at)
		_start(e, h, stands, -side)
		helpers.append(e)
		came.append(e)
		side = -side
	return came


## The first and the last x of the places in one row with `at`.
static func _ground_of(at_all: Array, at: Vector2i) -> Vector2i:
	var i := at_all.find(at)
	var a := i
	while a > 0 and at_all[a - 1].x == at_all[a].x - 8:
		a -= 1
	while i < at_all.size() - 1 and at_all[i + 1].x == at_all[i].x + 8:
		i += 1
	return Vector2i(at_all[a].x, at_all[i].x)


## A Fiery Moa waits outside the view and enters it behind Link's back, as everywhere. The next one follows when
## the one before is in the middle: together they would be one picture.
func _bring_flyer(main: Node, h: Dictionary, nth: int) -> GameObj:
	var e := HardMode.bring(main, str(h.obj), int(h.ver), _arena.arena_xl, GmView.yt)
	if e == null:
		return null
	(e as EnemyFieryMoa).timer = WARNING + FOLLOW * nth
	helpers.append(e)
	return e


## What its own script would only do near Link or after a while, a helper does at once.
func _start(e: GameObj, h: Dictionary, stands: Array, dir: int) -> void:
	var id := e.get_instance_id()
	if e is EnemyCaster:
		_stands[id] = stands                 # it comes with its own fading
		return
	e.harmless = true
	_warned[id] = WARNING
	flash(e, WARNING)
	if e is EnemyJumper and (e as EnemyJumper).kind == EnemyJumper.Kind.STALFOS:
		(e as EnemyJumper)._chain_setup = true    # no chain to hang on
		(e as EnemyJumper).counter = 1
	elif e is EnemyFloat:
		(e as EnemyFloat).facing = dir
		(e as EnemyFloat).counter = 0             # no bullet in the frame it comes
	elif e is EnemyBossBot:
		(e as EnemyBossBot).behavior = true       # else it hides until Link is near
		_bots[id] = int(h.get("bots", 0))


static func own_health(e: GameObj, hp: int) -> void:
	e.health.max_hp = hp
	e.health.cur_hp = hp


static func arena_of(boss: Node) -> BossDirector:
	return (boss as RebonackKnight).arena if boss is RebonackKnight else boss.get("director")


static func free_slots() -> int:
	var n := 0
	for o in GameObj.dl_gob1:
		n += int(GameObj._slot_dead(o))
	return n


## The places in the arena for a body of this size (its upper left corner), from left to right: firm floor of one
## height under all of it, no liquid or spikes on the way down.
func places(player: Player, size: Vector2i, way: String, ends := false) -> Array:
	var out := []
	for x in range(_arena.arena_xl, _arena.arena_xr - size.x + 1, 8):
		var room := space(player, x, size.x)
		if room.y - room.x < size.y + 8:
			continue
		match way:
			"fade":
				out.append(Vector2i(x, room.y - size.y))
			"fly":
				out.append(Vector2i(x, maxi(room.x, room.y - FLY_UP)))
			_:
				out.append(Vector2i(x, room.x))
	if ends and not out.is_empty():
		var a := 1
		while a < out.size() and out[a].x == out[a - 1].x + 8 and out[a].y == out[0].y:
			a += 1
		var b := out.size() - 1
		while b > a and out[b - 1].x == out[b].x - 8 and out[b - 1].y == out[-1].y:
			b -= 1
		out = out.slice(0, a) + out.slice(maxi(a, b))
	return out


## Ceiling (or the view's top) and floor in the view, over the columns from x on; nothing (0, 0) where one cannot stand.
## The swamp under Helmethead in the second quest is shallow.
static func space(player: Player, x: int, w: int) -> Vector2i:
	var top := 0
	var floor_y := -1
	for c in range(x >> 3, ((x + w - 1) >> 3) + 1):
		if c < 0 or c >= player.solid_w:
			return Vector2i.ZERO
		var r := maxi(0, (GmView.yt + 7) >> 3)
		var end := mini(player.solid_h, GmView.yb() >> 3)
		while r < end and _solid(player, c, r):
			r += 1
		top = maxi(top, r << 3)
		while r < end and not _solid(player, c, r):
			var i := r * player.solid_w + c
			if (i < player.liquid.size() and player.liquid[i] == HardExtras.DEEP) or (i < player.spike.size() and player.spike[i] != 0):
				return Vector2i.ZERO
			r += 1
		if r >= end or (player.solid[r * player.solid_w + c] & 1) == 0:
			return Vector2i.ZERO
		if floor_y >= 0 and floor_y != r << 3:
			return Vector2i.ZERO
		floor_y = r << 3
	return Vector2i(top, floor_y)


static func _solid(player: Player, c: int, r: int) -> bool:
	return player.solid[r * player.solid_w + c] != 0


## Of these places the one nearest to x = `want` that is not too close to Link.
static func nearest(player: Player, at: Array, w: int, want: int) -> Vector2i:
	var best := NOWHERE
	for p in at:
		if p.x + w + AWAY > player.xl and p.x < player.xl + Player.WW + AWAY:
			continue
		if best == NOWHERE or absi(p.x - want) < absi(best.x - want):
			best = p
	return best


## Those that live.
func alive_helpers() -> Array[GameObj]:
	var out: Array[GameObj] = []
	for e in helpers:
		if is_instance_valid(e) and not e.is_queued_for_deletion() and e.dstate == GameObj.DState.NORMAL:
			out.append(e)
	return out


## They die with their boss, and pay nothing for it.
func remove_helpers(main: Node) -> void:
	_adopt_bots(main)
	for e in alive_helpers():
		e.own = {}
		e.xp_award = 0
		e.drop_class = 0
		e.die_start()


## Each frame: the flashing, the end of the warning, and that they stay in the arena.
func step_helpers(main: Node, player: Player) -> void:
	for id in _flashes.keys():
		var who = instance_from_id(id)
		if who == null:
			_flashes.erase(id)
		elif _flashes[id] > 0:
			Palette.flash(who, Palette.flash_phase(_flashes[id]))
			_flashes[id] -= 1
		else:
			Palette.flash(who, Palette.flash_phase(int(who.stun_timer)))
			_flashes.erase(id)
	_adopt_bots(main)
	for e in alive_helpers():
		var id := e.get_instance_id()
		if _warned.has(id):
			_warned[id] -= 1
			if _warned[id] == 0:
				_warned.erase(id)
				e.harmless = false
		if e is EnemyCaster:
			if (e as EnemyCaster).counter == 0:
				_appear(e as EnemyCaster, player)
		elif not e is EnemyFieryMoa:              # it flies out of the view and comes back
			_keep_inside(e)


## A caster is gone and has chosen where it comes back, anywhere in the view: the same part of the way along the
## places where it may stand.
func _appear(e: EnemyCaster, player: Player) -> void:
	var at: Array = _stands.get(e.get_instance_id(), []).filter(func(p: Vector2i) -> bool: return p.y == e.yt)
	if at.is_empty() or player == null:
		return
	var i := clampi((e.xl - _arena.arena_xl) * at.size() / maxi(1, _arena.arena_w), 0, at.size() - 1)
	var p := nearest(player, at, e.ww, at[i].x)
	if p != NOWHERE:
		e.place_px(p.x, p.y)


## Not every arena has gates, and a Mau flies through walls. In Barba's a walker would end in the lava.
func _keep_inside(e: GameObj) -> void:
	var at: Vector2i = _grounds.get(e.get_instance_id(), Vector2i(_arena.arena_xl, _arena.arena_xr - GameObj.gm_dims(e).x))
	var x := clampi(e.xl, at.x, at.y)
	if x == e.xl:
		return
	var dir := signi(x - e.xl)
	e.xl = x
	e.position.x = x
	if e.hspd != 0 and FixedMath.byte_dir(e.hspd) != dir:
		e.hspd = (256 - e.hspd) & 255
	for k in ["facing", "walk_dir"]:
		if k in e:
			e.set(k, dir)


## A big Bot has burst: the five are helpers too, with a health for this fight.
func _adopt_bots(main: Node) -> void:
	for e in helpers.duplicate():
		if not is_instance_valid(e) or not (e is EnemyBossBot) or not (e as EnemyBossBot)._split:
			continue
		helpers.erase(e)
		var hp: int = _bots.get(e.get_instance_id(), 0)
		for n in main.get_tree().get_nodes_in_group("enemies"):
			if n is EnemyBot and n.spawn_idx < 0 and n.cur_hp > 0 and not n.has_meta("brought") and not n in helpers:
				if hp > 0:
					own_health(n, hp)
				helpers.append(n)

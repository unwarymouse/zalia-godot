extends "res://tests/sweep/pass2/base.gd"
## Enemy variants: the built-in table in real rooms, each ability in the situation that calls for it, an
## adventure's own ones and damaged tables (OWN_ERRORS: those warn, script errors still count).

const FIELD := "_PalcA_8"                      # one floor from x 200 to 890, nothing above it
const FLOOR := 216
## The order (F:/temp/z2_hard/ideas.md section 1): kind, version, health, experience, strength, colour
const WANT := {
	"fire_stalfos": ["StalA", 1, 12, 50, 2, "ORG"],
	"split_bot": ["Bot_A", 1, 6, 6, 1, "ORG"],          # in the west: a Bot there has 3 health and gives 2
	"jump_moblin": ["MoblA", 1, 8, 20, 2, "PUR"],
	"bullet_giru": ["GiruA", 1, 16, 40, 5, "BLU"],
	"ember_wosu": ["WosuA", 2, 2, 5, 1, "RED"],
	"ledge_lowder": ["LowdA", 2, 4, 6, 1, "RED"],
	"flanking_mau": ["Mau_A", 2, 2, 10, 2, "BLU"],
	"mending_mago": ["MagoA", 1, 24, 200, 4, "BLU"],
	"hollow_stalfos": ["StalA", 2, 8, 70, 2, "PUR"],
	"lunging_knuckle": ["IrKnA", 2, 24, 150, 4, "PUR"],
	"twin_wizard": ["WizaA", 1, 1, 150, 4, "PUR"],
	"twin_octorok": ["Octorok01", 3, 8, 20, 2, "PUR"],
}

var main: Node
var place: String


func run() -> void:
	place = ProjectSettings.globalize_path(SaveGame.dir) + "place"
	ModInfo.place = place
	main = boot_main()
	Player.debug_invincible = true
	HardMode.forced = 1
	table()
	in_rooms()
	out_of_sources()
	fire_stalfos()
	split_bot()
	jump_moblin()
	bullet_giru()
	ember_wosu()
	mending_mago()
	hollow_stalfos()
	lunging_knuckle()
	twin_wizard()
	twin_octorok()
	HardMode.forced = -1
	normal()
	own_shoot()
	own_burst()
	both_names()
	own_bring()
	brought()
	low_ceiling()
	whole_warnings()
	last_volley()
	not_known()
	moments()
	silent()
	every_kind()
	boss_falls()
	damaged()
	ModFiles.set_roots([])
	Player.debug_invincible = false
	eq("T9", "no script error", errs.script_errors, [])


# ------------------------------------------------------------------ tools
func link_at(x: int) -> void:
	var p: Player = main.player
	p.xl = x
	p.yt = FLOOR - p.hh()
	p.hspd = 0
	p.vspd = 0


## The view on Link at once
func look() -> void:
	GmView.needs_snap = true
	step(main)


func fresh() -> void:
	Player.xp = 0
	Player.xp_pending = 0
	Player.xp_next = 9999
	Player.hp = Player.HP_MAX
	Player.items = 0
	main._area_dead.clear()


## The field without anything in it, Link at `x` and the view on him
func field(x: int) -> void:
	var had: Array = rows_of(main, FIELD)
	var rows := had.duplicate()
	had.clear()
	fresh()
	seed(1)                                        # each case by itself, whatever ran before it
	GmEngineRng.set_seed(1)
	GmRandom.reset()
	enter(main, FIELD)
	settle(main)
	had.append_array(rows)
	link_at(x)
	look()


## A variant, or "kind:version", made by main, its feet on the floor
func put(what: String, x: int, up := 0) -> GameObj:
	var row := EnemyVariant.row(what, x, 100)
	var e := HardMode.bring(main, what.get_slice(":", 0), int(what.get_slice(":", 1)), x, 100) if row.is_empty() \
		else HardMode.bring(main, row.obj, row.ver, x, 100, row)
	e.place_px(x, FLOOR - up - GameObj.gm_dims(e).y)
	return e


func shots() -> Array:
	return main.find_children("*", "Node2D", true, false).filter(func(n: Node) -> bool:
		return n is Projectile and not n.is_queued_for_deletion())


## Every fourth Mau or Wosu that comes out of a source is the stronger one; in Normal none is.
func out_of_sources() -> void:
	for w: Array in [["_PalcC_9", "Mau_A", "flanking_mau", 2], ["_PalcC_2", "WosuA", "ember_wosu", 2]]:
		for hard in [1, 0]:
			HardMode.forced = hard
			fresh()
			enter(main, w[0])
			settle(main)
			var came := {}
			for i in 3000:
				main.player.yt = 100                   # over the pits
				main.player.vspd = 0
				main.player.xl = (GmView.cam_xl_min() + GmView.cam_xr_max()) >> 1      # at the edges of the room none comes
				if i == 0:
					look()
				step(main)
				for e: GameObj in foes():
					if e.is_in_group("from_spawner") and not came.has(e.get_instance_id()) and e.combat_objver.begins_with(w[1]):
						came[e.get_instance_id()] = [e.added.id if e.added != null else "", int(e.get("ver"))]
						e.queue_free()
				if came.size() >= 8:
					break
			var got := came.values().map(func(c: Array) -> String: return c[0])
			var want := ["", "", "", w[2], "", "", "", w[2]] if hard == 1 else ["", "", "", "", "", "", "", ""]
			eq("S", "%s out of the source of %s, %s" % [w[1], w[0], "Hard" if hard == 1 else "Normal"], got, want)
			if hard == 1 and got == want:
				eq("S", w[1] + ": its version", came.values()[3][1], w[3])
	HardMode.forced = 1


func foes(but: Node = null) -> Array:
	return in_group("enemies").filter(func(n: Node) -> bool: return n is GameObj and not n is Projectile and n != but)


func here(e: Variant) -> bool:
	return is_instance_valid(e) and not e.is_queued_for_deletion()


## Until `done` holds: [frames, warning frames in a row before that, all of them seen as a flash]
func until(e: GameObj, done: Callable, most: int, held := 0) -> Array:
	var warned := 0
	var seen := true
	for i in most:
		step(main, 1, held)
		if done.call():
			return [i + 1, warned, seen]
		if here(e) and e.warn > 0:
			seen = (seen or warned == 0) and (warned == 0 or e.has_meta("pal_flash"))
			warned += 1
		else:
			warned = 0
	return [-1, warned, seen]


## What the ability `n` of `e` has out
func out_of(e: GameObj, n: int) -> Array:
	return e.added._acts[n].out.filter(here)


## Until the ability `n` has something out: [that, frames, warning, seen]
func made_by(e: GameObj, n: int, most: int, held := 0) -> Array:
	var act: EnemyVariant.Act = e.added._acts[n]
	var r := until(e, func() -> bool: return act.out.any(here), most, held)
	var o := act.out.filter(here)
	return [o[0] if not o.is_empty() else null] + r


func kill(e: GameObj, before := 0) -> void:
	GameObj.kill_count1 = before                   # every sixth leaves a jar in place of experience
	GameObj.kill_count2 = before
	e.stun_timer = 0
	e.cur_hp = 0
	e.die_start()


func pays() -> int:
	return Player.xp + Player.xp_pending


## An adventure whose table of variants is `text`
var _mods := 0
func use(text: String) -> void:
	_mods += 1
	var d := place + "/mods/v%d" % _mods
	DirAccess.make_dir_recursive_absolute(d + "/data")
	write_text(d + "/data/variants.json", text)
	ModFiles.set_roots([d])


func use_one(entry: Dictionary) -> void:
	use(JSON.stringify({"mine": entry}))


# ------------------------------------------------------------------ the twelve
func table() -> void:
	eq("T1", "the twelve of the order", EnemyVariant.ids(), WANT.keys())
	eq("T2", "nothing in the table is left out", EnemyVariant._said, {})
	eq("T3", "all are for Hard", EnemyVariant.ids().filter(func(i: String) -> bool: return not EnemyVariant.entry(i).hard), [])
	eq("T4", "upgrades", [EnemyVariant.upgrades("StalA", 1), EnemyVariant.upgrades("StalA", 2), EnemyVariant.upgrades("StalA", 2, "_PalcA_8"),
		EnemyVariant.upgrades("StalA", 2, "_PalcD_3"), EnemyVariant.upgrades("StalA", 9), EnemyVariant.upgrades("LowdA", 1), EnemyVariant.upgrades("LowdA", 2)],
		[["fire_stalfos"], ["fire_stalfos", "hollow_stalfos"], ["fire_stalfos"], ["fire_stalfos", "hollow_stalfos"], [], ["ledge_lowder"], []])
	eq("T5", "a row", EnemyVariant.row("ember_wosu", 40, 56), {"obj": "WosuA", "ver": 2, "x": 40, "y": 56, "pal": "RED", "variant": "ember_wosu"})
	eq("T6", "not under a low ceiling", EnemyVariant.ids().filter(func(i: String) -> bool: return EnemyVariant.entry(i).not_low), ["fire_stalfos", "hollow_stalfos", "twin_wizard"])
	eq("T7", "unknown", [EnemyVariant.known("nobody"), EnemyVariant.row("nobody", 1, 1), EnemyVariant.entry("nobody")], [false, {}, {}])


## [room, number of the row] where one of the versions stands that this variant takes the place of
func stands(id: String) -> Array:
	var v := EnemyVariant.entry(id)
	var kind: String = v.kind if v.kind != "Mau_A" else "GiruA"          # Maus come only out of spawners
	var found := []
	for room: String in main.spawn_db.rooms:
		var rows := rows_of(main, room)
		for i in rows.size():
			if rows[i].get("obj") == kind and (int(rows[i].get("ver", 1)) in v["for"]) and EnemyVariant.upgrades(v.kind, v["for"][0], room).has(id):
				if room.begins_with("_WestA"):
					return [room, i]
				found.append([room, i])
	return found[0] if not found.is_empty() else []


func in_rooms() -> void:
	for id: String in WANT:
		var w: Array = WANT[id]
		for trigger in ["PRIO", "PRXM"]:
			var at := stands(id)
			var rows := rows_of(main, at[0])
			var had: Dictionary = rows[at[1]]
			var new := had.duplicate()
			new.merge(EnemyVariant.row(id, int(had.x), int(had.y)), true)
			new.trigger = trigger
			rows[at[1]] = new
			fresh()
			enter(main, at[0])
			settle(main)
			var is_it := func() -> Array: return foes().filter(func(e: GameObj) -> bool: return e.added != null and e.added.id == id and e.spawn_idx < 900)   # not one of HardExtras
			var side := -1 if int(had.x) > 520 else 1
			for i in 300:                          # PRXM: when the view comes there
				if not is_it.call().is_empty():
					break
				main.player.xl = int(had.x) + side * (500 - i * 3)
				main.player.yt = int(had.y) - 16
				if i == 0:
					look()
				step(main)
			rows[at[1]] = had
			var found: Array = is_it.call()
			if not eq("R", "%s stands in %s (%s)" % [id, at[0], trigger], found.size(), 1):
				continue
			var e: GameObj = found[0]
			eq("R", "%s: kind, version, health, experience, strength, colour" % id,
				[e.own_of.get_slice(":", 0), int(e.own_of.get_slice(":", 1)), e.max_hp, e.xp_award, e.attack_level, e._mob_idx], w)
			fresh()
			kill(e)
			until(e, func() -> bool: return pays() > 0, 200)
			eq("R", "%s pays half" % id, pays(), (w[3] + 1) >> 1)


func fire_stalfos() -> void:
	field(600)
	var e := put("fire_stalfos", 480)
	var r := made_by(e, 0, 400)
	if eq("A1", "fire Stalfos: a fireball at Link who only stands there", r[0] != null, true):
		eq("A1", "after 24 frames of warning, seen", [r[2], r[3]], [24, true])
		eq("A1", "its kind, strength, way", [r[0].kind, r[0].attack_level, r[0].hspd < 128], ["fireball1", 2, true])
		eq("A1", "low", absi(r[0].yt - (FLOOR - 16)) <= 2, true)
	field(600)
	e = put("fire_stalfos", 580)
	step(main, 300)
	eq("A1", "near him it only has its sword", e.added._acts[0].out.size(), 0)


func split_bot() -> void:
	field(600)
	var e := put("split_bot", 480)
	step(main, 20)
	kill(e)
	var two := foes(e)
	eq("A2", "split Bot leaves two", two.map(func(b: GameObj) -> Array: return [b.own_of, b.max_hp, b.added]), [["Bot_A:1", 4, null], ["Bot_A:1", 4, null]])
	var low := 999
	for i in 60:
		step(main)
		for b: GameObj in two:
			low = mini(low, b.xl)
	eq("A2", "they part", absi(two[0].xl - two[1].xl) >= 16, true)
	for b: GameObj in two:
		kill(b)
	step(main, 200)
	eq("A2", "and leave none", foes(), [])


func jump_moblin() -> void:
	field(600)
	var e := put("jump_moblin", 530)
	step(main, 100)
	eq("A3", "jump Moblin: Link stands, nothing", e.added._acts[0].out.size(), 0)
	field(600)
	e = put("jump_moblin", 530)
	step(main, 10)
	var r := made_by(e, 0, 40, GameInput.A)
	if eq("A3", "he jumps, a spear", r[0] != null, true):
		eq("A3", "at once: 8 frames of warning, seen", [r[2], r[3]], [8, true])
		eq("A3", "within 15 frames", r[1] <= 15, true)
		eq("A3", "its kind, strength, way", [r[0].kind, r[0].attack_level, r[0].hspd < 128], ["spear", 2, true])


func bullet_giru() -> void:
	field(600)
	var e := put("bullet_giru", 500, 20)
	var r := made_by(e, 0, 600)
	if eq("A4", "bullet Giru: a bullet", r[0] != null, true):
		eq("A4", "with 16 frames of warning, seen", [r[2], r[3]], [16, true])
		eq("A4", "its eye is open", (e as EnemyFloat).timer > 0, true)
		eq("A4", "its kind, strength", [r[0].kind, r[0].attack_level], ["bullet1", 1])


func ember_wosu() -> void:
	field(600)
	var e := put("ember_wosu", 500)
	step(main, 10)
	kill(e)
	step(main, 40)
	var f := shots()
	eq("A5", "ember Wosu leaves one flame", f.map(func(p: Projectile) -> Array: return [p.kind, p.attack_level, p.yt]), [["flame1", 2, FLOOR - 16]])
	var x: int = f[0].xl
	step(main, 180)
	eq("A5", "it stands there", here(f[0]) and f[0].xl == x, true)
	step(main, 80)
	eq("A5", "and goes out", here(f[0]), false)
	field(600)
	e = put("ember_wosu", 640)
	e.cur_hp = 1
	for i in 200:                                  # by the sword, in its own step
		if e.dstate != GameObj.DState.NORMAL:
			break
		main.player.xl = e.xl - 22
		main.player.x_scale = 1
		step(main, 1, GameInput.B if i % 40 < 4 else 0)
	eq("A5", "struck down: one as well", shots().filter(func(p: Projectile) -> bool: return p.kind == "flame1").size(), 1)


func mending_mago() -> void:
	field(600)
	var e := put("mending_mago", 500)
	var o := put("lunging_knuckle", 420)
	var hurt := put("ledge_lowder", 440)
	o.cur_hp = 5
	hurt.cur_hp = 1
	var r := until(e, func() -> bool: return o.cur_hp > 5, 1500)
	eq("A6", "mending Mago: 8 for one, no more than it had for another", [o.cur_hp, hurt.cur_hp], [13, 4])
	eq("A6", "with 16 frames of warning, seen", r.slice(1), [16, true])
	eq("A6", "who is healed flashes", o.warn > 0, true)


## A Stalfos has a shield in front of him (ShieldHB): standing Link does not get past it, with the sword upgrade
## neither, and from above he only bounces off it. Ducking he hits the legs of a normal one.
func hollow_stalfos() -> void:
	var had := Player.skills
	Player.skills = 3
	for what in ["hollow_stalfos", "StalA:2"]:
		var got := []
		for c in [["stand", GameInput.B, 0], ["duck", GameInput.D | GameInput.B, 0], ["duck, upgraded", GameInput.D | GameInput.B, 32768], ["down", GameInput.D, 0]]:
			field(600)
			Player.items = c[2]
			var e := put(what, 640)
			step(main, 30)
			var hp := e.cur_hp
			var clank := false
			var from := e.yt - 70
			for i in 90:
				if e.cur_hp < hp or clank:
					break
				e.behavior = 0
				e.vspd = 0
				if e.hspd_pushback == 0:
					e.place_px(640, FLOOR - 32)
				if c[0] == "down":
					main.player.xl = e.xl
					if i == 0:
						main.player.yt = from
				else:
					link_at(e.xl - 24)
					main.player.x_scale = 1
				var shoved := e.hspd_pushback
				step(main, 1, c[1] & ~(GameInput.B if i % 30 < 10 or i % 30 > 12 else 0))
				clank = e.cur_hp == hp and (shoved == 0 and e.hspd_pushback != 0 or c[0] == "down" and main.player.vspd & 128 != 0)
			got.append([c[0], e.cur_hp < hp, clank])
		var hollow: bool = what == "hollow_stalfos"
		eq("A7", "%s: wounded, clanked" % what, got, [["stand", false, true], ["duck", not hollow, hollow], ["duck, upgraded", true, false], ["down", hollow, not hollow]])
	Player.skills = had


func lunging_knuckle() -> void:
	field(600)
	var e := put("lunging_knuckle", 540)
	var r := until(e, func() -> bool: return not e.added._dash.is_empty(), 300)
	eq("A8", "lunging Knuckle: 16 frames of warning, seen", [r[0] > 0] + r.slice(1), [true, 16, true])
	var x := e.xl
	var most := 0
	var struck := false
	for i in 24:
		var was := e.xl
		step(main)
		most = maxi(most, absi(e.xl - was))
		struck = struck or e.behavior in [2, 4]
	eq("A8", "comes at him with 2 px a frame, and its sword", [most, e.xl - x >= 16, struck], [2, true, true])
	eq("A8", "and stays in front of him", e.xl <= main.player.xl - 15, true)


func twin_wizard() -> void:
	field(600)
	var e := put("twin_wizard", 500)
	var r := made_by(e, 0, 1500)
	if eq("A9", "twin Wizard: a second wave", r[0] != null, true):
		eq("A9", "with 16 frames of warning, seen", [r[2], r[3]], [16, true])
		var waves := shots().filter(func(p: Projectile) -> bool: return p.kind == "soundwave")
		waves.sort_custom(func(a: Projectile, b: Projectile) -> bool: return a.yt < b.yt)
		eq("A9", "the first low, this one 16 px higher", [waves.size(), waves[0] == r[0], waves[-1].yt - waves[0].yt], [2, true, 16])


func twin_octorok() -> void:
	field(600)
	var e := put("twin_octorok", 480)
	var r := made_by(e, 0, 900)
	if eq("A10", "twin Octorok: a rock when it has landed", r[0] != null, true):
		eq("A10", "with 16 frames of warning, seen", [r[2], r[3]], [16, true])
		eq("A10", "its kind, strength", [r[0].kind, r[0].attack_level], ["rock2", 2])
	eq("A10", "the spells and the beam work on it as on the others", [e.react_thunder, e.react_proj & 0x303], [2, 3])


## Without a variant nothing is different
func normal() -> void:
	field(600)
	var e := put("StalA:1", 480)
	var o: Dictionary = CombatData.obj("StalA", 1)
	eq("N1", "a normal Stalfos", [e.added, e.max_hp, e.xp_award, e.attack_level, e.react_sword], [null, 8, 30, int(o.atk_lvl), 247])
	var warned := 0
	for i in 400:
		step(main)
		warned += e.warn
	eq("N1", "never warns, never shoots", [warned, shots().size()], [0, 0])
	kill(e)
	until(e, func() -> bool: return pays() > 0, 200)
	eq("N1", "pays all, leaves nobody", [pays(), foes(e).size()], [30, 0])


# ------------------------------------------------------------------ an adventure's own, in Normal
func own_shoot() -> void:
	use_one({"name": "Three", "kind": "Bot_A", "ver": 1, "hp": 40, "abilities": [
		{"do": "shoot", "when": "every", "frames": 64, "flash": 8, "shot": "rock1", "count": 3, "gap": 10, "height": "head", "dir": "both", "strength": 3, "most": 8}]})
	eq("O1", "the game's own are there with it", EnemyVariant.ids().size(), 13)
	field(600)
	var e := put("mine", 480)
	var act: EnemyVariant.Act = e.added._acts[0]
	var r := made_by(e, 0, 200)
	eq("O1", "one each way, 8 frames of warning", [act.out.size(), r[2]], [2, 8])
	eq("O1", "high, strength 3", act.out.map(func(p: Projectile) -> Array: return [p.yt - (FLOOR - 32), p.attack_level, p.hspd < 128]), [[0, 3, false], [0, 3, true]])
	step(main, 10)
	var second := act.out.size()
	step(main, 10)
	eq("O1", "three times, 10 frames apart", [second, act.out.size(), act.left], [4, 6, 0])

	use_one({"kind": "Bot_A", "hp": 40, "abilities": [
		{"do": "armour"}, {"do": "shoot", "when": "blocked", "times": 2, "flash": 0, "shot": "bullet1", "dir": "link"}]})
	field(600)
	e = put("mine", 624)
	var blows := []
	var was := 255
	for i in 200:
		link_at(e.xl - 24)
		main.player.x_scale = 1
		step(main, 1, GameInput.D | (GameInput.B if i % 40 in [10, 11, 12] else 0))
		if e.added._since_blow == 1 and was > 8:
			blows.append(e.added._acts[0].out.size())
		was = e.added._since_blow
		if blows.size() == 2:
			break
	step(main, 2)
	eq("O2", "a shot at the second blow that clanks", [blows.size(), e.cur_hp, e.added._acts[0].out.size()], [2, 40, 1])

	use_one({"kind": "GiruA", "abilities": [{"do": "shoot", "when": "every", "frames": 40, "shot": "rock1", "dir": "down"}]})
	field(600)
	e = put("mine", 560, 100)
	r = made_by(e, 0, 200)
	eq("O3", "down", [r[0] != null, r[0].hspd, r[0].vspd < 128] if r[0] != null else [], [true, 0, true])

	use_one({"kind": "GeruA", "hp": 40, "abilities": [{"do": "shoot", "when": "wounded", "shot": "axe", "dir": "link"}]})
	field(600)
	e = put("mine", 480)
	step(main, 60)
	eq("O4", "not wounded, nothing", e.added._acts[0].out.size(), 0)
	e.cur_hp -= 4
	e.stun_timer = 20
	r = made_by(e, 0, 80)
	eq("O4", "wounded: when the stun is over", [r[0] != null, r[1] >= 36, r[2]], [true, true, 16])


## Its body in a wall?
func in_wall(e: GameObj) -> bool:
	var d := GameObj.gm_dims(e)
	for y in range(e.yt, e.yt + d.y, 4):
		for x in range(e.xl, e.xl + d.x, 4):
			if e.inst_collide_solid_type(x, y) & 1:
				return true
	return false


func own_burst() -> void:
	# away from Link, into the step at x 896
	use_one({"kind": "GeruA", "hp": 40, "abilities": [{"do": "burst", "when": "every", "when_frames": 48, "hspd": 48, "dir": "away"}]})
	field(800)
	var e := put("mine", 850)
	var most := 0
	var walls := 0
	var dashes := 0
	for i in 400:
		step(main)
		most = maxi(most, e.xl + GameObj.gm_dims(e).x)
		walls += int(in_wall(e))
		dashes += int(not e.added._dash.is_empty())
	eq("O5", "a dash ends at the wall", [dashes > 0, walls, most <= 896], [true, 0, true])
	# on the step, towards Link below: not over the edge
	use_one({"kind": "LowdA", "hp": 40, "speed": 1, "abilities": [{"do": "burst", "when": "every", "when_frames": 48, "hspd": 48, "dir": "link"}]})
	field(780)
	e = put("mine", 925, 16)
	var least := 9999
	dashes = 0
	for i in 160:
		step(main)
		if not e.added._dash.is_empty():
			dashes += 1
			least = mini(least, e.xl)
		elif dashes > 0:
			break
	eq("O5", "and at the edge", [dashes > 0, least], [true, 896])
	# over Link
	use_one({"kind": "GeruA", "hp": 40, "abilities": [{"do": "burst", "when": "link_between", "from": 30, "to": 60, "hspd": 40, "vspd": 56, "frames": 40, "dir": "over"}]})
	field(600)
	e = put("mine", 550)
	var r := until(e, func() -> bool: return not e.added._dash.is_empty(), 200)
	var top := e.yt
	for i in 100:
		step(main)
		top = mini(top, e.yt)
		if e.added._dash.is_empty():
			break
	eq("O6", "a jump over Link", [r[0] > 0, top < FLOOR - 32 - 24, e.xl > main.player.xl, in_wall(e), e.cs & 4], [true, true, true, false, 4])
	# a jump towards lava
	use_one({"kind": "GeruA", "hp": 40, "abilities": [{"do": "burst", "when": "link_between", "from": 30, "to": 90, "flash": 0, "hspd": 40, "vspd": 56, "frames": 40, "dir": "over"}]})
	field(600)
	var p: Player = main.player
	var liquid: PackedInt32Array = p.liquid
	liquid.resize(p.solid_w * p.solid_h)
	for c in range(68, 72):
		liquid[25 * p.solid_w + c] = 1
	p.liquid = liquid
	e = put("mine", 520)
	most = 0
	for i in 60:
		step(main)
		if not e.added._dash.is_empty():
			most = maxi(most, e.xl + GameObj.gm_dims(e).x)
	eq("O6", "but not into lava", [most > 0, most <= 544], [true, true])


## A moment and a block with a setting of the same name: "when_" is the moment's
func both_names() -> void:
	use(JSON.stringify({"dash": {"kind": "GeruA", "hp": 40, "abilities": [{"do": "burst", "when": "every", "when_frames": 100, "frames": 8, "flash": 0, "hspd": 16}]},
		"heal": {"kind": "GeruA", "hp": 40, "abilities": [{"do": "mend", "when": "link_jumps", "when_within": 200, "within": 24, "hp": 3, "flash": 0}]}}))
	var d: Dictionary = EnemyVariant.entry("dash").abilities[0]
	var h: Dictionary = EnemyVariant.entry("heal").abilities[0]
	eq("O15", "read apart", [d.when_frames, d.frames, h.when_within, h.within], [100, 8, 200, 24])
	eq("O15", "the names", [EnemyVariant.when_key("burst", "frames"), EnemyVariant.when_key("shoot", "frames"), EnemyVariant.when_key("mend", "within"), EnemyVariant.when_key("bring", "within")],
		["when_frames", "frames", "when_within", "within"])
	field(600)
	var e := put("dash", 420)
	var starts := []
	var long := 0
	var was := false
	for i in 230:
		step(main)
		var now: bool = not e.added._dash.is_empty()
		if now and not was:
			starts.append(i)
		long += int(now and starts.size() == 1)
		was = now
	eq("O15", "a dash each 100 frames, for 8", [starts.size() >= 2 and starts[1] - starts[0] == 100, long], [true, 8])
	field(600)
	e = put("heal", 450)
	var by := put("LowdA:1", 460)
	var far := put("LowdA:1", 760)
	for o: GameObj in [by, far]:
		o.max_hp = 9
		o.cur_hp = 1
	step(main, 5)
	by.place_px(e.xl + 8, by.yt)
	var r := until(e, func() -> bool: return by.cur_hp > 1, 10, GameInput.A)
	eq("O15", "Link jumps 150 px away: healed within 24 px only", [r[0] > 0, by.cur_hp, far.cur_hp], [true, 4, 1])


func own_bring() -> void:
	use_one({"kind": "GeruA", "hp": 40, "abilities": [{"do": "bring", "when": "every", "frames": 40, "what": "Bot_A", "count": 2, "hp": 1}]})
	field(600)
	var e := put("mine", 480)
	var most := 0
	for i in 400:
		step(main)
		most = maxi(most, foes(e).size())
	eq("O7", "two at most, health 1", [most, foes(e).map(func(b: GameObj) -> int: return b.max_hp)], [2, [1, 1]])
	kill(foes(e)[0])
	step(main, 200)
	eq("O7", "one more for the one that is dead", foes(e).size(), 2)
	field(600)
	e = put("mine", 480)
	while HardMode.bring(main, "Bot_A", 1, 700, 100) != null:
		pass
	var full := foes(e).size()
	step(main, 100)
	eq("O8", "no free place: nobody", [full, foes(e).size()], [31, 31])
	use_one({"kind": "GeruA", "abilities": [{"do": "bring", "when": "dies", "flash": 12, "flame": 60, "count": 3, "strength": 1}]})
	field(600)
	e = put("mine", 480)
	step(main, 10)
	kill(e)
	var r := until(e, func() -> bool: return shots().size() > 0, 40)
	eq("O9", "three fires, 12 frames after the death", [r[0], shots().size(), shots().map(func(f: Projectile) -> int: return f.attack_level)], [12, 3, [1, 1, 1]])


## Whatever can be chosen for "Bring" comes, and stays as its own script has it
func brought() -> void:
	EnemyVariant.ids()
	eq("V12", "the ball of a cannon is no kind", EnemyVariant._is_kind("Balshot01", 1), false)
	field(600)
	var missing := []
	for k: String in EnemyVariant._kinds:
		var vers: Array = EnemyVariant._kinds[k]
		var b := HardMode.bring(main, k, int(vers[0]) if not vers.is_empty() else 1, 480, 100)
		if b == null:
			missing.append(k)
		else:
			b.queue_free()
	eq("V12", "every kind that can be chosen is one that comes", missing, [])
	use(JSON.stringify({"ball": {"kind": "GeruA", "abilities": [{"do": "bring", "when": "dies", "what": "Balshot01"}]},
		"big": {"kind": "GeruA", "abilities": [{"do": "bring", "when": "dies", "flash": 0, "what": "BoBoA", "hp": 7}]}}))
	EnemyVariant._said.clear()
	eq("V12", "a file that brings the ball: without that", EnemyVariant.entry("ball").abilities, [])
	eq("V12", "one line for it and one for the health a big Bot cannot have", [EnemyVariant._said.size(), EnemyVariant._said.keys().filter(func(s: String) -> bool:
		return s.contains("Balshot01") or s.contains("BoBoA")).size()], [2, 2])
	field(600)
	var e := put("big", 480)
	step(main, 3)
	kill(e)
	step(main, 60)
	eq("V12", "a big Bot stays, with its own 56", foes(e).map(func(b: GameObj) -> Array: return [b.combat_objver, b.max_hp]), [["BoBoA01", 56]])
	# Lowder_update.gml counts vspd in whole pixels: a hop of 208 would be 48 px a frame
	for v in [1, 2]:
		use_one({"kind": "GeruA", "abilities": [{"do": "bring", "when": "dies", "flash": 0, "what": "LowdA", "ver": v}]})
		field(640)
		e = put("mine", 480)
		step(main, 3)
		kill(e)
		var l: GameObj = foes(e)[0]
		var top := l.yt
		for i in 120:
			step(main)
			top = mini(top, l.yt)
		eq("V04", "a brought Lowder %d walks on the floor" % v, [top, l.yt], [FLOOR - 16, FLOOR - 16])


## GO_vspd_update1.gml: a jump ends where its head (cs_top, the points that feel the ceiling) meets one. In the way into the
## field, x 256 to 319, that is 48 px over the floor. The fastest step is 80 / 16 px, and some look one frame later.
func low_ceiling() -> void:
	EnemyVariant.ids()
	var bad := []
	var kinds := {}
	for k: String in EnemyVariant._kinds:
		if not EnemyVariant.allowed(k, "burst") or k in EnemyVariant.NO_JUMP:
			continue
		for vspd in [64, 80]:
			use_one({"kind": k, "abilities": [{"do": "burst", "when": "every", "when_frames": 32, "flash": 0, "hspd": 0, "vspd": vspd, "frames": 4}]})
			field(340)
			var e := put("mine", 280)
			var size := GameObj.gm_dims(e)
			var top := FLOOR
			var there := false
			for i in 240:
				if e.added._dash.is_empty():                   # a Wosu would be out before it jumps
					e.xl = 280
				step(main)
				if e.xl >= 256 and e.xl + size.x <= 320:       # not where it has walked out under the free sky
					top = mini(top, e.yt + mini(e.cs_top[0].y, e.cs_top[1].y))
					there = there or e.added._dash.get("jump", false)
			kinds[k] = true
			if not there:
				bad.append(k + " did not jump there")
			if top < 168 - 10 or e.yt < 72:                    # 72: the ceiling of the field
				bad.append("%s %d: up to %d" % [k, vspd, top])
	eq("V05", "a jump in a doorway ends at its ceiling, %d kinds" % kinds.size(), bad, [])
	use_one({"kind": "IrKnA", "abilities": [{"do": "burst", "when": "every", "when_frames": 32, "flash": 0, "hspd": 0, "vspd": 80, "frames": 4}]})
	field(600)
	var e := put("mine", 540)
	var top := e.yt
	for i in 200:
		step(main)
		top = mini(top, e.yt)
	eq("V05", "under a free sky it is as high as ever: 1 + the sum of (80 - 2n) / 16", absi(FLOOR - 32 - top - 104) <= 1, true)


## Mago_update.gml: the flame leaves at 208, he is solid down to 192 and fades out down to 160. Wizard_update.gml: the wave at
## 176, solid down to 128, fading down to 64. A warning runs its whole length from there, whatever the page allows.
func whole_warnings() -> void:
	for w: Array in [["MagoA", 208], ["WizaA", 176]]:
		var got := []
		var want := []
		for f in [0, 1, 15, 16, 17, 24, 31, 32]:
			use_one({"kind": w[0], "abilities": [{"do": "shoot", "when": "after_attack", "flash": f, "shot": "bullet1"}]})
			field(600)
			var e := put("mine", 500) as EnemyCaster
			var r := made_by(e, 0, 260)
			got.append([e.counter if r[0] != null else -1, r[2]])
			want.append([w[1] - f, f])
		eq("V06", w[0] + ": every warning after his spell ends in the shot, so many frames later", got, want)
		use_one({"kind": w[0], "abilities": [{"do": "shoot", "when": "every", "frames": 32, "flash": 32, "shot": "bullet1"}]})
		field(600)
		eq("V06", w[0] + ": the longest warning every so often too", made_by(put("mine", 500), 0, 600)[0] != null, true)
	use_one({"kind": "MagoA", "hp": 200, "abilities": [{"do": "shoot", "when": "after_attack", "flash": 32, "shot": "bullet1"}]})
	field(600)
	var e := put("mine", 500) as EnemyCaster
	until(e, func() -> bool: return e.counter == 185, 260)
	e.stun_timer = 20
	step(main, 40)
	eq("V06", "struck while he fades: nothing", [e.added._acts[0].out.size(), e.added._acts[0].warn], [0, 0])


## The body is gone 36 frames after the death when it leaves an item (explosion_DURATION1): all shots leave within 32.
func last_volley() -> void:
	for jar in [0, 5]:                             # the sixth kill leaves one
		for c: Array in [[5, 64, 32, []], [5, 16, 16, []], [2, 64, 0, []], [3, 8, 8, [8, 16, 24]], [5, 4, 16, [16, 20, 24, 28, 32]]]:
			use_one({"kind": "IrKnA", "abilities": [{"do": "shoot", "when": "dies", "shot": "bullet1", "count": c[0], "gap": c[1], "flash": c[2]}]})
			field(640)
			var e := put("mine", 500)
			step(main, 3)
			var act: EnemyVariant.Act = e.added._acts[0]
			kill(e, jar)
			var at := []
			for i in 80:
				for n in act.out.size() - at.size():
					at.append(i)
				step(main)
			var what := "%d shots, gap %d, warning %d, %s" % [c[0], c[1], c[2], "a jar" if jar > 0 else "no jar"]
			eq("V18", "when it dies, all come: " + what, [at.size(), at.max() <= 32], [c[0], true])
			if not c[3].is_empty():
				eq("V18", "what fits is as it was: " + what, at, c[3])
			var a: Dictionary = EnemyVariant.entry("mine").abilities[0]
			eq("V18", "its entry is as it was: " + what, [a.gap, a.flash], [c[1], c[2]])
	use_one({"kind": "IrKnA", "hp": 200, "abilities": [{"do": "shoot", "when": "every", "shot": "bullet1", "frames": 32, "flash": 0, "count": 2, "gap": 64, "most": 1}]})
	field(640)
	var e := put("mine", 500)
	var act: EnemyVariant.Act = e.added._acts[0]
	made_by(e, 0, 100)
	step(main, 63)
	var before := act.out.size()
	step(main)
	eq("V18", "at another moment the gap is what it was", [before, act.out.size()], [1, 2])


## A row with a variant that there is not, or with one of another kind, gives an ordinary enemy and one line in the log.
## A shuffle puts another kind there on purpose.
func not_known() -> void:
	use("{}")
	var had := RandoData.overlay
	for shuffled in [false, true]:
		RandoData.overlay = {"any": 1} if shuffled else {}
		ModFiles._said.clear()
		for i in 2:
			for id in ["nobody", "split_bot", "fire_stalfos"]:
				var e := HardMode.bring(main, "StalA", 1, 500, 100, {"variant": id})
				e.queue_free()
		var lines := read_text(ModFiles.roots[0].path_join(ModFiles.LOG_NAME)).strip_edges().split("\n")
		eq("V07", "one line for each, %s" % ["shuffled" if shuffled else "not shuffled"],
			["nobody", "split_bot", "fire_stalfos"].map(func(id: String) -> int: return Array(lines).filter(func(l: String) -> bool: return l.contains("\"%s\"" % id)).size()),
			[1, 0 if shuffled else 1, 0])
	RandoData.overlay = had


## What NEVER says, against the game: a shot at the end of its own attack and one when it lands, each kind on the floor and
## let fall. Where a kind needs more than that: [its version, how far up]
const PLACES := {"DairA": [2, 0], "MagnA": [2, 80], "Ache01": [1, 128]}
func moments() -> void:
	EnemyVariant.ids()
	var got := {"after_attack": [], "landing": []}
	for k: String in EnemyVariant._kinds:
		var never := []
		for w: String in got:
			if k in EnemyVariant.NEVER[w]:
				never.append(w)
		var at: Array = PLACES.get(k, [1, 0])
		use_one({"kind": k, "ver": at[0], "abilities": got.keys().map(func(w: String) -> Dictionary:
			return {"do": "shoot", "when": w, "flash": 0, "rest": 0, "shot": "bullet1"})})
		var came := {}
		for up: int in [at[1] + 48, at[1]]:
			if came.size() == 2:
				break
			field(560)
			var e := put("mine", 500, up)
			for i in 700 if never.size() < 2 else 300:
				step(main, 1, GameInput.R if (i / 90) & 1 else GameInput.L)
				if not here(e) or came.size() == 2 or came.size() + never.size() == 2 and i > 300:
					break
				for n in 2:
					if not e.added._acts[n].out.is_empty():
						came[got.keys()[n]] = true
		for w: String in got:
			if not came.has(w):
				got[w].append(k)
	got.landing.erase("Moa_B")                     # not here, but it brushes the ledges of its own rooms (_MazIs_54, _PalcC_3)
	for w: String in got:
		var want: Array = EnemyVariant.NEVER[w].duplicate()
		want.sort()
		got[w].sort()
		eq("V17", "who never comes to the moment " + w, got[w], want)


## Off the screen and stunned nothing happens
func silent() -> void:
	use_one({"kind": "GiruA", "hp": 40, "abilities": [{"do": "shoot", "when": "every", "frames": 40, "shot": "rock1"}]})
	field(800)
	var e := put("mine", 400, 40)
	for i in 200:
		step(main)
		if here(e):
			e.place_px(400, e.yt)
	eq("O10", "off the screen nothing", [here(e), e.added._acts[0].out.size() if here(e) else 0], [true, 0])
	field(600)
	e = put("mine", 540, 40)
	for i in 200:
		e.stun_timer = 20
		step(main)
	eq("O10", "stunned nothing", e.added._acts[0].out.size(), 0)


## Each kind with everything that it may have. Without a shot in 200 frames of this field:
const QUIET := {
	"BoBoA": "hides until Link is near (BossBot_update.gml)",
	"LeevA": "its ground is somewhere else",
	"MagoA": "to be seen for 32 frames of 256",
}


func every_kind() -> void:
	EnemyVariant.ids()
	var quiet := []
	var odd := []
	for k: String in EnemyVariant._kinds:
		var ab := [{"do": "shoot", "when": "every", "frames": 40, "shot": "rock1"}, {"do": "bring", "when": "dies", "what": "Bot_A", "flash": 8}]
		if EnemyVariant.allowed(k, "burst"):
			ab.append({"do": "burst", "when": "every", "when_frames": 70, "hspd": 40, "vspd": 0 if k in EnemyVariant.NO_JUMP else 40, "strike": 1, "flash": 8})
		if EnemyVariant.allowed(k, "armour"):
			ab.append({"do": "armour"})
		var vers: Array = EnemyVariant._kinds[k]
		use_one({"kind": k, "ver": int(vers[0]) if not vers.is_empty() else 1, "abilities": ab})
		field(600)
		var row := EnemyVariant.row("mine", 500, 150)
		var e := HardMode.bring(main, row.obj, row.ver, 500, 150, row)
		if e == null:
			quiet.append(k)
			continue
		var up := 0 if EnemyVariant.allowed(k, "burst") else 40      # what floats would go on into the floor
		e.place_px(500, FLOOR - up - GameObj.gm_dims(e).y)
		var shot := false
		var flash := true
		var could := 0
		for i in 200:
			var d := GameObj.gm_dims(e)
			if not GmView.ocs_hv3(GmView.ocs(e.xl + (d.x >> 1), e.yt + (d.y >> 1), d.x, d.y)):
				e.place_px(500, FLOOR - 40 - d.y)          # those that fly off come back
			step(main)
			if not here(e):
				break
			could += int(EnemyVariant._can_act(e, main.player))
			var act: EnemyVariant.Act = e.added._acts[0]
			shot = shot or not act.out.is_empty()
			flash = flash and (act.warn in [0, 16] or e.has_meta("pal_flash"))
			if not e.added._dash.is_empty() and in_wall(e):
				odd.append(k + " in a wall")
		if not flash:
			odd.append(k + " does not flash")
		if not shot:
			quiet.append(k)
			note("%s could act in %d of 200 frames" % [k, could])
		if here(e) and e.dstate == GameObj.DState.NORMAL:
			kill(e)
			step(main, 12)
			if foes(e).size() != 1:
				odd.append("%s brings %d" % [k, foes(e).size()])
	quiet.sort()
	eq("O13", "all %d kinds shoot but these" % EnemyVariant._kinds.size(), quiet, QUIET.keys())
	eq("O13", "each flashes before, dashes into no wall and brings one when it dies", odd, [])


## The end of a boss takes everything in the room with him: nobody comes out of that
func boss_falls() -> void:
	field(600)
	var e := put("split_bot", 480)
	var b := put("StalA:1", 560)
	b.add_to_group("boss")
	kill(b)
	kill(e)
	eq("O14", "a boss falls: nobody", foes().filter(func(n: GameObj) -> bool: return n != e and n != b), [])


## The editor asks for the same sentences, as often as it likes; the log and what the game has said stay as they are
func asked() -> void:
	var said := EnemyVariant._said.duplicate()
	var logged := ModFiles._said.size()
	var odd := {"kind": "Nothing", "hp": 0, "abilities": [{"do": "sing"}, {"do": "shoot", "when": "never"}, 5, {"do": "sing"}]}
	var good := {"kind": "StalA", "abilities": [{"do": "shoot", "when": "every"}]}
	var bare := {"kind": "StalA", "hp": 961, "abilities": {"do": "shoot"}}
	for i in 2:
		eq("V11", "each fault of an entry once, those of its abilities too", EnemyVariant.faults("odd", odd),
			["there is no enemy Nothing in version 1", "there is no ability sing", "there is no moment never", "there is no ability 5"])
		eq("V11", "none, no list, no table", [good, bare, 7].map(func(d: Variant) -> Array: return EnemyVariant.faults("x", d)),
			[[], ["hp has to be a number from 1 to 960", "abilities has to be a list [ ]"], ["it has to be a table { }"]])
	eq("V11", "asking says nothing in the log", [EnemyVariant._said == said, ModFiles._said.size() - logged], [true, 0])
	EnemyVariant._said.clear()
	EnemyVariant._checked("odd", odd)
	eq("V11", "the game itself still says it", EnemyVariant._said.keys(), ["variants.json: \"odd\": there is no enemy Nothing in version 1; this is left out"])
	EnemyVariant._said = said


func damaged() -> void:
	use(JSON.stringify({"a": 7, "b": {"kind": "Nobody"}, "c": {"kind": ["StalA"]}, "d": {"kind": "StalA", "ver": 44},
		"mine": {"kind": "StalA", "ver": 1, "hp": -4, "xp": "many", "attack": 99, "pal": "GREEN", "speed": 9, "for": 3, "areas": [4], "hard": "yes",
			"abilities": [5, {"do": "fly"}, {"do": ["shoot"]}, {"do": "shoot"}, {"do": "shoot", "when": "never"}, {"do": "shoot", "when": ["dies"]},
				{"do": "bring", "when": "dies", "what": "Nobody"}, {"do": "shoot", "when": "every", "frames": 1, "shot": "arrow", "count": 77, "rest": -1, "flash": {}},
				{"do": "shoot", "when": "every", "shot": "rock2", "dir": "down"}]},
		"wiz": {"kind": "WizaA", "hp": 9, "abilities": [{"do": "armour"}, {"do": "burst", "when": "every"}]},
		"list": {"kind": "Bot_A", "abilities": {"do": "shoot"}}}))
	EnemyVariant._said.clear()
	eq("O11", "what cannot be used is not there", ["a", "b", "c", "d", "mine", "wiz", "list"].map(EnemyVariant.known), [false, false, false, false, true, true, true])
	var v := EnemyVariant.entry("mine")
	eq("O11", "the rest is as usual", [v.has("hp"), v.has("xp"), v.has("attack"), v.has("pal"), v.has("speed"), v["for"], v.areas, v.hard], [false, false, false, false, false, [1], [], false])
	eq("O11", "two of its abilities are left", v.abilities.map(func(a: Dictionary) -> Array: return [a.do, a.when, a.frames, a.shot, a.count, a.rest, a.flash, a.dir]),
		[["shoot", "every", 128, "rock1", 1, 64, 16, "face"], ["shoot", "every", 128, "rock2", 1, 64, 16, "face"]])
	eq("O11", "nothing for the Wizard", EnemyVariant.entry("wiz").abilities, [])
	var n := EnemyVariant._said.size()
	asked()
	EnemyVariant.forget()
	EnemyVariant.ids()
	eq("O11", "each fault is said once", [n > 20, EnemyVariant._said.size()], [true, n])
	field(600)
	var e := put("mine", 480)
	step(main, 300)
	eq("O11", "and it lives", [here(e), e.max_hp], [true, 8])
	e = HardMode.bring(main, "StalA", 1, 500, 100, {"variant": "nobody"})
	var f := HardMode.bring(main, "StalA", 1, 500, 100, {"variant": "split_bot"})
	eq("O11", "an unknown one and one of another kind: as without", [e.added, e.max_hp, f.added, f.max_hp], [null, 8, null, 8])
	use("{ \"mine\": {")
	eq("O12", "a broken file: the game's own", EnemyVariant.ids(), WANT.keys())
	use("[]")
	eq("O12", "a list: the game's own", EnemyVariant.ids(), WANT.keys())
	use(JSON.stringify({"split_bot": {"hp_times": 3}}))
	eq("O12", "one number changed, the rest stays", [EnemyVariant.entry("split_bot").hp_times, EnemyVariant.entry("split_bot").abilities.size(), EnemyVariant.ids().size()], [3, 1, 12])

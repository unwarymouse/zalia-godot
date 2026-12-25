class_name ShadowPhases
extends HardBoss
## Hard: the phases of Shadow Link's fight in the Great Palace, as the user ordered them (PORT_HANDOFF.md §4r).
## A red Fokkeru at the start; at half health a blue Fokka; at one blow left he is whole again; at 80 per cent
## Helmethead, at 40 Barba, at one blow left Thunderbird stands in for him; then he comes back whole, for the
## last time, and neither calls nor heals any more. One object per visit: when Link dies all begins again.

const ROOM := "_PalcG_36"
const BLOW := 10                 # his 8 points (ShadowBoss_init2.gml:13-14) count ten each, and a blow takes ten
const CAST := 32                 # frames a spell flashes (cast_spell.gml:12-14)
const FOKKERU := {"obj": "FokuA", "ver": 1}
const FOKKA := {"obj": "FokkA", "ver": 2}
const THUNDER := 128
const JUMP := 2
const BLACK := ["#010101", "#010101", "#010101", "#010101"]      # C_BLK1, his own in this fight
const JAR_EVERY := 1200          # frames between two magic jars while Link cannot pay for the spell he needs
const BACK_AT := 136             # px from the middle: as far as Helmethead stands from it (PalcB_016)
const BIRD_UP := 112             # Thunderbird's row in PalcG_021: y 96 over a floor at 208
## Barba's five pits (Barba_init2.gml:46-61 finds them in PalcF_033): px from the arena's middle, width.
const PITS := [Vector2i(-224, 32), Vector2i(-128, 48), Vector2i(-32, 32), Vector2i(48, 48), Vector2i(192, 32)]
const OFF_LINK := 56             # px between Link and the middle of the place where Barba comes up

## At so many per cent of his health (0: one blow is left), each once and in this order.
const STEPS := [
	[50, "Fokka"], [0, "whole"], [80, "Helmethead01"], [40, "Barba01"], [0, "Thunderbird01"],
]

enum St { BEFORE, FIGHT, LAND, CASTS, AWAY, OVER }

var st := St.BEFORE
var steps_done := 0
var shadow: BossShadowLonk = null
var guest: Node2D = null         # the boss who stands in for him
var _keeper: NPC = null          # the Triforce Keeper, out of the way of a dying boss
var _timer := 0
var _jar: ItemPickup = null


func tick(player: Player, main: Node) -> void:
	step_helpers(main, player)
	if player == null or st == St.OVER:
		return
	if player.is_dead:
		st = St.OVER
		forget_bird(main)
		return
	if not is_instance_valid(shadow):
		_find(main)
		return
	match st:
		St.BEFORE:
			if not shadow.cutscene_wait and shadow.director.st == BossDirector.St.DUEL:
				_begin(player, main)
		St.FIGHT:
			_duel(player, main)
		St.LAND:
			if shadow.stun_t == 0 and shadow.ogr == 0:
				_cast(main)
				shadow.attack_phase = 0
				shadow.hspd = 0
				shadow.behavior = Player.Behavior.IDLE
				st = St.CASTS
				_timer = CAST
		St.CASTS:
			_timer -= 1
			if _timer == 0:
				_leave(player, main)
		St.AWAY:
			if is_instance_valid(guest) and not guest.is_queued_for_deletion():
				_guest_step(player, main)
			else:
				_come_back(player, main)


func _find(main: Node) -> void:
	for b in main.get_tree().get_nodes_in_group("boss"):
		if b is BossShadowLonk and not b.is_queued_for_deletion():
			shadow = b
			shadow.phases = self
			own_health(shadow, shadow.max_hp * BLOW)


func _begin(player: Player, main: Node) -> void:
	# The opening scene made the room's red palette black for him (Cutscene_ShadowBoss_1_update.gml:102-108).
	# He keeps that black to himself, so that the others have their colours.
	for c in main.get_tree().get_nodes_in_group("cutscenes"):
		if c is CutsceneShadowBoss1 and (c as CutsceneShadowBoss1)._blacked:
			Palette.set_room_mob((c as CutsceneShadowBoss1)._mob_def)
	st = St.FIGHT
	call_helpers(main, player, shadow, [FOKKERU])


func _duel(player: Player, main: Node) -> void:
	if shadow.cur_hp <= 0 or steps_done == STEPS.size():
		return                               # he falls, or it is his last health: nothing gives it back
	if shadow.cur_hp <= line():
		var what: String = STEPS[steps_done][1]
		if what == "Fokka":
			steps_done += 1
			call_helpers(main, player, shadow, [FOKKA])
		elif what == "whole":
			steps_done += 1
			shadow.cur_hp = shadow.max_hp
			flash(shadow, CAST)
			GameAudio.play("_Cast_Spell")
		else:
			st = St.LAND
			return
	heal(shadow)


## The health at which the next step comes.
func line() -> int:
	return maxi(shadow.max_hp * int(STEPS[steps_done][0]) / 100, BLOW)


## What a blow leaves him: never less than the next step needs.
func blow(hp: int) -> int:
	if steps_done < STEPS.size():
		return maxi(hp - BLOW, mini(hp, line()))
	return hp - BLOW


## Link's blade does him nothing.
func guarded() -> bool:
	return st in [St.LAND, St.CASTS] or not alive_helpers().is_empty()


## He stands still for his spell.
func casting() -> bool:
	return st == St.CASTS


## The palette he is drawn with instead of `idx`: his black, and the colour of his helper in turn with it, or all
## the time for those who want no flashing.
func palette(idx: String) -> String:
	if idx != "RED" or st == St.BEFORE:
		return idx
	var h := alive_helpers()
	if h.is_empty() or (GameObj.gcounter1 & 8 and OptionsMenu.background_flash != 0):
		return "BLACK"
	return "RED" if (h[0] as EnemyJumper).kind == EnemyJumper.Kind.FOKKERU else "BLU"


## The flash and the sound of a spell of Link's, with him as the one who shines.
func _cast(main: Node) -> void:
	main.screen_flash(CAST)
	GameAudio.play("_Cast_Spell")
	flash(shadow, CAST)


## He goes, another boss comes. Out of the group "enemies" nothing steps or strikes him; in the group "boss" he
## still holds the view, and Link in it. The death of a boss kills all the other enemies, the keeper would be one
## (Boss_update_end.gml:9-22), and the ending needs her.
func _leave(player: Player, main: Node) -> void:
	st = St.AWAY
	shadow.visible = false
	shadow.remove_from_group("enemies")
	for e in main.get_tree().get_nodes_in_group("enemies"):
		if e is NPC:
			_keeper = e
	if _keeper != null:
		_keeper.remove_from_group("enemies")
	var kind: String = STEPS[steps_done][1]
	steps_done += 1
	_timer = 0
	guest = _make_guest(kind, player)
	guest.director.gates_enabled = false     # Link is shut in already
	guest.director.start_timer = CAST
	guest.director.st = BossDirector.St.INTRO
	guest.add_to_group("enemies")
	guest.add_to_group("boss")
	guest.add_to_group("spawned")
	guest.set_meta("brought", true)
	GameObj.gm_slot_register(guest, kind)
	main._apply_spawn_z(guest, kind, 1)
	main.add_child(guest)
	if kind == "Thunderbird01":
		Player.mp = Player.MP_MAX
		if not can_thunder():
			(guest as BossThunderbird).reveal()


func _make_guest(kind: String, player: Player) -> Node2D:
	var mid := shadow.director.arena_x
	var floor_y := _floor()
	match kind:
		"Helmethead01":
			var h := BossHelmethead.new()
			_give_room(h, player)
			h.set_combat(kind, 1)
			h.place_px(mid + BACK_AT - 8, floor_y - BossHelmethead.HH)
			h.take_create_dir(player)
			return h
		"Barba01":
			var b := BossBarba.new()
			_give_room(b, player)
			b.position = Vector2(mid, floor_y)
			b.setup_pits(player.liquid, player.solid_w, player.solid_h)
			b.from_floor = true
			b.lava_y = floor_y
			b.pits = pits(player)
			return b
	var t := BossThunderbird.new()
	_give_room(t, player)
	t.arena_w = player.solid_w << 3
	t.place_px(mid, floor_y - BIRD_UP)
	t.director.arena_x = mid
	return t


func _give_room(b: Node2D, player: Player) -> void:
	b.solid = player.solid
	b.solid_w = player.solid_w
	b.solid_h = player.solid_h
	b.director.arena_x = shadow.director.arena_x


func _floor() -> int:
	return shadow.director.ground_y + 24


## Where Barba can come up: his own pits' places, but never under Link, who here stands on the same floor.
func pits(player: Player) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var d := shadow.director
	var link := player.xl + (Player.WW >> 1)
	for p in PITS:
		var mid: int = d.arena_x + p.x + (p.y >> 1)
		if absi(mid - link) < OFF_LINK:
			var dir := 1 if mid >= link else -1
			if link + dir * OFF_LINK > d.arena_xr - 32 or link + dir * OFF_LINK < d.arena_xl + 32:
				dir = -dir
			mid = link + dir * OFF_LINK
		out.append(Vector2i(mid - (p.y >> 1), p.y))
	return out


func _guest_step(player: Player, main: Node) -> void:
	heal(guest)
	if guest is BossBarba:
		(guest as BossBarba).pits = pits(player)
	elif guest is BossThunderbird:
		_bring_magic(main, guest)


static func can_thunder() -> bool:
	return Player.spells_learned & THUNDER != 0 and Player.spell_cost(THUNDER) <= Player.MP_MAX


## Only THUNDER opens Thunderbird to the sword, and then only JUMP brings Link up to him. Who has spent the magic
## on something else gets a small jar now and then, one at a time, until he can pay for the one he needs next.
func _bring_magic(main: Node, bird: BossThunderbird) -> void:
	var need := Player.spell_cost(JUMP if bird.revealed else THUNDER)
	if bird.revealed and (Player.spells_active & JUMP or not Player.spells_learned & JUMP or need > Player.MP_MAX):
		need = 0                             # he has it, or will never have it
	if Player.mp >= need:
		_timer = 0
		return
	_timer += 1
	if _timer < JAR_EVERY or is_instance_valid(_jar):
		return
	_timer = 0
	_jar = ItemPickup.make("ItmE0", 2)
	DropFall.attach(_jar, shadow)
	_jar.add_to_group("enemies")
	_jar.add_to_group("spawned")
	_jar.place_px(shadow.director.arena_x - 4, _floor() - BIRD_UP)
	GameObj.gm_slot_register(_jar, "ItmE0")
	main.add_child(_jar)
	GameAudio.play("_ItemDrop", _jar)


func _come_back(player: Player, main: Node) -> void:
	st = St.FIGHT
	guest = null
	if _keeper != null:
		_keeper.add_to_group("enemies")
		_keeper = null
	var d := shadow.director
	var side := 1 if player.xl + (Player.WW >> 1) < d.arena_x else -1
	shadow.place_px(d.arena_x + side * BACK_AT - (BossShadowLonk.WW >> 1), _floor() - BossShadowLonk.HH)
	shadow.hspd = 0
	shadow.vspd = 0
	shadow.ogr = 0
	shadow.attack_phase = 0
	shadow.timer1 = 0
	shadow.timer2 = 0
	shadow.timer3 = 56                       # as after a blow (ShadowBoss_update.gml:242)
	shadow.is_blocking_attack = false
	shadow.facing = -side
	shadow.behavior = Player.Behavior.IDLE
	shadow.visible = true
	shadow.add_to_group("enemies")
	if steps_done == STEPS.size():
		shadow.cur_hp = shadow.max_hp
	_cast(main)
	main._play_music(d.battle_theme)         # the other one's death ended it (Boss_update_end.gml:5-7)


## Link has died in here: the Thunderbird who guards the way is there again. His death is kept in the running
## game alone, no file has it.
static func forget_bird(main: Node) -> void:
	for key in main._area_dead.keys():
		var at: int = str(key).rfind("|")
		var rows: Array = main._src_spawn_rows(str(key).substr(0, at))
		var n := int(str(key).substr(at + 1))
		if n >= 1 and n <= rows.size() and str(rows[n - 1].get("obj", "")) == "Thunderbird01":
			main._area_dead.erase(key)

class_name EnemyBossBot
extends GameObj
## GM BossBot (BoBoA -> BossBot_update/1/2): a big Bot that sits until the PC
## comes within ATK_DIST, then activates and HOPS toward the PC (~1/8 chance per
## grounded frame, hspd 16 / vspd 232). When its HP drops more than 8 below max
## it BURSTS into 5 Bot_A children (scattered with random hspd + upward vspd),
## rather than dying normally.

const ATK_DIST := 48
const VSPD_GRAV := 2
const HOP_HSPD := 16
const HOP_VSPD := 232           # up ~1.5 px/f

var ver := 1
var ww := 32                    # spr_Placement_32x32 (GameObjectData_Create.gml:1036)
var hh := 32
var facing := -1
var dead := false
var behavior := false
var hp_max := 56
var _split := false
var _tex_a: Texture2D
var _tex_b: Texture2D


static func make(e: Dictionary, version: int) -> EnemyBossBot:
	var b := EnemyBossBot.new()
	b.ver = version
	b.set_cs_row(29)
	b.set_combat("BoBoA", version)
	b.oneway_uses_vsub = true
	b.set_vitals(int(e.get("hp", 56)), int(e.get("xp", 0)))
	b.hp_max = b.max_hp                 # BossBot_update.gml:1 compares with dl_HP[HP_IDX], what it has at the start
	b.pal_override = "BLU"
	b.apply_mob_palette("BLU")
	b.death_body_size = Vector2i(32, 32)
	b.z_index = 48
	b._tex_a = load("res://assets/enemies/spr_BossBot1_0.png")
	b._tex_b = load("res://assets/enemies/spr_BossBot2_0.png")
	return b


func place_px(px: int, py: int) -> void:
	xl = px
	yt = py
	position = Vector2(xl, yt)


func tick(player: Player) -> void:
	if not go_begin():
		return
	if player != null:
		_tick_live(player)
	position = Vector2(xl, yt)
	queue_redraw()


## BossBot_update.gml. No stun stops it, and until the PC first comes near nothing of it
## runs: no hit can reach it, and without update_EF11 it is not drawn ("0: HIDING").
func _tick_live(player: Player) -> void:
	# :1-6 first: a hit of the last update splits it on this one
	if not _split and (cur_hp <= 0 or cur_hp < hp_max - 8):
		_do_split()
		return
	if not behavior:
		# :7-12 it faces the PC; DC91_carry adds the borrow of the NES subtraction
		facing = 1 if xl < player.xl else -1
		var carry := 1 if xl < player.xl or (player.xl < 0 and xl >= 0) else 0
		# :13-17 8 px more unless the PC is far above or below
		var atk_dist := ATK_DIST
		if absi((yt + (hh >> 1)) - player.cy()) - ((hh >> 1) + (player.hh() >> 1)) < 24:
			atk_dist += 8
		if absi(xl + (ww >> 1) - (player.xl + (Player.WW >> 1))) + carry >= atk_dist:
			return
		behavior = true
	if cs & 4:
		go_land()
	# BossBot_update_1.gml: the hop runs the three calls again in the same frame
	go_update_y(VSPD_GRAV)
	go_cs()
	gob_2(player)
	if cs & 4 and (GmRandom.value(update_idx) & 7) == 0:
		facing = 1 if xl < player.xl else -1
		hspd = (HOP_HSPD * facing) & 255
		vspd = HOP_VSPD
		go_update_y(VSPD_GRAV)
		go_cs()
		gob_2(player)
	if (cs & 7) == 0:
		step_x_44()
	collide_pc(player)


## BossBot_update.gml:1-6 -> state = 0 + BossBot_update_2.gml:1-41: five
## GameObject_create(_x, _y, 52 (Bot_A), 1). State 0 is a silent removal: no
## EXPLODE, no DROP, no XP (the old die_start here paid the BossBot's xp).
func _do_split() -> void:
	_split = true
	var host := get_parent()
	if host != null:
		for i in 5:
			# :4-15 _xOff: i 4 -> 8, i 3/2 -> -8, i 1/0 -> -24
			var xoff := 8 if i == 4 else (-8 if i >= 2 else -24)
			# :17-18 the NES 16-bit add's carry into y: byte(xl) + byte(_xOff)
			# > 255, then (xl >> 8) + byte(255 + (i < 4)) + carry > 255
			var c := 1 if ((xl & 255) + (xoff & 255)) > 255 else 0
			c = 1 if ((xl >> 8) + ((255 + (1 if i < 4 else 0)) & 255) + c) > 255 else 0
			# :20-31 _yOff: i 2 -> 0, i 0/4 -> 4, i 1/3 -> 8
			var yoff := 0 if i == 2 else (4 if i == 0 or i == 4 else 8)
			var bot := EnemyBot.new()
			bot.solid = solid
			bot.solid_w = solid_w
			bot.solid_h = solid_h
			bot.set_own("Bot_A", 1)                   # an adventure's numbers count for these as well
			bot.set_version(1)
			bot._own_reactions()
			if bot.own.has("colour"):
				bot.apply_mob_palette(bot.own.colour)
			bot.add_to_group("enemies")
			bot.add_to_group("spawned")
			bot.place_px(xl + xoff + 1, yt + yoff + c)
			# GameObject_create.gml:84-90: obj 52 is a GOB1; no free dl_gob1
			# slot -> -4 and the `with` body never runs (no Bot)
			if not GameObj.gm_slot_register(bot, "Bot_A"):
				bot.free()
				continue
			# :35-39 inside the `with`: the LFSR byte at 2 + the NEW Bot's
			# update_idx (rand-style dl_RandomOG read), vspd 208, HP_IDX 28 ->
			# dl_HP[28] = 216 (init_data_hp.gml:29), stun 1
			bot.hspd = ((GmRandom.byte(2 + bot.update_idx) & 31) + 240) & 255
			bot.vspd = 208
			bot.max_hp = StatTables.hp_for(28)        # live ladder, like GM's g.dl_HP
			bot.cur_hp = bot.max_hp
			bot.stun_timer = 1
			host.add_child(bot)
	dead = true
	queue_free()


var udp_tex: Texture2D
var udp_flip := false


func udp() -> void:                    # BossBot_udp.gml: (g.counter1 & 16) >> 4
	udp_tex = _tex_b if GameObj.gcounter1 & 16 else _tex_a
	udp_flip = facing < 0


func _draw() -> void:
	if not udp_shown():
		return
	draw_gm(udp_tex, udp_flip)

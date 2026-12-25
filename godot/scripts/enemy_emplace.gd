class_name EnemyEmplace
extends GameObj
## Faithful emplacement/diver AIs from the decompiled GML:
##  ATTA (Atta_update): fixed nest, bobs +-1, volleys TWO Flame2 arcs (one
##    each way) every 192-frame cycle.
##  BAGIN (Bagin_update): bobbing swamp blob; leaps (vspd 192) when the player
##    is within 40 px, releases a RisingBubble at the apex, sinks 16 px below
##    home and slowly resurfaces (64f cooldown).
##  GELDARM (Geldarm_update): segmented pillar bug -- sword hits on the stack
##    scrunch it down (the vulnerable head comes into reach), it waits 128f,
##    then telescopes back up.
##  LEEVER (Leever_update): sand cycle -- burrow to a spot ahead of the
##    player, surface, skim along the ground, submerge, repeat.
##  ZORA (Zora_update): water lurker -- ducked low most of the time, rises
##    tall on a cycle and spits Bullet2s.
##  MAGNOT (Magnot_update): trigger lunger -- waits until the player crosses
##    its corridor, slams along that axis to the wall, then auto-returns.

enum Kind { ATTA, BAGIN, GELDARM, LEEVER, ZORA, MAGNOT, ARURODA, GELLZEM }

var kind: int = Kind.ATTA
var ver := 1
var ww := 16
var hh := 16
var facing := -1
var counter := 0
var timer := 0
var dead := false
var proj_kind := ""
var sub_state := 0
# bagin
var y_idle := 0
var y_dive := 0
var atk_cd := 0
# geldarm
var segments := 5
var min_y := 0        # top when fully extended (tall)
var max_y := 0        # top when fully scrunched (only the head pokes out)
var scrunch_dir := 0
var spawn_xl := 0     # rooted x -- Geldarm never slides on pushback
# leever
var hspd_dir := 1
# magnot
var trig_h := Rect2()          # the free row and column it watches (update_trig_hb_1.gml)
var trig_v := Rect2()
var _trig_set := false
var auto_return := false
var move_dirs := 3
var idle_timer := 64
# aruroda (Aruroda_update: eye-open + tail-forward windows)
var tmr_eye_open := 0          # eye open = vulnerable (32f, ~1/64 roll)
var tmr_tail_forward := 0      # tail forward window (16f); fires at frame 8
# Enemy_update_2 pacer state (Zora + Aruroda). pace_counter is the GM INSTANCE
# counter: Zora increments it only while ducked (Zora_update:72-77), Aruroda
# every frame (Aruroda_update:49).
var pace_counter := 0
var frwd_bkwd := 0             # +1 forward / -1 back (init = facing_dir, *_init2)
# gellzem (Gellzem_update: per-eye revive timers + staged explosion death)
var eye_cnt := 3
var eye_revive: Array[int] = []

var _tex_a: Texture2D
var _tex_b: Texture2D
static var _aru_tex := {}      # head1/head2/tail1/tail2 overlays
static var _eye_tex: Texture2D
static var _eye_shut: Texture2D
static var _zora_tex := {}     # stand/idle/walk (Zora_init2 COLLISION_VER 2 set)
static var _atta_tex := {}     # idle (1a_1) / atk (1b_2) -- Atta_init2 dl_sprites
static var _mag_tex := {}      # Magnot body (1d) + spikes overlay
var _mag_pupil := Color(0, 0, 0, 0)   # PUPIL_COLOR: mob palette "B" slot
var _pupil_off := Vector2i.ZERO       # 8-dir PC tracking (Magnot_udp)


static func make(k: int, e: Dictionary, version: int) -> EnemyEmplace:
	var m := EnemyEmplace.new()
	_apply_def(m, EnemyDef.from_json(e), k, version)
	if k == Kind.MAGNOT:
		m.move_dirs = [3, 12, 15][clampi(version - 1, 0, 2)]
	# Kind.GELDARM / GELLZEM draw depth: Geldarm_init2.gml:1-22 GO_depth_init
	# (177 / 241 / PILLAR slot - 1) -- POSITIVE, between the BG tile slots.
	# Placed by main._apply_spawn_z's one GM-depth path (gm_depth_for ->
	# geldarm_depth -> RenderLayers.z_for_gm_depth against the scene ladder),
	# so no factory z here (R-B F8).
	if k == Kind.GELDARM:                     # Geldarm_init2.gml:24-25 (162, 160)
		m._tex_a = load("res://assets/enemies/spr_Geldarm1_0.png")
		m._tex_b = load("res://assets/enemies/spr_Geldarm2_0.png")
	if k == Kind.ZORA and _zora_tex.is_empty():
		# Zora_init2 hardcodes COLLISION_VER=2, so the shipped pose set is the
		# 32x32 High/Low trio (spr_Zora_stand/body_*/head are ver-1 dead art;
		# the head overlay is only drawn under ver 1).
		_zora_tex = {
			"stand": load("res://assets/enemies/spr_Zora_High_1a_0.png"),
			"idle": load("res://assets/enemies/spr_Zora_Low_1b_0.png"),
			"walk": load("res://assets/enemies/spr_Zora_Low_1a_0.png"),
		}
	if k == Kind.ATTA and _atta_tex.is_empty():
		# Atta_init2 dl_sprites: [0] spr_Atta_1a_1, [1] spr_Atta_1b_2 (the plain
		# spr_Atta_1a the port used to bundle is a different, unshipped variant)
		_atta_tex = {
			"idle": load("res://assets/enemies/spr_Atta_1a_1_0.png"),
			"atk": load("res://assets/enemies/spr_Atta_1b_2_0.png"),
		}
	if k == Kind.MAGNOT:
		if _mag_tex.is_empty():
			# Magnot_init2 switch(1) case 1: the shipped body is spr_Magnot_1d
			# (1a/1b are test variants); spikes overlay always SPIKES_A
			_mag_tex = {
				"body": load("res://assets/enemies/spr_Magnot_1d_0.png"),
				"spikes": load("res://assets/enemies/spr_Spike_ball_Spikes_1a_0.png"),
			}
		# PUPIL_COLOR = get_pal_color(palidx, "B"): the mob palette's B slot
		var mp := Palette.mob_colors(str(e.get("pal", "RED")), GameObj.dungeon_scene)
		if mp.size() > 2:
			m._mag_pupil = Color(str(mp[2]))
	if k == Kind.ARURODA:
		# Aruroda (obj 42): 16x32 desert scorpion (SPAWN_EXTRAS_PLAN §4D)
		m.hh = 32
		if _aru_tex.is_empty():
			for n in ["head1", "head2", "tail1", "tail2"]:
				_aru_tex[n] = load("res://assets/enemies/spr_Aruroda_%s_0.png" % n)
	if k == Kind.GELLZEM:
		# Gellzem (obj 63): eye-cluster Geldarm pillar (§4E); ver 2 = 4 eyes +
		# XP row 15 (40). Rooted, never scrunches; only the eyes matter.
		# Gellzem_init2 calls Geldarm_init2 -> its depth comes from the same
		# main._apply_spawn_z GM-depth path as the Geldarm (see above).
		m.eye_cnt = 3 + (1 if version == 2 else 0)
		if version == 2:
			m.set_vitals(8, 40)                 # xp_idx 15 = 40 (ver1 row 13 = 25)
		m.eye_revive.resize(m.eye_cnt)
		m.eye_revive.fill(0)
		m.proj_open = false                     # Gellzem_update.gml tests no shot
		if _eye_tex == null:
			_eye_tex = load("res://assets/enemies/spr_Eye_2a_0.png")
			_eye_shut = load("res://assets/enemies/spr_Eye_2b_0.png")
		for flashing in [false, true]:
			var en := Node2D.new()
			en.draw.connect(m._draw_eyes.bind(flashing))
			m.add_child(en)
			m._eye_nodes.append(en)
	return m


## Build an emplacement from a typed EnemyDef (step 5c). Emplacements use the
## 16px sensors regardless of art height (Zora is drawn 32-tall but keeps the
## 16px collision row); the def carries the common config.
static func _apply_def(m: EnemyEmplace, d: EnemyDef, k: int, version: int) -> void:
	m.kind = k
	m.ver = version
	m.set_cs_row({Kind.GELDARM: 5, Kind.GELLZEM: 5, Kind.ARURODA: 5, Kind.MAGNOT: 9}.get(k, 4))
	m.oneway_uses_vsub = true
	if k == Kind.ZORA:
		m.hh = 32
	if k == Kind.BAGIN:
		m.counter = 96                       # Bagin_init2.gml:28
	m.set_vitals(d.hp, d.xp)
	if d.palette != "":
		m.apply_mob_palette(d.palette)
	if d.sprite_a != "":
		m._tex_a = load("res://assets/enemies/%s_0.png" % d.sprite_a)
	if d.sprite_b != "":
		m._tex_b = load("res://assets/enemies/%s_0.png" % d.sprite_b)
	m.proj_kind = d.projectile
	m.ogr = 0
	m.death_body_size = Vector2i(16, 16)
	# Zora_init2:26 / Aruroda_init2:35 — frwd_bkwd boots at facing_dir
	m.frwd_bkwd = m.facing


## Bagin_update_1: a killed Bagin re-emerges — a fresh instance is created at
## the spawn point, submerged (y_dive), resurfacing after timer+$FF frames, the timer being
## the explosion's by then. One that Thunder kills runs no Bagin_update any more.
func die_start() -> void:
	if kind == Kind.BAGIN and dstate == DState.NORMAL and not _by_thunder:
		var m := get_parent()
		if m != null and m.has_method("_make_regular_enemy"):
			var nb: GameObj = m._make_regular_enemy("Bagin01", ver, xl, y_idle + 2)
			if nb != null:
				nb.place_px(xl, y_idle + 2)
				nb.set("yt", int(nb.get("y_dive")))
				nb.set("sub_state", 2)
				nb.set("timer", EXPLO_DUR + 255)
				nb.add_to_group("enemies")
				nb.add_to_group("spawned")
				nb.z_index = z_index
				m.add_child.call_deferred(nb)
	super.die_start()


var _by_thunder := false


func apply_thunder() -> void:
	_by_thunder = true
	super()
	_by_thunder = false


func place_px(px: int, py: int) -> void:
	xl = px
	yt = py
	match kind:
		Kind.BAGIN:
			y_idle = py - 2
			y_dive = y_idle + 16
			yt = y_idle
		Kind.GELDARM, Kind.GELLZEM:
			_g_spawn = Vector2i(px, py)
			_geldarm_init2()
	position = Vector2(xl, yt)


## Geldarm_init2.gml:33-40 (Gellzem_init2 calls it verbatim): SEGMENTS = 4 +
## (rand() & 3) + (update_idx & 1) = 4..8, rand() = RandomOG[1 + update_idx]
## (rand.gml); height = SEGMENTS*16 + 16 - SEGMENTS*3 - 1, standing ON the
## ground. GM runs init2 AFTER the dl_gob1 slot is taken (GameObject_create
## .gml:86 before :128); the port's slot lands after make(), so _enter_tree
## re-runs this once the slot is known (same frame -> same RandomOG byte).
var _g_spawn := Vector2i(-1, -1)
var _g_idx_used := -2


func _geldarm_init2() -> void:
	_g_idx_used = update_idx
	segments = 4 + (GmRandom.value(update_idx) & 3) + (update_idx & 1 if update_idx >= 0 else 0)
	ww = 8
	hh = 16
	spawn_xl = _g_spawn.x
	death_body_size = Vector2i(8, 16)
	var height := (segments + 1) * 16 - segments * 3 - 1
	# GROUND_Y = get_ground_y(x, spawn_yt + 8, 1, spawn_yt + 16, 3) (:42-43)
	var ground_y := _g_spawn.y + 16
	if not solid.is_empty():
		ground_y = GameObj.get_ground_y(solid, solid_w, solid_h, _g_spawn.x + 4,
			_g_spawn.y + 8, 1, _g_spawn.y + 16, 3)
	min_y = ground_y - height       # tall
	max_y = ground_y - 16           # scrunched flat, head at ground
	yt = min_y


func _enter_tree() -> void:
	if (kind == Kind.GELDARM or kind == Kind.GELLZEM) and _g_spawn.x >= 0 \
			and update_idx != _g_idx_used and dstate == DState.NORMAL:
		xl = _g_spawn.x
		_geldarm_init2()
		position = Vector2(xl, yt)


func _shoot(pk: String, sx: int, sy: int, dir: int) -> Projectile:
	var m := get_parent()
	if m == null or not m.has_method("spawn_enemy_shot") or pk == "":
		return null
	return m.spawn_enemy_shot(pk, sx, sy, dir, self)


## The Zora's art is 32 px wide, so its GM xl is 8 left of the body's: BodyHB row 44
## standing, 43 ducked (Zora_init2.gml:50-51), less those 8.
func body_box() -> Rect2:
	if kind == Kind.ZORA:
		return Rect2(xl + 2, yt + 5, 13, 24) if timer > 0 else Rect2(xl - 4, yt + 16, 25, 17)
	if kind == Kind.GELLZEM:                  # Gellzem_init2.gml:75-90, never moved
		return Rect2(xl + 1, min_y + 4, 6, max_y + 16 - min_y - 8)
	return super.body_box()


## GameObject_create.gml:48. (Zora and Aruroda pace by it before their first turn: left as
## it was.)
func take_create_dir(player: Player) -> void:
	super(player)
	if kind == Kind.ATTA:
		facing = 1                           # Atta_init2.gml:18
	else:
		facing = create_dir
		frwd_bkwd = create_dir               # Zora_init2.gml, Aruroda_init2.gml


func tick(player: Player) -> void:
	_pc = player
	if not go_begin():
		return
	if player != null:
		match kind:
			Kind.ATTA:
				_tick_atta(player)
			Kind.BAGIN:
				_tick_bagin(player)
			Kind.GELDARM:
				_tick_geldarm(player)
			Kind.LEEVER:
				_tick_leever(player)
			Kind.ZORA:
				_tick_zora(player)
			Kind.MAGNOT:
				_tick_magnot(player)
			Kind.ARURODA:
				_tick_aruroda(player)
			Kind.GELLZEM:
				_tick_gellzem(player)
	position = Vector2(xl, yt)
	queue_redraw()


## dir_to_pc.gml compares the left edges; the Zora's is that of its 32 px art.
func _dir_to_pc(player: Player) -> int:
	return 1 if xl - (8 if kind == Kind.ZORA else 0) < player.xl else -1


## GO_update_cam_vars.gml, the Zora with its 32 px art (Zora_init2.gml:37-40).
func _ocs_now() -> int:
	if kind == Kind.ZORA:
		return GmView.ocs(xl + 8, yt + 16, 32, 32)
	return super()


## Atta_update.gml: a volley of two mirrored Flame2 every 192 frames, a 1 px bob.
func _tick_atta(player: Player) -> void:
	counter = 48 if counter == 240 else (counter + 1) & 255   # DUR_COOLDOWN + 48
	if counter == 192:
		# :11-18: GOC1_create(x - 4, yt - 4, sign_(_i), ...) for _i = 0, 1, and
		# sign_(0) = -1: the left shot takes its slot first. x = xl + 8.
		for i in 2:
			var dir := 1 if i > 0 else -1
			var p := _shoot("flame2v1", xl + 4, yt - 4, dir)
			if p != null:
				p.vspd = 224
				p.hspd = (16 * dir) & 255
	collide_pc(player)                        # last frame's touch
	go_cs()
	gob_2(player)
	go_cs()
	if (GameObj.gcounter1 & 7) == 0:
		yt += -1 if (GameObj.gcounter1 & 32) else 1


## Bagin_update.gml: bob -> leap -> bubble at the top -> sink -> resurface.
func _tick_bagin(player: Player) -> void:
	if stun_timer > 0:
		gob_2(player)
		return
	collide_pc(player)                        # last frame's touch
	match sub_state:
		0:                                    # IDLE: a wave round y_idle
			counter = (counter + 1) & 127
			var dir := 1 if (counter & 64) else -1
			var off := dir
			if (counter & 63) >= 32:
				off += -dir
			if (counter & 63) >= 48:
				off += -dir
			yt = y_idle + off
			if atk_cd > 0:
				atk_cd -= 1
			if atk_cd == 0:
				facing = _dir_to_pc(player)
				if absi(player.xl - xl) <= 40:
					yt -= 1
					vspd = 192
					sub_state = 1
		1:                                    # JUMP
			if yt < y_dive:
				go_update_y(0)
				vspd = (vspd + 1) & 255
				if ver == 2 and proj_kind != "" and vspd == 0:
					_shoot(proj_kind, xl + 4, yt, facing)   # :57 x - 4
			else:
				yt = y_dive
				vspd = 0
				sub_state = 2
		2:                                    # RESURFACE: 1 px every 2 frames
			if timer == 0:
				if (GameObj.gcounter1 & 1) == 0:
					yt -= 1
				if yt <= y_idle:
					yt = y_idle
					atk_cd = 64
					counter = 96
					sub_state = 0
	go_cs()
	gob_2(player)


## Geldarm_update.gml. Tall, the column under the head hurts and a stab on it makes it
## sink; sinking and rising (2 px every 5 frames) only the head (BodyHB row 4) is there.
func _tick_geldarm(player: Player) -> void:
	if scrunch_dir != 0:
		if scrunch_dir > 0 or timer == 0:     # GM: -2 is falsy
			if segments > 5 and (GameObj.gcounter1 & 1):
				yt += signi(scrunch_dir)
			yt += scrunch_dir
			if yt >= max_y:
				yt = max_y
				scrunch_dir = -2
				timer = 128
			else:
				if yt <= min_y:
					yt = min_y
					scrunch_dir = 0
				timer = 5
	elif GmView.ocs_h1(go_ocs()):
		var neck := Rect2(xl, yt + 8, 8, max_y - yt)
		var sw: Rect2 = player.sword_box()
		if sw.size.x > 0 and neck.intersects(sw):
			scrunch_dir = 1
			timer = 1
			GameAudio.play("_StrikeEnemy")
		elif not player.dead_flag and neck.intersects(player.body_box()):
			player.take_damage_from(xl + 4, false, attack_level, -1, self)
	else:
		return
	vitals_tick()
	if not gob_2a(player):
		collide_pc(player)


## Aruroda_update.gml. The eye opens 32 frames on about 1 in 64; shut, the whole body
## is a shield (ShieldHB_idx 255), and a stab on it stops the script right there.
func _tick_aruroda(player: Player) -> void:
	go_cs()
	_enemy_update_3()
	if tmr_eye_open == 0:
		vitals_tick()
		clanked = enemy_shield_clank(player)
	if tmr_eye_open > 0:
		tmr_eye_open -= 1
	if tmr_tail_forward > 0:
		tmr_tail_forward -= 1
	if clanked and not (Player.items & 32768):
		return
	gob_2(player)
	collide_pc(player)
	gob_1((cs & 4) != 0)
	go_cs()
	if (cs & 3) == 0:
		step_x_44()
	if (GameObj.gcounter1 & 63) == 0:
		facing = _dir_to_pc(player)
	pace_counter = (pace_counter + 1) & 255
	hspd = 0
	_pace_tick()
	# :39-46 the rolls read the shared register at this object's dl_gob1 slot
	if not ((GmRandom.byte(1 + update_idx) ^ 255) & 252):
		tmr_eye_open = 32                 # DUR_EYE_OPEN
	if not (GmRandom.byte(2 + update_idx) & 63):
		tmr_tail_forward = 16             # DUR_TAIL_FORWARD
	if tmr_tail_forward == 8 and GmView.ocs_h2(go_ocs()):
		_shoot(proj_kind, xl, yt, facing)


## ShieldHB_idx 255: the BodyHB (GOB_update_shield_offsets.gml:5-11), while it is tested.
func shield_rect() -> Rect2:
	return body_box() if kind == Kind.ARURODA and tmr_eye_open == 0 else Rect2()


## Gellzem_update.gml: only the eyes take the sword. Each stays shut 48 frames; with all
## of them shut at once it dies, eye by eye. Any stun ends the same way (:4-15).
func _tick_gellzem(player: Player) -> void:
	vitals_tick()
	if stun_timer > 0:
		if stun_timer <= eye_cnt * 8 and (stun_timer & 7) == 0:
			GameAudio.play("_StrikeEnemy", self)
		if stun_timer == 1 and damage_gob(maxi(cur_hp, 0), player, xl + 4):
			die_start()
		return
	var alive := eye_cnt
	for i in eye_cnt:
		alive -= 1 if eye_revive[i] > 0 else 0
	if alive == 0:
		stun_timer = eye_cnt * 8 + 33         # DELAY_EXPL + 33
		return
	var sw: Rect2 = player.sword_box()
	var down := player.behavior == Player.Behavior.STAB_DOWN
	var eye_hit := false
	for i in eye_cnt:
		# :30-31 the eyes that look the way the body leans sit 1 px that way
		var look := 1 if (i & 1) == 0 else -1
		_eye_nudge[i] = look if udp_flip == (look < 0) else 0
		if eye_revive[i] == 0 and sw.size.x > 0 and _gellzem_eye_hb(i).intersects(sw):
			eye_hit = true
			eye_revive[i] = 48                # REVIVE_DELAY_1 (revive_type 1)
			if down:
				player.pogo_bounce()
			GameAudio.play("_StrikeEnemy", self)
		if eye_revive[i] > 0:
			eye_revive[i] -= 1
	if sw.size.x > 0 and body_box().intersects(sw):
		if down:
			player.pogo_bounce()
		else:
			player.pushback(xl + 4, 8)        # pushback_pc_and_go(id, 8, 0)
			player.control1_timer = 24
		if not eye_hit and not GameAudio.is_playing("_StrikeEnemy") \
				and not GameAudio.is_playing("_HitShield"):
			GameAudio.play("_HitShield", self)
	else:
		gob_body_1a(player)
		collide_pc(player)


## Geldarm_udp.gml:26-36: one or two explosions standing on the ground; on the last
## frame it moves to their top, where the XP rises and the drop appears.
func _explosions() -> Vector2i:
	if kind != Kind.GELDARM and kind != Kind.GELLZEM:
		return super()
	var ground := max_y + 16
	var n := 2 if (ground - yt) >> 4 >= 2 else 1
	return Vector2i(n, ground - (n << 4) - yt)


func death_tick() -> bool:
	if dstate == DState.EXPLODE and death_timer == 2 \
			and (kind == Kind.GELDARM or kind == Kind.GELLZEM):
		yt += _explosions().y
		position.y = yt
	return super()


## Eye world boxes: stacked up the pillar from ground-24 (Gellzem_init2:
## EYE_BASE_Y = GROUND_Y - 24 - (CNT-1)*EYE_H; EYE_H = 8).
func _gellzem_eye_y(i: int) -> int:
	var ground := max_y + 16
	return ground - 24 - (eye_cnt - 1) * 8 + i * 8


## Eye i's 4x4 sword box (Gellzem_update.gml:26-40; Gellzem_init2.gml:49-52). Even eyes
## look right, odd ones left; the body's sway (Geldarm_udp.gml:6-13, run by update_EF11
## at the head of the update) moves the ones that look its way by 1 px:
##   even: xx - 1 + 4, xx = xl + (1 when it sways right)
##   odd:  xx + 1,     xx = xl - (1 when it sways left)
func _gellzem_eye_hb(i: int) -> Rect2:
	var flip := (GameObj.gcounter1 & 16) != 0
	var hbx := xl + (3 if (i & 1) == 0 else 0) + (1 if flip else 0)
	return Rect2(hbx, _gellzem_eye_y(i) + 2, 4, 4)


## Leever_in_ground_y.gml: the top of the first solid cell of column `clm` from
## IN_GROUND_ROW_MIN = max(cam_yt_min(), 24) >> 3 (Leever_init2.gml:14) down, - 4;
## row 255 when there is none.
func _leever_in_ground_y(clm: int) -> int:
	var c := find_rc_solid(1, clm, maxi(GmView.cam_yt_min(), 24) >> 3, 0, 1)
	return ((c.y & 255) << 3) - 4


## Leever_update.gml: burrow -> surface -> skim -> submerge, near the player.
func _tick_leever(player: Player) -> void:
	var rnd := GmRandom.value(update_idx)
	if gob_2(player) or stun_timer > 0:       # damage_gob.gml stuns what it kills too
		return
	collide_pc(player)
	match sub_state:
		0:                                    # NEWXY: pick a spot ahead
			if timer > 0:
				return
			var x := EnemyAmbush.view_xl_og(player.xl + 8) + rnd + 8   # :18-19 view_xl_og + _RAND + ww_
			var y := _leever_in_ground_y(x >> 3) + 8                   # :20-21 + hh_
			if collide_solid_grid(x - 8, y) == 0:                      # :22-25 off a ledge's left end
				x += 8
			if collide_solid_grid(x + 8, y) == 0:                      # :26-29 off its right end
				x -= 8
			x = (x >> 3) << 3                                          # :30
			xl = x - 8                                                 # :31 set_xy: (_X, _Y) = the CENTRE
			yt = y - 8
			facing = _dir_to_pc(player)
			hspd_dir = facing
			hspd = (16 * hspd_dir) & 255
			timer = 80
			sub_state = 1
		1:                                    # SURFACE: rise 1px every 2f
			if timer > 0:
				if timer < 26 and (timer & 1) == 0:
					yt -= 1
				return
			timer = 48 | (rnd >> 1)
			sub_state = 2
		2:                                    # MOVEX while ground continues
			if collide_solid_grid(xl + 8 + 9 * hspd_dir, yt + 17) == 0:
				timer = 0
			else:
				step_x_44()
			if timer > 0:
				return
			timer = 32
			sub_state = 3
		3:                                    # SUBMERGE: sink 1px every 2f
			if timer > 0:
				if timer & 1:
					yt += 1
				return
			timer = 48 | (rnd >> 1)
			sub_state = 0


## Enemy_update_2.gml (whole file — "Used by: Aruroda, Zora"): the 64f-move /
## 64f-pause pacer, byte-verbatim incl. the GML ±1-truthiness quirk (GM bools
## are v > 0.5, so facing_dir == -1 and frwd_bkwd == -1 are FALSY):
##   - `if(!facing_dir) _C1 += $10` fires when facing LEFT: band offset $18
##     (right-facer) vs $28 (left-facer).
##   - `if (frwd_bkwd) hspd = ($08*facing_dir)&$FF; else
##      hspd = (($10*facing_dir)&$FF) ^ $FF;`  With facing +1: fwd $08 =
##     +0.5 px/f, back ~$10 = $EF = -1.0625 px/f. With facing -1 the branches
##     INVERT ("forward" assigns frwd_bkwd=-1 = falsy): $F0^$FF = $0F =
##     +0.9375 px/f away from facing, and the back-up window gives $F8 =
##     -0.5 px/f toward facing. Authentic shipped asymmetry — ported as
##     written, not "fixed".
## Windows: move during counter $00-3F / $80-BF, frozen $40-7F / $C0-FF
## (`if (counter&$40) exit`); direction re-decided only at counter 0 / 128.
## Band test: wINwAll(x-_C1, $30, 0, cam_x_range()) — cam_x_range() == rm_w
## for scrolling rooms (cam_xl_min 0, cam_xr_max = cam_xl_max()+viewW() =
## rm_w), so the $30-wide band starting _C1 left of the centre must sit
## inside [0, rm_w]. Gates only the counter-$80 back-up decision.
func _pace_tick() -> void:
	if pace_counter & 0x40:
		return                                # pause window
	if (pace_counter & 0x3F) == 0:            # 1st frame of each move period
		var c1 := 0x18
		if facing < 1:                        # GM `if(!facing_dir)`: -1 is falsy
			c1 += 0x10
		var xc := xl + (ww >> 1)              # GM x = instance centre (ww 16)
		var band_ok := (xc - c1) >= 0 and (xc - c1 + 0x30) <= (solid_w << 3)
		if (pace_counter & 0x80) and band_ok:
			frwd_bkwd = -facing               # go backwards
		else:
			frwd_bkwd = facing                # go forwards
	if frwd_bkwd > 0:                         # GM truthiness: +1 true, -1 false
		hspd = (0x08 * facing) & 255
	else:
		hspd = ((0x10 * facing) & 255) ^ 255  # ~x = -x-1


## Enemy_update_3.gml ("Aruroda, Tonne, Zora"), after the caller's GO_update_cs: on the
## ground clip and stop, in the air fall at 2 (Zora_init2:21-22 / Aruroda_init2:14-15),
## under a ceiling lose the way up. The pacer walks off ledges.
func _enemy_update_3() -> void:
	if vspd < 128 and cs & 4:
		go_land()
		return
	if vspd & 128 and cs & 8:
		vspd = 0
	go_update_y(2)


## Zora_update.gml: ducked it paces, for 80 frames of every 256 it stands; it spits 10
## frames after a 1 in 2 roll every 64.
func _tick_zora(player: Player) -> void:
	# CS_OFF rows 19 / 18 (:3-12), less the 8 px of the wide art
	var o := [12, 4, 19, 4, 12, 32, 19, 32, 21, 6, 21, 27, 10, 6, 10, 27] if timer > 0 \
		else [8, 16, 23, 16, 8, 32, 23, 32, 26, 20, 26, 27, 5, 20, 5, 27]
	cs_top = [Vector2i(o[0] - 8, o[1]), Vector2i(o[2] - 8, o[3])]
	cs_btm = [Vector2i(o[4] - 8, o[5]), Vector2i(o[6] - 8, o[7])]
	cs_rgt = [Vector2i(o[8] - 8, o[9]), Vector2i(o[10] - 8, o[11])]
	cs_lft = [Vector2i(o[12] - 8, o[13]), Vector2i(o[14] - 8, o[15])]
	if (GameObj.gcounter1 & 63) == 0 and GmRandom.value(update_idx) & 1:
		sub_state = 10                        # shoot_timer
	go_cs()
	_enemy_update_3()
	# (:28-46 set an `ocs` of their own, which GOB_update_2 takes afresh at its head)
	gob_2(player)
	collide_pc(player)
	gob_1((cs & 4) != 0)
	go_cs()
	if (cs & 3) == 0:
		step_x_44()
	if (GameObj.gcounter1 & 63) == 0:
		facing = _dir_to_pc(player)
	hspd = 0
	if timer == 0:                            # it paces on the frame it rises too
		if GameObj.gcounter1 == 0:
			timer = 80
		pace_counter = (pace_counter + 1) & 255
		_pace_tick()
	if sub_state > 0:
		sub_state -= 1
		if sub_state == 0:
			# :72-98 (mod_ZoraProjectileXY ships 1): GM x = xl + 8, GM xl = xl - 8
			if timer > 0:
				_shoot(proj_kind, xl + (8 if facing > 0 else 0), yt + 4, facing)
			else:
				_shoot(proj_kind, xl + (16 if facing > 0 else -8), yt + 16, facing)


## Magnot_udp: within 192px the 2x2 pupil points at the PC in one of 8
## octants (point_direction + 22.5 div 45); outside it re-centres.
func _tick_pupil(player: Player) -> void:
	var dxp := (player.xl + 8) - (xl + 8)
	var dyp := player.cy() - (yt + 8)
	if Vector2(dxp, dyp).length() <= 192.0:
		var ang := fposmod(rad_to_deg(atan2(-float(dyp), float(dxp))) + 22.5, 360.0)
		_pupil_off = [Vector2i(1, 0), Vector2i(1, -1), Vector2i(0, -1),
			Vector2i(-1, -1), Vector2i(-1, 0), Vector2i(-1, 1),
			Vector2i(0, 1), Vector2i(1, 1)][int(ang / 45.0) & 7]
	else:
		_pupil_off.x = 0
	_pupil_off.y = 0                          # Magnot_udp.gml's last line: x only


## update_trig_hb_1.gml: the row and the column between the nearest walls, 24 px across.
func _magnot_trig() -> void:
	_trig_set = true
	var clm := (((xl + 4) >> 3) << 3) >> 3
	var row := (((yt + 4) >> 3) << 3) >> 3
	var at := func(c: int, r: int, dx: int, dy: int, dflt: int) -> int:
		var f := find_rc_solid(3, c, r, dx, dy)
		return (dflt if f.x < 0 else (f.x if dx != 0 else f.y)) & 255
	if move_dirs & 3:
		var l0 := GmView.cam_xl_min() >> 3
		var r0 := GmView.cam_xr_max() >> 3
		var x0: int = (maxi(at.call(clm - 1, row, -1, 0, l0), at.call(clm - 1, row + 1, -1, 0, l0)) + 1) << 3
		var x1: int = mini(at.call(clm + 2, row, 1, 0, r0), at.call(clm + 2, row + 1, 1, 0, r0)) << 3
		trig_h = Rect2(x0, yt + 8 - 12, x1 - x0, 24)
	if move_dirs & 12:
		var t0 := GmView.cam_yt_min() >> 3
		var b0 := GmView.cam_yb_max() >> 3
		var y0: int = (maxi(at.call(clm, row - 1, 0, -1, t0), at.call(clm + 1, row - 1, 0, -1, t0)) + 1) << 3
		var y1: int = mini(at.call(clm, row + 2, 0, 1, b0), at.call(clm + 1, row + 2, 0, 1, b0)) << 3
		trig_v = Rect2(xl + 8 - 12, y0, 24, y1 - y0)


## Magnot_update.gml: it waits for Link to move inside its row or column, runs that way
## at 2 px a frame, stops at the wall, and 64 frames later comes back by itself.
func _tick_magnot(player: Player) -> void:
	if not _trig_set:
		_magnot_trig()
	step_x_44()
	go_update_y(0)
	if idle_timer > 0:
		idle_timer -= 1
	if idle_timer == 0 and hspd == 0 and vspd == 0 and GmView.ocs_hv2(go_ocs()):
		var to_x := (32 * (1 if player.xl > xl else -1)) & 255       # sign_(pc.x - x)
		var to_y := (32 * (1 if player.cy() > yt + 8 else -1)) & 255
		var pc := player.body_box()
		if auto_return:
			if move_dirs & 3:
				hspd = to_x
			elif move_dirs & 12:
				vspd = to_y
		elif player.hspd != 0 or player.vspd != 0:
			if move_dirs & 3 and trig_h.intersects(pc):
				hspd = to_x
			elif move_dirs & 12 and trig_v.intersects(pc):
				vspd = to_y
	go_cs()
	if cs & 15:
		hspd = 0
		vspd = 0
		xl = ((xl + 4) >> 3) << 3             # round8
		yt = ((yt + 4) >> 3) << 3
		go_cs()
		_magnot_trig()
		auto_return = not auto_return
		idle_timer = 64
	gob_2(player)
	collide_pc(player)
	# SpikeTrap_out_of_bounds.gml
	if xl + 8 <= GmView.cam_xl_min() - 8 or xl + 8 >= GmView.cam_xr_max() + 8 \
			or yt + 8 <= GmView.cam_yt_min() - 8 or yt + 8 >= GmView.cam_yb_max() + 8:
		dead = true
		queue_free()


## Gellzem_udp.gml, Gellzem_draw.gml: the eyes over the body, `flashing` ones apart: after
## a hit they cycle through the flash palettes until they open again one by one.
var _eye_nodes: Array[Node2D] = []


func _draw_eyes(flashing: bool) -> void:
	if not udp_shown():
		return
	for i in udp_eyes.size():
		if udp_eyes[i] == null or udp_eye_lit[i] != flashing:
			continue
		draw_gm(udp_eyes[i], (i & 1) != 0,
			Vector2(_eye_nudge[i], _gellzem_eye_y(i) - position.y - 4 - draw_y), false,
			_eye_nodes[int(flashing)])


# What the udp scripts set
var _pc: Player = null              # global.pc
var udp_flip := false
var udp_vflip := false              # yScale -1
var udp_tex: Texture2D
var udp_head: Texture2D             # Aruroda
var udp_tail: Texture2D
var udp_gap := 0                    # Geldarm: MAX_Y - yt
var udp_sway := 0
var udp_eyes: Array = []            # Gellzem: dl_eye_spr, null = gone
var udp_eye_lit: Array = []         # and whether it wears the flash palette
var _eye_nudge: Array = [0, 0, 0, 0]    # dl_xx, set later in its script


func udp() -> void:
	udp_flip = facing < 0                                   # GO_udp_1.gml
	udp_vflip = false
	udp_tex = _tex_a
	match kind:
		Kind.GELDARM:
			_udp_geldarm()
		Kind.GELLZEM:
			_udp_geldarm()
			_udp_eyes()
		Kind.ARURODA:                                       # Aruroda_udp.gml
			udp_head = _aru_tex.head2 if tmr_eye_open > 0 else _aru_tex.head1
			udp_tail = _aru_tex.tail2 if tmr_tail_forward > 0 else _aru_tex.tail1
			if hspd != 0 and (GameObj.gcounter1 & 4) == 0:
				udp_tex = _tex_b
		Kind.ATTA:
			# Atta_udp.gml: [DUR_COOLDOWN - 4, DUR_COOLDOWN + 32], round the volley at 192
			udp_tex = _atta_tex.atk if counter >= 188 and counter <= 224 else _atta_tex.idle
		Kind.MAGNOT:
			udp_tex = _mag_tex.body
			if is_instance_valid(_pc):
				_tick_pupil(_pc)
		Kind.ZORA:
			# Zora_udp.gml: up while `timer`; down it steps on a counter bit, 3 when slow and 2
			# when fast. The Low art sits in the bottom half of its 32x32.
			if gm_timer(timer) > 0:
				udp_tex = _zora_tex.stand
			else:
				udp_tex = _zora_tex.idle
				var v := hspd ^ 255 if hspd & 128 else hspd
				if hspd != 0 and (GameObj.gcounter1 & (8 if v < 9 else 4)) == 0:
					udp_tex = _zora_tex.walk
		Kind.BAGIN:
			# Bagin_udp.gml: GOB_udp_1(16) idle, else (8); on its head as it falls and comes up
			if GameObj.gcounter1 & (16 if sub_state == 0 else 8):
				udp_tex = _tex_b
			udp_vflip = sub_state == 2 or (sub_state == 1 and (vspd & 128) == 0)
		_:                                                  # Leever_udp.gml: GOB_udp_1(8)
			if GameObj.gcounter1 & 8:
				udp_tex = _tex_b


## Geldarm_udp.gml: it mirrors every 16 frames; tall it sways, over every 32.
func _udp_geldarm() -> void:
	udp_flip = (GameObj.gcounter1 & 16) == 0
	udp_sway = 0
	if scrunch_dir == 0:
		udp_sway = 1 if GameObj.gcounter1 & 32 else -1
	udp_gap = max_y - yt


## Gellzem_udp.gml: a shut eye until it revives. After the last hit all of them flash; then
## one by one they open for 4 frames in their own colour and are gone.
func _udp_eyes() -> void:
	udp_eyes.resize(eye_cnt)
	udp_eye_lit.resize(eye_cnt)
	for i in eye_cnt:
		udp_eyes[i] = _eye_shut if eye_revive[i] > 0 else _eye_tex
		udp_eye_lit[i] = stun_timer > 0
		if dstate != DState.NORMAL:
			udp_eyes[i] = null
		elif stun_timer > 0 and stun_timer <= eye_cnt * 8:      # DELAY_EXPL
			if stun_timer < i * 8:
				udp_eyes[i] = null
			else:
				udp_eye_lit[i] = stun_timer >= i * 8 + 4
				udp_eyes[i] = _eye_shut if udp_eye_lit[i] else _eye_tex
	Palette.flash(_eye_nodes[1], (GameObj.gcounter1 >> 1) & 3)


func _draw() -> void:
	for n in _eye_nodes:
		n.queue_redraw()
	if not udp_shown():
		return
	if _tex_a == null:
		draw_rect(Rect2(0, 0, ww, hh), Color(1, 0.3, 0.3, 0.8))
		return
	if kind == Kind.GELDARM or kind == Kind.GELLZEM:
		# Geldarm_draw.gml: the segments share the height left under the head; the head sways
		# 2 px and the segment under it 1 px
		var step := udp_gap / segments
		var extra := udp_gap % segments
		for i in range(segments - 1, -1, -1):
			if udp_gap > 0:
				draw_gm(_tex_b, udp_flip, Vector2(udp_sway if i == 0 else 0,
					step * (i + 1) + mini(i + 1, extra)))
		draw_gm(_tex_a, udp_flip, Vector2(udp_sway * 2, 0))
		if not _eye_nodes.is_empty():
			for n in _eye_nodes:
				n.material = material
			Palette.flash(_eye_nodes[1], int(_eye_nodes[1].get_meta("pal_flash", -1)))
		return
	if kind == Kind.MAGNOT:
		# Magnot_draw: spikes under the body, then the 2x2 PC-tracking pupil in
		# the palette's B color at anchor-1 (GM draws it after pal_swap_reset;
		# the swap shader only remaps near-exact base colors, so the raw rect
		# passes through untouched).
		draw_gm(_mag_tex.spikes, false)
		draw_gm(udp_tex, false)
		draw_rect(Rect2(Vector2(7 + _pupil_off.x, 7 + _pupil_off.y),
			Vector2(2, 2)), _mag_pupil)
		return
	# GM draw: anchor-centred + sprite origin, mirrored about the anchor when
	# facing LEFT (GM xScale = facing_dir; unflipped art faces right).
	draw_gm(udp_tex, udp_flip, Vector2.ZERO, udp_vflip)
	if kind == Kind.ARURODA:                                # Aruroda_draw.gml
		draw_gm(udp_tail, udp_flip)
		draw_gm(udp_head, udp_flip, Vector2(-16 if udp_flip else 16, 0))

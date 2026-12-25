class_name CutsceneGameEnd1A
extends Node2D
## Cutscene_GameEnd_1A (obj 287) — the Triforce homecoming in `_WestA_00`
## (North Castle, tile WestA_000). Link holds the Triforce overhead at the
## door; three Triforce sparks drift apart and rise; a flash; the sleeping
## Zelda WAKES; then the second mid door (EXM1 -> `_WestA_3B00`) is forced.
## W8 GameEnd wave; plan = notes/unported_mechanics/W8_GAMEEND_PLAN.md §3.
##
## GM (Cutscene_GameEnd_1A_init.gml / _update.gml / _draw.gml, DUR1 = 95
## Cutscene_init_vars.gml):
##   init (:1-23)  self-destructs unless g.game_end_state (the interlock);
##                 HUD destroyed; music stopped (intr/body zeroed); TRIFORCE
##                 spr 479 pi PI_MOB_PUR; f.hp/f.mp = max INSTANTLY.
##   every frame   pc_lock; xScale = 1; behavior_HOLD_ITEM5 (skin col 14,
##                 PC_init.gml:64 — port Behavior.HOLD5);
##                 triforce_pal_update; Zelda xScale = 1 (update :5-15).
##   part 0        3 sparks at (pc.spawn_xl + ww_, pc.spawn_yt - 8); stop
##                 music; timer 95 (:18-35).
##   part 1        play `_WakeZelda` looping (quest >= 2 `_WakeZelda02` is out
##                 of scope) (:38-56).
##   part 2        every 8f: spark2 x-1 (GM sign_(0) = -1 quirk), spark1 x+1,
##                 spark0 y-1; every 32f while spark1.y > pc.yt - 28 all rise
##                 an extra 1. Ends when |pc.x - spark1.x| >= 76 (:57-87).
##   part 3        flash trio 96 + _Cast_Spell (:88-99).
##   part 4        wait flash + timer (:100-111).
##   part 5        Zelda sub_state = WAKE (:112-123).
##   part 6/7      95f beats; then force exit exitNum == 1 (EXM1, authored
##                 goto `_WestA_3B00`, rm_data_init_West_A.gml:39-40);
##                 HoldItem_timer = 0 (:124-150).

const DUR1 := 95                      # Cutscene_init_vars.gml

var mn: Node = null
var player: Player = null
var zelda: ZeldaNPC = null            # bound lazily (spawns after this node)
var part := 0
var timer := 0
var flash_t := 0
var counter := 0                      # g.counter1
var sparks: Array = []                # 3x Vector2i (grid IDX_X/IDX_Y cols)
var _tri_layer: CanvasItem = null


## instance_destroy'd at init when the flag is down (the interlock) — probes
## read the flag (off-tree queue_free is a no-op there).
var interlock_dead := false


func setup(main_node: Node) -> void:
	mn = main_node
	player = mn.player
	# the interlock (Cutscene_GameEnd_1A_init.gml:1-4)
	if int(mn.game_end_state) == 0:
		interlock_dead = true
		if is_inside_tree():
			queue_free()
		return
	CutsceneShadowBoss2._load_static()
	z_index = 51
	mn.cutscene_active = true
	if mn._hud != null:
		mn._hud.visible = false       # with (HUD) instance_destroy() (init:12)
	mn.stop_music()                   # init:16-18
	Player.hp = Player.HP_MAX         # init:22-23 (instant refill)
	Player.mp = Player.MP_MAX
	var l := CutsceneShadowBoss2.Layer.new()
	l.z_index = 51
	l.cb = _draw_tri
	add_child(l)
	_tri_layer = l


func _zelda_nodes() -> Array:
	if zelda == null and is_inside_tree():
		for z in get_tree().get_nodes_in_group("zelda"):
			zelda = z
	if zelda != null and is_instance_valid(zelda):
		return [zelda]
	return []


func tick(_player: Player) -> void:
	if mn == null or player == null or interlock_dead:
		return
	counter = GameObj.gcounter1
	if timer > 0:
		timer -= 1
	if flash_t > 0:
		flash_t -= 1
	mn.cutscene_active = true
	# preamble (update :5-15)
	player.pc_lock = true
	player.x_scale = 1
	player.behavior = Player.Behavior.HOLD5   # behavior_HOLD_ITEM5 = col 14
	for z in _zelda_nodes():
		z.x_scale = 1

	if part == 0:
		# the sparks start at the arrival door (pc spawn anchor, :20-27)
		var sx := player.spawn_xl + (Player.WW >> 1)
		var sy := player.spawn_yt - 8
		sparks = [Vector2i(sx, sy), Vector2i(sx, sy), Vector2i(sx, sy)]
		mn.stop_music()
		timer = DUR1
		part = 1
	match part:
		1:
			if timer > 0:
				return
			# Cutscene_GameEnd_1A_update.gml: the second quest asks for "_WakeZelda02",
			# which no audio set has, so sound 0 (silence) loops
			if SaveGame.quest_num < 2:
				mn._play_music("_WakeZelda")
			timer = DUR1
			part = 2
		2:
			if timer > 0:
				return
			if (counter & 7) != 0:
				return
			# _C1: every 32f, while spark1 is above the pc.yt - 28 line
			var c1: bool = (counter & 31) == 0 \
				and sparks[1].y > (player.yt - 24 - 4)
			for i in [2, 1, 0]:
				if i > 0:
					# sign_(i & 1): GM sign_ of 0 is -1 (the known quirk)
					sparks[i].x += (1 if (i & 1) == 1 else -1)
				else:
					sparks[i].y -= 1
				if c1:
					sparks[i].y -= 1
			var pc_cx := player.xl + (Player.WW >> 1)
			if absi(pc_cx - sparks[1].x) >= 76:
				timer = DUR1
				part = 3
		3:
			if timer > 0:
				return
			mn.screen_flash(96)            # Flash trio = 96 (:93-96)
			player.spell_flash_timer = 96
			flash_t = 96
			GameAudio.play("_Cast_Spell", self)
			part = 4
		4:
			if flash_t > 0 or timer > 0:
				return
			timer = DUR1
			part = 5
		5:
			if timer > 0:
				return
			for z in _zelda_nodes():
				z.sub_state = ZeldaNPC.Sub.WAKE   # (:117-119)
				z.waking = true
			timer = DUR1
			part = 6
		6:
			if timer > 0:
				return
			timer = DUR1
			part = 7
		7:
			if timer > 0:
				return
			_force_exit_1()
	if _tri_layer != null:
		_tri_layer.material = CutsceneShadowBoss2.tri_mat(counter)
		_tri_layer.queue_redraw()


## (:135-149) force the exit with exitNum == 1 (`_WestA_0001` ->
## `_WestA_3B00`, rm_data_init_West_A.gml:39).
func _force_exit_1() -> void:
	part = 0
	var exits: Array = mn.spawn_db.get("rooms", {}).get("_WestA_00", {}) \
		.get("exits", [])
	for e in exits:
		if int(e.get("num", -1)) == 1:
			player.hold_item_timer = 0    # HoldItem_timer = 0 (:145)
			# pc_lock persists across the travel (GM keeps the lock;
			# GameEnd_1B re-asserts every frame)
			mn._travel(e)
			return


func _draw_tri(ci: CanvasItem) -> void:
	if CutsceneShadowBoss2._tri_tex == null:
		return
	# 1A_draw.gml: the 3 sparks, sprite origin (8,8), p.triforce_pi pulse
	for s in sparks:
		ci.draw_texture(CutsceneShadowBoss2._tri_tex,
			Vector2(s.x - 8, s.y - 8))

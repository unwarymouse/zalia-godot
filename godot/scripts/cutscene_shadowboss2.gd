class_name CutsceneShadowBoss2
extends Node2D
## Cutscene_ShadowBoss_2 (obj 286) — the QUEST-1 Triforce ceremony after the
## Shadow duel in `_PalcG_36` (Great Palace, tile PalcG_064). W8 GameEnd wave;
## plan = notes/unported_mechanics/W8_GAMEEND_PLAN.md §2.
##
## GM ladder (Cutscene_ShadowBoss_2_update.gml, quest-1 branch):
##   BATTLE1 (:21-37)      defeat key flips -> _Cast_Spell, music stop, flash 47,
##                         timer 63, cutscene on.
##   POST_BATTLE1 (:38-63) at flash==1 the scene background goes BLACK
##                         (BackgroundColor_scene = C_BLK1; the boss-palette
##                         grey rewrite has no quest-1 consumer — the Shadow
##                         despawned at state 0, ShadowBoss_update.gml:39-44).
##                         timer 0 + PC grounded -> pc_lock, QuestTimer freeze
##                         (state 2), timer 128.
##   WALK_PC (:64-111)     128f idle, then WalkTo ARENA_X (512) at hspd 16
##                         (1 px/f). Arrive: face right, TK teleported to
##                         (pc.x+24, GROUND_Y-hh_), timer 212 + g.timer_b.
##   REVEAL_TK (:112-174)  CUE1=3 CUE2=67: timer 129..68 the keeper blinks in
##                         (odd frames), 67..3 solid holding the Triforce
##                         overhead. timer<3 -> flash 64, timer_b1 = 21,
##                         music stop, _GameClear jingle.
##   HOLD_TRIFORCE (:175-217) PC behavior_HOLD_ITEM4 (skin col 13,
##                         PC_init.gml:60), Triforce drawn at (pc.x,
##                         pc.y - hh_ - 8) strobing, TK animates (counter&24),
##                         StatRestore hp+mp armed max(255, MAX)
##                         (update_stat_restore.gml: +2 hp odd / +2 mp even,
##                         _CursorSpellMenu while active). timer_b1 hits 0 on
##                         the 21-frame wrap clock (update_game_timers.gml:1-8,
##                         timer_b_DURATION1 = 20) ~= 441f -> force the mid
##                         exit ((exitNum & 240) == EXIT_DIR_MID 0), part 0,
##                         game_end_state = 1, QuestTimer off -> DONE.
##   DONE (:218-238)       quest-1 re-entry (exit_leave == -4) -> WALK_PC (the
##                         ceremony REPLAYS; ARENA_X = rm_w_ = 512 via
##                         Cutscene_ShadowBoss_1_init.gml:22-33).
## Every frame: triforce_pal_update() — palette pulse dg_pal_seq row 0 col
## (counter1>>2)&3 = (WHT1, ORG3/ORG2/ORG1/ORG1, WHT1, BLK1)
## (p_init.gml:1042-1049; spr_Triforce_1a is single-slot R art).
##
## Trigger key: GOB_update_data_defeated writes get_defeated_dk() + dk_spawn =
## "_File_Quest01_Defeated_" + "_PalcG_36_PRXM00" (ShadowBoss_update.gml:39-44,
## get_defeated_dk.gml; dk = first _PRXM row of rm_data_init_Palc_G.gml:1408).
## The port writes it in main.record_kill (the shared death bookkeeping).

## FILL1..HOLD_BOTTLE = the QUEST-2 dark-link reveal + bottle-of-blood grant
## (#205 S1, update.gml:239-460 sub_state_FILL_BOTTLE1..sub_state_HOLD_BOTTLE;
## the GM enum's REVEAL_TK_A/_B/REVEAL_SB slots are never entered — skipped).
## Ordering matters: the q2 TK block keys on `> REVEAL_TK` / `< HOLD_BOTTLE`
## (update.gml:462-483).
enum Sub { BATTLE1, POST_BATTLE1, WALK_PC, REVEAL_TK, HOLD_TRIFORCE,
	FILL1, FILL2, FILL3, FILL4, FILL5, FILL6, FILL7, HOLD_BOTTLE, DONE }

## get_defeated_dk.gml: "_File_Quest" + hex_str(f.quest_num) +
## "_Defeated_" — per-quest namespace, threaded (#198).
static func defeat_key() -> String:
	return "_File_Quest%02X_Defeated__PalcG_36_PRXM00" % SaveGame.quest_num
## Literal paths so extract_sprites.py ships the frames (spr 404/405/479,
## meta/sprites_order.txt; NPC_init2.gml:281-285).
const TEX_TK_IDLE := "res://assets/enemies/spr_Triforce_Keeper_1a_0.png"
const TEX_TK_MOVE := "res://assets/enemies/spr_Triforce_Keeper_1b_0.png"
const TEX_TRIFORCE := "res://assets/items/spr_Triforce_1a_0.png"
## Quest-2 bottle beat art (init:32-40 via meta/sprites_order.txt):
## Bottle_SPR1 513 = 8d (empty), Bottle_SPR2 512 = 8c (filled+cork),
## BottleLiquid_SPR 515 = 8_Liquid_1a_1 (the fill band); BottleTop 510 is
## never drawn (dead). All drawn under pal_swap PI_MOB_RED (draw:19) — baked
## like Ganon1's bottle. Blood = spr_1x1_WHT (525) stretched + tinted
## C_RED3 #D82800 -> plain draw_rects here (recorded dialect).
const TEX_BOTTLE_EMPTY := "res://assets/items/spr_Item_Bottle_8d_0.png"
const TEX_BOTTLE_FULL := "res://assets/items/spr_Item_Bottle_8c_0.png"
const TEX_BOTTLE_LIQ := "res://assets/items/spr_Item_Bottle_8_Liquid_1a_1_0.png"
const BLOOD_COLOR := Color("#D82800")  # C_RED3 (p_init:78 BGR 10456)

## Triforce pulse: R-slot -> C_ORG3/ORG2/ORG1/ORG1 (p_init.gml:80-82 BGR ->
## RGB: #C84C0C / #FC9838 / #FCD8A8), W->C_WHT1 B->C_WHT1 G->C_BLK1 unused by
## the art. Cycled at (counter1 >> 2) & 3 (triforce_pal_update.gml).
const TRI_PULSE := ["#C84C0C", "#FC9838", "#FCD8A8", "#FCD8A8"]

static var _tk_tex: Array = []
static var _tri_tex: Texture2D
static var _tri_mats: Array = []
static var _bottle_tex := {}           # "empty"/"full"/"liq" (RED-baked)
static var _holo_mats := {}            # hologram-body materials by key

var mn: Node = null               # Main
var player: Player = null
var sub_state: int = Sub.BATTLE1
var timer := 0                    # g.cutscene_timer (cutscene_update.gml:9-12)
var flash_t := 0                  # local mirror of p.Flash_Bgr_timer
var tb1 := 0                      # g.timer_b1 (one less each time g.timer_b wraps)
var counter := 0                  # g.counter1
var arena_x := 512                # `_Arena_x200` spawn extra (rm_data:1408)
var ground_y := 0
var tk_cx := 0                    # keeper composite CENTRE (art origin 8,8)
var tk_cy := 0
var tk_visible := false
var tk_tri_overhead := false
var tk_move_frame := false        # SPR_MOVE vs SPR_IDLE (NPC_A_udp.gml)
var tk_counter := 0
var _tk_shown := []               # [seen, moving picture, x, y] as the last step left them: this
								  # runs after her own step (g_Step.gml:162)
var pc_col := -1                  # skin column drawn over the hidden player
var tri_over_pc := false          # HOLD: triforce at (pc.x, pc.y - 24)
var _again := false               # he came back after the end: g.cutscene stays 0
var _tk_npc: Node = null          # the real NPC_A node (hidden from WALK_PC)

var _pc_layer: CanvasItem = null
var _tk_layer: CanvasItem = null
var _tri_layer: CanvasItem = null

# ---- quest-2 reveal + bottle state (#205 S1) --------------------------------
var boss_can := false                  # Boss/Bottle/Blood_can_draw — zeroed
var bottle_can := false                # EVERY q2 frame before the switch
var blood_can := false                 # (update.gml:12-17), states re-assert
var boss_x := 0
var boss_y := 0
var boss_target_y := 0                 # Boss_y - Boss_Raise_DIST (32)
var boss_vspd := 0
var boss_pal := "GREY"                 # Boss_pi: GREY = the rewritten Boss_PI
                                       # slot; PUR/ORG/RED/BLU = mob PIs;
                                       # SP1/SP2 = the spell-flash PIs
var bottle_x := 0
var bottle_y := 0
var bottle_full := false               # Bottle_spr: SPR1 -> SPR2 at FILL6
var liquid_level := 0                  # BottleLiquid_level (0..6)
var blood_x := 0
var blood_yt := 0
var blood_yb := 0
var blood_yb_max := 0
var blood_h := 2
var _body_layer: CanvasItem = null
var _fx_layer: CanvasItem = null
var _tk_repositioned := false          # DONE q2 one-shot (update.gml:226-237)


class Layer extends Node2D:
	var cb := Callable()
	func _draw() -> void:
		if cb.is_valid():
			cb.call(self)


static func _load_static() -> void:
	if _tk_tex.is_empty():
		for p in [TEX_TK_IDLE, TEX_TK_MOVE]:
			_tk_tex.append(load(p) if ResourceLoader.exists(p) else null)
	if _tri_tex == null and ResourceLoader.exists(TEX_TRIFORCE):
		_tri_tex = load(TEX_TRIFORCE)
	if _tri_mats.is_empty():
		for c in TRI_PULSE:
			var m := ShaderMaterial.new()
			m.shader = Palette.swap_shader()
			var from_arr := PackedColorArray([Color("#FF0000"), Color("#FFFFFF"),
				Color("#0000FF"), Color(0, 0, 0, 0), Color(0, 0, 0, 0),
				Color(0, 0, 0, 0), Color(0, 0, 0, 0), Color(0, 0, 0, 0)])
			var to_arr := PackedColorArray([Color(c), Color("#FCFCFC"),
				Color("#FCFCFC"), Color(0, 0, 0, 0), Color(0, 0, 0, 0),
				Color(0, 0, 0, 0), Color(0, 0, 0, 0), Color(0, 0, 0, 0)])
			m.set_shader_parameter("c_from", from_arr)
			m.set_shader_parameter("c_to", to_arr)
			_tri_mats.append(m)


## The GM PC-skin composite (draw_pc_skin — the cutscene draws the PC itself,
## Cutscene_ShadowBoss_2_draw.gml pattern), in the skin the player has chosen.
## As Player._draw: dst Rect2(-24,-16,64,64) at the body top-left, mirror pivot
## local x=8. `cells` = what pc_cells gives.
static func draw_pc_pose(ci: CanvasItem, px: int, py: int, cells: Array[Vector2i], flip: bool) -> void:
	var skin := pc_skin()
	if skin == null:
		return
	if flip:
		ci.draw_set_transform(Vector2(px + 16, py), 0.0, Vector2(-1, 1))
	else:
		ci.draw_set_transform(Vector2(px, py), 0.0, Vector2.ONE)
	var dst := Rect2(-24, -16, 64, 64)
	for c in cells:
		ci.draw_texture_rect_region(skin, dst, Rect2(c * 64, Vector2i(64, 64)))
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


static func pc_skin() -> Texture2D:
	return load(Player.SKIN_ATLAS) if PCSkins.current == 0 else PCSkins.texture()


## The cells (column, row) of his picture, back to front: shield, body, sword; in the costume
## no shield, body row 3 and the head over it (draw_pc_skin.gml), and only its five poses
## (PC_udp.gml:10-14, the rest crouches: column 1). `head` -1 = no costume.
static func pc_cells(col: int, with_items: int, head := -1) -> Array[Vector2i]:
	var rows := PCSkins.rows_for(with_items)
	if head < 0:
		return [Vector2i(col, rows[0]), Vector2i(col, rows[1]), Vector2i(col, rows[2])]
	if col > 4:
		col = 1
	return [Vector2i(col, 3), Vector2i(5 + head * 5 + col, 3), Vector2i(col, rows[2])]


## The PC of a cutscene, standing still in skin column `col`. The cucco has his own pictures
## (PC_udp_cucco.gml): body 1, legs 1, and wing 2 while he holds something up (:36-47).
## drawY = y + DRAW_YOFF: 1, the cucco 0 (PC_update_1a.gml:12, :97).
static func draw_pc(ci: CanvasItem, pc: Player, col: int) -> void:
	if not pc.is_cucco:
		draw_pc_pose(ci, pc.xl, pc.yt + 1, pc_cells(col, Player.items,
			pc.disguise_head_idx if pc.disguise_enabled else -1), pc.x_scale < 0)
		return
	Player._ck_load()
	ci.draw_set_transform(Vector2(pc.xl + 8, pc.cy()), 0.0, Vector2(-1 if pc.x_scale < 0 else 1, 1))
	ci.draw_texture(Player._ck_body[0], Vector2(-16, -8))
	ci.draw_texture(Player._ck_legs[0], Vector2(-16, -8))
	ci.draw_rect(Rect2(2, -5, 1, 1), Color.BLACK)
	ci.draw_texture(Player._ck_wing[1 if col in [12, 13] else 0], Vector2(-8, -8))
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


static func tri_mat(frames: int) -> Material:
	_load_static()
	if _tri_mats.is_empty():
		return null
	return _tri_mats[(frames >> 2) & 3]


## Hologram-body materials (#205 S1). "GREY" = the POST_BATTLE1 rewrite of the
## Boss_PI (PI_GUI4) slot: build_pal(C_GRY1, C_GRY4, C_BLK1, C_BLK1) =
## [#BCBCBC, #3E3E3E, #010101, #010101] (update.gml:39-45). PUR/ORG/RED/BLU =
## the mob palettes (dungeon set here — _PalcG_36). Y M K C are -2 in all of
## these: they take the colours of W R B G (build_pal.gml:77-106).
static func holo_mat(kind: String) -> ShaderMaterial:
	if _holo_mats.has(kind):
		return _holo_mats[kind]
	var pal: Array = []
	if kind == "GREY":
		pal = ["#BCBCBC", "#3E3E3E", "#010101", "#010101"]
	elif kind == "SP1" or kind == "SP2":            # dg_PI_SEQ row 4, columns 1 / 2
		for c in Player.palette_colors(21 if kind == "SP1" else 22, false).slice(0, 4):
			pal.append("#" + c.to_html(false))
	else:
		pal = Palette.mob_colors(kind, GameObj.dungeon_scene)
	if pal.size() < 4:
		return null
	var to_arr := PackedColorArray()
	for i in 8:
		to_arr.append(Color(str(pal[i & 3])))
	var m := Player.make_palette_material()
	m.set_shader_parameter("c_to", to_arr)
	_holo_mats[kind] = m
	return m


static func _load_bottle_tex() -> void:
	if not _bottle_tex.is_empty():
		return
	for pair in [["empty", TEX_BOTTLE_EMPTY], ["full", TEX_BOTTLE_FULL],
			["liq", TEX_BOTTLE_LIQ]]:
		var p: String = pair[1]
		_bottle_tex[pair[0]] = Palette.baked_mob_texture(p, "RED") \
			if ResourceLoader.exists(p) else null


func setup(main_node: Node) -> void:
	mn = main_node
	player = mn.player
	_load_static()
	z_index = 51
	_pc_layer = _add_layer(50, _draw_pc)
	_tk_layer = _add_layer(49, _draw_tk)
	_tri_layer = _add_layer(51, _draw_tri)
	if SaveGame.quest_num >= 2:        # the q2 reveal/bottle layers (#205 S1)
		_load_bottle_tex()
		_body_layer = _add_layer(50, _draw_body)
		_fx_layer = _add_layer(51, _draw_fx)
	# already-defeated re-entry: ARENA_X = g.rm_w_ = 512
	# (Cutscene_ShadowBoss_1_init.gml:22-33 spawns SB2 at DONE; DONE quest-1
	# loops back to WALK_PC, update.gml:218-225).
	if SaveGame.has_quest(defeat_key()):
		sub_state = Sub.DONE


## `if (!ARENA_X) with (BOSS_OBJ) ARENA_X = arena_x` (update.gml:5-11) — the
## boss spawns after this node in the populate pass, so adopt lazily.
## (Tree-guarded: headless probes drive the node off-tree; the authored
## `_Arena_x200` = 512 default holds there.)
var _arena_bound := false
func _bind_arena() -> void:
	if _arena_bound or not is_inside_tree():
		return
	for b in get_tree().get_nodes_in_group("boss"):
		if b is BossShadowLonk and "director" in b:
			arena_x = int(b.director.arena_x)
			_arena_bound = true


func _add_layer(z: int, cb: Callable) -> CanvasItem:
	var l := Layer.new()
	l.z_index = z
	l.cb = cb
	add_child(l)
	return l


func _ground_scan(px: int, from_y: int) -> int:
	if mn == null or mn.world == null:
		return from_y
	var y := from_y & ~7
	var limit: int = (mn.world.h << 3)
	while y < limit and mn.world.solid_at(px, y) == 0:
		y += 8
	return y


func tick(_player: Player) -> void:
	if mn == null or player == null:
		return
	_bind_arena()
	_tk_shown = [tk_visible, tk_move_frame, tk_cx, tk_cy]
	counter = GameObj.gcounter1
	if GameObj.timer_b == 20 and tb1 > 0:   # it wrapped this frame (update_game_timers.gml:1-8)
		tb1 -= 1
	if timer > 0:
		timer -= 1
	if flash_t > 0:
		flash_t -= 1
	if sub_state != Sub.BATTLE1 and sub_state != Sub.DONE and not _again:
		mn.cutscene_active = true        # g.cutscene = 1 (re-asserted per frame)
		mn.cutscene_cam_x = float(arena_x)  # view stays boss-locked (quest 1
		# never clears view_lock_boss — Cutscene_ShadowBoss_1_update.gml:63-66;
		# QUEST 2 releases it at HOLD_BOTTLE's end, update.gml:455-458)
	if SaveGame.quest_num >= 2:
		# update.gml:12-17: q2 zeroes the reveal draw flags EVERY frame before
		# the switch — the live state re-asserts what it wants drawn.
		boss_can = false
		bottle_can = false
		blood_can = false

	match sub_state:
		Sub.BATTLE1:
			# Cutscene_ShadowBoss_update_1a: poll the defeated key
			if SaveGame.has_quest(defeat_key()):
				GameAudio.play("_Cast_Spell", self)
				mn.stop_music()              # audio_stop_sound(mus_rm_inst)
				mn.screen_flash(47)          # Flash_Pal/Bgr/SpellFlash_PC = 47
				player.spell_flash_timer = 47
				flash_t = 47
				timer = 63
				mn.cutscene_active = true
				sub_state = Sub.POST_BATTLE1
		Sub.POST_BATTLE1:
			if flash_t == 1:
				# change_pal(p.pal_rm_def) (:41): the room's colours come back
				if is_inside_tree():
					for c in get_tree().get_nodes_in_group("enemies"):
						if c is CutsceneShadowBoss1:
							c.end_blackout()
				# BackgroundColor_scene = C_BLK1 (:44; boss-row grey rewrite
				# skipped — no quest-1 consumer, header note)
				if "backdrop_color" in mn:
					# route through the scene-colour override too, so any later
					# flash restores INTO the black (GM BackgroundColor_scene)
					if "backdrop_override" in mn:
						mn.backdrop_override = "#010101"
						mn.backdrop_override_room = "_PalcG_36"
					mn.backdrop_color = Color("#010101")
					RenderingServer.set_default_clear_color(mn.backdrop_color)
			if timer > 0:
				return
			if player.ogr == 0:              # !global.pc.ogr (grounded)
				if player.live:
					player.solid_clip_correction(0)   # (:54)
				player.hspd = 0
				player.pc_lock = true        # g.pc_lock = 16777215
				mn.quest_timer_state = 2     # QuestTimer_state = 2 (:58)
				timer = 128
				sub_state = Sub.WALK_PC
		Sub.WALK_PC:
			if timer > 0:
				# force IDLE unless crouched (:67-71)
				if player.behavior != Player.Behavior.CROUCH:
					player.behavior = Player.Behavior.IDLE
				return
			# quest 2 walks 16 left of centre; the TK mirrors across it
			# (update.gml:73-79 _TARGET_X, :94-100 _X)
			var walk_x := arena_x - (16 if SaveGame.quest_num >= 2 else 0)
			var pc_cx := player.xl + (Player.WW >> 1)
			# :82-85: he walks it himself in the next frames, faster by 1/16 px a frame up to 1 px
			player.pc_lock = true
			player.walk_to_active = true
			player.walk_to_x = walk_x
			player.walk_to_hspd_max = 16
			if pc_cx != walk_x:
				return
			# arrived (:86-110)
			player.walk_to_active = false
			player.hspd = 0
			player.behavior = Player.Behavior.IDLE
			player.x_scale = 1               # xScale = 1
			ground_y = _ground_scan(arena_x, player.yt + player.hh() - 8)
			_hide_tk_npc()
			if SaveGame.quest_num >= 2:
				tk_cx = arena_x + (arena_x - pc_cx)   # mirrored (:94-97)
			else:
				tk_cx = arena_x + 24         # _X = pc.x + 24 (quest 1, :100)
			tk_cy = ground_y - 8             # GROUND_Y - hh_ (placement 16x16)
			timer = 212 + GameObj.timer_b    # :107, 0 to 20 more
			sub_state = Sub.REVEAL_TK
		Sub.REVEAL_TK:
			# (:112-133) window [3,129]: blink in, then solid + tri overhead
			tk_visible = false
			tk_tri_overhead = false
			tk_move_frame = (tk_counter & 24) == 0   # her udp has the last word on SPR_IDLE
			if timer >= 3 and timer <= 129:
				if timer < 67 or (counter & 1) == 1:
					tk_visible = true
					if timer < 67 and SaveGame.quest_num == 1:
						tk_tri_overhead = true   # tri_can_draw = 2 (q1, :123)
			if timer >= 3:
				return
			# (:134-173). Quest 1: flash 64 + _GameClear -> the Triforce hold.
			# QUEST 2 (#205 S1): flashes ZEROED, `_Cast_Spell`, the dark-link
			# body/bottle anchors set, timer 64 -> FILL1 (:158-173).
			if SaveGame.quest_num == 1:
				mn.screen_flash(64)
				player.spell_flash_timer = 64
				flash_t = 64
				tb1 = 21     # g.timer_b1 = 21 — decrements once per 21f
				             # timer_b wrap => the hold lasts ~441 frames
				GameAudio.play("_GameClear", self)   # jingle: stops music, plays
				sub_state = Sub.HOLD_TRIFORCE
			else:
				var pc_cy := player.cy()             # pc.y (centre)
				boss_x = arena_x                     # (:160-164)
				boss_y = pc_cy - 16 - 8
				boss_target_y = boss_y - 32          # Boss_Raise_DIST
				boss_vspd = 0
				bottle_x = boss_x
				bottle_y = pc_cy - 22
				player.spell_flash_timer = 0         # all flashes zeroed (:165-169)
				mn.screen_flash(0)
				mn.spell_ready_flash = 0
				flash_t = 0
				GameAudio.play("_Cast_Spell", self)
				timer = 64
				sub_state = Sub.FILL1
		Sub.HOLD_TRIFORCE:
			# quest-1-only since #205 S1 (quest 2 branches to FILL1 instead)
			player.x_scale = 1
			player.pc_lock = true
			player.visible = false
			pc_col = 13                      # behavior_HOLD_ITEM4 (PC_init:60)
			tri_over_pc = true
			tk_visible = true
			tk_counter = (tk_counter + 1) & 255
			tk_move_frame = (tk_counter & 24) == 0   # NPC_A_udp.gml:4-9
			_arm_stat_restore()                      # (:190-199)
			if tb1 > 0:
				return
			_force_mid_exit()

		# ---- QUEST-2 dark-link reveal + bottle grant (#205 S1) --------------
		Sub.FILL1:
			# (:239-287) the body rises out of the floor as a grey hologram
			player.pc_lock = true
			var risen := boss_target_y + (32 - (32 >> 2))    # first 1/4 risen
			boss_can = boss_y <= risen or (counter & 1) == 1
			if timer > 0:
				# spell-flash cycle while the cast rings: _IDX = (timer>>1)&3
				# -> 0: Boss_PI else dg_PI_SEQ[4][_IDX] = SP1/SP2/SP1
				var idx := (timer >> 1) & 3
				boss_pal = ["GREY", "SP1", "SP2", "SP1"][idx]
			else:
				# purple flicker, T=8 halved past 1/4-from-target (:263-276)
				var t_flick := 8
				if boss_y < boss_target_y + (32 >> 2):
					t_flick = t_flick >> 1
				if (counter & t_flick) != 0 and (counter & (t_flick >> 1)) != 0:
					boss_pal = "PUR"
				else:
					boss_pal = "GREY"
			if (counter & 15) == 0:
				boss_y -= 1
			if boss_y <= boss_target_y:
				boss_y = boss_target_y
				timer = 32
				sub_state = Sub.FILL2
		Sub.FILL2:
			# (:288-308) bottle appears; purple flicker T=4; then _StrikeEnemy
			player.pc_lock = true
			boss_can = true
			bottle_can = true
			if (counter & 4) != 0 and (counter & 2) != 0:
				boss_pal = "PUR"
			else:
				boss_pal = "GREY"
			if timer > 0:
				return
			GameAudio.play("_StrikeEnemy", self)
			timer = 48
			sub_state = Sub.FILL3
		Sub.FILL3:
			# (:309-342) mob-palette strobe, then the blood column arms
			player.pc_lock = true
			boss_can = true
			bottle_can = true
			if timer > 0:
				boss_pal = ["GREY", "ORG", "RED", "BLU"][(timer >> 1) & 3]
				return
			boss_pal = "GREY"
			blood_x = boss_x
			blood_yt = boss_y
			blood_h = 2
			blood_yb = blood_yt + blood_h
			blood_yb_max = bottle_y + 7
			sub_state = Sub.FILL4
		Sub.FILL4:
			# (:343-373) the blood column pours down into the bottle
			player.pc_lock = true
			blood_can = true
			boss_can = true
			bottle_can = true
			if (counter & 2) != 0 and (counter & 1) != 0:
				boss_pal = "PUR"
			else:
				boss_pal = "GREY"
			if (counter & 7) == 0:
				blood_yb = mini(blood_yb + 2, blood_yb_max)
			if blood_yb >= blood_yb_max:
				blood_yb = blood_yb_max
				liquid_level += 1
				SaveGame.set_quest("_Bottle01_State")   # the blood state (:369)
				sub_state = Sub.FILL5
			blood_h = blood_yb - blood_yt
		Sub.FILL5:
			# (:374-392) the bottle fills band by band
			player.pc_lock = true
			blood_can = true
			boss_can = true
			bottle_can = true
			if (counter & 15) == 0:
				liquid_level += 1
			if liquid_level >= 6:
				timer = 32
				sub_state = Sub.FILL6
		Sub.FILL6:
			# (:393-406) the blood blinks out; the bottle corks
			player.pc_lock = true
			blood_can = (counter & 1) == 0
			boss_can = true
			bottle_can = true
			if timer > 0:
				return
			blood_can = false
			liquid_level = 0
			bottle_full = true               # Bottle_spr = Bottle_SPR2
			sub_state = Sub.FILL7
		Sub.FILL7:
			# (:407-435) the body falls away; the bottle jumps to Link's hands
			player.pc_lock = true
			boss_can = true
			bottle_can = true
			if (counter & 7) == 0:
				boss_vspd = mini(boss_vspd + 1, 7)
			boss_y += boss_vspd
			if boss_y >= GmView.yb() + 48:
				boss_can = false
				bottle_x = player.xl + (Player.WW >> 1)
				bottle_y = player.cy() - 23
				player.visible = false
				pc_col = 12                  # behavior_HOLD_ITEM2 (PC_init:62)
				mn.stop_music()
				GameAudio.play("_GetItem01", self)
				timer = 192
				sub_state = Sub.HOLD_BOTTLE
		Sub.HOLD_BOTTLE:
			# (:436-460) Link holds the bottle; then the room is RELEASED —
			# quest 2 has NO forced exit (GameEnd is Ganon3's, DEFERRED:1395)
			bottle_can = true
			player.pc_lock = true
			if timer > 0:
				return
			_arm_stat_restore()                      # (:442-451)
			player.visible = true
			pc_col = -1
			player.behavior = Player.Behavior.IDLE
			player.pc_lock = false           # g.pc_lock = 0 (:453)
			player.hspd = 0
			mn.cutscene_active = false       # g.cutscene = 0 (:455)
			mn.cutscene_cam_x = -1.0         # view_lock_boss released (:457-458)
			sub_state = Sub.DONE

		Sub.DONE:
			if SaveGame.quest_num >= 2:
				# (:226-237) the keeper re-seats once at (ARENA_X+16, ground)
				if not _tk_repositioned:
					_tk_repositioned = true
					_hide_tk_npc()   # already-defeated re-entry: our layer owns her
					tk_cx = arena_x + 16
					tk_cy = _ground_scan(arena_x + 16, ground_y - 32) - 8
					tk_visible = true
				return
			# quest-1 re-entry replay (:218-225): exit_leave == -4 -> WALK_PC and nothing
			# else: no wait, no g.cutscene, the view goes with Link, the clock runs on
			_again = true
			sub_state = Sub.WALK_PC
	# (:462-483) quest-2 keeper block: visible through the bottle scene,
	# animating until HOLD_BOTTLE freezes the counter at 24.
	if SaveGame.quest_num >= 2 and sub_state > Sub.REVEAL_TK:
		tk_visible = true
		if sub_state < Sub.HOLD_BOTTLE:
			tk_counter = (tk_counter + 1) & 255
		else:
			tk_counter = 24
		tk_move_frame = (tk_counter & 24) == 0
	_redraw()


## Each step a stat is not full. Player.update_stat_restore() does the refill.
func _arm_stat_restore() -> void:
	if Player.hp != Player.HP_MAX:
		Player.restore_timer_hp = maxi(255, Player.HP_MAX)
	if Player.mp != Player.MP_MAX:
		Player.restore_timer_mp = maxi(255, Player.MP_MAX)


func _hide_tk_npc() -> void:
	if _tk_npc != null and is_instance_valid(_tk_npc):
		_tk_npc.visible = false
		return
	if not is_inside_tree():
		return
	for e in get_tree().get_nodes_in_group("enemies"):
		if e is NPC:
			_tk_npc = e
			tk_counter = e.counter
			e.visible = false


## (:200-216) force the room's mid exit ((exitNum & 240) == EXIT_DIR_MID 0):
## goto is the authored `_WestA_0000` (rm_data_init_Palc_G.gml:1411).
func _force_mid_exit() -> void:
	sub_state = Sub.DONE
	var exits: Array = mn.spawn_db.get("rooms", {}).get("_PalcG_36", {}) \
		.get("exits", [])
	for e in exits:
		if (int(e.get("num", -1)) & 0xF0) == 0x00 and int(e.get("num", -1)) >= 0:
			mn.game_end_state = 1            # g.game_end_state = 1 (:211)
			mn.quest_timer_state = 0         # QuestTimer_state = 0 (:212)
			player.visible = true            # the next room owns the PC draw
			# GM keeps pc_lock through the transition; GameEnd_1A re-asserts
			mn._travel(e)                    # g.exit_leave forced door
			return


func _redraw() -> void:
	if _pc_layer != null:
		_pc_layer.material = player.material
		_pc_layer.queue_redraw()
	if _body_layer != null:
		_body_layer.material = holo_mat(boss_pal)          # Boss_pi
		_body_layer.queue_redraw()
	if _fx_layer != null:
		_fx_layer.queue_redraw()
	if _tk_layer != null:
		if _tk_layer.material == null:
			_tk_layer.material = Palette.mob_material("ORG", GameObj.dungeon_scene)
		_tk_layer.queue_redraw()
	if _tri_layer != null:
		_tri_layer.material = tri_mat(counter)   # (g.counter1 >> 2) & 3
		_tri_layer.queue_redraw()
	queue_redraw()


func _draw_pc(ci: CanvasItem) -> void:
	if pc_col < 0 or player == null or player.visible:
		return
	draw_pc(ci, player, pc_col)


## NPC_A palette = PIa = PI_MOB_ORG (GameObjectData_Create.gml:744); art
## 16x16 origin (8,8) centred on the 16x16 placement body (prop1 sprite 531).
func _draw_tk(ci: CanvasItem) -> void:
	if _tk_shown.is_empty() or not _tk_shown[0] or _tk_tex.is_empty():
		return
	var t: Texture2D = _tk_tex[1] if _tk_shown[1] else _tk_tex[0]
	var at := Vector2(_tk_shown[2], _tk_shown[3])
	if t == null:
		return
	# xScale = sign(x < pc.x): the keeper faces the PC (NPC_A_udp.gml:3)
	var pc_cx := (player.xl + (Player.WW >> 1)) if player != null else arena_x
	var flip := at.x >= pc_cx
	if flip:                                       # NPC_init1.gml: DRAW_YOFF 1
		ci.draw_set_transform(at + Vector2(8, -7), 0.0, Vector2(-1, 1))
		ci.draw_texture(t, Vector2.ZERO)
		ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	else:
		ci.draw_texture(t, at - Vector2(8, 7))


func _draw_tri(ci: CanvasItem) -> void:
	if _tri_tex == null:
		return
	if tk_tri_overhead:
		# tri_can_draw = 2: (drawX + 2*xScale, drawY - hh) (NPC_A_udp.gml:14-17)
		var pc_cx := (player.xl + (Player.WW >> 1)) if player != null else arena_x
		var xs := -1 if tk_cx > pc_cx else 1
		ci.draw_texture(_tri_tex, Vector2(tk_cx + 2 * xs - 8, tk_cy + 1 - 16 - 8))
	if tri_over_pc and player != null:
		# HOLD: draw_sprite_(479, 0, pc.drawX, pc.drawY - hh_ - 8)
		# (Cutscene_ShadowBoss_2_draw.gml:5), pc.drawY = pc.y + DRAW_YOFF (1, the cucco 0)
		var cx := player.xl + (Player.WW >> 1)
		var cy := player.cy() + int(not player.is_cucco) - (player.hh() >> 1) - 8
		ci.draw_texture(_tri_tex, Vector2(cx - 8, cy - 8))


## Quest-2 dark-link hologram body (draw.gml:10-13): draw_pc_skin at
## (Boss_x + 4, Boss_y) in behavior_DAMAGE — skin col 10 (PC_init dm_skins),
## xScale 1, no costume, the first shield and the first sword whatever Link owns.
## draw_pc_skin's x,y = the body CENTRE -> pose top-left
## (Boss_x + 4 - 8, Boss_y - 16). Palette = the layer material (_redraw).
func _draw_body(ci: CanvasItem) -> void:
	if not boss_can:
		return
	draw_pc_pose(ci, boss_x + 4 - 8, boss_y - 16, pc_cells(10, 0), false)


## Quest-2 blood / bottle-liquid / bottle (draw.gml:14-28, GM order kept).
func _draw_fx(ci: CanvasItem) -> void:
	if blood_can:
		# two 1px columns of C_RED3 (spr_1x1_WHT stretched — draw:16-17)
		ci.draw_rect(Rect2(blood_x - 1, blood_yt, 1, maxi(blood_h - 1, 0)),
			BLOOD_COLOR)
		ci.draw_rect(Rect2(blood_x, blood_yt, 1, blood_h), BLOOD_COLOR)
	if liquid_level > 0:
		# draw_sprite_part(515, 0, 0, 16-(lvl+1), 8, lvl,
		#   Bottle_x-4, Bottle_y+8-(lvl+1)) under pal_swap PI_MOB_RED (:20-23)
		var lt: Texture2D = _bottle_tex.get("liq")
		if lt != null:
			ci.draw_texture_rect_region(lt,
				Rect2(bottle_x - 4, bottle_y + 8 - (liquid_level + 1),
					8, liquid_level),
				Rect2(0, 16 - (liquid_level + 1), 8, liquid_level))
	if bottle_can:
		# draw_sprite_(Bottle_spr, 0, Bottle_x, Bottle_y): 8x16 origin (4,8)
		var bt: Texture2D = _bottle_tex.get("full" if bottle_full else "empty")
		if bt != null:
			ci.draw_texture(bt, Vector2(bottle_x - 4, bottle_y - 8))

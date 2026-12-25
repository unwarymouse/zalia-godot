class_name ZeldaNPC
extends Node2D
## Princess Zelda (obj 150) — the sleeping princess of the opening room
## (`_WestA_00`) and the GameEnd rooms. Port of Zelda_init2/update/udp/draw.
## She is scenery with poses: SLEP (lying, sword-clankable), WAKE (sits up,
## GameEnd_1A part 5), TALK1/KISS (GameEnd_1B), IDLE/POSE (ver 2 — the AWAKE
## quest-2 North-Castle princess, live since task #198). W8 GameEnd wave;
## plan = notes/unported_mechanics/W8_GAMEEND_PLAN.md §3 + QUEST2_PLAN.md.
##
## GM anchors: x,y is the CENTRE of the body. Ver 1 keeps the 32x32 of her
## placement sprite (411, GameObjectData_Create.gml:763; GameObject_create.gml
## :44-46), ver 2 gets 16x32 (533, Zelda_init2.gml:41). The 32x32 pose art
## (origin 16,16) is centred on it. Port keeps xl/yt (top-left, data-spawn anchor).

## Zelda_init2.gml:19-26 — sub_state enum (1-based `_a = 1`).
enum Sub { IDLE = 1, SLEP = 2, WAKE = 3, TALK1 = 4, TALK2 = 5, KISS = 6 }

const WW := 16                    # ver 2; see ww()
const HH := 32

## Zelda_init2.gml:11-15 — SPR_SLEP 406 / SPR_WAKE 407 / SPR_TALK 408 /
## SPR_POSE1 410 (names via meta/sprites_order.txt). Literal res:// paths so
## extract_sprites.py's reference scanner ships the frames.
const TEX_SLEP := "res://assets/enemies/spr_Zelda_Asleep_1a_0.png"
const TEX_WAKE := "res://assets/enemies/spr_Zelda_Awake_1a_0.png"
const TEX_TALK := "res://assets/enemies/spr_Zelda_Talk_1a_0.png"
const TEX_POSE := "res://assets/enemies/spr_Zelda_Pose_3a_0.png"

static var _tex := {}

var ver := 1
var sub_state: int = Sub.SLEP     # Zelda_init2.gml:26
var x_scale := 1                  # xScale (init2:18 = 1)
var xl := 0
var yt := 0
var _clank_latch := false         # GM cs & 32: bounced on the last step
## Ver 2 (awake, quest 2) talks like an NPC (Zelda_update.gml:1-32): page "02" and the
## bottle she caught, until Link has it (BOTTLE_QUEST); then page "01", or her hint.
const BOTTLE_QUEST := "_Zelda_Dialogue_State_Quest02"      # Zelda_DATAKEY1
var pages := {}                   # dialogue 0Z_01_; empty = she does not talk
var _talking := false             # is_talking
# Zelda_udp.gml with GO_udp_1
var udp_sub: int = Sub.SLEP
var udp_xs := 1                   # xScale
var waking := false               # woken after her own step (g_Step.gml:162): it shows on the next
var _bottle: Array = []           # Item_OBJ, Item_VER, scene, spawn row, Item_ITEM_ID; [] = nothing to give
var _bottle_place: Array = []     # scene and spawn row, kept after she gave it
var _bottle_bit := 0              # f.items bit of Item_ITEM_ID; 0 = undefined
var _caught := false
var rm_w_ := 0                    # g.rm_w_, the room's middle


static func _load_tex() -> void:
	if _tex.is_empty():
		for pair in [[Sub.SLEP, TEX_SLEP], [Sub.WAKE, TEX_WAKE],
				[Sub.TALK1, TEX_TALK], [Sub.TALK2, TEX_TALK],
				[Sub.KISS, TEX_TALK], [Sub.IDLE, TEX_POSE]]:
			var p: String = pair[1]
			_tex[pair[0]] = load(p) if ResourceLoader.exists(p) else null


## `in_gameend_room` = current room is GameEnd1B_RM_NAME (`_WestA_3B`).
## Zelda_init2.gml:2-9: outside that room, ver 1 lives only in quest 1 and
## ver 2 only in quest >= 2 (main's dispatch routes the same gate; this
## guard keeps directly-made nodes honest). Ver 2 boots IDLE = the POSE1
## awake art (init2:38-40); main seats her + moves the PC (init2:41-48).
## `pal_mat` = the scene's PI_BGR3 material (GO_init_palidx(PI_BGR3), :16).
func setup(in_gameend_room: bool, pal_mat: Material) -> void:
	_load_tex()
	if not in_gameend_room:
		if (ver == 1 and SaveGame.quest_num >= 2) \
				or (ver == 2 and SaveGame.quest_num == 1):
			queue_free()
			return
	if ver == 2:
		sub_state = Sub.IDLE       # SPR_POSE1 (Zelda_init2.gml:38-40)
	udp()
	material = pal_mat
	z_index = 48                   # NPC band (main.gd npc.z_index precedent)


func place_px(px: int, py: int) -> void:
	xl = px
	yt = py
	position = Vector2(xl, yt)


func ww() -> int:
	return WW if ver == 2 else 32


## GM set_xy writes the CENTRE.
func set_center(cx: int, cy: int) -> void:
	place_px(cx - (ww() >> 1), cy - (HH >> 1))


func body_rect() -> Rect2:
	return Rect2(xl, yt, ww(), HH)


## update_body_hb_1a: row 45 asleep, 20 awake (GameObjectData_Create.gml:765-766).
func _body_box() -> Rect2:
	var r: Array = CombatData.body_hb(int(CombatData.obj("Zelda", ver).get("body_hb", 0)))
	return Rect2(xl + int(r[0]), yt + int(r[1]), int(r[2]), int(r[3]))


## The awake princess talks like any townsperson (Zelda_update.gml:23-31): her body box,
## row 20, against Link's (GOB_body_collide_pc_body_1a.gml).
func in_talk_range(player: Player) -> bool:
	if ver != 2 or pages.is_empty() or player == null:
		return false
	return _body_box().intersects(player.body_box()) \
		and GmView.ocs_h2(GmView.ocs(xl + (WW >> 1), yt + (HH >> 1), WW, HH)) \
		and not (GmView.ocs(player.xl + (Player.WW >> 1), player.cy(),
			Player.WW, player.hh()) & 4)


func talk(player: Player) -> void:
	_talking = true
	if player != null:                      # NPC_activate_dialogue.gml:5-10
		player.attack_phase = 0
		player.behavior = Player.Behavior.IDLE
	var text := page_text()
	if page() == "01" and RandoData.zelda_hint_active():    # update_Dialogue.gml:200-206
		RandoData.record_hint_found("_Zelda_Hint", text)
	# talk is ver-2 only (in_talk_range) -> "Zelda02_Type" = TYPE_ZLDA2
	# (DialogueWindow_Create.gml:70; update_Dialogue.gml:16-29, :434-437)
	get_tree().call_group("dialogue_ui", "open_text", text,
		str(pages.get(page() + "_skip", "CLOSE")), DialogueBox.ZLDA2)


## dialogue_ver (Zelda_update.gml:22-24).
static func page() -> String:
	return "01" if SaveGame.has_quest(BOTTLE_QUEST) else "02"


func page_text() -> String:
	if page() == "01" and RandoData.zelda_hint_active():
		return str(RandoData.rd("_Zelda_Hint_Dialogue", ""))
	return str(pages.get(page(), ""))


## NPC_catch_item.gml: the bottle in the room vanishes into her.
func _catch_bottle() -> void:
	for it in get_parent().get_children():
		if it is ItemPickup and not it.is_queued_for_deletion():
			var ip := it as ItemPickup
			if not ip.collected:
				_bottle = [ip.obj_name, ip.ver, ip.scene_key, ip.spawn_i, ip.rando_item_id]
				_bottle_place = [ip.scene_key, ip.spawn_i]
				_bottle_bit = int(ItemPickup.registry().get(ip.obj_name, {}).get("bit", 0))
				ip.remove_from_group("enemies")
				ip.hide()
				ip.queue_free()
			return


## NPC_update_3.gml at Link's x, y (Zelda_update.gml:27): the centre of a hold item goes
## there, else (a shuffled item) its top left, in front of her.
func _give_bottle(player: Player) -> void:
	var it := ItemPickup.make(_bottle[0], _bottle[1])
	it.scene_key = _bottle[2]
	it.spawn_i = _bottle[3]
	it.rando_item_id = _bottle[4]
	it.dropped = true
	DropFall.attach(it, player, 1)                         # vspd = 1
	var org := NPC.item_origin(_bottle[0])
	if int(ItemPickup.registry().get(_bottle[0], {}).get("hold", 0)) != 1:
		org = Vector2i.ZERO
		it.z_index = z_index
	it.place_px(player.xl + (Player.WW >> 1) - org.x, player.cy() - org.y)
	it.add_to_group("enemies")
	it.add_to_group("spawned")
	if GameObj.gm_slot_register(it, _bottle[0]):
		get_parent().add_child(it)
	else:
		it.free()
	GameAudio.play("_ItemDrop", self)
	_bottle = []


## Zelda_update.gml:4-27, before her talk.
func _tick_bottle(player: Player) -> void:
	if not _caught and get_parent() != null:
		_caught = true
		_catch_bottle()
	# item_acquired.gml: a key, doll, bag or piece the shuffle put here has no bit, it is taken
	if (_bottle_bit != 0 and Player.items & _bottle_bit) or (not _bottle_place.is_empty()
			and SaveGame.is_consumed(_bottle_place[0], _bottle_place[1])):
		SaveGame.set_quest(BOTTLE_QUEST)
	if page() == "02":                                      # Link stays in front of her
		player.xl = rm_w_ - absi(xl + (WW >> 1) - rm_w_) - (Player.WW >> 1)
		player.yt = yt + (HH >> 1) - (player.hh() >> 1)      # set_xy(pc, .., y): centre on centre
		player.position = Vector2(player.xl, player.yt)
	if _talking and not _bottle.is_empty() and (not DialogueBox.is_open or NPC.box_closing(self)):
		_give_bottle(player)


func tick(player: Player) -> void:
	if ver == 2 and not pages.is_empty() and player != null:
		_tick_bottle(player)
	if _talking and DialogueBox.is_open and player != null:
		x_scale = 1 if xl < player.xl else -1        # NPC_update_1.gml:9-10
		player.x_scale = -x_scale
		udp()
		queue_redraw()
		return
	_talking = false
	udp()
	# ver 2 re-faces the PC every 64 frames, after update_EF11 (Zelda_update.gml:26-29).
	if ver == 2 and player != null and (GameObj.gcounter1 & 63) == 0:
		x_scale = -1 if player.xl + (Player.WW >> 1) < xl + (WW >> 1) else 1
	if ver == 2 and GameInput.attack_pressed and player != null and player.ogr == 0 \
			and player.entry_walk == 0 and player.hold_item_timer == 0 \
			and not DialogueBox.is_open and in_talk_range(player):
		talk(player)
	# Zelda_update.gml:41-52: a down stab bounces off the sleeper's body box (row 45). The
	# cs & 32 latch holds for one step only: its `else` clears it even while the blade stays.
	if sub_state == Sub.SLEP and player != null:
		var sw := player.sword_hitbox()
		var hit: bool = sw.size.x > 0 and (player.attack_bits() & 4) != 0 \
			and sw.intersects(_body_box())
		_clank_latch = hit and not _clank_latch
		if _clank_latch:
			player.pogo_bounce()   # PC_set_bounce (:46)
	queue_redraw()


## Zelda_udp.gml: awake she has the talking picture while she talks.
func udp() -> void:
	udp_sub = Sub.SLEP if waking else sub_state
	waking = false
	if udp_sub == Sub.IDLE and _talking:
		udp_sub = Sub.TALK2
	udp_xs = 1 if udp_sub == Sub.SLEP or udp_sub == Sub.WAKE else x_scale


func _draw() -> void:
	var t: Texture2D = _tex.get(udp_sub)
	if t == null:
		return
	# draw_yoff: TALK1/KISS poses sit 1px lower (Zelda_udp.gml:25-35).
	var yoff := 1 if (udp_sub == Sub.TALK1 or udp_sub == Sub.KISS) else 0
	# the art (origin 16,16) stands on the body's centre and is mirrored around it
	draw_set_transform(Vector2(ww() >> 1, 0), 0.0, Vector2(udp_xs, 1))
	draw_texture_rect(t, Rect2(-16, yoff, 32, 32), false)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

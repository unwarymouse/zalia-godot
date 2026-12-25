class_name NpcMerchant
extends RefCounted
## The two offering NPCs, driven from their NPC node (npc.gd delegates talk /
## tick / draw here). Both open their offer as a gui_state_DIALOGUE3 yes/no
## box (DialogueBox.open_choice) and read DialogueBox.cursor_option once it
## has closed.
##
## NPC_D (obj 149, the map merchant) — NPC_D_init2.gml + NPC_D_update.gml:
##   _TownA_88 ver 1 sells ItmK9 (MAP2, Product1_COST 5000), _TownA_89 ver 2
##   ItmK8 (MAP1, 2000); rando overrides `_Map2_Cost` / `_Map1_Cost`. The
##   item lies behind a LoDoA ver 3 the merchant builds at init while unpaid
##   (init2:65-71). IDLE1 -> OFFER -> (YES + xp >= cost) UNLOCK -> IDLE2 /
##   (YES, short) LOWP -> IDLE1 / (NO) IDLE1 with the declined count + 1.
##   Paying: xpDrain += cost, dm_quests `_Merchant<NN>01_Paid` = 1, the door
##   opens (LoDoA counter = -1) and the PC stays locked until it is gone.
##   Declining 8+ times halves the price (page E, Product1_COST2); the
##   `>= 16` page-F branch sits behind the `>= 8` test and never runs (GM
##   order, NPC_D_update.gml:21-30).
##
## NPC_B (obj 147, the game host) — NPC_B_init/update/update_1/draw/end:
##   ver 1 (_TownA_90): COST 60, the MiniGameA gallery (minigame_a.gd) at
##   (504, yt); three prizes on the shelf (prize 1 = the room's own item in
##   columns 5..10 — the heart container — else a new ItmF0 ver 3; prize 2/3
##   ItmF0 ver 2/1). Perfect -> prize 1, within 2 -> 2, within 4 -> 3, else
##   page D. A prize clears its six shelf solids (tile_change_1a(176, ..,
##   0,0, 0): depth 176 = BG04, which this room does not have, so only the
##   solid grid changes) and the item falls.
##   ver 3 (_TownA_91): COST 80, the climb: 3600-frame timer (shown at
##   (272, viewYT + 64), depth -264), seven Bloobies appear with a poof,
##   reaching (xr >= 392, yb <= 128) on the ground ends it with prize 1 =
##   the item at the top; the timer running out kills the Bloobies.
##   ver 2 is authored nowhere (the beam gallery, COST 0, StatRestore hp).

enum DSt { IDLE1 = 1, IDLE2, OFFER, LOWP, UNLOCK }          # NPC_D_init2.gml:37-42
enum BSt { IDLE = 1, OFFER, LOWP, UNLOCK, WALK_PC, PRE_GAME1, PRE_GAME2, GAME,
	POST_GAME1, POST_GAME2, POST_GAME3, POST_GAME4, RESULT, DONE }  # NPC_B_init.gml:3-17

## Merchant_NUM: data_spawn.gml:183-191 numbers every NPC_D row in data
## order; the only two are rm_data_init_Town_A.gml:1335 (room $88) and :1343
## (room $89). NPC_D_init2.gml:46-56 re-finds the number by room name.
const MERCHANT_NUM := {"_TownA_88": 1, "_TownA_89": 2}
const LODOA_CLM := 37                 # NPC_D_init2.gml:67
const LODOA_ROW_OFF := 22             # NPC_D_init2.gml:68 (rm_row0 + 22)
const BARGAIN_MIN := 20               # NPC_D_init2.gml:30 _val

const GAME_COST := {1: 60, 2: 0, 3: 80}   # NPC_B_init.gml:98, 111-112, 122
const MINIGAME_X := 512               # NPC_B_init.gml:56 / :106
const MINIGAME3_X := 288              # NPC_B_init.gml:125 (ver 3, unread)
const PRIZE_AREA_CLMS := 6            # NPC_B_init.gml:30
const PRIZE_AREAS_PAD := 5            # NPC_B_init.gml:31
const PRIZE_1_CLM := 5                # NPC_B_init.gml:35
const PRIZE_ROW_OFF := 8              # NPC_B_init.gml:60 (rm_row0 + 8)
const SHELF_ROW_OFF := 10             # NPC_B_update.gml:287 ((rm_rows - 32) + 10)
const GOAL_XL := 392                  # NPC_B_init.gml:126
const GOAL_YB := 128                  # NPC_B_init.gml:127
const MINIGAME_DUR1 := 3600           # NPC_B_init.gml:24 / :128
const TIMER_X := 272                  # NPC_B_draw.gml:17
const TIMER_Y_OFF := 64               # NPC_B_draw.gml:17
const TIMER_DEPTH := -264             # NPC_B_draw.gml:9
const PRIZE3_V5_XY := Vector2i(440, 112)   # NPC_B_init.gml:120
## NPC_B_update.gml:163: 7 Blooby spots, 4 hex chars each = row, column.
const BLOOBY_POSITIONS := "6F2C5E2C4D253C282C24232C1527"
## Placement widths (data_go_prop1 _Placement_spr -> sprite_get_width):
## ItmF0 529 spr_Placement_08x16 (GameObjectData_Create.gml:646), ItmB0 531
## spr_Placement_16x16 (:596); NPC_B_init.gml:75-97 defaults to 529.
const PLACEMENT_W := {"ItmF0": 8, "ItmB0": 16}
const C_YLW4 := Color("#402C00")      # p_init.gml:87 C_YLW4 = 11328 (R lo byte)

var npc: NPC
var kind := ""                        # "NPC_D" / "NPC_B"
var ver := 1
var sub_state := 0
var timer := 0                        # the GOB `timer` (pump decrements it first)
var dialogue_ver := "A"
## The last box this NPC asked for (text after the price glue, DIALOGUE3 or
## not) and how many it has asked for: what the window was handed, readable
## by the --talk soak log and the probes (a -s probe has no live tree).
var open_count := 0
var last_text := ""
var last_choice := false
var _ready := false                   # init2 work done on the first in-tree tick

# NPC_D
var cost := 10                        # Product1_COST
var cost2 := 5
var cost3 := 2
var cur_cost := 10                    # Product1_cost
var merchant_num := 0
var paid_key := ""
var declined_key := ""
var door: LockedDoor = null              # the GOB2 sweep has removed the dead door

# NPC_B
var game_cost := 0                    # COST
var minigame_inst: MiniGameA = null
var prize_num := 0
var minigame_timer := 0               # Minigame_timer
var timer_can_draw := false           # Minigame_display_timer_can_draw
var points_prize := [0, 0, 0]         # POINTS_PRIZE_1..3
var _snd_left := 0                    # SND_GAME_* frames still sounding
var _timer_hud: Node2D = null
var bloobies: Array = []


func _init(owner_npc: NPC) -> void:
	npc = owner_npc
	kind = npc.obj_name
	ver = npc.ver
	if kind == "NPC_D":
		sub_state = DSt.IDLE1
		cost = NPC.shop_cost(ver)                    # init2:13-28
		cost2 = maxi(BARGAIN_MIN, cost >> 1)          # init2:31
		cost3 = maxi(BARGAIN_MIN >> 1, cost2 >> 1)    # init2:32
		cur_cost = cost
	else:
		sub_state = BSt.IDLE
		game_cost = int(GAME_COST.get(ver, 0))
		match ver:
			1:
				points_prize = [0, 2, maxi(4, 4)]     # init:57-59 (max(P1+4, P2+2))
			2:
				points_prize = [0, 4, 0]              # init:107-108


func mn() -> Node:
	return npc.get_parent()


func room_row0() -> int:
	return npc.solid_h - 32                           # g_Room_Start.gml:333


## NPC_update_2 only runs in the idle states (NPC_D_update.gml:6-9,
## NPC_B_update.gml:5-8).
func can_talk() -> bool:
	if kind == "NPC_D":
		return sub_state == DSt.IDLE1 or sub_state == DSt.IDLE2
	return sub_state == BSt.IDLE or sub_state == BSt.DONE


## NPC_update_2 -> NPC_activate_dialogue, then the same NPC update's switch
## (the IDLE arm) in that step. Returns after opening the box.
func on_talk() -> void:
	if kind == "NPC_D":
		_d_talk()
	else:
		_b_talk()


# =========================================================================
# NPC_D
# =========================================================================

func _d_init() -> void:
	var rm := str(mn().get("current_room")) if mn() != null else ""
	merchant_num = int(MERCHANT_NUM.get(rm, 0))
	var dk := "_Merchant" + _hex2(merchant_num)       # init2:57
	declined_key = dk + "_OfferDeclined"              # init2:58
	paid_key = dk + "01" + "_Paid"                    # init2:59
	if _quest_val(paid_key) > 0:
		timer = 0
		sub_state = DSt.IDLE2                         # init2:60-64
		return
	# init2:67-71: GameObject_create((37 << 3) + 4, (rm_row0 + 22) << 3, 198, 3)
	var d := LockedDoor.new()
	d.ver = 3
	d.solid = npc.solid
	d.solid_w = npc.solid_w
	d.solid_h = npc.solid_h
	d.scene_key = npc.scene_key
	d.spawn_i = -1                                    # no dk_spawn: nothing persists
	d.add_to_group("enemies")
	d.add_to_group("spawned")
	_add_before_npc(d)
	d.place_px((LODOA_CLM << 3) + 4, (room_row0() + LODOA_ROW_OFF) << 3)
	GameObj.gm_slot_register(d, "LoDoA")
	d.z_index = RenderLayers.GOB2
	door = d


func _d_talk() -> void:
	_activate()                                       # NPC_activate_dialogue
	if sub_state == DSt.IDLE1 and timer == 0:
		# IDLE1 (NPC_D_update.gml:13-69): price + page for this offer
		var declined := _quest_val(declined_key + "_Count")
		if declined >= 8:
			dialogue_ver = "E"
			cur_cost = cost2
		elif declined >= 16:
			dialogue_ver = "F"                        # unreachable (GM order)
			cur_cost = cost3
		elif SaveGame.setting("_Randomize_Item_Locations"):
			dialogue_ver = "D"
			cur_cost = cost
		else:
			dialogue_ver = "A"
			cur_cost = cost
		if _quest_val(paid_key) == 0:
			# :43-58 restore the pristine page (dk + ver + ver backup,
			# init_data_dialogue.gml:1268-1301) and insert the price at "-P"
			var txt := NPC._insert_cost(_page(dialogue_ver), cur_cost)
			_open(txt, dialogue_ver, true)            # gui_state_DIALOGUE3 (:59)
			timer = 0
			sub_state = DSt.OFFER
			return
		timer = 0
		sub_state = DSt.IDLE2
	_open(_page(_d_pick_ver()), _d_pick_ver(), false)


## update_Dialogue_1a.gml:206-212: the source's own ver, C -> G under the
## item rando.
func _d_pick_ver() -> String:
	if dialogue_ver == "C" and SaveGame.setting("_Randomize_Item_Locations"):
		return "G"
	return dialogue_ver


func _d_tick(player: Player) -> void:
	match sub_state:
		DSt.IDLE1:
			if timer > 0:
				return
		DSt.OFFER:                                    # :70-108
			if timer > 0 or DialogueBox.is_open:
				return
			if DialogueBox.cursor_option == GameInput.L:
				if Player.xp >= cur_cost:
					Player.xp_drain += cur_cost        # :83
					if player != null:
						player.pc_lock = true          # :84
					SaveGame.quests[paid_key] = 1      # :85
					_signal_doors()                    # :86-89 with (LoDoA) counter = -1
					timer = 0
					sub_state = DSt.UNLOCK
				else:
					dialogue_ver = "B"                 # :96 (after the activate)
					_activate()
					_open(_page("B"), "B", false)
					timer = 0
					sub_state = DSt.LOWP
			else:
				var k := declined_key + "_Count"
				SaveGame.quests[k] = _quest_val(k) + 1  # :103
				if player != null:
					player.pc_lock = false             # :104
				timer = 0
				sub_state = DSt.IDLE1
		DSt.LOWP:                                     # :109-122
			if timer > 0:
				return
			dialogue_ver = "B"
			if DialogueBox.is_open:
				return
			if player != null:
				player.pc_lock = false
			timer = 0
			sub_state = DSt.IDLE1
		DSt.UNLOCK:                                   # :123-135
			if timer > 0:
				return
			if _door_exists():
				return
			if player != null:
				player.pc_lock = false
			timer = 0
			sub_state = DSt.IDLE2
		DSt.IDLE2:                                    # :136-142
			if timer > 0:
				return
			dialogue_ver = "C"


## `with (LoDoA) counter = -1`: every live LockedDoor in the room. Each door
## acts on it at its own next update (LockedDoor_update.gml:91-96); a door at state 0 no longer updates.
func _signal_doors() -> void:
	for d in mn().get_children():
		if d is LockedDoor and not (d as LockedDoor).opened \
				and not d.is_queued_for_deletion():
			(d as LockedDoor).counter = -1


## instance_exists(LoDoA): a door at state 0 (LockedDoor_update.gml:3-31,
## counter 18) stops updating (GameObjectB_step.gml:1-4) but lives until the
## GO manager's dl_gob2 tail trim at the END of a g.counter1 & 3 == 0 pump
## (update_GameObjectMgr.gml:79-110). The merchant's door is appended after
## the NPC at init2 (GameObject_create.gml:101-116; the room's Item spawns
## first, go_spawn_priorities pass 1), so it IS the tail the trim removes.
## This NPC steps before that trim, so it still sees the door that step.
## (_TownA_91, the NPC_B ver-3 room, has no LoDoA at all:
## rm_data_init_Town_A.gml:1352-1361.)
func _door_exists() -> bool:
	for d in mn().get_children():
		if not (d is LockedDoor) or d.is_queued_for_deletion():
			continue
		var ld := d as LockedDoor
		if not ld.opened:
			return true
		if ld.has_meta("_gm_swept"):
			continue
		if (GameObj.gcounter1 & 3) == 0:
			ld.set_meta("_gm_swept", true)
		return true
	return false


# =========================================================================
# NPC_B
# =========================================================================

func _b_init() -> void:
	if ver == 1:
		var yy := (room_row0() + PRIZE_ROW_OFF) << 3          # init:60
		var x1 := PRIZE_1_CLM << 3
		var w1 := PRIZE_AREA_CLMS << 3
		var prize1: ItemPickup = null
		var p1_obj := "ItmF0"
		var p1_ver := 3                                       # init:63-64
		for c in mn().get_children():                         # with (Item) (:65-74)
			if c is ItemPickup and not (c as ItemPickup).collected \
					and not c.is_queued_for_deletion():
				var it := c as ItemPickup
				var xc := int(it.position.x) + (_placement_w(it.obj_name) >> 1)
				if xc >= x1 and xc < x1 + w1:              # wINw(xc, 1, _x, _w)
					prize1 = it
					p1_obj = it.obj_name
					p1_ver = it.ver
					break
		var px := _prize_x(1, p1_obj)
		if prize1 != null:
			prize1.place_px(px, yy)                            # set_xlyt (:80)
		else:
			_make_item(p1_obj, p1_ver, px, yy)                  # :84
		_make_item("ItmF0", 2, _prize_x(2, "ItmF0"), yy)        # :86-91
		_make_item("ItmF0", 1, _prize_x(3, "ItmF0"), yy)        # :92-97
		_b_palette()
	elif ver == 3:
		# :118-121 the top prize only when the room has no item left
		var any_item := false
		for c in mn().get_children():
			if c is ItemPickup and not (c as ItemPickup).collected \
					and not c.is_queued_for_deletion():
				any_item = true
				break
		if not any_item:
			_make_item("ItmF0", 5, PRIZE3_V5_XY.x, PRIZE3_V5_XY.y)
		_b_palette()


## NPC_B_init.gml:99-100 / :133-134: palidx colours B and K -> C_YLW4. The
## port's palette material carries the W/R/B/G base slots; B is slot 2 (K is
## not one of the base colours the NPC art uses in the 4-slot model).
func _b_palette() -> void:
	var m := npc.material as ShaderMaterial
	if m == null:
		push_warning("NPC_B palette: no palette material on %s" % npc.name)
		return
	var from_v = m.get_shader_parameter("c_from")
	var to_v = m.get_shader_parameter("c_to")
	# c_from null: the colours the shader begins with (a person in RED)
	if from_v != null and not (from_v is PackedColorArray) or not (to_v is PackedColorArray) \
			or (to_v as PackedColorArray).size() <= 2:
		push_warning("NPC_B palette: material on %s has no c_from/c_to slots (types %d/%d)"
			% [npc.name, typeof(from_v), typeof(to_v)])
		return
	# a private copy: the slot arrays are re-set explicitly (a duplicate()
	# only carries shader params the renderer has listed)
	var nm := m.duplicate() as ShaderMaterial
	var to_arr := (to_v as PackedColorArray).duplicate()
	to_arr[2] = C_YLW4
	if from_v != null:
		nm.set_shader_parameter("c_from", from_v)
	nm.set_shader_parameter("c_to", to_arr)
	npc.material = nm


## Prize-area x: ((CLM << 3) + ((PRIZE_AREA_CLMS << 3) >> 1)) - (w >> 1).
func _prize_x(n: int, obj: String) -> int:
	var clm := PRIZE_1_CLM + (PRIZE_AREA_CLMS + PRIZE_AREAS_PAD) * (n - 1)
	return ((clm << 3) + ((PRIZE_AREA_CLMS << 3) >> 1)) - (_placement_w(obj) >> 1)


static func _placement_w(obj: String) -> int:
	return int(PLACEMENT_W.get(obj, 8))


func _make_item(obj: String, v: int, px: int, py: int) -> ItemPickup:
	var it := ItemPickup.make(obj, v)
	it.spawn_i = -1                                  # GameObject_create without dk_spawn
	it.add_to_group("enemies")
	it.add_to_group("spawned")
	it.place_px(px, py)
	DropFall.attach(it, npc)                         # Item_update_vertical
	_add_before_npc(it)
	if it.z_index == RenderLayers.UNSET:
		it.z_index = RenderLayers.GOB
	return it


func _b_talk() -> void:
	_activate()
	if sub_state == BSt.IDLE and timer == 0:
		# IDLE (:26-40): dialogue_ver A, then the offer as DIALOGUE3;
		# update_Dialogue.gml:207-212 glues COST in front of page A
		prize_num = 0
		dialogue_ver = "A"
		minigame_timer = 0
		timer_can_draw = false
		_open(str(game_cost) + _page("A"), "A", true)
		sub_state = BSt.OFFER
		return
	_open(_page(dialogue_ver), dialogue_ver, false)  # DONE: page E


func _b_tick(player: Player) -> void:
	if ver == 3 and minigame_timer > 0:              # :10-23
		minigame_timer -= 1
		if minigame_timer == 0:
			_kill_bloobies(player)
	match sub_state:
		BSt.IDLE:                                     # :26-40
			if timer > 0:
				return
			prize_num = 0
			dialogue_ver = "A"
			minigame_timer = 0
			timer_can_draw = false
		BSt.OFFER:                                    # :41-99
			if timer > 0 or DialogueBox.is_open:
				return
			timer_can_draw = false
			if DialogueBox.cursor_option == GameInput.L:
				if Player.xp >= game_cost:
					Player.xp_drain += game_cost       # :55
					if ver == 3:
						if (Player.spells_active & 8) and not (Player.cucco_skills & 1):
							# :58-70 the cucco (fairy) form ends, PC feet on our yb
							Player.spells_active &= ~8
							if player != null:
								player.spell_flash_timer = 32   # SpellFlash_DURATION1
								GameAudio.play("_Cast_Spell", npc)
								player.update_form()             # PC_update_1a
								player.yt = (npc.yt + NPC.HH) - Player.HH
								player.position = Vector2(player.xl, player.yt)
						_signal_doors()                     # :71-74 with (LoDoA) counter = -1
						timer = 0
						sub_state = BSt.UNLOCK
						return
					if ver == 2:
						Player.restore_timer_hp = maxi(255, Player.HP_MAX)   # :83
					minigame_inst = MiniGameA.new()        # :85
					minigame_inst.add_to_group("enemies")
					minigame_inst.add_to_group("spawned")
					mn().add_child(minigame_inst)
					minigame_inst.setup_at(mn(), ver, MINIGAME_X - 8, npc.yt)
					sub_state = BSt.GAME
				else:
					_activate()                        # :91 NPC_activate_dialogue
					dialogue_ver = "B"
					_open(_page("B"), "B", false)
					sub_state = BSt.LOWP
			else:
				sub_state = BSt.IDLE                   # :95-98
		BSt.LOWP:                                     # :100-113
			timer_can_draw = false
			dialogue_ver = "B"
			if timer > 0 or DialogueBox.is_open:
				return
			timer = 0
			sub_state = BSt.IDLE
		BSt.UNLOCK:                                   # :114-126
			timer_can_draw = false
			if timer > 0:
				return
			if _door_exists():                         # instance_exists(LoDoA)
				return
			timer = 0
			sub_state = BSt.WALK_PC
		BSt.WALK_PC:                                  # :127-139
			timer_can_draw = false
			if timer > 0:
				return
			if player != null and player.ogr != 0:
				return
			timer = 1
			sub_state = BSt.PRE_GAME1
		BSt.PRE_GAME1:                                # :140-155
			timer_can_draw = false
			if timer > 0:
				return
			minigame_timer = maxi(0, MINIGAME_DUR1 - 1)
			timer_can_draw = true
			GameAudio.play(MiniGameA.SND_GAME_START, npc)
			mn().stop_music()                         # audio_group_stop_all(1)
			_snd_left = MiniGameA.sound_frames(MiniGameA.SND_GAME_START)
			timer = _snd_left + 2
			sub_state = BSt.PRE_GAME2
		BSt.PRE_GAME2:                                # :156-184
			timer_can_draw = true
			if _snd_left > 0:
				_snd_left -= 1
			if timer > 0 and _snd_left > 0:
				return
			timer = 0
			_spawn_bloobies()
			GameAudio.play_file("snd_Z1_Step_1a.wav", 1.0, npc)  # Audio.SND_STEP_1A = snd_Z1_Step_1a (Audio_Create.gml:492, sound 163)
			GameAudio.play("_StrikeEnemy", npc)
			mn()._play_music(MiniGameA.MUS_GAME_THEME)  # MUS_GAME_ACTIVE loop
			timer = 0
			sub_state = BSt.GAME
		BSt.GAME:                                     # :185-225
			timer_can_draw = true
			if ver == 3:
				if player != null:
					player.pc_lock = false             # :189
				_b_update_1(player)                    # NPC_B_update_1
				return
			if minigame_inst != null and is_instance_valid(minigame_inst) \
					and minigame_inst.sub_state == MiniGameA.Sub.NPC1:
				var pts := minigame_inst.points
				var mx := minigame_inst.points_max
				if pts >= mx - int(points_prize[0]):
					prize_num = 1
				elif pts >= mx - int(points_prize[1]):
					prize_num = 2
				elif pts >= mx - int(points_prize[2]):
					prize_num = 3
				else:
					prize_num = 0
				dialogue_ver = "C" if prize_num else "D"
				_activate()
				_open(_page(dialogue_ver), dialogue_ver, false)
				timer = 0
				sub_state = BSt.RESULT
		BSt.POST_GAME1:                               # :226-238
			timer_can_draw = true
			if timer > 0:
				return
			GameAudio.play(MiniGameA.SND_GAME_DONE, npc)
			GameAudio.play("_StrikeEnemy", npc)
			mn().stop_music()
			# GM re-reads SND_GAME_START's length here (:235), not DONE's
			timer = MiniGameA.sound_frames(MiniGameA.SND_GAME_START) + 2
			_snd_left = MiniGameA.sound_frames(MiniGameA.SND_GAME_DONE)
			sub_state = BSt.POST_GAME2
		BSt.POST_GAME2:                               # :239-252
			timer_can_draw = true
			if _snd_left > 0:
				_snd_left -= 1
			if timer > 0 and _snd_left > 0:
				return
			if minigame_timer > 0:
				minigame_timer = 1                     # :246-249 (ends next step)
			timer = 16
			sub_state = BSt.POST_GAME3
		BSt.POST_GAME3:                               # :253-262
			timer_can_draw = minigame_timer != 0
			if timer > 0:
				return
			MiniGameA.resume_room_music(mn())         # can_play_mus_rm_body = 1
			timer = 0
			sub_state = BSt.POST_GAME4
		BSt.POST_GAME4:                               # :263-271
			timer_can_draw = minigame_timer > 0
			if timer > 0:
				return
			timer = 0
			sub_state = BSt.DONE
		BSt.RESULT:                                   # :272-304
			if timer > 0 or DialogueBox.is_open:
				return
			if prize_num:
				if ver == 1 or ver == 2:
					var sx := (PRIZE_1_CLM + (PRIZE_AREA_CLMS + PRIZE_AREAS_PAD) * (prize_num - 1)) << 3
					var sy := (room_row0() + SHELF_ROW_OFF) << 3
					for i in PRIZE_AREA_CLMS:
						_clear_solid(sx + (i << 3), sy)
					GameAudio.play("_BlockBreak", npc)
					GameAudio.play("_BridgeCrumble", npc)
				timer = 0
				sub_state = BSt.DONE
			else:
				timer = 0
				sub_state = BSt.IDLE
		BSt.DONE:                                     # :305-312
			timer_can_draw = minigame_timer > 0
			if timer > 0:
				return
			dialogue_ver = "E"


## NPC_B_update_1.gml: grounded at the goal -> prize 1; time out -> no prize.
func _b_update_1(player: Player) -> void:
	if player == null or player.ogr != 0:
		return
	if player.xl + Player.WW >= GOAL_XL and player.yt + player.hh() <= GOAL_YB:
		prize_num = 1
		timer = 0
		sub_state = BSt.POST_GAME1
		return
	if minigame_timer == 0:
		timer = 0
		sub_state = BSt.POST_GAME1


## NPC_B_update.gml:163-178: from the last entry down, GameObject_create
## (col << 3, row << 3, 223 Blooby, 1), hspd 0, plus a BossExplosion GOC at
## (xl + 4, yt) one depth in front (GO_depth_init(other.depth - 1)).
func _spawn_bloobies() -> void:
	var msz: Vector2i = Vector2i(npc.solid_w << 3, npc.solid_h << 3)
	var n := BLOOBY_POSITIONS.length() >> 2
	for i in range(n - 1, -1, -1):
		var yy := ("0x" + BLOOBY_POSITIONS.substr(i << 2, 2)).hex_to_int() << 3
		var xx := ("0x" + BLOOBY_POSITIONS.substr((i << 2) + 2, 2)).hex_to_int() << 3
		var bl := EnemyBumper.make(1, {}, msz.x, msz.y)
		bl.solid = npc.solid
		bl.solid_w = npc.solid_w
		bl.solid_h = npc.solid_h
		bl.add_to_group("enemies")
		bl.add_to_group("spawned")
		_add_before_npc(bl)
		bl.place_px(xx, yy)
		bl.hspd = 0                                    # :171
		if bl.z_index == RenderLayers.UNSET:
			bl.z_index = RenderLayers.GOB
		bloobies.append(bl)
		# GOC1_create(xl + 4, yt, 1, 249, 1, id): created mid-pump, the goc walk
		# gives it its first update this step (BossExplosion timer 15 -> 14)
		var pr := Projectile.make("bossexplosion", bl.xl + 4, bl.yt, 1, 0)
		pr.fb_timer = 14
		pr.add_to_group("enemies")
		pr.add_to_group("goc")
		pr.add_to_group("spawned")
		mn().add_child(pr)


## :17-20 with (Blooby) damage_gob(id, max(hp, 0), 0): every Blooby dies
## (hp - hp = 0 -> state_EXPLODE, _EnemyDeath, kill count).
func _kill_bloobies(player: Player) -> void:
	for c in mn().get_children():
		if c is EnemyBumper and not c.is_queued_for_deletion():
			var bl := c as EnemyBumper
			if bl.dstate != GameObj.DState.NORMAL:
				continue
			if bl.damage_gob(maxi(bl.cur_hp, 0), null, bl.xl + (bl.ww >> 1)):
				bl.die_start()
	bloobies.clear()


## tile_change_1a(176, x, y, 0, 0, 0) (NPC_B_update.gml:291): solid := 0; the
## art delete finds no depth-176 (BG04) tile in this room, so no art changes.
func _clear_solid(px: int, py: int) -> void:
	var w = mn().get("world")
	if w != null and w.has_method("set_solid_cell"):
		w.set_solid_cell(px >> 3, py >> 3, false)
		return
	var cx := px >> 3
	var cy := py >> 3
	if cx >= 0 and cy >= 0 and cx < npc.solid_w and cy < npc.solid_h:
		npc.solid[cy * npc.solid_w + cx] = 0


# =========================================================================
# shared
# =========================================================================

## One NPC step: the pump's `if (timer) timer--` first, then the init2 work
## on the first in-tree step, then the update's switch.
func tick(player: Player) -> void:
	if timer > 0:
		timer -= 1
	if not _ready:
		if mn() == null:
			return
		_ready = true
		if kind == "NPC_D":
			_d_init()
		else:
			_b_init()
	# NPC_D_update.gml:4-6 `if (!is_talking)` / NPC_B_update.gml:2-4
	# `if (!NPC_update_1())` (1 only while is_talking): Merchant_update_1
	if not npc._talking:
		_merchant_update_1(player)
	if kind == "NPC_D":
		_d_tick(player)
	else:
		_b_tick(player)
	_sync_timer_hud()


## Merchant_update_1.gml:2-5: every 64th g.counter1 the NPC turns to the PC
## (dir_to_pc.gml: xl < pc.xl -> 1, else -1).
func _merchant_update_1(player: Player) -> void:
	if (GameObj.gcounter1 & 63) == 0 and player != null:
		npc.facing = 1 if npc.xl < player.xl else -1


## NPC_activate_dialogue.gml: is_talking, talked_to_count++.
func _activate() -> void:
	npc._talking = true
	npc.talked_to_count += 1


func _open(txt: String, page: String, choice: bool) -> void:
	var skip := str(npc.pages.get(page + "_skip", "CLOSE"))
	open_count += 1
	last_text = txt
	last_choice = choice
	if not npc.is_inside_tree():
		return
	if choice:
		npc.get_tree().call_group("dialogue_ui", "open_choice", txt, skip)
	else:
		npc.get_tree().call_group("dialogue_ui", "open_text", txt, skip)


func _page(v: String) -> String:
	return str(npc.pages.get(v, DialogueBox.DIALOGUE_DEF))


## A node GM appends to dl_gob2 after this NPC is stepped BEFORE it (the
## dl_gob2 walk runs last-to-first, update_GameObjectMgr.gml:9-29): the port
## pump follows tree order, so the node goes in front of the NPC.
func _add_before_npc(node: Node) -> void:
	var p := mn()
	p.add_child(node)
	p.move_child(node, npc.get_index())


static func _quest_val(key: String) -> int:
	var v = SaveGame.quests.get(key, 0)
	if v is bool:
		return 1 if v else 0
	return int(v)


static func _hex2(v: int) -> String:
	return "%02X" % v


## NPC_B_draw.gml:7-18 — the 3-digit seconds at (272, viewYT + 64), depth
## -264: a child canvas item so the NPC body keeps its own layer.
func _sync_timer_hud() -> void:
	if kind != "NPC_B" or ver != 3:
		return
	if _timer_hud == null:
		_timer_hud = TimerHud.new()
		_timer_hud.host = self
		_timer_hud.z_as_relative = false
		var cur: Node = mn().get("current")
		var deeper := SpikeTrapD.z_for_gm_depth(cur, TIMER_DEPTH, RenderLayers.FLYER_FLOOR) \
			if cur != null else RenderLayers.FLYER_FLOOR
		_timer_hud.z_index = RenderLayers.z_for_gm_depth(TIMER_DEPTH, deeper)
		npc.add_child(_timer_hud)
	_timer_hud.queue_redraw()


## (Minigame_timer + 60) div 60 seconds, 0 once it ran out; zero-padded to 3.
func timer_text() -> String:
	var t := 0
	if minigame_timer > 0:
		t = (minigame_timer + 60) / 60
	var s := str(t)
	return "0".repeat(maxi(0, 3 - s.length())) + s


class TimerHud:
	extends Node2D
	var host: NpcMerchant = null

	func _draw() -> void:
		if host == null or not host.timer_can_draw:
			return
		var p := get_parent() as Node2D
		var ox := p.global_position.x if p != null else 0.0
		var oy := p.global_position.y if p != null else 0.0
		UIFont.draw(self, float(TIMER_X) - ox, float(GmView.yt + TIMER_Y_OFF) - oy,
			host.timer_text())

class_name ItemPickup
extends Node2D
## World item (Itm* objects from the spawn tables). Registry: data/items.json
## (object -> {type, sprite}).

static var _registry := {}
static var _tex_cache := {}

var obj_name := ""
var item_type := ""
var _tex: Texture2D
var collected := false
var own_place := false          # where the game's data put it (the sword on its pedestal)
var _greeted := false           # the fairy's greeting_played
var scene_key := ""
var spawn_i := -1
var guard_room := ""            # Hard: held as long as the guard of this room lives (ItemGuard)
## GM instance `ver` (GameObject_create.gml:24 `ver = _VERSION`): the ONE
## version source for every versioned payout -- PBag xp (dl_XP by ItmF0<ver>,
## GameObjectData_Create.gml:652-661) and the jar restore
## (get_jar_restore_dur(ver), Item_update_1.gml:169) -- and for
## update_kill_count's is_ver cap. Authored rows pass their spawn `ver`, kill
## drops their drop_item_ver. Default 1 = NPC_catch_item.gml:3's Item_VER
## default (every GM create site passes an explicit version).
var ver := 1
## IS_DROP (GameObjectB_step.gml:83, :68, :96): set ONLY on kill / boss
## drops; update_kill_count's live-drop cap counts `state && IS_DROP` items.
var is_drop := false
## Instance xp (dl_XP by the ItmF0 version row); 0 for every other item.
var xp := 0
## state_DROP after a PBag is taken (Item_update_1.gml:185-186 +
## Item_update.gml:37-39). The instance stays live (GM `state` nonzero: it
## keeps its dl_gob2 slot and still counts in update_kill_count's live-drop
## scan) until the timer runs out and state_DROP_step pays `xp`.
var rising := false
## GM `timer` (Item_update_1.gml:185 = XP_RISE_DURATION + 2), decremented by
## the update_GameObjectMgr.gml:20-23 pump BEFORE the step script.
var drop_timer := 0
## GM stun_timer. While it runs the sword does not take the item (Item_update.gml:30) and it
## blinks. Only the jar out of a stabbed statue has one (SpawnByStab_update.gml:125).
var stun_timer := 0
var _can_draw_self := true      # state_DROP_step.gml:3 clears it
var udp_at := Vector2.INF       # drawX / drawY: update_EF11 comes before the step's fall
var _xp_can_draw := false       # state_DROP_step.gml:8, rise frames only
static var _xp_digits: Array = []   # spr_Rising_XP_text_0..9

const Z := RenderLayers.GOB2 - 1    # Item_init.gml:3 GO_depth_init(-15): just behind the -16 ones
const XP_RISE_DURATION := 32    # g_Create.gml:1925
const RISING_XP_SPR_W := 4      # init_data_xp.gml:53 sprite_get_width(digit 0)


static func known(obj: String) -> bool:
	_load_registry()
	return _registry.has(obj)


## Read access for the hint recorder's item_acquired (RandoData) and the
## FileSelect start-items bit lookup.
static func registry() -> Dictionary:
	_load_registry()
	return _registry


static func _load_registry() -> void:
	if _registry.is_empty():
		var f := ModFiles.open("res://data/items.json")
		if f != null:
			_registry = JSON.parse_string(f.get_as_text())


static func picture(sprite: String) -> Texture2D:
	if not _tex_cache.has(sprite):
		_tex_cache[sprite] = load("res://assets/items/%s_0.png" % sprite)
	return _tex_cache[sprite]


static func make(obj: String, version := 1) -> ItemPickup:
	_load_registry()
	var it := ItemPickup.new()
	it.obj_name = obj
	it.ver = version
	it.z_index = Z
	var e: Dictionary = _registry.get(obj, {})
	it.item_type = str(e.get("type", "_UNKNOWN"))
	var spr = e.get("sprite")
	if spr != null:
		it._tex = picture(spr)
	# Instance xp (data_go_prop2 XP index -> dl_XP): only ItmF0 rows carry a
	# nonzero index (GameObjectData_Create.gml:652-661); state_DROP_step
	# draws and pays it.
	if it.item_type == "_PBAG":
		it.xp = pbag_xp(version)
	it.apply_item_palette()
	return it


## Per-object/version palette (data_go_prop2 arg 1, GameObjectData_Create.gml
## :69-72 PIa ORG / PIb RED / PIc BLU / PId PUR): ItmF0 every ver PIa
## (:648-661), ItmE0 ver 1/4 PIb, ver 2/3 PIc (:641-644), ItmD0 PIa (:637).
## combat.json `pal` is that column per OBJ+VER (extract_combat.py). ItmG0 has PIi
## = PI_PC1 (:77, :662-665): Link's first tunic whatever he wears, in the colours of the
## chosen skin. Items are lit in a dark room too (GO_pal_qual_lit.gml).
func apply_item_palette() -> void:
	if item_type == "_1UP":
		_doll_of = [PCSkins.current, RandoData.pc_palette]
		var to := Array(Player.palette_colors(0, false)).slice(0, 4)
		if to.size() == 4:
			material = Palette.wrbg_material(to)
		return
	if item_type == "_HEART":                      # Item_init_2.gml:9-13
		Palette.change_room_mob("RED", Palette.MOB_RED2)
	var pal := str(CombatData.obj(obj_name, ver).get("pal", ""))
	if pal in ["ORG", "RED", "BLU", "PUR"]:
		var m := Palette.mob_material(pal, GameObj.dungeon_scene)
		if m != null:
			material = m


var _doll_of := []              # skin and shuffled tunics the doll's colours were made of


## OptionsMenu_Main_update.gml:248-249 change_pal: a new skin shows at once, the game standing still.
func _process(_delta: float) -> void:
	if _doll_of != [PCSkins.current, RandoData.pc_palette]:
		apply_item_palette()


## GameObject_create.gml:71-78, for every item, whoever makes it: one that Link does not hold
## up ends his costume.
func _ready() -> void:
	set_process(item_type == "_1UP")
	var host := get_parent()
	if "player" in host and host.player != null \
			and int(_registry.get(obj_name, {}).get("hold", 0)) == 0:
		host.player.disguise_enabled = false
	var digit := key_number()
	if digit != "":
		_number = Node2D.new()
		_number.draw.connect(func() -> void: UIFont.draw(_number, 0, 0, digit))
		add_child(_number)


## Item_draw.gml:43-49: with the keys shuffled, the palace of a key: the last digit but two of
## its ITEM_ID (`_KEY<palace><count>`, data_spawn.gml:88). A dropped key has no ITEM_ID.
func key_number() -> String:
	if item_type != "_KEY" or SaveGame.setting("_Randomize_Key_Locations") == 0:
		return ""
	if rando_item_id != "":
		return rando_item_id.substr(rando_item_id.length() - 3, 1)
	if spawn_i >= 0 and scene_key.begins_with("_Palc"):
		return str("ABCDEFGH".find(scene_key[5]) + 1)
	return ""


func place_px(px: int, py: int) -> void:
	position = Vector2(px, py)


## Item_init_2.gml, for an item of the room's data: the fairy hovers 16 px over the ground;
## what hangs in the air is heard dropping when it is in view; the falling key of palace 6
## hangs 40 px higher for the upgraded cucco.
func settle(sol: PackedInt32Array, w: int, h: int) -> void:
	var x := int(position.x) + 4
	var yt := int(position.y)
	if item_type == "_RFAIRY":
		position.y = GameObj.get_ground_y(sol, w, h, x, yt + 8, 1, yt + 16, 3) - 32
	elif item_type in ["_KEY", "_JAR", "_PBAG", "_1UP"]:
		var at := ((yt + 17) >> 3) * w + (x >> 3)
		if at >= 0 and at < sol.size() and sol[at] & 255 == 0 \
				and Rect2i(GmView.xl, GmView.yt, GmView.w, GmView.h).intersects(Rect2i(x - 4, yt, 8, 16)):
			GameAudio.play("_ItemDrop", self)
	# :19-22 FallingKey1_SpawnDatakey = _PalcF_13_PRIO02 (rm_data_init_Palc_F.gml:497-498),
	# the fifth row of the room
	if Player.cucco2_active and item_type == "_KEY" and scene_key == "_PalcF_13" and spawn_i == 5:
		position.y -= 40


## BodyHB (update_body_hb_1a.gml): 7x4 in the lower half of an 8x16 item.
func body_box() -> Rect2:
	var r: Array = CombatData.body_hb(int(CombatData.obj(obj_name, ver).get("body_hb", 3)))
	return Rect2(position.x + int(r[0]), position.y + int(r[1]), int(r[2]), int(r[3]))


## cs & 4 && !vspd: the fall is over.
func _at_rest() -> bool:
	var f := fall()
	return f == null or f.at_rest()


func fall() -> DropFall:
	for c in get_children():
		if c is DropFall:
			return c
	return null


# Identity metadata ONLY (kill-drop / NPC-given vs authored) — pinned by
# probe_palace's pol_/r2_ blocks. Physics does NOT read it.
var dropped := false

# The rando overlay's placed item id ("" outside the metamorphosis lane).
# GM keys are IDed `_KEY<dungeon><ordinal>` and credit THEIR OWN dungeon
# wherever picked up (get_key_count digs f.dm_keys by id) — key-sanity.
var rando_item_id := ""
var _number: Node2D             # key_number() over a key; its own node, as the GUI palette is not the key's

# Gravity lives in the DropFall child driver (Item_update_vertical
# byte physics, VERBATIM). GM applies it to EVERY item except "_RFAIRY" —
# drops AND authored spawns alike (Item_update.gml IDLE ->
# Item_update_vertical.gml:1-25); main.gd/_spawn_drop attach the driver.
# (SUPERSEDED, 2026-07-11: an earlier ruling here — "authored pickups keep
# their exact data position; gravity on placed items was a port invention",
# from playtest t7 R2-D11 — is overturned by the Item_update_vertical read;
# playtest R1 defect 6 was world PBags hanging mid-air.)


func tick(player: Player) -> void:
	if collected:
		return
	if rising:
		_drop_step()
		return
	if player == null:
		return
	# Item_update.gml:15 GOB_update_2 -> GOB_update_2.gml:2-7: an Item whose
	# yt >= cam_yb_max() + 24 (GOB_is_out_of_bounds_y.gml:1; cam_yb_max.gml
	# = cam_yt_max() + viewH()) gets state = 0. Item_update's IDLE arm still
	# runs the rest of THIS frame (collection test below); only the trailing
	# Item_update_vertical is moot -- the instance is dead from next frame.
	udp_at = position
	queue_redraw()
	var oob := int(position.y) >= GmView.cam_yt_max() + GmView.h + 24
	# GOB_update_2.gml:14-17: update_EF11 comes before the sword test, on screen only
	if stun_timer > 0 and not oob \
			and GmView.ocs_hv1(GmView.ocs(int(position.x) + 4, int(position.y) + 8, 8, 16)):
		stun_timer -= 1
		Palette.flash(self, Palette.flash_phase(stun_timer))
	if item_type == "_RFAIRY" and not _greeted:                     # Item_update.gml:8-12
		var o := GmView.ocs(int(position.x) + 4, int(position.y) + 8, 8, 16)
		if GmView.ocs_h3(o) and GmView.ocs_v3(o):
			_greeted = true
			GameAudio.play("_Fairy_Greeting", self)
	var me := body_box()
	# KEY/JAR/PBAG are collected by the SWORD, not touch (Item_update.gml:32: cs & 32, or
	# the graphic's point box once it lies still, GOB_body_collide_pc_sword.gml:10).
	var got: bool
	if item_type in ["_KEY", "_JAR", "_PBAG"]:
		var sw: Rect2 = player.sword_box()
		got = stun_timer == 0 and sw.size.x > 0 and me.intersects(sw)
		if not got and stun_timer == 0 and sw.size.x > 0 and (player.attack_bits() & 3) != 0 and player.ogr == 0 \
				and _at_rest():
			got = me.intersects(player.sword_box2() as Rect2)
	else:
		# Item_update.gml:16 hold items: `IS_HOLD_ITEM && cs & 16 &&
		# !global.pc.ogr && !global.pc.HoldItem_timer` -- body contact only
		# while the PC is grounded and not already holding an item.
		got = me.intersects(player.body_box()) \
				and player.ogr == 0 and player.hold_item_timer == 0
	if got and not ItemGuard.holds(guard_room):
		var is_pbag := item_type == "_PBAG"
		if is_pbag:
			# Item_update_1.gml:185-186 `timer = g.XP_RISE_DURATION + 2;
			# state = state_DROP` (Item_update.gml:37-39 repeats the state).
			# The bag is still drawn this frame (Item_udp set can_draw_self
			# inside GOB_update_2 before the test); XP is paid when the timer
			# runs out (state_DROP_step.gml:12-19), not here.
			rising = true
			drop_timer = XP_RISE_DURATION + 2
		else:
			collected = true
			pay_out()
		# Item_update_1.gml: its sound; the screen and Link flash for an item to keep, not for
		# a map, a doll or a piece of a container (:200-206). Item_update.gml:22-37: he holds
		# the hold items up.
		match item_type:
			"_KEY", "_JAR", "_PBAG":
				GameAudio.play("_StabItem", self)
				GameAudio.play("_StrikeEnemy", self)      # Item_update.gml:36
			"_MAP1", "_MAP2", "_1UP":
				GameAudio.play("_GetItem02", self)
			"_HEART", "_MAGIC":
				var n := Player.cont_pieces_hp if item_type == "_HEART" else Player.cont_pieces_mp
				GameAudio.play("_GetItem02" if n % Player.CONT_PIECE_PER else "_GetItem01", self)
			"_TRIFORCE", "_MELODY", "_SPELL":
				pass
			_:
				GameAudio.play("_GetItem01", self)
				player.spell_flash_timer = 32
				var mn: Node = get_tree().current_scene if is_inside_tree() else null
				if mn != null and mn.has_method("screen_flash"):
					mn.screen_flash()
		if int(_registry.get(obj_name, {}).get("hold", 0)) == 1:
			player.begin_hold_item(picture("spr_Item_Magic_container_1a")
				if item_type == "_MAGIC" else _tex, item_type)       # Item_update.gml:27-30
		if spawn_i >= 0:
			if item_type != "_JAR":
				SaveGame.mark_consumed(scene_key, spawn_i)
			elif ver == 1 or ver == 3:
				# Item_update_1.gml:170-176: f.dm_jars, which is not saved and is emptied where
				# the killed enemies come back (g_Room_Start.gml:435-438). A jar of another
				# version is there again at the next visit.
				var m := get_parent()
				if m != null and m.has_method("record_kill"):
					m.record_kill(spawn_i, 0, scene_key)
		if is_pbag:
			return
		hide()
		queue_free()
		return
	if oob:
		# GOB_update_2.gml:4-6 `state = 0` (Items are never GOB_despawn'd)
		collected = true
		hide()
		queue_free()
		return
	# Item_update.gml:47 Item_update_vertical -- the IDLE arm's tail, reached
	# only when the item was not taken this frame
	for c in get_children():
		if c is DropFall:
			(c as DropFall).tick_fall()


## Carried by the platform it lies on (update_go_xy_on_moving_platform).
func ride_step(on: GameObj, dx: int, dy: int) -> void:
	var f := fall()
	if f != null:
		f.ride_step(on, dx, dy)
		queue_redraw()                   # set_xy moves it, not its picture


## A taken PBag's state_DROP frames: the update_GameObjectMgr.gml:20-23 pump
## (`if (timer) timer--` before scr_step) then GameObjectB_step.gml:19-29 ->
## state_DROP_step.gml. With timer = 34 set on the take frame F:
##   F+1       timer 33: can_draw_self = 0 (bag gone), 33 > 32 -> no number
##   F+2..F+33 timer 32..1: xp_can_draw = xp, y -= g.counter1 & 1 (32 frames)
##   F+34      timer 0: f.xpPending += xp (state_DROP_step.gml:12-19; an Item
##             has no drop_item_obj), then GameObjectB_step.gml:92-100
##             GOB_despawn / state = 0.
func _drop_step() -> void:
	if drop_timer > 0:
		drop_timer -= 1
	_can_draw_self = false
	_xp_can_draw = false
	if drop_timer > 0:
		if drop_timer <= XP_RISE_DURATION:
			_xp_can_draw = xp != 0
			position.y -= GameObj.gcounter1 & 1
		queue_redraw()
		return
	if xp != 0:
		pay_out()
	collected = true
	rising = false
	hide()
	queue_free()


## Item_update_1.gml's per-ITEM_TYPE effect on collection (the world-state
## half; sounds / hold ceremony stay in tick). Versioned types read `ver`.
## _PBAG is the exception: its XP is the state_DROP_step payout, so tick
## calls this for a PBag only when the rise ends (_drop_step).
func pay_out() -> void:
	match item_type:
		"_KEY":
			# keys are per-dungeon (get_key_count); a rando key routes
			# its own id's dungeon digit (R6b key-sanity fix)
			var kd := -1
			if rando_item_id.begins_with("_KEY") \
					and rando_item_id.length() >= 8:
				kd = ("0x" + rando_item_id.substr(4, 2)).hex_to_int()
			Player.add_key(kd)
		"_PBAG":
			# state_DROP_step.gml:14-18: f.xpPending += xp; &= 65535;
			# xp = 0. xp = dl_XP[ItmF0<ver> XP index] (pbag_xp table) for the
			# instance ver -- authored rows and kill drops alike. Drained by
			# update_xp.
			Player.xp_pending = (Player.xp_pending + xp) & 65535
			xp = 0
		"_JAR":
			# Item_update_1.gml:169: StatRestore_timer_mp += get_jar_restore_dur
			# (ver) — a GRADUAL MP refill, by the instance ver (1/4 full,
			# 2/3 one container).
			Player.restore_timer_mp += jar_restore_dur(ver)
		"_HEART":
			# heart-container PIECE (spr_..Container_Piece_HP): +1 piece,
			# 3 pieces = +1 container (+32). Seed the gradual life refill
			# (Item_update_1:138 StatRestore_timer_hp = get_stat_max).
			Player.cont_pieces_hp = mini(Player.CONT_PIECE_MAX, Player.cont_pieces_hp + 1)
			Player.recompute_stat_max()
			Player.restore_timer_hp = Player.HP_MAX
		"_MAGIC":
			# magic-container PIECE: +1 piece, 3 = +1 container (+32 MP).
			Player.cont_pieces_mp = mini(Player.CONT_PIECE_MAX, Player.cont_pieces_mp + 1)
			Player.recompute_stat_max()
			Player.restore_timer_mp = Player.MP_MAX
		"_1UP":
			SaveGame.dolls += 1
			if HardMode.on():
				Player.restore_timer_hp = Player.HP_MAX
				Player.restore_timer_mp = Player.MP_MAX
				Player.xp_pending += HardMode.DOLL_XP
			else:
				Player.lives += 1
		_:
			# quest item: set its f.items bit
			var e: Dictionary = _registry.get(obj_name, {})
			if e.get("bit") != null:
				Player.items |= int(e.bit)
			if item_type == "_RFAIRY":                              # Item_update_1.gml:65
				Player.restore_timer_hp = Player.HP_MAX


## ItmF0 ("Bag_Points", obj 191) xp by version: data_go_prop2 rows
## GameObjectData_Create.gml:652-661 give the XP index (XPc2 16, XPd0 21,
## XPd1 22, XPd2 23, XPd3 24, XPe0 25, XPe1 26, XPe2 27, XPe4 29, XPf0 32 --
## :144-160), dl_XP[index] per init_data_xp.gml's list order
## (0..10,15,20,25,30,40,50,60,70,80,90,100,150,200,250,300,400,500,600,700,
## 800,900,1000,...): 16 -> 50, 21 -> 100, 22 -> 150, 23 -> 200, 24 -> 250,
## 25 -> 300, 26 -> 400, 27 -> 500, 29 -> 700, 32 -> 1000.
const PBAG_XP := {1: 50, 2: 100, 3: 150, 4: 200, 5: 250, 6: 300, 7: 400,
	8: 500, 9: 700, 10: 1000}


static func pbag_xp(version: int) -> int:
	if not PBAG_XP.has(version):
		push_error("ItemPickup.pbag_xp: no ItmF0 row for ver %d (GameObjectData_Create.gml:652-661)" % version)
		return 0
	return Balance.number(["bags", version - 1], int(PBAG_XP[version]), 0, 9999)


## get_jar_restore_dur.gml:1-17: ver 1/4 = cont_cnt_mp() containers, ver 2/3
## = 1 container, any other ver = 0 (the switch has no default arm);
## (count * 32) >> 1. cont_cnt_mp = pieces div CONT_PIECE_PER_MP
## (cont_cnt_mp.gml:1, f_init.gml:73).
static func jar_restore_dur(version: int) -> int:
	var cnt := 0
	if version == 1 or version == 4:
		cnt = Player.cont_pieces_mp / Player.CONT_PIECE_PER
	elif version == 2 or version == 3:
		cnt = 1
	else:
		return 0
	var own := Balance.number(["jars", version - 1], -1, 0, 9)
	if own >= 0:
		cnt = own if own > 0 else Player.cont_pieces_mp / Player.CONT_PIECE_PER
	return (cnt * 32) >> 1


## Containers overlay an animated liquid on the base bottle (Item_draw:5-42:
## ItmB1 magic -> sprites 502-504; the medicine is a plant, mod_MedicinePlantItem = 1;
## cadence = get_bottle_bubbling_frame: counter & 63 -> <21 / <42 / else).
const _LIQUID := {
	"_MAGIC": ["spr_Bottle_6a_Liquid_1a", "spr_Bottle_6a_Liquid_1b", "spr_Bottle_6a_Liquid_1c"],
}


## get_bottle_bubbling_frame.gml: g.counter0 & 63 -> < 21: 0, < 42: 1, else 2.
## counter0 (NOT counter1) keeps bubbling under pause / dialogue / the fall
## scene and freezes only on app pause (g_Step.gml:20-24).
static func bubbling_frame(counter0: int) -> int:
	var v := counter0 & 63
	if v < 21:
		return 0
	if v < 42:
		return 1
	return 2


## Visual only: these change with the global counters.
func _physics_process(_dt: float) -> void:
	if item_type in ["_MAGIC", "_HEART", "_RFAIRY"]:
		queue_redraw()


## Where its picture is drawn while it lies there: 1 px down, but for the bags (Item_init.gml:4,
## Item_init_2.gml:5-8); hold items and keys 1 up from that, the sword upside down (Item_udp.gml).
func _draw_yoff() -> int:
	match item_type:
		"_SWORD":
			return -3 if own_place else 2
		"_RFAIRY":
			return 1 + Player.fairy_yoff(3)
		"_KEY", "_PBAG":
			return 0
	return 1 - int(_registry.get(obj_name, {}).get("hold", 0))


## Item_udp.gml while he holds it up: a piece of a container is shown as the container it goes
## into, blinking between before and after for the first third of the time.
static func held_picture(type: String, timer: int, tex: Texture2D) -> Texture2D:
	var before := int(timer > 74 and timer & 4 != 0)                # can_blink_container_piece.gml
	match type:
		"_HEART":
			return picture("spr_Item_Heart_container_1"
				+ "abcd"[maxi(Player.cont_pieces_hp - 1, 0) % 3 + 1 - before])
		"_MAGIC":
			return picture("spr_Item_Magic_container_1"
				+ "abcd"[maxi(Player.cont_pieces_mp - 1, 0) % 3 + 1 - before])
		"_RFAIRY":
			return picture("spr_FairyA" if GameObj.gcounter1 & 4 else "spr_FairyB")
	return tex


func _draw() -> void:
	# GameObjectB_Draw: GameObject_draw (Item_draw, gated on can_draw_self,
	# Item_draw.gml:1-4) then GameObjectB_draw_1 -> GOB_draw_rising_xp.
	if _can_draw_self and not (ItemGuard.holds(guard_room) and GameObj.gcounter1 & 1):
		if item_type == "_HEART":
			_tex = picture("spr_ItemContainer_Piece_HP_1a" if GameObj.gcounter0 & 40 == 40
				else "spr_ItemContainer_Piece_HP_1b")
		elif item_type == "_RFAIRY":
			_tex = held_picture("_RFAIRY", 0, _tex)
		if _tex != null:
			var off := Vector2(0, _draw_yoff())
			if udp_at != Vector2.INF:
				off += udp_at - position
			if item_type == "_SWORD":
				draw_texture_rect(_tex, Rect2(off, _tex.get_size() * Vector2(1, -1)), false)
			else:
				draw_texture(_tex, off)
			if _LIQUID.has(item_type):
				var fi := bubbling_frame(GameObj.gcounter0)
				draw_texture(picture(_LIQUID[item_type][fi]), off)
			if _number != null:
				_number.position = off + Vector2(0, -8)      # drawX - 4, drawY - hh_ - 8
		else:
			draw_rect(Rect2(0, 0, 8, 12), Color(1, 0.9, 0.2))
	if _xp_can_draw:
		_draw_rising_xp()


## GOB_draw_rising_xp.gml: n = 1 + (xp>999) + (xp>99) + (xp>9) digits from
## _x = drawX - n * (RisingXP_SPR_W >> 1), each draw_sprite_(digit, 0, _x, yt)
## (origin 0,0). drawX = x = xl + ww_ (update_draw_xy.gml:1, no x offsets on
## Items; the 8-wide item art gives ww_ = 4); yt rides the rise. The digit art
## is pre-coloured, so the item's mob-palette material leaves it untouched.
func _draw_rising_xp() -> void:
	if _xp_digits.is_empty():
		for i in 10:
			_xp_digits.append(load("res://assets/enemies/spr_Rising_XP_text_%d_0.png" % i))
	var s := str(xp)
	var ww_ := (_tex.get_width() if _tex != null else 8) >> 1
	var x0 := ww_ - s.length() * (RISING_XP_SPR_W >> 1)
	for i in s.length():
		var d: Texture2D = _xp_digits[int(s[i])]
		if d != null:
			draw_texture(d, Vector2(x0 + i * RISING_XP_SPR_W, 0))

class_name StabStatue
extends GameObj
## GM obj 134 SpawnByStab (SpStA) — an invisible 16x16 trigger sitting on statue
## tile art (SpawnByStab_init2/update). Stabbing its cell spawns a reward or an
## ambush ONCE, then it goes inert; its row is used up when the jar or the ambusher goes.
##  - break-block cell: fires when the sword point (SCS) is inside the cell AND
##    Link has the GLOVE (f.items & 2) — i.e. exactly as the block is broken.
##  - plain cell: fires on sword-body contact (cs & 32).
##  - ver 1 = always a magic jar (ItmE0). ver 2 = 85% jar / 15% ambush: an Iron
##    Knuckle (obj 71, ver 2), or a Fokkeru (obj 60, ver 1) in the Great Palace,
##    with HP 24 (dl_HP[13]), a 17-frame spawn grace and 8-frame stun.

var ver := 1
var ww := 16
var hh := 16
var dead := false              # BVR_AFTR: the reward is out
var fired := false             # BVR_STBD: struck, the reward comes at its next step
var is_break_block := false
var facing := 0            # GameObject_create dir_to_pc_1 at spawn (0 = not yet)


static func make(v: int) -> StabStatue:
	var s := StabStatue.new()
	s.ver = v
	return s


## Set AFTER solid/break_tiles/solid_w are assigned so the break-block test reads
## the initial grid (before any smash clears it).
func place_px(px: int, py: int) -> void:
	xl = px
	yt = py
	position = Vector2(xl, yt)
	var cx := xl >> 3
	var cy := yt >> 3
	if not break_tiles.is_empty() and cx >= 0 and cy >= 0 and cx < solid_w \
			and cy < break_tiles.size() / maxi(1, solid_w):
		var v := break_tiles[cy * solid_w + cx] & 255
		is_break_block = (v == 160 or v == 168)


func _face_pc(player: Player) -> void:
	if facing == 0 and player != null:
		facing = first_dir(player)


func tick(player: Player) -> void:
	_face_pc(player)
	if dead:
		return
	if fired:                                  # SpawnByStab_update.gml:46-85 case BVR_STBD
		dead = true
		_spawn_reward(player)
		return
	if player == null or player.dead_flag:
		return
	var cell := Rect2((xl >> 3) << 3, (yt >> 3) << 3, 16, 16)
	var struck := false
	if is_break_block:
		# break-block path: sword point in the cell + the glove
		if Player.items & 2:
			var sp := player.sword_scan_point()
			if sp.x >= 0 and cell.has_point(Vector2(sp.x, sp.y)):
				struck = true
	else:
		# plain path: sword box overlaps the cell (cs & 32)
		var sw: Rect2 = player.sword_box()
		if sw.size.x > 0 and cell.intersects(sw):
			struck = true
	if not struck:
		return
	fired = true                               # :43-45
	GameAudio.play("_StrikeEnemy")


## Ganon2's wall-eat pop (Ganon2_update_battle.gml:48-56): eating the tile
## under a statue sets `behavior = BVR_STBD` directly — the reward spawns at the
## statue's next step, with NO strike sound (the _StrikeEnemy play lives in the
## sword-detect branch only, SpawnByStab_update.gml:43-45).
func force_stab(_player: Player) -> void:
	fired = true


const MOD_DUNGEON_ENTRANCE := true   # g.mod_SpawnByStab_DungeonEntrance = 1


func _spawn_reward(player: Player) -> void:
	var jar := ver == 1
	if ver == 2:
		# SpawnByStab_update.gml:53-54: (_MOD && irandom(99) > 14) || (!_MOD
		# && rand() < 128); the shipped g.mod_SpawnByStab_DungeonEntrance is 1
		# (init_mod_control_props.gml:125-126, last write)
		if MOD_DUNGEON_ENTRANCE:
			jar = GmEngineRng.irandom(99) > 14
		else:
			jar = GmRandom.value(update_idx) < 128
	if jar:
		_spawn_jar(player)
	else:
		_spawn_ambush(player)


func _spawn_jar(_player: Player) -> void:
	if get_parent() == null or not ItemPickup.known("ItmE0"):
		return
	# SpawnByStab_update.gml:119 GameObject_create(xl + 3, yt, 190, 1): obj
	# 190 = ItmE0 ver 1, a GOB2 instance -> dl_gob2 slot (GameObject_create.gml
	# :84-116, add_to_update_list_b2; GOB2 never refuses)
	var it := ItemPickup.make("ItmE0", 1)
	it.stun_timer = 24                         # :125, the stab that freed it does not take it
	GameObj.gm_slot_register(it, "ItmE0")
	it.add_to_group("enemies")
	it.add_to_group("spawned")
	it.place_px(xl + 3, yt)
	DropFall.attach(it, self)                  # Item_update_vertical.gml, as every item
	get_parent().add_child(it)
	it.tree_exiting.connect(_reward_gone.bind(it, get_parent()))
	it.settle(solid, solid_w, solid_h)         # Item_init_2.gml:1-4


func _spawn_ambush(player: Player) -> void:
	var host := get_parent()
	if host == null or not host.has_method("_make_regular_enemy"):
		return
	# obj 71 Iron Knuckle (ver 2), or obj 60 Fokkeru (ver 1) in the Great Palace
	var amb: GameObj
	if GameObj.area_prefix == "PalcG":
		amb = host._make_regular_enemy("FokkA", 1, xl + 3, yt)
	else:
		amb = host._make_regular_enemy("IrKnA", 2, xl + 3, yt)
	if amb == null:
		return
	amb.max_hp = 24                            # HP_IDX 13 (dl_HP[13])
	amb.cur_hp = amb.max_hp
	amb.set("counter", 17)                     # SpawnByStab_update.gml:72
	amb.stun_timer = 8
	amb.respawn_type = 0                       # RESPAWN_TYPE 0 (no respawn)
	# :73 the ambusher takes the statue's own facing, set toward the PC when the
	# statue was created and never changed
	_face_pc(player)
	amb.set("facing", facing)
	amb.add_to_group("spawned")
	host.add_child(amb)
	amb.tree_exiting.connect(_reward_gone.bind(amb, host))


## GO_destroy_1a.gml:26-36: the jar or the ambusher takes the statue with it, its row is used up.
## Not so when the room goes, nor when ENIGMA turned the ambusher (no longer in the group).
func _reward_gone(x: Node, host: Node) -> void:
	if not is_queued_for_deletion() and x.is_in_group("enemies") and host.has_method("record_kill"):
		host.record_kill(spawn_idx, 2, persist_room)

class_name CutsceneWaterfall
extends Node2D
## GM Cutscene_CreateWaterfall (Cutscene_CreateWaterfall_init_1/_init_2 +
## _update + _update_1a). The Nabooru fountain quest: clear every Tyell (and any
## still-vulnerable Enemy) in room _EastA_59 (tile EastA_022) -> write the
## _Nabooru_Quest_Complete flag, drop the 3 water-blocking tile blocks, play the
## crumble+fanfare ceremony, and raise the aquifer water. The flag gates the
## Nabooru wise-house door _TownA_D00 via quest_is_complete.gml:47 ->
## npc.gd _quest_complete("_Nabooru_Spell"). GM spawns the cutscene at
## rm_data_init_East_A.gml:3164 (data_spawn_cutscene); the extractor drops all
## Cutscene rows, so main.gd room-keys this watcher onto _EastA_59.
##
## A door at the cave's end opens with it. The block tiles are not solid (EastA_022 SOLIDS is
## empty at cols 45-53 / rows 14-16), and the shifted water changes no liquid cell.

# --- GM constants (Cutscene_CreateWaterfall_init_1 unless noted) -------------
const QUEST_KEY := "_Nabooru_Quest_Complete"  # STR_Nabooru+STR_Quest+STR_Complete (update:182)
const PAGE_ROWS := 32                          # GM PAGE_ROWS (port: 1 page = 32 rows)
const BLOCK_COL0 := 45                         # $2D = spawn_xl>>3 = Blocks1_CLM (init_1:8,72)
const BLOCK_COLS := 9                          # Blocks1_CLMS*BlockTile_CLMS = 3*3 (init_1:74,67)
const BLOCK_ROWS := 3                          # Blocks1_ROWS*BlockTile_ROWS = 1*3 (init_1:75,68)
const DUR2 := 16                               # $10 block-crumble duration (init_1:28, update:231)
const WFALL_ROWS := 16                         # ROWS $10 (init_1:33, update:278)
const AQUIFER_YOFF_MAX := 20                   # ($02<<3)+4 (init_1:63, update:290)
const AQUIFER_RISE_SPEED := 3                  # $04-1 (init_1:61, update:271)
const AQUIFER_RISE_ROW_GATE := 0xD             # rows_added >= $D before the water rises (update:269)

enum St { CHECK0, CHECK1, ACTV0, ACTV1, ACTV2, DONE }

var scene_root: Node2D
var block_row0 := 14                           # (spawn_yt>>3)-2 (init_1:9,73)
var state: int = St.CHECK0
var timer := 0
var door: LockedDoor = null                    # init_2:34, made by main
var _crumble: Node2D = null                    # _draw's two parts: own depth and palette
var _grow: Node2D = null
var rows_added := 0
var aquifer_yoff := 0
var _seen := false                             # CHECK0: at least one Enemy has spawned
var _inert := false                            # persistence path: tiles already applied
var enemies_override: Array = []               # probe seam (groups are empty under -s _init)


## Room build hook. Records the scene + the block region, and -- if the quest is
## already complete -- applies the post-quest tiles at once (GM init_2:17-30, no
## ceremony re-run) and goes inert.
func setup(scene: Node2D) -> void:
	scene_root = scene
	_compute_region()
	if SaveGame.has_quest(QUEST_KEY):
		_apply_post_quest_tiles()
		_inert = true
		state = St.DONE


## GM spawn_yt = ((rm_rows-PAGE_ROWS)+$10)<<3; Blocks1_ROW = (yt>>3)-2 (init_1:9,73).
## _EastA_59 is exactly one page tall (32 rows) so rm_rows-PAGE_ROWS = 0 -> row0 14.
func _compute_region() -> void:
	var rm_rows := 32
	if scene_root != null:
		rm_rows = int(scene_root.get_meta("map_size_px", Vector2i(768, 256)).y) >> 3
	block_row0 = (maxi(0, rm_rows - PAGE_ROWS) + 16) - 2


## The 27 water-block cells cleared by Cutscene_CreateWaterfall_update_1a
## (Blocks1: cols 45..53, rows 14..16). Exposed for the probe's exact-cell pin.
func block_cells() -> Array:
	var out: Array = []
	for r in BLOCK_ROWS:
		for c in BLOCK_COLS:
			out.append(Vector2i(BLOCK_COL0 + c, block_row0 + r))
	return out


func tick(player: Player) -> void:
	if _inert:
		return
	match state:
		St.CHECK0:
			# GM CHECK0 (Cutscene_CreateWaterfall_update.gml:12-23): wait until
			# ANY Enemy has `state` != 0 (spawned) before judging "all dead"
			if not _seen and _any_enemy_live():
				_seen = true
			if _seen:
				state = St.CHECK1
		St.CHECK1:
			# GM CHECK1: every Tyell (+ any still-vulnerable Enemy) is dead.
			if _seen and not _has_any_threat():
				SaveGame.set_quest(QUEST_KEY)             # update:182
				if player != null:
					player.pc_lock = true                 # update:200 (PC_LOCK_ALL)
				timer = 0
				state = St.ACTV0
		St.ACTV0:
			_erase_block_tiles()                          # update:219 -> update_1a
			# aud_play_combo1(3): dk_BridgeCrumble + dk_ElevatorMove (update:223)
			if Svc.audio != null:
				Svc.audio.play("_BridgeCrumble")
				Svc.audio.play("_ElevatorMove")
			if door != null and is_instance_valid(door) and door.counter == 0:
				door.counter = -1                         # update:225-231
			timer = DUR2
			state = St.ACTV1
		St.ACTV1:
			timer = maxi(0, timer - 1)
			if timer == 0 and (GameObj.gcounter1 & 7) == 7:
				if Svc.audio != null:                     # update:249 get_audio_theme_track(dk_Fanfare)
					Svc.audio.play("_Fanfare")
				state = St.ACTV2
		St.ACTV2:
			# aquifer rises 1px / 4f once rows_added >= $D (update:269-274)
			if rows_added >= AQUIFER_RISE_ROW_GATE and aquifer_yoff < AQUIFER_YOFF_MAX \
					and (GameObj.gcounter1 & AQUIFER_RISE_SPEED) == 0:
				aquifer_yoff += 1
				_shift_aquifer(1)
			# waterfall grows 1 row / 8f up to ROWS (update:277-281)
			if (GameObj.gcounter1 & 7) == 0 and rows_added < WFALL_ROWS:
				rows_added += 1
			if rows_added >= WFALL_ROWS:
				_show_waterfall()
				if aquifer_yoff >= AQUIFER_YOFF_MAX:
					state = St.DONE
		St.DONE:
			if player != null:
				player.pc_lock = false                    # update:324 (g.pc_lock = 0)
			queue_free()
	_refresh_draw()


# --- detector (GM Cutscene_CreateWaterfall_update CHECK1 :36-102) ------------
func _threats() -> Array:
	if not enemies_override.is_empty():
		return enemies_override
	if is_inside_tree():
		return get_tree().get_nodes_in_group("enemies")
	return []


## GM `with (Enemy) if (state)`: an Enemy counts while its `state` is non-zero —
## NORMAL, but ALSO the EXPLODE and DROP death states (state 0 = destroyed;
## every port state-0 site frees the node). TorchA / NPCs are not GM `Enemy`
## objects, so they never count.
func _enemy_state_live(e) -> bool:
	if e == self or not is_instance_valid(e) or not (e is GameObj):
		return false
	if e.is_in_group("torches") or e is NPC or e is LockedDoor:
		return false
	var g := e as GameObj
	if g.is_queued_for_deletion():
		return false
	if g is EnemyTyell:
		return not (g as EnemyTyell).dead      # dead = the state-0 frame (_silent_defeat)
	return true


func _any_enemy_live() -> bool:
	for e in _threats():
		if _enemy_state_live(e):
			return true
	return false


## GM CHECK1 (Cutscene_CreateWaterfall_update.gml:45-102): an Enemy with
## `state` != 0 (:47-49 — NORMAL, EXPLODE or DROP) blocks completion if it is
## a Tyell ancestor (:50-54), or if the PC can still hurt it with what it
## currently HAS (blocks_completion). A dying enemy therefore blocks until its
## DROP phase ends and it is destroyed.
func _is_threat(e) -> bool:
	if not _enemy_state_live(e):
		return false
	if e is EnemyTyell:
		return true
	var g := e as GameObj
	return blocks_completion(g.react_sword, g.react_proj)


## The per-enemy vulnerability test, masked by the PC's current capability
## (Cutscene_CreateWaterfall_update.gml:55-100):
##  - sword (:55-82): vulnerability = react_sword & 255, SOLID = (>> 8) & 255;
##    _ATK_BITS = 3 (the two plain stab stances) | 4 if f.skills & 1
##    (downthrust) | 8 if f.skills & 2 (upthrust); with item 32768 (g_Create
##    :1417-1419, object 159) the SOLID bits count as vulnerable, else they are
##    removed; anything left after & _ATK_BITS blocks.
##  - projectile (:83-87): react_proj & 1 always blocks; & 2 blocks only once
##    FIRE is learned (f.spells & 16).
##  - REFLECT (:88-100) blocks only for an enemy whose `projectile` has
##    _ReactShield & 4 AND is in that enemy's _REFLECT_Vulnerable list. With
##    g.mod_REFLECT_more_obj = 1 (init_mod_control_props.gml:83) the PSc3 bit 4
##    is ORed into Axe/Bullet1/Bullet2/Fireball1/Mace1/Mace2/Rock2
##    (GameObjectData_Create.gml:1362-1495), so the branch is live in general.
##    This watcher exists only in _EastA_59, whose Enemy roster (spawns.json
##    tile EastA_022) is MagoA x3 + Tyells: MagoA's projectile is Flame1
##    (Mago_init2.gml:2-5, obj 238; PSa4 = 65793, no bit 4, :1444) and a Tyell
##    keeps projectile_OBJ = 0 (init_vars_gob_1a.gml:1-3), so the branch is
##    false for every enemy that can be present and is not evaluated here.
## f.skills / f.items / f.spells = Player.skills / items / spells_learned.
static func blocks_completion(react_sword: int, react_proj: int) -> bool:
	if react_sword != 0:
		var vulnerability := react_sword & 255
		var solid := (react_sword >> 8) & 255
		var atk_bits := 3
		if (Player.skills & 1) != 0:
			atk_bits |= 4
		if (Player.skills & 2) != 0:
			atk_bits |= 8
		if (Player.items & 32768) != 0:
			vulnerability |= solid
		else:
			vulnerability &= ~solid
		vulnerability &= atk_bits
		if vulnerability != 0:
			return true
	if (react_proj & 1) != 0 or ((react_proj & 2) != 0 and (Player.spells_learned & 16) != 0):
		return true
	return false


func _has_any_threat() -> bool:
	for e in _threats():
		if _is_threat(e):
			return true
	return false


# --- tile mutations (operate on the Scene's own TileMapLayers by GM depth) ---
## NOTE: TileWorld has no public "erase an ORIGINAL layer cell" / "shift a named
## layer" API (write_tile only paints its runtime layer), so this drives the
## scene's TileMapLayer nodes directly -- the same thing TileWorld does
## internally in _erase_original_cell. Reported to the leader as a missing API.
func _find_layer(substr: String) -> TileMapLayer:
	if scene_root == null:
		return null
	for c in scene_root.get_children():
		if c is TileMapLayer and (c as TileMapLayer).name.contains(substr):
			return c as TileMapLayer
	return null


## GM Block_DEPTH = DEPTH_BG2 -> port layer "BG0202"; update_1a clears the 27
## block cells (tile_change_1a(...,0,0,0)); init_2 tile_layer_deletes the whole
## layer (equivalent here -- BG0202 holds ONLY these 27 cells).
func _erase_block_tiles() -> void:
	var bg := _find_layer("BG0202")
	if bg == null:
		return
	for cell in block_cells():
		bg.erase_cell(cell)


## tile_layer_show(Waterfall_DEPTH 176): the layer "BG0403, VISIBLE_00" is hidden until then.
func _show_waterfall() -> void:
	var bg := _find_layer("BG0403")
	if bg != null:
		bg.visible = true


## GM AquiferWater_DEPTH = DEPTH_FG2 -> port layer "FG0203"; tile_layer_shift by
## -1 px/step (update:273) / -yoff_MAX on re-entry (init_2:25). Applied as a
## visual node shift (the layer is dedicated aquifer water).
func _shift_aquifer(px: int) -> void:
	var fg := _find_layer("FG0203")
	if fg != null:
		fg.position.y -= px


## GM Cutscene_CreateWaterfall_init_2:17-30 re-entry when the quest is complete:
## delete the blocks + (show waterfall, no-op) + raise the aquifer, no ceremony.
func _apply_post_quest_tiles() -> void:
	_erase_block_tiles()
	_show_waterfall()
	_shift_aquifer(AQUIFER_YOFF_MAX)
	rows_added = WFALL_ROWS
	aquifer_yoff = AQUIFER_YOFF_MAX


# --- Cutscene_CreateWaterfall_draw.gml ----------------------------------------
func _refresh_draw() -> void:
	if scene_root == null or not is_inside_tree():
		return
	if _crumble == null:
		_crumble = _part("BG0202", "bgr2_material", _draw_crumble)
		_grow = _part("BG0403", "bgr3_material", _draw_growth)
	_crumble.visible = state == St.ACTV1
	_grow.visible = state == St.ACTV2 and rows_added > 0 and rows_added < WFALL_ROWS
	_crumble.queue_redraw()
	_grow.queue_redraw()


## A drawing part on tile layer `layer`, in the room's palette `mat`.
func _part(layer: String, mat: String, f: Callable) -> Node2D:
	var n := Node2D.new()
	var bg := _find_layer(layer)
	n.z_index = bg.z_index if bg != null else 0
	n.material = scene_root.get_meta(mat) if scene_root.has_meta(mat) else null
	n.draw.connect(f.bind(n))
	add_child(n)
	return n


## draw:1-7 + _draw_1a: the three 24x24 blocks in cracked tiles (79, 95 of ts_Man_made_1a).
func _draw_crumble(on: Node2D) -> void:
	var ts: Texture2D = load("res://assets/tilesets/ts_Man_made_1a_WRB.png")
	var tsrc := [79, 79, 79, 79, 95, 79, 95, 95, 95]       # dg_Block_Crumble_TSRC, row by row
	for i in 27:
		var t: int = tsrc[(i / 9) * 3 + i % 3]
		on.draw_texture_rect_region(ts,
			Rect2((BLOCK_COL0 + i % 9) << 3, (block_row0 + i / 9) << 3, 8, 8),
			Rect2((t & 15) << 3, (t >> 4) << 3, 8, 8))


## draw:13-39: the rows added so far, sliding down 8 px in 8 frames, and the splash (240,
## upside down) under them.
func _draw_growth(on: Node2D) -> void:
	var ts: Texture2D = load("res://assets/tilesets/ts_Natural_1a_WRB.png")
	var x := BLOCK_COL0 << 3
	var y := ((block_row0 + 2) << 3) + (GameObj.gcounter1 & 7)
	for i in BLOCK_COLS * rows_added:
		on.draw_texture_rect_region(ts, Rect2(x + ((i % BLOCK_COLS) << 3), y + ((i / BLOCK_COLS) << 3), 8, 8),
			Rect2(64, 120, 8, 8))
	for i in BLOCK_COLS:
		on.draw_texture_rect_region(ts, Rect2(x + (i << 3), y + (rows_added << 3), 8, -8), Rect2(0, 120, 8, 8))

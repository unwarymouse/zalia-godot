class_name Spawner
extends Node2D
## Hostile emitter (Sp** objects), ported from Spawner_*_update. Each kind
## runs its GM update verbatim: the GM cadence (g.counter1 or the spawner's own
## counter), GmView view tests, rand() at this spawner's dl_gob2 slot, and the
## GM population / pool gates (no per-spawner child cap -- `interval` and
## `child_cap` are main's SPAWNER_MAP config, unread by the GM-exact kinds).
## Emitted enemies keep their data drop_class (GameObject_create -> GO_set_prop_values
## drop_bits = DROP_BITS) and join "from_spawner" (is_from_spawner = 1, every
## Spawner_*_update create block): their kills COUNT, and update_kill_count's _C1
## forces the small-jar branch under the 6-drop cap (update_kill_count.gml:26-46).

var emit_name := ""      # ported enemy/hazard to emit
var emit_ver := 1
var interval := 128      # SPAWNER_MAP config (unread: GM cadences are per kind)
var child_cap := 6       # SPAWNER_MAP config (unread: GM caps are per kind)
var kind := ""           # SPAWNER_MAP kind: "rock_stream"("projectile") | "bullet" | "drop" | "bubble" | ...
var facing_dir := 1      # Spawner_Bullet: +1 (ver 1) / -1 (ver 2); the side it fires
var counter := 0

## GM Spawner_Bullet dg_SPEEDS (init2): [hspd, vspd] per distance bucket. The
## table trades horizontal for downward speed by range so the STRAIGHT shot
## intersects Link's height -- that's the "aim" (Spawner_Bullet_update).
const BULLET_SPEEDS := [[6, 22], [10, 20], [13, 19], [15, 17],
	[17, 15], [18, 14], [19, 13], [19, 11]]

var solid: PackedInt32Array
var solid_w := 0
var solid_h := 0

var _sent := 0                    # Hard: how many came out
var _children: Array = []
var _drop_init := false      # Spawner_Drop_init2:183-209 ran (counter seed + activation)
var _drop_active := false    # Spawner_Drop `active` latch

# --- Drip-source 4-tile overdraw (Spawner_Drop_init2 + Spawner_Drop_draw) ---
# GM draws a 2x2 tile block (the drip source) over the room art, recolored with
# the mob palette (init2:146-155 palidx = _pal_idx ?? PI_MOB_RED, depth -24 =
# ABOVE room tiles). Source cells come from TWO lanes: an AUTHORED row baked
# into data/drip_overdraw.json (scene_enter_add_tiles:462-505, replayed by
# scripts/extract_drip_overdraw.py) or a runtime FALLBACK (init2:22-123). Only
# the "drop" kind resolves these; other spawners leave _drip_tex null.
var _drip_tex: Texture2D = null
var _drip_pal := "RED"
var _drip_srcs: Array = []   # 4x Vector2i source-px (TL,TR,BL,BR), decoded from cells

# GM background id (backgrounds.json ordinal, == g.dm_tileset value in
# get_scene_ts_data.gml) -> shipped tileset png basename. Only the drip TILESET
# range: Cave01(6), Man_made_2a(8), DungeonA-G(15-21), DungeonH(22),
# DungeonAlt01-08(23-30). Cited: extracted/meta/backgrounds.json order.
const _DRIP_TS_NAME := {
	6: "ts_Cave01", 8: "ts_Man_made_2a_WRB",
	15: "ts_DungeonA01", 16: "ts_DungeonB01", 17: "ts_DungeonC01",
	18: "ts_DungeonD01", 19: "ts_DungeonE01", 20: "ts_DungeonF01",
	21: "ts_DungeonG01", 22: "ts_DungeonH01",
	23: "ts_DungeonAlt01", 24: "ts_DungeonAlt02", 25: "ts_DungeonAlt03",
	26: "ts_DungeonAlt04", 27: "ts_DungeonAlt05", 28: "ts_DungeonAlt06",
	29: "ts_DungeonAlt07", 30: "ts_DungeonAlt08"}

static var _overdraw_db: Dictionary = {}
static var _overdraw_loaded := false


static func _overdraw_data() -> Dictionary:
	if not _overdraw_loaded:
		_overdraw_loaded = true
		var f := ModFiles.open("res://data/drip_overdraw.json")
		if f != null:
			var d = JSON.parse_string(f.get_as_text())
			if d is Dictionary:
				_overdraw_db = d
	return _overdraw_db


## Resolve the drip-source 2x2 overdraw for THIS spawner's room and prime the
## _draw. `scene_key` = the tiles-section scene name (main.populate `scenes[idx]`,
## the same key drip_overdraw.json is baked under). `spawn_row` = the SpDrA
## spawns.json row (its palette and its _Type). `dungeon_num` =
## Player.current_dungeon (already carries the S4 `_Dungeon_Num` overlay,
## main.gd:4489-4497 == GM init2:32).
func setup_drip_overdraw(scene_key: String, spawn_row: Dictionary, dungeon_num: int) -> void:
	var ts := -1
	var cells: Array = []
	var row: Dictionary = _overdraw_data().get(scene_key, {})
	if not row.is_empty():
		# AUTHORED lane (init2:4-21): row baked from the add-tile scan.
		ts = int(row.get("ts", -1))
		cells = row.get("cells", [])
	else:
		# FALLBACK lane (init2:22-123). _ts_nums = 3772903665 = $E0E1F0F1; solid-above
		# variant keeps the low 16 bits and sets the top to $E2E3 (3806527488, init2:24-29).
		var ts_nums := 0xE0E1F0F1
		var xl := int(position.x)
		var yt := int(position.y)
		var col := xl >> 3
		var arow := (yt >> 3) - 1
		if _solid_at(col, arow) or _solid_at(col + 1, arow):
			ts_nums = (ts_nums & 0xFFFF) | 0xE2E30000
		cells = [(ts_nums >> 24) & 255, (ts_nums >> 16) & 255,
			(ts_nums >> 8) & 255, ts_nums & 255]
		# TILESET (init2:30-114). Dungeon rooms 1-7 -> backgrounds 15..21 (the S4
		# overlay is already folded into dungeon_num). init2:60-62 re-reads a
		# `_Rando_Tileset_` row here, but that is a GM DEAD READ (S3 finding: the
		# swap rows live in the tileset SIDECAR map) -> overdraw stays UN-swapped.
		if dungeon_num >= 1 and dungeon_num < 8:
			ts = 14 + dungeon_num
		else:
			# non-dungeon: the row's `_Type` picks the tileset (init2:66-114; clamp
			# 0..4); without one ts 15 (init2 TILESET = val(_tileset,15)).
			var t := _drip_type(spawn_row)
			match t:
				0: ts = 21
				1: ts = 15
				2: ts = 16
				3: ts = 17
				4: ts = 22
				_: ts = 15
	# GM byte/tsrc decode is identical for both lanes: srcx=(b&15)<<3,
	# srcy=((b>>4)&15)<<3 (authored init2:10-19; fallback (b&240)>>1 == the same,
	# init2:115-122).
	_drip_srcs = []
	for b in cells:
		var v := int(b)
		_drip_srcs.append(Vector2i((v & 15) << 3, ((v >> 4) & 15) << 3))
	var tsn: String = _DRIP_TS_NAME.get(ts, "")
	if tsn != "":
		_drip_tex = load("res://assets/tilesets/%s.png" % tsn)
	# palidx = spawn `_pal_idx` ?? PI_MOB_RED (init2:146-153): BGR2 in _EastA_AA and _MazIs_FB.
	# The source only: init_Drop.gml paints the drips MOB_RED / MOB_BLU everywhere.
	_drip_pal = str(spawn_row.get("pal", ""))
	if not (_drip_pal in ["ORG", "RED", "BLU", "PUR", "BGR1", "BGR2", "BGR3", "BGR4"]):
		_drip_pal = "RED"
	_drip_paint()
	z_index = RenderLayers.DRIP_SPAWNER   # GM depth -24 (Spawner_Drop_init2.gml:155): one behind the drip projectile (z 47)
	queue_redraw()


## Spawner_Drop_init2.gml:66-93: the hex number behind "_Type" in the row's _Data strings
## (`extras`), the last one counts, clamped to 0..4. -1 = none.
func _drip_type(spawn_row: Dictionary) -> int:
	var out := -1
	for x in spawn_row.get("extras", []):
		var pos := str(x).find("_Type")
		if pos >= 0:
			out = clampi(str(x).substr(pos + 5).hex_to_int(), 0, 4)
	return out


## Spawner_Drop_update.gml:1 update_EF11 -> GO_add_palidx_set.gml: the source's palette, lit or
## in the dark as the room is now. The BGR rows are the scene's, so they need the room (_ready).
func _drip_paint() -> void:
	var lvl := GameObj.room_dark_level
	var m: Material = null
	if _drip_pal.begins_with("BGR"):
		var mn := get_parent()
		if lvl >= 0 and _drip_pal == "BGR2":
			m = GameObj.dark_bgr2_mat
		elif mn != null and mn.has_method("_bgr_material"):
			m = mn._bgr_material(_drip_pal)
	elif Palette.room_mob.has(_drip_pal):
		m = Palette.room_material(_drip_pal, lvl)
	else:
		m = Palette.mob_material(_drip_pal)
	if m != null and m != material:
		material = m


func _ready() -> void:
	if _drip_tex != null:
		_drip_paint()


func _solid_at(col: int, row: int) -> bool:
	if col < 0 or row < 0 or col >= solid_w or row >= solid_h:
		return false
	var i := row * solid_w + col
	return i >= 0 and i < solid.size() and solid[i] != 0


## Spawner_Drop_draw: four 8x8 tileset regions at (xl,yt),(xl+8,yt),(xl,yt+8),
## (xl+8,yt+8) (+ draw_yoff, the constant 0 verified never rewritten — only
## init2:171 sets it). Node-local coords: position IS (xl,yt). The mob-palette
## material on this CanvasItem recolors all four (GM pal_swap_set/reset).
func _draw() -> void:
	if _drip_tex == null or _drip_srcs.size() < 4:
		return
	const DST := [Vector2(0, 0), Vector2(8, 0), Vector2(0, 8), Vector2(8, 8)]
	for i in 4:
		var s: Vector2i = _drip_srcs[i]
		draw_texture_rect_region(_drip_tex, Rect2(DST[i], Vector2(8, 8)),
			Rect2(Vector2(s), Vector2(8, 8)))


func place_px(px: int, py: int) -> void:
	position = Vector2(px, py)




## The GOB2 pump step. Each family keeps its own GM cadence: g.counter1 for
## the Bago/Grunt/Moby/Boggnipp/Wosu/Mau/Rock/Bullet updates, this spawner's
## own `counter` for Spawner_NPC (:1) / Spawner_Drop (:10, once active) /
## Spawner_PoisonBubble (:2).
func tick(player) -> void:
	if player == null:
		return
	match kind:
		"bullet":
			_tick_bullet(player)
			return
		"rock_stream", "projectile":
			# "projectile" = the legacy SPAWNER_MAP value for SpRoA; both names
			# route to the GM-exact rock stream (most SpRoA rows are authored
			# at (0,0), position-irrelevant)
			_tick_rock_stream(player)
			return
		"wosu_edge", "edge_stream":
			_tick_edge_stream(player)
			return
		"bago_leap":
			_tick_bago(player)
			return
		"grunt_sky":
			_tick_grunt(player)
			return
		"moby_sky":
			_tick_moby(player)
			return
		"townsfolk":
			_tick_townsfolk(player)
			return
		"boggnipp_edge":
			_tick_boggnipp(player)
			return
		"drop":
			_tick_drop(player)
			return
		"bubble":
			_tick_bubble(player)
			return
	push_error("Spawner.tick: kind '%s' has no GM Spawner_*_update port" % kind)


## The spawner's GOB2 slot (GameObj.gm_slot_register stores it as meta).
func _uidx() -> int:
	return int(get_meta("update_idx", -1))


## rand.gml: dl_RandomOG[1 + update_idx] for this spawner's slot (irandom(255)
## when the slot is out of range -- GmRandom.value's own fallback).
func _rand() -> int:
	return GmRandom.value(_uidx())



## The live PlatformRaft, if any (Spawner_Bago/Moby "instance_exists(PlatformRaft)").
func _live_raft() -> PlatformRaft:
	if not is_inside_tree():
		return null
	for r in get_tree().get_nodes_in_group("rafts"):
		if is_instance_valid(r) and r is PlatformRaft:
			return r as PlatformRaft
	return null


## The shared raft-crossing gate (Spawner_Bago_update:34 / Spawner_Moby_update:21):
## `instance_exists(PlatformRaft) && PlatformRaft.hspd && !(g.view_lock & 3)
##  && viewXL() > 0 && viewXR() < g.rm_w` — the raft exists with a direction and
## the view is scrolling strictly inside the room (a mid-sea crossing; at the
## docks the view is pinned to a room edge, so the branch never fires there).
## (Spawner_Boggnipp_update.gml:33 has the same gate.) viewXR = viewXL +
## viewW (viewXR.gml).
static func raft_crossing_active(raft_hspd: int, view_xl: int, room_w: int) -> bool:
	return raft_hspd != 0 and not (GmView.view_lock & 3) and view_xl > 0 \
		and view_xl + GmView.w < room_w


## Spawner_Bago_update:36-39 same-direction case: `set_xy(id, PlatformRaft.x +
## (128 * -facing_dir), y)` — the Bago's ORIGIN lands 128px on the raft's
## trailing side. GM origins are sprite centres; the port's top-left =
## centre - 8 (16px Bago placement).
static func bago_raft_x(raft_cx: int, facing_dir: int) -> int:
	return raft_cx + 128 * -facing_dir - 8


## Spawner_Moby_update:23-31: `_DIFF = 80 * facing_dir` when the Moby faces the
## raft's travel direction, else `80 * -facing_dir` — in both cases 80px along
## the raft's travel direction, applied RELATIVE to the spawn x (set_xy(x+DIFF)).
static func moby_raft_diff(facing_dir: int, raft_dir: int) -> int:
	if facing_dir == raft_dir:
		return 80 * facing_dir
	return 80 * -facing_dir


## Spawner_Mau_update.gml:32-36: `with (Mau_A) _count1 += (state ==
## state_NORMAL && ocsH1(id))` -- EVERY Mau_A, not just this spawner's,
## counted while any x sample is on-screen (GO_update_ocs over its centre).
func mau_on_screen() -> int:
	var mau := 0
	for e in get_tree().get_nodes_in_group("enemies"):
		if not (e is GameObj) or e.is_queued_for_deletion():
			continue
		var g := e as GameObj
		if not g.combat_objver.begins_with("Mau_A") or g.dstate != GameObj.DState.NORMAL:
			continue
		var d := GameObj.gm_dims(g)
		if GmView.ocs_h1(GmView.ocs(g.xl + (d.x >> 1), g.yt + (d.y >> 1), d.x, d.y)):
			mau += 1
	return mau



## Spawner_Wosu_update.gml / Spawner_Mau_update.gml + enemy_spawn_1.gml:
## every 128th g.counter1 frame while the view is not at a room edge
## (g.view_at_rm_edge & 3), one walker enters at a view edge.
##  - Wosu: instance_number(WosuA) >= 4 or 4+ with state -> none (:1-13);
##    _RAND = rand() (:14); y = the room-centre ground (get_ground_y up from
##    rm_h - 24) - hh - 8 (:15-19); hspd 20 when _RAND & 2 else 12 (:20-27).
##  - Mau: the g.mod_Mau_SPAWN_FREQ limit (:5-42), then enemy_spawn_1(76, 1).
func _tick_edge_stream(player) -> void:
	if (GameObj.gcounter1 & 127) or (GmView.view_at_rm_edge & 3):
		return
	var host := get_parent()
	if host == null:
		return
	var is_wosu := emit_name == "WosuA"
	var rnd := 0
	if is_wosu:
		# :1 instance_number(WosuA) >= 4 counts EVERY live instance, dying
		# ones included; :5-13 then the sign(state) count (_gm_count)
		var inst := 0
		for c in host.get_children():
			if _is_wosu(c) and not c.is_queued_for_deletion():
				inst += 1
		if inst >= 4 or _gm_count(func(c): return _is_wosu(c)) >= 4:
			return
		rnd = _rand()
	elif emit_name == "Mau_A":
		if mau_spawn_blocked(MAU_SPAWN_FREQ):
			return
	else:
		push_error("Spawner edge stream: no GM spawner emits '%s'" % emit_name)
		return
	var w = enemy_spawn_1(host, player, emit_name, WOSU_HSPD1 if is_wosu else MAU_HSPD1)
	if w == null:
		return
	if is_wosu:
		var rm_h := solid_h << 3
		var base := rm_h - 24                              # GROUND_Y_BASE (init2:1)
		var ground := GameObj.get_ground_y(solid, solid_w, solid_h, (solid_w << 3) >> 1,
			base, -1, base)                                # :15 (init2:2's value = same scan)
		var d := GameObj.gm_dims(w)
		w.yt = ground - d.y - 8                            # :19 set_xlyt(xl, _YT - hh - 8)
		w.position.y = w.yt
		var f: int = int(w.get("facing"))
		w.hspd = (int(w.own.get("speed", 20 if (rnd & 2) else 12)) * f) & 255
	host.add_child(w)
	_children.append(w)


const WOSU_HSPD1 := 16       # Wosu_init2.gml:24
const MAU_HSPD1 := 8         # Mau_init2.gml:10-11
const MAU_SPAWN_FREQ := 2    # g.mod_Mau_SPAWN_FREQ, init_mod_control_props.gml:145-147 (last write)


## enemy_spawn_1.gml:1-24 (the spawner's own facing_dir is restored, so only
## the child's matters): facing = -sign_(Input.heldH & 1) while a direction
## is held, else -sign_(rand() & 1); x = viewXL + viewW * !facing_dir - ww_
## (+ facing when (pc.yt & 255) < 3); yt = pc.yt + pc.hh - 34; hspd = HSPD1 *
## facing; counter 255. GameObject_create -4 (no slot) -> null.
func enemy_spawn_1(host: Node, player, oname: String, hspd1: int) -> GameObj:
	var held_h := GameInput.held & 3
	var f := 0
	if held_h:
		f = -1 if (held_h & 1) else 1
	else:
		f = -1 if (_rand() & 1) else 1
	var v := _stronger(oname, str(host.get("current_room")))
	var w: GameObj = host._make_regular_enemy(oname, 1, 0, 0) if v.is_empty() else \
		host._make_regular_enemy(oname, int(v.ver), 0, 0, v)
	if w == null:
		return null
	var d := GameObj.gm_dims(w)
	var xl := GmView.xl + (GmView.w if f != 1 else 0) - (d.x >> 1)
	xl += (1 if (int(player.yt) & 255) < 3 else 0) * f
	w.xl = xl
	w.yt = int(player.yt) + player.hh() - 34
	w.position = Vector2(w.xl, w.yt)
	w.set("facing", f)
	if _is_wosu(w):
		hspd1 = int(w.own.get("speed", hspd1))   # an adventure's speed goes over it, here and in the caller
	w.hspd = (hspd1 * f) & 255
	if w.get("counter") != null:
		w.set("counter", 255)
	w.add_to_group("from_spawner")             # is_from_spawner (update :17-18 / :45)
	w.add_to_group("spawned")
	return w


## Hard: every fourth one out of a source is a stronger one, where its kind has any (PORT_HANDOFF.md 4r).
func _stronger(oname: String, room: String) -> Dictionary:
	if not HardMode.on():
		return {}
	_sent += 1
	var ids := EnemyVariant.upgrades(oname, 1, room) if _sent % 4 == 0 else ([] as Array[String])
	return {} if ids.is_empty() else EnemyVariant.row(ids[0], 0, 0)


func _is_wosu(c) -> bool:
	return c is EnemyGround and (c as EnemyGround).get("kind") == EnemyGround.Kind.WOSU


## Spawner_Mau_update.gml:5-42 by g.mod_Mau_SPAWN_FREQ: 1 = count NORMAL
## Enemies, Mau (obj 76) vs the rest, _LIMIT = max(3, 6 - (others div 2)),
## blocked when _LIMIT <= Mau count; 2 = 3+ NORMAL on-screen (ocsH1) Mau_A;
## any other value = no limit.
func mau_spawn_blocked(mode: int) -> bool:
	match mode:
		1:
			var c1 := 0
			var c2 := 0
			for e in get_tree().get_nodes_in_group("enemies"):
				if not (e is GameObj) or e is Projectile or e is NPC or e.is_queued_for_deletion():
					continue
				if (e as GameObj).dstate != GameObj.DState.NORMAL:
					continue
				if (e as GameObj).combat_objver.begins_with("Mau_A"):
					c1 += 1
				else:
					c2 += 1
			return maxi(3, 6 - (c2 / 2)) <= c1
		2:
			return mau_on_screen() >= 3
	return false

## GM Spawner_Rock (SpRoA, projectile = Rock1 ver 1 / obj 243) -- Spawner_Rock_
## init2/update verbatim. The spawner's OWN position is irrelevant (most quest-1
## rows are authored at (0,0)); rocks stream in from the VIEW EDGE:
##  - cadence: fires only when !(g.counter1&$1F) -- every 32 frames (update:6).
##  - pool: needs a free slot among the FIRST 4 GOC slots (avail_uidx_goc(4),
##    :11-14) -> max 4 live rocks from this stream.
##  - _IDX = rand()&$7; _DIR = +1 if _IDX&1 else -1 (:19-21). (ver 2 = raft
##    crossing, _DIR = -PlatformRaft.hspd_dir -- no data rows; raft item.)
##  - spawn (wide-view branch, :26-29): _XL = viewXC() + viewW_()*-_DIR
##    + 4*_DIR - 8 (the view edge OPPOSITE the travel direction);
##    _YT = pc.yt + dl_YOFF[_IDX] + 1.
##  - the rock: hspd = ($10*facing_dir)&$FF = +-1.0 px/f (:41), dead-flat
##    flight (update_Rock1 -> Projectile_update_3a, vspd_adj 0), despawns
##    off-view horizontally; atk level $01 (GameObjectData_Create.gml:3146-3148);
##    depth in front of water/fg terrain (:40).
## dl_YOFF (init2:34-48): {$00,$10,-$10,-$20,-$30,-$40,$00,$10} each +3
## (+ the optional "_YOFF" data extra -- none authored in quest 1).
const ROCK_YOFF := [3, 19, -13, -29, -45, -61, 3, 19]
const ROCK_CAP := 4              # avail_uidx_goc(4)
var yoff_extra := 0              # "_YOFF" spawn extra (Spawner_Rock_init2:15-31)



## Spawner_Rock_update.gml:1-31: every 32nd g.counter1 frame, a free slot
## among the FIRST 4 dl_goc1 slots (avail_uidx_goc(4)), _IDX = rand() & 7.
## The rock takes that slot (uIdxSwap_goc; it is the lowest free slot, which
## Projectile._enter_tree claims) and despawns off-view itself
## (despawn_offscreen_hor, Projectile_update_1a).
func _tick_rock_stream(player) -> void:
	if GameObj.gcounter1 & 31:
		return
	if Projectile.avail_uidx_goc(ROCK_CAP) == -1:
		return
	var host := get_parent()
	if host == null:
		return
	var pr := rock_stream_spawn(_rand() & 7, player)
	host.add_child(pr)
	_children.append(pr)


## Build one stream rock for table index `idx` (factored for the probe pins).
## :12-24 _DIR = +1 when _IDX is odd; _XL = viewXC + viewW_ * -_DIR + 4 *
## _DIR - 8; _YT = pc.yt + dl_YOFF[_IDX] + 1. (ver 2's raft _DIR has no
## authored row.)
func rock_stream_spawn(idx: int, player) -> Projectile:
	var dir := 1 if (idx & 1) else -1
	var sx := GmView.xc() + (GmView.w >> 1) * (-dir) + 4 * dir - 8
	var sy: int = player.yt + ROCK_YOFF[idx] + yoff_extra + 1
	var pr := Projectile.make("rock1", sx, sy, dir, solid_w << 3)
	pr.hspd = (16 * dir) & 255                  # :30 ($10*facing_dir)&$FF
	pr.vspd = 0
	pr.vspd_adj = 0                             # flat streamer (Rock1 flight)
	pr.attack_level = 1                         # Rock1 atk $01
	pr.solid = solid
	pr.solid_w = solid_w
	pr.solid_h = solid_h
	pr.z_index = RenderLayers.FRONT_OF_TILES     # :29 last tile depth - 1
	pr.add_to_group("enemies")
	pr.add_to_group("spawned")
	pr.add_to_group("goc")
	return pr


## Spawner_Boggnipp_update.gml:1-40: every 128th g.counter1 frame, a free
## dl_gob1 slot and < 3 Boggnipp01 with state; _DIR = sign_(pc.x > rm_w_)
## when the PC is within viewW_ of a room edge, else sign_(rand() & 1);
## _XL = viewXC + viewW_ * -_DIR + 8 * _DIR - 8 at the spawner's yt; the
## Boggnipp starts in sub_state_CHARGE facing _DIR; raft crossing: a
## same-direction one jumps to PlatformRaft.x + 128 * -facing_dir.
func _tick_boggnipp(player) -> void:
	if GameObj.gcounter1 & 127:
		return
	if GameObj.available_update_idx_gob(32) == -1:
		return
	if _gm_count(func(c): return c is EnemyBoggnipp) >= 3:
		return
	var host := get_parent()
	if host == null:
		return
	var room_w := solid_w << 3
	var half := GmView.w >> 1
	var pcx: int = player.xl + 8                       # pc.x
	var dir: int
	if pcx <= half or pcx >= room_w - half:
		dir = 1 if pcx > (room_w >> 1) else -1
	else:
		dir = 1 if (_rand() & 1) else -1
	var edge_x := GmView.xc() + half * (-dir) + 8 * dir - 8
	var bog = host._make_regular_enemy("Boggnipp01", 1, edge_x, int(position.y))
	if bog == null:
		return
	bog.add_to_group("from_spawner")
	bog.set("state", EnemyBoggnipp.St.CHARGE)
	bog.set("impel", dir)
	bog.set("facing", dir)
	var raft := _live_raft()
	if raft != null and raft_crossing_active(raft.hspd, GmView.xl, room_w) and dir == raft.hspd_dir:
		bog.xl = bago_raft_x(raft.xl + (raft.ww >> 1), dir)   # :37 set_xy
		bog.position.x = bog.xl
	bog.add_to_group("spawned")
	host.add_child(bog)
	_children.append(bog)


## Spawner_Bago_update.gml:1-45: every 128th g.counter1 frame, a free dl_gob1
## slot and < 6 Bago01 with state; _DIR = -sign_(rand() & 1); _X = viewXC +
## viewW_ * -_DIR + 8 * _DIR - 8, _Y = viewYB - 24; ver 2 in _PalcG_;
## hspd HSPD2 32 * dir, vspd VSPD1 193, HP_IDX 3; spawner ver 2 -> depth -26;
## raft crossing (:34-44).
func _tick_bago(player) -> void:
	if GameObj.gcounter1 & 127:
		return
	if GameObj.available_update_idx_gob(32) == -1:
		return
	if _gm_count(func(c): return c is EnemyBago) >= 6:
		return
	var host := get_parent()
	if host == null:
		return
	var dir := 1 if (_rand() & 1) == 0 else -1
	var sx := GmView.xc() + (GmView.w >> 1) * (-dir) + 8 * dir - 8
	var sy := GmView.yb() - 24
	var v := 2 if GameObj.area_prefix == "PalcG" else 1
	var e = host._make_regular_enemy("Bago01", v, sx, sy)
	if e == null:
		return
	e.add_to_group("from_spawner")
	e.facing = dir
	e.hspd = (32 * dir) & 255
	e.vspd = 193
	e.cur_hp = int(e.own.get("hp", StatTables.hp_for(3)))                    # :28-29
	if emit_ver == 2:
		e.z_index = RenderLayers.GOB                   # :30-33 GO_depth_init(-26)
	var raft := _live_raft()
	if raft != null and raft_crossing_active(raft.hspd, GmView.xl, solid_w << 3):
		if dir == raft.hspd_dir:
			e.xl = bago_raft_x(raft.xl + (raft.ww >> 1), dir)   # :38 set_xy
			e.position.x = e.xl
		else:
			e.hspd = (24 * dir) & 255                          # :42
	e.add_to_group("spawned")
	host.add_child(e)
	_children.append(e)


## Spawner_Grunt_update.gml:1-30 + enemy_spawn_2.gml (SpGrA): every 128th
## g.counter1 frame, a free dl_gob1 slot and < 6 MoblB with state; _X =
## viewXC + viewW_ * sign_(rand() & 1) - 8 + 1, _Y = viewYT - 16 (xl/yt);
## hspd 0, vspd 32, facing dir_to_pc; then a view pinned at that side's room
## edge (g.view_at_rm_edge & 3 & dir8b(x > viewXC)) mirrors x about viewXC;
## HP_IDX 2; hspd 16 * facing; set_xy(x, viewYT + 168) -> yt = that - hh_.
func _tick_grunt(player) -> void:
	if GameObj.gcounter1 & 127:
		return
	if GameObj.available_update_idx_gob(32) == -1:
		return
	if _gm_count(func(c): return c is EnemyWalker \
			and (c as EnemyWalker).kind == EnemyWalker.Kind.GRUNT) >= 6:
		return
	var host := get_parent()
	if host == null:
		return
	var vxc := GmView.xc()
	var sx := vxc + (GmView.w >> 1) * (1 if (_rand() & 1) else -1) - 8 + 1
	var e = host._make_regular_enemy("MoblB", 1, sx, GmView.yt - 16)
	if e == null:
		return
	e.add_to_group("from_spawner")
	e.vspd = 32
	e.facing = 1 if e.xl < player.xl else -1           # dir_to_pc.gml
	var d := GameObj.gm_dims(e)
	var gx: int = e.xl + (d.x >> 1)                    # GM x (centre)
	var side_bit := 1 if gx > vxc else 2               # dir8b(x > viewXC())
	if GmView.view_at_rm_edge & 3 & side_bit:
		gx = vxc - (gx - vxc)                          # :21-25 mirror
		e.xl = gx - (d.x >> 1)
	e.cur_hp = int(e.own.get("hp", StatTables.hp_for(2)))                    # :26-27
	e.hspd = (16 * e.facing) & 255                     # :28
	e.yt = GmView.yt + 168 - (d.y >> 1)                # :29 set_xy(x, viewYT + 168)
	e.position = Vector2(e.xl, e.yt)
	e.add_to_group("spawned")
	host.add_child(e)
	_children.append(e)


## Spawner_Moby_update.gml:1-34 + enemy_spawn_2.gml: every 128th g.counter1
## frame, a free dl_gob1 slot and < 6 MobyA with state; _X = viewXC + 88 *
## sign_(rand() & 1) - 8, _Y = viewYT - 16; HP_IDX 3, hspd 0, vspd 32,
## facing dir_to_pc; raft crossing shifts x 80 px along the raft.
func _tick_moby(player) -> void:
	if GameObj.gcounter1 & 127:
		return
	if GameObj.available_update_idx_gob(32) == -1:
		return
	if _gm_count(func(c): return c is EnemyFloat \
			and (c as EnemyFloat).kind == EnemyFloat.Kind.MOBY) >= 6:
		return
	var host := get_parent()
	if host == null:
		return
	var sx := GmView.xc() + 88 * (1 if (_rand() & 1) else -1) - 8
	var e = host._make_regular_enemy("MobyA", 1, sx, GmView.yt - 16)
	if e == null:
		return
	e.add_to_group("from_spawner")
	e.cur_hp = int(e.own.get("hp", StatTables.hp_for(3)))                    # enemy_spawn_2:18-19
	e.facing = 1 if e.xl < player.xl else -1           # dir_to_pc.gml
	e.hspd = 0
	e.vspd = 32
	var raft := _live_raft()
	if raft != null and raft_crossing_active(raft.hspd, GmView.xl, solid_w << 3):
		e.xl += moby_raft_diff(int(e.facing), raft.hspd_dir)
		e.position.x = e.xl
	e.add_to_group("spawned")
	host.add_child(e)
	_children.append(e)

## GM Spawner_Bullet_update: a wall turret that fires a distance-indexed ballistic
## bolt AT Link -- but only when he is on the side it faces (is_facing_pc), within
## 224px, every 32 frames, and a global shot slot is free. The bolt's straight
## trajectory (hspd from BULLET_SPEEDS, vspd = downward drop) is picked by range so
## it meets Link's height. (Port gap fix: the old "projectile" kind fired a flat
## horizontal bolt that ignored his height and the turret's facing.)
func _tick_bullet(player) -> void:
	# Spawner_Bullet_update.gml:1-4: `ocs || g.counter1 & 31 || !is_facing_pc
	# || abs(pc.x - x) > 224 || avail_uidx_goc(32) == -1` -> exit. The turret is
	# the 16x16 placement sprite 531 (GameObjectData_Create.gml:783, origin 8,8):
	# x = xl + 8, y = yt + 8; ocs (GO_update_ocs, refreshed by GameObjectB_step
	# :7 before the update) must be 0 -- the whole turret on camera.
	if (GameObj.gcounter1 & 31) != 0:
		return
	var sxl := int(position.x)
	var syt := int(position.y)
	if GmView.ocs(sxl + 8, syt + 8, 16, 16) != 0:
		return
	var dir := 1 if (player.xl + 8) - (sxl + 8) > 0 else -1   # :5 _DIR = sign_(pc.x - x)
	if dir != facing_dir:                        # is_facing_pc.gml: dir_to_pc (xl < pc.xl)
		return
	if absi(player.xl - sxl) > 224:              # abs(pc.x - x) > 224
		return
	if not Projectile.pool_free(null):           # avail_uidx_goc(32) == -1
		return
	# goDist1.gml: byte-wrapped horizontal distance -> speed-table row
	var idx: int = ((player.xl & 255) + (255 - (sxl & 255)) \
		+ (1 if (player.xl >= 0 and player.xl <= 7) else 0)) & 255
	if idx & 128:                                # |dist| when pc is to the left
		idx ^= 255
	idx = (idx + 235 + (1 if dir >= facing_dir else 0)) & 255
	idx >>= 4
	if idx & 8:                                  # index >= 8: out of table range
		return
	# :19 GOC1_create(xl + 4, yt + 5, _DIR, projectile, projectile_ver, id,
	# PI_MOB_BLU): projectile_OBJ 233 = Bullet1 ver 1 (Spawner_Bullet_init2.gml
	# :1-2; objects_order 233), init_Bullet1.gml palette BLU, update_Bullet1
	# explodes on terrain and has no gravity (Projectile_update_1a only).
	var pr := Projectile.make("bullet1", sxl + 4, syt + 5, dir, solid_w << 3)
	pr.hspd = bullet_hspd(int(BULLET_SPEEDS[idx][0]), dir)
	pr.vspd = BULLET_SPEEDS[idx][1] & 255        # positive = downward (4.4)
	pr.vspd_adj = 0                              # straight line; the table IS the aim
	pr.solid = solid
	pr.solid_w = solid_w
	pr.solid_h = solid_h
	pr.z_index = RenderLayers.HOSTILE_PROJ       # GOC1 Bullet: Projectile_init.gml:5-6 -34
	pr.add_to_group("enemies")
	pr.add_to_group("spawned")
	pr.add_to_group("goc")                       # counts against the shared shot cap
	var host := get_parent()
	if host != null:
		host.add_child(pr)


## Spawner_Bullet_update.gml:22-29: `if (facing_dir) hspd = speed; else hspd =
## speed ^ 255` -- GML truthiness (> 0.5) makes facing -1 false, and the left
## shot is the ONE'S complement: 255 - speed = -(speed + 1), one unit faster
## than a negation.
static func bullet_hspd(speed: int, dir: int) -> int:
	if dir > 0:
		return speed & 255
	return (speed ^ 255) & 255



## Spawner_NPC_update.gml:1-42: counter = (counter + 1) & 255, acts at 0;
## every NPC with state counts against LIMIT 8 (init2:1); _VER = (rand() &
## 3) + 1; _dir from Input.held & 3, else _VER - 1, then `& 1` -> -1 / +1.
## :31 `if (!_dir)` -- GM truthiness is > 0.5, so _dir -1 is FALSY and takes
## the right edge _xl = viewXR() - 1 + 8 (walking left); _dir +1 -> viewXL -
## 32. _yt = get_ground_y(_xl + 8, cam_yb_max() - 8, -1, .., 3) - 32 (:39-41),
## and the NPC's own create snaps y = get_ground_y(x, yt, 1, yt, 3) - hh_
## (:174-177; set_xy -> yt = that - 16).
func _tick_townsfolk(player) -> void:
	counter = (counter + 1) & 255
	if counter:
		return
	var host := get_parent()
	if host == null or not host.has_method("spawn_townsperson"):
		return
	var npcs := 0
	for c in host.get_children():
		if c is NPC and not c.is_queued_for_deletion():
			npcs += 1
	if npcs >= NPC_LIMIT:
		return
	var ver := (_rand() & 3) + 1
	var d := GameInput.held & 3
	if not d:
		d = ver - 1
	d &= 1
	var dir := -1 if d else 1
	var sx := (GmView.xl + GmView.w - 1 + 8) if dir < 1 else (GmView.xl - 32)
	var y0 := GmView.cam_yb_max() - 8
	var sy := GameObj.get_ground_y(solid, solid_w, solid_h, sx + 8, y0, -1, y0, 3) - 32
	var cy := GameObj.get_ground_y(solid, solid_w, solid_h, sx + 8, sy, 1, sy, 3) - 16
	if _soak_spawn_log():
		print("SOAK_SPAWN kind=townsfolk x=%d yt=%d dir=%d ver=%d view_xl=%d view_w=%d frame_gc=%d"
			% [sx, cy - 16, dir, ver, GmView.xl, GmView.w, GameObj.gcounter1])
	host.spawn_townsperson(sx, cy - 16, dir, ver)


const NPC_LIMIT := 8         # Spawner_NPC_init2.gml:1

static var _soak_log := -1


## Soak instrument (not GM): `--soak-spawns` prints one SOAK_SPAWN line per
## spawner emit so headless runs can show where spawns land.
static func _soak_spawn_log() -> bool:
	if _soak_log < 0:
		_soak_log = 1 if "--soak-spawns" in OS.get_cmdline_user_args() else 0
	return _soak_log == 1

func _emit(player):
	var host := get_parent()
	if host == null:
		return null
	match kind:
		"bubble":         # Spawner_PoisonBubble: projectile_OBJ 242 = RisingBubble
			# ver 1 (Spawner_PoisonBubble_init2.gml:1-2; objects.json[242]),
			# created by GOC1_create (Spawner_PoisonBubble_update.gml:29).
			# init_RisingBubble.gml:5-10 sets hspd 4 / vspd 228 / facing 1 /
			# despawn_offscreen_hor 0 -- all in Projectile.make("risingbubble").
			# irandom / choose are GM's ENGINE rng (not the rand() LFSR):
			# GmEngineRng. :12 irandom(viewW); :25 choose(_Y1, _Y2) (coin 1 = _Y2)
			var dx := _bubble_x_change(player)
			var xl0 := bubble_spawn_xl(GmView.xl, GmEngineRng.irandom(GmView.w), dx)
			var from_top := false
			if (spawn_dir_options & 12) == 12:
				from_top = bubble_from_top(spawn_dir_options, int(GmEngineRng.choose([0, 1])))
			else:
				from_top = bubble_from_top(spawn_dir_options, 0)
			var pr := Projectile.make("risingbubble", xl0, bubble_spawn_yt(from_top), 1, solid_w << 3)
			if from_top:
				pr.vspd = FixedMath.abs8b(pr.vspd)       # :48-51 vspd = abs8b(vspd)
			pr.solid = solid
			pr.solid_w = solid_w
			pr.solid_h = solid_h
			pr.z_index = RenderLayers.FRONT_OF_TILES   # init_RisingBubble.gml:3: last tile depth (FG8) - 1
			pr.add_to_group("enemies")
			pr.add_to_group("spawned")
			pr.add_to_group("goc")
			host.add_child(pr)
			return pr
	return null



## Spawner_PoisonBubble_update.gml:1-11: own counter (counter + 1) & 255,
## every 32nd; a free GOC slot.
func _tick_bubble(player) -> void:
	if not _bubble_init:
		_bubble_init = true
		_pc_xl_prev = player.xl
		if SaveGame.setting("_Randomize_Enemy_Spawner"):
			spawn_dir_options = int(GmEngineRng.choose([4, 8, 12]))   # init2:11 choose(4, 8, 12) (engine rng)
	# PC x_change (updateX.gml:23 accumulates the frame's moves; reset at
	# g_Step_A1.gml:2): the spawner steps after the PC, so the PC's xl delta
	# since this spawner's previous step is that frame's x_change.
	_pc_dx = player.xl - _pc_xl_prev
	_pc_xl_prev = player.xl
	counter = (counter + 1) & 255
	if (counter & 31) != 0:
		return
	if not Projectile.pool_free(null):
		return
	_emit(player)

var spawn_dir_options := 4      # Spawner_PoisonBubble_init2.gml:8 SpawnDir_OPTIONS
var _bubble_init := false
var _pc_xl_prev := 0
var _pc_dx := 0


func _bubble_x_change(_player) -> int:
	return _pc_dx


## round8.gml: ((v >> 3) << 3) + ((v & 4) << 1) -- nearest multiple of 8,
## halves up. _XL = viewXL + irandom(viewW) + 96 * sign(pc.x_change).
static func bubble_spawn_xl(view_xl: int, rnd: int, pc_x_change: int) -> int:
	var v := view_xl + rnd + 96 * signi(pc_x_change)
	return ((v >> 3) << 3) + ((v & 4) << 1)


## yt of the spawned bubble: bottom edge viewYB - hh_ (origin) - yoff 8, or
## the top edge viewYT + hh_ - 8 = viewYT.
static func bubble_spawn_yt(from_top: bool) -> int:
	if from_top:
		return GmView.yt
	return GmView.yb() - 16


## Spawner_PoisonBubble_update.gml:35-46: (opts & 12) == 12 -> choose(Y1, Y2)
## (`coin` 1 = Y2); else opts & 4 -> Y1 (bottom); else Y2 (top).
static func bubble_from_top(opts: int, coin: int) -> bool:
	if (opts & 12) == 12:
		return coin == 1
	return (opts & 4) == 0


## GM `with (<obj>) _count += sign(state)` (Spawner_Bago/Grunt/Moby/Boggnipp
## _update.gml:9-13): every instance of the object in the room whose state is
## nonzero -- placed or spawned, alive or still in EXPLODE/DROP -- counts.
## `pred` picks the object; the host's children are the room population.
func _gm_count(pred: Callable) -> int:
	var host := get_parent()
	if host == null:
		return 0
	var n := 0
	for c in host.get_children():
		if not pred.call(c) or c.is_queued_for_deletion():
			continue
		if c is GameObj and (c as GameObj)._death_done:
			continue
		n += 1
	return n



## GM Spawner_Drop_update (task #204): ver 1 = the Drop (obj 235; `control =
## _RAND & 7` -- the 1-in-8 BLUE drip converts on landing), ver 2 = a Flame1
## fire-drip (obj 238, TIMING 256 with counter pre-set to 192, init2:183-191),
## ver 3 = 50/50 per shot (irandom(1), GM's built-in RNG). `_Luck` is authored
## nowhere -> _CHANCE 7.
##  - activation (:2-9): the init2:192-209 latch -- the spawn centre inside
##    the view grown by SPAWN_DIST1 8 + the half size 8, else the steady-state
##    qual_spawn_3a (main's static) each update until it passes. (init2:195's
##    string_pos(dk_spawn, "_PRIO") searches "_PRIO" FOR the key -- never true.)
##  - :10-14 own counter (counter + 1) & 255; acts when counter & (TIMING-1)
##    is 0; :15-19 a free GOC slot; :20 _RAND = rand() at this spawner's slot.
func _tick_drop(player) -> void:
	if _drip_tex != null:
		_drip_paint()
	var sxl := int(position.x)
	var syt := int(position.y)
	if not _drop_init:
		_drop_init = true
		if emit_ver == 2:
			counter = 256 - 64                          # init2:188-191 max(0, TIMING - 64)
		var dx := 8 + 8                                 # SPAWN_DIST1_X 8 + ww_ 8 (g_Create:1174)
		var dy := 8 + 8
		var cx := sxl + 8
		var cy := syt + 8
		var rx := GmView.xl - dx
		var ry := GmView.yt - dy
		_drop_active = cx >= rx and cx < rx + GmView.w + (dx << 1) \
			and cy >= ry and cy < ry + GmView.h + (dy << 1)
	if not _drop_active:
		var host0 := get_parent()
		if host0 != null and host0.has_method("qual_spawn_3a"):
			_drop_active = host0.qual_spawn_3a(sxl, 8, syt, 8, 0)
	if not _drop_active:
		return
	var timing := 256 if emit_ver == 2 else 64
	counter = (counter + 1) & 255
	if counter & (timing - 1):
		return
	if not Projectile.pool_free(null):
		return
	var rnd := _rand()
	if (rnd & 14) == 0:                              # !(_RAND & (_CHANCE << 1))
		counter = (counter + timing) & 255           # :24 (TIMING >> luck)
	var px := sxl + 4                                # _XX = xl + 4
	var py := syt + 2 + (1 if (px & 255) < 4 else 0) # DROP_YOFF
	var pkind := "dripdrop"
	if emit_ver == 2 or (emit_ver == 3 and GmEngineRng.irandom(1) == 0):
		pkind = "flame1"                             # ver 3: !irandom(1) -> Flame1 (engine rng, :30)
	var pr := Projectile.make(pkind, px, py, facing_dir, solid_w << 3)
	pr.hspd = 0                                      # :46-47
	pr.vspd = 0
	pr.solid = solid
	pr.solid_w = solid_w
	pr.solid_h = solid_h
	# :45 GO_depth_init(Projectile_DEPTH) = spawner -24 minus 1 = -25
	pr.z_index = RenderLayers.GOB - 1
	if pkind == "dripdrop":
		pr.control = rnd & 7                         # :50 (_RAND & _CHANCE)
		if pr.control == 0:
			pr.apply_mob_palette("BLU")              # usd_Drop:3-10 (live drip)
	pr.add_to_group("enemies")
	pr.add_to_group("spawned")
	pr.add_to_group("goc")
	var host := get_parent()
	if host != null:
		host.add_child(pr)


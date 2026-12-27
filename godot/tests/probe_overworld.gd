extends SceneTree
## Headless overworld probe: typed walkability, swamp slow, directional cave/town
## entry, and terrain-encounter room selection -- all deterministic, no rendering.
## Run: godot --headless --path . -s tests/probe_overworld.gd

var fails := 0


func check(cond: bool, msg: String) -> void:
	if cond:
		print("  OK   ", msg)
	else:
		printerr("  FAIL ", msg)
		fails += 1


func _load(path: String) -> Variant:
	var f := FileAccess.open(path, FileAccess.READ)
	return JSON.parse_string(f.get_as_text()) if f != null else null


func _goto(rms: Dictionary, room: String, exit_name: String) -> String:
	for e in rms.get(room, {}).get("exits", []):
		if str(e.get("name", "")) == exit_name:
			return str(e.get("goto", "<null>"))
	return "<missing>"


func _init() -> void:
	seed(1337)
	# save-file traffic sandbox (W4 slot axis): probe saves/loads must never
	# touch the player's real user://save_*.json (or suppress the one-time
	# save.json -> slot-1 migration by creating slot files first).
	DirAccess.make_dir_recursive_absolute("user://probe_slots")
	SaveGame.dir = "user://probe_slots/"
	# main.tscn's _ready reads the preferences (OptionsMenu.load_prefs): point it
	# at a probe file that does not exist, never at the player's own
	OptionsMenu.prefs_path = "user://probe_slots/preferences_ow.json"
	DirAccess.remove_absolute(OptionsMenu.prefs_path)
	if _part() == 2:
		_w5m_main_checks.call_deferred()
		return
	var owt: Dictionary = _load("res://data/ow_tile_data/ow_tsrc.json")
	var solid := Marshalls.base64_to_raw(str(owt["solid"]))
	var tiles := Marshalls.base64_to_raw(str(owt["cells"]))
	var world: Dictionary = _load("res://data/ow_world.json")
	var enc: Dictionary = _load("res://data/ow_encounters.json")
	var spawns: Dictionary = _load("res://data/spawns.json")

	print("== TYPED WALKABILITY (OWPlayer.cell_blocked) ==")
	var op := OWPlayer.new()
	op.typed_solid = solid
	op.tsrc_tiles = tiles
	op.grid_w = 256
	op.grid_h = 256
	Player.items = 0                                   # no boots
	check(not op.cell_blocked(40, 75), "walkable land is open")
	check(op.cell_blocked(40, 40), "deep water blocks without boots")
	# W3 boots fix: type 2 is ONLY the 410 solid dg_ChangeTiles_Boots members
	# (Overworld_tile_change_2a; Item_update_1:50 + g_Room_Start:623) — the
	# rest of the ocean stays solid EVEN WITH BOOTS (the exploit is closed).
	Player.items = 8                                   # ITM_BOOT (gmx:16160)
	check(not op.cell_blocked(48, 48),
		"owt_ member cell $3030 (48,48) opens with boots")
	check(op.cell_blocked(47, 48),
		"owt_ ADJACENT non-member deep water (47,48) blocks WITH boots")
	check(op.cell_blocked(40, 40),
		"owt_ open-ocean cell (40,40) blocks WITH boots (exploit closed)")
	Player.items = 0
	check(op.cell_blocked(48, 48), "owt_ member cell blocks without boots")
	check(not op.cell_blocked(150, 137),
		"owt_ outlier $8996 (150,137) is walkable land WITHOUT boots " +
		"(dg_solid_def 0; the event only repaints its art)")
	check(op.cell_blocked(-1, 5) and op.cell_blocked(999, 5), "out-of-bounds blocks")
	check(op._swamp(41, 107), "swamp cell flagged (slow)")
	check(not op._swamp(40, 75), "plain land not swamp")
	op.free()

	print("== ACCESS_RM: directional entry gate ==")
	# town cell 86,93 (Rauru) hosts TWO merged exit objects (GM writes the
	# per-direction dm keys per object, Overworld_init_data_1:913-928): walking
	# R/D enters the LEFT street (_TownA_01 "20 FF 20 FF"); walking L/U the
	# RIGHT one (_TownA_02 "FF 10 FF 10") -- the t12 "can't enter a town from
	# the left" fix (the old dict-by-cell extraction clobbered object 1).
	var tc: Dictionary = world["cells"]["86,93"]
	check(str(tc["room"]) == "_TownA_2", "town cell room id (last object)")
	var acc: Array = tc["access_rm"]
	check(str(acc[0]) == "_TownA_120" and str(acc[2]) == "_TownA_120",
		"walking Right/Down enters the LEFT street (merged slot)")
	check(str(acc[1]) == "_TownA_210" and str(acc[3]) == "_TownA_210",
		"walking Left/Up enters the RIGHT street")
	var accr: Array = tc.get("access_room", [])
	check(accr.size() == 4 and str(accr[0]) == "_TownA_1" \
		and str(accr[1]) == "_TownA_2",
		"per-slot owning rooms (GM derives the room from the exit name)")
	# the exit name exists in spawn_db so travel can land on it
	var found := false
	for e in spawns["rooms"].get("_TownA_2", {}).get("exits", []):
		if str(e.get("name", "")) == "_TownA_210":
			found = true
	check(found, "_TownA_210 exit exists in spawn_db")

	print("== CAVE TUNNEL: exit -> return cell (two-mouth caves) ==")
	# WestA_007 is a tunnel: two OW cells, each referencing a DIFFERENT room exit.
	# Leaving through an exit must return to the cell that references THAT exit --
	# so walking out the far edge lands on the far mouth, not the entrance.
	# Build the same exit-name -> OW-cell index Main uses in _travel_to_ow.
	var exit_to_cell := {}
	for k in world["cells"]:
		for a in world["cells"][k].get("access_rm", []):
			if a != null and not exit_to_cell.has(str(a)):
				var p := str(k).split(",")
				exit_to_cell[str(a)] = Vector2i(int(p[0]), int(p[1]))
	# the room's two OW exits (opposite edges: 16=RIGHT, 32=LEFT)
	var w7: Array = spawns["rooms"].get("_WestA_7", {}).get("exits", [])
	var right_exit := ""
	var left_exit := ""
	for e in w7:
		if str(e.get("goto", "")) == "OW" and int(e.get("num", 0)) & 16:
			right_exit = str(e.get("name", ""))
		elif str(e.get("goto", "")) == "OW" and int(e.get("num", 0)) & 32:
			left_exit = str(e.get("name", ""))
	check(right_exit == "_WestA_710" and left_exit == "_WestA_720", "cave has two opposite OW exits")
	check(exit_to_cell.get(right_exit) == Vector2i(95, 85), "RIGHT exit returns to east mouth 95,85")
	check(exit_to_cell.get(left_exit) == Vector2i(86, 77), "LEFT exit returns to west mouth 86,77")
	check(exit_to_cell.get(right_exit) != exit_to_cell.get(left_exit), "the two exits return to different cells")

	print("== PALACE ENTRY: landing-marker guard + exit-name resolution ==")
	# Parapa Palace OW cell shares its tile with a landing-only marker (_AccessRm
	# "0"); the marker must NOT clobber the real entry (GM init_data_1:854 guard).
	var pc: Dictionary = world["cells"].get("100,60", {})
	check(str(pc.get("room", "")) == "_PalcA_00", "Parapa cell resolves to _PalcA_00")
	check(int(pc.get("open", 0)) == 1, "Parapa entrance is open")
	check(str((pc.get("access_rm", []) as Array)[0]) == "_PalcA_0020", "entry exit name matches spawn_db (_PalcA_0020)")
	check(spawns["rooms"].has("_PalcA_00"), "_PalcA_00 room exists in spawn_db")
	# every palace A-H OW cell must resolve to a real room with a usable exit name
	var palace_ok := 0
	for k in world["cells"]:
		var v: Dictionary = world["cells"][k]
		var rm := str(v.get("room", ""))
		if not rm.begins_with("_Palc"):
			continue
		if spawns["rooms"].has(rm):
			palace_ok += 1
	check(palace_ok >= 6, "all palace OW cells resolve to real rooms (%d)" % palace_ok)

	print("== BIOME -> ENCOUNTER ROOM (GM table) ==")
	# assert the GM's exact biome-room mappings survived extraction
	var rooms: Dictionary = enc["rooms"]
	check(str(rooms.get("_Rm_FIELD_WestA_01")) == "_WestA_22", "FIELD/WestA -> _WestA_22")
	check(str(rooms.get("_Rm_SWAMP_WestA_01")) == "_WestA_30", "SWAMP/WestA -> _WestA_30")
	check(str(rooms.get("_Rm_DESER_EastA_01")) == "_EastA_1D", "DESER/EastA -> _EastA_1D")
	var field_tiles := PackedInt32Array(enc["biome_tiles"]["_FIELD"])
	var swamp_tiles := PackedInt32Array(enc["biome_tiles"]["_SWAMP"])
	check(field_tiles == PackedInt32Array([32, 33, 34, 35]), "FIELD tile mask")
	check(swamp_tiles == PackedInt32Array([56, 57, 58, 59]), "SWAMP tile mask")
	# REGRESSION: JSON parses numbers as floats and `in`/has() use strict type
	# comparison, so an int tile never matches the raw float mask (32 in [32.0] ==
	# false). Main coerces the masks to PackedInt32Array at load; assert that the
	# coercion is what makes the biome lookup work -- without it, no encounter fires.
	var tile_int := 32
	check(not (tile_int in enc["biome_tiles"]["_FIELD"]), "raw JSON float mask misses int tile (the bug)")
	check(tile_int in field_tiles, "coerced int mask matches int tile (the fix)")
	# every encounter-room the table names must exist in spawn_db
	var miss := 0
	for v in rooms.values():
		if not spawns["rooms"].has(str(v)):
			miss += 1
	check(miss == 0, "all %d encounter rooms resolve in spawn_db" % rooms.size())

	print("== STRONG-ENCOUNTER SPAWN FLAG ==")
	var strong := 0
	for t in spawns["tiles"].values():
		for s in t.get("spawns", []):
			if s.get("strong"):
				strong += 1
	check(strong > 0, "strong-encounter spawns flagged (%d)" % strong)

	print("== OW MOVEMENT CADENCE (Overworld_Step:284-286, move_SYS=1) ==")
	# MOVE_SPD_1 = 1 -> a move-frame EVERY frame = 1.0 px/f (16 frames per tile)
	var wp := OWPlayer.new()
	wp.typed_solid = solid
	wp.tsrc_tiles = tiles
	wp.grid_w = 256
	wp.grid_h = 256
	wp.place_cell(Vector2i(40, 75))                    # open land (checked above)
	GameInput.force_held = GameInput.R
	GameInput.poll()
	var t16 := 0
	for i in 16:
		wp.tick()
		t16 += 1
		if wp.arrived:
			break
	check(t16 == 16 and wp.arrived, "normal terrain: 16 frames per tile (1.0 px/f)")
	check(int(wp.pos.x) == (41 << 4), "landed exactly one cell right (integer px)")
	check(wp.step_counter == 16, "pc_step_counter ticks once per move-frame")
	# swamp (tsrc 56-59): MOVE_SPD_2 = 2 -> every 2nd frame = 32 frames per tile
	var sw := Vector2i(-1, -1)
	for cx in range(1, 255):
		for cy in range(1, 255):
			var tv := int(tiles[2 * (cx * 256 + cy)])
			if tv >= 56 and tv <= 59 and solid[cx * 256 + cy] == 0 \
					and solid[(cx + 1) * 256 + cy] == 0:
				var t2 := int(tiles[2 * ((cx + 1) * 256 + cy)])
				if t2 >= 56 and t2 <= 59:
					sw = Vector2i(cx, cy)
					break
		if sw.x >= 0:
			break
	check(sw.x >= 0, "found a swamp cell pair on the map")
	if sw.x >= 0:
		# Overworld_Step.gml:285 `!(g.counter1 & (move_spd - 1))` reads the global
		# counter1 (stepped at frame END, g_Step.gml:79): 16 move-frames on even
		# counts -> the last is tick 31 from an even start, 32 from an odd one
		var keep_gc := GameObj.gcounter1
		for start in [0, 1]:
			wp.place_cell(sw)
			wp._target = Vector2.INF
			GameObj.gcounter1 = start
			var t32 := 0
			for i in 40:
				wp.tick()
				GameObj.gcounter1 = (GameObj.gcounter1 + 1) & 255
				t32 += 1
				if wp.arrived:
					break
			check(t32 == 31 + start,
				"swamp: 2 frames/px on counter1's even frames, start %d -> tick %d (got %d)" % [
				start, 31 + start, t32])
		GameObj.gcounter1 = keep_gc
	GameInput.force_held = 0
	GameInput.poll()
	wp.free()

	print("== ENCOUNTER COMPOSITION TABLE (Overworld_Create:293-314) ==")
	var mconsts: Dictionary = load("res://scripts/main.gd").get_script_constant_map()
	check(mconsts.get("_ENC_TABLE") == [[1, 2, 1, 1], [1, 1, 1, 2], [2, 1, 2, 1], [1, 4, 1, 4]],
		"4x4 type table matches GM (W=1 S=2 F=4; no 'none' outcome)")
	check(mconsts.get("_ENC_DURATION") == {"_FIELD": 10, "_DESER": 10, "_BEACH": 10,
		"_FORES": 24, "_SWAMP": 24, "_CEMET": 48, "_VOLCA": 48},
		"instance durations match Overworld_Create:275-287")

	print("== BLOB BEHAVIOR (Overworld_enc_inst_update VER 2) ==")
	var pl2 := OWPlayer.new()
	pl2.pos = Vector2(1600, 1600)                     # PC centre = (1608, 1608)
	var bl := OWMonster.make(false)
	bl.slot = 0
	# catch box = 10x16 PC-centred point-in-rect (ENC_TRIG_HB, Overworld_Create:177)
	bl.pos = Vector2(1608 + 4, 1608 + 7)
	check(bl.tick_blob(pl2, 1), "point at +4,+7 is inside the 10x16 catch box")
	bl.pos = Vector2(1608 + 5, 1608)
	check(not bl.tick_blob(pl2, 1), "point at +5 x is OUTSIDE (half-width 5)")
	bl.pos = Vector2(1608, 1608 + 8)
	check(not bl.tick_blob(pl2, 1), "point at +8 y is OUTSIDE (half-height 8)")
	# homing: within 2 tiles on an axis at a re-aim frame (frame >= 64, &15 == 0)
	GmRandom.seed_now()
	bl.pos = Vector2(1608 + 20, 1608 + 100)           # dx 20 <= 32 -> hunt
	bl.tick_blob(pl2, 64)
	check(bl.dir_y == -1 and bl.dir_x == 0 and not bl.used_random,
		"blob within 2 tiles homes along the dominant axis")
	# far on BOTH axes -> RandomOG wander (single axis)
	bl.pos = Vector2(1608 + 100, 1608 + 100)
	bl.tick_blob(pl2, 64)
	check(bl.used_random and (bl.dir_x == 0) != (bl.dir_y == 0),
		"blob far on both axes wanders one random axis")
	# fairies never home
	var fy := OWMonster.make(false)
	fy.fairy = true
	fy.slot = 1
	fy.pos = Vector2(1608 + 10, 1608 + 100)
	fy.tick_blob(pl2, 64)
	check(fy.used_random, "fairy blobs never home (ENC_FARY excluded)")
	# the homing target is ow_pc_xy = the view-centre 8px cell = Link's CENTRE
	# (Overworld_enc_inst_update.gml:12-13), (1608,1608) here -- not his top-left.
	# Blob at (1604,1611): dx = 1608-1604 = 4, dy = 1608-1611 = -3 -> |dx| >= |dy|
	# -> x axis, sign_(1604 < 1608) = +1 (:118-121). A top-left target (1600,1600)
	# would give dx -4 / dy -11 -> up.
	bl.pos = Vector2(1604, 1611)
	bl.tick_blob(pl2, 64)
	check(bl.dir_x == 1 and bl.dir_y == 0,
		"w5m_ blobs home on Link's centre (ow_pc_xy), got dir (%d,%d)" % [bl.dir_x, bl.dir_y])
	# escape valve (:228-233): undo the step, heading = sign_(pc < blob) on the
	# centre too: x back to 1604, sign_(1608 < 1604) = -1 -> dir -1, x 1603
	bl.pos = Vector2(1605, 1658)
	bl.dir_x = 1
	bl.dir_y = 0
	bl.flip_away(pl2)
	check(bl.dir_x == -1 and int(bl.pos.x) == 1603,
		"w5m_ the escape valve turns a blob away from Link's centre (dir %d x %d)" % [bl.dir_x, int(bl.pos.x)])
	pl2.free()
	bl.free()
	fy.free()

	print("== TOWN CONNECTIONS (Backside return goto, Wave-1 extractor fix) ==")
	var rms: Dictionary = spawns["rooms"]
	# Mido heart house 089 (_TownA_6F): its LEFT exit returns to the 030 street
	# door 2 (_TownA_A02) and its RIGHT exit pairs to its own left (_TownA_6F20).
	# The t6 bug had these leaking _TownA_600 / _WestA_4A10 from the Saria house.
	check(_goto(rms, "_TownA_6F", "_TownA_6F20") == "_TownA_A02",
		"089 LEFT returns to Mido street door 2 (_TownA_A02)")
	check(_goto(rms, "_TownA_6F", "_TownA_6F10") == "_TownA_6F20",
		"089 RIGHT pairs to its own left (_TownA_6F20)")
	# round trip: 030 door 2 (_TownA_A02) points into 089's left exit
	check(_goto(rms, "_TownA_A", "_TownA_A02") == "_TownA_6F20",
		"030 door 2 -> 089 (round trip closes)")
	# negative soak: the Saria island pair 004<->085 was always correct (literal
	# gotos) and must stay unchanged after the fix.
	check(_goto(rms, "_TownA_6", "_TownA_600") == "_TownA_4410",
		"004 door 0 -> 085 still correct (negative soak)")
	check(_goto(rms, "_TownA_44", "_TownA_4410") == "_TownA_600",
		"085 RIGHT -> 004 door 0 still correct (negative soak)")

	print("== FLUTE (Phase 7: Overworld_Step:271-335, 503-573) ==")
	var flute: Dictionary = _load("res://data/ow_flute.json")
	var rds: Array = flute["river_devils"]
	check(rds.size() == 1, "flt_ ow_flute.json: exactly 1 River-Devil row " +
		"(indexed _OWRC_River_Devil01; the g_Room_Start:643-649 loop breaks at 02)")
	var frd: Dictionary = rds[0]
	check(int(frd.owrc) == 0x8A8D and int(frd.clm) == 141 and int(frd.row) == 138,
		"flt_ river devil owrc $8A8D = clm 141, row 138")
	check(int(frd.banish_tile) == 0xB3 and int(frd.banish_tset) == 4,
		"flt_ banish tile = authored under-tile $04B3 = TSRC_BRDG1B $B3/ts4 " +
		"(gmx:16835-16836 $B2+1; Overworld_Step:527-533)")
	check(int(frd.fallback_path_tsrc) == ((4 << 8) | 0xD4) \
			and int(frd.fallback_bridge_tsrc) == ((4 << 8) | 0xB3),
		"flt_ fallbacks: TSRC_PATH02 $D4 default / TSRC_BRDG1B $B3 (gmx:16832,16836)")
	var fte: Dictionary = flute["three_eye"]
	check(int(fte.owrc) == 0xABAC and int(fte.clm) == 172 and int(fte.row) == 171 \
			and int(fte.open) == 0,
		"flt_ Three-Eye-Rock owrc $ABAC = clm 172, row 171, authored closed " +
		"(MK_OWRC_PAL_THRE1, gmx:16847)")
	check(int(fte.palace_tile) == 0x91 and int(fte.palace_tset) == 4,
		"flt_ reveal tile = TSRC_PALA02+1 = $91/ts4 (Overworld_Step:562)")
	check(str(fte.room) == "_PalcF_00" and int(fte.trigger_row) == 169,
		"flt_ reveal opens _PalcF_00; trigger stands 2 rows north (:549-550)")

	# live behavior: drive an OWPlayer over COPIES of the real grids
	OWPlayer.ow_reset_session()
	var fsolid := solid.duplicate()
	var ftiles := tiles.duplicate()
	var fp := OWPlayer.new()
	fp.typed_solid = fsolid
	fp.tsrc_tiles = ftiles
	fp.grid_w = 256
	fp.grid_h = 256
	check(fp.move_dir == 1, "flt_ pc_dir inits RIGHT $1 (Overworld_Create:160)")
	check(OWPlayer.FLUTE_DURATION1 == 144,
		"flt_ FLUTE_DURATION1 = $88+$8 = 144 (Overworld_Create:217)")
	# no flute item -> Attack is inert (:273 f.items&ITM_FLUT)
	fp.place_cell(Vector2i(141, 137))            # path north of the river devil
	Player.items = 0
	GameInput.force_held = GameInput.B
	GameInput.poll()
	fp.tick()
	check(fp.flute_timer == 0, "flt_ Attack without ITM_FLUT ($10, gmx:16161) is inert (:273)")
	GameInput.force_held = 0
	GameInput.poll()
	# a move committed the same frame wins (:117 `!dest_dist && Input.pressedC`)
	Player.items = 16                            # ITM_FLUT
	fp.place_cell(Vector2i(141, 136))            # open grass; (141,137) south is open
	GameInput.force_held = GameInput.D | GameInput.B
	GameInput.poll()
	fp.tick()
	check(fp.flute_timer == 0 and fp.moving,
		"flt_ standing-still required: a same-frame move commit wins (:117)")
	GameInput.force_held = 0
	GameInput.poll()
	for i in 20:                                 # finish the committed step
		fp.tick()
		if fp.arrived:
			break
	check(fp.cell() == Vector2i(141, 137) and fp.move_dir == 4,
		"flt_ landed on 141,137 facing DOWN (pc_dir 4 = the river-devil side)")
	# the real press: 144-frame tune, frozen throughout, effect on tick 144
	GameInput.force_held = GameInput.B
	GameInput.poll()
	fp.tick()
	check(fp.flute_timer == 143,
		"flt_ tune = round(2.2629s*60)+8 = 144 frames, decremented same-frame " +
		"-> 143 after the press tick (Overworld_Step:332,505)")
	GameInput.force_held = GameInput.U           # held direction must be ignored
	GameInput.poll()
	var fpos := fp.pos
	for i in 10:
		fp.tick()
	check(fp.pos == fpos and fp.move_dir == 4 and fp.flute_timer == 133,
		"flt_ frozen while flute_timer > 0: held U ignored, pc_dir unchanged (:10,24-30)")
	GameInput.force_held = 0
	GameInput.poll()
	var rdi := 141 * 256 + 138
	for i in 132:
		fp.tick()
	check(fp.flute_timer == 1 and int(ftiles[2 * rdi]) == 0xF9,
		"flt_ tile untouched until the tune ends (tick 143: still monster $F9)")
	fp.tick()                                    # tick 144 since the press
	check(fp.flute_timer == 0 and int(ftiles[2 * rdi]) == 0xB3 \
			and int(ftiles[2 * rdi + 1]) == 4 and int(fsolid[rdi]) == 0,
		"flt_ banish on tick 144: faced cell -> bridge $B3/ts4 + solid 0 " +
		"(:520-537; tile_change_1a solid defaults 0)")
	# second flute at the same spot: state cleared -> the tune is a no-op
	GameInput.force_held = GameInput.B
	GameInput.poll()
	fp.tick()
	GameInput.force_held = 0
	GameInput.poll()
	for i in 143:
		fp.tick()
	check(fp.flute_timer == 0 and int(ftiles[2 * rdi]) == 0xB3 and int(fsolid[rdi]) == 0,
		"flt_ re-flute is a no-op: River_Devil_State cleared (:522); no target -> tune only")
	# Three-Eye-Rock reveal: stand 2 rows north of $ABAC (:549-554)
	var tei := 172 * 256 + 171
	fp.place_cell(Vector2i(172, 169))
	GameInput.force_held = GameInput.B
	GameInput.poll()
	fp.tick()
	GameInput.force_held = 0
	GameInput.poll()
	for i in 143:
		fp.tick()
	check(int(ftiles[2 * tei]) == 0x91 and int(ftiles[2 * tei + 1]) == 4 \
			and int(fsolid[tei]) == 0,
		"flt_ reveal: the cell 2 SOUTH -> palace TSRC_PALA02+1 $91/ts4 + solid 0 (:549-564)")
	check(OWPlayer.flute_three_eye_is_open(), "flt_ Open latch set (:558)")
	# reveal fires once: poke the rock back; the !Open gate must block (:553-554)
	ftiles[2 * tei] = 0x24
	GameInput.force_held = GameInput.B
	GameInput.poll()
	fp.tick()
	GameInput.force_held = 0
	GameInput.poll()
	for i in 143:
		fp.tick()
	check(int(ftiles[2 * tei]) == 0x24,
		"flt_ reveal is once-only: the !Open gate blocks a repeat (:553-554)")
	# town/dungeon-transit reset (g_Room_Start:610-649)
	OWPlayer.ow_reset_session(ftiles, fsolid)
	check(int(ftiles[2 * rdi]) == 0xF9 and int(ftiles[2 * rdi + 1]) == 5 \
			and int(fsolid[rdi]) == 1,
		"flt_ transit reset restores the river devil $F9/ts5 solid 1 (g_Room_Start:621-622)")
	check(not OWPlayer.flute_three_eye_is_open(),
		"flt_ transit reset re-hides the palace: _Open -> _Open_Default (g_Room_Start:627-640)")
	fp.place_cell(Vector2i(141, 137))            # pc_dir still 4 (down)
	GameInput.force_held = GameInput.B
	GameInput.poll()
	fp.tick()
	GameInput.force_held = 0
	GameInput.poll()
	for i in 143:
		fp.tick()
	check(int(ftiles[2 * rdi]) == 0xB3,
		"flt_ River_Devil_State re-armed by the reset (:643-649): banish works again")
	# negative pin: the Tornado01 warp is randomizer-only and NOT ported
	check(not ("Warp_state" in fp) and not ("Warp_timer" in fp) \
			and not ("Warp_owrc" in fp),
		"flt_ negative: no Tornado01/warp state on OWPlayer (randomizer-only, " +
		"Overworld_Step:277-288 g.Rando_FLUTE_WARPING)")
	Player.items = 0
	GameInput.force_held = 0
	GameInput.poll()
	OWPlayer.ow_reset_session()
	fp.free()

	print("== QPA: self-latching shortcut exits (QP1, Exit_construct:73-94) ==")
	var MainScript := load("res://scripts/main.gd")
	var latch_map: Dictionary = MainScript.get_script_constant_map().get("LATCH_EXITS", {})
	check(latch_map.get("_TownA_A01") == "_MidoChurch_Open"
		and latch_map.get("_TownA_1900") == "_FastTravel02_Open"
		and latch_map.get("_WestA_4000") == "_FastTravel03_Open",
		"LATCH_EXITS maps the 3 exits to GM dm_quests keys (§1.4 / dm_rm[<dk>_Exit_Name])")
	# spawns.json invariants: all three authored open:0, type 16 (DOOR), with the
	# far-side goto (RESEARCH_QUEST_EVENTS §1.5)
	var rmsx: Dictionary = spawns["rooms"]
	var inv_ok := 0
	for pair in [["_TownA_A", "_TownA_A01", "_TownA_5420"],
			["_TownA_19", "_TownA_1900", "_TownA_7810"],
			["_WestA_40", "_WestA_4000", "_WestA_4110"]]:
		for e in rmsx.get(pair[0], {}).get("exits", []):
			if str(e.get("name", "")) == pair[1]:
				if int(e.get("open", 1)) == 0 and int(e.get("type", 0)) == 16 \
						and str(e.get("goto", "")) == pair[2]:
					inv_ok += 1
	check(inv_ok == 3, "3 shortcut exits authored open:0, type 16, correct goto")
	# reen-latch on arrival: simulate arriving through _TownA_A01 (== f.reen)
	SaveGame.quests = {}
	var arr_exit := {"name": "_TownA_A01", "open": 0, "type": 16}
	# Exit_construct.gml:43-62: `open` is the instance's, taken anew from the authored row at each
	# room start; only the quest flag is kept, so the table row stays shut
	check(MainScript.reen_latch_exit(arr_exit) == true
		and int(arr_exit["open"]) == 0 and SaveGame.has_quest("_MidoChurch_Open"),
		"arriving via _TownA_A01 latches _MidoChurch_Open and leaves the authored row alone")
	# a NON-latchable closed exit must NOT latch
	var plain_exit := {"name": "_TownA_ZZ", "open": 0, "type": 16}
	check(MainScript.reen_latch_exit(plain_exit) == false
		and int(plain_exit["open"]) == 0 and SaveGame.quests.size() == 1,
		"a non-shortcut closed exit does NOT latch (open stays 0, no new quest)")
	# persistence: the latch survives a save/load cycle
	SaveGame.save("QpaLatch")
	SaveGame.quests = {}
	SaveGame.load_save()
	check(SaveGame.has_quest("_MidoChurch_Open"),
		"latched _MidoChurch_Open persists across save/load")
	# the live state: authored 0, 1 while this file's flag is set (:45-62)
	var latch_main = MainScript.new()
	check(latch_main._exit_open_live({"name": "_TownA_A01", "open": 0, "type": 16})
			and not latch_main._exit_open_live({"name": "_TownA_ZZ", "open": 0, "type": 16}),
		"the latched door is open, other shut doors stay shut")
	SaveGame.quests = {}
	check(not latch_main._exit_open_live({"name": "_TownA_A01", "open": 0, "type": 16}),
		"fresh save -> shortcut door stays shut")
	latch_main.free()

	print("== QPA: Mido church-door despawn gate (QP1, NPC_init2:72-78) ==")
	SaveGame.set_quest("_MidoChurch_Open")
	# authored church-door talker = NPC_0 ver1 at x480 in _TownA_A (rm_data_init_Town_A:536)
	check(MainScript.mido_church_door_despawned("NPC_0", 1, 480, "_TownA_A"),
		"church-door NPC_0 ver1 @x480 despawns once _MidoChurch_Open latched")
	SaveGame.quests = {}
	check(not MainScript.mido_church_door_despawned("NPC_0", 1, 480, "_TownA_A"),
		"fresh save -> church-door talker still spawns")
	SaveGame.set_quest("_MidoChurch_Open")
	check(not MainScript.mido_church_door_despawned("NPC_0", 1, 480, "_TownA_B")
		and not MainScript.mido_church_door_despawned("NPC_0", 3, 480, "_TownA_A")
		and not MainScript.mido_church_door_despawned("NPC_1", 1, 480, "_TownA_A"),
		"gate is scoped: wrong room / ver / obj do NOT despawn")
	SaveGame.quests = {}

	print("== QPA: New-Kasuto container gate (QP3, quest_is_complete:103) ==")
	# quest_is_complete.gml:49-57 asks g.mod_QuestNewKasuto; init_mod_control_props.gml
	# :84-85 leaves it at 1, whose case is `return 1`: no containers asked for.
	var nk := NPC.new()
	nk.quest_id = "_NewKasuto_Container"
	var mp_save := Player.cont_pieces_mp
	for n in [0, 3, 7, 8, 9]:
		Player.cont_pieces_mp = n * Player.CONT_PIECE_PER
		check(nk._quest_complete(), "New-Kasuto gate is open with %d magic containers" % n)
	Player.cont_pieces_mp = mp_save
	nk.free()
	# --- MARK HIDDEN OW EXITS (session 31b): the _Hidden_Exits_Help layer -----
	var hx := OWHiddenExits.new()
	check(hx.cells.size() == 29, "hx_ 29 authored hidden-exit cells (OvrwA_00 _Hidden_Exits_Help); got %d" % hx.cells.size())
	check(not OWHiddenExits.enabled, "hx_ option default OFF (g_Create:84)")
	# the sparkle ladder (Overworld_udp:268-290): sprite by counter&31, only
	# inside the counter&32 window; blink-off on odd frames >= 24; flips >= 16
	OWHiddenExits.enabled = true
	hx.counter = 4                    # outside the window (bit 32 clear)
	check(hx.frame_sprite() == -1, "hx_ hidden outside the &32 window")
	hx.counter = 32 + 4               # _val 4 -> pop 1
	check(hx.frame_sprite() == 0, "hx_ _val<8 -> spr_pop01_1")
	hx.counter = 32 + 12              # _val 12 -> pop 2
	check(hx.frame_sprite() == 1, "hx_ _val<16 -> spr_pop01_2")
	hx.counter = 32 + 20              # _val 20 -> pop 3, x-flip (bit 4)
	check(hx.frame_sprite() == 2 and hx.frame_flips() == Vector2i(-1, 1),
		"hx_ _val 20 -> spr_pop01_3 + xscale -1 (udp:281-284)")
	hx.counter = 32 + 24              # _val 24 (even) -> draws, y-flip (bit 8)
	check(hx.frame_sprite() == 2 and hx.frame_flips() == Vector2i(1, -1),
		"hx_ _val 24 -> draws + yscale -1 (udp:286-289)")
	hx.counter = 32 + 25              # _val 25 (odd, >= 24) -> blink-off frame
	check(hx.frame_sprite() == -1, "hx_ _val 25 -> blink-off (>=24 odd, udp:244)")
	OWHiddenExits.enabled = false
	check(hx.frame_sprite() == -1, "hx_ flag OFF -> never draws")
	hx.free()

	print("== OWT: VIEW&2 centre-lock (g_Room_Start.gml:1149-1156) ==")
	# the rule: _LOCK&$2 || viewW()>rm_w || rm_pages_x==2 -> camera x pinned at
	# rm_w_-viewW_() with the clamp collapsed (cam_xl_min()==cam_xl_max())
	check(MainScript.view_pin_x(1, 512) == [16, 496],
		"owt_ 512-wide room pins viewXL=16 (crop 16px/side) regardless of View bit")
	check(MainScript.view_pin_x(1, 768) == [],
		"owt_ 768-wide View=1 room scrolls freely (0..288)")
	check(MainScript.view_pin_x(2, 768) == [144, 624],
		"owt_ 768-wide View=2 room pins viewXL=(768-480)/2=144")
	check(MainScript.view_pin_x(3, 768) == [144, 624],
		"owt_ View=3 (PalcF_017) carries bit 2 -> pinned")
	check(MainScript.view_pin_x(1, 256) == [-112, 368],
		"owt_ 1-page room: viewW>rm_w centre-locks trivially")
	var sv: Dictionary = _load("res://data/scene_view.json")
	var vhist := {}
	var v2names := []
	for k in sv:
		var vb := int(sv[k])
		vhist[vb] = int(vhist.get(vb, 0)) + 1
		if vb & 2:
			v2names.append(str(k))
	# a room may show another area's tile file: "_Tile" + area_PZ + "010" (rm_data_init_MazIs_A.gml:340)
	check(vhist.get(1, 0) == 602 and vhist.get(0, 0) == 7 \
			and vhist.get(2, 0) == 27 and vhist.get(3, 0) == 1,
		"owt_ scene_view census 602/7/27/1 (default $1, set_rm_data.gml:202) — got %s" % [vhist])
	check(v2names.size() == 28 and "WestA_076" in v2names \
			and "PalcF_017" in v2names and "EastA_014" in v2names \
			and "PalcZ_010" in v2names,
		"owt_ 28 scenes carry bit $2 (WestA_076/PalcF_017/EastA_014/PalcZ_010 present)")

	print("== OWT: BOOTS 411 members + census (Overworld_tile_change_2a) ==")
	var boots: Dictionary = _load("res://data/ow_boots.json")
	var bcells: Array = boots["cells"]
	check(int(boots["count"]) == 411 and bcells.size() == 411,
		"owt_ dg_ChangeTiles_Boots = 411 authored cells (init_data_1:757-772)")
	var n_water_members := 0
	var outlier: Dictionary = {}
	for bcd in bcells:
		if int(bcd.def_solid) == 1 and int(bcd.def_tsrc) == 0x0580:
			n_water_members += 1
		elif int(bcd.owrc) == 0x8996:
			outlier = bcd
	check(n_water_members == 410 and not outlier.is_empty() \
			and int(outlier.def_solid) == 0 and int(outlier.def_tsrc) == 0x0408,
		"owt_ 410 members on solid deep water $0580; outlier $8996 = walkable " +
		"land $0408 the event repaints (tile_change_2a writes solid 0 = no-op)")
	var shist := {0: 0, 1: 0, 2: 0}
	for si in solid.size():
		shist[int(solid[si])] += 1
	check(shist == {0: 7981, 1: 57145, 2: 410},
		"owt_ typed-solid census {0:7981, 1:57145, 2:410} — 48,715 deep-water " +
		"solids collapsed to the 410 authored crossings — got %s" % [shist])

	print("== OWT: BTI water sparkle (Overworld_Step:699-799, VER 2) ==")
	# constants (Overworld_Create.gml:749-758). NOTE: research-doc correction —
	# BTI_DURATION4 = (D3+D0)*3 = $6C = 108 (not $4E) and D5 = $8C = 140.
	check(OWSparkle.BTI_DURATION0 == 0x0A and OWSparkle.BTI_DURATION1 == 0x10 \
			and OWSparkle.BTI_DURATION2 == 0x20 and OWSparkle.BTI_DURATION3 == 0x1A \
			and OWSparkle.BTI_DURATION4 == 0x6C and OWSparkle.BTI_DURATION5 == 0x8C,
		"owt_ BTI durations $0A/$10/$20/$1A/$6C/$8C (Create:749-758; doc's $4E corrected)")
	var sp := OWSparkle.new()
	check(sp.owrcs.size() == 411, "owt_ sparkle rows = the 411 boots cells")
	Player.items = 8                                   # boots on
	var ri: int = sp._member[0x3030]                   # member (48,48)
	for i in 31:
		sp.tick(Vector2i(48, 48))
	check(sp.counters[ri] == 31 and sp.phases[ri][0] == 0,
		"owt_ 31 adjacent frames: counter below the $20 threshold, no draw")
	sp.tick(Vector2i(48, 48))
	check(sp.counters[ri] == 32 and sp.phases[ri][0] != 0 and sp.phases[ri][1] == 0,
		"owt_ frame 32: threshold reached — group 0 live, group 1 not yet")
	for i in 35:
		sp.tick(Vector2i(48, 48))
	check(sp.counters[ri] == 67 and sp.phases[ri][1] == 0,
		"owt_ counter 67: group 1 still ineligible (needs counter-$20 >= $24)")
	sp.tick(Vector2i(48, 48))
	check(sp.counters[ri] == 68 and sp.phases[ri][1] != 0,
		"owt_ counter 68 = $20+$24: group 1 eligible (:783-784)")
	# pixel cycle census over one 26-frame window: 12 on + 4 shifted + 10 off
	var pcens := {0: 0, 1: 0, 2: 0}
	for i in 26:
		sp.tick(Vector2i(48, 48))
		pcens[int(sp.phases[ri][0])] += 1
	check(pcens == {1: 12, 2: 4, 0: 10},
		"owt_ 26-frame cycle = 12 phase-1 + 4 phase-2(+1,-1) + 10 off " +
		"(:786-789, $1A = $0A+$10) — got %s" % [pcens])
	# leave: counter decrements, cut to 0 below $20 (:756-763)
	var cbefore: int = sp.counters[ri]
	sp.tick(Vector2i(10, 10))
	check(sp.counters[ri] == cbefore - 1, "owt_ non-adjacent frame decrements")
	while sp.counters[ri] > 32:
		sp.tick(Vector2i(10, 10))
	sp.tick(Vector2i(10, 10))
	check(sp.counters[ri] == 0, "owt_ counter cut to 0 once below $20 (fade-out)")
	Player.items = 0
	sp.free()

	print("== OWT: BAIT literals (Overworld_enc_spawn_update / enc_inst_update) ==")
	var mi = MainScript.new()
	check(mi._bait_countdown == 2 and mi._bait_timer == 0,
		"owt_ initial fuse BAIT_countdown=2, timer 0 (Overworld_Create:226-228)")
	check(int(MainScript.ITM_MEAT) == 0x800,
		"owt_ ITM_MEAT = $800 (gmx:16168; items.json ItmAB bit 2048)")
	mi.free()
	# fuse reset (:250-251): 3; 1-in-4 -> +sign_(!irandom(1)) = +-1
	check(MainScript.bait_reset_fuse(0, 0) == 4 and MainScript.bait_reset_fuse(0, 1) == 2 \
			and MainScript.bait_reset_fuse(1, 0) == 3 and MainScript.bait_reset_fuse(3, 1) == 3,
		"owt_ fuse reset: 3 at 3/4, 2 or 4 at 1/8 each (sign_(0)=-1)")
	# drop cell (:255-259): one tile OPPOSITE pc_dir, all 4 dirs
	check(MainScript.bait_drop_cell(Vector2i(10, 10), 1) == Vector2i(9, 10) \
			and MainScript.bait_drop_cell(Vector2i(10, 10), 2) == Vector2i(11, 10) \
			and MainScript.bait_drop_cell(Vector2i(10, 10), 4) == Vector2i(10, 9) \
			and MainScript.bait_drop_cell(Vector2i(10, 10), 8) == Vector2i(10, 11),
		"owt_ meat lands 1 tile behind Link for all 4 pc_dirs")
	# spawn-side aim (:283-288): abs(val)*sign_(meat-pc); sign_(0) = -1
	check(MainScript.bait_side_val(-64, true, Vector2(200, 0), Vector2(100, 0)) == 64 \
			and MainScript.bait_side_val(64, true, Vector2(50, 0), Vector2(100, 0)) == -64 \
			and MainScript.bait_side_val(32, false, Vector2(0, 90), Vector2(0, 90)) == -32,
		"owt_ hostiles spawn meat-side: +64/-64 by side, sign_(0)=-1 on the tie")
	# homing (enc_inst_update:41-45 + VER-2 :143-148): with bait down the
	# far-both-axes wander escape is OFF and the target is the meat
	var pl3 := OWPlayer.new()
	pl3.pos = Vector2(1600, 1600)
	var b3 := OWMonster.make(false)
	b3.slot = 0
	b3.pos = Vector2(1700, 1900)                      # far from PC on both axes
	b3.tick_blob(pl3, 64, true, Vector2(1800, 1800))  # meat target (top-left conv)
	check(not b3.used_random and b3.dir_x == 1 and b3.dir_y == 0,
		"owt_ bait active: far blob still homes (dominant axis x toward the meat)")
	b3.pos = Vector2(1840, 1800)                      # meat + (40, 0)
	b3.tick_blob(pl3, 64, true, Vector2(1800, 1800))
	check(not b3.used_random and b3.dir_x == -1,
		"owt_ blob at meat+(40,0) re-aims x-toward the meat, never random")
	b3.pos = Vector2(1700, 1900)                      # same spot, NO bait
	b3.tick_blob(pl3, 64)
	check(b3.used_random,
		"owt_ without bait the same far-both-axes blob wanders (VER-2 gate)")
	pl3.free()
	b3.free()

	print("== OWT: FALL SCENES (update_change_room:88-177, qual_fall_scene) ==")
	check(FallSceneOverlay.DURATION == 109 and FallSceneOverlay.ANIM_SPEED == 3 \
			and FallSceneOverlay.FALL_SPEED == 2 and FallSceneOverlay.STRIPE_W == 8 \
			and FallSceneOverlay.BASE_Y == 0x20 and FallSceneOverlay.BASE_X == 89,
		"owt_ FallScene_DURATION1 $6D=109 (g_Create:3582), anim 3 (FallScene_update:6), " +
		"speed 2 (p_init:1565), stripe 8, Base_Y $20 / Base_X 89 (p_init:1640-1644)")
	var hj: Dictionary = _load("res://data/ow_hammer.json")
	var fcells: Array = hj["fall_cells"]
	check(fcells.size() == 7, "owt_ OW fall-cell census = 7 (_Map0 _CutScene != '0')")
	var fmap := {}
	for fc in fcells:
		check(str(fc.cutscene) == "_Fall_04" and int(fc.dir) == 4,
			"owt_ fall cell $%s is _Fall_04 = DOWN (g_Create:2301-2330)" % fc.hex)
		fmap[int(fc.owrc)] = str(fc.room)
	check(fmap.get(0xC13E) == "_DthMt_31" and fmap.get(0xAE32) == "_DthMt_1A" \
			and fmap.get(0xEBB7) == "_EastA_A1" and fmap.get(0xA81B) == "_DthMt_21" \
			and fmap.get(0x5FC3) == "_MazIs_03" and fmap.get(0x61D3) == "_MazIs_04" \
			and fmap.get(0x875A) == "_WestA_12",
		"owt_ the 7 cells map to their rooms (2 under boulders + the circle hole)")
	# exit-type decode (get_fall_scene_type.gml:5-12; bits g_Create:2301-2306)
	check(MainScript.fall_dir_of_exit({"type": 262144}) == 4 \
			and MainScript.fall_dir_of_exit({"type": 16 | 65536}) == 1 \
			and MainScript.fall_dir_of_exit({"type": 16 | 131072}) == 2 \
			and MainScript.fall_dir_of_exit({"type": 32}) == 0 \
			and MainScript.fall_dir_of_exit({"type": null}) == 0,
		"owt_ fall bits ride >>$10: etA1 DOWN / etB2 RIGHT / etB3 LEFT; etC0/null none")
	# the W1-typed fall exits (RoomData_Create:621-641 tokens) in spawns.json
	var nfall := 0
	for rid in spawns["rooms"]:
		for e in spawns["rooms"][rid].get("exits", []):
			if e.get("type") != null and (int(e.type) & 0xF0000):
				nfall += 1
	check(nfall == 43, "owt_ 43 fall-typed exits extracted (%d)" % nfall)
	check(_goto(spawns["rooms"], "_WestA_19", "_WestA_1940") == "_WestA_4880" \
			and _goto(spawns["rooms"], "_TownA_19", "_TownA_1940") == "_EastA_5480" \
			and _goto(spawns["rooms"], "_PalcF_4", "_PalcF_440") == "_PalcF_980" \
			and _goto(spawns["rooms"], "_EastA_2A", "_EastA_2A40") == "_EastA_5080",
		"owt_ pinned pit exits: West_A:953 / Town_A:1287 / Palc_F:261 / East_A:1455")
	var e6500 := {}
	for e in spawns["rooms"].get("_EastA_65", {}).get("exits", []):
		if str(e.get("name", "")) == "_EastA_6500":
			e6500 = e
	check(int(e6500.get("type", 0)) == (16 | 65536) \
			and MainScript.fall_dir_of_exit(e6500) == 1,
		"owt_ the Great-Palace connector _EastA_6500 (etB2, East_A:3562) falls RIGHT")

	print("== OWT: HAMMER ladder (Overworld_Step:117-269) ==")
	var nkd: Dictionary = hj["new_kasuto"]
	check(int(nkd.owrc) == 0x95B8 and int(nkd.town_tile) == 0x72 \
			and int(nkd.town_tset) == 4 and str(nkd.room) == "_TownA_12" \
			and int(nkd.open_default) == 0,
		"owt_ New-Kasuto marker $95B8 -> town tile $0472 TSRC_TOWN08, _TownA_12, " +
		"authored closed (:144-161, gmx:16826/16857)")
	var fh0: Dictionary = hj["forest_hammer"][0]
	check(hj["forest_hammer"].size() == 1 and int(fh0.owrc) == 0x8587 \
			and int(fh0.value) == 0x0101 and int(fh0.house_tile) == 0xEF \
			and str(fh0.room) == "_EastA_70",
		"owt_ _Forest_Hammer $8587 case $0101 -> house $04EF TSRC_HOUSE04, _EastA_70 " +
		"(:162-188; the cucco-house REVEAL ships, its content doesn't)")
	check((hj["boulders"] as Array).size() == 18,
		"owt_ 18 boulders (dg_boulders 18x4)")
	var bmap := {}
	for b in hj["boulders"]:
		bmap[int(b.owrc)] = int(b.under_tsrc)
	check(bmap.get(0xAE32) == 0x04C8 and bmap.get(0xEBB7) == 0x04C8 \
			and bmap.get(0x6057) == 0x04D5 and bmap.get(0xBE3E) == 0x0584,
		"owt_ under-tiles: 2 fall-holes $04C8, path $04D5, circle shallow water $0584")
	var cir: Dictionary = hj["circle"]
	var cints := []
	for cv in cir["owrcs"]:
		cints.append(int(cv))                     # JSON floats -> ints
	check(cints == [0xBE3E, 0xBF40, 0xC141, 0xC340, 0xC43E, 0xC33C, 0xC13B, 0xBF3C],
		"owt_ circle owrcs in compass order N,NE,E,SE,S,SW,W,NW")
	check(int(cir.center_owrc) == 0xC13E and int(cir.center_tile) == 0xC8 \
			and int(cir.center_tset) == 4,
		"owt_ centre = NORTH+$0300 = $C13E -> hole $04C8 TSRC_HOLE01 " +
		"(init_data_1:1191 / init_data_2:2784; Create:308-312)")
	# save-shuffled order (new_quest_init_puzzles.gml:20-52)
	SaveGame.boulder_order = []
	var gen: Array = SaveGame.boulder_order_arr()
	var seen := {}
	for gv in gen:
		seen[int(gv)] = true
	check(gen.size() == 8 and seen.size() == 8 and not seen.has(0) and seen.has(8),
		"owt_ boulder_order lazy-generates a permutation of compass 1..8")

	# ---- live ladder drive over grid copies ----
	OWPlayer.ow_reset_session()
	SaveGame.quests = {}
	var htiles := tiles.duplicate()
	var hsolid := solid.duplicate()
	var hp := OWPlayer.new()
	hp.typed_solid = hsolid
	hp.tsrc_tiles = htiles
	hp.grid_w = 256
	hp.grid_h = 256
	var press := func() -> void:
		GameInput.force_held = GameInput.A
		GameInput.poll()
		hp.tick()
		GameInput.force_held = 0
		GameInput.poll()
	var nki := 184 * 256 + 149
	# no hammer item -> Jump is inert (:122 f.items&ITM_HAMM)
	Player.items = 0
	hp.place_cell(Vector2i(183, 149))                 # face RIGHT at the marker
	hp.move_dir = 1
	press.call()
	check(int(htiles[2 * nki]) == 0x30,
		"owt_ Jump without ITM_HAMM ($40, gmx:16163) is inert")
	# ladder order: the marker sits on forest $30 but yields the TOWN
	Player.items = 0x40                               # ITM_HAMM
	press.call()
	check(int(htiles[2 * nki]) == 0x72 and int(htiles[2 * nki + 1]) == 4 \
			and int(hsolid[nki]) == 0 and OWPlayer._nk_open,
		"owt_ hammering $95B8 yields TOWN $72 (NOT grass despite tsrc $30 — " +
		"branch (a) precedes (c)); _Open latched (:144-161)")
	# forest smash: any plain $30 tile -> grass $20
	var t30i := 15 * 256 + 113
	hp.place_cell(Vector2i(14, 113))
	hp.move_dir = 1
	press.call()
	check(int(htiles[2 * t30i]) == 0x20 and int(htiles[2 * t30i + 1]) == 4,
		"owt_ forest $30 smashes to grass $0420 TSRC_GRAS01 (:189-195)")
	# tree VARIANT $31 does NOT smash (:189 checks $30 EXACTLY; no $31 exists
	# on the shipped map, so author one into the copy)
	htiles[2 * t30i] = 0x31
	press.call()
	check(int(htiles[2 * t30i]) == 0x31,
		"owt_ tree variant $31 does nothing (TSRC_TREE01 exact match)")
	# boulder $AE32: solid before, authored under-tile $04C8 + walkable after
	var bi := 50 * 256 + 174
	check(int(hsolid[bi]) == 1 and int(htiles[2 * bi]) == 0x61,
		"owt_ boulder cell $AE32 solid boulder tile before the smash")
	hp.place_cell(Vector2i(49, 174))
	hp.move_dir = 1
	press.call()
	check(int(htiles[2 * bi]) == 0xC8 and int(htiles[2 * bi + 1]) == 4 \
			and int(hsolid[bi]) == 0,
		"owt_ smashing $AE32 leaves the hole $C8 walkable (:196-217 + " +
		"tile_change_1a solid<-0) — its _Fall_04 exit is now reachable")
	# ---- Boulder Circle: wrong order no-op, right order -> persistent hole ----
	SaveGame.boulder_order = [1, 2, 3, 4, 5, 6, 7, 8]  # pin a known order
	var ci := 62 * 256 + 193                           # centre $C13E
	var smash_circle := func(order: Array) -> void:
		for oi in order:
			var owrc: int = int(cir["owrcs"][oi])
			hp.place_cell(Vector2i((owrc & 255) - 1, owrc >> 8))
			hp.move_dir = 1
			press.call()
	smash_circle.call([7, 6, 5, 4, 3, 2, 1, 0])        # reverse = wrong
	check(int(htiles[2 * ci]) == 0x10 and int(hsolid[ci]) == 1 \
			and not SaveGame.has_quest("_Boulder_Circle_Complete"),
		"owt_ 8 breaks in the WRONG order: no hole, not complete (:225-238)")
	# OW re-entry re-arm (g_Room_Start:734-765): boulders restore, order clears
	hp.circle_ow_entry(htiles, hsolid)
	var n_restored := 0
	for owrc in cir["owrcs"]:
		var cbi: int = (int(owrc) & 255) * 256 + (int(owrc) >> 8)
		if int(htiles[2 * cbi]) >= 0x60 and int(htiles[2 * cbi]) <= 0x67 \
				and int(hsolid[cbi]) == 1:
			n_restored += 1
	check(n_restored == 8 and OWPlayer._broke_order.is_empty(),
		"owt_ OW re-entry restores all 8 circle boulders + clears broke_order")
	smash_circle.call([0, 1, 2, 3, 4, 5, 6, 7])        # the saved order
	check(int(htiles[2 * ci]) == 0xC8 and int(htiles[2 * ci + 1]) == 4 \
			and int(hsolid[ci]) == 0 and SaveGame.has_quest("_Boulder_Circle_Complete"),
		"owt_ correct order within ONE visit: centre $C13E -> hole $C8 walkable, " +
		"_Complete saved (:240-256)")
	SaveGame.save("OwtCircle")
	SaveGame.quests = {}
	SaveGame.load_save()
	check(SaveGame.has_quest("_Boulder_Circle_Complete"),
		"owt_ _Boulder_Circle_Complete persists across save/load")
	# the hole re-applies on every OW entry while complete (:753-758)
	var htiles2 := tiles.duplicate()
	var hsolid2 := solid.duplicate()
	hp.circle_ow_entry(htiles2, hsolid2)
	check(int(htiles2[2 * ci]) == 0xC8 and int(hsolid2[ci]) == 0,
		"owt_ centre hole re-applies each OW entry from the saved flag (persistent)")
	# transit reset (g_Room_Start:605-649): New Kasuto re-hides, boulders restore
	OWPlayer.ow_reset_session(htiles, hsolid)
	check(int(htiles[2 * nki]) == 0x30 and not OWPlayer._nk_open \
			and int(htiles[2 * bi]) == 0x61 and int(hsolid[bi]) == 1,
		"owt_ town/palace transit: _Open -> _Open_Default, smashed boulders restore " +
		"('So that Palace 6 and New Kasuto don't stay Open')")
	Player.items = 0x40
	hp.place_cell(Vector2i(183, 149))
	hp.move_dir = 1
	press.call()
	check(int(htiles[2 * nki]) == 0x72,
		"owt_ the reveal re-arms: hammer opens New Kasuto again after the reset")
	Player.items = 0
	SaveGame.quests = {}
	SaveGame.boulder_order = []
	OWPlayer.ow_reset_session()
	hp.free()

	print("== B2 AUDIO: per-area overworld theme (Audio_Room_Start:63-89) ==")
	var MainScriptB := load("res://scripts/main.gd")
	# GM substring ladder (Audio_Room_Start:65-88): area name -> OW theme
	check(MainScriptB.ow_theme_for_area("DEATH MOUNTAIN") == "_Overworld_DeathMountain",
		"b2_ DEATH MOUNTAIN -> _Overworld_DeathMountain")
	check(MainScriptB.ow_theme_for_area("MAZE ISLAND") == "_Overworld_MazeIsland",
		"b2_ MAZE ISLAND -> _Overworld_MazeIsland")
	check(MainScriptB.ow_theme_for_area("VALLEY OF DEATH") == "_Overworld_ValleyOfDeath",
		"b2_ VALLEY OF DEATH -> _Overworld_ValleyOfDeath (does NOT match DEATH MOUNTAIN)")
	check(MainScriptB.ow_theme_for_area("DRAGMIRE") == "_Overworld_Dragmire",
		"b2_ DRAGMIRE -> _Overworld_Dragmire")
	check(MainScriptB.ow_theme_for_area("MAKARRHA") == "_Overworld_Makarrha",
		"b2_ MAKARRHA -> _Overworld_Makarrha")
	check(MainScriptB.ow_theme_for_area("SARIA FIELD") == "_Overworld_Standard"
		and MainScriptB.ow_theme_for_area("???") == "_Overworld_Standard"
		and MainScriptB.ow_theme_for_area("") == "_Overworld_Standard",
		"b2_ unlisted / unknown areas -> _Overworld_Standard")
	# the 5 special music areas are authored in dg_AreaNames (Overworld_init_data_1)
	var an: Dictionary = _load("res://data/ow_tile_data/ow_area_names.json")
	var an_names: Array = an["names"]
	check(str(an_names[1]) == "DEATH MOUNTAIN", "b2_ ow_area_names[1] = DEATH MOUNTAIN")
	for sp_area in ["DEATH MOUNTAIN", "MAZE ISLAND", "VALLEY OF DEATH", "DRAGMIRE", "MAKARRHA"]:
		check(sp_area in an_names, "b2_ special OW area '%s' authored in dg_AreaNames" % sp_area)
	# a real DEATH MOUNTAIN cell resolves through the column-major grid (i = x*h + y,
	# the same index main.gd._ow_area_name / pause_menu._area_name_at use)
	var an_cells := Marshalls.base64_to_raw(str(an["cells"]))
	var dm_idx := an_names.find("DEATH MOUNTAIN")
	var dm_cell := Vector2i(-1, -1)
	for cx in 256:
		for cy in 256:
			if int(an_cells[cx * 256 + cy]) == dm_idx:
				dm_cell = Vector2i(cx, cy)
				break
		if dm_cell.x >= 0:
			break
	check(dm_cell.x >= 0, "b2_ a DEATH MOUNTAIN cell exists in the grid (%s)" % dm_cell)
	# music.json now carries all six OW themes (extractor CODE_TRIGGERED), all
	# sharing mus_Overworld_Body_1a on the Default set
	var mus: Dictionary = _load("res://data/music.json")
	var ow_ok := 0
	for ow_th in ["_Overworld_Standard", "_Overworld_DeathMountain", "_Overworld_MazeIsland",
			"_Overworld_ValleyOfDeath", "_Overworld_Dragmire", "_Overworld_Makarrha"]:
		if mus["themes"].has(ow_th) and str(mus["themes"][ow_th]["file"]) == "mus_Overworld_Body_1a.ogg":
			ow_ok += 1
	check(ow_ok == 6, "b2_ all 6 _Overworld_* themes in music.json share the body (%d/6)" % ow_ok)

	# ---- ANARKHYA alternate overworld graphics (task #186) --------------------
	# GM: Overworld_init_data_anarkhya.gml + Overworld_tile_change_3.gml +
	# Overworld_refresh_tiles.gml:1-25; option ships OFF (g_Create.gml:112).
	var aj: Dictionary = _load("res://data/ow_tile_data/anarkhya_OvrwA_00.json")
	check(aj != null and not aj.is_empty(), "an_ anarkhya_OvrwA_00.json loads")
	var a_main := 0
	var a_detail := 0
	var a_first: Array = []
	for L in aj.get("layers", []):
		var nz := 0
		for v in L.get("data", []):
			if int(v) != 0:
				nz += 1
		if str(L.get("name", "")).contains("DETAIL"):
			a_detail = nz
		else:
			a_main = nz
	for ts in aj.get("tilesets", []):
		a_first.append(int(ts.get("firstgid", 0)))
	check(a_main == 65536, "an_ MAIN layer covers every cell (%d/65536)" % a_main)
	check(a_detail == 616, "an_ DETAIL layer has 616 cells (%d)" % a_detail)
	check(a_first == [1, 257, 513],
		"an_ firstgids 1/257/513 == the tile_change_3 page map (%s)" % [a_first])
	TileDB.build()
	var a_res := 0
	for nm in ["ts_Overworld_anark01", "ts_Overworld_anark02", "ts_OverworldAnim01"]:
		if int(TileDB.resolve(nm, true)[0]) >= 0:
			a_res += 1
	check(a_res == 3, "an_ all 3 anarkhya sheets resolve in ow_set (%d/3)" % a_res)
	check(not OWPlayer.anarkhya_enabled,
		"an_ option ships OFF + session-only (g_Create:112, no pref key)")
	var ow_root := SceneLoader.build_overworld()
	var a1 := ow_root.find_child("L_OW_ANARK1", true, false) as TileMapLayer
	var a2 := ow_root.find_child("L_OW_ANARK2", true, false) as TileMapLayer
	check(a1 != null and a2 != null, "an_ build_overworld adds both anarkhya layers")
	if a1 != null and a2 != null:
		check(a1.z_index == 6 and a2.z_index == 7,
			"an_ layer z 6/7 above L_OW_TSRC (GM Tile_DEPTH1-8/-9 in-front order)")
		check(not a1.visible and not a2.visible, "an_ layers hidden while the option is OFF")
		check(a1.get_used_cells().size() == 65536,
			"an_ MAIN painted in full (%d)" % a1.get_used_cells().size())
		check(a2.get_used_cells().size() == 616,
			"an_ DETAIL painted (%d)" % a2.get_used_cells().size())
	# gid decode: BOULDER 371 -> anark01 local 114 -> atlas (2,7); gid 0 erases
	var a_tml := TileMapLayer.new()
	a_tml.tile_set = TileDB.ow_set
	OWPlayer._anark_paint(a_tml, 0, 0, OWPlayer.ANARK_GID_BOULDER)
	var a_r01: Array = TileDB.resolve("ts_Overworld_anark01", true)
	check(a_tml.get_cell_source_id(Vector2i(0, 0)) == int(a_r01[0])
		and a_tml.get_cell_atlas_coords(Vector2i(0, 0)) == Vector2i(2, 7),
		"an_ gid 371 (BOULDER) decodes to anark01 tile (2,7) per tile_change_3")
	OWPlayer._anark_paint(a_tml, 0, 0, 0)
	check(a_tml.get_cell_source_id(Vector2i(0, 0)) == -1,
		"an_ gid 0 erases the cell (tile_change_3 CHANGE -1 path)")
	a_tml.free()
	ow_root.free()
	# runtime mirror latch semantics: gated MAIN && enabled (Overworld_Step:143),
	# latched across cave transits, cleared by the town/palace/file def-copy
	# (g_Room_Start.gml:501-504)
	var ow_root2 := SceneLoader.build_overworld()
	get_root().add_child(ow_root2)
	var an_owp := OWPlayer.new()
	ow_root2.add_child(an_owp)
	OWPlayer.anarkhya_enabled = false
	an_owp._anark_set_cell(5, 5, OWPlayer.ANARK_GID_RUBBLE, true)
	check(OWPlayer._anark_latched.is_empty(),
		"an_ event mirror skipped while the option is OFF (GM MAIN && enabled gate)")
	OWPlayer.anarkhya_enabled = true
	an_owp._anark_set_cell(5, 5, OWPlayer.ANARK_GID_RUBBLE, true)
	check(OWPlayer._anark_latched.size() == 1,
		"an_ event mirror latches while the option is ON")
	# replay the latch onto the layer the way _anark_entry does (probe nodes
	# report is_inside_tree() false during SceneTree._init, so the instance
	# paint path no-ops here — paint through the layer directly)
	var an_d := ow_root2.find_child("L_OW_ANARK2", true, false) as TileMapLayer
	for an_l in OWPlayer._anark_latched:
		OWPlayer._anark_paint(an_d, int(an_l.clm), int(an_l.row), int(an_l.gid))
	check(an_d != null and an_d.get_cell_atlas_coords(Vector2i(5, 5)) == Vector2i(5, 4),
		"an_ latched RUBBLE 326 replays to anark01 (5,4)")
	OWPlayer.ow_reset_session()
	check(OWPlayer._anark_latched.is_empty(),
		"an_ town/palace transit clears the anarkhya latch (g_Room_Start:501-504)")
	OWPlayer.anarkhya_enabled = false
	get_root().remove_child(ow_root2)
	ow_root2.free()

	# ---- wq_ FLUTE-WARP lane (task #209 P5) ---------------------------------
	print("== FLUTE-WARP (Overworld_Step:206-511 + Create:386-461) ==")
	var MainS: GDScript = load("res://scripts/main.gd")
	var town_rando: Dictionary = _load("res://data/town_rando.json")
	check(OWPlayer.WARP_DURATION1 == 112 and OWPlayer.WARP_DURATION2 == 64 \
			and OWPlayer.WARP_DURATION3 == 48,
		"wq_ Warp durations 112/64/48 (Overworld_Create:396-398)")
	check(OWPlayer.WARP_FLUTE_THEME == "_Warp_Flute",
		"wq_ Warp_FLUTE_THEME = _Warp_Flute (Overworld_Create:394)")
	# destinations table: 9 rows, labels verbatim (Overworld_Create:420-460),
	# landing cells = town_rando owrc (extract_town_rando cross-check)
	OWPlayer._warp_dests = []
	OWPlayer._warp_load_dests()
	var dest_ok := OWPlayer._warp_dests.size() == 9 \
		and str(OWPlayer._warp_dests[0][2]) == "RAURU WOODS" \
		and str(OWPlayer._warp_dests[8][2]) == "DRAGMIRE TOWN"
	for row in OWPlayer._warp_dests:
		if int(row[1]) != int(town_rando.get("towns", {}).get(str(row[0]), {}).get("owrc", -2)):
			dest_ok = false
	check(dest_ok, "wq_ 9 destinations, verbatim labels, cells = town_rando owrc")

	# credit write (g_Room_Start :123-128): vanilla town_name, then S5 redirect
	RandoData.clear()
	SaveGame.quests = {}
	check(str(MainS.warp_credit_token("_TownA_9", spawns.get("towns", {}))) == "_Mido",
		"wq_ credit token = geographic town_name (_TownA_9 -> _Mido)")
	check(str(MainS.warp_credit_token("_DthMt_00", spawns.get("towns", {}))) == "",
		"wq_ non-town room credits nothing")
	RandoData.overlay["_TownA_9_Overworld_Town_Name"] = "_Rauru"
	check(str(MainS.warp_credit_token("_TownA_9", spawns.get("towns", {}))) == "_Rauru",
		"wq_ S5 overlay redirects the credited slot (_Overworld_Town_Name)")
	RandoData.clear()

	# qualification gate (Overworld_Step:206-211)
	SaveGame.file_settings = {}
	SaveGame.quests = {}
	GameInput.magic_held = true
	check(not OWPlayer._warp_qualified(), "wq_ gate: no _Warp_Qualified quest -> denied")
	SaveGame.set_quest("_Warp_Qualified")
	check(not OWPlayer._warp_qualified(), "wq_ gate: qualified but zero _Randomize_* -> denied")
	SaveGame.file_settings = {"_Randomize_Town_Locations": 1}
	check(OWPlayer._warp_qualified(), "wq_ gate: ANY of the 4 _Randomize_* opens the lane")
	GameInput.magic_held = false
	check(not OWPlayer._warp_qualified(), "wq_ gate: Magic must be HELD (Overworld_Step:206)")

	# drive a warp: start + destination cycling SKIPS unqualified towns
	OWPlayer.ow_reset_session()
	OWPlayer._warp_dests = []
	var wsolid := solid.duplicate()
	var wtiles := tiles.duplicate()
	var wqp := OWPlayer.new()
	wqp.typed_solid = wsolid
	wqp.tsrc_tiles = wtiles
	wqp.grid_w = 256
	wqp.grid_h = 256
	SaveGame.quests = {"_Warp_Qualified": true, "_Warp_Qualified_Saria": true,
		"_Warp_Qualified_Mido": true}                # only 2 of 9 qualified
	Player.items = 16                                # ITM_FLUT
	# a known-open cell (encounter test terrain is around 120-160)
	var wc0 := Vector2i(-1, -1)
	for cx in range(120, 170):
		for cy in range(120, 170):
			if not wqp.cell_blocked(cx, cy):
				wc0 = Vector2i(cx, cy); break
		if wc0.x >= 0: break
	wqp.place_cell(wc0)
	GameInput.force_held = GameInput.B
	GameInput.poll(); GameInput.magic_held = true
	wqp.tick()
	check(wqp.warp_state == OWPlayer.WARP_FLUTE and wqp.flute_timer > 0,
		"wq_ first press starts the warp tune (Warp_state FLUTE)")
	var first_tok := str(OWPlayer._warp_dests[wqp.warp_destination_num - 1][0])
	check(first_tok == "_Saria",
		"wq_ cycle skips unqualified towns -> _Saria (dest 3, Ruto skipped)")
	GameInput.force_held = 0; GameInput.poll()
	GameInput.force_held = GameInput.B
	GameInput.poll(); GameInput.magic_held = true
	wqp.tick()
	var second_tok := str(OWPlayer._warp_dests[wqp.warp_destination_num - 1][0])
	check(second_tok == "_Mido", "wq_ re-press cycles to the next qualified town -> _Mido")
	GameInput.force_held = 0; GameInput.poll()

	# stand still -> the warp commits and relocates to _Mido's vanilla cell
	var want_owrc := int(town_rando.get("towns", {}).get("_Mido", {}).get("owrc", -1))
	var relocated := false
	for i in 500:
		wqp.tick()
		if wqp.warp_relocated:
			relocated = true; break
	var land := Vector2i(want_owrc & 255, (want_owrc >> 8) & 255)
	check(relocated and wqp.pcrc_cell == land,
		"wq_ move-cancel PASSED (stood still) -> relocated to owrc %d = %s" % [want_owrc, land])
	# the FSM winds down back to idle
	for i in 200:
		wqp.tick()
	check(wqp.warp_state == 0 and not wqp.warp_is_warping,
		"wq_ FSM returns to idle after SPIN_DOWN")

	# move-cancel: stepping off the start cell during SPIN_UP ABORTS the warp
	OWPlayer.ow_reset_session()
	OWPlayer._warp_dests = []
	var csolid := solid.duplicate()
	var ctiles := tiles.duplicate()
	var cwp := OWPlayer.new()
	cwp.typed_solid = csolid
	cwp.tsrc_tiles = ctiles
	cwp.grid_w = 256
	cwp.grid_h = 256
	SaveGame.quests = {"_Warp_Qualified": true, "_Warp_Qualified_Mido": true}
	var cs := Vector2i(-1, -1)
	for cx in range(120, 170):
		for cy in range(120, 170):
			if not cwp.cell_blocked(cx, cy) and not cwp.cell_blocked(cx + 1, cy):
				cs = Vector2i(cx, cy); break
		if cs.x >= 0: break
	cwp.place_cell(cs)
	GameInput.force_held = GameInput.B
	GameInput.poll(); GameInput.magic_held = true
	cwp.tick()
	GameInput.force_held = 0
	var g := 0
	while cwp.warp_state == OWPlayer.WARP_FLUTE and g < 400:
		GameInput.poll(); GameInput.magic_held = false
		cwp.tick(); g += 1
	check(cwp.warp_state == OWPlayer.WARP_SPIN_UP, "wq_ FLUTE -> SPIN_UP after the tune")
	GameInput.force_held = GameInput.R              # walk east off the start cell
	var moved := false
	for i in 40:
		GameInput.poll()
		cwp.tick()
		if cwp.pcrc_cell != cs:
			moved = true
	GameInput.force_held = 0; GameInput.poll()
	for i in 300:
		cwp.tick()
		if cwp.warp_relocated: break
	check(moved and cwp.pcrc_cell != land and not cwp.warp_is_warping and cwp.warp_state == 0,
		"wq_ move during SPIN_UP cancels: is_warping never commits, no relocate, FSM reset")

	# :364 suppression: a WARP tune does NOT fire the river-devil banish
	OWPlayer.ow_reset_session()
	var ssolid := solid.duplicate()
	var stiles := tiles.duplicate()
	var swp := OWPlayer.new()
	swp.typed_solid = ssolid
	swp.tsrc_tiles = stiles
	swp.grid_w = 256
	swp.grid_h = 256
	swp.place_cell(Vector2i(141, 137))
	swp.move_dir = 4                                # face DOWN: river devil at 141,138
	swp.warp_state = OWPlayer.WARP_FLUTE
	swp.flute_timer = 1
	var srdi := 141 * 256 + 138
	var s_before := int(stiles[2 * srdi])
	swp.tick()                                      # flute_timer 1->0 under Warp FLUTE
	check(swp.flute_timer == 0 and int(stiles[2 * srdi]) == s_before \
			and int(OWPlayer._rd_state.get((138 << 8) | 141, 0)) == 1,
		"wq_ :364 suppression: warp tune end does NOT banish the river devil")

	# cleanup (leave the shared state clean for any later section / re-run)
	GameInput.force_held = 0; GameInput.poll(); GameInput.magic_held = false
	Player.items = 0
	SaveGame.quests = {}
	SaveGame.file_settings = {}
	RandoData.clear()
	OWPlayer.ow_reset_session()

	_w5m_main_checks.call_deferred()     # main.tscn needs the running tree


func _finish() -> void:
	print("")
	if fails == 0:
		print("ALL OVERWORLD CHECKS PASSED")
	else:
		printerr("%d CHECKS FAILED" % fails)
	quit(1 if fails > 0 else 0)


# ---------------------------------------------------------------- W5-MAIN ----
# The real main scene, stepped by hand (its own _physics_process is off), so
# every check goes through the shipped frame driver.

func _w5m_key(key: Key, down: bool) -> void:
	var ev := InputEventKey.new()
	ev.physical_keycode = key
	ev.keycode = key
	ev.pressed = down
	Input.parse_input_event(ev)
	Input.flush_buffered_events()


## One frame with `key` going down, then the key is released (no tick).
func _w5m_tap(m: Node, key: Key) -> void:
	_w5m_key(key, true)
	m._physics_process(0.0)
	_w5m_key(key, false)


func _w5m_live(group: String) -> int:
	var n := 0
	for x in get_nodes_in_group(group):
		if not x.is_queued_for_deletion():
			n += 1
	return n


func _w5m_bytes(vals: Array) -> void:
	GmRandom.reset()
	GmRandom.seed_now()
	for i in vals.size():
		GmRandom._b[i] = int(vals[i])


## Fresh overworld at `c`: no blobs, cooldown armed, counters known.
func _w5m_ow(m: Node, c: Vector2i) -> void:
	GameInput.force_held = 0
	m._change_reset()
	m._exit_ow_mode()                    # drops the previous case's blobs
	m._show_overworld()
	m._enter_ow_mode(c)
	m._ow_spawn_timer = 5
	m._ow_timer_b = 10
	m.ow_player.step_counter = 1
	GameObj.gcounter1 = 1


func _w5m_main_checks() -> void:
	print("== W5-MAIN: main.tscn driven frame by frame ==")
	ServiceBoot.install(get_root())
	var pref := Player.items
	var m: Node = load("res://scenes/main.tscn").instantiate()
	get_root().add_child(m)
	current_scene = m                    # DeathScreen reaches main through it
	m.set_physics_process(false)
	check(OptionsMenu.prefs_path.begins_with("user://probe_slots/")
			and not FileAccess.file_exists(OptionsMenu.prefs_path),
		"w5f_ main.tscn booted on the probe's own (absent) preferences file")
	if m._title != null:
		m._title.queue_free()
		m._title = null
	Player.debug_invincible = true
	var ctx: Dictionary = QuitAppMenu.Ctx

	var field := Vector2i(-1, -1)
	# first run of 5 open _FIELD cells with no scene cell in it (walkable, spawns)
	for i in 256 * 256:
		var fc := Vector2i(i & 255, i >> 8)
		var open_run := fc.x < 250
		for k in 5:
			open_run = open_run and m._ow_biome(fc.x + k, fc.y) == "_FIELD" \
				and not m.ow_world.get("cells", {}).has("%d,%d" % [fc.x + k, fc.y])
		if open_run:
			field = fc
			break
	if _part() != 2:
		await _w5m_first(m, field, ctx)
		await _w5m_fix_checks(m, field)
	if _part() == 1:
		_w5m_end(m, pref)
		return
	await _w5g_checks(m)
	await _w5h_checks(m, field)
	await _w5i_checks(m)
	await _w5i_lesson(m)
	_w5p_checks(m)
	await _dark_entry_checks(m)
	await _w5j_checks(m)
	await _w5k_kakusu_rooms(m)
	_pose_town_checks()
	_room_reset_checks(m)
	_room_item_checks(m)
	_shown_scene_checks(m)
	_thunderbird_pump_checks(m)
	_jingle_checks(m)
	_music_checks(m)
	_sound_player_checks(m)
	_zelda_hint_check(m)
	await _small_checks(m)
	_change_cut_checks(m)
	_house_door_checks(m)
	_options_change_checks(m)
	await _sweep2_small_checks(m)
	_cucco_lesson_checks(m)
	await _arena_gate_checks(m)
	_w5m_end(m, pref)


## The Kakusu that read their room, in the real room.
func _w5k_kakusu_rooms(m: Node) -> void:
	print("== W5-ENEMY2: Kakusu in their rooms ==")
	var got := {}
	for rm in ["DthMt_015", "PalcA_222"]:
		m._show_scene(m.scenes.find(rm))
		m._spawn_player()
		await process_frame
		var unplaced: bool = GameObj.pc_unplaced
		for i in 4:
			m._physics_process(0.0)
		check(unplaced and not GameObj.pc_unplaced,
			"w5k_ %s: Link stands nowhere until the room's things are made (go_spawn_enter_room.gml:7)" % rm)
		for e in get_nodes_in_group("enemies"):
			if e is Kakusu and not e.is_queued_for_deletion():
				got[rm] = e
				if rm == "DthMt_015":
					# Kakusu001_init2.gml:14-18: tile depth 144, BG02 (g_Create.gml:777-779)
					check(e.create_dir == -1 and e.hint_layer != null
							and str(e.hint_layer.name).contains("BG0201")
							and e.hint_layer.material != null and e.hint_z == e.hint_layer.z_index,
						"w5k_ DthMt_015: the hint ledge has the BG02 layer's palette and depth (%s, z %d)" % [
						e.hint_layer.name if e.hint_layer != null else "none", e.hint_z])
				else:
					# Kakusu005_init2.gml:23-24 from (32, 16) down and (0, 16) right
					check(e._ground_row == 28 and e._ground_clm == 8,
						"w5k_ PalcA_222: floor row 28, first open column 8 (got %d, %d)" % [
						e._ground_row, e._ground_clm])
	check(got.size() == 2, "w5k_ both rooms made their Kakusu (got %s)" % [got.keys()])


## `-- part=1` / `-- part=2` run one half each (the runner's two processes);
## without it, everything.
func _part() -> int:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("part="):
			return int(a.trim_prefix("part="))
	return 0


func _w5m_end(m: Node, pref: int) -> void:
	Player.debug_invincible = false
	Player.items = pref
	GmEngineRng.set_seed(0)
	m.queue_free()
	await process_frame
	_finish()


func _press_key(m: Node, key: Key) -> void:
	var ev := InputEventKey.new()
	ev.physical_keycode = key
	ev.pressed = true
	m._unhandled_key_input(ev)


## The port's own debug keys work only with DEV TOOLS STATE on (g_Create.gml:9
## starts it at 0) or in a launch that opens a room directly.
func _debug_key_checks(m: Node) -> void:
	const KEYS := [KEY_F6, KEY_H, KEY_B, KEY_L, KEY_K, KEY_I, KEY_TAB, KEY_P, KEY_F5, KEY_F9,
		KEY_G, KEY_F11, KEY_DELETE, KEY_PAGEUP, KEY_PAGEDOWN, KEY_BRACKETLEFT,
		KEY_BRACKETRIGHT, KEY_F7, KEY_F2, KEY_HOME, KEY_0, KEY_KP_ADD, KEY_BACKSLASH,
		KEY_EQUAL, KEY_MINUS, KEY_KP_SUBTRACT, KEY_F12]
	var state := func() -> Array:
		return [m.player, m.player.xl, m.player.yt, m.idx, m.current, m.cam.zoom,
			Player.hp, Player.mp, Player.items, Player.skills, Player.spells_learned,
			Player.keys_by_dungeon.duplicate(), GameObj.engine_paused, GameObj.engine_speed,
			m.hitbox_overlay.legacy, m._debug_menu._panel.visible, m._debug_menu.mouse_visible,
			m._goto_edit, m._kb_tab_latch, get_nodes_in_group("enemies").size(),
			m.get_child_count()]
	DevFlags.state = false
	DevFlags.dev_launch = false
	m._sync_debug_keys()
	Player.hp = 1
	var before: Array = state.call()
	for k in KEYS:
		_press_key(m, k)
	check(state.call() == before, "dk_ switch off: none of the %d debug keys does anything" % KEYS.size())
	check(not m._debug_menu.visible and not m.label.visible,
		"dk_ switch off: no speed or room text on the picture")

	DevFlags.state = true
	m._sync_debug_keys()
	# a jump takes Link away: a menu left open on him would never close
	for menu in [m._menus.pause_menu, m._menus.level_up_menu]:
		for key in [KEY_BRACKETRIGHT, KEY_F11]:
			_w5p_enter(m, "_PalcA_3", "_PalcA_310")
			m._menus.gui_state = MenuDirector.GuiState.PAUSE if menu == m._menus.pause_menu \
				else MenuDirector.GuiState.LEVEL_UP
			menu.open(m.player)
			for i in 6:
				m._physics_process(0.0)
			var was: bool = menu.is_open() and MenuDirector.sim_frozen()
			_press_key(m, key)
			check(was and not menu.is_open() and not menu.visible and not MenuDirector.sim_frozen(),
				"dk_ %s closes the open %s" % [OS.get_keycode_string(key), menu.get_script().get_global_name()])
	_w5p_enter(m, "_PalcA_3", "_PalcA_310")
	# the panel's items lie in the 16-px tile in front of Link, on Link where a wall is there
	for id in ["HEART", "MAG", "PBAG", "KEY"]:
		for want in [[1, false, 20], [-1, false, -12], [1, true, 4], [-1, true, 4]]:
			m.player.x_scale = want[0]
			var at := Vector2i(m.player.xl + 8 + 16 * int(want[0]), m.player.yt + 8)
			var cell: int = (at.y >> 3) * m.player.solid_w + (at.x >> 3)
			var kept: int = m.player.solid[cell]
			m.player.solid[cell] = 1 if want[1] else 0
			m.debug_action(id)
			m.player.solid[cell] = kept
			var it: Node2D = m.get_child(m.get_child_count() - 1)
			check(it is ItemPickup and it.position == Vector2(m.player.xl + int(want[2]), m.player.yt)
					and (want[1] or not it.body_box().intersects(m.player.body_box())),
				"dk_ %s facing %d, wall %s: %d px from Link (got %s, Link %d)"
				% [id, want[0], want[1], want[2], it.get("position"), m.player.xl])
			it.free()
	_press_key(m, KEY_F2)
	check(Player.hp == Player.HP_MAX, "dk_ switch on: F2 heals")
	check(m._debug_menu.visible and m.label.visible, "dk_ switch on: the debug texts show")
	_press_key(m, KEY_PAGEDOWN)
	_press_key(m, KEY_H)
	_press_key(m, KEY_DELETE)
	_press_key(m, KEY_BACKSLASH)
	_press_key(m, KEY_EQUAL)
	m.dbg_light_override = 0
	check(GameObj.engine_speed == 0.75 and GameObj.engine_paused and m.hitbox_overlay.legacy
			and m._debug_menu._panel.visible and m._debug_menu.mouse_visible,
		"dk_ switch on: speed, freeze, hitboxes, panel and mouse keys work")
	DevFlags.state = false
	m._sync_debug_keys()
	check(GameObj.engine_speed == 1.0 and Engine.physics_ticks_per_second == 60
			and not GameObj.engine_paused and not m.hitbox_overlay.legacy
			and not m._debug_menu._panel.visible and not m._debug_menu.mouse_visible
			and m.dbg_light_override == -1,
		"dk_ switching off undoes speed, freeze, hitboxes, panel, mouse and light")

	DevFlags.dev_launch = true
	Player.hp = 1
	_press_key(m, KEY_F2)
	check(Player.hp == Player.HP_MAX, "dk_ a launch into a room has the keys without the option")
	DevFlags.set_all_default()
	check(not DevFlags.keys_on(), "dk_ SET ALL TO DEFAULT switches the keys off there too")


func _w5m_first(m: Node, field: Vector2i, ctx: Dictionary) -> void:
	# --- 1. Escape (update_QuitAppMenu.gml:14-31): opens the quit box, Link stays
	m._show_scene(m.scenes.find("PalcA_016"))
	m._spawn_player()
	await process_frame
	check(m._quit_ctx() == ctx.BOX, "w5m_ quit box allowed in an A room (update_QuitAppMenu:14)")
	var esc := InputEventKey.new()
	esc.physical_keycode = KEY_ESCAPE
	esc.pressed = true
	var pc0 = m.player
	m._unhandled_key_input(esc)
	m._physics_process(0.0)              # settle the pump's Escape edge state
	_w5m_tap(m, KEY_ESCAPE)
	check(m._quit_menu.is_open() and m.player == pc0 and is_instance_valid(pc0)
			and not pc0.is_queued_for_deletion(),
		"w5m_ Escape opens the quit box and does not touch the player (:14-31)")
	# answering NO closes the box and the room plays on
	for i in 40:
		m._physics_process(0.0)
	_w5m_tap(m, KEY_ENTER)
	for i in 40:
		m._physics_process(0.0)
	var c1 := GameObj.gcounter1
	m._physics_process(0.0)
	check(not m._quit_menu.is_open() and m.player != null
			and GameObj.gcounter1 == ((c1 + 1) & 255),
		"w5m_ NO on the quit box -> the room keeps running (:109-165)")
	_debug_key_checks(m)
	# the dev free camera (port-only) moved to F11
	DevFlags.state = true
	_press_key(m, KEY_F11)
	check(m.player == null, "w5m_ F11 = the dev free camera (PC despawned)")
	DevFlags.state = false

	# --- 6. room_goto destroys the room's non-persistent instances
	m._show_scene(m.scenes.find("PalcA_016"))
	m._spawn_player()
	await process_frame
	var n_room := _w5m_live("spawned")
	m.goto_title()
	check(n_room > 0 and _w5m_live("spawned") == 0,
		"w5m_ goto_title frees the room objects (%d -> %d)" % [n_room, _w5m_live("spawned")])
	m._title.queue_free()
	m._title = null
	m._show_scene(m.scenes.find("PalcA_016"))
	m._spawn_player()
	await process_frame
	n_room = _w5m_live("spawned")
	m._show_overworld()
	check(n_room > 0 and _w5m_live("spawned") == 0,
		"w5m_ entering the overworld frees the room objects (%d -> %d)" % [n_room, _w5m_live("spawned")])

	# --- 2. no quit box on the overworld: room_type "C" (:14)
	check(field.x >= 0, "w5m_ found an open _FIELD run at %s" % field)
	_w5m_ow(m, field)
	check(m._quit_ctx() == ctx.NONE, "w5m_ no quit box on the overworld (room_type C, update_QuitAppMenu:14)")
	m._physics_process(0.0)
	_w5m_tap(m, KEY_ESCAPE)
	check(not m._quit_menu.is_open(), "w5m_ Escape on the overworld opens nothing")

	# --- 3. overworld pause: Input_update2.gml:29-42 + g_Step.gml:33-55
	_w5m_ow(m, field)
	m._physics_process(0.0)
	_w5m_tap(m, KEY_ENTER)
	check(m.get("overworld_paused") == true, "w5m_ Start pauses the overworld (Input_update2:31-33)")
	var px0: Vector2 = m.ow_player.pos
	var gc0 := GameObj.gcounter1
	var tb0: int = m._ow_timer_b
	var rb0 := GmRandom._b.duplicate()
	GameInput.force_held = GameInput.R
	for i in 30:
		m._physics_process(0.0)
	check(m.ow_player.pos == px0 and GameObj.gcounter1 == gc0 and m._ow_timer_b == tb0
			and GmRandom._b == rb0,
		"w5m_ paused: Link, counter1, timer_b and the RandomOG register all stand still (g_Step:33-55 exits above Overworld_Step + timers)")
	# Overworld_Draw one-shots PC/Encounters/BAIT_can_draw (:66-125) and only
	# Overworld_udp re-arms them, which the g_Step exit skips: the map + PAUSED!
	check(not m.ow_player.visible, "w5m_ paused: Link is not drawn (PC_can_draw one-shot, Overworld_Draw:122-124)")
	var qd := SaveGame.quest_duration
	m.quest_timer_state = 1
	m._quest_timer_tick(5000000)
	var qd1 := SaveGame.quest_duration
	m._quest_timer_tick(5016667)
	check(SaveGame.quest_duration == qd1, "w5m_ paused: the quest timer holds (update_QuestTimer:5)")
	_w5m_tap(m, KEY_ENTER)
	check(m.get("overworld_paused") == false and m.ow_player.pos == px0 + Vector2(1, 0)
			and m.ow_player.visible,
		"w5m_ Start again: that same frame runs (toggle sits above the g_Step:33 test)")
	m._qt_last_usec = 5016667
	m._quest_timer_tick(5033334)
	check(SaveGame.quest_duration == qd1 + 16667, "w5m_ resumed: the quest timer accrues again")
	SaveGame.quest_duration = qd
	GameInput.force_held = 0
	# softlock escape (g_Step:35-53): Ctrl+Backspace held while paused arms 180
	# on the first frame, then counts 180 down -> frame 181 = room_goto_(7)
	_w5m_ow(m, field)
	m._physics_process(0.0)
	_w5m_tap(m, KEY_ENTER)
	_w5m_key(KEY_CTRL, true)
	_w5m_key(KEY_BACKSPACE, true)
	var ds: DeathScreen = m._menus.death_screen
	for i in 180:
		m._physics_process(0.0)
	var early := ds.phase
	m._physics_process(0.0)
	check(early == DeathScreen.Phase.NONE and ds.phase == DeathScreen.Phase.CONTINUE_SAVE,
		"w5m_ paused + Ctrl+Backspace for 181 frames -> the Continue/Save screen (g_Step:35-49; phases %d/%d)" % [early, ds.phase])
	_w5m_key(KEY_CTRL, false)
	_w5m_key(KEY_BACKSPACE, false)
	if ds.phase == DeathScreen.Phase.CONTINUE_SAVE:
		# CONTINUE from there: NextLife (121) then a real room, off the overworld
		for i in 6:
			m._physics_process(0.0)
		_w5m_tap(m, KEY_ENTER)
		for i in 160:
			m._physics_process(0.0)
			await process_frame          # DeathScreen finds main via the tree
			if m.mode == 3:
				break
		check(m.mode == 3 and m.player != null and m.ow_player == null,
			"w5m_ ... and CONTINUE re-enters the game in a side-scroll room")

	# --- 4. overworld RandomOG: list indices, order, flute freeze
	# _FIELD ladder D0 B0 60 00 (Overworld_Create.gml:275). byte1 = $F0 -> column 0
	# (enc_spawn_update:61-70); byte2 = 0 -> the skip lands on _a == 0 (:86), so
	# slots 0,1,2 take rows 3,2,1 of column 0 = W,W,S (Overworld_Create:293-314).
	# Same frame, counter1 0 (< 64 -> all random, enc_inst_update:93): slot i
	# reads list index 1+i (:108): $F0 -> bit4 clear, >= 128 -> x -1;
	# $00 -> x +1; $84 (byte 3) -> bit 4 set, >= 128 -> y -1.
	_w5m_ow(m, field)
	m._ow_spawn_timer = 0
	GameObj.gcounter1 = 0
	if "frame_counter" in m.ow_player:
		m.ow_player.frame_counter = 255
	_w5m_bytes([0xA5, 0xF0, 0x00, 0x84, 0x3C, 0x5A, 0x99])
	var exp_b := GmRandom._b.duplicate()
	GmRandom.tick()
	var exp_next := GmRandom._b.duplicate()
	GmRandom._b = exp_b.duplicate()
	m._physics_process(0.0)
	var got := []
	for b in get_nodes_in_group("ow_monsters"):
		if not b.is_queued_for_deletion():
			got.append([b.slot, 4 if b.fairy else (2 if b.strong else 1), b.dir_x, b.dir_y])
	got.sort()
	check(got == [[0, 1, -1, 0], [1, 1, 1, 0], [2, 2, 0, -1]],
		"w5m_ encounter rolls read RandomOG[1], [2] and [1+slot] BEFORE this frame's cascade (got %s)" % [got])
	check(GmRandom._b == exp_next, "w5m_ then the register cascades exactly once (g_Step:71 -> :80)")
	check(GameObj.gcounter1 == 1 and m._ow_timer_b == 9, "w5m_ then counter1 and timer_b step (g_Step:79)")
	# SKIP RANDOM ENCOUNTERS (the port's own option): the three above go, none come, and one that
	# already touches Link opens nothing. The meat still runs out.
	var skip_pos: Vector2 = m.ow_player.pos
	var skip_cell: Vector2i = m.ow_player.pcrc_cell
	DevFlags.skip_encounters = true
	DevFlags.state = true
	_w5m_blob(m, 1).pos = m.ow_player.pos
	m._bait_timer = 5
	var skip_most := 0
	for i in 40:
		m._ow_spawn_timer = 0
		m._physics_process(0.0)
		var skip_n := 0
		for b in get_nodes_in_group("ow_monsters"):
			skip_n += int(not b.is_queued_for_deletion())
		skip_most = maxi(skip_most, skip_n)
	check(skip_most == 0 and m.ow_player != null and m.ow_encounter_type == 0 and m._bait_timer == 0,
		"sk_ SKIP RANDOM ENCOUNTERS: none on the map in 40 frames, no scene opened (got %d)" % skip_most)
	DevFlags.state = false
	m._ow_spawn_timer = 0
	_w5m_bytes([0xA5, 0xF0, 0x00, 0x84, 0x3C, 0x5A, 0x99])
	m._physics_process(0.0)
	var skip_back := 0
	for b in get_nodes_in_group("ow_monsters"):
		skip_back += int(not b.is_queued_for_deletion())
	check(skip_back == 3 and m.ow_player.pos == skip_pos and m.ow_player.pcrc_cell == skip_cell,
		"sk_ with DEV TOOLS STATE off they come again (got %d)" % skip_back)
	DevFlags.skip_encounters = false
	_w5m_ow(m, field)
	m._ow_spawn_timer = 0
	GameObj.gcounter1 = 0
	_w5m_bytes([0xA5, 0xF0, 0x00, 0x84, 0x3C, 0x5A, 0x99])
	m._physics_process(0.0)
	# flute: enc updates exit on flute_timer (:1-4); g_Step:77 skips timers + RNG
	m.ow_player.flute_timer = 3
	var ob := GmRandom._b.duplicate()
	var bpos := []
	for b in get_nodes_in_group("ow_monsters"):
		bpos.append(b.pos)
	m._physics_process(0.0)
	m._physics_process(0.0)
	check(GmRandom._b == ob and GameObj.gcounter1 == 1 and m._ow_timer_b == 9,
		"w5m_ flute tune: RandomOG, counter1 and timer_b are frozen (g_Step:77)")
	# last tune frame: flute_timer is still 1 at the enc updates (they exit),
	# Overworld_Step:363 takes it to 0, so g_Step:77 lets the timers run
	m._physics_process(0.0)
	var apos := []
	for b in get_nodes_in_group("ow_monsters"):
		apos.append(b.pos)
	check(m.ow_player.flute_timer == 0 and apos == bpos and GmRandom._b != ob
			and GameObj.gcounter1 == 2,
		"w5m_ last flute frame: blobs still frozen, timers + RNG run again")
	# a blob whose time runs out keeps its slot through the next spawn pass
	# (:82) and is cleared by the inst update after it (enc_inst_update:25-33)
	_w5m_ow(m, field)
	var bx := OWMonster.make(false)
	bx.life = 1
	bx.pos = m.ow_player.pos + Vector2(108, 108)
	bx.add_to_group("ow_monsters")
	m.add_child(bx)
	m._ow_timer_b = 0
	m._physics_process(0.0)
	var held_slot := not bx.is_queued_for_deletion()
	m._physics_process(0.0)
	check(held_slot and bx.is_queued_for_deletion(),
		"w5m_ an expired blob is cleared by the NEXT frame's inst update, not by the timer")
	# mid-step the spawn cell is pcrc + pc_dir for the WHOLE step
	# (enc_spawn_update:29-35 `if (dest_dist)`), and pcrc on arrival
	_w5m_ow(m, field)
	GameInput.force_held = GameInput.R
	var cells := []
	for i in 16:
		m._physics_process(0.0)
		if m.has_method("_ow_enc_cell"):
			cells.append(m._ow_enc_cell())
	var all_dest := cells.size() == 16
	for c in cells:
		all_dest = all_dest and c == field + Vector2i(1, 0)
	check(all_dest, "w5m_ the encounter cell is the step's destination for all 16 frames")
	GameInput.force_held = 0

	# --- 9. overworld escape valve: :214 draws irandom(1) on every counter1
	# re-aim frame with no random blob and no bait, even with no blob alive
	for row in [[16, 1], [17, 0]]:
		_w5m_ow(m, field)
		GameObj.gcounter1 = row[0]
		GmEngineRng.set_seed(4242)
		for i in row[1]:
			GmEngineRng.irandom(1)
		var want := GmEngineRng.irandom(1000000)
		GmEngineRng.set_seed(4242)
		m._physics_process(0.0)
		check(GmEngineRng.irandom(1000000) == want,
			"w5m_ no blobs, counter1 %d: %d engine draw(s) (enc_inst_update:19,214)" % [row[0], row[1]])

	# --- 9. room start: g_Room_Start.gml:10-17 (128 rows x choose of 17,
	# irandom 31, irandom 31) in EVERY room, then PC_Room_Start.gml:31-41 (17
	# rows x choose 2, choose 2, irandom 2, irandom 3, then a 17-entry shuffle)
	# before the :88-91 disguise rolls, in A rooms
	GmEngineRng.set_seed(99)
	_w5m_ref_room_start()
	var ref_ow := GmEngineRng.irandom(1000000)
	GmEngineRng.set_seed(99)
	m._show_overworld()
	check(GmEngineRng.irandom(1000000) == ref_ow,
		"w5m_ overworld room start = the 384 g_Room_Start draws")
	var heads := []
	var refs := []
	for sd in 12:
		GmEngineRng.set_seed(sd)
		_w5m_ref_room_start()
		_w5m_ref_uwu()
		refs.append([GmEngineRng.irandom(1), GmEngineRng.irandom(2)])
		GmEngineRng.set_seed(sd)
		m._show_scene(m.scenes.find("PalcA_016"))
		m._spawn_player()
		heads.append([m.player.disguise_head_idx, m.player.cucco_disguise_idx])
	check(heads == refs,
		"w5m_ A-room start: the disguise rolls follow the g_Room_Start + dg_UwU_ draws (12 seeds)")

	# --- 10. F9 on a file never saved since its start keeps its puzzles
	var slot0 := SaveGame.current_slot
	for setts in [{}, {"_Randomize_Item_Locations": 1}]:
		SaveGame.register_slot(2, "F9PROBE ", 1, setts, {1: 0x00C0FFEE, 2: 0xFF3F0011})
		SaveGame.current_slot = 2
		SaveGame.load_save()
		SaveGame.file_start_puzzles(0x00C0FFEE, not setts.is_empty())
		var before := _w5m_puzzles()
		GmEngineRng.set_seed(31337)          # mid-run stream state
		DevFlags.state = true
		_press_key(m, KEY_F9)
		DevFlags.state = false
		SaveGame.spell_sequence(0)           # what the next tablet / boulder reads
		SaveGame.boulder_order_arr()
		check(before.length() > 200 and _w5m_puzzles() == before,
			"w5m_ F9 on an unsaved %s file: the same puzzles after the reload" % (
			"plain" if setts.is_empty() else "rando"))
	SaveGame.eliminate_slot(2)
	SaveGame.current_slot = 1
	SaveGame.load_save()
	SaveGame.current_slot = slot0


func _w5m_ref_room_start() -> void:
	for i in 128:
		GmEngineRng.choose(range(17))
		GmEngineRng.irandom(31)
		GmEngineRng.irandom(31)


func _w5m_puzzles() -> String:
	return JSON.stringify([SaveGame.spell_sequences, SaveGame.spell_hylian,
		SaveGame.boulder_order, SaveGame.boulder_dialogue,
		SaveGame.quests.get("_Target_Game_Order", ""),
		SaveGame.quests.get("_Quest_Puzzles_Set", 0)])


# ------------------------------------------------------- W5-MAIN fix round ----

## Records every one-shot sound the real service is asked for.
class RecAudio extends AudioService:
	var log: Array = []
	func play(theme: String) -> void:
		log.append(theme)


## Link stands on `c` and a blob of `kind` (1 weak / 2 strong / 4 fairy) sits on
## his centre: step one frame, `dir` held. Returns the room entered, "" if none.
func _w5m_catch(m: Node, c: Vector2i, kind: int, dir := 0) -> String:
	_w5m_ow(m, c)
	_w5m_blob(m, kind)
	GameInput.force_held = dir
	m._physics_process(0.0)
	GameInput.force_held = 0
	_w5m_settle(m)
	return "" if m.mode == 4 else str(m.current_room)


## Runs a room change to its end; the frames it took.
func _w5m_settle(m: Node) -> int:
	var n := 0
	while (m._leaving.is_valid() or m._change_timer > 0) and n < 400:
		m._physics_process(0.0)
		n += 1
	return n


func _w5m_leave(m: Node, exit: Dictionary) -> void:
	m._travel(exit)
	_w5m_settle(m)


func _w5m_blob(m: Node, kind: int) -> OWMonster:
	var b := OWMonster.make(kind == 2)
	b.fairy = kind == 4
	b.life = 50
	b.pos = m.ow_player.pos + Vector2(8, 8)
	b.add_to_group("ow_monsters")
	m.add_child(b)
	return b


## Objects of the current room by name: placed nodes + the queued _PRXM rows.
func _w5m_rows(m: Node) -> Dictionary:
	var d := {}
	for n in get_nodes_in_group("spawned"):
		if not n.is_queued_for_deletion() and n.has_meta("dbg_spawn"):
			var o := str(n.get_meta("dbg_spawn").obj)
			d[o] = int(d.get(o, 0)) + 1
	for e in m._prxm_pending:
		var o2 := str(e.s.obj)
		d[o2] = int(d.get(o2, 0)) + 1
	return d


## Audio_Room_Start.gml:97-106 on the same stream: shuffle the pool, then town
## _i takes entry _i % 6 (the 7 towns of :94, the pool of Audio_Create:2851-2869).
func _w5m_ref_deal() -> Dictionary:
	var dl := ["mus_Wyng1_MazeIsland_Body.ogg", "mus_IsabelleChiming_OldKasuto.ogg",
		"mus_Wyng1_OldKasuto_Body.ogg", "mus_Z1_Dungeon_Triangle_1a.wav",
		"mus_Castlevania2_BloodyTears_Body.ogg", "mus_Castlevania2_Town_Body.ogg"]
	GmEngineRng.shuffle(dl)
	var towns := ["_Rauru", "_Ruto", "_Saria", "_Mido", "_Nabooru", "_Darunia", "_New_Kasuto"]
	var d := {}
	for i in 7:
		d[towns[i]] = dl[i % 6]
	return d


## PC_Room_Start.gml:33-41
func _w5m_ref_uwu() -> void:
	for i in 17:
		GmEngineRng.choose([1, -1])
		GmEngineRng.choose([1, -1])
		GmEngineRng.irandom(2)
		GmEngineRng.irandom(3)
	GmEngineRng.shuffle(range(17))


func _w5m_ref_pc_start() -> void:
	_w5m_ref_uwu()
	GmEngineRng.irandom(1)
	GmEngineRng.irandom(2)
	GmEngineRng.irandom(1)


func _w5m_fix_checks(m: Node, field: Vector2i) -> void:
	print("== W5-MAIN fix round ==")
	var au := Svc.audio
	var rec := RecAudio.new()            # its _init makes it Svc.audio
	get_root().add_child(rec)
	Player.items = 0

	# --- M1. the scene comes from the zone whose rect holds the cell
	# (Overworld_enc_inst_update.gml:173-207; rects: Overworld_init_data_1.gml
	# :484-516; rooms: the "_Rm" + biome + area + zone keys of dm_enc). Zone 01
	# rows are the control: they were right before.
	for row in [
			[Vector2i(70, 89), "_WestA_22", "FIELD WestA 01"],
			[Vector2i(58, 127), "_WestA_23", "FIELD WestA 02"],
			[Vector2i(94, 114), "_WestA_1E", "DESER WestA 02"],
			[Vector2i(60, 117), "_WestA_28", "FORES WestA 02"],
			[Vector2i(141, 129), "_EastA_22", "FIELD EastA 01"],
			[Vector2i(171, 161), "_EastA_1E", "DESER EastA 02"],
			[Vector2i(81, 222), "_EastA_38", "FIELD EastA 03"],
			[Vector2i(89, 218), "_EastA_32", "SWAMP EastA 03"],
			[Vector2i(76, 210), "_EastA_43", "FORES EastA 03"],
			[Vector2i(201, 208), "_EastA_44", "FORES EastA 04"],
			[Vector2i(204, 219), "_EastA_45", "SWAMP EastA 04"],
			[Vector2i(60, 184), "_DthMt_1D", "DESER DthMt 01"],
			[Vector2i(203, 86), "_DthMt_39", "PATH_ MazIs 01"]]:
		var got := _w5m_catch(m, row[0], 1)
		check(got == row[1], "w5f_ encounter zone: %s at %s -> %s (got '%s')" % [
			row[2], row[0], row[1], got])

	# the area is g.area_name, read from pcrc at the head of Overworld_Step
	# (:26-30), i.e. the cell being LEFT. (48,145) is WestA, (48,146) DthMt, both
	# _PATH_: mid-step no WestA rect holds the target cell, so nothing triggers
	# for the 16 frames of the step; the frame after arrival it is DthMt.
	_w5m_ow(m, Vector2i(48, 145))
	var blob := _w5m_blob(m, 1)
	var hit_at := -1
	for i in 17:
		blob.pos = m.ow_player.pos + Vector2(8, 8)
		GameInput.force_held = GameInput.D if i < 16 else 0
		m._physics_process(0.0)
		if m._leaving.is_valid():
			hit_at = i + 1
			break
	GameInput.force_held = 0
	_w5m_settle(m)
	check(hit_at == 17 and m.current_room == "_DthMt_39",
		"w5f_ crossing an area border: no scene until the frame after arrival (got frame %d, %s)" % [
		hit_at, m.current_room])

	# --- M4. special encounter $63A3 = (163,99): exit before encounter_type is
	# written (:151-157); _EastA_23 has no _Encounter tag, so type 0 and all 7
	# rows (rm_data_init_East_A.gml:531-546: 6 obj 66 + 1 obj 109), no +2 spawn
	# grace (g_Room_Start.gml:584-587, 625-629), no leave sound
	# (update_change_room.gml:34).
	for kind in [1, 2]:
		rec.log.clear()
		var sroom := _w5m_catch(m, Vector2i(163, 99), kind)
		var rows := _w5m_rows(m)
		check(sroom == "_EastA_23" and rows == {"GiruA": 6, "Kakusu008": 1}
				and rec.log.has("_Encounter_Enter"),
			"w5f_ special encounter, blob type %d: all 7 rows of _EastA_23 (got %s %s)" % [
			kind, sroom, rows])
		rec.log.clear()
		_w5m_leave(m, {"name": "_EastA_2320"})
		check(m._ow_spawn_timer == 8 and not rec.log.has("_Encounter_Leave")
				and m.ow_player.pcrc_cell == Vector2i(163, 99),
			"w5f_ ... leaving it: spawn timer 8, no leave sound, back on (163,99) (got %d %s %s)" % [
			m._ow_spawn_timer, rec.log, m.ow_player.pcrc_cell])
	# control: a normal encounter keeps the +2 and the sound
	rec.log.clear()
	_w5m_catch(m, Vector2i(70, 89), 1)
	_w5m_leave(m, {"name": "_WestA_2220"})
	check(m._ow_spawn_timer == 10 and rec.log.has("_Encounter_Leave")
			and m.ow_player.pcrc_cell == Vector2i(70, 89),
		"w5f_ control: a FIELD encounter leaves with 8 + 2 and the leave sound")
	# a blob that catches Link on a _PATH_ cell: is_safe_encounter_rm (the biome
	# spawns no instances) -> in_safe_encounter -> no +2 (g_Room_Start:590-629)
	_w5m_catch(m, Vector2i(61, 78), 1)
	_w5m_leave(m, {"name": "_WestA_3920"})
	check(m._ow_spawn_timer == 8, "w5f_ encounter on a road cell is a safe one: no +2 (got %d)" % m._ow_spawn_timer)

	# --- Minor 4. NO_ENCOUNTER cell: enc_reen is dropped and f.reen stays the
	# cell's own <owrc><pc_dir>_Exit (update_change_room_1a.gml:24-45); the room
	# has no encounter tag -> type 0. (72,213) and (148,191) open from all sides.
	for row in [[Vector2i(72, 213), "_EastA_48", "_EastA_4820"],
			[Vector2i(148, 191), "_EastA_78", "_EastA_7820"],
			[Vector2i(68, 91), "_WestA_3", "_WestA_310"]]:
		var nr := _w5m_catch(m, row[0], 2)
		check(nr == row[1] and str(m.dbg_last_travel).contains(row[2])
				and m.ow_encounter_type == 0,
			"w5f_ NO_ENCOUNTER cell %s: a blob sends Link into the cell's own scene %s (got '%s')" % [
			row[0], row[2], nr])

	# --- Minor 2. Warp_is_warping: no new step (Overworld_Step.gml:31), no
	# contact (enc_inst_update.gml:132); pc_dir still follows the pad (:5-23)
	# and the blobs still move (:130-131)
	_w5m_ow(m, field)
	m.ow_player.warp_state = OWPlayer.WARP_SPIN_DOWN
	m.ow_player.warp_timer = 40
	m.ow_player.warp_is_warping = true
	m.ow_player.move_dir = 2
	blob = _w5m_blob(m, 1)
	blob.pos += Vector2(-3, 0)
	blob.dir_x = 1
	var p0: Vector2 = m.ow_player.pos
	var b0 := blob.pos
	GameInput.force_held = GameInput.R
	for i in 4:
		m._physics_process(0.0)
	check(m.mode == 4 and m.ow_player != null and m.ow_player.pos == p0
			and m.ow_player.move_dir == 1 and blob.pos == b0 + Vector2(4, 0),
		"w5f_ flute warp: Link turns but does not step, a blob walks through him")
	# the frame that ends the warp clears the flag after the enc updates (:500-510)
	GameInput.force_held = 0
	if m.mode == 4:
		m.ow_player.warp_timer = 1
		blob.pos = p0 + Vector2(8, 8)
		blob.dir_x = 0
		m._physics_process(0.0)
		var still: bool = m.mode == 4 and not m.ow_player.warp_is_warping
		m._physics_process(0.0)
		check(still and m._leaving.is_valid(), "w5f_ ... contact works again the frame after the warp ends")

	# --- Minor 1. raft launch: Overworld_Step.gml:344 _Fairy_Greeting
	Player.items = 4
	var dock: Array = m.ow_db.get("rafts", [])[0].a
	_w5m_ow(m, Vector2i(int(dock[0]), int(dock[1])))
	rec.log.clear()
	m.ow_player.arrived = true
	m._check_ow_exits()
	check(m.ow_player.rafting and rec.log == ["_Fairy_Greeting"],
		"w5f_ raft launch plays _Fairy_Greeting (got %s)" % [rec.log])
	m.ow_player.rafting = false
	Player.items = 0

	# --- Minor 8. swamp speed is read off the NEXT cell only (Overworld_Step
	# .gml:45-63) and never applies while RandoTSRC_active (:53-57)
	# (44,117) is swamp, (45,117) is not, both open.
	for row in [[Vector2i(44, 117), GameInput.R, {}, 16, "leaving a swamp"],
			[Vector2i(45, 117), GameInput.L, {}, 31, "entering a swamp"],
			[Vector2i(45, 117), GameInput.L,
				{"_Overworld_TSRC_Randomized": "{\"0420\":1060}"}, 16,
				"entering a swamp with the biomes shuffled"]]:
		RandoData.overlay = row[2]
		_w5m_ow(m, row[0])
		GameObj.gcounter1 = 0
		GameInput.force_held = row[1]
		var n := 0
		while n < 40 and m.mode == 4:
			m._physics_process(0.0)
			n += 1
			if not m.ow_player.stepping():
				break
		GameInput.force_held = 0
		check(n == row[3], "w5f_ %s: %d frames for the cell (got %d)" % [row[4], row[3], n])
	RandoData.clear()

	# --- M2. a fairy blob opens the terrain's scene with encounter_type 4
	# (enc_inst_update.gml:202-206): no roaming enemies (update_go_spawn_1b
	# .gml:1; GameObject_create.gml:84-91 for anything a spawner makes), one obj
	# 199 at x = rm_w_ (go_spawn_priorities.gml:136-145), 80 px above the ground
	# (RestoreFairy_init2.gml:10-17). _WestA_22 is 96 columns wide -> x 384, xl
	# 380; its floor is where Link stands.
	Player.hp = 10
	rec.log.clear()
	var froom := _w5m_catch(m, Vector2i(70, 89), 4)
	var fairies: Array = []
	for n in get_nodes_in_group("spawned"):
		if n is RestoreFairy and not n.is_queued_for_deletion():
			fairies.append(n)
	check(froom == "_WestA_22" and Player.hp == 10 and _w5m_rows(m).is_empty()
			and rec.log.has("_Encounter_Enter"),
		"w5f_ fairy blob: enters _WestA_22, no heal on touch, no enemies (got '%s' hp %d %s)" % [
		froom, Player.hp, _w5m_rows(m)])
	var fpos: Vector2 = fairies[0].position if fairies.size() == 1 else Vector2.INF
	var floor_y: int = m.player.yt + Player.HH if m.player != null else 0
	check(fairies.size() == 1 and fpos == Vector2(380, floor_y - 80),
		"w5f_ ... one fairy at xl 380, 80 px above the floor %d (got %d at %s)" % [
		floor_y, fairies.size(), fpos])
	if fairies.size() == 1:
		for i in 2:
			m._physics_process(0.0)      # Link is placed
		# in_safe_encounter: 160 px either side of the entry exit's centre leaves
		# (PC_update_1c.gml:169-190); that exit is column 48, width 2 -> xc 392:
		# x 232..551 stays, 231 and 552 leave. x = xl + 8.
		var res := []
		for x in [232, 551, 231]:
			m.player.xl = x - 8
			m._check_exits()
			_w5m_settle(m)
			res.append(m.mode == 4)
		check(res == [false, false, true] and m._ow_spawn_timer == 8
				and m.ow_player != null and m.ow_player.pcrc_cell == Vector2i(70, 89),
			"w5f_ ... leaves 160 px from the entry, no +2 grace (got %s)" % [res])
		_w5m_catch(m, Vector2i(70, 89), 4)
		for i in 2:
			m._physics_process(0.0)
		m.player.xl = 552 - 8
		m._check_exits()
		_w5m_settle(m)
		check(m.mode == 4, "w5f_ ... and 160 px to the right as well")
		_w5m_catch(m, Vector2i(70, 89), 1)
		for i in 2:
			m._physics_process(0.0)
		m.player.xl = 100
		m._check_exits()
		_w5m_settle(m)
		check(m.mode == 3 and not _w5m_rows(m).is_empty(),
			"w5f_ control: a weak encounter has enemies and no 160 px exit")
		# the fairy itself: BodyHB row 3 = (1,8) 7x4 (combat.json body_hb 3),
		# lock on touch, +2 HP on odd counter frames up to the maximum
		_w5m_catch(m, Vector2i(70, 89), 4)
		var fa: RestoreFairy = null
		for n in get_nodes_in_group("spawned"):
			if n is RestoreFairy and not n.is_queued_for_deletion():
				fa = n
		# her slot's alternate frame (GO_can_collide_this_frame.gml)
		GameObj.gcounter1 = 1 - (int(fa.get_meta("update_idx", -1)) & 1)
		m.player.xl = int(fa.position.x) - 4
		m.player.yt = int(fa.position.y) + 12        # below yt + 8 + 4: no touch
		m.player.update_hitboxes()                   # g_Step_A2.gml:29-32, before the pump
		fa.tick(m.player)
		var untouched: bool = not m.player.pc_lock
		m.player.yt = int(fa.position.y) + 11
		m.player.update_hitboxes()
		fa.tick(m.player)
		check(untouched and m.player.pc_lock, "w5f_ the fairy is touched on its 7x4 body box only")
		for i in 400:
			GameObj.gcounter1 = (GameObj.gcounter1 + 1) & 255
			GameObj.gcounter0 = (GameObj.gcounter0 + 1) & 255
			Player.update_stat_restore()         # g_Step_A2.gml:8, before the pump
			fa.tick(m.player)
			if fa.is_queued_for_deletion():
				break
		check(Player.hp == Player.HP_MAX and not m.player.pc_lock and fa.is_queued_for_deletion(),
			"w5f_ ... and fills the hearts, then leaves")
	Player.hp = Player.HP_MAX

	# --- M3. rmB_NextLife from CONT and DEAD (g_Room_Start.gml:362-407): hp, mp
	# to the maximum, xpDrain 0; CONT also lives and xpNext (:392-407)
	var ds: DeathScreen = m._menus.death_screen
	for how in ["game over", "FORCE GAMEOVER", "softlock escape"]:
		if how == "softlock escape":
			_w5m_ow(m, field)
		else:
			m._show_scene(m.scenes.find("PalcA_016"))
			m._spawn_player()
		await process_frame
		Player.hp = 3
		Player.mp = 5
		Player.xp_drain = 77
		Player.xp = 40
		Player.xp_next = 9999
		Player.lives = 1
		match how:
			"game over":
				Player.hp = 0
				m._menus.open_death(m.player)
			"FORCE GAMEOVER":
				Player.lives = 0
				m.force_continue_save()
			_:
				_w5m_tap(m, KEY_ENTER)
				_w5m_key(KEY_CTRL, true)
				_w5m_key(KEY_BACKSPACE, true)
				for i in 181:
					m._physics_process(0.0)
				_w5m_key(KEY_CTRL, false)
				_w5m_key(KEY_BACKSPACE, false)
		var guard := 0
		while ds.phase != DeathScreen.Phase.CONTINUE_SAVE and guard < 2000:
			m._physics_process(0.0)
			guard += 1
		for i in 8:
			m._physics_process(0.0)
		_w5m_tap(m, KEY_ENTER)
		guard = 0
		while ds.is_open() and guard < 400:
			m._physics_process(0.0)
			await process_frame
			guard += 1
		m._physics_process(0.0)
		var want_next := 9999
		for s in 3:
			var xn := Player.xp_next_for(s)
			if xn > Player.xp:
				want_next = mini(want_next, xn)
		check(m.mode == 3 and Player.hp == Player.HP_MAX and Player.mp == Player.MP_MAX
				and Player.xp_drain == 0 and Player.lives == DeathScreen.STARTING_LIVES,
			"w5f_ CONTINUE after %s: full hp and mp, no xp drain, fresh lives (got hp %d mp %d drain %d lives %d)" % [
			how, Player.hp, Player.mp, Player.xp_drain, Player.lives])
		check(Player.xp_next == want_next,
			"w5f_ ... xpNext is the lowest threshold above the xp (got %d, want %d)" % [
			Player.xp_next, want_next])
		_w5m_settle(m)
	Player.hp = 0
	Player.mp = 1
	Player.xp_drain = 9
	ds._enter_nextlife(false)
	check(Player.hp == Player.HP_MAX and Player.mp == Player.MP_MAX and Player.xp_drain == 0,
		"w5f_ NextLife after a plain death refills on entry too (DEAD, :364-372)")
	ds._close()
	m._menus.gui_state = MenuDirector.GuiState.NONE
	Player.xp_drain = 9
	m.file_run_start_resets()
	check(Player.xp_drain == 0, "w5f_ starting a file drops a pending xp drain (FILE, :372)")

	# --- Minor 6. Audio_Room_Start.gml:95-109: at EVERY room start while
	# coming_from is FILE or CONT the town-music pool is shuffled once and dealt.
	# Audio is created after g (obj_start_Create.gml:67-70), so its Room Start
	# follows g's (incl. PC_Room_Start); enemies spawn later still (g_Step:81-88).
	for sd in [3, 4, 5]:
		GmEngineRng.set_seed(sd)
		_w5m_ref_room_start()
		_w5m_ref_pc_start()
		var ref_a := _w5m_ref_deal()
		GmEngineRng.set_seed(sd)
		m.start_run_at("_TownA_120")
		check(Halloween._town_music == ref_a, "w5f_ FILE/CONT room entry deals the town tracks after the PC draws (seed %d)" % sd)
		for ph in ["ContinueSave", "NextLife from CONT", "title", "file select"]:
			GmEngineRng.set_seed(sd + 50)
			_w5m_ref_room_start()
			var ref_b := _w5m_ref_deal()
			var nx := GmEngineRng.irandom(1000000)
			GmEngineRng.set_seed(sd + 50)
			match ph:
				"ContinueSave":
					ds._enter_continue_save()
				"NextLife from CONT":
					ds._enter_nextlife(true)
				"title":
					m.goto_title()
				"file select":
					m._enter_file_select()
			var got_nx := GmEngineRng.irandom(1000000)
			check(Halloween._town_music == ref_b and got_nx == nx,
				"w5f_ %s deals the town tracks, and draws nothing else (seed %d)" % [ph, sd])
			ds._close()
		m._fsel.queue_free()
		m._fsel = null
		m._menus.gui_state = MenuDirector.GuiState.NONE
		var keep: Dictionary = Halloween._town_music.duplicate()
		ds._enter_nextlife(false)
		check(Halloween._town_music == keep, "w5f_ NextLife from DEAD does not deal (seed %d)" % sd)
		ds._close()

	# go_spawn_enter_room.gml:10 `mod_SAFE_ENCOUNTER_ENEMIES && irandom(1)` (the
	# mod ships 1, init_mod_control_props.gml:165): one draw per A-room entry,
	# after the entry spawns. _WestA_39 has no rows, so it is the only one.
	_w5m_catch(m, Vector2i(61, 78), 1)
	var draws := []
	for i in 3:                                  # EnterRoom_SpawnGO_DELAY 2
		GmEngineRng.set_seed(77)
		m._physics_process(0.0)
		var after := GmEngineRng.irandom(1000000)
		var d := -1
		for k in 4:
			GmEngineRng.set_seed(77)
			for q in k:
				GmEngineRng.irandom(1)
			if GmEngineRng.irandom(1000000) == after:
				d = k
				break
		draws.append(d)
	check(draws == [0, 1, 0], "w5f_ one engine draw on the second frame of a room, none after (got %s)" % [draws])

	# --- Minor 9. the overworld marks draw on the engine stream
	# hidden exits: choose(0,1,-1) x then y when the window opens
	# (Overworld_udp.gml:236-242); `!irandom(1)` skips +16 outside it (:294-297)
	var hx := OWHiddenExits.new()
	OWHiddenExits.enabled = true
	var hok := true
	for sd in 12:
		GmEngineRng.set_seed(sd)
		var wx: int = GmEngineRng.choose([0, 1, -1])
		var wy: int = GmEngineRng.choose([0, 1, -1])
		GmEngineRng.set_seed(sd)
		hx.counter = 31
		hx.tick()
		hok = hok and hx.xoff == wx and hx.yoff == wy
		GmEngineRng.set_seed(sd)
		var skip := GmEngineRng.irandom(1) == 0
		GmEngineRng.set_seed(sd)
		hx.counter = 63
		hx.tick()
		hok = hok and hx.counter == (80 if skip else 64)
	check(hok, "w5f_ hidden-exit marks: jitter x, y and the skip come off the engine stream (12 seeds)")
	OWHiddenExits.enabled = false
	hx.free()
	# boots sparkle: WaterSparkle_get_new_rc.gml shuffles the 12 spots per
	# refresh; the pool shuffle of Overworld_Create.gml:362 is once per boot, so
	# entering the overworld draws nothing for it
	var spots := [3, 17, 23, 36, 48, 66, 69, 87, 97, 100, 118, 83]
	var sok := true
	for sd in 12:
		GmEngineRng.set_seed(sd)
		var l := spots.duplicate()
		GmEngineRng.shuffle(l)
		var want: int = l[0] | ((l[1] + 8) << 8) | ((l[2] + 128) << 16) | ((l[3] + 136) << 24)
		GmEngineRng.set_seed(sd)
		sok = sok and OWSparkle._new_rc() == want
	check(sok, "w5f_ boots sparkle: a new spot quad is one 12-entry engine shuffle (12 seeds)")
	GmEngineRng.set_seed(8)
	var s0 := GmEngineRng.irandom(1000000)
	GmEngineRng.set_seed(8)
	var sp1 := OWSparkle.new()
	var sp2 := OWSparkle.new()
	check(GmEngineRng.irandom(1000000) == s0 and sp1.pixels[0] == sp2.pixels[0],
		"w5f_ boots sparkle: the seed quads are drawn once per boot, not per entry")
	sp1.free()
	sp2.free()

	rec.queue_free()
	Svc.audio = au
	Player.hp = Player.HP_MAX
	Player.mp = Player.MP_MAX


# ===================== second audit of the main batch =======================
## The first object of the pump, with an engine draw of its own.
class W5gActor extends Node2D:
	var drew := -1
	var queued := -1
	var placed := -1
	func tick(_pl: Player) -> void:
		var m: Node = get_parent()
		drew = GmEngineRng.irandom(1000000)
		queued = m._prxm_pending.size()
		placed = m._prxm_alive.size()
		remove_from_group("enemies")


## A FileSelect whose NextLife hand-off is complete.
class W5gFileSelect extends FileSelect:
	func tick() -> void:
		run_ready = true


## Start the file through the real FILE path.
func _w5g_load(m: Node) -> void:
	var fs := W5gFileSelect.new()
	m._fsel = fs
	m.add_child(fs)
	m._tick_file_select()
	_w5m_settle(m)


## Die for good and take CONTINUE on the ContinueSave screen.
func _w5g_game_over(m: Node) -> void:
	var ds: DeathScreen = m._menus.death_screen
	Player.lives = 1
	Player.hp = 0
	m._menus.open_death(m.player)
	var guard := 0
	while ds.phase != DeathScreen.Phase.CONTINUE_SAVE and guard < 2000:
		m._physics_process(0.0)
		guard += 1
	for i in 8:
		m._physics_process(0.0)
	_w5m_tap(m, KEY_ENTER)
	guard = 0
	while ds.is_open() and guard < 400:
		m._physics_process(0.0)
		await process_frame
		guard += 1
	m._physics_process(0.0)
	_w5m_settle(m)


## Leave the current room by its exit `ename`; where Link stands on the map.
func _w5g_leave(m: Node, ename: String) -> Vector2i:
	for x in m.spawn_db["rooms"][m.current_room]["exits"]:
		if str(x.name) == ename:
			_w5m_leave(m, x)
			return m.ow_player.pcrc_cell
	return Vector2i(-9, -9)


func _w5g_checks(m: Node) -> void:
	print("== W5 second audit: game over in an encounter, entry pass, fairy ==")
	var au := Svc.audio
	var rec := RecAudio.new()
	get_root().add_child(rec)
	var town0 := SaveGame.cont_town
	var items0 := Player.items
	Player.items = 0

	# --- P1. update_change_room_1a.gml:3 `_EXITING_RM_ENC` is the encounter tag
	# of the room being LEFT; without it :73-90 set pcrc from that exit's own
	# _OWRC. Rauru's right exit _TownA_210 belongs to cell (86, 93); the encounter
	# was at (70, 89).
	var enc := Vector2i(70, 89)
	var town := Vector2i(86, 93)
	SaveGame.cont_town = 1
	check(_w5m_catch(m, enc, 1) == "_WestA_22", "w5g_ setup: a weak encounter in _WestA_22")
	await _w5g_game_over(m)
	check(m.current_room == "_TownA_2" and m.player.xl >> 3 == 93,
		"w5g_ setup: CONTINUE starts at Rauru's save house (got %s, column %d)" % [m.current_room, m.player.xl >> 3])
	rec.log.clear()
	var at := _w5g_leave(m, "_TownA_210")
	check(at == town and not rec.log.has("_Encounter_Leave"),
		"w5g_ game over in an encounter, CONTINUE, leave town: Link is at the town %s, no encounter sound (got %s, %s)" % [
		town, at, rec.log.has("_Encounter_Leave")])

	_w5m_catch(m, enc, 1)
	m.goto_title()
	_w5g_load(m)
	check(m.mode == m.Mode.SIDE_SCROLL and m.current_room == "_TownA_2",
		"w5g_ setup: title, then the file starts in Rauru (got %s)" % m.current_room)
	rec.log.clear()
	at = _w5g_leave(m, "_TownA_210")
	check(at == town and not rec.log.has("_Encounter_Leave"),
		"w5g_ quit to the title from an encounter, load, leave town: at the town (got %s, %s)" % [
		at, rec.log.has("_Encounter_Leave")])

	# DEAD re-enters the same room (:16-19), which still has its tag: pcrc is kept
	_w5m_catch(m, enc, 1)
	m.death_refresh()
	m._physics_process(0.0)
	_w5m_settle(m)
	var same: bool = m.current_room == "_WestA_22" and m.player != null
	rec.log.clear()
	at = _w5g_leave(m, "_WestA_2220")
	check(same and at == enc and rec.log.has("_Encounter_Leave"),
		"w5g_ a normal death in an encounter, then leaving: back on the encounter cell %s with the sound (got %s, %s)" % [
		enc, at, rec.log.has("_Encounter_Leave")])

	# --- Minor 3. g_Room_Start.gml:219-220 FILE zeroes the encounter type
	_w5m_catch(m, enc, 4)
	var fairy_before: bool = _w5m_rows(m).is_empty() and m.ow_encounter_type == 4
	SaveGame.cont_town = 0
	m.goto_title()
	_w5g_load(m)
	check(fairy_before and m.ow_encounter_type == 0 and m.current_room == "_WestA_00",
		"w5g_ a file that never used a save house starts in the North Palace, type 0 (got %s, type %d)" % [
		m.current_room, m.ow_encounter_type])
	# the save house itself: update_Dialogue.gml:47-51
	_w5p_enter(m, "_TownA_53", "")
	var slot0 := SaveGame.current_slot
	m.house_service("save")
	var saved_town := SaveGame.cont_town
	SaveGame.cont_town = 0
	SaveGame.load_save()
	check(saved_town == int(SaveGame.cont_town) and saved_town == 1 + ["_Rauru", "_Ruto", "_Saria", "_Mido"].find(
			str(m.spawn_db["towns"].get("_TownA_53", ""))),
		"w5g_ saving in a house makes its town the start, and the file keeps it (got %d, %d)" % [
		saved_town, SaveGame.cont_town])
	SaveGame.current_slot = slot0
	SaveGame.cont_town = town0
	Player.hp = Player.HP_MAX
	Player.lives = 3

	# --- Minor 1. g_Step.gml:82-93: go_spawn_enter_room (entry _PRXM pass, then
	# irandom(1)) runs before g_Step_A2, so the first pump already steps the
	# entry spawns and an actor's own draw comes second
	for rm in ["PalcA_016", "WestA_034"]:
		m._show_scene(m.scenes.find(rm))
		m._spawn_player()
		await process_frame
		var rows: int = m._prxm_pending.size()
		var a := W5gActor.new()
		m.add_child(a)
		a.add_to_group("enemies")
		GmEngineRng.set_seed(77)
		GmEngineRng.irandom(1)
		var second := GmEngineRng.irandom(1000000)
		GmEngineRng.set_seed(77)
		m._physics_process(0.0)
		var early: bool = a.drew != -1 or m._prxm_pending.size() != rows or GameObj.gcounter1 != 39
		m._physics_process(0.0)
		check(not early and GameObj.gcounter1 == 40,
			"w5j_ %s: nothing moves on the first frame, counter1 40 on the first live one (got %s, %d)" % [
			rm, early, GameObj.gcounter1])
		check(a.drew == second, "w5g_ %s: the entry draw comes before the actors' first step" % rm)
		check(rows > 0 and a.placed > 0 and a.placed + a.queued == rows,
			"w5g_ %s: the rows in view are placed before it too (%d rows, %d placed)" % [
			rm, rows, a.placed])
		a.queue_free()

	# --- Minor 2. collide_pc_body.gml:9 tests the PC BodyHB, row 26 = (1,0) 14x30
	# (combat.json body_hb 26); the fairy's is row 3 = (1,8) 7x4. Fairy at
	# (300,300): x 301..307, y 308..311. Link touches from xl 287 (right edge
	# 301 + 1) to 306, and from yt 279 down.
	var p: Player = m.player
	GameInput.held = 0
	var touch := []
	GameObj.gcounter1 = 0                    # slot -1 tests on even frames
	for q in [[286, 300], [287, 300], [306, 300], [307, 300], [300, 278], [300, 279]]:
		var f := RestoreFairy.new()
		f.greeting_played = true
		f.place_px(300, 300)
		m.add_child(f)
		p.xl = q[0]
		p.yt = q[1]
		p.update_hitboxes()
		f.tick(p)
		touch.append(f.sub_state == RestoreFairy.Sub.RSTR)
		f.free()
		p.pc_lock = false
	check(touch == [false, true, true, false, false, true],
		"w5g_ the fairy tests Link's 14x30 body box (got %s)" % [touch])

	# --- n3. RestoreFairy_update.gml:18-21: SpellFlash_PC_timer = timer | 16 each
	# frame, after update_Pallete_1a counted it: 16, then 31 down to 16, again and
	# again. Nothing clears it at the end (:36-40), so it runs out on its own.
	var fa := RestoreFairy.new()
	fa.greeting_played = true
	fa.place_px(300, 300)
	m.add_child(fa)
	p.xl = 300
	p.yt = 300
	p.update_hitboxes()
	Player.hp = 1
	p.spell_flash_timer = 0
	fa.tick(p)
	var want := [16]
	for i in 34:
		want.append(31 - i % 16)
	var got := []
	var tints := {}
	for i in 35:
		p._tick_spell_flash()
		if i > 0:
			tints[p._pal_key] = true
		fa.tick(p)
		got.append(p.spell_flash_timer)
	check(got == want and tints.size() == 4,
		"w5g_ at the fairy Link's flash runs 31..16 through all 4 tints (got %s, %d tints)" % [
		got.slice(0, 5), tints.size()])
	Player.hp = Player.HP_MAX
	var last := 0
	while fa.sub_state == RestoreFairy.Sub.RSTR and not fa.is_queued_for_deletion():
		GameObj.gcounter1 = (GameObj.gcounter1 + 1) & 255
		GameObj.gcounter0 = (GameObj.gcounter0 + 1) & 255
		Player.update_stat_restore()
		p._tick_spell_flash()
		fa.tick(p)
		last = p.spell_flash_timer
	var left := 0
	while p.spell_flash_timer > 0 and left < 99:
		p._tick_spell_flash()
		left += 1
	p._tick_spell_flash()
	check(last >= 16 and left == last and p._pal_key < 20 and not p.pc_lock,
		"w5g_ ... and runs out after she leaves (%d frames left)" % last)
	Player.items = items0
	Svc.audio = au
	rec.queue_free()
	await process_frame


# ===================== W5-HUD ===============================================
## The CanvasLayer number `n` draws on (0 = the world canvas).
func _w5h_layer(n: Node) -> int:
	var q := n
	while q != null:
		if q is CanvasLayer:
			return (q as CanvasLayer).layer
		q = q.get_parent()
	return 0


## Where local point `at` of `n` lands on the 480x270 screen.
func _w5h_px(m: Node, n: CanvasItem, at := Vector2.ZERO) -> Vector2:
	m.cam.force_update_scroll()
	return n.get_global_transform_with_canvas() * at


func _w5h_child(m: Node, klass: GDScript) -> CanvasItem:
	for l in m.get_children():
		if l is CanvasLayer:
			for c in l.get_children():
				if is_instance_of(c, klass):
					return c
	return null


func _w5h_checks(m: Node, field: Vector2i) -> void:
	print("== W5-HUD: dialogue flashes, ShadowLonk anchor, HUD on the surface ==")
	m._exit_ow_mode()
	Player.hp = Player.HP_MAX
	m._show_scene(m.scenes.find("PalcA_016"))
	m._spawn_player()
	GameInput.force_held = 0
	for i in 60:
		m._physics_process(0.0)

	# --- A1. g_Step.gml:76-93 runs g_Step_A2 under the DIALOGUE gui states, and
	# g_Step_A2.gml:10-13 counts every palette timer once (update_Pallete_1a.gml
	# :86-109) before PC_update_1: one per frame, box opening, up, closing, gone
	var box: DialogueBox = get_nodes_in_group("dialogue_ui")[0]
	m.player.spell_flash_timer = 200
	m._bgr_flash = 200
	box.open_text("HELLO")
	var spell_ok := true
	var bgr_ok := true
	var up_frames := 0
	for i in 30:
		m._physics_process(0.0)
		up_frames += int(DialogueBox.is_open)
		spell_ok = spell_ok and m.player.spell_flash_timer == 199 - i
		bgr_ok = bgr_ok and m._bgr_flash == 199 - i
	check(up_frames == 30 and spell_ok,
		"w5h_ the spell flash counts 30 in 30 frames under a dialogue box (got %d)" % (
		200 - m.player.spell_flash_timer))
	check(bgr_ok, "w5h_ the background flash too (got %d)" % (200 - m._bgr_flash))
	box.close()
	m.player.spell_flash_timer = 100
	m._bgr_flash = 100
	spell_ok = true
	for i in 90:
		m._physics_process(0.0)
		spell_ok = spell_ok and m.player.spell_flash_timer == 99 - i \
			and m._bgr_flash == 99 - i
	check(not DialogueBox.is_open and spell_ok,
		"w5h_ box closed: still exactly one per frame (got %d and %d of 90)" % [
		100 - m.player.spell_flash_timer, 100 - m._bgr_flash])
	m.player.spell_flash_timer = 0
	m._bgr_flash = 0
	# update_rm_brightness (update_Pallete_1a.gml:110) runs there as well: the
	# candle (f.items & 1) lights a dark room to 1 while a box is up
	m._show_scene(m.scenes.find("WestA_034"))   # no torches
	m._spawn_player()
	await process_frame                      # the previous room's are gone
	m._physics_process(0.0)                  # its two entry frames
	m._physics_process(0.0)
	var it0 := Player.items
	var dc0: int = m._dark_class
	Player.items &= ~1
	m._dark_class = 0
	m._tick_room_light()
	var dark0: int = m.rm_brightness
	box.open_text("HELLO")
	Player.items |= 1
	m._physics_process(0.0)
	check(dark0 == 0 and DialogueBox.is_open and m.rm_brightness == 1,
		"w5h_ room light follows under a dialogue box (0 -> 1, got %d -> %d)" % [dark0, m.rm_brightness])
	box.close()
	for i in 60:
		m._physics_process(0.0)
	Player.items = it0
	m._dark_class = dc0
	m._tick_room_light()

	# --- A2. GameObject_create.gml:46 x = spawn_xl + sprite_index_xoff: obj 35's
	# placement sprite is 539 (GameObjectData_Create.gml:863), 32x32 origin
	# 16,16. Row x 576 y 432 (rm_data_init_Palc_G.gml:1408) -> centre 592, top
	# 432; the port's body is 16 wide -> xl 584
	var srow := {}
	for s in m.spawn_db["tiles"]["PalcG_064"]["spawns"]:
		if str(s.obj) == "ShadowLonk01":
			srow = s
	var sl: BossShadowLonk = m._make_stream_boss("ShadowLonk01", srow)
	check(int(srow.x) == 576 and sl.xl + BossShadowLonk.WW / 2 == 592 and sl.yt == 432,
		"w5h_ ShadowLonk spawns centred on 592, top 432 (got %d, %d)" % [
		sl.xl + BossShadowLonk.WW / 2, sl.yt])
	sl.free()

	# --- B. HUD_Draw is a Draw event at depth -264 (HUD_Create.gml:8), menus
	# are -272 (Menu_Create.gml:1): all of it lands on application_surface,
	# which Surface_Draw_End.gml:19-37 shifts by the shake (Draw End, after
	# every Draw) and Surface_Draw_GUI_Begin.gml:2-76 then shades. The graphics
	# effects editor is a Draw GUI object, on top of both.
	# Magic head: x = viewXL + X_BASE 112 (HUD_Create.gml:24-28), y = viewYT +
	# HUD_YOFF1 4 + 9 = 13 (g_Create.gml:1138, HUD_Create.gml:21-22). In the
	# port that is local (112, 11) of the strip.
	var hud: HUD = m._hud
	var head := Vector2(112, 11)
	var views := {}
	for rm in ["PalcA_016", "EastA_014", "TownA_007", "WestA_034"]:
		m._show_scene(m.scenes.find(rm))
		m._spawn_player()
		for i in 40:
			m._physics_process(0.0)
		var at := _w5h_px(m, hud, head)
		var wtl := -_w5h_px(m, m.current)
		views[Vector2i(wtl)] = rm
		check(at == Vector2(112, 13) and Vector2i(wtl) == Vector2i(GmView.xl, GmView.yt)
				and hud.is_visible_in_tree(),
			"w5h_ %s, view %s: the magic head is at (112, 13) (got %s)" % [rm, Vector2i(wtl), at])
	check(views.size() >= 3, "w5h_ ... over at least three different views (got %s)" % [views.keys()])
	# follows a scrolling view on the same frame
	var scrolled := {}
	var still := true
	GameInput.force_held = 2
	for i in 90:
		m._physics_process(0.0)
		scrolled[GmView.xl] = true
		still = still and _w5h_px(m, hud, head) == Vector2(112, 13)
	GameInput.force_held = 0
	check(still and scrolled.size() > 20,
		"w5h_ ... and stays there while the view scrolls (%d positions)" % scrolled.size())

	# what draws where
	var fx := _w5h_layer(m.get_node("FX"))
	check(_w5h_layer(hud) < fx, "w5h_ the HUD is under the post-process passes")
	check(hud.get_canvas() == m.get_canvas()
			and hud.z_index > RenderLayers.TILE_FG_BASE + RenderLayers.TILE_LAYERS_MAX
			and hud.z_index < RenderLayers.FRONT_OF_TILES,
		"w5h_ the HUD (-264) is over the FG tiles and flyers, under rocks and bubbles (-273)")
	# a fall scene covers the strip (HUD_Step.gml:4 stops drawing it while
	# ChangeRoom_timer runs)
	var fall := FallSceneOverlay.new(4)
	m.add_child(fall)
	check(fall.get_canvas() == hud.get_canvas() and fall.z_index > hud.z_index,
		"w5h_ the fall scene covers the HUD")
	fall.free()
	m._enter_file_select()
	var fs: CanvasItem = m._fsel
	check(_w5h_layer(fs) < fx, "w5h_ file select is shaded (Draw event)")
	fs.queue_free()
	m._fsel = null
	m._set_mode(m.Mode.SIDE_SCROLL)
	m._show_scene(m.scenes.find("WestA_034"))
	m._spawn_player()
	for i in 40:
		m._physics_process(0.0)
	var menus := {"dialogue": box, "pause menu": m._menus.pause_menu,
		"level-up menu": m._menus.level_up_menu, "options": m._menus.options_menu,
		"quit box": m._quit_menu, "death screens": m._menus.death_screen}
	for k in menus:
		check(_w5h_layer(menus[k]) < fx and _w5h_layer(menus[k]) > _w5h_layer(hud),
			"w5h_ %s: over the HUD, under the post-process passes" % k)
	check(_w5h_layer(m._menus.gee_menu) > fx, "w5h_ the graphics-effects editor stays on top (Draw GUI)")

	# --- shake: the finished surface moves, HUD and menus included
	# (Surface_Draw_End.gml:19-37 draws it at +xoff, +yoff)
	m._thunder_shake_start()
	var seen := {}
	var hud_ok := true
	var world_ok := true
	var menu_ok := true
	var gee_ok := true
	for i in 23:
		m._physics_process(0.0)
		var off := Vector2(BossDirector.shake_off)
		seen[off] = true
		hud_ok = hud_ok and off != Vector2.ZERO and _w5h_px(m, hud, head) == Vector2(112, 13) + off
		world_ok = world_ok and _w5h_px(m, m.current) == off - Vector2(GmView.xl, GmView.yt)
		for k in menus:
			menu_ok = menu_ok and (menus[k] as CanvasItem).get_global_transform_with_canvas().origin \
				- (menus[k] as CanvasItem).get_global_transform().origin == off
		gee_ok = gee_ok and (m._menus.gee_menu as CanvasItem).get_global_transform_with_canvas() \
			== (m._menus.gee_menu as CanvasItem).get_global_transform()
	check(seen.size() > 3 and hud_ok, "w5h_ THUNDER shake: the HUD moves by the offset (%d offsets)" % seen.size())
	check(world_ok, "w5h_ ... the room moves by the same offset, right for +x")
	check(menu_ok, "w5h_ ... so do the dialogue box and the menus")
	check(gee_ok, "w5h_ ... the graphics-effects editor does not")
	for i in 3:
		m._physics_process(0.0)
	check(BossDirector.shake_off == Vector2i.ZERO and _w5h_px(m, hud, head) == Vector2(112, 13)
			and _w5h_px(m, m.current) == -Vector2(GmView.xl, GmView.yt),
		"w5h_ shake over: HUD and room back in place")
	# a boss, Smasher or THUNDER shake is the same global (g.ScreenShake_*), so it
	# keeps counting under the pause menu (Surface_Step.gml:40-74)
	BossDirector.set_shake(16, 1, 0)
	m._menus.gui_state = MenuDirector.GuiState.PAUSE
	for i in 10:
		m._physics_process(0.0)
	check(BossDirector.shake_timer == 6 and absi(BossDirector.shake_off.x) == 1,
		"w5h_ a trap's shake counts on while the game is paused (timer 16 -> %d in 10 frames)" % BossDirector.shake_timer)
	m._menus.gui_state = MenuDirector.GuiState.NONE
	BossDirector.clear_shake()
	m._physics_process(0.0)

	# Surface is persistent and its Step runs in every room (Surface_Step.gml
	# :40-74): a shake still running when Link leaves goes on outside and ends
	m._thunder_shake_start()
	for i in 5:
		m._physics_process(0.0)
	_w5m_ow(m, field)
	m._physics_process(0.0)
	var off1 := Vector2(BossDirector.shake_off)
	var on_ow: bool = off1 != Vector2.ZERO and m.cam.offset == -off1
	for i in 30:
		m._physics_process(0.0)
	check(on_ow and m.mode == m.Mode.OVERWORLD and m.cam.offset == Vector2.ZERO,
		"w5h_ a shake carried onto the overworld goes on there and ends (camera offset %s)" % m.cam.offset)

	# g_Room_Start.gml:948 makes the HUD in "A" rooms only
	_w5m_ow(m, field)
	check(m.mode == m.Mode.OVERWORLD and not hud.visible, "w5h_ no HUD on the overworld")
	m._exit_ow_mode()
	m._show_scene(m.scenes.find("PalcA_016"))
	m._spawn_player()
	await process_frame


func _w5p_enter(m: Node, room: String, exit: String, held := 0) -> void:
	m._change_reset()
	m._enter_room(room, exit, m.mode == 4)
	GameInput.force_held = held
	for i in 2:
		m._physics_process(0.0)


func _layer_mats(m: Node) -> Array:
	var out := []
	for c in m.current.get_children():
		if c is TileMapLayer and c.has_meta("pal_pi"):
			out.append(c.material)
	return out


## g_Room_Start_2.gml:10-60 sets the light of a room before its first picture: 0, the candle,
## the torches that come lit; rooms without "_Dark" get the full 2.
func _dark_entry_checks(m: Node) -> void:
	print("== dark rooms: the light on entry ==")
	var it0 := Player.items
	Player.items = 0
	if m.mode == 4:
		m._exit_ow_mode()
	var rooms: Dictionary = m.spawn_db.rooms
	# out of a room that is never dark and out of one that two torches light (Palc_A.gml:107-108)
	# into a dark one: from the end of the black screen on no picture shows it lit
	for way in [["_PalcA_9", "_PalcA_920", "_PalcA_8"], ["_PalcA_4", "_PalcA_420", "_PalcA_3"]]:
		_w5p_enter(m, way[0], str(rooms[way[0]].exits[0].name))
		m._travel(_w5p_exit(m, way[1]))
		var seen := []
		for i in 80:
			m._physics_process(0.0)
			m._sync_surface_layers()
			if m.current_room != way[0] and not m._blank.visible:
				seen.append(m.rm_brightness)
				for l in m.current.get_children():
					if l is TileMapLayer and l.has_meta("pal_pi") and l.material == l.get_meta("lit_material"):
						seen.append(-1)
						break
		check(m.current_room == way[2] and seen.size() > 10 and seen.count(0) == seen.size(),
			"dr_ %s -> %s is dark in every picture (got %s)" % [way[0], way[2], seen.slice(0, 6)])

	# room, light without and with the candle. Lit torches: rm_data_init_East_A.gml:1389 one,
	# :1684 one of "_Brightness2", DthMt_A.gml:247-248 two; "_Dark00" of :130 has none
	for r in [["_EastA_8", 0, 1], ["_EastA_54", 1, 2], ["_EastA_64", 2, 2], ["_DthMt_F", 2, 2],
			["_PalcA_00", 2, 2]]:
		for candle in 2:
			Player.items = candle
			await process_frame
			m._change_reset()
			m._enter_room(r[0], str(rooms[r[0]].exits[0].name))
			var at_start: int = m.rm_brightness
			var mats := _layer_mats(m)
			for i in 4:
				m._physics_process(0.0)
			check(at_start == r[1 + candle] and m.rm_brightness == at_start and _layer_mats(m) == mats,
				"dr_ %s candle %d: light %d from the start (got %d, then %d)" % [r[0], candle,
				r[1 + candle], at_start, m.rm_brightness])
	Player.items = 0

	# EnterRoom_SpawnGO_DELAY 2 (g_Create.gml:2027): the first two pictures after the black
	# screen show the room and the HUD only; Link, enemies, torches, items, doors and lifts all
	# come with the third (g_Step.gml:82-92)
	for way in [["_PalcA_9", "_PalcA_910"], ["_PalcA_4", "_PalcA_420"], ["_PalcG_26", "_PalcG_2610"]]:
		_w5p_enter(m, way[0], str(rooms[way[0]].exits[0].name))
		m._travel(_w5p_exit(m, way[1]))
		_w5m_settle(m)
		check(m.player.material.shader == Palette.swap_shader(),
			"dr_ out of %s: Link's new object keeps the shader the tiles are drawn with (a new one is built on the picture he appears in)" % way[0])
		var shown := []
		for i in 4:
			if i > 0:
				m._physics_process(0.0)
			var a := 0
			var b := 0
			for n in get_nodes_in_group("spawned"):
				if n.has_meta("dbg_spawn") and not n.is_queued_for_deletion():
					b += 1
					a += int(n.visible)
			shown.append("none" if a == 0 and not m.player.visible
				else "all" if a == b and b > 0 and m.player.visible else "%d of %d" % [a, b])
		check(shown == ["none", "none", "all", "all"],
			"dr_ out of %s: Link and the room's objects show together on the third picture (got %s)" % [way[0], shown])

	# Challenge_IntermittentPlatformSequence_update.gml: whoever comes in by the right exit of
	# _WestA_21 turns the sequence round (seq_dir -1, which GML counts as false, :41 and :60): it
	# starts at the last block, 640 px, and runs left. By the left exit it starts at the first.
	# Steps: 128 asleep, 24 + 24 coming, 144 solid; the next one starts at 80 left (:78).
	for side in [["_WestA_2110", 8, 7, 0, 80, 20, 4], ["_WestA_2120", 0, 1, 8, 44, 15, 2]]:
		_w5p_enter(m, "_WestA_21", side[0])
		var seq: ChallengeIntermittent = null
		for n in get_nodes_in_group("enemies"):
			if n is ChallengeIntermittent and not n.is_queued_for_deletion():
				seq = n
		var grid: PackedInt32Array = PackedInt32Array()
		var tells := {}
		var full := {}
		seq._inited = false
		for a in [seq.p_state, seq.p_timer, seq.p_clm, seq.p_row, seq.p_clms, seq.p_rows, seq.r_dir, seq.r_x, seq.r_w]:
			a.clear()
		seq.seq_dir = 1
		for i in range(1, 700):
			seq.tick(m.player)
			for k in seq.p_state.size():
				if seq.p_state[k] == ChallengeIntermittent.St.TELL and not tells.has(k):
					tells[k] = i
				if seq.p_state[k] == ChallengeIntermittent.St.FULL and not full.has(k):
					full[k] = i
					if k == side[1]:
						var at: int = int(side[5]) * seq.solid_w + int(side[4])
						grid = seq.solid.slice(at, at + int(side[6]))
		check(tells.get(side[1]) == 128 and full.get(side[1]) == 176 and tells.get(side[2]) == 240
				and full.get(side[2]) == 288,
			"dr_ %s: block %d comes first, solid on step 176, block %d on 288 (got %s, %s)" % [side[0], side[1], side[2], tells, full])
		check(grid.size() == side[6] and grid.count(1) == side[6] and tells.keys().slice(0, 5) == range(int(side[1]),
				int(side[1]) + 5 * signi(int(side[2]) - int(side[1])), signi(int(side[2]) - int(side[1]))),
			"dr_ %s: its cells are solid and the others follow in order (got %s, %s)" % [side[0], grid, tells.keys()])

	# the options menu applies its settings with the room behind it
	m._enter_room("_EastA_8", "_EastA_820")
	OptionsMenu.apply_prefs(m)
	check(m.rm_brightness == 0 and GameObj.room_dark_level == 0,
		"dr_ applying the options leaves a dark room dark")

	# "_Dark" of set_rm_data, by room: literals, variables and hex_str() of either
	var n := 0
	for r in rooms:
		n += int(rooms[r].has("dark"))
	check(n == 352 and int(rooms["_EastA_34"].dark) == 1 and int(rooms["_EastA_A4"].dark) == 1
			and int(rooms["_EastA_B0"].dark) == 0 and int(rooms["_TownA_B2"].dark) == 1
			and not rooms["_PalcA_00"].has("dark"),
		"dr_ 352 dark rooms (got %d)" % n)
	Player.items = it0


func _w5p_exit(m: Node, ename: String) -> Dictionary:
	return m._find_exit(m.current_room, ename)


## update_change_room.gml, PC_spawn.gml, PC_update_1c.gml:147-275, rm_restart.gml: how Link
## leaves a room and comes into the next.
func _w5p_checks(m: Node) -> void:
	print("== W5 room changes, exits, lifts ==")
	var au := Svc.audio
	var rec := RecAudio.new()            # its _init makes it Svc.audio
	get_root().add_child(rec)
	Player.items = 0
	Player.spells_active = 0
	Player.hp = Player.HP_MAX
	if m.mode == 4:
		m._exit_ow_mode()
	# --- 9 + 34 frames; + 8 into a room of more than 4 pages (_EastA_41: 4 x 2); a fall 5 +
	# 109 + 34
	var took := []
	for r in [["_MazIs_BB", "_MazIs_BB20", "_MazIs_BB10", "_MazIs_BB"],
			["_EastA_2B", "_EastA_2B20", "_EastA_2B10", "_EastA_41"],
			["_PalcF_12", "_PalcF_1220", "_PalcF_1240", "_PalcF_15"]]:
		_w5p_enter(m, r[0], r[1])
		m._travel(_w5p_exit(m, r[2]))
		m._sync_surface_layers()
		var black: bool = m._blank.visible
		took.append([_w5m_settle(m), m.current_room == r[3], black and not m._blank.visible])
	check(took == [[43, true, true], [51, true, true], [148, true, true]],
		"w5p_ a room change takes 43 frames of empty screen, 51 into a big room, 148 with a fall (got %s)" % [took])
	# FallScene_update runs at the end of the very step that starts the scene: Link's first
	# place is _Base_Y - 2 + 2 = 32, and he shows from the next frame on
	_w5p_enter(m, "_PalcF_12", "_PalcF_1220")
	m._travel(_w5p_exit(m, "_PalcF_1240"))
	while m._fall == null:
		m._physics_process(0.0)
	var fy := [m._fall._pc_y, m._fall._pc.visible]
	m._physics_process(0.0)
	fy += [m._fall._pc_y, m._fall._pc.visible]
	check(fy == [32.0, false, 34.0, true], "w5p_ the fall starts on the frame it is drawn (got %s)" % [fy])
	_w5m_settle(m)
	# --- PC_spawn.gml: unseen for two frames, then 8 steps of 1 px by himself
	_w5p_enter(m, "_TownA_1", "_TownA_120")
	var walk := [m.player.xl, m.player.x_scale, m.player.entry_walk]
	GameInput.force_held = GameInput.L
	for i in 8:
		m._physics_process(0.0)
	walk.append(m.player.xl)
	for i in 2:
		m._physics_process(0.0)
	check(walk == [16, 1, 9, 24] and m.player.x_scale == -1,
		"w5p_ he walks 8 px in from the left edge, then obeys the pad (got %s)" % [walk])
	# --- a side exit works once his centre is off the view (exit _TownA_120: x -16..0)
	var out := []
	for x in [1, 0]:
		m.player.xl = x - 8
		m.player.update_2()
		m._check_exits()
		out.append(m._leaving.is_valid())
	check(out == [false, true], "w5p_ he leaves when his middle passes the edge (got %s)" % [out])
	# --- a door: Up held since he came in does nothing, x within the door less 3 px
	# (_TownA_100: x 192..208)
	_w5p_enter(m, "_TownA_1", "_TownA_100", GameInput.U)
	var facing: int = m.player.x_scale
	out = [m.player.xl]
	m.player.xl = 192
	for i in 6:
		m._physics_process(0.0)
	out.append(m._leaving.is_valid())
	GameInput.force_held = 0
	m._physics_process(0.0)
	m.player.xl = 200
	GameInput.force_held = GameInput.U
	m._physics_process(0.0)
	out.append(m._leaving.is_valid())
	m.player.xl = 192
	m._physics_process(0.0)
	out.append(m._leaving.is_valid())
	check(out == [200, false, false, true] and facing == 1,
		"w5p_ a door wants Up pressed anew, in its middle 10 px (got %s, facing %d)" % [out, facing])
	# --- a pipe: Down on top of it, 36 px down in 37 frames, then the change begins
	_w5p_enter(m, "_TownA_C", "_TownA_C01")
	for i in 12:
		m._physics_process(0.0)
	var py: int = m.player.yt
	GameInput.force_held = GameInput.D
	var n := 0
	var z := []
	while m._change_timer == 0 and n < 80:
		m._physics_process(0.0)
		n += 1
		if n == 10:
			z = [m.player.z_index, m.player.behavior == Player.Behavior.CROUCH]
	check([n, m.player.yt - py, z] == [39, 36, [-1, true]],
		"w5p_ he sinks into the pipe behind the tiles (got %d frames, %d px, %s)" % [
		n, m.player.yt - py, z])
	GameInput.force_held = 0
	_w5m_settle(m)
	check(m.current_room == "_TownA_6E", "w5p_ ... and comes out in _TownA_6E (got %s)" % m.current_room)
	# --- a shaft without a lift keeps his column (EXIT_BIT_VERT1): x to 16 px, inside the exit
	var cols := []
	for x in [100, 401]:
		_w5p_enter(m, "_PalcF_12", "_PalcF_1220")
		m.player.xl = x
		m._travel(_w5p_exit(m, "_PalcF_1240"))
		_w5m_settle(m)
		for i in 2:
			m._physics_process(0.0)
		cols.append(m.player.spawn_xl)
	check(cols == [96, 208], "w5p_ he falls on in the column he fell from (got %s)" % [cols])
	# --- fallen: only 56 px below the view
	_w5p_enter(m, "_PalcF_12", "_PalcF_1220")
	out = []
	for d in [40, 55, 56]:
		m.player.yt = GmView.cam_yb_max() + d - Player.HH
		m._check_exits()
		out.append(m._leaving.is_valid())
	check(out == [false, false, true], "w5p_ a pit lets go 56 px under the view (got %s)" % [out])
	# --- update_out_of_bounds_fail_safe.gml: more than 128 px outside
	out = []
	for x in [-143, -144]:
		_w5p_enter(m, "_MazIs_BB", "_MazIs_BB20")
		m.player.xl = x
		m._out_of_bounds_fail_safe()
		out.append(m._leaving.is_valid())
	_w5m_settle(m)
	check(out == [false, true] and m.current_room == "_MazIs_BA",
		"w5p_ lost outside the room he leaves the way he came (got %s, %s)" % [out, m.current_room])
	# --- lifts: one that serves the exit waits 16 px outside and brings him in
	_w5p_enter(m, "_MazIs_BB", "_MazIs_BB40")
	var lift: Elevator = null
	for e in get_nodes_in_group("elevators"):
		if not e.is_queued_for_deletion() and e.serves(64):
			lift = e
	var bottom := GmView.cam_yb_max()
	check(lift != null and lift.yt == bottom + 16 - 48 and m.player.xl == lift.cx - 8
			and m.player.yt == lift.floor_y() - Player.HH and m.player.entry_walk == 255,
		"w5p_ he comes in standing on the lift")
	n = 0
	while m.player.entry_walk > 0 and n < 300:
		m._physics_process(0.0)
		n += 1
	# 24 px at 1.5 px a frame, from the frame after he is put down
	check(n == 16 and lift.yt + 48 == bottom - 8 and m.player.yt == lift.floor_y() - Player.HH,
		"w5p_ ... which runs until it is 8 px inside (got %d frames, %d under the edge)" % [
		n, lift.yt + 48 - bottom])
	GameInput.force_held = GameInput.D
	n = 0
	while not m._leaving.is_valid() and n < 300:
		m._physics_process(0.0)
		n += 1
	GameInput.force_held = 0
	check(n < 300 and m.player.yt + Player.HH > bottom + 23,
		"w5p_ ... and takes him out again, 23 px past the edge (got %d)" % (m.player.yt + Player.HH - bottom))
	_w5p_enter(m, "_MazIs_83", "_MazIs_8380")
	var rows := []
	for e in get_nodes_in_group("elevators"):
		if not e.is_queued_for_deletion() and e.bare:
			rows.append(e.yt >> 3)
	rows.sort()
	check(rows == [27, 63], "w5p_ the maze's inner lifts wait near the top for him (got %s)" % [rows])
	# --- _MazIs_BB_Exit_Sequence: down, right, right, up
	_w5p_enter(m, "_MazIs_BB", "_MazIs_BB20")
	rec.log.clear()
	var path := []
	for e in ["10", "40", "10", "10", "80"]:
		m._travel(_w5p_exit(m, "_MazIs_BB" + e))
		_w5m_settle(m)
		path.append(m.current_room)
	check(path == ["_MazIs_BB", "_MazIs_BB", "_MazIs_BB", "_MazIs_BB", "_MazIs_BC"]
			and rec.log.count("_Secret") == 1,
		"w5p_ the maze lets him on after down, right, right, up (got %s)" % [path])
	# --- Cutscene_EnterFromChimney_update.gml: down the chimney of `_TownA_54`, column 41
	_w5p_enter(m, "_TownA_54", "_TownA_5400")
	var cpc: Player = m.player
	var seen_y := 999
	var cn := 0
	while cn < 300 and (cn < 3 or m.cutscene_active):
		m._physics_process(0.0)
		seen_y = mini(seen_y, cpc.yt)
		cn += 1
		if cn == 20:
			check(cpc.z_index < 0 and cpc.xl == 41 * 8 - 8 and cpc.x_scale == 1,
				"w5p_ chimney: he falls behind every tile (:16, :30) (z %d, x %d)" % [cpc.z_index, cpc.xl])
	check(cn < 300 and cpc.pc_lock_bits == 0 and cpc.yt + 32 == 224 and cpc.ogr == 0
			and cpc.z_index == RenderLayers.PC,
		"w5p_ chimney: lands on the floor, row 28, and is free (:50-90) (%d steps, feet %d)" % [cn, cpc.yt + 32])
	# coming in by the front door nothing happens (init_2: Exit_inst != g.exit_enter)
	_w5p_enter(m, "_TownA_54", "_TownA_5420")
	for i in 5:
		m._physics_process(0.0)
	check(not m.cutscene_active and get_nodes_in_group("cutscenes_late").filter(
			func(x): return x is CutsceneChimney and not x.is_queued_for_deletion()).is_empty(),
		"w5p_ chimney: only for who comes in by it")
	check(not m._exit_open_live(_w5p_exit(m, "_TownA_5401")), "w5p_ the Moai's mouth is shut")
	# --- Cutscene_MoaiOpenMouth2: from the east through the statue
	_w5p_enter(m, "_TownA_54", "_TownA_5401")
	cpc = m.player
	cn = 0
	while cn < 600 and (cn < 3 or m.cutscene_active):
		m._physics_process(0.0)
		cn += 1
	check(SaveGame.has_quest("_TownA_54_CutScene02_Open")
			and m._exit_open_live(_w5p_exit(m, "_TownA_5401")),
		"w5p_ Moai 2 opens for good (MoaiOpenMouth2_update.gml:62-70)")
	check(cn > 64 + 7 * 16 and cn < 600 and cpc.xl + 8 == 232 - 16 and not cpc.pc_lock,
		"w5p_ Moai 2: Link walks to x 216 (:74-92) (%d steps, x %d)" % [cn, cpc.xl + 8])
	SaveGame.quests.erase("_TownA_54_CutScene02_Open")
	# --- an exit without a destination: data_exit.gml:117-126, 16 columns east of the palace
	_w5p_enter(m, "_EastA_63", "_EastA_6320")
	_w5m_leave(m, {"name": "_EastA_6320", "type": 0, "goto": null})
	check(m.mode == 4 and m.ow_player.pcrc_cell == Vector2i(79, 91),
		"w5p_ the exit to nowhere (got %s)" % [m.ow_player.pcrc_cell if m.ow_player != null else null])
	GameInput.force_held = 0
	m._exit_ow_mode()
	m._show_scene(m.scenes.find("PalcA_016"))
	m._spawn_player()
	Svc.audio = au
	rec.queue_free()


func _w5i_checks(m: Node) -> void:
	print("== W5-FIX: landing cells, raft, flashes, fall scene, entry frame ==")
	var items0 := Player.items
	# --- update_change_room_1a.gml:72-90: every exit has its own cell and facing.
	# Overworld_init_data_2.gml:736-743 _EastA_01: exit 20 -> 42142 = $A49E, dir 2;
	# exit 10 -> 42144 = $A4A0, dir 1
	for r in [["_EastA_120", Vector2i(158, 164), 2], ["_EastA_110", Vector2i(160, 164), 1]]:
		m._show_scene(m.scenes.find("EastA_000"))
		m._spawn_player()
		await process_frame
		m.current_room = "_EastA_1"          # _EastA_00 and _01 share the tile set
		var at := _w5g_leave(m, r[0])
		check(at == r[1] and m.ow_pcrc == r[1] and m.ow_player.move_dir == r[2],
			"w5i_ %s lands on %s facing %d (got %s, %d)" % [r[0], r[1], r[2], at, m.ow_player.move_dir])
	# --- g_Room_Start.gml:416-430: a room moves pcrc to its own cell; pcrc_map
	# too unless _show_ow_pos is 0. _EastA_01 = 42143 = $A49F (:734), shown;
	# _EastA_08 = 29842 = $7492 (:804), _show_ow_pos00 (rm_data_init_East_A.gml:130)
	m.current_room = "_EastA_1"
	m._room_start_pcrc()
	var shown: Vector2i = m.ow_pcrc_map
	m.current_room = "_EastA_8"
	m._room_start_pcrc()
	check(shown == Vector2i(159, 164) and m.ow_pcrc == Vector2i(146, 116) and m.ow_pcrc_map == shown,
		"w5i_ a cave moves Link's cell, not his place on the map (got %s, %s)" % [m.ow_pcrc, m.ow_pcrc_map])

	# the 14 docks: the _Raft rows of OverworldData01.txt give row + 1
	# (Overworld_init_data_1.gml:470 `_ow_row--` for tile objects); each is on a cell
	# Link can stand on
	var docks := []
	for r in m.ow_db.get("rafts", []):
		for e in [r.a, r.b]:
			docks.append([int(e[0]), int(e[1])])
	check(docks == [[101, 116], [129, 116], [72, 40], [72, 18], [77, 15], [102, 15], [114, 18], [114, 47],
			[118, 50], [135, 50], [153, 51], [153, 24], [160, 20], [184, 20]],
		"sw_ the raft docks (got %s)" % [docks])
	# --- Overworld_Step.gml:325-349: dock (101, 116) <-> (129, 116). No ride when
	# he came onto the dock from the water side (pc_dir == _dir ^ 3)
	Player.items = 4
	var rides := []
	for r in [[Vector2i(101, 116), 1], [Vector2i(101, 116), 2], [Vector2i(101, 116), 8],
			[Vector2i(129, 116), 2], [Vector2i(129, 116), 1]]:
		_w5m_ow(m, r[0])
		m.ow_player.move_dir = r[1]
		m.ow_player.arrived = true
		m._check_ow_exits()
		rides.append([m.ow_player.rafting, m.ow_player.move_dir])
	check(rides == [[true, 1], [false, 2], [true, 1], [true, 2], [false, 1]],
		"w5i_ the raft leaves unless Link faces away from the water (got %s)" % [rides])
	# :254-257 pc_sprite_idx = ((bitNum(pc_dir) - 1 + 4 * raft) << 1) + the second
	# half of a step (dest_dist 1..7)
	var idx := []
	for raft in [false, true]:
		for d in [1, 2, 4, 8]:
			_w5m_ow(m, Vector2i(101, 116))
			m.ow_player.move_dir = d
			m.ow_player.rafting = raft
			idx.append(m.ow_player._pick_sprite())
	check(idx == [0, 2, 4, 6, 8, 10, 12, 14], "w5i_ overworld Link: four ways on foot, four on the raft (got %s)" % [idx])
	Player.items = items0

	# --- FallScene_update.gml:44 the picture is placed on the view: also over
	# the overworld, where the camera is far from the origin
	_w5m_ow(m, Vector2i(159, 164))
	m._physics_process(0.0)
	m._fall = FallSceneOverlay.new(4)
	m.add_child(m._fall)
	m._sync_surface_layers()
	check(_w5h_px(m, m._fall) == Vector2.ZERO and m._fall.position.x > 1000,
		"w5i_ the fall scene covers the screen on the overworld (at %s)" % m._fall.position)
	m._fall.free()
	m._fall = null
	m._exit_ow_mode()
	m._show_scene(m.scenes.find("PalcA_016"))
	m._spawn_player()
	await process_frame

	# --- g_Step.gml:22: no menu opens on the frame Link enters a room
	m._menus.gui_state = MenuDirector.GuiState.NONE
	var due: bool = m._room_spawn_due
	_w5m_tap(m, KEY_ENTER)
	_w5m_tap(m, KEY_ENTER)
	check(due and not m._room_spawn_due and m._menus.gui_state == MenuDirector.GuiState.NONE,
		"w5i_ no menu on the entry frame (state %d)" % m._menus.gui_state)
	for i in 40:
		m._physics_process(0.0)

	# --- update_Pallete_1a.gml: a cast lights 32 frames, colour (timer - 1) & 3;
	# state_EXPLODE_step.gml:16-24 a boss lights 104 red ones and Link
	var opt := OptionsMenu.background_flash
	var blk := OptionsMenu.black_bgr
	OptionsMenu.background_flash = 1
	OptionsMenu.black_bgr = false
	var base: Color = m.backdrop_color
	m.screen_flash()
	var cols := []
	for i in 34:
		m._tick_bgr_flash()
		cols.append(RenderingServer.get_default_clear_color())
	# dg_color_seq column 0 = VLT3, RED3, GRN2, RED3 (p_init.gml:657-660)
	check(cols[0] == Color("#D82800") and cols[1] == Color("#4CDC48") and cols[2] == Color("#D82800")
			and cols[3] == Color("#2038EC") and cols[31] == Color("#2038EC") and cols[32] == base,
		"w5i_ a cast flashes the background 32 frames (got %s ... %s, %s)" % [cols.slice(0, 4), cols[31], cols[32]])
	m.boss_explode_flash()
	var link: int = m.player.spell_flash_timer
	cols.clear()
	for i in 106:
		m._tick_bgr_flash()
		cols.append(RenderingServer.get_default_clear_color())
	check(link == 104 and cols.count(Color("#D82800")) == 104 and cols[103] == Color("#D82800") and cols[104] == base,
		"w5i_ a boss death: 104 red frames (got %d), Link %d" % [cols.count(Color("#D82800")), link])
	m.player.spell_flash_timer = 0
	OptionsMenu.background_flash = opt
	OptionsMenu.black_bgr = blk


## Frames until `done` is true (-1: not within `most`).
func _w5i_until(m: Node, done: Callable, most: int) -> int:
	for i in most:
		if done.call():
			return i
		m._physics_process(0.0)
	return -1


func _w5i_teacher(m: Node, scene: String) -> NPC:
	m._menus.gui_state = MenuDirector.GuiState.NONE
	m._show_scene(m.scenes.find(scene))
	m._spawn_player()
	await process_frame
	GameInput.force_held = 0
	for i in 60:
		m._physics_process(0.0)
	for n in get_nodes_in_group("enemies"):
		if n is NPC and (n.is_wizard or n.is_master) and not n.is_queued_for_deletion():
			return n
	return null


## update_Dialogue.gml:464-546, :602-626 and NPC_7_update.gml: a wise man speaks
## up by himself, casts his spell on Link, fills his magic, and 194 frames later
## the pause menu opens on the SPELL tab.
func _w5i_lesson(m: Node) -> void:
	print("== W5-FIX: the wise men's lessons ==")
	var keep := [Player.spells_learned, Player.spells_active, Player.mp, Player.skills,
		Player.cucco_skills, Player.cucco2_acquired, Player.cucco2_active, PauseMenu.spell_selected]
	var closed := func() -> bool: return not DialogueBox.is_open
	var p: Player = null
	Player.spells_learned = 0
	Player.spells_active = 0
	var w: NPC = await _w5i_teacher(m, "TownA_096")     # _Spell_ID1 PROTECT
	p = m.player
	check(w != null and w.spell_id == 1, "w5i_ setup: the PROTECT teacher is in his house")
	if w == null:
		return
	# 32 px apart: silent; 31: he starts (NPC_7_update.gml:22 abs(x - pc.x) < 32)
	p.yt = w.ground_y - Player.HH
	p.ogr = 0
	p.xl = w.xl - 32
	w.talked_to_count = 0
	w._tick_teacher(p)
	var far: bool = DialogueBox.is_open
	p.xl = w.xl - 31
	w._tick_teacher(p)
	check(not far and DialogueBox.is_open, "w5i_ he speaks by himself from 31 px, not 32")
	Player.mp = 0
	var t: int = _w5i_until(m, func() -> bool: return Player.spells_active != 0, 1500)
	check(t > 0 and Player.spells_active == 1 and Player.spells_learned == 1
			and PauseMenu.spell_selected == 1 and Player.spell_history.back() == 1
			and p.spell_flash_timer == 63 and m._bgr_flash == 63 and w.cast_timer == 63,
		"w5i_ his text out, PROTECT is on Link, 64 frame flashes (got active %d, Link %d, room %d, pose %d)" % [
		Player.spells_active, p.spell_flash_timer, m._bgr_flash, w.cast_timer])
	t = _w5i_until(m, closed, 400)
	check(t == 194 and m._menus.gui_state == MenuDirector.GuiState.PAUSE
			and m._menus.pause_menu.tab == PauseMenu.Tab.SPELL and Player.mp > 0,
		"w5i_ 194 frames later the pause menu opens on SPELL, magic refilled (got %d, state %d, mp %d)" % [
		t, m._menus.gui_state, Player.mp])
	# known already: page D, no spell, no menu
	m._menus.gui_state = MenuDirector.GuiState.NONE
	m._menus.pause_menu.hide()
	m._menus.pause_menu.menu_state = 0
	Player.spells_active = 0
	m._physics_process(0.0)
	check(w.can_talk(p), "w5i_ after that he answers the button")
	w.talk(p)
	t = _w5i_until(m, func() -> bool: return m.get_tree().get_nodes_in_group("dialogue_ui")[0]._state \
		== DialogueBox.St.ACTN2, 1500)
	check(t > 0 and Player.spells_active == 0, "w5i_ a second visit casts nothing")
	get_nodes_in_group("dialogue_ui")[0].close()

	# --- the cucco teacher (spell 8): Link leaves as a cucco; "OH DEAR", then
	# the man flickers 64 frames and is gone (NPC_7_update.gml:30-60)
	Player.spells_learned = 1
	Player.spells_active = 0
	w = await _w5i_teacher(m, "TownA_099")
	p = m.player
	check(w != null and w.spell_id == 8, "w5i_ setup: the FAIRY teacher is in his house")
	if w != null:
		p.yt = w.ground_y - Player.HH
		p.ogr = 0
		p.xl = w.xl - 24
		m._physics_process(0.0)
		t = _w5i_until(m, closed, 2000)
		check(t > 194 and (Player.spells_active & 8) != 0 and p.is_cucco and not w.can_talk(p),
			"w5i_ the FAIRY lesson turns Link into a cucco")
		m._menus.gui_state = MenuDirector.GuiState.NONE
		m._menus.pause_menu.hide()
		m._menus.pause_menu.menu_state = 0
		m._physics_process(0.0)
		var box: DialogueBox = get_nodes_in_group("dialogue_ui")[0]
		_w5i_until(m, func() -> bool: return box._state == DialogueBox.St.DLG_1, 60)
		check(DialogueBox.is_open and box._raw.begins_with("OH DEAR"),
			"w5i_ ... then he says OH DEAR (got %s)" % box._raw)
		box.close()
		var id := w.get_instance_id()
		t = _w5i_until(m, func() -> bool: return w.is_queued_for_deletion(), 300)
		check(t == 89, "w5i_ ... and vanishes 24 + 1 + 64 frames after the box (got %d)" % t)
		await process_frame
		check(not is_instance_id_valid(id), "w5i_ ... for good")

	Player.spells_learned = keep[0]
	Player.spells_active = keep[1]
	Player.mp = keep[2]
	Player.skills = keep[3]
	Player.cucco_skills = keep[4]
	Player.cucco2_acquired = keep[5]
	Player.cucco2_active = keep[6]
	PauseMenu.spell_selected = keep[7]


## Spell costs, leaving a room mid-talk, the wise men's texts, landing rows, the
## falling cucco.
func _w5j_checks(m: Node) -> void:
	print("== W5-REVIEW: costs, silent close, lessons, falls ==")
	var keep := [Player.spells_learned, Player.spells_active, Player.cucco2_acquired,
		Player.cucco2_active, Player.cucco2_option, Player.items, PauseMenu.spell_selected]
	var au := Svc.audio
	var rec := RecAudio.new()
	get_root().add_child(rec)
	m._menus.gui_state = MenuDirector.GuiState.NONE
	# get_spell_cost.gml
	Player.cucco2_acquired = true
	Player.cucco2_option = true
	Player.cucco2_active = false
	var costs := [Player.spell_cost(8)]
	Player.cucco2_active = true
	costs.append(Player.spell_cost(8))
	Player.cucco2_option = false
	costs.append(Player.spell_cost(8) == StatTables.spell_cost_for(8, Player.level_mag))
	check(costs == [32, 16, true], "w5j_ the second cucco spell costs 32, 16 to change back (got %s)" % [costs])
	Player.cucco2_acquired = keep[2]
	Player.cucco2_active = keep[3]
	Player.cucco2_option = keep[4]
	# g_Room_End.gml:13-39 (no Audio_play_sound), g_Room_Start.gml:720-722
	m._show_scene(m.scenes.find("PalcA_016"))
	m._spawn_player()
	await process_frame
	for i in 4:
		m._physics_process(0.0)
	var box: DialogueBox = get_nodes_in_group("dialogue_ui")[0]
	box.open_text("HELLO")
	Player.spell_history = [0, 1, 64]
	rec.log.clear()
	m._show_scene(m.scenes.find("WestA_034"))
	check(not DialogueBox.is_open and not rec.log.has("_OpenGUI") and Player.spell_history == [0],
		"w5j_ a new room ends the talk without a sound and forgets the casts (got %s, %s)" % [
		rec.log, Player.spell_history])
	# PauseMenu_update_1a.gml:1-22
	var picks := []
	for r in [[4 | 16, 1], [4 | 16, 16], [0, 2]]:
		Player.spells_learned = r[0]
		PauseMenu.spell_selected = r[1]
		m.spell_ready = 0
		m._menus.pause_menu._pick_known_spell()
		picks.append([PauseMenu.spell_selected, m.spell_ready])
	check(picks == [[4, 4], [16, 16], [2, 0]],
		"w5j_ the SPELL window opens on a known spell and readies it (got %s)" % [picks])
	m.spell_ready = 0
	# NPC_init2.gml:230-231, :252; data_spawn.gml:433-449: the text goes with the spell
	var texts := {}
	var second := ""
	for sec in ["rooms", "tiles"]:
		for k in m.spawn_db.get(sec, {}):
			for q in m.spawn_db[sec][k].get("spawns", []):
				if str(q.get("obj", "")) == "NPC_7":
					if int(q.get("ver", 1)) == 2:
						second = str(q.dialogue)
					else:
						texts[int(q.spell_id)] = str(q.dialogue)
	var right: bool = texts.size() >= 8 and second != ""
	for bit in texts:
		right = right and m._teacher_dialogue(bit, 1, "x") == texts[bit]
	check(right and m._teacher_dialogue(8, 2, "x") == second and second != texts[8]
			and m._teacher_dialogue(2, 2, "x") == texts[2] and m._teacher_dialogue(4096, 1, "x") == "x",
		"w5j_ every wise man says the text of the spell he gives (%d texts)" % texts.size())
	# rm_data_init_DthMt_A.gml:11, :50; rm_data_init_MazIs_A.gml:35
	var hide: Array = m.ow_exit_table.hide_pos
	var ax: Dictionary = m.ow_exit_table.axis
	check(hide.has("_DthMt_1") and hide.has("_MazIs_1") and int(ax.get("_DthMt_3", 0)) == 1
			and int(ax.get("_MazIs_1", 0)) == 1 and not ax.has("_DthMt_1"),
		"w5j_ Death Mountain and Maze Island rooms have their map rows")
	# FallScene_update.gml:46-88: colours by PROTECT and the ring, the cucco's own
	var pal := []
	var right_pal := true
	for r in [[0, 0, 0, false], [1, 0, 1, false], [1, Player.RING_BIT, 2, false],
			[8, 0, 10, true], [9, Player.RING_BIT, 12, true]]:
		Player.spells_active = r[0]
		Player.items = r[1]
		var f := FallSceneOverlay.FallPC.new()
		get_root().add_child(f)
		var got: PackedColorArray = f.material.get_shader_parameter("c_to")
		right_pal = right_pal and f.cucco == r[3] and got == Player.palette_colors(r[2], r[3])
		if not pal.has(got):
			pal.append(got)
		f.free()
	check(right_pal and pal.size() == 5, "w5j_ falling Link: tunic, ring and cucco colours (%d of 5 differ)" % pal.size())

	Player.spells_learned = keep[0]
	Player.spells_active = keep[1]
	Player.items = keep[5]
	PauseMenu.spell_selected = keep[6]
	Svc.audio = au
	rec.queue_free()
	await process_frame


## Townspeople, Zelda and items: what update_EF11.gml fixed stays on screen until the next step.
func _pose_town_checks() -> void:
	print("== POSE: townspeople and items are drawn as update_EF11 left them ==")
	var keep := [GameObj.gcounter1, GmView.xl, GmView.yt]
	GmView.xl = 0
	GmView.yt = 0
	var g := PackedInt32Array()
	g.resize(64 * 32)
	for x in 64:
		g[27 * 64 + x] = 1
	var pc := Player.new()
	pc.xl = 400
	pc.yt = 184
	pc.ogr = 0
	var put := func(n: GameObj, x: int, y: int) -> void:
		n.solid = g
		n.solid_w = 64
		n.solid_h = 32
		get_root().add_child(n)
		n.place_px(x, y)

	# NPC_3_update.gml: update_EF11, then updateX
	var walk := NPC.make("NPC_3", "TownA_000", 0)
	put.call(walk, 160, 184)
	walk.setup_cross(3, 1)
	walk.place_px(160, 184)
	walk.cross_spd = 16
	GameObj.gcounter1 = 1
	var x0 := walk.xl
	walk.tick(pc)
	var moved := walk.xl - x0
	var at := walk.drawn_at.x
	walk.tick(pc)
	check(absi(moved) == 1 and at == x0 and walk.drawn_at.x == x0 + moved,
		"pose_ a passer-by is drawn where his step began (moved %d, drawn %+d)" % [moved, int(at) - x0])
	# NPC_draw.gml:34 x - 4, yt - 7: where he is now, not where he is drawn
	walk.position = walk.drawn_at
	var q := walk.position + walk.hint_at()
	check(q == Vector2(x0 + 2 * moved + 8 - 4, walk.yt - 7), "pose_ his \"?\" is a step ahead of him (got %s)" % q)
	walk.free()

	# NPC_7_udp.gml: CastSpellSprite_timer-- after the choice, so 63 pictures with raised arms
	var wise := NPC.make("NPC_7", "TownA_096", 0)
	put.call(wise, 160, 184)
	wise.cast_timer = 3
	var quiet := NPC.make("NPC_7", "TownA_096", 0)
	put.call(quiet, 160, 184)
	quiet.udp()
	var arms := []
	for i in 5:
		wise.udp()
		arms.append(wise.udp_pose[0] != quiet.udp_pose[0])
	check(arms == [true, true, true, false, false], "pose_ a wise man's arms: a picture for each count (got %s)" % [arms])
	wise.free()
	quiet.free()

	# Zelda_update.gml:26-29 turns her after update_EF11
	var z := ZeldaNPC.new()
	z.ver = 2
	z.setup(true, null)
	z.place_px(200, 184)
	z.x_scale = -1
	z.udp()
	GameObj.gcounter1 = 64
	z.tick(pc)
	var turned := [z.x_scale, z.udp_xs]
	GameObj.gcounter1 = 65
	z.tick(pc)
	check(turned == [1, -1] and z.udp_xs == 1, "pose_ Zelda's turn shows a step later (got %s)" % [turned])
	z.free()

	# Zelda_update.gml: NPC_update_3 gives on SUB_STATE_CLOS1, NPC_update_1 still talks on that step
	var said: Dictionary = SaveGame.quests.duplicate()
	SaveGame.quests.erase(ZeldaNPC.BOTTLE_QUEST)
	var hall := Node2D.new()
	get_root().add_child(hall)
	var box := DialogueBox.new()
	hall.add_child(box)
	var ze := ZeldaNPC.new()
	ze.ver = 2
	ze.setup(true, null)
	ze.pages = SceneLoader.load_json("res://data/dialogue.json")["0Z_01_"]
	ze.rm_w_ = 184
	hall.add_child(ze)
	ze.place_px(200, 184)
	ze._caught = true
	ze._bottle = ["ItmC5", 1, "_WestA_00", 5, ""]
	pc.solid = g
	pc.solid_w = 64
	pc.solid_h = 32
	GameObj.gcounter1 = 1
	ze.tick(pc)
	ze.talk(pc)
	var story := [[DialogueBox.is_open, ze.udp_sub, ze._bottle.is_empty()]]
	for i in 3000:
		box.on_press()
		box.tick()
		ze.tick(pc)
		var now := [DialogueBox.is_open, ze.udp_sub, ze._bottle.is_empty()]
		if now != story[-1]:
			story.append(now)
		if not DialogueBox.is_open:
			break
	check(story == [[true, ZeldaNPC.Sub.IDLE, false], [true, ZeldaNPC.Sub.TALK2, false],
			[true, ZeldaNPC.Sub.TALK2, true], [false, ZeldaNPC.Sub.IDLE, true]],
		"pose_ Zelda talks from the step after Link asks to the one she gives the bottle on, the last of the window (got %s)" % [story])
	# NPC_9_update.gml:12-17: Bagu likewise
	var bagu := NPC.make("NPC_9", "WestA_000", 0, "", "", 1)
	put.call(bagu, 160, 184)
	bagu._catch_role = true
	bagu._catch_done = true
	bagu._caught_obj = "ItmC5"
	bagu._caught_ver = 1
	bagu._talking = true
	box.open_text("A")
	var gave := []
	for st in [DialogueBox.St.DSTR1, DialogueBox.St.CLOS1]:
		box._state = st
		bagu.tick(pc)
		gave.append([bagu._caught_obj == "", bagu._talking])
	check(gave == [[false, true], [true, true]], "pose_ Bagu gives what he caught on the window's last step (got %s)" % [gave])
	box.shut()
	for e in get_nodes_in_group("spawned"):
		if e is ItemPickup and (e as ItemPickup).obj_name == "ItmC5":
			e.free()
	bagu.free()
	hall.free()
	SaveGame.quests = said

	# update_go_xy_on_moving_platform.gml moves x, not drawX. A smasher is a GOB2 and
	# update_GameObjectMgr.gml steps every GOB1 after those: an enemy shows the ride at once, a
	# townsperson (GOB2) with his next update_EF11
	GameObj.solid_insts.clear()
	var trap := SmasherTrap.new()
	trap.ww = 32
	trap.hh = 32
	trap.spawn_xl = 64
	trap.spawn_yt = 96
	put.call(trap, 0, 0)
	trap.tick(null)
	var db: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/enemies.json"))
	var oc := EnemyWalker.make_octorok(db["Aneru01"], 1)
	oc.combat_objver = "Aneru0101"
	var man := NPC.make("NPC_1", "TownA_000", 0)
	for r: GameObj in [oc, man]:
		put.call(r, 72, 64)
		r.add_to_group("enemies")
		r.btm_inst = trap
	trap.carry_riders(3, 0, null)
	var ride := [oc.is_gob1(), oc.xl, oc.position.x, man.xl, man.position.x]
	man.vitals_tick()
	check(ride == [true, 75, 75.0, 75, 72.0] and man.drawn_at.x == 75.0,
		"pose_ an enemy on a smasher is drawn where it took him, a townsperson a step later (got %s)" % [ride])
	for r: GameObj in [oc, man, trap]:
		r.free()
	GameObj.solid_insts.clear()

	# Item_update.gml: GOB_update_2 (update_EF11), then Item_update_vertical
	var bag := ItemPickup.make("ItmF0", 1)
	get_root().add_child(bag)
	bag.place_px(200, 100)
	var host := GameObj.new()
	host.solid = g
	host.solid_w = 64
	host.solid_h = 32
	DropFall.attach(bag, host, 32)              # 2 px a step
	GameObj.gcounter1 = 0
	bag.tick(pc)
	var fell := [bag.udp_at.y, bag.position.y]
	bag.tick(pc)
	check(fell == [100.0, 102.0] and bag.udp_at.y == 102.0, "pose_ a falling bag is drawn where its step began (got %s)" % [fell])
	bag.free()
	host.free()

	# Kakusu_udp.gml: is_idle turns the blinking on at the next picture
	var kk := Kakusu.make("Kakusu002")
	put.call(kk, 200, 184)
	kk.special = Kakusu.Special.NONE
	kk.is_idle = false
	kk.counter = 4
	GameObj.gcounter1 = 0
	kk.udp()
	kk.is_idle = true
	var was := [kk.udp_pose, kk.udp_idle]
	kk.udp()
	check(was == [0, false] and [kk.udp_pose, kk.udp_idle] == [1, true], "pose_ a Kakusu that comes to rest blinks from the next picture on (got %s)" % [was])
	kk.free()
	pc.free()
	GameObj.gcounter1 = keep[0]
	GmView.xl = keep[1]
	GmView.yt = keep[2]


# ---- bug sweep, wave 2: what a room start keeps and what it undoes ----------

func _rr_enter(m: Node, room: String, exit_name := "", run := false) -> void:
	m._enter_room(room, exit_name, false, run)
	_w5m_settle(m)


## Out to the overworld by the room's first exit there; with `at`, Link walks on to that cell.
func _rr_overworld(m: Node, at := Vector2i(-1, -1)) -> void:
	m._travel_to_ow(m._find_exit(m.current_room, ""))
	if at.x >= 0:
		m.ow_player.place_cell(at)
	m._physics_process(0.0)


## One thing dead in `room`, and the overworld changed: what is left of both afterwards.
func _rr_mark(room: String) -> void:
	var m := current_scene
	m._area_dead.clear()
	m._area_dead[room + "|1"] = true
	OWPlayer._nk_open = true


func _rr_left(room: String) -> Array:
	return [current_scene._area_dead.has(room + "|1"), OWPlayer._nk_open]


func _room_reset_checks(m: Node) -> void:
	print("== bug sweep: area name, kill memory, overworld reset ==")
	RandoData.clear()
	SaveGame.quests["_Quest_Started"] = true
	Player.items = 0

	# g_Room_Start.gml:98-100: the area is that of the ROOM's name. The first stands on tile
	# WestA_239, the second on EastA_255.
	var areas := []
	for rm in ["_EastA_11", "_WestA_44"]:
		_rr_enter(m, rm)
		areas.append(GameObj.area_prefix)
	check(areas == ["EastA", "WestA"], "rr_ the area name comes from the room, not its tile file (got %s)" % [areas])
	# rm_data_init_East_A.gml:1664-1668: _EastA_63 has PAL_NPC_SET1 (its tile is TownA_118)
	check(Palette.mob_set_for("_EastA_63", "EastA", false) == Palette.NPC_SET1,
		"rr_ _EastA_63 has the townspeople's colours")

	# :431-438. Kept: a trip over the overworld inside one area; a room of the same area.
	_rr_enter(m, "_EastA_11")
	_rr_mark("_EastA_11")
	_rr_overworld(m)
	m._travel_from_ow("_EastA_11", "_EastA_1120")
	_w5m_settle(m)
	check(_rr_left("_EastA_11") == [true, true], "rr_ the overworld alone brings nobody back (:431-434)")
	_rr_enter(m, "_EastA_1")
	check(_rr_left("_EastA_11") == [true, true], "rr_ nor does another room of the area")
	# _C2, room to room
	_rr_enter(m, "_WestA_44")
	check(_rr_left("_EastA_11") == [false, false], "rr_ a room of another area does, and resets the overworld (_C2)")
	# _C2 by the land under Link (Overworld_Step.gml:26-30): (63,91) is WestA
	_rr_enter(m, "_EastA_11")
	_rr_mark("_EastA_11")
	_rr_overworld(m, Vector2i(63, 91))
	check(_rr_left("_EastA_11") == [true, true], "rr_ walking into another area does nothing yet")
	m._travel_from_ow("_EastA_11", "_EastA_1120")
	_w5m_settle(m)
	check(_rr_left("_EastA_11") == [false, false], "rr_ entering a room from the land of another area does (_C2)")
	# _C4 at once on the way out of a palace, _C3 on the way into a town
	_rr_enter(m, "_PalcA_1")
	_rr_mark("_PalcA_1")
	m._travel_to_ow({})
	check(_rr_left("_PalcA_1") == [false, false], "rr_ leaving a palace for the overworld does (_C4)")
	_rr_mark("_PalcA_1")
	m._travel_from_ow("_TownA_5", "")
	_w5m_settle(m)
	check(_rr_left("_PalcA_1") == [false, false], "rr_ entering a town from the overworld does (_C3)")
	# _C2 with a palace the randomizer moved: _Dungeon_Area is asked before the area name
	RandoData.overlay["_PalcA_1_Dungeon_Area"] = "_PalcC_"
	_rr_enter(m, "_PalcA_1")
	_rr_mark("_PalcA_1")
	_rr_enter(m, "_PalcC_4")
	check(_rr_left("_PalcA_1") == [true, true], "rr_ _Dungeon_Area counts as the area (:432)")
	RandoData.clear()
	# a death is none of the four
	m._death_cell = Vector2i(1, 1)
	_rr_mark("_PalcC_4")
	Player.spells_active = 1
	m._physics_process(0.0)
	_w5m_settle(m)
	check(_rr_left("_PalcC_4") == [true, true] and m.current_room == "_PalcC_4",
		"rr_ after a death the killed stay dead")
	check(Player.spells_active & 1 == 0, "rr_ but the spells end (:722 coming_from is not RM_A)")
	# _C1
	_rr_enter(m, "_WestA_00", "_WestA_0000", true)
	check(_rr_left("_PalcC_4") == [false, false], "rr_ the start of a run brings everybody back (_C1)")

	# :597-615 an encounter room, entered with an encounter type its _Enc tag has
	for row in [[1, false, false], [1, true, true], [0, false, true]]:
		_rr_enter(m, "_EastA_11")
		m._area_dead.clear()
		m._area_dead["_EastA_22|1"] = true
		m._area_dead["_EastA_1|1"] = true
		m.ow_encounter_type = row[0]
		m._from_death = row[1]
		_rr_enter(m, "_EastA_22")
		m._from_death = false
		check(m._area_dead.has("_EastA_22|1") == row[2] and m._area_dead.has("_EastA_1|1"),
			"rr_ encounter type %d, after a death %s: its killed stay dead = %s" % row)
	m.ow_encounter_type = 0

	# :720-731: side-scroll room to the same room keeps the spells and their history
	_rr_enter(m, "_DthMt_D", "_DthMt_D20")
	Player.spells_active = 1
	Player.spell_history = [0, 1]
	_rr_enter(m, "_DthMt_D", "_DthMt_D10")
	check(Player.spells_active & 1 == 1 and Player.spell_history == [0, 1], "rr_ the spells go on from a room into itself")
	_rr_enter(m, "_WestA_44")
	check(Player.spells_active & 1 == 0 and Player.spell_history == [0], "rr_ and end in another room")

	# :204-238 a file start; CONTINUE has no such part
	for file in [false, true]:
		m.spell_ready = 16
		PauseMenu.spell_selected = 16
		Player.restore_timer_hp = 100
		Player.restore_timer_mp = 100
		if file:
			m.file_run_start_resets()
		var got := [m.spell_ready, PauseMenu.spell_selected, Player.restore_timer_hp, Player.restore_timer_mp]
		check(got == ([0, 1, 0, 0] if file else [16, 16, 100, 100]), "rr_ a file start clears spell choice and refills (%s: %s)" % [file, got])

	# :439-446 the tile maps are the defaults again, and the boots change them only while owned.
	# $8996 is land ($0408) made water ($0580) by the boots.
	var at := 0x96 * 256 + 0x89
	var tile := func(i: int) -> int: return int(m.ow_tiles[2 * i + 1]) << 8 | int(m.ow_tiles[2 * i])
	Player.items = 8
	_rr_overworld(m)
	var with_boots: int = tile.call(at)
	Player.items = 0
	_rr_enter(m, "_WestA_00", "_WestA_0000", true)
	check([with_boots, tile.call(at)] == [0x0580, 0x0408], "rr_ $8996 is water with the boots, land again in a file without")
	# :475-500, Rando_RauruPass_VER 3 (g_Create.gml:139): $6057 is $04D5 and free while the items are shuffled
	var pass_at := 87 * 256 + 96
	var seen := []
	for on in [1, 0]:
		SaveGame.file_settings["_Randomize_Item_Locations"] = on
		_rr_enter(m, "_WestA_00", "_WestA_0000", true)
		seen.append([tile.call(pass_at), int(m.ow_solid[pass_at])])
	SaveGame.file_settings.erase("_Randomize_Item_Locations")
	check(seen == [[0x04D5, 0], [0x0461, 1]], "rr_ no boulder on the Rauru pass with shuffled items (got %s)" % [seen])

	# Exit_construct.gml:43-62: the shortcut door goes by the flag of the file that runs
	var door: Dictionary = m._find_exit("_WestA_40", "_WestA_4000")
	SaveGame.quests.erase("_FastTravel03_Open")
	_rr_enter(m, "_WestA_40", "_WestA_4000")
	var was_open: bool = m._exit_open_live(door)
	SaveGame.quests.erase("_FastTravel03_Open")
	check(was_open and not m._exit_open_live(door) and int(door.open) == 0,
		"rr_ a shortcut door opened in one file is shut in another")

	# update_explored_data.gml:1-6 goes by pc.y, his middle: 16 px below the top, 8 as a cucco
	var pc: Player = m.player
	var pages := []
	for cucco in [false, true]:
		pc.is_cucco = cucco
		pc.xl = 8
		pc.x_prev = 8
		pc.yt = 244
		pc.y_prev = 244
		SaveGame.explored.clear()
		m._mark_page()
		pages.append(SaveGame.explored.keys().map(func(k): return int(str(k).get_slice("_p", 1))))
	pc.is_cucco = false
	SaveGame.explored.clear()
	var across := maxi(1, int(m.current.get_meta("map_size_px").x) >> 8)
	check(pages == [[across], [0]], "rr_ the map page is that of his middle, also as a cucco (got %s)" % [pages])


func _shown_scene_checks(m: Node) -> void:
	print("== bug sweep: the view of a swapped scene ==")
	# g_Room_Start.gml:340-343, :769-782 rm_is_bottom_page_locked(_scene_used). _WestA_1 has _View 1 (the default),
	# _WestA_13 _View00: the lock goes with the scene that is shown.
	var bits := {}
	for r in ["_WestA_1", "_WestA_13"]:
		_rr_enter(m, r)
		bits[r] = GmView._view_data
	SaveGame.file_settings["_Randomize_Scene"] = 1
	RandoData.overlay["_SceneRando_Scene_Randomized_WestA_1"] = "_WestA_13"
	var swapped := RandoData.scene_swap("_WestA_1") == "_WestA_13"
	_rr_enter(m, "_WestA_1")
	var shown := GmView._view_data
	RandoData.clear()
	SaveGame.file_settings.erase("_Randomize_Scene")
	check(bits == {"_WestA_1": 1, "_WestA_13": 0} and swapped and shown == 0,
		"rr_ a swapped scene brings its own view lock (got %s, swapped %s: %d)" % [bits, swapped, shown])


func _room_item_checks(m: Node) -> void:
	print("== bug sweep: items of the room data ==")
	# data_spawn.gml:17-23. _PalcC_4 (rm_data_init_PalcC_A.gml): key at 384, P-bag at 608.
	var find := func() -> Dictionary:
		var d := {}
		for n in get_nodes_in_group("enemies"):
			if n is ItemPickup and not n.is_queued_for_deletion():
				d[n.obj_name] = int(n.position.x)
		return d
	_rr_enter(m, "_PalcC_4")
	var got: Dictionary = find.call()
	check(got.get("ItmD0") == 387 and got.get("ItmF0") == 611, "rr_ key and P-bag stand 3 px right of their data (got %s)" % [got])
	# g_Room_Start_1a.gml:25-52: a shuffled item goes by the stored x, 387; all items have the one
	# `_Width`, so it stands there too
	var dk := ""
	var n := 0
	for r in m._src_spawn_rows("_PalcC_4"):
		if RandoData.spawn_class(r) == "PRIO":
			if str(r.obj) == "ItmD0":
				dk = "_PalcC_4_PRIO%02X" % n
			n += 1
	RandoData.overlay["x"] = 1
	RandoData.spawn_item_override[dk] = "_HEART01"
	_rr_enter(m, "_PalcC_4")
	got = find.call()
	check(got.get("ItmB0") == 387 and got.get("ItmF0") == 611, "rr_ a heart in the key's place stands at 387 (got %s)" % [got])
	RandoData.clear()

	# a jar marked as consumed by an older save: there again; a heart placed on its spot is not,
	# and a jar placed on a heart's spot is (Item_update_1.gml:168-176). _WestA_FF row 12 = jar
	# ver 2, _PalcC_4's key row = `key_ord`
	SaveGame.consumed.clear()
	var lies := []
	for case in [["_WestA_FF", "ItmE0", ""], ["_WestA_FF", "ItmE0", "_HEART01"], ["_PalcC_4", "ItmD0", ""], ["_PalcC_4", "ItmD0", "_JAR01"]]:
		var ord := 0
		var dk2 := ""
		var prio := 0
		var i := 0
		for r in m._src_spawn_rows(case[0]):
			i += 1
			if RandoData.spawn_class(r) == "PRIO":
				if str(r.obj) == case[1]:
					ord = i
					dk2 = "%s_PRIO%02X" % [case[0], prio]
				prio += 1
		if case[2] != "":
			RandoData.overlay["x"] = 1
			RandoData.spawn_item_override[dk2] = case[2]
		SaveGame.mark_consumed(case[0], ord)
		_rr_enter(m, case[0])
		got = find.call()
		lies.append([got.has("ItmE0"), got.has("ItmB0") or got.has("ItmD0")])
		RandoData.clear()
		SaveGame.consumed.clear()
	check(lies == [[true, false], [false, false], [false, false], [true, false]],
		"rr_ of the consumed rows only a jar that lies there now is built (got %s)" % [lies])

	# GameObject_create.gml:71-78: key, jar and P-bag end the costume, an item to hold does not
	# (g_Create.gml: `_Hold_Item`). _TownA_63 P-bag, _TownA_6F heart piece, both Mido's.
	var hall := Halloween.enabled
	Halloween.enabled = true
	var costume := []
	for rm in ["_TownA_63", "_TownA_6F"]:
		_rr_enter(m, rm)
		costume.append(m.player.disguise_enabled)
	Halloween.enabled = hall
	check(costume == [false, true], "rr_ a P-bag in the house ends the costume, a heart piece does not (got %s)" % [costume])


## Thunderbird_update.gml:1-6 with update_GameObjectMgr.gml:32-70.
func _thunderbird_pump_checks(m: Node) -> void:
	print("== bug sweep: the Thunderbird stops the pump ==")
	_rr_enter(m, "_PalcG_35")
	var bird: BossThunderbird = null
	for x in range(40, 700, 2):
		m.player.xl = x
		m._physics_process(0.0)
		for e in get_nodes_in_group("enemies"):
			if e is BossThunderbird:
				bird = e
		if bird != null:
			break
	check(bird != null and GameObj.dl_gob1.has(bird), "rr_ the Thunderbird is there and has his slot")
	if bird == null:
		return
	var shot = m.spawn_enemy_shot("fireball2", GmView.xl + 400, GmView.yt + 60, -1, bird)
	shot.solid = PackedInt32Array()
	shot.hspd = 240
	shot.vspd = 0
	shot.update_idx = 20                     # behind him in the lists
	var moves := func(frames: int) -> Array:
		var x0: int = shot.xl
		for i in frames:
			m._physics_process(0.0)
		return [shot.xl != x0, shot.visible]
	check(bird.director.st == BossDirector.St.WAITING and moves.call(4) == [false, false],
		"rr_ asleep he stops what comes after him (Boss_update_1.gml returns 0)")
	bird.director.st = BossDirector.St.INTRO
	bird.director.start_timer = 100
	check(moves.call(4) == [true, true], "rr_ in his intro the shots fly (Boss_update_1.gml:5-8 returns 1)")
	bird.director.start_death()
	check(moves.call(4) == [false, false] and bird.director.pending, "rr_ while he strobes they hang, unseen")
	shot.update_idx = GameObj.dl_gob1.find(bird) - 1
	check(shot.update_idx < 0 or moves.call(4) == [true, true], "rr_ a shot in a slot before his still flies")
	m._enter_room("_WestA_00", "_WestA_0000", false, true)
	_w5m_settle(m)


## aud_play_sound.gml:25-44: a jingle is played with loop 0, whatever the kind of its file.
func _jingle_checks(m: Node) -> void:
	print("== bug sweep: jingles ==")
	var kinds := {}
	var set_was := AudioSets.current
	for set_name in ["_Default", "_Zelda1", "_SteelCrescent2"]:
		AudioSets.current = set_name
		for theme in ["_GetItem01", "_LevelUp", "_Fanfare"]:
			var s := GameAudio.resolve_stream(theme)
			if s == null:
				continue
			m.play_jingle(theme)
			var once: bool = s.loop_mode == AudioStreamWAV.LOOP_DISABLED if s is AudioStreamWAV else not s.loop
			kinds[s.get_class()] = kinds.get(s.get_class(), true) and once \
				and m.music_player.stream == s and m.music_player.playing
	AudioSets.current = set_was
	m.stop_music()
	m.jingle_active = false
	check(kinds == {"AudioStreamOggVorbis": true, "AudioStreamWAV": true}, "rr_ ogg and wav jingles sound, once (got %s)" % [kinds])


## [theme, playing, with its intro] now.
func _music_now(m: Node) -> Array:
	return [m._music_theme, m.music_player.playing, m._music_is_intro]


## The theme is asked for by the room's name (Audio_Room_Start.gml:5, 26-27), its intro is heard
## once until a room start makes it ready again (:173-304, Audio_update_2.gml:36-53).
func _music_checks(m: Node) -> void:
	print("== bug sweep: room music and intros ==")
	var sets := [AudioSets.current, Halloween.enabled, Player.items, SaveGame.quest_num]
	AudioSets.current = "_Default"
	Player.items = 0
	var db: Dictionary = m.music_db
	check(db.rooms.size() == 793 and db.rooms.keys().all(func(r): return m.spawn_db.rooms.has(r)),
		"mus_ a theme for each of the 793 rooms")
	# set_rm_data's 2nd argument: Town_A.gml:1373 mus1 = basement, :1313 basement; West_A.gml MUS_THEWILD;
	# Palc_G mus0; Palc_H.gml:230 mus1 = 0
	var got := []
	for r in ["_TownA_B2", "_TownB_41", "_WestA_41", "_PalcG_36", "_TownA_4D", "_PalcH_20"]:
		got.append(db.rooms[r])
	check(got == ["_Basement01", "_House01", "_Battle1", "_Dungeon7", "_Old_Kasuto", "0"],
		"mus_ rooms that share a tile file keep their own theme (got %s)" % [got])
	_rr_enter(m, "_PalcH_20")
	check(_music_now(m)[1] == false, "mus_ _PalcH_20 asks for no theme and is silent")

	# towns. A plain cell, one in Death Mountain
	var dm := Vector2i(-1, -1)
	var plain := Vector2i(-1, -1)
	for i in 65536:
		var c := Vector2i(i >> 8, i & 255)
		if m._ow_area_name(c) == "DEATH MOUNTAIN" and dm.x < 0:
			dm = c
		if m._ow_area_name(c) == "" and plain.x < 0:
			plain = c
	var out := func(c: Vector2i) -> Array:
		m.ow_pcrc = c
		m._show_overworld()
		m._enter_ow_mode(c)
		return _music_now(m)
	m._intro_consumed.clear()
	m.stop_music()
	check(out.call(plain) == ["_Overworld_Standard", true, true], "mus_ the first overworld has its intro")
	# :22, 63-89 choose the theme at the start only: another area under Link starts no room
	m.ow_player.place_cell(dm)
	m._physics_process(0.0)
	check(_music_now(m)[0] == "_Overworld_Standard", "mus_ a warp into Death Mountain keeps the theme")
	_rr_enter(m, "_TownA_1")
	check(_music_now(m) == ["_Rauru", true, true], "mus_ Rauru begins with the intro")
	_rr_enter(m, "_TownA_41")
	_rr_enter(m, "_TownA_1")
	check(_music_now(m) == ["_Rauru", true, false], "mus_ out of a house it goes on without")
	check(out.call(plain) == ["_Overworld_Standard", true, false],
		"mus_ the overworld's intro is not heard a second time")
	_rr_enter(m, "_TownA_1")
	check(_music_now(m) == ["_Rauru", true, true], "mus_ Rauru entered anew has it again (:222-233)")
	check(out.call(dm) == ["_Overworld_DeathMountain", true, true], "mus_ Death Mountain has its own intro")
	_rr_enter(m, "_DthMt_00")
	check(out.call(dm) == ["_Overworld_DeathMountain", true, false],
		"mus_ but not again while the cell stays in Death Mountain (:197)")
	_rr_enter(m, "_TownA_1", "", true)
	m._play_music("_ContinueSave")
	check(out.call(plain) == ["_Overworld_Standard", true, true], "mus_ CONTINUE makes it ready (:187-195)")

	# palaces: Boss_play_battle_music.gml leaves the room's theme alone, so its intro stays spent
	_rr_enter(m, "_PalcA_00")
	check(_music_now(m) == ["_Dungeon1", true, true], "mus_ a palace begins with the intro")
	m._play_music("_Boss01")
	m.resume_room_music()
	check(_music_now(m) == ["_Dungeon1", true, false], "mus_ after the boss it goes on without")
	# PC_update_death.gml:6; rmB_Death stops the room's body, so the theme starts afresh (:139-164)
	m.player.is_dead = true
	m.player.stun_timer = 0
	m._pc_update_death()
	check(m.music_player.playing == false, "mus_ death stops the music")
	m._menus.drop_menu()
	_rr_enter(m, "_PalcA_00")
	check(_music_now(m) == ["_Dungeon1", true, false], "mus_ after a death it sounds again, without intro")
	m._play_music("_ContinueSave")
	_rr_enter(m, "_PalcA_00")
	check(_music_now(m) == ["_Dungeon1", true, true], "mus_ after CONTINUE with it (:234-244)")

	# :34-37 every room of Bulblin, not the streets alone
	_rr_enter(m, "_TownB_41")
	check(m._music_theme == "_Battle02", "mus_ a house of Bulblin without the MASK: battle music")
	Player.items = 512
	_rr_enter(m, "_TownB_41")
	check(m._music_theme == "_House01", "mus_ and with it the house's")
	Player.items = 0
	# :38-41 and Audio_Create.gml:2463-2465
	SaveGame.quest_num = 2
	_rr_enter(m, "_WestA_3B")
	check(_music_now(m) == ["_WakeZelda2", true, false], "mus_ the second quest's last room has music")
	SaveGame.quest_num = sets[3]
	# MiniGameA_update.gml:63 plays the body itself
	m._play_music("_Minigame01")
	check(_music_now(m) == ["_Minigame01", true, false], "mus_ the minigame has music, without an intro")

	# :110-138 Halloween: the marked streets and houses share the town's track, from the first step
	Halloween.enabled = true
	Halloween._town_music = {"_Rauru": "mus_Castlevania2_Town_Body.ogg"}
	m._intro_consumed.clear()
	m.current_room = "_WestA_00"
	m.current_town = ""
	_rr_enter(m, "_TownA_1")
	check(_music_now(m) == ["_Rauru", true, true] and m._music_body_file == "mus_Castlevania2_Town_Body.ogg",
		"mus_ Halloween: Rauru has its track at once (got %s)" % m._music_body_file)
	var stream: AudioStream = m.music_player.stream
	_rr_enter(m, "_TownA_41")
	check(m._music_theme == "_Rauru" and m.music_player.stream == stream, "mus_ it goes on in a house")
	_rr_enter(m, "_TownA_60")
	check(m._music_theme == "_House01", "mus_ _TownA_60 bears no mark and keeps the house theme")
	# p_Room_Start.gml:193-263: a marked house in Kasuto has the spooky colours, its street has not
	var spooky := []
	for r in ["_TownA_4D", "_TownA_15", "_TownA_60", "_TownA_1", "_TownA_41"]:
		_rr_enter(m, r)
		spooky.append(GameObj.halloween_town_mob)
	check(spooky == [true, false, false, true, true], "mus_ Halloween colours by the room's mark (got %s)" % [spooky])
	AudioSets.current = sets[0]
	Halloween.enabled = sets[1]
	Halloween._town_music = {}
	Player.items = sets[2]
	m._intro_consumed.clear()
	_rr_enter(m, "_WestA_00", "", true)


## aud_play_sound.gml:45-49 stops the same sound and no other; keys N and M (Audio_update_1.gml:1-8).
## The small ones of the sweep: layers, palace number, falls, volume, app pause, title.
func _small_checks(m: Node) -> void:
	print("== bug sweep: small ones ==")
	# set_rm_data.gml:5, 27-32: a palace goes by the room's name
	var nums := []
	for r in ["_MazIs_B0", "_MazIs_BC", "_PalcA_00", "_PalcH_20"]:
		_rr_enter(m, r)
		nums.append([Player.current_dungeon, GameObj.dungeon_scene])
	check(nums == [[0, false], [0, false], [1, true], [8, true]],
		"sm_ _MazIs_B0 and _BC with their palace tiles are no palace (got %s)" % [nums])
	# Moa_init2.gml:27-31: 275 to begin with, which Moa_update.gml:85-92 swaps with -275
	check(m.gm_depth_for("Moa_A", 3) == 275 and m.gm_depth_for("Moa_A", 2) == m.NO_GM_DEPTH,
		"sm_ the Moa of _MazIs_A6 begins behind the scenery")

	# NPC_init1.gml:8 -16, NPC_init2.gml:32-39 -17 and the signs 143
	_rr_enter(m, "_TownA_1")
	for i in 3:
		m._physics_process(0.0)
	m.spawn_townsperson(300, 150, 1, 1)
	var z := {}
	for e in get_nodes_in_group("enemies"):
		if e is NPC and not e.is_queued_for_deletion():
			z["%s %d" % [e.obj_name, e.ver] if e.obj_name == "NPC_0" else e.obj_name] = e.z_index
	check(z.get("NPC_0 2") == m.gm_depth_z(143) and z.get("NPC_4") == 45 and z.get("NPC_5") == 45
			and z.get("NPC_1") == 46 and z.get("NPC_2") == 46 and RenderLayers.GOB > 46,
		"sm_ Rauru: sign, houses' people, street people (got %s)" % [z])

	# go_spawn_priorities.gml:47-49: a placed item starts with vspd 1; Item_update_vertical.gml:23
	# adds 1 in its first step
	m._enter_room("_EastA_26", "", false, false)
	var v := []
	for i in 400:
		m._physics_process(0.0)
		for e in get_nodes_in_group("enemies"):
			if v.size() < 3 and e is ItemPickup and not e.is_queued_for_deletion():
				for c in e.get_children():
					if c is DropFall and not v.has(c.vspd):
						v.append(c.vspd)
	check(v == [1, 2, 3], "sm_ a placed bag falls with vspd 1 from the start (got %s)" % [v])

	# aud_play_sound.gml:14-19, 50-53: a jingle has its own volume, the room's comes back
	_rr_enter(m, "_PalcA_00")
	var own: float = m._music_body_vol
	m._music_body_vol = 0.25
	m.play_jingle("_GetItem01")
	var during: float = m._music_body_vol
	m._on_jingle_finished()
	check(during == 1.0 and m._music_body_vol == own, "sm_ a jingle sounds at its own volume, not the room's")

	# Audio_Room_Start.gml:122-130: RANDOM draws when the theme changes, not when it comes back
	var set_was := AudioSets.current
	AudioSets.current = "_Random1"
	AudioSets._rand_pick.clear()
	m._drawn_theme = ""
	m.stop_music()
	_rr_enter(m, "_PalcA_00")
	var same := true
	var first: String = m._music_body_file
	for i in 12:
		m._play_music("_Boss01")
		m._music_theme = ""
		m.resume_room_music()
		same = same and m._music_body_file == first
	var other := {}
	for i in 30:
		_rr_enter(m, "_WestA_00")
		_rr_enter(m, "_PalcA_00")
		other[m._music_body_file] = true
	check(same and other.size() > 1, "sm_ RANDOM: after a boss the palace keeps its track, a new visit draws (%d)" % other.size())
	AudioSets.current = set_was
	AudioSets._rand_pick.clear()
	m.stop_music()

	# update_Dialogue.gml:52-55: the save house writes XP + pending - drain, the count goes on
	var xp := [Player.xp, Player.xp_pending, Player.xp_drain]
	Player.xp = 100
	Player.xp_pending = 50
	Player.xp_drain = 20
	m.house_service("save")
	check(Player.xp == 100 and Player.xp_pending == 50, "sm_ the save house leaves the running count alone")
	Player.xp = xp[0]
	Player.xp_pending = xp[1]
	Player.xp_drain = xp[2]

	# update_app_pause.gml
	_rr_enter(m, "_WestA_00")
	var steps := func(pads: Array) -> Array:
		var got := []
		for p in pads:
			m._update_app_pause(p[0], p[1], p[2], p[3])
			got.append([m._app_paused, not GameObj.engine_paused or m._app_adv])
		return got
	var none := [false, false, false, false]
	check(steps.call([[true, true, true, true]]) == [[true, false]] and m._surface_end.paused,
		"sm_ both triggers, both bumpers: the game stands, with its two bars")
	check(steps.call([none, [false, true, false, false], [false, true, false, false], none])
			== [[true, false], [true, true], [true, false], [true, false]],
		"sm_ Other4 gives one step")
	var held: Array = steps.call(range(26).map(func(_i): return [false, true, false, false]))
	check(held.slice(1, 24).all(func(r): return r == [true, false]) and held[24] == [true, true] and held[25] == [true, true],
		"sm_ held for 24 frames it lets the game run")
	var g0 := GameObj.gcounter0
	m._update_app_pause(false, false, false, false)
	m._physics_process(0.0)
	check(GameObj.gcounter0 == g0, "sm_ nothing steps while it stands")
	check(steps.call([[true, false, false, false]]) == [[false, true]] and not m._surface_end.paused
			and not GameObj.engine_paused, "sm_ Other3 ends it")

	# g_Step.gml:56, 90-93: the options open in a cutscene and hold it, the pause menu does not open
	var tap := func(k: Key, frames: int) -> void:
		for down in [true, false]:
			var e := InputEventKey.new()
			e.physical_keycode = k
			e.pressed = down
			Input.parse_input_event(e)
			Input.flush_buffered_events()
			m._physics_process(0.0)
		for i in frames:
			m._physics_process(0.0)
	var gui := []
	m.cutscene_active = true
	Player.xp_next = 50                      # enough for a level: must not open in a cutscene
	Player.xp = 60
	tap.call(KEY_ENTER, 2)
	gui.append(m._menus.gui_state)
	tap.call(KEY_O, 40)
	gui.append(m._menus.gui_state)
	var c1 := GameObj.gcounter1
	m._physics_process(0.0)
	gui.append(GameObj.gcounter1 == c1)
	tap.call(KEY_O, 60)
	gui.append(m._menus.gui_state)
	c1 = GameObj.gcounter1
	m._physics_process(0.0)
	gui.append(GameObj.gcounter1 != c1)
	const G := MenuDirector.GuiState
	check(gui == [G.NONE, G.OPTIONS, true, G.NONE, true],
		"sm_ a cutscene: Start opens nothing, O the options, which stop it until closed (got %s)" % [gui])
	m.cutscene_active = false
	# update_xp.gml:37 did not set gui_state in the cutscene: update_menus.gml:12-16 does, and the
	# menu's first step is one frame later. On a room's first frame g_Step_A2 does run.
	var lv: LevelUpMenu = m._menus.level_up_menu
	gui = []
	for i in 2:
		m._physics_process(0.0)
		gui.append([m._menus.gui_state, lv.menu_state])
	m._menus.drop_menu()
	m._enter_room("_TownA_2", "", false, false)
	while m._room_spawn_due:
		m._physics_process(0.0)
	gui.append(m._menus.gui_state)
	m._physics_process(0.0)
	gui.append([m._menus.gui_state, lv.menu_state])
	m._menus.drop_menu()
	check(gui == [[G.LEVEL_UP, 0], [G.LEVEL_UP, 1], G.NONE, [G.LEVEL_UP, 1]],
		"sm_ the level-up menu after a cutscene and on entering a room (got %s)" % [gui])
	Player.xp = 0
	# g_Step.gml:56, 82-93: the options open on the frame of the entry spawns too, which still come
	m._enter_room("_TownA_2", "", false, false)
	var due: bool = m._room_spawn_due
	while m._room_spawn_wait > 1:
		m._physics_process(0.0)
	tap.call(KEY_O, 0)
	check(due and m._menus.gui_state == G.OPTIONS and not m._room_spawn_due, "sm_ O on a room's first frame")
	tap.call(KEY_O, 60)
	tap.call(KEY_O, 60)
	check(m._menus.gui_state == G.NONE, "sm_ and they close")

	await _scene_left_check(m)

	# g_Room_Start.gml:1020-1022
	Player.cucco2_option = false
	Player.cucco2_acquired = true
	Player.cucco2_active = true
	m.goto_title()
	check(Player.cucco2_option and not Player.cucco2_acquired and not Player.cucco2_active,
		"sm_ the title puts the cucco spell's choice back to 1")
	# g_Step.gml:76-79: the slow clock runs on both screens
	GameObj.timer_b = 9
	for i in 3:
		m._physics_process(0.0)
	var tb := [GameObj.timer_b]
	m._enter_file_select()
	for i in 3:
		m._physics_process(0.0)
	tb.append(GameObj.timer_b)
	m.goto_title()
	check(tb == [6, 3], "sm_ timer_b runs on the title and the file select (got %s)" % [tb])

	# shd_pal_swapper swaps what is equal: black is Link's K, the next colours to a base are not
	var tol := Palette.SHADER_SRC.get_slice("c_from[i].rgb) < ", 1).to_float()
	var k := Player.base_colors()[6]
	var off := func(c: String, b: Color) -> bool:
		var d := Color(c)
		return Vector3(d.r - b.r, d.g - b.g, d.b - b.b).length() >= tol
	check(not off.call("#000000", k) and off.call("#010101", Color.BLACK) and off.call("#000001", Color.BLACK)
			and off.call("#FFFEFF", Color.WHITE), "sm_ the palette shader leaves near colours alone (%s)" % tol)


## YES over a live scene (update_QuitAppMenu.gml:148-161): the CONTINUE screen takes keys and what
## the scene hid, locked or painted is as after a quiet room (g_Room_Start.gml:807, 970-976, 1012-1017).
func _scene_left_check(m: Node) -> void:
	var was := [SaveGame.quests.duplicate(true), SaveGame.cont_town, m.game_end_state, Player.lives]
	var key_down := func(k: Key) -> void:
		for down in [true, false]:
			var e := InputEventKey.new()
			e.physical_keycode = k
			e.keycode = k
			e.pressed = down
			Input.parse_input_event(e)
			Input.flush_buffered_events()
			m._physics_process(0.0)
	var bad := []
	for quit in [false, true]:
		for s in ["chimney", "shadow 1", "shadow 2", "end 1A", "end 1B"]:
			SaveGame.cont_town = 1
			Player.lives = 3
			SaveGame.quests.erase(CutsceneShadowBoss2.defeat_key())
			_rr_enter(m, "_WestA_15")
			m.game_end_state = 1 if s == "end 1A" else 0
			var at := {"chimney": "_TownA_54", "end 1A": "_WestA_00", "end 1B": "_WestA_3B"}
			m._enter_room(at.get(s, "_PalcG_36"), "_TownA_5400" if s == "chimney" else "", false, false)
			for i in 150:
				if s == "chimney" and m.cutscene_active:
					break
				m._physics_process(0.0)
				if i == 60 and s == "shadow 2":
					SaveGame.set_quest(CutsceneShadowBoss2.defeat_key())
				if i == 60 and s == "shadow 1":
					for c in get_nodes_in_group("cutscenes"):
						if c is CutsceneShadowBoss1:
							c.cam_x_override = 100000.0
			for i in (12 if s == "chimney" else 0):
				m._physics_process(0.0)          # Link is falling now
			var live: bool = m.cutscene_active
			m.force_continue_save()
			for i in 10:
				m._physics_process(0.0)
			if quit:
				key_down.call(KEY_DOWN)
				for i in 10:
					m._physics_process(0.0)
			key_down.call(KEY_ENTER)
			var room := m.current as Node
			var stood: int = m.player.yt if m.player != null else 0
			var i := 0
			while i < 400 and m._menus.gui_state != MenuDirector.GuiState.NONE:
				m._physics_process(0.0)
				i += 1
			# the frame the screen ends on: the old room neither moves nor shows
			var still := true
			if not quit:
				m._sync_blank(Vector2.ZERO)
				still = m.current == room and m._blank.visible and m.player.yt == stood
			else:
				still = m.mode == m.Mode.TITLE
				m._title.queue_free()
				m._title = null
				m._enter_room("_TownA_2", "", false, true)
			m._physics_process(0.0)              # builds the room CONTINUE asked for
			_w5m_settle(m)
			for f in 8:
				m._physics_process(0.0)
			await process_frame
			var p: Player = m.player
			var left := [live, still, m.cutscene_active, m.cutscene_cam_x, m._ge1b_view_lock, m.backdrop_override,
				m._bgr_flash, m._hud.visible, _w5m_live("cutscenes") + _w5m_live("cutscenes_late"),
				p.pc_lock_bits, p.visible, p.z_index, p.spell_flash_timer, GmView.view_lock]
			if left != [true, true, false, -1.0, false, "", 0, true, 0, 0, true, RenderLayers.PC, 0, 12]:
				bad.append([s, quit, m.current_room, left])
	check(bad.is_empty(), "sm_ CONTINUE and SAVE & QUIT over five live scenes leave nothing of them (%s)" % [bad])
	SaveGame.quests = was[0]
	SaveGame.cont_town = was[1]
	m.game_end_state = was[2]
	Player.lives = was[3]


## Zelda_init2.gml:32: 8 and 4 off her centre, and that is spawn + (16, 16) (sprite 411)
func _zelda_hint_check(m: Node) -> void:
	print("== bug sweep: Zelda's hint ==")
	var was := [SaveGame.file_settings.duplicate(), RandoData.states.duplicate(), SaveGame.quest_num]
	SaveGame.quest_num = 1
	SaveGame.file_settings["_Zelda_Hint"] = 1
	RandoData.states = RandoData.STATE_DEFAULTS.duplicate()
	RandoData.states["hints"] = 1
	_rr_enter(m, "_WestA_00")
	var at := []
	for e in get_nodes_in_group("enemies"):
		if e is NPC and e.dialogue_dk == "_Zelda_Hint" and not e.is_queued_for_deletion():
			at.append([e.xl, e.yt])
	check(at == [[368 + 8, 128 + 12]], "zh_ the hint spot is spawn + (8, 12) (got %s)" % [at])
	SaveGame.file_settings = was[0]
	RandoData.states = was[1]
	SaveGame.quest_num = was[2]


func _sound_player_checks(m: Node) -> void:
	print("== bug sweep: sound players and mute ==")
	var themes := ["_PC_Death", "_Stab", "_StrikeEnemy", "_HitShield", "_BlockBreak", "_StrikeSolid",
		"_EnemyDeath", "_WalkWater01", "_WalkWater02", "_OpenGUI", "_Secret", "_ItemDrop"]
	var streams := {}
	GameAudio.set_pitch(0.5)
	for t in themes:                      # first all from the disk: on a busy computer the short ones ran out meanwhile
		streams[GameAudio.resolve_stream(t)] = true
	for t in themes:
		GameAudio.play(t, m)
	var on: Array = GameAudio._all_players().filter(func(p): return p.playing)
	check(streams.size() > 8 and streams.keys().all(func(s): return on.any(func(p): return p.stream == s)),
		"snd_ %d sounds at once, none cut off" % streams.size())
	var n: int = GameAudio._pool.size()
	for i in 20:
		GameAudio.play("_PC_Death", m)
	check(GameAudio._pool.size() == n, "snd_ the same sound again starts over on its player")
	check(on.all(func(p): return p.pitch_scale == 0.5 and p.bus == GameAudio.SOUND),
		"snd_ the later players have the pitch and the group of the others")
	for t in themes:                      # once more: the short ones may have run out by now
		GameAudio.play(t, m)
	GameAudio.pause_all(true)
	var held: Array = GameAudio._all_players().filter(func(p): return p.stream_paused)
	check(streams.keys().all(func(s): return held.any(func(p): return p.stream == s)),
		"snd_ the pause reaches every one")
	GameAudio.pause_all(false)
	GameAudio.set_pitch(1.0)
	for p in GameAudio._all_players():
		p.stop()

	var press := func(k: Key) -> Array:
		for down in [true, false]:
			var e := InputEventKey.new()
			e.keycode = k
			e.physical_keycode = k
			e.pressed = down
			Input.parse_input_event(e)
			Input.flush_buffered_events()
			m._mute_keys()
			m._mute_keys()                # held: nothing more happens
		return [GameAudio.is_muted(GameAudio.SOUND), GameAudio.is_muted(GameAudio.MUSIC)]
	check(m.music_player.bus == GameAudio.MUSIC, "snd_ the music is in the other group")
	check([press.call(KEY_N), press.call(KEY_M), press.call(KEY_N), press.call(KEY_M)]
		== [[true, false], [true, true], [false, true], [false, false]], "snd_ N and M turn sounds and music off and on")
	# OptionsMenu_Main_update.gml:155-172: a new volume sets the gain of its group
	press.call(KEY_N)
	press.call(KEY_M)
	var vol := [OptionsMenu.snd_vol, OptionsMenu.mus_vol]
	OptionsMenu.mus_vol = 4 if vol[1] != 4 else 5
	GameAudio.sfx_gain = GameAudio.sfx_gain
	m.apply_music_volume()
	var one := [GameAudio.is_muted(GameAudio.SOUND), GameAudio.is_muted(GameAudio.MUSIC)]
	OptionsMenu.mus_vol = vol[1]
	m.apply_music_volume()
	var gain: float = GameAudio.sfx_gain
	GameAudio.sfx_gain = gain + 0.1
	check(one == [true, false] and not GameAudio.is_muted(GameAudio.SOUND), "snd_ a new volume ends the mute of its group")
	GameAudio.sfx_gain = gain


## The quit box or a death while a room changes (g_Room_End.gml:49-54): the way out is forgotten,
## g.ChangeRoom_timer runs on through the next screens (update_change_room.gml:46-52, :130-138).
func _change_cut_checks(m: Node) -> void:
	print("== bug sweep 2: a room change cut short ==")
	var was := [Player.debug_invincible, Player.lives, SaveGame.cont_town, Player.xp, Player.death_count]
	SaveGame.cont_town = 0
	Player.xp = 0
	var ds: DeathScreen = m._menus.death_screen
	var steps := func(n: int) -> void:
		for i in n:
			m._physics_process(0.0)
	var fall := func() -> void:
		_rr_enter(m, "_PalcF_9")
		steps.call(60)
		m._travel(m._find_exit("_PalcF_9", "_PalcF_940"))
		steps.call(40)                       # 5 steps, then 35 of the fall scene's 109
		m.force_continue_save()
	fall.call()
	check([m._leaving.is_valid(), m._fall, m._change_timer] == [false, null, 109 - 35],
		"cc_ YES in the fall scene: no way out, no fall scene, 74 steps to go (got %s)" % [
		[m._leaving.is_valid(), m._fall, m._change_timer]])
	# ContinueSaveScreen_step.gml: READY_CUE 2, so the third step is the first that waits for a key
	steps.call(2)
	var early := ds._cs_state
	steps.call(1)
	check([early, ds._cs_state] == [DeathScreen.CsState.DELAY1, DeathScreen.CsState.IDLE],
		"cc_ the CONTINUE screen steps by its own event, room change or not")
	# Surface_Step.gml:8-14, p_Room_Start.gml:30: black, over the screen too, until the timer is out
	check(m._blank.visible and m._blank.color == Color("#010101") and not m._gm_menus.visible and m._music_held,
		"cc_ it is black and without music while the timer runs")
	_w5m_tap(m, KEY_ENTER)                       # CONTINUE: counter = 0, NEXT_LIFE_SCREEN_CUE 8
	steps.call(9)
	check([ds.phase, ds._nl_counter1, m._change_timer] == [DeathScreen.Phase.NEXTLIFE, 2, 74 - 13],
		"cc_ the lives screen comes up (got %s)" % [[ds.phase, ds._nl_counter1, m._change_timer]])
	steps.call(61)
	var at_end := [m._change_timer, ds._nl_counter1, m._blank.visible, m._gm_menus.visible]
	steps.call(1)
	check(at_end == [0, 2, false, true] and ds._nl_counter1 == 3,
		"cc_ and counts only when the timer is out (g_Step.gml:58, :79; got %s)" % [at_end])
	for i in 400:
		m._physics_process(0.0)
		if m._menus.gui_state == MenuDirector.GuiState.NONE and m._pending_exit == "" and m._change_timer == 0:
			break
	steps.call(200)
	check(m.current_room == "_PalcF_00" and m.mode == 3, "cc_ the run stays where it started (%s)" % m.current_room)

	# QUIT ONLY: TITLE_SCREEN_CUE2 32; goto_title_rm.gml leaves the timer alone
	fall.call()
	steps.call(3)
	ds._cs_idx = DeathScreen.OPT_QUIT
	_w5m_tap(m, KEY_ENTER)
	while m.mode != 1 and m._change_timer > 0:
		m._physics_process(0.0)
	var cnt: int = m._title.counter if m._title != null else -1
	var t: int = m._change_timer
	steps.call(t - 1)
	var held := [m._title != null and m._title.counter == cnt, m._music_held, m._blank.visible]
	steps.call(1)
	check(t > 20 and held == [true, true, true] and not m._music_held and not m._blank.visible,
		"cc_ the title waits for the timer as well (%d left, got %s)" % [t, held])
	m._title.queue_free()
	m._title = null

	# PC_update_death.gml while he sinks into a pipe: his next life stays in this room
	_rr_enter(m, "_TownA_C")
	steps.call(60)
	m.player.pipe_sink_timer = 37
	m._travel(m._find_exit("_TownA_C", "_TownA_C01"))
	Player.lives = 3
	m.player.is_dead = true
	m.player.stun_timer = 0
	m._physics_process(0.0)
	var dead: bool = m._menus.gui_state == MenuDirector.GuiState.DEATH and not m._leaving.is_valid()
	for i in 1000:
		m._physics_process(0.0)
		if m._menus.gui_state == MenuDirector.GuiState.NONE and m._death_cell.x < 0:
			break
	steps.call(200)
	check(dead and m.current_room == "_TownA_C", "cc_ dead in the pipe: the same room again (%s)" % m.current_room)

	# lost outside the room (update_out_of_bounds_fail_safe.gml is part of g_Step_A1, which rmB_* has not)
	m.player.yt = GmView.rm_h + 400
	m._physics_process(0.0)
	var lost: bool = m._leaving.is_valid()
	m.force_continue_save()
	steps.call(20)
	check(lost and not m._leaving.is_valid() and m._change_timer == 0,
		"cc_ the fail-safe does not lead him away under the CONTINUE screen")
	m._menus.death_screen._close()
	m._menus.gui_state = MenuDirector.GuiState.NONE

	# a stuck player's way out of the overworld (g_Step.gml:33-49): no change runs there
	_w5m_ow(m, Vector2i(70, 89))
	m.stop_music()
	m._menus.open_continue_save(null)
	steps.call(3)
	check([ds._cs_state, m._music_held, m._gm_menus.visible] == [DeathScreen.CsState.IDLE, false, true],
		"cc_ from the overworld it is there at once, with its music")
	m._menus.death_screen._close()
	m._menus.gui_state = MenuDirector.GuiState.NONE
	Player.debug_invincible = was[0]
	Player.lives = was[1]
	SaveGame.cont_town = was[2]
	Player.xp = was[3]
	Player.death_count = was[4]


## The door of a wise man's daughter (NPC_4_update.gml:114-131, counter 64 to 126): open, he can go
## in, shut again, and nothing of it stays for the next visit (Exit_construct.gml:43-44, 68-73).
func _house_door_checks(m: Node) -> void:
	print("== bug sweep 2: the daughters' doors, Zelda's box ==")
	var items := Player.items
	var table := JSON.stringify(m.spawn_db.rooms["_TownA_1"].exits) + JSON.stringify(m.spawn_db.rooms["_TownB_2"].exits)
	for h in [["_TownA_1", "_TownA_102", "_TownA_50"], ["_TownB_2", "_TownB_200", "_TownB_50"]]:
		var seen := []
		var shut := []
		for go_in in [false, true]:
			Player.items = 512                   # the MASK
			_rr_enter(m, h[0])
			for i in 60:
				m._physics_process(0.0)
			var her: NPC = null
			for e in get_nodes_in_group("enemies"):
				if e is NPC and e.obj_name == "NPC_5" and not e.is_queued_for_deletion():
					her = e
			var ex: Dictionary = m._find_exit(h[0], h[1])
			var row := [m._exit_open_live(ex)]
			her.door_counter = 1
			for i in 63:
				m._physics_process(0.0)
			row.append(m._exit_open_live(ex))
			m._physics_process(0.0)              # counter 64
			row.append(m._exit_open_live(ex))
			var r: Rect2i = m.exit_rect(ex)
			if go_in:
				m.player.xl = r.position.x + (r.size.x >> 1) - 8
				m.player.yt = r.end.y - 1 - m.player.hh()
				m.player.ogr = 0
				m._held_0 = 0
				GameInput.force_held = GameInput.U
				m._physics_process(0.0)
				GameInput.force_held = 0
				_w5m_settle(m)
				row.append(m.current_room)
			else:
				for i in 61:
					m._physics_process(0.0)
				row.append(m._exit_open_live(ex))
				m._physics_process(0.0)          # counter 126
				row.append(m._exit_open_live(ex))
			seen.append(row)
		check(seen == [[false, false, true, true, false], [false, false, true, h[2]]],
			"hd_ %s opens at 64, lets him in and shuts at 126 (got %s)" % [h[1], seen])
	# and no MASK after it: a leaf hangs on Bulblin's one open door, the wise man's is authored shut
	Player.items = 0
	_rr_enter(m, "_TownB_2", "", true)
	check(m.closed_exits.keys() == ["_TownB_201"] and m.opened_exits.is_empty(),
		"hd_ a later visit finds the doors as they are authored (got %s)" % [m.closed_exits.keys()])
	check(JSON.stringify(m.spawn_db.rooms["_TownA_1"].exits) + JSON.stringify(m.spawn_db.rooms["_TownB_2"].exits) == table,
		"hd_ the exit table is not written")
	# Zelda_init: 32 x 16 asleep; `ww` is a function there
	_rr_enter(m, "_WestA_00")
	var box := []
	for e in get_nodes_in_group("enemies"):
		if e is ZeldaNPC and not e.is_queued_for_deletion():
			box.append(m._enemy_rect(e) == Rect2(e.xl, e.yt, e.ww(), ZeldaNPC.HH))
	check(box == [true], "hd_ the debug box of Zelda (got %s)" % [box])
	Player.items = items


## g_Step.gml:56-58: quit box, options, room change, each only when the one before it did not take the step.
func _options_change_checks(m: Node) -> void:
	print("== bug sweep 2: the options in a room change ==")
	var G := MenuDirector.GuiState
	var om: OptionsMenu = m._menus.options_menu
	var steps := func(n: int) -> void:
		for i in n:
			m._physics_process(0.0)
	var was := [Player.lives, Player.xp, Player.death_count, SaveGame.cont_town]
	SaveGame.cont_town = 0
	Player.xp = 0

	# :82-89 EnterRoom_SpawnGO_timer is inside that test; their first step returns 0
	# (update_OptionsMenu.gml:54), so it still counts
	m._enter_room("_TownA_2", "")
	while m._change_timer > 0:
		m._physics_process(0.0)
	var due := [m._room_spawn_wait]
	_w5m_tap(m, KEY_O)
	due += [m._menus.gui_state == G.OPTIONS, m._room_spawn_wait]
	steps.call(40)
	due += [m._room_spawn_wait, m._room_spawn_due]
	_w5m_tap(m, KEY_O)
	for i in 60:
		if m._menus.gui_state == G.NONE:
			break
		m._physics_process(0.0)
	steps.call(1)
	check(due == [2, true, 1, 1, true] and not m._room_spawn_due,
		"oc_ the entry spawns wait under the options (got %s)" % [due])
	steps.call(60)

	# before, after, and in the fall scene: [room, exit, steps before the press]
	for c in [["_WestA_00", "_WestA_0010", 3], ["_WestA_00", "_WestA_0010", 20], ["_PalcF_9", "_PalcF_940", 40]]:
		_rr_enter(m, c[0])
		steps.call(60)
		m._travel(m._find_exit(c[0], c[1]))
		steps.call(c[2])
		var t: int = m._change_timer
		var room: String = m.current_room
		_w5m_tap(m, KEY_O)
		var f0: int = om._frames
		var got := [m._menus.gui_state == G.OPTIONS, m._change_timer - t]
		steps.call(30)
		got += [m._change_timer - t, m.current_room == room, om._frames - f0, m._gm_menus.visible,
			om.is_visible_in_tree()]
		_w5m_tap(m, KEY_O)
		for i in 60:
			if m._menus._leave:
				break
			m._physics_process(0.0)
		got.append(m._change_timer - t)
		steps.call(1)
		got += [m._change_timer - t, m._menus.gui_state == G.NONE, m._gm_top.visible]
		# Surface_Draw_End.gml:1-13 draws the empty screen or the fall scene over everything; here
		# the open options stay in sight
		check(got == [true, -1, -1, true, 30, false, true, -1, -2, true, false],
			"oc_ %d steps into %s: the options open in sight, step once a step, and the change waits (got %s)" % [
			c[2], c[1], got])
		_w5m_settle(m)
		check(m.current_room != c[0] and m._menus.gui_state == G.NONE, "oc_ and then it goes on (%s)" % m.current_room)

	# on the very step that leaves the room the press does nothing
	_rr_enter(m, "_WestA_00")
	steps.call(60)
	m._travel(m._find_exit("_WestA_00", "_WestA_0010"))
	steps.call(8)
	var last: int = m._change_timer
	_w5m_tap(m, KEY_O)
	var kept := [last, m.current_room != "_WestA_00", m._menus.gui_state, om.is_open()]
	_w5m_settle(m)
	check(kept == [1, true, G.NONE, false], "oc_ no options left open over the next room (got %s)" % [kept])

	# FORCE GAMEOVER from there: NO, and the change goes on; YES and SAVE & QUIT, and the title comes
	for yes in [false, true]:
		_rr_enter(m, "_PalcF_9")
		steps.call(60)
		m._travel(m._find_exit("_PalcF_9", "_PalcF_940"))
		steps.call(40)
		_w5m_tap(m, KEY_O)
		steps.call(40)
		var rows: Array = om._rows()
		for i in rows.size():
			if str(rows[i].id) == "gameover":
				om.cursor = i
		_w5m_tap(m, KEY_ENTER)
		steps.call(40)
		var t2: int = m._change_timer
		var box: bool = m._quit_menu.sub == QuitAppMenu.Sub.OPEN1 and not om.is_open() \
			and m._fall != null and m._quit_menu.is_visible_in_tree() and not m._gm_menus.visible
		if yes:
			_w5m_tap(m, KEY_DOWN)
			steps.call(2)
		_w5m_tap(m, KEY_ENTER)
		for i in 60:
			if not m._quit_menu.is_open():
				break
			m._physics_process(0.0)
		if not yes:
			steps.call(1)
			check(box and m._change_timer == t2 - 1 and m._leaving.is_valid(), "oc_ FORCE GAMEOVER, NO: he falls on")
			_w5m_settle(m)
			check(m.current_room != "_PalcF_9" and m._menus.gui_state == G.NONE, "oc_ into the next room")
			continue
		check(box and m._menus.gui_state == G.DEATH and not m._leaving.is_valid() and m._change_timer == t2,
			"oc_ FORCE GAMEOVER, YES: the CONTINUE screen")
		steps.call(4)
		m._menus.death_screen._cs_idx = DeathScreen.OPT_SAVE
		_w5m_tap(m, KEY_ENTER)
		for i in 300:
			if m.mode == 1 and m._change_timer == 0:
				break
			m._physics_process(0.0)
		check(m.mode == 1 and m._menus.gui_state == G.NONE and m._title != null, "oc_ SAVE & QUIT: the title")
		m._title.queue_free()
		m._title = null
	Player.lives = was[0]
	Player.xp = was[1]
	Player.death_count = was[2]
	SaveGame.cont_town = was[3]


## An ending that goes on to the title in the middle of the pump.
class TitleCaller extends Node2D:
	func tick(_pl: Player) -> void:
		remove_from_group("enemies")
		get_parent().goto_title()


func _sweep2_small_checks(m: Node) -> void:
	print("== bug sweep 2: small ones ==")
	# g_Room_Start.gml:686-709: a room without an Exit object sends him to _WestA_0000. The four exits
	# (rm_data_init_MazIs_A.gml:298, :314, rm_data_init_Town_A.gml:1289, :1303) name rooms nobody made.
	var lost := []
	for r in m.spawn_db.rooms:
		for e in m.spawn_db.rooms[r].get("exits", []):
			var to = e.get("goto")
			if to != null and str(to) != "OW" and not str(to).begins_with("_OvrwA") \
					and not m.spawn_db.rooms.has(m._dest_room(str(to))):
				_rr_enter(m, r)
				m._travel(e)
				_w5m_settle(m)
				lost.append([m.current_room, str(m._exit_enter.get("name", "")), m._leaving.is_valid()])
	check(lost.size() == 4 and lost.all(func(x): return x == ["_WestA_00", "_WestA_0000", false]),
		"s2_ exits into rooms that do not exist lead to the North Palace (got %s)" % [lost])

	# Input_GameTesting.gml:16-63 keyboard_check_pressed
	var state: bool = DevFlags.state
	DevFlags.state = true
	var n0 := _w5m_live("enemies")
	for i in 5:
		var ev := InputEventKey.new()
		ev.physical_keycode = KEY_B
		ev.pressed = true
		ev.echo = i > 0
		m._unhandled_key_input(ev)
	DevFlags.state = state
	check(_w5m_live("enemies") - n0 == 1, "s2_ a developer key held down acts once")

	# a room with an empty list of its own has no spawns, whatever its tile's owner has
	var wrong := []
	for r in m.spawn_db.rooms:
		var info: Dictionary = m.spawn_db.rooms[r]
		if info.has("spawns") and info.spawns.is_empty():
			for trig in ["_PRIO00", "_PRXM00"]:
				if not m._rando_spawn_row(r + trig).is_empty():
					wrong.append(r)
	check(wrong.is_empty(), "s2_ no rows for the randomizer from rooms without spawns (got %s)" % [wrong])

	# Audio_update_2.gml:61-73: the slow start belongs to the one sound that comes back
	var aset: String = AudioSets.current
	AudioSets.current = "_SteelCrescent3"
	m.stop_music()
	m._music_body_file = ""
	_rr_enter(m, "_WestA_44")
	if m._music_is_intro:
		m._on_intro_finished()
	m._music_interrupt_pos = 1.0
	m._resume_room_body()
	var slow: bool = m.music_player.volume_db < -20.0 and AudioSets.exc02_asset(m._music_body_file)
	m._play_music("_Title")
	var want := linear_to_db(OptionsMenu.mus_vol / 10.0 * m._music_body_vol)
	var vol := [m.music_player.volume_db]
	for i in 3:
		await process_frame
		vol.append(m.music_player.volume_db)
	check(slow and m.music_player.playing and vol.all(func(v): return is_equal_approx(v, want)),
		"s2_ the next track has its own volume from the start (got %s, want %.2f)" % [vol, want])
	AudioSets.current = aset
	m.stop_music()

	# Cutscene_GameEnd_1B_update.gml:572 goto_title_rm() inside the step: the rest of it has no Link
	_rr_enter(m, "_WestA_00")
	for i in 60:
		m._physics_process(0.0)
	var tc := TitleCaller.new()
	tc.add_to_group("enemies")
	m.add_child(tc)
	m._physics_process(0.0)
	check(m.mode == 1 and m.player == null and m._title != null, "s2_ from the pump to the title")
	tc.queue_free()
	m._title.queue_free()
	m._title = null
	# game-cli.md:87-98: pictures go beside the project, wherever that is
	check(m.shot_dir() == ProjectSettings.globalize_path("res://").trim_suffix("/").get_base_dir() + "/screenshots",
		"s2_ pictures go into the repo's screenshots folder (%s)" % m.shot_dir())
	check(m.soak_save_dir(PackedStringArray(["--rando-gen=5"])) == "user://soak_slots/",
		"s2_ --rando-gen makes its world in a folder of its own")


## update_Dialogue.gml:468, :504-509: _YB = pc.yb before the cast, then y = _YB - (Cucco_H >> 1):
## the cucco's feet are where Link's were, 16 below his top edge, and he stands still.
func _cucco_lesson_checks(m: Node) -> void:
	print("== bug sweep 2: the wise man makes a cucco ==")
	var was := [Player.spells_learned, Player.cucco_skills, Player.cucco2_acquired, Player.cucco2_active, Player.items]
	for c in [["_TownA_63", 1, 0], ["_EastA_71", 2, 8]]:       # room, ver, spells known
		Player.spells_learned = c[2]
		Player.cucco2_acquired = false
		Player.cucco2_active = false
		_rr_enter(m, c[0])
		for i in 60:
			m._physics_process(0.0)
		var man: NPC = null
		for e in get_nodes_in_group("enemies"):
			if e is NPC and e.is_wizard and not e.is_queued_for_deletion():
				man = e
		var pl: Player = m.player
		var feet: int = pl.yt + pl.hh()
		var got := [man != null and man.ver == c[1] and man.spell_id == 8, pl.ogr, pl.hh()]
		if man != null:
			man._lesson_ver = "A"
			pl.hspd = 16
			man._lesson_typed(pl)
			got += [pl.hh(), pl.yt + 16 - feet, int(pl.position.y) - pl.yt, pl.hspd, pl.vspd]
			for i in 20:
				m._physics_process(0.0)
			got += [pl.ogr, pl.yt + pl.hh() - feet]
		check(got == [true, 0, 32, 16, 0, 0, 0, 0, 0, 0],
			"cl_ %s: his feet stay on the ground (got %s)" % [c[0], got])
	Player.spells_active = 0
	Player.spells_learned = was[0]
	Player.cucco_skills = was[1]
	Player.cucco2_acquired = was[2]
	Player.cucco2_active = was[3]
	Player.items = was[4]


## Takes the boss away inside the object pump, where GM's bosses go.
class BossTaker extends Node2D:
	var boss: Node = null
	func tick(_pl: Player) -> void:
		if boss != null:
			boss.queue_free()
			boss = null


## update_GameObjectMgr.gml:9-31 steps dl_gob2, where the ArenaGate is (its parent is GOB2,
## GameObject_create.gml:101-119), before dl_gob1, where the boss is. So the gates answer the boss one
## step late, and the boss sees DONE in the step the gates get there (Boss_update_4.gml:7-11).
func _arena_gate_checks(m: Node) -> void:
	print("== bug sweep 2: the steps of the arena gates ==")
	_rr_enter(m, "_PalcA_D")
	for i in 60:
		m._physics_process(0.0)
	var boss: Node = null
	for e in get_nodes_in_group("boss"):
		if not e.is_queued_for_deletion():
			boss = e
	check(boss != null and boss.director.st == BossDirector.St.WAITING, "ag_ setup: a boss who waits")
	if boss == null:
		return
	boss.director.cam_x_override = float(boss.director.arena_x)
	m._physics_process(0.0)                              # step 0: Boss_update_start
	boss.director.cam_x_override = -1.0
	var g: ArenaGate = boss.director.gates[0]
	var wall := func() -> bool: return (m.world.solid[(g.door_y >> 3) * m.world.w + (g.xl >> 3)] & 1) != 0
	var S := ArenaGate.Sub
	var got := [g.sub_state == S.TRIG, wall.call(), m.player.pc_lock]
	m._physics_process(0.0)                              # step 1: the wall, timer (rows << 4) + 1
	got += [g.sub_state == S.CLOS, wall.call(), g.timer == (g.rows << 4) + 1, g.counter]
	m._physics_process(0.0)                              # step 2: the first piece
	got.append(g.counter)
	check(got == [true, false, true, true, true, true, 0, 1], "ag_ the gates shut from the step after the seal (got %s)" % [got])
	# CLSD at 1 + (rows << 4) + 1, DONE 8 later; the boss lets Link go in that step
	var n := 2
	while g.sub_state != S.DONE and n < 999:
		m._physics_process(0.0)
		n += 1
	check(n == (g.rows << 4) + 10 and not m.player.pc_lock and boss.director.st != BossDirector.St.SEALING,
		"ag_ shut after %d steps, and Link is free in the same one (got %d)" % [(g.rows << 4) + 10, n])

	var taker := BossTaker.new()
	taker.add_to_group("enemies")
	m.add_child(taker)
	taker.boss = boss
	m._physics_process(0.0)                              # step 0: the boss goes
	got = [g.sub_state == S.DONE]
	await process_frame
	m._physics_process(0.0)                              # step 1 (:47-51): timer 32
	got += [g.sub_state == S.DSTR, g.timer]
	for i in 31:
		m._physics_process(0.0)
	got += [wall.call(), g.state == ArenaGate.GState.NORMAL]
	m._physics_process(0.0)                              # step 33: open, timer 37
	got += [wall.call(), g.state == ArenaGate.GState.EXPLODE, g.timer, m.player.pc_lock]
	for i in 35:
		m._physics_process(0.0)
	got.append(g.is_queued_for_deletion())
	m._physics_process(0.0)                              # step 69: timer 1 (ArenaGateA_step.gml:6-13)
	got += [g.is_queued_for_deletion(), m._vlb_x]
	check(got == [true, true, 32, true, true, false, true, 37, true, false, true, -1],
		"ag_ and open 33 steps after the boss is gone, away after 69 (got %s)" % [got])
	taker.queue_free()
	m.player.pc_lock = false

class_name OWPlayer
extends Node2D
## Overworld Link: free 4-direction walking on the 16px-cell overworld,
## blocked by the _Solid layer grid. Sprite = skin atlas row 6 (8x16 walker,
## art at (28,24)-(36,40) in each 64x64 frame), palette-swapped like the PC.

# GM Overworld_Step movement (move_SYS = 1): a move-frame fires when
# !(g.counter1 & (move_spd - 1)) -- MOVE_SPD_1 = 1 (EVERY frame = 1.0 px/f),
# swamp tiles (tsrc 56-59) use MOVE_SPD_2 = 2 (every 2nd frame = 0.5 px/f).
# Positions are INTEGER pixels; the view scrolls 1px per move-frame with Link
# pinned at centre -- no float stepping (the old 0.75 float SPEED was both 25%
# slow and the source of the direction-switch camera hitch via floor() bias).

var pos := Vector2.ZERO       # top-left of the 16x16 cell body (integer px)
var moving := false
var rafting := false          # GM mot == MOT_RAFT
var sprite_idx := 0           # GM pc_sprite_idx
var slow := false             # swamp: half speed this step
var step_counter := 0         # GM pc_step_counter: ++ per move-frame, &255
# what the two encounter updates see: GM runs them inside Overworld_Step BEFORE
# pc_step_counter++ and flute_timer--; Main runs them after tick()
var enc_step_counter := 0
var enc_flute := false
var enc_warping := false              # Warp_is_warping before this frame's warp FSM
var enc_rafting := false              # mot before the arrival clears it
var enc_area_cell := Vector2i.ZERO    # pcrc at the head of the step (g.area_name)

# ---------------------------------------------------------------- FLUTE ----
# GM Overworld_Step.gml: Attack while standing still with ITM_FLUT plays the
# flute tune (:117-118,271-273,327-334); Link is frozen while flute_timer > 0
# (:10 _C1 gates movement, :348 gates the sprite update). At tune end exactly
# ONE of (:503-573): River-Devil banish on the FACED tile (:514-545), else
# Three-Eye-Rock palace reveal TWO rows south (:549-572). The flute-WARP lane
# (Overworld_Step:213-243 + the Warp FSM :420-511) is the randomizer-only path
# (g.Rando_FLUTE_WARPING const 1 + Magic held + quests _Warp_Qualified + any
# _Randomize_* setting) and is ported below (task #209 P5).
const ITM_FLUT := 0x10               # ZALiA.project.gmx:16161 (ITM_BOOT<<1)
const ITM_HAMM := 0x40               # ZALiA.project.gmx:16163 (ITM_CROS<<1)
const FLUTE_DURATION1 := 0x88 + 0x8  # =144 fallback, Overworld_Create.gml:217

var flute_timer := 0                 # tune frames left (Overworld_Create.gml:218)

# Session flute state (GM: global.OVERWORLD `dm` — persists across scenes, is
# NEVER written to the save file, and is reset back to defaults on town/dungeon
# transit by g_Room_Start.gml:610-649).
static var _flute_db := {}           # ow_flute.json
static var _flute_rd := {}           # owrc -> river-devil row
static var _flute_loaded := false
static var _flute_frames := 0        # cached round(sound_len*60)+8
static var _rd_state := {}           # owrc -> live River_Devil_State
static var _three_open := false     # ABAC_Open latch
static var _latched: Array = []      # applied tile swaps (reapply/reset)

# ---------------------------------------------------------------- WARP FLUTE ----
# GM Overworld_Step:213-243 (press) + :420-511 (FSM). Warp state ids
# (Overworld_Create:386-392, _i starts at 1): 0 idle then FLUTE..SPIN_DOWN.
const WARP_FLUTE := 1
const WARP_SPIN_UP := 2
const WARP_VANISH := 3
const WARP_OWRC_CHANGE := 4
const WARP_APPEAR := 5
const WARP_SPIN_DOWN := 6
const WARP_DURATION1 := 112          # Overworld_Create.gml:396
const WARP_DURATION2 := 64           # Overworld_Create.gml:397
const WARP_DURATION3 := 48           # Overworld_Create.gml:398
const WARP_TORNADO := "res://assets/sprites_all/spr_Tornado01/spr_Tornado01_0.png"   # 623
const WARP_PUFF := "res://assets/enemies/spr_pop01_3_0.png"     # 622 (_val is 0 or 1, :118-131)
const WARP_FLUTE_THEME := "_Warp_Flute"   # Overworld_Create.gml:394

var warp_state := 0                  # 0 idle; WARP_FLUTE..WARP_SPIN_DOWN
var warp_timer := 0                  # Warp_timer (FSM beat countdown)
var warp_owrc_cell := Vector2i.ZERO  # Warp_owrc as a cell (spin origin + move-cancel)
var warp_is_warping := false         # Warp_is_warping (committed at SPIN_UP end)
var warp_destination_num := 0        # Warp_destination_num, 1-based; 0 at each entry (Room_Start:29)
var warp_relocated := false          # one-frame: OWRC_CHANGE relocated the PC (Main reads)
# Destinations grid (Overworld_Create:414-461): [token, owrc-cell, label] in
# the fixed _Rauru.._Bulblin order. col1 = the VANILLA town cell
# (g.OWRC_TOWN_<T>1 = _OWRC_<town>01; S5 does NOT override it) — sourced from
# town_rando.json towns[token].owrc (extract_town_rando cross-checks the two).
static var _warp_dests: Array = []   # [ [token, owrc:int, label], ... ]
static var _warp_frames := 0         # cached round(_Warp_Flute len*60)+8
const _WARP_DEST_LABELS := [
	["_Rauru", "RAURU WOODS"], ["_Ruto", "RUTO MOUNTAINS"],
	["_Saria", "SARIA RIVER"], ["_Mido", "MIDO HARBOR"],
	["_Nabooru", "NABOORU FIELD"], ["_Darunia", "DARUNIA MOUNTAINS"],
	["_New_Kasuto", "HIDDEN TOWN"], ["_Old_Kasuto", "KASUTO RIVER"],
	["_Bulblin", "DRAGMIRE TOWN"]]

# ------------------------------------------------------------------ HAMMER ----
# GM Overworld_Step.gml:117-269: standing still (+_C1), a fresh Jump press with
# f.items&ITM_HAMM hammers the FACED tile INSTANTLY (no swing pose,
# Overworld_udp.gml:34). Ladder in checked order: New-Kasuto reveal (:144-161),
# _Forest_Hammer cells (:162-188), forest tile $30 (:189-195), boulders
# $60-$67 -> authored under-tile (:196-217), Boulder-Circle bookkeeping
# (:219-267). Session state below mirrors the GM dm `_Open` flags + the live
# dl_BoulderCircle_broke_order; the transit reset (g_Room_Start:605-649)
# restores everything EXCEPT the saved _Boulder_Circle_Complete.
static var _hammer_db := {}          # ow_hammer.json
static var _hammer_loaded := false
static var _nk_open := false         # dm[$95B8_Open] latch (session)
static var _fh_open := {}            # owrc -> _Open latch (forest-hammer cells)
static var _broke_order: Array = []  # dl_BoulderCircle_broke_order (list-idx+1)
static var _opened_world: Array = [] # ow_world cells we opened: {key, prev}

# ANARKHYA alternate overworld graphics (OPTIONS -> OTHER toggle; artwork by
# Anarkhya + Wyng). g.anarkhyaOverworld_enabled ships 0 (g_Create.gml:112) and
# is SESSION-ONLY: the toggle calls save_game_pref() but no anarkhya key exists
# in save/load_game_pref.gml.
static var anarkhya_enabled := false
# GM's dg_anarkhya grids live on the persistent OVERWORLD instance, so runtime
# event stamps survive CAVE transits and die on town/palace/file transit
# (g_Room_Start.gml:501-517 def-copy). The port rebuilds the layers pristine
# each OW entry, so live stamps latch here; ow_reset_session clears them.
static var _anark_latched: Array = []   # {clm, row, gid, detail}
# gid constants (Overworld_Create.gml:167-171)
const ANARK_GID_BOULDER := 371
const ANARK_GID_RUBBLE := 326
const ANARK_GID_PALACE := 497
const ANARK_GID_HOLE := 353
const ANARK_GID_NEWKAS := 288
# firstgid -> sheet, descending (Overworld_tile_change_3.gml:29-43 page map)
const _ANARK_BANKS := [[513, "ts_OverworldAnim01"], [257, "ts_Overworld_anark01"],
	[1, "ts_Overworld_anark02"]]

# typed overworld grid (GM dg_solid/dg_tsrc): 0 walk / 1 block / 2 boots-water
var typed_solid: PackedByteArray
var tsrc_tiles: PackedByteArray    # [tile, tileset] pairs, column-major
var grid_w := 256
var grid_h := 256


func _ready() -> void:
	# Overworld_Draw.gml:128-132: always PI_PC1, whatever ring or spell he has
	var mat := Player.make_palette_material()
	mat.set_shader_parameter("c_to", Player.palette_colors(0, false))
	material = mat
	# When the overworld's changes are undone is main._world_default (g_Room_Start.gml:431-518).
	# Here the changes still in force are drawn again: the L_OW_TSRC layer is rebuilt pristine
	# from ow_tsrc.json on every OW entry, while the shared ow_tiles/ow_solid buffers persist
	# on Main.
	var m := get_parent()
	if m != null and m.get("ow_tiles") != null:
		# GM g_Room_Start.gml:734-765 (_ROOM_C): the Boulder Circle re-arms on
		# EVERY overworld entry — before the latched-visual reapply so restored
		# boulders don't redraw smashed.
		circle_ow_entry(m.get("ow_tiles"), m.get("ow_solid"))
		for L in _latched:
			_ow_set_visual_cell(int(L.clm), int(L.row), int(L.tile), int(L.tset))
		# boots tile-change event, art side (Overworld_tile_change_2a:
		# dg_tsrc[member] <- $0580; Item_update_1.gml:50 pickup +
		# g_Room_Start.gml:623 transit re-apply)
		_boots_repaint(m.get("ow_tiles"), m.get("ow_solid"))
		_tile_changed = true
		_anark_entry()


## Typed walkability of an overworld cell (GM Overworld_Step:68-77): solid
## blocks; type 2 = a dg_ChangeTiles_Boots member (the 410 authored crossings,
## Overworld_tile_change_2a writes their dg_solid to 0 once the boots are
## owned) — passable only with the Boots (f.items & ITM_BOOT = 8, gmx:16160).
## All OTHER deep water is plain solid 1 even with boots (the W3 ocean-walk
## exploit fix — GM's OST_BOOTS $11/$12 branch is dead data, dg_solid_def
## holds only 0/1).
func cell_blocked(cx: int, cy: int) -> bool:
	if cx < 0 or cy < 0 or cx >= grid_w or cy >= grid_h or typed_solid.is_empty():
		return true
	var s := typed_solid[cx * grid_w + cy]     # column-major: clm*W + row
	if s == 0:
		return false
	if s == 2:
		return (Player.items & 8) == 0          # water: boots pass
	return true


## Swamp tiles (tsrc low byte 56..59) slow overworld travel to half speed.
func _swamp(cx: int, cy: int) -> bool:
	if tsrc_tiles.is_empty() or cx < 0 or cy < 0 or cx >= grid_w or cy >= grid_h:
		return false
	var t := int(tsrc_tiles[2 * (cx * grid_w + cy)])
	return t >= 56 and t <= 59


## Cell-committed movement (GM: dest_dist = one 16px cell; the step commits to
## the destination cell, pcrc updates on arrival). `arrived` is set on the frame
## the player lands on a new cell -- Main uses it to fire scene entry.
var _target := Vector2.INF
var arrived := false
# GM pc_dir: 1=R 2=L 4=D 8=U — inits RIGHT ($1, Overworld_Create.gml:160);
# updated from the held direction while standing (Overworld_Step:24-30), so it
# doubles as the flute/hammer faced-tile direction (:514-515 / :128-130).
var move_dir := 1
# GM pcrc: the COMMITTED cell — updates on step ARRIVAL (Overworld_Step:
# 395-402), so mid-step it stays the departure cell (unlike cell(), which
# rounds at the halfway point). The bait drop reads it (enc_spawn_update:255).
var pcrc_cell := Vector2i.ZERO


func tick() -> void:
	arrived = false
	RandoData.step_ow_tsrc()
	enc_area_cell = pcrc_cell
	# GM Overworld_Step:10 `_C1 = !dest_dist && !exit_owrc && !flute_timer` gates
	# both movement start and pc_dir updates — frozen while the tune plays.
	if _target == Vector2.INF and flute_timer == 0:
		var dir := Vector2.ZERO
		if GameInput.held & GameInput.R:
			dir = Vector2.RIGHT; move_dir = 1
		elif GameInput.held & GameInput.L:
			dir = Vector2.LEFT; move_dir = 2
		elif GameInput.held & GameInput.D:
			dir = Vector2.DOWN; move_dir = 4
		elif GameInput.held & GameInput.U:
			dir = Vector2.UP; move_dir = 8
		moving = dir != Vector2.ZERO
		if moving and not warp_is_warping:      # Overworld_Step.gml:31
			var c := cell()
			var dc := Vector2i(int(dir.x), int(dir.y))
			if not cell_blocked(c.x + dc.x, c.y + dc.y):
				_target = Vector2((c.x + dc.x) << 4, (c.y + dc.y) << 4)
				# :45-63: the cell being entered, and never while the biomes
				# are shuffled (RandoTSRC_active)
				slow = _swamp(c.x + dc.x, c.y + dc.y) \
					and not RandoData.ow_tsrc_active
	# Press handling while standing still (GM Overworld_Step:68 `!dest_dist &&
	# Input.pressedC`). NOT gated on flute_timer: the warp-flute re-press must
	# cycle destinations while the warp tune is still playing (Warp_state FLUTE,
	# flute_timer > 0). Movement above stays frozen during the tune.
	if _target == Vector2.INF:
		# HAMMER first: GM checks Jump before Attack (Overworld_Step:70-120 ->
		# f.items&ITM_HAMM + _C1). A move committed this frame wins (`!dest_dist`).
		# The effect is INSTANT (Overworld_udp.gml:34 keeps the walk sheet).
		if flute_timer == 0 and GameInput.jump_pressed and (Player.items & ITM_HAMM):
			_hammer()
		# FLUTE: Attack (B) pressed with the flute owned (:201-203). The qualified
		# warp lane vs the vanilla _Flute path is decided in _flute_attack.
		elif GameInput.attack_pressed and (Player.items & ITM_FLUT):
			_flute_attack()
	if flute_timer == 0:
		sprite_idx = _pick_sprite()
	enc_step_counter = step_counter
	enc_flute = flute_timer > 0
	enc_warping = warp_is_warping
	enc_rafting = rafting
	if _target != Vector2.INF:
		moving = true
		# GM move-frame: !(counter1 & (move_spd - 1)); move_spd 1 normal / 2 swamp
		var move_spd := 2 if slow else 1
		if (GameObj.gcounter1 & (move_spd - 1)) == 0:
			if not rafting:                     # :314 mot == MOT_WALK
				step_counter = (step_counter + 1) & 255
			var d := _target - pos
			pos += Vector2(signf(d.x), signf(d.y))   # 1px integer step
			if (dest_dist() & 15) == 0:
				pcrc_cell = cell()              # :297-304 once per 16 px
				refresh_tiles()                 # :873
			if pos == _target:
				_target = Vector2.INF
				rafting = false
				arrived = true                  # landed on a fresh cell
	# flute tune countdown; the effect fires the frame it reaches 0. GM
	# decrements every frame INCLUDING the press frame (Overworld_Step:503-507
	# runs after the press block :271-335), so a 144-frame tune shows 143 after
	# the press tick and lands the effect exactly on the 144th tick.
	if flute_timer > 0:
		flute_timer -= 1
		# Overworld_Step:364 — a WARP tune SUPPRESSES the river-devil/three-eye
		# effect (`!flute_timer && Warp_state != Warp_state_FLUTE`).
		if flute_timer == 0 and warp_state != WARP_FLUTE:
			_flute_effect()
	_warp_fsm()
	position = pos
	queue_redraw()


## GM `dest_dist`: a step is still under way after this frame's move.
func stepping() -> bool:
	return _target != Vector2.INF


## GM `dest_dist`: pixels left to the cell Link is heading for.
func dest_dist() -> int:
	if _target == Vector2.INF:
		return 0
	return absi(int(_target.x - pos.x)) + absi(int(_target.y - pos.y))


## Overworld_Step.gml:252-257: right / left / down / up, the same four on the
## raft, two frames each. The second frame covers the last 7 px of a step.
func _pick_sprite() -> int:
	var idx := [1, 2, 4, 8].find(move_dir) + (4 if rafting else 0)
	var left := dest_dist()
	return (idx << 1) + (1 if left > 0 and left < 8 else 0)


## Overworld_Step.gml:335-344: ride from the dock Link stands on to `to`.
func start_raft(to: Vector2i, dir: int) -> void:
	_target = Vector2(to.x << 4, to.y << 4)
	move_dir = dir
	rafting = true
	slow = false                          # MOVE_SPD_1


func cell() -> Vector2i:
	return Vector2i((int(pos.x) + 8) >> 4, (int(pos.y) + 8) >> 4)


func place_cell(c: Vector2i) -> void:
	pos = Vector2(c.x << 4, c.y << 4)
	position = pos
	pcrc_cell = c
	refresh_tiles()                       # Overworld_Room_Start.gml:109, Overworld_Step.gml:641


# ---------------------------------------------------------------- FLUTE ----

## bit_dir(pc_dir & $3) (bit_dir.gml: &$5 -> +1, &$A -> -1).
static func _dir_sign_x(d: int) -> int:
	if d & 1: return 1
	if d & 2: return -1
	return 0


## bit_dir(pc_dir & $C).
static func _dir_sign_y(d: int) -> int:
	if d & 4: return 1
	if d & 8: return -1
	return 0


static func _flute_load_db() -> void:
	if _flute_loaded:
		return
	_flute_loaded = true
	var f := ModFiles.open("res://data/ow_flute.json")
	if f == null:
		return
	var d = JSON.parse_string(f.get_as_text())
	if not (d is Dictionary):
		return
	_flute_db = d
	for r in _flute_db.get("river_devils", []):
		_flute_rd[int(r.owrc)] = r
		_rd_state[int(r.owrc)] = int(r.state)     # authored 1 (armed)
	var t = _flute_db.get("three_eye")
	_three_open = t != null and int(t.get("open", 0)) == 1   # authored 0


## Tune length in frames: GM `round(audio_sound_length(_INST) * room_speed) + 8`
## (Overworld_Step.gml:332, room_speed 60). = 144 for the shipped
## snd_Flute_Item_1a.wav (2.2629s), matching the GM fallback FLUTE_DURATION1
## = $88 + $8 = 144 (Overworld_Create.gml:217).
static func _flute_len_frames() -> int:
	if _flute_frames > 0:
		return _flute_frames
	_flute_frames = FLUTE_DURATION1
	var f := ModFiles.open("res://data/audio_themes.json")
	if f != null:
		var t = JSON.parse_string(f.get_as_text())
		var e = t.get("_Flute") if t is Dictionary else null
		if e != null and e.get("file") != null:
			var s = load("res://assets/sounds/" + str(e.file))
			if s != null:
				_flute_frames = int(round(s.get_length() * 60.0)) + 8
	return _flute_frames


func _flute_start() -> void:
	# GM Overworld_Step:330-332 — play the _Flute theme, freeze for the tune.
	if Svc.audio != null:
		Svc.audio.play("_Flute")
	flute_timer = _flute_len_frames()


# ---------------------------------------------------------------- WARP FLUTE ----

## GM Overworld_Step:206-211 — the qualified-warp gate: Rando_FLUTE_WARPING
## (const 1, g_Create:98) && Magic held && quests _Warp_Qualified && ANY of the
## four `_Randomize_*` settings (they load on any file, so read via SaveGame).
static func _warp_qualified() -> bool:
	if not GameInput.magic_held:
		return false
	if not SaveGame.has_quest("_Warp_Qualified"):
		return false
	return SaveGame.setting("_Randomize_Item_Locations") != 0 \
		or SaveGame.setting("_Randomize_Spell_Locations") != 0 \
		or SaveGame.setting("_Randomize_Dungeon_Locations") != 0 \
		or SaveGame.setting("_Randomize_Town_Locations") != 0


static func _warp_load_dests() -> void:
	if not _warp_dests.is_empty():
		return
	var owrc_by_token := {}
	var f := ModFiles.open("res://data/town_rando.json")
	if f != null:
		var d = JSON.parse_string(f.get_as_text())
		if d is Dictionary:
			for tk in d.get("towns", {}):
				owrc_by_token[str(tk)] = int(d["towns"][tk].get("owrc", 0))
	for row in _WARP_DEST_LABELS:
		_warp_dests.append([str(row[0]), int(owrc_by_token.get(str(row[0]), 0)),
			str(row[1])])


## Tune length for the warp flute: GM round(audio_sound_length(_Warp_Flute)*60)
## + 8 (Overworld_Step:222). Loaded from the _Warp_Flute audio theme.
static func _warp_flute_len_frames() -> int:
	if _warp_frames > 0:
		return _warp_frames
	_warp_frames = FLUTE_DURATION1
	var f := ModFiles.open("res://data/audio_themes.json")
	if f != null:
		var t = JSON.parse_string(f.get_as_text())
		var e = t.get(WARP_FLUTE_THEME) if t is Dictionary else null
		if e != null and e.get("file") != null:
			var s = load("res://assets/sounds/" + str(e.file))
			if s != null:
				_warp_frames = int(round(s.get_length() * 60.0)) + 8
	return _warp_frames


## Attack pressed with the flute owned (Overworld_Step:201-248): the qualified
## warp lane, else the vanilla _Flute path.
func _flute_attack() -> void:
	if _warp_qualified():
		# GM :213-243. The port OW avatar carries no lingering exit_owrc (an exit
		# tile flips the mode on arrival), so GM's `!exit_owrc` guard is a pass here.
		if warp_state == 0 or warp_state == WARP_FLUTE or warp_state == WARP_SPIN_UP:
			if warp_state == 0:
				if Svc.audio != null:
					Svc.audio.play(WARP_FLUTE_THEME)   # :221 Warp_FLUTE_THEME
				flute_timer = _warp_flute_len_frames() # :222
				warp_timer = flute_timer               # :223
				warp_owrc_cell = pcrc_cell             # :224 Warp_owrc = pcrc
				warp_state = WARP_FLUTE                 # :225
			_warp_cycle_destination()                  # :227-240 (every press)
	# vanilla flute (GM else if _C1 && !Warp_is_warping): _C1 includes !flute_timer.
	elif flute_timer == 0 and not warp_is_warping:
		_flute_start()


## GM Overworld_Step:227-240 — advance Warp_destination_num (1-based, wrap) to
## the next town whose `_Warp_Qualified<token>` is set; unqualified are SKIPPED.
func _warp_cycle_destination() -> void:
	_warp_load_dests()
	var count := _warp_dests.size()
	for _i in count:
		warp_destination_num += 1
		if warp_destination_num > count:
			warp_destination_num = 1
		var token: String = _warp_dests[warp_destination_num - 1][0]
		if SaveGame.has_quest("_Warp_Qualified" + token):
			break


## The Warp FSM (Overworld_Step:420-511): FLUTE → SPIN_UP → VANISH →
## OWRC_CHANGE → APPEAR → SPIN_DOWN → idle, GM durations. Each state holds until
## Warp_timer hits 0. The move-cancel commits the warp at SPIN_UP end ONLY when
## the PC never left the start cell (pcrc == Warp_owrc). OWRC_CHANGE relocates
## the PC to the destination's vanilla cell and flags warp_relocated so Main
## runs the bait/encounter resets (GM :480-487) and the black-screen gap.
func _warp_fsm() -> void:
	warp_relocated = false
	if warp_timer > 0:                    # :420-423
		warp_timer -= 1
	match warp_state:
		WARP_FLUTE:                       # :426-433
			if warp_timer > 0:
				return
			warp_timer = WARP_DURATION2
			warp_state = WARP_SPIN_UP
		WARP_SPIN_UP:                     # :434-445
			if warp_timer > 0:
				return
			if pcrc_cell == warp_owrc_cell:   # :439 (!exit_owrc = pass)
				warp_is_warping = true
			warp_timer = WARP_DURATION3
			warp_state = WARP_VANISH
		WARP_VANISH:                      # :446-464
			if warp_timer > 0:
				return
			if warp_is_warping:
				warp_timer = 32
				warp_state = WARP_OWRC_CHANGE
			else:
				_warp_reset()             # moved: cancel (:457-463)
		WARP_OWRC_CHANGE:                 # :465-491
			if warp_timer > 0:
				return
			_warp_load_dests()
			var idx := clampi(warp_destination_num - 1, 0, _warp_dests.size() - 1)
			var owrc := int(_warp_dests[idx][1])          # :472 destinations col1
			place_cell(Vector2i(owrc & 255, (owrc >> 8) & 255))
			warp_owrc_cell = pcrc_cell                    # :488 Warp_owrc = pcrc
			warp_relocated = true
			print("RANDO flute warp -> %s @$%04X" % [str(_warp_dests[idx][2]), owrc])
			warp_timer = WARP_DURATION3
			warp_state = WARP_APPEAR
		WARP_APPEAR:                      # :492-499
			if warp_timer > 0:
				return
			warp_timer = WARP_DURATION1
			warp_state = WARP_SPIN_DOWN
		WARP_SPIN_DOWN:                   # :500-510
			if warp_timer > 0:
				return
			_warp_reset()


func _warp_reset() -> void:            # Overworld_Step:505-509 / :458-462
	warp_owrc_cell = Vector2i.ZERO
	warp_destination_num = 0
	warp_is_warping = false
	warp_timer = 0
	warp_state = 0


## Tune end (Overworld_Step.gml:503-573): exactly ONE effect, river devil first.
func _flute_effect() -> void:
	_flute_load_db()
	var c := cell()
	var fx := c.x + _dir_sign_x(move_dir)   # :514 _pc_clm + _PC_DIR_SIGN_X
	var fy := c.y + _dir_sign_y(move_dir)   # :515
	var owrc := (fy << 8) | fx              # :516
	# (a) River-Devil banish on the FACED tile (:520-545)
	if int(_rd_state.get(owrc, 0)) != 0:    # :520 ..._River_Devil_State
		_rd_state[owrc] = 0                 # :522 — banished (session)
		if Svc.audio != null:
			Svc.audio.play("_Fanfare")      # :523 dk_Fanfare
		var rd: Dictionary = _flute_rd[owrc]
		# :527-535 — the authored under-tile (extractor resolved it; falls back
		# to TSRC_PATH02 / TSRC_BRDG1B $B3 per the River_Devil value)
		_ow_change_tile(fx, fy, int(rd.banish_tile), int(rd.banish_tset))
		# anarkhya DETAIL clears at the banished cell (Overworld_Step:392-396)
		_anark_set_cell(fx, fy, 0, true)
		print("FLUTE banish: river devil at ", fx, ",", fy)
		return
	# (b) Three-Eye-Rock palace reveal TWO rows south (:549-572)
	var t = _flute_db.get("three_eye")
	if t == null:
		return
	if (((c.y + 2) << 8) | c.x) == int(t.owrc) and not _three_open:   # :549-554
		if Svc.audio != null:
			Svc.audio.play("_Fanfare")      # :556
		_three_open = true                   # :558 dm[?hex_str(_owrc)+_Open] = 1
		# :562-564 — TSRC_PALA02+1 = $91 (palace w/ biome bg)
		_ow_change_tile(int(t.clm), int(t.row), int(t.palace_tile), int(t.palace_tset))
		_ow_open_world_cell(int(t.clm), int(t.row))
		# anarkhya DETAIL = palace at the revealed cell (Overworld_Step:407-415)
		_anark_set_cell(int(t.clm), int(t.row), ANARK_GID_PALACE, true)
		print("FLUTE reveal: Three-Eye-Rock palace at ", int(t.clm), ",", int(t.row))
	# neither target -> the tune just plays (no-op), matching GM


## GM Overworld_tile_change_1a: dg_tsrc <- tsrc, dg_solid <- 0 (the *solid arg
## defaults to 0, :18-22), and the drawn tile is replaced (:27-31). The buffers
## are SHARED with Main's ow_tiles/ow_solid, so walkability/swamp/biome all see
## the swap; the visual goes through the L_OW_TSRC TileMapLayer.
func _ow_change_tile(cx: int, cy: int, tile: int, tset: int) -> void:
	var i := cx * grid_w + cy
	var entry := {"clm": cx, "row": cy, "tile": tile, "tset": tset,
		"orig_tile": 0, "orig_tset": 0, "orig_solid": 0}
	if tsrc_tiles.size() >= 2 * i + 2:
		entry.orig_tile = int(tsrc_tiles[2 * i])
		entry.orig_tset = int(tsrc_tiles[2 * i + 1])
		tsrc_tiles[2 * i] = tile
		tsrc_tiles[2 * i + 1] = tset
	if typed_solid.size() > i:
		entry.orig_solid = int(typed_solid[i])
		typed_solid[i] = 0
	_latched.append(entry)
	_ow_set_visual_cell(cx, cy, tile, tset)


func _ow_layer() -> TileMapLayer:
	if get_parent() == null:
		return null
	return get_parent().find_child("L_OW_TSRC", true, false) as TileMapLayer


var _tile_changed := false
var _mixed := false                   # the setting changed on this visit: anew at each step


## Overworld_refresh_tiles.gml:26-105: the cells around Link anew from dg_tsrc, through the
## biome map while it is active. The layer holds the whole overworld as Overworld_Room_Start
## found it, so this is needed after a change only.
func refresh_tiles() -> void:
	var tml := _ow_layer()
	if tml == null:
		return
	if bool(tml.get_meta("ow_tsrc", false)) != RandoData.ow_tsrc_active:
		_mixed = true
	if not (_tile_changed or _mixed):
		return
	for cx in range(maxi(0, pcrc_cell.x - 18), mini(grid_w, pcrc_cell.x + 19)):
		for cy in range(maxi(0, pcrc_cell.y - 12), mini(grid_h, pcrc_cell.y + 13)):
			var i := 2 * (cx * grid_w + cy)
			if i + 1 >= tsrc_tiles.size():
				continue
			var v := (int(tsrc_tiles[i + 1]) << 8) | int(tsrc_tiles[i])
			var rv := RandoData.ow_tsrc_remap(v)
			v = v if rv < 0 else rv
			_ow_set_visual_cell(cx, cy, v & 255, v >> 8, tml)
	_tile_changed = false


func _ow_set_visual_cell(cx: int, cy: int, tile: int, tset: int, tml := _ow_layer()) -> void:
	_tile_changed = true
	if tml == null:
		return
	# same per-cell sheet pick as SceneLoader._add_ow_tsrc_layer (4 = static
	# ts_Overworld_1, 5 = animated water)
	var r: Array = TileDB.resolve("ts_Overworld_1" if tset == 4 else "ts_OverworldAnim01", true)
	if int(r[0]) < 0:
		return
	var cols := int(r[1])
	@warning_ignore("integer_division")
	tml.set_cell(Vector2i(cx, cy), int(r[0]), Vector2i(tile % cols, tile / cols))


## Reveal also opens the room entrance: GM writes dm[?owrc+_Open]=1 (flute
## :558, hammer :148/:180), read back by the leave-overworld gate
## (Overworld_Step:481). The port's gate is ow_world.cells[key].open
## (Main._check_ow_exits) — a live Dictionary. The previous value is recorded
## so the transit reset can restore _Open -> _Open_Default (g_Room_Start:
## 627-640, "So that Palace 6 and New Kasuto don't stay 'Open'").
func _ow_open_world_cell(cx: int, cy: int) -> void:
	if not is_inside_tree() or get_parent() == null:
		return
	var w = get_parent().get("ow_world")
	if w is Dictionary:
		var wc = w.get("cells", {}).get("%d,%d" % [cx, cy])
		if wc != null:
			_opened_world.append({"cell": wc, "prev": int(wc.get("open", 0))})
			wc["open"] = 1


## g_Room_Start.gml:439-518 (main._world_default says when): restore the swapped
## cells (dg_tsrc/dg_solid <- defaults, :441-442), _Open -> _Open_Default
## (:447-463 — covers the flute Three-Eye reveal AND the hammer New-Kasuto /
## hidden-house reveals), and re-arm every indexed River_Devil_State to 1
## (:464-474). The boots event re-applies right after (:443-446) — handled by
## _boots_repaint at OW entry.
## Pass the live buffers to restore into (omit for probe static hygiene).
static func ow_reset_session(tiles := PackedByteArray(),
		solid := PackedByteArray()) -> void:
	_flute_load_db()
	for L in _latched:
		var i: int = int(L.clm) * 256 + int(L.row)   # OW is fixed 256x256 ($100)
		if tiles.size() >= 2 * i + 2:
			tiles[2 * i] = int(L.orig_tile)
			tiles[2 * i + 1] = int(L.orig_tset)
		if solid.size() > i:
			solid[i] = int(L.orig_solid)
	_latched.clear()
	# :475-500, Rando_RauruPass_VER 3: with the items shuffled there is no boulder on the pass
	# north of Rauru; the cave there asks for the glove instead (Rando_can_traverse_RauruPass.gml)
	_hammer_load_db()
	if SaveGame.setting("_Randomize_Item_Locations") and _hammer_db.has("rauru_pass"):
		_put_cell(tiles, solid, _hammer_db.rauru_pass[0], _hammer_db.rauru_pass[1], 213, 0)
	for r in _flute_db.get("river_devils", []):
		_rd_state[int(r.owrc)] = 1                   # :647 — unconditional re-arm
	var t = _flute_db.get("three_eye")
	_three_open = t != null and int(t.get("open", 0)) == 1
	# hammer session latches (_Open -> _Open_Default; broke order dies with the
	# session — it also clears on every OW entry, g_Room_Start:752)
	_nk_open = false
	_fh_open.clear()
	_broke_order.clear()
	for ent in _opened_world:
		ent.cell["open"] = int(ent.prev)             # restore _Open_Default
	_opened_world.clear()
	# anarkhya def-copy (g_Room_Start.gml:501-504): live grids <- defaults; the
	# port's layers rebuild pristine per entry, so dropping the latch suffices
	_anark_latched.clear()


## One cell of the live terrain, with a tile of tileset 4, until the next ow_reset_session
static func _put_cell(tiles: PackedByteArray, solid: PackedByteArray, cx: int, cy: int, tile: int, wall: int) -> void:
	var i := cx * 256 + cy
	if tiles.size() < 2 * i + 2 or solid.size() <= i \
			or (tiles[2 * i] == tile and tiles[2 * i + 1] == 4 and solid[i] == wall):
		return
	_latched.append({"clm": cx, "row": cy, "tile": tile, "tset": 4,
		"orig_tile": int(tiles[2 * i]), "orig_tset": int(tiles[2 * i + 1]), "orig_solid": int(solid[i])})
	tiles[2 * i] = tile
	tiles[2 * i + 1] = 4
	solid[i] = wall


## g_Room_Start.gml:558-583, at the start of every room and of the overworld: two caves are there for the item
## shuffle only. Without it both are shut, and one is a mountain; the other is under the boulder at Rauru.
static func shut_shuffle_exits(tiles: PackedByteArray, solid: PackedByteArray, world: Dictionary) -> void:
	if SaveGame.setting("_Randomize_Item_Locations"):
		return
	_hammer_load_db()
	var cells: Dictionary = world.get("cells", {})
	for k: String in cells:
		var e: Dictionary = cells[k]
		if not e.get("rando", false):
			continue
		var c := Vector2i(int(k.get_slice(",", 0)), int(k.get_slice(",", 1)))
		var pass_at: Array = _hammer_db.get("rauru_pass", [-1, -1])
		if c != Vector2i(pass_at[0], pass_at[1]):
			_put_cell(tiles, solid, c.x, c.y, 16, 1)
		if int(e.open) != 0:
			_opened_world.append({"cell": e, "prev": int(e.open)})
			e.open = 0


static func flute_three_eye_is_open() -> bool:
	return _three_open


# ------------------------------------------------------------------ HAMMER ----

static var _fh_by_owrc := {}                 # owrc -> forest-hammer row
static var _boulder_by_owrc := {}            # owrc -> boulder row


static func _hammer_load_db() -> void:
	if _hammer_loaded:
		return
	_hammer_loaded = true
	var f := ModFiles.open("res://data/ow_hammer.json")
	if f == null:
		return
	var d = JSON.parse_string(f.get_as_text())
	if not (d is Dictionary):
		return
	_hammer_db = d
	for r in _hammer_db.get("forest_hammer", []):
		_fh_by_owrc[int(r.owrc)] = r
	for b in _hammer_db.get("boulders", []):
		_boulder_by_owrc[int(b.owrc)] = b


## The hammer ladder (Overworld_Step.gml:117-269), faced tile = pc cell +
## pc_dir sign (:128-130, &$FF wrap). Checked order: New Kasuto (a), the
## _Forest_Hammer cells (b), forest $30 (c), boulders $60-$67 (d) with the
## Boulder-Circle bookkeeping (e). No P-bags/XP/drops — the reveals ARE the
## reward. Sounds per branch cited inline.
func _hammer() -> void:
	_hammer_load_db()
	var c := cell()                              # standing still -> == pcrc
	var fx := (c.x + _dir_sign_x(move_dir)) & 255
	var fy := (c.y + _dir_sign_y(move_dir)) & 255
	var owrc := (fy << 8) | fx
	var i := fx * grid_w + fy
	var t := int(tsrc_tiles[2 * i]) if tsrc_tiles.size() >= 2 * i + 2 else -1
	# (a) New Kasuto (:144-161): marker cell + !_Open -> town tile $0472
	var nk: Dictionary = _hammer_db.get("new_kasuto", {})
	if owrc == int(nk.get("owrc", -1)):
		if not _nk_open:
			_nk_open = true                      # dm[hex+_Open] = 1 (:148)
			_ow_change_tile(fx, fy, int(nk.town_tile), int(nk.town_tset))  # :149-150
			_ow_open_world_cell(fx, fy)          # exit gate reads _Open (:481)
			if Svc.audio != null:
				Svc.audio.play("_BlockBreak")    # :151 dk_BlockBreak
				Svc.audio.play("_Fanfare")       # :152 dk_Fanfare
			# anarkhya BASE = town (Overworld_Step:100-104)
			_anark_set_cell(fx, fy, ANARK_GID_NEWKAS, false)
			print("HAMMER: New Kasuto revealed at ", fx, ",", fy)
		return
	# (b) _Forest_Hammer cells (:162-188): switch on the authored value
	var fh = _fh_by_owrc.get(owrc)
	if fh != null:
		if int(fh.value) == 0x0101:              # case $0101 (:177-186)
			if not _fh_open.get(owrc, false):
				_fh_open[owrc] = true            # dm[hex+_Open] = 1 (:180)
				if Svc.audio != null:
					Svc.audio.play("_Secret")    # :182 STR_Secret jingle
				_ow_change_tile(fx, fy, int(fh.house_tile), int(fh.house_tset))  # $EF (:181)
				_ow_open_world_cell(fx, fy)
				if Svc.audio != null:
					Svc.audio.play("_BlockBreak")   # :184
				print("HAMMER: hidden house revealed at ", fx, ",", fy)
		else:                                    # default (:171-175): grass
			_ow_change_tile(fx, fy, 0x20, 4)     # (4<<8)|TSRC_GRAS01
			if Svc.audio != null:
				Svc.audio.play("_BlockBreak")
		return
	# (c) forest: tsrc low byte == TSRC_TREE01 $30 EXACTLY (:189-195; the
	# $31-$33 tree variants do NOT smash)
	if t == 0x30:
		_ow_change_tile(fx, fy, 0x20, 4)         # $0420 field (:192)
		if Svc.audio != null:
			Svc.audio.play("_BlockBreak")        # :194
		return
	# (d) boulders: tsrc low byte in [$60..$67] (:196-217) -> authored
	# under-tile (dm _TSRC_Under_Boulder) else default (4<<8)|TSRC_PATH03 $D5
	if t >= 0x60 and t <= 0x67:
		var b = _boulder_by_owrc.get(owrc)
		var ut := int(b.under_tile) if b != null else 0xD5
		var us := int(b.under_tset) if b != null else 4
		_ow_change_tile(fx, fy, ut, us)          # :200-201
		if Svc.audio != null:
			Svc.audio.play("_BlockBreak")        # :202
		# anarkhya DETAIL = rubble, or clear for a circle boulder (they respawn
		# every entry so no rubble is left behind) — Overworld_Step:143-155
		var in_circle := false
		for o in _hammer_db.get("circle", {}).get("owrcs", []):
			if int(o) == owrc:
				in_circle = true
				break
		_anark_set_cell(fx, fy, 0 if in_circle else ANARK_GID_RUBBLE, true)
		print("HAMMER: boulder smashed at ", fx, ",", fy, " under=$%02X/%d" % [ut, us])
		_circle_break(owrc)                      # (e)
	# no branch matched: the press does nothing (no sound) — GM falls through


## (e) Boulder-Circle bookkeeping (Overworld_Step:219-267): gated on the SAVED
## _Boulder_Circle_Complete (:220); each circle boulder appends its
## list-index+1 (compass order N..NW) to broke_order (:223); at EXACTLY 8
## breaks (:225) the sequence is compared to the save-shuffled
## _Boulder_Circle_OrderNN (:228-238); on a match Complete=1 (saved, :242) and
## the CENTRE cell swaps to the walkable hole $04C8 + "_Secret" (:240-256).
## A wrong 8-sequence stays >8 for the rest of the visit (never re-compared);
## everything re-arms on the next OW entry (g_Room_Start:734-765).
func _circle_break(owrc: int) -> void:
	if SaveGame.has_quest("_Boulder_Circle_Complete"):
		return
	var owrcs: Array = _hammer_db.get("circle", {}).get("owrcs", [])
	var idx := -1
	for j in owrcs.size():
		if int(owrcs[j]) == owrc:
			idx = j
			break
	if idx == -1:
		return
	_broke_order.append(idx + 1)                 # :223 (list-index+1)
	if _broke_order.size() != 8:                 # :225 — EXACTLY 8
		return
	var want: Array = SaveGame.boulder_order_arr()
	for j in 8:
		if j >= want.size() or int(want[j]) != int(_broke_order[j]):
			return                               # :232-237 — wrong order: no-op
	SaveGame.set_quest("_Boulder_Circle_Complete")   # :242 (SAVED)
	var cc: Dictionary = _hammer_db.get("circle", {})
	_ow_change_tile(int(cc.center_clm), int(cc.center_row),
		int(cc.center_tile), int(cc.center_tset))    # $C8/4 walkable (:254-255)
	# anarkhya BASE centre = hole (Overworld_Step:189-193)
	_anark_set_cell(int(cc.center_clm), int(cc.center_row), ANARK_GID_HOLE, false)
	if Svc.audio != null:
		Svc.audio.play("_Secret")                # :256
	print("HAMMER: boulder circle complete — hole at ",
		int(cc.center_clm), ",", int(cc.center_row))


## GM g_Room_Start.gml:734-765 (_ROOM_C): on EVERY overworld entry the 8
## circle boulders restore to defaults (:739-744) and broke_order clears
## (:752) — the order must be completed in ONE overworld visit; while
## _Boulder_Circle_Complete the centre hole re-applies (:753-758) — the one
## PERSISTENT hammer effect. Restores via the latch entries (their orig_*
## fields ARE the authored defaults) so no default-grid copy is needed.
func circle_ow_entry(tiles: PackedByteArray, solid: PackedByteArray) -> void:
	_hammer_load_db()
	var cc: Dictionary = _hammer_db.get("circle", {})
	var members := {}
	for o in cc.get("owrcs", []):
		members[int(o)] = true
	# the centre is restored alongside when not complete (GM can't have a
	# non-default centre without Complete; guards a mid-run save swap)
	if not SaveGame.has_quest("_Boulder_Circle_Complete"):
		members[int(cc.get("center_owrc", -1))] = true
	for j in range(_latched.size() - 1, -1, -1):
		var L: Dictionary = _latched[j]
		if not members.has((int(L.row) << 8) | int(L.clm)):
			continue
		var i: int = int(L.clm) * 256 + int(L.row)
		if tiles.size() >= 2 * i + 2:
			tiles[2 * i] = int(L.orig_tile)
			tiles[2 * i + 1] = int(L.orig_tset)
		if solid.size() > i:
			solid[i] = int(L.orig_solid)
		_latched.remove_at(j)
	_broke_order.clear()                         # :752
	if SaveGame.has_quest("_Boulder_Circle_Complete"):
		# the hole writes the PASSED buffers (at _ready the instance buffers
		# aren't assigned yet) + latches so a transit reset restores it — the
		# next OW entry re-applies it here, mirroring GM's every-entry write
		var czx := int(cc.get("center_clm", 0))
		var czy := int(cc.get("center_row", 0))
		var i2 := czx * 256 + czy
		if tiles.size() >= 2 * i2 + 2 and int(tiles[2 * i2]) != int(cc.center_tile):
			_latched.append({"clm": czx, "row": czy,
				"tile": int(cc.center_tile), "tset": int(cc.center_tset),
				"orig_tile": int(tiles[2 * i2]), "orig_tset": int(tiles[2 * i2 + 1]),
				"orig_solid": int(solid[i2]) if solid.size() > i2 else 0})
			tiles[2 * i2] = int(cc.center_tile)
			tiles[2 * i2 + 1] = int(cc.center_tset)
			if solid.size() > i2:
				solid[i2] = 0
			_ow_set_visual_cell(czx, czy, int(cc.center_tile), int(cc.center_tset))


# ------------------------------------------------------------------- BOOTS ----

static var _boots_db: Array = []             # ow_boots.json cells
static var _boots_loaded := false


static func _boots_load_db() -> void:
	if _boots_loaded:
		return
	_boots_loaded = true
	var f := ModFiles.open("res://data/ow_boots.json")
	if f == null:
		return
	var d = JSON.parse_string(f.get_as_text())
	if d is Dictionary:
		_boots_db = d.get("cells", [])


## GM Overworld_tile_change_2a("BOOTS01") — the ART side: dg_tsrc[member] <-
## $0580 for all 411 authored cells (walkability is the query-time type-2 test
## in cell_blocked). Visually this only changes the $8996 outlier — an
## authored land tile the event repaints as deep water. Idempotent; runs at
## every OW entry once the boots are owned (GM: Item_update_1.gml:50 pickup +
## g_Room_Start.gml:623 transit re-apply).
func _boots_repaint(tiles: PackedByteArray, solid: PackedByteArray) -> void:
	if (Player.items & 8) == 0:                  # ITM_BOOT (gmx:16160)
		return
	_boots_load_db()
	for cdat in _boots_db:
		var i: int = int(cdat.clm) * 256 + int(cdat.row)
		if tiles.size() >= 2 * i + 2 \
				and (int(tiles[2 * i]) != int(cdat.tile) or int(tiles[2 * i + 1]) != int(cdat.tset)):
			# undone with the rest: another file may have no boots (g_Room_Start.gml:441-446)
			_latched.append({"clm": int(cdat.clm), "row": int(cdat.row),
				"tile": int(cdat.tile), "tset": int(cdat.tset),
				"orig_tile": int(tiles[2 * i]), "orig_tset": int(tiles[2 * i + 1]),
				"orig_solid": int(solid[i]) if solid.size() > i else 0})
			tiles[2 * i] = int(cdat.tile)
			tiles[2 * i + 1] = int(cdat.tset)
			_ow_set_visual_cell(int(cdat.clm), int(cdat.row), int(cdat.tile), int(cdat.tset))


# --------------------------------------------------------------- ANARKHYA ----

## Paint one cell of an anarkhya TileMapLayer from a Tiled gid (runtime stamps
## carry no flip bits; gid 0 = erase, matching tile_change_3's CHANGE -1 path).
static func _anark_paint(tml: TileMapLayer, cx: int, cy: int, gid: int) -> void:
	if gid <= 0:
		tml.erase_cell(Vector2i(cx, cy))
		return
	for b in _ANARK_BANKS:
		if gid >= int(b[0]):
			var r: Array = TileDB.resolve(str(b[1]), true)
			if int(r[0]) >= 0:
				var local: int = gid - int(b[0])
				var cols := int(r[1])
				@warning_ignore("integer_division")
				tml.set_cell(Vector2i(cx, cy), int(r[0]), Vector2i(local % cols, local / cols))
			return


## The GM runtime mirror (Overworld_tile_change_3 + a dg_anarkhya grid write).
## Event mirrors (latch=true) are gated MAIN && enabled exactly like GM
## (Overworld_Step:100/143/189/392/411) — while the option is OFF the grids go
## stale, GM verbatim. Entry stamps/replays (latch=false) run regardless: GM's
## room-start grid writes are gated on MAIN only (g_Room_Start:501-517/538-554).
func _anark_set_cell(cx: int, cy: int, gid: int, detail := true, latch := true) -> void:
	if latch:
		if not anarkhya_enabled:
			return
		_anark_latched.append({"clm": cx, "row": cy, "gid": gid, "detail": detail})
	if not is_inside_tree() or get_parent() == null:
		return
	var tml := get_parent().find_child("L_OW_ANARK2" if detail else "L_OW_ANARK1", true, false)
	if tml is TileMapLayer:
		_anark_paint(tml, cx, cy, gid)


## Per-OW-entry anarkhya grid state (the layers rebuild pristine each entry):
## 1. every dg_boulders cell stamps DETAIL = BOULDER (init_data_anarkhya:69-77
##    stamps the def grid once at boot; def-copy restores them on transit);
## 2. the latched runtime mirrors replay (cave-transit persistence — GM's
##    grids simply persist on the OVERWORLD instance);
## 3. the circle cells re-stamp BOULDER every entry (g_Room_Start:538-541),
##    overriding any latched circle rubble — GM's every-entry circle re-arm;
## 4. circle complete -> BASE centre = HOLE (g_Room_Start:551-554).
## The BOOTS override pass (g_Room_Start:505-516) is skipped: the shipped JSON
## has no BOOTS layer, so dg_anarkhya_tsrc_boots is always empty.
func _anark_entry() -> void:
	if get_parent() == null \
			or not (get_parent().find_child("L_OW_ANARK1", true, false) is TileMapLayer):
		return
	_hammer_load_db()
	for owrc in _boulder_by_owrc:
		_anark_set_cell(int(owrc) & 255, (int(owrc) >> 8) & 255,
			ANARK_GID_BOULDER, true, false)
	for L in _anark_latched:
		_anark_set_cell(int(L.clm), int(L.row), int(L.gid), bool(L.detail), false)
	var cc: Dictionary = _hammer_db.get("circle", {})
	for o in cc.get("owrcs", []):
		_anark_set_cell(int(o) & 255, (int(o) >> 8) & 255,
			ANARK_GID_BOULDER, true, false)
	if SaveGame.has_quest("_Boulder_Circle_Complete"):
		_anark_set_cell(int(cc.get("center_clm", 0)), int(cc.get("center_row", 0)),
			ANARK_GID_HOLE, false, false)


func _draw() -> void:
	# Overworld_udp.gml:7-13: image 96 | (pc_sprite_idx & 15) of the skin (row 6, 16 a row),
	# origin (32,32) on the cell's centre, PC_draw_YOFF = -2
	if warp_owrc_cell != pcrc_cell or not (warp_state in [WARP_VANISH, WARP_OWRC_CHANGE, WARP_APPEAR]):
		draw_texture_rect_region(PCSkins.texture(), Rect2(8 - 32, 8 - 32 - 2, 64, 64),
			Rect2((sprite_idx & 15) * 64, 6 * 64, 64, 64))
	_draw_warp()


## Overworld_udp.gml:40-137: the whirlwind over the cell where the flute was played, mirrored
## faster and faster, the destination's name above it, and a puff as Link goes and comes.
func _draw_warp() -> void:
	if warp_state == 0:
		return
	var mid := Vector2(warp_owrc_cell * 16) - position + Vector2(8, 8)
	var t := warp_timer
	var spin := false
	var bit := 8                                 # which bit of the timer mirrors it
	match warp_state:
		WARP_FLUTE:
			spin = (flute_timer & 1) != 0
			t = flute_timer
			bit = 16
		WARP_SPIN_UP:
			spin = true
			bit = 1 if t < 8 else (2 if t < 20 else (4 if t < 40 else 8))
		WARP_SPIN_DOWN:
			spin = t > 24 or (t & 1) != 0
			bit = 1 if t > WARP_DURATION1 - 12 else (2 if t > WARP_DURATION1 - 36
				else (4 if t > WARP_DURATION1 - 64 else 8))
		WARP_VANISH:
			if t > WARP_DURATION3 - 16:
				draw_texture(Palette.recolored(WARP_PUFF, Palette.GUI1), mid - Vector2(4, 4))
		WARP_APPEAR:
			if t < 16:
				draw_texture(Palette.recolored(WARP_PUFF, Palette.GUI1), mid - Vector2(4, 4))
	if not spin:
		return
	var tex := Palette.recolored(WARP_TORNADO, Palette.flash_colors((warp_timer >> 2) & 3))
	draw_set_transform(mid, 0.0, Vector2(1 if t & bit else -1, 1))
	draw_texture(tex, Vector2(-8, -8))
	draw_set_transform(Vector2.ZERO)
	if warp_state != WARP_SPIN_DOWN and not _warp_dests.is_empty():
		var idx := clampi(warp_destination_num - 1, 0, _warp_dests.size() - 1)
		var lbl: String = str(_warp_dests[idx][2])
		UIFont.draw(self, mid.x - lbl.length() * 4, mid.y - 18, lbl)

class_name CutsceneSariaBridge
extends Node
## QP5 -- the Saria-river bridge (GM Cutscene_SariaBridge_init/_update +
## cutscene_build_bridge_1.gml). Lays a walkway across the river gap once the PC
## approaches, gated on the `_Bridge_Qualified` flag the Riverman (NPC_9 v2) arms
## when shown Bagu's note (update_Dialogue_1a.gml:173-180).
##
## GM spawns it via `data_spawn_cutscene(Cutscene_SariaBridge,...)` in the bridge
## room _TownA_06 (rm_data_init_Town_A.gml:354; port tile TownA_004 = room _TownA_6).
## Here an NPC in that room spawns + drives it (npc.gd._tick_bridge_cutscene) since
## the port has no scene-level cutscene registry.
##
## The bridge is a single-plank walkway: railing on top (art $B0, non-solid) over a
## plank (art $A0, one-way solid 2) -- cutscene_build_bridge_1.gml:113-114. With a
## gap wider than $10 columns it builds from BOTH ends toward the middle (init:37-41),
## one column per 8 frames (SPEED 3), PC locked until it completes.

const BG := "ts_Man_made_1a_WRB"    # cutscene_build_bridge_1:76 (_TS default)
const TSRC_TOP := 0xB0              # :79 railings (top half)
const TSRC_BTM := 0xA0              # :82 plank    (bottom half, new graphic)
const SPEED := 3                    # Cutscene_SariaBridge_init:47 -> 1 column / 8 frames
const PROX_CLMS := 8               # cutscene_build_bridge_1:16 (PC proximity to water edge)

var world: TileWorld = null
var clm_l := 0
var clm_r := 0
var row := 0
var clms := 0
var dir := 0                        # 0 = both ends meet in middle; 1/-1 = one end
var cutscene := false               # g.cutscene (build in progress)
var cutscene_ctr := 0               # g.cutscene_ctr
var built := false


func setup(tw: TileWorld) -> void:
	world = tw
	_scan_span()


## Cutscene_SariaBridge_init river scan (init:15-41), adapted to the port's shared
## solid grid (GM's is camera-view-clamped; the port bridge is a single fixed room so
## the full-grid scan yields the same span). ROW = the top-most solid row (the bank
## surface / walkway); CLM_L..CLM_R = the interior non-solid run flanked by the two
## banks (the river gap). CLMS > $10 -> DIR=0, build from both ends (init:37-41).
func _scan_span() -> void:
	if world == null or world.w <= 0 or world.h <= 0:
		return
	var w := world.w
	var h := world.h
	var sol := world.solid
	var r := -1
	for y in h:
		for x in w:
			if sol[y * w + x] != 0:
				r = y
				break
		if r >= 0:
			break
	if r < 0:
		return
	row = r
	var x2 := 0
	while x2 < w:
		if sol[r * w + x2] == 0:
			var s := x2
			while x2 < w and sol[r * w + x2] == 0:
				x2 += 1
			if s > 0 and x2 - 1 < w - 1:      # interior gap (flanked by both banks)
				clm_l = s
				clm_r = x2 - 1
				clms = clm_r - clm_l + 1
				break
		else:
			x2 += 1
	# init:37-41 -- a gap wider than $10 columns builds from both ends. (This bridge's
	# gap is 32 columns, so DIR is always 0; the one-end branch is for completeness.)
	dir = 0 if clms > 0x10 else 1


## cutscene_build_bridge_1 + Cutscene_SariaBridge_update, one frame. Gated on the
## `_Bridge_Qualified` flag; COND==2 (init_mod_control_props.gml:141 default) waits
## for the PC to enter the proximity band before the build starts, then runs to
## completion with the PC locked, laying 1 column every 8 frames from both ends.
func tick(player) -> void:
	if built or world == null or player == null or clms <= 0:
		return
	if not SaveGame.has_quest("_Bridge_Qualified"):    # BUILD_QUAL_DK (cutscene_build_bridge_1:4)
		return
	var pcx: int = player.xl + 8                        # PC centre x (GM global.pc.x)
	if not cutscene:
		# :12-23 -- COND==2 proximity gate, only checked before the build has begun.
		var band_xl := (clm_l - PROX_CLMS) << 3
		var band_dist := (clms + (PROX_CLMS << 1)) << 3
		if pcx < band_xl or pcx > band_xl + band_dist:
			return
		# :27-30 (g.counter1 & _TIMING) + 1: in step with the game's clock
		cutscene_ctr = (GameObj.gcounter1 & ((1 << SPEED) - 1)) + 1
	else:
		cutscene_ctr += 1                               # :61
	cutscene = true                                     # :63
	player.pc_lock = true                               # Cutscene_SariaBridge_update:10 (PC_LOCK_ALL)
	if cutscene_ctr & ((1 << SPEED) - 1):               # :66 act only on every (1<<SPEED)th frame
		return
	var count1 := cutscene_ctr >> SPEED                 # :98
	var count2 := 1                                     # :99-100
	if dir == 0 and ((clms & 1) == 0 or count1 < (clms >> 1)):
		count2 += 1
	var y := row << 3
	var xl2 := (clm_l + (count1 - 1)) << 3              # :103
	var xr2 := (clm_r - (count1 - 1)) << 3              # :104
	var x := xl2 if dir >= 0 else xr2                   # :105-106
	for i in count2:                                    # :111-116
		world.write_tile(x, y - 8, BG, TSRC_TOP, 0, -1) # bridge top half, solid 0
		world.write_tile(x, y, BG, TSRC_BTM, 2, -1)     # bridge btm half, solid 2 (one-way)
		x = xr2
	if Svc.audio != null:
		Svc.audio.play("_BridgeCrumble")                # :119 get_audio_theme_track(dk_BridgeCrumble)
	# :122-127 -- complete when both ends have met (DIR=0: COUNT1 >= CLMS>>1).
	var done := (count1 >= (clms >> 1)) if dir == 0 else (count1 >= clms)
	if done:
		cutscene = false
		built = true
		player.pc_lock = false                          # :126 g.pc_lock = 0

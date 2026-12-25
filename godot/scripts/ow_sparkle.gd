class_name OWSparkle
extends Node2D
## BTI — Boots Tile Indicator (GM BootsTileIndicator_VER = 2, the LIVE system;
## Overworld_Create.gml:739). "Draw indicator on walkable water tiles that are
## always deep water graphic" (Overworld_Create.gml:690-691). One row per
## dg_ChangeTiles_Boots member (411, ow_boots.json): standing on/next to a
## boots-water cell ramps a counter; past the $20 threshold up to 3 staggered
## groups of single WHITE pixels twinkle on a 26-frame cycle (12 on + 4
## shifted +1,-1 + 10 off), ramping through the groups the longer you stand.
##
## Update  = Overworld_Step.gml:699-799  (ported mechanically, per-line cites)
## Build   = Overworld_Create.gml:749-790 (constants + packed pixel quads)
## Draw    = Overworld_Draw_BootsTileHint.gml:63-120 (case 2) via
##           Overworld_Draw.gml:80-84; gate Overworld_udp.gml:298
##           (room C && f.items&ITM_BOOT — this node only exists in OW mode).
## Pixels  = WaterSparkle_get_new_rc.gml (4 shuffled picks from
##           dl_WaterSparkle_RC2 + the $00/$08/$80/$88 quadrant offsets).
##
## NOTE (research-doc correction): the BTI block is NOT flute-gated — only the
## dead VER-1 WaterSparkle_timer loop sits inside `if(!flute_timer)`
## (Overworld_Step:686-697); :699 `if (f.items&ITM_BOOT)` is outside it. The
## VER-1 WaterSparkle system (refresh calls + Draw case 1) is dead under VER 2
## and is not ported. Its refresh draws nothing either: WaterSparkle_refresh
## .gml:38-39 compares `tsrc & 255` with TSRC_WATER01 (page << 8 | 128), which
## never matches. The pixel picks use the engine stream (GmEngineRng).

# Overworld_Create.gml:749-758 (verbatim; the commented VER-1 set is skipped)
const BTI_DURATION0 := 0x0A                        # 10: group stagger
const BTI_DURATION1 := 0x10                        # 16: on-window of the cycle
const BTI_DURATION2 := 0x20                        # 32: draw threshold
const BTI_DURATION3 := BTI_DURATION0 + BTI_DURATION1            # 26: cycle
const BTI_DURATION4 := (BTI_DURATION3 + BTI_DURATION0) * 3      # 108: wrap
const BTI_DURATION5 := BTI_DURATION2 + BTI_DURATION4            # 140 (unused)

# dl_WaterSparkle_RC2 (Overworld_Create.gml:706-734): nibble-packed $RC pixel
# spots within an 8x8 quadrant; RC list + the extra $53.
const RC2: Array[int] = [0x03, 0x11, 0x17, 0x24, 0x30, 0x42, 0x45, 0x57,
	0x61, 0x64, 0x76, 0x53]

const C_WHT1 := Color("#FCFCFC")     # p_init.gml:121 ($FCFCFC BGR==RGB)

var owrcs := PackedInt32Array()      # dg_BTI row 0
var counters := PackedInt32Array()   # dg_BTI row 1
var phases: Array = []               # per row: [p0, p1, p2] (rows 2/4/6)
var pixels: Array = []               # per row: [pix0, pix1, pix2] (rows 3/5/7)
var frame := 0                       # App_frame_count stand-in
var _member := {}                    # owrc -> row index


func _init() -> void:
	z_index = 48                      # under blobs(49)/PC(50); over tiles —
									  # GM draws the hint first (Ovw_Draw:83)
	var f := ModFiles.open("res://data/ow_boots.json")
	if f == null:
		return
	var d = JSON.parse_string(f.get_as_text())
	if not (d is Dictionary):
		return
	# build (Overworld_Create:761-790): ONE shuffled RC2 pass seeds all rows'
	# three pixel quads (groups use shuffled entries 4j..4j+3)
	boot_shuffle()
	for cdat in d.get("cells", []):
		_member[int(cdat.owrc)] = owrcs.size()
		owrcs.append(int(cdat.owrc))
		counters.append(0)
		phases.append([0, 0, 0])
		pixels.append(_seed_pix.duplicate())


## Overworld_Create.gml:360-362 runs once per boot (the Overworld object is
## persistent); main calls it from _ready.
static var _seed_pix: Array = []

static func boot_shuffle() -> void:
	if not _seed_pix.is_empty():
		return
	var rc: Array = RC2.duplicate()
	GmEngineRng.shuffle(rc)
	for j in 3:
		_seed_pix.append(_pack_quad(rc[j * 4], rc[j * 4 + 1], rc[j * 4 + 2], rc[j * 4 + 3]))


## Quadrant packing (Overworld_Create:778-788 / WaterSparkle_get_new_rc:9-12):
## byte k = RC + offset; offsets $00 TL, $08 TR (+8 col), $80 BL (+8 row),
## $88 BR — each byte is (row<<4)|col within the 16px tile.
static func _pack_quad(a: int, b: int, c: int, e: int) -> int:
	return ((a + 0x00) << 0) | ((b + 0x08) << 8) | ((c + 0x80) << 16) | ((e + 0x88) << 24)


static func _new_rc() -> int:
	var rc: Array = RC2.duplicate()
	GmEngineRng.shuffle(rc)
	return _pack_quad(rc[0], rc[1], rc[2], rc[3])


## Per-OW-frame update (Overworld_Step.gml:699-799). `pc` = the COMMITTED cell
## (GM pcrc). Gated on the boots bit (:699); runs during the flute tune and
## the raft ride (neither is gated in GM).
func tick(pc: Vector2i) -> void:
	frame += 1
	if (Player.items & 8) == 0:                  # :699 f.items&ITM_BOOT
		queue_redraw()
		return
	# the plus-shaped candidate set {on, E, W, S, N} ∩ members (:704-736)
	var adj := {}
	for off: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(-1, 0),
			Vector2i(0, 1), Vector2i(0, -1)]:
		var cx: int = pc.x + off.x
		var cy: int = pc.y + off.y
		if cx < 0 or cy < 0 or cx >= 256 or cy >= 256:
			continue                             # OW_CLMS/OW_ROWS bounds
		var owrc: int = (cy << 8) | cx
		if _member.has(owrc):
			adj[owrc] = true
	for i in owrcs.size():                       # :740 — every row, every frame
		if adj.has(owrcs[i]):
			counters[i] += 1                     # :746
			var v := counters[i] - BTI_DURATION2
			if v != 0:                           # :747-752 wrap past $20:
				counters[i] = BTI_DURATION2 + (v % BTI_DURATION4)
				# (GML mod keeps the dividend sign, as does GDScript % — for
				# counters below $20 this is the identity, above it wraps
				# within [$20, $20+$6C))
		else:
			if counters[i] > 0:                  # :756-763 fade + cut
				counters[i] -= 1
				if counters[i] < BTI_DURATION2:
					counters[i] = 0
		var v1 := counters[i] - BTI_DURATION2
		if v1 >= 0:                              # :767-771 joins the draw list
			for j in 3:
				# fresh pixel quad when (frame - j*$0A) mod $1A == 0 (:777-779)
				var cyc := (frame - BTI_DURATION0 * j) % BTI_DURATION3
				if cyc == 0:
					pixels[i][j] = _new_rc()
				phases[i][j] = 0                 # :781
				# group eligibility: counter-$20 >= ($1A+$0A)*j (:783-784)
				if v1 >= (BTI_DURATION3 + BTI_DURATION0) * j:
					if cyc >= BTI_DURATION1:                             # :786
						phases[i][j] = 0         # off ($10..$19)
					elif cyc >= BTI_DURATION1 - (BTI_DURATION1 >> 2):    # :787
						phases[i][j] = 2         # shifted +1,-1 ($0C..$0F)
					else:
						phases[i][j] = 1         # on ($00..$0B)
		else:
			phases[i] = [0, 0, 0]
	queue_redraw()


## Overworld_Draw_BootsTileHint.gml:63-120 (case 2): for each listed cell,
## group j draws single C_WHT1 pixels at its packed quadrant positions,
## filtered j0->{0,3}, j1->{1}, j2->{2} (:98-103); phase 2 offsets +1,-1.
func _draw() -> void:
	if (Player.items & 8) == 0:                  # Overworld_udp.gml:298 gate
		return
	for i in owrcs.size():
		if counters[i] < BTI_DURATION2:
			continue
		var x1 := (owrcs[i] & 0xFF) << 4
		var y1 := (owrcs[i] >> 8) << 4
		for j in 3:
			var ph: int = phases[i][j]
			if ph == 0:
				continue
			var pix: int = pixels[i][j]
			for k in 4:                          # 1 sparkle per tile quadrant
				if (j == 0 and (k == 1 or k == 2)) \
						or (j == 1 and k != 1) or (j == 2 and k != 2):
					continue                     # :98-103 "Tweeking sparkle amount"
				var v := (pix >> (k << 3)) & 0xFF
				var px := x1 + (v & 0xF)
				var py := y1 + ((v >> 4) & 0xF)
				if ph == 2:                      # :109-113
					px += 1
					py -= 1
				draw_rect(Rect2(px, py, 1, 1), C_WHT1)

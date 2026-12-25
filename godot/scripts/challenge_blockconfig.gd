class_name ChallengeBlockConfig
extends Node2D
## GM obj 261 Challenge_BlockConfiguration ver 2 (PalcF_028, data_spawn_2a row
## at (560,352)) — the falling-block SHAPE-match puzzle. The player stabs the
## room's Kakusu014 switch to rain FallingBlocks (shipped), then piles them
## into the 11x8 Bot picture; this watcher polls the break grid every frame.
##
## Target shape (Challenge_BlockConfiguration_init.gml:23-31, "Shape of Bot",
## row-major bit strings; CLMS = 11, ROWS = 8 = string_length div CLMS :24-33):
##   00000000000 / 00011111000 / 00111111100 / 01110101110 / 11111111111 /
##   11111111111 / 01111111110 / 00000000000
##
## CHCK (update.gml:12-52, every frame, early-exit): all 88 cells must satisfy
##   !!config[j,i] == isVal(dg_RmTile_Break[(xl>>3)+(j<<1), (yt>>3)+(i<<1)]
##                          & $FF, TID_BREAK1, TID_BREAK3)
## i.e. bit-1 cells hold break code 160 or 168 at the 2-cell (16px block)
## pitch, bit-0 cells don't (isVal.gml = equality-with-any). Anchor cell =
## (70,44). On match: persist Complete (:32), turn the Spawner_FallingBlock
## OFF + destroy it (:35-42; state=0, GO_destroy_1a via
## mod_destroy_go_on_death = 1, init_mod_control_props.gml:359), timer1 = $FF
## cleanup cap (:49), timer = $20 (:51) -> CLEN.
##
## CLEN (:61-94): after the $20 pause, on frames where g.counter1&3 != 0
## (3 of 4), break ONE 160/168 block per frame — scan a CLMS-wide 2-pitch band
## from the view-top-aligned _Y = ((viewYT()>>4)<<4) + (((yt>>3)&1)<<3) down
## _ROWS = ((yt+$10)-_Y)>>4 block-rows; break_block on the first found (:71-87).
## Nothing found (or the 255f cap ran out) -> timer = $0C -> SPWN.
##
## SPWN ver 2 (:128-155): with(BlckB) — Chain_hang -> Chain_connected = false
## (the chain-release, first instance only, GM `break`); else clear the 4
## DEPTH_BG2 support tiles under the prize (tile_change_1a(_DEPTH, X.., Y..,
## 0,0, 0): art delete + solid 0 at X=xl-8/Y=yt+8 offsets (0,0)(24,0)(8,8)
## (16,8), :137-144). _BlockBreak + _BridgeCrumble (:149-150), timer = $04 ->
## END: _Secret, destroy (:171-177).
##
## Init ver 2 (init.gml:128-174): if the room's Kakusu is PERMANENTLY defeated
## (f.dm_quests defeated count) the challenge destroys itself (:159-164 —
## unwinnable without the switch; port: main skips a defeated Kakusu spawn, so
## "no Kakusu in the room at boot" == defeated). Else if Complete is already
## latched, jump straight to SPWN (:166-171) — the reward re-applies per visit.

const CONFIG_ROWS := [           # init.gml:23-31 verbatim
	"00000000000",
	"00011111000",
	"00111111100",
	"01110101110",
	"11111111111",
	"11111111111",
	"01111111110",
	"00000000000",
]
const CLMS := 11                 # string_length (init:24)
const ROWS := 8                  # 88 div 11 (init:33)

enum St { CHCK, CLEN, SPWN, END }   # ST_SUB1_* (init:11-15)

const TIMER_CLEN := 0x20         # update:51
const CLEANUP_CAP := 0xFF        # update:49 (timer1)
const TIMER_SPWN := 0x0C         # update:92
const TIMER_END := 0x04          # update:153

var xl := 0
var yt := 0
var scene_key := ""
var spawn_i := -1
var world_ref: TileWorld = null
var complete := false
var st: int = St.CHCK
var timer := 0
var timer1 := 0
var done := false                # set at END before queue_free (probe flag)
var _booted := false
# probe hooks (group queries need a tree)
var _kakusu_override: Array = []
var _spawner_override: Array = []
var _blockb_override: Array = []

static var _config_bits: Array = []   # parsed CONFIG_ROWS


static func _ensure_config() -> void:
	if _config_bits.is_empty():
		for r in CONFIG_ROWS:
			var row := []
			for i in str(r).length():
				row.append(1 if str(r)[i] == "1" else 0)
			_config_bits.append(row)


static func make() -> ChallengeBlockConfig:
	_ensure_config()
	return ChallengeBlockConfig.new()


func place_px(px: int, py: int) -> void:
	xl = px
	yt = py
	position = Vector2(xl, yt)


static func config_bit(j: int, i: int) -> int:
	_ensure_config()
	return int(_config_bits[i][j])


## Init ver-2 paths (init.gml:128-174), run on the first tick.
func _boot() -> void:
	_booted = true
	if _find_kakusu() == null:
		# Kakusu permanently defeated -> the challenge destroys itself (:161-164)
		done = true
		queue_free()
		return
	if complete:
		st = St.SPWN              # re-apply the reward on re-entry (:166-171)


func _find_kakusu() -> Node:
	if not _kakusu_override.is_empty():
		return _kakusu_override[0]
	if is_inside_tree():
		for e in get_tree().get_nodes_in_group("enemies"):
			if e is Kakusu:
				return e
	return null


func _spawners() -> Array:
	if not _spawner_override.is_empty():
		return _spawner_override
	var out := []
	if is_inside_tree():
		for sp in get_tree().get_nodes_in_group("spawners"):
			if sp is FallingBlockSpawner:
				out.append(sp)
	return out


func _first_blockb() -> BlockB:
	if not _blockb_override.is_empty():
		return _blockb_override[0]
	if is_inside_tree():
		for e in get_tree().get_nodes_in_group("enemies"):
			if e is BlockB:
				return e
	return null


func _break_at(clm: int, row: int) -> int:
	if world_ref == null or clm < 0 or row < 0 \
			or clm >= world_ref.w or row >= world_ref.h:
		return 0
	return world_ref.break_tiles[row * world_ref.w + clm] & 255


func tick(player: Player) -> void:
	if done:
		return
	if not _booted:
		_boot()
		if done:
			return
	if timer1 > 0:
		timer1 -= 1                                   # update.gml:6, every frame
	match st:
		St.CHCK:
			# update:12-28 — every cell must match, else early-exit
			for i in ROWS:
				for j in CLMS:
					var v := _break_at((xl >> 3) + (j << 1), (yt >> 3) + (i << 1))
					var is_break := v == 160 or v == 168   # isVal(v, TID_BREAK1, TID_BREAK3)
					if (config_bit(j, i) == 1) != is_break:
						return
			# all 88 match (:31-52)
			complete = true
			SaveGame.set_session_challenge(scene_key, spawn_i)     # f.dm_challenges (:32)
			var sps := _spawners()
			if not sps.is_empty():                          # first only (GM break, :41)
				var sp = sps[0]
				sp.is_active = false                        # state = 0 (:37)
				sp.queue_free()                             # GO_destroy_1a (:38-40)
			timer1 = CLEANUP_CAP                            # :49
			timer = TIMER_CLEN                              # :51
			st = St.CLEN
		St.CLEN:
			# :62-63 `if (timer) timer--; if (timer) exit`
			if timer > 0:
				timer -= 1
			if timer > 0:
				return
			if (GameObj.gcounter1 & 3) == 0:                # :48 — 3 of 4 frames act
				return
			if timer1 > 0:
				var vy := GmView.yt                         # viewYT() (:54)
				var band_y := ((vy >> 4) << 4) + (((yt >> 3) & 1) << 3)   # :71-72
				var band_rows := ((yt + 0x10) - band_y) >> 4              # :73
				for r in maxi(0, band_rows):
					for c in CLMS:
						var clm := (xl >> 3) + (c << 1)
						var row := (band_y >> 3) + (r << 1)
						var v2 := _break_at(clm, row)
						if v2 == 160 or v2 == 168:
							world_ref.smash_block(clm, row)   # break_block (:84)
							return
			# nothing left (or cap expired) (:91-93)
			timer1 = 0
			timer = TIMER_SPWN
			st = St.SPWN
		St.SPWN:
			if timer > 0:
				timer -= 1
			if timer > 0:
				return
			# ver-2 reward (:128-147)
			var b := _first_blockb()
			if b != null:
				if b.chain_hang:
					b.chain_connected = false             # chain release (:131-134)
				else:
					# :137-144 clear the 4 support tiles under the prize
					# (tile_change_1a(_DEPTH, .., 0,0, 0) = art delete + solid 0)
					var bx: int = b.xl - 8
					var by: int = b.yt + 8
					for off in [[0, 0], [24, 0], [8, 8], [16, 8]]:
						_clear_support_cell((bx + off[0]) >> 3, (by + off[1]) >> 3)
			GameAudio.play("_BlockBreak")                 # :149 dk_BlockBreak
			GameAudio.play("_BridgeCrumble")              # :150 dk_BridgeCrumble
			timer = TIMER_END                             # :153
			st = St.END
		St.END:
			if timer > 0:
				timer -= 1
			if timer > 0:
				return
			GameAudio.play("_Secret")                     # :175 STR_Secret
			done = true
			queue_free()


## The SPWN else-branch tile clear: solidity 0 + erase the art cell from the
## room's original layers (GM deletes the DEPTH_BG2 tile).
func _clear_support_cell(cx: int, cy: int) -> void:
	if world_ref == null:
		return
	world_ref.set_solid_cell(cx, cy, false)
	var sroot := world_ref.get_parent()
	if sroot != null:
		for layer in sroot.get_children():
			if layer is TileMapLayer:
				(layer as TileMapLayer).erase_cell(Vector2i(cx, cy))

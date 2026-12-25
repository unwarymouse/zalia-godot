class_name GmRandom
## The NES Zelda II LFSR RNG (GM dl_RandomOG). A 35-byte shift register,
## seeded 165 the first frame the PC gains state, then cascaded once per frame
## (update_og_rand.gml). Consumers read byte(1 + i) (rand.gml). Faithfully
## deterministic: the Spawner_FallingBlock ver-1 X picks read this, so a probe
## can seed + tick it and assert the exact bytes.
##
## Static so it works from -s SceneTree probe scripts (no autoloads there) and
## so Main's fixed tick and every consumer share one register. This is the
## ARCHITECTURE.md §III.1 target-tree `gm_random` gaining its first port
## consumer. rand() out of the register range falls back to the ENGINE
## stream irandom(255) (rand.gml:5 -> GmEngineRng); GM's irandom / choose /
## ds_list_shuffle live in GmEngineRng, not here.

const SIZE := 35
const START_VAL := 165      # g_Create:240 RandomOG_START_VAL

static var _b := PackedByteArray()
static var _started := false


## Clear back to the boot state (all zero, unseeded). GM does this at every
## file start (FileSelect_Step.gml:161-165: RandomOG_started = 0 + all
## dl_RandomOG_SIZE bytes 0; the port call is ui/file_select.gd
## _file_start_rng); update_og_rand re-seeds 165 the first frame the PC has
## state. Probes also reset for a known sequence.
static func reset() -> void:
	_b = PackedByteArray()
	_b.resize(SIZE)          # zero-filled
	_started = false


static func _ensure() -> void:
	if _b.size() != SIZE:
		reset()


## update_og_rand:1-8 — the first frame the PC has state, byte 0 becomes 165.
## GM does NOT cascade on the seed frame (it exits), so this only seeds.
static func seed_now() -> void:
	_ensure()
	if not _started:
		_started = true
		_b[0] = START_VAL


## update_og_rand:10-18 — the LFSR byte cascade. carry starts from
## ((b0 & 2) ^ (b1 & 2)) << 6 (bit 7), then each cell feeds its low bit up.
static func tick() -> void:
	_ensure()
	if not _started:
		return
	var carry := (((_b[0] & 2) ^ (_b[1] & 2)) << 6) & 255
	for i in SIZE:
		var orig := _b[i]
		_b[i] = ((orig >> 1) | carry) & 255
		carry = (orig & 1) << 7


## Raw register byte (the spawner reads byte(1 + i) directly, like GM's
## ds_list_find_value(dl_RandomOG, 1 + i)).
static func byte(i: int) -> int:
	_ensure()
	if i < 0 or i >= SIZE:
		return 0
	return _b[i]


## rand.gml: b[1 + update_idx] for idx in [0, SIZE-2] (:1-4); otherwise the
## engine RNG irandom(255) (:5).
static func value(update_idx: int) -> int:
	if update_idx >= 0 and update_idx < SIZE - 1:
		return byte(1 + update_idx)
	return GmEngineRng.irandom(255)


static func started() -> bool:
	return _started

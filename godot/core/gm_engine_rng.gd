class_name GmEngineRng
## GM's ENGINE random stream — irandom / random / choose / ds_list_shuffle — as
## distinct from the game's own rand() LFSR (dl_RandomOG = core/gm_random.gd).
## GM seeds it: random_set_seed(0) at boot (obj_start_Create.gml:23-30,
## global.randomized = 0), then random_set_seed(file seed) at file start
## (FileSelect_Step.gml:160), and again before each step of the randomizer.
##
## BIT-EXACT: the runner's WELL512a, measured on the shipped ZALiA.exe (a private
## copy whose start script printed its rolls; 14 seeds, probe_services rng_*):
##   seed      16 words, each s = (int32(s * 214013 + 2531011) >> 16) & $7FFFFFFF
##   irandom   TWO draws: (lo | (hi & $7FFFFFFF) << 32) % (n + 1), also for n = 0
##   random    one draw / 2^32;  choose: one draw % count
##   shuffle   8 * size swaps of two entries, one draw % size for each entry
## One stream for the generator and the running game, as in GM. Static so -s probe
## scripts and gameplay share it (PORT_CONTRACT §3).

static var _st := PackedInt64Array()
static var _i := 0
static var _seed := 0


static func _ensure() -> void:
	if _st.is_empty():
		set_seed(0)                          # obj_start_Create.gml:30 random_set_seed(0)


## random_set_seed(s). s is taken as 32 bits: -1 and $FFFFFFFF are the same seed.
static func set_seed(s: int) -> void:
	_seed = s & 0xFFFFFFFF
	_i = 0
	_st.resize(16)
	var x := _seed
	for k in 16:
		x = (x * 214013 + 2531011) & 0xFFFFFFFF
		if x & 0x80000000:
			x -= 0x100000000
		x = (x >> 16) & 0x7FFFFFFF
		_st[k] = x


## random_get_seed(): the seed as an unsigned 32-bit number.
static func get_seed() -> int:
	_ensure()
	return _seed


## GM randomize(): a fresh, time-based seed (FileSelect_Step.gml:116).
static func randomize_seed() -> void:
	set_seed(int(Time.get_unix_time_from_system() * 1000.0) ^ (Time.get_ticks_usec() << 7))


## One 32-bit draw.
static func draw() -> int:
	_ensure()
	var a := _st[_i]
	var c := _st[(_i + 13) & 15]
	var b := (a ^ c ^ (a << 16) ^ (c << 15)) & 0xFFFFFFFF
	c = _st[(_i + 9) & 15]
	c ^= c >> 11
	a = b ^ c
	_st[_i] = a
	var d := a ^ ((a << 5) & 0xDA442D20)
	_i = (_i + 15) & 15
	a = _st[_i]
	a = (a ^ b ^ d ^ (a << 2) ^ (b << 18) ^ (c << 28)) & 0xFFFFFFFF
	_st[_i] = a
	return a


## irandom(n): an integer in [0, n] INCLUSIVE (n < 0: [n, 0]).
static func irandom(n: int) -> int:
	var lo := draw()
	var v := (lo | ((draw() & 0x7FFFFFFF) << 32)) % (absi(n) + 1)
	return -v if n < 0 else v


## irandom_range(a, b), both ends included.
static func irandom_range(a: int, b: int) -> int:
	return a + irandom(b - a)


## random(x): a real number in [0, x).
static func random(x: float) -> float:
	return draw() / 4294967296.0 * x


## choose(a, b, ...): one of the options, uniformly.
static func choose(opts: Array) -> Variant:
	if opts.is_empty():
		return null
	return opts[draw() % opts.size()]


## ds_list_shuffle(list) on an Array, in place.
static func shuffle(arr: Array) -> void:
	var n := arr.size()
	for k in n * 8:
		var i := draw() % n
		var j := draw() % n
		var t = arr[i]
		arr[i] = arr[j]
		arr[j] = t

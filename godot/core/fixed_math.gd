class_name FixedMath
## The GM 4.4 fixed-point / signed-byte arithmetic kernel (ARCHITECTURE.md
## §III.1). Pure, typed, engine-free — THIS IS THE GAMEPLAY: speeds are
## signed bytes in 4.4 (value/16 px per frame) with `& 255` wraparound, and
## none of it may ever be float-ified (§II.3). Extracted verbatim from the
## GameObj statics in migration step 2; GameObj forwards here.


## |v| of a signed byte (GM abs8b).
static func abs8b(v: int) -> int:
	return 256 - (v & 255) if v & 128 else v & 255


## Signed byte -> int (-128..127).
static func byte_to_int(v: int) -> int:
	return (v & 255) - ((v & 128) << 1)


## Sign of a signed byte: -1 when bit7, else +1 (GM byte_dir).
static func byte_dir(v: int) -> int:
	return -1 if v & 128 else 1


## Direction of a cs/held bitmask: bits 1|4 -> +1, bits 2|8 -> -1 (GM bit_dir).
static func bit_dir(v: int) -> int:
	if v & 5:
		return 1
	if v & 10:
		return -1
	return 0


## One 4.4 step (GM updateX/updateY): returns [whole_px_change, new_subpixel].
## v is the signed-byte speed, sub the 0..255 sub-pixel accumulator.
static func step_44(v: int, sub: int) -> Array[int]:
	var carry := 0
	if v & 15:
		sub += (v & 15) << 4
		carry = 1 if sub > 255 else 0
		sub &= 255
	var whole := v >> 4
	if v & 128:
		whole |= 240
	var change := (whole + carry) & 255
	change -= (change & 128) << 1
	return [change, sub]


## GM 1.4 round(): banker's rounding (exact .5 goes to the even neighbour;
## PORT_CONTRACT §3) -- Godot's roundi is half-away-from-zero. Two files keep a copy of
## their own, with an epsilon: RandoGen._gm_round and QuitAppMenu.gm_round. Here the .5
## test is exact.
static func gm_round(v: float) -> int:
	var f := floorf(v)
	var d := v - f
	if d > 0.5:
		return int(f) + 1
	if d < 0.5:
		return int(f)
	return int(f) + (int(f) & 1)

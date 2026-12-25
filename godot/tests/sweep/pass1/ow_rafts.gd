extends "base.gd"
## C001. The dock cells of the original: OverworldData01.txt `_Map0`, `_Raft` rows, row = y, clm = x.
## Overworld_init_data_1.gml:464-472 stores every tile object one row up of its Tiled cell, and
## Overworld_Step.gml:322-346 reads the row at pcrc (the cell Link stands on): ride to the partner
## unless he came from the partner's side.
const DOCKS := [[[101, 116], [129, 116]], [[72, 40], [72, 18]], [[77, 15], [102, 15]],
	[[114, 18], [114, 47]], [[118, 50], [135, 50]], [[153, 51], [153, 24]], [[160, 20], [184, 20]]]


func run() -> void:
	var m := boot_main()
	Player.items = 4                      # ITM_RAFT
	await process_frame
	for d in DOCKS:
		for e in 2:
			var a := Vector2i(d[e][0], d[e][1])
			var b := Vector2i(d[1 - e][0], d[1 - e][1])
			# :333 _dir = (1 + (rc1 > rc2)) << ((dist > 255) << 1)
			var dir := (1 if b.x > a.x else 2) if a.y == b.y else (4 if b.y > a.y else 8)
			overworld(m, a)
			m.ow_player.move_dir = dir
			m.ow_player.arrived = true
			m._check_ow_exits()
			eq("C001", "sails from %s" % a, m.ow_player.rafting, true)
			var n := 0
			while m.ow_player != null and m.ow_player.rafting and n < 2000:
				step(m)
				n += 1
			eq("C001", "lands at %s" % b, m.ow_player.cell() if m.ow_player != null else null, b)
	# the way every player goes: along the pier of Mido's harbour
	overworld(m, Vector2i(98, 116))
	var sailed := false
	for i in 200:
		step(m, 1, GameInput.R)
		if m.ow_player == null:
			break
		sailed = sailed or m.ow_player.rafting
	eq("C001", "walking east on the pier 98,116 boards the raft", sailed, true)

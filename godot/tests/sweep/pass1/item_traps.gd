extends "base.gd"
## C022 C023 C053
func run() -> void:
	var m := boot_main()
	Player.debug_invincible = false

	# C022. SpikeTrapD_update.gml:72-79 writes spike tiles; PC_update_1c.gml:33-60: a spike does 16.
	enter(m, "_MazIs_A9")
	settle(m)
	var t: SpikeTrapD = null
	for n in in_group("enemies"):
		if n is SpikeTrapD and n.spawn_xl == 208:
			t = n
	eq("C022", "setup: the spikes at 208,128", t != null, true)
	Player.items = 0
	Player.spells_active = 0
	Player.HP_MAX = 256
	if t != null:
		var loss := 0
		for i in 400:
			Player.hp = 256
			m.player.iframes_timer = 0
			m.player.stun_timer = 0
			m.player.xl = 216
			m.player.yt = 128 - 16 - 8                 # the jabbed row (112) runs through his middle
			m.player.vspd = 0
			m.player.hspd = 0
			step(m)
			loss = 256 - Player.hp
			if loss != 0 or m.current_room != "_MazIs_A9":
				break
		eq("C022", "damage of the spikes", loss, 16)

	# C023. Eyenocc_update.gml:103-113 with tile_change_1a.gml:22: the block is solid in its own cells.
	var g := PackedInt32Array()
	g.resize(40 * 40)
	var e := Eyenocc.make({"sequence": "086B_"}, "_Test", 0)
	e.solid = g
	e.solid_w = 40
	e.solid_h = 40
	e.place_px(64, 64)
	e.tick(null)
	var cells: Array = []
	for i in e.solid.size():
		if e.solid[i] & 255 != 0:
			cells.append(Vector2i(i % 40, i / 40))
	eq("C023", "solid cells of the block at 64,64", str(cells),
		str([Vector2i(8, 8), Vector2i(9, 8), Vector2i(8, 9), Vector2i(9, 9)]))
	e.free()

	# C053. SmasherTrap01_init2.gml:219: `g.rm_w * !attack_x_direction`; GML's `!` is `<= 0.5`, so for a slab
	# that goes left the anchor is the room's right edge, clamped into the slab. :233-248 then fold what lies
	# outside the room back by _COUNT1 - (abs(i - _CLMA) mod _COUNT1) columns from there.
	enter(m, "_MazIs_9B")
	var seen := 0
	for n in in_group("enemies"):
		if not n is SmasherTrap or n.attack_x_direction >= 0 or n.ver != 2:
			continue
		var rm_w: int = n.solid_w << 3
		if n.spawn_xl + n.ww <= rm_w:
			continue
		var fg: TileMapLayer = n._find_fgwall()
		var clma := absi(clampi(rm_w, n.spawn_xl, n.spawn_xl + n.ww) - n.spawn_xl) >> 3
		var clmb: int = (n.spawn_xl + (clma << 3)) >> 3
		var count1 := mini(4, (n.ww >> 3) - 2) & 14
		var want: Dictionary = {}
		for i in n.ww >> 3:
			for j in n.hh >> 3:
				var cx: int = (n.spawn_xl >> 3) + i
				if cx >= rm_w >> 3:
					cx = clmb - (count1 - (absi(i - clma) % count1))
				var c := Vector2i(cx, (n.spawn_yt >> 3) + j)
				var sid := fg.get_cell_source_id(c)
				if sid >= 0:
					want[Vector2i(i << 3, j << 3)] = Rect2((fg.tile_set.get_source(sid) as TileSetAtlasSource)
						.get_tile_texture_region(fg.get_cell_atlas_coords(c)))
		n._build_wall_camo()
		var bad := 0
		for w in n._wall_cells:
			if want.has(w[0]) and want[w[0]] != w[2]:
				bad += 1
		seen += 1
		eq("C053", "slab at %d,%d going left: wrong wall tiles of %d" % [n.spawn_xl, n.spawn_yt, want.size()], bad, 0)
	eq("C053", "setup: slabs that go left out of the right wall", seen > 0, true)

extends "base.gd"
## Two caves of the overworld are there for the item shuffle only: $6965 (101,105) and $6057 (87,96), the one under
## the boulder at Rauru (OverworldData01.txt: _Rando_Exit01_OWRC 26981, _Rando_Exit02_OWRC 24663). Without the
## shuffle g_Room_Start.gml:558-583 sets _Open 0 for both and makes a mountain, (4 << 8) | 16 and a wall, of the
## first; at each start of a room or of the overworld.
const CAVE := Vector2i(101, 105)
const PASS := Vector2i(87, 96)


func cell_of(m: Node, c: Vector2i) -> Array:
	var i := c.x * 256 + c.y
	return [m.ow_tiles[2 * i + 1] << 8 | m.ow_tiles[2 * i], m.ow_solid[i], int(m.ow_world.cells["%d,%d" % [c.x, c.y]].open)]


## Link walks until he is in a room or has stood still for a while
func walk(m: Node, held: int) -> void:
	for i in 120:
		step(m, 1, held)
		if m.mode != m.Mode.OVERWORLD:
			settle(m)
			return


func run() -> void:
	var m := boot_main()
	enter(m, "_WestA_00", "", true)
	settle(m)
	eq("Q900", "in the first room already: the cave is a mountain and shut", cell_of(m, CAVE), [0x410, 1, 0])
	eq("Q900", "... the pass keeps its boulder and its cave is shut", cell_of(m, PASS), [0x461, 1, 0])
	overworld(m, CAVE + Vector2i(0, -1))
	eq("Q900", "the picture shows the mountain", (m.current.get_node("L_OW_TSRC") as TileMapLayer).get_cell_atlas_coords(CAVE), Vector2i(0, 1))
	walk(m, GameInput.D)
	eq("Q900", "he cannot walk into it", [m.mode, m.ow_player.cell()], [m.Mode.OVERWORLD, CAVE + Vector2i(0, -1)])

	Player.items = 64                              # ITM_HAMM
	overworld(m, PASS + Vector2i(0, 1))
	m.ow_player.move_dir = 8
	m.ow_player._hammer()
	eq("Q900", "the hammer breaks the boulder on the pass", cell_of(m, PASS), [0x4D5, 0, 0])
	walk(m, GameInput.U)
	eq("Q900", "he walks over the pass without a cave", [m.mode, m.ow_player.cell().y < PASS.y], [m.Mode.OVERWORLD, true])

	# PauseMenu_udp.gml:155 reads dg_tsrc, the terrain as it is now
	m._menus.pause_menu._ow_cells = PackedByteArray()
	m._menus.pause_menu.open(m.player)
	m._menus.pause_menu._load_ow_map()
	var on_map := func() -> int: return m._menus.pause_menu._tsrc_low(PASS.x, PASS.y)
	eq("Q901", "the map in the pause menu before it is drawn: the built-in terrain", on_map.call(), 0x61)
	m._menus.pause_menu.draw.connect(func() -> void: m._menus.pause_menu._draw_terrain(Vector2.ZERO, 4, m), CONNECT_ONE_SHOT)
	m._menus.pause_menu.queue_redraw()
	await process_frame
	await process_frame
	eq("Q901", "... and drawn: the boulder is gone there too", on_map.call(), 0xD5)
	m._menus.pause_menu.drop()

	SaveGame.file_settings["_Randomize_Item_Locations"] = 1
	enter(m, "_WestA_00", "_WestA_0000", true)
	settle(m)
	eq("Q900", "a file with shuffled items: both caves are open", [cell_of(m, CAVE), cell_of(m, PASS)], [[0x4C0, 0, 1], [0x4D5, 0, 1]])
	overworld(m, CAVE + Vector2i(0, -1))
	walk(m, GameInput.D)
	eq("Q900", "... and he walks in", m.current_room, "_WestA_5C")
	SaveGame.file_settings.erase("_Randomize_Item_Locations")
	enter(m, "_WestA_00", "_WestA_0000", true)
	settle(m)
	eq("Q900", "back in a file without: as at first", [cell_of(m, CAVE), cell_of(m, PASS)], [[0x410, 1, 0], [0x461, 1, 0]])

class_name Snapshot
## A room as a small picture: its tiles in its own colours, drawn by the game's SceneLoader as RoomView does it, without
## the entities in it.

const MOST := 4096                             # a larger room is not drawn in its full size first


## `scale` 1 = as large as in the game. The picture is made below `host` and needs one frame of the screen. null = there
## is no screen (tests), or the map of the room is missing.
static func take(host: Node, p: ModProject, room: String, scale: float) -> Image:
	var m := RoomMap.map_of(p, room)
	if DisplayServer.get_name() == "headless" or m.is_empty():
		return null
	var tile := RoomBook.tile(p, room)
	var whole := Vector2(int(m.width), int(m.height)) * RoomBook.TILE
	var first := minf(1.0, MOST / maxf(whole.x, whole.y))
	var port := SubViewport.new()
	port.size = Vector2i((whole * first).ceil())
	port.disable_3d = true
	port.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST      # as in the game: the colours are exchanged by their exact value
	port.render_target_update_mode = SubViewport.UPDATE_ONCE
	port.process_mode = Node.PROCESS_MODE_DISABLED     # nothing in it is to run
	var back := ColorRect.new()
	back.size = port.size
	back.color = Color(str(p.at(RoomBook.SKY, [room], p.at(RoomBook.SKY, [tile], "#010101"))))
	port.add_child(back)
	var root := SceneLoader._build_from_map(m, tile, false, tile, room)
	root.scale = Vector2(first, first)
	port.add_child(root)
	host.add_child(port)
	await RenderingServer.frame_post_draw
	if not is_instance_valid(port):            # the editor was left meanwhile
		return null
	var out := port.get_texture().get_image()
	port.queue_free()
	if out == null or out.is_empty():
		return null
	var to := Vector2i((whole * scale).ceil()).max(Vector2i.ONE)
	while out.get_width() >= 2 * to.x and out.get_height() >= 2 * to.y:
		out.shrink_x2()                        # the mean of four points: left out ones would tear the tiles
	if out.get_size() != to:
		out.resize(to.x, to.y, Image.INTERPOLATE_BILINEAR)
	return out

extends "base.gd"
## OWN_ERRORS
## Q08. SHOW HITBOXES of the DEV TOOLS page in every room with a kind of object of its own: no script error, and the box of
## the sleeping Zelda is as wide as her body (Zelda_init: 32 x 16; awake 16).
func run() -> void:
	m = boot_main()
	Player.debug_invincible = true
	DevFlags.state = true
	for room in ["_WestA_00", "_WestA_11", "_TownA_1", "_PalcA_D", "_PalcH_21", "_TownB_2", "_PalcG_36"]:
		enter(m, room)
		settle(m)
		errs.take()
		DevFlags.hitboxes = true
		DevFlags.hp_draw = true
		DevFlags.cs_points = true
		DevFlags.xy_points = true
		DevFlags.exits_draw = true
		DevFlags.t_solid = true
		for i in 4:
			step(m)
			await process_frame
		DevFlags.hitboxes = false
		DevFlags.hp_draw = false
		eq("Q08", "%s: script errors with the boxes shown" % room, errs.take().map(func(e): return e.left(110)).slice(0, 1), [])
		for e in in_group("enemies"):
			if e is ZeldaNPC:
				var r = m._enemy_rect(e)
				errs.take()
				eq("Q08", "%s: Zelda's box" % room, [r.size.x, r.position.x], [float(e.ww()), float(e.xl)])
	m.free()

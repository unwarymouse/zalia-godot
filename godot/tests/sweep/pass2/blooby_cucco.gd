extends "base.gd"
## Q07. Blooby_update.gml:70-84, version 1: round(abs8b(vspd) * 1.4), +3 as the cucco, never under the least, upwards.
func run() -> void:
	m = boot_main()
	enter(m, "_EastA_B3")
	settle(m)
	var p: Player = m.player
	for cucco in [false, true]:
		Player.spells_active = 8 if cucco else 0
		Player.cucco_skills = 31
		p.update_form()
		eq("Q07", "setup: cucco %s" % cucco, p.is_cucco, cucco)
		for v in [1, 16, 32, 64]:
			var b := EnemyBumper.make(1, {"x": 456, "y": 328, "obj": "Blooby", "ver": 1}, p.solid_w, p.solid_h)
			p.behavior = Player.Behavior.STAB_DOWN
			p.vspd = v
			b._react(p)
			eq("Q07", "cucco=%s falling at %d: bounce" % [cucco, v], 256 - p.vspd, {1: 1, 16: 22, 32: 45, 64: 90}[v] + (3 if cucco else 0))
			b.free()
	m.free()

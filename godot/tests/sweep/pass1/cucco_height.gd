extends "base.gd"
## C037, samples. PC_update_1a.gml:13-17: as a cucco Link is 16 high (sprite spr_Placement_16x16), so
## pc.hh = 16 and pc.y = yt + 8. The other places have the same cause and are for the fixers' list.
func run() -> void:
	var g := PackedInt32Array()
	g.resize(60 * 60)
	var pl := Player.new()
	pl.is_cucco = true
	eq("C037", "setup: the port's own height of a cucco", pl.hh(), 16)

	# Tyell_update.gml:91: vspd = AIM_SPD * -sign_(y - pc.y). Brick centre 208, cucco centre 204: up.
	var t := EnemyTyell.make(1)
	t.solid = g
	t.solid_w = 60
	t.solid_h = 60
	t.place_px(100, 200)
	pl.xl = 160
	pl.yt = 196
	t.state = EnemyTyell.St.COUNTDOWN
	t.timer = 0
	t.countdown = 0
	t.tick(pl)
	eq("C037", "setup: the brick is launched", t.state == EnemyTyell.St.ATK1, true)
	eq("C037", "Tyell aims at the cucco's middle", "up" if t.vspd & 128 else "down", "up")
	t.free()

	# Boggnipp_update.gml:43: |y - pc.y| <= pc.hh - hh_ + 16 = 16 - 8 + 16 = 24. Link's centre 30 below: no charge.
	var b := EnemyBoggnipp.make({}, 1)
	b.solid = g
	b.solid_w = 60
	b.solid_h = 60
	b.place_px(200, 200)
	pl.xl = 230
	pl.yt = 900
	b.tick(pl)                                          # the first step takes him to his idle height
	for i in 3:
		pl.yt = b.yt + 8 + 30 - 8
		b.tick(pl)
	eq("C037", "Boggnipp lets a cucco 30 px below pass", b.state == EnemyBoggnipp.St.IDLE, true)
	b.state = EnemyBoggnipp.St.IDLE
	pl.yt = b.yt + 8 + 20 - 8
	b.tick(pl)
	eq("C037", "setup: and goes for one 20 px below", b.state == EnemyBoggnipp.St.IDLE, false)
	b.free()
	pl.free()

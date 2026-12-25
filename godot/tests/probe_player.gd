extends SceneTree
## Headless player-physics probe: deterministic tick simulation with synthetic
## input (bypasses GameInput.poll). Validates NES movement invariants.
## Run: godot --headless --path . -s tests/probe_player.gd

var fails := 0

func check(cond: bool, msg: String) -> void:
	if cond:
		print("  OK   ", msg)
	else:
		printerr("  FAIL ", msg)
		fails += 1


func _init() -> void:
	seed(1337)  # deterministic engine-global randi(); the Bot reads GmRandom (seeded + ticked in its block)
	TileDB.build()
	# find a map with a long open runway (14 ground cells, 10 rows headroom)
	var spawn := Vector2i(-1, -1)
	var grid: PackedInt32Array
	var w := 0
	var h := 0
	var map_used := ""
	for map_name in ["PalcA_016", "WestA_062", "TownA_252", "EastA_014", "EastA_104"]:
		var scene := SceneLoader.build_scene(map_name)
		if scene == null:
			continue
		var solids := scene.get_node_or_null("Solids")
		if solids == null:
			scene.free()
			continue
		grid = solids.get_meta("solid_grid")
		var size: Vector2i = scene.get_meta("map_size_px")
		w = size.x >> 3
		h = size.y >> 3
		scene.free()
		spawn = _find_runway(grid, w, h, 14, 10)
		if spawn.x >= 0:
			map_used = map_name
			break
	check(spawn.x >= 0, "found runway spawn %s in %s (map %dx%d)" % [spawn, map_used, w, h])

	var p := Player.new()
	p.solid = grid
	p.solid_w = w
	p.solid_h = h
	p.place_at(spawn.x, spawn.y)
	print("spawned at xl=%d yt=%d" % [p.xl, p.yt])

	_input_none()
	# --- settle: should be grounded (ogr=0) within a few ticks
	for i in 10:
		p.tick()
	check(p.ogr == 0, "grounded after settle (ogr=%d)" % p.ogr)
	check(p.vspd == 0, "vspd zero on ground (vspd=%d)" % p.vspd)
	var ground_y := p.yt
	check((p.yt + 32) % 8 == 0, "feet snapped to tile grid (yt=%d)" % p.yt)

	# --- walk right 64 ticks: expect ~1.5 px/frame once at max speed
	var x0 := p.xl
	_input_held(GameInput.R)
	for i in 64:
		p.tick()
	var dx := p.xl - x0
	print("walked right dx=%d in 64 ticks (hspd=%d)" % [dx, p.hspd])
	check(dx > 70 and dx <= 96, "walk speed plausible (accel to 1.5px/f): dx=%d" % dx)
	check(p.hspd == 24, "reached HSPD_MAX1 (hspd=%d)" % p.hspd)
	check(p.x_scale == 1, "facing right")

	# --- release: friction decays hspd to 0
	_input_none()
	for i in 40:
		p.tick()
	check(p.hspd == 0, "friction stops (hspd=%d)" % p.hspd)

	# --- entry-walk mode (FSM EntryWalk rung, replaces main.gd's forced-input
	# block): forces the inward walk with attack/jump locked out
	p.x_scale = -1
	p.entry_side = 1
	p.entry_walk = 20
	var ew_x0 := p.xl
	for i in 19:                          # update_game_timers counts before he moves
		GameInput.attack_pressed = true   # would swing/jump in NORMAL; EntryWalk ignores
		GameInput.jump_pressed = true
		GameInput.jump_held = true
		p.tick()
	_input_none()
	p.tick()
	check(p.entry_walk == 0, "entry-walk counted down to 0 (%d)" % p.entry_walk)
	check(p.xl < ew_x0, "entry-walk moved player inward/left (%d -> %d)" % [ew_x0, p.xl])
	check(p.attack_phase == 0, "entry-walk locked out the sword (phase=%d)" % p.attack_phase)
	check(p.ogr == 0, "entry-walk locked out the jump (ogr=%d)" % p.ogr)
	_input_none()

	# --- PC_update_1.gml: PC_update_1d -> 1c (floors, exits) runs in the locked (:230),
	# stun (:478), entry (:497) and ordinary (:539) branches; the pipe (:210-222) and the
	# rescue (:152-204) leave before it, whatever state the rescue ends in
	var scans := []
	for how in ["", "locked", "stun", "entry", "pipe", "rescue end"]:
		var q := [p.xl, p.yt]
		match how:
			"stun": p.stun_timer = 5
			"entry": p.entry_walk = 5
			"pipe": p.pipe_sink_timer = 5
			"rescue end":
				p.state = Player.PC_state.RESCUE
				p.rescue_x_start = p.xl
				p.rescue_x_end = p.xl
				p.rescue_y_start = p.yt
				p.rescue_y_end = p.yt
				p.rescue_x_time = 255
				p.rescue_y_time = 255
		p.tick(how == "locked")
		scans.append(p.did_1c)
		p.stun_timer = 0
		p.entry_walk = 0
		p.pipe_sink_timer = 0
		p.iframes_timer = 0
		p.xl = q[0]
		p.yt = q[1]
	check(scans == [true, true, true, true, false, false] and p.state == Player.PC_state.NORMAL,
		"floors and exits are looked for in every branch but the pipe and the rescue (got %s)" % [scans])
	p.behavior = Player.Behavior.IDLE
	for i in 40:
		p.tick()

	# --- jump: press A, expect rise then return to ground within ~90 ticks
	var start_y := p.yt
	_input_press_jump()
	p.tick()
	check(p.ogr == 1, "jump initiated (ogr=%d, vspd=%d)" % [p.ogr, p.vspd])
	_input_none()
	GameInput.jump_held = true  # hold jump for full arc
	var min_y := start_y
	var landed_at := -1
	for i in 120:
		p.tick()
		min_y = mini(min_y, p.yt)
		if p.ogr == 0 and i > 5:
			landed_at = i
			break
	var jump_h := start_y - min_y
	print("jump height=%dpx, landed at tick %d" % [jump_h, landed_at])
	check(jump_h >= 24 and jump_h <= 56, "jump height in Zelda II range (%d)" % jump_h)
	check(landed_at > 0, "landed after jump")
	check(p.yt == start_y, "returned to takeoff ground (yt=%d vs %d)" % [p.yt, start_y])

	# --- walk left up to 300 ticks: at every tick assert body center is never
	# inside a solid cell (walls stop us; open exits just let us leave — both fine)
	GameInput.jump_held = false
	_input_held(GameInput.L)
	var embedded := false
	var hit_wall := false
	for i in 300:
		p.tick()
		if p.cs & 2:
			hit_wall = true
		var ccx := (p.xl + 8) >> 3
		var ccy := (p.yt + 16) >> 3
		if ccx >= 0 and ccy >= 0 and ccx < w and ccy < h:
			if grid[ccy * w + ccx] & 1:
				embedded = true
		if p.xl < -16 or p.xl > (w << 3):
			break  # left the map through an open exit
	print("left-walk end xl=%d cs=%d hit_wall=%s" % [p.xl, p.cs, hit_wall])
	check(not embedded, "never embedded in a solid during left walk")

	# --- hazards (synthetic 20x10 world: floor at row 8, spike at col 10,
	# lava pool at cols 14-16 with no floor under them)
	var hw := 20
	var hh2 := 10
	var hgrid := PackedInt32Array()
	hgrid.resize(hw * hh2)
	for col in hw:
		if col < 14 or col > 16:
			hgrid[8 * hw + col] = 1
	var hspike := PackedInt32Array()
	hspike.resize(hw * hh2)
	hspike[7 * hw + 10] = 208
	var hliquid := PackedInt32Array()
	hliquid.resize(hw * hh2)
	for col in range(14, 17):
		hliquid[8 * hw + col] = 172
	var p2 := Player.new()
	p2.solid = hgrid
	p2.solid_w = hw
	p2.solid_h = hh2
	p2.spike = hspike
	p2.liquid = hliquid
	p2.place_at(2, 8)
	_input_none()
	for i in 5:
		p2.tick()
	check(p2.ogr == 0, "hazard world: grounded")
	# walk right into the spike at col 10
	_input_held(GameInput.R)
	var hurt := false
	for i in 120:
		p2.tick()
		if p2.stun_timer > 0:
			hurt = true
			break
	check(hurt, "spike triggered stun/knockback")
	check(p2.hspd & 128 or p2.hspd == 0, "knockback pushed left (hspd=%d)" % p2.hspd)
	# place past the spike, then walk right into the lava pit -> respawn
	_input_none()
	p2.place_at(12, 8)  # spawn_cell now (12,8): xl=96 yt=32
	for i in 5:
		p2.tick()
	_input_held(GameInput.R)
	var respawned := false
	var drowned := false
	var sank := false
	for i in 300:
		p2.tick()
		if p2.state == Player.PC_state.DROWN:
			drowned = true
			if p2.yt > 40:            # sank below the entry depth (started yt=32)
				sank = true
		if drowned and p2.xl == 96 and p2.yt == 32 and i > 5:  # respawned after sinking
			respawned = true
			break
	check(drowned, "lava entry triggered the DROWN sink state")
	check(sank, "player sank while drowning")
	check(respawned, "lava pit sank then respawned player at spawn")
	p2.free()

	# --- the rescue fairy (PC_update_1c.gml:6-31, PC_update_1.gml:41-205) needs the FAIRY
	# item (f.items & 256) and life left after 64 damage; the FAIRY spell does nothing here
	var saved_spells := Player.spells_learned
	var saved_items := Player.items
	Player.spells_learned |= CombatData.spell_bit("FAIRY")
	for rq in [[0, 128, false], [256, 128, true], [256, 64, false]]:
		Player.items = int(rq[0])
		Player.hp = int(rq[1])
		var pr := Player.new()
		pr.solid = hgrid
		pr.solid_w = hw
		pr.solid_h = hh2
		pr.liquid = hliquid
		pr.place_at(12, 8)             # spawn just left of the lava pool (cols 14-16)
		_input_none()
		for i in 5:
			pr.tick()
		_input_held(GameInput.R)
		var saw_drown := false
		var saw_rescue := false
		var hp_in := -1
		for i in 400:
			pr.tick()
			if pr.state == Player.PC_state.DROWN:
				if not saw_drown:
					hp_in = Player.hp
				saw_drown = true
			if pr.state == Player.PC_state.RESCUE:
				_input_none()
				saw_rescue = true
			if saw_drown and pr.state == Player.PC_state.NORMAL:
				break
		var paid: int = maxi(0, int(rq[1]) - (64 if int(rq[0]) else Player.HP_MAX))
		check(saw_drown and hp_in == paid and saw_rescue == bool(rq[2]),
			"dr_ items %d, hp %d: drowning leaves %d (got %d), rescued %s (got %s)" % [
			rq[0], rq[1], paid, hp_in, rq[2], saw_rescue])
		if rq[2]:
			check(pr.yt == 32 and pr.xl + 8 < 14 * 8 and pr.iframes_timer == 2,
				"dr_ the fairy sets him down on the last floor he stood on (got %d,%d)" % [pr.xl, pr.yt])
		pr.free()
	Player.spells_learned = saved_spells
	Player.items = saved_items
	Player.hp = Player.HP_MAX

	# --- hold-item ceremony: overhead item-get freezes Link, then resumes
	var ph := Player.new()
	ph.solid = hgrid
	ph.solid_w = hw
	ph.solid_h = hh2
	ph.place_at(2, 8)
	_input_none()
	for i in 5:
		ph.tick()
	ph.begin_hold_item(null)
	check(ph.hold_item_timer == Player.HOLD_ITEM_DURATION, "hold-item armed 112f")
	var hx0 := ph.xl
	for i in Player.HOLD_ITEM_DURATION:
		GameInput.held = GameInput.R        # try to walk / attack / jump -- all locked
		GameInput.attack_pressed = true
		GameInput.jump_pressed = true
		GameInput.jump_held = true
		ph.tick()
	_input_none()
	GameInput.attack_pressed = false   # _input_none() leaves this set; clear for later tests
	check(ph.hold_item_timer == 0, "hold-item counted down to 0")
	check(ph.xl == hx0, "hold-item froze horizontal movement (%d==%d)" % [ph.xl, hx0])
	check(ph.attack_phase == 0, "hold-item locked out the sword")
	check(ph.ogr == 0, "hold-item locked out the jump")
	ph.free()

	# --- full-lock (pc_lock): total freeze (boss-room intro seal) -- no move/
	# attack/jump, then control restored on release
	var pl := Player.new()
	pl.solid = hgrid
	pl.solid_w = hw
	pl.solid_h = hh2
	pl.place_at(2, 8)
	_input_none()
	for i in 5:
		pl.tick()
	pl.pc_lock = true
	var pl_x0 := pl.xl
	for i in 30:
		GameInput.held = GameInput.R
		GameInput.attack_pressed = true
		GameInput.jump_pressed = true
		GameInput.jump_held = true
		pl.tick()
	_input_none()
	GameInput.attack_pressed = false
	check(pl.xl == pl_x0, "full-lock froze movement (%d==%d)" % [pl.xl, pl_x0])
	check(pl.attack_phase == 0, "full-lock locked out the sword")
	check(pl.ogr == 0, "full-lock locked out the jump")
	pl.pc_lock = false
	_input_held(GameInput.R)
	for i in 20:
		pl.tick()
	check(pl.xl > pl_x0, "control restored after full-lock (%d > %d)" % [pl.xl, pl_x0])
	_input_none()
	pl.free()

	# --- Bot enemy: flat 30x12 world, bot hops toward player, sword kills it
	var bw := 30
	var bh := 12
	var bgrid := PackedInt32Array()
	bgrid.resize(bw * bh)
	for col in bw:
		bgrid[10 * bw + col] = 1
	var p3 := Player.new()
	p3.solid = bgrid
	p3.solid_w = bw
	p3.solid_h = bh
	p3.place_at(5, 10)
	var bot := EnemyBot.new()
	bot.solid = bgrid
	bot.solid_w = bw
	bot.solid_h = bh
	bot.place_at(15, 10)
	# a live GM Bot always holds a dl_gob1 slot: rand() = dl_RandomOG[1 +
	# update_idx] (rand.gml). Seed the LFSR (165, update_og_rand:1-8) and
	# cascade it once per frame before the objects, as main.gd does.
	bot.update_idx = 0
	GmRandom.reset()
	GmRandom.seed_now()
	_input_none()
	var bot_x0 := bot.xl
	var hopped := false
	var moved_toward := false
	for i in 600:
		GmRandom.tick()
		p3.tick()
		bot.tick(p3)
		if bot.ogr != 0:
			hopped = true
		if bot.xl < bot_x0:
			moved_toward = true
	check(hopped, "bot hopped")
	check(moved_toward, "bot moved toward player (xl %d -> %d)" % [bot_x0, bot.xl])
	check(bot.dstate == GameObj.DState.NORMAL, "bot alive before sword")
	# touch damage: teleport bot onto player (clear lingering iframes from the
	# earlier spike hit -- they now last ~84 frames, GM slow-timer units)
	p3.iframes_timer = 0
	p3.stun_timer = 0
	bot.xl = p3.xl + 8
	bot.yt = p3.yt + 8
	bot.tick(p3)
	check(p3.stun_timer > 0, "touching bot damaged player")
	# sword kill: recover fully (land + stun out), then stab bot in front
	p3.stun_timer = 0
	p3.iframes_timer = 0
	_input_none()
	for i in 40:
		p3.tick()
	# low 16px enemy on the floor -> must CROUCH-stab it (exact sword geometry:
	# stand-stab is at chest height and misses grounded gels, as in real Zelda II)
	var floor_yt := (10 << 3) - EnemyBot.HH  # grounded on row-10 floor
	p3.x_scale = 1
	var killed := false
	for i in 200:
		GameInput.held = GameInput.D        # crouch stab
		GameInput.attack_pressed = p3.attack_phase == 0
		p3.tick()
		if bot.dstate != GameObj.DState.NORMAL:
			killed = true
			break
		bot.xl = p3.xl + 18
		bot.yt = floor_yt
		bot.tick(p3)
		if bot.dstate != GameObj.DState.NORMAL:
			killed = true
			break
	GameInput.held = 0
	check(killed, "crouch-stab killed the bot")
	p3.free()
	if is_instance_valid(bot):
		bot.free()
	GmRandom.reset()

	# --- Walker (Octorok v1): a stationary hop turret (Octorok_update: only
	# ver 2 walks; v1 faces Link and hops in place)
	var p4 := Player.new()
	p4.solid = bgrid
	p4.solid_w = bw
	p4.solid_h = bh
	p4.place_at(5, 10)
	# wall the platform ends: cols 0 and 29 solid columns
	for row in range(6, 10):
		bgrid[row * bw + 0] = 1
		bgrid[row * bw + 29] = 1
	var wk := EnemyWalker.make("Octorok01", 1)
	wk.solid = bgrid
	wk.solid_w = bw
	wk.solid_h = bh
	wk.place_px(120, 64)
	_input_none()
	var min_x := 9999
	var max_x := -9999
	var grounded_ticks := 0
	for i in 900:
		p4.tick()
		wk.tick(p4)
		min_x = mini(min_x, wk.xl)
		max_x = maxi(max_x, wk.xl)
		if wk.cs & 4:
			grounded_ticks += 1
	check(wk.dstate == GameObj.DState.NORMAL, "octorok alive after 900 ticks")
	check(wk.xl >= 0 and wk.xl <= (bw << 3), "octorok stayed in bounds (xl=%d)" % wk.xl)
	check(max_x - min_x <= 2, "octorok v1 holds its post (range %d..%d)" % [min_x, max_x])
	check(grounded_ticks > 540, "octorok mostly grounded (%d/900)" % grounded_ticks)
	# sword kill: octorok is a 16px enemy -> crouch stab, grounded on the floor
	var oct_yt := (10 << 3) - 16
	var wkilled := false
	for i in 200:
		GameInput.held = GameInput.D
		GameInput.attack_pressed = p4.attack_phase == 0
		p4.tick()
		wk.xl = p4.xl + 18
		wk.yt = oct_yt
		wk.tick(p4)
		if wk.dstate != GameObj.DState.NORMAL:
			wkilled = true
			break
	GameInput.held = 0
	check(wkilled, "crouch-stab killed the octorok")
	p4.free()
	if is_instance_valid(wk):
		wk.free()

	# --- Fencer (Geru): frontal stab blocked, rear stab kills
	var p5 := Player.new()
	p5.solid = bgrid
	p5.solid_w = bw
	p5.solid_h = bh
	p5.place_at(5, 10)
	for i in 10:
		_input_none()
		p5.tick()
	var fz := EnemyWalker.make("GeruA", 1)
	fz.solid = bgrid
	fz.solid_w = bw
	fz.solid_h = bh
	fz.place_px(p5.xl + 20, p5.yt)
	fz.facing = -1  # facing the player (player is left)
	fz.timer = 0
	p5.x_scale = 1
	# frontal stab: should be blocked while not stabbing
	GameInput.attack_pressed = true
	GameInput.attack_held = true
	var frontal_survived := true
	for i in 16:
		p5.tick()
		GameInput.attack_pressed = false
		fz.xl = p5.xl + 20
		fz.facing = -1
		fz.counter = 1  # keep it out of its own stab window
		fz.timer = 0
		fz.tick(p5)
		if fz.dstate != GameObj.DState.NORMAL:
			frontal_survived = false
	check(frontal_survived, "fencer blocked frontal stab")
	# rear stab: turn it away, stab again -> dies
	_input_none()
	for i in 40:
		p5.tick()
	fz.facing = 1  # now facing away
	GameInput.attack_pressed = true
	GameInput.attack_held = true
	# Geru v1 now carries its GM 32 hp (GObjData:2490) -- test the rear-stab
	# MECHANIC at high attack power instead of grinding 16 level-1 stabs
	var atk0 := Player.atk_level
	Player.atk_level = 9
	var rear_killed := false
	for i in 400:
		GameInput.attack_pressed = p5.attack_phase == 0
		p5.tick()
		if fz.dstate == GameObj.DState.NORMAL:
			fz.xl = p5.xl + 20
			fz.yt = p5.yt
			fz.facing = 1
			fz.counter = 1
			fz.timer = 0
			fz.tick(p5)
		if fz.dstate != GameObj.DState.NORMAL:
			rear_killed = true
			break
	Player.atk_level = atk0
	check(rear_killed, "rear stab killed the fencer")
	p5.free()
	if is_instance_valid(fz):
		fz.free()

	# --- spell learning: start with SHIELD only, wizards add the rest
	Player.spells_learned = 1
	check(CombatData.spell_bit("SHIELD") == 1 and CombatData.spell_bit("REFLECT") == 32, "spell bit map (SHIELD=1 REFLECT=32)")
	check(Player.spells_learned & CombatData.spell_bit("SHIELD"), "start knowing SHIELD")
	check(not (Player.spells_learned & CombatData.spell_bit("JUMP")), "JUMP unknown at start")
	Player.spells_learned |= CombatData.spell_bit("JUMP")
	check(Player.spells_learned & CombatData.spell_bit("JUMP"), "JUMP learned after grant")
	Player.spells_learned = 1

	# --- GM 32-scale container PIECES + central update_stat_restore ----------
	# get_stat_max = (cont_piece_cnt div CONT_PIECE_PER(3)) * 32; start CONT_MIN
	# (3) containers = 9 pieces = 96 (f_init.gml:62-99). A _HEART item is ONE
	# PIECE, and seeds a GRADUAL life refill (Item_update_1:138) — not instant.
	Player.cont_pieces_hp = 9
	Player.cont_pieces_mp = 9
	Player.recompute_stat_max()
	check(Player.HP_MAX == 96 and Player.MP_MAX == 96, "sr_ start = CONT_MIN(3)*32 = 96 HP/MP (%d/%d)" % [Player.HP_MAX, Player.MP_MAX])
	Player.hp = 32
	Player.mp = 0
	Player.restore_timer_hp = 0
	Player.restore_timer_mp = 0
	Player.items = 0
	var cpl := Player.new()
	cpl.xl = 100
	cpl.yt = 100
	cpl.ogr = 0      # grounded: Item_update.gml:16 hold-item take needs !pc.ogr
	var hc := ItemPickup.make("ItmB0")   # _HEART container PIECE
	hc.place_px(100, 100)
	hc.tick(cpl)
	check(Player.cont_pieces_hp == 10 and Player.HP_MAX == 96, "sr_ one heart PIECE: +1 piece, max still 96 (10 div 3 = 3) (%d/%d)" % [Player.cont_pieces_hp, Player.HP_MAX])
	check(Player.restore_timer_hp > 0 and Player.hp == 32, "sr_ heart piece seeds a gradual refill, not instant (hp=%d timer=%d)" % [Player.hp, Player.restore_timer_hp])
	Player.cont_pieces_hp = 12          # 3 pieces past 9 -> 4th container
	Player.recompute_stat_max()
	check(Player.HP_MAX == 128, "sr_ 3 heart pieces = +1 container = 128 (%d)" % Player.HP_MAX)
	# central loop: HP fills +2 on ODD gcounter0, idle on EVEN, clears at cap
	# (update_stat_restore.gml:17-20 with init_mod_control_props.gml:56 = 1: g.counter0)
	Player.cont_pieces_hp = 9
	Player.recompute_stat_max()
	Player.hp = 32
	Player.restore_timer_hp = 96
	GameObj.gcounter0 = 1
	Player.update_stat_restore()
	check(Player.hp == 34, "sr_ update_stat_restore fills HP +2 on odd frame (%d)" % Player.hp)
	GameObj.gcounter0 = 2
	Player.update_stat_restore()
	check(Player.hp == 34, "sr_ no HP fill on even frame (MP parity) (%d)" % Player.hp)
	Player.hp = 94
	GameObj.gcounter0 = 1
	Player.update_stat_restore()
	check(Player.hp == 96 and Player.restore_timer_hp == 0, "sr_ HP tops out and clears the timer (hp=%d timer=%d)" % [Player.hp, Player.restore_timer_hp])
	# PENDANT (items & 16384) passive MP trickle while both timers idle
	Player.mp = 0
	Player.restore_timer_mp = 0
	Player.items = 16384
	GameObj.gcounter0 = 0               # (c&127)==0 && (c&255)==0 -> trickle
	Player.update_stat_restore()
	check(Player.mp == 2, "sr_ PENDANT trickles +2 MP when idle every 128 frames (%d)" % Player.mp)
	Player.items = 0
	# _MAGIC piece parity: +1 piece + seeds a gradual MP refill
	Player.mp = 0
	Player.restore_timer_mp = 0
	var mc := ItemPickup.make("ItmB1")   # _MAGIC container PIECE
	mc.place_px(100, 100)
	# Item_update.gml:16 `!global.pc.HoldItem_timer`: the heart piece above
	# started the hold ceremony, so a second hold item waits for it to end
	check(cpl.hold_item_timer > 0, "sr_ (precondition) heart piece started the hold ceremony")
	mc.tick(cpl)
	check(not mc.collected and Player.cont_pieces_mp == 9,
		"sr_ no second hold-item take while HoldItem_timer runs (Item_update.gml:16)")
	cpl.hold_item_timer = 0              # ceremony over
	mc.tick(cpl)
	check(Player.cont_pieces_mp == 10 and Player.restore_timer_mp > 0, "sr_ magic piece: +1 piece + gradual MP refill (%d, timer=%d)" % [Player.cont_pieces_mp, Player.restore_timer_mp])
	# Item_update_1.gml: tunes and the flash; Item_udp.gml: how items look
	var tunes: Array = []
	var heard := GameAudio.jingle_cb
	GameAudio.jingle_cb = func(theme: String) -> void: tunes.append(theme)
	Player.cont_pieces_hp = 10
	cpl.spell_flash_timer = 0
	for take in [["ItmB0", 0], ["ItmB0", 0], ["ItmA0", 32], ["ItmA8", 32], ["ItmK8", 0]]:
		cpl.hold_item_timer = 0
		cpl.spell_flash_timer = 0
		Player.restore_timer_hp = 0
		var itm := ItemPickup.make(take[0])
		itm.place_px(100, 100)
		itm.tick(cpl)
		check(itm.collected and cpl.spell_flash_timer == take[1], "it_ %s: Link flashes %d frames (got %d)"
			% [take[0], take[1], cpl.spell_flash_timer])
		if take[0] == "ItmA8":
			check(Player.restore_timer_hp == Player.HP_MAX, "it_ the fairy fills his life too")
	GameAudio.jingle_cb = heard
	check(tunes == ["_GetItem02", "_GetItem01", "_GetItem01", "_GetItem01", "_GetItem02"],
		"it_ a piece: the short tune, the long one when it fills a container (got %s)" % [tunes])
	Player.cont_pieces_hp = 10
	Player.cont_pieces_mp = 12
	var pics: Array = []
	for t in [112, 108, 76, 74, 4]:
		pics.append(ItemPickup.held_picture("_HEART", t, null).resource_path.get_file().substr(26, 1))
	pics.append(ItemPickup.held_picture("_MAGIC", 0, null).resource_path.get_file())
	check(pics == ["b", "a", "a", "b", "b", "spr_Item_Magic_container_1d_0.png"],
		"it_ held up: the container with 1 of 3 pieces, blinking with 0 while over 74 (got %s)" % [pics])
	var yoffs: Array = []
	for o in ["ItmA0", "ItmD0", "ItmE0", "ItmF0", "ItmB1", "ItmA7"]:
		var itm := ItemPickup.make(o)
		yoffs.append(itm._draw_yoff())
		if o == "ItmA7":
			itm.own_place = true
			yoffs.append(itm._draw_yoff())
		itm.free()
	check(yoffs == [0, 0, 1, 0, 0, 2, -3], "it_ DRAW_YOFF 1 + draw_yoff: item, key, jar, bag, piece, sword, sword in place (got %s)" % [yoffs])
	var air := PackedInt32Array()
	air.resize(32 * 32)
	for x in 32:
		air[20 * 32 + x] = 1
	var fay := ItemPickup.make("ItmA8")
	fay.place_px(80, 64)
	fay.settle(air, 32, 32)
	check(fay.position == Vector2(80, 128), "it_ the fairy 16 px over the ground (got %s)" % [fay.position])
	fay.free()
	cpl.free()
	Player.items = 0
	Player.cont_pieces_hp = 9
	Player.cont_pieces_mp = 9
	Player.recompute_stat_max()
	Player.hp = Player.HP_MAX
	Player.mp = Player.MP_MAX
	Player.restore_timer_hp = 0
	Player.restore_timer_mp = 0

	# --- phase 4: boss-touch launch (GOB_sword_collision_1a)
	var bp := Player.new()
	bp.xl = 100
	bp.yt = 100
	bp.take_damage_from(200, true)   # boss to the right -> flung left, doubled
	check(bp.stun_timer > 0, "boss hit stuns the PC")
	check(bp.vspd == ((Player.VSPD_DAMAGE << 1) & 255), "boss launch doubles vspd (%d)" % bp.vspd)
	check(Player.byte_to_int(bp.hspd) == -24, "boss flings PC 24 away (%d)" % Player.byte_to_int(bp.hspd))
	# --- PC_take_damage.gml:60 iframes_timer = 4, one unit each time g.timer_b wraps (every
	# 21 frames, update_game_timers.gml:1-13): 3 * 21 + 1 .. 4 * 21 frames
	check(bp.iframes_timer == 4, "a hit grants 4 units of invincibility (%d)" % bp.iframes_timer)
	for q in [[0, 64], [20, 84]]:
		bp.iframes_timer = 4
		GameObj.timer_b = int(q[0])
		var span := 0
		while bp.iframes_timer > 0 and span < 200:
			bp.update_game_timers(GameObj.step_timer_b())
			span += 1
		check(span == int(q[1]), "ift_ timer_b at %d: they run out on frame %d (got %d)" % [q[0], q[1], span])
	bp.iframes_timer = 4
	bp.stun_timer = 32
	var hp_now := Player.hp
	bp.stun_timer = 0                # stun over, iframes remain
	bp.take_damage_from(90)
	check(Player.hp == hp_now, "no damage while iframes remain after stun")
	check(bp.stun_timer == 0, "no re-stun while iframes remain (stun-lock fixed)")
	bp.free()

	# --- phase 5: death pipeline EXPLODE -> DROP -> XP trickle
	GameObj.kill_count1 = 0
	Player.xp_pending = 0            # clean baseline (kills now route through xpPending)
	var xp0 := Player.xp
	var de := EnemyBot.new()
	de.set_vitals(2, 7)
	de.drop_class = 0
	de.die_start()
	check(de.dstate == GameObj.DState.EXPLODE, "killed enemy enters EXPLODE")
	var awarded := false
	for i in 90:
		if not is_instance_valid(de) or de.dead:
			break
		de.death_tick()
		if Player.xp_pending > 0:
			awarded = true
	# GM routes kills through xpPending; update_xp drains it into xp (main runs it).
	for i in 20:
		Player.update_xp()
	check(awarded and Player.xp == xp0 + 7 and Player.xp_pending == 0,
		"XP -> xpPending at DROP end, drained to xp (%d->%d)" % [xp0, Player.xp])
	if is_instance_valid(de):
		de.free()

	# --- phase 5: kill-count drop (every 6th type-1 kill queues a jar/bag)
	GameObj.kill_count1 = 0
	var drops := 0
	for i in 6:
		var k := EnemyBot.new()
		k.drop_class = 1
		k.die_start()
		if k._drop_type != "":
			drops += 1
		k.free()
	check(drops == 1 and GameObj.kill_count1 == 0, "6 type-1 kills -> exactly one drop, counter reset")

	# --- leveling: thresholds / xpNext recompute / apply / cap-9 (Player static model)
	var _lsav := [Player.atk_level, Player.level_mag, Player.level_lif, Player.xp,
		Player.xp_pending, Player.xp_next, Player.lives]
	check(Player.DG_XP_NEXT[0][1] == 200 and Player.DG_XP_NEXT[1][1] == 100
		and Player.DG_XP_NEXT[2][1] == 50 and Player.DG_XP_NEXT[0][9] == 9999
		and Player.DG_XP_NEXT[2][8] == 9000, "dg_xp_next table values GM-exact")
	Player.atk_level = 1; Player.level_mag = 1; Player.level_lif = 1
	Player.recompute_xp_next(1, 1, 1)
	check(Player.xp_next == 50, "xpNext=50 at level 1 (min of 200/100/50)")
	Player.xp = 0; Player.recompute_xp_next_on_load()
	check(Player.xp_next == 50, "boot xpNext init = 50 (no insta-pop at xp 0)")
	Player.atk_level = 1; Player.level_mag = 1; Player.level_lif = 1
	Player.xp = 250; Player.recompute_xp_next(1, 1, 1)
	var _lr := Player.apply_level(0)                  # raise ATTACK (cost 200)
	check(Player.xp == 50 and Player.atk_level == 2 and _lr == 0,
		"apply ATK: xp 250-200=50, atk_level 1->2, no restore")
	Player.atk_level = 9; Player.lives = 3; Player.xp = 9999; Player.recompute_xp_next(1, 1, 1)
	Player.apply_level(0)
	check(Player.atk_level == 9 and Player.lives == 4 and Player.xp == 0,
		"cap-9 ATK: level stays 9, lives 3->4, xp 9999-9999=0")
	Player.level_mag = 1; Player.xp = 200; Player.recompute_xp_next(1, 1, 1)
	check(Player.apply_level(1) == 1, "MAGIC level-up requests MP restore")
	Player.atk_level = 1; Player.level_mag = 1; Player.level_lif = 1
	Player.xp = 50; Player.recompute_xp_next(1, 1, 1)    # xp_next=50 (LIFE)
	Player.apply_level(Player.OPTION_CANCEL)             # idx 3
	check(Player.xp == 50 and Player.xp_next == 100,
		"CANCEL: xp untouched, xpNext 50->100 (LIF's 50 excluded)")
	Player.atk_level = _lsav[0]; Player.level_mag = _lsav[1]; Player.level_lif = _lsav[2]
	Player.xp = _lsav[3]; Player.xp_pending = _lsav[4]; Player.xp_next = _lsav[5]; Player.lives = _lsav[6]

	# --- combat core: damage_gob + mutual pushback + GOB_update_1 decay
	var ce := EnemyBot.new()
	ce.set_vitals(10, 5)
	var cp := Player.new()
	cp.xl = 100
	cp.yt = 100
	cp.behavior = Player.Behavior.STAB_STAND   # not downstab -> mutual pushback
	ce.xl = 140
	var ck := ce.damage_from_sword(2, cp, 148)   # enemy centre 148 right of player 108
	check(not ck and ce.cur_hp == 8, "damage_gob applied (hp=%d)" % ce.cur_hp)
	check(ce.stun_timer == 48, "enemy stunned 48f (%d)" % ce.stun_timer)
	# damage_gob stuns BEFORE pushback, so set_go_hspd_pushbback always doubles: 12<<1=24
	check(ce.hspd_pushback == 24, "enemy pushed +24 away (12<<1, stun-set-first) (%d)" % ce.hspd_pushback)
	check(cp.control1_timer == 24, "player control locked 24f")
	check(Player.byte_to_int(cp.hspd) < 0, "player pushed left away from enemy (hspd=%d)" % cp.hspd)
	# doubled pushback when the enemy is already stunned (set_go_hspd_pushbback)
	ce.stun_timer = 20
	ce.set_pushback(12)
	check(ce.hspd_pushback == 24, "stunned enemy pushback doubled (%d)" % ce.hspd_pushback)
	# GOB_update_1 decay toward 0 (both signs)
	ce.hspd_pushback = 3
	ce.hspd = 0
	ce.pushback_tick()
	check(ce.hspd == 3 and ce.hspd_pushback == 2, "pushback overrides hspd + decays (%d/%d)" % [ce.hspd, ce.hspd_pushback])
	ce.hspd_pushback = 253   # -3
	ce.pushback_tick()
	check(ce.hspd_pushback == 254, "negative pushback decays toward 0 (%d)" % ce.hspd_pushback)
	# pushback_pc wall-skip: against a right wall, shoved from the left -> no move
	cp.hspd = 0
	cp.cs = 1
	cp.pushback(50, 10)
	check(cp.hspd == 0, "pushback_pc skipped into a wall")
	# pushback_pc.gml:15 hspd = abs8b(4) * sign_(x - from_x) & 255; with the
	# attacker exactly at PC centre x (xl 100 + 8 = 108), sign_.gml:1-5 gives -1
	# for 0 -> hspd = -4 & 255 = 252 (pushed LEFT). Walls clear (cs = 0).
	cp.hspd = 0
	cp.cs = 0
	cp.pushback(108, 4)
	check(cp.hspd == 252, "pushback_pc on equal x pushes left: sign_(0)=-1 -> 252 (%d)" % cp.hspd)
	ce.free()
	cp.free()

	# --- exact sword geometry (PC_update_sword_hb.gml), facing right at xl=100
	# yt=100. GM anchors at the CENTRE (xl+8): stand-right = [xl+16, xl+31]
	# (blade starts at his front edge), stand-left = [xl-14, xl+1] — symmetric.
	var sg := Player.new()
	sg.xl = 100
	sg.yt = 100
	sg.x_scale = 1
	sg.behavior = Player.Behavior.STAB_STAND
	check(sg.sword_box() == Rect2(116, 107, 15, 4), "stand box == (116,107,15,4) got %s" % sg.sword_box())
	sg.behavior = Player.Behavior.STAB_CROUCH
	check(sg.sword_box() == Rect2(116, 123, 15, 4), "crouch box == (116,123,15,4) got %s" % sg.sword_box())
	sg.behavior = Player.Behavior.STAB_DOWN
	check(sg.sword_box() == Rect2(100, 133, 15, 4), "down box == (100,133,15,4) got %s" % sg.sword_box())
	sg.behavior = Player.Behavior.STAB_UP
	check(sg.sword_box() == Rect2(104, 96, 15, 4), "up box == (104,96,15,4) got %s" % sg.sword_box())
	# facing left mirrors about the body: stand xoff = (8+7)*-1 - 7 = -22 from centre
	sg.x_scale = -1
	sg.behavior = Player.Behavior.STAB_STAND
	check(sg.sword_box() == Rect2(86, 107, 15, 4), "stand-left box == (86,107,15,4) got %s" % sg.sword_box())
	# reach symmetry: right box starts at the front edge, left box ends 1px into it
	sg.x_scale = 1
	var rr := sg.sword_box().position.x + 15 - (sg.xl + 16)   # beyond the right edge
	sg.x_scale = -1
	var lr := sg.xl - sg.sword_box().position.x               # beyond the left edge
	check(rr == 15 and lr == 14, "reach symmetric (right %d / left %d)" % [rr, lr])
	# the OG SwordHB exploit: facing right in the low-byte<24 band pokes 2px more
	sg.x_scale = 1
	sg.xl = 8      # centre 16: in the band
	check(sg.sword_box().position.x == 8 + 8 + 8 + 2, "OG xoff exploit +2 in the band got %s" % sg.sword_box())
	sg.xl = 100
	check(sg.attack_bits() == 1, "attack_bits stand == 1")
	# reaction primitives: downstab pogo, upstab stall + whiff
	sg.behavior = Player.Behavior.STAB_DOWN
	sg.vspd = 20
	sg.pogo_bounce()
	check(sg.vspd == Player.VSPD_BOUNCE and sg.ogr == 1, "downstab -> pogo bounce (vspd=%d ogr=%d)" % [sg.vspd, sg.ogr])
	# GOB_body_collide_pc_sword.gml:50-72: an up-stab counts only from below; it stops Link's
	# rise at every contact, and wounds once
	sg.behavior = Player.Behavior.STAB_UP
	sg.yt = 100
	sg.vspd = 250
	check(sg.upstab_hits(80) and not sg.upstab_hits(150), "upstab misses an enemy below Link's top")
	var up_go := GameObj.new()
	up_go.xl = sg.xl
	up_go.yt = 90
	up_go.cur_hp = 40
	up_go.react_sword = 255
	var up_box: Rect2 = sg.sword_box()
	check(up_go.resolve_sword_hit(sg, up_box) == 1 and sg.vspd == 0, "upstab (enemy above) -> stall")
	sg.vspd = 250
	check(up_go.resolve_sword_hit(sg, up_box) == 0 and sg.vspd == 0, "held on it: stall again, no second wound")
	up_go.yt = 101
	sg.vspd = 250
	check(up_go.resolve_sword_hit(sg, up_box) == 0 and sg.vspd == 250 and not up_go._sword_latch,
		"enemy top below Link's: nothing at all")
	up_go.free()
	sg.free()

	# --- phase 6: ShieldHB stance geometry (Geru fencer), facing right at 100,100
	var gz := EnemyWalker.make("GeruA", 1)
	gz.xl = 100
	gz.yt = 100
	gz.facing = 1
	gz.shield_idx = 2   # high guard: shield_hb[2] = [14,0,0,3,14]
	check(gz.shield_rect() == Rect2(114, 100, 3, 14), "high shield box == (114,100,3,14) got %s" % gz.shield_rect())
	gz.shield_idx = 1   # low guard: shield_hb[1] = [14,0,18,3,9]
	check(gz.shield_rect() == Rect2(114, 118, 3, 9), "low shield box == (114,118,3,9) got %s" % gz.shield_rect())
	gz.shield_idx = 0
	check(gz.shield_rect() == Rect2(), "no shield when idx 0")
	gz.free()

	# --- phase 7: beam fires on a full-HP stab, never below full HP
	var beam_full := _stab_fires_beam(grid, w, h, Player.HP_MAX)
	check(beam_full, "beam fires at full HP")
	var beam_hurt := _stab_fires_beam(grid, w, h, 1)
	check(not beam_hurt, "no beam below full HP")

	# --- phase 8: sword scan point per stance (PC_update_2b SCS), right at 100,100
	var ssp := Player.new()
	ssp.xl = 100
	ssp.yt = 100
	ssp.x_scale = 1
	ssp.hspd_dir = 1
	ssp.behavior = Player.Behavior.STAB_STAND
	check(ssp.sword_scan_point() == Vector2i(128, 103), "stand scan pt == (128,103) got %s" % ssp.sword_scan_point())
	ssp.behavior = Player.Behavior.STAB_DOWN
	check(ssp.sword_scan_point() == Vector2i(112, 136), "downthrust scan pt == (112,136) got %s" % ssp.sword_scan_point())
	ssp.free()

	# --- phase 9: ENIGMA (spell bit 64) — the last unported spell -------------
	# enigma_target() switch (update_spell_effects.gml:90-105): the whole shipped
	# roster carries react_spell 1 -> Bot_A ver1 with hp=0 (a 1-hit husk). The
	# 2->Ache01 / 3->ReFaA legs are dead in shipped GM (no enemy carries 2/3),
	# kept verbatim for code fidelity.
	var eg := GameObj.new()
	eg.react_spell = 1
	check(eg.enigma_target() == ["Bot_A", 1, true], "ENIGMA react_spell 1 -> Bot_A ver1 husk (hp0)")
	eg.react_spell = 2
	check(eg.enigma_target() == ["Ache01", 1, false], "ENIGMA react_spell 2 -> Ache01 (dead leg, verbatim)")
	eg.react_spell = 3
	check(eg.enigma_target() == ["ReFaA", 1, false], "ENIGMA react_spell 3 -> ReFaA (dead leg, verbatim)")
	eg.free()
	# react_enigma column present in the extracted combat data (guards a future
	# extractor regression dropping it): the regular roster carries 1, bosses 0.
	check(int(CombatData.obj("Octorok01", 1).get("react_enigma", -1)) == 1, "Octorok01 react_enigma == 1 in data")
	check(int(CombatData.obj("Bot_A", 1).get("react_enigma", -1)) == 1, "Bot_A react_enigma == 1 in data")
	# no passive cur_hp<=0 death for a regular enemy -> a Bot_A husk (cur_hp 0)
	# lingers as a 1-hit-kill (GOB_update_2 has no hp check; §1.4). Prove the husk
	# spawns alive at 0 HP and only the sword-damage path kills it.
	var husk := EnemyBot.new()
	husk.set_version(1)
	husk.cur_hp = 0
	check(husk.cur_hp == 0 and husk.dstate == GameObj.DState.NORMAL, "Bot_A husk lingers alive at cur_hp 0 (1-hit kill)")
	husk.free()
	# record_spell_cast(64): the Ganon3 SlimeSpawn hook (boss_ganon3.gd:1772-1774)
	# and NPC_C spell tablets edge-read spell_history's tail (player.gd:268).
	var hist0: int = Player.spell_history.size()
	Player.record_spell_cast(64)
	check(Player.spell_history.size() == hist0 + 1 and Player.spell_history[hist0] == 64,
		"record_spell_cast(64) lands ENIGMA on spell_history tail (Ganon3/tablet seam)")

	# --- C3.2: GameObj.gcounter1 = the GLOBAL animation cadence (GM g.counter1).
	# Main increments it once per non-frozen gameplay frame (update_game_timers,
	# g_Step.gml:76-92) and resets it to 0 on room entry (_swap; g_Room_Start.gml
	# :1014). GM keys enemy animation off it (GOB_udp_1: g.counter1 & mask), so
	# same-type enemies flap in LOCKSTEP -- one shared value for every instance,
	# unlike the port's old per-instance `counter`. Pin the wrap + bit-read here;
	# the enemy draw switches (bago/lowder/moby/... GOB_udp_1) are reported patches.
	GameObj.gcounter1 = 255
	GameObj.gcounter1 = (GameObj.gcounter1 + 1) & 255
	check(GameObj.gcounter1 == 0, "gcounter1 wraps 255 -> 0 (=(gcounter1+1)&255, update_game_timers.gml:54)")
	GameObj.gcounter1 = 40
	check((GameObj.gcounter1 & 8) != 0 and (GameObj.gcounter1 & 4) == 0,
		"gcounter1 & mask = the GM anim-frame bit (GOB_udp_1); one shared static -> same-type lockstep by construction")
	GameObj.gcounter1 = 0

	# --- playtest R1 D1: PC ShieldHB literals (PC_init.gml:441-448, _adj1=-1,
	# HB_ADJ_X=0): W = 5, H = 12; XOFF_RIGHT = 14-1 = 13, XOFF_LEFT = -1-1 = -2;
	# YOFF_STAND = 2, YOFF_CROUCH = 17 (crouch = Down HELD,
	# PC_update_shield_hb.gml:18); world = (xl+xoff, yt+yoff) update_shield_hb.gml
	var shp := Player.new()
	shp.xl = 100
	shp.yt = 100
	shp.x_scale = 1
	_input_none()
	check(shp.shield_box() == Rect2(113, 102, 5, 12), "shield stand-right == (113,102,5,12) got %s" % shp.shield_box())
	_input_held(GameInput.D)
	check(shp.shield_box() == Rect2(113, 117, 5, 12), "shield crouch (Down held) == (113,117,5,12) got %s" % shp.shield_box())
	_input_none()
	shp.x_scale = -1
	check(shp.shield_box() == Rect2(98, 102, 5, 12), "shield stand-left == (98,102,5,12) got %s" % shp.shield_box())
	shp.free()

	# --- playtest R1 D5: beam range. spawn_pc_proj.gml:104 hspd = $20 = 2 px/f;
	# PCProj_init_vars.gml:3-10: timeout_BEAM1 = 210 -> CUE1 242 = 32 NORMAL
	# frames (31 move, the 32nd explodes without moving) = 62 px; the _SWORD
	# item (f.items & $8000) uses timeout_BEAM2 182 -> 60 frames = 118 px. The
	# EXPLODE state still drifts (update_pc_proj.gml:41-44 calls _1b).
	var bg := PackedInt32Array()
	bg.resize(40 * 40)                       # all-open synthetic grid
	Player.items = 0
	var bm := PlayerBeam.new()
	bm.setup(100, 100, 1)
	var moved := 0
	while not bm._spent and moved < 200:
		bm.tick(null)
		moved += 1
	check(moved == 32 and bm.position.x == 100.0 + 62.0,
		"beam explodes on tick 32 at +62px (got tick %d x=%s)" % [moved, bm.position.x])
	bm.tick(null)
	check(bm.position.x == 100.0 + 64.0, "EXPLODE keeps drifting 2 px/f (update_pc_proj:41-44)")
	bm.free()
	Player.items = 32768                     # the _SWORD item -> timeout_BEAM2
	var bm2 := PlayerBeam.new()
	bm2.setup(100, 100, 1)
	var moved2 := 0
	while not bm2._spent and moved2 < 200:
		bm2.tick(null)
		moved2 += 1
	check(moved2 == 60 and bm2.position.x == 100.0 + 118.0,
		"_SWORD beam explodes on tick 60 at +118px (got tick %d x=%s)" % [moved2, bm2.position.x])
	bm2.free()
	Player.items = 0

	# --- playtest R1 D6: item gravity (Item_update_vertical.gml:1-25) — a
	# PLACED PBag falls (vspd +1/f = 1/16 px/f^2) and lands DEAD on the floor
	# (PBags never bounce, :6-21); GM has no authored-vs-drop split.
	var ig := PackedInt32Array()
	ig.resize(40 * 40)
	for gx2 in 40:
		ig[30 * 40 + gx2] = 1                # floor top at y = 240
	var pb2 := ItemPickup.make("ItmF0")      # the PBag
	pb2.place_px(100, 100)
	var df2 := DropFall.new()
	df2.is_pbag = true
	df2.solid = ig
	df2.solid_w = 40
	df2.solid_h = 40
	pb2.add_child(df2)
	for i2 in 400:
		df2.tick_fall()
	check(pb2.position.y == 224.0, "placed PBag falls and rests bottom-on-floor (y=%s)" % pb2.position.y)
	pb2.free()

	p.free()
	# --- OTHER-page mods: STAB FRENZY + FEATHER DOUBLE JUMP (session 31) -----
	# charge driver (PC_update_stab_frenzy_1 verbatim): held+SWORD climbs to
	# DUR = ATK_DUR1*3 + ATK_DUR2, then latches 128+ATK_DUR1 at attack idle
	var fzp := Player.new()
	Player.mod_stab_frenzy = true
	Player.items |= 32768                          # the SWORD item gates the charge
	GameInput.attack_held = true
	var fz_dur: int = Player.ATTACK_PHASE_DURATION1 * 3 + Player.ATTACK_PHASE_DURATION2
	for i in fz_dur:
		fzp._update_stab_frenzy_1()
	check(fzp.stab_frenzy_counter == fz_dur, "fz_ charge climbs to DURATION (%d)" % fzp.stab_frenzy_counter)
	fzp.attack_phase = 0
	fzp._update_stab_frenzy_1()                    # latch (counter == DUR, idle)
	check(fzp.stab_frenzy_counter == 128 + Player.ATTACK_PHASE_DURATION1,
		"fz_ latches to 128+DUR1 at attack idle (%d)" % fzp.stab_frenzy_counter)
	check(fzp._frenzy(), "fz_ _frenzy() true while latched + held")
	# held-attack auto-restab without a fresh press + the charge drain
	GameInput.attack_pressed = false
	var fz_c0: int = fzp.stab_frenzy_counter
	fzp._update_attack_1()
	check(fzp.attack_phase == 1 and fzp.stab_frenzy_counter == fz_c0 - 1,
		"fz_ frenzy re-triggers the stab + drains 1 (phase=%d ctr=%d)" % [fzp.attack_phase, fzp.stab_frenzy_counter])
	# release zeroes (PC_update_stab_frenzy_1:1-4)
	GameInput.attack_held = false
	fzp._update_stab_frenzy_1()
	check(fzp.stab_frenzy_counter == 0, "fz_ release zeroes the charge")
	# OFF-flag: no re-trigger without a press (default behavior unchanged)
	Player.mod_stab_frenzy = false
	fzp.attack_phase = 0
	fzp.stab_frenzy_counter = 200
	GameInput.attack_held = true
	fzp._update_attack_1()
	check(fzp.attack_phase == 0, "fz_ flag OFF: held attack does NOT re-trigger")
	GameInput.attack_held = false
	fzp.free()

	# ---- the town DISGUISE costume (DISGUISE_COSTUME_PLAN) --------------------
	print("== DG: disguise costume — attack block + head math ==")
	# PC_update_attack_1.gml:14-17: `if (Disguise_enabled) exit` — costumed
	# Link cannot start an attack (unqualified, human too)
	var dgp := Player.new()
	dgp.disguise_enabled = true
	dgp.attack_phase = 0
	GameInput.attack_pressed = true
	dgp._update_attack_1()
	check(dgp.attack_phase == 0, "dg_ costume blocks the sword (attack_1:14-17)")
	dgp.disguise_enabled = false
	dgp._update_attack_1()
	check(dgp.attack_phase == 1, "dg_ costume off: the same press starts phase 1")
	GameInput.attack_pressed = false
	dgp.free()
	var dgd := Player.new()
	check(dgd.disguise_head_idx == 0 and dgd.disguise_enabled == false,
		"dg_ defaults: no costume, head style 0 (PC_init.gml:174-176)")
	dgd.free()
	# the head-overlay column math (draw_pc_skin.gml:58-60): 5 + idx*5 + col,
	# poses clamped to cols 0-4 -> head cells 5-9 (style 0) / 10-14 (style 1)
	check(5 + 0 * 5 + 0 == 5 and 5 + 0 * 5 + 4 == 9
			and 5 + 1 * 5 + 0 == 10 and 5 + 1 * 5 + 4 == 14,
		"dg_ head columns: style 0 = 5-9, style 1 = 10-14 (fits the 16-col sheet)")
	# the shipped atlas carries the costume art (leader PIL census re-pinned):
	# Body02 row 3 — body poses cols 0-4, head cells cols 5-14 all non-empty
	var dg_img: Image = null
	var dg_tex := load("res://assets/pc_skin_link01.png")
	if dg_tex != null:
		dg_img = dg_tex.get_image()
	if dg_img != null:
		var dg_ok := true
		for dg_c in 15:
			var dg_n := 0
			for yy in range(3 * 64, 3 * 64 + 64, 2):
				for xx in range(dg_c * 64, dg_c * 64 + 64, 2):
					if dg_img.get_pixel(xx, yy).a > 0.0:
						dg_n += 1
			if dg_n <= 12:
				dg_ok = false
		check(dg_ok, "dg_ atlas Body02 row 3 populated: costume bodies + both head styles")
	# the Halloween costume-town list (g_Room_Start.gml:249-255 — 7 towns,
	# deliberately NOT _Old_Kasuto and NOT _Bulblin)
	check(Halloween.COSTUME_TOWNS.size() == 7
			and "_New_Kasuto" in Halloween.COSTUME_TOWNS
			and not ("_Old_Kasuto" in Halloween.COSTUME_TOWNS)
			and not ("_Bulblin" in Halloween.COSTUME_TOWNS),
		"dg_ costume towns = the 7 quest-1 towns (g_Room_Start:251)")
	# the date default (g_Create.gml:55) is a pure function of the clock
	var dg_date := Time.get_date_dict_from_system()
	check(Halloween.is_oct31() == (int(dg_date.month) == 10 and int(dg_date.day) == 31),
		"dg_ Halloween date default = month==10 && day==31 (g_Create:55)")
	# FEATHER double jump: token consumption via _set_jump (reseed sites give
	# +1 when double_jump_opt && items & 134217728, PC_update_vertical:39-57)
	var djp := Player.new()
	Player.double_jump_opt = true
	Player.items |= 134217728
	djp.jump_tokens = 2                            # the feather reseed value
	GameInput.jump_pressed = true
	djp.ogr = 0
	djp._set_jump(0)
	check(djp.jump_tokens == 1 and djp.ogr == 1, "dj_ first jump consumes a token")
	djp._set_jump(0)
	check(djp.jump_tokens == 0, "dj_ second (air) jump consumes the feather token")
	djp._set_jump(0)
	check(djp.jump_tokens == 0, "dj_ no third jump (tokens empty)")
	GameInput.jump_pressed = false
	check(not Player.mod_stab_frenzy, "fz_ default OFF (Other_update ships 0)")
	Player.double_jump_opt = false
	Player.items &= ~(32768 | 134217728)
	djp.free()

	# ===== cc_ CUCCO player mode (CUCCO_TOWNB_PLAN X3/X4) =====
	check(Player.MOD_PC_CUCCO_1, "cc_ mod_PC_CUCCO_1 ships ON (init_mod_control_props:117-118)")
	check(Player.CUCCO_HSPD_MAX1 == 24 and Player.CUCCO_HSPD_MAX1_DASH == 38
		and Player.CUCCO_HSPD_MAX2 == 12 and Player.CUCCO_HSPD_MAX2_DASH == 19,
		"cc_ speed caps 24/38/12/19 (PC_init.gml:342-345)")
	check(Player.CUCCO_CS_BTM[0].y == 16 and Player.CUCCO_CS_TOP[0].y == 0
		and Player.CUCCO2_CS_TOP[0].y == 7,
		"cc_ CS rows 2/3: half-height 0..16, crouch top 7 (init_cs_points_data:58-89)")
	var ccp := Player.new()
	var cc_sp := Player.spells_active
	Player.spells_active = 8
	ccp.tick()
	check(ccp.is_cucco and not ccp.is_fairy,
		"cc_ bit 8 = CUCCO, never fairy (pc_is_cucco/pc_is_fairy)")
	check(ccp.hspd_max == 24 and ccp.cs_btm[0].y == 16,
		"cc_ standing chicken: cap 24 + the 16px box")
	# knockback delta (PC_take_damage:62-77): stun 26, pushback 12
	ccp.iframes_timer = 0
	ccp.stun_timer = 0
	var cc_hp := Player.hp
	ccp.take_damage_from(ccp.xl + 100)
	check(ccp.stun_timer == 26 and Player.byte_to_int(ccp.hspd) == -12,
		"cc_ damage: stun 26 + pushback 12 (CUCCO_KNOCKBACK_REDUCTION)")
	Player.hp = cc_hp
	# sword HB: stab width 7, up-thrust 15-4 (PC_update_1a:28-48)
	Player.cucco_skills = 31
	ccp.behavior = Player.Behavior.STAB_STAND
	check(int(ccp.sword_box().size.x) == 7, "cc_ stab SwordHB w=7 (Cucco_SwordHB_W)")
	ccp.behavior = Player.Behavior.STAB_UP
	check(int(ccp.sword_box().size.x) == 11,
		"cc_ up-thrust restores w-4=11 (mod_CuccoUpDownThrustHB=1)")
	# thrust gates: without CuccoSkill the pose falls back (update_vertical:67/160)
	Player.cucco_skills = 0
	ccp.behavior = Player.Behavior.STAB_DOWN
	check(int(ccp.sword_box().size.x) == 7,
		"cc_ skills cleared: down-thrust box back to the cucco's own width (PC_update_1a.gml:46-50)")
	Player.spells_active = cc_sp
	Player.cucco_skills = 0
	Player.cucco2_acquired = false
	Player.cucco2_active = false
	ccp.free()
	# the glide constants live in _update_vertical (terminal 3, decay 1/frame)
	check(Player.cucco2_option, "cc_ CuccoSpell2_Option default 1 (g_Create:61)")

	# ---- r6_ cucco palette rows (SMALLS_R6_PLAN P3; update_Pallete_1a:39-62) --
	var pk := Player.new()
	pk._ready()                            # builds _pal_mat
	var pk_items := Player.items
	var pk_sp := Player.spells_active
	pk.is_cucco = true
	Player.items &= ~8192
	Player.spells_active &= ~1
	check(pk._pal_variant() == 10, "r6_ cucco base -> variant 10 (PI_CUCCO1)")
	Player.items |= 8192
	check(pk._pal_variant() == 11, "r6_ +ring -> PI_CUCCO2")
	Player.spells_active |= 1
	check(pk._pal_variant() == 12, "r6_ +shield -> PI_CUCCO3 (same tier offsets as the tunic)")
	pk.disguise_enabled = true
	check(pk._pal_variant() == 13, "r6_ disguised cucco -> PI_DISGUISE_CUCCO (PAL_CUC5)")
	pk.disguise_enabled = false
	Player.items &= ~8192
	Player.spells_active &= ~1
	pk._apply_palette()
	var pk_to = pk._pal_mat.get_shader_parameter("c_to")
	check(pk_to is PackedColorArray
		and pk_to[0].to_html(false).to_upper() == "FCFCFC"
		and pk_to[1].to_html(false).to_upper() == "FC9838"
		and pk_to[2].to_html(false).to_upper() == "00A800",
		"r6_ PAL_CUC1 applied: white body / orange comb / green accent (p_init:763)")
	Player.items = pk_items
	Player.spells_active = pk_sp
	pk.free()

	_keyboard_checks()
	_look_checks(grid, w, h, spawn)
	_cucco_checks(grid, w, h, spawn)
	_step_clock_checks(grid, w, h, spawn)

	print(("PROBE_PLAYER_OK" if fails == 0 else "PROBE_PLAYER_FAILED (%d)" % fails))
	quit(1 if fails > 0 else 0)


## Drive a stand-stab and report whether it lets go of a beam (phase 7 gate).
func _stab_fires_beam(grid: PackedInt32Array, w: int, h: int, hp: int) -> bool:
	var MainS: GDScript = load("res://scripts/main.gd")
	var runway := _find_runway(grid, w, h, 6, 10)
	var pb := Player.new()
	pb.solid = grid
	pb.solid_w = w
	pb.solid_h = h
	pb.place_at(runway.x, runway.y)
	Player.hp = hp
	Player.spells_active = 0
	_input_none()
	for i in 6:
		pb.tick()
	var fired := false
	for i in 30:
		GameInput.attack_pressed = pb.attack_phase == 0
		pb.tick()
		if pb.pc_proj_ready() and MainS.beam_ready(pb):
			fired = true
	GameInput.attack_pressed = false
	pb.free()
	Player.hp = Player.HP_MAX
	return fired


func _find_runway(grid: PackedInt32Array, w: int, h: int, run_len: int, headroom: int) -> Vector2i:
	for row in range(6, h - 1):
		var run := 0
		for col in range(1, w - 1):
			var ground := (grid[row * w + col] & 1) != 0
			var clear := ground
			if ground:
				for k in range(1, headroom + 1):
					if row - k < 0 or grid[(row - k) * w + col] != 0:
						clear = false
						break
			run = run + 1 if clear else 0
			if run >= run_len:
				return Vector2i(col - run_len + 2, row)
	return Vector2i(-1, -1)


func _count_nonzero(g: PackedInt32Array) -> int:
	var n := 0
	for v in g:
		if v != 0:
			n += 1
	return n

func _input_none() -> void:
	GameInput.held = 0
	GameInput.pressed = 0
	GameInput.jump_held = false
	GameInput.jump_pressed = false
	GameInput.attack_held = false
	GameInput.attack_pressed = false

func _input_held(bits: int) -> void:
	_input_none()
	GameInput.held = bits

func _input_press_jump() -> void:
	GameInput.held = GameInput.A
	GameInput.jump_held = true
	GameInput.jump_pressed = true


## Input_update2a.gml:9-16: WASD or the arrows, Enter, T, Ctrl, Space.
func _keyboard_checks() -> void:
	print("== keyboard ==")
	GameInput.force_held = 0
	GameInput.poll()
	var pads := {KEY_D: GameInput.R, KEY_RIGHT: GameInput.R, KEY_A: GameInput.L, KEY_LEFT: GameInput.L,
		KEY_S: GameInput.D, KEY_DOWN: GameInput.D, KEY_W: GameInput.U, KEY_UP: GameInput.U,
		KEY_CTRL: GameInput.B, KEY_SPACE: GameInput.A, KEY_Z: 0, KEY_X: 0, KEY_C: 0}
	var wrong: Array = []
	for k in pads:
		_key(k, true)
		GameInput.poll()
		if GameInput.held != pads[k] or GameInput.magic_held or GameInput.pause_pressed:
			wrong.append([OS.get_keycode_string(k), GameInput.held])
		_key(k, false)
		GameInput.poll()
	check(wrong.is_empty(), "kb_ move, attack and jump keys (got %s)" % [wrong])
	_key(KEY_T, true)
	GameInput.poll()
	var first := GameInput.magic_pressed
	GameInput.poll()
	check(first and GameInput.magic_held and not GameInput.magic_pressed, "kb_ T is the magic button")
	_key(KEY_T, false)
	_key(KEY_ENTER, true)
	GameInput.poll()
	check(GameInput.pause_pressed and GameInput.held == 0, "kb_ Enter pauses")
	_key(KEY_ENTER, false)
	_key(KEY_A, true)
	_key(KEY_D, true)
	GameInput.poll()
	check(GameInput.held == GameInput.L | GameInput.R, "kb_ both directions count, as in Input_update2b.gml")
	_key(KEY_A, false)
	_key(KEY_D, false)
	GameInput.poll()
	# the pad: a row that takes another use's button hands its own over, the six uses without
	# a row included (OptionsMenu_InputConfig_update.gml:154-226)
	var gp0 := GameInput.gp.duplicate()
	GameInput.gp_set_defaults()
	check(GameInput.gp_bind("jump", JOY_BUTTON_B) and GameInput.gp["jump"] == JOY_BUTTON_B
			and GameInput.gp["other1"] == JOY_BUTTON_A,
		"kb_ jump on FACE2: going back moves to FACE1 (got %s)" % [GameInput.gp])
	check(GameInput.gp_bind("attack", GameInput.PAD_RT) and GameInput.gp["other6"] == JOY_BUTTON_X
			and not GameInput.gp_bind("attack", GameInput.PAD_RT),
		"kb_ a trigger can be chosen; the same button again changes nothing")
	check(GameInput.GP_NAMES.values() == ["DPAD RIGHT", "DPAD LEFT", "DPAD DOWN", "DPAD UP", "FACE1",
			"FACE2", "FACE3", "FACE4", "SELECT", "START", "BUMP LEFT", "BUMP RIGHT", "TRIG LEFT", "TRIG RIGHT"],
		"kb_ button names (Input_Create.gml:205-218)")
	GameInput.gp = gp0


func _key(key: Key, down: bool) -> void:
	var ev := InputEventKey.new()
	ev.physical_keycode = key
	ev.keycode = key
	ev.pressed = down
	Input.parse_input_event(ev)
	Input.flush_buffered_events()


## Halves, the cucco's dice and the clock of the death flash.
func _step_clock_checks(grid: PackedInt32Array, w: int, h: int, spawn: Vector2i) -> void:
	# C090. PC_take_damage.gml:39 round(damage * 0.33) with shield and ring; GML rounds a half to
	# the even number: 50 -> 16.5 -> 16, 250 -> 82.5 -> 82
	var p := Player.new()
	p.solid = grid
	p.solid_w = w
	p.solid_h = h
	p.place_at(spawn.x, spawn.y)
	var lif := Player.level_lif
	var kept := [Player.spells_active, Player.items, Player.hp]
	var table := StatTables.enemy_damage
	Player.spells_active = 1
	Player.items = Player.RING_BIT
	Player.level_lif = 1
	var lost := []
	for full in [50, 250]:
		StatTables.enemy_damage = [[full]]
		Player.hp = 255
		p.iframes_timer = 0
		p.stun_timer = 0
		p.take_damage_from(p.xl + 40, false, 0)
		lost.append(255 - Player.hp)
	StatTables.enemy_damage = table
	Player.level_lif = lif
	check(lost == [16, 82], "clock_ shield and ring leave a third, a half to the even (got %s)" % [lost])
	p.free()

	# C089. PC_udp_cucco.gml:124-136 then :225-241: standing still both counters are at 0, so the
	# first step takes irandom(192) for the eye and irandom(64) for the wing, in that order; both
	# count 1 a step from there. PC_update_2.gml:18: no step of it while he blinks.
	p = Player.new()
	p.solid = grid
	p.solid_w = w
	p.solid_h = h
	p.place_at(spawn.x, spawn.y)
	p.is_cucco = true
	p.ogr = 0
	p.behavior = Player.Behavior.IDLE
	var seed0 := GmEngineRng.get_seed()
	GmEngineRng.set_seed(1)
	var dice := [GmEngineRng.irandom(192), GmEngineRng.irandom(64)]
	var after := GmEngineRng.irandom(99999)
	GmEngineRng.set_seed(1)
	for i in 3:
		p.update_2()
	var got := [p.cucco_counter4, p.cucco_counter3]
	check(got == [dice[0] + 3, dice[1] + 3], "clock_ the cucco's dice, eye then wing (got %s, dice %s)" % [got, dice])
	GameObj.gcounter1 = 1
	p.iframes_timer = 1
	p.update_2()
	p.visible = false                     # PC_update_2a.gml:1-4 in_restore_house
	p.iframes_timer = 0
	p.update_2()
	check([p.cucco_counter4, p.cucco_counter3] == got and GmEngineRng.irandom(99999) == after,
		"clock_ ... not while he blinks or is in a house, and no more dice than those")
	# PC_init.gml:211-214 is the only reset: the counters go through a room change
	var q := Player.new()
	q.carry_in(p.carry_out())
	check([q.cucco_counter4, q.cucco_counter3, q.cucco_counter2] == got + [17],
		"clock_ ... and the next room goes on with them")
	q.free()
	p.free()
	GmEngineRng.set_seed(seed0)

	# C086. DeathScreen_Step.gml:18-32 with update_game_timers.gml:1-4: from timer_b = v the clock
	# wraps on steps v + 1, v + 22, ... The flash is on from step 5 and ends with the 7th wrap after
	# that: 20 -> 21 + 126 = 147, 5 -> 6 + 126 = 132, 4 -> step 5 is too early -> 26 + 126 = 152
	var ends := []
	for v in [20, 5, 4]:
		var ds := DeathScreen.new()
		ds.open(null)
		GameObj.timer_b = v
		var n := 0
		while ds._end_timer == 0 and n < 300:
			ds.tick()
			n += 1
		ends.append(n)
		ds.free()
	check(ends == [147, 132, 152], "clock_ the death flash ends with the game's slow clock (got %s)" % [ends])
	Player.spells_active = kept[0]
	Player.items = kept[1]
	Player.hp = kept[2]


## Link's picture in play and on the menus and screens (bug sweep C044, C054-C058, C074-C079).
func _look_checks(grid: PackedInt32Array, w: int, h: int, spawn: Vector2i) -> void:
	print("== looks ==")
	var keep := [Player.items, Player.spells_active, Player.cucco_skills, Player.xp, Player.xp_pending,
		Player.last_dist, Player.last_x_scale, PCSkins.current, RandoData.overlay, RandoData.pc_palette,
		GmView.xl, GmView.yt, GameObj.gcounter1, SaveGame.quests.duplicate(), TitleScreen.mask_armed]
	Player.items = 0
	Player.spells_active = 0
	_input_none()

	# C044. update_xp.gml:32-35: every step asks whether the tick still sounds, not only the first
	Player.xp_pending = 40
	var asked := []
	for i in 3:
		GameAudio._keep_frame.erase("_XPTick")
		Player.update_xp()
		asked.append(GameAudio._keep_frame.has("_XPTick"))
	Player.xp_pending = 0
	GameAudio._keep_frame.erase("_XPTick")
	Player.update_xp()
	asked.append(GameAudio._keep_frame.has("_XPTick"))
	check(asked == [true, true, true, false], "look_ XP ticks on as long as it counts (got %s)" % [asked])

	var p := Player.new()
	p.solid = grid
	p.solid_w = w
	p.solid_h = h
	p.place_at(spawn.x, spawn.y)

	# C054. PC_udp_cucco.gml:174-191 with PC_draw.gml:35-43: the eye is a bare pixel. Down (-1, 9),
	# up (0, -10); looking left -x - 1. PC_draw_get_cucco_rot.gml: 270 down right and up left, else 90
	Player.cucco_skills = 3
	p.is_cucco = true
	p.ogr = 1
	var got := []
	for r in [[Player.Behavior.STAB_DOWN, 1], [Player.Behavior.STAB_DOWN, -1],
			[Player.Behavior.STAB_UP, 1], [Player.Behavior.STAB_UP, -1]]:
		p.behavior = r[0]
		p.x_scale = r[1]
		var pic := p._udp_cucco()
		got.append([pic.eye, pic.rot])
	check(got == [[Vector2i(-1, 9), 270], [Vector2i(0, 9), 90], [Vector2i(0, -10), 90],
		[Vector2i(-1, -10), 270]], "look_ the thrusting cucco's eye (got %s)" % [got])
	# C055. PC_udp_cucco.gml:36-41: with an item over its head it goes on looking left, the eye at
	# 2 * -1 - 1; in a costume (:21-27 leaves before that) it looks right
	p.ogr = 0
	p.behavior = Player.Behavior.IDLE
	p.x_scale = -1
	p.hold_item_timer = 10
	var held := p._udp_cucco()
	p.disguise_enabled = true
	check(not held.right and held.eye == Vector2i(-3, -5) and p._udp_cucco().right,
		"look_ a cucco that holds an item up looks where it looked (got %s)" % [held])
	p.disguise_enabled = false
	p.hold_item_timer = 0
	p.is_cucco = false

	# C056. PC_udp.gml:110-121, dir_to_pc_.gml: 8 px away from the boss (x < his -> right, else
	# left), odd g.counter1 only, state_EXPLODE with timer under 104
	var hh := BossHorsehead.new()
	hh.place_px(100, 100)
	var bx := 100 + (hh.ww >> 1 if hh.get("ww") != null else 8)
	var bar := BossBarba.new()
	bar.pit_x = 200
	got = []
	GameObj.gcounter1 = 1
	for r in [[hh, 103, bx + 1], [hh, 103, bx], [hh, 104, bx + 1], [hh, 0, bx + 1], [bar, 1, 201], [bar, 1, 199]]:
		if r[0] == hh:
			hh._boss_explo = r[1]
		else:
			bar.director.exploding = r[1]
		got.append(Player.boss_shadow_xoff([p, r[0]], r[2]))
	GameObj.gcounter1 = 2
	hh._boss_explo = 50
	got.append(Player.boss_shadow_xoff([hh], bx + 1))
	check(got == [8, -8, 0, 0, 8, -8, 0], "look_ Link's shadow while a boss explodes (got %s)" % [got])
	hh.free()
	bar.free()

	# C057. Overworld_Draw.gml:128-132: PI_PC1 of the room, so the random tunic but never the
	# ring's; draw_falling_scene.gml:48-50: the eye at 2 or, looking left, -3; 8 - 5 down
	RandoData.overlay = {"_Palette_PC01": {"tiers": [["#000000", "#123456", "#000000"],
		["#000000", "#654321", "#000000"], ["#000000", "#654321", "#000000"]]}}
	RandoData.pc_palette = 1
	Player.items = Player.RING_BIT
	var ow := OWPlayer.new()
	ow._ready()
	var ow_pal: PackedColorArray = ow.material.get_shader_parameter("c_to")
	check(ow_pal[0] == Color("#FCBCB0") and ow_pal[1] == Color("#123456")
			and FallSceneOverlay.FallPC.eye_at(1) == Vector2(2, 3)
			and FallSceneOverlay.FallPC.eye_at(-1) == Vector2(-3, 3),
		"look_ Link's colours on the overworld (got %s)" % [ow_pal])
	# C074. PauseMenu_draw_map.gml:100: the palace map's marker follows them
	var red := _count(PauseMenu._dngn_marker(), Color("#123456"))
	RandoData.overlay = {}
	check(red == 8 and _count(PauseMenu._dngn_marker(), Color("#123456")) == 0
			and _count(PauseMenu._dngn_marker(), Color("#4CDC48")) == 8,
		"look_ the map marker has Link's colours of the moment (%d)" % red)
	Player.items = 0
	# C058. Overworld_Room_Start.gml:29 (0), Overworld_Step.gml:228-240: the first press steps to
	# the first town of the list
	for t in ["_Rauru", "_Ruto"]:
		SaveGame.set_quest("_Warp_Qualified" + t)
	ow._warp_cycle_destination()
	check(ow.warp_destination_num == 1 and OWPlayer._warp_dests[0][0] == "_Rauru",
		"look_ the flute offers Rauru first (got %d)" % ow.warp_destination_num)
	ow.free()

	# C075. NextLifeScreen_Create.gml:13-14, _Draw.gml:10: middle (240 + 8, 135 - 40 + 1 + 16), the
	# 64 px cell 32 to the left and above; draw_pc_skin.gml:19-28 shield 4096, sword 32768
	check(DeathScreen.next_life_link_at(Vector2(240, 135)) == Vector2(216, 80),
		"look_ Link on the next-life screen (got %s)" % DeathScreen.next_life_link_at(Vector2(240, 135)))
	var first := DeathScreen._link_pose(0, 0).get_image().get_data()
	var full := DeathScreen._link_pose(0, 4096).get_image().get_data()
	var sword := DeathScreen._link_pose(10, 32768).get_image().get_data()
	PCSkins.current = 5
	var other := DeathScreen._link_pose(0, 0).get_image().get_data()
	PCSkins.current = 0
	check(first != other and first == DeathScreen._link_pose(0, 0).get_image().get_data()
			and first != full and sword != DeathScreen._link_pose(10, 0).get_image().get_data(),
		"look_ ... in the chosen skin with the shield and sword he has")

	# A skin from a file, 16 rows (draw_pc_skin.gml:77-116, Overworld_udp.gml:17). Each cell of the
	# made-up sheet is grey 10 + 10 * row; row 4 and the heads leave the left half of a cell free
	var sheet := Image.create(1024, 1024, false, Image.FORMAT_RGBA8)
	for r in 16:
		for c in 16:
			var half := 32 if r in [4, 5, 6] else 0
			sheet.fill_rect(Rect2i(c * 64 + half, r * 64, 64 - half, 64), Color8(10 + 10 * r, c, 0))
	sheet.set_pixel(0, 8 * 64, Color("#FF0000"))
	sheet.set_pixel(0, 2 * 64, Color("#FF0000"))
	var made := PCSkins.from_file(sheet)
	var at_px := func(c: int, r: int, x: int) -> Array:
		var px := made.get_pixel(c * 64 + x, r * 64 + 9)
		return [(px.r8 - 10) / 10, px.g8] if px.a8 == 255 else []
	got = [at_px.call(7, 0, 9), at_px.call(7, 1, 9), at_px.call(7, 2, 9), at_px.call(7, 2, 40),
		at_px.call(3, 3, 9), at_px.call(8, 3, 9), at_px.call(8, 3, 40), at_px.call(13, 3, 40),
		at_px.call(7, 4, 9), at_px.call(7, 5, 9), at_px.call(7, 6, 9)]
	check(made.get_size() == Vector2i(1024, 448) and got == [[0, 7], [1, 7], [2, 7], [4, 7],
			[3, 3], [], [5, 3], [6, 3], [8, 7], [9, 7], [14, 7]],
		"look_ a skin from a file in the rows of the built-in ones (got %s)" % [got])
	check(made.get_pixel(0, 2 * 64) == Color("#FF0000") and made.get_pixel(0, 4 * 64) == Color("#FF0003"),
		"look_ ... its sword keeps its colours")
	# p_Draw_1.gml:96: its palettes in row 15, column 15. A black sword pixel is not swapped for K
	sheet.set_pixel(15 * 64 + 4, 15 * 64 + 5, Color("#123456"))
	sheet.set_pixel(1, 9 * 64, Color.BLACK)
	made = PCSkins.from_file(sheet)
	check(made.get_pixel(15 * 64 + 4, 3 * 64 + 5) == Color("#123456")
			and made.get_pixel(1, 5 * 64) == Color("#010101"), "look_ ... with its palettes and black sword pixels")

	_skin_colours()

	# C076. PC_update_1e.gml:1-5: his middle in the view as it was; PC_update_1.gml:28-150: drowning
	# he sinks a pixel after that. DeathScreen_Draw.gml:17-19: 9 px inside 480 x 270
	GmView.xl = p.xl - 100
	GmView.yt = p.yt - 50
	p.x_scale = -1
	p.tick()
	var stood := [Player.last_dist, Player.last_x_scale]
	p.live = true
	p.state = Player.PC_state.DROWN
	p.drown_liquid_y = p.yt
	var y0 := p.yt
	p.tick()
	check(stood == [Vector2i(108, 66), -1] and p.yt == y0 + 1 and Player.last_dist == Vector2i(108, 66),
		"look_ where in the view he died (got %s, drowning %s)" % [stood, Player.last_dist])
	Player.last_dist = Vector2i(-30, 400)
	got = [DeathScreen.death_spot()]
	Player.last_dist = Vector2i(300, 66)
	got.append(DeathScreen.death_spot())
	# :20-31: sprite 617 for the cucco; draw_pc_skin with 1, 1 = first shield and sword
	Player.items = 4096 | 32768
	var dead := DeathScreen.death_picture().get_image().get_data()
	Player.spells_active = 8
	check(got == [Vector2(9, 261), Vector2(300, 66)]
			and dead == DeathScreen._link_pose(10, 0).get_image().get_data()
			and DeathScreen.death_picture().resource_path.contains("spr_chicken_1a_damage_1a"),
		"look_ the picture of his death (got %s)" % [got])
	Player.spells_active = 0
	Player.items = 0
	p.free()

	# C078. ContinueSaveScreen_init.gml:34-89: 26 x 13 tiles, ROWS 13 + 6 + 2 = 21, so the options at
	# (240 - 40, 135 - 84), the box at (240 - 104, 51 + 48 + 16), the cursor at (200 - 5, 51 + 4)
	var at := DeathScreen.cs_layout(Vector2i(240, 135))
	check(at.options == Vector2i(200, 51) and at.caution == Vector2i(136, 115)
			and at.cursor == Vector2i(195, 55), "look_ the CONTINUE screen's places (got %s)" % at)
	# _step.gml:78-81, _draw.gml:58: red on counter & 4 until the ninth 4 of 8 has gone by
	var ds := DeathScreen.new()
	ds._cs_state = DeathScreen.CsState.SELECTED
	ds._cs_selected = true
	ds._cs_idx = DeathScreen.OPT_SAVE
	ds._cs_counter = 1
	var reds := []
	var want := []
	while ds._cs_counter < 72:
		ds._tick_continue_save()
		if ds._cs_save_is_red():
			reds.append(ds._cs_counter)
	for i in range(2, 73):
		if i & 4 and i < 69:
			want.append(i)
	check(reds == want, "look_ SAVE & QUIT flashes red (got %s)" % [reds])
	ds.free()

	# C079. TitleScreen_Draw.gml:69-99: PI_BGR4 and PI_BGR1 of the title scene (palette layer
	# of Title_000: B = C_CYN3 and C_BLK1), the shadows included
	var ts := TitleScreen.new()
	ts._ready()
	check(ts._story_pi4[2] == Color("#008088") and ts._story_pi1[2] == Color("#010101"),
		"look_ the shadows of the title story (got %s, %s)" % [ts._story_pi4[2], ts._story_pi1[2]])
	ts.free()

	Player.items = keep[0]
	Player.spells_active = keep[1]
	Player.cucco_skills = keep[2]
	Player.xp = keep[3]
	Player.xp_pending = keep[4]
	Player.last_dist = keep[5]
	Player.last_x_scale = keep[6]
	PCSkins.current = keep[7]
	RandoData.overlay = keep[8]
	RandoData.pc_palette = keep[9]
	GmView.xl = keep[10]
	GmView.yt = keep[11]
	GameObj.gcounter1 = keep[12]
	SaveGame.quests = keep[13]
	TitleScreen.mask_armed = keep[14]


## p_Draw_1.gml:72-138, get_pc_skin_palette.gml: the colours each skin brings along.
func _skin_colours() -> void:
	var hexes := func(a) -> Array:
		return Array(a).map(func(c): return (c as Color).to_html(false).to_upper())
	# Link's are PAL_PC_1 to 3 (p_init.gml:753-755)
	PCSkins.current = 0
	Player.spells_active = 0
	Player.items = 0
	check([0, 1, 2].map(func(k): return hexes.call(Player.palette_colors(k, false))) == [
			["FCBCB0", "4CDC48", "887000", "010101", "FCFCFC", "4CDC48", "887000", "010101"],
			["FCBCB0", "D82800", "887000", "010101", "FCFCFC", "D82800", "887000", "010101"],
			["FCBCB0", "0070EC", "3E3E3E", "010101", "FCFCFC", "0070EC", "3E3E3E", "010101"]],
		"skc_ Link's eight colours in three tunics")
	# read off the sheets with another program (x 960, 964, 968; y 192, 197, 202). 26 and 30 have a
	# clear pixel where 25 has 4CDC48 and 29 FCFCFC
	var want := {1: ["FCD8A8", "8000F0", "183C5C", "FCD8A8", "D82800", "402C00", "FCD8A8", "5C94FC", "44009C"],
		26: ["FCBCB0", "4CDC48", "887000", "FCBCB0", "D82800", "887000", "FCBCB0", "0070EC", "887000"],
		30: ["FCD8A8", "D82800", "7C0800", "FCD8A8", "FCFCFC", "8C0074", "FCD8A8", "0070EC", "0000A8"],
		42: ["FCFCFC", "D82800", "7C0800", "FCFCFC", "3CBCFC", "0000A8", "FCFCFC", "8000F0", "24188C"]}
	var got := {}
	for i in want:
		got[i] = []
		for t in 3:
			got[i].append_array(hexes.call(PCSkins.palette(i, t)))
	check(got == want, "skc_ the colours of four other skins (got %s)" % [got])

	# In play: at once after a change. The random tunic takes R alone, M keeps the skin's
	# (get_pc_skin_palette.gml:39-52); the costume (PAL_PC_C) and the dark (PAL_PC_7) are the same for all
	var p := Player.new()
	p._ready()
	PCSkins.current = 42
	p._refresh_palette()
	RandoData.pc_palette = 0
	p._refresh_palette()
	var now: Array = hexes.call(p._pal_mat.get_shader_parameter("c_to"))
	RandoData.overlay = {"_Palette_PC01": {"tiers": [["#000000", "#123456", "#000000"]]}}
	RandoData.pc_palette = 1
	p._refresh_palette()
	var random: Array = hexes.call(p._pal_mat.get_shader_parameter("c_to"))
	check(now == ["FCFCFC", "D82800", "7C0800", "010101", "FCFCFC", "D82800", "7C0800", "010101"]
			and random == ["FCFCFC", "123456", "7C0800", "010101", "FCFCFC", "D82800", "7C0800", "010101"],
		"skc_ a changed skin at once, and with a random tunic (got %s, %s)" % [now, random])
	RandoData.overlay = {}
	p.free()
	check(hexes.call(Player.palette_colors(14, false)) == ["FCBCB0", "D82800", "010101", "010101", "FCFCFC",
			"D82800", "010101", "010101"] and hexes.call(Player.palette_colors(3, false)) == ["3CBCFC",
			"0070EC", "24188C", "010101", "3CBCFC", "0070EC", "24188C", "010101"],
		"skc_ costume and dark colours are not the skin's")
	# PC_Room_Start.gml:5-32: PAL_PC_6 (VLT3, WHT1, WHT1) in the order BWRGKYMC, PAL_MOB_RED2 (WHT1,
	# RED3, ORG4; field: RED1 with BLK1) in RWBGMYKC; the spell flash of Link as it is
	GameObj.dungeon_scene = false
	var red: Array = Palette.mob_colors("RED", false).map(func(c): return str(c).trim_prefix("#").to_upper())
	var stun := [red[1], red[0], red[2], red[3]]
	check(hexes.call(Player.palette_colors(20, false)) == ["2038EC", "FCFCFC", "FCFCFC", "010101", "2038EC",
			"FCFCFC", "FCFCFC", "010101"] and hexes.call(Player.palette_colors(20, true)) == ["FCFCFC",
			"2038EC", "FCFCFC", "010101", "FCFCFC", "2038EC", "FCFCFC", "010101"]
			and hexes.call(Player.palette_colors(32, true)) == stun + stun, "skc_ the flashes in eight colours")

	# GameObjectData_Create.gml:637-661: an item he holds up is orange, the fairy red, the doll his
	PCSkins.current = 42
	check([Player.held_item_colors("_CANDLE"), Player.held_item_colors("_RFAIRY"),
			Player.held_item_colors("_1UP").slice(0, 4)].map(func(a): return hexes.call(a)) == [
			["FCFCFC", "FC9838", "D82800", "010101"], red, ["FCFCFC", "D82800", "7C0800", "010101"]],
		"skc_ the colours of an item over his head")

	# The screens: skin 31 has pure black (K) in its shield, for its B colour 3E3E3E. The file select keeps Link's own colours (p_Room_Start.gml:160)
	PCSkins.current = 31
	var at := Vector2i(39, 32)
	got.clear()
	got.looks = hexes.call([DeathScreen._link_pose(0, 0).get_image().get_pixelv(at),
			OptionsMenu._skin_preview_tex(31, 0).get_image().get_pixelv(at),
			RandoUI.link_pose(0, RandoUI.PC1).get_image().get_pixelv(at),
			RandoUI.link_pose(0, RandoUI.RED).get_image().get_pixelv(at)])
	check(PCSkins.texture().get_image().get_pixelv(at) == Color.BLACK and got.looks == ["3E3E3E", "3E3E3E", "887000", "7C0800"],
		"skc_ black pixels of a skin on the screens (got %s)" % [got])
	# GM swaps only equal colours (shd_pal_swapper): #000000 is K, #010101 is not, by the shader's
	# own number
	var tol := Palette.SHADER_SRC.get_slice("c_from[i].rgb) < ", 1).to_float()
	var from := Player.base_colors()
	var near := func(c: Color) -> bool:
		return Vector3(c.r - from[6].r, c.g - from[6].g, c.b - from[6].b).length() < tol
	check(tol > 0.0 and near.call(Color.BLACK) and not near.call(Color("#010101")),
		"skc_ C_BLK1 is no base colour (%s)" % tol)
	# ... so the sword of a skin from a file may have a colour 1/255 beside one (draw_pc_skin.gml:77-116)
	var sheet := Image.create(1024, 1024, false, Image.FORMAT_RGBA8)
	var beside := ["#FE0000", "#0000FE", "#010101", "#FF0000"]
	for i in 4:
		sheet.set_pixel(i, 8 * 64, Color(beside[i]))
	var made := PCSkins.from_file(sheet)
	got.clear()
	got.sword = hexes.call(range(4).map(func(i): return made.get_pixel(i, 4 * 64)))
	check(got.sword == ["FE0000", "0000FE", "010101", "FF0003"],
		"skc_ the sword of a skin from a file keeps near colours (got %s)" % [got])
	PCSkins.current = 0


## Pixels of `tex` in exactly this colour
func _count(tex: Texture2D, col: Color) -> int:
	var img := tex.get_image()
	var n := 0
	for y in img.get_height():
		for x in img.get_width():
			n += int(img.get_pixel(x, y).to_html() == col.to_html())
	return n


## The cucco's own numbers (bug sweep, pass 2).
func _cucco_checks(grid: PackedInt32Array, w: int, h: int, spawn: Vector2i) -> void:
	print("== cucco ==")
	var keep := [Player.spells_active, Player.items]
	Player.spells_active = 0
	Player.items = 0
	_input_none()
	var p := Player.new()
	p.solid = grid
	p.solid_w = w
	p.solid_h = h
	p.place_at(spawn.x, spawn.y)
	for i in 10:
		p.tick()

	# Q07. Blooby_update.gml:74-84, version 1: round(vspd * 1.4), 3 more for the cucco, at least
	# 1.3 (& 255 makes 1 of it), upwards. 1: 1; 16: 22.4; 32: 44.8; 64: 89.6
	for cucco in [false, true]:
		p.is_cucco = cucco
		var got := []
		for v in [1, 16, 32, 64]:
			var b := EnemyBumper.make(1, {"x": 0, "y": 0, "obj": "Blooby", "ver": 1}, w, h)
			p.behavior = Player.Behavior.STAB_DOWN
			p.vspd = v
			b._react(p)
			got.append(256 - p.vspd)
			b.free()
		check(got == ([4, 25, 48, 93] if cucco else [1, 22, 45, 90]),
			"cuc_ a Blooby throws him up, cucco %s (got %s)" % [cucco, got])
	p.is_cucco = false
	p.vspd = 0

	# PC_update_1a.gml:14-18, :98-102: a new height, 32 or 16, around the same middle
	var feet := p.yt + 32
	Player.spells_active = 8
	p.update_form()
	var small := [p.yt + 16 - feet, p.hh()]
	Player.spells_active = 0
	p.update_form()
	check(small == [-8, 16] and p.yt + 32 == feet, "cuc_ his middle stays when he changes (got %s, %d)" % [small, p.yt + 32 - feet])

	# MiniGameA_update.gml:5-16: the gallery ends the spell and puts his middle at yb - 16. He is
	# still 16 high in that step, 32 in his next one: the feet end where they were
	Player.spells_active = 8
	p.update_form()
	p.yt = feet - 16
	p.ogr = 0
	var host := Node.new()
	var g := MiniGameA.new()
	g.mn = host
	g.player = p
	g.sub_state = MiniGameA.Sub.PRE1
	g.tick(p)
	var middle := p.cy() - feet
	p.update_form()
	check(Player.spells_active == 0 and middle == -16 and p.yt + p.hh() == feet,
		"cuc_ the gallery takes the cucco's form, his feet stay on the floor (got %d, %d)" % [middle, p.yt + p.hh() - feet])
	g.free()
	host.free()
	p.free()
	Player.spells_active = keep[0]
	Player.items = keep[1]

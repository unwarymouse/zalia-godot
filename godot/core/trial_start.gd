class_name TrialStart
## What the editor sends along when it starts a test "From here" (editor/more/trial.gd): what Link has,
## --link=attack:5,hearts:6, and --back: after his death he goes on where he last stood. Without them nothing is
## different. They count only in a test, which has saves of its own: no save of a real game gets a better Link by them.

const LEAST_MOST := {"attack": [1, 9], "magic": [1, 9], "life": [1, 9], "hearts": [1, 9], "bottles": [1, 9], "lives": [1, 99],
	"spells": [0, 255], "skills": [0, 3]}
const STOOD := 20                              # frames
const NOWHERE := Vector2i(-1, -1)

static var back := false
static var _cell := NOWHERE                    # where he goes on: the column of his left foot, the row of the ground
static var _steps: Array[Vector2i] = []        # the last frames on quiet ground
static var _who := 0                           # the Link it is about; every room and every life has a new one
static var _built: PackedInt32Array            # the walls as they were when he came in


## Started by the editor? Only then the game saves into a folder for tests (ModInfo.save_dir).
static func is_test() -> bool:
	return not ModInfo.names.is_empty() and ModInfo.wanted(OS.get_cmdline_args() + OS.get_cmdline_user_args()).test


## One start option
static func take(option: String) -> void:
	if not is_test():
		print("%s counts only with --mod NAME --trial" % option.get_slice("=", 0))
		return
	if option == "--back":
		back = true
		print("TRIAL --back")
		return
	apply(parse(option.get_slice("=", 1)))
	print("TRIAL %s: levels %d %d %d, life %d, magic %d, lives %d" % [option, Player.atk_level, Player.level_mag, Player.level_lif,
		Player.HP_MAX, Player.MP_MAX, Player.lives])


static func parse(t: String) -> Dictionary:
	var out := {}
	for e in t.split(",", false):
		var k := e.get_slice(":", 0)
		var v := e.get_slice(":", 1)
		if ":" in e and LEAST_MOST.has(k) and v.is_valid_int():
			out[k] = clampi(int(v), LEAST_MOST[k][0], LEAST_MOST[k][1])
	return out


## All that he has: no item is left of those a new game of the adventure would give him. --items= adds its own later.
static func apply(d: Dictionary) -> void:
	Player.items = 0
	Player.atk_level = d.get("attack", Player.atk_level)
	Player.level_mag = d.get("magic", Player.level_mag)
	Player.level_lif = d.get("life", Player.level_lif)
	if d.has("hearts"):
		Player.cont_pieces_hp = d.hearts * Player.CONT_PIECE_PER
	if d.has("bottles"):
		Player.cont_pieces_mp = d.bottles * Player.CONT_PIECE_PER
	Player.recompute_stat_max()
	Player.hp = Player.HP_MAX
	Player.mp = Player.MP_MAX
	Player.lives = d.get("lives", Player.lives)
	Player.spells_learned = d.get("spells", Player.spells_learned)
	Player.skills = d.get("skills", Player.skills)
	Player.recompute_xp_next_on_load()


# ------------------------------------------------------------------ after his death
## Once a frame, before he moves. The place is the one where he was STOOD frames ago, all of them spent on good ground:
## one who walks into the water comes back some steps before it and not on its edge.
static func watch(pl: Player) -> void:
	if not back:
		return
	if pl.get_instance_id() != _who:
		_cell = NOWHERE
		stands(pl)
	var c := Vector2i((pl.xl + 4) >> 3, (pl.yt + pl.hh()) >> 3)
	if not _quiet(pl) or not _good(pl, c):
		_steps.clear()
		return
	_steps.append(c)
	if _steps.size() > STOOD:
		_cell = _steps.pop_front()


## `pl` stands at the place now, and it is still his until he has found another one.
static func stands(pl: Player) -> void:
	_who = pl.get_instance_id()
	_steps.clear()
	_built = pl.solid.duplicate()


## Where he goes on after the death of `pl`, NOWHERE = as always
static func place(pl: Player) -> Vector2i:
	return _cell if back and pl.get_instance_id() == _who and _cell != NOWHERE and _good(pl, _cell) else NOWHERE


## On his feet and unhurt; not on a lift, not on the way in, and not in the fight with a boss: he comes back before the
## arena, for behind the boss he could just walk on.
static func _quiet(pl: Player) -> bool:
	return pl.state == Player.PC_state.NORMAL and pl.ogr == 0 and pl.cs & 4 != 0 and pl.elevator == null and pl.entry_walk == 0 \
		and pl.pipe_sink_timer == 0 and pl.iframes_timer == 0 and pl.stun_timer == 0 and pl.view_lock_boss == 0 and not pl.pc_lock


## Ground under both feet and room for him above it: now, and also as the room is built, for that is how he finds it.
static func _good(pl: Player, c: Vector2i) -> bool:
	for x in [c.x, c.x + 1]:
		if x < 0 or x >= pl.solid_w or c.y < 4 or c.y >= pl.solid_h:
			return false
		for up in 5:
			var i: int = (c.y - up) * pl.solid_w + x
			if (pl.solid[i] != 0) != (up == 0) or (_built[i] != 0) != (up == 0):
				return false
		var at: int = c.y * pl.solid_w + x
		# it crumbles under him (TileWorld.tick_crumble), or comes and goes (Challenge_IntermittentPlatformSequence)
		if at < pl.break_def.size() and pl.break_def[at] & 255 in [163, 171] or GameObj.temp_solid.has(at):
			return false
	return true

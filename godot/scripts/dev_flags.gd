class_name DevFlags
## GM DevTools flag registry (OptionsMenu_DevTools_update / g_Create defaults).
## Each consumer checks its OWN flag — GM does NOT master-gate the debug draws
## on DevTools_state (the master only feeds the Input_GameTesting
## dash extras + persists). Rows 0/2/9 persist via prefs (save_game_pref
## :32/:35/:37-38); the rest are session-only, matching GM.
##
## Unported rows stay dim on the options page (BOSS_OPTIONS_TAIL_PLAN §2a):
## SPRITE OUTLINES + HIGHLIGHT UNIQUE TILES (GM-renderer-specific), ADD ITEMS
## CHEAT (Dev_StabToCheat_Step = a 293-line cheat ladder),
## EDIT BACKGROUND/ROOM COLORS (the PaletteEditor tool is unported).

static var state := false        # g.DevTools_state       (_DevTools_State, saved)
static var dev_launch := false   # port-only: this start has the debug keys (never saved)
static var perf := false         # g.can_show_debug_overlay (_Debug_Overlay_State, saved)
static var hitboxes := false     # g.can_draw_hb
static var cs_points := false    # g.can_draw_cs
static var xy_points := false    # g.canDraw_ogXY
static var cam_outline := false  # g.can_draw_og_cam_outline
static var hp_draw := false      # g.can_draw_hp
static var frame_count := false  # global.App_frame_count_can_draw (saved)
static var exits_draw := false   # g.can_draw_Exit_hb
static var t_solid := false      # g.can_show_t_solid
static var map_show_all := false # g.dev_DungeonMapShowAll
static var dash := 0             # g.DevDash_state (_DevDash_State, saved) —
                                 # value 2 = the FASTER MOVEMENT caps of Link, fairy and
                                 # cucco (PC_update_1a.gml:18, :78, :103, PC_update_1:361-368)

static var skip_encounters := false   # the port's own option, not in GM (_Skip_Encounters, saved)
static var self_healing := false      # the port's own option, not in GM (_Self_Healing, saved)


## SKIP RANDOM ENCOUNTERS: no overworld encounters appear. Needs DEV TOOLS STATE like the keys.
static func no_encounters() -> bool:
	return skip_encounters and keys_on()


## SELF-HEALING: Link's life comes back by itself (Player.self_heal). Needs DEV TOOLS STATE too.
static func heals() -> bool:
	return self_healing and keys_on()


## The port's own debug keys and texts (main.gd _unhandled_key_input, DebugMenu, the room
## line) are not in the GM game: they need DEV TOOLS STATE, which starts at 0
## (g_Create.gml:9), or a developer's launch.
static func keys_on() -> bool:
	return state or dev_launch


## --debugkeys, or any launch that skips the title screen and opens a room directly.
static func launch_has_keys(args: Array) -> bool:
	return "--debugkeys" in args or not MenuDirector.wants_title(args)


## SET ALL TO DEFAULT (DevTools_update case 1): zero every flag.
static func set_all_default() -> void:
	state = false
	dev_launch = false
	perf = false
	hitboxes = false
	cs_points = false
	xy_points = false
	cam_outline = false
	hp_draw = false
	frame_count = false
	exits_draw = false
	t_solid = false
	map_show_all = false
	dash = 0
	skip_encounters = false
	self_healing = false


## Any overlay-rendered flag on (drives HitboxOverlay's draw gate).
static func any_overlay() -> bool:
	return perf or hitboxes or cs_points or xy_points or cam_outline \
		or hp_draw or frame_count or exits_draw or t_solid

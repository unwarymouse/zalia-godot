class_name MenuDirector
extends Node
## The GM `gui_state` axis (g_Create:2050-2059) as a modal director. Menus run
## in the A1 slot (GM update_menus, g_Step_A1:15-21): main._tick_side_scroll
## calls tick() every frame BEFORE the sim, then early-returns while
## sim_frozen() — the GM freeze table (g_Step.gml:76-93: PAUSE freezes A2 and
## the gameplay timers; the every-frame counter keeps ticking, which the port
## gets for free since _process draws continue). The opening press is consumed
## here, ahead of NPC-talk/autostab/player.tick, so it can never also swing.
## LEVEL_UP / OPTIONS states join in later campaign phases (UI_MENUS_PLAN).

enum GuiState { NONE, PAUSE, LEVEL_UP, DEATH, OPTIONS, GEE }

static var _inst: MenuDirector = null

var gui_state := GuiState.NONE
var pause_menu: PauseMenu
var level_up_menu: LevelUpMenu
var death_screen: DeathScreen
var options_menu: OptionsMenu
var gee_menu: GeeMenu          # gui_state_GEE (GraphicsEffectsEditor)
## update_menus.gml:17-40: Pause_pressed always enters gui_state_PAUSE, but
## under g.pc_lock & 512 (any full lock, e.g. a boss seal or a cutscene) its
## first PAUSE update drops straight back to NONE and PauseMenu_update never
## runs. True for that one frame.
var _pause_locked := false
## The options menu and the graphics editor end outside A1 (update_OptionsMenu returns 1,
## the editor has its own Step): the game goes on one frame later.
var _leave := false
## g.counter0 of the last frame that A1 left without a menu: its update_xp ran (g_Step_A2.gml:9).
var _none_at := -1


## set_go_can_draw_self.gml, called on every menu frame: Link, the enemies, shots,
## items and people are not drawn while a menu is up. The list below has
## can_draw_self_exception or, like platforms and cutscenes, is no part of it.
## They draw again on the first update after the menu.
static var _hidden: Array = []

static func hide_objects(from: Node, player: Player) -> void:
	if not from.is_inside_tree():
		return
	for grp in ["enemies", "beams", "spawners"]:
		for n in from.get_tree().get_nodes_in_group(grp):
			if n is CanvasItem and n.visible and not _stays_drawn(n):
				n.hide()
				_hidden.append(n)
	if player != null and is_instance_valid(player) and player.visible:
		player.hide()
		_hidden.append(player)


static func _stays_drawn(n: Node) -> bool:
	return n is ArenaGate or n is BarrierWall or n is CrystalBarrier or n is BlockB \
		or n is Elevator or n is FallingBlock or n is LockedDoor or n is Pushable \
		or n is SmasherTrap or n is PressurePlate or n is Torch or n is ZeldaNPC \
		or n is EnemySnaraa or n is BossGanon1 or n is BossGanon2 or n is BossGanon3 \
		or (n is NPC and n.obj_name == "NPC_0") \
		or n is PlatformA or n is PlatformRaft or n is MoaiReward or n is MiniGameA \
		or n is ChallengeBlockConfig or n is ChallengeIntermittent or n is ChallengePushMatch \
		or n is ChallengeSecret or n is ChallengeSwitch or n is HalloweenProps \
		or n is NightSkyLayer or n is Scenery or n.is_in_group("cutscenes") or n is CutsceneWaterfall


static func show_objects() -> void:
	for n in _hidden:
		if is_instance_valid(n):
			n.show()
	_hidden.clear()


## Port only: the debug keys take Link away in the middle of a room. A pause or level-up menu
## left open on him could not close any more.
func drop_menu() -> void:
	level_up_menu.drop()             # also one that the quit box has left covered
	if gui_state == GuiState.PAUSE:
		pause_menu.drop()
	elif gui_state != GuiState.LEVEL_UP:
		return
	_pause_locked = false
	gui_state = GuiState.NONE


## A level-up menu that the quit box covered goes on where it was (g.menu_state stays).
func _start_level_up(player: Player) -> void:
	gui_state = GuiState.LEVEL_UP
	if level_up_menu.is_open():
		level_up_menu.show()
	else:
		level_up_menu.open(player)


## Under the quit box nobody draws them: both show for one frame only after their own step
## (PauseMenu_Draw.gml:63-65, the end of LevelUpMenu_Draw.gml).
func hide_menus() -> void:
	if pause_menu != null:
		pause_menu.hide()
	if level_up_menu != null:
		level_up_menu.hide()


## update_QuitAppMenu.gml:157 g.gui_state = NONE, whatever was open under the box. `ends` = YES,
## the run is over: g_Room_End.gml:15 g.menu_state = 0, also for a level-up menu that an earlier
## NO has left covered (NONE) and that Escape or O kept from coming back.
## After NO a level-up menu comes back by itself, the points are still there.
func leave_for_quit_box(ends: bool) -> void:
	if ends:
		level_up_menu.drop()
	if gui_state == GuiState.PAUSE:
		# the enemies keep the menu's colours: only its last step gives theirs back
		# (PauseMenu_update.gml:155)
		pause_menu._mob_on_open = Palette.room_mob.duplicate(true)
		pause_menu.drop()
		_pause_locked = false
		gui_state = GuiState.NONE
	elif gui_state == GuiState.LEVEL_UP:
		if Player.xp < Player.xp_next:
			level_up_menu.drop()
		gui_state = GuiState.NONE


## Open the DEATH screen chain (GM PC_update_death -> room_goto_(3)). Called by
## main once a dead PC's damage-stun expires. Freezes the sim (non-NONE state).
func open_death(player: Player) -> void:
	if gui_state != GuiState.NONE:
		return
	_leave = false
	gui_state = GuiState.DEATH
	death_screen.open(player)


## FORCE GAMEOVER entry (update_QuitAppMenu.gml:154 -> rmB_ContinueSave):
## jumps the death chain straight to the CONTINUE/SAVE screen. Reached from
## the OPTIONS state (the row's confirm), so it may claim the slot from it.
func open_continue_save(player: Player) -> void:
	if gui_state != GuiState.NONE and gui_state != GuiState.OPTIONS:
		return
	_leave = false      # still set from the options menu that asked; it would hide this screen
	gui_state = GuiState.DEATH
	death_screen.open_continue_save(player)


func _init() -> void:
	_inst = self


static func sim_frozen() -> bool:
	return _inst != null and _inst.gui_state != GuiState.NONE


## Open the GEE (OptionsMenu_Other_update.gml:199-213: the OptionsMenu
## retracts and gui_state = gui_state_GEE). GEE freezes the sim like every
## non-NONE state — gui_state_GEE is NOT in g_Step's _GUI_CONDITION
## (g_Step.gml:76), so GM's A2 pump never runs under it either.
static func open_gee() -> void:
	if _inst == null or _inst.gee_menu == null:
		return
	_inst.gui_state = GuiState.GEE
	_inst.gee_menu.open()


# ==================== W4 title-lane flow statics ===========================
# Pure scene-flow rules, parked here so probes can pin them without building
# main.tscn (main.gd has no class_name). SceneDirector absorbs them when
# main.gd dissolves.

## The game-start exit (EXIT_NAME_GAME_START = RM_NAME_NPALACE + "00" =
## "_WestA_0000", ZALiA.project.gmx macros; goto_title_rm.gml:20 resets
## f.reen to it).
const EXIT_NAME_GAME_START := "_WestA_0000"

## Boot splash (obj_start_Create.gml:52 DURATION1=$07; obj_start_Step.gml:4-11:
## frames 0-2 clear COLOR1 $747474 = p.C_GRY3, frames 3-6 clear p.C_BLK1,
## then goto_title_rm()).
const BOOT_SPLASH_FRAMES := 7
static func boot_splash_color(frame: int) -> Color:
	return Color("#747474") if frame < 3 else Color("#010101")


## Which launches boot through the title lane? ONLY a bare launch (or an
## explicit --title). Every scene-selecting/test flag keeps the old direct
## boot so probes and soaks are unaffected (W4 critical requirement).
const _FAST_PATH_FLAGS := ["--scene=", "--overworld", "--owcell=", "--play",
	"--walk=", "--force=", "--spawncell=", "--debugpal", "--shot=", "--bot",
	"--autostab", "--onelev", "--home", "--room="]

static func wants_title(args: Array) -> bool:
	for a in args:
		if str(a) == "--title":
			return true
	for a in args:
		for f in _FAST_PATH_FLAGS:
			if str(a) == f or (f.ends_with("=") and str(a).begins_with(f)):
				return false
	return true


## init_data_town_1a.gml: town number - 1
const TOWNS := ["_Rauru", "_Ruto", "_Saria", "_Mido", "_Nabooru", "_Darunia", "_New_Kasuto",
	"_Old_Kasuto", "_Bulblin"]
## "_Continue_Exit_Town_Num": the save house's door in the street (rm_data_init_Town_A.gml:87,
## :133, :249, :335, :370, :485, :546; Town_B.gml:66). Old Kasuto has none.
const TOWN_EXITS := ["_TownA_201", "_TownA_402", "_TownA_801", "_TownA_B01", "_TownA_C03",
	"_TownA_1005", "_TownA_1202", "", "_TownB_0000"]
## get_dk_dungeon_entrance(1..8), palaces A..H (rm_data_init_Palc_*.gml)
const PALACE_EXITS := ["_PalcA_0020", "_PalcB_0010", "_PalcC_0020", "_PalcD_0020",
	"_PalcE_0020", "_PalcF_0020", "_PalcG_0020", "_PalcH_0020"]
const EXIT_NPALACE := "_WestA_0000"


## get_continue_reen.gml: where a run starts. After a game over in a palace its entrance
## (`last_room` = "" when coming from the file select); else the town whose save house was
## used last; else the North Palace. A mod can have its own doors for all of them (ModInfo).
static func continue_exit(last_room: String, town_num: int, rando_entrance = null) -> String:
	var dungeon := "ABCDEFGH".find(last_room.substr(5, 1)) if last_room.begins_with("_Palc") else -1
	if dungeon >= 0:
		return str(rando_entrance) if rando_entrance != null else ModInfo.door(last_room.left(6), PALACE_EXITS[dungeon])
	if town_num >= 1 and town_num <= TOWN_EXITS.size():
		var at := ModInfo.door(TOWNS[town_num - 1], TOWN_EXITS[town_num - 1])
		if at != "":
			return at
	return ModInfo.start()


## A1 menu pump. On the press frame the menu only ARMS (GM sets menu_state=1
## in update_menus; the ladder's first phase runs next frame — the probe's
## 3+11 open timing counts from the frame after the press).
## `cutscene`: update_menus does not run (g_Step_A1.gml:15-17), only the options open.
func tick(player: Player, cutscene := false) -> void:
	_step_menus(player, cutscene)
	if gui_state == GuiState.NONE and not cutscene:      # update_xp.gml:37 asks too
		_none_at = GameObj.gcounter0


func _step_menus(player: Player, cutscene: bool) -> void:
	if _leave:
		_leave = false
		gui_state = GuiState.NONE
	if gui_state == GuiState.NONE and not _hidden.is_empty():
		show_objects()
	match gui_state:
		GuiState.NONE:
			# xp_next > 0 guards the frame-1 case (an uninitialized xp_next of 0 is
			# never a reachable threshold -- the min is 50; see recompute_xp_next_on_load).
			var level_due := not cutscene and player != null and not DialogueBox.is_open and level_up_menu != null \
				and Player.xp_next > 0 and Player.xp >= Player.xp_next
			# update_xp.gml:37-40 set gui_state_LEVEL_UP in the last frame already: this one is
			# the menu's first step, and no key opens another menu
			if level_due and _none_at == (GameObj.gcounter0 - 1) & 255:
				_start_level_up(player)
				level_up_menu.tick()
				return
			# update_OptionsMenu.gml:36-55 comes first (g_Step.gml:56), only in "A" rooms
			if options_menu != null and player != null and not DialogueBox.is_open \
					and OptionsMenu.open_key_pressed():
				gui_state = GuiState.OPTIONS
				options_menu.open()
				return
			if cutscene:
				return
			# update_menus.gml:12-16, before the Pause press: after a cutscene or the quit box
			# no update_xp has seen the points; the menu steps from the next frame on
			if level_due:
				_start_level_up(player)
			elif GameInput.pause_pressed and not DialogueBox.is_open and player != null:
				gui_state = GuiState.PAUSE
				_pause_locked = (player.pc_lock_bits & 512) != 0
				if not _pause_locked:
					pause_menu.open(player)
		GuiState.PAUSE:
			if _pause_locked:
				_pause_locked = false               # :24-40 pc_lock & 512 -> NONE
				gui_state = GuiState.NONE
			elif pause_menu.tick():
				gui_state = GuiState.NONE
		GuiState.LEVEL_UP:
			if level_up_menu.tick():
				gui_state = GuiState.NONE
		GuiState.DEATH:
			if death_screen.tick():
				gui_state = GuiState.NONE
		GuiState.OPTIONS:
			if options_menu.tick() and gui_state == GuiState.OPTIONS:
				_leave = true
		GuiState.GEE:
			# closes straight to NONE — GM never returns to the OptionsMenu
			# (update_backout.gml; gui_state_at_sess_start is never read)
			if gee_menu.tick():
				_leave = true

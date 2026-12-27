extends SceneTree
## UI/menus probe (campaign UI_MENUS_PLAN; the sanctioned 7th probe).
## Phase A checks: pause-menu open/close ladder timing, freeze semantics,
## press consumption, churn micro-soak. Every literal is GML-derived — cited
## per check. Run: godot --headless --path . -s tests/probe_ui.gd
## NOTE: quit() at the END of _init (probe_player's tail-quit is unreachable —
## known defect; not the pattern).

var fails := 0

## Minimal Main stand-in for the P4 pause-map overlay reads (pause_menu.gd
## _link_ow_cell / _room_area_name key on these `in mn` duck-typed props).
class WqMockMain extends Node:
	var current_room := ""
	var ow_exit_table := {}
	var ow_pcrc := Vector2i(63, 91)
	var ow_pcrc_map := Vector2i(63, 91)
	var ow_encounter_type := 0
	var current_town := ""
	var player = null


func check(cond: bool, msg: String) -> void:
	if cond:
		print("  OK   ", msg)
	else:
		printerr("  FAIL ", msg)
		fails += 1


func _init() -> void:
	ServiceBoot.install(get_root())
	# save-file traffic sandbox (W4 slot axis): probe saves/loads must never
	# touch the player's real user://save_*.json (or suppress the one-time
	# save.json -> slot-1 migration by creating slot files first).
	DirAccess.make_dir_recursive_absolute("user://probe_slots")
	SaveGame.dir = "user://probe_slots/"
	# ...and the prefs file: save_prefs (the round-trip below, every options
	# / GEE edit) must never rewrite the player's user://preferences.json
	OptionsMenu.prefs_path = "user://probe_slots/preferences.json"


	var d := MenuDirector.new()
	var pm := PauseMenu.new()
	d.pause_menu = pm
	var p := Player.new()
	p.xl = 100
	p.yt = 100

	# --- 1. pause press opens the menu on SPELL
	# (update_menus.gml:17-21: gui_state=PAUSE, menu_state=1, tab=state_SPELL 1)
	GameInput.pause_pressed = false
	d.tick(p)
	check(d.gui_state == MenuDirector.GuiState.NONE, "idle without a press")
	GameInput.pause_pressed = true
	d.tick(p)
	GameInput.pause_pressed = false
	check(d.gui_state == MenuDirector.GuiState.PAUSE, "pause press -> PAUSE")
	check(pm.tab == PauseMenu.Tab.SPELL, "opens on the SPELL tab (state_SPELL=1)")
	check(MenuDirector.sim_frozen(), "sim frozen while the menu is up (g_Step:76-93)")
	check(pm.menu_state == 1, "ladder armed at phase 1 on the press frame")

	# --- 2. open-ladder timing: interactive (phase 5) exactly 3 + 11 frames
	# after the press (phases 1-3 one frame each; phase 4 counts built 0->11;
	# ANIM_FRAMES_DEF = Window_ROWS_DEF 23 >> 1 = 11, PauseMenu_Create:22-23,41)
	for i in 13:
		d.tick(p)
	check(pm.menu_state == 4 and pm.built_count == 10,
		"one frame before target: still sliding (state=%d built=%d)" % [pm.menu_state, pm.built_count])
	d.tick(p)   # frame 14 after the press
	check(pm.menu_state == 5 and pm.built_count == 11,
		"interactive exactly 3+11 frames after the press (state=%d built=%d)" % [pm.menu_state, pm.built_count])

	# --- 3+4. the close press is consumed by the frozen frame (main's gate
	# runs the director BEFORE NPC-talk/autostab/player.tick), so it can never
	# swing; attack input during frozen frames never reaches the player.
	GameInput.attack_pressed = true          # held through the whole close
	GameInput.pause_pressed = true
	d.tick(p)                                # close press -> phase 6
	GameInput.pause_pressed = false
	check(pm.menu_state == 7 or pm.menu_state == 6, "close press starts the close (state=%d)" % pm.menu_state)
	check(MenuDirector.sim_frozen(), "still frozen on the close-press frame (press cannot reach the sim)")
	var steps := 0
	while d.gui_state == MenuDirector.GuiState.PAUSE and steps < 20:
		d.tick(p)
		steps += 1
	GameInput.attack_pressed = false
	# slide-close = built 11 -> -1 (12 frames, PauseMenu_update phase 7) + done
	check(d.gui_state == MenuDirector.GuiState.NONE, "menu closed (in %d ticks)" % steps)
	check(not MenuDirector.sim_frozen(), "sim unfrozen after close")
	check(pm.menu_state == 0, "ladder back to 0")
	check(p.attack_phase == 0, "no swing leaked through the pause cycle")
	# H2 pc_lock map: update_menus.gml:17-40 -- Pause_pressed enters
	# gui_state_PAUSE, but under g.pc_lock & 512 (the full lock 16777215
	# included) that state's first update drops back to NONE and
	# PauseMenu_update never runs.
	p.pc_lock = true
	GameInput.pause_pressed = true
	d.tick(p)
	GameInput.pause_pressed = false
	var pz_held := d.gui_state == MenuDirector.GuiState.PAUSE and MenuDirector.sim_frozen() \
		and pm.menu_state == 0
	d.tick(p)
	check(pz_held and d.gui_state == MenuDirector.GuiState.NONE and pm.menu_state == 0,
		"pz_ Pause under g.pc_lock & 512: one PAUSE update, then NONE; the menu never runs (update_menus:17-40)")
	p.pc_lock = false

	# --- SPELL tab: cursor bit-rotation lands only on learned bits
	# (PauseMenu_update_2a:24-48; sign_(0) = -1 so Down held = +1) with the
	# 16-then-7 auto-repeat (gui_tmr_cursor_v.gml:12-20).
	var saved_spells := Player.spells_learned
	Player.spells_learned = 1 | 2 | 8          # PROTECT + JUMP + FAIRY (0b1011)
	PauseMenu.spell_selected = 1
	GameInput.pause_pressed = true
	d.tick(p)
	GameInput.pause_pressed = false
	for i in 14:
		d.tick(p)                              # to interactive
	check(pm.menu_state == 5, "spell test: menu interactive")
	# hold Down for 31 frames: fires at f0 (change, reload 16), f16 (reload 7),
	# f23, f30 -> selection walks JUMP, FAIRY(skips HEAL), PROTECT(wraps), JUMP
	GameInput.held = GameInput.D
	var seq: Array = []
	var prev_sel: int = PauseMenu.spell_selected
	GameInput.held_prev = 0
	for f in 31:
		d.tick(p)
		GameInput.held_prev = GameInput.held
		if PauseMenu.spell_selected != prev_sel:
			seq.append([f, PauseMenu.spell_selected])
			prev_sel = PauseMenu.spell_selected
	GameInput.held = 0
	var seq_str := str(seq)
	check(seq == [[0, 2], [16, 8], [23, 1], [30, 2]],
		"cursor: fires f0/f16/f23/f30, skips unlearned, wraps (%s)" % seq_str)
	check(PauseMenu.spell_selected == 2, "selection ends on JUMP (bit 2)")

	# --- tab cycle (PauseMenu_update_2a:106-140): A = +1, B = -1; the low nibble skips 0
	# both ways; the page left behind parks in the high nibble; to or from the MAP the switch
	# waits 2 frames (mapDelay1), then the window is resized. The arrows turn no page.
	GameInput.pressed = GameInput.R
	d.tick(p)
	GameInput.pressed = 0
	check(pm.tab == PauseMenu.Tab.SPELL and pm.menu_state == 5,
		"left/right turn no page (SCB_R / SCB_L are the A and B buttons)")
	var cyc: Array = []
	for i in 4:
		cyc.append(_pause_turn(d, pm, p, true))
	# MAP: built 11 -> 21 = exactly 10 resize frames (14->34 cols at 2 cols/frame;
	# ANIM_FRAMES_MAP = 11 + (34-14)>>1, PauseMenu_Create:42)
	check(cyc == [[PauseMenu.Tab.ITEM, 0, 1], [PauseMenu.Tab.MAP, 2, 10],
			[PauseMenu.Tab.SPELL, 2, 10], [PauseMenu.Tab.ITEM, 0, 1]],
		"A cycles SPELL->ITEM->MAP->SPELL->ITEM; [page, delay, resize frames] (%s)" % str(cyc))
	check(pm.tab_prev == PauseMenu.Tab.SPELL, "previous tab parked (high-nibble rule)")
	check(pm.menu_state == 5, "back to interactive after switches")
	check(_pause_turn(d, pm, p, false)[0] == PauseMenu.Tab.SPELL, "B cycles back ITEM->SPELL")
	check(_pause_turn(d, pm, p, false)[0] == PauseMenu.Tab.MAP,
		"B wraps SPELL->MAP (skip 0 backwards)")
	# closing on the MAP: phase 6 swaps the nibbles and takes the first column away
	# (PauseMenu_update case 6), 20 -> -1 in phase 7, then phase 8 = 23 frames
	GameInput.pause_pressed = true
	d.tick(p)
	GameInput.pause_pressed = false
	d.tick(p)
	check(pm.tab == PauseMenu.Tab.SPELL and pm.tab_prev == PauseMenu.Tab.MAP
		and pm.built_count == 20, "closing on the MAP shows the page before it")
	var s3 := 1
	while d.gui_state == MenuDirector.GuiState.PAUSE and s3 < 40:
		d.tick(p)
		s3 += 1
	check(d.gui_state == MenuDirector.GuiState.NONE and s3 == 23,
		"closed from the wide MAP window in 23 frames (%d)" % s3)
	Player.spells_learned = saved_spells
	PauseMenu.spell_selected = 1

	# --- ENIGMA (spell bit 64): a first-class SPELL-tab entry + castable cost ---
	# roster order (g_Create dl_Spell_STR 1850-1867): ENIGMA sits at index 6
	# between REFLECT (32) and THUNDER (128); the tab draws one row per learned
	# bit, so nothing bespoke is needed once it is learnable + priced.
	check(PauseMenu.SPELL_NAMES[6] == "ENIGMA", "ENIGMA at spell roster index 6 (bit 64)")
	check(PauseMenu._bit_num(64) == 7, "ENIGMA bit 64 -> menu row 7 (_bit_num)")
	PauseMenu.spell_selected = 64
	check(PauseMenu.spell_name(64) == "ENIGMA", "spell_name(64) == ENIGMA")
	_w5i_hud()
	PauseMenu.spell_selected = 1
	# cast cost = the ADOPTED GM grid (task #203 ruling): ENIGMA column =
	# 240/224/192/160/96/64/48/32/24 by MAG level (init_data_spells_1a.gml:
	# 72-81, grid[bitNum(64)=7][mag-1]); the tab displays cost>>1.
	check(StatTables.spell_cost_for(64, 1) == 240,
		"spell cost ENIGMA @MAG1 == 240 (init_data_spells_1a:73)")
	check(StatTables.spell_cost_for(64, 5) == 96,
		"spell cost ENIGMA @MAG5 == 96 (init_data_spells_1a:77)")
	check(StatTables.spell_cost_for(64, 9) == 24,
		"spell cost ENIGMA @MAG9 == 24 (init_data_spells_1a:81)")
	check((load("res://scripts/main.gd") as GDScript).SPELL_ORDER.has(64),
		"SPELL_ORDER includes ENIGMA (64)")

	# --- 5. churn micro-soak: 50 open/close rounds; world-state invariance
	var x0 := p.xl
	var y0 := p.yt
	var ok_rounds := true
	for round_i in 50:
		GameInput.pause_pressed = true
		d.tick(p)
		GameInput.pause_pressed = false
		for i in 14:
			d.tick(p)
		if pm.menu_state != 5:
			ok_rounds = false
		GameInput.pause_pressed = true
		d.tick(p)
		GameInput.pause_pressed = false
		var s2 := 0
		while d.gui_state == MenuDirector.GuiState.PAUSE and s2 < 20:
			d.tick(p)
			s2 += 1
		if d.gui_state != MenuDirector.GuiState.NONE:
			ok_rounds = false
	check(ok_rounds, "50 open/close churn rounds all reached interactive + closed")
	check(p.xl == x0 and p.yt == y0, "player state invariant across churn (%d,%d)" % [p.xl, p.yt])
	d.tick(p)
	check(d._hidden.is_empty(), "no leaked hidden-GOB refs after churn")

	# --- per-dungeon keys (session-18 addendum A2; get_key_count.gml:
	# f.dm_keys _KEY<d><i>_Acquired/_Used counted per dungeon; the Magic Key
	# f.items bit 22 opens without consuming — LockedDoor_update:60)
	Player.keys_by_dungeon = {}
	Player.current_dungeon = 1
	Player.add_key()
	Player.add_key()
	Player.current_dungeon = 2
	Player.add_key()
	check(Player.key_count(1) == 2 and Player.key_count(2) == 1,
		"keys isolate per dungeon (get_key_count model)")
	Player.current_dungeon = 1
	check(Player.use_key() and Player.key_count(1) == 1,
		"use_key spends one key of the CURRENT dungeon")
	Player.items |= Player.MAGIC_KEY_BIT
	var kbefore := Player.key_count(1)
	check(Player.use_key() and Player.key_count(1) == kbefore,
		"Magic Key opens without consuming (LockedDoor_update:60)")
	Player.items &= ~Player.MAGIC_KEY_BIT
	check(Player.key_count(3) == 0, "unvisited dungeon counts zero")
	Player.keys_by_dungeon = {}
	Player.current_dungeon = 0

	# --- dungeon map extraction (extract_dungeon_maps.py mini-interpreting
	# data_dungeon_2/2a; counts pinned from the 2026-07-05 extraction run)
	var fdm := FileAccess.open("res://data/dungeon_maps.json", FileAccess.READ)
	check(fdm != null, "dungeon_maps.json present")
	if fdm != null:
		var dm = JSON.parse_string(fdm.get_as_text())
		check(typeof(dm) == TYPE_DICTIONARY and dm.has("1"), "dungeon 1 extracted")
		var m1: Dictionary = dm.get("1", {})
		var tiles: Array = m1.get("tiles", [])
		check(tiles.size() == 79, "palace 1: 17 rooms of 4 pages, one of 2 and 9 cells of lift shaft")
		check(int(m1.get("clms", 0)) == 32 and int(m1.get("rows", 0)) == 8,
			"palace 1: 32x8, the first lift 5 rows down (\"04\"), the others 2 or 3")
		var ok_tsrc := true
		var shafts := 0
		for t in tiles:
			var v := int(t.tsrc)
			if v < 48 or v > 96:      # shape base 48 .. shaft 96 (TSRC_BASE/_ELEV)
				ok_tsrc = false
			if v == 96:
				shafts += 1
		check(ok_tsrc, "all tsrc in the TS_MENU shape range 48..96")
		check(shafts > 0, "elevator shaft tiles present (tsrc 96, data_Elev shafts)")

	# data_dungeon_2 walks from the entrance through every exit and lift: each room of a palace
	# is on its map, no two pages in one place
	var rooms_of := {}
	for r in JSON.parse_string(FileAccess.get_file_as_string("res://data/spawns.json")).rooms:
		if r.begins_with("_Palc") and r[5] <= "H":
			rooms_of[r[5]] = int(rooms_of.get(r[5], 0)) + 1
	PauseMenu._load_dungeon_maps()
	for i in 8:
		var on := {}
		var spots := {}
		for cell in PauseMenu._dngn_maps[str(i + 1)]["tiles"]:
			on[cell.room] = true
			spots[Vector2i(cell.clm, cell.row)] = int(spots.get(Vector2i(cell.clm, cell.row), 0)) + 1
		check(on.size() == rooms_of["ABCDEFGH"[i]] and spots.values().max() == 1,
			"all %d rooms of palace %d are on its map (got %d)" % [rooms_of["ABCDEFGH"[i]], i + 1, on.size()])

	# --- explored marking (update_explored_data -> the save's explored dict)
	SaveGame.explored = {}
	SaveGame.mark_explored("_PalcA_7", 2)
	check(SaveGame.is_explored("_PalcA_7", 2) and not SaveGame.is_explored("_PalcA_7", 1),
		"explored marks are per room + page (f.dm_explored _Explored_Page keys)")
	# _PalcB_5, _8 and _A look alike (tile PalcB_005) but are three places on the map
	SaveGame.explored = {}
	SaveGame.mark_explored("_PalcB_8", 0)
	PauseMenu._load_dungeon_maps()
	var seen: Array = []
	for cell in PauseMenu._dngn_maps["2"]["tiles"]:
		if not cell.has("elev") and PauseMenu._cell_explored(cell):
			seen.append(str(cell.room))
	check(seen == ["_PalcB_8"], "a visit uncovers that room only, not its look-alikes (got %s)" % [seen])
	SaveGame.explored = {}

	# --- dungeon-map centering (PauseMenu_update_1a:27-58): fits -> centred;
	# overflow -> PC-biased with window clamps then the visited-span clamp
	check(PauseMenu.dngn_center_off(28, 5, 0, 27, 30, 32) == 2,
		"28-wide map fits the 30 window: off = 16-14 = 2, no clamps")
	check(PauseMenu.dngn_center_off(40, 35, 30, 39, 30, 32) == -11,
		"40-wide overflow, PC at 35, visited 30..39: off clamps to -11")

	# --- dark palettes (extract_dark_palettes.py; LIGHTING plan §4a)
	var ddb := Palette.dark_db()
	check(not ddb.is_empty(), "dark_palettes.json present")
	if not ddb.is_empty():
		check(str(ddb.pc.lit2[1]) == "#D82800",
			"shield tunic = C_RED3 #D82800 (PAL_PC_2, p_init:754)")
		check(str(ddb.pc.dark1[0]) == "#3CBCFC",
			"dark PC skin slot = C_BLU2 (PAL_PC_7, p_init:760)")
		var drm: Dictionary = JSON.parse_string(
			FileAccess.get_file_as_string("res://data/spawns.json")).rooms
		check(int(drm["_PalcA_7"].get("dark", -1)) == 1,
			"_PalcA_7 is dark class 1 (_Dark01, rm_data_init_Palc_A)")
		check(int(drm["_PalcA_D"].get("dark", -1)) == 1,
			"the Horsehead room is dark class 1 too")
		var c1: Dictionary = ddb.classes.get("1", {})
		check(c1.get("0", {}).get("mob", [[]])[0][0] == "#010101",
			"brightness-0 mobs are _MOB00 silhouettes (p_init:916-918)")

	print("== DIALOGUE WINDOW (GM update_Dialogue: fixed 14x10, grow, typewriter) ==")
	var db := DialogueBox.new()
	get_root().add_child(db)
	# R-C rewrite (old: open_pages of 3 pages, "multi-page dialogue opens on
	# page 0"). GM opens ONE dm_dialogue string per open (datakey + ver,
	# update_Dialogue.gml:128-129); the box starts at OPEN0 (:30-33).
	db.open_text("PAGE<ONE.")
	check(db.is_open and db._state == DialogueBox.St.OPEN0 and db._raw == "PAGE<ONE.",
		"a dialogue opens as one string at OPEN0 (:30-33, :128-129)")
	# The box advances only in tick() = one update_Dialogue call per 60 Hz step
	# (update_menus via g_Step_A1.gml:15-21). Schedule (`timer--` at the top of
	# every call, update_Dialogue.gml:12-15): t1 OPEN0 -> OPEN1 (:36-65); t2
	# OPEN1 sets timer 2 (:66-77); t3 timer 2->1, t4 1->0 then CSTR1 built 1
	# (:78-111); t5..t8 built 2..5 (+1/call, min rows>>1 = 5) -> 8 calls.
	for i in 8:
		db.tick()
	check(db._built == 5, "window fully built after 8 calls (OPEN0, OPEN1, timer 2, +1/call to 5)")
	check(db._box.size == Vector2(112, 80),
		"fixed 14x10 tile window = 112x80 (GUI_WIN_CLMS1/ROWS_DEF)")
	check(int(db._box.position.y) == 46, "window top at viewYT+46 (Menu_Create Y_BASE)")
	check(db._pos == 0, "no text typed while the window builds (CSTR1 gate)")
	# t9 DLG_0 arms add_char_tmr = dg_DIALOGUE_DELAYS[2,0] = max(10,
	# floor(42*3/5)) = 25 (DialogueWindow_Create:90-116, update_Dialogue:326);
	# t10 DLG_1 -> TALK1 (:330-337); t11..t35 decrement 25 -> 0 (:358-365);
	# t36 types char 1 and re-arms row 1 = 3 (:438-441).
	for i in 27:
		db.tick()                          # t9..t35
	var pos_t35: int = db._pos
	db.tick()                              # t36
	check(pos_t35 == 0 and db._pos == 1,
		"first char types on call 36 (8 build + DLG_0 + DLG_1 + 25-call open delay + 1)")
	check(db._timer == DialogueBox.DELAY_CHAR, "per-char delay = 3 (dg_DIALOGUE_DELAYS)")
	for i in 3:
		db.tick()                          # t37..t39: add_char_tmr 3->2->1->0
	var pos_t39: int = db._pos
	db.tick()                              # t40: timer 0 -> the char types
	check(pos_t39 == 1 and db._pos == 2,
		"next char lands on call 40 = 36 + 3 decrements + 1 (GM add_char_tmr)")
	db.reveal_all()
	check(db.is_fully_shown(), "reveal_all finishes the page")
	# '<' line-break pause = 6; '>' pause = 27 (derived max(2,f(11*3/5)) / max(8,f(45*3/5)))
	check(DialogueBox.DELAY_LINE1 == 6 and DialogueBox.DELAY_LINE2 == 27,
		"line-end pauses 6 / 27 at default speed 2")
	# R-C rewrite (old: advance() -> page 1, page 2, close past the last page;
	# no GM basis, see above). New: the typed-out box runs its last delay
	# (add_char_tmr 3 from 'A' at t40: t41..t43), t44 -> ACTN0 (:457), t45
	# ACTN0 -> ACTN2 (:580-583), then waits for Attack (_0766 = 1, :666-669);
	# the press only starts the close shrink: t47 CLOS0, t48 DSTR1 (:672-678),
	# t49..t54 menu_built_count 4..-1 (:679-689), t55 CLOS1 = press + 8.
	for i in 5:
		db.tick()                          # t41..t45
	check(db.is_open and db._state == DialogueBox.St.ACTN2, "typed out: t44 ACTN0, t45 ACTN2 (:457, :580-583)")
	db.tick()                              # t46
	check(db.is_open and db._state == DialogueBox.St.ACTN2, "ACTN2 waits without a press (:666-669)")
	db.on_press()
	db.tick()                              # t47
	check(db.is_open and db._state == DialogueBox.St.CLOS0, "the press sets CLOS0, box still up (:670)")
	var ui_open: Array = []
	for i in 7:
		db.tick()                          # t48..t54
		ui_open.append(db.is_open)
	check(not ui_open.has(false) and db._built == -1 and db._state == DialogueBox.St.CLOS1,
		"t48..t54: DSTR1 shrinks 5 -> -1, still open (PC frozen, g.pc_lock :748)")
	db.tick()                              # t55
	check(not db.is_open, "closed on call 55 = press + 8 (CLOS1, :690-766)")
	# on_press latches Input.Attack_pressed for the NEXT tick() (TALK1
	# :346-370, ACTN2 :666-670). TOEND with writ_char_pos > 0 types the rest
	# in one call (_C3, :370-381); CLOSE in TALK1 dismisses (:346-357).
	db.open_text("SLOW<TEXT<HERE", "TOEND")
	for i in 36:
		db.tick()                          # t36: first char (schedule above)
	db.on_press()
	db.tick()                              # t37: _C3 -> whole page
	check(db.is_open and db.is_fully_shown(), "TOEND: press mid-type reveals the rest")
	# _C3 leaves add_char_tmr at 3 (no re-arm, :412): t38..t40 run it down,
	# t41 -> ACTN0 (:457), t42 ACTN0 -> ACTN2 (:579-582); the press on t43 is
	# read by ACTN2 (:666-671).
	# R-C rewrite (old: "fully shown: press closes" on call 43). The press sets
	# CLOS0; CLOS0 t44, DSTR1 t45..t50 (5 -> -1), CLOS1 t51 = 43 + 8.
	for i in 5:
		db.tick()                          # t38..t42
	var open_before_press: bool = db.is_open
	db.on_press()
	db.tick()                              # t43
	var open_t43: bool = db.is_open
	for i in 7:
		db.tick()                          # t44..t50
	var open_t50: bool = db.is_open
	db.tick()                              # t51
	check(open_before_press and open_t43 and open_t50 and not db.is_open,
		"fully shown: press on call 43 starts the shrink, closed on call 51 (CLOS0, 6 DSTR1, CLOS1)")
	db.open_text("SLOW<TEXT", "CLOSE")
	for i in 36:
		db.tick()                          # t36: first char -> TALK1 mid-type
	# R-C rewrite (old: "press mid-type dismisses" on the press call). The
	# press sends TALK1 to ACTN2 with _0766 = 0 (:343-357), so t38 ACTN2 ->
	# CLOS0 without a second press; t39 CLOS0, t40..t45 DSTR1, t46 CLOS1.
	db.on_press()
	db.tick()                              # t37
	var open_t37: bool = db.is_open
	for i in 8:
		db.tick()                          # t38..t45
	var open_t45: bool = db.is_open
	db.tick()                              # t46
	check(open_t37 and open_t45 and not db.is_open,
		"CLOSE (default): press mid-type (call 37) closes on call 46 (update_Dialogue:346-357, :666-766)")
	# R-C rewrite (old: "open_text opens a single page", _pages.size() == 1):
	# the box holds the one dialogue string
	db.open_text("HELLO<WORLD")
	check(db._raw == "HELLO<WORLD" and db._skip == "CLOSE", "open_text holds one dialogue string, skip CLOSE")
	# H2: the yes/no offer (gui_state_DIALOGUE3, NPC_B/NPC_D). Literals from
	# update_Dialogue.gml: CSTR1 rows = ROWS_SHOP (ROWS_DEF + 2, :98-105),
	# ACTN0 cursor (:543-566), Menu_Create:7 tmr_cursor_1.
	print("== YES/NO (gui_state_DIALOGUE3: update_Dialogue.gml:98-105, :543-566) ==")
	var yn_held0 := GameInput.held
	GameInput.held = 0
	GameInput.pause_pressed = false
	db.close()
	db.open_choice("60-P TO<PLAY", "TOEND")
	# OPEN0 t1, OPEN1 t2 (timer 2), t3/t4 timer -> CSTR1 built 1, t5..t9
	# built 2..6 = ROWS_SHOP >> 1 (12 >> 1)
	for i in 9:
		db.tick()
	check(DialogueBox.ROWS_SHOP == 12 and db._rows == 12 and db._built == 6
		and db._box.size.y == 96.0,
		"yn_ DIALOGUE3 builds ROWS_SHOP = ROWS_DEF + 2 = 12 rows: built 6 after 9 calls (:98-105)")
	check(DialogueBox.cursor_option == 0, "yn_ CSTR1 zeroes cursor_option (:98-105)")
	db.reveal_all()
	var yn_g := 0
	while db._state != DialogueBox.St.ACTN0 and yn_g < 80:
		db.tick()
		yn_g += 1
	db.tick()                              # the first ACTN0 call
	check(db._state == DialogueBox.St.ACTN0 and DialogueBox.cursor_option == GameInput.L,
		"yn_ ACTN0: a cursor that is not exactly one of L/R becomes L = YES (:545-548)")
	db.on_press()
	db.tick()
	check(db.is_open and db._state == DialogueBox.St.ACTN0,
		"yn_ Attack does not answer: DIALOGUE3's ACTN0 reads only Pause / heldH (:549-566)")
	GameInput.held = GameInput.R
	db.tick()
	check(DialogueBox.cursor_option == GameInput.R and db._tmr_cursor == 7,
		"yn_ held R != cursor at tmr_cursor_1 0 (Menu_Create:7): toggle ^3, tmr = 7 (:561-565)")
	db.tick()                              # tmr 7 -> 6, held == cursor
	GameInput.held = GameInput.L
	var yn_seq: Array = []
	for i in 6:
		db.tick()                          # tmr 6 -> 0; the 6th call toggles
		yn_seq.append(DialogueBox.cursor_option)
	check(yn_seq == [GameInput.R, GameInput.R, GameInput.R, GameInput.R, GameInput.R, GameInput.L],
		"yn_ the next toggle waits out tmr_cursor_1: 7 calls after the last (decrement, then !tmr, :557-563)")
	GameInput.held = 0
	GameInput.pause_pressed = true
	db.tick()                              # P
	GameInput.pause_pressed = false
	check(db.is_open and db._state == DialogueBox.St.CLOS0 and db._gm_timer == 2,
		"yn_ Pause confirms: _CursorFileSelect, timer 2, CLOS0 (:549-554)")
	var yn_open: Array = []
	for i in 9:
		db.tick()                          # P+1..P+9: timer 2 (2 calls), DSTR1 6 -> -1 (7)
		yn_open.append(db.is_open)
	db.tick()                              # P+10: CLOS1
	check(not yn_open.has(false) and not db.is_open,
		"yn_ the 12-row box closes on Pause + 10 (timer 2, DSTR1 6 -> -1, CLOS1 :672-766)")
	check(DialogueBox.cursor_option == GameInput.L and not db._dialogue3 and db._rows == DialogueBox.ROWS,
		"yn_ the answer stays readable after the close (L = YES); the box resets to DIALOGUE1 rows")
	GameInput.held = yn_held0
	db.queue_free()

	# H2 item 4: ItmC3 (the medicine, ITEM_BIT 524288) wears SPR_ITEM_MEDICINE
	# = 476 spr_Item_Flower_1a because the LAST init_mod_control_props.gml
	# write is mod_MedicinePlantItem = 1 (:90-91 -> g_Create.gml:1301-1308).
	var itf := FileAccess.open("res://data/items.json", FileAccess.READ)
	var itdb = JSON.parse_string(itf.get_as_text()) if itf != null else null
	var itc3: Dictionary = {}
	if itdb is Dictionary:
		var itrows = itdb.get("items", itdb)
		if itrows is Dictionary:
			itc3 = itrows.get("ItmC3", {})
	check(int(itc3.get("sprite_id", -1)) == 476 and str(itc3.get("sprite", "")) == "spr_Item_Flower_1a"
		and ResourceLoader.exists("res://assets/items/spr_Item_Flower_1a_0.png"),
		"it_ ItmC3 sprite = SPR_ITEM_MEDICINE 476 spr_Item_Flower_1a (mod_MedicinePlantItem = 1, g_Create:1301-1308)")

	# --- DEATH screen chain (DeathScreen -> NextLife / GameOver -> ContinueSave)
	var dsav := [Player.lives, Player.xp, Player.death_count]
	var ds := DeathScreen.new()
	get_root().add_child(ds)                       # tick()/main() use get_tree()
	# lives remain -> NextLife -> re-enter
	Player.lives = 2
	ds.open(null)
	var saw_nextlife := false
	var nl_steps := 0
	for i in 400:
		nl_steps += int(ds.phase == DeathScreen.Phase.NEXTLIFE)
		if ds.tick():
			break
		if ds.phase == DeathScreen.Phase.NEXTLIFE:
			saw_nextlife = true
	check(saw_nextlife, "lives>0 death reaches NEXTLIFE")
	# counter1 = 2 (NextLifeScreen_Create.gml:13); g counts before the screen looks (it is made
	# first), so 121 is seen on step 119
	check(nl_steps == 119, "death NEXTLIFE lasts 119 steps (%d)" % nl_steps)
	check(Player.lives == 1, "on_death decremented once (2->1)")
	# lives exhausted -> GameOver -> ContinueSave
	Player.lives = 1
	ds.open(null)
	var saw_go := false
	var saw_cs := false
	for i in 600:
		ds.tick()
		if ds.phase == DeathScreen.Phase.GAMEOVER: saw_go = true
		if ds.phase == DeathScreen.Phase.CONTINUE_SAVE: saw_cs = true
		if saw_cs:
			break
	check(Player.lives == 0 and saw_go and saw_cs, "lives==0 death -> GAMEOVER -> CONTINUE_SAVE")
	ds.free()
	Player.lives = dsav[0]; Player.xp = dsav[1]; Player.death_count = dsav[2]

	# ============================================================================
	# Phase 5a: spell-cast history + NPC_C spell-sequence secrets (RESEARCH §1-3)
	# ============================================================================
	print("== SPELL-SEQ: cast history + sequence generation + NPC_C FSM ==")
	# --- history is an append-only RUNTIME log (cast_spell.gml:12) ---
	Player.spell_history = []
	Player.record_spell_cast(32)
	Player.record_spell_cast(1)
	check(Player.spell_history == [32, 1], "seq_ record_spell_cast appends each cast (dl_spell_history)")

	# --- generate_spell_sequences: 3 tablets, count=4 => len 4, GML seeds/groups ---
	SaveGame.generate_spell_sequences(4)
	var seq_t0: Array = SaveGame.spell_sequence(0)
	var seq_t1: Array = SaveGame.spell_sequence(1)
	var seq_t2: Array = SaveGame.spell_sequence(2)
	check(seq_t0.size() == 4 and seq_t1.size() == 4 and seq_t2.size() == 4,
		"seq_ count=4 -> each tablet sequence has 4 spells (SpellSeq_COUNT)")
	# seeds: tablet0 REFLECT(32), tablet1/2 ENIGMA(64) (generate_spell_sequences:77-79)
	check(32 in seq_t0, "seq_ tablet0 (King's Tomb) seeds REFLECT 32")
	check((64 in seq_t1) and (64 in seq_t2), "seq_ tablet1/2 seed ENIGMA 64")
	# every bit is drawn from the seed or a group table (no stray bits)
	var seq_pool := {1: true, 2: true, 16: true, 4: true, 8: true, 32: true, 64: true}
	var seq_pool_ok := true
	for seq_s in [seq_t0, seq_t1, seq_t2]:
		for seq_b in seq_s:
			if not seq_pool.has(int(seq_b)):
				seq_pool_ok = false
	check(seq_pool_ok, "seq_ all bits come from the seed/group tables (1/2/16/4/8/32/64)")

	# --- spell_sequence_is_complete compare (spell_sequence_is_complete.gml) ---
	var seq_npc := NPC.make("NPC_C", "PROBE", 0, "0C_00_", "", 1)
	seq_npc.seq_bits = [32, 1, 4, 2]
	seq_npc.seq_baseline = 0
	Player.spell_history = [16, 8, 32, 1, 4, 2]          # tail == seq_bits
	check(seq_npc._spell_sequence_complete(), "seq_ tail match -> complete")
	Player.spell_history = [16, 8, 32, 1, 4, 8]          # wrong last bit
	check(not seq_npc._spell_sequence_complete(), "seq_ wrong tail bit -> not complete")
	Player.spell_history = [32, 1]                        # fewer than SpellSeq_COUNT
	check(not seq_npc._spell_sequence_complete(), "seq_ too few casts -> not complete")
	# baseline: casts BEFORE the tablet spawned don't count (SpellHist_COUNT1)
	Player.spell_history = [32, 1, 4, 2]
	seq_npc.seq_baseline = 4                              # all 4 predate the spawn
	check(not seq_npc._spell_sequence_complete(), "seq_ baseline excludes pre-spawn casts")
	seq_npc.free()

	# --- ver1 full FSM: place lays the plug; completion clears it + latches ---
	var seq_grid := PackedInt32Array()
	seq_grid.resize(40 * 40)
	var seq_v1 := NPC.make("NPC_C", "PROBEV1", 0, "0C_00_", "", 1)
	seq_v1.solid = seq_grid
	seq_v1.solid_w = 40
	seq_v1.solid_h = 40
	Player.spell_history = []                             # baseline 0 at spawn
	seq_v1.place_px(80, 64)                               # Block at (10,12)-(11,13)
	var seq_bx := 80 >> 3
	var seq_by := (64 + 32) >> 3
	var seq_plug_set: bool = (seq_grid[seq_by * 40 + seq_bx] & 1) != 0
	check(seq_plug_set and seq_v1.seq_sub == NPC.SEQ_STATE_SEQ,
		"seq_ ver1 place lays the 2x2 plug + arms SEQ (NPC_init2:236-241)")
	# cast the room's generated sequence, then run the FSM to DONE
	for seq_cb in seq_v1.seq_bits:
		Player.record_spell_cast(int(seq_cb))
	var seq_p := Player.new()
	seq_p.spell_flash_timer = 0
	for i in 20:
		seq_v1._tick_spell_seq(seq_p)
	var seq_plug_cleared: bool = (seq_grid[seq_by * 40 + seq_bx] & 1) == 0
	check(seq_v1.seq_sub == NPC.SEQ_STATE_DONE, "seq_ ver1 FSM reaches DONE after the sequence")
	check(seq_plug_cleared, "seq_ ver1 completion clears the 2x2 plug (NPC_C_update:119-128)")
	check(SaveGame.is_spell_seq_done("PROBEV1", 0), "seq_ ver1 sets the _Complete latch")
	seq_v1.free()

	# --- ver3: NPC_C completion + the Kakusu011 handshake contract ---
	# (The tree-group lookup that wires NPC_C -> Kakusu011 in-game is soak-verified;
	# SceneTree._init can't register group members, so the probe drives the contract
	# directly: ver3 completes/attempts the poke, and Kakusu011 answers poke_seq_reveal.)
	var seq_k11 := Kakusu.make("Kakusu011")
	seq_k11.place_px(504, 184)
	check(seq_k11.seq_sub == Kakusu.SEQU and not seq_k11.revealed,
		"seq_ Kakusu011 starts hidden/inert (SUB_STATE_SEQU)")
	check(seq_k11.hspd_jump == 48 and seq_k11.vspd_jump == 144,
		"seq_ Kakusu011 jump bytes HSPD_JUMP_2 48 / VSPD_JUMP_HGH2 144")
	var seq_v3 := NPC.make("NPC_C", "PROBEV3", 0, "0C_02_", "", 3)
	Player.spell_history = []
	seq_v3.place_px(504, 168)                            # ver3: no plug, arms SEQ, baseline 0
	check(seq_v3.seq_sub == NPC.SEQ_STATE_SEQ, "seq_ ver3 place arms SEQ (no plug)")
	for seq_cb2 in seq_v3.seq_bits:
		Player.record_spell_cast(int(seq_cb2))
	for i in 20:
		seq_v3._tick_spell_seq(seq_p)
	check(seq_v3.seq_sub == NPC.SEQ_STATE_DONE,
		"seq_ ver3 completion reaches DONE (attempts the Kakusu poke, NPC_C_update:74-83)")
	# Kakusu011 answers the poke (with(Kakusu){sub_state=CMPL1}) then leaps out
	# (Kakusu011_update CMPL1): vspd = VSPD_REVEAL 144, ogr = OGR_JUMP 1, sub ACTV.
	seq_k11.poke_seq_reveal()
	check(seq_k11.seq_sub == Kakusu.SEQ_CMPL1, "seq_ Kakusu011 answers the poke -> CMPL1")
	seq_k11._tick_seq_reveal(seq_p)
	check(int(seq_k11.vspd) == 144 and seq_k11.ogr == 1 and seq_k11.seq_sub == Kakusu.SEQ_ACTV,
		"seq_ Kakusu011 leaps out: vspd 144, ogr 1, sub_state ACTV")
	check(seq_k11.revealed, "seq_ Kakusu011 becomes a live (drawn) enemy after the leap")
	seq_v3.free()
	seq_k11.free()
	seq_p.free()
	Player.spell_history = []

	# ============================================================================
	# Wave B (QP4/QP5): stateful dialogue page ladder + Saria bridge
	# (QUEST_PLUMBING_PLAN; update_Dialogue_1a.gml + Cutscene_SariaBridge)
	# ============================================================================
	print("== QUEST PLUMBING B: dialogue-ver ladder + Saria bridge ==")
	var qpb_items0 := Player.items
	var qpb_quests0: Dictionary = SaveGame.quests.duplicate()

	# NPC_5 quest giver: A before the item, B after (update_Dialogue_1a.gml:61-76;
	# quest_is_complete.gml:17-30; final key = datakey + ver, update_Dialogue.gml:188).
	var qpb_ruto := NPC.make("NPC_5", "TownA_005", 0, "05_01_", "Jill", 1)
	qpb_ruto.quest_id = "_Ruto_Spell"
	Player.items = 0
	check(qpb_ruto._pick_ver() == "A", "qpb_ Ruto NPC_5: no trophy -> page 05_01_A")
	Player.items = 262144                          # ITM_TRPH
	check(qpb_ruto._pick_ver() == "B", "qpb_ Ruto NPC_5: trophy bit -> page 05_01_B")
	qpb_ruto.free()

	var qpb_saria := NPC.make("NPC_5", "TownA_005", 1, "05_02_", "Zoey", 1)
	qpb_saria.quest_id = "_Saria_Spell"
	Player.items = 0
	check(qpb_saria._pick_ver() == "A", "qpb_ Saria NPC_5: no mirror -> 05_02_A")
	Player.items = 131072                          # ITM_MIRR
	check(qpb_saria._pick_ver() == "B", "qpb_ Saria NPC_5: mirror bit -> 05_02_B")
	qpb_saria.free()

	# NPC_5 Nabooru: B once the fountain/waterfall quest flag is set (the ONE NPC_5
	# gated on dm_quests, not an item bit -- quest_is_complete.gml:44-47; the flag is
	# written by CutsceneWaterfall, QP2 Wave C).
	var qpb_nab := NPC.make("NPC_5", "TownA_011", 0, "05_04_", "Barb", 1)
	qpb_nab.quest_id = "_Nabooru_Spell"
	SaveGame.quests = {}
	check(qpb_nab._pick_ver() == "A", "qpb_ Nabooru NPC_5: quest not done -> 05_04_A (door shut)")
	SaveGame.set_quest("_Nabooru_Quest_Complete")
	check(qpb_nab._pick_ver() == "B", "qpb_ Nabooru NPC_5: _Nabooru_Quest_Complete -> 05_04_B (door opens)")
	qpb_nab.free()
	SaveGame.quests = {}

	# NPC_8 fairy-friend: B once the fairy is rescued (:159-161, ITM_FRY1 = 256).
	var qpb_ff := NPC.make("NPC_8", "PROBE", 0, "08_00_", "", 2)
	Player.items = 0
	check(qpb_ff._pick_ver() == "A", "qpb_ NPC_8: no rescued fairy -> 08_00_A")
	Player.items = 256                             # ITM_FRY1
	check(qpb_ff._pick_ver() == "B", "qpb_ NPC_8: ITM_FRY1 -> 08_00_B")
	qpb_ff.free()

	# NPC_9 v2 Riverman: A without the note, B with it -> arms _Bridge_Qualified
	# (:173-180 + quest_is_complete.gml:91-95, ITM_NOTE = 65536).
	SaveGame.quests = {}
	var qpb_rm := NPC.make("NPC_9", "TownA_085", 0, "09_01_", "Cole", 2)
	qpb_rm.quest_id = "_Saria_Bridge"
	Player.items = 0
	check(qpb_rm._pick_ver() == "A", "qpb_ Riverman NPC_9 v2: no note -> 09_01_A")
	check(not SaveGame.has_quest("_Bridge_Qualified"), "qpb_ Riverman: no note -> bridge NOT armed")
	Player.items = 65536                           # ITM_NOTE
	check(qpb_rm._pick_ver() == "B", "qpb_ Riverman NPC_9 v2: note bit -> 09_01_B")
	check(SaveGame.has_quest("_Bridge_Qualified"), "qpb_ Riverman B page arms _Bridge_Qualified (:177)")
	qpb_rm.free()

	# NPC_9 v4 talked_to_count gate: A below 4 talks, B at 4 (:185-187).
	var qpb_ache := NPC.make("NPC_9", "PROBE", 0, "09_04_", "", 4)
	qpb_ache.talked_to_count = 3
	check(qpb_ache._pick_ver() == "A", "qpb_ NPC_9 v4: 3 talks -> 09_04_A")
	qpb_ache.talked_to_count = 4
	check(qpb_ache._pick_ver() == "B", "qpb_ NPC_9 v4: 4 talks -> 09_04_B (talked_to_count>=4)")
	qpb_ache.free()

	# NPC_9 v6 Error: B once _ErrorFriend armed by v7 (Error's friend, :197-205).
	SaveGame.quests = {}
	var qpb_err := NPC.make("NPC_9", "PROBE", 0, "09_02_", "", 6)
	check(qpb_err._pick_ver() == "A", "qpb_ Error NPC_9 v6: friend not met -> 09_02_A")
	var qpb_efr := NPC.make("NPC_9", "PROBE", 0, "09_03_", "", 7)
	check(qpb_efr._pick_ver() == "A", "qpb_ Error's friend v7 stays page A")
	check(SaveGame.has_quest("_ErrorFriend"), "qpb_ v7 writes _ErrorFriend (:204)")
	check(qpb_err._pick_ver() == "B", "qpb_ Error v6 -> 09_02_B after meeting the friend")
	qpb_err.free()
	qpb_efr.free()

	# wizard-D regression: the ladder must NOT touch NPC_7 (it keeps its talk() D-path).
	var qpb_wiz := NPC.make("NPC_7", "PROBE", 0, "07_00_", "Adam", 1)
	check(qpb_wiz._pick_ver() == "A", "qpb_ wizard NPC_7 falls through the ladder (D-path stays in talk())")
	qpb_wiz.free()

	# QP5 Saria bridge ceremony: lays the plank row across the gap, re-applies on
	# rebuild (cutscene_build_bridge_1:103-127; TownA_004 gap = cols 56..87, row 25).
	var qpb_tw := TileWorld.new()
	qpb_tw.w = 128
	qpb_tw.h = 32
	var qpb_grid := PackedInt32Array()
	qpb_grid.resize(128 * 32)
	for gy in range(25, 32):
		for gx in 128:
			if gx <= 55 or gx >= 88:
				qpb_grid[gy * 128 + gx] = 1        # banks solid; cols 56..87 = river gap
	qpb_tw.solid = qpb_grid
	var qpb_cs := CutsceneSariaBridge.new()
	qpb_cs.setup(qpb_tw)
	check(qpb_cs.clm_l == 56 and qpb_cs.clm_r == 87 and qpb_cs.row == 25 and qpb_cs.clms == 32 and qpb_cs.dir == 0,
		"qpb_ bridge scan: gap cols 56..87, walkway row 25, both-ends (Cutscene_SariaBridge_init)")

	SaveGame.quests = {}
	var qpb_pl := Player.new()
	qpb_pl.xl = 512                                # centre 520 in the proximity band [384,768]
	qpb_pl.pc_lock = false
	qpb_cs.tick(qpb_pl)
	check(not qpb_cs.cutscene and qpb_tw.solid[25 * 128 + 56] == 0,
		"qpb_ bridge idle without _Bridge_Qualified (no planks laid, no lock)")
	SaveGame.set_quest("_Bridge_Qualified")
	qpb_cs.tick(qpb_pl)
	check(qpb_pl.pc_lock and qpb_cs.cutscene, "qpb_ bridge build locks the PC (Cutscene_SariaBridge_update:10)")
	var qpb_done := false
	for i in 200:
		qpb_cs.tick(qpb_pl)
		if qpb_cs.built:
			qpb_done = true
			break
	check(qpb_done, "qpb_ bridge builds to completion in-band")
	check(not qpb_pl.pc_lock, "qpb_ pc_lock released on completion (cutscene_build_bridge_1:126)")
	var qpb_planks := true
	var qpb_rails := true
	for c in range(56, 88):
		if qpb_tw.solid[25 * 128 + c] != 2:
			qpb_planks = false
		if qpb_tw.solid[24 * 128 + c] != 0:
			qpb_rails = false
	check(qpb_planks, "qpb_ row 25 cols 56..87 laid as one-way plank (solid 2, TSRC $A0)")
	check(qpb_rails, "qpb_ row 24 cols 56..87 stay non-solid railing (solid 0, TSRC $B0)")

	# re-apply on rebuild: restore the gap, fresh cutscene, flag still set -> rebuilds.
	for c in range(56, 88):
		qpb_tw.solid[25 * 128 + c] = 0
	var qpb_cs2 := CutsceneSariaBridge.new()
	qpb_cs2.setup(qpb_tw)
	for i in 200:
		qpb_cs2.tick(qpb_pl)
		if qpb_cs2.built:
			break
	var qpb_re := true
	for c in range(56, 88):
		if qpb_tw.solid[25 * 128 + c] != 2:
			qpb_re = false
	check(qpb_re, "qpb_ bridge re-applies on scene rebuild (_Bridge_Qualified persists in quests)")
	# cutscene_build_bridge_1.gml:27-37: the count starts at (g.counter1 & 7) + 1 and each 8th
	# lays a column. Clock 5 -> 6, 7, 8: the third frame
	for c in range(56, 88):
		qpb_tw.solid[25 * 128 + c] = 0
	var qpb_cs3 := CutsceneSariaBridge.new()
	qpb_cs3.setup(qpb_tw)
	var qpb_clock := GameObj.gcounter1
	var qpb_first := 0
	for i in 12:
		GameObj.gcounter1 = 5 + i
		qpb_cs3.tick(qpb_pl)
		if qpb_first == 0 and qpb_tw.solid[25 * 128 + 56] == 2:
			qpb_first = i + 1
	GameObj.gcounter1 = qpb_clock
	check(qpb_first == 3, "bs4_ the Saria bridge builds in step with g.counter1 (frame %d)" % qpb_first)
	qpb_cs3.free()
	qpb_cs.free()
	qpb_cs2.free()
	qpb_pl.free()
	qpb_tw.free()

	Player.items = qpb_items0
	SaveGame.quests = qpb_quests0

	# ============================================================================
	# W4 TITLE LANE (ttl_): boot splash / mode fast paths / title scroll /
	# FileSelect cues+grid+cursors / save slots / continue rule / options.
	# RESEARCH_TITLE_FILESELECT.md §7 pins — every literal GML-cited.
	# ============================================================================
	print("== W4 TITLE LANE: boot/title/fileselect/continue/options ==")

	# --- boot splash (pin 1): 7 frames, 0-2 gray $747474, 3-6 C_BLK1
	# (obj_start_Create.gml:52 DURATION1=$07, :56 COLOR1=$747474;
	# obj_start_Step.gml:4-11)
	check(MenuDirector.BOOT_SPLASH_FRAMES == 7, "ttl_ boot splash = 7 frames (DURATION1=$07)")
	check(MenuDirector.boot_splash_color(0) == Color("#747474")
		and MenuDirector.boot_splash_color(2) == Color("#747474"),
		"ttl_ splash frames 0-2 clear $747474 (COLOR1 = p.C_GRY3)")
	check(MenuDirector.boot_splash_color(3) == Color("#010101")
		and MenuDirector.boot_splash_color(6) == Color("#010101"),
		"ttl_ splash frames 3-6 clear p.C_BLK1")

	# --- mode-FSM fast paths: only a bare launch (or --title) boots the lane
	check(MenuDirector.wants_title([]), "ttl_ bare boot enters the title lane")
	check(MenuDirector.wants_title(["--frames=60"]), "ttl_ --frames guard alone stays a title boot")
	check(MenuDirector.wants_title(["--title", "--frames=60"]), "ttl_ --title forces the lane")
	check(not MenuDirector.wants_title(["--scene=TownA_000"]), "ttl_ --scene fast path never enters TITLE")
	check(not MenuDirector.wants_title(["--scene=TownA_000", "--play"]), "ttl_ --scene --play fast path skips TITLE")
	check(not MenuDirector.wants_title(["--play"]), "ttl_ --play skips TITLE")
	check(not MenuDirector.wants_title(["--owcell=100,95"]), "ttl_ --owcell skips TITLE")
	check(not MenuDirector.wants_title(["--overworld"]), "ttl_ --overworld skips TITLE")
	check(not MenuDirector.wants_title(["--home"]), "ttl_ --home keeps the debug HOME start")
	check(not MenuDirector.wants_title(["--debugpal"]), "ttl_ --debugpal skips TITLE")

	# --- goto_title reen literal (goto_title_rm.gml:20: f.reen =
	# EXIT_NAME_GAME_START = RM_NAME_NPALACE+"00", ZALiA.project.gmx macros)
	check(MenuDirector.EXIT_NAME_GAME_START == "_WestA_0000",
		"ttl_ goto_title f.reen = \"_WestA_0000\"")

	# --- title scroll (pin 2): counter starts $100 (TitleScreen_Create.gml:263),
	# SCROLL2_DELAY 8 (:256), boot title_y = -(story_y+Story_H) (:282)
	var ttl := TitleScreen.new()
	ttl.build_visuals = false
	check(ttl.counter == 0x100, "ttl_ counter starts at $100")
	check(TitleScreen.SCROLL2_DELAY == 8, "ttl_ SCROLL2_DELAY = 8")
	check(ttl.title_y == -(TitleScreen.TITLE_Y_START + TitleScreen.STORY_YOFF + 0xE0),
		"ttl_ boot title_y = -(story_y + Story_H) (Create:282)")
	check(TitleScreen.STARS.size() == 25, "ttl_ 25-star sky table (Create:61-206)")
	# cadence: 1px per 4 frames (update_TitleScreen.gml:27-39)
	ttl.body_frames = 1 << 30              # no music reset during the test
	ttl.title_y = 5
	ttl.counter = 256
	for i in 8:
		ttl.tick()
	check(ttl.title_y == 3, "ttl_ scroll = 1px per 4 frames (2px over 8f, got y=%d)" % ttl.title_y)
	# music reset re-arms the reveal: counter=-1(+1=0), title_y=TITLE_Y_RESET
	# then the same frame scrolls once (update_TitleScreen.gml:19-38)
	ttl.intro_frames = 0
	ttl._music_frames = ttl.body_frames - 1    # next tick wraps
	ttl.tick()
	check(ttl.cycle_num == 1 and ttl.counter == 0
		and ttl.title_y == TitleScreen.TITLE_Y_START - 1,
		"ttl_ music reset: counter=-1++, title_y=TITLE_Y_RESET(%d)-1 (got c=%d y=%d)"
		% [TitleScreen.TITLE_Y_START, ttl.counter, ttl.title_y])
	# shooting star: 24 moves of (+3,+2) every 4th frame; re-arm at counter 364
	# (Create:223-233 SSTAR_VISIBLE_DELAY=$16C final, MAX_MOVES=$18, MOVE 3/2)
	check(TitleScreen.SSTAR_MOVE == Vector2i(3, 2) and TitleScreen.SSTAR_MAX_MOVES == 24
		and TitleScreen.SSTAR_VISIBLE_DELAY == 364, "ttl_ shooting star constants 3/2, 24, $16C")
	ttl.sstar_move_num = 24
	ttl.cycle_num = 2                       # re-arm needs cycle_num > 1
	ttl.counter = 363
	ttl._music_frames = 0
	ttl.tick()
	check(ttl.sstar_move_num == 0, "ttl_ shooting star re-arms at counter 364, cycle>1")
	ttl.counter = 511                       # _count==2 band: moves resume
	for i in 4:
		ttl.tick()
	check(ttl.sstar_move_num == 1, "ttl_ shooting star steps once per 4 frames in the _count==2 band")
	# PLAYER SKIN registry (OPTIONS PARITY Phase C; PC_init.gml:72-116):
	# 44 built-in skins in call order, idx 0 = Link (PCSkin_DEFAULT_SPRITE 19);
	# composite rows switch on the _SHIELD/sword items (draw_pc_skin:49-64)
	check(PCSkins.count() == 44, "skn_ 44 built-in skins (PC_init:73-116)")
	check(PCSkins.skin_name(0) == "Link" and PCSkins.creator(0) == "Kazunobu Shimizu",
		"skn_ idx 0 = Link / Kazunobu Shimizu (PCSkin_DEFAULT_SPRITE)")
	check(PCSkins.skin_name(42) == "Stalfos" and PCSkins.creator(42) == "Mister Mike",
		"skn_ idx 42 = Stalfos / Mister Mike (registry order preserved)")
	check(PCSkins.rows_for(0) == [0, 2, 4] and PCSkins.rows_for(4096) == [1, 2, 4]
		and PCSkins.rows_for(32768) == [0, 2, 5],
		"skn_ composite rows: Shield02 on item 4096, Sword02 on 32768")
	check(PCSkins.current == 0, "skn_ default skin idx 0")

	# MaskWideView pillarbox (g_Create:57-60, Surface_Step:15-37): W=112,
	# state 1 -> 2 on the first live logo-scroll frame, 0.25/frame shrink
	check(TitleScreen.MASK_W == 112 and is_equal_approx(TitleScreen.MASK_SHRINK, 0.25),
		"msk_ MaskWideView_W = 112, shrink = 0.25/frame")
	ttl.mask_state = 1
	ttl.mask_w = float(TitleScreen.MASK_W)
	ttl.counter = 255                        # tick -> 256, &3 == 0
	ttl.title_y = 5
	ttl._music_frames = 0
	ttl.intro_frames = 1 << 29               # no reset interference
	ttl.tick()
	check(ttl.mask_state == 2, "msk_ state 1->2 on a scroll frame (title_y>0, counter&3==0)")
	var mw := ttl.mask_w
	ttl.tick()
	check(is_equal_approx(ttl.mask_w, mw - 0.25), "msk_ shrink = 0.25 per frame")
	ttl.mask_state = 2
	ttl.mask_w = 0.25
	ttl.tick()
	check(ttl.mask_w == 0.0 and ttl.mask_state == 0, "msk_ dies at w <= 0 (MaskWideView = 0)")

	# cover: black for the first 4 frames (counter1 0-3; update_TitleScreen:52)
	var ttl2 := TitleScreen.new()
	ttl2.build_visuals = false
	for i in 4:
		ttl2.tick()
	check(ttl2.cover_can_draw, "ttl_ cover still down after 4 frames (counter1 3)")
	ttl2.tick()
	check(not ttl2.cover_can_draw, "ttl_ cover lifts once g.counter1 >= 4")
	ttl.free()
	ttl2.free()

	# --- FileSelect cue table (pin 3; FileSelect_Create.gml:359-383)
	check(FileSelect.CUE_CHANGE_STATE_0A == 8 and FileSelect.CUE_CHANGE_STATE_1A == 4
		and FileSelect.CUE_CHANGE_STATE_1B == 13 and FileSelect.CUE_CHANGE_STATE_2A == 5
		and FileSelect.CUE_CHANGE_STATE_3A == 4, "ttl_ cue change_state 8/4/13/5/4")
	check(FileSelect.CUE_COVER_STOP_0A == 9 and FileSelect.CUE_COVER_STOP_1A == 5
		and FileSelect.CUE_COVER_STOP_1B == 14 and FileSelect.CUE_COVER_STOP_2A == 6
		and FileSelect.CUE_COVER_STOP_3A == 5, "ttl_ cue cover_stop 9/5/14/6/5")
	check(FileSelect.CUE_COVER_START_1A == 2 and FileSelect.CUE_COVER_START_1B == 10
		and FileSelect.CUE_COVER_START_2A == 2 and FileSelect.CUE_COVER_START_3A == 2,
		"ttl_ cue cover_start 2/10/2/2")
	check(FileSelect.CUE_CHANGE_ROOM == 8, "ttl_ slot->NextLife at counter1 == 8")

	# --- char grid (pin 4; FileSelect_Create.gml:77-99, FS_cursor_char_move.gml,
	# Register_update.gml:42-48)
	check(FileSelect.CHAR_TABLE.length() == 44, "ttl_ char table = 44 cells")
	check(FileSelect.CHAR_CLMS == 11 and FileSelect.CHAR_ROWS == 4, "ttl_ grid 4 rows x 11 cols")
	check(FileSelect.char_move(17, 11) == 39, "ttl_ 'R' down skips the ?-pad into '6'")
	check(FileSelect.char_move(24, 11) == 35, "ttl_ 'Y' down lands on '2' (no pad)")
	check(FileSelect.char_move(0, -11) == 33, "ttl_ 'A' up wraps to '0' (mod 44)")
	check(FileSelect.char_move(35, 11) == 2, "ttl_ digit row down wraps past 44 to 'C'")
	check(FileSelect.char_move(27, 1) == 33, "ttl_ '.' right skips the 5-cell pad to '0'")
	check(FileSelect.write_char("        ", 0, "L") == "L       ",
		"ttl_ A/Start writes at the position (delete+insert)")
	check((7 + 1) % FileSelect.NAME_LIMIT == 0, "ttl_ position advance wraps (pos+1) % 8")

	# --- cursor skip rules (pin 5; FileSelect_cursor_move.gml)
	var made := [false, true, false]
	check(FileSelect.cursor_move_main(4, 1, made) == 1, "ttl_ MAIN skips unregistered slots")
	check(FileSelect.cursor_move_main(2, 1, [true, true, true]) == 4,
		"ttl_ REGISTER row hidden when all 3 slots are full")
	check(FileSelect.cursor_move_main(0, 1, [false, false, false]) == 3,
		"ttl_ ELIMINATE row hidden when no slot exists")
	check(FileSelect.cursor_move_eliminate(3, 1, made) == 1
		and FileSelect.cursor_move_eliminate(1, 1, made) == 3,
		"ttl_ ELIMINATE stops only on registered slots + DONE")
	check(FileSelect.cursor_move_register(FileSelect.ROW_DONE, 1, 2) == 1,
		"ttl_ REGISTER name row locked to Register_file_num")
	check(FileSelect.cursor_move_register(1, 1, 2) == FileSelect.ROW_ADVENTURE
		and FileSelect.cursor_move_register(FileSelect.ROW_ADVENTURE, 1, 2) == FileSelect.ROW_RANDO
		and FileSelect.cursor_move_register(FileSelect.ROW_RANDO, 1, 2) == FileSelect.ROW_DIFFICULTY
		and FileSelect.cursor_move_register(FileSelect.ROW_DONE, -1, 2) == FileSelect.ROW_DIFFICULTY,
		"ttl_ REGISTER: name, the port's ADVENTURE, RANDO, the port's DIFFICULTY, DONE")

	# --- save slots: migration + card fields + round-trip (pins 6+7;
	# FS_set_stats.gml:22-28, set_save_props_def.gml, file_save eliminate arm,
	# register_file.gml:55-58 the ZELDA seam)
	var sav_snap := [Player.hp, Player.mp, Player.xp, Player.items,
		Player.spells_learned, Player.skills, Player.atk_level, Player.level_mag,
		Player.level_lif, Player.lives, Player.death_count, Player.HP_MAX,
		Player.MP_MAX, Player.palaces_done, Player.keys_by_dungeon,
		SaveGame.save_name, SaveGame.quest_num, SaveGame.cont_town,
		SaveGame.current_slot, Player.xp_pending, Player.xp_next]
	DirAccess.make_dir_recursive_absolute("user://probe_slots")
	SaveGame.dir = "user://probe_slots/"
	for si in 3:
		DirAccess.remove_absolute(SaveGame.dir + "save_%d.json" % (si + 1))
	# migration: legacy save.json -> slot 1 as LINK (plan Phase H decision)
	var lf := FileAccess.open(SaveGame.dir + "save.json", FileAccess.WRITE)
	lf.store_string(JSON.stringify({"scene": "TownA_004", "xp": 123}))
	lf = null
	SaveGame.ensure_slots()
	var mcard := SaveGame.read_slot_card(1)
	check(mcard.created and str(mcard.name) == "LINK    ",
		"ttl_ legacy save.json migrates to slot 1 as \"LINK    \"")
	# fresh card shape (files-always-exist eliminated default)
	var fresh := SaveGame.read_slot_card(2)
	check(not fresh.created and str(fresh.name) == "        ",
		"ttl_ missing slot reads as the eliminated shape (8 spaces)")
	# register defaults (set_save_props_def: lives 3, levels 1/1/1, quest 1,
	# xp 0, spells 0; reen = game start -> port scene "")
	check(FileSelect.quest_for_name("LONK    ") == 1, "ttl_ normal name -> quest 1")
	check(FileSelect.quest_for_name("ZELDA   ") == 2, "ttl_ \"ZELDA\" + spaces -> quest 2 (seam)")
	check(FileSelect.quest_for_name("ZELDAA  ") == 1, "ttl_ non-space extra char defeats the seam")
	SaveGame.register_slot(2, "LONK    ", FileSelect.quest_for_name("LONK    "))
	var card2 := SaveGame.read_slot_card(2)
	check(card2.created and str(card2.name) == "LONK    " and int(card2.quest) == 1
		and int(card2.deaths) == 0 and int(card2.atk) == 1 and int(card2.mag) == 1
		and int(card2.lif) == 1, "ttl_ registered card: name8/quest1/deaths0/levels 1-1-1")
	SaveGame.register_slot(3, "ZELDA   ", FileSelect.quest_for_name("ZELDA   "))
	check(int(SaveGame.read_slot_card(3).quest) == 2,
		"ttl_ ZELDA slot stores quest_num 2 (FileSelect_register_file.gml:25-28 — a real quest-2 entry since #198)")
	SaveGame.current_slot = 3
	SaveGame.load_save()
	check(SaveGame.quest_num == 2, "q2_ loading the ZELDA slot hydrates quest_num 2 into gameplay")
	# --- the quest-2 New Game+ rollover (GameEnd_1B_update.gml:442-476):
	# carries EXACTLY skills/spells/levels/cucco; resets the rest ---
	Player.skills = 3
	Player.spells_learned = 255
	Player.atk_level = 8
	Player.level_mag = 7
	Player.level_lif = 6
	Player.cucco_skills = 5
	Player.cucco2_acquired = true
	Player.items = 4194304          # MAGIC_KEY — must NOT survive
	Player.xp = 4321                # must NOT survive
	SaveGame.consumed = {"PalcA_016": [1, 2]}
	SaveGame.quests["_Some_Flag"] = true
	SaveGame.quest_duration = 999
	# #205 S4 pre-seed: a found-hint recorder + a sidecar carrying _Found_Hint
	# (GameEnd_1B_update.gml:486-506 scrubs both at the rollover)
	RandoData.hints_recorder = {"_Rauru01": {"_Item": "_CANDLE"}}
	var r5sc := FileAccess.open(RandoData.sidecar_path(3), FileAccess.WRITE)
	r5sc.store_string(JSON.stringify({"_Found_Hint": "x", "_Rando_Seed": "7"}))
	r5sc = null
	SaveGame.quest2_rollover()
	check(SaveGame.quest_num == 2 and Player.skills == 3
		and Player.spells_learned == 255 and Player.atk_level == 8
		and Player.level_mag == 7 and Player.level_lif == 6
		and Player.cucco_skills == 5 and Player.cucco2_acquired,
		"q2_ rollover carries the 7 fields (GameEnd_1B:444-452 snapshot, :455-474 restore)")
	check(Player.items == 0 and Player.xp == 0 and SaveGame.consumed.is_empty()
		and SaveGame.quests.is_empty() and SaveGame.quest_duration == 0,
		"q2_ rollover resets items/xp/progress maps + _Quest02_Duration = 0 (set_save_props_def)")
	check(int(SaveGame.read_slot_card(3).quest) == 2 and int(SaveGame.read_slot_card(3).atk) == 8,
		"q2_ rollover persisted: the slot file is quest 2 with the carried atk level")
	# #205 S4: the rollover clears the hint recorder + scrubs _Found_Hint out
	# of the sidecar (other keys kept) — GameEnd_1B_update.gml:486-506
	check(RandoData.hints_recorder.is_empty(),
		"q5_ rollover clears the found-hint recorder (GameEnd_1B:486)")
	var r5rd := FileAccess.open(RandoData.sidecar_path(3), FileAccess.READ)
	var r5full = JSON.parse_string(r5rd.get_as_text()) if r5rd != null else null
	r5rd = null
	check(r5full is Dictionary and not r5full.has("_Found_Hint")
		and str(r5full.get("_Rando_Seed", "")) == "7",
		"q5_ rollover scrubs _Found_Hint from the sidecar, keeps the rest (:487-506)")
	# #205 S6: the pre-reset quest-1 clock survives as the dormant key
	check(SaveGame.quest_dur_q1 == 999 and SaveGame.quest_duration == 0,
		"q5_ rollover stashes _Quest01_Duration dormant (file_save.gml:63 model)")
	SaveGame.load_save()   # re-hydrate slot 3 from disk
	check(SaveGame.quest_dur_q1 == 999,
		"q5_ quest_dur_q1 persists through save/load (additive key)")
	DirAccess.remove_absolute(RandoData.sidecar_path(3))
	SaveGame.quest_num = 1
	# --- #206 M1: the `_Target_Game_Order` writer + peel (FileSelect_Step
	# :131-159 + MiniGameA_init:44-58) ---
	SaveGame.quests.clear()
	var mg_o := SaveGame.target_game_order()
	check(mg_o.length() == 160
		and bool(SaveGame.quests.get("_Target_Game_Order_Set", false))
		and str(SaveGame.quests.get("_Target_Game_Order_Reset", "")) == mg_o,
		"mg_ order = 8 shuffles x 10 ids = 160 hex chars + the _Reset backup + latch")
	var mg_counts := {}
	for i in range(0, 160, 2):
		var cid := ("0x" + mg_o.substr(i, 2)).hex_to_int()
		mg_counts[cid] = int(mg_counts.get(cid, 0)) + 1
	# quest-1 multiset [2,6,9,9,10,11,11,4,5,8] x8 passes (:139)
	check(mg_counts.size() == 8 and mg_counts.get(9, 0) == 16
		and mg_counts.get(11, 0) == 16 and mg_counts.get(2, 0) == 8
		and mg_counts.get(6, 0) == 8 and mg_counts.get(10, 0) == 8
		and mg_counts.get(4, 0) == 8 and mg_counts.get(5, 0) == 8
		and mg_counts.get(8, 0) == 8,
		"mg_ the shuffled order preserves the quest-1 course multiset exactly")
	var mg_first := ("0x" + mg_o.substr(0, 2)).hex_to_int()
	check(SaveGame.target_game_next_case() == mg_first
		and str(SaveGame.quests["_Target_Game_Order"]).length() == 158,
		"mg_ peel: 2 hex chars per play, remainder written back (init:50-53)")
	for i in 79:
		SaveGame.target_game_next_case()
	check(str(SaveGame.quests["_Target_Game_Order"]) == "",
		"mg_ 80 plays drain the order")
	check(SaveGame.target_game_next_case() == 0
		and str(SaveGame.quests["_Target_Game_Order"]).length() == 160,
		"mg_ exhausted -> refill from _Reset; THIS play runs the default course (:55-58)")
	SaveGame.quest_num = 2
	SaveGame.quests.clear()
	var mg_o2 := SaveGame.target_game_order()
	var mg_ids2 := {}
	for i in range(0, 160, 2):
		mg_ids2[("0x" + mg_o2.substr(i, 2)).hex_to_int()] = true
	check(mg_ids2.has(13) and mg_ids2.has(3) and mg_ids2.has(7)
		and not mg_ids2.has(2),
		"mg_ quest 2 uses the [4,4,5,5,8,8,8,3,7,13] list (:143)")
	SaveGame.quest_num = 1
	SaveGame.quests.clear()
	# load hydrates the fresh-file defaults
	SaveGame.current_slot = 2
	var ldscene := SaveGame.load_save()
	check(ldscene == "" and Player.xp == 0 and Player.spells_learned == 0
		and Player.atk_level == 1 and Player.lives == 3
		and SaveGame.save_name == "LONK    ",
		"ttl_ slot load: fresh defaults (xp 0, spells 0, lives 3, scene \"\")")
	# eliminate = the empty-card rewrite (file_save(n, true))
	SaveGame.eliminate_slot(2)
	var ecard := SaveGame.read_slot_card(2)
	check(not ecard.created and str(ecard.name) == "        ",
		"ttl_ eliminate rewrites {save_created:0, name 8 spaces}")

	# --- FileSelect cue-flow drive: covered entry -> MAIN at 8, cover off at 9. g is
	# created before FileSelect and steps first, so counter1 is 1 in its first step
	GameInput.held = 0
	GameInput.pressed = 0
	GameInput.pause_pressed = false
	GameInput.jump_pressed = false
	GameInput.attack_pressed = false
	SaveGame.register_slot(1, "LONK    ", 1)
	var fsn := FileSelect.new()
	fsn.build_visuals = false
	fsn.open()
	for i in 8:
		fsn.step(0.0)
	check(fsn.counter1 == 8 and fsn.state == FileSelect.STATE_MAIN and fsn.covered,
		"ttl_ NULL->MAIN at counter1==8, still covered")
	fsn.step(0.0)
	check(not fsn.covered, "ttl_ cover lifts at counter1==9 (CUE_COVER_STOP_0A)")
	check(fsn.main_cursor == 0, "ttl_ entry cursor wraps to the first registered slot")
	# START on slot 1 -> NextLife at counter1==8 with FILE restores
	Player.lives = 1
	Player.hp = 3
	Player.mp = 4
	Player.xp_pending = 77
	GmRandom.reset()
	GmRandom.seed_now()                      # a live LFSR (byte 0 = 165) ...
	GmRandom.tick()                          # ... already cascading
	GmEngineRng.set_seed(777)                # some other engine-stream state
	GameInput.pause_pressed = true
	fsn.tick()
	GameInput.pause_pressed = false
	check(fsn.save_num_selected == 1, "ttl_ START on a slot selects it (file_load'ed)")
	for i in 8:
		fsn.tick()
	check(fsn.nl_active, "ttl_ NextLife entered at counter1==CUE_CHANGE_ROOM")
	# H2: FileSelect_Step.gml:160-165 at the file start -- random_set_seed(_SEED)
	# then RandomOG_started = 0 + every dl_RandomOG byte 0
	var fsr_zero := not GmRandom.started()
	for i in GmRandom.SIZE:
		fsr_zero = fsr_zero and GmRandom.byte(i) == 0
	var fsr_got: Array = []
	for i in 4:
		fsr_got.append(GmEngineRng.irandom(255))
	GmEngineRng.set_seed(0)
	var fsr_want: Array = []
	for i in 4:
		fsr_want.append(GmEngineRng.irandom(255))
	check(fsr_zero, "fsr_ file start zeroes dl_RandomOG and clears RandomOG_started (FileSelect_Step:161-165)")
	check(fsr_got == fsr_want,
		"fsr_ no _Randomize_* of the 16 on -> _SEED 0 -> random_set_seed(0) (FileSelect_Step:95-108, :160)")
	var fsr_set: Dictionary = SaveGame.file_settings.duplicate()
	var fsr_q := SaveGame.quest_num
	var fsr_seeds: Dictionary = fsn.rando.seeds.duplicate()
	fsn.rando.seeds[fsn.rando.seed_key(1, 1)] = 0x1234ABCD
	fsn.rando.seeds[fsn.rando.seed_key(1, 2)] = 0x0BADF00D
	SaveGame.file_settings = {"_Randomize_Palette": 1, "_Randomize_Dungeon_Tileset_": 1}
	var fsr_pal := fsn.file_start_seed()
	SaveGame.file_settings = {"_Randomize_XP": 1}
	SaveGame.quest_num = 2
	var fsr_xp2 := fsn.file_start_seed()
	SaveGame.quest_num = 1
	SaveGame.file_settings = {"_Randomize_Enemy_Spawner": 1}
	var fsr_sp1 := fsn.file_start_seed()
	check(fsr_pal == 0 and fsr_xp2 == 0x0BADF00D and fsr_sp1 == 0x1234ABCD
		and FileSelect.USE_RANDO_SEED_KEYS.size() == 16,
		"fsr_ _SEED = the file's quest seed only under one of the 16 :95 settings (palette/tileset alone -> 0)")
	SaveGame.file_settings = fsr_set
	SaveGame.quest_num = fsr_q
	fsn.rando.seeds = fsr_seeds
	check(Player.lives == 3 and Player.hp == Player.HP_MAX and Player.mp == Player.MP_MAX
		and Player.xp_pending == 0,
		"ttl_ FILE entry: lives=STARTING_LIVES, hp/mp refilled, xpPending 0 (g_Room_Start:510-537)")
	# NextLife cues (pin 8): counter1 starts 2, info 5, Link 6, change 121
	check(FileSelect.NL_COUNTER1_START == 2 and FileSelect.NL_SHOW_INFO_CUE == 5
		and FileSelect.NL_SHOW_LINK_CUE == 6 and FileSelect.NL_ROOM_CHANGE_CUE == 121,
		"ttl_ NextLife cues 2/5/6/121 (NextLifeScreen_Create.gml:13-19)")
	check(fsn.nl_counter1 == FileSelect.NL_COUNTER1_START, "ttl_ NextLife counter1 starts at 2")
	var nlt := 0
	while not fsn.run_ready and nlt < 200:
		fsn.tick()
		nlt += 1
	check(fsn.run_ready and nlt == 119,
		"ttl_ run boots at counter1==121 (%d ticks from 2)" % nlt)
	fsn.free()
	_fsp_checks()
	_opt_checks()
	_rando_page_checks()
	_joke_checks()
	_fsr2_checks()
	_doll_checks()
	_townsfolk_checks()

	# --- rn_ R6a: the FileSelect RANDO editor (task #203; Create_Rando +
	# RandoState*_update + register_file semantics)
	var re := FileSelectRando.new()
	check(not re.rando_on() and int(re.s["_Randomize_Enemy_Difficulty"]) == 1
		and int(re.s["_File_Start_Quest"]) == 1
		and int(re.s["_File_Start_Container_HP"]) == 3,
		"rn_ init_rando_settings defaults: all off, difficulty 1, quest 1, CONT_MIN 3")
	re.s["_Randomize_Item_Locations"] = 1
	check(re.rando_on(), "rn_ the 18-key _RANDO_ON census (register_file:12)")
	re.s["_Item_Location_Hint"] = 1
	re.s["_Randomize_Item_Locations"] = 0
	check(not re.rando_on(), "rn_ hints/handicaps alone do NOT make a file rando")
	# --- the two DEVIATION rows (task #224, user ruling 2026-07-19): GM ships
	# no UI for _Randomize_Scene/_Randomize_Overworld_Biome (its only reads =
	# Rando_randomize_file:51-52; get_rando_settings never writes the keys) —
	# the port adds SHUFFLE SCENES (DUNGEON page) + SHUFFLE OVERWORLD GRAPHICS
	# (OTHER page). Expected values derive from the ruling + the GM censuses.
	check(int(re.s["_Randomize_Scene"]) == 0
		and int(re.s["_Randomize_Overworld_Biome"]) == 0,
		"rn_ #224 deviation keys default OFF (GM val(undefined) = 0)")
	var rn_scene_row := false
	for rn_r in FileSelectRando.DUNGEON_ROWS:
		if str(rn_r[1]) == "tog" and str(rn_r[2]) == "_Randomize_Scene":
			rn_scene_row = true
	check(rn_scene_row, "rn_ #224 SHUFFLE SCENES tog row on the DUNGEON page")
	var rn_biome_row := false
	for rn_r2 in FileSelectRando.OTHER_MAIN_ROWS:
		if str(rn_r2[1]) == "tog" and str(rn_r2[2]) == "_Randomize_Overworld_Biome":
			rn_biome_row = true
	check(rn_biome_row,
		"rn_ #224 SHUFFLE OVERWORLD GRAPHICS tog row on the OTHER page")
	re.s["_Randomize_Scene"] = 1
	re.s["_Randomize_Overworld_Biome"] = 1
	check(not re.rando_on(),
		"rn_ #224 the two stay OUT of the 18-key _RANDO_ON census (GM register_file:12 omits them)")
	var rn_snap_dev := re.get_settings()
	var rn_rg := RandoGen.new()
	rn_rg.apply_settings(rn_snap_dev)
	check(rn_rg.scenes_on == 1 and rn_rg.overworld_biome_on == 1,
		"rn_ #224 editor toggles reach the generator fields (randomize_file:51-52 map)")
	re.s["_Randomize_Scene"] = 0
	re.s["_Randomize_Overworld_Biome"] = 0
	# seed relation (change_rando_seed CASE 1)
	re.change_seed(2, 0x12345678)
	check(re.file_seed(2, 1) == 0x12345678
		and re.file_seed(2, 2) == (0x12345678 ^ 0xFFFFFFFF),
		"rn_ per-file seeds: q2 = q1 ^ $FFFFFFFF (FileSelect_change_rando_seed:6-11)")
	# the zelda-hint ALLKEY skip while key-sanity is on (RandoStateITEM:62-78)
	re.s["_Randomize_Key_Locations"] = 1
	re.s["_Zelda_Hint"] = 1
	var zv := 1
	for zi in 4:
		zv = (zv + 4 + 1) % 4
		if int(re.s["_Randomize_Key_Locations"]) == 0 or zv != 2:
			break
	check(zv == 3, "rn_ zelda-hint cycle skips ALLKEY(2) under key-sanity")
	# settings snapshot: `_File_Start_Items` derives from the item toggles
	re.s["_File_Start_CANDLE"] = 1
	re.s["_File_Start_SWORD"] = 1
	var snap := re.get_settings()
	var cbit := FileSelectRando._item_bit("ItmA0")
	var sbit := FileSelectRando._item_bit("ItmA7")
	check(cbit > 0 and sbit > 0
		and int(snap["_File_Start_Items"]) == (cbit | sbit),
		"rn_ get_rando_settings: _File_Start_Items = the toggled items' bits")
	# register lane (register_file): settings + seeds + handicaps land in
	# the slot, and the generator ran for the start quest
	SaveGame.dir = SaveGame.dir            # (probe sandbox already set)
	re.s["_Randomize_Item_Locations"] = 1
	re.s["_File_Start_Level_Attack"] = 5
	re.s["_File_Start_Dolls"] = 2
	var snap2 := re.get_settings()
	SaveGame.register_slot(2, "RANDO   ", 1, snap2,
		{1: re.file_seed(2, 1), 2: re.file_seed(2, 2)})
	SaveGame.apply_start_handicaps(2, snap2)
	RandoGen.generate_for_slot(2, re.file_seed(2, 1), [1], snap2)
	var rcard := SaveGame.read_slot_card(2)
	check(bool(rcard.rando) and int(rcard.seed) == 0x12345678,
		"rn_ the file card reads RANDO + the q1 seed from the slot")
	check(int(rcard.atk) == 5, "rn_ start-handicap ATTACK level 5 landed")
	var rsc := FileAccess.open(RandoData.sidecar_path(2), FileAccess.READ)
	check(rsc != null and rsc.get_as_text().contains("_Quest01_Rando_Data"),
		"rn_ register generated the slot's quest-1 sidecar (register_file:142-147)")
	rsc = null                       # Windows cannot delete the file while open
	var rd2 := DirAccess.open(SaveGame.dir)
	if rd2 != null:
		rd2.remove("save_2_Rando_Data.txt")
		rd2.remove("save_2_RandoDungeonTilesetData.txt")
		rd2.remove("save_2_Rando_Spoiler.txt")

	# --- rn_ the dm_RandoSeeds lifecycle (#217 audit F1: FileSelect_Create:
	# 257-275 / Room_Start:49-67 hydration + Eliminate_update:30-31 re-roll)
	GameInput.held = 0
	GameInput.pressed = 0
	GameInput.pause_pressed = false
	GameInput.jump_pressed = false
	GameInput.attack_pressed = false
	var fsh := FileSelect.new()
	fsh.build_visuals = false
	fsh.open()
	check(fsh.rando.file_seed(2, 1) == 0x12345678
		and fsh.rando.file_seed(2, 2) == (0x12345678 ^ 0xFFFFFFFF),
		"rn_ open() hydrates a created slot's seeds from the file (Room_Start:56-61)")
	check(fsh.rando.file_seed(3, 2) == fsh.rando.file_seed(3, 1),
		"rn_ created slot w/o saved seeds: q2 defaults to q1's roll, NOT ^$FFFFFFFF (Room_Start:58-61 chained default)")
	fsh.eliminate_cursor = 1                     # slot 2 (the RANDO card)
	GameInput.pause_pressed = true
	fsh._eliminate_update()
	GameInput.pause_pressed = false
	check(not bool(SaveGame.read_slot_card(2).created)
		and fsh.rando.file_seed(2, 1) != 0x12345678
		and fsh.rando.file_seed(2, 2) == (fsh.rando.file_seed(2, 1) ^ 0xFFFFFFFF),
		"rn_ eliminate re-rolls the freed slot's seed fresh, q2 = q1 ^ $FFFFFFFF (Eliminate_update:30-31)")
	var rn_stale := fsh.rando.file_seed(2, 1)
	fsh.open()
	check(fsh.rando.file_seed(2, 1) != rn_stale,
		"rn_ room re-entry re-rolls an UNCREATED slot's seed (Room_Start:63-66)")
	fsh.free()

	# --- rn_ R6b: the hint runtime (recorder + gates + panels' data) -------
	SaveGame.file_settings = {"_Randomize_Item_Locations": 1,
		"_Item_Location_Hint": 1}
	RandoData.overlay = {
		"_Rando_Hint_Count": 2,
		"_Rando_Hint01_Dialogue_Datakey": "01_02_",
		"_Rando_Hint01_Dialogue": "GET CANDLE<IN PARAPA",
		"_Rando_Hint01_Item": "_CANDLE",
		"_Rando_Hint01_02__Hint_Num": 1,
		"_Rando_Hint01_02_": "GET CANDLE<IN PARAPA",
		"_Rando_Hint02_Dialogue_Datakey": "00_0B_",
		"_Rando_Hint02_Dialogue": "THE<FLUTE<IS NEAR",
		"_Rando_Hint02_Item": "_FLUTE",
		"_Rando_Hint00_0B__Hint_Num": 2,
		"_Rando_Hint00_0B_": "THE<FLUTE<IS NEAR",
	}
	RandoData.hints_recorder = {}
	check(RandoData.npc_hints_active() and not RandoData.zelda_hint_active(),
		"rn_ hint lane gates: NPC on (hint+item rando), Zelda off (setting 0)")
	check(RandoData.hint_num_for("01_02_") == 1
		and RandoData.hint_num_for("09_0A_") == 0,
		"rn_ hint_num_for: overlay row -> num, no row -> 0 (NPC_init2:324)")
	RandoData.record_hint_found("01_02_", "GET CANDLE<IN PARAPA")
	check(str(RandoData.hints_recorder.get("_Found_Hint_Num", "")) == "01"
		and str(RandoData.hints_recorder.get("_Hint01_Dialogue", ""))
			== "GET CANDLE IN PARAPA"
		and str(RandoData.hints_recorder.get("_Hint01_Text01", "")) == "GET "
		and str(RandoData.hints_recorder.get("_Hint01_Text02", ""))
			== " IN PARAPA",
		"rn_ recorder first read: num appended, </> -> spaces, Text01/02 "
		+ "split around the item word (update_Dialogue:161-197)")
	RandoData.record_hint_found("01_02_", "GET CANDLE<IN PARAPA")
	check(str(RandoData.hints_recorder.get("_Found_Hint_Num", "")) == "01",
		"rn_ recorder re-read is a no-op (already found)")
	check(RandoData.hint_num_for("01_02_") == 0,
		"rn_ hint_num_for goes 0 once recorded (the '?' dies, NPC_udp_2)")
	var pit := Player.items
	Player.items = 1                       # _CANDLE bit (items.json ItmA0)
	RandoData.refresh_hints_found()
	check(int(RandoData.hints_recorder.get("_Hint01_Item_Found", 0)) != 0
		and int(RandoData.hints_recorder.get("_Hint02_Item_Found", 1)) == 0,
		"rn_ refresh_hints_found: item bit -> found, missing -> 0 "
		+ "(g_Room_Start:1041-1062)")
	var frows := RandoData.found_hint_rows()
	check(frows.size() == 1 and str(frows[0][1]) == "CANDLE"
		and bool(frows[0][3]),
		"rn_ found_hint_rows: [text, CANDLE, text, found] for the hold-B panel")
	Player.items = pit
	# key-sanity routing + the hold-Y totals
	Player.keys_by_dungeon = {}
	Player.keys_acquired_by_dungeon = {}
	Player.current_dungeon = 1
	Player.add_key(6)                      # a rando _KEY06xx credits P6
	Player.add_key()                       # a vanilla key credits the current
	check(Player.key_count(6) == 1 and Player.key_count(1) == 1
		and int(Player.keys_acquired_by_dungeon.get(6, 0)) == 1,
		"rn_ add_key routes the rando key's own dungeon + acquired counters")
	RandoData.overlay["_Dungeon06_Key_Count"] = 3
	check(RandoData.dungeon_key_total(6) == 3,
		"rn_ dungeon_key_total reads the generator's overlay row (hold-Y)")
	Player.keys_by_dungeon = {}
	Player.keys_acquired_by_dungeon = {}
	SaveGame.file_settings = {}
	RandoData.clear()

	# --- get_continue_reen.gml with mod_ContinueFrom = DNGN | TWN1 | TWN2
	check(MenuDirector.continue_exit("_PalcA_C", 1) == "_PalcA_0020"
			and MenuDirector.continue_exit("_PalcB_3", 1) == "_PalcB_0010"
			and MenuDirector.continue_exit("_PalcH_1C", 0) == "_PalcH_0020",
		"ttl_ game over in a palace: its entrance, on the right side in Midoro (rm_data_init_Palc_*.gml)")
	var town_ex := range(1, 10).map(func(n): return MenuDirector.continue_exit("_EastA_1", n))
	check(town_ex == ["_TownA_201", "_TownA_402", "_TownA_801", "_TownA_B01", "_TownA_C03",
			"_TownA_1005", "_TownA_1202", "_WestA_0000", "_TownB_0000"],
		"ttl_ elsewhere: the save house used last, 9 towns, none in Old Kasuto (got %s)" % [town_ex])
	check(MenuDirector.continue_exit("", 0) == "_WestA_0000"
			and MenuDirector.continue_exit("_PalcZ_1", 0) == "_WestA_0000",
		"ttl_ never saved in a town: the North Palace")
	check(MenuDirector.continue_exit("_PalcA_D", 2, "_PalcC_0020") == "_PalcC_0020",
		"ttl_ the randomizer's own entrance wins (get_continue_reen.gml:13)")
	# (d) life lost (not game over) stays death_refresh — the DEAD row re-enters
	# the death room at its entry reen (update_change_room_1a.gml:31-34);
	# structural: DeathScreen._reenter(false) -> main.death_refresh().

	# --- CONT NextLife shows the RESET lives (research Q7: g_Room_Start runs
	# before the screen's first draw; lives reset lives in _enter_nextlife now)
	var dsq := DeathScreen.new()
	Player.lives = 0
	dsq._enter_nextlife(true)
	check(Player.lives == 3, "ttl_ CONT NextLife entry resets lives to 3 (g_Room_Start:532-537)")
	dsq.free()

	# --- GameOver pins (pin 10; GameOverScreen_Create.gml:10 timer $F2,
	# :38-39 xp penalty round(xp*0.25) clamp 0..XP_MAX 9999)
	check(DeathScreen.GO_TIMER == 242, "ttl_ GameOver timer = 242 ($F2)")
	check(DeathScreen.CS_CONT_CUE == 8 and DeathScreen.CS_SAVE_CUE == 72
		and DeathScreen.CS_QUIT_CUE == 32, "ttl_ ContinueSave dwell cues 8/72/32")
	var dsg := DeathScreen.new()
	Player.xp = 1001
	dsg._enter_gameover()
	check(Player.xp == 250, "ttl_ gameover xp = round(xp*0.25) (1001 -> 250)")
	dsg.free()

	# --- options defaults (pin 11) + prefs round-trip
	check(OptionsMenu.snd_vol == 5 and OptionsMenu.mus_vol == 5,
		"ttl_ volume defaults 5/10 (Audio_Create.gml:281-286 Volume_DEFAULT)")
	check(OptionsMenu.background_flash == 2, "ttl_ BackgroundFlash default 2 (p_init.gml:1042)")
	check(OptionsMenu.dlg_speed == 2, "ttl_ dialogue speed default 2 (init_mod_control_props.gml:92)")
	check(OptionsMenu.torch_lighting == 1, "ttl_ torch lighting default AUTO 1 (g_Create.gml:463-464)")
	check(OptionsMenu.hud_state == 2, "ttl_ HUD state default 2 FULL (g_Create.gml:470-472)")
	check(OptionsMenu.quest_timer_show == 0, "ttl_ quest timer default HIDE (g_Create.gml:373)")
	check(BossDirector.screen_shake_enabled, "ttl_ screen shake default ON (g_Create.gml:835)")
	# wiring: apply pushes into the consumers
	OptionsMenu.apply_prefs(null)
	check(Torch.lighting_method == 1 and HUD.hud_state == 2,
		"ttl_ apply_prefs wires Torch.lighting_method + HUD.hud_state")
	check(is_equal_approx(GameAudio.sfx_gain, 0.5), "ttl_ SOUND 5 -> sfx gain 0.5 (vol/10)")
	OptionsMenu.torch_lighting = 0
	OptionsMenu.hud_state = 1
	OptionsMenu.apply_prefs(null)
	check(Torch.lighting_method == 0 and HUD.hud_state == 1, "ttl_ option edits reach the consumers")
	# prefs round-trip (GM UserPreferences.txt model, save_game_pref.gml keys)
	OptionsMenu.background_flash = 4
	OptionsMenu.save_prefs()
	OptionsMenu.background_flash = 2
	OptionsMenu.torch_lighting = 1
	OptionsMenu.hud_state = 2
	OptionsMenu.load_prefs()
	check(OptionsMenu.background_flash == 4 and OptionsMenu.torch_lighting == 0
		and OptionsMenu.hud_state == 1, "ttl_ preferences.json round-trip (GM key names)")
	# restore defaults + clean the pref file + consumers
	OptionsMenu.background_flash = 2
	OptionsMenu.torch_lighting = 1
	OptionsMenu.hud_state = 2
	OptionsMenu.dlg_speed = 2
	OptionsMenu.snd_vol = 5
	OptionsMenu.mus_vol = 5
	BossDirector.screen_shake_enabled = true
	OptionsMenu.apply_prefs(null)
	DirAccess.remove_absolute(OptionsMenu.prefs_path)   # the probe_slots copy only

	# restore the player/save statics the slot tests touched
	Player.hp = sav_snap[0]
	Player.mp = sav_snap[1]
	Player.xp = sav_snap[2]
	Player.items = sav_snap[3]
	Player.spells_learned = sav_snap[4]
	Player.skills = sav_snap[5]
	Player.atk_level = sav_snap[6]
	Player.level_mag = sav_snap[7]
	Player.level_lif = sav_snap[8]
	Player.lives = sav_snap[9]
	Player.death_count = sav_snap[10]
	Player.HP_MAX = sav_snap[11]
	Player.MP_MAX = sav_snap[12]
	Player.palaces_done = sav_snap[13]
	Player.keys_by_dungeon = sav_snap[14]
	SaveGame.save_name = sav_snap[15]
	SaveGame.quest_num = sav_snap[16]
	SaveGame.cont_town = sav_snap[17]
	SaveGame.current_slot = sav_snap[18]
	Player.xp_pending = sav_snap[19]
	Player.xp_next = sav_snap[20]
	# stay in the user://probe_slots/ sandbox for the rest of the probe: the
	# "user://" restore that used to sit here made the ge_ quest-clock block
	# below save a REAL save_3.json every run (#217 audit F3, task #220).
	Player.recompute_xp_next_on_load()

	# ============================================================================
	# Batch 2 AUDIO (b2_): jingle stop/restart routing, town intro re-arming,
	# spell-cast chord (combo 16), fire-crackle dialogue hold. Every literal is
	# GML-cited (RESEARCH_AUDIO.md §1.3/§1.5/§1.7/§5.4).
	# ============================================================================
	print("== B2 AUDIO: jingle routing + intro arming + combo 16 + fire hold ==")
	# --- jingle = mus_* file = GM music group 1 (sound_is_audio_group(x,1),
	#     aud_play_sound.gml:25; Audio_Create.gml:19-20 "_AudioGroup_mus"->1) ---
	for jname in ["_GetItem01", "_GetItem02", "_LevelUp", "_SaveGame",
			"_GetSpell", "_Fanfare", "_PlaceCrystal", "_GameClear"]:
		check(GameAudio.is_jingle(jname), "b2_ %s is a music-group jingle (mus_*)" % jname)
	for sname in ["_Stab", "_Cast_Spell", "_StrikeEnemy", "_Boomerang",
			"_HitShield", "_PC_Death", "_Secret"]:
		check(not GameAudio.is_jingle(sname), "b2_ %s is SFX (snd_*), not a jingle" % sname)
	# --- routing: a jingle hands off to jingle_cb (Main.play_jingle = stop music,
	#     play, restart body); an SFX stays on the pool (aud_play_sound.gml:31-49) ---
	var b2_routed: Array = []
	GameAudio.jingle_cb = func(t): b2_routed.append(t)
	GameAudio.play("_GetItem01", get_root())
	check(b2_routed == ["_GetItem01"], "b2_ play(jingle) routes to the stop/restart path")
	GameAudio.play("_Stab", get_root())
	check(b2_routed == ["_GetItem01"], "b2_ play(SFX) stays on the pool (no music stop)")
	GameAudio.jingle_cb = Callable()          # restore (no Main hosts jingles here)
	# --- which intros a room start makes ready again (Audio_Room_Start.gml:173-304) ---
	var MainScriptA := load("res://scripts/main.gd")
	var all := ["_Overworld_Standard", "_Overworld_DeathMountain", "_Overworld_MazeIsland",
		"_Overworld_Dragmire", "_Rauru", "_Bulblin", "_Dungeon1", "_Dungeon8", "_House01", "_Boss01",
		"_FileSelect", "_ContinueSave", "_Title"]
	var left := func(theme: String, area: String, town: bool, palace: bool) -> Array:
		var spent := {}
		for t in all:
			spent[t] = true
		MainScriptA._rearm_intros(spent, theme, area, town, palace)
		return spent.keys()
	# :222-233 towns and :234-244 palaces while Link is in one; :290-294 _House01 while it plays
	check(left.call("_House01", "RAURU", true, false) == ["_Overworld_Standard", "_Overworld_MazeIsland",
		"_Overworld_Dragmire", "_Rauru", "_Bulblin", "_House01", "_FileSelect", "_ContinueSave", "_Title"],
		"b2_ a house: the town's intro stays spent, the palaces' are ready")
	check(left.call("_Rauru", "RAURU", true, false).has("_Rauru"), "b2_ back in the street it stays spent")
	check(left.call("_Dungeon1", "", false, true) == ["_Overworld_Standard", "_Overworld_MazeIsland",
		"_Overworld_Dragmire", "_Dungeon1", "_Dungeon8", "_FileSelect", "_ContinueSave", "_Title"],
		"b2_ a palace: its intro stays spent, the towns' are ready")
	# :197-220 one else-if: outside DEATH MOUNTAIN its own theme, inside it MAZE ISLAND's
	check(left.call("_Overworld_Standard", "", false, false) == ["_Overworld_Standard",
		"_Overworld_MazeIsland", "_Overworld_Dragmire", "_FileSelect", "_ContinueSave", "_Title"],
		"b2_ the overworld: _Overworld_Standard stays spent")
	check(left.call("_Overworld_DeathMountain", "DEATH MOUNTAIN", false, false) == ["_Overworld_Standard",
		"_Overworld_DeathMountain", "_Overworld_Dragmire", "_FileSelect", "_ContinueSave", "_Title"],
		"b2_ in Death Mountain only Maze Island's comes back")
	check(left.call("_ContinueSave", "", false, false) == ["_FileSelect", "_Title"]
		and left.call("_FileSelect", "", false, false) == ["_ContinueSave", "_Title"],
		"b2_ file select and CONTINUE/SAVE make every overworld intro ready (:187-195)")
	check(left.call("", "", true, true) == ["_Overworld_Standard", "_Overworld_MazeIsland",
		"_Overworld_Dragmire", "_Rauru", "_Bulblin", "_Dungeon1", "_Dungeon8", "_FileSelect",
		"_ContinueSave", "_Title"], "b2_ the death screen leaves towns and palaces spent (:221-244)")
	# --- spell-cast chord: combo 16 (cast_spell.gml:73, THUNDER bit 128) layers raw
	#     snd_Boomerang_1a (id 45) + snd_Strike_Enemy_1a (id 42) over _Cast_Spell ---
	check(GameAudio.resolve_stream("_Boomerang") != null
		and GameAudio.resolve_stream("_StrikeEnemy") != null,
		"b2_ combo-16 components _Boomerang (id45) + _StrikeEnemy (id42) resolve")
	check(not GameAudio.is_jingle("_Boomerang") and not GameAudio.is_jingle("_StrikeEnemy"),
		"b2_ combo-16 components are SFX (overlay _Cast_Spell, don't stop music)")


	# --- W8 GameEnd UI surface (plan: notes/unported_mechanics/
	# W8_GAMEEND_PLAN.md §7). Literals from the GML, cited per check.
	print("")
	print("== W8: GameEnd UI rows (dialogue / music / art / quest clock) ==")
	var ge_f := FileAccess.open("res://data/dialogue.json", FileAccess.READ)
	var ge_dlg: Dictionary = {}
	if ge_f != null:
		ge_dlg = JSON.parse_string(ge_f.get_as_text())
	check(ge_dlg.has("0Z_00_")
		and str(ge_dlg["0Z_00_"].get("A", "")) == "YOU SAVED<HYRULE AND<YOU ARE A<REAL HERO!"
		and str(ge_dlg["0Z_00_"].get("A_skip", "")) == "NONE",
		"ge_ Zelda's ending line 0Z_00_ A verbatim + skip NONE (data_dialogue; Zelda_init2:27-28)")
	ge_f = FileAccess.open("res://data/music.json", FileAccess.READ)
	var ge_mus: Dictionary = {}
	if ge_f != null:
		ge_mus = JSON.parse_string(ge_f.get_as_text())
	var ge_cred: Dictionary = ge_mus.get("themes", {}).get("_Credits", {})
	check(str(ge_cred.get("file", "")) == "mus_End_Credits_1a.ogg"
		and ge_cred.get("intro") == null,
		"ge_ _Credits theme row: sound 36 mus_End_Credits_1a, no intro -> loops (Audio_Create.gml:2502-2504)")
	check(ResourceLoader.exists("res://assets/music/mus_End_Credits_1a.ogg"),
		"ge_ the credits ogg shipped into assets/music (extract_music CODE_TRIGGERED)")
	check(str(ge_mus.get("rooms", {}).get("_WestA_3B", "")) == "_WakeZelda",
		"ge_ _WestA_3B room music = _WakeZelda (rm_data_init_West_A.gml:1195)")
	var ge_th: Dictionary = {}
	ge_f = FileAccess.open("res://data/audio_themes.json", FileAccess.READ)
	if ge_f != null:
		ge_th = JSON.parse_string(ge_f.get_as_text())
	check(str(ge_th.get("_GameClear", {}).get("file", "")) == "mus_Victory_Fanfare_1a.ogg",
		"ge_ _GameClear jingle = sound 27 mus_Victory_Fanfare_1a (Audio_Create.gml:2380-2382)")
	check(ge_th.has("_FairyFly") and ge_th.has("_CursorSpellMenu"),
		"ge_ the type-out warble + StatRestore chime themes registered (aud_play_fairy1 / update_stat_restore)")
	for ge_p in ["res://assets/enemies/spr_Zelda_Asleep_1a_0.png",
			"res://assets/enemies/spr_Zelda_Awake_1a_0.png",
			"res://assets/enemies/spr_Zelda_Talk_1a_0.png",
			"res://assets/enemies/spr_Zelda_Pose_3a_0.png",
			"res://assets/enemies/spr_Triforce_Keeper_1a_0.png",
			"res://assets/enemies/spr_Triforce_Keeper_1b_0.png",
			"res://assets/items/spr_Triforce_1a_0.png"]:
		check(ResourceLoader.exists(ge_p), "ge_ art shipped: " + ge_p)


	# --- Phase D: AUDIO SETS (notes/OPTIONS_PARITY_PLAN.md §Phase D). Every
	# literal cited from Audio_Create.gml / get_audio_theme_track.gml.
	print("")
	print("== Phase D: audio sets (registry / resolve / random-custom) ==")
	var au_prev_set := AudioSets.current
	var au_prev_q := AudioSets.qualified
	AudioSets.current = "_Default"
	AudioSets.qualified = {}
	var au_sets := AudioSets.sets()
	check(au_sets.size() == 13
		and str(au_sets[0].key) == "_Default" and str(au_sets[0].name) == "ZELDA II (NES)"
		and str(au_sets[1].key) == "_Zelda2_FDS" and str(au_sets[1].name) == "ZELDA II (FDS)"
		and str(au_sets[3].key) == "_Zelda1"
		and str(au_sets[10].key) == "_Wyng"
		and str(au_sets[11].key) == "_Random1" and str(au_sets[11].name) == "RANDOM"
		and str(au_sets[12].key) == "_RandomCustom" and str(au_sets[12].name) == "RANDOM-CUSTOM",
		"aud_ dl_AUDIO_SETS: 11 sets + RANDOM + RANDOM-CUSTOM in Create order (Audio_Create.gml:24-129)")
	check(str(AudioSets.entry_fixed("_Overworld_Standard", "_Zelda1").get("file", ""))
		== "mus_Z1_Overworld_Body.ogg",
		"aud_ dm[theme+set] resolve: _Overworld_Standard on _Zelda1 (Audio_Create _set_ZELDA1 row)")
	check(str(AudioSets.entry_fixed("_Battle1", "_Zelda1").get("file", ""))
		== "mus_Battle_Main_1a.ogg",
		"aud_ _Default fallback: _Battle1 has no _Zelda1 row -> sound 22 (get_audio_theme_track.gml:9-10)")
	AudioSets.cycle(-1)
	check(AudioSets.current == "_RandomCustom",
		"aud_ cycle wraps _Default -1 -> _RandomCustom (Main_update:180-185)")
	AudioSets.cycle(1)
	check(AudioSets.current == "_Default", "aud_ cycle wraps back to _Default")
	# exception01 gate (Audio_Room_Start.gml:45-51)
	AudioSets.current = "_Wyng"
	check(AudioSets.exc01_active(""), "aud_ exc01: _Wyng set is flagged (Create:114-115)")
	AudioSets.current = "_Zelda2_FDS"
	check(not AudioSets.exc01_active(""), "aud_ exc01: FDS set is NOT flagged")
	AudioSets.current = "_Random1"
	check(AudioSets.exc01_active("mus_Wyng1_Overworld01.wav"),
		"aud_ exc01 on RANDOM: the PREVIOUS body asset's flag decides (dl1 list; Room_Start:47)")
	var au_mus: Dictionary = {}
	var au_mf := FileAccess.open("res://data/music.json", FileAccess.READ)
	if au_mf != null:
		au_mus = JSON.parse_string(au_mf.get_as_text())
	check("_DthMt_00" in au_mus.get("exception_rooms", []),
		"aud_ exc01 room flag extracted (rm_data_init_DthMt_A.gml:4 _SceneMusicThemeException01)")
	# exception02 + loop windows
	check(AudioSets.exc02_theme("_LevelUp") and AudioSets.exc02_theme("_Encounter_Enter")
		and not AudioSets.exc02_theme("_Boss01"),
		"aud_ exc02 themes = the 6 jingles + encounter pair (Create:413/2548-2798)")
	var au_w := AudioSets.loop_window("mus_Wyng1_Overworld01.wav")
	check(au_w.size() == 2 and is_equal_approx(float(au_w[0]), 11.319)
		and is_equal_approx(float(au_w[1]), 77.617),
		"aud_ Wyng OW loop window = intro 11.319 + body 77.617 (Audio_Create.gml:4023-4028)")
	check(AudioSets.loops_off("mus_Wyng1_Credits.ogg"),
		"aud_ mus_Wyng1_Credits _Loop 0 override (Audio_Create.gml:2873)")
	# unique-vs-track index spaces (add_sound_data.gml:130-156 dedupe)
	check(AudioSets.music_tracks("_SaveGame").size()
		== AudioSets.unique_music("_SaveGame").size() + 1,
		"aud_ _SaveGame registers one duplicate music track (SteelCrescent2 reuse) -> unique = tracks-1")
	# random-custom Qualified gates (get_audio_theme_track_random.gml)
	AudioSets.current = "_RandomCustom"
	AudioSets.qualified_reset()
	check(int(AudioSets.qualified.get("_Overworld_Standard1", 0)) == 1,
		"aud_ Qualified default = 1 for every unique music track (Audio_Create:2880-2889)")
	for au_i in AudioSets.unique_music("_Battle1").size():
		AudioSets.qualified["_Battle1%X" % (au_i + 1)] = 0
	check(str(AudioSets.entry_random("_Battle1").get("file", "")) == "mus_Battle_Main_1a.ogg",
		"aud_ RandomCustom w/ empty pool falls back to the theme _Default (random.gml:_track init)")
	AudioSets.qualified["_Battle11"] = 1
	var au_only: Dictionary = AudioSets.unique_music("_Battle1")[0]
	check(str(AudioSets.entry_random("_Battle1").get("file", "")) == str(au_only.file),
		"aud_ RandomCustom pool = the Qualified unique music tracks only")
	# GameAudio SFX resolve rides the same registry (get_audio_theme_track).
	# NOTE: snd_ZeldaII_FDS_PCDamage is NOT in the shipped build — GM's
	# asset_get_index gate (Create:150) fails and FDS PC damage falls back to
	# Default; the FDS set ships music only (17 mus_ files, 0 snd_).
	AudioSets.current = "_Zelda2_FDS"
	check(str(GameAudio.theme_entry("_PC_Damage").get("file", "")) == "snd_Grunt_PC_1a.wav",
		"aud_ SFX on FDS: _PC_Damage falls back to Default (asset gate fails, Create:150-154)")
	AudioSets.current = "_Nikos8BitStereo"
	check(str(GameAudio.theme_entry("_PC_Damage").get("file", ""))
		.begins_with("snd_NikoTengoku_PCGrunt"),
		"aud_ SFX theme resolve: _PC_Damage on Niko = snd_NikoTengoku_PCGrunt vol 0.58 (Create:155-159)")
	check(is_equal_approx(float(GameAudio.theme_entry("_PC_Damage").get("vol", 0.0)), 0.58),
		"aud_ alt-row volume carried (_VOL_NIKO = 0.58, Audio_Create.gml:7)")
	AudioSets.current = "_Default"
	check(str(GameAudio.theme_entry("_PC_Damage").get("file", "")) == "snd_Grunt_PC_1a.wav",
		"aud_ SFX Default path unchanged (audio_themes.json row)")
	AudioSets.current = au_prev_set
	AudioSets.qualified = au_prev_q


	# --- Magical Key House reveal (cutscene_build_house_1, ENIGMA_SPELL_PLAN §9)
	print("")
	print("== Magical Key House cutscene (GM literals) ==")
	var MK := load("res://scripts/main.gd") as GDScript
	check(str(MK.MKH_SCENE) == "TownA_027" and str(MK.MKH_EXIT) == "_TownA_1400"
		and int(MK.MKH_CLM) == 21 and int(MK.MKH_ROWS) == 16,
		"mkh_ room/exit/CLM/rows literals (rm_data_init_Town_A.gml:589-595; g_Create.gml:1923)")
	# grid decode (g_Create.gml:1914-1923): roof / door row / wall course
	check(MK.MKH_ROW0 == [0, 0, 0xBE, 0xBF, 0xBE, 0xBF, 0xBE, 0xBF, 0, 0]
		and MK.MKH_ROW1 == [0, 0xBE, 0xBF, 0xBE, 0xDC, 0xDD, 0xBF, 0xBE, 0xBF, 0]
		and MK.MKH_BODY == [0xBE, 0xBF, 0xBE, 0xBF, 0xF3, 0xF3, 0xBE, 0xBF, 0xBE, 0xBF]
		and MK.MKH_BODY.size() == 10,
		"mkh_ MKH_TSRC_DATA decode: roof/door/wall rows (ts7 BE-BF/DC-DD + ts35 F3)")
	check(str(MK.MKH_TS1) == "ts_Man_made_1a_WRB" and str(MK.MKH_TS2) == "ts_SolidColors01_8x8",
		"mkh_ tileset ids 7/35 -> names (backgrounds.json; dl_tileset round-trip = identity)")
	# the door exit is authored open:0 with the GM goto (spawns.json ground truth)
	var mk_sp: Dictionary = {}
	var mk_f := FileAccess.open("res://data/spawns.json", FileAccess.READ)
	if mk_f != null:
		mk_sp = JSON.parse_string(mk_f.get_as_text())
	var mk_ex: Array = mk_sp.get("rooms", {}).get("_TownA_14", {}).get("exits", [])
	var mk_door: Dictionary = {}
	for mx in mk_ex:
		if str(mx.get("name", "")) == "_TownA_1400":
			mk_door = mx
	check(int(mk_door.get("open", 1)) == 0 and str(mk_door.get("goto", "")) == "_TownA_6A20",
		"mkh_ door _TownA_1400 authored open:0 -> _TownA_6A20 (Town_A.gml:592)")
	# build cadence: SPEED=bit1st(4)=2 -> step per 4 frames; done at ctr 68
	check((17 << 2) == 68 and ((68 >> 2) - 1) == 16,
		"mkh_ cadence: TIMING &3, completion ctr 68 -> BUILD_ROWS 16 (build_house_1:6-21,67)")

	# --- TownA NPC palette set (p_Room_Start.gml:135-137 loads PAL_NPC_SET1
	# into the mob slots; p_init.gml:776-786 — flesh C_RED1 W, violet BLU)
	print("")
	print("== TownA mob palette = PAL_NPC_SET1 ==")
	var tp_cfg: Dictionary = Palette._config()
	var tp_town: Dictionary = tp_cfg.get("mob_town", {})
	check(tp_town.get("RED", [])[0] == "#FCBCB0" and tp_town.get("BLU", [])[0] == "#FCBCB0"
		and tp_town.get("PUR", [])[0] == "#FCBCB0",
		"npc_ flesh W-slot (C_RED1 #FCBCB0) on RED/BLU/PUR (PAL_NPC_*1, p_init:777-781)")
	check(tp_town.get("BLU", [])[1] == "#2038EC",
		"npc_ town BLU = full violet C_VLT3 (PAL_NPC_BLU1) vs the field cyan")
	check(tp_town.get("ORG", []) == tp_cfg.get("mob_field", {}).get("ORG", [null]),
		"npc_ town ORG = PAL_MOB_ORG1 unchanged (p_init:776)")
	# apply_mob_palette routes TownA scenes to the town set
	var tp_prev := GameObj.area_prefix
	GameObj.area_prefix = "TownA"
	GameObj._mob_mats.clear()
	var tp_go := GameObj.new()
	tp_go.apply_mob_palette("BLU")
	check(GameObj._mob_mats.has("BLU_t"), "npc_ TownA routes to the mob_town material (key BLU_t)")
	GameObj.area_prefix = "EastA"
	tp_go.apply_mob_palette("BLU")
	check(GameObj._mob_mats.has("BLU_f"), "npc_ field scenes keep mob_field (key BLU_f)")
	tp_go.free()
	GameObj.area_prefix = tp_prev
	# credits text colors (p_init.gml BGR -> RGB; init:54-80 face slots)
	check(CutsceneGameEnd1B.TITL_LADDER[0] == Color("#A80010")
		and CutsceneGameEnd1B.TITL_LADDER[3] == Color("#FCFCFC")
		and CutsceneGameEnd1B.NAME_LADDER[1] == Color("#2038EC")
		and CutsceneGameEnd1B.NAME_LADDER[2] == Color("#5C94FC"),
		"ge_ credit ladders: title PNK4->WHT1, names BLU4/VLT3/VLT2->WHT1 (p_init.gml:49-83)")
	check(CutsceneGameEnd1B.CREDITS_CLM1 == 59 and CutsceneGameEnd1B.CREDITS_CLM2 == 56,
		"ge_ credit columns CLM1 (viewXC>>3)-5 = 59 / CLM2 = 56 (init:86-88)")
	check(CutsceneGameEnd1B.CURTAIN_TSRC == [108, 122, 124, 126, 110],
		"ge_ curtain tsrc list [108,122,124,126,110] on TS 7 (init:35-45)")
	# --- C3.1: 3-SLOT text palettes. Each spr_Font1 glyph is 2 index colours --
	# WHITE = base slot 0 (W) = BODY, BLUE = base slot 2 (B) = DROP-SHADOW. The
	# credits write a 3-colour string per PI (GameEnd_1B_update:306-407), so BOTH
	# slots ladder. Shadow ladders = slot 2 of CREDITS_TITL_PAL1-4 / NAME_PAL1-4
	# (init:70-79): TITL blue PNK4,PNK4,PNK4,PNK3; NAME blue BLU4,BLU4,BLU4,VLT3.
	check(CutsceneGameEnd1B.TITL_SHADOW == [Color("#A80010"), Color("#A80010"), Color("#A80010"), Color("#E40058")],
		"ge_ title SHADOW ladder = PNK4/PNK4/PNK4/PNK3 (slot 2 of CREDITS_TITL_PAL1-4)")
	check(CutsceneGameEnd1B.NAME_SHADOW == [Color("#0000A8"), Color("#0000A8"), Color("#0000A8"), Color("#2038EC")],
		"ge_ names SHADOW ladder = BLU4/BLU4/BLU4/VLT3 (slot 2 of CREDITS_NAME_PAL1-4)")
	check(CutsceneGameEnd1B.STAF_SHADOW == Color("#747474")
		and CutsceneGameEnd1B.GUI_SHADOW == Color("#2038EC"),
		"ge_ header shadow = GRY3 (STAF_PAL1 slot2, init:67); default-GUI shadow = VLT3 (build_pal(WHT1,RED3,VLT3), p_init:747)")
	# the draw derives shadow from the body's ladder index (each body colour is
	# unique): the full-bright glyph = WHT1 body over PNK3 (title) / VLT3 (names).
	check(CutsceneGameEnd1B.TITL_SHADOW[CutsceneGameEnd1B.TITL_LADDER.find(Color("#FCFCFC"))] == Color("#E40058")
		and CutsceneGameEnd1B.NAME_SHADOW[CutsceneGameEnd1B.NAME_LADDER.find(Color("#FCFCFC"))] == Color("#2038EC"),
		"ge_ PAL4 (full bright): WHT1 body over PNK3(title)/VLT3(names) shadow")
	# UIFont.draw_2slot mechanism: the shadow atlas loads + slices to 8x8, and
	# 'A' (charset 27) carries the 21 blue drop-shadow pixels (extract_font_shadow
	# .py measured vs spr_Font1_27: 30 white body + 21 blue shadow).
	var sh_a := UIFont._shadow_glyph(27)
	check(sh_a != null and sh_a.get_width() == 8 and sh_a.get_height() == 8,
		"ge_ shadow atlas slices to 8x8 glyphs (spr_Font1_shadow.png)")
	if sh_a != null:
		var sh_img := sh_a.get_image()
		var sh_cnt := 0
		for sy in 8:
			for sx in 8:
				if sh_img.get_pixel(sx, sy).a > 0.0:
					sh_cnt += 1
		check(sh_cnt == 21, "ge_ 'A' drop-shadow = 21 blue pixels (spr_Font1_27, extract_font_shadow.py)")
	# game-wide GUI drop-shadow (session 30): draw() lays the VLT3 slot under
	# every 8x8 glyph (GM PI_GUI1 = build_pal(WHT1,RED3,VLT3), p_init.gml:747).
	check(UIFont.shadow_enabled, "shd_ GUI drop-shadow on by default (game-wide)")
	check(UIFont.GUI_SHADOW == Color("#2038EC"), "shd_ default shadow = VLT3 #2038EC (PI_GUI1 slot2)")
	# every drawable charset glyph has a shadow slice available for draw()
	var shd_all := true
	for shd_i in range(1, UIFont.CHARSET.length()):
		if UIFont._shadow_glyph(shd_i) == null:
			shd_all = false
			break
	check(shd_all, "shd_ all 8x8 glyphs carry a shadow slice (spr_Font1_shadow.png, 53 glyphs)")
	# --- DEV TOOLS page 1:1 + OTHER-row mods (session 31) --------------------
	var dtm := OptionsMenu.new()
	dtm.page = OptionsMenu.Page.DEV_TOOLS
	var dtr: Array = dtm._rows()
	check(dtr.size() == 21, "dt_ the 19 rows of OptionsMenu_Create:215-280 and the port's own two; got %d" % dtr.size())
	check(str(dtr[0].label) == "DEV TOOLS STATE" and str(dtr[20].id) == "back",
		"dt_ row 0 = DEV TOOLS STATE, last row = BACK")
	check(not bool(dtr[8].get("avail", true)) and bool(dtr[15].get("avail", true))
		and not bool(dtr[18].get("avail", true)),
		"dt_ SPRITE OUTLINES / PALETTE EDITOR dim; FASTER MOVEMENT live (R6)")
	var dt_yb := 20
	for r in dtr:
		dt_yb += dtm._row_space(r) + 6
	check(dt_yb <= (OptionsMenu.MAIN_ROWS - 6) * 8, "dt_ all rows end above the text box at 216 (got %d)" % dt_yb)
	DevFlags.skip_encounters = false
	DevFlags.state = false
	DevFlags.dev_launch = false
	check(str(dtr[16].label) == "SKIP RANDOM ENCOUNTERS" and str(dtr[16].value) == "OFF"
			and dtr[16].get("avail", true), "dt_ row 16 = SKIP RANDOM ENCOUNTERS, off")
	dtm._adjust(dtr[16], 1)
	check(DevFlags.skip_encounters and str(dtm._rows()[16].value) == "ON" and not DevFlags.no_encounters(),
		"dt_ SKIP RANDOM ENCOUNTERS switches on but waits for DEV TOOLS STATE")
	DevFlags.state = true
	check(DevFlags.no_encounters(), "dt_ with DEV TOOLS STATE on it works")
	OptionsMenu.save_prefs()                   # the probe_slots copy
	DevFlags.skip_encounters = false
	OptionsMenu.load_prefs()
	check(DevFlags.skip_encounters, "dt_ SKIP RANDOM ENCOUNTERS is kept in the preferences")
	DevFlags.self_healing = false
	check(str(dtr[17].label) == "SELF-HEALING" and str(dtr[17].value) == "OFF" and not DevFlags.heals(),
		"dt_ row 17 = SELF-HEALING, off")
	dtm._adjust(dtr[17], 1)
	check(str(dtm._rows()[17].value) == "ON" and DevFlags.heals(), "dt_ SELF-HEALING switches on")
	OptionsMenu.save_prefs()
	DevFlags.self_healing = false
	OptionsMenu.load_prefs()
	check(DevFlags.self_healing, "dt_ SELF-HEALING is kept in the preferences")
	DevFlags.state = false
	DevFlags.dev_launch = true
	dtm._adjust({"id": "dt_state"}, 1)
	check(DevFlags.state and DevFlags.keys_on(), "dt_ DEV TOOLS STATE on = the debug keys work")
	dtm._adjust({"id": "dt_state"}, 1)
	check(not DevFlags.state and not DevFlags.keys_on(),
		"dt_ DEV TOOLS STATE off = no debug keys, whatever the launch")
	check(not DevFlags.launch_has_keys([]) and not DevFlags.launch_has_keys(["--title"])
			and not DevFlags.launch_has_keys(["--hitboxes"])
			and DevFlags.launch_has_keys(["--scene=TownA_002", "--play"])
			and DevFlags.launch_has_keys(["--debugkeys"]),
		"dt_ a normal start has no debug keys; a room launch or --debugkeys has them")
	DevFlags.hitboxes = false
	dtm._adjust({"id": "dt_hb"}, 1)
	check(DevFlags.hitboxes, "dt_ HITBOXES row toggles can_draw_hb")
	DevFlags.map_show_all = true
	DevFlags.set_all_default()
	check(not DevFlags.hitboxes and not DevFlags.map_show_all and not DevFlags.state
			and not DevFlags.skip_encounters and not DevFlags.self_healing,
		"dt_ SET ALL TO DEFAULT zeroes every flag (DevTools_update case 1)")
	dtm.page = OptionsMenu.Page.OTHER
	var otr: Array = dtm._rows()
	var ot_ids := []
	for r in otr:
		ot_ids.append(str(r.id))
	check(ot_ids.has("blackbgr") and ot_ids.has("frenzy") and ot_ids.has("dbljump"),
		"ot_ OTHER page carries BLACK BGR / STAB FRENZY / DOUBLE JUMP rows")
	check(ot_ids.find("blackbgr") == ot_ids.find("shake") + 1,
		"ot_ BLACK BGR follows SCREEN SHAKE (GM Create order)")
	var bb0: bool = OptionsMenu.black_bgr
	dtm._adjust({"id": "blackbgr"}, 1)
	check(OptionsMenu.black_bgr != bb0, "ot_ BLACK BGR row toggles the flag")
	OptionsMenu.black_bgr = bb0
	dtm.free()
	# custom skin folder: dir path + scan ran, registry intact (>= the 44 sheets)
	var cs_n := PCSkins.count()
	check(cs_n >= 44, "cs_ registry >= 44 built-ins after the custom scan (%d)" % cs_n)
	check(PCSkins._custom_dir().ends_with("custom_playercharacter_graphics"),
		"cs_ custom dir = custom_playercharacter_graphics (PC_init:118)")
	check(PCSkins._custom_scanned, "cs_ the scan latched (registry load runs it once)")
	# --- GAME FONT (session 31b): dl_game_font = [649, 655..661] = 8 fonts ---
	check(UIFont.game_font == 0 and UIFont.GAME_FONT_COUNT == 8,
		"gf_ default font 0 of 8 (g_Create:323-326)")
	UIFont.game_font = 1                                  # spr_Font4
	var gf_b := UIFont._glyph(27)
	var gf_s := UIFont._shadow_glyph(27)
	check(gf_b != null and gf_b.get_width() == 8 and gf_b.get_height() == 8,
		"gf_ alt font serves 8x8 glyphs (font1_body sheet)")
	var gf_cnt := [0, 0]
	for gf_pair in [[gf_b, 0], [gf_s, 1]]:
		var im: Image = (gf_pair[0] as Texture2D).get_image()
		for gy in 8:
			for gx in 8:
				if im.get_pixel(gx, gy).a > 0.0:
					gf_cnt[gf_pair[1]] += 1
	check(gf_cnt[0] == 23 and gf_cnt[1] == 20,
		"gf_ spr_Font4 'A' = 23 body + 20 shadow px (extract_game_fonts, matches the source sprite)")
	UIFont.game_font = 0
	check(UIFont._glyph(27) != gf_b, "gf_ font 0 back on the shipped atlas")
	# the OTHER row wrap-cycles 0..7 (Other_update:64-74)
	var gfm := OptionsMenu.new()
	gfm._adjust({"id": "gamefont"}, 1)
	check(UIFont.game_font == 1, "gf_ GAME FONT row cycles +1")
	UIFont.game_font = 7
	gfm._adjust({"id": "gamefont"}, 1)
	check(UIFont.game_font == 0, "gf_ GAME FONT wraps 7 -> 0 (% game_font_COUNT)")
	gfm.free()
	# the quest clock save round-trip (`_Quest01_Duration`, file_save.gml:63)
	var ge_slot := SaveGame.current_slot
	SaveGame.current_slot = 3
	var ge_qd := SaveGame.quest_duration
	SaveGame.quest_duration = 123456789
	SaveGame.save("TownA_000")
	SaveGame.quest_duration = 0
	SaveGame.load_save()
	check(SaveGame.quest_duration == 123456789,
		"ge_ quest clock persists through save/load (file_save.gml:63 / file_load.gml:23)")
	SaveGame.quest_duration = ge_qd
	SaveGame.current_slot = ge_slot
	DirAccess.remove_absolute(SaveGame.dir + "save_3.json")   # sandbox tidy (#220)

	# ==================== GEE: retro-shader pipeline + menu ====================
	print("== GEE: GraphicsEffectsEditor pipeline + menu (GEE_SHADER_PAGE_PLAN) ==")
	# shipped defaults (g_Create.gml:223-226 + GraphicsEffectsEditor_Create.gml)
	check(GeeEffects.enabled == false and GeeEffects.scale == 2,
		"gee_ master ships OFF, DETAIL 2 (g_Create:223-226)")
	check(is_equal_approx(float(GeeEffects.PARAM_DEFAULTS["_SaturationA"]), -0.075)
			and is_equal_approx(float(GeeEffects.PARAM_DEFAULTS["_BrightnessA"]), 0.05)
			and is_equal_approx(float(GeeEffects.PARAM_DEFAULTS["_ScanlinesA"]), 0.5)
			and is_equal_approx(float(GeeEffects.PARAM_DEFAULTS["_BlurA"]), 0.85),
		"gee_ amounts: sat -0.075 / bright 0.05 / scan 0.5 / blur 0.85 (GEE_Create:151-514)")
	check(is_equal_approx(float(GeeEffects.PARAM_DEFAULTS["_BloomA"]), 0.1655)
			and is_equal_approx(float(GeeEffects.PARAM_DEFAULTS["_BloomE"]), 0.44)
			and is_equal_approx(float(GeeEffects.PARAM_DEFAULTS["_BloomF"]), 0.51)
			and is_equal_approx(float(GeeEffects.PARAM_DEFAULTS["_BloomG"]), 0.16),
		"gee_ bloom A/E/F/G = 0.1655/0.44/0.51/0.16 (GEE_Create:365-443)")
	check(GeeEffects.PARAM_ORDER.size() == 16
			and GeeEffects.PARAM_ORDER[0] == "_Brightness_State"
			and GeeEffects.PARAM_ORDER[15] == "_BlurA",
		"gee_ 16 nested pref keys in the GM save order (save_game_pref.gml:45-60)")
	# shader-source literals (verbatim GLSL contracts)
	check("x = -4; x <= 3" in GeeEffects.SRC_BLOOM and "y = -3; y <= 2" in GeeEffects.SRC_BLOOM
			and "s * s * u_b" in GeeEffects.SRC_BLOOM and "base.r < u_e" in GeeEffects.SRC_BLOOM,
		"gee_ bloom = 48-tap gather + component-square + RED-channel threshold (shd_Bloom01)")
	check("b /= 9.0" in GeeEffects.SRC_BLUR and "mix(c, b, u_alpha)" in GeeEffects.SRC_BLUR,
		"gee_ blur = 9-tap box / 9, composited at alpha (Draw_GUI_Begin:69-72)")
	check("mod(floor(u_rows * SCREEN_UV.y), u_line_height * 2.0) < u_line_height"
			in GeeEffects.SRC_SCANLINES,
		"gee_ scanline band formula verbatim (shd_ScanLines01)")
	check("hsv.y = clamp(hsv.y + u_saturation" in GeeEffects.SRC_SATBRIGHT
			and "hsv.z = clamp(hsv.z + u_brightness" in GeeEffects.SRC_SATBRIGHT,
		"gee_ sat/brightness are ADDITIVE in HSV (u_effect_type 1, Draw_GUI_Begin:12)")
	# nested-prefs round trip
	var gee_keep := GeeEffects.p.duplicate()
	GeeEffects.p["_BloomC"] = 0.5
	GeeEffects.p["_Scanlines_State"] = 0
	var gee_blob := GeeEffects.nested_prefs()
	GeeEffects.p = GeeEffects.PARAM_DEFAULTS.duplicate()
	GeeEffects.load_nested(gee_blob)
	check(is_equal_approx(float(GeeEffects.p["_BloomC"]), 0.5)
			and int(GeeEffects.p["_Scanlines_State"]) == 0
			and is_equal_approx(float(GeeEffects.p["_BlurA"]), 0.85),
		"gee_ _Graphics_Effects_Preferences blob round-trips (save_game_pref:42-62)")
	GeeEffects.p = gee_keep.duplicate()
	# apply(): amount-zeroing by ENABLE (Surface_Step.gml:115-116) + visibility
	var gee_host := Node2D.new()
	GeeEffects.build(gee_host)
	GeeEffects.enabled = true
	GeeEffects.p["_Saturation_State"] = 0
	GeeEffects.p["_Brightness_State"] = 1
	GeeEffects.apply(null)
	check(is_equal_approx(float(GeeEffects._mats["satbright"]
			.get_shader_parameter("u_saturation")), 0.0)
			and is_equal_approx(float(GeeEffects._mats["satbright"]
			.get_shader_parameter("u_brightness")), 0.05),
		"gee_ disabled effect's amount zeroes, stored value kept (Step:115-116)")
	check(GeeEffects._rects["satbright"].visible
			and GeeEffects._rects["scanlines"].visible,
		"gee_ satbright pass still runs while EITHER sat or bright is on (Step:114)")
	GeeEffects.enabled = false
	GeeEffects.apply(null)
	check(not GeeEffects._rects["satbright"].visible
			and not GeeEffects._rects["bloom"].visible,
		"gee_ master OFF kills every pass")
	# scanline virtual grid: rows = 270*s, line_height = max(1, s/2) real division
	GeeEffects.enabled = true
	GeeEffects.scale = 3
	GeeEffects.apply(null)
	check(is_equal_approx(float(GeeEffects._mats["scanlines"].get_shader_parameter("u_rows")), 810.0)
			and is_equal_approx(float(GeeEffects._mats["scanlines"]
			.get_shader_parameter("u_line_height")), 1.5),
		"gee_ DETAIL 3: rows 810, line_height 1.5 (Surface_Step:118 real division)")
	check(is_equal_approx(float(GeeEffects._mats["bloom"].get_shader_parameter("u_dist_x")),
			1.0 / 1440.0),
		"gee_ bloom texel = 1/(480*s) (Surface_Step:110-111)")
	GeeEffects.scale = 2
	GeeEffects.enabled = false
	GeeEffects.p = gee_keep
	GeeEffects.apply(null)
	gee_host.free()
	# ---- the menu (GeeMenu) ----
	check(GeeMenu.fmt_val(0.05) == "0.0500" and GeeMenu.fmt_val(-0.075) == "-0.0750",
		"gee_ value display = string_format(v,1,4) (GEE_Create_1:74)")
	check(is_equal_approx(GeeMenu.scan_display(0.3), 0.7)
			and is_equal_approx(GeeMenu.scan_display(0.5), 0.5),
		"gee_ scanlines DISPLAY mirrored about the midpoint (update_Scanlines:69-72)")
	check(bool(GeeMenu.EFFECTS[GeeMenu.Focus.SCAN].get("invert", false))
			and not bool(GeeMenu.EFFECTS[GeeMenu.Focus.BLUR].get("invert", false)),
		"gee_ scanlines slider direction INVERTED, others normal (update_Scanlines:52)")
	var gee_ba: Array = GeeMenu.EFFECTS[GeeMenu.Focus.BLOOM]["vals"][0]
	var gee_be: Array = GeeMenu.EFFECTS[GeeMenu.Focus.BLOOM]["vals"][4]
	check(is_equal_approx(float(gee_ba[4][0]), 0.0005) and is_equal_approx(float(gee_be[4][2]), 0.1),
		"gee_ bloom step tiers: A 0.0005 fine / E 0.1 coarse (update_Bloom:39-76)")
	check(GeeMenu.DUR0 == 4 and GeeMenu.DUR1 == 8,
		"gee_ debounce DURATION0 4 / DURATION1 8 (GEE_Create:569-570)")
	check(GeeMenu.MAIN_LABELS[0] == "EFFECTS STATE"
			and GeeMenu.MAIN_LABELS[7] == "RESTORE ALL DEFAULTS"
			and GeeMenu.MAIN_LABELS[8] == "CLOSE",
		"gee_ MAIN row labels verbatim (GEE_Create:66-101)")
	# cursor skip with the master OFF: only ENABLE + DEFAULT landable
	# (update_Main.gml:14; CLOSE exits via the backout button only)
	var gmenu := GeeMenu.new()
	gmenu.open()
	gmenu.timer = 0
	GeeEffects.enabled = false
	GameInput.pressed = GameInput.D
	GameInput.pause_pressed = false
	gmenu.tick()
	check(gmenu.main_cursor == 7,
		"gee_ master OFF: down from ENABLE skips to RESTORE ALL (update_Main:14)")
	gmenu.timer = 0
	gmenu.tick()
	check(gmenu.main_cursor == 0,
		"gee_ master OFF: down again wraps to EFFECTS STATE (CLOSE unreachable)")
	GameInput.pressed = 0
	# backout ladder: sub -> MAIN (cursor kept) -> closed to NONE
	gmenu.timer = 0
	gmenu.focus = GeeMenu.Focus.BLOOM
	gmenu.sub_cursor[GeeMenu.Focus.BLOOM] = 3
	GameInput.other1_pressed = true
	var gee_closed := gmenu.tick()
	check(not gee_closed and gmenu.focus == GeeMenu.Focus.MAIN
			and int(gmenu.sub_cursor[GeeMenu.Focus.BLOOM]) == 0,
		"gee_ backout: sub -> MAIN, sub cursors reset (update_backout + reset_cursors(-1))")
	gmenu.timer = 0
	gee_closed = gmenu.tick()
	check(gee_closed and not gmenu.is_open(),
		"gee_ backout from MAIN closes to gameplay — never back to OPTIONS (update_backout.gml)")
	GameInput.other1_pressed = false
	gmenu.free()
	_bs4_effect_numbers()
	_bs4_menu_frames()
	_covered_level_up()
	_broken_skin()

	# ==================== HALLOWEEN: slices H2-H6 =============================
	print("== HW: the Halloween theme (HALLOWEEN_THEME_PLAN H2-H6) ==")
	var hw_keep := Halloween.enabled
	# the shuffled town-music pool (Audio_Create.gml:2851-2869; ids 173/195/193
	# leader-resolved = Z1_Dungeon_Triangle + Castlevania2 BloodyTears/Town)
	check(Halloween.TOWN_MUSIC_POOL.size() == 6
			and "mus_Castlevania2_Town_Body.ogg" in Halloween.TOWN_MUSIC_POOL
			and "mus_Castlevania2_BloodyTears_Body.ogg" in Halloween.TOWN_MUSIC_POOL
			and "mus_Z1_Dungeon_Triangle_1a.wav" in Halloween.TOWN_MUSIC_POOL,
		"hw_ the 6-track pool incl. the resolved raw ids 173/195/193")
	Halloween._town_music.clear()
	var hw_m1 := Halloween.town_music_file("_Rauru")
	check(hw_m1 != "" and hw_m1 in Halloween.TOWN_MUSIC_POOL
			and Halloween.town_music_file("_Rauru") == hw_m1
			and Halloween.town_music_file("_Darunia") != "",
		"hw_ per-town assignment: stable per session, every town dealt (:95-108)")
	# the dialogue remap (init_data_dialogue:1319-1486)
	Halloween.enabled = false
	check(Halloween.remap_dlg("00_00_") == "00_00_",
		"hw_ remap is a no-op off-season")
	Halloween.enabled = true
	Halloween._remap.clear()
	check(Halloween.remap_dlg("00_00_") == "00_50_"
			and Halloween.remap_dlg("02_00_") == "02_50_"
			and Halloween.remap_dlg("zz_zz_") == "zz_zz_",
		"hw_ remap: 00_00_->00_50_ (GHOST TOWN), 02_00_->02_50_, unknown passthrough")
	var hw_dj: Dictionary = JSON.parse_string(
		FileAccess.get_file_as_string("res://data/dialogue.json"))
	check(str(hw_dj.get("00_50_", {}).get("A", "")).begins_with("_ GHOST"),
		"hw_ the ghost-town sign text shipped in dialogue.json (_DK0050)")
	# the town palette ramps (p_Room_Start.gml:184-271, GM BGR->RGB)
	Halloween._ramps.clear()
	var hw_r := Halloween.town_ramp("_Rauru", false)
	check(hw_r.size() == 4 and str(hw_r[0][0]) == "#FCD8A8" and str(hw_r[0][1]) == "#887000",
		"hw_ Rauru BGR1 ramp = ORG1/YLW3/BLK1/BLK1 (p_Room_Start:210)")
	check(Halloween.town_ramp("_Rauru", true).size() == 4
			and Halloween.town_ramp("_NoSuchTown", false).is_empty(),
		"hw_ the shared _House variant + unknown-town empty")
	# niao.json (the data_NIAO_1a extraction — H3)
	var hw_nj: Dictionary = JSON.parse_string(
		FileAccess.get_file_as_string("res://data/niao.json"))
	var hw_jacks := 0
	for hw_sc in hw_nj:
		for hw_row in hw_nj[hw_sc]:
			if int(hw_row.get("init", 0)) == 1344:
				hw_jacks += 1
	check(hw_jacks == 36,
		"hw_ 36 authored Jackolantern rows game-wide (niao init 1344)")
	var hw_m166 := false
	for hw_row in hw_nj.get("_MazIs_A6", []):
		var hw_d: Array = hw_row.get("data", [])
		if int(hw_row.get("init", 0)) == 1344 and hw_d.size() == 3 				and int(hw_d[0]) == 216 and int(hw_d[1]) == 456 and int(hw_d[2]) == 127:
			hw_m166 = true
	check(hw_m166, "hw_ MazIs_166 jack at centre (216,456) depth 127 (authored _Data)")
	var hw_trophy := false
	for hw_row in hw_nj.get("_TownA_18", []):
		if int(hw_row.get("init", 0)) == 1350 				and str(hw_row.get("data", [""])[0]) == "SPR_ITEM_TROPHY":
			hw_trophy = true
	check(hw_trophy, "hw_ the TownA_024 trophy shelf row (ABG init 1350, sprite 473)")
	var hw_dm := false
	for hw_row in hw_nj.get("_DthMt_00", []):
		if int(hw_row.get("init", 0)) == 1336:
			hw_dm = true
	check(hw_dm, "hw_ DthMt_000 carries an authored YEAR-ROUND StarSky row (init 1336)")
	# starsky.json (g_Create:873-1088 + dg_color_seq col 1)
	var hw_ss: Dictionary = JSON.parse_string(
		FileAccess.get_file_as_string("res://data/starsky.json"))
	var hw_s0: Array = hw_ss.get("stars", [[]])[0]
	check(hw_ss.get("stars", []).size() == 43
			and int(hw_s0[0]) == 2 and int(hw_s0[1]) == 83 and int(hw_s0[2]) == 3
			and str(hw_ss.get("seq", [""])[0]) == "#747474"
			and str(hw_ss.get("seq", ["", "", "", ""])[3]) == "#FCFCFC",
		"hw_ 43 stars, star0 [2,83,3], twinkle seq GRY3/BLU4/BLU2/WHT1 (p_init:661-665)")
	# the jack-o-lantern candle flicker (Jackolantern1_draw.gml:5-12)
	var hw_props := HalloweenProps.new()
	var hw_gc := GameObj.gcounter1
	GameObj.gcounter1 = 10
	check(hw_props._jack_frame() == 0, "hw_ flicker frames 0-63 = sprite 633")
	GameObj.gcounter1 = 70
	check(hw_props._jack_frame() == 1, "hw_ flicker t=70 = 634 ((7 div 21.33) == 0)")
	GameObj.gcounter1 = 100
	check(hw_props._jack_frame() == 2, "hw_ flicker t=100 = 635 ((37 div 21.33) == 1)")
	GameObj.gcounter1 = hw_gc
	hw_props.free()
	# costume art shipped (Spawner_NPC_update:59-140)
	check(NPC.CHAR_DIRECT.has("Castlevania2NPC01") and NPC.CHAR_DIRECT.has("Castlevania2Enemy04")
			and ResourceLoader.exists("res://assets/enemies/spr_Castlevania2NPC01_1_0.png"),
		"hw_ the 8 Castlevania costume sheets registered + shipped")
	Halloween.enabled = hw_keep

	# ===== tb_ TownB / Bulblin / MASK data pins (CUCCO_TOWNB_PLAN X1/X2) =====
	var tb_sp = JSON.parse_string(FileAccess.get_file_as_string("res://data/spawns.json"))
	var tb_rooms: Dictionary = tb_sp.get("rooms", {})
	check(tb_rooms.has("_TownB_00") and tb_rooms.has("_TownB_1") and tb_rooms.has("_TownB_2"),
		"tb_ the 3 street rooms extracted (bare-`area` tile idiom, Town_B.gml:31/74/113)")
	# exit-graph closure: every internal TownB goto resolves to a real exit name
	var tb_exit_names := {}
	for trk in tb_rooms:
		if str(trk).begins_with("_TownB"):
			for te in tb_rooms[trk].get("exits", []):
				tb_exit_names[str(te.get("name", ""))] = true
	var tb_dangling := 0
	for trk in tb_rooms:
		if str(trk).begins_with("_TownB"):
			for te in tb_rooms[trk].get("exits", []):
				var tg := str(te.get("goto", ""))
				if tg.begins_with("_TownB") and tg != str(te.get("name", "")) \
						and not tb_exit_names.has(tg):
					tb_dangling += 1
	check(tb_dangling == 0, "tb_ TownB exit graph closes (0 dangling gotos)")
	var tb_mus = JSON.parse_string(FileAccess.get_file_as_string("res://data/music.json"))
	check(str(tb_mus.get("rooms", {}).get("_TownB_00", "")) == "_Bulblin"
			and str(tb_mus.get("rooms", {}).get("_TownB_2", "")) == "_Bulblin",
		"tb_ the streets carry the _Bulblin town theme")
	check(tb_mus.get("themes", {}).has("_Battle02")
			and str(tb_mus.get("themes", {}).get("_Battle02", {}).get("file", "")) == "mus_Battle_Main_1a.ogg",
		"tb_ _Battle02 registered = sound 22 body (Audio_Create.gml:2281)")
	var tb_ran = JSON.parse_string(FileAccess.get_file_as_string("res://data/room_area_names.json"))
	check(str(tb_ran.get("_TownB_:0", "")) == "BULBLIN" and str(tb_ran.get("_TownB_:96", "")) == "BULBLIN",
		"tb_ BULBLIN area names authored (DEFERRED:268 claim corrected)")
	var tb_ow = JSON.parse_string(FileAccess.get_file_as_string("res://data/ow_world.json"))
	var tb_cell: Dictionary = tb_ow.get("cells", {}).get("193,213", {})
	check(str(tb_cell.get("room", "")) == "_TownB_00"
			and str(tb_cell.get("access_rm", [""])[0]) == "_TownB_0020",
		"tb_ OW cell (193,213) enters _TownB_00 via _TownB_0020 (OWRC 54721)")
	var tb_items = JSON.parse_string(FileAccess.get_file_as_string("res://data/items.json"))
	var tb_mask: Dictionary = tb_items.get("ItmAD", {})
	check(int(tb_mask.get("bit", 0)) == 512 and int(tb_mask.get("hold", 0)) == 1,
		"tb_ MASK = ItmAD bit 512, hold item (g_Create.gml:1507-1521)")
	check(not ("_Bulblin" in Halloween.COSTUME_TOWNS)
			and not ("_Bulblin" in Halloween.THEME_TOWNS),
		"tb_ Halloween never arms _Bulblin (g_Room_Start:242-255 else-if)")
	for tb_n in ["Zant", "Moblin", "Daira", "Stalfos", "Girubokku", "Moa", "Acheman"]:
		if not NPC.CHAR_DIRECT.has(tb_n) \
				or not ResourceLoader.exists(str(NPC.CHAR_DIRECT[tb_n][0])):
			check(false, "tb_ NPC variety sprite missing: " + tb_n)
	check(true, "tb_ the TownB monster-townsfolk sprite rows registered + shipped")
	for tb_c in ["spr_chicken_1a_body_1a_1_WRB", "spr_chicken_1a_damage_1a",
			"spr_chicken_1a_wing_1a_2_WRB"]:
		if not ResourceLoader.exists("res://assets/cucco/%s_0.png" % tb_c):
			check(false, "tb_ cucco sprite missing: " + tb_c)
	check(true, "tb_ the 15 chicken compositor sprites shipped")

	# ===== ft_/do_ cosmetic-tail pins (session 40i C3/C4; DEFERRED :728/:733) =====
	# C3 fast-travel torch per-town palette (g_Room_Start.gml:823-857): the lit
	# ver-3 TorchA takes a per-town PI_BGR row. The port maps town -> the scene
	# bgr<N>_material meta (scene_loader:391-407) via Main._FT_TORCH_MAT.
	var ft_tbl: Dictionary = (load("res://scripts/main.gd") as GDScript) \
		.get_script_constant_map().get("_FT_TORCH_MAT", {})
	var ft_expect := {
		"_Rauru": "bgr4_material", "_Ruto": "bgr4_material",
		"_Saria": "bgr2_material", "_Mido": "bgr3_material",
		"_Nabooru": "bgr4_material", "_Darunia": "bgr1_material",
		"_New_Kasuto": "bgr4_material", "_Old_Kasuto": "bgr3_material",
		"_Bulblin": "bgr3_material"}
	var ft_ok := ft_tbl.size() == ft_expect.size()
	for ft_k in ft_expect:
		if str(ft_tbl.get(ft_k, "")) != str(ft_expect[ft_k]):
			ft_ok = false
	check(ft_ok, "ft_ per-town torch PI table: Rauru/Ruto/Nabooru/New_Kasuto->BGR4, "
		+ "Saria->BGR2, Darunia->BGR1, Mido/Old_Kasuto/Bulblin->BGR3 (g_Room_Start:829-855)")
	check(not ft_tbl.has("default") and str(ft_tbl.get("_Nonesuch", "bgr3_material")) == "bgr3_material",
		"ft_ default (unlisted town) -> PI_BGR3 (g_Room_Start:826-828 switch default)")
	# C3 live-open gate + C4 draw-open hole ride the SAME data (Main._exit_open_live,
	# Exit_construct:43-62): the fast-travel torch AND the C_BLK1 hole appear only
	# when the exit's live `open` is true. Mido's street door ships authored-open;
	# the network/quest doors ship authored-CLOSED (torch/hole suppressed until a
	# quest or rando overlay flips `_Open` -- soak-verified holes=0/torches=0).
	var ft_mido: Dictionary = {}
	for ft_e in tb_rooms.get("_TownA_9", {}).get("exits", []):
		if str(ft_e.get("name")) == "_TownA_900":
			ft_mido = ft_e
	check(str(ft_mido.get("fast_travel", "")) == "_Mido" and int(ft_mido.get("draw_open", 0)) == 1
			and int(ft_mido.get("open", 0)) == 1,
		"ft_ _TownA_900 Mido street door: fast_travel + draw_open + authored open=1 (torch+hole live)")
	var do_closed: Dictionary = {}
	for do_e in tb_rooms.get("_TownA_17", {}).get("exits", []):
		if str(do_e.get("name")) == "_TownA_1700":
			do_closed = do_e
	check(int(do_closed.get("draw_open", 0)) == 1 and int(do_closed.get("open", 1)) == 0,
		"do_ _TownA_1700 draw_open authored CLOSED -> _exit_open_live false -> no hole/torch")
	# C4 census (spawns.json ground truth): 12 authored _Draw_Open_Exit sites
	# (11 rm_data_init_Town_A + 1 _West_A), 5 door_id exits (all MazIs_B*, the
	# Doorway01 sprites), 5 authored pal_idx exits (data_exit arg[10]/[11]).
	var do_open := 0
	var do_door := 0
	var do_pal := 0
	for do_rk in tb_rooms:
		for do_x in tb_rooms[do_rk].get("exits", []):
			if do_x.has("draw_open"):
				do_open += 1
			if do_x.has("door_id"):
				do_door += 1
			if do_x.has("pal_idx"):
				do_pal += 1
	check(do_open == 12, "do_ draw_open census = 12 exits (rm_data_init_Town_A x11 + _West_A x1)")
	check(do_door == 5, "do_ door_id census = 5 exits (MazIs_B5/B8x2/B9/BA, Exit_construct:76-84)")
	check(do_pal == 5, "do_ pal_idx census = 5 exits (data_exit arg[11] _PAL_IDX, Exit_construct:86)")

	# eol_ #217 audit F2: _exit_open_live runs the FULL Exit_construct:43-62
	# order — the quest latches (:45-62) fire AFTER the :44 rando override
	# on `!open`, so a latched shortcut door beats a rando-closed `_Open` row.
	var eol_m = (load("res://scripts/main.gd") as GDScript).new()  # detached
	var eol_ex := {"name": "_TownA_A01", "open": 0}
	RandoData.clear()
	SaveGame.quests.erase("_MidoChurch_Open")
	check(not eol_m._exit_open_live(eol_ex),
		"eol_ authored-closed latch exit, no flag, no rando -> shut (Exit_construct:43)")
	RandoData.overlay["_TownA_A01_Open"] = 1
	check(eol_m._exit_open_live(eol_ex),
		"eol_ rando _Open 1 beats authored 0 (Exit_construct:44)")
	eol_ex["open"] = 1
	RandoData.overlay["_TownA_A01_Open"] = 0
	check(not eol_m._exit_open_live(eol_ex),
		"eol_ rando _Open 0 beats authored 1 (Exit_construct:44)")
	SaveGame.set_quest("_MidoChurch_Open")
	check(eol_m._exit_open_live(eol_ex),
		"eol_ the latched MidoChurch flag forces open OVER a rando 0 row (Exit_construct:45-50 run after :44 — #217 F2)")
	SaveGame.quests.erase("_MidoChurch_Open")
	RandoData.clear()
	eol_m.free()

	# ---- r6_ smalls batch (task #187, SMALLS_R6_PLAN) -------------------------
	# FASTER MOVEMENT (DEV TOOLS row 15) is live: armable row + RT promotion
	var r6_om := OptionsMenu.new()
	r6_om.page = OptionsMenu.Page.DEV_TOOLS
	var r6_dash: Dictionary = {}
	for r6_r in r6_om._rows():
		if str(r6_r.id) == "dt_dash":
			r6_dash = r6_r
	check(not r6_dash.is_empty() and bool(r6_dash.get("avail", true)),
		"r6_ FASTER MOVEMENT row live (DevTools_update:264 arm toggle)")
	check(DevFlags.dash == 0 and str(r6_dash.get("value", "")) == "OFF",
		"r6_ DevDash ships disarmed (g_Create.gml:30)")
	r6_om.free()
	# pause ITEM tab: MASK/BOTTLE tease-hidden in quest 1 (PauseMenu_udp:394)
	check(not PauseMenu.item_icon_visible(512) and not PauseMenu.item_icon_visible(2097152),
		"r6_ MASK+BOTTLE icons hidden while quest_num == 1")
	check(PauseMenu.item_icon_visible(4194304),
		"r6_ other item icons unaffected by the quest gate")
	SaveGame.quest_num = 2
	check(PauseMenu.item_icon_visible(512) and PauseMenu.item_icon_visible(2097152),
		"r6_ MASK+BOTTLE icons visible in quest 2")
	SaveGame.quest_num = 1
	# HALLOWEEN town-mob ramp variant (p_Room_Start.gml:189-192 -> "_hw" set)
	var r6_cfg = Palette._config()
	check(r6_cfg.get("mob_halloween", {}).get("ORG", [])[0] == "#C4D4FC"
		and r6_cfg.get("mob_halloween", {}).get("PUR", [])[1] == "#E40058",
		"r6_ mob_halloween ramp rows extracted (C_VLT1 W-slot / C_PNK3)")
	var r6_go := GameObj.new()
	GameObj.halloween_town_mob = true
	r6_go.apply_mob_palette("ORG")
	var r6_to = (r6_go.material as ShaderMaterial).get_shader_parameter("c_to")
	check(r6_to is PackedColorArray and r6_to[0].to_html(false).to_upper() == "C4D4FC",
		"r6_ _hw mob material W-slot = C_VLT1 (the spooky ramp)")
	GameObj.halloween_town_mob = false
	r6_go.apply_mob_palette("ORG")
	var r6_to2 = (r6_go.material as ShaderMaterial).get_shader_parameter("c_to")
	check(r6_to2 is PackedColorArray and r6_to2[0].to_html(false).to_upper() == "FCFCFC",
		"r6_ flag off -> the normal mob_field W-slot (C_WHT1)")
	r6_go.free()

	# ---- an_ ANARKHYA options row (task #186; OptionsMenu_Create.gml:541-548) --
	var an_om := OptionsMenu.new()
	an_om.page = OptionsMenu.Page.OTHER
	var an_ids: Array = []
	var an_rows: Array = an_om._rows()
	for an_r in an_rows:
		an_ids.append(str(an_r.id))
	var an_i := an_ids.find("anark")
	check(an_i != -1, "an_ ALTERNATE OVERWORLD GRAPHICS row on the OTHER page")
	check(an_i == an_ids.find("frenzy") + 1,
		"an_ row sits right after STAB FRENZY (GM Create order :531 -> :541)")
	if an_i != -1:
		check(str(an_rows[an_i].label) == "ALTERNATE OVERWORLD GRAPHICS"
			and str(an_rows[an_i].value) == "OFF",
			"an_ GM label + OFF boot default (Create:544-546, g_Create:112)")
	an_om.free()

	# --- R7 anim-sync p2: the NPC walk frame rides g.counter1 -------------------
	# NPC_get_sub_sprite_idx.gml:1: frame B while moving + not talking on
	# !(g.counter1 & (8 << (abs8b(hspd) < 16))) — bit 8 full speed, 16 slow.
	print("== R7: NPC walk frame on the GLOBAL counter ==")
	var r7n := NPC.make("NPC_1", "PROBE_R7", 0, "01_00_", "", 1)
	var r7gc := GameObj.gcounter1
	r7n.hspd = 16                       # full speed -> mask 8
	GameObj.gcounter1 = 0
	var r7_b0: bool = r7n.walk_frame_b(16)
	GameObj.gcounter1 = 8
	var r7_b8: bool = r7n.walk_frame_b(16)
	check(r7_b0 and not r7_b8, "r7_ full-speed walk frame toggles on counter1 & 8")
	r7n.hspd = 8                        # slow (< 16) -> mask 16
	GameObj.gcounter1 = 8
	var r7_s8: bool = r7n.walk_frame_b(8)
	GameObj.gcounter1 = 16
	var r7_s16: bool = r7n.walk_frame_b(8)
	check(r7_s8 and not r7_s16, "r7_ slow walk frame toggles on counter1 & 16")
	r7n.hspd = 0
	GameObj.gcounter1 = 0
	check(not r7n.walk_frame_b(0), "r7_ a stopped NPC freezes on frame A")
	GameObj.gcounter1 = r7gc
	r7n.free()

	# ============================================================================
	# oc_ OTHER-page consumers (task #208): the QuitAppMenu gated penalty + FSM,
	# the kakusu-required file-select default. (P1/P3-VERIFY)
	# ============================================================================
	var oc_xp0: int = Player.xp
	var oc_lv0: int = Player.lives
	var oc_dc0: int = Player.death_count
	var oc_fs0: Dictionary = SaveGame.file_settings.duplicate()

	# banker's rounding (GM round; update_QuitAppMenu:100). round-half-to-even:
	# 2.5->2, 3.5->4, 0.5->0 (naive half-up would give 3/4/1).
	check(QuitAppMenu.gm_round(2.5) == 2 and QuitAppMenu.gm_round(3.5) == 4
		and QuitAppMenu.gm_round(0.5) == 0,
		"oc_ gm_round is banker's (half-to-even)")

	# penalty gate ON by default (absent _ForceQuitPenalty => ON, update:97-98) +
	# banker's-rounded xp*0.25 + death_count += lives + lives = 0.
	SaveGame.file_settings = {}
	Player.xp = 10; Player.lives = 3; Player.death_count = 5
	QuitAppMenu.apply_gameover_penalty()
	check(Player.xp == 2, "oc_ default penalty ON: 10*0.25=2.5 -> banker's 2")
	check(Player.death_count == 8 and Player.lives == 0,
		"oc_ death_count += lives (5+3=8), lives = 0")

	# a present 0 skips the xp penalty (only a present 0, update:98).
	SaveGame.file_settings = {"_ForceQuitPenalty": 0}
	Player.xp = 100; Player.lives = 2; Player.death_count = 8
	QuitAppMenu.apply_gameover_penalty()
	check(Player.xp == 100, "oc_ _ForceQuitPenalty=0 skips the xp penalty")
	check(Player.death_count == 10 and Player.lives == 0,
		"oc_ death_count/lives still applied when the penalty is off")

	# FSM drive: open the box, toggle NO->YES, confirm -> gated penalty + the
	# will_go_to_continuesave flag, then the close animation returns to IDLE.
	SaveGame.file_settings = {}
	Player.xp = 40; Player.lives = 1; Player.death_count = 0
	var qm := QuitAppMenu.new()
	qm.mn = null
	get_root().add_child(qm)
	check(not qm.is_open(), "oc_ QuitAppMenu starts closed")
	check(qm.cursor_option == 0, "oc_ cursor starts on NO (Create:20)")
	qm.force_trigger_open()
	var oc_steps := 0
	while qm.sub != QuitAppMenu.Sub.OPEN1 and oc_steps < 40:
		qm.tick(QuitAppMenu.Ctx.BOX)
		oc_steps += 1
	check(qm.sub == QuitAppMenu.Sub.OPEN1, "oc_ open animation reaches OPEN1")
	QuitAppMenu.test_toggle = true
	qm.tick(QuitAppMenu.Ctx.BOX)
	QuitAppMenu.test_toggle = false
	check(qm.cursor_option == 1, "oc_ toggle moves the cursor NO->YES")
	QuitAppMenu.test_confirm = true
	qm.tick(QuitAppMenu.Ctx.BOX)
	QuitAppMenu.test_confirm = false
	check(Player.xp == 10 and Player.lives == 0 and Player.death_count == 1,
		"oc_ confirm YES applies the gated penalty (40*0.25=10; dc 0+1; lives 0)")
	check(qm.will_go_to_continuesave == 1 and qm.sub == QuitAppMenu.Sub.CLOSING1,
		"oc_ confirm YES arms the ContinueSave route + starts the close")
	var oc_c := 0
	while qm.is_open() and oc_c < 40:
		qm.tick(QuitAppMenu.Ctx.BOX)
		oc_c += 1
	check(not qm.is_open(), "oc_ close animation returns to IDLE_CLOSED")
	qm.free()

	# P3: the file-select GOLD SLIMES REQUIRED default corrected 6 -> 12
	# (FileSelect_Create_Rando:743 seeds it from _Kakusu_Count = 12).
	var oc_fsr := FileSelectRando.new()   # RefCounted (auto-freed)
	check(int(oc_fsr.s.get("_Kakusu_Required_Count", -1)) == 12,
		"oc_ file-select kakusu-required default = 12")

	# --- wq_ P4 pause-map overlay threads (task #209 P4) ---------------------
	# (PauseMenu_udp GMX:205-208 cursor, PauseMenu_update GMX:86-87 label,
	# update_explored_data GMX:22-23 explored re-key.)
	var MainS: GDScript = load("res://scripts/main.gd")
	var wq_mn := WqMockMain.new()
	RandoData.clear()
	# (1) OW cursor cell: overlay <room>_OWRC wins; decode clm=v&255 row=(v>>8)&255
	wq_mn.current_room = "_WestA_00"
	wq_mn.ow_exit_table = {"rooms": {"_WestA_00": [50, 60]}}
	check(pm._link_ow_cell(wq_mn) == Vector2i(50, 60),
		"wq_ P4 cursor: null overlay -> the room row")
	RandoData.overlay["_WestA_00_OWRC"] = (93 << 8) | 86            # 0x5D56
	check(pm._link_ow_cell(wq_mn) == Vector2i(86, 93),
		"wq_ P4 cursor: overlay _OWRC wins (clm=v&255, row=(v>>8)&255)")
	RandoData.clear()
	# (2) area label: overlay <room>_Map_Area_Name wins over the static lookup
	check(pm._room_area_name(wq_mn) != "PARAPA WOODS OVERLAY",
		"wq_ P4 label: null overlay -> the static _room_names path (identity)")
	RandoData.overlay["_WestA_00_Map_Area_Name"] = "PARAPA WOODS OVERLAY"
	check(pm._room_area_name(wq_mn) == "PARAPA WOODS OVERLAY",
		"wq_ P4 label: overlay _Map_Area_Name wins over _room_names")
	RandoData.clear()
	# (3) update_explored_data.gml:12-13: marks go to the room, or the one it shows
	check(MainS.explored_room("_PalcA_00") == "_PalcA_00", "wq_ P4 explored: by room name")
	RandoData.overlay["_PalcA_00_Scene_Name"] = "_PalcB_14"
	check(MainS.explored_room("_PalcA_00") == "_PalcB_14", "wq_ P4 explored: the overlay's room")
	RandoData.clear()
	wq_mn.free()

	# restore
	SaveGame.file_settings = oc_fs0
	Player.xp = oc_xp0; Player.lives = oc_lv0; Player.death_count = oc_dc0

	# --- dc_ the 40j defect: uncreated slot must NOT load a foreign sidecar ---
	# GM ground truth: only register_file writes sidecars (:142-147) and the
	# Main-screen start resets EVERY rando table to defaults before file_load
	# (FileSelect_Main_update:26-37 — dm_spawn/PBags/dolls/keys/XP/HP/spell
	# cost/xp_next/enemy damage + ds_map_clear(dm_randomized_tiles01) +
	# set_save_props_def). An UNREGISTERED slot therefore boots a clean
	# vanilla game in GM even when stray files exist — the port's
	# --rando-gen debug lane can leave a sidecar for an uncreated slot (the
	# state GM cannot reach) and load_save must not pick it up. The explicit
	# debug lanes keep their override (main.gd --rando-file contract:
	# "any later SaveGame.load_save() re-loads it (RandoData honors
	# debug_file)").
	var dc_sav0 := ""
	var dc_f0 := FileAccess.open(SaveGame.dir + "save_1.json", FileAccess.READ)
	if dc_f0 != null:
		dc_sav0 = dc_f0.get_as_text()
	var dc_dbg0 := RandoData.debug_file
	var dc_dbgs0 := RandoData.debug_settings
	var dc_q0 := SaveGame.quest_num
	var dc_slot0 := SaveGame.current_slot
	RandoData.debug_file = ""
	RandoData.debug_settings = {}
	SaveGame.current_slot = 1
	# the foreign sidecar (GM nested-JSON shape: quest blocks are ENCODED strings)
	var dc_sc := FileAccess.open(RandoData.sidecar_path(1), FileAccess.WRITE)
	dc_sc.store_string(JSON.stringify({"_Quest01_Rando_Data":
		JSON.stringify({"_DC_Probe_Row": 1})}))
	dc_sc.close()
	# (1) UNCREATED stub (the eliminated shape, save_created 0) + sidecar on disk
	var dc_st := FileAccess.open(SaveGame.dir + "save_1.json", FileAccess.WRITE)
	dc_st.store_string(JSON.stringify({"save_created": 0, "save_name": "        "}))
	dc_st.close()
	SaveGame.quest_num = 2          # stale value; file_load re-derives (:22 default 1)
	var dc_scene := SaveGame.load_save()
	check(not RandoData.active(),
		"dc_ uncreated slot + foreign sidecar -> overlay INACTIVE (Main_update:26-37 reset; register_file:142-147 is the only sidecar writer)")
	check(SaveGame.quest_num == 1,
		"dc_ uncreated slot load -> quest_num 1 (file_load.gml:22 default) got %d" % SaveGame.quest_num)
	check(dc_scene == "",
		"dc_ uncreated slot load -> no saved scene, got '%s'" % dc_scene)
	# (2) positive control: a CREATED file DOES load its sidecar (file_load.gml:78-262)
	var dc_cr := FileAccess.open(SaveGame.dir + "save_1.json", FileAccess.WRITE)
	dc_cr.store_string(JSON.stringify({"save_created": 1, "save_name": "DCPROBE ",
		"quest_num": 1}))
	dc_cr.close()
	SaveGame.load_save()
	check(RandoData.active() and int(RandoData.rd("_DC_Probe_Row", 0)) == 1,
		"dc_ created file + sidecar -> overlay ACTIVE with the row (file_load.gml:78-262)")
	# (3) the sanctioned debug override still loads for an uncreated stub
	var dc_st2 := FileAccess.open(SaveGame.dir + "save_1.json", FileAccess.WRITE)
	dc_st2.store_string(JSON.stringify({"save_created": 0, "save_name": "        "}))
	dc_st2.close()
	RandoData.debug_file = RandoData.sidecar_path(1)
	SaveGame.load_save()
	check(RandoData.active(),
		"dc_ debug_file override -> overlay loads even for an uncreated stub (--rando-file contract, main.gd)")
	# cleanup: restore files + statics
	RandoData.debug_file = dc_dbg0
	RandoData.debug_settings = dc_dbgs0
	DirAccess.remove_absolute(RandoData.sidecar_path(1))
	if dc_sav0 != "":
		var dc_rs := FileAccess.open(SaveGame.dir + "save_1.json", FileAccess.WRITE)
		dc_rs.store_string(dc_sav0)
		dc_rs.close()
	else:
		DirAccess.remove_absolute(SaveGame.dir + "save_1.json")
	SaveGame.quest_num = dc_q0
	SaveGame.current_slot = dc_slot0
	RandoData.clear()

	p.free()
	pm.free()
	d.free()
	print(("PROBE_UI_OK" if fails == 0 else "PROBE_UI_FAILED (%d)" % fails))
	quit(1 if fails > 0 else 0)


## g.dl_LOREM, g_Create.gml:261-314 (54 ds_list_add rows, order verbatim).
const GML_LOREM := ["LOREM", "IPSUM", "DOLOR", "SIT", "AMET", "CONSECTETU",
	"ADIPISCING", "ELIT", "SED", "EIUSMOD", "TEMPOR", "INCIDIDUNT", "LABORE",
	"DOLORE", "MAGNA", "ALIQUA", "ENIM", "MINIM", "VENIAM", "QUIS", "NOSTRUD",
	"EXERCITATI", "ULLAMCO", "LABORIS", "NISI", "ALIQUIP", "COMMODO",
	"CONSEQUAT", "DUIS", "AUTE", "IRURE", "REPREHENDE", "VOLUPTATE", "VELIT",
	"ESSE", "CILLUM", "FUGIAT", "NULLA", "PARIATUR", "EXCEPTEUR", "SINT",
	"OCCAECAT", "CUPIDATAT", "NON", "PROIDENT", "SUNT", "CULPA", "QUI",
	"OFFICIA", "DESERUNT", "MOLLIT", "ANIM", "EST", "LABORUM"]


## START on slot n through the real FileSelect path: Main_update's Pause arm
## (load_save) -> counter1 == CUE_CHANGE_ROOM -> _begin_nextlife.
func _fsp_start(n: int) -> FileSelect:
	GameInput.held = 0
	GameInput.pressed = 0
	GameInput.pause_pressed = false
	var fs := FileSelect.new()
	fs.build_visuals = false
	fs.open()
	for i in 10:
		fs.tick()
	fs.main_cursor = n - 1
	GameInput.pause_pressed = true
	fs.tick()
	GameInput.pause_pressed = false
	for i in 8:
		fs.tick()
	check(fs.nl_active and fs.save_num_selected == n,
		"fsp_ slot %d started through _begin_nextlife" % n)
	return fs


## Register slot n, then overlay raw save keys (the old-format fixtures).
func _fsp_slot(n: int, extra: Dictionary, quest := 1, setts := {}, seeds := {}) -> void:
	SaveGame.register_slot(n, "FSPROBE ", quest, setts, seeds)
	var f := FileAccess.open(SaveGame.slot_path(n), FileAccess.READ)
	var d: Dictionary = JSON.parse_string(f.get_as_text())
	f.close()
	d.merge(extra, true)
	f = FileAccess.open(SaveGame.slot_path(n), FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()


## Everything FileSelect_Step.gml:108-159 decides, as one comparable string.
func _fsp_state() -> String:
	return JSON.stringify([SaveGame.spell_sequences, SaveGame.spell_hylian,
		SaveGame.boulder_order, SaveGame.boulder_dialogue,
		SaveGame.quests.get("_Target_Game_Order", "")])


func _fsp_wellformed(count: int) -> bool:
	var bo: Array = SaveGame.boulder_order.duplicate()
	bo.sort()
	var ok := bo == [1, 2, 3, 4, 5, 6, 7, 8] and SaveGame.boulder_dialogue.size() == 8
	for t in 3:
		var sq: Array = SaveGame.spell_sequences.get(t, [])
		ok = ok and sq.size() == count and sq.has(32 if t == 0 else 64) \
			and (SaveGame.spell_hylian.get(t, []) as Array).size() == count
	return ok


## What every port version up to 1a1e1f7 SHOWED on a tablet's Hylian page
## (npc.gd _tablet_hylian_text there): seeded from the sequence + tablet.
func _fsp_old_hylian(bits: Array, tablet: int) -> String:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(str(bits) + ":" + str(tablet))
	var pool := GML_LOREM.duplicate()
	var parts: Array[String] = []
	for i in maxi(bits.size(), 1):
		parts.append(str(pool.pop_at(rng.randi() % pool.size())))
	return "<".join(parts)


func _fsp_tablet_text(t: int) -> String:
	var n := NPC.make("NPC_C", "PROBE", 0, "0C_0%d_" % t, "", t + 1)
	n.seq_bits = SaveGame.spell_sequence(t)
	var s := n._tablet_hylian_text()
	n.free()
	return s


## FileSelect_Step.gml:93-165 driven through _begin_nextlife (W5-SAVE).
func _fsp_checks() -> void:
	print("== FSP: file-start puzzles through _begin_nextlife ==")
	var slot0 := SaveGame.current_slot
	var q0 := SaveGame.quest_num
	var fs: FileSelect
	check(SaveGame.LOREM == GML_LOREM,
		"fsp_ LOREM = the 54 dl_LOREM rows (g_Create.gml:261-314) (got %d)" % SaveGame.LOREM.size())

	# --- a NEW non-rando file: `_Quest_Puzzles_Set` 0 (init_save_data1.gml:4)
	# -> randomize(), count 4 (:124-127), puzzles, then the course order
	_fsp_slot(2, {})
	_fsp_start(2).free()
	check(_fsp_wellformed(4) and SaveGame.quests.get("_Quest_Puzzles_Set", 0) == 1
			and str(SaveGame.quests.get("_Target_Game_Order", "")).length() == 160,
		"fsp_ new file: boulder order, 3 tablets x 4 spells + 4 Hylian words, 160-char course order exist when the run starts (FileSelect_Step:108-159)")
	var st1 := _fsp_state()
	_fsp_start(2).free()          # never saved -> the file is still fresh
	check(_fsp_state() != st1,
		"fsp_ no rando seed -> randomize(): two fresh starts roll different puzzles (:114-117)")
	# --- CONTINUE: a saved file keeps them (:109, :131 latches)
	st1 = _fsp_state()
	SaveGame.save("")
	_fsp_start(2).free()
	check(_fsp_state() == st1, "fsp_ continue: latched -> nothing regenerates across save + start (:109, :131)")
	check(_fsp_tablet_text(1) == "<".join(SaveGame.spell_hylian.get(1, [])),
		"fsp_ the tablet's page A is the file's `_Spell_Sequence02_Dialogue_Hylian` (generate_spell_sequences:91,94; file_load:273-278)")

	# --- rando seed: random_set_seed(_SEED) (:111-112). XP is one of the 16
	# :94 keys but neither item nor spell -> count stays 4 (:119-126)
	_fsp_slot(2, {}, 1, {"_Randomize_XP": 1}, {1: 0x1234ABCD, 2: 0xEDCB5432})
	_fsp_start(2).free()
	var r1 := _fsp_state()
	check(_fsp_wellformed(4), "fsp_ XP-only rando file: 4-spell tablets (:119-126)")
	_fsp_start(2).free()
	check(_fsp_state() == r1, "fsp_ same rando seed -> the same puzzles on every fresh start (:112)")
	_fsp_slot(2, {}, 2, {"_Randomize_XP": 1}, {1: 0x1234ABCD, 2: 0xEDCB5432})
	_fsp_start(2).free()
	var q2o := str(SaveGame.quests.get("_Target_Game_Order", ""))
	var q2_ok := _fsp_wellformed(4) and q2o.length() == 160
	for ps in 8:
		var courses := []
		for c in 10:
			courses.append(q2o.substr(ps * 20 + c * 2, 2))
		q2_ok = q2_ok and courses.has("0D")
	check(q2_ok, "fsp_ quest-2 file: the quest-2 course list, 13 = 0D in each of the 8 passes (:142-145)")
	# `_SEED` = the seed of f.quest_num (:105). Compare quest-2 starts with each
	# other: the course lists of quest 1 and 2 differ whatever the seed.
	var q2s := _fsp_state()
	_fsp_slot(2, {}, 2, {"_Randomize_XP": 1}, {1: 0x0BADF00D, 2: 0xEDCB5432})
	_fsp_start(2).free()
	check(_fsp_state() == q2s, "fsp_ quest-2 file: another quest-1 seed changes nothing (:105)")
	_fsp_slot(2, {}, 2, {"_Randomize_XP": 1}, {1: 0x1234ABCD, 2: 0xF4520FF2})
	_fsp_start(2).free()
	check(_fsp_state() != q2s, "fsp_ quest-2 file: another quest-2 seed rolls other puzzles (:105)")
	# a REAL seed of 0 is still a rando seed: _USE_RANDO_SEED is its own flag
	_fsp_slot(2, {}, 1, {"_Randomize_XP": 1}, {1: 0, 2: 0xFFFFFFFF})
	_fsp_start(2).free()
	var z1 := _fsp_state()
	_fsp_start(2).free()
	check(_fsp_state() == z1 and _fsp_wellformed(4),
		"fsp_ rando seed 0 seeds with 0, it does not fall back to randomize() (:94-117)")

	# --- OLD saves (no `_Quest_Puzzles_Set`): whatever they hold stays
	var o_seq := {"0": [1, 32, 4, 2], "1": [8, 64, 16, 1], "2": [64, 32, 2, 4]}
	var o_bo := [8, 7, 6, 5, 4, 3, 2, 1]
	var o_bd := ["NORTH WEST", "WEST", "SOUTH WEST", "SOUTH", "SOUTH EAST",
		"EAST", "NORTH EAST", "NORTH"]
	var want_seq := {0: [1, 32, 4, 2], 1: [8, 64, 16, 1], 2: [64, 32, 2, 4]}
	_fsp_slot(2, {"spell_sequences": o_seq, "boulder_order": o_bo,
		"boulder_dialogue": o_bd, "quests": {"_Bridge_Qualified": true}})
	_fsp_start(2).free()
	check(JSON.stringify(SaveGame.spell_sequences) == JSON.stringify(want_seq)
			and SaveGame.boulder_order == o_bo and SaveGame.boulder_dialogue == o_bd
			and SaveGame.has_quest("_Bridge_Qualified")
			and SaveGame.quests.get("_Quest_Puzzles_Set", 0) == 1,
		"fsp_ old save, both puzzles: both kept, latch set")
	var hy_ok := true
	for t in 3:
		hy_ok = hy_ok and _fsp_tablet_text(t) == _fsp_old_hylian(want_seq[t], t)
	check(hy_ok, "fsp_ old save without `spell_hylian`: the tablets keep the Hylian page they showed before")
	SaveGame.save("")
	_fsp_start(2).free()
	hy_ok = true
	for t in 3:
		hy_ok = hy_ok and _fsp_tablet_text(t) == _fsp_old_hylian(want_seq[t], t)
	check(hy_ok and JSON.stringify(SaveGame.spell_sequences) == JSON.stringify(want_seq),
		"fsp_ ... and after re-saving in the new format")
	# 1a1e1f7 wrote a `spell_hylian` it never displayed (and no latch)
	_fsp_slot(2, {"spell_sequences": o_seq, "boulder_order": o_bo, "boulder_dialogue": o_bd,
		"spell_hylian": {"0": ["A", "B", "C", "D"], "1": ["A", "B", "C", "D"], "2": ["A", "B", "C", "D"]}})
	_fsp_start(2).free()
	check(_fsp_tablet_text(0) == _fsp_old_hylian(want_seq[0], 0),
		"fsp_ a save with undisplayed `spell_hylian` words (unlatched) keeps the page the player saw")
	_fsp_slot(2, {"spell_sequences": o_seq})
	_fsp_start(2).free()
	var bo_sorted: Array = SaveGame.boulder_order.duplicate()
	bo_sorted.sort()
	check(JSON.stringify(SaveGame.spell_sequences) == JSON.stringify(want_seq)
			and bo_sorted == [1, 2, 3, 4, 5, 6, 7, 8],
		"fsp_ old save, tablets only: tablets kept, boulder order generated")
	_fsp_slot(2, {"boulder_order": o_bo, "boulder_dialogue": o_bd})
	_fsp_start(2).free()
	check(SaveGame.boulder_order == o_bo and SaveGame.boulder_dialogue == o_bd
			and _fsp_wellformed(4),
		"fsp_ old save, boulder order only: order + clues kept, tablets generated")
	# the same on a rando file: the kept half does not shift the stream, so the
	# generated tablets are the ones a fresh start of this seed gets (:112, :128)
	var rs := {"_Randomize_Item_Locations": 1}
	var rsd := {1: 0x00C0FFEE, 2: 0xFF3F0011}
	_fsp_slot(2, {}, 1, rs, rsd)
	_fsp_start(2).free()
	var fresh_seq := JSON.stringify(SaveGame.spell_sequences)
	_fsp_slot(2, {"boulder_order": o_bo, "boulder_dialogue": o_bd}, 1, rs, rsd)
	_fsp_start(2).free()
	check(SaveGame.boulder_order == o_bo
			and JSON.stringify(SaveGame.spell_sequences) == fresh_seq and _fsp_wellformed(3),
		"fsp_ old rando save, boulder order only: order kept, tablets = the seed's own")
	# pre-Wave-5 loads coerced every `quests` value to true: the course order
	# is gone, so it re-rolls instead of peeling the string "true"
	_fsp_slot(2, {"quests": {"_Target_Game_Order_Set": true,
		"_Target_Game_Order": true, "_Target_Game_Order_Reset": true}})
	_fsp_start(2).free()
	var tg = SaveGame.quests.get("_Target_Game_Order", "")
	check(tg is String and tg.length() == 160
			and SaveGame.quests.get("_Target_Game_Order_Reset", "") is String
			and str(SaveGame.quests.get("_Target_Game_Order_Reset", "")) == str(tg),
		"fsp_ old save holding `_Target_Game_Order: true` loads and gets a valid 160-char order (:131-158)")

	# --- D3: Rando_generate.gml:237-240 and FileSelect_Step.gml:111-128 both
	# run random_set_seed(seed) + new_quest_init_puzzles(3)
	var sdb: Dictionary = SceneLoader.load_json("res://data/spawns.json")
	for c in [[0x00C0FFEE, 1, "_Randomize_Item_Locations"], [0x7A11E57A, 2, "_Randomize_Item_Locations"],
			[0x0BADF00D, 1, "_Randomize_Spell_Locations"], [0, 1, "_Randomize_Item_Locations"]]:
		var rf := FileSelect.new()
		rf.build_visuals = false
		rf.open()
		rf.rando.s[c[2]] = 1
		rf.rando.s["_File_Start_Quest"] = c[1]
		rf.rando.change_seed(2, c[0])
		rf._register_file(2, "RANDO   ")
		rf.free()
		_fsp_start(2).free()
		var qseed: int = c[0] if c[1] == 1 else (int(c[0]) ^ 0xFFFFFFFF)
		var g := RandoGen.new()
		g.apply_settings(SaveGame.file_settings)
		g.generate(c[1], qseed, sdb)
		var same := SaveGame.quest_num == int(c[1]) and _fsp_wellformed(3)
		var got := ""
		for t in 3:
			var hx := ""
			for b in SaveGame.spell_sequence(t):
				hx += "%02X" % int(b)
			got += "%s/%s " % [hx, g.quests("_Spell_Sequence%02X" % (t + 1))]
			same = same and hx == str(g.quests("_Spell_Sequence%02X" % (t + 1)))
		check(same, "fsp_ rando $%08X q%d %s: the tablets ask for exactly the 3-spell sequences the logic checked (game/logic %s)"
			% [c[0], c[1], c[2], got])
	for fn in ["save_2_Rando_Data.txt", "save_2_RandoDungeonTilesetData.txt",
			"save_2_Rando_Spoiler.txt"]:
		DirAccess.remove_absolute(SaveGame.dir + fn)
	RandoData.clear()
	SaveGame.eliminate_slot(2)
	SaveGame.current_slot = 1
	SaveGame.load_save()
	SaveGame.current_slot = slot0
	SaveGame.quest_num = q0
	GmEngineRng.set_seed(0)


## The options menu's steps (update_OptionsMenu.gml and its *_update scripts).
## d_l0__oo__0l_b.gml: 256 steps of pad Up on the right line switch a joke on, and off
## again only after the talk ended in between.
## The start dolls and the lives of a run: FileSelect_register_file.gml:158-176,
## g_Room_Start.gml:531-537, Cutscene_GameEnd_1B_update.gml:865-914.
func _doll_checks() -> void:
	print("== DOLLS: start dolls and lives ==")
	var keep := [SaveGame.current_slot, SaveGame.dolls, SaveGame.start_dolls, Player.lives,
		SaveGame.quest_num, SaveGame.file_settings, SaveGame.file_seeds]
	var setts := {"_Randomize_XP": 1, "_File_Start_Dolls": 4, "_File_Start_Items": 1,
		"_File_Start_Container_HP": 5, "_File_Start_Container_MP": 2}
	var got: Array = []
	for q in [1, 2]:
		SaveGame.register_slot(2, "DOLLS   ", q, setts, {1: 5, 2: 5 ^ 0xFFFFFFFF})
		SaveGame.apply_start_handicaps(2, setts)
		_fsp_start(2)
		got.append([SaveGame.dolls, SaveGame.start_dolls, Player.lives])
	check(got == [[4, 4, 7], [3, 3, 6]],
		"doll_ 4 start dolls: 3 + 4 lives; a quest-2 file gets one less (got %s)" % [got])
	SaveGame.dolls += 1                   # one found on the way
	SaveGame.mark_consumed("_PalcG_29", 8)
	SaveGame.save("")
	SaveGame.start_dolls = 0
	SaveGame.consumed = {}
	SaveGame.load_save()
	check(SaveGame.is_consumed("_PalcG_29", 8) and RandoData.item_acquired("_1UP04"),
		"doll_ what Link took is still gone after the file is loaded")
	check(SaveGame.dolls == 4 and SaveGame.start_dolls == 3, "doll_ both counts are saved")
	_fsp_slot(2, {"dolls": 2, "lives": 5}, 1, setts)
	_fsp_start(2)
	check(SaveGame.dolls == 2 and Player.lives == 5 and not SaveGame.start_doll("_1UP01"),
		"doll_ a file from before keeps its dolls and finds the world's (got %d, %d lives)"
		% [SaveGame.dolls, Player.lives])
	SaveGame.register_slot(2, "DOLLS   ", 1, setts, {1: 5, 2: 5 ^ 0xFFFFFFFF})
	SaveGame.apply_start_handicaps(2, setts)
	SaveGame.current_slot = 2
	SaveGame.load_save()
	SaveGame.quest2_rollover()
	check(SaveGame.quest_num == 2 and SaveGame.start_dolls == 4 and SaveGame.dolls == 4
			and Player.items == 1 and Player.cont_pieces_hp == 15 and Player.cont_pieces_mp == 9,
		"doll_ quest 2 gives the start items, containers (from 3 up) and all the dolls again (got %s)"
		% [[SaveGame.start_dolls, Player.items, Player.cont_pieces_hp, Player.cont_pieces_mp]])
	for fn in [SaveGame.slot_path(2), RandoData.sidecar_path(2)]:
		DirAccess.remove_absolute(fn)
	RandoData.clear()
	SaveGame.current_slot = keep[0]
	SaveGame.dolls = keep[1]
	SaveGame.start_dolls = keep[2]
	Player.lives = keep[3]
	SaveGame.quest_num = keep[4]
	SaveGame.file_settings = keep[5]
	SaveGame.file_seeds = keep[6]


func _joke_checks() -> void:
	print("== the two hidden jokes ==")
	var bagu := "BAGU IS MY<NAME. SHOW<MY NOTE TO<RIVER MAN."
	var error := "I AM<ERROR."
	SecretJokes._held = [0, 0]
	DialogueBox.is_open = true
	for i in 255:
		SecretJokes.step(bagu, true)
	check(not SecretJokes.link_on, "255 steps are not enough")
	SecretJokes.step(bagu, true)
	check(SecretJokes.link_on and not SecretJokes.text_on, "256: Bagu's line scrambles Link")
	for i in 300:
		SecretJokes.step(bagu, true)
	check(SecretJokes.link_on, "no second switch in the same talk")
	DialogueBox.is_open = false
	SecretJokes.step("", false)
	DialogueBox.is_open = true
	for i in 256:
		SecretJokes.step(bagu, true)
	check(not SecretJokes.link_on, "another talk switches it off")
	DialogueBox.is_open = false
	SecretJokes.step("", false)
	DialogueBox.is_open = true
	for i in 256:
		SecretJokes.step(error, true)
	check(SecretJokes.text_on, "Error's line scrambles the letters")
	SecretJokes.text_on = false
	DialogueBox.is_open = false
	for i in 256:
		SecretJokes.step("ASK ERROR<OF RUTO", true)
	check(not SecretJokes.text_on and SecretJokes._held[1] <= 0, "other lines do nothing")
	SecretJokes.sort_costume_poses()
	var costume := [0, 1, 2, 3, 6]
	check(costume.all(func(p): return SecretJokes.link_map[p] in costume),
		"PC_Room_Start.gml:42-80 the costume keeps to its 5 poses")
	check(SecretJokes.CLM[3] == 0 and SecretJokes.CLM.size() == 17, "17 behaviors, IDLE first on the sheet")


## The RANDO OPTIONS page: OptionsMenu_Create.gml:612-762, OptionsMenu_option_is_avail.gml,
## OptionsMenu_RandoOptions_update.gml.
func _rando_page_checks() -> void:
	print("== ro_: the RANDO OPTIONS page ==")
	var kept := [SaveGame.file_settings, RandoData.overlay, RandoData.states,
		SaveGame.current_slot, SaveGame.dir]
	DirAccess.make_dir_recursive_absolute("user://probe_slots/rando_page")
	SaveGame.dir = "user://probe_slots/rando_page/"
	SaveGame.current_slot = 1
	SaveGame.register_slot(1, "PAGE", 1, {})
	SaveGame.file_settings = {}
	RandoData.overlay = {}
	RandoData.states = RandoData.STATE_DEFAULTS.duplicate()
	RandoData._ow_tsrc_cache = {}                  # as at the start of the game
	RandoData._ow_tsrc_key = ""
	var o := OptionsMenu.new()
	var press := func(what: String, n: int) -> void:
		GameInput.pressed = {"down": GameInput.D, "up": GameInput.U, "left": GameInput.L,
			"right": GameInput.R}.get(what, 0)
		GameInput.jump_pressed = what == "a"
		GameInput.other1_pressed = what == "b"
		o.tick()
		GameInput.pressed = 0
		GameInput.jump_pressed = false
		GameInput.other1_pressed = false
		for i in n:
			o.tick()
	press.call("", 0)
	o.open()
	for i in 16:
		o.tick()
	var ids := o._rows().map(func(r): return str(r.id))
	check(bool(o._rows()[ids.find("rando")].get("avail", true)),
		"ro_ RANDO OPTIONS can always be chosen (option_is_avail: no case for it)")
	o.cursor = ids.find("rando")
	press.call("a", 8)
	check(o.page == OptionsMenu.Page.RANDO and o.cursor == 0, "ro_ the page opens on its first row")
	var labels := o._rows().map(func(r): return str(r.label))
	check(labels == ["MARK ITEM LOCATIONS", "ITEM LOCATION HINTS", "KEYSANITY - MAP ITEMS SHOW KEYS",
		"ENEMY RANDO", "DUNGEON GRAPHICS RANDO", "OVERWORLD BIOME RANDO", "ROOM RANDO",
		"PALETTE RANDO", "DUNGEONS REQUIREMENT", "BACK"], "ro_ rows and order (Create:612-762)")
	var avail := func() -> Array: return o._rows().map(func(r): return bool(r.avail))
	check(avail.call() == [false, false, false, false, true, false, true, true, true, true],
		"ro_ a file with nothing randomized: %s" % [avail.call()])
	check(o._rows().map(func(r): return str(r.get("value", ""))) == ["0", "OFF", "OFF", "ON", "OFF",
		"OFF", "OFF", "0", "6", ""], "ro_ the values g_Create.gml:445-630 starts with")
	# the first row is under the cursor though it is dim, and changes all the same
	press.call("left", 8)
	check(RandoData.state("marks") == 2, "ro_ MARK steps down from 0 to 2 (:78-94)")
	press.call("a", 8)
	check(RandoData.state("marks") == 0, "ro_ confirm steps it up, around 3")
	press.call("a", 0)
	press.call("a", 7)
	check(RandoData.state("marks") == 1, "ro_ a press inside the 8 frames is lost (DURATION1)")
	press.call("down", 2)
	check(o.cursor == 4, "ro_ down passes the dim rows (%d)" % o.cursor)
	press.call("down", 2)
	check(o.cursor == 6, "ro_ and the biomes without a biome map (%d)" % o.cursor)
	press.call("right", 8)
	check(RandoData.state("scenes") == 1, "ro_ ROOM RANDO on")
	press.call("left", 8)
	check(RandoData.state("scenes") == 0, "ro_ left switches it as well")
	press.call("down", 2)
	press.call("left", 8)
	check(RandoData.state("palette") == 2, "ro_ PALETTE steps down from 0 to 2")
	RandoData.states = {}
	OptionsMenu.load_prefs()
	check(RandoData.state("palette") == 2 and RandoData.state("marks") == 1
		and RandoData.state("enemies") == 1, "ro_ each change went to the preferences")
	press.call("down", 2)
	press.call("right", 8)
	check(SaveGame.setting("_Crystal_Required_Count", 6) == 0, "ro_ REQUIREMENT: 6 -> 0 (:177-184)")
	press.call("left", 8)
	press.call("left", 8)
	var slot = JSON.parse_string(FileAccess.get_file_as_string(SaveGame.slot_path(1)))
	check(int(slot.file_settings["_Crystal_Required_Count"]) == 5 and str(slot.save_name) == "PAGE",
		"ro_ REQUIREMENT 5 is in the file, the rest of it untouched (:200)")
	press.call("down", 2)
	check(o.cursor == 9, "ro_ BACK is the last row")
	press.call("right", 8)
	check(o.page == OptionsMenu.Page.RANDO, "ro_ right does nothing there")
	press.call("a", 0)
	check(o.page == OptionsMenu.Page.MAIN and o.cursor == ids.find("rando") and o.timer == 8,
		"ro_ BACK: MAIN on its row after 8 frames")
	o.tick()
	for i in 8:
		o.tick()
	press.call("a", 8)
	press.call("b", 8)
	check(o.page == OptionsMenu.Page.MAIN, "ro_ B leaves the page")
	SaveGame.file_settings = {"_Randomize_Item_Locations": 1}
	o.page = OptionsMenu.Page.RANDO
	check(avail.call().slice(0, 4) == [true, true, false, false], "ro_ shuffled items: marks and hints")
	SaveGame.file_settings = {"_Randomize_Key_Locations": 1, "_Randomize_Enemy_Spawner": 1}
	check(avail.call().slice(0, 4) == [true, false, true, true], "ro_ keys: marks and map keys; a spawner: enemies")
	SaveGame.file_settings = {"_Randomize_PBAG_Locations": 1, "_Randomize_Enemy_HP": 1}
	check(avail.call().slice(0, 4) == [true, false, false, false], "ro_ bags: marks; enemy HP: nothing")
	RandoData.overlay = {"_Overworld_TSRC_Randomized": "{\"0420\": 1072}"}
	check(avail.call()[5], "ro_ a biome map: the biomes")
	o.free()
	DirAccess.remove_absolute(OptionsMenu.prefs_path)
	SaveGame.file_settings = kept[0]
	RandoData.overlay = kept[1]
	RandoData.states = kept[2]
	SaveGame.current_slot = kept[3]
	SaveGame.dir = kept[4]


func _opt_checks() -> void:
	print("== opt_: options menu steps ==")
	var keep := [OptionsMenu.snd_vol, OptionsMenu.background_flash, OptionsMenu.dlg_speed,
		OptionsMenu.hud_state, UIFont.game_font, AudioSets.current]
	AudioSets.current = "_Default"
	var o := OptionsMenu.new()
	var idle := func() -> void:
		GameInput.held = 0
		GameInput.held_prev = 0
		GameInput.pressed = 0
		GameInput.pause_pressed = false
		GameInput.jump_pressed = false
		GameInput.magic_pressed = false
		GameInput.other1_pressed = false
		GameInput.keys_pressed.clear()
	# one frame of input, then `n` idle frames
	var press := func(what: String, n: int) -> void:
		idle.call()
		match what:
			"a": GameInput.jump_pressed = true
			"b": GameInput.other1_pressed = true
			"o": GameInput.keys_pressed[KEY_O] = true
			"attack": GameInput.attack_pressed = true
			_:
				var bits: int = {"up": GameInput.U, "down": GameInput.D, "left": GameInput.L,
					"right": GameInput.R}[what]
				GameInput.held = bits
				GameInput.pressed = bits
		o.tick()
		idle.call()
		GameInput.attack_pressed = false
		for i in n:
			o.tick()
	idle.call()
	o.open()
	# OPENING1 1 frame, OPENING_ANIM 2 (timer) + 11, then OPEN1
	var rows_seen := []
	var frames := 0
	while o.sub != OptionsMenu.Sub.OPEN and frames < 40:
		o.tick()
		rows_seen.append(o.win_rows)
		frames += 1
	check(frames == 14 and rows_seen.slice(3) == [0, 2, 4, 6, 8, 10, 12, 14, 16, 18, 20],
		"opt_ opens in 1 + 2 + 11 frames, two rows of tiles a frame (%d, %s)" % [frames, rows_seen])
	o.tick()
	check(o.win_rows == 33 and o.win_clms == 36, "opt_ MAIN is 36 x 33 tiles (Main_CLMS / Main_ROWS)")
	press.call("attack", 0)
	check(o.sub == OptionsMenu.Sub.OPEN, "opt_ the attack button does not close the menu (Backout_requested)")
	# held Up from the first row wraps to the last; the next step waits for the repeat timer
	press.call("up", 3)
	var ids := []
	for r in o._rows():
		ids.append(str(r.id))
	check(o.cursor == ids.size() - 1, "opt_ MAIN wraps upwards (%d)" % o.cursor)
	# volume 0..10, no wrap; 4 frames before the next press counts (DURATION0)
	o.cursor = ids.find("snd")
	OptionsMenu.snd_vol = 9
	press.call("right", 0)
	press.call("right", 3)
	check(OptionsMenu.snd_vol == 10, "opt_ SOUND 9 -> 10")
	press.call("right", 5)
	check(OptionsMenu.snd_vol == 10, "opt_ SOUND stops at 10 (Main_update:117-139)")
	OptionsMenu.snd_vol = 5
	press.call("left", 1)
	press.call("left", 6)
	check(OptionsMenu.snd_vol == 4, "opt_ a press inside the 4 frame wait is lost (%d)" % OptionsMenu.snd_vol)
	# OTHER: 8 frames, the first three rows change with left / right and the confirm button
	o.cursor = ids.find("other")
	press.call("a", 8)
	check(o.page == OptionsMenu.Page.OTHER and o.cursor == 0 and o.timer == 0,
		"opt_ OTHER opens on its first row after 8 frames")
	OptionsMenu.background_flash = 0
	press.call("left", 4)
	check(OptionsMenu.background_flash == 4, "opt_ BACKGROUND FLASH wraps over 5 (Other_update:20-31)")
	press.call("a", 4)
	check(OptionsMenu.background_flash == 0, "opt_ the confirm button steps it up")
	press.call("down", 2)
	OptionsMenu.dlg_speed = 5
	press.call("right", 5)
	check(o.cursor == 1 and OptionsMenu.dlg_speed == 5, "opt_ DIALOGUE SPEED stops at 5")
	press.call("down", 2)
	UIFont.game_font = 0
	press.call("left", 4)
	check(UIFont.game_font == 7, "opt_ GAME FONT wraps over 8")
	UIFont.game_font = 0
	OptionsMenu.hud_state = 0
	for i in o._rows().size():
		if str(o._rows()[i].id) == "hud":
			o.cursor = i
	press.call("left", 7)
	check(OptionsMenu.hud_state == 2 and o.timer == 1, "opt_ HUD wraps and waits 8 frames (DURATION1)")
	o.tick()
	press.call("b", 0)
	check(o.page == OptionsMenu.Page.MAIN and o.cursor == ids.find("other") and o.timer == 4,
		"opt_ back from OTHER: MAIN on the row it was opened from, 4 frames")
	press.call("a", 4)
	# EDIT CONTROLS is the narrow window
	o.cursor = ids.find("controls")
	o.timer = 0
	press.call("a", 9)
	check(o.page == OptionsMenu.Page.CONTROLS and o.win_clms == 29 and o.win_rows == 26,
		"opt_ EDIT CONTROLS is 29 x 26 tiles (InputConfig_CLMS / _ROWS)")
	o.cursor = OptionsMenu.GP_LABELS.find("RIGHT")      # CONTROLLER SLOT is the first row
	press.call("a", 8)
	check(o._editing, "opt_ confirm on a button waits for the new one")
	press.call("b", 0)
	check(o._editing and o.page == OptionsMenu.Page.CONTROLS, "opt_ the pad's B does not cancel it")
	idle.call()
	GameInput.keys_pressed[KEY_ESCAPE] = true
	o.tick()
	idle.call()
	check(not o._editing and o.timer == 8, "opt_ Escape does (InputConfig_update)")
	for i in 8:
		o.tick()
	press.call("b", 8)
	check(o.page == OptionsMenu.Page.MAIN and o.cursor == ids.find("controls"), "opt_ B leaves the page")
	# closing: CLOSING1 1, CLOSING_ANIM 11 -> 0 and one more, CLOSING3 1
	press.call("o", 0)
	check(o.sub == OptionsMenu.Sub.CLOSING1, "opt_ the O key closes from any page")
	frames = 0
	while o.is_open() and frames < 40:
		o.tick()
		frames += 1
	check(frames == 14, "opt_ closes in 1 + 12 + 1 frames (%d)" % frames)
	o.free()
	OptionsMenu.snd_vol = keep[0]
	OptionsMenu.background_flash = keep[1]
	OptionsMenu.dlg_speed = keep[2]
	OptionsMenu.hud_state = keep[3]
	UIFont.game_font = keep[4]
	AudioSets.current = keep[5]
	idle.call()


## One press of A (or B) in the pause menu: [page, frames of delay, frames of resizing].
func _pause_turn(d: MenuDirector, pm: PauseMenu, p: Player, a: bool) -> Array:
	GameInput.jump_pressed = a
	GameInput.attack_pressed = not a
	d.tick(p)
	GameInput.jump_pressed = false
	GameInput.attack_pressed = false
	var delay := 0
	while pm._timer > 0 and delay < 9:
		d.tick(p)
		delay += 1
	var n := 0
	while pm.menu_state == 4 and n < 15:
		d.tick(p)
		n += 1
	return [pm.tab, delay, n]


## HUD_Step.gml:8-82: next-level icon, spell readout, its colours.
func _w5i_hud() -> void:
	var keep := [Player.xp, Player.xp_next, Player.atk_level, Player.level_mag, Player.level_lif,
		Player.mp, Player.spells_learned, Player.spells_active, Player.spell_history.duplicate()]
	var icons := []
	for i in 3:
		Player.xp_next = Player.xp_next_for(i)
		var same := false
		for j in i:
			same = same or Player.xp_next_for(j) == Player.xp_next
		icons.append(HUD.next_icon() == ["icon_atk", "icon_mag", "icon_lif"][i] or same)
	Player.xp_next = -5
	check(icons == [true, true, true] and HUD.next_icon() == "",
		"w5i_ the NEXT icon is the first stat whose threshold is f.xpNext")
	Player.spells_learned = 0
	Player.spell_history = [1]
	var none: Array = HUD.spell_label(1, 0)
	Player.spells_learned = 255
	Player.spells_active = 0
	Player.mp = 999
	var queued: Array = HUD.spell_label(4, 0)
	var idle: Array = HUD.spell_label(0, 0)
	var after: Array = HUD.spell_label(0, 32)
	check(none == ["...", []] and queued == [PauseMenu.spell_name(4), []] and idle == ["...", []]
			and after == [PauseMenu.spell_name(1), HUD.FLASH_COLS[3]],
		"w5i_ spell readout: queued, none, the last cast for 32 frames (got %s, %s, %s, %s)" % [none, queued, idle, after])
	Player.mp = 0
	var poor: Array = HUD.spell_indicator(4)
	Player.mp = 999
	Player.spells_active = 4
	var active: Array = HUD.spell_indicator(4)
	check(poor == [Color("#2038EC"), Color("#D82800")] and active == [Color("#D82800"), Color("#FCFCFC")],
		"w5i_ spell name colours: too little magic, already active")
	Player.xp = keep[0]
	Player.xp_next = keep[1]
	Player.atk_level = keep[2]
	Player.level_mag = keep[3]
	Player.level_lif = keep[4]
	Player.mp = keep[5]
	Player.spells_learned = keep[6]
	Player.spells_active = keep[7]
	Player.spell_history = keep[8]


# ------------------------- the randomizer's file select screens ------------------------
## The elements of `els` of kind `t` as "x,y,s", in drawing order.
func _fsr2_list(els: Array, t: String) -> Array:
	var out := []
	for e in els:
		if e.t == t:
			out.append("%d,%d,%s" % [e.x, e.y, e.get("s", "")])
	return out


func _fsr2_find(els: Array, x: int, y: int, s := "") -> Dictionary:
	for e in els:
		if e.x == x and e.y == y and (s.is_empty() or e.get("s", "") == s):
			return e
	return {}


## Presses `keys` for one frame of the editor: L R U D as pad bits, a = Jump, s = Start,
## e = Select, b = Back.
func _fsr2_press(fs: FileSelect, keys: String) -> bool:
	GameInput.pressed = 0
	for k in {"L": GameInput.L, "R": GameInput.R, "U": GameInput.U, "D": GameInput.D}:
		if k in keys:
			GameInput.pressed |= {"L": GameInput.L, "R": GameInput.R, "U": GameInput.U,
				"D": GameInput.D}[k]
	GameInput.jump_pressed = "a" in keys
	GameInput.pause_pressed = "s" in keys
	GameInput.magic_pressed = "e" in keys
	GameInput.other1_pressed = "b" in keys
	var stay := fs.rando.tick(fs)
	GameInput.pressed = 0
	GameInput.jump_pressed = false
	GameInput.pause_pressed = false
	GameInput.magic_pressed = false
	GameInput.other1_pressed = false
	return stay


## Presses `key` until the cursor is back where it was: the rows it stopped on.
func _fsr2_walk(fs: FileSelect, key: String) -> Array:
	var out := []
	var first := fs.rando.cursor()
	for i in 20:
		_fsr2_press(fs, key)
		out.append(fs.rando.cursor())
		if fs.rando.cursor() == first:
			break
	return out


func _fsr2_checks() -> void:
	var fs := FileSelect.new()
	fs.build_visuals = false
	fs.open()
	var r: FileSelectRando = fs.rando
	var F := FileSelectRando
	r.file_num = 1

	# Rando_draw_seed.gml: $5CE109F2 is nibbles 5 C E 1 0 9 F 2, and dl_rando_seed_SPRITES
	# (g_Create:3691-3711) has CROSS SHIELD PENDANT GLOVE CANDLE FLOWER SWORD RAFT there;
	# x steps 8 + pad.
	check(_fsr2_list(RandoUI.seed_icons(100, 50, 0x5CE109F2), "spr") == [
		"100,50,spr_Item_Cross_1a_1", "112,50,spr_Item_Shield_2a_2",
		"124,50,spr_Item_Necklace", "136,50,spr_Item_Glove", "148,50,spr_Item_Candle",
		"160,50,spr_Item_Flower_1a", "172,50,spr_Item_Sword_1a_3", "184,50,spr_Item_Raft"],
		"fsr_ seed $5CE109F2 as icons (Rando_draw_seed.gml)")
	var all := RandoUI.seed_icons(0, 0, 0x34678ABD, 2)
	check(_fsr2_list(all, "spr") == ["0,0,spr_Item_Boots", "10,0,spr_Item_Flute",
		"20,0,spr_Item_Hammer", "30,0,spr_Item_Bracelet_1b", "40,0,spr_Item_Mirror",
		"50,0,spr_Item_Book_1b", "60,0,spr_Item_Meat_1a", "70,0,spr_Item_Skull_key_1a_1"],
		"fsr_ the other eight icons, pad 2 (build_surfaces_2.gml:118)")
	for n in RandoUI.SEED_SPRITES + ["spr_Crystal_1a", "spr_Bot2_Norm", "spr_Bot_Eyes_1a_1",
			"spr_arrow_6_up", "spr_Menu_Sword_icon_1a", "spr_menu_bottle_icon",
			"spr_Menu_Heart_icon_1a"]:
		check(ResourceLoader.exists(RandoUI.sprite_path(n)), "fsr_ sprite %s" % n)

	# draw_text_plus.gml: words of 6 px from x 2, a word that would reach 126 wraps, lines
	# of 8 px, "{" ends a line; it gives back the last line + 6
	var w := []
	var wy := RandoUI.wrapped(w, 2, 126, 10, "ENEMY XP AND PBAG XP VARIATION:{-25% TO +25%",
		RandoUI.FONT2, RandoUI.MENU1)
	check(_fsr2_list(w, "text") == ["2,10,ENEMY", "38,10,XP", "56,10,AND", "80,10,PBAG",
		"110,10,XP", "2,18,VARIATION:", "2,26,-25%", "32,26,TO", "50,26,+25%"] and wy == 32,
		"fsr_ text wraps as draw_text_plus.gml %s" % [_fsr2_list(w, "text")])

	# --- the pages: one row, its value and BACK, the fairy, the cursor's order ---
	r.change_seed(1, 0x5CE109F2)
	var els := r.layout()
	check(not _fsr2_find(els, 184, 16, "RANDO SETTINGS").is_empty()
		and _fsr2_find(els, 128, 16).t == "bar" and _fsr2_find(els, 304, 16).t == "bar",
		"fsr_ title at (184,16) between two bars (Draw_Rando.gml:16-60)")
	check(_fsr2_find(els, 146, 112, "ITEMS").pal == RandoUI.MENU1
		and _fsr2_find(els, 312, 112, "OFF").pal == RandoUI.DARK3
		and _fsr2_find(els, 146, 122, "SPELLS").pal == RandoUI.MENU2
		and not _fsr2_find(els, 146, 186, "SEED").is_empty()
		and not _fsr2_find(els, 146, 202, "DONE").is_empty()
		and not _fsr2_find(els, 186, 189, "spr_Item_Cross_1a_1").is_empty()
		and not _fsr2_find(els, 270, 189, "spr_Item_Raft").is_empty(),
		"fsr_ MAIN page: rows of 10 px from 112, SEED 186 with its icons, DONE 202")
	check(r.fairy_pos() == Vector2i(138, 115), "fsr_ MAIN fairy (udp.gml:62-70)")
	check(not _fsr2_find(els, 2, 18, "-".repeat(20)).is_empty()
		and not _fsr2_find(els, 2, 10, "ITEMS").is_empty()
		and not _fsr2_find(els, 2, 26, "ITEM").is_empty(),
		"fsr_ description: label 10, line 18, text 26 (Draw_Rando.gml:467-546)")
	check(_fsr2_walk(fs, "D") == [1, 2, 3, 4, 5, 6, 7, 8, 0]
		and _fsr2_walk(fs, "U") == [8, 7, 6, 5, 4, 3, 2, 1, 0], "fsr_ MAIN cursor order")
	_fsr2_press(fs, "R")
	check(r.state == F.ST_MAIN, "fsr_ Right does not open a page (MAIN_update)")

	_fsr2_press(fs, "a")
	els = r.layout()
	check(r.state == F.ST_ITEM and not _fsr2_find(els, 146, 186, "BACK").is_empty()
		and _fsr2_find(els, 146, 122, "PBAGS").pal == RandoUI.DARK3
		and _fsr2_find(els, 318, 142, "NO").pal == RandoUI.DARK3
		and _fsr2_find(els, 324, 152, "0").pal == RandoUI.DARK3,
		"fsr_ ITEM page: BACK 186, rows dark while GENERAL ITEMS is off")
	check(_fsr2_walk(fs, "D") == [7, 0], "fsr_ ITEM cursor passes over the rows that are off")
	_fsr2_press(fs, "a")
	check(_fsr2_walk(fs, "e") == [1, 2, 3, 4, 5, 6, 7, 0]
		and _fsr2_find(r.layout(), 318, 112, "ON").pal == RandoUI.MENU1,
		"fsr_ ITEM cursor with GENERAL ITEMS on (Select = down)")
	# ITEM_update.gml:62-103, :122-135
	r.cursors[F.ST_ITEM] = 6
	_fsr2_press(fs, "L")
	_fsr2_press(fs, "L")
	check(int(r.s["_Zelda_Hint"]) == 2
		and not _fsr2_find(r.layout(), 294, 172, "ALLKEY").is_empty(),
		"fsr_ ZELDA HINT left twice = ALLKEY at x 294")
	r.cursors[F.ST_ITEM] = 2
	_fsr2_press(fs, "s")
	check(int(r.s["_Zelda_Hint"]) == 1, "fsr_ KEY-SANITY on: ALLKEY hint becomes FLUTE")
	r.cursors[F.ST_ITEM] = 6
	_fsr2_press(fs, "R")
	check(int(r.s["_Zelda_Hint"]) == 3, "fsr_ ZELDA HINT passes over ALLKEY with KEY-SANITY")
	r.cursors[F.ST_ITEM] = 4
	_fsr2_press(fs, "R")
	_fsr2_press(fs, "R")
	r.init_settings()
	check(int(r.s["_DarkRoom_Difficulty"]) == 0, "fsr_ DARK ROOM shows 0 after a reset")
	r.cursors[F.ST_ITEM] = 4
	_fsr2_press(fs, "L")
	check(int(r.s["_DarkRoom_Difficulty"]) == 1,
		"fsr_ but steps on from its old 2 (init_rando_settings leaves the variable)")
	_fsr2_press(fs, "b")
	check(r.state == F.ST_MAIN and r.cursor() == 0, "fsr_ Back to MAIN, cursor kept")

	# [MAIN row, page, a row's label and its y, value x, BACK's y, rows]
	for p in [[1, F.ST_SPELL, "SPELL COSTS", 124, 312, 140, 3],
			[2, F.ST_ENEMY, "ENEMY SPAWNERS", 136, 312, 188, 7],
			[3, F.ST_DUNGEON, "SHUFFLE TOWN LOCATIONS", 136, 312, 164, 5],
			[6, F.ST_OTHER, "START QUEST", 148, 324, 260, 13]]:
		r.state = F.ST_MAIN
		r.cursors[F.ST_MAIN] = p[0]
		_fsr2_press(fs, "s")
		els = r.layout()
		var order := range(1, p[6]) + [0]
		check(r.state == p[1] and not _fsr2_find(els, 146, p[3], p[2]).is_empty()
			and not _fsr2_find(els, p[4], p[3]).is_empty()
			and not _fsr2_find(els, 146, p[5], "BACK").is_empty()
			and r.fairy_pos() == Vector2i(138, 115) and _fsr2_walk(fs, "D") == order,
			"fsr_ page %s: row at y %d, value x %d, BACK %d, cursor order" % [p[2], p[3], p[4], p[5]])
		_fsr2_press(fs, "U")
		check(_fsr2_press(fs, "a") and r.state == F.ST_MAIN, "fsr_ BACK row leaves %s" % p[2])

	# --- OTHER: ITEMS, SPELLS, SKILLS, REQUIRE ---
	r.state = F.ST_OTHER
	r.cursors[F.ST_OTHER] = 7
	_fsr2_press(fs, "a")
	els = r.layout()
	check(r.other_state == F.OTH_ITEMS
		and _fsr2_find(els, 164, 128, "spr_Item_Candle").pal == RandoUI.DARK0
		and not _fsr2_find(els, 164, 143, "spr_arrow_6_up").is_empty()
		and not _fsr2_find(els, 320, 128, "spr_Item_Map_2b").is_empty()
		and _fsr2_find(els, 357, 112, "3").pal == RandoUI.DARK0
		and not _fsr2_find(els, 160, 156, "BACK").is_empty()
		and r.fairy_pos() == Vector2i(153, 131), "fsr_ START ITEMS strip (RandoState_OTHER.gml)")
	_fsr2_press(fs, "D")
	check(r.cursor() == 0 and int(r.s["_File_Start_CANDLE"]) == 1
		and _fsr2_find(r.layout(), 164, 128, "spr_Item_Candle").pal == RandoUI.ORG,
		"fsr_ Down switches the item, it does not move the cursor")
	_fsr2_press(fs, "L")
	_fsr2_press(fs, "U")
	_fsr2_press(fs, "a")
	_fsr2_press(fs, "a")
	check(r.item_cursor == 13 and int(r.s["_File_Start_Container_MP"]) == 2,
		"fsr_ Left wraps to MAGIC; Up counts up, Jump down: 3+1-2")
	_fsr2_press(fs, "e")
	check(r.cursor() == 1 and r.fairy_pos() == Vector2i(153, 159), "fsr_ Select goes to BACK")
	_fsr2_press(fs, "a")
	check(r.other_state == F.OTH_MAIN and r.cursors[F.ST_OTHER] == 7, "fsr_ back to OTHER")

	r.cursors[F.ST_OTHER] = 8
	_fsr2_press(fs, "a")
	check(_fsr2_walk(fs, "D") == [1, 2, 3, 4, 5, 6, 7, 8, 0], "fsr_ START SPELLS cursor order")
	_fsr2_press(fs, "a")
	var sp0 := int(r.s["_File_Start_PROTECT"])
	_fsr2_press(fs, "s")
	els = r.layout()
	check(sp0 == 0 and int(r.s["_File_Start_PROTECT"]) == 1
		and not _fsr2_find(els, 160, 112, "PROTECT").is_empty()
		and not _fsr2_find(els, 318, 112, "ON").is_empty()
		and not _fsr2_find(els, 160, 212, "BACK").is_empty()
		and r.fairy_pos() == Vector2i(152, 115), "fsr_ START SPELLS: Start switches, Jump does not")
	_fsr2_press(fs, "b")

	r.cursors[F.ST_OTHER] = 9
	_fsr2_press(fs, "a")
	els = r.layout()
	check(_fsr2_find(els, 154, 128).pose == 8 and _fsr2_find(els, 154, 168).pose == 9
		and _fsr2_find(els, 154, 128).pal == RandoUI.DARK1
		and not _fsr2_find(els, 146, 192, "BACK").is_empty()
		and r.fairy_pos() == Vector2i(138, 131) and _fsr2_walk(fs, "D") == [1, 2, 0],
		"fsr_ START SKILLS: Link in his two stabs, BACK 192")
	_fsr2_press(fs, "b")

	r.cursors[F.ST_OTHER] = 10
	_fsr2_press(fs, "a")
	els = r.layout()
	check(not _fsr2_find(els, 165, 116, "spr_Crystal_1a").is_empty()
		and not _fsr2_find(els, 192, 113, "6").is_empty()
		and not _fsr2_find(els, 168, 128, "spr_Bot2_Norm").is_empty()
		and _fsr2_find(els, 167, 131).t == "rect"
		and not _fsr2_find(els, 192, 128, "12").is_empty()
		and not _fsr2_find(els, 160, 148, "BACK").is_empty()
		and r.fairy_pos() == Vector2i(153, 115), "fsr_ ADJUST REQUIREMENTS page")
	_fsr2_press(fs, "s")
	_fsr2_press(fs, "D")
	_fsr2_press(fs, "s")
	check(int(r.s["_Crystal_Required_Count"]) == 0 and int(r.s["_Kakusu_Required_Count"]) == 11,
		"fsr_ Start: crystals 6 -> 0, slimes 12 -> 11 (REQUIRE_update.gml)")
	_fsr2_press(fs, "R")
	_fsr2_press(fs, "R")
	check(int(r.s["_Kakusu_Required_Count"]) == 1, "fsr_ slimes wrap 12 -> 1")
	_fsr2_press(fs, "b")
	_fsr2_press(fs, "b")

	# --- SEED ---
	r.cursors[F.ST_MAIN] = 7
	_fsr2_press(fs, "a")
	els = r.layout()
	check(r.state == F.ST_SEED and _fsr2_walk(fs, "D") == [1, 2, 0]
		and not _fsr2_find(els, 160, 128, "NEW SEED").is_empty()
		and not _fsr2_find(els, 160, 148, "BACK").is_empty()
		and not _fsr2_find(els, 244, 117, "spr_Item_Cross_1a_1").is_empty()
		and r.fairy_pos() == Vector2i(152, 115), "fsr_ SEED page")
	_fsr2_press(fs, "a")
	_fsr2_press(fs, "D")
	check(r.file_seed(1, 1) == 0x6CE109F2 and r.file_seed(1, 2) == 0x931EF60D,
		"fsr_ seed edit: Down raises the first nibble, quest 2 is the inverse")
	_fsr2_press(fs, "L")
	_fsr2_press(fs, "U")
	_fsr2_press(fs, "U")
	_fsr2_press(fs, "U")
	els = r.layout()
	check(r.file_seed(1, 1) == 0x6CE109FF and _fsr2_find(els, 160, 128).pal == RandoUI.DARK3
		and not _fsr2_find(els, 328, 132, "spr_arrow_6_up").is_empty(),
		"fsr_ seed edit: Left wraps to the last nibble, Up lowers it round 0")
	_fsr2_press(fs, "s")
	check(not r.seed_edit and r.state == F.ST_SEED, "fsr_ Start ends the edit")
	_fsr2_press(fs, "D")
	_fsr2_press(fs, "s")
	check(r.cursor() == 0 and r.file_seed(1, 1) != 0x6CE109FF
		and r.file_seed(1, 2) == (r.file_seed(1, 1) ^ 0xFFFFFFFF),
		"fsr_ NEW SEED: another seed, cursor back on EDIT SEED")
	_fsr2_press(fs, "b")
	check(not _fsr2_press(fs, "b"), "fsr_ Back on MAIN leaves the editor")

	# FileSelect_Rando_is_on.gml
	r.init_settings()
	r.s["_Randomize_PBAG_Locations"] = 1
	r.s["_Randomize_Dungeon_Locations"] = 1
	check(not r.is_on(), "fsr_ PBAGS and dungeon places count as off without GENERAL ITEMS")
	r.s["_Randomize_Item_Locations"] = 1
	check(r.is_on() and r.is_on(0) and r.is_on(3) and not r.is_on(1), "fsr_ and on with it")

	# REGISTER row, and a name being typed that lives through the RANDO pages
	fs.register_file_num = 1
	r.change_seed(1, 0x5CE109F2)
	els = fs.register_rando_row()
	check(not _fsr2_find(els, 256, 130, "ON").is_empty()
		and not _fsr2_find(els, 280, 133, "spr_Item_Cross_1a_1").is_empty(),
		"fsr_ REGISTER: ON (256,130), seed icons from (280,133) (Draw.gml:98-117)")
	check(FileSelect.names_pos(FileSelect.STATE_RANDO) == Vector2i(208, 40),
		"fsr_ RANDO pages keep the names, 16 px higher (Step.gml:391)")
	fs.state = FileSelect.STATE_REGISTER
	fs.state_previous = FileSelect.STATE_MAIN
	fs.covered = false
	fs.names[0] = "LINK    "
	fs.register_cursor = FileSelect.ROW_RANDO
	GameInput.jump_pressed = true
	fs._register_update()
	GameInput.jump_pressed = false
	check(fs.state == FileSelect.STATE_REGISTER, "fsr_ Jump does not open RANDO, Start does")
	GameInput.pause_pressed = true
	fs._register_update()
	GameInput.pause_pressed = false
	check(fs.state == FileSelect.STATE_NULL and fs.cue_change_state == 13
		and fs.cue_cover_start == 10 and fs.cue_cover_stop == 14,
		"fsr_ to RANDO with the 1B cues (Register_update.gml:62-64)")
	for i in 16:
		fs.tick()
	check(fs.state == FileSelect.STATE_RANDO and fs.names[0] == "LINK    ",
		"fsr_ in RANDO, the name kept")
	GameInput.other1_pressed = true
	fs.tick()
	GameInput.other1_pressed = false
	for i in 8:
		fs.tick()
	check(fs.state == FileSelect.STATE_REGISTER and fs.names[0] == "LINK    "
		and fs.rando.is_on(), "fsr_ back on REGISTER: name and settings kept (Step.gml:49-76)")
	_fsr2_panel(fs)
	fs.free()
	_fsr2_entry()
	_fsr2_rando_file()


## The entry cover: FileSelect_Room_Start.gml:176 timer1 = 9, less the length of each frame
## (Step.gml:45-65), or counter1 == 9 (Step.gml:252), whichever is first.
func _fsr2_entry() -> void:
	# [frame lengths, the later ones being 1; the step that lifts the cover]
	for c in [[[1.0], 9], [[0.5, 0.5], 9], [[3.0], 7], [[4.0, 2.5], 5], [[20.0], 1]]:
		var fs := FileSelect.new()
		fs.build_visuals = false
		fs.open()
		var n := 0
		while fs.covered and n < 20:
			fs.step(c[0][n] if n < c[0].size() else 1.0)
			n += 1
		check(n == c[1] and fs.state == FileSelect.STATE_MAIN and fs.cue_change_state == -1,
			"fsr_ entry frames %s: cover off and MAIN on step %d (got %d)" % [c[0], c[1], n])
		var again := false
		for i in 20:
			fs.step(1.0)
			again = again or fs.covered
		check(not again and fs.state == FileSelect.STATE_MAIN, "fsr_ and it stays off")
		fs.free()


## FileSelect_register_file.gml:22-40: any one of these 18 settings makes a rando file, and
## nothing else does.
func _fsr2_rando_file() -> void:
	var gm := ["_Randomize_Palette", "_Randomize_Dungeon_Tileset_", "_Randomize_Item_Locations",
			"_Randomize_PBAG_Locations", "_Randomize_Skill_Locations",
			"_Randomize_Spell_Locations", "_Randomize_Spell_Cost", "_Randomize_Enemy_Method",
			"_Randomize_Enemy_Spawner", "_Randomize_Enemy_ENIGMA", "_Randomize_Enemy_HP",
			"_Randomize_Enemy_Damage", "_Randomize_Dungeon_Room",
			"_Randomize_Dungeon_Locations", "_Randomize_Dungeon_Boss",
			"_Randomize_Town_Locations", "_Randomize_Level_Cost", "_Randomize_XP"]
	var got := []
	var r := FileSelectRando.new()
	for k in FileSelectRando.DEFAULTS:
		r.init_settings()
		r.s[k] = int(r.s[k]) + 1
		if r.rando_on():
			got.append(k)
	gm.sort()
	got.sort()
	check(gm.size() == 18 and got == gm, "fsr_ the 18 settings of _RANDO_ON, one by one %s" % [got])


## FileSelect_build_surfaces_2.gml with a file whose panel was worked out by hand.
func _fsr2_panel(fs: FileSelect) -> void:
	var st: Dictionary = FileSelectRando.DEFAULTS.duplicate()
	st.merge({"_Randomize_Item_Locations": 1, "_LimitObscure": 1, "_Item_Location_Hint": 1,
		"_Zelda_Hint": 3, "_Randomize_Key_Locations": 1, "_Randomize_Spell_Cost": 1,
		"_Randomize_Enemy_Method": 2, "_Randomize_Enemy_Difficulty": 4,
		"_Randomize_Enemy_HP": 1, "_Randomize_XP": 1, "_Crystal_Required_Count": 4,
		"_File_Start_Level_Attack": 3, "_File_Start_Items": 1 | 32768,
		"_File_Start_Container_HP": 5, "_File_Start_Dolls": 2, "_File_Start_STABUP": 1}, true)
	var els := RandoInfo.layout("LINK    ", st, 0x5CE109F2)
	var left := []
	var right := []
	for e in _fsr2_list(els, "text"):
		(left if int(e.get_slice(",", 0)) < 240 else right).append(e)
	# y: 27 seed, 35, item title 45, lines of 7, then +4 a part and 9 to each title
	check(left == ["2,8,LINK     - RANDO INFO", "2,15," + "-".repeat(21), "2,27,SEED:",
		"28,45,_ITEM RANDO_", "2,52,LIMIT OBSCURE LOCAT..", "2,59,DARKROOM DIFFICULTY:0",
		"2,66,ITEM LOCATION HINTS", "2,73,ZELDA HINT: JUMP TOWN", "2,80,SHUFFLE POOL:",
		"2,87, ITEM LOCATIONS", "2,94, KEY LOCATIONS", "25,107,_SPELL RANDO_",
		"2,114,SPELL COSTS", "25,135,_ENEMY RANDO_", "2,142,ENEMY DIFFICULTY: 4",
		"2,149,ENEMY TYPES", "2,156,HP AMOUNTS"], "fsr_ panel, left side %s" % [left])
	# 26 title, 33 XP, 47 title, 58 counts, 73 title, 82 quest, 92 levels, 107 items,
	# 123 strip, 142 containers, 166 skills. Containers: heart at 362, "*" 354+17, number +8;
	# magic at 392+8, "*" 392+15, number +8; doll at 430+4, "*" 430+9, number +8
	check(right == ["354,8,LINK     - RANDO INFO", "354,15," + "-".repeat(21),
		"371,26,_VARIOUS RANDO_", "354,33,XP AMOUNTS", "374,47,_REQUIREMENTS_",
		"362,58,*", "370,58,4", "403,58,*", "411,58,12", "368,73,_START SETTINGS_",
		"354,82,QUEST:", "394,82,1", "354,92,LEVELS:", "408,92,3", "428,92,1", "448,92,1",
		"354,107,ITEMS:", "371,140,*", "379,140,5", "407,140,*", "415,140,3", "439,140,*",
		"447,140,2", "354,166,START SKILLS:"], "fsr_ panel, right side %s" % [right])
	check(not _fsr2_find(els, 38, 30, "spr_Item_Cross_1a_1").is_empty()
		and not _fsr2_find(els, 108, 30, "spr_Item_Raft").is_empty(), "fsr_ panel seed icons")
	# CANDLE 358, then 12 px a step, SWORD and FEATHER 1 px less, MAP2 10 after MAP1
	check(_fsr2_find(els, 358, 123, "spr_Item_Candle").pal == RandoUI.ORG
		and _fsr2_find(els, 370, 123, "spr_Item_Flute").pal == RandoUI.DARK0
		and _fsr2_find(els, 429, 123, "spr_Item_Sword_1a_3").pal == RandoUI.ORG
		and _fsr2_find(els, 440, 123, "spr_Item_Feather_1a").pal == RandoUI.DARK0
		and _fsr2_find(els, 464, 123, "spr_Item_Map_2a").pal == RandoUI.DARK0
		and not _fsr2_find(els, 474, 123, "spr_Item_Map_2b").is_empty(), "fsr_ panel start items")
	check(_fsr2_find(els, 362, 142).pal == RandoUI.RED
		and _fsr2_find(els, 400, 142).pal == RandoUI.DARK0
		and _fsr2_find(els, 434, 142).pal == RandoUI.PC1
		and _fsr2_find(els, 442, 169).pal == RandoUI.DARK0
		and _fsr2_find(els, 464, 169).pal == RandoUI.PC1, "fsr_ panel containers, dolls, skills")
	# only the file under the cursor shows a panel, and only a rando file has one
	fs.rando_infos = [{}, st, {}]
	fs.main_cursor = 0
	check(fs.rando_info().is_empty(), "fsr_ no panel for a file without rando settings")
	fs.main_cursor = 1
	check(not fs.rando_info().is_empty(), "fsr_ a panel for the rando file")
	fs.main_cursor = 3
	check(fs.rando_info().is_empty(), "fsr_ no panel on REGISTER YOUR NAME")


## A room with the tower door of _TownB_41, as main.gd keeps doors.
class TfRoom extends Node2D:
	var current_room := "_TownB_41"
	var current_town := "_Bulblin"
	var opened_exits := {}
	func _find_exit(_room: String, _nm: String) -> Dictionary:
		return {"name": "_TownB_4100", "type": 16, "x": 22, "y": 23, "w": 2, "h": 4,
			"open": 0, "pal_idx": "BGR4"}
	func _exit_open_live(ex: Dictionary) -> bool:
		return opened_exits.has(ex.name)
	func _bgr_material(_pal: String) -> Material:
		return null


func _townsfolk_checks() -> void:
	print("== tf_: townspeople ==")
	var keep := [SaveGame.quests, SaveGame.quest_num, Player.hp, Player.spells_active,
		GameObj.gcounter0, GameInput.attack_pressed, DialogueBox.is_open]
	SaveGame.quests = {}
	GameInput.attack_pressed = false
	var clm := PackedInt32Array()
	clm.resize(40 * 40)
	for x in 40:
		clm[25 * 40 + x] = 2                       # one-way ground, row 25
		clm[30 * 40 + x] = 1

	# NPC_init2.gml:165-172: get_ground_y(x, yt, 1, yt, 3) - hh -> 25 * 8 - 32
	var man := NPC.make("NPC_3", "_TownA_7", 1, "", "Jack", 1)
	man.solid = clm
	man.solid_w = 40
	man.solid_h = 40
	man.place_px(80, 160)
	check(man.is_crosser and man.yt == 168, "tf_ a passer-by stands on one-way ground (got %d)" % man.yt)
	man.free()

	# update_Dialogue.gml:590-601 only sets g.StatRestore_timer_hp: the refill outlives the healer
	Player.hp = Player.HP_MAX - 10
	Player.restore_timer_hp = 0
	Player.restore_timer_mp = 0
	var healer := NPC.new()
	healer.house_effect = "life"
	healer._arm_stat_restore()
	healer.free()
	for i in 10:                                       # 5 odd counts x 2
		GameObj.gcounter0 = i
		Player.update_stat_restore()
	check(Player.hp == Player.HP_MAX and Player.restore_timer_hp == 0,
		"tf_ the refill goes on when the healer is gone")

	# update_Dialogue.gml:642-664 and NPC_init2.gml:264-277, the $8 Scroblin
	# (nothing is inside the tree during _init: _press_closes_box is left to the running game)
	var room := TfRoom.new()
	get_root().add_child(room)
	var scrob := NPC.make("NPC_9", "_TownB_41", 1, "09_40_", "", 8)
	room.add_child(scrob)
	scrob._scroblin_opens()
	check(room.opened_exits.is_empty(), "tf_ Scroblin: no door before the Bulblin has told")
	SaveGame.quests["_Scroblin_Open_Path"] = true      # as older files hold it
	scrob._scroblin_opens()
	check(room.opened_exits.has("_TownB_4100") and SaveGame._quest_int("_Scroblin_Open_Path") == 2,
		"tf_ Scroblin: the press that ends his page opens <room>00 and sets the flag to 2")
	# Exit_draw.gml:1-8: yb = (23 + 4) * 8 + 1 = 217 -> ((217 - 20) >> 2 << 2) - 20 = 176
	var door: Sprite2D = null
	for c in scrob.get_children():
		if c is Sprite2D:
			door = c
	check(door != null and door.top_level and door.position == Vector2(176, 176), "tf_ Scroblin: the doorway is drawn")
	# update_Dialogue_1a.gml:186-198 writes 1 only over nothing
	var bulb := NPC.make("NPC_9", "_TownB_41", 1, "09_41_", "", 15)
	bulb.talked_to_count = 7
	check(bulb._pick_ver_npc9() == "C" and SaveGame._quest_int("_Scroblin_Open_Path") == 2,
		"tf_ the Bulblin leaves an opened door open")
	SaveGame.quests = {}
	bulb._pick_ver_npc9()
	check(SaveGame._quest_int("_Scroblin_Open_Path") == 1, "tf_ ... and tells of it otherwise")
	bulb.free()
	scrob.free()
	room.opened_exits = {}
	SaveGame.quests["_Scroblin_Open_Path"] = 2
	scrob = NPC.make("NPC_9", "_TownB_41", 1, "09_40_", "", 8)
	room.add_child(scrob)
	scrob._ready()
	check(room.opened_exits.has("_TownB_4100"), "tf_ Scroblin: open at the next visit")

	# Zelda_update.gml:41-52; body row 45 = 8,26 17x5 (init_body_hb_data.gml:170-177)
	SaveGame.quest_num = 1
	var pl := Player.new()
	pl.xl = 40
	pl.yt = 40
	var z := ZeldaNPC.new()
	z.setup(false, null)
	z.place_px(100, 136)
	room.add_child(z)
	pl.live = true
	pl._ab = 4
	var bounces := func(at: Rect2, n: int) -> Array:
		pl._hb_sword = at
		var out := []
		for i in n:
			pl.vspd = 7
			z.tick(pl)
			out.append(int(pl.vspd != 7))
		return out
	check(bounces.call(Rect2(112, 145, 4, 16), 2) == [0, 0], "tf_ no bounce off the air above the sleeper")
	check(bounces.call(Rect2(112, 145, 4, 18), 4) == [1, 0, 1, 0],
		"tf_ a down stab on her body bounces, every second step while it stays (the else clears cs & 32)")

	# Link's centre as a cucco (16 high): his box is 16 x 16
	Player.spells_active |= 8
	pl.update_form()
	check(pl.is_cucco, "tf_ setup: the cucco")
	z.ver = 2
	z.sub_state = ZeldaNPC.Sub.IDLE
	z.rm_w_ = 384
	z.place_px(400, 136)
	z.pages = {"02": "TAKE THIS", "01": ""}
	z._caught = true
	z.tick(pl)
	check(pl.xl == 352 and pl.yt == 144, "tf_ Zelda holds the cucco with his centre on hers, 136 + 16 - 8")
	var bagu := NPC.make("NPC_9", "_WestA_41", 1, "09_01_", "", 1)
	room.add_child(bagu)
	bagu._caught_obj = "ItmC4"
	bagu._give_item(pl)
	var note: ItemPickup = null
	for c in room.get_children():
		if c is ItemPickup:
			note = c
	# NPC_9_update.gml:7 global.pc.y = 144 + 8, NPC_update_3.gml:9-12 its middle goes there
	check(note != null and note.position.y == 144.0, "tf_ Bagu's note appears at the cucco's middle")
	Player.spells_active = keep[3]
	pl.update_form()

	# MiniGameA_update.gml:81-84: viewXC() -+ (viewW_() + 8), 1 px on; TargetA_update.gml:8-18 ocsH1
	var mg := MiniGameA.new()
	mg.stand_x = 512
	mg.ver = 1
	var far := []
	for dir in [1, -1]:
		mg._spawn_target([dir, "Y08", 16, 0, 64])
		var t = mg._targets[-1]
		far.append(t.xl() + 8 - 512)
		far.append(t.on_view())
		t.x16 -= dir * 16
		far.append(t.on_view())
	var half := (GmView.w >> 1) + 7
	check(far == [-half, true, false, half, true, false],
		"tf_ a target starts at the edge of the wide view (got %s)" % [far])

	# GameObjectData_Create.gml:499 body row 1 = 2,3 12+1 x 10+1 (init_body_hb_data.gml:14-17)
	var tg = mg._targets[0]
	check(tg.box() == Rect2(tg.xl() + 2, tg.yt() + 3, 13, 11), "tf_ a target's body (got %s)" % [tg.box()])
	# state_EXPLODE_step.gml:56-75, timer 36 on the first step: 13 steps with him in it, flash
	# (timer - 1) >> 1 & 3; the second picture from 23 to 8; upright while counter1 & 4
	var clock := GameObj.gcounter1
	tg.behavior = tg.Bvr.EXPLODE
	tg.explode_t = 37
	check(tg.body_shown(), "tf_ a hit target still stands in the picture of the hit")
	var shown := 0
	var looks := []
	var flash := []
	for i in 36:
		GameObj.gcounter1 = i
		tg._explode_step()
		shown += int(tg.body_shown())
		if i in [0, 12, 13, 28, 29]:
			looks.append(tg.boom_look())
		if i in [0, 1, 12, 13]:
			flash.append(tg.get_meta("pal_flash", -1))
	check(shown == 13 and tg.explode_t == 1 and not tg.is_queued_for_deletion()
			and looks == [["e1", -1], ["e1", 1], ["e2", 1], ["e2", 1], ["e1", 1]]
			and flash == [1, 1, 3, -1],
		"tf_ his explosion (got %d %s %s)" % [shown, looks, flash])
	tg._explode_step()
	check(tg.is_queued_for_deletion(), "tf_ ... is over at 0")
	GameObj.gcounter1 = clock
	mg.free()

	# GameObjectData_Create.gml:763 / GameObject_create.gml:44-46: asleep her body is 32 wide, its
	# centre 16 px in; awake 16 (Zelda_init2.gml:41)
	var asleep := ZeldaNPC.new()
	asleep.ver = 1
	asleep.set_center(384, 144)
	var awake := ZeldaNPC.new()
	awake.ver = 2
	awake.set_center(384, 144)
	check([asleep.xl, asleep.yt, awake.xl, awake.yt] == [368, 128, 376, 128],
		"tf_ Zelda asleep is centred on 32 px, awake on 16")
	asleep.free()
	awake.free()

	# update_Dialogue_1a.gml:35-42: the town of the lady whose quest is done keeps it
	var towns := TfRoom.new()
	towns.current_town = "_Ruto"
	get_root().add_child(towns)
	var had := Player.items
	Player.items = 262144
	SaveGame.quests.erase("_Ruto_Quest_Complete")
	var lady := NPC.make("NPC_5", "_TownA_4", 0)
	lady.quest_id = "_Ruto_Spell"
	towns.add_child(lady)
	Player.items = 0
	check(lady._pick_ver() == "A" and not SaveGame.has_quest("_Ruto_Quest_Complete"),
		"tf_ Ruto: nothing is written before the trophy is there")
	Player.items = 262144
	check(lady._pick_ver() == "B" and SaveGame.has_quest("_Ruto_Quest_Complete"),
		"tf_ Ruto: the trophy stands in its place once she has seen it")
	Player.items = had
	SaveGame.quests.erase("_Ruto_Quest_Complete")

	# NPC_update_3.gml:9-18: Bagu (depth -17) with a shuffled key of the third palace: it is not
	# held up, so its top left is at Link's x, y, at Bagu's depth - 1, with its own ITEM_ID; the
	# note is held up, so centred there, and stays at -15 (Item_init.gml:3), behind him
	var gets := Player.new()
	gets.xl = 100
	gets.yt = 100
	var handed := []
	for obj in ["ItmD0", "ItmC1"]:
		var hut := TfRoom.new()
		get_root().add_child(hut)
		var host := NPC.make("NPC_9", "_TownA_5F", 0, "", "", 1)
		host.z_index = RenderLayers.GOB
		hut.add_child(host)
		var key := ItemPickup.make(obj, 1)
		key.scene_key = "_TownA_5F"
		key.spawn_i = 1
		key.rando_item_id = "_KEY0302" if obj == "ItmD0" else ""
		hut.add_child(key)
		host._catch_item()
		host._give_item(gets)
		var got: ItemPickup = hut.get_child(hut.get_child_count() - 1)
		handed.append([got != key and got.obj_name == obj, got.rando_item_id, Vector2i(got.position),
			got.z_index == host.z_index and got.get_index() > host.get_index(), got.z_index < host.z_index])
		hut.free()
	check(handed == [[true, "_KEY0302", Vector2i(108, 116), true, false],
			[true, "", Vector2i(104, 108), false, true]], "tf_ what Bagu hands over (got %s)" % [handed])
	# Zelda_update.gml:3-9: the same for hers; the flag is set by item_acquired, a key too
	var hall := TfRoom.new()
	get_root().add_child(hall)
	var queen := ZeldaNPC.new()
	queen.ver = 2
	queen.z_index = RenderLayers.GOB
	hall.add_child(queen)
	var hers := ItemPickup.make("ItmD0", 1)
	hers.scene_key = "_TfHall"
	hers.spawn_i = 5
	hers.rando_item_id = "_KEY0302"
	hall.add_child(hers)
	SaveGame.quests.erase(ZeldaNPC.BOTTLE_QUEST)
	queen._catch_bottle()
	queen._caught = true
	queen._give_bottle(gets)
	hers = hall.get_child(hall.get_child_count() - 1)
	check(hers.rando_item_id == "_KEY0302" and Vector2i(hers.position) == Vector2i(108, 116)
			and hers.z_index == queen.z_index, "tf_ what Zelda hands over (got %s)" % [hers.position])
	queen._tick_bottle(gets)
	var before := SaveGame.has_quest(ZeldaNPC.BOTTLE_QUEST)
	SaveGame.mark_consumed("_TfHall", 5)
	queen._tick_bottle(gets)
	check(not before and SaveGame.has_quest(ZeldaNPC.BOTTLE_QUEST), "tf_ Zelda lets Link go once he has the key")
	SaveGame.consumed.erase("_TfHall")
	SaveGame.quests.erase(ZeldaNPC.BOTTLE_QUEST)
	hall.free()
	gets.free()

	# draw_pc_skin.gml:21-66 (cells), PC_udp.gml:10-14; Cutscene_ShadowBoss_2_draw.gml:12: the dark
	# one has shield 1 and sword 1
	check([CutsceneShadowBoss2.pc_cells(15, 4096 | 32768), CutsceneShadowBoss2.pc_cells(10, 0),
			CutsceneShadowBoss2.pc_cells(12, 32768, 1)] == [
			[Vector2i(15, 1), Vector2i(15, 2), Vector2i(15, 5)],
			[Vector2i(10, 0), Vector2i(10, 2), Vector2i(10, 4)],
			[Vector2i(1, 3), Vector2i(11, 3), Vector2i(1, 5)]], "tf_ Link's cells in the end scenes")
	var skin_was := PCSkins.current
	PCSkins.current = 3
	check(CutsceneShadowBoss2.pc_skin() == PCSkins.texture(3), "tf_ the end scenes use the chosen skin")
	PCSkins.current = skin_was
	# build_pal.gml: Y given as -2 takes the W colour; W = C_GRY1 (Cutscene_ShadowBoss_2_update.gml:42)
	var grey: PackedColorArray = CutsceneShadowBoss2.holo_mat("GREY").get_shader_parameter("c_to")
	check(grey[4] == grey[0] and grey[0] == Color("#BCBCBC"), "tf_ the dark Link's sword edge is grey 1")

	# Challenge_Secret01_update.gml:96: (x - 4, y - 12), then Item_update_vertical to the ground
	var pit := Player.new()
	pit.solid.resize(64 * 32)
	pit.solid_w = 64
	pit.solid_h = 32
	for c in 64:
		pit.solid[24 * 64 + c] = 1
	var sec := ChallengeSecret.make()
	towns.add_child(sec)
	sec.gx = 200
	sec.gy = 160
	sec._drop_reward(pit)
	var bag := sec.item_ref
	var fall: DropFall = null
	for c in bag.get_children():
		if c is DropFall:
			fall = c
	var bag_at := Vector2i(bag.position)
	for i in 120:
		if fall != null:
			fall.tick_fall()
	check(bag_at == Vector2i(196, 148) and Vector2i(bag.position) == Vector2i(196, 192 - 16),
		"tf_ the headstone's bag falls to the ground (got %s, %s)" % [bag_at, bag.position])
	if bag.get_parent() == null:
		bag.free()
	pit.free()
	towns.free()

	# update_Dialogue.gml:214-238: the clue names g.town_num, the town of the room, not the town
	# where the spell stands in the plain game (PROTECT: Rauru); outside the towns it is 0
	var circles := SaveGame.boulder_dialogue
	var circle_nums := SaveGame.boulder_order
	SaveGame.boulder_order = [1, 2, 3, 4, 5, 6, 7, 8]
	SaveGame.boulder_dialogue = ["N", "NE", "E", "SE", "S", "SW", "W", "NW"]
	var sage := NPC.make("NPC_7", "_TownA_62", 1, "07_00_", "", 1)
	sage.spell_id = 1
	room.add_child(sage)
	var clues: Array = []
	for t in ["_Rauru", "_Saria", "_Old_Kasuto", "_Bulblin", ""]:
		room.current_town = t
		clues.append(sage._boulder_clue_text().trim_prefix("BOULDER<CIRCLE...>"))
	check(clues == ["1ST IS<N", "3RD IS<E", "8TH IS<NW", "9TH IS<...", "0TH IS<..."],
		"tf_ the wise man's clue is for the town he stands in (got %s)" % [clues])
	SaveGame.boulder_dialogue = circles
	SaveGame.boulder_order = circle_nums

	pl.free()
	room.free()
	SaveGame.quests = keep[0]
	SaveGame.quest_num = keep[1]
	Player.hp = keep[2]
	GameObj.gcounter0 = keep[4]
	GameInput.attack_pressed = keep[5]
	DialogueBox.is_open = keep[6]


## GraphicsEffectsEditor: the number shown is column 10. Create.gml:298 writes the stored value
## (SCANLINES 0.3 -> 0.3000, not mirrored); a step of 0.005 the way of LEFT (+) gives 0.305, shown
## as 1 - 0.305 = 0.695 (update_Scanlines.gml:52-72); RESTORE DEFAULTS writes column 5 alone.
func _bs4_effect_numbers() -> void:
	var keep := [GeeEffects.p.duplicate(), GeeEffects.boot_snapshot.duplicate(), GeeEffects.enabled,
		GameInput.pressed, GameInput.pause_pressed]
	GeeEffects._mats.clear()                 # their layer went with the host above
	GeeEffects._rects.clear()
	GeeEffects.p["_ScanlinesA"] = 0.3
	GeeEffects.p["_BrightnessA"] = 0.05
	GeeEffects.snapshot_boot()
	GeeEffects.enabled = true
	var gm := GeeMenu.new()
	gm.open()
	gm.focus = GeeMenu.Focus.SCAN
	gm.sub_cursor[GeeMenu.Focus.SCAN] = 1
	GameInput.pause_pressed = false
	var seen := [gm.shown_val("_ScanlinesA")]
	gm.timer = 0
	GameInput.pressed = GameInput.L
	gm.tick()
	seen.append(gm.shown_val("_ScanlinesA"))
	gm.timer = 0
	gm.sub_cursor[GeeMenu.Focus.SCAN] = 2
	GameInput.pressed = 0
	GameInput.pause_pressed = true
	gm.tick()
	seen.append(gm.shown_val("_ScanlinesA"))
	check(seen == ["0.3000", "0.6950", "0.6950"] and is_equal_approx(GeeEffects.p["_ScanlinesA"], 0.3),
		"bs4_ SCANLINES shows 0.3000, 0.6950 after a step and still after RESTORE (got %s)" % str(seen))
	# BRIGHTNESS 0.05 + 0.01 = 0.06; the big RESTORE leaves its number too (update_Main.gml:105-122)
	gm.focus = GeeMenu.Focus.BRIGHT
	gm.sub_cursor[GeeMenu.Focus.BRIGHT] = 1
	gm.timer = 0
	GameInput.pause_pressed = false
	GameInput.pressed = GameInput.R
	gm.tick()
	gm.focus = GeeMenu.Focus.MAIN
	gm.main_cursor = GeeMenu.MAIN_DEFAULT
	gm.timer = 0
	GameInput.pressed = 0
	GameInput.pause_pressed = true
	gm.tick()
	check(gm.shown_val("_BrightnessA") == "0.0600" and is_equal_approx(GeeEffects.p["_BrightnessA"], 0.05),
		"bs4_ RESTORE ALL DEFAULTS changes the values, not the numbers shown")
	gm.free()
	GeeEffects.p = keep[0]
	GeeEffects.boot_snapshot = keep[1]
	GeeEffects.enabled = keep[2]
	GameInput.pressed = keep[3]
	GameInput.pause_pressed = keep[4]
	OptionsMenu.save_prefs()


class QuitHost extends Node:
	var _menus: MenuDirector = null


## One frame as main runs it: g.counter0, the quit box, else A1.
func _bs4_frame(h: QuitHost, box: QuitAppMenu, pl: Player) -> void:
	GameObj.gcounter0 = (GameObj.gcounter0 + 1) & 255
	if not box.tick(QuitAppMenu.Ctx.BOX):
		h._menus.tick(pl)


func _bs4_answer_no(h: QuitHost, box: QuitAppMenu, pl: Player) -> void:
	box.force_trigger_open()
	for i in 60:
		QuitAppMenu.test_cancel = box.sub == QuitAppMenu.Sub.OPEN1
		_bs4_frame(h, box, pl)
		if not box.is_open():
			break
	QuitAppMenu.test_cancel = false


func _bs4_menu_frames() -> void:
	var inst := MenuDirector._inst
	var keep := [Player.xp, Player.xp_next, GameObj.gcounter0, GameInput.pause_pressed]
	GameInput.pause_pressed = false
	var pl := Player.new()
	var h := QuitHost.new()
	var box := QuitAppMenu.new()
	box.mn = h
	var d := MenuDirector.new()
	h._menus = d
	d.pause_menu = PauseMenu.new()
	d.level_up_menu = LevelUpMenu.new()
	Player.xp = 0
	Player.xp_next = 50
	_bs4_frame(h, box, pl)
	# update_xp.gml:37-40 of this frame sets gui_state; update_LevelUp.gml case 0 runs in the next
	Player.xp = 50
	_bs4_frame(h, box, pl)
	check(d.gui_state == MenuDirector.GuiState.LEVEL_UP and d.level_up_menu.menu_state == 1,
		"bs4_ the level-up menu makes its first step in the frame after the points")
	# up to the choice: 1, 2, 3, then 10 rows
	for i in 13:
		_bs4_frame(h, box, pl)
	check(d.level_up_menu.menu_state == 5, "bs4_ 14 frames after the points it takes a choice")
	# the quit box over it, NO: NONE, then update_menus.gml:12-16 finds the points again and the
	# menu goes on at g.menu_state 5
	_bs4_answer_no(h, box, pl)
	var shut := d.gui_state == MenuDirector.GuiState.NONE and not d.level_up_menu.visible
	_bs4_frame(h, box, pl)
	check(shut and d.gui_state == MenuDirector.GuiState.LEVEL_UP and d.level_up_menu.menu_state == 5
			and d.level_up_menu.visible, "bs4_ NO over the level-up menu: it comes back as it was")
	d.level_up_menu.drop()
	d.gui_state = MenuDirector.GuiState.NONE
	Player.xp = 0
	# the quit box over the pause menu, NO: play goes on (update_QuitAppMenu.gml:157)
	GameInput.pause_pressed = true
	_bs4_frame(h, box, pl)
	GameInput.pause_pressed = false
	for i in 20:
		_bs4_frame(h, box, pl)
	var was_open := d.gui_state == MenuDirector.GuiState.PAUSE and d.pause_menu.visible
	box.force_trigger_open()
	var hid := not d.pause_menu.visible
	_bs4_answer_no(h, box, pl)
	check(was_open and hid and d.gui_state == MenuDirector.GuiState.NONE and not d.pause_menu.is_open()
			and not MenuDirector.sim_frozen(), "bs4_ NO over the pause menu goes back to the game")
	d.pause_menu.free()
	d.level_up_menu.free()
	d.free()
	box.free()
	h.free()
	pl.free()
	MenuDirector._inst = inst
	Player.xp = keep[0]
	Player.xp_next = keep[1]
	GameObj.gcounter0 = keep[2]
	GameInput.pause_pressed = keep[3]


## Q30 of bug sweep 2. NO brings the game back for one frame (update_QuitAppMenu.gml:157), Escape opens
## the box again before update_menus has found the points, and YES ends the run: g_Room_End.gml:14-17
## g.menu_state = 0. The next level-up menu begins at its first step, with its own prices.
func _covered_level_up() -> void:
	var inst := MenuDirector._inst
	var keep := [Player.xp, Player.xp_next, GameObj.gcounter0, GameInput.pause_pressed, Player.lives,
		Player.death_count, Player.atk_level, Player.level_mag, Player.level_lif]
	GameInput.pause_pressed = false
	var pl := Player.new()
	var h := QuitHost.new()
	var box := QuitAppMenu.new()
	box.mn = h
	var d := MenuDirector.new()
	h._menus = d
	d.pause_menu = PauseMenu.new()
	d.level_up_menu = LevelUpMenu.new()
	Player.atk_level = 8
	Player.level_mag = 8
	Player.level_lif = 1
	Player.recompute_xp_next_on_load()
	Player.xp = Player.xp_next
	for i in 20:
		_bs4_frame(h, box, pl)
	var was := d.level_up_menu.menu_state
	_bs4_answer_no(h, box, pl)
	var covered := d.gui_state == MenuDirector.GuiState.NONE and d.level_up_menu.is_open()
	box.force_trigger_open()
	for i in 60:
		var ask := box.sub == QuitAppMenu.Sub.OPEN1
		QuitAppMenu.test_toggle = ask and box.cursor_option == 0
		QuitAppMenu.test_confirm = ask and box.cursor_option != 0
		_bs4_frame(h, box, pl)
		if not box.is_open():
			break
	QuitAppMenu.test_toggle = false
	QuitAppMenu.test_confirm = false
	check(was == 5 and covered and not d.level_up_menu.is_open() and d.level_up_menu.menu_state == 0,
		"q30_ NO, Escape at once, YES: nothing is left of the level-up menu")
	# life was the cheapest, now attack is: update_LevelUp.gml:11-24 puts the cursor there, and
	# update_LevelUp_1a.gml:6 takes its price
	Player.atk_level = 1
	Player.level_lif = 7
	Player.recompute_xp_next_on_load()
	Player.xp = Player.xp_next_for(0)
	for i in 20:
		_bs4_frame(h, box, pl)
	GameInput.pause_pressed = true
	_bs4_frame(h, box, pl)
	GameInput.pause_pressed = false
	check([Player.xp, Player.atk_level, Player.level_lif] == [0, 2, 7], "q30_ ... the next one takes its own price (got %s)"
		% [[Player.xp, Player.atk_level, Player.level_lif]])
	# Port only: a debug key that takes Link away in that same frame
	d.level_up_menu.drop()
	d.gui_state = MenuDirector.GuiState.NONE
	d.level_up_menu.open(pl)
	d.drop_menu()
	check(not d.level_up_menu.is_open(), "q30_ drop_menu ends a covered level-up menu too")
	d.pause_menu.free()
	d.level_up_menu.free()
	d.free()
	box.free()
	h.free()
	pl.free()
	MenuDirector._inst = inst
	Player.xp = keep[0]
	Player.xp_next = keep[1]
	GameObj.gcounter0 = keep[2]
	GameInput.pause_pressed = keep[3]
	Player.lives = keep[4]
	Player.death_count = keep[5]
	Player.atk_level = keep[6]
	Player.level_mag = keep[7]
	Player.level_lif = keep[8]


## Q20 of bug sweep 2, the port's own rule: a file of the custom folder that is no picture is not in
## the list (PC_init.gml:118-145), and one that goes bad later shows Link's own sheet.
func _broken_skin() -> void:
	var dir := "user://probe_skins"
	DirAccess.make_dir_recursive_absolute(dir)
	Image.create(1024, 1024, false, Image.FORMAT_RGBA8).save_png(dir + "/Good_Me.png")
	var f := FileAccess.open(dir + "/Bad_You.png", FileAccess.WRITE)
	f.store_string("no picture")
	f.close()
	PCSkins.count()
	var reg := PCSkins._reg.duplicate()
	Engine.print_error_messages = false      # the engine reports both files, as it should
	PCSkins._scan_custom(dir)
	var added := PCSkins._reg.slice(reg.size()).map(func(r): return [r.name, r.creator])
	var good := PCSkins.texture(reg.size())
	PCSkins._tex.erase(reg.size())
	DirAccess.remove_absolute(dir + "/Good_Me.png")
	var gone := PCSkins.texture(reg.size())
	Engine.print_error_messages = true
	check(added == [["GOOD", "ME"]] and good != null and good != gone and gone == PCSkins.texture(0),
		"q20_ a custom skin without a picture is left out (got %s)" % [added])
	PCSkins._tex.erase(reg.size())
	PCSkins._reg = reg
	DirAccess.remove_absolute(dir + "/Bad_You.png")
	DirAccess.remove_absolute(dir)

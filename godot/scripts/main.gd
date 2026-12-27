extends Node2D
## Map viewer / port harness.
## Debug keys (_unhandled_key_input) need DevFlags.keys_on(). Without Link on screen
## WASD/arrows fly the camera, Shift = fast.
## CLI (after --): --scene=EastA_014 | --overworld | --shot=C:/path.png (implies quit)

var scenes: Array[String] = []
var idx := 0
var current: Node2D
var shot_path := ""
var auto_play := false
var player: Player
var spawn_db := {}
var music_db := {}
var enemy_db := {}
var hitbox_overlay: HitboxOverlay


## Debug: draws sword/body/shield boxes over the live scene (H key / --hitboxes).
class HitboxOverlay:
	extends Node2D
	var main: Node
	## legacy = the --hitboxes cmdline / debug-VIEW toggle (draws everything
	## the old overlay did); the DevFlags layers gate individually (GM: each
	## can_draw_* flag is checked alone, not master-gated).
	var legacy := false
	func _physics_process(_dt: float) -> void:
		queue_redraw()
	const MAGENTA := Color(1, 0, 1, 0.95)   # debug-menu selected hitbox
	func _draw() -> void:
		if not legacy and not DevFlags.any_overlay():
			return
		_draw_dev_layers()
		if not legacy and not DevFlags.hitboxes:
			return
		var pl = main.player
		if pl == null or not is_instance_valid(pl):
			return
		# debug-menu selection (INS tab): nodes get a magenta box; terrain cells too
		var sel := {}
		var selcells := []
		var dm = main._debug_menu
		if dm != null:
			for s in dm._selection:
				if str(s.get("kind", "")) == "terrain":
					selcells.append(s.get("cell"))
				elif is_instance_valid(s.get("node")):
					sel[s.get("node")] = true
		# player bbox (cyan, or magenta if selected) + sword boxes
		draw_rect(Rect2(pl.xl, pl.yt, Player.WW, Player.HH),
			MAGENTA if sel.has(pl) else Color(0, 1, 1, 0.9), false)
		var sb: Rect2 = pl.sword_box()
		if sb.size.x > 0:
			draw_rect(sb, Color(1, 1, 0, 0.9), false)
		var sb2: Rect2 = pl.sword_box2()
		if sb2.size.x > 0:
			draw_rect(sb2, Color(1, 0.6, 0, 0.7), false)
		# enemy/npc/object body boxes (red, or magenta if selected)
		for e in main.get_tree().get_nodes_in_group("enemies"):
			if not is_instance_valid(e):
				continue
			var r: Rect2 = main._enemy_rect(e)
			if r.size.x > 0:
				draw_rect(r, MAGENTA if sel.has(e) else Color(1, 0, 0, 0.8), false)
		# selected objects NOT in the enemies group (gates/spawners/elevators): magenta
		for n in sel:
			if n != pl and not n.is_in_group("enemies"):
				var r2: Rect2 = main._obj_rect(n)
				if r2.size.x > 0:
					draw_rect(r2, MAGENTA, false, 2.0)
		# selected terrain cells: magenta 8x8
		for c in selcells:
			draw_rect(Rect2(c.x << 3, c.y << 3, 8, 8), MAGENTA, false, 2.0)

	## The GM DevTools draw layers (each gated on its own DevFlags flag,
	## matching GM's independent can_draw_* checks). World-space; text via
	## UIFont.draw_small anchored to the camera view top-left.
	func _draw_dev_layers() -> void:
		var pl = main.player
		var cam = main.cam
		var vtl := Vector2.ZERO
		if cam != null:
			vtl = cam.position - Vector2(240, 135)   # 480x270 view top-left
		# APP PERFORMANCE (can_show_debug_overlay -> GM show_debug_overlay)
		if DevFlags.perf:
			UIFont.draw_small(self, vtl.x + 4, vtl.y + 4,
				"FPS %d  MEM %dK" % [Engine.get_frames_per_second(),
					OS.get_static_memory_usage() >> 10], Color(0.6, 1, 0.6))
		# APP FRAME COUNT (App_frame_count_can_draw trio)
		if DevFlags.frame_count:
			UIFont.draw_small(self, vtl.x + 4, vtl.y + 12,
				"APP %d  ROOM %d" % [Engine.get_physics_frames(), GameObj.gcounter1],
				Color(1, 1, 0.6))
		# ORIGINAL GAME CAMERA OUTLINE (256x240 OG window about the view centre)
		if DevFlags.cam_outline and cam != null:
			draw_rect(Rect2(cam.position - Vector2(128, 120), Vector2(256, 240)),
				Color(1, 1, 1, 0.7), false)
		# HIGHLIGHT SOLID TILES (can_show_t_solid): view-window cells only
		if DevFlags.t_solid and pl != null and is_instance_valid(pl) \
				and pl.solid_w > 0:
			var c0x := maxi(0, (int(vtl.x) >> 3) - 1)
			var c0y := maxi(0, (int(vtl.y) >> 3) - 1)
			var c1x := mini(pl.solid_w - 1, c0x + 62)
			var c1y := mini(pl.solid_h - 1, c0y + 36)
			for cy in range(c0y, c1y + 1):
				for cx in range(c0x, c1x + 1):
					var v: int = pl.solid[cy * pl.solid_w + cx] & 255
					if v & 1:
						draw_rect(Rect2(cx << 3, cy << 3, 8, 8), Color(1, 0, 0, 0.3))
					elif v == 2:
						draw_rect(Rect2(cx << 3, cy << 3, 8, 8), Color(1, 0.6, 0, 0.25))
		# EXITS (can_draw_Exit_hb): the current room's exit regions (cell rects)
		if DevFlags.exits_draw:
			var exits: Array = main.spawn_db.get("rooms", {}) \
				.get(main.current_room, {}).get("exits", [])
			for e in exits:
				var rx := int(e.get("x", 0)) << 3
				var ry := int(e.get("y", 0)) << 3
				var rw := maxi(1, int(e.get("w", 2))) << 3
				var rh := maxi(1, int(e.get("h", 2))) << 3
				draw_rect(Rect2(rx, ry, rw, rh), Color(0, 1, 0, 0.8), false)
		# the PC-anchored layers need a live player
		if pl == null or not is_instance_valid(pl):
			return
		# XY POINTS (canDraw_ogXY): the PC anchor cross + coordinates
		if DevFlags.xy_points:
			draw_line(Vector2(pl.xl - 3, pl.yt), Vector2(pl.xl + 3, pl.yt),
				Color(1, 1, 1), 1.0)
			draw_line(Vector2(pl.xl, pl.yt - 3), Vector2(pl.xl, pl.yt + 3),
				Color(1, 1, 1), 1.0)
			UIFont.draw_small(self, pl.xl + 10, pl.yt - 8,
				"%d,%d" % [pl.xl, pl.yt], Color(1, 1, 1))
		# SOLID COLLISION POINTS (can_draw_cs): the cs sensor state as edge
		# dots (bits: left 1 / right 2 / bottom 4 / top 8) -- lit = colliding
		if DevFlags.cs_points:
			var cxm := float(pl.xl + (Player.WW >> 1))
			var cym := float(pl.yt + (Player.HH >> 1))
			var pts := [[Vector2(pl.xl, cym), 1], [Vector2(pl.xl + Player.WW, cym), 2],
				[Vector2(cxm, pl.yt + Player.HH), 4], [Vector2(cxm, pl.yt), 8]]
			for p in pts:
				var on: bool = (int(pl.cs) & int(p[1])) != 0
				draw_circle(p[0], 2.0, Color(1, 0.2, 0.2) if on else Color(0.3, 0.9, 0.3))
		# HP (can_draw_hp): enemy cur_hp above each body box
		if DevFlags.hp_draw:
			for e in main.get_tree().get_nodes_in_group("enemies"):
				if not is_instance_valid(e) or not ("cur_hp" in e):
					continue
				var r: Rect2 = main._enemy_rect(e)
				if r.size.x > 0:
					UIFont.draw_small(self, r.position.x, r.position.y - 8,
						str(e.cur_hp), Color(1, 0.9, 0.4))


var spawn_cell_override := Vector2i(-1, -1)
var ow_db := {}
var ow_exit_table := {}   # GM dm_rm: exit / room -> overworld cell (ow_exit_table.json)
var ow_solid := PackedByteArray()   # 256x256 typed walk grid: 0 walk/1 block/2 water
var ow_tiles := PackedByteArray()   # 256x256 [tile,tileset] pairs (swamp/biome)
var ow_grid_w := 256
var ow_grid_h := 256
var _ow_area_names: Array = []            # ow_area_names.json "names" (per-area OW music)
var _ow_area_cells := PackedByteArray()   # column-major name index per OW cell (dg_AreaNames)
var ow_world := {}     # "clm,row" exit registry (room/open/access_rm) + area zones
var ow_enc := {}       # biome tile masks + params + encounter-room table
var ow_hammer := {}    # hammer/boulder/fall-cell data (ow_hammer.json)
var _ow_fall_cells := {}   # "clm,row" -> fall dir (the 7 _Fall_04 cells)
## global.OVERWORLD.pcrc / pcrc_map / pc_dir. The object is persistent, so they
## outlive every room, a game over and the title; they start on the North Palace
## facing right (Overworld_Create.gml:64-67, :317).
var ow_pcrc := Vector2i(63, 91)
var ow_pcrc_map := Vector2i(63, 91)     # what the pause map centres on
var ow_pc_dir := 1
var _ow_timer_add := 0  # GM enc_spawn_timer_add: +2 slow units after a battle
var _ow_sparkle: OWSparkle = null   # BTI boots water-sparkle node (OW mode)
var _ow_hidden: OWHiddenExits = null   # MARK HIDDEN OW EXITS sparkles (OW mode)
var _ow_marks: OWItemMarks = null      # item places of a randomized file (OW mode)

# ---- FALL SCENES (update_change_room.gml:88-177, qual_fall_scene.gml) ----
var _fall: FallSceneOverlay = null

# ---- BAIT (Overworld_enc_spawn_update/enc_inst_update; f.items&ITM_MEAT) ----
const ITM_MEAT := 0x800              # gmx:16168 (ITM_BOOK<<1); items.json ItmAB
var _bait_timer := 0                 # BAIT_timer (BAIT_DURATION1 = $100 = 256)
var _bait_countdown := 2             # BAIT_countdown fuse (Overworld_Create:228;
									 # NOT reset on OW entry — Ovw_Room_Start:48-51)
var _bait_cell := Vector2i.ZERO      # BAIT_owrc
var _bait_px := Vector2.ZERO         # BAIT_ow_x/y (tile centre px)
var _bait_node: Node2D = null        # the drawn meat (spr_Item_Meat_1a)
var scene_view := {}   # scene -> _View_Data bits (1=bottom-lock, 2=horiz-lock)
var scene_backdrop := {}   # scene -> "#RRGGBB" sky/clear colour (default black)
var backdrop_color := Color.BLACK   # the ACTIVE clear colour (GM global.
									# BackgroundColor_scene: the pause window
									# fill, PauseMenu_udp:368)
## Cutscene BackgroundColor_scene override (GM: the scene colour a cutscene
## rewrites is also the flash RESTORE target — Cutscene_ShadowBoss_1:88 sets
## C_MGN3, SB2 POST_BATTLE1 sets C_BLK1). Honored by _apply_backdrop only
## while current_room matches; populate clears it (GM rebuilds per room).
var backdrop_override := ""
var backdrop_override_room := ""
var ow_player: OWPlayer
var ow_guard := Vector2i(-1, -1)  # suppress re-entry until player leaves this cell
var shot_delay := 0
# --screenshot n=<name> a=<amount> t=<ms> (session 40p, user request):
# windowed digest batch capture into shot_dir().
var screenshot_armed := false
var screenshot_name := "shot"
var screenshot_amount := 1
var screenshot_ms := 1000
# 40p digest helpers (user request; reference = game-cli.md): boot grants,
# clean HUD, deterministic input playback, periodic state dumps.
var boot_items := 0                # --items=<bits> OR'd into Player.items
var boot_keys := 0                 # --keys=<n> for the current dungeon
var clean_hud := false             # --cleanhud: hide the debug overlays
var statedump_ms := 0              # --statedump=<ms> JSON dump cadence
var _inscript := {}                # --inputscript: frame -> force_held mask
var _inscript_frame := 0
var _autostab := false          # debug: auto-fire stabs (beam demo)
var _had_boss := false          # boss-defeat edge detection
var _menus: MenuDirector        # pause-subscreen director (UI campaign Phase A)
## g.view_lock_boss as the port latches it: the arena_x the view is pinned at
## (Boss_update_start.gml:9-11), held until GM clears the boss lock --
## ArenaGateA_step.gml:10-13 at the gate's ST_CTRL, or GameObjectB_step.gml:
## 38-47 at a gate-less boss's drop. -1 = no boss lock.
var _vlb_x := -1
var _vlb_gated := false         # the latched boss seals with ArenaGates
var _vlb_catchup := false       # its release runs ViewCatchUp_init (gate / obj 34)
var current_room := ""          # exact room id (e.g. "_WestA_00"); drives exits
var _exit_owner := {}           # exit-name -> owning room id (lazy index)
var _quit_frames := 0           # headless test hook: run N frames then quit


## Queued-spell slot (GM g.spell_ready; user-confirmed vs the GM screenshots):
## the pause menu queues a spell BIT here; the cast button casts it and CLEARS
## the slot (the effect stays active). 0 = empty — the HUD shows "...".
static var spell_ready := 0           # static: file_run_start_resets clears it
## Cast cost = GM's dg_spell_cost grid (get_spell_cost.gml:15 —
## grid[bitNum(spell)][level_mag-1], StatTables.spell_cost_for). ADOPTED by
## user ruling 2026-07-17 (task #203; RANDOMIZER_PLAN "R4+R6 EXECUTION
## PLAN"): the former flat SPELL_COSTS dict — the documented Phase-H
## deviation — is retired now that the MP bar runs GM 32-unit containers
## (#169). Costs scale with MAG level (e.g. ENIGMA 240..24) and the
## `_Spell_Cost` randomizer jitters the live grid.
## Background cast-flash (GM cast_spell:12-14 — Flash_Bgr_timer fires only for
## spell bits & 480 = REFLECT|ENIGMA|THUNDER|SUMMON): the clear colour cycles
## dg_color_seq col 0 = VLT3/RED3/GRN2/RED3 (p_init:657-660, BGR→RGB) at
## (timer−1)&3 for 32 frames (update_Pallete_1a:70-84, BackgroundFlash 1).
const BGR_FLASH_SEQ := [Color("#2038EC"), Color("#D82800"), Color("#4CDC48"), Color("#D82800")]
const BGR_FLASH2_COLOR := Color("#D82800")   # C_RED3
var _bgr_flash := 0                  # p.Flash_Bgr_timer
var _bgr_flash2 := 0                 # p.Flash_Bgr_timer2: solid C_RED3
var _bgr_lit := false                # the clear colour is a flash colour
var _bgr_seen := Color.BLACK         # backdrop_color a step ago
var spell_ready_flash := 0           # p.SpellReady_flash_timer (HUD spell name)


## Full-screen background flash (GM Flash_Bgr_timer). Fired by REFLECT-class
## casts AND every hold-item pickup (Item_update_1 tail sets Flash_Bgr
## unconditionally alongside the jingle). The GM timer is per-site (32 for
## casts, 47/64/96 in the GameEnd cutscenes) — callers pass their duration.
func screen_flash(frames := 32) -> void:
	_bgr_flash = frames


## The red screen (Flash_Bgr_timer2) of state_EXPLODE_step.gml:16-24 and Ganon3's
## rain cast; it wins over the strobe and ignores the BACKGROUND FLASH option.
func red_flash(frames: int) -> void:
	_bgr_flash2 = frames


## state_EXPLODE_step.gml:16-24: a boss blows up. Red screen and Link's flash.
func boss_explode_flash() -> void:
	red_flash(BossDirector.SHAKE_FLASH_CUE)
	if player != null:
		player.spell_flash_timer = BossDirector.SHAKE_FLASH_CUE

## Boss rows authored PRXM (Rebonack01A PalcF_008/_024, Thunderbird01
## PalcG_021) stream in like every PRXM row (update_go_spawn_1b ->
## GameObject_create, so Boss_init_2* runs against the view/PC of the frame
## the row qualifies), but through the boss dispatch (_make_stream_boss), not
## the roaming-enemy factory -- which has no boss entry: until R-G the row
## came back null and _tick_prxm dropped it (pre-existing since f75818b).
const PRXM_STREAM_BOSSES := {"Rebonack01A": 1, "Thunderbird01": 1, "ShadowLonk01": 1}

## Sp** hostile emitter -> [kind, emit_name, child_cap, interval_frames].
const SPAWNER_MAP := {
	"SpGrA": ["grunt_sky", "MoblB", 6, 128],   # GruntSpawner: MoblB drops at the view edge
	"SpBaA": ["bago_leap", "Bago01", 6, 128],  # BagoSpawner: fish leap from the water line
	"SpMoA": ["moby_sky", "MobyA", 6, 128],    # MobySpawner: birds dive from above the view
	"SpWoA": ["wosu_edge", "WosuA", 4, 128],   # streams Wosu in from the view edges
	"SpMaA": ["edge_stream", "Mau_A", 4, 128], # MauSpawner: Wosu-style edge streaming
	"SpRoA": ["rock_stream", "", 4, 32],   # W3: edge-stream (Spawner_Rock_update.gml:6,11,41; cap avail_uidx_goc(4))
	"SpBuA": ["bullet", "", 3, 48],            # BulletSpawner: aimed ballistic turret

	"SpDrA": ["drop", "", 3, 40],
	"SpPoA": ["bubble", "", 3, 64],

	"SpNPA": ["townsfolk", "NPC_2", 8, 256],   # Spawner_NPC: wandering townsfolk

	"Spawner_Boggnipp": ["boggnipp_edge", "Boggnipp01", 3, 128],  # Moby-pattern charge-hopper emitter
}


## Spell acquisition order (SHIELD JUMP LIFE FAIRY FIRE REFLECT). A wizard NPC
## teaches the next one you don't have.
# SUMMON (256) IS ported (W5 Ganon1 ritual): GM teacher = the NPC_7 wizard of
# _Bulblin town (g_Create.gml:1885 _Town_Name_SUMMON; NPC_init2.gml:228 default
# give_spell 256). The port's wizards teach next-in-order, so SUMMON lands
# last. ENIGMA (64) is New Kasuto (g_Create.gml:1883 _Town_Name_ENIGMA) — it
# sits between REFLECT(32) and THUNDER(128) in GM's dl_Spell_STR order
# (g_Create.gml:1850-1867). The real teach is data-driven (npc.gd spell_id);
# this order only feeds the debug _learn_next_spell shortcut.
const SPELL_ORDER := [1, 2, 4, 8, 16, 32, 64, 128, 256]

func _learn_next_spell() -> bool:
	for bit in SPELL_ORDER:
		if not (Player.spells_learned & bit):
			Player.spells_learned |= bit
			Svc.audio.play("_GetSpell")
			return true
	return false


## Enter a town house (NPC_4/NPC_5): restore life or magic to full, or record
## (save) the adventure -- the three town-house services from update_Dialogue.
## False = the game could not be saved. The jingle comes when the text is out (npc.gd).
func house_service(kind: String) -> bool:
	match kind:
		"life":
			Player.hp = Player.HP_MAX
			Svc.audio.play("_House01")
		"magic":
			Player.mp = Player.MP_MAX
			Svc.audio.play("_House01")
		"save":
			# update_Dialogue.gml:47-51: from now on runs start again in this town
			SaveGame.cont_town = MenuDirector.TOWNS.find(
				str(spawn_db.get("towns", {}).get(current_room, ""))) + 1
			# :52-55 the file gets the XP still coming in or going out; he keeps his count
			return SaveGame.save(scenes[idx] if idx < scenes.size() else "", true)
	return true


## Debug: cycle the QUEUED spell through learned bits (Tab). PORT-ONLY dev
## shortcut — GM selects ONLY in the pause menu's SPELL tab
## (PauseMenu_update_2a.gml:30-47: step spell_selected through f.spells, then
## spell_ready = spell_selected while learned); this walks the same learned-bit
## ring. Latched by the key handler, applied inside the tick (PORT_CONTRACT §2).
func _cycle_spell() -> void:
	var bit := spell_ready if spell_ready != 0 else 256
	for i in 9:
		bit = (bit << 1) & 511    # all 9 spell bits (1..256), incl. ENIGMA 64
		if bit == 0:
			bit = 1
		if Player.spells_learned & bit:
			spell_ready = bit
			return


## update_cast_spell.gml:1 gate, verbatim: Input.Magic_pressed &&
## (f.spells & g.spell_ready) && global.pc.state && !(g.pc_lock & 256).
## pc.state truthiness is GML `> 0.5` (state_NULL -1 / SPAWN 0 refuse).
## `pc_lock_bits` is GM's g.pc_lock bitfield (Player.pc_lock_bits): only bit
## 256 refuses. The full lock $FFFFFF has it; an open dialogue box IS
## pc_lock = $FFFFFF (NPC_activate_dialogue.gml:3). Elevator riding locks
## only 194|1 (ElevatorA_init_1.gml:18-25) and MiniGameA v2 allows 318
## (has 256), so neither blocks a cast; MiniGameA v1 allows only 48
## (MiniGameA_init.gml:34) -> bit 256 set -> refused.
static func cast_gate(magic_pressed: bool, ready_bit: int, learned: int,
		pc_state: int, pc_lock_bits: int, dialogue_open: bool) -> bool:
	return magic_pressed and (learned & ready_bit) != 0 and pc_state > 0 \
		and (pc_lock_bits & 256) == 0 and not dialogue_open


## update_cast_spell (g_Step_A2.gml:6) — THE single cast path (gamepad
## Select, keyboard C latch, --castspell soak). Runs only inside the
## side-scroll tick at GM's A2 slot, so a cast can never fire under the pause
## / level-up / death / options menus (A2 gated off, g_Step.gml:76-93).
## Returns true when the spell was cast.
func _update_cast_spell(magic_pressed: bool) -> bool:
	if player == null:
		return false
	if not cast_gate(magic_pressed, spell_ready, Player.spells_learned,
			player.state, player.pc_lock_bits, DialogueBox.is_open):
		return false
	return _cast_spell()


## cast_spell body (GM model): the MP check (update_cast_spell.gml:3-8),
## then the effect; casting clears the slot while the effect stays active
## (spells_active bit / heal). Reached only through _update_cast_spell.
func _cast_spell() -> bool:
	if player == null or spell_ready == 0:
		return false
	if not (Player.spells_learned & spell_ready):
		return false
	var cost := Player.spell_cost(spell_ready)
	if Player.mp < cost:
		return false
	Player.mp -= cost
	cast_spell(spell_ready)
	return true


## cast_spell.gml + the spell's update_spell_effects arm: no price, no check. Also
## how a wise man casts on Link (update_Dialogue.gml:487-490).
func cast_spell(bit: int) -> void:
	PauseMenu.spell_selected = bit       # cast_spell.gml:5
	match bit:
		1:
			Player.spells_active |= 1    # PROTECT (Z2 SHIELD)
		2:
			Player.spells_active |= 2    # JUMP
		4:
			# HEAL (Z2 LIFE): GM update_spell_effects.gml:163-164 seeds a GRADUAL
			# refill — StatRestore_timer_hp += StatRestore_DURATION1 (48), cap
			# HP_MAX — filled +2/frame by update_stat_restore, NOT an instant heal.
			Player.restore_timer_hp = mini(Player.HP_MAX, Player.restore_timer_hp + Player.STAT_RESTORE_DUR1)
		8:
			# FAIRY = the CUCCO transform (mod_PC_CUCCO_1 ships ON; cast_spell
			# .gml:17-69). With the CuccoSpell2 upgrade the cast TOGGLES the
			# form (:20-39); Player.turn_human checks he has the room for it.
			if Player.cucco2_acquired and Player.cucco2_option:
				Player.cucco2_active = not Player.cucco2_active
				if Player.cucco2_active:
					Player.spells_active |= 8
				else:
					Player.spells_active &= ~8   # spells_active &= -9 (:37)
					if player != null:
						player.turn_human()
			else:
				Player.spells_active |= 8    # plain cast: cucco for this room
		16:
			Player.spells_active |= 16   # FIRE (bolts deferred)
		32:
			Player.spells_active |= 32   # REFLECT
		64:
			_enigma_transform()          # ENIGMA transform (update_spell_effects:61-146)
			# Magical Key House arm (:65-68): in the New Kasuto street room and
			# not yet built -> lock the PC; _mkh_tick drives the build from the
			# spell-history tail next frame (ENIGMA_SPELL_PLAN §9)
			if idx >= 0 and idx < scenes.size() and scenes[idx] == MKH_SCENE \
					and not _mkh_built and player != null:
				player.pc_lock = true
		128:
			_thunder_strike()            # THUNDER screen-clear (update_spell_effects)
		256:
			pass                         # SUMMON: NO effect of its own — update_
										 # spell_effects.gml:5-8 strips bit 256
										 # immediately; the only consumer is
										 # Ganon1's spell-history gate (W5)
	if bit & 480:                # REFLECT/ENIGMA/THUNDER/SUMMON
		_bgr_flash = 32                  # background flash (cast_spell:12-14)
	Player.record_spell_cast(bit)  # g.dl_spell_history (cast_spell.gml:12)
	spell_ready = 0                      # GM: casting clears the queued slot
	spell_ready_flash = 32               # cast_spell.gml:15
	player.spell_flash_timer = 32        # SpellFlash_DURATION1 (p_init:667)
	Svc.audio.play("_Cast_Spell")        # cast_spell.gml:70
	if bit & 128:                   # THUNDER only (cast_spell.gml:71-74)
		# aud_play_combo1(16) = raw snd_Boomerang_1a (id 45) + snd_Strike_Enemy_1a
		# (id 42), layered OVER _Cast_Spell (aud_play_combo1.gml case 16)
		Svc.audio.play("_Boomerang")
		Svc.audio.play("_StrikeEnemy")


## update_Dialogue.gml:608-620: a spell lesson ends in the pause menu's SPELL tab.
func open_spell_tab() -> void:
	player.pc_lock = false
	_menus.gui_state = MenuDirector.GuiState.PAUSE
	_menus.pause_menu.open(player)


## GM placement dims (ww, hh) of a port node -- the shared GameObj.gm_dims.
static func gm_dims(n: Object) -> Vector2i:
	return GameObj.gm_dims(n)


## GO_update_ocs.gml against the current GmView for a GameObj (GM centre
## x = xl + ww_, y = yt + hh_).
static func gm_ocs(go: GameObj) -> int:
	var d := gm_dims(go)
	return GmView.ocs(go.xl + (d.x >> 1), go.yt + (d.y >> 1), d.x, d.y)


## update_spell_effects.gml:34-51 screen gate per react_thunder: 1 (all HP)
## and 2 (-50) need ocsHV1 (any x sample strictly inside the view AND not all
## three y samples off the view +-8); 3 (Thunderbird, -2) has NO screen gate.
## 0 = immune: GameObj.apply_thunder no-ops, and Ganon3's own THUNDER hook
## (Ganon3_update_battle.gml:37, reads g.spell_cast_this_frame) is ungated.
static func thunder_gate(react: int, o: int) -> bool:
	if react == 1 or react == 2:
		return GmView.ocs_hv1(o)
	return true


## THUNDER (update_spell_effects.gml:9-60): despawn every enemy projectile,
## then damage each live enemy/boss by its react_thunder token (1 all-HP /
## 2 −50 / 3 −2) behind the per-token screen gate (thunder_gate). The view is
## GmView BEFORE this tick's update_view_1 (A2 runs update_spell_effects at
## :7, the view update at :28) = last frame's final view, as in GM. GM reads
## each enemy's cached `ocs` (GO_update_cam_vars at its own last step); the
## port recomputes it from the current position against that same view.
func _thunder_strike() -> void:
	_thunder_shake_start()
	# despawn_all_goc.gml:1-19: every dl_goc1 shot gets state = 0 — leave the
	# tick groups NOW so the pump later this frame cannot tick it into Link
	# (Projectile_step exits on !state); the node frees at frame end.
	for p in get_tree().get_nodes_in_group("goc"):
		if is_instance_valid(p):
			p.remove_from_group("goc")
			p.remove_from_group("enemies")
			p.queue_free()
	for e in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(e) or e.is_queued_for_deletion() \
				or not e.has_method("apply_thunder"):
			continue
		# BossThunderbird is a Node2D (react_thunder 3 = ungated)
		var gate := true
		if e is GameObj:
			gate = thunder_gate((e as GameObj).react_thunder, gm_ocs(e as GameObj))
		if gate:
			e.apply_thunder()
	# NOTE: the THUNDER effect itself plays no sound (update_spell_effects.gml:9-60
	# despawns + damages silently). The cast chord — _Cast_Spell + combo 16
	# (_Boomerang + _StrikeEnemy) — is played at the cast site (_cast_spell).


## ENIGMA (update_spell_effects.gml:61-146): transform every ON-SCREEN live
## enemy that carries react_spell into its target — the whole shipped roster is
## react_spell 1 -> Bot_A ver1 with hp=0 (a 1-hit-kill husk, §1.4). Bosses and
## react_spell-0 foes are immune (:79 `!react_spell` skip). Unlike THUNDER this
## does NOT despawn projectiles. The original is removed silently — GM `state=0`
## (:89) bypasses the damage/kill reward path, so no XP, no drop, no _EnemyDeath
## (using die_start would fire _kill_count_drop and let ENIGMA farm drops).
## The Magical Key House pc_lock arm (:65-68) lives in _cast_spell case 64;
## the reveal cutscene itself = _mkh_tick (ENIGMA_SPELL_PLAN §9).
func _enigma_transform() -> void:
	# snapshot first: we queue_free originals and add_child husks mid-pass
	var live: Array = get_tree().get_nodes_in_group("enemies")
	for e in live:
		if not is_instance_valid(e) or e.is_queued_for_deletion() or not (e is GameObj):
			continue
		var go := e as GameObj
		# :79 `!state || !react_spell` — GM state is NORMAL 1 / EXPLODE 233 /
		# DROP 64 (all truthy) for every listed GOB1, so only react_spell
		# gates: a dying enemy with react_spell transforms too (its pending
		# XP/drop die with the original, as GM's state = 0 cuts them).
		if go.react_spell <= 0 or go is StabStatue:    # :70 dl_gob1; the statue is a GOB2
			continue
		# :83-87 GO_update_cam_vars() then ocsHV3: centre x strictly inside the
		# view and not all three y samples off it (fresh, against the view as
		# of this point in A2 = last frame's final GmView)
		if not GmView.ocs_hv3(gm_ocs(go)):
			continue
		var tgt: Array = go.enigma_target()           # [name, ver, zero_hp]
		var ex := go.xl
		var ey := go.yt
		go.remove_from_group("enemies")               # :89 state=0 — never ticks again
		go.queue_free()                               # (silent transform)
		if go.spawn_idx >= 0 and go.respawn_type in [1, 2]:   # no GOB_despawn: the row is used up
			record_kill(go.spawn_idx, 2, go.persist_room)
		# :134 g.go_mgr.uIdxSwap_gob = update_idx -> the husk inherits the
		# original's dl_gob1 slot (add_to_update_list_b1.gml:4-11; the
		# original's update_idx becomes -1)
		GameObj.uidx_swap_gob = go.update_idx
		var husk := _make_regular_enemy(str(tgt[0]), int(tgt[1]), ex, ey)
		GameObj.uidx_swap_gob = -1                    # add_to_update_list_b1.gml:24
		if husk == null:
			continue
		husk.add_to_group("spawned")                  # cleared on room change
		add_child(husk)
		if bool(tgt[2]):
			husk.cur_hp = 0                           # :139 hp=0 husk (set after add_child)


# ---- Dripper conversion (update_Drop.gml, task #204) -------------------------
## g_Create:1994-2001 dl_RandoEnemy_OBJVER2 — floaters that keep their own entry
## velocities in the spawner-drop conversion (update_Drop:91).
const DRIP_OBJVER2 := ["Boon0101", "BubbA01", "BubbA02", "BubbA08", "GiruA01",
	"Moa_A01", "Moa_A02", "Moa_B01", "MobyA01", "Ra__A01", "Ra__A02", "Ra__A03"]


## update_Drop:71-107 entry velocities: [] = the enemy keeps its own (Ra__A
## homing-dive dialect, the OBJVER2 floaters, FokuA/WosuA); otherwise
## [hspd, vspd] — hspd (8*facing)&255, vspd 224, except the uses_vspd_sub=0
## pair LowdA 254 (Lowder_init2:4) / MegmA 251+(rand()&1) (:99-101).
static func drip_entry_velocity(oname: String, over: int, facing: int,
		rand_bit: int) -> Array:
	var objver := "%s%02X" % [oname, over]
	if oname == "Ra__A" or objver in DRIP_OBJVER2 or oname in ["FokuA", "WosuA"]:
		return []
	var vs := 224
	if oname == "LowdA":
		vs = 254
	elif oname == "MegmA":
		vs = 251 + (rand_bit & 1)
	return [(8 * facing) & 255, vs]


## get_ground_y(x, y, -1, def) for the landed drip: the -1 scan runs UP out of
## the embedded floor cell and returns its top surface ((row+1)<<3 at the first
## solid->air transition; GML >0.5 truthiness — DRIPPER_PLAN D0). Not embedded
## -> the caller's default (the drop row, update_Drop:59).
static func drip_ground_y(sol: PackedInt32Array, w: int, h: int,
		col: int, row: int, def_y: int) -> int:
	if col < 0 or row < 0 or col >= w or row >= h or sol.is_empty() \
			or sol[row * w + col] == 0:
		return def_y
	var r := row
	while r > 0 and sol[(r - 1) * w + col] != 0:
		r -= 1
	return r << 3


## update_Drop.gml:1-124: a landed BLUE drip (control == 0) becomes a live
## enemy — vanilla always Bot_A ver 1 (obj 52); under `_Randomize_Enemy_Spawner`
## the `_Dripper_Difficulty` tier ladder re-rolls it (pool_roll ==
## update_Drop:12-33 verbatim). Gates: a free gob update slot
## (GameObj.available_update_idx_gob(32) != -1) + fewer than 6 live
## from-spawner enemies (from_spawner_count.gml). Returns false -> the drop
## disintegrates instead (update_Drop:125-129).
func dripper_convert(drop) -> bool:
	if player == null:
		return false
	if GameObj.available_update_idx_gob(GameObj.UPDATE_COUNT) == -1:
		return false                                 # update_Drop: no free dl_gob1 slot
	var fsc := 0
	for n in get_tree().get_nodes_in_group("from_spawner"):
		if is_instance_valid(n) and (not (n is GameObj)
				or (n as GameObj).dstate == GameObj.DState.NORMAL):
			fsc += 1
	if fsc >= 6:                                     # from_spawner_count() < 6
		return false
	var oname := "Bot_A"                             # obj 52 ver 1 (:5-6)
	var over := 1
	var is_rando := int(SaveGame.setting("_Randomize_Enemy_Spawner")) != 0
	if is_rando:
		var roll := RandoData.pool_roll("dripper_tiers")
		if roll.size() == 2:                         # :7-33 (COUNT>1 keeps vanilla)
			oname = str(roll[0])
			over = int(roll[1])
	# ground line: get_ground_y(drop.x, drop.y, -1, drop_row) (:58-61)
	var col: int = clampi((drop.xl + 4) >> 3, 0, maxi(0, player.solid_w - 1))
	var row: int = clampi((drop.yt + 4) >> 3, 0, maxi(0, player.solid_h - 1))
	var gy := drip_ground_y(player.solid, player.solid_w, player.solid_h,
		col, row, (drop.yt >> 3) << 3)
	var sz := RandoData.go_prop_size(oname)          # dm_go_prop dims (hh at :61)
	# facing (:39-57): the generic spawner-entry screen-edge intermediate —
	# _dir = Input.heldH (R 1 / L 2, Input_Create.gml:8-9), else rand();
	# `_dir &= 1; _dir = !_dir ? 1 : -1` (R or R+L -> -1, L alone -> +1);
	# xl = g.view_xl_og + ((8 * _dir) & 255) + carry, then dir_to_pc
	var hdir := GameInput.held & (GameInput.L | GameInput.R)
	if hdir == 0:
		hdir = GmRandom.byte(1)
	var edge := -1 if (hdir & 1) else 1
	var edge_x := view_xl_og + ((8 * edge) & 255) + (1 if (player.yt & 255) > 2 else 0)
	var facing := 1 if edge_x < player.xl else -1    # dir_to_pc (:57)
	var ex: int = drop.xl                            # :58 _xl = other.xl
	if is_rando:
		ex = drop.xl + 4 - (sz.x >> 1)               # :63-66 set_xy(other.x, y)
		facing = 1 if ex + (sz.x >> 1) < player.xl + 8 else -1   # dir_to_pc_ (:67-70)
	var ey: int = gy - sz.y
	var e := _make_regular_enemy(oname, over, ex, ey, {"dir": facing})
	if e == null:
		return false
	# drop bits stay the data row's (GO_set_prop_values.gml:11-12); GM only
	# flags is_from_spawner (update_Drop.gml:38) = the group add below, read by
	# GameObj.update_kill_count's _C1 small-jar/cap branch
	var vel := drip_entry_velocity(oname, over, facing, GmRandom.byte(2))
	if vel.size() == 2:
		e.set("hspd", int(vel[0]))
		e.set("vspd", int(vel[1]))
	if e is EnemyBot and oname == "Bot_A":           # :108-113 (flat GM tree:
		var bhp := StatTables.remap_hp(4)            #  ancestor(52) == Bot_A)
		e.max_hp = bhp                               # HP_IDX = 4 -> live dl_HP[4]
		e.cur_hp = e.max_hp
		e.counter = 255                              # act immediately
	elif oname == "StalA":                           # :114-119 Stalfos anchor
		e.set("spawn_xl", ex)
		e.set("spawn_yt", ey)
		e.set("counter", 1)
	e.add_to_group("spawned")
	e.add_to_group("from_spawner")
	add_child(e)
	print("DRIP convert %s v%d @%d,%d%s" % [oname, over, ex, ey,
		" (rando)" if is_rando else ""])
	return true


# ---- Magical Key House reveal (cutscene_build_house_1; ENIGMA_SPELL_PLAN §9) --
# The New Kasuto street room + its door exit (rm_data_init_Town_A.gml:589-595:
# room _TownA_14 tile TownA_027; the EXM0 door _TownA_1400 authored open:0 is
# dm_rm["_MagicalKeyHouse_ExitName"]).
const MKH_SCENE := "TownA_027"
const MKH_EXIT := "_TownA_1400"
const MKH_CLM := 21          # cutscene spawn x 168>>3 (Town_A.gml:591)
const MKH_ROWS := 16         # g_Create.gml:1923 (640 chars / 40 per row)
# 10x16 house art (g_Create.gml:1914-1923 MKH_TSRC_DATA decode; tileset id 7 =
# ts_Man_made_1a_WRB BE/BF wall pair + DC/DD door, id 35 = ts_SolidColors01_8x8
# F3 fill; 0 = empty). Row 0 = roof, rows 2-15 repeat the _TSRC3 wall course.
const MKH_TS1 := "ts_Man_made_1a_WRB"
const MKH_TS2 := "ts_SolidColors01_8x8"
const MKH_ROW0: Array = [0, 0, 0xBE, 0xBF, 0xBE, 0xBF, 0xBE, 0xBF, 0, 0]
const MKH_ROW1: Array = [0, 0xBE, 0xBF, 0xBE, 0xDC, 0xDD, 0xBF, 0xBE, 0xBF, 0]
const MKH_BODY: Array = [0xBE, 0xBF, 0xBE, 0xBF, 0xF3, 0xF3, 0xBE, 0xBF, 0xBE, 0xBF]

var _mkh_active := false     # g.cutscene == CUTSCENE_BUILD_HOUSE1
var _mkh_ctr := 0            # g.cutscene_ctr
var _mkh_built := false      # g.cutscene_house_built (resets per room entry,
							 # g_Room_Start.gml:235 — the reveal is PER VISIT)
var _mkh_layer: TileMapLayer = null


## Per-frame driver (Cutscene_MagicalKeyHouse_update.gml + cutscene_build_house_1
## .gml). Runs while the LAST-CAST spell is ENIGMA (spell_last_used() == 64)
## or the build is live. The history starts again in every room, so it takes a cast here. DIR=-1 (the house RISES), SPEED=bit1st(4)=2 -> one
## build step per 4 frames; step k re-stamps data rows 0..k-1 at screen rows
## ROW-k..ROW-1; _BridgeCrumble per step; done at k == 16 (ctr 68, ~1.1 s).
func _mkh_tick() -> void:
	if _mkh_built or player == null or world == null \
			or idx < 0 or idx >= scenes.size() or scenes[idx] != MKH_SCENE:
		return
	if not _mkh_active:
		var last := 0
		if not Player.spell_history.is_empty():
			last = int(Player.spell_history.back())   # spell_last_used.gml
		if last != 64:
			return
		_mkh_ctr = (GameObj.gcounter1 & 3) + 1        # (counter1 & TIMING) + 1
		_mkh_active = true
		# first live frame: the reveal theme (update:7-10). Registered on the
		# Niko set ONLY (Audio_Create.gml:443-450) — silent elsewhere, and the
		# Phase D set-overlay makes that gating automatic.
		Svc.audio.play("_MagicalKeyHouse")
	else:
		_mkh_ctr += 1
	player.pc_lock = true                             # re-assert (update:22-25)
	if _mkh_ctr & 3:                                  # TIMING = (1<<2)-1
		return
	var rows := (_mkh_ctr >> 2) - 1
	if rows <= 0:
		return
	_mkh_stamp(rows)
	Svc.audio.play("_BridgeCrumble")                  # build_house_1:66
	if rows == MKH_ROWS:                              # :67-73
		_mkh_built = true
		_mkh_active = false
		player.pc_lock = false
		opened_exits[MKH_EXIT] = true                 # update:11-21 Exit.open = 1
		print("MKH: house built (ctr %d), door %s open" % [_mkh_ctr, MKH_EXIT])


## Stamp the grown partial: data rows 0..build_rows-1 at screen rows
## ROW-build_rows..ROW-1, columns 21..30. ROW = row0+27 = world.h-5 (row0 =
## rows0-32). Art only — tile_change_1a is called with 5 args (no solid).
## Painted on a dedicated layer carrying the room's BGR4 material (the
## authored spawn PI, Town_A.gml:591) in the z-40 runtime-tile band.
func _mkh_stamp(build_rows: int) -> void:
	var tml := _mkh_ensure_layer()
	if tml == null:
		return
	var row_base: int = world.h - 5 - build_rows
	for i in build_rows:
		var shape: Array = MKH_BODY
		if i == 0:
			shape = MKH_ROW0
		elif i == 1:
			shape = MKH_ROW1
		for j in 10:
			var cell := Vector2i(MKH_CLM + j, row_base + i)
			var tsrc := int(shape[j])
			if tsrc == 0:
				tml.erase_cell(cell)                  # ts 0 -> tile_delete_
				continue
			var bg := MKH_TS2 if tsrc == 0xF3 else MKH_TS1
			var r: Array = TileDB.resolve(bg, false)
			if int(r[0]) >= 0:
				tml.set_cell(cell, int(r[0]), Vector2i(tsrc & 15, (tsrc >> 4) & 15))


func _mkh_ensure_layer() -> TileMapLayer:
	if _mkh_layer != null and is_instance_valid(_mkh_layer):
		return _mkh_layer
	if current == null:
		return null
	var tml := TileMapLayer.new()
	tml.name = "L_MKH"
	tml.tile_set = TileDB.scene_set
	tml.z_index = RenderLayers.RUNTIME_TILE           # runtime-tile band
	var m = _meta_or_null(current, "bgr4_material")   # spawn PI_BGR4
	if m != null:
		tml.material = m
	current.add_child(tml)
	_mkh_layer = tml
	return tml


var music_player: AudioStreamPlayer
var _music_theme := ""

## GM g.game_end_state (runtime global, NOT saved): armed to 1 by Ganon3's
## forced mid-door exit (Ganon3_update.gml EXIT_RM — W7) and by the quest-1
## Triforce ceremony (Cutscene_ShadowBoss_2_update.gml:211). W8's
## Cutscene_GameEnd_1A/1B consume it (Cutscene_GameEnd_1A_update.gml:1-4
## self-destructs while it is 0 — the interlock). Reset at goto_title
## (goto_title_rm.gml).
var game_end_state := 0

## GM g.cutscene (g_Create.gml:1909): re-asserted per frame by the live
## cutscene node (W8). Gates the pause/level-up menu pump (update_menus runs
## only outside a cutscene) and keeps "cutscenes" ticking while the dialogue
## box is open (GM g_Step runs cutscene_update ABOVE the dialogue dispatch).
## Cleared on every room populate.
var cutscene_active := false

## Cutscene camera pin (GM view_lock_rm/boss holds during the endings:
## Cutscene_ShadowBoss_1_update.gml:63-66, Cutscene_GameEnd_1B_update.gml:32-34).
## -1 = none; else the camera CENTRE x. Cleared on every room populate.
var cutscene_cam_x := -1.0

## #206 --minigame debug lane (MINIGAME_PLAN.md): pending gallery ver
## (0 = off) + the g.TargetGame_case course override; consumed by populate.
var _minigame_ver := 0
var _minigame_case := 0

## GM global.QuestTimer_state (g_Create.gml:37): 1 = running, 2 = frozen
## display (the ceremony), 0 = off. Accumulates while running in gameplay
## rooms, not sim-frozen, and not during the game end
## (update_QuestTimer.gml:1-9). Persisted as `_Quest01_Duration`
## (file_save.gml:63 / file_load.gml:23-24 -> SaveGame.quest_duration).
var quest_timer_state := 1


## H:MM:SS of the accumulated quest time (update_QuestTimer.gml:11-24;
## minutes/seconds zero-padded to 2).
static func quest_time_text_of(usec: int) -> String:
	var secs: int = usec / 1000000
	var mins: int = secs / 60
	var hours: int = mins / 60
	return "%d:%02d:%02d" % [hours, mins % 60, secs % 60]


func quest_time_text() -> String:
	return quest_time_text_of(SaveGame.quest_duration)


## update_QuestTimer.gml:3-10 accrual gate, verbatim: QuestTimer_state == 1,
## room_type "A"/"C" (the port's SIDE_SCROLL/OVERWORLD modes) or rmB_Death /
## rmB_NextLife (the death chain's DEATH/NEXTLIFE phases — NOT GameOver /
## ContinueSave), `room_type != "C" || !overworld_paused`, !game_end_state,
## can_update_frame() (the DEL engine pause = g.app_paused) and gui_state not
## OPTIONS / QUIT_APP / EDIT_PAL / GEE. PAUSE, LEVEL_UP and the dialogue
## states DO accrue.
static func quest_timer_accrues(qt_state: int, game_end: int, md: int,
		gui: int, death_phase: int, quit_open: bool, app_paused: bool,
		ow_paused := false) -> bool:
	if md == Mode.OVERWORLD and ow_paused:
		return false
	if qt_state != 1 or game_end != 0 or app_paused or quit_open:
		return false
	if gui == MenuDirector.GuiState.OPTIONS or gui == MenuDirector.GuiState.GEE:
		return false
	if gui == MenuDirector.GuiState.DEATH:
		return death_phase == DeathScreen.Phase.DEATH \
			or death_phase == DeathScreen.Phase.NEXTLIFE
	return md == Mode.SIDE_SCROLL or md == Mode.OVERWORLD


## Last physics-tick wall clock (usec) for the quest timer's delta_time.
var _qt_last_usec := -1

## Tab (debug spell cycle) presses latched by _unhandled_key_input; _physics_process
## turns them into this tick's edges.
var _kb_tab_latch := false
var _kb_tab_tick := false
## --castspell soak: request a cast through the A2 gate on the next tick.
var _soak_cast_request := false
## Soak hooks (tooling; inert unless the flag is passed; see tools/smoke_rooms.gd
## SOAK SCENARIOS): --killboss=<frame> lands one lethal damage_gob on the live
## boss, then logs the death / gate / ViewCatchUp / pc_lock chain; --talk=<frame>
## walks to the nearest NPC and talks through the real Attack-press path.
var _soak_killboss_frame := -1
var _soak_talk_frame := -1
var _soak_talk_obj := ""
var _soak_place_crystal := false
var _soak_watch_crystal := false     # --watchcrystal: log the statue's rite
var _soak_log_despawn := false
var _soak_levelup_auto := false
var _soak_rngseed := -1         # --rngseed=N: GmEngineRng seed once the boot is done
var _soak_dumpcols := false     # --dumpcols: print each column's floor/liquid once
var _soak_dumprow := -1         # --dumprow=R: print row R's solid/liquid once
var _soak_g3_align := false     # --g3align: Ganon3 skull fight lines the blade up
var _soak_dumpcol := Vector2i(-1, 0)   # --dumpcol=F,R0  # --levelup=auto: confirm the level-up menu (Enter)   # --logdespawn: print each GM far-despawn  # --placecrystal: holders spawn already seated        # --talk=<frame>,<NPC_x>: only that GM object
var _soak_mon := {}
var view_xl_og := 0                      # g.view_xl_og (update_view_og.gml:3)
const SCREEN_SHAKE_DUR1 := 24            # g_Create.gml:248 ScreenShake_DUR1
var _soak_pre := 0


## update_QuestTimer (g_Step.gml:18): runs every frame BEFORE the
## can_update_frame gate and the menu/dialogue dispatch, and adds GM's
## `delta_time` — the real elapsed microseconds since the previous frame
## (QuestTimer_time += delta_time, :9), not a fixed 1/60 s. This
## non-gameplay timer is the sanctioned real-time exception: the port samples
## the engine wall clock every physics tick (so a skipped tick never banks
## its gap) and accrues it only under the GM gate. `now_usec` = the tick's
## Time.get_ticks_usec().
func _quest_timer_tick(now_usec: int) -> void:
	var dt := 0 if _qt_last_usec < 0 else now_usec - _qt_last_usec
	_qt_last_usec = now_usec
	var gui: int = _menus.gui_state if _menus != null else MenuDirector.GuiState.NONE
	var dphase: int = _menus.death_screen.phase \
		if _menus != null and _menus.death_screen != null else DeathScreen.Phase.NONE
	var qopen: bool = _quit_menu != null and _quit_menu.is_open()
	if dt > 0 and quest_timer_accrues(quest_timer_state, game_end_state, mode, gui,
			dphase, qopen, GameObj.engine_paused and not _app_adv, overworld_paused):
		SaveGame.quest_duration += dt


## Placeholder marker for objects that aren't ported yet.
class SpawnMarker:
	extends Node2D
	var obj_name := ""
	func _draw() -> void:
		draw_rect(Rect2(0, 0, 16, 16), Color(1, 0, 1, 0.35))
		draw_rect(Rect2(0, 0, 16, 16), Color(1, 0, 1, 0.9), false)

## North Palace — the game's opening room (scene WestA_000 / room _WestA_00),
## where Zelda sleeps on the central altar dais. The new-run re-entry is hardcoded
## to "_WestA_0000" here in the GML (g_Room_Start). Launching with no --scene drops
## Link at the foot of the altar so the room and its wired L/R exits can be walked.
## (WestA_059, which I first tried, is the *ending* "YOU SAVED HYRULE" scene.)
const HOME_SCENE := "TownA_000"
# Debug start: Rauru town street (Town_A room 0), entered from the RIGHT. The room
# is 128 cells (1024px) wide; seed col 116 (~928px, near the right edge) row 18 ->
# drops to the street floor. The boot faces Link left + entry-walks him in (below),
# so he "approaches from the right." Temporary debug spawn.
const HOME_SPAWN := Vector2i(116, 18)

@onready var cam: Camera2D = $Cam
@onready var label: Label = $UI/Info


## No game in this start: the editor is wanted, or a mod that is not there
func _not_the_game() -> void:
	set_physics_process(false)
	set_process(false)
	set_process_unhandled_key_input(false)
	if ModInfo.fault == "":
		get_tree().change_scene_to_file.call_deferred("res://editor/editor.tscn")
		return
	printerr(ModInfo.fault)
	if DisplayServer.get_name() != "headless":
		OS.alert(ModInfo.fault, "ZALiA")
	get_tree().quit(1)


func _ready() -> void:
	if ModInfo.edit or ModInfo.fault != "":
		_not_the_game()
		return
	RenderingServer.set_default_clear_color(Color.BLACK)
	TileDB.build()
	scenes = SceneLoader.list_scenes()
	var f := ModFiles.open("res://data/spawns.json")
	if f != null:
		spawn_db = JSON.parse_string(f.get_as_text())
		_backlink_exits()
	f = ModFiles.open("res://data/music.json")
	if f != null:
		music_db = JSON.parse_string(f.get_as_text())
	f = ModFiles.open("res://data/ow_map.json")
	if f != null:
		ow_db = JSON.parse_string(f.get_as_text())
	f = ModFiles.open("res://data/ow_exit_table.json")
	if f != null:
		ow_exit_table = JSON.parse_string(f.get_as_text())
		ow_pcrc = Vector2i(ow_exit_table.north_palace[0], ow_exit_table.north_palace[1])   # Overworld_Create.gml:317
		ow_pcrc_map = ow_pcrc
	# overworld terrain: typed walkability (0 walk / 1 block / 2 boots-water) +
	# tile indices (for swamp slow / biome), decoded from OverworldData01.
	var owt := OWMapFile.terrain()
	if not owt.is_empty():
		ow_solid = owt.solid
		ow_tiles = owt.cells                   # [tile,tset] pairs
		ow_grid_w = owt.w
		ow_grid_h = owt.h
	f = ModFiles.open("res://data/ow_world.json")
	if f != null:
		ow_world = JSON.parse_string(f.get_as_text())
	f = ModFiles.open("res://data/ow_encounters.json")
	if f != null:
		ow_enc = JSON.parse_string(f.get_as_text())
		# JSON parses every number as a float, and Array.has()/`in` use strict
		# type comparison (32 in [32.0] == false), so coerce the biome tile masks
		# to ints -- otherwise _ow_biome never matches and no encounter spawns.
		for enc: String in ow_enc.get("rooms", {}):      # in the original all of them are there
			if not spawn_db.get("rooms", {}).has(ow_enc.rooms[enc]):
				ModFiles.say("ow_encounters.json: %s leads to the room %s, which does not exist" % [enc, ow_enc.rooms[enc]])
		var bt: Dictionary = ow_enc.get("biome_tiles", {})
		for b in bt:
			bt[b] = PackedInt32Array(bt[b])
	f = ModFiles.open("res://data/ow_hammer.json")
	if f != null:
		ow_hammer = JSON.parse_string(f.get_as_text())
		# the 7 OW `_CutScene` fall cells (all '_Fall_04' = DOWN; qual_fall_
		# scene.gml:5 + get_fall_scene_type.gml:6-12)
		for fc in ow_hammer.get("fall_cells", []):
			_ow_fall_cells["%d,%d" % [int(fc.clm), int(fc.row)]] = int(fc.dir)
	f = ModFiles.open("res://data/scene_view.json")
	if f != null:
		scene_view = JSON.parse_string(f.get_as_text())
	f = ModFiles.open("res://data/scene_backdrop.json")
	if f != null:
		scene_backdrop = JSON.parse_string(f.get_as_text())
	f = ModFiles.open("res://data/enemies.json")
	if f != null:
		enemy_db = JSON.parse_string(f.get_as_text())
	music_player = AudioStreamPlayer.new()
	music_player.bus = GameAudio.group_bus(GameAudio.MUSIC)
	add_child(music_player)
	# route music-group jingles (GetItem/LevelUp/SaveGame/Fanfare/...) through the
	# stop-music/play/restart-body path (GM aud_play_sound.gml:25-44 group-stop +
	# Audio_update_2:30-76 body restart) instead of layering them over the music.
	GameAudio.jingle_cb = play_jingle
	# D-8. GM draws the HUD, the dialogue box and every menu in Draw events, on
	# application_surface: Surface_Draw_End.gml:19-37 shakes it and
	# Surface_Draw_GUI_Begin.gml:2-76 shades it. So: world canvas 0 (with the
	# HUD in it) < _surface_ui < the FX passes < $UI. $UI holds what GM draws in
	# Draw GUI (the graphics-effects editor) and the port's own debug tools.
	$UI.layer = GeeEffects.LAYER_DRAW_GUI
	GeeEffects.build(self)
	_surface_ui = CanvasLayer.new()
	_surface_ui.name = "SurfaceUI"
	_surface_ui.layer = GeeEffects.LAYER_SURFACE_UI
	add_child(_surface_ui)
	_hud = HUD.new()
	_hud.visible = false                 # _set_mode shows it in side-scroll rooms
	add_child(_hud)
	_blank = ColorRect.new()
	_blank.size = Vector2(GmView.VIEW_W, GmView.VIEW_H)
	_blank.z_index = RenderLayers.BLANK
	_blank.visible = false
	RenderingServer.frame_post_draw.connect(_log_room_gap)
	add_child(_blank)
	var edge := ShakeEdge.new()
	edge.z_index = RenderingServer.CANVAS_ITEM_Z_MAX
	_surface_ui.add_child(edge)
	_surface_end = SurfaceEnd.new()
	_surface_end.z_index = RenderingServer.CANVAS_ITEM_Z_MAX
	_surface_ui.add_child(_surface_end)
	_gm_menus = Control.new()
	_gm_menus.set_anchors_preset(Control.PRESET_FULL_RECT)
	_gm_menus.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_surface_ui.add_child(_gm_menus)
	_gm_menus.add_child(DialogueBox.new())
	# pause subscreen (UI campaign Phase A): director + window
	_menus = MenuDirector.new()
	_gm_menus.add_child(_menus)
	var pm := PauseMenu.new()
	_menus.pause_menu = pm
	_gm_menus.add_child(pm)
	# LEVEL-UP subscreen (UI phase F): auto-pops when xp crosses xpNext
	var lum := LevelUpMenu.new()
	_menus.level_up_menu = lum
	_gm_menus.add_child(lum)
	# DEATH presentation (UI phase I): DeathScreen -> NextLife / GameOver -> Continue
	var ds := DeathScreen.new()
	_menus.death_screen = ds
	_gm_menus.add_child(ds)
	# OPTIONS menu (W4): 'O' in action rooms (update_OptionsMenu.gml:1-4);
	# prefs load at boot (obj_start_Create.gml:130 load_game_pref)
	var om := OptionsMenu.new()
	_menus.options_menu = om
	_gm_top = Control.new()
	_gm_top.set_anchors_preset(Control.PRESET_FULL_RECT)
	_gm_top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_surface_ui.add_child(_gm_top)
	_gm_top.add_child(om)
	# GRAPHICS EFFECTS EDITOR (gui_state_GEE — GEE_SHADER_PAGE_PLAN G3)
	var gmenu := GeeMenu.new()
	gmenu.mn = self
	_menus.gee_menu = gmenu
	$UI.add_child(gmenu)
	# QUIT-APP combo + CONTINUE-SAVE confirm box (update_QuitAppMenu; task #208a).
	# Pumped every frame from _physics_process (the GM global-step slot).
	_quit_menu = QuitAppMenu.new()
	_quit_menu.mn = self
	_gm_top.add_child(_quit_menu)
	Halloween.enabled = Halloween.is_oct31()   # g_Create.gml:55 date default;
											   # the pref overrides only if saved
	OptionsMenu.load_prefs()
	OptionsMenu.apply_prefs(self)
	OptionsMenu.boot_window()
	var words := ModInfo.one_line(ModInfo.text("title"))
	get_window().title = words if words != "" else "ZALiA"   # the project's own name is also the name of the save folder
	OWSparkle.boot_shuffle()                   # Overworld_Create.gml:360-362
	# GM g_Room_Start.gml:392-415 inits xpNext (f_init leaves it 0). Without this a
	# fresh run's xp(0) >= xp_next(0) pops the level-up menu on frame 1.
	_start_values()
	Player.recompute_xp_next_on_load()
	# DEBUG overlay (BACKSLASH = button panel, `=` = mouse crosshair). Dev tool.
	_debug_menu = DebugMenu.new()
	_debug_menu.main = self
	$UI.add_child(_debug_menu)
	# keep the debug scene-info label out of the HUD strip (move it to the bottom)
	label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	label.offset_left = 3
	label.offset_bottom = -2                  # small gap off the window edge
	# small, readable monospace: 12pt Consolas, yellow on a thin black outline
	var dbg_font := SystemFont.new()
	dbg_font.font_names = PackedStringArray(["Consolas", "monospace"])
	label.add_theme_font_override("font", dbg_font)
	label.add_theme_font_size_override("font_size", 12)
	label.add_theme_color_override("font_color", Color("#FCE000"))     # yellow
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 2)
	hitbox_overlay = HitboxOverlay.new()
	hitbox_overlay.main = self
	hitbox_overlay.z_index = 100
	hitbox_overlay.legacy = "--hitboxes" in OS.get_cmdline_user_args()
	add_child(hitbox_overlay)
	DevFlags.dev_launch = DevFlags.launch_has_keys(OS.get_cmdline_user_args())
	if OS.has_feature("mobile") or "--perf" in OS.get_cmdline_user_args():
		add_child(preload("res://scripts/perf_log.gd").new())
	_sync_debug_keys()

	var want := HOME_SCENE
	var overworld := false
	var debugpal := false
	var ow_start := Vector2i(-1, -1)   # test hook: --owcell=x,y drops the OW player here
	var scene_arg := ""                # the explicit --scene= value, if any
	# automated runs (--frames soaks, soak hooks) never touch the player's
	# save slots: boss-death / crystal / ShadowLonk autosaves and rando
	# sidecars all resolve under SaveGame.dir
	var soak_dir := soak_save_dir(OS.get_cmdline_user_args())
	if soak_dir != "":
		DirAccess.make_dir_recursive_absolute(soak_dir)
		SaveGame.dir = soak_dir
		print("SAVE_DIR ", soak_dir)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--scene="):
			want = a.get_slice("=", 1)
			scene_arg = want
		elif a == "--overworld":
			overworld = true
		elif a == "--play":
			auto_play = true
		elif a == "--autostab":
			_autostab = true
		elif a == "--halloween":
			Halloween.enabled = true   # soak hook (prefs already loaded)
		elif a == "--anarkhya":
			# soak hook: the ALTERNATE OVERWORLD GRAPHICS toggle (session-only)
			OWPlayer.anarkhya_enabled = true
		elif a == "--cucco":
			# soak hook: learn+cast the transform with the full upgrade
			Player.spells_learned |= 8
			Player.cucco_skills |= 31
			Player.cucco2_acquired = true
			Player.cucco2_active = true
			Player.spells_active |= 8
		elif a == "--mask":
			Player.items |= 512        # soak hook: the Bulblin MASK (ItmAD)
		elif a == "--hard":
			HardMode.forced = 1        # Hard without a file
		elif a == "--god":
			# test hook: enemy/trap damage off from BOOT — set at arg parse,
			# before _spawn_player and before any spawn populates, so a
			# spawn-on-top-of-Link enemy can't kill him in frame 1
			Player.debug_invincible = true
		elif a == "--fly":
			# test hook: gravity off, U/D floats (see Player.debug_fly) —
			# stops spawn-in-air falls from scrolling the scene during tests;
			# omit it when a test WANTS the PC to fall
			Player.debug_fly = true
		elif a == "--litcandle":
			# test hook: grant the CANDLE item (f.items & 1) so dark-class
			# rooms light through the REAL update_rm_brightness recompute —
			# screenshots of naturally-dark rooms show their art
			Player.items |= 1
		elif a == "--noshieldknockback":
			# test hook: Player.pushback() no-ops — shield blocks shove even
			# an invincible Link, drifting him off screenshot marks
			Player.debug_no_knockback = true
		elif a == "--quest2":
			# soak/bridge hook (#198): run this boot as quest 2 — the tile
			# alternates, spawn gating, boss buffs and Zelda ver all read
			# SaveGame.quest_num. Parsed before spawns like the other flags.
			SaveGame.quest_num = 2
		elif a == "--gee":
			# soak hook: force the retro-shader chain ON (prefs already loaded)
			GeeEffects.enabled = true
			GeeEffects.apply(self)
		elif a == "--minigame" or a.begins_with("--minigame="):
			# #206: the MiniGameA shooting gallery — CUT CONTENT in GM (no
			# authored entry point exists), exposed as a debug lane. Spawns
			# the stand at the PC start of the booted scene; "=2" = the
			# Bagin lob-up (beam) variant. Case forced via --minigamecase=N.
			_minigame_ver = 2 if a.ends_with("=2") else 1
		elif a.begins_with("--minigamecase="):
			_minigame_case = int(a.get_slice("=", 1))   # g.TargetGame_case
		elif a.begins_with("--rando-file="):
			# RANDO debug hook (plan R1): load a HAND-WRITTEN overlay file in
			# place of the slot sidecar — testable before the generator exists.
			# Path recorded here; loaded after the arg loop (below) so it
			# works regardless of flag order vs --quest2, and any later
			# SaveGame.load_save() re-loads it (RandoData honors debug_file).
			RandoData.debug_file = a.get_slice("=", 1)
		elif a.begins_with("--rando-gen="):
			# R3 debug lane (plan #201): generate a full seed for the current
			# slot (both quests; q2 seed = q1 ^ $FFFFFFFF, FileSelect_
			# change_rando_seed:6-11), write the sidecars, then load through
			# the same after-loop reload as --rando-file (quest-aware).
			# R4a: the lane also installs SESSION settings (the toggles the
			# generator ran with) so the GM-exact settings gates fire without
			# touching the slot save JSON — soak cleanup stays sidecar-only.
			# --rando-scenes (R5 S1 dev lane) opts the scene shuffle INTO this
			# seed WITHOUT riding debug_lane_settings() (scene swaps would
			# destabilize every other soak). Scanned from the user-args list
			# (the same one this loop walks, where --rando-gen lives), so it is
			# order-independent vs where --rando-gen sits.
			var _rgs := RandoGen.debug_lane_settings()
			if "--rando-scenes" in OS.get_cmdline_user_args():
				_rgs["_Randomize_Scene"] = 1
			RandoGen.generate_for_slot(SaveGame.current_slot,
				int(a.get_slice("=", 1)), [1, 2], _rgs, false)
			RandoData.debug_file = RandoData.sidecar_path(SaveGame.current_slot)
			RandoData.debug_settings = _rgs
		elif a == "--walk=R":
			GameInput.force_held = GameInput.R
		elif a == "--walk=L":
			GameInput.force_held = GameInput.L
		elif a.begins_with("--force="):
			GameInput.force_held = int(a.get_slice("=", 1))   # raw NES bitmask
		elif a.begins_with("--spawncell="):
			var p := a.get_slice("=", 1).split(",")
			if p.size() == 2:
				spawn_cell_override = Vector2i(int(p[0]), int(p[1]))
		elif a == "--debugpal":
			debugpal = true
		elif a.begins_with("--shot="):
			shot_path = a.get_slice("=", 1)
		elif a.begins_with("--shotdelay="):
			shot_delay = int(a.get_slice("=", 1))
		elif a == "--screenshot":
			# batch capture: the n=/a=/t= companion tokens below configure it
			# (order-independent; they are inert without --screenshot armed)
			screenshot_armed = true
		elif a.begins_with("n="):
			screenshot_name = a.get_slice("=", 1)
		elif a.begins_with("a="):
			screenshot_amount = maxi(1, int(a.get_slice("=", 1)))
		elif a.begins_with("t="):
			screenshot_ms = maxi(1, int(a.get_slice("=", 1)))
		elif a.begins_with("--room="):
			# boot by ROOM id (accepts with or without the leading _): the
			# scene file is the room's `tile` field — scene names are NOT
			# the room ids (the 40o walk gotcha this flag retires).
			var rr := a.get_slice("=", 1)
			if not rr.begins_with("_"):
				rr = "_" + rr
			var rtile := str(spawn_db.get("rooms", {}).get(rr, {}).get("tile", ""))
			if rtile != "":
				want = rtile
				if TrialStart.is_test():
					trial_room = rr              # several rooms may share the map
				print("ROOM %s -> scene %s" % [rr, rtile])
			else:
				print("ROOM %s NOT FOUND in spawns.json rooms" % rr)
		elif a.begins_with("--items="):
			boot_items = int(a.get_slice("=", 1))
		elif a.begins_with("--keys="):
			boot_keys = int(a.get_slice("=", 1))
		elif a.begins_with("--link=") or a == "--back":
			TrialStart.take(a)                       # a test from the editor
		elif a == "--cleanhud":
			clean_hud = true
		elif a.begins_with("--statedump="):
			statedump_ms = int(a.get_slice("=", 1))
		elif a.begins_with("--inputscript="):
			_load_input_script(a.get_slice("=", 1))
		elif a.begins_with("--frames="):
			_quit_frames = int(a.get_slice("=", 1))
		elif a.begins_with("--gameend-kill="):
			# W8 soak hook: at frame N, write the ShadowLonk defeated key as
			# the duel's death-fall would (GOB_update_data_defeated) so the
			# quest-1 ending chain can be soaked end-to-end hands-off.
			_gameend_kill_frame = int(a.get_slice("=", 1))
		elif a.begins_with("--rngseed="):
			_soak_rngseed = int(a.get_slice("=", 1))
		elif a.begins_with("--castspell="):
			_soak_cast_bit = int(a.get_slice("=", 1))
		elif a.begins_with("--killboss="):
			_soak_killboss_frame = int(a.get_slice("=", 1))
		elif a.begins_with("--atklevel="):
			# SOAK TOOL: f.level_atk for boss-kill soaks (sword damage =
			# attack_damage[level], Player.sword_power)
			Player.atk_level = clampi(int(a.get_slice("=", 1)), 1, 8)
		elif a.begins_with("--setquest="):
			# SOAK TOOL: pre-set a quest datakey (e.g. _Bottle01_State, which
			# only the quest-2 ShadowBoss_2 cutscene writes) before spawns
			SaveGame.set_quest(a.get_slice("=", 1))
		elif a == "--dumpcols":
			_soak_dumpcols = true
		elif a == "--g3align":
			_soak_g3_align = true
		elif a.begins_with("--dumprow="):
			# SOAK TOOL: at frame 1, the raw solid + liquid values of row R
			var dr := a.get_slice("=", 1)
			_soak_dumprow = -2 if dr == "all" else int(dr)
		elif a.begins_with("--dumpcol="):
			# SOAK TOOL: from frame F, every 60f, the solid values of the PC's
			# centre column over rows [R0, solid_h) -- `--dumpcol=F,R0`
			var dp := a.get_slice("=", 1).split(",")
			_soak_dumpcol = Vector2i(int(dp[0]), int(dp[1]) if dp.size() > 1 else 0)
		elif a == "--levelup=auto":
			_soak_levelup_auto = true
		elif a == "--logdespawn":
			_soak_log_despawn = true
		elif a == "--placecrystal":
			_soak_place_crystal = true
		elif a == "--watchcrystal":
			_soak_watch_crystal = true
		elif a.begins_with("--crystals="):       # SOAK TOOL: f.crystals bits
			Player.crystals = int(a.get_slice("=", 1))
		elif a.begins_with("--talk="):
			var tk := a.get_slice("=", 1).split(",")
			_soak_talk_frame = int(tk[0])
			if tk.size() > 1:
				_soak_talk_obj = tk[1]
		elif a.begins_with("--owcell="):
			var oc := a.get_slice("=", 1).split(",")
			if oc.size() == 2:
				ow_start = Vector2i(int(oc[0]), int(oc[1]))
				overworld = true

	if RandoData.debug_file != "":
		# after the loop: --quest2 (any position) already applied
		RandoData.load_for_slot(SaveGame.current_slot, SaveGame.quest_num)

	if debugpal:
		_debug_palette_strip()
		if shot_path != "":
			await get_tree().process_frame
			await get_tree().process_frame
			await get_tree().process_frame
			get_viewport().get_texture().get_image().save_png(shot_path)
			print("SHOT_SAVED ", shot_path)
			get_tree().quit()
		return

	# an explicit --scene=<name> that names no scene file is a hard stop, not
	# a silent boot into scenes[0] (a typo used to soak the wrong room)
	if unknown_scene_arg(scene_arg, scenes):
		print("UNKNOWN SCENE %s" % want)
		get_tree().quit(2)
		return
	idx = maxi(0, scenes.find(want))
	# W4 title lane: a BARE launch (or --title) boots GM-style — the 7-frame
	# obj_start splash, then rmB_Title. EVERY scene-selecting/test flag
	# (--scene/--overworld/--owcell/--play/--walk/--force/--spawncell/
	# --debugpal/--shot/--bot/--autostab/--onelev/--home) keeps the old direct
	# boot so probes and soaks are unaffected (MenuDirector.wants_title).
	var title_boot := MenuDirector.wants_title(OS.get_cmdline_user_args())
	if title_boot:
		_boot_splash = 0             # Mode.BOOT ticks the splash -> goto_title()
	elif overworld:
		_show_overworld()
	else:
		if TrialStart.is_test():
			Player.items |= boot_items       # the room asks for them: raft, light, doors and music of Bulblin
		_show_scene(idx, trial_room)

	if ow_start.x >= 0:
		_enter_ow_mode(ow_start)   # test hook: put the OW player on the map

	# Home start (--home / legacy fast path): dropping into the debug town
	# spawns Link so the areas can be walked. The bare viewer (fly mode) is
	# still there for any explicit --scene=/--overworld/--debugpal launch.
	if want == HOME_SCENE and not overworld and not debugpal and not title_boot:
		auto_play = true
		if spawn_cell_override.x < 0:
			spawn_cell_override = HOME_SPAWN

	# DEFERRED :749: --play must NOT drop a side-scroll player when the boot put
	# us on the OVERWORLD (--overworld / --owcell). _spawn_player probes the
	# side-scroll solid grid, but `current` is the OW map node (a different grid
	# sized by map_size_px) -> the ground-probe indexes past player.solid -> OOB.
	# The OW player is spawned by _enter_ow_mode above. --home stays a scene boot
	# (overworld false, ow_start.x < 0), so it is unaffected.
	if auto_play and not overworld and ow_start.x < 0:
		_spawn_player()
		for i in 30:  # settle a few frames so the player is grounded
			await get_tree().physics_frame
		# Debug HOME start: face left + entry-walk in from the right edge.
		if want == HOME_SCENE and player != null and not TrialStart.is_test():      # a test stands where it was put
			player.x_scale = -1
			player.entry_side = 1
			player.entry_walk = ENTER_WALK
		if "--onelev" in OS.get_cmdline_user_args():   # test hook: stand on the lift
			for el in get_tree().get_nodes_in_group("elevators"):
				player.xl = el.cx - (Player.WW >> 1)
				player.yt = int(el.floor_y()) - Player.HH
				player.position = Vector2(player.xl, player.yt)
				player.vspd = 0
				player.ogr = 0
				break
		if "--bot" in OS.get_cmdline_user_args():
			_spawn_bot()
			for i in 30:
				await get_tree().physics_frame

	# 40p digest helpers, applied once every boot path is done (see game-cli.md):
	# --items/--keys grant AFTER the scene is up (Player.current_dungeon is
	# set by then; statics, so they stick for the whole run), --cleanhud hides
	# the debug overlays for clean art shots, --statedump starts its periodic
	# loop (unless --screenshot is armed — then dumps ride the shot cadence).
	if boot_items != 0:
		Player.items |= boot_items
		print("BOOT_ITEMS |= %d -> %d" % [boot_items, Player.items])
	if boot_keys > 0:
		Player.keys_by_dungeon[Player.current_dungeon] = \
			Player.key_count() + boot_keys
		print("BOOT_KEYS +%d (dungeon %d) -> %d"
			% [boot_keys, Player.current_dungeon, Player.key_count()])
	if _soak_rngseed >= 0:
		GmEngineRng.set_seed(_soak_rngseed)
		print("SOAK_RNGSEED ", _soak_rngseed)
	if clean_hud:
		if _debug_menu != null:
			_debug_menu.visible = false
		label.visible = false
	if statedump_ms > 0 and not screenshot_armed:
		_statedump_loop()                        # fire-and-forget coroutine

	# Headless test hook: run N physics frames (input can be forced with --walk=)
	# then quit, printing where Link ended up. No rendering needed.
	if _quit_frames > 0:
		var last_room := current_room
		for i in _quit_frames:
			await get_tree().physics_frame
			_soak_hooks(i)
			if _gameend_kill_frame >= 0 and i == _gameend_kill_frame:
				SaveGame.set_quest(CutsceneShadowBoss2.defeat_key())
				for b in get_tree().get_nodes_in_group("boss"):
					b.queue_free()       # the fallen Shadow is gone (state 0)
				print("GAMEEND_KILL injected at frame ", i)
			if _soak_cast_bit != 0 and i == 30 and player != null:
				_soak_pre = get_tree().get_nodes_in_group("enemies").size()
				Player.spells_learned |= _soak_cast_bit
				# refill — to at least the spell's cost, so a low-level boot can
				# afford THUNDER (cost grid > the 96 MP of 3 containers)
				Player.mp = maxi(Player.MP_MAX,
					StatTables.spell_cost_for(_soak_cast_bit, Player.level_mag))
				spell_ready = _soak_cast_bit
				# the cast goes through the A2 gate on the NEXT tick (never
				# from outside the tick); the outcome prints at frame 31
				_soak_cast_request = true
			if _soak_cast_bit != 0 and i == 31 and player != null:
				var _pre := _soak_pre
				var _husks := 0
				for e in get_tree().get_nodes_in_group("enemies"):
					if e is EnemyBot and (e as EnemyBot).cur_hp == 0:
						_husks += 1
				var _dying := 0
				for e in get_tree().get_nodes_in_group("enemies"):
					if e is GameObj and (e as GameObj).dstate != GameObj.DState.NORMAL:
						_dying += 1
				print("SOAK_CAST bit=%d pre_enemies=%d dying=%d view=%s bot_husks=%d mp=%d hist_tail=%d" % [
					_soak_cast_bit, _pre, _dying, GmView.rect(), _husks, Player.mp,
					Player.spell_history[-1] if not Player.spell_history.is_empty() else -1])
			if current_room != last_room:
				print("ROOM_NOW ", current_room, " scene=", scenes[idx],
					" pc=(", player.xl if player else -1, ",", player.yt if player else -1, ")")
				last_room = current_room
		var pcs := "(%d,%d)" % [player.xl, player.yt] if player else "ow" if ow_player else "none"
		print("QUIT frames=%d final_room=%s scene=%s pc=%s" % [_quit_frames, current_room, scenes[idx], pcs])
		get_tree().quit()
		return

	if shot_path != "":
		for i in shot_delay:
			await get_tree().physics_frame
		await get_tree().process_frame
		await get_tree().process_frame
		await get_tree().process_frame
		var img := get_viewport().get_texture().get_image()
		img.save_png(shot_path)
		print("SHOT_SAVED ", shot_path)
		get_tree().quit()
		return

	# --screenshot n=<name> a=<amount> t=<ms> (session 40p, user request):
	# batch capture for digests. Waits t ms after the scene is up, saves
	# shot_dir()/<name>_NN.png, repeats every t ms for a shots, then quits
	# (its own lifecycle — do not combine with --frames, which quits first).
	# WINDOWED runs only: headless captures are black/impossible (playbook §3);
	# --walk/--force keep driving input between shots, so a t-spaced strip of
	# a moving scene works. A bare --screenshot launch title-boots and films
	# the title/menu lane. 60 physics frames == 1000 ms.
	if screenshot_armed:
		var sdir := shot_dir()
		DirAccess.make_dir_recursive_absolute(sdir)
		var wait_frames := maxi(1, int(round(screenshot_ms * 60.0 / 1000.0)))
		for i in screenshot_amount:
			for wf in wait_frames:
				await get_tree().physics_frame
			await RenderingServer.frame_post_draw    # fully-rendered frame
			var spath := "%s/%s_%02d.png" % [sdir, screenshot_name, i]
			var serr := get_viewport().get_texture().get_image().save_png(spath)
			print("SCREENSHOT_SAVED %s (%d/%d, %s)" % [spath, i + 1,
				screenshot_amount, "ok" if serr == OK else "err %d" % serr])
			# --statedump alongside --screenshot: pair a state .json with
			# every frame (positions/HP/FSM beside the pixels, 40p)
			if statedump_ms > 0:
				var sdn := "OW"
				if not scenes.is_empty() and idx >= 0 and idx < scenes.size():
					sdn = scenes[idx]
				var sdd := _dump_debug_state(sdn,
					"%s_%02d.png" % [screenshot_name, i])
				var sdf := FileAccess.open("%s/%s_%02d.json"
					% [sdir, screenshot_name, i], FileAccess.WRITE)
				if sdf != null:
					sdf.store_string(JSON.stringify(sdd, "\t"))
					sdf.close()
		get_tree().quit()


## Minimal palette repro: 8 base-color squares through the PalcA_016 BGR1
## material. Expected output row: FCFCFC B2B2B2 010101 010101 FCFCFC B2B2B2 010101 010101.
func _debug_palette_strip() -> void:
	var j := SceneLoader.load_json(SceneLoader.scene_json_path("PalcA_016"))
	var table := Palette.scene_table(j)
	print("TABLE BGR1: ", table[0])
	var img := Image.create(8, 1, false, Image.FORMAT_RGBA8)
	var cfg_colors: Array = ["#FFFFFF", "#FF0000", "#0000FF", "#00FF00",
		"#FFFF00", "#FF00FF", "#000000", "#00FFFF"]
	for i in 8:
		img.set_pixel(i, 0, Color(cfg_colors[i]))
	var spr := Sprite2D.new()
	spr.texture = ImageTexture.create_from_image(img)
	spr.centered = false
	spr.position = Vector2(0, 100)  # clear of the UI label
	spr.scale = Vector2(16, 16)  # 8px -> 128px wide, 16px tall
	spr.material = Palette.layer_material(table, 0, "WRBGYMKC")
	add_child(spr)
	cam.position = Vector2(240, 135)
	cam.make_current()


## R5 S1 scene-rando (g_Room_Start:113-118 + g_Room_Start_1a:81): nine reads
## take `scene_used = f.dm_rando[..+rm_name] ?? rm_name`. The TILE FILE is one of
## them — a swapped room renders the SRC room's tile (palettes ride the file,
## p_Room_Start:5 free). Identity when the setting is off (the gate lives inside
## RandoData.scene_swap).
func _swapped_tile() -> String:
	if idx < 0 or idx >= scenes.size():
		return ""
	var src := RandoData.scene_swap(current_room)
	if src == current_room:
		return scenes[idx]
	var tile := str(spawn_db.get("rooms", {}).get(src, {}).get("tile", ""))
	return tile if tile != "" else scenes[idx]


## _View_Data of the scene SHOWN, `_scene_used`: g_Room_Start.gml:340-343 and :769-782.
func _shown_view_bits() -> int:
	return int(scene_view.get(_swapped_tile(), 1))


## The build-site tile pick: _swapped_tile plus the once-per-room evidence line
## (label/music/backdrop/area_prefix stay HOST — NOT in the nine scene_used reads).
func _build_tile_for_room() -> String:
	var t := _swapped_tile()
	if idx >= 0 and idx < scenes.size() and t != scenes[idx]:
		print("RANDO scene %s uses %s (%s)" %
			[current_room, RandoData.scene_swap(current_room), t])
	return t


## `room`: the one that is meant where several share the map, "" = the one that owns it
func _show_scene(i: int, room := "") -> void:
	if scenes.is_empty():
		label.text = "NO SCENE DATA"
		label.visible = true
		return
	if _menus != null:
		_menus.drop_menu()
	idx = wrapi(i, 0, scenes.size())
	current_room = room if room != "" else _room_for_scene(scenes[idx])
	_apply_backdrop()
	_room_light_reset()
	_swap(SceneLoader.build_scene(_build_tile_for_room(), current_room))
	_update_label(scenes[idx])
	_room_start_music(_room_theme())


## The colour behind the room (_BackgroundColor), kept by map and, where rooms that share a
## map differ, by room.
func room_backdrop() -> String:
	if scenes.is_empty():
		return "#010101"
	return str(scene_backdrop.get(current_room, scene_backdrop.get(scenes[idx], "#010101")))


## Per-scene sky/clear colour (GM _BackgroundColor -> draw_clear). Outdoor scenes
## are sky-blue, most interiors/palaces black. Called on every scene entry and by the options.
func _apply_backdrop() -> void:
	var hexcol := "#010101"
	if idx >= 0 and idx < scenes.size():
		hexcol = room_backdrop()
		if backdrop_override != "" and current_room == backdrop_override_room:
			hexcol = backdrop_override   # cutscene BackgroundColor_scene
	# BACKGROUND COLOR BLACK ONLY (update_Pallete_1a:66-69: all_bg_black_only
	# forces C_BLK1) -- the accessibility option for black-tile artifacts
	backdrop_color = Color("#010101") if OptionsMenu.black_bgr else Color(hexcol)
	RenderingServer.set_default_clear_color(backdrop_color)


func _show_overworld() -> void:
	if _menus != null:
		_menus.drop_menu()
	backdrop_color = Color.BLACK
	RenderingServer.set_default_clear_color(Color.BLACK)
	Palette.set_room_mob(Palette.OW_SET)
	_swap(SceneLoader.build_overworld(), true)
	_update_label("OvrwA_00 (overworld)")
	_room_start_music(_ow_theme_for_cell(ow_pcrc), true)


# --- intro arming (Audio_Room_Start.gml:140-304, Audio_update_2.gml:36-53) ---
# A theme's intro is heard once. Only the start of a room makes it ready again, by the
# rules of _rearm_intros; an overworld intro comes back at file select and CONTINUE.
const TOWN_THEMES := ["_Rauru", "_Ruto", "_Saria", "_Mido", "_Nabooru",
	"_Darunia", "_New_Kasuto", "_Old_Kasuto", "_Bulblin"]
const PALACE_THEMES := ["_Dungeon1", "_Dungeon2", "_Dungeon3", "_Dungeon4",
	"_Dungeon5", "_Dungeon6", "_Dungeon7", "_Dungeon8"]
const OW_THEMES := ["_Overworld_Standard", "_Overworld_DeathMountain", "_Overworld_MazeIsland",
	"_Overworld_ValleyOfDeath", "_Overworld_Dragmire", "_Overworld_Makarrha"]
const SCREEN_THEMES := ["_Title", "_FileSelect", "_ContinueSave"]
const ROOM_LONG_THEMES := ["_Boss01", "_Ganon1", "_Ganon2", "_Ganon3", "_ThunderBird",
	"_ShadowBoss01", "_ShadowBoss02", "_Battle1", "_Battle02", "_House01", "_Basement01",
	"_Credits"]                       # Audio_Room_Start.gml:245-304
var _intro_consumed := {}          # themes with <theme>_Intro_CanPlay == 0
## g.town_name (g_Room_Start.gml: get_town_num of the room, houses included), "" elsewhere.
var current_town := ""


## update_explored_data.gml:12-13: the room the marks go to; the randomizer's swapped boss
## rooms count as the room they show.
static func explored_room(cur_room: String) -> String:
	var ov = RandoData.rd(cur_room + "_Scene_Name")
	return str(ov) if ov != null else cur_room


## GM g_Room_Start credit gate (GMX:157-166 / extracted :123-128): the token
## credited for a town-room entry, or "" for a non-town room. TOWN = the S5
## overlay redirect `<rm_name>_Overworld_Town_Name` over the geographic town_name
## (spawns.json `towns`). Pure — probe hook (the caller writes both quest keys).
static func warp_credit_token(cur_room: String, towns_db: Dictionary) -> String:
	var town := str(towns_db.get(cur_room, ""))
	if town == "":
		return ""
	return str(RandoData.rd(cur_room + "_Overworld_Town_Name", town))


## Audio_Room_Start.gml:173-304 at the start of a room with `theme`. `area` = the area's name
## at Link's overworld cell. The original's chain :197-220 is one else-if and no area bears
## two of the names, so it only ever reaches its first two arms.
static func _rearm_intros(consumed: Dictionary, theme: String, area: String,
		in_town: bool, in_palace: bool) -> void:
	var ready := []
	if theme in SCREEN_THEMES:
		ready.append(theme)
		if theme != "_Title":
			ready += OW_THEMES
	ready.append("_Overworld_MazeIsland" if area.contains("DEATH MOUNTAIN")
		else "_Overworld_DeathMountain")
	if not in_town:
		ready += TOWN_THEMES
	if not in_palace:
		ready += PALACE_THEMES
	for t in ROOM_LONG_THEMES:
		if t != theme:
			ready.append(t)
	for t in ready:
		consumed.erase(t)


## Audio_Room_Start.gml for the side-scroll room `current_room`, or for the overworld.
func _room_start_music(theme: String, overworld := false) -> void:
	_rearm_intros(_intro_consumed, theme, _ow_area_name(ow_pcrc),
		not overworld and _room_town() != "",
		not overworld and current_room.begins_with("_Palc"))
	_play_music(theme)
	_drawn_theme = theme


## g.town_name of the room, already at its start (current_town comes with the room's objects).
func _room_town() -> String:
	return str(spawn_db.get("towns", {}).get(current_room, ""))


## --- Phase D: multi-set state (OPTIONS_PARITY_PLAN §Phase D) ------------------
var _music_body_file := ""        # the resolved BODY file (Audio.mus_rm_body)
var _music_body_vol := 1.0        # its add_sound_data volume (audio_sound_gain)
var _music_is_intro := false      # the playing stream is an intro file
var _drawn_theme := ""             # the last room's theme (Audio.rm_music_theme)
var _music_interrupt_pos := -1.0  # exc02 resume point (Audio.mus_rm_body_last_pos)


## Set-aware theme entry (get_audio_theme_track: dm[theme+set] w/ _Default
## fallback). The Default set keeps the exact music.json path shipped since W2
## — AudioSets is consulted only off-Default (zero regression surface).
## `repick` = a theme change: RANDOM sets draw a fresh track then and only
## then (Audio_Room_Start.gml:124-130).
func _theme_entry(theme: String, repick := false) -> Dictionary:
	# HALLOWEEN town music (Audio_Room_Start.gml:135-142): the BODY is the town's shuffled
	# pool track, with the volume and the intro that track has
	if theme == _room_town() and _halloween_music():
		var hw_f := Halloween.town_music_file(theme)
		if hw_f != "":
			for t in AudioSets.db().get("themes", {}).values():
				for tr in t.get("tracks", []):
					if str(tr.file) == hw_f:
						return {"file": hw_f, "vol": tr.vol, "intro": tr.get("intro")}
			return {"file": hw_f, "vol": 1.0}
	if AudioSets.current != "_Default":
		# audio_sets.json writes the second battle theme "_Battle2"
		var alt := AudioSets.resolve("_Battle2" if theme == "_Battle02" else theme, repick)
		if not alt.is_empty():
			return alt
	var e = music_db.get("themes", {}).get(theme)
	return e if e is Dictionary else {}


## Room theme pick + the _SceneMusicThemeException01 redirect
## (Audio_Room_Start.gml:44-89): on the flagged sets (IsabelleChiming/
## SteelCrescent1-5/Wyng — exc01_sets; on RANDOM the flag of the playing body
## asset decides), flagged rooms trade their own theme for the town/dungeon/
## OW-area suite. None of the 143 flagged rooms belongs to a town or a palace, so
## only the OW-area branch of the GM ladder is live here.
## The room's own theme goes by its NAME (:5, :26), never by its tile file.
func _room_theme() -> String:
	var t := str(music_db.get("rooms", {}).get(current_room, ""))
	# R5 S4b: a swapped boss arena plays its ORIGINAL boss music
	# (Audio_Room_Start.gml:27 `val(f.dm_rando[rm+"_Music"], theme)`)
	var mv = RandoData.rd(current_room + "_Music")
	if mv != null:
		t = str(mv)
	# undisguised in any room of Bulblin = battle music (Audio_Room_Start.gml:34-37).
	# The disguise is not on Link yet, so test its condition: the MASK
	# (g_Room_Start.gml:242-247; no room of the town has a BREAK_ layer).
	if _room_town() == "_Bulblin" and not (Player.items & 512):
		return "_Battle02"
	if current_room in music_db.get("exception_rooms", []) \
			and AudioSets.exc01_active(_music_body_file):
		return ow_theme_for_area(_ow_area_name(ow_pcrc))   # Audio_Room_Start.gml:22
	# GameEnd room in quest 2: _WakeZelda -> _WakeZelda2 (Audio_Room_Start
	# .gml:38-41 — gated on the GameEnd1B room name + the resolved theme)
	if t == "_WakeZelda" and SaveGame.quest_num >= 2:
		return "_WakeZelda2"
	if _halloween_music() and (t == "_House01" or t in Halloween.COSTUME_TOWNS):
		return _room_town()                # Audio_Room_Start.gml:111-120
	return t


## Audio_Room_Start.gml:111, 115: a marked street or house of a costume town at Halloween.
func _halloween_music() -> bool:
	return Halloween.enabled and _room_town() in Halloween.COSTUME_TOWNS and _town_kind() != ""


## `<room>_Town_House` / `<room>_Town_Outside`: "House", "Outside", or "" for the other rooms.
func _town_kind() -> String:
	return str(music_db.get("town_kinds", {}).get(current_room, ""))


var _mus_vol := -1
var _music_fade: Tween = null            # the slow start of a track that comes back (_resume_room_body)

## Apply the music-group gain: OptionsMenu volume (mus_vol/10) x the track's
## add_sound_data volume (GM audio_sound_gain, aud_play_sound.gml:14/52) over
## the port's -6 dB base. Every track that starts comes through here, and the slow start of the
## one before ends with that one: in GM the gain belongs to the sound instance.
func apply_music_volume() -> void:
	if _music_fade != null:
		_music_fade.kill()
		_music_fade = null
	if _mus_vol != OptionsMenu.mus_vol:      # a new volume ends the mute of key M
		_mus_vol = OptionsMenu.mus_vol
		GameAudio.set_muted(GameAudio.MUSIC, false)
	if music_player != null:
		music_player.volume_db = linear_to_db(
			maxf(0.0001, OptionsMenu.mus_vol / 10.0 * _music_body_vol))


func _load_music_stream(fname: String, looped: bool):
	var s = load("res://assets/music/" + fname) \
		if ResourceLoader.exists("res://assets/music/" + fname) else null
	# per-asset loop override: mus_Wyng1_Credits "_Loop" 0 (Audio_Create:2873)
	var lp := looped and not AudioSets.loops_off(fname)
	if s is AudioStreamOggVorbis:
		s.loop = lp
	elif s is AudioStreamWAV:
		# the Wyng bank ships .wav bodies; WAV loops via loop_mode + frame range
		s.loop_mode = AudioStreamWAV.LOOP_FORWARD if lp else AudioStreamWAV.LOOP_DISABLED
		if lp:
			s.loop_begin = 0
			s.loop_end = int(s.get_length() * s.mix_rate)
	return s


func _start_body(e: Dictionary, from_pos := 0.0) -> void:
	var body = _load_music_stream(str(e.file), true)
	if body == null:
		return
	_music_is_intro = false
	_music_body_vol = float(e.get("vol", 1.0))
	apply_music_volume()
	music_player.stream = body
	music_player.play(from_pos)


func _on_intro_finished() -> void:
	var e := _theme_entry(_music_theme)
	if e.is_empty() or e.get("file") == null:
		return
	_start_body(e)


## Play a scene's music theme: optional intro once, then the body looping. New music waits
## until the room shows (Audio_Room_Start.gml:152-157, update_change_room.gml:138).
func _play_music(theme: String) -> void:
	var before := music_player.stream
	var was := music_player.playing
	_start_music(theme)
	if _change_timer > 0 and music_player.playing \
			and (not was or music_player.stream != before):
		_hold_music(true)


func _hold_music(on: bool) -> void:
	_music_held = on
	music_player.stream_paused = on or (GameObj.engine_paused and not _app_paused)


func _start_music(theme: String) -> void:
	if theme in SCREEN_THEMES:            # rooms of their own, opened from several places
		_drawn_theme = ""
		_rearm_intros(_intro_consumed, theme, _ow_area_name(ow_pcrc), false, false)
	if theme == _music_theme:
		_intro_consumed[theme] = true      # Audio_Room_Start.gml:146-150
		return
	var prev_file := _music_body_file
	_music_theme = theme
	# a RANDOM set draws for another theme only: a room's goes on with its track after a
	# boss, a fall or the minigame (Audio_Room_Start.gml:122-130)
	var e := _theme_entry(theme, theme != _drawn_theme)
	if e.is_empty() or e.get("file") == null:
		jingle_active = false
		_music_body_file = ""
		music_player.stop()
		for c in music_player.finished.get_connections():
			music_player.finished.disconnect(c.callable)
		return
	_music_body_file = str(e.file)
	_music_interrupt_pos = -1.0
	# same underlying body (per-area OW themes all share mus_Overworld_Body_1a):
	# GM never restarts an unchanged body across an in-OW area switch — only swap
	# the theme string, keep the stream playing (inaudible on the Default set).
	if str(e.file) == prev_file:
		_intro_consumed[theme] = true      # :146-150 again
		if music_player.playing:
			return
	jingle_active = false
	music_player.stop()
	for c in music_player.finished.get_connections():
		music_player.finished.disconnect(c.callable)
	# Audio_update_2.gml:35-53: the intro if it is ready. The minigame's track is started
	# without one (MiniGameA_update.gml:63, NPC_B_update.gml:181).
	var consumed := _intro_consumed.has(theme)
	var w := AudioSets.loop_window(str(e.file))
	var intro = null
	if e.get("intro") != null and not consumed and theme != "_Minigame01":
		intro = _load_music_stream(str(e.intro), false)
	if intro != null or not w.is_empty():
		_intro_consumed[theme] = true
	if intro != null:
		_music_is_intro = true
		_music_body_vol = float(e.get("vol", 1.0))
		apply_music_volume()
		music_player.stream = intro
		music_player.play()
		music_player.finished.connect(_on_intro_finished, CONNECT_ONE_SHOT)
	else:
		# single-file intro+body window (Wyng): a consumed intro starts the
		# body at intro_len + 0.001 (Audio_update_2.gml:36-44)
		_start_body(e, float(w[0]) + 0.001 if not w.is_empty() and consumed else 0.0)


## Loop-window service (Audio_update_2.gml:1-18): single-file intro+body
## tracks (Wyng) loop the BODY WINDOW — when the play position passes
## intro+body, seek back one body length. Runs every physics frame.
func _music_window_tick() -> void:
	if music_player == null or not music_player.playing or _music_is_intro or _music_held:
		return
	if music_player.stream == null:
		return
	var w := AudioSets.loop_window(_music_body_file)
	if w.is_empty():
		return
	var pos := music_player.get_playback_position()
	if pos >= float(w[0]) + float(w[1]):
		music_player.seek(pos - float(w[1]))


## AUDIO SET row live-swap (OptionsMenu_Main_update.gml:189-231): the set
## changed while room music plays — resolve the theme on the new set and swap
## streams carrying the PERCENTAGE played. Intro semantics: an intro swaps
## only into the new set's intro; with no new intro the old intro keeps
## playing and the re-resolved body takes over on finish (the retargeted
## _on_intro_finished already resolves fresh). Same resolved file = no
## restart (GM's audio_is_playing(_BODY) guard).
func music_set_changed() -> void:
	if _music_theme == "":
		return
	var e := _theme_entry(_music_theme, true)
	if e.is_empty() or e.get("file") == null:
		_music_body_file = ""
		return
	_music_body_file = str(e.file)
	_music_interrupt_pos = -1.0
	if music_player == null or not music_player.playing or jingle_active:
		return
	var cur_len := 0.0
	if music_player.stream != null:
		cur_len = music_player.stream.get_length()
	var pct := 0.0
	if cur_len > 0.0:
		pct = music_player.get_playback_position() / cur_len
	if _music_is_intro:
		if e.get("intro") == null:
			return                     # old intro rides out; body re-resolved
		var intro = _load_music_stream(str(e.intro), false)
		if intro == null or intro == music_player.stream:
			return
		for c in music_player.finished.get_connections():
			music_player.finished.disconnect(c.callable)
		_music_body_vol = float(e.get("vol", 1.0))
		apply_music_volume()
		music_player.stream = intro
		music_player.play(intro.get_length() * pct)
		music_player.finished.connect(_on_intro_finished, CONNECT_ONE_SHOT)
	else:
		var body = _load_music_stream(str(e.file), true)
		if body == null or music_player.stream == body:
			return
		_music_body_vol = float(e.get("vol", 1.0))
		apply_music_volume()
		music_player.stream = body
		_music_is_intro = false
		music_player.play(body.get_length() * pct)


## GM music-group jingle (aud_play_sound.gml:25-44): stop ALL music, play the
## jingle as the sole music stream; the room body restarts (post-intro) once it
## ends (Audio_update_2:30-76). Registered as GameAudio.jingle_cb so every jingle
## call site (item pickups, level-up, save, fanfares, place-crystal) inherits it.
var jingle_active := false

func play_jingle(theme: String) -> void:
	var stream := GameAudio.resolve_stream(theme)
	if stream == null:
		return
	# exc02 resume point (aud_play_sound.gml:25-31 + Audio_update.gml:36-39):
	# a flagged jingle interrupting a flagged PLAYING BODY remembers the body
	# position; the post-jingle restart seeks back to it with a fade-in.
	_music_interrupt_pos = -1.0
	if music_player.playing and not _music_is_intro and not jingle_active \
			and AudioSets.exc02_theme(theme) \
			and AudioSets.exc02_asset(_music_body_file):
		_music_interrupt_pos = music_player.get_playback_position()
	# aud_play_sound.gml:25-44: loop 0, whatever the file's kind
	if stream is AudioStreamOggVorbis:
		stream.loop = false
	elif stream is AudioStreamWAV:
		stream.loop_mode = AudioStreamWAV.LOOP_DISABLED
	for c in music_player.finished.get_connections():
		music_player.finished.disconnect(c.callable)
	music_player.stop()                    # audio_group_stop_all(1)
	_music_is_intro = false
	# aud_play_sound.gml:14-19, 50-53: its own volume; _resume_room_body puts the room's back
	_music_body_vol = float(GameAudio.theme_entry(theme).get("vol", 1.0))
	apply_music_volume()
	music_player.stream = stream
	music_player.play()
	jingle_active = true
	music_player.finished.connect(_on_jingle_finished, CONNECT_ONE_SHOT)


func _on_jingle_finished() -> void:
	jingle_active = false
	_resume_room_body()


## Restart the current room theme's BODY only, no intro (GM Audio_update_2:38-56
## resumes the body from after the intro — Intro_CanPlay was already spent on the
## room's own entry, so the fanfare's tail hands straight back to the loop).
## exc02 tail (Audio_update_2:61-73): an interrupted flagged body resumes at
## its saved position with a 0 -> vol fade over 500 ms.
func _resume_room_body() -> void:
	var e := _theme_entry(_music_theme)
	if e.is_empty() or e.get("file") == null:
		return
	var body = _load_music_stream(str(e.file), true)
	if body == null:
		return
	for c in music_player.finished.get_connections():
		music_player.finished.disconnect(c.callable)
	_music_is_intro = false
	_music_body_vol = float(e.get("vol", 1.0))
	apply_music_volume()
	music_player.stream = body
	var resume := _music_interrupt_pos
	_music_interrupt_pos = -1.0
	if resume > 0.0 and AudioSets.exc02_asset(str(e.file)) \
			and str(e.file) == _music_body_file:
		music_player.play(resume)
		var target := music_player.volume_db
		music_player.volume_db = -60.0
		_music_fade = create_tween()
		_music_fade.tween_property(music_player, "volume_db", target, 0.5)
	else:
		music_player.play()
	# single-file window: skip a never-replaying embedded intro
	var w := AudioSets.loop_window(str(e.file))
	if resume <= 0.0 and not w.is_empty():
		music_player.seek(float(w[0]) + 0.001)


# --- per-area overworld music (GM Audio_Room_Start:63-89) --------------------
## Area name at an OW cell (dg_AreaNames[pcrc]); column-major like the tsrc grid
## and the pause map's _area_name_at (pause_menu.gd:433).
func _ow_area_name(c: Vector2i) -> String:
	if _ow_area_names.is_empty():
		var f := ModFiles.open("res://data/ow_tile_data/ow_area_names.json")
		if f != null:
			var d = JSON.parse_string(f.get_as_text())
			if typeof(d) == TYPE_DICTIONARY:
				_ow_area_names = d.get("names", [])
				_ow_area_cells = Marshalls.base64_to_raw(str(d.get("cells", "")))
	var i := c.x * ow_grid_h + c.y
	if i >= 0 and i < _ow_area_cells.size() and not _ow_area_names.is_empty():
		var n := int(_ow_area_cells[i])
		if n < _ow_area_names.size():
			return str(_ow_area_names[n])
	return ""


## GM's substring ladder (Audio_Room_Start:65-88): area name -> OW theme. Order
## matters (checked top-down); the area names are distinct so no false overlaps
## (e.g. "VALLEY OF DEATH" never matches "DEATH MOUNTAIN"). Static: probe hook.
static func ow_theme_for_area(a: String) -> String:
	if a.contains("DEATH MOUNTAIN"):
		return "_Overworld_DeathMountain"
	elif a.contains("MAZE ISLAND"):
		return "_Overworld_MazeIsland"
	elif a.contains("VALLEY OF DEATH"):
		return "_Overworld_ValleyOfDeath"
	elif a.contains("DRAGMIRE"):
		return "_Overworld_Dragmire"
	elif a.contains("MAKARRHA"):
		return "_Overworld_Makarrha"
	return "_Overworld_Standard"


func _ow_theme_for_cell(c: Vector2i) -> String:
	return ow_theme_for_area(_ow_area_name(c))


## The theme of the area under Link, chosen when the overworld starts and kept until he
## leaves it: a step or a flute warp into another area starts no room (Audio_Room_Start.gml:22,
## 63-89 is the only place that sets rm_music_theme).
func _set_ow_music() -> void:
	if ow_player == null:
		return
	var t := _ow_theme_for_cell(ow_player.pcrc_cell)
	if t != _music_theme:
		_play_music(t)


## g_Room_End.gml:13-39: leaving a room ends its dialogue, without a sound.
func _shut_dialogue() -> void:
	if DialogueBox.is_open and is_inside_tree():
		for d in get_tree().get_nodes_in_group("dialogue_ui"):
			d.shut()


## What the next room's Link keeps: GM's is one persistent instance.
var _pc_carry := {}


## `same_room`: from a side-scroll room into itself, where the spells go on.
func _swap(node: Node2D, to_overworld := false, same_room := false) -> void:
	# g_Room_Start.gml:712-737: the overworld ends the spells, and so does a side-scroll room
	# unless Link comes from that same room (`coming_from != RM_A || rm_name != _rm_name_PREV`)
	if not same_room:
		Player.spells_active = 0
		# CuccoSpell2: bit 8 is set again while it is Active (never saved — a file load
		# always boots human)
		if Player.MOD_PC_CUCCO_1 and Player.cucco2_acquired \
				and Player.cucco2_active and Player.cucco2_option:
			Player.spells_active |= 8
	_had_boss = false         # don't fire boss-defeat from leaving a boss room
	_bgr_flash = 0            # p_Room_Start.gml:11-15 (Flash_Bgr_timer2 stays)
	spell_ready_flash = 0
	_vlb_x = -1               # g_Room_Start.gml:198-199 view_lock reset
	_vlb_gated = false
	_vlb_catchup = false
	# g_Room_End.gml:7-10: `if (!area_is_ow(f.reen)) counter1 = 0;` -- f.reen
	# = the destination (update_change_room_1a.gml:22), so every room change
	# INTO a side-scroll room resets counter1; entering the overworld does not.
	if not to_overworld:
		GameObj.gcounter1 = 0
		if not same_room:
			Player.spell_history = [0]    # g_Room_Start.gml:720-725
	_shut_dialogue()                  # g_Room_End.gml:13-39
	if player != null:
		_pc_carry = player.carry_out()
		player.queue_free()
		player = null
	if is_inside_tree():
		free_pc_projectiles(get_tree())
		for old in get_tree().get_nodes_in_group("spawned"):     # GOB_rm_end_clean_up_1.gml:1-18
			if old is GameObj and old.dead_row != "" and not old.is_queued_for_deletion():
				_area_dead.erase(old.dead_row)                   # still dying: it is there again
		free_room_objects(get_tree())
	GameObj.g_room_start_draws()     # g_Room_Start.gml:10-17, every room type
	if current:
		current.queue_free()
	current = node
	if current == null:
		label.text = "LOAD FAILED"
		label.visible = true
		return
	add_child(current)
	world = current.get_node_or_null("TileWorld")   # null on the overworld
	var size: Vector2i = current.get_meta("map_size_px", Vector2i(512, 1024))
	_apply_room_cam_limits()
	if world != null:
		# the GAMEPLAY view (g_Room_Start.gml:315-342 room size + page lock);
		# it snaps to the placed PC (:758-782) before the room's objects are
		# created (_room_entry_view_snap)
		var vbits := _shown_view_bits()
		GmView.room_start(size.x, size.y, vbits)
		EnemyBubble.chain = world.chain
	cam.position = Vector2(size) / 2.0
	cam.make_current()


## g_Room_Start.gml order: the PC is placed (:749-765), the view is placed
## from it (:758-782), THEN GameObjectMgr_Room_Start creates the room's
## objects (:812) -- whose inits read viewXC/viewYC/viewYT (Boss_init_2.gml:10,
## Carock_init2.gml:18/34). So the GmView entry snap is taken here, right
## after the PC placement and before _populate_spawns.
func _room_entry_view_snap() -> void:
	if world != null and player != null and GmView.needs_snap:
		_gm_view_update(false)


## Room bounds for the cameras that do NOT follow GmView: the overworld avatar
## camera and the free debug camera (no PC spawned). Once a PC stands in a
## side-scroll room, _sync_drawn_view opens these limits and centres the
## camera on GmView every frame (D-6); F11 (PC despawn) re-applies them.
func _apply_room_cam_limits() -> void:
	if current == null or cam == null:
		return
	var size: Vector2i = current.get_meta("map_size_px", Vector2i(512, 1024))
	cam.limit_left = 0
	cam.limit_top = 0
	cam.limit_right = size.x
	cam.limit_bottom = size.y
	# View&2 centre-lock (g_Room_Start.gml:1149-1156): View bit $2 OR
	# viewW()>rm_w OR rm_pages_x==2 pins the camera x at the room centre once
	# and collapses cam_xl_min/max to rm_w_-viewW_() — 512-wide rooms crop
	# 16px each side instead of scrolling; horizontal scrolling exists only in
	# rooms >= 3 pages wide whose bit $2 is clear. Side-scroll only (the
	# overworld node has no TileWorld and follows the OW avatar freely); with a
	# PC the GmView clamps (cam_xl_min/max) give the same 16..495 crop.
	if world != null:
		var vbits := _shown_view_bits()
		var vpin := view_pin_x(vbits, size.x)
		if not vpin.is_empty():
			cam.limit_left = int(vpin[0])
			cam.limit_right = int(vpin[1])


## PC projectiles (ProjectileFriendly — sword beam, FIRE flame) are
## non-persistent GM instances (ProjectileFriendly.object.gmx <persistent>0),
## so room_goto destroys them. Every port room change (walk/door travel,
## overworld in/out, death rebuild, file/continue entry) passes _swap. Leaving
## the tick groups NOW keeps a same-tick rebuild from ticking them against the
## next room; queue_free does the rest.
static func free_pc_projectiles(tree: SceneTree) -> void:
	if tree == null:
		return
	for grp in ["beams", "player_flames"]:
		for pp in tree.get_nodes_in_group(grp):
			pp.remove_from_group(grp)
			pp.queue_free()


## The room's own objects (the "spawned" group) are non-persistent GM instances:
## room_goto destroys them with the room, whatever comes next (another room,
## the overworld, the title). _populate_spawns only covers room -> room.
static func free_room_objects(tree: SceneTree) -> void:
	for old in tree.get_nodes_in_group("spawned"):
		old.queue_free()


## GM g_Room_Start.gml:1149-1156 — the horizontal view lock, verbatim:
##   if (_LOCK&$2 || viewW()>rm_w || rm_pages_x==2)
##       set_camera_xy(rm_w_-viewW_(), y);  view_lock_rm |= $3;
## While view_lock_rm&$3, cam_xl_min()/cam_xl_max() BOTH return rm_w_-viewW_()
## (whole files) — the clamp collapses to the room centre. VIEW_W = 480 (the
## wide view, g_Create:653); rm_pages_x = rm_w>>8 (g_Room_Start:456). The PC
## itself is NOT blocked at the view edge (that is view_lock_boss behavior).
## Returns the collapsed [limit_left, limit_right] or [] for a free camera.
static func view_pin_x(view_bits: int, room_w: int) -> Array:
	if (view_bits & 2) or 480 > room_w or (room_w >> 8) == 2:
		return [(room_w >> 1) - 240, (room_w >> 1) + 240]
	return []


func _update_label(name_str: String) -> void:
	if current == null:
		return
	var st: Dictionary = current.get_meta("stats", {})
	label.visible = _debug_shown and not clean_hud
	label.text = "%s  [%d/%d]  cells:%d solids:%d skip:%d" % [
		name_str, idx + 1, scenes.size(),
		st.get("cells", 0), st.get("solids", 0), st.get("skipped_cells", 0)]
	if dbg_last_travel != "":                 # DEV: how this scene was entered
		label.text += "  " + dbg_last_travel


## SceneDirector: the top-level game mode, dissolving main.gd's implicit
## ow_player/player flags into an explicit FSM. Boot → (splash) → Title →
## FileSelect → SideScroll ↔ Overworld; Encounter is an Overworld→SideScroll
## transition; dialogue/raft/entry-walk are sub-states of their mode.
## TITLE/FILE_SELECT are SceneDirector modes, not MenuDirector states — GM
## models them as ROOMS (rmB_Title / rmB_FileSelect, whole-frame owners with
## their own music and no sim; g_Step.gml:111-115 room-type dispatch).
## ADVENTURES is the port's own page between the title and the file select (ui/adventure_select.gd).
enum Mode { BOOT, TITLE, FILE_SELECT, SIDE_SCROLL, OVERWORLD, ADVENTURES }
var mode := Mode.BOOT
const _MODE_NAMES := ["BOOT", "TITLE", "FILE_SELECT", "SIDE_SCROLL", "OVERWORLD", "ADVENTURES"]


## The single choke point for mode changes — the SceneDirector's core. Every
## transition (boot spawn, side ↔ overworld, encounter) routes here, giving one
## place to hang enter/exit hooks later (music, Events room signals, a Player
## SPAWN state). No-ops on a same-mode call, so room-to-room side-scroll travel
## (which re-runs _respawn/_populate) doesn't spuriously re-fire the transition.
func _set_mode(m: int) -> void:
	if m == mode:
		return
	print("MODE ", _MODE_NAMES[mode], " -> ", _MODE_NAMES[m])
	mode = m
	# g_Room_Start.gml:948 creates the HUD in "A" rooms only: none on the
	# overworld ("C") or the title / file / death screens ("B")
	if _hud != null:
		_hud.visible = m == Mode.SIDE_SCROLL


## QUIT-APP menu (update_QuitAppMenu; task #208a). Pumped every frame; while
## open it freezes the sim (main returns early) mirroring gui_state_QUIT_APP.
var _quit_menu: QuitAppMenu = null


# ===================== W4 title lane (Boot/Title/FileSelect) ================
var _hud: HUD = null                 # HUD ref (hidden outside action modes)
var _surface_ui: CanvasLayer = null  # dialogue + menus + B-room screens (see _ready)
var _gm_menus: Control = null        # in it: what a room change covers (_sync_blank)
var _gm_top: Control = null          # and what it covers only while it is not in use: options, quit box
var _title: TitleScreen = null
var _fsel: FileSelect = null
var _adventures: AdventureSelect = null
var _boot_splash := -1               # obj_start splash frame; -1 = not armed
var _pending_exit := ""              # deferred CONT re-entry (mirrors _death_cell)


## obj_start_Step.gml:4-11: 7 frames (DURATION1=$07, Create:52) — 0-2 clear
## $747474 (COLOR1 = p.C_GRY3), 3-6 clear p.C_BLK1, then goto_title_rm().
## After a choice on the page of adventures the player has just come from the file select: there again.
func _tick_boot() -> void:
	if _boot_splash < 0:
		return                        # fast-path boot: idle until _ready spawns
	RenderingServer.set_default_clear_color(
		MenuDirector.boot_splash_color(_boot_splash))
	_boot_splash += 1
	if _boot_splash >= MenuDirector.BOOT_SPLASH_FRAMES:
		_boot_splash = -1
		if ModInfo.chosen:
			_leave_run()
			TitleScreen.mask_armed = false     # its bars are for the first title that one sees
			_enter_file_select()
		else:
			goto_title()


## goto_title_rm.gml: reset counters/pc_lock/cutscene/game_end_state,
## f.reen = EXIT_NAME_GAME_START, clear the room history, stop the music
## group, room_goto_(rmB_Title). Port: tear the live room down, clear the
## death/continue snapshots, build the TitleScreen node, pin the camera
## (TitleScreen_Create.gml:433-435).
func goto_title() -> void:
	_leave_run()
	_title = TitleScreen.new()
	add_child(_title)
	# camera: set_camera_xy(rm_w_-viewW_(), rm_h-viewH()-3) = (16, -17);
	# free limits — the view rides above the 512x256 title room
	cam.limit_left = -100000
	cam.limit_top = -100000
	cam.limit_right = 100000
	cam.limit_bottom = 100000
	cam.offset = Vector2.ZERO
	cam.position = Vector2(TitleScreen.CAM_XL + 240, TitleScreen.CAM_YT + 135)
	cam.make_current()
	_set_mode(Mode.TITLE)
	_play_music("_Title")            # intro + body (Audio_Create.gml:1985)


## The part of goto_title before the title itself: nothing is left of the room, or of the screen that was there.
func _leave_run() -> void:
	if _soak_killboss_frame >= 0:
		print("SOAK_GOTO_TITLE from=%s" % current_room)
	stop_music()
	_shut_dialogue()
	_death_cell = Vector2i(-1, -1)   # ds_map_clear(g.dm_room_history)
	_death_room = ""
	_pending_exit = ""
	_drop_exit()                     # g_Room_End.gml:49-54; ChangeRoom_timer runs on
	_bgr_flash = 0
	game_end_state = 0               # goto_title_rm.gml: g.game_end_state = 0
	GameObj.gcounter1 = 0            # g_Room_Start.gml:1012-1014 (_ROOM_B1 title)
	cutscene_active = false          # g.cutscene = 0 (goto_title_rm)
	cutscene_cam_x = -1.0
	quest_timer_state = 1            # re-armed for the next run (file_load:24)
	_vlb_x = -1
	Player.spells_active = 0
	Player.cucco2_option = true      # g_Room_Start.gml:1020-1022
	Player.cucco2_acquired = false
	Player.cucco2_active = false
	if ow_player != null:
		_exit_ow_mode()
	if player != null:
		player.queue_free()
		player = null
	if is_inside_tree():
		free_room_objects(get_tree())
	GameObj.g_room_start_draws()     # rmB_Title's g_Room_Start
	Halloween.deal_town_music()      # Audio_Room_Start.gml:95, coming_from FILE
	if current != null:
		current.queue_free()
		current = null
	world = null
	_free_screens()
	label.text = ""
	RenderingServer.set_default_clear_color(Color("#010101"))


func _free_screens() -> void:
	for s in [_title, _adventures, _fsel]:
		if s != null:
			s.queue_free()
	_title = null
	_adventures = null
	_fsel = null


## rmB_Title tick (g_Step_B1.gml:8-10 → update_TitleScreen). Start →
## rmB_FileSelect (update_TitleScreen.gml:4-6).
func _tick_title() -> void:
	if _title == null:
		return
	GameObj.step_timer_b()           # g_Step.gml:76-79 asks for no room type
	ModInfo.it_runs()
	_title.tick()
	if _title.start_pressed:
		_enter_file_select()


## The page of adventures over the file select, which waits below it with the name typed so far
func _enter_adventures() -> void:
	_fsel.hide()
	_adventures = AdventureSelect.new()
	_surface_ui.add_child(_adventures)
	_adventures.open()
	_set_mode(Mode.ADVENTURES)


func _tick_adventures() -> void:
	if _adventures == null:
		return
	GameObj.step_timer_b()
	_adventures.tick()
	if _adventures.leave:
		_adventures.queue_free()
		_adventures = null
		_fsel.show()
		_set_mode(Mode.FILE_SELECT)


func _enter_file_select() -> void:
	_free_screens()
	RenderingServer.set_default_clear_color(Color("#010101"))
	_fsel = FileSelect.new()
	_surface_ui.add_child(_fsel)
	_fsel.open()
	GameObj.g_room_start_draws()     # rmB_FileSelect's g_Room_Start
	Halloween.deal_town_music()
	_set_mode(Mode.FILE_SELECT)
	# scene "_FileSelect_00" -> theme "_FileSelect" (RoomData_Create.gml:941,
	# Audio_Room_Start.gml:15-17)
	_play_music("_FileSelect")


## rmB_FileSelect tick. When the NextLife hand-off completes (counter1 ==
## 121, NextLifeScreen_Step), boot the run at the FILE-rung continue room
## (f.reen_new_run = get_continue_reen(), FileSelect_Main_update.gml:56).
func _tick_file_select() -> void:
	if _fsel == null:
		return
	GameObj.step_timer_b()           # g_Step.gml:76-79, the lives screen too
	ModInfo.it_runs()
	_fsel.tick()
	if _fsel.run_ready:
		_fsel.queue_free()
		_fsel = null
		file_run_start_resets()
		_exit_history.clear()          # g_Room_Start.gml:170-173
		ow_encounter_type = 0          # g_Room_Start.gml:219
		_pc_carry.erase("control1_timer")   # :223
		GameObj.g_room_start_draws()   # rmB_NextLife's g_Room_Start
		Halloween.deal_town_music()
		start_run_at(MenuDirector.continue_exit("", SaveGame.cont_town))
	elif _fsel.adventures_wanted:
		_fsel.adventures_wanted = false
		_enter_adventures()
	elif AdventureSelect.back_pressed() and _fsel.state == FileSelect.STATE_MAIN and not _fsel.covered \
			and AdventureSelect.can_open():
		_enter_adventures()          # B does nothing on this page of the original


## g_Room_Start.gml:214-238: `room == rmB_NextLife && coming_from ==
## coming_from_FILE` zeroes kill_count1/kill_count2 (:236-237) — the FileSelect
## -> NextLife hand-off above. The `_ROOM_A && !_Quest_Started` arm (:204-212,
## kill counts :210-211) fires only on a fresh quest, which GM also enters
## through FileSelect (init_new_save_file.gml:8 clears _Quest_Started; the
## quest-2 rollover returns to the title, Cutscene_GameEnd_1B_update.gml:572),
## with no kill possible in between — so this one site covers both. The
## game-over CONTINUE path (coming_from CONT, continue_run) keeps all of this.
static func file_run_start_resets() -> void:
	Player.xp_drain = 0              # g_Room_Start.gml:372
	Player.restore_timer_hp = 0      # :225-226
	Player.restore_timer_mp = 0
	PauseMenu.spell_selected = 1     # :227-228
	spell_ready = 0
	GameObj.kill_count1 = 0
	GameObj.kill_count2 = 0


func stop_music() -> void:
	_hold_music(false)
	music_player.stop()
	_music_theme = ""                 # next _play_music re-triggers


## coming_from FILE / CONT: Link starts at the exit get_continue_reen.gml names.
func start_run_at(exit_name: String) -> void:
	exit_name = _door_there(exit_name)
	var room := _dest_room(exit_name)
	print("RUN_START ", exit_name)
	dbg_last_travel = "load -> %s" % exit_name     # DEV travel tracker (FILE/CONT entry)
	_change_timer = CHANGE_ENTER + 1          # NextLifeScreen_Step.gml:7-8
	_enter_room(room, exit_name, false, true)


## `exit_name`, or where the game begins if its room is not there or has no door; an adventure's start can be missing
## as well, then it is the North Palace.
func _door_there(exit_name: String) -> String:
	var start := ModInfo.start()
	if start != MenuDirector.EXIT_NPALACE and _find_exit(_dest_room(start), start).get("name", "") != start:
		ModFiles.say("mod.json: \"start\" is \"%s\", and there is no such door" % start)
	for other: String in [start, MenuDirector.EXIT_NPALACE]:
		if _find_exit(_dest_room(exit_name), exit_name).is_empty():
			exit_name = other
	return exit_name


## Game over, CONTINUE. Deferred one frame like death_refresh: called mid-_menus.tick, and
## tearing the scene down there would tick freed nodes. From the overworld (the softlock
## escape) current_room is still the last side-scroll room, as in dm_room_history "_Last_RmA".
func continue_run() -> void:
	_pending_exit = MenuDirector.continue_exit(current_room, SaveGame.cont_town,
		RandoData.rd(current_room + "_Dungeon_Entrance"))


## Options FORCE GAMEOVER (update_QuitAppMenu.gml:148-156): the caller
## applied the xp penalty + death_count += lives + lives = 0; GM goes
## STRAIGHT to rmB_ContinueSave (no GameOver screen).
func force_continue_save() -> void:
	if player == null or _menus == null:
		return
	stop_music()                     # Audio.mus_rm_body = 0 (:152)
	_shut_dialogue()
	_drop_exit()
	_menus.open_continue_save(player)


## update_QuitAppMenu.gml:14 room/gui gate -> the QuitAppMenu pump context.
## rmB_Title / rmB_FileSelect -> QUIT_APP (the combo quits the app); a live
## "A" room (side-scroll) while gui_state is NONE/PAUSE/LEVEL_UP (or a dialogue
## box is up) -> BOX; otherwise no open (a full menu owns gui_state).
func _quit_ctx() -> int:
	if mode == Mode.ADVENTURES and (_adventures.doing == AdventureSelect.Doing.PICKING or _adventures.quiet > 0):
		return QuitAppMenu.Ctx.NONE
	if mode == Mode.TITLE or mode == Mode.FILE_SELECT or mode == Mode.ADVENTURES:
		return QuitAppMenu.Ctx.QUIT_APP
	# the overworld is room_type "C" (rmC_Overworld_A): update:14 rejects it, so
	# Escape and the pad combo do nothing there
	if mode == Mode.SIDE_SCROLL and _menus != null \
			and _menus.gui_state in [MenuDirector.GuiState.NONE,
				MenuDirector.GuiState.PAUSE, MenuDirector.GuiState.LEVEL_UP]:
		return QuitAppMenu.Ctx.BOX
	return QuitAppMenu.Ctx.NONE


## A run that begins without a file, as a trial from the editor does: Link has what a new game would give him.
func _start_values() -> void:
	if ModFiles.outside(Balance.FILE) == "":
		return
	var d := SaveGame._new_file("", 1, {}, {})
	Player.atk_level = d.atk
	Player.level_mag = d.mag
	Player.level_lif = d.lif
	Player.cont_pieces_hp = d.cont_pieces_hp
	Player.cont_pieces_mp = d.cont_pieces_mp
	Player.recompute_stat_max()
	Player.hp = Player.HP_MAX
	Player.mp = Player.MP_MAX
	Player.lives = d.lives
	Player.xp = d.xp
	Player.items = d.items
	Player.spells_learned = d.spells
	Player.skills = d.skills


func _physics_process(_delta: float) -> void:
	# --inputscript playback (40p, game-cli.md): timed force_held masks.
	# Runs BEFORE the engine-pause gate so a script can never be starved,
	# and counts every physics frame from boot (frame 0 = first tick).
	if not _inscript.is_empty():
		if _inscript.has(_inscript_frame):
			GameInput.force_held = int(_inscript[_inscript_frame])
		_inscript_frame += 1
	# key latches from _unhandled_key_input become THIS tick's edges and are
	# cleared every tick (a press the A2 slot cannot see is lost, like GM's
	# Magic_pressed under a menu) — PORT_CONTRACT §2
	_kb_tab_tick = _kb_tab_latch
	_kb_tab_latch = false
	# update_QuestTimer sits ABOVE the can_update_frame gate (g_Step.gml:18-22)
	# and checks it itself (update_QuestTimer.gml:7)
	_quest_timer_tick(Time.get_ticks_usec())
	# g_Step.gml:17 update_game_window_1a, with the buttons of the last Input_update2
	GameInput.poll_keys()
	if mode != Mode.ADVENTURES or _adventures.quiet == 0:
		OptionsMenu.window_step(_menus)
	# DEL engine pause (dev tool): halt the whole game tick. HitboxOverlay and
	# DebugMenu are separate nodes and keep processing, so the hitbox viewer stays
	# live and the crosshair still moves for a paused screenshot.
	var stopped := GameObj.engine_paused and not _app_adv        # can_update_frame.gml
	_update_app_pause(GameInput.other_held(3), GameInput.other_held(4),
		GameInput.pad_down(GameInput.PAD_LT) and GameInput.pad_down(GameInput.PAD_RT)
			and GameInput.pad_down(JOY_BUTTON_RIGHT_SHOULDER),
		GameInput.pad_down(JOY_BUTTON_LEFT_SHOULDER))
	_surface_end.show_version(Input.is_physical_key_pressed(KEY_F8))      # Surface_Step.gml:95
	if stopped:
		return
	# g_Step.gml:24 counter0 = (counter0 + 1) & 255, right after can_update_frame
	GameObj.gcounter0 = (GameObj.gcounter0 + 1) & 255
	_mute_keys()                              # g_Step.gml:28 Audio_update
	GameInput.poll()                          # g_Step.gml:31 Input_update2
	if _held_0 != 0:
		_held_0 = GameInput.held              # Input_update2.gml:21-28
	# QUIT-APP combo poll + the CONTINUE-SAVE confirm box (update_QuitAppMenu:
	# the GM global-step slot, state-gated per update:14). While it owns the
	# frame the sim is frozen (gui_state_QUIT_APP) — run only the audio
	# services and bail before the mode tick.
	if _quit_menu != null and _quit_menu.tick(_quit_ctx()):
		Svc.audio.fire_tick()
		_music_window_tick()
		_surface_step_shake()
		return
	# g_Step.gml:56: the options come before the room change, which stands still under them
	if _changing_room() and _options_in_change():
		Svc.audio.fire_tick()
		_music_window_tick()
		_surface_step_shake()
		return
	# g_Step.gml:60: while the room changes nothing else of the game runs
	if _update_change_room():
		_held_0 = 0
		Svc.audio.fire_tick()
		_music_window_tick()
		_surface_step_shake()
		return
	match mode:
		Mode.OVERWORLD:
			_tick_overworld()
		Mode.SIDE_SCROLL:
			_tick_side_scroll()
		Mode.TITLE:
			_tick_title()
		Mode.FILE_SELECT:
			_tick_file_select()
		Mode.ADVENTURES:
			_tick_adventures()
		Mode.BOOT:
			_tick_boot()   # splash when armed; else idle until _ready spawns
	# fire-crackle service (GM Audio_update at g_Step:28 runs every frame,
	# any mode): torches/flames/fire projectiles set a request each tick;
	# unserviced frames stop the crackle (Audio_update_1:9-37).
	Svc.audio.fire_tick()
	# Wyng single-file body-window loop service (Audio_update_2.gml:1-18)
	_music_window_tick()
	_surface_step_shake()


var _app_paused := false                # g.app_paused; the game stands, the sound goes on
var _app_adv := false                   # g.app_adv_frame: one step all the same
var _app_adv_held := 0                  # g.adv_frame_held_counter
var _app_pad := [false, false, false]   # the last frame's o3, o4 and lb

## update_app_pause.gml, after the frame is drawn (Surface_Draw_GUI_End.gml:6): both triggers
## and the right bumper held (`three`) and the left one (`lb`) pressed stop the game. While it
## stands, Other4 gives one step, held for 24 frames all of them; Other3 or Escape ends it.
func _update_app_pause(o3: bool, o4: bool, three: bool, lb: bool) -> void:
	var was := _app_pad
	_app_pad = [o3, o4, lb]
	_app_adv = _app_paused and o4 and not was[1]
	if not o4:
		_app_adv_held = 0
	elif _app_adv_held < 24:
		_app_adv_held += 1
	else:
		_app_adv = _app_paused
	if _app_paused:
		if not o4 and ((o3 and not was[0]) or GameInput.key_pressed(KEY_ESCAPE)):
			_set_app_paused(false)
	if not _app_paused and not GameObj.engine_paused and three and lb and not was[2]:
		_set_app_paused(true)


func _set_app_paused(on: bool) -> void:
	_app_paused = on
	_app_adv = false
	GameObj.engine_paused = on
	_surface_end.show_paused(on)


var _mute_held := {}

## Audio_update_1.gml:1-8: N turns the sounds off and on, M the music, on every screen
## (TOGGLE_SOUND_KEY 78, TOGGLE_MUSIC_KEY 77, Audio_Create.gml:2924-2925).
func _mute_keys() -> void:
	for row in [[KEY_N, GameAudio.SOUND], [KEY_M, GameAudio.MUSIC]]:
		var held := Input.is_key_pressed(row[0]) and _goto_edit == null   # not while a dev types
		if held and not _mute_held.get(row[0], false):
			GameAudio.set_muted(row[1], not GameAudio.is_muted(row[1]))
		_mute_held[row[0]] = held


## Surface_Step.gml:38-73: the ScreenShake countdown + jitter runs in the
## Surface object's step whenever can_update_frame() -- NOT gated by
## gui_state, so it keeps counting under pause / level-up / dialogue / death
## and the fall scene (R-B F15). Runs once per non-engine-paused frame, after
## this frame's g_Step work (a THUNDER cast arms 24 and the countdown starts
## the same frame). Surface is persistent, so a shake armed in a side-scroll
## room and still running when Link leaves plays out in the next one, whatever
## its type.
func _surface_step_shake() -> void:
	_sync_drawn_view()
	BossDirector.step_shake()
	_apply_cam_shake()
	_sync_surface_layers()


## Surface_Draw_End.gml:25,31 clears to black before it draws the shifted
## surface, so a shake bares black at the edges, not more of the room.
class ShakeEdge extends Node2D:
	func _draw() -> void:
		for r in [Rect2(-8, -8, 496, 8), Rect2(-8, 270, 496, 8), Rect2(-8, 0, 8, 270),
				Rect2(480, 0, 8, 270)]:
			draw_rect(r, Color.BLACK)


## Surface_Draw_End.gml:68-74, over everything else: the two bars of the app pause
## (dev_draw_app_paused_icon.gml), and the version as long as F8 is held. The version's black
## ground is (length << 8) wide, so it runs to the screen's edge.
class SurfaceEnd extends Control:
	const VERSION := "V-1.7.12.0"                      # Surface_Create.gml:17
	var version := false
	var paused := false

	func show_version(on: bool) -> void:
		if version != on:
			version = on
			queue_redraw()

	func show_paused(on: bool) -> void:
		if paused != on:
			paused = on
			queue_redraw()

	func _draw() -> void:
		if paused:
			for x in [460, 468]:
				draw_rect(Rect2(x - 1, 239, 4, 16), Color.BLACK)
				draw_rect(Rect2(x, 238, 4, 16), Color("#FF0000"))
		if version:
			draw_rect(Rect2(8, 8, (VERSION.length() << 8) + 2, 10), Color.BLACK)
			UIFont.draw(self, 9, 9, VERSION)

var _surface_end: SurfaceEnd


## The parts of GM's application_surface that do not live in the world: the HUD
## strip is drawn at viewXL / viewYT (HUD_Step.gml:1-3), so it is put on this
## frame's view and shakes with the canvas; the menu layer has no camera and
## gets the same shift.
func _sync_surface_layers() -> void:
	if cam == null or _hud == null or _surface_ui == null:
		return
	_hud.scale = Vector2.ONE / cam.zoom          # 1 in play; the debug camera zooms
	var tl := cam_view_tl(cam)
	_hud.position = tl + Vector2(0, HUD.STRIP_YT) * _hud.scale
	if _fall != null:
		_fall.position = tl                      # FallScene_update.gml:44: view-local
	_sync_blank(tl)
	_surface_ui.offset = -cam.offset


## The unshaken world position of the screen's top-left corner, with the limit
## clamp Camera2D itself applies (overworld and debug camera; side-scroll play
## runs with open limits, cam_to_gm_view).
static func cam_view_tl(c: Camera2D) -> Vector2:
	var half := Vector2(240, 135) / c.zoom
	var tl := c.position - half
	tl.x = minf(maxf(tl.x, c.limit_left), c.limit_right - half.x * 2.0)
	tl.y = maxf(minf(tl.y, c.limit_bottom - half.y * 2.0), c.limit_top)
	return tl


## D-6: what is DRAWN in a side-scroll room is GM's view (view_xview/yview =
## GmView.xl/yt, 480x270), so the Camera2D centre is GmView's centre (viewXC /
## viewYC). Runs once per frame at the _physics_process tail (inside
## _surface_step_shake, which every non-engine-paused frame reaches: the live
## and dialogue branches, frozen menus, the fall scene, the quit box), after
## this frame's last GmView write -- including a room change made by
## _check_exits / a death rebuild / a fall commit. The entry snap is normally
## taken at PC placement (_spawn_pc_at_exit); a snap still due is taken HERE, so
## the first drawn frame is GM's placed view (g_Room_Start.gml:758-782). The shake offset
## (cam.offset, _apply_cam_shake) rides on top. Side-scroll with a PC only:
## the overworld, the title/file-select lanes and the free debug camera keep
## their own camera writes and limits.
func _sync_drawn_view() -> void:
	if mode != Mode.SIDE_SCROLL or player == null or world == null or cam == null:
		return
	if GmView.needs_snap:
		_gm_view_update(false)
	cam_to_gm_view(cam)


## Limit value for an unclamped Camera2D (the title lanes use the same).
const CAM_FREE_LIMIT := 100000


## Centre `c` on GmView with its limits opened, so the screen top-left is
## exactly (GmView.xl, GmView.yt): 256-tall rooms show y -22..247 (the room's
## bottom 8 px hidden, g_Room_Start.gml:769-772), 512-wide rooms crop to x
## 16..495 (:774-778), and the view can sit above the room top -- that band is
## the room background colour, the clear colour _apply_backdrop sets (GM
## set_background_color fills the whole view, update_Pallete_1a.gml:65-85).
## _swap's room limits stay for the free debug camera / overworld; GmView's
## own cam_xl/yt clamps replace them here.
static func cam_to_gm_view(c: Camera2D) -> void:
	if c.limit_left != -CAM_FREE_LIMIT or c.limit_top != -CAM_FREE_LIMIT \
			or c.limit_right != CAM_FREE_LIMIT or c.limit_bottom != CAM_FREE_LIMIT:
		c.limit_left = -CAM_FREE_LIMIT
		c.limit_top = -CAM_FREE_LIMIT
		c.limit_right = CAM_FREE_LIMIT
		c.limit_bottom = CAM_FREE_LIMIT
	c.position = Vector2(GmView.xc(), GmView.yc())


## DEL: toggle the engine pause (freezes all game graphics + sound; distinct from
## the Enter pause menu). Sound = the looping music player + the SFX pool.
func _toggle_engine_pause() -> void:
	if _app_paused:                     # DEL ends the app pause too
		_set_app_paused(false)
		return
	GameObj.engine_paused = not GameObj.engine_paused
	if music_player != null:
		music_player.stream_paused = GameObj.engine_paused or _music_held
	GameAudio.pause_all(GameObj.engine_paused)
	print("ENGINE ", "PAUSED" if GameObj.engine_paused else "resumed",
		"  (speed %d%%)" % int(round(GameObj.engine_speed * 100.0)))


## Base physics rate the sim was authored at (60 fps = GM's 60-frame cadence).
const BASE_PHYS_FPS := 60


## PgUp/PgDn: nudge engine speed in 25% steps (0.25x .. 1.0x). This sim is
## frame-based (fixed px/tick, ignores delta), so Engine.time_scale does nothing;
## the real lever is the physics TICK RATE. Lowering physics_ticks_per_second makes
## every _physics_process-driven thing (player/enemies/tiles) advance proportionally
## slower in real time. Audio pitch follows so sound slows too. Independent of DEL.
func _nudge_engine_speed(step: float) -> void:
	GameObj.engine_speed = clampf(snappedf(GameObj.engine_speed + step, 0.25), 0.25, 1.0)
	Engine.physics_ticks_per_second = int(round(BASE_PHYS_FPS * GameObj.engine_speed))
	if music_player != null:
		music_player.pitch_scale = GameObj.engine_speed
	GameAudio.set_pitch(GameObj.engine_speed)
	print("engine speed: %d%%  (%d tick/s)" % [
		int(round(GameObj.engine_speed * 100.0)), Engine.physics_ticks_per_second])


## OVERWORLD mode: drive the OW avatar, wandering encounter blobs, and OW exits.
## (Raft glide is an input-locked sub-state.) A blob touch or OW exit flips us to
## SIDE_SCROLL mid-frame — the ow_player null-guards bail so the side-scroll body
## doesn't also run this frame; the dispatcher picks it up next frame.
func _tick_overworld() -> void:
	if ow_player == null:
		return
	# rmB_ContinueSave / rmB_NextLife reached from here (the softlock escape):
	# the death screens own the frame until they title out or CONTINUE
	if _menus != null and _menus.gui_state == MenuDirector.GuiState.DEATH:
		_menus.tick(null)
		if mode == Mode.OVERWORLD and _pending_exit != "":
			var pr := _pending_exit
			_pending_exit = ""
			_exit_ow_mode()
			start_run_at(pr)
		return
	# Input_update2.gml:29-42: Start toggles the pause (gui_state NONE; the
	# fall scene never gets here), then g_Step.gml:33-55 exits the frame above
	# Overworld_Step, the game timers and the RandomOG cascade.
	if GameInput.pause_pressed:
		_set_ow_paused(not overworld_paused)
		Svc.audio.play("_ChooseChar" if overworld_paused else "_CursorFileSelect")
	if overworld_paused:
		_ow_softlock_tick()
		return
	Player.self_heal()
	ow_player.tick()                          # walking and the raft ride alike
	if ow_player.pcrc_cell != ow_pcrc and not ow_player.warp_relocated:
		ow_pcrc_map = ow_player.pcrc_cell     # :304 a step, not the warp (:472)
	if ow_player.pcrc_cell != ow_pcrc:
		SecretJokes.mirror_map(current.get_node_or_null("L_OW_TSRC"), ow_player.pcrc_cell)
	TileDB.assign("ts_OverworldAnim01", (GameObj.gcounter0 & 127) >> 5)     # :643-657
	ow_pcrc = ow_player.pcrc_cell
	ow_pc_dir = ow_player.move_dir
	# FLUTE-WARP relocate (Overworld_Step OWRC_CHANGE :480-487): the OW avatar
	# teleported this frame -> run the BAIT + encounter resets Main owns.
	if ow_player.warp_relocated:
		_ow_warp_reset()
	var caught := _tick_ow_monsters()
	# g_Step.gml:76-81, after the whole Overworld_Step (enc updates included):
	# timers + RandomOG, skipped while the flute tune plays. They also run on
	# the frame that sets exit_owrc, so they come before any travel below.
	if ow_player.flute_timer == 0:
		_ow_frame_timers()
	if not caught.is_empty():
		_enter_encounter(caught)
		return          # a blob encounter entered a scene this frame
	_check_ow_exits()
	if ow_player != null and _ow_sparkle != null:
		# BTI boots sparkle runs every OW frame — NOT flute-gated (only the
		# dead VER-1 loop is, Overworld_Step:686-697 vs :699) and live during
		# the raft ride
		_ow_sparkle.tick(ow_player.pcrc_cell)
	if ow_player != null and _ow_hidden != null:
		_ow_hidden.tick()   # hidden-exit pops (Overworld_udp:233, same _C1 gate)
	if ow_player != null and _ow_marks != null:
		_ow_marks.tick()
	if ow_player == null:
		return          # _check_ow_exits entered a scene this frame; the
						# side-scroll mode takes over next frame
	cam.position = ow_player.position + Vector2(8, 8)
	# black-screen gap during the OWRC_CHANGE teleport (Overworld_Step:466
	# g.surf.draw_clear_color = C_BLK1; PC hidden per udp:6). The OW clear color
	# is already black, so hiding the terrain + avatar is the black screen.
	var _warp_black := ow_player.warp_state == OWPlayer.WARP_OWRC_CHANGE
	if current != null:
		current.visible = not _warp_black
	ow_player.visible = not _warp_black
	if _ow_marks != null:
		_ow_marks.visible = not _warp_black


## g.overworld_paused (Input_update2.gml:29-47): reset outside the overworld
## (:44-47) and when an exit fires (Overworld_Step.gml:637-639).
var overworld_paused := false
var _ow_pause_text: OWPauseText = null
var _ow_softlock_timer := 0              # global.OverworldSoftlock_timer
const OW_SOFTLOCK_DURATION0 := 180       # g_Create.gml:70


## Overworld_Draw.gml:145-149 "PAUSED!" at Pause_xl/yt (Overworld_udp.gml):
## viewXC - (7 glyphs * 8 >> 1) = 240 - 28, viewYC - 4 = 135 - 4.
class OWPauseText extends Control:
	const TEXT := "PAUSED!"
	const AT := Vector2(212, 131)
	func _draw() -> void:
		UIFont.draw(self, AT.x, AT.y, TEXT)


## Overworld_Draw clears PC_can_draw / Encounters_can_draw / BAIT_can_draw /
## BootsTileIndicator_can_draw / HiddenExitIndicator_can_draw as it draws, and
## only Overworld_Step re-arms them. The paused frames skip that step, so GM
## shows the bare map and the text.
func _set_ow_paused(on: bool) -> void:
	overworld_paused = on
	_ow_softlock_timer = 0
	for n in [ow_player, _ow_sparkle, _ow_hidden, _ow_marks, _bait_node]:
		if n != null:
			n.visible = not on
	if is_inside_tree():
		for m in get_tree().get_nodes_in_group("ow_monsters"):
			m.visible = not on
	if on and _ow_pause_text == null:
		_ow_pause_text = OWPauseText.new()
		_surface_ui.add_child(_ow_pause_text)
	if _ow_pause_text != null:
		_ow_pause_text.visible = on


## g_Step.gml:35-53: LT + RT + B (or Ctrl + Backspace) held on the pause arms
## 180 and counts it down; at 0 -> room_goto_(rmB_ContinueSave), no penalty.
func _ow_softlock_tick() -> void:
	if not _ow_softlock_held():
		_ow_softlock_timer = 0
	elif _ow_softlock_timer == 0:
		_ow_softlock_timer = OW_SOFTLOCK_DURATION0
	else:
		_ow_softlock_timer -= 1
		if _ow_softlock_timer == 0 and _menus != null:
			_set_ow_paused(false)
			stop_music()
			_menus.open_continue_save(null)


## g_Step.gml:35
func _ow_softlock_held() -> bool:
	return Input.is_key_pressed(KEY_CTRL) and Input.is_key_pressed(KEY_BACKSPACE) \
		or GameInput.other_held(5) and GameInput.other_held(6) and GameInput.other_held(1)


## SIDE_SCROLL mode: the room gameplay tick (player + enemies + spawners + tiles
## + exits). Dialogue freeze and scene-entry auto-walk are inline sub-states.
func _tick_side_scroll() -> void:
	if player == null:
		return
	# pending death: the same room again, by the same exit (update_change_room_1a.gml:14-18)
	if _death_cell.x >= 0:
		var c := _death_cell
		_death_cell = Vector2i(-1, -1)
		var again := TrialStart.place(player)
		if again != TrialStart.NOWHERE:
			_go_on_at(again, c)
			return
		if not _exit_enter.is_empty():
			_change_timer = CHANGE_ENTER + 1
			_from_death = true                # coming_from DEAD
			_enter_room(current_room, str(_exit_enter.name))
			_from_death = false
			return
		_show_scene(idx, _death_room if trial_room != "" else "")   # a dev start in the middle of a room
		if _death_room != "":
			current_room = _death_room       # _show_scene reset it to the tile owner
			_death_room = ""
		_room_start_pcrc()
		_respawn_player_at(c.x, c.y)          # -> _populate_spawns reads current_room
		return
	# pending CONTINUE (game over, W4): re-enter at the get_continue_reen exit
	# — GM does NOT rebuild the death room (update_change_room_1a.gml:27-29).
	if _pending_exit != "":
		var pr := _pending_exit
		_pending_exit = ""
		start_run_at(pr)
		return
	_out_of_bounds_fail_safe()
	# Tab (port-only debug spell cycle, see _cycle_spell) applied in-tick
	if _kb_tab_tick:
		_cycle_spell()
	# FASTER MOVEMENT (DEV TOOLS row 15): Input_GameTesting.gml:8-14 — while
	# the RIGHT TRIGGER is held (GP_Other6 default = gp_shoulderrb,
	# Input_Create:74) with DEV TOOLS STATE on and the row armed, the flag
	# promotes to the dash tier 2; releasing / pausing / leaving the ground
	# demotes back to sign(state). Consumers = the speed caps of Link, the
	# fairy and the cucco (PC_update_1a:18/:78/:103, PC_update_1:361/:370).
	if GameInput.other_held(6) \
			and DevFlags.state and DevFlags.dash != 0 \
			and not MenuDirector.sim_frozen() and player.ogr == 0:
		DevFlags.dash = 2
	else:
		DevFlags.dash = signi(DevFlags.dash)
	# menus run in the A1 slot (GM update_menus): the director consumes the
	# pause press and freezes the sim (the g_Step A2 gate) before dialogue,
	# NPC-talk, autostab, or the player tick can see the frame. A live
	# cutscene gates the pump (GM update_menus' !cutscene guard; W8 —
	# the Pause press belongs to the credits skip/replay instead).
	# g_Step_A1.gml:15-17: no menus on the frame the entry spawns are still due either. The
	# options come before that (g_Step.gml:56) and open in both.
	var held := cutscene_active or _room_spawn_due
	var options: bool = _menus.gui_state == MenuDirector.GuiState.OPTIONS and not _menus._leave
	if not held or _menus.gui_state not in [MenuDirector.GuiState.PAUSE, MenuDirector.GuiState.LEVEL_UP]:
		_menus.tick(player, held)
	if mode != Mode.SIDE_SCROLL:
		return   # goto_title() tore the room down mid-pump (SAVE&QUIT path)
	if _pending_exit != "" or _death_cell.x >= 0:
		return   # room_goto_ left this room long ago; the next frame builds the new one
	if MenuDirector.sim_frozen():
		if _room_spawn_due and not options:
			_go_spawn_enter_room()   # g_Step.gml:82-89 is outside the gui test, but not of :56
		return
	# A1 (g_Step.gml:59-66 -> g_Step_A1.gml:15-21 update_menus -> update_Dialogue)
	# runs BEFORE update_game_timers (:75-79) and A2 (:84-87): the box steps ahead of
	# PC_update_death / cast / XP, a box that finishes closing here hands THIS frame to
	# the live A2, and a lesson that opens the pause menu stops the timers and the
	# random table on this very frame.
	if DialogueBox.is_open and not _room_spawn_due:
		_dialogue_a1(get_tree().get_nodes_in_group("dialogue_ui") if is_inside_tree() else [],
			GameInput.attack_pressed)
		if MenuDirector.sim_frozen():
			return
	SecretJokes.step(DialogueBox.talk_line())    # g_Step.gml:75 d_l0__oo__0l_b
	# NES RNG (dl_RandomOG): seed on first PC state, then cascade once per live
	# frame (GM g_Step → update_og_rand). Falling-block ver-1 columns read it.
	if not GmRandom.started():
		GmRandom.seed_now()
	else:
		GmRandom.tick()
	# GM g.counter1: the global animation cadence — gcounter1=(gcounter1+1)&255 once
	# per gameplay frame (update_game_timers, g_Step.gml:76-92). Enemies read
	# GameObj.gcounter1 for the GM-lockstep animation reads (GOB_udp_1 etc.), so
	# same-type enemies flap in phase. Ticks here (after the sim_frozen() pause
	# gate, before the enemy pump) in BOTH the dialogue-up and live branches — GM
	# runs update_game_timers under the DIALOGUE gui-states too.
	GameObj.gcounter1 = (GameObj.gcounter1 + 1) & 255
	if is_inside_tree():
		for d in get_tree().get_nodes_in_group("dialogue_ui"):
			d._last_gc = GameObj.gcounter1    # this step's update_Dialogue is done
	# update_game_timers.gml: Link's timers and the slow clock, dialogue or not
	# (g_Step.gml:76-81), ahead of everything A2 does with them
	player.update_game_timers(GameObj.step_timer_b())
	# room entry: GM placed the view in g_Room_Start (:758-782) before any
	# step — snap GmView to the placed PC before A2 reads it (THUNDER/ENIGMA)
	if GmView.needs_snap:
		_gm_view_update(false)
	# g_Step.gml:82-89: the entry spawns land after update_og_rand and before
	# g_Step_A2, so this frame's pump already steps them
	if _room_spawn_due:
		_go_spawn_enter_room()
		if _room_spawn_due:
			return                       # :90 no g_Step_A2 while the timer runs
		if not cutscene_active:
			_menus._none_at = GameObj.gcounter0      # update_xp.gml:37-40 runs on this frame
	# ---- g_Step_A2 head, GM order (:2-9) ----
	# PC_update_death (:2-5) early-exits the frame — also under dialogue.
	if _pc_update_death():
		return
	# update_cast_spell (:6) — the ONE cast path (magic button, --castspell soak); update_spell_effects (:7) is applied inside
	# _cast_spell on the cast frame.
	_update_cast_spell(GameInput.magic_pressed or _soak_cast_request)
	_soak_cast_request = false
	# update_spell_effects.gml:153-159: with FIRE up the stab of the last frame lets go of
	# its flame here
	if (Player.spells_active & 16) \
			and (not player.is_cucco or (Player.cucco_skills & CUCCO_SKILL_PROJ2)):
		_spawn_pc_proj()
	# StatRestore central loop (update_stat_restore :8):
	# gradual HP/MP timer refills + PENDANT passive MP trickle + keepalive chime.
	# Reads gcounter0.
	Player.update_stat_restore()
	Player.self_heal()
	# update_xp (:9): ONLY here — never under PAUSE/LEVEL_UP (A2 is gated off,
	# g_Step.gml:90). Its gui_state_LEVEL_UP write (update_xp.gml:37-40) is
	# seen by the director's NONE->LEVEL_UP check on the NEXT frame's A1, the
	# first frame GM's A2 stays off.
	Player.update_xp()
	# low-HP beep service (update_low_hp_sound, called from the gameplay tick
	# g_Step_A2:15, side-scroll rooms only; threshold 32 / free-play limit 8 /
	# 128f thinning — Audio_Create.gml:2911-2914). Runs while dialogue is up
	# (GM freezes only the PC), stops while the pause menu freezes the sim.
	Svc.audio.low_hp_tick(Player.hp, game_end_state != 0)
	# Magical Key House reveal driver (Cutscene_MagicalKeyHouse — a GM GO-pump
	# object, so it runs in the dialogue branch too; ENIGMA_SPELL_PLAN §9)
	_mkh_tick()
	# update_Pallete_1a (g_Step_A2.gml:10-13), under the dialogue gui states too
	_tick_bgr_flash()
	_tick_room_light()   # update_rm_brightness (:110)
	# The rest of A2 is the same under a dialogue (g_Step.gml:84-87): the box holds
	# g.pc_lock = PC_LOCK_ALL (NPC_activate_dialogue.gml:3), which stops only Link; enemies,
	# spawners, shots and platforms go on.
	var locked := DialogueBox.is_open
	# A greeting is the townsperson's own step (NPC_update_2.gml), after Link's.
	var press := GameInput.attack_pressed
	if _autostab and player.entry_walk == 0 and not locked and player.attack_phase == 0:
		GameInput.attack_pressed = true
	# update_Platforms (g_Step_A2.gml:14 -> update_Platforms.gml:1-7) moves
	# every Platform (PlatformA/Raft here) BEFORE PC_update_1 (:18), so the
	# carry lands first and the PC's own step starts from the carried spot.
	for e in get_tree().get_nodes_in_group("enemies"):
		if _is_gm_platform(e) and is_instance_valid(e) and not e.is_queued_for_deletion():
			e.tick(player)
	if _pc_spawn_due:
		_pc_spawn()                               # PC_update_1.gml:23-27
	else:
		TrialStart.watch(player)
		player.tick(locked)
		if player.did_1c:
			world.tick_crumble(player)            # the PC_update_1c floor test
			_check_exits()
	GameInput.attack_pressed = press
	player.elevator = null                        # g_Step_A2.gml:23
	# update_view_1 (g_Step_A2.gml:28): the view follows the PC's own move
	# BEFORE the object pump, so pump consumers (Challenge rectInView, PRXM)
	# read this frame's view
	_gm_view_update(false)
	player.update_hitboxes()                      # :29-32 PC_update_hitboxes_1a
	# the object pump (update_GameObjectMgr). :9-31 dl_gob2 comes before dl_gob1: the arena
	# gates (GOB2) see on the next step what the boss does on this one
	for gt in get_tree().get_nodes_in_group("gates"):
		if is_instance_valid(gt) and not gt.is_queued_for_deletion():
			gt.tick(player)
	_pump(get_tree().get_nodes_in_group("enemies"), get_tree().get_nodes_in_group("spawners"))
	if mode != Mode.SIDE_SCROLL:
		return                       # the ending went on to the title: Link and the room are gone
	_tick_prxm()
	# boss-room lifecycle: the BossDirector (per boss) owns the seal/intro/duel
	# arc (BOSS_CHAIN_PLAN phases 1-3); main keeps the exit seal + the
	# boss-death safety unlock.
	var bc := get_tree().get_nodes_in_group("boss").size()
	if _had_boss and bc == 0:
		player.pc_lock = false            # safety: never leave the seal-lock on
	_had_boss = bc > 0
	# boss-explosion / g.ScreenShake_* shake: _surface_step_shake() at the
	# _physics_process tail (Surface_Step runs every can_update_frame frame,
	# pause / level-up / death / fall included -- R-B F15).
	# g_Step_A2.gml:43-46 second update_view_1 (only when the pump moved the
	# PC) + the boss lock / its release (ViewCatchUp) / the cutscene view
	# pins; then PC_update_2's GO_update_cam_vars
	# (:55-58). The Camera2D is NOT written here: _sync_drawn_view() centres it
	# on GmView at the _physics_process tail, after _check_exits (D-6).
	_gm_view_update(true)
	for sc in get_tree().get_nodes_in_group("scenery"):         # :47 update_NIAO
		sc.tick()
	# :48-49 update_pc_proj_1a / update_pc_proj: the beam leaves the sword here, and every
	# shot takes its step
	if beam_ready(player):
		_spawn_pc_proj()
	for grp in ["beams", "player_flames"]:
		for sh in get_tree().get_nodes_in_group(grp):
			if is_instance_valid(sh) and not sh.is_queued_for_deletion():
				sh.tick(player)
	# :50-58 burnables, tile animations, PC_update_2 (its _2b half: sword against blocks)
	player.update_2()
	_mark_page()
	_check_break_tiles()
	for c in get_tree().get_nodes_in_group("cutscenes_late"):    # g_Step.gml cutscene_update
		if not c.is_queued_for_deletion():
			c.tick(player)


## update_explored_data.gml, the end of PC_update_2: the 256 px page he is on, once he
## has been on it for a whole frame. It is saved; the palace map shows such pages.
func _mark_page() -> void:
	if scenes.is_empty() or current == null:
		return
	var px := (player.xl + 8) >> 8
	var py := player.cy() >> 8                       # pc.y, his middle: 8 px higher as a cucco
	if px == -1 or py == -1 or px != (player.x_prev + 8) >> 8 \
			or py != (player.y_prev + (player.hh() >> 1)) >> 8:
		return
	var sz: Vector2i = current.get_meta("map_size_px", Vector2i(512, 1024))
	var room := explored_room(current_room)
	var page := py * maxi(1, sz.x >> 8) + px
	Svc.save.mark_explored(room, page)
	PauseMenu.note_page(room, page)


## update_GameObjectMgr (g_Step_A2.gml:34-40). PORT_CONTRACT §9: skip freed / queued
## nodes — a THUNDER/ENIGMA-removed or despawned instance is GM state 0 and
## GameObjectB_step / Projectile_step exit on !state. Platforms already stepped
## (update_Platforms). Its head steps g.go_mgr.counter (update_GameObjectMgr.gml:1-8).
func _pump(enemies: Array, spawners: Array) -> void:
	GameObj.go_mgr_step_counter()
	for e in _pump_unstepped:
		if is_instance_valid(e):
			e.visible = true
	_pump_unstepped.clear()
	var bird: BossThunderbird = null
	for e in enemies:
		if e is BossThunderbird and not e.is_queued_for_deletion():
			bird = e
	var stopped := bird != null and bird.director.pending
	for e in enemies:
		if not is_instance_valid(e) or e.is_queued_for_deletion() or _is_gm_platform(e):
			continue
		if stopped and _after_in_pump(e, bird):
			if e.visible:                    # not stepped, not drawn (g_Step_A2.gml:1)
				e.visible = false
				_pump_unstepped.append(e)
			continue
		var asleep: bool = e == bird and bird.director.st == BossDirector.St.WAITING
		e.tick(player)
		if e is GameObj and is_instance_valid(e) and (e as GameObj).added != null:
			(e as GameObj).added.tick(e, player, self)
		if asleep and is_instance_valid(bird) and bird.director.st == BossDirector.St.WAITING:
			stopped = true
		if e is GameObj and e.drawn_at != Vector2.INF:
			e.position = e.drawn_at
			e.drawn_at = Vector2.INF
	for sp in spawners:
		if is_instance_valid(sp) and not sp.is_queued_for_deletion():
			sp.tick(player)
	if _hard_boss != null:
		_hard_boss.tick(player, self)


## Thunderbird_update.gml:1-6: while Boss_update_1 says no (he sleeps, or strobes at his
## death) he sets go_mgr.update_idx to UPDATE_COUNT. That ends the loop of
## update_GameObjectMgr.gml:32-70: the enemies in the slots after his and the shots from his
## slot on are not stepped, and what is not stepped is not drawn.
var _pump_unstepped: Array = []
var _hard_boss: HardBoss = null          # Hard: the boss of this room heals and calls helpers

func _after_in_pump(e: Node, bird: Node) -> bool:
	var at := GameObj.dl_gob1.find(bird)
	if at < 0:
		return false
	if e is Projectile:
		return (e as Projectile).update_idx >= at
	return GameObj.dl_gob1.find(e) > at


## The A1 half: update_menus -> update_Dialogue (g_Step_A1.gml:15-21).
func _dialogue_a1(dlg: Array, attack: bool) -> void:
	# update_menus -> update_Dialogue (g_Step_A1.gml:15-21, BEFORE A2's GO
	# pump): GM reads ONLY Input.Attack_pressed there (update_Dialogue.gml:
	# 346, 358, 370, 666) -- Jump never pages/skips.
	if attack:
		for d in dlg:
			d.on_press()
	# Exactly ONE update_Dialogue per step: tick() stamps _last_gc =
	# GameObj.gcounter1 (already advanced above for this step), so the
	# DialogueBox._physics_process fallback (ticks only when gcounter1 !=
	# _last_gc) stays idle whichever of the two nodes runs first.
	for d in dlg:
		d.tick()


## Background cast-flash: cycle the clear colour, then restore the backdrop.
## update_Pallete_1a.gml:65-93: setting 1 = the dg_color_seq strobe; 0 = no
## flash (room colour); 2..4 = solid dl_BackgroundFlash_COLORS[setting].
## Flash_Bgr_timer2 is solid C_RED3. The colour is picked before the counters
## step, and the frame after the last one gets the room colour back.
func _tick_bgr_flash() -> void:
	if spell_ready_flash > 0:
		spell_ready_flash -= 1
	if _bgr_flash <= 0 and _bgr_flash2 <= 0:
		if _bgr_lit or backdrop_color != _bgr_seen:
			_bgr_lit = false
			RenderingServer.set_default_clear_color(backdrop_color)
		_bgr_seen = backdrop_color
		return
	var col := backdrop_color
	if not OptionsMenu.black_bgr:                # all_bg_black_only wins (:66-69)
		if _bgr_flash2 > 0:
			col = BGR_FLASH2_COLOR
		elif OptionsMenu.background_flash == 1:
			col = BGR_FLASH_SEQ[(_bgr_flash - 1) & 3]
		elif OptionsMenu.background_flash >= 2:
			col = OptionsMenu.FLASH_COLORS[OptionsMenu.background_flash]
	RenderingServer.set_default_clear_color(col)
	_bgr_lit = true
	_bgr_flash = maxi(0, _bgr_flash - 1)
	_bgr_flash2 = maxi(0, _bgr_flash2 - 1)


## update_spell_effects.gml:12-17: `if (g.mod_ScreenShake)` (content default 1)
## -> ScreenShake_timer = ScreenShake_DUR1 (24), strength x 3 / y 3.
func _thunder_shake_start() -> void:
	if BossDirector.SHAKE_CONTENT_ON:
		BossDirector.set_shake(SCREEN_SHAKE_DUR1, 3, 3)


## GM draws the finished surface AT the offset (Surface_Draw_End.gml:26,32): the
## picture moves right for +x, so the camera moves left.
func _apply_cam_shake() -> void:
	if cam != null:
		cam.offset = -Vector2(BossDirector.shake_off)


## --killboss / --talk drivers, run from the --frames loop right after the
## physics_frame signal (i.e. BEFORE this frame's _physics_process), so a
## forced input is polled this frame and a damage call lands like a hit.
func _soak_hooks(i: int) -> void:
	if player == null or mode != Mode.SIDE_SCROLL or not is_inside_tree():
		return
	if _soak_levelup_auto:
		_soak_levelup_step(i)
	if _soak_dumpcol.x >= 0 and i >= _soak_dumpcol.x and (i - _soak_dumpcol.x) % 60 == 0 \
			and player != null:
		var ccx := (player.xl + (Player.WW >> 1)) >> 3
		var col := []
		for ry in range(_soak_dumpcol.y, player.solid_h):
			col.append(player.solid[ry * player.solid_w + ccx])
		print("SOAK_COL frame=%d pc=(%d,%d) clm=%d rows%d+=%s" % [i, player.xl, player.yt, ccx,
			_soak_dumpcol.y, str(col)])
	if _soak_dumprow == -2 and i == 1 and player != null:
		# SOAK TOOL (--dumprow=all): the whole solid grid, '#' solid / '.' air
		for ry in player.solid_h:
			var line := ""
			for cx in player.solid_w:
				line += "#" if player.solid[ry * player.solid_w + cx] != 0 else "."
			print("SOAK_GRID %02d %s" % [ry, line])
	if _soak_dumprow >= 0 and i == 1 and player != null and _soak_dumprow < player.solid_h:
		var liq_r: PackedInt32Array = current.get_meta("liquid_grid", PackedInt32Array())
		var srow := []
		var lrow := []
		for cx in player.solid_w:
			var k := _soak_dumprow * player.solid_w + cx
			srow.append(player.solid[k])
			lrow.append(liq_r[k] & 255 if liq_r.size() > k else -1)
		print("SOAK_ROW r=%d solid=%s" % [_soak_dumprow, str(srow)])
		print("SOAK_ROW r=%d liquid=%s" % [_soak_dumprow, str(lrow)])
		print("SOAK_VIEW xl=%d yt=%d yc=%d yb=%d" % [GmView.xl, GmView.yt, GmView.yc(), GmView.yb()])
	if _soak_dumpcols and i == 1:
		# SOAK TOOL: per 8px column, every floor row (spawn-cell finder)
		var liq: PackedInt32Array = current.get_meta("liquid_grid", PackedInt32Array())
		# floors = rows where air sits directly above solid; L marks liquid
		var out := ""
		for cx in player.solid_w:
			var fl := []
			for ry in range(1, player.solid_h):
				var k := ry * player.solid_w + cx
				var up := k - player.solid_w
				if (player.solid[k] & 1) and not (player.solid[up] & 1):
					fl.append(str(ry) + ("L" if liq.size() > up and liq[up] != 0 else ""))
			out += "%d:%s " % [cx, "/".join(fl)]
		print("SOAK_COLS pc=%d,%d h=%d %s" % [player.xl, player.yt, player.solid_h, out])
	if _soak_killboss_frame >= 0:
		if i == _soak_killboss_frame:
			_soak_mon["fight_room"] = current_room
			_soak_kill_boss(i)
		elif i > _soak_killboss_frame and _soak_mon.get("fight_lost", false):
			_soak_rearm_after_death(i)
		elif i > _soak_killboss_frame and _soak_mon.get("fight", "") == "" \
				and current_room != _soak_mon.get("fight_room", ""):
			# chained boss rooms (Ganon1 pit -> Ganon2 -> ...): re-arm the fight
			# 60 frames after entering a room that holds a living boss
			if _soak_mon.get("room_seen", "") != current_room:
				_soak_mon["room_seen"] = current_room
				_soak_mon["room_at"] = i
			elif i - int(_soak_mon.get("room_at", i)) == 60 \
					and not get_tree().get_nodes_in_group("boss").is_empty():
				_soak_mon["fight_room"] = current_room
				_soak_mon.erase("fight_hp")
				_soak_kill_boss(i)
		if i > _soak_killboss_frame and _soak_mon.get("fight", "") != "":
			_soak_fight_step(i)
		if i >= _soak_killboss_frame:
			_soak_boss_monitor(i)
	if _soak_talk_frame >= 0 and i >= _soak_talk_frame:
		_soak_talk_step(i)
	if _soak_killboss_frame >= 0:
		# endgame chain: the Triforce / GameEnd cutscene ladders
		for c in get_tree().get_nodes_in_group("cutscenes"):
			var cn := _soak_boss_name(c)
			if cn in ["CutsceneShadowBoss2", "CutsceneGameEnd1A", "CutsceneGameEnd1B"]:
				var cv = c.get("sub_state") if c.get("sub_state") != null else c.get("part")
				var key := "cs_" + cn
				if cv != null and _soak_mon.get(key, -99) != int(cv):
					_soak_mon[key] = int(cv)
					print("SOAK_CUTSCENE %s sub_state=%d frame=%d" % [cn, int(cv), i])
	if _soak_place_crystal or _soak_watch_crystal:
		for e in get_tree().get_nodes_in_group("enemies"):
			if e is CrystalBarrier:
				var bs := "sub=%d states=%s pc_lock=%s" % [e.sub, e.states, player.pc_lock]
				if _soak_mon.get("barrier", "") != bs:
					_soak_mon["barrier"] = bs
					print("SOAK_BARRIER %s rows=%s pc=(%d,%d) hp=%d frame=%d" % [bs, e.rows, player.xl,
						player.yt, Player.hp, i])
			if e is CrystalHolder:
				var cs := "st=%d y=%d/%d pc_lock=%s hidden=%s" % [(e as CrystalHolder).state,
					(e as CrystalHolder).crystal_y, (e as CrystalHolder).yt,
					str(player.pc_lock), str(not player.visible)]
				if not _soak_mon.has("crystal"):
					# the solid row at the PC's feet from the PC to the holder
					var row := (player.yt + 16) >> 3
					var strip := ""
					for cx in range(mini(player.xl, (e as CrystalHolder).xl) >> 3,
							(maxi(player.xl, (e as CrystalHolder).xl) >> 3) + 1):
						var v := 0
						for ry in range(row - 3, row):
							if cx < player.solid_w and ry >= 0 and ry < player.solid_h:
								v |= player.solid[ry * player.solid_w + cx]
						strip += str(v)
					print("SOAK_CRYSTAL body_solid_rows%d-%d cols=%d.. %s" % [row - 3, row - 1,
						mini(player.xl, (e as CrystalHolder).xl) >> 3, strip])
				if _soak_mon.get("crystal", "") != cs:
					_soak_mon["crystal"] = cs
					print("SOAK_CRYSTAL %s pc=(%d,%d) hp=%d mp=%d xp=%d+%d crystals=%d frame=%d" % [cs,
						player.xl, player.yt, Player.hp, Player.mp, Player.xp, Player.xp_pending,
						Player.crystals, i])


## --killboss after a PC death: the rebuilt room holds a fresh boss, so the input
## fight starts over once the play is live again (not under a death screen).
func _soak_rearm_after_death(i: int) -> void:
	var m := _soak_mon
	if current_room != m.get("fight_room", ""):
		m["fight_lost"] = false          # re-entered elsewhere (game over)
		return
	if MenuDirector.sim_frozen() or player.is_dead \
			or get_tree().get_nodes_in_group("boss").is_empty():
		return
	for k in ["fight_lost", "fight_hp", "leap", "jump_t", "backoff_x", "home_x"]:
		m.erase(k)
	print("SOAK_REARM lives=%d pc=(%d,%d) frame=%d" % [Player.lives, player.xl, player.yt, i])
	_soak_kill_boss(i)


## One lethal hit through GameObj.damage_gob (damage_gob.gml -- the entry the
## sword pipeline, beam, flame and reflected shots all reach). Bosses that
## are not GameObj (no damage_gob) are reported, not forced.
func _soak_kill_boss(i: int) -> void:
	var bs := get_tree().get_nodes_in_group("boss")
	if bs.is_empty():
		print("SOAK_KILLBOSS none frame=%d" % i)
		return
	var b: Node = bs[0]
	var st := str(b.director.st) if "director" in b else "-"
	b.name = _soak_boss_name(b)
	_soak_mon["walk_mask"] = GameInput.force_held   # --walk/--force, restored after
	if b is BossThunderbird:
		# THUNDER (only once its director is in DUEL: apply_thunder gate) opens
		# the face; then its sword branch (boss_thunderbird.gd tick:
		# stun_timer 48, damage_gob(sword_power), Boss_update_5 on the kill)
		_soak_mon["fight"] = "thunder"
		_soak_mon["fight_b"] = b
		print("SOAK_KILLBOSS %s via THUNDER + sword branch hp=%d seal_st=%s frame=%d"
			% [b.name, (b as BossThunderbird).cur_hp, st, i])
		return
	if b is BossRebonack and not (b as BossRebonack).dismounted:
		# mounted: its sword branch is `if hurt(SWORD_POWER): _dismount()`
		# (boss_rebonack.gd rider hit) -> call that pair per frame (hurt_cd
		# iframes respected), then the knight dies through damage_gob
		_soak_mon["fight"] = "entry"
		print("SOAK_KILLBOSS %s via hurt()+_dismount() hp=%d seal_st=%s frame=%d"
			% [b.name, (b as GameObj).cur_hp, st, i])
		return
	if SOAK_INPUT_FIGHT.has(String(b.name)):
		# hit code is inline in the boss tick (reads player.sword_hitbox()):
		# no callable entry -> fight through the real input path
		_soak_mon["fight"] = "input"
		_soak_mon["fight_b"] = b
		print("SOAK_KILLBOSS %s via input fight hp=%s seal_st=%s frame=%d"
			% [b.name, str(b.get("cur_hp")), st, i])
		return
	if not (b is GameObj):
		print("SOAK_KILLBOSS %s unsupported (no damage_gob entry) hp=%s seal_st=%s frame=%d"
			% [b.name, str(b.get("cur_hp")), st, i])
		return
	var g := b as GameObj
	var hp0 := g.cur_hp
	var killed := g.damage_gob(maxi(1, hp0), player, g.xl + (GameObj.gm_dims(g).x >> 1))
	print("SOAK_KILLBOSS %s hp=%d -> %d killed=%s seal_st=%s frame=%d"
		% [b.name, hp0, g.cur_hp, str(killed), st, i])


## Bosses whose sword hit is inline in their own tick (player.sword_hitbox()
## overlap; no callable entry): --killboss fights them with forced input.
const SOAK_INPUT_FIGHT := {"BossShadowLonk": 1, "BossBarba": 1,
	"BossGanon1": 1, "BossGanon2": 1, "BossGanon3": 1}


## --killboss follow-up for bosses damage_gob cannot finish.
func _soak_fight_step(i: int) -> void:
	var m := _soak_mon
	if m["fight"] == "thunder":
		var tb = m.get("fight_b")
		if tb == null or not is_instance_valid(tb) or tb.is_queued_for_deletion():
			m["fight"] = ""
			return
		var t := tb as BossThunderbird
		if not t.revealed:
			# cast THUNDER through the A2 gate once the duel is live (the
			# --castspell path: learn bit 128, MP to its cost, select, request)
			if t.director.st == BossDirector.St.DUEL and not m.get("tb_cast", false):
				m["tb_cast"] = true
				Player.spells_learned |= 128
				Player.mp = maxi(Player.MP_MAX, StatTables.spell_cost_for(128, Player.level_mag))
				spell_ready = 128
				_soak_cast_request = true
				print("SOAK_FIGHT THUNDER cast request frame=%d" % i)
			elif m.get("tb_cast", false) and not m.get("tb_logged", false) and t.revealed:
				m["tb_logged"] = true
			return
		if not m.get("tb_rev", false):
			m["tb_rev"] = true
			print("SOAK_FIGHT BossThunderbird revealed hp=%d frame=%d" % [t.cur_hp, i])
		if t.stun_timer < 32 and not (t.director.death_active() and not t.director.pending):
			t.stun_timer = 48
			var killed := t.damage_gob(Player.sword_power(), player, t.xl + 16)
			print("SOAK_FIGHT BossThunderbird hp=%d killed=%s frame=%d" % [t.cur_hp, str(killed), i])
			if killed:
				t.director.boss_update_5()
				m["fight"] = ""
		return
	if m["fight"] == "entry":
		var bs := get_tree().get_nodes_in_group("boss")
		var rb: BossRebonack = null
		for n in bs:
			if n is BossRebonack:
				rb = n
		if rb == null or not is_instance_valid(rb):
			m["fight"] = ""
			return
		if not rb.dismounted:
			var hp0 := rb.cur_hp
			if rb.hurt(Player.SWORD_POWER):
				rb._dismount()
			if rb.cur_hp != hp0:
				print("SOAK_FIGHT %s hp=%d dismounted=%s frame=%d" % [_soak_boss_name(rb),
					rb.cur_hp, str(rb.dismounted), i])
			return
		var kn = rb.get("_knuckle")
		if kn != null and is_instance_valid(kn) and (kn as GameObj).cur_hp > 0 \
				and (kn as GameObj).dstate == GameObj.DState.NORMAL:
			var k := kn as GameObj
			var hp1 := k.cur_hp
			var killed := k.damage_gob(maxi(1, hp1), player, k.xl + (GameObj.gm_dims(k).x >> 1))
			print("SOAK_FIGHT RebonackKnight hp=%d -> %d killed=%s frame=%d" % [hp1, k.cur_hp,
				str(killed), i])
			m["fight"] = ""
		return
	# input fight: walk at the boss centre, jump every 32f, Attack on 4f edges
	var b = m.get("fight_b")
	if b == null or not is_instance_valid(b) or b.is_queued_for_deletion():
		GameInput.force_held = int(m.get("walk_mask", 0))
		m["fight"] = ""
		# gone while still alive, in the same room = the PC died (pit, lava) and
		# the room was rebuilt
		m["fight_lost"] = m.get("boss", "") == "alive" \
			and current_room == m.get("fight_room", "")
		return
	if b.get("skull_cur") != null:  # Ganon3: per-round skull / slime pools
		var pools := "skull=%s slime=%s st=%s" % [str(b.get("skull_cur")), str(b.get("slime_cur")),
			str(b.get("sub_state"))]
		if pools != str(m.get("fight_pools")):
			m["fight_pools"] = pools
			print("SOAK_FIGHT %s %s frame=%d" % [_soak_boss_name(b), pools, i])
	var fh = b.get("floor_hp")      # Ganon1: the floor is the victory condition
	if fh != null and str(fh) != str(m.get("fight_floor")):
		m["fight_floor"] = str(fh)
		print("SOAK_FIGHT %s floor_hp=%s frame=%d" % [_soak_boss_name(b), str(fh), i])
	var hp = b.get("cur_hp")
	if hp != m.get("fight_hp"):
		m["fight_hp"] = hp
		print("SOAK_FIGHT %s hp=%s frame=%d" % [_soak_boss_name(b), str(hp), i])
		if b is BossGanon2:
			var g2 := b as BossGanon2
			# hit trace: the crystal test runs right after update_battle:250-256
			# pins the PC to his left edge, so off-room hits still connect
			print("SOAK_G2HIT xl=%d slot=%d left_wall_xr=%d pc=(%d,%d) frame=%d" % [
				g2.xl, g2.crystal_position, g2.left_wall_xr, player.xl, player.yt, i])
	var bx := int(b.get("xl")) + 8 if b.get("xl") != null else int(b.position.x)
	if (i - _soak_killboss_frame) % 120 == 0:
		print("SOAK_FIGHT %s at=(%s,%s) pc=(%d,%d) frame=%d" % [_soak_boss_name(b),
			str(b.get("xl")), str(b.get("yt")), player.xl, player.yt, i])
	var pcx := player.xl + (Player.WW >> 1)
	var dirm := 0
	if b is BossBarba:
		# Barba lives in lava pits: stand on the pit EDGE on the PC's side
		# (first non-lava column), face the pit, and jump-stab the risen head
		var bb := b as BossBarba
		if bb.director.st == BossDirector.St.WAITING:
			# Boss_update_start seals only when viewXC crosses arena_x's column,
			# which (Barba sits over a pit) happens mid-jump: run at arena_x
			# and take a full running jump from each pit edge
			_soak_walk_over_pits(1 if bb.director.arena_x + 64 > pcx else -1, bb.lava_y >> 3)
			return
		var stand := _soak_pit_edge_xl(bb, pcx)
		if (i - _soak_killboss_frame) % 120 == 0:
			print("SOAK_FIGHT BossBarba pits=%s pit_x=%d lava_y=%d y=%d stand=%d st=%d frame=%d" % [str(bb.pits),
				bb.pit_x, bb.lava_y, bb.y, stand, bb.director.st, i])
		if player.ogr == 0 or int(m.get("leap", 0)) != 0:
			m["home_x"] = player.xl
		var spd := player.hspd if player.hspd < 128 else player.hspd - 256
		var gap := stand - player.xl
		if player.ogr != 0 and int(m.get("leap", 0)) == 0:
			# a fight hop: steer back over the ground it left from
			var off := int(m.get("home_x", player.xl)) - player.xl
			dirm = GameInput.R if off > 2 else (GameInput.L if off < -2 else 0)
		elif player.ogr == 0 and absi(spd) > maxi(4, absi(gap) - 4):
			# brake: a hop with walking speed left would carry him into the pit
			m["leap"] = 0
			GameInput.force_held = GameInput.L if spd > 0 else GameInput.R
			return
		elif absi(gap) > 3 or player.ogr != 0:
			_soak_walk_over_pits(1 if gap > 0 else -1, bb.lava_y >> 3)
			return
		else:
			var want_face := 1 if bb.pit_x > pcx else -1
			if signi(player.x_scale) != want_face:
				dirm = GameInput.R if want_face > 0 else GameInput.L
	elif b is BossGanon3 and (b as BossGanon3).attack_id == 1:
		# the free skull (BattleState_Attack1) is the only damage target: a
		# radius-8 circle vs the sword box (Ganon3_update_battle.gml:297-370).
		# Default: chase skull_x and run the generic jump/stab cycle below.
		# --g3align: stand so the stand-stab blade (centre+1..+16 x) lines up
		# with the skull (skull_x - 16*face), same jump/stab cycle.
		var g3 := b as BossGanon3
		var sx := g3.skull_x
		if _soak_g3_align:
			var face := 1 if sx >= pcx else -1
			var want_x := sx - 16 * face
			if absi(want_x - pcx) > 3:
				dirm = GameInput.R if want_x > pcx else GameInput.L
			elif signi(player.x_scale) != face:
				dirm = GameInput.R if face > 0 else GameInput.L
		elif absi(sx - pcx) > 10:
			dirm = GameInput.R if sx > pcx else GameInput.L
		if (i - _soak_killboss_frame) % 120 == 0:
			print("SOAK_SKULL skull=(%d,%d) pc=(%d,%d) st=%d frame=%d" % [sx, g3.skull_y,
				player.xl, player.yt, g3.battle_state, i])
	elif b is BossGanon2:
		# the hit is the crystal's 4x6 box, stand/crouch stabs only
		# (Ganon2_update_battle.gml:218-274); his body clamps the PC on his
		# left (:78); slot 3 (centre + (-60,64)) sits on the standing stab line
		# (sword box y = yt+7..+10), so press into him and stand-stab
		var ph2 := (i - _soak_killboss_frame) & 15
		GameInput.force_held = GameInput.R | (GameInput.B if (ph2 & 3) == 0 else 0)
		return
	elif b is BossGanon1:
		# the Moai takes no damage -- the FLOOR is the victory condition (his
		# landings, Ganon1_update_battle.gml:579-665); keep to the arena end
		# away from him so he lands on the floor, not on the PC, and never stab
		var g1 := b as BossGanon1
		var away := g1.pc_x_max - 8 if g1.xl + (BossGanon1.WW >> 1) < g1.director.arena_x \
			else g1.pc_x_min + 8
		if absi(away - pcx) > 4:
			dirm = GameInput.R if away > pcx else GameInput.L
		GameInput.force_held = dirm
		return
	elif absi(bx - pcx) > 12:
		dirm = GameInput.R if bx > pcx else GameInput.L
	var ph := (i - _soak_killboss_frame) & 31
	var btn := 0
	if ph < 2:
		btn = GameInput.A
	elif (ph & 3) == 0:
		btn = GameInput.B
	GameInput.force_held = dirm | btn | (GameInput.A if ph < 12 else 0)


## Barba soak helper: one frame of walking in direction `dr` across the lava
## pits. A pit is only crossed with a leap taken at its edge at walking speed;
## slower than that, the PC backs off for a run-up first. An airborne PC that
## did not leap (a fight hop next to the edge) holds no direction, so he comes
## down on the platform he left.
func _soak_walk_over_pits(dr: int, row_l: int) -> void:
	var m := _soak_mon
	var fwd := GameInput.R if dr > 0 else GameInput.L
	if player.ogr != 0:
		var jt := int(m.get("jump_t", 0))
		m["jump_t"] = maxi(0, jt - 1)
		GameInput.force_held = (fwd | (GameInput.A if jt > 0 else 0)) \
			if int(m.get("leap", 0)) == dr else 0
		return
	m["leap"] = 0
	if int(m.get("backoff_x", -1)) >= 0:
		var gone := absi(player.xl - int(m["backoff_x"]))
		var behind := (player.xl + (-9 if dr > 0 else Player.WW + 8)) >> 3
		if gone < 28 and _soak_floor_col(behind, row_l):
			GameInput.force_held = GameInput.L if dr > 0 else GameInput.R
			return
		m["backoff_x"] = -1
	var ahead := (player.xl + (Player.WW + 2 if dr > 0 else -3)) >> 3
	if _soak_floor_col(ahead, row_l):
		GameInput.force_held = fwd
		return
	var spd := player.hspd if player.hspd < 128 else 256 - player.hspd
	if spd >= 20 and (player.hspd < 128) == (dr > 0):
		m["leap"] = dr
		m["jump_t"] = 20
		GameInput.force_held = fwd | GameInput.A
	else:
		m["backoff_x"] = player.xl
		GameInput.force_held = GameInput.L if dr > 0 else GameInput.R


## Barba soak helper: the PC xl beside the head's column (body_rect is
## pit_x - 8 .. + 9): right side px+10 or left side px-26, each stepped outward 8px
## until both of the PC's 16px columns have a floor above the lava row. The
## side that needed fewer steps wins (ties: the PC's side).
func _soak_pit_edge_xl(bb: BossBarba, pcx: int) -> int:
	var px := bb.pit_x
	if px == 0 and not bb.pits.is_empty():
		px = bb.pits[0].x + (bb.pits[0].y >> 1)
	var row_l := bb.lava_y >> 3
	var best := px
	var best_n := 99
	for side in ([1, -1] if pcx >= px else [-1, 1]):
		var xl_t := px + 10 if side > 0 else px - 26
		var n := 0
		while n < 16 and not (_soak_floor_col(xl_t >> 3, row_l) \
				and _soak_floor_col((xl_t + Player.WW - 1) >> 3, row_l)):
			xl_t += 8 * side
			n += 1
		if n < best_n:
			best_n = n
			best = xl_t
	return best


## Soak helper: column `c` has a floor (air over solid) above row `row_l`.
func _soak_floor_col(c: int, row_l: int) -> bool:
	if c < 0 or c >= player.solid_w:
		return false
	for ry in range(1, mini(row_l, player.solid_h)):
		var k := ry * player.solid_w + c
		if (player.solid[k] & 1) and not (player.solid[k - player.solid_w] & 1):
			return true
	return false


## --levelup=auto: confirm the open level-up menu at its cursor (menu_state 5)
## with an Enter key event -- GameInput._poll_pause reads the physical key, so
## this is the real START path (LevelUpMenu.tick state 5 pause_pressed).
func _soak_levelup_step(i: int) -> void:
	var md := MenuDirector._inst
	if md == null or md.level_up_menu == null:
		return
	var lm := md.level_up_menu
	var want := md.gui_state == MenuDirector.GuiState.LEVEL_UP and lm.menu_state == 5 \
		and (i & 7) < 4
	if want != bool(_soak_mon.get("lv_down", false)):
		var ev := InputEventKey.new()
		ev.physical_keycode = KEY_ENTER
		ev.keycode = KEY_ENTER
		ev.pressed = want
		Input.parse_input_event(ev)
		_soak_mon["lv_down"] = want
		if want:
			print("SOAK_LEVELUP confirm idx=%d frame=%d" % [lm.level_up_idx, i])


## Save directory for an automated run: "user://soak_slots/" when the launch
## is a headless soak (--frames=N), uses a soak hook or makes a world
## (--rando-gen=N), else "" (interactive launches keep SaveGame.dir = "user://").
static func soak_save_dir(args: PackedStringArray) -> String:
	for a in args:
		if a.begins_with("--frames=") or a.begins_with("--killboss=") \
				or a.begins_with("--talk=") or a.begins_with("--rngseed=") \
				or a.begins_with("--rando-gen=") \
				or a in ["--placecrystal", "--levelup=auto", "--logdespawn"]:
			return "user://soak_slots/"
	return ""


## The boss's script class (BossHorsehead ...) for the soak log.
static func _soak_boss_name(b: Node) -> String:
	var sc: Script = b.get_script()
	var gn := String(sc.get_global_name()) if sc != null else ""
	return gn if gn != "" else String(b.name)


## Death / gate / ViewCatchUp / pc_lock transitions after --killboss.
func _soak_boss_monitor(i: int) -> void:
	var m := _soak_mon
	var bs := get_tree().get_nodes_in_group("boss")
	var b: Node = bs[0] if not bs.is_empty() else null
	var bstate := "gone"
	if b != null:
		bstate = "alive"
		if b is GameObj and (b as GameObj).dstate != GameObj.DState.NORMAL:
			bstate = "dying"
		elif "dead" in b and b.dead:
			bstate = "dead"
		elif "director" in b and b.director.death_active():
			bstate = "dying"
	if m.get("boss", "") != bstate:
		print("SOAK_BOSS %s frame=%d xp_pending=%d xp=%d" % [bstate, i, Player.xp_pending, Player.xp])
		m["boss"] = bstate
	if (i - _soak_killboss_frame) % 240 == 120:
		print("SOAK_HB frame=%d xp=%d pend=%d boss=%s dying=%s explo=%s gui_state=%s dlg=%s pc=(%d,%d)" % [i, Player.xp, Player.xp_pending, bstate,
			str(b.get("_boss_dying")) if b != null else "-", str(b.get("_boss_explo")) if b != null else "-",
			str(MenuDirector._inst.gui_state) if MenuDirector._inst != null else "-", str(DialogueBox.is_open), player.xl, player.yt])
	var gates := get_tree().get_nodes_in_group("gates")
	var gsum := ""
	for gt in gates:
		if is_instance_valid(gt) and not gt.is_queued_for_deletion():
			gsum += str(gt.get("sub_state")) + ","
	if m.get("gates", "?") != gsum:
		print("SOAK_GATE sub_states=[%s] frame=%d" % [gsum, i])
		m["gates"] = gsum
	if m.get("vlb", -2) != _vlb_x:
		print("SOAK_VIEWLOCK boss_x=%d frame=%d" % [_vlb_x, i])
		m["vlb"] = _vlb_x
	var dur := GmView.cu_x_duration
	if m.get("dur", 0) == 0 and dur != 0:
		print("SOAK_EASE start dur=%d from=%d to=%d frame=%d"
			% [dur, GmView.cu_x_start, GmView.cu_x_end, i])
	elif m.get("dur", 0) != 0 and dur == 0:
		print("SOAK_EASE end t=%d dur=%d xc=%d pc_x=%d frame=%d"
			% [m.get("t", 0), m.get("dur", 0), GmView.xc(), player.xl + 8, i])
	m["dur"] = dur
	m["t"] = GmView.cu_x_time
	if m.get("lock", null) != player.pc_lock:
		print("SOAK_PCLOCK %s frame=%d" % ["on" if player.pc_lock else "off", i])
		m["lock"] = player.pc_lock


## --talk: walk to the nearest NPC, press Attack (B) through GameInput's forced
## mask (real press edges, game_input.gd:94-101) until a box opens, press B
## every 8 frames until it closes; door-service NPCs then get followed to
## their door with UP held (NPC_update_2:22-33 serve) for a second box.
func _soak_talk_step(i: int) -> void:
	var m := _soak_mon
	var phase: int = m.get("talk_phase", 0)
	if m.has("npc") and i <= int(m.get("refill_log_end", 1 << 30)):
		# StatRestore drain keeps running in live play after the box closes
		# (g_Step_A2.gml:8 update_stat_restore) -> keep logging 400f past the end
		if Player.hp != m.get("hp_last", Player.hp) or Player.mp != m.get("mp_last", Player.mp):
			print("SOAK_REFILL hp=%d mp=%d box_open=%s frame=%d" % [Player.hp, Player.mp, str(DialogueBox.is_open), i])
		m["hp_last"] = Player.hp
		m["mp_last"] = Player.mp
	if phase < 0:
		return
	if not m.has("npc"):
		var best: Node = null
		var bd := 1 << 30
		for e in get_tree().get_nodes_in_group("enemies"):
			if e is NPC and is_instance_valid(e) \
					and (_soak_talk_obj == "" or (e as NPC).obj_name == _soak_talk_obj):
				var d := absi((e as NPC).xl - player.xl)
				if d < bd:
					bd = d
					best = e
		if best == null:
			print("SOAK_DIALOGUE none frame=%d" % i)
			m["talk_phase"] = -1
			return
		m["npc"] = best
		m["hp0"] = Player.hp
		m["mp0"] = Player.mp
		m["spells0"] = Player.spells_learned
		print("SOAK_DIALOGUE target %s door=%s service=%s effect=%s dist=%d hp=%d mp=%d frame=%d"
			% [best.obj_name, str(best.is_door), str(best.is_service), best.house_effect, bd,
				Player.hp, Player.mp, i])
	var npc = m["npc"]
	if DialogueBox.is_open:
		if not m.get("open", false):
			m["open"] = true
			m["char36"] = false
			m["open_at"] = i
			var who := "?"
			for e in get_tree().get_nodes_in_group("enemies"):
				if e is NPC and (e as NPC)._talking:
					who = "%s@%d" % [(e as NPC).obj_name, (e as NPC).xl]
			print("SOAK_DIALOGUE open speaker=%s frame=%d" % [who, i])
		if i == int(m.get("open_at", -99)) + 20 and is_instance_valid(npc) and npc.is_door:
			print("SOAK_DIALOGUE door-npc talking=%s timer_a1=%d door_counter=%d frame=%d"
				% [str(npc._talking), npc.timer_a1, npc.door_counter, i])
		if not m["char36"]:
			for d in get_tree().get_nodes_in_group("dialogue_ui"):
				if d.get("_pos") != null and (int(d.get("_pos")) >= 36 or d.is_fully_shown()):
					m["char36"] = true
					print("SOAK_DIALOGUE char36 frame=%d" % i)
		# advance only once the page is fully typed (a player reading it)
		var shown := false
		for d in get_tree().get_nodes_in_group("dialogue_ui"):
			if d.has_method("is_fully_shown") and d.is_fully_shown():
				shown = true
		GameInput.force_held = (GameInput.B if (shown and (i & 7) == 0) else 0) \
			| (GameInput.U * int(phase == 1))
		return
	if m.get("open", false):
		m["open"] = false
		print("SOAK_DIALOGUE close frame=%d spells_learned=%d (was %d) hp=%d mp=%d"
			% [i, Player.spells_learned, int(m.get("spells0", 0)), Player.hp, Player.mp])
		if phase == 0 and is_instance_valid(npc) and npc.is_door:
			m["talk_phase"] = 1
			m["phase1_end"] = i + 900
		else:
			m["talk_phase"] = -1
			m["refill_log_end"] = i + 400
			GameInput.force_held = 0
		return
	if not is_instance_valid(npc):
		GameInput.force_held = 0
		m["talk_phase"] = -1
		return
	var pcx := player.xl + (Player.WW >> 1)
	if phase == 0:
		if npc.in_talk_range(player) and npc.can_talk(player):
			# the Attack dispatch (_physics_process town-NPC greet) talks to the
			# FIRST talkable NPC in group order: wait while another one is first
			var first: Node = null
			for e in get_tree().get_nodes_in_group("enemies"):
				if e is NPC and (e as NPC).in_talk_range(player) and (e as NPC).can_talk(player):
					first = e
					break
			GameInput.force_held = GameInput.B if (first == npc and (i & 1) == 0) else 0
		else:
			GameInput.force_held = GameInput.R if npc.xl > player.xl else GameInput.L
		return
	# phase 1: follow the door NPC to its doorway, hold UP there
	if i > int(m["phase1_end"]):
		print("SOAK_DIALOGUE door-serve timeout door_xc=%d door_counter=%d npc_xl=%d pc_cx=%d frame=%d"
			% [npc.door_xc, npc.door_counter, npc.xl, pcx, i])
		GameInput.force_held = 0
		m["talk_phase"] = -1
		return
	var tx: int = npc.door_xc
	if absi(pcx - tx) > 3:
		GameInput.force_held = GameInput.R if tx > pcx else GameInput.L
	else:
		GameInput.force_held = GameInput.U


## True when an explicit --scene=<name> names no loaded scene (boot quits
## with exit code 2 and `UNKNOWN SCENE <name>` instead of loading scenes[0]).
static func unknown_scene_arg(scene_arg: String, scene_list: Array) -> bool:
	return scene_arg != "" and scene_list.find(scene_arg) < 0


## GM PlatformA/B/Cloud/Raft = children of `Platform` (objects.json parent
## chain), stepped by update_Platforms before the PC. Ported: PlatformA, Raft.
static func _is_gm_platform(n: Object) -> bool:
	return n is PlatformA or n is PlatformRaft


## PC_update_death.gml:1-10: a dead PC whose damage-stun has run out stops
## the room music, plays the death jingle and leaves for rmB_Death (the port's
## DEATH screen chain, which owns lives--/death_count and re-entry). GM checks
## it at the A2 head (g_Step_A2.gml:2-5), which runs under the DIALOGUE states
## too; room_goto_ ends the room, whose g_Room_End.gml:13-14 drops any open
## dialogue window (gui_window_can_draw = 0, gui_state = NONE).
func _pc_update_death() -> bool:
	if player == null or not (player.is_dead and player.stun_timer == 0):
		return false
	player.is_dead = false                 # PC_update_death:4 (consume the flag)
	if music_player != null:
		stop_music()                       # :6 audio_stop_sound(mus_rm_inst)
		# rmB_Death is a room without music, neither town nor palace is left by it: the next
		# room's theme starts afresh, its intro only if it is ready (Audio_Room_Start.gml:132-164)
		_music_body_file = ""
		_drawn_theme = ""
		_rearm_intros(_intro_consumed, "", _ow_area_name(ow_pcrc), true, true)
	Svc.audio.play("_PC_Death")            # :7 (jingle at the screen open)
	_shut_dialogue()
	_drop_exit()                           # dead while he sinks into a pipe
	_menus.open_death(player)
	return true


## The GM gameplay view at an update_view_1 point (GmView). post_pump=false:
## g_Step_A2.gml:28 (after PC_update_1). post_pump=true: :43-46 (again only
## if the PC moved during the pump), then the port's view pins — a boss arena
## (Boss_update_start.gml:9-11 set_camera_xy(arena_x - viewW_, viewYT) +
## view_lock |= 3, held as _vlb_x) or a GameEnd cutscene hold
## (Cutscene_GameEnd_1B_update.gml:32-34). The boss lock's RELEASE is GM pump
## work, so it is applied BEFORE the :43-46 re-follow: ArenaGateA_step.gml:
## 10-31 (view_lock &= ~boss, |= rm; ViewCatchUp_init; VER 2 keeps pc_lock
## while ViewCatchUp_state) once the boss is gone and every ArenaGate has
## reached ST_CTRL (freed); a gate-less boss releases at its drop
## (GameObjectB_step.gml:38-47 -- ViewCatchUp_init only for Thunderbird, obj
## 34). The ease itself runs inside GmView.update (update_view_1.gml:58-67);
## its end clears pc_lock (:130/:264, consume_pc_unlock). Last: PC_update_2
## -> GO_update_cam_vars. The drawn camera is GmView (_sync_drawn_view, D-6).
## (view_lock_rm, view_lock) under a view pin. The GameEnd_1B ceremony:
## Cutscene_GameEnd_1B_update.gml:32-33 `g.view_lock_rm = 15; g.view_lock |=
## g.view_lock_rm` (all four bits, room-wide); every other pin (boss arena /
## ShadowBoss / minigame) ORs the horizontal pair 3 over the room lock.
static func pin_view_lock(ge1b_pin: bool, lock_rm: int) -> Vector2i:
	if ge1b_pin:
		return Vector2i(15, 15)
	return Vector2i(lock_rm, lock_rm | 3)


## True while the _WestA_3B GameEnd_1B cutscene owns the view (its pin is the
## view_lock_rm = 15 one, not the boss/cutscene `| 3`). Reset per room start.
var _ge1b_view_lock := false


func _gm_view_update(post_pump: bool) -> void:
	if player == null or world == null:
		return
	var px := player.xl + (Player.WW >> 1)
	var py := player.cy()
	if not post_pump:
		GmView.update(px, py)
		_view_pc_unlock()
		view_xl_og = calc_view_xl_og(px)       # update_view_1.gml:282
		return
	_boss_view_lock_step(px, py)
	player.view_lock_boss = 3 if _vlb_x >= 0 else 0
	player.arena_x = _vlb_arena if _vlb_x >= 0 else Vector3i(-1, -1, -1)
	if GmView.pc_moved(px, py):
		GmView.update(px, py)
		_view_pc_unlock()
		view_xl_og = calc_view_xl_og(px)
	var pin := float(_vlb_x)
	if cutscene_cam_x >= 0.0:
		pin = cutscene_cam_x
	if pin >= 0.0:
		GmView.set_camera_xy(int(pin) - (GmView.w >> 1), GmView.yt)
		var vl := pin_view_lock(cutscene_cam_x >= 0.0 and _ge1b_view_lock, GmView.view_lock_rm)
		GmView.view_lock_rm = vl.x
		GmView.view_lock = vl.y
	else:
		GmView.view_lock = GmView.view_lock_rm   # ArenaGateA_step.gml:12-13
	GmView.pc_cam_vars(px, py)


## update_view_1.gml:130/:264: a ViewCatchUp end sets g.pc_lock = 0.
func _view_pc_unlock() -> void:
	if GmView.consume_pc_unlock() and player != null:
		player.pc_lock = false


var _vlb_arena := Vector3i(-1, -1, -1)       # Boss.arena_xl / arena_x / arena_xr


## Latch / release g.view_lock_boss (see _gm_view_update). Latch while a boss
## director holds the arena lock; release once no boss holds it AND no
## ArenaGate is still alive (the gate frees at its ST_CTRL), then -- gated
## bosses (ArenaGateA_step.gml:14-30) and Thunderbird (GameObjectB_step.gml:
## 45-47) -- ViewCatchUp_init (ViewCatchUp_init.gml case 2). A gated release
## keeps the PC locked while ViewCatchUp_state is set (ArenaGateA_step.gml:
## 25-30: pc_lock = 0 only when the state is 0); the ease's end unlocks it.
func _boss_view_lock_step(px: int, py: int) -> void:
	var b := _boss_pin_node()
	if b != null:
		_vlb_x = int(b.director.arena_x)
		_vlb_arena = Vector3i(b.director.arena_xl, b.director.arena_x, b.director.arena_xr)
		_vlb_gated = bool(b.director.gates_enabled)
		_vlb_catchup = _vlb_gated or b is BossThunderbird
		return
	if _vlb_x < 0 or _arena_gates_live():
		return
	_vlb_x = -1
	GmView.view_lock = GmView.view_lock_rm       # ArenaGateA_step.gml:11-13
	if _vlb_catchup:
		GmView.catchup_init(px, py)               # ArenaGateA_step.gml:14 / GameObjectB_step.gml:46
		if _vlb_gated and GmView.catchup_state != 0 and player != null:
			player.pc_lock = true                 # ArenaGateA_step.gml:25-30 (VER 2)
	_vlb_gated = false
	_vlb_catchup = false


## Any ArenaGate still in its ladder (GM: the instance exists until ST_CTRL).
func _arena_gates_live() -> bool:
	if not is_inside_tree():
		return false
	for g in get_tree().get_nodes_in_group("gates"):
		if is_instance_valid(g) and not g.is_queued_for_deletion():
			return true
	return false


## GM GameObject_create quest gate: a spawn qualifies when hex_str(f.quest_num)
## appears in its _Qualified_Quest_Nums override (no override = both quests) —
## GameObject_create.gml:32 string_pos(hex_str(f.quest_num), val); hex_str =
## 2-digit uppercase hex ("01"/"02"). Threaded to SaveGame.quest_num (#198).
## Also covers the g_Room_Start_2.gml:39-41 brightness-row gate: the port's
## rm_brightness recompute walks INSTANCED torches, which only exist past
## this filter.
static func spawn_quest_ok(s: Dictionary) -> bool:
	var q := str(s.get("quest", ""))
	return q == "" or ("%02X" % SaveGame.quest_num) in q


## update_view_og.gml:3: the 256-wide NES-view left edge,
## clamp(pc.x - 128, cam_xl_min(), cam_xr_max() - 256), refreshed at the end
## of every update_view_1 (:282) and at room start (g_Room_Start.gml:765).
static func calc_view_xl_og(pc_x: int) -> int:
	return GameObj.gm_clamp(pc_x - 128, GmView.cam_xl_min(), GmView.cam_xr_max() - 256)


## GOB_update_2b gate for a PRXM GOB1 body: not ocsHV2 (ocsHV2.gml / ocsH2.gml:
## (!(ocs & 24) || !(ocs & 3)) && ocs < 224 -- GOB_update_2 reaches 2b when
## !ocsHV1, GOB_update_2a when !ocsHV2, and ocsHV2 implies ocsHV1) AND
## in_despawn_dist.gml: x < view_xl_og - 352 || x > view_xr_og + 352
## (view_xr_og = view_xl_og + 255, update_view_og.gml:4).
static func gob_far_despawn_due(x: int, y: int, ww: int, hh: int, vxl_og: int) -> bool:
	if GmView.ocs_hv2(GmView.ocs(x, y, ww, hh)):     # GO_update_ocs.gml vs GmView
		return false
	return x < vxl_og - DESPAWN_DIST or x > (vxl_og + 255) + DESPAWN_DIST


## Those whose script does not get to GOB_update_2b out of view: they stay where they are, wounds and all.
## IronKnuckle_update.gml:52-55 (only under ocsH3), Geldarm_update.gml:35-56 (nor under !ocsH1, unless it is
## hit and sinks, :2-34); Wizard_update.gml and Gellzem_update.gml never call it.
static func stays_when_far(oname: String, n: Object) -> bool:
	return oname in ["IrKnA", "WizaA", "GlzmA"] or (oname == "GeldA" and n.get("scrunch_dir") == 0)


## The boss whose director holds the arena view lock, else null.
func _boss_pin_node() -> Node:
	if not is_inside_tree():
		return null
	for b in get_tree().get_nodes_in_group("boss"):
		if "director" in b and b.director.view_locked:
			return b
	return null


## The scene's TileWorld (owns grids + tile mutation; set on scene swap).
var world: TileWorld = null

## HALLOWEEN H6: the town BGR re-skin (p_Room_Start.gml:184-271). The GM
## splices 4 palette slices over BGR1..4 in pal_rm_def per room start; the
## port mutates the scene layer materials' c_to (the SB1-blackout pattern)
## and restores the snapshots at the NEXT populate — same per-visit scope.
var _niao_db := {}
var _hw_pal_snap := {}


func _hw_restore_palettes() -> void:
	for m in _hw_pal_snap:
		if is_instance_valid(m):
			m.set_shader_parameter("c_to", _hw_pal_snap[m])
	_hw_pal_snap.clear()


func _hw_apply_palettes() -> void:
	if not Halloween.enabled or current == null or current_town == "" \
			or not (current_town in Halloween.THEME_TOWNS):
		return
	var kind := _town_kind()                   # p_Room_Start.gml:193-200
	if kind == "":
		return
	var ramp := Halloween.town_ramp(current_town, kind == "House")
	if ramp.size() != 4:
		return
	var base_order := str(Palette._config().base_order)
	# every drawn layer carries pal_pi/pal_order metas (scene_loader:167-168);
	# c_to[k] = pal[base_order.find(order[k])] (Palette.layer_material) — the
	# ramp replaces palette slots 0-3, slots 4-7 keep their originals
	var targets := []
	for c in current.get_children() + get_tree().get_nodes_in_group("scenery"):
		if c is CanvasItem and c.has_meta("pal_pi") and c.material is ShaderMaterial:
			targets.append([c.material, int(c.get_meta("pal_pi")),
				str(c.get_meta("pal_order", base_order))])
	for pi in 4:
		var m = _meta_or_null(current, "bgr%d_material" % (pi + 1))
		if m is ShaderMaterial:
			targets.append([m, pi, base_order])
	for t in targets:
		var m: ShaderMaterial = t[0]
		var pi: int = clampi(int(t[1]), 0, 3)
		var order: String = str(t[2])
		var to = m.get_shader_parameter("c_to")
		if not (to is PackedColorArray) or _hw_pal_snap.has(m):
			continue
		_hw_pal_snap[m] = (to as PackedColorArray).duplicate()
		var new_to := to as PackedColorArray
		for k in 8:
			var src_slot := base_order.find(order[k]) if k < order.length() else k
			if src_slot >= 0 and src_slot < 4:
				new_to[k] = Color(str(ramp[pi][src_slot]))
		m.set_shader_parameter("c_to", new_to)

## Exits held shut (GM Exit.open == 0): exit NAME -> true. Owned by
## Challenge_SwitchB ver 3; cleared on every room populate.
var closed_exits := {}

## Runtime OPEN overrides for exits authored open:0 (GM Exit.open = 1 set by
## code — the Magical Key House door, Cutscene_MagicalKeyHouse_update:11-21).
## Cleared per populate (GM rebuilds exits closed on room entry); the three
## shortcut doors go by their quest flag, read in _exit_open_live.
var opened_exits := {}

## Break/crumble tiles: delegated to TileWorld (migration step 3).
func _check_break_tiles() -> void:
	if player == null or world == null:
		return
	world.tick_break(player)


const CUCCO_SKILL_PROJ1 := 8         # f_init.gml:104-112
const CUCCO_SKILL_PROJ2 := 16


## update_pc_proj_1a.gml: a stab throws a beam at full life -- with the SWORD item and
## attack level 4 or more, one container short of it is enough (mod_PCBeamHP ships 1).
## Never with FIRE up, except for a cucco that knows the beam but not the flame.
static func beam_ready(pc: Player) -> bool:
	var need := Player.HP_MAX
	if (Player.items & 32768) and Player.atk_level >= 4:
		need -= 32
	if Player.hp < need:
		return false
	if not (Player.spells_active & 16):
		return true
	return pc.is_cucco and (Player.cucco_skills & (CUCCO_SKILL_PROJ1 | CUCCO_SKILL_PROJ2)) \
		== CUCCO_SKILL_PROJ1


## spawn_pc_proj_2a.gml:5-68: one shot in sight at a time (counted over the 256 px NES
## view). Two with FIRE at attack level 4; with the SWORD item a second beam once the first
## is 35 frames old. The pool has six places.
func _pc_proj_free() -> bool:
	var live: Array = []
	if is_inside_tree():
		for grp in ["beams", "player_flames"]:
			for sh in get_tree().get_nodes_in_group(grp):
				if is_instance_valid(sh) and not sh.is_queued_for_deletion():
					live.append(sh)
	var tokens := 1
	if Player.spells_active & 16:
		if Player.atk_level >= 4 \
				and (not player.is_cucco or (Player.cucco_skills & CUCCO_SKILL_PROJ2)):
			tokens += 1
	elif Player.items & 32768:
		for sh in live:
			if sh is PlayerBeam and (sh as PlayerBeam).life <= PlayerBeam.LIFE_SECOND:
				tokens += 1
				break
	for sh in live:
		var r: Rect2 = sh.body_rect()
		if r.position.x < view_xl_og + 256 and r.end.x > view_xl_og:
			tokens -= 1
	return tokens > 0 and live.size() < 6


## spawn_pc_proj_2a + spawn_pc_proj. The shot starts 3 px left of Link's centre, whichever
## way he faces, at the height of the stab.
func _spawn_pc_proj() -> void:
	if player == null or not player.pc_proj_ready() or not _pc_proj_free():
		return
	var cucco: bool = player.is_cucco
	var fire := (Player.spells_active & 16) != 0 \
		and (not cucco or (Player.cucco_skills & CUCCO_SKILL_PROJ2) != 0)
	if cucco and not (Player.cucco_skills & (CUCCO_SKILL_PROJ1 | CUCCO_SKILL_PROJ2)):
		return
	if player.pc_lock_bits & (2048 if fire else 1024):
		return
	var x := player.xl + 8 - 3
	var shot: Node2D
	if fire:
		shot = PlayerFlame.new()
		shot.setup(x + 4, player.yt + (-1 if cucco else (4 if player.stab_type else 13)) + 8,
			player.x_scale)
		shot.add_to_group("player_flames")
	else:
		shot = PlayerBeam.new()
		shot.setup(x, player.yt + (-4 if cucco else (0 if player.stab_type else 10)),
			player.x_scale)
		shot.add_to_group("beams")
	shot.z_index = RenderLayers.PC_PROJ   # PCProj_init.gml:9 depth -32
	shot.add_to_group("spawned")          # non-persistent: dies on room change
	add_child(shot)
	player.disguise_enabled = false       # a shot blows the cover (GameObject_create.gml:120-126)
	if fire:
		Svc.audio.fire_request()          # aud_play_fire(1): the crackle alone
	else:
		Svc.audio.play("_Sword_Beam")


## Overworld scene entry (GM Overworld_Step): on ARRIVAL at a cell, if it hosts
## an open room and the movement direction is a permitted _AccessRm slot, enter
## through that specific room exit (caves are tunnels with two OW cells -> two
## exits, so the spawn side depends on which way you walked in).
const _DIR_SLOT := {1: 0, 2: 1, 4: 2, 8: 3}   # R/L/D/U move_dir -> access_rm index

func _check_ow_exits() -> void:
	if not ow_player.arrived:
		return
	var c := ow_player.cell()
	# raft docks (Overworld_Step.gml:325-349): with the RAFT (bit 4) ride to the
	# paired dock, unless Link came onto this one from the water side
	if Player.items & 4:
		for r in ow_db.get("rafts", []):
			var a := Vector2i(int(r.a[0]), int(r.a[1]))
			var b := Vector2i(int(r.b[0]), int(r.b[1]))
			if c == a or c == b:
				var to := b if c == a else a
				var dir := (1 if to.x > c.x else 2) if to.y == c.y \
					else (4 if to.y > c.y else 8)
				if ow_player.move_dir != (dir ^ (3 if dir & 3 else 12)):
					ow_player.start_raft(to, dir)
					Svc.audio.play("_Fairy_Greeting")      # Overworld_Step.gml:344
				return
	var wcell = ow_world.get("cells", {}).get("%d,%d" % [c.x, c.y])
	if wcell == null or int(wcell.get("open", 0)) != 1:
		return
	_enter_ow_cell(c, wcell)


## Leave the overworld into the scene of cell `c`: f.reen = <owrc><pc_dir>_Exit
## (update_change_room_1a.gml:24-29). `from_blob`: enc_reen is still defined, so
## no fall scene (qual_fall_scene.gml).
func _enter_ow_cell(c: Vector2i, wcell: Dictionary, from_blob := false) -> void:
	var slot: int = _DIR_SLOT.get(int(ow_player.move_dir), -1)
	var access: Array = wcell.get("access_rm", [])
	if slot < 0 or slot >= access.size() or access[slot] == null:
		return                                 # can't enter walking this way
	ow_pcrc = c
	ow_encounter_type = 0                       # normal entry: full room spawns
	# the target ROOM comes from the direction slot's exit (GM parses it out of
	# f.reen, change_room_1a:91) -- towns share one cell between the left/right
	# street entries, so the cell-level "room" only fits one of them
	var rooms_arr: Array = wcell.get("access_room", [])
	var target := str(rooms_arr[slot]) if slot < rooms_arr.size() and rooms_arr[slot] != null \
		else str(wcell.get("room", ""))
	# R5 S4a: the OW hole rewire (update_change_room_1a:26-28 — the entry
	# exit is `f.dm_rando[hex(owrc)hex(pc_dir)_Exit]` first). move_dir IS
	# the GM pc_dir bit (R=1/L=2/D=4/U=8); the generator already stored
	# vertical entries at the ^12-flipped bit, GM-true.
	var enter_exit := str(access[slot])
	if RandoData.active():
		var owrc := (c.y << 8) | c.x
		var okey := "%s%s_Exit" % [RandoGen.hex_even(owrc),
			"%02X" % int(ow_player.move_dir)]
		var ov = RandoData.rd(okey)
		if ov != null:
			enter_exit = str(ov)
			target = _dest_room(enter_exit)
			print("RANDO ow-enter %s: %s -> %s (%s)" % [okey,
				str(access[slot]), enter_exit, target])
	# qual_fall_scene.gml:5: a `_CutScene` cell plays the fall first, unless a blob caught him
	_leaving = _travel_from_ow.bind(target, enter_exit)
	_leave_fall = 0 if from_blob else int(_ow_fall_cells.get("%d,%d" % [c.x, c.y], 0))
	# update_change_room.gml:27
	_leave_sound = "_Encounter_Enter" if from_blob or bool(wcell.get("special_enc", false)) else ""


func _travel_from_ow(room: String, exit_name: String) -> void:
	print("OW_ENTER ", room, " via ", exit_name)
	# DEV travel tracker
	dbg_last_travel = "OW via %s -> %s" % [exit_name, room]
	_enter_room(room, exit_name, true)


## rm_get_encounter_types.gml: `room` carries an _Enc_Type tag. The 32 tagged
## rooms are exactly the scenes _enter_encounter opens.
func _is_encounter_room(room: String) -> bool:
	return int(spawn_db.get("rooms", {}).get(room, {}).get("encounter", 0)) != 0


func _travel_to_ow(exit := {}) -> void:
	var room := current_room if current_room != "" else str(spawn_db.get("tiles", {}).get(scenes[idx], {}).get("room", ""))
	# The tag of the room being left decides, not how Link last left the overworld: after a
	# game over in an encounter he walks out of a town.
	var from_enc := _is_encounter_room(room)      # update_change_room_1a.gml:3
	var ename := str(exit.get("name", ""))
	# :34-37 f.reen = "_OvrwA_" + pcrc: back to the cell of the encounter
	if not from_enc:
		# :72-90 the exit's own row; North Palace and facing right without one
		var np: Array = ow_exit_table.get("north_palace", [63, 91])
		var row: Array = ow_exit_table.get("exits", {}).get(ename, np + [1])
		if exit.has("goto") and exit.goto == null:
			row = [int(np[0]) + 16, int(np[1]), 1]    # OWRC_NO_EXIT_DATA (data_exit.gml:117-126)
		ow_pcrc = Vector2i(int(row[0]), int(row[1]))
		# R5 S4 (:79): a relocated palace's entrance exits drop Link at the
		# HOST location's cell
		var ow_ov = RandoData.rd(ename + "_OWRC")
		if ow_ov != null:
			ow_pcrc = Vector2i(int(ow_ov) & 255, (int(ow_ov) >> 8) & 255)
			print("RANDO ow-return %s -> cell %s" % [ename, ow_pcrc])
		if int(row[2]) != 15:                     # 15 keeps the way he faced
			ow_pc_dir = int(row[2])
	print("OW_EXIT from ", room, " via ", ename, " cell=", ow_pcrc)
	# DEV travel tracker: room -> OW (named exit, or the encounter-return path)
	dbg_last_travel = "via %s -> OW" % (ename if ename != "" else "(return)")
	_show_overworld()
	_enter_ow_mode(ow_pcrc)


## g_Room_Start.gml:416-430: a room not entered from the overworld moves pcrc to
## its own cell, if it has one. A room with _show_ow_pos 0 (caves) leaves pcrc_map.
func _room_start_pcrc() -> void:
	var row = ow_exit_table.get("rooms", {}).get(current_room)
	if row != null:
		ow_pcrc = Vector2i(int(row[0]), int(row[1]))
		if not current_room in ow_exit_table.get("hide_pos", []):
			ow_pcrc_map = ow_pcrc


func _enter_ow_mode(c: Vector2i) -> void:
	_set_ow_paused(false)
	ow_encounter_type = 0                      # g_Room_Start.gml:583-587, room C
	_in_safe_encounter = false
	if _in_town_or_palace(current_room):       # g_Room_Start.gml:434 _C4
		_world_default()
	OWPlayer.shut_shuffle_exits(ow_tiles, ow_solid, ow_world)
	if ow_player != null:
		ow_player.queue_free()
	ow_player = OWPlayer.new()
	ow_player.z_index = 50
	add_child(ow_player)
	# typed overworld terrain (GM dg_solid + dg_tsrc), not the scene's binary layer
	ow_player.typed_solid = ow_solid
	ow_player.tsrc_tiles = ow_tiles
	ow_player.grid_w = ow_grid_w
	ow_player.grid_h = ow_grid_h
	ow_player.place_cell(c)
	ow_player.move_dir = ow_pc_dir
	ow_player.sprite_idx = ow_player._pick_sprite()
	ow_pcrc = c
	ow_pcrc_map = c                            # Overworld_Room_Start.gml:48-49
	SecretJokes.mirror_map(current.get_node_or_null("L_OW_TSRC"), c)             # :54
	# GM Overworld_Room_Start: pc_step_counter = 1 (the entry frame must NOT
	# bypass the cooldown latch) + enc_spawn_timer = 8 + enc_spawn_timer_add
	# (the +2 post-battle breather, g_Room_Start:623-629)
	ow_player.step_counter = 1
	_ow_spawn_timer = 8 + _ow_timer_add
	_ow_timer_add = 0
	# BAIT reset on every OW entry (Overworld_Room_Start:48-51): timer/owrc/
	# x/y clear; the countdown fuse is NOT reset — it keeps running. Not saved.
	_bait_timer = 0
	_bait_cell = Vector2i.ZERO
	_bait_px = Vector2.ZERO
	_bait_clear_node()
	# BTI boots water-sparkle (state resets with the node each OW entry)
	if _ow_sparkle != null:
		_ow_sparkle.queue_free()
	_ow_sparkle = OWSparkle.new()
	add_child(_ow_sparkle)
	if _ow_hidden != null:
		_ow_hidden.queue_free()
	_ow_hidden = OWHiddenExits.new()
	add_child(_ow_hidden)
	if _ow_marks != null:
		_ow_marks.queue_free()
	_ow_marks = OWItemMarks.new()
	add_child(_ow_marks)
	_ow_marks.setup(spawn_db)
	ow_guard = c
	cam.position = ow_player.position + Vector2(8, 8)   # same pin as the per-tick one
	_set_ow_music()   # GM Audio_Room_Start: pick the OW theme for the entry cell's area
	_set_mode(Mode.OVERWORLD)


## GM Overworld_Step OWRC_CHANGE (:480-487): after the flute-warp relocates the
## PC, clear the BAIT drop, reset the encounter spawn timer (8 + the post-battle
## breather), and drop the live encounter instances (ds_grid_clear(dg_enc_inst)).
## Reuses the OW-entry reset shape; the tile refresh (:479) is a no-op in the
## port (the full 256x256 OW terrain is always loaded — dialect noted).
func _ow_warp_reset() -> void:
	_bait_timer = 0
	_bait_cell = Vector2i.ZERO
	_bait_px = Vector2.ZERO
	_bait_clear_node()
	_ow_spawn_timer = 8 + _ow_timer_add
	_ow_timer_add = 0
	for m in get_tree().get_nodes_in_group("ow_monsters"):
		m.queue_free()
	ow_guard = ow_player.pcrc_cell


func _exit_ow_mode() -> void:
	_set_ow_paused(false)
	if ow_player != null:
		ow_player.queue_free()
		ow_player = null
	for m in get_tree().get_nodes_in_group("ow_monsters"):
		m.queue_free()
	if _ow_sparkle != null:
		_ow_sparkle.queue_free()
		_ow_sparkle = null
	if _ow_hidden != null:
		_ow_hidden.queue_free()
		_ow_hidden = null
	if _ow_marks != null:
		_ow_marks.queue_free()
		_ow_marks = null
	_bait_clear_node()
	ow_guard = Vector2i(-1, -1)


## Wandering encounter blobs (GM Overworld_enc_spawn/inst_update, ported
## faithfully): a spawn PASS runs every OW frame, gated by enc_spawn_timer
## (biome _Spawn_Cooldown in 21-frame slow-ticks -- update_game_timers timer_b
## cadence) with a forced bypass each time pc_step_counter wraps to 0 (once per
## 256px walked). One pass places UP TO 4 blobs into the 6 slots (one slot is
## skipped where RandomOG[2]&3 lands), types drawn from the 4x4 table below --
## NOTE: every chance-ladder outcome spawns; there is no "none" column, strong
## appears in 3 of 4 columns, fairies only in column 3. Placement = PC centre
## +-32px (64 on axis-biomes FIELD/DESER/SWAMP/BEACH), axes alternating.
## A blob touch sets encounter_type; the room-populate strong/weak filter eats it.
## Entry/post-battle grace = the GM timers (entry 8 units + battle +2,
## docs/gm/OVERWORLD.md §3). BAIT (W3): with f.items&ITM_MEAT the fuse/drop/
## aim model from Overworld_enc_spawn_update:228-288 + enc_inst_update:41-45
## runs — see the bait blocks below.
var _ow_spawn_timer := 0       # enc_spawn_timer (slow-tick units)
var _ow_timer_b: int:          # g.timer_b, one clock for the whole game (g_Create.gml:235)
	get:
		return GameObj.timer_b
	set(v):
		GameObj.timer_b = v
## g.encounter_type: 0 none / 1 weak / 2 strong / 4 fairy. Kept while the scene
## lives (a death inside re-enters with the same pack); zeroed on the overworld
## and in every room without an _Encounter tag (g_Room_Start.gml:584-587).
var ow_encounter_type := 0
## g.in_safe_encounter (g_Room_Start.gml:583-596): a fairy scene, or one opened
## on a biome that spawns no instances (_PATH_). No post-battle grace, and Link
## leaves 160 px from where he came in (PC_update_1c.gml:169-190).
var _in_safe_encounter := false

# dg_enc_obj_id_spawn_data_2 (Overworld_Create:293-314): [ladder col][row],
# rows consumed 3 -> 0 as blobs place. Tokens (g_Create:1236-1241):
# ENC_WEAK = 1, ENC_STRG = 2, ENC_FARY = 4.
const _ENC_TABLE := [[1, 2, 1, 1], [1, 1, 1, 2], [2, 1, 2, 1], [1, 4, 1, 4]]
const _ENC_AXIS_BIOMES := ["_FIELD", "_DESER", "_SWAMP", "_BEACH"]
# _EncounterInstance_Duration (Overworld_Create:275-287, slow-tick units)
const _ENC_DURATION := {"_FIELD": 10, "_DESER": 10, "_BEACH": 10,
	"_FORES": 24, "_SWAMP": 24, "_CEMET": 48, "_VOLCA": 48}


## GM biome of an overworld cell: tile-index class of the static land tile
## (water/animated cells have no biome -> no encounters).
## `shown` = through the shuffled-biome map (the encounter updates read it that
## way; is_safe_encounter_rm.gml reads the raw tile).
func _ow_biome(cx: int, cy: int, shown := true) -> String:
	if ow_tiles.is_empty() or cx < 0 or cy < 0 or cx >= ow_grid_w or cy >= ow_grid_h:
		return ""
	var i := cx * ow_grid_w + cy
	var tset := int(ow_tiles[2 * i + 1])
	var tile := int(ow_tiles[2 * i])
	# R5 S6 biome remap (enc_spawn_update:37-44 / enc_inst_update:159-166):
	# encounter typing follows the SHOWN biome. Walk/swamp lanes stay raw.
	var rv := RandoData.ow_tsrc_remap((tset << 8) | tile) if shown else -1
	if rv >= 0:
		tile = rv & 255
		tset = rv >> 8
	if tset != 4:                              # not the static land tileset
		return ""
	for b in ow_enc.get("biome_tiles", {}):
		if tile in ow_enc.biome_tiles[b]:
			return str(b)
	return ""


## Which area a cell belongs to (from the AREA_ zone rects) -> "_WestA_" etc.
func _ow_area(cx: int, cy: int) -> String:
	var z := _ow_zone_name(cx, cy)
	return z.left(-2) if z != "" else "_WestA_"


## The same with the part's number ("_WestA_01"), "" outside every zone. GM writes the
## zones into dg_area one over the other (init_data_1:535): the last one counts.
func _ow_zone_name(cx: int, cy: int) -> String:
	var out := ""
	for z in ow_world.get("zones", []):
		var zc := int(z.col)
		var zr := int(z.row)
		if cx >= zc and cx < zc + int(z.w) and cy >= zr and cy < zr + int(z.h):
			out = str(z.area) + str(z.zone)
	return out


## update_game_timers + update_og_rand on the overworld. timer_b (DURATION1 20)
## is the 21-frame slow tick for enc_spawn_timer and every blob's duration;
## counter1 paces the swamp walk and the blob re-aim.
func _ow_frame_timers() -> void:
	if GameObj.step_timer_b():
		if _ow_spawn_timer > 0:
			_ow_spawn_timer -= 1
		for m in get_tree().get_nodes_in_group("ow_monsters"):
			if m.life > 0:
				m.life -= 1
	GameObj.gcounter1 = (GameObj.gcounter1 + 1) & 255
	if not GmRandom.started():
		GmRandom.seed_now()
	else:
		GmRandom.tick()


## enc_inst_update.gml: an instance whose timer reached 0 is cleared at the top
## of the NEXT inst update, so it still holds its slot in that frame's spawn pass.
func _ow_clear_expired() -> void:
	for m in get_tree().get_nodes_in_group("ow_monsters"):
		if m.life <= 0:
			m.queue_free()


## The cell the encounter code works on (enc_spawn_update / enc_inst_update):
## pcrc, plus pc_dir while `dest_dist` -- the cell being entered, for the whole
## step; pcrc itself on arrival.
func _ow_enc_cell() -> Vector2i:
	var c := ow_player.pcrc_cell
	if ow_player.stepping():
		c += Vector2i(OWPlayer._dir_sign_x(ow_player.move_dir),
			OWPlayer._dir_sign_y(ow_player.move_dir))
	return c


## Both encounter updates. Returns the _encounter_target when a blob caught Link
## ({} otherwise); the caller travels after the frame's timers.
func _tick_ow_monsters() -> Dictionary:
	# both exit on flute_timer, read BEFORE Overworld_Step's own decrement: the
	# last tune frame is still frozen
	if ow_player.enc_flute:
		return {}
	_ow_spawn_pass()
	if DevFlags.no_encounters():
		for m in get_tree().get_nodes_in_group("ow_monsters"):
			m.queue_free()
		return {}
	_ow_clear_expired()
	# enc_inst_update: move every live blob; catch = enter the encounter.
	# While the bait is down the shared target becomes the MEAT tile centre
	# (enc_inst_update:41-45 target = ow_pc_xy + (BAIT_ow - pc_ow)).
	var bait_on := _bait_timer > 0
	var btarget := _bait_px if bait_on else Vector2.INF
	var any_random := false
	var live: Array = []
	for m in get_tree().get_nodes_in_group("ow_monsters"):
		if not is_instance_valid(m) or m.is_queued_for_deletion():
			continue
		var caught: bool = m.tick_blob(ow_player, GameObj.gcounter1, bait_on, btarget)
		any_random = any_random or m.used_random
		# :132 the contact test is skipped while the flute warp carries Link
		if caught and not ow_player.enc_warping:
			var target := _encounter_target()
			if not target.is_empty():
				# :202 g.encounter_type = the instance's type; the cell's own
				# scene has no _Encounter tag, so there it ends up 0
				if not target.own:
					ow_encounter_type = 4 if m.fairy else (2 if m.strong else 1)
				return target
			# no encounter scene for this cell: `continue`, the blob lives on
		live.append(m)
	# escape valve (enc_inst_update:214-236): on a re-aim frame where EVERY blob
	# homed, 50% chance one random blob is re-signed AWAY from the PC — never
	# while the bait is down (:325 `!BAIT_timer` — the anti-chase nerf is off)
	if (GameObj.gcounter1 & 15) == 0 and not any_random \
			and not bait_on and GmEngineRng.irandom(1) == 0:
		# :214 `!irandom(1)` is the LAST && term and draws even with no blob
		# alive; then ds_list_shuffle of the live slots and take [0] (:224-226)
		if not live.is_empty():
			GmEngineRng.shuffle(live)
			live[0].flip_away(ow_player)
	return {}


## GM Overworld_enc_spawn_update: the every-frame spawn pass. Gate: while the
## cooldown latch is armed, only the pc_step_counter==0 wrap (every 256px
## walked) forces a pass. Types come from _ENC_TABLE[ladder][row 3->0]; one of
## the up-to-4 placements is skipped where RandomOG[2]&3 lands.
func _ow_spawn_pass() -> void:
	# BAIT timer tick (enc_spawn_update:16-17): BEFORE the cooldown gates,
	# after the caller's flute gate (:4) — freezes during the tune only.
	if _bait_timer > 0:
		_bait_timer -= 1
		if _bait_timer == 0:
			_bait_clear_node()               # meat expires after 256 frames
	if DevFlags.no_encounters():
		return
	if ow_player.enc_rafting:
		return                               # :12-15 no new blobs on the raft
	# pc_step_counter as it stood before this frame's step: Overworld_Step
	# advances it after both encounter updates
	if _ow_spawn_timer > 0 and (ow_player.enc_step_counter != 0
			or _ow_zone_name(ow_player.pcrc_cell.x, ow_player.pcrc_cell.y) == "_WestA_01"):
		return                               # never early near the start (enc_spawn_update.gml)
	var pc := _ow_enc_cell()
	var biome := _ow_biome(pc.x, pc.y)
	var params: Dictionary = ow_enc.get("params", {}).get(biome, {})
	if biome == "" or params.is_empty() or not params.has("chances"):
		return
	if ow_player.enc_step_counter != 0:
		_ow_spawn_timer = int(params.get("cooldown", 32))   # re-arm the latch
	# chance ladder: one RandomOG byte against the biome thresholds
	var chances: Array = params.get("chances", [208, 176, 96, 0])
	var roll := GmRandom.byte(1)             # g.dl_RandomOG[|1]: the raw list index
	var idx1 := 0
	for i in chances.size():
		idx1 = i
		if roll >= int(chances[i]):
			break
	idx1 &= 3
	# slot walk: 6 slots, up to 4 placements, one skipped at RandomOG[2]&3
	var used := {}
	for m in get_tree().get_nodes_in_group("ow_monsters"):
		if is_instance_valid(m) and not m.is_queued_for_deletion():
			used[int(m.slot)] = true
	var idx_xy := (4 if biome in _ENC_AXIS_BIOMES else 0) | 3
	var idx2 := 3
	var a := 3
	var enemy_spawned := false
	var skip_roll := GmRandom.byte(2) & 3    # g.dl_RandomOG[|2]
	for slot in 6:
		if used.has(slot):
			continue
		if skip_roll == a:
			idx2 -= 1
			idx_xy -= 1
			a -= 1
			if a < 0:
				break
			continue
		var t: int = _ENC_TABLE[idx1][idx2]
		var m := OWMonster.make(t == 2)
		m.fairy = t == 4
		m.slot = slot
		m.life = int(_ENC_DURATION.get(biome, 10))
		# BAIT fuse (enc_spawn_update:228-238): on the FIRST hostile placement
		# of the pass (hostile = ENC_WEAK/ENC_STRG), with the meat owned and
		# no meat down, the fuse decrements — once per hostile-spawning pass.
		if not enemy_spawned and (t == 1 or t == 2):
			enemy_spawned = true
			if (Player.items & ITM_MEAT) and _bait_timer == 0 and _bait_countdown > 0:
				_bait_countdown -= 1
		# BAIT drop (:243-265): fuse at 0 -> the meat lands one tile behind
		# Link; can fire in the SAME pass that zeroed the fuse. The GM
		# `(!mot || mot==MOT_WALK)` gate is inherent here (the raft glide
		# never reaches the spawn pass).
		if enemy_spawned and (Player.items & ITM_MEAT) and _bait_timer == 0 \
				and _bait_countdown == 0:
			_bait_drop()
		# placement: PC centre, offset 32 (64 on axis-biomes) with the GM
		# sign/axis walk (idx_xy bits: &1 x-axis, &2 sign, &4 wide)
		var val := 32 + (32 if (idx_xy & 4) else 0)
		if (idx_xy & 2) == 0:
			val = -val                            # sign_(idx_xy & 2)
		# BAIT spawn-side aim (:283-288): while the meat is down, HOSTILE
		# blobs spawn on the meat's side of the PC (fairies keep the
		# alternating sign; no spawn-rate or count change)
		if _bait_timer > 0 and (t == 1 or t == 2):
			val = bait_side_val(val, (idx_xy & 1) != 0, _bait_px,
				ow_player.pos + Vector2(8, 8))
		m.pos = ow_player.pos + Vector2(8, 8)     # ow_pc_xy: Link's centre px
		if idx_xy & 1:
			m.pos.x += val
		else:
			m.pos.y += val
		m.position = m.pos
		m.z_index = 49
		m.add_to_group("ow_monsters")
		add_child(m)
		idx2 -= 1
		idx_xy -= 1
		a -= 1
		if a < 0:
			break


# ------------------------------------------------------------------- BAIT ----

## Fuse reset (Overworld_enc_spawn_update:250-251, verbatim):
##   BAIT_countdown = 3; if(!irandom($3)) BAIT_countdown += sign_(!irandom($1));
## roll4 = irandom($3) (0..3), roll2 = irandom($1) (0..1). !x -> 1/0;
## sign_(1) = +1, sign_(0) = -1 — so the next fuse is 3 at 3/4, and 2 or 4 at
## 1/8 each. Plain GM irandom, NOT the NES RandomOG cascade.
static func bait_reset_fuse(roll4: int, roll2: int) -> int:
	var c := 3
	if roll4 == 0:
		c += 1 if roll2 == 0 else -1
	return c


## Drop cell (Overworld_enc_spawn_update:255-259): "Place the MEAT 1 tile
## behind PC" — pcrc shifted one tile OPPOSITE pc_dir (bit_dir signs).
static func bait_drop_cell(pcrc: Vector2i, pc_dir: int) -> Vector2i:
	return Vector2i(pcrc.x - OWPlayer._dir_sign_x(pc_dir),
		pcrc.y - OWPlayer._dir_sign_y(pc_dir))


## Spawn-side aim (Overworld_enc_spawn_update:283-288): while the meat is
## down, hostile placements keep their magnitude but take the meat's side:
## `_val = abs(_val) * sign_(BAIT_ow - pc_ow)` on the slot's axis.
## sign_(0) = -1 (GM sign_ never returns 0).
static func bait_side_val(val: int, axis_x: bool, bait_px: Vector2, pc_px: Vector2) -> int:
	var d := (bait_px.x - pc_px.x) if axis_x else (bait_px.y - pc_px.y)
	return absi(val) * (1 if d > 0 else -1)


## The drawn meat (Overworld_Draw.gml:191-194: draw_sprite_(BAIT_SPRITE, 0,
## x, y, global.PI_MOB_ORG); sprite spr_Item_Meat_1a, origin (4,8) centred).
class BaitMeat extends Node2D:
	static var _tex: Texture2D
	func _init() -> void:
		z_index = 49                       # with the blobs, under the PC (50)
		if _tex == null:
			_tex = load("res://assets/items/spr_Item_Meat_1a_0.png")
		material = Palette.mob_material("ORG")   # PI_MOB_ORG
	func _draw() -> void:
		if _tex != null:
			draw_texture(_tex, Vector2(-4, -8))
		else:
			draw_rect(Rect2(-4, -8, 8, 16), Color(0.8, 0.4, 0.2))


## Arm the meat (Overworld_enc_spawn_update:249-264): reset the fuse, start
## BAIT_DURATION1 = $100 = 256 frames, place one tile opposite pc_dir.
func _bait_drop() -> void:
	# :113-115: `!irandom(3)` then, only on a hit, sign_(!irandom(1))
	var r4 := GmEngineRng.irandom(3)
	var r2 := GmEngineRng.irandom(1) if r4 == 0 else 1
	_bait_countdown = bait_reset_fuse(r4, r2)
	_bait_timer = 256                              # BAIT_DURATION1 (Create:226)
	_bait_cell = bait_drop_cell(ow_player.pcrc_cell, ow_player.move_dir)
	_bait_px = Vector2((_bait_cell.x << 4) + 8, (_bait_cell.y << 4) + 8)  # :261-264
	if _bait_node == null:
		_bait_node = BaitMeat.new()
		add_child(_bait_node)
	_bait_node.position = _bait_px
	print("BAIT drop at ", _bait_cell, " fuse->", _bait_countdown)


func _bait_clear_node() -> void:
	if _bait_node != null:
		_bait_node.queue_free()
		_bait_node = null


## What a blob contact opens (Overworld_enc_inst_update.gml:141-209), {} for
## nothing: {cell, own: true} = the cell's own scene, entered by pc_dir like a
## walk-in; {cell, own: false, room} = the terrain scene.
##  - :151-157 a _Special_Encounter cell exits before encounter_type / enc_reen
##    are written: its own scene, type 0.
##  - a NO_ENCOUNTER cell still needs a terrain scene to trigger, but
##    update_change_room_1a.gml:41 then drops enc_reen: its own scene.
func _encounter_target() -> Dictionary:
	var c := _ow_enc_cell()
	var wcell: Dictionary = ow_world.get("cells", {}).get("%d,%d" % [c.x, c.y], {})
	if bool(wcell.get("special_enc", false)):
		return {"cell": c, "own": true}
	var biome := _ow_biome(c.x, c.y)
	if biome == "":
		return {}                              # no _Has_Encounter_Scene (:168)
	# g.area_name comes from pcrc at the head of the step (Overworld_Step.gml:
	# 26-30): the cell being left
	var zone := _ow_zone(_ow_area(ow_player.enc_area_cell.x, ow_player.enc_area_cell.y), c)
	var room := str(ow_enc.get("rooms", {}).get("_Rm" + biome + zone, ""))
	if zone == "" or room == "":
		return {}                              # :197-201 ends the search
	if bool(wcell.get("no_enc", false)):
		return {"cell": c, "own": true}
	return {"cell": c, "own": false, "room": room}


## :175-195 -- the `area` zone whose rect holds `c`, as "<area><zone>"; "" when
## none does. GM walks the zones 01.. in order: the lowest number counts.
func _ow_zone(area: String, c: Vector2i) -> String:
	var out := ""
	for z in ow_world.get("zones", []):
		if str(z.area) == area and Rect2i(int(z.col), int(z.row), int(z.w), int(z.h)).has_point(c):
			if out == "" or area + str(z.zone) < out:
				out = area + str(z.zone)
	return out


func _enter_encounter(target: Dictionary) -> void:
	var pc: Vector2i = target.cell             # GM: pcrc = this cell, then exit_owrc
	var wcell: Dictionary = ow_world.get("cells", {}).get("%d,%d" % [pc.x, pc.y], {})
	print("ENCOUNTER ", _ow_biome(pc.x, pc.y), " -> ",
		wcell.get("room", "") if target.own else target.room,
		" type=", 0 if target.own else ow_encounter_type)
	if target.own:
		_enter_ow_cell(pc, wcell, true)
		return
	ow_pcrc = pc                               # come back to this exact cell
	_leaving = _travel_from_ow.bind(target.room, str(target.room) + "00")   # enc_reen
	_leave_fall = 0
	_leave_sound = "_Encounter_Enter"


## Room transitions. Faithful to the GM engine (pc_collide_exit + PC_update_1c):
## an Exit is a REGION and the PC leaves when its body meets an OPEN exit while
## pressed against that edge (side exits), pressing UP inside a door, or falling
## out the bottom. Exit-number high nibble = direction: 16=RIGHT 32=LEFT 64=DOWN
## 128=UP; 0 = entry anchor; nonzero with no dir bit = door.
## Interior/house exits get their return `goto` from a GM runtime ds_map lookup
## (val(ds_map_find_value(g.dm_rm, town+"_Backside_ExitA"), ...)) the static
## extractor can't evaluate, so they come out null -- stranding you inside. Reverse
## link: an exit that a door points INTO should return to that door. Only fills
## null gotos (first source wins), so every already-resolved exit is left untouched.
func _backlink_exits() -> void:
	var rooms: Dictionary = spawn_db.get("rooms", {})
	var by_name := {}
	for rid in rooms:
		for e in rooms[rid].get("exits", []):
			by_name[str(e.get("name", ""))] = e
	var fills: Array = []
	for rid in rooms:
		for e in rooms[rid].get("exits", []):
			var g = e.get("goto")
			if g == null or g == "OW":
				continue
			var tgt = by_name.get(str(g))
			if tgt != null and tgt.get("goto") == null \
					and str(tgt.get("name", "")) != str(e.get("name", "")):
				fills.append([tgt, e.get("name")])
	var n := 0
	for pair in fills:
		if pair[0].get("goto") == null:
			pair[0]["goto"] = pair[1]
			n += 1
	print("BACKLINK filled %d interior return exits" % n)


## Exit_construct.gml:43-62 self-latching shortcut doors. Each of these three
## exits is authored open:0 (drawn shut); emerging through it from the far side
## (arrival exit == f.reen) sets its f.dm_quests[<key>_Open] flag for this file
## (the ONLY writer of these keys). Exit name (port) -> GM dm_quests key.
## MidoChurch/FastTravel exit->key scoping per RESEARCH_QUEST_EVENTS §1.4 and
## g.dm_rm[<datakey>_Exit_Name] (rm_data_init_Town_A:546 / West_A:2477).
const LATCH_EXITS := {
	"_TownA_A01": "_MidoChurch_Open",     # Mido, church door ground level ($0A)
	"_TownA_1900": "_FastTravel02_Open",  # Nabooru backside -> Dragon Isl ($19)
	"_WestA_4000": "_FastTravel03_Open",  # Northern-Islands house door ($40)
}


## Exit_construct.gml:43-62: arriving through a self-latching shortcut exit (dest_exit ==
## f.reen) sets f.dm_quests[<key>_Open]. Returns true if it latched one of the three doors.
## `open` itself is worked out anew at each room start from the authored value and this
## file's flag (_exit_open_live); the authored table is never written.
static func reen_latch_exit(dest_exit: Dictionary) -> bool:
	var key: String = LATCH_EXITS.get(str(dest_exit.get("name", "")), "")
	if key == "":
		return false
	SaveGame.set_quest(key)               # f.dm_quests[<datakey>_Open] = true
	return true


## GM NPC_init2:72-78 church-door despawn gate. The invisible NPC_0 ver1 talker
## authored at $3C<<3 = x480 in the Mido overworld room (_TownA_A, GM dialogue key
## DK0008, rm_data_init_Town_A:535-536) despawns for good once the Mido church
## shortcut is latched. Its runtime dialogue-map key did NOT survive extraction
## (the arg was a g.dm_rm lookup, not a literal -> spawn row has extras:[null]), so
## we key off the GM-authored spawn identity (room, obj, ver, x) instead.
static func mido_church_door_despawned(oname: String, ver: int, sx: int, room: String) -> bool:
	return oname == "NPC_0" and ver == 1 and sx == 480 and room == "_TownA_A" \
		and SaveGame.has_quest("_MidoChurch_Open")


## GM per-town fast-travel torch palette (g_Room_Start:823-857): the lit ver-3
## TorchA takes a per-town PI_BGR row (switch on g.town_name). scene_loader
## exposes bgr1..4_material (PI_BGR1..4 = palette columns 0..3, :391-407); this
## maps the town to the right meta. Any town not listed -> default PI_BGR3.
const _FT_TORCH_MAT := {
	"_Rauru": "bgr4_material", "_Ruto": "bgr4_material",
	"_Saria": "bgr2_material", "_Mido": "bgr3_material",
	"_Nabooru": "bgr4_material", "_Darunia": "bgr1_material",
	"_New_Kasuto": "bgr4_material", "_Old_Kasuto": "bgr3_material",
	"_Bulblin": "bgr3_material",
}


## Palette-name ("BGR1".."BGR4") -> the current scene's bgr<N>_material meta
## (scene_loader:391-407). Falls back to PI_BGR1 (the GM exit palidx default,
## data_exit.gml:118) for unknown/empty names.
func _bgr_material(pal: String) -> Material:
	if current == null:
		return null
	match pal:
		"BGR2": return _meta_or_null(current, "bgr2_material")
		"BGR3": return _meta_or_null(current, "bgr3_material")
		"BGR4": return _meta_or_null(current, "bgr4_material")
		_: return _meta_or_null(current, "bgr1_material")


## `o.get_meta(key)` or null when the key is absent. Object.get_meta(key, null)
## treats a null default as "no default" and logs an engine ERROR on a miss
## (PORT_CONTRACT §9); this keeps the same null result without the error.
static func _meta_or_null(o: Object, key: String) -> Variant:
	return o.get_meta(key) if o.has_meta(key) else null


## An exit's LIVE `open` state (Exit_construct.gml:43-62 order): the rando
## `_Open` overlay beats the authored flag (:43-44), then the three quest
## latches force open over BOTH -- :45-62 run AFTER the rando override and
## fire on `!open`, so a latched shortcut door beats a rando-closed row
## (#217 audit F2). Then the runtime latches: closed_exits forces shut,
## opened_exits forces open. Shared by the _check_exits scan, the
## fast-travel torch gate (C3) and the door-draw open visuals (C4).
func _exit_open_live(ex: Dictionary) -> bool:
	var ename := str(ex.get("name", ""))
	if closed_exits.has(ename):
		return false
	var e_open := int(ex.get("open", 1))
	var rando_open = RandoData.rd(ename + "_Open")
	if rando_open != null:
		e_open = int(rando_open)
	if e_open == 0:
		var lkey: String = LATCH_EXITS.get(ename, "")
		if lkey != "" and SaveGame.has_quest(lkey):
			e_open = 1
	return e_open != 0 or opened_exits.has(ename)


const EXIT_DOOR := 16              # g_Create.gml:1198-1201 EXIT_TYPE_*
const EXIT_ELEVATOR := 32
const EXIT_PIPE := 64
const EXIT_VERT1 := 4              # EXIT_BIT_VERT1


## The exit's place, px (data_exit.gml:32-49, Exit_construct.gml): the rows carry the authored
## column; a right exit stands on the last page, a two-page room's exits move in by 2.
func exit_rect(e: Dictionary) -> Rect2i:
	return Rect2i(_exit_clm(e, "x", 0) << 3, int(e.get("y", 0)) << 3, int(e.get("w", 2)) << 3,
		(int(e.get("h", 2)) << 3) + (1 if _exit_type(e) & EXIT_DOOR else 0))


func _exit_clm(e: Dictionary, key: String, page: int) -> int:
	var num := int(e.get("num", 0))
	var pages := GmView.rm_w >> 8
	var clm := int(e.get(key, 0))
	if num & 16:
		clm = (clm & 31) + ((pages + page) << 5)
	if pages == 2 and num & 48:
		clm += -2 if num & 16 else 2
	return clm


static func _exit_type(e: Dictionary) -> int:
	return int(e.type) if e.get("type") != null else 0


static func _exit_side(e: Dictionary) -> int:
	return (int(e.get("num", 0)) >> 4) & 15


## The exit half of PC_update_1c.gml (:147-275): how Link leaves a room.
func _check_exits() -> void:
	if player == null or current == null or _leaving.is_valid() \
			or player.state != Player.PC_state.NORMAL:
		return
	var exits: Array = spawn_db.get("rooms", {}).get(current_room, {}).get("exits", [])
	var x := player.xl + 8
	var yb := player.yt + player.hh()
	var on_lift := player.elevator != null
	var body := Rect2i(x - 8, player.yt, 16, player.hh() + (0 if on_lift else 1))
	var ex := {}
	for e in exits:
		if _exit_open_live(e) and exit_rect(e).intersects(body):
			ex = e
			break
	if ex.is_empty() and _in_safe_encounter:
		ex = _safe_encounter_exit(exits, x)
		if not ex.is_empty():
			player.hspd = 0
			_travel(ex)
			return
	var yb_max := GmView.cam_yb_max()
	if ex.is_empty():
		if not _exit_pending.is_empty() and _exit_open_live(_exit_pending):
			if yb < yb_max - 8:
				_exit_pending = {}
			elif yb >= yb_max + 56:
				_travel(_exit_pending)
		return
	var side := _exit_side(ex)
	var rect := exit_rect(ex)
	match _exit_type(ex) & 240:
		EXIT_ELEVATOR:
			if not on_lift or player.entry_walk != 0:
				return
			var dist := ((player.hh() >> 2) * 3) - 1
			if (side & player._in_v and (yb < GmView.cam_yt_min() or yb > yb_max + dist)) \
					or (side & player._in_h and not GmView.ocs_h4(player.pc_ocs)):
				player.xl = 120 - 8
				player.position.x = player.xl
				_travel(ex)
		EXIT_PIPE:
			if player._in_down and not (_held_0 & GameInput.D) and player.ogr == 0 \
					and x - 8 >= rect.position.x and x + 8 <= rect.end.x:
				player.pipe_sink_timer = 37
				_travel(ex)
		EXIT_DOOR:
			if (GameInput.held & GameInput.U) and player.ogr == 0 \
					and not (_held_0 & GameInput.U) and yb >> 3 == rect.end.y >> 3 \
					and x >= rect.position.x + 3 and x <= rect.end.x - 3:
				_travel(ex)
		0:
			if side & 3:
				if not (player.view_lock_boss & side & 3) and player.entry_walk == 0 \
						and (not GmView.ocs_h4(player.pc_ocs) or x < 0 or x > GmView.rm_w - 1):
					player.hspd = 0
					_travel(ex)
			elif side & 4:
				if _exit_pending.is_empty():
					_exit_pending = ex
				if yb >= yb_max + 56:
					_travel(_exit_pending)


## PC_update_1c.gml:169-190: in a safe encounter entered by its middle exit, Link
## leaves by the first side exit once he is 160 px from the entry's centre.
func _safe_encounter_exit(exits: Array, x: int) -> Dictionary:
	if int(_exit_enter.get("num", 0)) & 240:
		return {}
	var r := exit_rect(_exit_enter)
	var xc := r.position.x + (r.size.x >> 1)
	if x >= xc - 160 and x < xc + 160:
		return {}
	for e in exits:
		if int(e.get("num", 0)) & 48:
			return e
	return {}


## update_out_of_bounds_fail_safe.gml / rm_restart.gml: lost outside the room, he leaves by
## the exit he came in by.
func _out_of_bounds_fail_safe() -> void:
	if player == null or _pc_spawn_due or player.state != Player.PC_state.NORMAL \
			or _menus.gui_state == MenuDirector.GuiState.DEATH:      # rmB_*: no g_Step_A1
		return
	if player.xl + Player.WW > -128 and player.xl < GmView.rm_w + 128 \
			and player.yt <= GmView.rm_h + 256:
		return
	var e := _exit_enter if not _exit_enter.is_empty() else _find_exit(current_room, "")
	if not e.is_empty():
		_travel(e)


## Resolve the room that owns a scene (tile file). A tile can be shared by
## several rooms (WestA_000 -> _WestA_00 AND _MazIs_C0); prefer the room in the
## same area as the scene so exits come from the right place.
func _room_for_scene(scene: String) -> String:
	# The extractor-designated tile OWNER (tiles[scene].room = room_of_tile) is the
	# authoritative room for a bare-tile load with no exit context (boot / --scene /
	# save-restore). Prefer it: deterministic (not dict-order-dependent) and it is
	# exactly the room whose spawns live in tiles[scene].spawns, so the fallback is
	# self-consistent. Only if the tile has no recorded owner do we scan the rooms.
	var owner := str(spawn_db.get("tiles", {}).get(scene, {}).get("room", ""))
	if owner != "":
		return owner
	var area := "_" + scene.substr(0, 5)
	var fallback := ""
	for rid in spawn_db.get("rooms", {}):
		if str((spawn_db["rooms"][rid] as Dictionary).get("tile", "")) == scene:
			if str(rid).begins_with(area):
				return str(rid)
			if fallback == "":
				fallback = str(rid)
	return fallback


## Room owning a goto/reen exit name. Every exit belongs to exactly one room, so
## look it up directly — robust against the extractor's variable-width room ids
## (both "_WestA_3" and "_WestA_32" exist; no fixed-width slice works). Falls
## back to stripping the 2-char exit number if the name isn't indexed.
func _dest_room(goto_exit: String) -> String:
	if _exit_owner.is_empty():
		for rid in spawn_db.get("rooms", {}):
			for e in (spawn_db["rooms"][rid] as Dictionary).get("exits", []):
				_exit_owner[str(e.get("name", ""))] = rid
	return str(_exit_owner.get(goto_exit, goto_exit.substr(0, goto_exit.length() - 2)))


## Fall direction bits of a LEAVE exit's type: get_fall_scene_type.gml:5-12 —
## `g.exit_leave.exit_type & g.FallScene_BITS` then `>> FallScene_BITS_SHIFT`
## ($10, g_Create.gml:2301-2306). Single-bit in all shipped data (etA1 DOWN /
## etB2 RIGHT / etB3 LEFT, RoomData_Create.gml:621-641).
static func fall_dir_of_exit(exit: Dictionary) -> int:
	var t = exit.get("type")
	return ((int(t) >> 16) & 0xF) if t != null else 0


# ---- ROOM CHANGES (update_change_room.gml) ---------------------------------
const CHANGE_LEAVE := 9            # ChangeRoom_LEAVE_DURATION1, g_Create.gml
const CHANGE_LEAVE_FALL := 5       # ChangeRoom_LEAVE_DURATION2
const CHANGE_ENTER := 34           # ChangeRoom_ENTER_DURATION1
const CHANGE_ENTER_BIG := 8        # scene_enter_add_tiles.gml:254-260
const ENTER_WALK := 9              # EnterRoom_DURATION_SIDE
const ENTER_LIFT := 255            # EnterRoom_DURATION_ELEV
var _change_timer := 0             # g.ChangeRoom_timer
## The way out he has taken (g.exit_leave / OVERWORLD.exit_owrc): what builds the next room.
var _leaving := Callable()
var _leave_fall := 0               # get_fall_scene_type of it
var _leave_sound := ""
var _leave_x := 0                  # g.leave_rm_x
var _exit_enter := {}              # g.exit_enter, the exit he came in by
var _from_death := false           # coming_from DEAD: the same room again after a death
var _exit_pending := {}            # g.exit_leave_pending
var _exit_history: Array = []      # g.dm_exit_leave_history
var _pc_spawn_due := false         # pc.state == state_SPAWN
var _held_0 := 0                   # Input.held_0: the keys held since he came in
var _blank: ColorRect = null
var _music_held := false           # not Audio.can_play_mus_rm_body


## update_change_room.gml:1-3 _RETURN
func _changing_room() -> bool:
	return _change_timer > 0 or (_leaving.is_valid()
		and (player == null or player.pipe_sink_timer <= 0))


## update_OptionsMenu.gml in a room change; at all other times A1 steps it (_menus.tick). True =
## the options have this step. Their first one returns 0 (:36-55): the change goes on once more.
func _options_in_change() -> bool:
	if mode != Mode.SIDE_SCROLL or player == null:            # room_type "A"
		return false
	var open := _options_hold()
	if not open and _menus.gui_state not in [MenuDirector.GuiState.NONE, MenuDirector.GuiState.OPTIONS,
			MenuDirector.GuiState.GEE]:
		return false
	_menus.tick(player, true)                                  # true: only the options can open
	# Opened on the step that leaves the room, they would hang in GM: g_Room_End.gml:14 takes
	# gui_state away, and OPEN1 waits for it for ever. Here that press does nothing.
	if not open and _menus.gui_state == MenuDirector.GuiState.OPTIONS \
			and _leaving.is_valid() and _leave_fall == 0 and _change_timer == 1:
		_menus.options_menu._shut()
		_menus.gui_state = MenuDirector.GuiState.NONE
	return open


## The options, or the graphics editor they lead to, are open and have this step to themselves.
func _options_hold() -> bool:
	return _menus.gui_state in [MenuDirector.GuiState.OPTIONS, MenuDirector.GuiState.GEE] \
		and not _menus._leave


## update_change_room.gml: 9 frames of empty screen (5 and the fall scene where he falls), the
## next room is built, 34 more frames. True = the rest of the step is skipped.
## A quit box or a death ends the room, but not the timer: it runs on through the CONTINUE and the
## title screen, black until it is out, and their music waits for it.
func _update_change_room() -> bool:
	if not _changing_room():
		return false
	if _change_timer <= 0:
		if player != null:
			_leave_x = player.xl
			if player.elevator != null:
				_leave_fall = 0                      # qual_fall_scene.gml
		_change_timer = CHANGE_LEAVE_FALL if _leave_fall != 0 else CHANGE_LEAVE
		if _leave_fall == 0 and _leave_sound != "":
			Svc.audio.play(_leave_sound)
	if _fall != null:
		_fall.tick()
	_change_timer -= 1
	# ContinueSaveScreen steps by its own event and takes keys at once; the lives screen after it
	# counts by g.counter1, which stands still (g_Step.gml:58, :79)
	if _menus.gui_state == MenuDirector.GuiState.DEATH \
			and _menus.death_screen.phase != DeathScreen.Phase.NEXTLIFE:
		_menus.tick(player)
	if _change_timer > 0:
		return true
	if not _leaving.is_valid():
		_hold_music(false)
		return true
	if _leave_fall != 0:
		_start_fall_scene(_leave_fall)
		_leave_fall = 0
		return true
	var go := _leaving
	_change_reset()
	_change_timer = CHANGE_ENTER
	go.call()
	return true


func _change_reset() -> void:
	_change_timer = 0
	_drop_exit()


## g_Room_End.gml:49-54, g_Room_Start.gml:202: the way out he had taken and the fall scene end with
## the room.
func _drop_exit() -> void:
	_leaving = Callable()
	_leave_fall = 0
	_leave_sound = ""
	if _fall != null:
		_fall.queue_free()
		_fall = null


## Surface_Step.gml:8-14: from the frame he leaves until the next room stands, the screen is
## the room's background colour and nothing else. It and the fall scene are drawn last
## (Surface_Draw_End.gml:1-13), over the HUD and every menu.
func _sync_blank(tl: Vector2) -> void:
	if _blank == null:
		return
	_blank.visible = _fall == null and (_change_timer > 0 or _pending_exit != ""
		or _death_cell.x >= 0 or (_leaving.is_valid()
		and (player == null or player.pipe_sink_timer == 0)))
	_blank.color = backdrop_color if mode == Mode.SIDE_SCROLL \
		and _menus.gui_state != MenuDirector.GuiState.DEATH else Color("#010101")
	_gm_menus.visible = _fall == null and not _blank.visible
	# Surface_Draw_End.gml:1-8 covers these two as well, open or not: the game would wait for a
	# player who sees nothing. The editor (GEE) is drawn after that in GM, too.
	_gm_top.visible = _gm_menus.visible or _quit_menu.is_open() or _options_hold()
	_blank.position = tl
	_blank.scale = Vector2.ONE / cam.zoom


## DEV TOOLS: writes to the log how long a room stood empty on the real screen, from the picture
## that ended the black screen to the one with Link. GM's EnterRoom_SpawnGO_DELAY makes it 33.3 ms.
var _gap_from := -1                # -1 not waiting, 0 black screen, else the time of the first picture

func _log_room_gap() -> void:
	if _blank == null or mode != Mode.SIDE_SCROLL or not DevFlags.keys_on():
		_gap_from = -1
	elif _blank.visible:
		_gap_from = 0
	elif _gap_from == 0:
		_gap_from = Time.get_ticks_usec()
	elif _gap_from > 0 and player != null and player.visible:
		print("ROOM_GAP %s %.1f ms" % [current_room, (Time.get_ticks_usec() - _gap_from) / 1000.0])
		_gap_from = -1


## update_change_room.gml:55-122: the 109 frames of the fall scene.
func _start_fall_scene(fdir: int) -> void:
	# FallScene_update.gml: Link's own side in a room, 1 on the overworld
	_fall = FallSceneOverlay.new(fdir,
		int(player.x_scale) if player != null and mode != Mode.OVERWORLD else 1)
	add_child(_fall)
	_fall.tick()                          # FallScene_update, at the end of this step
	_change_timer = FallSceneOverlay.DURATION
	stop_music()                          # destination music re-triggers
	Svc.audio.play("_FallScene_Sound")
	print("FALL SCENE dir=", fdir, " (109f)")


## g.exit_leave = `exit`. The step goes on to its end; the change starts with the next one.
func _travel(exit: Dictionary) -> bool:
	_leaving = _travel_commit.bind(exit)
	_leave_fall = fall_dir_of_exit(exit)
	_leave_sound = "_Encounter_Leave" if _is_encounter_room(current_room) else ""
	return true


## update_change_room_1a.gml.
func _travel_commit(exit: Dictionary) -> void:
	var ename := str(exit.get("name", ""))
	var goto_exit := str(exit.goto) if exit.get("goto") != null else "OW"
	# R5 S4 (task #207): the exit-rewire overlay (Exit_construct.gml:7 —
	# `goToExitName = val(f.dm_rando[exitName+"_goto_reen"], authored)`).
	# An "_OvrwA_<owrc>" value = GM's OW destination form; the landing cell
	# rides the `<exit>_OWRC` row read inside _travel_to_ow.
	var g_ov = RandoData.rd(ename + "_goto_reen")
	if g_ov != null:
		goto_exit = str(g_ov)
		print("RANDO exit %s -> %s" % [ename, goto_exit])
	# :46-70 a room left by its exits in the right order leads elsewhere
	_exit_history.append(ename)
	if _exit_history.size() > 256:
		_exit_history.pop_front()
	var sq: Dictionary = spawn_db.get("rooms", {}).get(current_room, {}).get("exit_sequence", {})
	if not sq.is_empty() and _exit_history.slice(-sq.names.size()) == sq.names:
		goto_exit = str(sq.goto)
		Svc.audio.play("_Secret")
	if goto_exit == "OW" or goto_exit.begins_with("_OvrwA_"):
		_travel_to_ow(exit)
		return
	var dest_room := _dest_room(goto_exit)
	if not spawn_db.get("rooms", {}).has(dest_room):       # g_Room_Start.gml:686-709: no Exit there
		goto_exit = _door_there(ModInfo.start())
		dest_room = _dest_room(goto_exit)
	print("TRAVEL ", scenes[idx], " -> ", dest_room, " via ", goto_exit)
	# DEV travel tracker (debug bottom label): source exit name -> dest room + entry exit;
	# "(fall)" marks a fall-scene transition.
	dbg_last_travel = "via %s -> %s entry %s%s" % [ename, dest_room, goto_exit,
		" (fall)" if fall_dir_of_exit(exit) != 0 else ""]
	_enter_room(dest_room, goto_exit)


## The room's exit called `exit_name`, else its first (g_Room_Start.gml:686-706).
func _find_exit(room: String, exit_name: String) -> Dictionary:
	var exits: Array = spawn_db.get("rooms", {}).get(room, {}).get("exits", [])
	for e in exits:
		if str(e.get("name", "")) == exit_name:
			return e
	return exits[0] if not exits.is_empty() else {}


## g_Room_Start: build `room`, with Link coming in by its exit `exit_name`. `run` = the start
## of a run (coming_from FILE / CONT).
func _enter_room(room: String, exit_name: String, from_ow := false, run := false) -> bool:
	var rinfo: Dictionary = spawn_db.get("rooms", {}).get(room, {})
	var i := scenes.find(str(rinfo.get("tile", "")))
	if rinfo.is_empty() or i < 0:
		print("ENTER_ROOM no such room: ", room)
		_change_timer = 0
		return false
	if from_ow:
		# Overworld_Step.gml:26-30: g.area_name was the area under Link as of his last step
		var under := Vector2i.ZERO if ow_player == null else ow_player.enc_area_cell
		var zone := "" if under == Vector2i.ZERO else _ow_zone_name(under.x, under.y)
		if zone != "":
			_area_id = zone.substr(1, 5)
		_exit_ow_mode()
	var same_room := room == current_room and not from_ow and not run and not _from_death
	_area_room_start(room, from_ow, run)
	idx = i
	current_room = room
	_exit_enter = _find_exit(room, exit_name)
	_exit_pending = {}
	# Exit_construct: the arrival exit unlatches one of the three shortcut doors for good
	reen_latch_exit(_exit_enter)
	if not from_ow:
		_room_start_pcrc()
	_apply_backdrop()
	_room_light_reset()
	_swap(SceneLoader.build_scene(_build_tile_for_room(), current_room), false, same_room)
	if current == null:
		return false
	var size: Vector2i = current.get_meta("map_size_px", Vector2i(512, 1024))
	if _change_timer > 0 and (int(current.get_meta("graphic_layers", 0)) >= 8
			or (size.x >> 8) * (size.y >> 8) > 4):
		_change_timer += CHANGE_ENTER_BIG
	_update_label(scenes[idx])
	if not run:
		_room_start_music(_room_theme())
	_run_entry = run                     # populate deals the Halloween town tracks
	_spawn_pc_at_exit()
	_run_entry = false
	if run:
		_room_start_music(_room_theme())     # picked after the deal, as in GM
	return true


## g_Room_Start.gml:743-765: Link stands at the exit, unseen, while the view is set and the
## room's objects come in; PC_spawn puts him on his feet two frames later.
func _spawn_pc_at_exit() -> void:
	if not _new_player():
		return
	player.entry_side = _exit_side(_exit_enter)
	player.x_scale = Player.last_x_scale
	player.update_form()
	player.visible = false
	_set_pc_spawn_xy(false)
	player.xl = player.spawn_xl
	player.yt = player.spawn_yt
	player.position = Vector2(player.xl, player.yt)
	GmView.snap(player.spawn_xl + 8, player.spawn_yt + 16)
	view_xl_og = calc_view_xl_og(player.spawn_xl + 8)
	_pc_spawn_due = true
	_populate_spawns()
	_set_mode(Mode.SIDE_SCROLL)


## set_pc_spawn_xy.gml. `placed`: the room's objects exist, so a lift takes him along.
func _set_pc_spawn_xy(placed: bool) -> Elevator:
	var land := _landing_exit(_exit_enter)
	var sx := _exit_clm(land, "spawn_x", -1) << 3
	var sy := int(land.get("spawn_y", 0)) << 3
	if player.is_cucco and Player.cucco2_active and Player.cucco2_option:
		sy += 16
	sx = GameObj.gm_clamp(sx, GmView.cam_xl_min() - 40, GmView.cam_xr_max() + 24)
	sy = GameObj.gm_clamp(sy, GmView.cam_yt_min() - 24, GmView.cam_yb_max() - 24)
	if _exit_type(_exit_enter) & EXIT_VERT1:
		var r := exit_rect(_exit_enter)
		sx = GameObj.gm_clamp((_leave_x >> 4) << 4, r.position.x, r.end.x - 16)
	var lift: Elevator = null
	if placed and player.entry_side and _exit_type(_exit_enter) & 240 == EXIT_ELEVATOR:
		for el in get_tree().get_nodes_in_group("elevators"):
			if not el.is_queued_for_deletion() and el.serves(int(_exit_enter.num)):
				lift = el
				lift.to_spawn()
				sx = lift.cx - 8
				sy = lift.floor_y() - player.hh()
				break
	player.spawn_xl = sx
	player.spawn_yt = sy
	return lift


## PC_spawn.gml.
func _pc_spawn() -> void:
	_pc_spawn_due = false
	var side := player.entry_side
	var by_lift := _exit_type(_exit_enter) & 240 == EXIT_ELEVATOR
	player.entry_walk = ENTER_LIFT if by_lift else (ENTER_WALK if side & 3 else 0)
	var lift := _set_pc_spawn_xy(true)
	if side & 8 and not by_lift:                  # :21-31 not inside the ceiling
		var a := Vector2i(player.xl, player.yt) + (player.cs_btm[0] as Vector2i)
		var b := Vector2i(player.xl, player.yt) + (player.cs_btm[1] as Vector2i)
		if player.collide_solid_grid(a.x, a.y) or player.collide_solid_grid(b.x, b.y):
			player.spawn_yt = ((mini(_free_row_above(a), _free_row_above(b)) + 1) << 3) \
				- player.hh()
	var face := 0
	if side & 3:
		face = -1 if side & 1 else 1
	elif by_lift:
		face = Player.last_x_scale
	else:
		var r := exit_rect(_exit_enter)
		face = 1 if player.spawn_xl + 8 > r.position.x + (r.size.x >> 1) else -1
	player.enter_room(lift, face)
	_held_0 = GameInput.held


## find_row_solid(0, clm, row, -1): the first empty cell from `p` up.
func _free_row_above(p: Vector2i) -> int:
	var c := p.x >> 3
	var r := p.y >> 3
	if c < maxi(0, GmView.cam_xl_min() >> 3) \
			or c >= mini(player.solid_w, GmView.cam_xr_max() >> 3) \
			or r >= mini(player.solid_h, GmView.cam_yb_max() >> 3):
		return 255
	while r >= maxi(0, GmView.cam_yt_min() >> 3):
		if player.solid[r * player.solid_w + c] == 0:
			return r
		r -= 1
	return 255


## R5 S1 (set_pc_spawn_xy:10, one of the nine scene_used reads): a swapped room's
## landing reads the SRC room's SAME-num exit's Spawn_x/Spawn_y (GM composes the
## exit name from _scene_used + the arrival exit's num-suffix). The exit LIST /
## types / entry-walk num stay HOST (GM Exit rows are rm_name-keyed) — only
## spawn_x/spawn_y follow the swap. Group exit signatures guarantee the slot;
## a missing one keeps host + WARNs. Identity when unswapped.
func _landing_exit(dest_exit: Dictionary) -> Dictionary:
	if dest_exit.is_empty():
		return dest_exit
	var src := RandoData.scene_swap(current_room)
	if src == current_room or src == "":
		return dest_exit
	var num := int(dest_exit.get("num", -1))
	for x in spawn_db.get("rooms", {}).get(src, {}).get("exits", []):
		if int(x.get("num", -2)) == num:
			var d := dest_exit.duplicate()
			d["spawn_x"] = int(x.get("spawn_x", dest_exit.get("spawn_x", 4)))
			d["spawn_y"] = int(x.get("spawn_y", dest_exit.get("spawn_y", 8)))
			return d
	print("RANDO landing WARN: src %s has no exit num %d; keeping host" % [src, num])
	return dest_exit


## Death = re-enter the scene fresh (GM NextLife -> f.reen -> g_Room_Start:
## every room system re-inits — gates open, boss re-arms, camera unpinned,
## spawns repopulate). Fixes the stale-boss-room softlock (BOSS_CHAIN_PLAN
## §6.3). The DeathScreen/GameOver chain stays UI Phase I (DEFERRED).
## Called mid-tick from the player's damage path, so only FLAG here — the
## rebuild runs at the top of the next _tick_side_scroll (tearing the scene
## down mid-tick would tick freed nodes).
var _death_cell := Vector2i(-1, -1)
var _death_room := ""                        # room id preserved across the death rebuild
var _gameend_kill_frame := -1                # W8 soak hook (--gameend-kill=N)
## Soak hook (--castspell=BIT): at frame 30 of a --frames run, learn+select+cast
## the given spell bit once (refills MP first) and print the outcome — lets a
## live-room ENIGMA (64) cast be smoke-tested headless. Test-only.
var _soak_cast_bit := 0
var _debug_menu: DebugMenu                    # in-game debug overlay (BACKSLASH / =)
## DEV TOOLS (debug menu; inert when unused):
## - dbg_light_override: -1 = authored room light; 0..2 forces rm_brightness
##   through the same _tick_room_light -> _apply_room_light recompute path.
## - dbg_last_travel: how the current scene was entered (exit name + resolved
##   entry, or the mechanism: fall/respawn/load) — shown on the bottom label.
var dbg_light_override := -1
var dbg_last_travel := ""
var trial_room := ""                       # where a test from the editor was started ("From here")

func death_refresh() -> void:
	if scenes.is_empty() or player == null:
		return
	_death_cell = player.spawn_cell          # the entry landing (place_at sets it)
	# Preserve the room the player died IN. The rebuild re-runs _show_scene, which
	# resets current_room to the tile OWNER (_room_for_scene) — wrong for a shared-
	# tile non-owner room. GM re-enters via f.reen -> the same room (g_Room_Start),
	# so snapshot it here and restore it after the rebuild (before spawns populate).
	_death_room = current_room
	dbg_last_travel = "respawn (death)"       # DEV travel tracker
	# lives-- / death_count++ now happen in Player.on_death() inside the DEATH screen
	# chain (GM DeathScreen_Step); death_refresh just restores stats for re-entry.
	# NextLife-from-DEAD restores BOTH stats (g_Room_Start:362-367).
	Player.hp = Player.HP_MAX
	Player.mp = Player.MP_MAX


## Room theme back after the boss-gate ceremony (GM: the ArenaGate step tail
## re-enables room music once the doors finish opening).
func resume_room_music() -> void:
	if not scenes.is_empty():
		_play_music(_room_theme())


# ---- dark rooms (LIGHTING_DARK_ROOMS_PLAN Phase 1) ------------------------
## GM rm_brightness 0..2 (update_rm_brightness): dark-class rooms recompute
## per frame from the candle (mod_RM_BRIGHTNESS_SYS = 2) + lit torches; at
## MAX the room renders lit. Palette selection mirrors GO_add_palidx_set /
## color_tiles: tiles + PC + enemy mobs dim; always-bright families (items,
## elevators, doors, gates, torches, fairies, fire) keep their materials.
var _dark_class := -1
var rm_brightness := 2


## p_Room_Start.gml:166 "_DarkRoom" of the room (not of the scene the randomizer shows in it).
## The room is built lit; _room_start_light sets its light once its torches exist.
func _room_light_reset() -> void:
	_dark_class = int(spawn_db.get("rooms", {}).get(current_room, {}).get("dark", -1))
	rm_brightness = 2
	_apply_room_light()


## g_Room_Start_2.gml:10-60: the light is right before the first picture of the room. The
## torches that come lit count at once, though they are only seen two steps later.
func _room_start_light() -> void:
	var was := rm_brightness
	rm_brightness = _room_light()
	if was < 2 or rm_brightness < 2:
		_apply_room_light()


func _room_light() -> int:
	if dbg_light_override >= 0:            # DEV TOOL slider (debug menu TLS tab)
		return mini(dbg_light_override, 2)
	if _dark_class < 0:
		return 2
	var b := 1 if (Player.items & 1) else 0     # candle (f.items & 1)
	for t in get_tree().get_nodes_in_group("torches"):
		if t.is_lit and not t.is_queued_for_deletion():
			b += t.brightness
	return mini(b, 2)


func _tick_room_light() -> void:
	var b := _room_light()
	if b != rm_brightness:
		rm_brightness = b
		_apply_room_light()


func _apply_room_light() -> void:
	var lvl := rm_brightness if (_dark_class >= 0 and rm_brightness < 2) else -1
	GameObj.room_dark_level = lvl   # Player inherits it (extends GameObj)
	GameObj.dark_bgr2_mat = Palette.dark_layer_material(_dark_class, lvl, 1, "WRBGYMKC") if lvl >= 0 else null
	if current != null:
		for c in current.get_children():
			if c is TileMapLayer and c.has_meta("pal_pi"):
				if lvl >= 0:
					var m := Palette.dark_layer_material(_dark_class, lvl,
						int(c.get_meta("pal_pi")), str(c.get_meta("pal_order")))
					if m != null:
						c.material = m
				else:
					c.material = c.get_meta("lit_material")
	if is_inside_tree():
		for e in get_tree().get_nodes_in_group("enemies"):
			if e is GameObj and (e as GameObj)._mob_idx != "":
				(e as GameObj).apply_mob_palette((e as GameObj)._mob_idx,
					(e as GameObj)._mob_dungeon)
		# torches darken with the room (NOT in GM's always-bright families)
		for t in get_tree().get_nodes_in_group("torches"):
			if t.has_method("set_room_light"):
				t.set_room_light(lvl, _dark_class)


## What Link needs of a room besides its grids: the breakable floors as they were built and the
## liquid's depth.
func _player_room_init() -> void:
	player.live = true
	player.break_def = player.break_tiles.duplicate()
	player.liquid_z = int(current.get_meta("liquid_z", 60))


## The PC object of a new room.
func _new_player() -> bool:
	var solids := current.get_node_or_null("Solids")
	if solids == null:
		return false
	var size: Vector2i = current.get_meta("map_size_px", Vector2i(512, 1024))
	player = Player.new()
	player.name = "Player"
	player.z_index = RenderLayers.PC                 # PC_init.gml:11 depth -33
	add_child(player)
	player.carry_in(_pc_carry)
	_pc_carry = {}
	player.solid = solids.get_meta("solid_grid")
	player.solid_w = size.x >> 3
	player.solid_h = size.y >> 3
	player.liquid = current.get_meta("liquid_grid", PackedInt32Array())
	player.spike = current.get_meta("spike_grid", PackedInt32Array())
	player.break_tiles = current.get_meta("break_grid", PackedInt32Array())
	_player_room_init()
	return true


## A start on a cell of the room, by none of its exits (dev tools).
func _respawn_player_at(cell_x: int, cell_y: int) -> void:
	if not _new_player():
		return
	_exit_enter = {}
	_pc_spawn_due = false
	player.place_at(cell_x, cell_y)
	_room_entry_view_snap()
	_populate_spawns()
	_set_mode(Mode.SIDE_SCROLL)


## --back, a test from the editor: after his death the same room again, but Link stands at `cell` and not where he came
## in. `began`: where the test had put him, for a death after which there is no such place.
func _go_on_at(cell: Vector2i, began: Vector2i) -> void:
	var came := _exit_enter
	_exit_pending = {}
	_from_death = true                        # coming_from DEAD
	_show_scene(idx, _death_room)
	_death_room = ""
	_room_start_pcrc()
	_respawn_player_at(cell.x, cell.y)        # in by no exit: a lift he came by would wait outside for him
	_from_death = false
	_exit_enter = came
	player.spawn_cell = began
	player.iframes_timer = Player.IFRAMES_HIT     # an enemy may stand there
	TrialStart.stands(player)


## World-space bbox of an enemy for the debug overlay (handles the varied
## enemy classes: GameObj-derived have xl/yt + WW/ww; others use position).
func _enemy_rect(e) -> Rect2:
	var w := 16
	var h := 16
	if e.has_method("ww"):               # Zelda: asleep she is wider
		w = e.ww()
	elif "ww" in e:
		w = e.ww
	elif "WW" in e:
		w = e.WW
	if "hh" in e:
		h = e.hh
	elif "HH" in e:
		h = e.HH
	if "xl" in e:
		return Rect2(e.xl, e.yt, w, h)
	return Rect2(e.position.x, e.position.y, w, h)


## Spawn a Bot two tiles ahead of the player (B key / --bot flag).
func _spawn_bot() -> void:
	if player == null or current == null:
		return
	var bot := EnemyBot.new()
	bot.name = "Bot"
	bot.z_index = 49
	bot.add_to_group("enemies")
	bot.solid = player.solid
	bot.solid_w = player.solid_w
	bot.solid_h = player.solid_h
	add_child(bot)
	# drop from just above ground, 6 cells ahead
	var cx := (player.xl >> 3) + (6 * player.x_scale)
	bot.place_at(clampi(cx, 1, player.solid_w - 3), (player.yt >> 3) + 2)


## Spawn (or move) the player near the camera: snap to the 8px grid, then
## drop to the first solid below. Enter key / --play flag.
func _spawn_player() -> void:
	if current == null:
		return
	var solids := current.get_node_or_null("Solids")
	if solids == null or not solids.has_meta("solid_grid"):
		label.text += "  [no SOLIDS - cannot spawn]"
		return
	var size: Vector2i = current.get_meta("map_size_px", Vector2i(512, 1024))
	var w := size.x >> 3
	var h := size.y >> 3
	if player == null:
		player = Player.new()
		player.name = "Player"
		player.z_index = RenderLayers.PC             # PC_init.gml:11 depth -33
		add_child(player)
	player.solid = solids.get_meta("solid_grid")
	player.solid_w = w
	player.solid_h = h
	player.liquid = current.get_meta("liquid_grid", PackedInt32Array())
	player.spike = current.get_meta("spike_grid", PackedInt32Array())
	player.break_tiles = current.get_meta("break_grid", PackedInt32Array())
	_player_room_init()
	_exit_enter = {}
	_pc_spawn_due = false
	# find ground below the camera-centered cell (or the test override)
	var placed := false
	var cx := clampi(int(cam.position.x) >> 3, 2, w - 3)
	var cy := clampi(int(cam.position.y) >> 3, 0, h - 6)
	if spawn_cell_override.x >= 0:
		cx = spawn_cell_override.x
		cy = spawn_cell_override.y
		if TrialStart.is_test():               # Editor._play_at has found the ground, that of a bridge too
			player.place_at(cx, cy)
			placed = true
	for row in range(cy, h):
		if placed:
			break
		var pidx := row * w + cx
		if pidx < 0 or pidx >= player.solid.size():
			break                    # DEFERRED :749 belt-and-braces: never index past the grid
		if player.solid[pidx] & 1:
			player.place_at(cx - 1, row)
			placed = true
			break
	if not placed:
		player.place_at(cx, h - 2)
	_room_entry_view_snap()
	_populate_spawns()
	_set_mode(Mode.SIDE_SCROLL)


## PRXM proximity-spawn streaming (GM update_go_spawn_1b + GOB_despawn):
## roaming enemies spawn when their point nears the view (view + 8px margin),
## despawn 352px beyond it, and re-arm for respawn; killed ones respawn only
## after the player has moved away. Live cap = the GM dl_gob1 pool
## (GameObj.available_update_idx_gob, update_go_spawn_1b.gml:9-12).
const SPAWN_DIST1_X := 8         # g_Create.gml:1174
const SPAWN_DIST1_Y := 8         # g_Create.gml:1175
const SPAWN_DIST2_X := 24        # g_Create.gml:1176 (respawn type 1 margin)
const SPAWN_DIST2_Y := 24        # g_Create.gml:1177
const DESPAWN_DIST := 352        # in_despawn_dist.gml:1 _DIST

var _prxm_pending: Array = []    # {"s": spawn dict, "i": index}
var _prxm_alive := {}            # spawn index -> [entry, node, respawn_type]

# ===== GM _Spawn_Permission: kill memory of the area =====
## g_Room_Start.gml:431-438: the killed of the room data stay dead until one of these.
## _C1 a run starts (file or CONTINUE); _C2 the area name of the side-scroll room entered is
## not the one in force, which on the overworld is that of the land under Link; _C3 a town or
## palace is entered from the overworld; _C4 the overworld is entered from one. A trip over the
## overworld alone brings nobody back, and neither does a death. The overworld's own changes
## are undone with them (:439-518). Session-only, like GM's runtime dm_spawn (permanent
## memory is items/doors via SaveGame). Encounter rooms: _encounter_room_start.
var _area_dead := {}             # "room|spawn_i" -> true
var _area_id := ""               # g.area_name without its two "_"


func _area_tick(new_area: String) -> void:
	if new_area != _area_id:
		_area_id = new_area
		_world_default()


## g_Room_Start.gml:437-518: spawn_data_set_default and the overworld's reset.
func _world_default() -> void:
	_area_dead.clear()
	OWPlayer.ow_reset_session(ow_tiles, ow_solid)


## get_dungeon_num / get_town_num of a room (g_Room_Start.gml:101-104).
func _in_town_or_palace(room: String) -> bool:
	return room.begins_with("_Palc") or spawn_db.get("towns", {}).has(room)


## _C1, _C2 and _C3 for the side-scroll `room`; current_room is still the last one. A palace
## the randomizer moved counts as the area it stands for (`_Dungeon_Area`).
func _area_room_start(room: String, from_ow: bool, run: bool) -> void:
	var area := room.substr(1, 5)
	var was := str(RandoData.rd(current_room + "_Dungeon_Area", _area_id)).trim_prefix("_").left(5)
	var now := str(RandoData.rd(room + "_Dungeon_Area", area)).trim_prefix("_").left(5)
	_area_id = area
	if run or was != now or (from_ow and _in_town_or_palace(room)):
		_world_default()
	OWPlayer.shut_shuffle_exits(ow_tiles, ow_solid, ow_world)


## The per-room key for spawn-scoped save/kill state (consumed items, killed-this-
## visit, challenge/kakusu latches). GM keys these by rm_name, never the tile file
## (data_spawn_3a) — so shared-tile rooms must NOT alias. current_room is the port's
## rm_name (reliable on every entry path after the Phase-0 fix); the scenes[idx]
## fallback only fires in the "" edge (never in a real room).
func _room_key() -> String:
	if current_room != "":
		return current_room
	return scenes[idx] if idx < scenes.size() else "?"


func _dead_key(spawn_i: int) -> String:
	return "%s|%d" % [_room_key(), spawn_i]


## The doll id (ITEM_ID) of a spawn: the placed item's, else the authored doll's; "" = no
## doll. go_spawn_priorities.gml:27-66 leaves out one that is acquired.
static func spawn_doll_id(s_dk: String, ovr: bool) -> String:
	if RandoData.active() and ovr and RandoData.spawn_item_override.has(s_dk):
		var id := str(RandoData.spawn_item_override[s_dk])
		return id if id.begins_with("_1UP") else ""
	return str(SaveGame.DOLL_SPAWNS.get(s_dk, ""))


## Rando enemy-swap guards (g_Room_Start_1a:87-90): the Nabooru quest cave
## (rm_data_init_East_A.gml:1485 NabooruQuest_RM_NAME = _EastA_59) keeps its
## GeldA/GlzmA/LeevA (objs 62/63/72 have quest roles there); rooms without
## camera x-range (width <= one view, cam_xl_range() == 0) can't take the
## SpMaA/SpWoA edge streamers (125/128 — they spawn at the scrolled view edge).
## The SpTrC / FiRoA populate arm: SpinTrap.from_spawn (FiRoA -> FireRope.make,
## which joins Torch.FIRE_ROPE_GROUP; both z RenderLayers.GOB2), the room
## solids, the shared "enemies" tick loop, then the per-class init2 placement
## (GameObject_create.gml:44-46 + SpikeTrapC_init2.gml:29 / FireRope_init2:32).
static func build_spin_trap(s: Dictionary, oname: String, sol: PackedInt32Array,
		sw: int, sh: int) -> GameObj:
	var spn := SpinTrap.from_spawn(s, oname, int(s.get("ver", 1)))
	spn.solid = sol
	spn.solid_w = sw
	spn.solid_h = sh
	spn.add_to_group("enemies")      # shared tick loop -> tick(player)
	if spn is FireRope:
		(spn as FireRope).place_px(int(s.x), int(s.y))
	else:
		(spn as SpinTrap).place_px(int(s.x), int(s.y))
	return spn


## Rows built even when their slot is consumed: CrHoA (the seated-crystal holder,
## CrystalHolder_init2.gml:21-24) and a magic jar, which no save keeps (f.dm_jars,
## Item_update_1.gml:168-176, g_Room_Start.gml:437) but saves of older versions marked. Every
## other consumed row stays gone. `oname` = what lies there, after the randomizer.
static func spawn_survives_consumed(oname: String) -> bool:
	return oname in ["CrHoA", "ItmE0"]


## The object at the row `s_dk`: the randomizer's placed item, else the authored `oname`.
static func _placed_object(s_dk: String, oname: String, ovr: bool) -> String:
	if RandoData.active() and ovr and RandoData.spawn_item_override.has(s_dk):
		var pair: Array = RandoData.item_object_for(str(RandoData.spawn_item_override[s_dk]))
		if pair.size() == 2:
			return str(pair[0])
	return oname


## Rando enemy swap onto SpTrC/FiRoA (both in dl_RandoEnemy_OBJVER1,
## g_Create.gml:1992-1993): unlike the redirecting enemy init2s (Bagin/Blaze/...
## read `_Randomize_Enemy_Spawn<dk>_Spawn_Datakey_Randomized`),
## SpikeTrapC_init2.gml:3-25 and FireRope_init2.gml:6-29 read the extras from
## the HOST `dk_spawn` (GameObject_create_2a.gml:3). The paired row still
## supplies the palette (GameObject_create_3a.gml:6-14 redirects). So the
## adopted row takes the host's _Length/_Duration/_Angle (only data_spin_trap
## writes _Length/_Angle; data_spawn.gml:296 also writes _Duration) and the
## host's _MoveDir -- which only data_spin_trap writes; the row's `dir` from any
## other source is _Direction (data_spawn.gml:271) or a raft sign, never read.
static func spin_trap_host_extras(adopted: Dictionary, host: Dictionary) -> Dictionary:
	var out := adopted.duplicate()
	for k in ["length", "duration", "angle"]:
		if host.has(k):
			out[k] = host[k]
		else:
			out.erase(k)
	if host.has("dir") and str(host.get("obj", "")) in ["SpTrC", "FiRoA"]:
		out["dir"] = host["dir"]
	else:
		out.erase("dir")
	return out


func _rando_swap_ok(new_name: String) -> bool:
	if current_room == "_EastA_59" and new_name in ["GeldA", "GlzmA", "LeevA"]:
		return false
	if new_name in ["SpMaA", "SpWoA"]:
		var wpx := 256
		if current != null and current.has_meta("map_size_px"):
			wpx = (current.get_meta("map_size_px") as Vector2i).x
		if wpx <= 256:
			return false
	return true


## Method-1 paired-row lookup: the WHOLE-GAME dk -> spawn-row index (GM's
## dm_spawn is global; enemy init2s read the paired dk's rows from any
## room). Built lazily on the first swap that needs it; the dk composition
## mirrors data_spawn_3a / the populate hook (room + trig + 2-hex per-trig
## ordinal).
var _rando_dk_index := {}


func _rando_spawn_row(dk: String) -> Dictionary:
	if _rando_dk_index.is_empty():
		var rooms_db: Dictionary = spawn_db.get("rooms", {})
		var tiles_db: Dictionary = spawn_db.get("tiles", {})
		var room_rows := {}
		for rmn in rooms_db:
			if rooms_db[rmn].has("spawns"):          # its own, also when there are none (room_spawns)
				room_rows[rmn] = rooms_db[rmn].spawns
			else:
				var tf := str(rooms_db[rmn].get("tile", ""))
				room_rows[rmn] = tiles_db.get(tf, {}).get("spawns", [])
		for k in tiles_db:
			var rmn2 := str(tiles_db[k].get("room", ""))
			if rmn2 != "" and not room_rows.has(rmn2):
				room_rows[rmn2] = tiles_db[k].get("spawns", [])
		for rmn in room_rows:
			var trig_ord := {}
			for srow in room_rows[rmn]:
				var trig := RandoData.spawn_class(srow)
				var rdk := "%s_%s%02X" % [rmn, trig, int(trig_ord.get(trig, 0))]
				trig_ord[trig] = int(trig_ord.get(trig, 0)) + 1
				if not _rando_dk_index.has(rdk):
					_rando_dk_index[rdk] = srow
	return _rando_dk_index.get(dk, {})


## Pushable_init2: its place in the drawing order and its colours, which repaint a row of the
## room's palette (change_pal); while it stands here it may be made again.
func dress_push_block(b: Pushable, row: Dictionary) -> void:
	_area_dead.erase("%s|%d" % [b.scene_key, b.spawn_i])
	_apply_spawn_z(b, "PushA", b.ver, row)
	var pal := str(row.get("pal", "BGR4"))
	b.material = _bgr_material(pal)
	if b.material == null:
		return
	var colors: Array = Pushable.ROW_COLORS.map(func(h): return Color(h))
	Palette.repaint(b.material, colors, "WRBGYMKC")
	for l in current.get_children():
		if l.has_meta("lit_material") and int(l.get_meta("pal_pi")) == int(pal.substr(3)) - 1:
			Palette.repaint(l.get_meta("lit_material"), colors, str(l.get_meta("pal_order")))
	for l in get_tree().get_nodes_in_group("scenery"):
		if l.material != null and int(l.get_meta("pal_pi", -1)) == int(pal.substr(3)) - 1:
			Palette.repaint(l.material, colors, str(l.get_meta("pal_order")))


## Pushable_update.gml:64-84: the room under the open bottom exit that `r` touches, "" = none.
func block_exit_room(r: Rect2i) -> String:
	for e in spawn_db.get("rooms", {}).get(current_room, {}).get("exits", []):
		if exit_rect(e).intersects(r):
			var side := _exit_side(e)
			var goto_exit := str(e.goto) if e.get("goto") != null else "OW"
			var rw = RandoData.rd(str(e.get("name", "")) + "_goto_reen")
			if rw != null:
				goto_exit = str(rw)
			if not _exit_open_live(e) or side & 8 or not (side & 4) \
					or goto_exit == "OW" or goto_exit.begins_with("_OvrwA_"):
				return ""
			return _dest_room(goto_exit)
	return ""


## GM update_go_spawn_1b + GameObjectB_step death: types 0/2 keep permission 0
## for the area visit; 1/4 despawn-restore (respawn freely); 3 comes back on
## the next room entry (never recorded across rooms).
## `room` (R5 S1): the persist room for the killed node. Merged src class_b rows
## carry the SRC scene (GameObj.persist_room); "" => _room_key() (the host, the
## unswapped default) so this is a no-op on every non-scene-rando kill.
func record_kill(spawn_i: int, rtype: int, room := "") -> void:
	if rtype == 0 or rtype == 2:
		var rk := room if room != "" else _room_key()
		_area_dead["%s|%d" % [rk, spawn_i]] = true
	# GM GOB_update_data_defeated (ShadowBoss_update.gml:39-44): the Shadow's
	# death-fall writes the persistent defeated key get_defeated_dk() +
	# dk_spawn = "_File_Quest01_Defeated__PalcG_36_PRXM00" — the trigger
	# Cutscene_ShadowBoss_2 polls (Cutscene_ShadowBoss_update_1a.gml). The
	# port writes it here (the shared death bookkeeping); the room's only
	# other spawn (NPC_A) is unkillable, but guard on the row anyway.
	if current_room == "_PalcG_36":
		# the room's spawn list lives on its owner tile (PalcG_064)
		var rows: Array = spawn_db.get("tiles", {}).get("PalcG_064", {}) \
			.get("spawns", [])
		if spawn_i >= 1 and spawn_i <= rows.size() \
				and str(rows[spawn_i - 1].get("obj", "")) == "ShadowLonk01":
			SaveGame.set_quest(CutsceneShadowBoss2.defeat_key())


# R5 S1: a PRXM queue entry's persist identity. Merged rows carry pr/pi; plain
# rows fall to the host (_room_key) + the authored index "i" (zero delta).
func _prxm_pr(e: Dictionary) -> String:
	return str(e["pr"]) if e.has("pr") else _room_key()
func _prxm_pi(e: Dictionary) -> int:
	return int(e["pi"]) if e.has("pi") else int(e.get("i", 0))
func _prxm_key(e: Dictionary) -> String:
	return "%s|%d" % [_prxm_pr(e), _prxm_pi(e)]


## pointInRect.gml -> rectInRect.gml with a 1x1 point (strict overlap):
## inclusive left/top, exclusive right/bottom for integers.
static func point_in_rect(px: int, py: int, rx: int, ry: int, rw: int, rh: int) -> bool:
	return px < rx + rw and py < ry + rh and px + 1 > rx and py + 1 > ry


## update_go_spawn_1b.gml:18-28 + :79-93 (the ENTER_RM pass): the spawn
## centre (xc, yc) inside GmView grown by SPAWN_DIST1, then by the object's
## half size on the near side and its FULL size on the extent (xl - w_,
## w + w), plus SPAWN_DIST2 on every side for respawn type 1.
static func prxm_enter_ok(xc: int, yc: int, w: int, h: int, rt: int) -> bool:
	var ax := GmView.xl - SPAWN_DIST1_X - (w >> 1)
	var ay := GmView.yt - SPAWN_DIST1_Y - (h >> 1)
	var aw := GmView.w + (SPAWN_DIST1_X << 1) + w
	var ah := GmView.h + (SPAWN_DIST1_Y << 1) + h
	if rt == 1:
		ax -= SPAWN_DIST2_X
		ay -= SPAWN_DIST2_Y
		aw += SPAWN_DIST2_X << 1
		ah += SPAWN_DIST2_Y << 1
	return point_in_rect(xc, yc, ax, ay, aw, ah)


## qual_spawn_3a.gml (whole file) against GmView: no spawn when the view is
## locked on all four sides; R = view grown by the half size (+SPAWN_DIST2
## for respawn 1); the centre must be OUTSIDE R but inside R grown by
## SPAWN_DIST1; then by quadrant (1 right / 2 left, 4 below / 8 above) the
## camera must be sweeping that way (view_dir truthy = > 0.5) with that side
## unlocked, and the centre's 8-px column/row in the fringe band (inRange,
## inclusive). An x quadrant whose gate fails falls through to the y test.
static func qual_spawn_3a(sxl: int, w_: int, syt: int, h_: int, rt: int) -> bool:
	if (GmView.view_lock & 15) == 15:
		return false
	var xc := sxl + w_
	var yc := syt + h_
	var rx := GmView.xl - w_
	var ry := GmView.yt - h_
	var rw := GmView.w + (w_ << 1)
	var rh := GmView.h + (h_ << 1)
	if rt == 1:
		rx -= SPAWN_DIST2_X
		rw += SPAWN_DIST2_X << 1
		ry -= SPAWN_DIST2_Y
		rh += SPAWN_DIST2_Y << 1
	if point_in_rect(xc, yc, rx, ry, rw, rh) or not point_in_rect(xc, yc,
			rx - SPAWN_DIST1_X, ry - SPAWN_DIST1_Y,
			rw + (SPAWN_DIST1_X << 1), rh + (SPAWN_DIST1_Y << 1)):
		return false
	var quad := 0
	if xc >= rx + rw:
		quad |= 1
	elif xc <= rx:
		quad |= 2
	if yc >= ry + rh:
		quad |= 4
	elif yc <= ry:
		quad |= 8
	if quad == 0:
		return false
	var dir_x := GmView.view_dir_x > 0
	var dir_y := GmView.view_dir_y > 0
	if quad & 1:
		if dir_x and not (GmView.view_lock & 1):
			return (xc >> 3) >= ((rx + rw) >> 3) and (xc >> 3) <= ((rx + rw + SPAWN_DIST1_X) >> 3)
	elif quad & 2:
		if not dir_x and not (GmView.view_lock & 2):
			return (xc >> 3) >= ((rx - SPAWN_DIST1_X) >> 3) and (xc >> 3) <= (rx >> 3)
	if quad & 4:
		if dir_y and not (GmView.view_lock & 4):
			return (yc >> 3) >= ((ry + rh) >> 3) and (yc >> 3) <= ((ry + rh + SPAWN_DIST1_Y) >> 3)
	elif quad & 8:
		if not dir_y and not (GmView.view_lock & 8):
			return (yc >> 3) >= ((ry - SPAWN_DIST1_Y) >> 3) and (yc >> 3) <= (ry >> 3)
	return false


func _tick_prxm() -> void:
	if player == null:
		return
	# despawn sweep + killed-respawn bookkeeping (GM permission model:
	# killed 0/2 stay dead for the area; 3 returns on room re-entry only;
	# 1/4 despawn-restore: back in the queue, only the view decides)
	for key in _prxm_alive.keys():
		var rec: Array = _prxm_alive[key]
		var n = rec[1]
		if not is_instance_valid(n) or n.is_queued_for_deletion():
			var rt: int = rec[2] if rec.size() > 2 else 2
			if rt == 1 or rt == 4:
				_prxm_pending.append(rec[0])           # GOB_despawn.gml:5
			elif rt == 0 or rt == 2:
				_area_dead[_prxm_key(rec[0])] = true   # die_start belt-and-braces
			_prxm_alive.erase(key)
			continue
		if n is GameObj and (n as GameObj).dstate != GameObj.DState.NORMAL:
			continue                          # dying: let the poof finish
		# GOB_update_2b.gml:1-4 (reached from GOB_update_2/2a whenever the body
		# is not ocsHV2 -- i.e. off-screen): a GOB1 descendant (obj 23) whose
		# datakey is not "_PRIO" (every PRXM row) GOB_despawns once
		# in_despawn_dist. GOB2 rows (Blooby) have no far-despawn in GM.
		if not GameObj.GOB1_OBJS.has(str(rec[0]["s"]["obj"])) \
				or str(rec[0]["s"]["obj"]) in ["Thunderbird01", "ShadowLonk01", "Rebonack01A"]:
			continue      # Thunderbird_update* / ShadowBoss_update* never call GOB_update_2/2a, RebonackA_update.gml:73 only
						  # with the whole of him in view, and not before the seal (:16-20)
		var dims := GameObj.gm_dims(n)
		# GOB_is_out_of_bounds_y.gml: fallen out of the room, the same way out
		if int(n.yt) >= GmView.cam_yb_max() + 24 or (not stays_when_far(str(rec[0]["s"]["obj"]), n)
				and gob_far_despawn_due(int(n.xl) + (dims.x >> 1), int(n.yt) + (dims.y >> 1), dims.x, dims.y, view_xl_og)):
			# GOB_despawn.gml: dk_spawn_Spawn_Permission = 1 -> eligible again
			if _soak_log_despawn:
				print("SOAK_DESPAWN %s x=%d pc_x=%d view_xl_og=%d view=%d..%d" % [
					str(rec[0]["s"]["obj"]), int(n.xl) + (dims.x >> 1), player.xl + 8,
					view_xl_og, GmView.xl, GmView.xr()])
			_prxm_pending.append(rec[0])      # walked away ALIVE
			_prxm_alive.erase(key)
			n.queue_free()
	# ---- stream-in (GM update_go_spawn_1b, end of update_GameObjectMgr :71) ----
	# Against GmView = this frame's clamped/pinned GM view (update_view_1 ran
	# before the pump), its view_dir_x/y and view_lock.
	_prxm_stream_in(false)


## go_spawn_enter_room.gml: its go_spawn_priorities rows (:8) are placed by
## _populate_spawns; then the entry _PRXM pass (:9) and the :10 draw
## `mod_SAFE_ENCOUNTER_ENEMIES && irandom(1)`. A hit does nothing more: every
## encounter room's mask holds ENC_FARY, so :12-16 exits.
func _go_spawn_enter_room() -> void:
	_room_spawn_wait -= 1
	if _room_spawn_wait > 0:
		return
	_room_spawn_due = false
	for n in _unspawned:
		if is_instance_valid(n):
			n.visible = true
	_unspawned.clear()
	_prxm_stream_in(true)
	GameObj.pc_unplaced = false
	GmEngineRng.irandom(1)


## The objects made with the room do not exist yet in GM: the picture that ends the black screen
## and the one after it show the bare room.
func _hide_unspawned() -> void:
	_unspawned.clear()
	for n in get_tree().get_nodes_in_group("spawned"):
		if (n.has_meta("dbg_spawn") or n is RestoreFairy) and n.visible \
				and not n.is_queued_for_deletion():
			n.visible = false
			_unspawned.append(n)


## update_go_spawn_1b.gml; `entry_frame` = its argument0 (_ENTER_RM_SPAWN).
func _prxm_stream_in(entry_frame: bool) -> void:
	if _prxm_pending.is_empty():
		return
	# update_go_spawn_1b.gml:9-12: the whole pass exits while every dl_gob1
	# slot is live (available_update_idx_gob(32) == -1)
	if GameObj.available_update_idx_gob(GameObj.UPDATE_COUNT) == -1:
		return
	for entry in _prxm_pending.duplicate():
		var s: Dictionary = entry["s"]
		# GM spawns AT THE AUTHORED SPOT; only the TIMING gates differ:
		#  - room entry (update_go_spawn_1b arg 1, go_spawn_enter_room.gml:9):
		#    centre inside the view grown by SPAWN_DIST1 + the object's half
		#    size (+SPAWN_DIST2 for respawn 1) -> spawn IMMEDIATELY.
		#  - steady state (qual_spawn_3a): centre in the SPAWN_DIST1 fringe
		#    just outside the half-size-grown view, on the side the camera is
		#    sweeping toward and not view-locked -> it walks in from off-screen.
		# Grid dims (g_Room_Start_1a.gml:21-27): w/h = dm_go_prop _Width/_Height
		# (default 16), w_ = w >> 1, xc = xl + w_ (post-swap object).
		var rt := int(CombatData.obj(str(s.obj), int(s.ver)).get("respawn", 2))
		var gsz := RandoData.go_prop_size(str(s.obj))
		var ok: bool
		if entry_frame:
			ok = prxm_enter_ok(int(s.x) + (gsz.x >> 1), int(s.y) + (gsz.y >> 1),
				gsz.x, gsz.y, rt)
		else:
			ok = qual_spawn_3a(int(s.x), gsz.x >> 1, int(s.y), gsz.y >> 1, rt)
		if not ok:
			continue
		if Svc.save.is_consumed(_prxm_pr(entry), _prxm_pi(entry)):
			_prxm_pending.erase(entry)
			continue
		if _area_dead.has(_prxm_key(entry)):
			_prxm_pending.erase(entry)        # killed this area visit
			continue
		# update_go_spawn_1b.gml:89-96: a create that returns -4 (GOB1 pool
		# filled earlier in this pass) leaves _Spawn_Permission set -> the
		# row stays queued for a later pass.
		if GameObj.GOB1_OBJS.has(str(s.obj)) \
				and GameObj.available_update_idx_gob(GameObj.UPDATE_COUNT) == -1:
			continue
		var oname := str(s.obj)
		var node: Node2D = null
		if PRXM_STREAM_BOSSES.has(oname):
			# boss dispatch + the populate tail (palette row, set_combat, GM
			# slot, depth) -- _make_regular_enemy does these for enemies
			node = _make_stream_boss(oname, s)
			if node is GameObj:
				var spal := str(s.get("pal", ""))
				if spal in ["ORG", "RED", "BLU", "PUR"] and (node as GameObj).pal_override == "":
					(node as GameObj).pal_override = spal
				(node as GameObj).set_combat(oname, int(s.ver))
			if not GameObj.gm_slot_register(node, oname):
				node.free()                   # create -> -4: the row stays queued
				continue
			_apply_spawn_z(node, oname, int(s.ver), s, str(entry.get("dk", "")))
		else:
			node = _make_regular_enemy(oname, int(s.ver), int(s.x), int(s.y), s,
				str(entry.get("dk", "")))
		if node == null:
			_prxm_pending.erase(entry)        # unknown object: drop the entry
			continue
		if node is GameObj:
			(node as GameObj).spawn_idx = _prxm_pi(entry)      # area kill-memory key
			if entry.has("pr"):
				(node as GameObj).persist_room = str(entry["pr"])   # R5 S1 merged-row persist room
		if _soak_log_despawn or _soak_killboss_frame >= 0:
			print("SOAK_STREAM %s x=%d pc_x=%d view=%d..%d" % [oname, int(s.x),
				player.xl + 8, GmView.xl, GmView.xr()])
		# DEV TOOL (debug-menu INS alignment): authored spawn row (metadata only)
		node.set_meta("dbg_spawn", {"i": int(entry["i"]), "obj": str(s.obj),
			"ver": int(s.ver), "x": int(s.x), "y": int(s.y)})
		node.add_to_group("spawned")
		add_child(node)
		_prxm_alive[_prxm_key(entry)] = [entry, node,
			(node as GameObj).respawn_type if node is GameObj else 2]
		_prxm_pending.erase(entry)


## The boss dispatch for the PRXM_STREAM_BOSSES objects, shared by the
## room-entry populate (PRIO rows, e.g. Rebonack PalcC_012) and the PRXM
## stream-in (_tick_prxm). Untouched copies of the former inline branches.
func _make_stream_boss(oname: String, s: Dictionary) -> Node2D:
	if oname == "Thunderbird01":
		var tb := BossThunderbird.new()
		tb.arena_w = player.solid_w << 3
		tb.solid_w = player.solid_w
		tb.solid_h = player.solid_h
		tb.solid = player.solid                 # director arena scan
		tb.add_to_group("enemies")
		tb.add_to_group("boss")
		# RAW data anchor (W3 audit): Boss_init_2b is X-only -- Y = raw data
		# (Thunderbird_init2.gml:8-9); the boss re-anchors X to arena_x±272
		# off-view at _ready and flies in. The old -40 floated him.
		tb.place_px(int(s.x), int(s.y))
		tb.director.arena_x = int(s.get("arena_x", -1))   # _Arena_x180 (Boss_init_2.gml:6-8)
		return tb
	if oname == "Rebonack01A":
		var boss3 := BossRebonack.new()
		boss3.solid = player.solid
		boss3.solid_w = player.solid_w
		boss3.solid_h = player.solid_h
		boss3.add_to_group("enemies")
		boss3.add_to_group("boss")
		# RAW anchor (W3 audit): the GM -2 lives in boss_rebonack.anchor_spawn
		# (RebonackA_init2.gml:95); the old -16 floated him 14px.
		boss3.ver = int(s.get("ver", 1))        # PalcF_024 ver 2 (GameObject_create ver; RebonackA hspd_MAX)
		boss3.place_px(int(s.x), int(s.y))
		boss3.director.arena_x = int(s.get("arena_x", -1))
		return boss3
	if oname == "ShadowLonk01":
		# obj 35: the Dark-Link mirror duel (PalcG_064), streamed from its PRXM
		# row. The SB1 cutscene (room-keyed, created before the spawn loop) is
		# bound here when the row qualifies -- GM binds through `with
		# (BOSS_OBJ)` at whatever frame the instance exists.
		var slb := BossShadowLonk.new()
		slb.solid = player.solid
		slb.solid_w = player.solid_w
		slb.solid_h = player.solid_h
		slb.add_to_group("enemies")
		slb.add_to_group("boss")
		# GameObject_create.gml:46 x = spawn_xl + sprite_index_xoff: placement
		# sprite 539 (GameObjectData_Create.gml:863), origin 16,16; the body
		# here is 16 wide -> its left edge is 8 right of the row's x
		slb.place_px(int(s.x) + 16 - (BossShadowLonk.WW >> 1), int(s.y))
		slb.director.arena_x = int(s.get("arena_x", -1))
		# SB1 pre-fight hold (GM sub_state 0: inert + unseen until the leap)
		for c in get_tree().get_nodes_in_group("cutscenes"):
			if c is CutsceneShadowBoss1 and not c.interlock_dead:
				(c as CutsceneShadowBoss1).boss = slb
				slb.cutscene_wait = true
				slb.visible = false
		return slb
	push_error("_make_stream_boss: %s is not a PRXM stream boss" % oname)
	return null


## Faithful per-enemy AI dispatch (enemies.json "ai" tag, from the GM
## <Enemy>_update state machines). Returns null for tags not yet ported --
## the caller falls back to the generic walk/float/hop archetype.
func _make_ai_enemy(oname: String, e: Dictionary, ver: int) -> GameObj:
	# Phase C -- roster enemies that were falling to the generic float/walk/hop
	# stand-ins now route to their real AI (PORT_GAP_AUDIT §1b).
	match oname:
		"Aneru01":
			return EnemyWalker.make_octorok(e, ver)      # Aneru_update == Octorok
		"Blaze01":
			return EnemyBlaze.make(e, ver)               # floor flame / hopper / sized
		"Moa_B":
			return EnemyFieryMoa.make(e, ver)            # FieryMoa strafer
		"Boggnipp01":
			return EnemyBoggnipp.make(e, ver)            # flying charge-hopper
		"BoBoA":
			return EnemyBossBot.make(e, ver)             # brute -> 5-Bot burst
		"Snaraa":
			return EnemySnaraa.make(e, ver)              # floor lunge snake
	match str(e.get("ai", "")):
		"megmat":
			return EnemyGround.make(EnemyGround.Kind.MEGMAT, e, ver)
		"lowder":
			return EnemyGround.make(EnemyGround.Kind.LOWDER, e, ver)
		"wosu":
			return EnemyGround.make(EnemyGround.Kind.WOSU, e, ver)
		"wheep":
			return EnemyGround.make(EnemyGround.Kind.WHEEP, e, ver)
		"tektite":
			return EnemyJumper.make(EnemyJumper.Kind.TEKTITE, e, ver)
		"stalfos":
			return EnemyJumper.make(EnemyJumper.Kind.STALFOS, e, ver)
		"stallakk":
			# Stallakk_update: floor pacer w/ thrust FSM (NOT the hopping Stalfos)
			return EnemyGround.make(EnemyGround.Kind.STALLAKK, e, ver)
		"fokka":
			# FokuA (Fokkeru) shares the tag; split by its flame projectile
			if str(e.get("projectile", "")) == "flame2v1":
				return EnemyJumper.make(EnemyJumper.Kind.FOKKERU, e, ver)
			return EnemyJumper.make(EnemyJumper.Kind.FOKKA, e, ver)
		"ache":
			return EnemyAmbush.make(EnemyAmbush.Kind.ACHE, e, ver)
		"deeler":
			return EnemyAmbush.make(EnemyAmbush.Kind.DEELER, e, ver)
		"boon":
			return EnemyAmbush.make(EnemyAmbush.Kind.BOON, e, ver)
		"ra":
			return EnemyAmbush.make(EnemyAmbush.Kind.RA, e, ver)
		"atta":
			return EnemyEmplace.make(EnemyEmplace.Kind.ATTA, e, ver)
		"bagin":
			return EnemyEmplace.make(EnemyEmplace.Kind.BAGIN, e, ver)
		"geldarm":
			return EnemyEmplace.make(EnemyEmplace.Kind.GELDARM, e, ver)
		"leever":
			return EnemyEmplace.make(EnemyEmplace.Kind.LEEVER, e, ver)
		"zora":
			return EnemyEmplace.make(EnemyEmplace.Kind.ZORA, e, ver)
		"magnot":
			return EnemyEmplace.make(EnemyEmplace.Kind.MAGNOT, e, ver)
		"aruroda":
			return EnemyEmplace.make(EnemyEmplace.Kind.ARURODA, e, ver)
		"gellzem":
			return EnemyEmplace.make(EnemyEmplace.Kind.GELLZEM, e, ver)
		"goriya":
			return EnemyWalker.make_thrower(e, ver, "goriya")
		"daira":
			return EnemyWalker.make_thrower(e, ver, "daira")
		"guma":
			return EnemyCaster.make(EnemyCaster.Kind.GUMA, e, ver)
		"doomknocker":
			return EnemyCaster.make(EnemyCaster.Kind.DOOMKNOCKER, e, ver)
		"caster":
			# WizaA = SoundWave wizzrobe; MagoA = ground-flame mage
			if str(e.get("projectile", "")) == "soundwave":
				return EnemyCaster.make(EnemyCaster.Kind.WIZARD, e, ver)
			return EnemyCaster.make(EnemyCaster.Kind.MAGO, e, ver)
	return null


## Fire an enemy projectile through the shared 32-slot GOC pool (GM
## avail_uidx_goc + GOC1_create). Returns the shot or null when the pool is
## full. `owner` powers the boomerang catch-back / reflected-SoundWave hit.
func spawn_enemy_shot(pkind: String, x: int, y: int, dir: int, owner: Node = null) -> Projectile:
	if player == null or current == null:
		return null
	if not Projectile.pool_free(get_tree()):
		return null
	var size: Vector2i = current.get_meta("map_size_px", Vector2i(512, 512))
	var pr := Projectile.make(pkind, x, y, dir, size.x)
	pr.owner_go = owner
	pr.solid = player.solid
	pr.solid_w = player.solid_w
	pr.solid_h = player.solid_h
	pr.z_index = RenderLayers.HOSTILE_PROJ   # Projectile_init.gml:5-6 depth -34
	pr.add_to_group("enemies")
	pr.add_to_group("goc")
	pr.add_to_group("spawned")
	add_child(pr)
	return pr


## GM spawn anchor (GameObject_create): the data (x, y) ARE the instance
## top-left. GM stashes spawn_xl/spawn_yt = the args, then set_xy(spawn_xl +
## sprite_xoff, spawn_yt + sprite_yoff) with xl = x - sprite_xoff -- the
## placement-sprite origin round-trips and CANCELS, so xl = data x, yt = data y
## exactly. (An earlier centre-anchor reading shifted every data spawn 8px
## left/up; DthMt's tooth/notch floors exposed it -- octoroks are authored to
## sit exactly in the notches: spawn 256,176 = the notch cell pair at
## x 256-271 with its floor at 192 = yt + 16.)
func _place_spawn(e: GameObj, sx: int, sy: int) -> void:
	e.place_px(sx, sy)


## Spawner_NPC emit: a wandering townsperson (obj 138 NPC_2). GM rolls VER 1-4
## which picks the sprite (Jack/Zoey/Barb/Jill), the PI_MOB palette (PUR/RED/RED/
## PUR), the walk speed (hspd 16/12/8/12), and the deterministic gossip key
## "02_0X_" (X = VER-1). The townsperson is a ONE-WAY CROSSER (setup_cross): it
## walks the whole street in the spawn direction and despawns 352px past the far
## view edge -- it never paces. Its lines are the real townsfolk gossip
## (02_00_-02_07_, restored to dialogue.json in Wave 1b), not Halloween.
const TOWNSFOLK_SPRITE := ["Jack", "Zoey", "Barb", "Jill"]   # Spawner_NPC VER 1-4
const TOWNSFOLK_PAL := ["PUR", "RED", "RED", "PUR"]          # PI_MOB per VER
const BULBLIN_SPRITE := ["Geru", "Goriya", "Daira", "Moblin"]
const BULBLIN_PAL := ["BLU", "RED", "RED", "BLU"]

## `vr` = the spawner's _VER = (rand()&3)+1, rolled ONCE in
## Spawner_NPC_update.gml:15 (it also picks the walk dir, :16-20).
func spawn_townsperson(sx: int, sy: int, dir: int, vr: int) -> void:
	if player == null or scenes.is_empty():
		return
	assert(vr >= 1 and vr <= 4, "spawn_townsperson: _VER is (rand()&3)+1")
	# gossip key: "02_0" + hex((VER-1) + (special-town ? 4 : 0)) + "_"
	# (Spawner_NPC_update:157-169). The special towns (Nabooru/Darunia/New+Old
	# Kasuto) speak 02_04_-02_07_ (:166, by g.town_name).
	var special := current_town in ["_Nabooru", "_Darunia", "_New_Kasuto", "_Old_Kasuto"]
	var bulblin := current_town == "_Bulblin"
	var key := "02_%d%d_" % [4 if bulblin else 0, (vr - 1) + (4 if special else 0)]
	var sprite: String = (BULBLIN_SPRITE if bulblin else TOWNSFOLK_SPRITE)[vr - 1]
	# HALLOWEEN costume: _use_costume = Halloween1_enabled && !irandom(3) = 25%
	# (Spawner_NPC_update.gml:44); irandom(1) picks NPC vs Enemy sheet (:59-68)
	if Halloween.enabled and GmEngineRng.irandom(3) == 0 and not bulblin:
		sprite = ("Castlevania2NPC0%d" % vr) if GmEngineRng.irandom(1) == 1 \
			else ("Castlevania2Enemy0%d" % vr)
	var npc := NPC.make("NPC_2", scenes[idx], -1, key, sprite, vr)
	npc.apply_mob_palette((BULBLIN_PAL if bulblin else TOWNSFOLK_PAL)[vr - 1])
	npc.solid = player.solid
	npc.solid_w = player.solid_w
	npc.solid_h = player.solid_h
	npc.setup_cross(vr, dir)                             # frozen dir + per-VER speed
	npc.z_index = NPC_Z
	npc.add_to_group("enemies")        # shared tick loop
	npc.add_to_group("townsfolk")      # SpNPA population cap
	npc.add_to_group("spawned")
	npc.place_px(sx, sy)
	GameObj.gm_slot_register(npc, "NPC_2")   # GOB2 -> dl_gob2 (GameObject_create.gml:101-116)
	add_child(npc)


## g_Room_Start_2.gml:19, :116-117: the spawn place of the exit Link came in by, taken from the
## scene `src`; an exit it does not have reads 0.
func _entry_spot(src: String) -> Dictionary:
	var e := _exit_enter if not _exit_enter.is_empty() else _find_exit(current_room, "")
	for x in spawn_db.get("rooms", {}).get(src, {}).get("exits", []):
		if int(x.get("num", -1)) == int(e.get("num", 0)):
			return {"x": int(x.get("spawn_x", 0)) << 3, "y": int(x.get("spawn_y", 0)) << 3,
				"side": _exit_side(e)}
	return {"x": 0, "y": 0, "side": _exit_side(e)}


## Myu_init2.gml:38-61: a Myu the randomizer put over a liquid is gone at once, it is too
## short to be seen there. The first floor below its middle counts.
func _myu_drowns(x: int, y: int) -> bool:
	var half := RandoData.go_prop_size("Myu_A") / 2
	var clm := (x + half.x) >> 3
	var row := (y + half.y) >> 3
	if clm < 0 or row < 0 or clm >= player.solid_w or row >= player.solid_h:
		return false
	row = TileWorld.find_row_solid(player.solid, player.solid_w, player.solid_h, 1,
		clm, row, 1, 0, row) - 1
	var i := row * player.solid_w + clm
	return i >= 0 and i < player.liquid.size() and player.liquid[i] != 0


## p_Room_Start.gml:44-67: with randomized colours one entry in 16 of a room without a second
## page and with one of these skies (C_VLT2, C_BLU2, C_BLU4, C_PUR3) is at night.
static func rando_sky(sky: String) -> bool:
	return RandoData.palette_state() != 0 \
		and GmView.view_y_page_min == GmView.view_y_page_max \
		and sky.to_upper() in ["#5C94FC", "#3CBCFC", "#0000A8", "#8000F0"] \
		and GmEngineRng.irandom(15) == 0


## Build a regular (non-boss) enemy configured + grouped, or null. Reused by
## _populate_spawns and by Spawner emitters. Caller adds it to the tree.
## `s` = the spawn-db row when available (extras/pal consumers; {} for emitters),
## `s_dk` its datakey.
func _make_regular_enemy(oname: String, ver: int, x: int, y: int, s: Dictionary = {},
		s_dk := "") -> GameObj:
	var e: GameObj = null
	if oname == "Bot_A":
		var b := EnemyBot.new()
		b.set_version(ver)
		e = b
	elif oname == "Myu_A":
		# Myu_update == Bot_update (walk-only wanderer), NOT a Geru approach-walker
		if s.get("swapped", false) and _myu_drowns(x, y):
			return null
		var my := EnemyBot.new()
		my.set_myu()
		e = my
	elif oname == "Bago01":
		e = EnemyBago.make(ver)
	elif oname == "Blooby":
		var msz: Vector2i = current.get_meta("map_size_px", Vector2i(512, 512)) \
			if current != null else Vector2i(512, 512)
		e = EnemyBumper.make(ver, s, msz.x, msz.y)     # pogo bumper (extras-driven)
	elif oname in ["Octorok01", "GeruA", "MoblA", "MoblB", "IrKnA"]:
		e = EnemyWalker.make(oname, ver)
	elif oname == "GeruB":
		e = EnemyRockGeru.make(ver)          # GeruB == RockGeru (wall-hiding thrower)
	elif oname == "BubbA":
		# obj 55: the ver-bit-flag bubble (FAST/GIANT/DORMANT/CLING + ricochet)
		e = EnemyBubble.make(ver, int(s.get("dir", 0)), str(s.get("pal", "")))
	elif oname in ["Moa_A", "GiruA", "MobyA", "Mau_A"]:
		e = EnemyFloat.make(oname, ver)
	elif enemy_db.has(oname):
		var d := _with_row_data(_enemy_def(oname, ver), s)
		e = _make_ai_enemy(oname, d, ver)      # faithful GML AI when ported
		if e == null:
			e = EnemyFloat.make_generic(d)
	if e == null:
		return null
	e.solid = player.solid
	e.solid_w = player.solid_w
	e.solid_h = player.solid_h
	e.drop_class = CombatData.drop_class(oname, ver)
	# per-spawn "_PI" palette (data_spawn -> _pal_idx): beats the data-table
	# palette, loses to a family-ctor override (GM init2 order)
	var sp := str(s.get("pal", ""))
	if sp in ["ORG", "RED", "BLU", "PUR"] and e.pal_override == "":
		e.pal_override = sp
	e.set_combat(oname, ver)                    # BodyHB + react masks (spawner-emitted)
	if s.has("variant"):
		EnemyVariant.apply(e, str(s.variant))
	if e is EnemySnaraa and sp.begins_with("BGR"):   # GameObject_create_3a.gml: the row's _PIBGR1
		(e as EnemySnaraa).wear_bgr(_bgr_material(sp))
	# per-spawn "_Direction" (e.g. the PalcA_042 WosuA): overrides the default
	# facing (GM init2 reads it AFTER dir-to-pc — Wosu_init2:16-19)
	if s.has("dir") and e.get("facing") != null:
		var dv := int(s.dir)
		if dv != 0:
			e.set("facing", 1 if dv > 0 else -1)
			if e.get("dir_overridden") != null:
				e.set("dir_overridden", true)   # survives the first-tick dir-to-pc
	# GameObject_create.gml:84-90: a GOB1 with no free dl_gob1 slot never
	# lives (state 0, -4) -- spawner / PRXM / dripper callers see null.
	if not GameObj.gm_slot_register(e, oname):
		e.free()
		return null
	e.add_to_group("enemies")
	_apply_spawn_z(e, oname, ver, s, s_dk)   # GM depth path, else the factory z
	_place_spawn(e, x, y)
	e.take_create_dir(player)
	if e is EnemyAmbush:
		e.ra_init2(player)
	elif e is EnemyWalker:
		e.go_create(player)
	return e


## per-version stat rows (GM data_go_prop2 o_name+"02"/"03" deltas,
## extract_enemies.py "ver_stats") overlay the base def
func _enemy_def(oname: String, ver: int) -> Dictionary:
	var d: Dictionary = enemy_db[oname]
	if ver == 1:
		return d
	return d.merged(d.get("ver_stats", {}).get(str(ver), {}), true)


## The row's _Data values an init2 reads by name: Blaze _Size, FieryMoa _Reset_y,
## Snaraa _AgroDistance, Deeler _Distance.
static func _with_row_data(d: Dictionary, s: Dictionary) -> Dictionary:
	var row := {}
	if s.has("agro_distance"):
		row["agro_distance"] = int(s.agro_distance)
	if s.has("distance"):                       # Deeler_init2.gml:12-29
		row["distance"] = int(s.distance)
	var extras = s.get("extras")
	for x in extras if extras is Array else []:
		for k in ["_Size", "_Reset_y"]:
			if str(x).begins_with(k):
				row[k.trim_prefix("_").to_lower()] = str(x).trim_prefix(k).hex_to_int()
	return d if row.is_empty() else d.merged(row, true)


## The GO_depth_init(-248) flyers, each verified in its own init2 (last depth
## call wins): Ache_init2.gml:11, Bago_init2.gml:17, Boon_init2.gml:3,
## FieryMoa_init2.gml:2 (Moa_B), Girubokku_init2.gml:4 (GiruA), Mau_init2.gml:3,
## Moa_init2.gml:10 (Moa_A), Moby_init2.gml:4, Ra_init2.gml:1 (Ra__A).
## Stalfoon_init2.gml:1 (StfnA) also qualifies but StfnA has no port class.
const FLYER_OBJS := ["Ache01", "Bago01", "Boon01", "Moa_B", "GiruA", "Mau_A",
	"Moa_A", "MobyA", "Ra__A"]


static func is_flyer(oname: String, ver: int) -> bool:
	if oname == "Moa_A" and ver == 3:
		return false     # Moa_init2.gml:27-31: ver 3 ends on GO_depth_init(DEPTH1 = 275)
	return oname in FLYER_OBJS


const NO_GM_DEPTH := 1 << 30
## The other townspeople, depth -17 (NPC_init2.gml:36-39): before the things at -16, behind
## the enemies. Nothing else lies between those two but the drip spawner (-24).
const NPC_Z := RenderLayers.GOB2 + 1

## The GM draw depth an object ends GameObject_create with, when it is not the
## GameObjectB_init default: the row `_Depth` (data_spawn.gml:222-228 ->
## dm_spawn dk+"_Depth", applied at GameObject_create.gml:132-135 after init2),
## else the init2 GO_depth_init value:
##   Bagin01 129 (Bagin_init2.gml:6), Boggnipp01 128 (Boggnipp_init2.gml:6),
##   LeevA 259 (Leever_init2.gml:4), GeruB ver 1 227 / ver 2 259
##   (RockGeru_init2.gml:19-27), Blaze01 ver 6 177 (Blaze_init2.gml:26-68),
##   GeldA / GlzmA (Geldarm_init2.gml:1-22, Gellzem_init2 calls it).
## NO_GM_DEPTH = the object keeps its factory / default layer.
func gm_depth_for(oname: String, ver: int, s: Dictionary = {}, s_dk := "") -> int:
	if s.has("depth"):
		return int(s.depth)
	match oname:
		"Bagin01":
			return 129
		"BlckB":
			return 127
		"PushableRefresher":
			return 128
		"Boggnipp01":
			return 128
		"ItmA7":                      # Item_udp.gml, where the game's data put it
			if str(s.get("rando_item_id", "")) == "":
				return 241
		"NPC_1":                      # NPC_init2.gml:297-304, one time in eight behind the wall
			if str(s.get("dialogue", "")) == "01_01_" and GmEngineRng.irandom(7) == 0:
				return 275
		"NPC_0":                      # a sign, NPC_init2.gml:32-35
			if ver == 2:
				return 143
		"NPC_4", "NPC_5", "NPC_B", "NPC_D", "Zelda":       # NPC_init1.gml:8
			return RenderLayers.GM_GOB2
		"Moa_A":                      # Moa_init2.gml:27-31
			if ver == 3:
				return 275
		"LeevA":
			return 259
		"GeruB":
			if ver == 1:
				return 227
			if ver == 2:
				return 259
		"Blaze01":
			if ver == 6:
				return 177
		"GeldA", "GlzmA":
			return geldarm_depth(s_dk)
	return NO_GM_DEPTH


## Geldarm_init2.gml:1-22: 177 when the spawn was rando-redirected
## (`_Randomize_Enemy_Spawn<dk>_Spawn_Datakey_Randomized` set), else 241; in a
## dungeon (g.dungeon_num) the LAST dl_TILE_DEPTH_NAMES slot (FG08 back to
## BG01, g_Create.gml:777-793 order) whose tile-file layer name contains
## "PILLAR" overrides it with that slot's depth - 1 (behind the pillar art).
func geldarm_depth(s_dk: String) -> int:
	var d := 241
	if s_dk != "" and RandoData.rd("_Randomize_Enemy_Spawn" + s_dk
			+ "_Spawn_Datakey_Randomized", null) != null:
		d = 177
	if Player.current_dungeon != 0 and current != null:
		var order := ["BG01", "BG02", "BG03", "BG04", "BG05", "BG06", "BG07", "BG08",
			"FG01", "FG02", "FG03", "FG04", "FG05", "FG06", "FG07", "FG08"]
		for i in range(order.size() - 1, -1, -1):
			var tag: String = order[i]
			for c in current.get_children():
				if not (c is CanvasItem) or not c.has_meta("pal_pi"):
					continue
				var nm := str(c.name)
				var pos := nm.find("BG0")
				if pos < 0:
					pos = nm.find("FG0")
				if pos >= 0 and nm.substr(pos, 4) == tag and nm.find("PILLAR") >= 0:
					return int(SpikeTrapD.TILE_DEPTH_NAME[tag]) - 1
	return d


## GO_depth_init(-248) z for the CURRENT scene (RenderLayers.flyer_z): over the
## scene's BG + FG1..FG6 layers, under FG7/FG8.
func _flyer_z() -> int:
	return RenderLayers.flyer_z(SpikeTrapD.z_for_gm_depth(current, RenderLayers.GM_FLYER,
		RenderLayers.FLYER_FLOOR))


## Spawn-time draw layer (PORT_CONTRACT §5): a factory-set z is authoritative;
## only a node still at the Node2D default (RenderLayers.UNSET — no factory in
## the populate loop or _make_regular_enemy assigns 0) takes the default GOB
## layer (GameObjectB_init.gml:9-12, depth -26). Flyers take the per-scene
## GO_depth_init(-248) layer, overriding their factory's scene-blind default.
## z of a GM depth against this scene's tile ladder (RenderLayers.NO_Z: none).
func gm_depth_z(depth: int) -> int:
	# fallback -1: no tile ladder known -> nothing is deeper (behind all)
	return RenderLayers.z_for_gm_depth(depth, SpikeTrapD.z_for_gm_depth(current, depth, -1))


func _apply_spawn_z(node: Node2D, oname: String, ver: int, s: Dictionary = {},
		s_dk := "") -> void:
	if node is GameObj and player != null and (node as GameObj).break_tiles.is_empty():
		(node as GameObj).break_tiles = player.break_tiles
	# One GM-depth path (R-B F8): the row `_Depth` (applied by GameObject_create
	# .gml:132-135 AFTER scr_init2, so it beats the init2 value) else the
	# object's init2 GO_depth_init, mapped through RenderLayers against this
	# scene's tile ladder. In-band depths without a table z fall through.
	var gd := gm_depth_for(oname, ver, s, s_dk)
	if gd != NO_GM_DEPTH:
		var z := gm_depth_z(gd)
		if z != RenderLayers.NO_Z:
			node.z_index = z
			return
	if is_flyer(oname, ver):
		node.z_index = _flyer_z()
	elif oname.begins_with("NPC_"):
		node.z_index = NPC_Z
	elif node.z_index == RenderLayers.UNSET:
		node.z_index = RenderLayers.GOB


# =====================================================================
# R5 S1 scene-rando: the swapped-room spawn MERGE (g_Room_Start_1.gml:26-165
# whole-file + 1a/1b/1c/1d). When a room is swapped, GM does NOT simply use the
# src room's spawns: it MERGES host + src per the ELSE branch. These are STATIC
# PURE functions (probe-pinnable, no scene-tree deps); the populate loop wires
# their output through the SAME downstream dispatch the normal path uses.
#
# Merged-row schema (each = a source spawn dict duplicated, plus):
#   _pr  : String  persist room  (src for pass-1 class_b, host for pass-2/items)
#   _pi  : int     persist ordinal = 1-based index in _pr's full authored list
#                  (the spawn_i equivalent; drives is_consumed/_dead_key/record_kill)
#   _ovr : bool    rando item/enemy overrides allowed (host rows only; 1a:37)
#   _sdk : String  spawn datakey (pr + trigger + 2-hex per-trigger ordinal) —
#                  the item/enemy override lookup key; AUTHORED per source scene,
#                  never a merged-list position (S1-CODE-ADDENDUM D)
# =====================================================================

## g_Create dm_ITEM registrations (35 item-type objects; ids 152-194 with gaps —
## the ItmK0-5/ItmKA/ItmD8 leaves are NOT registered). Item spawn rows are
## detected by this exact set to match extract_scene_rando's item-ordinal count
## (data_spawn:151-154 increments only on a dm_ITEM obj).
const SCENE_ITEM_IDS := [152, 153, 154, 155, 156, 157, 158, 159, 160, 161, 162,
	163, 164, 165, 166, 167, 174, 175, 176, 177, 179, 181, 182, 183, 184, 185,
	186, 187, 188, 189, 190, 191, 192, 193, 194]


## g_Room_Start_1b / 1d classification of a spawn object id:
##   1 = class_b (1b: NOT ancestor Item/Torch AND a kept hazard/spawner) -> emit
##       AS-IS at the src position; 2 = class_d (1d: Enemy/Spawner/FiRoA/SpikeTrap)
##       -> a position DONOR; 0 = neither (items/torches/misc) -> dropped.
## class_b WINS when an id is in both (GM 1c:17-21 if/elif). The sets are the
## ancestry-resolved id lists from scene_rando.json (extractor replay).
static func scene_class(id: int, class_b: Array, class_d: Array) -> int:
	if id in class_b:
		return 1
	if id in class_d:
		return 2
	return 0


## Annotate a room's authored spawn rows with `_ai` (1-based index over ALL rows
## = the spawn_i / persist ordinal) and `_sdk` (the GM spawn datakey: room +
## trigger + 2-hex 0-based per-trigger ordinal, get_spawn_datakey.gml). Pure.
static func scene_annotate(rows: Array, room: String) -> Array:
	var out: Array = []
	var to := {}
	var ai := 0
	for r in rows:
		ai += 1
		var trig := RandoData.spawn_class(r)
		var ord0 := int(to.get(trig, 0))
		to[trig] = ord0 + 1
		var a: Dictionary = (r as Dictionary).duplicate()
		a["_ai"] = ai
		a["_sdk"] = "%s_%s%02X" % [room, trig, ord0]
		out.append(a)
	return out


static func _rows_of_trig(ann_rows: Array, trig: String) -> Array:
	var o: Array = []
	for r in ann_rows:
		if str((r as Dictionary).get("trigger", "PRIO")) == trig:
			o.append(r)
	return o


## g_Room_Start_1c for one spawn type (host_t/src_t = ANNOTATED rows of that
## trigger). Pass 1 over SRC rows (1c:12-25): class_b -> emit AS-IS (src identity,
## ovr=false, 1a with _SCENE_IS_RANDOMIZED=1); class_d -> donate position.
## Pass 2 over HOST rows (1c:28-95), i<min(host_count, avail): host class_d row
## emits HOST identity at avail[i]'s src x/y (ovr=true); a non-class_d host row
## is skipped BUT still consumes the avail index (GM pairs by index). Pure.
static func scene_merge_type(host_t: Array, src_t: Array, host_room: String,
		src_room: String, class_b: Array, class_d: Array) -> Array:
	var out: Array = []
	var avail: Array = []
	for r in src_t:                                   # pass 1 (1c:13-24)
		var c := scene_class(int((r as Dictionary).get("id", -1)), class_b, class_d)
		if c == 1:
			var row: Dictionary = (r as Dictionary).duplicate()
			row["_pr"] = src_room
			row["_pi"] = int(row["_ai"])
			row["_ovr"] = false
			row["_sdk"] = str(row["_sdk"])
			out.append(row)
		elif c == 2:
			avail.append(r)
	var n: int = mini(host_t.size(), avail.size())    # pass 2 (1c:28-35)
	for i in n:
		var hr: Dictionary = host_t[i]
		# pass 2 tests class_d membership DIRECTLY (1c:35), NOT class_b priority —
		# a host SpikeTrap (both b and d) DONATES-into here.
		if int(hr.get("id", -1)) in class_d:
			var don: Dictionary = avail[i]
			var row: Dictionary = hr.duplicate()      # HOST identity
			row["x"] = int(don.get("x", 0))           # SRC position (1c:67-68)
			row["y"] = int(don.get("y", 0))
			row["_pr"] = host_room
			row["_pi"] = int(hr["_ai"])
			row["_ovr"] = true
			row["_sdk"] = str(hr["_sdk"])
			out.append(row)
	return out


## The enemy half of the merge: g_Room_Start_1c run once per type (_PRIO then
## _PRXM), on ALREADY-ANNOTATED host/src rows. Pure.
static func scene_merge_enemies(host_ann: Array, src_ann: Array,
		host_room: String, src_room: String, class_b: Array, class_d: Array) -> Array:
	var out: Array = []
	for trig in ["PRIO", "PRXM"]:
		out += scene_merge_type(_rows_of_trig(host_ann, trig),
			_rows_of_trig(src_ann, trig), host_room, src_room, class_b, class_d)
	return out


## The item-relocation half (g_Room_Start_1:33-164). host_items / src_items =
## [{ "row": annotated-item-row, "cond": conds-id string, "w": int, "h": int }]
## in item-ordinal order; src_safe_pos = [[xc, yc, cond], ...] (CENTER coords).
## Emits each HOST item repositioned from SRC (identity kept; the downstream item
## override re-anchors center-x/bottom-y, matching GM 1:107-129). Pure.
static func scene_merge_items(host_items: Array, src_items: Array,
		src_safe_pos: Array, host_room: String) -> Array:
	var out: Array = []
	var scount: int = src_safe_pos.size()
	for i in host_items.size():                       # GM i is 1-based; here 0-based
		var h: Dictionary = host_items[i]
		var hrow: Dictionary = h["row"]
		var w := int(h["w"])
		var hh := int(h["h"])
		var px := 0
		var py := 0
		var found := false
		if src_items.size() > 0:                       # 1:61-87 cond match
			var hc := str(h["cond"])
			if hc != "":                               # GM: only if _Path_Conditions_ID defined
				for sj in src_items:
					if str((sj as Dictionary)["cond"]) == hc:
						px = int((sj["row"] as Dictionary).get("x", 0))
						py = int((sj["row"] as Dictionary).get("y", 0))
						found = true
						break
		if not found:                                  # 1:88-106 safe-pos j==i or j==COUNT
			for j in range(1, scount + 1):
				if j == (i + 1) or j == scount:
					var sp: Array = src_safe_pos[j - 1]
					px = int(sp[0]) - (w >> 1)         # CENTER -> xl (GM :100-101)
					py = int(sp[1]) - (hh >> 1)
					break
		var row: Dictionary = hrow.duplicate()
		row["x"] = px
		row["y"] = py
		row["trigger"] = "PRIO"                         # GM appends to the PRIO grid (1:143)
		row["_pr"] = host_room
		row["_pi"] = int(hrow["_ai"])
		row["_ovr"] = true
		row["_sdk"] = str(hrow["_sdk"])
		out.append(row)
	return out


## data_spawn.gml:17-23: a key, doll, P-bag or jar is put 3 px right of its authored x. It goes
## by the authored object, before the randomizer puts another in its place.
static func _item_x_rows(rows: Array) -> Array:
	var out: Array = []
	for r in rows:
		if str(ItemPickup.registry().get(str(r.get("obj", "")), {}).get("type", "")) \
				in ["_KEY", "_1UP", "_PBAG", "_JAR"]:
			r = (r as Dictionary).duplicate()
			r["x"] = int(r.get("x", 0)) + 3
		out.append(r)
	return out


## Resolve a room's authored spawn rows the same way the populate source block
## does (non-owner rooms carry their own `spawns`; the tile owner falls to the
## tile list). Used for the SRC room of a swap.
func _src_spawn_rows(src: String) -> Array:
	var rinf: Dictionary = spawn_db.get("rooms", {}).get(src, {})
	if rinf.has("spawns"):
		return rinf.get("spawns", [])
	return spawn_db.get("tiles", {}).get(str(rinf.get("tile", "")), {}).get("spawns", [])


## Gather the item entries (row + cond + obj w/h) for the item merge, in
## item-ordinal order, from a room's ANNOTATED rows. `conds` = scene_rando.json
## items[room] ([{ord, cond}], authoring order). The k-th item row pairs with
## items[room][k] (both count only dm_ITEM objects; data_spawn:151-154).
func _item_entries(ann_rows: Array, conds: Array) -> Array:
	var out: Array = []
	var k := 0
	for r in ann_rows:
		if int((r as Dictionary).get("id", -1)) in SCENE_ITEM_IDS:
			var cond := ""
			if k < conds.size():
				cond = str((conds[k] as Dictionary).get("cond", ""))
			var sz := RandoData.go_prop_size(str((r as Dictionary).get("obj", "")))
			out.append({"row": r, "cond": cond, "w": sz.x, "h": sz.y})
			k += 1
	return out


## Instantiate this scene's recorded spawns: Bot_A becomes a real EnemyBot,
## everything else a magenta marker (ports pending).
const PC_BEHAVIOR_COUNT := 17        # PC_init behavior_LAST + 1 (WALK1 .. POSE1)


## g_Room_Start.gml:583-630, room A: the encounter state of the room entered.
func _encounter_room_start() -> void:
	if int(spawn_db.get("rooms", {}).get(current_room, {}).get("encounter", 0)) == 0:
		ow_encounter_type = 0                  # :584-587 no _Encounter tag
	_in_safe_encounter = ow_encounter_type == 4 or (ow_encounter_type != 0
		and _is_safe_encounter_rm())
	if ow_encounter_type == 2 and current_room in ENC_B1_ROOMS:
		ow_encounter_type = 0                  # :599-620 type not in the room's mask
	if ow_encounter_type != 0 and not _from_death:
		for k in _area_dead.keys():            # :597-615 the killed of this room are back
			if str(k).begins_with(current_room + "|"):
				_area_dead.erase(k)
	# :623-630 the post-battle grace, spent by the next overworld entry
	_ow_timer_add = 2 if ow_encounter_type != 0 and not _in_safe_encounter else 0


## RoomData_Create.gml:258 ENC_B1 = FARY | WEAK: the three road scenes
## (rm_data_init_DthMt_A.gml:814, _East_A.gml:956, _West_A.gml:1164).
const ENC_B1_ROOMS := ["_DthMt_39", "_EastA_39", "_WestA_39"]


## is_safe_encounter_rm.gml: the overworld cell's own biome has no
## _Can_Spawn_EncounterInstance (Overworld_Create.gml:275-289: only _PATH_).
func _is_safe_encounter_rm() -> bool:
	return _ow_biome(ow_pcrc.x, ow_pcrc.y, false) == "_PATH_"


## NPC_init2.gml:230-231, :252: a wise man says the text written for the spell he
## gives (data_spawn.gml:433-449), the second cucco teacher (ver 2) his own.
func _teacher_dialogue(bit: int, ver: int, authored: String) -> String:
	if _teacher_texts.is_empty():
		for sec in ["rooms", "tiles"]:
			for k in spawn_db.get(sec, {}):
				for s in spawn_db[sec][k].get("spawns", []):
					if str(s.get("obj", "")) == "NPC_7":
						_teacher_texts[-1 if int(s.get("ver", 1)) == 2 else int(s.get("spell_id", 0))] \
							= str(s.get("dialogue", ""))
	return _teacher_texts.get(-1 if ver == 2 and bit == 8 else bit, authored)


var _teacher_texts := {}           # spell bit (-1: the second cucco lesson) -> text key


## EnterRoom_SpawnGO_timer: go_spawn_enter_room has not run yet in this room.
var _room_spawn_due := false
var _room_spawn_wait := 0
var _unspawned := []                 # hidden until then
## This room start is coming_from FILE or CONT (start_run_at).
var _run_entry := false


## data_spawn_cutscene(284): room -> column, row (rm_data_init_Town_A.gml:1023, :1059, :1229).
## It plays when Link comes in by the room's exit 0, the chimney.
const CHIMNEYS := {
	"_TownA_54": Vector2i(41, 8), "_TownA_57": Vector2i(38, 8), "_TownA_6E": Vector2i(38, 8),
}


func _populate_spawns() -> void:
	if player == null or current == null or scenes.is_empty():
		return
	for old in get_tree().get_nodes_in_group("spawned"):
		old.queue_free()
	_encounter_room_start()
	if _hud != null:
		_hud.visible = true              # g_Room_Start.gml:807: a new one, whatever hid the last
	_room_spawn_due = true
	_room_spawn_wait = 2                 # EnterRoom_SpawnGO_DELAY, g_Create.gml:2027
	GameObj.pc_unplaced = true           # go_spawn_enter_room.gml:7 pc.state = SPAWN
	GameObj.gcounter1 = 38               # update_change_room.gml:134-137
	_prxm_pending.clear()
	_prxm_alive.clear()
	# GameObjectMgr_Room_Start.gml: counter 0, empty dl_gob1 (32) / dl_gob2
	GameObj.go_mgr_room_start()
	GameObj.solid_insts.clear()          # g_Room_Start.gml:188
	GameObj.ganon1 = null
	GameObj.temp_solid.clear()           # scene_enter_add_tiles.gml:81-82
	_ge1b_view_lock = false
	closed_exits.clear()          # per-room exit locks (Challenge_SwitchB)
	opened_exits.clear()          # runtime open overrides (Magical Key House)
	_mkh_active = false           # g.cutscene_house_built resets per room start
	_mkh_built = false            # (g_Room_Start.gml:235 — the reveal is per visit)
	_mkh_ctr = 0
	_mkh_layer = null             # died with the old scene root
	cutscene_active = false       # W8: live cutscene nodes re-assert per tick
	cutscene_cam_x = -1.0
	# The town DISGUISE costume (g_Room_Start.gml:239-256): recomputed on
	# EVERY room entry. `_Bulblin` arms on the MASK (items & 512) and is
	# MUTUALLY EXCLUSIVE (else-if) with the Halloween 7-town arm; the head
	# style + cucco disguise sprite re-roll per entry (PC_Room_Start.gml:
	# 88-90); a room with breakable tiles disarms either arm
	# (g_Room_Start.gml:788-804 BREAK_/BURNABLE layer scan — the port's
	# break_grid is that data).
	current_town = str(spawn_db.get("towns", {}).get(current_room, ""))
	# FLUTE-WARP qualification credit (g_Room_Start GMX:157-166 / extracted
	# :123-128): entering a town room (town_num && town_name) sets the quests
	# `_Warp_Qualified` = 1 AND `_Warp_Qualified<TOWN>` = 1, where TOWN = the S5
	# overlay redirect `<rm_name>_Overworld_Town_Name` (credits the HOSTING slot,
	# else the geographic town_name). Rides the quests map save/load. Unconditional
	# in GM (any town entry, rando or not) — the flute reader gates on the settings.
	var _tn := warp_credit_token(current_room, spawn_db.get("towns", {}))
	if _tn != "":
		SaveGame.set_quest("_Warp_Qualified")
		SaveGame.set_quest("_Warp_Qualified" + _tn)
		if RandoData.active():
			print("RANDO warp-qualified ", _tn)
	if player != null:
		player.disguise_enabled = false
		if current_town == "_Bulblin":
			if Player.items & 512:               # the MASK (ItmAD)
				player.disguise_enabled = true
		elif Halloween.enabled and current_town in Halloween.COSTUME_TOWNS:
			player.disguise_enabled = true
		# PC_Room_Start.gml:31-80: how Link is scrambled in this room (SecretJokes)
		SecretJokes.link_rows.resize(PC_BEHAVIOR_COUNT)
		for i in range(PC_BEHAVIOR_COUNT - 1, -1, -1):
			var sx: int = GmEngineRng.choose([1, -1])
			var sy: int = GmEngineRng.choose([1, -1])
			GmEngineRng.irandom(2)               # a palette nothing reads
			SecretJokes.link_rows[i] = [sx, sy, GmEngineRng.irandom(3) * 90]
		GmEngineRng.shuffle(SecretJokes.link_map)
		if player.disguise_enabled:              # :42-80 the costume has only 5 poses
			SecretJokes.sort_costume_poses()
		# PC_Room_Start.gml:88-91 rolls EVERY room start (not only disguised):
		# Disguise_Head_idx = irandom(COUNT 2 - 1) (PC_init:176), the cucco
		# column irandom(3 - 1) (PC_init:218-221 grid width 3), idx2 irandom(1)
		# (no port consumer — the stream still advances)
		player.disguise_head_idx = GmEngineRng.irandom(1)
		player.cucco_disguise_idx = GmEngineRng.irandom(2)
		GmEngineRng.irandom(1)
		# Audio's Room Start runs after g's (creation order, obj_start_Create
		# .gml:67-70), which called PC_Room_Start above
		if _run_entry:
			Halloween.deal_town_music()
		if player.disguise_enabled:
			var bg: PackedInt32Array = current.get_meta("break_grid",
				PackedInt32Array()) if current != null else PackedInt32Array()
			for bv in bg:
				if bv != 0:
					player.disguise_enabled = false
					break
		# Undisguised Bulblin locks every building door shut (Exit_construct
		# .gml:68-73: open=0 + the TownDoor1 leaf at yoff -8). closed_exits
		# gates the UP-entry scan; the leaf node is the visual.
		if current_town == "_Bulblin" and not player.disguise_enabled:
			var tb_room: Dictionary = spawn_db.get("rooms", {}).get(current_room, {})
			for tbe in tb_room.get("exits", []):
				if (int(tbe.get("type", 0)) & 240) != 16:
					continue
				if tbe.get("goto") == tbe.get("name") or not _exit_open_live(tbe):
					continue                        # entry anchors / already-shut
				closed_exits[str(tbe.get("name", ""))] = true
				var leaf_img := NPC.stitch_leaf_image()
				if leaf_img != null:
					var leaf := Sprite2D.new()
					leaf.texture = NPC.bake_leaf_texture(leaf_img,
						_meta_or_null(current, "bgr1_material") if current != null else null)
					leaf.centered = false
					leaf.position = Vector2(int(tbe.get("x", 0)) << 3,
						(int(tbe.get("y", 0)) << 3) - 8)
					leaf.z_index = 30
					leaf.set_meta("dbg_name", "door-leaf " + str(tbe.get("name", "")))
					leaf.add_to_group("spawned")
					add_child(leaf)
	# HALLOWEEN decor + town palettes (H4/H6). Authored StarSky rows (niao
	# init 1336) are YEAR-ROUND; the props/moon self-destruct off-season; on
	# Halloween any type-A room with a non-black backdrop auto-gains the sky
	# and the backdrop goes BLACK (p_Room_Start.gml:32-50).
	_hw_restore_palettes()
	if _niao_db.is_empty():
		var nf := ModFiles.open("res://data/niao.json")
		if nf != null:
			var nd = JSON.parse_string(nf.get_as_text())
			if nd is Dictionary:
				_niao_db = nd
		if _niao_db.is_empty():
			_niao_db = {"__none__": []}
	var niao_room := current_room
	if not spawn_db.get("rooms", {}).has(niao_room) and not scenes.is_empty():
		niao_room = str(spawn_db.get("tiles", {}).get(scenes[idx], {}).get("room", ""))
	var niao: Array = _niao_db.get(niao_room, [])
	var has_sky := false
	var has_moon := false
	var has_props := false
	for nr in niao:
		match int(nr.get("init", 0)):
			1336: has_sky = true
			1346: has_moon = true
			1344, 1352: has_props = true
			1350:
				var nds: Array = nr.get("data", [])
				if nds.size() > 0 and str(nds[0]) == "SPR_ITEM_TROPHY":
					has_props = true
	if backdrop_override != "":   # cutscene scene-colour dies with the visit —
		backdrop_override = ""    # cleared BEFORE auto_sky sets THIS visit's
		backdrop_override_room = ""   # override (after = black sky undone same-frame)
		_apply_backdrop()
	var hexbg := room_backdrop()
	var auto_sky: bool = hexbg != "#010101" and (Halloween.enabled or rando_sky(hexbg))
	if has_sky or auto_sky:
		if auto_sky and not has_sky:
			backdrop_override = "#010101"     # BackgroundColor_scene = C_BLK1 (:47)
			backdrop_override_room = current_room
			_apply_backdrop()
		var sky := NightSkyLayer.new()
		sky.setup(self, Halloween.enabled and current_town != "",
			has_moon and Halloween.enabled, current_town == "_New_Kasuto")
		sky.add_to_group("enemies")
		sky.add_to_group("spawned")
		add_child(sky)
	if has_props and Halloween.enabled:
		var hwp := HalloweenProps.new()
		hwp.setup(niao, current)
		hwp.add_to_group("enemies")
		hwp.add_to_group("spawned")
		add_child(hwp)
	for i in range(niao.size() - 1, -1, -1):                 # NIAO_Room_Start.gml:9
		if Halloween.enabled and "SPR_ITEM_TROPHY" in niao[i].data:
			continue                                          # HalloweenProps has them
		var sc := Scenery.make(niao[i], current, current_town, Color(hexbg))
		if sc != null:
			sc.z_index = -10 if sc.gm_depth >= Scenery.DEPTH_CLOUD else gm_depth_z(sc.gm_depth)
			sc.add_to_group("scenery")
			sc.add_to_group("spawned")
			add_child(sc)
	_hw_apply_palettes()
	var entry: Dictionary = spawn_db.get("tiles", {}).get(scenes[idx], {})
	# Room != tile: many rooms share a tile file (TownA_096 x8, EastA_012 x16, PalcG
	# repeats...), each with its OWN authored spawns. GM keys spawns by rm_name
	# (data_spawn_3a); the tile is just a render asset. extract_spawns emits every
	# shared-tile NON-owner room's rows into rooms[rm].spawns (the owner's stay in the
	# tile list). So when the resolved current_room carries its own spawn list for
	# THIS scene, use it. PRESENCE not non-empty: an authored-EMPTY non-owner room has
	# rooms[rm].spawns == [] and must show NOTHING (not the owner's leak). The
	# tile-match guard keeps a stale current_room from a different tile from leaking.
	if current_room != "":
		var rinf: Dictionary = spawn_db.get("rooms", {}).get(current_room, {})
		if rinf.has("spawns") and str(rinf.get("tile", "")) == scenes[idx]:
			entry = rinf
	# R5 S1 scene-rando: a SWAPPED room does NOT use the src's spawns wholesale —
	# it MERGES host + src (g_Room_Start_1's ELSE branch). Build the merged list
	# here and feed it through the SAME dispatch loop below; identity (no swap) =>
	# the plain host rows (the regression contract, zero delta unswapped).
	var _spawn_src := _item_x_rows(entry.get("spawns", []))
	var _src_room := RandoData.scene_swap(current_room)
	var _swapped := _src_room != current_room and _src_room != ""
	var _host_rows := _spawn_src
	if _swapped:
		var _sdb: Dictionary = RandoGen.scene_db()
		var _cb: Array = _sdb.get("class_b", [])
		var _cd: Array = _sdb.get("class_d", [])
		var _host_ann := scene_annotate(_spawn_src, current_room)
		var _src_ann := scene_annotate(_item_x_rows(_src_spawn_rows(_src_room)), _src_room)
		var _merged := scene_merge_enemies(_host_ann, _src_ann,
			current_room, _src_room, _cb, _cd)
		var _items: Dictionary = _sdb.get("items", {})
		var _safe: Dictionary = _sdb.get("safe_pos", {})
		var _host_items := _item_entries(_host_ann, _items.get(current_room, []))
		var _src_items := _item_entries(_src_ann, _items.get(_src_room, []))
		_merged += scene_merge_items(_host_items, _src_items,
			_safe.get(_src_room, []), current_room)
		_spawn_src = _merged
	if _dark_class >= 0:
		_host_rows = scene_annotate(_host_rows, current_room)
		_spawn_src = RandoData.torch_rows(current_room, _spawn_src if _swapped else _host_rows,
			Player.items & 1, _entry_spot(_src_room), _swapped, _host_rows)
	if HardMode.on():
		_spawn_src = HardMode.room_rows(self, _spawn_src)
	# GM g.rm_pages_x: 2-page rooms shift the dialogue window +56 (get_menu_x)
	DialogueBox.room_pages_x = maxi(1,
		int(current.get_meta("map_size_px", Vector2i(512, 256)).x) >> 8)
	# R5 S1: dungeon_scene drives dungeon palettes (p_Room_Start:5 reads
	# scene_used) so it follows the SWAPPED tile; area_prefix stays HOST (GM
	# g.area_name is rm_name-derived, g_Room_Start:110 — NOT in the nine reads).
	GameObj.dungeon_scene = RandoData.scene_swap(_room_key()).trim_prefix("_") \
		.begins_with("Palc")                                     # dungeon palettes
	# :98-100: the first letters of the ROOM's name; its tile file can be another area's
	GameObj.area_prefix = _room_key().trim_prefix("_").left(5)
	# HALLOWEEN `_mob_pal` town-mob ramp (p_Room_Start.gml:189-192): the 4
	# PI_MOB rows (ORG/RED/BLU/PUR) go spooky in the 8 themed towns' HOUSE
	# rooms and OUTSIDE rooms — the _Old_Kasuto outside keeps normal mobs
	# (:255) and the unmarked rooms, basements among them, get none (:261).
	# Consumed by GameObj.apply_mob_palette's "_hw" variant.
	var kind := _town_kind()
	GameObj.halloween_town_mob = Halloween.enabled \
		and current_town in Halloween.THEME_TOWNS \
		and (kind == "House" or (kind == "Outside" and current_town != "_Old_Kasuto"))
	# g.dungeon_num: set per room start (g_Room_Start:101 get_dungeon_num;
	# set_rm_data maps _PalcA_.._PalcH_ -> 1..8). Gates the HUD key counter
	# + selects the pause-map dungeon branch.
	# R5 S1: current_dungeon stays HOST (GM dungeon_num = get_dungeon_num(rm_name),
	# g_Room_Start:101/:120 — rm_name-derived, NOT scene_used). DECOUPLED from
	# GameObj.dungeon_scene (which now follows the swap) so a host non-palace room
	# swapped onto a palace tile still derives 0, and vice-versa.
	# By the ROOM's name (set_rm_data.gml:5, 27-32): twelve _MazIs_ rooms have PalcZ tiles.
	Player.current_dungeon = 0
	var rm := _room_key().trim_prefix("_")
	if rm.begins_with("Palc"):
		Player.current_dungeon = "ABCDEFGH".find(rm.substr(4, 1)) + 1
	# R5 S4b: the dungeon-num overlay (g_Room_Start:120 / HUD_Step:40 /
	# PauseMenu / CrystalHolder_init2:3 all read the same val chain) — a
	# swapped boss arena counts as its HOST palace
	var dn_ov = RandoData.rd(current_room + "_Dungeon_Num")
	if dn_ov != null:
		Player.current_dungeon = int(dn_ov)
	Palette.set_room_mob(Palette._config().get("mob_halloween", {}) if GameObj.halloween_town_mob
		else Palette.mob_set_for(RandoData.scene_swap(current_room), GameObj.area_prefix,
			Player.current_dungeon != 0))
	_area_tick(GameObj.area_prefix)                # a dev start; _enter_room has done it
	# Fast-travel street door: GM g_Room_Start:817-864 marks the town's
	# "_FastTravel_ExitA" door (extractor stamp `fast_travel`) with a LIT TorchA
	# at (Exit.xl-12, Exit.yt-4) -- the "this house is on the network" cue the
	# t12 playtest flagged as missing. Palette rides the scene bgr material
	# (GM picks a per-town PI_BGR that matches the town's background family).
	for ex in spawn_db.get("rooms", {}).get(current_room, {}).get("exits", []):
		# GM g_Room_Start:821 gates on the LIVE Exit.open (not the authored flag)
		# -- backside/network doors open-close by quest + rando town shuffle.
		if ex.has("fast_travel") and _exit_open_live(ex):
			var ftt := Torch.new()
			ftt.ver = 3
			ftt.pre_lit = true                     # Torch_ignite()
			# Per-town torch palette (g_Room_Start:823-857 _pi switch on
			# g.town_name); default PI_BGR3. Was the blanket bgr1_material.
			ftt.base_material = _meta_or_null(current,
				_FT_TORCH_MAT.get(current_town, "bgr3_material"))
			ftt.solid = player.solid
			ftt.solid_w = player.solid_w
			ftt.position = Vector2((int(ex.get("x", 0)) << 3) - 12,
				(int(ex.get("y", 0)) << 3) - 4)
			ftt.z_index = 20
			ftt.add_to_group("enemies")
			ftt.add_to_group("torches")
			ftt.add_to_group("spawned")
			add_child(ftt)
	# Door-draw visuals (GM Exit_draw, per exit in the current room; DEFERRED
	# :733). Two independent GM draws, both spawned room-build leaves:
	#  (1) the OPEN HOLE (Exit_draw:9-16): exits authored `_Draw_Open_Exit`
	#      (extractor `draw_open`; 12 TownA/WestA sites) whose LIVE open is true
	#      get sprite 525 stretched ww x 32 in p.C_BLK1 (#010101) at
	#      (xl, (((yb>>3)-1)<<3) - 32). The DEFERRED ask is exactly that the hole
	#      FOLLOW live open (church/backside doors open by quest + rando).
	#  (2) the DOORWAY SPRITE (Exit_construct:76-84 + Exit_draw:1-8): exits with
	#      `door_id` draw Doorway1_SPR (716 = spr_Doorway01_1, id 0) or sprite 717
	#      (spr_Doorway01_Closed01, id 1) at the opening; origin (8,20); palidx =
	#      pal_idx ?? the room default PI_BGR1. Baked tiles leave the 2-wide
	#      opening EMPTY (census: only the jambs/floor are baked), so no
	#      double-draw. Bulblin's shut-leaf door ships separately (above).
	for ex in spawn_db.get("rooms", {}).get(current_room, {}).get("exits", []):
		# xl/ww/yb in Exit-instance px (Exit_construct:10-22): x/w/h are the tile
		# units _check_exits also reads (<<3); hh gets +1 for door-class exits
		# (Exit_construct:13 `hh += sign(exit_type & EXIT_TYPE_DOOR)`).
		var ex_type := (int(ex.get("type", 0)) & 240) if ex.get("type") != null else 0
		var xl := int(ex.get("x", 0)) << 3
		var ww := int(ex.get("w", 2)) << 3
		var yb := (int(ex.get("y", 0)) << 3) + (int(ex.get("h", 2)) << 3) \
			+ (1 if ex_type == 16 else 0)
		if ex.has("draw_open") and _exit_open_live(ex):
			var hole := ColorRect.new()
			hole.color = Color("#010101")              # p.C_BLK1
			hole.position = Vector2(xl, (((yb >> 3) - 1) << 3) - 32)
			hole.size = Vector2(ww, 32)
			hole.z_index = 15                          # above BG tiles, below sprites
			hole.set_meta("dbg_name", "exit-hole " + str(ex.get("name", "")))
			hole.add_to_group("spawned")
			add_child(hole)
		if ex.has("door_id"):
			var spr_name := "spr_Doorway01_Closed01" if int(ex.get("door_id")) == 1 \
				else "spr_Doorway01_1"
			var dtex: Texture2D = load("res://assets/enemies/%s_0.png" % spr_name)
			if dtex != null:
				var dsp := Sprite2D.new()
				dsp.texture = dtex
				dsp.centered = false
				dsp.material = _bgr_material(str(ex.get("pal_idx", "")))
				# Exit_draw:1-8: draw origin (8,20) at (_x, _y) where _x = xl+8,
				# _y = ((yb-20)>>2)<<2. Net texture top-left = (xl, ((yb-20)>>2<<2)-20).
				dsp.position = Vector2(xl, ((yb - 20) >> 2 << 2) - 20)
				dsp.z_index = 16
				dsp.set_meta("dbg_name", "Exit_draw " + str(ex.get("name", "")))
				dsp.add_to_group("spawned")
				add_child(dsp)
	# GM Cutscene_CreateWaterfall (rm_data_init_East_A.gml:3164): the Nabooru
	# fountain-quest watcher lives in room _EastA_59 (tile EastA_022). The
	# extractor drops Cutscene spawn rows, so it is room-keyed here.
	# setup() applies the post-quest tiles at once if
	# the flag is already set; otherwise it watches the room's Tyells/enemies.
	if current_room == "_EastA_59":
		var wf := CutsceneWaterfall.new()
		wf.setup(current)
		if wf.state != CutsceneWaterfall.St.DONE:      # init_2:34: ((rm_rows - 32) + 15) << 3
			wf.door = make_plain_door(704, (world.h - 32 + 15) << 3)
		wf.add_to_group("enemies")     # shared tick loop -> tick(player)
		wf.add_to_group("spawned")     # freed on the next populate
		add_child(wf)
	# W8 GameEnd chain — the extractor drops data_spawn_cutscene rows, so the
	# three ending cutscenes are room-keyed here (same pattern as above):
	# obj 286 Cutscene_ShadowBoss_2 in `_PalcG_36` (created by ShadowBoss_1,
	# rm_data_init_Palc_G.gml:1417), obj 287 GameEnd_1A in `_WestA_00`
	# (rm_data_init_West_A.gml:30), obj 288 GameEnd_1B in `_WestA_3B` (:1197).
	# They join "cutscenes" too: GM g_Step runs cutscene_update above the
	# dialogue dispatch, so they keep ticking while a box is open.
	if current_room == "_PalcG_36":
		# obj 285 Cutscene_ShadowBoss_1 — the pre-fight intro (spawned by the
		# room in GM, rm_data_init_Palc_G.gml; self-frees when already defeated
		# exactly like GM init:20-34). Created BEFORE the spawn loop so the
		# ShadowLonk01 stream (_make_stream_boss, when its PRXM row qualifies)
		# can wire the hold.
		var sb1 := CutsceneShadowBoss1.new()
		add_child(sb1)
		sb1.setup(self)
		if is_instance_valid(sb1) and not sb1.interlock_dead:
			sb1.add_to_group("enemies")
			sb1.add_to_group("cutscenes")
			sb1.add_to_group("spawned")
		var sb2 := CutsceneShadowBoss2.new()
		add_child(sb2)               # in-tree before setup (group scans)
		sb2.setup(self)
		sb2.add_to_group("enemies")
		sb2.add_to_group("cutscenes")
		sb2.add_to_group("spawned")
	elif CHIMNEYS.has(current_room) and int(_exit_enter.get("num", -1)) == 0:
		var chim := CutsceneChimney.new()
		var at: Vector2i = CHIMNEYS[current_room]
		chim.setup(self, at.x, at.y)
		chim.add_to_group("cutscenes_late")
		chim.add_to_group("spawned")
		add_child(chim)
	elif current_room == "_WestA_00":
		var ge1a := CutsceneGameEnd1A.new()
		add_child(ge1a)
		ge1a.setup(self)             # self-frees unless game_end_state (init:1-4)
		if is_instance_valid(ge1a) and not ge1a.interlock_dead:
			ge1a.add_to_group("enemies")
			ge1a.add_to_group("cutscenes")
			ge1a.add_to_group("spawned")
	elif current_room == "_WestA_3B":
		var ge1b := CutsceneGameEnd1B.new()
		_ge1b_view_lock = true        # its pin carries view_lock_rm = 15 (:32-33)
		add_child(ge1b)
		ge1b.setup(self)
		ge1b.add_to_group("enemies")
		ge1b.add_to_group("cutscenes")
		ge1b.add_to_group("spawned")
	var spawn_i := 0
	var push_rows: Array = []
	var trig_ord := {}   # per-trigger authored ordinal -> GM spawn datakey index
	for s in _spawn_src:
		spawn_i += 1
		var node: Node2D
		var oname := str(s.obj)
		# GM spawn datakey (get_spawn_datakey.gml: rm + "_" + trig + 2-hex
		# 0-based index within the trigger class). Counted over ALL authored
		# rows — consumed/quest-filtered rows keep their grid slot in GM, so
		# the counter ticks BEFORE any gate.
		# R5 S1: a MERGED row carries its own _sdk (per source scene) + per-row
		# persistence (_pr/_pi) + _ovr; unmerged rows fall to the authored counter
		# and current_room (identity — zero delta on the unswapped path).
		var s_trig := RandoData.spawn_class(s)
		var s_dk: String
		if s.has("_sdk"):
			s_dk = str(s["_sdk"])
		else:
			s_dk = "%s_%s%02X" % [current_room, s_trig, int(trig_ord.get(s_trig, 0))]
			trig_ord[s_trig] = int(trig_ord.get(s_trig, 0)) + 1
		var p_room := _room_key()
		var p_ord := spawn_i
		if s.has("_pr"):
			p_room = str(s["_pr"])
			p_ord = int(s["_pi"])
		var _ovr: bool = (not s.has("_pr")) or bool(s.get("_ovr", true))
		# old saves marked a used statue; the statue itself is always there
		if Svc.save.is_consumed(p_room, p_ord) \
				and not spawn_survives_consumed(_placed_object(s_dk, oname, _ovr)):
			continue
		if _area_dead.has("%s|%d" % [p_room, p_ord]):
			continue                               # killed earlier this area visit
		if not spawn_quest_ok(s):
			continue                               # quest-2-only (GameObject_create -4)
		# RANDO item metamorphosis (g_Room_Start_1a:37-59): a rando'd item
		# location's spawn becomes the PLACED item's object — checked FIRST
		# (an item override suppresses the enemy swap, GM else-if). Same
		# centre-x/bottom-y re-anchor as the swap lane (:49-57). The
		# acquired gate = the port's consumed-slot record (item_acquired's
		# respawn-prevention role; go_spawn_priorities:27-45).
		if SaveGame.start_doll(spawn_doll_id(s_dk, _ovr)):
			continue
		var rando_item_done := false
		if RandoData.active() and _ovr and RandoData.spawn_item_override.has(s_dk):
			var ipair: Array = RandoData.item_object_for(
				str(RandoData.spawn_item_override[s_dk]))
			if ipair.size() == 2:
				var io_sz := RandoData.go_prop_size(oname)
				var in_sz := RandoData.go_prop_size(str(ipair[0]))
				print("RANDO item %s: %s -> %s (%s)" % [s_dk, oname,
					str(ipair[0]), str(RandoData.spawn_item_override[s_dk])])
				s = s.duplicate()
				s["obj"] = ipair[0]
				s["ver"] = ipair[1]
				s["x"] = int(s.x) + (io_sz.x >> 1) - (in_sz.x >> 1)
				s["y"] = int(s.y) + io_sz.y - in_sz.y
				# thread the rando id so a key pickup credits ITS OWN
				# dungeon (_KEY<d><o>; key-sanity semantics, R6b)
				s["rando_item_id"] = str(RandoData.spawn_item_override[s_dk])
				oname = str(ipair[0])
				rando_item_done = true
		# RANDO enemy swap (g_Room_Start_1a:60-114): substitute obj+ver from
		# the overlay BEFORE any branch — GM rewrites the spawn grid at room
		# start, so every later path (PRXM queue included) sees the swapped
		# row. R4: bottom-anchored resize from the go_prop placement sizes
		# (:95-103, TektA obj 90 extra -16 :104-107) + the method-1
		# paired-row adoption (the swapped-in enemy reads the PAIRED row's
		# extras/pal — the enemy-init2 `_Spawn_Datakey_Randomized` redirect
		# + GameObject_create_3a:6-15; x/y/slot stay dk1's).
		if RandoData.active() and _ovr and not rando_item_done:
			var own := "%s%02X" % [oname, int(s.get("ver", 1))]
			var sub := RandoData.enemy_swap_objver(s_dk, own)
			if sub != "":
				var pair := RandoData.split_objver(sub)
				if pair.size() == 2 and _rando_swap_ok(str(pair[0])):
					print("RANDO swap %s: %s%02X -> %s" %
						[s_dk, oname, int(s.get("ver", 1)), sub])
					var old_sz := RandoData.go_prop_size(oname)
					var pdk := str(RandoData.rd("_Randomize_Enemy_Spawn"
						+ s_dk + "_Spawn_Datakey_Randomized", s_dk))
					var adopted := false
					if pdk != s_dk:
						var pr := _rando_spawn_row(pdk)
						if not pr.is_empty():
							var host_row: Dictionary = s
							var kx = s.x
							var ky = s.y
							s = pr.duplicate()
							s["x"] = kx
							s["y"] = ky
							adopted = true
							# SpikeTrapC/FireRope init2 read the HOST dk's extras
							if str(pair[0]) == "SpTrC" or str(pair[0]) == "FiRoA":
								s = spin_trap_host_extras(s, host_row)
					if not adopted:
						s = s.duplicate()
					s["swapped"] = sub != own
					s["obj"] = pair[0]
					s["ver"] = pair[1]
					var new_sz := RandoData.go_prop_size(str(pair[0]))
					s["x"] = int(s.x) + (old_sz.x >> 1) - (new_sz.x >> 1)
					s["y"] = int(s.y) + old_sz.y - new_sz.y
					if str(pair[0]) == "TektA":
						s["y"] = int(s.y) - 16      # obj 90 (:104-107)
					oname = str(pair[0])
		# TownB two-state town: disguised = combat spawns inert (GameObject_
		# create.gml:156-159 ancestor-23 state=0) + grunt spawner off
		# (Spawner_Grunt_init2.gml:1-5); undisguised = townsfolk spawner and
		# every NPC off (Spawner_NPC_init2.gml:2-6 / NPC_init2.gml:1-5).
		if current_town == "_Bulblin" and player != null:
			var tb_npc: bool = oname.begins_with("NPC_") or oname == "SpNPA"
			if player.disguise_enabled:
				if not tb_npc:
					continue
			elif tb_npc:
				continue
		# In an encounter scene, only the pack matching the blob type spawns
		# (GM update_go_spawn_1b: _Strong_Encounter flag vs encounter_type).
		# A fairy scene has none: update_go_spawn_1b.gml:1-4 skips every _PRXM
		# row; the _PRIO rows of these rooms are all enemy spawners, and an enemy
		# made there dies in its create (GameObject_create.gml:84-91).
		if ow_encounter_type == 4:
			continue
		if ow_encounter_type != 0:
			var is_strong: bool = bool(s.get("strong", false))
			if is_strong != (ow_encounter_type == 2):
				continue
		# PRXM spawns (all roaming enemies) stream in near the view instead of
		# spawning at room entry (update_go_spawn_1b) -- queued for _tick_prxm.
		if str(s.get("trigger", "")) == "PRXM" and not oname.begins_with("NPC_") \
				and not SPAWNER_MAP.has(oname):
			# PRXM boss rows in PRXM_STREAM_BOSSES stream via _make_stream_boss --
			# incl. ShadowLonk01 (rm_data_init_Palc_G.gml:1408 `_PRXM`): GM's
			# Cutscene_ShadowBoss_1 reaches the boss only through `with (BOSS_OBJ)`
			# (Cutscene_ShadowBoss_1_init.gml:5-19, _update.gml:21+) and runs
			# its own fallbacks while the row has not qualified yet.
			# R5 S1: carry per-row persistence (pr/pi) into the PRXM queue so the
			# recheck + kill-memory key the source scene, not the merged position.
			var _pe := {"s": s, "i": spawn_i, "dk": s_dk}
			if s.has("_pr"):
				_pe["pr"] = p_room
				_pe["pi"] = p_ord
			_prxm_pending.append(_pe)
			continue
		if oname.begins_with("NPC_"):
			# NPC_0 ver3 (the mirror-under-the-table lady) despawns for good once
			# the MIRROR item is held (NPC_init2:11-14, items bit 131072).
			if oname == "NPC_0" and int(s.get("ver", 1)) == 3 and (Player.items & 131072):
				continue
			# NPC_0 ver1 Mido church-door talker despawns once the church shortcut is
			# latched (NPC_init2:72-78; keyed off the authored spawn identity because
			# the extractor dropped its runtime dialogue key -- see the helper).
			if mido_church_door_despawned(oname, int(s.get("ver", 1)), int(s.x), current_room):
				continue
			# The cucco wizard pair (NPC_init2.gml:233-256): the Mido FAIRY
			# wizard (ver 1, spell 8) DESPAWNS once bit 8 is known; the
			# CuccoSpell2 upgrade wizard (ver 2, spell 8 — _EastA_71) exists
			# only once bit 8 IS known and the upgrade isn't acquired yet.
			# RANDO spell locations (file_load.gml:214-231): the town's wise man
			# teaches the overlay's `<town>_Spell`, not the authored `_Spell_Bit`.
			var teaches := RandoData.wizard_spell_bit(current_town, int(s.get("spell_id", 0)))
			if oname == "NPC_7" and teaches == 8:
				var v7 := int(s.get("ver", 1))
				if v7 == 1 and (Player.spells_learned & 8):
					continue
				if v7 == 2 and ((Player.spells_learned & 8) == 0
						or Player.cucco2_acquired):
					continue
			var dlg := str(s.get("dialogue", ""))
			if oname == "NPC_0" and int(s.get("ver", 1)) == 2:
				dlg = RandoData.sign_dialogue(dlg, current_town, current_room)
			var npc := NPC.make(oname, scenes[idx], spawn_i,
				_teacher_dialogue(teaches, int(s.get("ver", 1)), str(s.get("dialogue", ""))) \
					if oname == "NPC_7" else dlg, str(s.get("sprite", "")), int(s.get("ver", 1)), str(s.get("pal", "")))
			# L4.1 scene-class authored _PI (the town signs' BGR3/BGR4, tablets):
			# GM draws them with palidx = the authored _PI (NPC_draw.gml:39-41),
			# i.e. a room palette COLUMN — thread the per-room meta material
			# (zelda.gd precedent). Mob classes were applied inside make().
			if npc.scene_pal != "" and current != null:
				npc.material = _meta_or_null(current,
					"bgr%s_material" % npc.scene_pal.substr(3, 1))
			npc.solid = player.solid
			npc.solid_w = player.solid_w
			npc.solid_h = player.solid_h
			npc.add_to_group("enemies")  # shared tick loop
			npc.place_px(int(s.x), int(s.y))
			if oname == "NPC_9" and int(s.get("ver", 1)) == 1 and current != null:
				npc.hang_portrait(_meta_or_null(current, "bgr4_material"))
			npc.quest_id = str(s.get("quest_id", ""))
			npc.spell_id = teaches
			if npc.is_interior:
				# GM NPC_5 finds its co-located Exit by body-rect overlap
				# (NPC_init2:202) and opens it during the served window; all of
				# theirs are authored shut.
				var rmk := str(spawn_db.get("tiles", {}).get(scenes[idx], {}).get("room", ""))
				var nbody := npc.body_box()
				for ex in spawn_db.get("rooms", {}).get(rmk, {}).get("exits", []):
					var er := Rect2(int(ex.get("x", 0)) << 3, int(ex.get("y", 0)) << 3,
						int(ex.get("w", 2)) << 3, int(ex.get("h", 2)) << 3)
					if er.intersects(nbody):
						npc.door_exit = ex
						break
			if npc.is_crosser:
				# placed NPC_3 (NPC_init2:144-163): face toward the entry point
				# when far (|dx|>=208), else toward room centre; per-VER speed;
				# then it crosses one way like a spawned townsperson.
				var pcx: int = player.xl + 8
				var npc_x: int = int(s.x) + 8
				var room_w: int = player.solid_w << 3
				var f: int
				if absi(pcx - npc_x) >= 208:
					f = 1 if npc_x < pcx else -1
				else:
					f = 1 if npc_x < (room_w >> 1) else -1
				npc.setup_cross(int(s.get("ver", 1)), f, str(s.get("trigger", "")) == "PRIO")
				npc.add_to_group("townsfolk")   # counts vs the SpNPA LIMIT (GM: all NPC)
			node = npc
		elif oname == "Bot_A":
			var bot := EnemyBot.new()
			bot.solid = player.solid
			bot.solid_w = player.solid_w
			bot.solid_h = player.solid_h
			bot.add_to_group("enemies")
			bot.set_version(int(s.ver))
			_place_spawn(bot, int(s.x), int(s.y))
			node = bot
		elif oname == "Blooby":
			# pogo bumper (obj 223) -- spawn extras drive the patrol box
			var bsz: Vector2i = current.get_meta("map_size_px", Vector2i(512, 512))
			var bl := EnemyBumper.make(int(s.ver), s, bsz.x, bsz.y)
			bl.solid = player.solid
			bl.solid_w = player.solid_w
			bl.solid_h = player.solid_h
			bl.add_to_group("enemies")
			bl.place_px(int(s.x), int(s.y))
			node = bl
		elif oname == "Myu_A":
			if s.get("swapped", false) and _myu_drowns(int(s.x), int(s.y)):
				continue
			var myb := EnemyBot.new()
			myb.solid = player.solid
			myb.solid_w = player.solid_w
			myb.solid_h = player.solid_h
			myb.add_to_group("enemies")
			myb.set_myu()
			_place_spawn(myb, int(s.x), int(s.y))
			node = myb
		elif oname == "GeruB":
			var rg := EnemyRockGeru.make(int(s.ver))
			rg.solid = player.solid
			rg.solid_w = player.solid_w
			rg.solid_h = player.solid_h
			rg.set_combat(oname, int(s.ver))
			rg.drop_class = CombatData.drop_class(oname, int(s.ver))
			rg.add_to_group("enemies")
			_place_spawn(rg, int(s.x), int(s.y))
			node = rg
		elif oname in ["Octorok01", "GeruA", "MoblA", "MoblB", "IrKnA"]:
			var wk := EnemyWalker.make(oname, int(s.ver))
			wk.solid = player.solid
			wk.solid_w = player.solid_w
			wk.solid_h = player.solid_h
			wk.drop_class = CombatData.drop_class(oname, int(s.ver))
			wk.add_to_group("enemies")
			_place_spawn(wk, int(s.x), int(s.y))
			node = wk
		elif oname == "Barba01":
			var bb := BossBarba.new()
			bb.position = Vector2(int(s.x), int(s.y))
			bb.solid = player.solid                 # director arena + pit scans
			# Barba_init2.gml:1 Boss_init_2 -> arena_x = the row's _Arena_x
			# (PalcF_033 _Arena_x180 = 384), set BEFORE setup_pits: the arena
			# and the dg_PITS scan (Barba_init2.gml:46-61) both read it
			if int(s.get("arena_x", -1)) >= 0:
				bb.director.arena_x = int(s.get("arena_x", -1))
			bb.setup_pits(current.get_meta("liquid_grid", PackedInt32Array()),
				player.solid_w, player.solid_h)
			bb.add_to_group("enemies")
			bb.add_to_group("boss")
			node = bb
		elif oname == "Thunderbird01":
			node = _make_stream_boss(oname, s)
		elif oname == "Ganon1":
			# W5 Phase 2: the real Ganon1 Moai (_PalcH_1C only). spawns.json
			# x = -768 is a broken extractor eval of `(clm1-clms3)<<3`
			# (rm_data_init_Palc_H.gml:510-511: clm1 = rm centre col, clms3 =
			# (Moai_w>>3)>>1 = 4) — re-derive at runtime instead of hand-editing
			# the row: x = ((rm_w>>4) - 4)<<3 = 224 for the 512px room. Y is
			# irrelevant: Ganon1_init2.gml:15 overrides it (feet at room bottom).
			var g1 := BossGanon1.new()
			g1.solid = player.solid
			g1.solid_w = player.solid_w
			g1.solid_h = player.solid_h
			g1.set_combat(oname, int(s.ver))
			g1.add_to_group("enemies")
			g1.add_to_group("boss")
			var g1x := int(s.x)
			if g1x < 0:
				g1x = ((player.solid_w >> 1) - 4) << 3
			g1.place_px(g1x, (player.solid_h << 3) - 136)
			g1.director.arena_x = int(s.get("arena_x", -1))   # _Arena_x100 = 256
			# dormant palette PI_BGR4 (Ganon_init_1.gml:18) — meta lives on the
			# scene root, the boss's parent is main
			g1._mat_bgr4 = _meta_or_null(current, "bgr4_material") if current != null else null
			node = g1
		elif oname == "Ganon2":
			# W6 Phase 3: the REAL advancing-wall Ganon2 (_PalcH_20 only).
			# Data x/y (1032, 296) match what Ganon2_init2.gml:16-17 re-derives
			# (set_xy centre (rm_w+8+ww_, GROUND_Y-hh_)); anchor_spawn does the
			# GM derivation anyway + quests + re-fight routes. NO gates, NO
			# camera pin, NO HP bar (Ganon2_update_battle.gml:8 commented out).
			var g2 := BossGanon2.new()
			g2.solid = player.solid
			g2.solid_w = player.solid_w
			g2.solid_h = player.solid_h
			g2.set_combat(oname, int(s.ver))        # pal RED + atk 8
			g2.add_to_group("enemies")
			g2.add_to_group("boss")
			g2.place_px(int(s.x), int(s.y))
			# the slime's pale PI_BGR1 palette (Ganon2_draw.gml:52)
			g2._mat_bgr1 = _meta_or_null(current, "bgr1_material") if current != null else null
			g2.anchor_spawn()
			node = g2
		elif oname == "Ganon3":
			# W7 Phases 4+5: the REAL Ganon3 (boss_ganon3.gd) — the _PalcH_22
			# slime+skull final battle AND the _PalcH_21 "_Phase02" chase cameo,
			# routed by the _PhaseNN spawn extra (Ganon3_init2.gml:66-93).
			# RAW data anchor: data x KEPT, feet snapped to GROUND_Y inside
			# anchor_spawn (init2:62). NO gates, NO camera pin; Ganon3 is the
			# ONLY Ganon form that draws the boss HP bar (update_battle:14).
			var gn := BossGanon3.new()
			gn.solid = player.solid
			gn.solid_w = player.solid_w
			gn.solid_h = player.solid_h
			gn.set_combat(oname, int(s.ver))        # pal PUR + atk 10
			gn.add_to_group("enemies")
			gn.add_to_group("boss")
			gn.place_px(int(s.x), int(s.y))
			gn.director.arena_x = int(s.get("arena_x", -1))   # _Arena_x100/x180
			# the cameo's pale PI_BGR1 palette (Slime_PI1, Ganon3_init1.gml:271)
			gn._mat_bgr1 = _meta_or_null(current, "bgr1_material") if current != null else null
			var g3_phase := 0
			for ex in s.get("extras", []):          # "_Phase02"/"_Phase00"
				var exs := str(ex)
				var pp := exs.find("_Phase")
				if pp >= 0:
					g3_phase = ("0x" + exs.substr(pp + 6)).hex_to_int()
					break
			gn.anchor_spawn(g3_phase)
			if gn.dead:
				# PHASE2 cameo already consumed (init2:199-210) — never enters
				# the tree (no 1-frame "boss" group exit seal)
				gn.free()
				continue
			node = gn
		elif oname == "Carock01":
			var bossc := BossCarock.new()
			bossc.solid = player.solid
			bossc.solid_w = player.solid_w
			bossc.solid_h = player.solid_h
			bossc.add_to_group("enemies")
			bossc.add_to_group("boss")
			# ver 1 = PalcD_025 (Normal), ver 2 = EastA_077 (PENDANT, dark-red
			# + ATK_2/ATK_3). data_spawn arg 3 = version (RESEARCH_CAROCK §0).
			bossc.configure_ver(int(s.get("ver", 1)))
			# RAW anchor (W3 audit): Y derives GROUND_Y(arena_xl+8)-48 + the
			# Boss_init_2b(-1) X flip inside anchor_spawn (Carock_init2.gml:36-43).
			bossc.place_px(int(s.x), int(s.y))
			bossc.director.arena_x = int(s.get("arena_x", -1))
			node = bossc
		elif oname == "Gooma01":
			var bossg := BossGooma.new()
			bossg.solid = player.solid
			bossg.solid_w = player.solid_w
			bossg.solid_h = player.solid_h
			# ver-dependent vitals (Gooma_init2.gml:16-44: v1 144/192, v2 576)
			bossg.configure_ver(int(s.get("ver", 1)))
			bossg.add_to_group("enemies")
			bossg.add_to_group("boss")
			# RAW anchor (W3 audit): Gooma_init2.gml:8-9 -- raw Y, no snap, no gravity.
			bossg.place_px(int(s.x), int(s.y))
			bossg.director.arena_x = int(s.get("arena_x", -1))
			node = bossg
		elif oname == "Rebonack01A":
			node = _make_stream_boss(oname, s)
		elif oname == "Helmethead01":
			var boss2 := BossHelmethead.new()
			boss2.solid = player.solid
			boss2.solid_w = player.solid_w
			boss2.solid_h = player.solid_h
			boss2.add_to_group("enemies")
			boss2.add_to_group("boss")
			boss2.place_px(int(s.x), int(s.y))
			boss2.director.arena_x = int(s.get("arena_x", -1))
			node = boss2
		elif oname == "Horsehead01":
			var boss := BossHorsehead.new()
			boss.solid = player.solid
			boss.solid_w = player.solid_w
			boss.solid_h = player.solid_h
			boss.add_to_group("enemies")
			boss.add_to_group("boss")
			# RAW data anchor (Phase-5 derivation, BOSS_CHAIN_PLAN §6.11):
			# Boss_init_2b(-1) keeps |x - arena_x| and flips the SIDE away
			# from the PC — Y is untouched, so height = the data spawn.
			# PalcA_012: (512,168) + HH 48 -> feet 216 = the floor exactly.
			# The old frozen (-8,-24) was calibrated against a pre-rewrite
			# draw and floated him 24px. Side-flip = Phase-5 remainder.
			boss.place_px(int(s.x), int(s.y))
			boss.director.arena_x = int(s.get("arena_x", -1))
			node = boss
		elif oname == "ShadowLonk01":
			node = _make_stream_boss(oname, s)
		elif oname == "Zelda":
			# obj 150: the princess (W8 GameEnd + the quest-2 North Castle).
			# Outside the GameEnd room each ver self-gates by quest
			# (Zelda_init2.gml:2-9): ver 1 (sleeping) only in quest 1, ver 2
			# (awake POSE) only in quest >= 2.
			var zv := int(s.get("ver", 1))
			if current_room != "_WestA_3B" \
					and ((zv == 1 and SaveGame.quest_num >= 2)
					or (zv == 2 and SaveGame.quest_num == 1)):
				continue
			var zn := ZeldaNPC.new()
			zn.ver = zv
			zn.setup(current_room == "_WestA_3B",
				_meta_or_null(current, "bgr3_material") if current != null else null)
			zn.place_px(int(s.x), int(s.y))
			if zv == 2 and current_room != "_WestA_3B" and player != null:
				# Zelda_init2.gml:68-92: she seats at centre-x rm_w_+24, the
				# PC moves to rm_w_-24, and until he has her bottle the page
				# "02" of 0Z_01_ opens by itself.
				var zmsz: Vector2i = current.get_meta("map_size_px", Vector2i(512, 512)) \
					if current != null else Vector2i(512, 512)
				var zrmw_ := zmsz.x >> 1
				zn.set_center(zrmw_ + 24, zn.yt + 16)
				player.xl = zrmw_ - 24 - 8
				player.position = Vector2(player.xl, player.yt)
				zn.rm_w_ = zrmw_
				zn.pages = SceneLoader.load_json("res://data/dialogue.json").get("0Z_01_", {})
				if ZeldaNPC.page() == "02":
					zn.ready.connect(zn.talk.bind(player), CONNECT_ONE_SHOT)
			zn.add_to_group("enemies")     # shared tick loop (the SLEP clank)
			zn.add_to_group("zelda")
			# R6b (Zelda_init2.gml:30-36): quest-1 Zelda-hint delivery = an
			# INVISIBLE NPC_0 v1 talk point, 8 and 4 off her centre. That is
			# spawn + (16, 16): sprite 411 is 32x32
			# (GameObjectData_Create.gml:763). Dialogue dk
			# "_Zelda_Hint" (obj 136 v1 is the invisible-anchor class; the
			# talk() hint override serves the overlay's _Zelda_Hint_Dialogue).
			if zv == 1 and SaveGame.quest_num == 1 \
					and RandoData.zelda_hint_active():
				var zh := NPC.make("NPC_0", _room_key(), 990, "_Zelda_Hint")
				zh.place_px(int(s.x) + 8, int(s.y) + 12)
				zh.z_index = 48
				zh.add_to_group("enemies")
				zh.add_to_group("spawned")
				add_child(zh)
			node = zn
		elif oname == "TorchA":
			var torch := Torch.new()
			torch.ver = int(s.ver)
			# GM spawn "_Lit" prop. An adventure may have a word there, which cannot be read as yes or no.
			torch.pre_lit = typeof(s.get("lit")) in [TYPE_BOOL, TYPE_INT, TYPE_FLOAT] and bool(s.lit)
			torch.BRIGHTNESS = int(s.get("brightness", 1))   # TorchA_init2.gml:5-10
			torch.base_material = _meta_or_null(current, "bgr1_material")
			torch.solid = player.solid                  # pedestal art snap
			torch.solid_w = player.solid_w
			torch.position = Vector2(int(s.x), int(s.y))
			torch.z_index = 20
			torch.add_to_group("enemies")   # shares the tick loop (ignition)
			torch.add_to_group("torches")   # rm_brightness contribution
			node = torch
		elif oname == "ReFaA":
			# the palace heal fairy (obj 199 "RestoreFairy") — was falling to
			# SpawnMarker (the user's "box", screenshot pass 2026-07-05)
			var fa := RestoreFairy.new()
			fa.place_px(int(s.x), int(s.y))
			fa.spawn_i = p_ord
			fa.room = p_room
			fa.add_to_group("enemies")      # shares the tick loop
			node = fa
		elif enemy_db.has(oname):
			var e := _with_row_data(_enemy_def(oname, int(s.ver)), s)
			var gen = _make_ai_enemy(oname, e, int(s.ver))  # faithful GML AI
			if gen == null:
				gen = EnemyFloat.make_generic(e)
			gen.solid = player.solid
			gen.solid_w = player.solid_w
			gen.solid_h = player.solid_h
			gen.drop_class = CombatData.drop_class(oname, int(s.ver))
			gen.add_to_group("enemies")
			_place_spawn(gen, int(s.x), int(s.y))
			node = gen
		elif ItemPickup.known(oname):
			# GameObject_create(xl, yt, obj, ver, dk_spawn): the row ver is the
			# instance ver every versioned payout reads (Item_update_1.gml:168-186
			# via dl_XP / get_jar_restore_dur) -- 20 authored ItmF0 ver 4 = 200 XP,
			# 18 ItmE0 ver 1 = full refill.
			var it := ItemPickup.make(oname, int(s.get("ver", 1)))
			it.scene_key = _room_key()   # GM keys spawn-state by room, not tile (shared-tile safe)
			it.spawn_i = p_ord   # R5 S1: host item persists by its AUTHORED ordinal
			it.rando_item_id = str(s.get("rando_item_id", ""))
			it.add_to_group("enemies")  # shares the tick loop
			it.place_px(int(s.x), int(s.y))
			# Item_update_vertical.gml: AUTHORED items fall too — GM has no
			# authored-vs-drop split; only "_RFAIRY" floats (Item_update_
			# vertical:1, Item_init_2:14-18). Playtest R1 defect 6: world PBags
			# hung mid-air. (SUPERSEDES the t7 R2-D11 "authored items keep
			# their data position" ruling.)
			DropFall.attach(it, player, 1)       # vspd = 1 (go_spawn_priorities.gml:49)
			it.own_place = it.rando_item_id == ""
			if int(ItemPickup.registry().get(oname, {}).get("hold", 0)) == 0:
				player.disguise_enabled = false      # GameObject_create.gml:71-78
			it.settle(player.solid, player.solid_w, player.solid_h)
			node = it
		elif oname == "LoDoA":
			var door := LockedDoor.new()
			door.ver = int(s.get("ver", 1))    # 1 keyed (keyhole art) / 2 switch
			door.solid = player.solid
			door.solid_w = player.solid_w
			door.solid_h = player.solid_h
			door.z_index = RenderLayers.GOB2
			door.scene_key = p_room      # dk_spawn: of the scene it came with, by its AUTHORED ordinal
			door.spawn_i = p_ord
			door.apply_extras(s.get("extras"))  # ver-2 _SideN switch gate / _RespawnNN
			door.add_to_group("enemies")  # ticked with player each frame
			door.place_px(int(s.x), int(s.y))
			node = door
		elif oname == "SpTrC" or oname == "FiRoA":
			# data_spin_trap.gml:11 -- always a PRIO row (data_spawn_3a(rm_name +
			# "_PRIO", ...)), so it is built at room start like every PRIO row.
			# SpinTrap.from_spawn forwards FiRoA to FireRope.make (which joins
			# Torch.FIRE_ROPE_GROUP); both set z RenderLayers.GOB2 (depth -16,
			# GameObjectB_init.gml:13-16), which _apply_spawn_z keeps (not a flyer).
			node = build_spin_trap(s, oname, player.solid, player.solid_w, player.solid_h)
		elif oname == "CrHoA":
			var ch := CrystalHolder.new()
			ch.dungeon = Player.current_dungeon
			ch.solid = player.solid
			ch.solid_w = player.solid_w
			ch.solid_h = player.solid_h
			if _soak_place_crystal and ch.dungeon > 0:      # SOAK TOOL: a finished palace
				Player.crystals |= 1 << (ch.dungeon - 1)
				print("SOAK_CRYSTAL preplaced palace %d" % ch.dungeon)
			ch.add_to_group("enemies")       # shared tick loop
			ch.place_px(int(s.x), int(s.y))
			node = ch
		elif oname == "ElevA":
			# Coordinate model (Elevator_init2.gml:4-5: xl = (x<<3)−ww_, yt = y<<3):
			# data_Elev-derived rows arrive pre-converted to PIXELS with an
			# exit_data key ("40"/"80"/"4080", or "" = GM _ExitData 0 decorative).
			# Rows WITHOUT the key are the bare data_spawn(196) mid-shaft shuttle
			# cages (rm_data_init_MazIs_A_2:132-147/263/399 — the only 4 in the
			# game): still CELL units, and GM runs NEITHER the decorative snap nor
			# exit registration for them (init2:13 false) — ridable, no transit.
			# (notes/ELEVATOR_GHOSTS_FIX.md; they were snapping beside Link.)
			var bare: bool = not s.has("exit_data")
			var ex_px: int = (int(s.x) << 3) if bare else int(s.x)
			var ey_px: int = (int(s.y) << 3) if bare else int(s.y)
			var elev := Elevator.make(ex_px, ey_px, str(s.get("exit_data", "")))
			elev.bare = bare
			for k in s.get("exit_rows", {}):
				elev.exit_rows[int(k)] = int(s.exit_rows[k])
			elev.silent = current_room == "_MazIs_F8"
			elev.solid = player.solid
			elev.solid_w = player.solid_w
			elev.solid_h = player.solid_h
			elev.add_to_group("enemies")     # shared tick loop
			elev.add_to_group("elevators")   # exit-landing lookup (Phase D)
			elev.init2(_exit_enter, player.cy())
			node = elev
		elif oname == "BubbA":
			# obj 55: ver-bit-flag bubble (Phase — BubbA overhaul). Most BubbA
			# are PRXM (handled by _make_regular_enemy); this covers any PRIO row.
			var bb := EnemyBubble.make(int(s.ver), int(s.get("dir", 0)), str(s.get("pal", "")))
			bb.solid = player.solid
			bb.solid_w = player.solid_w
			bb.solid_h = player.solid_h
			bb.add_to_group("enemies")
			_place_spawn(bb, int(s.x), int(s.y))
			node = bb
		elif oname in ["Moa_A", "GiruA", "MobyA", "Mau_A"]:
			var fl := EnemyFloat.make(oname, int(s.ver))
			fl.solid = player.solid
			fl.solid_w = player.solid_w
			fl.solid_h = player.solid_h
			fl.drop_class = CombatData.drop_class(oname, int(s.ver))
			fl.add_to_group("enemies")
			_place_spawn(fl, int(s.x), int(s.y))
			node = fl
		elif oname == "PushableRefresher":
			# obj 214: resets the room's push-block puzzle (tail slice)
			var prf := PushableRefresher.make(s)
			prf.scene_key = _room_key()   # GM keys spawn-state by room, not tile (shared-tile safe)
			prf.solid = player.solid
			prf.solid_w = player.solid_w
			prf.solid_h = player.solid_h
			prf.world_ref = world
			prf.bgr_material = _bgr_material(str(s.get("pal", "BGR1")))
			if prf.target_i >= 1 and prf.target_i <= _spawn_src.size():
				prf.target_row = _spawn_src[prf.target_i - 1]
			prf.add_to_group("enemies")
			prf.place_px(int(s.x), int(s.y))
			node = prf
		elif oname == "Challenge_SwitchB" and int(s.ver) in [1, 3, 4]:
			# obj 264: the pressure-plate consumer (ver 4 = MazIs waterfall, W4;
			# ver 2 has zero spawns — RESEARCH_EXTRACTOR_V2 §3.0)
			var chs := ChallengeSwitch.make(int(s.ver))
			chs.scene_key = _room_key()   # GM keys spawn-state by room, not tile (shared-tile safe)
			chs.spawn_i = p_ord
			chs.main_ref = self
			# read with the ROOM key — the components WRITE via _room_key();
			# the old scenes[idx] tile-key read never matched (W4 latent-bug fix)
			chs.complete = SaveGame.challenge_done(_room_key(), p_ord)
			if int(s.ver) == 3:
				# adopt the room's exit-0 doorway (data_exit open=0: starts shut)
				for ex in spawn_db.get("rooms", {}).get(current_room, {}).get("exits", []):
					if int(ex.get("num", -1)) == 0:
						chs.adopt_exit(str(ex.get("name", "")), Rect2(
							(int(ex.get("x", 0)) << 3), (int(ex.get("y", 0)) << 3),
							(int(ex.get("w", 2)) << 3), (int(ex.get("h", 4)) << 3)))
						break
			elif int(s.ver) == 1 and not chs.complete:
				# ver 1: a plain door stands here until the latch
				# (ver 4 must NOT spawn this — its row sits at (0,0))
				chs.locked_door = make_plain_door(int(s.x), int(s.y))
			chs.add_to_group("enemies")
			chs.place_px(int(s.x), int(s.y))
			node = chs
		elif oname == "Challenge_BlockConfiguration" and int(s.ver) == 2:
			# obj 261 ver 2: the PalcF_028 falling-block SHAPE-match watcher (W4)
			var bcw := ChallengeBlockConfig.make()
			bcw.scene_key = _room_key()
			bcw.spawn_i = p_ord
			bcw.world_ref = world
			bcw.complete = SaveGame.challenge_done(_room_key(), p_ord)
			bcw.add_to_group("enemies")
			bcw.place_px(int(s.x), int(s.y))
			node = bcw
		elif oname == "Challenge_Secret01":
			# obj 265 ver 1: stand-still-at-the-headstone ghost secret (Phase G).
			var sec := ChallengeSecret.make()
			sec.complete = SaveGame.challenge_done(_room_key(), p_ord)   # it walks again, without the bag
			sec.scene_key = _room_key()   # GM keys spawn-state by room, not tile (shared-tile safe)
			sec.spawn_i = p_ord
			sec.add_to_group("enemies")
			sec.place_px(int(s.x), int(s.y))
			node = sec
		elif oname == "Challenge_PushableMatching1":
			# obj 278: push the 4 bracelet blocks onto the marked cells -> the
			# block wall drops (Phase G; layout derived from the spawn Y).
			var pm := ChallengePushMatch.make()
			pm.bgr_material = _meta_or_null(current, "bgr3_material") if current != null else null
			pm.scene_key = _room_key()   # GM keys spawn-state by room, not tile (shared-tile safe)
			pm.spawn_i = p_ord
			pm.solid = player.solid
			pm.solid_w = player.solid_w
			pm.solid_h = player.solid_h
			pm.complete = SaveGame.challenge_done(_room_key(), p_ord)   # room-key read (W4 fix)
			pm.add_to_group("enemies")
			pm.place_px(int(s.x), int(s.y))
			node = pm
		elif oname == "BarrA":
			# obj 201: the Great-Palace crystal barrier (Phase G)
			var cb := CrystalBarrier.make()
			cb.solid = player.solid
			cb.solid_w = player.solid_w
			cb.solid_h = player.solid_h
			cb.scene_key = _room_key()   # GM keys spawn-state by room, not tile (shared-tile safe)
			cb.bgr2 = _meta_or_null(current, "bgr2_material")
			cb.add_to_group("enemies")     # shared tick loop
			cb.place_px(int(s.x), int(s.y))
			node = cb
		elif oname == "Barrier2":
			# obj 202: the Triforce wall
			var bw := BarrierWall.make()
			bw.scene_key = _room_key()
			bw.bgr2 = _meta_or_null(current, "bgr2_material")
			bw.bgr4 = _meta_or_null(current, "bgr4_material")
			bw.add_to_group("enemies")
			bw.place_px(int(s.x), int(s.y), player.solid, player.solid_w, player.solid_h)
			node = bw
		elif oname == "Backwall01":
			# obj 44: the PalcZ_011 rising lava wall (Phase G)
			var lw := Backwall.make(s, _meta_or_null(current, "bgr3_material") if current != null else null)
			lw.add_to_group("enemies")
			lw.place_px(int(s.x), int(s.y))
			node = lw
		elif Kakusu.CONFIG.has(oname):
			# Kakusu hidden critters (Phase F): shipped variants only; a
			# permanent per-save defeat keeps it gone.
			# R5 S1: Kakusu is class_d -> can be a host-donated row; key its
			# per-save defeat by the AUTHORED ordinal (p_ord == spawn_i unswapped;
			# the room as in kk.scene_key below; kakusu rows are host).
			if SaveGame.kakusu_defeated(_room_key(), p_ord):
				continue
			var kk := Kakusu.make(oname)
			kk.solid = player.solid
			kk.solid_w = player.solid_w
			kk.solid_h = player.solid_h
			kk.world_ref = world           # Kakusu005 torch-reward tile writes
			kk.scene_key = _room_key()   # GM keys spawn-state by room, not tile (shared-tile safe)
			kk.spawn_i = p_ord
			kk.drop_dist = int(s.get("distance", 128))     # Kakusu003_init2.gml:7-10
			kk.hint_z = gm_depth_z(143)                    # Kakusu001_init2.gml:14-18
			if current != null:
				for t in current.get_children():
					if t is TileMapLayer and str(t.name).contains("BG02"):   # depth 144
						kk.hint_layer = t
			kk.add_to_group("enemies")
			kk.place_px(int(s.x), int(s.y))
			node = kk
		elif oname == "PushA":                 # go_spawn_priorities makes them last
			if SaveGame.pushable_room(p_room, p_ord) == p_room:
				push_rows.append([s, p_room, p_ord])
			continue
		elif oname == "SwchB":
			# obj 212: floor pressure plate (Phase E)
			var pl := PressurePlate.make(s)
			pl.solid = player.solid
			pl.solid_w = player.solid_w
			pl.solid_h = player.solid_h
			pl.add_to_group("enemies")
			pl.add_to_group("plates")
			pl.place_px(int(s.x), int(s.y))
			node = pl
		elif oname == "SpStA":
			# obj 134: invisible stab statue — jar/ambush on a stab (Phase C)
			var stat := StabStatue.make(int(s.ver))
			stat.solid = player.solid
			stat.solid_w = player.solid_w
			stat.solid_h = player.solid_h
			if world != null:
				stat.break_tiles = world.break_tiles
			stat.add_to_group("enemies")
			stat.place_px(int(s.x), int(s.y))
			node = stat
		elif oname == "SpTrA":
			# obj 206: sliding spike ball, wall-to-wall w/ idle pauses (Phase B)
			var spa := SpikeTrap.make_slider(s, player.xl + (Player.WW >> 1),
				player.cy(), int(s.x), int(s.y))
			spa.solid = player.solid
			spa.solid_w = player.solid_w
			spa.solid_h = player.solid_h
			spa.add_to_group("enemies")
			spa.place_px(int(s.x), int(s.y))
			node = spa
		elif oname == "SpTrB":
			# obj 207: gravity roller, ledge-aware in ver 2 (Phase B)
			var spb := SpikeTrap.make_roller(s)
			spb.solid = player.solid
			spb.solid_w = player.solid_w
			spb.solid_h = player.solid_h
			spb.add_to_group("enemies")
			spb.place_px(int(s.x), int(s.y))
			node = spb
		elif oname == "Spawner_FallingBlock":
			# obj 130: rains FallingBlocks from above the camera (Phase A).
			var fbs := FallingBlockSpawner.new()
			fbs.solid = player.solid
			fbs.solid_w = player.solid_w
			fbs.solid_h = player.solid_h
			fbs.world_ref = world
			fbs.pal_material = _meta_or_null(current, "bgr1_material") if current != null else null
			var has_k14 := false
			for s2 in entry.get("spawns", []):
				if str(s2.get("obj", "")) == "Kakusu014":
					has_k14 = true
					break
			fbs.setup(int(s.ver), int(s.x), has_k14, player.solid_w << 3, s.get("extras"))
			fbs.place_px(int(s.x), int(s.y))
			fbs.add_to_group("spawners")
			node = fbs
		elif oname == "Tyell":
			# camouflaged launcher brick (Phase E). Manager cap is enforced across
			# the "tyells" group, so TyellManager rows are skipped below.
			# L4.2: the authored spawn _PI rides in (EastA_022 rows = BGR2 +
			# _Data01144, rm_data_init_East_A.gml:1500-1517; PalcG rows = BGR1,
			# Palc_G:732) — EnemyTyell tints the disguise tile AND its self-draw.
			var ty := EnemyTyell.make(int(s.ver), str(s.get("pal", "")))
			ty.solid = player.solid
			ty.solid_w = player.solid_w
			ty.solid_h = player.solid_h
			ty.add_to_group("enemies")
			ty.add_to_group("tyells")
			ty.place_px(int(s.x), int(s.y))
			node = ty
		elif oname == "TyellManager":
			continue                        # port Tyells self-coordinate (group cap)
		elif oname == "BlckB":
			# obj: static solid wall block (Phase D)
			var blk := BlockB.make(s)
			blk.solid = player.solid
			blk.solid_w = player.solid_w
			blk.solid_h = player.solid_h
			blk.bgr_material = _bgr_material(str(s.get("pal", "BGR4")))
			blk.chain_material = _bgr_material("BGR4")
			blk.add_to_group("enemies")     # shared tick (footprint write)
			blk.place_px(int(s.x), int(s.y))
			node = blk
		elif oname == "Balshot01":
			# obj 190: wall ball turret firing straight bolts (Phase D)
			var bs := EnemyBalshot.make(s)
			bs.solid = player.solid
			bs.solid_w = player.solid_w
			bs.solid_h = player.solid_h
			bs.bgr_material = _meta_or_null(current, "bgr1_material") if current != null else null
			bs.add_to_group("enemies")
			bs.place_px(int(s.x), int(s.y))
			node = bs
		elif oname == "SpikeTrapD":
			# obj: spike-bar that jabs out of a wall on a cadence (Phase D)
			var std := SpikeTrapD.make(s)
			# authored `_Depth` rows (the MazIs floor spikes, MazIs_A_2:966+):
			# SpikeTrapD_init2.gml:57 GO_depth_init(Spike_depth + 1) is
			# overwritten by GameObject_create.gml:132-135's row _Depth (160),
			# so the common _apply_spawn_z path places it (no tile slot sits
			# at 161, so 160 and 161 pick the same ladder z).
			std.solid = player.solid
			std.solid_w = player.solid_w
			std.solid_h = player.solid_h
			std.add_to_group("enemies")
			std.place_px(int(s.x), int(s.y))
			node = std
		elif oname == "Eyenocc":
			# obj 224: solid invulnerable puzzle-eye block; walks a scripted
			# waypoint path, one sequence per sword stab (Wave 5)
			var ey := Eyenocc.make(s, scenes[idx], spawn_i)
			ey.solid = player.solid
			ey.solid_w = player.solid_w
			ey.solid_h = player.solid_h
			ey.add_to_group("enemies")
			ey.place_px(int(s.x), int(s.y))
			node = ey
		elif oname == "SmasherTrap01":
			# obj 227: wall crusher - IDLE/DELAY/TELL/ATTACK cubic-ease slam (Wave 5)
			var sm := SmasherTrap.make(s)
			sm.solid = player.solid
			sm.solid_w = player.solid_w
			sm.solid_h = player.solid_h
			sm.bgr_material = _bgr_material(str(s.get("pal", "BGR1")))
			sm.add_to_group("enemies")
			sm.add_to_group("smashers")
			sm.place_px(int(s.x), int(s.y))
			node = sm
		elif oname == "PlatformRaft":
			# obj 257: the East_A sea raft (ferries the PC across open water,
			# data_Platform handler). GM gate (PlatformRaft_init_2:1): without
			# f.items & ITM_RAFT (4) the raft instance_destroy()s at init — it
			# never spawns. Raft item = ItmA2 (bit 4), obtainable in quest 1
			# (PalcC_017 PRIO row; item_pickup applies the bit). Batch 4 patch.
			if (Player.items & PlatformRaft.ITM_RAFT) == 0:
				continue
			var raft := PlatformRaft.make(s)
			raft.solid = player.solid
			raft.solid_w = player.solid_w
			raft.solid_h = player.solid_h
			raft.bgr_material = _bgr_material(str(s.get("pal", "BGR1")))
			raft.add_to_group("enemies")     # shared tick loop: moves + carries the PC
			raft.place_px(int(s.x), int(s.y))
			node = raft
		elif oname == "PlatformA":
			# obj 254: Maze-Island waypoint moving platform (one-way plank + gears).
			# ver-1 linear; carries the PC (platform_raft rider model + vertical).
			var pla := PlatformA.make(s)
			pla.solid = player.solid
			pla.solid_w = player.solid_w
			pla.solid_h = player.solid_h
			pla.add_to_group("enemies")      # shared tick loop: moves + carries the PC
			pla.place_px(int(s.x), int(s.y))
			node = pla
		elif oname == "Challenge_IntermittentPlatformSequence":
			# obj 262: rock platforms waving in/out of the shared solid grid
			# (writes value 1 while FULL). ver selects the table; timing is _CASE=3.
			var ips := ChallengeIntermittent.make(s)
			ips.solid = player.solid
			ips.solid_w = player.solid_w
			ips.solid_h = player.solid_h
			ips.main_ref = self
			ips.bgr_material = _meta_or_null(current, "bgr1_material") if current != null else null
			# init L401-407 large-room row shift: bottom-locked tall room adds rm_row0. This one
			# asks for g.rm_name, the room itself, not the scene shown
			var _ips_rows: int = player.solid_h
			if _ips_rows > 32 and (int(scene_view.get(scenes[idx], 1)) & 1):
				ips.row0 = _ips_rows - 32
			ips.add_to_group("enemies")      # shared tick loop (writes the grid)
			ips.place_px(int(s.x), int(s.y))
			node = ips
		elif SPAWNER_MAP.has(oname):
			var cfg: Array = SPAWNER_MAP[oname]
			var sp := Spawner.new()
			sp.kind = str(cfg[0])
			sp.emit_name = str(cfg[1])
			sp.child_cap = int(cfg[2])
			sp.interval = int(cfg[3])
			sp.emit_ver = int(s.ver)
			sp.facing_dir = -1 if int(s.ver) == 2 else 1   # Spawner_Bullet_init2: ver2 faces left
			sp.solid = player.solid
			sp.solid_w = player.solid_w
			sp.solid_h = player.solid_h
			sp.place_px(int(s.x), int(s.y))
			sp.add_to_group("spawners")
			# Drip-source 4-tile overdraw (Spawner_Drop_init2/_draw): the drop
			# spawner draws a mob-recolored 2x2 tile block over the room art.
			# scenes[idx] = the tiles-section key drip_overdraw.json is baked
			# under (== entry key at :4429). current_dungeon carries the S4
			# overlay (init2:32).
			if sp.kind == "drop":
				sp.setup_drip_overdraw(scenes[idx], s, Player.current_dungeon)
			node = sp
		else:
			var mk := SpawnMarker.new()
			mk.obj_name = str(s.obj)
			mk.set_meta("ver", int(s.get("ver", 1)))   # boot-line naming (N19)
			mk.position = Vector2(int(s.x), int(s.y))
			node = mk
		if node is GameObj:
			# per-spawn "_PI" palette: beats the data-table pal, loses to a
			# family-ctor override (GM data_spawn_3a -> init2 order)
			var sp := str(s.get("pal", ""))
			if sp in ["ORG", "RED", "BLU", "PUR"] and (node as GameObj).pal_override == "":
				(node as GameObj).pal_override = sp
			(node as GameObj).set_combat(oname, int(s.ver))   # BodyHB + react masks
			if s.has("variant"):
				EnemyVariant.apply(node, str(s.variant))
			(node as GameObj).take_create_dir(player)
			(node as GameObj).spawn_idx = p_ord               # area kill-memory key
			# R5 S1: a merged src class_b row persists to the SRC scene (pr != host)
			# so record_kill must not alias a same-ordinal host row. "" unswapped.
			(node as GameObj).persist_room = p_room if s.has("_pr") else ""
		if s.has("guard"):
			ItemGuard.dress(node, s, self)
		# DEV TOOL (debug-menu INS alignment): remember the authored data-spawn
		# row so the nudge readout/log can report authored-vs-current deltas.
		# Metadata only -- nothing on the gameplay path reads it.
		node.set_meta("dbg_spawn", {"i": spawn_i, "obj": oname,
			"ver": int(s.get("ver", 0)), "x": int(s.x), "y": int(s.y)})
		# GameObject_create.gml:84-116 update slot (R-B N4/F5): a GOB1 with no
		# free dl_gob1 slot is killed at create (state 0, return -4).
		if not GameObj.gm_slot_register(node, oname):
			node.free()
			continue
		_apply_spawn_z(node, oname, int(s.get("ver", 1)), s, s_dk)
		node.add_to_group("spawned")
		add_child(node)
	for r in push_rows:
		Pushable.spawn(self, player, r[0], r[1], r[2])
	for k in SaveGame.pushable_rooms:          # those that fell in from another room
		var at := str(k).rfind(":")
		var from := str(k).substr(0, at)
		var ord := int(str(k).substr(at + 1))
		if from == _room_key() or SaveGame.pushable_rooms[k] != _room_key() or _area_dead.has("%s|%d" % [from, ord]):
			continue
		var tile := str(spawn_db.get("rooms", {}).get(from, {}).get("tile", from))
		var rows: Array = spawn_db.get("tiles", {}).get(tile, {}).get("spawns", [])
		if ord >= 1 and ord <= rows.size() and str(rows[ord - 1].get("obj", "")) == "PushA":
			Pushable.spawn(self, player, rows[ord - 1], from, ord)
	# Maze-Island gold-slime reward statue (Cutscene_MoaiOpenMouth_1; task #208c).
	# data_spawn_cutscene(289,1,1,0) in rm_data_init_West_A.gml:1492 has no
	# extractor handler, so it's hand-dispatched here on the room id (the MKH
	# reveal precedent). Room _WestA_49 (tile WestA_019).
	if current_room == "_WestA_49" and player != null and world != null:
		var moai := MoaiReward.make(world.h, self)
		moai.add_to_group("enemies")           # shared tick loop (turn-in + rise)
		moai.add_to_group("spawned")
		add_child(moai)
		moai.place("_WestA_49", 0)
		moai.material = _meta_or_null(current, "bgr4_material") if current != null else null
		moai.z_index = gm_depth_z(223)
	if current_room == "_TownA_54" and world != null:     # data_spawn_cutscene(290), :1027
		var moai2 := CutsceneMoai2.new()
		moai2.setup(self, world.h, str(_exit_enter.get("name", "")))
		moai2.material = _meta_or_null(current, "bgr4_material")
		moai2.add_to_group("cutscenes_late")
		moai2.add_to_group("spawned")
		add_child(moai2)
	if ow_encounter_type == 4:                 # go_spawn_priorities.gml:136-145
		var enc_fa := RestoreFairy.new()
		enc_fa.place_encounter(player.solid, player.solid_w, player.solid_h)
		enc_fa.add_to_group("enemies")
		GameObj.gm_slot_register(enc_fa, "ReFaA")
		_apply_spawn_z(enc_fa, "ReFaA", 1)
		enc_fa.add_to_group("spawned")
		add_child(enc_fa)
	# R6b (g_Room_Start:1041-1062): per room-A entry, recompute each hint's
	# `_Hint<i>_Item_Found` in the recorder (self-gates on the hint lane)
	RandoData.refresh_hints_found()
	# #206: the --minigame debug lane — one gallery at the PC start of the
	# FIRST populated room (re-entering later rooms doesn't respawn it).
	_hard_boss = HardBoss.for_room(self) if HardMode.on() else null
	if _minigame_ver > 0 and player != null:
		var mg := MiniGameA.new()
		mg.setup(self, _minigame_ver, _minigame_case)
		mg.add_to_group("enemies")
		mg.add_to_group("spawned")
		add_child(mg)
		_minigame_ver = 0
	_room_start_light()
	_hide_unspawned()
	var _spwn := get_tree().get_nodes_in_group("spawners").size()
	# N19: `markers` = SpawnMarker placeholders (an unported object), each
	# named; `other` = the remaining non-enemy, non-spawner spawned nodes
	# (named by their authored row), which the old spawned - enemies -
	# spawners subtraction used to report as "markers".
	var _mk_names: Array = []
	var _oth_names: Array = []
	for n in get_tree().get_nodes_in_group("spawned"):
		if n.is_queued_for_deletion():
			continue
		if n is SpawnMarker:
			_mk_names.append("%s v%d" % [(n as SpawnMarker).obj_name, int(n.get_meta("ver", 1))])
		elif not n.is_in_group("enemies") and not n.is_in_group("spawners"):
			var dsp: Dictionary = n.get_meta("dbg_spawn", {})
			if not dsp.is_empty():
				_oth_names.append("%s v%d" % [str(dsp.obj), int(dsp.ver)])
			elif n.has_meta("dbg_name"):
				_oth_names.append(str(n.get_meta("dbg_name")))
			else:
				_oth_names.append(n.get_class() if n.get_script() == null
					else str(n.get_script().get_global_name()))
	print("SPAWNED enemies=%d spawners=%d markers=%d%s other=%d%s in %s" % [
		get_tree().get_nodes_in_group("enemies").size(),
		_spwn,
		_mk_names.size(),
		(" [" + ", ".join(_mk_names) + "]") if not _mk_names.is_empty() else "",
		_oth_names.size(),
		(" [" + ", ".join(_oth_names) + "]") if not _oth_names.is_empty() else "",
		scenes[idx]])


var _goto_edit: LineEdit


func _open_goto_prompt() -> void:
	if _goto_edit != null:
		return
	_goto_edit = LineEdit.new()
	_goto_edit.placeholder_text = "scene name (e.g. PalcA_012)"
	_goto_edit.position = Vector2(120, 120)
	_goto_edit.size = Vector2(240, 24)
	$UI.add_child(_goto_edit)
	_goto_edit.grab_focus()
	_goto_edit.text_submitted.connect(func(text: String):
		var q := text.strip_edges().to_lower()
		_goto_edit.queue_free()
		_goto_edit = null
		if q.is_empty():
			return
		for i in scenes.size():
			if scenes[i].to_lower().begins_with(q):
				_show_scene(i)
				return)
	_goto_edit.focus_exited.connect(func():
		if _goto_edit != null:
			_goto_edit.queue_free()
			_goto_edit = null)


## The debug texts and panel show only while the debug keys work. Switching the keys off
## also undoes what they left on, since no key could undo it any more.
var _debug_shown := true
func _sync_debug_keys() -> void:
	var on := DevFlags.keys_on()
	if on == _debug_shown:
		return
	_debug_shown = on
	_debug_menu.visible = on and not clean_hud
	label.visible = on and not clean_hud
	if on:
		return
	_debug_menu.close()
	hitbox_overlay.legacy = "--hitboxes" in OS.get_cmdline_user_args()
	dbg_light_override = -1
	if GameObj.engine_paused:
		_toggle_engine_pause()
	if GameObj.engine_speed != 1.0:
		_nudge_engine_speed(1.0)


func _process(delta: float) -> void:
	_sync_debug_keys()
	if _goto_edit != null:
		return  # typing in the goto prompt
	if player != null or ow_player != null:
		return  # camera is pinned to the actor in _physics_process (GM: the OW
				# view IS Link's position, ow_pc_xy — input must never pan it)
	if mode in [Mode.TITLE, Mode.FILE_SELECT, Mode.ADVENTURES, Mode.BOOT]:
		return  # B-room lanes own the camera; arrows are menu input
	var right := Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT)
	var left := Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT)
	var down := Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN)
	var up := Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP)
	var v := Vector2(
		(1.0 if right else 0.0) - (1.0 if left else 0.0),
		(1.0 if down else 0.0) - (1.0 if up else 0.0))
	var speed := 900.0 if Input.is_physical_key_pressed(KEY_SHIFT) else 300.0
	if DevFlags.keys_on():
		cam.position += v * speed * delta / cam.zoom.x
	_sync_surface_layers()


## F9 = "load the running file again". GM has one way into a file, FileSelect,
## and it rolls whatever puzzles the file still lacks before the first room
## (FileSelect_Step.gml:94-165). A run that was never saved has none on disk, so
## the live ones carry over; then the same file-start step + rng reset runs.
static func reload_run_like_file_start() -> String:
	var seqs := SaveGame.spell_sequences.duplicate(true)
	var hylian := SaveGame.spell_hylian.duplicate(true)
	var order := SaveGame.boulder_order.duplicate(true)
	var lines := SaveGame.boulder_dialogue.duplicate(true)
	var latches := {}
	for q in ["_Quest_Puzzles_Set", "_Target_Game_Order",
			"_Target_Game_Order_Set", "_Target_Game_Order_Reset"]:
		if SaveGame.quests.has(q):
			latches[q] = SaveGame.quests[q]
	var quest := SaveGame.quest_num
	var sc: String = Svc.save.load_run()
	if SaveGame.quest_num == quest:
		if SaveGame.spell_sequences.is_empty():
			SaveGame.spell_sequences = seqs
		if SaveGame.spell_hylian.is_empty():
			SaveGame.spell_hylian = hylian
		if SaveGame.boulder_order.is_empty():
			SaveGame.boulder_order = order
		if SaveGame.boulder_dialogue.is_empty():
			SaveGame.boulder_dialogue = lines
		for q in latches:
			if not SaveGame.quests.has(q):
				SaveGame.quests[q] = latches[q]
	var uses := false
	for k in FileSelect.USE_RANDO_SEED_KEYS:
		uses = uses or SaveGame.setting(k) > 0
	var file_seed := int(SaveGame.file_seeds.get(SaveGame.quest_num, 0)) if uses else 0
	SaveGame.file_start_puzzles(file_seed, uses)
	GmEngineRng.set_seed(file_seed)
	GmRandom.reset()
	GameObj.g_room_start_draws()     # rmB_NextLife, between the file and the room
	return sc


## The port's debug keys. None of them exists in the GM game, so they need the switch.
func _unhandled_key_input(e: InputEvent) -> void:
	if not DevFlags.keys_on():
		return
	var k := e as InputEventKey
	# plain keys only, like Input_GameTesting.gml:16: Ctrl is the attack button
	# and once for a press (keyboard_check_pressed)
	if k == null or not k.pressed or k.echo or k.ctrl_pressed or k.shift_pressed or k.alt_pressed:
		return
	match k.physical_keycode:
		KEY_F6:   # debug spawn (was Enter; Enter = the pause menu now)
			if current != null and current.get_meta("stats", {}).get("map", "") == "OvrwA_00":
				_enter_ow_mode(Vector2i(100, 95))
			else:
				_spawn_player()
		KEY_H:
			if hitbox_overlay != null:
				hitbox_overlay.legacy = not hitbox_overlay.legacy
		KEY_B:
			_spawn_bot()
		KEY_L:
			if player != null:  # debug: summon Shadow Lonk
				var sl := BossShadowLonk.new()
				sl.solid = player.solid
				sl.solid_w = player.solid_w
				sl.solid_h = player.solid_h
				sl.add_to_group("enemies")
				sl.add_to_group("boss")
				sl.add_to_group("spawned")
				sl.z_index = 49
				sl.place_px(player.xl + 80, player.yt)
				add_child(sl)
		KEY_K:
			Player.add_key()  # debug key grant (current dungeon)
		KEY_I:
			Player.skills = 3   # debug: grant all sword moves (downstab + upstab)
		KEY_TAB:
			_kb_tab_latch = true    # applied in _tick_side_scroll (contract §2)
		KEY_P:
			_learn_next_spell()   # debug: learn next spell (until wizards do it)
		KEY_F5:
			Svc.save.save_run(scenes[idx] if not scenes.is_empty() else "")
		KEY_F9:
			var sc := reload_run_like_file_start()
			if sc != "":
				_area_tick("LOAD")   # GM _C1: loading a file revives everything
				var i := scenes.find(sc)
				if i >= 0:
					_show_scene(i)
					_spawn_player()
		KEY_G:
			_open_goto_prompt()
		KEY_F11:                           # dev free camera (Escape = the quit box)
			_exit_ow_mode()
			_menus.drop_menu()
			if player != null:
				player.queue_free()
				player = null
				_apply_room_cam_limits()   # back to the bounded free camera
		KEY_DELETE:
			_toggle_engine_pause()         # freeze all graphics + sound (dev pause)
		KEY_PAGEUP:
			_nudge_engine_speed(0.25)      # engine speed +25% (up to 100%)
		KEY_PAGEDOWN:
			_nudge_engine_speed(-0.25)     # engine speed -25% (down to 25%)
		KEY_BRACKETLEFT:
			_show_scene(idx - 1)           # scene nav (moved off PgUp)
		KEY_BRACKETRIGHT:
			_show_scene(idx + 1)           # scene nav (moved off PgDn)
		KEY_F7:
			_debug_give_all_items()   # debug: grant every item (moved off O —
									  # O = the GM Options key, Create:53)
		KEY_F2:                       # F8 is the original's (Surface_Step.gml:95)
			if player != null:        # debug: full heal + magic restore (T is the magic button)
				Player.hp = Player.HP_MAX
				Player.mp = Player.MP_MAX
		KEY_HOME:
			_take_screenshot()
		KEY_0:
			_show_overworld()         # (moved off O, which now grants all items)
		KEY_KP_ADD:
			cam.zoom *= 2.0
		KEY_BACKSLASH:
			if _debug_menu != null:
				_debug_menu.toggle_menu()      # debug button panel
		KEY_EQUAL:
			if _debug_menu != null:
				_debug_menu.toggle_mouse()     # debug mouse crosshair + coords
		KEY_MINUS, KEY_KP_SUBTRACT:
			cam.zoom *= 0.5
		KEY_F12:
			var img := get_viewport().get_texture().get_image()
			img.save_png("user://shot.png")
			print("saved user://shot.png")


## Debug (press O): grant every inventory item. Bits are read straight from the
## items.json registry so this stays correct if the item table changes.
func _debug_give_all_items() -> void:
	ItemPickup.known("")                       # force the static registry to load
	var mask := 0
	for v in ItemPickup._registry.values():
		mask |= int(v.get("bit", 0))
	Player.items |= mask
	print("DEBUG: granted all items (mask 0x%X)" % mask)


# --- in-game debug menu (DebugMenu overlay) -----------------------------------
# Equipment ("ITEMS": raft/hammer/glove/... tools) vs quest items ("QItm": the
# story/collectible items). Masks computed from the items.json registry by type.
const _EQUIP_ITEM_TYPES := ["_CANDLE", "_GLOVE", "_RAFT", "_BOOTS", "_FLUTE",
	"_CROSS", "_HAMMER", "_BRACELET", "_RFAIRY", "_MASK", "_BOOK", "_MEAT",
	"_SHIELD", "_RING", "_PENDANT", "_SWORD", "_ALLKEY", "_FEATHER"]
const _QUEST_ITEM_TYPES := ["_NOTE", "_MIRROR", "_TROPHY", "_FLOWER", "_CHILD",
	"_BOTTLE", "_MAP1", "_MAP2", "_MELODY"]


func _item_bit_mask(types: Array) -> int:
	ItemPickup.known("")                          # ensure the registry is loaded
	var m := 0
	for e in ItemPickup._registry.values():
		if str(e.get("type", "")) in types:
			m |= int(e.get("bit", 0))
	return m


## Spawn a pickup in the 16-px tile in front of Link; on Link where a wall fills that tile.
func _debug_spawn_item(obj: String) -> void:
	if player == null:
		return
	var it := ItemPickup.make(obj)
	it.spawn_i = -1                               # not consumed-tracked (debug spawn)
	it.add_to_group("enemies")                    # shares the tick/collect loop
	it.add_to_group("spawned")                    # cleared on the next scene load
	var mid := player.xl + (Player.WW >> 1)
	var ahead := mid + 16 * player.x_scale
	it.place_px((mid if player.collide_solid_grid(ahead, player.yt + 8) else ahead) - 4, player.yt)
	add_child(it)


## DebugMenu button dispatch. Plays "_Sword_Beam" when a button ADDS/activates,
## "_StrikeEnemy" when it REMOVES something from Link.
func debug_action(id: String) -> void:
	if player == null and id in ["HEART", "MAG", "PBAG", "KEY"]:
		return
	var removed := false
	match id:
		"INV":
			Player.debug_invincible = not Player.debug_invincible
			removed = not Player.debug_invincible
		"VIEW":
			if hitbox_overlay != null:      # INS tab: toggle the hitbox overlay
				hitbox_overlay.visible = not hitbox_overlay.visible
		"REFILL":
			Player.hp = Player.HP_MAX
			Player.mp = Player.MP_MAX
		"ATKUP":
			Player.atk_level = mini(9, Player.atk_level + 1)
		"MAGUP":
			Player.level_mag = mini(9, Player.level_mag + 1)
		"LIFUP":
			Player.level_lif = mini(9, Player.level_lif + 1)
		"STABUP":
			Player.skills ^= 2                     # bit2 = upstab (toggle on/off)
			removed = (Player.skills & 2) == 0
		"STABDOWN":
			Player.skills ^= 1                     # bit1 = downstab (toggle on/off)
			removed = (Player.skills & 1) == 0
		"QITM":
			Player.items |= _item_bit_mask(_QUEST_ITEM_TYPES)
		"NQITM":
			Player.items &= ~_item_bit_mask(_QUEST_ITEM_TYPES)
			removed = true
		"ITEMS":
			var eq := _item_bit_mask(_EQUIP_ITEM_TYPES)
			if Player.items & 4:                   # bit4 = RAFT already held -> remove all equipment
				Player.items &= ~eq
				removed = true
			else:
				Player.items |= eq
		"HEART":
			_debug_spawn_item("ItmB0")             # heart container
		"MAG":
			_debug_spawn_item("ItmB1")             # magic container
		"PBAG":
			_debug_spawn_item("ItmF0")             # P-bag (+50 xp)
		"KEY":
			_debug_spawn_item("ItmD0")             # key
	Svc.audio.play("_StrikeEnemy" if removed else "_Sword_Beam")


# --- INS tab: hitbox picking + realtime object info ---------------------------
# Non-combat "object" scripts (items, torches, doors, decor, puzzle pieces).
const _OBJECT_SCRIPTS := ["item_pickup.gd", "torch.gd", "locked_door.gd",
	"elevator.gd", "spawner.gd", "arena_gate.gd", "restore_fairy.gd",
	"pushable.gd", "pressure_plate.gd", "crystal_holder.gd", "crystal_barrier.gd",
	"platform_raft.gd", "smasher_trap.gd", "stab_statue.gd", "spike_trap.gd",
	"spike_trap_d.gd", "block_b.gd", "falling_block.gd", "backwall.gd",
		"moai_reward.gd"]


func _script_file(n) -> String:
	return n.get_script().resource_path.get_file() if n != null and n.get_script() != null else ""


## The click-priority bucket for a node: "npc" / "object" / "enemy".
func _pick_kind(n) -> String:
	if n is NPC:
		return "npc"
	if _script_file(n) in _OBJECT_SCRIPTS \
			or n.is_in_group("gates") or n.is_in_group("spawners") or n.is_in_group("elevators"):
		return "object"
	if n is GameObj:
		return "enemy"
	return "object"


## A node's clickable hitbox rect (world space). Prefers the real body_box().
func _obj_rect(n) -> Rect2:
	if n == player and player != null:
		return Rect2(player.xl, player.yt, Player.WW, Player.HH)
	if n.has_method("body_box"):
		var r: Rect2 = n.body_box()
		if r.size.x > 0:
			return r
	if n is Node2D:
		var p: Vector2 = (n as Node2D).position
		return Rect2(p - Vector2(4, 4), Vector2(22, 26))   # generous default for click-picking
	return Rect2()


## Pick the object under the debug mouse: priority link > enemy > npc > object >
## terrain. Returns a pick dict {kind, node?/cell?} or null.
func debug_pick_at(at := Vector2.INF):
	var w := at
	if w == Vector2.INF:
		if cam == null:
			return null
		w = cam.get_global_mouse_position()
	if player != null and _obj_rect(player).has_point(w):
		return {"kind": "link", "node": player}
	var all := get_tree().get_nodes_in_group("enemies")
	for e in all:
		if _pick_kind(e) == "enemy" and _obj_rect(e).has_point(w):
			return {"kind": "enemy", "node": e}
	for e in all:
		if e is NPC and _obj_rect(e).has_point(w):
			return {"kind": "npc", "node": e}
	for grp in ["enemies", "gates", "spawners", "elevators", "goc", "beams"]:
		for n in get_tree().get_nodes_in_group(grp):
			if _pick_kind(n) == "object" and _obj_rect(n).has_point(w):
				return {"kind": "object", "node": n}
	return {"kind": "terrain", "cell": Vector2i(int(w.x) >> 3, int(w.y) >> 3)}


## Live, per-frame info for a pick dict, as [header, "key: value", ...] (the INS
## tab lays the fields out in a 3-column grid, refreshed every frame).
func debug_object_info(pick) -> Array:
	var kind := str(pick.get("kind", ""))
	if kind == "terrain":
		var c: Vector2i = pick.get("cell", Vector2i.ZERO)
		var solid := false
		if player != null and not player.solid.is_empty():
			var gi := c.y * player.solid_w + c.x
			solid = gi >= 0 and gi < player.solid.size() and (player.solid[gi] & 1) != 0
		return ["TERRAIN",
			"cell: %d,%d" % [c.x, c.y], "px: %d,%d" % [c.x << 3, c.y << 3],
			"solid: %s" % str(solid)]
	var n = pick.get("node")
	if not is_instance_valid(n):
		return [kind.to_upper() + " (freed)"]
	if n == player:
		var beh := int(player.behavior)
		return ["LINK",
			"pos: %d,%d" % [player.xl, player.yt],
			"cell: %d,%d" % [player.xl >> 3, player.yt >> 3],
			"facing: %s" % ("R" if player.x_scale > 0 else "L"),
			"hp: %d/%d" % [Player.hp, Player.HP_MAX],
			"mp: %d/%d" % [Player.mp, Player.MP_MAX],
			"atk: %d" % Player.atk_level,
			"beh: %s" % (_BEHAVIOR_NAMES[beh] if beh >= 0 and beh < _BEHAVIOR_NAMES.size() else str(beh)),
			"state: %s" % str(_PC_STATE_NAMES.get(int(player.state), player.state)),
			"hspd: %d" % player.hspd, "vspd: %d" % player.vspd,
			"iframes: %s" % str(player.get("iframes_timer"))]
	var out := [kind.to_upper() + " " + _script_file(n)]
	for p in ["xl", "yt", "cur_hp", "max_hp", "dstate", "facing", "hspd", "vspd",
			"stun_timer", "hurt_cd", "counter", "z_index", "is_lit", "obj_name"]:
		var v = n.get(p)
		if v != null:
			out.append("%s: %s" % [p, str(v)])
	return out


# --- INS tab alignment tool (dev): nudge + authored-vs-current readout + log --


## GameObject_create(px, py, LoDoA, 3): the door that opens when its owner says so.
func make_plain_door(px: int, py: int) -> LockedDoor:
	var d := LockedDoor.new()
	d.ver = 3
	d.solid = player.solid
	d.solid_w = player.solid_w
	d.solid_h = player.solid_h
	d.z_index = RenderLayers.GOB2
	d.add_to_group("enemies")
	d.add_to_group("spawned")
	d.place_px(px, py)
	GameObj.gm_slot_register(d, "LoDoA")
	add_child(d)
	return d


## Move a picked object by (dx, dy) px. Updates the REAL position fields the
## same way place_px does (xl/yt AND position together) so collision and draw
## follow. Elevators shift their cage anchor. Works for any node pick (doors, items, enemies, NPCs, Link).
func debug_nudge(pick, dx: int, dy: int) -> void:
	if not (pick is Dictionary):
		return
	var n = pick.get("node")
	if n == null or not is_instance_valid(n) or not (n is Node2D):
		return
	if n.get("xl") != null:
		n.set("xl", int(n.get("xl")) + dx)
	if n.get("yt") != null:
		n.set("yt", int(n.get("yt")) + dy)
	(n as Node2D).position += Vector2(dx, dy)
	var acc: Vector2i = n.get_meta("dbg_nudge") if n.has_meta("dbg_nudge") else Vector2i.ZERO
	n.set_meta("dbg_nudge", acc + Vector2i(dx, dy))


## One-line identity + delta readout for a node pick: scene (+room key when it
## differs), obj+ver, spawn index, current (xl,yt), authored data-spawn (x,y),
## delta from authored, and the accumulated nudge. "" for terrain/freed picks.
func debug_align_info(pick) -> String:
	if not (pick is Dictionary):
		return ""
	var n = pick.get("node")
	if n == null or not is_instance_valid(n) or not (n is Node2D):
		return ""
	var meta: Dictionary = n.get_meta("dbg_spawn") if n.has_meta("dbg_spawn") else {}
	var obj := str(meta.get("obj", ""))
	if obj == "":
		var on = n.get("obj_name")
		obj = str(on) if on != null and str(on) != "" else _script_file(n)
	if n == player:
		obj = "LINK"
	var ver_v = meta.get("ver", n.get("ver"))
	var si_v = meta.get("i", n.get("spawn_i"))
	if si_v == null or (si_v is int and int(si_v) < 0):
		var sx = n.get("spawn_idx")
		if sx != null and int(sx) >= 0:
			si_v = sx
	var scene := scenes[idx] if not scenes.is_empty() and idx >= 0 and idx < scenes.size() else "OW"
	var key := _room_key()
	var cur_x := int(n.get("xl")) if n.get("xl") != null else int((n as Node2D).position.x)
	var cur_y := int(n.get("yt")) if n.get("yt") != null else int((n as Node2D).position.y)
	var out := "scene=%s" % scene
	if key != scene:
		out += " key=%s" % key
	out += " obj=%s ver=%s spawn_i=%s cur=(%d,%d)" % [obj,
		str(ver_v) if ver_v != null else "-",
		str(si_v) if si_v != null and int(si_v) >= 0 else "-",
		cur_x, cur_y]
	if meta.has("x"):
		var ax := int(meta.x)
		var ay := int(meta.y)
		out += " auth=(%d,%d) delta=(%+d,%+d)" % [ax, ay, cur_x - ax, cur_y - ay]
	else:
		out += " auth=(?,?)"
	var acc: Vector2i = n.get_meta("dbg_nudge") if n.has_meta("dbg_nudge") else Vector2i.ZERO
	if acc != Vector2i.ZERO:
		out += " nudge=(%+d,%+d)" % [acc.x, acc.y]
	return out


## LOG button: append the readout line (timestamped) to alignment_log.txt in
## shot_dir() (same place the HOME-key shots land, so the log sits
## beside its screenshots) and echo it to stdout. Creates folder+file if absent.
func debug_align_log(pick) -> void:
	var info := debug_align_info(pick)
	if info == "":
		return
	var line := "%s %s" % [Time.get_datetime_string_from_system(), info]
	var dir := shot_dir()
	DirAccess.make_dir_recursive_absolute(dir)
	var path := dir + "/alignment_log.txt"
	var f := FileAccess.open(path, FileAccess.READ_WRITE)
	if f == null:
		f = FileAccess.open(path, FileAccess.WRITE)
	if f != null:
		f.seek_end()
		f.store_line(line)
		f.close()
	print("ALIGN ", line)


## --inputscript=<file> (40p digest helper, game-cli.md): deterministic timed
## input playback. Each line `frame,bitmask` sets GameInput.force_held at that
## physics frame (NES bits R=1 L=2 D=4 U=8 B=64 A=128; press/release edges
## derive from mask CHANGES, game_input.gd:94-98). bitmask 0 releases the
## override (held falls back to the real keyboard — 0 in a digest). `#`
## comments and blank lines allowed. Frame 0 = the first physics tick.
func _load_input_script(path: String) -> void:
	var fi := FileAccess.open(path, FileAccess.READ)
	if fi == null:
		print("INPUTSCRIPT open FAILED: ", path)
		return
	while not fi.eof_reached():
		var ln := fi.get_line().strip_edges()
		if ln == "" or ln.begins_with("#"):
			continue
		var parts := ln.split(",")
		if parts.size() >= 2:
			_inscript[int(parts[0])] = int(parts[1])
	print("INPUTSCRIPT %s: %d events" % [path, _inscript.size()])


## --statedump=<ms> (40p digest helper, game-cli.md): periodic JSON dumps of
## the full debug state into shot_dir()/statedump_NNN.json. Runs until the
## process quits — bound the run with --frames= (headless-safe: no rendering
## involved). With --screenshot armed, the screenshot block writes paired
## <name>_NN.json files on the shot cadence instead of this loop.
func _statedump_loop() -> void:
	var dir := shot_dir()
	DirAccess.make_dir_recursive_absolute(dir)
	var wait := maxi(1, int(round(statedump_ms * 60.0 / 1000.0)))
	var n := 0
	while is_inside_tree():
		for wf in wait:
			await get_tree().physics_frame
		if not is_inside_tree():
			return
		var sn := "OW"
		if not scenes.is_empty() and idx >= 0 and idx < scenes.size():
			sn = scenes[idx]
		var st := _dump_debug_state(sn, "")
		var jf := FileAccess.open("%s/statedump_%03d.json" % [dir, n],
			FileAccess.WRITE)
		if jf != null:
			jf.store_string(JSON.stringify(st, "\t"))
			jf.close()
		print("STATE_DUMPED %03d" % n)
		n += 1


## Where pictures, state dumps and the alignment log go: the repo's screenshots/ folder when
## the game runs from its project, the user folder when it is an exported one.
static func shot_dir() -> String:
	if OS.has_feature("editor"):
		return ProjectSettings.globalize_path("res://").path_join("../screenshots").simplify_path()
	return ProjectSettings.globalize_path("user://screenshots")


## Debug (press HOME): save a PNG of the current view to shot_dir().
## Name: <session#>_<scene>_link_x<xl>_y<yt>_<dup#>.png -- session# counts
## every shot this run; dup# counts shots taken at the exact same scene+position.
var _shot_count := 0
var _shot_spots := {}

func _take_screenshot() -> void:
	var scene_name := "OW"
	if not scenes.is_empty() and idx >= 0 and idx < scenes.size():
		scene_name = scenes[idx]
	var lx: int = player.xl if player != null else 0
	var ly: int = player.yt if player != null else 0
	_shot_count += 1
	var spot := "%s_x%d_y%d" % [scene_name, lx, ly]
	var dup := int(_shot_spots.get(spot, 0)) + 1
	_shot_spots[spot] = dup
	var dir := shot_dir()
	DirAccess.make_dir_recursive_absolute(dir)
	var base := "%d_%s_link_x%d_y%d_%d" % [_shot_count, scene_name, lx, ly, dup]
	# dump the game state NOW (this frame) so the .json matches the .png exactly
	var state := _dump_debug_state(scene_name, base + ".png")
	var jf := FileAccess.open("%s/%s.json" % [dir, base], FileAccess.WRITE)
	if jf != null:
		jf.store_string(JSON.stringify(state, "\t"))
		jf.close()
	await RenderingServer.frame_post_draw    # capture a fully-rendered frame
	var img := get_viewport().get_texture().get_image()
	var err := img.save_png("%s/%s.png" % [dir, base])
	print("SCREENSHOT+LOG -> ", base, "  (png ", ("ok" if err == OK else "err %d" % err), ")")


# --- debug state dump (paired with each HOME screenshot) ----------------------
const _BEHAVIOR_NAMES := ["IDLE", "WALK1", "WALK2", "WALK3", "CROUCH", "DAMAGE",
	"STAB_DOWN", "STAB_UP", "DRAWBACK", "STAB_STAND", "STAB_CROUCH", "HOLD1", "HOLD3", "HOLD5"]
const _PC_STATE_NAMES := {-1: "NULL", 0: "SPAWN", 1: "NORMAL", 16: "RESCUE", 224: "DROWN", 255: "DEAD"}
const _SPELL_NAMES := {1: "SHIELD", 2: "JUMP", 4: "LIFE", 8: "FAIRY", 16: "FIRE",
	32: "REFLECT", 64: "ENIGMA", 128: "THUNDER", 256: "SUMMON"}
const _DSTATE_NAMES := ["NORMAL", "EXPLODE", "DROP"]


## Decode a bitmask into the list of set flag-names (mask dict = bit -> name).
func _decode_bits(value: int, names: Dictionary) -> Array:
	var out := []
	for bit in names:
		if value & int(bit):
			out.append(names[bit])
	return out


## The owned inventory as readable item names (bits from the items.json registry).
func _decode_items(value: int) -> Array:
	ItemPickup.known("")
	var out := []
	for name in ItemPickup._registry:
		var b := int(ItemPickup._registry[name].get("bit", 0))
		if b and (value & b):
			var t := str(ItemPickup._registry[name].get("type", ""))
			out.append("%s(%s)" % [name, t])
	return out


## Generic per-node state: script type + position + whatever combat/AI props exist.
func _node_state(n: Node) -> Dictionary:
	var s := {}
	s["type"] = n.get_script().resource_path.get_file() if n.get_script() != null else n.get_class()
	if n is Node2D:
		s["pos"] = [int((n as Node2D).position.x), int((n as Node2D).position.y)]
	for prop in ["xl", "yt", "cur_hp", "max_hp", "dstate", "dead", "facing", "x_scale",
			"sub_state", "state", "kind", "stun_timer", "hurt_cd", "timer",
			"counter", "hspd", "vspd", "z_index", "opened", "is_lit", "obj_name"]:
		var v = n.get(prop)
		if v != null:
			if prop == "dstate" and v is int and v >= 0 and v < _DSTATE_NAMES.size():
				s[prop] = _DSTATE_NAMES[v]
			else:
				s[prop] = v
	return s


func _dump_debug_state(scene_name: String, png_name: String) -> Dictionary:
	var d := {}
	d["screenshot"] = png_name
	d["timestamp"] = Time.get_datetime_string_from_system()
	d["frame"] = Engine.get_physics_frames()
	d["engine_speed"] = GameObj.engine_speed         # PgUp/PgDn dev speed (1.0 = normal)
	d["engine_paused"] = GameObj.engine_paused       # DEL freeze active

	# ---- player ----
	if player != null:
		var beh := int(player.behavior)
		var st := int(player.state)
		d["player"] = {
			"pos": [player.xl, player.yt],
			"cell": [player.xl >> 3, player.yt >> 3],
			"facing": "right" if player.x_scale > 0 else "left",
			"behavior": _BEHAVIOR_NAMES[beh] if beh >= 0 and beh < _BEHAVIOR_NAMES.size() else beh,
			"state": _PC_STATE_NAMES.get(st, st),
			"ogr": player.ogr,
			"hspd": player.hspd, "vspd": player.vspd, "hspd_dir": player.hspd_dir,
			"hp": Player.hp, "hp_max": Player.HP_MAX,
			"mp": Player.mp, "mp_max": Player.MP_MAX,
			"lives": Player.lives, "xp": Player.xp, "atk_level": Player.atk_level,
			"palaces_done": Player.palaces_done,
			"skills": Player.skills,
			"skills_decoded": _decode_bits(Player.skills, {1: "DOWNSTAB", 2: "UPSTAB"}),
			"items_raw": Player.items,
			"items": _decode_items(Player.items),
			"spells_learned": _decode_bits(Player.spells_learned, _SPELL_NAMES),
			"spells_active": _decode_bits(Player.spells_active, _SPELL_NAMES),
			"spell_queued": _SPELL_NAMES.get(spell_ready, spell_ready),
			"current_dungeon": Player.current_dungeon,
			"keys_this_dungeon": Player.key_count(),
			"keys_by_dungeon": Player.keys_by_dungeon,
			"pc_lock": player.pc_lock, "dead_flag": player.dead_flag,
			"is_fairy": player.is_fairy,
			"control1_timer": player.control1_timer,
			"entry_walk": player.entry_walk,
			"spell_flash_timer": player.spell_flash_timer,
			"hold_item_timer": player.hold_item_timer,
		}
		var ift = player.get("iframes_timer")
		if ift != null:
			d["player"]["iframes_timer"] = ift

	# ---- area / camera / lighting ----
	d["area"] = {
		"scene": scene_name, "scene_idx": idx,
		"map_size_px": _current_map_size_px(),
		"dark_class": _dark_class, "rm_brightness": rm_brightness,
		"had_boss": _had_boss,
		"cam_pos": [int(cam.position.x), int(cam.position.y)] if cam != null else [],
		"cam_zoom": [cam.zoom.x, cam.zoom.y] if cam != null else [],
		"music_theme": _music_theme,
		"view_lock_boss_x": _vlb_x,
		"catchup_state": GmView.catchup_state,
	}

	# ---- HUD-facing values (what the on-screen HUD is showing) ----
	d["hud"] = {
		"hearts": "%d/%d" % [Player.hp, Player.HP_MAX],
		"magic": "%d/%d" % [Player.mp, Player.MP_MAX],
		"lives": Player.lives,
		"keys": Player.key_count() if Player.current_dungeon > 0 else 0,
		"magic_key": (Player.items & Player.MAGIC_KEY_BIT) != 0,
	}

	# ---- enemies / world objects (the "enemies" tick group holds them all) ----
	var ens := []
	for e in get_tree().get_nodes_in_group("enemies"):
		if e.is_in_group("boss"):
			continue                         # bosses get the richer section below
		ens.append(_node_state(e))
	d["enemies"] = ens
	d["enemy_count"] = ens.size()

	# ---- bosses (with the shared director/seal state) ----
	var bosses := []
	for b in get_tree().get_nodes_in_group("boss"):
		var bs := _node_state(b)
		if "director" in b and b.director != null:
			var dir = b.director
			bs["director"] = {
				"state": dir.st, "view_locked": dir.view_locked,
				"arena_x": dir.arena_x, "arena_xl": dir.arena_xl, "arena_xr": dir.arena_xr,
				"ground_y": dir.ground_y, "start_timer": dir.start_timer,
			}
		bosses.append(bs)
	if not bosses.is_empty():
		d["bosses"] = bosses

	# ---- other object groups worth a quick roll-up ----
	for grp in ["gates", "spawners", "elevators", "goc", "beams"]:
		var arr := []
		for n in get_tree().get_nodes_in_group(grp):
			arr.append(_node_state(n))
		if not arr.is_empty():
			d[grp] = arr

	# ---- debug mouse cursor (when the `=` overlay is on) ----
	if _debug_menu != null and _debug_menu.mouse_visible:
		var msp: Vector2 = _debug_menu.get_local_mouse_position()   # on-screen (matches the crosshair)
		var mwp := cam.get_global_mouse_position() if cam != null else Vector2.ZERO   # world/area
		d["debug_mouse"] = {
			"screen": [int(msp.x), int(msp.y)],
			"area": [int(mwp.x), int(mwp.y)],
		}

	return d


## Current scene's pixel size (from the scene meta), as [w, h].
func _current_map_size_px() -> Array:
	if current != null and current.has_meta("map_size_px"):
		var v: Vector2i = current.get_meta("map_size_px")
		return [v.x, v.y]
	return []

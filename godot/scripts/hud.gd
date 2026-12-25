class_name HUD
extends Control
## Zelda II status strip — GM HUD_Draw geometry + the North-Palace reference
## screenshot. Three columns, two rows each:
##   MAGIC:  [spell readout]          LIFE: [lives icon ×N]     LEVELS: [ATK][MAG][LIF]
##           [M] [magic cells]              [L] [life cells]            [XP 0000/0050 ♥]
## Meters draw fill (525 white stretched + modulated) → 8px container cells →
## head cap "M"/"L" (GM HUD_Draw order). Real extracted GM sprites in assets/ui/
## normalized to rendered colors (#FCFCFC / #2038EC). The head tiles keep their
## GM blue FRAME — it is the bar's left wall + header outline (R2-D5; the old
## recolor stripped it, leaving a bare glyph).
##
## UI campaign Phase 2. GM UNITS (session 30): 1 container = 32 hp = one 8px
## cell (get_stat_max = cont_cnt * 32, f_init.gml:76). Start 3 containers = 96,
## cap 9 = 288. Colors measured from the reference: white #FCFCFC, life-red
## #D82800, blue #2038EC. Numbers render through UIFont (spr_Font1 + drop-shadow).
##
## It draws in the world canvas, like GM's (HUD_Draw, a Draw event at depth
## -264, HUD_Create.gml:8): main puts it on the view every frame, the screen
## shake and the post-process passes reach it, and what GM draws at -273 and
## nearer (falling rocks, rising bubbles) passes in front.

## Strip top below viewYT; the rows sit at view y HUD_YOFF1 = 4 (g_Create.gml:1138)
## and 4 + 8 + 1 (HUD_Create.gml:21-22).
const STRIP_YT := 2.0

const METER_H := 8
const CELL := 8
const HP_PER_CELL := 32          # GM 32/container
const WHITE := Color("#FCFCFC")
const HP_FILL := Color("#D82800")   # measured GM life-red
const MP_FILL := Color("#FCFCFC")   # GM C_WHT1 (magic fill reads white)

const _SPRITES := {
	"fill": "res://assets/ui/spr_1x1_WHT_0.png",
	"cont_hp": "res://assets/ui/spr_HUD_life_container_0.png",
	"cont_mp": "res://assets/ui/spr_HUD_magic_container_0.png",
	"head_hp": "res://assets/ui/spr_stat_meter_head_life_0.png",
	"head_mp": "res://assets/ui/spr_stat_meter_head_magic_0.png",
	"icon_atk": "res://assets/ui/spr_Menu_Sword_icon_1a_0.png",
	"icon_mag": "res://assets/ui/spr_menu_bottle_icon_0.png",
	"icon_lif": "res://assets/ui/spr_Menu_Heart_icon_1a_0.png",
	"lives": "res://assets/ui/spr_Lives_icon_0.png",
	"keys": "res://assets/ui/spr_Key_icon_0.png",
}
static var _tex := {}

## Options "HUD STATE" ladder (global.HUD_state, g_Create.gml:470-472):
## 0 = no HUD, 1 = OG info only, 2 = + lives count + dungeon key count.
## Default 2; the Options OTHER page writes it (W4).
static var hud_state := 2


func _ready() -> void:
	z_index = RenderLayers.HUD
	position = Vector2(0, STRIP_YT)
	size = Vector2(480, 40)
	for k in _SPRITES:
		if not _tex.has(k):
			_tex[k] = Palette.recolored(_SPRITES[k], Palette.GUI1)


func _process(_dt: float) -> void:
	queue_redraw()


func _t(k: String) -> Texture2D:
	return _tex.get(k)


func _num(x: float, y: float, text: String, col: Color = WHITE) -> void:
	UIFont.draw(self, x, y, text, col)


## One meter: head cap at (x,y), then ceil(vmax/16) container cells (8px stride)
## over the value fill (GM HUD_Draw order: fill, cells, head).
func _meter(x: float, y: float, head_key: String, cont_key: String, val: int, vmax: int, fill_col: Color) -> void:
	var cells := int(ceil(vmax / float(HP_PER_CELL)))
	var cx := x + CELL
	var fill := _t("fill")
	if fill != null and val > 0:
		# clip to the container row's interior: the cell sprites have an open
		# right column, so an unclipped full fill pokes past the last outline
		var fw := clampi(ceili(val * CELL / float(HP_PER_CELL)), 0, cells * CELL - 1)
		draw_texture_rect(fill, Rect2(cx, y + 1, fw, METER_H - 2), false, fill_col)
	var cont := _t(cont_key)
	if cont != null:
		for i in cells:
			draw_texture(cont, Vector2(cx + i * CELL, y))
	var head := _t(head_key)
	if head != null:
		draw_texture(head, Vector2(x, y))


func _icon(x: float, y: float, key: String) -> void:
	var t := _t(key)
	if t != null:
		draw_texture(t, Vector2(x, y))


func _draw() -> void:
	if hud_state == 0:
		return                       # HUD_state 0: HUD will NOT draw
	# GM group offsets (HUD_Create): 32 columns total → X_BASE = (view_w−256)/2
	# = 112 @ 480; MP group at X_BASE, HP at +88, XP/levels at +176. The wide
	# spacing gives the spell readout ~10 chars before the LIFE column.
	var vw := get_viewport_rect().size.x
	# NO background band: GM's HUD_Draw renders glyphs straight over the
	# world (HUD floats at viewXL()+offsets, HUD_Step:1-3). The "black band"
	# in palaces is the room's own background; outdoors the sky shows
	# through (screenshot pass 2026-07-05, UI plan addendum A1).
	var x0 := floorf((vw - 256.0) / 2.0)
	var col_mag := x0
	var col_life := x0 + 88.0
	var col_lvl := x0 + 176.0
	var yt := 2.0
	var yb := 11.0

	# --- MAGIC column: spell readout (top) + M meter (bottom) ---
	if hud_state >= 2:                         # SpellQueued_can_draw (HUD_Step.gml)
		_spell_readout(col_mag, yt)
	_meter(col_mag, yb, "head_mp", "cont_mp", Player.mp, Player.MP_MAX, MP_FILL)

	# --- LIFE column: lives (top) + keys (dungeons only) + L meter ---
	# lives + keys are the HUD_state>=2 extras (g_Create.gml:472; Keys_can_draw
	# = HUD_state>=2 && g.dungeon_num, HUD_Step:119)
	if hud_state >= 2:
		draw_texture_rect(_t("lives"), Rect2(col_life, yt, -8, 8), false)      # drawn mirrored
		_num(col_life + 8, yt, "*%d" % Player.lives)
		# Magic Key shows "*A" (:34-36); count is the CURRENT dungeon's
		if Player.current_dungeon > 0:
			_icon(col_life + 40, yt, "keys")
			var kt := "*A" if (Player.items & Player.MAGIC_KEY_BIT) \
				else "*%d" % Player.key_count()
			_num(col_life + 48, yt, kt)
	_meter(col_life, yb, "head_hp", "cont_hp", Player.hp, Player.HP_MAX, HP_FILL)

	# --- LEVELS / XP column ---
	# top: level icons from XP_X + 8, 24 px apart, digit 8 px after the icon
	var lvls := [["icon_atk", Player.atk_level], ["icon_mag", Player.level_mag], ["icon_lif", Player.level_lif]]
	for i in lvls.size():
		var lx := col_lvl + 8.0 + i * 24.0
		_icon(lx, yt, str(lvls[i][0]))
		_num(lx + 8, yt, str(lvls[i][1]))
	# bottom: XP current/next, then the stat that threshold belongs to
	_num(col_lvl, yb, "%04d/%04d" % [Player.xp, _xp_next()])
	var nk := next_icon()
	if hud_state >= 2 and nk != "":
		_icon(col_lvl + 73.0, yb, nk)          # NextLevel_X, HUD_Create.gml


## HUD_Step.gml:8-32: the first of ATK, MAG, LIF whose threshold is f.xpNext.
static func next_icon() -> String:
	for i in 3:
		if Player.xp_next_for(i) == Player.xp_next:
			return ["icon_atk", "icon_mag", "icon_lif"][i]
	return ""


func _xp_next() -> int:
	# GM HUD "NEXT" = f.xpNext (the min reachable threshold; recomputed on level-up)
	return Player.xp_next


## [body, shadow] of the 2-slot font under each palette the readout uses.
## dg_PI_SEQ row 4 = SPELL_PC3, PC1, PC2, PC1 (p_init.gml:1061-1064); the two
## indicators are permutations of PI_GUI1 (p_Room_Start.gml:315-316): "BWRG..."
## puts B in the W slot and R in the B slot, "RBWG..." R and W.
const FLASH_COLS := [
	[Color("#2038EC"), Color("#FCFCFC")], [Color("#3CBCFC"), Color("#24188C")],
	[Color("#FCFCFC"), Color("#A8E4FC")], [Color("#3CBCFC"), Color("#24188C")],
]
const UNAFFORDABLE_COLS := [Color("#2038EC"), Color("#D82800")]
const FUTILE_COLS := [Color("#D82800"), Color("#FCFCFC")]


## [text, colours] of the spell readout (HUD_Step.gml:43-82): the queued spell,
## or for 32 frames after a cast the one just cast; [] colours = the menu palette.
static func spell_label(ready: int, flash: int) -> Array:
	var bit := 0
	if Player.spells_learned != 0:
		if ready != 0:
			bit = ready
		elif flash > 0 and not Player.spell_history.is_empty():
			bit = int(Player.spell_history.back())
	if bit == 0:
		return ["...", []]
	return [PauseMenu.spell_name(bit), FLASH_COLS[(flash - 1) & 3] if flash > 0 \
		else spell_indicator(ready)]


## mod_IndicateSpellUnaffordable / mod_IndicateSpellActive (both default 1), the
## HUD's and the pause menu's: not enough magic, or already active.
static func spell_indicator(bit: int) -> Array:
	if Player.mp - Player.spell_cost(bit) < 0:
		return UNAFFORDABLE_COLS
	return FUTILE_COLS if (Player.spells_active & bit) else []


func _spell_readout(x: float, y: float) -> void:
	var mn: Node = get_tree().current_scene
	if mn == null or not ("spell_ready" in mn):
		return
	_icon(x, y, "icon_mag")
	var lab := spell_label(mn.spell_ready, mn.spell_ready_flash)
	if lab[1].is_empty():
		_num(x + 8, y, lab[0])
	else:
		UIFont.draw_2slot(self, x + 8, y, lab[0], lab[1][0], lab[1][1])


## The HUD "BOSS" divergence bar is GONE (Phase 4, BOSS_CHAIN_PLAN §6.13):
## GM has no HUD boss bar — the boss draws its own vertical 8-unit bar
## in-world (BossDirector.draw_hp_bar).

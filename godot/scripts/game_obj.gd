class_name GameObj
extends Node2D
## Shared NES byte-physics base for the player and all GameObjects, ported
## from the GML helpers (abs8b/byte_to_int/updateX/updateY/GO_update_cs_1/
## solid_clip_correction/csBtm_qual_oneway).
##
## Conventions:
##  - positions are integer bbox top-left (xl, yt)
##  - hspd/vspd are bytes; bit 7 = sign. Horizontal is 4.4 fixed point.
##    Vertical: PC uses whole px/frame (update_y2); GOs use 4.4 (step_y_44).
##  - cs bits: 1 right, 2 left, 4 ground, 8 ceiling
##  - ogr: 0 grounded, 1 jumped, 2 fell
##  - solid grid: 8px cells; value = solid_type (1 solid, 2 one-way, ...)

# Collision-sensor component (step 6b): owns the dg_CS_OFF point offsets, the
# one-way flag and the cs bitmask; these properties forward so every family's
# `x.cs_top = ...` assignment and every `cs & 4` read is unchanged.
var sensors := CSSensors.new()
var cs_top: Array:
	get: return sensors.cs_top
	set(v): sensors.cs_top = v
var cs_btm: Array:
	get: return sensors.cs_btm
	set(v): sensors.cs_btm = v
var cs_rgt: Array:
	get: return sensors.cs_rgt
	set(v): sensors.cs_rgt = v
var cs_lft: Array:
	get: return sensors.cs_lft
	set(v): sensors.cs_lft = v
## one-way qualification: GOs compare vspd>>4 (4.4), the PC compares whole vspd
var oneway_uses_vsub: bool:
	get: return sensors.oneway_uses_vsub
	set(v): sensors.oneway_uses_vsub = v

var xl := 0
var yt := 0

## 4.4 motion component (step 6a): velocity bytes + sub-pixel accumulators
## live in Motion44; these properties forward so every call site keeps its
## `hspd`/`vspd` byte math unchanged.
var motion := Motion44.new()
var hspd: int:
	get: return motion.hspd
	set(v): motion.hspd = v
var hspd_sub: int:
	get: return motion.hspd_sub
	set(v): motion.hspd_sub = v
var vspd: int:
	get: return motion.vspd
	set(v): motion.vspd = v
var vspd_sub: int:
	get: return motion.vspd_sub
	set(v): motion.vspd_sub = v
var vspd_grav: int:
	get: return motion.vspd_grav
	set(v): motion.vspd_grav = v

var cs: int:
	get: return sensors.cs
	set(v): sensors.cs = v
## cs_btm_inst: the solid object he stands on (as of his last floor test), or null.
var btm_inst: GameObj:
	get: return sensors.btm_inst if is_instance_valid(sensors.btm_inst) else null
	set(v): sensors.btm_inst = v
var ogr := 2
var y_change := 0

## Solid objects (g.dl_solid_inst): platforms, push blocks, falling blocks, smasher traps, Ganon.
static var solid_insts: Array = []
static var ganon1: GameObj = null       # instance_exists(Ganon1)
static var temp_solid := {}             # dg_RmTile_TempSolid: grid index -> true
var solid_type := 0            # 0 not solid, 1 solid, 2 only from above
var solid_box := Rect2i()      # its BodyHB, set at the moments the original sets it

var solid: PackedInt32Array
var solid_w := 0
var solid_h := 0
var liquid: PackedInt32Array
var spike: PackedInt32Array
var break_tiles: PackedInt32Array

static var _mob_mats := {}

# --- enemy vitals (Health component, step 6c): the dl_HP-style numbers + the
# damage-feedback timers live in Health; these properties forward so every
# combat-resolution site keeps its `cur_hp`/`stun_timer` unchanged.
var health := Health.new()
var max_hp: int:
	get: return health.max_hp
	set(v): health.max_hp = int(own.get("hp", v))
var cur_hp: int:
	get: return health.cur_hp
	set(v): health.cur_hp = v
var xp_award: int:
	get: return health.xp_award
	set(v): health.xp_award = int(own.get("xp", v))
var hurt_cd: int:      # per-swing cooldown so one stab hits once
	get: return health.hurt_cd
	set(v): health.hurt_cd = v

## Apply sword damage; returns true when it kills.
func hurt(dmg: int) -> bool:
	if hurt_cd > 0:
		return false
	hurt_cd = 16
	cur_hp -= dmg
	GameAudio.play("_StrikeEnemy")
	# No XP here: GM's only kill payout is state_DROP_step.gml:12-18 at the
	# DROP end (death_tick / boss_death_tick); damage_gob.gml never pays.
	return cur_hp <= 0

## update_EF11.gml: with the stun count comes the spot it is drawn at (update_draw_xy), so
## what moves after it in its script is drawn one step behind its hitbox (main._pump).
var drawn_at := Vector2.INF

## can_draw_self: every frame begins with it off (g_Step_A2.gml:7) and the thing's own udp
## script sets it, so a step without update_EF11 shows nothing. Off until the first one
## (init_vars_draw_1a.gml).
var can_draw := false

func vitals_tick() -> void:
	health.tick()
	can_draw = true
	udp()
	pal_flash()
	drawn_at = Vector2(xl, yt)


## update_EF11.gml:8-13, GO_udp_1 and the thing's own scr_udp: the sprite, frame, flips and
## parts it is drawn with are fixed here, in the middle of its step. Override it, store them
## in `udp_*` members and let _draw read only those; what its script changes later in the step
## shows on the next picture. No step (paused, off screen) keeps the last ones.
func udp() -> void:
	pass


## What the draw script tests before it draws the body.
func udp_shown() -> bool:
	return can_draw and (dstate == DState.NORMAL or death_body_visible())


## `timer` as a udp script reads it: a dying thing counts its death with the same variable
## (damage_gob.gml, state_EXPLODE_step.gml).
func gm_timer(t: int) -> int:
	return t if dstate == DState.NORMAL else death_timer


## update_EF11.gml:9-18: a stun cycles the four flash palettes, else what the thing's own
## udp set.
func pal_flash() -> void:
	var t := stun_timer if stun_timer > 0 else warn
	Palette.flash(self, Palette.flash_phase(t) if t > 0 else udp_flash())
	if warn > 0:
		warn -= 1


## Frames it flashes for the port's own reasons: before an added attack, or healed (EnemyVariant).
var warn := 0


## The flash phase its udp script leaves in palidx_base; -1 = its own palette.
func udp_flash() -> int:
	return -1


## Vitals land through the LIVE stat ladders (task #203 R4b): the port's
## baked values are DL_HP/DL_XP_DEFAULT members at the GM tier (enemy defs
## record the hp_idx/xp_idx), so the remap reproduces GM's
## `hp = dl_HP[HP_IDX]` indirection — identity when no rando tables are
## loaded, and GM literals that never lived on a ladder (Ganon2's 9) pass
## through untouched.
func set_vitals(hp_val: int, xp_val: int) -> void:
	set_vitals_default(StatTables.remap_hp(hp_val), StatTables.remap_xp(xp_val))


## The dl_HP_DEFAULT lane: ShadowLonk (ShadowBoss_init2:14) and Ganon3
## (Ganon3_init2:73) read the DEFAULT ladder — their vitals are rando-IMMUNE
## (and Boss_HPBar_udp:16-19 sizes their bars from DEFAULT for the same
## reason, which follows automatically from max_hp staying vanilla).
func set_vitals_default(hp_val: int, xp_val: int) -> void:
	health.set_vitals(int(own.get("hp", hp_val)) if hp_val > 0 else hp_val, int(own.get("xp", xp_val)))


## What the adventure says about this object (Balance.of): it wins over the tables and over what the code sets
## later on. Empty in the original.
var own := {}
var own_of := ""                              # "IrKnA:2", what it is looked up under


func set_own(nm: String, ver: int) -> void:
	own_of = "%s:%d" % [nm, ver]
	own = Balance.of(nm, ver)
	if own.is_empty():
		return
	if own.has("hp") and health.max_hp > 0 and health.max_hp != own.hp:
		health.max_hp = own.hp
		health.cur_hp = own.hp
	xp_award = xp_award
	attack_level = attack_level
	drop_class = drop_class
	if own.has("speed") and "walk_hspd" in self:
		set("walk_hspd", own.speed)


# ===================== GM-faithful sprite draw =========================
## GM draw model (GO_udp_1 + draw_sprite_): sprites draw at the object's CENTRE
## anchor (x = xl + ww/2, y = yt + hh/2) minus the sprite's own origin, and
## xScale = facing_dir mirrors the art ABOUT THE ANCHOR. The port used to draw
## top-left at (xl, yt) and flip about the placement width, which slid any
## wider-than-body art off its hitbox and reversed facing.

## Half placement dims for the draw anchor -- subclasses with `ww`/`hh` vars are
## picked up automatically; fall back to 8x8 (16px body).
func _anchor() -> Vector2:
	var w: int = get("ww") if get("ww") != null else 16
	var h: int = get("hh") if get("hh") != null else 16
	return Vector2(w >> 1, h >> 1)


## update_draw_xy.gml DRAW_YOFF: an enemy's picture sits 1 px under the object itself
## (GameObjectB_init.gml:5-8); the kinds below set it back to 0 in their init scripts.
const NO_DRAW_YOFF := ["Ache01", "Atta01", "Backwall01", "Balshot01", "Blaze01", "Boon01",
	"BubbA", "Ganon2", "Kakusu012", "Kakusu014", "MagnA", "Ra__A", "Snaraa", "Tyell", "Wheep"]
var draw_y := 0


## Draw `tex` the GM way, in local space: anchored at the placement centre using
## the sprite's origin (from sprites_meta), mirrored about the anchor when
## `flip` (facing left = GM xScale -1). `off` = extra anchor offset in px.
## `vflip` mirrors vertically about the anchor (GM yScale -1; arm overlays).
func draw_gm(tex: Texture2D, flip: bool, off := Vector2.ZERO, vflip := false,
		on: CanvasItem = self) -> void:
	if tex == null:
		return
	var nm := tex.resource_path.get_file().trim_suffix(".png")
	nm = nm.substr(0, nm.length() - 2)     # "spr_X_0" -> "spr_X"
	var m := SpriteMeta.info(nm)
	var ox := int(m[2])
	var oy := int(m[3])
	if int(m[0]) == 0:                     # unknown sprite: centre it
		ox = tex.get_width() >> 1
		oy = tex.get_height() >> 1
	var a := _anchor() + off + Vector2(0, draw_y)
	if flip or vflip:
		on.draw_set_transform(Vector2(a.x * 2.0 if flip else 0.0,
			a.y * 2.0 if vflip else 0.0), 0.0,
			Vector2(-1 if flip else 1, -1 if vflip else 1))
	on.draw_texture(tex, Vector2(a.x - ox, a.y - oy))
	if flip or vflip:
		on.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


# ===================== BodyHB combat shape (GM dg_BODY_HB) =============
## Every object's combat hitbox is a table row [xoff, yoff, w, h, r]; the box is
## anchored at (xl+xoff, yt+yoff). r>0 means a circle (radius r about that point).
var body_hb_idx := 0
var react_sword := 255         # dg react_sword mask (low byte damage / >>8 solid / >>24 self)
var react_proj := 0            # dg react_proj mask (projectiles incl. the sword beam)
var react_thunder := 0         # THN token (0 immune / 1 all-HP / 2 -$32 / 3 -$02 Thunderbird)
var react_spell := 0           # ENIGMA token "ReactEnigma" (GO_set_prop_values.gml:19-20);
							   # 0 immune, else transform target (update_spell_effects.gml:90-105).
							   # Shipped roster carries only 0 or 1 (2/3 legs dead) -> Bot_A husk.
var attack_level := 1:         # contact-damage tier (dl_ENEMY_DAMAGE index)
	set(v): attack_level = int(own.get("attack", v))
var touch_drain := 0           # dl_XP_DRAIN index: a touch drains experience
## Set by Main on scene load: palace scenes use the dungeon mob palettes.
static var dungeon_scene := false
## DEL-key engine pause (dev tool, NOT the pause menu). When true, Main's game
## tick early-returns and the self-ticking decorations (clouds, item pickups,
## dialogue typewriter) freeze — but the DebugMenu + HitboxOverlay keep running,
## so the hitbox viewer stays live for a paused screenshot. Global static so the
## few nodes that tick outside Main's loop can read it.
static var engine_paused := false
## PgUp/PgDn engine speed (0.25 .. 1.0). Applied by lowering the physics tick rate
## (this sim is frame-based, so Engine.time_scale -- a delta scaler -- does nothing;
## fewer ticks/sec is what actually slows it). Read by the SPEED label + HOME dump.
static var engine_speed := 1.0
## Scene-name prefix ("EastA", "PalcG", ...) for GM g.area_name overrides.
static var area_prefix := ""
## HALLOWEEN `_mob_pal` room qualification (p_Room_Start.gml:189-192 splice
## over the PI_MOB rows) — set per populate by Main, read by apply_mob_palette.
static var halloween_town_mob := false
## GM g.counter1: the GLOBAL per-frame cadence counter — gcounter1=(gcounter1+1)&
## 255 every gameplay frame (update_game_timers.gml:54), RESET to 0 on room entry
## (g_Room_Start.gml:1014), frozen while a pause menu freezes the sim. GM keys
## most enemy animation off this so same-type enemies flap in LOCKSTEP (GOB_udp_1
## reads g.counter1&mask; Bago/Lowder/Moby/Leever/Bagin/Boggnipp, Geru/Moblin/
## Grunt/Zora/Aruroda/Wheep/Moa/Geldarm...). Main owns the tick (increments once
## per non-frozen side-scroll frame; resets: _swap into a non-overworld room =
## g_Room_End.gml:7-10, goto_title = g_Room_Start.gml:1012-1014; boot value
## 255 = g_Create.gml:230). Enemies read
## GameObj.gcounter1 for the GM-global animation reads; per-instance timers that
## GM keeps per-instance (Wosu counter&1, Atta window, Bot roll) STAY per-instance,
## and bosses (SINGLETONS) keep their own reset-at-spawn instance `counter1`
## proxies (named counter1, so this global is `gcounter1` to avoid the shadow).
static var gcounter1 := 255
## g.timer_b: the slow clock of update_game_timers.gml:1-13. It wraps every 21 frames
## (timer_b_DURATION1 20) and never starts over with a room.
static var timer_b := 20


## One step of it; true on the frame it wraps.
static func step_timer_b() -> bool:
	timer_b -= 1
	if timer_b < 0:
		timer_b = 20
		return true
	return false
## GM g.counter0 (g_Step.gml:24): +1 & 255 on EVERY frame that passes
## can_update_frame (!app_paused) -- above the quit/options/change-room/menu
## gates, so it runs under pause, dialogue and the fall scene. main.gd
## advances it right after the DEL (app-pause) gate. GM never resets it:
## g_Create.gml:229 counter0 = 255 is its only other write.
static var gcounter0 := 255
## Non-empty: an init2/area palette override that beats the combat.json one.
var pal_override := ""
## GM RESPAWN_TYPE (RSPa..RSPd = 0..3): 0 once-ever, 1/4 free respawn,
## 2 stays dead for the connected-area visit, 3 fresh every room entry.
var respawn_type := 2
## Index of this instance's row in the scene's spawn list (-1 = not a data
## spawn, e.g. spawner-emitted — GM gives those no dk_spawn either).
var spawn_idx := -1
## R5 S1 scene-rando: the persist scene for this spawn's kill memory. "" = the
## host room (_room_key(), the default). A MERGED src class_b row carries its
## SRC scene here so record_kill can't alias a same-ordinal host enemy.
var persist_room := ""


## Look up this object's combat data (BodyHB row + react masks + palette) by
## name+version. The GM palette (data_go_prop2 PIa..PId) overrides any hand-set
## one, and picks the dungeon variant inside palaces.
## GM OBJVER (GameObject_create.gml:25-26 `_OBJ_NAME + hex_str(ver)`): the
## dm_go_prop key stem, e.g. "MoblA01" -- what `<OBJVER>_REFLECT_Vulnerable<n>`
## (:92-101) is looked up under. Set by set_combat; "" until then.
var combat_objver := ""


## hex_str.gml, one-argument form: (v & $FFFFFFFF) as uppercase hex, 0 -> "00",
## an odd digit count gets one leading "0" (:39-42) -> ver 1 = "01", ver 10 =
## "0A", ver $123 = "0123".
static func hex_str(v: int) -> String:
	v &= 0xFFFFFFFF
	if v == 0:
		return "00"
	var r := "%X" % v
	if r.length() & 1:
		r = "0" + r
	return r


func set_combat(nm: String, ver: int) -> void:
	combat_objver = nm + hex_str(ver)
	set_own(nm, ver)
	var o := CombatData.obj(nm, ver)
	if o.is_empty():
		return
	body_hb_idx = int(o.get("body_hb", 0))
	react_sword = int(o.get("react_sword", 255))
	react_proj = int(o.get("react_proj", 0))
	react_thunder = int(o.get("react_thun", 0))
	react_spell = int(o.get("react_enigma", 0))   # ENIGMA ReactEnigma column
	if not own.is_empty():
		_own_reactions()
	attack_level = int(o.get("atk_lvl", 1))
	touch_drain = maxi(0, int(o.get("xp_drain", 0)))
	set_cs_row(int(o.get("cs_off", 0)))
	if o.get("respawn") != null:
		respawn_type = int(o.get("respawn"))   # GM GO_set_prop_values
	# area/init2 overrides (GM runs init2 AFTER the data palette) win here, over an adventure's colour too:
	# those kinds (Blaze, Bubble, Blooby, BoBoA, ...) stay as GameMaker has them (ruling 2026-12-25)
	var pal = pal_override if pal_override != "" else own.get("colour", o.get("pal"))
	if pal != null and str(pal) in ["ORG", "RED", "BLU", "PUR"]:
		apply_mob_palette(str(pal), dungeon_scene)


func _own_reactions() -> void:
	if own.has("sword"):
		react_sword = 255 if own.sword else 0
	for e in [["beam", 1], ["fire", 2]]:       # the high byte is what such a shot bounces off
		if own.has(e[0]):
			react_proj = react_proj & ~(e[1] | e[1] << 8) | (e[1] if own[e[0]] else 0)
	react_thunder = int(own.get("thunder", react_thunder))


## setCSOffsets.gml: the wall, floor and ceiling sensors of dg_CS_OFF row `idx`.
func set_cs_row(idx: int) -> void:
	var r: Array = CombatData.cs_row(idx)
	if r.size() < 16:
		return
	cs_top = [Vector2i(r[0], r[1]), Vector2i(r[2], r[3])]
	cs_btm = [Vector2i(r[4], r[5]), Vector2i(r[6], r[7])]
	cs_rgt = [Vector2i(r[8], r[9]), Vector2i(r[10], r[11])]
	cs_lft = [Vector2i(r[12], r[13]), Vector2i(r[14], r[15])]


## World-space combat box (GM update_body_hb). Circles -> bounding square.
func body_box() -> Rect2:
	var r: Array = CombatData.body_hb(body_hb_idx)
	if int(r[4]) > 0:
		var rad := int(r[4])
		return Rect2(xl + int(r[0]) - rad, yt + int(r[1]) - rad, rad * 2, rad * 2)
	if int(r[2]) == 0 and int(r[3]) == 0:
		return Rect2(xl, yt, 16, 16)          # no table row -> sane default
	return Rect2(xl + int(r[0]), yt + int(r[1]), int(r[2]), int(r[3]))


## collide_pc_body / collide_pc_sword.gml: `me` (BodyHB) against one of Link's boxes.
## A row with a radius is a circle (rectInCirc.gml), and `me` the square round it.
func _box_hit(me: Rect2, box: Rect2) -> bool:
	if not me.intersects(box):
		return false
	var rad := int(CombatData.body_hb(body_hb_idx)[4])
	if rad <= 0 or me.size.x != rad * 2:
		return true
	var c := me.position + Vector2(rad, rad)
	return c.distance_squared_to(c.clamp(box.position, box.end)) < rad * rad


# ===================== combat core (phase 3) ==========================
## Enemy reaction state, ported from the GM hit pipeline. (stun_timer lives in
## the Health component -- forwarded below; STUN_DURATION1=48.)
var stun_timer: int:
	get: return health.stun_timer
	set(v): health.stun_timer = v
var hspd_pushback := 0         # byte; overrides hspd and decays 1/frame (GOB_update_1)
var _sword_latch := false      # one hit per continuous sword overlap (cs&32)
var _shot_latch := false       # the same for Link's shots (cs&64)

const STUN_ENEMY := 48
const PUSHBACK_GO := 12


## GOB_update_1: while pushed, hspd is forced to hspd_pushback and it decays
## toward 0 by 1/frame (byte math). Call each tick BEFORE the enemy's own
## horizontal movement; returns true while a pushback is active (AI should skip).
func pushback_tick() -> void:
	if hspd_pushback == 0:
		return
	hspd = hspd_pushback
	if hspd_pushback & 128:
		hspd_pushback = (hspd_pushback + 1) & 255   # negative -> toward 0
	else:
		hspd_pushback = (hspd_pushback - 1) & 255


## set_go_hspd_pushbback: apply a signed-byte pushback, DOUBLED if already stunned.
func set_pushback(amount_signed: int) -> void:
	if stun_timer > 0:
		hspd_pushback = (amount_signed << 1) & 255
	else:
		hspd_pushback = amount_signed & 255


## damage_gob.gml (verbatim order): stun_timer = STUN_DURATION1 (48,
## init_vars_go_2a.gml:2), hp -= dmg; a kill zeroes hspd_pushback (the caller
## runs die_start = update_kill_count + _EnemyDeath + EXPLODE); otherwise, unless
## the PC is STAB_DOWN, pushback_pc_and_go(id) with its defaults
## (pushback_pc_and_go.gml: g.control1_timer = Pushback_DURATION 24
## (PC_init.gml:351) + pushback_pc(_INST.x, 4); the GO shoved 12 away by
## `_INST.x >= pc.x`, doubled if already stunned -- set_pushback). _StrikeEnemy
## always plays (:30). `go_x` = the GM instance x (centre) the pushback keys on.
## Returns true if this killed the enemy. (The boss HPBar flash :26-29 is
## BossDirector's own hp-drop watcher.) Ancestors 151/203/200 (:3-6) never
## reach here: Item / FaBlA / CrHoA are not THUNDER/sword targets in the port.
func damage_gob(dmg: int, player, go_x: int) -> bool:
	stun_timer = STUN_ENEMY
	cur_hp -= dmg
	GameAudio.play("_StrikeEnemy")
	if cur_hp <= 0:
		hspd_pushback = 0
		return true  # XP awarded at the end of the DROP phase (death_tick)
	if player != null and player.behavior != Player.Behavior.STAB_DOWN:
		var pc_cx: int = player.xl + (Player.WW >> 1)
		var go_dir := 1 if go_x >= pc_cx else -1
		set_pushback((PUSHBACK_GO * go_dir) & 255)
		player.pushback(go_x, 4)
		player.control1_timer = 24
	return false


## PC sword hit -> damage_gob (GOB_body_collide_pc_sword). `my_cx` = enemy body
## centre x (pushback direction). Returns true if this killed the enemy.
func damage_from_sword(dmg: int, player, my_cx: int) -> bool:
	return damage_gob(dmg, player, my_cx)


## GM placement dims (ww, hh) of a port node: a `ww`/`hh` property, else the
## script's WW/HH constants, else the 16x16 default _anchor() uses.
static func gm_dims(n: Object) -> Vector2i:
	var dw = n.get("ww")
	var dh = n.get("hh")
	if dh is Callable:                       # Link's height depends on his form
		dh = dh.call()
	if dw == null or dh == null:
		var sc: Script = n.get_script()
		var cm: Dictionary = sc.get_script_constant_map() if sc != null else {}
		if dw == null:
			dw = cm.get("WW", 16)
		if dh == null:
			dh = cm.get("HH", 16)
	return Vector2i(int(dw), int(dh))


## Enemy blade vs the PC shield (GOB_sword_collision_2a.gml): the enemy SwordHB
## overlapping the PC ShieldHB parries — pushback_pc_and_go (PC shoved 4 with
## g.control1_timer = Pushback_DURATION = 24, PC_init.gml:351; the enemy shoved
## 12 away) + _StrikeSolid, and the blade deals NO damage (the GM caller skips
## its GOB_sword_collision_1a body pass: IronKnuckle_update.gml:16-19). No
## facing/height heuristic in GM — the shield box's position IS the guard.
## Returns true when parried.
func pc_shield_parry(player, blade: Rect2) -> bool:
	if player == null or not blade.intersects(player.shield_box() as Rect2):
		return false
	var cx := xl + (GameObj.gm_dims(self).x >> 1)
	player.pushback(cx, 4)
	player.control1_timer = 24
	set_pushback((PUSHBACK_GO * (1 if cx >= player.xl + 8 else -1)) & 255)
	GameAudio.play("_StrikeSolid")
	return true


## PC sword vs the enemy ShieldHB (GOB_shield_collision_1a.gml:14-19 ->
## pc_sword_colliding_solid_body.gml): _StrikeSolid; a DOWNSTAB pogo-bounces
## the PC off the shield (PC_set_bounce — the downthrust protection), anything
## else = pushback_pc_and_go (PC 4 + enemy 12). Returns true on clank — the GM
## caller then EXITS its whole update (Stalfos_update:11-14,
## IronKnuckle_update:41-44), so the caller must skip sword resolve AND touch
## damage that frame.
func enemy_shield_clank(player) -> bool:
	if player == null or not has_method("shield_rect"):
		return false
	var shr: Rect2 = call("shield_rect")
	if shr.size.x <= 0:
		return false
	var sw: Rect2 = player.sword_box()
	if sw.size.x <= 0 or not shr.intersects(sw) or added != null and added.lets_through(player.attack_bits()):
		return false
	GameAudio.play("_StrikeSolid")
	if added != null:
		added.blocked()
	if player.behavior == Player.Behavior.STAB_DOWN:
		player.pogo_bounce()
	else:
		var cx := xl + (GameObj.gm_dims(self).x >> 1)          # _INST.x
		player.pushback(cx, 4)
		player.control1_timer = 24
		set_pushback((PUSHBACK_GO * (1 if cx >= player.xl + 8 else -1)) & 255)
	return true


## THUNDER per-enemy leg (update_spell_effects.gml:30-56): skip unless state
## NORMAL and react_thunder; damage by token (1 = max(0, hp), 2 = 50, 3 = 2;
## the caller applies the ocsHV1 gate for 1/2), then `if (_DAMAGE)
## damage_gob(id, _DAMAGE, 0)` -- arg2 0 is falsy, so pushback_pc_and_go runs
## with its DEFAULTS (PC 4 + control1 24, GO 12; damage_gob.gml:18-28). The
## pushback keys on the GM instance x (centre, xl + ww_). The PC is the
## parent Main's `player` (the die_start/record_kill parent precedent).
func apply_thunder() -> void:
	if react_thunder == 0 or dstate != DState.NORMAL:
		return
	var dmg := 0
	match react_thunder:
		1: dmg = maxi(0, cur_hp)
		2: dmg = 50
		3: dmg = 2
	if dmg <= 0:
		return
	var m := get_parent()
	var pc = m.get("player") if m != null else null
	if damage_gob(dmg, pc, xl + (gm_dims(self).x >> 1)):
		die_start()


## ENIGMA transform target (update_spell_effects.gml:90-105 switch on
## react_spell). Returns [object_name, ver, zero_hp]. The DEFAULT leg (incl.
## the only value the shipped roster carries, 1) makes a Bot_A ver1 with hp=0
## (a 1-hit husk, §1.4). The 2->Ache01 / 3->ReFaA legs are DEAD in shipped GM
## (no enemy carries react_spell 2 or 3, verified vs combat.json) — kept
## verbatim for code-fidelity; only Bot_A is ever reached. Caller must have
## already checked react_spell > 0.
func enigma_target() -> Array:
	var base: Array
	match react_spell:
		2: base = ["Ache01", 1, false]   # obj 40 — unported, unreachable
		3: base = ["ReFaA", 1, false]    # obj 199 restore_fairy.gd — unreachable
		_: base = ["Bot_A", 1, true]     # obj 52 ver1, hp=0 (the live path)
	# RANDO ENIGMA pool (update_spell_effects:106-131, task #203 R4e): under
	# the file's `_Randomize_Enemy_ENIGMA` setting, non-ReFaA targets re-roll
	# from the `_ENIGMA_Difficulty` tier buckets (rare high tiers gated by
	# the difficulty setting); the created enemy keeps REAL hp unless it IS
	# Bot_A ver 1 (:137-139 is_ver(52, 1)).
	if str(base[0]) != "ReFaA" and SaveGame.setting("_Randomize_Enemy_ENIGMA"):
		var roll := RandoData.pool_roll("enigma_tiers")
		if roll.size() == 2:
			return [roll[0], roll[1],
				str(roll[0]) == "Bot_A" and int(roll[1]) == 1]
	return base


## Centralized sword hit: sword box vs this enemy's world `body`. Handles the
## one-hit latch, upstab miss, damage + mutual pushback + pogo/stall.
## Returns 0 nothing, 1 damaged, 2 killed, CLANKED (GOB_update_2a.gml:5-8: no body
## contact this frame). Blocking/weak-points stay in the
## caller (fencers/bosses check first, then call this on a clean hit).
const CLANKED := 3


func resolve_sword_hit(player, body: Rect2) -> int:
	if player == null or player.dead_flag:
		return 0
	# GOB_body_collide_pc_sword.gml tests two boxes: the blade, and with both on the ground
	# the graphic's own point (SwordHB2). That second one alone never wounds (:62-66): it
	# only clanks off what is armoured, and takes keys, jars and bags (Item_update.gml:32).
	var sw: Rect2 = player.sword_box()
	var hit := sw.size.x > 0 and _box_hit(body, sw)
	var hit2: bool = not hit and sw.size.x > 0 and (player.attack_bits() & 3) != 0 \
			and player.ogr == 0 and vspd == 0 and cs & 4 \
			and body.intersects(player.sword_box2() as Rect2)
	if not hit and not hit2:
		_sword_latch = false
		return 0
	var atk: int = player.attack_bits()
	if atk == 0:
		return 0
	# :30-42 the clank comes before the one-hit latch: every frame the blade is on it.
	# A cucco has the sword upgrade only through its second spell.
	var clank_bits := 0 if is_boss or react_sword == 255 else (react_sword >> 8) & atk
	var upgraded: bool = (player.items & 32768) != 0 and (not player.is_cucco or Player.cucco2_active)
	if clank_bits != 0 and not upgraded:
		_sword_clank(player, body)
		return CLANKED
	if not hit:
		_sword_latch = false
		return 0
	# react_sword (GOB_body_collide_pc_sword.gml:8-72), by attack_bits 1 stand, 2 crouch,
	# 4 downstab, 8 upstab: low byte = stances that wound; >> 8 = that clank (above; with
	# the upgrade they wound); >> 24 = that only bounce Link. Bosses keep their own rules.
	var react_only := false
	if not is_boss and react_sword != 255:
		var react_bits: int = (react_sword & 0xff) & atk | clank_bits if react_sword != 0 else 0
		if react_bits == 0:
			_sword_latch = false
			return 0
		react_only = ((react_sword >> 24) & react_bits) != 0
	if player.behavior == Player.Behavior.STAB_UP:       # :50-64, at every contact
		if player.yt < yt:
			_sword_latch = false
			return 0
		player.upstab_stall()
	if _sword_latch:                                     # cs & 32: one hit per swing
		return 0
	_sword_latch = true
	if player.behavior == Player.Behavior.STAB_DOWN:
		player.pogo_bounce()
	if react_only:
		return 1
	var cx := xl + (GameObj.gm_dims(self).x >> 1)
	if damage_from_sword(player.sword_power(), player, cx):
		die_start()
		return 2
	return 1


## The same for Barba and Thunderbird, which are no GameObj: [cs & 32, wounded now].
static func sword_contact(player: Player, body: Rect2, top: int, latch: bool) -> Array:
	if player.dead_flag or not body.intersects(player.sword_box()):
		return [false, false]
	if player.behavior == Player.Behavior.STAB_UP:
		if player.yt < top:
			return [false, false]
		player.upstab_stall()
	if latch:
		return [true, false]
	if player.behavior == Player.Behavior.STAB_DOWN:
		player.pogo_bounce()
	return [true, true]


## Link's half of pushback_pc_and_go.gml after a wound (damage_gob.gml:18-28).
static func push_pc_off(player: Player, x: int) -> void:
	if player.behavior != Player.Behavior.STAB_DOWN:
		player.pushback(x, 4)
		player.control1_timer = 24


## pc_sword_colliding_solid_body.gml: the blade clanks off a react_sword-armored
## enemy -- _StrikeSolid, then a downstab pogos Link (PC_set_bounce) while any other
## stance shoves both apart (pushback_pc_and_go: PC 4 / GO 12, pushback_pc_and_go.gml).
## No HP is lost.
func _sword_clank(player, body: Rect2) -> void:
	GameAudio.play("_StrikeSolid")
	if added != null:
		added.blocked()
	if player.behavior == Player.Behavior.STAB_DOWN:
		player.pogo_bounce()
	else:
		var cx := xl + (GameObj.gm_dims(self).x >> 1)
		var pc_cx: int = player.xl + (Player.WW >> 1)
		set_pushback((PUSHBACK_GO * (1 if cx >= pc_cx else -1)) & 255)
		player.pushback(cx, 4)
		player.control1_timer = 24


# ================= GM go_mgr update slots (dl_gob1 / dl_gob2) =================
## GameObjectMgr (GameObjectMgr_Create.gml:6-15, GameObjectMgr_Room_Start.gml):
## dl_gob1 = UPDATE_COUNT (32) fixed slots for GOB1 objects, dl_gob2 = a
## growable list for GOB2 objects. A slot is free when its occupant does not
## exist or has state 0 (available_update_idx_gob.gml:6-17) -- no explicit
## free exists in GM; the port's "state 0" is _slot_dead().
const UPDATE_COUNT := 32                    # GameObjectMgr_Create.gml:6 max(32, 32)
static var dl_gob1: Array = []
static var dl_gob2: Array = []
static var uidx_swap_gob := -1              # g.go_mgr.uIdxSwap_gob
## g.go_mgr.counter (GameObjectMgr_Room_Start.gml:2 = 0; update_GameObjectMgr
## .gml:1-8 steps it 0..31 at the head of every pump). Read-only for others.
static var go_mgr_counter := 0

## Object ancestry from extracted/meta/objects.json (Parent chain): every
## descendant of GOB1 (obj 23; its only child is Enemy, obj 24) and of GOB2
## (obj 116). GameObject_create.gml:84 / :101 is_ancestor(object_index, 23 /
## 116). probe_services pins these tables against objects.json.
const GOB1_OBJS := {
	"Enemy": 1, "Boss": 1, "Horsehead01": 1, "Helmethead01": 1, "HelmetheadHead01": 1,
	"Rebonack01A": 1, "Rebonack01B": 1, "Carock01": 1, "Gooma01": 1, "Barba01": 1,
	"Thunderbird01": 1, "ShadowLonk01": 1, "Ganon": 1, "Ganon1": 1, "Ganon2": 1,
	"Ganon3": 1, "Ache01": 1, "Aneru01": 1, "Aruroda01": 1, "Atta01": 1,
	"Backwall01": 1, "Bagin01": 1, "Bago01": 1, "Balshot01": 1, "Blaze01": 1,
	"Boggnipp01": 1, "Boon01": 1, "Bot": 1, "Bot_A": 1, "Bot_B": 1, "BoBoA": 1,
	"BubbA": 1, "CappA": 1, "DairA": 1, "DeelA": 1, "DoomA": 1, "FokkA": 1,
	"FokuA": 1, "GeldA": 1, "GlzmA": 1, "GeruA": 1, "GeruB": 1, "GiruA": 1,
	"GoriA": 1, "Growkke": 1, "MoblB": 1, "GumaA": 1, "IrKnA": 1, "LeevA": 1,
	"LowdA": 1, "MagnA": 1, "MagoA": 1, "Mau_A": 1, "MegmA": 1, "Moa_A": 1,
	"Moa_B": 1, "MoblA": 1, "MobyA": 1, "Myu_A": 1, "Octorok01": 1, "Ra__A": 1,
	"Slog": 1, "Snaraa": 1, "StfnA": 1, "StalA": 1, "Stallakk": 1, "TektA": 1,
	"TonnA": 1, "TyellManager": 1, "Tyell": 1, "Wheep": 1, "WizaA": 1, "WosuA": 1,
	"ZoraA": 1, "Kakusu": 1, "KakusuA": 1, "KakusuB": 1, "Kakusu000": 1,
	"Kakusu001": 1, "Kakusu002": 1, "Kakusu003": 1, "Kakusu004": 1, "Kakusu005": 1,
	"Kakusu006": 1, "Kakusu007": 1, "Kakusu008": 1, "Kakusu009": 1, "Kakusu010": 1,
	"Kakusu011": 1, "Kakusu012": 1, "Kakusu013": 1, "Kakusu014": 1
}
const GOB2_OBJS := {
	"Spawner": 1, "SpawnerHostile": 1, "Spawner_Boggnipp": 1, "SpBaA": 1, "SpPoA": 1,
	"SpBuA": 1, "SpDrA": 1, "SpGrA": 1, "SpMaA": 1, "SpMoA": 1, "SpRoA": 1,
	"SpWoA": 1, "SpBlA": 1, "Spawner_FallingBlock": 1, "SpawnerFriendly": 1,
	"SpNPA": 1, "SpawnerStab": 1, "SpStA": 1, "NPC": 1, "NPC_0": 1, "NPC_1": 1,
	"NPC_2": 1, "NPC_3": 1, "NPC_4": 1, "NPC_5": 1, "NPC_6": 1, "NPC_7": 1,
	"NPC_8": 1, "NPC_9": 1, "NPC_A": 1, "NPC_B": 1, "NPC_C": 1, "NPC_D": 1,
	"Zelda": 1, "Item": 1, "ItmA0": 1, "ItmA1": 1, "ItmA2": 1, "ItmA3": 1, "ItmA4": 1,
	"ItmA5": 1, "ItmA6": 1, "ItmA7": 1, "ItmA8": 1, "ItmA9": 1, "ItmAA": 1,
	"ItmAB": 1, "ItmAC": 1, "ItmAD": 1, "ItmAE": 1, "ItmAF": 1, "ItmK0": 1,
	"ItmK1": 1, "ItmK2": 1, "ItmK3": 1, "ItmK4": 1, "ItmK5": 1, "ItmK6": 1,
	"ItmK7": 1, "ItmK8": 1, "ItmK9": 1, "ItmKA": 1, "ItmKB": 1, "ItmD8": 1,
	"ItmB0": 1, "ItmB1": 1, "ItmC0": 1, "ItmC1": 1, "ItmC2": 1, "ItmC3": 1,
	"ItmC4": 1, "ItmC5": 1, "ItmD0": 1, "ItmE0": 1, "ItmF0": 1, "ItmG0": 1,
	"ItmH0": 1, "ItmS0": 1, "Elevator": 1, "ElevA": 1, "ElevatorB": 1, "LoDoA": 1,
	"ReFaA": 1, "CrHoA": 1, "BarrA": 1, "Barrier2": 1, "FaBlA": 1, "BlckB": 1,
	"SpikeTrap": 1, "SpTrA": 1, "SpTrB": 1, "SpTrC": 1, "SpikeTrapD": 1, "Switch": 1,
	"SwchA": 1, "SwchB": 1, "PushA": 1, "PushableRefresher": 1, "Target": 1,
	"TargA": 1, "FiRoA": 1, "Torch": 1, "TorchA": 1, "ArenaGate": 1, "ArenaGateA": 1,
	"Cucco": 1, "Blooby": 1, "Eyenocc": 1, "SmasherTrapManager": 1, "SmasherTrap": 1,
	"SmasherTrap01": 1
}


## GameObjectMgr_Room_Start.gml:2-5,30-38,58: counter 0, swaps -1, dl_gob1
## refilled with 32 empty (state 0) slots, dl_gob2 cleared.
static func go_mgr_room_start() -> void:
	go_mgr_counter = 0
	uidx_swap_gob = -1
	dl_gob1.clear()
	dl_gob1.resize(UPDATE_COUNT)
	dl_gob2.clear()


## update_GameObjectMgr.gml:1-8: `if ((counter + 1) == 32) counter = 0; else
## counter++;` -- once per pump (main calls it at the pump head).
static func go_mgr_step_counter() -> void:
	if go_mgr_counter + 1 == 32:
		go_mgr_counter = 0
	else:
		go_mgr_counter += 1


## The port's "instance gone or state == 0" for a slot occupant: freed /
## queued for deletion, a finished GameObj death (state 0 after DROP,
## GameObjectB_step.gml:100), a taken Item (Item_update.gml:36-44 state 0) or
## a GOB_despawn'd trap (SpinTrap.despawned).
static func _slot_dead(n) -> bool:
	if n == null or not is_instance_valid(n):
		return true
	var o: Node = n
	if o.is_queued_for_deletion():
		return true
	if o is GameObj and (o as GameObj)._death_done:
		return true
	if o is ItemPickup and (o as ItemPickup).collected:
		return true
	if o is LockedDoor and (o as LockedDoor).opened:
		return true
	if o.get("despawned") == true:
		return true
	return false


## available_update_idx_gob.gml: the first of min(count, 32) dl_gob1 slots
## that is empty or holds a state-0 object; -1 when all are live.
static func available_update_idx_gob(count: int) -> int:
	if dl_gob1.size() != UPDATE_COUNT:
		dl_gob1.resize(UPDATE_COUNT)
	var n := mini(count, dl_gob1.size())
	for i in n:
		if _slot_dead(dl_gob1[i]):
			dl_gob1[i] = null
			return i
	return -1


## add_to_update_list_b1.gml: take the pending ENIGMA swap slot (the old
## occupant's update_idx -> -1) or the first free slot; -1 = pool full (GM
## logs "was NOT added" and GameObject_create kills the new object, :86-90).
static func add_to_update_list_b1(n: Object) -> int:
	if dl_gob1.size() != UPDATE_COUNT:
		dl_gob1.resize(UPDATE_COUNT)
	var idx := -1
	if uidx_swap_gob >= 0 and uidx_swap_gob < UPDATE_COUNT:
		idx = uidx_swap_gob
		var old = dl_gob1[idx]
		if old != null and is_instance_valid(old) and old.get("update_idx") != null:
			old.set("update_idx", -1)
	else:
		idx = available_update_idx_gob(UPDATE_COUNT)
	if idx >= 0 and idx < UPDATE_COUNT:
		dl_gob1[idx] = n
	uidx_swap_gob = -1
	return idx


## GameObject_create.gml:101-116 (GOB2 branch): reuse the first dl_gob2 entry
## that is empty / gone / state 0, else append; update_idx = its index.
static func add_to_update_list_b2(n: Object) -> int:
	for i in dl_gob2.size():
		if _slot_dead(dl_gob2[i]):
			dl_gob2[i] = n
			uidx_swap_gob = -1                     # :115 g.go_mgr.uIdxSwap_gob = -1
			return i
	dl_gob2.append(n)
	uidx_swap_gob = -1
	return dl_gob2.size() - 1


## GameObject_create.gml:84-116 slot step for an object `oname` the port is
## creating: GOB1 -> dl_gob1 (false = pool full: GM sets state 0 and returns
## -4, the caller must not add the node), GOB2 -> dl_gob2, anything else
## (plain GameObject children: NIAO, Exit, ...) takes no slot. Idempotent: an
## already-slotted node keeps its slot.
static func gm_slot_register(n: Object, oname: String) -> bool:
	if n == null:
		return false
	if dl_gob1.has(n) or dl_gob2.has(n):
		return true
	var idx := -1
	if GOB1_OBJS.has(oname):
		idx = add_to_update_list_b1(n)
		if idx == -1:
			return false
		n.set("draw_y", int(not oname in NO_DRAW_YOFF))
	elif GOB2_OBJS.has(oname):
		idx = add_to_update_list_b2(n)
	else:
		return true
	if n.get("update_idx") != null:
		n.set("update_idx", idx)
	else:
		n.set_meta("update_idx", idx)
	return true


# ===================== death pipeline (phase 5) =======================
enum DState { NORMAL, EXPLODE, DROP }
var dstate: int = DState.NORMAL
var death_timer := 0
var drop_class := 0:           # 0 none / 1 type1 / 2 type2 (CombatData.drop_class)
	set(v): drop_class = int(own.get("drop", v))
var _drop_type := ""          # "_JAR" (obj 190 ItmE0) / "_PBAG" (obj 191 ItmF0) queued drop
var _drop_ver := 0            # GM drop_item_ver (update_kill_count.gml:53-71)
## GM update_idx: this GOB's go_mgr slot -- a GOB1 (Enemy descendant) takes
## its dl_gob1 index (GameObject_create.gml:84-86 add_to_update_list_b1), a
## GOB2 its dl_gob2 index (:101-116). Assigned by gm_slot_register() when main
## creates the object; -1 = never slotted (init_vars_go_1a.gml:18 default, and
## the -1 an ENIGMA swap writes into the replaced GOB, add_to_update_list_b1
## .gml:6-9). rand.gml reads the LFSR at it; GO_can_collide_this_frame its
## parity.
var update_idx := -1
var _death_frames := 0
var _timer_shared := false
var _xp_can_draw := false    # state_DROP_step.gml:8 xp_can_draw (rise frames only)
var _death_done := false
var death_body_size := Vector2i(16, 16)   # for centering the poof
static var kill_count1 := 0
static var kill_count2 := 0
static var _explo: Array = []
static var _xp_digits: Array = []   # spr_Rising_XP_text_0..9 (GOB_draw_rising_xp)

const EXPLO_DUR := 37         # explosion_DURATION1
const XP_RISE_DUR := 32       # XP_RISE_DURATION
const KILL_COUNT1 := 6        # g_Create.gml:1932
const KILL_COUNT2 := 6        # g_Create.gml:1933
## update_kill_count's IS_DROP cap: live drops that are is_ver(191, 1) (PBag
## ver 1) or is_ver(190, 2) (small jar) — 6 stops a spawner/free-respawn drop.
const KILL_DROP_CAP := 6


## Begin the death sequence (state_EXPLODE): poof, then rising-XP drop.
## Bosses: a kill inside the boss's own update runs Boss_update_5 the same
## frame (Boss_update_2.gml:18; Barba/Carock/Thunderbird/RebonackB_update):
## state back to NORMAL with pending_death, timer = 255, stun_timer =
## EXPLODE_DELAY1 -- the strobe, then Boss_update_end (see boss_death_tick).
const BOSS_DEATH_DELAY := 127       # EXPLODE_DELAY1 (init_vars_gob_1a.gml:5)
const BOSS_DEATH_TIMER := 255       # Boss_update_5.gml:5 timer = 255
const BOSS_EXPLO_DIRECT := 37       # explosion_DURATION1 (damage_gob.gml:15)
var is_boss := false
var _boss_dying := 0                # pending_death stun_timer (strobe)
var _boss_pending := false          # pending_death (GM state NORMAL, strobing)
var _boss_timer := 0                # the GM `timer` through pending_death
var _boss_drop := false             # state_DROP (XP rise) after the shower


## What the port added to it (EnemyVariant), or null.
var added: EnemyVariant = null


## Its row among main's dead ("room|row"). Main takes it out again when Link leaves the room while it is
## still dying: GOB_rm_end_clean_up_1.gml gives the row of every object with a `state` back.
var dead_row := ""


## GM _Spawn_Permission: a killed data-spawn's permission stays 0 for the
## rest of the connected-area visit (spawner children have no datakey).
func _record_kill() -> void:
	var m := get_parent()
	if spawn_idx < 0 or m == null or not m.has_method("record_kill"):
		return
	m.record_kill(spawn_idx, respawn_type, persist_room)
	if m.has_method("_room_key"):
		dead_row = "%s|%d" % [persist_room if persist_room != "" else m._room_key(), spawn_idx]


func die_start() -> void:
	if dstate != DState.NORMAL:
		return
	_record_kill()
	if added != null:
		added.died(self)
	if is_boss:
		dstate = DState.EXPLODE           # boss death sequence (no drop pipeline)
		_boss_pending = true              # Boss_update_5.gml:3-6
		_boss_dying = BOSS_DEATH_DELAY
		_boss_timer = BOSS_DEATH_TIMER
		hspd_pushback = 0
		stun_timer = 0
		GameAudio.play("_StrikeEnemy")
		return
	dstate = DState.EXPLODE
	death_timer = EXPLO_DUR
	if get("timer") != null:              # damage_gob.gml:27: the same `timer` as its script's
		set("timer", EXPLO_DUR)
		_timer_shared = true
	hspd_pushback = 0
	stun_timer = 0
	GameAudio.play("_EnemyDeath")
	_kill_count_drop()
	# poof/XP painter on a CHILD canvas item: children render after the parent,
	# so the explosions land ON TOP of the corpse during the corpse window —
	# GM's GameObjectB_Draw order (body draw, then GameObjectB_draw_1's
	# GOB_draw_death_explosions/rising-xp).
	_death_fx = DeathFX.new()
	add_child(_death_fx)


## GM corpse window (state_EXPLODE_step.gml:58-65): the dying body stays drawn
## (`can_draw_self = timer >= 24`) for the first 13 frames of the explosion,
## stun-strobing (`stun_timer = timer` feeds GO_update_pal_flash). Family
## _draws consult this instead of blanket-hiding on EXPLODE.
func death_body_visible() -> bool:
	return dstate == DState.EXPLODE and death_timer >= 24


## Child canvas item hosting the poof/XP painting (see die_start).
var _death_fx: Node2D = null

class DeathFX:
	extends Node2D
	func _draw() -> void:
		var p := get_parent() as GameObj
		if p != null:
			p.death_paint(self)


## Boss death tick (called at the top of each boss's tick). Returns true while the
## boss is dying so it skips its AI. Includes a safety net: any path that drains a
## boss to 0 HP triggers the sequence, so a boss can never strand alive at 0 HP.
## GM timeline (update_GameObjectMgr pumps `if (timer) timer--` before the step):
##  * pending_death (Boss_update_1.gml:9-12 -> Boss_update_end.gml:1): each
##    frame checks `!stun_timer` BEFORE update_EF11 decrements it, so a kill
##    on frame D strobes D+1..D+127 and enters state_EXPLODE on D+128 with
##    the pumped timer 255-128 = 127 (no EXPLODE step that frame).
##  * state_EXPLODE boss branch (state_EXPLODE_step.gml:15-54) until the
##    pumped timer hits 0 (:3-13) -> state_DROP, timer = XP_RISE_DURATION 32
##    (bosses carry no drop_item_obj).
##  * state_DROP (state_DROP_step.gml): rise y -= g.counter1 & 1 while timer,
##    then pay xp (+1 when xp == 300 on ancestor 30, :15) and GameObjectB_step
##    :30-100 -- mod_NoBossKeyDrop = 1 (init_mod_control_props.gml:169): no
##    key item; state = 0 -> GO_destroy_1a.
## A kill from OUTSIDE the boss update (damage_gob from a reflected shot,
## Projectile_collision_2a.gml:70) never runs Boss_update_5: state_EXPLODE
## with timer = explosion_DURATION1 37 straight away (boss_explode_direct).
var _boss_explo := 0            # the GM timer while in state_EXPLODE (boss branch)
const BOSS_FLASH_CUE := 104     # g_Create:1948 BOSS_DEATH_FLASH_CUE
const BOSS_XP_RISE := 32        # g_Create.gml:1925 XP_RISE_DURATION


## damage_gob.gml:10-16 for a boss killed outside its own update: no strobe,
## no Boss_update_end (no chain-kill / music stop), 37f of the boss shower.
func boss_explode_direct() -> void:
	if dstate != DState.NORMAL:
		return
	if added != null:                             # an item guard dies as an enemy does
		die_start()
		return
	_record_kill()
	dstate = DState.EXPLODE
	hspd_pushback = 0
	_boss_explo = BOSS_EXPLO_DIRECT
	GameAudio.play("_EnemyDeath")                 # damage_gob.gml:14


## What update_EF11 fixes on a dying boss: his picture and where it is.
func _dying_udp() -> void:
	can_draw = true
	udp()
	drawn_at = Vector2(xl, yt)
	queue_redraw()


func boss_death_tick() -> bool:
	if is_boss and dstate == DState.NORMAL and cur_hp <= 0:
		die_start()
		# the safety net stands in for Boss_update_5 on the kill frame: the
		# first pending frame below runs now
	if _boss_pending:
		if _boss_timer > 0:
			_boss_timer -= 1                      # the GameObjectMgr pump
		if _boss_dying > 0:
			# Boss_update_end.gml:1 `!stun_timer` fails -> update_EF11 stun--
			_boss_dying -= 1
			_dying_udp()
			Palette.flash(self, Palette.flash_phase(_boss_dying))
			return true
		# Boss_update_end.gml:3-29: despawn_all_goc, _StrikeEnemy, stop ALL
		# music (the room theme returns after the gate ceremony), chain-kill
		# every live gob + Spawner, state = EXPLODE with the running timer
		_boss_pending = false
		_boss_explo = _boss_timer
		GameAudio.play("_StrikeEnemy")
		var mn := get_parent()
		if mn != null and "music_player" in mn:
			mn.music_player.stop()
			mn._music_theme = ""
		if is_inside_tree():
			for p in get_tree().get_nodes_in_group("goc"):
				if is_instance_valid(p) and p != self:
					p.remove_from_group("goc")
					p.remove_from_group("enemies")
					p.queue_free()               # despawn_all_goc (:3)
			for e in get_tree().get_nodes_in_group("enemies"):
				if e != self and e is GameObj and (e as GameObj).dstate == DState.NORMAL \
						and not (e as GameObj).is_boss:
					(e as GameObj).die_start()
			# Boss_update_end.gml:23 `with(Spawner)`: also kill every live
			# Spawner (the gob loop above misses them — not "enemies").
			for sp in get_tree().get_nodes_in_group("spawners"):
				sp.queue_free()
		_dying_udp()                              # his script's update_EF11 still follows
		return true
	if _boss_drop:
		# state_DROP_step.gml: pump, then rise while timer, else pay + destroy
		if death_timer > 0:
			death_timer -= 1
		if death_timer > 0:
			_xp_can_draw = true
			var d := GameObj.gcounter1 & 1
			yt -= d
			position.y -= d
		else:
			_xp_can_draw = false
			if xp_award > 0:
				# :12-18 (drop_item_obj 0); :15 `_XP += (xp == 300 &&
				# is_ancestor(object_index, 30))` -- the Rebonack01B +1
				var pay := xp_award
				if xp_award == 300 and combat_objver.begins_with("Rebonack01B"):
					pay += 1
				Player.xp_pending += HardMode.award(pay)
			_boss_drop = false
			_death_done = true
			queue_free()                          # GameObjectB_step.gml:100-106
		if _death_fx != null and is_instance_valid(_death_fx):
			_death_fx.queue_redraw()
		queue_redraw()
		return true
	if _boss_explo > 0:
		# state_EXPLODE_step boss branch: pump, then timer 0 -> DROP (:3-13);
		# else flash + _Boss_Explode at the cue, the shake, one pooled
		# BossExplosion puff on every even g.counter1 (:39-46, a real dl_goc1
		# slot) at RandomOG[1/2 + update_idx] around (x, y) = (xl, yt) + _anchor()
		_boss_explo -= 1
		BossDirector.tick_explosion_shake(_boss_explo)   # state_EXPLODE_step:28 shake
		if _boss_explo == BOSS_FLASH_CUE:
			GameAudio.play("_Boss_Explode")
			var mn := get_parent()
			if mn != null and mn.has_method("boss_explode_flash"):
				mn.boss_explode_flash()
		if _boss_explo >= BOSS_FLASH_CUE:
			_dying_udp()                          # state_EXPLODE_step.gml:52-53
		if _boss_explo > 0:
			var a := _anchor()
			var fd = get("facing")
			Projectile.spawn_boss_explosion(get_parent(), xl + int(a.x), yt + int(a.y),
				update_idx, int(fd) if fd != null else 1)
		else:
			# :3-13 -> state_DROP, timer = XP_RISE_DURATION (no drop item)
			BossDirector.clear_shake()
			dstate = DState.DROP
			death_timer = BOSS_XP_RISE
			_boss_drop = true
			death_body_size = GameObj.gm_dims(self)
			if _death_fx == null:
				_death_fx = DeathFX.new()
				add_child(_death_fx)
		queue_redraw()
		return true
	return false


## The explosion shower is drawn by separate BossExplosion GOCs (Projectile
## "bossexplosion", spawned in boss_death_tick), so the boss draws no poofs
## itself. Returns true while the body is hidden (past the flash cue) — the
## boss _draw early-out.
## True while any boss ceremony phase runs (pending strobe / EXPLODE shower /
## DROP rise) -- the boss draws' enemy-poof fallback stays off throughout.
func boss_ceremony_active() -> bool:
	return _boss_pending or _boss_explo > 0 or _boss_drop


func boss_explo_draw() -> bool:
	return _boss_drop or (_boss_explo > 0 and _boss_explo < BOSS_FLASH_CUE)


## damage_gob.gml:13 -> update_kill_count on the killing blow. The live Item
## set it scans (`with (Item)`) is every ItemPickup sharing the tick loop.
func _kill_count_drop() -> void:
	var items: Array = get_tree().get_nodes_in_group("enemies") if is_inside_tree() else []
	update_kill_count(items)


## update_kill_count.gml (whole script). drop_class 1 = DRPb (DROP_JAR1|
## DROP_BAG1), 2 = DRPc (DROP_JAR2|DROP_BAG3) (GameObjectData_Create.gml:194-195;
## the tags are exclusive, so _TYPE1/_TYPE2 never both hold). Item ids:
## 190 ItmE0 "Jar_Magic", 191 ItmF0 "Bag_Points" (GameObjectData_Create.gml:
## 638-656). Outcomes:
##   type 1: rand()&7 == 2 and not _C1 -> 191 ver 1 (PBag, dl_XP[XPc2=16] = 50)
##           else                      -> 190 ver 2 (small jar, get_jar_restore_dur(2) = 16)
##   type 2: rand()&7 in {1,3,4,6}     -> 191 ver 4 (PBag, dl_XP[XPd2=23] = 200)
##           else                      -> 190 ver 1 (full jar, cont_cnt_mp()*32>>1)
## `items` = the live Item instances (ItemPickup nodes; others are ignored).
func update_kill_count(items: Array) -> void:
	if drop_class != 1 and drop_class != 2:           # :1-12 no DRPb/DRPc bits
		return
	var type1 := drop_class == 1
	if type1:                                          # :13-20
		kill_count1 += 1
	else:
		kill_count2 += 1
	# :21-24 — EITHER counter at its threshold lets ANY typed kill through
	# (a type-1 counter stranded >= 6 by the cap exit below makes the next
	# type-2 kill drop early, and vice versa).
	if kill_count1 < KILL_COUNT1 and kill_count2 < KILL_COUNT2:
		return
	var c1 := false
	if type1 and (is_in_group("from_spawner") or respawn_type == 1 or respawn_type == 4):
		c1 = true                                      # :26-31 is_from_spawner / RSPb / RSPe
		# :32-46 — the `exit` inside `with (Item)` leaves the SCRIPT: no drop
		# is chosen and kill_count1 keeps its incremented value (no reset).
		if live_kill_drop_count(items) >= KILL_DROP_CAP:
			return
	var roll := GmRandom.value(update_idx) & 7         # rand.gml: one read per kill
	if type1:                                          # :48-60
		kill_count1 = 0
		if roll == 2 and not c1:
			_drop_type = "_PBAG"                       # drop_item_obj 191
			_drop_ver = 1
		else:
			_drop_type = "_JAR"                        # drop_item_obj 190
			_drop_ver = 2
	else:                                              # :61-74
		kill_count2 = 0
		if roll in [1, 3, 4, 6]:
			_drop_type = "_PBAG"                       # drop_item_obj 191
			_drop_ver = 4
		else:
			_drop_type = "_JAR"                        # drop_item_obj 190
			_drop_ver = 1


## update_kill_count.gml:35-44: live drops (`state && IS_DROP`) that are
## is_ver(id, 191, 1) || is_ver(id, 190, 2). IS_DROP = ItemPickup.is_drop (set
## by _spawn_drop, GameObjectB_step.gml:83); is_ver reads the instance ver
## (ItemPickup.ver, the one version source); `state` = not yet collected /
## freed (an item removed below the view, GOB_update_2.gml:2-7, is freed).
static func live_kill_drop_count(items: Array) -> int:
	var n := 0
	for it in items:
		if not is_instance_valid(it) or not (it is ItemPickup):
			continue
		var ip := it as ItemPickup
		if ip.collected or ip.is_queued_for_deletion() or not ip.is_drop:
			continue
		if (ip.obj_name == "ItmF0" and ip.ver == 1) or (ip.obj_name == "ItmE0" and ip.ver == 2):
			n += 1
	return n


## Advance EXPLODE -> DROP -> free. Returns true while dying (tick returns early).
func death_tick() -> bool:
	if dstate == DState.NORMAL or _death_done:
		return false
	_death_frames += 1
	if _timer_shared:                      # the rest of the killing step may have set it anew
		_timer_shared = false
		death_timer = int(get("timer"))
	if dstate == DState.EXPLODE:
		death_timer -= 1
		# state_EXPLODE_step.gml:58-64: stun_timer = timer, and update_EF11 counts it
		# down before it flashes
		Palette.flash(self, Palette.flash_phase(death_timer - 1) if death_timer >= 24 else -1)
		if death_timer <= 0:
			# state_EXPLODE_step.gml:3-12: the rise is armed ONLY without a
			# drop (`if (!drop_item_obj) timer = XP_RISE_DURATION`); a drop
			# carrier enters DROP with timer 0 and spawns its item on the very
			# next pump frame (GameObjectB_step.gml:19-28).
			dstate = DState.DROP
			death_timer = XP_RISE_DUR if _drop_type == "" else 0
			BossDirector.shake_timer = 0       # :9-11 an enemy's end stops any shake
		else:                                  # :58-65 the udp script runs on
			stun_timer = death_timer - 1 if death_timer >= 24 else 0
			can_draw = true
			udp()
			stun_timer = 0
			drawn_at = Vector2(xl, yt)
	elif dstate == DState.DROP:
		# update_GameObjectMgr.gml pump: `if (timer) timer--` runs BEFORE the
		# step script, so a drop-carrier (timer left 0 by EXPLODE) never ticks.
		if death_timer > 0:
			death_timer -= 1
		if death_timer > 0:
			# state_DROP_step.gml:4-10: timer <= XP_RISE_DURATION -> xp_can_draw
			# = xp; set_xy(y - (g.counter1 & 1)) -- the rise steps on the GLOBAL
			# counter1 parity, not a per-object frame count.
			_xp_can_draw = true
			position.y -= GameObj.gcounter1 & 1
		else:
			# state_DROP_step.gml:12-19: `else if (xp && !drop_item_obj)` -- a
			# kill that drops an item pays NO XP (the +1 `xp == 300` quirk is
			# Rebonack01B-only, ancestor 30 -> boss_rebonack.gd).
			if _drop_type == "" and xp_award > 0:
				Player.xp_pending += HardMode.award(xp_award)   # -> drained by update_xp (clamps xp 0..9999)
			# GameObjectB_step.gml:23-26 `if (timer) exit;` passed -> :28-87 drop
			_spawn_drop()
			_death_done = true
			queue_free()
	if _death_fx != null and is_instance_valid(_death_fx):
		_death_fx.queue_redraw()
	queue_redraw()
	return true


## explosion_count and the top of the first one against yt (state_EXPLODE_step.gml:56-57)
func _explosions() -> Vector2i:
	return Vector2i(maxi(death_body_size.y >> 4, 1), 0)


func _spawn_drop() -> void:
	if _drop_type == "" or get_parent() == null:
		return
	var obj_name := "ItmE0" if _drop_type == "_JAR" else "ItmF0"
	if not ItemPickup.known(obj_name):
		return
	# GameObjectB_step.gml:74: GameObject_create(xl, yt, drop_item_obj,
	# drop_item_ver) -- the item's ONE version source is ItemPickup.ver (read
	# by its payout AND live_kill_drop_count's is_ver cap); IS_DROP = 1 (:83).
	var it := ItemPickup.make(obj_name, _drop_ver)
	it.is_drop = true
	DropFall.attach(it, self)                       # Item_update_vertical; :77 vspd = 0
	it.add_to_group("enemies")
	it.add_to_group("spawned")
	var p := drop_place(solid, solid_w, solid_h, int(position.x), int(position.y))
	it.place_px(p.x, p.y)
	gm_slot_register(it, obj_name)                # GOB2 -> dl_gob2 (GameObject_create.gml:101-116)
	get_parent().add_child(it)
	GameAudio.play("_ItemDrop", it)               # :84 aud_play_sound(_ItemDrop)


## GameObjectB_step.gml:74-82 kill-drop placement for an 8x16 item created at
## the dead enemy's (xl, yt): `_y = yb - 1`; when that cell (column x >> 3,
## x = the item centre xl + 4) is solid type 1, `_y = ((_y >> 3) - 1) << 3`,
## `_y = get_ground_y(x, yb, -1, _y)` and `set_xy(id, x, _y - hh_)` (centre
## y; hh_ = 8 -> yt = _y - 16, i.e. the item bottom sits ON _y). Returns the
## item's (xl, yt).
static func drop_place(sol: PackedInt32Array, w: int, h: int, xl0: int, yt0: int) -> Vector2i:
	var x := xl0 + 4                                # item x = xl + ww_ (ww 8)
	var yb := yt0 + 16                              # item yb = yt + hh (hh 16)
	var y := yb - 1
	var cx := x >> 3
	var cy := y >> 3
	if cx < 0 or cy < 0 or cx >= w or cy >= h or sol.is_empty():
		return Vector2i(xl0, yt0)
	if (sol[cy * w + cx] & 255) != 1:
		return Vector2i(xl0, yt0)
	y = ((y >> 3) - 1) << 3
	y = get_ground_y(sol, w, h, x, yb, -1, y)
	return Vector2i(xl0, y - 16)


## GM clamp(v, lo, hi) = `if (v < lo) v = lo; if (v > hi) v = hi;` (GameMaker
## runner Function_Maths.js): when the bounds cross (lo > hi) the HIGH bound
## wins; Godot clampi returns lo there. Use for every GML clamp() whose
## bounds are not both constants.
static func gm_clamp(v: int, lo: int, hi: int) -> int:
	return mini(maxi(v, lo), hi)


## g_Room_Start.gml:10-17, the first engine-rng draws of EVERY room start (A
## rooms, overworld, title, file select, death screens): 128 dg_YxY_ rows, each
## choose() of 17 fonts + two irandom($1F), for the scrambled text (SecretJokes).
static func g_room_start_draws() -> void:
	SecretJokes.text_rows.resize(128)
	for i in range(127, -1, -1):
		var font: String = GmEngineRng.choose(SecretJokes.FONTS)
		GmEngineRng.irandom(31)               # an x scale nothing reads
		SecretJokes.text_rows[i] = [font, 1 if GmEngineRng.irandom(31) else -1]


## get_ground_y.gml (whole script; the 4-arg form, _SOLID_BITS default 1).
## Column/row are clamped into the grid, `_DEFAULT` = clamp(def >> 3) << 3.
## Walking from the start row in `dir` (sign_: >0 -> +1 else -1), a solid-bit
## transition returns `(row + !dir) << 3` when (dir && !in_solid) ||
## (!dir && in_solid) -- GML truthiness: sign_ -1 is FALSY (<= 0.5), so the
## up-search (-1) returns on leaving a solid run (the top of the run), the
## down-search (+1) on entering one; any other transition re-latches
## `_is_in_solid` and resets the loop guard (`_i = 0; continue` -> _i = 1).
## Out of rows -> _DEFAULT. The initial in-solid test reads `& 255 != 0`,
## the walk reads `& 255 & _SOLID_BITS` (verbatim asymmetry).
static func get_ground_y(sol: PackedInt32Array, w: int, h: int, x: int, y: int,
		dir: int, def_y: int, solid_bits := 1) -> int:
	var rows := h
	var clm := clampi(x >> 3, 0, maxi(0, w - 1))
	var row := clampi(y >> 3, 0, maxi(0, rows - 1))
	var down := dir > 0
	var dflt := clampi(def_y >> 3, 0, maxi(0, rows - 1)) << 3
	if rows == 0 or w == 0 or sol.is_empty():
		return dflt
	var in_solid := (sol[row * w + clm] & 255) != 0
	var i := 0
	while i < rows:
		row += 1 if down else -1
		if row < 0 or row >= rows:
			return dflt
		var v := sol[row * w + clm] & 255 & solid_bits
		if (v != 0) != in_solid:
			if (down and not in_solid) or (not down and in_solid):
				return (row + (0 if down else 1)) << 3
			in_solid = v != 0
			i = 1
			continue
		i += 1
	return dflt


## Draw the poof (EXPLODE) or rising XP number (DROP). Regular enemies get it
## painted by the DeathFX CHILD (die_start) so it layers OVER the corpse; the
## boss safety paths still call death_draw() directly (paints on self).
func death_draw() -> void:
	death_paint(self)


func death_paint(ci: CanvasItem) -> void:
	if _explo.is_empty():
		# GOB_draw_death_explosions.gml:10-11 draws each poof TWICE at the same
		# anchor, xscale +1 AND -1 (the art is a half-burst; the mirror pair
		# composes the full one). Pre-compose base+mirror once per sprite, plus
		# the y-flipped variant (explosion_yscale, state_EXPLODE_step:75).
		for nm in ["spr_Explosion1A_0.png", "spr_Explosion1B_0.png"]:
			var tex := load("res://assets/enemies/" + nm) as Texture2D
			if tex == null:
				_explo.append([null, null])
				continue
			var img := tex.get_image()
			img.convert(Image.FORMAT_RGBA8)
			var mir := Image.new()
			mir.copy_from(img)
			mir.flip_x()
			img.blend_rect(mir, Rect2i(0, 0, img.get_width(), img.get_height()),
				Vector2i.ZERO)
			var flipped := Image.new()
			flipped.copy_from(img)
			flipped.flip_y()
			_explo.append([ImageTexture.create_from_image(img),
				ImageTexture.create_from_image(flipped)])
	if dstate == DState.EXPLODE:
		# state_EXPLODE_step:56-75 (timer counts down from 37):
		#   sprite 379 (1B) while 8 <= timer <= 23, else 377 (1A);
		#   yscale = sign_(g.counter1 & 4) — sign_(0) = -1, so flipped when clear;
		#   one poof per 16px of body height (max(hh>>4, 1)), stacked +16 each,
		#   anchored at the sprite top + 8 (origin (8,8) -> top-left = body top).
		var pair: Array = _explo[1] if (death_timer >= 8 and death_timer <= 23) else _explo[0]
		var t: Texture2D = pair[1] if (GameObj.gcounter1 & 4) == 0 else pair[0]
		if t != null:
			var cx := (death_body_size.x >> 1) - 8
			var ex := _explosions()
			for i in ex.x:
				ci.draw_texture(t, Vector2(cx, ex.y + (i << 4)))
	elif dstate == DState.DROP:
		# GOB_draw_rising_xp: the 4px-wide digit sprites (spr_Rising_XP_text_N)
		# centred on the anchor, riding the node's float-up. Zero XP draws nothing.
		# xp_can_draw is set only on rise frames (state_DROP_step.gml:6-8), so
		# a drop carrier's single DROP frame draws nothing.
		if xp_award <= 0 or not _xp_can_draw:
			return
		if _xp_digits.is_empty():
			for i in 10:
				_xp_digits.append(load("res://assets/enemies/spr_Rising_XP_text_%d_0.png" % i))
		var s := str(HardMode.award(xp_award))
		var dx := (death_body_size.x >> 1) - s.length() * 2   # W 4 -> half-width 2
		for i in s.length():
			var d: Texture2D = _xp_digits[int(s[i])]
			if d != null:
				ci.draw_texture(d, Vector2(dx + i * 4, 0))

## Dark-room state (LIGHTING plan Phase 1): -1 lit, 0/1 = dark brightness.
## Set by Main; mob palettes pick the GM dark counterparts (GO_add_palidx_set
## PI_DRK1: _MOB00 silhouettes at 0, _MOB01-04 at 1).
static var room_dark_level := -1
static var dark_bgr2_mat: Material = null   # PI_BGR2 + PI_DRK1 of a dark room (set by Main)
var _mob_idx := ""             # remembered for re-application on light change
var _mob_dungeon := false


## Apply a MOB palette swap material ("ORG"/"RED"/"BLU"/"PUR", field/dungeon set).
func apply_mob_palette(idx: String, dungeon: bool = false) -> void:
	_mob_idx = idx
	_mob_dungeon = dungeon
	var lvl := room_dark_level
	if Palette.room_mob.has(idx):
		material = Palette.room_material(idx, lvl)
		return
	# _TownA_ rooms load PAL_NPC_SET1 into the mob palette slots
	# (p_Room_Start.gml:135-137): flesh W-slot RED/BLU/PUR, full-violet BLU —
	# applies to EVERY mob-palette consumer in town (NPCs AND town-spawned
	# mobs like the NPC_2 gag's Ache/Bot, GM-consistent). palettes.json
	# "mob_town" = PAL_NPC_SET1 (p_init.gml:776-786).
	# HALLOWEEN town rooms splice the spooky `_mob_pal` ramp over those same
	# rows AFTER the town set loads (p_Room_Start.gml:189-192 + :267-270) —
	# main.populate sets halloween_town_mob under the GM room qualification.
	var town := GameObj.area_prefix == "TownA" and not dungeon
	var hw := GameObj.halloween_town_mob and not dungeon
	var key := idx + ("_d" if dungeon else ("_hw" if hw else ("_t" if town else "_f"))) 		+ ("" if lvl < 0 else "_dk%d" % lvl)
	if not _mob_mats.has(key):
		var cfg = Palette._config()
		var set_name := "mob_dungeon" if dungeon else ("mob_halloween" if hw else ("mob_town" if town else "mob_field"))
		var pal: Array = cfg.get(set_name, {}).get(idx, [])
		if lvl >= 0:
			var dark: Array = Palette.dark_mob_colors(lvl, idx)
			if not dark.is_empty():
				dark = dark.duplicate()
				# brightness-1 nuance: dark mob W slot <- the LIT mob's R
				# (update_scene_palette:6-12)
				if lvl == 1 and pal.size() > 1:
					dark[0] = pal[1]
				pal = dark
		if pal.is_empty():
			return
		var from_arr := PackedColorArray([Color("#FFFFFF"), Color("#FF0000"),
			Color("#0000FF"), Color("#00FF00"),
			Color(0, 0, 0, 0), Color(0, 0, 0, 0), Color(0, 0, 0, 0), Color(0, 0, 0, 0)])
		var to_arr := PackedColorArray()
		for c in pal:
			to_arr.append(Color(str(c)))
		while to_arr.size() < 8:
			to_arr.append(Color(0, 0, 0, 0))
		var mat := ShaderMaterial.new()
		mat.shader = Palette.swap_shader()
		mat.set_shader_parameter("c_from", from_arr)
		mat.set_shader_parameter("c_to", to_arr)
		_mob_mats[key] = mat
	material = _mob_mats[key]


## Shared enemy<->PC interaction tail (migration step 4 — the block every
## enemy tick used to end with): sword resolution (GOB_body_collide_pc_sword)
## then body touch (enemy_collide_pc_body). Returns true when the kill
## started the death pipeline — the caller must return immediately.
## `sword_ok` false skips the sword (Bubbles); touch still applies.
## GM is_hostile lever (update_Dialogue.gml:736-738: the Halloween candy-
## house creature is forced non-hostile): no contact damage; the sword
## still works (hp-0 trick-or-treaters pop in one hit).
var harmless := false


## GOB_body_collide_pc_body_1a.gml:1-12, the `cs |= 16` test of `me` (BodyHB)
## against Link: this slot's alternate frame, not stunned, alive, and both with x on
## screen. The stun test covers the hit frame itself, because the sword test runs first.
## GOB_update_2a.gml:1 asks for y on screen too; the few that call the test directly
## pass `any_y`. Townspeople (object 135) test every frame (:2): `any_frame`.
func touches_pc(player: Player, me: Rect2, any_y := false, any_frame := false) -> bool:
	if stun_timer != 0 or dstate != DState.NORMAL \
			or not (any_frame or SpinTrap.can_collide_this_frame(update_idx)) \
			or not _box_hit(me, player.body_box()):
		return false
	var o := go_ocs()
	return GmView.ocs_h2(o) and (any_y or o < 224) \
		and not (GmView.ocs(player.xl + (Player.WW >> 1), player.cy(),
			Player.WW, player.hh()) & 4)


# ===================== the GM object script, call by call =============
# For ticks that follow their GM script line by line; each is named after its call.

## dir_to_pc_1.gml: whatever is made as a room starts (pc.state SPAWN) sees Link at the
## room's left edge, so it faces left; later ones see where he is.
static var pc_unplaced := false
var create_dir := 0


func take_create_dir(player: Player) -> void:
	var x := xl + (GameObj.gm_dims(self).x >> 1)
	var pcx := (Player.WW >> 1) if pc_unplaced or player == null else player.xl + (Player.WW >> 1)
	create_dir = 1 if x < pcx else -1


## facing_dir as GameObject_create.gml:48 leaves it.
func first_dir(player: Player) -> int:
	if create_dir == 0:
		take_create_dir(player)
	return create_dir


var touching := false            # cs & 16: kept from frame to frame, like the bit
var clanked := false             # pc_sword_collided_solid_body
var proj_open := true            # GOB_body_collide_pc_proj runs: only inside GOB_update_2a
var ocs_set := -1                # `ocs`, once go_begin() has taken it
var shot_hit := false            # cs & 64: Link's beam or flame went in since the last test


## GO_update_ocs.gml. A script sees where the object stood when its frame began
## (GameObjectB_step.gml -> GO_update_cam_vars), until GOB_update_2 or the script
## itself takes it again.
func go_ocs() -> int:
	return ocs_set if ocs_set >= 0 else _ocs_now()


## GO_update_cam_vars.gml.
func go_cam() -> void:
	ocs_set = _ocs_now()


func _ocs_now() -> int:
	var d := GameObj.gm_dims(self)
	return GmView.ocs(xl + (d.x >> 1), yt + (d.y >> 1), d.x, d.y)


## The start of a tick that follows its script: dead or dying, else the pump's
## `if (timer) timer--`. False = nothing left to do.
func go_begin() -> bool:
	can_draw = false
	if get("dead"):
		return false
	if death_tick():
		return false
	var t = get("timer")
	if t != null and int(t) > 0:
		set("timer", int(t) - 1)
	proj_open = false
	clanked = false
	go_cam()
	return true


## find_rc_solid.gml: from (clm, row) by (dx, dy), the first cell with one of `mask`'s
## bits, inside the camera's part of the room. (-1, -1) = none.
func find_rc_solid(mask: int, clm: int, row: int, dx: int, dy: int) -> Vector2i:
	var x0 := maxi(0, GmView.cam_xl_min() >> 3)
	var y0 := maxi(0, GmView.cam_yt_min() >> 3)
	var x1 := mini(solid_w, GmView.cam_xr_max() >> 3)
	var y1 := mini(solid_h, GmView.cam_yb_max() >> 3)
	for i in 255:
		if clm < x0 or clm >= x1 or row < y0 or row >= y1:
			break
		if solid[row * solid_w + clm] & mask:
			return Vector2i(clm, row)
		clm += dx
		row += dy
	return Vector2i(-1, -1)


## GO_update_cs.gml: the side sensors on the way it moves; at rest the right ones.
func go_cs() -> void:
	update_cs_base(-1 if hspd & 128 else 1)


## updateY.gml: the step, then the gravity. The only cap is 127. Returns its carry: 1
## when a slow rise (240..255) left it where it was.
func go_update_y(grav: int) -> int:
	var v := vspd
	var up := 1 if v >= 240 and vspd_sub + ((v & 15) << 4) > 255 else 0
	step_y_44()
	vspd = (vspd + grav) & 255
	if v < 128 and vspd > 127:
		vspd = 127
	return up


## GO_vspd_update1.gml.
func go_vspd_update1() -> void:
	if cs & 8 and vspd & 128:
		vspd = 0


## solid_clip_correction(vspd && vspd < 128); vspd = 0;
func go_land() -> void:
	solid_clip_correction(1 if vspd != 0 and vspd < 128 else 0)
	vspd = 0


## GOB_update_1.gml: the pushback speed; `decay` counts it down.
func gob_1(decay: bool) -> void:
	if hspd_pushback != 0:
		if decay:
			pushback_tick()
		else:
			hspd = hspd_pushback


## GOB_update_2a.gml: the sword, then the body unless the sword clanked. The script
## itself hurts the PC with collide_pc(). True = killed; most scripts run on to their end
## all the same, one that is no longer state_NORMAL is only not hit or touched again.
func gob_2a(player: Player, me := Rect2()) -> bool:
	proj_open = GmView.ocs_hv2(go_ocs())
	if player == null or player.dead_flag or not proj_open:
		touching = false                      # cs &= 15
		_sword_latch = false
		gob_2b(player)
		return false
	if dstate != DState.NORMAL:
		touching = false
		_sword_latch = false
		return false
	if me.size.x <= 0:
		me = body_box()
	var r := resolve_sword_hit(player, me)
	if r == CLANKED:
		clanked = true
	if r == 2:
		touching = false
		return true
	if not clanked:                           # a shield may have clanked before
		touching = touches_pc(player, me)
	return false


## GOB_is_out_of_bounds_y.gml, for what no room row made (those fall out of the room in
## main._tick_prxm).
func go_out_y() -> bool:
	if spawn_idx >= 0 or yt < GmView.cam_yb_max() + 24 or not is_in_group("enemies"):
		return false
	queue_free()
	return true


## GOB_update_2.gml: nothing at all, not even the stun count, outside x ocsHV1.
func gob_2(player: Player, me := Rect2()) -> bool:
	go_cam()
	if go_out_y():
		return false
	if not GmView.ocs_hv1(go_ocs()):
		touching = false
		_sword_latch = false
		gob_2b(player)
		return false
	vitals_tick()
	return gob_2a(player, me)


## GOB_update_2b.gml + in_despawn_dist.gml, for what a spawner or another enemy made
## (the rooms' own rows are main._tick_prxm's).
func gob_2b(player: Player) -> void:
	if spawn_idx >= 0 or player == null or not is_in_group("enemies"):
		return
	var x := xl + (GameObj.gm_dims(self).x >> 1)      # in_despawn_dist reads x itself
	var og := EnemyAmbush.view_xl_og(player.xl + 8)
	if x < og - 352 or x > og + 255 + 352:
		queue_free()


## GOB_body_collide_pc_body_1a.gml alone: it can hurt, but the sword cannot reach it.
func gob_body_1a(player: Player, me := Rect2()) -> void:
	touching = player != null and not player.dead_flag \
		and touches_pc(player, me if me.size.x > 0 else body_box(), true)


## if (cs & 16) enemy_collide_pc_body();
func collide_pc(player: Player) -> void:
	if touching and not harmless and player != null:
		player.take_damage_from(xl + (GameObj.gm_dims(self).x >> 1), false, attack_level, -1, self)


func combat_tail(player: Player, sword_ok := true, me := Rect2()) -> bool:
	if player == null or player.dead_flag:
		return false
	if me.size.x <= 0:
		me = body_box()
	var r := resolve_sword_hit(player, me) if sword_ok else 0
	if r == 2:
		return true
	if r != CLANKED and not harmless and touches_pc(player, me):
		var w: int = get("ww") if get("ww") != null else 16
		player.take_damage_from(xl + (w >> 1), false, attack_level, -1, self)
	return false


# ---- byte helpers: forwarders to the core kernel (migration step 2) ----
static func abs8b(v: int) -> int:
	return FixedMath.abs8b(v)

static func byte_to_int(v: int) -> int:
	return FixedMath.byte_to_int(v)

static func byte_dir(v: int) -> int:
	return FixedMath.byte_dir(v)

static func bit_dir(v: int) -> int:
	return FixedMath.bit_dir(v)


# ---- collision ----
func collide_solid_grid(px: int, py: int) -> int:
	if px >= 0 and py >= 0 and (px >> 3) < solid_w and (py >> 3) < solid_h:
		return solid[(py >> 3) * solid_w + (px >> 3)]
	return 0

## add_to_solid_inst_list: the first dead slot, else the end of the list.
func add_to_solid_insts(type: int) -> void:
	solid_type = type
	if solid_insts.find(self) > 0:                    # GML truth: slot 0 counts as "not there"
		return
	for i in solid_insts.size():
		if not _inst_live(solid_insts[i]):
			solid_insts[i] = self
			return
	solid_insts.append(self)


## point_in_rect.gml: both far edges count.
static func point_in_rect(px: int, py: int, x: int, y: int, w: int, h: int) -> bool:
	return px >= x and px <= x + w and py >= y and py <= y + h


static func _inst_live(n) -> bool:
	return is_instance_valid(n) and not (n as Node).is_queued_for_deletion()


func any_solid_inst() -> bool:
	return not solid_insts.is_empty()


## collide_solid_inst: the newest solid object whose box holds the pixel.
func collide_solid_inst(px: int, py: int) -> GameObj:
	var i := solid_insts.size() - 1
	while i >= 0:
		if _inst_live(solid_insts[i]):
			var g := solid_insts[i] as GameObj
			if g.solid_type != 0 and g.dstate == DState.NORMAL and g.solid_box.has_point(Vector2i(px, py)):
				return g
		i -= 1
	return null


## inst_collide_solid_type: the solid object at the pixel (not itself), else the tile.
func inst_collide_solid_type(px: int, py: int) -> int:
	if not solid_insts.is_empty():
		var g := collide_solid_inst(px, py)
		if g != null and g != self:
			return g.solid_type
	return collide_solid_grid(px, py)


## update_go_xy_on_moving_platform: everyone standing on this object moves along: Link, the
## enemies (GOB1), townsfolk and items. A wall in the way stops the sideways part only.
func carry_riders(dx: int, dy: int, player: Player) -> void:
	if dx == 0 and dy == 0:
		return
	if player != null:
		player.ride_step(self, dx, dy)
	if not is_inside_tree():
		return
	for n in get_tree().get_nodes_in_group("enemies"):
		if n == self or n == player or not _inst_live(n):
			continue
		if n is ItemPickup:
			(n as ItemPickup).ride_step(self, dx, dy)
		elif n is NPC:
			(n as NPC).ride_step(self, dx, dy)
		elif n is GameObj and (n as GameObj).is_gob1():
			# update_GameObjectMgr.gml steps every GOB1 after the GOB2 list the smasher trap is
			# in, so an enemy is drawn where the ride took him, whichever of the two came first here
			var e := n as GameObj
			var was := Vector2(e.xl, e.yt)
			e.ride_step(self, dx, dy)
			e.position += Vector2(e.xl, e.yt) - was


func ride_step(on: GameObj, dx: int, dy: int) -> void:
	if btm_inst != on:
		return
	if dx != 0:
		_ride_scan(1 if dx > 0 else -1)
		if (cs & 3) == 0 or (1 if cs & 1 else -1) != (1 if dx > 0 else -1):
			xl += dx
	yt += dy                             # its picture follows with its own update_EF11
	y_change += dy


## GO_update_cs looking the way the platform goes
func _ride_scan(dir: int) -> void:
	update_cs_base(dir)


## A GOB1 (Enemy) descendant: by its object name, or by the update list it was put in.
func is_gob1() -> bool:
	return GOB1_OBJS.has(combat_objver.substr(0, maxi(0, combat_objver.length() - 2))) or dl_gob1.has(self)


# The sensor scan lives in the CSSensors component; these stay as facades so
# every subclass call site (update_cs_base/cs_btm_colliding) is unchanged.
## csBtmColliding_1a: solid always, one-way only when qualified.
func cs_btm_colliding() -> int:
	return sensors.btm_colliding(self)

## GO_update_cs_1 (generic part). hspd_dir_now: -1/+1 facing of motion.
func update_cs_base(hspd_dir_now: int) -> void:
	sensors.scan(self, hspd_dir_now)


# ---- movement steps (velocity math lives in the Motion44 component) ----
## updateX: 4.4 fixed-point horizontal (also used vertically by GOs).
func step_x_44() -> void:
	xl += motion.step_x()

func step_y_44() -> void:
	var dy := motion.step_y()
	yt += dy
	y_change += dy

## updateY2 (PC): whole-pixel vspd, fractional gravity accumulator.
func update_y2(grav_add: int, term_vel: int) -> void:
	var dy := motion.step_y_whole(grav_add, term_vel)
	yt += dy
	y_change += dy

## solid_clip_correction: on a solid object the feet go to its top; on tiles they snap to the
## tile's top, and he pops up 8 if the cell above is a floor too.
func solid_clip_correction(is_landing: int) -> int:
	var y_prev := yt
	var b0 := cs_btm[0] as Vector2i
	var b1 := cs_btm[1] as Vector2i
	var foot_y := yt + b0.y
	if btm_inst != null:
		if foot_y < btm_inst.solid_box.position.y + 8:
			var h := gm_dims(self).y >> 1
			yt = btm_inst.solid_box.position.y - h - h
		return yt - y_prev
	if foot_y == 0:
		return 0
	var x0 := (solid_w << 3) - 1
	var x1 := gm_clamp(xl + b0.x, 0, x0)
	var x2 := gm_clamp(xl + b1.x, 0, x0)
	if not (collide_solid_grid(x1, foot_y - 1) & 255) and not (collide_solid_grid(x2, foot_y - 1) & 255):
		return 0
	if (foot_y >> 3) >= 0 and (foot_y >> 3) < solid_h:
		var frac_y := foot_y & 7
		if frac_y == 0 and (is_landing == 0 or _on_breaking_floor(x1, x2, foot_y - 1)):
			return 0
		var new_top := (foot_y >> 3) << 3
		new_top -= (1 if frac_y == 0 else 0) << 3
		new_top -= foot_y - yt
		yt = new_top
		if is_landing and not _on_breaking_floor(x1, x2, yt + b0.y - 1) and sensors.btm_colliding(self, -1):
			yt -= 8
	return yt - y_prev


## The kinds of item an enemy drops ignore a floor that can break (DropFall).
func _on_breaking_floor(_x1: int, _x2: int, _py: int) -> bool:
	return false

class_name Projectile
extends GameObj
## Enemy projectile (Projectile_update_1a/3a): 4.4 movement both axes,
## per-frame vspd_adj arc gravity capped at vspd_MAX; collides with the PC
## (shield, then body) through its GM BodyHB on alternate frames keyed on its
## GOC pool slot, and despawns at the GM view edge (GO_update_ocs bits).
##
## Coordinates: (xl, yt) is the GM instance top-left on the placement sprite.
## Every shot sprite is 8x16 origin (4,8) (sprites_meta: spr_Placement_08x16
## 529 and all GO_sprite_init art 357..382), so GM x = xl + 4, y = yt + 8
## (set_xlyt.gml / set_xy.gml:13-14). The one exception is "energyball"
## (SpikeBall1 v2, spr_EnergyBall_1a 16x16 origin (8,8), SpikeBall1_init_1:16):
## its port (xl, yt) is the GM CENTRE - (4, 4) (boss_ganon2.gd caller
## convention), so GM x = xl + 4, y = yt + 4, GM xl = xl - 4, GM yt = yt - 4.

const VSPD_MAX := 112          # GM init_vars_goc_1a vspd_MAX
const GOC_POOL := 32           # GameObjectMgr_Create.gml:16-20: dl_goc1 = 32 slots

var kind := "spear"
var vspd_adj := 0
var facing := 1
var reflected := false
## init_vars_goc_1a.gml:8 despawn_offscreen_hor = 1; cleared by init_Bolo:4,
## init_Flame2:5, init_RisingBubble:10 (make() below) and by the Balshot shot
## (Balshot_update.gml:19, applied in _enter_tree). Read by Projectile_update_1a
## .gml:15 as argument0: 1 = despawn on ANY view exit, 0 = only a vertical exit.
var despawn_offscreen_hor := true
## GM update_idx (the inherited GameObj field) is, for a shot, its dl_goc1
## slot (addToProjectileList.gml:1-19, avail_uidx_goc.gml) — assigned in
## _enter_tree; -1 = unlisted (never in a tree, or the pool was full).
## The 32 dl_goc1 slots (GameObjectMgr_Create.gml:16-20). A slot is free when
## empty, freed, or its shot left the tree / is queued for deletion — the port
## form of avail_uidx_goc.gml:4-22 (undefined / !instance_exists / <= 0 / -4 /
## !state: every port `state = 0` site is a queue_free).
static var _slots: Array = []
## react_shield per kind — the LAST data_go_prop3 write per OBJVER in
## GameObjectData_Create.gml (constants :79-94: PSa2 65537 = $010001, PSa4
## 65793 = $010101, PSa5 131329 = $020101, PSb2 65538 = $010002, PSc3 1028 =
## $000404, PSc5 66565 = $010405). The shipped build runs with
## g.mod_REFLECT_more_obj = 1 (init_mod_control_props.gml:83, the last write of
## :82-83), so the `if (g.mod_REFLECT_more_obj)` re-writes that OR in PSc3 win.
## Decoded by Projectile_collision_1a.gml:21-27: byte0 = the bits, byte1 masks
## which of them are CONDITIONAL (s2 = byte1 & byte0; s1 = byte0 ^ s2): reverse
## (4) needs REFLECT (g.spells_active & 32), bounce (2) / disintegrate (1) need
## REFLECT or the LV2 _SHIELD item (f.items & 4096); C1 (reverse) wins over C2
## over C3. byte2 == 2 -> _StrikeSolid, else _HitShield (:60-67).
const REACT_SHIELD := {
	"spark": 0x010001,         # ProjectileHostile PSa2          (:1353)
	"axe": 0x020505,           # Axe PSa5|PSc3                   (:1362)
	"bolo": 0x020101,          # Bolo PSa5                       (:1369)
	"boomerang": 0x010002,     # Boomerang PSb2                  (:1375)
	"bullet1": 0x010405,       # Bullet1 v1 PSa2|PSc3            (:1386)
	"bullet1v2": 0x010405,     # Bullet1 v2 PSa2|PSc3            (:1390)
	"bullet2": 0x010405,       # Bullet2 PSa2|PSc3               (:1400)
	"dripdrop": 0x010101,      # Drop PSa4                       (:1407)
	"fireball1": 0x010505,     # Fireball1 v1/v2 PSa4|PSc3       (:1418, :1422)
	"fireball2": 0x010101,     # Fireball2 v1 PSa4 (_PS1)        (:1431, :1436)
	"fireball2v2": 0x010101,   # Fireball2 v2 PSa4 (_PS1)        (:1431, :1437)
	"fireball2v3": 0x010101,   # Fireball2 v3 PSa4 (_PS1)        (:1431, :1438)
	"flame1": 0x010101,        # Flame1 PSa4                     (:1444)
	"flame2v1": 0x010101,      # Flame2 v1 PSa4                  (:1451)
	"flame2v2": 0x010101,      # Flame2 v2 PSa4                  (:1452)
	"mace1": 0x020505,         # Mace1 PSa5|PSc3                 (:1461)
	"mace2": 0x020505,         # Mace2 PSa5|PSc3                 (:1471)
	"risingbubble": 0x010101,  # RisingBubble v1/v2 PSa4         (:1479-1480)
	"rock1": 0x010001,         # Rock1 PSa2                      (:1486)
	"rock2": 0x010406,         # Rock2 PSb2|PSc3                 (:1495)
	"rock3": 0x010101,         # Rock3 PSa4                      (:1502)
	"soundwave": 0x010405,     # SoundWave PSc5                  (:1508)
	"spear": 0x010002,         # Spear PSb2                      (:1514)
	"energyball": 0x010002,    # SpikeBall1 v2 PSb2              (:1522)
	"swordbeam_e": 0x010002,   # SwordBeam PSb2                  (:1528)
}
var collided_shield := false   # Projectile_collision_1a:1-4 — blocked shots
                               # never interact with the PC again
# Contact tier passed to PC_take_damage: GM loads EVERY spawned GOC's
# attack_level from the data grid (GO_set_prop_values.gml:7-8 reads the
# data_go_prop2 "_AttackLevel" column) — the old "projectiles default 0, no
# data rows" ledger claim was WRONG; combat.json carries the real per-object
# tiers, mapped per pkind below (make() applies them). Shooters that override
# per-shot (Balshot_update:21, Helmethead_update:85) still set attack_level
# after make().
const ATK_LV := {                # combat.json objects[<name>][ver].atk_lvl
	"boomerang": 3,   "axe": 4,        "bolo": 3,        "mace1": 5,
	"mace2": 4,       "bullet1": 1,    "bullet1v2": 1,   "bullet2": 4,
	"fireball1": 2,   "fireball2": 6,  "fireball2v2": 7,   "fireball2v3": 5,   "flame1": 4,     "flame2v1": 5,
	"flame2v2": 5,    "dripdrop": 1,
	"rock1": 1,       "rock2": 2,      "rock3": 2,       "risingbubble": 1,
	"soundwave": 4,   "swordbeam_e": 4, "energyball": 3,  "spear": 2,
}   # flame2v1 = Flame2 v01; energyball = SpikeBall1 v02
## GM object (+ ver) behind each port kind — the data_go_prop rows that
## GO_set_prop_values.gml:3-4 loads BodyHB_idx from (combat.json objects =
## GameObjectData_Create rows). Object ids: objects_order.txt 229-250.
const GM_OBJ := {
	"axe": ["Axe", 1],               "bolo": ["Bolo", 1],
	"boomerang": ["Boomerang", 1],   "bullet1": ["Bullet1", 1],
	"bullet1v2": ["Bullet1", 2],     "bullet2": ["Bullet2", 1],
	"dripdrop": ["Drop", 1],         "fireball1": ["Fireball1", 1],
	"fireball2": ["Fireball2", 1],   "fireball2v2": ["Fireball2", 2],
	"fireball2v3": ["Fireball2", 3],
	"flame1": ["Flame1", 1],
	"flame2v1": ["Flame2", 1],       "flame2v2": ["Flame2", 2],
	"mace1": ["Mace1", 1],           "mace2": ["Mace2", 1],
	"risingbubble": ["RisingBubble", 1], "rock1": ["Rock1", 1],
	"rock2": ["Rock2", 1],           "rock3": ["Rock3", 1],
	"soundwave": ["SoundWave", 1],   "spear": ["Spear", 1],
	"swordbeam_e": ["SwordBeam", 1], "energyball": ["SpikeBall1", 2],
	"spark": ["ProjectileHostile", 1],
	"bossexplosion": ["BossExplosion", 1],
}
## Shots built by spear() whose caller swapped in its own art are NOT Spears.
## Helmethead / Barba / Thunderbird now fire their real objects (make
## "bullet1" / "fireball2" / "fireball2v2", R-C); the remaining swapped-art
## caller is spawner.gd's "bubble" emit. Row 48 (HBy, the Bullet1 / Fireball2
## BodyHB) stands in whenever spear_parts() is empty.
const SWAPPED_SPEAR_OBJ := ["Bullet1", 1]
## react_body (data_go_prop3 arg 2): PBa1 = 1 for Flame1 / Flame2
## (GameObjectData_Create.gml:1444, :1451-1452), PBb1 = 2 for every other shot.
## Projectile_collision_1a.gml:74-77: the shot survives a PC body hit only when
## (react_body & 255) == 1.
const REACT_BODY_PERSIST := ["flame1", "flame2v1", "flame2v2"]
var owner_go: Node = null      # boomerang catch-back / reflected-soundwave target
## GM state_EXPLODE disintegrate (Projectile_step.gml:14-40): the counter runs
## +1/frame from its seed to 256->0 = death; the art alternates sprites
## 361/362 (spr_Projectile_Disintegrate1/2) on `counter & 8`. Seeds: shield
## disint 242 (Projectile_collision_1a:57), Bullet1-on-terrain 244
## (update_Bullet1:3), SpikeBall explode 242 (SpikeBall1_update:29), the
## LockedDoor open spark 240 (LockedDoor_update:7-14). -1 = live.
var _disint := -1
static var _disint_tex: Array = []


func start_disint(c0: int) -> void:
	_disint = c0
	collided_shield = true          # a dying shot never touches the PC again
	if _disint_tex.is_empty():
		_disint_tex = [load("res://assets/enemies/spr_Projectile_Disintegrate1_0.png"),
			load("res://assets/enemies/spr_Projectile_Disintegrate2_0.png")]
	if _mob_idx != "" and GameObj.room_dark_level >= 0:
		apply_mob_palette(_mob_idx, _mob_dungeon)   # EXPLODE is lit (GO_pal_qual_lit)
	queue_redraw()


## Projectile_udd.gml:8-19 lit test: rm_pal_qual_lit() (the port's
## room_dark_level < 0) || GO_pal_qual_lit() = state EXPLODE / DROP or an
## always-bright family; for shots that is Fireball1/2 + Flame1/2 (objects
## 236-239, GO_pal_qual_lit.gml:1). Those draw LIT (+PI_LIT1) in dark rooms.
const LIT_KINDS := ["fireball1", "fireball2", "fireball2v2", "fireball2v3",
	"flame1", "flame2v1", "flame2v2"]


func apply_mob_palette(idx: String, dungeon: bool = false) -> void:
	# BossExplosion: update_BossExplosion never runs GO_add_palidx_set -> lit
	if GameObj.room_dark_level >= 0 and (kind in LIT_KINDS or _disint >= 0
			or kind == "bossexplosion"):
		var keep := GameObj.room_dark_level
		GameObj.room_dark_level = -1
		super.apply_mob_palette(idx, dungeon)
		GameObj.room_dark_level = keep
		return
	super.apply_mob_palette(idx, dungeon)


## One-shot disintegrate poof (the GM GOC-229 spark idiom — LockedDoor spawns
## a ProjectileHostile straight in state_EXPLODE at counter 240).
static func spark(px: int, py: int) -> Projectile:
	var p := Projectile.new()
	p.kind = "spark"
	p.xl = px
	p.yt = py
	p.position = Vector2(px, py)
	p.apply_mob_palette("ORG")
	p.start_disint(240)
	return p
var life := 0                  # flame1 lifetime (frames); 0 = unlimited
var fb_timer := 0              # Fireball2 ver 3 timer (init_Fireball2.gml:10-11)
var float_tmr := 0             # Flame1 hover: suspends the fall N frames (Carock ATK_2)
var proj_ver := 1              # GM projectile_VER (spawner-set; Ache fireball = 2)
var _counter := 0              # per-kind phase counter
var facing_spawn := 1          # boomerang: the side it was thrown to
var high_attack := false       # boomerang: Goriya's low throw (BVR_ATK2) drifts down
var _bmr_catch := false        # boomerang: this frame's catch test runs
var _reversals := 0            # mace2 out-and-back count
var _landed := false           # flame2v1: update_Flame2 has_landed
var will_slide := false        # flame2v1: 25% slide-toward-PC roll (ver 1)
var launch_t := 0              # flame2v2: init_Flame2 ver-2 Launch_timer (16)
var control := 7               # dripdrop: init_Drop:4 default; the spawner rolls
                               # _RAND & 7 — only control==0 (BLU) converts
var _tex: Texture2D
var _tex_b: Texture2D          # axe tumble frame / flame2v1 landed art

## The energy ball's palette (Ganon2_init2.gml: build_pal(C_WHT1, C_ORG2, C_ORG1, C_BLK1)
## over PI_MOB_PUR). SpikeBall1_udp's four-step cycle never shows: Projectile_udd.gml ends
## with palidx = palidx_base.
const EB_PAL := [Color("#FCFCFC"), Color("#FC9838"), Color("#FCD8A8"), Color("#010101")]


## The Spear (obj 247) is a TWO-sprite projectile. init_Spear.gml:1-2 fills
## dl_sprites [0] = 359 spr_Spear_piece1 (the head, tip on the art's right),
## [1] = 360 spr_Spear_piece2 (the shaft); :3 GO_set_sprite(dl_sprites[0]).
const SPEAR_P1 := "res://assets/enemies/spr_Spear_piece1_0.png"
const SPEAR_P2 := "res://assets/enemies/spr_Spear_piece2_0.png"
static var _spear_tex: Array = []


static func _spear_load() -> void:
	if _spear_tex.is_empty():
		_spear_tex = [load(SPEAR_P1), load(SPEAR_P2)]


## Moblin's thrown spear preset: GOC1_create + init_Spear (vspd_adj 2,
## init_Spear.gml:4) + the Moblin_update.gml:39-40 throw bytes (hspd 40*dir =
## 2.5 px/f, vspd 232 = -1.5 px/f). `pal` = the thrower's palidx_def that GM
## passes as GOC1_create's 7th arg (Moblin_update.gml:37; applied after init2,
## GOC1_create.gml:52-55); default ORG = Moblin01 / Grunt01 PIa
## (GameObjectData_Create.gml:69,1227,1236). A spawned spear whose owner_go is
## set re-reads the owner's palette on entering the tree (adopt_thrower_palette).
## `_map_w` is unused: GM despawns at the VIEW edge (Projectile_update_1a.gml:
## 8-18), not at the room edge; kept positional for the existing callers.
static func spear(px: int, py: int, dir: int, _map_w: int, pal := "ORG") -> Projectile:
	var p := Projectile.new()
	p.xl = px
	p.yt = py
	p.facing = dir
	p.hspd = (40 * dir) & 255      # 2.5 px/f
	p.vspd = 232                   # -1.5 px/f arc
	p.vspd_adj = 2
	_spear_load()
	p._tex = _spear_tex[0]
	p.apply_mob_palette(pal)
	p.set_own("Spear", 1)
	p.attack_level = ATK_LV.spear    # Spear v01 atk_lvl 2 (data grid)
	return p


## draw_Spear.gml:5-6 / usd_Spear.gml:12-13: spr_L = dl_sprites[facing_dir == 1],
## spr_R = dl_sprites[facing_dir != 1]; spr_L at drawX, spr_R at drawX + 8,
## both with xScale = facing_dir (usd_Spear.gml:2-3) and palidx_def.
## Geometry: sprite_index is the Spear placement sprite 359 (8x16, origin
## (4,8); GameObject_create_3a -> GO_sprite_init), so x = xl + 4 and
## y = yt + 8 (set_xlyt); drawX = x, drawY = y + DRAW_YOFF 1 (Projectile_init
## .gml:7, update_draw_xy). Origin 4 = half the 8-px width, so each piece
## covers the same 8 columns mirrored or not: spr_L = local [0,8), spr_R =
## local [8,16); art top = drawY - 8 = yt + 1.
## Returns [[Texture2D, local_x0, local_y0, mirrored], [..]] (left piece
## first; local_y0 = art top - yt = 1), or []
## when this node is not drawing Spear art (spear() callers that swap _tex
## for their own shot art keep the single-sprite draw).
## Each entry carries a 5th flag: true = draw under PI_PC1 (the adj-frame tip
## flash, usd_Spear.gml:7-11: spr_L mirrored again + palIdx_L = PI_PC1, keyed
## on is_proj_spr_adj_frame / GameObj.go_mgr_counter).
var _spear_pc_node: Node2D = null


static func _draw_spear_piece(ci: CanvasItem, part: Array) -> void:
	var ptex: Texture2D = part[0]
	var x0: int = part[1]
	var y0: int = part[2]
	if part[3]:
		ci.draw_set_transform(Vector2(x0 + 8, 0), 0.0, Vector2(-1, 1))
		ci.draw_texture(ptex, Vector2(0, y0))
		ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	else:
		ci.draw_texture(ptex, Vector2(x0, y0))


## draw_Spear.gml:6 spr_L under palIdx_L = PI_PC1 on the adj frame.
func _draw_spear_pc() -> void:
	if _disint >= 0 or _pc_mat == null:
		return
	for part in spear_parts():
		if part[4]:
			_draw_spear_piece(_spear_pc_node, part)


func spear_parts() -> Array:
	if kind != "spear" or _tex == null or _tex.resource_path != SPEAR_P1:
		return []
	_spear_load()
	var face_r := facing == 1
	var mir := facing < 0                       # xScale = facing_dir
	# usd_Spear.gml:7-11 (here :40-44 of the cat): on the adj frame xScale_L
	# *= -1 and palIdx_L = PI_PC1 (the 5th entry flags the PC palette)
	var adj := is_proj_spr_adj_frame()
	return [[_spear_tex[1 if face_r else 0], 0, 1, (not mir) if adj else mir, adj],
		[_spear_tex[0 if face_r else 1], 8, 1, mir, false]]


## GOC1_create.gml:52-55 applies the thrower's palidx_def AFTER init2 and
## usd_Spear.gml:4-5 draws both halves with it. main.spawn_enemy_shot sets
## owner_go before add_child, so the spear inherits whatever palette the
## thrower currently carries (_mob_idx + dungeon set) here.
func adopt_thrower_palette() -> void:
	if kind != "spear" or not is_instance_valid(owner_go) or not (owner_go is GameObj):
		return
	var og := owner_go as GameObj
	if og._mob_idx != "":
		apply_mob_palette(og._mob_idx, og._mob_dungeon)


## Projectile_init.gml:8 update_idx = addToProjectileList(id) — every shot
## (incl. the LockedDoor spark) takes the lowest free dl_goc1 slot when it is
## created. addToProjectileList.gml:2-13: the spawners' uIdxSwap_goc is the
## same avail_uidx_goc result, so the slot is always the lowest free index.
## Pool full -> -1: the shot is never stepped (update_GameObjectMgr.gml:52-68
## walks dl_goc1 only) and the :79-94 sweep destroys it on the next
## !(g.counter1 & 3) frame (:79, :88-93 `ds_list_find_index(dl_goc1, id) ==
## -1`). Until then it is inert: unstepped, so never drawn (can_draw_self is
## cleared every A2, set_go_can_draw_self g_Step_A2.gml:1) and holding no slot;
## the port frees it at once — the same observable result. Balshot_update.gml:19 clears despawn_offscreen_hor on its shot
## inside the GOC1_create with-block (owner_go = the shooter, set before
## add_child by main.spawn_enemy_shot).
func _enter_tree() -> void:
	adopt_thrower_palette()
	if owner_go is EnemyBalshot:
		despawn_offscreen_hor = false
	update_idx = avail_uidx_goc(GOC_POOL)
	if update_idx == -1:
		queue_free()
		return
	_slots[update_idx] = self


## GameObject destroy (GO_destroy_1a.gml:10-16) / room clear
## (GameObjectMgr_Room_Start.gml:13-16, :41-46) empty the slot.
func _exit_tree() -> void:
	if update_idx >= 0 and update_idx < _slots.size() and _slots[update_idx] == self:
		_slots[update_idx] = null


static func _slot_free(i: int) -> bool:
	var n: Variant = _slots[i]
	if n == null or not is_instance_valid(n):
		return true
	if n is Node:
		var nd := n as Node
		return nd.is_queued_for_deletion() or not nd.is_inside_tree()
	return false


## BossExplosion (obj 249) runs Projectile_init too (GameObjectData_Create.gml
## :1532 data_go_scr ini1 = script 1031 = Projectile_init) and so holds a
## dl_goc1 slot for its g.BossExplosion_Inst_DURATION = 15 frames
## (g_Create.gml:1108; init_BossExplosion.gml:6, update_BossExplosion.gml:1-14).
## Its spawners skip the puff while the pool is full (Ganon2_update.gml:97,
## :159; Ganon3_update.gml:223, :236; state_EXPLODE_step.gml:41, :48 — the
## GOC1_create calls at Ganon2 :108, :173, Ganon3 :231, :244, state_EXPLODE_step
## :45, :52); NPC_B_update.gml:172 does not gate, and a -1 there is never
## stepped or drawn (see _enter_tree). A port puff that is not a Projectile
## node claims its slot here with the node that owns it (the slot frees itself
## if that node leaves the tree) and releases it when its 15-frame timer ends.
## Returns the slot, or -1 = no slot (skip the puff).
static func claim_slot(holder: Object) -> int:
	var i := avail_uidx_goc(GOC_POOL)
	if i != -1:
		_slots[i] = holder
	return i


static func release_slot(i: int, holder: Object) -> void:
	if i >= 0 and i < _slots.size() and _slots[i] == holder:
		_slots[i] = null


## avail_uidx_goc.gml: the lowest free slot below clamp(n, 1, 32), else -1.
static func avail_uidx_goc(n: int) -> int:
	if _slots.size() != GOC_POOL:
		_slots.resize(GOC_POOL)
	for i in clampi(n, 1, GOC_POOL):
		if _slot_free(i):
			return i
	return -1


## True while the shared GOC pool has a free slot — GM avail_uidx_goc(32) != -1.
## dl_goc1 holds only instances that ran Projectile_init (addToProjectileList is
## called from Projectile_init.gml:8 alone): every ProjectileHostile child,
## including the BossExplosion puffs (claim_slot above). Other "goc"-group
## members (the Ganon3 bot is a GameObject_create GOB, Ganon3_SlimeSpawn_update
## .gml:11) do not count. `_tree` kept for the existing callers.
static func pool_free(_tree: SceneTree) -> bool:
	return avail_uidx_goc(GOC_POOL) != -1


## state_EXPLODE_step.gml:39-46 (mod_BossExplosionsCenteredOnBoss = 1,
## init_mod_control_props.gml:167): on even g.counter1 with a free GOC slot,
## GOC1_create(_XL, _YT, facing_dir, 249 BossExplosion, 1, id) at
##   _XL = ((x - 8) + (RandomOG[2 + update_idx] & 15)) - 8
##   _YT = ((y - 16) + (RandomOG[1 + update_idx] & 31)) - 7
## (x, y = the dying boss's GM origin). The puff takes a real dl_goc1 slot
## (_enter_tree). It is created mid-pump, so the dl_goc1 walk (update_
## GameObjectMgr.gml:52-69) runs its first update the same frame: timer
## BossExplosion_Inst_DURATION 15 (g_Create.gml:1108) -> 14. Returns the
## added puff or null.
static func spawn_boss_explosion(parent: Node, gm_x: int, gm_y: int, uidx: int,
		dir: int) -> Projectile:
	if parent == null or (GameObj.gcounter1 & 1) or avail_uidx_goc(32) == -1:
		return null
	var px := ((gm_x - 8) + (GmRandom.byte(2 + uidx) & 15)) - 8
	var py := ((gm_y - 16) + (GmRandom.byte(1 + uidx) & 31)) - 7
	var pr := make("bossexplosion", px, py, dir, 0)
	pr.fb_timer = 14
	pr.add_to_group("enemies")
	pr.add_to_group("goc")             # dl_goc1 member (despawn_all_goc)
	pr.add_to_group("spawned")
	parent.add_child(pr)
	return pr


## draw_BossExplosion.gml:5-6: the art fills only the left half of its 16x16 picture, so
## it is drawn twice, the second time mirrored about its middle (`at`, origin 8, 8).
static func draw_puff(on: CanvasItem, tex: Texture2D, at: Vector2) -> void:
	if tex == null:
		return
	for sx in [1, -1]:
		on.draw_set_transform(at, 0.0, Vector2(sx, 1))
		on.draw_texture(tex, Vector2(-8, -8))
	on.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## GO_can_collide_this_frame.gml:1 — an odd slot collides on even g.counter1
## frames, an even slot on odd ones (GML `-1 & 1` = 1, so an unlisted shot
## follows the odd rule). Port g.counter1 = GameObj.gcounter1.
static func can_collide_this_frame(idx: int, counter1: int) -> bool:
	return ((idx & 1) != 0 and (counter1 & 1) == 0) \
		or ((idx & 1) == 0 and (counter1 & 1) != 0)


## The GM data row [xoff, yoff, w, h, r] behind this shot's BodyHB
## (init_body_hb_data.gml; HB_ADJ_X/Y 0, HB_ADJ_W/H 1, g_Create.gml:256-259):
## row 48 = (3-1, 7, 3+1, 2+1) = (2, 7, 4, 3) every shot but two; row 49
## (Spear) = (2, 7, 10+1, 2+1) = (2, 7, 11, 3) (:178-186); row 80 (SpikeBall1)
## = centre (8, 8), w 0, h 0, radius 7 (:203-207).
func body_hb_row() -> Array:
	var o: Array = GM_OBJ.get(kind, GM_OBJ.spark)
	if kind == "spear" and spear_parts().is_empty():
		o = SWAPPED_SPEAR_OBJ
	var row: Dictionary = CombatData.obj(str(o[0]), int(o[1]))
	return CombatData.body_hb(int(row.get("body_hb", 0)))


## GM xl / yt of this shot (see the header: only energyball differs).
func gm_xl() -> int:
	return xl - 4 if kind == "energyball" else xl


func gm_yt() -> int:
	return yt - 4 if kind == "energyball" else yt


## update_body_hb_1a.gml:14-19 + update_body_hb.gml:1-4 — world BodyHB
## [BodyHB_xl, BodyHB_yt, w, h, r]. A radius row keeps (xl+xoff, yt+yoff) as the
## circle CENTRE (rectInCirc reads it so, collide_pc_body.gml:3-5).
func body_hb() -> Array:
	var r := body_hb_row()
	return [gm_xl() + int(r[0]), gm_yt() + int(r[1]), int(r[2]), int(r[3]), int(r[4])]


## GO_update_ocs.gml on this shot's GM centre and placement size (8x16, or
## 16x16 for SpikeBall1), against the clamped GM view (GmView).
func gm_ocs() -> int:
	if kind == "energyball":
		return GmView.ocs(xl + 4, yt + 4, 16, 16)
	return GmView.ocs(xl + 4, yt + 8, 8, 16)


## rectInRect.gml (strict on all four edges).
static func rect_in_rect(ax: int, ay: int, aw: int, ah: int,
		bx: int, by: int, bw: int, bh: int) -> bool:
	return ax < bx + bw and ay < by + bh and ax + aw > bx and ay + ah > by


## rectInCirc.gml: circle (cx, cy, rad) vs rect. point_distance < rad is
## evaluated as dx*dx + dy*dy < rad*rad (integers; same ordering as the sqrt).
static func rect_in_circ(cx: int, cy: int, rad: int,
		rx: int, ry: int, rw: int, rh: int) -> bool:
	var rc := 0
	if cx >= rx:
		rc += 1
	if cx >= rx + rw:
		rc += 1
	if cy >= ry:
		rc += 16
	if cy >= ry + rh:
		rc += 16
	if rc == 17:
		return true
	if rc & 17:
		return rect_in_rect(cx - rad, cy - rad, rad << 1, rad << 1, rx, ry, rw, rh)
	var px := rx + (rw if (rc & 2) else 0)
	var py := ry + (rh if (rc & 32) else 0)
	return (cx - px) * (cx - px) + (cy - py) * (cy - py) < rad * rad


static func _ri(r: Rect2) -> Array:
	return [int(r.position.x), int(r.position.y), int(r.size.x), int(r.size.y)]


## Data-driven enemy projectile (per-kind params from the GM init_*/update_*
## scripts; ids resolved by extract_enemies.py into enemies.json "projectile").
## `_map_w` is unused (view-edge despawn, see spear()).
static func make(pkind: String, px: int, py: int, dir: int, _map_w: int) -> Projectile:
	var p := Projectile.new()
	p.kind = pkind
	p.xl = px
	p.yt = py
	p.facing = dir
	p.hspd = (32 * dir) & 255      # GOC1_create default: 2 px/f
	# despawn_offscreen_hor = 0: init_Bolo.gml:4, init_Flame2.gml:5 (both vers;
	# the port "flame2" lob is named for obj 239), init_RisingBubble.gml:10
	if pkind in ["bolo", "flame2v1", "flame2v2", "risingbubble"]:
		p.despawn_offscreen_hor = false
	var pal := "RED"
	var tex := "spr_Rock1"
	match pkind:
		"boomerang":               # update_Boomerang: out, decelerate, return
			tex = "spr_Boomerang1"
			pal = "BLU"
			p._counter = 32        # frames of straight flight before the turn
			p.vspd_adj = 2
			p.facing_spawn = dir
		"axe":                     # update_Axe: straight, 2-frame tumble
			tex = "spr_Axe1"
			p._tex_b = load("res://assets/enemies/spr_Axe2_0.png")
		"bolo":                    # Guma throw: hspd/2, vspd=213, arc 1
			tex = "spr_Bolo1"
			p.hspd = (16 * dir) & 255
			p.vspd = 213
			p.vspd_adj = 1
		"mace1":                   # update_Mace1: straight flat throw (Geru blue)
			tex = "spr_Mace1"
			pal = "BLU"
		"mace2":                   # update_Mace2: out 64f, back 128f, despawn
			tex = "spr_Mace2"
			pal = "BLU"
			p._counter = 64
		"bullet1":                 # update_Bullet1: straight shot, EXPLODES on
			tex = "spr_Bullet1"    # terrain (Balshot); init_Bullet1 palidx BLU
			pal = "BLU"
		"bullet1v2":               # Bullet1 ver 2 (Mau): passes through terrain
			tex = "spr_Bullet1"
			pal = "BLU"
		"bullet2":                 # straight aimed shot (Zora / Tektite)
			tex = "spr_Bullet1"
			pal = "BLU"
		"fireball1":               # straight fireball (Acheman)
			tex = "spr_Fireball1"
			pal = "ORG"
		"fireball2", "fireball2v2", "fireball2v3":    # Fireball2 (obj 237;
			# Barba v1 / v3 bounce, Thunderbird v2): init_Fireball2.gml:1-2
			# sprite 364 spr_Fireball2 + HostileFire_init_1(PI_MOB_RED); :7-9
			# ver 2 vspd_adj = 1; :10-11 ver 3 timer = 255. BodyHB HBy = row 48,
			# react_body PBb1 (GameObjectData_Create.gml:1428-1438);
			# despawn_offscreen_hor stays 1 (neither init touches it).
			tex = "spr_Fireball2"
			pal = "RED"
			if pkind == "fireball2v2":
				p.vspd_adj = 1
			elif pkind == "fireball2v3":
				p.fb_timer = 255
		"flame1":                  # update_Flame1: decelerating floor flame
			tex = "spr_Flame1"
			pal = "ORG"
			p.vspd_adj = 1
			p.life = 255
		"rock1":                   # Ganon2 slot 3 (update_Rock1: bare
			tex = "spr_Rock1"      # Projectile_update_3a, vspd_adj 0;
			p.vspd = 0             # init_Rock1: spr_Rock1 + PI_MOB_RED)
			p.vspd_adj = 0
		"energyball":              # SpikeBall1 ver 2 (Ganon2 slot 1):
			# SpikeBall1_init_1: HSPD1=VSPD1=$20, life timer $140; ver 2 art
			# spr_EnergyBall_1a/1b; SpikeBall1_update: bounces off solids AND
			# the view edges, explodes after 10 bounces or life end.
			tex = "spr_EnergyBall_1a"
			p._tex_b = load("res://assets/enemies/spr_EnergyBall_1b_0.png")
			p.life = 0x140
		"flame2v1":                # Flame2 ver 1 (update_Flame2 / init_Flame2:
			# Ganon2 slot 2, also Rebonack statues/Ganon3/Atta in GM): flies
			# as spr_Fireball2, lands on the floor cell (snap y to the 8-grid,
			# bounce when landing at vspd $20..$7F -> vspd $F0), then burns as
			# spr_Flame1 — 25% slide toward the PC at ±$10 for $FF frames,
			# else parked $30 frames — and despawns (state=0). PI_MOB_RED
			# (HostileFire_init_1). Fired by Atta (Atta_init2:12-13) and
			# Fokkeru (Fokkeru_init2:1-4) with vspd 224 / hspd 16*dir.
			tex = "spr_Fireball2"
			p._tex_b = load("res://assets/enemies/spr_Flame1_0.png")
			p.vspd_adj = 1         # init_Flame2:17
		"flame2v2":                # Flame2 ver 2 (Barba ATTACK3 geyser, #205 S2):
			# init_Flame2:19-27 — 16f launch hold at the pit (frozen, crackling),
			# then hspd (14*dir)&255 / vspd 212 under gravity; will_slide is
			# pre-rolled at INIT (!irandom(9) = 10%), not at landing.
			tex = "spr_Fireball2"
			p._tex_b = load("res://assets/enemies/spr_Flame1_0.png")
			p.launch_t = 16
			p.hspd = 0
			p.vspd = 0
			p.vspd_adj = 0         # armed at launch end (update_Flame2:1-13)
			p.will_slide = GmEngineRng.irandom(9) == 0   # init_Flame2.gml:21 !irandom(9)
		"dripdrop":                # the Drop (obj 235; Spawner_Drop ver-1 drip):
			# init_Drop — spr_Drop1(382), PI_MOB_RED, vspd_adj 1; the spawner
			# zeroes hspd/vspd and rolls `control` (BLU recolor when 0)
			tex = "spr_Drop1"
			p.hspd = 0
			p.vspd = 0
			p.vspd_adj = 1
		"rock2":                   # Octorok/Aneru/Bago spit -- update_Rock2:1-4
			p.vspd = 254           # pins vspd = -vspd_adj every frame (flat
			p.vspd_adj = 2         # once +adj cancels) UNTIL shield-clanked;
			                       # then the adj-2 gravity arcs it down
			                       # (init_Rock2:3)
		"rock3":                   # dropped rock (Boon): falls, breaks on solid
			p.hspd = 0
			p.vspd_adj = 1
		"risingbubble":            # rises, wiggling +-4 every 16f (Bagin)
			tex = "spr_Rising_Bubble_01"
			p.hspd = 4
			p.vspd = 228
		"soundwave":               # Wizard wave (PSc5): the shield stops it
			tex = "spr_SoundWave1" # (disintegrates); REFLECT returns it to
			                       # its caster (Projectile_collision_1a:25)
		"swordbeam_e":             # Fokka's beam: straight
			tex = "spr_Enemy_Sword_beam"
		"bossexplosion":           # BossExplosion (obj 249): init_BossExplosion
			# .gml:1-6 depth -27, sprites 377/379 (g_Create.gml:1106-1107),
			# PI_MOB_ORG, timer = BossExplosion_Inst_DURATION 15
			tex = "spr_Explosion1A"
			pal = "ORG"
			p.hspd = 0
			p.fb_timer = 15
			p.z_index = RenderLayers.GOB
			p._tex_b = load("res://assets/enemies/spr_Explosion1B_0.png")
		"spear":                   # Spear ver 1 (obj 247; Moblin_init2:1-4):
			# init_Spear.gml:3-4 — sprite dl_sprites[0] (two-piece draw, see
			# spear_parts) + vspd_adj 2; hspd stays the GOC1_create 32*dir and
			# vspd 0 until the thrower overrides them (Moblin_update:39-40).
			# Own palette = Spear01 PIb RED (GameObjectData_Create.gml:1512);
			# the thrower's palidx_def replaces it (adopt_thrower_palette).
			tex = "spr_Spear_piece1"
			p.vspd_adj = 2
	p._tex = load("res://assets/enemies/%s_0.png" % tex)
	p.apply_mob_palette(pal)
	if pkind == "energyball":
		p.material = Palette.wrbg_material(EB_PAL)
	# data-grid contact tier (GO_set_prop_values.gml:7-8; see ATK_LV)
	if GM_OBJ.has(pkind):
		p.set_own(GM_OBJ[pkind][0], GM_OBJ[pkind][1])
	p.attack_level = ATK_LV.get(pkind, 1)
	return p


## isProjSprAdjFrame.gml:1: isVal(g.go_mgr.counter + update_idx, 0, 32) —
## one frame in 32 per dl_goc1 slot (go_mgr.counter = GameObj.go_mgr_counter,
## 0..31, stepped at the pump head by update_GameObjectMgr.gml:1-8).
func is_proj_spr_adj_frame() -> bool:
	var v := GameObj.go_mgr_counter + update_idx
	return v == 0 or v == 32


## The PI_PC1 palette = the PC's live palette material (the room PC palette
## incl. tunic tiers / dark variants). Read from the Player each tick.
var _pc_mat: Material = null
var _base_mat: Material = null
var _swap_mat: Material = null   # this frame's palette instead of the shot's own
var _pal_lvl := -2               # room_dark_level the own palette was made for


## Projectile_udd.gml: Link's palette on the slot's adj frame, or while reflected on
## !(counter1 & 2); in a dark room every shot that is not a flame or a bubble turns to
## the dark BGR2 palette one frame in four. The spear picks its own (draw_Spear.gml).
func _udd_palette(player: Player) -> void:
	if player != null:
		var pm := player.pc_palette_material()
		if pm != null:
			_pc_mat = pm
	if _pal_lvl != GameObj.room_dark_level:
		if _pal_lvl != -2 and _mob_idx != "" and kind != "energyball":
			if material == _swap_mat:
				material = _base_mat
			_swap_mat = null
			apply_mob_palette(_mob_idx, _mob_dungeon)
		_pal_lvl = GameObj.room_dark_level
	var want: Material = null
	if kind != "spear":
		if is_proj_spr_adj_frame() or (reflected and (GameObj.gcounter1 & 2) == 0):
			want = _pc_mat
		elif GameObj.room_dark_level >= 0 and _disint < 0 and kind != "risingbubble" \
				and not (kind in LIT_KINDS) and (GameObj.gcounter1 & 3) == 0:
			want = GameObj.dark_bgr2_mat
	if _swap_mat != null and material == _swap_mat:
		material = _base_mat
	_swap_mat = want
	if want != null:
		_base_mat = material
		material = want


func tick(player: Player) -> void:
	if kind == "bossexplosion":
		# update_BossExplosion.gml (whole): the pump's `if (timer) timer--`
		# (update_GameObjectMgr.gml:52-69), then timer 0 -> state 0 (freed);
		# no Projectile_udd, no movement, no collision (HBa row 0).
		if fb_timer > 0:
			fb_timer -= 1
		if fb_timer == 0:
			queue_free()
			return
		queue_redraw()
		return
	_udd_palette(player)
	# state_EXPLODE disintegrate (Projectile_step:14-40): counter +1/frame,
	# death at wrap; nothing else runs
	if _disint >= 0:
		_disint = (_disint + 1) & 255
		if _disint == 0:
			queue_free()
			return
		queue_redraw()
		return
	match kind:
		"boomerang":               # update_Boomerang.gml
			# knocked back by the shield: it only falls (vspd_adj 2)
			if FixedMath.byte_dir(hspd) == facing:
				if GameObj.gcounter1 & 1:
					GameAudio.keepalive("_Boomerang", self)
					if vspd != 0:
						vspd = (vspd - FixedMath.byte_dir(vspd)) & 255
				if _counter == 0:              # turning; 255 = on its way back
					vspd = 4 if high_attack else 252
					hspd = (hspd - facing_spawn) & 255
					facing = FixedMath.byte_dir(hspd)
					if (hspd & 63) == 32:
						_counter = 255
				elif _counter < 128:
					_counter -= 1
				vspd = (vspd - vspd_adj) & 255
				_bmr_catch = _counter == 0 or _counter == 255
			else:
				_bmr_catch = false
		"mace2":                   # update_Mace2: out 64f, back 128f, gone
			if _counter > 0:
				_counter -= 1
			if _counter == 0:
				facing = -facing
				hspd = (256 - hspd) & 255
				_counter = 128
				_reversals += 1
				if _reversals >= 2:
					queue_free()
					return
		"fireball1":               # update_Fireball1.gml:3: only ver-2 fireballs
			if proj_ver == 2:      # crackle (the Ache apex shot, Ache_init2:13)
				GameAudio.fire_request()
		"flame1":                  # update_Flame1: decel + hover on the floor
			life -= 1              # the GOC pump's timer--
			if life >= 56:         # FADE_CUE2 (init_Flame1:7): it crackles while bright
				GameAudio.fire_request()
			if life <= 0:
				queue_free()
				return
			if hspd != 0 and (life & 7) == 0:
				hspd = (hspd + (1 if hspd >= 128 else -1)) & 255
			if _proj_cs(0, 8):                             # hh_
				yt = (((yt + 8) >> 3) << 3) - 8            # set_xy(x, (y >> 3) << 3)
				vspd = (256 - vspd_adj) & 255
			# Carock's high flame hovers until it runs out
			if float_tmr > 0:
				float_tmr -= 1
				vspd = (256 - vspd_adj) & 255
		"rock3":                   # breaks on solid contact
			if _proj_cs(0, 0):
				start_disint(243)
				return
		"energyball":              # SpikeBall1_update: bounce probes at
			# ((abs8b(spd)>>4)+2) px ahead on each axis vs solid OR leaving
			# the view; byte_negate on hit; >= $A bounces or the $140 life
			# timer -> EXPLODE (the port frees, like bullet1 — GM shows a
			# ~15f disintegrate first).
			life -= 1
			var boom := life <= 0
			if not boom:
				var vb := Rect2(GmView.rect())   # pointInRect vs viewXL/YT/W/H
				var offx := ((abs8b(hspd) >> 4) + 2) * (1 if hspd < 128 else -1)
				var hitx := _proj_cs(offx, 0) \
					or not vb.has_point(Vector2(xl + 4 + offx, yt + 4))
				if hitx:
					hspd = (256 - hspd) & 255          # byte_negate
				var offy := ((abs8b(vspd) >> 4) + 2) * (1 if vspd < 128 else -1)
				var hity := _proj_cs(0, offy) \
					or not vb.has_point(Vector2(xl + 4, yt + 4 + offy))
				if hity:
					vspd = (256 - vspd) & 255
				if hitx or hity:
					_counter += 1                      # collided_solid_counter
					if _counter >= 0xA:
						boom = true
			if boom:
				start_disint(242)  # SpikeBall1_update.gml:29 (14f flash)
				return
		"flame2v1", "flame2v2":    # update_Flame2 (v1 Launch_timer 0 / v2 16)
			if launch_t > 0:       # ver-2 launch hold (update_Flame2:1-13)
				launch_t -= 1
				hspd = 0
				vspd = 0
				GameAudio.fire_request()               # aud_play_fire(1)/frame
				if launch_t == 0:
					hspd = (14 * facing) & 255         # HSPD1 (init_Flame2:23)
					vspd = 212                         # VSPD1
					vspd_adj = 1
					# aud_play_combo1(19) = _BridgeCrumble + _Boomerang
					GameAudio.play("_BridgeCrumble", self)
					GameAudio.play("_Boomerang", self)
			elif _proj_cs(0, 8):       # hh_
				# update_Flame2.gml:20-27: the landed ver-1 flame crackles
				# while counter >= FADE_CUE (32); the ver-2 case is EMPTY
				if kind == "flame2v1" and _counter >= 32:
					GameAudio.fire_request()
				var cyv := yt + 8
				yt = ((cyv >> 3) << 3) - 8             # set_xy(x,(y>>3)<<3)
				if _proj_cs(0, 7):                     # hh_ - 1
					if (cyv & 7) != 0 or not _landed:
						yt -= 8
				if vspd < 0x80 and vspd >= 0x20:       # BOUNCE_REQ $20
					vspd = 0xF0                        # VSPD_BOUNCE
					vspd_sub = 0x10                    # guarantee-bounce mod
				else:
					vspd = (256 - vspd_adj) & 255      # counteract the adj
				if not _landed:
					_landed = true
					if kind == "flame2v1":
						will_slide = (GmRandom.value(update_idx) & 3) == 0  # update_Flame2.gml:51 !(rand() & 3) (shot's dl_goc1 slot)
					# ver 2 keeps its init pre-roll (init_Flame2:21)
					if will_slide:
						facing = 1 if (player != null and xl < player.xl - 8) else -1
						hspd = (0x10 * facing) & 255
						_counter = 0xFF
					else:
						hspd = 0
						_counter = 0x30
				else:
					if _counter > 0:
						if (_counter & 7) == 0 and hspd != 0:
							hspd = ((hspd - 1) if hspd < 0x80 else (hspd + 1)) & 255
						_counter -= 1
					else:
						queue_free()                   # state = 0 (burn out)
						return
		"dripdrop":                # update_Drop: the land-check runs FIRST (:1);
			# the else-branch (gravity fall + hazard) is the shared tail below
			if _proj_cs(0, 0):
				var converted := false
				if control == 0:   # update_Drop:3 `!control` (+ host gates)
					var host := get_parent()
					if host != null and host.has_method("dripper_convert"):
						converted = host.dripper_convert(self)
				if converted:
					queue_free()   # :122 state = 0 — the drip vanishes silently
				else:
					# RED drip / no gob slot / >=6 from-spawner (:125-129)
					start_disint(242)
				return
			# the post-move view cull (update_Drop.gml:137) runs in the tail
		"soundwave":               # update_SoundWave.gml:1-36 — tested at the
			# update HEAD, before this frame's movement; no ocs / parity gate
			if reflected and _hit_source(player):
				return
		"bullet1":                 # update_Bullet1: collisionProjCS -> EXPLODE
			if _proj_cs(0, 0):     # (ver 2 = "bullet1v2" skips the check)
				start_disint(244)  # update_Bullet1.gml:3 (12f flash, then gone)
				return
		"fireball2", "fireball2v2", "fireball2v3":    # update_Fireball2.gml
			if kind != "fireball2v2":
				GameAudio.fire_request()   # :1-4 aud_play_fire(1) for ver 1 and 3
			var can_expl := false
			if kind == "fireball2v3":
				# :5-24 ver 3: timer-- ; alive while timer, bouncing off any
				# collisionProjCS probe (|spd|>>4)+2 px ahead on each axis
				if fb_timer > 0:
					fb_timer -= 1
				can_expl = fb_timer == 0
				if not can_expl:
					var off := ((abs8b(hspd) >> 4) + 2) * FixedMath.byte_dir(hspd)
					if _proj_cs(off, 0):
						hspd = ((hspd ^ 255) + 1) & 255   # byte_negate
					off = ((abs8b(vspd) >> 4) + 2) * FixedMath.byte_dir(vspd)
					if _proj_cs(0, off):
						vspd = ((vspd ^ 255) + 1) & 255
			else:
				can_expl = _proj_cs(0, 0)      # :27 collisionProjCS(0, 0)
			if can_expl:
				# :29-44 EXPLODE: 242 (ver 1 / 3), 244 (ver 2); else :48
				# Projectile_update_3a (the tail)
				start_disint(244 if kind == "fireball2v2" else 242)
				return
		"rock2":                   # update_Rock2:1-4 — the flat-flight pin
			if not collided_shield:
				vspd = (256 - vspd_adj) & 255
		"risingbubble":            # wiggle +-4, flip every 16 frames
			_counter = (_counter + 1) & 255
			hspd = (252 if (_counter & 16) else 4)

	# Projectile_update_3a.gml:1 gravity add, Projectile_update_1a.gml:1-6
	# vspd_MAX clamp + move. update_Drop.gml:133-135 adds and moves WITHOUT
	# the clamp.
	vspd = (vspd + vspd_adj) & 255
	if kind != "dripdrop" and (abs8b(vspd) & 127) >= VSPD_MAX:
		vspd = (VSPD_MAX * (1 if vspd < 128 else -1)) & 255
	step_x_44()
	step_y_44()
	# GO_update_cam_vars -> GO_update_ocs on the moved shot, then
	# Projectile_update_1a.gml:8-18: on-screen (ocsHV1) -> udd + collisions;
	# else state = 0 when despawn_offscreen_hor (argument0) or the shot left
	# vertically (!ocsV1). A shot only HORIZONTALLY off with hor = 0 lives on
	# without colliding. Drop (update_Drop.gml:136-143): state = 0 when !ocsH1
	# or (yt + 8) > cam_yb_max(), otherwise it always collides (collision_1a
	# only — no collision_2a call).
	var o := gm_ocs()
	if kind == "dripdrop":
		if not GmView.ocs_h1(o) or yt + 8 > GmView.cam_yb_max():
			queue_free()
			return
	elif not GmView.ocs_hv1(o):
		if despawn_offscreen_hor or not GmView.ocs_v1(o):
			queue_free()
			return
		position = Vector2(xl, yt)
		queue_redraw()
		return
	# Projectile_update_1a.gml:10-12: udd, collision_2a (reflected shots vs
	# enemies), collision_1a (vs the PC)
	if kind != "dripdrop" and _collision_2a(player):
		return
	if player != null and not player.dead_flag:
		_collision_1a(player)
	if kind == "boomerang" and not is_queued_for_deletion() and _disint < 0:
		_boomerang_catch()
	if is_queued_for_deletion() or _disint >= 0:
		return
	position = Vector2(xl, yt)
	queue_redraw()


## update_SoundWave.gml:1-36 — a REFLECTED wave re-collides with its CASTER
## (source_inst = owner_go) while the caster has hp, is in NORMAL state AND
## behavior != 0 (its shoot window) (:2): the shot's BodyHB vs the caster's
## BodyHB (rectInRect, :4-9). Hit -> the wave EXPLODEs (disintegrate 242,
## :11-13) and the caster takes damage_gob(id, 2, 1) (Carock/WizaA ancestry
## 31/95, :17-19, :25; both set behavior = 1 only on their own cast frame).
## True when the wave hit (the rest of the update is skipped, :33-36).
func _hit_source(player: Player) -> bool:
	if owner_go == null or not is_instance_valid(owner_go) or not (owner_go is GameObj):
		return false
	var og := owner_go as GameObj
	if og.cur_hp <= 0 or og.dstate != GameObj.DState.NORMAL \
			or int(og.get("behavior")) == 0:
		return false
	var bh := body_hb()
	var ob: Array = _ri(og.body_box())
	if not rect_in_rect(bh[0], bh[1], bh[2], bh[3], ob[0], ob[1], ob[2], ob[3]):
		return false
	start_disint(242)
	# :25-29 damage_gob(id, _DAMAGE, 1), then Boss_update_5 for ancestor 31
	_damage_gob_proj(og, 2, player, og.is_boss)
	return true


## damage_gob(_INST, _DMG, 1) as the projectile scripts call it
## (Projectile_collision_2a.gml:70, update_SoundWave.gml:25): damage_gob.gml:7-17
## (stun 48, hp -= dmg, a kill -> EXPLODE) via GameObj.damage_gob with no PC
## (no PC pushback: argument2 = 1 -> pushback_pc_and_go(id, 0), so _PC_AMT =
## abs8b(0) = 0, pushback_pc_and_go.gml:3-6, :12-16); then, unless the PC is
## STAB_DOWN (damage_gob.gml:18), the GO pushback (:17-27): 12 away from the PC
## by `_INST.x >= pc.x`, doubled because damage_gob just set stun_timer
## (set_go_hspd_pushbback.gml:3-6) -> 24. A boss runs the SAME damage_gob: its
## kill is state_EXPLODE timer 37 straight away (boss_explode_direct) because
## this collision runs outside the boss update -- except the reflected
## SoundWave's caster leg, which calls Boss_update_5 right after
## (update_SoundWave.gml:26-29, ancestor 31 Carock) -> the pending strobe
## (die_start). `boss_pending` selects that leg.
func _damage_gob_proj(go: GameObj, dmg: int, player: Player, boss_pending := false) -> void:
	var gx := go.xl + (GameObj.gm_dims(go).x >> 1)          # GM x (origin centre)
	if go.damage_gob(dmg, null, gx):
		if not go.is_boss:
			go.die_start()
		elif boss_pending:
			go.die_start()
		else:
			go.boss_explode_direct()
		return
	if player != null and player.behavior != Player.Behavior.STAB_DOWN:
		var pcx := player.xl + (Player.WW >> 1)
		go.set_pushback((12 if gx >= pcx else -12) & 255)


## Projectile_collision_2a.gml:1-91 — a REFLECTED shot vs every live enemy.
## Gates: reflected (:1-4), this slot's collide frame (:5-8), and
## (g.mod_REFLECT_more_obj || SoundWave) (:9-12) — the mod is 1 in the shipped
## build (init_mod_control_props.gml:83), so every reflected shot runs it.
## GM walks g.go_mgr.dl_gob1 from the LAST slot down to 0 (:16-17, :90), skipping
## empty slots and non-NORMAL enemies (:19) — the port's GameObj.dl_gob1 (the
## 32-slot allocator gm_slot_register fills, GameObject_create.gml:84-86).
## Per enemy: its ShieldHB first (:26-46, only while ShieldHB_idx != 0;
## ShieldHB_r is always 0, init_vars_coll_1b.gml:12) — the port reads
## shield_rect() where the enemy class models one; then, if the shield missed,
## its BodyHB (:47-66) — a hit counts only when the enemy's dl_ProjVuln holds
## this shot's OBJVER (:67; GameObject_create.gml:92-101 loads it from the
## data_REFLECT_vuln rows, GameObjectData_Create.gml:842-1347) and deals
## damage_gob(id, get_pc_attack_damage(), 1) (:70; get_pc_attack_damage.gml:1 =
## dl_ATTACK_DAMAGE[f.level_atk] = Player.sword_power()). Either hit: the shield
## sound (:76-83), set_xy(x, y - 2) (:84), EXPLODE at 242 (:85-86).
## Returns true when the shot exploded.
func _collision_2a(player: Player) -> bool:
	if not reflected:
		return false
	if not can_collide_this_frame(update_idx, GameObj.gcounter1):
		return false
	if not is_inside_tree():
		return false
	var objver := _gm_objver()
	var bh := body_hb()
	var gobs: Array = GameObj.dl_gob1
	for gi in range(gobs.size() - 1, -1, -1):
		var e = gobs[gi]
		if e == null or not is_instance_valid(e) or not (e is GameObj) or e is Projectile:
			continue
		var go := e as GameObj
		if go.is_queued_for_deletion() or go.dstate != GameObj.DState.NORMAL:
			continue
		var collided := false
		var sr: Array = []
		if go.has_method("shield_rect"):
			sr = _ri(go.shield_rect())
		elif go is EnemyEmplace and (go as EnemyEmplace).kind == EnemyEmplace.Kind.ARURODA \
				and go.body_hb_idx > 0:
			# Aruroda_init2.gml:12-13 ShieldHB_idx = 255 (never changed): the
			# :26 `if (ShieldHB_idx)` branch always runs, and
			# GOB_update_shield_offsets.gml:5-11 copies the BodyHB offsets and
			# size -> the shield IS the body box (update_shield_hb.gml:2-3)
			var ar: Array = CombatData.body_hb(go.body_hb_idx)
			sr = [go.xl + int(ar[0]), go.yt + int(ar[1]), int(ar[2]), int(ar[3])]
		if not sr.is_empty():
			if sr[2] > 0 and sr[3] > 0:
				if int(bh[4]) != 0:            # :30-33 (shot radius, shield rect)
					collided = rect_in_circ(bh[0], bh[1], bh[4], sr[0], sr[1], sr[2], sr[3])
				else:                          # :42-45
					collided = rect_in_rect(sr[0], sr[1], sr[2], sr[3], bh[0], bh[1], bh[2], bh[3])
		if not collided and go.body_hb_idx > 0:
			# :49 update_body_hb_1a (update_body_hb_1a.gml:1-5: idx <= 0 exits
			# without placing a box; the init box is 0x0 and never overlaps)
			var gr: Array = CombatData.body_hb(go.body_hb_idx)
			var gx := go.xl + int(gr[0])
			var gy := go.yt + int(gr[1])
			var c1 := false
			if int(gr[4]) == 0 and int(bh[4]) != 0:          # :51-54
				c1 = rect_in_circ(bh[0], bh[1], bh[4], gx, gy, int(gr[2]), int(gr[3]))
			elif int(gr[4]) != 0 and int(bh[4]) == 0:        # :55-58
				c1 = rect_in_circ(gx, gy, int(gr[4]), bh[0], bh[1], bh[2], bh[3])
			elif int(gr[4]) != 0 and int(bh[4]) != 0:        # :59-62 circInCirc
				var rr := int(gr[4]) + int(bh[4])
				c1 = (gx - bh[0]) * (gx - bh[0]) + (gy - bh[1]) * (gy - bh[1]) < rr * rr
			else:                                            # :63-66
				c1 = rect_in_rect(gx, gy, int(gr[2]), int(gr[3]), bh[0], bh[1], bh[2], bh[3])
			# :67 dl_ProjVuln: GameObj.combat_objver = set_combat's nm + hex2 ver
			var ov = go.get("combat_objver")
			var vl: Array = CombatData.reflect_vuln(str(ov)) if ov != null else []
			if c1 and objver in vl:                          # :67-71
				collided = true
				_damage_gob_proj(go, Player.sword_power(), player)
		if collided:
			var rs: int = REACT_SHIELD.get(kind, 0)
			GameAudio.play("_StrikeSolid" if ((rs >> 16) & 255) == 2 else "_HitShield")
			yt -= 2
			position = Vector2(xl, yt)
			start_disint(242)
			return true
	return false


## This shot's GM OBJVER (object_get_name + hex_str(ver), Projectile_collision_2a
## .gml:14) — the key dl_ProjVuln lists hold.
func _gm_objver() -> String:
	var o: Array = GM_OBJ.get(kind, GM_OBJ.spark)
	if kind == "spear" and spear_parts().is_empty():
		o = SWAPPED_SPEAR_OBJ
	var v := int(o[1])
	if kind == "fireball1":
		v = proj_ver                              # Fireball1 v1 / v2 (Ache)
	return "%s%02X" % [str(o[0]), v]


## update_Boomerang.gml:45-58 — AFTER Projectile_update_3a (:44): while the
## boomerang has not hit the shield, its counter is 0 / 255 (turning /
## returning) and its thrower is NORMAL, the MOVED BodyHB vs
## the catch box (source.xl + 2, source.yt + 3, CATCH_W 12, CATCH_H 23 —
## init_Boomerang.gml:8-9), rectInRect -> state = 0. No alternate-frame gate.
func _boomerang_catch() -> void:
	if not _bmr_catch or owner_go == null \
			or not is_instance_valid(owner_go) \
			or owner_go.get("dstate") != GameObj.DState.NORMAL:
		return
	var bh := body_hb()
	if rect_in_rect(bh[0], bh[1], bh[2], bh[3],
			int(owner_go.xl) + 2, int(owner_go.yt) + 3, 12, 23):
		queue_free()


## Projectile_collision_1a.gml — the shot's BodyHB vs the REAL PC ShieldHB,
## then vs the PC BodyHB, on this slot's alternate frames.
func _collision_1a(player: Player) -> void:
	if collided_shield:                        # :1-4
		return
	var rs: int = REACT_SHIELD.get(kind, 0)
	# :5-8 react_body is non-zero (PBa1 / PBb1) for every shot object
	if not can_collide_this_frame(update_idx, GameObj.gcounter1):   # :9-12
		return
	var bh := body_hb()                       # :13 update_body_hb_1a
	# :14 collide_pc_shield gets 4 args -> rectInRect even for a radius row
	# (collide_pc_shield.gml:3-9; SpikeBall1's w = h = 0 -> a point test)
	var sb: Array = _ri(player.shield_box())
	if (rs & 255) != 0 and rect_in_rect(bh[0], bh[1], bh[2], bh[3],
			sb[0], sb[1], sb[2], sb[3]):
		var reflect_on := (Player.spells_active & 32) != 0
		var lv2 := (Player.items & 4096) != 0        # the _SHIELD item
		var s1 := rs & 255                           # unconditional bits
		var s2 := (rs >> 8) & 255                    # conditional bits
		s2 = s2 & s1
		s1 = s1 ^ s2
		var c_rvs := (s1 & 4) != 0 or ((s2 & 4) != 0 and reflect_on)
		var c_bnc := (s1 & 2) != 0 or ((s2 & 2) != 0 and (reflect_on or lv2))
		var c_dsn := (s1 & 1) != 0 or ((s2 & 1) != 0 and (reflect_on or lv2))
		if c_rvs or c_bnc or c_dsn:
			collided_shield = true
			GameAudio.play("_StrikeSolid" if ((rs >> 16) & 255) == 2 else "_HitShield")
			if c_rvs:
				# reverse (:31-47): with g.mod_REFLECT_more_obj (1 in the
				# shipped build) facing_dir = -facing_dir, vspd = 0, vspd_adj
				# = 0 for EVERY reversed shot (:34-39); hspd = max(abs8b(hspd),
				# 32) * sign_(x >= pc.x) (GM centres: shot x = xl + 4, PC x =
				# xl + 8) (:40-41); SoundWave (obj 246) also zeroes its
				# counter (:42-47)
				reflected = true
				facing = -facing
				vspd = 0
				vspd_adj = 0
				var away := 1 if (xl + 4) >= (player.xl + 8) else -1
				var spd := maxi(abs8b(hspd), 32)
				hspd = (spd * away) & 255
				if kind == "soundwave":
					_counter = 0
			elif c_bnc:
				# bounce (:49-53): drift back + pop up; keeps flying but
				# never touches the PC again (collided_shield latch)
				hspd = ((8 * -facing) & 255)
				vspd = 248
			else:
				# disintegrate (:54-59): set_xy(x, y-2) + EXPLODE at 242
				# (14f alternating Disintegrate1/2 flash, then gone)
				yt -= 2
				position = Vector2(xl, yt)
				start_disint(242)
			return                                  # :68
	# :71-77 an unblocked shot hits the body the same frame: collide_pc_body
	# passes BodyHB_r (rectInCirc for a radius row); enemy_collide_pc_body
	# (PC_take_damage unless iframes) then state = 0 unless react_body == 1
	var pb: Array = _ri(player.body_box())
	var hit := false
	if int(bh[4]) != 0:
		hit = rect_in_circ(bh[0], bh[1], bh[4], pb[0], pb[1], pb[2], pb[3])
	else:
		hit = rect_in_rect(bh[0], bh[1], bh[2], bh[3], pb[0], pb[1], pb[2], pb[3])
	if hit:
		player.take_damage_from(xl + 4, false, attack_level, -1, self)
		if not (kind in REACT_BODY_PERSIST):
			queue_free()


## collisionProjCS.gml: the solid object or tile at (x + dx, y + dy), x / y being the shot's
## middle: type 1, or type 2 (from above only) while it is not rising.
func _proj_cs(dx: int, dy: int) -> bool:
	if solid.is_empty():
		return false
	var v := inst_collide_solid_type(xl + 4 + dx, yt + (4 if kind == "energyball" else 8) + dy)
	return (v & 1) != 0 or ((v & 2) != 0 and vspd < 128)


## usd_BossExplosion.gml:3-10
func puff_tex() -> Texture2D:
	return _tex if (fb_timer & 8) else _tex_b


func _draw() -> void:
	# state_EXPLODE disintegrate flash (Projectile_step:31-38): sprites 361/362
	# alternate on counter & 8, centred on the 8x16 mask box
	if _disint >= 0:
		var dt: Texture2D = _disint_tex[1 if (_disint & 8) else 0]
		if dt != null:
			# Projectile_step.gml:23-31: xScale = 1 on the adj frame, else
			# facing_dir; yScale = 1 (mirror about the origin x = 4)
			var dxs := 1 if is_proj_spr_adj_frame() else facing
			if dxs < 0:
				draw_set_transform(Vector2(8, 0), 0.0, Vector2(-1, 1))
			# origin (4, 8) at the shot's middle + DRAW_YOFF 1
			draw_texture(dt, Vector2(0, -3 if kind == "energyball" else 1))
			if dxs < 0:
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		return
	match kind:
		"bossexplosion":
			# usd_BossExplosion.gml: sprite 377 while timer & 8 else 379, at
			# (drawX, drawY) = (xl + 8, yt + 8 + DRAW_YOFF 1) (Projectile_init.gml:7)
			draw_puff(self, puff_tex(), Vector2(8, 9))
			return
		"fireball2", "fireball2v2", "fireball2v3":
			# usd_Fireball2.gml:1-9 over Fireball_udp.gml:1-10: xScale = 1 only
			# for ver 2 on g.counter1 & 2, else -1 (the facing_dir set by
			# Fireball_udp:2 is always overwritten); yScale = -1 on counter1 & 4.
			# Mirrors pivot on the sprite origin (4, 8) -> art box (0..8, 1..17).
			var gc := GameObj.gcounter1
			var xs := 1 if (kind == "fireball2v2" and (gc & 2) != 0) else -1
			var ys := -1 if (gc & 4) != 0 else 1
			if is_proj_spr_adj_frame():
				# Projectile_udd.gml:24-28: objects 236-239 get xScale =
				# facing_dir, yScale = 1 on the adj frame
				xs = facing
				ys = 1
			draw_set_transform(Vector2(8.0 if xs < 0 else 0.0, 18.0 if ys < 0 else 0.0),
				0.0, Vector2(xs, ys))
			if _tex != null:
				draw_texture(_tex, Vector2(0, 1))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			return
		"energyball":
			# SpikeBall1_udp.gml: the second sprite while !(counter1 & 2); 16x16, origin
			# (8, 8), at the middle + DRAW_YOFF 1
			if facing < 0:
				draw_set_transform(Vector2(8, 0), 0.0, Vector2(-1, 1))
			draw_texture(_tex if GameObj.gcounter1 & 2 else _tex_b, Vector2(-4, -3))
			if facing < 0:
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			return
		"flame2v1", "flame2v2":
			# usd_Flame2.gml (g.counter1): landed = spr_Flame1, hidden on
			# counter1 & 2 inside FADE_CUE else xScale = sign_(counter1 & 4)
			# (fade) / sign_(counter1 & 2); flying = spr_Fireball2, xScale 1 on
			# counter1 & 2 else -1, yScale -1 on counter1 & 4. Then
			# Projectile_udd.gml:23-27 (object 239): the adj frame forces
			# xScale = facing_dir, yScale = 1. Mirror = GM xScale < 0.
			var gc2 := GameObj.gcounter1
			var adj := is_proj_spr_adj_frame()
			if _landed or launch_t > 0:
				if _counter < 0x20 and (gc2 & 2):
					return                          # can_draw_self = 0 (FADE_CUE)
				var lxs := (1 if (gc2 & 4) else -1) if _counter < 0x20 else (1 if (gc2 & 2) else -1)
				if adj:
					lxs = facing
				if lxs < 0:
					draw_set_transform(Vector2(8, 0), 0.0, Vector2(-1, 1))
				if _tex_b != null:
					draw_texture(_tex_b, Vector2(0, -5 if launch_t > 0 else 0))
				if lxs < 0:
					draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			else:
				var fxs := 1 if (gc2 & 2) else -1
				var fys := -1 if (gc2 & 4) else 1
				if adj:
					fxs = facing
					fys = 1
				if fxs < 0 or fys < 0:
					draw_set_transform(Vector2(8.0 if fxs < 0 else 0.0, 18.0 if fys < 0 else 0.0),
						0.0, Vector2(fxs, fys))
				if _tex != null:
					draw_texture(_tex, Vector2(0, 1))
				if fxs < 0 or fys < 0:
					draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			return
		"fireball1":
			# usd_Fireball1 -> Fireball_udp.gml: xScale = facing_dir, yScale =
			# -1 on g.counter1 & 4; Projectile_udd.gml:23-27 (object 236) adj
			# frame: xScale = facing_dir, yScale = 1. Pivot = origin (4, 8),
			# art top at drawY = y + 1 (as the Fireball2 branch).
			var f1ys := -1 if (GameObj.gcounter1 & 4) and not is_proj_spr_adj_frame() else 1
			var f1xs := facing
			if f1xs < 0 or f1ys < 0:
				draw_set_transform(Vector2(8.0 if f1xs < 0 else 0.0, 18.0 if f1ys < 0 else 0.0),
					0.0, Vector2(f1xs, f1ys))
			if _tex != null:
				draw_texture(_tex, Vector2(0, 1))
			if f1xs < 0 or f1ys < 0:
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			return
		"flame1":
			# usd_Flame1.gml: timer < FADE_CUE1 80 / CUE2 56 / CUE3 28 blinks
			# out on g.counter1 & 1 / 2 / 4; xScale = -1 on counter1 & 4 else
			# 1; Projectile_udd.gml:23-27 (object 238) adj frame: xScale =
			# facing_dir, yScale = 1 (timer = the port's `life`).
			var fadj := is_proj_spr_adj_frame()
			if life < 80:
				var fv := 4 if life < 28 else (2 if life < 56 else 1)
				if GameObj.gcounter1 & fv:
					return
			var fl1 := -1 if (GameObj.gcounter1 & 4) else 1
			if fadj:
				fl1 = facing
			if fl1 < 0:
				draw_set_transform(Vector2(8, 0), 0.0, Vector2(-1, 1))
			if _tex != null:
				draw_texture(_tex, Vector2.ZERO)     # init_Flame1.gml: DRAW_YOFF 0
			if fl1 < 0:
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			return
	# draw_Spear: two 8-px pieces, each mirrored about its own anchor column;
	# a PI_PC1 piece (adj-frame tip) draws on the PC-palette child instead
	var sp := spear_parts()
	if not sp.is_empty():
		var pc_piece := false
		for part in sp:
			if part[4] and _pc_mat != null:
				pc_piece = true
				continue
			_draw_spear_piece(self, part)
		if pc_piece:
			if _spear_pc_node == null:
				_spear_pc_node = Node2D.new()
				_spear_pc_node.draw.connect(_draw_spear_pc)
				add_child(_spear_pc_node)
			_spear_pc_node.material = _pc_mat
		if _spear_pc_node != null:
			_spear_pc_node.queue_redraw()
		return
	if _tex == null:
		draw_rect(Rect2(0, 0, 8, 4), Color.WHITE)
		return
	# 8x16 art, origin (4, 8), drawn at (x, y + DRAW_YOFF 1 + draw_yoff)
	var l := draw_look()
	var top := 1 + int(l[2])
	draw_set_transform(Vector2(8.0 if int(l[0]) < 0 else 0.0, 16.0 + 2 * top if int(l[1]) < 0 else 0.0),
		0.0, Vector2(int(l[0]), int(l[1])))
	draw_texture(_tex_b if l[3] else _tex, Vector2(0, top))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## [xScale, yScale, draw_yoff, second sprite] of the plain shots: GO_udp_1 (xScale =
## facing_dir), the usd_<shot>.gml script, then Projectile_udd.gml's adj frame.
func draw_look() -> Array:
	var gc := GameObj.gcounter1
	var xs := facing
	var ys := 1
	var yoff := 0
	match kind:
		"axe":
			ys = 1 if gc & 8 else -1
			xs = ys * facing
		"bolo", "boomerang", "mace2":      # Projectile_udd_1a.gml
			xs = facing if gc & 8 else -facing
			ys = 1 if (gc & 12) == 8 else -1
		"mace1":
			xs = facing if (gc & 12) == 4 or (gc & 12) == 8 else -facing
			ys = -1 if gc & 8 else 1
		"risingbubble":
			xs = -facing if gc & 2 else facing
		"rock1", "rock2", "rock3":         # usd_Rock.gml
			ys = -1 if gc & 4 else 1
			if kind == "rock1" and gc & 16:
				yoff = -2 if gc & 32 else 2
		"soundwave":
			xs = FixedMath.byte_dir(hspd)
		"dripdrop":
			xs = 1
	if is_proj_spr_adj_frame() and GameObj.room_dark_level < 0:
		xs = facing
		ys = 1
	return [xs, ys, yoff, kind == "axe" and (gc & 4) != 0]

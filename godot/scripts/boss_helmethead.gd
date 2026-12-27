class_name BossHelmethead
extends BossWalker
## Helmethead (Palace 2 boss) — from Helmethead_update/init2.
## Walks like Horsehead (BossWalker), fires fireballs from head height every 128 frames.
## Each sword hit while heads remain knocks a helmet off as a real Fenser
## enemy (Helmethead_update.gml:63-105) and resets hp; 3 pops, then plain
## damage. The full-body ShieldHB 3 leaves only the helmet line hittable.

const WW := 16
const HH := 32

# Helmethead_init2 head order with mod_HelmetHead_MoreHead = 1 (the SHIPPED
# default, init_mod_control_props:465): head_4 is the added third pop; head_3
# (no helmet) is always last.
const HEAD_ORDER := ["1", "2", "4", "3"]

var head_order := HEAD_ORDER # an item guard has fewer
var ww := WW                 # _anchor() reads these for draw_gm
var hh := HH
var heads_popped := 0       # Head_num - 1 (Head_num starts at 1, init2:14)
const BODY_HB_IDX := 51     # Helmethead01 HBah (GameObjectData_Create.gml:50, :830)
const REACT_SWORD := 255    # SWDa (GameObjectData_Create.gml:163)
const HEAD_DURATION2 := 32  # Head_DURATION1 16 + 16 (Helmethead_init2.gml:15-16)
# --- Helmethead_udp draw params (B3 draw sweep) ---
var head_scale := -1         # Head_xscale = dir_to_pc(id) while alive (udp:11-13)
var head_spawn_timer := 0    # Head_spawn_timer: 32 on pop (DURATION2, update:74 with
							 # mod_HelmetHead_Vulnerability=1), -1 every 4th frame
							 # (update:65-67 `!(g.counter1 & 3)`)

var _pose := [-1, false, 0, 0]  # facing, legs, heads popped, Head_spawn_timer: as drawn

static var _tex := {}


func _init() -> void:
	cs_top = [Vector2i(4, 0), Vector2i(12, 0)]
	cs_btm = [Vector2i(4, 32), Vector2i(12, 32)]
	cs_rgt = [Vector2i(15, 6), Vector2i(15, 26)]
	cs_lft = [Vector2i(1, 6), Vector2i(1, 26)]
	oneway_uses_vsub = true
	shield_idx = 3                           # Helmethead_init2.gml:35
	# data row Helmethead01 (GameObjectData_Create.gml:830): HP_IDX 17 ->
	# dl_HP[17] = 48, XP_IDX 23 -> dl_XP[23] = 200. QUEST 2
	# (Helmethead_init2.gml:38-42): HP_IDX 22 -> 96, XP_IDX 26 -> 400.
	if SaveGame.quest_num > 1:
		set_vitals(96, 400)
	else:
		set_vitals(48, 200)
	is_boss = true
	apply_mob_palette("BLU")
	if _tex.is_empty():
		_tex["body"] = load("res://assets/enemies/spr_Helmethead_body_1_0.png")
		_tex["legsA"] = load("res://assets/enemies/spr_Boss_legs1A_0.png")
		_tex["legsB"] = load("res://assets/enemies/spr_Boss_legs1B_0.png")
		_tex["head1"] = load("res://assets/enemies/spr_Helmethead_head_1_0.png")
		_tex["head2"] = load("res://assets/enemies/spr_Helmethead_head_2_0.png")
		_tex["head3"] = load("res://assets/enemies/spr_Helmethead_head_3_0.png")
		_tex["head4"] = load("res://assets/enemies/spr_Helmethead_head_4_0.png")


## The body-tier raise to $06 lives INSIDE the `f.quest_num > 1` branch
## (Helmethead_init2.gml:43-44 of the 65-line script) — quest 1 keeps the
## data-grid 4 the whole fight. (The old unconditional 6 cited an ":85" that
## does not exist in this extraction — a QUEST-1 FIDELITY DEFECT, fixed with
## the #198 quest-2 batch. Helmethead_update.gml:59-60's `ATTACK_LEVEL = 4`
## is the FIRED projectile's tier inside `with(GOC1_create...)`, not the
## body — that part was right.) GM runs init2 after the data grid, so mirror
## that order: raise after super() loads 4.
func set_combat(nm: String, ver: int) -> void:
	super(nm, ver)
	if SaveGame.quest_num > 1:
		attack_level = 6           # Helmethead_init2.gml:43-44 (quest 2 only)


func place_px(px: int, py: int) -> void:
	xl = px
	yt = py
	position = Vector2(xl, yt)


var _anchored := false


func _ready() -> void:
	var mn := get_parent()
	if _anchored or mn == null or solid.is_empty() or director.arena_x < 0:
		return
	var pc = mn.get("player") if "player" in mn else null
	if pc == null:
		return
	# camera-centre proxy at spawn (Boss_init_2a viewYC(); spawner.gd _view_yt model)
	var view_yc: int = GmView.yc()   # Boss_init_2.gml:10 / Boss_init_2a.gml:1 viewYC() (view placed before objects)
	anchor_spawn(pc.xl + 8, view_yc)


## Helmethead_init2 anchor: `Boss_init_2b(-1)` at :8 (same authored-distance
## side flip as Horsehead; placement sprite 309 spr_Helmethead_body_1 16x32 ->
## ww_ = 8), then the LAST line (:112) GROUND-SNAPS him:
##   set_xy(id, x, GROUND_Y - hh_)   ->  top-left yt = GROUND_Y - 32
## with GROUND_Y = the Boss_init_2a scan at arena_x. He has NO vertical motion
## after this (Boss_update_2 header "HorseHead, HelmetHead, Gooma" calls
## updateX() only -- no updateY, no gravity, ever).
func anchor_spawn(pc_x: int, view_yc: int) -> void:
	_anchored = true
	director.prepare_arena(self, view_yc)      # Boss_init_2 runs first (init2 order)
	xl = director.init_2b_xc(xl + 8, pc_x) - 8
	yt = director.init2_ground_y(self, director.arena_x, view_yc) - HH
	position = Vector2(xl, yt)
	# QUEST 2 (Helmethead_init2.gml:45-63): ONE SpDrA (obj 123) hangs from
	# the ceiling at a random one of four columns around the arena centre —
	# {CLM-22, CLM-8, CLM+6, CLM+20} (CLM = arena_x>>3; GM terms CLM-CLMS2-1 /
	# CLM-CLMS1-1 / CLM+CLMS1-1 / CLM+CLMS2-1 with CLMS1=7 CLMS2=21,
	# ds_list_shuffle + COUNT=1). CEILING_Y = first solid row scanned UP from
	# above GROUND_Y at the arena column, +1, <<3 (init2:28-30; not-found
	# default (rm_rows-32)+6). It goes with him, as every source (GameObj.boss_death_tick). As a guest in Shadow Link's
	# fight on Hard, which has no gates of his, he brings none.
	if SaveGame.quest_num > 1 and not director.quiet and director.gates_enabled:
		var mn := get_parent()
		if mn != null and "scenes" in mn:
			var acx := director.arena_x >> 3
			var crow := solid_h - 32 + 6           # find_row_solid default
			for r in range(clampi(((yt + HH) >> 3) - 1, 0, solid_h - 1), -1, -1):
				if acx >= 0 and acx < solid_w and (solid[r * solid_w + acx] & 1):
					crow = r
					break
			crow += 1                              # ... + 1 (init2:29)
			var cols := [acx - 22, acx - 8, acx + 6, acx + 20]
			GmEngineRng.shuffle(cols)             # ds_list_shuffle (engine rng), COUNT 1 -> [0]
			var sp := Spawner.new()                # as main._populate_spawns makes one of a row
			sp.kind = "drop"
			sp.solid = solid
			sp.solid_w = solid_w
			sp.solid_h = solid_h
			sp.place_px(int(cols[0]) << 3, crow << 3)
			sp.setup_drip_overdraw(mn.scenes[mn.idx], {}, Player.current_dungeon)
			GameObj.gm_slot_register(sp, "SpDrA")    # behind his two gates: by this place it reads the random table (rand.gml)
			sp.add_to_group("spawners")
			sp.add_to_group("spawned")
			mn.add_child(sp)


func tick(player: Player) -> void:
	if not boss_begin(player):
		return
	# :20-36 g.mod_HelmetHead_Vulnerability = 1 (init_mod_control_props.gml:
	# 173-174): while a head respawns, BodyHB_IDX2 (= BodyHB_IDX + 1, init2:33)
	# and react_sword 0 -- the sword passes through
	var c1 := head_spawn_timer > 0
	body_hb_idx = BODY_HB_IDX + (1 if c1 else 0)
	react_sword = 0 if c1 else REACT_SWORD
	if boss_update_2(player):
		show_now()
		return
	boss_update_3(player, 32, false, true)
	# :45-62 _TIMING 255 while a head respawns else 127; !(g.counter1 &
	# _TIMING) && a free GOC slot -> GOC1_create(xl, yt - 9, facing_dir,
	# Bullet1 v1 (init2:23-26), id, PI_MOB_RED), vspd 2, pal_flash_time 1,
	# ATTACK_LEVEL = attack_level = 4
	var timing := 255 if head_spawn_timer > 0 else 127
	if (GameObj.gcounter1 & timing) == 0 and get_parent() != null \
			and Projectile.avail_uidx_goc(32) != -1:
		var pr := Projectile.make("bullet1", xl, yt - 9, facing, solid_w << 3)
		pr.owner_go = self                     # GOC1_create source_inst = id
		pr.apply_mob_palette("RED")            # GOC1_create.gml:52-55 _PAL_IDX
		pr.vspd = 2
		pr.attack_level = 4
		pr.solid = solid
		pr.solid_w = solid_w
		pr.solid_h = solid_h
		pr.z_index = RenderLayers.HOSTILE_PROJ   # Projectile_init.gml:5-6 depth -34
		pr.add_to_group("enemies")
		pr.add_to_group("goc")                 # dl_goc1 member (despawn_all_goc)
		pr.add_to_group("spawned")
		get_parent().add_child(pr)
	# :63-105 the head pop
	if head_spawn_timer > 0:
		if not (GameObj.gcounter1 & 3):
			head_spawn_timer -= 1
	elif _sword_latch and heads_popped + 1 < head_count():      # cs & 32
		_pop_head()
	show_now()


## GOB_body_collide_pc_sword.gml:1-6, react_sword 0.
func resolve_sword_hit(player, body: Rect2) -> int:
	if react_sword == 0:
		_sword_latch = false
		return 0
	return super(player, body)


## Helmethead_udp.gml
func udp() -> void:
	if _pc != null and not boss_ceremony_active():       # pending_death: it stays
		head_scale = dir_to_pc(_pc)
	_pose = [facing, stride(), heads_popped, head_spawn_timer]


## Head_COUNT = ds_list_size(dl_Head_SPRITES) = 4 with g.mod_HelmetHead_MoreHead
## = 1 (init_mod_control_props.gml:175-176; Helmethead_init2.gml:4-13).
func head_count() -> int:
	return head_order.size()


## Helmethead_update.gml:70-104 (cs & 32, Head_num < Head_COUNT, no head
## respawning): Head_spawn_timer = Head_DURATION2 32 (+24 in quest 2 with
## g.mod_Quest2BossDifficulty = 1, init_mod_control_props.gml:171-172);
## hp = dl_HP[HP_IDX] - min(3, dl_ATTACK_DAMAGE[f.level_atk]) * Head_num;
## then GameObject_create(xl, yt - 13, 28 (Fenser), 1) -- no free dl_gob1
## slot -> -4 and the `with` body never runs (no head); Head_num++ either way.
func _pop_head() -> void:
	var head_num := heads_popped + 1
	head_spawn_timer = HEAD_DURATION2 + (24 if SaveGame.quest_num > 1 else 0)
	cur_hp = int(own.get("hp", StatTables.hp_for(hp_idx()))) - mini(3, Player.sword_power()) * head_num
	var host := get_parent()
	if host != null:
		var f := EnemyFenser.make(xl, yt - 13, solid, solid_w, solid_h)
		if GameObj.gm_slot_register(f, "HelmetheadHead01"):
			# :90-102 the `with` body
			f.facing = facing
			f.head_tex = _tex.get("head" + head_order[head_num - 1])
			f.max_hp = int(f.own.get("hp", StatTables.hp_for(EnemyFenser.HP_IDX_HEAD)))
			f.cur_hp = f.max_hp
			f.stun_timer = 0
			f.counter = 0
			f.hspd = (16 * -facing) & 255
			f.hspd_dir = 1 if f.hspd < 128 else -1
			f.vspd = 208
			f.vspd_dir = 1 if f.vspd < 128 else -1
			f.is_from_helmethead = 1
			f.add_to_group("enemies")
			f.add_to_group("spawned")
			host.add_child(f)
		else:
			f.free()
	heads_popped = head_num


## HP_IDX: data row 17 (GameObjectData_Create.gml:830), quest 2 22
## (Helmethead_init2.gml:37-40).
func hp_idx() -> int:
	return 22 if SaveGame.quest_num > 1 else 17


## Helmethead_udp head offsets: Head_xoff = -Head_xscale iff the sprite is 313
## (head_4); Head_yoff = -19 + min(Head_spawn_timer, 16) (udp:15-23) -- resting
## -19 at timer 0; a fresh pop starts seated at -3 and rises as the timer runs
## out. Probe surface for the b3_ pins.
func head_draw_off() -> Vector2i:
	var hx := -head_scale if head_order[clampi(_pose[2], 0, 3)] == "4" else 0
	return Vector2i(hx, -19 + mini(_pose[3], 16))


func _draw() -> void:
	director.draw_hp_bar(self)   # boss-side HP bar (Phase 4-tail)
	# explosion shower = pooled BossExplosion GOCs (boss_death_tick); the
	# body stays drawn until the flash cue
	if boss_explo_draw():
		return
	elif dstate != DState.NORMAL and not boss_ceremony_active() and not death_body_visible():
		death_draw()
		return
	# Helmethead_draw.gml:6-8, GM order + offsets verbatim:
	#   draw_sprite_(Head_sprite, 0, drawX + Head_xoff, drawY + Head_yoff, -1, Head_xscale)
	#   GO_draw_sprite(sprite)          -- body 309 at (drawX, drawY), xScale
	#   GO_draw_sprite(Legs_sprite)     -- 301/302 at (drawX, drawY), xScale
	# xScale = facing_dir every frame (update_EF11 -> GO_udp_1; the udp never
	# overrides it), so flip = facing < 0 -- raw art when the PC is to the right.
	var flip: bool = _pose[0] < 0
	var head_id: String = head_order[clampi(_pose[2], 0, 3)]
	var head: Texture2D = _tex.get("head" + head_id)
	if head != null:
		draw_gm(head, head_scale < 0, Vector2(head_draw_off()))
	draw_gm(_tex.get("body"), flip)
	draw_gm(_tex.get("legsB") if _pose[1] else _tex.get("legsA"), flip)      # udp:2-9

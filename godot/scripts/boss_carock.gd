class_name BossCarock
extends GameObj
## Carock — the teleporting wizard boss (Carock_update / Carock_init2 / Carock_udp
## / Carock_draw / Carock_update_1 / Carock_set_Attack2x). Two versions:
##   ver 1 (PalcD_025, Palace 4)  — base attack only (ATK_1A..1D).
##   ver 2 (EastA_077, PENDANT)   — dark-red outline (PAL_MOB_SET3); adds ATK_2
##                                  (descending flame-wall sweep) + ATK_3
##                                  (telegraphed ground-flame columns), gated on
##                                  hp < max/2 && attack_timer==0.
##
## CANON DAMAGE MODEL (update_SoundWave.gml:6-33, leader-verified): Carock is hurt
## ONLY by his OWN SoundWave reflected back onto his body while state==NORMAL &&
## behavior != 0. `behavior` is reset to 0 every frame (Carock_update.gml:45) and
## set to 1 only during the ATK_1B shoot window (:165) — so the reflect can only
## land while he is actively shooting. dmg = 2 flat (is_ancestor_(object_index,
## Carock01,WizaA) -> _DAMAGE=2, update_SoundWave.gml:27-30). The reflect + damage
## itself live in projectile.gd (the SoundWave's tick); this class supplies the
## `behavior` gate + fires the owner-stamped SoundWave.
##
## The SWORD NEVER damages Carock: Carock_update calls GOB_body_collide_pc_body
## (contact TO the PC, during 1B) but NEVER the sword-collide (GOB_body_collide_
## pc_sword). So despite react_sword=255 in combat.json (that mask only governs
## which sword LEVELS would register IF the sword-collide were invoked), the sword
## pipeline never calls damage_gob on him. The old port's sword-vuln window
## (visible_timer>100) was a non-canonical invention -> removed (Phase 4a).

const WW := 32
const HH := 48

## GM placement = sprite 318 spr_Carock_1a 32x48 origin (16,24)
## (GameObjectData_Create.gml:846) -> draw anchor (x, y) = (xl+16, yt+24);
## every pose sprite (318/319/321) shares the same 32x48 centred origin, so
## GO_draw_sprite composes them at that single point. _anchor() reads these
## for draw_gm.
var ww := WW
var hh := HH

# --- Sub-state enum (Carock_init2.gml:126-137) --------------------------------
enum SS {
	ATK_1A = 1,   # fade in
	ATK_1B = 2,   # shoot SoundWave (base attack)
	ATK_1C = 3,   # fade out
	ATK_1D = 4,   # find/set new x (+ decide ATK_2/ATK_3)
	ATK_2A = 5,   # atk 2 (flame-wall sweep)
	ATK_2B = 6,   # delay after atk 2
	ATK_3A = 7,   # atk 3 (telegraphed ground-flame columns)
	ATK_3B = 8,   # delay after atk 3
}

# --- Durations (Carock_init2.gml:104-123), verbatim ---------------------------
const DURATION1 := 0x10    # 16  fade / vulnerability window / generic step
const DURATION2 := 0x20    # 32  ATK_2B recovery
const DURATION3 := 0xD0    # 208 ATK_2A total (== Attack2_CUE0)
const DURATION6 := 0x05    # 5   extra vuln (mod_Carock_VulnDur, wide arena)
const DURATION7 := 0x13F   # 319 min attack_timer between specials (ver-2)
const DURATION8 := 0xFF    # 255 random add to attack_timer

# --- ATK_2 constants (Carock_init2.gml:52-68) ---------------------------------
const ATK2_SPACING := 0x20   # 32 px (= $04<<3)
const ATK2_TIMING := 0x08    # 8   (= $01<<3)
const ATK2_CUE0 := 0xD0      # 208
const ATK2_CUE1 := 0x98      # 152 (CUE0-$38)
const ATK2_CUE5 := 0xB0      # 176 (min(CUE1+$18, CUE0))
const ATK2_FLOAT_TMR := 0x20 # 32  Flame1.float_tmr (hover then drop; update:309)

# --- ATK_3 constants (Carock_init2.gml:73-88) ---------------------------------
const ATK3_DURATION0 := 0x100  # 256 ATK_3A total
const ATK3_DURATION1 := 0xA0   # 160 ATK_3B recovery / base column delay
const ATK3_CUE0 := 0x10        # he is in sight from CUE1 down to CUE0, whole from CUE3 to CUE2
const ATK3_CUE1 := 0xE0
const ATK3_CUE2 := 0x28
const ATK3_CUE3 := 0xC8
const ATK3_CUE4 := 0xF0        # 240 (DURATION0-$10): column engine start gate

## dg_Attack3 column x offsets, arena_xl-relative (Carock_init2.gml:93-101,
## hand-traced from the source — 7 pairs, +5 gap then two +1 cols, <<3, +4):
## _a: 0->5(44),6(52); ->12(100),13(108); ->19(156),20(164); ->26(212),27(220);
##     ->33(268),34(276); ->40(324),41(332); ->47(380),48(388).
const ATK3_COL_OFF := [44, 52, 100, 108, 156, 164, 212, 220, 268, 276, 324, 332, 380, 388]

## Mod flags (init_mod_control_props.gml:475-482): all three ship as 1 (the second
## assignment wins). ver-2 always runs ATK_2/ATK_3; ver-1 ignores them.
const MOD_CAROCK_VULNDUR := 1
const MOD_CAROCK_ATK_2 := 1
const MOD_CAROCK_ATK_3 := 1

var ver := 1
var dead := false
var behavior := 0                  # SoundWave reflect gate (0 every frame, 1 in 1B)
var facing_dir := -1               # dir_to_pc: +1 when the PC is to the right
var sub_state: int = SS.ATK_1A
var sub_state_timer := DURATION1
var attack_timer := 0

var _ground_y := 0                 # arena floor y (spawn feet = GM GROUND_Y)
var _arena_ready := false
var _atk2_cue2 := 40               # CUE1 - ((arena_w div 32) * 8), derived at seal
var _atk2_cue3 := 16
var _atk2_yt := 0                  # Attack2_YT (flame spawn row, top of arena)
var _atk2_xl := 0                  # Attack2_xl (walking sweep origin)
var _atk2_dir := 1                 # Attack2_dir (+1/-1 sweep direction)
var _atk3_timer := PackedInt32Array()   # per-column countdown (14)
var udp_seen := false              # can_draw_self: off at every step (g_Step_A2.gml:7), on in udp
var udp_tex: Texture2D
var udp_xs := 1                    # xScale
var _item := []                    # what version 2 holds: [object, version, room, row, id, own_place]
var _item_sought := false

static var _tex := {}


## Shared boss frame (BOSS_CHAIN_PLAN): WAITING/SEALING/INTRO/DUEL.
var director := BossDirector.new()


func _init() -> void:
	director.start_timer = 64          # Boss_update_start per-boss intro (:31)
	cs_top = [Vector2i(8, 0), Vector2i(24, 0)]
	cs_btm = [Vector2i(8, 48), Vector2i(24, 48)]
	cs_rgt = [Vector2i(31, 8), Vector2i(31, 40)]
	cs_lft = [Vector2i(1, 8), Vector2i(1, 40)]
	oneway_uses_vsub = true
	is_boss = true
	# ver-1 defaults (configure_ver resets HP/palette for ver-2); GO_init_palidx
	# is PI_MOB_RED for BOTH vers (Carock_init2.gml:26) — was wrongly "PUR".
	body_hb_idx = 15                   # Carock01 BodyHB (combat.json)
	react_sword = 255
	attack_level = 4
	set_vitals(16, 400)                # configure_ver() is authoritative
	apply_mob_palette("RED")
	if _tex.is_empty():
		_tex["idle"] = load("res://assets/enemies/spr_Carock_1a_0.png")
		_tex["attack"] = load("res://assets/enemies/spr_Carock_1b_0.png")
		_tex["fwd"] = load("res://assets/enemies/spr_Carock_2a_1_v2_WRB_0.png")


## Called by Main after `ver` is known (data carries it): pick the combat row +
## HP + version palette. body_hb 15 / react / atk_lvl come from combat.json;
## HP from dl_HP[hp_idx] (ver1 idx10=16, ver2 idx12=20).
func configure_ver(v: int) -> void:
	ver = v
	set_combat("Carock01", v)          # body_hb 15, react_sword 255, atk_lvl 4/5, RED
	# GM HP = g.dl_HP[HP_IDX]: hp_idx 10 -> $10=16 (ver1), hp_idx 12 -> $14=20 (ver2)
	# (GameObjectData_Create.gml:263,265). Each reflect (2 dmg) drops one HP-bar unit.
	# GameObjectData_Create.gml:1944-1945 XP_IDX $1A / $1B -> 400 / 500, in quest 2 two up
	# (Carock_init2.gml:147-151) -> 600 / 700 (hp unchanged).
	set_vitals(20 if v == 2 else 16,
		StatTables.DL_XP_DEFAULT[(27 if v == 2 else 26) + (2 if SaveGame.quest_num > 1 else 0)])


func place_px(px: int, py: int) -> void:
	xl = px
	yt = py
	position = Vector2(xl, yt)
	# pre-anchor default (probes drive _ground_y themselves); anchor_spawn
	# replaces this with the real Carock_init2 GROUND_Y scan.
	_ground_y = yt + HH


var _anchored := false


func _ready() -> void:
	var mn := get_parent()
	if ver == 2 and mn != null:
		_catch_item()
	if _anchored or mn == null or solid.is_empty() or director.arena_x < 0:
		return
	var pc = mn.get("player") if "player" in mn else null
	if pc == null:
		return
	# Carock_init2.gml:18 / Boss_init_2.gml:10 read viewYC() at create: GM
	# placed the view (g_Room_Start.gml:758-782) before GameObjectMgr_Room_Start
	# creates the room's objects (:812), and main snaps GmView before populate
	anchor_spawn(pc.xl + 8, GmView.yc())


## Carock_init2 anchor (placement sprite 318 spr_Carock_1a 32x48 -> ww_ = 16):
##  - ver 2 (:11-23): random column on the side away from the PC --
##      spawn_xl = ((arena_w>>1)>>3) - $4 - (ww_>>3);  spawn_xl = $4 +
##      irandom(spawn_xl);  <<3;  *= sign_(pc.x<arena_x);  += arena_x;  -= ww_
##  - both vers (:37-40): GROUND_Y = get_ground_y(arena_xl+$08,
##      page_bottom-($3<<3), -1, default); spawn_yt = GROUND_Y - hh(48).
##  - :43 Boss_init_2b(-1): X side flip about arena_x (idempotent for ver 2 --
##      the column already sits on the flip side).
## The old main.gd (x>=16, y-32) hand offsets + the spawn-row _ground_y
## derivation are replaced by this.
func anchor_spawn(pc_x: int, view_yc: int) -> void:
	_anchored = true
	director.prepare_arena(self, view_yc)      # Boss_init_2 runs first (init2 order)
	if ver == 2:
		var span := ((director.arena_w >> 1) >> 3) - 4 - ((WW >> 1) >> 3)   # - _CLMS - (ww_>>3)
		var sxl := 4 + GmEngineRng.irandom(span)                            # $4 + irandom(span) (init2:6)
		sxl = sxl << 3
		var side := 1 if pc_x < director.arena_x else -1                    # sign_(pc.x<arena_x)
		sxl = director.arena_x + sxl * side
		sxl -= WW >> 1                                                       # -= ww_
		xl = sxl
	_ground_y = director.init2_ground_y(self, director.arena_xl + 8, view_yc)
	yt = _ground_y - HH                        # spawn_yt = GROUND_Y - hh (:39)
	xl = director.init_2b_xc(xl + (WW >> 1), pc_x) - (WW >> 1)
	position = Vector2(xl, yt)


## Carock_init2.gml:12 NPC_catch_item(): version 2 takes the item of his room, the first there is, and keeps it until he is dead.
## GM makes the items of a room before all else (go_spawn_priorities.gml:11-57), here most stand behind him in the list: those he takes
## at his first step, which comes before the first picture that shows the things of the room (Main._go_spawn_enter_room).
## An item Link has already is not made at all there (:45): it goes, and he takes the next. Only a kind with a bit of its own can be
## that. A doll, a key, a bag, a jar, a piece of a container counts by its row (data_spawn.gml:48-127), and a row that is taken is not
## in the room, here as there.
func _catch_item() -> void:
	for n in get_parent().get_children():
		if not n is ItemPickup or n.is_queued_for_deletion():
			continue
		var it := n as ItemPickup
		if it.collected:
			return
		it.remove_from_group("enemies")
		it.hide()
		it.queue_free()
		if Player.items & int(ItemPickup.registry().get(it.obj_name, {}).get("bit", 0)) == 0:
			_item = [it.obj_name, it.ver, it.scene_key, it.spawn_i, it.rando_item_id, it.own_place]
			return


## GameObjectB_step.gml:61-72, the end of his death: the item falls out of where he was, with its spawn key and its id, so that it counts
## as the room's own. A boss drops no key before it (:36, g.mod_NoBossKeyDrop = 1).
func _drop_item() -> void:
	if _item.is_empty() or get_parent() == null:
		return
	var it := ItemPickup.make(_item[0], _item[1])
	it.is_drop = true
	DropFall.attach(it, self)                       # vspd = 0
	it.place_px(xl + (WW >> 1) - 4, yt + (HH >> 1) - 16)
	it.settle(solid, solid_w, solid_h)              # Item_init_2.gml, before it has its key again: a fairy hovers over the floor
	it.scene_key = _item[2]
	it.spawn_i = _item[3]
	it.rando_item_id = _item[4]
	it.own_place = _item[5]
	it.add_to_group("enemies")
	it.add_to_group("spawned")
	GameObj.gm_slot_register(it, _item[0])
	get_parent().add_child(it)
	GameAudio.play("_ItemDrop", it)
	_item = []


func tick(player: Player) -> void:
	if dead:
		return
	if ver == 2 and not _item_sought and get_parent() != null:
		_item_sought = true
		if _item.is_empty():
			_catch_item()
	udp_seen = false
	var dying := _boss_pending or (cur_hp <= 0 and dstate == DState.NORMAL)
	if boss_death_tick() if is_boss else death_tick():      # an item guard dies as no boss
		if dying and ver == 2:
			_update_2()
		if _death_done:
			_drop_item()
		position = Vector2(xl, yt)
		queue_redraw()
		return
	if not director.frame_gate(self, player):
		# Carock_update.gml:4-7: before the fight update_EF11 runs, but he is hidden again;
		# the gates and start_timer (:22-37) leave without it
		if director.st == BossDirector.St.WAITING:
			vitals_tick()
			udp_seen = false
		position = Vector2(xl, yt)
		queue_redraw()
		return
	if not _arena_ready:
		_compute_atk_constants()
		_arena_ready = true
	if player == null:
		position = Vector2(xl, yt)
		queue_redraw()
		return

	# --- Carock_update head (:44-88) -----------------------------------------
	behavior = 0                                   # for SoundWave (:45)
	facing_dir = 1 if xl < player.xl else -1       # dir_to_pc (:46; +1 = PC right)
	if ver == 2 and MOD_CAROCK_ATK_3:
		_atk3_column_engine()                      # ver-2 column engine (:53-74)
	if attack_timer > 0:
		attack_timer -= 1                          # (:81-82)
	if sub_state_timer > 0:
		sub_state_timer -= 1                       # (:87-88)

	# --- sub-state machine (:91-404) -----------------------------------------
	match sub_state:
		SS.ATK_1A: _ss_1a()
		SS.ATK_1B: _ss_1b(player)
		SS.ATK_1C: _ss_1c()
		SS.ATK_1D: _ss_1d(player)
		SS.ATK_2A: _ss_2a()
		SS.ATK_2B: _ss_2b(player)
		SS.ATK_3A: _ss_3a()
		SS.ATK_3B: _ss_3b(player)

	position = Vector2(xl, yt)
	queue_redraw()


# --- ATK_1: fade in / shoot / fade out / pick next ----------------------------
func _ss_1a() -> void:   # FADE IN (:95-107)
	if sub_state_timer > 0:
		if sub_state_timer & 1:
			vitals_tick()
		return
	# This is Carock's vulnerability duration (1B). mod_Carock_VulnDur ships 1 -> +5.
	sub_state_timer = DURATION1 + (DURATION6 if MOD_CAROCK_VULNDUR else 0)
	sub_state = SS.ATK_1B


func _ss_1b(player: Player) -> void:   # SHOOT (:118-177)
	if sub_state_timer > 0:
		# Carock_update.gml:82: only with every body sample on screen (!ocs)
		if sub_state_timer == 0x08 \
				and GmView.ocs(xl + (WW >> 1), yt + (HH >> 1), WW, HH) == 0 \
				and Projectile.pool_free(get_tree()):
			_fire_soundwave(player)
		behavior = 1                               # only reflect-valid frame (:165)
		_contact_pc(player)                        # enemy_collide_pc_body (:167-169)
		vitals_tick()
		return
	sub_state_timer = DURATION1
	sub_state = SS.ATK_1C


func _ss_1c() -> void:   # FADE OUT (:188-197)
	if sub_state_timer > 0:
		if sub_state_timer & 1:
			vitals_tick()
		return
	sub_state_timer = 0
	sub_state = SS.ATK_1D


func _ss_1d(player: Player) -> void:   # FIND/SET NEW X (:208-270)
	if sub_state_timer > 0:
		return
	# ver-2 special-attack gate (:212-215): both mods ship 1, so the entry
	# condition reduces to attack_timer==0 && hp < HP>>1.
	if ver == 2 and (MOD_CAROCK_ATK_2 or MOD_CAROCK_ATK_3) \
			and attack_timer == 0 and cur_hp < (max_hp >> 1):
		if MOD_CAROCK_ATK_3 and GmEngineRng.irandom(1) == 1:   # irandom(1) -> 50% ATK_3 (update:138)
			_setup_atk3()
			sub_state_timer = ATK3_DURATION0
			sub_state = SS.ATK_3A
			return
		else:                                            # ATK_2
			sub_state_timer = DURATION3
			sub_state = SS.ATK_2A
			return
	_teleport(player)                              # Carock_update_1
	stun_timer = 0
	sub_state_timer = DURATION1
	sub_state = SS.ATK_1A


# --- ATK_2: descending flame-wall sweep (ver-2) -------------------------------
func _ss_2a() -> void:   # ATK 2 (:280-329)
	if sub_state_timer > 0:
		# pinned to arena center, high slot: set_xy(id, arena_x, Attack2_YT+hh_)
		xl = director.arena_x - (WW >> 1)
		yt = _atk2_yt
		stun_timer = 0
		# in and out of sight: Attack2_CUE3..CUE5, whole between CUE2 and CUE1
		if sub_state_timer >= _atk2_cue3 and sub_state_timer <= ATK2_CUE5 \
				and ((sub_state_timer >= _atk2_cue2 and sub_state_timer <= ATK2_CUE1) \
				or (sub_state_timer & 1)):
			vitals_tick()
		# flame spawn: timer <= CUE1 and every ATK2_TIMING(8) frames (:298-299)
		if sub_state_timer <= ATK2_CUE1 and (sub_state_timer & (ATK2_TIMING - 1)) == 0:
			if _within_arena(_atk2_xl, 8) and Projectile.pool_free(get_tree()):
				_spawn_flame(_atk2_xl, _atk2_yt, ATK2_FLOAT_TMR)
			_atk2_xl += ATK2_SPACING * -_atk2_dir  # walk the spawn point (:314)
		return
	# timer 0 -> recovery
	_atk2_dir = 1 if GmEngineRng.irandom(1) == 1 else -1   # sign_(irandom(1)) (update:206)
	_set_attack2x()
	yt = _ground_y - HH                            # set to atk1 yt (spawn_yt) (:325)
	sub_state_timer = DURATION2
	sub_state = SS.ATK_2B


func _ss_2b(player: Player) -> void:   # POST ATK2 DELAY (:340-349)
	if sub_state_timer > 0:
		return
	_teleport(player)
	attack_timer = DURATION7 + GmEngineRng.irandom(DURATION8)   # update:218/:246   # irandom(255) = 0..255
	sub_state_timer = DURATION1
	sub_state = SS.ATK_1A


# --- ATK_3: telegraphed ground-flame columns (ver-2) --------------------------
func _ss_3a() -> void:   # ATK 3 (:359-383)
	if sub_state_timer > 0:
		xl = director.arena_x - (WW >> 1)
		yt = _atk2_yt
		stun_timer = 0
		if sub_state_timer >= ATK3_CUE0 and sub_state_timer <= ATK3_CUE1 \
				and ((sub_state_timer >= ATK3_CUE2 and sub_state_timer <= ATK3_CUE3) \
				or (sub_state_timer & 1)):
			vitals_tick()
		return
	yt = _ground_y - HH                            # set_xlyt(id, xl, spawn_yt) (:379)
	sub_state_timer = ATK3_DURATION1
	sub_state = SS.ATK_3B


func _ss_3b(player: Player) -> void:   # POST ATK3 DELAY (:394-403)
	if sub_state_timer > 0:
		return
	_teleport(player)
	attack_timer = DURATION7 + GmEngineRng.irandom(DURATION8)   # update:218/:246
	sub_state_timer = DURATION1
	sub_state = SS.ATK_1A


## Carock_update_1: find and set a new x within the arena, pushed off the PC.
func _teleport(player: Player) -> void:
	var axl := director.arena_xl
	var aw := maxi(WW + 1, director.arena_w)
	var pcx := player.xl + 8                        # global.pc.x (PC centre)
	var ww_ := WW >> 1                              # 16
	var _x := axl + ww_ + GmEngineRng.irandom(aw - WW)   # arena_xl + ww_ + irandom(arena_w-ww), inclusive (update_1:1)
	var _dist := ww_ + 8 + 0x14                     # ww_ + pc.ww_(8) + $14(20)
	if _dist >= absi(_x - pcx):                      # too close to the PC
		if absi(pcx - director.arena_x) > (aw >> 1) - _dist:
			_x = pcx + _dist * (1 if pcx < director.arena_x else -1)
		else:
			_x = pcx + _dist * (1 if GmEngineRng.irandom(1) == 1 else -1)   # update_1:12
	xl = _x - ww_                                    # set_xy(id, _x, y): x is centre
	position = Vector2(xl, yt)


## Carock_set_Attack2x.gml:1-2: the sweep origin. GML truth is > 0.5, so
## `!!Attack2_dir` is 1 for +1 and 0 for -1: dir +1 starts at the RIGHT edge and
## walks left, dir -1 at the LEFT edge and walks right (step * -Attack2_dir).
func _set_attack2x() -> void:
	var axl := director.arena_xl
	var aw := director.arena_w
	_atk2_xl = axl + (aw - 8) * (1 if _atk2_dir > 0 else 0)
	_atk2_xl += (GmEngineRng.irandom((ATK2_SPACING >> 3) - 1) << 3) * -_atk2_dir   # set_Attack2x:2


func _setup_atk3() -> void:
	var count := ATK3_COL_OFF.size()                # 14
	var idx := GmEngineRng.irandom((count >> 1) - 1) << 1   # update:141 -> even 0..12
	_atk3_timer.resize(count)
	var non_gap: Array = []
	for i in count:
		_atk3_timer[i] = 0
		if i < idx or i > idx + 1:                   # (idx, idx+1) = the safe gap
			non_gap.append(i)
	GmEngineRng.shuffle(non_gap)                     # ds_list_shuffle (update:150)
	var dur := 0
	for i in non_gap:
		_atk3_timer[i] = ATK3_DURATION1 + dur        # staggered eruption order
		dur += GmEngineRng.irandom(8) + 4             # update:158 = 4..12


## Column engine (Carock_update.gml:53-74): decrement each live column timer; when
## it hits 0, erupt a real Flame1 pillar. Runs unless in 3A above CUE4.
func _atk3_column_engine() -> void:
	if sub_state == SS.ATK_3A and sub_state_timer > ATK3_CUE4:
		return
	for i in range(_atk3_timer.size() - 1, -1, -1):
		if _atk3_timer[i] == 0:
			continue
		_atk3_timer[i] -= 1
		if _atk3_timer[i] != 0:
			continue
		_spawn_atk3_pillar(i)


func _within_arena(x: int, w: int) -> bool:   # wINwAll(x, w, arena_xl, arena_w)
	return x >= director.arena_xl and (x + w) <= (director.arena_xl + director.arena_w)


func _compute_atk_constants() -> void:
	var aw := director.arena_w
	# Attack2_CUE2 = CUE1 - ((arena_w div 32) * 8); CUE3 = CUE2 - $18 (init2:62-63)
	_atk2_cue2 = ATK2_CUE1 - (int(aw / ATK2_SPACING) * ATK2_TIMING)
	_atk2_cue3 = _atk2_cue2 - 0x18
	_atk2_yt = _compute_atk2_yt()
	_atk2_dir = 1 if GmEngineRng.irandom(1) == 1 else -1   # init2:43
	_set_attack2x()                                         # init2:44
	attack_timer = DURATION7 + GmEngineRng.irandom(DURATION8)   # init2:74
	_atk3_timer.resize(ATK3_COL_OFF.size())


## Attack2_YT (ver-2) = ((viewYT()>>3)+3)<<3 — three tiles below the view top
## (Carock_init2.gml:34), read from GmView (the gameplay view, no shake).
func _compute_atk2_yt() -> int:
	var m := get_parent()
	if m != null and "player" in m and m.player != null:
		return ((GmView.yt >> 3) + 3) << 3
	return maxi(0, _ground_y - 200)                 # detached fallback


func _fire_soundwave(player: Player) -> void:
	# Carock_update.gml:86-88: _DIST = 13 + !!facing_dir -- 14 facing right, 13
	# facing left (!!(-1) = 0); _XL = x + _DIST*dir - 4 (x = centre = xl+16)
	var dist := 13 + (1 if facing_dir > 0 else 0)
	var sx := (xl + 16) + dist * facing_dir - 4
	var yb := yt + HH
	# 50% high (yb-$20) when the PC is far (> $A<<3 = 80px), else yb-$10 (:153-156)
	var far := absi((xl + 16) - (player.xl + 8)) > 0x50
	var sy := (yb - 0x20) if (GmEngineRng.irandom(1) == 0 and far) else (yb - 0x10)   # update:90
	var m := get_parent()
	if m == null or not m.has_method("spawn_enemy_shot"):
		return
	# owner_go=self stamps source_inst so a REFLECTED wave returns to Carock;
	# make("soundwave"): PSc5 — the PC shield disintegrates it; REFLECT returns it.
	m.spawn_enemy_shot("soundwave", sx, sy, facing_dir, self)


## ATK_2/ATK_3 hazard flame (Flame1). Pure hostile fire: no reflect branch, so it
## can never damage Carock (and during ATK_2/3 his behavior==0 anyway). float>0
## suspends the fall for that many frames (ATK_2 hover) then it drops.
func _spawn_flame(px: int, py: int, float_frames: int) -> void:
	var m := get_parent()
	if m == null or not m.has_method("spawn_enemy_shot"):
		return
	var w = m.spawn_enemy_shot("flame1", px, py, facing_dir, self)
	if w != null:
		w.hspd = 0
		w.vspd = 0
		if float_frames > 0:
			w.float_tmr = float_frames
			w.life -= float_frames                  # GM: timer -= float_tmr (:310)


func _spawn_atk3_pillar(i: int) -> void:
	var col_x: int = director.arena_xl + ATK3_COL_OFF[i]
	var m := get_parent()
	if m == null or not m.has_method("spawn_enemy_shot"):
		return
	# GOC1_create(dg[i,0]-4, Attack3_Y-8, ...): Attack3_Y = GROUND_Y-8 -> y = GROUND_Y-16
	var w = m.spawn_enemy_shot("flame1", col_x - 4, _ground_y - 16, facing_dir, self)
	if w != null:
		w.hspd = 0
		w.vspd = 0


func _contact_pc(player: Player) -> void:
	if player == null or player.dead_flag:
		return
	if touches_pc(player, body_box(), true):
		player.take_damage_from(xl + (WW >> 1), false, attack_level, -1, self)   # Carock_update.gml:109-112


# --- draw ---------------------------------------------------------------------
func _draw() -> void:
	director.draw_hp_bar(self)         # boss-side vertical HP bar (§6.13)
	# explosion shower = pooled BossExplosion GOCs (boss_death_tick); the
	# body stays drawn until the flash cue
	if udp_seen and not boss_explo_draw() and (is_boss or udp_shown()):
		# Carock_draw.gml:3 GO_draw_sprite(sprite, palidx) at (drawX, drawY)
		# with xScale -- draw_sprite_ mirrors iff xscale == -1, so flip =
		# xscale < 0 (raw art at +1).
		draw_gm(udp_tex, udp_xs < 0)
	_draw_atk3_telegraph()


## Carock_udp.gml. He shows only on the steps his script calls update_EF11.
func udp() -> void:
	udp_seen = true
	var pose := _select_pose()
	udp_tex = pose[0]
	udp_xs = pose[1]


## Carock_update_2.gml, the dying of ver 2, after update_EF11: from stun 62 on he is at the
## top of the arena, and he flickers between 95 and 31.
func _update_2() -> void:
	if _boss_dying < BOSS_DEATH_DELAY - 64:
		xl = director.arena_x - (WW >> 1)
		yt = _atk2_yt + 24
	if (_boss_dying & 1) and _boss_dying >= 31 and _boss_dying <= 95:
		udp_seen = false


## Carock_udp pose ladder. Returns [texture, GM xScale] -- the draw flips iff
## xScale < 0 (GO_udp_1 default xScale = facing_dir; the ver-2 ladders below
## OVERRIDE it verbatim).
func _select_pose() -> Array:
	# ver-2 death: SPRITE_FORWARD, xScale = 1 (Carock_udp.gml:65-72)
	if ver == 2 and (_boss_explo > 0 or (_boss_pending and _boss_dying < BOSS_DEATH_DELAY - 64)):
		return [_tex.get("fwd"), 1]
	# ATK_3A ver-2: always SPRITE_FORWARD, xScale = 1 (:53-58)
	if ver == 2 and MOD_CAROCK_ATK_3 and sub_state == SS.ATK_3A:
		return [_tex.get("fwd"), 1]
	# ATK_2A ver-2 cascading pose ladder (:13-49) by sub_state_timer (from 208).
	# Before the first cue (t >= CUE1+24) NOTHING has overridden xScale yet --
	# it is still GO_udp_1's facing_dir, with the base :7-9 ATTACK sprite.
	if ver == 2 and MOD_CAROCK_ATK_2 and sub_state == SS.ATK_2A:
		var t := sub_state_timer
		var span3 := int((ATK2_CUE1 - _atk2_cue2) / 3)
		var tex: Texture2D = _tex.get("attack")
		var xs := facing_dir
		if t < ATK2_CUE1 + 0x18:               # < 176 wind-up (idle, xScale=dir)
			tex = _tex.get("idle"); xs = _atk2_dir
		if t <= ATK2_CUE1:                      # <= 152 spawning (attack, xScale=dir)
			tex = _tex.get("attack"); xs = _atk2_dir
		if t < ATK2_CUE1 - span3:              # forward (xScale=1)
			tex = _tex.get("fwd"); xs = 1
		if t < _atk2_cue2 + span3:             # attack (xScale=-dir)
			tex = _tex.get("attack"); xs = -_atk2_dir
		if t < _atk2_cue2:                      # wind-down (idle, xScale=-dir)
			tex = _tex.get("idle"); xs = -_atk2_dir
		return [tex, xs]
	# default sprite: idle during 1A, else attack (:7-9); xScale untouched by
	# the udp = facing_dir (update_EF11 -> GO_udp_1)
	var d: Texture2D = _tex.get("idle") if sub_state == SS.ATK_1A else _tex.get("attack")
	return [d, facing_dir]


## Carock_draw.gml:7-23: while a column timer runs, blink a small telegraph flame
## at ground level (spr_Flame_Small_1a, PI_MOB_ORG) so the pillar is fair.
func _draw_atk3_telegraph() -> void:
	if ver != 2 or not MOD_CAROCK_ATK_3:
		return
	if sub_state == SS.ATK_3A and sub_state_timer > ATK3_CUE4:
		return
	if not _tex.has("flame_small"):
		# baked ORG texture: final colors don't match the boss shader's c_from,
		# so they pass through unrecolored (stays orange under the RED material).
		_tex["flame_small"] = Palette.baked_mob_texture(
			"res://assets/enemies/spr_Flame_Small_1a_0.png", "ORG")
	var fs: Texture2D = _tex.get("flame_small")
	if fs == null:
		return
	var fw := fs.get_width()
	var fh := fs.get_height()
	for i in _atk3_timer.size():
		var t := _atk3_timer[i]
		if t == 0:
			continue
		if t <= 0x20 or (t & 1) == 1:              # blink (timer<=32 or odd)
			var col_x: int = director.arena_xl + ATK3_COL_OFF[i]
			var fy := _ground_y - (fh >> 1)         # FlameSmall_SPRITE_Y = GROUND_Y - h/2
			var lx := col_x - position.x - (fw >> 1)   # origin-centred, world -> local
			var ly := fy - position.y - (fh >> 1)
			# GM xscale = sign_(timer & 4) -- sign_(0) = -1, so the telegraph
			# MIRRORS about its origin whenever bit 2 is clear (Carock_draw:17)
			var tflip := (t & 4) == 0
			if tflip:
				draw_set_transform(Vector2((col_x - position.x) * 2.0, 0.0), 0.0, Vector2(-1, 1))
			draw_texture(fs, Vector2(lx, ly))
			if tflip:
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

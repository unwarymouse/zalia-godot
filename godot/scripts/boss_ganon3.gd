class_name BossGanon3
extends GameObj
## Ganon3 — the slime + orbiting-skull FINAL battle of Dragmire Tower
## (`_PalcH_22`, tile PalcH_255) and the `_Phase02` chase CAMEO one room back
## (`_PalcH_21`, tile PalcH_033). W7 Ganon endgame Phases 4+5
## (notes/unported_mechanics/RESEARCH_GANON_FORMS.md §5, §5.7, §8). Sources:
## Ganon3_init1/init2/update/update_battle(+_1a/_1b/_1c/_2a/_3a)/
## skull_update_1a/2a/3a/update_skull_hb/Fire_update(_1a)/SlimeSpawn_update/
## ProjRain_update(_1a)/udp/draw/end, Ganon_init_1, Ganon_update_xy,
## Ganon2_update_4/6/6a, init_body_hb_data, aud_play_combo1, draw_skull_1a,
## rm_data_init_Palc_H, rm_data_init_West_A (ZALiA-src/scripts, re-verified
## against extracted/code).
##
## The GM shape, kept exactly:
##  - NO ArenaGates, NO camera pin (Boss_init_2 excludes ancestor Ganon obj 36);
##    the boss builds its own DOOR-OF-BLOCKS seal (INTRO2, same 2x2
##    ts_DungeonH01 $EE blocks as Ganon1). The HP BAR **is** drawn — Ganon3 is
##    the ONLY Ganon form that runs Boss_HPBar_udp (Ganon3_update_battle.gml:14;
##    Ganon1_update_battle:7 / Ganon2_update_battle:8 are commented out).
##  - hp = g.dl_HP_DEFAULT[$0D] = 24, rando-proof (Ganon3_init2.gml:115-116),
##    split into 3 rounds x [skull_default 8, skull_current, slime_default 6,
##    slime_current 8=6+2] (init2:120-135). The slime body is NEVER damaged:
##    sword hits while the skull is hidden decrement the round's slime counter
##    (8 hits -> the skull LAUNCHES, update_battle_1c:54-60); while the skull
##    is free, body hits CLANK (_ElevatorMove + _Stab + step). The free SKULL
##    (10x16 HB, radius 8) is the only damage target: each hit = hp-- and
##    pool--, 48f stun (update_battle:300-365). Pool empty -> the skull merges
##    back (MERGE1/2, dive speed cap $70); 3rd-round pool empty -> DEFEATED
##    (update_battle:400-423 return true, DEV_BattleEnding_current = 2 —
##    init1:83-84 assigns 1 then immediately 2; the ending-1 "fall out of the
##    world" branch is dev-superseded dead code, not ported). Slow play (768f
##    free without clearing the pool) re-merges with the pool refilled to
##    max(cur, default>>1 = 4) and slime counter halved to 3, hp recomputed
##    from the remaining pools (update_battle:604-629).
##  - Attacks (DECIDE never picks Attack1 — it is entered only via the body-hit
##    counter or fire coverage, update_battle:1156-1181): A2 hop pursuit (hspd
##    tiers $30/$40/$50/$60 by distance bands, vspd -($30|$40), a Flame2
##    dropped at the apex with vspd $10); A3 ProjRain cast (screen flash +
##    _Cast_Spell, rain 256f, cooldown 512f); A4 wall charge (hop to the wall
##    behind him, cling ROTATED 90/270 with the lean HBs, rocket across at $60,
##    bounce off the far wall hspd -/+$18 vspd -$18).
##  - ProjRain (Ganon3_ProjRain_update/_1a): up to 16 falling rocks, one per
##    16f from a diagonal band above the view, dx -(1|2), dy +(1|2);
##    shield-blockable (rock pops up 2px, 14f splash), else 12 raw damage
##    (PC_take_damage alt); sky strobes C_RED4 20f then C_ORG4 ~6f then back.
##  - Fire grid (Ganon3_Fire_update/_1a + update_battle_1b): one cell per 8x8
##    of the 48x32 slime (24 cells; the two TOP corners 0/5 are never
##    flammable, init1:238-240). PC FIRE projectiles that touch the body
##    ignite the touched cell for 64f. SHIPPED-GM QUIRKS kept verbatim:
##    (a) `Slime_CLMS = (Slime_W_<<1)<<3` = 384 (init1:269 — NOT >>3=6), so the
##    ignition index `row*384 + clm` (update_battle_1b:53) is in-grid only for
##    row 0: ONLY the slime's top 8px strip can ignite (rows 1-3 are ds_grid
##    OOB no-ops). (b) The spread loop computes 9 neighbor indices and then
##    OVERWRITES the index with `((ww>>3)*(hh>>3))-1` = 23 (Fire_update:87-88,
##    verified in extracted/code) — spread ALWAYS targets the bottom-right
##    cell. Net: the flammable universe is {1,2,3,4,23} = 5 cells, so the
##    coverage>=6 forced-emerge branch (Fire_update:46-67) is UNREACHABLE in
##    shipped data — ported verbatim anyway (probes drive the grid directly to
##    prove the branch). Fast movement (speed >= $18, effective >= $20) burns
##    timers at double speed. Fire cells are NEVER drawn (Ganon3_draw:143-165
##    is commented out in GM).
##  - Spell hooks (the only fight with all three): THUNDER (bit 128) freezes
##    slime movement 256f (update_battle:45-48 — routed through the port's
##    apply_thunder choke point; react_thun 0 = no damage); ENIGMA (bit 64)
##    ejects Bot_A ver-4 minions (Ganon3_SlimeSpawn_update: tokens 6+rand(4),
##    one per 16f of the 64f timer -> exactly 4 Bots per cast since the timer
##    parks at 0 with tokens left — verbatim); FIRE (bit 16) feeds the grid.
##    ENIGMA is SHIPPED (main._cast_spell case 64 -> _enigma_transform, cost
##    16); this hook keys off the spell-history tail and fires whenever a
##    taught 64 cast lands.
##  - PHASE2 cameo (rm 21): arena widened to the whole room +-32 (init2:97-102),
##    the slime (pale PI_BGR1) hops right (Ganon2_update_6($20,1)) after the
##    room-entry control window; fully past the right edge -> quest
##    "Ganon3_Phase02" = 1 + despawn (Ganon3_update.gml:77-94). Already
##    flagged -> despawns at init (init2:199-210). Ganon2_init2 RESETS the
##    flag when a Ganon2 fight starts (W6, shipped).
##  - Victory (Ganon3_update.gml:247-347, 462-591 / research §5.7): _EnemyDeath
##    at 0.7 + all music stopped -> POST_BATTLE1 (despawn GOCs, combo1($C),
##    stun $38) -> POST_BATTLE2 arms Explosion_timer $A0 / sound-cue timer1 41
##    -> EXPLODE_BODY (shower around the SKULL each odd frame, extra body
##    bursts while timer>$68, screen flash + _Boss_Explode + shake at the cue;
##    body/skull flicker out at cues $60/$48/$30, Ganon3_udp:8-25) -> 96f ->
##    FANFARE_PRE1 (PC snapped to ground + IDLE + pc_lock, play _GameClear;
##    failsafe = round(track_len*60)+8, Ganon3_init1:194-197) -> FANFARE waits
##    for the jingle -> 96f -> EXIT_RM: find the room's MID exit
##    ((exitNum & $F0) == g.EXIT_DIR_MID = $00, g_Create.gml:2277; precedence
##    verified in extracted Ganon3_update: `(exitNum & 240) == g.EXIT_DIR_MID`)
##    -> g.exit_leave forces the door, `g.game_end_state = 1` -> DONE. The
##    door's GM destination is DYNAMIC: dm_rm["GameEnd1B_TO_EXIT_NAME"] +
##    "_goto_reen" -> `_WestA_0001`'s reen = **`_WestA_3B00`** (rm 59 "North
##    Castle", tile WestA_059; rm_data_init_Palc_H.gml "22" block +
##    rm_data_init_West_A.gml:1196,1214; the port's spawns.json mirrors it:
##    _WestA_0001.goto = "_WestA_3B00" while _PalcH_2200.goto is null — the
##    extractor could not evaluate the dm_rm indirection, so GAMEEND_GOTO
##    carries it). W8 builds the Cutscene_GameEnd_1A/1B ceremony that CONSUMES
##    game_end_state; this slice ends at the door.
##
## Quest keys (GM string builds; rm 22's only data_spawn = PRIO00):
##  - "_Has_Reached_Ganon3" (Ganon3_init1.gml:428)
##  - "Ganon3_Phase02" (Ganon3_update:89 cameo-exit; ALSO set by INTRO1 entry,
##    init2:105-107 — reaching the battle room consumes the cameo)
##  - Defeated "_File_Quest01_Defeated__PalcH_22_PRIO00": READ-ONLY in GM
##    (init2:214 routes a defeated re-entry straight to EXIT_RM) — NO Ganon3
##    script ever WRITES it (victory is fully scripted, no payout path), so a
##    post-victory re-entry refights. Ported verbatim: the read exists, no
##    writer.
##
## Not here: dg_fire columns 0/1 (offsets nothing reads, the fire's draw block is commented
## out) and the music failsafe of the battle (Ganon3_update:264-274; main._play_music never
## starts a theme twice). body_box() has the boxes of init_body_hb_data.gml:454-485.

const WW := 48                  # spr_Slime_Body1_Large1a 48x32 (meta/sprites)
const HH := 32
const SLIME_W_ := 24            # halves (Ganon_init_1.gml:14-15)
const SLIME_H_ := 16
const HP_DEFAULT := 24          # g.dl_HP_DEFAULT[$0D] (Ganon3_init2.gml:115-116)
const ATK := 10                 # data_go_prop2 Ganon3 atk (combat.json, W1 row)
const VSPD_GRAV_C := 2          # Ganon3_init1.gml:202

const STUN_DURATION1 := 48      # init_vars_go_2a.gml:2
const STUN_MOVEMENT_DUR := 0x100   # THUNDER freeze (init1:208)
const A1_TIMEOUT1 := 0x180      # $40*$6 IDLE wait (init1:118)
const A1_TIMEOUT2 := 0x300      # $40*$C free-flight window (init1:119)
const ROAR_DELAY_DUR := 0x0D    # $C+1 (init1:289)
const ROAR_COOLDOWN_DUR := 0x100   # init1:292
const TELL1_DUR := 0x20         # init1:283

# skull speed bytes (init1:307-311, 330-346)
const SKULL_SPEED1 := 0x40
const SKULL_SPEED2 := 0x40      # = SPEED1
const SKULL_SPEED3 := 0x70      # MERGE2 dive vertical cap
const SKULL_SPEED4 := 0x30      # = SPEED2-$10 (round-1 launch)
const SKULL_LAUNCH := [0x20, 0x30, 0x40]   # dg_Skull_SPEED rows (unused seed
											# pool for the pre-battle speeds)
const SKULL_HB_W := 10          # init1:349-354
const SKULL_HB_H := 16
const SKULL_HB_R := 8           # nonzero -> circle at (Skull_x, Skull_y)
const SKULL_CS_OFF := 10        # SkullAura_W_(12) - 2 (init1:360)
const AURA_H_ := 12             # spr_Aura_3a_1 24x24 halves

const SLIME_CHANGE_DUR1 := 0x8  # init1:277-280 ($8/$10/$20 flicker masks)

# fire grid (init1:229-240 + Fire_update)
const FIRE_DUR1 := 0x40         # burn life
const FIRE_DUR2 := 0x0C
const FIRE_DUR3 := 0x0C
const FIRE_CELLS := 24          # (ww>>3)*(hh>>3) = 6*4
const FIRE_CLMS := 6            # ww>>3 (the corner-protection stride)
const SLIME_CLMS_GM := 384      # (Slime_W_<<1)<<3 (init1:269) — the SHIPPED
								# row stride; row>0 ignition indexes are OOB
const FIRE_COVERAGE := 6        # forced-emerge threshold (Fire_update:46)

# ProjRain (init1:393-401 + ProjRain_update)
const RAIN_DUR1 := 0x100
const RAIN_DUR2 := 0x200
const RAIN_MAX := 0x10
const RAIN_DMG := 0x0C          # PC_take_damage(id,$0C) alt (ProjRain_1a:27)
const RAIN_SPLASH := 0x0E       # disintegrate timer (ProjRain_1a:33)
const COLOR_RED4 := Color("#A40000")   # p.C_RED4 $0000A4 BGR (p_init.gml:157)
const COLOR_ORG4 := Color("#7C0800")   # p.C_ORG4 $00087C BGR (p_init.gml:162)

# SlimeSpawn / ENIGMA (init1:244-246 + SlimeSpawn_update)
const SPAWN_DUR1 := 0x40
const SPL_ENIGMA := 64          # g_Create spell-bit registry (SPL_SPEL)

# death ceremony (init1:369-389 + g_Create.gml:1948)
const EXPLOSION_DUR1 := 0x90    # 144
const EXPLOSION_DUR2 := 0xA0    # 160
const EXPLOSION_DUR3 := 0x50    # 80
const EXPLOSION_CUE2 := 0x78    # 120 (DUR1-$18) — the sound/flash cue arm
const EXPLOSION_CUE6 := 0x30    # 48 (skull flicker floor)
const EXPLOSION_CUE7 := 0x48    # 72
const EXPLOSION_CUE8 := 0x60    # 96 (body solid floor)
const FLASH_CUE := 104          # g.BOSS_DEATH_FLASH_CUE (GM trio duration)

# door-of-blocks (init2:165-170 + Ganon3_update INTRO2; Ganon1's seal)
const DOOR_TS := "ts_DungeonH01"
const DOOR_TSRC := 0xEE

# GM-true body HB rows (init_body_hb_data.gml:454-485; combat.json rows 98-101
# carry the extractor sprite_get_* fallback — overridden in body_box()):
const BODY_HB_BASE := [8, 8, 32, 24]        # row 98 (and 101)
const BODY_HB_LEAN_L := [16, 8, 24, 32]     # row 99 — cling on the LEFT wall
const BODY_HB_LEAN_R := [8, 16, 24, 32]     # row 100 — cling on the RIGHT wall

const QUEST_REACHED := "_Has_Reached_Ganon3"    # Ganon3_init1.gml:428
const QUEST_PHASE02 := "Ganon3_Phase02"         # object name + "_Phase02"
## Per-quest datakey (read-only in GM) — threaded (#198).
static func quest_defeated_key() -> String:
	return "_File_Quest%02X_Defeated__PalcH_22_PRIO00" % SaveGame.quest_num
## The forced mid door's destination (see header — GM dynamic resolution;
## _WestA_3B00 = North Castle rm 59's own mid door, spawn 31,55).
const GAMEEND_GOTO := "_WestA_3B00"

# GM sub_state enum, ordinals exact (Ganon3_init1.gml:20-41)
enum SS { PHASE1 = 1, PHASE2, PHASE3, PHASE4, RM_ENTER, DIALOGUE1, INTRO1,
	INTRO2, INTRO3, BATTLE, POST_BATTLE1, POST_BATTLE2, POST_BATTLE3,
	EXPLODE_BODY, DIALOGUE2, FANFARE_PRE1, FANFARE, FANFARE_DONE, EXIT_RM,
	DONE }
# GM BattleState enum, ordinals exact (init1:43-79; A4 POSITION2 is commented
# out in GM so DECIDE lands on 30)
enum BS { A1_INIT = 1, A1_INIT2, A1_IDLE, A1_EMERGE, A1, A1_MERGE1, A1_MERGE2,
	A1_MERGE3, A1_DONE, A2_INIT, A2_INIT2, A2_IDLE, A2_TELL, A2_JUMP, A2_DONE,
	A3_INIT, A3_IDLE, A3_CAST, A3_SPELL1, A3_SPELL2, A3_DONE, A4_INIT,
	A4_IDLE, A4_POSITION1, A4_JUMP_DELAY, A4_JUMP, A4_LAND1, A4_LAND2,
	A4_DONE, DECIDE = 30 }

var phase := 0                  # _PhaseNN spawn prop (init2:66-93, clamp 0-4)
var sub_state: int = SS.RM_ENTER
var battle_state: int = BS.A2_INIT   # init1:79
var attack_id := 2              # init1:99 choose(2,3,4) — reseeded at INTRO3
var timer := 4                  # init2:195
var timer1 := 0
var timer2 := 0
var ww := WW                    # draw_gm/pushback anchors
var hh := HH
var _grav := 0                  # GM vspd_grav (post-add, updateY.gml:37)
var hspd_dir_g := 1             # GM hspd_dir (attack steering)
var dead := false               # group protocol only

# rounds model (init2:120-135): [round] -> skull default/current, slime
# default/current ("current" slime = hits_to_emerge)
var skull_def := [8, 8, 8]
var skull_cur := [8, 8, 8]
var slime_def := [6, 6, 6]
var slime_cur := [8, 8, 8]
var attack_round := 1           # 1-based (GM Attack_round)
const ATTACK_ROUNDS := 3

# skull state (world coords are the skull CENTRE, like GM x/y)
var skull_x := 0
var skull_y := 0
var skull_hspd := 0             # byte
var skull_vspd := 0             # byte
var skull_cling := true         # SkullClingState (reset CLING each frame)
var skull_hit_counter := 0
var orbit_passes_x := 0
var orbit_passes_y := 0
var _skull_latch := false       # SkullHB_colliding & CS_SW1
var _body_latch := false        # cs & CS_SW1 (body sword one-hit latch)
var _proj_latch := false        # cs & CS_PR1 (beam/flame pushback latch)

# timers (battle head, update_battle:18-33 + init1)
var stun_movement := 0          # THUNDER freeze
var a1_timeout := 0
var tell1 := 0
var slime_change := 0
var roar_delay := 0
var roar_cooldown := 0
var _roar_anim := 0             # audio_is_playing(SND_BOSS_ROAR) proxy
var _roar_frames := 60          # stream length in frames (loaded at init)
var explosion_timer := 0
var sprites_idx := 0            # dg_SPRITES row (0 = 1a set, 1 = 2a set)

# fire grid (state: 1 flammable / 0 burning-or-cooldown / -1 never; timer)
var fire_state: Array[int] = []
var fire_timer: Array[int] = []

# ProjRain slots [x, y, dx, dy, state, splash]
var rain := []
var rain_timer := 0
var rain_cooldown := 0
var rain_cast_count := 0        # ProjRainCast_count — the += is UNREACHABLE in
								# GM (after the switch breaks, update_battle:
								# 1183), so this stays 0 for life; kept for
								# probe visibility
var _rain_flash := 0            # p.Flash_Bgr_timer2 proxy (spawn/strobe hold)
var _sky_dirty := false
var _sky_color := Color.BLACK    # COLOR0 (Ganon3_init1.gml:103)

# SlimeSpawn / ENIGMA
var spawn_tokens := 0
var spawn_timer := 0
var _spell_hist_len := -1       # spell-history edge detector

# door seal
var door_xl := 0
var door_yt := 0
var door_count_max := 0
var door_count := 0

# arena (init2:11-27; PHASE2 widens, init2:97-102)
var arena_xl := 0
var arena_xr := 0
var arena_x := 0
var arena_w := 0
var arena_yb := 0
var ground_y_gm := 0

# presentation
var can_draw_self := true
var skull_can_draw := false
var aura_can_draw := false
var crystal_can_draw := false
var fanfare_failsafe := 0
var _puffs: Array = []          # [cx, cy, ttl, slot] BossExplosion stand-ins; each
                                # holds a real dl_goc1 slot (Projectile.claim_slot)
var _anchored := false

var director := BossDirector.new()   # HP bar + shake statics only (no gates)
var _mat_bgr1: Material = null       # PHASE2 pale palette (Slime_PI1, init1:271)
var _mat_pur: Material = null        # battle palette (Slime_PI2 = PI_MOB_PUR)

static var _tex := {}
var _fx_under: G3UnderFx = null
var _fx_over: G3OverFx = null


## Under-layer child (z -1): aura -> skull composite -> crystal — GM draws
## these BEFORE the slime body (Ganon3_draw.gml:19-58), so the clinging skull
## hides INSIDE the slime.
class G3UnderFx extends Node2D:
	var b: BossGanon3
	func _draw() -> void:
		if b != null:
			b._draw_under(self)


## Over-layer child (z +1): ProjRain rocks/splashes + explosion puffs — GM
## draws the rain AFTER the body (Ganon3_draw.gml:115-136).
class G3OverFx extends Node2D:
	var b: BossGanon3
	func _draw() -> void:
		if b != null:
			b._draw_over(self)


func _init() -> void:
	set_vitals_default(HP_DEFAULT, 0)   # hp 24 via dl_HP_DEFAULT (init2:73) —
										# rando-immune; victory is scripted,
										# no payout path, xp_idx 0 (combat.json)
	is_boss = true
	director.gates_enabled = false   # obj 36: never gated (Boss_init_2)
	fire_state.resize(FIRE_CELLS)
	fire_timer.resize(FIRE_CELLS)
	for i in FIRE_CELLS:
		fire_state[i] = 1            # 1: currently flammable (init1:233-237)
		fire_timer[i] = 0
	fire_state[0] = -1               # the two TOP corners have no graphic —
	fire_state[FIRE_CLMS - 1] = -1   # never flammable (init1:238-240)
	for i in RAIN_MAX:
		rain.append([0, 0, 0, 0, 0, 0])
	if _tex.is_empty():
		_load_textures()
	_mat_pur = Palette.mob_material("PUR", GameObj.dungeon_scene)
	var roar := "res://assets/sounds/snd_Z1_Boss_Roar_1a.wav"
	if ResourceLoader.exists(roar):
		_roar_frames = int(round((load(roar) as AudioStream).get_length() * 60.0))
	# fanfare failsafe = track length * 60 + 8 (Ganon3_init1.gml:194-197)
	var fan := GameAudio.resolve_stream("_GameClear")
	fanfare_failsafe = (int(round(fan.get_length() * 60.0)) + 8) if fan != null \
		else (0x108 + 8)             # GM's own commented fallback (init1:199)


func _load_textures() -> void:
	# slime sets (init1:252-263): col 0 reg / 1 squished-h / 2 squished-v /
	# 3 shine; row 0 = Large1a set, row 1 = Large2a set.
	_tex["sl_0_0"] = _ld("res://assets/enemies/spr_Slime_Body1_Large1a_0.png")
	_tex["sl_0_1"] = _ld("res://assets/enemies/spr_Slime_Body1_Large1b_0.png")
	_tex["sl_0_2"] = _ld("res://assets/enemies/spr_Slime_Body1_Large1c_0.png")
	_tex["sl_0_3"] = _ld("res://assets/enemies/spr_Slime_Body1_Large1a_Shine1a_0.png")
	_tex["sl_1_0"] = _ld("res://assets/enemies/spr_Slime_Body1_Large2a_0.png")
	_tex["sl_1_1"] = _ld("res://assets/enemies/spr_Slime_Body1_Large2b_0.png")
	_tex["sl_1_2"] = _ld("res://assets/enemies/spr_Slime_Body1_Large2c_0.png")
	_tex["sl_1_3"] = _ld("res://assets/enemies/spr_Slime_Body1_Large2a_Shine1a_0.png")
	# skull composite (draw_skull_1a): presets 2 free / 1 cling / 3 roar-hurt-
	# dead; Mouth2a only in preset 1. All PI_MOB_RED (Skull_PI, init1:299).
	var skull_paths := {
		"sk_Mouth1a": "res://assets/enemies/spr_GanonSkull_Mouth1a_0.png",
		"sk_Mouth2a": "res://assets/enemies/spr_GanonSkull_Mouth2a_0.png",
		"sk_Horns1a": "res://assets/enemies/spr_GanonSkull_Horns1a_0.png",
		"sk_Main1a": "res://assets/enemies/spr_GanonSkull_Main1a_0.png",
		"sk_Nose1a": "res://assets/enemies/spr_GanonSkull_Nose1a_0.png",
		"sk_Eyes1a": "res://assets/enemies/spr_GanonSkull_Eyes1a_0.png",
		"sk_Pupils2a": "res://assets/enemies/spr_GanonSkull_Pupils2a_0.png",
	}
	for k in skull_paths:
		_tex[k] = _ld(skull_paths[k])
	_tex["aura"] = _ld("res://assets/enemies/spr_Aura_3a_1_0.png")
	_tex["crystal"] = _ld("res://assets/enemies/spr_Crystal_1a_0.png")
	# ProjRain: spr_Rock1 + Disintegrate1/2 under ProjRain_PI = PI_MOB_RED
	_tex["rock"] = _ld("res://assets/enemies/spr_Rock1_0.png")
	_tex["dis1"] = _ld("res://assets/enemies/spr_Projectile_Disintegrate1_0.png")
	_tex["dis2"] = _ld("res://assets/enemies/spr_Projectile_Disintegrate2_0.png")
	_tex["ex_a"] = _ld("res://assets/enemies/spr_Explosion1A_0.png")
	_tex["ex_b"] = _ld("res://assets/enemies/spr_Explosion1B_0.png")


## Picture `n` in one of the room's enemy palettes.
static func _mob_tex(n: String, idx: String) -> Texture2D:
	var t: Texture2D = _tex.get(n)
	return Palette.baked_mob_texture(t.resource_path, idx) if t != null else null


static func _ld(p: String) -> Texture2D:
	return load(p) if ResourceLoader.exists(p) else null


func place_px(px: int, py: int) -> void:
	xl = px
	yt = py
	position = Vector2(xl, yt)


func _ready() -> void:
	if not Palette.room_mob.is_empty():
		Palette.set_room_mob(Palette.MOB_SET3)   # Ganon3_init2.gml:18
	if _fx_under == null:
		_fx_under = G3UnderFx.new()
		_fx_under.b = self
		_fx_under.z_index = -1
		add_child(_fx_under)
		_fx_over = G3OverFx.new()
		_fx_over.b = self
		_fx_over.z_index = 1
		add_child(_fx_over)
	# audio_group_stop_all(mus) + can_play gates (Ganon3_init2.gml:149-151);
	# rooms 33/34 author mus1 = 0 anyway (rm_data_init_Palc_H)
	var mn := get_parent()
	if mn != null and "music_player" in mn:
		mn.music_player.stop()
		mn._music_theme = ""


# ------------------------------------------------------------------ geometry

## get_ground_y.gml over this boss's solid grid (GameObj.get_ground_y: the
## start-in-solid latch, clamped _DEFAULT, _SOLID_BITS 1).
func _get_ground_y(px: int, py: int, dir: int, dflt: int) -> int:
	return GameObj.get_ground_y(solid, solid_w, solid_h, px, py, dir, dflt)


func _find_row_solid_up(clm: int, row_start: int, dflt: int) -> int:
	if solid.is_empty() or clm < 0 or clm >= solid_w:
		return dflt
	for r in range(clampi(row_start, 0, solid_h - 1), -1, -1):
		if solid[r * solid_w + clm] & 1:
			return r
	return dflt


## Ganon3_init2: GROUND_Y = get_ground_y(rm_w_, (rm_row0<<3)+128, 1,
## (rm_row0+27)<<3) (init2:2; rm_row0 = rm_rows-32, g_Room_Start.gml:333);
## arena walls via find_clm_solid from the centre at rm_row0+4
## (init2:8-11); data x KEPT, feet snapped to the ground (init2:62); the
## _Phase route (init2:66-93 + 97-107); rounds grid (init2:120-135); door
## geometry (init2:165-170); quests + re-entry routes (init2:199-219).
func anchor_spawn(phase_in: int) -> void:
	_anchored = true
	# init1 (same create event, before init2) draws Attack_id = choose(2,3,4)
	# (:72), then Skull_hspd/vspd from dg_Skull_SPEED (:192-193); every one is
	# overwritten before use (BATTLE entry), so only the engine-stream advance
	# is kept: 3 draws, GML order
	GmEngineRng.choose([2, 3, 4])
	GmEngineRng.irandom(SKULL_LAUNCH.size() - 1)
	GmEngineRng.irandom(SKULL_LAUNCH.size() - 1)
	phase = clampi(phase_in, 0, 4)
	var rm_w := solid_w << 3
	var rm_row0 := solid_h - 32              # g_Room_Start.gml:333
	ground_y_gm = _get_ground_y(rm_w >> 1, (rm_row0 << 3) + 128, 1,
		(rm_row0 + 27) << 3)                 # init2:2
	# arena scan (init2:8-11): find_clm_solid(1, rm_w_>>3, rm_row0+4, -1/+1),
	# no default -> a miss reads -1 & 255 = 255 (find_clm_solid.gml:16)
	var ccol := rm_w >> 4                    # (rm_w_)>>3 = centre column
	var xlc := TileWorld.find_clm_solid(solid, solid_w, solid_h, 1, ccol,
		rm_row0 + 4, -1)
	arena_xl = (xlc + 1) << 3                # init2:9
	var xrc := TileWorld.find_clm_solid(solid, solid_w, solid_h, 1, ccol,
		rm_row0 + 4, 1)
	arena_xr = xrc << 3                      # init2:11
	arena_w = arena_xr - arena_xl
	# arena_x = g.rm_w_ overridden by the "_Arena_x" spawn prop (init2:11-15);
	# main stashes the prop in director.arena_x before this call ($100 rm 22 /
	# $180 rm 21 — both equal rm_w_ in the authored rooms)
	arena_x = director.arena_x if director.arena_x >= 0 else (rm_w >> 1)
	arena_yb = ground_y_gm
	yt = ground_y_gm - HH                    # set_xy(id, x, GROUND_Y-hh_)
	SaveGame.set_quest(QUEST_REACHED)        # init1:428
	timer = 4                                # init2:195
	match phase:
		2:                                   # cameo room (init2:97-102)
			# GM: arena_xl = -PAGE_CLMS (-32, a CELL count used as px — the
			# same units quirk boss_ganon2's arena override records);
			# arena_xr = g.rm_w + (abs(arena_xl)<<1) = rm_w + 64
			arena_xl = -32
			arena_xr = rm_w + 64
			arena_w = arena_xr - arena_xl
			arena_x = arena_xl + (arena_w >> 1)
			sub_state = SS.PHASE2
			if SaveGame.has_quest(QUEST_PHASE02):    # init2:199-210
				can_draw_self = false
				sub_state = SS.DONE
				dead = true                  # state = 0 — instant despawn
		0:                                   # battle room (init2:105-107)
			sub_state = SS.INTRO1
			SaveGame.set_quest(QUEST_PHASE02)
			if SaveGame.has_quest(quest_defeated_key()):   # init2:212-218 (read-only
				sub_state = SS.EXIT_RM               # in GM — see header)
		1:
			sub_state = SS.PHASE1
		3:
			sub_state = SS.PHASE3
		4:
			sub_state = SS.PHASE4
	# rounds grid (init2:120-135): per-round skull pool 24 div 3 (+mod on the
	# last), slime default 6 / current 6+2
	@warning_ignore("integer_division")
	var full := Balance.value("Ganon3", 1, "hp", HP_DEFAULT)
	@warning_ignore("integer_division")
	var per := full / ATTACK_ROUNDS
	for i in ATTACK_ROUNDS:
		skull_def[i] = per + (full % ATTACK_ROUNDS if i == ATTACK_ROUNDS - 1 else 0)
		skull_cur[i] = skull_def[i]
		slime_def[i] = 6
		slime_cur[i] = slime_def[i] + 2
	cur_hp = full
	# director arena mirror (HP bar placement reads arena_w; init2:143-146's
	# HPBar_XOFF = max(0,(viewW-arena_w)>>1)+XPAD is the shipped bar formula)
	director.arena_xl = arena_xl
	director.arena_xr = arena_xr
	director.arena_w = arena_w
	director.arena_x = arena_x
	# door seal geometry (init2:165-170)
	door_xl = arena_xl - 0x10
	var drow := _find_row_solid_up((door_xl >> 3) + 1, (ground_y_gm >> 3) - 1,
		(ground_y_gm >> 3) - 4)
	door_yt = (drow + 1) << 3
	door_count_max = (ground_y_gm - door_yt) >> 4
	door_count = 0
	skull_x = xl + SLIME_W_
	skull_y = yt + SLIME_H_
	position = Vector2(xl, yt)


# ------------------------------------------------------------------ helpers

func _cx() -> int:
	return xl + SLIME_W_


func _cy() -> int:
	return yt + SLIME_H_


static func _abs8(v: int) -> int:
	return v if v < 0x80 else 0x100 - v


static func _bdir(v: int) -> int:
	return 1 if v < 0x80 else -1     # GM byte_dir (0 counts positive)


static func _sign_(cond: bool) -> int:
	return 1 if cond else -1


## GM updateY (updateY.gml): 4.4 step then vspd += vspd_grav (POST-add) with
## the anti-spring clamp — the W5/W6 helper.
func _update_y() -> void:
	if vspd == 0:
		vspd = (vspd + _grav) & 255
		return
	var prev := vspd
	step_y_44()
	vspd = (vspd + _grav) & 255
	if _grav > 0 and prev < 0x80:
		vspd = clampi(vspd, 0x00, 0x7F)


## Ganon3_update_battle_2a: at an arena wall (uses hspd_dir + body edges).
func _at_wall() -> bool:
	return (hspd_dir_g == 1 and (xl + WW) >= arena_xr) \
		or (hspd_dir_g == -1 and xl < arena_xl)


## Ganon_update_xy: updateX unless at a wall, then updateY.
func _update_xy() -> void:
	if not _at_wall():
		step_x_44()
	_update_y()


## Ganon2_update_4: grounded test (y + Slime_H_ >= GROUND_Y).
func _grounded() -> bool:
	return (yt + HH) >= ground_y_gm


## Ganon2_update_6a: the 1-in-8 random hop kick.
func _hop_6a(base_h: int, dir: int) -> bool:
	if GmEngineRng.irandom(7) != 0:             # !irandom(7) (update_6a:1)
		return false
	ogr = 1                                  # OGR_JUMP
	var h := base_h + GmEngineRng.irandom(4) * _sign_(GmEngineRng.irandom(1) == 1)
	h = maxi(h, Player.HSPD_MAX1 + 8)
	hspd = (h * dir) & 255
	hspd_dir_g = 1 if hspd < 0x80 else -1
	vspd = (0xE8 + GmEngineRng.irandom(4) * _sign_(GmEngineRng.irandom(1) == 1)) & 255   # :8
	return true


## Ganon2_update_6: hop mover. Returns true on LANDING.
func _hop_6(base_h: int, dir: int) -> bool:
	_grav = VSPD_GRAV_C
	if _grounded():
		ogr = 0
		yt = ground_y_gm - HH
		vspd = 0
		if _hop_6a(base_h, dir):
			_update_xy()
			GameAudio.play("_WalkWater01", self)   # Jump_SOUND1 (Ganon_init_1:55)
		return false
	_update_xy()
	return _grounded()


## The GM view box (viewXL/viewYT/viewW/viewH = GmView), as boss_ganon2's
## rect_in_view reads it.
func _view_box(_player: Player) -> Rect2:
	return Rect2(GmView.xl, GmView.yt, GmView.w, GmView.h)


func _stop_all_music() -> void:
	var mn := get_parent()
	if mn != null and "music_player" in mn:
		mn.music_player.stop()
		mn._music_theme = ""


func _despawn_all_goc() -> void:
	if not is_inside_tree():
		return
	for n in get_tree().get_nodes_in_group("goc"):
		n.queue_free()


func _combo1_c() -> void:      # $0C: _StrikeEnemy + _EnemyDeath + _Open_LockedDoor
	GameAudio.play("_StrikeEnemy", self)
	GameAudio.play("_EnemyDeath", self)
	GameAudio.play("_Open_LockedDoor", self)


func _combo1_d() -> void:      # $0D: _BlockBreak + _StrikeEnemy at .5
	GameAudio.play("_BlockBreak", self)
	GameAudio.play_file("snd_Strike_Enemy_1a.wav", 0.5, self)


## GM tile_change_1a: write solid + art (TileWorld when live; probes drive the
## shared grid) — boss_ganon1's helper.
func _tile_write(px: int, py: int, bg: String, tsrc: int, solid_v: int) -> void:
	var mn := get_parent()
	if mn != null and "world" in mn and mn.world is TileWorld:
		mn.world.write_tile(px, py, bg, tsrc, solid_v, 0)
	elif not solid.is_empty():
		var cx := px >> 3
		var cy := py >> 3
		if cx >= 0 and cy >= 0 and cx < solid_w and cy < solid_h:
			solid[cy * solid_w + cx] = solid_v


## One 2x2 door block (Ganon3_update INTRO2 loop — tile $EE+((i>1)<<4)+(i&1)
## of ts_DungeonH01, TID_SOLID1; identical to Ganon1's seal).
func _place_door_block(i: int) -> void:
	for k in 4:
		var px := ((door_xl >> 3) + (k & 1)) << 3
		var py := ((door_yt >> 3) + (i << 1) + (1 if k > 1 else 0)) << 3
		_tile_write(px, py, DOOR_TS, DOOR_TSRC + ((1 if k > 1 else 0) << 4) + (k & 1), 1)


## GM-true body HB (see header): base (8,8,32,24); Attack4 wall-cling lean
## boxes by side (update_battle:36-42 — left wall -> row 99, right -> row 100).
func body_box() -> Rect2:
	var r := BODY_HB_BASE
	if battle_state == BS.A4_JUMP_DELAY:
		r = BODY_HB_LEAN_L if _cx() < arena_x else BODY_HB_LEAN_R
	return Rect2(xl + r[0], yt + r[1], r[2], r[3])


static func _circle_hits_rect(cx: int, cy: int, r: int, rect: Rect2) -> bool:
	var nx := clampf(cx, rect.position.x, rect.position.x + rect.size.x)
	var ny := clampf(cy, rect.position.y, rect.position.y + rect.size.y)
	var dx := cx - nx
	var dy := cy - ny
	return (dx * dx + dy * dy) <= r * r


# --------------------------------------------------------------- skull motion

## Ganon3_skull_update_1a: whole-pixel 4.4 step (speed 0 steps 0).
func _skull_step() -> void:
	skull_x += ((_abs8(skull_hspd) >> 4) & 0xF) * _bdir(skull_hspd)
	skull_y += ((_abs8(skull_vspd) >> 4) & 0xF) * _bdir(skull_vspd)


## Ganon3_skull_update_2a: clamp into arena + view.
func _skull_clamp(player: Player) -> void:
	var h := (_abs8(skull_hspd) >> 4) & 0xF
	var v := (_abs8(skull_vspd) >> 4) & 0xF
	var vt := int(_view_box(player).position.y)
	skull_x = GameObj.gm_clamp(skull_x, (arena_xl + SKULL_CS_OFF) - (h - 1),
		(arena_xr - SKULL_CS_OFF) + (h - 1))
	skull_y = GameObj.gm_clamp(skull_y, (vt + SKULL_CS_OFF) - (v - 1),
		(arena_yb - SKULL_CS_OFF) + (v - 1))


## Ganon3_skull_update_3a: solid/bound collision + bounce (round-3 1-in-4
## re-speed to +-SPEED2). Returns colliding-side bits (1 R / 2 L / 4 D / 8 U).
func _skull_bounce(player: Player) -> int:
	var sides := 0
	var vt := int(_view_box(player).position.y)
	if skull_hspd != 0:
		if skull_hspd < 0x80:
			var px := skull_x + SKULL_CS_OFF
			if collide_solid_grid(px, skull_y) != 0 or px > arena_xr:
				sides |= 1
		else:
			var px := skull_x - SKULL_CS_OFF
			if collide_solid_grid(px, skull_y) != 0 or px < arena_xl:
				sides |= 2
	if skull_vspd != 0:
		if skull_vspd < 0x80:
			var py := skull_y + SKULL_CS_OFF
			if collide_solid_grid(skull_x, py) != 0 or py > arena_yb:
				sides |= 4
		else:
			var py := skull_y - SKULL_CS_OFF
			if collide_solid_grid(skull_x, py) != 0 or py < vt:
				sides |= 8
	if sides != 0:
		var h := skull_hspd
		var v := skull_vspd
		if attack_round == 3 and GmEngineRng.irandom(3) == 0:   # skull_update_3a:44
			if sides & 3:
				h = (SKULL_SPEED2 * -_sign_((sides & 1) != 0)) & 255
			if sides & 0xC:
				v = (SKULL_SPEED2 * -_sign_((sides & 4) != 0)) & 255
		else:
			if sides & 3:
				h = (_abs8(h) * -_sign_((sides & 1) != 0)) & 255
			if sides & 0xC:
				v = (_abs8(v) * -_sign_((sides & 4) != 0)) & 255
		skull_hspd = h
		skull_vspd = v
	return sides


## Ganon3_update_battle_3a: homing accel toward (tx,ty), +1/frame (+1 more on
## the g.counter1 & 7 beat when moving away), capped; snap within 1px at low speed.
func _skull_home(tx: int, ty: int, hcap: int, vcap: int) -> void:
	if absi(skull_x - tx) <= 1 and _abs8(skull_hspd) <= 0x20:
		skull_x = tx
		skull_hspd = 0
	elif skull_x != tx:
		var dir := _sign_(skull_x < tx)
		var v := 1 + (1 if (_bdir(skull_hspd) != dir and (GameObj.gcounter1 & 7) == 0) else 0)
		v = mini(_abs8(skull_hspd) + v, hcap)
		skull_hspd = (v * dir) & 255
	if absi(skull_y - ty) <= 1 and _abs8(skull_vspd) <= 0x20:
		skull_y = ty
		skull_vspd = 0
	elif skull_y != ty:
		var dir := _sign_(skull_y < ty)
		var v := 1 + (1 if (_bdir(skull_vspd) != dir and (GameObj.gcounter1 & 7) == 0) else 0)
		v = mini(_abs8(skull_vspd) + v, vcap)
		skull_vspd = (v * dir) & 255


# ------------------------------------------------------------------- tick

func tick(player: Player) -> void:
	if dead:
		return
	if timer > 0:
		timer -= 1
	if timer1 > 0:                           # Ganon3_update.gml:4-6
		timer1 -= 1
	if timer2 > 0:
		timer2 -= 1
	if roar_cooldown > 0:                    # :9-10
		roar_cooldown -= 1
	if roar_delay > 0:                       # :12-21
		roar_delay -= 1
		if roar_delay == 0:
			GameAudio.play_file("snd_Z1_Boss_Roar_1a.wav", 1.0, self)
			_roar_anim = _roar_frames
	if _roar_anim > 0:
		_roar_anim -= 1
	if explosion_timer > 0:                  # :23-24
		explosion_timer -= 1
	_tick_puffs()
	skull_cling = true                       # :31 (battle states set FREE)

	match sub_state:
		SS.PHASE2:
			_ss_phase2(player)
		SS.RM_ENTER:
			# authored spawns never land here (phase 0/2 route at init2), but
			# GM waits out the entry-control window then INTRO1 (:130-137)
			if timer == 0 and (player == null or player.entry_walk == 0):
				sub_state = SS.INTRO1
		SS.INTRO1:
			_ss_intro1(player)
		SS.INTRO2:
			_ss_intro2()
		SS.INTRO3:
			_ss_intro3(player)
		SS.BATTLE:
			if _battle(player):              # :250-261
				GameAudio.play_file("snd_Death_Enemy_1a.wav", 0.7, self)
				_stop_all_music()
				stun_timer = maxi(0, timer2 - (EXPLOSION_DUR3 - 0x10))
				timer = 0
				sub_state = SS.POST_BATTLE1
		SS.POST_BATTLE1:
			_ss_post_battle1()
		SS.POST_BATTLE2:
			if timer == 0:                   # :344-351
				explosion_timer = EXPLOSION_DUR2
				timer1 = (explosion_timer - EXPLOSION_CUE2) + 1   # 41
				sub_state = SS.EXPLODE_BODY
		SS.EXPLODE_BODY:
			_ss_explode_body(player)
		SS.FANFARE_PRE1:
			_ss_fanfare_pre1(player)
		SS.FANFARE:
			_ss_fanfare()
		SS.FANFARE_DONE:
			if timer == 0:                   # :553-558
				sub_state = SS.EXIT_RM
		SS.EXIT_RM:
			_ss_exit_rm(player)
		SS.DONE:
			pass
		_:
			pass                             # PHASE1/3/4, DIALOGUE1/2: empty (GM)

	# :618-623 — the clinging skull rides the body
	if skull_cling and sub_state <= SS.BATTLE:
		skull_x = _cx()
		skull_y = _cy()

	vitals_tick()                            # :627 update_EF11 (stun + udp)
	_fire_update()                           # :630
	_rain_update(player)                     # :631

	position = Vector2(xl, yt)
	queue_redraw()
	if _fx_under != null:
		_fx_under.queue_redraw()
		_fx_over.queue_redraw()


## Ganon3_udp: draw gates + the EXPLODE flicker cues + sprite-set select.
func udp() -> void:
	can_draw_self = sub_state < SS.EXPLODE_BODY
	skull_can_draw = can_draw_self
	if not can_draw_self and sub_state == SS.EXPLODE_BODY and explosion_timer > 0 \
			and explosion_timer >= EXPLOSION_CUE6:
		if explosion_timer >= EXPLOSION_CUE8 \
				or (explosion_timer >= EXPLOSION_CUE7 and (explosion_timer & 2)):
			can_draw_self = true
		if explosion_timer >= EXPLOSION_CUE7 \
				or (explosion_timer >= EXPLOSION_CUE6 and (explosion_timer & 2)):
			skull_can_draw = true
	aura_can_draw = skull_can_draw and not skull_cling and (GameObj.gcounter1 & 3) == 0
	crystal_can_draw = skull_can_draw
	# sprite-set select (udp:43-69; the >= has no upper bound in GM — attack_id
	# stays 1 through the post-A1 DECIDE frame and that keeps set 1)
	if attack_id == 1 and battle_state >= BS.A1_IDLE:
		sprites_idx = 1
	else:
		sprites_idx = 0
	if slime_change > 0:
		var timing := 1 + (1 if slime_change >= SLIME_CHANGE_DUR1 else 0) \
			+ (1 if slime_change >= SLIME_CHANGE_DUR1 * 3 else 0)
		timing = (2 << (timing - 1)) - 1     # $1,3,7
		if (slime_change & timing) == 0:
			sprites_idx = 1 - sprites_idx
	elif skull_cling and stun_timer > 0 and (stun_timer & 2) \
			and stun_timer <= STUN_DURATION1 - (STUN_DURATION1 >> 2):
		sprites_idx = 1
	elif not skull_cling:
		sprites_idx = 1


## THUNDER hook (update_battle:45-48): the port's THUNDER choke point calls
## apply_thunder on on-camera enemies; Ganon3's react_thun is 0 (no damage) —
## the ONLY effect is the 256f movement freeze, and only while the battle
## runs (GM reads g.spell_cast_this_frame inside update_battle).
func apply_thunder() -> void:
	if sub_state == SS.BATTLE:
		stun_movement = STUN_MOVEMENT_DUR


# ----------------------------------------------------------------- states

## PHASE2 — the room-21 chase cameo (Ganon3_update.gml:77-94): after the
## room-entry control window the slime hops right; grounded past the right
## edge -> quest flag + despawn. (GM's `if (timer) break` is commented out.)
func _ss_phase2(player: Player) -> void:
	if player != null and player.entry_walk > 0:
		return                               # g.EnterRoom_control_timer proxy
	skull_x = _cx()                          # Crystal_x/y follow (:81-82)
	skull_y = _cy()
	_hop_6(0x20, 1)                          # Ganon2_update_6($20, 1)
	if _grounded() and xl > (solid_w << 3):  # xl > g.rm_w (:86-87)
		SaveGame.set_quest(QUEST_PHASE02)    # :89
		timer = 0
		sub_state = SS.DONE
		dead = true
		queue_free()


## INTRO1 (:166-176): arm on PC proximity |pc.x - x| < $13<<3 = 152.
func _ss_intro1(player: Player) -> void:
	if timer > 0:
		return
	if player != null and absi((player.xl + 8) - _cx()) < (0x13 << 3):
		player.pc_lock = true                # g.pc_lock = PC_LOCK_ALL
		timer = 0
		sub_state = SS.INTRO2


## INTRO2 (:186-214): a 2x2 door block every 16 frames seals the left exit.
func _ss_intro2() -> void:
	if timer > 0:
		return
	if door_count < door_count_max:
		if (GameObj.gcounter1 & 0xF) == 0:
			_place_door_block(door_count)
			door_count += 1
			_combo1_d()                      # aud_play_combo1($D)
	else:
		timer = 0x10
		sub_state = SS.INTRO3


## INTRO3 (:224-235): unlock, battle music, DECIDE, BATTLE.
func _ss_intro3(player: Player) -> void:
	if timer > 0:
		return
	if player != null:
		player.pc_lock = false
	var mn := get_parent()
	if mn != null and mn.has_method("_play_music"):
		mn._play_music("_Ganon3")            # Boss_play_battle_music: theme
											 # "_Ganon3" = mus_Ganon_Battle1
											 # _Intro -> _Body (Audio_Create:
											 # 1945-1948; music.json row)
	director.st = BossDirector.St.DUEL       # arms the HP bar draw (Ganon3 is
											 # the ONLY form that draws it —
											 # update_battle:14)
	battle_state = BS.DECIDE
	timer = 0
	sub_state = SS.BATTLE


## POST_BATTLE1, DEV_BattleEnding 2 (:324-332): death chord + stun flash.
func _ss_post_battle1() -> void:
	if timer > 0:
		return
	_despawn_all_goc()
	_combo1_c()                              # combo1($C) death sound
	stun_timer = 0x28 + 0x10                 # $38 (:327-328)
	timer = stun_timer >> 1                  # $1C delay explode
	sub_state = SS.POST_BATTLE2


## EXPLODE_BODY (:377-453): shower around the SKULL + body bursts, flash/shake
## at the timer1 cue, then 96f to the fanfare.
func _ss_explode_body(player: Player) -> void:
	if timer > 0:
		return
	if (explosion_timer & 1) and explosion_timer < EXPLOSION_DUR1:
		var count := 1 + (1 if (explosion_timer >= 0x0C and explosion_timer <= 0x40) else 0)
		for i in count:
			# Ganon3_update.gml:223-226: no free dl_goc1 slot -> leave the while
			var sslot := Projectile.claim_slot(self)
			if sslot == -1:
				break
			var px := skull_x + GmEngineRng.irandom(11) * _sign_(GmEngineRng.irandom(1) == 1)   # update:227
			var py := skull_y + GmEngineRng.irandom(11) * _sign_(GmEngineRng.irandom(1) == 1)   # :228
			_puffs.append([px, py + 1, 15, sslot])  # GM -8/-7 GOC top-left -> centre
		if explosion_timer > EXPLOSION_DUR1 - 0x28:
			# :236-239: this `break` is outside any loop, so it leaves
			# `case sub_state_EXPLODE_BODY` — the flash / shake / end checks
			# below are skipped this frame
			var bslot := Projectile.claim_slot(self)
			if bslot == -1:
				return
			var bx := _cx() + GmEngineRng.irandom(SLIME_W_ - 1) * _sign_(GmEngineRng.irandom(1) == 1)   # update:240
			var by := _cy() + GmEngineRng.irandom(SLIME_H_ - 1) * _sign_(GmEngineRng.irandom(1) == 1)   # :241
			_puffs.append([bx, by + 1, 15, bslot])
	if timer1 == 1:                          # :409-420
		timer1 = 0
		var mn := get_parent()
		if mn != null and mn.has_method("screen_flash"):
			mn.screen_flash(BossDirector.SHAKE_FLASH_CUE)
		if player != null:
			player.spell_flash_timer = BossDirector.SHAKE_FLASH_CUE
		GameAudio.play("_Boss_Explode", self)
		BossDirector.set_shake(maxi(0x10, timer2 - 0x10), 2, 1)
	if BossDirector.shake_timer > 0:                      # strength ramp (:422-426)
		var r := 1 if (BossDirector.shake_timer >= 8 and BossDirector.shake_timer <= 0x40) else 0
		BossDirector.shake_sx = 2 + r
		BossDirector.shake_sy = 1 + r
	if explosion_timer == 0:                 # :441-452
		can_draw_self = false
		_stop_all_music()                    # audio_stop_sound(mus_rm_inst)
		timer = 0x60                         # delay fanfare
		sub_state = SS.FANFARE_PRE1


## FANFARE_PRE1 (:478-500): PC snapped to the ground + IDLE + full lock, then
## the _GameClear jingle. The quest clock stops here (Ganon3_update.gml:296).
func _ss_fanfare_pre1(player: Player) -> void:
	if timer > 0:
		return
	if player != null:
		if player.ogr != 0:                  # wait grounded (:481)
			return
		player.yt = ground_y_gm - player.hh()   # set_xy(id, x, GROUND_Y - hh_)
		player.position = Vector2(player.xl, player.yt)
		player.hspd = 0
		player.vspd = 0
		player.behavior = Player.Behavior.IDLE
		player.pc_lock = true                # g.pc_lock = PC_LOCK_ALL (:490)
	var mn := get_parent()
	if mn != null and "quest_timer_state" in mn:
		mn.quest_timer_state = 2             # Ganon3_update.gml:296
	GameAudio.play("_GameClear", self)       # jingle path: stops music, plays
											 # mus_Victory_Fanfare_1a (:494)
	timer = 0
	sub_state = SS.FANFARE


## FANFARE (:510-543): wait for the jingle end (or the length failsafe).
func _ss_fanfare() -> void:
	if fanfare_failsafe > 0:
		fanfare_failsafe -= 1
	if timer > 0:
		return
	var mn := get_parent()
	var still: bool = (mn != null and "jingle_active" in mn and bool(mn.jingle_active))
	if fanfare_failsafe == 0 or not still:
		timer = 0x60                         # delay exiting rm
		sub_state = SS.FANFARE_DONE


## The mid exit of a room's exit list: (exitNum & $F0) == g.EXIT_DIR_MID = $00
## (g_Create.gml:2277; extracted Ganon3_update:332 shows the parenthesization).
## The GM destination is dynamic (header); the port carries GAMEEND_GOTO.
static func resolve_gameend_exit(exits: Array) -> Dictionary:
	for e in exits:
		if (int(e.get("num", -1)) & 0xF0) == 0x00 and int(e.get("num", -1)) >= 0:
			var d: Dictionary = e.duplicate()
			d["goto"] = GAMEEND_GOTO
			return d
	return {}


## EXIT_RM (:568-591): force the mid door, set g.game_end_state = 1, leave.
## W8 (the GameEnd cutscene) consumes game_end_state; pc_lock persists through
## the door (GM-exact) — W8's Cutscene_GameEnd_1B owns it on arrival.
func _ss_exit_rm(player: Player) -> void:
	if timer > 0:
		return
	var mn := get_parent()
	if mn == null or not ("spawn_db" in mn):
		return                               # off-tree probes drive the static
	var exits: Array = mn.spawn_db.get("rooms", {}).get(mn.current_room, {}) \
		.get("exits", [])
	var door := resolve_gameend_exit(exits)
	if door.is_empty():
		return                               # GM loops until found
	if "game_end_state" in mn:
		mn.game_end_state = 1                # g.game_end_state = 1 (:580)
	if "quest_timer_state" in mn:
		mn.quest_timer_state = 0             # Ganon3_update.gml:338
	# GM never clears pc_lock here (Ganon3_update.gml:568-591); W8's
	# Cutscene_GameEnd_1B re-asserts it every frame on arrival.
	sub_state = SS.DONE
	dead = true
	mn._travel(door)                         # g.exit_leave forced transition


# ----------------------------------------------------------------- battle

## Ganon3_update_battle. Returns true on the final-round kill (:400-409).
func _battle(player: Player) -> bool:
	# (:14 Boss_HPBar_udp — drawn from _draw while BATTLE; :18-33 timers)
	if stun_movement > 0:
		stun_movement -= 1
	if a1_timeout > 0:
		a1_timeout -= 1
	if tell1 > 0:
		tell1 -= 1
	if slime_change > 0:
		slime_change -= 1
		# (GM :29-33 flips SPRITES_idx at 0, but udp:43-46 overwrites it every
		#  frame from attack/cling state — the flip is dead; _udp re-derives)
	# THUNDER (:45-48) arrives via apply_thunder. ENIGMA (:52) below:
	_slime_spawn_update(player)
	_battle_1a(player)                       # :60 pc proj + sword vs body
	# ---- contact damage (:62-77): skull source during Attack1, body else
	if SpinTrap.can_collide_this_frame(update_idx) and stun_timer == 0 \
			and player != null and Player.hp > 0:
		var touched := false
		if attack_id == 1:
			touched = _circle_hits_rect(skull_x, skull_y, SKULL_HB_R, player.body_box())
		else:
			touched = body_box().intersects(player.body_box())
		if touched:
			player.take_damage_from(_cx(), false, int(own.get("attack", ATK)), -1, self)     # PC_take_damage.gml:77 pushes from his x

	match battle_state:
		BS.A1_INIT:                          # :113-129
			attack_id = 1
			if timer == 0:
				skull_hspd = 0
				skull_vspd = 0
				_skull_latch = false
				skull_hit_counter = 0
				orbit_passes_x = 0
				orbit_passes_y = 0
				roar_delay = ROAR_DELAY_DUR  # tell: Ganon is vulnerable
				battle_state = BS.A1_INIT2
		BS.A1_INIT2:                         # :139-154 settle to ground
			attack_id = 1
			if timer == 0:
				_grav = VSPD_GRAV_C
				if not _grounded():
					if stun_movement == 0:
						_update_xy()
				elif slime_change == 0:
					a1_timeout = A1_TIMEOUT1
					battle_state = BS.A1_IDLE
		BS.A1_IDLE:                          # :164-208 wait for the stab
			attack_id = 1
			if timer == 0:
				if _body_latch:              # cs & CS_SW1 -> LAUNCH
					var h := SKULL_SPEED2
					var v := SKULL_SPEED2
					match attack_round:
						1:
							h = SKULL_SPEED4
							v = SKULL_SPEED4
						3:
							if GmEngineRng.irandom(3) == 0:            # update_battle:139
								if GmEngineRng.irandom(1):             # :141
									v = int(GmEngineRng.choose([SKULL_SPEED4, SKULL_SPEED2]))   # :144
								else:
									h = int(GmEngineRng.choose([SKULL_SPEED4, SKULL_SPEED2]))   # :149
					var vyc := GmView.yc()            # viewYC()
					skull_hspd = (h * _sign_(skull_x <= arena_x)) & 255
					skull_vspd = (v * _sign_(skull_y <= vyc)) & 255
					a1_timeout = 0
					battle_state = BS.A1_EMERGE
				elif a1_timeout == 0:        # took too long
					battle_state = BS.A1_DONE
		BS.A1_EMERGE:                        # :218-240
			attack_id = 1
			if timer == 0:
				skull_cling = false
				_skull_bounce(player)
				_skull_step()
				_skull_clamp(player)
				if Vector2(_cx(), yt + HH).distance_to(Vector2(skull_x, skull_y)) > SLIME_W_:
					a1_timeout = A1_TIMEOUT2
					battle_state = BS.A1
		BS.A1:
			if _bs_attack1(player):
				return true
		BS.A1_MERGE1:                        # :436-471
			attack_id = 1
			skull_cling = false
			roar_delay = 0
			if timer == 0:
				var tx := _cx()
				var ty := (int(_view_box(player).position.y) - AURA_H_) - (0xC << 3)
				_skull_home(tx, ty, SKULL_SPEED2, SKULL_SPEED2)
				var px := skull_x
				var py := skull_y
				_skull_step()
				var xp := signi(tx - px) != signi(tx - skull_x)
				var yp := signi(ty - py) != signi(ty - skull_y)
				orbit_passes_x += 1 if xp else 0
				orbit_passes_y += 1 if yp else 0
				if orbit_passes_x >= 2:
					skull_x = tx
					skull_hspd = 0
				if yp:
					orbit_passes_y = 0
					skull_hspd = 0
					skull_x = tx
					battle_state = BS.A1_MERGE2
		BS.A1_MERGE2:
			if _bs_merge2(player):
				pass                         # sub_state may flip to POST_BATTLE1
		BS.A1_MERGE3:                        # :588-594 merge reaction anim
			attack_id = 1
			if timer == 0:
				battle_state = BS.A1_DONE
		BS.A1_DONE:                          # :604-629 refill / next round
			attack_id = 1
			roar_delay = 0
			if timer == 0:
				if skull_cur[attack_round - 1] > 0:
					# slow-play penalty: pool >= half default, slime halved
					skull_cur[attack_round - 1] = maxi(skull_cur[attack_round - 1],
						skull_def[attack_round - 1] >> 1)
					slime_cur[attack_round - 1] = slime_def[attack_round - 1] >> 1
					var hpv := 0
					for i in range(attack_round - 1, ATTACK_ROUNDS):
						hpv += skull_cur[i]
					cur_hp = hpv
				else:
					attack_round += 1
				slime_change = SLIME_CHANGE_DUR1
				battle_state = BS.DECIDE
		BS.A2_INIT:                          # :654-663
			attack_id = 2
			if timer == 0:
				_grav = VSPD_GRAV_C
				if not _grounded() and stun_movement == 0:
					_update_xy()
				battle_state = BS.A2_INIT2
		BS.A2_INIT2:                         # :674-694
			attack_id = 2
			if timer == 0:
				_grav = VSPD_GRAV_C
				if not _grounded():
					if stun_movement == 0:
						_update_xy()
				else:
					ogr = 0
					yt = ground_y_gm - HH
					tell1 = TELL1_DUR + 8    # 40f jump tell
					timer = tell1 - 1
					battle_state = BS.A2_TELL
		BS.A2_TELL:                          # :722-728
			attack_id = 2
			if timer == 0:
				timer = 2
				battle_state = BS.A2_JUMP
		BS.A2_JUMP:
			_bs_attack2_jump(player)
		BS.A2_DONE:                          # :809-815
			attack_id = 2
			if timer == 0:
				battle_state = BS.DECIDE
		BS.A3_INIT:                          # :837-845
			attack_id = 3
			if timer == 0:
				battle_state = BS.A3_CAST
		BS.A3_CAST:                          # :877-896
			attack_id = 3
			if timer == 0:
				var mn := get_parent()
				if mn != null and mn.has_method("red_flash"):
					mn.red_flash(33)         # Ganon3_update_battle.gml:591-594; Link does not flash
				GameAudio.play("_Cast_Spell", self)
				var d2 := 0x20               # _DURATION1(33)-1 rain-start delay
				rain_timer = RAIN_DUR1 + d2
				rain_cooldown = RAIN_DUR2 + d2
				_rain_flash = d2 + 2         # 33 after this frame's _rain_update
				timer = d2
				battle_state = BS.A3_DONE
		BS.A3_DONE:                          # :940-946
			attack_id = 3
			if timer == 0:
				battle_state = BS.DECIDE
		BS.A4_INIT:                          # :965-974
			attack_id = 4
			if timer == 0:
				hspd_dir_g = _sign_(player == null or _cx() >= player.xl + 8)
				battle_state = BS.A4_POSITION1
		BS.A4_POSITION1:
			_bs_attack4_position(player)
		BS.A4_JUMP_DELAY:                    # :1037-1047 cling (lean HB + rot)
			attack_id = 4
			if timer == 0:
				battle_state = BS.A4_JUMP
		BS.A4_JUMP:
			_bs_attack4_jump()
		BS.A4_LAND1:                         # :1100-1117
			attack_id = 4
			if timer == 0:
				_grav = VSPD_GRAV_C
				if not _grounded():
					if stun_movement == 0:
						_update_xy()
				else:
					yt = ground_y_gm - HH
					hspd = 0
					vspd = 0
					battle_state = BS.A4_LAND2
		BS.A4_LAND2:                         # :1127-1134
			attack_id = 4
			if timer == 0:
				battle_state = BS.DECIDE
		BS.DECIDE:                           # :1156-1181
			if timer == 0:
				if attack_id == 1:
					rain_cast_count = 0
				var choices := [2, 4] if rain_cooldown > 0 else [2, 3, 4]
				attack_id = choices[GmEngineRng.irandom(choices.size() - 1)]   # update_battle:731
				if attack_id != 3 and rain_cooldown == 0 and rain_cast_count < 2 \
						and GmEngineRng.irandom(1 + rain_cast_count) == 0:   # :733
					attack_id = 3
				match attack_id:
					2: battle_state = BS.A2_INIT
					3: battle_state = BS.A3_INIT
					4: battle_state = BS.A4_INIT
				# GM :1183 `ProjRainCast_count += Attack_id==Attack3_ID` sits
				# after the case breaks — UNREACHABLE, count stays 0 (verbatim)
	return false


## BattleState_Attack1 — the free skull (:250-426). Returns true = DEFEATED.
func _bs_attack1(player: Player) -> bool:
	attack_id = 1
	skull_cling = false
	if timer > 0:
		return false
	if stun_movement == 0:
		var sides := _skull_bounce(player)
		_skull_step()
		_skull_clamp(player)
		# round-3 Flame2 lobs (:267-291)
		# Ganon3_update_battle.gml:195: a full GOC pool skips the lob before
		# any of its draws
		if sides == 0 and attack_round == 3 and Projectile.avail_uidx_goc(32) != -1:
			var mask := 0x80 >> (1 if skull_cur[attack_round - 1]
				<= (skull_def[attack_round - 1] >> 1) else 0)
			mask -= 1                        # $7F full pool / $3F low pool
			if (GameObj.gcounter1 & mask) == 0:
				var xls := (skull_x - 4) + (6 * _bdir(skull_hspd))
				var dir: int
				if absi(arena_x - skull_x) < (arena_w >> 2):
					dir = _sign_(GmEngineRng.irandom(1) == 1)   # :206 sign_(irandom(1))
				else:
					dir = _sign_(skull_x < arena_x)
				var mn := get_parent()
				if mn != null and mn.has_method("spawn_enemy_shot"):
					var pr = mn.spawn_enemy_shot("flame2v1", xls, skull_y - 4, dir, self)
					if pr != null:
						pr.z_index = _behind_z()         # :214
						# :215-217 hspd = 16 + (irandom(1)<<3); vspd = 224 + (irandom(1)<<3)
						pr.hspd = ((0x10 + (GmEngineRng.irandom(1) << 3)) * dir) & 255
						pr.vspd = 0xE0 + (GmEngineRng.irandom(1) << 3)   # -2 / -1.5
	# pc-sword vs the skull (:297-370)
	var hit := false
	if skull_cur[attack_round - 1] > 0 and player != null \
			and player.attack_bits() != 0:
		var sw: Rect2 = player.sword_box()
		if sw.size.x > 0 and _circle_hits_rect(skull_x, skull_y, SKULL_HB_R, sw):
			hit = true
	if hit:
		if not _skull_latch:
			_skull_latch = true
			player.control1_timer = 0x18     # Pushback_DURATION
			if (player.x_scale > 0 and (player.cs & 2) == 0) \
					or (player.x_scale < 0 and (player.cs & 1) == 0):
				player.hspd = (0x4 * -player.x_scale) & 255
			if player.attack_bits() & 8:     # upthrust
				player.vspd = 0
			GameAudio.play("_StrikeEnemy", self)
			a1_timeout = A1_TIMEOUT2
			skull_hit_counter += 1
			stun_timer = STUN_DURATION1
			director.hpbar_timer = stun_timer   # HPBar_timer = stun (:326)
			if skull_cur[attack_round - 1] > 0:
				skull_cur[attack_round - 1] -= 1
				cur_hp -= 1
			if skull_cur[attack_round - 1] > 0:
				# rebound along the swing (:336-358)
				skull_hspd = (_abs8(skull_hspd) * player.x_scale) & 255
				skull_vspd = (_abs8(skull_vspd) * _sign_(GmEngineRng.irandom(1) == 1)) & 255   # :254
				if player.attack_bits() & (4 | 8):
					skull_hspd = (_abs8(skull_hspd) * _sign_(GmEngineRng.irandom(1) == 1)) & 255   # :257
					if player.attack_bits() & 4:
						skull_vspd = _abs8(skull_vspd) & 255
					if player.attack_bits() & 8:
						skull_vspd = (-_abs8(skull_vspd)) & 255
				# :267-280 !irandom(3); irandom(1); choose(SPEED4, SPEED2)
				if attack_round == 3 and GmEngineRng.irandom(3) == 0 \
						and _abs8(skull_hspd) < SKULL_SPEED2 \
						and _abs8(skull_vspd) < SKULL_SPEED2:
					var h := SKULL_SPEED2
					var v := SKULL_SPEED2
					if GmEngineRng.irandom(1):
						v = GmEngineRng.choose([SKULL_SPEED4, SKULL_SPEED2])
					else:
						h = GmEngineRng.choose([SKULL_SPEED4, SKULL_SPEED2])
					skull_hspd = (h * _bdir(skull_hspd)) & 255
					skull_vspd = (v * _bdir(skull_vspd)) & 255
			else:
				a1_timeout = 0
	else:
		_skull_latch = false
	# DEV ending 2 (:400-423)
	if skull_cur[attack_round - 1] == 0 or a1_timeout == 0:
		_skull_latch = false
		if skull_cur[attack_round - 1] == 0 and attack_round >= ATTACK_ROUNDS:
			return true                      # DEFEATED!!!!
		timer = 0
		battle_state = BS.A1_MERGE1
	elif roar_cooldown == 0:                 # roar re-trigger
		roar_delay = 1
		roar_cooldown = ROAR_COOLDOWN_DUR + (GmEngineRng.irandom(4) << 6) + 1   # :334-335
	return false


## A1_MERGE2 — dive back into the body (:481-578). May set POST_BATTLE1
## directly (GM keeps the branch; unreachable under ending 2 — see below).
func _bs_merge2(player: Player) -> bool:
	attack_id = 1
	skull_cling = false
	if timer > 0:
		return false
	var tx := _cx()
	var ty := _cy()
	_skull_home(tx, ty, SKULL_SPEED2, SKULL_SPEED3)   # vertical cap $70
	var px := skull_x
	var py := skull_y
	_skull_step()
	var xp := signi(tx - px) != signi(tx - skull_x)
	var yp := signi(ty - py) != signi(ty - skull_y)
	orbit_passes_x += 1 if xp else 0
	orbit_passes_y += 1 if yp else 0
	if orbit_passes_x >= 2:
		skull_x = tx
		skull_hspd = 0
	if orbit_passes_y >= 1:
		skull_y = ty
		skull_vspd = 0
	if (skull_x == tx or xp) and (skull_y == ty or yp):
		skull_cling = true
		skull_x = tx
		skull_y = ty
		skull_hspd = 0
		skull_vspd = 0
		if skull_cur[attack_round - 1] == 0:
			# escalating merge shake (:556-562)
			var c1 := attack_round >= ATTACK_ROUNDS
			var c2 := attack_round >= 2
			BossDirector.set_shake(0x8 + (((1 if c2 else 0) + (1 if c1 else 0)) << 2),
				0 + (1 if c1 else 0), 1 + (1 if c2 else 0) + (1 if c1 else 0))
			if c1:
				# ending-1 leftover (:564-571) — under DEV ending 2 the A1
				# return-true already fired; kept verbatim
				cur_hp = 0
				stun_timer = STUN_DURATION1
				timer = 0
				sub_state = SS.POST_BATTLE1
				return true
		timer2 = 0x28                        # merge reaction anim
		timer = timer2
		battle_state = BS.A1_MERGE3
	return false


## A2_JUMP — the hop at the PC + the apex Flame2 (:738-799).
func _bs_attack2_jump(player: Player) -> void:
	attack_id = 2
	if timer == 1:
		# JUMP!!!!! distance-banded hspd tiers
		var pcx := player.xl + 8 if player != null else _cx()
		var d0 := absi(_cx() - pcx)
		var d1 := SLIME_W_ + 8               # ww_ + pc.ww_
		var d2 := d1 + (0x05 << 3)
		var d3 := d1 + (0x0C << 3)
		var h := 0x60
		if d0 < d3:
			h = 0x50
		if d0 < d2:
			h = 0x40
		if d0 < d1:
			h = 0x30
		hspd_dir_g = _sign_(player != null and _cx() < pcx)
		hspd = (h * hspd_dir_g) & 255
		var v := 0x30 + (0x10 * GmEngineRng.irandom(1))   # update_battle:531
		vspd = (-v) & 255
		ogr = 1                              # OGR_JUMP
		tell1 = 0
	if stun_movement > 0:
		return                               # THUNDER freezes mid-jump (:764)
	var vprev := vspd
	_grav = VSPD_GRAV_C
	_update_xy()
	if timer > 0:
		return
	# apex Flame2 drop (:772-785): vspd sign flip up -> down
	if not _grounded() and (vprev & 0x80) and vspd < 0x80:
		var mn := get_parent()
		if mn != null and mn.has_method("spawn_enemy_shot"):
			var xls := (_cx() - 4) + (6 * _bdir(hspd))
			var pr = mn.spawn_enemy_shot("flame2v1", xls, (yt + HH) - 8, 1, self)
			if pr != null:
				pr.z_index = _behind_z()     # :551
				pr.hspd = 0
				pr.vspd = 0x10
	if _grounded():                          # LANDING (:788-798)
		hspd = 0
		vspd = 0
		ogr = 0
		yt = ground_y_gm - HH
		timer2 = 0x10                        # flash skull
		timer = 0x10                         # delay next attack
		battle_state = BS.A2_DONE


## A4_POSITION1 — hop to the wall behind him (:1000-1027).
func _bs_attack4_position(player: Player) -> void:
	attack_id = 4
	if timer > 0 or stun_movement > 0:
		return
	_hop_6(maxi(0x28, Player.HSPD_MAX1 + 0x10), hspd_dir_g)
	var pc_hh := player.hh() >> 1            # pc.hh_ (Ganon3_update_battle.gml:632)
	if _at_wall() and not _grounded() \
			and yt + SLIME_H_ >= (ground_y_gm - SLIME_W_ - pc_hh) \
			and yt + SLIME_H_ <= (ground_y_gm - SLIME_W_ - 1):
		# cling x: arena_x + ((arena_w>>1) - Slime_H_) toward the wall (:1012-1016)
		var cxv := ((arena_w >> 1) - SLIME_H_) * _sign_(_cx() > arena_x) + arena_x
		xl = cxv - SLIME_W_
		hspd = 0
		vspd = 0
		tell1 = TELL1_DUR
		timer2 = tell1                       # squish anim
		timer = timer2                       # jump delay
		battle_state = BS.A4_JUMP_DELAY


## A4_JUMP — rocket across the arena, bounce off the far wall (:1057-1090).
func _bs_attack4_jump() -> void:
	attack_id = 4
	if timer > 0 or stun_movement > 0:
		return
	if hspd == 0:
		tell1 = 0
		hspd_dir_g = _sign_(_cx() < arena_x)
		hspd = (0x60 * hspd_dir_g) & 255
		vspd = 0
		step_x_44()
		GameAudio.play("_WalkWater01", self)   # Jump_SOUND1
	elif not _at_wall():
		step_x_44()
	else:
		var pad := SLIME_H_ - 3              # hh_ - 3 = 13
		var cxv := GameObj.gm_clamp(_cx(), arena_xl + pad, arena_xr - pad)
		xl = cxv - SLIME_W_
		hspd_dir_g = -hspd_dir_g
		hspd = (0x18 * hspd_dir_g) & 255
		vspd = (-0x18) & 255
		_grav = VSPD_GRAV_C
		_update_xy()
		timer = 0
		battle_state = BS.A4_LAND1


# ------------------------------------------------- pc projectiles vs the body

## Ganon3_update_battle_1a/_1b/_1c: beams explode + push him back; FIRE flames
## ignite the touched cell; the sword clanks or stuns per the skull state.
func _battle_1a(player: Player) -> void:
	_battle_1b()
	_battle_1c(player)


func _battle_1b() -> void:
	if stun_timer > 0:                       # _1b:4
		return
	if not is_inside_tree():
		return
	var body := body_box()
	var push_dir := 0
	for b in get_tree().get_nodes_in_group("beams"):
		if b is PlayerBeam and not b._spent \
				and body.intersects(b.body_rect()):
			b._spend()                       # _p.state = EXPLODE, $F2 (:25-27)
			push_dir = b.facing
	for fl in get_tree().get_nodes_in_group("player_flames"):
		if fl is PlayerFlame and not fl._spent and body.intersects(fl.body_rect()):
			# fire ignition (_1b:46-64): row*384 + clm — row > 0 is ds_grid
			# OOB in GM (no-op); only the top 8px strip ignites (header)
			var clm := (GameObj.gm_clamp(int(fl.position.x), xl, xl + WW - 1) - xl) >> 3
			var row := (GameObj.gm_clamp(int(fl.position.y), yt, yt + HH - 1) - yt) >> 3
			var idx := row * SLIME_CLMS_GM + clm
			if idx < FIRE_CELLS and fire_state[idx] == 1:
				_fire_ignite(idx, row)
			fl._spend()                      # _p.state = EXPLODE, $F2 (:58-60)
			push_dir = fl.facing
	if push_dir != 0:
		if not _proj_latch:
			_proj_latch = true
		# set_go_hspd_pushbback(id, ($C*_p.facing_dir)&$FF) — a DEAD STORE for
		# Ganon3 in GM too: only GOB_update_1/Enemy_update_1 consume
		# hspd_pushback and Ganon3's frame runs neither (movers = updateX via
		# Ganon_update_xy). Mirrored verbatim, inert.
		hspd_pushback = (0x0C * push_dir) & 255
	else:
		_proj_latch = false


func _battle_1c(player: Player) -> void:
	if player == null:
		return
	var hitting := false
	if player.attack_bits() != 0:
		var sw: Rect2 = player.sword_box()
		if sw.size.x > 0 and sw.intersects(body_box()):
			hitting = true
	if not hitting:
		_body_latch = false
		return
	if _body_latch:
		return
	_body_latch = true
	# PC-side reactions (_1c:15-36)
	if player.attack_bits() & 3:             # high/low stab
		player.control1_timer = 0x18
		if (player.x_scale > 0 and (player.cs & 2) == 0) \
				or (player.x_scale < 0 and (player.cs & 1) == 0):
			player.hspd = (0x0C * -player.x_scale) & 255
	elif player.behavior == Player.Behavior.STAB_DOWN:
		# round(abs8b(vspd) * 1.4) (_1c:18): 7v/5 never ties (5 is odd), so
		# GM's banker's round = (7v + 2) div 5, integer-exact
		@warning_ignore("integer_division")
		var v := (_abs8(player.vspd) * 7 + 2) / 5
		v = clampi(v, 0x08, 0x0C)
		player.vspd = (-v) & 255             # downthrust bounce
	elif player.attack_bits() & 8:
		player.vspd = 0                      # upthrust
	# clank vs stun/counter (_1c:41-61)
	if (attack_id == 1 and battle_state != BS.A1_IDLE) \
			or (attack_id != 1 and player.behavior == Player.Behavior.STAB_DOWN):
		GameAudio.play("_ElevatorMove", self)
		GameAudio.play_file("snd_Sword_Stab_1a.wav", 0.5, self)
		GameAudio.play_file("snd_Z1_Step_1a.wav", 1.0, self)
	else:
		stun_timer = STUN_DURATION1
		GameAudio.play("_StrikeEnemy", self)
		slime_cur[attack_round - 1] -= 1
		# `if (!col3)` (_1c:38-39): only EXACTLY 0 launches the skull; body
		# hits while the skull idles on the body drive it negative, which
		# never re-arms Attack1_INIT
		if slime_cur[attack_round - 1] == 0:
			attack_id = 1                    # the skull EMERGES
			timer = 0
			battle_state = BS.A1_INIT


# --------------------------------------------------------------- fire grid

## Ganon3_Fire_update_1a.gml: cell -> burning, life $40. Grid columns 0/1 are
## draw offsets nothing in GM reads; their engine draws still advance the shared
## stream, so they are made and dropped, in order (:3-12).
func _fire_ignite(idx: int, row := 0) -> void:
	fire_state[idx] = 0
	fire_timer[idx] = FIRE_DUR1
	GmEngineRng.irandom(5)
	GmEngineRng.irandom(5)
	var clm := idx % SLIME_CLMS_GM
	if clm == 0 or clm == SLIME_CLMS_GM - 1:
		GmEngineRng.irandom(3)
	if row == 0:
		GmEngineRng.irandom(3)


## Ganon3_Fire_update — runs EVERY frame (Ganon3_update:630). Burn timers,
## movement damping, re-flammability, coverage check, the clobbered spread.
func _fire_update() -> void:
	var coverage := 0
	for i in range(FIRE_CELLS - 1, -1, -1):
		if fire_timer[i] > 0:
			fire_timer[i] -= 1
		if fire_timer[i] > 0:
			# moving fast puts out flames faster (:22-30): threshold $18,
			# extra decrement only when (speed>>4)>>1 != 0 (>= $20)
			var spd := maxi(_abs8(hspd), _abs8(vspd))
			if spd >= 0x18 and ((spd >> 4) >> 1) != 0:
				fire_timer[i] -= 1
		if fire_timer[i] <= 0:
			fire_timer[i] = 0
			if fire_state[i] != -1:
				fire_state[i] = 1            # flammable again (:34-36)
			continue
		if attack_id == 1:
			continue                         # no coverage/spread while free (:39)
		var in_window := fire_timer[i] >= FIRE_DUR3 \
			and fire_timer[i] <= FIRE_DUR1 - FIRE_DUR2
		coverage += 1 if in_window else 0
		if coverage >= FIRE_COVERAGE:        # forced emerge (:46-67) —
			for j in FIRE_CELLS:             # unreachable in shipped data (max
				if fire_timer[j] == 0:       # 5 flammable cells); probes drive
					continue                 # the grid directly to prove it
				if fire_timer[j] <= FIRE_DUR3 + 8:
					continue
				fire_timer[j] = FIRE_DUR3 + GmEngineRng.irandom(8) * _sign_(GmEngineRng.irandom(1) == 1)   # Fire_update:53
			GameAudio.play("_StrikeEnemy", self)
			slime_change = SLIME_CHANGE_DUR1
			stun_timer = STUN_DURATION1
			timer = 0
			attack_id = 1
			battle_state = BS.A1_INIT
			continue
		if in_window:
			# spread (:71-96): the 9-neighbor shuffle is CLOBBERED by
			# `_idx = ((ww>>3)*(hh>>3))-1` (:87, verified in extracted/code) —
			# every attempt targets the LAST cell; up to 9 tries at 1/3 each
			# the shuffle still draws from the engine stream (:66)
			GmEngineRng.shuffle([0, 1, 2, 3, 4, 5, 6, 7, 8])
			for j in 9:
				if fire_state[FIRE_CELLS - 1] == 1 and GmEngineRng.irandom(2) == 0:   # :99
					_fire_ignite(FIRE_CELLS - 1, (FIRE_CELLS - 1) / SLIME_CLMS_GM)   # :101
					break


# ------------------------------------------------------- ENIGMA slime spawn

## Ganon3_SlimeSpawn_update (gated on !StunMovement_timer, update_battle:52):
## an ENIGMA cast arms tokens 6+rand(4) / timer $40; one Bot_A ver 4 ejects per
## 16f beat — the timer parks at 0 with tokens left, so exactly 4 Bots per
## cast (verbatim; see header). Hook is LIVE — fires when a bit-64 cast lands
## in Player.spell_history.
func _slime_spawn_update(_player: Player) -> void:
	# edge-sync ALWAYS (a cast during the freeze is LOST, like GM's
	# per-frame spell_cast_this_frame read)
	var hlen := Player.spell_history.size()
	var cast_this_frame := hlen > _spell_hist_len and _spell_hist_len >= 0 \
		and hlen > 0 and Player.spell_history[hlen - 1] == SPL_ENIGMA
	_spell_hist_len = hlen
	if stun_movement > 0:
		return
	if sub_state != SS.BATTLE:
		return                               # called from update_battle only
	if spawn_tokens > 0:
		if spawn_timer > 0:
			spawn_timer -= 1
			if (spawn_timer & 0xF) == 0:
				spawn_tokens -= 1
				_eject_bot()
	else:
		spawn_timer = 0
	if cast_this_frame:                      # g.spell_cast_this_frame == SPL_SPEL
		spawn_tokens = 6 + GmEngineRng.irandom(4)   # SlimeSpawn_update:28
		spawn_timer = SPAWN_DUR1


## GO_depth_init(other.depth + 1) on all he drops and throws: behind the whole of him. His
## skull is a child one z below the slime, so that is two z below.
func _behind_z() -> int:
	return z_index - 2


func _eject_bot() -> void:
	var mn := get_parent()
	if mn == null or not mn.has_method("_make_regular_enemy"):
		return
	var bx := (_cx() - 8) + GmEngineRng.irandom(2) * _sign_(GmEngineRng.irandom(1) == 1)   # SlimeSpawn_update:10
	var pal: String = str(GmEngineRng.choose(["ORG", "RED", "BLU", "PUR"]))   # :13
	var bot = mn._make_regular_enemy("Bot_A", 4, bx, yt + 4, {"pal": pal})
	if bot == null:
		return
	bot.z_index = _behind_z()                # :14
	bot.hspd = ((0x20 + GmEngineRng.irandom(16)) * _sign_(GmEngineRng.irandom(1) == 1)) & 255   # :15
	bot.vspd = (-(0x18 + GmEngineRng.irandom(16))) & 255   # :16
	bot.ogr = 1                              # OGR_JUMP
	bot.add_to_group("spawned")
	bot.add_to_group("goc")                  # GM GOC pool member (despawn_all)
	mn.add_child(bot)


# ------------------------------------------------------------------ ProjRain

## Ganon3_ProjRain_update — runs EVERY frame (Ganon3_update:631).
func _rain_update(player: Player) -> void:
	if rain_cooldown > 0:
		rain_cooldown -= 1
	if rain_timer > 0:
		rain_timer -= 1
	if _rain_flash > 0:
		_rain_flash -= 1
	var view := _view_box(player)
	var free: Array[int] = []
	for i in range(RAIN_MAX - 1, -1, -1):
		var r: Array = rain[i]
		if r[4] == 1:
			r[0] += r[2]
			r[1] += r[3]
			if Rect2(r[0] - 8, r[1] - 8, 16, 16).intersects(view):
				if cur_hp > 0:
					_rain_collide(i, player)
			else:
				r[4] = 0
		elif r[4] == 2:
			if r[5] > 0:
				r[5] -= 1
			if r[5] == 0:
				r[4] = 0
		if r[4] == 0:
			free.append(i)
	if rain_timer == 0 or _rain_flash > 1:   # :46-49 spawn + strobe gate
		return
	# sky strobe (:50-65): the room's own colour, so a flash still shows over it
	var mn := get_parent()
	if mn != null and "backdrop_color" in mn and not OptionsMenu.black_bgr:
		if not _sky_dirty:
			_sky_color = mn.backdrop_color
		var dur2 := 0x14
		@warning_ignore("integer_division")
		var dur3 := dur2 + (dur2 / 3)        # 26
		if rain_timer > RAIN_DUR1 - dur2:
			mn.backdrop_color = COLOR_RED4
			_sky_dirty = true
		elif rain_timer > RAIN_DUR1 - dur3:
			mn.backdrop_color = COLOR_ORG4
			_sky_dirty = true
		elif _sky_dirty:
			mn.backdrop_color = _sky_color
			_sky_dirty = false
	# spawn (:107-130): one per 16f into a random free slot
	if (GameObj.gcounter1 & 0xF) == 0 and cur_hp > 0 and not free.is_empty():
		var i: int = free[GmEngineRng.irandom(free.size() - 1)]   # ProjRain_update:69
		var r: Array = rain[i]
		r[4] = 1
		var off := (ground_y_gm - (0x0C << 3)) - (int(view.position.y) - 8)
		var dist := int(view.size.x) + 0x10
		var val := GmEngineRng.irandom(dist - 1)   # :75 (irandom(n<=0) -> 0)
		r[0] = mini(int(view.position.x) + off + val,
			int(view.position.x + view.size.x) + 4)
		r[1] = int(view.position.y) - 4 + maxi(0, val - (dist - off))
		r[2] = -(1 + GmEngineRng.irandom(1))   # dx -1|-2 (:80)
		r[3] = 1 + GmEngineRng.irandom(1)      # dy +1|+2 (:81)


## Ganon3_ProjRain_update_1a: shield block or 12 raw damage.
func _rain_collide(i: int, player: Player) -> void:
	if sub_state != SS.BATTLE or not SpinTrap.can_collide_this_frame(i):   # _1a:1-8
		return
	if player == null or Player.hp <= 0:
		return
	var r: Array = rain[i]
	if _circle_hits_rect(r[0], r[1], 2, player.shield_box()):   # :12-17 the shield first
		GameAudio.play("_HitShield", self)
	elif _circle_hits_rect(r[0], r[1], 2, player.body_box()):
		player.take_damage_from(_cx(), false, ATK, RAIN_DMG, self)   # alt 12 (_1a:27)
	else:
		return
	r[1] -= 0x02                             # rock pops up 2px (_1a:32)
	r[5] = RAIN_SPLASH                       # 14f splash
	r[4] = 2


## update_BossExplosion.gml:1-14: the 15-frame puff ends (state 0) and its
## dl_goc1 slot frees (GO_destroy_1a.gml:10-16).
func _tick_puffs() -> void:
	for i in range(_puffs.size() - 1, -1, -1):
		_puffs[i][2] -= 1
		if _puffs[i][2] <= 0:
			Projectile.release_slot(int(_puffs[i][3]), self)
			_puffs.remove_at(i)


# -------------------------------------------------------------------- draw

## True while the GM bar would draw (Boss_HPBar_udp runs only from
## Ganon3_update_battle:14 — i.e. only during BATTLE). Probe-visible.
func hp_bar_active() -> bool:
	return sub_state == SS.BATTLE


## Ganon3_draw.gml:96-99: _rotation = (3 >> (x > arena_x)) * 90 -> 270 at the left wall, 90
## at the right one, so the flat bottom of the slime lies on the wall. GM turns against the
## clock, Godot with it.
func wall_angle() -> float:
	return -deg_to_rad(90.0 if _cx() > arena_x else 270.0)


func _draw() -> void:
	if hp_bar_active():
		director.draw_hp_bar(self)           # the ONLY Ganon form with a bar
	if not can_draw_self:
		return
	# slime body (Ganon3_draw:64-108): pose row by tell/cling/counter
	var idx := 0
	if tell1 > 0:
		if tell1 >= TELL1_DUR - 4:
			idx = 1                          # squished horizontal
		elif tell1 >= TELL1_DUR - 8:
			idx = 0
		else:
			idx = 2                          # squished vertical
	elif not skull_cling:
		idx = 0
	else:
		idx = 0 if (GameObj.gcounter1 & 0x10) else 1
	var body: Texture2D = _tex.get("sl_%d_%d" % [sprites_idx, idx])
	if body == null:
		body = _tex.get("sl_0_0")
	var shine: Texture2D = _tex.get("sl_%d_3" % sprites_idx)
	# palette: PHASE2 pale BGR1 (bake) vs battle PUR (material)
	var rot := 0.0
	var shine_flip := 1
	if battle_state == BS.A4_JUMP_DELAY and sub_state == SS.BATTLE:
		rot = wall_angle()
		shine_flip = -1 if _cx() > arena_x else 1   # _XSCALE = sign_(rot != 90)
	if body != null:
		if sub_state == SS.PHASE2:
			material = null
			body = _slime_baked(body)
		else:
			material = _mat_pur
		pal_flash()
		draw_set_transform(Vector2(SLIME_W_, SLIME_H_ + draw_y), rot, Vector2.ONE)
		draw_texture(body, Vector2(-SLIME_W_, -SLIME_H_))
		if shine != null:
			draw_set_transform(Vector2(SLIME_W_, SLIME_H_ + draw_y), rot,
				Vector2(shine_flip, 1))
			draw_texture(Palette.recolored(shine.resource_path, [Color("#FCFCFC")]),
				Vector2(-SLIME_W_, -SLIME_H_))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	else:
		draw_rect(Rect2(0, 0, WW, HH), Color(0.45, 0.2, 0.5))


## Under-layer (Ganon3_draw:19-58): aura -> skull -> crystal, local coords.
func _draw_under(fx: G3UnderFx) -> void:
	var lx := skull_x - xl
	var ly := skull_y - yt
	if aura_can_draw:
		var at: Texture2D = _tex.get("aura")
		if at != null:
			fx.draw_texture(Palette.recolored(at.resource_path,
				Palette.flash_colors((GameObj.gcounter1 >> 1) & 3)), Vector2(lx - 12, ly - 12))
	if skull_can_draw:
		# preset (draw:36-42): 3 roaring/hp0/(stunned&free); else 1 cling/2 free
		var preset := 3 if (_roar_anim > 0 or cur_hp <= 0
			or (stun_timer > 0 and not skull_cling)) else (1 if skull_cling else 2)
		var mouth := _skull_tex("sk_Mouth2a" if preset == 1 else "sk_Mouth1a")
		var layer_y := 0 if preset == 1 else -1
		var mouth_y := 1 if preset != 3 else 2
		if mouth != null:
			fx.draw_texture(mouth, Vector2(lx - 12, (ly + mouth_y) - 12))
		for n in ["sk_Horns1a", "sk_Main1a", "sk_Nose1a", "sk_Eyes1a", "sk_Pupils2a"]:
			var t := _skull_tex(n)
			if t != null:
				fx.draw_texture(t, Vector2(lx - 12, (ly + layer_y) - 12))
	if crystal_can_draw:
		# the crystal RIDES the skull, ORG+seq strobe (draw:50-57)
		var ct := _mob_tex("crystal", ["ORG", "RED", "BLU", "PUR"][(GameObj.gcounter1 >> 1) & 3])
		if ct != null:
			fx.draw_texture(ct, Vector2(lx - 4, (ly - 5) - 8))


## The colours the hit (dg_PI_SEQ row 0) or his own spell (row 4) puts on him, else empty
## (Ganon3_draw.gml:5-15). The spell's timer runs with the red screen's.
func _flash_cols() -> Array:
	if stun_timer > 0:
		return Palette.flash_colors(Palette.flash_phase(stun_timer))
	if _rain_flash > 0:
		return Array(Player.palette_colors(20 + ((_rain_flash - 1) & 3), false)).slice(0, 4)
	return []


## The skull flashes with every hit, the slime not in attack 1 (:26-33, :88-99).
func pal_flash() -> void:
	var to := _flash_cols() if sub_state != SS.PHASE2 and attack_id != 1 else []
	var m: Material = Palette.wrbg_material(to) if not to.is_empty() else material
	RenderingServer.canvas_item_set_material(get_canvas_item(),
		m.get_rid() if m != null else RID())


func _skull_tex(n: String) -> Texture2D:
	var to := _flash_cols()
	var t: Texture2D = _tex.get(n)
	if to.is_empty() or t == null:
		return _mob_tex(n, "RED")
	return Palette.recolored(t.resource_path, to)


## Over-layer (Ganon3_draw:115-136): the rain + the death puffs.
func _draw_over(fx: G3OverFx) -> void:
	for i in RAIN_MAX:
		var r: Array = rain[i]
		if r[4] == 0:
			continue
		var t: Texture2D
		if r[5] > 0:
			t = _mob_tex("dis2" if (r[5] & 8) else "dis1", "RED")
		else:
			t = _mob_tex("rock", "RED")
		if t == null:
			continue
		# counter-driven mirror flicker (draw:132-134); sign_(0) = -1
		var v := (GameObj.gcounter1 + (i << 1)) >> 1
		v = (v & 3) ^ 3
		var sx := 1 if (v & 1) else -1
		var sy := 1 if (v & 2) else -1
		fx.draw_set_transform(Vector2(r[0] - xl, r[1] - yt), 0.0, Vector2(sx, sy))
		fx.draw_texture(t, Vector2(-(t.get_width() >> 1), -(t.get_height() >> 1)))
	fx.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	for p in _puffs:
		# DRAW_YOFF 1 (Projectile_init.gml:7)
		Projectile.draw_puff(fx, _mob_tex("ex_a" if (p[2] & 8) else "ex_b", "ORG"),
			Vector2(p[0] - xl, p[1] - yt + 1))


## PHASE2 pale-slime bake through the scene's PI_BGR1 material (the ganon2
## Form3 convention — one CanvasItem, one material).
static var _slime_bake_cache := {}

func _slime_baked(tex: Texture2D) -> Texture2D:
	if _mat_bgr1 == null or not (_mat_bgr1 is ShaderMaterial):
		return tex
	var key := tex.resource_path
	if _slime_bake_cache.has(key):
		return _slime_bake_cache[key]
	var from_arr: PackedColorArray = (_mat_bgr1 as ShaderMaterial).get_shader_parameter("c_from")
	var to_arr: PackedColorArray = (_mat_bgr1 as ShaderMaterial).get_shader_parameter("c_to")
	if from_arr == null or to_arr == null:
		return tex
	var img := tex.get_image()
	img.convert(Image.FORMAT_RGBA8)
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.a == 0.0:
				continue
			for i in mini(from_arr.size(), to_arr.size()):
				if c.is_equal_approx(from_arr[i]):
					var to := to_arr[i]
					to.a = c.a
					img.set_pixel(x, y, to)
					break
	var out := ImageTexture.create_from_image(img)
	_slime_bake_cache[key] = out
	return out

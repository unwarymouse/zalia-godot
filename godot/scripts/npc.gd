class_name NPC
extends GameObj
## Town NPC. Townsfolk (NPC_0/1/3) wander and greet. Door NPCs stand at their
## house and are entered by pressing UP:
##   NPC_4 = SERVICE house  -> heal life / restore magic / record (save) in place
##   NPC_5 = INTERIOR door   -> the co-located door exit takes you to the interior
##            (e.g. the wizard's daughter's door to her father) -- handled by
##            Main._check_exits, so this NPC must NOT intercept the press.
## Talk (ATTACK button) shows the greeting; Main routes the button (NPC_update_2).
## Sprites come from the spawn's named character (Zoey/Jill/Barb/...); palettes
## come from the spawn's authored _PI else the object's data default — the GM
## create ladder (see OBJ_PAL_DEFAULT below), never from the sprite name.

const WW := 16
const HH := 32

# Named character -> sprite letter. VERIFIED EXACT against NPC_data_init.gml
# (ZALiA-src, whole file; residue R2 2026-07-10): Jill=B "Lady thin", Zoey=A
# "Lady thin w/ pot on head", Jack=C "Man fat", Barb=D "Woman old", Bill=E
# "Man thin", Joey=F "Child", Mary=G "Lady fat", Finn=H "Riverman, Knight 1"
# (single-frame H1/H1), Tony=I "Knight 2" (single-frame), Adam=J "Spell Giver"
# (the town WISE-MAN -- NOT spr_Wizard, that's the enemy mage/Carock). Unknown
# names fall back to a stable hash so every character stays consistent.
const CHAR_SPRITE := {
	"Zoey": "A", "Jill": "B", "Jack": "C", "Barb": "D", "Bill": "E",
	"Joey": "F", "Mary": "G", "Finn": "H", "Tony": "I", "Adam": "J",
}
# NPC_data_init rows whose art is NOT a spr_NPC_<letter> pair (residue R2):
# Cole = spr_Riverman_FDS both frames ("Riverman(FDS)"); the enemy-look
# townsfolk Ache = spr_Ache1/spr_Ache2 ("Wings open") and Bot = spr_Bot_Norm/
# spr_Bot_Squish. Quest-1 spawns: Cole TownA_085 (Riverman 09_01_), Ache
# _TownA_49 (Nabooru 09_04_), Bot _TownA_46 (Saria 09_05_). The other variety
# rows (Moblin/Goriya/Geru/Stalfos/Daira/Zant...) are TownB-only (OUT of
# scope) and keep the hash fallback. Draw anchor: every NPC_x carries
# placement sprite 533 = spr_Placement_16x32, origin (8,16)
# (GameObjectData_Create:685/706/724) -- GM draws swapped art at
# (spawn_xl + 8 - ox, spawn_yt + 16 - oy), which is (0,0) for the standard
# 16x32 sheets and (0,+8) for the 16x16 Ache/Bot art (SpriteMeta origins).
const CHAR_DIRECT := {   # full literal paths so extract_sprites.py's scanner pulls the art
	# HALLOWEEN townsfolk costumes (Spawner_NPC_update.gml:59-140: the 25%
	# _use_costume swap picks _Castlevania02_NPC0<VER> or _Enemy0<VER>)
	"Castlevania2NPC01": ["res://assets/enemies/spr_Castlevania2NPC01_1_0.png",
		"res://assets/enemies/spr_Castlevania2NPC01_2_0.png"],
	"Castlevania2NPC02": ["res://assets/enemies/spr_Castlevania2NPC02_1_0.png",
		"res://assets/enemies/spr_Castlevania2NPC02_2_0.png"],
	"Castlevania2NPC03": ["res://assets/enemies/spr_Castlevania2NPC03_1_0.png",
		"res://assets/enemies/spr_Castlevania2NPC03_2_0.png"],
	"Castlevania2NPC04": ["res://assets/enemies/spr_Castlevania2NPC04_1_0.png",
		"res://assets/enemies/spr_Castlevania2NPC04_2_0.png"],
	"Castlevania2Enemy01": ["res://assets/enemies/spr_Castlevania2Enemy01_1_0.png",
		"res://assets/enemies/spr_Castlevania2Enemy01_2_0.png"],
	"Castlevania2Enemy02": ["res://assets/enemies/spr_Castlevania2Enemy02_1_0.png",
		"res://assets/enemies/spr_Castlevania2Enemy02_2_0.png"],
	"Castlevania2Enemy03": ["res://assets/enemies/spr_Castlevania2Enemy03_1_0.png",
		"res://assets/enemies/spr_Castlevania2Enemy03_2_0.png"],
	"Castlevania2Enemy04": ["res://assets/enemies/spr_Castlevania2Enemy04_1_0.png",
		"res://assets/enemies/spr_Castlevania2Enemy04_2_0.png"],
	"Cole": ["res://assets/enemies/spr_Riverman_FDS_0.png",
		"res://assets/enemies/spr_Riverman_FDS_0.png"],
	"Ache": ["res://assets/enemies/spr_Ache1_0.png",
		"res://assets/enemies/spr_Ache2_0.png"],
	"Bot": ["res://assets/enemies/spr_Bot_Norm_0.png",
		"res://assets/enemies/spr_Bot_Squish_0.png"],
	# TownB monster-townsfolk rows (CUCCO_TOWNB_PLAN X2) — dg_NPC_SPR pairs
	# verbatim from NPC_data_init.gml:102-218 (frame ORDER per the grid cols,
	# e.g. Geru = 166/165 = 1B then 1A, Daira = 419/418 = 1b then 1a):
	"Moblin": ["res://assets/enemies/spr_NPC_Moblin_3a_0.png",
		"res://assets/enemies/spr_NPC_Moblin_3b_0.png"],
	"Goriya": ["res://assets/enemies/spr_Goriya_A1_0.png",
		"res://assets/enemies/spr_NPC_Goriya_1b_0.png"],
	"Geru": ["res://assets/enemies/spr_Geru_1B_0.png",
		"res://assets/enemies/spr_Geru_1A_0.png"],
	"Stalfos": ["res://assets/enemies/spr_Stalfos_NPC_1a_1_0.png",
		"res://assets/enemies/spr_Stalfos_NPC_1b_1_0.png"],
	"Daira": ["res://assets/enemies/spr_NPC_Daira_1b_0.png",
		"res://assets/enemies/spr_NPC_Daira_1a_0.png"],
	"Zant": ["res://assets/enemies/spr_Fairy_Monster_1a_0.png",
		"res://assets/enemies/spr_Fairy_Monster_2a_0.png"],
	"Octorok": ["res://assets/enemies/spr_Octorok_Idle_0.png",
		"res://assets/enemies/spr_Octorok_Mouth_0.png"],
	"Aneru": ["res://assets/enemies/spr_Aneru1_0.png",
		"res://assets/enemies/spr_Aneru2_0.png"],
	"Girubokku": ["res://assets/enemies/spr_Girubokku2_0.png",
		"res://assets/enemies/spr_Girubokku1_0.png"],
	"Moa": ["res://assets/enemies/spr_Moa_3a_0.png",
		"res://assets/enemies/spr_Moa_3a_0.png"],
	"Acheman": ["res://assets/enemies/spr_Acheman1_0.png",
		"res://assets/enemies/spr_Acheman1_0.png"],
}
# --- GM palette model (L4.1) --------------------------------------------------
# Precedence inside GameObject_create.gml: :39 GameObject_create_3a -> :128
# scr_init2 -> :136 explicit create-arg. create_3a:11-15 applies the spawn
# row's authored _pal_idx (rm_data_init "_PI.." extras, parsed by
# data_spawn.gml:24-35 and stored by data_spawn_3a.gml:30-33) and EXITS;
# :16-19 else applies the object default data_go_prop2 installed in
# dm_go_prop (data_go_prop2.gml:73-76). The sprite NAME never selects a
# palette anywhere in the GML (NPC_get_init_sprite reads only the spawn's
# _Sprite_Datakey), so the old CHAR_PAL letter-guess + hash fallback are
# RETIRED. init2-level palette writes run AFTER create_3a and win: NPC_6
# forces PI_MOB_PUR and gives the room PAL_NPC_PUR4 (NPC_init2:215-218).
# Per-object/version defaults, verbatim from GameObjectData_Create.gml
# (PIa=MOB_ORG PIb=MOB_RED PIc=MOB_BLU PId=MOB_PUR, :69-72):
const OBJ_PAL_DEFAULT := {
	"NPC_0": {1: "ORG", 2: "ORG", 3: "ORG", 4: "ORG", 5: "RED", 6: "ORG"},  # :677-682
	"NPC_1": {1: "RED"},                                                    # :687
	"NPC_2": {1: "RED"},                                                    # :691
	"NPC_3": {1: "RED", 2: "RED", 3: "RED", 4: "RED"},                      # :695-698
	"NPC_4": {1: "RED", 2: "ORG", 3: "BLU"},                                # :702-704
	"NPC_5": {1: "RED"},                                                    # :708
	"NPC_6": {1: "PUR", 2: "PUR"},                                          # :712-713
	"NPC_7": {1: "ORG", 2: "ORG"},                                          # :717-718
	"NPC_8": {1: "ORG"},                                                    # :722
	"NPC_9": {1: "RED", 2: "PUR", 3: "RED", 4: "PUR", 5: "PUR", 6: "RED",
		7: "RED", 8: "RED", 9: "RED", 10: "BLU", 11: "PUR", 12: "PUR",
		13: "PUR", 14: "PUR", 15: "PUR"},                                   # :726-740
	"NPC_A": {1: "ORG"},                                                    # :744
	"NPC_B": {1: "RED", 2: "RED", 3: "RED"},                                # :748-750
	"NPC_C": {1: "ORG", 2: "ORG", 3: "ORG"},                                # :754-756
	"NPC_D": {1: "RED", 2: "RED"},                                          # :760-761
}
const LETTERS := ["A", "B", "C", "D", "E", "F", "G", "H", "I", "J"]
const MOB_PALS := ["ORG", "RED", "BLU", "PUR"]

# "-P" is a literal cost token (P = the P-Bag points currency), NOT a control
# code. GM glues the price in front of it: the game host (NPC_B) prepends COST to
# page A (update_Dialogue:207-211); the map shop (NPC_D) inserts Product1_cost at
# the "-P" position (NPC_D_update:52-56). Both read "<cost>-P". Per-VER costs:
const GAME_COST := {1: 60, 2: 0, 3: 80}          # NPC_B COST (NPC_B_init:98,112,122)
const SHOP_COST := {1: 5000, 2: 2000}            # NPC_D Product1_COST (NPC_D_init2:15,23)


## NPC_D Product1_COST with the item-rando override (NPC_D_init2:14-27):
## ver 1 sells MAP2 (`_Map2_Cost`, default 5000), ver 2 MAP1 (`_Map1_Cost`,
## 2000); the override only reads under `_Randomize_Item_Locations`.
static func shop_cost(ver_: int) -> int:
	var base := int(SHOP_COST.get(ver_, 10))
	if SaveGame.setting("_Randomize_Item_Locations"):
		return int(RandoData.rd("_Map2_Cost" if ver_ == 1 else "_Map1_Cost", base))
	return base

var counter := 0
var talk_blocked := false   # Cutscene_ShadowBoss_1 keeper lockout (sub_state 1)
var facing := 1
var walk_timer := 0
var walking := false
var ver := 1

# Wandering townsfolk (NPC_2 spawned, NPC_3 placed) are ONE-WAY CROSSERS, not
# pacers: NPC_3_update re-asserts a frozen spawn direction every frame and never
# turns around; they walk the whole street and despawn 352px past the original
# view (in_despawn_dist) -- or off the room edge for a _PRIO-tagged spawn. Speed
# is per-VER: hspd 16/12/8/12 (VER 1-4) = 1.0/0.75/0.5/0.75 px/f.
var is_crosser := false
var cross_spd := 8          # per-VER hspd byte (16/12/8/12)
var hspd_dir_spawn := 1     # frozen walk direction (GM hspd_dir_spawn)
var is_prio := false        # _PRIO spawn -> despawn off the room edge, not view
var _talking := false       # this NPC owns the open box (NPC_update_1 freeze)
var talk_text := ""
var talk_pages: Array = []   # [page A text] — one dialogue per open (update_Dialogue.gml:128-129)
var talk_skips: Array = []   # [page A GM _Skip_Type] (CLOSE/TOEND/NONE)
var _tex_a: Texture2D
var _tex_b: Texture2D
# GM draw anchor for swapped-in art: (spawn_xl + 8 - ox, spawn_yt + 16 - oy)
# from the spr_Placement_16x32 origin (8,16). Zero for the standard 16x32
# townsfolk sheets; (0, +8) for the 16x16 Ache/Bot art (CHAR_DIRECT).
var _draw_off := Vector2.ZERO
var sprite_key := ""             # sprite_datakey
var _bot_ball: Texture2D
var _bot_eyes: Array = []
var _wings: Array = []

static var _dialogue := {}
static var _door_tex: Texture2D

# Scene-class authored pal ("BGR2"/"BGR3"/"BGR4" — the town signs + the
# spell-sequence tablets): the NPC draws through the room palette COLUMN, not
# a mob swap (NPC_draw.gml:39-41 composites the sign pole/board with `palidx`;
# zelda.gd's PI_BGR3 scene material is the port precedent). make() only marks
# it; main.gd threads the per-room meta material right after make(). The
# dark-room re-apply (main.gd keys on _mob_idx != "") leaves it alone.
var scene_pal := ""

var is_wizard := false
var is_master := false       # NPC_6: down/up-thrust skill knight (ver1 down / ver2 up)
var pages := {}              # the full dialogue entry (A/B/C/D...) for ver picks
## The offering NPCs' own update (NPC_B game host / NPC_D map merchant:
## yes/no offer, price, unlock, minigame) -- npc_merchant.gd. null otherwise.
var merchant: NpcMerchant = null
# GM object_index for the update_Dialogue_1a page-ver ladder (NPC_5/8/9 read it).
var obj_name := ""
# GM NPC_activate_dialogue.gml:23 talked_to_count++ -- a per-INSTANCE counter (resets
# when the NPC re-spawns on scene reload, like GM); the NPC_9 v4/v5/vF "kept talking
# to me" pages read it (update_Dialogue_1a.gml:186/192/254-257).
var talked_to_count := 0
# QP5: the Saria-bridge cutscene this NPC drives while in the bridge room (see
# _tick_bridge_cutscene). Only one NPC in the room owns it (the "saria_bridge" group).
var _bridge_cs = null

# --- NPC_catch_item / NPC_update_3: the item hand-off ceremony (residue R2).
# At init GM's Bagu (NPC_9 v1) / Talo (NPC_9 v$C) / fairy-friend (NPC_8 v1)
# absorb the co-located live Item (NPC_init2:106-113 + NPC_catch_item.gml:
# state=0, identity remembered); right after their box closes the item spawns
# back into the world (NPC_update_3.gml: vspd=1 + dk_ItemDrop), at the PC for
# NPC_9 (NPC_9_update:12-17) / at the NPC for NPC_8, gated on f.items&ITM_FRY1
# (NPC_8_update:6-9). Rooms: TownA_074 Bagu+ItmC1 (NOTE), TownA_118 Talo+ItmAA
# (BOOK), TownA_089 fairy+ItmB0 (heart piece).
var _catch_role := false
var _catch_done := false          # first in-tree tick latch
var _caught_obj := ""             # Item_OBJ ("" = Item_SPAWN_DATAKEY undefined)
var _caught_ver := 1              # Item_VER (NPC_catch_item.gml:3 default 1, :13)
var _caught_scene := ""           # consumed-key carried to the re-spawn
var _caught_id := ""              # Item_ITEM_ID (NPC_catch_item.gml:14): the shuffled item's own id
var _caught_i := -1
# Talo page state, derived at catch time exactly like NPC_init2:153-165:
# 0 = quest unarmed (page A) / 1 = item in hand ("Take this item", page B) /
# 2 = nothing left (item consumed, page C). Re-derived every room entry.
var _talo_state := 0

# GM NPC_init2:27-50: NPC_0 ver1 (_INVIS) + ver2 (_SIGN, the town-sign read
# anchor) and NPC_C (the spell-sequence trigger) carry sprite 533 =
# spr_Placement_16x32 — an editor placement box that never draws. They are pure
# talk/trigger anchors (the t7 "orange man" at the Mido sign / King's Tomb).
var is_invisible := false
# NPC_0 ver2 IS drawn: NPC_draw's sign branch composites spr_Pole01Segment
# rows up from the ground + spr_SignBoard01 on top (the town sign).
var is_sign := false
static var _pole_tex: Texture2D
static var _board_tex: Texture2D
# NPC_8 ver1 = a FAIRY (_FAIRY: sprite from dl_Fairy_SPRITES): floats at its
# authored mid-air spot (the heart-house restore fairy), never snaps or falls.
var is_fairy := false
# NPC_0 ver3 despawns after one read (NPC_0_update:10-13 `state = 0`).
var is_oneshot := false
# NPC_C (non-ver3) plugs the 2x2 secret hole under its feet with SOLID cells
# until its spell-sequence completes (NPC_init2:229-241; tile_change_1a with
# tile arg -1 = solid-only, no art change). ver1/2 completion clears the plug;
# ver3 has no plug (it reveals the co-located Kakusu011 instead).
var covers_hole := false
# NPC_C is the spell-sequence tablet (obj 148). Cast the room's generated
# sequence and the tablet completes: ver1 (WestA_036, King's Tomb, 0C_00_) /
# ver2 (EastA_075, PENDANT Tomb, 0C_01_) break the 2x2 tile-cover; ver3
# (EastA_087, Kasuto Cemetery, 0C_02_) pokes the co-located Kakusu011 out of
# hiding. GM: NPC_init2 `_SPLSQ` branch + NPC_C_update.
var is_spell_seq := false
# sub_state ladder (NPC_init2:191-196): SEQ=1 listening, CMPL1=2 waiting out the
# spell-flash, CMPL2=3, CMPL3=4 clears the plug, DONE=5.
const SEQ_STATE_SEQ := 1
const SEQ_STATE_CMPL1 := 2
const SEQ_STATE_CMPL2 := 3
const SEQ_STATE_CMPL3 := 4
const SEQ_STATE_DONE := 5
var seq_sub := 0
var seq_bits: Array = []          # SPELL_SEQ (the required spell bits for this tablet)
var seq_baseline := 0             # SpellHist_COUNT1: history length captured at spawn
var seq_timer := 0                # NPC timer (flash wait before CMPL1)
var tablet_idx := 0               # 0/1/2 -> the generated sequence + seed
var block_xl := 0                 # Block_XL = xl (NPC_init2:229)
var block_yt := 0                 # Block_YT = yt + hh (NPC_init2:230)
# room/spawn identity for the completion latch (SaveGame.mark_spell_seq_done):
# NPC.make already receives scene_name + spawn_i, so we store them (main.gd needn't
# be touched).
var scene_key := ""
var spawn_i := -1
# NPC_5 quest gate: the spawn's _Quest_ID (quest_is_complete is an f.items
# bit-switch — e.g. _Mido_Spell needs the flower, bit 524288).
var quest_id := ""
# NPC_5's co-located Exit row (found by rect overlap at spawn, NPC_init2:202) —
# a SHARED dict from spawn_db, only read here (_toggle_exit).
var door_exit: Dictionary = {}
# NPC_7 wizard: the spell BIT this spawn teaches (_Spell_Bit / _Spell_ID extra).
var spell_id := 0
# NPC_7_udp cast pose: while CastSpellSprite_timer ($40 on teach) runs, the
# wizard shows spr_NPC_J3 raised-arms at drawY-4 (Zant's variant is TownB-only).
var cast_timer := 0
var udp_seen := false       # can_draw_self: off at every step (g_Step_A2.gml:7), on in udp
var udp_pose: Array = []    # what _pose gave when update_EF11 ran
var keeper_on := false      # NPC_A_update.gml: sub_state 1, set by the cutscene
const LESSON_FLASH := 64           # update_Dialogue.gml:469 _DURATION1
var use_cucco_dlg := 0             # NPC_7_update.gml:30-60
var _lesson_ver := "A"             # dialogue_ver
static var _cast_tex: Texture2D

# door NPCs
var is_service := false     # NPC_4: heal / magic / save in place
var is_interior := false    # NPC_5: door to an interior scene (Main handles it)
var is_door := false        # either of the above: stands at the door, no wander
var house_effect := ""      # "life" | "magic" | "save"  (service houses)
var greet_text := ""        # page A (spoken on talk)
var enter_text := ""        # page B (spoken on service)
var home_x := 0             # the door position; door NPCs stay here
var door_open := 0          # frames left showing the doorway open

# Door-service CEREMONY (NPC_4_update): driven by the GM `counter` phase axis
# exactly, so every boundary matches. counter: 0 idle-pace, -1 approach, 1 close,
# 16 open1, 32 open2, 33-63 step-in+rise, 64 served (open flag), 112/126 close,
# 128 inside, 129/130/144/160/176 come-out, back to 0. NPC_4 boots at 0 (paces
# outside); NPC_5 boots at 128 (starts inside, emerges when Link is near).
const DOOR_W := 16
const DOOR_H := 32
const GREET_FRAMES := 6     # timer_a1 seed on talk (NPC_activate_dialogue:13-15)
var door_counter := 0       # GM `counter`: the ceremony phase
var timer_a1 := 0           # GM `timer_a1`: greet delay / inside dwell / idle pause
var door_xc := 0            # the doorway centre x (pinned at spawn, DOOR_XC)
var ground_y := 0           # feet floor line (captured on first ground contact)
var door_state := 0        # 0 closed / 1 open1 (half) / 2 open2 (full)
var entry_open := false     # pc_can_enter: the served/enterable window (counter 64->126)
var _pc_hidden := false     # this NPC set pc.in_restore_house (serve box up, Link undrawn)
const PACE := 8             # ceremony walk speed (0.5 px/f, hspd_PACE)

# --- TownDoor1 leaf art (g_create_sprites.gml:552-611 stitch + NPC_draw_door)
# _leaf_img = the base W/R/B-keyed 16x32 stitch (static, shared);
# _leaf_tex  = this house's leaf baked through its DOOR_PI layer palette;
# _span_color = get_pal_color(pal_rm_curr, DOOR_PI, "B") — the house's own
# dark interior tone (near-black is the pre-slice fallback only).
static var _leaf_img: Image
var _leaf_tex: Texture2D
var _span_color := Color(0.03, 0.03, 0.03)
var _door_art_ready := false

# R6b hints: the spawn's authored _Dialogue datakey + the live hint number
# (NPC_init2:314-330; 0 = no hint or already found — NPC_udp_2 clears it).
var dialogue_dk := ""
var hint_num := 0


static func make(obj_name: String, scene_name: String, spawn_i: int, dlg_key: String = "", sprite_name: String = "", spawn_ver: int = 1, spawn_pal: String = "") -> NPC:
	var n := NPC.new()
	n.ver = spawn_ver
	n.obj_name = obj_name                 # for the update_Dialogue_1a page-ver ladder
	n.is_wizard = obj_name == "NPC_7"     # spell-giving wizard
	n.is_master = obj_name == "NPC_6"     # down/up-thrust skill knight
	n.is_service = obj_name == "NPC_4"    # heal / magic / save house
	n.is_interior = obj_name == "NPC_5"   # door leading to an interior scene
	n.is_door = n.is_service or n.is_interior
	n.body_hb_idx = int(CombatData.obj(obj_name, spawn_ver).get("body_hb", 0))   # who can be talked to
	n.is_crosser = obj_name == "NPC_2" or obj_name == "NPC_3"  # one-way street walker
	n.is_invisible = (obj_name == "NPC_0" and spawn_ver == 1) or obj_name == "NPC_C"
	# NPC_0 ver2 is the town SIGN: NPC_draw's sign branch overrides the
	# placement-box sprite with the pole+board composite
	n.is_sign = obj_name == "NPC_0" and spawn_ver == 2
	if n.is_sign and _pole_tex == null:
		_pole_tex = load("res://assets/enemies/spr_Pole01Segment_0.png")
		_board_tex = load("res://assets/enemies/spr_SignBoard01_0.png")
	n.is_fairy = obj_name == "NPC_8" and spawn_ver == 1
	n.is_oneshot = obj_name == "NPC_0" and spawn_ver == 3
	n.covers_hole = obj_name == "NPC_C" and spawn_ver != 3
	# NPC_C spell-sequence tablet (obj 148). dlg key 0C_00_/01_/02_ -> tablet 0/1/2
	# (== ver-1 (via dm_dialogue Datakey1..3, init_data_dialogue:2744-2764)).
	n.is_spell_seq = obj_name == "NPC_C"
	n.scene_key = scene_name
	n.spawn_i = spawn_i
	# R6b: the AUTHORED dialogue dk is the hint identity (NPC_init2:324 —
	# pre-Halloween-remap; the overlay's _Rando_Hint rows key on it)
	n.dialogue_dk = dlg_key
	n.hint_num = RandoData.hint_num_for(dlg_key)
	# HALLOWEEN dialogue swap (the _Halloween indirection map; no-op off-season)
	dlg_key = Halloween.remap_dlg(dlg_key)
	n.tablet_idx = {"0C_00_": 0, "0C_01_": 1, "0C_02_": 2}.get(dlg_key, spawn_ver - 1)
	# sprite + palette from the named character (deterministic, not random). The
	# wizard (NPC_7) carries sprite "Adam" -> J, the wise-man; no special-casing.
	n.sprite_key = sprite_name
	if CHAR_DIRECT.has(sprite_name):
		# non-letter art rows (NPC_data_init): Riverman FDS / Ache / Bot
		var pair: Array = CHAR_DIRECT[sprite_name]
		n._tex_a = _load_named(str(pair[0]))
		n._tex_b = _load_named(str(pair[1]))
		if n._tex_b == null:
			n._tex_b = n._tex_a
		# GM draws the swapped sprite at (x - ox, y - oy) with the instance at
		# the placement origin (spawn + (8,16)): net offset (8 - ox, 16 - oy).
		var mi = SpriteMeta.info(str(pair[0]).get_file().trim_suffix("_0.png"))
		n._draw_off = Vector2(8.0 - float(mi[2]), 16.0 - float(mi[3]))
	else:
		var letter: String = CHAR_SPRITE.get(sprite_name, LETTERS[absi(sprite_name.hash() + obj_name.hash()) % LETTERS.size()])
		n._tex_a = _load_tex(letter, 1)
		n._tex_b = _load_tex(letter, 2)
		if n._tex_b == null:
			n._tex_b = n._tex_a   # single-frame characters (H/I) don't walk-cycle
	# GM Spawner_NPC_update:12-19 counts EVERY live NPC instance (`with (NPC)`
	# = NPC_0..NPC_D, meta/objects.json parent chains) against LIMIT 8
	# (Spawner_NPC_init2:5) -- door ladies, wizards, signs and tablets all
	# occupy street-population slots. Membership activates on enter-tree.
	n.add_to_group("townsfolk")
	# NPC_catch_item roles (NPC_init2:106-113): Bagu / Talo / fairy-friend
	n._catch_role = (obj_name == "NPC_9" and (spawn_ver == 1 or spawn_ver == 12)) \
		or (obj_name == "NPC_8" and spawn_ver == 1)
	if n.is_fairy:
		# _FAIRY sprite comes from dl_Fairy_SPRITES, not the townsfolk sheet
		n._tex_a = load("res://assets/items/spr_FairyA_0.png")
		n._tex_b = load("res://assets/items/spr_FairyB_0.png")
		if n._tex_b == null:
			n._tex_b = n._tex_a
	# NPC_init2:53-55: NPC_9 ver3 (_MOBLN = is_ver(id,145,3), :24-25) wears the
	# forced Moblin sprite 415 = spr_NPC_Moblin_1a_1 (sprites_order.txt) instead
	# of the villager sheet. It is a 16x32 sheet with the placement origin (8,16)
	# so it draws at (0,0) like the letter sheets (no CHAR_DIRECT offset). One
	# quest-1 spawn: TownA_075 (room _EastA_6B, East_A.gml:1754); palette stays
	# the authored PUR (mob PUR2 == the port mob set) applied below.
	if obj_name == "NPC_9" and spawn_ver == 3:
		n._tex_a = _load_named("res://assets/enemies/spr_NPC_Moblin_1a_1_0.png")
		n._tex_b = n._tex_a                          # single-frame sheet (sprite 415)
		n._draw_off = Vector2.ZERO
	if sprite_name == "Bot":
		n._bot_ball = _load_named("res://assets/enemies/spr_Bot_Ball_0.png")
		n._bot_eyes = [_load_named("res://assets/enemies/spr_Bot_Eyes_1a_0.png"),
			_load_named("res://assets/enemies/spr_Bot_Eyes_1b_0.png")]
	elif sprite_name == "Zant":
		n._cast_tex = _load_named("res://assets/enemies/spr_Fairy_Monster_2b_0.png")
		n._wings = [_load_named("res://assets/enemies/spr_Wing_1a_1_0.png"),
			_load_named("res://assets/enemies/spr_Wing_1b_1_0.png")]
	n.apply_gm_palette(spawn_pal, dlg_key)
	if obj_name == "NPC_A" and spawn_ver == 1:
		# Triforce Keeper, _PalcG_36 (W8 patch C): spr_Triforce_Keeper_1a/1b;
		# palette = the object default PI_MOB_ORG via apply_gm_palette
		# (GameObjectData_Create.gml:744 — its spawn authors no _PI);
		# 16x16 art under the spr_Placement_16x32 origin -> CHAR_DIRECT math.
		n._tex_a = load("res://assets/enemies/spr_Triforce_Keeper_1a_0.png")
		n._tex_b = load("res://assets/enemies/spr_Triforce_Keeper_1b_0.png")
		if n._tex_b == null:
			n._tex_b = n._tex_a
		var tki = SpriteMeta.info("spr_Triforce_Keeper_1a")
		n._draw_off = Vector2(8.0 - float(tki[2]), 16.0 - float(tki[3]))
	# dialogue
	if _dialogue.is_empty():
		var f := ModFiles.open("res://data/dialogue.json")
		if f != null:
			_dialogue = JSON.parse_string(f.get_as_text())
	var pick: Dictionary = {}
	if not _dialogue.is_empty():
		if dlg_key != "" and _dialogue.has(dlg_key):
			pick = _dialogue[dlg_key]
	n.pages = pick
	var page_keys := pick.keys()
	page_keys.sort()
	var parts: Array[String] = []
	for pg in page_keys:
		if str(pg).length() == 1:            # skip "<page>_skip" metadata keys
			parts.append(str(pick[pg]))
	# GM shows exactly ONE context-selected page per open (update_Dialogue_1a),
	# never A->B->C. Page A is the default first-talk context; the alternate pages
	# (win/lose/come-back, already-have) are re-open states the port doesn't page
	# through -- paginating them all is what surfaced the game host's win/lose
	# pages and the bare "-P" offer together (the t6 dialogue bug).
	var page_a := str(parts[0]) if parts.size() > 0 else ""     # the window has GM's dialogue_DEF
	if obj_name == "NPC_B":
		page_a = _insert_cost(page_a, int(GAME_COST.get(spawn_ver, 0)))
	elif obj_name == "NPC_D":
		page_a = _insert_cost(page_a, shop_cost(spawn_ver))
	n.greet_text = page_a
	n.enter_text = str(parts[parts.size() - 1]) if parts.size() > 0 else page_a
	n.talk_text = page_a
	n.talk_pages = [page_a]                        # one context page per open
	n.talk_skips = [str(pick.get("A_skip", "CLOSE"))]
	if n.is_service:
		# talk shows only the greeting page; the effect text plays on entry
		n.talk_text = n.greet_text
		n.talk_pages = [n.greet_text]
		# GM ver -> service TYPE (DialogueWindow_Create:45-53): NPC_4 ver1=HEART
		# (life), ver2=MAGIC, ver3=SAVER (save). Replaces the dialogue-keyword guess
		# that misfired on magic houses whose text didn't contain "MAGIC".
		n.house_effect = {1: "life", 2: "magic", 3: "save"}.get(spawn_ver, "life")
	if obj_name == "NPC_B" or obj_name == "NPC_D":
		n.merchant = NpcMerchant.new(n)   # NPC_B_init / NPC_D_init2 state
	return n


# The two authored `_Palette` shade-swap spawns (data_spawn "_Palette"+PAL_NPC_*
# -> GameObject_create:140-144 overwrites that palidx's colors, room-wide in GM;
# port models the observable per-NPC). The extractor emits the 48-char value as a
# null extra at its slot (Bill [_PIBLU,null,..] / Barb [_PIPUR,null,..]) so key by
# the exact GML spawn identity obj|ver|dlg:
#   East_A.gml:569 Bill = NPC_9 v10 DK090A -> PAL_NPC_BLU1
#   West_A.gml:722 Barb = NPC_1 v1  DK010C -> PAL_NPC_PUR1
const AUTHORED_NPC_PAL := {
	"NPC_9|10|09_0A_": "BLU1",
	"NPC_1|1|01_0C_": "PUR1",
}


## GM palette resolution at create (L4.1). Precedence with citations at
## OBJ_PAL_DEFAULT: NPC_6's init2 PUR override > authored spawn _PI
## (GameObject_create_3a.gml:11-15, exits before the default) > the object's
## data_go_prop2 default (:16-19). Scene-class pals (BGR2/3/4) only mark
## `scene_pal` — main.gd threads the per-room meta material after make().
## The mob set follows the room family like GameObj.set_combat does
## (dungeon_scene -> the dungeon mob colors; towns are field). C1.1: NPC_6 +
## the two authored `_Palette` rows carry a PAL_NPC_* SHADE variant on top of
## the class (Palette.npc_variant_material; set material directly so the class
## letter/mob-set is not what draws).
func apply_gm_palette(spawn_pal: String, dlg_key: String = "") -> void:
	if obj_name == "NPC_6":
		# NPC_init2:215-218 GO_init_palidx(PI_MOB_PUR) runs AFTER create_3a's
		# spawn pal (create:39 vs :128) then swaps in PAL_NPC_PUR4 (:218) — the
		# master is the purple SHADE variant no matter what the row authors.
		Palette.change_room_mob("PUR", Palette.NPC_PAL_VARIANTS["PUR4"])
		material = Palette.npc_variant_material("PUR4")
		return
	# Authored `_Palette` shade swap (Bill BLU1 / Barb PUR1): overwrites the `_PI`
	# class colors (GameObject_create:140-144 runs after create_3a + init2).
	var av: String = AUTHORED_NPC_PAL.get("%s|%d|%s" % [obj_name, ver, dlg_key], "")
	if av != "":
		Palette.change_room_mob(av.left(3), Palette.NPC_PAL_VARIANTS[av])
		material = Palette.npc_variant_material(av)
		return
	if spawn_pal in MOB_PALS:
		apply_mob_palette(spawn_pal, GameObj.dungeon_scene)   # create_3a:11-15
		return
	if spawn_pal.begins_with("BGR"):
		scene_pal = spawn_pal                                 # material set by main.gd
		return
	var defs: Dictionary = OBJ_PAL_DEFAULT.get(obj_name, {})
	apply_mob_palette(str(defs.get(ver, defs.get(1, "ORG"))), GameObj.dungeon_scene)


## Arm a townsperson as a one-way crosser (Spawner_NPC_update / NPC_init2). VER
## selects the speed byte (ver1=16, ver2/4=12, ver3=8 -> 8<<(ver==1) for odd,
## 12 for even) and `dir` freezes the walk direction re-asserted every frame.
func setup_cross(spawn_ver: int, dir: int, prio: bool = false) -> void:
	ver = spawn_ver
	cross_spd = 12 if (spawn_ver % 2 == 0) else (16 if spawn_ver == 1 else 8)
	if sprite_key == "Girubokku":
		cross_spd = 16                                       # NPC_init2.gml:293-296
	hspd_dir_spawn = 1 if dir >= 0 else -1
	facing = hspd_dir_spawn
	is_prio = prio
	walking = true


## Glue a price in front of the literal "-P" cost token (GM string_insert /
## prepend). "-P TO PLAY" + 60 -> "60-P TO PLAY"; "MAP ONLY<-P." + 5000 ->
## "MAP ONLY<5000-P.". No "-P" -> unchanged.
static func _insert_cost(page: String, cost: int) -> String:
	var pos := page.find("-P")
	if pos < 0:
		return page
	return page.substr(0, pos) + str(cost) + page.substr(pos)


static func _load_tex(letter: String, frame: int) -> Texture2D:
	var p := "res://assets/enemies/spr_NPC_%s%d_0.png" % [letter, frame]
	return load(p) if ResourceLoader.exists(p) else null


static func _load_named(path: String) -> Texture2D:
	return load(path) if ResourceLoader.exists(path) else null


func _init() -> void:
	cs_top = [Vector2i(4, 0), Vector2i(12, 0)]
	cs_btm = [Vector2i(4, 32), Vector2i(12, 32)]
	cs_rgt = [Vector2i(15, 6), Vector2i(15, 26)]
	cs_lft = [Vector2i(1, 6), Vector2i(1, 26)]
	oneway_uses_vsub = true


func place_px(px: int, py: int) -> void:
	xl = px
	yt = py
	home_x = px
	door_xc = px + (WW >> 1)     # DOOR_XC ~ the spawn doorway centre
	# GM NPC_init2 places every NPC at its authored coords + a per-class snap
	# (set_xlyt at :331) — NPCs have NO gravity, nothing visibly falls (t7 R2-D2):
	#   crossers (NPC_3 placed): feet snapped to the floor below (:165-172);
	#   door NPCs: GROUND_Y = the floor line for the ceremony geometry (:19-20);
	#   fairies: keep the authored mid-air spot; others stand where authored.
	if not is_fairy:
		var gy := _ground_scan_down(px + (WW >> 1), py)
		ground_y = gy
		if is_crosser:
			# NPC_init2.gml:165-172: solid bits 3, so one-way ground (bridges) counts too
			if not solid.is_empty():
				gy = GameObj.get_ground_y(solid, solid_w, solid_h, px + (WW >> 1), py, 1, py, 3)
			yt = gy - HH - (HH if _flies() else 0)
	if is_spell_seq:
		# NPC_C init (NPC_init2 `_SPLSQ` branch, :186-247). Capture the cast-history
		# baseline + the required sequence, then either arm SEQ (listening) or, if
		# already solved this save, start DONE (and don't re-lay the plug).
		seq_sub = SEQ_STATE_SEQ
		seq_baseline = Player.spell_history.size()          # SpellHist_COUNT1
		seq_bits = SaveGame.spell_sequence(tablet_idx)      # SPELL_SEQ (generated once)
		var already := SaveGame.is_spell_seq_done(scene_key, spawn_i)
		if ver == 3:
			# Kasuto Cemetery: no plug. If the co-located Kakusu was already defeated
			# it won't spawn (main.gd culls it) -> the reveal is done (NPC_init2:213-226
			# dg_spawn_prio col 13 defeated check). We also honour the completion latch.
			if already:
				seq_sub = SEQ_STATE_DONE
		else:
			# King's Tomb / PENDANT Tomb: Block_XL = xl, Block_YT = yt + hh.
			block_xl = xl
			block_yt = yt + HH
			if already:
				seq_sub = SEQ_STATE_DONE            # solved -> stay open, no plug
			elif covers_hole and not solid.is_empty():
				# 2x2 solid plug at the feet (tile_change_1a solid-set, NPC_init2:236-241)
				var bx := block_xl >> 3
				var by := block_yt >> 3
				for i in 4:
					var cx := bx + (i & 1)
					var cy := by + (1 if i > 1 else 0)
					if cx >= 0 and cx < solid_w and cy >= 0 and cy < solid_h:
						solid[cy * solid_w + cx] = solid[cy * solid_w + cx] | 1
	if is_interior:
		# NPC_5 (wise-man's daughter) boots INSIDE, hidden, and only emerges when
		# Link is near (NPC_init2:211-212: counter=128, timer_a1=144).
		door_counter = 128
		timer_a1 = 144
	position = Vector2(xl, yt)


## First solid row's top edge at or below (px,py) on the room grid — the GM
## get_ground_y down-scan. Falls back to the authored feet line off-grid.
func _ground_scan_down(px: int, py: int) -> int:
	if solid.is_empty() or solid_w <= 0:
		return py + HH
	var cx := clampi(px >> 3, 0, solid_w - 1)
	var cy := clampi(py >> 3, 0, solid_h - 1)
	while cy < solid_h and (solid[cy * solid_w + cx] & 1) == 0:
		cy += 1
	return cy << 3


func _ready() -> void:
	# NPC_init2.gml:264-277: once opened, the tower door of the $8 Scroblin stays open
	if _is_scroblin() and SaveGame._quest_int(SCROBLIN_PATH) >= 2:
		_open_tower_door()


func tick(player: Player) -> void:
	udp_seen = false
	if obj_name != "NPC_A":                              # the cutscene counts hers
		counter = (counter + 1) & 255
	# NO gravity: GM NPCs are placed by NPC_init2 (authored coords + per-class
	# snap in place_px) and no NPC update script ever calls updateY. The port's
	# old per-frame gravity-settle caused the visible spawn-drop, the buried
	# townsfolk, and the off-room void-faller (t7 R2-D2/D3).

	# NPC_catch_item (NPC_init2:106-165): Bagu/Talo/fairy-friend absorb the
	# co-located Item on their first parented tick (all room spawns exist by
	# then; GM does it at init2, same observable order -- the item is never
	# grabbable off the floor).
	if _catch_role and not _catch_done and get_parent() != null:
		_catch_item()

	# stationary talkers: NPC_0 ver3 despawns after one read (NPC_0_update:10-13)
	if _talking and not is_door and not is_crosser:
		if DialogueBox.is_open:
			if _is_scroblin() and _press_closes_box():
				_scroblin_opens()
			# NPC_update_3: the caught item spawns on the step before the box is gone
			# (Bagu always; Talo in state 1; fairy-friend w/ ITM_FRY1)
			if box_closing(self):
				_give_item(player)
			if player != null and obj_name != "NPC_0" and obj_name != "NPC_C":
				_face_each_other(player)
		else:
			_give_item(player)
			_talking = false
			if is_oneshot:
				remove_from_group("townsfolk")   # free the census slot at once
				queue_free()
				return

	# update_EF11 of the ones who stand still: after NPC_update_1.gml:9, ahead of any turn
	if obj_name == "NPC_A":
		if player != null:
			facing = 1 if xl < player.xl else -1         # NPC_A_udp.gml:3
		if keeper_on:
			vitals_tick()
	elif not (is_door or is_crosser or obj_name == "NPC_0" or obj_name == "NPC_C"):
		vitals_tick()
	if (is_wizard or is_master) and _tick_teacher(player):
		return
	# NPC_1_update.gml:6-9, NPC_9 as well: he looks for Link every 64th frame
	if (obj_name == "NPC_1" or obj_name == "NPC_9") and not _talking \
			and (GameObj.gcounter1 & 63) == 0 and player != null:
		facing = 1 if xl < player.xl else -1
	if door_open > 0:
		door_open -= 1

	if is_door:
		# Depths are FIXED: PC −33 draws over NPC −17 (PC_init:11 / NPC_init2:38)
		# — Link is ALWAYS in front of the lady and the door span. The "invisible
		# in the doorway" effect is NOT depth: the serve press sets
		# pc.in_restore_house and PC_update_2a:1-4 then skips PC_udp entirely, so
		# the PC isn't drawn while the serve box is up (see _service_if_entered).
		_tick_door(player)
	elif is_crosser:
		if _tick_cross(player):
			return                          # despawned (freed); stop touching it
	else:
		# NPC_0/1/9 + wizard NPC_7 are stationary dialogue anchors (their GM
		# update scripts never call updateX) -- stand still, greet on the button.
		_update_2(player)

	if is_spell_seq:
		_tick_spell_seq(player)

	# QP5: in the Saria bridge room, drive the tile-laying cutscene once the flag armed.
	_tick_bridge_cutscene(player)

	# NPC_B_update / NPC_D_update sub-state machines (offer, unlock, game)
	if merchant != null:
		merchant.tick(player)

	position = Vector2(xl, yt)
	queue_redraw()


## NPC_C_update spell-sequence ladder (NPC_C_update.gml:48-145). SEQ waits for the
## room's generated sequence to be the tail of the cast history; on completion it
## latches (dk_spawn+"_Complete"), waits out the spell flash, then either breaks
## the plug (ver1/2, CMPL1->CMPL2->CMPL3) or pokes the Kakusu (ver3, CMPL1->DONE).
func _tick_spell_seq(player: Player) -> void:
	if seq_timer > 0:
		seq_timer -= 1
	match seq_sub:
		SEQ_STATE_SEQ:
			# NPC_C_update:52-63: if !timer && !is_talking && sequence complete.
			if seq_timer > 0 or _talking:
				return
			if _spell_sequence_complete():
				SaveGame.mark_spell_seq_done(scene_key, spawn_i)   # f.dm_quests[...+"_Complete"]=1
				# timer = p.SpellFlash_PC_timer + 4 (wait out the cast flash)
				seq_timer = (player.spell_flash_timer if player != null else 0) + 4
				seq_sub = SEQ_STATE_CMPL1
		SEQ_STATE_CMPL1:
			# NPC_C_update:71-98: waits out the flash (timer), then branches by ver.
			if seq_timer > 0:
				return
			if ver == 3:
				_poke_kakusu()                     # with(Kakusu){timer=0; sub_state=CMPL1}
				seq_sub = SEQ_STATE_DONE
			else:
				GameAudio.play("_Open_LockedDoor")
				GameAudio.play("_BlockBreak")
				seq_sub = SEQ_STATE_CMPL2
		SEQ_STATE_CMPL2:
			# NPC_C_update:105-112
			if seq_timer > 0:
				return
			GameAudio.play("_Secret")
			seq_sub = SEQ_STATE_CMPL3
		SEQ_STATE_CMPL3:
			# NPC_C_update:119-132: clear the 2x2 cover (tile_change_1a solid-clear).
			if seq_timer > 0:
				return
			_remove_cover()
			seq_sub = SEQ_STATE_DONE
		SEQ_STATE_DONE:
			pass


## spell_sequence_is_complete.gml: the last SpellSeq_COUNT entries of the cast
## history (above the SpellHist_COUNT1 baseline captured at spawn) must equal the
## required sequence, byte for byte.
func _spell_sequence_complete() -> bool:
	var seqc := seq_bits.size()
	if seqc == 0:
		return false
	var hist := Player.spell_history
	var n := hist.size()
	if n - seq_baseline < seqc:                     # not enough casts since spawn
		return false
	var idx := n - seqc
	for i in seqc:
		if int(hist[idx + i]) != int(seq_bits[i]):
			return false
	return true


## ver1/2 completion (NPC_C_update:119-128): clear the 2x2 solid plug that
## place_px laid, un-blocking the shaft to the SHIELD/NECKLACE item.
func _remove_cover() -> void:
	if solid.is_empty():
		return
	var bx := block_xl >> 3
	var by := block_yt >> 3
	for i in 4:
		var cx := bx + (i & 1)
		var cy := by + (1 if i > 1 else 0)
		if cx >= 0 and cx < solid_w and cy >= 0 and cy < solid_h:
			solid[cy * solid_w + cx] = solid[cy * solid_w + cx] & ~1


## ver3 completion (NPC_C_update:74-88): poke the co-located Kakusu011 out of
## hiding (with(Kakusu){timer=0; sub_state=CMPL1}) + the _Secret jingle if it
## exists. The Kakusu is found by group (both are "enemies" in the same room).
func _poke_kakusu() -> void:
	var found := false
	if is_inside_tree():
		for k in get_tree().get_nodes_in_group("enemies"):
			if k is Kakusu and (k as Kakusu).variant == "Kakusu011":
				(k as Kakusu).poke_seq_reveal()
				found = true
	if found:
		GameAudio.play("_Secret")          # get_audio_theme_track(STR_Secret)


## NPC_catch_item.gml: absorb the room's live Item -- remember its identity
## (dk_spawn / obj), set state = 0 ("NPC will spawn after dialogue"). The
## `with (Item)` body breaks on the FIRST instance either way (:7-10 a dead,
## state-0 first Item stops the scan; :15-16 a live one is taken), so only
## the first Item is ever looked at. A destroyed instance is not in the `with`
## set (queued-for-deletion nodes are skipped); a port item that is
## `collected` is GM's state 0. A PBag mid-rise (ItemPickup.rising, GM
## state_DROP) is nonzero state and is taken.
## The catch rooms each author exactly one Itm row (TownA_074/118/089).
## Talo tail (NPC_init2:153-165): with _Talo_State armed, holding the item
## means state 1 ("Take this item"), an already-consumed item means state 2
## ("I have nothing else") -- re-derived on every room entry, no persistence.
func _catch_item() -> void:
	_catch_done = true
	# scan the room host's children (Main's children in-game == the live room
	# population; tree GROUP queries are null/empty in `-s` probe context)
	for it in get_parent().get_children():
		if it is ItemPickup and is_instance_valid(it) and not it.is_queued_for_deletion():
			var ip := it as ItemPickup
			if ip.collected:
				break                        # :7-10 `if (!state) break;`
			_caught_obj = ip.obj_name
			_caught_ver = ip.ver             # NPC_catch_item.gml:13 Item_VER = ver
			_caught_scene = ip.scene_key
			_caught_i = ip.spawn_i
			_caught_id = ip.rando_item_id
			ip.remove_from_group("enemies")
			ip.hide()
			ip.queue_free()                  # state = 0 (vanishes into the NPC)
			break
	if obj_name == "NPC_9" and ver == 12 and SaveGame.has_quest("_Talo_State"):
		_talo_state = 1 if _caught_obj != "" else 2


## An Item object's sprite_index origin (sprite_index_xoff/yoff,
## GO_set_sprite_index.gml:2-3) from its data_go_prop1 sprite
## (GameObjectData_Create.gml:508-671): 531 spr_Placement_16x16 (8,8) for
## ItmB0/ItmB1/ItmC0/ItmC4/ItmC5 (:596-627), 479 spr_Triforce_1a (8,8) ItmH0
## (:667), 524 spr_SpellItem01 (8,8) ItmS0 (:671); every other Item uses 529
## spr_Placement_08x16 (4,8) -- incl. ItmC3, whose SPR_ITEM_MEDICINE is 476
## spr_Item_Flower_1a (4,8) because mod_MedicinePlantItem ends at 1
## (init_mod_control_props.gml:90-91, g_Create.gml:1301-1308).
static func item_origin(obj: String) -> Vector2i:
	if obj in ["ItmB0", "ItmB1", "ItmC0", "ItmC4", "ItmC5", "ItmH0", "ItmS0"]:
		return Vector2i(8, 8)
	return Vector2i(4, 8)


## NPC_update_3.gml:9 menu_state == SUB_STATE_CLOS1: the window is down to nothing and goes on
## the next step. Link is still held.
static func box_closing(who: Node) -> bool:
	if not who.is_inside_tree():
		return false
	for d in who.get_tree().get_nodes_in_group("dialogue_ui"):
		if d is DialogueBox and (d as DialogueBox)._state == DialogueBox.St.CLOS1:
			return true
	return false


const SCROBLIN_PATH := "_Scroblin_Open_Path"     # 1 = the Bulblin has told, 2 = door opened


func _is_scroblin() -> bool:
	return obj_name == "NPC_9" and ver == 8


## True on the one step in which Attack has just ended a typed-out page
## (update_Dialogue.gml:666-670: ACTN2 -> CLOS0).
func _press_closes_box() -> bool:
	if not is_inside_tree():
		return false
	for d in get_tree().get_nodes_in_group("dialogue_ui"):
		if d is DialogueBox and (d as DialogueBox)._typed_flag \
				and (d as DialogueBox)._state == DialogueBox.St.CLOS0:
			return true
	return false


## update_Dialogue.gml:642-664: that press opens the room's exit <room>00.
func _scroblin_opens() -> void:
	var told := SaveGame._quest_int(SCROBLIN_PATH)
	if told == 0 or not _open_tower_door():
		return
	if told == 1:
		GameAudio.play("_Fanfare")
	SaveGame.quests[SCROBLIN_PATH] = 2
	GameAudio.play("_BridgeCrumble")                     # aud_play_combo1(7)
	GameAudio.play("_BlockBreak")


## Opens exit <room>00 and draws its doorway (Exit_draw.gml:1-8). False if it was open.
func _open_tower_door() -> bool:
	var host := get_parent()
	if host == null or not ("opened_exits" in host) or not host.has_method("_find_exit"):
		return false
	var nm: String = host.current_room + "00"
	var ex: Dictionary = host._find_exit(host.current_room, nm)
	if str(ex.get("name", "")) != nm or host._exit_open_live(ex):
		return false
	host.opened_exits[nm] = true
	var yb := ((int(ex.y) + int(ex.h)) << 3) + 1         # Exit_construct.gml:13
	var dsp := Sprite2D.new()
	dsp.texture = load("res://assets/enemies/spr_Doorway01_1_0.png")   # g.Doorway1_SPR
	dsp.centered = false
	dsp.material = host._bgr_material(str(ex.get("pal_idx", "")))
	dsp.top_level = true                                 # world coordinates, as main draws the doors
	dsp.position = Vector2(int(ex.x) << 3, ((yb - 20) >> 2 << 2) - 20)
	dsp.z_as_relative = false
	dsp.z_index = 16
	add_child(dsp)
	return true


## NPC_update_3.gml: as this NPC's box closes, spawn the caught item
## back into the world -- at the PC for NPC_9 (NPC_9_update:16), at the NPC
## itself for the fairy-friend (NPC_8_update:8) -- falling (vspd = 1), with
## the dk_ItemDrop sound; then forget it so re-talking can't duplicate
## (Item_SPAWN_DATAKEY = undefined). Gates: Bagu (v1) always; Talo (v12) only
## in state 1 (NPC_9_update:12-17); NPC_8 only once f.items & ITM_FRY1 (256)
## (NPC_8_update:6-9). The re-spawn carries the ORIGINAL room/spawn identity
## so picking it up consumes the authored row (item_pickup.gd:148-149).
func _give_item(player: Player) -> void:
	if _caught_obj == "" or not _catch_role:
		return
	if obj_name == "NPC_9":
		if ver == 12 and _talo_state != 1:
			return
	elif is_fairy and not (Player.items & 256):
		return
	# NPC_update_3.gml:7 GameObject_create(x, y, Item_OBJ, Item_VER, dk)
	var it := ItemPickup.make(_caught_obj, _caught_ver)
	it.scene_key = _caught_scene
	it.spawn_i = _caught_i
	it.rando_item_id = _caught_id            # NPC_update_3.gml:18
	it.dropped = true                        # given-item identity (falls below)
	# Item_update_vertical byte gravity rides every item; give it the rider
	# (same as _spawn_drop / authored spawns — playtest R1 defect 6 unification)
	DropFall.attach(it, self, 1)             # NPC_update_3.gml:17 vspd = 1
	# NPC_update_3.gml:7 passes an ORIGIN point (NPC_8_update.gml:3 the NPC's
	# x, y; NPC_9_update.gml:7 global.pc.x, pc.y) as GameObject_create's
	# _XL/_YT, which ARE the top-left there (GameObject_create.gml:44-46
	# spawn_xl = _XL; set_xy(spawn_xl + sprite_index_xoff, ...) -> xl = _XL).
	# NPC and PC both use the 16x32 placement sprite 533 (origin 8,16;
	# GameObjectData_Create.gml:720/724, PC_init.gml:12), so the point is
	# (xl + 8, yt + 16); a cucco's is (xl + 8, yt + 8). IS_HOLD_ITEM items then set_xy(id, xl, yt)
	# (NPC_update_3.gml:9-12): the origin moves onto that point, i.e. the
	# item is re-centred there (xl -= xoff, yt -= yoff).
	var src_x := xl + 8
	var src_y := yt + 16
	if not (is_fairy or player == null):
		src_x = player.xl + 8
		src_y = player.cy()
	var ix := src_x
	var iy := src_y
	if int(ItemPickup.registry().get(_caught_obj, {}).get("hold", 0)) == 1:
		var org := item_origin(_caught_obj)
		ix -= org.x
		iy -= org.y
	else:                                    # :15 depth - 1: directly in front of the NPC,
		it.z_index = z_index             # as it joins the room after him
	it.place_px(ix, iy)
	it.add_to_group("enemies")
	it.add_to_group("spawned")
	# GameObject_create.gml:84-116 update slot: a refused GOB1 (full dl_gob1)
	# is state 0 / -4, so the `with` body never runs — but :20-22 (sound,
	# datakey cleared) still do
	if GameObj.gm_slot_register(it, _caught_obj):
		var host := get_parent()
		if host != null:
			host.add_child(it)
	else:
		it.free()
	GameAudio.play("_ItemDrop", self)        # aud_play_sound(dk_ItemDrop)
	_caught_obj = ""                         # Item_SPAWN_DATAKEY = undefined


## GM NPC_3_update: the one-way street cross. While this NPC owns the open box it
## freezes and faces the PC (NPC_update_1); otherwise it re-asserts its frozen
## spawn direction, steps once, and despawns 352px past the original 256-wide view
## (in_despawn_dist) -- or off the room edge for a _PRIO spawn. Returns true when
## it despawned (the caller must stop touching the freed node).
func _tick_cross(player: Player) -> bool:
	if _talking:
		if DialogueBox.is_open:
			if player != null:
				_face_each_other(player)
			vitals_tick()
			return false
		_talking = false
		# update_Dialogue SUB_STATE_CLOS1: closing a box on a spawner-fed NPC_2
		# in Saria/Darunia sometimes reveals the "friendly" as a blue monster
		if _npc2_gag(player):
			return true                       # despawned (state = 0); stop here
	facing = hspd_dir_spawn                 # re-assert the frozen walk direction
	_update_2(player)                       # NPC_3_update.gml:6, before the walk-off test and the step
	var nx := xl + (WW >> 1)
	var rm_w := solid_w << 3
	if is_prio:
		# _PRIO variant: cull once fully off the room (|x - rm_w/2| >= rm_w/2 + 32)
		if absi(nx - (rm_w >> 1)) >= (rm_w >> 1) + 32:
			_despawn_cross()
			return true
	else:
		if _in_despawn_dist(player):
			_despawn_cross()
			return true
	hspd = (cross_spd * hspd_dir_spawn) & 255
	vitals_tick()                           # NPC_3_update.gml: update_EF11, then updateX
	step_x_44()
	return false


## in_despawn_dist.gml: 352 px outside the original 256 px wide view.
func _in_despawn_dist(player: Player) -> bool:
	var x := xl + (WW >> 1)
	var vxl := EnemyAmbush.view_xl_og(player.xl + (Player.WW >> 1) if player != null else x)
	return x < vxl - 352 or x > vxl + 255 + 352


func _despawn_cross() -> void:
	# free the population slot NOW (GM counts !!state, so state=0 frees it at once)
	remove_from_group("townsfolk")
	queue_free()


## The NPC_2 "friendly turns into an Ache/Bot" gag -- update_Dialogue.gml
## SUB_STATE_CLOS1 (extracted :690-745). When the box closes on a spawner-fed
## NPC_2 townsperson: in _Saria/_Darunia, when dl_RandomOG[2] < 103, the NPC
## despawns (state = 0) and a BLUE one-hit monster appears at its (xl, yt):
## Ache01 (obj 40) by default, Bot_A (obj 52) when !(dl_RandomOG[3] & 1), both
## ver 1, palette PI_MOB_BLU, capped at instance_number < 6. Ache: keeps the
## NPC's facing, behavior = 3, hspd = vspd = 0, hp = 0, IDLE_Y = ((yt>>8)<<8)+64.
## Bot: facing = -sign_(rand()&1) (bit 0 -> +1: sign_(0) is -1), vspd =
## INIT_VEL_DEF 229 (init_vars_Bot.gml:13), hspd = (hspd_jump 16 * facing) & 255,
## hp = 0. On Halloween every town does it and the creature is harmless.
func _npc2_gag(player: Player) -> bool:
	if obj_name != "NPC_2":
		return false
	var town := _town_name()
	# HALLOWEEN candy house (update_Dialogue.gml:696-708): fires in ALL 8
	# towns with NO RNG gate; 35% (irandom(99) >= 65) upgrades to Bot_A
	var want_bot: bool
	if Halloween.enabled:
		if not (town in Halloween.THEME_TOWNS):
			return false
		want_bot = GmEngineRng.irandom(99) >= 65   # engine irandom (update_Dialogue.gml:703)
	else:
		if town != "_Saria" and town != "_Darunia":
			return false
		if GmRandom.byte(2) >= 103:           # ds_list_find_value(dl_RandomOG, 2) < 103
			return false
		want_bot = (GmRandom.byte(3) & 1) == 0   # !(dl_RandomOG[3] & 1) -> Bot_A
	var host := get_parent()
	if host == null or not host.has_method("_make_regular_enemy"):
		return false
	# instance_number(_obj) < 6 (live room population = the host's children)
	var live := 0
	for e in host.get_children():
		if not is_instance_valid(e) or e.is_queued_for_deletion() or e.get("dead") == true:
			continue
		if want_bot:
			if e is EnemyBot and not (e as EnemyBot).is_myu:
				live += 1
		elif e is EnemyAmbush and (e as EnemyAmbush).kind == EnemyAmbush.Kind.ACHE:
			live += 1
	if live >= 6:
		return false
	var mob = host._make_regular_enemy("Bot_A" if want_bot else "Ache01", 1, xl, yt, {"pal": "BLU"})
	if mob == null:
		return false
	mob.add_to_group("spawned")
	# `if (is_hostile) is_hostile = !Halloween1_enabled` (update_Dialogue:736-738)
	# — the emerging creature is a costumed trick-or-treater, not an attack
	mob.harmless = Halloween.enabled
	host.add_child(mob)
	if want_bot:
		var b := mob as EnemyBot
		# facing_dir = -sign_(rand() & 1) (update_Dialogue.gml:730), run inside
		# `with (GameObject_create(...))`, so rand.gml reads the NEW Bot_A's
		# update_idx: its dl_gob1 slot (GameObject_create.gml:86, assigned by
		# gm_slot_register in _make_regular_enemy) -> dl_RandomOG[1 + slot].
		# sign_.gml: >0 -> 1 else -1, so bit 0 clear -> +1, set -> -1.
		var f := 1 if (GmRandom.value(b.update_idx) & 1) == 0 else -1
		b.walk_dir = f
		b.hspd = (16 * f) & 255               # (hspd_jump * facing_dir) & 255
		b.vspd = 229                          # INIT_VEL_DEF (init_vars_Bot.gml:13)
		b.cur_hp = 0                          # dies to any hit
	else:
		var a := mob as EnemyAmbush
		a.facing = facing                     # facing_dir = g.dialogue_source.facing_dir
		a.behavior = 3
		a.hspd = 0
		a.vspd = 0
		a.idle_y = ((yt >> 8) << 8) + 64      # IDLE_Y (the 256-band roost line)
		# hp 0 / xp 0 / atk 3 land via EnemyAmbush.set_combat's TownA branch
		# (Ache_init2.gml:27-50) inside _make_regular_enemy
	_despawn_cross()                          # g.dialogue_source.state = 0
	return true


## g.town_name (Main keeps it per room).
func _town_name() -> String:
	var h := get_parent()
	return str(h.current_town) if h != null and "current_town" in h else ""


## GM NPC_4_update, driven by the `counter` ceremony phase (every boundary
## matches). is_talking greet -> counter -1 approach -> 1/16/32 open -> 33-63
## step-in + rise -> 64 served (pc_can_enter, exit open) -> 112/126 close -> 128
## inside -> 129.. come-out (door 130/144/160/176 + walk down) -> 0 idle-pace.
func _tick_door(player: Player) -> void:
	var npc_c := xl + (WW >> 1)                    # NPC centre x (GM `x`)
	# --- is_talking gate (NPC_4_update:1-40): the WHOLE counter FSM freezes while
	# this NPC owns the open box — a serve press mid-ceremony pauses the door OPEN
	# until the box closes. Only the greet timer counts (talk box, not the serve
	# box: GM gates it on gui_state == DIALOGUE1 — during a serve, _pc_hidden). ---
	if _talking:
		if DialogueBox.is_open:
			if door_counter != -1 and not _pc_hidden:
				if is_service:
					if timer_a1 > 0:
						timer_a1 -= 1
						if timer_a1 == 0:
							facing = 1 if door_xc > npc_c else -1
							door_counter = -1
				elif is_interior and _quest_complete():
					door_counter = -1
			hspd = 0
			if player != null and not _pc_hidden:
				# NPC_4_update.gml:29-33: Link faces her; she looks at her door
				player.x_scale = 1 if xl > player.xl else -1
			if not _pc_hidden:
				vitals_tick()
			return
		_talking = false
		if _pc_hidden:
			_pc_hidden = false
			if player != null:
				player.visible = true
	# --- counter -1: APPROACH the door until the leading CS edge enters DoorHB ---
	if door_counter == -1:
		facing = 1 if door_xc > npc_c else -1
		hspd = (PACE * facing) & 255
		step_x_44()
		vitals_tick()
		update_cs_base(facing)
		var lead := (xl + 15) if facing > 0 else (xl + 1)   # csRgt2X / csLft2X
		var hb_xl := door_xc - (DOOR_W >> 1)
		if lead >= hb_xl and lead < hb_xl + DOOR_W:
			door_counter = 1
		return
	# --- counter 1..127: door open -> step-in -> served window -> close ---
	if door_counter >= 1 and door_counter < 128:
		_service_if_entered(player)                # NPC_update_2 button handler
		var c := door_counter
		if c == 1: door_state = 0                  # CLOSE
		elif c == 16: door_state = 1               # OPEN1
		elif c == 32: door_state = 2               # OPEN2
		elif c == 112: door_state = 1              # OPEN1 (begin closing)
		elif c == 126: door_state = 0              # CLOSE
		if c == 1:
			facing = 1 if door_xc > npc_c else -1
		var c3: bool = c >= 33 and c <= 63
		if not c3:
			hspd = 0
		if c < 64:
			vitals_tick()                          # NPC_4_update.gml: before the step in
		if c3:
			# STEP-IN: walk into the doorway + rise 4px every 8th frame (16px total)
			if (c & 15) == 7 and not _flies():
				yt -= 4
			hspd = (PACE * facing) & 255
			step_x_44()
		elif c == 64:
			entry_open = true                      # pc_can_enter
			_toggle_exit(true)                     # NPC_5 co-located Exit.open = 1
		elif c == 126:
			door_counter = 128
			timer_a1 = 255
			entry_open = false
			_toggle_exit(false)
			return
		door_counter += 1
		return
	# --- NPC_5 leave-view snap-back: pop inside if Link wanders off ---
	if is_interior and door_counter != 128:
		if _in_despawn_dist(player):
			door_counter = 128
			timer_a1 = 255
			return
	# --- counter 128: INSIDE, waiting to emerge when Link is near ---
	if door_counter == 128:
		if timer_a1 > 0:
			timer_a1 -= 1
		if timer_a1 == 0 and player != null and absi(player.xl - xl) < 96:
			# risen 8px into the doorway; a flyer in its middle (NPC_4_update.gml:154-161)
			yt = ground_y - 8 - (DOOR_H - 8 if _flies() else HH)
			xl = door_xc - (WW >> 1)
			if is_interior:
				facing = 1 if xl < player.xl else -1
			hspd = 0
			door_state = 1                         # OPEN1
			door_counter += 1
		return
	# --- counter > 128: COME-OUT (door 130/144/160/176 + walk down to the floor) ---
	if door_counter > 128:
		door_counter += 1
		var c := door_counter
		if c == 130: door_state = 1
		elif c == 144: door_state = 2
		elif c == 160: door_state = 1
		elif c == 176: door_state = 0
		if c > 176:
			if c == 177:
				hspd = (PACE * facing) & 255
			step_x_44()
			# NPC_4_update.gml:198: the walk-down steps on the GLOBAL 16-beat
			if (GameObj.gcounter1 & 15) == 0:
				var gy := ground_y - HH
				if _flies():
					if door_counter > 192:
						door_counter = 0
				elif yt < gy:
					yt = mini(yt + 4, gy)
					if yt >= gy:
						door_counter = 0
		if door_counter > 144 or door_counter == 0:    # until then only the door shows
			vitals_tick()
		return
	# --- counter 0: IDLE PACE near the door (drift >= 40px -> 64f pause) ---
	var diff := npc_c - door_xc
	if absi(diff) >= 40 and signi(diff) == facing and timer_a1 == 0:
		timer_a1 = 64
	if timer_a1 > 0:
		hspd = 0
		timer_a1 -= 1
		if timer_a1 == 0:
			facing = 1 if door_xc > npc_c else -1
	else:
		hspd = (PACE * facing) & 255
	step_x_44()
	vitals_tick()
	_update_2(player)                              # NPC_4_update.gml:254


## GM quest_is_complete: the town spell-quests are ITEM-BIT checks against
## f.items (the io flower, trophy, mirror, child...). Rauru/Kasuto/Bulblin are
## authored always-open. Nabooru's fountain quest + New Kasuto's container count
## live in other systems -> false until those are ported (GM-fresh-save state).
func _quest_complete() -> bool:
	match quest_id:
		"_Rauru_Spell", "_NewKasuto_Spell", "_OldKasuto_Spell", "_Bulblin_Spell":
			return true
		"_Ruto_Spell":
			return (Player.items & 262144) != 0    # Trophy
		"_Saria_Spell":
			return (Player.items & 131072) != 0    # Mirror
		"_Mido_Spell":
			return (Player.items & 524288) != 0    # the io flower (Medicine)
		"_Darunia_Spell":
			return (Player.items & 1048576) != 0   # the lost child
		"_Saria_Bridge":
			return (Player.items & 65536) != 0     # Bagu's note
		"_Nabooru_Spell":
			# GM quest_is_complete.gml:44-47: return val(f.dm_quests[<town>_Quest_Complete])
			# (town default Nabooru). The fountain/waterfall quest (QP2 Wave C,
			# cutscene_waterfall.gd:96) writes _Nabooru_Quest_Complete; this NPC_5 gate
			# reads it so the Nabooru wise-house door (_TownA_D00) opens after the quest.
			return SaveGame.has_quest("_Nabooru_Quest_Complete")
		"_NewKasuto_Container":
			# quest_is_complete.gml:49-57 switch (g.mod_QuestNewKasuto): 0 = all magic
			# containers but one, 1 = no requirement. init_mod_control_props.gml:84-85
			# writes 0, then 1, and nothing writes it again: always open.
			return true
	return false                                   # GM default: locked


## NPC_5 toggles its co-located Exit's `open` during the served window (counter
## 64->126, NPC_4_update:114-131). Main._exit_open_live reads the two tables, which each room
## start clears: Exit_construct.gml:43-44 takes the authored value afresh.
func _toggle_exit(open_it: bool) -> void:
	if door_exit.is_empty():
		return
	var host := get_parent()                    # Main
	var nm := str(door_exit.name)
	if open_it:
		host.closed_exits.erase(nm)
		host.opened_exits[nm] = true
	else:
		host.opened_exits.erase(nm)
		host.closed_exits[nm] = true


## GM NPC_update_2 talk gate: no re-talk while talking; door NPCs (NPC_4/NPC_5)
## are talkable ONLY while IDLE (counter 0) and >= 20px off their door centre
## (mid-ceremony/inside = never — the t8 "talk during the door script" family);
## grounded Link required for everyone but the fairy.
func can_talk(player: Player) -> bool:
	if _talking:
		return false
	# NPC_B_update.gml:5-8 / NPC_D_update.gml:6-9: NPC_update_2 (the talk
	# gate) only runs in the idle sub-states
	if merchant != null and not merchant.can_talk():
		return false
	if is_spell_seq and ver == 3 and is_inside_tree():
		for k in get_tree().get_nodes_in_group("enemies"):   # NPC_C_update.gml:20-34
			if k is Kakusu and k.seq_sub != Kakusu.SEQU:
				return false
	if talk_blocked:
		return false     # SB1 forces the keeper's sub_state to 1 (never NPC_1_update)
	if (is_wizard or is_master) and (talked_to_count == 0 or (is_wizard and spell_id == 8)):
		return false     # NPC_7_update.gml:9-15: the first talk is his own (_tick_teacher)
	if is_door:
		if door_counter != 0:
			return false
		if absi(xl - door_xc) < 20:
			return false
	if not is_fairy and sprite_key != "Ache" and player != null and player.ogr != 0:
		return false
	return true


## Serve while the door is open (NPC_update_2:22-33): UP held, no other box open,
## grounded Link, PC centre inside the DoorHB span. GM then sets DIALOGUE2 +
## dialogue_source (-> is_talking freezes the ceremony with the door OPEN until
## the box closes), pc_can_enter = 0 (one serve per window) and
## pc.in_restore_house = 1 -- PC_update_2a:1-4 skips PC_udp so Link is NOT DRAWN
## while the serve box is up (the "Link goes invisible" mechanism; restored when
## the box closes, update_Dialogue:748-749). The box opens under gui_state
## DIALOGUE2, so life/magic arm the gradual StatRestore drain from the box's
## SUB_STATE_ACTN1 (update_Dialogue.gml:585-601) — after the text has typed out
## (ACTN0 -> ACTN1, :576-579) or on a CLOSE press mid-text (:346-351), NOT on
## the open (no instant fill, no jingle — GM's only serve sound is the drain's
## _CursorSpellMenu). The saver saves at OPEN0 (:38-61), here via house_service; his jingle comes
## with the end of the text (:453-456), and not at all when the box is closed before that.
func _service_if_entered(player: Player) -> void:
	if not (entry_open and is_service and player != null):
		return
	if DialogueBox.is_open or player.ogr != 0:
		return
	var hb_xl := door_xc - (DOOR_W >> 1)
	var pcx := player.xl + 7         # cp1X (setCSOffsets.gml:19)
	if pcx >= hb_xl and pcx < hb_xl + DOOR_W and (GameInput.held & GameInput.U):
		entry_open = false               # pc_can_enter = 0
		_talking = true                  # is_talking: FSM pauses, door stays open
		_pc_hidden = true                # in_restore_house: Link undrawn
		player.visible = false
		var actn1 := Callable()
		var typed := Callable()
		if house_effect == "life" or house_effect == "magic":
			actn1 = Callable(self, "_arm_stat_restore")
		elif get_parent() != null and get_parent().has_method("house_service"):
			if get_parent().house_service(house_effect) and house_effect == "save":
				typed = Svc.audio.play.bind("_SaveGame")   # none for a file that was not written
		get_tree().call_group("dialogue_ui", "open_service", enter_text, actn1, typed)


## update_Dialogue.gml:590-601 (SUB_STATE_ACTN1, HEART/MAGIC service): arm the
## drain timer to `max(get_stat_max(...), $FF)` — a safety cap, not the
## duration — ONLY when the stat isn't already full at that call.
## Player.update_stat_restore() does the rest, in whatever room Link is.
func _arm_stat_restore() -> void:
	if house_effect == "life" and Player.hp < Player.HP_MAX:
		Player.restore_timer_hp = maxi(Player.HP_MAX, 0xFF)
	elif house_effect == "magic" and Player.mp < Player.MP_MAX:
		Player.restore_timer_mp = maxi(Player.MP_MAX, 0xFF)


## update_Dialogue_1a.gml:44-110: picks the page and grants the spell or skill, once
## the window is up. Returns [text, skip type].
func _lesson_page() -> Array:
	if is_master:
		# NPC_6: ver 1 teaches the down thrust (skills bit 1), ver 2 the up thrust
		var sbit := 2 if ver == 2 else 1
		_lesson_ver = "B" if Player.skills & sbit else "A"
		Player.skills |= sbit
	else:
		var bit := spell_id if spell_id > 0 else 1
		# mod_AcquireSpellRequirement = 1: page C (too little magic) is unreachable
		if Player.spells_learned & bit:
			_lesson_ver = "D" if bit != 256 else "B"
		else:
			_lesson_ver = "A"
			Player.spells_learned |= bit
			if Player.spells_learned == bit:         # :77-80 the first spell of all
				PauseMenu.spell_selected = bit
		if use_cucco_dlg == 2:                       # :89-107, the cucco teachers
			_lesson_ver = "E"
		elif bit == 8:
			if ver == 2:
				_lesson_ver = "A"
			if _lesson_ver == "A":
				use_cucco_dlg = 1
	var txt := str(pages.get(_lesson_ver, talk_text))
	if _lesson_ver == "D":
		# update_Dialogue.gml:214-238: page D is the composed boulder clue
		txt = _boulder_clue_text()
	return [txt, str(pages.get(_lesson_ver + "_skip", "CLOSE"))]


## SUB_STATE_ACTN0 of a TYPE_SPELL / TYPE_SKILL box (update_Dialogue.gml:464-546):
## the wise man casts his spell on Link, the skill knight only lights the room.
## Returns g.temp_timer1.
func _lesson_typed(player: Player) -> int:
	var mn := get_parent()
	var first := _lesson_ver == "A"
	if is_wizard:
		if first:
			var yb := 0 if player == null else player.yt + player.hh()   # :468
			if mn != null and mn.has_method("cast_spell"):
				mn.cast_spell(spell_id if spell_id > 0 else 1)
			if spell_id == 8 and player != null:     # :491-512
				if ver == 2:
					Player.cucco_skills |= 31    # THRUST_D|_U|BREAK1|PROJ1|PROJ2
					Player.cucco2_acquired = true
					Player.cucco2_active = true
					Player.spells_active |= 8
				player.update_form()
				if player.is_cucco:              # 16 high now, his feet stay where they were
					player.yt = yb - player.hh()
					player.position = Vector2(player.xl, player.yt)
					player.hspd = 0
					player.vspd = 0
			if player != null:
				player.spell_flash_timer = LESSON_FLASH
			cast_timer = LESSON_FLASH            # CastSpellSprite_DURATION
			if _cast_tex == null:
				_cast_tex = load("res://assets/enemies/spr_NPC_J3_0.png")
		if Player.mp < Player.MP_MAX:                # :530-533 mod_WISEMEN_RESTORE_MP, any page
			Player.restore_timer_mp = maxi(255, Player.MP_MAX)
	elif first:
		GameAudio.play("_Cast_Spell", self)
	if not first:
		return 0
	if mn != null and mn.has_method("screen_flash"):
		mn.screen_flash(LESSON_FLASH)
	return LESSON_FLASH + 128 + 1


## The end of the wait (:608-625): a wise man's box gives way to the SPELL tab.
func _lesson_learnt() -> bool:
	var mn := get_parent()
	if not is_wizard or mn == null or not mn.has_method("open_spell_tab"):
		return false
	mn.open_spell_tab()
	return true


## NPC_7_update.gml, the update script of NPC_6 as well. Returns true once he is gone.
func _tick_teacher(player: Player) -> bool:
	if player == null or DialogueBox.is_open:
		return false
	facing = 1 if xl < player.xl else -1                 # dir_to_pc.gml
	if talked_to_count == 0:
		# :18-28 he speaks up by himself when Link comes within 32 px on his floor
		if player.ogr == 0 and absi((xl + (WW >> 1)) - (player.xl + (Player.WW >> 1))) < 32 \
				and player.yt < ground_y + 16 and player.yt + player.hh() > yt - 16:
			talk(player)
			return false
	match use_cucco_dlg:                                 # :30-60, the cucco spell's teacher
		1:
			use_cucco_dlg = 2
			talk(player)
			talked_to_count -= 1
			timer_a1 = 24
		2:
			if timer_a1 > 0:
				timer_a1 -= 1
			else:
				cast_timer = LESSON_FLASH
				GameAudio.play("_Cast_Spell", self)
				use_cucco_dlg = 3
		3:
			if cast_timer > 0:
				visible = (cast_timer & 1) != 0
			else:
				queue_free()
				return true
	return false


## GOB_body_collide_pc_body_1a.gml: his body box against Link's.
func in_talk_range(player: Player) -> bool:
	return player != null and touches_pc(player, body_box(), true, true)


## g.dialogue_source while g.dialogue_started_this_frame, and that frame's g.counter1.
static var _spoke: NPC = null
static var _spoke_at := -1


## The greeting half of NPC_update_2.gml (_service_if_entered is the other): the Attack
## press, body against body. Link has had his own step by now; the greeting stops the stab.
func _update_2(player: Player) -> void:
	if not GameInput.attack_pressed or player == null or player.entry_walk != 0 \
			or player.hold_item_timer > 0 or not can_talk(player) or not in_talk_range(player):
		return
	if DialogueBox.is_open and not _takes_over():
		return
	talk(player)
	_spoke = self
	_spoke_at = GameObj.gcounter1


## NPC_update_2.gml:52-69: someone at a door is heard before a passer-by who was asked in
## the same frame.
func _takes_over() -> bool:
	if _spoke_at != GameObj.gcounter1 or not is_instance_valid(_spoke) or not _spoke._talking:
		return false
	if not (obj_name == "NPC_3" or is_door):
		return false
	if not (_spoke.obj_name == "NPC_2" or (_spoke.obj_name == "NPC_3" and is_door)):
		return false
	_spoke._talking = false
	_spoke.talked_to_count -= 1
	return true


## NPC_update_1.gml:9-10.
func _face_each_other(player: Player) -> void:
	facing = 1 if xl < player.xl else -1
	player.x_scale = -facing


## GameObject_create.gml:47: whoever is there as the room starts looks left.
func take_create_dir(player: Player) -> void:
	super(player)
	if not is_crosser:
		facing = create_dir


## NPC_activate_dialogue.gml, and the page the window will show.
## Wizards (NPC_7) teach the next spell the first time.
func talk(player: Player) -> void:
	if player != null:                           # NPC_activate_dialogue.gml:5-10
		player.attack_phase = 0
		player.behavior = Player.Behavior.IDLE
		if player.live:
			player.solid_clip_correction(0)
	if merchant != null:
		merchant.on_talk()      # NPC_activate_dialogue + the IDLE arm's offer
		position = Vector2(xl, yt)
		return
	talked_to_count += 1         # GM NPC_activate_dialogue.gml:23 (once per open)
	_talking = true              # NPC_update_1: freeze + face PC until the box closes
	if is_door and door_counter == 0:
		# arm the ceremony (NPC_activate_dialogue): NPC_4 greets 6f (timer_a1) then
		# walks to its door; NPC_5 checks its quest gate. is_talking holds the NPC in
		# the greet until the box closes, then counter -1 starts the walk.
		# (No music/sound here -- GM's only open sound is the box's _OpenGUI. The
		# old "_House01" play here streamed the HOUSE MUSIC THEME over the town
		# track: the t9 "new music track starts on talking" bug.)
		_talking = true
		if is_service:
			timer_a1 = GREET_FRAMES
	if is_wizard or is_master:
		get_tree().call_group("dialogue_ui", "open_lesson",
			_lesson_page, _lesson_typed.bind(player), _lesson_learnt)
		position = Vector2(xl, yt)
		return
	if is_spell_seq:
		# 0C tablets (residue R2): page A = Hylian gibberish (the file's lorem
		# words, generate_spell_sequences:83 via get_random_lorem_dlg), page B =
		# the translated clue (spell names '<'-joined, :108-117). The BOOK
		# translate beat itself lives in DialogueBox (update_Dialogue:694-702).
		get_tree().call_group("dialogue_ui", "open_tablet",
			_tablet_hylian_text(), _tablet_clue_text())
		position = Vector2(xl, yt)
		return
	if is_service and house_effect == "life" and GmEngineRng.irandom(2048) == 0:
		# update_Dialogue.gml (ZALiA-src :262-271): NPC_4 v1 greet, ver "A",
		# !irandom($800) = 1 in 2049 -> the ORC MASSAGE easter egg
		get_tree().call_group("dialogue_ui", "open_text", "WOULD YOU<LIKE ORC<MASSAGE?")
		position = Vector2(xl, yt)
		return
	# R6b hint override (update_Dialogue.gml:130-197): the Zelda hint, the
	# generated NPC hints, and the vanilla-hint "SORRY" fallback — then the
	# first-read recorder write.
	if dialogue_dk != "":
		var hint_text := ""
		var hint_dk := ""
		if RandoData.zelda_hint_active() and dialogue_dk == "_Zelda_Hint":
			hint_dk = "_Zelda_Hint"                     # :133-138
			hint_text = str(RandoData.rd("_Zelda_Hint_Dialogue", ""))
		elif RandoData.npc_hints_active():
			var hv = RandoData.rd("_Rando_Hint" + dialogue_dk)
			if hv != null:                              # :141-147
				hint_dk = dialogue_dk
				hint_text = str(hv)
			elif RandoGen.hint_db().get("vanilla_hint_marks", []) \
					.has(dialogue_dk + "A"):
				# a vanilla hint dialogue with no generated hint (:148-158)
				hint_text = "SORRY,<NOTHING." \
					if _town_name() in ["_Rauru", "_Saria", "_Darunia"] \
					else "SORRY.<I KNOW<NOTHING."
		if hint_text != "":
			if hint_dk != "":
				RandoData.record_hint_found(hint_dk, hint_text)
				hint_num = 0            # NPC_udp_2: the '?' dies once found
			get_tree().call_group("dialogue_ui", "open_text", hint_text)
			position = Vector2(xl, yt)
			return
	# GM update_Dialogue.gml:182/188: every open starts ver "A", then update_Dialogue_1a
	# (ported in _pick_ver) may overwrite it; the final page = datakey + the picked ver.
	var pg := _pick_ver()
	if pg == "A":
		# page A keeps the make()-prepared text (NPC_B/NPC_D cost glue, the greeting).
		get_tree().call_group("dialogue_ui", "open_text", str(talk_pages[0]),
			str(talk_skips[0]) if not talk_skips.is_empty() else "CLOSE")
	else:
		get_tree().call_group("dialogue_ui", "open_text",
			str(pages.get(pg, talk_text)), str(pages.get(pg + "_skip", "CLOSE")))


## GM update_Dialogue_1a() page-ver ladder (update_Dialogue_1a.gml). Every open
## defaults to "A" (update_Dialogue.gml:182); this returns the overwrite the ladder
## picks for the quest NPCs. Wizard (NPC_7) and master (NPC_6) keep their own picks in
## talk() above. The GM ladder WRITES dm_quests DURING the pick (Error/Malo/Anju/
## Bulblin one-shots); those side effects are replicated here via SaveGame.set_quest,
## matching GM's once-per-open cadence.
func _pick_ver() -> String:
	match obj_name:
		"NPC_5":
			# quest giver (update_Dialogue_1a.gml:30-43): B on quest complete (the same
			# item-bit predicate _quest_complete() already gates the door with), and her
			# town keeps it: in Ruto the trophy stands in its place from the next visit.
			if _quest_complete():
				var host := get_parent()
				var town := str(host.current_town) if host != null and "current_town" in host else ""
				if town != "":
					SaveGame.set_quest(town + "_Quest_Complete")
				return "B"
		"NPC_8":
			# restore-fairy's friend (:159-161): B once the fairy is rescued
			# (ITM_FRY1 = ItmA8 bit 256, project.gmx constants).
			if Player.items & 256:
				return "B"
		"NPC_9":
			return _pick_ver_npc9()
	return "A"


## NPC_9 sub-ladder (update_Dialogue_1a.gml:170-267), switch on the spawn ver
## (stored decimal; GM cases are $2/$4/$5/$6/$7/$8/$A/$B/$C/$E/$F).
func _pick_ver_npc9() -> String:
	match ver:
		2:  # Riverman (:173-180): with Bagu's note, arm the Saria bridge + show page B.
			if Player.items & 65536:                       # ITM_NOTE (project.gmx: 65536)
				SaveGame.set_quest("_Bridge_Qualified")    # f.dm_quests[BuildBridge_QUAL_DK+scene]=true (:177)
				return "B"
		4:  # Nabooru Ache (:185-187): B after 4 talks this visit.
			if talked_to_count >= 4:
				return "B"
		5:  # Saria Bot (:191-193): B after 4 talks this visit.
			if talked_to_count >= 4:
				return "B"
		6:  # Error (:197-199): B once Error's friend (v7) has been met.
			if SaveGame.has_quest("_ErrorFriend"):
				return "B"
		7:  # Error's friend (:203-205): writes the flag; the page itself stays A.
			SaveGame.set_quest("_ErrorFriend")
		8:  # $8 Scroblin (update_Dialogue_1a.gml:147-151): B once the $F
			# Bulblin's 7th talk wrote _Scroblin_Open_Path (case 15 below).
			if SaveGame.has_quest(SCROBLIN_PATH):
				return "B"
		10: # $A Malo, BOOK chain 1 (:215-217): writes _Malo_State; page stays A.
			SaveGame.set_quest("_Malo_State")
		11: # $B Anju, BOOK chain 2 (:221-229): after Malo, arm _Talo_State + page B.
			if SaveGame.has_quest("_Malo_State"):
				SaveGame.set_quest("_Talo_State")
				return "B"
		12: # $C Talo, BOOK chain 3 (:233-243): the numeric _Talo_State is derived
			# at spawn from item-consumedness (NPC_init2:153-165, see _catch_item):
			# 1 = BOOK in hand -> B "Take this item" (given on box close),
			# 2 = BOOK already taken -> C "nothing left". Residue R2: the
			# NPC_update_3 give mechanic is ported, so page C is live now.
			match _talo_state:
				1: return "B"
				2: return "C"
		15: # $F Bulblin Ache (:253-265): B after 4 talks, C after 7 (+opens the path).
			if talked_to_count >= 4:
				if talked_to_count >= 7:
					# update_Dialogue_1a.gml:186-198; 2 (door opened) stays
					if not SaveGame.has_quest(SCROBLIN_PATH):
						SaveGame.quests[SCROBLIN_PATH] = 1
					return "C"
				return "B"
	# $E boulder hint = A (GM write commented out, :247-249).
	return "A"


# Spell bit -> display name (extracted gml_Script_g_Create.gml:1850-1867
# dm_Spell "<hex>_Name"; string_letters strips the leading underscore).
const SPELL_NAMES := {1: "PROTECT", 2: "JUMP", 4: "HEAL", 8: "FAIRY",
	16: "FIRE", 32: "REFLECT", 64: "ENIGMA", 128: "THUNDER", 256: "SUMMON"}


## update_Dialogue.gml:214-238 (NPC_7, page D): "BOULDER<CIRCLE...>" + "<N><ST/ND/RD/TH> IS<"
## + the N-th direction, or "...". N = g.town_num, the town of the ROOM, whatever spell the
## wise man teaches there; 0 outside the towns (get_town_num.gml).
func _boulder_clue_text() -> String:
	var tn := MenuDirector.TOWNS.find(_town_name()) + 1
	SaveGame.boulder_order_arr()             # lazy-generate (new_quest_init_puzzles)
	var dir := "..."                         # val(f.dm_quests[...], "...")
	if tn >= 1 and tn <= SaveGame.boulder_dialogue.size():
		dir = str(SaveGame.boulder_dialogue[tn - 1])
	var ordn := "TH"                         # towns 4-9
	match tn:
		1: ordn = "ST"
		2: ordn = "ND"
		3: ordn = "RD"
	return "BOULDER<CIRCLE...>" + str(tn) + ordn + " IS<" + dir


## generate_spell_sequences:108-117 page B: the required spells' names joined
## by CHAR_END_LINE1 ('<'); name fallback = STR_THUNDER (val(..., STR_THUNDER)).
func _tablet_clue_text() -> String:
	var parts: Array[String] = []
	for b in seq_bits:
		parts.append(str(SPELL_NAMES.get(int(b), "THUNDER")))
	return "<".join(parts)


## Page A = the file's `_Spell_SequenceNN_Dialogue_Hylian`: rolled with the
## sequence at file start (generate_spell_sequences:83-94, one lorem word per
## line joined by CHAR_END_LINE1) and restored by file_load:273-278.
func _tablet_hylian_text() -> String:
	return "<".join(SaveGame.spell_hylian_words(tablet_idx))


## QP5 Saria bridge driver. GM spawns Cutscene_SariaBridge on entry to the bridge room
## (_TownA_06 = port tile TownA_004, data_spawn_cutscene rm_data_init_Town_A:354). The
## port has no scene-cutscene registry, so any NPC in that room spawns + drives the
## cutscene once the Riverman armed `_Bridge_Qualified`. Singleton via the
## "saria_bridge" group; freed with the scene ("spawned"), rebuilt on the next entry.
func _tick_bridge_cutscene(player) -> void:
	if scene_key != "TownA_004":                          # the Saria river-crossing room
		return
	if not SaveGame.has_quest("_Bridge_Qualified"):
		return
	if _bridge_cs == null or not is_instance_valid(_bridge_cs):
		if not get_tree().get_nodes_in_group("saria_bridge").is_empty():
			return                                        # another NPC already owns it
		_bridge_cs = _spawn_bridge_cutscene()
		if _bridge_cs == null:
			return
	_bridge_cs.tick(player)


func _spawn_bridge_cutscene():
	var host := get_parent()                              # NPC is a child of Main (main.gd:2873)
	if host == null:
		return null
	var tw = host.get("world")                            # Main.world = this scene's TileWorld
	if tw == null:
		return null
	var cs := CutsceneSariaBridge.new()
	cs.setup(tw)
	host.add_child(cs)
	cs.add_to_group("spawned")                            # freed on the next scene build
	cs.add_to_group("saria_bridge")                       # singleton marker for the room
	return cs


# ===================== TownDoor1 leaf (load-time stitch) ====================
## g_create_sprites.gml:552-611: TownDoor1_SPR = sprite_create_with_tiles from
## ts_Man_made_1a_WRB, base tsrc $D8 (216) — a 2-wide x 4-tall grid (rc offsets
## 00,01/10,11/20,21/30,31 = 16x32 px) of tile $D8 EXCEPT rc "20" (row 2,
## col 0), which is $D8+1 = $D9 (217), the doorknob. No flips. tsrc nibble
## decode col=low/row=high: $D8 = atlas (col 8, row 13) = px rect (64,104,8,8);
## $D9 = (72,104,8,8). Returns the W/R/B-keyed base image (tint applied later).
static func stitch_leaf_image() -> Image:
	if _leaf_img != null:
		return _leaf_img
	var tex: Texture2D = load("res://assets/tilesets/ts_Man_made_1a_WRB.png")
	if tex == null:
		return null
	var atlas := tex.get_image()
	atlas.convert(Image.FORMAT_RGBA8)
	var img := Image.create(16, 32, false, Image.FORMAT_RGBA8)
	for ry in 4:
		for cx in 2:
			var knob := ry == 2 and cx == 0            # rc "20" -> $D9
			var sx := 72 if knob else 64               # ($D9/$D8 & 15) << 3
			img.blit_rect(atlas, Rect2i(sx, 104, 8, 8), Vector2i(cx << 3, ry << 3))
	_leaf_img = img
	return _leaf_img


## Bake a layer-palette swap INTO the leaf pixels (the shader remap done on the
## CPU): the NPC CanvasItem already carries its MOB material, so the leaf must
## arrive pre-tinted (same trick as Palette.baked_mob_texture / the Magnot
## pupil — resolved palette colors pass through the mob shader untouched).
static func bake_leaf_texture(img: Image, mat: ShaderMaterial) -> ImageTexture:
	if img == null:
		return null
	var out := img.duplicate() as Image
	if mat != null:
		var from_arr: PackedColorArray = mat.get_shader_parameter("c_from")
		var to_arr: PackedColorArray = mat.get_shader_parameter("c_to")
		if from_arr != null and to_arr != null:
			for y in out.get_height():
				for x in out.get_width():
					var c := out.get_pixel(x, y)
					if c.a == 0.0:
						continue
					for i in mini(from_arr.size(), to_arr.size()):
						# same tolerance as Palette.SHADER_SRC (distance < 0.0037)
						if Vector3(c.r, c.g, c.b).distance_to(Vector3(
								from_arr[i].r, from_arr[i].g, from_arr[i].b)) < 0.0037:
							var t := to_arr[i]
							t.a = c.a
							out.set_pixel(x, y, t)
							break
	return ImageTexture.create_from_image(out)


## NPC_init2:296-309 DOOR_PI scan, port form: find the TileMapLayer whose cell
## at ((DOOR_XC>>3)-1, DOOR_YC>>3) is tile $D8/$D9 of ts_Man_made_1a_WRB
## (atlas coords (8,13)/(9,13)) — the doorframe art — and reuse ITS palette
## material. DOOR_YC = DOOR_YT + 16 = ground_y - 24 (init2:286-288).
func _find_door_layer(root: Node) -> TileMapLayer:
	if root == null:
		return null
	var src_id := int(TileDB.resolve("ts_Man_made_1a_WRB", false)[0])
	if src_id < 0:
		return null
	var cell := Vector2i((door_xc >> 3) - 1, (ground_y - 24) >> 3)
	for layer in root.get_children():
		if layer is TileMapLayer:
			var tml := layer as TileMapLayer
			if tml.get_cell_source_id(cell) == src_id:
				var ac := tml.get_cell_atlas_coords(cell)
				if ac == Vector2i(8, 13) or ac == Vector2i(9, 13):
					return tml
	return null


## Resolve the house's door art once in-tree: DOOR_PI layer material -> baked
## leaf + span color. GM fallback = global.PI_BGR2 (NPC_init2:305-308); the
## port's nearest accessible equivalent is any pal_pi==1 layer's material,
## else the scene bgr1 material. Span color = c_to[2] — base_order "WRBGYMKC"
## slot 2 = the "B" column of get_pal_color(pal_rm_curr, DOOR_PI, "B").
func _ensure_door_art() -> void:
	if _door_art_ready or not is_door:
		return
	_door_art_ready = true
	var img := stitch_leaf_image()
	var mat: ShaderMaterial = null
	var host := get_parent()
	var tw = host.get("world") if host != null else null
	var root: Node = tw.get_parent() if tw != null else null
	var layer := _find_door_layer(root)
	if layer != null and layer.material is ShaderMaterial:
		mat = layer.material
	elif root != null:
		# PI_BGR2 fallback: first pal_pi==1 layer, else the bgr1 meta material
		for l in root.get_children():
			if l is TileMapLayer and int((l as TileMapLayer).get_meta("pal_pi", -1)) == 1 \
					and (l as TileMapLayer).material is ShaderMaterial:
				mat = (l as TileMapLayer).material
				break
		if mat == null:
			var m = root.get_meta("bgr1_material") if root.has_meta("bgr1_material") else null
			if m is ShaderMaterial:
				mat = m
	# no material resolved -> keep the leaf OFF (raw W/R/B pixels would be
	# remapped by this CanvasItem's own MOB shader into clothing colors)
	if mat != null:
		_leaf_tex = bake_leaf_texture(img, mat)
		var to_arr: PackedColorArray = mat.get_shader_parameter("c_to")
		if to_arr != null and to_arr.size() > 2:
			_span_color = to_arr[2]


## NPC_draw.gml:29-35, Zelda_draw.gml:7-12: the "?" over someone with a hint not yet heard, at
## x - 4, yt - 7 as they are after the step, so ahead of the picture while they walk. Over the
## open door, behind the body.
func _draw_hint() -> void:
	if hint_num != 0 and RandoData.npc_hints_active():
		var at := hint_at()
		UIFont.draw(self, at.x, at.y, "?")


func hint_at() -> Vector2:
	return Vector2(xl + (WW >> 1) - 4, yt - 7) - position


func _draw() -> void:
	# NPC_0_update.gml:14 can_draw_self = true for the signs and the unseen ones too
	if is_sign or obj_name == "NPC_0":
		_draw_hint()
	if is_sign and _pole_tex != null:
		# NPC_draw sign composite: (hh>>3)-1 pole segments stacked up from the
		# grid-aligned ground line, the board centred on the top segment
		var ph := _pole_tex.get_height()
		var rows := maxi((HH >> 3) - 1, 1)
		var y1 := (((yt + HH) >> 3) << 3) - (rows << 3) + (ph >> 1)
		var mp := SpriteMeta.info("spr_Pole01Segment")
		var mb := SpriteMeta.info("spr_SignBoard01")
		var ax := WW >> 1
		for i in rows:
			draw_texture(_pole_tex,
				Vector2(ax - int(mp[2]), (y1 + ph * i) - yt - int(mp[3])))
		draw_texture(_board_tex, Vector2(ax - int(mb[2]), y1 - yt - int(mb[3])))
		return
	# invisible anchors (NPC_0 ver1, NPC_C): sprite 533 never draws (t7 R2-D7)
	if is_invisible:
		return
	# the door "opens" (NPC_draw_door.gml:13-27), PINNED at the authored door
	# rect — GM draws at door_draw_x/y set ONCE in init2, at DOOR_XL =
	# door_xc-8, DOOR_YT = GROUND_Y-8-32, 16x32 (t7 R2-D1: never rides the NPC).
	# ANY open state draws the full 16x32 SPAN in get_pal_color(pal_rm_curr,
	# DOOR_PI, "B") — the house's own dark tone; door_draw_state_OPEN1 (half
	# open) ADDITIONALLY draws the LEFT half of the TownDoor1 leaf (the knob
	# column) at the RIGHT half of the opening, tinted through DOOR_PI
	# (draw_sprite_part(TownDoor1_SPR, 0,0, DOOR_W>>1,DOOR_H, _xl+8,_yt)).
	if is_door and door_state > 0:
		_ensure_door_art()
		var dx := door_xc - (DOOR_W >> 1) - position.x
		var dy := ground_y - 8 - DOOR_H - position.y
		draw_rect(Rect2(dx, dy, DOOR_W, DOOR_H), _span_color)
		if door_state == 1 and _leaf_tex != null:
			draw_texture_rect_region(_leaf_tex,
				Rect2(dx + 8, dy, DOOR_W >> 1, DOOR_H),
				Rect2(0, 0, DOOR_W >> 1, DOOR_H))
	# inside her house (counter 64..144) no update_EF11 runs and she is not drawn; nor is the
	# keeper but for the cutscene
	if (is_door or obj_name == "NPC_A") and not udp_seen:
		return
	if obj_name != "NPC_0":
		_draw_hint()
	if _tex_a == null:
		draw_rect(Rect2(0, 0, WW, HH), Color(0.9, 0.8, 0.5))
		return
	var p := _pose() if udp_pose.is_empty() else udp_pose
	var tex: Texture2D = p[0]
	var at := Vector2(0, p[1])
	if not _wings.is_empty():                                # NPC_draw.gml:10-28
		var wing: Texture2D = _wings[int(GameObj.gcounter1 & 8 != 0 or cast_timer > 0)]
		_blit(wing, at, false, false)
		_blit(wing, at, true, false)
	_blit(tex, at, p[2], p[3])
	if not _bot_eyes.is_empty():                             # Bot_draw.gml
		_blit(_bot_eyes[int(tex == _tex_b)], at - Vector2(0, 2 if tex == _bot_ball else 0), false, false)


## One picture, mirrored about the middle of its own place.
func _blit(tex: Texture2D, at: Vector2, flip: bool, vflip: bool) -> void:
	if flip or vflip:
		draw_set_transform(Vector2(WW if flip else 0, HH + 2 * at.y if vflip else 0.0), 0.0,
			Vector2(-1 if flip else 1, -1 if vflip else 1))
	draw_texture(tex, _draw_off + at)
	if flip or vflip:
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## The two of Bulblin that hover: "_Moa" and "_Girubokku" in the NPC scripts.
func _flies() -> bool:
	return sprite_key == "Moa" or sprite_key == "Girubokku"


func udp() -> void:
	udp_seen = true
	udp_pose = _pose()
	if cast_timer > 0:                                       # NPC_7_udp.gml: CastSpellSprite_timer--
		cast_timer -= 1


## The udp scripts: [picture, y offset, mirrored, upside down]. The y offset starts at
## DRAW_YOFF 1 (NPC_init1.gml:7).
func _pose() -> Array:
	var c1 := GameObj.gcounter1
	var left := facing < 0
	if is_fairy:                                             # NPC_8_udp.gml
		return [_tex_a if c1 & 4 else _tex_b, 1 + Player.fairy_yoff(3), false, false]
	if is_wizard:                                            # NPC_7_udp.gml
		var zant := sprite_key == "Zant"
		if cast_timer > 0 and _cast_tex != null:
			return [_cast_tex, 1 if zant else -3, zant or left, false]
		return [_tex_a if c1 & 16 else _tex_b, 1 + (Player.fairy_yoff(3) if zant else 0),
			zant or left, false]
	var spd8 := hspd if hspd < 128 else 256 - hspd           # abs8b(hspd)
	var b := walk_frame_b(spd8)
	if sprite_key == "Girubokku":                            # NPC_udp_Girubokku.gml
		return [_tex_b if _talking else _tex_a, 1 - 6, left, false]
	if obj_name == "NPC_A":                                  # NPC_A_udp.gml:4-11, before the fight
		return [_tex_a if counter & 24 else _tex_b, 1, left, false]
	if is_door:                                              # NPC_4_udp.gml
		b = b or (not _talking and door_counter > 0 and door_counter < 32)
		return [_tex_b if b else _tex_a, 1, left, false]
	match sprite_key:                                        # NPC_9_udp.gml
		"Ache":
			return [_tex_a, 1, left, true]
		"Aneru":
			b = c1 & 8 == 0
		"Octorok":
			b = c1 & 16 == 0
		"Moa":
			return [_tex_a, 1, left, c1 & 16 == 0]
		"Bot":                                               # Bot_udp.gml, idle half the time
			if c1 & 128:
				return [_tex_a if c1 & 4 else _tex_b, 1, false, false]
			return [_tex_a if c1 & 24 else _bot_ball, 1, false, false]
	return [_tex_b if b else _tex_a, 1, left, false]


## NPC_draw.gml:51-57: the ferryman's portrait on Bagu's wall, in the room's colours.
func hang_portrait(mat: Material) -> void:
	var pic := Sprite2D.new()
	pic.texture = _load_named("res://assets/enemies/spr_Riverman_portrait_1a_1_0.png")
	pic.material = mat
	pic.show_behind_parent = true
	pic.position = Vector2(((xl + 8) >> 3 << 3) + 48 - xl, ((yt + 17) >> 3 << 3) - 28 - yt)
	add_child(pic)


## NPC_get_sub_sprite_idx.gml:1 — walk frame B only while MOVING, not
## talking, on the GLOBAL half-duty wave: !(g.counter1 & (8 << (abs8b(hspd)
## < 16))) — slow walkers toggle every 16 frames, full-speed every 8.
func walk_frame_b(spd8: int) -> bool:
	return (not _talking) and hspd != 0 \
		and (GameObj.gcounter1 & (16 if spd8 < 16 else 8)) == 0

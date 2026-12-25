# LEFTOVERS PLAN — post-mega-slate small opens (2026-07-10, session 28 tail)

Leader plan of record for the "small leftovers" batch (next-menu item ➋ minus
ENIGMA, which runs as its own solo Opus agent CONCURRENTLY — see FENCES).
Three parallel Opus agents L1/L2/L3, disjoint files, each research→plan-update
→code→verify. Per-item STATUS lines below are ground truth — agents update
their own section.

## CONCURRENCY / FENCES (hard rules)

A solo ENIGMA agent is mid-flight and owns: player.gd, main.gd, ui/*, npc.gd,
game_obj.gd (possible reaction-bit consumer), probe_player.gd, probe_ui.gd,
spells-related data. It has been messaged NOT to edit boss_*.gd,
probe_enemy_ai.gd, probe_palace.gd, eyenocc.gd, save_game.gd, or extractors.
- **L1 owns**: boss_rebonack.gd, boss_shadowlonk.gd, boss_gooma.gd, any NEW
  knight host class, tests/probe_enemy_ai.gd.
- **L2 owns**: scripts/extract_*.py, godot/data/*.json (diff-gated). NO probe
  edits — proposed pins + any broken-literal findings go in the report.
- **L3 owns**: eyenocc.gd, save_game.gd, tests/probe_palace.gd.
- EVERYONE: main.gd / player.gd / npc.gd / game_obj.gd / ui/* = report exact
  patches, do not edit. DEFERRED.md / HANDOFF.md / this file's non-own
  sections = report text. Kill only your own Godot PIDs.

## L1 — boss tail (3 items)

### L1.1 Rebonack dismounted knight boss-death ceremony
Port state: boss_rebonack.gd:218 spawns `EnemyWalker.make("IrKnA", 3)`; its
death = the standard 37f enemy poof. GM: the phase-2 knight is **obj 30**
(RebonackB) — a Boss-chain object whose death runs the full boss ceremony
(127f strobe → 255f explosion shower → key DROP). R1's horse explosion-mirror
(boss_rebonack.gd:156+) mirrors whatever the knight draws, so it scales up
automatically. TASK: read obj 30's GML (resolve via extracted/meta/
objects.json; RebonackB init/update/draw + the shared Boss death scripts),
then give the spawned knuckle the real boss death path — either a dedicated
RebonackKnight host class wrapping the walker brain, or a boss-death flag the
walker honors; pick whichever matches the GML with least invention and cite
it. The key DROP and its landing behavior must be GM-cited. Verify the horse
mirror against the new 255f shower (mirror frame count currently caps at the
poof — R1 report noted the bound).
STATUS: DONE (L1) [suite 7/7 + 3 soaks green] — obj30=Rebonack01B, chain Rebonack01B→Boss(25) so the
boss ceremony (EXPLODE_DELAY1=127 strobe → state_EXPLODE 255f shower → state_DROP)
runs. DROP_ID=0 (GObjData:840): NO item drops — the "key DROP" is the state_DROP
XP phase (dl_XP_DEFAULT[25]=300, +1 quirk for xp==300 && is_ancestor 30 =301,
state_DROP_step:15). New RebonackKnight host (extends EnemyWalker; overrides
death_tick→boss_death_tick + _draw). Horse is_boss=true guards the chain-kill;
mirror gate retargeted dstate==EXPLODE → _boss_explo (shower only,
RebonackA_draw:35). HP_IDX[17]=48 flagged; port kept 16 → LEADER APPLIED 48
(2026-07-11, user GM-fidelity ruling; rebonack_knight.gd set_vitals(48,0),
probe_enemy_ai green).

### L1.2 ShadowLonk duel-path gravity
boss_shadowlonk.gd:170 uses `update_y2(72, 5)`; GM ShadowBoss uses GRAV_ADD 60
/ TERMINAL_VELOCITY 4 everywhere (ShadowBoss_init2.gml:24-25) — the stun path
(:145) already uses 60/4 (R1). TASK: align the duel path to 60/4, re-derive
any jump/hop probe literals FROM GML (never from port output), and update the
sl_ pins if any encoded the 72/5 trajectory.
STATUS: DONE (L1) [suite 7/7 green] — :170 update_y2(72,5)→(60,4). GM ShadowBoss_update_1.gml
:21 runs updateY2(GRAV_ADD,TERMINAL_VELOCITY)=60/4 in BOTH stun+duel paths (init2
:24-25); 72/5 existed nowhere. GM has NO jump (grounded fencer) — the port
mirror-jump vspd=252 is a port approximation, no GML source, not pinned. New sl_
pin: airborne terminal fall = TERMINAL_VELOCITY 4 (not 5). No sl_ pin encoded 72/5.

### L1.3 Gooma SWING view-window gates
Gooma_udp.gml:56-62 gates flail/pose draw on the view window; the port draws
ungated (boss_gooma.gd draw). Previously ruled "moot while arena == view" —
port the gates VERBATIM anyway (behavior-exact standard, cheap), and pin the
moot-ness (a gate expression check at arena==view geometry) so the ruling is
probe-recorded instead of folklore.
STATUS: DONE (L1) [suite 7/7 + soaks green] — ported Gooma_udp:56 (wINwAll body-span-in-view) + :62
(ball-x-in-view) verbatim; gate the SWING flail (ball+chain) draw, DRAWBACK ball
stays ungated (udp:39-53). Port view = pinned arena (viewXL=arena_x-240, viewW=480,
BossDirector). Pin: at arena==view (arena_w=480, boss centred) both gates pass
(moot); at the arena left edge the weapon gate fails (proves it is a real
containment test, not a no-op).

## L2 — W8 extraction riders (3 items, all currently masked in shipped flow)

Diff-gate discipline: predict every JSON delta BEFORE regenerating; a diff
outside the prediction = STOP and report. If a rider turns out to be GM-true
(not an extractor bug), record it, don't "fix" it.

### L2.1 WestA_000 tile ownership (split-family carry)
`tiles["WestA_000"]` is owned by `_MazIs_C0` (rm_data_init_MazIs_A.gml:422 —
same `_Tile_WestA_000` name collision) → music.json maps WestA_000 to
`_Basement01` (GM-true room theme = `_Overworld_Standard`) and a direct
`--scene=WestA_000` boot binds the wrong room. TASK: find the extractor's
tile→room binding rule that lets the MazIs split claim it, fix the ownership
resolution, regen; predicted diffs = music.json WestA_000 row only + whatever
tiles.json/spawns.json rows the re-binding legitimately moves (enumerate them
in the report). Soak `--scene=WestA_000` binds `_WestA_00` + its Zelda spawns.
STATUS: FIXED (2026-07-10). Root: extract_spawns.py (`room_of_tile`) AND
extract_music.py keyed the tile OWNER by file-sort "first wins"; MazIs sorts
before West so `_MazIs_C0` (MazIs_A:422) claimed WestA_000. Fix = prefer the
AREA-MATCHING room (main.gd:2193-2200's own rule), with a mid-stream transfer
when a later match supersedes an earlier borrower (already-collected spawns move
to the borrower's per-room list, never lost). Split-family area-carry untouched.
Diff EXACTLY as predicted: 10 cross-area tiles flip (full census in report),
20 room-spawn relocations, ZERO spawns lost; music.json = ONE row (WestA_000
`_Basement01`->`_Overworld_Standard`); the other 9 borrowers share their home
theme so music is neutral. ow_world.json byte-identical; dungeon_maps.json was
already stale pre-edit and my change is neutral to it (left untouched). Soak:
`--scene=WestA_000` -> final_room=_WestA_00 + Zelda ver1/ver2/ItmC5; MazIs_170
(_MazIs_AA) keeps 7 spawns. Suite 7/7 green, 0 SCRIPT ERROR.

### L2.2 `_WestA_3B00` exit x/spawn_x mis-eval (30/31 vs GM-true 62/63)
W8 traced it to an ev() x0 mis-eval. TASK: reproduce in the extractor,
fix the expression eval, regen; predicted diff = the `_WestA_3B00` row's
x/spawn_x (+ any OTHER rows the same ev() bug bent — census them first and
list every one in the report; if more rows change, each needs a GML citation).
Check whether any probe pin encoded the wrong 30/31 (W8's ge_ pins pinned the
teleport behavior, not the raw x — verify) — a broken pin here means the pin
literal was derived from bad data: report it, with the GM-true value, for the
leader to re-pin.
STATUS: FIXED (2026-07-10). Root (NOT literally "x0" the var — x0 is correct):
`clm3 = (x0 - (sprite_get_width(spr_Placement_16x32) >> 1)) >> 3` (West_A:1211)
was SKIPPED by the assignment handler's `\w\(` function-call guard, so clm3 stayed
STALE at 31 (x=clm3-1=30, spawn_x=clm3=31). Fix = ev() now folds
sprite_get_width/height(spr_NAME) via a sprite-dim table; clm3 = (512-8)>>3 = 63
-> x=62, spawn_x=63. clm3=63 is consumed only by West_A:1213 (West_A:1254 sets
clm3=16 before its next use) so NO leak. Census of the SAME bug class (function-
call-assignment guard), all cited in report: (a) Palc_H:217-218 clms3/rows3 via
sprite_get_*(g.Ganon1_SPRITE1 = sprite 624 spr_Moai_1a 64x136; g_Create:1949) ->
Ganon arena spawn PalcH_064 x=-768 — NOT fixed (runtime-global handle + quest-2,
OUT of scope); (b) 4 abs() sites (East_A:2612/MazIs_A:688/MazIs_A_2:272,408) ->
+2 transitive leaks = 6 exit-h rows — NOT fixed (felt exit-geometry, own gated
slice). No probe pinned raw 30/31: the gn3_ pins (probe_enemy_ai) pin the goto
NAME `_WestA_3B00`, `_WestA_3B.tile`, `_WestA_00.exits[1].goto` — all unchanged;
probe_enemy_ai still passes. NO re-pin needed. Proposed lock-pins in report.

### L2.3 `_WestA_3B` L/R exits `goto: null`
TASK: read the authored data_exit rows for `_WestA_3B` in the GML — if GM
authors real targets, heal the extraction (predicted diff = those two rows);
if GM genuinely leaves them targetless (plausible for the credits room),
record GM-TRUE in the report and change nothing.
STATUS: FIXED (GM authors real targets, 2026-07-10). West_A:1216-1217 author
`_val + EXR0_` / `_val + EXL0_`, where `_val = string_copy(_exit,
string_length(_exit) - 3, 2)` = "00" (West_A:1215, _exit="_WestA_0000"). That
line was SKIPPED (function-call rhs) so `_val` was untracked -> both gotos came
out null. Fix = extract_spawns.py now folds string_length(VAR) in ev() and
resolves `_val = string_copy(...)` as a GM 1-indexed substring. Healed: exit
num32 (LEFT) goto -> `_WestA_0010`, exit num16 (RIGHT) goto -> `_WestA_0020`
(both real exits of the North Palace `_WestA_00`). Only West_A:1215 uses
string_copy game-wide, so exactly these two rows change. NOT a targetless credits
room. Note (felt/eyeball): the ending room's L/R exits are now live doors to the
North Palace — verify vs GM (player is likely cutscene-locked during the ending).

## L3 — plumbing smalls (3 items)

### L3.1 R2's complex probe pins (Talo chain / NPC_2 gag / tablet clue)
R2 shipped the behaviors (functionally verified 38/38 in a deleted throwaway
harness) but its promised pin code is NOT in its plan doc — see the leader
addendum at the end of notes/residue/RESIDUE_R2_TOWNS_PLAN.md, which carries
the report's sketch. TASK: author the pins properly in probe_palace.gd (a
"== R2 town pins ==" section) against npc.gd's REAL API (verified to exist:
`_caught_obj` :124, `_talo_state` :130, `_pick_ver()` :1133, ItemPickup
`scene_key/spawn_i/dropped`): (a) the Talo BOOK catch→give→state-2 chain
incl. the original-consumed-key carry, (b) the NPC_2 gag literals (town gate,
RandomOG[2]<103 threshold, Ache IDLE_Y=((yt>>8)<<8)+64, blue/one-hit, cap 6)
driven via a fake host + forced GmRandom state, (c) the tablet clue
composition (bits [1,8,2,16] → "PROTECT<FAIRY<JUMP<FIRE" per
g_Create.gml:1850-1867 + generate_spell_sequences join). READ npc.gd freely;
do NOT edit it (ENIGMA may be editing its teach path) — if a pin is
impossible without an npc.gd hook, report the patch instead.
STATUS: DONE (2026-07-10). Pins authored in tests/probe_palace.gd new
"== R2 town pins ==" section (`_r2_town_pins`, +21 checks) against npc.gd's
real API — no npc.gd hook needed. (a) Talo catch→give→state-2 incl. the
original-consumed-row carry (rebuilt ItemPickup keeps `_caught_scene`/`_i`).
(b) NPC_2 gag via a `GagHostStub` fake host + forced GmRandom register
(`_gag_force_rand`) + forced `NPC._music_rooms` town: Saria/Darunia gate,
RandomOG[2]<103, even-RandomOG[3]→Bot, cap 6, PI_MOB_BLU, Ache
IDLE_Y=((yt>>8)<<8)+64=320 (update_Dialogue.gml:727 — the gag OVERRIDES
Ache_init2:20's `(yt>>3)<<3`), Bot vspd=229 (init_vars_Bot.gml:13). (c) tablet
clue [1,8,2,16] → "PROTECT<FAIRY<JUMP<FIRE" (g_Create:1850-1867 names,
generate_spell_sequences:72-82 '<'-join) + THUNDER fallback. Suite 7/7 green;
palace 490/490 (all execute).

### L3.2 Eyenocc cross-save persistence
eyenocc.gd:42-44 TODO: `_progress` is a session static keyed "scene#i"; GM
persists via f.dm_quests (Eyenocc_init2 — read the GML for the EXACT quest-key
format; do not invent one). TASK: persist through SaveGame's quests map with
the GM key, load in make()/init, keep the static as the in-session cache;
save-file migration if needed (3-slot model, save_game.gd precedent);
pins: quest-key round-trip + resume-at-sequence_num.
STATUS: DONE (2026-07-10). GM key = f.dm_quests[dk_spawn+"_Sequence_Num"] =
a VALUE (the packed sequence_num), written Eyenocc_update.gml:26-29, read back
Eyenocc_init2.gml:34. The boolean `quests` SET can't carry it, so added a new
valued map `SaveGame.eyenocc` ("<scene>:<idx>" → int) + set/get_eyenocc_seq +
save/load serialization (additive key, no SAVE_VERSION bump). eyenocc.gd:
make() seeds the static cache from SaveGame; the advance writes both (static +
SaveGame). Pins (+8, `_l3_eyenocc_pins`): key round-trip, disk save/load
survival, resume-at-sequence (place_px), write-through. Suite 7/7 green;
MazIs_143/158 Eyenocc-room soaks clean.

### L3.3 Enemies tick during dialogue (GM-true restore) — REPORTED PATCH ONLY
GM ticks the whole sim under DIALOGUE (g_Step.gml:122-153); the port freezes
enemies (conscious deviation, DEFERRED §Towns — the NPC_2 gag can now park a
frozen Ache/Bot mid-box). R2's report already sketched the change: in main.gd
`_tick_side_scroll`'s `if DialogueBox.is_open:` branch, tick all live
"enemies" members instead of NPCs only. TASK: derive the EXACT GM tick set
(g_Step:122-153 — what updates and what doesn't during dialogue; pc_lock
semantics), write the main.gd patch as report text (main.gd is fenced —
ENIGMA owns it), plus the DEFERRED closure text. Risk note for the report:
enemies can hit Link mid-box — that is GM-true.
STATUS: PATCH REPORTED (2026-07-10; main.gd fenced — ENIGMA owns it). GM tick
set derived from the EXTRACTED g_Step.gml:76-92 (only 97 lines — the plan's
"122-153" is ZALiA-src numbering): `_GUI_CONDITION` = gui_state ∈ {NONE,
DIALOGUE1, DIALOGUE2, DIALOGUE3}; under it g_Step runs update_game_timers +
update_og_rand (:79-80) AND g_Step_A2 (:92) → which runs update_GameObjectMgr
(the enemy/projectile pump, gated on `global.pc.state`). The PC's brain still
ticks but is fully masked by pc_lock=PC_LOCK_ALL (NPC_activate_dialogue.gml:3)
— so the port's existing full-PC-freeze is behavior-equal; the only delta is
enemy ticking. FELT change (enemies can hit Link mid-box, GM-true) → user
playtest gate before the leader applies it.

LEADER-STASHED PATCH (verbatim from the L3 report; apply to main.gd's
`_tick_side_scroll` `if DialogueBox.is_open:` branch — match by content, the
line numbers drift):
OLD:
```gdscript
		# GM freezes ONLY the PC (pc_lock) -- NPCs keep updating while the box
		# is up: the NPC_4 greet timer counts down and arms the walk-to-door
		# DURING the dialogue (NPC_4_update:9-18). The old full-world freeze
		# swallowed the greet, so service ladies never began their ceremony
		# (t7 R2-D6). Enemies stay frozen (conservative; towns have none).
		for e in get_tree().get_nodes_in_group("enemies"):
			if e is NPC and is_instance_valid(e):
				(e as NPC).tick(player)
```
NEW:
```gdscript
		# GM freezes ONLY the PC (pc_lock = PC_LOCK_ALL, NPC_activate_dialogue.gml:3)
		# -- the whole sim keeps running under the DIALOGUE1/2/3 gui states:
		# g_Step.gml:76-92 (extracted) runs update_game_timers + update_og_rand and
		# g_Step_A2(), which calls update_GameObjectMgr (the enemy/projectile pump)
		# whenever gui_state is NONE or DIALOGUE1/2/3. So every live "enemies" member
		# ticks, exactly like the live-play branch below -- NPC greet timers arm
		# mid-box (NPC_4_update:9-18) AND real enemies keep moving and can strike the
		# (pc_lock-frozen) Link.
		for e in get_tree().get_nodes_in_group("enemies"):
			if is_instance_valid(e):
				e.tick(player)
```

## L4 — visual crumbs (PLANNED 2026-07-10 late — **NOT DISPATCHED**)

USER REVERSAL: the playtest gate on these two was lifted ("changed my mind").
Planned by the leader with a fresh data census; **dispatch is GATED on (a) the
ENIGMA agent completing (it owns both write sites: main.gd + npc.gd) and (b)
the L1-L3 wave being integrated (probe files stable)**. One agent, model =
user's call at dispatch time. No code before then.

### L4.1 Authored NPC spawn palettes (the real, bigger version)
CENSUS (leader, 2026-07-10, spawns.json): 131 NPC rows game-wide; **102 carry
an authored `pal`** across 58 rooms — mob-class ORG 8 / RED 28 / BLU 4 /
PUR 34 (74 rows) **plus scene-class BGR2 2 / BGR3 10 / BGR4 16 (28 rows)**.
Port today: npc.gd:294 ignores all of it — palette = the CHAR_PAL letter-guess
table + hash fallback (only Riverman/Ache/Bot/Triforce-Keeper ride authored
values via CHAR_DIRECT special-cases).
R2's sketched patch (RESIDUE_R2_TOWNS_PLAN.md) is INSUFFICIENT: it threads
only `["ORG","RED","BLU","PUR"]` and would skip the 28 scene-class rows.
PLAN, two tiers:
- **Tier A — thread every authored pal**: main.gd `_populate_spawns` NPC
  branch passes `s.pal` through; npc.gd applies it — mob classes via
  `apply_mob_palette` / `Palette.mob_material`, BGR classes via the scene
  material path (**precedent = zelda.gd's PI_BGR3 scene material**, W8; also
  `Palette.layer_material(table, pi, order)`). Verify GM precedence first:
  read the NPC create path (NPC_init2 / GameObjectData_Create / data_go_prop2
  + a sample rm_data_init `_PI...` row) to confirm spawn-`_PI` overrides the
  object default — cite it.
- **Tier B — replace the CHAR_PAL fallback for the 29 no-pal rows**: GM's
  default for those comes from the NPC object's own data row
  (GameObjectData_Create / data_go_prop2 `_PI` default), not from a
  letter-keyed guess. Derive the per-object defaults from GML and retire
  CHAR_PAL/hash entirely. If GM's default genuinely varies by sprite letter
  somewhere, cite it; otherwise the guess table dies.
- REPORT REQUIREMENT: a before/after color table for all 58 rooms' rows (obj,
  room, letter, old CHAR_PAL guess → new authored/default palette) so the
  playtest can eyeball per-room; pins = palette-application checks with
  GML-derived expectations (e.g. an authored-BGR3 row lands the scene
  material, a no-pal row lands the object default).
- Eyeball sample: TownA_000-012 street rows + EastA_075 (the authored-pal
  town spread).
STATUS: DONE (L4, 2026-07-11) [suite 7/7 + 5 soaks green, ZERO SCRIPT ERROR].
GML precedence PROVEN: GameObject_create.gml :39 create_3a -> :128 init2 ->
:136 explicit arg; create_3a:11-15 spawn _pal_idx wins with `exit` over
:16-19 object default (data_go_prop2:73-76). Sprite letter NEVER picks a
palette (NPC_get_init_sprite reads only _Sprite_Datakey) -> CHAR_PAL + hash
fallback RETIRED for npc.gd OBJ_PAL_DEFAULT (verbatim GameObjectData_Create
:677-766 table) + apply_gm_palette ladder (NPC_6 init2-PUR override wins,
NPC_init2:215-218; authored mob class; authored BGRn -> scene_pal marker,
main.gd threads the room bgrN_material meta after make — zelda.gd precedent;
else object default; dungeon flag rides GameObj.dungeon_scene). scene_loader
now also bakes a bgr2_material meta. Census re-verified 134 rows (131 + 3
Zelda) / 102 authored / 58 rooms — exact match with the leader numbers. 121
rows change vs the old guess (visible: 26 signs RED-mob -> scene BGR2/3/4
per NPC_draw:28-42 palidx; 9 wizards PUR->ORG :717; 7 save-ladies RED->BLU
:704; Tony master ORG->PUR; ~40 townsfolk robe fixes). Pins: +10 l4_ checks
in probe_palace (_l4_npc_palette_pins — ladder + defaults + sign data rows).
Spawner_NPC path verified GM-exact already (TOWNSFOLK_PAL =
Spawner_NPC_update:57/81/105/129). Residues in the L4 report: PAL_NPC_PUR4
master variant + _EastA_25 "_Palette"+PAL_NPC_BLU1 string swap (East_A:569)
not modeled (class-level only); TownA_075 _MOBLN forced sprite 415 art gap
(pre-existing, art not palette).

### L4.2 EastA_022 Tyell disguise-brick tint (authored BGR2)
CENSUS (leader, 2026-07-10): 40 Tyell rows — PalcG_031/035 author **BGR1**
(the port's room-BGR1 material is coincidentally exact there), EastA_022's
**14 rows author BGR2** and currently draw wrong (enemy_tyell.gd rides the
room bgr1_material by FallingBlock convention — R1 report patch B).
PLAN: thread `str(s.get("pal",""))` at the main.gd Tyell dispatch (:3505
region) into EnemyTyell (make param or setter); enemy_tyell selects the
BGR2-mapped material when authored (build the bgr2 variant alongside the
existing per-room `bgr1_material` meta at the same main.gd site — the
Ganon3 dispatch shows the meta pattern). OPEN MECHANIC QUESTION for the
agent (cite, don't guess): whether GM's disguise TILE (the write_tile 160
art on the runtime layer) inherits the LAYER palette or the object's `_PI` —
Tyell_init2/Tyell_draw + tile_change_1a decide whether the fix must recolor
the tile write, the enemy draw, or both. The 3-frame crumble + hole must
stay consistent with whichever answer the GML gives.
- Pins: EastA_022 row → BGR2 material selected; PalcG rows → unchanged
  BGR1 (regression).
- Eyeball: EastA_022 waterfall room — bricks indistinguishable from the wall
  they sit in; PalcG_031/035 unchanged.
STATUS: DONE (L4, 2026-07-11) [suite 7/7 + soaks green; EastA_022 live-soak
= 14/14 disguises relocated to the BGR2 layer, PalcG_031 = 0 relocations].
Mechanic question ANSWERED from GML: the disguise TILE inherits the LAYER
palette (tile_change_1a:44-52 tile_add_ carries no palette; per-depth swap
scene_enter_add_tiles:154-163/239-242) at DEPTH_BG (Tyell_init1:3 default
128; "_Data01" spawn override Tyell_init2:10-27 — EastA_022 authors
_Data01144 = layer BG02 = "BG0202" = column 2 = BGR2; PalcG has no BG01
layer so depth 128 keeps the dm_depth_pi BGR1 default, p_init:689-705); the
enemy DRAW (fly + 3-frame crumble) uses the OBJECT palidx (Tyell_draw:21
pal_swap_set) = the authored _PI (East_A:1500-1517 PI_BGR2 / Palc_G:732+
:1008 PI_BGR1). Both sides agree in every authored room -> the port keys
BOTH off the authored pal: EnemyTyell.make(ver, pal) + resolve_pal_material
(room bgrN meta; DEFAULT_PAL BGR3 = object row PIg, GameObjectData:1312-13)
sets the self-draw material AND relocates the 4 disguise cells off the
shared bgr1 runtime layer onto a per-palette sibling layer (smash_block's
all-TileMapLayer erase sweep + _clear_disguise keep break/launch semantics).
Pins: +7 ty_ checks in probe_enemy_ai (_l4_tyell_palette_checks, APPENDED
LAST — EnemyTyell.make rolls shared randi(); mid-stream insertion shifted
the seeded gn3_ cameo checks, caught + moved). Residue: the glove-smash
crumble (TileWorld ANIM 160) still plays bgr1-tinted on the shared runtime
layer (GM: depth-144 BGR2); the _Data01 depth is a palette proxy, not a
layer choice — exact for all 40 shipped rows.

## EXCLUDED from this batch (with reasons)
- ~~Authored-NPC-palette crumb + EastA_022 brick-tint crumb~~ **REVERSED by
  the user (2026-07-10 late) → planned as §L4 above, dispatch-gated.**
- **Halloween NPC_2 gag arm**: needs an `is_hostile` no-contact-damage lever
  on game_obj.gd — game_obj is in ENIGMA's possible blast radius (reaction
  bits), it's cosmetic, and it's Oct-31-only. Next batch.
- **GM global-frame anim sync (g.counter1)**: cosmetic and cross-cutting
  (every enemy file) — belongs to the architecture endgame, not a leftover.

## GATES (each agent)
--headless --import after any class_name file; FULL canonical-7 suite green
with ZERO "SCRIPT ERROR" lines (probe_batch4 no longer exists — folded);
soaks for anything touched live; report = per-item verdicts, citations,
patches for fenced files, DEFERRED.md text, suite/soak results, eyeball list.
Leader integrates, applies patches, runs the grand gate, updates the ledger.

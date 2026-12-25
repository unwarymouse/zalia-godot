# MEGA SLATE — five campaigns, plan of record

**Session 28 (2026-07-10).** User directive: execute all five menu items
(audio / beatable-start-to-finish / polish bundle / OW tail / extractor v2)
on FABLE sub-agents. Research COMPLETE (6 Fable agents, leader-verified
keystone claims). Ground truth (this plan cites, never duplicates):

- `notes/unported_mechanics/RESEARCH_AUDIO.md` (22 missing files of 79; 2
  broken keys; keepalive/fire mechanisms; extractor design)
- `notes/unported_mechanics/RESEARCH_TITLE_FILESELECT.md` (boot chain, 3-slot
  FileSelect, REGISTER grid, continue rule, options registry)
- `notes/unported_mechanics/RESEARCH_GANON_FORMS.md` (4 spawns / 4 PalcH
  scenes chained by quest flags; 5 phases; damage-immune Ganon1;
  crystal-wall Ganon2; skull/fire Ganon3; GameEnd handoff)
- `notes/unported_mechanics/RESEARCH_OW_TAIL.md` (bait aim-only; boots 411
  authored cells — PORT DEFECT: ocean-crossing today; hammer ladder incl.
  New-Kasuto reveal + boulder circle; fall scenes EXIST; View&2 = 28 scenes)
- `notes/unported_mechanics/RESEARCH_POLISH_BUNDLE.md` (11 items; premise
  corrections: PBag counter DOESN'T EXIST in GM — close it; only
  Helmethead/Gooma still have invented gravity; wizard teleport ships case 2;
  SpRoA = 11 rows authored at (0,0))
- `notes/unported_mechanics/RESEARCH_EXTRACTOR_V2.md` (combat.json +52/-0
  objects, 41 corrected; exit open-flags CLOSED; 62 type:null exits + 11 DEAD
  cross-area doors incl. the Great-Palace connector `_EastA_6500→_PalcH_600`;
  ver-4 waterfall viable, no liquid model needed)

Scope fences: **Anarkhya EXCLUDED** (pending user ruling). Randomizer /
quest 2 / TownB / cucco-house content OUT as ever (hammer reveals the
`_EastA_70` house — the REVEAL ships, the house content doesn't).

Standing rules: GML literals verbatim + cited; probe literals GML-derived
(a failing pin after combat.json regeneration = re-derive from GML, never
from port output); full 7-probe suite at every wave boundary (leader);
extractor changes DIFF-GATED to their predicted deltas; `--headless
--import` after new class_name files; kill only own Godot PIDs; eyeball
list per wave. ONE main.gd owner per wave — everyone else reports patches.

## Coding waves

### W1 — Extractor v2 (solo agent; owns main.gd + scripts/*.py + data)
Per RESEARCH_EXTRACTOR_V2: (1) extract_combat.py sequential-parse fix
(predicted diff: +52 objects, 41 corrected/63 version-rows, 4 fake versions
removed — DIFF-GATE against the doc's row predictions; mod-default
last-write-wins: Ra hp 15, StalA react_sword 247); migrate the session-27
hardcodes to json reads (SpikeTrapA/FallingBlock keep their two GML-cited
runtime area-overrides in code); reconcile any probe pins that referenced
old values (GML re-derivation only). (2) Exit-type token map (etA1/etA4/
etB2/etB3 → the 62 type:null rows) + the 2 `ev()` unary-minus fixes
(predicted: exactly 2 replacement exit rows) + wire the 11 dead cross-area
doors in main.gd routing — **the Great-Palace connector is
progression-critical**. (3) DEFERRED closures: exit open-flag census item
(CLOSED — 153 vs 151 reconciles; 2 TownB out-of-scope).

### W2 — Audio ∥ Polish-A (two agents, disjoint)
**Audio** (owns main.gd this wave + game_audio.gd + assets + data/audio_
themes.json + dialogue_box.gd + item_pickup.gd + probe_services): NEW
scripts/extract_sounds.py (Audio_Create parse → themes regen + copy-if-
absent + SOUND_GAP_REPORT; mind the `var _theme =` regex trap); ship the
22 missing files; fix the 2 broken keys (`_GannonLaugh` theme row;
challenge_secret's raw `_Cast_Spell_Default` — that file is fair game);
keepalive + fire-service APIs in game_audio (GM never stream-loops);
wire the unwired one-shots EXCEPT those living in W2-Polish/W3+ owned
files (report a handoff list for boss-roar etc.).
**Polish-A** (NO main.gd; owns enemy_emplace.gd, spike_trap_d.gd,
game_obj.gd+item drop-fall path, tile_world.gd, npc.gd, probe_enemy_ai +
probe_palace): Zora/Aruroda 64f pace windows w/ the facing-asymmetric ±1
quirk + grav 2; SpikeTrapD `_SubState` phase (2=ATTACKING/1=COOLDOWN) +
`_Attack_Duration60`=96f; item-drop fall = +1 vspd byte/f (1/16 px/f²) +
landing bounce $F0/$F7 (PBags exempt); BREAK__03/168 regen ANIM_SEQ (cues
1/2/10/18/146/154/159/160, 7a↔1a tileset swap; EastA_138+TownA_111); town
door-leaf stitch (ts_Man_made_1a_WRB $D8/$D9 2×4 + DOOR_PI "B" tint via
Palette) replacing the dark span; healer gradual drain (reuse the shipped
restore_fairy/level_up drain); DEFERRED: CLOSE the PBag-counter item
(premise wrong — GM has no such counter; port already matches).

### W3 — OW tail ∥ Polish-B (two agents)
**OW tail** (owns main.gd + ow_player.gd + ow_monster.gd + extract_ow_*.py
+ ow data + probe_overworld): View&2 centre-lock (28 scenes; 512-wide
crop rule); boots fix (type-2 = the 411 `dg_ChangeTiles_Boots` members —
kills the ocean exploit; BTI sparkle VER 2); bait (aim-only fuse model,
VER=2 blob homing); fall scenes (7 OW `_Fall_04` cells + the ~47 fall-typed
exits W1 just typed; 109f striped transition); hammer ladder (Jump-while-
still; New-Kasuto reveal; forest house reveal; 18 boulders + 2 fall-holes;
boulder circle w/ save-shuffled order + persistent hole; transit resets).
**Polish-B** (owns boss_*.gd + enemy_caster.gd + spawner.gd; main.gd
offset diffs REPORTED to leader): boss anchor audit per the doc (Thunderbird
raw-Y + off-view X; Rebonack −2; Gooma raw; Carock ground-scan−48;
Helmethead ground-scan−32 + DELETE its invented gravity, ditto Gooma;
Boss_init_2b side-flip for every boss incl. Horsehead); per-area stat
overrides (Ache TownA full row + EastA, Deeler, Moa, Bago); wizard/Mago
teleport case-2 window; Spawner_Rock edge-stream (11 rows, 1.0 px/f, 32f).

### W4 — Title/FileSelect ∥ Challenges ver-2/4 (two agents)
**Title lane** (owns main.gd Mode FSM + ui/* + menu_director.gd +
save_game.gd + death_screen.gd + probe_ui): Mode {TITLE, FILE_SELECT};
title screen (logo 718/sword 719/© 663, stars, crawl 1px/4f); FileSelect
3 slots → user://save_<n>.json (+migration), slot cards, REGISTER 4×11
grid (the "ZELDA"→quest-2 seam stays fenced: name accepted, seam no-op),
ELIMINATE; goto_title() per goto_title_rm; the GM continue rule
(palace-entrance / save-town / West start) into death_refresh/Continue;
Options menu (in-scope rows only; wire ScreenShake_user_pref to the
waiting BossDirector static); --scene=/HOME_SCENE fast paths skip title.
**Challenges** (owns challenge_switch.gd + a new block-config file +
probe_palace): BlockConfiguration ver-2 (break_tiles 11×8 shape-match
isVal 160/168 + BlckB chain-release fall) + SwitchB ver-4 waterfall
(delete-layer + parametric rect recede; burnable coupling deferred).

### W5-W7 — Ganon endgame (sequential, per RESEARCH_GANON_FORMS phases)
W5 = Phase 1 chain skeleton (quest flags, 4-scene wiring, vitals, NO
gates/camera-pin — GM excludes object 36; fix the current frame_gate
deviation) + Phase 2 Ganon1 (SUMMON ritual — reads the shipped
spell_history! — bottle gate, ground-pound floor layers 5/4/3, block-door
seal). W6 = Phase 3 Ganon2 (wall advance 32→72 subpx/f, crystal weak point
9 hits, slots, crush). W7 = Phase 4 Ganon3 (slime+skull rounds, fire-grid,
THUNDER/ENIGMA/FIRE hooks, ProjRain) + Phase 5 (ceremonies, `_GameClear`,
forced door → `_WestA_3B`; GameEnd cutscene itself = follow-up slice,
documented). Corrections to apply: Ganon2 XP 1000; spawns.json Ganon1
x=−768 broken eval (derive at runtime); music comes from W2's extractor.

**SCOPE RULING (user, 2026-07-10, after W5's finding):** the Ganon chain is
quest-2-only in GM (bottle/blood unobtainable in quest 1; quest 1 ends at
ShadowBoss → Triforce ceremony → game_end_state=1,
`Cutscene_ShadowBoss_2_update.gml:217-300`). User ruled: **BUILD W6/W7
anyway** (GM-faithful, reachability stays quest-2-gated/debug-seam — no
quest-1 deviation), and **W8 implements the QUEST-1 ceremony + credits
FIRST**, plus the Ganon3 forced-door handoff since the fights exist.

### W8 — GameEnd / credits (user-approved 2026-07-10; final wave)
`Cutscene_GameEnd_1B` at `_WestA_3B` (North Castle): the Zelda-wake/kiss/
Triforce/credits sequence Ganon Phase 5 hands off to via the forced door
(`g.game_end_state = 1`). Research slice first (read the Cutscene_GameEnd_*
scripts fully — RESEARCH_GANON_FORMS.md flags it as a follow-up; note
`Cutscene_GameEnd_1B_update.gml:799` reads f.level_atk), then code: the
cutscene node, credits presentation, post-credits state (save? title?).
This makes the port FINISHABLE, not just beatable.

## Verification
Leader runs the full 7-probe suite + soaks at every wave boundary; agents
run their owned probes only. Zero-SCRIPT-ERROR standard holds. Eyeball
lists accumulate into the final HANDOFF banner.

## STATUS
- Research: DONE (2026-07-10, 6 Fable agents)
- W1 extractor v2: DONE (2026-07-10 — combat.json +52/41/63 diff-gated exact; exits +2 rows/62 typed +1 investigated rider (`_PalcH_540` x 52→−128 stale-`clm3` heal, Palc_H.gml:158-162); the 11 dead cross-area doors routed via `type & 240` (PC_update_1c:208), `_EastA_6500↔_PalcH_600` soak-proven both ways; hardcodes→json reads; Octorok respawn re-pinned 3→2 (GObjData:1248); suite 7/7 + 3 soaks green)
- W2 audio: DONE (2026-07-10 — extract_sounds.py NEW, audio_themes.json script-owned 89 rows, the predicted 22 missing files shipped EXACTLY + 3 location copies into assets/music; extract_music mus0/dungeon_num fix (PalcA..H → _Dungeon1..8, PalcZ off battle music) + `var _theme` regex + boss/ContinueSave CODE_TRIGGERED; GameAudio keepalive/fire-service/low-HP mechanisms + one-per-asset SFX restart; _GannonLaugh + challenge_secret raw-key fixed; _Encounter_Leave/_StabItem/_GetItem02/fairy-fly wired; dialogue-advance chord = PREMISE CORRECTED (GM page advance is silent; the chord is Hylian-translation-only, update_Dialogue.gml:569-575 — deferred with the Hylian mechanic); 19 aud_ pins in probe_services; probe_services+ui+load_all+player green, TownA_000 600f soak clean; handoff list (fire/whirl call sites in other waves' files, boss music/roar, ContinueSave music, fall-scene sound) → DEFERRED.md Audio section)
- W2 polish-A: DONE (2026-07-10 — Zora/Aruroda Enemy_update_2 64f pace windows w/ the ±1-truthiness facing-asymmetric bytes ($08/$EF fwd/back facing +1; $0F/$F8 inverted facing −1) + Enemy_update_3 grav 2; SpikeTrapD `_SubState` 2/1 boot phases + authored `_Cooldown/_Attack_Duration` (MazIs 96f, was 64); item-drop fall = GameObj.DropFall child rider, Item_update_vertical byte-verbatim (+1 vspd/f, $F0/$F7 bounce, PBag exempt — item_pickup.gd untouched); BREAK__03/168 regen ANIM_SEQ cues 2/10/18/146/154/159/160 + per-frame tileset field (7a↔1a) + smash_block 168 branch; TownDoor1 leaf stitched from 1a_WRB $D8/$D9 + DOOR_PI layer-scan tint replacing the near-black span; healer gradual StatRestore drain (+2 hp odd / +2 mp even, _CursorSpellMenu, drains through+past the box) — instant house_service set gone; PBag-counter DEFERRED item CLOSED (premise wrong, GM has no such counter). 14 pol_ pins probe_enemy_ai + 41 pol_ pins probe_palace; suite 7/7 green, 0 SCRIPT ERRORs; soaks EastA_000/MazIs_162/EastA_138/TownA_004/TownA_111 clean)
- W3 OW tail: DONE (2026-07-10 — View&2 centre-lock (`Main.view_pin_x` = g_Room_Start:1149-1156 verbatim, consumed in `_swap`: 28 flagged scenes + EVERY 512-wide room crops 16px/side); boots fix (type-2 = the 410 solid `dg_ChangeTiles_Boots` members, extract_ow_tsrc.py diff-gate {0:7981,1:57145,2:410} — the 411th authored cell $8996 is already-walkable land kept type 0 w/ art repaint, GML-justified deviation from the plan's "411"; ocean exploit CLOSED) + BTI sparkle VER 2 verbatim (`ow_sparkle.gd`; doc corrections: block NOT flute-gated, BTI_DURATION4/5=$6C/$8C); bait aim-only (fuse 2 init/3±1 reset, drop 1-behind 256f, meat-side spawns, VER-2 wander + valve OFF while down, meat draw PI_MOB_ORG; flute gate added to the port's enc updates per enc_*_update:4); fall scenes (`fall_scene.gd` 109f striped overlay + damage-pose PC/shadow, `_FallScene_Sound` wired — closes the W2 audio handoff item; 7 OW `_CutScene` cells via NEW extract_ow_hammer.py + the 43 W1-typed exits incl. `_EastA_6500`; elevator/encounter suppression); hammer ladder (`ow_player._hammer`: New-Kasuto $95B8→$0472, `_EastA_70` house reveal-only, forest $30→grass, 18 boulders w/ 2 `_Fall_04` holes, Boulder Circle SaveGame-shuffled order + persistent $C13E hole re-applied per OW entry; `ow_reset_session` generalizes the flute transit-reset choke point). probe_overworld 149 OK (~45 owt_ pins) + services/ui green; OW + View&2 + fall soaks clean)
- W3 polish-B: DONE (2026-07-10 — boss anchor audit: every boss re-anchored per its init2 GML via `anchor_spawn` + shared `BossDirector.init_2b_xc/prepare_arena/init2_ground_y` (Boss_init_2b side-flip for ALL bosses incl. Horsehead; Helmethead ground-snap −32 + gravity DELETED, Gooma raw + gravity DELETED, Rebonack ±40/face-centre/−2, Carock ground-scan −48 + ver-2 far-side column, Thunderbird arena_x±272 off-view fly-in; Barba HIDE verified); BONUS soak-caught fix: `_compute_arena` rewritten GM-exact (Boss_init_2.gml:13-29 ceiling-row wall scan — the old feet-row heuristic COLLAPSED Helmethead's PalcB_016 arena to 16px; now xl=160/xr=608, soak-proven); per-area stat overrides (Ache TownA/EastA, Deeler EastA v1/v2, Moa v2 TownA, Bago WestA) as family set_combat overrides; wizard case-2 + Mago ADJ1/ADJ3 teleports GML-exact; SpRoA rock_stream kind (32f, cap 4, view-edge, dl_YOFF+3, 1.0 px/f); audio handoffs: _ShadowBoss01 battle theme, player_flame fire_request, Blooby SND_STEP_1A via new GameAudio.play_file, boss-roar item CLOSED (mod_BossRoar ships 0 — premise corrected; Ganon3's own roar → W7), boomerang-whirl patch reported (projectile.gd unowned). 35 polb_ pins green in probe_enemy_ai + probe_services green. **LEADER: 4 main.gd dispatch patches required** (Thunderbird/Gooma/Rebonack/Carock raw-anchor lines — in the polish-B agent report; until applied those 3 bosses keep the old hand offsets and, gravity now deleted, Gooma/Rebonack pre-patch FLOAT by 32/16px))
- W4 title: DONE (2026-07-10 — Mode {TITLE, FILE_SELECT} + boot splash (7f $747474→blk, obj_start_Step:4-11) + `goto_title()` (goto_title_rm verbatim; DeathScreen SAVE&QUIT/QUIT-ONLY finally work); `ui/title_screen.gd` (25-star sky + GM surface-copy tiling as point transforms, shooting star 24×(+3,+2)@4f re-arm ctr 364, crawl 1px/4f w/ counter $100 + SCROLL2_DELAY 8, `_Title_00` terrain via SceneLoader, logo 718 / sword 719 PI_MOB_ORG / © 663, loop re-sync = frame counting off the OGG lengths — DOCUMENTED DEVIATION from GM's silent timing stream); `ui/file_select.gd` (MAIN/REGISTER/ELIMINATE, exact cue table 8-4-13-5-4 / 9-5-14-6-5 / 2-10-2-2 / room-8, 4×11 44-wrap ?-skip char grid, fairy 665/666 + doll 667 + quest-icon 668 slot cards, RANDO row grey no-op FENCE, "ZELDA"→quest_num 2 card-only seam, NextLife cues 2/5/6/121; SELECT=Shift port mapping); SaveGame slot axis user://save_1..3.json + one-time save.json→slot-1 "LINK" migration + card fields (flat port schema kept; GM 28-key + container hex-pairs NOT adopted); continue rule = get_continue_reen (CONT: palace→"_<Palc>_00" entrance / else last-save-town STAND-IN (research Q4) / else _WestA_0000; FILE skips the DNGN rung; DEAD stays death_refresh) wired into death_screen + the FileSelect boot; GameOver Ganon 720 art + timer>2 hide + `_ContinueSave` music + CONT-NextLife lives-display fix (research Q7); `ui/options_menu.gd` reduced 2-page registry ('O' action-rooms only, user://preferences.json GM key names saved per change; WIRED: volumes (SFX gain + music dB), fullscreen, scale, background-flash (death+cast strobes now honor setting 1-vs-solid), torch STAB/AUTO → Torch.lighting_method, HUD ladder → HUD.hud_state, screen shake → BossDirector static, FORCE GAMEOVER (QuitApp mutation verbatim, inline confirm); STUB-display: dialogue speed, quest timer; grey seams: audio set/skin/controls/dev; give-all-items debug moved O→F7); extract_music.py CODE_TRIGGERED +_Title/+_FileSelect (music.json diff-gated +2 rows, mus_Broomietunes_FileSelect01 shipped); probes' save traffic sandboxed to user://probe_slots/ (real slots + migration protected). ~85 ttl_ pins; probe_ui/services/player/load_all/enemy_ai/overworld green, 0 SCRIPT ERRORs; soaks: bare boot → TITLE @900f clean, injected-input E2E BOOT→TITLE→FILE_SELECT→NextLife 121f→RUN_START `_WestA_00` SIDE_SCROLL, TownA_000 --play 600f + --home fast paths byte-identical behavior)
- W4 challenges: DONE (2026-07-10 — Challenge_BlockConfiguration ver 2 = NEW `challenge_blockconfig.gd` (11×8 "Shape of Bot" bitmap init:23-31, isVal-160/168 CHCK at 2-pitch from (70,44), CLEN 1-break/frame counter1&3 band cleanup $FF cap, SPWN chain-release + _BlockBreak/_BridgeCrumble, END _Secret; Kakusu-defeated self-destroy + Complete→SPWN re-entry); `block_b.gd` = the REAL BlockB_update fall (3f Fall_delay, grav 2 cap $50, PC body damage at vspd≥$10, land re-solid + _BridgeCrumble, despawn below room; chain-hang ghost-cells GM quirk verbatim; `_ChainHang` from spawns.json by (x,y) — Kakusu009 precedent; joins "falling_blocks" while airborne → Kakusu crush live, closes the Kakusu009 crush sub-item; NOTE the MazIs_156 unsupported BlckB pair now GM-correctly tumbles at room entry); Challenge_SwitchB ver 4 = `challenge_switch.gd` branch (LIQUID_03 layer hidden ≙ GM tile_layer_delete init:210, two rect records XL 176/256 YT 280 32×232 verified, $F2-lip/$F8-body redraw under the layer material, recede −2w per counter1&7 then 1+(counter1&1) sink to EXACT 0, NO persistence update:108, parks in COMPLETE :226-242; burnable coupling stays DEFERRED w/ restore condition = BurnableMgr + FIRE). 53 ch24_ pins green in probe_palace. **LEADER: 2 main.gd dispatch patches required** (Challenge_SwitchB ver `[1,3]`→`[1,3,4]` + ver-1 elif guard; new Challenge_BlockConfiguration elif — in the W4-challenges agent report; until applied both challenge rows stay SpawnMarkers, the BlockB fall + MazIs tumble are live regardless))
- W5 Ganon Phases 1-2: DONE (2026-07-10 — chain skeleton + Ganon1 the Moai: NEW `boss_ganon1.gd` (full Ganon1_init1/init2/update/update_battle FSM: SUMMON1..DONE ritual ladder w/ bottle-rise/pour/palette-strobe/rise+door-seal cadences verbatim, ATTACK1 jump-pursuit/freeze/THOMP + ATTACK2 tell/charge + 85/15 DECIDE, 3-layer floor 5/4/3 w/ crack→crumble→clear cascade + Defeated at the last layer, Collision_VER-3 solid-body PC push + battle_2a crush/fall-onto damage + one-way de-solidify, REMOVE_FLOOR re-entry); frame_gate deviation FIXED (Boss_init_2.gml:70 excludes obj 36 — Ganon1 never seals/pins, the stand-in now arms on the Ganon3 152px proximity gate, no view_locked ever); NO HP bar for Ganon1/2 (update_battle:7 + Ganon2:8 commented out — Ganon3-only, stand-in keeps it as a documented stand-in trait); quest plumbing = `_File_Quest01_Defeated__PalcH_1C_PRIO00` / `_PalcH_1C_PRIO00_Battle_Count_Quest01` / `_Has_Reached_Ganon1` / `_Bottle01_State` via SaveGame.set_quest; SUMMON spell (bit 256) added castable (SPELL_ORDER+COSTS 64, cast = history-only per update_spell_effects:5-8 strip; menu already listed it); spawns.json Ganon1 x=−768 broken-eval guarded at dispatch (derived 224); extract_combat.py `_val`-row fix → enemy_damage rows 9-15 = 112..192 (Ganon1 atk-9 contact was 0!); extract_sprites pulled Moai+bottle set (11 frames); scene_loader bgr4_material meta; bottle chain VERIFIED quest-2-only in GM (ItmC5 spawn `_WestA_00` q2-qualified + blood write = Cutscene_ShadowBoss_2 q2 branch :488) → flags port-shaped, acquisition DEFERRED w/ citations. ~35 gn1_ pins in probe_enemy_ai; suite 7/7 green, 0 SCRIPT ERRORs; PalcH_064 900f dormant + PalcH_032 stand-in soaks clean)
- W6 Ganon2: DONE (2026-07-10 — Phase 3 the advancing wall: NEW `boss_ganon2.gd` (full Ganon2_init1/init2/update/update_battle FSM: RM_ENTER grounded-gate → INTRO1 $C0 stare → INTRO2 $80-delay shake + 1px/4f walk-in to StartBattle_X=(rm_w−$50)+ww_ → BATTLE; advance accumulator round(32+40*(HP−hp)/HP) clamp $20..$48 sub-px/f w/ per-px wall-EAT at (xl+1, yt+4+i*8) + SpStA BVR_STBD pops (StabStatue.force_stab, soundless per GM); crystal fade machine (dwell $FF+irandom(2)<<4+5 slot / $40±16 home, blink counter1&4, grace $10) + slot projectiles = NEW projectile.gd kinds `energyball` (SpikeBall1 v2: $140 life, solid+view-edge byte_negate bounces, $A-bounce explode, EnergyBall_1a/1b baked WHT1/ORG2/ORG1/BLK1 permutation cycle) / `flame2v1` (update_Flame2 v1: land-snap, $20..$7F→$F0 bounce, 25% slide $FF else parked $30) / `rock1`, speed bytes $E0/±$20, $E0/$FC, $E0/$00, cadence 64f Rock1 / 128f others; 9-hit 4×6 crystal hurtbox w/ cs&$20 swing latch, pushback $FC + control1 $18; crush = get_stat_max(_Heart) alt-damage (halved right of LEFT_WALL_XR; PC_take_damage:4 iframes-gates ALL callers — research-doc “bypass” corrected) via new take_damage_from raw_dmg arg; death = the bespoke ceremony (crystal spray → combo1($C) → EXPLOSION_DUR1/2/3 body shower + flash cue 104 → crystal detach → slime falls grav 2, crystal to forehead −5, skull-tease draw_skull_1a preset 1 w/ Mouth2a, hop-exit 1-in-8 ≥$20 hspd / $E8 vspd) → pc_lock 0 → state=0 silent despawn — XP row dl_XP[32]=1000 NEVER PAID (decided: xp_award 0, cited); quests `_File_Quest01_Defeated__PalcH_20_PRIO02` (rm 20 3rd data_spawn VERIFIED) / `_PalcH_20_PRIO02_Battle_Count_Quest01` / `_Has_Reached_Ganon2` / `Ganon3_Phase02` RESET at init2:98; NO gates/pin/HP-bar (update_battle:8); theme `_Ganon2` NO intro (init1:25); extract_sprites +11 frames (Form2 body/face, Slime_Body1_Large 1a/1b/2a/2b, EnergyBall 1a/1b, Aura_2a_WRB, Stone_Crystal_Slot, GanonSkull_Mouth2a); rooms 21/22 keep the stand-in for W7. 43 gn2_ pins in probe_enemy_ai; suite 7/7 green, 0 SCRIPT ERRORs; PalcH_032 900f (intro→BATTLE @xl 944 debug-verified) + PalcH_064 600f soaks clean)
- W7 Ganon3: DONE (2026-07-10 — Phases 4+5, the REAL final battle: NEW `boss_ganon3.gd` (Ganon3_init1/init2/update/update_battle + all subsystems; the `BossGanon` single-skull stand-in DELETED, rooms 21/22 dispatch the real class w/ `_PhaseNN` extras routing): rounds model 3×[skull 8, slime 6+2] off dl_HP_DEFAULT[$0D]=24, body sword-hits clank-or-counter (8 hits → skull LAUNCH; launch speeds r1 $30 / r2-3 $40 + r3 1-in-4 mixes), free skull = 10×16 r8 circle target w/ swing-latch hits (hp--/pool--/stun 48/HPBar_timer), bounce+arena-clamp movers, 768f slow-play re-merge w/ refill max(cur, 4) + slime→3 + hp resum, MERGE1/2 homing (v-cap $70), 3rd-round pool-empty = the ONLY defeat (DEV_BattleEnding 2; ending-1 dead code not ported); attacks: A2 hop tiers $30-$60 + apex Flame2 vspd $10, A3 ProjRain cast (flash + $100+$20 rain / $200+$20 cooldown; 16 slots, 16f cadence, dx −(1|2) dy +(1|2), shield-block or 12 ALT dmg, splash $E, sky strobe RED4/ORG4 over backdrop_color), A4 wall-cling (rotated draw + lean HBs rows 99/100 — combat.json rows 98-101 carry the extractor sprite_get fallback, body_box() overrides w/ init_body_hb_data GML-true boxes) + $60 dart + ∓$18 bounce; DECIDE {2,3,4}/{2,4}-on-cooldown never picks 1, the ProjRainCast_count += is UNREACHABLE dead code kept verbatim; INTRO1 152px arm → door-of-blocks (16f, $EE 2×2) → `_Ganon3` intro+body music + director DUEL; **HP bar = Ganon3 ONLY** (update_battle:14); spell hooks: THUNDER = apply_thunder override → 256f freeze (react_thun 0, battle-only), ENIGMA = spell-history-tail hook LIVE (tokens 6-10, 16f beat → exactly 4 Bot_A v4 ejections/cast — the timer parks at 0 w/ tokens left, verbatim; ENIGMA itself still unported = the gate), FIRE = the grid w/ THE SHIPPED QUIRKS (Slime_CLMS=(24<<1)<<3=384 → row-0-only ignition, spread CLOBBERED to cell 23, corners 0/5 protected → flammable universe = 5 cells → coverage≥6 forced-emerge UNREACHABLE in shipped data; branch ported + probe-proven by direct grid drive); fire cells never drawn (GM draw block commented); beam/flame vs body = explode+ignite w/ the hspd_pushback DEAD STORE mirrored (only GOB_update_1/Enemy_update_1 consume it, Ganon3 runs neither); victory = _EnemyDeath@0.7 + music-stop → combo1($C)/stun $38 → Explosion $A0 + cue-41 flash/shake → udp flicker-out cues $60/$48/$30 → 96f → _GameClear jingle (failsafe round(len·60)+8) → EXIT_RM mid door (num&$F0==$00) forced via main._travel w/ goto `_WestA_3B00` (the GM dm_rm GameEnd1B indirection, extractor-null healed by GAMEEND_GOTO) + **`main.game_end_state = 1`** (new Main field, reset at goto_title) — W8 consumes it; PHASE2 cameo (rm 21): widened arena, pale-BGR1 hop-out right → `Ganon3_Phase02` + despawn, flag-consumed despawn at init; Defeated key is READ-ONLY in GM (no writer — scripted victory, no payout; re-entry refights, defeated-key read routes to EXIT_RM verbatim); pc_lock cleared at the door (W8 seam, documented); 5 sprites copied from ZALiA-src (Aura_3a_1, Large1c/2c, 2 Shine rows). 75 gn3_ pins in probe_enemy_ai (stand-in pins retired; director death-ceremony probe re-hosted on Barba); suite 7/7 (593 enemy_ai) + probe_batch4 green, 0 SCRIPT ERRORs; soaks PalcH_033/PalcH_255 900f + PalcH_064/PalcH_032 600f + WestA_059 180f clean)
- W8 GameEnd/credits: DONE (2026-07-10 — THE GAME IS FINISHABLE: quest-1 Triforce ceremony `Cutscene_ShadowBoss_2` (NEW cutscene_shadowboss2.gd; defeat key `_File_Quest01_Defeated__PalcG_36_PRXM00` written at main.record_kill per GOB_update_data_defeated/ShadowBoss_update:39-44; flash 47/timer 63 → blackout C_BLK1 → 128f wait → WalkTo 512 at 1px/f → TK blink-in window 129/67/3 + overhead Triforce → _GameClear + ~441f (timer_b1 21 on the 21f wrap clock) HOLD_ITEM4-col-13 hold w/ StatRestore +2-alternating → forced mid door + game_end_state=1 + QuestTimer 2→0; re-entry REPLAYS per GM DONE→WALK_PC w/ ARENA_X=rm_w_ 512; TK ceremony visuals = cutscene-drawn Triforce_Keeper composite, real NPC hidden — npc.gd letter-art gap reported as an R2-lane patch) + `Cutscene_GameEnd_1A` in `_WestA_00` (NEW cutscene_gameend_1a.gd; game_end_state interlock self-destruct, HUD hidden, instant hp/mp refill, HOLD_ITEM5 col 14 via Behavior.HOLD3, 3-spark drift ±1/8f + rise, exit |dx|≥76, _WakeZelda loop, flash 96, Zelda WAKE, forced EXM1 → `_WestA_3B00`) + `Cutscene_GameEnd_1B` credits (NEW cutscene_gameend_1b.gd; camera rm_w_=512 pin, Zelda centre 520 / PC 504 + kiss ±4 behind the 64-col curtain machine (verbatim counters, GM ±1-truthiness _C1, authored-CURTAINS-layer pillar scan, trim-to-centre leaves the fallen side drapes — draw-based, no TileWorld writes), 0Z_00_ "YOU SAVED HYRULE" dialogue skip-NONE w/ _FairyFly type-out warble + GM box repositioning, THE END at rm_w_∓44/+18, looping `_Credits` = mus_End_Credits_1a (extract_music CODE_TRIGGERED +1 diff-gated row + ogg copy into assets/music), the 24-entry authored credits table VERBATIM (init:89-307 incl. "PROGRAMER") w/ the 12-step machine (header DUR3 7, fade steps DUR2 8, holds DUR1 176; title ladder PNK4→WHT1 #A80010/#E40058/#FC74B4/#FCFCFC, names BLU4→WHT1 #0000A8/#2038EC/#5C94FC; single-color font = documented simplification) + Pause-skip gate idx>1||step≥9 + natural-end park, Triforce tableau + `-CLEAR QUEST TIME-` (NEW quest clock: Main fixed-60Hz accumulation — documented deviation from GM wall-clock delta_time — + SaveGame `_Quest01_Duration` persistence + H:MM:SS text), RPLY START/SELECT (SELECT=Shift) → 95f black → goto_title; 2ND-QUEST save init PARKED per scope ruling — START behaves like SELECT) + Ganon3 receiver (1B forces game_end_state=1 itself per init:29 → the quest-2 arrival is order-proof; pc_lock asserted from 1B frame 1 — the exact boss_ganon3 pc_lock-clear removal = reported patch, file fenced) + NEW zelda.gd actor (obj 150: SLEP/WAKE/TALK/KISS poses 406/407/408/410 PI_BGR3, ver-2 quest-1 self-free, down-stab pogo clank per Zelda_update:41-52; the _WestA_00 Zelda rows come from rooms[].spawns — the tile-level WestA_000 list is `_MazIs_C0`'s, extraction rider reported) + main glue (Zelda dispatch branch, 3 room-keyed cutscene spawns per the CutsceneWaterfall precedent, cutscene_active gates the menu pump + cutscenes tick during dialogue frames per GM g_Step order, cutscene camera pin, screen_flash(frames) per-site durations, --gameend-kill=N soak hook) + extract_sprites +6 frames (Zelda×4, Keeper×2). 68 ge_ OK pins probe_palace + 17 probe_ui; suite 7/7 + probe_batch4 green, 0 SCRIPT ERRORs; soaks: PalcG_064 kill-inject 3600f runs the WHOLE quest-1 ending hands-off (TRAVEL → `_WestA_0000` → forced EXM1 → `_WestA_3B00`, final pc = the post-kiss (500,439)), WestA_059 direct-arrival 900f + 14000f full natural credits roll clean, TownA_000 600f + PalcG_064-duel-intact 900f + WestA_000-direct 300f regressions clean. Plan = notes/unported_mechanics/W8_GAMEEND_PLAN.md)

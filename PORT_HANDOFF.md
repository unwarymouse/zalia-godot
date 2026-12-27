# PORT_HANDOFF.md — verified state and plan

Written 2026-12-20 (orchestrator session, Phase 1 forensic audit). Supersedes the
status claims in `HANDOFF.md` ("zero open defects", "every planned system shipped")
where they conflict with the evidence below. `HANDOFF.md` is kept for history.

Evidence labels: **V** = I read both sides or ran it myself; **A** = reported by a
read-only port-auditor with file:line on both sides, not re-read by me.

## 1. Baseline

- **Git:** no repository exists at `Q:\claude_code\z2-gm-port`. No baseline commit,
  no diff, no branch. Docs are the only history. (Open decision D-1.)
- **Godot project:** 4.7, GL Compatibility, 480x270 viewport, integer stretch.
  Autoloads Events, Pad, Audio, Save, Game, Data + `_mcp_game_helper` (godot_ai addon).
  No InputMap actions, no `debug/gdscript/warnings/*` overrides. One scene
  (`scenes/main.tscn`), 131 gameplay `.gd` files, ~54k lines; `scripts/main.gd` 6,428.
- **Tooling gap:** `godot/tools/` does not exist; no compile gate script.
- **Live baseline, run 2026-12-20, logs in `%TEMP%\z2_audit\`:**

| Check | Result |
|---|---|
| `--headless --import` | clean, no error lines |
| `--quit-after 300` smoke | boots to TITLE; 0 SCRIPT ERROR, 0 Parse Error; 1 `^ERROR:` |
| probe_services / player / ui | pass, 0 FAIL, 0 ERROR lines |
| probe_palace | pass, 0 FAIL; 4 `^ERROR:` lines |
| probe_overworld | pass; 1 `^ERROR:` line |
| probe_enemy_ai | pass; 4 `^ERROR:` lines |
| probe_load_all | `PROBE_OK`, 663 scenes, 0 failed loads |

Verbatim baseline errors:

```
ERROR: The object does not have any 'meta' values with the key 'bgr1_material'.
   at: get_meta (core/object/object.cpp:1052)
       [0] _ensure_runtime_layer (res://world/tile_world.gd:135)      (x2, probe_palace)
ERROR: 2 resources still in use at exit (run with --verbose for details).   (smoke; 1/9/68 in probes)
ERROR: N RID allocations of type '…DummyTexture/DummyMaterial/DummyShader…' were leaked at exit.
WARNING: 4 ObjectDB instances were leaked at exit   (100 / 299 in probes)
```

## 2. Status matrix

Counts. "DONE" for the 218 name-referenced objects with no finding means "dispatched
and implemented, no defect found" — they were not audited line by line.

| Category | Total | DONE | PARTIAL | BROKEN | NOT STARTED | DEFERRED |
|---|---|---|---|---|---|---|
| Objects | 313 | 235 | 17 | 6 | 4 | 51 |
| Rooms | 11 | 9 | 0 | 0 | 0 | 2 |
| Shaders | 8 | 5 | 0 | 0 | 0 | 3 |
| Sounds | 498 | 498 | 0 | 0 | 0 | 0 |
| Sprites | 727 | not verified | | | | |
| Backgrounds / tilesets | 51 | 51 present; mapping not verified | | | | |
| Scripts | 1,901 | see below | | | | |

**Scripts:** 949 are cited by name in Godot code. 952 are not; of those the large
majority are data tables already extracted (`rm_data_init_*`, `RoomData_*`,
`init_tile_layer_data`, `Overworld_init_data_*`), dev tooling (`dev_*`, `Dev_*`,
`debug*`, `db_*`, `PaletteEditor_*`, `RandoDebug*`), `*_Old*` copies, or GML with no
caller. Live uncited scripts with no port counterpart are exactly the ones named in
the object rows below (Chimney, MoaiOpenMouth2, Fenser, FireRope, SpikeTrapC, NPC_B,
NPC_D purchase, Fireball2). Per-family table: auditor report (A).

**Rooms:** rmB_Start_Wide, rmB_Title, rmB_FileSelect, rmA_Action_Wide,
rmC_Overworld_A, rmB_Death, rmB_NextLife, rmB_GameOver, rmB_ContinueSave = DONE
(main.gd modes + `ui/`). rmB_Start, rmA_Action = DEFERRED (256x224 originals; the
shipped build boots the Wide rooms).

**Shaders:** shd_pal_swapper → `palette.gd`; SaturationBrightness, ScanLines01,
Bloom01, Blur01 → `gee_effects.gd`. grayscale, sepia, thermal = DEFERRED (no
`shader_set` call anywhere in GM).

**Extension GMSched:** N/A (Windows timer resolution only, `g_Step:7-8`).

### Objects that are not DONE

| Object | Status | Evidence | What is wrong |
|---|---|---|---|
| Spear (247) / MoblA | BROKEN | V `projectile.gd:165-277` has no `"spear"` arm; `enemy_walker.gd:840`; `draw_Spear.gml`, `init_Spear.gml` | Moblin's spear draws as `spr_Rock1` RED. `Projectile.spear()` (Grunt, Barba, Helmethead, Thunderbird, spear spawner) draws only `spr_Spear_piece1`; GM draws piece1+piece2 side by side by facing. User-reported 2026-12-20, WestA_039 |
| TorchA / Torch | BROKEN | V `torch.gd:80-114` vs `TorchA_update.gml:7-56` | Only candle walk-by and hostile fire light a torch. Missing: PC projectile (`cs&64`), sword stab with candle (`cs&32`), FiRoA contact, object-48 contact. STAB lighting mode cannot light anything |
| Fireball2 (237) | BROKEN | V `Barba_init2.gml:17`, `Thunderbird_init2.gml:4`; A port side | Barba and Thunderbird fire Fireball2 in GM; port fires spears. DEFERRED.md:1443 "never spawned" is false |
| Barba01 | BROKEN | A `boss_barba.gd:199-257, 212` vs `Barba_update:35-58, 97, 248-255` | Float rise at half speed, invented pit choice and hide timer, wrong rounding, wrong projectile, wrong palette path |
| Thunderbird01 | BROKEN | A `boss_thunderbird.gd:11, 66-94, 170-205` vs `Thunderbird_update:39-52`, `p_Room_Start:143-145` | Float motion, spear rain instead of Fireball2 v2 cadence, field palette in a palace |
| HelmetheadHead01 (Fenser) | BROKEN | A `boss_helmethead.gd:156-161, 218-221` vs `Helmethead_update:124-140`, `Fenser_update:10-11, 145` | Popped heads are visual only; in GM each is a live enemy that hurts and shoots |
| SpTrC (spinning chain trap) | NOT STARTED | V 39 `data_spin_trap(` calls in `rm_data_init_*`; 0 handling in `scripts/extract_spawns.py`; 0 rows in spawns.json | Missing from shipped rooms (`_PalcC_11`, `_PalcE_1D`, `_MazIs_82`). DEFERRED.md:1418 "zero quest-1 spawns" is false |
| FiRoA (fire rope) | NOT STARTED | V same extractor gap; no `FireRope_*` port | Missing from `_PalcG_56`, `_MazIs_FA` |
| Cutscene_MoaiOpenMouth2 | NOT STARTED | A `rm_data_init_Town_A.gml:2089`; `main.gd:3146-3150` | Mido church shortcut exit `_TownA_5401` never opens |
| Cutscene_EnterFromChimney | NOT STARTED | A `rm_data_init_Town_A.gml:2083, 2161, 2644` | Chimney arrival cutscene in 3 town rooms |
| NPC_D (map merchant) | PARTIAL | V `NPC_D_update.gml:100-131` has purchase/unlock states; `npc.gd:127-133, 442` only splices the cost text | No purchase, no locked door: map items may be free. Confirm in-game |
| NPC_B (minigame host) | PARTIAL | A `NPC_B_update.gml:85-458` | Offer, XP cost, launch, prize, Pogo timer unported |
| MnGmA, TargA | PARTIAL | A `main.gd:949-956` | Minigame runtime exists but is reachable only with `--minigame` |
| DialogueWindow | PARTIAL | A `DialogueWindow_Create:64-67` | YES/NO option flows have no consumer; typewriter runs in `_process` |
| Atta01, FokuA | PARTIAL | A `enemy_emplace.gd:460`, `enemy_jumper.gd:394` vs `Atta_init2:12-13` | Fire the simplified `flame2`, not Flame2 v1 (the port already has `flame2v1`) |
| Rebonack01A | PARTIAL | A `boss_rebonack.gd:206-207` vs `RebonackA_update_sway:5-6` | Invented vertical sine sway; GM sways horizontally |
| Tyell, TyellManager | PARTIAL | A `enemy_tyell.gd:302-303, 377` vs `TyellManager_update:9-57` | Manager only runs from an idle first brick; stalls in `_EastA_59` |
| Cutscene_CreateWaterfall | PARTIAL | A `cutscene_waterfall.gd:145-158` vs GML `:46-101` | Completion test ignores the player's skills/spells mask |
| CrHoA (crystal holder) | PARTIAL | A `crystal_holder.gd:35`, `main.gd:4806` | Seated crystal never drawn on revisit; flash 48 vs GM 98 |
| SpMaA (Mau spawner) | PARTIAL | A `spawner.gd:303` vs `Spawner_Mau_update:30-41` | Cap counted per spawner, GM counts on-screen Mau in the room |
| Eyenocc | FIXED (W2-C; path and solid cells 2026-12-24) | A `eyenocc.gd:48, 62` | Static progress cache survived file load / new game |
| PlatformA, PlatformRaft | PARTIAL | A `platform_a.gd:204-205` | Carry only the PC; GM carries enemies, NPCs, items. Raft z flipped vs PC |
| PushA | PARTIAL | A `pushable.gd:215-227` | Crushes NPCs and statues; GM only `with(Enemy)` |

DEFERRED (51): abstract parents with no events (GameObjectC–G, Challenge_DefeatAll,
SpawnerHostile …), dev tools (Dev_RmWarper, Dev_StabToCheat, PaletteEditor,
RandoDebug01, Tester1, FrameIndicator, ValDisplay2), and objects with no creator in
GM (Bot_B, CappA, Growkke, StfnA, TonnA, Slog, PlatformB, PlatformCloud, ElevatorB,
TogglingPathDirectionA/B, Challenge_SwitchA/C/D, SwchA, Cucco, ItmK1–K5,
Kakusu007/013, KakusuA/B, SpBlA, Cutscene_FloorTrap_1 …). Full row list: auditor
report (A).

### Cross-cutting defects (not tied to one object)

| ID | Sev | Evidence | Defect |
|---|---|---|---|
| D1 | High | V `main.gd:5718-5721` | Every spawned object except drip spawners gets `z_index = 48`, erasing factory z (backwall 62, spike-trap depth, torch 20, elevator 18, raft 49 …). Lava wall and MazIs spike shafts layer wrong |
| D2 | High | V `game_obj.gd:669-679` vs `update_kill_count.gml:27-62` | Kill-count drop inverted (jar 1/8 else P-bag; GM bag 1/8 else jar), type 2 always P-bag, 6-item cap missing; spawner children never count (A `spawner.gd:317/419/448/490`) |
| D3 | Med | A `main.gd:828-831` vs `Object_HUD_Draw_0`, `Surface_Draw_End:10-35` | HUD/menus sit above post-process and shake; in GM they are inside the shaded, shaken surface |
| D4 | Med | A `main.gd:4264`, `enemy_fierymoa.gd:47` vs `*_init2 GO_depth_init(-248)` | Flyers (Girubokku, Moa, Ra, Ache, Bago …) draw behind FG tiles |
| D5 | High | A `main.gd:411-441`, `challenge_intermittent.gd:134-138, 184, 259` | Raw `cam.position` used as the GM view: THUNDER/ENIGMA miss visible enemies near room edges; intermittent platforms solid but undrawn (EastA_109, WestA_071). THUNDER also skips stun/pushback |
| D6 | Med | A ~40 sites in `enemy_bot/walker/jumper/float/ground.gd`; `gm_random.gd:11-12` | Enemy AI uses `randi()` where GML uses the seeded LFSR; unrecorded. `GmRandom.value(i)` reads one byte off in OW encounters (`main.gd:2936/2952`, `ow_monster.gd:68`) |
| D7 | Med | A `main.gd:2219, 331, 5802` vs `update_cast_spell:1` | Spell cast bypasses `pc_lock` (during dialogue; keyboard C anywhere, incl. pause/death). Debug keys have no DevFlags gate |
| D8 | Med | A `dialogue_box.gd:240-262` | Dialogue typewriter advances in `_process` (refresh-rate dependent) |
| D9 | Med | A `main.gd:2506-2527, 4466, 1721` | Player beam/flame survive the room change with the old room's solid buffer |
| D10 | Low | V 24 sites (list in auditor report) | `get_meta(key, null)` logs ERROR when key missing |
| D11 | Low | A `main.gd:2204, 2221, 732, 2324` | XP drains under menus; quest timer stops in pause; death delayed during dialogue; platforms tick after PC |
| D12 | Low | A `death_screen.gd:262`, `boss_carock.gd:367`, `boss_ganon2.gd:929`, `kakusu.gd:296, 337` | Rounding / inclusive-irandom / dead-branch errors |
| D13 | Low | A `scripts/extract_dungeon_maps.py` vs `data_dungeon_2a:92-94` | `data_pit` rows ignored: pause map may misplace pit-linked rooms (unverified in render) |
| D14 | Debt | V counts | Service migration stalled: 85 `Svc.` uses vs ~1,000 direct static reads; 9 signals defined, 1 emit; main.gd 1,896 → 6,428 lines; no `components/`/`actors/` dirs; no central z table; ~35 gravity-step copies, ~18 palette-shader copies, 3 banker's-round copies |
| D15 | Doc | A | False claims: DEFERRED.md:1418, :1443, :727, :1408 vs :28; notes/MINIGAME_PLAN.md:7; notes/OTHER_CONSUMERS_PLAN.md:171; HANDOFF.md "zero open defects" |

Not a defect by current evidence: GM keyboard defaults are WASD/arrows, Ctrl attack,
Space jump, T magic (`Input_update2a:9-21`); the port uses arrows/Z/X/C. Unrecorded
deviation — user decision D-3.

## 3. Milestones

**M0 — Tooling and safety**
- M0-1 `godot/tools/check_scripts_compile.gd` (loads every non-addon `.gd`, services
  installed, explicit failure list, `quit(1)` on any failure, no bare `assert`).
- M0-2 `godot/tools/smoke_rooms.gd` or a documented soak loop over all 663 scenes.
- M0-3 Clear baseline `^ERROR:` lines: D10 (24 `get_meta` sites); exit-leak lines per
  decision D-2.
- M0-4 Git baseline per decision D-1.

**M1 — Core runtime correctness:** D1 + `scripts/render_layers.gd` (one GM-depth → z
table), D4, D5 (one clamped-view helper), D9, D7, D8, D11, D2.

**M2 — Gameplay slices (disjoint):** projectiles (Spear, Fireball2, Flame2 v1);
torches; spin traps (extractor + SpTrC + FiRoA); Helmethead heads; Barba;
Thunderbird; Rebonack sway; Tyell manager; waterfall; crystal holder; Mau cap;
platform carry; NPC_D purchase; NPC_B + minigame entry; Moai2; Chimney; D6 RNG.

**M3 — Presentation:** D3 (HUD inside the shaded/shaken surface), D13 pause map,
tile-layer z from BG/FG names, D14 consolidation where it removes drift risk
(shared gravity step, palette shader, rounding helper). No main.gd split unless
you ask for it.

**M4 — Parity sweep:** port-auditor over each M1–M3 subsystem; line-level audit of a
sample of the 218 unaudited DONE objects; soak every room; D15 doc corrections with
SUPERSEDED notes; manual QA checklist.

## 4. Wave 1 dispatch

All four are `godot-porter` (opus). A, B, C run in parallel (write sets disjoint);
D runs alone after they pass. Every brief carries PORT_CONTRACT.md §2–§10.

| Task | Owns (write) | Reads | Scope | Verify |
|---|---|---|---|---|
| W1-A tooling | `godot/tools/check_scripts_compile.gd`, `godot/tools/smoke_rooms.gd` (new) | `tests/service_boot.gd`, `tests/probe_load_all.gd` | M0-1, M0-2 | Gate steps 1–2; prove the gate fails by loading a deliberately broken temp script outside the repo |
| W1-B projectiles | `scripts/projectile.gd`, `scripts/enemy_emplace.gd`, `scripts/enemy_jumper.gd`, `tests/probe_enemy_ai.gd` | `init_/draw_/update_Spear.gml`, `Moblin_update/init2.gml`, `init_/update_Flame2.gml`, `Atta_init2.gml`, `Fokkeru*`, `enemy_walker.gd` (read-only) | Spear: `"spear"` arm in `make()`, two-half draw, thrower palette; Atta/Foku → Flame2 v1 | Gate 1–3 (enemy_ai, palace, load_all) + soak `WestA_039` |
| W1-C drops + torches | `scripts/game_obj.gd`, `scripts/spawner.gd`, `scripts/torch.gd`, `scripts/player_beam.gd`, `scripts/player_flame.gd`, `tests/probe_palace.gd` | `update_kill_count.gml`, `TorchA_update.gml`, `Torch_ignite.gml`, `docs/gm/OBJECTS_SCRIPTS.md:321-322` | D2 (using `GmRandom`), torch ignition paths that do not need FiRoA | Gate 1–3 (palace, enemy_ai, player) + soak one torch room and `PalcA_016` |
| W1-D main.gd (serial, after A–C) | `scripts/main.gd`, `scripts/render_layers.gd` (new), `world/tile_world.gd`, `scripts/npc.gd`, `scripts/enemy_tyell.gd`, `scripts/cutscene_shadowboss1.gd`, `scripts/enemy_fierymoa.gd`, `scripts/platform_raft.gd`, `tests/probe_services.gd` | `GO_depth_init.gml`, the `*_init2.gml` depth calls, `scene_loader.gd` (read-only) | D1, D4, low-severity z flips, D9, D10 | Full gate 1–5; soak `MazIs_161`, a lava-wall room, `_EastA_91`, `TownA_007`, `PalcA_016` |

Dependencies: B and C must not touch `main.gd`; if either needs a main.gd change it
reports the exact signature and D picks it up. After D: port-auditor over the Wave 1
diff (needs D-1 for a diff), then the eyeball list.

Wave 1 is all FELT changes. Eyeball list to follow the wave: Moblin spear art in
WestA_039; Grunt spear; jar/bag drop ratio over ~50 kills; lighting a torch by sword
(STAB mode) and by FIRE; lava wall over Link; MazIs_161/162/168 retracted spikes
hidden; Girubokku in front of foliage in `_EastA_91`.

## 4b. Wave 1 record (2026-12-20) — DONE, verified, committed

Baseline `f75818b`. Commits: `d3e83ac` W1-A, `5bdaeda` W1-B, `a1a563e` W1-C, W1-D
(see `git log`). Branch `master`.

Gate after W1-D (orchestrator's own run): compile gate 142 scripts / 0 failed; probes
services 221, player 151, palace 657, overworld 207, ui 449, enemy_ai 750 OK, 0 FAIL;
load_all PROBE_OK; boot smoke and 7 soaks clean. Zero `SCRIPT ERROR`, `Parse Error`,
or `^ERROR:` other than the engine exit-leak lines. The `bgr1_material` error is gone.
The full 663-room sweep (`tools/smoke_rooms.gd` header has the commands, ~1 hour) has
NOT been run yet.

| Item | Result |
|---|---|
| M0-1 compile gate, M0-2 room list tool | Done (`godot/tools/`) |
| D10 `get_meta(…, null)` | Fixed, 24 sites |
| Spear / MoblA | Fixed: `"spear"` arm, two-piece draw, thrower palette. Open: tip flash (below) |
| Atta01, FokuA | Fixed: fire Flame2 v1; Atta spawn x corrected |
| FieryMoa | Fixed: Flame1 at (xl, yt), GM cadence |
| D2 kill-count drops | Fixed: whole script ported, spawner + drip children count, counters reset at file start, bag/jar versions pay correctly |
| TorchA | Fixed except FiRoA contact (hook `Torch.FIRE_ROPE_GROUP` waits for the fire-rope port). Sword beam does not light a torch in GM; FIRE flame does |
| D1 z overwrite | Fixed; `scripts/render_layers.gd` is the depth table |
| D4 flyers vs FG tiles | Fixed (in front of FG1–6, behind FG7/8, per room) |
| Low z flips (hostile shots, PC shots, raft) | Fixed |
| D9 beams/flames across rooms | Fixed |
| Balshot01, SwchB, Challenge_Secret01, rock stream, poison bubble, Bago shots | z corrected to GM depth |

New findings from Wave 1 workers (not fixed; add to M2/M3):

| ID | Evidence | Finding |
|---|---|---|
| N1 | `Projectile_collision_1a.gml:12-13,71`, `init_body_hb_data.gml:179-186`, `GO_can_collide_this_frame.gml` | GM projectiles collide with a 4x3 body box (spear 11x3) on alternate frames; port uses 8x16 every frame. Contradicts the shipped DEFERRED.md:56 ruling. Decision D-5 |
| N2 | `Projectile_update_1a.gml:13-16`, `init_Flame2:5` | GM removes shots when they leave the camera view (Flame2: vertically only); port removes 32 px outside the room. Decision D-5 |
| N3 | `usd_Spear.gml:7-11`, `isProjSprAdjFrame.gml` | Spear one-frame-in-32 tip flash unported (needs GOC pool slot + go_mgr counter). Conscious gap |
| N4 | `add_to_update_list_b1.gml`, `available_update_idx_gob.gml`, `rand.gml` | No gob1 32-slot allocator: `GameObj.update_idx` stays −1 so the kill-drop roll (and any future `rand()` port) is unseeded. Prerequisite for D6 |
| N5 | `Geldarm_init2.gml:1-22`; `enemy_emplace.gd:86,131` | Geldarm/Gellzem z −1 is behind BG07 where GM draws them in front (EastA_146, MazIs_088, MazIs_092). Barrier2 (GM 129) likewise needs tile layers ordered by GM depth |
| N6 | `Moa_update.gml:85-92` | ~~Moa ver 3 depth toggle (275 / −275) unported~~ DONE 2026-12-24 (C046) |
| N7 | worker list | Remaining literal z values that contradict GM: CrystalHolder / PlatformA at 48 (GM −16) (items and NPCs DONE 2026-12-24: items 44, townspeople 45 and 46, signs by their depth 143), BarrA 47 (GM −26). SpikeTrapD passes `_Depth + 1` where GM's final depth is `_Depth` (unverified tie rule) |
| N8 | `main.gd` | Unknown `--scene=` name silently loads scene 0 |
| N9 | W1-A test | Autoload nodes ARE created under `-s` in 4.7 (CLAUDE.md says otherwise); whether their identifiers compile there is untested |
| N10 | W1-C | Collected P-bags leave the drop-cap count at once (GM: after XP-rise duration + 2 frames); on-screen gates `ocsHV1/2` not modelled for torches; data-placed items carry no version (pay 16 / 50) |

Conscious gaps N3, N10 and the FiRoA torch hook still need `DEFERRED.md` entries with
restore conditions (do in the D15 doc-correction task).

**Eyeball list for Wave 1 (user, in-game):**
1. WestA_039: Moblin spear is a full two-piece spear in the Moblin's colour, tip leading.
2. Atta and Fokkeru flames land, burn and slide; Fiery Moa drops a flame straight down.
3. Kill ~50 enemies: mostly small magic jars with an occasional P-bag from weak enemies; strong enemies give 200 XP bags or full jars.
4. PalcA_010 (6 torches): lit by candle walk-by, by FIRE spell, and by sword stab with the candle (also in STAB lighting mode); NOT by sword beam. Downstab on an unlit torch bounces.
5. PalcZ_011 or any lava-wall room: the wall covers Link and the foreground.
6. MazIs_161/162/168: retracted floor spikes hidden behind the floor art.
7. EastA_012 / EastA_072 / `_EastA_91`+: flying enemies pass in front of foliage.
8. Enemy shots pass in front of Link; Link's beam/FIRE pass in front of enemies; raft draws over Link's feet.
9. MazIs_149 Balshot, PalcZ_004 pressure plate, WestA_056 secret challenge: layering looks right.
10. Fire a beam, leave the room immediately: no beam in the next room.
11. Geldarm/Gellzem (PalcA_015/016, EastA_146): now drawn behind the background — tell me if they vanish (N5).

## 4c. Proposed Wave 2 (needs approval of D-4)

| Task | Owns | Scope | Runs |
|---|---|---|---|
| W2-A spin traps | `scripts/extract_spawns.py`, `godot/data/spawns.json`, new `scripts/spin_trap.gd`, `tests/probe_palace.gd` | `data_spin_trap` extraction (byte-diff spawns.json), SpTrC + FiRoA port, torch FiRoA hook | Parallel |
| W2-B view + spells | `scripts/main.gd`, `scripts/challenge_intermittent.gd`, `tests/probe_services.gd` | D5 clamped-view helper, THUNDER/ENIGMA, D7 cast gates, D11 | Parallel (sole main.gd writer; W2-A's spawn dispatch arm is handed to it) |
| W2-C dialogue + small objects | `scripts/dialogue_box.gd`, `scripts/enemy_tyell.gd`, `scripts/cutscene_waterfall.gd`, `scripts/crystal_holder.gd`, `scripts/eyenocc.gd`, `tests/probe_enemy_ai.gd` | D8, Tyell manager, waterfall mask, crystal holder, Eyenocc reset | Parallel |

Then the full 663-room sweep and a port-auditor pass over the Wave 1 + 2 diff.

## 4d. Wave 2 record (2026-12-20) — DONE, verified, committed

Commits `c556111` W2-A, `2fe9da4` W2-C, `56cae23` W2-B, then W2-D and W2-E (see `git log`).
Gate after the wave (orchestrator's run): compile gate 145 / 0 failed; probes services 289,
player 151, palace 699, overworld 207, ui 449, enemy_ai 862 OK, 0 FAIL; load_all PROBE_OK;
boot smoke + 11 soaks clean; no disallowed error lines.

| Item | Result |
|---|---|
| SpTrC, FiRoA | Ported and dispatched: 38 `data_spin_trap` rows extracted (diff = those rows only), `spin_trap.gd`, `fire_rope.gd`, torch fire-rope ignition |
| D5 view | `scripts/gm_view.gd` = clamped GM view, updated at GM's two `update_view_1` points. THUNDER/ENIGMA/intermittent platforms/PRXM spawning/dripper use it |
| D7 cast gate, D11 frame order | Fixed (one cast gate inside the tick; XP, quest timer, death check, platforms-before-PC) |
| D8 dialogue | Whole `update_Dialogue` state machine on the 60 Hz tick, ticked from main before the pump; Attack-only paging; ZLDA1/ZLDA2 types |
| Tyell manager, waterfall mask, CrHoA revisit, Eyenocc cache | Fixed |
| N1, N2 projectile hitbox/despawn (user decision D-5) | Adopted: BodyHB row 48 (4x3) / 49 spear (11x3) / 80 energy ball; alternate frames by GOC slot; GmView-edge despawn |
| THUNDER | Through `GameObj.damage_gob` (stun, pushback, strike sound) + 24-frame shake |
| N8 unknown `--scene` | Prints `UNKNOWN SCENE`, exit 2 |

Probe checks rewritten this wave (old literal → GML-derived literal, none removed): 8 dialogue
checks in probe_ui (driven by tick, first char on call 36); in probe_enemy_ai the reflected
soundwave pin, the pool-full pin, and the D1 shield re-seat.

New findings (not fixed):

| ID | Evidence | Finding |
|---|---|---|
| N11 | `g_Room_Start.gml:769-772`; `main.gd _swap` cam limits | Drawn camera differs from GM's view vertically: 256-tall rooms draw y 0..270, GM shows −22..248. Gameplay already uses GmView. Decision D-6 |
| N12 | `g_Room_Start.gml:43, 1012-1014`; `main.gd` `GameObj.gcounter1 = 0` in `_swap` | Port resets counter1 every room; GM only at the title room. Shifts every counter-phase cadence incl. shot collide parity |
| N13 | `update_GameObjectMgr.gml:1-8`, `GameObjectMgr_Room_Start:29` | No go_mgr 0..31 counter → spear tip flash and `Projectile_udd:20-28` unported |
| N14 | W2-D | Helmethead/Barba/Thunderbird shots built via `Projectile.spear()` inherit the spear's shield reaction (should be Bullet1 / Fireball2). `boss_ganon2.gd:760` shot 4 px low. `enemy_caster.gd make()` never sets `body_hb_idx`. `spawner.gd:357-366` redundant view-retire + cap should use slots. Dead Grunt spear path x (`enemy_walker.gd:402`) |
| N15 | W2-B list | Old view math remains in `enemy_bubble.gd:615`, `enemy_bago.gd:78`, `boss_gooma.gd:172`, `spawner.gd:225`, `falling_block.gd:135`, `boss_ganon1.gd:360`, `boss_ganon2.gd:420`, `challenge_blockconfig.gd:151`, `enemy_fierymoa.gd:64`, `dialogue_box.gd:183` |
| N16 | W2-E | `boss_thunderbird.gd:252` own `apply_thunder` skips stun/pushback/sound. `player.gd:1175` pushback goes right on equal x (GM `sign_(0)` = −1). Enemy despawn uses PC x ±592, GM uses `in_despawn_dist` around `view_xl_og` |
| N17 | W2-C | Unported: dialogue close-shrink (~9 calls, PC frozen); crystal holder free level-up (case 4); view catch-up VER-2 ease |
| N18 | W2-B | WestA_039 soak final PC x varies run to run (unseeded enemy rolls, D6/N4) |

Coverage holes: no soak opened a dialogue, entered `_MazIs_EF` / `_PalcG_56` (shared tile
files), or revisited a consumed crystal holder — probe-covered only.

**Eyeball list for Wave 2 (user, in-game):**
1. MazIs_130, PalcE_023, PalcC (room `_PalcC_11`): spiked balls swing on chains, hurt on contact, sword clanks, draw behind enemies.
2. MazIs_232, PalcG_030: fire ropes rotate, hurt, and light torches they sweep.
3. Talk to a townsperson: window builds, short pause, text types at a steady rate regardless of monitor refresh; only Attack pages; cannot cast during dialogue, pause or death.
4. THUNDER near a room edge and in a 512-wide room: every visible enemy is hit, survivors stunned and pushed, screen shakes.
5. EastA_109, WestA_071: intermittent platforms are visible whenever solid.
6. Enemy shots: need a much closer hit (3 px tall); disappear as they leave the screen; Balshot/flame shots only leave vertically.
7. Roaming enemies appear at the screen edge; in single-screen-wide 512 rooms only on entry.
8. `_EastA_59`: Tyell bricks keep launching while one is in flight.
9. Finished palace revisited: crystal seated, no repeat ceremony. Crystal ceremony waits for the fanfare.
10. Pause: bottles keep bubbling; quest timer keeps counting; XP does not drain.
11. Zelda's lines (ending, and the sleeping-Zelda room) draw without a window.

## 4e. Post-Wave-2 checks (2026-12-20)

**Full room sweep:** 663/663 scenes reached `QUIT frames=120` with their own scene name;
0 SCRIPT ERROR / Parse Error / disallowed `^ERROR:`. 13 rooms still spawn SpawnMarker
placeholders (PalcZ_004/009/010/011; TownA_000/006/007/012/015/029; TownB_000/001/002) —
objects not yet identified (N19).

**port-auditor over f75818b..HEAD:** no Critical. Confirmed-by-auditor findings (F-ids):

| ID | Sev | Where | Finding |
|---|---|---|---|
| F1 | High, pre-existing | `projectile.gd:43-54, 808-823`; `init_mod_control_props.gml:83`; `GameObjectData_Create.gml:1360-1495`; `Projectile_collision_1a.gml:34-39`; `Projectile_collision_2a` | `mod_REFLECT_more_obj = 1` never applied: Axe, Bullet1/2, Fireball1, Mace1/2, Rock2 should reverse under REFLECT. Reverse semantics incomplete; reflected-shot-vs-enemy (`collision_2a`) unported |
| F2 | High, pre-existing | `game_obj.gd:809-820`; `state_EXPLODE_step.gml:5-7`, `state_DROP_step.gml:12`, `GameObjectB_step.gml:76-86` | A kill that drops an item still pays XP, with a 32-frame rise and a late, 16-px-high item |
| F3 | High | `game_obj.gd:575-586`, `item_pickup.gd`; `Item_update_1.gml:168-186` | Data-placed P-bags/jars pay version 0 (20 ver-4 bags pay 50 not 200; 18 full jars pay small). probe_services:1548,1559-1560 pin the wrong values |
| F4 | Med | `cutscene_waterfall.gd:157` | Counts only NORMAL enemies; GM `state` is nonzero through EXPLODE/DROP → fires 37-69 frames early |
| F5 | Med | `spin_trap.gd:282`, `fire_rope.gd:150`; `GameObject_create.gml:103-118` | No GOB2 slot: contact parity fixed to even frames; a probe pins −1 as correct |
| F6 | Med | `dialogue_box.gd:263-274`, `npc.gd:1182`; `update_Dialogue.gml:585-601` | ACTN0/ACTN1 dropped; heal/magic refill starts when the box opens, GM after the text |
| F7 | Med | `item_pickup.gd`; `GOB_update_2.gml:2-7` | No below-view item removal; DropFall vspd wraps; lost drops count toward the 6-drop cap |
| F8 | Med | `main.gd _apply_spawn_z`; `GameObject_create.gml:132-135` | Spawn-row `_Depth` and positive init2 depths (Bagin, Boggnipp, Leever, RockGeru, Blaze) not applied |
| F9 | Med | `player_flame.gd:163-166`, projectile damage calls | PC-projectile hits pass `player = null` → no enemy pushback (`GOB_body_collide_pc_proj.gml:28,38-41`) |
| F10 | Med, pre-existing | `crystal_holder.gd:137` | Invented "PALACE COMPLETE" dialogue |
| F11-F20 | Low | see auditor list | swordbeam_e shield class; boomerang catch before move; BossExplosion slots; bad line citations; shake frozen under pause; GameEnd_1B view lock 3 vs 15; z gaps (intermittent 47 vs GM 0, eyenocc 48 vs −16); death/dialogue order vs cast/XP; `enemy_tyell.gd:377` old view math; torch FIRE sound + flicker; `crystal_y` float; `spawner.gd:443` randi |

Probe-quality problems: wrong pins (F3, F5); dialogue close pinned on the press tick
(probe_ui:351,357; probe_enemy_ai:5581,5612 — GM closes ~8 calls later, N17); stub
re-implementing main's drop_class (probe_palace:4680,4697); tautology
(probe_services:1565); three leaked Projectiles (probe_enemy_ai:6076-6078).
Correction to §4d: 4 dialogue checks were rewritten (not 8), plus one torch check in W1-C.

Remediation wave R (dispatched 2026-12-20): R-A projectiles (F1, F9, F11-F14); R-B
core/main (F2, F3, F5, F7, F8, F15, F16, F18, N4 slot allocators, N12, N13, N19); then
R-C dialogue/objects (F4, F6, F10, N17, F17, F19, F20) serially.

## 4f. Remediation wave R record (2026-12-20) — DONE, verified, committed

Commits: `7be3204` R-A, `da37864` R-B, `59042ca` R-C (+ R-B follow-ups), `3c0d983` D-6 camera.
Each was gated by the orchestrator in an isolated worktree or the clean tree.
Gate at `3c0d983`: compile 145 / 0; probes services 326, player 151, palace 706, overworld 207,
ui 451, enemy_ai 979, 0 FAIL; load_all OK; boot smoke + 12 soaks clean.
**663-room sweep at `3c0d983`: 663/663 clean, 0 SpawnMarkers** (N19 closed: the 13 earlier
"markers" were exit decor, now logged separately as `other=`).

| Finding | Result |
|---|---|
| F1 REFLECT | REACT_SHIELD table re-derived with `mod_REFLECT_more_obj`; reverse semantics; `Projectile_collision_2a` ported with `reflect_vuln` data (89 lists, combat.json diff = that key only) and dl_gob1 slot order |
| F2 drop-or-XP, F3 item versions, F7 item removal | Fixed. Auditor wrong on a fall cap (GM has none, `Item_update_vertical:21`) |
| N4/F5 slots | dl_gob1 (32) / dl_gob2 allocators in GameObj; registration in populate, spawner/PRXM/dripper children, kill drops, townsfolk, NPC hand-off, stab statue |
| N12 counter reset | Auditor partly wrong: GM resets counter1 on any non-overworld room change (`g_Room_End:7-10`). Port now: no reset on overworld entry; title reset; boot value 255 |
| N13 | `GameObj.go_mgr_counter`; spear tip flash + `Projectile_udd` palette frame ported |
| F8 depth | One path: row `_Depth` else init2 depth → `RenderLayers.z_for_gm_depth` against the scene tile ladder |
| F4, F6, F10, N17 | Waterfall live-enemy rule; dialogue ACTN0/1 + close-shrink (press+8/+9); invented PALACE COMPLETE dialogue removed; crystal free level-up ported |
| F9, F11-F14, N14 | PC-projectile pushback; swordbeam_e bounce; boomerang catch order; puff slots; `fireball2` kinds; Helmethead/Thunderbird shot timing; Ganon2 shot x/y; Thunderbird THUNDER path |
| F15-F20, N15, N16(part) | Shake under pause; GameEnd_1B lock 15; dialogue A1 order (death order was already right); z for intermittent/Eyenocc; all listed view-math sites on GmView; torch FIRE path + global flicker |
| D-6 | Drawn camera = GmView in side-scroll rooms (felt, awaiting playtest) |

Still open after wave R (PARTIAL / unported):

| ID | Item |
|---|---|
| P1 | Barba: shot speed table, bounce version, cadence, spawn point are port approximations; Helmethead bullet palette strobe; Thunderbird movement (no THUNDER pushback) |
| P2 | ViewCatchUp VER-2 ease; camera readers in night sky / Carock / boss director / fall scene / 2 cutscenes — task R-D in progress |
| P3 | PBag pickup pays instantly (GM: 34-frame rise); per-version item palettes; Bagin runtime depth change; PRXM Geldarm rando depth; ENC_FARY gob1 kill |
| P4 | `Projectile_udd:9-19` dark-room palettes; disintegrate sprite flip; flash-frame flip for non-Fireball2 kinds |
| P5 | Slot registration for `enemy_emplace.gd:183` children, boss/split children; generic boss death shower should create pooled puffs (`state_EXPLODE_step.gml:41-52`) |
| P6 | Extractor drops `_Depth` on 6 East_A GiruA rows (string concat form) |
| P7 | NPC hand-off item position (centre vs top-left) unverified; catch scan takes next live item (GM: first only) |
| P8 | Enemy despawn uses PC x ±592 (GM `in_despawn_dist`); `player.gd:1175` pushback direction on equal x |
| P9 | 42 `rand()` callers and several parity/slot gates can now be made exact with real `update_idx` (list in R-B report) |
| P10 | Earlier M2 items untouched: Rebonack sway, Mau cap, platform carry, PushA scope, NPC_D purchase, NPC_B/minigame, MoaiOpenMouth2, Chimney, Barrier2, D3 HUD under post-process, D13 `data_pit` map, D15 doc corrections |

Coverage holes: no headless run reaches a boss fight, opens a dialogue in the real scene, or
rides an elevator; headless `--screenshot` returns null. Completion of the game start-to-finish
is unproven by any automated run.

## 4g. Wave 3 record (2026-12-20) — DONE, verified, committed

Commits: `1f7f7be` R-D, `b8beb26` R-F, `4ad21a2` R-E/R-E2/R-G.
Gate at `4ad21a2` (orchestrator's run): compile 145 / 0; probes services 345, player 154,
palace 725, overworld 207, ui 451, enemy_ai 1045, 0 FAIL; load_all OK; boot smoke + 14 soaks
clean (4 boss chains, 1 real dialogue). **663-room sweep: 663/663 clean, 0 markers.**

| Item | Result |
|---|---|
| R-D | Camera readers on GmView; ViewCatchUp VER-2 ease ported; view placed before object creation; elevator view pinned |
| R-F | PBag 32-frame rise then pay; item palettes; SpPoA spawner + bullet turret per GML; spawner slot gates; NPC hand-off position; `sign_(0)` pushback; extractor `real()` = atof (7 rows get depth 0 — an original authoring bug reproduced: EastA_088 GiruA ×6, MazIs_164 smasher) |
| R-E | Arena gate timing (pump decrements before step: close = 169 ticks); Barba shot + Thunderbird ported from GML; pooled death puffs; boss death timeline (strobe 127 → explode 127 → XP rise 32 = 287 frames; outside-update kill 37 + 32); Rebonack re-ported (sway, dismount at hp < HP_CUE, hitboxes, lance, knight 48/192 hp, ver tiers); XP payer audit (double payouts removed); Mau cap; BossBot split per GML |
| R-G | Soak hooks `--killboss`, `--talk`, `--placecrystal`, `--logdespawn`, `--levelup=auto` (commands in `godot/tools/smoke_rooms.gd` header); `in_despawn_dist` despawn rule; PRXM-authored boss rows now stream through the boss dispatch |

**Pre-existing blocker found and fixed:** Thunderbird (PalcG_021) and Rebonack (PalcF_008,
PalcF_024) never spawned — at the baseline their PRXM rows went down the regular-enemy path
and were erased. The game could not be completed before this fix. A services pin now asserts
every PRXM boss row is buildable.

**Endgame chain (coverage worker's soak, hook/forced-input kills):** Thunderbird seals from the
left entrance → killed (THUNDER + sword branch) → exit to PalcG_064 opens → ShadowLonk spawns
from its own row, view locks, dies → CutsceneShadowBoss2 → WestA_000 → WestA_059 → credits →
waits for START/SELECT. The port-invented ShadowLonk spawn on Thunderbird's death was removed.

**User data incident:** automated runs wrote the player's real `user://save_1.json` (boss-death
and other autosaves) and probe_ui overwrote `user://preferences.json` with defaults; both
paths existed at the baseline. Previous contents are not recoverable. Fixed: any `--frames`
or soak-hook launch saves under `user://soak_slots/`; probes use `user://probe_slots/`.
Verified by timestamps across 7 probes, 14 soaks and the 663-room sweep.

Open after Wave 3:

| ID | Item |
|---|---|
| Q1 | Helmethead flying heads = real Fenser enemies (obj 28, ~219 GML lines, no port class); port's 4-hp head pops are invented |
| Q2 | Not killed in any automated run: Barba (soak PC lands in a lava pit), Ganon1/2/3 (own hit ladders). ShadowLonk and Thunderbird killed via hook only |
| Q3 | NPC_D purchase states and NPC_B minigame need a yes/no dialogue mode; `minigame_a.gd` header wrongly calls the minigame cut content (NPC_B creates it, TownA_255/252) |
| Q4 | Spawner edge stream / Bago / Grunt / Moby / Boggnipp / Wosu / Rock still on own counters, PC-centred view, `randi()`; probe_enemy_ai spawner checks must move to GmView/gcounter1 first |
| Q5 | BossBot hop `randi`, split one frame early; children have HP_IDX 28 per GML (worker: 216 hp — table value not re-verified) |
| Q6 | Rebonack ver-2 custom colour ramp; `Projectile_udd` PI_BGR2 dark flicker; Thunderbird has no death ceremony |
| Q7 | ShadowLonk builds at room entry (GM: PRXM); `extract_items.py` ItmC3 sprite 505 → 476 |
| Q8 | Earlier M2 leftovers: platform carry, PushA scope, MoaiOpenMouth2, Chimney, Barrier2, D3 HUD under post-process, D13 `data_pit` map, D15 doc corrections (DEFERRED.md SUPERSEDED notes) |

## 4h. Wave 4 record (2026-12-21) — committed `8bdd3cd`

One commit (H1/H2/H3 share `probe_enemy_ai.gd`, `main.gd`, `spawner.gd`).

| Task | Result |
|---|---|
| H1 | Q1 done: Helmethead heads are `EnemyFenser` (hp 216), q1 vitals 48 hp / 200 xp. Q4 done: spawners on `gcounter1` / GmView / seeded rand / slot gates. Q5 done: BossBot order, hop `rand()&7`, split timing, contact gated on `!stun_timer`; `dl_HP[28]` = 216 (`init_data_hp.gml:29`) |
| H2 | Q3 done: yes/no dialogue, NPC_D purchase, NPC_B + MiniGameA (TownA_255 / TownA_252), `player.pc_lock_bits` (GM bitfield), file-start RNG re-seed (`FileSelect_Step.gml:93-165`). Q7 ItmC3 sprite 476 |
| H3 | Q2: Barba, Ganon1, Ganon2, Ganon3 each killed through real input to TRAVEL (3/3 worker runs; lead gate confirmed Barba, Ganon1, Ganon2). Q7 ShadowLonk PRXM stream. Side exits blocked only while the boss view lock is latched (`PC_update_1c.gml:240`). Barba rebuilt on `find_clm_solid` pits; Ganon2/3 `rm_row0` anchors; Ganon1 push (GM `clamp` returns max when bounds cross). PushA crush Enemy-only. D13 `data_pit` parsed (JSON byte-identical). D15 SUPERSEDED notes + DEFERRED "Port audit 2026-12-20" |

Lead gate at `8bdd3cd`: compile 148/0; services 350, player 154, enemy_ai 1092, palace 771,
overworld 207, ui 465, load_all OK; boot + 24 room/boss soaks clean; real user files untouched.
`port-auditor` on the diff: no Critical; 2 Major (NPC spawner right edge — GM `!x` is true for
x <= 0.5; BossBot stun contact) and 6 Minor fixed before commit.

Caveats on the boss kills: all under `--god`. Ganon2 dies ~2700 px past the left wall (the
scripted PC reaches only the low crystal slot; a real PC is crushed at the wall). Ganon3 needs
`--g3align` and ~104.6k frames. The Ganon1→2→3 chain was not re-run in one launch after the fixes.

Open after Wave 4:

| ID | Item |
|---|---|
| S1 | ~165 `randi()` sites not on GmRandom / GmEngineRng (lists: `F:/temp/z2_rd/rng_A/B/C.txt`, agent-produced, not spot-checked). Shared per-frame `_RAND` split into fresh draws (Bot, walker, RockGeru, Kakusu, Horsehead). Behaviour gaps: Daira v1 mask 15 vs 3; Kakusu hop bonus; `stab_statue` `!_MOD` branch; `enemy_float.gd:56` invented draw; Carock teleport off-by-one and init timer `319+irandom(255)`; Ganon3 fire shuffle; ShadowLonk jump rule invented; `audio_sets` 25% gate; `enemy_walker.gd:795` isVal sets; Boon base `view_xl_og`; Ganon1 randi |
| S2 | `save_game.gd`: puzzles / `_Target_Game_Order` generated lazily with `Array.shuffle` (GM: at file start, seeded, `FileSelect_Step.gml:110-159`); needs `GmEngineRng.randomize_seed()`; reset `_MerchantNN_Paid` (`init_save_data1:22-30`) |
| S3 | `game_obj.gd:1199-1200` upward `get_ground_y` returns `(row+1)<<3`, GM `row<<3` (`get_ground_y.gml:31-34`); callers not audited. Other `clampi` calls with crossable bounds not audited |
| S4 | `item_pickup.gd` flower overlay only when `!mod_MedicinePlantItem` (`Item_draw:5`); `enemy_bumper.gd` `death_tick()`; partial `pc_lock` masks in chimney cutscene and `elevator.gd`; Ganon1 `:449` mask 1019 |
| S5 | Unported: platform carry of non-PC objects (`update_go_xy_on_moving_platform.gml`), MoaiOpenMouth2 (`rm_data_init_Town_A.gml:1027`), Chimney, Barrier2 quest-2 ceremony |
| S6 | Geometry/approximations: BossBot body 16x32 (GM 32x32 placement, BodyHB 7); Helmethead pacing (`Boss_update_3`); Barba arena fallback `rm_w_`; NPC_B tint on own palette copy |
| S7 | TownA_255 / TownA_252 default `--scene` spawn leaves the PC stuck (pre-existing; soaks use `--spawncell`) |
| S8 | Probe checks that grep port source instead of behaviour: `probe_enemy_ai.gd:3936-3941`, `:4636-4641`; `probe_services.gd:1732-1745`; `probe_palace.gd:5888` |
| S9 | Q6 still open (Rebonack ver-2 ramp, `Projectile_udd` flicker, Thunderbird death ceremony). D3 HUD inside the shaken/shaded surface (`HUD_Draw_0.gml:1`) — user decision D-8 |

Proposed `CLAUDE.md` wording (workers may not edit it; user to decide): probe list plus
"Gate: `-s tools/check_scripts_compile.gd` must print failed=0. Automated runs write saves only
under `user://soak_slots/` or `user://probe_slots/`."

## 4i. Wave 5 record (2026-12-21/22) — IN PROGRESS

Scratch (outside the repo, may not survive): `F:/temp/z2_w5/` — audit reports
`audit_r1.md`, `audit_r2.md`, `audit_baseline.md`, `audit_save.md`, `audit_boss.md`, `audit_boss2.md`,
`audit_main.md`, `audit_main2.md`; worker reports `report_*.md`; gate/soak logs; `lib.sh` (test
helper: `run <root> <outdir> <name> <godot args>`, private `APPDATA` per run, so runs can go in
parallel and never open the real saves). Soaks run with `--fixed-fps 60` before the `--`: logs
identical to real time on 3 compared soaks, 4-7x faster. `gate.sh`/`boss.sh`/`sweep.sh` are superseded.

**Committed**

| Commit | Content |
|---|---|
| `1a1e1f7` | R1 enemy RNG parity (complete) + R2 boss/core RNG (interrupted, partial) |
| `1a5aa9b` | W5-SAVE: file-start puzzles wired into `_begin_nextlife` (`FileSelect_Step.gml:94-165`); existing saves keep what they hold; one 54-word LOREM; tablet text from file-start data; rando logic and file start share `SaveGame.roll_puzzles`. Auditor: 0 Critical / 0 Major / 5 Minor |
| `9c13eb4` | W5-BOSS: Carock ATK_2 edge and soundwave, Horsehead 8-bit distance, Ganon1 walk, Ganon3 ignite draws, shake on Ganon1/2/3, ShadowLonk duel from the GML, single body-touch launch, no Thunderbird touch damage, drown ends at the view edge (`PC_update_1.gml:33`), spell flash counted in every player mode. Second audit: 0 Critical / 0 Major / 3 Minor |
| `37d94da` | W5-MAIN: Escape no longer frees the player, overworld pause, overworld RNG order, encounter zones, fairy and special encounters, CONTINUE refill, room-start engine draws, game-over XP rounding, Barba soak driver, `--rngseed`. Second audit: 0 Critical / 0 Major in the patch / 4 Minor; 1 Major already in HEAD (P1) |
| `3ca0555` | W5-ENEMY + W5-HUD: audit_r1 M1-M9 / m1-m11, Blaze, contact rule, Iron Knuckle and Moa from the GML; HUD inside the shaken and shaded picture (D-8), hidden on the overworld; landing cells from `dm_rm`; wise men and sword teachers; view shake; fall scene. Review of it: 0 Critical / 9 Major / 16 Minor, fixed in the next commit |
| `822634e` | W5-REVIEW: the fixes for that review, see below |
| `a3acec5` | W5-ENEMY2: every regular enemy and the Kakusu family rewritten to follow its GM script call by call, see below |
| `b5a7e4b` | W5-FLASH + W5-CRYSTAL: palette flashes, palace crystals, final barrier, no saving outside GM's save points, see below |
| `aa90876` | W5-PLAYER, first half: Link's frame, sword, beam, flame, pickups and touch damage follow their GM scripts, see below |
| `b2850e4` | W5-PLAYER, second half: room changes, exits, lifts, the Maze Island exit puzzle, see below |
| `67f3115` | W5-DIVERGE, first part: solid objects (platforms, raft, push blocks, smashers, Ganon), see below |
| `2a1860c` | W5-DIVERGE, second part: palace blocks, Kakusu, doors, waterfall, shots, live room palettes, see below |
| `d43d0b5` | W5-DIVERGE, third part: menus, input order, options and window, boss arenas, Triforce wall, jokes, see below |
| `048b4ac` | W5-BOSS2 + R3: walking bosses, Barba, Thunderbird, spike balls, Balshot, GM's keyboard, chimney and second Moai cutscenes, see below |
| (this commit) | W5-TAIL: scenery and sky, moving water, palace maps, items, picture height, townspeople, controller, continue, see below |

**Lead gate at `f54b9de` (= `1a1e1f7` code):** compile 148/0; services 362, player 154,
enemy_ai 1105, palace 771, overworld 207, ui 465, load_all OK; boot + 12 soaks; 663/663-room
sweep clean. Boss fights through real input, 3 runs each, deterministic: Ganon1 killed; Ganon2
killed (hp 0 at f8372); **Barba not killed** (scripted PC walks into pit 256..304 after the first
hit and sits in lava under `--god`); **Ganon3 not killed in 110000 frames** (pools 0/0/4 at
f94312). Both unproven as driver-only until W5-MAIN item 13 and a longer Ganon3 run.

**Lead gate on the boss + main batches (2026-12-22):** compile 148/0; services 369, player 154,
enemy_ai 1195, palace 771, overworld 307, ui 510, load_all OK, 0 FAIL. Boot, 8 rooms, 3 overworld
runs, Horsehead, Helmethead, Carock, Gooma, Barba (seeds 1-3) clean. On the boss batch alone:
Thunderbird, and Ganon1 (plain and through the SUMMON corridor), Ganon2, ShadowLonk, Ganon3, 3 runs
each with identical logs, all won. The 663-room
sweep is clean on the boss batch alone and again on both batches together.

- **Barba** at `f54b9de` was a real bug: half of GM's drown condition was missing, so Link sat in
  lava for ever. Fixed; the soak driver also crosses the pits and restarts after a death.
- **Ganon3** only needed a longer run: hp 0 at f124812, ending reached. Use `--frames=160000`.
- **Carock `--walk=L` was a false pass** (Link stuck in lava). Use `--spawncell=49,20`, no walk.

**Lead gate on `3ca0555`:** 55 runs, no errors: compile 148/0; services 369, player 154,
enemy_ai 1254 (8 runs), palace 771, overworld 372, ui 513, load_all OK; every boss fight won;
663/663-room sweep clean.

**W5-REVIEW (review fixes)**
- Standing user ruling (2026-12-22): this is a straight port. Where port and GM differ, GM wins,
  without asking. D-3 (keyboard defaults) falls under it.
- Snaraa, Boggnipp and FieryMoa rewritten from the GML: the sword had no effect on them.
- A clank stops the body contact of that frame and has no cooldown; contact needs the enemy
  inside the view vertically; round traps hit as circles; any enemy's end stops a screen shake.
- Iron Knuckle: blade box, shield, sword and contact before the move. Rebonack's knight: arena
  clamp, tokens from `counter1 & 64`, three stun counts a frame.
- The spawn row's `_Size`, `_Reset_y` and `_AgroDistance` reach Blaze, FieryMoa and Snaraa.
- Room entry: nothing moves for the first of its two frames (`EnterRoom_SpawnGO_DELAY`), counter1
  starts at 38; the spell history restarts in each room; a dialogue ends silently on leaving.
- Death Mountain and Maze Island rows added to `ow_exit_table.json` (the extractor skipped them).
- `probe_overworld.gd` takes `-- part=1` / `-- part=2`; without it, it runs everything.
- The fix round had no second independent review. The lead compared the three rewrites with the
  GML; what that found is W5-ENEMY2 below.

**Lead gate on W5-REVIEW:** 56 runs, no errors: compile 148/0; services 369, player 154,
enemy_ai 1273 (8 runs, same count each), palace 771, overworld 307 + 74, ui 513, load_all OK, 0
failed checks; every boss fight ended; 26 rooms and 3 overworld runs clean. Sweep: 663 rooms, 0
failed.

**W5-ENEMY2 (enemies call by call)**
- `game_obj.gd` has one function per GM call (`go_begin`, `go_cam`, `go_cs`, `go_update_y`,
  `go_land`, `gob_1`, `gob_2`, `gob_2a`, `gob_2b`, `collide_pc`). An enemy tick is its GM script,
  line by line, on those. The old `combat_tail` is left only in `boss_horsehead.gd` (W5-BOSS2)
  and `enemy_float._tick_bubble` (generic rows). Do not add new callers.
- Sensors come from the `cs_off` row (`extract_combat.py`, `combat.json`, `set_cs_row`).
- Only the enemies that test `stun_timer` in GM stop when hit; the others keep acting.
- Everything made as a room starts faces left: Link is still at x 0 (`dir_to_pc_1.gml`,
  `GameObj.pc_unplaced`). Later spawns face him.
- Kakusu: `kakusu.gd` rewritten whole. Its real-room checks are `_w5k_kakusu_rooms` in
  `probe_overworld.gd`.
- `hp` is gone from the enemy classes: use `cur_hp`.
- This batch had no independent review.

**Lead gate on W5-ENEMY2:** 56 runs, no errors: compile 148/0; services 369, player 154,
enemy_ai 1292 (8 runs, same count each), palace 770, overworld 307 + 74, ui 513, load_all OK, 0
failed checks; every boss fight ended; 26 rooms and 3 overworld runs clean. Sweep: 663 rooms, 0
failed. After it, one line in `main.gd` (the hint ledge's layer) and its check: compile,
overworld part 2, DthMt_015 and PalcA_222 re-run clean.

**W5-FLASH (hit, death and bubble flashes)**
- `Palette.flash(node, phase)` draws a node with one of the four `dg_PI_SEQ` row 0 palettes
  (Link, orange, red, blue mob) and leaves its `material` alone. `GameObj.pal_flash()` calls it
  each frame from `stun_timer`; override `udp_flash()` for objects with their own rule (Bubble).
- Gone: `hit_flash`, brightness tints, `Health.tick(host)`. Bosses use `stun_timer`.
- Bumper is grey while it recharges; Gellzem's eyes flash alone; Shadow Boss 2 uses the spell
  palettes.

**W5-CRYSTAL (palace crystals)**
- `Player.crystals` = `f.crystals` (bit n-1 = palace n). `Player.palaces_done` is its bit count;
  setting it to n places the first n. Save key `crystals`; old saves are converted from the used
  statues, then the count (`SaveGame._old_crystals`).
- `crystal_holder.gd` is `CrystalHolder_init2/_update/_udp`: 78 px over the floor, 3 px wide touch
  on the ground, 1 px a frame, fanfare, then a refill of 2 HP and 2 MP every other frame. The old
  one put the socket at the row's y, so in PalcA_012 Link could not reach it.
- `crystal_barrier.gd` is `Barrier_update_2/_2a/_draw`: a pillar per palace crystal, idle pillars
  hurt during the ceremony too and always throw Link left.
- The game no longer saves after a boss, after Shadow or at the statue. GM saves only from the
  save screen, the save NPC and the file menu.
- Soak: `--watchcrystal`, `--crystals=<bits>`; `--placecrystal` now sets the room's own palace bit.

Gate: compile 148/0; overworld 307 + 79, enemy_ai 1291, ui 513, palace 768, player 154,
services 368, load_all, all 0 failed; 56 frame-run gate clean; 663-room sweep failed=0; the
two crystal rooms played through (`crystal rite -> level-up -> pillars`) without an error.
No independent review was run on this batch.

**W5-PLAYER, first half (Link)**
- `Player.tick` is `PC_update_1`, `update_2` is `PC_update_2`; main runs `update_game_timers` and the
  steps between them at their `g_Step_A2` places. A dialogue runs the whole of A2 and only holds Link.
- Timers from the slow clock (invulnerability blinks in its last two units only); the hit, attack and
  frenzy timers cross a room change (`Player.carry_out` / `carry_in`).
- Touch damage takes experience for the enemies GM marks (`combat.json` `xp_drain`).
- `player_shot.gd` is the common part of the beam and the flame: one shot at a time (two with the
  upgrades), through walls, own palette cycle. Link's flame no longer wakes a dormant bubble.
- The second sword box (`SwordHB2`) never wounds; it clanks off armour (`GOB_body_collide_pc_sword.gml:62-66`).
  Item boxes come from their GM `BodyHB` rows. A stab into Ganon1's body clanks.
- Fairy rescue to the last safe floor for item 256 and 64 HP; spikes take 16 HP whatever the shield.
- Cutscene_GameEnd_1A holds the pose `HOLD5`.
- Not done here: `btm_inst` is never written (W5-DIVERGE, the solid-instance model); `hurt_cd` is still
  read by Barba, Gooma, Horsehead, Thunderbird, Balshot, SpikeTrap and PushableRefresher (W5-BOSS2).

Gate: compile 149/0; overworld 307 + 79, enemy_ai 1291, ui 513, palace 770, player 157,
services 368, load_all, all 0 failed; 56 frame-run gate clean; crystal rooms clean; 663-room sweep
failed=0. No independent review was run on this batch.

**W5-PLAYER, second half (room changes and exits)**
- `main._update_change_room` is `update_change_room`: 43 blank frames (9 + 34), 8 more into rooms with
  8 or more graphic layers or over 4 pages, 148 with the fall picture, 35 after a death or CONTINUE.
  The music waits until the room shows. `_enter_room`, `_spawn_pc_at_exit` and `_pc_spawn` are
  `PC_spawn` with its 9-frame walk-in.
- `_check_exits` holds the exit rules of `PC_update_1c`: sides once Link's middle is off the edge,
  pits 56 px below, doors with Up pressed anew on the exact floor row, the two town pipes, lifts.
  Out of the world leaves by the entry exit; so does a death.
- `Elevator` is rewritten on its scripts; the four Maze Island cage lifts wait at their rows
  (`exit_rows` in `spawns.json`), and the `_MazIs_BB` exit puzzle works (`exit_sequence`).
- The fall scene starts on the frame of the room change. An exit without a destination lands at
  cell (79, 91). The encounter sound also plays on special cell (163, 99).

Gate: compile 149/0; overworld 307 + 95, enemy_ai 1291, ui 513, palace 769, player 158,
services 368, load_all, all 0 failed; 56 frame-run gate clean; crystal rooms clean; 663-room sweep
failed=0. No independent review was run on this batch.

**W5-DIVERGE, first part (solid objects)**
- `GameObj.solid_insts` is `g.dl_solid_inst`: objects are solid by their own box, for Link, enemies,
  shots and drops alike, and nothing writes into the shared solid grid for them any more.
  `cs_sensors.gd` asks both. On it: PlatformA, PlatformRaft, SmasherTrap, BlockB, Pushable, its
  refresher, Ganon1 and Ganon2; the sword clanks on them.
- Shots meet walls at their middle (`_proj_cs`); Rock3 and the ver 2 bubble burst there.
- Pushables follow `Pushable_update`: saved across rooms (`SaveGame.pushable_rooms`), and one that
  falls out of a pit arrives in the room below. `drop_fall.gd` is the shared fall of dropped items.
- `scripts/gml_branches.py` resolves the constant branches the extractors used to read both sides of
  (`Rando_RauruPass_VER` 3, `FileCleaning01_STATE` 0, `mod_OldKasutoFire` 2, `mod_P5HorseHead` 1).
  Data that changes: `WestA_097` 7 to 1 spawns, 6 to 2 exits, floor row 54 to 52; `PalcE_018` 9 to 5
  spawns; Old Kasuto loses doubled fires.

Gate: compile 150/0; overworld 307 + 95, enemy_ai 1291, ui 513, palace 790, player 158,
services 368, load_all, all 0 failed; 195 object soaks clean; 56 frame-run gate clean; crystal rooms
clean; 663-room sweep failed=0. No independent review was run on this batch.

**W5-DIVERGE, second part (objects, shots, palettes)**
- Falling blocks and their spawner, Barba's third volley, the Maze Island Moai with each defeated
  Kakusu's own look, the headstone ghost (`_WestA_38`), the lava wall of `PalcZ_011`, locked doors
  (they push Link back; enemies and shots pass), Nabooru's waterfall (`_EastA_59`), the shadow
  boss's fall, the credits' first scene and the fall picture follow their GM scripts.
- Shots: facing, spin, colour set per kind, Goriya's boomerang after a shield hit, thrown flames
  that burn on the floor.
- Palettes are read from the live room palette (`p.pal_rm_curr`): palace enemies and bosses, the
  second quest's bosses, heart pieces, street enemies, disguised Link and the cucco, dark rooms,
  Ganon's crystal and slime, the red set under the pause menu.
- `scripts/extract_enemies.py` + `data/enemies.json`: palette and version columns from the GML.
- Unseeded `randi()` calls left in game code go through `GmEngineRng`.
- Overworld encounter zones of the north-west start region; town houses belong to their town.

Gate: compile 150/0; overworld 307 + 95, enemy_ai 1292, ui 513, palace 793, player 158,
services 368, load_all, all 0 failed; 56 frame-run gate clean; crystal rooms clean; 663-room sweep
failed=0. No independent review was run on this batch.

**W5-DIVERGE, third part (menus, input, options, arenas)**
- `ui/pause_menu.gd` rewritten from `PauseMenu_*`: window ladder, item grid, dolls, containers,
  map paper, scrolling palace map, page turning; `ui/menu_director.gd` shows and hides objects as
  GM does. `Palette.GUI1/GUI2`, `Palette.draw_menu_frame`. HUD, level-up, file select, death
  screen, quit box and graphics editor use the same colours and the shared cursor input.
- One `GameInput.poll()` per frame at GM's place (`Input_update2`), keys first
  (`GameInput.poll_keys`), then the window, quit box, options, room change, A1, A2.
- `ui/options_menu.gd` rewritten: states, pages, window handling, default scale 4, FORCE GAMEOVER
  through the quit box. Music plays at GM's level (the port's extra -6 dB is gone).
- Title crawl runs on a silent copy of its music, as in GM; headless runs count frames.
- Boss arenas and seal gates from `Boss_init_2`. The second quest's Triforce wall
  (`barrier_wall.gd`, obj 202) opens with its ceremony.
- `scripts/secret_jokes.gd`: GM's two hidden jokes (`d_l0__oo__0l_b.gml`).
- Drawing: moving enemies one step behind their hitbox (`GameObj.drawn_at`), a tall Geldarm's two
  explosions, Ganon3's sky through `main.backdrop_color`, a room's objects hidden until
  `go_spawn_enter_room`.

Gate: `gate2.sh` 56 runs, all exit 0, no failed check; compile 151/0; crystal rooms and the six-pillar barrier soak clean; room sweep 663 scenes, 0 failed. Known: `probe_enemy_ai` and `probe_palace` end with an engine message (`Pages in use exist at exit in PagedAllocator`) from test players they never free; no game run shows it

**W5-BOSS2 + R3 (bosses that walk, traps, keyboard, two cutscenes)**

- `boss_walker.gd` (`BossWalker`): the frame Horsehead, Helmethead and Gooma share
  (`Boss_update_2/3/3a/3b.gml`): short legs, a turn toward Link only every 32 frames, pushback
  from hits, shield before body. A blade or ball doubles Link's launch and turns the boss
  (`GOB_sword_collision_1a.gml`). Gooma draws back 47 frames, lashes 15, rests 32.
- Order of a sword contact (`GOB_body_collide_pc_sword.gml`): clank, up-stab stall at every
  contact, one wound per swing, pogo, damage. The port's 16-frame `hurt_cd` is gone from
  Barba, Thunderbird, Balshot and the spike balls.
- Barba is hit and touches only with BodyHB row 5 (17 x 25 at the head), only while the whole
  head is on screen, and hurts the frame after the touch (`Barba_update.gml:12-20`). The neck
  was never a target.
- Spike balls: data rows for sensors, body and colour (rollers are blue, not red); the sword
  clanks, with the SWORD item it destroys them. Balshot reads `_Delay`, `_Projectile_Object`
  and `_Projectile_Attack_Level` and does not hurt by touch.
- The giant Bot (`BoBoA`) is 32 x 32 (`spr_Placement_32x32`); at 16 wide its picture stood 8 px
  left of its body box.
- D-3: keyboard as in GM: WASD or arrows, Space jump, Ctrl attack, T magic, Enter pause; both
  directions of an axis can be held at once. The port's debug letters need a plain key press
  (no Ctrl/Shift/Alt); the heal key moved from T to F8, and on 2026-12-24 to F2
  (F8 shows the version, as in the original: Surface_Step.gml:95).
- `cutscene_chimney.gd` (obj 284: `_TownA_54`, `_57`, `_6E`) and `cutscene_moai2.gd` (obj 290,
  `_TownA_54` from `_EastA_1B`) run at the end of the frame (`cutscene_update`).
- Medicine plant without the bottle's liquid; `GameAudio.fire_hold` removed (unused).
- The leaked-player exit message of `probe_palace` / `probe_enemy_ai` is gone.
- OPEN, only the original can tell: the five bumpers of `_MazIs_FE` get their arguments as
  text (`rm_data_init_MazIs_A.gml:761-765`), which `Blooby_init2.gml` reads by position. The
  port moves them as the text says.

Gate: compile 154/0; probes services 368, player 164, enemy_ai 1297, palace 802, overworld 307+101,
ui 541, load_all, 0 failed; 56 soak runs (every boss beaten in its soak, four long walks, overworld)
and the crystal rooms clean; all 663 rooms 120 frames each, 0 failed.

**W5-TAIL (what was left of the "copy the original" list)**

- `scripts/extract_niao.py` runs the `rm_data_init*.gml` scripts line by line, with the room-size
  names worked out per room (`set_rm_data`), and writes `niao.json` keyed by ROOM: 257 rooms, 385
  objects. `extract_backdrop.py` uses the same rooms; the old one took the last colour of a script
  and gave Maze Island fields, the Great Palace road, Bulblin and others a wrong or black sky.
- `scenery.gd` (`Scenery`): clouds (1324), storm cloud cover (1329), fountain water (1340), fires
  (1342), wall pictures, skulls and the trophy (1350). The port's invented `cloud_layer.gd` is gone.
- Liquids and animated tiles scroll in every room (`TileWorld.liquids`, `scene_anims`); overworld
  water moves.
- Palace pause maps: `extract_dungeon_maps.py` looked lifts up under zero-padded room names and lost
  every floor but the entrance's. Palaces 1-8 now have 79/102/80/98/130/136/393/78 cells and all
  their rooms. Explored pages uncover by room.
- `update_draw_xy.gml`: enemies, townspeople and items are drawn 1 px under the object
  (`DRAW_YOFF`, `GameObjectB_init.gml:5-8`, `NPC_init1.gml:7`, `Item_init.gml:4`). The port drew
  them all 1 px too high. `GameObj.draw_y` is set by `gm_slot_register`; `NO_DRAW_YOFF` lists the
  kinds that set it back to 0.
- Items (`Item_udp`, `Item_init_2`, `Item_update_1`): container pieces are held up as the container
  they go into, blinking; short tune for a piece, long one when it fills a container; flash only for
  items to keep; heart piece alternates two pictures; the sword lies upside down; the fairy hovers.
- Townspeople (`NPC_7_udp`, `NPC_9_udp`, `NPC_4_udp`, `NPC_draw`): wise men move while idle; the
  Bot in the house rolls and squashes with eyes; the Ache hangs upside down; Bulblin's flyers hover
  and its wizard has wings; the ferryman's portrait on Bagu's wall; one time in eight the
  "WITH BOOTS" man stands behind the wall (`NPC_init2.gml:297-304`).
- Bulblin's passers-by are the four monsters of `Spawner_NPC_update.gml:50-160`, with their own
  words. The Triforce Keeper moves before the shadow fight; in the second quest she stands 16 px
  further left and has no Triforce beside her (`Cutscene_ShadowBoss_1_update.gml:9-17`).
- Talking runs in the townsperson's own step, after Link's (`NPC_update_1/_2.gml`): body box
  against body box (`GOB_body_collide_pc_body_1a.gml`), not a fixed 22 x 28 px; the greeting stops
  the stab (`NPC_activate_dialogue.gml`); someone at a door is heard before a passer-by. People look
  left as a room starts and turn to Link every 64th frame; a door lady turns to her door while the
  text is still up.
- `extract_dialogue.py`: nine entries were lost (names joined with `string_upper`, and the very first
  one), so 13 signs in Rauru, Bulblin and the fast-travel caves showed a random text; of several
  wordings (`switch (1)`) the last one won, not the one GM picks (4 texts). `extract_spawns.py`: the
  locked church door in Mido has its text (`rm_data_init_Town_A.gml:296-297`).
- Controller table and names, continue rule (`cont_town`), flute whirlwind, low-life beep in the
  ending, bubbles on chains, Ganon counters: as in GM.

Gate: compile 154/0; probes services 371, player 177, enemy_ai 1307, palace 857, overworld 307+101,
ui 549, load_all OK, 0 failed; `gate2.sh` 56 runs, all exit 0. Room sweep: 663 scenes, 661 clean;
`EastA_102` and `EastA_103` lost their storm cover (`ShaderMaterial.duplicate()` clears the original's
parameters without a display). After the fix (`Palette.reordered`) the 210 rooms with scenery were
swept again, 0 failed.

**Debug keys behind a switch (user decision 2026-12-22):** the port's own debug keys, the speed and
room texts, the debug panel and the free camera need `DevFlags.keys_on()`: DEV TOOLS STATE
(`g_Create.gml:9` starts it at 0, saved in the preferences), `--debugkeys`, or a launch that opens a
room directly (`MenuDirector.wants_title` false). `Main._sync_debug_keys` hides the texts and undoes
speed, freeze, hitboxes, panel and light when the switch goes off. GM's own letter keys
(`Input_GameTesting.gml`: I, K, J, L, H, R, Z, E, U, V) are still not ported, see DEFERRED.md. Gate: compile 154/0; overworld 315+101, ui 552, the other
probes unchanged, 0 failed; `gate2.sh` 56 runs, all exit 0.

**Dark rooms (playtest 2026-12-22):** a room was built at full light and darkened by its first A2
step, so every dark room flashed up bright between the black screen and that step.
`_room_start_light` now sets the light at the end of the room's build (`g_Room_Start_2.gml:10-60`:
0, the candle, the torches that come lit). `_apply_backdrop` no longer touches the light, so the
options menu cannot relight a room either. The dark class is a value of the room, not of its map
(`p_Room_Start.gml:166`): `rooms[..].dark` in `spawns.json`, evaluated by `extract_spawns.py`; the
old list by map missed the 48 rooms whose class is written as `"_Dark" + hex_str(..)`. The two
`_Brightness2` torches (`_EastA_64`, `_EastA_65`) light their rooms alone. Gate: compile
154/0; overworld 315+115, ui 552, the other probes unchanged, 0 failed; `gate2.sh` 56 runs, all exit
0; the 288 dark maps swept, 0 failed.

**Sprites after the room (playtest 2026-12-22):** the torches, items, doors and lifts made with the
room showed on the picture that ends the black screen, were hidden on the next one and came back
with Link on the third. `_hide_unspawned` now hides them at the end of the room's build. The two
pictures without sprites stay: they are GM's `EnterRoom_SpawnGO_DELAY = 2` (`g_Create.gml:2027`,
`g_Step.gml:82-92`; `Surface_Step.gml:8-14` stops clearing the screen on the step the change timer
reaches 0). Gate: overworld 315+118, the other probes unchanged, 0 failed; `gate2.sh` 56 runs, all
exit 0.

**A shader built on the picture Link appears in (same day, second report):** every room makes a new
`Player`, and each made its own `Shader`. The engine builds a shader when something is first drawn
with it (`drivers/gles3/shader_gles3.h:189`), so that work fell on the very picture with Link and
the enemies while the empty room stayed on screen. All palette materials now share
`Palette.swap_shader()`; never give a sprite a `Shader.new()` with `SHADER_SRC` again. With
DEV TOOLS STATE on, `_log_room_gap` writes `ROOM_GAP <room> <ms>` to `user://logs/godot.log`; GM's
two pictures are 33.3 ms. The user's run after the fix: nine rooms, 31.4 to 33.8 ms, and they call
it fixed. (There is no number from before the fix.)

**Appearing blocks in `_WestA_21` and `_EastA_B1` (obj 262):** `if (seq_dir)` was read as true for -1, so
for whoever came in by the right exit only the first block, at the far left, ever appeared. The
sequence now starts at the last block and runs left, as in GM.

**Debug jump under an open menu:** `G`, `[`, `]`, `F9`, `0` and `F11` took Link away and left the
pause or level-up menu open on him, so the game hung with an error every frame (seen in the user's
log). They now close the menu first (`MenuDirector.drop_menu`).

**Audits of `df52eb7..1a1e1f7` (read-only, static)**

- R1 (enemy files): RNG conversion correct. 9 Major / 11 Minor, of which 1 Major on an R1 line
  (Leever surfaces 8 px right, `Leever_update.gml:18-31`); the rest pre-existing enemy logic
  (Geru double counter step, Moblin/Daira v1/Geru aggro range, Tektite facing + shot counter,
  RockGeru ver 2, Kakusu airborne X, Moa, Goriya/Daira 24-frame telegraph). → task W5-ENEMY.
- R2 (boss/core): items 1, 2, 5 done and correct; 3 partial (fixed in `1a5aa9b`); 6 and 8 not
  started. New: Carock ATK_2 start edge (`Carock_set_Attack2x.gml:1`, `!!(-1)` is 0), ShadowLonk
  grounded AI, Horsehead 8-bit distance, Ganon3 ignite draws. → task W5-BOSS.
- **Errors in the old item lists (do not act on them):** S3 upward `get_ground_y` — GM also
  returns `(row+1)<<3` (`get_ground_y.gml:32-34`, `!(-1)` is 1), port is right; the audio 25 %
  gate (`get_audio_theme_track_random.gml:37`) never fires in GM (key written as
  `name+"_Rando_Value01"`, read as `"_Rando_Value01"+name`); `probe_palace.gd:5888` is not a
  source grep; the Blaze timer note (port and GM both hop at F+128); Mago `mod_MAGO_ADJ2`
  ships 0.
- Baseline semantic-debt list (16 items): 11 fixed, 1 wrong, 1 deferred (D-3), 3 open Minor
  (`enemy_bot` `_bit_seq` + wrong counter, game-over XP rounding, overworld RandomOG index).
  New Major: **Escape deletes the player** (`main.gd` debug arm shares the key with the quit
  box), **Blaze ember damages the PC** (`Blaze_update.gml:14-17` only extinguishes),
  **overworld pause unported** (`Input_update2.gml:29-47`). → W5-MAIN / W5-ENEMY.

**Tasks**

| Task | Scope | State |
|---|---|---|
| W5-SAVE | audit_r2 D2, D3, D4, D7 | committed `1a5aa9b` |
| W5-BOSS | audit_r2 D1, D5, D6 (Ganon1 lock 1019), D8, D9 (Ganon3), D10; boss probe debt | committed `9c13eb4` |
| W5-MAIN | baseline 8b, 11, 12, S1-S6; audit_r2 D9 (non-boss), D11; audit_save M2, M4; Barba soak driver + `--rngseed` | committed `37d94da` |
| W5-ENEMY | audit_r1 M1-M9, m1-m11, probe findings; Blaze 16a-16f; `enemy_bot` rank | committed `3ca0555` + W5-REVIEW |
| W5-HUD | Part A: audit_main2 P1 (`_ow_from_enc` survives CONTINUE/title/load) and Minors 1-4, flash under dialogue, ShadowLonk spawn +8, `smoke_rooms.gd` lines. Part B: D-8, HUD inside the shaken/shaded surface | committed `3ca0555` |
| W5-ENEMY2 | Stun, wall and floor sensors, order of contact, sword and movement, Kakusu family | committed `a3acec5` |
| W5-FLASH, W5-CRYSTAL | Palette flashes; palace crystals and saving | committed `b5a7e4b` |
| W5-PLAYER | Link's own frame (first half); room changes, `PC_spawn`, exits, pipes, lifts (second half) | committed `aa90876` + `b2850e4` |
| W5-DIVERGE | Every place whose comment admits a difference from GM (`grep -iE "diverge\|simplif\|approximat\|deviat\|port-only"` in `scripts/`, `ui/`), e.g. ITEM page layout (`PauseMenu_draw_inventory.gml`), PlatformA clip, SmasherTrap head, fairy rescue target, Barba's third volley; first the solid-instance model (`g.dl_solid_inst`, `cs_btm_inst`) | solid instances: `67f3115`; objects, shots and palettes: `2a1860c`; menus, input order and boss arenas: this commit. Done; what is left is in DEFERRED.md |
| W5-BOSS2 | audit_boss2 n1-n3 and `boss_ganon3.gd:1183`, `:1332` (done in W5-REVIEW); Gooma attack brain; drown rescue needs item 256 and 64 HP; `stun_timer` frozen in Locked/HoldItem; `sword_box` +2 / `mod_PCSword2` | done (the last three already with W5-PLAYER) |
| R3 | §4h S4-S7 | done; S7 is the developer start option only (rooms entered by an exit are fine) |

Open notes: rando item placement now depends on Godot's `RandomNumberGenerator` through
`GmEngineRng` until the D-7 port-owned generator lands (audit_save M1); a rando file registered
before `1a5aa9b` can keep a tablet/logic mismatch until re-registered.

## 4j. Wave 6 record (2026-12-24)

User request: enemy poses as in GM; finish the randomizer leftovers. Five agents, one worktree each.

- **Poses:** `GameObj.vitals_tick()` is update_EF11; it calls the virtual `udp()`, which stores what
  the thing is drawn with (`udp_*` members); `_draw` reads only those. New things must do the same.
  `can_draw` is GM's `can_draw_self`: cleared every step (`g_Step_A2.gml:7`), set by update_EF11.
- **Randomizer screens:** `ui/file_select_rando.gd`, `ui/rando_ui.gd`, `ui/rando_info.gd`; the RANDO
  OPTIONS page in `ui/options_menu.gd`. Its states are global (`RandoData.state(id)`), as in GM.
- **Overworld marks** of the two maps: `scripts/ow_item_marks.gd`, in every file.
- **Save bug, older than this wave:** taken items came back after a load (float row numbers).
- **XP** of Carock, Gooma, Barba and Thunderbird corrected (GameObjectData_Create.gml:1944-1973; the
  shipped `extracted/code` has the same rows).
- **Not gaps after all:** CappA and RockGeru `_Clms`; GM's randomizer never places either.

Gate on the final tree: all suites pass (overworld 337+134, services 453, enemy_ai 1378 x8, palace
874, ui 683, player 177, load_all), compile 157/0, 56 runs without a script error; all 663 rooms run clean.
Sword kills driven in 33 real enemy rooms: 91 kills, each body drawn for all 37 steps. Rebonack's
knight in PalcC_012: 255 steps, hidden from timer 103 on.

What the user should look at: `notes/PLAYTEST_WAVE6.md`. What stays open: DEFERRED.md, "Wave 6".

## 4k. Seeds of the original (2026-12-24)

User decision: a seed of the original builds the same world in the port.

- **Dice:** `core/gm_engine_rng.gd` gives the numbers of the original's runner. `RandoGen` rolls in
  GM's order. A `choose` is one draw and an `irandom` two, so a roll must use the call GM uses.
- **Proof:** 319 worlds (300 of them with random settings), made by a private copy of the original, are equal row
  for row, and 36 file starts too. Six worlds and the 36 starts are pinned (`seeds_`,
  `godot/tests/rando_gm_worlds.json`). To make more: `scripts/rando_oracle/README.md`.
- **Port bugs this found:** the palace shuffle could move the way out of the end game; the towns'
  other pictures were chosen by tile file, not by room; wall cells with the first tile of a sheet
  kept the old wall; rows of platforms shifted the numbers of the rows after them.
- **Files made before this** keep their world. A new file with an old port seed gets another world.
- **Gate on the final tree:** all suites pass (overworld 337+134, services 463, enemy_ai 1380, palace
  874, ui 683, player 177, load_all), compile 157/0, 56 runs and all 663 rooms without a script error.
- **For the user to look at:** `notes/PLAYTEST_SEEDS.md`.

## 4l. Bug sweep after the port (2026-12-24)

Six auditors compared the port with the original side by side; 104 candidates, 102 confirmed, all but one
repaired, and 13 more faults found on the way. Reports: `_sweep_reports/` (not in git), summary
`_sweep_reports/BUG_SWEEP_SUMMARY.md`.

- **Stopped a game before:** no raft could be boarded; the wise man's house in New Kasuto stayed shut; the
  CONTINUE screen took no key after OPTIONS > FORCE GAMEOVER, or in a cutscene; rooms of a SHUFFLE SCENES game
  had no enemies and no lifts.
- **Two traps worth knowing:** in GML `!(-1)` is true (every value up to 0.5 is false), and rooms, not tile
  files, carry the area, the palace number and the music.
- **Left as it is:** `DEFERRED.md`, section "Bug sweep (2026-12-24): what was left as it is".
- **Gate on the final tree:** all suites pass (overworld 339+223, services 476, enemy_ai 1420, palace 925,
  ui 720, player 207, load_all), compile 157/0, 56 runs, all 793 rooms and one long run from the title through
  saving, loading, death and game over (120 checks) without a script error.
- **For the user to look at:** `notes/PLAYTEST_SWEEP.md`.

## 4m. Bug sweep, second pass (2026-12-24)

Looked for what the first pass broke or missed, at the seams between the parts, under hostile input and in the exported game.
21 candidates: 20 confirmed and repaired, one is only noted; 3 more found on the way and repaired. Two came from repairs of
the first pass. Reports: `_sweep_reports/P2_SUMMARY.md` (not in git).

- **Saves:** `SaveGame.write_text` is the only way to write a save or a randomizer file, `SaveGame.read_json` the only way to
  read one. Files beside a save: `.tmp`, `.bak`, `.damaged`. `save()` returns whether it wrote. What differs from the
  original stands in `DEFERRED.md`, last section.
- **Room change:** `_drop_exit()` drops the way out when a run ends in the middle of a change; the timer runs on, as in GM.
- **Trap worth knowing:** in the exported release program a method of the engine called on `null` through a variable with a
  written type (`var f := FileAccess.open(...)`, then `f.store_string`) closes the program. In the project it is only a script
  error, so check what `open` returns.
- **Gate on the final tree:** overworld 339+263, services 502, enemy_ai 1420, palace 925, ui 724, player 212, load_all,
  compile 158/0, 56 runs, all 793 rooms, the 22 tests of the first pass and 24 new ones, and 3248 places under random keys, half
  of them in the release program: no script error.
- **The tests of both passes** stand in `godot/tests/sweep/` (22 and 24): `pwsh godot/tests/sweep/pass1/run_tests.ps1`, the same
  in `pass2`, each about a minute; `pass2/save_kill.ps1` ends the program while it saves, `pass2/pack_smoke.ps1` exports and
  plays the exported game. Every run has its own user folder; logs go to `%TEMP%/zalia_sweep`.
- **Four slips of the original stay out** (quit box over a talk or the pause menu, flute and Ctrl + Backspace, menus hidden
  during a room change): decided by the user on 2026-12-24, rows in `DEFERRED.md`.
- **For the user to look at:** `notes/PLAYTEST_PASS2.md`.

## 4n. Bug sweep, third and last pass (2026-12-24)

Looked for what the second pass broke, for growth over long runs, at the exported program, and at the port with fresh eyes. Reports:
`_sweep_reports/FINAL_SIGN_OFF.md` (not in git).

- **Repaired:** `_Spawn_Permission` for the healing fairy, the statues and ENIGMA (`main.gd` `record_kill`, `_reward_gone` in
  `stab_statue.gd`); killed enemies of respawn type 1 and 4 have no distance rule any more; ENIGMA leaves statues alone; a save that
  another program holds is not replaced by its older `.bak`.
- **Six small differences** the pass had left for the user to decide now match the original (decided 2026-12-24): `DEFERRED.md`, last
  section, test `godot/tests/sweep/pass2/like_the_original.gd`. The size of the picture in full screen stays as it was.
- **Tests:** `godot/tests/sweep/pass2/third_pass.gd` (40 checks; 12 of them failed before the repairs). `lifecycle.gd` enters a real
  palace now. `fuzz.gd` closes the options during a room change and has the boots in the sea cave: seed 73211 had raised three false alarms.
- **Long runs:** 3 sets of rooms, no count of objects, nodes or connections grew from the 3rd cycle on.
- **For the user to look at:** `notes/PLAYTEST_PASS3.md`.

## 4o. Files next to the program (mods, 2026-12-24)
- **What:** as in Doom. `rm_tile_data`, `ow_tile_data`, `data` and `assets` next to `ZALiA.exe` (or in a `--mods=FOLDER`, also from the
  project: `--mods=...`) go over the built-in files, one by one. Missing or damaged = the built-in one, and `mod_log.txt` says so.
- **Rule for new code:** read `res://data` with `ModFiles.open` / `ModFiles.text` / `SceneLoader.load_json`, the overworld's terrain with
  `OWMapFile.terrain`, pictures and sounds with `load()`, never `preload()`. The test checks the sources for this.
- **How:** `services/mods.gd` is the first autoload (`ModFiles.boot`). Tables are filled up from the built-in ones (`with_missing`); maps
  count as a whole. What a file has in common with the built-in one does not count, so that a whole copy with one change in it does not
  undo another file or the overworld map (`changes`). Pictures and sounds come through a `ResourceFormatLoader` in front of the engine's own (`ModLoader`), which is only
  there when an `assets` folder has something in it.
- **The overworld map** `ow_tile_data/OvrwA_00.json` counts with everything in it. `OWMapTables` reads it by the rules of the original's
  own converter (`Overworld_init_data_1.gml`), `OWMapFile.table` gives the nine tables made from it to `ModFiles.text`, and a mod's own
  tables go over them. For the unchanged map nothing is converted: `tests/sweep/pass2/ow_map.gd` checks that it would give the
  built-in tables, tiles and walls exactly. A new `ow_*` table that depends on the map belongs into `OWMapFile.TABLES`.
- **Found on the way, now as in the original:** the two caves for the item shuffle ($6965, $6057) are shut without it
  (`g_Room_Start.gml:558-583`), and the pause map shows the terrain as it is now (`PauseMenu_udp.gml:155`): `shuffle_caves.gd`.
- **`custom_dungeon_graphics`** of the original is in (up to four sets of palace tiles for the randomizer).
- **Packing:** `python scripts/make_release.py <exported exe> <new zip>`. Guide for players: `docs/MODDING.txt`. Test:
  `godot/tests/sweep/pass2/mod_files.gd`, `ow_map.gd`. Left out: `DEFERRED.md`, last section.

## 4p. Mods folder and editor (stage 1, 2026-12-24; menu and values, 2026-12-25)
- **What:** `ZALiA.exe --mod NAME` plays the adventure in `mods/NAME` (`mod.json`: title, author, start, continue) with its own saves in
  `user://mods/NAME/`; `ZALiA.exe --edit [NAME]` opens the editor. Both work without `--`. From the project: `godot --path godot --edit
  NAME`, then `mods/` stands next to `godot/`; `-- --home=FOLDER` names another place. Plan and decisions: with the user, three stages;
  stage 2 = overworld, stage 3 = texts, pictures. The values of stage 3 came first, at the user's wish.
- **Where:** `core/mod_info.gd` (options, names, `mod.json`, save folder), `core/mod_files.gd boot`, `main.gd _not_the_game` (hands over to
  `editor/editor.tscn` before anything of the game is loaded). Without `--mod` and `--edit` nothing is different.
- **The editor** is GDScript in `godot/editor/`: `mod_project.gd` (tables as the game reads them, undo, writes only what differs, new file
  first, `.bak`), `room_book.gd` (rooms, maps, doors, problems), `entity_book.gd` (kinds, settings), `room_view.gd` (picture and mouse),
  a panel per tab. Every change goes through `ModProject.put`; numbers are floats there as JSON brings them (`as_json`).
- **The person's files:** a save writes only what the editor changed since the last one. A file changed outside is taken over as a step for
  undo when the window gets the focus; changed on both sides, or damaged, it is kept as `X.outside` or `X.damaged` before it is written
  over. A file damaged outside is not taken over and counts as not saved (`_lost`), because the only whole copy is then in the editor. `ModFiles.refused` (file -> why) says what the game cannot use. Panels are built anew only when no mouse button is held and no list
  is open (`Editor._in_use`): a panel must not be freed by its own signal.
- **Entities:** `data/entity_kinds.json` is made by `scripts/extract_entity_kinds.py` (names, groups, settings and how the original writes
  them into its extras), the pictures by `tools/entity_pictures.gd`, which needs a display. A new field in `spawns.json` belongs there too.
- **Numbers:** `core/balance.gd` with `data/balance.json` (Link's levels and start, spell costs, bags, jars, draining, and `enemies` by
  object and version). Built in, it says what the constants say. `GameObj.set_own` reads an object's entry in `set_combat`; the setters of
  `max_hp`, `xp_award`, `attack_level` and `drop_class` let it win over whatever the code sets later. So a new enemy needs nothing but `set_combat`
  (or `set_own`, where it has none). Bosses that are no `GameObj` ask `Balance.value`. A colour that an enemy's init2 sets stays
  GameMaker's (user, 2026-12-25). What has no effect for a kind stands in `Balance.NO_EFFECT`: neither offered nor read.
- **Page and menus:** `editor/values_page.gd`, `editor/menu.gd`. What the page shows as the original's comes from `data/entity_values.json`,
  read off the running game in four areas by `tools/entity_values.gd` (`--area=0..3 --out=FILE`, then `--join=A,B,C,D`). Run it again when
  an enemy's numbers change; `enemy_values.gd` fails if it is out of date.
- **Parts in files of their own (second round, 2026-12-25):** `editor/more/NAME.gd` with `_init(editor)`, named in
  `Editor.MORE`; a name without a file is passed over. They hook in with `EditorMenu.add` (entries), `add_page` / `open_page` (a page in the
  place of the rooms), `trial_args` (more words for a start "From here"), `RoomView.overlays` (draws over the room), `RoomView.pick` (the next
  click). There: `reach` (jump reach, by `editor/jump_reach.gd`), `pieces` (`piece_book.gd`), `trial`, `pack` (`packer.gd`).
- **Walls come with the ground:** `data/tile_walls.json`, made by `scripts/make_tile_walls.py` from the original's rooms; run it again when
  maps change. Painting over is erase and draw; a wall stays while other ground is there. `RoomView.targets` shares the layers of a copy or
  piece out over those of another room: same name, same depth, else the nearest free one on the same side of Link.
- **Map, problems, texts (stage 2 of the second round, 2026-12-26):** each has a file that works everything out without a screen and is
  tested by itself. `room_map.gd` (`RoomMap`: where the rooms of an area stand, lines between doors) and `snapshot.gd` (a room as a small
  picture) with the page `more/map.gd`; `checker.gd` (`Checker`: `ways`, `unreached`, `keys`, and an object that looks for places without a
  way out in slices) with the list in `mod_panel.gd`; `text_book.gd` (`TextBook`: how a text stands in a field, `faults`, who says it and
  when) with the page `more/texts.gd`. Nobody leaves a room by a "Way in from above" (`main.gd _check_exits`): both the map and `ways` know it.
  Packing asks only `RoomBook.problems`, because `Checker` can take minutes.
- **Overworld (stage 3 of the second round, 2026-12-26):** the map is one file, `ow_tile_data/OvrwA_00.json`, and the editor works out all
  tables from it as the game does (`OWMapTables`). Rooms for encounters stand in `data/ow_encounters.json`, new rooms and doors in
  `data/spawns.json`. `ow_book.gd` (`OWBook`, all static, no screen): tiles, entrances, areas, encounters, names,
  `faults`, and what goes along when a town moves. `ow_view.gd` (`OWView`): picture, mouse, tools. `more/overworld.gd` and `ow_panels.gd`: the
  page and its tabs. Entrances are named by room and door, never by their place in the file. Encounter areas that overlap (only an adventure
  has them) count as in the original: `main.gd _ow_zone_name` takes the last of the map, `_ow_zone` the lowest number.
- **Choosing an adventure in the game (stage 4 of the second round, 2026-12-26):** `ui/adventure_select.gd` (`AdventureSelect`, extends
  `FileSelect` for its frame and steering), `Main.Mode.ADVENTURES`. The row ADVENTURE on REGISTER opens it (`FileSelect.ROW_ADVENTURE`,
  the user's order, 2026-12-26; above RANDO), and B on SELECT, which says so when all three slots are full. The file select waits hidden below
  it with name, seeds and settings. A page of its own after the title is gone, also by the user's order: the way from the title to the file
  select is the original's, frame by frame (`adventure_none.gd` has the numbers from before). `can_open()`: only where `mods` has an adventure
  besides `example`, on a phone, or in an adventure; also after `--mod`, which `StartAgain` then leaves out; not after `ModInfo.fixed` options
  (`--mods=`, a trial, a test, a program run with `-s`: tests must not touch what the player chose). A choice is a file,
  `user://next_adventure.txt` (`ModInfo.choose`), and a new start (`core/start_again.gd`), because about 100 files keep tables and pictures
  in `static var`. `ModFiles.boot` deletes the file before it loads anything (`take_choice`), then all is as with `--mod NAME`.
  The starts after that play the same adventure from its title on (the user, 2026-12-26): `user://last_adventure.txt`. It is taken away in the
  same place and written again by `ModInfo.it_runs` after 30 frames of the title or the file select, so an adventure that ends the program
  does so once. `ModInfo.it_ends` writes it as well when the program is closed in good order before that, but not if the title never came (a
  black window). Any choice forgets the one before. Starts with options that say what to play neither read nor change it.
  `OS.set_restart_on_exit` works on Android too, whatever the manual says (tried with 4.7 on an emulator, API 37).
- **Unpacking a zip (`core/unpacker.gd`):** reads the zip's own list and not with `ZIPReader`, which takes 47 s for 5,000 files and believes
  every size it is told. A raw deflate gets a gzip head and tail, so the engine unpacks it and checks sum and size. Everything goes into
  `mods/.unpacking` first. What may be in it is decided in one place, `Packer.belongs`. A new table of the game is allowed by itself.
  `Packer.as_asked` gives every file the capital letters that the game asks for it with: a phone minds them, Windows does not.
  Nothing that was not unpacked here is ever deleted: if there is no recycle bin (Windows then deletes for good and reports success, so
  `_has_bin` looks for `$Recycle.Bin`), the old adventure stays as `NAME (old)`. A Mac writes `ö` as two letters; `ModFiles.joined` puts them
  together in the zip, in the maps and where pictures are looked for.
- **What belongs to what:** `partners.gd` (`Partners.of`: sentence, partners, places, what is missing) with the part `more/partners.gd` (frames,
  the two clicks). `target_i` of `PushableRefresher` is a place in the list of the room, counted from 1: whoever takes rows away writes
  `RoomBook.put_rows(p, room, Partners.renumber(RoomBook.rows(p, room), gone))`. Keys are counted in one place, `Checker.locks`.
- **Pictures of the editor in the tests' work folders** were taken as below, with a job that holds Godot at low priority: it raises itself to
  AboveNormal as soon as it has a window.
- **Never hand a `TreeItem` to `call_deferred`:** when the list was filled anew before the call, the engine crashes (signal 11). Look the
  entry up at the time of the call.
- **`JumpReach` steps Link's own movement** with the tables of `Player`. When his movement changes, `jump_reach.gd` in `pass2` fails.
- **A test "From here":** `core/trial_start.gd` reads `--link=` and `--back`, only with `--mod NAME --trial`. A room that shares its map with
  others starts as itself there (`main.gd trial_room`); `--room=` alone still opens the room that owns the map.
- **Example:** `mods/example`, made by `tools/make_example_mod.gd`; `make_release.py` puts it and `ZALiA Editor.bat` into the zip.
- **Tests:** `godot/tests/sweep/pass2/mods_folder.gd` (starts the program itself), `editor_rooms.gd` (mouse and keys; all maps saved
  unchanged write nothing; two new rooms are played), `editor_kinds.gd` (all 245 kinds and versions are made by the game), `editor_values.gd` (menus, every page, the numbers in the game),
  `enemy_values.gd` (every enemy and trap outdoors and in the Great Palace: as in the original without a mod, with a mod its numbers).
  Second round: `editor_hooks`, `editor_ground`, `editor_layers`, `editor_pieces`, `editor_reach`, `jump_reach`, `editor_music`, `editor_trial`,
  `editor_pack`, `editor_tools`, `editor_small`, `editor_map`, `editor_checker`, `editor_texts`, `editor_partners`, `editor_together`,
  `editor_ow_book`, `editor_ow_moves`, `editor_ow_view`, `editor_ow_entrances`, `editor_ow_areas`, `editor_ow_links`; the page and
  the zip: `adventure_none`, `adventure_select`, `unpacker`. All of them: `run_tests.ps1 -Only editor,mods,jump,adventure,unpacker`.
- **Seeing it without a screen:** a Godot started on a Windows desktop that is never shown draws normally if the script turns
  `RenderingServer.render_loop_enabled` off and calls `force_draw(false)`; then `get_root().get_texture().get_image()`.

## 4p-2. Controllers (2026-12-25)
The original reads the first controller only. An adapter with two sockets shows up as two, the empty one first. By the user's order the
port follows the one on which a button is pressed while nothing is held on the present one (`GameInput.take_over`), and the page EDIT
CONTROLS has CONTROLLER SLOT and AUTODETECT (`_Gamepad_Slot` in the preferences, 0 = AUTO). On that page all of them steer. A controller
without a layout in the engine sends its buttons by number: `BUTTON n`, can be bound. Test: `pass2/gamepads.gd`.
In `take_over` a button counts for two seconds after it went down, and not at all if it was down when its pad was first looked at: a
switch or a jammed button must not keep the pad in the hands out.
**On Android** 33 lines of Godot's own table (Xbox 360, PlayStation, 8BitDo and others) have Select on 15 alone, where Android sends 4:
no magic, and no way to the rows of the REGISTER page. `core/android_pads.gd` puts it on both when the program starts, on Android only;
`scripts/make_android_pads.py` makes it. Tried on the emulator with an Xbox 360 pad, not with real ones. Lines that have another button
on 4 are right as they are: those pads count in another order.

## 4q. Bug sweep over the mods, the editor and the values (2026-12-25)
Everything after the third pass (`907b3eb..3979e19`), six auditors, four repairers and one independent check: 54 faults, all repaired.
Reports: `_sweep_reports/DELTA_VERIFIED_BUGS.md` (not in git).

- **Changed in the game without a mod:** the 17 flames of Old Kasuto (`_TownA_15` to `_17`) have their three sizes and are blue
  (`Blaze_init2.gml:26-68`, `GameObjectData_Create.gml:1019`). With the randomizer's method "Types", versions 2 and 3 of nine kinds have
  their own health and experience when they are always there (`main.gd _enemy_def`).
- **The person's work in the editor** was at risk in six ways (a stroke with the middle button, damaged files, files changed outside,
  numbers still being typed, lost clicks, one file that is held): see "The person's files" in 4p.
- **Traps worth knowing:** `load()` in a `static var` or `const` runs before the mod's folders are known; what is changed on an enemy
  before `set_combat` is lost there; a panel that is built anew inside its own signal leaves orphans.
- **Tests:** new `editor_edges.gd`, `editor_safe.gd`, `mod_numbers.gd` in `pass2`; `like_the_original.gd` has the flames.
- **Not looked at:** what an adventure made in bad faith could do. Advice for players: only adventures of people they trust.

## 4r. Hard mode and enemy variants (2026-12-25)
Ordered by the user, an addition of the port. REGISTER page, between RANDO and DONE: DIFFICULTY Normal / Hard (`_Hard_Mode` in the
file's settings, `FileSelect.ROW_DIFFICULTY`), with or without shuffles. In Normal nothing is different: all 793 rooms, played with fixed seeds, give the same state as before.
For tests: `--hard`, or `HardMode.forced`.

| What | Where |
|---|---|
| the switch, half experience (rounded up), one life, dolls | `core/hard_mode.gd`; the payouts in `game_obj.gd`, `boss_director.gd`; `item_pickup.gd`, `crystal_holder.gd` |
| more enemies in palaces, caves, encounters | `scripts/hard_extras.gd`, lists in `data/hard_extras.json` (`scripts/make_hard_extras.py`) |
| variants: an enemy with other numbers and abilities | `scripts/enemy_variant.gd` (format in its header), `data/variants.json` |
| guards before the items of palaces 1 to 5 | `scripts/item_guard.gd` |
| bosses heal, two waves of helpers | `scripts/hard_boss.gd` (`CALLS`; with shuffled bosses `PALACES`, `BARBA`) |
| Shadow Link's phases | `scripts/shadow_phases.gd` (`STEPS`) |

- **Rows:** `main._populate_spawns` gives its rows to `HardMode.room_rows` last. Added rows have numbers of their own (`_pi` from 900,
  the guard 800), so that every row of the table keeps its number in the list of killed enemies.
- **Extras:** half as many again as appear, at least one, at most four; none in puzzle rooms, with a boss or a guard, where something holds
  Link still for long (the crystal barrier, the healing fairy), or within 48 px of a pit. Kind, strength and place come from the room and the file's seed; the game's random numbers are not touched.
  Of the Maus and Wosus that come out of a source every fourth is a stronger one (`spawner.gd _stronger`).
- **Guards:** one saved fact, row 800 of the room in the consumed list, holds the door (or the Raft) and is set by his death. They are
  not in the group "boss": no pinned view, no healing, no helpers. With shuffles Gooma stands in palace 5, because REFLECT may come late.
  **Those who stand with them** (user, 2026-12-25, who had found the bosses too easy; `ItemGuard.ROOMS` "with", rows 801 on): Gooma a red Stalfos
  and an orange Iron Knuckle, Horsehead two blue Stalfos, Helmethead two orange Iron Knuckles. Ordinary enemies: the door asks for the guard alone.
- **Helpers of the first three bosses** (the same order): Horsehead two red Stalfos, then two orange Iron Knuckles; Helmethead two Anerus, then
  two blue Stalfos; Rebonack two orange Iron Knuckles, then two red ones. All with the health of their kind. A boss whom the shuffle puts into
  palace 1, 2 or 3 gets the same. The user on experience: the greater number of enemies makes up for the half pay, "which is nice".
- **Healing:** one point a second without a pause; **Carock one in ten seconds** (user, 2026-12-25): only his own waves hurt him, two a
  time, and nobody returns thirty a minute. Attack level 1 beats no boss; Barba needs 4. Rebonack on his horse stays as he is (user, 2026-12-25): who jumps over
  him from the far edge of the screen finds him slow in the middle, and there one downward thrust follows the other. A scripted player
  who does not know that never gets him off below attack level 5, which proves nothing. Ganon neither heals nor calls.
- **Helpers with shuffled bosses:** enemies of the palace the boss stands in, not of his own (user, 2026-12-25). `HardBoss.moved_to` reads
  the row the shuffle writes, `<room>_Dungeon_Num`. Carock keeps his two Moas at the start (the user's order for him). Barba still calls
  one alone, and a walker cannot leave the end platform it came to: beside it is lava. Test: `pass2/hard_boss_palaces.gd`.
  Bags of experience that killed enemies drop pay in full (user, 2026-12-25); only what a kill pays itself is halved.
- **Shadow Link** has 80 points and loses 10 a blow, eight blows as in Normal: with 8 points the steps at 80 and 40 per cent would not
  exist and one a second would heal him as fast as Link can strike. He does not heal while another boss stands in for him, nor after he
  has come back for the last time. If Link dies there, Thunderbird stands in his room again.
- **Traps worth knowing:** a member of `GameObj` or `EnemyVariant` must not have the name of one in a script below it (`variant` in
  `kakusu.gd`, `FLASH` in `item_guard.gd`): the program then does not start. `GameObj.own` wins over what the script sets later.
- **Changed in Normal as well:** the Guma's bolo flew at half the original's speed (`Guma_update.gml:15`, `GOC1_create.gml:49`: 16, the
  port had 8, halved twice). Test in `like_the_original.gd`.
- **Tests** in `pass2`: `hard_rules`, `hard_variants`, `hard_extras`, `hard_guards`, `hard_bosses`, `hard_shadow`.

## 4s. Bug sweep over editor round 2, choosing adventures and the new Hard mode lists (2026-12-26)
Everything after 4r (`e7aca35..665e46e`), seven auditors, four repairers, the lead and two independent checks (ten small faults more): about 50 faults, two of them serious ("Play from here"
on a bridge, a door at the right edge that was dragged into the room). Reports: `_sweep_reports/DELTA3_VERIFIED_BUGS.md` (not in git).

- **Changed in the game without an adventure:** with the controller slot on automatic, a pad with a jammed button no longer keeps the one in
  the hands out (4p-2); in the second quest Helmethead's ceiling drips as in the original (`boss_helmethead.gd`).
- **Doors at the edges:** `RoomBook.column` and `number_for` are the game's `_exit_clm` there and back. At the right edge only the place on
  its page counts, so such a door never stands inside; `exit_area` and `arrival` want the size of the room, and `arrival` its view.
- **"Look for problems"** asks what the game does (`RoomBook.door_faults`, `OWBook.walled_in`, `no_flute`). None of the 793 rooms of the
  original and nothing on its overworld gets a line; the tests hold that, also with every room changed a little.
- **High rooms:** a room is only seen above its lowest page if bit 1 of its view (`scene_view.json`, by tile) is not set. The editor takes it
  away when a room is made higher than one page and in every new empty high room; tab Room has the mark for it. 113 rooms of the original
  have it set although they are high: those stay as they are.
- **Traps worth knowing:** a script that never lets a frame pass keeps every freed node (one was stopped at 3.2 GB half way); layers are told apart by their id,
  not by their place in the list, as undo changes that; two runs of one test must not share a folder for their logs.
- **What was only listed at first has been repaired by order of the user**:
  - **Changed in the game without an adventure:** Carock of the second room (`_EastA_51`) holds the Pendant until he is dead (`Carock_init2.gml:12`);
    it lay free before. A Rebonack who waits is not taken away when Link walks far back. The two gates of an arena take their places in
    `dl_gob2` where GM makes them (`BossDirector.hold_gates`); nothing is to be seen of that.
  - **Doors:** `RoomBook.stays_shut` knows who opens a door: something in the room (`_opens`) or the story by its name (`STORY`, compared with the
    game by a test). `_is_cut_off` follows a hole up to where Link comes in, and is quiet if even the FAIRY's small shape gets through.
    Whoever came in by a shut edge or a lift down gets out by it all the same (`main.gd _out_of_bounds_fail_safe`, as in GM):
    `RoomBook.lets_back`, and in `Checker.ways` the entry `BY` + its name, which only what leads in by it leads to.
  - **Overworld:** `OWBook.shut_in` walks on from a place until something gets Link on: an entrance, the raft, boots, hammer, flute.
  - **Memory:** `ModProject` lets go of the maps of rooms beyond the last 100 (`MAPS`), only those that are as the program has them.
    Whoever keeps what `data()` gave must not write into it later or compare it by object: the table is in `out/M.md`.
  - **Skin:** `PCSkins.OWN_FILE` beside the saves of an adventure holds the name of the picture; the preferences keep the original's number.
  - **Zips:** names that are not UTF-8 are read by code page 850, or by 437, 852 or 1252 if the adventure's own tables mention more of
    them that way (`Unpacker._which_letters`); then the whole list is checked again. A ":" as second letter is a drive only with a slash.
  - **RANDO:** `_is_of_the_palace`: only a palace's own ways out go to its new place.

## 5. Open decisions (user)

- **D-1 Git:** RESOLVED 2026-12-20 — repo initialised, baseline `f75818b`.
  `ZALiA-src/` and `extracted/sounds/` are also ignored (size).
- **D-2 Exit-leak `^ERROR:` lines:** allow-list the two engine exit-leak messages in
  the gate (recommended; cause is ~100 static texture/material caches, no gameplay
  effect), or clear the caches on quit.
- **D-3 Keyboard defaults:** RESOLVED 2026-12-22 by the ruling "copy the original": GM's
  keys (`Input_update2a.gml:9-16`), done with W5-BOSS2.
- **D-4 Boss rewrites** (Barba, Thunderbird, Helmethead heads) and **NPC_D / NPC_B**
  are large felt changes; confirm they are in scope for M2.
- **D-5 Projectile hitbox and despawn (N1, N2):** adopt GM's small body boxes,
  alternate-frame test and view-exit despawn (changes every enemy shot; overturns
  DEFERRED.md:56), or keep the current ruling.
- **D-5:** RESOLVED 2026-12-20 — GM hitboxes, alternate-frame test and view-edge despawn adopted (W2-D).
- **D-6 Drawn camera (N11):** align the Camera2D to GmView (22 px upward shift in most
  side-scroll rooms, bottom 8 px hidden as in GM) or keep the current framing.
- **D-6:** RESOLVED 2026-12-20 — user chose to align the drawn camera to GmView. Added to task R-B as its last item (felt change; needs a playtest).
- **D-7 GM engine RNG:** RESOLVED 2026-12-20 — user ruled that a bit-exact port of the runner's generator (`irandom`, `choose`, `ds_list_shuffle`, `irandom_range`, `random_range`; seeded by `random_set_seed`) is done as part of the randomizer port, not Wave 4. Until then `core/gm_engine_rng.gd` (`GmEngineRng.set_seed/irandom/choose/shuffle`) is a seeded stand-in (deterministic, not GM's sequence); probes pin ranges and branch structure only, never drawn values. Proof needed then: runner disassembly of `game/ZALiA.exe` plus a sequence recorded from the original game. **DONE 2026-12-24 (§4k).**
- **D-8 HUD layer:** RESOLVED 2026-12-21 — user approved matching GM; assigned to Wave 5 task R2 as its last item (felt change, needs a playtest). Original note: GM draws the HUD in the Draw event, so screen shake and the shade/post-process affect it; the port draws it on top, unaffected. Moving it is a visible change. Recommended: match GM.

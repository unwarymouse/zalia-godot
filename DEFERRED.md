# Deferred / follow-up backlog

Consolidated from every fidelity batch (sessions 14-16). Items are things the GM
game does that the port intentionally skipped, simplified, or couldn't verify
headless. Check off as they land.

**2026-07-06 (session 19): full-port coverage audit = `notes/PORT_GAP_AUDIT.md`**
— machine cross-reference of every quest-1 spawn row vs the dispatch chain +
code-creation sweep + root causes for the Iron-Knuckle / Moby-forest / OW-speed
/ OW-camera defects, with the phased completion plan (Phases A-J). New work
should be sliced from that plan; this file remains the per-item ledger.

## Palace objects (task #72 / #52 — next big batch)
**RESEARCHED 2026-07-05 round 7 — plan of record = `notes/PALACE_OBJECTS_PLAN.md` (phases A-G, extractor work, probe/soak matrix). Items below stay until their phase ships.**
**BUILT 2026-07-05 round 8 — Phases A-D SHIPPED (suite 7/7 green, soaks clean, AWAITING playtest): A GmRandom + falling blocks, B spike traps, C stab statues, D tile-anim crumble. Phases E-G remain (see below).**
- [x] ~~**Bridge-crumble tile animation** (user round 4: "animates too fast, wrong animation")~~ **SHIPPED Phase D (round 8)**: `world/tile_world.gd` dg_tile_anim driver — `_Anim163` crumble (~49f, cues 1/2/8/24/33/40/49, SOLID until cue 33), `_Anim171` regen (~104f then regrows), transcribed from `tile_data_init.gml:101-416` as a cited const table (not an extractor — a documented deviation; 19 frames read line-by-line). The old 18f instant-vanish is gone. `_Anim160` sequence is captured in the table but the sword-strike path still uses the instant `smash_block` (GM's 160 is passable at cue 2 ≈ instant; the animated-debris break is DEFERRED — no user complaint). extract_tile_anims.py NOT built (deviation). probe_palace: solid holds past 18f, drops after cue 33, one-shot ends ~49f, 171 regrows.
- [x] ~~**Boss Phase 6 remainder** (gate-open pc re-lock ceremony, mod_ScreenShake during the explosion, spawner chain-kill parity)~~ **SHIPPED UNPORTED_MECHANICS Phase 6 (2026-07-10)**: ArenaGate DSTR re-locks the PC (pc_lock=0xFFFFFF, `ArenaGateA_update:62`) through a 37f gate explosion (explosion_DURATION1, `init_vars_go_2a.gml:3`), released at ST_CTRL (`ArenaGateA_step:19`); mod_ScreenShake ported (`state_EXPLODE_step:28` — odd frames 17..95, strength 2, +1 every 16f; `BossDirector.tick_explosion_shake` → cam.offset; `BossDirector.screen_shake_enabled` static = ScreenShake_user_pref default 1 `g_Create.gml:247`, Options-ready); spawner chain-kill (`Boss_update_end.gml:23` `with(Spawner)`) added to BOTH death paths (GameObj.boss_death_tick + BossDirector.death_tick). bp6_ pins in probe_palace. Still simplified (pre-existing, unchanged): ViewCatchUp pan-back approximated by main's _cam_catchup walk-toward model.
- [x] ~~**Item-drop fall exactness**: round 4 adds a simple 0.25/f-accel fall (cap 7) so drops land; GM Items fall via the 4.4 GOB steppers — re-derive if the feel is off.~~ **SHIPPED W2 polish-A (2026-07-10)**: `GameObj.DropFall` (game_obj.gd inner class riding the pickup as a child — item_pickup.gd untouched; its 0.25/f²+cap-7 float stays off since `dropped` stays false) ports `Item_update_vertical.gml` byte-verbatim: gravity = the explicit `vspd=(vspd+1)&$FF` = 1/16 px/f² (items carry vspd_grav 0, `init_vars_phys_1a.gml:23`), NO terminal cap, landing ≥ $0E bounces `$F0` hard (≥ $30) / `$F7` soft + the 1px unstick, PBags exempt (rest $FF). pol_ pins in probe_palace (first px at tick 6 = floor(n(n+1)/32); $F8/$F1 post-gravity bounce bytes; PBag dead-land). Remaining nit: StabStatue/challenge_secret RUNTIME jars still spawn riderless (pre-existing — they never fell; wire when touched).
- [x] ~~**SpStA = SpawnByStab statue** (obj 134)~~ **SHIPPED Phase C (round 8)**: `scripts/stab_statue.gd` — invisible 16×16 trigger; break-block path (sword point in cell + glove f.items&2) or plain sword-body path; ver 1 = magic jar (ItmE0), ver 2 = 85% jar / 15% ambush (IrKnA obj 71 ver 2, or FokkA obj 60 ver 1 in PalcG) w/ HP 24 / stun 8 / no-respawn; one-shot per room load (SUPERSEDED 2026-12-24: one-shot until the area starts anew, once its jar is taken or its ambusher dead, `GO_destroy_1a.gml:26-36`). 34 spawns, markers=0 in PalcA/B/C_000. probe_palace covers break-block detect + glove gate + jar drop.
- [x] ~~**SpTrA/SpTrB SpikeTraps** (objs 206/207)~~ **SHIPPED Phase B (round 8)**: `scripts/spike_trap.gd` — SLIDER (A): axis slide, 64f idle pause at each wall, aim-at-PC both-bit dirs, `_Skull`→spr 585, grid-snap + byte_negate reflect, atk PalcF/G=6, SWDc clank, room±8 despawn. ROLLER (B): gravity, wall reflect, ver-2 ledge-turn (ver-1 falls off). 22 spawns, markers=0 in PalcD_004/PalcA_014/PalcZ_009/EastA_127. probe_palace covers slider reflect + roller ledge-turn.
- [x] ~~**Spawner_FallingBlock** (obj 130): falling ceiling blocks.~~ **SHIPPED Phase A (round 8)**: `core/gm_random.gd` (NES LFSR dl_RandomOG, byte-exact, probe-verified) + `scripts/falling_block.gd` (fall, cs&16 head-clunk → PC damage + 17f crumble, land → 2×2 solid break-160 masonry via TileWorld.write_tile — blocks PILE UP + re-smash) + `scripts/falling_block_spawner.gd` (16f cadence, RandomOG/irandom columns, occlusion, Kakusu014 is_active gate). 7 spawners, markers=0. probe_enemy_ai (LFSR) + probe_palace (land + head-clunk).
- [x] ~~**Kakusu challenges**~~ **SHIPPED Phase F (round 8, session 19)**: `scripts/kakusu.gd` — base critter (ability bits 2 walk/4 phase/8 hop/32 proj; walk 32/64 4.4 on the counter&15∈{15,3} cadence, idle/walk timers 192|r / 64|r, hop chance masks 128/64, jump2 = 48/144); permanent per-save defeat via `SaveGame.kakusu` + `kakusu_count()` (feeds the future Moai cutscene). Shipped 002/004/012 sitters, 010 walker-hopper, 008 jumper, **003 downstab-only** (255 HP, dies only to a downthrust fallen ≥ drop_dist 128 via pc.drop_y), **006 stab-reveal** (hidden + undrawn until a sword touch, reveal hop), **014 falling-block switch** (stab → drives `FallingBlockSpawner.is_active` ON for 512f, 16f rearm; killed by a landing block — completes Phase A's PalcF_028 handshake). probe_palace: config + 014 window + 006 reveal. **DEFERRED in F:** 001 (platform challenge), 009 (waypoint teleporter), 011 (external advance, mechanism unknown) — these fall to SpawnMarker; ~~005~~ **005 SHIPPED tail slice**: light-all-torches → kill crumble anims + clear the bridge + lay a ONE-WAY (solid 2) ts7/0xA0 floor row at rows−4 from the wall edge (Kakusu005_update:29-73) + reveal jump — probe-pinned; the projectile-drop bit (32) is parsed but not fired (obj 239 arc unported).
- [x] ~~**PushA** pushable block (obj 213), **SwchB** switch (obj 212)~~ **SHIPPED Phase E (round 8)**: `scripts/pushable.gd` — 16×48 statue block; **grid-write footprint** (writes its cells solid into the shared grid, self-clearing before its own logic — so Link stands on/bumps it and plates read it through normal grid collision, GM's add_to_solid_inst_list ported as a grid-write, no Player/CSSensors change); bracelet-gated (f.items&128) 22f push charge → 16px slide at 0.5px/f carrying the PC; unsupported+aligned → falls (grav4, cap112) crushing enemies, resets to home on landing on the PC or another block; persists per (scene,idx) via `SaveGame.pushables`. `scripts/pressure_plate.gd` (SwchB) — pressed by a resting block / PC-stand / (opt-in) grounded enemy, edge-triggered _Stab, solid base cells. 21 PushA + 2 SwchB, markers=0 (PalcZ_004/EastA_138/MazIs_217). probe_palace: footprint solid + 22f charge→slide + plate press/release. **DEFERRED within E:** PushableRefresher (obj 214, 1 spawn — needs the datakey-target extractor §2.2), Challenge_SwitchB (spawned via the uncaptured `data_spawn_2a` §2.1 — so the PalcZ_004 plates press but no door-consumer spawns yet), PushA ver-3 exit-travel (block pushed through an open exit into the next room), the exact build_pal palette patch (uses PI_BGR4 material).
- [x] ~~**BarrA** barrier (201), **Backwall01** (44), **Barrier2** (202)~~ **SHIPPED Phase G (round 8, session 19)**: `scripts/crystal_barrier.gd` (BarrA PalcG_000, mod_BARRIER_LOOK=1) — six 16px pillars @32px pitch, height=rows-to-ground; IDLE pillars re-damage (iframes zeroed) + fairy=death; ceremony gate = |pc−centre|−88 < 48 + vertical band + complete<palaces_done; per pillar: _RaiseBarrier chime → retract 1 row/4f (raising pillar flickers &3) → COMPLETE persisted (`SaveGame.barriers`); pc_lock held, released at the end. Port crystal model = Player.palaces_done count (bits-per-palace not tracked — pillars complete in order; DEVIATION noted). `scripts/barrier_wall.gd` (Barrier2 EastA_104) — static 7×3 spr_Block_02a wall centered on spawn x, 14×6 cells solid, Triforce 551 bobbing above; removal = quest-2-only in GM → permanent here. `scripts/backwall.gd` (Backwall01 PalcZ_011) — extras _Delay80/128f, _Min_Y68/104px, _Direction08 up, _Speed08 0.5px/f ramp (+1/f net); catch = feet 8px past the surface → full-max-heart hit (HP_MAX<<1 through _apply_damage — beats SHIELD halving) → standard death/respawn (**GM's 1px/f doomed-sink animation skipped — documented simplification**); draw = shimmer surface band + C_RED3 fill at GM depth −145 (z 62, over sprites). probe_palace covers all three + the catch.
- [x] ~~**Decorative elevator ground-snap** (`_exit_data==0`, 2 lifts PalcZ_020)~~ **SHIPPED round 8 session 19 (Fable ultracode recheck)**: `elevator.gd:_decorative_snap` — ported LITERALLY incl. **a proven GM bug**: the up branch (PC above) passes the pixel-aligned centre X as find_row_solid's COLUMN index; `find_rc_solid`'s is_in_grid bounds check breaks on iteration 0 whenever that ≥ grid width in cells (TRUE for both PalcZ_020 lifts, x 80/432 vs 64 cells) → **the up-snap is a no-op in GM**; replicated verbatim (a lift at x<64px would scan the same wrong column GM does). The down branch works (get_ground_y does x>>3 internally): skip the starting solid run → next ground top → cage bottom lands on it; scan-failure default also replicated (top = yt−48). Lazy first-tick snap (PC holds his entry position). Ridable-lift placement re-verified correct by construction (GM xl=(cell<<3)−ww_ ⇒ centre=cell<<3 = port cx). probe_palace: down-snap + up-no-op + ridable-never-snaps. This CLOSES the `[~] Elevator INVESTIGATED` item's last unported sub-case (below).
- [x] ~~**PushableRefresher** (obj 214) + **Challenge_SwitchB** (obj 264) + extractor `data_spawn_2a`/datakey work~~ **SHIPPED tail slice (2026-07-06, session 19)**: extract_spawns.py gained (1) `data_spawn_2a` rows (trigger CHALLENGE, 10 game-wide), (2) datakey-return targets (`"..._SpawnDatakey" + _dk` → `target_i` on the refresher row), and (3) **split-file state carry — a MAJOR recovery**: `rm_data_init_MazIs_A_1/_2` are decompiler SPLITS that never re-assign `area`, so EVERY room they declare (all of MazIs_064..MazIs_23x, ~100 rooms incl. MazIs_160/170) was silently absent from spawns.json; the extractor now carries syms/area across a split family (spawns 3692, rooms 789; probe literals Bloobys/q02/pal all hold; 6-room soak sample clean). `scripts/challenge_switch.gd`: ver 3 (PalcZ_004) exit-0 doorway toggle — the data_exit open=0 flag (dropped by the exit extractor) is owned by the challenge: closed at spawn, opens while ALL plates pressed (Main.closed_exits gate in _check_exits + 716/717 doorway art), re-closes on release; ver 1 (MazIs_160/170) keyless LockedDoor (`keyless` flag — GM LockedDoor_update:52 gates keys to vers 1/2) + one-way latch persisted via SaveGame.challenges; both w/ the 32f/16f pc_lock ceremony. `scripts/pushable_refresher.gd`: strike → reset the target PushA (live-node reset or saved-position erase) → 32f pop-countdown → a fresh ver-3 block falls in at XL 184 from above the view → 224f sparkle cooldown. ~~STILL OPEN: Challenge_SwitchB ver 2 (block config) + ver 4 (waterfall).~~ **UPDATE W4 challenges (2026-07-10): ver 4 SHIPPED (Challenge/Kakusu section below); "SwitchB ver 2" was an identity error — Challenge_SwitchB ver 2 has ZERO spawns game-wide (unused content, RESEARCH_EXTRACTOR_V2 §3.0); the PalcF_028 puzzle is Challenge_BlockConfiguration ver 2, also SHIPPED below.** ~~generic exit open-flag extraction (other data_exit open=0 doorways game-wide may exist — only exit-0-with-challenge is handled)~~ **CLOSED W1 extractor-v2 (2026-07-10, RESEARCH_EXTRACTOR_V2 §2)**: mechanical census of all 1811 `data_exit` calls — the open arg is a literal 0/1 in EVERY call (0×153, 1×1658; arg spec `ZALiA-src/scripts/data_exit.gml:11`, store `:104`), and spawns.json carries 151 `open:0`; the 153−151 reconciliation = 2 TownB street doors inside rooms the extractor never registers (`Town_B.gml:31/74/113` bare-`area` tile idiom, unique to TownB) — **TownB is out of scope by user decision**, recorded not fixed. Enforcement + opener inventory shipped sessions 19-21; nothing further to extract.
- [x] ~~Per-dungeon key scoping (keys currently global, GM keys are per-palace).~~ DONE session 18: `Player.keys_by_dungeon` + `key_count/add_key/use_key` (get_key_count model), Magic-Key no-consume, save migration, HUD counter; probe_ui + probe_palace cover it.
- [x] ~~**ElevatorB auto-ferry** (the self-moving lift variant).~~ **CLOSED round 7 — unreachable content**: obj 197 has zero data_spawn rows; its only creator is `TogglingPathDirectionB_init2:49` (obj 271), which itself is never spawned. Behavior recorded in PALACE_OBJECTS_PLAN header for the archive. No port work. Reopen only if a quest-2 re-scope surfaces a spawn.
- [~] **Elevator (main, obj 196) INVESTIGATED GM-correct** (gap-audit 2026-07-05, user "misplaced elevators in Palace 2"): base placement matches `Elevator_init2` (`_x<<3 - ww_`, verified) and the inter-room ride entry-snap is already implemented (`main.gd:_board_elevator` — picks the lift serving the entered exit, snaps to the entry edge, carries the PC in). Soaked PalcB_000 (exit 40 down) + PalcB_005 (exit 4080 up+down): both sit correctly on their shaft columns. Could NOT reproduce a misplacement headless. ~~Only unported sub-case: the DECORATIVE `_exit_data==0` ground/ceiling snap ... unverified~~ **RESOLVED — and the R7 #191 census note that briefly lived here was WRONG (it scanned the spawns.json `rooms` branch, 34 rows; the full set is under `tiles`, ~130). The full-data audit (2026-07-17, notes/ELEVATOR_GHOSTS_FIX.md) found: (a) the 2 PalcZ_020 decorative lifts exist exactly as the session-19 snap work said (explicit exit_data "" = GM data_Elev(0,...) _ExitData 0) — the snap was never dead data; (b) THE LIKELY 'MISPLACED ELEVATORS' DEFECT: 4 bare data_spawn(196) mid-shaft cages (rm_data_init_MazIs_A_2:132/140/263/399 — rooms _MazIs_83 x2/_MazIs_88/_MazIs_8D, the latter two's ONLY lift) are authored in CELLS with NO _ExitData key (Elevator_init2:13 false -> GM runs neither snap nor exit registration; :81-102 parks per-exit); the port collapsed the absent key to "" = decorative and spawned them at cell-coords-as-pixels (top-left wall) -> _decorative_snap dropped a lift BESIDE LINK in those rooms. FIXED (main.gd ElevA dispatch: absent key -> cell<<3 + Elevator.no_snap, ridable in place; 4 el_ pins; suite 7/7; MazIs_131/136/141+PalcZ_020+PalcB_005 soaks). Recorded simplification: GM's per-exit _Elevator_Spawn_Row park rows not modeled. The rooms are on Maze Island (palace-style shaft rooms) — if the user's 'Palace 2' report meant these, it's closed; a PalcB-specific repro is still welcome if not.** NEXT: need the user's specific room + what "misplaced" looked like (too high/low? wrong side? floating? only after riding in?).
- [x] ~~Great-Palace **Tyell** intro sequence.~~ **SHIPPED residue R1 (2026-07-10)**: real tile-registry camouflage (write_tile unique 160 + ts7 0x90-93 art — the brick is a genuine breakable tile), manager shuffle-promote AGRO 256, equality-overshoot ATK1 crossing, sword/PC-body break + the GM 3-frame crumble (1/8/8 + 32f corpse) + silent defeat (no poof/XP). Plan = notes/residue/RESIDUE_R1_ENEMIES_PLAN.md. The IDL1 128f spawn gate landed leader-side the same day (R1 patch A: enemy_tyell `timer=128` + probe `timer=0`).

- [x] ~~**PRXM stream-in pop-in**~~ **FIXED t2 round (2026-07-06, session 19)**: ported GM's real two-mode gate (update_go_spawn_1b + qual_spawn_3a). ROOM ENTRY: every PRXM row whose centre is inside view+8px (respawn-1: +24) spawns IMMEDIATELY at its authored spot (was: deferred to a 248px Link-distance stream → PalcA_006's bot+stalfos "suddenly appear"). STEADY STATE: a row spawns only when its centre sits in the 8px fringe JUST OUTSIDE the padded view on the side the CAMERA IS SWEEPING toward (tracked _view_dir_right/_down, retained when idle; blocked at pinned room edges) — so a WosuA authored mid-air falls + walks in OFF-SCREEN and enters grounded at the edge (t2 #2/#5). Spawns are always AT THE AUTHORED x/y — GM never edge-relocates PRXM rows. Same round: **Stalfos chain-hang** (mod_STALFOS_CHAIN, t2 #3 — enemy_jumper.gd: ceiling scan bits 3, 4px chain 572 at 5px pitch, hang anchor = ceiling+5·(links−1)+3, pinned + tucked pose + chain draw until Link's OG-256 window CONTAINS the body (wINwAll vs view_xl_og = clamp(pc.x−128, 0, room_w−256)), then gravity drops it; hasDroppedFromSpawn kills the chain); **KEY/JAR/PBAG = sword-only pickup** (Item_update:32, t2 #7 — touch no longer collects; SwordHB or the wide SwordHB2 does); **per-spawn _Direction → facing** in _make_regular_enemy (t2 #5 Wosu walks the authored way). probe_enemy_ai: chain literals (ceiling 48/15 links/hang 121) + pin + wake + land; probe_palace: touch-doesn't/stab-does + non-strike touch.

## Options / menus
- [x] ~~**AUDIO SETS (options Phase D)**~~ **SHIPPED session 30 (2026-07-12,
  leader-coded)**: extract_audio_sets.py + audio_sets.json (585 rows, 13
  sets) + extract_music v3 exception_rooms, AudioSets resolver (Default
  fallback + RANDOM pools + Qualified), main.gd set-aware music (per-track
  vol, exc01 roadside redirect, Wyng loop windows, exc02 jingle resume w/
  fade), GameAudio SFX overlay, live AUDIO SET row w/ percentage carry, the
  CUSTOMIZE RANDOM AUDIO page, `_Music_Set`/`_Audio_Random_Custom` prefs;
  20 aud_ pins; plan §Phase D = truth. RESIDUAL micro-deviations (recorded,
  not bugs): exc01's OW-area pick uses `_ow_return_cell` (unset on
  warp/continue entries → _Overworld_Standard; GM reads the persistent
  pcrc); GM's set-change double random-roll bookkeeping collapsed to one
  roll (audibly identical).
- [ ] **GM's own test keys** (`Input_GameTesting.gml:16-90`: I, K, J, L, H, R, Z, E, U, V; no
  switch in GM, each sets `DevTools_state` to 1). Not ported: the user wants debug keys behind a
  switch (2026-12-22). The same views are rows of the DEV TOOLS page, except sprite outlines (K)
  and `dev_invState` (I).
- [x] **SKIP RANDOM ENCOUNTERS** (user request 2026-12-22): a row of the port's own on the DEV TOOLS
  page, not in GM. No overworld encounters appear while it and DEV TOOLS STATE are on
  (`DevFlags.no_encounters`; pref `_Skip_Encounters`). `_EastA_23` (cell 163,99, the Kakusu there)
  opens only by touching an encounter on that cell, so it cannot be entered meanwhile.
- [x] **SELF-HEALING** (user request 2026-12-25): a second row of the port's own on the DEV TOOLS page, not in GM. While it and
  DEV TOOLS STATE are on, Link gets 1 hp every 30 frames in which the game runs, rooms and overworld, silently
  (`Player.self_heal`; pref `_Self_Healing`). Not while a menu or the pause is open, and not once he is dead.
- [x] ~~**DEV TOOLS 1:1 page**~~ **SHIPPED (BOSS_OPTIONS_TAIL_PLAN §2a, 2026-07-13)**: the GM 19-row page (OptionsMenu_Create:215-280 + DevTools_update + Draw_DevTools value texts) is a real options sub-page (Page.DEV_TOOLS; the row no longer opens the debug panel — that keeps its BACKSLASH/= binding). New `DevFlags` registry; consumers on the HitboxOverlay: APP PERFORMANCE (FPS+mem), HITBOXES, SOLID COLLISION POINTS (cs sensor dots), XY POINTS, OG CAMERA OUTLINE (256x240), HP (enemy cur_hp), APP FRAME COUNT, EXITS (room exit rects), HIGHLIGHT SOLID TILES; COMPLETE DUNGEON MAPS = pause-map show-all. Rows 0/2/9 persist (GM save_game_pref:32/:35/:37 key names). DIM residue (recorded, GM-cited): SPRITE OUTLINES + HIGHLIGHT UNIQUE TILES (GM-renderer-specific), ADD ITEMS CHEAT (Dev_StabToCheat_Step = 293-line ladder; the debug panel covers it), FASTER MOVEMENT (DevDash consumers are ALL cucco-scoped, PC_update_1:341-375 → parked with cucco), EDIT BACKGROUND/ROOM COLORS (PaletteEditor tool unported).
- [x] ~~**Custom skin folder**~~ **SHIPPED (BOSS_OPTIONS_TAIL_PLAN §2b, 2026-07-13)**: PCSkins scans `custom_playercharacter_graphics/` (exe dir in exports / project dir in editor) for up to 4 images (PC_init:118-145), splits `Char_Creator.png` on the FIRST underscore, appends them after the 44 built-ins, and serves them as file-backed ImageTextures — the `_source_is_file` draw (draw_pc_skin:67-98) is the SAME sheet-region carve the port already uses, so a custom sheet in the 16x7 64px layout plugs straight in (options SKIN page + BY credit pick them up via the shared registry). Deviations (recorded): the folder auto-creates in EXPORTED builds only (editor/probe runs skip it to keep the repo clean); .gif rejected (Godot cannot decode GIF).
- [x] ~~**GM Other-page rows not in the port's OTHER**~~ **3 of 7 SHIPPED (BOSS_OPTIONS_TAIL_PLAN §2c, 2026-07-13)**: BACKGROUND COLOR BLACK ONLY (`all_bg_black_only` → main backdrop forces C_BLK1, update_Pallete_1a:66-69), STAB FRENZY (`mod_StabFrenzy` — full charge/latch/auto-restab/half-speed model: PC_update_stab_frenzy_1 verbatim + attack_1:1-5/:32-35 re-trigger&drain + update_1:517-520 narrowed phase-4 cancel + horizontal:1-4 hspd_max>>1 + set_jump:60-70 latch + the DAMAGE resets; needs the SWORD item), FEATHER DOUBLE JUMP (`DoubleJump_state` — jump_tokens +1 at both vertical reseeds when the FEATHER 0x8000000 is held, PC_update_vertical:39-57). All three persist under the GM pref keys (`_All_BGR_Black_State`/`_Frenzy_Stab`/`_DoubleJump_State`), default OFF.
- [x] ~~**OTHER rows: GAME FONT + MARK HIDDEN OW EXITS**~~ **SHIPPED (OTHER_ROWS_FONT_SPARKLE_PLAN, 2026-07-13)**: GAME FONT — all 8 GM fonts (dl_game_font = spr_Font1 + spr_Font4..10, g_Create:323-326; every one 53x8x8 AND the same 2-slot W/B body+shadow model, measured) baked to per-font body+shadow sheets (scripts/extract_game_fonts.py → assets/ui/game_fonts, incl. the spr_Font1 '?'-glyph #FCFCFC near-white art pixel counted as body); `UIFont.game_font` swaps `_glyph`/`_shadow_glyph` sources (font 0 keeps the shipped atlas) so draw/draw_2slot/HUD/dialogue/credits all follow, exactly like draw_text_.gml:10 — FONT2/FONT3 explicit draws unaffected as in GM; OTHER row after DIALOGUE SPEED, wrap-cycles 0-7, pref `_Game_Font`. MARK HIDDEN OW EXITS — the 29 authored `_Hidden_Exits_Help` cells (Overworld_init_data_1:701-708) extracted to data/ow_hidden_exits.json; new `OWHiddenExits` node (verbatim Overworld_udp:233-297: &32 window, jitter re-roll ∈{0,1,-1} on 32-beats, 24-solid+8-alternating blink, pop01_1/2/3 ladder w/ the &4/&8 scale flips at cell-centre origin (4,4), 50% off-window +16 skip) living beside OWSparkle in main's OW lifecycle; OTHER row + pref `_Overworld_Mark_Hidden_Exit`, default OFF (g_Create:84). gf_ x6 + hx_ x9 pins; suite 7/7; WestA/TownA/PalcA + --owcell OW soaks clean.
- [x] ~~**GEE**~~ **SHIPPED (GEE_SHADER_PAGE_PLAN, 2026-07-16)**: the full GraphicsEffectsEditor — pipeline (scripts/gee_effects.gd: FX CanvasLayer 5 of BackBufferCopy+ColorRect passes between the world canvas and the UI layer raised to 10; verbatim GLSL — additive-HSV Sat/Bright, the scanline band formula, Bloom's 48-tap red-threshold gather, Blur 9-tap/9 at 0.85 alpha; DETAIL 2-4x via the content_scale_mode CANVAS_ITEMS flip mirroring GM's application_surface_draw_enable mode) + menu (ui/graphics_effects_menu.gd, MenuDirector GuiState.GEE, the accordion over the frozen-but-live-drawn game, close-to-NONE quirk, boot-snapshot RESTORE, scanline inverted slider + mirrored display, per-param step tiers) + GM-verbatim prefs (_Retro_Shaders_Enabled/_Scale + the nested _Graphics_Effects_Preferences blob). 24 gee_ pins; suite 7/7; --gee soaks. DEVIATIONS: step modifiers Other5/6 -> SHIFT/CTRL (GM buttons unbound in the port); sfx at port gain (GM 0.65/call). DEAD GM ASSETS recorded: shd_grayscale/sepia/thermal have zero code references (only the manifest) — not ported, no reachable behavior.
- [x] **Player DISGUISE (town costume) + the Halloween flag SHIPPED (DISGUISE_COSTUME_PLAN, 2026-07-16)**: scripts/halloween.gd (`Halloween.enabled`, the g_Create.gml:55 Oct-31 date default, pref `_Halloween01` with the absent-key-keeps-date-default semantics of load_game_pref.gml:133-137) + the OTHER row "IT'S HALLOWEEN?" YES/NO; player.disguise_enabled/head_idx recomputed EVERY room entry (g_Room_Start:239-255 — the 7 quest-1 towns, head re-rolled per entry, break_grid rooms disarm per :788-804); attack blocked while costumed (PC_update_attack_1.gml:14-17, unqualified); the costume draw = Body02 atlas row 3 + the head overlay at column 5+idx*5+col with the IDLE/WALK1-3/CROUCH pose clamp (draw_pc_skin.gml:44-66 + PC_udp.gml:10-14; the shipped atlas row 3 was populated all along — zero asset work). 7 dg_ pins; --halloween soak flag. DEVIATIONS/[P]: town identity = the music-theme map + interior persistence (the audio-intro town model; GM authors town_name per room); PI_DISGUISE_PC palette tint not applied (the port draws the skin true-color — upgrade path: resolve the slice from scene pal data); the GameObject_create.gml:77,120 mid-room resets land with the Halloween candy-house slice. SCOPE BOUNDARY recorded: the CUCCO player mode (is_cucco moveset/rage/spell/chicken compositor, mod_PC_CUCCO_1) stays parked (quest-2 bundle) — the Halloween `(!Disguise_enabled || Halloween1_enabled)` moveset guards are a no-op without it; the Bulblin/MASK arm stays out (TownB). Full cucco constant tables banked in the session-32f research.
- [x] ~~**IT'S HALLOWEEN?**~~ **SHIPPED H2-H6 (HALLOWEEN_THEME_PLAN, 2026-07-16; the flag/row/costume shipped as DISGUISE_COSTUME_PLAN)**: (H2) decor + costume + music assets shipped (21 sprites, mus_Z1_Dungeon_Triangle_1a; the rest were already in assets); (H3) extract_spawns gained `data_NIAO_1a` -> data/niao.json (394 rows, 214 scenes; diff-gate: spawns.json byte-identical) and extract_dialogue emits the 49-entry `_Halloween` remap -> data/halloween_dialogue_remap.json (dialogue.json byte-identical — the spooky pages were ALREADY extracted); scripts/extract_halloween_data.py bakes starsky.json (43 stars + the GRY3/BLU4/BLU2/WHT1 twinkle seq) + halloween_palettes.json (the 8-town + _House BGR ramps, GM BGR->RGB); (H4) night_sky_layer.gd (the 4-phase diagonal twinkle verbatim, town screen-tiling, the Moon w/ New_Kasuto +48 + div-1024 parallax; AUTHORED skies are YEAR-ROUND — StarSky_1_init has no flag gate, so DthMt etc. regain their night skies) + halloween_props.gd (jack candle-flicker 633/634/635 on counter1&127, skulls, the TownA_024 trophy->pumpkin swap; z via SpikeTrapD.z_for_gm_depth) + the p_Room_Start auto-sky rule (non-black type-A rooms gain the sky + a black backdrop_override); (H5) the shuffled 6-track town-music pool (incl. Castlevania2 Town/BloodyTears — leader-resolved raw ids 193/195) hooked in _theme_entry; the dialogue remap applied in NPC.make; 25% (`!irandom(3)`) Castlevania2 townsfolk costumes (8 CHAR_DIRECT sheets); the candy house fires in all 8 towns w/ NO RNG gate, 35% Bot, and the creature is HARMLESS (new GameObj.harmless lever = GM is_hostile, update_Dialogue:736-738); (H6) the per-town BGR re-skin applied at populate by mutating the scene layer materials' c_to slots 0-3 (the SB1-blackout snapshot/restore pattern, per-visit like GM's pal_rm_def splice). 16 hw_ pins; suite 7/7; town/prop/starsky/off-season soaks. DEVIATIONS [P]: the music pool shuffles once per app session (GM re-shuffles per file load/continue); the dialogue remap resolves at NPC-make (GM also swaps at talk time — differs only if the flag flips mid-room); ~~the `_mob_pal` town-mob ramp is NOT ported~~ **CLOSED R6 smalls (2026-07-16): apply_mob_palette gained the cache-keyed "_hw" variant (palettes.json "mob_halloween") under the GM room qualification — houses + outsides of the 8 towns, no _Old_Kasuto outside, no basements (p_Room_Start:189-270)**; GM Moon/StarSky palettes are true-color art in the port. TownB's 3 NIAO rows not extracted (out of scope). ANARKHYA OW stays parked with Anarkhya.

## Enemies / spawners
- [x] ~~**Projectile hitbox height 8 vs GM 16**~~ **SHIPPED session 30
  (2026-07-12)**: both projectile.gd collision rects widened to the GM mask
  box — 529 = spr_Placement_08x16, ww=8 **hh=16** at (xl, yt)
  (`GO_set_sprite_index.gml:4-5`, `Projectile_init.gml:3`): the shield/body
  `me` rect and the reflected-wave-vs-caster rect. Behavioral pin in
  probe_enemy_ai: a caster body 12px BELOW the shot's top (missed by 8x8)
  now takes the reflected soundwave hit. Suite 7/7 + EastA_053 autostab /
  PalcA_012 boss / MazIs_145 soaks clean. EYEBALL: crouching under shots and
  head-grazes should now feel NES-true (shots are a full tile tall).
  **SUPERSEDED 2026-12-20 (W2-D `7200233`, user decision D-5 — PORT_HANDOFF.md
  §5 D-5):** the 8x16 mask box above is no longer the collision rule. Shots
  now collide through their GM **BodyHB** row (init_body_hb_data.gml; HB_ADJ
  g_Create.gml:256-259): row 48 = (2, 7, 4, 3) for every shot but two, row 49
  Spear = (2, 7, 11, 3), row 80 SpikeBall1 = radius 7 (projectile.gd
  `body_hb_row`), tested only on alternate frames by GOC slot
  (GO_can_collide_this_frame.gml:1, projectile.gd `can_collide_this_frame`),
  and shots despawn at the GmView edge (Projectile_update_1a.gml). The 8x16
  box survives only as the GO_update_ocs on-screen box (projectile.gd
  `gm_ocs`, 8x16 at (xl+4, yt+8)). The "full tile tall" eyeball note is void.
- [x] ~~**Death-explosion corpse window**~~ **SHIPPED session 30
  (2026-07-12)**: `GameObj.death_body_visible()` = `EXPLODE && death_timer
  >= 24` (`state_EXPLODE_step.gml:58-65` can_draw_self); all 18 regular
  enemy `_draw`s gate on it (body keeps drawing, stun-STROBING — palettes
  since W5-FLASH — GM `stun_timer = timer` → GO_update_pal_flash — for the
  first 13 EXPLODE frames). The poof/XP painter moved to a **DeathFX CHILD
  canvas item** so explosions layer OVER the corpse (GM GameObjectB_Draw
  order: body, then GameObjectB_draw_1) and stay UNstrobed (PI_MOB_ORG,
  GOB_draw_death_explosions:6 — hence self_modulate, not modulate).
  BONUS latent-bug fix: boss_explo_draw and death_draw shared the static
  `_explo` cache with INCOMPATIBLE shapes (flat textures vs composite
  pairs) — whichever death ran second read the other's format (a
  boss-chain-kill SCRIPT ERROR waiting to happen); the boss shower now has
  its own `_explo_flat`. 5 cw_ pins + the 16-tall-mask pin in
  probe_enemy_ai; suite 7/7; EastA/PalcA/MazIs soaks clean. Bosses keep
  their own ceremony (GM's corpse window is the non-boss branch). NOTE
  (micro-deviation): the corpse holds its LAST pose — GM keeps running
  scr_udp during EXPLODE so some corpses animate ~13f; revisit only if a
  playtest notices.
- [x] ~~**Daira throw animation** (user-reported 2026-07-04): the axe-thrower plays its attack (axe spawns, damage correct) but the arm/axe wind-up POSES arent fully drawn -- the thrower_brain melee/throw is functional, the layered attack sprites are the gap. Visual-polish phase. Goriya likely shares this. Check Daira_draw/udp + the arm-overlay sprite ids.~~ **VERIFIED SHIPPED session 26 P1 sprite sweep (hygiene pass 2026-07-10)**: `enemy_walker.gd` draws the Daira axe-arm overlay behind the body (`_daira_arm`, Daira_udp — raise/behavior-1 mirrored both axes at (-13,-8), swing/behavior-2 upright at (16,-7), :522-527) AND Goriya's B1/B2 attack poses (`_gori_atk` = [B1 low, B2 high], Goriya_udp, :515). See the P1-campaign Daira/Goriya rows below (§Sprite animation P1).

- [x] ~~**Raft-interaction spawns**~~ **VERIFIED SHIPPED Batch 4 (2026-07-10)**: `spawner.gd` Bago/Moby raft-crossing branches — shared gate (raft exists + moving + view inside the room, `Spawner_Bago_update.gml:34-44` / `Spawner_Moby_update.gml:21-33`), Bago same-dir at raft ±128·−facing (else hspd `(24*facing)&255`), Moby ±80 relative along the raft's travel dir. b4_ pins (probe_batch4 → folding into probe_palace). Note: no quest-1 room co-authors SpMoA with a raft — the Moby branch is faithful-but-latent, exactly like GM's unconditional code.
- [x] ~~**Spawner_Bullet (SpBuA) aims at Link**~~ DONE 2026-07-05 (gap-audit): the "projectile" kind fired a flat horizontal bolt ignoring facing + Link's height. `spawner.gd` now has a faithful `bullet` kind porting Spawner_Bullet_update — is_facing_pc gate (facing_dir from ver: 1=right/2=left), 224px range, every-32f, and the `dg_SPEEDS[goDist1()]` ballistic table (hspd+downward vspd picked by distance so the straight shot meets Link's height). Soak-verified in PalcB_010 (rng 56→idx2, 120→idx6, 152→idx5). SpBuA remapped to kind "bullet".
- [x] ~~**Spawner_Rock (SpRoA) still approximate**~~ **SHIPPED W3 polish-B (2026-07-10)** — `spawner.gd` `rock_stream` kind (the legacy "projectile" map value routes to it, so no main.gd change needed): 32f cadence (`!(g.counter1&$1F)`, `Spawner_Rock_update.gml:6`), cap 4 (`avail_uidx_goc(4)`, :11-14), spawn at the view edge opposite travel (`viewXC()+viewW_()*−_DIR+4*_DIR−8`, :26-28) at `pc.yt + dl_YOFF[rand&7] + 1` (table {0,$10,−$10,−$20,−$30,−$40,0,$10} each +3, init2:34-48; `_YOFF` extra honored — none authored), hspd ±$10 = 1.0 px/f flat (:41), off-view retire (Projectile_update_1a:28-32). Quest-1 census = **11** rows (not 9). ver-2 (raft `_DIR = -PlatformRaft.hspd_dir`) stays with the raft-interaction entry above. polb_ pins in probe_enemy_ai.
- [x] ~~**SpawnMarker enemies + the `_Data` extras pipeline**~~ **SHIPPED 2026-07-05 (SPAWN_EXTRAS_PLAN phases A-E, suite+soaks green)**: extractor captures all extras (named ladder + raw `_Data` slots), quest-2 leak FIXED (77 spawns filtered), per-spawn `_PI` palettes applied (243), **Blooby** (EnemyBumper pogo bumper), **BoBoA** (generic), **Aruroda** (eye-window armor + tail fireballs), **Gellzem** (eye-stack pillar) all ported. STILL OPEN from that plan:
  - [x] ~~**Eyenocc** (1 spawn): waypoint-sequence mover; needs the `_Sequence` dm builder (Eyenocc_init2) + f.dm_quests persistence.~~ **VERIFIED SHIPPED (hygiene pass 2026-07-10)**: `eyenocc.gd` — the `_Sequence` builder (`_parse_sequences`) + per-stab advance + solid footprint are done (dispatched `main.gd:3380`); see the ticked "Eyenocc object port" entry §Challenge/Kakusu. **TAIL CLOSED (L3, 2026-07-10)**: cross-save sequence persistence shipped — `SaveGame.eyenocc` valued map mirrors `f.dm_quests[dk_spawn+"_Sequence_Num"]` (`Eyenocc_update.gml:26-29` write / `Eyenocc_init2.gml:34` read; the value is the PACKED sequence_num, hi-nibble sequence / lo-nibble sub-step — a boolean set can't carry it); `eyenocc.gd` seeds its static cache from it at `make()` and writes both on advance; additive save key, no SAVE_VERSION bump. Pinned in probe_palace (`_l3_eyenocc_pins`, +8).
  - [x] ~~**BubbA ver-bitflag overhaul** (136 spawns)~~ **SHIPPED 2026-07-06 (session 19)**: `scripts/enemy_bubble.gd` (obj 55, dedicated class, routed off EnemyFloat). `ver` IS the flag bitmask — FAST 2 (2px/f), GIANT 8 (32×32, splits into two FAST bubbles at hp<192=dl_HP[27]), DORMANT 16 (grav-1 floor rest, invincible, wakes on FIRE — unported so a permanent floor hazard, GM-correct sans fire); `_Direction` (default 0xA=up-left) → hspd/vspd_dir via bit_dir(&3 / &12). Signature RICOCHET: horizontal reverse when the centre x crosses the view edge (giant: any edge) OR cs&3; vertical reverse when the whole body clears viewYT-8/viewYB+8 (GM ocs = !ocsV1) OR cs&12 — ocs decoded from GO_update_ocs (bit 4 = centre-x off-view; 224 = all 3 vertical points). Touch drains 2 MP every other frame (mp_drain). BLU palette pinned via pal_override (init2 GO_init_palidx overrides the data RED); PalcG buff (HP255/atk4) for base/FAST vers. Draw = aura(4)+skull(7/8) or the 2×2 giant quads (136/137). Vers in quest 1: 1/2/8/18/32/34 (160 rows, 53 rooms). probe_palace: flag+dir decode, wall ricochet, giant split, MP drain. **DEFERRED within:** CLING 32/34 (14 spawns) approximated as a normal bouncer (the dg_cling 9×9 wall-crawl is a big finicky subsystem) — **SUPERSEDED: CLING SHIPPED Phase 3 2026-07-09, see the dedicated entry below**; STAB 4 sword-bounce (no quest-1 spawns); FIRE-wake for dormant — **SHIPPED session 18 (dormant bubbles now wake on Flame1)**.
  - [x] ~~**Aruroda movement**: Enemy_update_2/3 ledge pace simplified to stationary (same convention as Zora).~~ **SHIPPED W2 polish-A (2026-07-10)** — see the Zora ledge-pace entry (shared `EnemyEmplace._pace_tick`/`_fall_tick`; Aruroda paces EVERY frame, `Aruroda_update:49-51`, grav 2 `Aruroda_init2:14`).
  - [x] ~~**Gellzem eye-HB x-nudge**~~ **SHIPPED (COSMETIC_RESIDUE §C2.3, 2026-07-11)**: Gellzem_update:26-40 derived — hb_x = xl + (3 if even eye else 0) + (1 if sway-flip); sway = g.counter1&16 (Geldarm_udp:6-13) via the port's counter&16 proxy; EYE_HB_XOFF 1 / W 4 / YOFF 2 (Gellzem_init2:49-52). 5 gz pins, both facings × both parities (enemy_emplace.gd _gellzem_eye_hb).
  - [ ] **MazIs Blooby eyeball decision (§5.1)** — now a one-room recipe (2026-07-17 static work-up): the 5 string-form Bloobys live in **GM Maze Island room 254** (_MazIs_FE, tile MazIs_254 — the tall _CYN4 climb room, L/R exits, five purple Bloobys stacked y 896→224; rm_data_init_MazIs_A.gml:761-765). Blooby_init2 reads the _Data slots through val() (a pass-through, NOT a parser) -> sign_("_HSPD_Direction1") is a string>real compare — GM cannot produce clean patrols there; expect STATIONARY (swallowed error) or a compare-error popup on approach. Port side-by-side: `ZALiA.exe --scene=MazIs_254 --play` (ours patrol 0.5 px/f between the authored bounds = dev intent). If GM shows stationary and GM-observed is preferred, flip `EnemyBumper.DEV_INTENT_NAMED_ARGS = false` (one flag).
- [x] ~~**Rare minis still generic** (no ai tag → generic walk/float fallback): Blaze, Boggnipp, Snaraa, Stalfoon + palace minis Capper, Growkke, TonnA. (Grunt/MoblB done in Enemies VI. Blooby/Aruroda/Gellzem/Eyenocc/BoBoA are worse — they hit SpawnMarker, see the extraction blocker above.)~~ **VERIFIED SHIPPED session 19 Phase C + never-spawned ruling (hygiene pass 2026-07-10)**: Blaze / Boggnipp / Snaraa now have dedicated classes (`enemy_blaze.gd` EnemyBlaze, `enemy_boggnipp.gd` EnemyBoggnipp, `enemy_snaraa.gd` EnemySnaraa), dispatched in `main.gd:2516-2525`. **Stalfoon (StfnA) / Capper (CappA) / Growkke / TonnA = never-spawned in quest 1** (`notes/PORT_GAP_AUDIT.md:71-74` never-spawned-anywhere families, "most are quest-2 or unused") — no port work owed. The trailing parenthetical is also stale: Blooby/Aruroda/Gellzem/BoBoA shipped in SPAWN_EXTRAS phases A-E and Eyenocc is ported (both above), so none hit SpawnMarker now.
- [x] ~~**Zora ledge-pace** (Enemy_update_2/3) — simplified to a stationary spitter.~~ **SHIPPED W2 polish-A (2026-07-10)**: `EnemyEmplace._pace_tick` = `Enemy_update_2.gml` byte-verbatim (64f move / 64f pause on the instance counter; direction re-decided only at 0/128; the GML ±1-truthiness quirk ported AS WRITTEN — facing +1: fwd $08=+0.5 px/f / back ~$10=$EF=−1.0625; facing −1 INVERTS: $0F=+0.9375 away from facing / $F8=−0.5 toward — plus the wINwAll(x−$18/$28, $30, 0, cam_x_range()==rm_w) edge band gating the counter-$80 back-up) + `_fall_tick` = `Enemy_update_3.gml` (grounded clip+stop; airborne updateY, VSPD_GRAV 2 = 0.125 px/f², `Zora_init2:21`). Zora paces only while ducked (`Zora_update:72-77`, hspd=0 every frame :68, `if!(cs&3) updateX()` :60); spit/stand/facing cadence untouched. pol_ pins in probe_enemy_ai (+31px window, $EF/$0F/$F8 bytes, band fail, stand freeze, grav 2 fall+clip). Known GM-equal nuance: EastA_000's Zora falls from its authored perch to the type-3 water-surface strip at spawn (GM does the identical Enemy_update_3 drop — same grid, no snap in Zora_init2).
- [x] ~~**Wizard/Mago teleport targeting** uses player-relative x; GM uses view+mods.~~ **SHIPPED W3 polish-B (2026-07-10)** — `enemy_caster.gd wizard_teleport_x/mago_teleport_x`: Wizard = the SHIPPED case 2 (`mod_Wizard_TELEPORT_AREA` 0→1→2 last-write, `init_mod_control_props.gml:414-416`; `Wizard_update.gml:84-91`: ≤256px window anchored `max(cam_xl_min()+64, view_xl_og)`, right-capped `cam_xr_max()−64`, + exact `prevent_spawn_in_pc` displacement `pc.x + (ww_+8)·sign_(x−pc.x)`); Mago = `view_xl_og + rand() + ww_` with ADJ3 ±48 pc-clamp when solo+odd byte (ADJ1=1/ADJ3=1/ADJ2=0 shipped, `Mago_update.gml:120-139`) + the ADJ1 flame spawn x = centre+4·facing−ww_. polb_ pins in probe_enemy_ai.
- [x] ~~**Stalfos ceiling-chain mod** (`mod_STALFOS_CHAIN`).~~ **VERIFIED SHIPPED session 19 (hygiene pass 2026-07-10)**: `enemy_jumper.gd` `_setup_chain()` (Stalfos_init2:27-41) — UP ceiling scan, chain link spr 572 at 5px pitch, hang anchor `ceiling_y + 5·(chain_count-1) + 3`, pinned + tucked pose + chain draw (`_draw` Stalfos_udp:38-40) until the OG window contains the body, then gravity drops it and `dropped`=hasDroppedFromSpawn kills the chain. Same work is already documented in the PRXM t2-round entry above (§Palace objects).
- [x] ~~**IrKn beam variant** (`abilities & 32` — projectile knights; FokkA already fires beams).~~ **VERIFIED SHIPPED (hygiene pass 2026-07-10)**: `enemy_walker.gd` `_irkn_beam` = ver 3 (abilities&32, set at :260) — fires `spawn_enemy_shot("swordbeam_e", ...)` instead of a stab (:962-967) with ATTACK_DIST widened to 96 (:989). Not a stub; ver-3 knights fire beams.
- [x] ~~**Bago WestA area overrides** (ATTACK_LEVEL 2, XP_IDX 3 in `_WestA_`)~~ **SHIPPED W3 polish-B (2026-07-10)** — see the per-area overrides entry (enemy_bago.gd set_combat, `Bago_init2.gml:30-35`).
- [x] ~~**GM global-frame anim sync**~~ **SHIPPED (COSMETIC_RESIDUE §C3.2 + integration, 2026-07-11)**: `GameObj.gcounter1` = GM g.counter1 (main.gd `(g+1)&255` per non-frozen frame, update_game_timers:54; reset 0 on room entry, g_Room_Start:1014; probe_player pins wrap+bit-read). All 22 multi-instance GM-global draw reads switched (full site table = the C3 stash in notes/COSMETIC_RESIDUE_PLAN.md + the integration report), incl. the BEHAVIOR patrol wave enemy_walker.gd:742 (Enemy_update_1:123, GM-fidelity ruling — playtest the Daira/Goriya sway). GM-per-instance timers stay per-instance. Suite 7/7 zero SCRIPT ERRORs; DthMt_006 lockstep + TownA_007 soaks clean.
- [x] **Anim-sync residuals — part (1) mask flattening SHIPPED session 30 (2026-07-12)**: FieryMoa &16 (FieryMoa_update:3), BossBot &16 (BossBot_udp), Boggnipp `8<<(state==IDLE)` (Boggnipp_udp:2-3 — 16f idle / 8f active), Bagin per-substate (Bagin_udp: IDLE GOB_udp_1(16) yScale 1 / JUMP 8 + yScale −1 falling / RESURFACE 8 + yScale −1 — the leap now somersaults like GM), NPC fairy flutter &4 (RestoreFairy_udp sign(g.counter1&4)), RestoreFairy bob+wing moved to g.counter1 (was the instance counter), Myu = INSTANCE counter&12 (Myu_udp — was doubly proxied to the global &8). GELDARM writhe deliberately KEPT per-instance (paired with Gellzem's pinned eye-HB — the prior C2 ruling). ~~STILL OPEN — part (2) per-instance-though-global~~ **PART 2 SHIPPED R7 (2026-07-17, R7_BURNABLES_PLAN §4; ruling = the standing session-30 GM-fidelity precedent, playtest the results)**: grunt pose+legs -> g.counter1 (Grunt_udp:2,:11 — the poke box now pulses room-global; the 2 old poke pins re-keyed to gcounter1), duel wander wave -> gcounter1 & 64 (Geru_update:160; also fixes the missing room-reset/pause-freeze the Engine.get_physics_frames() proxy had), Wheep -> flutter was MISSING not desynced (single-frame sprite; now the Wheep_udp:2 x-flip on gcounter1 & 8) + hover on gcounter1 (get_hover_y_adj(3)), NPC walk frame (NPC_get_sub_sprite_idx:1, new walk_frame_b seam) + door descent (NPC_4_update:198 gcounter1 & 15). r7_ pins in probe_enemy_ai + probe_ui.
- [x] ~~**Boomerang whirl sound loop** (Goriya throw audio). **UPDATE session 28:
  the keepalive mechanism SHIPPED (GameAudio.keepalive, W2 audio); only the
  one-line call site in the Goriya boomerang tick remains — see the Audio
  section at the bottom.**~~ **VERIFIED SHIPPED session 28 (hygiene pass 2026-07-10)**:
  the call site landed — `projectile.gd:207` `GameAudio.keepalive("_Boomerang", self)`
  in the "boomerang" branch, gated on not-reflected (update_Boomerang.gml:4-9).
  DUPLICATE of the ticked "Boomerang whirl call site" entry §Audio (bottom).
- [x] ~~**Wosu far-cull**: Moby got the 592px far-cull (Enemies VI); Wosu that march offscreen still count against the global cap of 4 until something frees them. Check whether streams stall in long rooms.~~ **SHIPPED residue R1 (2026-07-10)**: `enemy_ground.gd:_wosu_far_cull` — the GM engine band (Wosu_update:2 → GOB_update_2b:1-4 via in_despawn_dist: view_og ±352, view_xl_og = clamp(pc.x−128, 0, rm_w−256)); spawner-fed instances only (data/PRXM rows exempt — main's `_tick_prxm` re-arm bookkeeping owns those). Frees SpWoA cap-4 slots so streams no longer stall.
- [x] ~~**ShadowLonk normal-path gravity**~~ **SHIPPED L1 leftovers (2026-07-11)**: duel path update_y2(72,5)→(60,4) — ShadowBoss_update_1.gml:21 runs updateY2(GRAV_ADD, TERMINAL_VELOCITY)=60/4 for BOTH stun and duel (init2:24-25); 72/5 existed nowhere in GM. sl_ terminal-fall=4 pin in probe_enemy_ai; no old pin encoded 72/5. (GM has no jump — the port mirror-jump vspd=252 remains an unpinned port approximation.)

## Combat
- [x] ~~**react_sword masks intentionally NOT applied**~~ **VERIFIED SHIPPED Batch 1 (2026-07-10)**: `game_obj.gd resolve_sword_hit` consumes the packed mask (low byte = damaging stances / >>8 = clank via `_sword_clank` / >>24 = react-only; sword-upgrade `items&32768` folds clank into damage — GOB_body_collide_pc_sword.gml cited in-code); non-boss + `!=255` gated so bosses/normals are untouched. FELT: TektA/ZoraA clank (fire or thunder kills), MagnA clanks (THUNDER kills — the old "immune" wording was imprecise), WizaA fully sword-inert (thunder-only). Fire damage bit fixed `&1`→`&2` (BIT_FIR1) in player_flame.gd — TektA/TorchA/Cucco/Kakusu006/TonnA/ZoraA were silently fireproof. 22 b1_ pins in probe_palace.
- [~] **FIRE / THUNDER / SPELL spells missing** (port has SHIELD, JUMP, LIFE, REFLECT, FAIRY of GM's 8). FIRE unlocks the react_sword masks above. **PARTIAL — annotated (hygiene pass 2026-07-10)**: FIRE (16, session 20 Phase H `player_flame.gd`) and THUNDER (128, session 22d — see the ticked THUNDER entry §Spells/Bubbles) are both SHIPPED and in `main.gd:SPELL_ORDER = [1,2,4,8,16,32,128,256]`; SUMMON (256) also shipped W5. **ALL 9 SPELLS SHIPPED — ENIGMA (bit 64) closed 2026-07-10 (solo Opus agent)**: `main._cast_spell` case 64 → `_enigma_transform` (transforms on-screen `react_spell` enemies into Bot_A ver-1 hp-0 husks, `update_spell_effects.gml:61-146` verbatim — the ONLY reachable leg: no shipped enemy carries react_spell 2/3, so the Ache01/ReFaA legs are dead data; the husk is a 1-hit-kill lingerer, GM has no passive hp≤0 death); cost 16 (level-9 floor 24 × the THUNDER ratio, same derivation as SUMMON); taught by the New Kasuto NPC_7 (already data-wired, spell_id 64); SPELL_ORDER/pause tab now carry all 9 bits; new `--castspell=BIT` soak hook; Ganon3's SlimeSpawn hook fires; ENIGMA-containing tablets completable. 12 pins (probe_player 7 / probe_ui 5), suite 7/7, 4 soaks (on-camera gating proven — off-view enemies untouched).
- [x] ~~**Magical Key House reveal cutscene (cutscene_build_house_1)**~~ **SHIPPED session 30 (2026-07-12; plan = ENIGMA_SPELL_PLAN §9)**: cast ENIGMA in the New Kasuto street (TownA_027) → pc_lock + the 10×16 house RISES one tile-row per 4 frames (roof/door/wall rows decoded from g_Create.gml:1914-23 MKH_TSRC_DATA — ts7 BE/BF/DC/DD + ts35 F3, painted on an L_MKH layer w/ the authored PI_BGR4 material, art-only like GM's 5-arg tile_change_1a), `_BridgeCrumble` per step, done at ctr 68 → lock released + the `_TownA_1400` door opens (new `opened_exits` runtime dict — data stays pristine; cleared per populate, matching GM's per-visit reveal, g_Room_Start:235). The driver keys off spell_last_used()==64 so re-entering with ENIGMA still last-cast AUTO-REBUILDS (Cutscene_MagicalKeyHouse_update:1 — GM-true). Start theme `_MagicalKeyHouse` is Niko-set-only in GM; the Phase D set-overlay reproduces that silence-elsewhere for free. 5 mkh_ pins; suite 7/7; headless end-to-end (`--scene=TownA_027 --play --castspell=64` → "house built (ctr 68), door open"). FIRE unlocking react_sword = the react_sword entry above (SHIPPED Batch 1).
- [x] ~~**Node2D bosses not on the GameObj boss-death framework** (Barba, Thunderbird keep their own hurt()/free paths; beam can't clank off them via react_proj)~~ **SHIPPED (BOSS_REACT_PROJ_PLAN, 2026-07-12)**: the death CEREMONY was already wired (BM1 — director.start_death→death_tick 127f strobe→chain-kill→explosion→gate). The residual — the PC beam couldn't clank off them because they're `Node2D` and `PlayerBeam` skips non-GameObj — is closed: both bosses now carry `react_proj = 0xFF00` (combat.json = GObjData) + `beam_rects()`; `PlayerBeam.tick` scans the `boss` group for non-GameObj nodes and clanks the beam off them (`react_proj>>8` → `_spend()` + `_StrikeSolid`, GM GOB_body_collide_pc_proj), no HP loss — consistent with the ~55 GameObj clank enemies. Also fixed a copy-paste bug: both bosses played `_PC_Death` (the *player* death sound) on the kill → now `_EnemyDeath` (damage_gob.gml:14). GameObj bosses (Ganon1/2/3 etc.) stay excluded — their scripted GM endings own the beam (Ganon3 battle_1b). probe_enemy_ai rp_ ×5; PalcF_033/PalcG_021 soaks clean. Two parallel sub-items deferred below.
- [x] ~~**FIRE-spell projectile has no `react_proj>>8` clank handling for ANY enemy**~~ **SHIPPED (PROJECTILE_CLANK_UNIFY_PLAN, 2026-07-12)**: `player_flame` gained the `react_proj>>8 & BIT_FIR1` branch — the flame now STOPS + disintegrates off armored bodies (the ~55 `0xFF00` clank foes + the Node2D bosses via a `boss`-group scan mirroring the beam) instead of phasing through, SILENT, and shoves the enemy 12*facing (GM `_can_push_back=1`). Added the beam-style disintegrate state (`_disint` + Disintegrate1/2 draw). probe_palace b1_ (flame CLANKS off WizaA, pushes 12); suite 7/7 + soaks.
- [x] ~~**Beam body-clank plays `_StrikeSolid`; GM is SILENT**~~ **SHIPPED (PROJECTILE_CLANK_UNIFY_PLAN, 2026-07-12)**: the beam `react_proj>>8` body-clank dropped `_StrikeSolid` (GM `GOB_body_collide_pc_proj` is silent — the `_HitShield` clank is the shield path only) and gained the GM enemy pushback (12*facing, `_can_push_back=1`) it was missing. Node2D bosses clank silent + no push (they do not slide). The FIRE clank matches (same GM branch). probe_enemy_ai rp_ (beam pushes 12); suite 7/7 + soaks.
- [x] ~~**Boss draw-model sweep**~~ **VERIFIED SHIPPED Batch 3 (2026-07-10)**: Helmethead/Rebonack/Carock/Gooma/Barba/Thunderbird rebuilt on the Horsehead pattern (GM layer order + verbatim offset tables + SpriteMeta origins; Node2D bosses got local draw_gm equivalents + their GM mob palettes ORG / RED→BLU-on-wound); ShadowLonk verified GM-exact-by-construction (draw_pc_skin = the PC composite). Headline drift fixed: flip polarity was INVERTED vs GM `xScale = facing_dir` on Helmethead/Carock/Gooma/Barba; Rebonack's rider was a top layer at a hand offset (GM: bottom layer + XOFF_DATA turn squash + bob); Thunderbird's wings were above the body, missing the +12 flap base, composite 8px right, raw coding colors. 31 b3_ pins in probe_enemy_ai; PalcB/C/E/G + PalcF_033/PalcG_064/PalcD_025 soaks clean. Ganon1/2/3 excluded (fresh W5/W6 GM draws; W7 owns). Draw sub-gaps CLOSED by residue R1 (2026-07-10): Rebonack riderless horse SHIPPED (glide/hover/park + explosion mirror, bounded by the knight's poof — see the new entry below); ShadowLonk stun strobe SHIPPED (with the GM 8-hit `hp--` duel + 255 death-fall — the invented explosion ceremony + 1000-XP grant removed; GM awards nothing on this path); Node2D dark-mob material SHIPPED for Barba/Thunderbird (boss_ganon.gd no longer exists — deleted by W7). Gooma overlay 365 = DEAD CODE in GM (mod_Gooma_Projectile_1 = 0, init_mod_control_props.gml:185 / ZALiA-src :485 "OG, no projectile") — port already exact, no change. Gooma SWING view-window gates SHIPPED L1 leftovers (2026-07-11): udp:56 wINwAll body-span + :62 ball-x gates ported verbatim on the pinned-arena view (viewXL=arena_x−240, viewW=480); DRAWBACK ball ungated per udp:39-53. The arena==view mootness is now probe-recorded (2 b3_ pins, incl. a gate-fails-at-view-edge liveness check).
- [x] ~~**Rebonack dismounted knight lacks the GM boss death ceremony**~~ **SHIPPED L1 leftovers (2026-07-11)**: new RebonackKnight host (rebonack_knight.gd extends EnemyWalker) — obj 30 = Rebonack01B, chain Rebonack01B→Boss(25) (objects.json), scripts 386/424/425/426/652/385 (GObjData:839; the fighting brain IS the IronKnuckle brain, beam-armed per IronKnuckle_init2:94); death_tick()→boss_death_tick() = the full 127f strobe (EXPLODE_DELAY1, init_vars_gob_1a:5) → 255f shower → DROP. The "key DROP" is GM-RESOLVED: DROP_ID=0 (GObjData:840) — NO item; the DROP phase pays XP only, dl_XP_DEFAULT[25]=300 +1 (`xp==300 && is_ancestor 30`, state_DROP_step:15) = **301**, awarded by the horse. Horse is_boss=true (GM-true, obj 29) survives the chain-kill; the explosion mirror now gates on the SHOWER (`_boss_explo`, RebonackA_draw:35,52) and runs its full Explode_DURATION 32 — the poof bound is gone. Knight HP = 48 APPLIED by leader under the GM-fidelity ruling (2026-07-11): rebonack_knight.gd `set_vitals(48, 0)` — HP_IDX 17 (GObjData:840) → dl_HP_DEFAULT[17] = 48 (init_data_hp index 17), xp 0 on the knight (the horse pays 301); probe_enemy_ai green. Still open: the ver-2 (GP) form (XP_IDX 28 = 600, no +1) not threaded. 5 rk_ pins in probe_enemy_ai.
- [x] ~~**Boss spawn-anchor audit**~~ **SHIPPED W3 polish-B (2026-07-10)** — every boss's net init2 anchor re-derived from its own GML and coded in the boss files (`anchor_spawn(pc_x[, view_yc])`, called from `_ready` at room load = GM init2 time; `BossDirector.init_2b_xc/prepare_arena/init2_ground_y` are the shared Boss_init_2b/Boss_init_2/get_ground_y helpers): **Horsehead** 2b(-1) side flip, raw Y (the old frozen (−8,−24) stayed retired from round 3); **Helmethead** 2b(-1) + top = GROUND_Y(arena_x)−32 (`Helmethead_init2.gml:8,112`) + its port-invented gravity DELETED (Boss_update_2 = updateX only); **Gooma** 2b(-1) ww_ 12, raw Y, invented gravity DELETED (`Gooma_init2.gml:8-9`); **Rebonack** dist=(arena_w>>1)+$28·sign_(arena_w==PAGE_W), faces the centre, y−2 (`RebonackA_init2.gml:88-95`); **Carock** ver-2 random far-side column + top = GROUND_Y(arena_xl+8)−48 (`Carock_init2.gml:11-23,37-43`); **Thunderbird** X = arena_x ± 272 (=viewW_+ww_+$10) fully off-view + raw Y (`Thunderbird_init2.gml:8-9`); **Barba** raw-x, HIDE draws nothing until rise (verified, `Barba_init2.gml:29-30`); **ShadowLonk** raw (no 2b). PLUS the soak-caught arena fix: `BossDirector._compute_arena` rewritten to the GM scan order (`Boss_init_2.gml:13-29`: ceiling row = find_row_solid UP from viewYC, wall = find_clm_solid LEFT along the under-ceiling row — the old port heuristic wall-scanned a feet-adjacent row and collapsed Helmethead's PalcB_016 arena to 16px; now 160/608, soak-proven). polb_ pins in probe_enemy_ai. **Ganon formulas recorded for W5-W7** (out of the slice, single-skull stand-in keeps its offsets until then): Ganon1 raw X, top = `g.rm_h − hh` (feet at room bottom, `Ganon1_init2.gml:15`); Ganon2 centre x = `g.rm_w + 8 + ww_` (off the right edge), top = GROUND_Y−hh (`Ganon2_init2.gml:16-17`); Ganon3 raw X (own arena scan), top = GROUND_Y−hh (`Ganon3_init2.gml:9,62`).

## Horsehead specifics (Enemies VI leftovers)
- [x] ~~**Quest-2 mace throw**~~ **VERIFIED SHIPPED (#198; ledger tick session 39/#205)**: boss_horsehead.gd:134-162 is the full Horsehead_update.gml:41-77 ladder (IDLE far-gate + ProjAttack timer 16-init, SWING-frame Mace1 at (x+10*dir, yb-22), retimer 96 ± irandom(32)+timer floor 80) and :53-56 the HP_IDX=20 -> dl_HP[20]=72 / XP_IDX+2 quest-2 rows. The row's restore condition (quest-2 support) fired at #198 and the code went in with it — this row was stale.
- [x] ~~Arena gates (obj 221 invisible walls at arena_xl/xr) + Boss_init_2b re-positioning — port relies on view lock only.~~ SUPERSEDED session 17: real ArenaGate nodes + solid seal landed (BOSS_CHAIN_PLAN Phases 2-3, soak-proven). Boss_init_2b re-positioning = the Phase 5 anchor audit (still open, see Combat section).

## Overworld
- [x] ~~Flute, River Devil~~ **SHIPPED UNPORTED_MECHANICS Phase 7 (2026-07-10)**:
  OW Attack-while-standing flute in `ow_player.gd` — 144f tune freeze
  (round(2.2629s×60)+8, Overworld_Step:332), River-Devil banish to the authored
  under-tile ($04B3 bridge) on the faced cell, Three-Eye-Rock reveal 2 south
  ($91, opens `_PalcF_00`); data = `ow_flute.json` (new `extract_ow_flute.py`;
  exactly 1 River-Devil cell $8A8D authored). Latches reset on town/dungeon
  transit per g_Room_Start:610-649 (port proxy: OW re-entry from `_Palc`/`_Town`).
  **Deferred remainder**: the transit reset restores only the flute-swapped cells —
  generalize the choke point when boulders/hammer/boots OW tile events port (GM
  copies the whole dg_tsrc/dg_solid grids back from defaults, :621-622).
- [x] ~~Bait item, boots water-sparkle, boulder/hidden-tile OW events (the
  Jump/hammer branch, Overworld_Step:120-269), fall scenes.~~ **SHIPPED W3
  OW-tail (2026-07-10, spec = notes/unported_mechanics/RESEARCH_OW_TAIL.md):**
  - **Boots fix**: type-2 walkability restricted to the 410 solid
    `dg_ChangeTiles_Boots` members (extract_ow_tsrc.py + ow_boots.json; the
    411th authored cell $8996 is already-walkable land the event only
    REPAINTS as water — kept type 0 + art repaint at OW entry). Ocean-walk
    exploit CLOSED (48,715 water solids -> plain solid 1). BTI sparkle VER 2
    verbatim (`ow_sparkle.gd`, Overworld_Step:699-799; corrections vs the
    research doc: the BTI block is NOT flute-gated — only the dead VER-1
    loop is — and BTI_DURATION4/5 = $6C/$8C, not $4E/$6E).
  - **Bait** (aim-only, Main `_bait_*` + ow_monster): fuse init 2, one
    decrement per hostile-spawning pass, meat 1 tile behind Link for 256f,
    fuse reset 3±1 (1/8 each), hostiles spawn meat-side, VER-2 wander escape
    + anti-chase valve OFF while down; spr_Item_Meat_1a/PI_MOB_ORG. Riders:
    blobs stay frozen during the raft glide (pre-existing deviation; GM
    moves them) — only the meat clock ticks there; the flute gate
    (enc_*_update:4) now also freezes blobs/spawns/bait during the tune.
  - **Hammer** (`ow_player.gd _hammer`, Overworld_Step:117-269 + data
    extract_ow_hammer.py -> ow_hammer.json): instant faced-tile ladder —
    New-Kasuto reveal $95B8->$0472 `_TownA_12`, `_Forest_Hammer`
    $8587->$04EF `_EastA_70` (REVEAL only; cucco content stays out by user
    ruling), forest $30->grass, 18 boulders -> authored under-tiles (2 hide
    `_Fall_04` holes), Boulder Circle w/ save-shuffled order
    (SaveGame.boulder_order/_dialogue + `_Boulder_Circle_Complete`; correct
    order in ONE OW visit -> persistent hole $C13E re-applied every entry).
    The Phase-7 "generalize the transit-reset choke point" remainder above
    is CLOSED: `ow_reset_session` owns flute+hammer latches + world-open
    restores; circle re-arm + boots art re-apply run at every OW entry.
    Circle NPC hint dialogue SHIPPED residue R2 (2026-07-10): the wizard
    page-D composition (npc.gd `_boulder_clue_text`, `update_Dialogue.gml`
    ZALiA-src :284-310 — "BOULDER<CIRCLE...>" + Nth + direction) consumes
    SaveGame.boulder_dialogue; town↔spell registry per g_Create.gml:1877-1884
    (both Mido wizards say the 4th, GM-matching).
  - **Fall scenes** (`fall_scene.gd` + main.gd `_fall`): the 109f striped
    transition ($6D, g_Create:3582) for the 7 OW `_CutScene` cells and the
    43 fall-typed side-scroll exits W1 typed (etA1/etB2/etB3 — incl. the
    Great-Palace connector `_EastA_6500`); music-stop + `_FallScene_Sound`;
    damage-pose PC + black shadow at 2px/f; elevator-riding + encounter
    suppression (qual_fall_scene:4-5). Approximations (headers cite): flat
    stripe ends (GM dithers 8x8 caps), no $22 enter-timer phase (the port
    swaps instantly), GM's Current_Fall_Speed sign-latch quirk across
    mixed-direction falls not replicated (each fall signs 2px/f by its own
    direction).
- [x] ~~**Anarkhya alt-overworld** (second world map)~~ **SHIPPED session 34
  (2026-07-16, task #186, notes/ANARKHYA_PLAN.md)** — the old row's premise
  was WRONG: not a second world map but OPTIONS → OTHER "ALTERNATE OVERWORLD
  GRAPHICS" (OFF/ON, artwork by Anarkhya + Wyng) — a visual tile-art swap
  over the SAME overworld (grids are TSRC-only; collision/biomes/encounters/
  music untouched; OptionsMenu_Create:541-548). Port: two full-grid
  TileMapLayers (`L_OW_ANARK1/2`, z 6/7 above L_OW_TSRC) built from the
  already-shipped `anarkhya_OvrwA_00.json` via the scene painter; boulder
  stamps + 5 runtime event mirrors (NewKas town / boulder rubble / circle
  hole / river-devil clear / three-eye palace) in ow_player.gd with a latch
  that survives cave transits and clears on the town/palace def-copy;
  toggle only acts standing ON the overworld (Other_update:167 room_type
  gate) and is session-only (no pref key in save_game_pref — GM verbatim).
  Conscious deviations ([P], plan doc): toggle applies instantly/cleanly
  (GM strands stale tile windows mid-session); the 23 diag-flip cells render
  TRANSPOSEd like every room (GM silently drops rotation); GM's dead
  flip-offset code (tile_change_3:12-14) not replicated. Also fixed in
  passing: confirm now toggles IT'S HALLOWEEN? (GM `_InputConfirm_pressed2`;
  the port row was L/R-only).
- [x] ~~Horizontal centre-lock camera for `View & 2` rooms (camera currently
  just clamps to bounds).~~ **SHIPPED W3 OW-tail (2026-07-10)**:
  `Main.view_pin_x` = g_Room_Start.gml:1149-1156 verbatim (bit $2 OR
  viewW>rm_w OR rm_pages_x==2 -> camera clamp collapses to the room centre,
  cam_xl_min==cam_xl_max) consumed in `_swap`: the 28 flagged scenes pin, and
  EVERY 512-wide room crops 16px/side — horizontal scrolling only in >=3-page
  rooms with bit $2 clear. Vertical bit-1 handling untouched (validated
  earlier). PC movement into the cropped band stays free (GM: only
  view_lock_boss blocks the PC).

## Towns / NPCs
Session-21 TOWN FIDELITY (5 waves, `notes/TOWN_FIDELITY_PLAN.md`) SHIPPED: extractor
Backside return-goto fix + `_DK` dialogue set-form (real townsfolk gossip restored);
townsfolk one-way-cross AI (per-VER 16/12/8/12, ±352 despawn); one-context-page
dialogue + `-P` cost glue; door ceremony re-keyed to the GM `counter` axis +
`ver`→TYPE + NPC_5 inside-start/emerge. Remaining conscious deferrals:
- [x] ~~**Door LEAF art has no extractable PNG**~~ **SHIPPED W2 polish-A (2026-07-10)**:
  `NPC.stitch_leaf_image()` assembles `TownDoor1_SPR` at load from
  **ts_Man_made_1a_WRB** (the "tileset-7" in the old note was the dl_tileset SLOT
  index, not the asset — RESEARCH_POLISH_BUNDLE §8) tiles $D8/$D9: a 2×4 grid of
  $D8 with the $D9 doorknob at rc "20" (row 2 col 0; `g_create_sprites.gml:552-611`).
  DOOR_PI resolved the GM way (`NPC_init2:296-309` port form): scan the scene's
  TileMapLayers for the $D8/$D9 doorframe cell at ((DOOR_XC>>3)−1, (GROUND_Y−24)>>3)
  and reuse THAT layer's palette material — leaf baked through it on the CPU
  (`NPC.bake_leaf_texture`, the baked_mob_texture trick — the NPC CanvasItem already
  carries its MOB shader), span = the palette's "B" slot (`NPC_draw_door.gml:19`
  `get_pal_color(p.pal_rm_curr, DOOR_PI, "B")`), fallback = a pal_pi==1 layer /
  bgr1 material. Draw is now GM-shaped: ANY open state = full 16×32 span in the
  house tone; OPEN1 additionally overlays the leaf's LEFT half (knob column) at the
  opening's right half (`NPC_draw_door.gml:21-26`). pol_ pins in probe_palace.
  Nuance kept: span color reads the layer material's slot-2 (== the raw B for
  unpermuted door layers; GM ignores DOOR_PI_PERMUT for the span too).
- [x] ~~**Service effect is instant**~~ **SHIPPED W2 polish-A (2026-07-10)**: the serve
  press arms `NPC.restore_hp/mp = max(stat_max, $FF)` (only if not full —
  `update_Dialogue.gml:727-744` SUB_STATE_ACTN1) and `NPC._tick_stat_restore`
  drains +2 hp on ODD frames / +2 mp on EVEN (`update_stat_restore.gml:42-61`,
  timer cut dead at max) with the `_CursorSpellMenu` loop cue (:34-35; the shipped
  restore_fairy cadence) — ≈1 point/frame, a 0→128 heal ≈ 256f. Drains during the
  box AND after it closes (GM g_Step_A2 runs under the DIALOGUE gui states,
  `g_Step.gml:122-153`) — main.gd already ticks NPCs while the box is up. The
  life/magic `house_service` instant-set (and its wrong `_House01` music-track
  play — GM's only serve sounds are the drain cue + dk_SaveGame) is no longer
  called; "save" unchanged. pol_ pins in probe_palace. Deviation: the timers live
  on the serving NPC instance, so leaving the ROOM mid-drain cancels the remainder
  (GM's g.StatRestore_* is global) — ~4s window, negligible.
- [x] **NPC_5 quest-gated Exit `.open` handshake — SHIPPED R3** (session 21): exit
  `open` extracted (151 authored-closed) + enforced in `_check_exits`
  (PC_update_1c:163); NPC_5 finds its co-located exit by rect overlap and toggles
  `["open"]` for the served window; `_quest_complete()` = GM's item-bit switch
  (Mido flower/Ruto trophy/Saria mirror/Darunia child/Bagu's note).
- [x] ~~**Quest-open runtime exits**~~ **SHIPPED for the 3 exits (2026-07-10,
  QUEST_PLUMBING Wave A / QP1).** **SUPERSEDED in part 2026-12-24 (bug sweep C010):
  `open_latched_exits()` is gone and the authored table is never written; it kept the
  doors open for the next file too. `reen_latch_exit()` sets the quest flag only, and
  `_exit_open_live()` works `open` out from the authored value and the running file's
  flag (`Exit_construct.gml:43-62`).** These are NOT quest-event doors — they are
  SELF-LATCHING shortcuts (`Exit_construct.gml:73-94`): emerging through the door
  from the far side (arrival exit == `f.reen`) opens it and latches
  `f.dm_quests[<key>_Open]` forever. Ported: `main.gd` LATCH_EXITS
  (`_TownA_A01`→`_MidoChurch_Open`, `_TownA_1900`→`_FastTravel02_Open`,
  `_WestA_4000`→`_FastTravel03_Open`) + `reen_latch_exit()` in `_travel` (path a)
  + `open_latched_exits()` in `_populate_spawns` (path b, re-applies over the
  JSON's authored open:0) + the NPC_0 ver1 church-door despawn on `_MidoChurch_Open`
  (`NPC_init2:72-78`; keyed off the authored spawn identity — room `_TownA_A`, obj
  NPC_0, ver1, x480 — because the extractor dropped its runtime `g.dm_rm` dialogue
  key, spawn row has `extras:[null]`). Persisted via the new `SaveGame.quests`
  set (see Player systems entry). (R5 note: the always-on `_FastTravel_ExitA`
  street doors already get their lit TorchA marker; that is the separate town
  fast-travel-tunnel family, not `_FastTravel02/03`.)
- [x] **Composed exit-type routing — SHIPPED W1 extractor-v2 (2026-07-10,
  RESEARCH_EXTRACTOR_V2 §2c)**: extract_spawns.py now decodes the composed exit
  type tokens (etA1/etA4/etB2/etB3, `RoomData_Create.gml:417-427` |
  `g_Create.gml:1198-1207`) — 62 exits gain integer types — and `main.gd`
  `_check_exits`/`_travel` route on the CLASS nibble (`type & 240`, GM
  `PC_update_1c.gml:208` `switch (_exit.exit_type & 240)`). This revived the
  **11 DEAD cross-area doors** (etB2/etB3 rows extracted as type:null fell
  into num-routing where `num == 0` reads as an entry anchor):
  `_EastA_F00↔_WestA_4100`, `_EastA_1B00↔_TownA_5401`, `_EastA_4200↔_WestA_4900`,
  `_EastA_6400↔_TownA_7800`, `_EastA_6500↔_PalcH_600` (the Great-Palace
  connector — progression-critical, soak-proven both directions), and
  `_PalcG_5900↔_PalcG_5A00`. The FallScene/VERT flavor bits
  (0x40000/0x20000/0x10000/4) ride along in the data for the W3 fall-scene
  work; ev() also gained unary-minus-on-symbol (+2 previously dropped exit
  rows `_DthMt_2C10`/`_PalcF_1240`, + the `_PalcH_540` stale-x heal).
- [x] ~~**Bulblin disguise system** — the pause-map label hard-gates on it
  (`PauseMenu_update:59-62`: Bulblin town without `Disguise_enabled` shows the
  literal "???"); no Bulblin `_Map_Area_Name` is authored in Town_A, so the
  port's "???" default matches until the disguise is ported.~~ **CLOSED residue
  R2 (2026-07-10) — OUT-OF-SCOPE (TownB)**: the disguise arms only in the
  Bulblin town with the MASK (`g_Room_Start` ZALiA-src :322-329); MASK = ItmAD
  (bit 512) has ZERO quest-1 spawns; all Bulblin NPC rows are TownB_060-096.
  The "???" pause-map default is already GM-matching.
  **RE-OPENED + SHIPPED task #183 (2026-07-16)** — three claims corrected:
  the MASK **does** have a quest-1 spawn (`_EastA_A8`, East_A.gml:2630, the
  DRAGMIRE region); a Bulblin `_Map_Area_Name` **is** authored ("BULBLIN",
  Town_B.gml:22 on every room — the "???" is an explicit UNDISGUISED
  override, PauseMenu_update.gml:59-62); and TownB is quest-1 reachable.
  Shipped: the `_Bulblin` MASK arm (mutually exclusive with the Halloween
  arm), enemy suppression while disguised (ancestor-23 state=0), the Grunt/
  NPC spawner gating, `_Battle02` undisguised music, forced-shut TownDoor1
  leaves + closed_exits, "???"/BULBLIN map label, the projectile
  disguise-drop, and the TownB monster-townsfolk sprite rows (dg_NPC_SPR
  verbatim, NPC_data_init.gml:102-218 — Zant = spr_Fairy_Monster).
  **CUCCO ledger (task #183)**: bit 8 = the FAIRY spell reinterpreted by
  `mod_PC_CUCCO_1` which SHIPS ON — the port's old bit-8 fairy transform was
  itself the deviation; bit 8 now = cucco (the fairy FORM is GM-unreachable
  dead code, kept for the RESCUE flight only). Shipped: moveset (caps
  24/38/12/19, crouch-dash, glide terminal-3 decay-1, CS rows 2/3, knockback
  26/12, sword HB 7 + up-thrust 11), skill gates (thrusts/beam/fire), the
  15-sprite compositor + 1px eye + disguise flip-book + damage pose +
  rotation, CuccoSpell2 (Mido ver-1 wizard despawn / `_EastA_71` ver-2
  upgrade grant bits 31 / toggle costs 3-2 port scale / room persistence /
  saves `cucco_skills`+`cucco2`, `_Active` volatile / pref
  `_Cucco_Spell02_Preference`). Soak flags `--cucco` / `--mask`; cc_ pins in
  probe_player. Recorded OUT (GM-dead): the rage/fury swarm
  (`mod_PC_CUCCO_3 = 0` ships + `dg_Cucco_rage` has NO draw path — a cut
  feature), `mod_PC_CUCCO_2` damage bonus (=0). Recorded [P] deviations:
  PI_CUCCO1/dg_PI_SEQ/PI_DISGUISE_CUCCO palette slots ride the PC channel
  material — ~~the #179 palette [P] extended~~ **CLOSED R6 smalls
  (2026-07-16, task #187, SMALLS_R6_PLAN P3)**: the cucco/disguise-cucco
  draws now ride the authored PAL_CUC rows (palettes.json "pc_cucco";
  tier = PI_CUCCO1 + ring + shield, disguise flip-book = PAL_CUC5) — the
  HUMAN PC stays on the true-color skin system (#179, deliberate); no
  cucco sounds exist in GM (verified — nothing to port); micro-defers:
  ~~held-item X mirror~~ **R6: the 1px cucco raise shipped; the X
  facing-mirror is moot under the port's centered-overhead item draw**,
  MiniGameA water seat −8 (PARKS with the unported minigame system — GM
  also STRIPS the cucco/fairy form at minigame start,
  MiniGameA_update:5-16), the non-hold-item mid-room disguise drop
  (GameObject_create:71-78 — ~~unreachable while disguised in practice~~ **WRONG, and
  repaired 2026-12-24 (C008)**: the P-bags of `_TownA_63/65/6A/6E` do it),
  ~~the OPTIONS DEV-TOOLS "FASTER MOVEMENT" row stays dim~~ **WIRED R6
  (SMALLS_R6_PLAN P1)**: the row arms DevFlags.dash 0↔1
  (DevTools_update:264) and holding the RIGHT TRIGGER while grounded with
  DEV TOOLS STATE on promotes it to the dash tier 2
  (Input_GameTesting.gml:8-14, GP_Other6 = gp_shoulderrb). It counts for Link and the fairy as well as for the
  cucco (PC_update_1a.gml:18, :78, :103); the row's text said "cucco only" until 2026-12-25. No key does it, as in GM.
- [x] ~~**Quest-ITEM acquisition flows**~~ **Bagu-note downstream SHIPPED (2026-07-10,
  QUEST_PLUMBING Wave B / QP5).** RESEARCH_QUEST_ITEMS.md verdict: the 5 pickups
  (io flower/trophy/mirror/child/note) already WORK as ordinary hold-item pickups; the
  one real gap was the note's downstream consumer — the Riverman (NPC_9 v2) note branch
  arms `_Bridge_Qualified` (`update_Dialogue_1a.gml:177`) and the `Cutscene_SariaBridge`
  tile-laying build. Ported: `cutscene_saria_bridge.gd` (river-gap scan + both-ends
  build, 1 col/8f, PC-lock, `_BridgeCrumble`; TownA_004 gap cols 56..87, walkway row 25,
  planks TSRC $A0 solid-2 / rails $B0 solid-0 per `cutscene_build_bridge_1.gml:113-114`),
  spawned+driven from an NPC in the bridge room (`npc.gd._tick_bridge_cutscene`), persisted
  via the `_Bridge_Qualified` quests flag + re-applied on scene rebuild. **DEFERRED sub-part:**
  scene-reachability of the four West/Maze item rooms + whether the port's overworld actually
  gates the Saria route on the bridge is an in-game walk (no source answer) — restore = a
  connectivity playtest pass. The ver-2 "returned TROPHY" display is vestigial (do not port).
- [x] ~~**Nabooru fountain quest + New Kasuto container count** — the two
  quest_is_complete branches that aren't item bits (f.dm_quests flag / container
  count vs CONT_MAX); locked-closed until ported.~~ **SHIPPED**: New Kasuto container
  count = QP3 Wave A (npc.gd `_NewKasuto_Container` derived-equivalent compare, 2026-07-10).
  **SUPERSEDED 2026-12-24 (bug sweep C002): the shipped game asks for no containers.**
  `quest_is_complete.gml:49-57` goes by `g.mod_QuestNewKasuto`, and
  `init_mod_control_props.gml:84-85` writes 0 and then 1 = `return 1`. The house is always open.
  Nabooru fountain = QP2 Wave C (`cutscene_waterfall.gd`, 2026-07-10): clear all
  Tyells/vulnerable enemies in `_EastA_59` (tile EastA_022) → `set_quest`
  `_Nabooru_Quest_Complete` + block-drop/aquifer ceremony; persisted + re-applied on
  rebuild (init_2). **Gate wiring VERIFIED SHIPPED (QP4; re-verified residue R2 2026-07-10)**:
  npc.gd `_quest_complete()` has the `_Nabooru_Spell` case (→ `SaveGame.has_quest(
  "_Nabooru_Quest_Complete")`); the wise-house door `_TownA_D00` opens with the flag. **Deferred sub-parts of the cutscene (restore when the port
  grows the machinery):** (1) the in-cave **LockedDoor** (LoDoA, update:225 / init_2:34) is
  not spawned — restore once the room's gated-passage semantics are verified (LockedDoor
  class + ground-snap exist; needs the exit/gap it guards confirmed); (2) the **row-by-row
  waterfall grow-in DRAW** (Cutscene_CreateWaterfall_draw) — restore if the waterfall
  layer BG0403 is made hideable (SceneLoader honoring `VISIBLE_00`) so `tile_layer_show`
  has an effect; today BG0403 is always drawn so the reveal is a no-op; (3) the aquifer
  raise is a visual FG0203 node shift (not a tile-data shift); the LIQUID hazard grid is
  unchanged (cosmetic-only, matches GM visual intent).
- [x] **Special-town townsfolk gossip keys** `02_04_`–`02_07_` — SHIPPED R2 P3
  (town identity rides the music rooms map; `spawn_townsperson` applies the +4
  offset for Nabooru/Darunia/New+Old Kasuto).
- [x] ~~**NPC_C spell-sequence secret mechanic**~~ **SHIPPED Phase 5a (session 27)**:
  `player.gd` (`spell_history` runtime log + `record_spell_cast`, cast_spell.gml:12),
  `save_game.gd` (`generate_spell_sequences` — GM seeds 32/64/64 + group tables
  {1,2,16}/{4,8}/{32,64}, count=4; persisted `spell_sequences`/`spell_seq_done`),
  `npc.gd` NPC_C SEQ→CMPL1→CMPL2→CMPL3→DONE FSM (`spell_sequence_is_complete`
  tail-compare above the spawn baseline). ver1 WestA_036 (0C_00_) / ver2 EastA_075
  (0C_01_) break the 2×2 plug on completion + latch `_Complete`; ver3 EastA_087
  (0C_02_) pokes the co-located Kakusu011 (`poke_seq_reveal`, NPC_C_update:74-83).
  `extract_dialogue.py` now captures the 0C_0X_ tablet keys. **REMAINING (own items
  below):** the cast-recording call site is `main.gd:_cast_spell` (a forbidden file
  for the Phase-5 agent) — see "NPC_C cast hook"; and the tablet shows the authored
  Hylian placeholder, not the runtime-readable generated clue — see "Spell-tablet text".
- [x] ~~**NPC_C cast hook (main.gd)** — the spell-cast history (`Player.record_spell_cast`)
  is wired and probe-verified, but the single call site is `main.gd:_cast_spell()`
  (after the MP spend, before `spell_ready = 0`), which the Phase-5 agent could not
  edit. Add `Player.record_spell_cast(spell_ready)` there to make the tablets
  completable via real casting. Until then the FSM/compare/handshake all work but
  no cast is ever recorded in-game.~~ **VERIFIED SHIPPED session 27 (hygiene pass
  2026-07-10)**: the call is present — `main.gd:247` runs
  `Player.record_spell_cast(spell_ready)  # g.dl_spell_history (cast_spell.gml:12)`
  inside `_cast_spell()`. Tablets are now completable via real casting.
- [x] ~~**Spell-tablet text is the authored Hylian placeholder** — dialogue.json's
  0C_0X_ pages carry the extracted fallback `_THUNDER<_THUNDER<_THUNDER<_THUNDER`
  (GM's `_str` seed, init_data_dialogue:1231-1234). GM overwrites this at runtime
  with the generated readable clue.~~ **SHIPPED residue R2 (2026-07-10)**: real
  `spr_Font_Hyrulian` 53-glyph rendering (assets/ui/font_hy) + runtime Hylian
  lorem page A (g_Create.gml:866-921 word list) + the BOOK translate beat
  (end-of-dialogue press → chord + $20 hold → re-type as the generated
  spell-name clue, update_Dialogue.gml ZALiA-src :694-702) in dialogue_box.gd/
  npc.gd; plan = notes/residue/RESIDUE_R2_TOWNS_PLAN.md §2. NOTE: a generated
  sequence can contain bit 64 = ENIGMA — completable since ENIGMA shipped
  (2026-07-10, see the spells entry §Combat).
- [x] ~~**Enemies stay frozen while a dialogue box is open**~~ **SHIPPED (L3
  patch, leader-applied 2026-07-11 under the GM-fidelity ruling)**:
  `_tick_side_scroll`'s `DialogueBox.is_open` branch now ticks every live
  `"enemies"` member (not NPCs only), matching GM's `g_Step.gml:76-92` —
  `g_Step_A2()`/`update_GameObjectMgr` run under the DIALOGUE1/2/3 gui states;
  only the PC is frozen (`pc_lock=PC_LOCK_ALL`). GM-true consequence: enemies
  can strike Link mid-box (incl. a gag-spawned Ache/Bot). Suite-gated same day.
- [x] ~~**NPC_0 church-door quest gate** (`MidoChurchDoor_DialogueDatakey` +
  `_MidoChurch_Open` → despawn, NPC_init2:6-9) — needs the quest-flag read;
  the mirror-bit (131072) and ver3 one-shot gates ARE shipped (R2 P1).~~
  **VERIFIED SHIPPED Wave A session 27 (hygiene pass 2026-07-10)**: `main.gd`
  `mido_church_door_despawned()` (:1831) gates on `SaveGame.has_quest(
  "_MidoChurch_Open")` (:1833) and drops the church talker in `_populate_spawns`
  (:2825). NOTE the quest-flag read is done via authored spawn IDENTITY (room
  `_TownA_A`, obj NPC_0, ver1, x480) rather than the `MidoChurchDoor_DialogueDatakey`
  string — because the extractor dropped the runtime `g.dm_rm` dialogue key
  (spawn row `extras:[null]`). Functionally equivalent; see the Quest-open
  runtime-exits entry §Towns/NPCs which cites the same despawn.
- [x] ~~**Stateful `dialogue_ver` selection**~~ **SHIPPED (2026-07-10, QUEST_PLUMBING
  Wave B / QP4).** `npc.gd _pick_ver()` ports the `update_Dialogue_1a.gml` ladder
  (default "A", `update_Dialogue.gml:182`; final key = datakey+ver, `:188`): NPC_5
  quest givers → B on `_quest_complete()` (incl. `_Nabooru_Spell` → the Wave-C
  `_Nabooru_Quest_Complete` flag), NPC_8 → B on ITM_FRY1 (256), NPC_9 v2 Riverman → B
  on ITM_NOTE (65536, also arms `_Bridge_Qualified`), v4/v5 → B at `talked_to_count>=4`,
  vF → B/C at ≥4/≥7 (+`_Scroblin_Open_Path`), v6 → B on `_ErrorFriend` (written by v7),
  vA/vB/vC BOOK chain via `_Malo_State`/`_Talo_State`. Wizard-D/master-B picks unchanged.
  `talked_to_count` = per-instance (GM `NPC_activate_dialogue.gml:23`), not persisted.
  **DEFERRED sub-parts (restore when the machinery grows):** (1) NPC_9 v8 Scroblin (reads
  `Scroblin_DATAKEY1`, ~~writer is a separate unported minigame) → stays A~~ **WRONG,
  and repaired 2026-12-24 (C027)**: the writer is the Bulblin NPC_9 v15; closing the
  Scroblin's page opens `_TownB_4100`, `update_Dialogue.gml:642-668`); (2) ~~Talo (vC)
  page C needs the BOOK item hand-off~~ **SHIPPED residue R2 (2026-07-10)**: the
  NPC_catch_item/NPC_update_3 give chain is ported (Bagu note / Talo BOOK / fairy
  heart — items absorbed at spawn, popped at the PC on box close carrying the
  original consumed-key; `_Talo_State` 1/2 derived per entry from item-consumedness,
  GM's own model) — page C is live;
  (3) NPC_0/NPC_C Hylian-font translate flip (a font mechanic, not quest state).
- [x] ~~**NPC_2 "friendly turns into an Ache/Bot after talking"** gag (Saria/Darunia/
  Halloween, `update_Dialogue:695-742`) — cosmetic, not modelled.~~ **SHIPPED residue
  R2 (2026-07-10)** — npc.gd `_npc2_gag` (update_Dialogue SUB_STATE_CLOS1 extracted
  :690-745): town ∈ {_Saria,_Darunia}, `dl_RandomOG[2] < 103`, Bot on even RandomOG[3]
  else Ache, cap 6, blue (PI_MOB_BLU), one-hit; Ache `behavior 3, IDLE_Y=((yt>>8)<<8)+64`,
  Bot `vspd=229/hspd=(16*facing)&255`; private RNG so probe randi() streams are untouched.
  **DEFERRED within:** the Oct-31 Halloween arm (all towns, 35% Bot, NON-hostile cosplay,
  g_Create.gml:55) — needs an `is_hostile` no-contact-damage lever on GameObj first
  (shipping it hostile would be worse than absent).
- [x] ~~**GM LIMIT counts ALL live NPCs** vs the port's `townsfolk` group — minor
  over-spawn in NPC-dense towns; faithful fix counts every live town NPC vs 8.~~
  **SHIPPED residue R2 (2026-07-10)**: `NPC.make` adds every NPC to the "townsfolk"
  census group (GM `with(NPC)` = NPC_0..NPC_D vs LIMIT 8, Spawner_NPC_update:12-19 /
  init2:5); spawner.gd's existing count untouched. r2_ pin in probe_enemy_ai.
- [x] **Authored NPC spawn palettes** — **SHIPPED as LEFTOVERS §L4.1 (2026-07-11,
  Fable)**. GameObject_create.gml:39/128/136 order PROVEN: create_3a:11-15 spawn
  `_PI` beats the :16-19 data_go_prop2 default (early `exit`); init2 writes win
  over both (NPC_6 PUR, Zelda BGR3). npc.gd: the CHAR_PAL letter-guess + hash
  fallback RETIRED (zero GML support — NPC_get_init_sprite reads only
  `_Sprite_Datakey`) for OBJ_PAL_DEFAULT (GameObjectData_Create:677-766 verbatim)
  + apply_gm_palette ladder; main.gd threads `s.pal`; sign rows (NPC_0 v2) draw
  through the authored BGR2/3/4 room material (NPC_draw:28-42; zelda.gd
  precedent; scene_loader bgr2 meta added). 121/134 rows change vs the old guess
  (26 signs de-mob-redded, 9 wizards PUR→ORG, 7 save-ladies RED→BLU, Tony master
  ORG→PUR, ~40 robe fixes — full table in the L4 report). +10 l4_ pins
  (probe_palace). Residual SHIPPED (COSMETIC_RESIDUE §C1.1, 2026-07-11): the 3 authored
  PAL_NPC_* shade swaps render exact — palette.gd npc_variant_material() builds
  from the GML colors (p_init.gml:778/780/785; C_* ints byte-order R=lo,
  VERIFIED vs mob sets); npc.gd apply_gm_palette threads NPC_6→PUR4
  (NPC_init2:218), Bill NPC_9 v10 DK090A→BLU1 (East_A:569), Barb NPC_1 v1
  DK010C→PUR1 (West_A:722) — extractor null-extra sites keyed by GML identity.
  +10 c1_ pins; 3 l4_ pins refined class→shade. Simplification: GM's
  change_pal is a room-wide slot overwrite; port models the per-NPC observable
  (no co-palidx entity in those 3 rooms).
- [x] **EastA_022 Tyell disguise-brick tint** — **SHIPPED as LEFTOVERS §L4.2
  (2026-07-11, Fable)**. Mechanic ANSWERED: the disguise TILE inherits its LAYER
  palette (tile_change_1a:44-52 carries none; DEPTH_BG default 128 Tyell_init1:3,
  `_Data01` override Tyell_init2:10-27 — EastA_022 authors `_Data01144` =
  "BG0202" = BGR2); the enemy draw uses the object palidx (Tyell_draw:21) = the
  authored `_PI`. Both AGREE in all 40 rows → EnemyTyell keys both off the
  authored pal (make(ver,pal) + resolve_pal_material; non-bgr1 disguise art on a
  per-palette sibling layer; break/launch semantics kept). DEFAULT_PAL = BGR3
  (PIg, GameObjectData:1312-1313). Live-proven: 14/14 EastA_022 relocations, 0
  in PalcG_031. +7 ty_ pins (probe_enemy_ai, appended LAST — make() rolls the
  shared randi() stream). Residual CLOSED (COSMETIC_RESIDUE §C2.1, 2026-07-11):
  smash_block threads the brick's L_TYELL_<pal> material into spawn_anim → the
  ANIM-160 crumble plays at the brick's own palette on a per-material anim layer
  (hide_val=1, mirroring the frames' authored HIDDEN=1, tile_data_init:425); GM
  mechanism = break_block depth col 6 + tile_anim_change_frame:20-23,39.
  Null-material (bgr1 runtime) path unchanged. ALSO RESOLVED (§C2.2): the
  disguise HIDDEN=1 bit is modeled (always-relocate to L_TYELL_<pal> w/
  hide_val=1 + TileWorld.register_hidden_layer — all 3 Tyell rooms are
  dark-class, so bricks are invisible unlit); depth-as-layer-choice PROVEN
  exact (p_init:685-704: depth 128→BGR1 / 144→BGR2 == authored _PI on all 43
  shipped rows; EnemyTyell.depth_to_bgr pinned).
- [x] ~~**TownA_075 townsperson should wear the forced Moblin sprite 415**~~
  **SHIPPED (COSMETIC_RESIDUE §C1.2, 2026-07-11)**: `_MOBLN` = NPC_9 v3
  (NPC_init2:24-25,:53-55) → sprite 415 spr_NPC_Moblin_1a_1 (16×32, placement
  origin → draw (0,0)); frame shipped to assets/enemies + npc.gd make() branch.
  One quest-1 spawn (East_A:1754, room _EastA_6B / tile TownA_075). Palette was
  already correct. c1_ pinned.
- [x] ~~**TownA NPCs use the NPC palette set, not the mob set**~~ **SHIPPED
  session 30 (2026-07-12)**: palettes.json gains `mob_town` = PAL_NPC_SET1
  (extract_palettes.py, diff-gated: only the new key) — ORG unchanged
  (PAL_MOB_ORG1), RED/BLU/PUR get the flesh C_RED1 W-slot (#FCBCB0), BLU =
  full violet C_VLT3 #2038EC (p_Room_Start.gml:135-137 + p_init.gml:776-786);
  `GameObj.apply_mob_palette` routes `area_prefix == "TownA"` (non-dungeon)
  to it — EVERY town mob-palette consumer switches (NPCs AND town-spawned
  mobs like the NPC_2 gag's Ache/Bot, GM-consistent). The C1 authored shade
  variants (PUR4/BLU1/PUR1 masters) keep their own npc_variant_material
  path. 5 npc_ pins (colors + the _t/_f material-key routing); TownA soak.
  EYEBALL: town folk should read flesh-toned, the blue townsfolk VIOLET.
- [x] ~~**TownB dark-world street rooms missing from extraction** (`_TownB_00/10/20`) — the TownB_096 spell wizard is unreachable in normal play. Second-quest town extraction issue.~~ **SHIPPED task #183 (2026-07-16) — and the note was doubly wrong**: the missing rooms are `_TownB_00/01/02` (the "10/20" digits were exit suffixes), and TownB is **quest-1 reachable** (OW cell 193,213 = OWRC 54721, no quest gate; the port's ow_world.json always had it). Root cause = the only 3 rooms in the game authored `"_Tile" + area + "00N"` (bare tracked var, Town_B.gml:31/74/113) fell through extract_spawns.py's tile-regex ladder (+ the same miss in extract_music.py). Fixed via `syms["area"]` mirroring + the `+ "NNN"` suffix capture; regen diff-gated (additions only: 3 rooms/tiles, 1 OW cell reconciled `_TownB_0`→`_TownB_00`, 10 BULBLIN area names). The TownB_096 wizard teaches **SUMMON (256)** — the port's "next-in-order" SUMMON deviation is retired; the Zant wizard is now the authentic teacher. tb_ pins in probe_ui.
- [x] ~~**NPC sprite exact-mapping re-verification**: NPC char sprites (Zoey/Jill/… ids 385-402) were matched best-effort BEFORE sprites_order.txt existed — the id→name table can now resolve them exactly. Re-verify the "lady in red" etc.~~ **SHIPPED residue R2 (2026-07-10)**: letters A-J verified EXACT vs `NPC_data_init.gml` (no changes needed). Three real quest-1 fixes: Cole = `spr_Riverman_FDS` (was the fat-man "C"), Ache = `spr_Ache1/2`, Bot = `spr_Bot_Norm/Squish` (were hash-fallback letters); 16x16 art draws at +8y via the spr_Placement_16x32 origin math (GameObjectData_Create:724), pal PUR per the authored `_PIPUR` rows. Zant (spr_Fairy_Monster) = TownB-only, left as fallback. NPC_9 v5's `is_idle` write = dead on NPCs (consumed only by Bot_udp) — not ported.
- [x] ~~Movement lock during dialogue is a full freeze; GM `pc_lock` is per-axis.~~ **CLOSED BY RESEARCH residue R2 (2026-07-10)**: dialogue sets `g.pc_lock = PC_LOCK_ALL` (`NPC_activate_dialogue.gml:7`) — full-axis, so the port's PC freeze is behavior-equal. The world-keeps-ticking half = the "Enemies stay frozen" entry above.

## Player
- [x] ~~**Down/up-thrust masters not ported** — `Player.skills := 3` grants both techs from the start (player.gd:112 placeholder). GM: town master NPCs teach them (DownStab/UpStab houses). Restore = port the master NPCs + start `skills = 0`. (User-noticed 2026-07-05: "Link starts with all moves learned".)~~ **VERIFIED SHIPPED session 23 (hygiene pass 2026-07-10)**: `player.gd:116` now `static var skills := 0` (default 0, techs gated on `skills & 1`/`& 2` in the down/up-thrust code :598-601); `npc.gd` `is_master` set for NPC_6 (:190) teaches downthrust (bit 1, ver1) / upthrust (bit 2, ver2) via `Player.skills |= sbit` (:850-861, update_Dialogue_1a:44-62).
- [x] ~~**GM death presentation chain** (death anim/jingle → DeathScreen → CONTINUE/SAVE → NextLife): session 18 lands the functional half only — death now reloads the scene fresh (as GM re-entry does) + lives−1. The screens = UI Phase I; the boss-room death music/sequence exactness = boss Phase 6.~~ **VERIFIED SHIPPED session 23 + W4 title lane (hygiene pass 2026-07-10)**: `ui/death_screen.gd` ports the full `rmB_Death→NextLife→GameOver→ContinueSave` chain (Phase enum, CS_LABELS `["CONTINUE","SAVE & QUIT","QUIT ONLY"]`, NextLifeScreen/ContinueSaveScreen Create/Step/Draw); the boss-room death exactness = boss Phase 6, SHIPPED (see the Boss Phase 6 entry §Palace objects). See also the W4 title lane close-out (§Player systems: `main.goto_title` / `MenuDirector.continue_room`).
- [x] ~~**PBag counter absent** — the pause ITEM tab shows `*0` for P-Bags (GM counts collected PBags via `f`); add the stat when the ITEM tab needs it exact.~~ **CLOSED (2026-07-10, W2 polish-A) — PREMISE WRONG, nothing to build**: GM's pause ITEM tab has NO P-Bag counter. Its three icon counters are lives / keys / kakusu (`PauseMenu_Create.gml:210-237` builds exactly SPR_ICON_PC1/SPR_ICON_KEY/SPR_ICON_KSU; `PauseMenu_update.gml:56-69` refreshes lives, `f.kakusu_count`, `get_key_count`) — which the port's `ui/pause_menu.gd` already mirrors exactly. `f.dm_PBags` is persistence/rando bookkeeping only (`data_spawn.gml:181-191` boot census, `Item_update_1.gml:294` `_Acquired`, `item_acquired.gml:54-56` respawn suppressor; the only display readers are FileSelect RANDO surfaces — out of scope by the 2026-07-04 decision). The port's `SaveGame.mark_consumed` is the `_Acquired` equivalent. Full derivation: `notes/unported_mechanics/RESEARCH_POLISH_BUNDLE.md` §9.

## Systems
- [x] ~~**Dark-room lighting Phase 2**~~ **VERIFIED SHIPPED Batches 1+4 + W4 (2026-07-10)**: light-gated tiles = Batch 4 (`scene_loader.gd` HIDDEN_xx layer meta incl. the GM str_hex nibble-fold quirk + `tile_world.gd apply_hidden_tiles/tile_visibility` verbatim; census 127 rooms/all masks 01; MazIs_159's authored typo never-hides — GM-equal, probe-pinned); torch fire-crackle call site = Batch 1 (torch.gd); `torch_lighting_method` Options toggle = W4 title lane. ~~Remaining §6.10 note (LockedDoor halves-splitting open anim simplified to the rise)~~ **CLOSED R6 smalls (2026-07-16): locked_door.gd draws the GM 3-piece model — the end-halves converge into the middle over the 18-frame ceremony (LockedDoor_draw:5-7 + _udp:15-19 openYOff), ver-2 buttons hide at counter ≥ 2.** Plan doc = notes/LIGHTING_DARK_ROOMS_PLAN.md.
- [x] ~~**Quest 2** (second quest) — EXPLICITLY OUT OF SCOPE per user decision 2026-07-04~~ **UNPARKED by user ruling 2026-07-17 ("Weekend is here… quest 2 / randomizer development") and SHIPPED in task #198 (session 36b, notes/QUEST2_PLAN.md Q0-Q6)**: both GM entry paths (the "ZELDA" REGISTER name, FileSelect_register_file.gml:25-28, and the credits-Pause New Game+ rollover, GameEnd_1B:442-476 — carries skills/spells/levels/cucco, resets the rest), the 7 alternate tile files (data/quest2_files.json + SceneLoader.quest_tile_file), spawn-gate threading (spawn_quest_ok reads SaveGame.quest_num), the 7 boss quest-branches (Horsehead Mace1 throw + re-stats, Helmethead SpDrA/96hp/atk-6, Rebonack Flame2 lance + 28hp, Carock/Gooma/Barba re-stats, ShadowLonk `_ShadowBoss02` music), awake ver-2 Zelda + the 0Z_01_ auto-greet, `_WakeZelda2` themes, per-quest Defeated/Fought datakeys, and the `--quest2` soak flag. **Quest-2 residue rows (each with its restore condition) are in the "Quest-2 residue (#198)" section below.** (2026-07-16: cucco + TownB had already been unparked/shipped in #183 — quest-1 content.)
- [x] ~~**Randomizer** (`Rando_*` + FileSelect/Options rando pages + reachability solver) — UNPARKED 2026-07-17; milestones 1+2 SHIPPED (#200/#201: R1-R3), milestone 3 SHIPPED code-side (#203: R4+R6, bridge digest pending), and the R5 structural campaign is IN PROGRESS as task #207.~~ **UMBRELLA CLOSED session 40h (2026-07-18): #207 COMPLETE — S3 tilesets (40c), S4 dungeon locations+boss (40d), S5 towns (40e), S6a OW biomes (40f), S6b scenes (40h: generator + the g_Room_Start_1c host+src MERGE + item relocation + landing/dark/palette threads; plan = notes/R5_STRUCTURAL_PLAN.md S1 ship note). The CODE side of the whole randomizer is DONE. Remaining non-code riders: the #203 bridge digest (needs the godot-ai bridge connected) and ~~the STANDING USER DECISION — whether the two GM dev/cut toggles `_Randomize_Scene` / `_Randomize_Overworld_Biome` get FileSelect UI rows~~ **DECISION RESOLVED YES (user, 2026-07-19) and SHIPPED session 40n (task #224) as a RECORDED GM DEVIATION**: two port-authored toggle rows — SHUFFLE SCENES (DUNGEON page) + SHUFFLE OVERWORLD GRAPHICS (OTHER page) in file_select_rando.gd — expose the keys GM's UI never writes (GM's only reads = Rando_randomize_file:51-52; get_rando_settings omits them). Recorded sub-choice: the keys stay OUT of the 18-key `_RANDO_ON` census, matching GM's Step:95/register_file:12 lists — a scene/biome-only file shows RANDO OFF on the card but the shuffles still generate (register_file:142-147 runs unconditionally). The `--rando-scenes` dev flag remains as an alternate path. 5 rn_ #224 pins in probe_ui.**

## Randomizer R1 residue (#200, 2026-07-17) — RESOLVED session 38 except as noted

The R4a-R4e + R6a slice (task #203, session 38) landed the live stat
tables, the GM-exact settings store, the swap tail and the FileSelect
editor. Resolution ledger (kept for the record):

- [x] **Enemy-swap bottom-anchored resize** — SHIPPED session 38 (main
  populate resize via data/rando_enemies.json go_prop sizes + TektA -16,
  g_Room_Start_1a:95-108).
- [x] **Method-1 spawn-shuffle EXTRAS substitution** — SHIPPED session 38
  (paired-row adoption in main populate: all fields but x/y/slot).
- [x] **`_Spell_Cost` load-apply** — SHIPPED session 38; the Phase-H
  MP-units gate was RESOLVED by user ruling 2026-07-17 (ADOPT the GM
  grid): StatTables carries dg_spell_cost, casts read
  grid[bitNum][level_mag-1] (get_spell_cost:15), the apply +
  `_Rando_Cost_Max` clamps + the re-clamp block all live. THE FELT
  CHANGE: spell costs are now GM's MAG-level-scaled values.
- [x] **`_Enemy_HP` / `_Enemy_Damage` / `_XP` load-applies** — SHIPPED
  session 38 (StatTables live tables; the GM no-fallback quirks kept).
- [x] **Rando hint system** — SHIPPED session 38b (plan R6b ship
  record): rando_hints.json census (38 NPCs = the 38 qual-switch cases
  1:1) + prepare_hints/set_data_1a attach/generate_hints ZELDA tail +
  NPC '?' + the talk() override + SORRY fallback + the recorder with
  `_Found_Hint` sidecar persistence + the pause hold-F3/padX hints and
  hold-F4/padY keys panels + the key-sanity dungeon-routing fix.
  Sub-dialects recorded in the plan; new residue rows below.
- [x] **`_Overworld_TSRC_Randomized` + the dungeon-tileset sidecar** —
  ~~RandoData loads/stores both (file_load:82-100/:138-143) but no port
  consumer exists.~~ **CLOSED — both halves shipped.** The
  dungeon-tileset half SHIPPED #207 S3 (session 40c): generator
  (`RandoGen.randomize_dungeon_tilesets` — pool shuffle + both
  wall-style passes), the real sidecar write (last-quest-wins,
  GM-true), and the consumers (SceneLoader bank swap + per-cell
  wall-grid restyle; RandoData swap/marker/grid API). The
  `_Overworld_TSRC_Randomized` half SHIPPED #207 S6a (session 40f):
  generator (`randomize_overworld_biomes`), RandoData
  ow_tsrc_map/ow_tsrc_remap, and the two consumers (the OW tsrc draw
  layer + `_ow_biome` encounter typing) — 7 r5o_ pins + OW soak.
  Residue rows live in the S3/S6 sections below.
- [x] **Item-object metamorphosis at spawn** — SHIPPED session 38
  (populate item lane + RandoData.item_object_for + the overlay
  `<id>_Version` rows; acquired gate = the consumed-slot record).
- [x] **Apply gates are ROW-PRESENCE, not per-file settings** — SHIPPED
  session 38 (SaveGame.file_settings, GM-exact gates; the enemy-swap
  method keeps the generator's own overlay echo row as the hand-fixture
  fallback — recorded dialect).

## Randomizer R4/R6a residue (#203, session 38) — conscious gaps with restore conditions

- [x] **`_Randomize_Palette` generation/runtime (plan R4f)** — SHIPPED
  session 38b (plan R4f ship record: the census extractor, GM-HSV +
  get_random_palette2, dungeon/non-dungeon lanes, the scene_loader
  splice + wall shade pass, PC/cucco tunic tiers). New residues below.
- [x] ~~GM OPTIONS RandoOptions page~~ **SHIPPED Wave 6 (2026-12-24)**: the page, its states (`RandoData.state`), saving, and everything that reads them. The states are global as in GM, so they act on a normal file too.
  Original row: **GM OPTIONS "RandoOptions" page** — GM has an options page that
  post-hoc toggles RandoPalette_state 1 (dungeons only) / 2 (all
  scenes) as an app pref (OptionsMenu_RandoOptions_update.gml); the
  port derives state 2 from the file's `_Randomize_Palette` setting
  only. Restore: add the options page if a playtest wants dungeon-only.
- [x] ~~R6b/R4f micro-dialects~~ **SHIPPED Wave 6**: Old Kasuto's sign, the awake Zelda's bottle and hint, palettes by room. The SORRY town was already right; the -2 slot never shows in GM (p_Room_Start.gml:240-247).
  Original row: **R6b/R4f micro-dialects** (cosmetic, recorded): the SORRY
  fallback resolves the town via the music-theme map (house rooms read
  the generic line); the q2 AWAKE-Zelda TYPE_ZLDA2 page-"01" hint arm
  is not wired (her port greet is a one-shot auto-line — the q1 spawned
  hint NPC lane is the delivery path); shared-tile borrower rooms take
  the tile's surviving palette row (GM keys per room); the rando PC
  palette keeps the port's Y sword-highlight slot (GM writes a -2
  sentinel there).
- [x] **Dripper pool consumer — SHIPPED task #204 (session 40,
  notes/DRIPPER_PLAN.md)** — the full Spawner_Drop + Drop host mechanic:
  GM-true drip cadence (TIMING 64/256, the `_RAND & 14` hiccup, GOC
  gate), the "dripdrop" projectile (spr_Drop1, RED/BLU by `control` =
  `_RAND & 7`, gravity 1, atk 1, PSa4 shield), the ver-2 Flame1
  fire-drip + ver-3 50/50 mix, and the landing conversion
  (main.dripper_convert: BLUE + gob<32 + from_spawner<6 -> Bot_A ver 1,
  or the `_Dripper_Difficulty` pool_roll under
  `_Randomize_Enemy_Spawner`; ground up-scan, edge facing, the
  update_Drop:71-107 entry-velocity policy, Bot live-dl_HP[4] override).
  19 dp_ pins; soaks MazIs_077 (6 converts, the 6-cap holds) /
  EastA_135 ver-3 / PalcG_002 ver-2 / PalcA_016.
- [x] ~~**Drip-source 4-tile overdraw (cosmetic)** — GM Spawner_Drop draws~~ **SHIPPED session 40i (notes/COSMETIC_TAIL_PLAN.md C1)**: scripts/extract_drip_overdraw.py -> data/drip_overdraw.json (37/38 drip scenes carry the AUTHORED scene_enter_add_tiles:462-505 row; EastA_135 = the one fallback-lane room) + spawner.gd setup_drip_overdraw/_draw (the GM $E0E5F1F1/$E2E8 fallback + dungeon/_Type tileset pick, pal `_pal_idx` ?? MOB_RED, z 46, UN-swapped under the tileset rando per the S3 dead-read finding). 4 dp2_ pins. Original row: GM Spawner_Drop draws
  a 2x2 block of 8x8 tileset tiles over the room art at the spawner cell
  (Spawner_Drop_init2:1-123 `_ts_nums`/`_Drop_Spawner<room>_TSRC` +
  Spawner_Drop_draw, palidx from spawn `_pal_idx`); the port draws no
  spawner body — the authored room art carries the visual. Restore if a
  playtest shows a bare source cell in one of the 38 drip rooms.
  (S3 finding, session 40c: GM's overdraw does NOT follow the
  dungeon-tileset rando either — Spawner_Drop_init2:62 reads
  `_Rando_Tileset_` out of f.dm_rando where the sidecar rows never
  land, a GM dead read. If this row is ever restored, keep the
  overdraw un-swapped.)
- [x] ~~**`_ForceQuitPenalty` / `_Crystal_Required_Count` /
  `_Kakusu_Required_Count` consumers**~~ **SHIPPED session 40g (task #208;
  notes/OTHER_CONSUMERS_PLAN.md P1-P3)** — the LT+RT+SELECT (or ESC)
  QuitAppMenu ported whole (ui/quit_app_menu.gd: the confirm box, the
  title/file-select app-quit arm, the GATED banker's-rounded 75% xp
  penalty shared with the options FORCE GAMEOVER row); the GP crystal
  gate reads `_Crystal_Required_Count` w/ GM's `req != 0` escape + the
  update_2a full-open branch (crystal_barrier.gd); the Kakusu reward =
  the newly-PORTED WestA_49 Moai statue (scripts/moai_reward.gd,
  Cutscene_MoaiOpenMouth_1: turn-in ceremony, `_Turned_In_Count`
  persistence, mid-exit open at `_Kakusu_Required_Count` [default 12 —
  the FileSelect default was corrected 6 -> 12, a GM-parity defect]).
  Original row: — the OTHER-page rows edit + save
  these settings, but the port lacks their consumers: no LT+RT+SELECT
  force-quit warp exists, and the Great-Palace crystal gate + the Kakusu
  reward count read their authored constants.
- [x] ~~Start LIFE DOLLS dialect~~ **SHIPPED Wave 6**: the first N doll ids are acquired and leave the world; every run starts with 3 lives + dolls (g_Room_Start.gml:531-537).
  Original row: **Start LIFE DOLLS dialect** — the port adds the doll count to
  LIVES directly; GM marks the first N world doll item-ids `_Acquired`
  (register_file:123-137) so those dolls leave the world. Restore: key
  the port's doll spawns by id and mark them consumed at register.
- [x] ~~Rando editor layout dialect~~ **SHIPPED Wave 6**: `ui/rando_ui.gd`, `ui/rando_info.gd`, `ui/file_select_rando.gd` follow FileSelect_Draw_Rando.gml.
  Original row: **Rando editor layout dialect** — the port draws GM's pages as
  chrome-styled row lists (labels/values/descriptions verbatim); GM's
  Draw_Rando pixel layout (the START ITEMS icon strip, seed sprite art)
  is not cloned. Restore only if the user wants the pixel look after
  playing the editor.

## Randomizer R5 S3 residue (#207 dungeon tilesets, session 40c) — conscious gaps

- [x] ~~**Custom user-PNG dungeon tilesets**~~ SHIPPED 2026-12-24 with the mod files (last section): `TileDB.custom_dungeons`,
  `RandoGen.randomize_dungeon_tilesets`. The rows hold the file's name, where GM has the number the picture got at that start. Was: — GM scans a user folder of
  PNGs into `_User_Custom_Dungeon_Tileset_<i>_Asset` rows
  (g_Create:707-748) and the generator seeds the pool with them
  (Rando_randomize_dungeon_tilesets:24-46). A file-system MOD hook with
  no shipped content — not ported. Restore: if the user wants custom
  tileset modding.
- [ ] **`_Randomized_Tiles01` per-TSRC remap lane** — file_load:96-99
  loads a hand-editable sub-map into global.dm_randomized_tiles01, but
  its only consumer is HARD-DISABLED in GM
  (scene_enter_add_tiles:39 `_CAN_USE_RANDOMIZED_TILES = 0;`
  unconditionally) — dev/cut. The port owes nothing; recorded so the
  sidecar key isn't mistaken for a gap.
- [ ] **GM ds_grid_write grid dialect** — a hand-written sidecar
  carrying GM's `_WallStyle0N<file>` grids as ds_grid_write STRINGS is
  not parsed (RandoData.wall_style_grid returns {}); the port dialect
  is `{"w","h","sheets","cells"}`. Allowed by the port-local-seeds
  ruling (R0 #2); probe-pinned. Restore: a GM-string parser only if
  GM-sidecar compat is ever wanted.
- [x] ~~**Dungeon brick 72/168 checker adjust + ceiling-bottom list (PRE-EXISTING vanilla cosmetic gap, surfaced by the S3 census)**~~ **CLOSED BY RESEARCH session 40i (COSMETIC_TAIL_PLAN C2) — NOTHING OWED, twice over**: (1) the ceiling-bottom list's only consumer sits behind a literal `if (0 && ...)` (g_Room_Start:932) = GM dead code; (2) the checker mutation is a VISUAL NO-OP — leader PIL measurement over the dungeon-pool sheets shows every +2/+36 target tile is byte-identical to its base (two cells differ by 1 of 64 near-black px). GM's checker never visually existed in this game's art; the port's flat render is indistinguishable. Original row: —
  GM scene_enter_add_tiles:440-460 mutates specific brick TSRCs into a
  2x2 checker pattern per (clm,row) parity and records ceiling-bottom
  tiles, for ALL dungeon-pool tilesets; the port's tile builder never
  implemented it (vanilla palaces too — never flagged across 6 bridge
  digests, the authored files evidently carry the pattern). Restore if
  a playtest spots brick-pattern monotony, vanilla or swapped.

## Randomizer R5 S4 residue (#207 dungeon locations + boss, session 40d) — conscious gaps

- [x] ~~**Pause-map + explored-map overlay threads**~~ **SHIPPED session
  40g (task #209; OTHER_CONSUMERS_PLAN P4)** — all three menu-level reads
  threaded overlay-first: the map cursor `<rm>_OWRC` (pause_menu.gd
  _link_ow_cell, packed clm=v&255/row=v>>8&255), the map label
  `_Map_Area_Name` (_room_area_name), and the explored `_Scene_Name`
  re-key at the room-entry writer (main.explored_tile_for resolves the
  overlay ROOM name to its TILE — the tile-keyed store dialect held).
  Original row: — the generator
  writes the rows but three menu-level consumers aren't wired:
  `<rm>_Map_Area_Name` (PauseMenu_update:70 — a swapped boss arena's
  map title still shows its own area), `<rm>_OWRC` for the pause-map
  cursor (PauseMenu_udp:140), and the explored-map `_Scene_Name`
  re-key (update_explored_data:12 — the arena marks its OWN tile's
  page, not the host's). Completability unaffected (dungeon_num IS
  threaded — HUD keys/crystal/pause-branch follow the host). Restore:
  thread the three reads through MenuDirector/save when the pause map
  is next touched.
- [ ] **`<c_scene>_Palette` row (:795-804)** — write-only in GM (zero
  readers) and needs the authored scene-palette table; not generated.
  Restore only if GM-sidecar row-diff parity is ever wanted.
- [x] ~~Boss-exit OW landing dialect~~ **SHIPPED Wave 6**: the exit leads to the authored cell of the palace the arena stands in (Rando_generate.gml:1162-1177). Files generated earlier keep the old landing.
  Original row: **Boss-exit OW landing dialect** — GM's non-GP boss exits carry
  the derived `_OvrwA_<North-Palace+16>` sentinel (data_exit:96-104);
  the port's extraction baked them as goto "OW", so a spliced
  `<c>10_OWRC` row lands at the HOST palace's OW cell instead of the
  North-Castle-adjacent sentinel cell. Edge-case exit (the crystal
  ceremony is the real exit path); arguably saner. Recorded, not owed.
- [x] ~~**S4 bridge seed walk** — the travel/OW-entry/OW-return lanes are
  probe-pinned + print-instrumented (`RANDO ow-enter/exit/ow-return`)
  but the full walk (enter a shuffled hole -> the right palace ->
  leave -> the right OW cell -> reach a swapped arena) needs a
  bridge-connected session (the #201/#203 seed-walk pattern). Runs
  with the #203 digest.~~ **DONE session 40o (task #225) — and no
  bridge was needed**: the walk ran HEADLESS on seed 777 with the
  existing print instrumentation, every leg cross-checked against the
  sidecar rows read first. (1) ENTER: `--owcell=99,60 --walk=R` →
  `RANDO ow-enter 3C6401_Exit: _PalcA_0020 -> _PalcB_0010 (_PalcB_00)`
  + `ROOM_NOW _PalcB_00 scene=PalcB_000` — the hole at Parapa's
  authored cell (100,60) leads to the relocated Midoro Palace, exactly
  the sidecar's `3C6401_Exit` row. (2) RETURN: spawn at the entrance
  OW-door column (`--spawncell=124,20`, 8px cells) + walk right →
  `RANDO ow-return _PalcB_0010 -> cell [100, 60]` — matches
  `_PalcB_0010_OWRC = 15460` ($3C64). (3) SWAPPED ARENA: corridor
  `_PalcB_18` (scene PalcB_026) right exit → `RANDO exit _PalcB_1810
  -> _PalcF_1620` + `RANDO boss reskin _PalcF_16: banks ->
  ts_DungeonB01 (host _PalcB_14)` + `ROOM_NOW _PalcF_16
  scene=PalcF_033` — Palace B's boss door routes into Barba's arena
  reskinned to B's canonical tileset, exactly the
  `_Boss_Scene_Name_PalcB_14_Randomized -> _PalcF_16` row. The
  enemy-swap lane fired live in the corridor as a bonus (3 PRXM
  swaps). Zero SCRIPT ERRORs across all runs; the 777 sidecars were
  deleted after (real save files mtime-pristine). Gotchas recorded
  for the next walk: `--spawncell` is 8px cells; a palace's OW door
  is NOT reachable from the default `--play` spawn (a mid-room wall
  at ~x722 in PalcB_000 blocks the walk — spawn at the door column
  instead); scene file names ≠ room ids (use the room's `tile` field
  in spawns.json).

- [x] ~~**ShadowBoss_2 quest-2 reveal cinematic**~~ **SHIPPED session 39 (#205 S1)** — the full FILL_BOTTLE lane (grey hologram rise + blood column + 6-band fill + `_Bottle01_State`=1 + HOLD_ITEM2 bottle hold + release-in-room DONE; QUEST2_PLAN §RESIDUE S1, 8 q5_ pins in probe_palace). Original row: — GM's quest-2 ceremony replaces the triforce hold with a DARK-LINK-BODY reveal: the body rises at the arena centre (draw_pc_skin, Boss_x/Boss_y), a blood-column effect (init:23-30, C_RED3), and the **BOTTLE grant beat** (sub_state_HOLD_BOTTLE + `_Bottle01_State` = 1, update:154-160/:369/:455-470, draw:1-12). The port keeps the structural beats (walk target ARENA_X-16, mirrored TK, no `_GameClear` jingle, no q1 tri-overhead, no re-entry replay) so the quest-2 chain completes, but the reveal visuals and the bottle grant are NOT ported — **quest-2 players currently never receive the BOTTLE item** (its pause icon un-hides in quest 2 but stays unlit). Restore: port the alternate sub_state lane (good #202-digest or playtest trigger).
- [x] ~~**Barba Attack3 quest-2 bumps**~~ **SHIPPED session 39 (#205 S2)** — the base Attacks_VER-3 volley (tokens + ATTACK3 geysers via the new flame2v2 projectile kind) AND the quest-2 +3/+8 bumps landed together on the simplified FSM (QUEST2_PLAN §RESIDUE S2, 5 q5_ pins in probe_enemy_ai). Original row: — `Attack3_timer += 8` / `Attack3_tokens += 3` (Barba_update.gml:227/:247) ride the `Attacks_VER == 3` volley attack, which the port's simplified Barba (fire-breath-only) never modeled — **the base Attack3 volley is itself an unported quest-1 mechanic** (surfaced by the #198 Q0 pass; no prior DEFERRED row). Restore: port the Attacks_VER-3 volley, then add the quest bumps.
- [x] ~~**Gooma ver-2 custom palette**~~ **SHIPPED session 39 (#205 S3)** — boss_gooma.gd _v2_mat = the WHT1/RED3/BLK build_pal over the coding slots, re-apply-proof. Original row: — GM ver 2 (PalcG_029) rebuilds a WHT1/RED3/BLK build_pal over PI_MOB_RED (Gooma_init2.gml:44-48); the port draws both vers ORG. Stats are now per-ver/per-quest (144/192/576) — only the recolor is owed.
- [x] ~~**Quest-1 duration residue across the rollover**~~ **SHIPPED session 39 (#205 S6)** — quest2_rollover stashes the pre-reset clock as the dormant `quest_dur_q1` save key (persisted + hydrated; still no reader, GM-shape). Original row: — GM's file keeps `_Quest01_Duration` dormant beside `_Quest02_Duration` after the New Game+ (file keys survive; dm_quests is cleared). The port's single `quest_dur` resets to 0 on rollover — the q1 time is lost from the file. No GM READER ever shows it once quest_num == 2 (file_load reads only the current quest's key), so the difference is invisible; restore only if a stats surface ever wants it.
- [x] ~~**`_Target_Game_Order` quest-2 list**~~ **SHIPPED session 39b (task #206, notes/MINIGAME_PLAN.md)** — BOTH quests' writers + the whole MiniGameA gallery. KEY FINDING: MiniGameA is CUT/DEV content in ZALiA 1.7.12 (objects 268/216 have ZERO spawns/placements/creators; MiniGameB scripts are empty; the init embeds GM's own course dumper) — but the order WRITER is live GM save behavior, so the port ships SaveGame.target_game_order()/target_game_next_case() (8x10-id shuffle string + `_Reset` refill) AND the gallery runtime (minigame_a.gd: Moby sword course v1 / Bagin beam lob v2, 13 baked courses) behind the `--minigame[=2]` debug boot lane. 13 mg_ pins. Original row:
- [ ] **MiniGameA in-world entry point (USER DESIGN DECISION)** — GM authored NO door/NPC/room into the gallery and no prize; the port exposes it via `--minigame` only. Restore condition: the user picks a town/door/cost/prize design (that is NEW content, not a port). — the shuffled order string ([4,4,5,5,8,8,8,3,7,13] in quest 2 vs [2,6,9,9,10,11,11,4,5,8], FileSelect_Step.gml:131-159) stays parked WITH its only consumer, the unported MiniGameA shooting gallery (MiniGameA_init.gml:46-58 peels 2 hex chars per play). Recorded here so the list ships with the minigame.
  **SUPERSEDED 2026-12-20 (Wave 3 Q3, PORT_HANDOFF.md §4g):** this row and the
  "CUT/DEV content … ZERO creators" claim in the row above are wrong. GM DOES
  author the entry: NPC_B (obj 147, data_go_prop1 GameObjectData_Create.gml:746)
  spawns in `_TownA_90` (tile TownA_255, ver 1) and `_TownA_91` (TownA_252,
  ver 3) (spawns.json, extract of rm_data_init_Town_A), sets `MINIGAME_OBJ =
  268` with ver 1 / ver 2 (NPC_B_init.gml:53-54, :103-104) and creates it with
  `GameObject_create(MINIGAME_X - 8, yt, MINIGAME_OBJ, MINIGAME_VER)`
  (NPC_B_update.gml:85). Prizes are NPC_B's PRIZE_1/2/3 objects
  (NPC_B_init.gml:84-120). No user design decision is needed; the port work is
  the NPC_B dispatch (Wave 4 H2).
- [x] ~~**Zelda ver-2 manual re-talk**~~ **SHIPPED session 39 (#205 S5)** — ZeldaNPC v2 joined the attack-button talk dispatch (replays the 0Z_01_ page-02 greet) + the GM 64f re-face clock (Zelda_update.gml:1-32 runs her on NPC_update_1/2/3). Original row: — the port auto-greets ("TAKE THIS AND DEFEAT DARK LINK ONCE AGAIN", 0Z_01_ page 02) on each North-Castle entry, GM-verbatim (the `_Zelda_Dialogue_State_Quest02` latch has no item on the authored spawn so it never sets); walking up and pressing talk again does nothing (she is not on the NPC talk system). GM would replay the same line — cosmetic-only gap.
- [x] ~~Windowed screenshots don't work in this environment (no display; OpenGL compat fallback) — every visual claim needs the user's eyeball pass.~~ **SUPERSEDED session 40j (2026-07-19, notes/digest_40/DIGEST.md)**: a WINDOWED game launched from the assistant shell renders on the desktop and `--shot=` captures + Python scancode-key driving + window-rect screen grabs all work (18-shot digest ran this way; the godot-ai rich MCP was not even needed). Caveat kept: input driving is focus-fragile and headless runs still cannot capture — the user's eyeball pass remains the FEEL/audio gate.
- [x] ~~⚠ **DEFECT CANDIDATE (session-40j digest)**: a FileSelect-started slot-1 file booted into the QUEST-2 North-Castle state (awake ver-2 Zelda + the 0Z_01_ greet) while seed-777 rando sidecars sat on disk for the slot — uncreated file, name not "ZELDA", vanilla `--scene=WestA_000` lane correct (asleep). Repro + suspects in notes/digest_40/DIGEST.md. Run down via #155 or the next coding session.~~ **RESOLVED session 40k (#217 audit, notes/PORT_AUDIT_2.md §3): NOT A PORT DEFECT.** Static reads + an empirical headless repro (exact digest disk state → `quest_num=1`, ver-2 Zelda skipped) prove the load/start lanes GM-exact (GM Main_update:22-48 has no created gate either; GM file_load:22 defaults quest 1; no boot-path `_File_Start_Quest` reader exists). Mechanism: the digest's BLIND menu inputs registered slot 1 with in-editor state (the GM-real START QUEST row → quest 2, seed 777 kept), booted the greet legitimately, and a later lane's confirmed ELIMINATION-mode pass wiped the slot back to a stub. The digest suspects (scene_loader:55-61, spawn_quest_ok) are exonerated. One REAL gap found in the neighborhood → the "eliminate seed re-roll" row below.
- [x] ~~**Eliminate seed re-roll missing (#217 audit F1)**~~ **SHIPPED
  session 40l (task #218)** — the fix landed as the WHOLE GM
  `dm_RandoSeeds` lifecycle, not just the eliminate call: (a)
  FileSelect.open() now hydrates the session seed map every room entry
  (FileSelect_Create:257-275 / Room_Start:49-67 — created slots load
  their saved seeds via the new SaveGame.slot_seeds(), with the GM
  :58-61 chained-default quirk q2-defaults-to-q1's-value; UNCREATED
  slots get a FRESH random roll); (b) `_eliminate_update` re-rolls the
  freed slot (Eliminate_update:30-31, q2 = q1 ^ $FFFFFFFF); (c)
  `_register_file`'s editor reset now CARRIES rando.seeds across
  `FileSelectRando.new()` (GM destroys dm_RandoSeeds at Room_End only).
  Recorded dialect kept: seeds persist to the slot file at register time
  only (GM's uncreated-slot persistence is dead — overwritten by a
  fresh roll every Room_Start). 4 rn_ pins in probe_ui. Original row:
  the port's `_eliminate_update` blanked the slot but kept the stale
  seed (and, found while fixing, a fresh register had used seed 0 —
  the session map was never hydrated at all).
- [x] ~~**`_exit_open_live` latent priority order (#217 audit F2,
  record-only)**~~ **SHIPPED session 40l (task #219 — user opted INTO
  the reorder, 2026-07-19)** — the helper now runs the FULL
  Exit_construct:43-62 order: authored `_Open` → rando `_Open` override
  → the three quest latches force open on `!open` (a latched shortcut
  door beats a rando-closed row), then the runtime closed/opened_exits
  latches. `_check_exits`' duplicate inline copy of the resolution
  (main.gd:3144-3154) was routed through the helper (one dialect, three
  consumers: exit scan / fast-travel torch / door-draw). 4 eol_ pins in
  probe_ui. The latent condition was unreachable today
  (census-verified) — fixed at the source anyway per the user's F2 go.

## Randomizer R5 S5 residue (#207 town locations, session 40e) — conscious gaps

- [x] ~~`_Overworld_Town_Name` rows AUTHORED but unthreaded~~ **SHIPPED
  session 40g (task #209; OTHER_CONSUMERS_PLAN P5)** — the WHOLE
  `_Warp_Qualified` flute-warp lane ported (the pre-existing gap closed):
  town-entry credit writes (main.warp_credit_token w/ the overlay
  redirect), the OW warp-flute FSM in ow_player.gd (Attack+Magic-held
  gate over the 4 Randomize settings, destination cycling that skips
  unqualified towns, `_Warp_Flute` theme, durations 112/64/48,
  move-cancel, the :364 river-devil/three-eye suppression, black-screen
  relocate to the vanilla town cells + bait/encounter resets). Original
  row: their GM consumer is the `_Warp_Qualified<town>` flute-warp
  qualification (g_Room_Start:125-128) — that whole system was unported.
- [x] ~~Room-keyed `<rm>_OWRC` rows~~ **SHIPPED session 40g with the S4
  pause-map row above (task #209)** — same _link_ow_cell overlay-first
  read covers the town rows (travel already used the exit-keyed rows).
- [x] ~~Old Kasuto sign~~ **SHIPPED Wave 6**: the `_Old_KasutoB` switch (NPC_init2.gml:166-184). The f.dm_rando key itself is still authored nowhere in GM.
  Original row: `_Town_Sign_Dialogue_Datakey<town>` (NPC_init2:83): read from f.dm_rando
  but AUTHORED NOWHERE in GM. Only the
  Old-Kasuto sign -> `_Old_KasutoB` dialogue-swap branch (:84-87) is live —
  the port's sign dialogue does not implement that swap (cosmetic nicety).
- [x] ~~Fast-travel door PI recolor (g_Room_Start:821-849)~~ **SHIPPED session 40i (COSMETIC_TAIL_PLAN C3)** — the "recolor" is the marker TORCH's per-town palidx (g_Room_Start:823-857 creates the ver-3 TorchA with PI_BGR1-4 by town): main._FT_TORCH_MAT maps current_town -> the scene's bgr<N>_material (Rauru/Ruto/Nabooru/New_Kasuto BGR4, Saria BGR2, Darunia BGR1, rest BGR3), and the spawn gate now resolves `open` LIVE via the shared _exit_open_live helper (overlay `_Open` + latches, Exit_construct:43-44 order). 3 ft_ pins.
- [ ] `_Backside_Overworld_Exit` (Town_A:783): write-only in GM (zero readers) —
  not authored port-side.
- [x] ~~Door-draw `_Draw_Open_Exit` visuals: passability followed the rando `_Open` overlay but the door ART followed the static rows~~ **SHIPPED session 40i (COSMETIC_TAIL_PLAN C4)** — extract_spawns.py gained additive per-exit fields (`draw_open` 12 authored TownA/WestA sites, `door_id` 5 MazIs/PalcZ exits, `pal_idx` 5 TownB exits; diff-gated); the port now draws GM Exit_draw's open HOLE (C_BLK1 ww x 32 rect) for draw_open exits per LIVE-resolved open (_exit_open_live: overlay + latches) and the Doorway1/717 doorway sprites for door_id exits (census: the baked tile art leaves the 2-wide opening EMPTY — no double-draw). 4 do_ pins. Eyeball rider: the 5 MazIs doorways + a rando-closed town door.

## Randomizer R5 S6 notes (#207 dev-lane scenes + biomes, session 40f)

- [x] ~~S6a: the `can_rando_ow_tsrc` pref~~ **SHIPPED Wave 6** with the RANDO OPTIONS page.
  Original row: S6a BIOMES SHIPPED: GM's `can_rando_ow_tsrc` GLOBAL pref (+ its OptionsMenu
  RandoOptions toggle, option_is_avail:134, + the room-15 title-backdrop
  clear) ride the port's PARKED "RANDO OPTIONS" options page — the port gates
  by overlay-row presence instead (recorded deviation; revisit when that page
  unparks).
- [ ] Biome remap variant quirk (GM-exact, kept): only TIER-row TSRCs remap —
  member variants (FIELD 33/34, FORES 49-51, SWAMP 58/59, BEACH 66,
  DESER 213) keep the original biome's art, so swapped regions show a
  patchwork exactly like GM.
- [x] ~~`--overworld` debug boot OOBs in main._spawn_player (PRE-EXISTING)~~ **FIXED session 40i (COSMETIC_TAIL_PLAN C5)** — reproduced first (`Out of bounds get index`), then the boot gate skips the side-scroll spawn when the boot lands on the OW (`--overworld` or `--owcell` + `--play`; `--home` unaffected) + a belt-and-braces bounds guard in the ground-probe loop. Both lanes verified 0 SCRIPT ERROR (leader re-run).
- [x] ~~S6b SCENES: census SHIPPED (extract_scene_rando.py -> scene_rando.json);
  the generator + consumer threads are specced in the plan S1-CODE box and
  land next slice.~~ **CODE SHIPPED session 40h** (generator + scene_swap +
  `--rando-scenes` + the g_Room_Start_1c host+src spawn MERGE + item
  relocation + landing/dark/palette threads; plan S1-CODE-ADDENDUM + ship
  note; 24 r5s_ pins). The UI-exposure USER DECISION for BOTH dev toggles
  (`_Randomize_Scene` / `_Randomize_Overworld_Biome` — no GM FileSelect row
  exists) remains OPEN — carried by the closed :518 umbrella's note + the
  HANDOFF queue item 1.

## Challenge / Kakusu (Phase G, session 20)
Challenge_Secret01 SHIPPED (`challenge_secret.gd`). These stay markers, each 1
room, with the GML citation:
- [x] ~~**Challenge_SwitchB ver 4** (MazIs_156/167) — plate-controlled WATERFALL recede via `LIQUID_03` tile-layers. Port has no liquid-layer model; v1/v3 shipped.~~ **SHIPPED W4 challenges (2026-07-10)** in `challenge_switch.gd` as a ver-4 branch. The "liquid-layer model" premise was WRONG: GM itself deletes the whole LIQUID_03 tile layer at init (`Challenge_SwitchB_init.gml:210 tile_layer_delete`) and re-renders each fall as a parametric rect — two per room, XL 176/256, YT 280, 32×232 (cols 22-25/32-35 × rows 35-63, verified in both rooms' tile json). Port: hide the layer + rect records + tile-$F2 lip / tile-$F8 flip-stamped body textures under the layer's own material; recede = width −2 every `counter1&7==0` frame shrinking to center, then top edge sinks `1+(counter1&1)` px/f until height == EXACTLY 0 (`update:294-313`; a parity that skips 0 never deactivates — GM quirk, ported verbatim). NO persistence (GM comments out the dm_challenges write, `update:108` — one-shot per visit) and NO CHANGING2 action/sound (no ver-4 case); the ceremony parks in COMPLETE (`update:226-242`). LIQUID_03's hazard code 174 has no gameplay consumer (player drowns on 172 only) — no grid mutation. 20 ch24_ pins in probe_palace. ~~STILL DEFERRED (restore condition): the burnable-extinguish coupling~~ **COUPLING SHIPPED R7 (2026-07-17, R7_BURNABLES_PLAN B2/B4)**: the whole **BurnableMgr + FIRE-spell burnable system** landed (TileWorld burn grid/ignite/spread/burn-out + the BurnableFlames overlay + the scene_enter_add_tiles ingest incl. the p_Room_Start:277 palette splice — NOT a palace system: the 8 rooms are MazIs/TownA/WestA burnable BUSHES) and `challenge_switch.gd::_ver4_extinguish()` snuffs fires inside an active fall's current rect while cur_w > 8, EVERY frame (`Challenge_SwitchB_update.gml:184-220`), art-stays/no-relight verbatim. 23 bn_ pins in probe_palace. Honest scope note: what the falls GATE is burnables behind them, so the minimal ver-4 delivers the felt content (plates → falls drain) but no new traversal unlock. **NEEDS the leader's main.gd dispatch patch** (ver `in [1, 3]` → `[1, 3, 4]` + the ver-1 LockedDoor elif guard; see the W4-challenges report) — until then the row stays a SpawnMarker.
- [x] ~~**Challenge_BlockConfiguration ver 2** (PalcF_028) — 11x8 break-tile SHAPE-match built by the falling-block spawner; only the win-condition detector is deferred (tile-accretion-bound).~~ **SHIPPED W4 challenges (2026-07-10)**: NEW `challenge_blockconfig.gd` (obj 261 ver 2). The authored 11×8 "Shape of Bot" bitmap (`Challenge_BlockConfiguration_init.gml:23-31`, 50 set bits) is polled every frame against `TileWorld.break_tiles` at 2-cell pitch from anchor (70,44): bit-1 cells must hold break code 160/168, bit-0 must not (`update:12-28`, isVal semantics). Match → SaveGame challenge latch + Spawner_FallingBlock off+destroyed (`update:35-42`, mod_destroy_go_on_death=1) → CLEN cleanup (ONE block/frame on `counter1&3!=0` frames, view-top band down to yt+$10, $FF-frame cap — the shape itself survives and stays as the Bot mural) → SPWN: the `_ChainHang` BlckB's chain releases (`Chain_connected=false`, `update:131-134`) + _BlockBreak/_BridgeCrumble → END: _Secret + self-destroy. Init re-entry paths: Kakusu permanently defeated → the challenge self-destroys, unwinnable (`init:161-164`); already Complete → straight to SPWN, the reward re-applies per visit (`init:166-171`). `block_b.gd` gained the REAL GM fall (see the Kakusu009 note). 33 ch24_ pins in probe_palace. **NEEDS the leader's main.gd dispatch patch** (a new elif; the row currently falls to SpawnMarker — see the W4-challenges report).
- [x] **Challenge_PushableMatching1 ver 1** (EastA_138) — SHIPPED session 20 (`challenge_pushmatch.gd`). The "mangled" datakey was the extractor's `hex_str` missing GM's even-length padding; decoded it reproduces the GML default (cols 0E/15/29/30 @ row row0+26), and row0 derives from the spawn Y. No extractor change needed.
- [x] **Extractor loop-unrolling — SHIPPED session 21** (`notes/EXTRACTOR_LOOP_UNROLL_PLAN.md`): extract_spawns.py now replays `for`/`repeat`/`while` loops (indexed line walk + loop stack + brace depth, cap 64, unresolvable-cond→false+warn) and applies `+=` accumulation + `--`/`++` statements + 2-arg `hex_str(v,w)` + `max`/`min` + `&`/`div` operators. **+78 spawns** in exactly the 8 loop rooms (SmasherTrap01 rails 2→24 ×2, Bot columns 1→10/12, SpikeTrapD wall 1→6, TorchA row 1→4, Boon01 flocks 0→3 ×2) + **game-wide `+=` position/extras healing** (stacked-stale torches/Tyell/Myu spread to authored positions; 7 town street-door exits' `clm3 += 4` landing fixed; Eyenocc `_Sequence` + SmasherTrap `_Trigger_Position/_Delay/_Trap_Data` byte-exact — hand-verified vs GML). Census corrections: **Eyenocc only needed `+=`** (not loops); **Challenge_IntermittentPlatformSequence was already extracted** (literal `data_spawn_2a`). Suite 7/7 green. Consumers: Bot/Torch/Boon/SpikeTrapD live now; SmasherTrap01/Eyenocc rows land as markers until their object ports (below). The `hex_str` even-pad datakey bug did NOT ride along (still separate, high blast radius).
- [x] ~~**SmasherTrap01 object port** (MazIs_153/154 rails, obj 227) — data now correct (24 rows/room: `_Trigger_Position` + `_Delay` ramp 128+max(28,120−12i) + `_Trap_Data` 5×(x,y) waypoint packs). Needs `SmasherTrap01_init2/update` GML research; falls to SpawnMarker today.~~ **VERIFIED SHIPPED session 22d (hygiene pass 2026-07-10)**: `smasher_trap.gd` (class SmasherTrap, obj 227, SmasherTrap01_update/_update_ATTACK/init1-3) parses the `_Trap_Data` 10-field waypoint packs (init2:151-179) + `_Delay`/`_Trigger_*`, joins group "smashers", dispatched in `main.gd:3390`; ver-2 FGWALL wall-camo shipped too (see §RockGeru+data_Platform "Smasher ver-2"). **TAIL STILL OPEN**: PC-riding on the crusher head is skipped (smasher_trap.gd:21).
- [x] ~~**Eyenocc object port** (MazIs_142/157/218, obj 224) — `sequence` extra now real (`(row,clm)` hex pairs, `_`-terminated). Needs `Eyenocc_update` research; SpawnMarker today.~~ **VERIFIED SHIPPED (hygiene pass 2026-07-10)**: `eyenocc.gd` (class Eyenocc, obj 224, Eyenocc_update/init1-2/udp/draw) — solid eye advancing one full waypoint sequence per sword stab, writing/clearing its solid footprint (SPEED1 $20 = 2px/f); `_parse_sequences` decodes the `_Sequence` extra; dispatched `main.gd:3380`. Duplicate of the §Enemies "Eyenocc (1 spawn)" bullet. **TAIL STILL OPEN**: cross-save sequence persistence — progress is an in-session `static var _progress` only; eyenocc.gd:41-44 carries the "TODO GM parity: persist to the SaveGame quest map" (f.dm_quests[dk+STR_Sequence+STR_Num]).
- [x] ~~**`data_Platform` extractor handler** (NEW finding, session-21 census): 14 `data_Platform(257 PlatformRaft, …)` calls (East_A ×4, MazIs_A_2 ×10) have NO extractor handler → the rafts/platforms in those rooms are silently missing from spawns.json. Same evaluator-v2 family, different slice (unhandled creator call). Also re-opens the Phase-J "Platform* never-spawned" conclusion for PlatformRaft specifically.~~ **VERIFIED SHIPPED session 22d + Phase 2 session 27 (hygiene pass 2026-07-10)**: extract_spawns.py `data_Platform` handler landed the +14 rows (4 PlatformRaft + 10 PlatformA); `main.gd` dispatches both — `PlatformRaft` (:3401, `platform_raft.gd`) and `PlatformA` (:3412, `platform_a.gd`). See also the two ticked SHIPPED entries §RockGeru+data_Platform section (data_Platform+PlatformRaft; PlatformA obj 254 Phase 2).
- [x] ~~**SpikeTrapD `_SubState` phase offset** — the unrolled wall rows now carry alternating `_SubState2/1`; spike_trap_d.gd ignores them (prefix scan) so all six jab in sync. Wire SubState → initial phase for the authored wave pattern.~~ **SHIPPED W2 polish-A (2026-07-10)**: `spike_trap_d.gd make()` parses `_SubState` (2 = boot ATTACKING w/ `timer=Attack_duration`, 1 = boot COOLDOWN w/ `timer=Cooldown_duration`, 0 = IDLE — `SpikeTrapD_init2.gml:23-29,101-114`) **plus the authored `_Cooldown_Duration`/`_Attack_Duration` extras** (init2:31-45 — the MazIs walls author `_Attack_Duration60` = 96f; the port hardcoded 64, so even the period was wrong: 160f vs GM 192f). MazIs_162's 2/1/2/1/2/1 wave now runs 96f out of phase as authored. pol_ pins in probe_palace (boot phases, 96, tick-97 first move).
- [x] **Kakusu001** (DthMt_015) — **SHIPPED (Phase 2, 2026-07-09)** in `kakusu.gd`
  as Special.PLATFORM_PUZZLE: init `&2` scan pins 5 anchors from the room's one-way
  ledges (cols 16,24,32,40,48 / row22), CHLG_1A→1B step-in-order FSM, reveal launch
  hspd 224 / vspd 158 → normal hopping Kakusu, defeat feeds SaveGame.kakusu_count.
  The next ledge is drawn from the tilesets over the room's own (W5-ENEMY2).
- [x] **Kakusu011** (EastA_087) — **SHIPPED (Phase 5b, session 27)** in `kakusu.gd`
  as `Special.SEQ_REVEAL`: inert/hidden `SUB_STATE_SEQU` until the co-located ver-3
  NPC_C completes its spell sequence and calls `poke_seq_reveal()` (the port of
  `with(Kakusu){sub_state=CMPL1}`, NPC_C_update:74-83) — then it leaps out toward the
  PC (hspd HSPD_JUMP_2 48 * dir, vspd VSPD_REVEAL 144, ogr OGR_JUMP 1) and runs as a
  live flying enemy. Vitals _HP3/_ATK1/_XP1 (GameObjectData:2122-2126). Feeds
  `get_kakusu_count`.
- [x] **Kakusu009** (TownA_111) — **SHIPPED (Phase 5b, session 27)** in `kakusu.gd`
  as `Special.WAYPOINT`: parses the `_Locations` extra (from spawns.json; main.gd
  doesn't pass extras — Kakusu009 is globally unique) into **22** waypoints (X=low
  byte<<3, Y=high byte<<3, Kakusu009_init2:55-57; the research doc's "23" was a
  miscount — the GM source rm_data_init_Town_A:2893-2894 concatenates 11+11 blocks =
  88 hex = 22, VERIFIED), relocates to waypoint 0, teleports to the next waypoint on
  a sword hit (stun STUN_DURATION1>>1=24, no damage), and is lethal only via a moving
  block crush → SaveGame kakusu count. ~~**DEFERRED sub-item:** the crush can't fire in
  real play because the port's `block_b.gd` BlockB is a STATIC approximation.~~
  **CLOSED W4 challenges (2026-07-10)**: `block_b.gd` now ports the REAL
  BlockB_update.gml fall — support removed (or chain released) → 3f Fall_delay →
  4.4 gravity fall (grav 2, cap VSPD_MAX $50) with a live nonzero `vspd` →
  re-solids on landing — so `_is_crush_block` (`b is BlockB and b.vspd != 0`)
  fires in real play; a falling BlockB also joins the "falling_blocks" group
  while airborne, so the Kakusu014 kill loop (kakusu.gd `_tick_block_switch`)
  sees the PalcF_028 chain-released prize block too (GM `with(BlckB) if (vspd
  && body_collide)`, Kakusu_update.gml:90-101 / Kakusu014_update.gml:10-21).
  ~~The port pinned Kakusu009 at the authored waypoint.~~ It falls onto the ledge
  below, as in GM (Kakusu_update:58-60), since W5-ENEMY2.
- [x] **Kakusu, whole family** — rewritten from the GML in W5-ENEMY2: gravity, shots
  at the top of a jump, eyes and mouth, the hidden states of 005/006/010.
- Never-spawned in quest 1 (0 rows): Challenge_DefeatAllA / LightTorchesA / SwitchA / SwitchC / SpellSequence(A) — see the Phase J never-spawned ledger.

## Spells / Bubbles (Phase H, session 20)
FIRE Flame1 fireball + DORMANT-bubble wake SHIPPED (`player_flame.gd` + `enemy_bubble.gd._wake`). Remaining:
- [x] ~~**BubbA CLING wall-crawler** (`Bubble_cling_init` + `_update_1a..4a`, 14 q1 spawns — **MazIs_170/171 + PalcE_014/023 + PalcG_047**)~~ **SHIPPED 2026-07-09 (Phase 3)**: full dg_cling subsystem inside `scripts/enemy_bubble.gd` (`_tick_cling`/`_cling_init`/`_cling_update_1a..4a`/`_cling_alloc`). 9-point −5/+4 probe cross, 9x9 state grid (corner-index cross-reference verbatim), Case A inside-corner turn + Case B outside-corner wrap (`^$3`/`^$C`) / detach, `_Direction` attach drift, ver-34 spdBase $10→$20 doubling, skull-only `rotation*90°` draw (aura upright), full sword damage + −2 MP/other-frame, never splits/STAB/ricochets. Probes P1-P6 in probe_enemy_ai (incl. hand-derived crawl trace). Research pointer: `notes/unported_mechanics/RESEARCH_BUBBLE_CLING.md`; plan = UNPORTED_MECHANICS_PLAN Phase 3. Chain cells and the edge of the camera area count as wall since Wave 5 (`MazIs_170` / `MazIs_171` do have chains).
- [x] ~~**THUNDER spell** (bit 128) — not in the port's 6-spell progression (SHIELD/JUMP/LIFE/FAIRY/FIRE/REFLECT); needs the learn-order + pause-menu slot + the screen-clear `react_thunder` damage pass. The bubble `react_thunder` mask is a no-op until then.~~ **VERIFIED SHIPPED session 22d (hygiene pass 2026-07-10)**: THUNDER (128) is in `main.gd` `SPELL_ORDER` (learn-order) + `SPELL_COSTS`; cast routes to `_thunder_strike()` (:239, update_spell_effects) which calls `game_obj.gd apply_thunder()` (:276, react_thunder token 1=all-HP / 2=$32 / 3=$02) — so the bubble mask now bites. Pause menu already lists all 9 spell names. See also §Spells/Bubbles duplicate is now this same close-out.
- [x] ~~Flame1 launch speed/gravity approximated~~ **SHIPPED session 30 (2026-07-12) — and the research overturned the model**: the PC FIRE stab is the PC-PROJ FIRE mode, NOT the enemy Flame1 floor-roller. GM: `spawn_pc_proj.gml:104` hspd = 32·facing = **2.0 px/f STRAIGHT** (update_pc_proj_1b = updateX only — no gravity, no friction, flies through terrain like the beam), despawns when its centre leaves the 256-wide OG view window (`ocsH4`; timeout_FIRE1 = 0, no timer), fire-crackle keepalive per frame, draw y-flips on `g.counter1 & 4` (usd_pc_proj_1a:17-19). player_flame.gd rewritten to that model (the 255f rolling/hopping/fading flame is GONE); the wrong `_Cast_Spell` at flame spawn removed (GM plays only aud_play_fire — the flame comes from a STAB, not a cast). fl_ pin (16 ticks = +32px, y unchanged). Remaining cosmetic: the GM fire palette permutation renders as a single orange tint (kept, recorded).

## Bosses (Phase I audit, session 20)
All 9 bosses ported + dispatched (incl. `boss_shadowlonk.gd` — the Dark-Link mirror duel). Remaining:
- [x] **Shadow fight in-game TRIGGER — WIRED (session 20).** obj 35 IS data-spawned (`ShadowLonk01`, not "ShadowBoss") in `rm_data_init_Palc_G:1408` at PalcG_064, but the row was dropped because that room uses a VARIABLE tile name (`"_Tile" + _file`) the extractor's literal-only parser skipped. Fixed the extractor to resolve tracked string vars (one room game-wide), regenerated spawns.json, and added a `ShadowLonk01` boss dispatch branch (+ PRXM exclusion so it seals on entry). PalcG_064 soak: `BOSS_SEAL arena_x=512`. The Dark-Link fight now triggers from its Great-Palace room. (KEY_L debug summon retained.)
- [x] ~~Boss FIDELITY polish (BOSS_CHAIN_PLAN §4-8)~~ **VERIFIED FULLY SHIPPED (session-31 audit, 2026-07-13)** — every §4-8 remainder landed in later batches, confirmed in code: death exactness = 127f strobe + chain-kill + `_Boss_Explode` (game_obj.gd:575-600 / boss_director.gd:339-395, BM1 #104) + the gate-open PC re-lock DSTR ceremony (arena_gate.gd:108-124, session-27 boss tail); Node2D unification = the death ceremony (BM1) + react_proj beam/fire clank (session-30 tails 8/9); draw sweep = batch 3 #144; fine anchors/side-flip = `BossDirector.init_2b_xc` in 6 bosses incl. Thunderbird `_DIST` 272 + Rebonack (BM2 #105); Ganon 3-form = W5-W7 #139. BOSS_CHAIN_PLAN carries a close-out note over its stale "STILL OPEN" lines.

## Enemy fidelity campaign (session 22, ENEMY_FIDELITY_PLAN Waves 1-6)
- [x] ~~**RockGeru (GeruB) identity port** — GeruB is NOT a Geru sheet variant: it is
  `RockGeru` (own scripts RockGeru_init2/update/udp/draw; GObjData:2501-2506, RED,
  hp 1 / xp 50, spr_Geru_3A). A wall-hiding rock-thrower: teleports along the
  authored Wall region, rises/sinks behind it, throws PC-aimed rocks with a
  distance/4 + pc.hspd horizontal and a `pc.yt>>5` lookup-table vspd
  ("DC E4 EC F4 F8 00 00 00"). Only 3 spawns (EastA_002). Port currently runs it
  as a GeruA-style duel fencer with GeruA per-ver stats — conscious stand-in.~~
  **VERIFIED SHIPPED session 22d (hygiene pass 2026-07-10)** — DUPLICATE of the
  ticked "RockGeru (GeruB) identity port — SHIPPED" entry §RockGeru+data_Platform
  section: `enemy_rockgeru.gd` ports the wall-hide whack-a-mole FSM + PC-aimed rock
  (dist/4 + pc.hspd, `pc.yt>>5` vspd lookup `[DC E4 EC F4 F8 00 00 00]`), RED
  hp1/xp50, 3 PRXM spawns EastA_002; GeruB removed from the EnemyWalker duel path.
- [x] ~~**Per-area stat overrides not yet threaded for json enemies**~~ **SHIPPED
  W3 polish-B (2026-07-10)** — `set_combat` overrides in the family classes
  (mirrors GM init2-after-data order; both spawn paths call set_combat last):
  Ache v1 TownA hp 0/xp 0/atk 3/respawn 0/drop 0 + EastA atk 2/xp 5
  (`Ache_init2.gml:27-50`, enemy_ambush.gd); Deeler EastA v1 atk 3/hp 12/xp 5,
  v2 hp 12/xp 10 (`Deeler_init2.gml:58-84`); Moa v2 TownA PUR palidx + xp 30 +
  drop 0 (`Moa_init2.gml:32-42`, enemy_float.gd); Bago WestA atk 2/xp 3 all vers
  (`Bago_init2.gml:30-35`, enemy_bago.gd). polb_ pins in probe_enemy_ai.
  Octorok EastA + Bot v1/v2 + Myu palace overrides were already ported.
- [x] ~~**Enemy `attack_level` model** — GM per-enemy ATTACK_LEVEL (contact damage
  tier, incl. per-area bumps like Bot PalcG $04) isn't modeled; port uses flat
  touch damage. Audit when contact-damage fidelity comes up.~~ **VERIFIED SHIPPED
  session 27 Phase 1 + W1 session 28 (hygiene pass 2026-07-10)**: `game_obj.gd`
  `attack_level` field (:162) is set from combat.json `atk_lvl` (:198) and passed
  into `player.take_damage_from(..., attack_level)` (:654) → PC damage reads the
  real `dg_enemy_damage[atk_lvl][level_lif-1]` (player.gd:935-937). Per-area bumps
  (Octorok EastA, Bot v1/v2 + Bot palace, Myu palace) are threaded via the family
  `set_combat` overrides (see the per-area overrides SHIPPED entry). See also §Boss
  batch 2 "Boss + special contact damage via attack_level" (DONE) and §Player systems
  "Thread attack_level through BOSS" (DONE). LEFTOVER stays open: per-shooter
  projectile tiers — §Boss batch 2 "Generic enemy-projectile contact tiers".
- [x] ~~**mod-flag defaults to confirm**~~ **IrKn CONFIRMED (HYGIENE_IRKN_SPIKED_PLAN, 2026-07-16)**: shipped last-writes (init_mod_control_props.gml:135-144, no other writer) = AggroAI 3 / AggroAI2 1 / AggroAI3 1 / ShieldAI 0 / AttackAI 0 — the port matches on every consumer: band inRange(yt-pc.yt, -7, 47); case-3 qualification (atk = band + |dx|<=28/96) with the recorded wide-form ocsH2/wINw approximations; ShieldAI-0 height rule + the `3 >> is_ver(id,71,1)` react mask (v1 50%/else 75%); AttackAI-0 token/counter&63/stance-pick fire logic. ONE micro-fix applied: the duel pace square wave now reads the GLOBAL `g.counter1 & 64` (IronKnuckle_update.gml:187; was the instance counter) — ik_ pin. `mod_Ra_HP` RESOLVED: ships 1 → Ra v1 hp 32 (extracted).
  `mod_Wizard_TELEPORT_AREA` RESOLVED W3 polish-B: ships **case 2** (0→1→2
  last-write-wins, `init_mod_control_props.gml:414-416`) and the case-2 window
  is now ported (see the closed Wizard/Mago teleport entry).
- REFUTED (do not re-open): Geldarm "128f bottom-pause bug" — GML truthiness is
  >0.5, `scrunch_dir=-2` is FALSE, GM waits like the port. Ache "non-hostile dive
  32" — `is_hostile` is class-based true for all Enemies; the $20 branch is dead.
- Dead config kept for probe pins: EnemyFloat `_def_for("BubbA")` (dispatch never
  reaches it; probe_services asserts it).

## Boss batch 2 + THUNDER + attack_level (session 22d, 2026-07-08)
- [ ] **Ganon real 3-form chain** — **Phases 1-3 SHIPPED (W5+W6, 2026-07-10)**:
  `boss_ganon1.gd` = the REAL Ganon1 Moai in PalcH_064 (summon ritual, jump/
  charge battle, 3-layer floor 5/4/3, Defeated quest + pit drop, REMOVE_FLOOR
  re-entry; no gates/no camera pin — Boss_init_2.gml:70 excludes obj 36; the
  frame_gate deviation is also removed from the stand-in). **W6 (Phase 3)**:
  `boss_ganon2.gd` = the REAL Ganon2 advancing wall in PalcH_032 (grounded-gate
  intro → $C0 stare → $80-delay shake walk-in; advance 32→68 sub-px/f by hp w/
  wall-eating + SpStA pops; crystal slot machine + energyball/flame2v1/rock1
  projectile kinds; 9-hit 4×6 crystal, crush alt-damage; bespoke death
  ceremony → slime+crystal hop-exit → state=0). **W6 decisions, cited**: XP
  row dl_XP[32]=1000 is NEVER PAID (death is `state = 0` at
  Ganon2_update.gml:466 — the silent-despawn path skips the payout; port
  xp_award 0); Ganon2 Defeated key VERIFIED `_PalcH_20_PRIO02` (rm 20's 3rd
  data_spawn, rm_data_init_Palc_H "20" block); the crush does NOT bypass
  iframes (PC_take_damage.gml:4 exits on iframes for ALL callers — the
  RESEARCH_GANON_FORMS §4.3 "bypasses iframes" note is corrected). W6
  conscious simplifications: (RM_ENTER's PC_LOCK 16777211 fall-in lock is now
  exact via Player.pc_lock_bits, H3 2026-12-21); ~~death screen-flash = the fixed-32f screen_flash primitive vs GM's 104f
  Flash_* trio~~ (exact since Wave 5: `main.boss_explode_flash`); PB2's PI_MOB_PUR
  row rebuild not ported (nothing alive draws with it — Ganon2_update:174-178
  vs Ganon2_draw:11 PI_MOB_RED); explosion puffs = local draws capped 32, not
  pooled GOCs; ~~SpikeBall1's EXPLODE disintegrate art = port frees (bullet1
  precedent)~~ SUPERSEDED session 31: Ganon2's slots spawn STANDARD
  Projectiles (spawn_enemy_shot, SLOT_PROJ energyball/flame2v1/rock1) and the
  session-30 disintegrate slice already covers them — projectile.gd:354 seeds
  start_disint(242) on the energyball (= SpikeBall1 v02) terrain boom with the
  SpikeBall1_update.gml:29 citation. Nothing left to port. REMAINING (W7, RESEARCH_GANON_FORMS phases 4-5): PalcH_033/255
  keep the single-form skull stand-in (incl. its HP bar — GM draws the bar
  ONLY for Ganon3, Ganon3_update_battle.gml:14, so rooms 21/22 are the right
  holders; Ganon1/2 bars stay commented out, update_battle:7/:8). Flag map
  for W7: Ganon1 Defeated = `_File_Quest01_Defeated__PalcH_1C_PRIO00`
  (Ganon1_update_battle:601-604 / Ganon1_init2:60 → REMOVE_FLOOR); Ganon2
  Defeated = `_File_Quest01_Defeated__PalcH_20_PRIO02` (SHIPPED, written at
  hp 0 = Ganon2_update_battle:246, read by init2:78 → parked+DONE);
  `Ganon3_Phase02` (SET when the PHASE2 cameo slime exits right,
  Ganon3_update.gml:38-52; RESET by Ganon2_init2.gml:98 — SHIPPED as
  SaveGame.quests.erase at BossGanon2.anchor_spawn; read by
  Ganon3_init2:115-124 to despawn the cameo); Ganon3 INTRO1 sets its own flag
  (Ganon3_init2:68-70); `g.game_end_state = 1` at Ganon3 EXIT_RM (W7/W8).
  **W7 (Phases 4+5) SHIPPED (2026-07-10)**: `boss_ganon3.gd` = the REAL final
  battle in PalcH_255 + the PalcH_033 `_Phase02` chase cameo; the single-form
  `boss_ganon.gd` stand-in (900 XP + `_GannonLaugh` traits included) is
  DELETED, its probe pins retired (the director death-ceremony harness moved
  onto Barba). The chain is now COMPLETE through the forced GameEnd door:
  Ganon3 victory → `_GameClear` jingle → EXIT_RM forces the mid door
  ((exitNum&$F0)==EXIT_DIR_MID $00, g_Create.gml:2277) with destination
  `_WestA_3B00` (GM resolves dm_rm["GameEnd1B_TO_EXIT_NAME"]+"_goto_reen" →
  `_WestA_0001`'s reen, rm_data_init_West_A.gml:1196,1214; the extractor
  left `_PalcH_2200.goto` null so `BossGanon3.GAMEEND_GOTO` carries it) +
  **`main.game_end_state = 1`** (new Main runtime field, reset at
  goto_title). **W8 pointer**: Cutscene_GameEnd_1A/1B consume game_end_state
  (`Cutscene_GameEnd_1A_update.gml:1-4` self-destructs while 0 — the
  interlock); W7 clears pc_lock at the door so `_WestA_3B` stays walkable
  until W8 owns the lock (GM keeps PC_LOCK_ALL for the cutscene). **W7
  findings, cited**: (a) Ganon3's Defeated key has NO WRITER in GM (victory
  is fully scripted, no payout path; init2:214's read is ported verbatim —
  post-victory re-entry refights, GM-true, moot once W8 ends the game);
  (b) the FIRE-grid coverage≥6 forced emerge (Ganon3_Fire_update:46-67) is
  UNREACHABLE in shipped data: `Slime_CLMS = (Slime_W_<<1)<<3 = 384`
  (init1:269) makes row≥1 ignition indexes ds_grid OOB no-ops (only the top
  8px strip ignites, cells 1-4 after the corner protects) and the spread
  9-neighbor pick is CLOBBERED to cell 23 (`Fire_update:87-88`, extracted-
  verified) → flammable universe = 5 cells < 6. Ported verbatim; the branch
  is probe-proven by direct grid drive; fire cells are never DRAWN in GM
  either (draw block commented out); (c) ENIGMA hook LIVE-but-gated: the
  SlimeSpawn ejection (tokens 6+irandom(4), 16f beat → exactly 4 Bot_A v4
  per cast — the timer parks at 0 with tokens left, SlimeSpawn_update
  verbatim) keys the spell-history tail == 64; main._cast_spell has no
  64-effect arm (ENIGMA itself unported) but a wizard-taught ENIGMA cast
  (MP spend + history append) triggers it today — nothing else needed when
  ENIGMA ships; (d) THUNDER freeze routed through the port's apply_thunder
  choke (react_thun 0 = no damage; freeze only during BATTLE, GM reads
  spell_cast_this_frame inside update_battle); (e) beam/flame pushback
  `set_go_hspd_pushbback($C)` is a DEAD STORE for Ganon3 in GM (only
  GOB_update_1/Enemy_update_1 consume hspd_pushback; Ganon3 runs neither) —
  mirrored inert. W7 conscious simplifications (same classes as W5/W6):
  ~~fixed-32f screen_flash vs the Flash trios (33f cast / 104f death);
  every-frame collision tests vs GM's GO_can_collide_this_frame parity~~
  (both exact since Wave 5); PAL_MOB_SET3 recolor of PI_MOB_ORG
  (init2:37, prettier aura/stun strobes) not ported — plain ORG/RED/BLU/PUR
  bakes (Carock-ver2 stand-in precedent); combat.json body_hb rows 98-101
  carry the extractor sprite_get fallback → `body_box()` overrides with the
  init_body_hb_data.gml:454-485 GML-true boxes (ganon2 row-97 precedent);
  dg_fire columns 0/1 (never-consumed draw offsets) not ported; the BATTLE
  music failsafe (update:264-274, a 2024 stream-bug dev note) covered by
  _play_music's dedup. Music: `_Ganon3` = mus_Ganon_Battle1_Intro→Body wired
  at INTRO3 (Boss_play_battle_music; Audio_Create:1945-1948); the roar =
  snd_Z1_Boss_Roar_1a via Ganon3's own RoarDelay (13f arm at Attack1 INIT +
  $100+rand cooldown re-triggers, update:12-21).
- [x] ~~**Ganon1 bottle chain is QUEST-2-ONLY in GM**~~ **PLAYER-REACHABLE since session 39 (#205 S1)**: quest 2 exists (#198), the ItmC5 bottle spawn IS in spawns.json (tile WestA_000, quest 02 — the "not in spawns.json at all" claim below went stale at #198's extraction), and the SB2 quest-2 ceremony now writes `_Bottle01_State` — the W5 ritual gate (boss_ganon1.gd:590) opens on a real quest-2 run. Original row (historical): the
  bottle item spawn (ItmC5, ITM_BTL1 = 0x200000) is authored in `_WestA_00`
  with `_Qualified_Quest_Nums 02` (rm_data_init_West_A.gml:99 — not in the
  port's spawns.json at all), and the blood fill `_Bottle01_State` is written
  ONLY by the quest-2 FILL_BOTTLE branch of Cutscene_ShadowBoss_2
  (`Cutscene_ShadowBoss_2_update.gml:488`; the quest-1 branch is the Triforce
  ceremony instead, :227-230). The port plays quest 1, where GM itself never
  grants the bottle — the W5 ritual gate is therefore probe/debug-reachable
  only (GM's own dev seam: dev_start_pc_with.gml:366-368 sets both). When the
  Ganon chain should become player-reachable, either port the quest-2 layer
  (OUT by user decision) or add a sanctioned quest-1 grant (user call).
- [x] ~~**W5 conscious simplifications (boss_ganon1.gd)**~~ **DONE Wave 5**: the walk-off runs
  under lock 1019 (`Ganon1_update.gml:443-464`), and all three forms read the shared `g.counter1`.
- [x] ~~**SUMMON spell unported**~~ **SHIPPED W5**: bit 256 in SPELL_ORDER +
  SPELL_COSTS (64 — GM cost is a FLAT 96 at every magic level,
  init_data_spells_1a.gml:92-102, mapped onto the port's economy where
  THUNDER's GM floor 96 = port 64); cast effect = spell-history entry only
  (update_spell_effects.gml:5-8 strips bit 256 the same frame; Ganon1's gate
  is the only consumer). GM teacher = the `_Bulblin` NPC_7 wizard
  (g_Create.gml:1885, NPC_init2.gml:228 default give_spell 256); the port's
  wizard teaches next-in-order so SUMMON lands after THUNDER. Pause menu
  already listed all 9 names.
- [x] ~~**Boss + special contact damage via attack_level**~~ **DONE (2026-07-09,
  UNPORTED_MECHANICS_PLAN Phase 1).** All ~40 direct `take_damage_from` sites now
  pass the object's real `attack_level` (bosses, walker/emplace blades & shots,
  spike traps, falling blocks, bubbles, blaze, pushable crush, crystal barrier,
  one boss projectile). Node2D bosses carry an `ATTACK_LEVEL` const; init2
  overrides ported. Consciously SHIPPED at the level-1 column (harsher than a
  leveled run) — same faithful-but-harsh stance as field enemies; see the PC
  leveling item below. NOTE this exposed that combat.json was missing the
  `_ATK1`/`_ATK2` variable-indexed hazard rows (SpikeTrap*/FallingBlock/Barrier/
  Pushable) — **RESOLVED W1 extractor-v2 (2026-07-10)**: `parse_objects`
  rewritten as a sequential line-walk (RESEARCH_EXTRACTOR_V2 §1.3 — the real
  mechanism was the `object`/`_obj` cur-object clobber + file-final locals,
  not just `_ATK1`); combat.json regenerated, diff-gated to §1.4 EXACTLY
  (+52 objects / 41 corrected / 63 version-rows / 4 fake versions removed;
  shipped-mod branches taken: Ra hp 15, StalA react_sword 247). The
  session-27 hardcodes now read combat.json (`spike_trap.gd`,
  `spike_trap_d.gd`, `pushable.gd`, `falling_block.gd`); the two GML-cited
  RUNTIME area overrides stay in code (`SpikeTrapA_init2.gml:72-74`
  PalcF/G→$06, `FallingBlock_init2.gml:17` PalcG→$03); `crystal_barrier.gd`
  keeps its Node2D const, now probe-mirrored against the recovered BarrA row.
- [x] ~~**Generic enemy-projectile contact tiers**~~ **SHIPPED session 30
  (2026-07-12) — the old claim was WRONG**: GM loads EVERY spawned GOC's
  attack_level from the data grid (`GO_set_prop_values.gml:7-8` reads the
  data_go_prop2 `_AttackLevel` column) and combat.json carries the real
  per-projectile tiers. `Projectile.ATK_LV` (make() applies it; spear()
  too): axe 4 / mace1 5 / mace2 4 / bolo 3 / boomerang 3 / bullet2 4 /
  fireball1 2 / flame1 4 / flame2 5 / rock1 1 / rock2 2 / soundwave 4 /
  swordbeam_e 4 / energyball 3 / spear 2 / bullet1 1 / risingbubble 1.
  Per-shot overrides (Balshot_update:21, Helmethead_update:85) still apply
  after make(). 3 atk_ pins (incl. a combat.json drift guard); suite 7/7 +
  combat/boss soaks. FELT: axes/maces/wizard waves now hit MUCH harder
  (GM-true) — flag if late-game field damage feels unfair, it's the NES.
- [x] ~~**PC leveling (level_lif / level_atk / level_mag)** — the level-up menu +
  stat progression is UI-plan deferred; `Player.level_lif` is in place (default
  1) for the enemy_damage lookup. Until then late-game field enemies hit at the
  level-1 column (faithful but harsher than a leveled playthrough).~~ **VERIFIED
  SHIPPED session 23 (hygiene pass 2026-07-10)**: `ui/level_up_menu.gd` (class
  LevelUpMenu, GM update_LevelUp ladder) calls `Player.apply_level(idx)` which
  bumps atk_level / level_mag / level_lif (player.gd:200-215, cap 9); `xp_pending`
  drains into `xp` (player.gd update_xp :177-183), `DG_XP_NEXT` thresholds +
  `recompute_xp_next` verbatim. So the enemy-damage lookup now uses the real
  leveled column once XP is banked. FUNCTIONAL leveling done; the exact GM frame
  tiling / SPR_ICON chrome remains — see the open "Level-up menu chrome" entry below.
- [x] ~~**THUNDER wizard-teach** — confirm which town's wizard teaches it in
  quest 1~~ **VERIFIED CONFIRMED Batch 1 (2026-07-10)**: Old Kasuto
  (`rooms/_TownA_6B` NPC_7, dialogue 07_07_, spell_id 128 —
  `rm_data_init_Town_A.gml:1214-1219` `_Spell_ID` + hex_str(128)); the port
  teach path is generic (`npc.gd:835-841` ORs spell_id) and the room is
  quest-1 reachable (`_TownA_6B20 → _TownA_5B10`). All 8 quest-1 wizards
  confirmed (Shield/Jump/Life/Fairy/Fire/Reflect/Spell/Thunder). Bubble
  react_thun=0 note stands (data-faithful). b1_ pin in probe_palace.

## RockGeru + data_Platform + Smasher ver-2 (session 22d, 2026-07-08)
- [x] **RockGeru (GeruB) identity port — SHIPPED** (`enemy_rockgeru.gd`): wall-hide
  whack-a-mole FSM + PC-aimed rock (dist/4 + pc.hspd horizontal, `pc.yt>>5` vspd
  lookup `[DC E4 EC F4 F8 00 00 00]`); reuses the rock3 projectile; RED, hp1/xp50.
  3 PRXM spawns in EastA_002. GeruB removed from the EnemyWalker duel path.
- [x] **data_Platform extractor + PlatformRaft — SHIPPED**: extract_spawns.py
  data_Platform handler (+14 rows diff-gated: 4 PlatformRaft, 10 PlatformA);
  `platform_raft.gd` ferries the PC via a moving one-way solid footprint.
- [x] **PlatformA (obj 254, 10 rows)** — **SHIPPED (Phase 2, 2026-07-09)**:
  `godot/scripts/platform_a.gd` (class PlatformA), main.gd dispatch, ver-1 waypoint
  path decode. W5-DIVERGE made it a solid instance with the wall correction and the
  turning gears. Left: ver-2 circular path (no live spawn — all 10 rows ver-1).
- [x] ~~**Raft item gate**~~ **VERIFIED SHIPPED Batch 4 + leader (2026-07-10)**:
  main.gd PlatformRaft dispatch now `continue`s without `Player.items & 4`
  (PlatformRaft_init_2:1 instance_destroy model). Obtainability verified — no
  soft-lock: ItmA2 (bit 4) spawns in PalcC_017 (PRIO row) and item_pickup
  applies the bit. Ferry-room soaks now need `Player.items |= 4` first.
- [x] ~~**Raft cosmetics**~~ **VERIFIED SHIPPED Batch 4 (2026-07-10)**:
  WaterUndulate y-bob (DUR 48/20/12, yoff_MAX 2, boots +2 — PlatformRaft_
  init_2:65-72/update:57-82; Link bobs with it since W5-DIVERGE) + sea-sway (LIQUID SPEED/DIR layer
  scroll, +1/f w/ −7 wrap, update_tile_anims:87-122; all
  SPEED-tagged liquid layers since W5-TAIL) +
  **DistantWater = DEAD CODE in GM** (init_2:75 computes it, :76 zeroes it —
  never runs; NOT ported, on purpose). b4_ pins.
- [x] **Smasher ver-2 wall camouflage — SHIPPED** (`smasher_trap.gd`): samples the
  FGWALL tiles across the trap body so ver-2 crushers look like wall until they
  slam (MazIs_155/164). ~~Still skipped: PC-riding on the crusher head.~~
  **PC-riding + slam screen shake SHIPPED Batch 4 (2026-07-10)** (one-way head
  footprint + rider dx/dy carry per update_go_xy_on_moving_platform; shake
  timer $10/strength 1 via BossDirector.shake_off — SmasherTrap01_update_
  ATTACK.gml:214-227). Solid from every side and carrying enemies and items
  since W5-DIVERGE. Rails census correction:
  the 24-trap rails are **MazIs_154/155** (153 = Bloobys).

## Player systems (session 23, 2026-07-08 — plan `notes/PLAYER_SYSTEMS_PLAN.md`)
- [x] ~~**Thread attack_level through BOSS + direct-contact damage**~~ **DONE
  (2026-07-09, UNPORTED_MECHANICS_PLAN Phase 1).** Boss + special contact sites
  read the real `dg_enemy_damage[atk_lvl][level_lif-1]` now (duplicate of the
  session-22d "Boss + special contact damage" item above — see it for detail).
  Shipped at the level-1 column pending the PC-leveling menu; not gated on it.
- [x] ~~**Shared-tile room spawns (general room≠tile limit)**~~ **SHIPPED (session
  24, 2026-07-08 — `notes/SHARED_TILE_SPAWNS_PLAN.md`).** Spawns are now ROOM-keyed
  (GM `data_spawn_3a` model): extract_spawns emits all 153 non-owner shared-tile
  rooms' rows to `rooms[rm].spawns` (+816 rows, tiles byte-unchanged); the loader
  picks a room's own list by presence via `current_room`; the consumed/kill save maps
  re-keyed tile→room (`_room_key()`) + save v2 clean-reset; death re-entry preserves
  the room. Recovered ~134 rooms: the 4 town wizards (Saria LIFE / Darunia REFLECT /
  New-Kasuto ENIGMA / Old-Kasuto THUNDER — were all showing Rauru's SHIELD), the
  EastA_012 caves (own 8-enemy set vs the owner's 16), PalcG repeats + 34 dropped
  elevators, and killed the 9 empty-room owner-NPC leaks. Suite 7/7 + runtime proof.
- [x] ~~**SaveGame progress maps were session-only**~~ **FIXED (2026-07-10,
  QUEST_PLUMBING Wave A / QP0).** `save()`/`load_save()` now serialize the four
  previously in-memory-only static maps — `pushables`, `kakusu`, `barriers`,
  `challenges` (kakusu defeats, barrier/challenge latches and pushed-block
  positions were silently lost across a save/reload) — plus a new `quests` set
  (`set_quest`/`has_quest`) holding the GM `f.dm_quests` named-key flags. JSON
  typing handled: Vector2i pushables encoded as `[x,y]` and re-hydrated; barrier
  ints and the kakusu `_Defeated_Count` int-ified; the maps load unconditionally
  (like spell_sequences — additive keys, no re-key migration, no SAVE_VERSION
  bump). A pre-field save yields the empty default = clean start.
  **SUPERSEDED in part 2026-12-24 (C015): `f.dm_challenges` is NOT saved in GM
  (`file_save.gml:60-86`) and is cleared at each file start
  (`set_save_props_def.gml:39`), so the plate doors (Challenge_SwitchB ver 1) and the
  block shape (Challenge_BlockConfiguration ver 2) last for the session only
  (`SaveGame.session_challenges`). Matching blocks and Secret01 are `f.dm_quests`: saved.**
- [x] ~~**New-Kasuto container door gate mis-keyed**~~ **FIXED (2026-07-10, QP3).**
  **SUPERSEDED 2026-12-24 (C002, see the Nabooru / New Kasuto row above): no condition at all.**
  `npc.gd _quest_complete()` matched `_NewKasuto_Spell` but the real spawn
  quest_id is `_NewKasuto_Container` (so the door could never open). Added the
  `_NewKasuto_Container` case with the PORT-DIVERGENCE container compare: GM is
  `cont_cnt_mp() >= CONT_MAX_MP-1` = 8 of 9 magic containers (32 MP each); the
  port models 16 MP/container capped at 128 = 8 max, so the literal ">=8" would
  mean "fully maxed". Ported the SEMANTICS "all but one container found" =
  `(MP_MAX/16) >= 128/16 - 1` (fires at 7 containers / MP_MAX 112, not 6). GM
  32-unit/9-container scale itself is a conscious non-port (the port's MP model
  predates this and isn't being relitigated).
- [x] **GameOver `_GannonLaugh` audio** — ~~the death GameOver phase calls the
  theme `_GannonLaugh`, which is NOT in the port's `audio_themes.json`;
  `GameAudio.play` no-ops it, so GameOver is silent until the audio extractor
  adds it.~~ **CLOSED session 28 (W2 audio): extract_sounds.py ships the row
  (snd_Laugh_Ganon_1a.wav, Audio_Create.gml:139-141) + the file; probe pin
  `aud_ _GannonLaugh resolves a stream` in probe_services.**
- [x] ~~**Title room / `main.goto_title()`** — the DeathScreen ContinueSave SAVE &
  QUIT / QUIT ONLY options call `main.goto_title()` which is unbuilt; they save
  (SaveGame.save) then fall back to re-entry (no title screen / file-select). The
  NextLife/Continue re-entry uses `main.death_refresh()` (fresh rebuild of the
  current scene at spawn_cell), NOT GM's `get_continue_reen` room resolution
  (dungeon entrance / town continue-exit) — re-derive if the continue point is off.~~
  **SHIPPED W4 title lane (2026-07-10)**: `main.goto_title()` per `goto_title_rm.gml`
  (music stop, history/death-snapshot clear, f.reen = `"_WestA_0000"`, → Mode.TITLE);
  full BOOT→TITLE→FILE_SELECT→NextLife→run chain (`ui/title_screen.gd`,
  `ui/file_select.gd`, `Mode {TITLE, FILE_SELECT}`); CONT now uses the real
  `get_continue_reen` rule (`MenuDirector.continue_room`: palace death → palace
  entrance room, else last-save town, else `_WestA_00`; DEAD stays death_refresh —
  GM-matching). **Remaining deviations (W4, documented):** (1) title crawl re-sync =
  frame counting off the OGG lengths, not GM's silent duplicate timing stream
  (`Audio_update.gml:5-15`) — task-sanctioned approximation; (2) continue-TOWN =
  the slot's last-saved scene (research Q4 stand-in until town save-NPC town-num
  plumbing); (3) FileSelect SELECT = Shift (port pad has no Magic channel);
  (4) REGISTER's RANDO row drawn grey + START no-op (fence); the "ZELDA" name
  records quest_num 2 on the card (icon 668) while the run stays quest 1 (seam);
  (5) `_Target_Game_Order` shuffle at slot select NOT generated (research Q6 —
  needs its own note before the endgame wave consumes it); (6) star-sky surface
  tiling reproduced as point transforms (GM surface-copy off-by-ones possible at
  the copy seams); (7) NextLife for FILE lives in file_select.gd, for DEAD/CONT in
  death_screen.gd (GM: one rmB_NextLife room).
- [x] ~~**Level-up menu chrome**~~ **SHIPPED session 30 (2026-07-12)**:
  level_up_menu.gd rebuilt to the GM chrome — the ts_Menu01 TSRC frame
  (LevelUpMenu_Create:78-103 dl_tsrc_data: hbar/vbar/corner trio, the
  NEXT/UP header box with its T-junction at col 5, section separators rows
  4/9/14/19), the real GM level pips (SPR_ICON 678/679/680 =
  spr_icon_sword_1b / bottle_1a / shield_1a) + the real cursor (ARROW_SPR
  689 spr_Menu_Selector_arrow_1a) copied into assets/ui, the "NEXT"/"UP"
  stacked header label, GM positioning (drawX = get_menu_x ≈ 224 +56 on
  2-page rooms; drawY = viewYT + Y_BASE(46) + 16 = 62 — was
  screen-centered), and contents now revealed DURING the slide (GM
  cnt_draw_rows per-row gating; the port previously hid everything until
  fully open). Both remaining deltas since SHIPPED (STAT_UNITS_AND_SHADOW,
  2026-07-12): the game-wide PI_GUI1 drop-shadow, and the HP/MP scale
  converted to GM's 32/container (the meter was a 16/container port
  divergence) with the central `update_stat_restore` gradual-fill loop.
- [x] ~~**Regenerating breakable block (TID_BREAK3 / BREAK__03 / code 168)** — the
  sword/glove smash now routes through `spawn_anim` with the verified TID_BREAK1
  crack→dust frames (removes the old Torch "candle" poof; `tile_world.smash_block`).
  The rare **regenerating** variant (only 2 rooms use BREAK__03: `tile_data_init`
  :831-965 — it regrows after a ~128-frame delay on `ts_Man_made_7a_WRB`) renders
  as the standard one-shot break instead: no candle, block breaks, but it does NOT
  grow back, and the crack art uses the 1a tileset not 7a. Faithful regrow needs a
  per-sequence tileset override + the $80 regen-delay loop (like the 171 regen).~~
  **VERIFIED SHIPPED W2 polish-A session 28 (hygiene pass 2026-07-10)**: `world/tile_world.gd`
  ANIM_SEQ has the `168` entry (TID_BREAK3, "REGENERATING block", rooms EastA_138 +
  TownA_111) with BOTH deferred asks: the per-frame TILESET override (element 5 =
  `ts_Man_made_7a_WRB` for the brick frames :141-153, dust in 1a) and the `+$80`
  regen-delay so it regrows re-breakable (the break code 168 returns) — `align_block`
  routes 160/168 to the anim slot (:279, :333). Break-tile map re-seed accepts 168
  (:73).

## Sprite animation — P1 enemy alt-poses (session 25, 2026-07-09)
Tools: `scripts/extract_sprites.py` (repeatable art-copy + Geldarm-class guard;
now scans `.gd` load() calls so wiring auto-pulls art) and
`scripts/classify_sprite_gaps.py` (regenerates `notes/SPRITE_ANIMATION_WORKLIST.md`
— strips GM comments so dead prototype art doesn't count as "used"). Audit context
= `EXTRACTION_FIDELITY_AUDIT.md` (extraction is complete; the gap is the port only
bundling ~7% of frames). P1 = 48 alt-pose sprites for actually-spawned enemies.

**PILOT DONE — Fokka** (`enemy_jumper.gd`): was flat-idle for every state; now
draws its 7 live poses via `_draw_fokka` (body pose walk/idle by shield height +
jump while rising, + a draw->stab ARM overlay behind the body via `FOKKA_ARM_XOFF`)
— a clone of the shipped IronKnuckle `_draw_irkn`, with Fokka's own behavior
numbering (1 draw-hi/2 draw-lo/3 stab-hi/4 stab-lo) + arm grid. Verified: suite
green, renders correct in MazIs_226.

**Stallakk = ALREADY FAITHFUL (skip)**: its Arm/Head/Chest/Waist/Legs/Full sprites
are DEAD prototype art inside a `/* */` block in `Stallakk_init1.gml`; the shipped
GM draw is the Top+Bottom 2-layer the port already renders line-for-line. (This
exposed + fixed the classifier's comment-stripping bug.)

**Template for the remaining ~46 P1 enemies** (Zora 6, Bot 5, Doomknocker 3,
Moblin 3, Goriya/Magnot/Fokkeru/Atta/Stalfos 2, singles):
1. **Confirm poses are LIVE** — grep the GM `<Enemy>_udp/_draw/_init*` for the pose
   sprite refs; if they only appear inside `/* */` or `//`, it's dead art — skip.
2. **Spec** — read GM `<Enemy>_udp`/`_draw`: sprite per state, frame cadence
   (counter mask), any arm/overlay + its offset table, facing.
3. **Wire** the enemy's `enemy_*.gd` `_draw` with a pose table keyed on the port's
   existing state vars; body+overlay enemies clone the `_draw_fokka`/`_draw_irkn`
   shape. Add `load("res://assets/enemies/<pose>_0.png")` refs.
4. **Pull art** — `python scripts/extract_sprites.py` (auto-copies the referenced
   poses; flags wrong names).
5. **Verify** — `--headless --import`, `probe_enemy_ai`, `load_all`, render the room.

**P1 CAMPAIGN COMPLETE (2026-07-09, tasks #110-114, suite 7/7 green).** Every
live P1 pose is wired; the worklist's residual 17 "P1" rows are all dead or
out-of-scope art (ledger below). Shipped:
- **Zora** (`enemy_emplace.gd`): the shipped COLLISION_VER-2 trio High_1a
  (stand) / Low_1b (duck idle) / Low_1a (duck walk); Low art sits in the bottom
  half of its 32x32 canvas so the duck lands ON the yt+16 hitbox (the old
  region-clip drew the head 16px above it). `spr_Zora_stand/body_*/head` = ver-1
  DEAD (Zora_init2 hardcodes VER 2; the head is only drawn under ver 1).
- **Bot** (`enemy_bot.gd`): rekeyed to Bot_udp — idle = Norm/Squish on the
  global bit-2 (squish eyes 1b); MOVING = Norm/Ball on the WALK counter
  (`walk_counter&$C`, frozen mid-hop; the old code keyed Ball on airborne and
  wrongly squished while walking). Loads switched to pipeline `_0` names; the 5
  hand-copied non-suffixed PNGs deleted (pixel-identical to extracted frame 0).
- **Moblin** (`enemy_walker.gd _draw_moblin`): real walk pair = Low_Stab/Low_Draw
  (was the never-selected High_DrawA/B); behavior poses + the two spear-piece
  overlays behind the body at the GM per-phase offsets (ATKL timer<8 re-maps to
  the DRWL arm, making case-2's own timer<8 branch dead). High_DrawB/StabB sit
  in dl_sprites but are never selected = dead slots.
- **Doomknocker** (`enemy_caster.gd`): arm (throw wind-up only, 4px behind) +
  legs 16f grounded toggle + body1, GM layer order.
- **Goriya**: B2/B1 attack pose (high/low) through the 24f windup.
- **Fokkeru** (`enemy_jumper.gd`): btm legs (bit 3) under top mouth (bit 4).
- **Atta**: real pair 1a_1/1b_2 (plain `spr_Atta_1a` was a wrong unshipped
  variant — Geldarm-class); attack pose in counter [188,224] around the volley.
- **Magnot**: shipped body = `spr_Magnot_1d` (1a/1b were test variants behind
  `switch(1)`) + Spike_ball_Spikes_1a underlay + the 2x2 PC-tracking pupil in
  the mob palette's B color (8 octants within 192px).
- **Tektite**: legs overlay at +$10; body TALL (Tektite1) only in the
  `(counter+8)&$FF < $10` crouch window (was a flat 8f toggle).
- **Guma**: wind-up arm + Guma1/Guma2 grounded bit-4 toggle.
- **Deeler**: the 3-link spr_Deeler_web1 thread (spread dist/3, sep/2 shimmer)
  replacing the placeholder draw_line.
- **Geru** (`_draw_geru`): full pose table 1A/1B/2A/2B (shield height + walk
  toggle — 2A/2B were bundled but never drawn) + the behavior arm: v2/v3
  Arm1/held-Mace1, v1 lance pole+head, with the GM offset/mirror math
  (`draw_gm` gained a `vflip` param for the y-mirrored arm poses).
- **Daira**: arm overlay — raise (timer>12) mirrored both axes at (-13,-8),
  swing at (16,-7).

**DEAD/OOS ART LEDGER (skip — do not re-research):** Zora ver-1 set (above);
`spr_Magnot_1c` (SPR_C assigned, never drawn); `spr_Moblin_Hgh_*` +
`spr_Moblin_Low_Draw1-3/Low_Stab1-3/Hgh_Throw` (editor-default/unreferenced) +
`High_DrawB/StabB` (dead dl slots); `spr_Blooby_2a_1` (editor prop; the shipped
puff 2a_2 was already wired); `spr_Moai_mouth_*` (Maze-Island Moai mouth-open
CUTSCENE objects — belongs to the deferred cutscene backlog, not enemy anim);
**NPC variety rows** (`spr_NPC_Goriya/Daira/Moblin_*`, `spr_Stalfos_NPC_*`,
`spr_Moa_3a`): the dg_NPC_SPR table rows are only referenced by TownB_061
spawns (`_Sprite_Moblin`) — **TownB is OUT of scope**; zero quest-1 spawns use
them. (`spr_NPC_J3` turned out LIVE — the quest-1 wizard cast pose, wired in
the P2/P3/P4 sweep below.)

## Sprite animation — P2/P3/P4 sweep (session 26, 2026-07-09, suite 7/7)
WIRED (all GM-cited in the code comments):
- **Rising XP digits** (`game_obj.gd death_draw`): spr_Rising_XP_text_0-9
  replace the fallback-font draw_string (GOB_draw_rising_xp centring math).
- **Sword-beam disintegrate** (`player_beam.gd`): Projectile_Disintegrate1/2
  toggle, GM counter seeded $F2 -> $FF wrap (was a 1-frame circle sparkle).
- **Wizard cast pose** (`npc.gd`): spr_NPC_J3 at drawY-4 for $40 frames on the
  spell teach (NPC_7_udp CastSpellSprite_timer).
- **TOWN SIGNS** (`npc.gd`): NPC_0 ver2 was wrongly invisible — NPC_draw's
  sign branch draws spr_Pole01Segment rows + spr_SignBoard01. Probe pin
  updated (probe_enemy_ai:759).
- **Gooma flail** (`boss_gooma.gd`): real spr_Boss_Spike_ball_1a + Chain_1a at
  the GM orbit/lash tables (draw_circle placeholders gone); body poses
  2a/2b walk + 1a/1b twirl + 3a lash; weapon = BLU baked via the NEW
  `Palette.baked_mob_texture()` (GM swaps palettes mid-draw; a CanvasItem has
  one material — the bake survives the swap shader's tolerance: 0.008 then, 0.0037 since the bug
  sweep of 2026-12-24).
- **Ganon skull** (`boss_ganon.gd`): exact draw_skull_1a preset composite
  (Mouth1a + Horns + Main + Nose1a + Eyes1a + Pupils2a, mouth-open offsets).
- **Helmethead** (`boss_helmethead.gd`): the CURRENT head now drawn (was only
  the flying popped ones!) at -19 facing the PC; shipped MoreHead order
  [1,2,4,3] (head_4 = the mod-on extra); Boss_legs1A/1B walk toggle.
- **Barba** 3-state mouth (1a/1b/1c roar windows); **Thunderbird** second wing
  layer (1b at 2x the flap offset).
- **Balshot** (`enemy_balshot.gd`): spr_Balshot01a/b eye states — the old
  spr_SpikeBall09 was a wrong-variant pick (Geldarm-class).
- **Blaze ver 6** size art (Old Kasuto fires): size 1/2/3 =
  Flame_Small_1b / Flame1 / Fire_1a_2 (was always Flame1).
- **PushMatch door** (`challenge_pushmatch.gd`): real spr_Block_02a wall under
  the scene PI_BGR3 (new `bgr3_material` scene meta) + Explosion1A_1/1B_1
  per-block bursts during the clear (ORG-baked).
- **LockedDoor** (`locked_door.gd`): layer fix — Locked_Door1A is the
  TOP+BOTTOM pair; the middle is the 1B KEYHOLE on ver-1 keyed doors, 2a on
  switch/challenge doors (the port had the sandwich inverted).
- **Pause menu**: third counter = spr_kakusu_icon_1a + SaveGame.kakusu_count()
  (SPR_ICON_KSU; was a blank slot).

DEFERRED (blocked on unported mechanics; do NOT wire blind):
- [x] ~~**Ganon full-fight bundle**~~ **CLOSED across W5-W7 (2026-07-10)**:
  Moai_1a + bottle set (W5), Form2_1a/Face1a + Slime Large 1a/1b/2a/2b +
  Aura_2a_WRB + Stone_Crystal_Slot_1a + Mouth2a (W6), Aura_3a_1 + Large1c/2c
  + the two Shine rows (W7) all shipped and wired to the real form chain.
  Still unextracted BY DESIGN: GanonSkull Main2a/Mouth1b/Eyes1b-2b/Pupils1a
  (draw_skull_1a variants NO caller passes — RESEARCH_GANON_FORMS §5.8) and
  Skull04 (no Ganon-script consumer found; verify its consumer before ever
  bundling).
- [x] ~~**Carock SPRITE_FORWARD** (spr_Carock_2a_1_v2_WRB) + ATK_2/ATK_3 +
  reflect-only damage~~ **SHIPPED Phase 4 (2026-07-09)**: `boss_carock.gd`
  rebuilt as the real 8-substate FSM (ATK_1A/B/C/D + ATK_2A/B + ATK_3A/B,
  `Carock_init2.gml:126-137`). **4a canon damage (both vers):** sword-vuln
  window removed — Carock takes damage ONLY from his own SoundWave reflected
  back onto his body while `state==NORMAL && behavior!=0` (behavior=1 only in
  the ATK_1B shoot frame), dmg 2 (`update_SoundWave.gml:6-33`). SoundWave now
  fires with `owner_go=self` provenance; the reflect+2-dmg lives in
  `projectile.gd` (was a non-canonical dmg-4 generic boss loop). HP corrected
  to dl_HP[hp_idx] (ver1 16 / ver2 20) so each reflect drops one HP-bar unit.
  react_sword=255 reconciled in a code comment (the sword-collide is never
  invoked on Carock). **4b ver-2 (EastA_077 PENDANT):** dark-red outline;
  ATK_2 descending flame-wall sweep (Flame1 every 8f, 32px spacing, float_tmr
  32 hover, dur 208, cues 152/40/16/176) + ATK_3 telegraphed ground columns
  (14-col dg_Attack3 x-table, random 2-col safe gap, spr_Flame_Small_1a blink
  → real Flame1 pillars, 3A 256 / 3B 160). Flames reuse `Projectile.make("flame1")`
  (float_tmr added to projectile.gd). SPRITE_FORWARD art pulled via
  extract_sprites.py. Both seal clean (PalcD_025 arena_x=392 / EastA_077
  arena_x=512); 18 probe_enemy_ai pins (`crk_`). Research =
  `notes/unported_mechanics/RESEARCH_CAROCK.md`.
  **DEFERRED remainders (minor, cosmetic):** (1) the ver-2 dark-red is a
  self-contained shader stand-in for PAL_MOB_SET3 (remaps the black-outline
  slots to #7C0800), not the full scene mob-set override — restore if the exact
  arena palette matters. (2) ATK_2/ATK_3 mid-fight flicker (`update_EF11` inside
  the cue windows) is approximated by the 1A/1C fade blink only. (3) ver-2
  death-drift (`Carock_update_2` centring blink) folds into the shared boss
  explosion ceremony rather than the exact drift. (4) SoundWave per-shooter
  attack_level still default (shared with the Phase-1 generic-projectile-tier
  deferral, DEFERRED.md above).
- **Tornado01**: ~~the overworld FLUTE warp animation (warp system
  unported)~~ **SUPERSEDED session 27**: the Tornado01 warp is
  RANDOMIZER-ONLY (`g.Rando_FLUTE_WARPING` gate, `Overworld_Step.gml:277-288`)
  → OUT of scope with the randomizer. The in-scope flute = River-Devil
  banish + Three-Eye-Rock reveal (UNPORTED_MECHANICS_PLAN Phase 7;
  RESEARCH_FLUTE_WARP.md).
- **LockedDoor_2b switch buttons**: ~~ride the ver-2 SwitchA link mechanic~~
  **SUPERSEDED session 27 — wrong attribution**: Challenge_SwitchA has 0
  quest-1 spawns (dead content). The ver-2 LoDoA doors (9 quest-1 rows)
  unlock via their OWN `switch_side` position gate from `_Side1/_Side2`
  extras (`LockedDoor_init2:24`, `_update:86`); button art SPR_3A=714.
  **SHIPPED UNPORTED_MECHANICS Phase 6 (2026-07-10)**: `locked_door.gd`
  ver-2 path — `apply_extras` (`_SideN`&3 / `_RespawnNN` decode), key-free
  grounded side-gated unlock (`LockedDoor_update:86`), spr_Locked_Door_2b
  buttons ±12px at +16 while closed (`LockedDoor_draw:9-19`; art pulled via
  extract_sprites.py), respawn-type persistence (0 = permanent latch,
  1 = session-only). ld2_ pins in probe_palace.
- **Challenge_IntermittentPlatformSequence** (2 spawns — EastA_109 ver3 +
  WestA_071 ver2): **SHIPPED (Phase 2, 2026-07-09)** as
  `godot/scripts/challenge_intermittent.gd` (class ChallengeIntermittent) —
  5-state per-platform wave, _CASE=3 cadence 24/24/144, writes value 1 into the
  shared solid grid at FULL / clears at ANIM_OUT, PC-edge restart flip, HIDDEN1
  dark gate, large-room rm_row0 shift, Platform_Rock_01a/b/c art (589/590/591).
  **CORRECTION**: ver 3 = **11** platforms (case 3), not 12 — the research doc's
  "12" was the dead case-1 test table (confirmed vs extracted/ + ZALiA-src).
- **ElevatorB body** (spr_Elevator_3a_WRB): needs the ElevatorB kind threaded
  through elevator.gd (1-line art swap once it exists).
  **SUPERSEDED 2026-12-20:** nothing is owed. ElevatorB (obj 197) is
  unreachable content: zero data_spawn rows, and its only creator
  `TogglingPathDirectionB_init2:49` (obj 271) is never spawned (this file's
  ElevatorB auto-ferry row, round 7).
- ~~**Pushable statue variants** (Statue_4a/5a/5b/7a/8a): GM room-editor
  instance sprite overrides; the port spawn data carries no sprite field.~~
  **CLOSED session 27 — dead content**: no PushA row anywhere carries a
  sprite extra; the sprite is ver-only (4b ver1/2, 4d ver3); Statue_4a/5a/…
  appear ONLY in the init2 hitbox guard, never assigned; the build has no
  room-editor instance overrides at all (11 bare .room.gmx frames, all
  spawns via data_spawn). RESEARCH_SECRETS_TRIGGERS.md §6. Do not re-open.
- **Fountain_Water_1a_1/1b_1, Switch_part_1a_1/5a, Spike_ball 1a/1b/2b/3a-c,
  Chain_link_01a (SpTrC), EnergyBall_1a/1b + Spike_ball_4a (SpikeBall1),
  Block03, ItemContainer_Piece_HP_1a, Drop1**: owning objects/vers have zero
  quest-1 spawns.
  **SUPERSEDED 2026-12-20 for Chain_link_01a (SpTrC):** SpTrC DOES spawn —
  38 `data_spin_trap` rows across rm_data_init_* (`grep -c data_spin_trap`
  totals 38), extracted and ported in W2-A `c556111` (scripts/spin_trap.gd,
  which draws spr_Chain_link_01a, spin_trap.gd:33). The rest of this list was
  not re-verified.
- DEAD: Placement sprites (Barba/Gooma/Thunderbird), Column_top1 +
  PillarHead01b + Moblin_Hgh_* (gmx editor defaults), Spike_ball_Spikes_1b/1c
  (Magnot SPIKES_B/C assigned never drawn), Moai_mouth_* (cutscene backlog).

## Audio (W2 audio lane, session 28, 2026-07-10 — spec notes/unported_mechanics/RESEARCH_AUDIO.md)
SHIPPED: scripts/extract_sounds.py (audio_themes.json is script-owned now, 89
Default rows; the 22 missing Default-set files shipped exactly per the research
prediction; notes/SOUND_GAP_REPORT.md); extract_music.py mus0/dungeon_num fix
(PalcA..H → _Dungeon1.._Dungeon8; PalcZ mini-palace off battle music) + the
`var _theme` regex + CODE_TRIGGERED boss/ContinueSave themes; GameAudio
keepalive/fire_request+fire_tick/low_hp_tick mechanisms (GM never stream-loops
SFX — Audio_update_1:9-37, aud_play_fairy1, update_low_hp_sound); one-instance-
per-asset SFX restart in play() (aud_play_sound.gml:45-49); _GannonLaugh +
challenge_secret raw-key fixes; _Encounter_Leave, _StabItem/_GetItem02 pickup
sounds, fairy/rescue keepalive; 19 aud_ pins in probe_services.

- [~] **Fire-crackle call sites in files other waves own** — PARTIAL
  (Batch 1, 2026-07-10): ~~torch walk-by/lit tick (`TorchA_update.gml:55,64`)~~
  **WIRED Batch 1** (torch.gd fire_request on the GM cadence, b1_ pins).
  ~~STILL OPEN (one-liners in projectile.gd's flame kinds + future systems)~~
  **ALL WIRED R7 (2026-07-17, R7_BURNABLES_PLAN §3)**: Fireball1 crackles only
  at ver 2 = the Ache apex shot (`update_Fireball1.gml:3` + Ache_init2:13;
  Fireball2 is NEVER SPAWNED in shipped data — its :3 crackle is dead data,
  nothing owed); Flame1 while `timer >= 56` (`update_Flame1.gml:1-4`);
  Flame2 ver-1 landed while `counter >= 32` (`update_Flame2.gml:20-23`; the
  :6 Launch_timer parked phase doesn't exist in the port's flame2v1 — spawns
  launched); burnables (`BurnableMgr_update_1a.gml:36` in TileWorld.ignite);
  **SUPERSEDED 2026-12-20 (the Fireball2 clause above):** Fireball2 IS
  spawned — obj 237 = "Fireball2" (GameObjectData_Create.gml:1424-1426) is
  Barba's and Thunderbird's `projectile_OBJ` (Barba_init2.gml:16,
  Thunderbird_init2.gml:4). Its crackle (`update_Fireball2.gml:1-4`, ver 1
  and 3) is live and wired (projectile.gd "fireball2"/"fireball2v3" branch,
  `GameAudio.fire_request()`).
  the sliding pushable (`Pushable_update.gml:166` + the :167-170
  _ElevatorMove RE-TRIGGER loop, replacing the port's one-shot latch).
  r7_ pins in probe_enemy_ai.
  ~~PC fire projectile roll~~ **WIRED W3 polish-B** (`update_pc_proj.gml:36` →
  player_flame.gd tick; the SPAWN-frame request was already in main.gd
  `_fire_flame`).
- [x] ~~**Boomerang whirl call site** (`update_Boomerang.gml:4-9`: keepalive
  `_Boomerang` on odd `g.counter1` frames while flying) — the boomerang lives in
  **projectile.gd** (not a polish-B file; reported to the W3 leader). Exact
  patch: in `Projectile.tick` "boomerang" branch, before the phase logic:
  `if Engine.get_physics_frames() & 1: GameAudio.keepalive("_Boomerang", self)`
  (skip while `reflected` — GM gates on `byte_dir(hspd) != facing_dir`).
  Mechanism = `GameAudio.keepalive`.~~ **VERIFIED SHIPPED session 28 (hygiene pass
  2026-07-10)**: the leader applied the patch — `projectile.gd:203-207` "boomerang"
  branch runs `GameAudio.keepalive("_Boomerang", self)` gated on not-reflected
  (update_Boomerang.gml:4-9, "W3 audio handoff"). DUPLICATE of the ticked entry
  §Enemies/spawners.
- [x] ~~**Boss music themes**~~ **CLOSED W7 (2026-07-10)** — `BossDirector.
  battle_theme` SHIPPED W3 polish-B (default `_Boss01` = Boss_init_1.gml:43),
  `_ShadowBoss01` wired (boss_shadowlonk.gd), and the Ganon trio is complete:
  `_Ganon1` at PRE_BATTLE (W5), `_Ganon2` at INTRO2's battle start (W6),
  `_Ganon3` = mus_Ganon_Battle1_Intro→Body at INTRO3 (W7, boss_ganon3.gd;
  Ganon3_init1.gml:192 + Audio_Create:1945-1948). `_ThunderBird` has NO
  Default row — GM falls back to `_Boss01` (Audio_update_2.gml:19-29); the
  port is correct by accident, don't change.
- [x] ~~**Boss roar** `Audio.SND_BOSS_ROAR`~~ **PREMISE CORRECTED, closed W3
  polish-B (2026-07-10)**: `Boss_Roar_update.gml:4` exits unless `g.mod_BossRoar`
  — and the shipped default is **0** (`init_mod_control_props.gml:452-453`:
  `mod_BossRoar = 0; // 0: OG. No roar.` with the `= 1` line COMMENTED OUT).
  The regular bosses NEVER roar in the shipped game — nothing to wire.
  EXCEPTION: **Ganon3** roars unconditionally via its own RoarDelay_timer
  (`Ganon3_update.gml:12-21`, no mod gate) — **WIRED W7 (2026-07-10)**:
  boss_ganon3.gd plays snd_Z1_Boss_Roar_1a.wav at RoarDelay 0 (13f arm at
  Attack1 INIT, $100+irandom(4)<<6 cooldown re-triggers while the pool
  lasts) and tracks the stream length for the draw preset-3 "roaring" gate.
- [x] ~~**Blooby step** raw `Audio.SND_STEP_1A`~~ **WIRED W3 polish-B
  (2026-07-10)**: `GameAudio.play_file("snd_Z1_Step_1a.wav")` (new raw-id play
  helper, same pool + one-per-asset restart as play()) as the third layer at
  the enemy_bumper.gd react site (`Blooby_update.gml:157-159` plays the trio
  on any `_reacted`).
- [x] ~~**`_ContinueSave` music at the death CONTINUE/SAVE screen**
  (`Audio_Room_Start.gml:28-31`; music.json row + file SHIPPED) — caller
  belongs in ui/death_screen.gd (W4 title lane owns the death/continue flow).~~
  **WIRED W4 (2026-07-10)**: `death_screen._enter_continue_save` →
  `main._play_music("_ContinueSave")`; CONTINUE stops the group before
  NextLife (`ContinueSaveScreen_step.gml:42-52`).
- [x] ~~**`_FallScene_Sound` + music stop on falling-scene transitions**
  (`update_change_room.gml:120-123`) — lands with W3's fall scenes.~~ **VERIFIED
  SHIPPED W3 (hygiene pass 2026-07-10)**: it landed with W3's fall scenes as the
  §Overworld fall-scene entry claims — `main.gd:_start_fall_scene()` does
  `music_player.stop()` (:2016) then `Svc.audio.play("_FallScene_Sound")` (:2018),
  gated by the FallScene exit bits. (This reconciles the §Overworld "music-stop +
  `_FallScene_Sound`" SHIPPED note with this once-open Audio row.)
- [x] ~~**Spell-cast chord (combo 16)**~~ **SHIPPED Batch 2 (2026-07-10)**: GM
  gates the chord on the THUNDER bit — `cast_spell.gml:71-74` runs
  `aud_play_combo1(16)` only `if (_SPELL_CAST & 128)`, layering raw snd_Boomerang_1a
  (id 45) + snd_Strike_Enemy_1a (id 42) OVER `_Cast_Spell` (`aud_play_combo1.gml`
  case 16). `main.gd:_cast_spell` captures the cast bit and plays `_Boomerang` +
  `_StrikeEnemy` after `_Cast_Spell` when `cast_bit & 128`. Reconciled the
  mislabeled stand-in: `_thunder_strike` no longer plays `_StrikeEnemy` — the
  THUNDER effect itself is silent (`update_spell_effects.gml:9-60` despawns +
  damages with no sound; the chord belongs to the cast site). probe_ui b2_ pins
  the components (ids 45/42) + their SFX classification.
- [x] ~~**Jingle stop/restart-music semantics**~~ **SHIPPED Batch 2 (2026-07-10)**:
  `GameAudio.is_jingle(theme)` classifies by GM's audio group (mus_* file = music
  group 1, `aud_play_sound.gml:25` sound_is_audio_group); `GameAudio.play` routes
  any jingle to `GameAudio.jingle_cb` = `Main.play_jingle`, which stops the room
  music (audio_group_stop_all(1), :31), plays the jingle as the sole music stream,
  and restarts the room BODY on `finished` (`_resume_room_body` — body only, GM
  Audio_update_2:38-56 resumes post-intro since Intro_CanPlay was spent on room
  entry). Routing is AUTOMATIC by theme classification, so every call site (item
  pickups, `_LevelUp`, `_GetSpell`, `_SaveGame`, `_Fanfare`, `_PlaceCrystal`, ...)
  inherits it with no per-site edits. probe_ui b2_ pins is_jingle for all 8 jingles
  + SFX + the routing; soak TownA_075 (walk into the _MAGIC hold item) fired the
  `_GetItem01` jingle path clean.
- [x] ~~**Intro re-arming (`_Intro_CanPlay`)**~~ SHIPPED Batch 2 (2026-07-10). **SUPERSEDED 2026-12-24** (bug sweep,
  C041): it held that only the towns needed tracking, that palaces, bosses and houses replayed rightly at every
  change of theme, and that a town re-arms on any theme change. The next entry has the rule of the original.
- [x] **Which intros are heard (`<theme>_Intro_CanPlay`)**. A theme's intro is heard once; only the
  start of a room makes it ready again (Audio_Room_Start.gml:173-304, `main.gd._rearm_intros`):
  the towns' in any room without a town number, the palaces' in any room without a palace number, both on
  the overworld, the title, file select and CONTINUE/SAVE; the boss, battle, house, basement and credits
  themes whenever another theme plays; all six overworld themes at file select and CONTINUE/SAVE
  (:187-195). The chain :197-220 is one else-if: outside Death Mountain it readies only Death Mountain's
  intro, inside it only Maze Island's; its later arms, `_Overworld_Standard`'s at :219 among them, are never
  reached. So the common overworld intro is heard once per file start or CONTINUE. A boss battle leaves the
  room's theme alone (Boss_play_battle_music.gml): afterwards the palace goes on without its intro. After a
  death the theme starts afresh, without the intro in a town or palace (rmB_Death readies neither, :221-244).
  Checks: probe_ui b2_, probe_overworld part 2 mus_.
- [x] ~~**`_FileSelect` file deferred copy** — the registry row is live
  (mus_Broomietunes_FileSelect01.ogg, Audio_Create.gml:2033-2039 guarded
  `asset_get_index` default) but the file intentionally not shipped until the
  W4 FileSelect UI exists (extract_sounds.py DEFER_COPY; keeps the extractor
  run at the research doc's exact 22-file prediction).~~ **SHIPPED W4
  (2026-07-10)**: the file rides extract_music.py's CODE_TRIGGERED list
  (`_Title` + `_FileSelect` added; music.json +2 theme rows, diff-gated) into
  assets/music/ — main plays it via `_play_music("_FileSelect")`.
  extract_sounds.py's DEFER_COPY stays as-is so the SFX pipeline doesn't ship
  a duplicate into assets/sounds/.
- [x] ~~**Hylian-translation dialogue chord** — PREMISE CORRECTION: GM's normal
  page advance is SILENT; `aud_play_AdvanceDialogue` (_WalkWater02 +
  _CursorSpellMenu ×2) has exactly ONE caller: the Book-of-Mudora Hylian-text
  translation beat. The port renders no Hylian text, so there is no call site
  yet. Wire the chord WITH the Hylian font mechanic, not on page advance.~~
  **SHIPPED residue R2 (2026-07-10)** with the tablet Hylian mechanic:
  dialogue_box.gd end-of-dialogue advance beat (`update_Dialogue.gml` ZALiA-src
  :694-702 — BOOK + unread → `HylianText_read`, `aud_play_AdvanceDialogue`
  chord, `timer=$20`, re-construct as ver B); resets per open
  (`update_Dialogue:87`, `NPC_C_update:24`).
- [x] ~~**Fire crackle pauses during dialogue**~~ **SHIPPED Batch 2 (2026-07-10)**
  (service-side hold): the DEFERRED title had it backwards — GM does NOT pause the
  crackle. `Audio_update` runs at `g_Step:28`, ABOVE the dialogue/gameplay dispatch
  at `:56`, and a box freezes only the PC (pc_lock), so lit torches keep requesting
  and `Audio_update_1:9-35` keeps the crackle alive. The port's dialogue branch
  skips the world tick (torches can't request), so `GameAudio.fire_hold()` now
  re-asserts last frame's request in the dialogue branch of `_tick_side_scroll`
  (before the fire service at the `_physics_process` tail) — the crackle continues
  through a box; a torchless box stays silent (no-op when nothing was crackling).
  `_fire_last` records the serviced request each `fire_tick`. probe_ui b2_ pins the
  hold and the no-op. (Approximation: the hold re-asserts the steady state; a torch
  igniting exactly as a box opens is an untracked edge — the common lit-torch case
  is exact. The pause-MENU freeze still stops the crackle, matching the low_hp
  precedent. Request side (torch.gd) is Batch 1's; this is the gate only.)
- [x] ~~**Per-area overworld themes**~~ **SHIPPED Batch 2 (2026-07-10)**: ported
  GM's area→theme ladder (Audio_Room_Start:65-88) as `Main.ow_theme_for_area` —
  substring match on the dg_AreaNames name at Link's OW cell: DEATH MOUNTAIN →
  `_Overworld_DeathMountain`, MAZE ISLAND, VALLEY OF DEATH, DRAGMIRE, MAKARRHA,
  else `_Overworld_Standard`. `main.gd._set_ow_music` applies it at OW ENTRY
  (`_enter_ow_mode` = GM's Audio_Room_Start entry pick) and keeps it until he leaves the
  overworld (**SUPERSEDED 2026-12-24**: it used to pick again at every step; the original chooses only when the
  overworld starts, Audio_Room_Start.gml:22, 63-89, and a flute warp into another area starts no room). extract_music.py CODE_TRIGGERED now emits all 6
  `_Overworld_*` rows into music.json (+3 diff over the 3 room-referenced ones, 0
  files copied — all share `mus_Overworld_Body_1a.ogg`, already shipped). `_play_music`
  gained a same-file guard so the switch swaps only the theme string without
  restarting the identical body (inaudible on the Default set; correct for alt sets,
  Options Phase G). **Finding:** a full OW-grid scan shows EVERY area/theme boundary
  coincides with a scene transition (exit cell) — ZERO exit-free straight-line
  mid-walk crossings exist — so the theme is in practice selected at OW ENTRY
  (exactly GM's model). (SUPERSEDED: that a per-tick re-pick is harmless; it fired on a flute warp.) probe_overworld b2_ pins the ladder + dg_AreaNames data
  + all-6-in-music.json; soak spawning inside DEATH MOUNTAIN (owcell 46,183) fired
  `_Overworld_Standard → _Overworld_DeathMountain` at entry with no scene change.

## GameEnd / credits (W8, 2026-07-10)
- [x] ~~**GameEnd quest-2 branches**~~ **CLOSED session 39 (#205)**: the RPLY 2ND-QUEST save init was ALREADY SHIPPED (#198 cutscene_gameend_1b.gd RPLY_1A -> SaveGame.quest2_rollover; this row was half-stale); SB2's bottle-of-blood fill shipped with #205 S1; NEW rollover riders (#205 S4): the hint-recorder clear + `_Found_Hint` sidecar scrub (GameEnd_1B_update.gml:486-506). GM's `game_completed_count++` stays untracked (no in-game reader the port surfaces — restore: a stats surface). Original row: SB2's bottle-of-blood fill (`Cutscene_ShadowBoss_2_update.gml:239-460,462-483`) and RPLY's 2ND-QUEST save init (`GameEnd_1B_update.gml:443-561` — `init_new_save_file(file,2)`, stat carryover, `game_completed_count++`); START currently behaves like SELECT at the credits tableau. Restore condition: quest-2-lite.
- [x] ~~**Cutscene_ShadowBoss_1 pre-fight intro**~~ **SHIPPED (SB1_PREFIGHT_INTRO_PLAN, 2026-07-16)**: obj 285 ported verbatim as cutscene_shadowboss1.gd (room-keyed `_PalcG_36`, self-frees when already defeated exactly like init:20-34): camera latch at ARENA_X 512 once viewXC reaches it + grounded PC lock (update:25-47); keeper pre-fight presence w/ the tri_can_draw=1 pedestal triforce (NPC_A_udp:19-26) + talk lockout (sub_state forced 1) + the part-1 flicker (solid>=192 / odd-blink 80..191 / gone <80, anim frozen in the window); moulding flash 64 + `BackgroundColor_scene = C_MGN3` #3816AD ($AD1638 BGR, p_init:70) via the new main backdrop_override (the flash-restore target, so mid-duel casts restore the violet like GM); the BGR BLACKOUT (build_pal C_BLK1 x8 over the boss slot + every BGR palette, update:102-115) = every scene ShaderMaterial c_to -> #010101 + a black boss-material clone (BLU stun strobe untouched), snapshot-restored when the node frees on the next populate (GM rebuilds palettes at room init — proven by the death-re-entry soak replaying the full intro); the leap OUT of Link (timer 128: pc.x ground, facing -1, vspd 252, hspd 19, DAMAGE pose, updateX+updateY2(60,4) to yb>=GROUND_Y, land timer 113) then the CROUCH wait, battle music at timer 1, release to the duel (boss `cutscene_wait` seam = GM sub_state 0/1/2; director jumps to DUEL + view_locked — no seal, GM has no gates here). 12 sb1_ pins; suite 7/7; PalcG_064 soaks: full intro ladder, death-re-entry replay, and kill->SB2 ceremony->forced exit to _WestA_00 all clean.
- [x] ~~**Credits text palette ladders ride the face slot**~~ **SHIPPED (COSMETIC_RESIDUE §C3.1, 2026-07-11)**: spr_Font1 glyphs = 2 index colors (WHITE=slot0 body, BLUE=slot2 drop-shadow; draw_text_ under pal_swap_set) — the port had DROPPED the shadow pixels entirely. UIFont.draw_2slot + the baked shadow atlas (assets/ui/spr_Font1_shadow.png, scripts/extract_font_shadow.py) restore the GM credits ladders exactly (title PNK4→PNK3→PNK2→WHT1 / shadow PNK4×3→PNK3; names BLU4→VLT3→VLT2→WHT1 / shadow BLU4×3→VLT3; staff WHT1/GRY3; THE END + clear label WHT1/VLT3 — GameEnd_1B_init:55-79/update:306-407). 7 probe_ui pins; 14000f credits soak clean. Census: credits = GM's only temporal text ladders.
- [x] ~~**Game-wide GUI text misses the VLT3 drop-shadow (C3.1 finding, 2026-07-11)**~~ **SHIPPED (STAT_UNITS_AND_SHADOW §A, 2026-07-12)**: `UIFont.draw()` now lays the recovered shadow slice (VLT3 `#2038EC` = PI_GUI1 slot2, p_init.gml:747) under every 8x8 glyph via the C3.1 shadow atlas — layout-neutral (the mask carries pixels at their original in-glyph positions; same advance), so all 39 `UIFont.draw()` sites (HUD, dialogue, pause, level-up, cast flashes) inherit it. `draw_small` (options 6x6) stays flat — spr_Font2/3 measured single-tone white, GM never shadows them. `shadow_enabled` toggle (default on). probe_ui shd_ pins; suite 7/7 + soaks. **Playtest: check dialogue/HUD/pause legibility.**
- [x] ~~**HP/MP were a 16/container port scale vs GM's 32 — player half as durable as the damage table assumes**~~ **SHIPPED (STAT_UNITS_AND_SHADOW §B, 2026-07-12)**: combat.json `enemy_damage` is the GM 32-scale table applied raw (row4 col0 = 96), but the port ran 16/container (`HP_MAX 64`), so a tier-4 hit at level 1 was near-instant death. Converted to GM units: `get_stat_max = (cont_pieces div CONT_PIECE_PER(3)) * 32`, start CONT_MIN(3) containers = 9 pieces = **96 HP/MP**, cap CONT_MAX(9) = **288**; `_HEART`/`_MAGIC` items are now ONE PIECE each (3 = +1 container), not whole containers — the old port model gave 3x the max HP the spawn tables intend. Central `Player.update_stat_restore()` (update_stat_restore.gml verbatim: gradual +2/parity HP/MP timer refills + PENDANT `items&16384` passive MP trickle + `_CursorSpellMenu` keepalive) runs in the gameplay tick; LIFE spell now seeds `StatRestore_timer_hp += 48` gradual (was instant `hp+32`); jar seeds gradual +16; HUD `HP_PER_CELL` 32; save persists `cont_pieces_hp/mp` (pre-conversion saves derive `(old_max/16)*3` clamped [9,27]); NewKasuto gate = GM `cont_cnt_mp() >= 8`. **Divergences kept**: start 96 (up from 64, GM CONT_MIN); crystal ceremony stays an instant full-heal (save checkpoint); large jars (ver 1/4) still flat +16 (ItemPickup carries no ver). probe_player sr_ pins; suite 7/7 + soaks. **Playtest: HP feels tougher / GM-durable; watch container-piece pacing.**
- [x] ~~**Quest clock**~~ runs on real time as in GM (`main.gd`, `update_QuestTimer.gml`).
- [x] ~~**SB2 POST_BATTLE1 boss-palette grey rewrite skipped**~~ **CONSUMED session 39 (#205 S1)** — the rewrite's only consumer is the quest-2 hologram body, now drawn with the GREY build_pal material (holo_mat). Original row: — no quest-1 consumer (the boss is despawned, `ShadowBoss_update.gml:39-44`); quest-2 hologram only (`:41-43`).
- [x] ~~**W8 extraction riders**~~ **ALL 3 FIXED — L2 (2026-07-10, Opus; diffs matched predictions exactly, suite 7/7)**: (1) tile ownership was a GENERAL file-sort "first wins" bug — the fix (owner = area-matching room, mid-stream transfer, split-family carry untouched) flipped **10 cross-area tiles** (full census in the L2 report; music delta = exactly the one WestA_000 row `_Basement01`→`_Overworld_Standard`; 20 spawn relocations, zero lost, total 4609); (2) `_WestA_3B00` x/spawn_x 30/31→**62/63** — the ev() assignment handler skipped `clm3 = (x0 - (sprite_get_width(...)>>1))>>3` (West_A:1211); ev() now folds sprite_get_width/height via a sprite-dim table; (3) `_WestA_3B` L/R gotos were NOT GM-null — West_A:1215-1217 authors them via string_copy/string_length (now folded) → **`_WestA_0010`/`_WestA_0020`** (North Palace). 4 l2_ lock-pins in probe_palace (leader-applied).
- [x] ~~**Extractor ev() same-bug residue (from L2, 2026-07-10)**~~ **SHIPPED session 30 (2026-07-12)** — full census of every skipped call-assignment in rm_data_init, then four extract_spawns.py folds: (1) **global sprite handles** `sprite_get_*(g.Ganon1_SPRITE1)` via G_INT (g_Create int assignments) + **sprites_order.txt** — KEY FINDING: sprites.json ARRAY ORDER IS NOT THE GM SPRITE-ID SPACE (its [624] = spr_SpellItem01; the order file's 624 = spr_Moai_1a 64×136, matching ZALiA-src g_Create.gml:3337 and the mask-529 pins) → the Ganon1 arena spawn (obj 37, PalcH_064) x/y −768/512 → **224/376** GM-true ((clm1−4)<<3, (rows0−17)<<3); (2) **sign_(cond)** (GM sign_.gml: >0→1 else −1, comparisons via ev_cond) → `_EastA_3A00` middle-exit return col 0 → **50** (East_A:973); (3) **viewW()/viewH() fold in ev()** + (4) an `_AgroDistance` named-extras branch (MUST precede `_Distance` — substring trap) → the 7 MazIs_145/146 **Snaraa spawns regain agro_distance 456** (hex_str(viewW()−24,4), Snaraa_init2:26-36) and enemy_snaraa.gd now consumes the override (was const 192). Regen diff-gate = EXACTLY those 4 sites; suite 7/7. (Historical: L2 fixed the two `_WestA_3B` shapes; the abs() exit-height cluster shipped 2026-07-11 — 6 exit-h rows, all recorded in git/plan history.) REMAINING unresolvable-by-design: the dm_TILE_DEPTH `_Depth` extras (next entry) and the Town backside / GameEnd dm_rm runtime lookups (already handled by their own riders).
- [x] ~~**SpikeTrapD `_Depth` extra unresolved**~~ **RESOLVED + FOLDED (HYGIENE_IRKN_SPIKED_PLAN, 2026-07-16)**: dm_TILE_DEPTH is a CONSTANT registry (dl_TILE_DEPTHS literals g_Create:777-793 + the naming loop :808-856; GML truthiness > 0.5 sends the negative depths to the FG branch) → **BG03 = 160**, cross-checked by the author's own hardcoded `_Trigger_Depth160` (MazIs_A_2:1053). extract_spawns.py gained the DM_TILE_DEPTH ev() fold; regen diff-gate = EXACTLY the **17 obj-209 rows in MazIs_161(1)/162(6)/168(6)/169(4)** gaining `_Depth160` + `depth:160` (replacing None/stale-var extras) — not "6 rooms", the old census over-counted. Port: spike_trap_d.z_for_gm_depth maps GM GO_depth_init(160+1)=161 into the scene z ladder via the layer-name depth tags → the MazIs floor spikes now draw OVER the back-wall/window layers but BEHIND the BG02 front-wall/floor art (z 1 in the 161 stack), so the retracted shafts hide and "emerge" like GM; non-authored spikes keep z 30. 6 sd_ pins; MazIs_161/162/168 soaks clean.
- [x] ~~**dungeon_maps.json is STALE vs spawns.json**~~ **REGENERATED session 30 (2026-07-12)**: diff = exactly the predicted PalcG/PalcH entrance drift — PalcG GAINS the two PalcG_064 (ShadowLonk connector) entrances on pages 5/7 (revived by the mega-slate Great-Palace fix + the L2 tile-ownership rider) and PalcH DROPS the bogus `PalcH_255` page-2 duplicate (an artifact of the pre-L2 ev() x0 bug). Suite 7/7 incl. the MAP-tab pins. Eyeball: Great Palace map page should now mark the connector doors.
- NOTE (leader decision): W8's optional patch B (in-boss defeat-key write in boss_shadowlonk.gd) NOT adopted — `main.record_kill`'s guarded `_PalcG_36` block already writes `_File_Quest01_Defeated__PalcG_36_PRXM00`; one write site is enough.

## Playtest R1 residuals (2026-07-11, from the 7-defect fix round)
- [x] ~~Projectile shield-disintegrate flash~~ **SHIPPED session 30 (2026-07-12)**: shared `Projectile.start_disint(seed)` — GM state_EXPLODE (Projectile_step.gml:14-40, +1/frame to the 256 wrap, sprites 361/362 spr_Projectile_Disintegrate1/2 alternating on &8). Routed: shield disint seed 242 (+ the GM set_xy y−2), bullet1-on-terrain 244 (update_Bullet1:3), SpikeBall explosion 242 (SpikeBall1_update:29). 3 dz_ pins; the correction of the +2/f note: +2 is the PC beam; GOC shots run +1 = 12-16 frames.
- [x] ~~LockedDoor open spark~~ **SHIPPED session 30 (2026-07-12)**: `Projectile.spark(xl, yt+16-3)` (the GOC-229 straight-into-EXPLODE idiom, counter 240 — LockedDoor_update:7-14) spawned by locked_door.gd at ceremony end; rides the enemy pump. Pinned (spark seed 240 + exact 16-frame life).
- [x] ~~Fencer guard cadence~~ **CLOSED session 30 (2026-07-12, verify-then-act)**: the entry was STALE — every LIVE fencer guard already updates GM-exactly on the PC's ATTACK press (Geru duel enemy_walker:901 = Geru_update:74-76 `Attack_pressed && rand&3` + the airborne height-track :120; IrKn `_irkn_shield` = IronKnuckle_update_ShieldHB_idx; Stalfos/Fokka enemy_jumper:353-357 = Fokka_update:75-95). The only 8-frame Down-poll left (enemy_walker:449) was DEAD CODE (`fencer && !irkn && !duel` — no family sets fencer alone) — deleted. No behavioral change; suite 7/7.
- NOTE (GM-TRUE finding, user-facing): the BASIC shield does NOT block axes/bolos/maces in GM (react_shield PSa5 = conditional on the _SHIELD item bit 4096 or REFLECT); bullets/rocks/enemy beams block always (PSa2); boomerang/spear/rock2/energyball BOUNCE. The t7 R2-D11 "authored items keep data position" ruling is SUPERSEDED (Item_update_vertical applies gravity to everything but RFAIRY).

## Port audit 2026-12-20 (Waves R / 3 / 4-H3) — open gaps and defects
Sources: PORT_HANDOFF.md §4f (P-rows), §4g (Q-rows), Wave 4 H3 soaks. Each
row: what GM does, what the port does, restore condition.
- [x] ~~**Ganon2 anchor ignores rm_row0**~~ **FIXED H3**: GROUND_Y =
  get_ground_y(rm_w_, (rm_row0<<3)+128, 1, (rm_row0+27)<<3) via the faithful
  GameObj.get_ground_y (start-in-solid latch), rm_row0 = rm_rows-32
  (Ganon2_init2.gml:8, g_Room_Start.gml:333); LEFT_WALL_XR probes moved to
  rm_row0 (:10-12) through TileWorld.find_row_solid/find_clm_solid (ports of
  find_rc_solid.gml, camera-grid clipped). Same rm_row0 fix in Ganon3
  (init2:2, arena walls :8-11) and get_ground_y in Ganon1 (init2:8). Live
  chain soak: Ganon2 hp 0 (f16736), cameo, PalcH_255. Real PalcH_032:
  LEFT_WALL_XR = 40 (wall cols 0-4), same value as the old row-0 probes.
- [ ] **Ganon2 soak kill lands off-room (automation only)** — GM has NO x
  bound on his advance (Ganon2_update_battle.gml:5-17 steps x-1 per hspd_sub
  overflow while hp > 0); LEFT_WALL_XR only grades the crush (:228-247: full
  get_stat_max("_Heart") when the pinning solid is left of it, so a real PC
  dies at the true wall). Under --god he keeps walking (x -2683 at the kill).
  Hits still land off-room because :250-256 set_xy's the PC to his left edge
  each tick with no solid check, before the crystal test (:218+); the port's
  room clamp (main.gd _clamp_player) puts the PC back at x 0 later in the
  frame, so the logs show pc=(0,440). The soak driver stand-stabs only slot 3
  (crystal y 448); slot 2 (y 400) needs PC yt <= 396 (ground-jump apex is
  yt 405), so a player reaches it from the 6-tall stab blocks at clm 33/57/97,
  and slot 1 (y 328) from the floating row-44 blocks. Restore: a soak driver
  that climbs the blocks so the kill lands before the wall. Not a port
  deviation; whether GM's own room-edge handling also keeps the PC at x 0 is
  unverified.
- [x] ~~**Ganon1 squeezed-below push**~~ **FIXED H3**: min of
  get_ground_y(csBtm1X/csBtm2X, yb, 1, csBtmNY) - hh_ + 1
  (Ganon1_update.gml:387-392), clamped in GM order. NOTE — GM `clamp(v, lo,
  hi)` is `if (v < lo) v = lo; if (v > hi) v = hi;` (GameMaker HTML5 runner
  Function_Maths.js), so when lo > hi the HIGH bound wins; Godot `clampi`
  returns lo. Any port `clampi` whose bounds can cross needs
  `mini(maxi(v, lo), hi)` (Ganon1 squeeze now does; others unaudited).
- [x] ~~**Barba pit model**~~ **FIXED H3**: dg_PITS from find_clm_solid runs
  on _ROW (Barba_init2.gml:46-71; PalcF_033 → 5 pits [160,32] [256,48]
  [352,32] [432,48] [576,32]), Liquid_YT (:72-84), YT_HIDE/Attack1_Y
  (:15,:29); HIDE pick Pit_idx inner/outer + PC-side edge X
  (Barba_update.gml:30-55); integer RISE y-=3 (:56-66), ATTACK bob (:74-84),
  DECEND y+=2 then HIDE timer 96 (:239-258; the port's 50+randi(40) was
  invented); ATTACK3 tokens use div/round_ exactly (:246-250).
- [x] ~~**randi() at the named boss sites**~~ **FIXED H3**: Barba (all),
  Ganon2 crystal/body puffs (Ganon2_update.gml:100,104,167-168 — the body
  puff was also off by one: irandom is inclusive), Ganon3 `_bs_attack1`
  (update_battle:206,215-217,254,257,267-280,334) read the new shared
  core/gm_engine_rng.gd (GM ENGINE RNG: random_set_seed(0) at boot,
  obj_start_Create.gml:23-30; not GM's bit-exact stream).
- [x] ~~**GM engine RNG stream not bit-exact**~~ **DONE 2026-12-24**: the same numbers as the
  original (WELL512a; `seeds_` in probe_services), wired at file start and through the whole
  randomizer. Original row: core/gm_engine_rng.gd
  (`GmEngineRng`: set_seed / irandom / choose / shuffle) stands in for GM's
  engine RNG (irandom, choose, ds_list_shuffle; GM seeds it random_set_seed(0)
  at boot, obj_start_Create.gml:23-30, and random_set_seed(file seed, or 0
  without rando) at file start, FileSelect_Step.gml:93-106,160). Port stream =
  a RandomNumberGenerator seeded 0 by default: same contract (inclusive
  irandom, uniform choose, deterministic per seed), NOT the runner's WELL512
  sequence. Consumers: boss_barba.gd (HIDE Pit_idx + BounceAttack_y_dir
  choose, Attack1 bounce col irandom(2), tokens refresh, ATTACK3 tokens/timer/
  shuffle/irandom(3)), boss_ganon2.gd (crystal + body puffs), boss_ganon3.gd
  `_bs_attack1` (flame dir/hspd/vspd, rebound signs, round-3 speeds, roar
  cooldown). File-start re-seed NOT yet wired: the port's file start is
  ui/file_select.gd `_begin_nextlife` (H2's file). Probes pin range and branch
  structure only, never drawn values. Bit-exact WELL512 (irandom / choose /
  ds_list_shuffle / irandom_range / random_range) is scheduled with the
  randomizer port (user ruling 2026-12-20). Restore: randomizer port
  (RANDOMIZER_PLAN) — runner disassembly of game/ZALiA.exe + check against a
  sequence recorded from the original game; the GmEngineRng interface is the
  seam, so only core/gm_engine_rng.gd changes.
- [x] ~~**randi() left in the four boss files**~~ **DONE Wave 5**.
- [x] ~~**Ganon3 DEFEATED not reached by automation**~~ **REACHED H3** by
  real input: `--scene=PalcH_255 --play --god --quest2 --killboss=60
  --g3align --frames=110000` empties the three skull pools (24 skull hits,
  update_battle:318-323 return 1) at f69832; POST_BATTLE1..EXIT_RM
  (Ganon3_update.gml:136-345, DEV_BattleEnding 2) then the mid-door exit
  sets game_end_state 1 → TRAVEL PalcH_255 → WestA_059 via _WestA_3B00 and
  CutsceneGameEnd1B runs. Also fixed on the way: the slime pool launches the
  skull only at EXACTLY 0 (`if (!col3)`, update_battle_1c.gml:38-39) — the
  port's `<= 0` re-armed Attack1_INIT on every IDLE body hit once negative.
- [x] ~~**MoaiOpenMouth2 (obj 290)**~~ **DONE Wave 5** (`cutscene_moai2.gd`).
- [x] ~~**Cutscene_EnterFromChimney (obj 284)**~~ **DONE Wave 5** (`cutscene_chimney.gd`).
- [x] ~~**Barrier2 quest-2 removal**~~ **DONE Wave 5** (`barrier_wall.gd`).
- [x] ~~**Platform carry: PC only**~~ **DONE Wave 5** (enemies, NPCs and items ride too).
- [x] ~~**D3 HUD outside the shaded/shaken surface**~~ **FIXED Wave 5**: the
  HUD draws in the world under the FX passes (`RenderLayers.HUD`), menus in
  `main._surface_ui`; both move with the shake. No HUD on the overworld, as in
  GM (g_Room_Start.gml:948).
- [x] ~~RockGeru `_Clms` under the randomizer~~ **NOT A GAP (Wave 6)**: GeruB is in no randomizer pool, so it never has a randomized data key.
  Original row: **RockGeru `_Clms` under the randomizer** — `enemy_rockgeru.gd` reads the
  authored columns only; GM also takes a randomized spawn's data key.
- [x] ~~Link hidden in warp states~~ **NOT A GAP (Wave 6)**: `ow_player.gd` already follows Overworld_udp.gml:33; the pause map never reads the warp state.
  Original row: **Link hidden on the pause map in warp states** — only when `Warp_owrc ==
  pcrc`, which needs the randomizer.
- [x] ~~**P3 residue**~~ **DONE Wave 5** (Bagin depth, no other enemies in a fairy encounter).
  A Geldarm that the randomizer streams in: FIXED Wave 6 (177, else 241).
- [x] ~~**P4** `Projectile_udd` palettes and flips~~ **DONE Wave 5**.
- [x] ~~**P5 residue**~~ **DONE Wave 5**: Bubble, BossBot, Helmethead and Rebonack children take a slot.
- [x] ~~**P9** `rand()` callers without their update_idx~~ **DONE Wave 5**.
- [x] ~~**Q6** Rebonack ramp, Thunderbird death ceremony~~ **DONE Wave 5**.
- [x] ~~**Q7 ShadowLonk built at room entry**~~ **FIXED H3**: the
  `_PRXM` row (rm_data_init_Palc_G.gml:1408) streams through
  `_make_stream_boss`; SB1 binds the boss when it qualifies (GM `with
  (BOSS_OBJ)`, Cutscene_ShadowBoss_1_init.gml:5-19). Far-despawn exempt —
  ShadowBoss_update* never calls GOB_update_2.
- [x] ~~**PushA crush scope**~~ **FIXED H3**: `with (Enemy)` only + the
  `max(yb-8, y) >= other.yb` gate (Pushable_update.gml:114-121).
- [x] ~~**D13 data_pit map**~~ **FIXED H3 (no output change)**:
  extract_dungeon_maps.py now parses the 14 Palc `data_pit` rows
  (data_pit.gml:1-2); regenerated dungeon_maps.json is byte-identical.
- NOTE: `_check_exits` blocked every exit while any boss lived; GM blocks
  only side exits while view_lock_boss is set (PC_update_1c.gml:237). Fixed
  H3 (Ganon1's floor victory needs the EXD0 pit).

## Wave 5 review (2026-12-22) — drawing only, no effect on play

- [x] ~~Poses drawn from the state after the update~~ **FIXED Wave 6**: `GameObj.udp()`, called by `vitals_tick()` (update_EF11), stores what the thing is drawn with.
  Original row: An enemy's pose is drawn from the state after its update; GM fixes the pose in
  `update_EF11`, in the middle of it, so some poses show one frame early.
- [x] ~~Moving enemies drawn on their hitbox instead of one step behind it; Ganon3's sky
  strobe ignoring the red flash; one explosion for a tall Geldarm; a room's objects visible
  two frames before `go_spawn_enter_room`~~ FIXED with W5-DIVERGE, third part.
- [x] ~~Randomizer screens on the file select~~ **SHIPPED Wave 6.**
  Original row: Randomizer screens on the file select differ in drawing: the seed as 8 item icons
  (`Rando_draw_seed`), the info panel per file (`FileSelect_draw_savefile_rando_info`), the
  RANDO page layout and the RANDO page of the options menu. They belong to the randomizer
  port (tasks #200-201).
- [ ] Options menu: the rows of GM's developer tools are not there.
- [ ] Controls: one button table for every pad; GM keeps one per pad name (`Input_System.gml`).
- [x] ~~CappA~~ **NOT A GAP (Wave 6)**: no pool, no spawn row and no difficulty names it; GM never places it (g_Create.gml:3430-3530, Rando_init_enemy_data.gml:38).
  Original row: CappA is not ported (only the randomizer places it).
- ~~`_MazIs_B5` and `_MazIs_B6` have right-hand exits to `_MazIs_B7`, a room GM never defines
  (`rm_data_init_MazIs_A.gml:298`, `:314`); nothing to port.~~ SUPERSEDED 2026-12-24: there was something to port. With no
  exit found, GM starts Link at `_WestA_0000` (`g_Room_Start.gml:686-709`), and so does the port now (`_travel_commit`); before,
  the room change began again for ever. The same holds for `_TownA_7910` and `_TownA_7B20`. No way leads to these four exits
  from the start of the game.

## Wave 6 (2026-12-24)

- [x] Taken items and opened doors came back after a load: JSON returns the row numbers as
  floats and `4 in [4.0]` is false. FIXED (`SaveGame._consumed_rows`).
- [x] A defeated Kakusu was stored by room and looked up by tile. FIXED.
- [ ] Saves from before `dolls` was stored: `_old_dolls()` counts the dolls at their authored
  places and misses those the randomizer had moved.
- [ ] New seeds come from Godot's `randi()`, GM's from `randomize()`. Saved seeds are kept.
- [ ] Ganon 2 and Ganon 3: the soak driver cannot finish these fights.
- [x] ~~GM engine RNG (D-7)~~ DONE 2026-12-24. The user decided that a seed of the original builds
  the same world here; `scripts/rando_oracle/README.md` has the proof.
- [ ] Seeds are those of the shipped 1.7.12.0. The newer source `ZALiA-src` makes extra rolls, so
  its seeds build other worlds.
- [ ] GM writes the restyled palace walls as `ds_grid_write` text, the port as JSON: a save file of
  the original cannot be copied over, only its seed and settings.
- [ ] An enemy killed by a shot of Link's dies outside its own step (`player_shot.gd`). In GM
  `GOB_update_2` resolves the shot inside the step, so the enemy also finishes that step: the
  last push, and the short explosion of a Moblin or orange Daira killed while idle
  (Enemy_update_1.gml sets `timer = $18`). A sword kill already does this.
- [ ] Blaze versions 3-5 have no blink (`Blaze_udp.gml`); no room uses them.

## Bug sweep (2026-12-24): what was left as it is
- [ ] **Quit box over a talk, then NO.** The original leaves Link locked with the window gone until the box is opened
  again (update_QuitAppMenu.gml:157 sets gui_state NONE, nothing takes the talk's pc_lock off). The port goes on with the
  talk. A trap of the original, left out: decided by the user on 2026-12-24. Restore: `ui/quit_app_menu.gd`,
  `ui/dialogue_box.gd`, `npc.gd`.
- [ ] **Quit box over the pause menu, then NO.** The original keeps `g.menu_state`: the next pause opens without its slide,
  and a talk or level-up menu opened next begins in the middle. The port opens them from the start. Same decision.
- [ ] **Order of the objects in a step.** The port steps them in tree order, the original in slot order
  (update_GameObjectMgr.gml:9-78). No case was found where it decides anything, except the Thunderbird's shots and the arena
  gates (one step early), which are repaired. Restore when one turns up: `main.gd` `_pump`.
- [ ] **Cucco in the last end scene.** The original rolls the cucco's dice there too (PC_udp_cucco.gml); the port hides
  Link in that scene and rolls none. Nothing random follows that could be seen.
- [ ] **Unused code and stale comments** listed in the sweep (C104) were left: no effect on play, and probes use some of it.
- [ ] **Flute, then the way out for a stuck player.** Pause the overworld while the flute plays and leave with Ctrl +
  Backspace: in the original `flute_timer` stays set, so the game timers and the random table stand still in every room
  until Link is on the overworld again (g_Step.gml:35-48, 77; Overworld_Room_Start.gml:2-20). The port lets them run.
  A slip of the original, left out: decided by the user on 2026-12-24. Restore: `main.gd`, the places that call
  `GameObj.step_timer_b()`.

## Bug sweep, second pass (2026-12-24)
- [ ] **Quit box and options while a room changes.** The original draws the empty screen (or the fall scene) over them
  (Surface_Draw_End.gml:1-13): they work, but cannot be seen, and the game seems to hang until a key is pressed. The port
  draws them on top. A trap of the original, left out: decided by the user on 2026-12-24. Restore: `main.gd` `_sync_blank`.
- [ ] **Options on the very last step before a room is left.** The original hangs for good there (g_Room_End.gml:14 takes
  `gui_state` away, the menu's OPEN1 waits for it for ever). In the port that one press does nothing (`_options_in_change`).
- [ ] **Saves.** The original writes straight into the save and takes an unreadable file for an empty slot. The port writes
  `save_<n>.json.tmp` first, keeps the save before as `save_<n>.json.bak` and takes one of them when the save cannot be read. A
  file nobody can read is copied to `save_<n>.damaged` (then `.damaged2` and so on) before anything takes its place; its card
  shows DAMAGED and its slot counts as taken until it is erased. A write that fails shows SAVE FAILED for four seconds
  (`ui/save_notice.gd`), and SAVE & QUIT then stays on the CONTINUE screen. A randomizer file that has lost its world file gets
  the same world again from its seed. Both messages were decided by the user on 2026-12-24. Two corners are left: when only the found
  hints cannot be written, SAVE FAILED shows although the slot is saved; and when the change to quest 2 is refused, quest 1 may
  show quest 2's palace tiles until quest 2 begins (loading again does not help; pictures only). A save that another program
  holds closed shows DAMAGED until the file screen is opened anew; its older `.bak` is not offered.
- [ ] **User folder that cannot be written.** When Windows does not let the game make or write
  `%APPDATA%/Godot/app_userdata/zalia-godot`, the engine closes before the first line of the game (access violation while it
  opens its own log file; an empty project does the same). The user decided to note it only. Way around it, if it ever
  matters: `debug/file_logging/enable_file_logging.pc=false` in `project.godot`; the game then starts, but
  `user://logs/godot.log` is gone, which the measurements in PORT_HANDOFF.md use.

## Bug sweep, third pass (2026-12-24)
Found and proved by the last pass, which only repaired what mattered in play. The user decided on 2026-12-24: match the original,
except for the size of the picture in full screen. Test: `godot/tests/sweep/pass2/like_the_original.gd`.
- [x] ~~**Left while an enemy is still dying.**~~ SHIPPED: it is there again at the next entry (GOB_rm_end_clean_up_1.gml:1-18), `dead_row`
  in `game_obj.gd`, `_swap` in `main.gd`.
- [x] ~~**Hurt knights far away.**~~ SHIPPED: `IrKnA`, `GeldA`, and by the same reading `WizaA` and `GlzmA` are never taken away for
  distance (`stays_when_far` in `main.gd`; IronKnuckle_update.gml:52-55, Geldarm_update.gml:35-56, Wizard_update.gml, Gellzem_update.gml).
- [x] ~~**Save jingle.**~~ SHIPPED: with the end of the text, none when the box is closed before that (update_Dialogue.gml:348-357, :453-456).
- [x] ~~**Way to the place of the target game.**~~ SHIPPED: `walk_pc_to_x` up to 1.5 px a step (MiniGameA_update.gml:22-38).
- [x] ~~**Mouse pointer in full screen.**~~ SHIPPED: hidden (update_game_window_1a.gml:10-18). The button panel of the dev tools
  (BACKSLASH) then needs its own cross (`=`) to be aimed at.
- [x] ~~**Icon, version and title of the program.**~~ SHIPPED: the heart (`runner_icon.ico` of the source, the same as in the shipped
  program; 64, 128 and 256 pixels are added from the same picture), 1.7.12.0, "ZALiA". The project keeps the name `zalia-godot`: it is also the name of the save folder.
- **Size of the picture in full screen: stays as it is, decided by the user.** The port grows in whole steps, the original fills the
  screen as far as the aspect allows (2560 x 1440: 5 times against 5.33). 1080p and 4K are the same. The other way would be
  `project.godot` `window/stretch/scale_mode`.

## Files next to the program (mods, 2026-12-24)
Decided by the user: as in Doom, a file next to `ZALiA.exe` takes the place of the built-in one, and what is missing comes from the
program. `core/mod_files.gd`, `core/mod_loader.gd`, `scripts/ow_map_file.gd`, `scripts/ow_map_tables.gd`, for players
`docs/MODDING.txt`, packed by `scripts/make_release.py`, tests `godot/tests/sweep/pass2/mod_files.gd` and `ow_map.gd`. The original has this for the maps and its two `custom_`
folders; tables, pictures and sounds are an addition of the port. Not done:
- [ ] **`OverworldData01.txt` counts for tiles and walls only.** Its entrances, area names, boulders and boots cells stand in the
  port's own tables (`data/ow_*.json`). The map for Tiled counts with all of it. Restore: when a mod for the original needs it.
- [ ] **Tiles of another tileset, and layers in a group, in `OvrwA_00.json`** are left out, with a line in `mod_log.txt`. GM would
  show some tile of its first overworld tileset (`Overworld_init_data_1.gml:750`) and stop at a group.
- [ ] **Not looked for in the user folder.** GM looks for every file in `%LOCALAPPDATA%\ZALiA` before the program's folder. The port
  has `--mods=FOLDER` for that.
- **Program code stays inside.** A mod cannot bring scripts, on purpose: a mod from the internet can then not run anything.

## Mods folder and editor (2026-12-24)
Decided by the user: inside `ZALiA.exe`, entities placed and their values edited, rooms changed and created, in three stages
(`PORT_HANDOFF.md` 4p). An addition of the port; the original has neither. Not done:
- [ ] **Pictures and sounds.** By hand until then (`docs/MODDING.txt`). Texts: SHIPPED 2026-12-26, menu "Values". Overworld and
  encounters: SHIPPED 2026-12-26, menu "Room", "Overworld".
- [ ] **Overworld page: areas for encounters cannot be added or taken away,** only moved and resized. Boulders, docks and the River Devil
  can only be moved. By hand in Tiled (`docs/MODDING.txt`, THE OVERWORLD BY HAND). The pit of the boulder circle and boulder 1 do not go
  along with each other; the page says so at both.
- [ ] **A missing number among the encounter areas** (`AREA_WestA_01` and `_03` without `_02`, only possible in Tiled): GM stops looking at
  the gap (`Overworld_enc_inst_update.gml:175-195`), the port goes on. Restore: when a map needs it.
- [x] ~~Values of enemies, Link and items~~ SHIPPED 2026-12-25: menu "Values", `data/balance.json`.
- [ ] **Speed can be changed for four kinds only** (LowdA, MegmA, Stallakk, WosuA; Wheep only hovers). The others have several speeds as constants in
  their scripts, often part of their patterns. Restore: kind by kind, when somebody wants one.
- [ ] **What hurts a boss cannot be changed,** nor what a boss's shots do in special (their strength can). It is part of the fights' code.
- **The numbers count for all areas.** The original has some enemies stronger in the Great Palace and the east; an adventure's number
  replaces all of them.
- **Enemies that set their colour in init2 keep it** (Bubble, Blaze, Blooby, BoBoA, Boggnipp, Snaraa, fiery Moa; user, 2026-12-25).
- [x] ~~Smasher traps cannot be dragged~~ DONE 2026-12-25 (delta sweep V18). The place that sets one off is drawn and chosen with a click
  since 2026-12-26. Blooby and Eyenocc do not take along the places they keep in their extras.
- [ ] **Tiled finds no tiles of pictures that only the adventure has:** the folder `tiled/` holds the program's own. Restore: the editor
  writes a `.tsx` for each PNG in `assets/tilesets` of the adventure.
- [ ] **The X of the window while a list to choose from is open** gives an engine line in the log ("exclusive"); the question comes all the same.
- [x] ~~Hidden things of the original that need a partner are not explained~~ SHIPPED 2026-12-26 (`editor/partners.gd`).
- [ ] **The editor's map does not show the way from `_MazIs_BB` to `_MazIs_BC`** by its doors in the right order (`exit_sequence`); "Look for
  problems" counts it. The only room of the original like that. Restore: a line of its own in `RoomMap.lines`.
- [ ] **A block that is brought back always falls in the columns 23 and 24** (`PushableRefresher_update.gml`: XL 184). The editor says so
  when the room is closed there. Restore: a column of its own in the row, as an addition for adventures.
- **Jump reach knows no lifts, moving platforms, fairy or pushes by enemies,** and tries falls over an edge at full speed only. Beside
  platforms a place can be one row off (5 of 2646 in the reviewer's runs).
- **"Look for problems" is not a proof.** Keys are counted for a whole palace, not in the order in which they are found. Places where Link
  may get stuck are looked for in changed rooms without lifts and moving things only, with the spell JUMP; `_MazIs_FB` of the original
  gives an alarm too, and what the original's room gives is left out.
- **Texts:** single parts cannot be added or taken away (copy a text that has them), nor can `A_skip` be changed on the page. The words of
  the stone tablets and the hint to the circle of boulders are made by the program.
- **Walls that come with the ground:** ground that is not in `tile_walls.json` keeps its wall when it is drawn over, and a copy made with
  "nothing, only the picture" brings no wall when it is put down later. Five plain colour tiles of `ts_solid_color_1a_8x8` count as walls.
- **A piece can lose a layer in another room** (389 of 3000 tried) where no fitting one is free; the line at the bottom says so.
- **Packing gets slow with very many files** (1000: 2 s, 5000: 47 s), because every file is read back and compared.
- **No new kinds of enemies with behaviour of their own**, and the scenes that stand in the program for some rooms (Zelda asleep, the
  ending, the stone heads) stay with those rooms. The editor says so in the tab Room.
- **The randomizer is not meant for new adventures.** It needs the original's rooms, towns and palaces.

## Hard mode and enemy variants (2026-12-25)
An addition of the port, ordered by the user (`PORT_HANDOFF.md` 4r). Known limits:
- **About one room in four with enemies gets no extra one:** puzzle rooms, the rooms of the crystal barrier and of a healing
  fairy (they hold Link still), rooms whose only enemies belong to water, walls or traps, and
  rooms without a safe place for one more.
- **The times to beat a boss are calculated** from his health and a blow every two seconds; only a scripted player has fought
  them (delta sweep 2). It did not beat Helmethead, nor Shadow Link without the sword's upgrade: a person should try these two.
- **Variants cannot dash** where the kind flies, hangs or is moved by its own script (`EnemyVariant.NOT_FOR`), and there is no new behaviour
  beyond the blocks in `BLOCKS`. No variants of the cannon (`Balshot01`): it stands in its own wall. "When it dies" does not come for the big
  Bot and the giant Bubble, which split instead. A `MoblB` dashes only until Link has touched or struck it: its script never counts the
  pushback down (`Grunt_update.gml`), and a dash waits for that. A Gellzem that is brought dies after 22 frames, because it comes stunned.
- **Shadow Link with 10 points of health or less** (one number in an adventure): his steps come by themselves, without a blow between.
- **Helmethead as a guest in Shadow Link's fight** (Hard, second quest) brings no drop source, which his own fight has there: nobody ordered it.
- **In rooms with an item** GM makes the item first (`go_spawn_priorities.gml:11-57`), the port in the order of the rows. Nothing reads the
  place of an item in `dl_gob2`.
- [ ] **An item Link has by another way than this room** (start items of an adventure, "With all items", the same item in two rooms) is laid out
  again; GM asks `item_acquired` (`go_spawn_priorities.gml:45`). In the original's own game both say the same.
- [ ] **RANDO with shuffled bosses:** the boss's own door always leads to the palace's tile, also where an adventure has led it elsewhere (read only).
- **A real fairy at a guard's door** is written but not tested: the setting shipped makes her a cucco.

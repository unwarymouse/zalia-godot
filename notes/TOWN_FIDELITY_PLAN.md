# TOWN FIDELITY — MASTER PLAN (100% town behavior)

> ## ✅ STATUS (2026-07-07, session 21): ALL 5 WAVES EXECUTED — suite 7/7 green
> - **Wave 1 (extractor/data):** `extract_spawns.py` now models the `g.dm_rm`
>   "Backside" writes + resolves `val(ds_map_find_value(...), DEFAULT)` with a
>   DEFAULT fallback, binds `_exit = data_exit(...)` (fixes `_exit2 = _exit`
>   chains), and CLEARS-never-leaks. `extract_dialogue.py` now matches the direct
>   `ds_map_set(_dm, _DKxxxx + "X", …)` set-form. Diff-gated: **exactly** the 8
>   Backside interiors flipped (089 LEFT `_TownA_600`→`_TownA_A02`, RIGHT
>   `_WestA_4A10`→`_TownA_6F20`) + 2 non-town D2/anti-stale improvements
>   (MazIs `_exit1` chain resolved, PalcH GameEnd garbage→null); dialogue +18 keys
>   incl. `02_00_`–`02_07_`/`02_40_`–`02_43_`, 0 removed. Permanent round-trip +
>   negative-soak assertions in `probe_overworld`.
> - **Wave 2 (townsfolk cross AI):** `ver` threaded through `NPC.make`; NPC_2
>   spawned + NPC_3 placed are one-way crossers (`setup_cross`): frozen dir
>   re-asserted, per-VER hspd 16/12/8/12, cull ±352px past the 256-view (or off
>   the room for `_PRIO`), talk-freeze. Probe: traverses 531px, never turns, culls.
> - **Wave 3 (dialogue):** one context page per open (page A), `-P` cost glued in
>   front (`GAME_COST` 60/0/80, `SHOP_COST` 5000/2000). "60-P TO PLAY", "5000-P",
>   townsfolk one page of real gossip.
> - **Wave 4 (door ceremony):** `_tick_door` re-keyed to the GM `counter` axis
>   (−1/1/16/32/33-63/64/112/126/128/130-176/0), `ver`→TYPE (life/magic/save),
>   UP+pointInRect(DoorHB) service, NPC_5 inside-start(128)/96px-emerge/leave-view
>   snap-back. Probe walks the whole ceremony + the ver map + NPC_5 gating.
> - **Wave 5 (art/optional):** door LEAF (`TownDoor1_SPR`) has no extractable PNG →
>   documented as an unavoidable deviation; the procedural dark span stays. Other
>   deferrals (gradual StatRestore, NPC_5 Exit-open handshake, special-town gossip
>   keys, stateful page pick, NPC_2→enemy gag) logged in `DEFERRED.md`.
> - **Files:** `scripts/extract_spawns.py`, `scripts/extract_dialogue.py`,
>   `godot/scripts/npc.gd`, `godot/scripts/main.gd`, `godot/data/spawns.json`,
>   `godot/data/dialogue.json`, `godot/tests/probe_enemy_ai.gd`,
>   `godot/tests/probe_overworld.gd`. AWAITING user playtest.


Group-leader synthesis of a 3-teammate research pass (2026-07-06, session 20).
**Research + plan only — NO code was written this round.** Detail lives in the
three domain docs; this doc unifies them, resolves the shared seams, and
sequences the work.

Sources (each fully cited to GML / port / extractor):
- `notes/TOWN_RESEARCH_NPCS_DIALOGUE.md` — ambient townsfolk + dialogue text.
- `notes/TOWN_RESEARCH_CONNECTIONS.md` — door/house room-to-room routing.
- `notes/TOWN_RESEARCH_SERVICE_DOORS.md` — NPC_4/NPC_5 service door ceremony.

Every load-bearing claim below was **independently re-verified by the leader**
against the decompiled GML (spot-checks logged in the session): NPC_4 counter
64/126 open-toggle + ver→TYPE map (`NPC_4_update.gml:114-131`,
`DialogueWindow_Create.gml:45-53`); the Backside `val(...,DEFAULT)` = `_TownA_0A02`
return (`rm_data_init_Town_A.gml:309,1245`; `update_change_room_1a.gml:22`); the
`-P` cost insert (`NPC_D_update.gml:52-56`, `update_Dialogue.gml:207-211`) +
`Spawner_NPC_init2.gml:1` LIMIT=8. Confidence markers **[V]/[P]/[?]** carried
from the domain docs.

---

# ROUND 5 (session 21, 2026-07-07) — t10/t11/t12: camera + menu map + town tail

> ## ✅ R5 STATUS: SHIPPED same session — suite 7/7 + soaks green, AWAITING playtest
> - **t10 camera**: the scene-browser free-cam in `main.gd _process` now also
>   guards on `ow_player` (it panned the OW camera on every arrow press);
>   `_enter_ow_mode`'s initial pin aligned to the per-tick `+ (8,8)`.
> - **t11 map**: pause window fill = `Main.backdrop_color` (the live scene
>   clear colour — town blue / palace black; PauseMenu_udp:368); NEW
>   `scripts/extract_map_terrain.py` → `data/map_terrain.json` (94 L1 + 39 L2
>   entries, spot-checked vs Create:784/826/916) + `ts_Overworld_8x8_01.png`
>   copied — `_draw_map_tab` now draws the GM 31×18 window centred on the OW
>   cell through the DEDICATED map tileset with blinking water (`_anim & 64`
>   surface swap + parity offsets), monster-den flicker (232+surf) and the
>   tree edge/shadow adjacency rules; terrain + tears both CLIP (terrain to
>   the 240×136 area with the −4 surf offset, tears to the paper);
>   `extract_room_area_names.py` + literal glued form + Town_A (+61 names,
>   old entries byte-identical) — "RAURU" instead of "???".
> - **t12**: walk-frame re-keyed to NPC_get_sub_sprite_idx (frozen while
>   talking/stopped; 8/16-frame toggle by |hspd|<16) [D1]; extract_ow_world
>   slot-wise MERGE of same-cell exit objects + per-slot `access_room` +
>   main entry uses the slot's room — Rauru R/D→`_TownA_120`, L/U→`_TownA_210`
>   (probe re-pinned to the merged truth; bonus: a PalcG pair) [D2];
>   fast-travel torch: extract_spawns stamps the town `_FastTravel_ExitA` exit
>   (`fast_travel`, 8 street doors, tiles byte-identical) and Main spawns a
>   LIT TorchA ver 3 at (exit−12,−4) at scene build [D3]; the R4 z-51 hack
>   DELETED (PC −33 always draws over NPC −17) [D4]; serve press is GM-exact:
>   `entry_open=false` + `_talking=true` (ceremony PAUSES with the door open
>   until the box closes) + `player.visible=false` (= in_restore_house's
>   skipped PC_udp draw; restored on box close) + PC faces the NPC during any
>   owned box [D5].
> - Files: godot/scripts/main.gd, godot/scripts/npc.gd, godot/ui/pause_menu.gd,
>   scripts/extract_ow_world.py, scripts/extract_spawns.py,
>   scripts/extract_room_area_names.py, scripts/extract_map_terrain.py (new),
>   godot/data/{ow_world,spawns,room_area_names,map_terrain}.json,
>   godot/assets/tilesets/ts_Overworld_8x8_01.png, tests/probe_overworld.gd.

Three workstreams, all GML-cited. Evidence = screenshots/t10 (OW camera),
t11 (menu map), t12 (town misc).

## t10 — OVERWORLD CAMERA DRIFT (input pans the camera off Link)

- **GM model**: the OW PC always DRAWS AT VIEW CENTRE — `ow_pc_xy.gml` returns
  `(viewXC()>>3)<<3` / `(viewYC()>>3)<<3`; every world element draws at
  `pc_screen + (world − pc_ow)` (`Overworld_udp.gml:10-13,25-28`). There is no
  independent OW camera; `draw_move_offset_x/y` is dead (only ever set 0).
  Side-scroll confirms the same law: `update_view_1a.gml:11` returns the PC's
  `x_change` — the camera moves only when Link MOVES, never on input.
- **Port defect**: `main.gd _process` (scene-browser free-cam, :2542-2555) pans
  `cam.position += arrows * 300 * delta` whenever `player == null` — and on the
  overworld `player` IS null (`ow_player` is the actor). Every rendered frame
  adds an input-scaled offset on top of the physics pin (`main.gd:591`).
- **Fix**: guard the free-cam off when `ow_player != null` too (it is a
  scene-BROWSER tool). Also align the `_enter_ow_mode` initial pin
  (`main.gd:930` misses the `+Vector2(8,8)` the per-tick pin at :591 uses).

## t11 — MENU MAP (backdrop, tears, area name, the REAL map tileset)

- **Window fill = the scene's background colour** [V]: `PauseMenu_Draw.gml:8-11`
  fills the whole window with sprite 525 tinted `WindowBackground_color`;
  `PauseMenu_udp.gml:367-369` sets it `= global.BackgroundColor_scene`, alpha 1
  (the `switch(0)` special cases are dead). Town = sky blue, palace = black.
  Port draws `Color.BLACK` (`pause_menu.gd:269`) → fill with Main's backdrop
  (`scene_backdrop`, expose the current colour from `_apply_backdrop`).
- **OW terrain uses a DEDICATED 8×8 MAP TILESET** [V]: bg **38 =
  `ts_Overworld_8x8_01`** (`backgrounds.json:38`; `dl_tileset` order 31,32,33,
  34,37,41,38,35..., so list idx: TS1(bg37)=4, TS2(bg41)=5, map ts=idx 6).
  `PauseMenu_udp.gml:127-258` builds 31×18 cells (TerrainTile_CLMS/ROWS =
  (32−2−2)+1 × (19−2−2)+1, `PauseMenu_Create:717-724`) centred on the room's
  `_OWRC` (fallback `pcrc_map`, :139-142); each OW cell maps through the
  authored `dm_terrain` table `"_TSRC_16x16_to_8x8__Layer1/2" + hex(ts_idx) +
  hex(tile)` (`PauseMenu_Create:782-…`, values incl. the `_i=248..254` solid
  run) to an 8×8 tile in bg 38, drawn at 8px/cell
  (`PauseMenu_draw_map.gml:8-29` via the surf tile data). Specials:
  WATER (tsrc [5<<8]|128 / |132, `Overworld_Create:20-23`) animates — two
  surfaces swapped on `g.counter0 & 64`, tile = 130/134 + (clm&1) +
  (!(surf&1)<<1) + ((row&1)<<4) (`udp:159-172`); Layer2 == 232 gets `+ surf&1`
  (:180-183); tree-edge/shadow adjacency for tsrc 48-53 (:184-239: left-tree
  edge 0/1, shadows 5/6/7 + row offset +8/+16 by tree type).
  → NEW extractor `extract_map_terrain.py` (dump both Layer tables → 
  `godot/data/map_terrain.json`) + copy `ts_Overworld_8x8_01.png` to assets +
  pause_menu draw rewrite (region 31×18 @8px, water anim, tree rules).
- **Tears CLIP to the paper** [V]: GM composites `MapTears_srf` with
  `draw_surface_part(..., MapPaper_w, MapPaper_h, ...)`
  (`PauseMenu_draw_map.gml:88-91`) — tiles hanging past the paper edge are
  cut. Port draws tiles unclipped → intersect each 8×8 tile rect with the
  paper rect (adjust the source region by the clipped amounts, flip-aware).
- **Area name** [V]: `PauseMenu_update.gml:59-71` — Bulblin town without the
  disguise → literal "???"; encounter rooms → OW `dg_AreaNames[pcrc]`; else
  `dm_rm[rm_name+"_Map_Area_Name"]`. Town_A authors the key as ONE glued
  string (`"_Map_Area_NameRAURU"`, `rm_data_init_Town_A.gml:27,64,...`) —
  `extract_room_area_names.py` only parses the `"_Map_Area_Name" + _var` form
  and only the wilderness files → add the literal form + Town_A (204→~250
  entries). Label centring: `AreaName_xl` centred between drawX+8 and
  Window_xl0, `yt = Window_yb − 16` (`PauseMenu_udp:356-364`).

## t12 — TOWN TAIL (5 defects)

- **D1 “NPC keeps animating during dialog”** [V]: the GM walk frame is
  `NPC_get_sub_sprite_idx.gml`: frame B only when `!is_talking && hspd != 0 &&
  !(g.counter1 & (8 << (abs8b(hspd) < 16)))` — a TALKING or STOPPED NPC shows
  frame A frozen (update_EF11 = draw vars only, no frame advance). Port
  `npc.gd _draw` cycles on `counter & 8` gated only by `walking` → re-key to
  the GM rule (hspd-driven + `_talking` + speed-scaled toggle 8/16).
- **D2 “town entry from the left does nothing”** [V]: OW entry resolves
  `dm[hex(owrc) + hex(pc_dir) + "_Exit"]` (`update_change_room_1a.gml:24-28`),
  authored per _AccessRm slot (`Overworld_init_data_1.gml:913-928`). Towns put
  **TWO exit objects on the SAME cell** (Rauru 86,93: `_TownA_01` "20 FF 20 FF"
  = walking-R → the LEFT street; `_TownA_02` "FF 10 FF 10" = walking-L/U → the
  RIGHT street) — GM's per-direction ds_map_set MERGES them;
  `extract_ow_world.py` keys a dict by cell and the 2nd object CLOBBERS the
  1st → walking right = None = refused. Fix: slot-wise merge (non-FF wins,
  room/open/flags = last object, GM write order).
- **D3 “fast-travel house has no torch”** [V]: `g_Room_Start.gml:817-864` — in
  a town, the Exit whose `exitName == dm_rm[town+"_FastTravel_ExitA"]` (and
  whose destination carries `_FastTravel_Exit_Datakey`), if open, gets a LIT
  TorchA: `GameObject_create(xl−12, yt−4, 219 /*TorchA*/, 3, −1, pi)` +
  `Torch_ignite()`, palette per town (Rauru/Ruto/Nabooru/NK = PI_BGR4, Saria
  = PI_BGR2, Darunia = PI_BGR1, default PI_BGR3). Authoring:
  `rm_data_init_Town_A.gml:53-57` binds the street exit. → extract_spawns
  marks the exit row (`fast_travel: town`), Main spawns the lit torch at
  scene build.
- **D4 “Link clips behind NPCs/door”** [V]: depths — PC `GO_depth_init(-33)`
  (`PC_init.gml:11`) vs NPC **−17** (`NPC_init2.gml:38`; signs 143 behind
  tiles): lower = on top, so Link ALWAYS draws over NPCs + the door span. The
  R4 “z 51 while door open” hack inverted this for everyone walking by →
  DELETE it (NPC stays z 48; Link 50).
- **D5 “door should stay open / Link invisible during the serve dialog”** [V]:
  the serve press (`NPC_update_2.gml:22-33`) sets `gui_state = DIALOGUE2`,
  `dialogue_source = NPC`, **`is_talking = 1`** (→ `NPC_4_update:1-40` freezes
  the WHOLE counter FSM while the box is up — the door pauses OPEN, resumes
  on close), `pc_can_enter = 0`, and **`pc.in_restore_house = 1`** —
  `PC_update_2a.gml:1-4` then SKIPS PC_udp so the PC is simply NOT DRAWN
  until `update_Dialogue` clears the flag on close (:4,:615,:749). THAT is
  the “Link goes invisible” mechanism (not depth). Port: serve sets
  `_talking = true` + `entry_open = false` + hides the player
  (visible=false) until the box closes; the z-hack removed per D4. During
  DIALOGUE1 GM also faces the PC at the NPC (`NPC_4_update:31`).

Deferred (unchanged): FastTravel02/03 quest-opens; StatRestore gradual drain;
Bulblin disguise system (map label hard-gates on it: no disguise → "???").

# ROUND 4 (session 21, 2026-07-07) — t9: the DIALOG SYSTEM

> ## ✅ R4 STATUS: SHIPPED same session — suite green, AWAITING playtest
> dialogue_box.gd rewritten to the GM spec (update_Dialogue + DialogueWindow_*):
> - **Window**: FIXED 14×10 tiles (112×80; GUI_WIN_CLMS1=14 g_Create:1116,
>   ROWS_DEF=10) at `drawX = ((viewXC−8)>>4)<<4` (+56 in 2-page rooms — the
>   `room_pages_x` static set per scene) and `drawY = viewYT + 46` (Menu_Create
>   Y_BASE) → the top-right box from the GM reference shot; screen position
>   derived from the camera. Replaces the port's bottom-centre auto-sized box
>   (the "covers Link" defect). SUPERSEDES the old UI_MENUS "auto-fit" note —
>   GM's window is fixed-size.
> - **Open/close**: grows 2 rows/frame (menu_built_count 0→5) with text gated
>   until fully built (CSTR1); `_OpenGUI` plays on open AND on close
>   (update_Dialogue:73, :746).
> - **Typewriter**: 1 char/tick with `add_char_tmr` from dg_DIALOGUE_DELAYS at
>   default speed 2 → per-char **3**, `<` pause **6**, `>` pause **27** (derived
>   max(2,⌊11·3/5⌋) / max(8,⌊45·3/5⌋)); `_` blank-runs collapse into one tick
>   (:389-392); `_TypeChar` per processed char except blanks (:442-444).
> - **SkipType per page** (extracted: `_dk+"X"+_DK_SKIP` rows → "X_skip" keys,
>   144 entries): CLOSE (default) = press mid-type dismisses; TOEND = reveals
>   the rest (wise-man/sign pages); NONE = ignored. Main routes the press to
>   `DialogueBox.on_press()`.
> - **Link invisible at the door**: GM mechanism = DEPTH — NPC_draw paints the
>   dark door span at the NPC's depth ABOVE the PC, covering Link standing in
>   the DoorHB (no hide flag; PC_udp's can_draw_self stays 1). Port: door NPC
>   z 51 (> player 50) while door_state > 0, back to 48 idle.
> - **Music bug**: the R1-era `GameAudio.play("_House01")` in talk() streamed
>   the HOUSE MUSIC THEME on every service talk — removed (GM plays only the
>   box's _OpenGUI).
> - Probe: probe_ui dialogue section rewritten to GM literals (112×80, y=46,
>   5-frame build, 3/6/27 cadence — note GM types every delay+1 frames —
>   TOEND/CLOSE press semantics).

# ROUND 3 (session 21, 2026-07-07) — t8 defects: interaction + door gating

> ## ✅ R3 STATUS: SHIPPED same session — suite green, AWAITING playtest
> t8 theme = Link can interact with NPCs mid-ceremony + walk through closed /
> quest-locked doors + the wizard re-teaches. All four root causes GML-cited:
> - **Talk gate (t8-4/5/6/9/10):** GM `NPC_update_2:35-44` allows the TALK path
>   only at `counter == 0` AND (NPC_4/5) `abs(x − DOOR_XC) >= 20` + grounded
>   Link. Port had no gate → mid-ceremony re-talks corrupted the FSM ("walks
>   into the air", invisible-at-door re-talk). New `NPC.can_talk()` enforces it
>   in Main's talk routing.
> - **Closed doors (t8-3 + "go into closed doors"):** GM's PC exit scan only
>   sees OPEN exits (`PC_update_1c:163 if (open && rectInRect…`). The extractor
>   never captured `data_exit` arg[2] `_OPEN` → the port treated all 1797 exits
>   as open. Now extracted (**151 authored-closed** game-wide; diff = pure
>   `open` additions, tiles/exits otherwise identical) + enforced in
>   `_check_exits`. Bonus fidelity: palace one-way ceiling drops (`open=0` UP
>   exits) are now truly one-way.
> - **Quest gate (t8-1/2):** `_quest_complete()` is now GM's
>   `quest_is_complete` item-bit switch (Mido = the io flower bit 524288, Ruto
>   trophy 262144, Saria mirror 131072, Darunia child 1048576, Saria_Bridge
>   note 65536; Rauru/Kasutos/Bulblin authored open; Nabooru fountain + NK
>   container deferred). NPC_5 wired to its co-located Exit (rect overlap at
>   spawn, `NPC_init2:202`) and toggles `["open"]` for the served window
>   (64→126) — the interior is impassable otherwise. The Mido wise door
>   `_TownA_901` is authored open=0 (probe-pinned).
> - **Wizard re-teach (t8-8):** already-known spell → page **D** (the revisit
>   hint, e.g. "BOULDER CIRCLE...", `update_Dialogue_1a:63-77`; the magic-cost
>   C-page is authored off, mod_AcquireSpellRequirement=1). Pages B/C/D were
>   silently dropped by extract_dialogue (set-via-`_dlg` VARIABLE + copy-form)
>   — fixed (+32 pages). Wizard now teaches its spawn's `_Spell_ID` bit.
> - Deferred: MidoChurch/FastTravel02/03 runtime opens (Exit_construct:46-62,
>   need their quest events); the quest-ITEM acquisition flows themselves.
> - Probe guards: `_r3_gate_checks` (talk gate ×4, quest bits ×3, exit
>   toggle ×2, wizard page D, authored-closed door data pin).

# ROUND 2 (session 21, 2026-07-07) — t7 defect ledger + plan

> ## ✅ R2 STATUS: ALL PHASES SHIPPED same session — suite green, AWAITING playtest
> - **P1 placement/rendering:** npc.gd tick gravity REMOVED (GM NPCs never fall);
>   `place_px` per-class snap (`_ground_scan_down`: crossers feet-snap, door NPCs
>   capture GROUND_Y); NPC_0 v1/v2 + NPC_C invisible (sprite-533 anchors); NPC_8
>   v1 = floating fairy (assets/items/spr_FairyA/B); NPC_0 v3 one-shot despawn +
>   mirror-bit (131072) spawn gate; townsfolk z_index 48; placed items no longer
>   fall (`ItemPickup.dropped` — only `_spawn_drop` sets it).
> - **P2 door ceremony:** dark span now PINNED at the authored door rect
>   (door_xc−8, GROUND_Y−8−32, 16×32) instead of riding the NPC. **D6
>   ROOT-CAUSED: main.gd froze the ENTIRE world while the dialogue box was open**,
>   so the NPC_4 greet timer never counted and the leftover timer was eaten as an
>   idle-pause — service ladies never began their ceremony. GM freezes only the
>   PC (NPC_4_update:9-18 counts the greet DURING the box). Fix: NPCs tick while
>   the box is up (enemies stay frozen — conservative deviation, towns have none).
>   Isolated repro proved the counter FSM byte-exact end-to-end before the fix.
> - **P3 data/music:** extract_music.py now tracks `_town_name1` → street rooms
>   map to their town theme (25 rooms flipped off `_Battle1`; `_Mido/_Ruto/
>   _Saria/_Darunia` themes added). Special-town gossip keys `02_04_-02_07_`
>   wired via the music rooms map (theme IS the town name).
> - **P4 King's Tomb:** `tile_change_1a(...,-1,0,1)` decoded as SOLID-ONLY (no
>   art change) → NPC_C plugs a 2×2 solid cover at its feet; "misaligned tiles"
>   was the visible orange anchor (now invisible). Spell-seq mechanic DEFERRED.
> - Probe guards: `_r2_placement_checks` in probe_enemy_ai (no-gravity, fairy
>   float, invisible anchors, NPC_C hole cover). D8 (sign rivets) = authentic
>   art, no action.


The R1 waves landed but the t7 playtest surfaced regressions + previously-masked
gaps. Full GML re-research done (all cites below read this session). The core
R2 discovery: **GM NPCs have NO gravity, ever** — placement is authored data +
per-class `init2` snaps (`set_xlyt` at `NPC_init2:331`); the port's per-frame
"gravity-lite settle" is an invention that causes visible drops, buried
townsfolk, and a void-faller.

## R2 defect ledger (each root-caused)

| # | Defect (t7 evidence) | Root cause | Fix |
|---|---|---|---|
| D1 | Door-ceremony art misaligned, rises with the NPC, bottom too low (t7-1/2) | port draws the dark span in NPC-local space (`Rect2(0,-10,…)`); GM pins `door_draw_x/y` ONCE at init (`NPC_init2:182-183`) at `DOOR_XC, DOOR_YC` w/ `DOOR_YT = GROUND_Y−8−32` | draw a FIXED world rect (door_xc−8, ground_y−8−32, 16×32); OPEN1 = full span + right-half leaf approx; sprite over art |
| D2 | NPC + item spawn mid-air and visibly fall (t7-3, t7-7) | port gravity-settles every NPC; GM places at authored y + per-class snap, NO fall | remove tick gravity; snap at `place_px` per class (NPC_3 down-scan −hh `init2:165-172`; door NPCs 256-band scan `init2:19-20`) |
| D3 | Crosser walks off-room and falls forever (t7-1 JSON: 1143,901) | same gravity invention (GM `NPC_3_update` never calls updateY) | same as D2 — crossers keep spawn yt until the ±352 cull |
| D4 | Townsfolk buried 32px (yt=216 vs ground 184) | spawner `sy = view+220` lands INSIDE the floor; GM `Spawner_NPC_update:39-41` scans UP from `cam_yb−8` then −32 | mirror the up-scan on the solid grid |
| D5 | Townsfolk invisible behind houses (z_index 0) | `_populate_spawns` sets z=48 (main.gd:2459) but `spawn_townsperson` never does | set z 48 in spawn_townsperson |
| D6 | TownA_009 NPC_4 ladies (ver2@400/ver1@560/ver3@784) talk but never ceremony (t7-4) | statically unexplained — ladies ARE NPC_4, `talk()` arm path looks correct | root-cause LIVE via a TownA_009 scene soak during the code phase, then fix |
| D7 | Sign anchor = orange man (t7-5); tomb NPC = orange man (t7-7) | GM `NPC_init2:27-50`: NPC_0 ver1 `_INVIS`, ver2 `_SIGN`, NPC_C `_SPLSQ` all get **sprite 533 = spr_Placement_16x32 = INVISIBLE**; sign also `GO_depth_init(143)` | ver-aware invisibility in NPC.make/draw; sign keeps talk (DK0003 "HARBOR TOWN…") |
| D8 | Red squares at placard corners (t7-5) | likely authentic sign-rivet tile art | verify-only vs GM art; no action unless wrong |
| D9 | Town streets play `_Battle1` (all t7 street JSONs) | street rooms' set_rm_data MUS arg = `_town_name1` var; extract_music.py only tracks `_town_name` → `_Mido/_Ruto/_Saria/_Darunia` themes missing, rooms default `_Battle1` (`_Rauru/_Nabooru/_Kasuto*` already present) | extract_music tracks `_town_name1`; emit the 4 missing themes (mus_Town_Body) + street-room mappings |
| D10 | King's Tomb: NPC atop monument + "misaligned tiles" (t7-7) | obj 148 = **NPC_C spell-seq trigger** authored at (x0−8,row0+21): invisible in GM (D7) AND its `init2` `_SPLSQ` branch **tile-patches a 2×2 block** at (Block_XL,Block_YT) unless `dk_spawn+"_Complete"` (`NPC_init2:130-140`) | invisibility (D7) + the 2×2 tile cover; full spell-sequence mechanic = follow-up (NPC_C_update) |
| D11 | Placed items fall (t7-3 map at 168,130 falling) | session-18 "drops fall" applies to ALL items | gravity only when `dropped` (enemy drops); placed pickups float at authored y |
| D12 | Heart-house "NPC in the air" is a FAIRY (obj 144 NPC_8 ver1) drawn as a red person that falls | GM `_FAIRY` → sprite from `dl_Fairy_SPRITES`, floats at authored y (`NPC_8_update` = stationary talker) | fairy sprite + float; keep talk |
| D13 | NPC_0 despawn gates missing | `init2:6-14`: church-door NPC gone once `_MidoChurch_Open`; ver3 gone once `items&131072`; ver3 one-shot (`state=0` after talk, `NPC_0_update:10-13`) | port the three gates |

Carry-ins folded into R2: special-town gossip keys `02_04_-02_07_` (needs a
scene→town map — small extractor add: capture set_rm_data's `"_Town"+name` arg
into `rooms[rm]["town"]`); GM LIMIT counts ALL live NPCs. Still deferred:
NPC_5 Exit-open quest handshake, gradual StatRestore, DOOR_PI door palette,
stateful dialogue_ver, door leaf art.

## R2 execution phases (each gated: probes + soak + eyeball)

1. **P1 placement & rendering** — npc.gd: remove tick gravity; per-class snap in
   place_px; invisible vers (NPC_0 v1/v2, NPC_C) + depth; fairy sprite/float;
   NPC_0 gates (D13); spawn_townsperson z 48 + up-scan sy; item placed-float
   (D11). [D2 D3 D4 D5 D7 D11 D12 D13]
2. **P2 door ceremony** — pinned door rect + full-span OPEN1/2 draw; live-soak
   TownA_009 to root-cause D6, fix, add a probe literal for the arm path.
   [D1 D6]
3. **P3 data/music** — extract_music `_town_name1`; extractor `rooms[].town`;
   deterministic special-town gossip keys; verify _Old_Kasuto stays House
   (authored quirk). [D9 + gossip carry-in]
4. **P4 King's Tomb** — NPC_C 2×2 tile cover + invisible + DK0C00 talk stub;
   spell-seq mechanic logged as follow-up. [D10]

---

## 0. HEADLINE — two root-cause families

The four user-reported town flaws split cleanly into **two families**, and the
first is bigger than the towns:

### Family 1 — the EXTRACTOR can't evaluate the GML it's reading (DATA bugs)
`scripts/extract_spawns.py` / `extract_dialogue.py` are line-interpreters with a
tiny expression grammar (`ev`/`ev_str`). Whenever the GML computes a value with
a construct outside that grammar, the extractor **silently emits a wrong or
missing value** — and two of the three town bugs are exactly this:

- **Connections bug = a stale-symbol leak** on
  `_exit1 = val(ds_map_find_value(g.dm_rm, town+"_Backside_ExitA"), DEFAULT)`.
  The RHS is a function call `ev_str` can't evaluate, so the assignment no-ops and
  the *previous room's* exit name leaks forward. `TownA_089` inherits the Saria
  house `TownA_085`'s gotos → its LEFT exit points at `_TownA_600` (TownA_004,
  the "island") instead of `_TownA_0A02` (the TownA_030 street door 2 you entered
  from). Affects **8 town interior rooms**. The port's *runtime* routing is
  faithful; only the data is wrong. `[V]` (`TOWN_RESEARCH_CONNECTIONS.md §0-2`)
- **Missing townsfolk dialogue = a dropped set-form.** `extract_dialogue.py:20`
  only matches `ds_map_set(_dm, _dk + "X", …)` (the cursor form); the real
  townsfolk gossip `02_00_`–`02_07_` (+ Bulblin `02_40_`–`02_43_`) is set via a
  **direct** `ds_map_set(_dm, _DK0200 + "A", …)` reference, so it never lands in
  `dialogue.json`. That is why the port was forced to hardcode the Halloween
  `02_5X` set in `spawn_townsperson`. `[V]` (`TOWN_RESEARCH_NPCS_DIALOGUE.md §0.6,§2.4`)

**This is the same failure class I hit three other times THIS session** (see
`PORT_GAP_AUDIT.md`): the Shadow room dropped because its tile name was a
variable (`"_Tile" + _file`); the PushableMatching1 datakey mangled by a missing
`hex_str` even-pad; SmasherTrap/Eyenocc undecodable because their data is built
in `for` loops with `+=`. **There is now a clear, recurring project: an
"extractor evaluator v2"** — see §4. Several fixes are surgical (this plan does
the two town ones); loop-unrolling is the one big remaining piece.

### Family 2 — PORT logic doesn't match the GM script (BEHAVIOR bugs)
- **Townsfolk don't cross the town.** GM `NPC_2`/`NPC_3` bind `NPC_3_update` = a
  **one-way cross**: freeze `hspd_dir_spawn`, re-assert it every frame, no
  turn-around, despawn 352px past the far view edge; speed is per-VER
  (hspd 16/12/8/12 = 1.0/0.75/0.5/0.75 px/f). The port gives them a
  **back-and-forth pace** at a flat hspd 4 (0.25 px/f) with `cs&3` turn-around +
  an idle/walk timer, so they shuffle a few tiles and never traverse. `[V]`
  (`TOWN_RESEARCH_NPCS_DIALOGUE.md §1.2-1.3,§2.2`)
- **Dialogue `-P` leaks + wrong page model.** `-P` is a **literal cost token**
  (P = the P-Bag points currency), NOT a control code — GM glues the price to it
  (`string_insert` for NPC_D shops, prepend `string(COST)` for NPC_B game hosts).
  And GM shows exactly **one context-selected page** (`update_Dialogue_1a` picks
  a single `dialogue_ver`), never A→B→C. The port never runs the cost step and
  paginates **all** pages, so the bare `-P` offer text surfaces. `[V]`
  (`TOWN_RESEARCH_NPCS_DIALOGUE.md §1.5-1.6,§2.5`)
- **Door ceremony drifts.** The port's `Cerem` FSM runs on a `cerem_timer`
  instead of GM's `counter` boundaries (open at 1/16/32, `door_exit_inst.open=1`
  at 64, close at 112/126, inside at 128, come-out cycle 130/144/160/176), the
  service `ver`→TYPE is dropped so heal/magic/save is guessed from dialogue
  keywords, the served effect is instant instead of gradual `StatRestore`, and
  NPC_5 (the interior, player-enterable door) is entirely ungated. `[V]`
  (`TOWN_RESEARCH_SERVICE_DOORS.md` — full phase timeline + gap list)

---

## 1. THE SHARED SEAMS (why the domains interlock)

Three interfaces cross domain boundaries — sequence around them:

1. **`door_exit_inst` = the Exit object (obj 294).** Connections owns its
   *routing* (which room/spawn it targets); the service ceremony owns the NPC
   *toggling its `.open`* (`NPC_4_update.gml:117-129`). When NPC_5's interior
   ceremony opens its co-located Exit and Link walks through, that Exit must
   route correctly — so **the service-door NPC_5 gating (Family-2 door work)
   depends on the connections data fix (Family-1) landing first.**
2. **The dialogue engine.** Domain-1 owns the text/page/`-P` model; the service
   NPCs (domain-3) reuse it for their served effect page (DIALOGUE2 → `_Type`
   action). The **one-context-page** rewrite must land before the service
   ceremony's "page B = effect" selection can be faithful.
3. **`ver` is dropped in the spawn dispatch** (`main.gd:1991` per domain-3;
   townsfolk per-VER speed per domain-1). Threading the spawn `ver` through
   `NPC.make(...)` is a **single shared fix** that both the per-VER townsfolk
   speed AND the NPC_4 heal/magic/save typing need. Do it once, early.

---

## 2. THE CORRECTED FACTS (quick reference for the implementer)

- **Townsfolk:** LIMIT 8, cadence every 256 f (port shell already correct);
  spawn at the edge BEHIND the walk dir; speed per VER **16/12/8/12**; one-way
  cross; despawn at **±352 px past the original view edge**; dialogue key
  `"02_" + (Bulblin?"4":"0") + hex((VER-1)+(specialTown?4:0)) + "_"`.
- **Dialogue tokens:** `<`/`>` = line break (2 pauses), `{`/`}` = line break
  (rare), `_` = space, `@@@` = player name, **`-P` = literal, price glued in
  front**, everything else drawn as-is. One page per open, `dialogue_ver` chosen
  by NPC+state.
- **Connections:** return = the exit's static authored goto (`f.reen =
  exit_leave.goToExitName`). Correct `TownA_089` LEFT = **`_TownA_0A02`**, RIGHT =
  **`_TownA_6F20`**. The `val(...,DEFAULT)` fallback literal already equals the
  runtime value for all 8 Backside readers (confirm per-room in Phase 1).
- **Door ceremony timeline (GM `counter`, walk hspd_PACE 8 = 0.5 px/f):**
  greet 0–5 → pace to door (counter −1) → open 1/16/32 (CLOSE→OPEN1→OPEN2) →
  step-in + rise 33–63 → **`pc_can_enter=1` + `door_exit_inst.open=1` at 64** →
  close 112/126 + `open=0` → inside 128 → emerge when `|pc.x−x|<96` → come-out
  130/144/160/176 → walk back to IDLE. Served window = counter **64→126** (~62 f).
- **Service map:** NPC_4 ver 1/2/3 = **HEART/MAGIC/SAVER**; NPC_5 ver 1 = **QUEST**
  (interior). Served by pressing **UP** with `pointInRect(pc, DoorHB)` during
  `pc_can_enter` → gradual `StatRestore` / `file_save`. Bonus roster fact:
  **NPC_6 = SKILL** (down/up-thrust masters), **NPC_7 = SPELL** (spell wizards) —
  relevant to the deferred "Link starts with all moves" item.
- **Door geometry:** DOOR_W 16, DOOR_H 32; DOOR_XC = xl+8; GROUND_Y via the
  256-band + `get_ground_y`; DOOR_YT = GROUND_Y−8−32; DoorHB_YT = (GROUND_Y+8)−32.

---

## 3. PHASED PLAN (dependency-ordered "waves"; NO code here)

> Each wave ends with the standing gate: probes + scene soak + user eyeball list.
> Waves are ordered by dependency, not by domain. Family-1 (extractor/data) is
> first because it unblocks correct data for the behavior work.

### WAVE 1 — Extractor / data foundation (Family 1) `[P]`
Two surgical, independent extractor fixes; each regenerates a data JSON and is
gated by a **diff** (only the intended rows may change).
- **1a. Backside `val(...,DEFAULT)` fallback** (`extract_spawns.py`): special-case
  `_x = val(ds_map_find_value(...), DEFAULT)` → bind the evaluated DEFAULT arg;
  also bind `_exit = data_exit(...)` result names so `_exit2 = _exit` chains
  resolve; and **clear** any truly-unresolvable var (never leave it stale — this
  discipline is what's missing today). Verify: `spawns.json` diff flips ONLY the
  8 Backside-interior gotos; assert `_TownA_6F` LEFT→`_TownA_0A02`,
  RIGHT→`_TownA_6F20`, and the literal-pair rooms (004↔085) are untouched.
  (`CONNECTIONS §3 Phase 0-1`. Phase-0 first: confirm default==runtime for all 8
  readers; only if one diverges, fall back to the two-pass ds_map model.)
- **1b. `_DKxxxx` dialogue set-form** (`extract_dialogue.py`): also match
  `ds_map_set(_dm, _DK\w+ + "X", "…")`. Verify: `dialogue.json` gains
  `02_00_`–`02_07_`, `02_40_`–`02_43_` (diff against `init_data_dialogue.gml`
  datakeys). (`NPCS_DIALOGUE §2.4,§3-Phase-B`.)
- After Wave 1, re-run the 7-probe suite + `load_all` (data-shape change) and
  soak the four t6 rooms to confirm the connection chain is corrected end-to-end
  (`030 door2 → 089 → walk LEFT → back to 030 door 2`).

### WAVE 2 — Shared `ver` threading + townsfolk walk model (Family 2) `[V]`
- **2a.** Thread the spawn `ver` through `NPC.make(...)`/dispatch (`main.gd:1991`)
  so both townsfolk speed and service typing can read it. (Shared seam #3.)
- **2b.** Give `NPC_2` (spawned) **and** placed `NPC_3` a **one-way-cross AI**
  mirroring `NPC_3_update`: freeze `hspd_dir` at spawn, re-assert each frame,
  remove the `cs&3` turn-around + idle/walk timer for this class, move via
  `step_x_44`; **despawn at ±352 px past the original view span**; **speed per
  VER 16/12/8/12**. Keep the faithful spawner shell. Probe: a townsperson
  traverses the full room width then culls; hspd ∈ {16,12,8,12}; live ≤ 8
  (ideally counting all live town NPCs vs LIMIT, not just spawner children).

### WAVE 3 — Dialogue one-page model + `-P` cost (Family 2) `[V]`
- **3a.** Replace paginate-all with GM's **one-context-page** selection (port of
  `update_Dialogue_1a`): choose a single `dialogue_ver` per NPC+state; reserve
  `open_pages` for genuinely multi-line single pages.
- **3b.** Implement the **`-P` cost substitution**: shop (NPC_D) inserts the
  numeric cost before `-P`; game host (NPC_B) prepends `string(COST)` to page A.
  Restore the deterministic townsfolk key formula (now that Wave-1b restored the
  data). Probe: the target-game NPC renders "60-P TO PLAY TARGET GAME." with no
  bare `-P`; only one page per open in the town path.

### WAVE 4 — Service-NPC door ceremony (Family 2; depends on Wave 1 + 3) `[V]`
- **4a.** Re-key the port `Cerem` FSM to GM `counter` boundaries
  (1/16/32 open, 64 open-flag, 112/126 close, 128 inside, 130/144/160/176
  come-out, emerge at `|pc.x−x|<96`); walk at hspd_PACE 8; start walking 6 f into
  the greet (not after the box closes).
- **4b.** Use the threaded `ver`→TYPE (HEART/MAGIC/SAVER); replace the
  keyword-guess. Service trigger = **UP + `pointInRect(pc, DoorHB)`** during
  `pc_can_enter`; effect = **gradual** `StatRestore` / `file_save`, not instant.
- **4c.** NPC_5 interior gating: start INSIDE (counter 128), emerge only when
  PC<96 px (+ quest complete), and toggle the **co-located Exit(294) `.open`** —
  which now routes correctly thanks to Wave 1 (seam #1). Probe: counter-boundary
  checks for the open/close flags + served-window.

### WAVE 5 — Art / optional fidelity `[P]/[?]`
- Door art: two-layer (sprite-525 dark span tinted `DOOR_PI` "B" + a
  `TownDoor1_SPR` half-leaf). **`TownDoor1_SPR` is runtime-assembled from
  tileset-7 tiles 216/217 — no extractable PNG**; likely an unavoidable-deviation
  (document in DEFERRED). Optional: NPC_2 "friendly turns into an Ache/Bot after
  talking" gag; Bulblin-town gating (only if Bulblin towns are ever ported).

---

## 4. CROSS-CUTTING: the "extractor evaluator v2" backlog
Consolidated from this session (towns + the earlier PORT_GAP_AUDIT work). The
extractor's expression grammar needs to grow; ranked by value×tractability:
1. **[surgical, in this plan] `val(ds_map_find_value(...), DEFAULT)` fallback** —
   fixes 8 town interiors' return routing.
2. **[surgical, in this plan] `_DKxxxx + "X"` dialogue set-form** — restores the
   real townsfolk gossip (and likely other dropped multi-page dialogue game-wide).
3. **[surgical, done earlier] `"_Tile" + <var>` tile-name resolution** — recovered
   the Shadow room (session 20).
4. **[surgical, deferred] `hex_str` even-length padding** — fixes datakey width
   bugs (PushableMatching1); higher blast radius (re-keys area rooms 1–15), so it
   rides a dedicated re-extraction + full-suite validation.
5. **[big, deferred] `for`-loop unrolling + `+=` accumulation** — the one large
   piece; unblocks SmasherTrap01 `_Trap_Data`, Eyenocc `_Sequence`, and any
   loop-built spawn column. Changes spawn counts game-wide → its own project with
   a full re-validation pass.
Discipline that ALL of these share: **when a value can't be resolved, CLEAR the
symbol — never let a stale prior-room value leak forward.** That single rule
would have prevented the connections bug outright.

---

## 5. RISKS / DEVIATIONS / OUT-OF-SCOPE
- **Data regressions:** every Wave-1 extractor change is gated by a **diff**
  (only intended rows change) + the full probe suite + targeted soaks. The
  literal-pair rooms (004↔085) must keep working (negative soak).
- **`_backlink_exits` (port heuristic):** once the data is correct it should fill
  **0** town-interior returns; keep it as a logged safety net + assertion, don't
  delete until a cross-area survey proves no palace/cave relies on the same
  `val(...)` pattern (`CONNECTIONS §3 Phase 3`).
- **`TownDoor1_SPR` leaf** has no extractable PNG (runtime tile assembly) →
  door-art fidelity has a hard ceiling; record in DEFERRED.
- **Costume / Bulblin sprites** missing → normal-town Jack/Zoey/Barb/Jill are
  exact; costume variants are a known art gap.
- **GM LIMIT counts ALL live NPCs**, port counts only the townsfolk group — minor
  over-spawn in NPC-dense towns; faithful fix counts all town NPCs vs LIMIT 8.
- **Randomizer / quest-2 / Bulblin towns / cucco** remain OUT of scope (project
  decision); their exit-rando and dialogue-rando branches are correctly ignored
  for quest 1.

---

## 6. SUGGESTED EXECUTION ORDER (when coding resumes — separate, gated batches)
1. Wave 1a + 1b (extractor/data) — smallest, unblocks everything, diff-gated.
2. Wave 2 (ver threading + townsfolk cross AI) — most visible town win.
3. Wave 3 (one-page dialogue + `-P` cost) — kills the `-P` leak + wrong pages.
4. Wave 4 (door ceremony re-key + NPC_5 gating) — depends on 1 + 3.
5. Wave 5 (art/optional) — polish; door leaf likely deferred.
Each batch: read the cited GML, port literals verbatim, add probe checks with
GML-derived expected values, run the 7-probe suite + soaks, end with an eyeball
list. No batch crosses a wave boundary.

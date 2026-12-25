# Cosmetic-tail batch (session 40i, 2026-07-18) — five DEFERRED rows

STATUS: `[ ]` open · `[~]` coded, unverified · `[x]` verified.
User-queued 2026-07-18: DEFERRED :598 drip overdraw, :655 brick checker,
:728 fast-travel door recolor, :733 door-draw open visuals, :749
`--overworld` boot OOB. (:706 — the no-display environment note — is a
standing constraint, not a work item; the batch ends with the usual
eyeball list.) Leader read-pass done this session; all citations below
leader-verified against the GML.

## C1 — Drip-source 4-tile overdraw (DEFERRED :598)

- [x] C1-READ (leader, 40i): **Draw** (Spawner_Drop_draw, whole file):
      4x `draw_background_part(TILESET, srcx_i, srcy_i, 8, 8, dst_i)`
      pal-swapped `palidx`, gated `can_draw_self`. Dst cells
      (dg_XY_RM, init2:174-182) = (xl,yt), (xl+8,yt), (xl,yt+8),
      (xl+8,yt+8), each + `draw_yoff` (constant 0 — set once init2:171;
      verify no update writes). Depth -24 (init2:155 — ABOVE room
      tiles). `palidx` = spawn `_pal_idx` ?? PI_MOB_RED (init2:146-153).
      **Source cells** (dg_XY_TS): TWO lanes —
      (a) AUTHORED (init2:4-21): `global.DropSpawner_dm`
      `_Drop_Spawner<rm>_{Tileset_,TSRCA,TSRC9,TSRC6,TSRC5}` rows,
      decode srcx=(tsrc&15)<<3, srcy=((tsrc>>4)&15)<<3, cell order
      A,9,6,5 = TL,TR,BL,BR. Rows are computed in
      scene_enter_add_tiles:462-505 while ADD-tiles stream in (only
      when the room has a drop spawner; first qualifying add wins):
      ts==8 art with (tsrc>>4)&15 in 0..4 and tsrc&15 in 0..3 →
      TL/TR=(tsrc&240)|{2,3} if (tsrc&15)>=2 else |{0,1},
      BL/BR=(tsrc&240)|{4,5}; OR dungeon-pool ts {6,15-21,23-30} with
      tsrc 224-227 → TL/TR={226,227} if tsrc in {226,227} else
      {224,225}, BL/BR={240,241}.
      (b) FALLBACK (init2:22-123): `_ts_nums = 3772903665` ($E0E5F1F1),
      solid-above variant (init2:25-29: dg_solid at (xl>>3, (yt>>3)-1)
      or +1 col) → keep low 16 bits, top = $E2E8 (3806527488); byte i
      (MSB-first) → srcx=(b&15)<<3, srcy=(b&240)>>1. TILESET by
      dungeon_num 1-7 → backgrounds 15-21 (S4 `_Dungeon_Num` OVERLAY
      honored, init2:32); non-dungeon rooms: spawn `_Data*` `_Type`
      0→21, 1→15, 2→16, 3→17, 4→22, default 15 (init2:66-114).
      ⚠ init2:60-62 `_Rando_Tileset_` re-read out of f.dm_rando is a GM
      DEAD READ (S3 finding: those rows live in the tileset SIDECAR
      map) — the overdraw stays UN-swapped under the tileset rando.
- [x] C1-CODE (SHIPPED 40i, agent A): extractor emits `godot/data/drip_overdraw.json` — per
      drip room the AUTHORED lane result (replay the
      scene_enter_add_tiles:462-505 scan over the room's authored
      tile-add rows; rooms with no qualifying add get no entry) — plus
      whatever static inputs the runtime fallback needs that spawns
      rows don't carry. Runtime: the ported dripper object draws the
      2x2 block per the GM math (authored row → else fallback:
      port solid-grid check + Player.current_dungeon w/ the S4 overlay
      + `_Type` extras), pal-swapped `_pal_idx` ?? MOB_RED, z above
      room tiles (~GM depth -24), keep UN-swapped under tileset rando.
- [x] C1-VERIFY (4 dp2_ pins probe_enemy_ai; MazIs_077 + EastA_135 soaks clean): pins (fallback decode $E0E5F1F1 + the solid-above
      variant; tileset pick per dungeon/`_Type`; an authored-lane room
      row vs hand-derived cells); vanilla soak of a drip room
      (MazIs_077 / EastA_135 lanes exist from #204).

## C2 — Dungeon brick 72/168 checker (DEFERRED :655)

- [x] C2-READ (leader, 40i): **The live half** is ADD-LANE ONLY
      (scene_enter_add_tiles:440-460, inside the add-tile loop):
      dungeon-pool ts {6,15-21,23-30}, tsrc in {72,73,88,89} (A1=72)
      or {168,169,184,185} (B1=168):
      `_offset1 = ((tsrc>>4)&1) != (row&1)`; if `clm & 2 ||
      (row+_offset1) & 2`: tsrc += 2 (A family) else += 36 (B family).
      Base room art is authored WITH the pattern — only tiles ADDED at
      runtime would miss it. **[CORRECTED by the 40i census, agent A +
      leader PIL check: the base art is authored with the BASE tile and
      the +2/+36 TARGET cells are byte-identical duplicates in every
      dungeon-pool sheet (two cells differ by 1 of 64 near-black px) —
      GM's checker is a visual no-op in this game's art; the "pattern"
      never visually existed. Same no-code outcome, refined mechanism.]** **The ceiling-bottom half is GM DEAD
      CODE**: the only consumer of `dl_ceiling_bottom_rc`
      (g_Room_Start:932) sits behind a literal `if (0 && ...)` —
      nothing owed, record it.
- [x] C2-CODE (census RESULT = NO CODE OWED, 40i agent A + leader pixel check): FIRST census the authored tile-add rows
      (port bakes adds at extraction): count add rows in dungeon-pool
      tilesets whose tsrc hits the 8 checker values. If ZERO, the row
      closes as "no affected content" with the census as evidence. If
      nonzero, apply the checker mutation at BAKE time in the add-tiles
      extractor (replaying :440-460 with the add's clm/row) + regen the
      affected tile JSONs (diff-gate: only checker cells change). Also
      verify the R7 burnables runtime ingest never adds checker-range
      dungeon bricks (bushes ride other tilesets — cite it).
- [x] C2-VERIFY (census recorded; leader PIL spot-check: every +2/+36 target byte-identical except two 1-of-64-px near-black cells): census numbers recorded here + DEFERRED; if code
      shipped, a pin on one mutated cell + the tile-JSON diff.

## C3 — Fast-travel torch per-town palette (DEFERRED :728)

- [x] C3-READ (leader, 40i): GM g_Room_Start:815-863 — for the Exit
      matching `dm_rm[town_name + "_FastTravel_ExitA"]` with a
      `goToExitName_FastTravel_Exit_Datakey` AND **live `open`**:
      `GameObject_create(xl-12, yt-4, 219 TorchA, ver 3, -1, _pi)` +
      Torch_ignite. The "recolor" IS the torch palidx — per-town `_pi`:
      default/Mido/Old_Kasuto/Bulblin/Saria→see table: default BGR3;
      _Rauru BGR4, _Ruto BGR4, _Saria BGR2, _Mido BGR3, _Nabooru BGR4,
      _Darunia BGR1, _New_Kasuto BGR4, _Old_Kasuto BGR3, _Bulblin BGR3.
      The port already spawns this torch (main populate, extractor
      `fast_travel` stamp, same -12/-4 offsets) but colors it with the
      blanket `bgr1_material` and gates on AUTHORED open.
- [x] C3-CODE (SHIPPED 40i, agent B: _FT_TORCH_MAT table + the shared _exit_open_live helper): (1) per-town PI: torch material = the room's PI_BGR<n>
      material per the GM table (current_town keyed; the scene build
      already carries per-BGR materials — locate the API/meta). (2) the
      spawn gate resolves `open` LIVE: overlay `<exit>_Open` first
      (Exit_construct:43-44 order, the 40e _check_exits idiom) + the
      port's opened/closed latches, not the raw authored flag.
- [x] C3-VERIFY (3 ft_ pins probe_ui; TownA_007 torch BGR3 + closed-town suppression soaks): pins (the 9-town PI table; overlay-open gate on/off);
      TownA soak.

## C4 — Door-draw open/shut visuals (DEFERRED :733)

- [x] C4-READ (leader, 40i): GM Exit_draw: (1) `doorway_spr` (set in
      Exit_construct:67-85: Bulblin shut leaf, else `_Door_ID` 0 →
      Doorway1_SPR / 1 → sprite 717) drawn at xl+xoff,
      ((yb−yoff)>>2)<<2 + yoff2 with exit palidx
      (`_Palette_Idx` ?? room palidx, construct:86); (2) **the open
      hole**: `if (open && is_draw_open_exit)` draw sprite 525
      stretched ww x 32 in C_BLK1 at (xl, (((yb>>3)-1)<<3) - 32) —
      `is_draw_open_exit` = the authored `_Draw_Open_Exit` row
      (12 sites: 11 rm_data_init_Town_A + 1 West_A). GM's `open` here
      is the LIVE Exit open (overlay + FastTravel03/reen latches) — the
      DEFERRED ask is exactly that the ART follow live open.
- [x] C4-CODE (SHIPPED 40i, agent B: extractor draw_open 12 / door_id 5 / pal_idx 5, additive diff-gated; C_BLK1 hole + doorway sprites — census showed the baked art leaves the 2-wide opening EMPTY, so sprites ship, no double-draw): extractor adds per-exit fields to spawns.json
      (`draw_open` from the 12 authored rows; `door_id` + `pal_idx`
      from the data_exit parse — read data_exit for the arg/tracked-var
      that feeds :123; regen diff-gate = additive fields only). Port
      draws, per room build: the C_BLK1 ww x 32 hole for exits with
      draw_open whose LIVE-resolved open (overlay `_Open` +
      opened/closed latches) is true. Doorway sprites (`door_id`) are
      CENSUS-GATED: first check whether the baked room art already
      carries the doorway art at those cells (compare a Door_ID exit's
      tile JSON region) — if art is baked, drawing the sprite would
      double-draw: record instead of code. Bulblin's shut leaf already
      ships (40g-adjacent lane) — untouched.
- [x] C4-VERIFY (4 do_ pins probe_ui; TownA_007 1 hole, PalcZ_009 2 doorways, closed towns 0, rando TownA_066 clean): pins (draw_open census count; live-open resolution
      incl. an overlay-closed case); town soak; rando town soak
      (S5 seed) eyeballs ride #155.

## C5 — `--overworld` / `--owcell` + `--play` boot OOB (DEFERRED :749)

- [x] C5-READ (leader, 40i): boot lane main:1022-1042 — `--overworld`
      → `_show_overworld()`, `--owcell` → `_enter_ow_mode`, then
      `--play` (auto_play) unconditionally calls `_spawn_player()`,
      which probes the SIDE-SCROLL solid grid of `current` — the OW
      map node — and indexes `player.solid[row * w + cx]` with w/h
      derived from `map_size_px` meta ≠ the OW grid → OOB
      (_spawn_player:3629-3630 today). A side-scroll player has no
      business on the OW map (the OW player spawns via
      _enter_ow_mode).
- [x] C5-CODE (SHIPPED 40i, agent B: boot gate + bounds guard; OOB reproduced first): skip the side-scroll spawn when the boot put us on the
      OW: gate the `auto_play` call site (not `--home`, which is a
      scene boot) on `not overworld and ow_start.x < 0`; plus a cheap
      belt-and-braces bounds guard in _spawn_player's probe loop.
- [x] C5-VERIFY (both lanes 0 SCRIPT ERROR, leader re-run): `--overworld --play` and `--owcell=… --play` boots
      exit clean (no OOB, no SCRIPT ERROR); the plain `--owcell` soak
      lane unchanged; suite 7/7.

## Batch wrap

- [x] Suite 7/7 zero SCRIPT ERROR (leader re-runs after each merge);
      soaks per-slice; export; DEFERRED rows :598/:655/:728/:733/:749
      ticked with ship notes (incl. the C2 dead-code record); HANDOFF
      40i block + eyeball list; memory.

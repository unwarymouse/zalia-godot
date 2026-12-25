# RESEARCH — the OVERWORLD TAIL (bait, boots, hammer, fall scenes, View&2 camera)

Research-only doc (2026-07-10). Nothing was modified. GML ground truth is
`ZALiA-src/scripts/*.gml` (preferred; same build as `extracted/code/` per
EXTRACTION_FIDELITY_AUDIT.md). Data ground truth is
`game/ow_tile_data/OverworldData01.txt` — a `json_encode` map of `ds_grid_write`
hex blobs + the nested per-cell `dm` string under key `_Map0`
(`Overworld_init_data_2.gml:14-57` loads it; `OVERWORLD_INIT_METHOD = 3`,
`Overworld_Create.gml:32`). All grid/dm numbers below were decoded from that
file in this session with the `extract_ow_tsrc.py` grid decoder
(header `<III` + per-cell `uint32 tag` + `double`/`int64`).

**Size estimates:** Bait **S** · Boots **M** (walkability fix **S**, sparkles
are the bulk) · Hammer **L** · Fall scenes **M** · View&2 camera **S**.

**SCOPE FENCE:** Anarkhya (the alt-overworld) is EXCLUDED pending a user
ruling. Its hooks are only *noted* where they interleave the code below:
`Overworld_Step.gml:154-159` (New-Kasuto reveal), `:204-217` (boulder rubble),
`:258-263` (circle hole), `:539-544` (river devil), `:566-571` (three-eye);
`Overworld_Create.gml:317-333` (grids/constants); `g_Room_Start.gml:698-713`
(transit re-apply incl. its own boots list `dg_anarkhya_tsrc_boots`).
Randomizer (`RandoTSRC_active`, `dm_Rando_TSRC`, warp destinations, Rauru-pass
`Rando_RauruPass_VER`) and quest-2 are out as ever.

Reading conventions (project law): OW tiles are 16 px (`T_SIZE = $10`,
`Overworld_Create.gml:79`); an `owrc` packs a cell as `(row<<8)|clm`; `tsrc`
packs a tile as `(tileset_idx<<8)|tile` where tileset 4 = `ts_Overworld_1`
(static) and 5 = `ts_OverworldAnim01` (animated water). Grid blobs are
COLUMN-major (`index = clm*256 + row`). Item bits
(ZALiA.project.gmx:16157-16169): `ITM_BOOT = $08`, `ITM_HAMM = $40`,
`ITM_MEAT = $800 = 2048` (the "bait" bit — there is no ITM_BAIT/ITM_HAMR;
port `items.json` row `ItmAB` already carries `bit 2048, type "_MEAT"`).

---

## 1. BAIT — the meat item lures encounter blobs (`f.items & ITM_MEAT`)

**Size: S.** Bolt-on to the already-faithful blob system; ~5 state vars, one
draw, three touch points.

### 1.1 GML truth

State (`Overworld_Create.gml:224-233`):

```
BAIT_SPRITE    = dm_ITEM meat sprite (fallback spr_Item_Meat_1a)
BAIT_DURATION1 = $100        // 256 frames the meat stays down
BAIT_timer     = 0
BAIT_countdown = 2           // hostile-wave fuse until the first drop
BAIT_owrc/ow_x/ow_y          // where the meat lies (tile + centre px)
```

Every read of the bait state, exhaustively:

1. **Timer tick** — `Overworld_enc_spawn_update.gml:16-17`: `BAIT_timer--`
   every OW frame. This sits BEFORE the raft gate (`:22-26`) so it ticks while
   rafting, but AFTER the flute gate (`:4`) so it freezes during the tune.
2. **Fuse** — `:228-238`: inside the spawn pass, when the FIRST hostile blob
   of the pass is placed (`if (!_enemy_spawned)` guard, hostile =
   `isVal(type, ENC_WEAK, ENC_STRG)`): if `f.items&ITM_MEAT && !BAIT_timer &&
   BAIT_countdown` → `BAIT_countdown--`. Once per hostile-spawning pass.
3. **Drop** — `:243-265`: per slot iteration, if `_enemy_spawned &&
   f.items&ITM_MEAT && !BAIT_timer && !BAIT_countdown && (!mot ||
   mot==MOT_WALK)`:
   - `BAIT_countdown = 3`; with 1-in-4 chance (`!irandom($3)`) add
     `sign_(!irandom($1))` = ±1 (remember `sign_(0) = -1`) → next fuse ∈
     {2,3,4}. Plain GM `irandom`, NOT the NES RandomOG cascade.
   - `BAIT_timer = $100`.
   - `BAIT_owrc = pcrc` shifted ONE TILE OPPOSITE `pc_dir` (`:258-259` —
     "Place the MEAT 1 tile behind PC"); `BAIT_ow_x/y` = that tile's centre
     (`(<<4) + 8`, `:261-264`).
   Because the fuse decrement (2) runs earlier in the same pass, the drop can
   fire in the same pass that zeroes the fuse — i.e. the meat appears on the
   2nd-3rd hostile wave after acquiring it / after the previous meat expired.
4. **Spawn-side aim** — `:283-288`: while `BAIT_timer`, HOSTILE blobs
   (`isVal(type, ENC_WEAK, ENC_STRG)`) spawn on the meat's side of the PC:
   `_val = abs(_val) * sign_(BAIT_ow_x - pc_ow_x)` (x-axis slots), y analog.
   Fairies keep the normal alternating sign. No spawn-RATE or count change.
5. **Homing target** — `Overworld_enc_inst_update.gml:41-45`: the shared blob
   target becomes `pc_draw_pos + (BAIT_ow − pc_ow)` = the MEAT tile centre,
   for every blob (fairies never home anyway, `:129`).
6. **Never-wander** — shipped `_UpdateMovementDir_VER == 2` (`:14-15` sets 1
   then immediately 2 — VER 2 is live). In VER 2 (`:127-162`) the
   random-wander fallback fires only `if (!BAIT_timer && _DISTX>$20 &&
   _DISTY>$20)` — so while bait is down, every non-fairy blob (once
   `g.counter1 >= $40`) homes on the dominant axis toward the meat, every
   16-frame re-aim (`:49`). (VER 1 reference: `:108-115` — bait = chase on
   the larger-distance axis.)
7. **Anti-flee** — the difficulty nerf valve (`:322-353`, 50 % chance to flip
   one blob away when all homed) is gated `!BAIT_timer` (`:325`) — never
   fires while the meat is down.
8. **Draw** — `Overworld_udp.gml:65-71`: `BAIT_can_draw = (room C && !exit)
   && BAIT_timer`, draw pos = PC draw base + world offset;
   `Overworld_Draw.gml:191-194`: `draw_sprite_(BAIT_SPRITE, 0, x, y,
   global.PI_MOB_ORG)`.
9. **Resets** — `Overworld_Room_Start.gml:48-51` (every OW entry: timer/owrc
   /x/y ← 0; countdown NOT reset — it keeps its running fuse) and
   `Overworld_Step.gml:643-646` (flute-warp arrival — randomizer path, out of
   scope). Not saved.

What bait does **not** do: no speed change, no spawn-rate change, no effect on
the catch box (10×16 PC-centred, unchanged), no effect on fairies.

### 1.2 Data reality

None — bait is pure code + the `ITM_MEAT` bit. No extractor work.

### 1.3 Port integration sketch

The blob system is already faithful (`main.gd:1091-1259` spawn pass,
`ow_monster.gd:42-90` inst update) and its docstring already declares the gap
(`main.gd:1102-1104` "DEVIATIONS … BAIT item attraction unported").

- State on Main (OW-mode fields next to `_ow_spawn_timer`): `_bait_timer`,
  `_bait_countdown := 2`, `_bait_cell: Vector2i`, `_bait_px: Vector2`.
- `_ow_spawn_pass()`: tick `_bait_timer` at the top (before the spawn gate,
  mirroring `:16-17`); on first hostile placement run the fuse (2) and drop
  (3) rules — drop cell = `ow_player.cell()` minus the move_dir sign;
  placement sign override (4) where `val` is signed.
- `ow_monster.tick_blob()`: accept a target override (`pl.pos + bait_offset`)
  and a `bait_active` flag → skip the far-both-axes wander escape (6);
  `_tick_ow_monsters()`: skip the `flip_away` valve while bait is down (7).
- Draw: a tiny Node2D (same pattern as OWMonster `_draw`) with
  `spr_Item_Meat_1a`, z 49, PI_MOB_ORG palette.
- Reset in `_enter_ow_mode()` (timer/cell only — countdown persists, 9).
- RNG: fuse reset uses plain `randi()` (GM `irandom`), spawn-side/homing reuse
  GmRandom exactly as today.

### 1.4 Probe pins (GML-derived)

- `BAIT_DURATION1 = 256`; initial fuse 2; post-drop fuse ∈ {2,3,4} with
  P(3) = 3/4, P(2) = P(4) = 1/8 (`:251`).
- Drop cell = exactly 1 tile opposite `pc_dir` (test all 4 dirs).
- While bait active: a hostile spawn pass places all hostiles on the meat's
  side; a blob at (meat + (40,0)) re-aims x-toward the meat, never random.
- Meat expires after 256 frames; valve blob-flip never happens while down.

### 1.5 Open questions

- None blocking. (Where the meat is *acquired* is quest-item territory —
  RESEARCH_QUEST_ITEMS.md; the bit itself is already in `items.json`.)

---

## 2. BOOTS — water walking + the water sparkle (`f.items & ITM_BOOT = $08`)

**Size: M** — the walkability *fix* is S (extractor + one condition); the BTI
sparkle subsystem is the bulk.

### 2.1 GML truth — what the boots actually unlock

The Overworld_Step walk gate (`Overworld_Step.gml:68-77`) reads `dg_solid` at
the target cell: walk if `!_val || !isVal(_val, OST_SOLID1, OST_SOLID2)`
($01/$02), and inside that, need boots only when
`isVal(_val, OST_BOOTS1, OST_BOOTS2)` ($11/$12, gmx:16146-16149).

**The OST_BOOTS branch is DEAD in the shipped build.** Decoded census of
`dg_solid_def` (OverworldData01.txt): values are ONLY `0` (7,981 cells) and
`1` (57,555 cells) — `$11/$12` never occur, and no script ever writes them
(repo-wide grep: only Overworld_Step + its debug read OST_BOOTS).

The live mechanism is a **tile-change event**:

- Tiled layer `BOOTS01` authored 411 cells, baked as grid
  `dg_ChangeTiles_Boots` (411×8; rows per cell:
  `[owrc, solid=0, tsrc=$0580 (TSRC_WATER01 = deep water, ts 5 tile $80),
  ts, 0,0,0,0]`; build: `Overworld_init_data_1.gml:757-772`).
- `Overworld_tile_change_2a("BOOTS01")` (whole file) walks the grid and sets
  `dg_solid[cell] ← 0`, `dg_tsrc[cell] ← $0580`. Called from exactly two
  places: `Item_update_1.gml:50` (the instant the BOOTS item is picked up)
  and `g_Room_Start.gml:623` (re-apply after the town/palace transit reset,
  `if (f.items&ITM_BOOT)`).

So: **with boots, exactly the 411 authored cells become walkable (solid 0),
keeping the deep-water graphic; all other deep water stays solid even with
boots.** Census: 410 of the 411 sit on solid deep water (`$0580`, solid 1);
one authored outlier — owrc `$8996` (clm 150, row 137) — is a walkable land
tile `$0408` that the event *repaints as deep water* (faithful oddity).
Total solid deep-water cells in the world: 48,715; only these 410 open up.

Movement speed is unchanged on water. Swamp slow-down (tsrc low byte
$38-$3B → `MOVE_SPD_2`, `Overworld_Step.gml:85-99`) has NO boots interaction:
`move_SPEED3` ("Faster swamp speed with BOOTS", `Overworld_Create.gml:208`)
is declared but never used outside a commented line and the randomizer branch.

### 2.2 PORT DEFECT (check requested by the task)

`extract_ow_tsrc.py:66-73` types walkability as: solid raw 0 → walk; solid
AND (ts 5, tile 128) → **2 = boots-water**; else 1. `ow_player.gd:95-103`
(`cell_blocked`) passes type 2 whenever `Player.items & 8`. Result: the port
lets booted Link walk **all 48,715** solid deep-water cells — the entire
ocean — instead of the 411 authored crossings. Fix = restrict type 2 to
`dg_ChangeTiles_Boots` membership (see 2.5).

### 2.3 GML truth — the sparkle draw

TWO systems exist; ONE is live (`BootsTileIndicator_VER = 2`,
`Overworld_Create.gml:739`):

- **WaterSparkle (VER 1 — computed but never drawn).** `WaterSparkle_refresh`
  is still called on each arrival at a new cell with boots
  (`Overworld_Step.gml:405-410`) and on its own loop timer (`:686-697`), and
  fills `dg_WaterSparkle` for the plus-shaped neighborhood — but its only
  draw is the `case 1` branch of `Overworld_Draw_BootsTileHint.gml:8-54`,
  dead under VER 2. Port: skip entirely.
- **BTI — Boots Tile Indicator (ACTIVE).** Comment at
  `Overworld_Create.gml:690-691`: "Draw indicator on walkable water tiles
  that are always deep water graphic."
  - Build (`Overworld_Create.gml:749-790`): per authored cell a `dg_BTI` row
    `[owrc, counter, phase0, pix0, phase1, pix1, phase2, pix2]`; `pixN` packs
    4 random 8×8-quadrant pixel positions from `dl_WaterSparkle_RC2`
    (`:706-735`). Constants: `BTI_DURATION0 = $0A`, `1 = $10`, `2 = $20`,
    `3 = $1A` (D0+D1), `4 = $4E` ((D3+D0)*3), `5 = $6E` (declared, unused).
  - Per-frame update (`Overworld_Step.gml:699-799`, gated `f.items&ITM_BOOT`,
    skipped while `flute_timer`): build the plus-shaped set {on, E, W, S, N}
    of the PC's cell intersected with `dl_BTI_OWRC` (`:704-736`). For every
    one of the 411 rows: adjacent → `counter++`, and past `$20` it wraps as
    `counter = $20 + (excess mod $4E)` (`:745-752`); not adjacent →
    `counter--`, cut to 0 once below `$20` (`:756-763`). Rows with
    `counter >= $20` join the draw list `dl_WaterSparkle_idx` (`:767-771`).
    Each of 3 staggered groups `j`: a fresh random pixel set is rolled when
    `(App_frame_count − j*$0A) mod $1A == 0` (`WaterSparkle_get_new_rc.gml`);
    the group's phase (`:783-789`) — needs `counter−$20 ≥ ($1A+$0A)*j` to be
    eligible — is `1` (draw at pixel) while `frame_in_cycle < $0C`, `2`
    (draw shifted +1,−1) for the next 4 frames, `0` (off) for the remaining
    $0A of the $1A cycle.
  - Draw (`Overworld_Draw.gml:83` → `Overworld_Draw_BootsTileHint.gml:63-120`
    case 2; gate `Overworld_udp.gml:298` = room C && boots): for each listed
    cell in view, group j draws single WHITE pixels (`draw_point_colour(x, y,
    p.C_WHT1)`) at its packed quadrant positions, filtered to quadrants
    j0→{0,3}, j1→{1}, j2→{2} (`:98-103`); phase 2 offsets +1,−1.
  Net effect: standing on/next to a boots-water cell for ~32 frames fades in
  up to 4 twinkling white pixels per tile, cycling every 26 frames, ramping
  through the 3 groups the longer you stand; fades out over ~32 frames after
  you leave.

### 2.4 Data reality

`dg_ChangeTiles_Boots` (411 cells) lives in OverworldData01.txt as a
`ds_grid_write` blob — the exact format `extract_ow_tsrc.py::_decode_grid`
already parses. Sample owrcs: $3030, $3031, $3131, $3132, $3232, $385F …;
outlier $8996. No Tiled parsing needed.

### 2.5 Port integration sketch

1. **Walkability (the defect fix, S):** extend `extract_ow_tsrc.py` to decode
   `dg_ChangeTiles_Boots` and mark type 2 ONLY for member cells; all other
   solid deep water becomes plain type 1. `ow_player.cell_blocked` is already
   correct against the fixed data (`items & 8` passes type 2). Query-time
   `items&8` vs GM's write-on-pickup is behaviorally identical (the GM event
   always runs by the time the OW is playable: pickup `Item_update_1:50`,
   transit `g_Room_Start:623`). Also honour the outlier: its cell should
   *render* deep water once boots are owned (GM swaps dg_tsrc) — optional
   1-cell visual, worth keeping for fidelity.
2. **Sparkles (M):** new `ow_boots.json` (cells list) via the same extractor
   run; a small `ow_sparkle.gd` Node2D owned by Main in OW mode holding the
   `counter/phase/pixels` per cell (a Dictionary keyed by owrc is fine — GM
   iterates all 411/frame; trivial cost). Draw = white 1-px rects at OW cell
   origin + packed offsets, z above tiles. Use `Palette` C_WHT1. Follow
   `Overworld_Step.gml:699-799` mechanically (the phase/threshold math above
   is fiddly — port it verbatim, don't paraphrase).
3. `flute_reset_session`-style hygiene is NOT needed: the 411 cells' openness
   derives from `items&8` at query time; the sparkle state can simply reset
   when OW mode is entered.

### 2.6 Probe pins

- Extractor: 411 member cells; solid-type census after fix =
  {0: 7,981+411 effective walk w/ boots, 2: 411}; world deep-water solid
  count 48,715; outlier owrc $8996 present.
- Walk: booted Link enters $3030 (member) but is blocked on an adjacent
  non-member deep-water cell; bootless Link blocked on both.
- Sparkle: counter reaches draw threshold exactly 32 adjacent frames after
  arrival; group 1 becomes eligible at counter $20+$24; pixel cycle period 26
  frames (12 on + 4 shifted + 10 off).

### 2.7 Open questions

- Whether the sparkle should also run during the raft ride (GM: yes — the
  block is only flute-gated). Low stakes.

---

## 3. HAMMER — boulders, forests, hidden town/house, the Boulder Circle
(`f.items & ITM_HAMM = $40`)

**Size: L** — instant tile-swaps are easy, but this drags in: the OW
tile-event plumbing generalization, a new extractor slice, TWO hidden-place
reveals, and the Boulder-Circle quest (save fields + new-game shuffle + NPC
hint + a fall-scene hole).

### 3.1 GML truth — trigger and shape

`Overworld_Step.gml:117-133`: while standing still (`!dest_dist`), on a
fresh A/B press (`Input.pressedC`), the **Jump** button with `f.items &
ITM_HAMM` and `_C1` (`!dest_dist && !exit_owrc && !flute_timer`) hammers the
**FACED tile** (`pc cell + dir sign`; `pc_dir` = last held direction,
`:24-30`). The effect is **INSTANT** — no swing timer, no hammer pose
(`Overworld_udp.gml:34` keeps the ordinary walk-sheet index), only the
`dk_BlockBreak` sound + the tile swap via `Overworld_tile_change_1a`
(whole file: `dg_tsrc ← tsrc`, `dg_solid ← 0` — the `*solid` arg defaults 0,
`:18-22` — and the drawn tile is deleted/rebuilt `:27-31`).

The branch ladder, in checked order:

| # | Condition (faced cell) | Effect | Cite |
|---|---|---|---|
| a | owrc == `dm[MK_OWRC_TWN_NEWK1]` (`"_OWRC_New_Kasuto01"`, gmx:16857) && `!_Open` | `_Open=1`; tile → `(4<<8)\|TSRC_TOWN08` = `$0472` (town, green roofs); BlockBreak + Fanfare | `:144-161` |
| b | `dm["_Forest_Hammer"+owrc]` exists — value `"_Forest_Hammer_NNNN"` switch | case `$0101`: if `!_Open` → `_Open=1`, tile → `(4<<8)\|TSRC_HOUSE04` = `$04EF` (single house), "_Secret" jingle + BlockBreak. default: tile → `$0420` grass + BlockBreak | `:162-188` |
| c | tsrc low byte == `TSRC_TREE01 = $30` EXACTLY (forest; NOT the $31-$33 tree variants) | tile → `(4<<8)\|TSRC_GRAS01` = `$0420` (field); BlockBreak | `:189-195` |
| d | tsrc low byte in `[$60..$67]` (`TSRC_BOUL01`+0..7) | tile → `dm[owrc+"_TSRC_Under_Boulder"]` else default `(4<<8)\|TSRC_PATH03` = `$04D5`; BlockBreak | `:196-217` |
| e | (inside d) Boulder-Circle bookkeeping | see 3.3 | `:219-267` |

No P-bags, XP, or item drops anywhere in the ladder — the rewards are the
revealed places themselves.

### 3.2 Data reality (all decoded from OverworldData01.txt this session)

**18 boulders** (`dg_boulders` 18×4: `[owrc, state=1, under_tsrc, 0]`; the
same under-tiles are ALSO in `_Map0` as `<HHHH>_TSRC_Under_Boulder`):

| owrc | clm,row | under-tile | note |
|---|---|---|---|
| $6057 | 87,96 | $04D5 path | |
| $655D | 93,101 | $0420 grass | |
| $6D31 | 49,109 | $0438 swamp | |
| $7456 | 86,116 | $04D5 path | |
| $8597 | 151,133 | $0424 | |
| $AE32 | 50,174 | **$04C8 HOLE** | → `_DthMt_1A` exit '80', `_Fall_04` (see §4) |
| $EBB7 | 183,235 | **$04C8 HOLE** | → `_EastA_A1` exit '80', `_Fall_04` |
| $0F6A / $106B / $0E6A | 106,15 / 107,16 / 106,14 | $0424 | the 3-boulder cluster |
| $BE3E $BF40 $C141 $C340 $C43E $C33C $C13B $BF3C | (62..65, 190..196) | $0584 (ts 5 tile $84 = TSRC_WATE02 shallow water) | the 8 CIRCLE boulders, positions N, NE, E, SE, S, SW, W, NW in list order |

Boulder cells are solid ($01) before the smash; the under-tile write plus
`dg_solid ← 0` opens them.

**Hidden town (New Kasuto):** marker `_OWRC_New_Kasuto01 = 38328 = $95B8`
(clm 184, row 149) — a walkable forest tile `$0430`; `_Map0`:
`_Open/_Open_Default = 0`, `_RmName = _TownA_12`, exits `95B8xx_Exit =
_TownA_1220` for all 4 walk dirs, `AccessRm 20202020`. The hammer is the ONLY
opener (the exit gate `Overworld_Step.gml:479-491` requires `_Open`).

**Hidden house ("CUCCO spell secret"):** `_OWRC_Forest_Hammer_0101 = 34183 =
$8587` (clm 135, row 133), forest `$0430`, `_Open_Default = 0`, `_RmName =
_EastA_70`, exits `_EastA_7020`. NOTE the destination's *content* is the
cucco secret (cucco is OUT of scope by user ruling) — but the reveal itself
is plain hammer plumbing and the scene already exists in the port's scene
set; port the reveal, leave the scene's cucco content wherever it stands.

**Forest smashes** need no data at all — any `$30` tile world-wide qualifies.
(The two hidden cells above also sit on `$30`; their branches are checked
first, so they become town/house, not grass.)

### 3.3 GML truth — the Boulder Circle quest (`Overworld_Step.gml:219-267`)

- Authoring: circle owrcs baked as `_OWRC_Boulder_Circle_01..08` (see table);
  center `BoulderCircle_center_OWRC = $C13E` = NORTH owrc + $0300
  (`Overworld_init_data_1.gml:1191`, baked literal
  `Overworld_init_data_2.gml:2784-2792`); center tile constant
  `BoulderCircle_center_TSRC = (4<<8)|TSRC_HOLE01 = $04C8`
  (`Overworld_Create.gml:308-312`).
- Per NEW SAVE, `new_quest_init_puzzles.gml:20-52` shuffles the 8 compass
  names and stores in `f.dm_quests` (SAVED): `_Boulder_Circle_OrderNN` =
  compass index 1..8 where 1=N, 2=NE, … 8=NW, plus `_OrderNN_Dialogue` (the
  NPC hint text, consumed by `update_Dialogue.gml:289` — cross-ref
  RESEARCH_QUEST_DIALOGUE.md). `_Boulder_Circle_Complete` defaults 0
  (`init_save_data1.gml:11`).
- Breaking any circle boulder appends its list-index+1 to
  `dl_BoulderCircle_broke_order` (`:223`). When the count hits EXACTLY 8, the
  sequence is compared to the saved order (`:225-238`); on a match:
  `_Complete = 1` (saved), the CENTER cell swaps to the hole `$04C8`
  walkable + "_Secret" jingle (`:240-256`).
- Re-arm: on EVERY overworld entry (`g_Room_Start.gml:734-765`, `_ROOM_C`)
  all 8 circle boulders restore to defaults and `broke_order` clears — the
  order must be completed in ONE overworld visit ("so player doesn't have to
  go all the way to diff area and back", comment `:735-736`); when
  `_Complete`, the center hole re-applies every OW entry (persistent).
- The center `$C13E` carries authored exit data (`_Map0`): `_RmName =
  _DthMt_31`, exits `C13Exx_Exit = _DthMt_3180`, `_Open_Default = 1`,
  `_CutScene = _Fall_04` — the gate was never `_Open`, it was the SOLID
  mountain tile ($0410, solid 1); the hole reveal makes it walkable and
  stepping on it exits with a DOWN fall scene (§4).

### 3.4 Persistence model (matters for all of a-e)

`dg_tsrc`/`dg_solid` and the `dm` `_Open` flags persist across CAVE and
ENCOUNTER transitions but reset on TOWN/PALACE/file transit
(`g_Room_Start.gml:605-649`: grids ← defaults `:621-622`, every `_Open` ←
`_Open_Default` `:627-640` — the comment names this explicitly: "So that
Palace 6 and New Kasuto don't stay 'Open'"). So smashed trees/boulders and
the revealed town/house re-hide after visiting any town or palace — including
New Kasuto itself. Only the Boulder-Circle hole (via the saved quest flag)
survives. The port already implements exactly this reset shape for the flute
(`ow_player.gd:74-91`, `flute_reset_session` `:334-352`) — hammer swaps must
ride the same latch/reset mechanism, as DEFERRED.md:76 anticipates
("generalize the choke point when boulders/hammer/boots OW tile events
port").

### 3.5 Port integration sketch

1. **Extractor** (`extract_ow_hammer.py`, cloned from `extract_ow_flute.py` —
   same `_Map0` parsing, same `_pack` tsrc splitting): emit
   `godot/data/ow_hammer.json` with (a) the 18 boulders
   `{owrc, clm, row, under_tile, under_tset}`, (b) circle list in order +
   center owrc + center tile `$C8`/ts 4, (c) new-kasuto
   `{owrc, town_tile $72, room}`, (d) forest-hammer cells
   `{owrc, house_tile $EF, room}`. The grid decoder for `dg_boulders` is 10
   lines (reuse `_decode_grid`). Forest needs no data (tile == $30 test).
2. **ow_player.gd**: in `tick()` where the flute checks
   `GameInput.attack_pressed` (`:146-153`), add the Jump branch FIRST (GM
   order: `Input.Jump_pressed` is checked before `Attack_pressed`,
   `Overworld_Step.gml:120/271`): standing still + `Player.items & 0x40` →
   `_hammer(faced_cell)` with the ladder from 3.1. Tile swap = the existing
   `_flute_change_tile` (it already writes tsrc buffer + typed_solid←0 +
   latched session entry + visual cell); `_Open` writes = the existing
   `_flute_open_world_cell`. Rename/hoist these two into a shared
   `ow_tile_events` section rather than duplicating (the DEFERRED.md:76
   choke point).
3. **Boulder Circle**: SaveGame gains `boulder_order[8]` +
   `boulder_complete`; new-game init shuffles compass names (port
   `new_quest_init_puzzles.gml:22-33` verbatim). Live `broke_order` array on
   the OW session; clear + restore circle cells on every `_enter_ow_mode`
   (per 3.3); when complete, apply the center hole each OW entry. The hole's
   exit already exists in `ow_world.json` (cell `62,193`) — only its
   walkability changes.
4. **Sounds**: `_BlockBreak`, `_Fanfare`, `_Secret` via Svc.audio (theme keys
   already used by the flute port).
5. Anarkhya rubble/detail layers at `:204-217`/`:258-263`: EXCLUDED — leave a
   comment.

### 3.6 Probe pins

- Ladder order: hammering $95B8 yields the TOWN tile ($72), not grass, even
  though its tsrc is $30.
- 18 boulders with the exact under-tiles above; smashing $AE32 leaves tile
  $C8 and the cell walkable; boulder cells solid before, walkable after.
- Tree: only tsrc low byte $30 smashes; $31 does nothing.
- Circle: wrong order (8 breaks) → no hole; correct saved order → center
  $C13E = tile $C8, solid 0, `_Complete` saved; circle boulders restored on
  OW re-entry with `broke_order` empty.
- Transit reset: hammer-opened New Kasuto `_Open` returns to 0 after a
  town/palace visit; smashed non-circle boulders restore likewise.

### 3.7 Open questions

- Whether the NPC hint dialogue for the circle order is already covered by
  the quest-dialogue port (RESEARCH_QUEST_DIALOGUE.md) — if not, the quest is
  still completable by brute reading of the save; ship the mechanic first.
- `dg_boulders` row 1 ("state") is written 1 at bake and never read back by
  any shipped script (grep: only init/Game_End) — carry it in the JSON but
  don't model it.

---

## 4. FALL SCENES — ZALiA HAS them (OW holes AND side-scroll pit/door exits)

**Size: M** (transition overlay + data plumbing; the stripe art needs one
follow-up read).

### 4.1 GML truth — trigger

`update_change_room.gml:88-99`: when the leave-room timer expires,
`qual_fall_scene()` (`qual_fall_scene.gml:4-5`) picks the fall path iff:

- leaving a SIDE-SCROLL room and `g.exit_leave.exit_type` carries any
  FallScene bit, and the PC is not riding an elevator; **or**
- leaving the OVERWORLD (`exit_owrc` set) and
  `global.OVERWORLD.dm[hex(exit_owrc)+"_CutScene"]` names a cut-scene, and
  this is not an encounter entry (`enc_reen` undefined).

Direction decode (`get_fall_scene_type.gml:5-12` + `g_Create.gml:2301-2330`):
bits `$010000` R, `$020000` L, `$040000` DOWN, `$080000` UP; string names
resolve through `dm_cut_scene` — `'_Fall_04'` → `$040000` → type 4 = DOWN.

### 4.2 GML truth — what plays

`update_change_room.gml:97-172`: `ChangeRoom_timer = FallScene_DURATION1 =
$6D = 109` frames (`g_Create.gml:3582`); all room tiles are deleted (`:167`),
music stops, the `_FallScene_Sound` sfx plays (`:169-172`); a pre-built
stripe surface is shown — type "1" vertical fall = blue horizontal stripes,
type "2" horizontal fall = red vertical stripes (surfaces + colors built in
`p_init.gml:1570+`; artifact-fix borders drawn in
`draw_falling_scene.gml:20-48`). Each frame (`FallScene_update.gml`): the
stripe palette cycles every 3 frames (ZALiA deliberately slows OG's 2,
comment `:6`), the falling PC sprite (damage pose + drop-shadow,
`draw_falling_scene.gml:55-88`) scrolls 1 px/frame (`Fall_Speed` default,
`update_change_room:106`) from the view edge until past `Base_Y`
(`fall_scene_get_y_base.gml`), x-flip follows the PC for vertical falls
(`FallScene_update:36-44`). After the 109 frames the normal `room_goto` path
runs (`ChangeRoom_ENTER_DURATION1 = $22`, `update_change_room:177`) and the
destination spawns via its ordinary exit data. `FallScene_timer` resets
INACTIVE on room start (`g_Room_Start.gml:263`).

### 4.3 Data reality

**OW cells** — exhaustive census of `_Map0` `_CutScene` keys (249 total, 7
non-zero, ALL `'_Fall_04'` = DOWN):

| owrc | clm,row | room | gate |
|---|---|---|---|
| $5FC3 | 195,95 | `_MazIs_03` | always open (tile $04D4, solid 0) |
| $61D3 | 211,97 | `_MazIs_04` | always open (tile $04D4) |
| $875A | 90,135 | `_WestA_12` | always open (tile $042C) |
| $A81B | 27,168 | `_DthMt_21` | always open (visible hole tile $04C8) |
| $AE32 | 50,174 | `_DthMt_1A` | under a HAMMER boulder (§3) |
| $C13E | 62,193 | `_DthMt_31` | Boulder-Circle hole (§3.3) |
| $EBB7 | 183,235 | `_EastA_A1` | under a HAMMER boulder (§3) |

All use exit num '80', `AccessRm 80808080`, `_Open_Default = 1`.

**Side-scroll exits** — exit types with fall bits are the `et?[123 9]`
variables (`RoomData_Create.gml:515-518, 621-641`): `etA1/B1/C1/D1` = +DOWN,
`etA2/B2` = +RIGHT, `etA3/B3` = +LEFT, `etA9` = DOWN+WARP. Census of
`data_exit(...et[ABCD][1239]...)` across `rm_data_init_*`: East_A 7,
MazIs_A 2, MazIs_A_1 2, Palc_A 2, Palc_D 2, Palc_F 7, Palc_G 9, Palc_H 7,
Town_A 5, West_A 4 — **47 exits**. `etA1` = classic pit-down (endless-pit
rooms); `etB2/etB3` = the red "fast-travel" horizontal falls on
continent-link doors (e.g. West_A:2511 "to Northern Isls", East_A:3562 "to
Dragmire Tower"). `data_pit(exit, clm_diff, row_diff)` (whole file) is a
SEPARATE bookkeeping row (destination offsets for the dungeon map;
consumed by `data_dungeon_2a.gml:87-92,360,478`) — not the trigger.

**Port data gap:** `spawns.json` exit records carry `"type": null` — the
extractor drops `exit_type`, so the 47 fall exits are indistinguishable
port-side today. The OW side is absent too (`extract_ow_world.py` reads the
Tiled json and ignores `_CutScene`; the baked `_Map0` values are the easier
source).

### 4.4 Port integration sketch

1. **Data**: (a) extend `extract_spawns.py` to carry the numeric `exit_type`
   (at minimum a `fall` field = `(exit_type>>16)&$F`); (b) extend
   `extract_ow_world.py` (or the new hammer extractor) to stamp
   `cutscene: 4` on the 7 cells from `_Map0`.
2. **Mechanic**: a transition state in the SceneDirector seam — when
   `_check_exits`/`_check_ow_exits` commits a transition whose exit carries a
   fall dir (and no elevator ride / not an encounter), run a 109-frame
   overlay state before `_swap`: stripe backdrop + falling PC sprite
   (damage pose + shadow), palette cycling every 3 frames, `_FallScene`
   sound, then proceed with the normal load. Minimal-first version: solid
   backdrop + falling PC + correct 109-frame timing; pixel-exact stripes
   need the `p_init.gml:1570+` surface read (open question below).
3. Mode note: the overlay must run in BOTH directions of origin (OW exit and
   side-scroll exit) — it is a change-room decoration, not a room.

### 4.5 Probe pins

- Duration literal 109 (`$6D`) + the enter-timer `$22` afterwards.
- The 7 OW cells above (owrc → room + dir DOWN).
- Exit-type extraction: the 47 fall exits carry bits — pit-down exits are
  the `EXD0` rows (e.g. `rm_data_init_Palc_F.gml:261`
  `data_exit(EXD0, etA1, …)`); pin at least West_A:953, East_A:1455,
  Town_A:1287, Palc_F:261 after extraction.
- Elevator suppression: an elevator-ridden `etC1` exit does NOT fall
  (`qual_fall_scene.gml:4`).
- Encounter entries never fall (`:5`).

### 4.6 Open questions

- The stripe surface authoring (`p_init.gml:1570-1620`-ish: `_STRIPE_W`,
  C_CYN3 color list, surface size) was NOT read this session — one small
  follow-up read when implementing the visual.
- Whether any `etA9` (fall + same-room warp) exit needs the warp semantics
  ported too (the census found the type defined; check its use sites during
  implementation).

---

## 5. VIEW&2 — the horizontally CENTRE-LOCKED side-scroll camera

**Size: S** — a few lines at the port's `_swap` camera block + one data bit
already extracted.

### 5.1 GML truth

The room flag: `set_rm_data` stores `dm_rm[rm+"_View_Data"]`, **default $1**
(`set_rm_data.gml:202`, overridden by a `STR_View+'NN'` arg `:237-244`).
Consumed once per room entry (`g_Room_Start.gml:1129-1156`):

```
_LOCK = clamp(val(dm_rm[scene+_View_Data]), $0, $3);
if (_LOCK & $1  ||  viewH() > rm_h)          // vertical: pin to BOTTOM page
    set_camera_xy(x, rm_h − VIEW_PAD_YB − viewH());  view_lock_rm |= $C;
if (_LOCK & $2  ||  viewW() > rm_w  ||  rm_pages_x == 2)   // ← the rule
    set_camera_xy(rm_w_ − viewW_(), y);              view_lock_rm |= $3;
```

i.e. **bit $2 pins the camera x to the ROOM CENTRE (`rm_w/2 − viewW/2`) once,
and locks both horizontal directions.** Enforcement afterwards:
`cam_xl_min()`/`cam_xl_max()` BOTH return `rm_w_ − viewW_()` when
`view_lock_rm & $3` (whole files) — the clamp range collapses to the centre —
and `update_view_1.gml:26-27` additionally skips the horizontal camera block
when `view_lock & $3` intersects the PC's motion dirs. The PC itself is NOT
blocked at the view edge (that is the boss-lock `view_lock_boss` behavior);
only spawn placement clamps into the view when locked
(`PC_update_1.gml:163-171`).

**The two size fallbacks matter as much as the flag:**

- `viewW() > rm_w`: the game view is 480 wide (g_Create:653 `VIEW_W =
  VIEW_W_WD`; the wide 480×270 view, comment `g_Room_Start.gml:1133-1136`),
  so every 1-page room (256 px) centre-locks trivially.
- `rm_pages_x == 2` (`rm_pages_x = rm_w>>8`, `g_Room_Start.gml:456`): every
  **2-page room (512 px) is ALSO centre-locked** — the camera pins at
  `viewXL = 16`, cropping 16 px on each side (this is why `data_exit`
  shifts 2-page-room edge exits by ±2 columns, `data_exit.gml:48-56`).
  Horizontal scrolling therefore exists ONLY in rooms ≥ 3 pages wide whose
  View bit $2 is clear.

### 5.2 Data reality — affected rooms

The port already extracts the flag: **`godot/data/scene_view.json`** (636
keys; loaded at `main.gd:310-312`, semantics documented at `main.gd:78`).
Census: 601 scenes = 1 (default, bottom-lock only), 7 = 0, 27 = 2, 1 = 3
(`PalcF_017`). The **28 scenes with bit $2**:

`EastA_014, EastA_017, EastA_138, MazIs_010, MazIs_011, MazIs_020,
MazIs_131, MazIs_136, MazIs_145, MazIs_146, MazIs_154, MazIs_155, MazIs_159,
MazIs_221, MazIs_226, MazIs_254, PalcC_020, PalcD_012, PalcF_017 (view 3),
PalcH_005, TownA_111, TownA_252, WestA_042, WestA_061, WestA_076, WestA_082,
WestA_087, WestA_245`

(GML authoring spot-checks: `rm_data_init_MazIs_A.gml:901,979,1004,1064`,
`rm_data_init_Palc_D.gml:633`, `rm_data_init_Palc_F.gml:892` (`View+'03'`),
`rm_data_init_East_A.gml:2973,3077,5469`.)

### 5.3 Port today + integration sketch

Today `_swap` (`main.gd:583-591`) sets `cam.limit_* = 0..size` and lets the
camera follow-clamp — so 2-page rooms scroll their full 32 px and View&2
multi-page rooms scroll fully; only View bit $1 is consumed (bottom-page pin
for tall rooms, `main.gd:1619, 2849`). DEFERRED.md:81 tracks the gap.

Fix in `_swap` (and the encounter-path equivalent at `main.gd:2849` region):

```
var view := int(scene_view.get(scene_id, 1))
if (view & 2) or size.x == 512 or size.x < 480:
    cam.limit_left = size.x/2 - 240;  cam.limit_right = size.x/2 + 240
    # (collapsed clamp = GM cam_xl_min==cam_xl_max; position.x = size.x/2)
```

The boss-arena pin (`_boss_cam_pin`) already overrides camera x per-tick and
composes fine with a collapsed clamp (GM composes the same way:
`view_lock |= view_lock_boss` on top of `view_lock_rm`).

### 5.4 Probe pins

- A 512-wide room pins `viewXL = 16` (crop 16 px each side) regardless of PC
  x; a 768-wide View=1 room scrolls 0..288; a 768-wide View=2 room pins
  `viewXL = (768−480)/2 = 144`.
- The 28-scene list above; default View literal 1 (`set_rm_data.gml:202`).
- PC can still WALK into the cropped 16 px of a 2-page room (camera lock ≠
  PC lock).

### 5.5 Open questions

- Confirm the port's per-scene `map_size_px` is the GM `rm_w` (pages<<8) for
  the 512-rule — spot-check one 2-page room's meta during implementation.
- `VIEW_PAD_YB` in the vertical pin (bit $1) — the port's existing bottom-pin
  (main.gd:1619) was validated earlier; leave as-is.

---

## Cross-cutting notes

- **Extractor strategy:** everything in §2-§4 comes out of
  `OverworldData01.txt` with the two parsers that already exist —
  `extract_ow_tsrc.py::_decode_grid` for grid blobs (`dg_ChangeTiles_Boots`,
  `dg_boulders`) and `extract_ow_flute.py`'s `_Map0` walk for dm keys
  (`_TSRC_Under_Boulder`, `_OWRC_*` markers, `_Forest_Hammer*`, `_CutScene`).
  `extract_ow_flute.py` is the template to clone (deterministic, idempotent,
  citations in docstring). The only NEW extraction surface is `exit_type`
  for side-scroll fall exits (extract_spawns.py currently emits
  `"type": null`).
- **Session/tile-event plumbing:** hammer + boots share the flute's
  latch/reset model (`ow_player.gd` `_latched` + `flute_reset_session`).
  Generalize once (DEFERRED.md:76), don't grow three parallel copies.
- **Suggested build order:** View&2 (S, isolated) → Boots walkability fix
  (S, closes an ocean-walk exploit) → Bait (S) → Boots sparkles (M) → Fall
  scenes (M) → Hammer (L; needs the tile-event generalization, and its two
  boulder-holes + circle hole want fall scenes in first).

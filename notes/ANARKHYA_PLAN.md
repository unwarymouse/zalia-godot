# ANARKHYA alternate overworld graphics (task #186)

STATUS: `[ ]` open · `[~]` coded, unverified · `[x]` verified.

## The headline: it is NOT a second world map

DEFERRED.md:183 called this a "second world map" — **wrong** (recorded
agent/ledger claim, now corrected). Anarkhya is an **OPTIONS → OTHER
toggle**: `ALTERNATE OVERWORLD GRAPHICS` OFF/ON, "USE CUSTOM DETAILED
GRAPHICS FOR THE OVERWORLD / ARTWORK BY: ANARKHYA, WYNG"
(OptionsMenu_Create.gml:541-548). It swaps the overworld's *visible tile
art* for a high-detail community tileset drawn over the SAME world —
collision, biomes, encounters, exits, music, palettes all untouched
(the anarkhya grids are TSRC-only; dg_solid/dm never touched).
"Anarkhya" is the artist (also authored the shipped Stonuckle PC skin
and a credits row — both already ported).

## GM census (all verified, file:line)

**Flags** — `g.anarkhyaOverworld_MAIN = 1` (build const),
`anarkhyaOverworld_enabled = 0` (g_Create.gml:111-112). The toggle calls
`save_game_pref()` but save/load_game_pref.gml has **no anarkhya key**
(grep ✔) → the option is **session-only** in GM; boot default OFF.

**Data** — `ow_tile_data/anarkhya_OvrwA_00.json`
(Overworld_init_data_anarkhya.gml:1): a standard Tiled map, 256x256 x16px.
Layers (inspected ✔): `MAIN` (65,536 non-zero cells — full ground cover)
and `DETAIL` (616 cells). A `BOOTS`-prefix layer branch exists in the
loader (:51-57 → `dg_anarkhya_tsrc_boots` rows [owrc, gid]) but the
shipped JSON has **no BOOTS layer** → the grid is empty (the g_Room_Start
boots override is a no-op with shipped data; port the seam anyway).
Grid values are raw **Tiled gids** incl. flip bits.

**Tile decode** (Overworld_tile_change_3.gml): bit 0x80000000 = H-flip,
0x40000000 = V-flip (the diag bit 0x20000000 is silently ignored — GM
tiles can't rotate); `tsrc = (gid-1)`; page `(tsrc>>8)&255` picks the
sheet: 0 → bg 40 = `ts_Overworld_anark02`, 1 → bg 39 =
`ts_Overworld_anark01`, 2 → bg 41 = `ts_OverworldAnim01` (matches the
JSON's firstgids 1/257/513 ✔); tile index = `tsrc & 255`. NOTE the
flip-offset compensation at :12-14/:21-23 is dead code (`!_SCALE_X` with
_SCALE_X ∈ {1,-1}).

**Init** (Overworld_init_data.gml:16-18 → Overworld_init_data_anarkhya):
fills `dg_anarkhya_tsrc_def` (MAIN) + `dg_anarkhya_tsrc_detail_def`
(DETAIL), then stamps every `dg_boulders` cell into detail_def as
`anarkhya_TSRC_BOULDER`, then copies def → live (:69-79).

**Constants** (Overworld_Create.gml:160-173): gids BOULDER=371
RUBBLE=326 PALACE=497 HOLE=353 NEWKAS=288; depths = Tile_DEPTH1-8 (base)
and -9 (detail) → both render IN FRONT of the normal OW tile layer,
detail in front of base.

**Rendering** (Overworld_refresh_tiles.gml:1-25): when enabled, the
refresh lays ONLY the two anarkhya layers for the draw window (the
normal Tile_DEPTH1 branch is the `else`); MAIN covers 100% of cells so
the ground art is fully replaced. Scroll shifts the layers
(Overworld_Step.gml:668-672). Port equivalence: full-grid static
TileMapLayers above `L_OW_TSRC` — no window/shift needed.

**Runtime mirror sites** (all gated `MAIN && enabled`; exactly 6, grep ✔):
1. New-Kasuto forest cut → BASE grid = NEWKAS (Overworld_Step:100-104).
2. Hammer boulder smash → DETAIL = RUBBLE, or 0 if the cell is a
   BoulderCircle boulder (:143-155).
3. Boulder-circle complete → BASE center = HOLE (:189-193).
4. Flute river-devil clear → DETAIL = 0 (:392-396).
5. Flute three-eye palace reveal → DETAIL = PALACE (:407-415).
6. Scroll shift (:668-672) — N/A for the port's static grid.
Plain forest-hammer cuts / generic `_TSRC_Under` restores have **no**
anarkhya mirror (the cut is invisible under anarkhya art — GM verbatim).

**OW (re-)entry** (g_Room_Start.gml:501-517, the session-reset block the
port ships as `ow_reset_session`): copy def → live for both grids; if
`items & 8` apply the boots-grid overrides (empty data → no-op). The
boulder-circle entry pass (:538-541) re-stamps circle boulders as
BOULDER in DETAIL; circle-complete (:551-554) re-stamps HOLE in BASE.
**No re-stamp of NEWKAS / RUBBLE / PALACE** → after leaving and
re-entering the OW those event stamps revert to authored art (GM
verbatim; harmless since the def art still shows a sensible tile).

**Options row** (Create:541-548; option_is_avail:186 always 1;
Other_update:160-172; Draw_Other:193-205): row order = STAB FRENZY →
**ANARKHYA** → IT'S HALLOWEEN?; always selectable; confirm toggles ONLY
when `g.room_type == "A"` (standing on the overworld) — elsewhere the
press does nothing (no sound); OFF state dims (PI_DARK1), ON = PI_MENU2,
cursor = PI_MENU1; toggle plays _SOUND2 + row timer.

## What the port already has (everything, basically)

- The JSON is shipped: `godot/data/ow_tile_data/anarkhya_OvrwA_00.json`.
- All 3 tilesets shipped + in `tilesets_manifest.json`, all 256x256 →
  TileDB auto-registers them into `ow_set` (tile_db.gd:75-76).
- `scene_loader._paint_layer` (scene_loader.gd:289-327) already decodes
  Tiled gids, firstgid banks, and H/V/D flips.
- `build_overworld` + `L_OW_TSRC` (z 5) = the layer stack to sit above.
- `ow_player.gd` owns every GM hook seam: `ow_reset_session:382`,
  `circle_ow_entry:540`, `_boots_repaint:605`, `_hammer:439`,
  `_circle_break:506`, `_flute_effect:290`.
- `options_menu.gd` OTHER page: frenzy row :329, halloween row :337 (its
  comment already records the parked-ANARKHYA order slot — remove it).
- The Stonuckle skin + ANARKHYA credits row: already shipped (checked).

## Phases

- [x] A0. **Verify pass**: byte-compare game/ vs godot/data JSON copies;
      count diag-flip cells (decide render: GM ignores rotation — see
      Deviations); confirm anark tilesets resolve via TileDB in a probe.
- [x] A1. **Overlay build**: `SceneLoader.build_overworld` adds
      `L_OW_ANARK1` (MAIN, z 6) + `L_OW_ANARK2` (DETAIL, z 7) from the
      JSON via `_paint_layer` banks; stamp hammer-db boulder cells into
      DETAIL as gid 371 post-build; visibility = the enabled flag
      (default OFF). Flag home: `static var anarkhya_enabled := false`
      on OwPlayer (session-only, GM verbatim).
- [x] A2. **Runtime mirrors** in ow_player.gd: `_anark_set_cell(cx, cy,
      gid, detail:=true)` helper (gid→bank/atlas decode, gid 0 erases);
      calls at the 5 live sites (NewKas base, rubble/0, hole base,
      river-devil clear, palace reveal), each gated on the enabled flag
      (GM verbatim); re-entry seams: ow_reset_session rebuild (def state
      incl. boulder stamps + boots no-op), circle_ow_entry BOULDER/HOLE
      re-stamps.
- [x] A3. **Options row** `anark` between frenzy and halloween: label
      "ALTERNATE OVERWORLD GRAPHICS", OFF/ON states, the two GM
      description lines, dim-when-OFF, confirm only acts when the
      current scene is the overworld (GM room_type "A" gate — port
      check: Main.current map == "OvrwA_00"), toggle updates layer
      visibility; NOT persisted (GM has no pref key).
- [x] A4. **Verify**: probe pins (ow: JSON loads + layer cell counts +
      bank gids resolve + constants decode to the right sheet/index;
      ui: row present + OW-only toggle + no pref key); `--anarkhya` soak
      flag (force-enable at boot); full 7-probe suite; export; DEFERRED
      row rewrite (kill the "second world map" claim) + HANDOFF tour
      entry; eyeball list.

## Verification (2026-07-16)

Suite 7/7 green, 0 SCRIPT ERROR. 17 new pins: 13+ an_ in probe_overworld
(JSON shape/firstgids, TileDB resolution, build z/visibility/cell counts,
gid decode 371->(2,7) + erase, enabled-gate skip, latch + replay, reset
clear) + 3 an_ in probe_ui (row present, GM slot after STAB FRENZY, label +
OFF default). Soaks: `--owcell=60,60 --anarkhya --frames=400 --walk=R` and
the same without the flag — both clean. Build exported 2026-07-16 10:41 PM.
A0 results: all three JSON copies byte-identical (sha 5b4b5471...); flips
MAIN H1751/V910/diag23, DETAIL H29/V41/diag0 (deviation 2 affects 23 cells);
page census MAIN {anark01: 51023, anark02: 10984, anim01: 3529}.
NOTE (pre-existing, unrelated): the flag combo `--overworld --play` runs the
side-scroll _spawn_player against the OW scene (main.gd:3227 out-of-bounds)
— the documented OW soak lane is `--owcell=x,y`; combo left as-is.

## Conscious deviations (recorded in DEFERRED on ship)

1. **Toggle applies instantly and cleanly.** GM's mid-session toggle is
   broken-by-implementation: enabling lays nothing until the next
   full-tile scroll refresh; disabling strands the last-laid anarkhya
   window on screen (refresh/shift are enabled-gated; nothing deletes
   the layers). The port flips TileMapLayer.visible — the intended
   behavior without the artifacts. [P]
2. **Diag-flipped cells**: GM drops the rotation (draws them unrotated);
   the port's shared painter applies TRANSPOSE (as it already does for
   every room). Following the Tiled authoring intent + painter
   consistency. [P] — A0 counts how many cells this affects.
3. GM's dead flip-offset code (tile_change_3:12-14) not replicated.

## Out of scope

- The `BOOTS` layer runtime beyond the loader seam (no data ships).
- Pause-map/HUD changes (GM has none — the pause map is unaffected).
- Persistence of the toggle (GM is session-only; a pref would be a
  deviation — flag for the user if they want it after playtest).

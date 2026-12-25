# UI_MENUS_PLAN — the step-7 UI/menus campaign plan

Written 2026-07-05 (session 17). Doc-first per the rewrite directive and
`.claude/skills/z2-ui-menus-campaign` (the runbook this plan instantiates —
its §3 GM system map is the constants source; this plan cites the same GML).
Reference screenshots: `screenshots/game maker *.png` (user-provided, GM
original @ ~3x window scale, game area starts y≈42) and
`screenshots/port_screenshots/` (port verification shots).

**Decisions already made (user, 2026-07-05):**

| Decision | Choice |
|---|---|
| First UI piece | HUD pixel-exactness (DONE — see Phase 0 log) |
| Pause/menu key | **Enter** (debug spawn-on-Enter moves to a dev key) |
| HP units | **Option (ii)** — GM meter geometry on PORT units (1 container = 16 hp, cap 128; GM = 32×containers). Unit adoption deferred to FileSelect schema work (Phase H); revisit there. |
| Menu shape | §2(a) of the runbook: `godot/ui/` scenes + a **MenuDirector** modal FSM over the current scene; main consults `sim_frozen()` exactly like `DialogueBox.is_open`. SceneDirector absorbs it later. |

**Out of scope (standing user decisions):** randomizer pages/files, quest-2
content (register the "ZELDA" quest_num seam only), cucco. Surface plumbing
(`MAIN_surf`/`MenuFrame_srf_*` lifecycle) is not ported — the LOOK is.

---

## Phase 0 — DONE log (context for later sessions)

- **HUD Phase-2 slice (2026-07-05)**: GM sprites extracted →
  `godot/assets/ui/` (containers 643/644, heads 645/646 recolored to white
  "L"/"M", 1×1 fill 525, icons 669-673); `hud.gd` = GM 3-column layout
  (MAGIC | LIFE | LEVELS+XP), fill→cells→head draw order, life-red #D82800
  measured from the reference. Confirmed in-engine
  (`port_screenshots/hud test 1.png`).
- **UIFont (2026-07-05)**: `scripts/ui_font.gd` — the game's own font
  (`spr_Font1`, 53 glyphs → `assets/ui/font/gNN.png`, white), char→glyph via
  the GM charset (`gml_Script_draw_text_.gml:41`,
  `" _/\()*+-.,:'%&!?0-9A-Z"`, uppercased). HUD + dialogue box adopted.
- **Debug label** moved bottom-left, out of the HUD strip.
- Deliberate HUD divergences (kept, labeled): boss HP bar on the HUD (GM has
  none — boss-system work may relocate it); spell readout shows the
  *selected* spell (GM shows the *queued* cast); MAG/LIF levels display "1"
  (port tracks only atk_level until Phase F).

---

## The GM model in one page (what every phase implements against)

- **Two state axes** (`g_Create:2050-2061`): `gui_state` NONE 0 / PAUSE 1 /
  LEVEL_UP 2 / DIALOGUE1-3 3-5 / OPTIONS 6 / QUIT_APP 7; `menu_state` = the
  PauseMenu phase ladder 1-8.
- **Freeze table** (`g_Step.gml:19-93`): PAUSE/LEVEL_UP/OPTIONS/QUIT freeze
  the sim (A2) AND the gameplay timers; DIALOGUE keeps the sim running with
  the PC locked (port divergence: we full-freeze during dialogue — in
  DEFERRED.md). Menu input runs in A1 (`update_menus`) while frozen — the
  opening press can never also swing the sword.
- **PauseMenu ladder** (`PauseMenu_update.gml`, 175): 1 setup (+`_OpenGUI`)
  → 2 udp → 3 palette+default tab SPELL → 4 slide-open (`menu_built_count`
  1/frame → **11** frames SPELL/ITEM, **21** MAP = 14↔34 column widen at 2
  cols/frame) → 5 interactive (`PauseMenu_update_2a`) → 6 close begin
  (nibble-swap) → 7 slide-close → 8 done (`gui_state=NONE`).
- **Interactive** (`PauseMenu_update_2a.gml`, 127): tab cycle on button
  press, low nibble 1→2→3→1 skipping 0, previous tab parked in the high
  nibble; SPELL cursor rotates `spell_selected` as a bit skipping unlearned
  (`sign_(0)=−1`: Down=+1 else −1), **selection IS the equipped spell**;
  cursor auto-repeat 16-then-7 (`gui_tmr_cursor_v.gml`).
- **Visuals** (reference screenshots + `PauseMenu_Draw*.gml`): tall
  right-side panel, 14 cols × 23 rows (8px cells); blue double-line frame
  with red corner squares; black interior; the world's TILES stay visible
  but **GOBs are hidden** (`set_go_can_draw_self(0)`,
  `update_menus.gml:29`) — the pause screenshots show no Link/enemies.
  Footer nav row: `<icon> B … A <icon>` where the icons are the neighbor
  tabs' emblems (bottle = SPELL, key = ITEM, red/white circle = MAP).
  SPELL header: `MAGIC...NNN` (current MP). MAP tab widens to a centered
  34-col window with the paper map + area-name footer ("NORTH CASTLE").

Port input mapping (from the footer hints + FileSelect_Step:9-23):
**Enter** = pause open/close · **Z (B)** = left tab · **X (A)** = right tab
· **Up/Down** = spell cursor (16-then-7 repeat) · arrows Left/Right kept as
tab alternates.

---

## The phases

Every phase: read the cited GML first → code in slices → `--import` after
new class_names → full suite green (six probes + probe_ui once it exists) →
town soak 0 errors → **user playtest** (all UI is felt) → log here +
ARCHITECTURE §III.6.7; new gaps → DEFERRED.md. Never float a cadence; every
probe literal derives from GML with a citation.

### Phase A — MenuDirector + pause bit + window shell + probe_ui  *(next)*

Goal: Enter opens/closes an empty GM-shaped pause window with the exact
8-phase ladder timing; the sim freezes; GOBs hide; the opening press can't
swing; probe_ui exists and is registered.

1. `GameInput` gains `pause_pressed` (Enter). The debug spawn-on-Enter in
   `main._unhandled_key_input` moves to **F6** (dev key). MAP-tab travel of
   the OW debug enter (`--owcell` path) unaffected.
2. New `godot/ui/` folder: `ui/menu_director.gd` (`class_name MenuDirector`,
   states NONE/PAUSE — LEVEL_UP/OPTIONS join later; `sim_frozen()`;
   owns open/close + input routing while open) and `ui/pause_menu.gd`
   (`class_name PauseMenu extends Control`, the window: ladder phases,
   frame drawing, tab dispatch). Instanced by main `_ready` into `$UI`
   (one `add_child` + one freeze check in `_tick_side_scroll` — the §2(b)
   fence: nothing else bolts onto main).
3. Freeze wiring: `_tick_side_scroll` early-returns when
   `MenuDirector.sim_frozen()` (pattern: the DialogueBox block,
   consume-the-press included). GOB-hide: on open, hide the player +
   `enemies` group (+`beams`/`spawned` visuals); restore on close.
4. Window shell: right-panel geometry (14×23 cells @8px), blue double-line
   frame + red corner squares (drawn primitives — the LOOK of
   `dl_MenuFrame_TSRC`, not the surface dance), black fill, slide-open 11
   frames (interior reveals with `menu_built_count`), `_OpenGUI` sound at
   phase 1, close via Enter → nibble-swap → slide-close → NONE.
5. **probe_ui** (`godot/tests/probe_ui.gd`): runbook checks 1-4 (opens on
   SPELL; 3+11 open timing; freeze semantics — player x/y + an enemy
   counter invariant while open, HUD's every-frame clock still ticks;
   the opening press cannot stab). `quit()` at the END of `_init` (do NOT
   copy probe_player's unreachable quit). Registration duties in the SAME
   batch: CLAUDE.md probe list, z2-change-control N6 block,
   z2-diagnostics-and-tooling §1.2/§1.4 + `scripts/run_all_probes.ps1`,
   z2-validation-and-qa §3 inventory.
6. Menu-churn micro-soak inside probe_ui: 50 open/close rounds over a built
   scene; world-state invariance across each closed cycle.

User eyeball A: Enter in a town → window slides open ~11 frames on an empty
SPELL tab; Link + townsfolk vanish, tiles stay; world frozen (walker NPCs
stop); Enter again → slides shut, same press doesn't swing; Z/X do nothing
yet (single tab); HUD unaffected.

### Phase B — SPELL tab (the "magic menu")

Read: `PauseMenu_draw_spell_menu.gml` (50), `PauseMenu_draw_spell.gml` (24),
`PauseMenu_update_2a.gml:24-48`, `gui_tmr_cursor_v.gml`, `get_spell_cost.gml`
(17), `bitNum.gml`.

1. Header `MAGIC...NNN` (UIFont, current MP), learned-spell rows at 16px
   pitch: name + cost (`get_spell_cost >> 1` display rule), unlearned rows
   absent (reference: fresh save shows an empty list), unaffordable/active
   palette mods.
2. Bit-rotation cursor (fairy sprite 665/666 toggling every 4 frames)
   skipping unlearned spells; Down=+1/Up=−1 (`sign_` rule); 16-then-7
   auto-repeat; `_CursorSpellMenu` sound.
3. **Selection = equipped**: the tab becomes the owner of spell selection —
   `main.spell_idx` follows it; **C** still casts (unchanged cast path);
   Tab-cycle demoted to a debug shortcut (kept).
4. probe_ui checks 5-8 (tab cycle + high-nibble parking once Phase C/D tabs
   exist — the rotation/repeat checks land now: runbook #7/#8).

User eyeball B: with SHIELD+JUMP learned, Down skips to JUMP with the
cursor sound; the HUD spell readout tracks the menu selection; casting C
after closing uses the selected spell; costs render `>>1`.

### Phase C — ITEM tab

Read: `PauseMenu_draw_inventory.gml` (94), `PauseMenu_Create.gml:116-142,
358-368` (dg_items/dg_icons1 registries), reference `game maker pause meni -
inventory submenu.png`.

1. Tab machinery: Z/X cycle SPELL↔ITEM (↔MAP after D), low-nibble cycle +
   high-nibble parking, `DUR_ARROW_BLINK 6` nav-arrow blink, footer icons
   per tab (bottle/key/circle).
2. Content (sectioned rows per the reference): owned quest items from
   `items.json` bits (icon grid, 8 per row, quest-1 x-offsets); six crystal
   slots ("0" outline → crystal when placed, `palaces_done`); counters
   lives ×N / keys ×N (magical-key "A" rule when bit 4194304 exists —
   seam) / PBag count; heart + bottle container-piece indicators.
3. No cursor on ITEM (GM rule).
4. probe_ui: tab-cycle checks 5-6 now assertable end-to-end.

User eyeball C: collected quest items appear in the grid; crystals fill as
palaces complete; counts match the HUD; Z/X cycles with the footer icons
swapping.

### Phase D — MAP tab

Read: `PauseMenu_draw_map.gml` (110), `_Draw_map_Overworld16x16.gml` (37),
`_draw_map_dungeon.gml` (119), `PauseMenu_update.gml:59-71` (area names),
`PauseMenu_map_set_pcrc.gml` is EMPTY (decompiler artifact — don't hunt).

1. The 14↔34 column widen animation (11↔21 built-count targets, 2 cols per
   frame, re-entering phase 4 on tab change; the window recenters — the
   reference shows a centered wide panel).
2. OW paper map: rendered ONCE from `ow_tsrc.json` biome colors into an
   ImageTexture (16×16 paper mode; the reference shows terrain-colored
   cells); Link marker at the current OW cell (`_ow_return_cell` /
   `scene_owrc`); area-name footer via the map area-name rules
   (`dm_rm["<rm>_Map_Area_Name"]`-equivalent from spawn_db; "NORTH CASTLE"
   in the reference).
3. Dungeon mode: visited-rooms map needs explored tracking the port lacks →
   add a minimal `visited_rooms` set (Game service + save key — a
   save-touching change, noted here per change control; schema mirrors
   SAVE_INVENTORY `dm_explored`). Slice lands only the OW paper map if the
   user wants the dungeon map deferred; the tracking hook itself is cheap
   (record `current_room` on travel).
4. probe_ui check 2 extends: MAP open timing 3+21.

User eyeball D: MAP tab widens with the animation; the paper map matches
the reference look; Link's dot sits at the right cell; area name correct in
towns/palaces/OW.

### Phase E — chrome & fidelity polish

Frame corner sprites vs drawn squares (extract the corner tile if the
primitive doesn't match the reference pixel-for-pixel — PIL measure), the
mob-palette swap while open (`PauseMenu_update` case 3) or a documented
simplification, `_OpenGUI`/`_CloseGUI`/cursor sound pass, dialogue-box
window frame upgrade to the same chrome (GM `WINDOW_FRAME1_SRF` look — the
box the port draws is plain black+outline). PIL measurement against a port
screenshot for: panel position/size, row pitch, footer layout. Anything
still divergent gets a labeled note here.

### Phase F — LevelUpMenu (gameplay-adjacent — its own user gate)

Read: `LevelUpMenu_Create/Draw.gml` (109/126), `update_LevelUp.gml` (151),
GLOBALS_CONSTANTS §1.2 (`dg_xp_next` 3×10 thresholds), SAVE_INVENTORY §2.5.
Opens automatically at `xp >= xpNext` (`update_menus:13-16`), same freeze
class as PAUSE. Port prerequisites it MUST add: real `xp_next` table,
`Player.mag_level`/`lif_level` (today only atk_level exists), the
ATK/MAG/LIF pick applying real effects (atk → attack_damage index — already
wired; mag → spell cost row; lif → damage taken row). **This changes
combat-relevant numbers → explicit user sign-off on the thresholds/effects
before coding.** HUD level digits go live here (drop the hardcoded "1"s).

> **W4 STATUS (2026-07-10, MEGA_SLATE W4 title lane): Phases G/H/I SHIPPED in
> reduced/adapted form.** G = `ui/options_menu.gd` (MAIN+OTHER pages, rows:
> SOUND/MUSIC volumes, FULLSCREEN, APP SCALE, BACKGROUND FLASHING, DIALOGUE
> SPEED [stub-display], HUD STATE, QUEST TIMER [stub], TORCH LIGHTING, SCREEN
> SHAKE → BossDirector static, FORCE GAMEOVER [inline confirm], CLOSE/BACK;
> grayed seams: AUDIO SET / PLAYER SKIN / EDIT CONTROLS / DEV TOOLS; RANDO
> hidden; prefs = `user://preferences.json` with the GM key names, saved per
> change; opener = 'O' in action rooms only, GM row-reveal anim skipped).
> H = `ui/file_select.gd` + SaveGame slot axis (`user://save_1..3.json`,
> legacy save.json → slot 1 "LINK" migration; the 28-key GM schema NOT
> adopted — the port's flat schema + card fields save_created/save_name/
> quest_num/deaths; HP units stay option (ii)). I = `Mode {TITLE,
> FILE_SELECT}` + `ui/title_screen.gd` + `main.goto_title()` + the
> get_continue_reen CONT rule; `--fileselect` debug flag NOT built (the lane
> is reachable in 1 press from a bare boot). Deviations + citations:
> DEFERRED.md "Title room / goto_title" entry; probe pins = probe_ui `ttl_`.

### Phase G — OptionsMenu (reduced registry)

Read: `update_OptionsMenu.gml` (147), `OptionsMenu_Create.gml` (668),
`OptionsMenu_option_is_avail.gml` (204), `load/save_game_pref.gml`
(200/75). OptionDef registry (typed) + MAIN page + open/close with its own
freeze; rows implemented ONLY where the backing feature exists: SND_VOL /
MUS_VOL (Godot buses), FULLSCREEN, APP_SCALE, HUD STATE (0/1/2 ladder),
GAME FONT (dl_game_font set — needs the other font sheets extracted, else
seam), INPUT_CONFIG (capture-next-press rebind into GameInput) as its own
slice. Persistence: `user://prefs.json` via the Save service. Every
omitted GM row gets a disposition line here when the phase starts. RANDO
page absent (seam).

### Phase H — FileSelect 5a: schema + screen (standalone)

Read: the 17 core `FileSelect_*.gml` (runbook §3.3), `f_init.gml`,
`file_save/file_load.gml`, `set_save_props_def.gml`, SAVE_INVENTORY §1.
Reference: `game maker new  game creation.png` (REGISTER: name row, RANDO
OFF row grayed, DONE, the A-K/L-V/W-Z-./0-9 char table in the framed box,
fairy+Link markers).

1. SaveGame grows 3 slots × the 28-key schema (typed defaults per
   `set_save_props_def`; container hex-pairs; `reen="_WestA_0000"`; seeded
   quest flags). **Existing `user://save.json` (single slot, 12 keys):
   migrate into slot 1 or discard — user decision at this phase's gate.**
   This is also where the HP-unit question (option ii → GM units?) is
   revisited, since the schema stores GM-unit containers.
2. The screen: MAIN (3 slots + stats: name/quest icon 668/deaths/levels/
   crystals/doll icon 667; cursor skips per `cursor_move` rules), REGISTER
   (char table typing per `Register_update`: A/Start writes + advance, B
   advances, blank→"-", **"ZELDA" all-else-spaces → quest_num 2 stored as a
   seam + icon; the run still plays quest 1**), ELIMINATE (blank + sound),
   fairy cursor 4-frame toggle, CUE cover fades as frame counts.
3. Runnable standalone via `--fileselect` (debug flag, registered per
   z2-config-and-flags) so it's playtestable before the boot lanes exist.
4. probe_ui check 10 (slot round-trip: register/eliminate/re-register,
   schema-valid file) + a save/eliminate stress loop.

### Phase I — GATED: Title + boot flow + FileSelect 5b + GameOver chain

GATE: SceneDirector's Boot/Title/FileSelect/GameOver **lanes**. The 6-SD
mode-FSM core (BOOT/SIDE_SCROLL/OVERWORLD + `_set_mode`) exists but the
lanes do NOT — building them IS the SceneDirector-completion work, so this
phase and that migration step land together, deliberately last.

- Title (`update_TitleScreen.gml` 47, `TitleScreen_Create/Draw`):
  starfield, logo (reference `game maker title screen main logo.png`; rip
  sheets in `_downloaded/title screens.png` if the extracted sprites lack
  frames), scroll cadence 1px/4f, music-synced loop, **Pause → FileSelect**.
- Boot: `obj_start` 7-frame flash → title (`goto_title_rm` semantics:
  reset counters/pc_lock, `reen="_WestA_0000"`); `--scene=`/`--overworld`/
  `HOME_SCENE` fast paths MUST keep working (probe/soak harness); the
  Saria temp start becomes a debug flag, default boot = title.
- FileSelect 5b: slot pick → reset-then-`file_load` ordering
  (`Main_update:22-48`) → NextLife lane (hp/mp/lives restore, re-entry at
  `reen`).
- GameOver chain (reference `game maker game over screen.png`):
  DeathScreen → CONTINUE / SAVE & QUIT / QUIT ONLY (+ the red CAUTION
  frame) → NextLife or title. Requires the death pipeline to route through
  SceneDirector instead of the current instant respawn-in-place
  (`player._die_respawn` keeps working under `--scene` fast paths).

User eyeball I: the full NES loop — cold boot → title → register → play →
die → game over → continue → NextLife re-entry — twice.

---

## Verification summary

- **probe_ui**: created Phase A with the runbook's 10 seed checks growing
  per phase; registered in the four doc/tool sites the same batch; every
  literal GML-derived and cited.
- **Soaks**: standard town soak stays green every phase; menu-churn
  micro-soak in probe_ui; save stress loop from Phase H.
- **Pixel claims**: PIL measurements over port screenshots
  (`screenshots/port_screenshots/`) — never eyes alone, never headless
  `--shot`.
- **Baselines**: six existing probes at their recorded baselines every
  phase (probe_player judged by its summary line — known unreachable-quit
  defect; run it solo, not in a blocking foreach).
- **Playtest gates**: each phase ends with its "user eyeball" list; a
  phase is not DONE until the user signs off. Every phase is FELT.

## Order & rationale

A → B → C → D → E → (F | G | H in any order — F recommended next for
gameplay payoff) → I last (gated). A-E deliver the pause subscreen the
user asked for first; F unlocks real leveling; G/H are self-contained; I
ties boot/title/file-select/game-over into SceneDirector's completion.

---

## Addendum — screenshot-pass findings (2026-07-05, session 18)

User GM-vs-port walkthrough (GM shots
`screenshots/game_maker_screenshots/ss_05_13/`; port shots `05_13_31/32/33`,
`05_12_20_port` — port = "zalia-godot (DEBUG)" window title). UI-owned
defects, each researched to the GML this session:

### A1. HUD band — GM draws NO background rect

`gml_Script_HUD_Draw.gml` [V] renders meters/icons/text only. The HUD is a
room-space object at depth −264 drawing at `viewXL()`+offsets
(`HUD_Step:1-3` [V]), so the "black band" in palace shots is the room's own
background; outdoors the sky shows through (GM `05_12_20.png` vs port).
**Port fix (this batch):** delete the `draw_rect(..., Color.BLACK)` in
`hud.gd:_draw` — `main._apply_backdrop()`'s per-scene clear color already
supplies the GM look. Eyeball: PalcA_000 exterior = glyphs over sky-blue;
palace interior = over black.

### A2. Key counter — missing in the port

- `HUD_Draw:39-48` [V]: Lives = icon 672 + text; Keys = icon 673 + text.
- `HUD_Step:33-42,112-119` [V]: `Lives_text = CHAR_TIMES + lives`
  (`CHAR_TIMES = "*"` = the font's ×, `g_Create:320`), drawn at the HP
  column, line 1. Keys at `Lives_xl + 40`, same line, drawn only when
  `global.HUD_state >= 2 && g.dungeon_num`; text = `"*A"` when the Magic
  Key is owned (`f.items & 4194304`, bit 22) else
  `"*" + get_key_count(dungeon_num)`.
- **Keys are PER-DUNGEON**: `get_key_count.gml` [V] counts
  `f.dm_keys[_KEY<d><i>_Acquired && !_Used]`; `g.dungeon_num` =
  `dm_rm[<rm>_Dungeon_Num]` set per area (`set_rm_data:26-110` [V] —
  `_PalcA_`..`_PalcH_` → 1..8).
- `HUD_state` is an Options pref (OFF/MIN/FULL, default FULL=2,
  `g_Create:90-93`) — port treats it as FULL until Phase G.

**Port fix (this batch):** keys group in `hud.gd` (asset
`spr_Key_icon` already extracted), shown only in palace scenes;
`Player.keys` int → per-dungeon dict (pickup / locked door / save / HUD
migrate together; scene-prefix → dungeon_num helper). Magic-Key "A" seam
included (bit 22 already collectable as MAGICAL_KEY, obj 178). This also
retires the DEFERRED "per-dungeon key scoping" entry.

### A3. Pause MAP tab in palaces — the dungeon map, not the overworld map

`PauseMenu_draw_map.gml:80-87` [V]: `g.dungeon_num` selects
`PauseMenu_draw_map_dungeon()`; paper + tears + PC-marker frame are shared
with the overworld branch (already built, Phase D).

The GM dungeon map, decoded:

- **Tile grid** `dg_dngn_map` (cols: clm, row, tsrc, xscale, yscale,
  rm_name, page, explored, elev-exit-keys) built at boot per dungeon by
  `data_dungeon_2/2a` [V] — recursion over the dungeon's exit graph from
  its entrance exit (`RoomData_Create:953-988` [V] seeds dungeons 1-8).
  `tsrc` packs TS_MENU tile coords in nibbles (`TS_MENU = 31`,
  `g_Create:1122`); base 48 + shape by the page's exit-direction pattern
  (`data_dungeon_2a:132-221`), 96 = elevator-shaft filler rows
  (`:249-300`), per-page hand overrides via the `MAP_DATAKEY1` registry
  (`:222-234`); negative coords normalized (`data_dungeon_2` [V]).
- **Explored state** = `f.dm_explored["<scene>_Explored_Page<p>"]` —
  SAVED; marked while the PC stands in a page
  (`update_explored_data:1-22` [V]); in dungeons it also lights the page's
  map tile + connected elevator-shaft tiles (`:64-141`) and tracks
  `dngn_map_pc_rc` (the marker cell). `_Map_Explored_Exception01` scenes
  reveal all their pages at once (`:16-19`). Re-synced from the save per
  dungeon entry (`DungeonMapVisible_refresh` [V]); dev override
  `g.dev_DungeonMapShowAll`.
- **Draw** (`PauseMenu_draw_map_dungeon` [V]): 8×8 TS_MENU tiles at
  `(clm+off)<<3` with ±1 mirror scales (origin compensation
  `(!scale)<<3`); clipped to the paper window (paper − 2 border);
  blinking entrance arrows on open entrances (sprites 702-705 by exit
  dir, `g.counter0 & 32` blink, offset `arrow_w/2 + 4`, up-dir at y−3;
  `PauseMenu_Create:156-163` [V]); PC marker = sprite 672 under
  `PI_PC1`, mirrored by `pc.xScale`, at the current page's cell center
  +4 (`draw_map:96-101`).
- **Centering** (`PauseMenu_update_1a:23-58` [V]): default centers the
  whole dungeon extent on the paper (`MapPaper_CLMS = 32`, dungeon
  window = paper−2, `MapDungeon_PAD1 = 1`, `PauseMenu_Create:28-40`);
  when the dungeon overflows, bias toward the PC cell with clamps, plus
  a second clamp keeping the visited region in view when it fits.
- **Label**: `_Map_Area_Name` per room ("PARAPA PALACE",
  `set_rm_data:35`) — already extracted (`room_area_names.json`).

**Port design (this batch):** `scripts/extract_dungeon_maps.py`
mini-interprets the builder (z2-analysis-toolkit grid-interpreter recipe)
→ `godot/data/dungeon_maps.json` (per dungeon: tile list + clm/row
counts); the save gains an `explored` dict marked per page-stand; the
pause MAP tab draws the dungeon branch when the scene is a palace.
Verify the port's ts_menu image contains rows 3-6 (map shapes); re-bake
if cropped.

### A4. Pinned while reading (no action this batch)

- XP `NextLevel` mini-icon after the XP text (`HUD_Step:8-32`) — Phase F.
- MAG/LIF level digits stay "1" (labeled divergence) — Phase F.
- `HUD_state` OFF/MIN/FULL pref — Phase G Options page.

### Probe additions (probe_ui, this batch)

- Per-dungeon keys: acquire/spend round-trip isolated per dungeon;
  Magic-Key "×A" branch.
- Dungeon map: extractor sanity (dungeon 1 tile count > 0, every tsrc
  nibble-valid, elevator rows present), explored-marking unit
  (page-stand sets the save key), centering formula for an
  overflow-width synthetic dungeon.
- HUD band has no probe literal (visual-only) — covered by the eyeball
  list.

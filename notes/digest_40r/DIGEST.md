# Session-40r digest (#203 bridge-digest rider — CLOSED, 2026-07-19 ~18:30)

**Lane**: the godot-ai MCP bridge, user-opened this session (editor PID 11324,
session `godot@5047`, plugin 3.0.3). Runs launched in the user's editor via
`main_run_args` → `project_run`; frames = `editor_screenshot(source="game")`
for live eyes + in-game `save_png` evals for the full-res evidence PNGs here.
`main_run_args` RESTORED to `""` at the end (it persists to project.godot).

This closes the last outstanding #203 milestone-3 digest riders (the 40j
leftovers + the two 40n rows + the jitter spot). The 40j digest
(notes/digest_40/DIGEST.md) carries the other half of the checklist
(F3/F4 panels, palace/town A/B, '?' walker in-world, FileSelect chrome).

## Checklist

| check | result |
|---|---|
| rando editor MAIN page | ✔ `01_editor_main.png` — RANDOMIZE header, all 9 rows (ITEMS/SPELLS/ENEMIES/DUNGEONS AND TOWNS/LEVEL COSTS OFF/XP OFF/OTHER/SEED/DONE) + description panel |
| ITEMS page | ✔ `02_editor_items.png` — 8 rows; rows 1-6 render DIMMED while GENERAL ITEMS is OFF (the `_row_skipped` dependent-row model live) |
| SPELLS page | ✔ `03_editor_spells.png` — TOWN SPELL / SPELL COSTS / BACK + descriptions |
| ENEMIES page | ✔ `04_editor_enemies.png` — DIFFICULTY **1** default + the 6 rows |
| **40n row: SHUFFLE SCENES** (task #224) | ✔ `05/06_editor_dungeon_scenes_off/on.png` — 4th row of DUNGEONS AND TOWNS, toggles OFF→ON, description "- SWAPS EACH DUNGEON AND TOWN ROOM WITH ONE FROM ITS SHUFFLE GROUP" |
| **40n row: SHUFFLE OVERWORLD GRAPHICS** (task #224) | ✔ `07/08_editor_other_owgfx_off/on.png` — OTHER page, directly below SHUFFLE DUNGEON GRAPHICS, toggles OFF→ON, description "- ASSIGNS EACH OVERWORLD BIOME GRAPHICS FROM A SHUFFLED LIST"; GAME OVER WARPING PENALTY **ON** + START QUEST **1** defaults visible |
| START ITEMS sub-page | ✔ `09_editor_start_items.png` |
| SEED page | ✔ `10_editor_seed.png` — EDIT SEED / NEW SEED / BACK + a live hydrated slot-1 seed (`SEED CE1FAF5C`, the 40l fresh-roll lane) |
| hint NPC talk | ✔ `12_hint_dialogue.png` — dialogue box reads **"THE CANDLE IS IN A CAVE."** on seed 777, TownA_000 (`_TownA_1`); eval-verified == the overlay row `_Rando_Hint03_0B_` VERBATIM (`THE<CANDLE<IS IN A<CAVE.`); `hint_num` 2→0 after the talk = the found-recorder + '?'-death lane (npc.gd:1343-1344) fired |
| SORRY fallback | ✔ `13_sorry_fallback.png` — **"SORRY, NOTHING."** from the dk `01_02_` NPC (vanilla-hint mark, no generated hint); `_town_name()` == `_Rauru` → the Rauru/Saria/Darunia string variant exactly (npc.gd:1338-1340) |
| rando tunic tiers | ✔ `14/15/16_tunic_tier*.png` (+ `_zoom`) — **pixel-diff PROOF**: 49 tunic pixels step `#A40000` (tier 0 base) → `#8000F0` (tier 1, SHIELD spell) → `#183C5C` (tier 2, +RING), each hex == `RandoData.pc_tunic_tier("_Palette_PC01", t)` byte-exact; `_pal_key` tracked 0→1→2 |
| live jittered-stat spot | ✔ eval — `Player.dg_xp_next` LIVE grid (e.g. ATK 101/227/433/1088/1586/3184/4291/8738/9447/9887) vs the vanilla `DG_XP_NEXT` const (100/200/500/1000/2000/3000/5000/8000/9900/9999): every cell inside the ±25% window AND == the overlay `_Level_Cost00NN` rows cell-for-cell; the full 10×9 `_Spell_Cost` jittered grid present, per-row monotone non-increasing (the GM grid shape held) |
| zero game errors | ✔ run log = info-only RANDO lines (`RANDO generated: slot 1 seed $00000309` = 777, `overlay loaded (6389 rows)`, biome/town/street shuffle prints); the only Errors-tab rows were my own eval mistakes (see lane notes) |

## Lane notes / recorded dialects

- **The REAL entry path was driven by injected input and works end-to-end**:
  title (Enter) → SELECT (Enter on REGISTER YOUR NAME) → REGISTER page →
  **Shift** (SELECT) row-advance to the RANDO row → Enter → editor ST_MAIN →
  A-pulse into ITEMS → B back → SPELLS. The remaining page shots (04-10)
  were driven by **eval state-sets** (`rando.state`/cursor/`s[key]`) — same
  draw code, deterministic; the toggle MECHANICS are already probe-pinned
  (the 5 rn_ #224 pins). Editor state + both toggles reset to defaults
  before exit; the file was never registered (no persistence).
- **Hint dk re-key dialect**: street-walker gossip dks re-roll per entry and
  the walkers churn (one-way-cross despawn), so the room-censused hint dk
  `03_0B_` (hint_db rm `_TownA_1`) was assigned by eval onto the STABLE
  signpost dialogue object (authored dk `00_00_`) before talking — the read
  path exercised (`RandoData.rd("_Rando_Hint"+dk)` → open_text → recorder)
  is byte-identical to a naturally-rolled hint NPC.
- `11_hint_npc_question_mark.png` shows the sign WITHOUT the '?' — the sign
  is a static-draw object and the post-`make()` re-key never queued a
  redraw; in real play `hint_num` is set at `make()` so the first draw has
  it. The '?' visual evidence remains 40j `10_pause_map_777.png` (a '?'
  walker in-world) — not a defect.
- **Player teleports must write `xl`/`yt`** (the GM fixed-point authoritative
  coords) — writing `.position` is overwritten next tick. First attempt
  talked to the wrong walker because of this ("HELLO YOUNG FELLOW.").

## Bridge-lane gotchas (reusable)

- `GameInput.force_held` pulses: hold ≥2 physics frames + settle; edges get
  eaten across page transitions — for menu digests prefer eval state-sets
  after proving the entry path once.
- An eval RUNTIME error (and even a COMPILE error) parks the game at a
  debugger break — it will not resume; `project_manage(op="stop")` +
  relaunch. Two breaks this session, both my eval bugs, zero game defects.
- The FileSelect is an anonymous `@Control` under `/Main/UI` — find it by
  `get_script().resource_path` containing `file_select`.
- FileSelect buttons: Enter = GM start/confirm, A(128 via force_held) =
  confirm in the editor, B(64) = back, Shift = SELECT (row-advance on
  REGISTER). Title needs Enter (pause channel — NOT a force_held bit).

## Hygiene

- Slot-1 777 sidecars (`save_1_Rando_Data/RandoDungeonTilesetData/
  Rando_Spoiler`) deleted from user://; `save_1.json` = the pristine
  uncreated stub (mtime 12:52 unchanged), `save.json` (Jul 10) untouched.
- `main_run_args` restored to `""` (verified old_value round-trip).
- Editor Debugger Errors tab cleared (my 2 eval-error rows; the clear also
  swept the long-standing lint rows — they repopulate on next reload).
- No stray Godot processes killed; the user's editor left running.

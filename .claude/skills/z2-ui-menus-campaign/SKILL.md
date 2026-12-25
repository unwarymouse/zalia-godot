---
name: z2-ui-menus-campaign
description: "Use when starting or continuing ANY UI/menu work on the z2-gm-port repo: HUD (life/magic meters, XP, keys, lives), pause menu / subscreen (SPELL, ITEM, MAP tabs), file select (save slots, register, eliminate, name entry), options menu, level-up menu, title screen, boot flow, menu freeze semantics, menu fonts/glyphs — this is the migration step-7 campaign runbook with phases, gates, GML sources, probe specs, and user-playtest checklists. Also use when asked 'what UI exists today' or 'can we start menus yet'."
---

# z2-ui-menus-campaign — the step-7 UI/menus campaign

This is an **executable campaign**, not a hint sheet. It exists so a session
with zero prior context can carry migration step 7 (ARCHITECTURE.md §III.6
item 7: "UI/menus built fresh against Part IV research") forward one phase at
a time, with the user playtesting between phases. Follow phases in order,
check every gate, and route every phase through **z2-change-control**
(doc-first: the design doc for the affected menu system must be agreed with
the user BEFORE code — that is the rewrite directive).

Jargon, defined once:

- **GM / GML** — GameMaker Studio 1.4 and its script language. The original
  game is decompiled into `extracted/code/` (2,066 `.gml` files). Read GML
  with the traps list in GM_PORTING_PLAYBOOK.md §1 (truthiness is `> 0.5`,
  `sign_(0) = -1`, `isVal` = equality-with-any).
- **Probe** — a headless Godot `SceneTree` script in `godot/tests/` that
  ticks systems deterministically and asserts exact values. The probe suite
  is the behavior contract; it must stay green through every slice.
- **`g` / `f` / `p`** — GM's persistent manager instances: game state, save
  state, palette/presentation (GLOBALS_CONSTANTS.md §1).
- **`gui_state` / `menu_state`** — GM's two menu-state axes; see §3.1. Do
  not confuse `g.menu_state` (PauseMenu open/close phase ladder) with the
  OptionsMenu's own instance field also named `menu_state` (its sub-page).
- **counter1 / counter0 / timer_b** — GM frame counters: `counter1` is THE
  gameplay cadence counter (& 255, reset each room), `counter0` ticks every
  unpaused frame, `timer_b` is the 21-frame slow-unit clock (canon #4).
- **FELT slice** — any change the player can feel or see; requires an
  explicit user-playtest gate (rewrite directive). Every phase of this
  campaign ends FELT — menus are new visible surface.

---

## 0. "You are here" — port UI state as of 2026-07-05 (verified)

What exists in the port today (all verified by reading the files on
2026-07-05):

| Piece | Where | State |
|---|---|---|
| HUD strip | `godot/scripts/hud.gd` (73 lines, `class_name HUD extends Control`), instanced by `main.gd:236` (`$UI.add_child(HUD.new())`) into the `UI` CanvasLayer of `godot/scenes/main.tscn` | **Placeholder**: `ThemeDB.fallback_font` text + `draw_rect` bars. LIFE = 4×16-hp bars, MAG bars, `XP %d`, `KEYS %d`, `x%d P%d` lives/palaces, SPELL name line, item-icon row, and an inline **boss bar** (`hud.gd:65-73`, drawn from the `"boss"` group while a boss lives). Nothing GM-shaped. |
| Dialogue box | `godot/scripts/dialogue_box.gd` (78 lines), instanced by `main.gd:237` | Working typed-text window (1 char/frame, `<` = line break), rect-drawn, fallback font. Freeze + button-consume handled by `main.gd:521-530`. |
| Debug label | `main.tscn` `UI/Info` Label; `main._update_label` | Scene/status debug text, not game UI. |
| Pause menu | — | **Does not exist.** No pause/start button exists at all: `godot/scripts/game_input.gd` defines only R/L/D/U/B/A bits. |
| File select | — | **Does not exist.** Saves are a single-slot 12-key JSON (`godot/scripts/save_game.gd`, `user://save.json`) vs GM's 3 slots × 28-key schema. |
| Options menu | — | **Does not exist.** |
| Title screen / boot flow | — | **Does not exist.** `main.gd` `_ready` boots straight into `HOME_SCENE := "TownA_007"` (main.gd:170) or `--scene=`/`--overworld` CLI picks; `enum Mode { BOOT, SIDE_SCROLL, OVERWORLD }` at main.gd:472. |
| Level-up menu | — | Does not exist (port has partial XP; `Player.atk_level` static). |

Diff-against-reality one-liners (run these before trusting the table above):

```powershell
Get-ChildItem Q:\claude_code\z2-gm-port\godot\scripts | Where-Object Name -match 'hud|menu|pause|title|file_select|options'
Select-String -Path Q:\claude_code\z2-gm-port\godot\scripts\main.gd -Pattern 'HUD.new|DialogueBox.new|Mode \{'
Select-String -Path Q:\claude_code\z2-gm-port\godot\scripts\game_input.gd -Pattern 'const|pause' -CaseSensitive:$false
```

If a `pause_menu.gd`, `ui/` folder, or a pause bit in GameInput exists, a
later session already advanced this campaign: read `notes/PROGRESS.md` and
ARCHITECTURE.md §III.6 item 7 for the phase log before doing anything.

---

## 1. PHASE 0 — preconditions and honest ordering

### 1.1 Where step 7 sits (check before starting ANY phase)

ARCHITECTURE.md §III.6 orders the migration: step 6 = "**Player FSM**, then
**Boss chain**, then **SceneDirector** (main.gd dissolves last)", step 7 =
UI/menus. Snapshot **as of 2026-07-05, per §III.6 — trust that doc over this
snapshot** (the repo is under active development; the user did SceneDirector's
mode-FSM core before the Boss chain, out of the header order):

- Player FSM: **COMPLETE** (§III.6 entries 6-FSM-1..4 all `[DONE
  2026-07-05]`; SPAWN and full-lock rungs consciously deferred to the
  SceneDirector and Boss-chain steps respectively — documented in
  `player.gd` `_select_state`).
- Boss chain: **not started**.
- SceneDirector: **mode-FSM core DONE** (6-SD-1/6-SD-2 `[DONE 2026-07-05]`:
  explicit `Mode` enum {BOOT, SIDE_SCROLL, OVERWORLD}, `match mode`
  dispatcher, `_set_mode` choke point — all still inside main.gd; full class
  extraction to `world/scene_director.gd` explicitly deferred). The part step
  7 gates on — the **Boot → Title/FileSelect → GameOver lanes** (§III.4) and
  the main.gd dissolve — is **still open**: the port has no Title/FileSelect/
  GameOver modes yet (6-SD-1's own log entry says so).

**Gate check** (run at the start of every campaign session):

```powershell
Select-String -Path Q:\claude_code\z2-gm-port\ARCHITECTURE.md -Pattern 'Boss chain|SceneDirector|UI/menus|6-SD|step 7' -Context 0,1
```

Read the hits in §III.6. The gate question is NOT "does any SceneDirector
slice carry `[DONE]`" — the 6-SD-* mode-FSM slices already do. It is: **does
the SceneDirector step provide the Boot/Title/FileSelect/GameOver lanes?**
Phases 5b/6 open only when those lanes exist.

### 1.2 What is startable NOW vs GATED

The user chose UI/menus as the flagship campaign even though step 7 sits
after SceneDirector — because much of it does not actually depend on
SceneDirector. Honest split:

| Phase | Startable now? | Why / gate |
|---|---|---|
| 1 — research + spec docs | **YES** | Pure reading + writing; no code. Do it first regardless. |
| 2 — HUD pixel-exactness | **YES** | Replaces the placeholder `hud.gd` in place; the HUD is per-room UI, orthogonal to scene management. One landmine: the HP-unit divergence (§4 Phase 2). |
| 3 — PauseMenu as a modal | **YES** | GM's PauseMenu freezes the sim exactly the way the port's dialogue box already does (main.gd:521-530 early-returns `_tick_side_scroll`). A modal over the current main is faithful to GM's own structure (update_menus gates A2). Needs a new pause input binding (user decision). |
| 4 — OptionsMenu | **YES (reduced)** | Data-driven registry + pages; only options whose backing feature exists in the port. Persistence design must be agreed first. |
| 5 — FileSelect | **SPLIT**: 5a schema + screen YES (after Phase 1 doc agreed); 5b "slot pick boots a run" **GATED on SceneDirector's lanes** | The screen, name entry, register/eliminate, and the 28-key slot schema are self-contained. But `file_load → room_goto_(5) → NextLife → f.reen re-entry` is SceneDirector's Boot/GameOver lane (ENGINE_SPINE §1.3); without it there is nothing correct to boot into. 5b's gate = the §1.1 check shows the Boot/GameOver lanes exist (the 6-SD mode-FSM slices alone do NOT open it). |
| 6 — Title screen + boot flow | **GATED on SceneDirector's lanes** | Title/FileSelect ARE SceneDirector states (§III.4). The 6-SD mode-FSM core (BOOT/SIDE_SCROLL/OVERWORLD) exists in main.gd, but the Title/FileSelect/GameOver lanes do not; building them before the SceneDirector step provides those lanes would create a second scene-flow owner and bolt more onto main.gd. Spec them in Phase 1; build them when the gate opens. |

If the user asks to start a gated phase anyway: say the gate, propose the
startable subset (spec doc, or 5a), and record the decision in the phase
plan doc. Do not silently build gated work.

### 1.3 Change-control routing (non-negotiable)

Every phase below follows the batch lifecycle owned by **z2-change-control**:

1. Write/extend the plan doc `notes/UI_MENUS_PLAN.md` (pattern: the worked
   plan docs `notes/COMBAT_FIDELITY_PLAN.md`, `notes/SPAWNER_PLAN.md`) —
   root causes/GML citations → phases → verification plan.
2. Get the user's explicit agreement on the design section BEFORE code
   (rewrite directive, 2026-07-04: documentation gates coding).
3. Implement in slices; full probe suite + soak after every slice.
4. User playtest gate (all UI work is FELT).
5. Log completion in ARCHITECTURE.md §III.6 item 7 + `notes/PROGRESS.md`,
   per **z2-docs-and-writing** conventions. New conscious gaps go to
   DEFERRED.md — the only backlog.

Probe rule (the load-bearing one, GM_PORTING_PLAYBOOK.md §3): **every
expected literal in a probe must be derived from the GML, cited — never
from what the port currently outputs.**

---

## 2. The solution menu (ranked)

### (a) RECOMMENDED — `ui/` menu scenes on the CanvasLayer + a MenuDirector FSM that SceneDirector will absorb

Shape: each screen is a scene/script under `godot/ui/` (the §III.1 target
tree names `ui/` for "HUD, dialogue, menus") — `ui/hud.gd`,
`ui/pause_menu.gd`, `ui/options_menu.gd`, `ui/file_select.gd` — children of
main.tscn's existing `UI` CanvasLayer. A small typed `MenuDirector`
(state machine: NONE / PAUSE / LEVEL_UP / DIALOGUE / OPTIONS, mirroring
GM's `gui_state` axis, values §3.1) owns which modal is up and exposes
`sim_frozen() -> bool`. `main._tick_side_scroll` consults it exactly where
it consults `DialogueBox.is_open` today (main.gd:523).

Why recommended: GM itself runs menus OUTSIDE the gameplay sim — menu input
runs in `g_Step_A1`/`update_menus` every action frame while `g_Step_A2`
(the sim) is gated off (`gml_Script_g_Step.gml:76-93`). A modal layer +
freeze flag is the faithful translation, and the MenuDirector's states are
a strict subset of the future SceneDirector FSM (§III.4) — when
SceneDirector lands, it absorbs MenuDirector as its in-scene GUI axis
rather than fighting it.

Theory obligations you must discharge in the Phase-1 doc (all derivable
from the sources in §3):

1. **The freeze semantics** — what ticks and what freezes per `gui_state`
   (§3.1 table, derived from `gml_Script_g_Step.gml` — read it yourself;
   note the ENGINE_SPINE §2.5 imprecision flagged there).
2. **Input routing** — the opening press must not also swing the sword.
   GM ordering does this for free (update_menus consumes Pause in A1; A2 is
   already gated the same frame). The port precedent is the NPC-talk
   consume: `main.gd:536-545` clears `attack_pressed` + the B bit from
   `pressed`/`held` after a talk, and the dialogue block `main.gd:521-530`
   early-returns before `player.tick()`. Copy that pattern.
3. **World-draw suppression** — while the PauseMenu is up GM hides all
   GameObjects every frame (`set_go_can_draw_self(0)`,
   `gml_Script_update_menus.gml:29`) and swaps the mob palette section
   (`PauseMenu_update` case 3). Decide and document the port equivalent
   (hide the scene node vs draw the opaque window background sprite-525
   fill — `PauseMenu_Draw.gml:8-11` draws a WindowBackground fill first).
4. **Pause input binding** — GameInput has no pause bit. Adding one (bit
   value, keyboard key, `pressed` edge) is an input-mapping decision the
   user signs off in the Phase-3 plan doc. GM's own FileSelect maps
   start=Pause, select=Magic, a=Jump, b=Other1
   (`gml_Script_FileSelect_Step.gml:9-23`).

### (b) FENCED — extend main.gd's inline modal pattern

Acceptable ONLY for Phase 2 (HUD): `hud.gd` is already a standalone class
added to `$UI`, so HUD work never touches main.gd beyond what exists.
For anything stateful (pause/options/file select), do NOT add new inline
sub-states to `_tick_side_scroll`: main.gd (large and churning — current
line count: z2-architecture-contract, volatile) is scheduled to dissolve
into SceneDirector, and every inline addition is future demolition work. If you must touch main.gd, keep it to: one
`MenuDirector.sim_frozen()` check + one `add_child` per screen —
extraction-ready, nothing else.

When (b) is correct: never as the end state. It is the bridge for wiring a
scene built under (a) into today's main loop.

---

## 3. GM UI system map — the data the implementer needs

Everything below was read from the named GML files on 2026-07-05. Cite
these files (with `gml_Script_….gml:lines`) in plan docs and probe
comments; summarize, don't fork — the deep docs are docs/gm/
PRESENTATION_UI.md §3, SAVE_INVENTORY.md, ENGINE_SPINE.md §1-2,
GLOBALS_CONSTANTS.md.

### 3.1 The two state axes and the freeze table

`gui_state` enum (`gml_Script_g_Create.gml:2050-2059`, `_a++` idiom from 0):
NONE 0 · PAUSE 1 · LEVEL_UP 2 · DIALOGUE1 3 · DIALOGUE2 4 · DIALOGUE3 5 ·
OPTIONS 6 · QUIT_APP 7 · EDIT_PAL 8 · GEE 9.

Per-frame gating, read from `gml_Script_g_Step.gml` [V]:

- `:19-22` app-pause gate (`can_update_frame`) — exits the whole frame.
- `:25` `counter0` ticks every unpaused frame (even in menus).
- `:56` `update_QuitAppMenu()` then `update_OptionsMenu()` — either
  returning true **swallows the frame** (their screens run, nothing else).
- `:76` `_GUI_CONDITION = gui_state ∈ {NONE, DIALOGUE1, DIALOGUE2,
  DIALOGUE3}`.
- `:77-81` `update_game_timers()` (counter1, timer_b, stun/attack timers —
  ENGINE_SPINE §2.5) runs only under `_GUI_CONDITION`.
- `:90-93` `g_Step_A2()` (the entire gameplay sim) runs only under
  `_GUI_CONDITION` (plus room type A, spawn timer spent).
- `update_menus` (`gml_Script_update_menus.gml`, 52 lines) is called from
  `g_Step_A1` (`gml_Script_g_Step_A1.gml:15-21`), which runs every action
  frame — so menu input/animation advances while the sim is frozen.

| gui_state | counter1 / timer_b / stun timers | A2 sim | counter0 | who runs |
|---|---|---|---|---|
| NONE | tick | runs | ticks | gameplay; update_menus watches for Pause/XP threshold |
| DIALOGUE1/2/3 | **tick** | **runs** (PC is pc_locked; enemies keep simulating) | ticks | update_Dialogue via update_menus:2-9 |
| PAUSE, LEVEL_UP | frozen | frozen | ticks | PauseMenu_update / update_LevelUp via update_menus |
| OPTIONS, QUIT_APP | frozen | frozen | ticks | their update_* swallow the frame at g_Step:56 |

> **Doc-drift flag (found 2026-07-05, unresolved):** ENGINE_SPINE.md §2.5
> says counter1-keyed behavior "freezes during dialogue/menus". The code
> (`g_Step.gml:76-93`) includes DIALOGUE1/2/3 in `_GUI_CONDITION`, so
> counter1 and A2 **do run during dialogue** and freeze only for
> PAUSE/LEVEL_UP/OPTIONS/QUIT_APP (PRESENTATION_UI §3.3's "freezing A2"
> phrasing has the same imprecision). Phase 1 must re-verify this read and
> file the clarification through z2-docs-and-writing's SUPERSEDED/ledger
> mechanics — do not silently rely on either version. Port note: the port
> currently full-freezes the world during dialogue (main.gd:523-530), a
> known divergence already in DEFERRED.md ("Movement lock during dialogue
> is a full freeze; GM pc_lock is per-axis").

`g.menu_state` (init 0 at `g_Create.gml:2061`) is the **PauseMenu phase
ladder**, driven by `gml_Script_PauseMenu_update.gml` (175 lines) [V]:

| menu_state | phase | exact behavior |
|---|---|---|
| 1 | setup | refresh lives/keys/kakusu texts (`CHAR_TIMES = "*"`, g_Create:320), per-quest ITEM x-offsets (quest 1: NOTE@20 MIRROR@36 TROPHY@56 MEDI@76 CHILD@93; quest 2: 17/31/48/65/81 + BOTTLE@96 — update:18-45), MapAreaName resolution (Bulblin-undisguised → "???"; encounter → OW area-name grid by pcrc; else `dm_rm["<rm>_Map_Area_Name"]` — :59-71), play `_OpenGUI`, ++ |
| 2 | udp pass | rebuild draw params, ++ |
| 3 | palette | `state &= 3`, default tab SPELL; save room palette, swap MOB palette section (`change_pal` + PAL_MOBS at PAL_POS_MOB1 — :96-97), ++ |
| 4 | slide-open | `menu_built_count` steps 1/frame toward ANIM_FRAMES_DEF **11** (= Window_ROWS_DEF 23 >> 1) or ANIM_FRAMES_MAP **21** (= 11 + (MapWindow_CLMS 34 − Window_CLMS_DEF 14) >> 1) for the MAP tab (PauseMenu_Create:22-42; GUI_WIN_CLMS1 = 14 at g_Create:1116, MapPaper_CLMS = 32 at Create:28); at target → 5 |
| 5 | **interactive** | `PauseMenu_update_2a` (input; below). Pause press → 6 |
| 6 | close begin | if built_count > 11 or MAP tab: nibble-swap `state = (state<<4)|(state>>4)` and shrink first; → 7 |
| 7 | slide-close | built_count-- to < 0, restore room palette, → 8 |
| 8 | done | `gui_state = NONE; menu_state = 0; menu_built_count = 0` |

Tab switching re-enters phase 4 with the new tab's frame target, so
SPELL/ITEM↔MAP animates the window width (14↔34 columns at 2 cols/frame).
These are per-frame counters — **do not float or tween them**.

`PauseMenu_update_2a` (127 lines) [V], the interactive phase:

- Tab cycle: `Input.pressed & SCB_R / SCB_L` → `state_dir = ±DUR_ARROW_BLINK`
  (**6**, Create:19); low nibble cycles 1→2→3→1 skipping 0
  (`state += sign; &3; += sign*!state; &3`), previous tab parked in the
  high nibble; `_CursorSpellMenu` sound; MAP involved → a 2-frame
  `mapDelay1` backup/timer detour (:114-121), else `menu_state--` (back to
  the resize phase).
- SPELL tab: cursor rotates `g.spell_selected` as a **bit**: index =
  `bitNum(sel)−1`, `index = (index + SPELL_COUNT + sign_(Down_held)) %
  SPELL_COUNT`, `sel = 1 << index`, repeat up to SPELL_COUNT times until
  `f.spells & sel` (:27-37). `sign_(0) = −1`, so Down = +1, otherwise −1.
  **Selection IS the equipped spell**: `g.spell_ready = g.spell_selected`
  when learned (:44-47).
- ITEM tab: no cursor; tab change allowed.
- MAP tab in a dungeon: h/v cursor scrolls `map_clm_off`/`map_row_off`
  when the visited extent exceeds the paper (MapDungeon_CLMS 30 × ROWS 17,
  PAD 1 — Create:38-40), clamped (:62-90).
- Cursor auto-repeat (`gml_Script_gui_tmr_cursor_v.gml`, 22 lines) [V]:
  fires immediately on direction change (reload 16), then every 7 frames —
  the 16-then-7 cadence. `gui_tmr_cursor_h` mirrors it horizontally.

Tab content renderers (Phase-1 reading; verified files):
`PauseMenu_Draw.gml` 65 (dispatch: sprite-525 window background fill, tab
frame surfaces `MenuFrame_srf_SPELL/ITEM/MAP`, L/R nav arrows + texts,
area-name footer) · `PauseMenu_Draw_1.gml` 138 · `PauseMenu_draw_spell_menu
.gml` 50 (rows at 16px pitch, only learned spells, cost displayed as
`get_spell_cost >> 1`, CUCCO name swap, unaffordable/active palette mods) ·
`PauseMenu_draw_spell.gml` 24 · `PauseMenu_draw_inventory.gml` 94 (the
`dg_items` grid: bit `1<<i` at `(x1 + dist1*(i%8), y1 + dist2*(i div 8))`,
8 per row, icon from `dm_ITEM["<hex bit>_Sprite"]` — Create:358-368; lives
×N / keys ×N-or-"A" (magical key bit 4194304) / kakusu icons `dg_icons1`,
Create:116-142) · `PauseMenu_draw_map.gml` 110 + `_draw_map_dungeon.gml`
119 (visited rooms from `f.dm_explored`, PC marker, entrance arrows) +
`_Draw_map_Overworld8x8.gml` 11 / `_Draw_map_Overworld16x16.gml` 37 ·
`PauseMenu_udp.gml` 542 (all geometry) · `PauseMenu_update_1a.gml` 59 ·
`PauseMenu_map_set_pcrc.gml` **0 lines (empty — decompiler artifact; do
not hunt for its body)** · `PauseMenu_GameEnd.gml` 472 (registry cleanup).

### 3.2 HUD (Phase-2 spec) — `gml_Script_HUD_Create/Step/Draw.gml` (97/124/54 lines, all read [V])

The HUD is a per-room instance created at `g_Room_Start` step 14, drawn
under palette `PI_MENU1 = PI_GUI1`, depth −264 (HUD_Create:8-9).

Sprites (ids → names via `extracted/meta/sprites_order.txt`; PNG frames in
`extracted/sprites/<name>/`):

| id | name | role |
|---|---|---|
| 525 | spr_1x1_WHT | 1×1 white pixel, stretched for meter fills |
| 643 | spr_HUD_life_container | HP container cell (8px stride) |
| 644 | spr_HUD_magic_container | MP container cell |
| 645 | spr_stat_meter_head_life | "LIFE" meter head |
| 646 | spr_stat_meter_head_magic | "MAGIC" meter head |
| 662 | spr_text_slash_forward | XP slash |
| 669/670/671 | spr_Menu_Sword_icon_1a / spr_menu_bottle_icon / spr_Menu_Heart_icon_1a | ATK/MAG/LIF level icons (`g.SPR_ICON_*`, g_Create) |
| 672 / 673 | spr_Lives_icon / spr_Key_icon | lives, keys |
| 649 | spr_Font1 | default game font — **fonts are sprites**; `extracted/fonts/` exists but is EMPTY (verified). Selectable set `dl_game_font = [649, 655, 656, 657, 658, 659, 660, 661]` (g_Create:323-326); FileSelect uses FONT_SPRITE1 = 651 spr_Font2; 650 = spr_Font_Hyrulian. |

Layout math (HUD_Create/Step [V]) — the strip is centered:

- `_CLMS = (1 + CONT_MAX_MP + 1) + (1 + CONT_MAX_HP + 1) + (XP_CHAR_COUNT*2
  + 2)` with CONT_MAX 9 (f_init, SAVE_INVENTORY §3.6 mirror) and
  XP_CHAR_COUNT 4 → 11 + 11 + 10 = 32 columns; `X_BASE = VIEW_W_ (240) −
  (32*8)/2 = 112` (view-relative; add `viewXL()`).
- Groups: MP head at X_BASE (112), HP head at `+ (9+1)*8 + 8` → 200, XP
  text at → 288. Rows: `Y_LINE1 = global.HUD_YOFF1`, `Y_LINE2 = Y_LINE1 +
  9`. HUD_YOFF1 is branch-dependent (`g_Create:1138` vs `:1142` → 7 in the
  wide-view branch); **derive the active branch in Phase 2, don't assume**.
- Meter draw order (HUD_Draw:5-27): fill first (sprite 525 stretched to
  `MeterFill_w` × METER_H at MeterFill_COLOR), then container row (count =
  `cont_cnt_hp/mp()` — OWNED containers), then the head sprite. Fill
  starts at head_x + 8 (HUD_Step:89-100).
- **Fill width = `ceil(hp / 4)` px** (`MeterFill_AMOUNT_PER_PIXEL = 4`,
  HUD_Create:19; HUD_Step:95-96) — one container (32 hp) = 8 px cell.
  Colors: HP fill `p.C_RED3`, MP fill `p.C_WHT1` (HUD_Create:34,41).
- Level icons + digits at `XP_X + 8` with 24-px stride (`(2+1)<<3`);
  XP text = `get_xp_str(xp) + "/" + get_xp_str(xpNext)`; next-level icon =
  the track whose threshold equals `f.xpNext` (HUD_Step:15-31).
- Lives (`"*" + lives`, icon 672) at HP_X on line 1; keys at +40, only in
  dungeons (`Keys_can_draw = HUD_state >= 2 && g.dungeon_num`), `"*A"`
  with the magical key (items & 4194304) (HUD_Step:33-42,112-119).
- Queued-spell readout (icon + name from `dm_Spell["<hex>_Name"]`, strobe
  via `p.dg_PI_SEQ` row 4) gated by `g.mod_HUD_SPELL_READY` (HUD_Step:43-82).
- Visibility: `can_draw_self = ChangeRoom_timer <= 0 && global.HUD_state`
  (HUD hidden during room transitions); `global.HUD_state` is a 0/1/2
  ladder (g_Create:90-93) surfaced as the Options "HUD STATE" entry —
  state ≥ 2 shows lives/keys/spell/next-level extras.

**Landmine — HP units**: the port runs `Player.HP_MAX := 64` ("raised by
heart containers (cap 128)", player.gd:99) vs GM `hp = containers × 32`
(default 3 × 32 = 96, cap 288, SAVE_INVENTORY §1.5). A pixel-exact GM meter
cannot be drawn from port units. Phase 2 must put this to the user via the
plan doc: (i) adopt GM hp/mp units now (FELT — damage numbers rescale;
touches combat tables) or (ii) draw GM geometry parameterized on port units
(8 px per port-container) and defer unit adoption to Phase 5a's schema
work. Do not decide silently.

The PC-attached presentation chain `p_Draw` (`gml_Object_p_Draw_0.gml` →
`gml_Script_p_Draw.gml` 2 → `gml_Script_p_Draw_1.gml` 148) is NOT the HUD —
it draws PC-space overlays; read it in Phase 1, schedule any port work
where its features belong (player presentation, not this campaign).

### 3.3 FileSelect (Phase-5 spec) — 41 `gml_Script_FileSelect_*.gml` files, of which 24 are rando-named and OUT OF SCOPE

Core files (17, all verified): Create 286 · Step 291 · Main_update 85 ·
Register_update 88 · Eliminate_update 70 · register_file 166 ·
cursor_move 80 · build_surfaces 88 / _1 178 / _2 655 · Draw 136 · udp 131 ·
udp2 14 · Room_Start 105 · Room_End 384 · End 380 · get_file_seed 13.
Helpers: `FS_set_stats` 24 (the 3×7 per-slot stats grid),
`FS_cursor_char_move` 43.

State machine (Create:14-22): `State_NULL 0 → State_MAIN 1 →
State_REGISTER 2 / State_RANDO 3 (OUT OF SCOPE) / State_ELIMINATE 4`;
transitions run through NULL with counter1-keyed cover fades (the `CUE_*`
constants, Create:201-218 — e.g. slot-pick boots at `counter1 ==
CUE_CHANGE_ROOM (8)`, Step:91-166).

- Input mapping (Step:9-23): start=Pause, select=Magic, a=Jump, b=Other1;
  Confirm = A or Start; Back = B (or backspace key).
- MAIN: cursor over [slot1, slot2, slot3, REGISTER(3), ELIMINATE(4)];
  SELECT cycles (default `GUI_NAV1_VER`), up/down under ver 2
  (Main_update:1-14). Cursor skips: uncreated slots; REGISTER only
  selectable if a free slot exists; ELIMINATE only if any slot is created
  (cursor_move:6-52). Per-slot display = name / quest icon (668
  spr_2nd_quest_icon) / deaths / ATK-MAG-LIF levels / crystals / 1-up doll
  (667 spr_Doll_PC_1a_WRB) via `FS_set_stats` + Draw.
- Slot pick (Main_update:22-48): reset the default tables (dm_room_history
  clear; dm_spawn, PBags, dolls, keys ← `_DEFAULT`s; XP/HP lists; spell
  cost + xp_next + enemy_damage grids), `set_save_props_def()`, `file_load
  (n)` — then Step's cue block seeds quest puzzles and
  `room_goto_(5)` (rmB_NextLife) which restores hp/mp/lives and re-enters
  at `f.reen` (ENGINE_SPINE §1.3). The port's 5b must reproduce this
  reset-then-load ordering through Save/Game services.
- REGISTER (Register_update): rows 0-2 = the name row (only
  `Register_file_num` selectable); typing = A/Start writes
  `CharTable_CHARS[cursor]` at position `REGISTER_new_save_file_name` then
  advances `(pos+1) % 8`; B advances without writing; d-pad moves the char
  cursor (`FS_cursor_char_move`). Char table (Create:38-52): rows
  `"A B C D E F G H I J K"`, `"L M N O P Q R S T U V"`, `"W X Y Z - ."`,
  `"0 1 2 3 4 5 6 7 8 9"`; linear string = `"ABCDEFGHIJKLMNOPQRSTUVWXYZ-."
  + "?????" + "0123456789 "` (trailing space = space). Row 3 = RANDO page
  (OUT — keep the row, gray/no-op it), row 4 = END: blank name becomes
  `"-"` (:64-78), then `FileSelect_register_file`.
- **Quest-2 easter egg** (register_file:25-28) [V]: quest_num = 2 when the
  name contains `"ZELDA"` and every other char is a space
  (`string_count(" ") == len − 5`). **Register the value into the slot
  (seam; show icon 668) — do NOT implement quest-2 content** (out of scope
  by user decision 2026-07-04; DEFERRED.md "Systems"). The port's game
  keeps assuming quest 1; the quest-2 ITEM-tab layout etc. live only in
  the Phase-1 spec doc.
- Registration writes (register_file:30-33 + init_new_save_file 10 lines →
  set_save_props_def 42): full 28-key defaults per SAVE_INVENTORY §1.2-1.3
  (name; quest; levels 1/1/1; cont pieces `"111213212223313233"`;
  `reen = "_WestA_0000"`; seeded `dm_quests`…). The rando sidecar branch
  (:52-138) is OUT OF SCOPE — preserve `_Save_File_Settings` as an opaque
  stored key only.
- ELIMINATE (Eliminate_update): pick a created slot → blank the name,
  `file_save(N, 1)` (the eliminate flag), `_EliminateFile` sound; END row
  → REGISTER if a slot is now free, else MAIN.
- Cursor sprite = fairy (sprites 665/666, `dl_Fairy_SPRITES`
  g_Create:1094-1096) toggling every 4 frames (`!(timer & 3)`, Step:224-227).
- Sounds: `_CursorFileSelect`, `_CursorSpellMenu`, `_ChooseChar`,
  `_ItemDrop`, `_EliminateFile` — **all present in
  `godot/data/audio_themes.json`** (verified 2026-07-05).

Save schema: the 28-key table is SAVE_INVENTORY.md §1.2 (source
`gml_Script_file_save.gml:62-86` 158 lines / `file_load.gml` 289 /
`f_init.gml` 182). Phase 5a replaces `save_game.gd`'s 12-key single-slot
JSON with 3 slots × that schema behind the Save service — via
change-control (it obsoletes existing user saves; migration/discard is a
user decision).

### 3.4 OptionsMenu (Phase-4 spec) — 18 `gml_Script_OptionsMenu_*.gml` files + `update_OptionsMenu.gml` 147 + `udp_OptionsMenu.gml` 55

Frame gate (`update_OptionsMenu` [V]): action rooms only; opens when
`gui_state == NONE` and the open chord fires — keyboard key
`OpenClose_Key_KEY = 79` ('O', Create:53) or pad `GP_Other3_held +
GP_Other4_held + GP_Other2_pressed` (:28). Own sub-state machine:
IDLE_CLOSED → OPENING1 (`_OpenGUI` sound) → OPENING_ANIM (anim_frame to
ANIM_FRAMES_DEF) → OPEN1 (page dispatch) → CLOSING1/ANIM/3 (restores the
backed-up gui_state). Sets `gui_state = gui_state_OPTIONS` while open →
the §3.1 freeze applies. Its **own** `menu_state` field = the page:
MAIN → INPUT_CONFIG → DEV_TOOLS → AUDIO_CUSTOM → RANDO → OTHER
(Create:79-84).

The registry (`dm_options`, Create:5 + builders throughout): per option
datakey — `<dk>_Font`, `<dk>_Option_Text`, `<dk>_State<hexN>_Text` (the
cyclable state labels), `<dk>_Description<hexN>` (footer lines);
availability filtered by `OptionsMenu_option_is_avail` (204 lines). Port
translation: a typed OptionDef Resource/JSON with the same fields — the
menu renders the registry, never hardcodes rows.

Pages, verified content:

| page | update script | options (Option_Text strings) | port disposition |
|---|---|---|---|
| MAIN | Main_update 262 | SND_VOL, MUS_VOL, MUSIC_SET, PC_SPRITES, FULLSCREEN, APP_SCALE, INPUT_CONFIG, DEV_TOOLS, RANDO, OTHER, FORCE_GAMEOVER, CLOSE (case labels, Main_update) | volumes/fullscreen/scale map to Godot audio buses + window; MUSIC_SET see AudioCustom; RANDO row hidden (seam); FORCE_GAMEOVER needs the GameOver lane → defer with Phase 6 |
| INPUT_CONFIG | InputConfig_update 275 | per-action rebind rows | two states: `InputConfigState_MAIN ↔ _EDITING` (capture: next pressed pad input binds — :24,52-61); port: capture into the Pad service mapping |
| AUDIO_CUSTOM | AudioCustom_update 256 + refresh_indicator_states 71 | audio-set picker + per-theme track preview | GM has 13 selectable sets built in `gml_Script_Audio_Create.gml` (~4,270 lines; `add_sound_data(asset, volume, theme, set[, intro])`): `_Default`, `_Zelda2_FDS`, `_Nikos8BitStereo`, `_Zelda1`, `_Castlevania2`, Isabelle/SteelCrescent/Wyng packs, `_Random1`, `_RandomCustom` (PRESENTATION_UI §2.1). **The port ships only the `_Default` mapping** (`godot/data/music.json` + `audio_themes.json`) — build the picker over a 1-entry set list; other sets = grayed seam until their tracks are extracted |
| OTHER | Other_update 227 | BACKGROUND FLASHING, DIALOGUE SPEED, GAME FONT, MARK HIDDEN OVERWORLD EXITS, HUD STATE, QUEST TIMER, TORCH LIGHTING, SCREEN SHAKE, BACKGROUND COLOR BLACK ONLY, STAB FRENZY, ALTERNATE OVERWORLD GRAPHICS, IT'S HALLOWEEN?, FEATHER ITEM(DOUBLE JUMP), GRAPHICS EFFECTS EDITOR, BACK (Create:455-579) | implement only rows whose backing feature exists (HUD STATE and GAME FONT become real in Phases 2/3); every omitted row gets a disposition line in the spec doc |
| DEV_TOOLS | DevTools_update 322 | debug toggles | optional; port has CLI/debug-key equivalents (z2-config-and-flags) |
| RANDO | RandoOptions_update 173 | rando toggles | **OUT OF SCOPE** — page absent/hidden, registry seam kept |

Persistence: GM stores prefs via `load_game_pref`/`save_game_pref`
(`gml_Script_load_game_pref.gml` 200 / `save_game_pref.gml` 75) — a
separate prefs file, NOT the save slots. Phase-4 doc must define the port
equivalent (e.g. `user://prefs.json` owned by a service) and its schema.

### 3.5 Title screen + boot flow (Phase-6 spec)

Boot chain (ENGINE_SPINE §1.1-1.3, sources verified): game opens in
`rmB_Start_Wide` (room index 0) → `obj_start` Create builds every manager
in exact order (`gml_Script_obj_start_Create.gml`, 100 lines) →
`obj_start_Step` waits DURATION1 = 7 frames → `goto_title_rm()`
(`gml_Script_goto_title_rm.gml`, 14 lines: resets counter1/pc_lock/
cutscene/game_end_state, `f.reen = "_WestA_0000"`, clears room history,
stops music) → `room_goto_(2)` rmB_Title. Title
(`gml_Script_update_TitleScreen.gml` 47, driven from `g_Step_B1` 13;
`TitleScreen_Create` 251 / `_Draw` 207 / `_Room_End` 74): scroll cadence
`counter`-driven (1 px per 4 frames once `_count >= SCROLL2_DELAY`),
title→story loop resyncs to the title MUSIC track position (:7-16),
star-sky surfaces (`dl_STAR_SKY`, PRESENTATION_UI §1.4); **Pause press →
`room_goto_(4)`** rmB_FileSelect (:1-6). Room indices are raw GM order:
2 = Title, 4 = FileSelect, 5 = NextLife (rooms.json; ENGINE_SPINE §1.1
table). In the port these become SceneDirector states, not scenes-by-index
— keep the index table in the spec doc as the GM cross-reference.

### 3.6 Related screens (spec in Phase 1, build opportunistically)

- **LevelUpMenu** (`LevelUpMenu_Create` 109 / `_Draw` 126 /
  `update_LevelUp` 151 / `usd_LevelUpMenu` 19): opens automatically from
  update_menus when `f.xp >= f.xpNext` (update_menus:13-16) — same freeze
  class as PAUSE. ATK/MAG/LIF pick, SAVE_INVENTORY §2.5 thresholds
  (GLOBALS_CONSTANTS §1.2 table). Schedule with Phase 3 (same modal
  machinery) if the user wants it early; it is gameplay-adjacent (level
  system currently partial in the port).
- **QuitAppMenu** (`QuitAppMenu_Create` 48 / `_Draw` 46 / `_trigger_open` 6
  / `_udp` 10 / `update_QuitAppMenu` 168): Escape-key confirm dialog,
  allowed from title/fileselect/action rooms (:12-17). Low priority;
  desktop-app nicety.
- **Game-over chain** (DeathScreen 7/39/30, GameOverScreen 14/7/6,
  ContinueSaveScreen 96/75/35/96, NextLifeScreen 14/11/10 — per-screen
  Create/Draw/Step files): the death→continue→NextLife loop is
  SceneDirector's GameOver lane — spec only; build with Phase 6.
- **Dialogue window**: GM source `update_Dialogue.gml` 775 +
  `update_Dialogue_1a.gml` 235 + `DialogueWindow_Create/Draw/Game_End`
  143/177/77. The port already has a working minimal box; upgrading it to
  GM frames (tile surfaces `WINDOW_FRAME1/2_SRF`, font sprite 649,
  `_TypeChar` tick, `PI_GUI1`) is an optional Phase-3 sibling slice.

---

## 4. The phases

Common to every phase:

- **Read-first**: the listed GML files (they exist; line counts verified
  2026-07-05) + the docs/gm sections named. Never guess GM behavior — if a
  needed file isn't listed, name it explicitly and read it.
- **Doc gate**: extend `notes/UI_MENUS_PLAN.md` with the phase's design
  (citations per z2-docs-and-writing: `gml_Script_X.gml:lines`, [V]/[P]
  markers) and get user agreement BEFORE code.
- **Commands** (from repo root; the Godot binary is machine-specific — see
  z2-build-and-env):

```powershell
# after adding any class_name file, BEFORE headless runs:
Q:/godot_v4.7/Godot_v4.7-stable_win64_console.exe --headless --path godot --import
# probe (repeat for: services, player, enemy_ai, palace, overworld, load_all
# -- plus ui once probe_ui exists; see the note below):
Q:/godot_v4.7/Godot_v4.7-stable_win64_console.exe --headless --path godot -s tests/probe_ui.gd
# scene soak (headless; prints "QUIT frames=N final_room=... pc=..." at exit):
Q:/godot_v4.7/Godot_v4.7-stable_win64_console.exe --headless --path godot -- --scene=TownA_007 --play --walk=R --frames=1800
```

  **probe_ui does not exist yet** — this campaign creates it in its first
  code phase, with the registration duties in §5.1; until it lands, the
  canonical suite is the six probes (easiest via z2-diagnostics-and-tooling's
  `run_all_probes.ps1`). probe_enemy_ai runs in seconds on a clean machine
  (1.1 s measured 2026-07-05) but has taken >2 min under wedged-process
  contention — budget generously. Kill wedged Godot processes after batches
  (CLAUDE.md; process hygiene details in z2-diagnostics-and-tooling).
- **Gate math**: record the pre-phase baseline by running the full suite
  once and noting each probe's summary line (`PROBE_<NAME>_OK` /
  `PROBE_<NAME>_FAILED (n)`; judge by the summary line — probe_player prints
  its verdict then never self-exits, so kill it rather than waiting on an
  exit code, z2-diagnostics-and-tooling §1.5). As of 2026-07-05
  `tests/probe_player.gd` has 85 static `check(` call sites (canonical
  `^\s*check\(` census, z2-validation-and-qa §3) and the suite is green —
  but always trust the fresh run, not this sentence.
- **Exit**: suite green (old probes at baseline, probe_ui growing), soak
  0 script-errors, user playtest sign-off, docs updated (§1.3 step 5).

### Phase 1 — research + spec doc per screen (startable NOW; no code)

1. Read, in order: `gml_Script_g_Step.gml` (96) + `g_Step_A1.gml` (21) +
   `update_menus.gml` (52) — the gate spine; then per screen the §3 file
   lists (PauseMenu 16 files, HUD 3, FileSelect 17 core, OptionsMenu
   18+2, Title 4, LevelUp 4, game-over chain, `p_Draw_1.gml`).
2. Produce per-screen spec sections in `notes/UI_MENUS_PLAN.md`: state
   machines, exact constants (copy §3's numbers, re-verify each against
   the GML — this skill may have drifted), draw layout tables, sounds,
   palettes, and a "port divergences" list (HP units; no pause button;
   dialogue full-freeze; single-save schema).
3. Resolve the **ENGINE_SPINE §2.5 dialogue/menus freeze imprecision**
   (§3.1 flag): re-read `g_Step.gml:76-93`, write the ruling into the plan
   doc, and hand the doc correction to the main session per
   z2-docs-and-writing (this skill's copy is not the doc of record).
4. Deliverable gate: user agrees to (a) the solution-menu choice (§2), (b)
   the pause input binding, (c) the HP-unit decision path, (d) phase
   ordering. **Expected observation**: a written sign-off in the plan doc.
   If the user rejects the §2(a) shape → STOP, re-plan; do not fall back
   to (b) silently.

### Phase 2 — HUD pixel-exactness (startable NOW)

Read first: `HUD_Create/Step/Draw.gml` (97/124/54), `get_xp_str.gml` (6),
`cont_cnt_hp/mp.gml` (1 each), `get_key_count.gml` (13),
`g_Create:1130-1145` (HUD_YOFF1 branch), GLOBALS_CONSTANTS §1.1 (HUD/art
ids), PRESENTATION_UI §3.1. Port side: `hud.gd`, `palette.gd`,
`sprite_meta.gd` (sprite loading), `game_obj.gd` draw_gm.

Slices (each ≈ one past fidelity-batch item):

1. **Meters**: GM geometry (X_BASE math, head/container/fill order, 8-px
   container stride, `ceil(hp/4)` fill, C_RED3/C_WHT1 via the palette
   tables, PI_GUI1 material) using sprites 643-646 + 525. Decide HP units
   per the Phase-1 ruling.
2. **Texts/icons**: font-sprite text renderer (sprite 649 glyphs — a
   shared `ui/` text helper; the dialogue box can adopt it later), level
   icons 669-671 + digits, XP `get_xp_str` zero-padded 4-char format +
   slash 662, lives 672 `"*N"`, keys 673 dungeon-only/`"*A"` rule,
   next-level icon rule.
3. **Gates**: ChangeRoom-hide equivalent (port: hide during scene swaps),
   `HUD_state` 0/1/2 ladder behind a debug key until Options lands; boss
   bar relocation decision (GM has no HUD boss bar — the GM boss HP bar is
   part of the boss system, ARCHITECTURE §I.8; either keep the port bar as
   a labeled divergence or move it to the Boss-chain step — record in the
   plan doc, don't drop it silently).

Verification: probe_ui HUD checks (§5 list 9-10) + **PIL pixel
measurement** for at least one screenshot the USER takes (no display in
this environment — windowed screenshots hang headless; z2-diagnostics owns
the PIL recipe). Never claim pixel-exactness without a measurement.
Expected: fill width for hp=96 → exactly 24 px; containers 3 → 3 cells;
strip left edge at viewXL+112 under CONT_MAX 9. If the strip is off-center
by exactly half its width → you anchored at VIEW_W not VIEW_W_ (halves;
g_Create scalar table). If meter cells overlap the head → you forgot the
head-to-container +8 (HUD_Step:89-92).

User eyeball list: strip centered at top; MAGIC left of LIFE (MP first —
HUD_Draw:6-27); red HP / white MP fills; icons crisp at integer scale; XP
`0000/0030`-style; lives `*3`; keys only inside palaces; HUD vanishes
during room transitions; no HUD over the title of the debug label.

### Phase 3 — PauseMenu modal + freeze semantics (startable NOW)

Read first: `update_menus.gml` (52), `PauseMenu_update.gml` (175),
`PauseMenu_update_2a.gml` (127), `PauseMenu_update_1a.gml` (59),
`PauseMenu_Create.gml` (931 — constants + `dg_items`/`dg_icons1`
builders), `PauseMenu_udp.gml` (542 — geometry; skim, extract what each
slice needs), the draw files (§3.1 list), `gui_tmr_cursor_v/h.gml` (22
each), `bitNum.gml` (14), `set_go_can_draw_self.gml` (103),
`get_spell_cost.gml` (17). Port side: `main.gd:515-566`
(`_tick_side_scroll` — the dialogue-freeze + consume precedent),
`player.gd` `_select_state` (the FSM the pause gate must NOT bypass),
`game_input.gd`.

Slices:

1. **Pause binding + MenuDirector + freeze**: add the pause bit to
   GameInput (user-agreed key), MenuDirector with NONE/PAUSE, main checks
   `sim_frozen()` exactly like `DialogueBox.is_open` (main.gd:523) — world
   tick skipped, opening press consumed (copy main.gd:536-545's bit-clear
   pattern). Empty window + the 8-phase open/close ladder with the exact
   frame counts (11 open frames via built_count, `_OpenGUI` once at phase
   1). Expected: probe_ui checks 1-4 pass; probe_player stays at baseline
   (the pause path must be unreachable under synthetic probe input unless
   requested). If probe_player drops: your pause poll runs inside
   `player.tick()` — move it to the MenuDirector/main layer; GM polls
   pause in A1, never inside PC_update_1.
2. **SPELL tab**: learned-spell rows (16-px pitch), bit-rotation cursor,
   `spell_ready` = selection, cost display `>> 1`, cursor sounds +
   16/7 repeat. The port's spell system uses `main.SPELLS`/`spell_idx`
   (main.gd:79-80) and `Player.spells_learned` — the tab must become the
   owner of spell selection (replacing the debug cycle-key path; keep the
   debug key as a dev shortcut). Expected: probe_ui 5-8.
3. **ITEM tab**: `dg_items` grid from `godot/data/items.json` bits (the
   port already renders item icons in hud.gd:52-64 — reuse the registry),
   quest-1 x-offsets; lives/keys/kakusu icon row (kakusu count static 0
   until Kakusu lands — DEFERRED "Palace objects").
4. **MAP tab**: window widen animation (11↔21 targets), OW paper map
   (8×8/16×16 modes) + dungeon visited-rooms map. Depends on explored-room
   tracking (`f.dm_explored` equivalent) — if the port has none, the slice
   adds it to the Game service (schema per SAVE_INVENTORY `visited_rooms`)
   and that is a save-touching change → plan-doc note + change control.
5. **Chrome**: window frame surfaces (GM prebuilds `MenuFrame_srf_*` from
   `dl_MenuFrame_TSRC` tiles — port: NinePatch or prerendered textures from
   the same tile art), nav arrows + DUR_ARROW_BLINK 6, area-name footer
   (MapAreaName rules, update:59-71), mob-palette swap while open
   (PauseMenu_update case 3) or a documented simplification.

User eyeball list: press pause in a town — world stops AND enemies/NPCs
vanish (GM hides GOBs; if the port instead dims/keeps them, that is a
divergence the user must accept in the plan doc); window slides open ~11
frames, SPELL tab first, one `_OpenGUI`; A/B (tab keys per agreed binding)
cycle SPELL→ITEM→MAP with the MAP widen animation; Down on SPELL skips
unlearned spells with the cursor sound; close → the same press does not
stab; HUD spell readout matches the tab selection; iframes/stun do not
tick down while paused (freeze table §3.1).

### Phase 4 — OptionsMenu registry (startable NOW, reduced scope)

Read first: `update_OptionsMenu.gml` (147), `OptionsMenu_Create.gml` (668
— registry key shape), `OptionsMenu_Main_update.gml` (262),
`OptionsMenu_option_is_avail.gml` (204), `udp_OptionsMenu.gml` (55),
`OptionsMenu_Draw.gml`/`_Draw_Main.gml` (124/296), page files as scoped;
`load_game_pref.gml` (200) / `save_game_pref.gml` (75) for persistence.

Slices: (1) OptionDef registry + MAIN page shell + open/close (its own
gui_state per §3.1 — frame swallowed, sim frozen) + prefs persistence per
the agreed design; (2) volume rows wired to Godot audio buses + fullscreen
+ window scale; (3) INPUT_CONFIG with the MAIN↔EDITING capture state; (4)
AUDIO_CUSTOM as a 1-set picker (seam for future sets); (5) OTHER page rows
that are real (HUD STATE, GAME FONT, DIALOGUE SPEED once dialogue is
GM-fied). RANDO page: absent (seam). Every GM option NOT implemented gets
a disposition row in the plan doc.

Expected: probes at baseline (options touch no gameplay tables); a prefs
round-trip check in probe_ui (write → reload → equal). User eyeball:
open chord works in-scene only; sliders audibly change volume immediately
(GM applies `audio_group_set_gain(group, vol/10)`, Audio_Create:133-135);
rebind captures the next pad press; ESC/back never quits the app (that is
QuitAppMenu's job, not Options').

### Phase 5 — FileSelect (5a startable after Phase 1; 5b GATED on SceneDirector's lanes)

Read first: the 17 core files (§3.3), `f_init.gml` (182),
`file_save/file_load.gml` (158/289), `init_save_files.gml` (19),
`init_new_save_file.gml` (10), `set_save_props_def.gml` (42),
`init_save_data1.gml` (32), `get/set_saved_value.gml` (25/39),
SAVE_INVENTORY.md §1 in full.

- **5a — schema + screen**: SaveService gains 3 slots × the 28-key schema
  (typed defaults from set_save_props_def; container-piece hex-pair
  strings; `dm_quests` seeds). Existing `user://save.json` users: the plan
  doc states the migration/discard decision (user call). Then the screen:
  MAIN slot list + stats, REGISTER (char table, cursor rules, blank→"-",
  ZELDA→quest_num 2 seam + icon 668), ELIMINATE, fairy cursor 4-frame
  toggle, the CUE cover fades (counter-keyed — reproduce as frame counts).
  Runnable standalone via a debug CLI flag (e.g. `--fileselect`) so the
  user can playtest it before 5b exists — flag registered per
  z2-config-and-flags conventions.
- **5b — slot pick boots a run** (GATE: §1.1 check shows SceneDirector's
  Boot/GameOver lanes exist): reproduce Main_update:22-48's reset-then-`file_load` ordering
  through the services, then hand off to SceneDirector's NextLife lane
  (hp/mp/lives restore per `g_Room_Start:362-415`, re-entry at `reen`).
  Expected: register → play → save in a town house → eliminate → register
  round-trips with probe_ui checks 9-10 green; loading a slot lands at the
  correct exit with restored vitals.

User eyeball (5a): three slots with name/quest/deaths/levels; SELECT-style
cursor cycling skipping empty slots; typing an 8-char name; naming a file
`ZELDA` shows the 2nd-quest icon on the slot but the run plays quest 1
(explained in the plan doc as the recorded seam); eliminate plays its
sound and blanks the slot.

### Phase 6 — Title + boot flow (GATED on SceneDirector's lanes)

Read first: §3.5 sources + `g_Step_B1.gml` (13), `rooms/rooms.json`,
`obj_start_Create.gml` (100). Build as SceneDirector states: Boot (7-frame
flash) → Title (scroll cadence, music-synced loop reset, star sky, Pause →
FileSelect) → FileSelect (Phase 5) → NextLife → game. The `--scene=` /
`--overworld` CLI fast paths and `HOME_SCENE` must keep working (they are
the probe/soak harness — z2-config-and-flags documents them). Expected:
cold boot reaches the title in ~7 frames + fade; Pause enters FileSelect;
a full new-game boots to `_WestA_0000`'s scene (West Hyrule start), and
the temp `HOME_SCENE` shortcut becomes a debug flag rather than the
default. User eyeball: the whole NES-style boot loop, twice (cold start +
after game-over once the GameOver lane exists).

---

## 5. Validation and promotion

### 5.1 New probe: `godot/tests/probe_ui.gd`

Follow the house probe shape (`extends SceneTree`, `func _init()`, a
`check(cond, msg)` fail counter, final `PROBE_UI_OK` /
`PROBE_UI_FAILED (n)` print + `quit(1 if fails > 0 else 0)` — copy the
skeleton from `tests/probe_player.gd:1-16` and its verdict print, but put
the `quit()` at the END of `_init()`: probe_player's own quit (line 645 as
of 2026-07-05) sits after a `return` inside a helper and is **unreachable**
— a known probe defect (z2-diagnostics-and-tooling §1.5), not a pattern to
copy. Call `ServiceBoot.install(get_root())` before touching services, per
`tests/probe_services.gd`). Grow it phase by phase.

**Creating probe_ui is a sanctioned exception with registration duties.**
z2-validation-and-qa §4 step 1 records the standing exception — this
campaign is the only work authorized to add a seventh probe — and the
creation routes through z2-change-control. In the SAME batch that creates
the file, register it in: (1) CLAUDE.md's hard-rule probe list, (2)
z2-change-control's N6 command block, (3) z2-diagnostics-and-tooling's
§1.2/§1.4 tables AND `scripts/run_all_probes.ps1` (the `$VERDICTS` map and
the default `$Probes` set), (4) z2-validation-and-qa's §3 inventory. An
unregistered seventh probe is invisible to every sibling's "full suite" —
UI regressions would sit outside the contract everyone else runs.

The first ~10 checks, each with its GML derivation (cite these in comments):

| # | check | expected literal + derivation |
|---|---|---|
| 1 | pause press opens the menu on SPELL | tab == SPELL(1); `update_menus.gml:17-21` sets gui_state PAUSE, menu_state 1, state_SPELL |
| 2 | open ladder timing | interactive (phase 5) exactly 3 + 11 frames after the press for SPELL/ITEM (phases 1-3 one frame each, phase 4 counts built 0→11); 3 + 21 for MAP; `PauseMenu_update.gml` + ANIM_FRAMES_DEF = 23>>1 (`PauseMenu_Create.gml:23,41`), ANIM_FRAMES_MAP = 11+(34−14)>>1 (`:42` with GUI_WIN_CLMS1 14 `g_Create:1116`, MapPaper_CLMS 32 `Create:28`) |
| 3 | freeze: while open, the sim clock + timer_b/stun equivalents do not advance; the every-frame counter does | `g_Step.gml:25,76-93` (PAUSE ∉ _GUI_CONDITION; counter0 ticks) |
| 4 | the opening press cannot stab: after open→close, `attack_phase == 0` and no swing occurred | GM ordering A1-consume-before-A2 (`g_Step_A1.gml:15-21` + `g_Step.gml:90`); port pattern main.gd:536-545 |
| 5 | tab cycle R: SPELL→ITEM→MAP→SPELL (skip 0), L reverse | `PauseMenu_update_2a.gml:106-111` (`state += sign; &3; += sign*!state`) |
| 6 | previous tab parked in the high nibble on switch | `:112` `state \|= (_STATE & 3) << 4` |
| 7 | spell cursor rotation lands only on learned bits and sets spell_ready: spells = SHIELD\|JUMP\|FAIRY (0b1011), from SHIELD Down→JUMP→FAIRY→wrap PROTECT | `PauseMenu_update_2a.gml:24-48`; `sign_(0) = −1` (Down held = +1) |
| 8 | cursor auto-repeat: hold Down 30f → fires at f0, f16, f23, f30 | `gui_tmr_cursor_v.gml:12-20` (reload 16 on change, then 7) |
| 9 | HUD fill widths: hp 96→24 px, hp 1→1 px, hp 0→no fill; container cells = owned containers at 8-px stride | `HUD_Create.gml:19` AMOUNT_PER_PIXEL 4, `HUD_Step.gml:93-100` `ceil(hp/4)`; adjust to the Phase-1 HP-unit ruling and CITE it |
| 10 | save-slot round-trip (Phase 5a+): register slot 2 name `"LONK    "` → saveCreated 1, quest 1, levels 1/1/1, pieces `"111213212223313233"`, reen `"_WestA_0000"`; blank name registers as `"-"`; name `"ZELDA   "` → quest_num 2 stored; eliminate → name 8 spaces, saveCreated 0 | `set_save_props_def.gml` + SAVE_INVENTORY §1.2-1.3; `FileSelect_Register_update.gml:64-78`; `FileSelect_register_file.gml:25-28`; `FileSelect_Eliminate_update.gml:24-33` |

Every later literal follows the same rule: derived from GML, cited.
Changing an existing probe's expected literal requires a GML derivation —
"the port now outputs X" is never a justification (z2-validation-and-qa
owns the policy).

### 5.2 Soaks

- Keep the standard town soak green: `--scene=TownA_007 --play --walk=R
  --frames=1800` — expect the `QUIT frames=…` line and zero script errors.
- Add a **menu-churn micro-soak inside probe_ui** (headless input
  scripting lives in probes, not the soak flags): 50 random
  open/tab-cycle/close rounds over a built scene, asserting no error and
  world-state invariance (player x/y, enemy count) across each closed
  cycle.
- After Phase 5a: a save/eliminate stress loop (register×3, eliminate×3,
  re-register) asserting the slots file stays schema-valid.

### 5.3 Acceptance checklist (every phase)

- [ ] Plan-doc section agreed by the user BEFORE the first code slice.
- [ ] Full suite green: services, player, enemy_ai, palace, overworld,
      load_all at their recorded baselines; probe_ui green including the
      phase's new checks.
- [ ] (First probe_ui batch only) probe_ui registered everywhere per §5.1:
      CLAUDE.md probe list, z2-change-control N6, z2-diagnostics-and-tooling
      tables + `run_all_probes.ps1`, z2-validation-and-qa §3 inventory.
- [ ] `--headless --import` run after any new class_name; no wedged
      processes left.
- [ ] Soak(s) pass with 0 script errors.
- [ ] Pixel claims backed by a measurement (PIL on a user screenshot), not
      eyes alone.
- [ ] User playtest sign-off recorded (every phase is FELT).
- [ ] ARCHITECTURE.md §III.6 item 7 + notes/PROGRESS.md updated; new gaps
      → DEFERRED.md; doc corrections (e.g. the §3.1 drift flag) filed.

---

## 6. Wrong paths, fenced

- **Do not port GM surface plumbing.** `MAIN_surf`, `MenuFrame_srf_*`,
  `surface_exists` rebuild dances (PRESENTATION_UI §1.4) are GM
  render-target management — noise. Port the LOOK (what the surfaces
  contain) via Godot draw calls/textures, not the surface lifecycle.
- **Do not implement rando or quest-2 menu content.** All 24
  `FileSelect_*Rando*` files, `OptionsMenu_Draw_RandoOptions`/
  `_RandoOptions_update`, and quest-2 branches are OUT OF SCOPE (user
  decision 2026-07-04; ARCHITECTURE §I.14; DEFERRED "Systems"). Keep the
  seams: `quest_num` stored on register ("ZELDA" rule), `_Save_File_
  Settings` opaque key, hidden RANDO rows. Do not schedule work there.
- **Do not float any timer or cadence.** Slide-open 11/21 frames,
  DUR_ARROW_BLINK 6, cursor 16-then-7, fairy blink every 4 frames, cover
  CUE_* counters, 1-char/frame dialogue — all integer frame counts under
  the frozen-sim rules of §3.1. No tweens, no delta scaling (the game is
  60 fps fixed, `room_speed = 60`).
- **Do not bolt menus permanently into main.gd.** §2(b) fence: main.gd
  dissolves at the SceneDirector step; one freeze check + add_childs only.
- **Do not invent art or fonts.** Menu glyphs are font SPRITES: 649
  spr_Font1 (default; `dl_game_font` set 649/655-661), 651 spr_Font2
  (FileSelect), 650 spr_Font_Hyrulian — frames under
  `extracted/sprites/spr_Font*/`; `extracted/fonts/` is empty (verified).
  Cursor = fairy sprites 665/666; icons per §3.2/§3.3 tables. If art
  seems missing, resolve the id via `extracted/meta/sprites_order.txt`
  (z2-gml-reference §4 owns the id-space rules — three spaces) — never draw
  substitutes without a plan-doc note.
- **Do not claim pixel-exactness without a measurement** — PIL over a
  user-taken screenshot, or a probe assert on computed geometry. No
  display exists in the working environment; `--shot` hangs headless.
- **Do not put pause polling inside player.tick()** — GM polls menus in
  A1 before the sim (freeze table §3.1); the FSM ladder in `player.gd
  _select_state` is the PC's world-mode axis, not the GUI axis.
- **Do not re-derive what is already canon** — coordinate/anchor/timer
  rules live in docs/gm/README "Canon"; contradictions get SUPERSEDED
  notes through the docs process, never silent rewrites.

## 7. When NOT to use this skill

- Adding/altering **enemies, bosses, combat, spells-as-gameplay** →
  z2-architecture-contract + z2-gml-reference (this campaign only touches
  the SPELL tab's selection UI, not casting).
- **Player FSM / SceneDirector / Boss chain** migration steps →
  ARCHITECTURE.md §III.6 + z2-architecture-contract (this skill only
  CHECKS their gates).
- **Probe policy, evidence bar, add-a-probe mechanics** →
  z2-validation-and-qa (this skill specifies probe_ui's content; the
  policy lives there).
- **Running/soaking/exporting, data regeneration** → z2-run-and-operate;
  headless/process problems → z2-diagnostics-and-tooling; environment
  setup → z2-build-and-env.
- **How to read GML / id spaces / extracted layout** → z2-gml-reference.
- **A menu bug in already-landed UI** (post-phase) → z2-debugging-playbook
  first (symptom triage), then return here for the spec source.
- **Change classification/gates in general** → z2-change-control (this
  campaign obeys it, never replaces it).
- Writing docs/PROGRESS/DEFERRED entries → z2-docs-and-writing.

## 8. Provenance and maintenance

Compiled 2026-07-05 by direct reads of: ARCHITECTURE.md (§I.10-I.11,
§III.4, §III.6, Part IV), docs/gm/{PRESENTATION_UI, SAVE_INVENTORY,
ENGINE_SPINE, GLOBALS_CONSTANTS, README}.md, GM_PORTING_PLAYBOOK.md §3-4,
DEFERRED.md, the GML files named inline (every cited filename verified to
exist in `extracted/code/` on 2026-07-05), and the port files hud.gd /
dialogue_box.gd / main.gd / game_input.gd / save_game.gd / player.gd /
main.tscn / tests/*.

Volatile facts — re-verify before relying:

- **Migration gate**: `Select-String ARCHITECTURE.md -Pattern
  'SceneDirector|Boss chain|UI/menus'` → do the SceneDirector
  Boot/Title/GameOver lanes exist yet? (§1.1 — the 6-SD mode-FSM slices are
  `[DONE]` but do not open the gate)
- **GML census**: `(Get-ChildItem extracted\code -Filter
  'gml_Script_PauseMenu*.gml').Count` → 16;
  `…FileSelect*.gml` → 41 (24 matching `*ando*` = rando, out of scope);
  `…OptionsMenu*.gml` → 18. NOTE: ARCHITECTURE §I.10's "PauseMenu (13
  scripts), FileSelect (12)" undercounts vs these globs (likely an older,
  narrower census); the numbers here are the verified 2026-07-05 counts —
  if they change, the extraction was re-run: diff before trusting either.
- **Current port UI**: the §0 one-liners.
- **Probe baseline**: run the six probes; expect `PROBE_*_OK`. Static
  sanity: `(Select-String godot\tests\probe_player.gd -Pattern
  '^\s*check\(' -AllMatches).Matches.Count` → 85 call sites on 2026-07-05
  (the canonical census, z2-validation-and-qa §3; a `\bcheck\(`-style count
  also matches the `func check(` definition line and reads one higher).
- **Line counts** (drift signal, not gospel): hud.gd 73 · dialogue_box.gd
  78 (raw `(Get-Content …).Count`). main.gd/player.gd churn nightly —
  measure fresh; the library's absolute figures live only in
  z2-architecture-contract (volatile).
- **Known doc drift carried here**: (a) the ENGINE_SPINE §2.5
  dialogue-freeze imprecision (§3.1 flag — resolve in Phase 1); (b)
  ARCHITECTURE §I.10 "not yet reverse-engineered" for HUD/menus is stale
  relative to §I.11 [V] + the Part IV DOC-CLOSED row (2026-07-05) +
  PRESENTATION_UI §3 — structure IS documented; only pixel-level detail
  remains, which is this campaign's Phase 1.
- Labeled inference (not source-verified): none of the constants above are
  guessed, but two items are explicitly deferred derivations — the
  HUD_YOFF1 active branch (§3.2) and the GM boss-HP-bar ownership (§4
  Phase 2 slice 3). Treat anything else that contradicts a fresh GML read
  as this skill's bug: fix the skill, cite the read.

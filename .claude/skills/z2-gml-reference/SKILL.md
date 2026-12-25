---
name: z2-gml-reference
description: Use when reading decompiled GML, tracing GameMaker 1.4 behavior, resolving sprite/object/script ids, interpreting GM constants/speeds/timers (4.4 fixed point, counter1, timer_b), or navigating extracted/ and docs/gm/ in the z2-gm-port repo. Covers GM runtime semantics as this game uses them, the GML reading traps, the three id spaces, the g/f/p global split, lifecycle script bindings, working grep commands, and the docs/gm index + canon.
---

# z2-gml-reference — the domain pack for reading this game's decompiled GML

You are working in `Q:\claude_code\z2-gm-port`: a GameMaker Studio 1.4 fan-game
(ZALiA, a Zelda II remake) whose compiled `game/data.win` was decompiled with
UndertaleModTool (UTMT) into `extracted/`, and which is being ported
behavior-exactly to Godot 4.7 (`godot/`). **The decompiled GML in
`extracted/code/` is the ground truth for all gameplay questions.** The repo's
hard rule (CLAUDE.md): *never guess at GM behavior — read the script in
`extracted/code/`, or say which file is needed.*

This skill teaches you to read that source correctly: what GameMaker 1.4 is,
how THIS game abuses it, the language traps that produced real bugs, the id
spaces that mis-bound enemies for weeks, and how to navigate `extracted/` and
the `docs/gm/` reference. All examples below were re-verified against the repo
on 2026-07-05; cited `file:line` numbers are from the current extraction.

---

## 1. GameMaker 1.4 in five minutes (for someone who has never seen it)

- **Objects** = classes with fixed *event* slots (Create, Step, Draw, Room
  Start, Destroy, Game End…). Single inheritance via a parent; children
  inherit parent events. Instances carry free-form **instance variables** — no
  declarations, any assignment creates the field.
- **Scripts** = standalone global functions. Arguments arrive as `argument0`,
  `argument1`, or variadically as `argument[N]` with `argument_count`. `var`
  declares a local; every other name resolves on the calling instance.
  `with (inst) { … }` re-scopes the block to run *inside* another instance.
- **Data structures**: `ds_map` (string→value dict), `ds_list` (array),
  `ds_grid` (2-D array), all heap-allocated and accessed only through calls
  (`ds_map_find_value`, `ds_list_set`, `ds_grid_get`…). `is_undefined(x)` is
  the missing-key test. **`-4` is the null-instance sentinel** (`noone`):
  pools are pre-filled with −4 and `GameObject_create` returns −4 on failure.
- **Rooms** = GM's scene assets, switched with `room_goto_(index)` by raw
  resource index.
- All numbers are doubles at runtime, but this game does **byte math on
  purpose** (§5).

### This game's twist: a data-driven engine wearing GameMaker

Do not expect behavior to live in object events. Verified structure:

- **One manager object `g` ticks the entire game from a single Begin Step.**
  `gml_Object_g_Step_1.gml` is literally one line: `g_Step();`. The player
  object `Lonk` (object 21) has **zero** event stubs (`meta/objects.json`
  Events: `[]`); no enemy or projectile owns a Step event. Every gameplay
  update is a function call inside `g`'s frame, in a deterministic order
  (docs/gm/ENGINE_SPINE.md §2 has the full call table).
- **Only 11 physical GM rooms exist** (menu screens + 2 action-room templates
  + 1 overworld shell — `extracted/rooms/rooms.json`). The **636 playable
  scenes are data**: `rm_data_init_*` scripts (16 files covering 14 areas —
  MazIs is split across `_A`/`_A_1`/`_A_2`) declare tiles, exits
  (`data_exit`), spawns (`data_spawn`) and per-scene props; `g_Room_Start`
  re-sizes an action-room shell and loads the scene named by the save field
  `f.reen` on every entry.
- **Behavior flows from boot-time registries interpreted by framework
  scripts.** `g_Create` (~2,100 lines) builds `g`'s registries;
  `GameObjectData_Create` (~1,540 lines) declares every object's properties
  and script bindings; framework scripts (`GameObject_create`,
  `update_GameObjectMgr`, `GOB_update_2`, `g_Room_Start…`) interpret them.
  Per-object AI scripts are thin: `gml_Script_Octorok_update.gml` is 59 lines,
  and `gml_Script_Octorok_udp.gml` is two lines delegating to `GOB_udp_1(8)`.
- Actors live in one hierarchy — **GOB** ("big": PC, enemies, NPCs) and
  **GOC** ("small": projectiles) — updated through fixed 32-slot pools on
  `go_mgr`. Full pool ⇒ spawn silently fails (returns −4). Death is a state
  flag first (`state = 0`); the instance is destroyed up to 4 frames later.

**Consequence for reading: data first, code second.** Before any AI script,
read (a) the object's rows in `gml_Script_GameObjectData_Create.gml`,
(b) the scene's `gml_Script_rm_data_init_<Area>.gml` rows, (c) the
`init_*_data` grid builders it draws from. An enemy update is usually
30–60 lines interpreting 15 table values.

---

## 2. Censuses — what exists (all re-verified 2026-07-05)

| What | Count | Where |
|---|---|---|
| GML files in `extracted/code/` | 2,066 = 1,901 `gml_Script_*` + 165 `gml_Object_*` event stubs | `ls` census |
| Objects | 313 (23 persistent) | `extracted/meta/objects.json` |
| Sprites | 727 | `extracted/meta/sprites.json` / `sprites_order.txt` |
| Physical GM rooms | 11 | `extracted/rooms/rooms.json` |
| Data-driven scenes | 636 (16 `rm_data_init_*` files / 14 areas — MazIs spans 3 files) | `godot/data/scene_view.json` (636 keys) |
| PC sub-scripts | 41 `gml_Script_PC_*` files | `ls` census |

These match the census table in `docs/gm/README.md`. Re-check commands are in
§10 (Provenance).

---

## 3. Navigating `extracted/`

### 3.1 File naming

| Pattern | Meaning |
|---|---|
| `gml_Script_<name>.gml` | one script function |
| `gml_Object_<Obj>_Create_0.gml` | Create event stub |
| `gml_Object_<Obj>_Step_0/_1/_2.gml` | Step / **Begin Step** / End Step |
| `gml_Object_<Obj>_Draw_0.gml` | Draw (`Draw_64+` = GUI-draw variants) |
| `gml_Object_<Obj>_Other_3/_4/_5.gml` | Game End / **Room Start** / Room End |
| `gml_Object_<Obj>_Destroy_0.gml` | Destroy |

Event stubs are one-liners calling a script (`g_Step();`) — the real code is
always in `gml_Script_*` files.

Other directories: `extracted/sprites|sounds|rooms|masks|fonts|tilesets/`
(assets), `extracted/meta/` (the id-space indexes, §4). Treat all of
`extracted/` as **read-only regenerable decompiler output** — never hand-edit
it; re-extraction is z2-run-and-operate's job.

### 3.2 The lifecycle bundle — read the six scripts TOGETHER

Every framework object binds up to eight scripts via `data_go_scr` (keys in
`g.dm_go_scr`, from `gml_Script_data_go_scr.gml`): `_ini1` **init1** (family
init), `_ini2` **init2** (per-object), `_updt` **update** (AI/physics),
`_udp` **udp** ("update draw params" — pose/sprite selection), `_draw_`
**draw** (custom layered draws), `_iend` **end**, plus rarer `_dstr`
(destroy) and `_rmen_` (room-end). The six core ones are one machine — never
read `update` alone:

- **init2 overrides the data tables.** `gml_Script_Octorok_init2.gml` picks
  sprite pairs by `ver`, sets gravity/abilities/projectile ids, and in East A
  bumps the HP row (`HP_IDX = 8`) and XP row over the values `data_go_prop2`
  installed.
- **`GameObject_create` applies its palette argument AFTER init2**
  (`gml_Script_GameObject_create.gml`: `script_execute(scr_init2)` runs, then
  `GO_init_palidx(_PALETTE_IDX)`). Override order matters — spawner-fed Bagos
  are red, placed ones blue.
- `GameObject_create(_XL, _YT, obj, ver[, dk_spawn[, palette_idx[,
  dialogue_dk]]])` names its position args **_XL/_YT — spawn coordinates are
  the instance TOP-LEFT** (canon #2, §8): it stashes `spawn_xl/spawn_yt`,
  applies the placement sprite, then `set_xy(id, spawn_xl + sprite_xoff, …)`
  — the origin round-trips and cancels.
- Version suffix: registry keys append `hex_str(ver)` to the **asset name** —
  object asset `Octorok01` at version 1 keys as `"Octorok0101"`. Yes, double
  suffix; see §4.3.

### 3.3 Search cookbook (tested; run from the repo root)

Prefer your Grep tool (`pattern` + `path: extracted/code`). Shell equivalents
(Bash tool / Git Bash):

```bash
# All scripts for one family (lifecycle bundle):
ls extracted/code | grep -i "octorok"

# Who calls / uses a symbol, with line numbers:
grep -rn "GOC1_create(" extracted/code | head -20

# Where an object's data rows are declared (FullName or asset name):
grep -n "\"Grunt\"\|MoblB" extracted/code/gml_Script_GameObjectData_Create.gml

# All spawn rows in one area's scene data:
grep -n "data_spawn(" extracted/code/gml_Script_rm_data_init_West_A.gml | head

# Which script id N resolves to (works in bash AND PowerShell):
python -c 'import json;i=json.load(open("extracted/meta/scripts_index.json"));print(i[691]["Name"])'

# Reverse — a script name to its numeric id:
python -c 'import json;i=json.load(open("extracted/meta/scripts_index.json"));print([k for k,v in enumerate(i) if v["Name"]=="Octorok_update"])'

# Sprite / object id -> name (tab-separated "id<TAB>name"):
awk -F'\t' '$1==234' extracted/meta/sprites_order.txt
awk -F'\t' '$1==83'  extracted/meta/objects_order.txt
```

PowerShell one-off: `Select-String -Path extracted\meta\sprites_order.txt -Pattern "^234`t"`.

---

## 4. THE THREE ID SPACES (mis-binding these caused weeks-long bugs)

Decompiled GML refers to scripts, sprites, and objects by **bare integers**.
Each integer lives in a different index space with its own lookup file in
`extracted/meta/`. Resolve them mechanically, every time.

### 4.1 Script ids → `extracted/meta/scripts_index.json`

A JSON **array** of 1,901 `{Name, Code}` entries; **array position = script
id**. Worked example (`gml_Script_GameObjectData_Create.gml:1249-1250`):

```gml
o_name = data_go_prop1(83, "Octorok", 234);
data_go_scr(o_name, 359, 690, 691, 692, 0);
```

→ index 359 = `GameObjectB_init` (shared family init1), 690 =
`Octorok_init2`, 691 = `Octorok_update`, 692 = `Octorok_udp`, 0 = no binding.

### 4.2 Sprite ids → `extracted/meta/sprites_order.txt` (RESOURCE ORDER)

Numeric sprite ids are **resource-order indices**, nothing else. The
tab-separated dump `sprites_order.txt` (727 lines, `id<TAB>name`) is the only
valid map: 234 = `spr_Octorok_Idle`, 531 = `spr_Placement_16x16`. **An
alphabetized sprite listing destroys the mapping** — this exact mistake made
the Bago spawner emit Bots for weeks. Never resolve a sprite id by sorting,
guessing, or name similarity.

### 4.3 Object ids → `extracted/meta/objects_order.txt` — and NEVER from name prefixes

313 lines, `id<TAB>assetName`: 21 = `Lonk` (the PC), 69 = `MoblB`,
83 = `Octorok01`, 120 = `SpBaA`, 150 = `Zelda`, 219 = `TorchA`.

Three name layers exist per object — keep them apart:

| Layer | Example | Where |
|---|---|---|
| GM **asset name** | `Octorok01`, `SpBaA`, `MoblB` | `objects_order.txt`, `objects.json`, script-binding keys |
| Registry **FullName** | `"Octorok"`, `"BagoSpawner"`, `"Grunt"` | `data_go_prop1(id, FullName, placement_spr)` rows |
| **Script-name prefix** | `Octorok_update`, `Spawner_Bago_update` | `extracted/code/` filenames |

Verified traps: `SpBaA` is the **Bago** spawner
(`GameObjectData_Create:768` — `data_go_prop1(120, "BagoSpawner", 531)`,
scripts 760-762 = `Spawner_Bago_init1/init2/update`); `MoblB` is **"Grunt"**
(`:1234` — `data_go_prop1(69, "Grunt", 178)`). There is no object named
`Octorok` in `objects.json` — the asset is `Octorok01`, so name-guessing
lookups silently miss. **Look up by id; corroborate via the `data_go_prop1`
row and the bound scripts, not the prefix.**

---

## 5. GML reading traps (each produced a real bug here)

| # | Trap | Rule | Verified worked example |
|---|---|---|---|
| 1 | **Truthiness is `> 0.5`** | −1 is FALSY. On a ±1 variable, `if (v)` is a *facing-right test* while arithmetic in the same expression uses the numeric −1. Truthiness branches on ±1 vars are never dead code. | `gml_Script_qual_SwordHB_xoff_bug.gml:1` — `return x_scale_prev && (x_prev & 255) < 24;` gates an exploit to facing-right only |
| 2 | **`isVal(x, a, b, …)`** | Equality-with-ANY argument — **never a range** (`gml_Script_isVal.gml` is a `==` loop). | `gml_Script_Ache_update.gml:24` — `!isVal(_page_IDX, 0, _page_COUNT - 1)` looks like a bounds check but means "neither the first nor the last page" |
| 3 | **`sign_(0)` returns −1** | Custom helper: `argument0 > 0 ? 1 : −1`. Zero counts as negative. | `gml_Script_sign_.gml` (whole file) |
| 4 | **`dir8b(b)` returns 1 or 2** | Protocol codes (true→1, false→2), NOT ±1 directions. | `gml_Script_dir8b.gml` (whole file) |
| 5 | **Speeds are signed bytes, 4.4 fixed point** | px/frame = byte/16, bit 7 = sign (see conversion table below). Any weird large hspd/vspd constant is a NEGATIVE speed. | `gml_Script_Octorok_update.gml:13` — `vspd = 224;` = −2 px/f hop |
| 6 | **`& 255` wraps everywhere** | All byte math wraps; sign extension is explicit (`if (hspd & 128) _HSPD \|= 240;`). | `gml_Script_updateX.gml` — `hspd = (hspd + hspd_grav) & 255;`; `GameObject_create` — `hspd = (8 * facing_dir) & 255` → 248 (= −0.5 px/f) when facing −1 |
| 7 | **`x_prev`-style vars are previous-frame** | Snapshots taken at the top of the frame, read later the same/next frame. | `gml_Script_PC_update_1.gml:1-3` — `x_prev = x; y_prev = y; x_scale_prev = xScale;` |
| 8 | **`& 255` on a COORDINATE = screen-band check** | Position within a repeating 256-px band — not a typo, not a wrap bug. | `qual_SwordHB_xoff_bug.gml:1` — `(x_prev & 255) < 24` |
| 9 | **ds_list builders use boundary snaps** | `_a = (_a & 240) + 15;` jumps the cursor to the end of the current 16-slot row so the next `++_a` starts a fresh row. Miss one and an entire 256-entry LUT shifts (this once corrupted every palette in the game). | `gml_Script_p_init.gml:284,299,314` between runs of `ds_list_set(dl_COLOR, ++_a, …)` |
| 10 | **`_a++` appears as a standalone argument** | Builders rely on pre/post-increment inside call args; evaluate them in order, mechanically. (A naive tokenizer splitting on `+` once dropped 160 door exits.) | `gml_Script_rm_data_init_Town_B.gml:148` — `data_exit(_a++, etB0, 0, clm5, row3, …)` |

### 5.1 Speed number sense — 4.4 signed bytes

Conversion: byte < 128 → `byte/16` px/frame; byte ≥ 128 → `(byte−256)/16`.

| byte | px/frame | seen as |
|---|---|---|
| 16 | 1.0 | `HSPD_ENTRY` |
| 19 | 1.1875 | `HSPD_JUMP_HIGH` (run-jump threshold) |
| 24 | 1.5 | `HSPD_MAX1` walk speed |
| 40 | 2.5 | `HSPD_MAX1_DASH` |
| 112 | 7.0 | `vspd_MAX` global clamp |
| 193 | −63/16 ≈ −3.94 | arithmetic example of the rule |
| 224 | −2.0 | Octorok hop (`Octorok_update:13`) |
| 240 | −1.0 | e.g. `Deeler_update:50` |
| 248 | −0.5 | `(8 * −1) & 255` default drift |

**Which stepper?** `updateX`/`updateY` treat the byte as 4.4 (above). The
second mover **`updateY2`** (PC vertical, Megmat family) treats vspd as
**whole px/frame** with a fractional gravity accumulator — so the PC's
`VSPD_JUMP1 = 252` means −4 *whole* px/f, not −0.25. Check which stepper the
object calls before converting (docs/gm/GLOBALS_CONSTANTS.md §3.4,
GM_ARCHITECTURE.md §4).

### 5.2 Timer number sense — counter1, counter0, timer_b

- **`g.counter1`** = THE global cadence counter, `(counter1 + 1) & 255` per
  gameplay frame (`gml_Script_update_game_timers.gml:54`). **Reset to 0 on
  every room entry** (`g_Room_Start.gml:1014`) and at title. It only ticks
  when the gameplay-timer gate runs, so counter1-keyed behavior freezes in
  menus while **`counter0`** (every unpaused frame, `g_Step:25`) keeps
  running. Cadence idiom: `!(counter & 127)` = every 128th frame;
  `!(g.counter1 & 3)` = every 4th.
- **`timer_b`** = the 21-frame slow clock: counts down from
  `timer_b_DURATION1 = 20` (`g_Create.gml:234`), reloading on expiry. **Some
  durations count in timer_b UNITS, not frames**: on each reload
  `pc.iframes_timer--` (`update_game_timers.gml:1-12`) — PC iframes = 4 units
  ≈ 84 frames. Misreading units as frames caused a chain-stun-lock bug.

---

## 6. The global split: `g` / `f` / `p`

State lives on **persistent manager instances**, referenced by object name:

| Object | Role | Contents (headline) |
|---|---|---|
| `g` | **Runtime game state** — rebuilt every boot, never saved | 28 ds_maps · 37 ds_lists · 27 ds_grids · 91 ALL_CAPS pseudo-constants (`gml_Script_g_Create.gml`, ~2,100 lines): spawn/room/object registries (`dm_spawn`, `dm_rm`, `dm_go_prop`, `dm_go_scr`), collision grids (`dg_solid`, `dg_RmTile_*`), combat tables (`dg_BODY_HB`, `dg_CS_OFF`…), the GOB/GOC pools, **`counter0`/`counter1`/`timer_b`** (§5.2), `gui_state`, `mod_*` flags |
| `f` | **The save file** | items/spells/skills bitfields, `level_atk/mag/lif`, hp/mp, `dm_quests`, jars/keys/PBags maps, `reen` (the scene+exit re-entry key — how 2 room shells host 636 scenes), `quest_num` (`gml_Script_f_init.gml`) |
| `p` | **Presentation constants** (NOT the player) | 235 ALL_CAPS color/palette constants, `dm_pi` palette registry, palette grids (`gml_Script_p_init.gml`) |

Plus `Input` and `Audio` manager instances; handles `global.pc` (the Lonk
instance — this is "the player", not `p`) and `g.go_mgr`.

**Macros did not survive compilation** — GM 1.4 inlined them. What you see
instead: ALL_CAPS instance fields assigned once in `*_Create`/`*_init`
scripts (read them as constants), bare magic numbers at use sites (resolve
ids per §4), and hand-rolled enums via bit-progression builders
(`_a = 1; NAME = _a; _a = _a << 1; …`). Full catalogs:
docs/gm/GLOBALS_CONSTANTS.md.

---

## 7. Frame anatomy in one paragraph (where to look when tracing a tick)

`g_Step` (`gml_Script_g_Step.gml`, 96 lines) runs once per frame from `g`'s
Begin Step: input → pause gate → menu gates → room-transition gate →
room-type dispatch (`"A"` action / `"B"` menu / `"C"` overworld) → game
timers → `g_Step_A2()` (the gameplay simulation, action rooms only).
`g_Step_A2` calls, in exact order: spell pipeline → platforms → **the player
brain `PC_update_1()`** → camera → PC hitboxes → **`update_GameObjectMgr()`**
(the enemy/projectile pump: GOB2 list backwards, then 32 slots interleaved
gob1[i], goc1[i], then proximity spawning, then cleanup every 4th frame) →
NIAO/projectile passes → `PC_update_2()`. Do not re-derive this — the
verified call tables live in **docs/gm/ENGINE_SPINE.md §2** (frame flow) and
§1 (boot order: `obj_start` creates `Input → g → p → Audio → … → f → … →
GameObjectData → GameObjectMgr → PC_create(21,0,0)` in strict order).
Spawning terms you will meet there: **PRIO** = room-entry spawns, **PRXM** =
proximity-streamed spawns; **SCS** = the sword-vs-world point scan
(GM_ARCHITECTURE §5).

---

## 8. The docs/gm map — deep reference vs. this skill

`docs/gm/` is the deep, citation-backed reference for the GM source; **this
skill is the operating manual for using it and the raw GML**. The 18 areas
(from `docs/gm/README.md`):

| # | Area | Location |
|---|------|----------|
| 1 | Gameplay systems | docs/gm/README digest + ARCHITECTURE.md Part I §I.1–I.13 |
| 2 | Object hierarchy | docs/gm/OBJECTS_SCRIPTS.md §1 |
| 3 | Rooms | docs/gm/ROOMS_DATA.md §1 |
| 4 | Object interactions | docs/gm/INTERACTIONS.md |
| 5 | Global variables | docs/gm/GLOBALS_CONSTANTS.md §1 |
| 6 | Scripts | docs/gm/OBJECTS_SCRIPTS.md §2 |
| 7 | Macros | docs/gm/GLOBALS_CONSTANTS.md §2 |
| 8 | Constants | docs/gm/GLOBALS_CONSTANTS.md §3 |
| 9 | Save system | docs/gm/SAVE_INVENTORY.md §1 |
| 10 | Audio | docs/gm/PRESENTATION_UI.md §2 |
| 11 | Rendering | docs/gm/PRESENTATION_UI.md §1 |
| 12 | Collision system | GM_ARCHITECTURE.md §2–7 (repo root; canonical) |
| 13 | UI | docs/gm/PRESENTATION_UI.md §3 |
| 14 | Inventory | docs/gm/SAVE_INVENTORY.md §2 |
| 15 | AI | docs/gm/PLAYER_AI.md §2 |
| 16 | Event flow | docs/gm/ENGINE_SPINE.md §2 |
| 17 | Initialization order | docs/gm/ENGINE_SPINE.md §1 |
| 18 | Data formats | docs/gm/ROOMS_DATA.md §2 |

Player FSM source material (migration step 6) = docs/gm/PLAYER_AI.md §1.

**Reading order for a new session** (per docs/gm/README): ENGINE_SPINE (how
anything runs at all) → GLOBALS_CONSTANTS (the vocabulary) → whichever system
doc the task touches → INTERACTIONS.md **last** (it assumes the rest).

**Conventions you must follow when citing or extending these docs:**

- Every claim cites its source: `(gml_Script_name.gml:lines)` or
  `(meta/objects.json)` — filenames keep their `gml_Script_`/`gml_Object_`
  prefixes so they grep directly against `extracted/code/`.
- Verification markers: `[V]` = read from the decompiled source; `[P]` =
  additionally pinned by a port probe (`godot/tests/…` named); `[?]` =
  inferred, not yet source-verified — **not allowed in core sections**, only
  in explicitly-labeled backlog notes.
- docs/gm/README also holds the **discrepancy ledger** — resolved readings
  (script-count 1,901 vs 2,066, "8.8 fixed point" rejected, CrHoA =
  CrystalHolder, …). Do not re-litigate entries there.

**The canon** (quoted from docs/gm/README.md — port-established; overrides
any note that contradicts it):

1. Speeds are **signed bytes in 4.4 fixed point** (value/16 px per frame),
   wrapped `& 255` (`core/fixed_math.gd` is the port kernel).
2. **Data-spawn (x, y) are the instance TOP-LEFT** — `GameObject_create`
   stashes the args and the placement-sprite origin round-trips through
   `set_xy`, cancelling exactly (GM_ARCHITECTURE §1).
3. The PC sword boxes anchor at the **PC centre**; sword-vs-world is the
   **SCS point scan** (GM_ARCHITECTURE §5).
4. `timer_b` ticks in **21-frame slow units** (iframes etc. count in units).
5. Bosses have **no gravity** (`Boss_update_2` never calls updateY).

If a source read genuinely contradicts canon, the finding gets a
**SUPERSEDED note** (the GM_ARCHITECTURE §1 pattern — the old ruling stays in
the doc, marked superseded, with the disproof) — **never a silent
overwrite**, and never a silent "fix" of the canon either. Escalate through
z2-change-control before touching canon.

---

## 9. When NOT to use this skill

- **Proof and derivation techniques** (grid mini-interpreter recipe, PIL
  pixel measurement, anchor round-trip proofs, probe-literal derivations) →
  **z2-analysis-toolkit**.
- **Port-side (Godot) architecture** — services/Svc, components, FSMs,
  z-ladder, migration state → **z2-architecture-contract** (and
  ARCHITECTURE.md Part III).
- **Live-bug triage** (symptom → experiment) → **z2-debugging-playbook**;
  settled incident history → **z2-failure-archaeology**.
- **Running probes / headless Godot, interpreting probe output** →
  **z2-diagnostics-and-tooling**; evidence bar and pass/fail policy →
  **z2-validation-and-qa**.
- **Re-running extraction** (UTMT, extract_*.py pipeline) →
  **z2-run-and-operate**; tool paths/binaries → **z2-build-and-env**.
- **What kind of change is permitted and its gates** → **z2-change-control**.
- **Writing docs of record** (citation house style, ledgers, templates) →
  **z2-docs-and-writing**.

---

## 10. Provenance and maintenance

Authored 2026-07-05. Every command, count, and `file:line` above was
re-verified against the repo that day. Cited line numbers are stable unless
`extracted/` is regenerated from `game/data.win` (re-extraction protocol:
z2-run-and-operate) — after any re-extraction, spot-check the cited lines.

One-line re-verification commands (Bash tool, from the repo root):

```bash
ls extracted/code | wc -l                              # expect 2066
ls extracted/code | grep -c '^gml_Script_'             # expect 1901
ls extracted/code | grep -c '^gml_Object_'             # expect 165
ls extracted/code | grep -c 'rm_data_init_'            # expect 16
wc -l extracted/meta/sprites_order.txt                 # expect 727
wc -l extracted/meta/objects_order.txt                 # expect 313
python -c 'import json;print(len(json.load(open("extracted/meta/objects.json"))))'      # 313
python -c 'import json;print(len(json.load(open("extracted/rooms/rooms.json"))))'       # 11
python -c 'import json;print(len(json.load(open("godot/data/scene_view.json"))))'       # 636
grep -n "timer_b_DURATION1 = " extracted/code/gml_Script_g_Create.gml   # 234: = 20
```

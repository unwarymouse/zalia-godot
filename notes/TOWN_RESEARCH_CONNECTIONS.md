# TOWN RESEARCH — ROOM-TO-ROOM CONNECTIONS (doors / house enter→exit return)

Research domain: **town room-to-room connections** — how a doorway/edge sends
Link to another room, and specifically the HOUSE ENTER→EXIT RETURN mechanism.
Static analysis only (no Godot run). Every claim is cited to
`extracted/code/gml_*.gml:line` (`[V]`), the port
(`godot/…:line`), or the extractor (`scripts/extract_spawns.py:line`).
Markers: `[V]` = read from decompiled GML · `[P]` = also probe-pinned ·
`[?]` = inferred (backlog only).

Author date: 2026-07-06. Line numbers are from the current extraction.

---

## 0. HEADLINE RESULT (read this first)

The user's reproduced bug (t6 chain `TownA_030 → 089 → 004 → 085`) has a
**single root cause, and it is NOT a missing runtime mechanism**:

- **The port's routing model is FAITHFUL to GM.** GM town houses do **not**
  remember the entry room at runtime — they return Link via the **static
  authored `goto` exit name** (`f.reen = exit_leave.goToExitName`,
  `gml_Script_update_change_room_1a.gml:22` `[V]`). The port does exactly the
  same thing (`main.gd:_travel` → `_dest_room`/`_exit_landing`). The primary
  hypothesis in the brief ("GM remembers the entry room in a ds_map, port uses
  a static goto instead") is **DISPROVEN**: GM's return is static too.
- **The bug is an EXTRACTOR MIS-MAP** (`scripts/extract_spawns.py`), a
  **stale-symbol leak**. Town interior rooms that get their return `goto` from
  a runtime `ds_map` lookup —
  `_exit1 = val(ds_map_find_value(g.dm_rm, town+"_Backside_ExitA"), DEFAULT)` —
  cannot be evaluated by the extractor's `ev_str`, so the assignment silently
  fails and the previous room's `_exit1` / `_exit2` value **leaks forward**
  into the interior's exit goto. For the heart house `TownA_089`, both exits
  inherit stale values from the earlier Saria house `TownA_085`:
  - `TownA_089` LEFT (ex32) extracted goto = **`_TownA_600`** (stale) —
    should be **`_TownA_0A02`** (the `TownA_030` street door 2). → sends Link
    to `TownA_004` instead of back to the street. **This is the bug.**
  - `TownA_089` RIGHT (ex16) extracted goto = **`_WestA_4A10`** (stale) —
    should be **`_TownA_6F20`** (089's own left exit / paired backside).
- **The correct authored answer is available WITHOUT modelling the runtime
  ds_map**: the `val(..., DEFAULT)` fallback literal that the extractor throws
  away IS the authored value (the game author wrote the default to equal the
  runtime result). Proven for the Mido/089 chain in §1.5 and §3.
- **The existing port-side mitigation `main.gd:_backlink_exits()` is defeated**
  by this leak: it only fills exits whose goto is `null`, but the stale leak
  makes the goto non-null-and-wrong, so the backlink never fires for 089
  (`main.gd:1148-1169`, guard `if g == null` at :1158/:1166).

Root-cause classification: **EXTRACTOR MIS-MAP** (stale-symbol leak on
`val(ds_map_find_value(...))` assignment forms). NOT missing-return-room; NOT
a wrong port runtime. A secondary, latent issue exists (`_backlink_exits` is a
heuristic that can mis-fill genuinely-null gotos) — see §5.

---

## 1. GM BEHAVIOR SPEC — the Exit / door / house / return system

### 1.1 What an Exit instance is (`gml_Script_Exit_construct.gml` `[V]`)

Exits are not authored as instances; they are authored as **data rows** in
`gml_Script_data_exit.gml`, materialized into `g.dm_rm` (a `ds_map`), then
instantiated into `Exit` objects (obj 294) at room start by
`Exit_construct(exitName)`. `Exit_construct` (`gml_Script_Exit_construct.gml`)
reads every field back out of `g.dm_rm` keyed by `exitName`:

| Field | Source | Meaning |
|---|---|---|
| `exitName` | argument0 | e.g. `_TownA_6F20` — `_Area_<roomhex2><exitnum2>` |
| `exitNum` | `str_hex(last 2 chars)` (:4) | the exit-number byte (see §1.2) |
| `exit_type` | `..._Type` (:5) | STANDARD/DOOR/ELEVATOR/PIPE (§1.2) |
| `goToExitName` | `..._goto_reen` (:6), then `f.dm_rando` override (:7) | **the destination exit name** — the return target |
| `goToRoom` | `get_exit_rm_name(goToExitName)` (:8) | dest room = first 9 chars of the exit name |
| `open` | `..._Open` (:43), rando override (:44), + quest opens (:46-62) | door open/closed gate (teammate 3 owns NPC toggles) |
| `doorway_spr` | `..._Door_ID` switch (:76-84) | the drawn doorway sprite |
| region `xl/yt/ww/hh` | `..._Exit_x/_Exit_y/_Width/_Height` (:10-24) | trigger rectangle (tile units `<<3`) |
| `side` | `(exitNum >> 4) & 15` (:26) | direction nibble (§1.2) |

`get_exit_rm_name` (`gml_Script_get_exit_rm_name.gml:1` `[V]`):
`string_copy(name, 1, string_length("_WestA_") + 2)` = first **9** chars =
`_Area_<roomhex2>`. So the destination ROOM is embedded in the goto exit name;
the last 2 chars name WHICH exit of that room to spawn at.

`.open` (line 43-73): teammate-3 territory for the NPC-controlled Bulblin
doors (:68). For routing purposes note only that a **closed** exit is not
traversable; the routing itself is unaffected by `open`.

### 1.2 Exit-number byte = direction nibble + index (`gml_Script_RoomData_Create.gml:333-409` `[V]`, `gml_Script_g_Create.gml:1187-1203` `[V]`)

The exit-number byte's **high nibble is the direction**; its low bits index
multiple exits of the same direction:

```
EXIT_DIR_MID   = 0    (g_Create:1187)   EXM0=0  EXM1=1  EXM2=2 …  (doors / interior anchors)
EXIT_DIR_RIGHT = 16   (:1188)           EXR0=16 EXR1=17 …          (right edge)
EXIT_DIR_LEFT  = 32   (:1189)           EXL0=32 EXL1=33 …          (left edge)
EXIT_DIR_DOWN  = 64   (:1190)           EXD0=64 …                  (bottom / fall-out)
EXIT_DIR_UP    = 128  (:1191)           EXU0=128 …                 (top)
```

Exit TYPE (`data_exit` arg1, `RoomData_Create` etA0/etB0/…):
```
EXIT_TYPE_DOOR     = 16   (g_Create:1199)   etB0  (press UP in region)
EXIT_TYPE_ELEVATOR = 32   (:1200)           etC0
EXIT_BIT_VERT1     = 4    (:1202)
EXIT_BIT_WARP1     = 8    (:1203)
```
`etA0` = 0 = STANDARD edge (walk off). The extractor maps
`etA0→0, etB0→16, etC0→32, etD0→64` (`extract_spawns.py:480`). Note **type 16
(door) and the MID direction (0) are different axes**: a MID-direction exit
(num nibble 0) with type etA0 is an interior anchor; with type etB0 it's a
door. The port keys DOOR handling off `etype==16` (`main.gd:1204`).

### 1.3 How a `data_exit` row becomes routing data (`gml_Script_data_exit.gml` `[V]`)

`data_exit(num, type, open, exit_clm, exit_row, w, h, pc_clm, pc_row, goto[, door_id[, pal]])`:

- **Exit NAME** (:14-22): if arg0 is a string it's the literal name; else
  `area + hex_str(rm_num) + hex_str(num)` — e.g. num `EXL0`(32) in room `0x6F`
  → `_TownA_6F20`.
- **Right/2-page column fixups** (:25-35): RIGHT exits and 2-page rooms shift
  the exit/spawn columns. The port mirrors this in `_exit_landing`
  (`main.gd:1389-1392`).
- **goto** (:78-105): if `_GOTO_EXIT` is a 4-char string it's prefixed with the
  CURRENT area (`area + _GOTO_EXIT`, :80-81) → `_TownA_6F20`. Stored at
  `..._goto_reen` (:85). If goto is **numeric 0**, the exit routes to the
  overworld (`_OvrwA_…`, :96-104) — the port maps numeric-0 goto → `"OW"`
  (`extract_spawns.py:471-472`).
- **Spawn point** (:76-77): `..._Spawn_x = _pc_clm`, `..._Spawn_y = _PC_ROW`.
  This is WHERE Link stands when he ARRIVES at this exit (used on return).

So each exit stores BOTH (a) where pressing/walking it sends you
(`goToExitName`) and (b) where you land if someone else's goto names THIS exit
(`_Spawn_x/y`). Return = a pair of exits whose gotos name each other.

### 1.4 The RETURN mechanism — it is STATIC, not entry-room memory (`gml_Script_update_change_room_1a.gml` `[V]`)

On a room transition (`is_exiting_rm()` true — `gml_Script_is_exiting_rm.gml`:
`g.room_type=="A" && g.exit_leave && !pipe_sink`), the destination is set:

```
gml_Script_update_change_room_1a.gml:20-22
    else if (_EXITING_RM)
    {
        f.reen = exit_leave.goToExitName;     // <-- THE RETURN. Pure static goto.
    }
```

`f.reen` is the **re-entry key** (the save field that lets 2 room shells host
636 scenes). `update_change_room_1a` then `room_goto_`s to the shell
(:122). On the next room start, `g_Room_Start` finds the Exit whose
`exitName == f.reen` and makes it `g.exit_enter`
(`gml_Script_g_Room_Start.gml:687-694` `[V]`), and `set_pc_spawn_xy` stands
Link at that exit's stored spawn:

```
gml_Script_set_pc_spawn_xy.gml:12-14
    var _EXIT_NAME = _scene_name + strR(f.reen, string_length("_WestA_")+2+1);
    spawn_xl = ds_map_find_value(g.dm_rm, _EXIT_NAME + "_Spawn_x") << 3;
    spawn_yt = ds_map_find_value(g.dm_rm, _EXIT_NAME + "_Spawn_y") << 3;
```

**There is NO stored "prev room" used for the return.** The
`dm_exit_leave_history` map exists (`update_change_room_1a.gml:48-70`) but it
only drives a **secret exit-SEQUENCE** feature (a Konami-code of consecutive
exits unlocks `..._Complete_Exit_Name`, :66 + plays `_Secret`), not the
general return. Overworld return (`_EXITING_OW`, :24-29) uses OW cell data, not
a room-memory either. **Conclusion: a house's return is entirely determined by
the authored goto of the interior's exit.** For the shared-interior feel to
work, the author must point the interior's exit back at the specific street
door — which the "Backside" chain (§1.5) does at authoring time.

### 1.5 The "Backside" runtime chain — authoring-time ds_map, resolves to a static value (`gml_Script_rm_data_init_Town_A.gml` `[V]`)

Some interiors don't hardcode their return; they read a `ds_map` value that an
**earlier room's authoring** wrote. This is still all resolved during the ONE
`rm_data_init_Town_A` call (sequential execution), so by the time the game
runs, every goto is a fixed string. Pattern:

- **Writer** (the street room): after creating the door exit, stashes it:
  `ds_map_set(g.dm_rm, town+"_Backside_ExitA", _exit)` (e.g. Mido street room
  10, `:309`).
- **Reader** (the interior): `_exit1 = val(ds_map_find_value(g.dm_rm,
  town+"_Backside_ExitA"), DEFAULT); data_exit(EXL0, …, _exit1)` (e.g. heart
  house 111, `:1245-1246`).

The `DEFAULT` in the `val(...)` is the author's fallback and — verified below —
**equals the runtime value** (the author wrote them to match).

**Mido / heart-house chain (the user's bug), fully traced:**

| Room | tile | GML | exit | authored goto |
|---|---|---|---|---|
| rm 10 `_TownA_0A` | TownA_030 (street, 1024px) | `:308` | door EXM2 (`_TownA_0A02`, type16) | `"6F"+EXL0_` = `_TownA_6F20` (→ 089 LEFT) |
| rm 10 | | `:309` | (stashes) | `_Mido_Backside_ExitA = _TownA_0A02` |
| rm 111 `_TownA_6F` | TownA_089 (heart house, 256px) | `:1245-1246` | LEFT EXL0 (`_TownA_6F20`) | `val(_Mido_Backside_ExitA, "_TownA_0A"+EXM2_)` = **`_TownA_0A02`** |
| rm 111 | | `:1248-1249` | RIGHT EXR0 (`_TownA_6F10`) | `_exit2` = the EXL0 exit just built = **`_TownA_6F20`** |

- `EXM2 = EXIT_DIR_MID(0)+2 = 2` → `_TownA_0A02` (`RoomData_Create:340`) `[V]`.
- `_Mido_Backside_ExitA` has exactly **one** writer (rm 10, `:309`, verified by
  grep: only 8 ExitA writers across the file; the Mido one is the only one
  with `_town_name1=="_Mido"`, bracketed by `:282`/`:312`). Its value =
  `_TownA_0A02`. The reader's DEFAULT `"_TownA_0A"+EXM2_` = `_TownA_0A02`.
  **Runtime == default.** `[V]`

So the **GM-correct** goto for `TownA_089` LEFT is `_TownA_0A02` — press-into
the `TownA_030` street door 2 → walk out 089 LEFT → return to that door. The
spawn there is 030-door-2's `_Spawn_x/y`. Correct shared-interior behavior.

### 1.6 The Saria pair 004 ↔ 085 — a STATIC literal pair (`gml_Script_rm_data_init_Town_A.gml` `[V]`)

Not every house uses the Backside chain. The Saria "island" and its house use
plain literal gotos that the extractor DOES resolve correctly:

| Room | tile | GML | exit | goto |
|---|---|---|---|---|
| rm 6 `_TownA_6` | TownA_004 (island, 1024px) | `:190` | door EXM0 (`_TownA_600`, type16) | `"44"+EXR0_` = `_TownA_4410` (→ 085 RIGHT) |
| rm 6 | | `:191` | door EXM1 (`_TownA_601`) | `"45"+EXR0_` = `_TownA_4510` (→ 069 RIGHT) |
| rm 68 `_TownA_44` | TownA_085 (house, 512px) | `:855,858` | RIGHT EXR0 (`_TownA_4410`) | `"06"+EXM0_` = `_TownA_600` (→ 004 door 0) |
| rm 68 | | `:856,857` | LEFT EXL0 (`_TownA_4420`) | `area_WA+"4A"+EXR0_` = `_WestA_4A10` (→ overworld) |

004 door 0 ↔ 085 RIGHT is a correctly-authored matched pair. This is why, in
the user's chain, entering 004's door 0 correctly lands in 085 (screenshot 4→5
is the game working as authored — the 085 house genuinely belongs to the Saria
"island" 004, not to the Mido street 030).

### 1.7 The CORRECT connection graph (Mido street `TownA_030` + the 089/004/085 chain)

`TownA_030` (`_TownA_A`, wide Mido street) has 3 doors + 2 edges:

```
TownA_030 door 0  _TownA_A00 (EXM0, type16, x60) --goto _TownA_5A20--> TownA_090 (_TownA_5A Mido house)
                                          TownA_090 LEFT --goto _TownA_0A00--> back to 030 door 0   [rm90 :1089, static]
TownA_030 door 1  _TownA_A01 (EXM1, type16, x60) --goto _TownA_5420--> TownA_084 (_TownA_54 Mido house)
                                          TownA_084 LEFT --goto _TownA_0A01--> back to 030 door 1   [rm84 :1029, static]
TownA_030 door 2  _TownA_A02 (EXM2, type16, x98) --goto _TownA_6F20--> TownA_089 (_TownA_6F heart house)
                                          TownA_089 LEFT --goto _TownA_0A02--> back to 030 door 2   [rm111 :1246, BACKSIDE]
TownA_030 edge L  _TownA_A20 (EXL0, type0)        --goto _TownA_910-->  TownA_009 (adjacent street)
TownA_030 edge R  _TownA_A10 (EXR0, type0)        --goto _TownA_B20-->  TownA_011 (adjacent street)
```

The Saria "island" chain (SEPARATE from Mido street — the game is correct here):

```
TownA_004 door 0  _TownA_600 (EXM0, type16) --goto _TownA_4410--> TownA_085 (_TownA_44 Saria house)
                                          TownA_085 RIGHT --goto _TownA_600--> back to 004 door 0   [rm68 :858, static]
TownA_004 door 1  _TownA_601 (EXM1, type16) --goto _TownA_4510--> TownA_069 (_TownA_45 Saria house)
                                          TownA_069 RIGHT --goto _TownA_601                        [rm69 :867, static]
TownA_004 edge L  _TownA_620 (EXL0, type0)  --goto numeric 0 --> OVERWORLD
TownA_004 edge R  _TownA_610 (EXR0, type0)  --goto _TownA_720--> TownA_007
TownA_085 LEFT    _TownA_4420 (EXL0, type0) --goto _WestA_4A10--> OVERWORLD
```

**The two chains do not connect.** 089 must return to 030; 085 belongs to 004.
The bug is that extracted 089-LEFT points at `_TownA_600` (004 door 0),
splicing the two chains together.

---

## 2. CURRENT PORT + EXTRACTOR STATE, and the GAP

### 2.1 Extracted data (what `spawns.json` says today)

From `godot/data/spawns.json` (dumped 2026-07-06):

```
_TownA_A  (TownA_030):
  ex0  type16 -> _TownA_5A20   [correct]
  ex1  type16 -> _TownA_5420   [correct]
  ex2  type16 -> _TownA_6F20   [correct — 030 door 2 → 089]
  ex32 type0  -> _TownA_910    [correct]
  ex16 type0  -> _TownA_B20    [correct]
_TownA_6F (TownA_089, heart house):
  ex32 type0  -> _TownA_600    ***WRONG*** should be _TownA_0A02 (030 door 2)
  ex16 type0  -> _WestA_4A10   ***WRONG*** should be _TownA_6F20 (089 own left)
_TownA_6  (TownA_004, island):
  ex0  type16 -> _TownA_4410   [correct — 004 door 0 → 085]
  ex1  type16 -> _TownA_4510   [correct]
  ex32 type0  -> OW            [correct]
  ex16 type0  -> _TownA_720    [correct]
_TownA_44 (TownA_085, Saria house):
  ex32 type0  -> _WestA_4A10   [correct — 085 left → OW]
  ex16 type0  -> _TownA_600    [correct — 085 right → 004 door 0]
```

Only the two `_TownA_6F` (089) exits are wrong. Everything else in the chain is
right. The user's chain is: 030 door 2 → 089 (correct) → walk 089 LEFT → the
STALE `_TownA_600` sends Link to 004 (WRONG; should be back to 030) → 004
door 0 → 085 (correct game behavior, just an unexpected place to be after the
first wrong hop).

### 2.2 Root cause in the extractor (`scripts/extract_spawns.py` `[V]`)

The `data_exit` goto is resolved by `ev_str(goto_arg, syms, areas)`
(`:474`). For 089 the goto args are the local vars `_exit1`/`_exit2`, whose
values come from assignments the extractor can't evaluate:

- **Assignment handling** (`:402-426`): for `_exit1 = val(ds_map_find_value(…),
  "_TownA_0A"+EXM2_)`:
  - `:415` `if not re.search(r"\w\(", rhs)` — the rhs contains `val(` and
    `ds_map_find_value(`, so this arithmetic branch is **skipped**.
  - `:422` the rhs contains a `"` (the default literal), so
    `ev_str(rhs, …)` is tried on the WHOLE `val(...)` expression.
  - `ev_str` (`:299-338`) splits on `+` and expects each part to be a
    literal / area / `EX??_` / `hex_str(...)`. The first part is
    `val(ds_map_find_value(g.dm_rm, _town_name1` — matches nothing →
    **returns None** → `_exit1` is **not updated** in `syms`.
- **Empirically confirmed** (ran the extractor's own functions):
  - `ev_str('"06" + EXM0_')` = `"0600"`  → room 85 `:855` sets
    `syms["_exit1"]="0600"`, `syms["_exit2"]="_WestA_4A10"` (`:856`).
  - `ev_str('val(ds_map_find_value(…), "_TownA_0A" + EXM2_)')` = **None** →
    room 111 `:1245` leaves `_exit1` STALE at `"0600"`.
- **Leak result**: at room 111 `:1246` `data_exit(EXL0, …, _exit1)`, goto
  `_exit1` = stale `"0600"` → `normalize_exit_name("0600", "_TownA_")`
  (`:341-353`) prepends area → **`_TownA_600`**. At `:1249`
  `data_exit(EXR0, …, _exit2)`, `_exit2` = stale `_WestA_4A10` (from room 85
  `:856`; the `_exit2 = _exit` rebinds at `:1248` also fail because `data_exit`
  assignment forms don't bind their result — `:396-401` only sets `pending_dk`
  for `data_spawn`). → **`_WestA_4A10`**.

Both stale values match the extracted table exactly. **Proven.**

This is a general defect: **8 town interior rooms** use the
`val(ds_map_find_value(…_Backside_ExitA…), DEFAULT)` reader pattern
(`rm_data_init_Town_A.gml:817, 831, 876, 904, 918, 932, 961, 1245`), plus the
`_exit2` variants. Every one of them currently emits whatever `_exit1`/`_exit2`
last held — a silent wrong goto, not a null.

### 2.3 The port runtime is FAITHFUL (`godot/scripts/main.gd` `[V]`)

- `_check_exits` (`:1172`) — DOOR (`etype==16`) fires on `held & U` inside the
  region (`:1204-1213`); edges fire on band + edge + direction press
  (`:1238-1253`). Self-goto anchors are skipped (`:1205`, `:1232`). This
  matches GM's press-UP-in-door / walk-off-edge model.
- `_travel` (`:1302`) — reads `exit.goto`, resolves `dest_room` via
  `_dest_room` (`:1292`, exit-name→owner map), finds the `dest_exit` whose
  `name==goto`, then `_exit_landing(dest_exit)` (`:1382`) places Link at that
  exit's `spawn_x/y` with the SAME `num&16` right-page and `pages_x==2` ±2
  fixups GM applies (`:1389-1392` ↔ `data_exit.gml:25-35` /
  `set_pc_spawn_xy`). Faithful.
- `_travel_to_ow`/`_travel_from_ow` (`:854`/`:807`) — the OW branch, out of
  this bug's path (004 edge-L → OW is correct).

**The port would route 089-LEFT correctly if the DATA said `_TownA_0A02`.** The
divergence is 100% in the extracted goto value, not in port logic.

### 2.4 The `_backlink_exits` mitigation and why it fails here (`main.gd:1148-1169` `[V]`)

`_backlink_exits` was added to paper over exactly this class of problem: it
scans all exits, and for any exit `e` whose goto names a target exit `tgt`
that has a **null** goto, it fills `tgt.goto = e.name` (reverse link).
Comment `:1143-1147` explicitly cites the `_Backside_ExitA` ds_map lookup as
the reason interior gotos "come out null".

It fails for 089 because the leak makes 089's gotos **non-null-and-wrong**
(`_TownA_600`, `_WestA_4A10`), so:
- `:1158` `if g == null or g == "OW": continue` — 089's exits are not null, so
  they are treated as valid `e`s.
- `:1161` `tgt.get("goto") == null` — 089's exits are never a fill TARGET
  because their goto isn't null.

So the backlink never touches 089. Worse, 089-LEFT's stale `_TownA_600` names
`_TownA_600` (= 004 door 0), whose goto is `_TownA_4410` (not null) — so even
as a source it does nothing. The mitigation is inert against a stale leak; it
only helps genuinely-null interior gotos.

### 2.5 Divergence ledger

| # | Divergence | Where | Class | Correct value |
|---|---|---|---|---|
| D1 | `_TownA_6F` (089) LEFT goto = `_TownA_600` | `extract_spawns.py:415-426` (val() unresolved) ← `rm_data_init_Town_A.gml:1245-1246` | extractor stale-symbol leak | `_TownA_0A02` |
| D2 | `_TownA_6F` (089) RIGHT goto = `_WestA_4A10` | same; `:1248-1249` (`_exit`=data_exit not bound) | extractor stale-symbol leak | `_TownA_6F20` |
| D3 | 7 other Backside interiors similarly leak | `rm_data_init_Town_A.gml:817,831,876,904,918,932,961` | extractor stale-symbol leak | each row's `val(...)` DEFAULT |
| D4 | `_backlink_exits` only fills NULL gotos, defeated by D1-D3; can also mis-fill a legit null | `main.gd:1158,1161,1166` | port heuristic gap (latent) | replace with data fix (§3) |

---

## 3. FAITHFUL-REPLICATION PLAN (no code — conceptual)

Goal: make every town interior's return goto equal its GM runtime value. The
cleanest, lowest-risk approach fixes the **extractor**, because the authored
answer is already present as the `val(..., DEFAULT)` fallback.

### Phase 0 — confirm the default==runtime invariant across ALL 8 Backside readers `[V for Mido; P planned]`

- For each of the 8 reader rows, read the matching writer's `ds_map_set(…
  _Backside_ExitA/D, _exit)` and confirm the writer's `_exit` name equals the
  reader's `val(...)` DEFAULT literal. Verified for Mido/089 (§1.5). Repeat for
  Rauru(65)/Ruto(66)/Saria(68)/Nabooru(…)/Darunia/New_Kasuto/Old_Kasuto.
  Restore condition if any DEFAULT ≠ runtime: fall back to Phase 2 (model the
  ds_map) for that specific room. `[P]` = pin via an extraction spot-check.
- Also handle the `_exit2` / `_exit = _exit2` chains (Backside B/C/D) the same
  way — their DEFAULT (where present, e.g. `:834 "_TownA_03"+EXR0_`) or the
  just-built sibling exit is the answer.

### Phase 1 — teach the extractor to read `val(ds_map_find_value(...), DEFAULT)` `[P]`

Conceptual change in `scripts/extract_spawns.py` (owner: extractor; this doc is
research only — no code here):

- In the assignment handler (`:402-426`), special-case an rhs of the form
  `val(ds_map_find_value(...), <DEFAULT>)`: evaluate ONLY the DEFAULT argument
  via `ev_str`, and bind that to the variable. (The `ds_map_find_value(...)`
  first arg is the runtime path we can't follow; the DEFAULT is the authored
  equivalent — §1.5.) This removes the stale leak at the source: `_exit1`/
  `_exit2` get the right value instead of a stale one.
- Also bind `data_exit(...)`-form assignments (`_exit = data_exit(...)`) so
  `_exit2 = _exit` chains (`:1248`, `:820`, `:879`, …) resolve. The row's name
  is derivable: `area + hex_str(rm_num) + hex_str(num)` (or the literal name
  arg). This closes D2.
- **Guard against the OPPOSITE leak**: when a `val(...)` rhs is genuinely
  unresolvable (DEFAULT also unresolvable), the variable must be **cleared**
  (set to a sentinel / removed from `syms`), never left stale — otherwise the
  same class of bug recurs elsewhere. This is the discipline the current code
  is missing.

Verification: re-run the extractor, diff `spawns.json`. Expect exactly the
Backside-interior gotos to change; assert `_TownA_6F` LEFT→`_TownA_0A02`,
RIGHT→`_TownA_6F20`, and no OTHER room's exits change (the leak was confined to
Backside readers). Count how many gotos flip.

### Phase 2 — (fallback only, if Phase 0 finds default≠runtime for some room) model the writer→reader ds_map at extraction time `[?]`

If any DEFAULT diverges from the runtime writer, the extractor would need a
tiny two-pass over `rm_data_init_Town_A`: pass 1 records
`town_Backside_ExitA/B/C/D` writes (they're literal `_exit` names by then);
pass 2 substitutes the recorded value for the `val(...)` reads. Higher churn;
only justified if Phase 0 disproves the invariant. Given §1.5 (author wrote
default to match), Phase 1 is expected to suffice.

### Phase 3 — retire / re-scope the port `_backlink_exits` heuristic `[?]`

Once the data is correct, `_backlink_exits` is redundant for town interiors and
carries a latent hazard (D4: it could reverse-link a legitimately one-way or
null exit and invent a wrong connection). Options, in order of preference:
1. **Keep as a safety net but log every fill** (already prints a count) and add
   an assertion/soak that after the data fix it fills **0** town-interior
   returns — if it ever fills a town return again, the data regressed.
2. Narrow its scope to non-town areas if any still rely on it (survey needed:
   grep other `rm_data_init_*` for the same `val(ds_map_find_value(...))`
   goto pattern — palaces/caves may use it too).
- Do NOT simply delete it until a survey proves no area depends on it. Record
  the decision in DEFERRED.md with a restore condition.

### Verification / soak ideas

- **Extraction diff**: the authoritative gate — Phase 1 must flip only the
  Backside-interior gotos (list them from the 8 reader rows + their siblings).
- **Round-trip soak (per interior)**: enter each town door, walk the interior's
  return edge, assert you land back at the ORIGINATING street door's spawn
  (not a different room). The Mido/089 case is the named repro: `030 door2 →
  089 → walk LEFT → 030 (at door 2 spawn)`. This is the falsifiable success
  test for the whole batch.
- **Negative soak**: 004 door0 → 085 → walk RIGHT → back to 004 door 0 must
  STILL work (it was already correct; guard against Phase 1 breaking the
  literal-pair rooms).

### Unavoidable deviations / notes

- Randomizer overrides (`f.dm_rando`, `Exit_construct:7,44`;
  `data_exit`/`update_change_room_1a` rando branches) are **OUT of scope**
  (project decision) — the port ignores them, which is correct for quest 1.
- `.open` gates (Bulblin doors, Mido church, fast-travel — `Exit_construct:46-73`)
  are teammate-3 / quest territory; they gate traversal but not routing, so
  they don't affect this fix.
- Exit-SEQUENCE secrets (`update_change_room_1a:48-70`) are a separate feature;
  not part of the return mechanism and not needed for the town-connection fix.

---

## 4. EVIDENCE SUMMARY (files read)

GM: `gml_Script_Exit_construct.gml`, `gml_Script_Exit_Create.gml`,
`gml_Object_Exit_Create_0.gml`, `gml_Object_Exit_Draw_0.gml`,
`gml_Script_Exit_Draw.gml`, `gml_Script_get_exit_rm_name.gml`,
`gml_Script_data_exit.gml`, `gml_Script_pc_collide_exit.gml`,
`gml_Script_is_exit_type.gml`, `gml_Script_is_exiting_rm.gml`,
`gml_Script_is_exiting_ow.gml`, `gml_Script_update_change_room_1a.gml`,
`gml_Script_g_Room_Start.gml` (:670-719), `gml_Script_set_pc_spawn_xy.gml`,
`gml_Script_rm_data_init_Town_A.gml` (rooms 6/10/65/66/68/69/70/84/90/111),
`gml_Script_RoomData_Create.gml` (:325-409),
`gml_Script_g_Create.gml` (:1187-1233).

Port/extractor: `godot/scripts/main.gd`
(`_check_exits`:1172, `_travel`:1302, `_backlink_exits`:1148,
`_exit_landing`:1382, `_dest_room`:1292, `_room_for_scene`:1274),
`scripts/extract_spawns.py` (`normalize_exit_name`:341, `ev`:109, `ev_str`:299,
assignment handling:402-426, `data_exit` handling:458-486).

Data/repro: `godot/data/spawns.json` (rooms `_TownA_A/_6F/_6/_44`),
`screenshots/t6/*.json` (scenes TownA_030→089→004→085 confirmed).

Empirical: ran the extractor's own `ev_str` — `ev_str('"06"+EXM0_')="0600"`,
`ev_str('val(ds_map_find_value(…), "_TownA_0A"+EXM2_)')=None` (the leak).

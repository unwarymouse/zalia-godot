# TOWN RESEARCH — Ambient Townspeople + Dialogue Text System

Domain: RANDOM/AMBIENT TOWNSPEOPLE (the `Spawner_NPC` townsfolk) + the DIALOGUE
TEXT / pagination system. Research-only; every claim cites `gml_*.gml:line`
(GM ground truth in `extracted/code/`) or `godot/…:line` (port). Confidence
markers: **[V]** read from decompiled GML/port source · **[P]** additionally
pinned by a probe · **[?]** inferred, not source-verified.

Scope of the two reported bugs:
- **Bug A** — spawned townsfolk don't walk across the whole town street.
- **Bug B** — dialogue `-P` / `- p` leaks into the rendered text.

---

## 0. TL;DR (top findings)

1. **[V] GM townsfolk CROSS the whole street in one direction and despawn far
   off the far side — they never turn around.** `NPC_2` (the spawned townsperson)
   binds update script `NPC_3_update`, which is: gate → `facing_dir =
   hspd_dir_spawn` (a *fixed spawn-time* direction) → move `updateX()` → despawn
   at 352px past the far view edge. There is **no turn-around and no pacing**.
   The port's `npc.gd tick()` gives spawned townsfolk a **back-and-forth pacing
   AI** (`if cs & 3: facing = -facing`) at hspd 4, so they never cross. That is
   the whole of Bug A.

2. **[V] GM townsfolk speed is version-dependent: hspd 16/12/8/12 (VER 1–4) =
   1.0 / 0.75 / 0.5 / 0.75 px/f.** The port uses a flat **hspd 4 = 0.25 px/f**
   for all of them. hspd 4 is a *port invention*, not GM — it is both too slow
   and the wrong model (pacing vs crossing).

3. **[V] LIMIT = 8 live townsfolk; spawn cadence = every 256 frames.**
   (`Spawner_NPC_init2.gml:1` `LIMIT = 8`; `Spawner_NPC_update.gml:1-5`
   `counter=(counter+1)&255; if(counter) exit;`.) The port config already has
   these numbers right (`SPAWNER_MAP["SpNPA"] = ["townsfolk","NPC_2",8,256]`),
   and the spawn-edge geometry in `_tick_townsfolk` matches GM once GM truthiness
   trap #1 is decoded. So the spawner shell is faithful; only the **spawned NPC's
   walk AI** is wrong.

4. **[V] `-P` is a LITERAL cost token, never a control code stripped by the
   dialogue engine.** In GM it always has a price number attached before it:
   for the shop (NPC_D) via an in-string insert `string_insert(string(cost),
   dialogue, pos_of("-P"))` (`NPC_D_update.gml:52-56`); for the game host
   (NPC_B) via a prepend `dialogue = string(COST) + dialogue`
   (`update_Dialogue.gml:207-212`). The typewriter/draw path handles ONLY `<`
   `>` (line breaks) and `_` (blank) — it never touches `-P`. So `-P` shown
   *bare* means the port skipped the cost-substitution step and/or showed the
   wrong page.

5. **[V] GM shows exactly ONE context-selected dialogue page; it never
   paginates A→B→C.** `update_Dialogue_1a.gml` picks `dialogue_ver` ("A".."G")
   from NPC type + game state, then `update_Dialogue` builds and shows just that
   one page. The port's `npc.gd`/`dialogue_box.gd` "paginate all pages" model
   (`open_pages(talk_pages)`) surfaces pages the player should never see
   together (e.g. the game NPC's "-P TO PLAY", "NOT ENOUGH P", "WELL DONE",
   "BETTER LUCK", "COME BACK" all in a row) — that is how the bare `-P` reaches
   the screen.

6. **[V] DATA GAP (root cause behind the townsfolk gossip mismatch):
   `scripts/extract_dialogue.py` silently drops every dialogue line set by a
   direct `_DKxxxx` reference** (it only matches the `_dk` cursor form). The
   normal townsfolk lines `02_00_`–`02_07_` and `02_40_`–`02_43_` are set as
   `ds_map_set(_dm, _DK0200 + "A", …)` and are therefore **absent from
   `godot/data/dialogue.json`**. Only the Halloween variants `02_50_`–`02_57_`
   survived, which is why `spawn_townsperson` was forced to hardcode Halloween
   gossip keys. (Flagged for the leader/data-owner — I did not edit anything.)

---

## 1. GM BEHAVIOR SPEC

### 1.1 Object / script map (the townsfolk cast)

`objects_order.txt` + `GameObjectData_Create.gml`:

| obj id | asset | FullName / role | update script (`data_go_scr`) | source |
|---|---|---|---|---|
| 132 | `SpNPA` | "NPC Spawner" (the townsfolk emitter) | 908 `Spawner_NPC_update` (init2 907) | `GameObjectData_Create.gml:819-822` |
| 136 | `NPC_0` | stationary dialogue / church-door / mirror / water | 867 `NPC_0_update` | `:674-683` |
| 137 | `NPC_1` | stationary dialogue | 868 `NPC_1_update` | `:684-687` |
| **138** | **`NPC_2`** | **the spawned WANDERING townsperson** | **870 `NPC_3_update`** | `:688-691` |
| 139 | `NPC_3` | **placed one-way WALKER** (crosses + despawns) | 870 `NPC_3_update` | `:692-698` |
| 140 | `NPC_4` | SERVICE house (heal / magic / save) — door ceremony | 871 `NPC_4_update` | `:699-704` |
| 141 | `NPC_5` | INTERIOR door | 871 `NPC_4_update` | `:705-708` |
| 143 | `NPC_7` | spell-giving wise-man | 873 `NPC_7_update` | `:714-718` |
| 145 | `NPC_9` | multi-role quest NPC (Bagu/RiverMan/Malo/Talo/Scroblin…) | 877 `NPC_9_update` | `:723-740` |
| 147 | `NPC_B` | MINI-GAME host (Target/other games) | 884 `NPC_B_update` | `:745-750` |
| 149 | `NPC_D` | SHOP (map-seller) | 891 `NPC_D_update` | `:757-761` |
| 150 | `Zelda` | Zelda | 894 `Zelda_update` | `:762-766` |

Key fact: **`NPC_2` (spawner-fed townsfolk) and `NPC_3` (data-placed walker)
share the same update script `NPC_3_update`** — both are one-way crossers, NOT
pacers. [V]

### 1.2 The Spawner_NPC lifecycle (Bug A source of truth)

**Cadence + limit** — `gml_Script_Spawner_NPC_update.gml:1-14`: [V]
```
counter = (counter + 1) & 255;   // per active frame
if (counter) exit;               // fires only when counter wraps → EVERY 256 FRAMES
… with (NPC) { _count += !!state; if (_count >= other.LIMIT) exit; }  // cap at LIMIT
```
`LIMIT = 8` (`Spawner_NPC_init2.gml:1`). The count is over ALL `NPC` instances
with `state != 0` (any live NPC, not just townsfolk — see §3.3 caveat). [V]

**Bulblin gate** — `Spawner_NPC_init2.gml:2-6` and `NPC_init2.gml:1-5`: in a
Bulblin town, the spawner and each NPC set `state = 0` (disabled) unless the PC
has `Disguise_enabled`. [V] (Out of the reported bug's scope but relevant if the
port ever ports Bulblin towns.)

**Direction pick** — `Spawner_NPC_update.gml:15-38` (GM truthiness trap #1, a
`-1` is FALSY): [V]
```
_VER = (rand() & 3) + 1;                 // 1..4
_dir = Input.held & 3;                   // player's held L/R bits
if (!_dir) _dir = _VER - 1;              // no input → parity from VER
_dir &= 1;  if (_dir) _dir = -1; else _dir = 1;   // → _dir ∈ {-1, +1}
if (!_dir) _xl = (viewXR()-1) + 8;       // !(-1) is TRUE  → RIGHT edge (walk left)
else       _xl = viewXL() - 32;          // !(+1) is FALSE → LEFT edge  (walk right)
```
So: **`facing_dir = _dir`; the NPC spawns at the edge BEHIND its walk direction**
(spawn just past the right view edge → walk left, or just past the left edge →
walk right). `viewXR()-1+8` = right view edge + 7; `viewXL()-32` = 32px left of
the left view edge. [V]

**Ground snap** — `:39-41,174-177`: `_yt = cam_yb_max()-8`, then
`get_ground_y(_xl+8, _yt, -1, _yt, 3)` (scan up for the floor), `-= 32`; after
spawn a second snap `get_ground_y(x, yt, 1, …) - hh_`. Feet land on the town
ground line. [V]

**Version → sprite/palette/speed** — `:47-153` (normal, non-Bulblin, non-Halloween):
[V]

| VER | sprite_datakey | palette | **hspd (byte)** | **px/f** |
|---|---|---|---|---|
| 1 | `_Jack` | PI_MOB_PUR | **16** | **1.0** |
| 2 | `_Zoey` | PI_MOB_RED | **12** | **0.75** |
| 3 | `_Barb` | PI_MOB_RED | **8** | **0.5** |
| 4 | `_Jill` | PI_MOB_PUR | **12** | **0.75** |

(Bulblin swaps to `_Geru`/`_Goriya`/`_Daira`/`_Moblin`; Halloween swaps to
`_Castlevania02_*`. Special case: `_Girubokku` forces hspd 16, `:150-153`.)
Final: `hspd = (hspd * facing_dir) & 255; set_hspd_dir(); hspd_dir_spawn =
hspd_dir;` (`:154-156`) — the byte carries the sign; `hspd_dir_spawn` is the
frozen walk direction the update script re-asserts every frame. [V]

**Dialogue key assigned to the spawned townsperson** — `:157-169`: [V]
```
dialogue_datakey = "02_";
dialogue_datakey += (Bulblin ? "4" : "0");
_val = isVal(town, "_Nabooru","_Darunia","_New_Kasuto","_Old_Kasuto") << 2;  // 0 or 4
dialogue_datakey += string_copy(hex_str((_VER-1) + _val), 2, 1) + "_";
```
So a **normal** town (Rauru/Mido/Ruto/Saria) townsperson gets
`02_00_`,`02_01_`,`02_02_`,`02_03_` for VER 1–4; a **special** town
(Nabooru/Darunia/New/Old Kasuto) gets `02_04_`…`02_07_`; a **Bulblin** town gets
`02_40_`…`02_43_`. Halloween remaps via `_Halloween02_0X_` → `02_5X_` (`:170-173`).
**These are the correct townsfolk gossip lines — the port is missing them (§0.6,
§2.4).** [V]

### 1.3 The wander/crossing AI (NPC_3_update — shared by NPC_2 & NPC_3)

`gml_Script_NPC_3_update.gml` (the whole file): [V]
```
if (NPC_update_1()) exit;              // if currently talking, freeze & face PC
facing_dir = hspd_dir_spawn;           // RE-ASSERT the frozen spawn direction each frame
NPC_update_2();                        // talk-trigger check (attack/up button)
if (!is_undefined(dk_spawn) && string_pos("_PRIO", dk_spawn)) {
    if (abs(x - g.rm_w_) >= (g.rm_w_ + 32)) state = 0;   // PRIO variant despawn
} else if (in_despawn_dist(id)) state = 0;               // normal despawn
update_EF11();                         // pose/palette/anim update
updateX();                             // MOVE horizontally (4.4 fixed byte)
```
Critical: **there is no `facing = -facing`, no edge/obstacle turn-around, no
idle/walk timer.** The NPC walks in the single `hspd_dir_spawn` direction until
it despawns. [V]

**Despawn window** — `gml_Script_in_despawn_dist.gml`: [V]
```
_DIST = 352;
return x < (g.view_xl_og - 352) || x > (g.view_xr_og + 352);
```
i.e. once the NPC is 352px past either ORIGINAL view edge it is culled
(`state = 0`, destroyed within ~4 frames by the GO manager). So a townsperson
walks the whole visible street plus a comfortable off-screen margin, then
disappears. In a 1024-wide street with a 480 view this is a genuine
edge-to-edge crossing. [V]

**Mover** — `gml_Script_updateX.gml`: standard 4.4 signed-byte stepper (byte/16
px/f, `& 128` = negative, sub-pixel accumulator in `hspd_sub`). hspd 16 → 1
px/f; hspd 8 → 0.5 px/f. [V] `updateEF11` (`gml_Script_update_EF11.gml`) is
just the pose/palette pass — no movement logic. [V]

`NPC_update_1` (`:1-15`): if `is_talking` and this NPC owns the dialogue, it
turns to face the PC (`facing_dir = dir_to_pc`, `pc.xScale = -facing_dir`) and
returns 1 (skip the walk). Otherwise returns 0. So talking freezes the walker.
[V]

**NPC_2 special: turns into an enemy after talking in certain towns** —
`update_Dialogue.gml:695-742` (SUB_STATE_CLOS1): when the dialogue source is
`NPC_2` and the town/RNG qualifies (Saria/Darunia, or Halloween towns), the
townsperson is deleted and replaced by an Ache (obj 40) or Bot (obj 52) enemy —
the classic "friendly turns hostile" gag. [V] (Out of scope for Bug A but worth
noting; the port does not model it.)

### 1.4 The static / service NPCs (for contrast — NOT Bug A, but shared file)

- **NPC_0 / NPC_1** stand still (their update scripts don't call `updateX` in a
  walk loop; they are dialogue anchors — `NPC_0_update`/`NPC_1_update`). [V]
- **NPC_3 placed walker** — same `NPC_3_update`; `NPC_init2.gml:144-173` computes
  its spawn `facing_dir` from PC proximity (`abs(_PC_X - x) >= 208 ? face toward
  PC : face toward room centre`) and its hspd from `ver` (`hspd = (ver&1) ? (8 <<
  (ver==1)) : 12` → ver1=16, ver3=8, even ver=12). So NPC_3 is *also* a crosser,
  just with a smarter initial facing. [V]
- **NPC_4 / NPC_5 door ceremony** — the OTHER teammate's domain (service-NPC door
  ceremony). Noted here only because they share `init_vars_NPC.gml` and
  `NPC_init2.gml`. Do not duplicate their work.

### 1.5 Dialogue engine — control tokens & the `-P` truth (Bug B source)

**CHAR constants** — `gml_Script_g_Create.gml:315-320`: [V]
```
CHAR_BLANK      = "_";   // rendered as a literal space " "
CHAR_END_LINE1  = "<";   // line break
CHAR_END_LINE2  = ">";   // line break (with a longer pause than "<")
CHAR_END_LINE3  = "{";   // line break (rarely used)
CHAR_END_LINE4  = "}";   // line break (rarely used)
CHAR_TIMES      = "*";   // used in menu/frame tile data, not dialogue text
```
`global.USE_PLAYER_NAME_INDICATOR = "@@@"` (`g_Create.gml`) — replaced by the
save-file name in `update_Dialogue.gml:249-253`. [V]

**Token → meaning → correct render (complete table):** [V]

| Token | Meaning | Correct render / handling | Cite |
|---|---|---|---|
| `<` | end line (CHAR_END_LINE1) | newline; typewriter pause = `dg_DIALOGUE_DELAYS[speed][2]` | `update_Dialogue.gml:292,426-429` |
| `>` | end line (CHAR_END_LINE2) | newline; **longer** pause = delay col 3 | `:292,430-433` |
| `{` `}` | end line 3/4 | newline (defined; `dlg_line_cnt` only counts `<`/`>`, so `{`/`}` split lines but aren't in the line-count — treat as newline) | `g_Create.gml:318-319`; line loop `:292` only tests `<`/`>` |
| `_` | blank (CHAR_BLANK) | a literal space; a run of two `_` skips extra (word-wrap padding, `:389-392`); no type-sound on it (`:442`) | `update_Dialogue.gml:400-403,442` |
| `@@@` | player-name placeholder | replaced by the save file name | `:249-253` |
| `-P` | **cost token (literal text)** | **kept**; the numeric cost is inserted immediately BEFORE it (`string_insert` for NPC_D) or PREPENDED to the whole string (NPC_B) so it reads e.g. `"60-P"` | `NPC_D_update.gml:52-56`; `update_Dialogue.gml:207-212` |
| digits / `P` / letters | ordinary glyphs | drawn as-is by `draw_text_` | `DialogueWindow_Draw.gml:122` |

There is **no branch anywhere in `update_Dialogue`, `update_Dialogue_1a`, or
`DialogueWindow_Draw` that strips or specially renders `-P`.** It is ordinary
text that is meant to appear *with a price glued to its front*. [V]

**Where the price comes from:**
- **Shop (NPC_D, TYPE_SHOP1)** — `gml_Script_NPC_D_update.gml:50-58`: [V]
  ```
  _POS = string_pos("-P", _dialogue);
  if (_POS) _dialogue = string_insert(string(Product1_cost), _dialogue, _POS);
  ```
  turns `"...MAP! ONLY<-P."` into `"...MAP! ONLY<50-P."` (the cost varies by
  quest/haggling; `Product1_cost` ∈ {COST, COST2, COST3}, `NPC_D_init2.gml`,
  `NPC_D_update.gml:24-39`).
- **Mini-game host (NPC_B, TYPE_GAME1)** — `gml_Script_update_Dialogue.gml:207-212`: [V]
  ```
  case NPC_B:
      if (dialogue_ver == "A") dialogue = string(g.dialogue_source.COST) + dialogue;
  ```
  prepends the cost to page A → `"-P TO<PLAY<TARGET<GAME."` becomes
  `"60-P TO<PLAY<TARGET<GAME."`. `COST = 60` for ver 1 (`NPC_B_init.gml:98`),
  20/0 for ver 2, 80 for ver 3. The datakey `0B_00_` is object **147 = NPC_B
  ver 1** (`rm_data_init_Town_A.gml:1351`), so its "-P" is rendered as **"60-P
  TO PLAY TARGET GAME."**. [V]

Interpretation: `-P` is the game's shorthand for "*minus* P" (P = the P-Bag /
Points currency; obj 191 = `Bag_Points`, `GameObjectData_Create.gml:646`). The
cost number is written right before `-P` so the box reads "60-P" = "costs 60 P".
[V]

### 1.6 Which page (dialogue_ver) GM shows — the ONE-PAGE model

`update_Dialogue.gml:126-129`: `dialogue_ver = "A"; update_Dialogue_1a();`
then `dialogue = dm_dialogue[ dialogue_datakey + dialogue_ver ]`. **A single
page is chosen and shown; GM never walks A→B→C.** [V]

`update_Dialogue_1a.gml` sets `dialogue_ver` from the NPC and save state
(examples, all [V]):
- NPC_0: `"B"` when the Hylian-text has been read with the amulet (`:12-19`).
- NPC_4 (service): `"B"` when re-entered in DIALOGUE2 (the effect page) (`:21-29`).
- NPC_5: `"B"` when the quest is complete (`:30-43`).
- NPC_6: `"B"` when the skill is already known (`:44-62`).
- NPC_7 (wise-man): `"A"` learn / `"B"` already-have / `"C"` not-enough-magic /
  `"D"` re-cast, chosen from `f.spells`, magic cost, cucco mods (`:63-108`).
- NPC_9: a big switch on `ver` and quest flags → `"A"/"B"/"C"` (`:109-202`).
- NPC_B / NPC_D / Zelda: page from the NPC's own `dialogue_ver` field or `ver`
  (`:203-234`).

For the **game/shop context** the ADVANCE page (WELL DONE / BETTER LUCK / NOT
ENOUGH P / COME BACK) is reached only by *replaying the box with a new
`dialogue_ver`* after the mini-game/purchase resolves — never by paging through
them in one open. [V] The `_Type` table
(`DialogueWindow_Create.gml:45-70`) drives the post-text ACTION (heart/magic
restore, save, spell/skill grant, shop offer, game start). [V]

### 1.7 Typewriter & draw (confirms no `-P` handling in the render path)

- Typewriter — `update_Dialogue.gml:338-458` (SUB_STATE_TALK1): reveals one char
  per `add_char_tmr`, only branching on `CHAR_END_LINE1/2` (line advance) and
  `CHAR_BLANK` (→ space, silent). `-`/`P` are ordinary chars appended to
  `dl_lines_written`. [V]
- Draw — `DialogueWindow_Draw.gml:96-124`: draws the pre-split `dl_lines_written`
  verbatim with `draw_text_` at a 16px line pitch (`_y1 + (_i << 4)`). No token
  stripping. [V]

---

## 2. CURRENT PORT STATE + GAP ANALYSIS

### 2.1 Port spawner shell — MOSTLY FAITHFUL

`godot/scripts/main.gd:118` `SPAWNER_MAP["SpNPA"] = ["townsfolk","NPC_2",8,256]`
→ `child_cap = 8`, `interval = 256` (`main.gd:2418-2423`). [V]
`godot/scripts/spawner.gd:312-331` `_tick_townsfolk`:
- cadence `(counter & 255) != 0 → return` — every 256 frames. **Matches GM.** [V]
- cap `get_tree().get_nodes_in_group("townsfolk").size() >= child_cap` (8).
  **Matches GM LIMIT** (with a caveat: GM counts ALL live NPC instances, not just
  townsfolk — §3.3). [V]
- side: `held R → +1`, `held L → -1`, else random; `sx = (view_xl-32) if side>0
  else (view_xl+480+8)`; `spawn_townsperson(sx, sy, side)`. Geometry **matches
  GM** (spawn at the edge behind the walk dir). Minor divergence: GM's no-input
  fallback is VER-parity (`_dir = _VER-1`), the port uses pure random. [P?
  behaviorally negligible] [V]

### 2.2 Port townsperson AI — THE Bug A DIVERGENCE

`main.gd:1872-1887 spawn_townsperson` sets `npc.walking = true`, `npc.facing =
dir`, `npc.walk_timer = 60 + randi()%90`. [V]

`godot/scripts/npc.gd:149-183 tick()` (the non-door branch, lines 167-181): [V]
```
elif walk_timer > 0:
    walk_timer -= 1
    if walking:
        hspd = (4 * facing) & 255           # ← 0.25 px/f, FLAT for all
        update_cs_base(facing)
        if cs & 3: facing = -facing         # ← TURN AROUND on any wall/edge contact
        else: step_x_44()
else:
    walking = not walking                    # ← idle/walk toggling
    walk_timer = 60 + randi()%90
    if walking and (randi() & 1): facing = -facing   # ← random reversals
```

Divergences from GM (`NPC_3_update`):

| Aspect | GM (NPC_3_update) | Port (npc.gd tick) | Verdict |
|---|---|---|---|
| Walk model | one-way CROSS, fixed `hspd_dir_spawn` | back-and-forth PACE, flips on `cs&3` + timer | **WRONG — root of Bug A** [V] |
| Turn-around | none | reverses at walls/edges + random | **WRONG** [V] |
| Idle/walk timer | none (always walking) | `walk_timer` idle toggling | **WRONG** [V] |
| Speed | hspd 16/12/8/12 (VER) = 1.0/0.75/0.5/0.75 px/f | flat hspd 4 = 0.25 px/f | **WRONG (too slow + not per-VER)** [V] |
| Despawn | 352px past original view edge (`in_despawn_dist`) | never despawns; capped by group | **WRONG (no cross-and-cull)** [V] |

Net effect: the port's townsfolk shuffle back and forth over a few tiles at a
quarter of GM speed and never traverse the 1024px street — exactly the reported
symptom. The evidence dumps (`screenshots/t6/*.json`: hspd 4 / 252 = ±0.25 px/f,
short-range) confirm this. [V]

### 2.3 Port NPC_3 placed walker — ALSO diverges (secondary)

Data-placed `NPC_3` (obj 139, e.g. TownA_030 @ (656,184) dlg `03_01_`) is created
by `main.gd:1990-1997` via `NPC.make("NPC_3", …)` with `walking = false`. In
`tick()` that lands in the idle/pace branch (lines 176-181) — it never even
begins the fixed cross GM gives it. So NPC_3 stands/paces in the port where GM
sends it walking across and off the far side. Same root fix as §2.2. [V]

### 2.4 Port dialogue DATA — missing the real townsfolk lines

`godot/data/dialogue.json` has only `02_50_`–`02_57_` (the **Halloween** gossip:
"WHAT A HORRIBLE NIGHT TO BE CURSED", "PLEASE GIVE ME YOUR BRAINS!", …). It is
**missing `02_00_`–`02_07_`** (GM's real townsfolk lines: "I AM MUCH TOO BUSY TO
TALK TO A STRANGER.", "HELLO!", "HELLO YOUNG FELLOW.", "SORRY. I KNOW NOTHING.",
"I KNOW NOTHING.", "PLEASE SAVE OUR TOWN!", "YOU MUST SAVE HYRULE!", "I CAN NOT
HELP YOU." — `init_data_dialogue.gml:796-803`). [V]

Root cause — `scripts/extract_dialogue.py:20`:
```
set_re = re.compile(r'ds_map_set\(_dm, _dk \+ "(\w)", "(.*)"\);$')
```
It only captures lines whose datakey is the cursor variable `_dk`. But the
townsfolk lines (and `02_40_`–`02_43_`, and many `_DK….B/C` variants elsewhere)
are set by a **direct** `_DKxxxx` reference:
`ds_map_set(_dm, _DK0200 + "A", "…")` (`init_data_dialogue.gml:796`). Those never
match → dropped. Result: port dialogue.json = 152 keys vs a much larger GM set.
[V]

Because those keys don't exist, `main.gd:1869-1875 spawn_townsperson` hardcodes
`TOWNSFOLK_GOSSIP = ["02_50_",…,"02_57_"]` (Halloween) and picks one at random —
so port townsfolk speak Castlevania/Halloween gossip in normal towns, and the
per-VER deterministic mapping (§1.2) is lost. [V]

**Consumer note for the leader / data-owner:** fixing the extractor to also
capture `_DK\w+ \+ "X"` set-forms would restore `02_00_`–`02_07_`,
`02_40_`–`02_43_`, and likely other missing multi-page entries game-wide. I did
NOT edit the extractor or the data (out of my write scope).

### 2.5 Port dialogue rendering — Bug B mechanics

`godot/scripts/dialogue_box.gd`:
- `_clean()` (`:112-118`) handles `<`,`>` → newline and `_` → space. **Correct
  for those tokens.** [V]
- **No `-P` / cost handling at all.** `-P` passes through as literal "-P". [V]
- `open_pages(talk_pages)` (`:45-71`) shows **every page A,B,C,… one after
  another** with a "more pages" arrow (`:150-155`). This is the paginate-all
  model. [V]

`godot/scripts/npc.gd:103-116` builds `talk_pages` from **all** pages of the
picked dialogue dict (`parts = [pick[A], pick[B], …]`), and `talk()`
(`npc.gd:306`) calls `open_pages(talk_pages)`. [V]

So for a game/shop NPC (e.g. `0B_00_` = NPC_B, or `0D_00_` = NPC_D) the port:
1. shows ALL 5 pages in sequence (GM shows one context page), and
2. shows page A's `-P` **bare** (GM would render "60-P" with the cost prepended,
   and would only ever reach the "-P" page as the pre-game offer, never mixed
   with the win/lose/come-back pages).

That is Bug B: `-P` leaks because the port (a) never runs the cost prepend/insert
and (b) uses the wrong (paginate-all) page model, surfacing offer text that GM
only shows with its price attached and in isolation.

Note: the port's own comment at `main.gd:1866-1868` acknowledges townsfolk
"NOT a random quest NPC's script … so they don't inherit the river guard /
map-seller dialogue (t4 defect) or a multi-page box" — i.e. this class of bug was
seen before and patched around, not fixed at the model level.

### 2.6 Sprite / palette mapping — FAITHFUL (no gap)

Port `npc.gd:24-33 CHAR_SPRITE`/`CHAR_PAL` matches GM `NPC_data_init.gml`
(idx→sprite: Zoey=A(385/386), Jill=B(387/388), Jack=C(389/390), Barb=D, Bill=E,
Joey=F, Mary=G, Finn=H(single 399), Tony=I(single 400), Adam=J(401/402)).
Sprites 385–402 → `spr_NPC_A1..J2` confirmed via `sprites_order.txt`. No action
needed here. [V]

---

## 3. FAITHFUL-REPLICATION PLAN (no code — conceptual)

### Phase A — Fix the townsfolk walk model (Bug A core) [V-grounded]
1. Give spawned `NPC_2` (and placed `NPC_3`) a **one-way-cross AI** mirroring
   `NPC_3_update`: freeze `hspd_dir` at spawn (`hspd_dir_spawn`), re-assert it
   every frame, **remove** the `cs&3` turn-around and the idle/walk-timer toggle
   for this class. Move via the existing 4.4 stepper (`step_x_44`).
2. **Despawn** the townsperson when it is 352px past the original view edge
   (port equivalent of `in_despawn_dist`: track the room/view span at spawn; cull
   when `x < view_xl_og-352 || x > view_xr_og+352`). This is what makes the
   population turn over instead of piling at a wall.
3. **Speed by VER**: hspd 16/12/8/12 for VER 1–4 (not flat 4). The spawner
   already rolls a version conceptually; carry it into `spawn_townsperson`.
   Verify: probe a spawned townsperson's hspd byte == {16,12,8,12} and watch its
   x traverse the full room width before culling.
- Keep the existing spawner shell (cadence 256, cap 8, edge geometry) — it is
  already faithful (§2.1). [V]

### Phase B — Restore townsfolk dialogue keys (data) [V-grounded]
4. (Leader/data-owner) Extend `extract_dialogue.py` to also match direct
   `ds_map_set(_dm, _DK\w+ + "X", "…")` forms so `02_00_`–`02_07_`,
   `02_40_`–`02_43_` (and any other dropped keys) land in `dialogue.json`.
5. Replace the hardcoded Halloween `TOWNSFOLK_GOSSIP` with GM's deterministic
   key: `"02_" + (Bulblin?"4":"0") + hex((VER-1) + (specialTown?4:0)) + "_"`
   (§1.2). Verify against `init_data_dialogue.gml:796-803`.
- Until the data is restored, this phase is blocked; note it so townsfolk don't
  keep speaking Halloween lines.

### Phase C — One-page dialogue model + `-P` cost (Bug B) [V-grounded]
6. Switch NPC dialogue from "paginate all pages" to **GM's one-context-page**
   model: select a single `dialogue_ver` per NPC/state (port `update_Dialogue_1a`
   equivalent) and show only that page. `open_pages(all)` should be reserved for
   genuinely multi-line single pages (the box already grows to fit), not for
   walking A→B→C.
7. Implement the **`-P` cost substitution** so `-P` never renders bare:
   - shop (NPC_D): find `"-P"` in the page and insert the numeric cost before it
     (`string_insert` semantics, `NPC_D_update.gml:52-56`);
   - game host (NPC_B): prepend the cost to page A (`update_Dialogue.gml:207-212`).
   Cost source = the NPC's COST/Product cost (`NPC_B_init.gml:98,111,122`;
   `NPC_D_init2.gml`). Verify: the target-game NPC shows "60-P TO PLAY TARGET
   GAME." with no bare `-P`.
8. Keep `_clean()`'s `<`/`>`/`_` handling; optionally add `{`/`}` → newline for
   completeness (`g_Create.gml:318-319`), though they're rare in town text. [P]

### Phase D — (Optional, later) higher-fidelity extras [P]
9. NPC_2 "friendly turns into an Ache/Bot after talking" gag in qualifying towns
   (`update_Dialogue.gml:695-742`). Cosmetic; low priority.
10. Bulblin-town gating (spawner + NPCs disabled without Disguise) — only if
    Bulblin towns are ever ported.

### Verification ideas (static / probe; do NOT run here per constraints)
- Probe: spawn TownA_030 (Mido), let it run ~600 frames headless, assert a
  townsperson's `x` crosses from one edge past the far edge and is then culled;
  assert hspd byte ∈ {16,12,8,12}; assert live-townsfolk count ≤ 8.
- Probe: open a NPC_B/NPC_D dialogue and assert the rendered first page contains
  a digit immediately before "-P" and never a bare "-P"; assert only one page is
  shown per open in the town-NPC path.
- Static: after the extractor fix, diff `dialogue.json` keys against
  `init_data_dialogue.gml` datakeys to confirm `02_0X`/`02_4X` are present.

### Likely-unavoidable deviations
- **[?] Missing sprites/palette exactness** for costume/Bulblin variants is a
  known art gap; normal-town Jack/Zoey/Barb/Jill map cleanly (§2.6), so normal
  towns can be exact.
- **[P] GM's LIMIT counts ALL live NPCs**, the port counts only the `townsfolk`
  group (§3.3). In a town with several static NPCs already present, GM would
  spawn *fewer* wanderers than the port's flat 8. Faithful fix: count all live
  town NPCs against LIMIT=8, not just spawner children. Minor; note it.

---

## Appendix — key GML citations (quick index)
- Spawner cadence/limit/dir/speed: `gml_Script_Spawner_NPC_update.gml:1-178`,
  `gml_Script_Spawner_NPC_init2.gml:1-6`.
- Wander/cross AI: `gml_Script_NPC_3_update.gml` (whole),
  `gml_Script_in_despawn_dist.gml`, `gml_Script_updateX.gml`,
  `gml_Script_NPC_update_1.gml`, `gml_Script_NPC_init2.gml:144-173`.
- Townsfolk dialogue keys/text: `gml_Script_init_data_dialogue.gml:165-212,
  796-807`; assignment math `gml_Script_Spawner_NPC_update.gml:157-169`.
- Dialogue engine + page select: `gml_Script_update_Dialogue.gml` (esp.
  :126-129 page pick, :207-212 NPC_B cost, :292-305 line split, :338-458
  typewriter, :695-742 NPC_2→enemy), `gml_Script_update_Dialogue_1a.gml` (whole),
  `gml_Script_DialogueWindow_Draw.gml:96-124`,
  `gml_Script_DialogueWindow_Create.gml:25-70` (Type table).
- `-P` cost insert: `gml_Script_NPC_D_update.gml:50-58`;
  cost values `gml_Script_NPC_B_init.gml:98,111,122`, `gml_Script_NPC_D_init2.gml`.
- CHAR constants: `gml_Script_g_Create.gml:315-320`.
- Data-spawn rows for TownA_030 (Mido, rm 10): `gml_Script_rm_data_init_Town_A.gml:283-311`
  (SpNPA @240, NPC_0 church @480, NPC_3 walker @656 dlg 03_01_);
  scene size `gml_Script_RoomData_Create_2a.gml:1185-1186` (1024×256).
- PRIO/PRXM: `gml_Script_data_spawn.gml:36-45`.
- Port: `godot/scripts/spawner.gd:309-331`, `godot/scripts/main.gd:106-118,
  1865-1887,1990-1997,2417-2431`, `godot/scripts/npc.gd:76-125,149-183,293-306`,
  `godot/scripts/dialogue_box.gd:39-118`, `scripts/extract_dialogue.py:16-33`.

---
name: z2-analysis-toolkit
description: >-
  Use when you must PROVE a GameMaker behavior, constant, anchor, or call
  order in the z2-gm-port repo (Q:\claude_code\z2-gm-port) before porting or
  refactoring it: tracing what a spawn/draw coordinate MEANS through the
  GML create path; evaluating a hundreds-of-lines ds_grid/ds_list builder
  without hand-reading it; corroborating an anchor theory against level
  data; measuring sprite pixel extents when draw math contradicts itself;
  decoding a weird speed constant (224, 193, 251...) as 4.4 signed-byte
  math; deriving a probe's expected literal from GML instead of port
  output; or checking whether a call can be moved within the frame. Seven
  proof recipes, each with a worked, verified example from this repo.
---

# z2-analysis-toolkit — prove it, don't just port it

This repo ports ZALiA — a GameMaker Studio 1.4 (GM) Zelda II fan-game,
decompiled with UndertaleModTool into `extracted/` — to a behavior-exact
Godot 4.7 project in `godot/`. "Behavior-exact" means claims about how the
GM game works must be **proven from the decompiled GML source**
(`extracted/code/*.gml`), never guessed, never inferred from how the port
happens to behave. This skill is the toolbox of proof techniques the
project actually used, each written as a recipe with a real worked example
you can re-verify.

Jargon used throughout (defined once):

- **GML** — GameMaker Language; the decompiled scripts in
  `extracted/code/gml_Script_*.gml` (plus `gml_Object_*` event stubs).
- **4.4 fixed point** — speeds are signed bytes: value/16 px per frame,
  wrapped `& 255`. Values ≥ 128 are negative (see Recipe 5).
- **probe** — a headless behavioral test in `godot/tests/probe_*.gd`; the
  probe suite is the behavior contract for the port.
- **ds_grid / ds_list** — GM's 2D-array / list containers, built at boot
  by `init_*_data` scripts via `ds_grid_set(grid, x, y, val)`.
- **canon** — the five port-established facts in `docs/gm/README.md`
  ("Canon" section) that override any contradicting note. Cited below as
  canon #1..#5.
- **(xl, yt)** — a GM instance's top-left; `x, y` is its sprite-origin
  point (usually the centre). All hitboxes hang off (xl, yt).

Sibling boundaries: this skill owns **how to prove**. The evidence *bar*
and hypothesis lifecycle live in `z2-research-methodology`; probe policy
in `z2-validation-and-qa`; GML syntax traps in `z2-gml-reference`. See
"When NOT to use this skill" at the end.

Ground rules for every recipe: repo `extracted/` is regenerable output —
read it, never edit it. Name the exact `.gml` file for every claim
(they grep directly: `grep -rn "set_xy" extracted/code/`). If the file
you need doesn't exist, say so and stop — never fill the gap by guessing
(repo `CLAUDE.md` hard rule #2).

---

## Recipe 1 — Create-path round-trip derivation

Prove what a coordinate or anchor MEANS by symbolically tracing the
creation chain until terms cancel.

**WHEN to use**: any time you must state what a data coordinate, anchor,
or offset means — "is spawn (x, y) the top-left or the centre?", "what
point does drawX name?", "is this yoff relative to yt or y?". Mandatory
whenever something "feels off-center" or is off by exactly ww/2 or hh/2
(ww/hh = sprite width/height).

**STEPS**

1. Find the entry point that consumes the value (e.g. grep for the
   function the data table feeds: `grep -rln "GameObject_create"
   extracted/code/ | head`).
2. Collect **every assignment along the path, in execution order**, with
   `file:line` for each. Do not skip "obviously irrelevant" steps —
   the cancellation lives in the boring ones.
3. Substitute symbolically: keep variable names, not numbers. Write the
   chain as one expression.
4. Simplify and watch terms cancel. The surviving expression is the
   meaning.
5. State the result as an invariant, then corroborate it independently
   with Recipe 3 (terrain/data). A symbolic proof plus an independent
   witness is the acceptance bar for anchor claims.

**WORKED EXAMPLE — the spawn-anchor proof (canon #2)**
(full incident record + reopen conditions: **z2-failure-archaeology E1** —
this recipe keeps only the proof itself)

Question: in the spawn tables, is data (x, y) the instance's top-left or
its centre? The placement sprites are centre-origined, which suggests
centre — but suggestion is not proof. Trace the chain:

`gml_Script_GameObject_create.gml:2-3` — the args are *named* like a
top-left:

```
var _XL = argument[_arg++];
var _YT = argument[_arg++];
```

`:44-45` — stashed verbatim:

```
spawn_xl = _XL;
spawn_yt = _YT;
```

Between stash and placement, `GameObject_create_3a` (called at `:39`)
applies the placement sprite — `gml_Script_GameObject_create_3a.gml:2-5`:

```
if (!is_undefined(ds_map_find_value(g.dm_go_prop, _OBJ_NAME + "_Placement_spr")))
{
    GO_sprite_init(ds_map_find_value(g.dm_go_prop, _OBJ_NAME + "_Placement_spr"));
}
```

`GO_sprite_init` → `GO_set_sprite_index` —
`gml_Script_GO_set_sprite_index.gml:1-5` caches that sprite's origin and
dimensions:

```
sprite_index = argument0;
sprite_index_xoff = sprite_get_xoffset(sprite_index);
sprite_index_yoff = sprite_get_yoffset(sprite_index);
ww = sprite_get_width(sprite_index);
hh = sprite_get_height(sprite_index);
```

`gml_Script_GameObject_create.gml:46` — the position is set by ADDING the
origin back:

```
set_xy(id, spawn_xl + sprite_index_xoff, spawn_yt + sprite_index_yoff);
```

`gml_Script_set_xy.gml:11-14` — and set_xy SUBTRACTS it again:

```
x = argument1;
y = argument2;
xl = x - sprite_index_xoff;
yt = y - sprite_index_yoff;
```

Substitute:

```
xl = (spawn_xl + sprite_index_xoff) − sprite_index_xoff = spawn_xl = data x
yt = (spawn_yt + sprite_index_yoff) − sprite_index_yoff = spawn_yt = data y
```

The origin **round-trips and cancels**. Data (x, y) = instance TOP-LEFT,
exactly, for every data spawn — and for every spawner emit, because their
computed coordinates go through the same call (GM_ARCHITECTURE.md §1).
The placement sprite's centred origin is real, but it only decides where
`x` sits *inside* the box; it cannot move the box.

Boss caveat: bosses are the one exception to watch — `Boss_init_2b`
re-runs `set_xy` against arena geometry after a deferred sprite swap, so
their net offset needs a per-boss derivation. Horsehead is frozen at a
user-verified net offset pending the boss-anchor audit (numbers + status:
z2-failure-archaeology E1; DEFERRED.md "Boss spawn-anchor audit").

**FAILURE MODE this prevents**: the centre-anchor ruling, which inspected
only the placement sprites' centred origins and shifted every data spawn
8 px — now SUPERSEDED (full incident: z2-failure-archaeology E1). Moral:
an anchor theory must be proven by the create-path round-trip AND terrain
fit (Recipe 3) — never by sprite-origin inspection alone.

---

## Recipe 2 — Mechanical evaluation of self-referential grid builders

Never hand-read a hundreds-of-lines `ds_grid_set` builder. Evaluate it
with a small Python interpreter.

**WHEN to use**: any `init_*_data` script (or ds_list builder) longer
than ~30 lines, or any builder using local variables, `ds_grid_get`
self-references, `sprite_get_*` calls, shifts, or increments. Examples in
this repo: `gml_Script_init_body_hb_data.gml` (291 lines),
`gml_Script_init_cs_points_data.gml` (574 lines),
`gml_Script_p_init.gml` (palette lists), the `rm_data_init_*` room
tables.

**STEPS**

1. Do not transcribe by hand. Hand-reading these WILL produce
   transposition errors (GM_PORTING_PLAYBOOK.md §1).
2. Write (or extend) a ~40-line mini-interpreter: regex-match each line,
   track a variable environment, evaluate expressions with a sanitized
   `eval`. Two battle-tested reference implementations live in this repo:
   - `scripts/extract_combat.py` — `parse_grid()` (line ~88) +
     `_eval()` (line ~46): grids with self-refs, var-indexed rows,
     sprite dims, default-fill loops.
   - `scripts/extract_spawns.py` — `ev()` (line ~105) / `ev_str()`
     (line ~176) + `apply_room_dims()` (line ~26): scalar/string
     expressions, post-increment, room-dimension vars.
3. Feature checklist — every row is a real silent-drop incident from this
   repo; your evaluator must handle ALL of them or count what it skips:

   | Must handle | Or you get | Incident |
   |---|---|---|
   | `var X = e;` / `X = e;` local tracking, sequential | var-indexed rows dropped | BodyHB rows 26+ were all zeros |
   | standalone `X++;` statements | index walks stall | `_i++` row chains lost |
   | `_a++` **as a call argument** (post-increment: returns old value, then mutates) | rows silently vanish if your tokenizer splits on `+` | 160 house-door exits lost; wizard rooms unreachable (fix: `POSTINC` in extract_spawns.py `ev()`) |
   | `ds_grid_get(g, r2, c2)` self-refs, resolved against rows already computed (loop to fixpoint) | derived rows wrong/zero | BodyHB row 27 derives from row 26 |
   | `sprite_get_width/height(name)` → resolve from `extracted/meta/sprites.json` | dimension-derived cells wrong | CS/HB rows use `spr_Placement_16x32` etc. |
   | shifts `<<` `>>`, nested parens | expression rows dropped | throughout both grids |
   | boundary snaps `_a = (_a & 240) + 15` | every later entry shifts | palette LUT packed contiguously: every color from 0x0E on shifted, NES 0x30 white rendered as peach, game-wide (fix: extract_palettes.py:46-52) |
   | default-fill loops before explicit rows (replay them) | unset rows read as zeros instead of the default | body_hb default is `[2,3,13,11]` (`init_body_hb_data.gml:1-9` + HB_ADJ) |
   | assignment-form calls `_dk = data_spawn(...)` (strip the lhs) | whole calls invisible | 172 item spawns + 82 exits hidden (extract_spawns.py:248) |
   | room-dimension vars recomputed per room (`row0 = rows0 − 32`, `clmA = clms0 − 4`…) | multi-page rooms place everything at the top-left | fix: `apply_room_dims()` |
   | return `None` on anything unresolvable, and **count skips** | silent zeros — the worst outcome | the old evaluator's exact sin |

4. After evaluating: print row counts and spot-check known rows against
   an independent source (a doc table, the game on screen, a probe).
   Where possible, diff a re-extraction byte-wise against the previous
   JSON output.

Minimal interpreter shape (the real ones add the checklist features):

```python
import re
rows, syms = {}, {}
for line in open("extracted/code/gml_Script_init_body_hb_data.gml"):
    line = line.strip()
    m = re.match(r"(\w+)\+\+;", line)                     # X++;
    if m and syms.get(m.group(1)) is not None:
        syms[m.group(1)] += 1; continue
    m = re.match(r"(?:var )?(\w+) = (.+);", line)         # X = expr;
    if m and not m.group(2).startswith("ds_grid_set"):
        syms[m.group(1)] = evaluate(m.group(2), syms, rows); continue
    m = re.match(r"ds_grid_set\(dg_BODY_HB, (\w+), (\d+), (.+)\);", line)
    if m:
        row = int(m.group(1)) if m.group(1).isdigit() else syms.get(m.group(1))
        if row is not None:
            rows.setdefault(row, [0]*5)[int(m.group(2))] = evaluate(m.group(3), syms, rows)
# evaluate(): substitute names from syms / constants / sprite dims /
# ds_grid_get(...) from rows, then eval(expr, {"__builtins__": {}}, {});
# return None (and count it) if anything is unresolved.
```

**WORKED EXAMPLE A — BodyHB rows 26+ (the PC's own hitbox)**

`gml_Script_init_body_hb_data.gml:115-124` writes rows through variables,
with self-refs:

```
var _I1 = 26;
ds_grid_set(dg_BODY_HB, _I1, 0, 1 + HB_ADJ_X);
ds_grid_set(dg_BODY_HB, _I1, 1, 0 + HB_ADJ_Y);
ds_grid_set(dg_BODY_HB, _I1, 2, 13 + HB_ADJ_W);
ds_grid_set(dg_BODY_HB, _I1, 3, 29 + HB_ADJ_H);
var _I2 = _I1 + 1;
ds_grid_set(dg_BODY_HB, _I2, 0, ds_grid_get(dg_BODY_HB, _I1, 0));
ds_grid_set(dg_BODY_HB, _I2, 1, 4 + HB_ADJ_Y);
ds_grid_set(dg_BODY_HB, _I2, 2, ds_grid_get(dg_BODY_HB, _I1, 2));
ds_grid_set(dg_BODY_HB, _I2, 3, ds_grid_get(dg_BODY_HB, _I1, 3) - ds_grid_get(dg_BODY_HB, _I2, 1));
```

With `HB_ADJ_X/Y = 0, HB_ADJ_W/H = 1` (`gml_Script_g_Create.gml:256-259`):
row 26 = `[1, 0, 14, 30]`, row 27 = `[1, 4, 14, 30−4=26]`. The file then
continues via `var _I3/_I4/_I5` and later an `_i++` walk mixing
`ds_grid_get` self-refs with `sprite_get_width(spr_Placement_16x32)`
(`:285-291`), ending at row 103 = `[2, 3, 16−(2<<1)=12, 23]`. Verify all
three against the baked output:

```
python -c "import json; c=json.load(open('godot/data/combat.json')); print(c['body_hb']['26'], c['body_hb']['27'], c['body_hb']['103'])"
# -> [1, 0, 14, 30, 0] [1, 4, 14, 26, 0] [2, 3, 12, 23, 0]
```

The old (pre-rewrite) evaluator only handled digit-literal row indices:
every row ≥ 26 came out `[0,0,0,0,0]` — **including the PC's own rows**,
because `gml_Script_PC_init.gml:417-423` assigns `_a = 26;
BodyHB_IDX1 = _a++; BodyHB_IDX2 = _a++;` — Link's standing hitbox is
row 26 and his crouch is row 27. `parse_grid` in `extract_combat.py` is
the rewrite that recovered them (the same pass also recovered the
`react_proj` masks whose OR-expressions the old evaluator couldn't parse
— session log, corroborate in extract_combat.py `_eval`).

**WORKED EXAMPLE B — dg_CS_OFF (the collision-sensor point table)**

`gml_Script_init_cs_points_data.gml` (574 lines) builds each object
class's 8 collision-probe points as 16 columns of (x, y) pairs, packed
with self-refs. Row 0 (the PC), first lines:

```
ds_grid_set(dg_CS_OFF, 0, 0, 4);
ds_grid_set(dg_CS_OFF, 0, 1, 0);
ds_grid_set(dg_CS_OFF, 0, 2, 12);
ds_grid_set(dg_CS_OFF, 0, 3, ds_grid_get(dg_CS_OFF, 0, 1));
ds_grid_set(dg_CS_OFF, 0, 4, ds_grid_get(dg_CS_OFF, 0, 0));
ds_grid_set(dg_CS_OFF, 0, 5, sprite_get_height(spr_Placement_16x32));
...
```

Mechanical evaluation of row 0 yields top (4,0)(12,0), bottom
(4,32)(12,32), right (15,6)(15,26), left (1,6)(1,26) — the first row of
the evaluated table that now lives in **GM_ARCHITECTURE.md §3** (rows 0,
1, 2… 26/27, with layout `top1 top2 | btm1 btm2 | rgt1 rgt2 | lft1
lft2`). Note the full mechanical bake of this grid into JSON is still an
open extraction pass — the port hardcodes rows per class
(ARCHITECTURE.md Part IV, "Extraction tooling passes").

**FAILURE MODE this prevents**: hand-transcription transposition errors;
and the three costliest extractor silent drops in project history — the
`_a++` tokenizer mangling (160 lost door exits), the `(_a & 240) + 15`
palette-LUT shift (game-wide wrong colors), and the variable-indexed
BodyHB rows (zeroed hitboxes including the player's own).

---

## Recipe 3 — Terrain/data corroboration

Give a theory an independent witness from the level data.

**WHEN to use**: you have a theory proven (or merely plausible) from code
— an anchor, a unit, an offset — and need a second, independent line of
evidence. Mandatory companion to Recipe 1 for anchor claims. Also the
tiebreaker when two readings both "fit the code".

**STEPS**

1. Derive a **falsifiable numeric prediction** from the theory. Good
   predictions use alignment: level designers place things on tile
   boundaries, so a correct anchor makes coordinates line up with
   geometry and a wrong one makes them straddle it.
2. Pull the actual numbers from the data extracts
   (`godot/data/spawns.json`, `godot/data/rm_tile_data/…`) with a
   two-line Python read — not by eyeballing the game.
3. Check the prediction. Prefer a spot where rival theories **diverge**
   (a 16 px enemy over 16 px floor features, not a huge open room where
   ±8 px is invisible).
4. Record the corroboration next to the claim (the GM_ARCHITECTURE.md §1
   "Proof-by-terrain" line is the house pattern).

**WORKED EXAMPLE — DthMt octoroks in the floor notches**

Theory (from Recipe 1): data spawn (x, y) = top-left. Prediction: enemy
spawns should be tile-aligned as placed. Check the Death Mountain room
that triggered the user report:

```
python -c "import json; d=json.load(open('godot/data/spawns.json')); print([(s['obj'], s['x'], s['y'], s['x'] % 16) for s in d['tiles']['DthMt_006']['spawns'] if s['obj']=='Octorok01'])"
```

Result: six Octorok01 spawns at x ∈ {256, 304, 352, 656, 704, 752},
y = 176 — **every one ≡ 0 mod 16**. Under top-left anchoring, a 16 px
octorok at x = 256 occupies exactly one 16 px column (cells 256–271):
it sits cleanly in a floor notch. Under the centre-anchor reading, its
left edge would be 248 — straddling two columns, i.e. sitting half on a
floor "tooth" — which is exactly the "weird octorok placement" the user
saw in the ported centre-anchor build. The notch fit was confirmed
against the room geometry and on screen (GM_ARCHITECTURE.md §1
proof-by-terrain note; user eyeball, session log 2026-07-04).

**FAILURE MODE this prevents**: a symbolically-plausible wrong theory
surviving because nobody asked the level data — code inspection alone
kept the centre-anchor ruling alive for a whole fidelity batch, and one
modulo check against spawns.json kills it in thirty seconds (incident
record: z2-failure-archaeology E1).

---

## Recipe 4 — Pixel-extent measurement

When draw math contradicts itself, stop arguing and measure the art.

**WHEN to use**: art looks sunk/floating/offset; a sprite's canvas size
disagrees with how big the thing looks; layered composite draws
(head/torso/legs) need reconciling with hitboxes or the floor. GM sprite
canvases are routinely **oversized and slotted** — the opaque pixels
occupy only a band of the canvas — so canvas height is NOT art height.

**STEPS**

1. Locate the frames: `extracted/sprites/<spr_name>/<spr_name>_<n>.png`.
2. Measure non-transparent row/col extents per frame with PIL (snippet
   below).
3. Fetch each sprite's origin from `extracted/meta/sprites.json`
   (`OriginX/OriginY`) and any per-layer draw offsets from the object's
   draw GML.
4. Reconstruct where opaque pixels land relative to (xl, yt):
   `canvas_top = draw_point − OriginY`, then add the opaque-row band.
5. Compare against hitboxes, sensors, and the floor line. The pixels win
   every argument.

Template — adapt folder names; run from the repo root
(`Q:\claude_code\z2-gm-port`); Python 3.10 + PIL are on PATH:

```python
from PIL import Image
import glob
for folder in ["spr_Horsehead_head1", "spr_Horsehead_body1A", "spr_Boss_legs1A"]:
    for f in sorted(glob.glob(rf"extracted\sprites\{folder}\*.png")):
        im = Image.open(f).convert("RGBA")
        w, h = im.size
        px = im.load()
        rows = [y for y in range(h) if any(px[x, y][3] > 0 for x in range(w))]
        cols = [x for x in range(w) if any(px[x, y][3] > 0 for y in range(h))]
        if not rows:
            print(f, "fully transparent"); continue
        print(f"{f}: canvas {w}x{h}, opaque rows {rows[0]}-{rows[-1]}, cols {cols[0]}-{cols[-1]}")
```

**WORKED EXAMPLE — Horsehead's 48-tall slotted canvas (the knee-deep bug)**

Measured 2026-07-05 with the snippet above:

| frame | canvas | opaque rows |
|---|---|---|
| `spr_Horsehead_head1_0` (sprite 305) | 16×48 | 0–15 |
| `spr_Horsehead_body1A_0` (base sprite 306) | 16×48 | 16–31 |
| `spr_Boss_legs1A_0` (sprite 301) | 16×32 | 16–31 |

Draw chain — `gml_Script_Horsehead_draw.gml:6-9`:

```
draw_sprite_(Head_sprite, 0, drawX + Head_xoff, drawY, -1, Head_xscale);
GO_draw_sprite(sprite);
draw_sprite_(Arm_sprite, 0, drawX + Arm_xoff, drawY, -1, xScale);
draw_sprite_(Legs_sprite, 0, drawX, drawY + 8, -1, xScale);
```

`drawY = y + DRAW_YOFF + draw_yoff` (`gml_Script_update_draw_xy.gml`),
both offsets default 0 (`gml_Script_init_vars_draw_1a.gml:4-5`;
Horsehead's init2 sets neither) → drawY = y. Origins from sprites.json:
head/body (8, 24), legs (8, 16). GM's draw_sprite places the sprite's
OWN origin at the given point, and y = yt + 24 (base origin). So:

- head: canvas top = y − 24 = yt → head pixels **yt+0 .. yt+15**
- body (base): canvas top = yt → torso pixels **yt+16 .. yt+31**
- legs: canvas top = (y + 8) − 16 = yt + 16 → legs pixels
  **yt+32 .. yt+47** → feet at **yt+47**

hh comes from the base sprite: 306 is 16×48 → hh = 48
(`gml_Script_GO_set_sprite_index.gml:5`), and bosses have NO gravity
(canon #5, `Boss_update_2` never calls updateY) — Horsehead stands where
the spawn placed him, with art feet at yt+47 = floor−1
(GM_ARCHITECTURE.md §8). The port's "Horsehead knee-deep in the floor"
bug came from assuming a 32-tall body (hh = 32 → yt = spawn_y − 16
instead of − 24) — an argument the numbers could not settle until the
opaque-extent measurement showed the three 16 px bands slotting into a
48 px placement box (Hitbox VII, session log; resolution documented in
GM_ARCHITECTURE.md §1 and §8).

**FAILURE MODE this prevents**: trusting canvas dimensions as art
dimensions; reconciling contradictory draw math by picking the reading
that "looks right" instead of measuring; per-boss anchor guesswork
(every remaining boss on the old hand-tuned draw path is suspected of
the same sunk-feet drift — DEFERRED.md "Boss draw-model sweep").

---

## Recipe 5 — 4.4 byte-math derivation

Turn weird constants into px/frame facts.

**WHEN to use**: any "weird large constant" assigned to `hspd`, `vspd`,
or a gravity var (224? 193? 251?); any speed arithmetic with `& 255`;
before porting ANY movement constant. Hard rule: this math is the
gameplay — port constants verbatim, never float-ify
(`godot/core/fixed_math.gd` is the port's kernel).

**STEPS**

1. Interpret as a signed byte: if value ≥ 128, real value = value − 256.
   Anything "weirdly large" is a negative speed, not garbage.
2. Determine **which mover consumes it** — this changes the unit:
   - `updateX`/`updateY` — 4.4 fixed point: **px/frame = signed/16**
     (sub-pixel accumulator carries the low nibble).
   - `updateY2` — the PC's vertical and the Megmat family: vspd is
     **whole px/frame** (signed byte, NOT /16) with a separate
     fractional gravity accumulator (`vspd_grav += G; vspd += (vspd_grav
     > 255); vspd_grav &= 255` — gravity adds are /256 px/f² ramps).
3. Keep `& 255` wraps in any derived arithmetic; check idioms like
   `vspd < 128` (= "is rising" sign test) and `x & 255 < N`
   (= screen-band check), which only make sense in byte-land.
4. Cross-check your derivation against the two pinned references below
   before relying on it.

Worked illustrations (the full byte→px/f reference table — 16/24/8/224/
240/193/252/251/254 with their in-game sites — is owned by
**z2-gml-reference §5.1**; one home, do not fork it here):

- `224` → signed −32 → **−2 px/f** on a 4.4 mover (the classic upward vspd).
- `193` → signed −63 → **−63/16 = −3.9375 px/f** — the Bago leap; the GML
  is literally `VSPD1 = 192 + vspd_grav` with `vspd_grav = 1`
  (`gml_Script_Bago_init2.gml:21-23`).
- `252` → signed −4 → **−4 px/f whole-px** (`VSPD_JUMP1`, PC jump — an
  updateY2 mover, NOT /16).

The step-2 distinction is load-bearing: `VSPD_JUMP1 = 252` is −4 px/f
because the PC's vertical is whole-px (`updateY2`) — dividing by 16
there would be as wrong as not dividing on the 4.4 side.

Cross-check references:

- `godot/tests/probe_services.gd:60-72` — the FixedMath known vectors:
  `step_44(16,0) == [1,0]`; `step_44(8,·)` carries 0.5 via the sub
  accumulator; `step_44(224,0) == [-2,0]`; `step_44(193,0) == [-4,16]`
  (−63/16: −4 whole px plus 1/16 carried).
- `docs/gm/GLOBALS_CONSTANTS.md §3.4` — the full re-derived PC movement
  table in canon units (horizontal 4.4, vertical whole-px, gravity /256
  ramps), citing `gml_Script_PC_init.gml:339-405`.

**FAILURE MODE this prevents**: dismissing negative speeds as garbage or
typos; and the **rejected "8.8 fixed point" claim** — an early ledger
entry glossed the math as 8.8; it is 4.4 signed byte (canon #1), and the
rejection is recorded in the `docs/gm/README.md` discrepancy ledger and
restated in GLOBALS_CONSTANTS §3.4 ("The earlier '8.8 fixed point' gloss
is wrong"). Do not re-litigate; do not float-ify.

---

## Recipe 6 — Probe-literal derivation

Every probe's expected value is computed from the GML — never from the
port's output.

**WHEN to use**: writing a new probe assert; changing an existing
expected literal; reviewing a probe diff. This is the user-confirmed
load-bearing rule of the whole project: **changing a probe's expected
literal requires a GML derivation/citation — "the port now outputs X" is
never a justification.** (Policy home: `z2-validation-and-qa`; this
recipe is the how.)

**STEPS**

1. Locate the GM formula in `extracted/code/` and name the file.
2. Compute the literal by hand or with a throwaway Python line — from
   GML inputs only. Show the arithmetic.
3. Write the assert with a citation comment naming the GML file (the
   house style in the probes).
4. If the port disagrees with the derivation, the port is wrong — or
   your derivation is. Resolve by re-reading the GML, never by adopting
   the port's number.

**WORKED EXAMPLE — the stand-stab sword box**

GM inputs: `gml_Script_PC_init.gml:476-477` — `SwordHB_W = 14 +
g.HB_ADJ_W` (= 15), `SwordHB_H = 3 + g.HB_ADJ_H` (= 4).
Formula: `gml_Script_PC_update_sword_hb.gml:3-8`:

```
var _DIST1 = 8;
SwordHB_w_ = SwordHB_w >> 1;                                  // 15>>1 = 7
if (attack_bits & 3)                                          // stand/crouch stab
{
    SwordHB_xoff = ((_DIST1 + SwordHB_w_) * x_scale_prev) - SwordHB_w_;
}
```

and `:32, :36`: `SwordHB_yoff = 7` (stabs), `SwordHB_x = viewXL() +
view_xl_dist + SwordHB_xoff` where `view_xl_dist = x − viewXL()` — i.e.
**SwordHB_x = x + xoff, anchored at Link's centre-origined x = xl + 8**
(GM_ARCHITECTURE.md §5, canon #3).

Derive, facing right (`x_scale_prev = 1`), at xl = 100, yt = 100:

```
xoff = (8 + 7)·1 − 7 = 8
SwordHB_x = (100 + 8) + 8 = 116;  SwordHB_y = 100 + 7 = 107
box = (116, 107, 15, 4)
```

Facing left (`x_scale_prev = −1` — note GML truthiness is `> 0.5`, so
`if (x_scale_prev)` elsewhere in this function is a FACING test, but the
arithmetic here uses the numeric −1): `xoff = −15 − 7 = −22` →
box = (86, 107, 15, 4). These exact literals, with the derivation
comment, are `godot/tests/probe_player.gd:542-560`:

```
# --- exact sword geometry (PC_update_sword_hb.gml), facing right at xl=100
# yt=100. GM anchors at the CENTRE (xl+8): stand-right = [xl+16, xl+31]
...
check(sg.sword_box() == Rect2(116, 107, 15, 4), "stand box == (116,107,15,4) ...")
```

**THE INCIDENT this recipe exists because of** (full record:
z2-validation-and-qa §2): the original sword-box probe literals were
computed **from the port's own (buggy) math** and passed for weeks while
every stab skewed 8 px. An assert that encodes the implementation's own
answer doesn't test the implementation — it pins the bug in place.

**FAILURE MODE this prevents**: self-referential green — probes that can
never catch the class of bug they were written for.

---

## Recipe 7 — Frame-order / protocol tracing

When order matters more than values, trace the per-frame protocol before
touching anything.

**WHEN to use**: moving or batching calls in the tick; refactoring
"messy" sequences into "clean" passes; anything touching riders,
pushback, camera follow, combat resolution, snapshots, or counters. If
your change reorders work within a frame, values can all stay correct
while the game changes.

**STEPS**

1. Write out the per-frame call order from the spine doc:
   `docs/gm/ENGINE_SPINE.md §2.2-2.3` — `g_Step` (16 numbered steps) →
   `g_Step_A1` (bookkeeping, runs even in menus) → `g_Step_A2` (the
   simulation, a 19-row numbered table transcribed from
   `gml_Script_g_Step_A2.gml`). For corners the doc doesn't cover, read
   the GML itself and number the calls.
2. Mark the **snapshot points** — where state is latched for later
   consumers. In A2: `x/y_change1` is snapshotted at **#8** (right after
   the player brain, #7) and `x/y_change2` at **#13** (right after the
   enemy/object pump, #12). change1 = what the PC did to itself;
   change2 = what the world did to the PC.
3. Derive the ordering constraints as explicit statements: "platforms
   (#5) move BEFORE the PC (#7)"; "camera (#9) reads the PC's own move,
   then runs AGAIN (#14) only if enemies moved him"; "riders are carried
   via `x/y_change_prev = change1 + change2`, set in A1 the NEXT frame".
4. Check the port's tick against the same numbering. A refactor may only
   reorder if you can prove no consumer distinguishes the orders — and
   the probes are the proof, so when in doubt, don't.

**WORKED EXAMPLE A — the in-tick combat ruling**

GM resolves sword-vs-body combat **inside each enemy's update**: the
object pump (`gml_Script_update_GameObjectMgr.gml`, A2 #12) runs slots
interleaved — gob1[0], goc1[0], gob1[1], goc1[1], … (ENGINE_SPINE §2.4)
— and each enemy's step script ends with its own collide/damage tail.
A "clean" rewrite instinct says: batch combat into a post-tick resolver
pass. That would reorder multi-enemy frames (enemy B would see the world
before enemy A's hit landed, instead of after) and break probe
exactness. The rewrite therefore deduplicated the tail **in-tick**
(`GameObj.combat_tail`) and documented the ruling: "Deliberately NOT a
post-tick resolver pass: probes (and GM) resolve combat inside each
enemy's update, and reordering would break exactness" (ARCHITECTURE.md
§III.6, migration step 4) — reinforced by §III.3's determinism note
(combat resolution stays a synchronous per-frame pass, not Godot Area2D,
whose ordering is frame-nondeterministic).

**WORKED EXAMPLE B — the rider protocol snapshots**

Platforms move before the PC (A2 #5 vs #7); the PC's own displacement is
latched at #8, the world-caused displacement at #13; next frame,
`g_Step_A1` computes `x/y_change_prev = change1 + change2` and zeroes
the accumulators — platforms and elevators read `_prev` to carry their
riders (ENGINE_SPINE §2.3). The Player-FSM migration checklist pins the
consequence: "`x_change1/x_change2` snapshots happen OUTSIDE the PC
(g_Step_A2 #8/#13) — rider/pushback accounting is frame-order dependent"
(`docs/gm/PLAYER_AI.md §1.4` item 5). Moving those snapshots inside a
player state — however tidy — silently breaks riding and pushback.

**FAILURE MODE this prevents**: "clean" refactors that keep every value
and function identical but silently reorder gameplay — the class of bug
no unit-level check catches and every full-frame probe eventually does,
long after the cause is buried.

---

## Which recipe when

| Your question sounds like… | Use |
|---|---|
| "What does this coordinate/anchor/offset MEAN?" | **1**, then corroborate with **3** |
| "What does this 300-line `init_*_data` builder produce?" | **2** |
| "Is my anchor/unit theory actually right?" | **3** (+ user eyeball for on-screen claims) |
| "Why does the art look wrong (sunk / floating / offset)?" | **4** (then **1** if it's the placement, not the art) |
| "What is this constant? (224? 193? weird large speed?)" | **5** |
| "What should this probe expect?" / "May I change this literal?" | **6** |
| "Can I move/batch/reorder this call in the tick?" | **7** |
| "Data and screen disagree" | **1** + **4** (placement vs art), tiebreak with **3** |
| "Two readings both fit the code" | **3** — find where they diverge numerically |

Escalation pattern that closed the hardest bugs here: symbolic proof
(1/5/7) → mechanical evaluation (2) → independent witness (3/4) → pin it
in a probe with a derived literal (6).

## When NOT to use this skill

- **Evidence bar, hypothesis lifecycle, when a result is "accepted" vs
  DEFERRED vs SUPERSEDED** → `z2-research-methodology` (this skill gives
  the proof techniques; that one says how much proof is enough and what
  to do with it).
- **GML syntax and runtime semantics** (truthiness `> 0.5`, `isVal`,
  id spaces, `g/f/p` globals, navigating `extracted/`) →
  `z2-gml-reference`.
- **Probe inventory, pass/fail policy, add-a-probe checklist** →
  `z2-validation-and-qa` (owns the literals-from-GML *rule*; Recipe 6
  here is the *derivation how-to*).
- **Running probes headlessly / interpreting probe output / tooling
  that executes Godot** → `z2-diagnostics-and-tooling`.
- **Triage of a live bug from a symptom** → `z2-debugging-playbook`
  (it will route you back here for the proof step).
- **What already went wrong and is settled** → `z2-failure-archaeology`
  (don't re-fight the anchor saga; cite it).
- **Whether your change is even allowed / which gates apply** →
  `z2-change-control`.

## Provenance and maintenance

Written 2026-07-05. Every GML quote, extractor line anchor, JSON value,
and pixel measurement above was re-verified against the repo on that
date. Narratives labeled "session log" describe how a fact was found;
their end states are in the named repo files. Re-verify volatile facts
before relying on them (run from `Q:\claude_code\z2-gm-port`):

- Round-trip chain lines:
  `grep -n "argument\[_arg++\]\|spawn_xl\|set_xy" extracted/code/gml_Script_GameObject_create.gml`
  and `grep -n "xl = x" extracted/code/gml_Script_set_xy.gml`
- Placement-sprite application:
  `grep -n "_Placement_spr" extracted/code/gml_Script_GameObject_create_3a.gml`
- Mini-interpreter anchors: `grep -n "def parse_grid\|def _eval" scripts/extract_combat.py`
  · `grep -n "POSTINC\|def apply_room_dims" scripts/extract_spawns.py`
  · `grep -n "240) + 15" scripts/extract_palettes.py extracted/code/gml_Script_p_init.gml`
- BodyHB rows 26/27/103:
  `python -c "import json; c=json.load(open('godot/data/combat.json')); print(c['body_hb']['26'], c['body_hb']['27'], c['body_hb']['103'])"`
  and `sed -n '115,124p' extracted/code/gml_Script_init_body_hb_data.gml`
- PC hitbox row indices: `sed -n '417,423p' extracted/code/gml_Script_PC_init.gml`
- DthMt octorok alignment: the python one-liner in Recipe 3.
- Horsehead extents: rerun the Recipe 4 snippet; draw offsets:
  `sed -n '6,9p' extracted/code/gml_Script_Horsehead_draw.gml`
- FixedMath vectors: `grep -n "step_44" godot/tests/probe_services.gd`
- Sword literals + citation comment: `sed -n '542,560p' godot/tests/probe_player.gd`
  and `sed -n '1,40p' extracted/code/gml_Script_PC_update_sword_hb.gml`
- Frame order: `docs/gm/ENGINE_SPINE.md` §2.2–2.4 (A2 table);
  in-tick ruling: `grep -n "post-tick" ARCHITECTURE.md`
- Evaluated CS table: `GM_ARCHITECTURE.md` §3; canon list:
  `docs/gm/README.md` "Canon"; movement constants:
  `docs/gm/GLOBALS_CONSTANTS.md` §3.4.

If any of these drift (re-extraction, doc renumbering, probe renames),
update the affected recipe's citations — the recipes themselves are
method, and stable.

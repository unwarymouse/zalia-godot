# GameMaker → Godot porting playbook

Field-tested advice from ~16 sessions porting ZALiA (GM Studio 1.4, decompiled
via UndertaleModTool) to Godot 4.7 with behavior-exact fidelity. Written as a
handoff for any model/engineer continuing this work. Companions:
[GM_ARCHITECTURE.md](GM_ARCHITECTURE.md) (the game's mechanics),
[ARCHITECTURE.md](ARCHITECTURE.md) (target design + migration),
[DEFERRED.md](DEFERRED.md) (known gaps).

## 1. Reading decompiled GML

**Data first, code second.** Most behavior lives in boot-time registries, not
update scripts. Read `GameObjectData_Create` (per-object props + script
bindings), the `rm_data_init_*` room tables, and the `init_*_data` grid
builders before any AI script. An enemy's update script is usually 30 lines
interpreting 15 table values.

**Resolve the two id spaces or you will mis-bind everything:**
- Script ids in `data_go_scr(...)` → names via `extracted/meta/scripts_index.json`.
- Numeric sprite ids are RESOURCE-ORDER indices → names via
  `extracted/meta/sprites_order.txt`. An alphabetized sprite dump destroys the
  mapping (this burned us: `SpBaA` "BagoSpawner" was emitting Bots for weeks).
- Object ids → `extracted/meta/objects_order.txt`. Never assume a name from
  the prefix — `SpBaA` is the *Bago* spawner, `MoblB` is "Grunt".

**GML language traps (each one produced a real bug here):**
- Truthiness is `> 0.5`. With `xScale ∈ {1, −1}`, `if (x_scale_prev)` is a
  *facing test* (−1 is falsy) while the arithmetic in the same expression
  uses the numeric −1. Truthiness branches on ±1 vars are never dead code.
- `isVal(x, a, b, …)` = equality-with-ANY argument, not a range.
- Speeds are signed bytes in **4.4 fixed point**: value/16 px per frame,
  `& 255` wraps. 224 = −2 px/f, 193 = −63/16, 240 = −1. Any "weird large
  constant" assigned to hspd/vspd is a negative speed.
- `sign_(0)` returns −1 (custom helper); `dir8b(b)` returns 1/2, not ±1.
- List/grid builders use boundary snaps like `_a = (_a & 240) + 15` — miss
  one and an entire 256-entry LUT shifts (this corrupted every palette once).
- `_a++` appears as a standalone argument (`data_exit(_a++, …)`); a naive
  tokenizer that splits on `+` silently drops those rows (lost 160 door
  exits once).
- Arguments are evaluated from RIGHT to LEFT: in `f(irandom(3), irandom(9))` the
  `irandom(9)` rolls first. Operators go left to right.
- `choose` takes one number from the engine's generator, `irandom` two. Port each roll
  with the call GM uses (`GmEngineRng`), or every later roll of that seed differs.
- `x_prev`-style vars are previous-frame values; `& 255` on coordinates is a
  screen-band check, not a typo.

**The coordinate model is the #1 source of "feels off" bugs.** GM instance
(x, y) = the base sprite's ORIGIN, which is almost always the centre; `ww/hh`
come FROM the sprite (`data_go_prop1` arg 3 — Horsehead's is 16×48, so his
yt = spawn_y − 24, not −16). All hitboxes, sensors, and spawn coordinates
hang off this. Three separate user-reported bugs ("hitboxes biased right",
"enemies spawn shifted", "boss knee-deep in floor") were all anchor
mistranslations, each off by exactly ww/2 or hh/2. When something feels
off-center, audit anchors before anything else.

**Verify with pixels when draw math contradicts itself.** Sprite canvases are
oversized and slotted (Horsehead's 48-tall frames: head pixels rows 0-15,
torso 16-31, legs elsewhere). Measure non-transparent extents with PIL
instead of arguing with the numbers.

**Read the whole lifecycle together.** `init1/init2/update/udp/draw/end` are
one machine: `udp` selects poses, `draw` is layer order (composite multi-
sprite draws are the norm), `init2` overrides data-table values, and
`GameObject_create` applies its palette ARG **after** init2 (override order
matters — spawner-fed Bagos are red, placed ones blue).

**Evaluate self-referential grid builders mechanically.** `init_cs_points_data`
etc. are hundreds of `ds_grid_set(g, c, r, ds_grid_get(g, c2, r2) + …)` lines
with local vars and `sprite_get_*` calls. Write a 40-line Python
mini-interpreter (regex substitution + `eval` with a var env) rather than
hand-reading; hand-reading these WILL produce transposition errors.

**Know the global split:** `g` = runtime state (counters, grids, pools),
`f` = the save file (quests, items, levels), `p` = presentation constants.
`g.counter1` is the global frame counter behind every `& mask` cadence;
`timer_b` is a 21-frame slow clock — some durations (PC iframes = 4) are in
timer_b UNITS, not frames. Misreading that one caused a stun-lock bug.

## 2. Implementing in Godot

**Never float-ify the byte math.** The 4.4 arithmetic with wraparound IS the
gameplay. Port speed constants verbatim; use one shared stepper with
sub-pixel accumulators (`core/fixed_math.gd`); keep `& 255` everywhere.
Distances/cadences (`counter & 127`, dist 248, despawn 592) are exact.

**Port the draw model, not the sprites.** GM draws at the centre anchor
minus the sprite's own origin, mirrored ABOUT THE ANCHOR with
xScale = facing (unflipped art faces right). Godot's default top-left
draw + naive flip slides wide art off hitboxes and reverses facing. One
`draw_gm(tex, flip, off)` helper reading a sprite-origin manifest fixes the
entire cast. Depth: GM tile slots ±128..±272 = 8 background + 8 FOREGROUND
layers (FG draws OVER sprites); keep one explicit z ladder.

**Godot 4 landmines (each verified the hard way here):**
- Under `godot -s <script>` (custom SceneTree — our probe harness), project
  autoloads are neither instanced NOR compilable: a bare autoload identifier
  is a PARSE error in any script the probe loads. Bridge with a `class_name`
  static locator + an installer the probes call.
- Nodes added during `SceneTree._init` are not yet in-tree: group queries
  return nothing and `_enter_tree` doesn't fire — do registration in `_init`,
  group-dependent tests in a deferred call.
- New `class_name` files need `godot --headless --import` before any
  headless run sees them.
- Packed arrays share by REFERENCE in Godot 4 (no 3.x COW) — shared mutable
  grids across actors are safe. Pin assumptions like this with a probe.
- `x == [...] as Array[T]` parses as `(x == [...]) as Array[T]` — compare
  element-wise in tests.
- `Engine.get_physics_frames()` never advances under manual-tick probes —
  use per-instance counters.
- GDScript cannot infer types from untyped-array indexing or Variant fields
  — annotate at boundaries; JSON numbers are floats and `in`/`has` compare
  strictly (`32 in [32.0]` is false) — coerce to packed arrays at load.
- Godot instances wedge: a hung headless process burns CPU forever and
  starves later runs. Background long probes, check process CPU-time when
  something stalls, and `Stop-Process -Name 'Godot*'` after each batch.

## 3. Verification discipline (this is what makes fidelity possible)

**Behavioral probes before/with every mechanic.** Headless SceneTree scripts:
fixed seed, manual `tick()` loops, a real map runway, assertions with exact
values. ~250 checks across six probes are why a full rewrite is possible at
all — they are the behavior contract.

**Derive expected values from the GML, never from the port's output.** Our
sword-box probe literals were computed from the port's (buggy) math and
passed for weeks while the anchor was 8px off. An assert that encodes the
implementation's own answer pins bugs in place.

**Repro first for feel bugs.** "Geldarm won't scrunch" became a one-frame
probe repro before the fix; that repro then caught two later regressions.

**Full regression + a live soak after every batch**, no exceptions — plus
`--play` scene soaks with the real spawn pipeline. Screenshots don't work
headless in this environment; end every batch by telling the user exactly
what to eyeball in-game.

**When GM data fights playability, choose deliberately and write it down.**
Example: applying `react_sword` masks verbatim would make three enemies
unkillable until FIRE/THUNDER spells exist — deviation documented in
DEFERRED.md with the restore condition. Preserved quirks (the SwordHB screen-
band exploit) are canon: keep them, comment them.

## 4. Process shape that worked

1. **Extract, don't transcribe**: Python extractors bake GML tables to JSON
   (deterministic, re-runnable, diffable). Code reads typed data.
2. **Plan-doc per batch** (root causes from GML → phases → verification),
   then implement all phases, then probe + regression + user visual pass.
3. **Document as you decode**: GM_ARCHITECTURE.md grows with every dig;
   memory entries per batch; a deferred list for every conscious gap.
4. **Refactor strangler-fig style** with probes green at every step —
   services → kernel → world → components (ARCHITECTURE.md §III.6).
5. **When the user reports feel, believe the specific symptom**: "biased
   right", "half a block", "knee-deep" each pointed at exact constants.

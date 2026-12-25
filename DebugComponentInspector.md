# Debug Component Inspector — implementation plan

A dev tool (two parts) to tighten the *visual-defect → exact-fix* loop for the
ZALiA→Godot port. Today the loop is: I guess a number, you eyeball it, you
correct it (the elevator "+2" round-trip). The goal is to let you produce an
**exact, machine-readable correction** so a fix lands in one shot.

Status: **plan only** (2026-07-08). Nothing here is built yet. Research grounded
in a 4-agent survey of the draw code, debug infra, and asset/palette pipeline;
file:line anchors are from that survey.

---

## 0. The core reframe: two failure modes, two tools

Visual defects in this port split into two kinds, and **one tool cannot fix
both**:

1. **Placement defects** — a component sprite is drawn at the wrong offset
   (arm/weapon relative to body, chain column, boss mace, pedestal gap). Fixable
   by nudging a `Vector2`. → **Part A: in-engine Component Inspector.**
2. **Asset/data defects** — wrong sprite variant, missing color channel, wrong
   frame pairing, wrong palette token. *Not* an offset you can nudge. This is
   the class that bit us with the Geldarm (the port used the non-`_WRB` sprite,
   which has no red channel, so the palette's main color never rendered). →
   **Part B: Python Asset Differ.**

Build both; they cover disjoint failure modes and neither alone is enough.

### Non-goals (scope guardrails)
- **Not a pixel editor.** Editing art is Aseprite (you build it from source).
  This tool edits *offsets and data*, never pixels.
- **Not a source rewriter.** It writes tuned deltas to a JSON handoff; applying
  them to the code is a deliberate, reviewed step (see §A.7).
- **Not a physics/AI tuner.** Only *draw placement* offsets are in scope.

---

## 1. Findings that shape the design (with citations)

These four facts came out of the survey and each one constrains the plan.

| # | Finding | Where | Consequence |
|---|---|---|---|
| F1 | **The Moblin's spear is painted INTO its monolithic sprite** (`spr_Moblin_High_DrawA`); there is no separate weapon component. | `enemy_walker.gd:164-165,493` | The headline "moblin not holding spear" case is **not** an offset nudge — it's a sprite-origin / art fix. Retarget the demo to IronKnuckle/Grunt/Stalfos, which *do* have separate arm/weapon components. |
| F2 | Offsets live in **5 incompatible substrates**: inline literal, shared named const, computed-from-facing/state expression, `SpriteMeta` origin JSON, and physics/animation. | see §A.2 | A generic engine that *finds and rewrites the source* is infeasible. Use a runtime **override layer** instead; commit-to-source is manual/per-substrate. |
| F3 | **Co-registered atlas/layer stacks** (Link sword/body/shield share one `dst`; Ganon horns/face/eyes all at `(0,0)`) have **no code offset** to move sub-layers independently. | `player.gd:1049-1052`, `boss_ganon.gd:130-138`, `boss_shadowlonk.gd:157-159` | Those sub-layers must be surfaced as **locked** (relative placement is in the art); the only knobs are the shared frame offset or Aseprite. |
| F4 | **Player/enemy input is POLLED** (`Input.is_physical_key_pressed`), not event-driven; arrow keys are the d-pad. | `game_input.gd:38-76`, called `main.gd:638,675` | Arrow-key nudging can't "consume" the arrows to stop Link. The mechanism is to **freeze the sim** (reuse the existing `sim_frozen` early-return at `main.gd:684-685`), which holds a stable pose; then read arrows edge-detected. |

Two more that bite specific objects:
- **Hitbox coupling**: Horsehead's mace draw offset and its mace *hitbox* are the
  same `±16*facing` literal in two places (draw `boss_horsehead.gd:193`, hitbox
  `:127`). Nudging the draw alone silently desyncs combat. The adapter must
  nudge both or refuse.
- **Raw-`draw_texture` bypass**: Geldarm segments/head, Gellzem eyes, Stalfos
  chain draw in plain local coords, *not* through `draw_gm`
  (`enemy_emplace.gd:572-589`, `enemy_jumper.gd:444-446`). An override injected
  only at `draw_gm` would be blind to them; they need per-call-site injection.

---

## 2. Part A — In-engine Component Inspector

### A.1 What ~80% already exists (reuse verbatim)
From the debug-infra survey (`debug_menu.gd`, `main.gd`):
- **Pick + selection**: `Main.debug_pick_at` (priority link>enemy>npc>object>
  terrain, `main.gd:3006-3025`) returning `{kind,node}`; `_selection` array
  capped at 3 (`debug_menu.gd:34,159-161`); `CLR` pop (`:135-138`).
- **Magenta highlight**: `HitboxOverlay` inner class, world-space z=100, redraws
  every physics frame even while frozen (`main.gd:20-64`).
- **Per-frame info panel**: `_refresh_info` → `debug_object_info` → 3-col grid
  (`debug_menu.gd:182-201`, `main.gd:3030-3063`).
- **JSON write path + coord mapping**: `_take_screenshot`/`_dump_debug_state`
  write to `screenshots/`, with `debug_mouse.screen` (overlay-local) and
  `.area` (`cam.get_global_mouse_position()`) (`main.gd:3072-3094,3144-3249`).
- **The freeze gate**: `_tick_side_scroll` early-returns on
  `MenuDirector.sim_frozen()` *before* `player.tick()` and every enemy tick
  (`main.gd:684-685`); DebugMenu `_process` + overlay redraw keep running while
  frozen.

### A.2 The offset-override layer (the heart of Part A)
Because of F2, we never edit the base value. Instead every tunable draw call
gains a runtime override that is *added* to whatever it already computes.

Add to `GameObj` (and the 3 Node2D bosses that don't extend it):
```gdscript
# runtime-only; keyed component_name -> key_value -> delta
var _off_overrides: Dictionary = {}
func off_override(name: String, key := "") -> Vector2:
    return _off_overrides.get(name, {}).get(key, Vector2.ZERO)
func set_off_override(name: String, key: String, delta: Vector2) -> void:
    _off_overrides.get_or_add(name, {})[key] = delta
    queue_redraw()
```
Then at each **tunable** draw call site, add the override. Two injection styles:
- Through `draw_gm` — pass a component name so it can add the override itself:
  `draw_gm(tex, flip, off, name, key)` → inside, `off += off_override(name,key)`
  (`game_obj.gd:132-148`). Default `name==""` → no override (single-sprite
  enemies unaffected).
- At raw `draw_texture` sites (Geldarm/Gellzem/Stalfos, direct-draw bosses) —
  add `+ off_override(name, key)` inline.

Only the **bounded set of tunable composites** needs touching (~10 call sites):
IronKnuckle arm, Grunt spears, Stalfos arm, Aruroda head, Geldarm segment
pitch/eye spacing, Horsehead head/mace/legs, elevator chain/gear/plate consts,
and the flat-literal bosses (Rebonack, Thunderbird base, Helmethead body). This
is additive and low-risk — behavior is identical when the override is zero.

### A.3 The per-object adapter (thin, ~5–10 lines each)
The tool must not know *where* an offset is stored. Each inspectable object
exposes its component list and which offsets are live:
```gdscript
# returns [{name, offset:Vector2, tunable:bool, key_axis:String, key:String,
#           locked_reason:String}]  (key_axis ∈ none|pose|state|facing|frame)
func inspect_components() -> Array
```
The adapter encodes the family knowledge the survey uncovered:
- **IronKnuckle** — `[{name:"arm", tunable, key_axis:"facing×highlow×phase",
  key:<current cell of IRKN_ARM_XOFF>}]` — the ideal first target: the offsets
  are already a named indexed table (`enemy_walker.gd:30-35,534-543`).
- **Grunt** — two spear halves, `key_axis:"pose(poke)×facing"`
  (`enemy_walker.gd:556-559`).
- **Stalfos** — arm exists only in `behavior==2`; `key_axis:"pose×facing"`
  (`enemy_jumper.gd:447-448`).
- **Aruroda** — head, `key_axis:"facing"` (`enemy_emplace.gd:599`).
- **Horsehead** — head/mace/legs; **mace flagged hitbox-coupled**
  (`boss_horsehead.gd:190-195` + hitbox `:127`).
- **Elevator** — chain/gear/plate; note a const nudge moves *multiple* draws
  (both chain columns, all gears) — `elevator.gd:HALF_W/PLATE_OFF/CHAIN_XOFF`.
- **Single-sprite enemies (incl. Moblin)** — one `"body"` component,
  `tunable:false` for `off`, but nudgeable via the **origin mode** (§A.6).
- **Atlas stacks (Player/Ganon/ShadowLonk)** — sub-layers `tunable:false,
  locked_reason:"co-registered atlas — edit art or shared frame offset"`.
- **Physics layers (Helmethead heads, Gooma flail, Barba segments, Thunderbird
  wings)** — hidden or `tunable:false, locked_reason:"physics/animation"`.

Smallest common shape both draw surveys agreed on:
`{name, get_offset(key)->Vector2, set_override(key, Vector2), tunable, key_axis}`
with object-level flip applied by the overlay.

### A.4 Selection → component sub-selection
Reuse `debug_pick_at` to pick the object; **new**: a sub-selector (e.g. `[` / `]`
or the INS list) cycles the picked object's `inspect_components()`, highlighting
the active component. The current `key_axis`/`key` is shown so you know which
pose/facing cell you're editing (F2 keyed-offset hazard).

### A.5 Freeze + arrow nudge
Per F4:
1. Entering inspect mode sets an `inspect_frozen` flag; `_tick_side_scroll`
   early-returns on it at the same spot as `sim_frozen` (`main.gd:684`), holding
   the pose. (Optionally force a specific pose/facing so the keyed cell is
   stable.)
2. Arrow keys read **edge-detected** in `DebugMenu._process` (or a Main handler
   gated by the flag); each press calls `sel_obj.set_off_override(name, key,
   delta ± (1,0)/(0,1))`. Overlay + info panel update live.
3. A modifier (Shift) = ×8 step for coarse moves.

### A.6 Origin mode (the Moblin/single-sprite case, F1)
For monolithic sprites the only knob is the `SpriteMeta` origin
(`sprites_meta.json`, read at `game_obj.gd:137-142`). Origin mode nudges
`[w,h,ox,oy]` for the selected sprite. Caveat: this moves the sprite **relative
to its hitbox/anchor**, so it's the right fix for "art sits wrong on the body"
but it shifts the *whole* sprite, not a sub-part. `sprites_meta.json` is clean
JSON, so this mode's export can be applied directly (unlike source consts).

### A.7 Export (the actual deliverable)
An INS action (like CLR) writes a JSON to `tuning/` mirroring the existing write
path (`main.gd:3082-3090`). Schema — designed so I can apply it without guessing:
```json
{
  "scene": "PalcA_016",
  "object": {"script": "enemy_walker.gd", "obj_name": "IrKnA", "kind": "IRONKNUCKLE"},
  "component": "arm",
  "mode": "offset_override",          // or "sprite_origin"
  "key_axis": "facing×highlow×phase",
  "key": "L/high/stab",
  "base_offset": [12, 0],
  "tuned_offset": [15, -1],
  "delta": [3, -1],
  "source_hint": "enemy_walker.gd:30-35 IRKN_ARM_XOFF[row][col]",  // where to commit
  "coupled": []                        // e.g. ["hitbox @ boss_horsehead.gd:127"]
}
```
**Commit-to-source** is deliberately separate (F2): `sprite_origin` → apply to
`sprites_meta.json` (or re-bake); `offset_override` → I edit the named const /
inline literal at `source_hint`; `coupled` entries warn me to update the hitbox
too. A later helper could auto-apply the `sprites_meta.json` class; the source
consts stay manual/reviewed.

### A.8 "View under different scenes" (bundled into Part A)
Because `apply_mob_palette` is driven by two statics + one arg + a remembered
token, re-skinning **one** live object needs no room reload. A `SCENE` action
cycles a scene name and runs (from the pipeline survey):
```gdscript
GameObj.dungeon_scene = S.begins_with("Palc")
var dc := int(Palette.dark_db().get("scene_dark", {}).get(S, -1))
GameObj.room_dark_level = (B if (dc >= 0 and B < 2) else -1)   # B: 2 lit / 1,0 dark
obj.apply_mob_palette(obj._mob_idx, GameObj.dungeon_scene)      # or a literal token
RenderingServer.set_default_clear_color(Color(scene_backdrop.get(S, "#010101")))
```
Full tile-context needs a built scene; a floating object needs only the first
three lines. Lets you confirm an enemy reads correctly under field vs dungeon vs
each dark class — the exact check that would have flagged the Geldarm.

---

## 3. Part B — Python Asset Differ (standalone)

Decoupled, batch, no engine. Catches the asset/data failure mode (§0.2). PySide6
GUI (side-by-side GM-source vs port, channel readout, palette-applied preview) or
a CLI that emits a report; start with the CLI, add the GUI if useful.

**Data map** (from the pipeline survey):
- GM source: `ZALiA-src/sprites/images/<S>_0.png` (+ `<S>.sprite.gmx` for
  `xorig/yorigin/bbox/width/height`).
- Extracted (identical frames): `extracted/sprites/<S>/<S>_0.png`.
- Port copy: `godot/assets/enemies/<S>_0.png` (byte-copy via
  `extract_enemies.py:251-253`).
- Rows: `godot/data/enemies.json` (`spr_a/spr_b/pal/h` + `ver_stats` pal
  overrides); mob palette rows `godot/data/palettes.json` `mob_field/mob_dungeon`
  (4-color, `[slot0←W, slot1←R, slot2←B, slot3←G]`); dark rows
  `dark_palettes.json`. Shader tolerance `0.008` (near-exact),
  `palette.gd:11-32`.

**The 8 checks** (iterate `enemies.json`, resolve `pal`+`ver_stats`, each frame):
1. **Existence + frame count** — port and GM PNG both exist; warn (don't fail) if
   `spr_a==spr_b` (some legit single-frame enemies).
2. **Port≡GM pixel identity** — port copy must be pixel-identical to the GM
   source; any diff = stale/wrong copy.
3. **Channel presence (the core Geldarm catcher)** — classify opaque pixels vs
   the 4 mob base colors {W `#FFFFFF`, R `#FF0000`, B `#0000FF`, G `#00FF00`}
   within ±2/255. **Flag if a channel is absent while its palette slot maps to a
   non-black color** (e.g. RED absent but slot1 is a real color → main color can
   never render).
4. **Pass-through pixels** — opaque pixels near *none* of the 8 base colors →
   they render as raw authored hex (wrong-variant / final-colors art smell).
5. **`_WRB` sibling availability** — if a `_WRB` sibling exists in the GM source
   but the port uses the non-WRB name, flag it; cross-check
   `extract_enemies.py:SPRITE_OVERRIDE` intent.
6. **Palette-applied preview** — apply the swap in Python for
   field/dungeon/dark-b0/dark-b1, emit preview PNGs, assert slot1 (main color)
   actually appears.
7. **Origin/size sanity** — GM `.gmx` `xorig/yorigin/width/height` vs
   `sprites_meta.json` vs `enemies.json.h` (wrong origin slides art off the
   hitbox).
8. **`ver_stats` palette coverage** — a version whose `pal` differs must still
   have the channels that alternate palette needs (latent per-version repeat of
   the same defect).

Output: a report table + the preview PNGs; check 3 alone would have caught the
Geldarm in one run.

---

## 4. Phased plan (smallest-valuable-first)

- **Phase 0 — Python Asset Differ (Part B).** Cheapest, decoupled, zero engine
  risk, catches the highest-value defect class. Do checks 1–3+6 first (existence,
  identity, channel presence, preview); add 4,5,7,8. ~half a day.
- **Phase 1 — In-engine scaffolding + one pilot.** Mode toggle (INS 4th button or
  3rd tab), `inspect_frozen` freeze, component sub-selection, the override
  channel + adapter interface, and **IronKnuckle only** (its `IRKN_ARM_XOFF`
  table is the cleanest target). Export JSON. Proves the whole loop end-to-end.
- **Phase 2 — Extend adapters.** Grunt, Stalfos, Aruroda, Horsehead (with
  hitbox-couple warning), Elevator, flat-literal bosses. Each is a thin adapter +
  a call-site override add.
- **Phase 3 — Origin mode + scene-skin.** `sprites_meta.json` origin nudging (the
  Moblin/single-sprite case) and the `SCENE` re-skin action (§A.8).
- **Phase 4 (optional) — Commit helper.** Auto-apply the `sprite_origin` export
  class to `sprites_meta.json`; leave source-const edits manual/reviewed.

---

## 5. Risks / open questions
- **Call-site churn**: ~10 composite `_draw` sites gain a `+ off_override(...)`.
  Bounded and additive (no-op at zero), but it touches many files — do it behind
  the probe suite.
- **Hitbox coupling** (Horsehead, others?): decide per-adapter whether a nudge
  also moves the coupled hitbox, or just warns via `coupled[]` in the export.
- **Atlas stacks stay locked** (F3): the tool is honest that Link's sword vs body
  isn't code-nudgeable; that's an Aseprite/origin job. Don't fake it.
- **Keyed smear** (F2): the adapter must always report the *current* `key` so a
  nudge writes to the right pose/facing cell, not across all poses.
- **Override is runtime-only**: lost on reload unless exported — acceptable, the
  export is the deliverable.
- **Open**: do we want live GDScript hot-reload so a nudge persists without
  export? Probably not worth it vs. export-then-apply.

---

## 6. First concrete target
`IRKN_ARM_XOFF` (`enemy_walker.gd:30-35`) drawn at `enemy_walker.gd:503,534-543`:
a named 4×6 table of exactly the "arm x-offset per facing×high/low×phase" numbers
the tool wants to nudge. It exercises every hard part (keyed offset, freeze,
override, export, commit-to-a-named-const) with the least ambiguity, and it's a
real fidelity win (Iron Knuckle weapon placement). Build the pilot against it.

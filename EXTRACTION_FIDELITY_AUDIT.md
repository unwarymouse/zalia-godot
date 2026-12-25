# Extraction fidelity audit — `extracted/` vs `ZALiA-src/`

**Date:** 2026-07-09 · **Method:** 5 parallel Opus audits (scripts, objects, sprites,
rooms/assets, version+pipeline), bulk-compared with hashing/counts/PIL and
sample-diffed. Read-only.

## Question
Is the decompiled GameMaker `data.win` (`extracted/`, which the Godot port was
built from) a faithful, **complete** replica of the actual ZALiA GitHub source
(`ZALiA-src/`, HEAD `a4725be`, 2026-04-04)? If the extraction dropped assets or
logic, the port inherits every gap.

## Bottom line
**The extraction is a faithful, complete, same-build mirror of the source. It is
NOT the source of incompleteness.** Every gameplay asset class reconciles 1:1 with
zero logic drift. The real gap to "100% replication" is entirely **downstream** —
in what the port's `extract_*.py` pipeline chooses to consume out of the (complete)
extraction. See §Pipeline.

## Results by domain

| Domain | Scope | Verdict |
|---|---|---|
| **Function scripts** | 1901 vs 1901 | ✅ **Faithful.** Perfect 1:1 name set (0 missing/extra). 1644/1901 structurally identical; the rest are decompiler loop-lowering (`for`↔`while`, `continue`→`if/else`) or compiler-stripped author dead-code (`if(0){}`). 19/19 deep samples artifact-only. **Zero genuine logic drift.** |
| **Objects + event code** | 313 objects / 165 event files | ✅ **Faithful.** 313/313 objects, 76/76 coded, 165/165 events. All diffs are decompiler artifacts. Object properties (parent/sprite/mask/depth) 0 mismatches in `meta/objects.json`. |
| **Sprites / graphics** | 727 sprites / 6391 frames | ✅ **Perfect.** 727/727 frame-complete, 0 missing frames, all 6391 render pixel-identical (byte-diffs only under fully-transparent pixels). Origins/sizes 0 mismatches. All `_WRB`/variant families present. |
| **Rooms + other assets** | rooms, tilesets, sounds, shaders, fonts | ✅ **Clean.** Rooms 11/11 (instances + creation code exact), sounds 498/498, tilesets/backgrounds 51/51, shaders 8/8 with full GLSL. Fonts/masks empty = faithful (source has none). |
| **Version alignment** | build identity | ✅ **Same build.** App version `1.7.12.0` matches; HEAD's last-commit sprite (`Shantae` skin) + code line both present in `extracted/`. **Any deviation is an extraction/porting defect, not version drift.** |

### The "6497 vs 727" red herring
`ZALiA-src/sprites/images/` has 6497 PNGs but only **6391 are registered** by a
`.sprite.gmx`; the 106-file remainder is two unregistered orphan fonts
(`spr_Font_3x3_01`, `spr_Font_4x4_01`) correctly excluded. No real frame is missing.

### The `_a++` mangling concern
The decompiler does **not** corrupt `x++` — it renders clean standalone statements.
The `_a++`-in-subexpression mangling we hit earlier lives only in the **port's own**
Python spawn extractor (`extract_spawns.py`'s idiom interpreter), a different layer,
and was already fixed. The decompiled GML is clean.

## Pipeline — where the real incompleteness is

The extraction is complete; the **port only consumes a subset of it.** Coverage of
`extracted/` → `godot/`:

| Layer | Landed in `godot/` | Coverage | Nature |
|---|---|---|---|
| Scene tile maps | 663/663 verbatim | **100%** | structural spine — intact |
| Tilesets | 51/51 | **100%** | intact |
| Spawns / palettes / combat / dialogue tables | ~100% | intact |
| **Sprite animation frames** | ~424 of 6391 | **~7%** | mostly 1 frame/enemy |
| **Sound effects** | 63 of 498 | **~13%** | only theme-mapped audio |
| Object behavior breadth | partial | — | tracked in `DEFERRED.md` |

Most of the sprite/sound shortfall is **deliberate** (animation-fidelity
simplification + scope cuts, logged in `DEFERRED.md`). But two gaps are **accidental
/ un-auditable** and matter for 100% replication:

1. **No `extract_sprites.py`.** Item/tileset/UI/skin art was hand-copied outside the
   extractor family (only enemies + audio have scripted copy steps). The sprite-art
   copy is not repeatable or auditable — this is how the Geldarm "wrong variant"
   slipped in (both variants existed in `extracted/`; the port pointed at the wrong
   one). A frame is only in the port if a `load("res://…")` names it.
2. **No general sound extractor.** Only sounds wired through `extract_music.py`'s
   theme map get copied; every other SFX is absent (e.g. GameOver `_GannonLaugh` →
   GameOver is silent; no title music). ~87% of the sound library never lands.

## Path to 100% replication
The foundation is sound, so the remaining work is downstream and mechanical:
- **`extract_sprites.py`** — ✅ BUILT (2026-07-09). Repeatable/idempotent: verifies
  every port-referenced sprite exists in `extracted/` with its full declared frame
  count (the Geldarm-class guard — currently 0 missing / 0 short), fills any missing
  frames, and writes a classified gap census to `notes/SPRITE_GAP_REPORT.md`. Result:
  the port's *referenced* art is provably complete; the remaining sprite gap is 415
  UNREFERENCED sprites (107 correctly-omitted cosmetic/editor + ~308 candidates that
  are mostly enemy alt-poses / effects / UI needing draw-code WIRING, not just a copy).
- **`extract_sounds.py`** — copy the full 498-sound library (or the referenced subset)
  and wire the missing theme names (GannonLaugh, title, etc.).
- **Object behavior breadth** — continue the `DEFERRED.md` per-family port work; this
  is behavior, not extraction, and is already tracked.

## One-line answer
*Extracted assets ARE faithful replicas of the original — the decompile is complete
and same-build. The port's incompleteness is real but lives in the extraction
**pipeline's** deliberate subsetting (≈7% of frames, ≈13% of sounds), closable with a
repeatable sprite + sound extractor and the tracked deferred behavior work.*

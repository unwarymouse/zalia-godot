---
name: z2-failure-archaeology
description: Use BEFORE re-investigating any previously-seen symptom in the z2-gm-port repo — enemies/items spawn shifted, hitboxes biased right, boss knee-deep in floor, chain-stun-lock, game-wide wrong colors, missing exits/spawns/rows after extraction, a whole system silently dead, enemies unkillable — and whenever a fix idea contradicts existing behavior or you are tempted to "correct" something that looks odd (sword exploit band, floating encounter blobs, whiffing stand-stabs, 28-frame entry walk, masks not applied). Also use before changing spawn anchors, probe literals, extractor logic, or boss placement offsets. This is the incident chronicle: symptom → root cause → evidence → status for every major investigation, dead end, and superseded ruling.
---

# z2-failure-archaeology — the settled-battle ledger

Every major battle this project fought is recorded here so nobody fights it
twice. **Before investigating any odd behavior: search this file for the
symptom.** If it appears with status RESOLVED, SUPERSEDED, or
DELIBERATE-DEVIATION, do not re-litigate — each entry states the only
legitimate way to reopen it.

This ledger works at the **incident level**. Doc-level disputes (two documents
disagreeing) belong to the discrepancy ledger in `docs/gm/README.md`, whose
discipline this file mirrors: a disproven ruling gets a SUPERSEDED note, never
a silent overwrite. Nothing here overrides the CANON list in
`docs/gm/README.md` — canon wins over any note, including this one.

## Status vocabulary

| Status | Meaning |
|---|---|
| **RESOLVED** | Root-caused and fixed; the fix is verifiable in the repo today. |
| **SUPERSEDED** | A former *ruling* later disproven; kept on record so nobody re-adopts it. |
| **OPEN** | Known and unsettled; listed so you don't think you discovered it. |
| **DELIBERATE-DEVIATION** | Looks like a bug; is a documented choice with a stated restore condition. Do NOT "fix". |

## Jargon (defined once)

| Term | Meaning |
|---|---|
| GM / GML | GameMaker Studio 1.4 / its script language. The original game, decompiled to `extracted/code/*.gml` (never hand-edit; regenerable). |
| data.win / UTMT | The compiled GM data archive (`game/data.win`) / UndertaleModTool, the decompiler (`tools/UTMT_CLI/`). |
| 4.4 fixed point | Speeds as signed bytes: value/16 px per frame, wrapped `& 255` (canon #1; `godot/core/fixed_math.gd`). |
| probe | Deterministic headless behavior test in `godot/tests/` (the gameplay contract; run via `godot --headless --path godot -s tests/probe_<name>.gd`). |
| xl / yt / ww / hh | Instance top-left x/y; sprite width/height. GM instance (x,y) is the sprite ORIGIN; xl = x − sprite_xoffset. |
| data_spawn / PRIO / PRXM | GM room-table spawn rows; PRIO = spawned on room entry, PRXM = proximity-streamed. |
| GOB / GOC | GM's "big" objects (PC/enemies/NPCs) / "small" pooled objects (projectiles), 32 slots each. |
| timer_b | GM's slow clock: 1 unit = 21 frames. Durations stored in UNITS, not frames (canon #4). |
| SCS | Sword collision scan — the sword-vs-WORLD point probe (separate from sword-vs-enemy boxes). |
| canon | The 5 binding rulings in `docs/gm/README.md` ("Canon" section). |
| fidelity batch | A session-log-named investigation+fix campaign ("Spawn Anchor XI", "Hitbox VII"…). The NAMES are session-log designations (2026-07-02→05); `notes/PROGRESS.md` has no session-14/16 entries, so batch outcomes are verified against docs and code, not the log. |

## Symptom index

| If you see / are about to… | Entry |
|---|---|
| enemies, items, or NPCs placed shifted; "weird placement"; anchor questions | E1 |
| boss standing wrong (knee-deep, floating), boss offset tuning | E1-boss, E3c |
| rows/exits/spawns missing after (re-)extraction; counts changed | E2 |
| sword reach asymmetric / biased to one side | E3a |
| player stun-locked by touch chains | E3b |
| sword clips blocks / half-blocks survive strikes | E3d |
| Geldarm won't scrunch / head unreachable | E3e |
| wrong enemy comes out of a spawner; wrong NPC art | E4 |
| a whole system silently does nothing (no errors) | E5 |
| headless runs fail weirdly (parse errors, empty groups, hangs) | E6 |
| an isolated rendering / pipeline / tooling oddity | E7 |
| something looks wrong but might be intentional | **E8 first, always** |

---

## E1 — THE SPAWN-ANCHOR SAGA (the costliest wrong ruling)

**Status: SUPERSEDED (centre ruling) → RESOLVED (top-left canon #2). Boss nets: OPEN (audit pending).**

The single most expensive incident of the project: a formally adopted ruling
that was *wrong*, shipped compensation hacks, and had to be overturned by
proof. Weight this entry accordingly.

**Symptom.** User report: enemies spawn visibly shifted — octoroks on Death
Mountain sat oddly against the terrain (session log, 2026-07-04; the room was
DthMt_006 per session log).

**The wrong ruling (session log, 2026-07-04, batch "Fidelity III-A").** GM
placement sprites are centre-origined, so the ruling declared data-spawn
(x, y) = sprite CENTRE and shifted **every** enemy spawn by (−ww/2, −hh/2).
It even grew secondary hacks: the Wosu edge-stream spawner gained a +8/+8
compensation. The mechanism was *plausible* — sprite origins really are
centres **for drawing** — but it proved the wrong layer.

**The disproof (session log, 2026-07-04, batch "Spawn Anchor XI").** Two
independent lines, both now recorded in `GM_ARCHITECTURE.md` §1:

1. **The create-path round-trip.** `GameObject_create(_XL, _YT, …)` names its
   args XL/YT, stashes them as `spawn_xl/spawn_yt`, applies the placement
   sprite, then calls `set_xy(spawn_xl + sprite_xoff, spawn_yt + sprite_yoff)`
   — and `set_xy` *re-subtracts* the origin. The origin round-trips and
   **cancels**: xl = data x, yt = data y, exactly, for every data spawn AND
   every spawner emit.
2. **Terrain corroboration.** DthMt octorok spawns (x ≡ 0 mod 16) land exactly
   in the floor notches under top-left; under centre they straddle them.

**End-state (all REPO-VERIFIED 2026-07-05).**

- `GM_ARCHITECTURE.md` §1 carries the in-doc SUPERSEDED paragraph: *"(An
  earlier centre-anchor reading … held for the visual origin but not for
  spawn placement; it shifted every data spawn 8px left/up. SUPERSEDED.)"*
- `docs/gm/README.md` canon #2: data-spawn (x, y) = instance TOP-LEFT.
- `godot/scripts/main.gd` `_place_spawn()` (≈ line 1453 by `rg -n`) is a plain
  top-left `place_px`, with the round-trip explained in the comment block
  above it.
- `godot/scripts/spawner.gd` Wosu emit computes raw edge coords with the
  comment `# GM args = top-left` — the +8/+8 compensation is GONE.

**The boss exception (OPEN — do not "fix" ad hoc).** Bosses re-anchor
themselves: `Horsehead_init2` defers a sprite swap and `Boss_init_2b` re-runs
`set_xy` against **arena geometry**, so each boss's net anchor needs its own
GML derivation. Current shipped state in `main.gd` `_populate_spawns`
(verified 2026-07-05; **volatile — the DEFERRED boss-anchor audit re-derives
every net below**, and this table is the library's one home for these
numbers besides z2-architecture-contract's weak-points row):

| Boss | Placement | Standing |
|---|---|---|
| Horsehead | `place_px(s.x − 8, s.y − 24)` (≈ line 1623) | **FROZEN** at the user-verified net; do not touch outside the audit |
| Thunderbird | y − 40 (≈ 1564) | hand-tuned, pending audit |
| boss3 | y − 16 (≈ 1600) | hand-tuned, pending audit |
| several others | y − 32 variants (≈ 1573–1591) | hand-tuned, pending audit |

The audit is a DEFERRED.md item ("Boss spawn-anchor audit", reworded
2026-07-04) tied to the boss draw-model sweep.

**Reopen conditions.** The boss-anchor audit may revise **per-boss nets** —
each requires its own `Boss_init_2b`-path GML derivation. Nothing may revise
the top-left canon for data spawns short of: (a) a create-path GML round-trip
proof AND (b) terrain corroboration, filed as a SUPERSEDED note per
`docs/gm/README.md` discipline (and routed through z2-change-control).

**Morals.**
- An anchor theory must be proven by the **create-path round-trip AND terrain
  fit**, never by sprite-origin inspection alone. A mechanism that explains
  *some* evidence can still be the wrong layer.
- The wrong ruling survived because no probe pinned spawn placement with
  GML-derived literals at the time. Probe literals derive from GML, never
  from the port's output (the load-bearing rule; policy in z2-validation-and-qa).
- Compensation hacks (+8/+8 Wosu) are the smell of a wrong model — when a fix
  needs per-site nudges, re-derive the model.

---

## E2 — Extractor silent drops (the costliest bug class)

**Status: all five RESOLVED.** The extraction pipeline (`scripts/extract_*.py`)
originally *silently* dropped or misplaced data — no errors, just missing
rows. Every one was found by a downstream gameplay symptom, not by the
extractor.

| # | Symptom | Root cause | Fix (repo evidence) |
|---|---|---|---|
| E2a | Door exits missing game-wide → interiors (incl. spell-wizard houses) unreachable (session log: ~160 exits, session 14) | `_a++` as a standalone call argument (`data_exit(_a++, …)`); the tokenizer split on `+` and dropped every such row | `scripts/extract_spawns.py`: `POSTINC` regex handled BEFORE the operator split; in-file comment: *"this silently dropped every house-door exit, which use `_a++`"* |
| E2b | Game-wide wrong colors (session log: every NES color from 0x0E shifted; 0x30 white rendered peach) | ds_list builders snap with `_a = (_a & 240) + 15`; missing the snap packed the 256-entry palette LUT contiguously | `scripts/extract_palettes.py` (~lines 39–52) handles the snap explicitly; `GM_PORTING_PLAYBOOK.md` §1: *"this corrupted every palette once"* |
| E2c | Enemy hurtboxes zero → combat wrong for most of the cast; combat.json body_hb rows ≥ 26 were `[0,0,0,0,0]` **including the PC's own rows 26/27** | `init_body_hb_data.gml` writes rows 26+ through VARIABLE indices (`var _I1 = 26; _i++; …`), `sprite_get_*` calls and shifts — the old expression evaluator dropped them (it also lacked `\|`, losing react_proj) | `scripts/extract_combat.py` `parse_grid()` rewritten as a mini-interpreter (docstring cites the `var _I1 = 26` pattern). Verified 2026-07-05: `combat.json` body_hb has 255 entries; row 26 = `[1,0,14,30,0]`, row 27 = `[1,4,14,26,0]`; `player.gd` (≈ line 629) reads rows 26 (stand) / 27 (crouch) / 28 (fairy) |
| E2d | Items absent from the world | Assignment-form calls (`_dk = data_spawn(...)`) were invisible to the call scanner | `scripts/extract_spawns.py` (~line 247) normalizes assignment-form calls; `notes/PROGRESS.md` session 10: recovered **172 item spawns + 82 exits** (1516 total) |
| E2e | Multi-page rooms spawned everything at the top-left page | `set_rm_data` recomputes room-dimension vars (`clmA = clms0−4`, `row0 = rows0−32`…) per room; the extractor never applied them, so seed defaults (row0=0) were used | `scripts/extract_spawns.py` `apply_room_dims()` — docstring states exactly this failure |

**Reopen conditions.** Only a re-extraction whose output diffs (row counts in
`godot/data/*.json`) or a newly discovered GML construct class the
interpreter can't parse. The *approach* is settled:

**Moral** (`GM_PORTING_PLAYBOOK.md` §1): evaluate self-referential grid
builders **mechanically** (a ~40-line Python mini-interpreter), never by hand;
diff re-extractions byte-wise where possible. Hand-reading these WILL
transpose something. Recipe pointer: z2-analysis-toolkit.

---

## E3 — Feel-bug hunts (user-reported; each was one exact constant)

**Status: all RESOLVED.** Pattern across all five: the user reported a
*specific feel symptom*; the root cause was always an exact-constant or
anchor mistranslation of the GML, never vagueness. Believe the specific
symptom (`GM_PORTING_PLAYBOOK.md` §5).

### E3a — "Hitboxes biased right; attacking from the right easy, left hard"
- **Root cause:** the port anchored SwordHB at `xl` instead of Link's CENTRE.
  GM: `SwordHB_x = viewXL + view_xl_dist + xoff` where x is the centre-origined
  instance position. Result: 7px reach right vs 22px left.
- **Fix:** anchor at `xl + 8` (centre of the 16px PC box) — session-log batch
  "Sword Anchor IX". Canon #3 (sword boxes anchor at PC centre).
- **Evidence:** `GM_ARCHITECTURE.md` §5 (spells out the 7-vs-22 asymmetry);
  `godot/scripts/player.gd` `sword_box()`/`sword_box2()` use `xl + 8`
  (≈ lines 608, 623, 645).
- **Companion trap pinned here:** GML truthiness is `> 0.5`, so with
  `xScale ∈ {1, −1}`, `if (x_scale_prev)` is a *facing test* (−1 is falsy)
  while the same expression's arithmetic uses the numeric −1.
- **Extra lesson:** the probe literals for the sword box had been computed
  from the port's own (buggy) math and passed for weeks. Hence THE rule:
  changing a probe's expected literal requires a GML derivation/citation
  (full rule + compliant workflow: z2-validation-and-qa §2).
- **Reopen:** only with a GML re-derivation of `PC_update_sword_hb`.

### E3b — "Chain-stun-lock on touch"
- **Root cause:** GM PC iframes are **4 timer_b UNITS** (21 frames each ≈ 84
  frames). The port decremented the value per frame → 4 frames of
  invulnerability → touch chains re-hit every 4 frames. (Session-log batch
  "Combat IV".) Note `notes/COMBAT_FIDELITY_PLAN.md` §1.4 still shows the
  pre-discovery reading ("iframes_timer = 4") — a preserved historical
  artifact; canon #4 overrides it.
- **Evidence:** canon #4; `GM_ARCHITECTURE.md` §4; `godot/scripts/player.gd`
  `const IFRAMES_HIT := 84`.
- **Reopen:** GML re-derivation of the timer_b decrement chain only.

### E3c — "Horsehead knee-deep in the floor"
- **Root cause:** two stacked mistranslations. (1) `hh` comes from the BASE
  sprite — Horsehead's base 306 is 16×48, so hh = 48 (not 32), yt = spawn_y −
  24. (2) **Bosses have NO gravity**: `Boss_update_2` runs updateX only, never
  updateY — they stand wherever placement put them; the port had been applying
  gravity + a wrong height. (Session-log batch "Hitbox VII".)
- **Evidence:** canon #5; `GM_ARCHITECTURE.md` §1 + §8;
  `godot/scripts/boss_horsehead.gd` ≈ line 75: *"NO gravity: Boss_update_2
  never calls updateY"*. Residual: other bosses still use old hand-tuned
  draws + gravity → DEFERRED.md "Boss draw-model sweep".
- **Reopen:** per-boss, inside the draw-model sweep, with per-boss GML.

### E3d — "Sword clips through blocks / half-blocks survive strikes"
- **Root cause:** sword-vs-world is not a box — it is the **SCS 1–2 point
  scan** (tip, then 8px closer), and breakable blocks are **2×2 cells** that
  must be broken from the run-parity-aligned top-left (walk left/up through
  the contiguous run; odd offset from the run edge steps back 1).
- **Evidence:** `GM_ARCHITECTURE.md` §5; `godot/world/tile_world.gd`
  (comments at ≈ lines 32, 83, 104: aligned 2×2 smash, run-edge alignment).
- **Reopen:** GML re-derivation of `PC_update_2b`/`break_block` only.

### E3e — "Geldarms don't scrunch / head unreachable"
- **Root cause:** the port had *invented* an exclusion zone + hit cooldown the
  GM does not have. GM `Geldarm_update`: while extended, a sword touching the
  NECK column scrunches it down **every frame** (no cooldown); only the HEAD
  box takes damage; rooted (no pushback).
- **Evidence:** `godot/scripts/enemy_emplace.gd` ≈ lines 183–190 ("GM
  Geldarm_update hit model, mirrored exactly…"). The repro became a one-frame
  probe that later caught two regressions (`GM_PORTING_PLAYBOOK.md` §3).
- **Moral:** never add "reasonable" mechanics the GML lacks; port the exact
  model even when it looks degenerate.

### E3f — "Enemies spawn shifted"
That is E1. Anchors first, whenever anything "feels off-center"
(`GM_PORTING_PLAYBOOK.md` §1: three separate feel reports were all anchor
mistranslations, each off by exactly ww/2 or hh/2).

---

## E4 — The sprite-ID space confusion

**Status: RESOLVED; one sanctioned residual OPEN.**

**Symptom.** Wrong enemies emitted from spawners; wrong NPC art. Most
visibly: the "BagoSpawner" `SpBaA` emitted **Bots** for weeks.

**Root cause.** Decompiled numeric sprite ids are GM **resource-order**
indices. The original `extract_all.csx` sorted sprites.json ALPHABETICALLY —
destroying the id→name mapping. Names also lie: `SpBaA` is the *Bago*
spawner; `MoblB` is "Grunt" (never assume from a prefix).

**Consequences found (session-log batch "Enemies VI").** Four spawners were
misbound — and the repo preserves the before/after:

| Spawner | Wrong (in `notes/PROGRESS.md` session 15 — the old map, on the record) | Correct (`godot/scripts/main.gd` ≈ lines 84–88, verified) |
|---|---|---|
| SpBaA | Bot | **Bago01** |
| SpGrA | MoblA | **MoblB** ("Grunt") |
| SpMoA | Moa | **MobyA** |
| SpMaA | Moa | **Mau_A** |

(SPAWNER_MAP sits at ≈ lines 85–89 by `rg -n`.) None of the four correct
enemies even existed in the port before the fix.

**The NPC wise-man saga (session log, three rounds):** the town wise-man was
first bound to a guard sprite, then to an enemy-mage sprite, and finally
solved as **Adam = spr_NPC_J** via single-frame/double-frame alignment of the
sprite sets. End-state: `godot/scripts/npc.gd` ≈ lines 22–26 ("pins Adam = J
= the town WISE-MAN") and ≈ line 70 (the NPC_7 wizard carries "Adam" → J, no
special-casing).

**Fix (REPO-VERIFIED).** `scripts/dump_sprites_order.csx` dumps
`extracted/meta/sprites_order.txt` (true resource order);
`scripts/bake_sprites_meta.py` bakes `godot/data/sprites_meta.json`.
Discipline recorded in `GM_PORTING_PLAYBOOK.md` §1 ("Resolve the two id
spaces or you will mis-bind everything").

**Residual OPEN (sanctioned):** DEFERRED.md "NPC sprite exact-mapping
re-verification" — NPC char sprites (ids 385–402) were matched best-effort
BEFORE sprites_order.txt existed and can now be resolved exactly. That item
is the only legitimate re-entry point; everything else here is settled.

---

## E5 — Silent encounter-system death (death by type coercion)

**Status: RESOLVED, probe-locked.**

**Symptom.** The overworld encounter system was *entirely dead* — no
encounter ever spawned — with **zero errors**.

**Root cause.** `JSON.parse_string` returns every number as a float, and
GDScript `in`/`has()` compare STRICTLY: `32 in [32.0]` is **false**. The
biome tile-mask lookup never matched, so `_ow_biome` never resolved.

**Fix + evidence (REPO-VERIFIED).** `godot/scripts/main.gd` ≈ lines 218–223
coerces biome masks: `bt[b] = PackedInt32Array(bt[b])`, with a comment naming
the exact failure. Locked by `godot/tests/probe_overworld.gd` ≈ lines 113–122,
including the adversarial assert *"raw JSON float mask misses int tile (the
bug)"* — the probe proves the bug would still bite without the coercion.

**General law** (`GM_PORTING_PLAYBOOK.md` §2): coerce JSON numbers to packed
arrays / ints at load boundaries. Suspect this whenever a data-driven system
does nothing silently.

**Reopen:** only when the typed-Resource loaders (migration step: Data
service) replace raw JSON — the two probe asserts must stay green through it.

---

## E6 — Harness landmines (discovered empirically, each cost a debugging session)

**Status: all RESOLVED as working practice.** This entry keeps only the
INCIDENTS. Mechanisms + settled practices live in `GM_PORTING_PLAYBOOK.md` §2
(the doc of record) and **z2-debugging-playbook §4** (the debug-time view);
the Svc/ServiceBoot rationale is z2-architecture-contract §2.2, the
probe-boot side z2-diagnostics-and-tooling §2.4, and the packed-array
aliasing design z2-architecture-contract §2.4.

| Landmine | What happened (the incident) |
|---|---|
| Autoloads under `godot -s` | Probes hit PARSE errors on bare autoload identifiers — under `-s` project autoloads are neither instanced nor compilable; the Svc locator + `ServiceBoot.install` bridge was born here (`ARCHITECTURE.md` §III.6 step 1) |
| `_init` vs `_enter_tree` | Group queries came back empty and `_enter_tree` never fired for nodes added during `SceneTree._init` |
| New `class_name` invisible headless | Headless runs failed to see freshly added classes until an `--import` pass ran (now a CLAUDE.md hard rule) |
| Packed-array sharing | A grid "mutated by itself" — Godot 4 packed arrays assign by REFERENCE (no 3.x copy-on-write); actor grids alias TileWorld's buffers BY DESIGN, pinned as FOUNDATION by a probe_services check (`ARCHITECTURE.md` §III.6 step 3) |
| `x == [...] as Array[T]` | A typed-array equality test parsed as `(x == [...]) as Array[T]` and judged wrongly |
| `Engine.get_physics_frames()` | Frame-counter logic froze under manual-tick probes |
| `--shot` under `--headless` | Screenshot runs HUNG instead of erroring (no display in this environment; DEFERRED.md last item; session log) — headless soaks use `--frames=N` instead |
| Wedged Godot processes | Hung headless instances burned CPU forever and starved every later run (now the CLAUDE.md kill-strays hard rule) |

**Reopen:** a Godot version bump re-opens all of these for re-verification.

---

## E7 — One-off incidents worth never repeating

All RESOLVED unless marked. Terse; follow the pointer if you hit the symptom.

| Incident | Root cause → fix | Evidence |
|---|---|---|
| Palace entry + OW landing off by one row | Overworld `_Exit_*` objects are Tiled TILE objects (have a `gid`) → **bottom-left anchored**; real cell row = y/16 − 1 | `scripts/extract_ow_world.py` ≈ lines 4, 93; `scripts/extract_ow_exit_spawns.py` ≈ lines 42–43. **OPEN residue:** the same suspicion applies to rafts / `scene_owrc` objects — untested (session log) |
| Exported build rendered zero tiles (`cells:0 skip:1886`) | `DirAccess.get_files()` cannot enumerate PNGs inside an exported PCK (they become `.ctex`) | `godot/data/tilesets_manifest.json` + `godot/scripts/tile_db.gd` ≈ line 51 (manifest read, DirAccess editor fallback); `notes/PROGRESS.md` session 15 "EXPORT GOTCHA" |
| Palette shader multiplied colors by source art | Godot 4 canvas_item `fragment()` receives COLOR **pre-multiplied** by the texture sample | Capture modulate via a `varying` in `vertex()` — `notes/PROGRESS.md` session 1 lessons |
| UTMT CLI hangs after a script run | `ScriptMessage` calls in a `.csx` hang `UndertaleModCli` | No ScriptMessage in .csx scripts; wrap CLI runs in a timeout (`notes/PROGRESS.md` session 10; output lands before the hang) |
| Elevator rides capped partway in tight shafts | Blocked-probe points sampled the 24px plate edges, which overhang the 16px shaft walls | Probe the SHAFT CORE (xl+4, xl+12) inside the cage — `godot/scripts/elevator.gd` ≈ lines 61–64 |
| Structural edit corruption in main.gd | A botched multi-hunk edit interleaved function bodies (session log); separately, multi-step python patch scripts that assert midway lose earlier replaces (write-at-end) — `notes/PROGRESS.md` session 13 | Patch via single-hunk edits; after big structural edits, verify with func-marker greps (`rg -n "^func " file` and eyeball order) |
| Spell bits wrong (FAIRY/REFLECT swapped) | Port had FAIRY=16/REFLECT=4; GM real map is SHIELD=1 JUMP=2 LIFE=4 FAIRY=8 FIRE=16 REFLECT=32 (beam gate = `!(spells_active & 16)`) | `notes/COMBAT_FIDELITY_PLAN.md` §6 "BONUS — spell bits corrected" |
| Probe caught a wrong hand-expectation: sword pushback | Expected 12; GM `damage_gob` sets stun BEFORE the pushback call, and `set_go_hspd_pushbback` doubles when stunned → **always 24** from sword hits | `notes/COMBAT_FIDELITY_PLAN.md` Phase 3 "KEY FINDING". Example of why literals derive from GML, not intuition |
| Fencers became unkillable | Frame-by-frame re-facing meant they always blocked; GM re-faces only every 64 ticks — caught by probe | `notes/PROGRESS.md` session 7 |
| Early architecture survey wrong on `p` | `notes/ARCHITECTURE.md` claimed "p = player controller"; p is the palette/presentation object | That file's header: **SUPERSEDED (2026-07-05)** by `docs/gm/` — read it only as history |

---

## E8 — DELIBERATE deviations that look like bugs (do NOT "fix")

Check this table **before** filing or fixing anything that "looks wrong".
Each row is a documented choice with a restore condition. Undoing one without
meeting its condition is a regression, not a fix.

| Looks like a bug | Actually | Restore/change condition | Evidence |
|---|---|---|---|
| Sword gets +2px reach in a screen band (facing right, `(xl+8) & 255 < 24`) | The OG `qual_SwordHB_xoff_bug` exploit, preserved NES-era quirk; ships ACTIVE (mod_fix defaults off) | Only if a `mod_fix` config axis is implemented and the user turns it on | `godot/scripts/player.gd` ≈ lines 591–593; `GM_ARCHITECTURE.md` §5 |
| Tektite/Wizzrobe/Magnot die to the sword though GM masks say clank/immune | react_sword masks (TektA 0xFF00 fire-only, WizaA thunder-only, MagnA immune) intentionally NOT applied — they'd be unkillable until FIRE/THUNDER exist as damaging projectiles. react_proj IS honored for the beam | Apply the masks when FIRE/THUNDER spells land (stated in-code and in DEFERRED.md "react_sword masks intentionally NOT applied") | `godot/scripts/game_obj.gd` ≈ lines 279–284 |
| Stand-stab whiffs grounded 16px enemies (gels) | Authentic Zelda II: exact stand-stab geometry misses them; **crouch-stab** is the intended kill. Probes crouch-stab low enemies on purpose | Never — this is the real feel | `notes/COMBAT_FIDELITY_PLAN.md` Phase 2 ("exact stand-stab correctly misses grounded 16px gels — real Z2 feel") |
| Overworld encounter blobs float over ALL terrain | GM applies no solidity to encounter monsters; they're also slower than walking — they catch you only when you stop (authentic) | Never (GM-verified) | `ARCHITECTURE.md` §I.9 [V]; `notes/PROGRESS.md` session 9 |
| Talking to NPCs uses the ATTACK button | GM `NPC_update_2` binding (fangame choice); main consumes the press so it can't also swing; Up is doors/services | Never (GM-verified) | `godot/scripts/main.gd` ≈ line 549 ("greet on the ATTACK button") |
| Scene-entry auto-walk was a 28-frame ramp | GM: speed ±16, timer 9 | SUPERSEDED 2026-12-22 (Wave 5 W5-PLAYER): GM's walk is in, the ramp is gone | `Player.enter_room`, `PStateEntryWalk` |
| Same-type enemies don't animate in lockstep | GM animates all enemies off the global `g.counter1`; port uses per-instance counters. Cosmetic | DEFERRED.md "GM global-frame anim sync" — schedule there, nowhere else | DEFERRED.md; `GM_ARCHITECTURE.md` §11 deviations list |
| Combat resolves inside each enemy's tick (no central post-tick resolver pass) | Deliberate: GM (and the probes) resolve combat in-tick per enemy; a post-tick resolver would reorder events and break probe exactness | Never, per the determinism note | `ARCHITECTURE.md` §III.3 + §III.6 step 4 ("Deliberately NOT a post-tick resolver") |

Related but distinct: **out-of-scope registry** (randomizer, quest 2 / cucco /
TownB second-quest) is user decision 2026-07-04, tracked in DEFERRED.md and
`ARCHITECTURE.md` §I.14 — those aren't deviations, they're non-goals with
seams kept. Do not schedule work there.

---

## Reopening a settled entry — the protocol

1. State which entry you're challenging and what NEW evidence you have
   (a GML read with file:line citation, a re-extraction diff, or a user
   report the entry doesn't explain).
2. Meet the entry's stated reopen condition — nothing weaker.
3. Route the change through z2-change-control (it owns gates); if the
   challenge overturns a documented ruling, write a SUPERSEDED note in the
   owning doc per `docs/gm/README.md` discipline — never silently edit.
4. Update this ledger's entry status last, citing the new evidence.

If your "contradiction" is between two *documents*, it's not an incident —
take it to the `docs/gm/README.md` discrepancy ledger.

---

## When NOT to use this skill

- **Live triage of a NEW symptom** (it's not in the symptom index) →
  **z2-debugging-playbook** (symptom→triage table, discriminating experiments).
- **How to prove/refute a hypothesis** (method, not history) →
  **z2-research-methodology**; worked proof recipes (round-trip anchor proof,
  grid mini-interpreter, PIL extents) → **z2-analysis-toolkit**.
- **Whether/how a change is allowed, batch gates, felt-slice sign-off** →
  **z2-change-control**.
- **GM/GML semantics questions** (what does this construct mean?) →
  **z2-gml-reference**.
- **Probe policy, literals rule, add-a-probe** → **z2-validation-and-qa**;
  running probes and reading their output → **z2-diagnostics-and-tooling**.
- **Doc-level contradictions / SUPERSEDED mechanics** →
  `docs/gm/README.md` + **z2-docs-and-writing**.

---

## Provenance and maintenance

- **Written 2026-07-05.** Entries derive from session logs 2026-07-02→05
  (~17 sessions), **corroborated against the repo on 2026-07-05**: every
  end-state above was verified in the cited file; narrative details the repo
  cannot show (dates, batch names like "Fidelity III-A"/"Spawn Anchor XI",
  pre-fix counts like "160 exits", room DthMt_006, the wise-man's three
  rounds) are explicitly labeled *session log*. `notes/PROGRESS.md` covers
  sessions 1–15 (no session-14/16 entries exist), so fidelity-batch outcomes
  live in GM_ARCHITECTURE.md / DEFERRED.md / code comments, not the log.
- **Line numbers** are "≈ as of 2026-07-05" — re-find by the quoted text, not
  the number.
- This file is a **ledger, not a backlog**: open work items live ONLY in
  DEFERRED.md; migration status lives in `ARCHITECTURE.md` §III.6 (as of
  2026-07-05 it shows Player-FSM slices 1–4 DONE, including the DROWN sink
  and HoldItem/Rescue — newer than some session-log summaries; trust the doc).
- **One-line re-verification commands** (static; run from repo root — probe
  *execution* belongs to z2-diagnostics-and-tooling):

| Claim | Re-verify |
|---|---|
| Top-left spawn canon + SUPERSEDED note | `rg -n "SUPERSEDED" GM_ARCHITECTURE.md docs/gm/README.md` |
| `_place_spawn` is plain top-left | `rg -n -A1 "func _place_spawn" godot/scripts/main.gd` |
| Horsehead frozen (−8, −24) | `rg -n "s.x\) - 8, int\(s.y\) - 24" godot/scripts/main.gd` |
| Wosu emit has no +8 compensation | `rg -n "GM args = top-left" godot/scripts/spawner.gd` |
| `_a++` / assignment-form / room-dims handled | `rg -n -e POSTINC -e "assignment-form" -e apply_room_dims scripts/extract_spawns.py` |
| Palette LUT snap handled | `rg -n "240\) \+ 15" scripts/extract_palettes.py` |
| BodyHB rows 26/27 non-zero | `python -c "import json;d=json.load(open('godot/data/combat.json'));print(d['body_hb']['26'],d['body_hb']['27'])"` |
| Sword centre anchor + exploit band | `rg -n -e "xl \+ 8" -e qual_SwordHB_xoff_bug godot/scripts/player.gd` |
| iframes = 84 | `rg -n "IFRAMES_HIT" godot/scripts/player.gd` |
| Boss no-gravity | `rg -n "never calls updateY" godot/scripts/boss_horsehead.gd docs/gm/README.md` |
| Encounter coercion + probe lock | `rg -n "PackedInt32Array\(bt\[b\]\)" godot/scripts/main.gd && rg -n "the bug" godot/tests/probe_overworld.gd` |
| Spawner map corrected | `rg -n -e SpBaA -e SpGrA -e SpMoA -e SpMaA godot/scripts/main.gd` |
| Sprite-order pipeline exists | `ls scripts/dump_sprites_order.csx scripts/bake_sprites_meta.py godot/data/sprites_meta.json` |
| react_sword deviation still in force | `rg -n "intentionally NOT applied" godot/scripts/game_obj.gd DEFERRED.md` |
| OW exit bottom-anchor fix | `rg -n "bottom-left anchor" scripts/extract_ow_world.py scripts/extract_ow_exit_spawns.py` |
| Entry walk is GM's | `rg -n "entry_walk" godot/scripts/player.gd` |

- **Maintenance duty:** when you settle a new battle (or reopen one), add or
  amend the entry in the same commit-of-work as the fix, with a repo evidence
  pointer — an entry without a re-verifiable end-state is a rumor.

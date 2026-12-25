---
name: z2-research-frontier
description: >-
  Use when planning beyond the current migration steps, proposing NOVEL
  capabilities or content with no original-GM counterpart (a brand-new enemy
  or room that does not exist in the GM game, replay/TAS tooling, re-opening
  randomizer or quest-2 scope) — NOT for porting an enemy/room that exists in
  the GM game, which is normal migration work (z2-architecture-contract) —
  assessing what this project can
  claim publicly (behavior-exact, deterministic, exemplar codebase), or asking
  where this repo could advance the state of the art rather than merely
  finish. Defines the open frontiers — clean-architecture exemplar under
  exactness constraints, new content on the clean base, deterministic seeded
  replay — each with why current practice falls short, this repo's specific
  asset, first concrete steps, a falsifiable milestone, and a status label
  (in-progress / gated / candidate / not-pursued). Also owns the claims
  discipline, i.e. what must be proven before anything is claimed publicly.
  NOT for executing the current migration step (ARCHITECTURE.md §III.6 /
  z2-ui-menus-campaign), running experiments (z2-research-methodology), or
  scope rulings (z2-change-control).
---

# z2-research-frontier — beyond finishing: what this repo is positioned to win

This skill answers two questions: **where could this project advance past the
state of the art**, and **what must be proven before anyone says so out loud**.
It schedules nothing. The migration state of record is `ARCHITECTURE.md`
§III.6; the backlog of record is `DEFERRED.md`. Nothing here overrides either,
and nothing here routes around `z2-change-control`'s gates.

Scope check first: **porting an enemy, room, or mechanic that exists in the
GM game is NOT this skill's business** — that is normal migration work
(z2-architecture-contract owns the patterns; the def+brain path is startable
today). This skill covers NOVEL content and capabilities with no original-GM
counterpart.

## Context in 60 seconds (zero-context readers)

- **The project**: ZALiA, a GameMaker Studio 1.4 Zelda II fan-game (decompiled
  GML — GameMaker Language — source in `extracted/code/`, from the compiled
  `game/data.win`), ported **behavior-exact** to Godot 4.7 (`godot/`), now in
  a clean-architecture rewrite (typed Resources, components, FSMs — finite
  state machines, services) that must preserve gameplay exactly.
- **Probes** = the behavior contract: headless deterministic test scripts in
  `godot/tests/` that build real scenes, tick the simulation manually with
  synthetic input, and assert exact values. Static count 2026-07-05
  (volatile): **344 `check(` call sites** across 5 probe scripts
  (probe_enemy_ai 137, probe_player 85, probe_services 63, probe_palace 30,
  probe_overworld 29) plus `probe_load_all.gd` (scene-load sweep, no
  `check()`). Canonical census = z2-validation-and-qa §3's `^\s*check\(`
  pattern; counting styles that also match each probe's `func check(`
  definition line read exactly +1 per probe (349 total). Docs quote "~250
  checks" (playbook §3) / "~200 asserts" (ARCHITECTURE §II.1) — older
  snapshots of the same growing suite.
- **4.4 fixed point** = speeds are signed bytes, value/16 px per frame,
  wrapped `& 255` (`godot/core/fixed_math.gd`). This IS the gameplay math.
- **Svc** = the typed static service locator (`godot/services/svc.gd`);
  autoload identifiers don't compile under the `godot -s` probe harness, so
  services register in `Svc` and probes call `ServiceBoot.install(get_root())`.

## Status vocabulary (every item below carries one)

| Label | Meaning |
|---|---|
| **IN PROGRESS** | User-approved direction, actively executed through the normal batch process. |
| **GATED** | User-chosen direction, but blocked behind a named milestone. Do not start work. |
| **CANDIDATE** | Grounded in repo assets and plausible, but NOT user-approved. Proposing it is a scope change. |
| **NOT PURSUED** | Considered and declined by the user. Do not re-invest without the user re-opening it. |

## The frontier at a glance

| # | Frontier | Status | Gate / next hook |
|---|---|---|---|
| 1 | Clean-architecture exemplar under exactness constraints | **IN PROGRESS** | Remaining §III.6 work (as of 2026-07-05 — trust §III.6): Boss chain; SceneDirector completion (mode-FSM core 6-SD-1/2 DONE 2026-07-05; class extraction + Boot/Title/GameOver lanes remain); step 7 (UI/menus) |
| 2 | New content on the clean base | **GATED** (user-chosen, explicitly future) | Frontier 1 milestone + user scheduling; out-of-scope registry untouched |
| 3 | Deterministic seeded replay / TAS-grade reproducibility | **CANDIDATE** | User approval via z2-change-control before any work |
| — | Publishing the probe methodology as a general porting standard | **NOT PURSUED** | User declined this lane (session log, 2026-07-05) |

Direction provenance: the user chose (1) and (2) as the "beyond state of the
art" targets and declined "reusable methodology" as a goal (session log,
2026-07-05 — not a repo file; the repo-verifiable end states are cited per
item below).

---

## Frontier 1 — the clean-architecture exemplar under exactness constraints

**Status: IN PROGRESS** (as of 2026-07-05, per ARCHITECTURE §III.6 — trust
the doc over this snapshot: migration steps 1–5d, the full player FSM
6-FSM-1..4, and SceneDirector's mode-FSM core 6-SD-1/6-SD-2 are DONE).

### Why the state of the art falls short

Refactors of legacy game code routinely lose behavior because nothing pins
it: real-time gameplay has no natural unit seams, its "correct output" is a
feel, and characterization tests over a frame stream are rare. The common
outcomes are (a) a faithful port that stays spaghetti, or (b) a clean rewrite
that plays subtly wrong. A codebase that is simultaneously **idiomatic
clean Godot** and **pinned behavior-exact to a byte-math NES-feel original**
is the thing you almost never get to see.

### This repo's specific asset

- The **probe suite** (344 check call sites, above) — a deterministic,
  headless, exact-value behavior contract that has already survived steps 1–6.
- The **proven slice method**: facade-forward components (Motion44 /
  CSSensors / Health live in `godot/core/`, while `GameObj` forwards their
  fields as properties so every call site stays source-identical —
  ARCHITECTURE §III.6 6a–6c), behavior-neutral slices vs **felt** slices
  (anything the player can feel gets an explicit user-playtest gate), probes
  green at every step. The pattern is not a plan; it is a demonstrated,
  logged track record in §III.6.
- An honest debt ledger: ARCHITECTURE **§II.2** is a 9-row table of the
  GameMaker-shaped debt (god-object main.gd, `class_name` statics, kind-enum
  archetypes, manual tick fan-out, polling, stringly dispatch, untyped
  Variants, magic z-numbers, copy-paste tails), each with its target.

### First three concrete steps (in this repo)

These are ARCHITECTURE §III.6's own remaining steps — do not reorder them
from here; §III.6 is the state of record.

1. **Boss chain**: BossDirector FSM (§III.4 Waiting → ViewLock → Intro → Duel
   → Dying → Defeated), fold in the deferred **full-lock** player rung
   (pc_lock is driven by boss ArenaGate/Barrier objects the port lacks —
   §III.6 6-FSM-4 note), the ArenaGate obj 221 gap (Part IV), the Node2D
   bosses (Barba/Thunderbird/Ganon) onto the GameObj framework, and the
   boss-anchor audit (per-boss `Boss_init_2b` GML derivation; Horsehead is
   frozen at his user-verified offset until then — numbers in
   z2-failure-archaeology E1; DEFERRED.md).
2. **SceneDirector completion**: the mode-FSM core landed 2026-07-05
   (6-SD-1/6-SD-2: explicit `Mode` enum, `match mode` dispatcher, `_set_mode`
   choke point — still inside main.gd, done before the Boss chain).
   Remaining: full class extraction to `world/scene_director.gd` (explicitly
   deferred as high-churn/low-reward until main.gd decomposes further), the
   Boot/Title/FileSelect/GameOver lanes (§III.4), absorbing the deferred
   **SPAWN** rung (entry placement lives in main.gd's travel logic today),
   and striking the god-object, tick-fan-out, polling, and stringly-dispatch
   debt rows (SpawnTable Resources + factory replace `SPAWNER_MAP`,
   `main.gd:83`). "main.gd dissolves last" (§III.6 step 6).
3. **Step 7, UI/menus** — the user-chosen flagship campaign. Its runbook is
   **z2-ui-menus-campaign**; do not plan it from this file.

Continuous alongside: strike the remaining §II.2 rows (statics → services +
injected context; untyped Variants → typed Resource loaders per §III.5;
magic z-numbers → one RenderLayers table).

> Note for readers of older notes: pre-2026-07-05 material says "FSM slices
> 3–5 are next." The repo log shows 6-FSM-3 (DROWN) and 6-FSM-4
> (HoldItem + Rescue) DONE 2026-07-05 — the player FSM is complete — and the
> user then did SceneDirector's mode-FSM core (6-SD-1/2, same day) ahead of
> the Boss chain. Trust §III.6 over any dated summary, including this one.

### Falsifiable milestone — "the repo IS the exemplar when…"

All four at once:

1. **The §II.2 debt table is empty** — every row struck with its target
   landed. The table is the scoreboard; a non-empty table falsifies the claim.
2. **Zero `class_name` statics outside `services/`**:
   `rg -n "^\s*static var" godot --glob "*.gd"` returns hits only in
   `godot/services/svc.gd` (the locator's registration slots — and per the
   step-1 note, Svc itself shrinks to boot wiring once components take
   injected context). Baseline 2026-07-05: **74** declarations in
   `godot/scripts/` (mutable game state like `Player.hp`, `GameInput.held`,
   `GameObj.dungeon_scene`, plus memoized texture caches) **+ 6** in svc.gd.
3. **main.gd dissolved** into SceneDirector + composition roots. Do not
   score this by line count (it churns daily in both directions; the
   library's absolute figure lives only in z2-architecture-contract,
   volatile, and §II.2's 1,896 is that table's own dated snapshot). End
   state: no scene-management/travel/spawn/input/HUD logic left in one
   file — measured by the §II.2 debt-table row, not a magic line number.
4. **Full 6-probe suite green + batch soaks + user visual pass** — the same
   bar every migration step already meets (CLAUDE.md hard rules).

---

## Frontier 2 — new content on the clean base

**Status: GATED** — user-chosen direction, explicitly FUTURE. Gate = the
Frontier 1 milestone (specifically the stringly-dispatch row) **plus** the
user scheduling it. Nothing in this section overrides the out-of-scope
registry (see the fence below).

### Why the state of the art falls short

In most fan-game engines content is code: adding one enemy means editing the
engine. Data-driven engines exist, but a data-driven engine whose physics,
combat, and feel are **pinned exact to a beloved original by a probe
contract** is rare — it would mean novel content inherits proven-authentic
NES game-feel for free, with a regression net that catches any drift the new
content causes in the old game.

### This repo's specific asset

- **EnemyDef** (`godot/resources/enemy_def.gd`): a typed, `.tres`-bakeable
  Resource (id/kind/body_size/hp/xp/palette/sprites/walk_speed/projectile/
  sword_immune/counter_init/bounce_speed) with a `from_json` bridge. Since
  step 5d, **every enemy family constructs through EnemyDef** (§III.6
  5a–5d), and §III.2 states the design intent: "Adding an enemy = new .tres
  + possibly a new Brain state class — no new archetype subclass."
- **The data pipeline**: deterministic Python extractors
  (`scripts/extract_*.py`) bake the GM registries to JSON — 16 top-level
  files in `godot/data/` plus per-scene tile JSONs under
  `godot/data/rm_tile_data/` and `ow_tile_data/` (683 JSON files total,
  2026-07-05). Spawn tables (`spawns.json`), stats, combat rows, palettes —
  a new room or enemy placement is representable as pure data today.
- **The probes as a feel-regression net** for content work: any new content
  batch runs the same suite, so "did the new thing break the old game" is a
  mechanical question.

### Why it is gated (the honest part)

Today the spawn path is still stringly-typed framework code: `spawns.json`
rows dispatch through an object-name match chain in `main.gd` (≈ lines
1495–1690) and the `SPAWNER_MAP` const (`main.gd:83`) — the §II.2 debt row.
A novel enemy added now WOULD touch framework files, which is exactly what
the milestone below forbids. The SpawnTable-Resources-plus-factory target
(§II.2) must land first — it belongs to Frontier 1's SceneDirector step.

### First three concrete steps (run only after the gate opens)

1. **Pilot the .tres path behavior-neutrally**: bake ONE existing enemy's
   def to `.tres` and prove def-from-.tres == def-from-json in
   probe_services, mirroring the step-5a construction-equivalence pattern
   (§III.5: "Baking to .tres is optional later; typed loaders first" — this
   step is that "later").
2. **Author one novel EnemyDef variant of an existing family — probe pins
   first**: a new id using existing `@export` fields (palette, vitals,
   speed, projectile; brain-param vocabulary in `docs/gm/PLAYER_AI.md` §2).
   Write its probe block BEFORE any playtest: construction asserts + a
   brain-cadence smoke check. Expected values cite **the authored def** —
   novel content has no GML to derive from, so the .tres (and its design
   doc, which gates coding per the rewrite directive) becomes the source of
   record. This is the new-content analogue of the probe-literal rule
   (below) — it EXTENDS z2-validation-and-qa §2 (the rule's owner), which
   does not yet recognize it: when this gate opens, record the authored-def
   exception there in the same batch, before first use.
3. **Spawn it for playtest via a dev-only hook, then write the template**:
   a test-room spawn override in the spirit of main.gd's existing
   `--spawncell=`/`--force=` test hooks — **never** by hand-editing
   `godot/data/*.json` (extractor-owned; regenerated output gets clobbered).
   Then document the authoring path end-to-end, including the split between
   extractor-owned `data/` and a port-authored content location — that
   template IS the deliverable.

### Falsifiable milestone

A novel enemy exists as: one new `.tres` + at most one new Brain state class
+ one spawn-table entry in port-authored data — with **zero edits to any
framework file** (main.gd, spawner.gd, game_obj.gd, any existing family
class), its own probe block green, the full suite still green, and a user
playtest sign-off. **Falsifier**: any framework-file diff in the batch.

### Fence (do not cross without the user)

`DEFERRED.md` (Systems), user decision 2026-07-04, both verbatim "EXPLICITLY
OUT OF SCOPE": **Quest 2** (with cucco mode + TownB second-quest towns) and
the **Randomizer** (`Rando_*` + FileSelect/Options rando pages + reachability
solver). "Seams kept: quest_num in the save schema, `f.dm_rando` lookups
behind a no-op provider. Revisit only on request." Seams are seams — they
make a future re-scope cheap; they are not permission. New original
campaigns / rooms are likewise future-tense until the user schedules them.

---

## Frontier 3 — deterministic seeded replay / TAS-grade reproducibility

**Status: CANDIDATE** — grounded below, but NOT approved. Starting this is a
scope change: route through the proposal protocol at the end of this file.

### Why the state of the art falls short

Frame-exact record/replay is notoriously hard in general engines: float
physics, threaded timing, callback ordering, and RNG shared with rendering
all smuggle hidden state past the input log. Engines rarely guarantee it;
games that want TAS-grade replay usually build a bespoke deterministic core
from day one.

### This repo's specific asset (unusually strong)

- **The original is deterministic by design**: vanilla boot calls
  `random_set_seed(0)` when not randomized — "vanilla runs are
  deterministically seeded" (`docs/gm/ENGINE_SPINE.md` §1.2, citing
  `gml_Script_obj_start_Create.gml:23-31`).
- **The sim core is integer**: 4.4 signed-byte math, fixed 60 Hz tick, and a
  deliberate design ruling that combat resolution stays a synchronous
  in-tick pass because "Godot Area2D ordering is frame-nondeterministic and
  would break probe-exactness" (§III.3 determinism note). The architecture
  already refuses the main sources of nondeterminism.
- **The harness half-exists**: probes drive the world deterministically
  (manual `tick()` loops, synthetic input bypassing `GameInput.poll`,
  `seed(1337)` — `godot/tests/probe_player.gd:17`); the real game has
  `--scene=<Name> --play --frames=N` soaks and a constant input override
  (`--force=<raw NES bitmask>` → `GameInput.force_held`, main.gd ≈ :261,
  game_input.gd:24 "test hook"). What's missing is per-frame input logging,
  not the drive train.
- **The seam is pre-planned**: `core/gm_random.gd` ("rand()&mask semantics,
  seedable") and `core/frame_clock.gd` ("counter1/timer_b equivalents") are
  in the §III.1 target tree, and the step-2 log says they are "deferred
  until they gain a consumer (SceneDirector / **seeded replays**)". This
  frontier is the named consumer.

### What currently fights it (document, don't hide)

| Fact | Impact |
|---|---|
| ~50 gameplay call sites use Godot's **global** `randi()`/`randf()` (bosses, brains, drops, spawners, OW encounters) | One shared stream; call ORDER is hidden state — any new consumer perturbs every sequence. `gm_random` must own gameplay rolls behind Svc. |
| Per-instance anim counters instead of `g.counter1` (GM_ARCHITECTURE §11 known deviation; DEFERRED.md "GM global-frame anim sync"; ENGINE_SPINE §2.7 "known cosmetic divergence") | Cosmetic, but replay-visible if replays are compared visually. Exclude anim phase from state hashes, or migrate to `frame_clock`. GM's own semantics: `counter1 = (counter1+1) & 255`, reset per room, frozen during menus (ENGINE_SPINE §2.5). |
| Floats at the OW encounter-spawn edge (`randf() * TAU` placement, main.gd ≈ :830) | Same-machine determinism fine; cross-machine bit-identity unverified. Scope Tier A to one machine. |
| `Engine.get_physics_frames()` never advances under manual-tick probes (GM_PORTING_PLAYBOOK.md §2) | The replay clock must be injected (`frame_clock`), not read from the engine. |
| Probe re-pinning cost | Moving rolls off the global RNG changes every `seed(1337)`-derived sequence; probe expectations downstream of seeded rolls are harness-derived (not GML literals) and must be re-derived and documented — a z2-change-control + z2-validation-and-qa matter. |

### First three concrete steps (if approved)

1. **`core/gm_random.gd`**: seedable RNG service registered behind Svc,
   mirroring the GM usage patterns (`rand() & mask` rolls); migrate the
   `randi()` sites family-by-family, one probe-pinned slice each — the exact
   facade-forward playbook Frontier 1 proved.
2. **Input-log record/replay hook** on the existing harness: extend the
   `--force=`/`--frames=` pair from one constant bitmask to a per-frame
   bitmask log (record from a played session, replay headless with
   `--scene= --play --frames=N`).
3. **The replay probe**: run one recorded log twice in separate headless
   processes; each run prints an end-state digest (player position/vitals,
   room, kill-memory, RNG state); the probe asserts the digests are
   identical.

### Falsifiable milestone

**Tier A (self-replay)**: one recorded input log of at least 600 frames (the
standard batch-soak length per the change-control checklist) replays
**byte-identically twice** — identical end-state hashes from two separate
headless runs. **Falsifier**: any hash mismatch, or any need to loosen the
hash to pass.

**Tier B (GM-parity replay — OPEN, no milestone)**: replaying the same
inputs in the GM original and the port and getting the same outcomes would
additionally require reverse-engineering the GMS 1.4 runner's PRNG algorithm
and auditing roll-call order — **nothing in this repo documents that PRNG**.
Do not conflate the tiers: Tier A needs no GM PRNG knowledge; Tier B is a
research question. Any public wording must say which tier is meant.

---

## Not pursued

**Probe-suite-as-methodology publishing** (turning the porting/verification
method into a general standard): the user declined this as a goal (session
log, 2026-07-05). Do not invest sessions here; the method already lives in
GM_PORTING_PLAYBOOK.md and the sibling skills for internal use.

---

## Claims discipline — what must be proven before claiming anything publicly

This section governs the frontiers above and any README/announcement/summary
written about this project.

### The rules

1. **Claim → coverage mapping is mandatory.** Any "exact / faithful /
   identical" claim must name the probes that pin it AND link the deviations
   that bound it. The standing deviation registers: **GM_ARCHITECTURE.md
   §11** ("Known intentional deviations: react_sword clank masks partially
   applied (FIRE/THUNDER missing); `f.items & 2` break gate not enforced;
   per-instance anim counters instead of g.counter1") and **DEFERRED.md**
   (the full backlog), plus the §III.6 step notes (e.g. 6-FSM-2: entry-walk
   is a ramped 28f by choice vs GM's flat ±16 over 9f; 6-FSM-4: HoldItem
   classification is a port heuristic, Rescue arc is a port simplification).
2. **Probe evidence counts only if its literals were GML-derived.**
   GM_PORTING_PLAYBOOK.md §3: "Derive expected values from the GML, never
   from the port's output" — the sword-box literals once encoded the port's
   own buggy math and passed for weeks (full incident: z2-validation-and-qa
   §2). A self-referential probe pins bugs, not fidelity. (Policy owner:
   z2-validation-and-qa. For novel content with no GML, the authored
   def/design doc is the source of record — say so, and see Frontier 2
   step 2's note about recording that exception with the owner.)
3. **Feel and visual claims additionally require the user's in-game pass.**
   There is no display in the dev environment; headless runs cannot see.
4. **Unproven = labeled.** Anything short of its milestone stays
   "open"/"candidate" in every written artifact, including progress notes.
5. **Figures carry a date, a re-verify command, and a stated counting
   method** — they drift, and mixed methods manufacture phantom drift: an
   earlier draft of this very rule compared §II.2's 1,896 (raw lines) against
   a non-blank count and reported a ~220-line shrink that a `wc -l` reader
   could not reproduce. Raw (`(Get-Content …).Count` / `wc -l`) vs non-blank
   (`Measure-Object -Line`, which skips blank lines) differ by ~150 lines on
   main.gd alone. The library's absolute main.gd figure lives only in
   z2-architecture-contract (volatile).
6. **This file obeys its own rules**: the status labels above are claims.

### Worked examples (verdicts as of 2026-07-05)

| Proposed public claim | Verdict | What would make it claimable |
|---|---|---|
| "Every enemy family constructs through typed EnemyDef Resources" | **Claimable** — §III.6 5d + probe_services construction-equivalence checks | — |
| "The port is behavior-exact to the GM game" | **Not claimable unscoped** — documented deviations exist (rule 1 registers) | Scope it: "behavior-exact in the probe-pinned systems; deviations listed at <links>" |
| "Player FSM matches PC_update_1" | **Claimable with the deviation list** — probe_player pins the ladder; three §III.6-documented deviations bound it | — |
| "Boss placement is GM-exact" | **Not claimable** — Horsehead frozen at his user-verified offset (numbers: z2-failure-archaeology E1) pending the `Boss_init_2b` derivation; other bosses hand-tuned (DEFERRED.md boss items) | The boss-anchor audit landing with per-boss GML citations |
| "The port is deterministic / replayable" | **Not claimable** — Frontier 3 is CANDIDATE; ~50 global-RNG sites | Tier A milestone (hash-identical double replay) |
| "This codebase is a clean-architecture exemplar" | **Not claimable yet** — §II.2 table non-empty; 74 statics in scripts/ | Frontier 1 milestone (all four conditions) |
| "Randomizer-ready" | **Not claimable** — out of scope; seams (quest_num, `f.dm_rando` no-op provider) are seams, not readiness | User re-opens scope AND a working rando batch ships |

---

## How to propose a new frontier item

1. **Write it as a hypothesis with predicted numbers** and a discriminating
   first experiment — the z2-research-methodology lifecycle (hunch →
   evidence → adopt/defer/supersede), not a vibe.
2. **Classify the scope with z2-change-control.** A new capability or
   content lane is a scope change; the out-of-scope registry (DEFERRED.md
   Systems) is user-owned and only the user re-opens it.
3. **Present to the user in this file's five-part shape**: why SOTA fails /
   this repo's asset / first three steps in this repo / falsifiable
   milestone / proposed status. It enters this file as **CANDIDATE** only
   after user acknowledgment; scheduling is a separate user decision.

## When NOT to use this skill

- **Executing or planning the current migration step** → ARCHITECTURE.md
  §III.6 is the state of record; the step-7 flagship runbook is
  **z2-ui-menus-campaign**; batch classes, gates, and lifecycle are
  **z2-change-control**.
- **How to research or prove something** → **z2-research-methodology**
  (lifecycle) and **z2-analysis-toolkit** (proof recipes).
- **Adding or changing probes, pass/fail policy, the literals rule in
  practice** → **z2-validation-and-qa** (interpretation/instruments:
  **z2-diagnostics-and-tooling**).
- **Debugging a live symptom** → **z2-debugging-playbook**; what already
  went wrong and why → **z2-failure-archaeology**.
- **Environment, binaries, import discipline** → **z2-build-and-env**;
  running/soaking/exporting → **z2-run-and-operate**.

## Provenance and maintenance

Authored **2026-07-05** against: ARCHITECTURE.md (Parts II–IV; §III.6 through
6-SD-2 — re-read same-day after 6-SD-1/2 landed), DEFERRED.md,
docs/gm/ENGINE_SPINE.md §1–2, docs/gm/README.md,
GM_ARCHITECTURE.md §11, GM_PORTING_PLAYBOOK.md §2–3,
godot/resources/enemy_def.gd, godot/core/, godot/services/,
godot/scripts/main.gd + game_input.gd, godot/tests/. Direction facts marked
"session log, 2026-07-05" are user statements from that session; their repo
end-states are cited inline — corroborate before extending them.

Volatile figures (all 2026-07-05) and their re-verification one-liners:

| Fact (2026-07-05) | Re-verify |
|---|---|
| Migration status: player FSM complete; SceneDirector mode-FSM core (6-SD-1/2) done; Boss chain not started; step 7 = UI/menus | `rg -n "\[DONE" ARCHITECTURE.md` — the first §III.6 step without a DONE tag is the live frontier (read the 6-SD-* notes too: slice-level DONEs exist inside a step whose full goal is open) |
| Statics baseline: 74 in `godot/scripts/` + 6 in `services/svc.gd`; Frontier 1 end state = hits only in svc.gd | `rg -n "^\s*static var" godot --glob "*.gd"` |
| Seed fact + citation | `rg -n "random_set_seed" docs/gm/ENGINE_SPINE.md` → §1.2: seeded 0, `gml_Script_obj_start_Create.gml:23-31` |
| Probe size: 344 `check(` call sites across 5 probes (canonical call-site census; a bare `check\(` count adds each probe's `func check(` definition → 349) | `rg -c "^\s*check\(" godot/tests` |
| main.gd / player.gd sizes: churn nightly; absolute figures live in z2-architecture-contract | raw count: `(Get-Content godot/scripts/main.gd).Count` — state the method; `Measure-Object -Line` skips blanks and reads ~150 lower on main.gd |
| Out-of-scope registry wording (quest 2, randomizer, seams) | `rg -n "OUT OF SCOPE" DEFERRED.md` |
| gm_random/frame_clock still unbuilt (candidate seam intact) | `Get-ChildItem godot/core` — only fixed_math/motion_44/cs_sensors/health until Frontier 3 or SceneDirector consumes them |

Maintenance rule: when §III.6 gains DONE entries, rewrite Frontier 1's "first
three steps" from §III.6's remainder (they are its steps, not this file's
invention), and re-run the statics/line-count baselines before quoting any
number above in a new claim.

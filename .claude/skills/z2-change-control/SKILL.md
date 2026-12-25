---
name: z2-change-control
description: >-
  Use when planning, classifying, gating, reviewing, or approving ANY change to
  the z2-gm-port repo (Q:\claude_code\z2-gm-port): deciding whether work is a
  fidelity batch, a behavior-neutral migration slice, a FELT slice, a
  documentation change, or a data re-extraction; checking which gates and user
  approvals apply before/after coding; asking whether something is in scope
  (randomizer, quest 2, cucco, TownB are OUT); changing a probe's expected
  literal; recording a conscious gap or simplification in DEFERRED.md; handling
  a finding that contradicts canon (SUPERSEDED note); or closing out a batch
  (suite green, soaks, eyeball list). Owns the project's non-negotiable rules
  and cites the incidents behind them (full chronicle:
  z2-failure-archaeology). NOT for debugging a live symptom
  (z2-debugging-playbook), interpreting probe output (z2-diagnostics-and-tooling,
  z2-validation-and-qa), doc house style (z2-docs-and-writing), or GML language
  semantics (z2-gml-reference).
---

# z2-change-control — how changes are classified, gated, and reviewed

This repo is a **behavior-exact port** of ZALiA (a GameMaker Studio 1.4 Zelda II
fan-game) to Godot 4.7, now in a **clean-architecture rewrite phase** that must
preserve gameplay exactly. There is **no git repository**: the documents of
record (CLAUDE.md, ARCHITECTURE.md, GM_ARCHITECTURE.md, docs/gm/, DEFERRED.md,
notes/PROGRESS.md) ARE the history. That is why the discipline below is strict:
process is the only safety net.

Every change falls into exactly one of five classes, each with its own gates.
Classify first, then run that class's runbook. When in doubt, escalate to the
stricter class.

## Vocabulary (defined once, used everywhere)

| Term | Meaning |
|---|---|
| **GM / GML** | GameMaker Studio 1.4 / GameMaker Language. The original game's decompiled GML lives in `extracted/code/` (2,066 `.gml` files) — the behavioral ground truth. |
| **data.win** | The compiled GM asset+code bundle at `game/data.win` — the ultimate source artifact. |
| **UTMT** | UndertaleModTool, the decompiler (`tools/UTMT_CLI/UndertaleModCli.exe`). `extracted/` is its regenerable output — **never hand-edit it**. |
| **4.4 fixed point** | GM speeds are signed bytes: value/16 px per frame, wrapped `& 255` (so 224 = −2 px/f). Implemented in `godot/core/fixed_math.gd`. |
| **probe** | A deterministic headless behavioral test script in `godot/tests/` (fixed seeds, manual tick loops, exact-value asserts). Seven probes: `probe_services`, `probe_player`, `probe_enemy_ai`, `probe_palace`, `probe_overworld`, `probe_load_all`, `probe_ui` (added 2026-07-05 — the UI-campaign sanctioned exception). Per CLAUDE.md, "the probe suite is the contract". |
| **soak** | Running the real game scene headless for N physics frames via main.gd's CLI hooks (`--scene=<Name> --play --frames=N`) and checking for script errors / sane final state. Exercises the real spawn pipeline, unlike probes. |
| **fidelity batch** | A campaign of fixes making port behavior match GM behavior, driven by user-reported feel symptoms, each root-caused in the decompiled GML. |
| **behavior-neutral slice** | A rewrite-phase refactor (strangler-fig migration step) whose gameplay output is byte-identical to before. |
| **felt slice** | Any change the player can feel: new mechanics, timing, motion, visible or audible behavior — including changes that make the port MORE GM-exact. |
| **canon** | The five port-established facts in `docs/gm/README.md` ("Canon" section) that override any contradicting note: 4.4 signed-byte speeds; data-spawn (x,y) = instance TOP-LEFT; PC sword boxes anchor at PC centre + sword-vs-world = SCS point scan; `timer_b` = 21-frame slow units (iframes count in units); bosses have no gravity. Cite it, never fork it. |
| **SCS** | The sword-vs-world tile scan: 1–2 sampled points, not a box overlap (canon #3). |
| **timer_b** | GM's slow clock, period 21 frames. Some durations (PC iframes = 4) count in timer_b UNITS, not frames. |
| **SUPERSEDED note** | The in-place annotation marking an earlier documented ruling as overturned, with the reason. Never a silent overwrite or deletion. Worked example: GM_ARCHITECTURE.md §1 (the centre-anchor reading); whole-file example: the header of `notes/ARCHITECTURE.md`. |
| **DEFERRED entry** | A line in `DEFERRED.md` recording a conscious gap or simplification plus its restore condition. DEFERRED.md is the project's ONLY backlog. |
| **eyeball list** | The end-of-batch message telling the user exactly what to verify visually in-game. Mandatory because this environment has no display — headless screenshots do not work; every visual claim needs the user's eyes (CLAUDE.md). |
| **plan-doc** | A pre-implementation research document: GML ground truth with citations → phased plan → verification strategy. Worked examples: `notes/COMBAT_FIDELITY_PLAN.md`, `notes/SPAWNER_PLAN.md` (note its header: "researched 2026-07-03, no code yet"). |
| **[V] / [P] / [?]** | docs/gm verification markers: read from decompiled source / additionally pinned by a named probe / inferred-not-verified ([?] is banned from core doc sections). |

## The change taxonomy — gates table

| # | Class | Trigger | Gate BEFORE coding | Gate DURING | Gate AFTER | User gate |
|---|---|---|---|---|---|---|
| 1 | **Fidelity batch** | User-reported symptom, or a DEFERRED fidelity item scheduled in | Root-cause in the GML (`extracted/code/`), write/extend a plan-doc citing exact scripts | Implement all phases; probe-pin each mechanic with GML-derived literals | Full probe suite + scene soaks + docs/DEFERRED updates | End-of-batch **eyeball list**; user play-tests the batch |
| 2 | **Behavior-neutral migration slice** | Rewrite work per ARCHITECTURE.md §III.6 | Architecture doc for the affected system **agreed with the user first** (docs gate coding) | Probes green at EVERY step; strangler-fig (facade-forward, then migrate call sites) | Byte-identical claim recorded in the §III.6 migration log; full suite + soaks | Eyeball list (visual regressions still possible) |
| 3 | **FELT slice** | Any change the player can feel | Everything in class 2, PLUS declare it felt up front | Same as class 2; probe-pin the new behavior from the GML | Same as class 2; §III.6 log entry marked "(felt)" | **Explicit user playtest gate** — do not build dependent work on it until the user has played it |
| 4 | **Documentation change** | New GM findings, doc corrections | Read the source you cite | Every claim carries a citation (`gml_Script_name.gml:lines` or `meta/*.json`) or a `[?]` label (backlog notes only); canon conflicts get a SUPERSEDED note | Cross-check against canon and the discrepancy ledger (docs/gm/README.md) | None, unless it is an architecture doc gating a rewrite step (then: user agreement) |
| 5 | **Data re-extraction** | Extractor fix, new table needed in `godot/data/` | Understand WHY output will change (extractors are deterministic) | Re-run the extractor; **byte-diff old vs new output** where possible; explain every diff | Run downstream probes (full suite — extraction bugs surface far away) | Eyeball list if any visual data changed (palettes, sprites, spawns) |

### Classifying: which class am I in?

Work top-down; first match wins, and **felt trumps neutral**:

1. Touching only `.md` docs → class 4.
2. Re-running anything in `scripts/` (`extract_*.py`, `extract_all.csx`,
   `dump_sprites_order.csx`, `bake_sprites_meta.py`) or regenerating
   `godot/data/*.json` / `extracted/` → class 5 (plus whatever class consumes
   the new data).
3. Godot code change that alters anything the player can feel → class 3.
   This includes "the port was wrong, GM does X" corrections — those are
   class 1 (fidelity), which is inherently felt and carries the eyeball/playtest
   gate by construction.
4. Godot code restructuring with byte-identical gameplay → class 2. If you
   cannot honestly make the byte-identical claim, it is class 3.
5. Port behavior ≠ GM behavior, symptom-driven → class 1.

Boundary example (repo-verified in ARCHITECTURE.md §III.6): moving the
scene-entry auto-walk out of main.gd into a player FSM state while keeping the
tuned 28-frame walk identical was **behavior-neutral** (step 6-FSM-2); changing
that walk to GM's flat 9-frame cadence would be a **felt slice** and is
was parked as an "optional later felt-slice" (done 2026-12-22, Wave 5
W5-PLAYER, under the user's ruling to match the original everywhere). The DROWN sink sequence
(6-FSM-3) and HoldItem/Rescue (6-FSM-4) are logged "(felt)" — the pattern to
copy.

## The non-negotiables

Each rule below has a WHY and the incident that made it law. These may not be
routed around by any session or skill.

### N1. Never float-ify the 4.4 signed-byte math

Rule (CLAUDE.md hard rule, verbatim): "The 4.4 signed-byte math
(`core/fixed_math.gd`) is the gameplay — never float-ify it. Port GM constants
verbatim."

WHY: the wraparound (`& 255`), sub-pixel carry, and negative-speeds-as-large-
bytes (224 = −2 px/f) produce the exact movement feel. A float approximation
diverges after a handful of frames and every downstream probe literal becomes
meaningless. Canon #1; the docs/gm/README discrepancy ledger records that an
"8.8 fixed point" reading was formally REJECTED — the format is 4.4 signed
byte, settled, do not re-litigate.

### N2. Never guess GM behavior

Rule (CLAUDE.md hard rule, verbatim): "Never guess at GM behavior: read the
script in `extracted/code/`, or say which file is needed." If the file is
missing from extraction, NAME it (ARCHITECTURE.md Part IV is the gap register)
— do not interpolate.

Incident — the spawn-anchor wrong ruling (the costliest class of failure;
full chronicle + reopen conditions: **z2-failure-archaeology E1**): an earlier
reading concluded data-spawn (x,y) was the instance CENTRE from sprite-origin
inspection alone; it shifted every data spawn 8px and stands SUPERSEDED in
GM_ARCHITECTURE.md §1 — the TOP-LEFT ruling was proven only by reading the
full `GameObject_create` code path AND by terrain corroboration. Moral: a
mechanism theory must be proven by the actual code path end-to-end plus an
independent corroboration — never by inspecting one artifact in isolation.
(The boss-side residue — bosses re-anchor via `Boss_init_2b`; Horsehead frozen
pending the DEFERRED boss-anchor audit — is recorded in E1.)

### N3. Probe expected-value changes require a GML derivation — never the port's own output

Rule (GM_PORTING_PLAYBOOK.md §3, verbatim): "Derive expected values from the
GML, never from the port's output." Changing any probe's expected literal
requires showing the GML derivation (script + lines + arithmetic) in the change
description or plan-doc. "The port now outputs X" is never a justification.

Incident (full record: z2-validation-and-qa §2): the sword-box probe literals
were computed from the port's own (buggy) math and **passed for weeks while
the sword anchor was 8px off** — an implementation-derived assert converts the
suite from a contract into a mirror. Treat this as the single most
load-bearing rule in the project; the user has singled it out as such
(session-log claim, 2026-07-05 — the written rule and incident are repo text,
playbook §3).

Corollary: never weaken, skip, or delete a failing probe assert to get green.
A red probe means either your change is wrong or the literal's GML derivation
was wrong — resolve by reading GML, and if the old literal was underived,
derive it now.

### N4. Documentation gates coding (rewrite phase)

Rule (user directive, 2026-07-04 — the rewrite mode shift): in the
clean-architecture rewrite, no implementation for a system until the
architecture documentation for that system is written and agreed with the
user. Repo evidence of the practice: ARCHITECTURE.md opens with "Status:
documentation phase — no code changes accompany this document"; each §III.6
migration step names the doc it was built from (the player FSM slices cite
docs/gm/PLAYER_AI.md §1, which docs/gm/README.md calls "the FSM source
material for migration step 6"); fidelity batches used the same pattern
earlier via plan-docs (`notes/SPAWNER_PLAN.md`: "researched 2026-07-03, no
code yet").

WHY: this project's failures were almost all reading failures, not coding
failures (see N2, N3). Forcing the read + user agreement first is what caught
the anchor model, the id-space confusion, and the timer-unit misread before
they could be re-implemented a second time.

### N5. SUPERSEDED notes, never silent overwrites

Rule (docs/gm/README.md, verbatim): "If a source read genuinely contradicts
canon, the finding gets a SUPERSEDED note (the GM_ARCHITECTURE §1 pattern) —
never a silent overwrite."

The worked example, GM_ARCHITECTURE.md §1: the overturned centre-anchor
reading is kept, in place, in parentheses — what it claimed, why it seemed
right ("held for the visual origin"), what it broke ("shifted every data spawn
8px left/up"), and the word SUPERSEDED. Whole-document version:
`notes/ARCHITECTURE.md` carries a dated SUPERSEDED header pointing at its
replacement (docs/gm/) and naming a known error it contains, "Kept for
history."

WHY: with no version control, silently rewriting a doc destroys the only
record that a wrong theory ever existed — and wrong theories here have a habit
of being re-derived by the next reader from the same misleading surface
evidence. The SUPERSEDED note is the vaccine. Procedure when you contradict an
existing written ruling: (1) prove the new ruling per N2; (2) annotate the old
text in place with a SUPERSEDED note + date + pointer to the proof; (3) update
canon/docs that repeated the old ruling; (4) sweep DEFERRED.md and reword any
items built on the old ruling (see the boss spawn-anchor item, "reworded
2026-07-04 after the top-left ruling").

### N6. Run the probes after every change; kill wedged Godot processes

Rule (CLAUDE.md hard rules): "Run the probes after every change" — all seven —
and "Kill stray Godot processes after batches (they wedge)."

The commands (repo root = `Q:\claude_code\z2-gm-port`; binary path per
CLAUDE.md):

```powershell
cd Q:\claude_code\z2-gm-port
# The whole suite -- use the shipped runner (watches verdict lines, kills
# wedged processes, budgets probe_enemy_ai separately):
powershell -File .claude\skills\z2-diagnostics-and-tooling\scripts\run_all_probes.ps1
# One probe by hand -- same shape for all seven (services, player, enemy_ai,
# palace, overworld, load_all, ui):
Q:/godot_v4.7/Godot_v4.7-stable_win64_console.exe --headless --path godot -s tests/probe_services.gd
```

Wedge caveat: **probe_player prints `PROBE_PLAYER_OK` then never exits** (its
`quit()` is unreachable — observed 2026-07-05); judge it by the token and kill
the process, never wait on its exit code (z2-diagnostics-and-tooling §1.5 —
the runner above handles this for you).

Harness facts that gate this working (mechanism details:
z2-architecture-contract §2.2, z2-diagnostics-and-tooling §2.4): project
autoloads neither instance nor compile under `godot -s` — probes reach
services via the `Svc` static locator after `ServiceBoot.install(get_root())`;
after adding any `class_name` file run `--headless --import` once or headless
runs will not see it; hung headless Godot processes burn CPU forever and
starve later runs, so after each batch:

```powershell
Stop-Process -Name 'Godot*'
```

(playbook §2, verbatim advice). For interpretation of probe output, long-probe
handling, and pass/fail policy, use z2-diagnostics-and-tooling and
z2-validation-and-qa — this skill only mandates THAT the suite runs and is
green.

## Approval boundaries — what the user decides

| Decision | Who approves | Source |
|---|---|---|
| Architecture doc for a rewrite system (before its code) | **User** ("agreed" per the 2026-07-04 rewrite directive) | N4 above |
| Any felt change shipping / dependent work building on it | **User playtest** | ARCHITECTURE.md §III.6 ("each a *felt* change, user-playtested") |
| End of any batch | **User eyeball pass** against the delivered list | CLAUDE.md; playbook §3 ("Full regression + a live soak after every batch, no exceptions") |
| Scope changes — adding, dropping, or re-opening scope | **User only** | DEFERRED.md, ARCHITECTURE.md §I.14 |
| Deliberate deviation from GM data for playability | Decide deliberately, WRITE IT DOWN (DEFERRED entry with restore condition); felt deviations still get the playtest gate | playbook §3 ("When GM data fights playability, choose deliberately and write it down") |

### Out-of-scope registry (2026-07-04 decision; REVISED by user 2026-07-17)

The original 2026-07-04 registry parked the randomizer and quest 2. The user
UNPARKED both on 2026-07-17 ("Weekend is here… quest 2 / randomizer
development"): **quest 2 SHIPPED as task #198** (both GM entry paths, the 7
alternate tile files, spawn/boss/story threading — DEFERRED.md's "Quest-2
residue (#198)" section lists the conscious gaps), and **the randomizer is
being ported** under tasks #200-201 (RANDOMIZER_PLAN R0-R3). (Cucco mode +
TownB had already been unparked/shipped in #183 — quest-1 content.)

Still gated:

| Gated | Includes | Notes |
|---|---|---|
| **R5 structural randomizers** | dungeon-room / dungeon-location / town-location shuffles | HIGHEST RISK — own user gate per RANDOMIZER_PLAN |
| **Rando runtime (until R1)** | `f.dm_rando` consumers | the no-op provider stays until the R1 overlay reader lands |

Scope changes remain USER-ONLY decisions. If a task seems to require touching
a gated area, the correct move is: build around the seam, record the boundary
in DEFERRED.md if new, and surface the collision to the user — never quietly
expand scope.

## DEFERRED.md discipline

- **Every conscious gap, simplification, or skipped GM behavior gets a
  DEFERRED.md entry with its restore condition.** Model entry: DEFERRED.md's
  react_sword item — what was skipped, why, and exactly what event un-defers
  it (quoted in full as the template exemplar in z2-docs-and-writing §6.3).
- **DEFERRED.md is the ONLY backlog.** Zero inline TODOs policy: no TODO /
  FIXME / HACK markers in port code. Verified 2026-07-05:
  `Get-ChildItem Q:\claude_code\z2-gm-port\godot -Recurse -Filter *.gd | Select-String -Pattern 'TODO|FIXME|HACK|XXX'`
  returned zero matches. Keep it that way — if you are tempted to write a
  TODO, write a DEFERRED entry instead (or fix it now).
- Do not create parallel backlog files, "notes to future self" docs, or
  per-skill task lists. Plans that complete get their header updated in place
  (see COMBAT_FIDELITY_PLAN.md's "ALL 8 PHASES COMPLETE" banner).
- Scheduling OUT of the ledger is also governed: "DEFERRED.md items get
  scheduled into the step that owns their system" (ARCHITECTURE.md §III.6
  tail) — pull an item when its owning migration step or fidelity batch comes
  up, and check it off when it lands.
- Design decisions that LOOK like bugs are recorded so nobody "fixes" them —
  e.g. the preserved SwordHB +2 xoff NES exploit ships active
  (GM_ARCHITECTURE.md §5), and the react_sword deferral above. Check
  DEFERRED.md and the docs before "fixing" any surprising behavior.

## How a batch ends (checklist)

A batch — fidelity batch or migration slice — is DONE only when all of these
hold:

1. **Full probe suite green** — all seven probes, commands in N6, judged per
   z2-validation-and-qa §3's policy: success token + zero `  FAIL` lines +
   **zero `SCRIPT ERROR:` lines in stderr** + runtime OK count reconciled
   against the static census (a token can print while a script error silently
   skips a whole check block — z2-diagnostics-and-tooling §1.5). Any expected-
   literal change carries its GML derivation (N3).
2. **Scene soaks clean** — run the real scene headless through the actual
   spawn pipeline; expect the final `QUIT frames=… final_room=…` line and no
   script errors above it:

   ```powershell
   cd Q:\claude_code\z2-gm-port
   Q:/godot_v4.7/Godot_v4.7-stable_win64_console.exe --headless --path godot -- --scene=TownA_007 --play --frames=600
   Q:/godot_v4.7/Godot_v4.7-stable_win64_console.exe --headless --path godot -- --scene=PalcA_016 --play --frames=600
   ```

   (Flags verified against `godot/scripts/main.gd`: `--scene=` picks the
   scene, `--play` spawns the player, `--frames=N` runs N physics frames then
   quits with the QUIT line. Pick soak scenes that exercise what you touched;
   town + palace is the customary minimum.)
3. **No wedged processes** — `Stop-Process -Name 'Godot*'` (N6).
4. **DEFERRED.md updated** — new conscious gaps entered with restore
   conditions; landed items checked off.
5. **Docs of record updated** — new GM findings into GM_ARCHITECTURE.md /
   docs/gm/* with citations (class-4 gates apply); migration slices get their
   §III.6 log entry in ARCHITECTURE.md (status, what moved, probe deltas,
   felt/neutral label); contradicted rulings get SUPERSEDED notes (N5).
6. **Eyeball list delivered** — tell the user exactly which scenes to enter
   and what to look at (CLAUDE.md: "end each batch by telling the user what to
   verify visually in-game"). For felt slices, this is an explicit playtest
   request, and dependent work waits for the verdict (class-3 gate).

## When NOT to use this skill

This skill is the gatekeeper, not the encyclopedia. Go to the sibling that
owns the work:

- **z2-debugging-playbook** — a live symptom needs triage ("sword feels
  wrong", "enemy spawns shifted").
- **z2-failure-archaeology** — the full settled-incident ledger
  (symptom → root cause → evidence); this skill only cites the incidents that
  justify its rules.
- **z2-architecture-contract** — the target design, invariants, and component
  patterns you must not violate while implementing.
- **z2-gml-reference** — GM 1.4 runtime semantics, GML reading traps, id
  spaces, navigating `extracted/`.
- **z2-config-and-flags** — debug keys, CLI flags, HOME_SCENE, data JSON
  inventory, mod_* flags.
- **z2-build-and-env** — recreating the environment, binaries, import
  discipline details.
- **z2-run-and-operate** — running the game/viewer, the full re-extraction
  pipeline mechanics, export.
- **z2-diagnostics-and-tooling** — executing and interpreting probes,
  measurement tooling.
- **z2-validation-and-qa** — probe inventory/counts, add-a-probe checklist,
  evidence-bar details, soak/eyeball templates.
- **z2-docs-and-writing** — citation/marker mechanics and house style for the
  docs this skill requires you to update.
- **z2-ui-menus-campaign** — the migration step 7 (UI/menus) campaign
  specifics.
- **z2-analysis-toolkit / z2-research-methodology / z2-research-frontier** —
  proof recipes, hypothesis lifecycle, and beyond-scope research directions.

Use THIS skill to decide what class a piece of work is, which gates and
approvals it must pass, whether it is in scope, and when it is allowed to be
called done.

## Provenance and maintenance

Written 2026-07-05 from repo ground truth. Primary sources: CLAUDE.md (hard
rules), GM_PORTING_PLAYBOOK.md §3–4 (verification discipline, process shape),
ARCHITECTURE.md §II.3 + §III.6 (must-survive semantics; migration log with
felt/neutral labels), docs/gm/README.md (canon, conventions, discrepancy
ledger), GM_ARCHITECTURE.md §1 (SUPERSEDED worked example), DEFERRED.md
(backlog + out-of-scope registry), notes/ (plan-doc examples, superseded-doc
example), godot/scripts/main.gd (soak flags), godot/tests/ (probe inventory).
The 2026-07-04 rewrite directive and 2026-07-04 scope decision are user
decisions; their dates and end states are recorded in ARCHITECTURE.md §I.14
and DEFERRED.md as cited above.

Volatile facts — re-verify before relying. (Copy-paste caveat: `\|` inside
the table cells below is **markdown escaping** — when copying a
`Select-String` pattern out of the table, un-escape it to a bare `|`; in .NET
regex `\|` is a literal pipe and the pattern will match nothing, which for the
"expect no output" rows would silently false-pass.)

| Fact (as of 2026-07-05) | Re-verify with |
|---|---|
| Hard rules unchanged | `Get-Content Q:\claude_code\z2-gm-port\CLAUDE.md` |
| Canon list (5 items) unchanged | `Select-String -Path Q:\claude_code\z2-gm-port\docs\gm\README.md -Pattern 'Canon' -Context 0,14` |
| Six probes exist | `Get-ChildItem Q:\claude_code\z2-gm-port\godot\tests\probe_*.gd` |
| Godot 4.7 binary path valid | `Test-Path Q:/godot_v4.7/Godot_v4.7-stable_win64_console.exe` |
| Zero inline TODOs holds | `Get-ChildItem Q:\claude_code\z2-gm-port\godot -Recurse -Filter *.gd \| Select-String -Pattern 'TODO\|FIXME\|HACK\|XXX'` (expect no output) |
| Out-of-scope registry unchanged | `Select-String -Path Q:\claude_code\z2-gm-port\DEFERRED.md -Pattern 'OUT OF SCOPE'` |
| Migration/slice status (moves fast — was through 6-FSM-4 + 6-SD-2 on 2026-07-05) | read ARCHITECTURE.md §III.6 — it is the live log; do not trust this skill for current step status |
| Soak CLI flags unchanged | `Select-String -Path Q:\claude_code\z2-gm-port\godot\scripts\main.gd -Pattern '\-\-frames=|\-\-play|\-\-scene='` |

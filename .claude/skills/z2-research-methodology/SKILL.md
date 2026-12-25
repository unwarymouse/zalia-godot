---
name: z2-research-methodology
description: >-
  Use when investigating an unexplained behavior in the z2-gm-port repo
  (Q:\claude_code\z2-gm-port): forming or testing a hypothesis about a
  GameMaker mechanic, root-causing a user feel-report ("feels off", "biased",
  "too fast", "sinks into the floor"), deciding whether a finding is PROVEN
  enough to adopt, handling a probe failure or a weird GML constant or an
  extraction diff, choosing between adopting / deferring / superseding an
  idea, or retiring a wrong ruling. Owns the research PROCESS: the evidence
  bar, hypothesis-predicts-numbers-before-running, the 7-stage idea
  lifecycle, the one-mechanism bar, the adversarial pass, and where good
  ideas historically came from. NOT for the concrete proof techniques
  themselves (z2-analysis-toolkit), live-symptom triage tables
  (z2-debugging-playbook), the settled incident ledger
  (z2-failure-archaeology), or change gates/approvals (z2-change-control).
---

# z2-research-methodology — how a hunch becomes an accepted result here

This repo is a **behavior-exact port** of ZALiA (a GameMaker Studio 1.4
Zelda II fan-game, decompiled into `extracted/`) to Godot 4.7, now in a
clean-architecture rewrite that must preserve gameplay exactly. There is
**no git repository** — the documents of record ARE the history, which is
why every investigation must end in a written, citable state. This skill is
the discipline that turns "something feels wrong" or "this constant looks
weird" into exactly one of three recorded outcomes: **ADOPTED**,
**DEFERRED**, or **SUPERSEDED/REJECTED**. There is no fourth state.

Vocabulary used below (defined once):

| Term | Meaning |
|---|---|
| **GML** | GameMaker Language. The decompiled source in `extracted/code/` (2,066 `.gml` files) is the behavioral ground truth. |
| **probe** | A deterministic headless test in `godot/tests/` (fixed seed, manual tick loop, exact-value asserts). Six probes; per CLAUDE.md "the probe suite is the contract". |
| **4.4 fixed point** | GM speeds are signed bytes: value/16 px per frame, wrapped `& 255` (224 = −2 px/f). |
| **canon** | The five port-established facts in `docs/gm/README.md` § "Canon" — they override any contradicting note. |
| **SUPERSEDED note** | In-place annotation retiring an earlier documented ruling, with the reason. Never a silent overwrite. |
| **feel-report** | The user describing a gameplay symptom from playtesting ("hitboxes biased right"). |
| **felt slice** | Any change the player can feel — gets an explicit user-playtest gate (see z2-change-control). |
| **SCS** | The sword-vs-world check: a 1–2 sampled-POINT tile scan, not a box overlap (canon #3). |
| **plan-doc** | A pre-implementation research document: GML ground truth with citations → phased plan → verification. Worked examples: `notes/COMBAT_FIDELITY_PLAN.md`, `notes/SPAWNER_PLAN.md`. |

## The evidence bar (what "proven" means in this repo)

A claim about GM behavior is accepted at three escalating tiers, matching
the `[V]/[P]/[?]` markers defined in `docs/gm/README.md` § "Conventions":

1. **[V] Read from the decompiled source** — the exact
   `gml_Script_*.gml` file and lines are cited. Minimum bar for any
   mechanism claim in a doc of record.
2. **[P] Additionally probe-pinned** — a probe asserts the behavior with
   literals **derived from the GML, never read back from the port's
   output** (the project's load-bearing rule; full statement + the
   sword-box "passed for weeks" incident: z2-validation-and-qa §2).
   Changing a probe's expected literal therefore always requires a GML
   derivation/citation — "the port now outputs X" is never a reason.
   The in-repo convention marker: `godot/tests/probe_services.gd` comments
   its EnemyDef literals "(GML-derived, not read back from the port's
   output -- see the playbook)".
3. **User eyeball** — this environment has no display; headless
   screenshots do not work. Every VISUAL claim needs the user's eyes
   (CLAUDE.md hard rule: end each batch by telling the user what to
   verify in-game).

`[?]` (inferred, not source-verified) is **banned from core doc sections**
— it may only appear in explicitly-labeled backlog notes
(docs/gm/README.md § "Conventions").

---

## The lifecycle: 7 stages, each with an exit criterion

Run every investigation through this pipeline in order. Do not skip
stages; do not adopt at stage 4.

### Stage 1 — TRIGGER

An investigation starts from one of four legitimate triggers:

| Trigger | What it looks like | Historical example |
|---|---|---|
| **User feel-report with a specific symptom** | "biased right", "half a block", "knee-deep" | Each of those three pointed at ONE exact constant (playbook §5) |
| **Probe failure** | An assert with exact values goes red | A probe failing during a "behavior-neutral" migration step means the step was **NOT neutral** — treat it as a discovery, not an obstacle to silence |
| **A "weird constant" while reading GML** | `hspd = 224` on something that moves left | Any weird large constant assigned to hspd/vspd is a negative 4.4 speed (playbook §1) |
| **An extraction diff** | Re-running an `scripts/extract_*.py` extractor after an evaluator fix changes row counts | Normalizing assignment-form calls (`_dk = data_spawn(...)`) recovered 172 item spawns + 82 exits in one diff (notes/PROGRESS.md, session 10) |

Rules at this stage:

- **Believe the specific symptom** (playbook §5). Do not generalize "it
  feels wrong" into "physics is broken" — the user's exact words are data.
  "Biased right" meant literally that: 7 px reach right vs 22 left
  (GM_ARCHITECTURE.md §5).
- When something "feels off-center", **audit anchors first** — three
  separate feel-reports were each an anchor mistranslation off by exactly
  ww/2 or hh/2 (playbook §1, "The coordinate model is the #1 source of
  'feels off' bugs").

**Exit criterion:** the symptom is written down verbatim, plus one
sentence stating what observation would count as "explained".

### Stage 2 — HYPOTHESIS

State the candidate cause **as a GM mechanism**, together with the exact
GML file(s) that would confirm or refute it.

- The repo's standing rule (CLAUDE.md hard rules): **never guess at GM
  behavior — read the script in `extracted/code/`, or say which file is
  needed.** If the file you need is not in `extracted/`, STOP and name it
  to the user; do not proceed on inference.
- Find the files: grep `extracted/code/` (names keep their
  `gml_Script_`/`gml_Object_` prefixes); resolve script ids via
  `extracted/meta/scripts_index.json`, sprite ids via
  `extracted/meta/sprites_order.txt`, object ids via
  `extracted/meta/objects_order.txt`. Never trust a name prefix
  (playbook §1 — `SpBaA` is the *Bago* spawner, `MoblB` is "Grunt").
- Read the **whole lifecycle together** (`init1/init2/update/udp/draw`) —
  a hypothesis about one script in isolation misses override order
  (playbook §1).

**Exit criterion:** the hypothesis names ≥1 specific `gml_Script_*.gml`
file that exists in `extracted/code/` (or you have escalated the missing
file by name). See also the quality bar checklist below.

### Stage 3 — PREDICTION

The mechanism must **predict numbers before you run anything**: pixel
offsets, frame counts, byte values, row counts.

Worked predictions from the record:

- Top-left spawn anchor predicts `xl == data x` **exactly**, and that
  DthMt octoroks (data x ≡ 0 mod 16) sit exactly inside 16-px floor
  notches (GM_ARCHITECTURE.md §1).
- Iframes-in-`timer_b`-units predicts ~84 frames of invulnerability
  (4 units × 21-frame clock), not 4 frames (GM_ARCHITECTURE.md §4).
- Centre-anchored sword predicts symmetric spans: facing right
  [xl+16, xl+31], facing left [xl−14, xl+1] (GM_ARCHITECTURE.md §5).

A hypothesis that cannot commit to a number before the experiment is not
ready to test — refine it or split it.

**Exit criterion:** at least one written number that the nearest rival
theory does NOT also predict.

### Stage 4 — TEST

- **For feel bugs: build the probe repro FIRST**, before any fix
  (playbook §3). The pattern is a minimal, deterministic setup that shows
  the symptom in as few ticks as possible — "Geldarm won't scrunch"
  became a one-frame probe repro before the fix, and that same repro then
  caught two later regressions. The repro is a permanent asset; the fix
  is not the deliverable of this stage.
- Then run the **discriminating experiment** — the one whose outcome
  differs between your hypothesis and its rival. The concrete techniques
  (GML round-trip tracing, grid mini-interpreters, PIL pixel-extent
  measurement, terrain corroboration, 4.4 derivations) live in
  **z2-analysis-toolkit** — this skill only owns the order of operations.
- If the numbers diverge from the prediction: the hypothesis is dead.
  Go back to stage 2, and **record the dead hypothesis** where the next
  reader will find it (plan-doc, or the discrepancy ledger if it was ever
  believed) — see stage 7.

**Exit criterion:** experiment executed; measured numbers written next to
predicted numbers; match or divergence stated explicitly.

### Stage 5 — THE ONE-MECHANISM BAR

The accepted mechanism must explain **ALL observations, including the
negatives** — the observations that did NOT fit the old theory.

The worked contrast (the costliest lesson in the repo):

- The centre-anchor spawn ruling explained the *sprite origins* (placement
  sprites are centre-origined) — but NOT the terrain fit. DthMt octoroks
  straddling notch boundaries was the unexplained negative left over.
- The correct top-left theory explained the origins AND the terrain fit
  exactly (the origin round-trips and cancels — GM_ARCHITECTURE.md §1).

**The compensation-hack smell:** if adopting your mechanism requires a
"+N to make it line up" adjustment ANYWHERE, the mechanism is wrong one
layer up. Under the centre-anchor ruling, one spawner stream needed a
+8/+8 compensation to look right (session log, 2026-07-04) — that hack
was the tell. The port's final spawn path has zero compensation offsets:
`_place_spawn` is a plain top-left placement (GM_ARCHITECTURE.md §1;
`godot/scripts/main.gd`).

**Exit criterion:** every observation from stages 1–4 is enumerated, each
is checked off against the mechanism, none is left unexplained, and no
compensation constant exists anywhere in the proposed change.

### Stage 6 — ADVERSARIAL PASS

Before adopting, assign yourself the refutation. Answer in writing:

1. **What ELSE explains every observation?** Name the strongest rival and
   the checkable difference that kills it.
2. **What does my theory predict that I have NOT checked?** Pick one such
   prediction and check it now.

In the spawn-anchor arc this pass is what surfaced the boss exception:
top-left predicts EVERY data spawn lands at raw data coords — checking
bosses found `Boss_init_2b` re-running `set_xy` against arena geometry
after a deferred sprite swap (`extracted/code/gml_Script_Boss_init_2b.gml`).
The exception was documented and parked instead of silently absorbed
(DEFERRED.md "Boss spawn-anchor audit").

**Exit criterion:** one novel prediction checked; the nearest rival
explicitly distinguished; any exception documented as an exception.

### Stage 7 — OUTCOME (exactly one of three)

Every investigation ends in exactly one recorded state. **Silent
abandonment is banned** — an idea that just evaporates will be re-fought
by a future session at full cost.

| Outcome | What it requires | Where it is recorded | Worked examples |
|---|---|---|---|
| **ADOPTED** | Implemented + probe-pinned with GML-derived literals + documented in the owning doc (and promoted to canon if load-bearing) | Owning doc (GM_ARCHITECTURE.md, docs/gm/*, ARCHITECTURE.md §III.6 migration log); probe in `godot/tests/`; canon list in docs/gm/README.md | Top-left spawn anchor: GM_ARCHITECTURE §1 + canon #2 + the "SPAWN ANCHOR" block in probe_enemy_ai.gd |
| **DEFERRED** | A DEFERRED.md entry with a **falsifiable restore condition** — the exact future event that re-opens it | `DEFERRED.md` (the project's ONLY backlog — never grow a private one) | `react_sword` masks intentionally not applied — "Revisit when spells land" (they'd make 3 enemies unkillable until FIRE/THUNDER exist); boss-anchor audit — hand offsets "re-derived during the boss draw-model sweep" |
| **SUPERSEDED / REJECTED** | A SUPERSEDED note at the site of the old ruling, or a discrepancy-ledger line, so nobody re-litigates | The doc that held the wrong ruling (GM_ARCHITECTURE §1 pattern; whole-file: `notes/ARCHITECTURE.md` header), or docs/gm/README.md § "Discrepancy ledger" | Ledger: "CrHoA = Cross Hook" rejected (it's CrystalHolder); "8.8 fixed point" rejected (it's 4.4 signed byte) |

Adoption is also a CHANGE, so it runs through the applicable gates
(fidelity batch / neutral slice / felt slice) — **z2-change-control** owns
that taxonomy; do not route around it. Two outcome rules that live here:

- If a finding genuinely contradicts **canon** and survives the
  adversarial pass: the old ruling gets a SUPERSEDED note, never a silent
  overwrite (docs/gm/README.md § "Canon") — and see Escalation below,
  because flipping canon is a stop-and-ask event.
- If the investigation must stop mid-pipeline (out of scope, blocked on a
  missing file, superseded by priorities): park what is known as a
  DEFERRED entry with a restore condition. That IS an outcome.

---

## Hypothesis quality bar (checklist)

Before spending any effort at stage 4, a hypothesis must pass all four:

- [ ] **Names the GML source** — the specific `gml_Script_*.gml` file(s)
      in `extracted/code/` that would confirm it (or the missing file is
      named and escalated).
- [ ] **Predicts ≥1 number** — a px offset, frame count, byte value, or
      row count, written down before running anything.
- [ ] **Distinguishes itself from the nearest rival** by a checkable
      difference (an observation the rival gets wrong).
- [ ] **States what would falsify it** — the measurement that, if seen,
      kills it.

Example of a PASSING hypothesis: "Data-spawn (x,y) is the instance
top-left. Source: `gml_Script_GameObject_create.gml` (args named
`_XL/_YT`, stashed as `spawn_xl/yt`) + `gml_Script_set_xy.gml`
(`xl = x − sprite_index_xoff`). Predicts: `xl == data x` exactly, so
DthMt octoroks at x=256 occupy cells 256–271, flush in a notch. Rival
(centre): predicts xl = data x − 8 for a 16-wide body, i.e. straddling
the notch boundary. Falsified if any non-boss data spawn's xl ≠ data x."

Example of a FAILING hypothesis: "The spawn code probably centers
enemies" — no file, no number, no rival, no falsifier. Do not test this;
refine it.

---

## Where good ideas came from (look here first)

Historical sources of every major finding, so sessions hunt in
high-yield places:

| Source | How to exploit it | Historical wins |
|---|---|---|
| **User feel-reports taken LITERALLY** | Map the adjective to a measurable quantity; audit anchors first for "off-center" feels | "biased right" → SwordHB anchored at xl instead of centre; "half a block" → 2×2 breakable-cell alignment + SCS point scan; "knee-deep" → hh from the base sprite (48, not 32) + bosses have no gravity (playbook §1/§5; GM_ARCHITECTURE §1/§5; canon #5) |
| **Re-reading GML around "weird large constants"** | Any large value assigned to hspd/vspd is a negative 4.4 speed (224 = −2 px/f); any `& mask` on coordinates is a screen-band check | Playbook §1's trap list — each entry produced a real bug here |
| **Diffing extraction output after evaluator fixes** | Extractors are deterministic and re-runnable — after fixing an evaluator, re-run and diff counts/rows; unexpected deltas are discoveries | Assignment-form `data_spawn` normalization: +172 item spawns, +82 exits in one diff (PROGRESS.md session 10); `_a++`-as-argument had silently dropped 160 door exits (playbook §1) |
| **Probe failures during "behavior-neutral" refactors** | A red probe during a neutral step means the step was NOT neutral. Investigate as a discovery — the migration log records several constraints "discovered empirically" this way (autoloads not compilable under `godot -s`; packed arrays sharing buffers; a crumble-dict leak found and fixed during the TileWorld step) | ARCHITECTURE.md §III.6 steps 1 and 3 |
| **The docs/gm writing process itself** | Documenting a system exposes what was never actually read — writing forces the gap into the open | Several ARCHITECTURE.md Part IV rows were closed BY the writing effort (go_mgr pool internals, save-file defaults, title/boot rooms → CLOSED 2026-07-04; HUD p_Draw chain → DOC-CLOSED 2026-07-05) |

---

## Anti-patterns (each cost real time here)

One line each; the full incident narratives live in
**z2-failure-archaeology**.

| Anti-pattern | The incident | The correction |
|---|---|---|
| **Fixing the symptom at the wrong layer** (compensation offsets) | Under the wrong centre-anchor ruling, a spawner stream gained a +8/+8 "fix" (session log, 2026-07-04) | A compensation constant anywhere = wrong mechanism one layer up; go back to stage 5 |
| **Deriving probe expectations from the port** (self-licking asserts) | Sword-box literals computed from the port's buggy math passed for weeks while the anchor was 8 px off (playbook §3) | Probe literals come from the GML, with the derivation cited |
| **Trusting name prefixes / id spaces** | `SpBaA` ("Bago spawner"?) emitted Bots for weeks; an alphabetized sprite dump destroyed the id→name map (playbook §1) | Resolve ids through `extracted/meta/` order files, never by name |
| **Hand-reading grid builders** | Hand-reading self-referential `ds_grid_set` builders "WILL produce transposition errors" (playbook §1); a naive evaluator also silently dropped variable-index rows — BodyHB rows ≥26 came out all-zero, including the PC's (session log, 2026-07-04) | Evaluate mechanically — mini-interpreter, e.g. `parse_grid` in `scripts/extract_combat.py` (recipe in z2-analysis-toolkit) |
| **Adopting with an unexplained observation left over** | Centre-anchor explained sprite origins but not the terrain fit — adopted anyway, shifted every data spawn 8 px, superseded a day later (GM_ARCHITECTURE §1) | Stage 5 is mandatory: all observations, including negatives |
| **"It passes so it's right"** | The same sword-box asserts were green the whole time the behavior was wrong | Green probes prove non-regression against their literals — the literals themselves need GML provenance |

---

## Escalation rules (stop-and-ask vs proceed)

Sessions here run **full batches autonomously** — research → implement →
probe → document — and the user playtests each batch (project direction,
2026-07-05; consistent with ARCHITECTURE.md §III.6's "Every step: full
probe suite + scene soaks + user visual pass"). Escalate only on these:

**STOP and ask the user when:**

1. **The outcome is a felt change** — anything the player can feel gets
   an explicit user-playtest gate before dependent work builds on it
   (rewrite directive; see z2-change-control class 3).
2. **Scope is in question** — randomizer, quest 2, cucco, TownB
   second-quest content are OUT by user decision 2026-07-04
   (ARCHITECTURE.md §I.14, DEFERRED.md § "Systems"). Do not schedule work
   there; ask if a finding seems to require it.
3. **A canon contradiction survives the adversarial pass** — before
   writing the SUPERSEDED note that flips canon, present the evidence
   chain. Flipping canon reprices every dependent ruling (the spawn-anchor
   flip touched every enemy spawn in the game).
4. **A needed GML file is missing from `extracted/`** — STOP and name the
   exact file (CLAUDE.md hard rule). A hypothesis cannot be confirmed by
   guessing around a hole.
5. **The claim is visual** — no display in this environment; queue it for
   the end-of-batch eyeball list rather than asserting it.
6. **Implementation would start for a system whose architecture doc the
   user has not yet agreed** — documentation gates coding (rewrite
   directive 2026-07-04; z2-change-control class 2/3 BEFORE-gate). An
   ADOPTED outcome executes only inside an agreed doc; "the research is
   done" is not the same as "the design is agreed".

**Proceed without asking on everything else:** reading GML, building
repros, running discriminating experiments, writing plan-docs, probe-
pinning proven mechanisms, filing DEFERRED entries, updating the docs of
record per their conventions.

**Write a Part IV gap row instead of guessing:** when an unknown does not
block the current change, add a row to ARCHITECTURE.md Part IV
(`Gap | Files / work | Blocks`) naming the exact files/work needed, and
move on. That table is how unknowns stay visible without becoming
inventions — and rows get closed later by reading or by the doc-writing
process (four rows closed that way in July 2026).

---

## Worked case study: the spawn-anchor arc, through all 7 stages

The costliest wrong ruling in the project's history, and the cleanest
demonstration of the pipeline. **Full incident record + reopen conditions:
z2-failure-archaeology E1** (the GML-quoted proof walk-through is
z2-analysis-toolkit Recipe 1) — this section keeps only the stage→artifact
mapping. Stage-by-stage narrative is session log (2026-07-04, sessions
15–16); every end-state artifact is in the repo.

| Stage | What happened | Repo artifact produced / cited |
|---|---|---|
| 1 TRIGGER | A first-pass sprite-origin inspection ruled data-spawn (x,y) = CENTRE and shifted every enemy spawn; then the user hit "weird octorok placement" in DthMt_006 — a specific, literal symptom | The wrong ruling's trace survives as the SUPERSEDED paragraph in GM_ARCHITECTURE.md §1; DthMt_006 named in probe_enemy_ai.gd's SPAWN ANCHOR block |
| 2 HYPOTHESIS | Two rivals, each with named GML sources: (a) CENTRE — placement sprites are centre-origined; (b) TOP-LEFT — `GameObject_create` names its args `_XL/_YT` | `gml_Script_GameObject_create.gml`, `_create_3a.gml`, `gml_Script_set_xy.gml` — all in `extracted/code/` |
| 3 PREDICTION | Each rival committed to a different exact xl for the same data row — straddling a notch boundary vs flush in the notch — before anything ran | Numbers stated before the check; both can't be true |
| 4 TEST | Tracing the create path showed the sprite origin **round-trips through `set_xy` and cancels** — xl = data x exactly, for data spawns AND spawner emits | The quoted round-trip in GM_ARCHITECTURE.md §1 (worked walk-through: z2-analysis-toolkit Recipe 1) |
| 5 ONE-MECHANISM | CENTRE had left a negative unexplained (terrain fit — one stream even needed a +8/+8 compensation, the smell); TOP-LEFT explained every observation with zero compensation constants | GM_ARCHITECTURE.md §1 "Proof-by-terrain"; port `_place_spawn` = plain top-left (main.gd) |
| 6 ADVERSARIAL | "What does top-left predict that I haven't checked?" → bosses. Checking found the `Boss_init_2b` exception (bosses re-anchor after a deferred sprite swap) — documented as an exception, not silently absorbed | `gml_Script_Boss_init_2b.gml`; GM_ARCHITECTURE.md §1 ("Bosses are the exception to watch") |
| 7 OUTCOME | ADOPTED: top-left = canon #2, probe-pinned. SUPERSEDED: the centre reading retired in place with its reason. DEFERRED: the boss exception parked with a falsifiable restore condition (Horsehead frozen at his user-verified offset until the audit — numbers live in z2-failure-archaeology E1) | docs/gm/README.md canon #2; GM_ARCHITECTURE.md §1 SUPERSEDED paragraph; probe_enemy_ai.gd "SPAWN ANCHOR" + "HORSEHEAD" blocks; DEFERRED.md "Boss spawn-anchor audit" (reworded 2026-07-04) |

The moral, straight from the record: an anchor theory must be proven by
the create-path round-trip AND the terrain fit — not by sprite-origin
inspection alone. One confirming observation class is not the bar;
**all** observation classes are.

---

## When NOT to use this skill

| You actually need | Go to |
|---|---|
| The concrete proof TECHNIQUES (round-trip tracing recipe, grid mini-interpreter, PIL pixel extents, 4.4 derivations, probe-literal derivation) | **z2-analysis-toolkit** |
| Symptom → triage table for a live bug you're debugging right now | **z2-debugging-playbook** |
| The settled incident history in depth (what already went wrong and how it was fixed) | **z2-failure-archaeology** |
| Change classification, gates, approvals, scope registry, batch close-out | **z2-change-control** |
| Probe commands, output interpretation, running experiments headless | **z2-diagnostics-and-tooling** |
| Pass/fail policy, probe inventory, add-a-probe checklist | **z2-validation-and-qa** |
| Doc house style, citation format, ledger/SUPERSEDED mechanics as writing tasks | **z2-docs-and-writing** |
| GML language semantics themselves | **z2-gml-reference** |

---

## Provenance and maintenance

Written 2026-07-05 against the repo at `Q:\claude_code\z2-gm-port`.
Narrative details marked "session log" come from session memory
(2026-07-03 → 2026-07-05); their end states are repo-verifiable via the
commands below. Everything else was read directly from the cited files on
2026-07-05.

Re-verify volatile citations (PowerShell, repo root):

- Evidence bar / [V][P][?] markers + canon list:
  `Select-String -Path docs\gm\README.md -Pattern '\[V\]|Canon|SUPERSEDED'`
- Probe-literal rule + repro-first + self-licking-assert incident:
  `Select-String -Path GM_PORTING_PLAYBOOK.md -Pattern 'never from the port|Repro first|passed for weeks'`
- SUPERSEDED note pattern + spawn round-trip proof:
  `Select-String -Path GM_ARCHITECTURE.md -Pattern 'SUPERSEDED|round-trips and cancels'`
- Spawn-anchor GML sources still present:
  `ls extracted\code\gml_Script_GameObject_create.gml, extracted\code\gml_Script_set_xy.gml, extracted\code\gml_Script_Boss_init_2b.gml`
- Probe pins for the case study:
  `Select-String -Path godot\tests\probe_enemy_ai.gd -Pattern 'SPAWN ANCHOR|DthMt_006'` and
  `Select-String -Path godot\tests\probe_services.gd -Pattern 'GML-derived'`
- DEFERRED restore-condition examples:
  `Select-String -Path DEFERRED.md -Pattern 'Revisit when spells land|Boss spawn-anchor audit'`
- Part IV gap-row format + doc-closed rows:
  `Select-String -Path ARCHITECTURE.md -Pattern 'DOC-CLOSED|Part IV'`
- Out-of-scope registry:
  `Select-String -Path DEFERRED.md,ARCHITECTURE.md -Pattern 'OUT OF SCOPE|out of scope'`

Drift watch: migration-step status (ARCHITECTURE.md §III.6) and probe
check counts move fast — this skill deliberately pins neither. If canon
gains/loses entries or a new outcome state is ever introduced (there are
exactly three today), update the Stage-7 table here.

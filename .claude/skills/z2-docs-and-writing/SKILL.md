---
name: z2-docs-and-writing
description: Use when maintaining z2-gm-port's docs of record — updating ARCHITECTURE.md (logging a completed migration step in §III.6, closing a Part IV gap), GM_ARCHITECTURE.md, docs/gm/*, or DEFERRED.md; writing a notes/ batch plan doc or a PROGRESS.md session entry; resolving a contradiction between docs, or between a doc and the code/GML (SUPERSEDED note, discrepancy-ledger entry — never a silent doc edit); deciding where a new fact, finding, or gap belongs; citing GML sources; applying [V]/[P]/[?] markers; or producing census/roster tables. Owns the doc map, copy-paste templates, and house style.
---

# z2-docs-and-writing — maintaining the docs of record

**Context you need (30 seconds):** this repo ports a decompiled GameMaker 1.4
fan-game ("ZALiA", source GML in `extracted/code/`) to a behavior-exact Godot
4.7 project (`godot/`), now in a clean-architecture rewrite. **There is no git
repository. The docs ARE the history and the contract.** Documentation gates
implementation (user rewrite directive, 2026-07-04 — corroborated by
ARCHITECTURE.md's own status header: "documentation phase — no code changes
accompany this document"). A wrong or duplicated doc claim here has the blast
radius a bad commit has elsewhere. This skill tells you which doc owns which
fact, how to cite, and gives the exact templates the repo already uses.

Jargon used below: **GML** = GameMaker Language (the decompiled source);
**probe** = a headless behavioral test in `godot/tests/` (the gameplay
contract); **fidelity batch** = a root-caused fix cycle against the GML;
**canon** = the five port-established rulings in `docs/gm/README.md`.

---

## 1. The docs-of-record map — one home per fact

| Doc | Owns | Touch it when |
|---|---|---|
| `CLAUDE.md` (36 lines) | Entry point: read-first list + the 5 hard rules | Almost never — only when a hard rule or the read-first list itself changes. Keep it small. |
| `ARCHITECTURE.md` (~643 lines, growing) | **Part I** — GM systems summary map (each section carries `*Deep: …*` pointers into docs/gm). **Part II** — honest current-port state (what's good, what's debt, what must survive). **Part III** — target design + **§III.6 THE MIGRATION LOG** (every completed step gets a dated entry). **Part IV** — open information gaps (gap / files needed / what it blocks). | A step completes (§III.6 entry); port state materially changes (II); a gap opens or closes (IV); a system's one-screen summary shifts (I). |
| `GM_ARCHITECTURE.md` (254 lines) | The collision/hitbox/attack volume — **area 12** of the doc set, held at root, "canonical; not duplicated here" per the docs/gm index. §1 coordinate model, §3 CS table, §5 sword, §6 resolution, §8 bosses, §9 spawn permissions, §11 port mapping. | Any collision/combat/anchor finding, GM- or port-side. |
| `GM_PORTING_PLAYBOOK.md` (150 lines) | The METHOD: reading GML (§1), Godot landmines (§2), verification discipline (§3), process shape (§4). | A new reusable lesson about *how to work* (not a fact about the game). |
| `docs/gm/*.md` (9 files) | The deep GM engineering reference covering the **18 areas** indexed in `docs/gm/README.md` — plus that README's conventions, canon, censuses, discrepancy ledger, and reading order. | Any deep GM-source fact outside area 12. Find the owning doc via the README's 18-area table. |
| `DEFERRED.md` | **The ONLY backlog.** Conscious gaps: things GM does that the port skipped/simplified on purpose. There are zero inline TODOs in `godot/**.gd` — keep it that way. | A deliberate gap opens (add item), lands (check off), or its ruling changes (reword with a date). |
| `notes/` | **History, not truth.** `PROGRESS.md` (per-session log, sessions 1–15, newest first); plan docs per batch (`COMBAT_FIDELITY_PLAN.md`, `SPAWNER_PLAN.md` are the exemplars); superseded early docs kept with SUPERSEDED headers (`notes/ARCHITECTURE.md`); `*.png` eyeball evidence referenced from log entries. | Writing a batch plan; logging a session; parking evidence. Never cite notes/ as a source of current truth — it is where truth used to live. |

**The anti-duplication rule (verbatim, docs/gm/README.md):** "This folder is
the detail layer; ARCHITECTURE.md Part I stays the summary map, and
GM_ARCHITECTURE.md stays the collision/combat volume." Every fact has exactly
one home; everywhere else gets a one-line pointer. When you add detail to a
deep doc, do **not** copy it up into ARCHITECTURE Part I — at most refresh
Part I's summary sentence and its `*Deep: …*` pointer.

**Division of the logs (observed practice, 2026-07-05):** `notes/PROGRESS.md`
ends at Session 15 (2026-07-03) — the content-porting era. Session 14–16
fidelity-batch outcomes were consolidated into DEFERRED.md and the reference
docs (DEFERRED.md's own header says so). Since the 2026-07-04 rewrite mode
shift, **completed steps are logged in ARCHITECTURE §III.6, not PROGRESS.md**
(every `[DONE 2026-07-04/05]` entry is there; PROGRESS has no Session 16+
entry). Log a rewrite step in §III.6; add a PROGRESS session entry only if
the user asks for a session-level log.

### 1.1 Decision tree — where does a new fact go?

1. **GM-source fact** (how the original game works)?
   - Collision / hitbox / attack / anchor / spawn-permission → `GM_ARCHITECTURE.md` (area 12).
   - Anything else → the owning `docs/gm/` doc per the README 18-area table. If it changes a system's overall shape, also refresh the one-line summary in ARCHITECTURE Part I.
   - It **contradicts canon or an existing `[V]` claim** → STOP: run the SUPERSEDED protocol (§4) before writing anything.
2. **Port-state fact** (what the port does today) → ARCHITECTURE Part II, or the §III.6 entry of the step that did it; collision/combat port mappings → GM_ARCHITECTURE §11 table.
3. **Conscious gap** (GM does X; port deliberately doesn't) → a `DEFERRED.md` item (template 3). Never an inline TODO, never a new list elsewhere.
4. **Completed step or batch** → dated §III.6 entry (template 4); plus close any Part IV row it answers (§1.2) and check off / reword the DEFERRED items it lands.
5. **Method lesson** (a trap, a technique — true about the *work*, not the game) → `GM_PORTING_PLAYBOOK.md`, in its existing §1–4 structure.
6. **Unresolved question needing specific GML files** → ARCHITECTURE Part IV row: `| gap | files/work | what it blocks |`. Naming the exact missing file is mandatory (CLAUDE.md hard rule: "Never guess at GM behavior: read the script in `extracted/code/`, or say which file is needed").
7. **History / narrative / evidence** → `notes/` (plan doc, PROGRESS entry, or `notes/<name>.png`).
8. **A rule every future session must see before working** → `CLAUDE.md` (rare; it is 36 lines and should stay near that).
9. **A dispute someone resolved** → the discrepancy ledger in `docs/gm/README.md` (§4.3).

### 1.2 Closing a Part IV gap row (in-place edit pattern)

Strike the gap, date the closure, point at where the answer now lives. Two
real variants from ARCHITECTURE.md Part IV:

```markdown
| ~~go_mgr pool internals~~ **CLOSED 2026-07-04** → [docs/gm/ENGINE_SPINE.md](docs/gm/ENGINE_SPINE.md) §2.4 (slot pump, 4-frame cleanup, pool sizes 32/32/6) | — | — |
| ~~HUD p_Draw chain unread~~ **DOC-CLOSED 2026-07-05** → [docs/gm/PRESENTATION_UI.md](docs/gm/PRESENTATION_UI.md) §3.1 (meter/icon draw structure); pixel-exact implementation remains UI step (7) work | — | — |
```

Use **CLOSED** when the gap is fully answered; **DOC-CLOSED** when the
*documentation* is done but implementation work remains (say where it went).
Rows are never deleted — the strike-through is the audit trail.

---

## 2. Citation convention

**Every claim in a reference doc cites its source.** Verbatim rule
(docs/gm/README.md "Conventions"):

> Every claim cites its source: `(gml_Script_name.gml:lines)` or
> `(meta/objects.json)`. Filenames keep their `gml_Script_`/`gml_Object_`
> prefixes so they grep directly against `extracted/code/`.

- **GM-side** — always file + line(s):
  `(gml_Script_PC_init.gml:310-316)`, `(g_Room_Start.gml:315-341)`,
  `(gml_Script_Geru_update.gml:70-77,117)`. Short forms like `PC_init:326`
  appear once the full name is established nearby. Metadata cites name the
  JSON: `(meta/objects.json)`, `(rooms/rooms.json)`.
  The prefix rule is load-bearing: `grep -rn "pattern" extracted/code/gml_Script_PC_update_1.gml`
  must work from the citation as written.
- **Port-side** — the repo cites by **path + symbol/probe name**, not line
  numbers: `godot/tests/probe_enemy_ai.gd (~250 checks)`, `core/fixed_math.gd`,
  `player.sword_box()`, `main._smash_block`. No `file.gd:line` citations exist
  in the docs as of 2026-07-05 — port code moves during the rewrite, so prefer
  symbol names; add counts ("+6 checks") where they pin scope.
- **Data-side** — name the extract and, when derived, the extractor:
  `godot/data/enemies.json`, `scripts/extract_combat.py`.

If you cannot cite it, you may not state it as fact — mark it `[?]` and put it
in a labeled backlog note, or open a Part IV row naming the file you need.

---

## 3. The verification markers

Verbatim definitions (docs/gm/README.md "Conventions"):

- **`[V]`** = read from the decompiled source during this effort.
- **`[P]`** = additionally pinned by a port probe (`godot/tests/…` named —
  e.g. "probe-pinned `[P]` via `godot/tests/probe_services.gd`").
- **`[?]`** = inferred, not yet source-verified — **not allowed in core
  sections**; only in explicitly-labeled backlog notes. (As of 2026-07-05 the
  marker has zero uses outside its own definition. Keep that record clean.)

Markers attach at the section level when a whole section shares status
("### I.1 Boot & data registries [V]") or per-table/per-claim when mixed.
Every deep doc opens by declaring its default, e.g. ENGINE_SPINE.md:
"Everything below is `[V]` — read from the cited sources in
`extracted/code/` during this effort."

**Per-doc header pattern** (all 9 docs/gm files follow it — new deep docs
must too):

```markdown
# <Title>

Areas **N** (<name>) and **M** (<name>) of the [docs/gm](README.md) set.
All `[V]` from cited sources<; any mechanically-generated content declared here>.

---
```

Adding a new deep doc also means adding its rows to the README 18-area table
and slotting it into the README's "Reading order for new sessions".

---

## 4. Canon, SUPERSEDED notes, and the discrepancy ledger

### 4.1 The canon

`docs/gm/README.md` "## Canon (port-established; overrides any note that
contradicts it)" is the single source of truth — cite it, never fork it. The
five rulings, one line each (re-read them there before relying on details):

1. Speeds are signed bytes in 4.4 fixed point, wrapped `& 255` (`core/fixed_math.gd` is the kernel).
2. Data-spawn (x, y) are the instance **TOP-LEFT** (the `GameObject_create` round-trip, GM_ARCHITECTURE §1).
3. PC sword boxes anchor at the **PC centre**; sword-vs-world is the SCS point scan (GM_ARCHITECTURE §5).
4. `timer_b` ticks in **21-frame slow units** (iframes count in units).
5. Bosses have **no gravity** (`Boss_update_2` never calls updateY).

The guard rule, verbatim (docs/gm/README.md): "If a source read genuinely
contradicts canon, the finding gets a SUPERSEDED note (the GM_ARCHITECTURE §1
pattern) — never a silent overwrite."

### 4.2 SUPERSEDED notes — the two patterns

**Never silently rewrite a previously-verified claim.** The old reading, the
proof that beat it, and the new canon all stay visible. Two repo patterns:

**(a) In-place note** — a finding inside a live doc was overturned. The
canonical example, verbatim from GM_ARCHITECTURE.md §1 (this is THE template;
it ended the costliest wrong ruling in the project, the spawn-anchor saga):

> **Spawn-data (x, y) are the instance TOP-LEFT, not the centre.**
> `GameObject_create(_XL, _YT, …)` stashes `spawn_xl/spawn_yt = the args`,
> applies the placement sprite (`GameObject_create_3a` →
> `GO_sprite_init(dm_go_prop[name + "_Placement_spr"])`), then calls
> `set_xy(id, spawn_xl + sprite_xoff, spawn_yt + sprite_yoff)` — the origin
> **round-trips and cancels**, so `xl = data x, yt = data y` exactly, for every
> data spawn AND every spawner emit (their computed `_X/_Y` go through the same
> call). Port: `_place_spawn` = plain top-left `place_px`. Proof-by-terrain:
> DthMt octorok spawns (x ≡ 0 mod 16) land exactly in the floor notches.
> (An earlier centre-anchor reading — "placement sprites are centre-origined,
> so (x,y) is the centre" — held for the *visual* origin but not for spawn
> placement; it shifted every data spawn 8px left/up. SUPERSEDED.)

Anatomy: **new canon stated bold as the main text, with the full GML
derivation and citations → the proof (mechanism + corroborating evidence) →
a trailing parenthetical stating the old reading, why it seemed right, what
it broke, ending with the word SUPERSEDED.** The repo's in-place example is
undated; date new ones (the whole-doc variant shows the dating practice):

```markdown
**<New ruling, bold>** — <derivation with (gml_Script_….gml:lines) cites>.
<Proof: the mechanism, plus independent corroboration (terrain fit, probe, pixels)>.
(An earlier <old reading> — "<quote it>" — <why it seemed right>; <what it
broke, concretely>. SUPERSEDED <YYYY-MM-DD>.)
```

**(b) Whole-doc header** — an entire document is retired but kept for
history. Verbatim, the top of `notes/ARCHITECTURE.md`:

> **SUPERSEDED (2026-07-05)** by [docs/gm/](../docs/gm/README.md) — the
> maintained engineering docs. This early survey contains at least one
> known error ("p = player controller"; p is the palette/presentation
> object — see docs/gm/GLOBALS_CONSTANTS.md §1.3). Kept for history.

Skeleton — a `>` blockquote as the first lines of the file:

```markdown
> **SUPERSEDED (YYYY-MM-DD)** by [<successor>](<relative-path>) — <what
> replaces it>. This document contains at least one known error ("<the
> error>"; <the correction> — see <doc §N>). Kept for history.
```

Never delete the superseded doc; move it under `notes/` if it isn't already
there, header it, and fix every inbound link to point at the successor.

**Full protocol when a proven contradiction lands:**
1. Update the fact in its home doc, with the new derivation + citations.
2. Leave the SUPERSEDED note in place at the point of correction (pattern a),
   or header the whole doc (pattern b).
3. Add a discrepancy-ledger entry (§4.3) so it is never re-litigated.
4. `grep -rn "<old claim keyword>" --include="*.md" .` and fix every echo of
   the stale claim with a pointer to the home doc.
5. If the correction changes port **behavior**, that is a fidelity batch —
   hand off to **z2-change-control** for gating; this skill only owns the
   writing.

### 4.3 The discrepancy ledger

Home: `docs/gm/README.md` "## Discrepancy ledger — Resolved during
exploration/planning (do not re-litigate)". Purpose: when two readings
collided and one won, record the verdict so no future session burns time
re-fighting it. Two real entries, verbatim:

> - **Script count** "1,901 vs 2,066": both right — scripts vs scripts+object
>   stubs. Stated method above.
> - **"8.8 fixed point"**: rejected — 4.4 signed byte (canon #1).

(Others there include the rejected "CrHoA = Cross Hook" naming, the
`rmC_Overworld_A "1024×672"` room-size confusion — resolved by
`g_Room_Start.gml:315-341` resizing rooms at entry — and the `dg_UwU_`
draw-transform-not-dispatch correction with its PLAYER_AI §1.1 pointer.)

Entry format — one bullet, claim first, verdict, one-line proof or method,
pointer:

```markdown
- **<the disputed claim, quoted>**: <verdict — rejected / both right /
  confirmed as X> — <one-line proof or method> (<doc §N or script:lines>).
```

Add an entry whenever you (i) overturn a claim via the SUPERSEDED protocol, or
(ii) resolve a live disagreement between docs/notes/explorers, even without a
SUPERSEDED note. Check the ledger **before** challenging any settled reading.

---

## 5. The mechanical-tables rule

Verbatim (docs/gm/README.md "Conventions"):

> Mechanically generated tables (object tree, censuses, key lists) are
> produced by read-only scripts over `extracted/meta/*.json` and pasted from
> stdout — never hand-typed.

Why: hand-typed tables drift from the source, hide transposition errors, and
cannot be re-verified — this project's costliest data bugs were exactly
silent table corruption (see GM_PORTING_PLAYBOOK.md §1: mis-evaluated grid
builders shifted an entire 256-entry palette LUT; hand-reading "WILL produce
transposition errors"). A generated table can be regenerated and diffed;
a hand-typed one is a claim with no source.

Practice, as the repo does it:
- Write a **read-only** Python script (Python 3.10 is on PATH) over
  `extracted/meta/objects.json` / `sprites.json` / `scripts_index.json` etc.
  Keep throwaway scripts out of the repo (scratchpad); promote to `scripts/`
  only if it will be re-run.
- Paste stdout into the doc **and label the table as generated**, naming the
  input — the repo's phrasings: "mechanically generated from
  `extracted/meta/objects.json`" (OBJECTS_SCRIPTS.md), "(mechanically
  generated from the GM-extracted `godot/data/enemies.json`; 30 ai-tagged
  entries)" (PLAYER_AI.md §2.3), "Registry census (mechanically extracted)"
  (GLOBALS_CONSTANTS.md).
- Never "fix" one cell of a generated table by hand — fix the script or the
  extraction and regenerate. If the source data was wrong, that's an
  extractor issue (see z2-run-and-operate for the pipeline).

---

## 6. Templates

### 6.1 Fidelity-batch plan doc — `notes/<SYSTEM>_PLAN.md`

Genre exemplars: `notes/COMBAT_FIDELITY_PLAN.md` (system-wide, 8 phases) and
`notes/SPAWNER_PLAN.md` (feature-scoped). Shape: research first, GML ground
truth with citations, phases each independently shippable and probe-verified.
Playbook §4 names the lifecycle: "Plan-doc per batch (root causes from GML →
phases → verification), then implement all phases, then probe + regression +
user visual pass."

```markdown
# <System> Plan (researched YYYY-MM-DD, no code yet)

<Symptom(s)/trigger: the user feel-report, marker census, or gap row that
prompted this batch — quote the user's words if it was a feel report.>

## 1. Ground truth — how <system> actually works in the GM code
<Everything read from the decompiled GML, with (gml_Script_….gml:lines)
citations on every mechanism. Sub-sections per mechanism. This section is
what implementation diffs against.>

## 2. Gap table (current port vs target)
| System | Now | Target |
|---|---|---|
| <piece> | <port today> | <GM-exact behavior + source> |

## 3. Architecture decision
<One ruling on HOW to port it — shared core vs per-enemy patches, what gets
a new extractor, what data lands in which JSON. Bold the key ruling.>

## 4. Phased implementation (each phase = probe-verified, shippable)
1. **<Phase>**: <scope>. *Risk: <the known unknown>.*
2. ...
<Order rationale: one line on why this sequence.>

## 5. Verification strategy
<Per-phase: which probe gains which numeric asserts (expected values derived
from the GML, never from the port's output); debug overlays; what the user
must eyeball in-game (no display in this environment).>

## 6. Open questions
<Each names the exact GML file needed. Resolve during phase 1 and mark
"— RESOLVED (date)" in place with the answers.>

## PROGRESS
- **Phase N DONE (YYYY-MM-DD)**: <what shipped, key findings (bold surprises
  — e.g. COMBAT plan's "**KEY FINDING: sword hits push enemies 24 not 12**"),
  probe deltas, "Both probes green.">
```

Lifecycle: phases append dated entries under `## PROGRESS`; when every phase
lands, prepend a completion banner section at the very top and amend the
title, as the exemplar does: `# Combat Fidelity Plan — ✅ ALL 8 PHASES
COMPLETE (2026-07-03)` with a summary of the late phases. The plan doc then
becomes history — durable rulings must already live in their home docs.

### 6.2 PROGRESS.md session entry — `notes/PROGRESS.md`

**Prepend** above the previous session (the file runs newest-first). Only for
session-level logs — completed rewrite steps go in §III.6 instead (see §1).

```markdown
## Session N (YYYY-MM-DD) — <headline: what shipped> (tasks #X-#Y DONE)

- **<Thing shipped>**: what + how; name paths (`godot/scripts/foo.gd`,
  `godot/data/foo.json`) and cite the GML behind any derived constant.
- **<Next thing shipped>**: ...
- <Verification line: probe deltas + suite state — "probe_player +8
  (containers, spell bits/gate); both probes green." — plus evidence
  ("Screenshot notes/<name>.png", "Live-verified in <scene>").>
- Gotcha: <one bullet per lesson learned the hard way this session>.
- NEXT: <the concrete next tasks, numbered if ordered>.

---
```

House habits from the real entries: bold lead phrases per bullet; exact
counts and byte values inline; screenshots saved as `notes/<name>.png` and
named in the entry; environment changes called out ("Godot upgraded to 4.7").

### 6.3 DEFERRED.md item

DEFERRED.md is the only backlog. Its header defines the genre: "Items are
things the GM game does that the port intentionally skipped, simplified, or
couldn't verify headless. Check off as they land." Items live under the
existing section headings (Palace objects / Enemies / Combat / Overworld /
Towns / Systems — add a heading only for a genuinely new domain).

```markdown
- [ ] **<Name>** (obj ids / GM symbols): <what the GM game does, with
      citation>; <what the port does instead>; <why the gap is conscious>.
      <Restore condition: "Revisit when <X> lands." / "Blocked on <Y>
      existing at all." / "Check whether <observable symptom>.">
```

Real exemplar (DEFERRED.md, Combat): "**react_sword masks intentionally NOT
applied** (TektA 0xFF00 = fire-only, WizaA 0 = thunder-only, MagnA immune):
would make them unkillable until FIRE/THUNDER exist as damaging projectiles.
Revisit when spells land." — note the shape: the exact data, the playability
reason, the restore trigger.

When a ruling behind an item changes, don't rewrite history — reword with a
date, as the boss-anchor item does: "(reworded 2026-07-04 after the top-left
ruling)". Items get *scheduled into the migration step that owns their
system* (ARCHITECTURE §III.6 tail states this rule) — they are checked off
`[x]` when they land, not deleted.

### 6.4 ARCHITECTURE §III.6 migration-log entry

Every completed step or slice gets a dated entry under the numbered step that
owns it. Top-level steps carry `**[DONE YYYY-MM-DD]**` inline; slices are
bold-headed bullets (`- **5a [DONE 2026-07-04]** — …`, `- **6-FSM-2 [DONE
2026-07-05]** — …`). Match the neighbors. The load-bearing content, in order:

```markdown
- **<step-id> [DONE YYYY-MM-DD]** — <name> (<behavior-neutral | felt>):
  <what moved where: new file/class (`core/foo.gd`), what now forwards or
  delegates to it, which call sites changed>. <Constraints discovered — bold
  anything load-bearing, e.g. "FOUNDATION PINNED in probe_services: Godot 4
  packed arrays share by REFERENCE">. <What deliberately did NOT change and
  why ("Deliberately NOT a post-tick resolver pass: … reordering would break
  exactness")>. <Probe deltas: "probe_services +6 checks (<what they pin>)";
  suite state ("full suite green + town soak clean")>. <What this sets up
  next>.
```

Real reference entries to imitate: 6b (component extraction — ownership, the
duck-typed host constraint, +5 checks), 6-FSM-2 (a relocation — what main.gd
still *initiates* vs what moved, the GM-exact-cadence deviation kept by
choice, probe count 75/0). Keep it one dense paragraph per entry; deep
mechanics belong in docs/gm, not the log. Same batch: close Part IV rows
(§1.2) and DEFERRED items the step lands.

### 6.5 SUPERSEDED note

Both skeletons are in §4.2 (in-place note; whole-doc header) with the two
real artifacts quoted verbatim. Use §4.2's five-step protocol.

---

## 7. House style

- **Dense, present tense, citation-heavy.** "`g_Room_Start` runs on every
  room entry: resolves `rm_name`…" — no throat-clearing, no passive voice.
  Tables and checklists over prose. Em-dashes do the connective work.
- **Bold the rulings.** Load-bearing findings are bold sentences readers can
  grep: "**Data-spawn (x, y) are the instance TOP-LEFT, not the centre.**",
  "**bosses have no gravity**", "**KEY FINDING: sword hits push enemies 24
  not 12**".
- **Summary up, detail down.** ARCHITECTURE Part I sections stay one screen
  and carry `*Deep: [docs/gm/DOC.md](docs/gm/DOC.md) §N.*` pointer lines;
  the deep doc holds the tables. Never let detail migrate up or the summary
  fork down.
- **Docs move in the same batch as the code they describe.** Playbook §4:
  "Document as you decode: GM_ARCHITECTURE.md grows with every dig; …
  a deferred list for every conscious gap." Observed everywhere: §III.6
  entries dated the day the step shipped; Part IV closures dated; DEFERRED
  rewordings dated; GM_ARCHITECTURE's port-mapping table updated by the batch
  that changed it ("no step_y since Hitbox VII"). A batch that ships code
  without its doc deltas is unfinished.
- **Dates** are `YYYY-MM-DD`, attached to every DONE, CLOSED, SUPERSEDED,
  reworded, and researched marker.
- **Verification lines are numeric.** "probe_player 75/0 (+4 EntryWalk
  asserts) + full suite green + town walk-through soak … clean" — counts, not
  adjectives. Expected values in probes are derived from the GML, never from
  the port's output (playbook §3; policy home: z2-validation-and-qa).
- **Names are spelled the repo's way, consistently:**
  - Area prefixes with underscores both sides: `_WestA_`, `_EastA_`,
    `_PalcA_`, `_DthMt_`, `_TownA_` (the "connected area" = scene-name
    prefix, GM_ARCHITECTURE §9).
  - Logical room keys are area + 2-hex, GM-style unpadded: `_EastA_0E`,
    `_TownA_9` (Tiled props pad them — `_EastA_02` — extraction normalizes;
    PROGRESS session 8).
  - Tile/scene file names are 3-digit, no leading underscore: `EastA_002`,
    `TownA_007`, `PalcA_016`. The `_Tile` arg links keys to files (PROGRESS
    session 4).
  - GM object names verbatim even when misleading: `MoblB` is "Grunt",
    `SpBaA` is the *Bago* spawner (playbook §1) — quote the human name in
    quotes after the GM name on first use.
  - Fidelity batches carry Roman-numeral names — "Enemies VI", "Hitbox VII",
    "Fidelity III-C" — and docs cite them as provenance for rulings.
  - GML script cites keep the `gml_Script_`/`gml_Object_` prefixes (§2).
- **Tone of uncertainty:** unproven things say so — "believed editor-only.
  Watch for gaps.", "(untested — open)", "session-log claim, corroborate".
  Overselling an inference as `[V]` is the cardinal sin here.

---

## When NOT to use this skill

- **Deciding whether a change is allowed, its class (behavior-neutral vs
  felt), gates, approvals, or the SUPERSEDED/canon *decision* itself** →
  **z2-change-control**. This skill only owns the *writing* once the ruling
  exists.
- **Probe pass/fail policy, the changing-a-probe-literal rule, evidence
  bar** → **z2-validation-and-qa**. (Docs quote probe results; QA owns them.)
- **Running probes / interpreting their output** → **z2-diagnostics-and-tooling**.
- **Reading GML itself, id spaces, extracted/ navigation** → **z2-gml-reference**.
- **The settled incident histories** (spawn-anchor saga, extractor drops…) →
  **z2-failure-archaeology**; this skill only shows how such findings get
  written down.
- **Design decisions and invariants of the target architecture** →
  **z2-architecture-contract**.
- **Maintaining the `.claude/skills/` library itself** — out of scope for
  this skill entirely; it covers the repo's docs of record only.

---

## Provenance and maintenance

Authored 2026-07-05 against the repo at `Q:\claude_code\z2-gm-port` (no git;
all quotes verified by direct read that day). Volatile facts stamped that
date: file line counts (CLAUDE.md 36, ARCHITECTURE.md 643, GM_ARCHITECTURE.md
254, GM_PORTING_PLAYBOOK.md 150, DEFERRED.md 57; docs/gm = 9 files);
PROGRESS.md's last entry = Session 15; migration log's latest entries =
step-6 FSM slices + SceneDirector 6-SD-1/2 slices `[DONE 2026-07-05]`; `[?]`
has zero in-the-wild uses; exactly three SUPERSEDED sites exist.

Re-verify before relying (run from repo root, Git Bash):

- Canon + ledger headings still exist:
  `grep -n "## Canon\|## Discrepancy ledger\|never hand-typed" docs/gm/README.md`
- SUPERSEDED sites (expect docs/gm/README.md:~78 rule, GM_ARCHITECTURE.md §1
  note, notes/ARCHITECTURE.md header):
  `grep -rn "SUPERSEDED" --include="*.md" . | grep -v .claude`
- Part IV closure style + migration-log tail:
  `grep -n "CLOSED 20\|\[DONE 20" ARCHITECTURE.md | tail -8`
- Which log is live (no Session 16+ means §III.6 is still the step log):
  `grep -n "^## Session" notes/PROGRESS.md | head -3`
- Marker discipline holds: `grep -rn "\[?\]" docs/gm/*.md` (definition line only)
- Doc inventory drift: `wc -l CLAUDE.md ARCHITECTURE.md GM_ARCHITECTURE.md DEFERRED.md docs/gm/*.md`

If any of these move, trust the repo over this skill and update this file in
the same batch.

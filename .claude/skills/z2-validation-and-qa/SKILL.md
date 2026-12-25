---
name: z2-validation-and-qa
description: >-
  Use when deciding if a change to the z2-gm-port repo
  (Q:\claude_code\z2-gm-port) is PROVEN: defining what counts as evidence /
  "done" for a batch or slice; adding, changing, or reviewing probe checks and
  their expected literals (the literals-from-GML rule); choosing which probe a
  new check belongs in; setting acceptance criteria before coding; judging
  whether a soak run passed; writing the end-of-batch eyeball list for the
  user; or auditing the probe suite's coverage and check counts. NOT for
  running probes or interpreting their raw output mechanics
  (z2-diagnostics-and-tooling), change classification and approval gates
  (z2-change-control), or first-principles proof techniques
  (z2-analysis-toolkit).
---

# z2-validation-and-qa — what counts as proof

This repo ports ZALiA (a GameMaker Studio 1.4 Zelda II fan-game, decompiled
into `extracted/`) to Godot 4.7 with **behavior-exact** fidelity, and is mid
clean-architecture rewrite. There is **no git repo and no display in the
working environment**. Two consequences drive everything below:

1. **The probe suite is the contract.** CLAUDE.md's header says it verbatim;
   ARCHITECTURE.md §II.1 calls the suite "the gameplay-preservation contract
   for any rewrite". If the probes are green, the rewrite is allowed to
   proceed; if a probe literal is wrong, the contract itself is corrupted.
2. **Headless runs cannot see the game — and the user's eyeball pass is
   still the visual authority.** Headless screenshots do not work
   (GM_PORTING_PLAYBOOK.md §3). Two SELF-verification channels now exist and
   are good for pre-screening, not sign-off: the godot-ai MCP bridge (live
   editor screenshots, THE FREEZE capture — needs the editor+bridge open)
   and the session-40j shell-windowed digest lane (the windowed game renders
   from the assistant shell; `--shot` + the scancode-key driver — the old
   "windowed path is dead" DEFERRED note is superseded). Feel and final
   visual verification remain delegated to the user via the eyeball list.

This skill owns: the evidence bar, the probe inventory and pass/fail policy,
the add-a-check runbook, the literals rule, and the regression/soak/eyeball
templates. Change **classification and approval gates** live in
z2-change-control — this skill defines what counts as evidence when a gate
says "prove it".

Vocabulary used here (full table in z2-change-control): a **probe** is a
deterministic headless test script in `godot/tests/` (fixed seed, manual
`tick()` loops, exact-value asserts). A **check** is one call to the probe's
`check(cond, msg)` helper, which prints `  OK   msg` or `  FAIL msg` and
counts failures. A **soak** runs the real game scene headless for N physics
frames through the actual spawn pipeline. **GML** is GameMaker Language; the
decompiled scripts in `extracted/code/` are the behavioral ground truth. A
**FELT slice** is any change the player can feel. A **literal** is an exact
expected value baked into a probe assert.

## 1. The evidence bar

A change is DONE only when the evidence for its class exists. The class
taxonomy and gate sequence are z2-change-control's; the evidence itself is:

| Claim you are making | Minimum evidence |
|---|---|
| "The port does what the GM does" (fidelity fix) | New/updated probe check whose expected values are **derived from the GML with a citation**, green — plus full suite green |
| "This refactor changed nothing" (behavior-neutral slice) | Full suite green at every step, scene soaks clean, and an honest byte-identical claim in the ARCHITECTURE.md §III.6 log |
| "This felt change is right" (FELT slice) | Everything above PLUS the **user has played it** — probes prove mechanics, only the user proves feel |
| "The data extraction is correct" (re-extraction) | Byte-diff of old vs new output explained, then **full suite** (extraction bugs surface far from the extractor) |
| "It renders / looks correct" | **User eyeball pass only.** Nothing you can produce headless proves a visual claim |

The standing end-of-batch bar, applied to every batch and migration step
(ARCHITECTURE.md §III.6: "Every step: full probe suite + scene soaks + user
visual pass, same as the fidelity batches"):

1. **Full probe suite green** — all seven probes (§3 inventory; commands in
   z2-change-control N6 / z2-diagnostics-and-tooling).
2. **Scene soaks clean** — 0 script errors, sane end state (§6).
3. **Docs of record updated** — §III.6 log entry with the probe delta
   ("probe_player +8" style), DEFERRED.md, GM docs with citations
   (z2-docs-and-writing for mechanics).
4. **Eyeball list delivered** to the user (§7).
5. FELT slices additionally: **explicit user playtest gate** — dependent work
   waits for the verdict (ARCHITECTURE.md §III.6 logs these "(felt)").

### What does NOT count as evidence

| Non-evidence | Why it is worthless here |
|---|---|
| "It looks right" (unseen) | If you did not capture it via the bridge or the windowed digest lane, you never saw it. CLAUDE.md hard rule: "No display in this environment: end each batch by telling the user what to verify visually in-game." Bridge/digest captures upgrade a visual claim to "pre-screened" — the user's eyeball pass is still the sign-off. |
| A headless screenshot | Impossible: playbook §3 "Screenshots don't work headless in this environment". (Session log 2026-07-05: `--shot` under `--headless` HANGS — do not try. The WINDOWED `--shot` from the assistant shell works — that is the 40j digest lane, not a headless run.) |
| One probe passing | CLAUDE.md mandates ALL probes after every change. Real precedent: extractor and type bugs broke systems whose probe was nowhere near the edited file (the JSON-float bug silently killed overworld encounters; it is pinned in probe_overworld, not where it was introduced). |
| An expected value read from the port's own output | The literals rule, §2. This is the project's most load-bearing rule. |
| "The old code did it this way" | Port code is not ground truth; `extracted/code/` is. See z2-change-control N2 (never guess GM behavior). |
| A green suite after weakening/deleting a red assert | Forbidden — z2-change-control N3 corollary. A red probe means your change is wrong or the literal's derivation was; resolve by reading GML. |

## 2. The literals rule (the load-bearing one)

> "Derive expected values from the GML, never from the port's output. Our
> sword-box probe literals were computed from the port's (buggy) math and
> passed for weeks while the anchor was 8px off. An assert that encodes the
> implementation's own answer pins bugs in place."
> — GM_PORTING_PLAYBOOK.md §3, verbatim

The user has singled this out as the project's key rule (2026-07-05,
session log; the written rule and incident above are repo text). Stated as
law:

**An expected value in a probe may only be SET or CHANGED with a derivation
from the decompiled GML — cite the script and lines, or the extracted data
table (`extracted/meta/*.json`, `godot/data/*.json` as GM-extracted data).
"The port now outputs X" is never a justification, not even to "update" a
literal after a refactor.**

The incident, in full: the PC sword-hitbox probe literals were originally
computed by running the port's own sword-box math and copying the numbers in.
The suite went green and stayed green for weeks — while the sword anchor was
8px off: the port hung the boxes off Link's left edge (`xl`) where GM anchors
at his CENTRE (`xl+8`; the corrected model is now spelled out in the
probe_player citation comment quoted above). Users reported it as "hitboxes
biased right" (playbook §1). The assert did not just fail to catch the bug —
it actively **pinned the bug in place**, converting the contract into a
mirror. Any later fix of the anchor made the suite go red, punishing the
correction. An implementation-derived assert is worse than no assert.

### The compliant workflow

1. **Read the GML** in `extracted/code/` for the mechanic
   (z2-gml-reference for language traps; z2-analysis-toolkit for derivation
   recipes).
2. **Compute the expected value on paper** from the GM arithmetic — before
   running anything.
3. **Write the assert with a citation comment** naming the GML script (and
   the anchor model / arithmetic if non-obvious).
4. **THEN run the probe.** Green confirms the port matches the derivation.
   Red means the port is wrong — fix the port, not the literal.
5. Record the derivation where reviewers will find it: the probe comment
   itself, plus the plan-doc or §III.6 log line for the batch.

Both halves of the pattern are already in the sources — copy them:

```gdscript
# probe_player.gd — derived literal WITH its GML citation and anchor model:
	# --- exact sword geometry (PC_update_sword_hb.gml), facing right at xl=100
	# yt=100. GM anchors at the CENTRE (xl+8): stand-right = [xl+16, xl+31]
	# (blade starts at his front edge), stand-left = [xl-14, xl+1] — symmetric.
	check(sg.sword_box() == Rect2(116, 107, 15, 4), "stand box == (116,107,15,4) got %s" % sg.sword_box())
```

```gdscript
# probe_services.gd — the rule restated at the point of use:
	# def resolution: version-dependent + static values (GML-derived, not
	# read back from the port's output -- see the playbook)
	var db := EnemyFloat._def_for("BubbA", 1)
```

Changing an EXISTING literal is the highest-suspicion act in this repo: it
means either the old derivation was wrong (show the corrected derivation and
note what the old one missed) or you are about to encode a new bug. If the
old literal turns out to be underived, derive it now — that is how the sword
boxes were eventually fixed. Fidelity corrections that change literals are
FELT by construction → user playtest gate (z2-change-control class 1/3).

Data-table literals count as derived when they cite the extracted table row
(e.g. probe_enemy_ai: `body_hb(26) == [1, 0, 14, 30, 0]` pins the PC stand
box row the old extractor dropped — the citation is the GM `dg_BODY_HB`
grid). The extraction itself must have passed class-5 gates
(z2-change-control).

## 3. The golden inventory

Seven probes plus one installer live in `godot/tests/`. Static `check(` call
sites counted 2026-07-19 (VOLATILE — re-count command below). Domain
descriptions are the original 2026-07-05 snapshots and every probe has grown
far past them (fidelity campaigns, quest 2, the randomizer, UI parity) — the
domain column tells you where a check BELONGS, not everything a probe covers:

| Probe | Domain owned | check() sites | Seed | World style | Success token (last line) |
|---|---|---|---|---|---|
| `probe_services.gd` | Service locator + facades, FixedMath 4.4 vectors, Motion44/CSSensors/Health component forwarding, EnemyDef construction equivalence (all families), packed-array shared-buffer foundation, Events bus, SaveGame progress maps, RandoData sidecars + RandoGen | 186 | `seed(1)` | none/synthetic | `PROBE_SERVICES_OK` |
| `probe_player.gd` | PC movement/jump/friction, EntryWalk lockouts, hazards (spike, DROWN sink, FAIRY rescue, hold-item), exact sword-box rects + SCS scan points + the preserved +2 xoff exploit band, beam full-HP gate, iframes in timer_b units, boss-touch launch, death/XP/drop pipeline, combat pushback semantics, PC-vs-enemy kill smoke, spells, cucco mode, skins | 151 | `seed(1337)` | real-map runway + synthetic grids | `PROBE_PLAYER_OK` |
| `probe_enemy_ai.gd` | Per-enemy AI state machines on a real runway (15+ species), IrKn duel brain, projectile kinds + 32-shot GOC pool cap, BodyHB rows 26–103 (extractor-drop regression), Geldarm scrunch repro, boss death frees + draw sweeps, spawner geometry (bago/grunt/moby/mau), break-block 2×2 alignment + shared-buffer smash, **spawn anchor = top-left pin**, area kill memory / respawn classes (the 2026-07-05 Area-VIII dead block is FIXED — all sites execute) | 724 static (737 execute — looped sites run more than once) | `seed(1337)` | real-map runway + synthetic | `ALL ENEMY-AI CHECKS PASSED` |
| `probe_palace.gd` | Elevator ride/gating geometry (floor pin = top+40, shaft-core up-probe, rider-lands down-stop), locked doors + Magical Key, SwordHB2 wide box, sprite-meta resource-order ids, per-version palettes, crystal ceremony, palace object families, react_sword/proj combat masks, Eyenocc persistence | 616 | none | synthetic 40×40 grid | `ALL PALACE CHECKS PASSED` |
| `probe_overworld.gd` | Typed walkability + boots/swamp, `access_rm` directional entry, two-mouth cave return cells, palace-entry marker guard, biome→encounter-room tables, **the JSON-float regression pin**, strong-encounter flags, flute/warp, boulder events, exit latches | 197 static (207 execute — looped sites) | `seed(1337)` | OW data grids | `ALL OVERWORLD CHECKS PASSED` |
| `probe_load_all.gd` | Load census: every scene JSON + the overworld build; totals cells/solids/flips; unresolved tilesets; failed loads | 0 (totals model, no `check()`) | none | all real scenes | `PROBE_OK` |
| `probe_ui.gd` | The sanctioned seventh probe (LANDED with the UI campaign): pause-subscreen ladder, title/FileSelect + save-slot migration + the rando seed lifecycle + rando editor pages, options/GEE/audio-sets parity, dialogue system, HUD, level-up menu, save round-trips (in the `user://probe_slots/` sandbox — the probe stays sandboxed for its WHOLE lifetime, session 40m) | 427 static (444 execute — looped sites) | none | detached director+menu+player | `PROBE_UI_OK` |
| `service_boot.gd` | NOT a probe — the installer. Under `godot -s` project autoloads do not exist; every probe calls `ServiceBoot.install(get_root())` first. Its own header: "Keep this list in lockstep with `[autoload]` in project.godot." | — | — | — | — |

Total: 2301 static check sites / 2341 executing (2026-07-19, session 40n;
runtime exceeds static because looped sites execute repeatedly). Doc figures
drift — ARCHITECTURE.md §II.1 is maintained (2301/2341 as of 40n) but the
playbook §3 "~250 checks" is an old snapshot. Measure; do not trust prose
counts, including this table's.

```powershell
# Re-count (tested 2026-07-05; counts lines that are check() call sites):
Get-ChildItem Q:\claude_code\z2-gm-port\godot\tests\probe_*.gd |
  ForEach-Object { "{0}: {1}" -f $_.Name, (Select-String -Path $_.FullName -Pattern '^\s*check\(').Count }
```

Pass/fail policy (what "green" means) — **all four conditions**, aligned with
z2-diagnostics-and-tooling §1.5 (the reference standard):

- **(a)** the **success token line** printed, AND **(b)** **zero `  FAIL`
  lines**, AND **(c)** **zero `SCRIPT ERROR:` lines in stderr**, AND **(d)**
  the **runtime OK count reconciles against the static `^\s*check\(` census**
  (table above), with every gap explained.
- (c) and (d) exist because the token can lie: a mid-probe script error aborts
  the rest of its check block while the success token still prints. The proven
  incident: on 2026-07-05 a script error at probe_enemy_ai:980 silently
  skipped all 10 Area-VIII checks while `ALL ENEMY-AI CHECKS PASSED` still
  appeared. That defect is FIXED (every site executes today) — the lesson
  stands.
- (d) runs in BOTH directions now: looped sites make runtime ≥ static
  (enemy_ai 724→737, overworld 197→207, ui 422→439 as of 40m) — that surplus
  is benign. Other benign gaps: map-dependent guard blocks (`if
  sh.made.size() == 1:` style). Non-benign: an aborted block (the Area-VIII
  class), or a probe's OK count DROPPING vs the last recorded baseline. If an
  expected OK line vanishes between runs, treat it as a failure to explain,
  never noise.
- All seven probes exit 0 on success today (probe_player's once-unreachable
  `quit()` was fixed — its verdict + `quit(0/1)` at the `_init` tail are
  reachable). Still read the token, don't trust exit codes alone, and after
  a batch kill strays **by exact image name only**:
  `Stop-Process -Name 'Godot_v4.7-stable_win64_console'` — NEVER the blanket
  `'Godot*'` pattern, which kills the user's open Godot editor too.
- The shipped runner
  `.claude/skills/z2-diagnostics-and-tooling/scripts/run_all_probes.ps1`
  automates (a)+(b), handles the probe_player wedge, and prints per-probe
  OK/FAIL counts for (d); its per-probe logs (`%TEMP%\z2_probe_logs`) are
  where you grep for (c). Run mechanics and output interpretation beyond this
  policy: z2-diagnostics-and-tooling.
- Historical baselines are recorded per step in ARCHITECTURE.md §III.6, e.g.
  "probe_player 75/0 (+4 EntryWalk asserts) + full suite green + town
  walk-through soak (TownA_007→_TownA_9 …) clean" (step 6-FSM-2). Quote the
  new baseline the same way when you add checks.

What `probe_load_all` pins: **all 663 scene JSONs** under
`godot/data/rm_tile_data/` (16 area dirs; count verified 2026-07-05) plus the
overworld build, with **0 failed loads and 0 unresolved tilesets**. Its
recorded totals: "all 663 scenes + overworld load; 2.02M cells; 0 unresolved
tilesets; 0 failures (~2.5s)" (notes/PROGRESS.md session 1 — historical; the
probe prints fresh totals every run). Do not confuse 663 (scene JSON files the
probe loads) with the 636 "data-driven scenes" census in docs/gm/README.md —
that is the GM room-registry count, a different denominator.

## 4. Adding a probe check (runbook)

Every new mechanic gets its pin **in the same batch that introduces it** —
"Behavioral probes before/with every mechanic" (playbook §3). The §III.6 log
shows the cadence: every migration slice lands with its probe delta
(+4, +5, +6, +8 …). A mechanic without a pin is not protected by the
contract and WILL be broken silently by a later rewrite step.

Checklist:

1. **Pick the owning probe** from the §3 domain table. Add to the domain
   probe; do not create a new probe file — an eighth probe would have to be
   added to CLAUDE.md's hard-rule list, the batch commands, and every
   sibling skill. (The one sanctioned exception already happened:
   `probe_ui.gd` LANDED with the UI/menus campaign and is registered
   everywhere — the canonical suite is the seven in §3. Debug scratch
   scripts do not belong in `godot/tests/` at all; the stray
   `probe_beamdbg.gd` was deleted for exactly this in session 40m.)
2. **Derive the expected values from GML first** — §2 workflow, citation
   comment mandatory.
3. **Stay deterministic.** The seed is set once at the top of `_init()`
   (`seed(1337)`; probe_services uses `seed(1)`). If your scenario consumes
   `randi()`, append it AFTER existing random consumers — inserting a random
   consumer earlier shifts every later roll in the stream and fails
   downstream checks for reasons unrelated to your change.
4. **Manual tick loops, not the engine clock.** Probes call
   `p.tick()` / `e.tick(pl)` directly; there is no physics server driving
   nodes, and `Engine.get_physics_frames()` never advances under manual
   ticks (playbook §2) — use loop counters.
5. **Choose a world.** Both patterns are established:

   Real-map runway — when the mechanic must hold on production collision
   data (probe_player.gd):

   ```gdscript
	for map_name in ["PalcA_016", "WestA_062", "TownA_252", "EastA_014", "EastA_104"]:
		var scene := SceneLoader.build_scene(map_name)
		...
		grid = solids.get_meta("solid_grid")
		...
		spawn = _find_runway(grid, w, h, 14, 10)
   ```

   Synthetic grid — when you need exact geometry you control
   (probe_palace.gd):

   ```gdscript
	var grid := PackedInt32Array()
	grid.resize(W * H)
	for y in H:
		for x in W:
			grid[y * W + x] = 1 if y >= 35 else 0     # floor at row 35+
   ```

   Prefer synthetic for pixel-exact assertions (hazard rows, shaft columns);
   prefer a real runway for movement/AI plausibility over real terrain.
6. **Write `check(cond, "message with actual values %d")`** — the message
   must print the observed value on failure; every existing check does.
   Avoid guarding checks behind conditionals unless the setup can genuinely
   vary (see §3 pass/fail policy for why).
7. **Free what you instantiate** (`node.free()`; Resources auto-free) — the
   existing probes free every actor; leaked nodes pollute later sections.
8. If you added any `class_name` file, run `--headless --import` once before
   the probe run sees it (CLAUDE.md; details in z2-build-and-env).
9. **Run the touched probe, then the FULL suite** (§5).
10. **Record the delta**: "probe_X +N (what they pin)" in the §III.6 log or
    batch notes; if the check pins a documented GM fact, the doc claim can
    carry the `[P]` marker ("additionally pinned by a port probe",
    docs/gm/README.md conventions — mechanics in z2-docs-and-writing).

Runtime budget: keep new checks to hundreds of ticks, not tens of thousands.
Probe runtimes are volatile: probe_enemy_ai ran **1.1 s on a clean machine**
(z2-diagnostics-and-tooling timing, 2026-07-05) but has taken **>2 minutes
under wedged-process contention** — budget generously and kill strays first;
probe_load_all was ~2.5s historically. A slow suite gets run less, and a
suite that is not run is not a contract.

## 5. The regression protocol

**Which probes after which change: ALL SEVEN, after EVERY change.** CLAUDE.md
hard rule, verbatim: "Run the probes after every change" — services, player,
enemy_ai, palace, overworld, load_all, ui. There is no "my change only
touched X" carve-out, and the repo's history is the argument: the costliest
bugs (extractor silent drops, the JSON-float encounter kill, id-space
misbinds) all surfaced far from the file that caused them.

Practical order (policy, this skill):

1. The probe owning your domain first — fastest failure signal.
2. The full suite (all seven) — easiest via z2-diagnostics-and-tooling's
   `run_all_probes.ps1`. Give probe_enemy_ai a generous timeout (seconds when
   the machine is clean; historically minutes under wedge contention).
3. **Scene soaks** whenever the change touches scenes, spawning, travel,
   main.gd, or anything the probes drive only synthetically (§6). The
   fidelity/migration batches customarily ran the suite plus at least two
   soaks — a town and a palace scene — and slices that touched scene entry
   added a multi-room walk-through soak (ARCHITECTURE.md §III.6: "full suite
   green + town walk-through soak (TownA_007→_TownA_9, EntryWalk firing each
   room entry) clean"). A default-boot soak (no `--scene=`, which boots
   HOME_SCENE `TownA_007` with the player auto-spawned) is the cheap extra
   when travel/boot code moved. (The "suite + boot + 2 scene soaks" phrasing
   is session-log practice; the repo-text minimum is "full probe suite +
   scene soaks + user visual pass", §III.6.)
4. Kill stray Godot processes after the batch — **exact image name ONLY**:
   `Stop-Process -Name 'Godot_v4.7-stable_win64_console'`. NEVER the blanket
   `'Godot*'` pattern — it has killed the user's open Godot editor twice.

Any red = the batch is not done. Never proceed on top of a red suite; never
make it green by editing the assert (§2).

## 6. Soak acceptance

Operational definition (flags verified against `godot/scripts/main.gd`): a
soak runs the REAL game — `main.tscn`, the real scene loader, the real spawn
pipeline and travel logic — headless for N physics frames:

```powershell
cd Q:\claude_code\z2-gm-port
Q:/godot_v4.7/Godot_v4.7-stable_win64_console.exe --headless --path godot -- --scene=TownA_007 --play --frames=600
Q:/godot_v4.7/Godot_v4.7-stable_win64_console.exe --headless --path godot -- --scene=PalcA_016 --play --frames=600
```

`--scene=` picks the scene, `--play` spawns Link, `--frames=N` runs N physics
frames then quits. Input can be forced for walk-through soaks (`--walk=R`,
`--force=<bitmask>`); commands, more hooks, and scene selection belong to
z2-run-and-operate / z2-config-and-flags.

A soak PASSES when all of:

- The final line is the QUIT report —
  `QUIT frames=N final_room=... scene=... pc=(x,y)` (format is main.gd's
  print; `ROOM_NOW` lines appear at each room transition in walk-throughs).
  No QUIT line = the run wedged or crashed = FAIL.
- **Zero script errors** above it (no `SCRIPT ERROR`, no stack traces).
  Push-error spam counts as failure to explain, not noise.
- The end state is sane for the scenario: expected `final_room`, `pc` inside
  the map, expected transitions fired (e.g. EntryWalk on each entry in a
  walk-through).

Choose N ≥ 600 frames (10 seconds of game time — the customary batch value)
and scenes that exercise what you touched; town + palace is the customary
minimum pair. A soak proves the systems WIRE together and survive the real
spawn pipeline — it does not prove behavior values (probes do) or looks
(the user does).

## 7. The eyeball list

CLAUDE.md hard rule, verbatim: "No display in this environment: end each
batch by telling the user what to verify visually in-game." This is not a
courtesy summary — it is the only channel through which visual/feel
regressions can be caught, and DEFERRED.md marks it structural ("every visual
claim needs the user's eyeball pass").

Format — a table (or tight list) with three columns, one row per thing to
check. Be exact: scene names the user can jump to (G key prefix-jump or
`--scene=`), the specific motions/objects to look at, and what WRONG looks
like (the failure signature, so the user recognizes it instead of vaguely
"checking"):

| Where (scene) | What to look at | What wrong looks like |
|---|---|---|
| TownA_007 (home town) | Link walk/run/turn and jump arc; all four stab stances (stand/crouch/down/up) + sword beam at full HP; the auto walk-in on every room entry | Sword whiffing point-blank on Link's left (anchor bias); beam firing while hurt; Link greeting an NPC or swinging mid-entry-walk |
| PalcA_016 (Parapa interior) | Take one hit: damage strobe + iframe flicker (~1.4 s), then walk back into the enemy | Chain re-stun on every touch (stun-lock = timer-units bug); flicker ending almost instantly |
| DthMt_006 (Death Mountain) | Octorok placement: each sits exactly in its floor notch | Octoroks hovering ~8px off the floor or embedded in walls (spawn-anchor regression) |

(Worked example modeled on the batch-end lists of sessions 14–16 — session
log; every mechanic, failure signature, and scene name above is repo-verified
in the probes and docs. The habitual closing line for behavior-neutral slices
was "should feel IDENTICAL to before" — for those, ANY felt difference is a
finding.)

Rules for writing yours:

- Cover everything the batch could plausibly have disturbed visually, not
  just what it intended to change — draw/z-order, palettes, and anchors break
  as side effects (three separate user reports were anchor mistranslations).
- One row per check; no "have a look around".
- For FELT slices, the list becomes an explicit **playtest request** naming
  the new feel ("drowning now sinks Link for ~1s before the respawn — does
  the sink feel right?") and dependent work waits for the verdict
  (z2-change-control class 3).
- User feedback from the list is a bug report with authority: "believe the
  specific symptom" (playbook §5) — route it to z2-debugging-playbook.

## When NOT to use this skill

- **z2-diagnostics-and-tooling** — actually RUNNING probes/soaks, output
  interpretation mechanics, long-probe handling, measurement tooling (PIL
  pixel checks), debug hooks (`--hitboxes`, `--force=`).
- **z2-change-control** — classifying a change, which gates/approvals apply,
  scope questions, batch lifecycle; it mandates THAT the suite runs — this
  skill defines what the results must show.
- **z2-analysis-toolkit** — HOW to produce a derivation (round-trip anchor
  proofs, grid mini-interpreters, 4.4 arithmetic worked examples) that §2
  requires you to cite.
- **z2-debugging-playbook** — a probe or soak is red and you need triage.
- **z2-run-and-operate** — game/viewer run commands, soak flag reference,
  export, re-extraction mechanics.
- **z2-docs-and-writing** — citation format, `[V]/[P]/[?]` marker mechanics,
  where to record the batch log entry.

## Provenance and maintenance

Written 2026-07-05 from repo ground truth; volatile facts refreshed
2026-07-19 (session 40m, task #223 / audit F6: probe_ui landed → seven-probe
suite, current check censuses, probe_player quit fixed, Area-VIII dead block
fixed, exact-name stray-kill rule, probe user:// sandbox invariant, the
bridge/windowed self-verification lanes). Primary sources:
GM_PORTING_PLAYBOOK.md §3 (verification discipline; the literals incident,
verbatim), CLAUDE.md (probe rule, eyeball rule), `godot/tests/*.gd` (all six
probes + service_boot read in full; check counts measured by static grep),
ARCHITECTURE.md §II.1 (suite-as-contract) + §III.6 (per-step verification
records, felt/neutral labels), notes/PROGRESS.md (per-batch verification
lines; probe_load_all totals), DEFERRED.md (screenshot limitation),
docs/gm/README.md (canon, `[P]` marker), `godot/scripts/main.gd` (soak flags,
QUIT line, HOME_SCENE). Session-log claims are labeled inline
(probe_enemy_ai runtime; `--shot` hang; "suite + boot + 2 soaks" phrasing;
eyeball-list wording).

Volatile facts — re-verify before relying. (Copy-paste caveat: `\|` inside
the table cells below is **markdown escaping** — when copying a
`Select-String` pattern out of the table, un-escape it to a bare `|`; in .NET
regex `\|` is a literal pipe character and the pattern will match nothing.)

| Fact (as of 2026-07-19, session 40m) | Re-verify with |
|---|---|
| check() sites: services 186 / player 151 / enemy_ai 724 / palace 616 / overworld 197 / load_all 0 / ui 432 (total 2306 static; 2346 execute — looped sites; 40t added 5 dc_ pins) | `Get-ChildItem Q:\claude_code\z2-gm-port\godot\tests\probe_*.gd \| ForEach-Object { "{0}: {1}" -f $_.Name, (Select-String -Path $_.FullName -Pattern '^\s*check\(').Count }` |
| Seven probes + service_boot, no eighth (probe_beamdbg deleted 40m) | `Get-ChildItem Q:\claude_code\z2-gm-port\godot\tests\*.gd` |
| Success tokens per probe (§3 table) | `Select-String -Path Q:\claude_code\z2-gm-port\godot\tests\*.gd -Pattern 'PROBE_\w+_OK\|ALL .*PASSED\|PROBE_OK'` |
| Seeds (1337 in player/enemy_ai/overworld; 1 in services; none in palace/load_all/ui) | `Select-String -Path Q:\claude_code\z2-gm-port\godot\tests\*.gd -Pattern 'seed\('` |
| All seven probes exit 0 on success (the old probe_player unreachable-quit wedge is FIXED — verdict + `quit(0/1)` reachable at the `_init` tail) | run any probe and check `$LASTEXITCODE`; if a probe starts wedging again, restore the token-then-kill-strays caveat |
| Probes never touch real `user://` saves: probe_services/overworld/palace/ui all sandbox `SaveGame.dir = "user://probe_slots/"` at boot and never restore it (session 40m, task #220) | after a full suite run, real `user://save_*.json` mtimes unchanged; `Select-String -Path Q:\claude_code\z2-gm-port\godot\tests\probe_*.gd -Pattern 'SaveGame.dir'` — any restore to bare `"user://"` mid-probe is a regression |
| Scene JSON census 663 | `(Get-ChildItem Q:\claude_code\z2-gm-port\godot\data\rm_tile_data -Recurse -Filter *.json \| Measure-Object).Count` |
| load_all totals (~2.02M cells, 0 unresolved) | the probe prints fresh totals every run — trust the run, not this file |
| Soak flags + QUIT format + HOME_SCENE TownA_007 | `Select-String -Path Q:\claude_code\z2-gm-port\godot\scripts\main.gd -Pattern '--frames=\|--play\|--scene=\|QUIT \|HOME_SCENE'` |
| Latest verification baseline: suite 7/7, 2346 runtime / 0 FAIL / 0 SCRIPT ERROR (session 40t) | read HANDOFF.md's newest session block + ARCHITECTURE.md §II.1 |
| probe_enemy_ai runtime: seconds clean; >2 min historically under wedge contention | time the next full-suite run |
| Grep gotcha: probe_enemy_ai has an OK pin whose LABEL contains the word "FAIL" — count failures with `^\s*FAIL`, never a bare `FAIL` substring. AND (audit-3 A2): Select-String is case-INsensitive by default, so `^\s*FAIL` also matches probe_load_all's benign `failed loads: 0 []` reporting line — add `-CaseSensitive` when counting | `Select-String -CaseSensitive -Path <log> -Pattern '^\s*FAIL'` |

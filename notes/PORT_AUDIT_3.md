# PORT AUDIT #3 — post-40r state audit (2026-07-25, task #229)

Third audit (predecessors: notes/PORT_GAP_AUDIT.md, notes/PORT_AUDIT_2.md
= #217, session 40k). Scope: everything since 40k — the F1-F6 fix batch
(40l/40m), the 40n deviation rows, the 40p/40q digest CLI kit, the 40r
bridge digest — plus a full fresh measurement pass. Method per
z2-validation-and-qa (4-condition pass policy, both-direction count
reconciliation, literals untouched).

## 1. Verification state (measured this audit, 2026-07-25 ~04:20)

| Gate | Result |
|---|---|
| Suite | **7/7 OK** — services 186/0, player 151/0, enemy_ai 737/0, palace 616/0, overworld 207/0, load_all 0 FAIL-loads, ui 444/0; all exit 0; total wall ~31 s |
| (a) tokens | 7/7 present |
| (b) FAIL lines | 0 real (see finding A2) |
| (c) SCRIPT ERROR | 0 across all logs |
| (d) reconciliation | static census 186+151+724+616+197+0+427 = **2301** == ARCHITECTURE §II.1 exactly; runtime 2341 = static + the recorded benign looped-site surpluses (enemy_ai +13, overworld +10, ui +17) — both directions clean |
| Soaks | default boot (title lane) + TownA_007 + PalcA_016, 600f each: QUIT clean, 0 SCRIPT ERROR, sane end states (_TownA_9 pc=(504,184); _PalcA_10 pc=(504,160)) |
| Export | build\ZALiA.exe 2026-07-19 17:52 > newest code mtime 17:50 (main.gd) — **current** (40r changed no code) |
| Real saves | user:// = save_1.json stub + save.json only; ZERO rando sidecars (40r cleanup held) |

## 2. #217 F1-F6 stick-check — ALL HOLD

- **F1** eliminate seed re-roll: file_select.gd:519-522 (Eliminate_update:30-31
  citation + `change_seed(fn, randi())`) present.
- **F2** `_exit_open_live` rando-vs-latch reorder: main.gd:3221 def; consumers
  :3263/:4667/:4706 with the Exit_construct:43-62 order comment.
- **F3** probe sandbox: all four save-touching probes set
  `SaveGame.dir = "user://probe_slots/"` at boot; the only mid-probe
  save/restore (probe_palace:3807-3821, `__l3eye_`) restores to the CAPTURED
  sandboxed dir, never bare `user://` — compliant. Real-save mtimes
  unchanged post-suite.
- **F4** tests dir: exactly 7 probe_*.gd + service_boot.gd, no strays.
- **F5** ARCHITECTURE §II.1 = 2301/2341 == fresh measurement.
- **F6** skill volatile table == fresh measurement (one new gotcha to add —
  finding A2).

## 3. New-code audit (post-40k): the digest CLI kit — PASS

Read fresh (main.gd arg parse :995-1046, application :1116-1134, frames
:1138-1167, shot :1169-1179, screenshot batch :1189-1214, driver
:2026-2032, helpers :6191-6231; menu_director _FAST_PATH_FLAGS;
file_select_rando 40n rows):

- **Default-inert PROVEN**: all kit vars default 0/false/empty; a bare
  600f soak printed zero BOOT_/SCREENSHOT/INPUTSCRIPT/STATE_DUMPED lines.
- The bare `n=`/`a=`/`t=` companion tokens collide with no other flag and
  configure state only the armed block reads.
- Precedence correct: `--frames` block returns before the screenshot
  block (documented in game-cli.md); `--shot` has its post-quit `return`.
- Helpers defensive: `_load_input_script` missing-file → print + return;
  `_statedump_loop` re-checks `is_inside_tree()` after awaits; both write
  only under screenshots/.
- The `_physics_process` inputscript driver is gated on
  `not _inscript.is_empty()` — zero vanilla-lane cost.
- 40n rows: census-excluded per ruling, 5 rn_ pins green in this run.

## 4. Findings (ranked; ASSESSMENT-ONLY — no fixes applied)

| # | Sev | Finding | Recommendation |
|---|---|---|---|
| A2 | minor/tooling | The z2-validation-and-qa re-verify grep `^\s*FAIL` run through Select-String (case-INsensitive default) matches probe_load_all's benign `failed loads: 0 []` reporting line | Add `-CaseSensitive` to the skill's volatile-table command + extend the existing FAIL-label gotcha row. The runner itself is immune (per-probe counters) |
| A3 | cosmetic | probe_palace stderr carries 2 engine ERRORs: `get_meta 'bgr1_material'` via tile_world.gd:135 `_ensure_runtime_layer` — Godot treats an explicit `null` default as NO default and pushes the error when the key is absent. Probe-context only (scene_loader.gd:394 always sets the meta in-game); checks unaffected (616/0). Same idiom at npc.gd:1623 (equally in-game-silent) | Optional polish: `has_meta()` guard in `_ensure_runtime_layer`. Not gameplay; class-2 hygiene if ever batched |
| A4 | hygiene-minor | (i) 2 stray `Godot_v4.7-stable_win64_console` processes existed before the suite (runner killed by exact name — origin unknown, likely a prior session's wedge). (ii) screenshots/t1 t2 t3 hold 6 stale Jul-12 HOME-key shot+json pairs | (i) none — runner handles it; (ii) prune candidates, USER CONFIRM before deleting (not this session's artifacts) |
| A5 | known-benign | Exit-teardown stderr noise (leaked RIDs/ObjectDB instances/resources-in-use at exit) on enemy_ai/overworld/palace — long-standing Godot static-teardown noise on passing probes, unchanged | None; record so future audits don't re-investigate |

Zero correctness findings. Zero fidelity findings. Zero doc-drift findings
(ARCHITECTURE counts, HANDOFF header claims, and the build stamp all match
fresh measurements).

## 5. Open-work inventory (the honest "what's left")

- **#155 user playtest** (the standing gate) — pre-screened by the 40j +
  40r digests; riders: RANDO-OFF-yet-shuffled card check, hint/palette
  feel, quest-2 + rando eyeball lists, #205 residue tour, --minigame
  gallery, dripper drips.
- **DEFERRED.md: 18 open boxes**, ALL conscious: recorded dialects (SORRY
  strings, editor layout, doll-count, grid dialect, GM write-only keys),
  user-decision items (MazIs Blooby recipe, MiniGameA in-world entry,
  custom PNG tilesets), conscious simplifications (Ganon 3-form phases
  4+, W5 walk-off, quest clock fixed-frame vs wall-clock). **No
  missing-gameplay rows.**
- ~~**40j DEFECT CANDIDATE**~~ **ROOT-CAUSED + FIXED session 40t (task
  #230)**: load_save() loaded any on-disk sidecar even for an UNCREATED
  slot (a pairing GM cannot produce — FileSelect_Main_update:26-37 +
  register_file:142-147). Fixed with a save_created gate (debug_file
  override preserved), 5 dc_ probe_ui pins (RED→GREEN), suite 2346/0,
  soaks + rando-lane soak clean, export 2026-07-25 05:37.
- NO open coding queue otherwise.

## 6. State assessment

**Grade: ship-ready pending the human playtest.** Quest 1 AND quest 2 are
finishable start→credits hands-off; the full 26-sub-randomizer port incl.
UI, hints, palettes, and structural shuffles is shipped and digest-proven;
the contract suite is green with real both-direction reconciliation and
provably leaves real saves untouched; docs of record, skills, build, and
memory all match fresh measurements; the only substantive open items are
one filed defect candidate (rando-sidecar + FileSelect interaction) and
the user-gated playtest. The audit found nothing requiring code change —
the four findings are a tooling-doc one-liner, a cosmetic stderr idiom,
and two hygiene notes.

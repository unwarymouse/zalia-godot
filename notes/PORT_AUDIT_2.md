# PORT AUDIT 2 — repo-wide fidelity + coverage re-audit (task #217)

Date: 2026-07-19 (session 40k). Research-only pass in the #41/#45/#47
tradition — **no code was changed**; the fix batch below is USER-GATED.
Method: (0) full 7-probe baseline + census reconciliation; (1) machine
coverage-matrix regen (scratch `coverage_matrix_217.py`, session
scratchpad — method documented in §1, re-derivable); (2) stratified GML
fidelity sampling weighted to the 40g-40i ships; (3) doc-drift pass;
(4) the session-40j ⚠ DEFECT CANDIDATE run to ground (static reads +
an empirical headless load-lane repro).

---

## 0. Suite baseline (2026-07-19, run DIRECTLY via run_all_probes.ps1)

| probe | runtime OK/FAIL | static `check(` sites | note |
|---|---|---|---|
| probe_services | 186/0 | 186 | |
| probe_player | 151/0 | 151 | exit 0 — the old "unreachable quit()" wedge is FIXED |
| probe_enemy_ai | 737/0 | 724 | runtime > static = loop-driven checks; the 2026-07-05 Area-VIII dead block (:980) is GONE |
| probe_palace | 616/0 | 616 | |
| probe_overworld | 207/0 | 197 | |
| probe_load_all | totals model | 0 | all scenes + OW load clean |
| probe_ui | 431/0 | 414 | |
| **total** | **2328/0** | 2288 | zero `SCRIPT ERROR` lines in any log |

## 1. Coverage matrix (regen — the session-19 method, quest-2 + rando in scope)

Universe: every spawn row in `godot/data/spawns.json` (149 objects /
3832 rows) cross-referenced against main.gd `_populate_spawns`
(:4354-5630) simulating the real chain: explicit `oname` literals,
`NPC_` prefix, `SPAWNER_MAP` (:249), `Kakusu.CONFIG`, `enemy_db` →
`_make_ai_enemy` (oname arms + `ai`-tag arms), `ItemPickup.known`.

| class | objs | rows |
|---|---|---|
| DEDICATED | 55 | 2499 |
| FAITHFUL-AI | 33 | 903 |
| ITEM | 29 | 177 |
| SPAWNER | 10 | 158 |
| NPC/prefix | 10 | 83 |
| KAKUSU | 12 | 12 |
| **MARKER (gap)** | **0** | **0** |
| **DB-GENERIC (wrong-brained)** | **0** | **0** |

- **Every spawn row routes to a real handler.** The PORT_GAP_AUDIT
  (2026-07-06) gap universe — 17 marker objects, 6 wrong-brained
  generics — is fully closed.
- Every spawned `enemy_db` object resolves a faithful brain: the one
  `ai`-tag with no arm (`octorok`, Aneru01) is caught by its oname arm
  (`_make_ai_enemy:3947` → make_octorok); the 5 empty-tag objects are
  exactly the other oname arms.
- Zero shadowed dispatch branches (no explicit `oname ==` after the
  `enemy_db` elif names an enemy_db key).
- Code-created chains spot-checked present: NPC_2, Rebonack01B,
  Helmethead heads (in boss_helmethead.gd), Bot_A, ElevatorB ferry (in
  platform_raft.gd/spawner.gd TogglingPath), SmasherTrap, ItmE0,
  ShadowBoss chain, Doorway sprites.

## 2. Stratified fidelity samples (weighted to 40g-40i ships) — ALL PASS

| # | sample | result |
|---|---|---|
| A | **S6b host+src merge** vs g_Room_Start_1c | PASS. Pass-1 src 1b-emit/1d-donate (1c:13-24), pass-2 `min` cap (1c:29) + lockstep index consumption on a non-1d host row (1c:30-35), b∩d order (1b test first in pass 1, direct 1d in pass 2), item cond-match else safe-pos `j==i+1||j==scount` with break-on-first (GM 1-based 1:88-106), CENTER→corner — all verified line-level against main.gd:4235-4321. |
| B | **Drip overdraw** vs Spawner_Drop_init2/_draw | PASS. $E0E5F1F1 fallback + solid-above $E2E8 top (init2:24-29, cols xl>>3 and +1), ts=14+dungeon_num (1-7→15-21), `_Type` table 0→21/1→15/2→16/3→17/4→22 default 15, byte decode `(b&15)<<3 / ((b>>4)&15)<<3`. **The init2:60-62 `_Rando_Tileset_` re-read dead-read claim is now PROVEN**: the writer targets `dm_save_data_dungeon_tileset` (Rando_randomize_dungeon_tilesets:51-52), read back as `f.dm_rando_dungeon_tileset` (scene_enter_add_tiles:393) — init2:62 reads `f.dm_rando`, the wrong map → always default. Port's un-swapped overdraw is GM-exact. |
| C | **Door visuals** vs Exit_draw/Exit_construct | PASS. Hole (xl, ((yb>>3-1)<<3)-32) ww×32 C_BLK1 gated open&&draw_open (Exit_draw:9-15); doorway top-left (xl, ((yb-20)>>2<<2)-20) ids 716/717 palidx-defaulted (Exit_draw:1-7, construct:76-86); `hh += sign(type&DOOR)` ≡ port `(type&240)==16` — exit-type census shows high nibbles only ever 0/16/32/64 (1426/189/194/2), never combined. One LATENT note → finding F2. |
| D | **QuitAppMenu penalty** vs update_QuitAppMenu:97-104 | PASS. Gated absent⇒ON, `round(xp*0.25)` banker's (mod_Gameover_XP_PENALTY=0.25, init_mod_control_props:48), clamp 0-9999, `death_count += lives; lives = 0`. |
| E | **Flute warp credit** vs g_Room_Start:123-128 | PASS. Town-room entry sets `_Warp_Qualified` + `_Warp_Qualified<TOWN>`, TOWN = the `_Overworld_Town_Name` overlay redirect else geographic (97-room towns census keys the credit). |
| F | Moai / town-rando / biome lanes | Covered by the 40e-40h leader ship reviews + r5s_ pins; not re-derived (probe-pinned). |

## 3. ⚠ DEFECT CANDIDATE (40j digest) — RESOLVED: NOT A PORT DEFECT

The 40j observation: a FileSelect-started slot-1 file booted the
QUEST-2 North-Castle state (awake ver-2 Zelda + 0Z_01_ greet) with
seed-777 sidecars on disk; the slot file was an uncreated stub.

**Static findings (all GM-faithful):**
- Starting an UNCREATED slot is GM behavior: FileSelect_Main_update:22-48
  has **no created gate** (`if (Main_cursor < 3)` starts unconditionally;
  only cursor MOVEMENT skips uncreated slots) — the port matches.
- GM file_load:22 `clamp(val(undefined),1,2)` = quest 1 for an
  uncreated slot — port load_save (save_game.gd:657) matches.
- The only production quest_num writers: `--quest2` flag (main.gd:930),
  quest2_rollover (save_game.gd:262), save load (save_game.gd:657).
  **No boot-path reader of `_File_Start_Quest` exists outside the
  register lane** (file_select.gd:471) — the sidecar cannot leak quest 2
  into a load. The DIGEST's scene_loader:55-61 suspect is exonerated.

**Empirical repro (headless scratch probe, exact digest disk state —
stub `{"save_created":0}` + freshly generated 777 sidecars):**

```
Q2BOOT load_save -> scene='' quest_num=1 save_name='        ' rando_active=true
Q2BOOT ver-2 Zelda would be SKIPPED (correct q1)
```

**Mechanism reconstruction:** the blind digest input lanes (fsel2-4)
passed through the REGISTER page and the RANDO editor (caps 25/30/33-37).
Enter presses inside the editor can toggle RANDO ON and cycle **START
QUEST** (the first MAIN-page row, file_select_rando.gd:134 — a REAL GM
row, FileSelect_Rando_get_rando_settings). A subsequent register then
starts quest 2 **GM-faithfully** via `_File_Start_Quest`
(FileSelect_register_file:20-29 parity, file_select.gd:471), keeping the
slot's existing 777 seed. A LATER lane's confirmed pass through
ELIMINATION MODE wiped slot 1 back to an uncreated stub
(eliminate_slot writes exactly `{"save_created":0,"save_name":"        "}`),
leaving the disk state the digest photographed. Every observation is
accounted for; the load/start lanes are proven clean.

**One REAL fidelity gap found in the neighborhood → finding F1.**

## 4. Findings (ranked; fix batch USER-GATED — no code this session)

- [x] **F1 (fidelity, small): eliminate does not re-roll the slot seed.**
  GM FileSelect_Eliminate_update:30-31 runs `randomize()` +
  `FileSelect_change_rando_seed(_FILE_NUM, random_get_seed())` on every
  elimination; the port's `_eliminate_update` (file_select.gd:490-496)
  blanks the slot but keeps the old seed — a re-registered slot reuses
  the stale seed instead of a fresh random one (exactly why the digest
  slot stayed 777). Unrecorded anywhere. Fix: one call in the eliminate
  branch mirroring GM; pin via a probe_ui check.
  **FIXED session 40l (task #218) — and the gap was WIDER than this row:
  the session seed map (`rando.seeds`, the dm_RandoSeeds analog) was
  never hydrated at all, so a fresh register had used seed 0. Shipped as
  the whole GM lifecycle: open() hydration (Create:257-275 /
  Room_Start:49-67, incl. the :58-61 q2-defaults-to-q1 chained-default
  quirk, via the new SaveGame.slot_seeds()), the eliminate re-roll, and
  seeds carried across the register-lane editor reset (GM destroys the
  map at Room_End only). 4 rn_ pins; DEFERRED row ticked.**
- [x] **F2 (latent, record-only recommended): `_exit_open_live` priority
  order vs Exit_construct.** GM resolves authored `_Open` (:43) → rando
  `_Open` override (:44) → the MidoChurch/FastTravel quest latches
  (:45-62, which FORCE open even over a rando row). The port helper
  (main.gd:3109-3117) lets a rando `_Open` row beat the latched
  quest-open. **Unreachable today**: the S5 generator's `_Open` targets
  (fasttravel-A + backside-A exits, town_rando.json) never intersect the
  3 latch exits (`_TownA_A01`, `_TownA_1900`, `_WestA_4000`) — verified
  by census. Recommend: record here + a DEFERRED row; reorder only if a
  future lane ever authors `_Open` on a latch exit.
  **FIXED session 40l (task #219 — the user opted INTO the reorder):
  the helper now runs the full :43-62 order (latch beats a rando-closed
  row), and `_check_exits`' duplicate inline resolution (main.gd:
  3144-3154) was routed through the helper. 4 eol_ pins; DEFERRED row
  ticked.**
- [x] **F3 (probe hygiene): probe_ui leaks a REGISTERED `save_3.json`
  into user:// on every suite run** (register-lane test writes
  `save_created:1`, `quest_dur:123456789`, scene TownA_000 and never
  cleans up). Harmless to gameplay (slot 3), but it fabricates a
  created-looking save on the user's disk. Fix: eliminate/delete in the
  probe's teardown.
  **WIDENED session 40l: probe_palace ALSO leaks — its crystal-ceremony
  drive (probe_palace.gd:452-463) reaches CrystalHolder DONE and
  crystal_holder.gd:81 calls SaveGame.save() with the REAL `user://`
  dir + current_slot 1, rewriting `save_1.json` as a created
  default-stats save every suite run (mtime-proven in the probe_palace
  window, 2026-07-19 12:48:04; this also retro-explains part of the 40j
  slot-1 confusion). 40l restored the uncreated stub by hand; task #220
  now covers BOTH probes (sandbox via the probe_palace:3801-3816
  `__l3eye_` pattern, or teardown-eliminate).**
  **FIXED session 40m (task #220), both probes + a leak sweep:**
  probe_ui's `SaveGame.dir = "user://"` restore (old :1214) removed —
  the probe now stays in the `user://probe_slots/` sandbox for its whole
  lifetime (that restore is what exposed the ge_ quest-clock block's
  `save_3.json` write; the block also tidies its sandbox file now), and
  probe_palace got the same boot-level sandbox as the other three probes
  (its crystal-rite `SaveGame.save()` via crystal_holder.gd:81 now lands
  in probe_slots). A repo-wide `SaveGame.save(` sweep confirmed
  probe_overworld/probe_services were already sandboxed at boot — no
  third leak. PROVEN: full suite run, real `save_1.json`/`save.json`
  mtimes unchanged + slot-1 stub intact + no `save_3.json` reborn; the
  leaked user://save_3.json (quest_dur 123456789 / TownA_000) deleted.
- [x] **F4 (hygiene): stray `godot/tests/probe_beamdbg.gd`** — 0 checks,
  not in the suite, not in any doc of record. Delete or register.
  **FIXED session 40m (task #221): DELETED** (+ its .uid). Read first:
  a pure debug scratch (two push_warning dumps of PlayerBeam/GameObj
  state, zero checks) — nothing worth registering.
- [ ] **F5 (doc drift, apply as doc-only fixes): ARCHITECTURE.md** —
  §II.1 "~200 deterministic behavioral asserts" (actual: 2288 static /
  2328 executing, 2026-07-19); Part IV stale rows: Tyell "partially
  read" (Tyell + TyellManager SHIPPED, task #53), "Boss arena gates
  (obj 221) — blocks step 6" (ArenaGate shipped with the boss
  campaigns), "TownB rooms (deferred with quest 2)" (TownB shipped,
  task #183).
- [x] **F6 (skill drift): `.claude/skills/z2-validation-and-qa`** §3
  still says six probes + probe_ui-pending, carries the probe_player
  unreachable-quit caveat (fixed — exits 0 today) and the
  probe_enemy_ai Area-VIII dead-block annotation (gone — 737 execute).
  **FIXED session 40m (task #223), doc-only, all facts re-measured
  before writing**: seven-probe inventory (probe_ui landed; per-probe
  static census 186/151/724/616/197/0/422 = 2296, runtime 2336 —
  looped sites make runtime ≥ static, the (d)-reconciliation note now
  covers both directions), probe_player quit fixed (all seven exit 0),
  Area-VIII annotation retired (kept as the historical token-can-lie
  incident), §5 ALL SIX → ALL SEVEN. Also fixed while in there: the
  skill's two `Stop-Process -Name 'Godot*'` blanket-kill instructions
  → exact image name only (the blanket pattern killed the user's
  editor twice); new volatile rows for the 40m probe user:// sandbox
  invariant and the `^\s*FAIL` grep gotcha; the "cannot see the game"
  / windowed-path-dead claims updated for the godot-ai bridge + the
  40j shell-windowed digest lane (pre-screening only — the user's
  eyeball pass stays the visual authority).
  Update the volatile-facts table + inventory on the next skill pass.
- [x] **Resolved by this audit**: DEFERRED :706 defect candidate (§3
  verdict, ticked in DEFERRED.md with a pointer here).

## 5. What was NOT re-audited (and why)

- The extraction layer — EXTRACTION_FIDELITY_AUDIT.md stands
  (2026-07-09 5-agent audit; memory rule: don't re-audit).
- Older gameplay systems — pinned by the 2328-check suite (§0), which
  is the contract; hand-sampling them duplicates it.
- Visual claims — no display here; the standing #155 eyeball lists are
  the gate.

Hygiene: my repro artifacts (slot-1 777 sidecars + the staged stub) were
removed after the run; `save.json` (Jul 10) untouched; no stray Godot
processes (owned children only, exact-name kills).

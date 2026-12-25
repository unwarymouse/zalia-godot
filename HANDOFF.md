# Handoff

> Generated: 2026-12-21 21:35 EST
> Project: `Q:\claude_code\z2-gm-port` — ZALiA (GameMaker Studio 1.4) → Godot 4.7 port
> Session summary: Orchestrated parity waves 1–5 with subagents; Wave 5 is half done (R1 committed, R2 interrupted mid-task) and the user paused for a PC restart.
> The previous project handoff (July, historical, partly superseded) moved to `notes/HANDOFF_2026-07-25.md`.

## Goal

Finish the behaviour-exact port. You are the **Orchestrator / Architect / Integration Reviewer**,
not the implementer. Definition of Done: `PORT_HANDOFF.md` has zero BROKEN / unapproved PARTIAL /
NOT STARTED rows; the compile gate exits 0; a headless smoke enters every ported room cleanly;
the user has a manual QA checklist for what headless cannot verify.

## Current State

HEAD `1a1e1f7` on `master`. Working tree: only this file and the rename of the old handoff
are uncommitted. No Godot processes running. All subagents from the session are gone after the
restart — spawn fresh ones.

**Working (lead's own gate at `1a1e1f7`):**
- Compile gate `COMPILE_GATE scripts=148 failed=0`.
- Probes, 0 FAIL / 0 script errors: services 362, player 154, enemy_ai 1105, palace 771,
  overworld 207, ui 465, load_all `PROBE_OK`.
- Boot + 12 room soaks clean (incl. `--killboss` in PalcA_012, PalcB_016, PalcD_025, PalcG_029).
- At `8bdd3cd`/`df52eb7` (Wave 4): 663/663-room sweep clean; Barba, Ganon1, Ganon2, Ganon3
  each killed through real scripted input to their TRAVEL/end state (Ganon3 hp 0 at f104584,
  then `CutsceneGameEnd1B` in WestA_059). All under `--god`.

**Not verified at `1a1e1f7`:** Barba/Ganon soaks and the 663-room sweep were NOT re-run after
the Wave 5 edits (boss files changed in R2).

**Unknown / broken:**
- Wave 5 task **R2 was interrupted** (idle reason "interrupted", not the spend limit; the user
  has not said whether they did it). Its partial edits ARE committed in `1a1e1f7` but
  **unreviewed** — nobody knows which of its 8 items are done.
- No in-game checklist from any wave has been confirmed by the user.

## Files in Play

| File | Why It Matters |
|------|---------------|
| `PORT_HANDOFF.md` | The orchestrator's record: §4h = Wave 4 record + open items S1–S9; §5 = user decisions D-1..D-8. Read first. |
| `PORT_CONTRACT.md` | Porting contract for workers. |
| `CLAUDE.md` | Hard rules. Workers may NOT edit it (proposed wording is in PORT_HANDOFF §4h). |
| `DEFERRED.md` | The only backlog; "Port audit 2026-12-20" section; "GM engine RNG stream not bit-exact" entry. |
| `godot/tools/check_scripts_compile.gd` | Compile gate. |
| `godot/tools/smoke_rooms.gd` | Lists 663 scenes (`SMOKE_SCENE <Name>`); header documents every soak command incl. boss fights. |
| `godot/core/gm_engine_rng.gd` | `GmEngineRng` — seeded stand-in for GM's ENGINE rng (irandom/choose/ds_list_shuffle). Not bit-exact by user decision D-7. |
| `godot/core/gm_random.gd` | `GmRandom` — the game's own `rand()` LFSR. |
| `godot/scripts/main.gd` | ~7k lines, frame driver, soak flags. R2 was editing it. |
| `godot/scripts/boss_*.gd`, `game_obj.gd`, `save_game.gd`, `gm_view.gd`, `audio_sets.gd`, `world/tile_world.gd`, `tests/probe_services.gd` | R2's partially edited files (diff `df52eb7..1a1e1f7`). |
| `godot/scripts/enemy_*.gd`, `kakusu.gd`, `stab_statue.gd`, `projectile.gd`, `smasher_trap.gd`, `falling_block_spawner.gd`, `tests/probe_enemy_ai.gd`, `tests/probe_player.gd` | R1 (complete). |
| `F:/temp/z2_rd/rng_A.txt`, `rng_B.txt`, `rng_C.txt` | Audit map of ~165 `randi()` sites → GML lines. Agent-produced, known to contain errors; outside the repo, may not survive. |
| `extracted/code/gml_Script_*.gml` | Ground truth. Never guess GM behaviour. |

## What Has Been Tried (and Why It Failed)

### Trusting worker PASS claims
- **What:** Workers reported boss soaks as passing.
- **Why it failed:** Results were run-dependent (unseeded `randi()`); the lead's re-run of Ganon2 and Ganon3 failed. Always re-run the worker's exact command yourself; require 3/3.

### Reading GML truthiness as C-like
- **What:** Lead and a worker both read `if (!_dir)` with `_dir == -1` as false and concluded townsfolk always spawn at the left edge.
- **Why it failed:** In GM 1.4 a value is true only when > 0.5, so `!(-1)` is TRUE. The auditor caught it. Same family: GM `clamp(v,min,max)` returns **max** when min > max; Godot `clampi` returns min.

### Three parallel opus workers
- **What:** 3 workers at once.
- **Why it failed:** Hit the account spend/5-hour limit twice, stopping all three mid-edit. Two at a time with disjoint files has been fine.

### Isolating one worker's commit
- **What:** Per-task commits via a temp worktree.
- **Why it failed (Wave 4):** Tasks shared `probe_enemy_ai.gd` / `main.gd`; could not split. Either give each task its own probe file blocks AND accept one combined commit, or sequence them.

### Automated runs writing the user's real save
- **What:** Early soaks/probes wrote `%APPDATA%/Godot/app_userdata/zalia-godot/save_1.json` and `preferences.json` (not recoverable).
- **Fix in place:** any `--frames` run saves under `user://soak_slots/` (log line `SAVE_DIR user://soak_slots/`); probes use `user://probe_slots/`. After every gate, `stat` the three real files — expected mtimes: `save_1.json` 2026-12-20 17:46:51, `save.json` 2026-07-10 06:45:54, `preferences.json` 2026-12-20 17:55:35.

### Fresh-worktree first import
- **What:** `--headless --import` in a new `git worktree`.
- **Why it failed:** first import segfaulted once; the second completed. Run import twice in fresh worktrees.

## Current Best Theory

The remaining parity risk is concentrated in (a) R2's unreviewed partial work, (b) leftover
unseeded randomness in boss/core files, (c) a short list of unported objects. The reliable loop
is: narrow self-contained brief → worker → lead re-runs gate and the worker's own soak commands
→ read-only `port-auditor` on the diff (it found 2 Major bugs the probes had pinned as correct)
→ fix → commit.

## Next Steps

1. Ask the user: did they interrupt R2 on purpose, and should it be resumed? (Open question when the session ended.) They also asked to **pause after the two workers finished** — do not dispatch until they say go.
2. Re-establish ground truth at HEAD (commands below): import, compile gate, 7 probes, boot, soaks, and the real-save mtime check.
3. Review R2's partial work: `git diff df52eb7..1a1e1f7 -- godot/scripts/boss_*.gd godot/scripts/main.gd godot/scripts/game_obj.gd godot/scripts/save_game.gd godot/scripts/gm_view.gd godot/scripts/audio_sets.gd godot/world/tile_world.gd godot/core godot/tests/probe_services.gd`. Give that diff to a `port-auditor` (opus) against the R2 item list:
   1. Boss RNG → GmRandom/GmEngineRng with GM draw count/order: Ganon1 (all); `boss_horsehead.gd` (`Boss_update_3a.gml:8, :14-19`, one `_RAND` reused); Carock teleport off-by-one (`Carock_update_1.gml:1`) and init `attack_timer = 319+irandom(255)` (`Carock_init2.gml:74`); Ganon2 shot roll only for SpikeBall1 (`update_battle:150`); Ganon3 fire shuffle (`Ganon3_Fire_update.gml:66`) and init draw order (`init1:72, :192-193`); ShadowLonk jump rule (`ShadowBoss_update.gml:64`); Barba arena fallback `rm_w_` (`Boss_init_2.gml:1`).
   2. Remaining `randi` in `main.gd` / `tile_world.gd`; audio 25% gate (`get_audio_theme_track_random.gml:37`).
   3. `save_game.gd`: puzzles + `_Target_Game_Order` generated at file start, seeded (`FileSelect_Step.gml:110-159`), `GmEngineRng.randomize_seed()`, one call line needed in `ui/file_select.gd` `_begin_nextlife` BEFORE `_file_start_rng()`; reset `_MerchantNN_Paid` (`init_save_data1.gml:22-30`). Existing saves must load unchanged.
   4. `game_obj.gd` upward `get_ground_y` returns `(row+1)<<3`, GML `row<<3` (`get_ground_y.gml:31-34`); audit callers.
   5. `clampi` calls with crossable bounds.
   6. Ganon1 walk-off lock mask 1019 (`Ganon1_update.gml:449`).
   7. Replace source-grep checks `probe_services.gd ~:1732-1745`, `probe_palace.gd ~:5888`.
   8. **D-8 (user approved):** draw the HUD inside the shaken/shaded screen (`HUD_Draw_0.gml:1`), as the last, separate batch.
4. Dispatch a fresh `godot-porter` (opus) to finish whatever the audit shows unfinished, then re-run Barba / Ganon1 / Ganon2 (`--frames=20000`) / Ganon3 soaks and the 663-room sweep before committing.
5. Then Wave 5 task R3 (never dispatched): PORT_HANDOFF §4h S4 (flower overlay `Item_draw:5`, `enemy_bumper` `death_tick()`, partial `pc_lock` masks in chimney/elevator), S5 (platform carry of non-PC objects, MoaiOpenMouth2, Chimney, Barrier2 quest-2), S6, S7 (TownA_255/252 default spawn stuck), and check the Blaze timer note (port decrements after update; GM's pump decrements before).
6. Re-check against HEAD the items of the original baseline semantic-debt audit that no wave is known to have closed (a stale copy of that report re-arrived at session end; most of its findings were fixed in Waves 1-4, so verify each before acting): quest timer stops in the pause menu (`update_QuestTimer` runs before `can_update_frame`); XP drain runs under menus (`update_xp` only in g_Step_A2); platforms tick after the PC (`update_Platforms` before `PC_update_1`); death delayed while a dialogue is open; PlayerBeam/PlayerFlame survive the room change; `eyenocc.gd` static `_progress` stale across file loads; `enemy_bot.gd` static `_bit_seq`; keyboard map differs from GM (`Input_update2a:9-21`) and debug keys have no DevFlags gate; flying enemies' depth -248 vs FG tiles; projectile/raft depth vs PC; `death_screen.gd:262` rounding (`GameOverScreen_Create:13` banker's); `GmRandom.value(i)` = `byte(1+i)` one-off in overworld encounters (`main.gd` ~2936/2952, `ow_monster.gd:68`); Tyell manager stall (`TyellManager_update:9-57`); Mau cap scope; `get_meta(..., null)` palette sites.
7. Update `PORT_HANDOFF.md` (§4i Wave 5 record) and give the user the consolidated in-game checklist (Waves 1–5; none confirmed yet).

**Gate commands** (Git Bash; `G=Q:/godot_v4.7/Godot_v4.7-stable_win64_console.exe`; logs to `$TEMP`, never trust exit codes):
```
$G --headless --path godot --import
$G --headless --path godot -s res://tools/check_scripts_compile.gd      # COMPILE_GATE ... failed=0
$G --headless --path godot -s tests/probe_<services|player|enemy_ai|palace|overworld|load_all|ui>.gd
#   count '^  OK', '^  FAIL', 'SCRIPT ERROR|Parse Error', '^ERROR' except 'still in use at exit|leaked at exit'
$G --headless --path godot --quit-after 300
$G --headless --path godot -- --scene=<S> --play --god --frames=1500     # expect final 'QUIT frames=...'
```
Boss fight lines are in the `godot/tools/smoke_rooms.gd` header. Sweep: `smoke_rooms.gd` → 663 names → `xargs -P 5` with `--play --god --fly --frames=120`, from a clean worktree.

## Key Constraints

- **Role split:** the lead does not do bulk porting; delegate to `godot-porter` (`model: "opus"`), audits to `port-auditor` (read-only). Lead edits only `PORT_HANDOFF.md` / `PORT_CONTRACT.md`.
- **Single writer per file;** parallel workers only with disjoint write sets; max two at a time.
- Workers: foreground runs only, compile gate after each batch, never kill Godot processes they did not start, scratch in `%TEMP%`, never touch the real user dir, `CLAUDE.md` off limits.
- 4.4 signed-byte math is the gameplay — no floats; GM constants verbatim; never guess GM behaviour (read `extracted/code/`).
- Probe literals come from GML, never from port output; never weaken/delete a check (changed check = old → new → GML derivation); never pin a value drawn from `GmEngineRng`.
- Object pump decrements `timer` before the step script (`update_GameObjectMgr.gml:20-22`).
- Do not reset/clean/overwrite repo state. Commit only verified work; trailer `Co-Authored-By: Claude Fable 5.2 <noreply@anthropic.com>`.
- **D-7:** bit-exact GM engine RNG (WELL512-style, runner disassembly of `game/ZALiA.exe`) is deferred to the randomizer port.
- User communication: concise, lead with the result, report failures plainly; the user's email is private.
- No display: every batch ends with what the user must verify in-game.

## Memory Pointers

- Observations: #73336 / #73340 (real save overwritten by soaks; isolation decision), #72524 / #73543 (spend limit → fewer parallel workers), #72992 (`data_spawn` `_Depth` parses to 0), #73016 (timer decremented before step), #73193 (boss PRXM rows dropped at baseline).
- Searches worth re-running: `ZALiA Wave 5 R2 boss RNG`, `GmEngineRng irandom decision`, `port-auditor Wave 4 findings`.

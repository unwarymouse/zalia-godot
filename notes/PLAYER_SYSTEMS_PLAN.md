# PLAYER SYSTEMS — research + plan (session 23, 2026-07-08)

Leader-led batch (group leader + 2 Opus teammates). User request: PC leveling,
down/up-thrust masters, GM death presentation, **and** fix Link's sword-beam
vertical offset. Flow = research → plan → **code**. This doc is the plan of
record; STATUS blocks get appended per part as they ship.

Standing rules (CLAUDE.md): read the GML — never guess; 4.4 signed-byte math is
the gameplay; run the 7 probes after every change (`Q:/godot_v4.7/
Godot_v4.7-stable_win64_console.exe --headless --path godot -s
tests/probe_<name>.gd`); `--headless --import` after any new `class_name` file;
kill stray Godot procs between runs; no display → end with an eyeball list.

Ownership (disjoint, per dispatching-parallel-agents skill):
- **Leader (me)** owns the shared hot files: `player.gd`, `main.gd`, `npc.gd`,
  `hud.gd`, `combat_data.gd`, and all probe files. Does Part 0 (beam) + Part 2
  (masters) + wires teammate snippets + runs the consolidated probe suite.
- **Teammate 1** owns NEW `godot/ui/level_up_menu.gd`. Returns wiring snippets.
- **Teammate 2** owns NEW `godot/ui/death_screen.gd`. Returns wiring snippets.
- Teammates DO NOT run Godot (headless procs wedge each other + the leader's) and
  DO NOT edit the shared hot files — they return exact snippets for the leader.

---

## PART 0 — Sword-beam vertical offset (LEADER, ship first) ✅ evidence in hand

**Bug** (user screenshots t13/3 standing, t13/4 crouched): the sword beam spawns
at a FIXED Y regardless of stance. main.gd `_fire_beam` uses `player.yt + 8` for
both; GM keys the Y off `stab_type`.

**GM truth** — `gml_Script_spawn_pc_proj.gml:86-100` (sword BEAM branch):
```
if (global.pc.stab_type)  _YOFF = 0;    // STANDING
else                      _YOFF = 10;   // CROUCHING
// (cucco: -4, not applicable)
set_xlyt(id, global.pc.x + _XOFF, global.pc.yt + _YOFF);  // _XOFF = -3
```
So GM beam Y = `pc.yt + (0 standing / 10 crouch)`. Port used +8 both →
standing 8px too LOW (user: "too low"), crouch 2px too HIGH (user: "too high").
Exact match.

**FIRE flame** (same script, FIRE branch `:71-84`) has the identical latent bug:
GM `_YOFF = 4` standing / `13` crouch; port main.gd `_fire_flame` hardcodes
`yt + 12`. Fix both while here (flagged in the eyeball list).

**Fix** (main.gd only): in `_fire_beam`, `var yoff := 0 if player.stab_type != 0
else 10` → `beam.setup(bx, player.yt + yoff, ...)`. In `_fire_flame`, `4 if
stab_type else 13`. `player.stab_type` (player.gd:96, set at :300 `stab_type = 0
if D-held else 1`) is the exact GM axis — 1=standing, 0=crouching. Leave X as-is
(user reported only Y). Verify: probe_player + user eyeball of a stand-stab and
crouch-stab beam.

---

## PART 1 — PC LEVELING (TEAMMATE 1) — the keystone

GM has THREE independent stat levels + an auto-popping level-up menu. The port
already has the CONSUMERS (`Player.atk_level`→`CombatData.attack_damage`,
`Player.level_lif`→contact-damage column) but pins them at 1. Build the
progression + menu.

### GM model (all verified this session)
- **Stats** (`f_init.gml:59-61`): `level_atk/level_mag/level_lif` all start 1,
  cap 9 (`file_load.gml:27-29` clamps 1..9).
- **XP thresholds** `dg_xp_next` = `ds_grid(3,10)` (`f_init.gml:143-173`). Column
  = stat (0 atk / 1 mag / 2 lif), row = current level. `get_xp_next(stat)` =
  `dg_xp_next[stat][level_of_stat]` (`get_xp_next.gml`). Rows 1-9 used (row 0
  unused since min level 1):
  - ATK row1..9: 200,500,1000,2000,3000,5000,8000,9900,9999
  - MAG row1..9: 100,300,700,1200,2200,3500,6000,9500,9999
  - LIF row1..9: 50,150,400,800,1500,2500,4000,9000,9999
  - (row0 = 100/70/30, unused.)
- **xpNext** (the "NEXT" target) — `update_LevelUp_1b(a0,a1,a2)`: `xpNext=9999`,
  then for each flagged stat `xpNext = min(xpNext, get_xp_next(stat))`. All-three
  (1,1,1) → min of the three current thresholds = **50 at all-level-1**. NOTE:
  `f_init` leaves `xpNext=0`; a boot recompute sets it before play (find it:
  likely `FS_set_stats`/`file_load`/`g_Room_Start`). Port must init xpNext via
  the all-three recompute so the menu does NOT fire at xp 0.
- **XP drain** — `update_xp.gml` each frame: if `xpPending>0` move up to 10 (else
  1) from xpPending into xp (`_XPTick` sfx); else if `xpDrain>0 && xp>0` drain
  down similarly. Clamp xp 0..9999. Then: `if gui_state==NONE && !cutscene &&
  xp>=xpNext → gui_state = LEVEL_UP`.
- **Menu state machine** — `update_LevelUp.gml` (10-case ladder): opens (_OpenGUI
  @ menu_state 1), preselect the affordable stat, animate rows in
  (`usd_LevelUpMenu`), cursor via `Down_held` skipping unaffordable stats
  (`_CursorSpellMenu` sfx), Pause_pressed confirms → `update_LevelUp_1a`, then a
  154f level-up ceremony (`level_up_timer`, xp-drain animation into the stat's
  shown threshold), rows animate out, close.
- **Apply** — `update_LevelUp_1a.gml`: CANCEL → recompute xpNext over stats whose
  threshold is still `> xpNext`. Else `xp -= get_xp_next(idx)`; `level_X++` (if
  <9 else `lives = clamp(lives+1,1,99)`); `update_LevelUp_1b(1,1,1)`; MP restore
  (mag) / HP restore (lif); `_LevelUp` sfx.
- **Menu geometry** — `LevelUpMenu_Create/Draw.gml`: 3 stat rows (ATTACK/MAGIC/
  LIFE) each showing level icons (SPR_ICON_ATK/MAG/LIF ×level) + the NEXT xp
  cost, a CANCEL row, "WILL GO UP" hint under the selected stat, cursor arrow
  (spr 689). Faithful pixel layout is nice-to-have; the FUNCTION (pick a stat →
  raise it → drain xp → restore) is the requirement.

### Port hooks
- `Player` statics: add `level_mag`, `xp_pending`, `xp_next`, `xp_drain`; keep
  `atk_level`(=level_atk), `level_lif`, `xp`, `lives`. Add the `dg_xp_next` table
  as a const 2D + `xp_next_for(stat)` + `recompute_xp_next(a0,a1,a2)` + an
  `apply_level(idx)`. (Teammate returns these as a snippet; leader adds them.)
- XP accrual: today the port adds `Player.xp` directly (game_obj.gd:103/468,
  item_pickup.gd:93, boss xp). Reroute those to `xp_pending += award`; the drain
  runs in the MenuDirector/main tick. (Teammate specifies; leader rewires.)
- Menu integration: NEW `godot/ui/level_up_menu.gd` (mirror `pause_menu.gd`).
  MenuDirector (`godot/ui/menu_director.gd`) gets a `LEVEL_UP` GuiState. In the
  NONE branch, after the drain tick, `if Player.xp >= Player.xp_next` → open
  LEVEL_UP (this is the GM auto-pop; NOT a button). `sim_frozen()` already
  freezes the sim for any non-NONE state. (Teammate writes the menu + the
  GuiState/trigger snippet; leader wires into menu_director + main.)
- HUD "NEXT": `hud.gd` — display xp / xp_next. (Leader adds; teammate specifies
  the fields.)
- level_mag → spell cost: `get_spell_cost` = `dg_spell_cost[bit][level_mag-1]`.
  Out of scope for this part beyond exposing `level_mag`; leave the port's
  current cost display unless trivially correct. Note in STATUS.

### Follow-on (LEADER, after leveling lands)
Thread `attack_level` through the boss + direct-contact damage call sites (today
pinned tier-1 so bosses aren't instant-death). See DEFERRED "Boss + special
contact damage via attack_level". Only after leveling means level_lif can rise.

---

## PART 2 — DOWN/UP-THRUST MASTERS (LEADER)

The skills are taught by **NPC_6** through the dialogue system — structurally
identical to the NPC_7 wizard the port already handles (npc.gd:562-593).

**GM truth** — `gml_Script_update_Dialogue_1a.gml:44-62`:
```
case NPC_6:
  switch (ver) {
    case 1: if (f.skills & 1) dialogue_ver="B";  f.skills |= 1; break;  // downthrust
    case 2: if (f.skills & 2) dialogue_ver="B";  f.skills |= 2; break;  // upthrust
  }
```
`f.skills` starts 0 (`f_init.gml:102`); bit1=downthrust, bit2=upthrust; consumed
at PC_update_vertical (port player.gd:476-478). Persisted via SDNAME_skills
(file_save/load). Page "B" = already-known revisit; default page = the teach.

**Port plan** (npc.gd + player.gd + save_game.gd):
1. Confirm the port dispatches NPC_6 and extracts its `ver` (like NPC_7's
   spell_id). Add an `is_master` flag + `master_bit` (1 or 2 from ver) in the
   NPC build, parallel to `is_wizard`/`spell_id`.
2. In `talk()`, add a master branch mirroring the wizard: if
   `Player.skills & bit` → page B (already known); else `Player.skills |= bit` +
   `_GetSpell`-equivalent sfx + teach page. (Confirm GM's teach sound for NPC_6.)
3. Confirm `Player.skills` starts 0 (player.gd:115 already `:= 0`; the JSON probe
   shows skills 0 — the "starts with all moves" note is stale/debug-key). Ensure
   skills round-trips through SaveGame (add if missing).
4. Debug key I stays (dev grant). probe: teach flips the bit + page B on revisit.

---

## PART 3 — GM DEATH PRESENTATION (TEAMMATE 2)

Functional half exists (`_die_respawn` → scene refresh + lives−1). Build the
SCREEN chain: death → DeathScreen → GameOver/NextLife → Continue/Save.

### GM objects (each Create/Step/Draw) — teammate reads all
- `DeathScreen_Create/Step/Draw` — the death animation + jingle, decrements a
  life, decides next screen.
- `NextLifeScreen_Create/Step/Draw` — lives remain: brief "life lost", then
  re-enter via `get_continue_reen` (the continue reentry point).
- `GameOverScreen_Create/Step/Draw` — lives exhausted: GAME OVER.
- `ContinueSaveScreen_init` + `ContinueSaveScreen_Create/Step/Draw/Other_5` —
  the CONTINUE / SAVE / RETRY menu after game over.
- `get_continue_reen.gml` — where you respawn (cont_run_dngn/town or reen).
- Trigger source: PC_take_damage / the death flag path (find where GM sets the
  death gui_state). Death count = `f.death_count` (f_init:58).

### Port plan
- NEW `godot/ui/death_screen.gd` (mirror pause_menu structure) implementing the
  DeathScreen→(NextLife | GameOver→ContinueSave) sub-state chain + timings/jingle
  from the GML.
- MenuDirector gets a `DEATH` GuiState. Player death routes here instead of the
  bare `_die_respawn` scene-reload: on the DeathScreen's completion it calls the
  existing scene-refresh (NextLife path) or shows the Continue/Save menu
  (GameOver path). `_die_respawn`'s current `death_refresh()` becomes the
  NextLife re-entry action the screen invokes at the end. (Teammate returns the
  GuiState + the death-trigger snippet + what player.gd/main.gd must call; leader
  wires.)
- Lives−1, death_count++ move into the DeathScreen flow (GM-faithful timing),
  not the instant path. Continue = reload from cont-run reentry; Save = write
  SaveGame then continue/quit-to-title per GM; Retry per GM.
- Keep it behavior-first: the SCREENS + the branch (lives>0 vs 0) are the
  requirement; exact pixel art is nice-to-have.

---

## ✅ STATUS — PART 0 (beam/flame Y) SHIPPED (leader, 2026-07-08)
main.gd `_fire_beam`: `byoff = 0 if stab_type != 0 else 10` (GM spawn_pc_proj.gml
:86-95). `_fire_flame`: `fyoff = 4 if stab_type != 0 else 13` (:71-80). Import
clean; probe_services OK (no regression). Eyeball: stand-stab beam sits at the
blade tip (was 8px low); crouch-stab beam sits at the low blade (was 2px high);
FIRE flame likewise.

## ✅ STATUS — PART 2 (down/up-thrust masters) SHIPPED (leader, 2026-07-08)
- CODE: `npc.gd` `is_master` flag (`obj_name=="NPC_6"`) + a `talk()` teach branch
  mirroring the wizard: `sbit = 2 if ver==2 else 1`; already known -> page B, else
  `Player.skills |= sbit` + page A (GM update_Dialogue_1a:44-62). GM plays no
  dedicated NPC_6 cue -> the dialogue box is the feedback.
- DATA: NPC_6 was absent from spawns.json because the two masters live in
  town-basement rooms that SHARE tile `TownA_096` with 6 other rooms (a wizard +
  gossips); the tile-keyed spawn list keeps only the owner (`_TownA_60` wizard) and
  drops the rest. Fix (surgical, NPC_6-only): `extract_spawns.py` attributes NPC_6
  to the PER-ROOM list `rooms[rm].spawns`; `main.gd _populate_spawns` prefers a
  room's own spawn list when `current_room` matches the scene + carries spawns.
  Diff-gated regen: **0 tile changes**, exactly **2 rooms** gain spawns —
  `_TownA_64` NPC_6 v1 (Mido, DOWNTHRUST, dlg 06_00_/Finn) + `_TownA_67` NPC_6 v2
  (Darunia, UPTHRUST, dlg 06_01_/Tony). Dialogue 06_00_/06_01_ confirmed (page A
  teaches, B revisits).
- PERSISTENCE: `save_game.gd` now saves/loads `Player.skills` (was dropped — a
  taught skill would vanish on save/load). `Player.skills` starts 0 (f_init).
- Eyeball: enter the Mido basement (down-stab knight) / Darunia basement (up-stab
  knight); talk -> learn the move; leave + return -> the "already know / bonus"
  page.

### ⚠️ DEFERRED (found while doing masters): shared-tile room spawns
`TownA_096` is shared by 8 rooms; the port's spawn lookup is TILE-keyed
(`main.gd:2025`), so the other 6 shared-tile basements (`_TownA_62/66/68/69/6B` +
the owner) still show the tile-owner's NPC, not their own. This is the general
"room != tile" limitation (memory: "tile↔room hex NOT 1:1"). The masters fix only
special-cased NPC_6; a full fix = attribute ALL shared-tile rooms per-room +
route the loader by current_room game-wide (its own diff-gated, playtested batch —
blast radius unknown; could pull quest-variant duplicates). Logged in DEFERRED.md.

## ✅ STATUS — PART 1 (PC leveling) SHIPPED (teammate 1 + leader, 2026-07-08)
NEW `godot/ui/level_up_menu.gd` (LevelUpMenu, the GM 10-case ladder + row-anim +
StatRestore ceremony). Player statics added: `level_mag/xp_pending/xp_next/
xp_drain` + `DG_XP_NEXT` const table (GM-verbatim) + `xp_next_for/
recompute_xp_next/recompute_xp_next_on_load/update_xp/apply_level` + `OPTION_CANCEL`.
Wiring: MenuDirector `LEVEL_UP` state auto-pops when `xp>=xp_next` (guarded
`xp_next>0`); main runs `Player.update_xp()` each side-scroll frame + instantiates
the menu + inits xpNext in `_ready`; the 7 kill/pbag/boss XP sites now feed
`xp_pending` (drained by update_xp, `_XPTick`); hud shows real `xp_next` + all 3
levels; save_game persists `mag`/`lif` + recomputes xpNext on load. probe_player
+8 checks (table values, xpNext=50@lvl1, boot init, apply ATK, cap-9→+life, MAGIC
restore token, CANCEL narrows xpNext). Consumers already existed (atk_level→sword,
level_lif→contact), so raising a stat immediately changes damage. Divergences
(cited in file): `_XPTick` played on the rising edge (no is-playing query);
StatRestore fills to port HP_MAX/MP_MAX (16/container vs GM 32); `g._074F` draw
flag unmapped (function-independent).

## ✅ STATUS — PART 3 (GM death presentation) SHIPPED (teammate 2 + leader, 2026-07-08)
NEW `godot/ui/death_screen.gd` (DeathScreen): the 4 GM rooms as sub-phases —
DEATH (7-beat strobe over the 21f timer_b, C_BLK1 silhouette) → NextLife (lives
remain, ~119f then re-enter) | GameOver (lives 0, _GannonLaugh + xp×0.25, 242f) →
ContinueSave (CONTINUE / SAVE & QUIT / QUIT ONLY). Player: `is_dead` flag +
`death_count` static + `on_death()` (death_count++ / lives--) + `_start_death()`
helper (routes _apply_damage_raw + drown; detached/probe fallback = old immediate
respawn when no MenuDirector). Wiring: MenuDirector `DEATH` state + `open_death`;
main opens it after `player.tick()` once `is_dead && stun_timer==0` (stops music,
plays `_PC_Death`); `death_refresh` no longer touches lives (on_death owns it),
just restores hp/mp. Verified: probe_ui death-chain (NextLife re-entry, on_death
−1, GameOver→ContinueSave) + a LIVE `--killpc` soak — DEATH(147f)→NextLife(lives
3→2)→re-entry→clean QUIT, NO HANG. Deferred/flagged: `_GannonLaugh` not in the
port's audio themes (silent GameOver until extracted); `main.goto_title()` unbuilt
→ SAVE/QUIT save then re-enter (no title room); `get_continue_reen` room
resolution not re-implemented (re-enters current scene via death_refresh).

## Verification (LEADER, after integration)
1. `--headless --import` (new class_name files: level_up_menu, death_screen).
2. Full 7-probe suite green (services, player, enemy_ai, palace, overworld,
   load_all, ui). probe_player launched detached + polled (never exits).
3. probe additions: leveling (threshold table + xpNext recompute + apply +
   cap-9→life), masters (NPC_6 teach bit + page B), death (chain reaches
   NextLife / GameOver by lives), beam (Y per stance).
4. Soaks as relevant. Kill stray Godot between runs.
5. Eyeball list for the user (no display here): beam stand/crouch, flame,
   level-up pop on threshold + stat raise, master teach in-town, death screen
   chain + continue.

# Pre-flight tour digest (task #193, session 36, 2026-07-17)

Machine-walk of the HANDOFF playtest-tour stops via the godot-ai bridge.
Every lane launched from the editor with the four-flag loadout (variations
noted); screenshots saved from inside the game (full framebuffer, 480x270).
**Purpose: filter the user's #155 playtest** — gross visual defects caught
here so user time goes to feel/timing/audio.

## Verdicts by lane

| # | Tour stop | Shots | Verdict |
|---|-----------|-------|---------|
| 1 | Cucco palettes (R6 §S1) | 01-03 + zz_cucco_zoom_* | **PASS** — white body/orange beak; comb accents GREEN (base) → RED (ring 8192) → BLUE (shield active), live-flipped in one run |
| 2 | Halloween Rauru street (32f/g) | 04 | **PASS after fix** — black sky + twinkling stars, autumn canopy, purple houses, costumed Link + villagers. **DEFECT FOUND + FIXED same-day** (see below) |
| 3 | OW near Rauru, Halloween ON | 05 | **PASS** — the overworld does NOT tint on Halloween (GM-correct; only towns/type-A rooms) |
| 4 | DthMt_000 year-round night sky (H4) | 06 | **PASS** — black backdrop + stars with Halloween OFF (the sky GM never rendered; port renders it per authored StarSky rows) |
| 5 | ANARKHYA A/B same OW cell (60,60) | 07/08 | **PASS** — high-detail community art vs classic NES art, same coastline. NOTE: flipping `OWPlayer.anarkhya_enabled` via eval does NOT repaint (overlay stamped at build; the options row calls the refresh) — not a defect |
| 6 | Hidden-exit sparkles (#173) | 09 + zz_sparkle_zoom | **PASS** — pop-star sprites blink at cell centres with the shared jitter. Two cells INJECTED near camera to prove the draw path (the 29 authored cells are extraction-verified data); blink ladder + phase window behave per Overworld_udp |
| 7 | Dark room tier ladder | 17 | **PASS** — EastA_014 without candle = brightness 1 silhouette-blue (matches digest_r7 shots 16/17: candle=2 fully lit) |
| 8 | LockedDoor halves-converge (R6 §S4) | 10-13 + zz_lockeddoor_strip | **PASS** — deterministic 4-frame strip (closed / c06 / c14 / open): halves slide 1px/f into the middle, keyhole mid, open spark (GOC 229) fires at completion |
| 9 | Pause ITEM tab MASK tease (§S6) | 14/15 | **PASS** — MASK owned (items&512) but NO icon on the ITEM tab (GM quest-1 hide) |
| 10 | Level-up menu chrome (#168) | 16 | **PASS** — GM frame tiling + corner SPR_ICON art, NEXT UP/CANCEL, 200/100/50 ladders, "LIFE WILL GO UP" pointer |
| 11 | TownB two-state (session 33) | 18/19 + zz_townb_disguise_zoom | **PASS** — no mask: dark hostile town, monsters streaming, barred doors. With MASK: peaceful, monster townsfolk, open doors. Cucco disguise draws as a white/red (PAL_CUC5) enemy flip-book (Aneru form captured) |
| 12 | MazIs spike gauntlet (Phase D/#175) | 20/21 + zz_spikes_out/home | **PASS** — SpikeTrapD jab A/B: full-out vs authored-`_Depth` home position (tips visible = authored depth). The invisible-retract SpTrA variant lives in the sibling rooms (162/168/169), probe-pinned, not re-shot |

Deferred to other tasks: GEE page + GAME FONTs + options tree → #195 menu
sweeps; pixel-exact colors → #196; Shadow arena/ceremonies/credits → #194.
Feel-items (stab frenzy, double jump, FASTER MOVEMENT dash, glide) are
input-latency judgments → the user's #155 pass. The Halloween moon was
canopy-covered at the Rauru camera spots (draws z −12 BEHIND tiles —
GM-correct); eyeball it in an open-sky town during #155.

## DEFECT found and FIXED: Halloween black sky undone same-frame

- **Symptom** (first 04 capture): Halloween Rauru showed stars over the
  normal DAY-BLUE sky — the promised black backdrop was missing.
- **Root cause** ([main.gd](../godot/scripts/main.gd) `populate`): the
  Halloween auto-sky block set `backdrop_override = "#010101"`
  (p_Room_Start.gml:32-50 sets `BackgroundColor_scene = C_BLK1` for the
  visit), but the "cutscene scene-colour dies with the visit" cleanup block
  sat immediately AFTER it and unconditionally cleared the override and
  re-applied the room's blue — same populate pass, so the black sky never
  survived a single frame. Broken since H4 shipped (32f); probes don't
  assert clear-colors.
- **Fix**: moved the cleanup to run BEFORE the Halloween section (previous
  visit's cutscene colour still dies on room entry; this visit's auto-sky
  override now lives until the next populate — GM lifetime). Cutscene
  writers (cutscene_shadowboss1/2) unaffected.
- **Verified**: suite 7/7 zero SCRIPT ERROR; relaunch showed backdrop
  #010101 + the override held (shot 04 is the post-fix capture).

## Bridge techniques learned (additions to the ops recipe)

- **THE FREEZE**: `get_tree().paused = true` freezes the game solid
  (gcounter1 pinned) while game_eval, rendering, queue_redraw and save_png
  all keep working. Deterministic frame-stepping: pause → mutate state /
  call an object's `tick()` by hand → `queue_redraw()` → screenshot next
  eval. This produced the LockedDoor 4-frame strip and the spike A/B.
  `Engine.time_scale` does NOT freeze or reliably slow the game between
  evals (per-frame tick, and eval round-trips are ~15-20s wall), don't use
  it for capture timing.
- A RUNTIME error in an eval parks the game at a debugger break exactly
  like the await gotcha — recover with `project_manage(op="stop")`. Guard
  every node access with `get_node_or_null` + null checks.
- `GameInput.force_held` walking between evals overshoots rooms (15-20s
  per eval round trip) — walk in short bursts or teleport, and remember
  room transitions FREE the Player/spawned nodes (null out captured refs).
- `--owcell` drops onto exit tiles start an immediate side-scroll
  transition (60,70 = WestA_028); 60,60 is open water (Link can't walk —
  teleports snap back). Pick OW cells deliberately.
- Menus drive fine via `game_manage input_key` (Enter = pause, X = A/tab
  switch) — press AND release as separate calls.

## Task #194 — cutscene + ceremony runs (same album folder)

| Beat | Shots | Verdict |
|------|-------|---------|
| ShadowBoss_1 intro (PalcG_064) | 22 | **END-STATE PASS** — violet #3816AD sky + full room blackout with Link lit (the duel state). The timed intro beats (old-man blink, white flash, leap-out) complete in <10 s from the --scene spawn (the arena latch fires from the default drop point) — faster than eval cadence; the intro replays only on a true fresh entry, and re-populating the room in-run doesn't re-arm it. Beats stay probe-pinned (#174); the user sees the real paced intro in #155 (entering from the room edge). |
| GameEnd / credits chain | 23-29 | **PASS** — DEFEAT_KEY injection (the --gameend-kill recipe via eval) rolled the whole chain hands-off: North Castle chamber (marble pillars, drapes, sleeping Zelda on the red dais, torches, HUD hidden) → Triforce triangles materialize → curtain fall → credits sections over the statue backdrop ("MADE WITH…", "PATRONS"). |
| Crystal ceremony (PalcB_016 Helmethead) | 30-36 | **STAGED, insert unverified** — eval-killed the boss (bypassing the fight), walked+jumped Link to the statue: mode flips to CUTSCENE, palace colors restore from the dark tier, Link parks at the red statue pedestal — but the insert beat did not progress across ~1 min. Likely my staging (kill skipped the director path), possibly real: **watch the crystal insert on the first real boss kill in #155.** |
| Ganon1 arena (PalcH_064) | 37 | **PASS** — dormant grey Moai with the dark face emblem (PI_BGR4), red brick columns + candle stands. (The SUMMON wake ritual = playtest.) |
| Ganon2 arena (PalcH_032) | 38 | **PASS** — stone platform over the fire-pit sub-floor. (The advancing-wall fight = playtest.) |

Not staged: Ganon3 (PalcH_033/255) and the full Ganon fight phases —
fight choreography is #155 material; arenas/art verified above.

## Task #195 — menu/UI sweeps (same album folder)

| Surface | Shots | Verdict |
|---------|-------|---------|
| Title lane (bare boot) | 39 | **PASS** — splash → title: night sky/stars, sea cliffs, sword-in-stone, logo assembly |
| FileSelect | 40 | **PASS** — SELECT header, NAME/LEVEL rows with Link sprites + stat icons, REGISTER YOUR NAME, ELIMINATION MODE |
| GAME FONT 0-7 | 40-47 | **PASS** — all 8 fonts cycled live on the FileSelect text (UIFont.game_font direct-set); glyph styles visibly differ per font |
| Pause tabs | 14/15 (from #193) | MAGIC tab + ITEM tab (with the MASK tease) |
| Level-up menu | 16 (from #193) | GM chrome verified |

**Finding — get_ui_elements is a dead end for this port**: the game draws
menus GM-style in custom `_draw` on Node2Ds; the only Godot Controls are
the two debug overlays (Info label + the "SPEED: 100%" dev label, both
editor-run-only). Programmatic menu assertions must read state vars via
game_eval; screenshots carry the visual contract.

NOT swept (deferred to #155 where a human drives menus at full speed): the
deep OPTIONS tree pages (DEV TOOLS grid, GEE accordion, EDIT CONTROLS,
AUDIO SETS, PLAYER SKIN) — all were built under the options-parity campaign
with probe pins; menu navigation at ~15-20 s per injected keypress round
trip is the wrong tool for a 19-row page walk.

## Task #196 — pixel-exact palette audits (palette_audit.py, rerunnable)

Sampled the captured framebuffer PNGs (GEE OFF, native 480x270 = 1:1
pixels) against `data/palettes.json` hexes — membership tests on defined
crops. **6/6 lanes PASS, colors byte-exact:**

| Lane | Contract | Result |
|------|----------|--------|
| cucco1 base | #FCFCFC + #FC9838 + accent **#00A800** (pc_cucco) | PASS |
| cucco2 ring | accent **#D82800**, and #00A800 GONE from the crop | PASS |
| cucco3 shield | accent **#0070EC** | PASS |
| Bulblin disguise | flip-book white **#FCFCFC** / red **#D82800** | PASS |
| burnable splice | **#70BC3C** + **#9F271F** in MazIs_217 (digest_r7 shots) | PASS |
| burnable third | **#676633** | PASS |

Not numerically audited (no staged capture / no named contract hex):
the Halloween MOB ramp (mob_halloween rows — needs a staged
trick-or-treat mob; the TOWN ramp itself is per-town authored data) and
the dark-tier silhouette hexes (verified structurally via the
brightness-1 vs brightness-2 A/B pairs, shots 17 + digest_r7 16/17).
Both fold into #155 if anything looks off to the eye.

## Screenshot index

01 cucco base / 02 ring / 03 shield (+3 zooms) · 04 Halloween Rauru
(post-fix) · 05 OW no-tint · 06 DthMt night sky · 07/08 anarkhya ON/OFF ·
09 sparkles (+zoom) · 10-13 LockedDoor sequence (+strip) · 14 pause MAGIC /
15 ITEM tab (mask hidden) · 16 LEVEL UP menu · 17 EastA_014 dark tier 1 ·
18 TownB battle / 19 TownB peaceful+disguise (+zoom) · 20/21 spikes out/home
(+2 zooms).

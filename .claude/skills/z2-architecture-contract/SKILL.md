---
name: z2-architecture-contract
description: Use when designing or extending systems in z2-gm-port — adding an enemy, component, service, Resource, signal, or UI piece; reviewing code for architectural fit; deciding where new state lives; picking a z_index; or questioning why the architecture is shaped this way (why no floats, why no Area2D combat, why the Svc locator, why facade-forward components, why TileWorld owns tiles, how the Player FSM is layered). Covers the invariants that must hold, the load-bearing patterns with rationale, migration state, and the known-weak points. Not a build/run guide and not a debugging playbook.
---

# z2-architecture-contract — the design contract and its known weaknesses

This repo (`Q:\claude_code\z2-gm-port`) is a **behavior-exact** port of ZALiA — a
GameMaker Studio 1.4 (GM) Zelda II fan-game, decompiled into `extracted/` — to a
Godot 4.7 project in `godot/`, currently mid **clean-architecture rewrite**. The
rewrite may change *shape* freely; it may never change *behavior*. This skill is
the contract: what must hold, why the load-bearing patterns exist, and where the
architecture is honestly weak.

**Precedence**: [ARCHITECTURE.md](../../../ARCHITECTURE.md) (root) is the master
plan; [docs/gm/README.md](../../../docs/gm/README.md) holds the canon;
[CLAUDE.md](../../../CLAUDE.md) holds the hard rules. This skill cites them — if
this file ever disagrees with them, they win and this file needs a maintenance
pass (see Provenance).

Jargon, defined once:

| Term | Meaning |
|---|---|
| GM / GML | GameMaker Studio 1.4 / its scripting language (the decompiled source in `extracted/code/`) |
| 4.4 fixed point | speeds as signed bytes: bit 7 = sign, value/16 = px per frame, all arithmetic wrapped `& 255` |
| probe | a headless behavioral test script in `godot/tests/`, run via `godot -s`, asserting exact values |
| GOB / GOC | GM's "big" objects (PC, enemies, NPCs) / "small" pooled objects (projectiles), 32 slots each |
| timer_b | GM's slow clock: 1 unit = 21 frames (PC iframes count in units, not frames) |
| SCS | the sword-vs-world scan: 1–2 probe *points*, not a box (GM_ARCHITECTURE §5) |
| canon | the 5 port-established facts in docs/gm/README.md that override any contradicting note |
| felt change | anything the player can feel; requires an explicit user-playtest gate (see z2-change-control) |

---

## 1. The invariants (violating any of these is a gameplay regression)

### INV-1 — The probe suite is the behavior contract

Six probes in `godot/tests/` (probe_services, probe_player, probe_enemy_ai,
probe_palace, probe_overworld, probe_load_all + the `service_boot.gd` installer)
hold **344 exact-value `check(` call sites as of 2026-07-05** (volatile —
canonical census: z2-validation-and-qa §3's `^\s*check\(` count; ARCHITECTURE
§II.1's "~200" and playbook §3's "~250" are older snapshots of the same growing
suite). **Every rewrite step ships with the whole suite green.** Run command
(CLAUDE.md hard rule; suite runner + wedge handling:
z2-diagnostics-and-tooling):

```
Q:/godot_v4.7/Godot_v4.7-stable_win64_console.exe --headless --path godot -s tests/probe_<name>.gd
```

Corollary (the load-bearing unwritten-now-written rule, playbook §3): **a probe's
expected literal may only change with a GML derivation/citation** — never "the
port now outputs X". The sword-box literals were once computed from the port's
own buggy math and passed for weeks while the anchor was 8px off (full
incident: z2-validation-and-qa §2).

### INV-2 — The 4.4 signed-byte math IS the gameplay

`godot/core/fixed_math.gd` (pure, static, engine-free) + `godot/core/motion_44.gd`
(velocity bytes + sub-pixel accumulators) implement GM's `updateX/updateY/updateY2`:
signed bytes, value/16 px per frame, `& 255` wrap, gravity as a fractional
accumulator with terminal clamp. CLAUDE.md hard rule #1: **never float-ify it;
port GM constants verbatim.** Concretely that means:

- No float velocities, no `delta`-scaled movement, no `lerp`/`move_toward` on
  gameplay positions or speeds. Fixed 60 Hz ticks; integers end to end.
- GM constants (e.g. `HSPD_MAX1 = 24`, `VSPD_JUMP1 = 252`, `GRAVITY1 = 48` in
  player.gd) are copied as the GM bytes, not converted to "nicer" units.
- Floats are fine in *presentation only* (modulate colors, tween-free VFX timing).

### INV-3 — Combat resolves IN-TICK, inside each enemy's update

Today: `GameObj.combat_tail(player, sword_ok)` (game_obj.gd:462) — sword
resolution then body-touch — is called from *inside* each enemy family's tick
(6 adopters: enemy_ambush/bago/bot/caster/float/ground; walker/jumper/emplace
keep variant tails for shield-clank order, Stalfos upstab whiff, the Geldarm
column). This is deliberate (ARCHITECTURE §III.6 step 4): **GM and the probes
resolve combat inside each enemy's update, and reordering breaks probe
exactness.** Therefore:

- **No post-tick resolver pass** that batches hits after all enemies moved.
- **No physics-engine Area2D/overlap combat** — Godot Area2D ordering is
  frame-nondeterministic (ARCHITECTURE §III.3 determinism note).
- The *future* CombatResolver (§III.3) must still be a synchronous per-frame
  pass preserving per-enemy order — moving there is a probed migration step,
  not a casual refactor.
- **Signals carry outcomes, they don't schedule gameplay.** No `await`, no
  timers, no deferred calls in the resolution path.

### INV-4 — GM semantics that look like debt but ARE the gameplay (§II.3)

These survive every rewrite step, encapsulated but never "cleaned up":

- Frame-counter cadences (`counter & 127` and friends) and seeded-random attack rolls.
- `timer_b` 21-frame units — PC iframes are 4 *units* ≈ 84 frames (the port once
  decremented per frame → chain-stun-lock bug).
- Hitbox tables (BodyHB rows), CS sensor point offsets, react masks
  (react_sword/react_proj), spawn permissions + respawn classes (0 once-ever /
  1,4 free / 2 stays-dead / 3 fresh-per-entry).
- GM draw anchoring/mirroring (`draw_gm`: centre anchor + sprite origin + flip
  about the anchor) and the palette LUT / shader-swap model.
- Preserved NES quirks — e.g. the SwordHB +2 xoff screen-band exploit ships
  ACTIVE on purpose. Quirks that look like bugs are commented, not fixed.

### INV-5 — The 5-item canon (cite it, never fork it)

Lives in [docs/gm/README.md](../../../docs/gm/README.md) § "Canon" and overrides
any contradicting note: (1) speeds = signed-byte 4.4, `& 255`; (2) data-spawn
(x,y) = instance **TOP-LEFT**; (3) PC sword boxes anchor at the **PC centre**,
sword-vs-world = the SCS point scan; (4) `timer_b` = 21-frame units; (5) bosses
have **no gravity**. If a source read genuinely contradicts canon, the finding
gets a SUPERSEDED note — never a silent overwrite (that protocol and all change
gates belong to **z2-change-control**).

---

## 2. Load-bearing patterns, with the WHY

### 2.1 Component facade-forward (Motion44 / CSSensors / Health)

The three extracted components are **RefCounted classes in `godot/core/`**, not
child Nodes:

| Component | Owns | Does NOT own |
|---|---|---|
| `core/motion_44.gd` | hspd/vspd bytes, sub-pixel accumulators, vspd_grav; `step_x/step_y/step_y_whole` | position (owner moves the body — "velocity only") |
| `core/cs_sensors.gd` | dg_CS_OFF point offsets (cs_top/btm/rgt/lft), one-way flag, the `cs` bitmask, the GO_update_cs_1 scan | the world query (`collide_solid_grid` stays on GameObj) and clip correction |
| `core/health.gd` | max_hp/cur_hp/xp_award + hurt_cd/hit_flash/stun_timer + the modulate strobe | damage RESOLUTION (hurt/damage_from_sword/die_start/react masks stay in GameObj — the future CombatResolver's concern) |

**The pattern**: `GameObj` (godot/scripts/game_obj.gd) owns one instance of each
and exposes **property forwarders** — `var hspd: int: get: return motion.hspd
set(v): motion.hspd = v` and likewise for cs_top/…/cs, cur_hp/…/stun_timer — so
**every legacy call site (player, enemies, projectiles, probes) stays
source-identical** while the state migrates. Components take the host as a
**duck-typed** parameter (they read `host.xl/.yt/.vspd`, call
`host.collide_solid_grid`), so **`core/` has zero `scripts/` dependency** and
stays probe-testable in isolation.

WHY: behavior-neutral extraction. Each component landed as its own migration
step (6a/6b/6c) with probe_services checks added, suite green throughout. When
you add state, put it in the right component and forward it — do not grow
parallel fields on GameObj or duplicate velocity/sensor/vitals state anywhere.

### 2.2 The Svc static locator — a TRANSITIONAL seam, not the destination

`godot/services/svc.gd` is a `class_name` with six typed statics
(`Svc.events/pad/audio/save/game/data`). WHY it exists (empirically discovered,
ARCHITECTURE §III.6 step 1):

- Under `godot -s` (the probe harness) **project autoloads are neither instanced
  nor compilable** — a bare `Audio.play()` is a *parse error* there.
- So every service **self-registers in `_init`** (`func _init(): Svc.events =
  self` — see events.gd/game.gd). It must be `_init`, not `_enter_tree`: nodes
  added during a SceneTree's `_init` are not yet in-tree. (svc.gd's header
  comment still says "_enter_tree" — stale; trust the code and §III.6.1(b).)
- The game boots services via `[autoload]` in project.godot (**Events, Pad,
  Audio, Save, Game, Data** — services/*.gd); probes boot them via
  `ServiceBoot.install(get_root())` (tests/service_boot.gd, whose SERVICES list
  must stay in lockstep with project.godot).

Services are currently step-1 **facades over the legacy statics** (e.g.
GameService getters/setters land on `Player.hp`, `GameObj.dungeon_scene`) so
behavior is unchanged; state migrates into the nodes later. **Direction**:
components receive injected context in later steps and Svc shrinks to the boot
layer. So: new cross-cutting access goes through `Svc.*`; don't reference
autoload identifiers in any code a probe compiles; and don't entrench new
`class_name` statics — that's the spaghetti being removed (§II.2).

### 2.3 EnemyDef Resources — the TYPE is shared, application stays family-local

`godot/resources/enemy_def.gd` is the one typed per-enemy config (id, kind,
body_size, hp/xp, palette, sprites, walk_speed, projectile, sword_immune,
counter_init, bounce_speed) with a `from_json(entry)` bridge from the flat
enemies.json schema. **Every enemy family constructs through EnemyDef** (steps
5a–5d), but deliberately: each family keeps its own `_def_for` registry (named
rosters, version-resolved values) and its own `_apply_def` (sensor rows,
composite draw layers, brain flags). WHY no god-builder: a shared applier would
couple families whose extras differ; **the components are the real shared
mechanism**, and they will consume the same def (§III.6.5c). Adding an enemy =
a def (+ maybe a brain state class) — never a new archetype subclass.

### 2.4 TileWorld owns ALL tile state and mutation — and aliasing is BY DESIGN

`godot/world/tile_world.gd` (one per scene, attached by scene_loader; main.gd
holds `var world: TileWorld` and delegates) owns the solid/break/liquid/spike
`PackedInt32Array` grids and **every mutation**: the sword SCS strike scan,
run-parity 2×2 block alignment (`align_block`), the smash (art erase + poof +
`Events.block_broken` + sound), and stand-on crumble timers. Being per-scene by
construction fixed a real bug (main's old crumble dict leaked cell keys across
scene swaps).

**Foundation fact, pinned by probe_services** ("packed arrays share by
reference", ~line 167): Godot 4 packed arrays have **no copy-on-write** —
assignment shares the buffer. Every actor's `solid`/`break_tiles`/… fields
**alias TileWorld's buffers on purpose**, so a smash is instantly visible to all
readers. Therefore: never `.duplicate()` a grid to "be safe", never mutate tiles
anywhere but TileWorld, and never assume 3.x COW semantics.

### 2.5 Events — the enumerated signal bus (outcomes, not scheduling)

`godot/services/events.gd` declares the full §III.3 set (verify with
`grep '^signal' godot/services/events.gd`):

| Signal | Replaces (per ARCHITECTURE §III.3) |
|---|---|
| `combatant_died(spawn_idx, respawn_class)` | group-emptied polling, die_start parent calls |
| `room_entered(area, scene)` / `room_exited(scene)` | `_area_tick` call sites, populate side-effects |
| `player_landed()` / `player_jumped()` / `player_stabbed(stance)` | scattered inline audio/FX calls |
| `sword_clanked(at)` | duplicated clank blocks |
| `boss_defeated(boss_id)` | `_had_boss` frame diffing |
| `block_broken(cell)` | inline poof/sound in main |

Honest state (2026-07-05): only **`block_broken` is emitted by gameplay code**
so far (tile_world.gd:128); probe_services also emits `boss_defeated` in a bus
round-trip test — a test emission the re-verify grep will surface, not
gameplay. The rest are the declared target and light up as their systems
migrate. Rules: extend the *enumerated* set deliberately (no ad-hoc
per-node signal sprawl for cross-system events), and per INV-3 listeners react
to outcomes — they never drive resolution order.

### 2.6 The z-index ladder (code-verified 2026-07-05)

There is not yet a RenderLayers constant table (that's a §II.2 target); the
numbers below ARE the current contract. New drawables slot into this ladder:

| z | What | Set in |
|---|---|---|
| −10 | cloud layer (over backdrop, behind tiles) | cloud_layer.gd |
| layer index (small: ~0..7) | BG tile layers | scene_loader.gd:162 |
| 5 | OW ground layer (above _BG/main1, below sprites) | scene_loader.gd:82 |
| 18 | elevator platform | elevator.gd |
| 20 | torches | main.gd |
| 45 | block-break poof | tile_world.gd |
| 46 | sword beam | main.gd |
| 47 | projectiles (all emitters) | main/spawner/enemy_walker/boss_* |
| 48 | enemies (GM GOB depth −26: above every BG tile layer) | main.gd |
| 49 | bots / Rebonack's dismounted knuckle / ShadowLonk clones | main.gd, boss_rebonack.gd, boss_thunderbird.gd |
| 50 | player (side-scroll and overworld) | main.gd |
| 60 + layer index | FG tile layers | scene_loader.gd:162 |
| 100 | debug hitbox overlay | main.gd |

Re-verify: `grep -rn "z_index" godot/scripts/*.gd godot/world/*.gd`.

### 2.7 The Player FSM — modes over the GM `state` axis; `behavior` stays a pose

GM's player has **two axes** (docs/gm/PLAYER_AI.md §1.1): `state` = *world mode*
(SPAWN 0 / NORMAL 1 / RESCUE 16 / DROWN 224 / DEAD 255) and `behavior` = *pose*
within NORMAL (IDLE/WALK/CROUCH/STAB…/DAMAGE). The port's FSM (player.gd,
migration 6-FSM-1..4) maps **modes onto the `state` axis + the early-exit timer
gates** — the PC_update_1 dispatch ladder (PLAYER_AI §1.2/§1.4):

- `_select_state()` re-evaluates the ladder **every frame** (GM re-dispatches
  every frame; `enter()` fires only on change). Live rung order: DROWN → RESCUE
  → hold-item → fairy → stun → entry-walk → normal. **Stun beats entry-walk;
  hold-item beats both.** Preserving the order keeps future rungs a pure insert.
- Modes are **inner classes on player.gd** (`PStateNormal/Stun/Fairy/EntryWalk/
  Drown/HoldItem/Rescue` extending `PlayerState`); each mode only *composes* its
  per-frame chain from the **PC_update_* sub-scripts, which stay methods on
  Player** (PLAYER_AI §1.4 checklist item 2). Do not move the sub-scripts into
  states, and do not hoist the per-branch `PC_update_1d/1e` tail — the tile-
  hazard pass and frame tail are per-state invariants.
- `behavior` remains a plain enum **field** driven by those sub-scripts — it is
  a pose selector for `udp`/draw, not an FSM.
- Deferred rungs are *documented in `_select_state`* at their ladder positions:
  **SPAWN** (entry placement lives in main.gd travel logic → folds in at the
  SceneDirector step), **full-lock** (`pc_lock == 0xFFFFFF` is driven by boss
  ArenaGate/Barrier objects the port lacks → the Boss-chain step), **cucco**
  (out of scope by user decision).

---

## 3. Migration state and direction (snapshot 2026-07-05)

**The log of record is ARCHITECTURE.md §III.6 — read it before planning; do not
trust secondhand summaries** (they lag; this one will too). Snapshot:

- **DONE** (as of 2026-07-05, per §III.6): step 1 Services (+Svc/ServiceBoot),
  step 2 core kernel (FixedMath), step 3 TileWorld, step 4 combat_tail dedup,
  steps 5a–5d (EnemyDef, all families), 6a–6c (Motion44/CSSensors/Health),
  player-FSM slices 6-FSM-1..4 (skeleton, EntryWalk, DROWN sink,
  HoldItem+Rescue), **and SceneDirector's mode-FSM core 6-SD-1/6-SD-2**
  (explicit `Mode` enum {BOOT, SIDE_SCROLL, OVERWORLD}, `match mode`
  dispatcher, `_set_mode` choke point — done by the user ahead of the Boss
  chain, still inside main.gd; full class extraction to
  `world/scene_director.gd` explicitly deferred). Step 6's player-FSM work is
  complete; SPAWN and full-lock rungs are deliberately deferred (see 2.7).
- **REMAINING**: the **Boss chain** (BossDirector FSM + the boss-anchor audit
  + draw-model sweep — not started), **SceneDirector completion** (class
  extraction, the Boot/Title/FileSelect/GameOver lanes; main.gd dissolves
  last), then **step 7 UI/menus** — the user-chosen flagship campaign (menus
  barely exist; see z2-ui-menus-campaign).
- Method: strangler fig; every step behavior-neutral unless declared a *felt*
  slice with a user-playtest gate; probes green at every step; frame_clock /
  gm_random from §III.1 stay deferred until they gain a consumer.
- **DEFERRED.md is the only backlog.** Skills, plans, and code comments don't
  grow their own TODO lists (repo has zero inline TODOs in godot/**.gd).

---

## 4. Known-weak points — stated plainly

Each is real, known, and tracked. Do not silently "fix" one in passing; schedule
it where it's tracked (and see GM_ARCHITECTURE §11 for the full intentional-
deviation list).

| # | Weak point | Plain statement | Tracked in |
|---|---|---|---|
| 1 | Boss spawn anchors frozen/hand-tuned | Data spawns are top-left (canon #2) and correct for enemies/items/NPCs — but bosses re-run `set_xy` against arena geometry after a deferred sprite swap (`Boss_init_2b`), so each boss's net anchor needs its own GML read. Horsehead is FROZEN at the user-verified net (−8, −24); Thunderbird (−40 y) and boss3 (−16 y) are hand offsets awaiting derivation. (Volatile — these numbers are re-derived when the audit lands; incident chronicle: z2-failure-archaeology E1.) | DEFERRED.md "Boss spawn-anchor audit" |
| 2 | Node2D bosses off-framework | Barba, Thunderbird, Ganon are plain Node2D with their own hurt()/free paths — outside the GameObj boss-death framework; the sword beam can't clank off them via react_proj. | DEFERRED.md Combat |
| 3 | Boss draw-model drift | Only Horsehead is GM-exact (layers/origins via draw_gm, hh from base sprite, no gravity). The other eight bosses still use old hand-tuned top-left draws + gravity and likely share sunk-feet/anchor drift. | DEFERRED.md Combat; GM_ARCHITECTURE §7–8 |
| 4 | Per-instance anim counters | GM animates all enemies off the global `g.counter1`; the port uses per-instance counters, so same-type enemies don't animate in lockstep. Cosmetic. (Per-instance counters are also required under manual-tick probes — `Engine.get_physics_frames()` freezes there.) | DEFERRED.md Enemies; GM_ARCHITECTURE §11 |
| 5 | pc_lock is full-freeze | Dialogue locks all movement; GM's `pc_lock` is per-axis. | DEFERRED.md Towns/NPCs |
| 6 | Keys are global | GM keys are per-palace; the port counts one global pool. | DEFERRED.md Palace objects |
| 7 | Deliberate combat deviations | react_sword masks for TektA/WizaA/MagnA intentionally NOT applied (they'd be unkillable until FIRE/THUNDER exist); `f.items & 2` hammer break-gate not enforced. Deviations documented with restore conditions — do not "fix" without them. | GM_ARCHITECTURE §11; DEFERRED.md Combat |
| 8 | main.gd is a god object mid-dissolution | 1,829 raw lines (measured 2026-07-05 with `wc -l`, i.e. counting blank lines; it churns nightly — measure, don't quote): scene mgmt + travel + spawning + break-tile remnants + input routing + HUD + debug. It shrinks step by step and dissolves last, at the SceneDirector step. Don't add new responsibilities to it. | ARCHITECTURE §II.2, §III.6 |
| 9 | UI/menus barely exist | HUD only; PauseMenu/FileSelect/OptionsMenu are research-complete (ARCHITECTURE §I.11, PRESENTATION_UI §3) but unbuilt — step 7. | ARCHITECTURE §III.6.7 |

---

## 5. Before you add code — the contract checklist

Run every box. A "yes" on 1–8 means stop and redesign (or route through
z2-change-control's gates).

1. **Does it float the bytes?** Any float velocity/position math, delta scaling,
   or "nicer units" for GM constants → violates INV-2.
2. **Does it reorder or defer combat?** Post-tick resolution, Area2D overlap,
   signal/await-driven damage → violates INV-3.
3. **Does a signal schedule gameplay?** Signals report outcomes; resolution is
   synchronous, in-tick.
4. **Does it bypass Svc or reference autoload identifiers?** Bare `Audio.` /
   `Game.` won't compile under `godot -s`; use `Svc.*`. New `class_name` statics
   entrench the debt being removed.
5. **Does it duplicate component state?** Velocity → Motion44; sensor points /
   `cs` → CSSensors; vitals/timers → Health — via the GameObj forwarders.
6. **Does it mutate tiles outside TileWorld, or copy a grid?** All mutation in
   TileWorld; grids alias by design (no COW).
7. **Does it contradict canon or a doc of record?** Check docs/gm/README canon +
   ARCHITECTURE §II.3. A genuine contradiction needs a SUPERSEDED note, never a
   silent overwrite.
8. **Does it change a probe literal without a GML derivation?** Cite the
   `extracted/code/` script and lines, or don't change it.
9. **Is it in scope?** Randomizer (`Rando_*`) and quest 2 / cucco / TownB
   second-quest content are OUT by user decision (2026-07-04); seams stay.
10. **New enemy?** EnemyDef (+ family-local `_apply_def`, maybe a brain) — not a
    subclass. **New drawable?** Slot into the z ladder (§2.6). **New animation?**
    GM counter cadence, per-instance counter.
11. **New `class_name` file?** Run `--headless --import` before headless runs
    see it; then run all six probes; kill wedged Godot processes after.
12. **Player behavior change?** Respect the ladder (§2.7); anything the player
    can *feel* is a felt slice → user-playtest gate (z2-change-control).
13. **Leftover work?** It goes in DEFERRED.md — the only backlog. No inline TODOs.

---

## 6. When NOT to use this skill

| Need | Use instead |
|---|---|
| Change classification, gates, SUPERSEDED protocol, batch lifecycle | **z2-change-control** |
| A bug to triage / symptom→experiment tables | **z2-debugging-playbook** |
| Past incidents: root causes + evidence (anchor saga, extractor drops…) | **z2-failure-archaeology** |
| GM 1.4 runtime semantics, GML reading traps, `extracted/` navigation | **z2-gml-reference** |
| Debug keys, CLI flags, autoload/data inventories, mod_* flags | **z2-config-and-flags** |
| Recreating the environment, binaries, import discipline, process hygiene | **z2-build-and-env** |
| Running the game/viewer, soaks, export, data re-extraction | **z2-run-and-operate** |
| Executing/interpreting probes and measurement tooling | **z2-diagnostics-and-tooling** |
| Evidence bar, probe inventory, add-a-probe checklist, QA protocol | **z2-validation-and-qa** |
| Docs-of-record map, citation style, templates | **z2-docs-and-writing** |
| The UI/menus (step 7) campaign itself | **z2-ui-menus-campaign** |
| First-principles proof recipes (anchor round-trips, 4.4 derivations) | **z2-analysis-toolkit** |
| Hypothesis→acceptance research lifecycle | **z2-research-methodology** |
| Beyond-SOTA problem framing (exemplar completion, new content, determinism) | **z2-research-frontier** |

Use *this* skill for: "where does this state live?", "why can't I use Area2D?",
"is this refactor allowed?", "what's deliberately weak here?", design review of
a proposed system, and orienting before any Part III migration work.

---

## 7. Provenance and maintenance

Authored 2026-07-05 from: ARCHITECTURE.md (Parts II–III, §III.3/§III.6),
GM_ARCHITECTURE.md §11, GM_PORTING_PLAYBOOK.md §2–3, docs/gm/README.md (canon),
docs/gm/PLAYER_AI.md §1, DEFERRED.md, and the code itself (core/fixed_math.gd,
core/motion_44.gd, core/cs_sensors.gd, core/health.gd, services/svc.gd + *.gd,
resources/enemy_def.gd, world/tile_world.gd, tests/service_boot.gd,
scripts/game_obj.gd, scripts/player.gd, scripts/main.gd). All claims
code-verified on that date. Volatile facts and their one-line re-checks (bash,
repo root):

| Fact (as of 2026-07-05) | Re-verify with |
|---|---|
| main.gd = 1,829 raw lines; player.gd 982; game_obj.gd 549 (method: raw `wc -l`, counts blank lines — `Measure-Object -Line` reads ~150 lower on main.gd) | `wc -l godot/scripts/main.gd godot/scripts/player.gd godot/scripts/game_obj.gd` |
| Autoloads = Events, Pad, Audio, Save, Game, Data | `grep -A7 "\[autoload\]" godot/project.godot` |
| Migration step status (what's DONE / next) | read ARCHITECTURE.md §III.6; quick scan: `grep -n "DONE 20" ARCHITECTURE.md` |
| Probe files (6 + service_boot) | `ls godot/tests/` |
| Svc registration happens in `_init` | `grep -n "Svc\." godot/services/*.gd` |
| Events signal set; only block_broken emitted by gameplay (probe_services emits boss_defeated in a test) | `grep -n "^signal" godot/services/events.gd` ; `grep -rn "Svc.events\." godot --include=*.gd \| grep emit` |
| z ladder values | `grep -rn "z_index" godot/scripts/*.gd godot/world/*.gd` |
| combat_tail adopters (6) vs variant-tail families | `grep -rln "combat_tail(" godot/scripts/*.gd` |
| FSM rungs live/deferred | read `_select_state` + its comment in godot/scripts/player.gd |
| Weak points still open | `grep -n "spawn-anchor\|per-axis\|currently global\|counter1" DEFERRED.md` |

Known doc-drift at authoring time (do not propagate): ARCHITECTURE §II.2's
"main.gd (1,896 lines)" and §II "42 scripts, ~9,600 lines" are snapshots from
doc-writing time — measure before quoting; svc.gd's header says services
register on `_enter_tree` but the code (and §III.6.1b) uses `_init`.

If any invariant here conflicts with ARCHITECTURE.md / docs/gm/README.md /
CLAUDE.md, those win — update this skill, and note the change here with a date.

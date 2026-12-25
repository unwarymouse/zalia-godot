# Spawner Emitters — Plan (researched 2026-07-03, no code yet)

193 `Sp**` spawns are still magenta markers. Porting them is more involved than
"wire a timer" because a spawner has TWO halves: the **emit mechanism** AND the
**thing it emits** — and most emitted objects aren't ported yet either.

## 1. Taxonomy — four families (not one)

| Family | Objects (count) | Emits | Mechanism |
|---|---|---|---|
| **Enemy spawners** | SpGrA/Grunt, SpBaA/Bago, SpMoA/Moby, SpWoA/Wosu, SpMaA/Mau (~24) | a walking enemy at a view edge | `enemy_spawn_2(objid)`, capped by live-child count (≤6), every ~128f |
| **Projectile spawners** | SpDrA/Drop(51), SpRoA/Rock(9), SpBuA/Bullet(20), SpPoA/PoisonBubble(7) | a falling/flying hazard (GOC) | `GOC1_create`, capped by `avail_uidx_goc(32)` slots, every `TIMING` (pow2) frames, luck-modulated |
| **Traps** | SpTrA(15), SpTrB(7) | nothing — self is a spike ball | SpikeTrap: lunges out at the player and returns (Thwomp-like) |
| **Friendly** | SpNPA(18) | a town NPC | SpawnerFriendly (low priority — reuse NPC) |

So SpTr* aren't even "spawners" — they're the trap itself. SpNP* is cosmetic-ish.

## 2. Core emit mechanics (from Spawner_Drop/Grunt_update)

- **Activation**: `active = qual_spawn_3a(spawn_xl, ww, spawn_yt, hh)` — only emit while
  the spawner cell is on/near screen. Port: `active` when within camera bounds + margin.
- **Cadence**: projectile spawners use `counter & (TIMING-1)` (TIMING = power of 2);
  enemy spawners use `g.counter1 & 127` (every 128 frames). Port: per-spawner frame gate.
- **Concurrent cap** (the crux):
  - projectile: `avail_uidx_goc(32)` — a global pool of 32 GOC (child) slots shared
    by ALL spawners + player projectiles. Prevents bullet-hell.
  - enemy: count live children of the spawned type, `if _count >= 6: exit`.
  Port decision: replace the shared 32-slot GOC pool with a **per-spawner child cap**
  (e.g. ≤3 projectiles / ≤6 enemies alive from THIS spawner) — simpler, same feel.
  Track children via a group tag `"spawned_by_<id>"` or an owned array pruned each tick.
- **Placement**: enemy spawners drop the enemy at a view edge (`viewYT()+168`, or the
  side the player faces) so it walks in; projectile spawners emit at `xl+4, yt+DROP_YOFF`.
- **luck**: `_CHANCE = (8 >> luck) - 1` skews spawn probability/timing. Port: ignore
  (assume luck 0) or a fixed probability — negligible feel impact for v1.
- `is_from_spawner = 1` on every emitted thing → makes it exempt from kill-count drops
  (already have `drop_class`; spawner children get drop_class 0). Important so farming
  a spawner doesn't rain jars.

## 3. Emitted-object coverage — the hidden cost

NONE of the emitted objects are ported. Reuse mapping:

| Emitted | obj id | Port via |
|---|---|---|
| MoblB (Grunt) | 69 | EnemyWalker "MoblA" preset (Moblin walker) — close enough |
| Rock1 | 243 | Projectile (friendly=false), arc/gravity, breaks on ground |
| Bullet1 | 233 | Projectile, straight horizontal |
| RisingBubble | 242 | NEW: floats upward, damages on contact (Moa-like, no gravity) |
| Drop/Flame1 | 238/235 | NEW: falls from ceiling, damages (a hazard drop) |
| Mace1 | 240 | Projectile (already used by Moblin) |

So enemy spawners are cheap (reuse EnemyWalker). Projectile spawners need Projectile
reused as an ENEMY-owned hazard (it already damages the player) + 2 new tiny hazard
types (RisingBubble, Drop). All emitted things go in the "enemies" group so combat +
death pipeline already handle them.

## 4. Simplification decisions (v1)

1. Drop the global 32-slot GOC pool → per-spawner child cap (3 proj / 6 enemy).
2. Ignore `luck` (fixed cadence + 100% emit when the gate opens and cap allows).
3. Activation = camera-bounds check (reuse the existing view rect), not `qual_spawn_3a`.
4. SpTr* (traps) = a small dedicated SpikeTrap class (lunge+return), NOT a spawner.
5. SpNP* (friendly) = spawn one NPC once, or skip for v1.
6. Emitted enemies get `drop_class=0` (spawner children don't drop — is_from_spawner).

## 5. Phased implementation

1. **Spawner base + enemy spawners** (SpGrA/Bago/Moby/Wosu/Mau): a `Spawner` node
   with activation + cadence + per-type child cap; emits an EnemyWalker preset at the
   near view edge. Removes ~24 markers, reuses ported walkers. (Biggest reuse / least
   new code — do first.)
2. **Projectile spawners** (SpDrA/Rock/Bullet): reuse Projectile as an enemy hazard
   emitted downward/horizontally on a timer with a 3-child cap. Removes ~80 markers.
3. **New hazards** (RisingBubble, Drop): two ~40-line classes for SpPoA / SpDrA-drop.
4. **Traps** (SpTrA/B): SpikeTrap lunge-and-return (separate from spawners).
5. **Friendly** (SpNPA): reuse NPC, spawn once. (Optional.)

Per-phase: wire the Sp** obj names in `_populate_spawns`, verify in a spawner-heavy
scene (Death Mountain has many), confirm the concurrent cap holds (no runaway spawns).

## 6. Verification
- Headless: spawn a scene with a known spawner, tick N frames, assert child count
  stays ≤ cap and > 0 (it actually emits).
- Visual: DthMt / palace scene screenshot showing emitted enemies instead of markers.
- Regression: probe_load_all + probe_player stay green; ensure spawner children join
  the death pipeline (kill one, it explodes, no drop since is_from_spawner).

## 7. Effort estimate
Phase 1 (enemy spawners): ~1 session, mostly reuse. Phases 2-3: ~1 session (Projectile
reuse + 2 hazards). Phase 4 (traps): ~half session. Total ~2-3 sessions for full
coverage; Phase 1 alone clears the most-common markers and is low-risk.

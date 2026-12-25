# Node2D bosses on the react_proj beam framework + death-sound exactness

Session 30 tail, user-set: "Boss tail: Node2D bosses (Barba, Thunderbird) still
off the GameObj death framework, so beams can't clank off them; BOSS_CHAIN
death-exactness polish." Leader-coded (no agents). Closes DEFERRED line 120.

STATUS legend: `[ ]` not started · `[~]` coded, unverified · `[x]` verified
(suite 7/7 + soaks green).

## What's already done (verify-then-act)
The death CEREMONY for the Node2D bosses is ALREADY wired (BM1, task #104):
`director.start_death()` on the kill → `director.death_tick()` each frame drives
the GM-exact 127f dying strobe → music-stop + room chain-kill → 255f explosion
shower (`_Boss_Explode` at cue 104) → `boss.dead` opens the arena gate
(boss_director.gd:354-407). So "death framework" is NOT missing wholesale — the
concrete residual is the parenthetical: **the PC sword beam can't clank off
them via react_proj**, because they're `Node2D` and `PlayerBeam.tick()` skips
any node that `is not GameObj` (player_beam.gd:94).

## GM ground truth (pinned)
- **combat.json** (= GObjData data_go_prop2): `Barba01.react_proj = 65280 = 0xFF00`,
  `Thunderbird01.react_proj = 0xFF00`. The `>>8` byte (`0xFF`) is the CLANK byte;
  the low byte is 0 (the beam never *damages* these bosses — only the sword head-
  hit does).
- **GOB_body_collide_pc_proj.gml:37-42**: `(react_proj >> 8) & _BITS` →
  `_p.hspd = 0; _p.disintegrate_counter = 242; _p.state = state_EXPLODE;` — the
  beam stops + disintegrates. This branch is **SILENT** (0 `aud_play` in the
  whole script; the `_HitShield` clank belongs to the separate shield path,
  GOB_shield_collision_1a). The port's existing GameObj beam-clank plays
  `_StrikeSolid` (player_beam.gd:128) — a pre-existing port-wide divergence.
- **damage_gob.gml:12-14**: the killing blow (`hp <= 0`) plays `_EnemyDeath`
  (plus the always-`_StrikeEnemy` at :33). The port's two Node2D bosses play
  `_PC_Death` (the *player* death sound) on the kill — a copy-paste bug.

## Scope decisions
- **Beam clank IN** — the verified gap. Route the two bosses through the SAME
  react_proj path the beam already uses for the ~55 GameObj clank enemies
  (`react_proj>>8 → _spend() + _StrikeSolid`), so the beam clanks consistently
  off every clank target. (This is literally "put them ON the framework".)
- **Death sound IN** — `_PC_Death → _EnemyDeath` (both bosses); matches
  damage_gob + the port GameObj death path (game_obj.gd:529).
- **FIRE clank OUT (defer)** — `player_flame` has NO `react_proj>>8` clank
  handling for ANY enemy (all ~55 clank foes pass through it today). Adding it
  for just these two bosses would make them inconsistent with the whole roster.
  Roster-wide item → DEFERRED.
- **GM-silent body-clank OUT (defer)** — the port plays `_StrikeSolid` on every
  beam-body-clank (roster-wide); GM is silent. Matching the port convention here
  keeps the two bosses consistent with the 55 enemies. A future uniform pass can
  silence all beam-body-clanks together → DEFERRED note.

## The change
1. **boss_barba.gd** / **boss_thunderbird.gd**: add `var react_proj := 0xFF00`
   (cited) and `func beam_rects() -> Array[Rect2]` — the beam-hittable region(s).
   Barba: `[head_rect(), neck body]` only when `rise > 0` (submerged = no target),
   else `[]`. Thunderbird: `[Rect2(pos.x, pos.y, W, H)]`.
2. **player_beam.gd**: after the enemies scan, if not `_spent`, scan the `boss`
   group for **non-GameObj** nodes exposing `beam_rects()`; on overlap apply the
   react_proj mask (`>>8` clank → `_spend()` + `_StrikeSolid`). GameObj bosses
   (Ganon1/2/3 etc.) stay excluded — they keep their own scripted beam handling.
3. **boss_barba.gd:233 / boss_thunderbird.gd:257**: `_PC_Death` → `_EnemyDeath`.

## Probe pins (probe_enemy_ai, b3_ block)
- Barba/Thunderbird `react_proj == 65280`.
- `beam_rects()` empty when Barba submerged, non-empty when risen; Thunderbird
  non-empty.
- A `PlayerBeam` overlapping the boss rect → `_spent` (clank), boss `cur_hp`
  unchanged (beam deals no damage).

## STATUS
- [x] 1. react_proj + beam_rects on both bosses
- [x] 2. player_beam boss-clank scan (scans the `boss` group, non-GameObj only)
- [x] 3. death sound _PC_Death → _EnemyDeath (both bosses)
- [x] 4. probe pins (probe_enemy_ai rp_ ×5: react_proj value, beam_rects gating,
      live beam clanks off risen Barba with no HP loss)
- [x] V. imports clean; suite 7/7 (0 SCRIPT ERROR); PalcF_033 (Barba) +
      PalcG_021 (Thunderbird) play-soaks clean.

## Deferred sub-items (logged in DEFERRED)
- **FIRE-clank is roster-wide**: `player_flame` has no `react_proj>>8` clank
  handling for ANY of the ~55 clank enemies (all pass through today). A future
  pass adds it uniformly; adding it for just these 2 bosses would diverge.
- **Beam body-clank is SILENT in GM** (GOB_body_collide_pc_proj = 0 aud_play);
  the port plays `_StrikeSolid` roster-wide. Kept for consistency with the 55
  GameObj clank enemies; a future uniform pass can silence all beam-body-clanks.

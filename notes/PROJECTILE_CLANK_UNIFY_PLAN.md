# Unify PC-projectile clanks to GM (FIRE react_proj>>8 + silent beam clank)

Session 30 tail, user-set: "work on: FIRE-spell react_proj>>8 clank; Beam
body-clank is silent in GM." Closes DEFERRED lines 121 + 122. Leader-coded.

STATUS: `[ ]` not started · `[~]` coded, unverified · `[x]` verified.

## GM ground truth — GOB_body_collide_pc_proj.gml (one branch, both projectiles)
```
_BITS = _p.type_bits & (BIT_BEM1 | BIT_FIR1)   # beam -> 1, fire -> 2
if (react_proj & _BITS)        { damage_gob; cs|=64; _can_push_back = ... }   # pierce
if ((react_proj >> 8) & _BITS) { _p.hspd=0; disintegrate_counter=242;         # CLANK
                                 _p.state=EXPLODE; _can_push_back = 1; }
if (_can_push_back) set_go_hspd_pushbback(id, (12 * _p.facing_dir) & 255)
```
So the `>>8` clank branch: **stops + disintegrates the projectile**, is **SILENT**
(0 `aud_play` in the whole script — the `_HitShield` clank lives only in the
separate `GOB_shield_collision_1a`), and **shoves the enemy 12·facing**. This is
the SAME code for the beam (bit 1) and the fire (bit 2); only `_BITS` differs.

## Port state (the two gaps)
- **Beam** (`player_beam.gd`): the `react_proj>>8 & 1` body-clank plays
  `_StrikeSolid` (a divergence — GM is silent) and does NOT push the enemy back.
  The shield path correctly plays `_HitShield` — untouched.
- **Fire** (`player_flame.gd`): `_damage_enemies` handles only `react_proj & 2`
  (the damage low byte); it has NO `react_proj>>8 & 2` branch, so the flame flies
  THROUGH every clank enemy (the ~55 `0xFF00` foes + the 2 Node2D bosses).

## The change
### Item 2 — beam clank = GM-exact (silent + pushback)
- `player_beam.gd` GameObj clank: drop `_StrikeSolid`; add
  `go.set_pushback((12 * facing) & 255)` (GM `_can_push_back=1`). Keep `_spend()`.
- `player_beam.gd` Node2D-boss clank (this session's block): drop `_StrikeSolid`
  (bosses don't slide → no pushback).

### Item 1 — fire `react_proj>>8 & 2` clank (stop + disintegrate + pushback)
- `player_flame.gd`: mirror the beam's disintegrate — add `_dis1/_dis2` textures,
  `_disint` counter, `_clank()` (`_spent=true; _disint=0xF2`). The `_spent` tick
  branch drifts at hspd while `_disint += 2` to wrap (update_pc_proj EXPLODE),
  then frees; the bubble-wake `extinguish()` path (`_disint==0`) frees at once.
  `_draw` shows Disintegrate1/2 on `_disint & 8`.
- `_damage_enemies`: after the `react_proj & 2` damage-pierce branch, add
  `elif (react_proj >> 8) & 2:` → `set_pushback(12·facing)` + `_clank()` + break.
- Node2D bosses: a `boss`-group scan (mirror the beam) — clank the fire off
  `beam_rects()` when `(react_proj>>8) & 2` (silent, no pushback).

Fire clank is SILENT too (same GM branch); the per-frame fire crackle
(`GameAudio.fire_request`) stops once spent (GM's crackle is in the NORMAL state).

## Probe pins
- probe_palace B1 FIRE: flip the WizaA pin from "flame passes through" to "flame
  CLANKS" — `fl2._spent` true, `fw.cur_hp` unchanged, `fw.hspd_pushback != 0`.
  Keep the TektA damage pin.
- probe_enemy_ai / probe_player: a GameObj beam-clank pin — `_spent` + the enemy
  `hspd_pushback != 0` (the new GM pushback), no HP loss.
- The existing `rp_ beam clanks off risen Barba` pin still holds (checks `_spent`).

## STATUS
- [x] 1. beam clank silent + pushback (GameObj clank pushes; boss clank silent, no push)
- [x] 2. fire clank branch + disintegrate state + boss scan
- [x] 3. probe pins (probe_palace b1_ flame CLANKS off WizaA + pushes 12;
      probe_enemy_ai rp_ beam body-clank pushes 12; rp_ Barba beam-clank holds)
- [x] V. imports clean; suite 7/7 (0 SCRIPT ERROR); EastA_077 + PalcF_033 +
      TownA_007 play-soaks w/ FIRE cast clean.

Note: the beam-GameObj-clank pin lives in probe_enemy_ai (its `host` gives
children a valid get_tree(); probe_palace's `_init` does not, so an in-tree
group scan there no-ops). The fire pin drives `_damage_enemies` directly, so it
stays in probe_palace.

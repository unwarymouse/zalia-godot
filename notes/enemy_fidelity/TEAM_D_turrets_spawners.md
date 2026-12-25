# TEAM D — Emplacements/Turrets & Spawner-Streamed Enemies — Fidelity Ledger

Research-only audit (2026-07-07). GM = `ZALiA-src/scripts/<Name>_*.gml`. Port =
`godot/scripts/*.gd` + `godot/data/enemies.json`. 4.4 fixed-point: byte ×16;
bytes ≥128 negative (e.g. `$E0`=224 = −2 px/f, `$C0`=192 = −4 px/f, `$20`=32 = 2 px/f,
`$10`=16 = 1 px/f, `$08`=8 = 0.5 px/f). `g.counter1` = global frame counter.

Routing: `main.gd:1819-1833` dispatches Atta/Geldarm/Zora/Gellzem→`EnemyEmplace`,
Octorok/Grunt→`EnemyWalker`, Moby/Mau→`EnemyFloat`, Balshot→`EnemyBalshot`
(`main.gd:2486`), Bago→`EnemyBago`; spawner objects (`SpGrA`/`SpBaA`/`SpMoA`/`SpMaA`)→
`Spawner` via `SPAWNER_MAP` (`main.gd:110-114`, `2510`). Eyenocc & SmasherTrap01 fall
through to the `else` `SpawnMarker` branch (`main.gd:2520-2524`) = **NOT PORTED**.

---

## 1. Atta01 — wall turret, flame volley (HP 2 / XP 2)

**GM behavior** (`Atta_update.gml`, `Atta_init2.gml`, `Atta_udp.gml`):
- Cooldown constants: `_DUR=$30`=48, `DUR_COOLDOWN=$C0`=192 (`Atta_update:4`, `Atta_init2:24`).
  Counter runs: `if counter==DUR_COOLDOWN+_DUR (240) counter=_DUR(48) else counter=(counter+1)&$FF` (`Atta_update:5-7`). So counter cycles 48→240 (192-frame period).
- FIRE at `counter==DUR_COOLDOWN` (192): loops `_i=0..1`, spawns TWO Flame2 (each dir `sign_(_i)` = +1 then −1) at `(x-4, yt-4)`, `vspd=$E0`(224=−2px/f), `hspd=($10*facing_dir)&$FF`(16=1px/f) (`Atta_update:9-19`).
- Bob: `if!(g.counter1&$7)` (every 8 **global** frames) `y ± 1` by `g.counter1&$20` (`Atta_update:31-35`).
- Sprite: mouth-open `dl_sprites[1]` while `counter` in `[DUR_COOLDOWN-4, DUR_COOLDOWN+$20]` (`Atta_udp:6-8`). Projectile Flame2 ver1 (`Atta_init2:11-14`). **Palette `PI_MOB_RED`** (`Atta_init2:2`). facing_dir=1 fixed (`Atta_init2:20`).

**Port** (`enemy_emplace.gd:358-370` `_tick_atta`; def `enemies.json "Atta01"`):
- `counter==240→48`, `counter==192` fires 2 Flame2 dir ±1 at `(xl-4,yt-4)`, `vspd=224`, `hspd=16*dir`. Bob `(counter&7)==0`, `±1` by `counter&32`. Matches fire cycle exactly.

**Verdict: MISMATCH (2, both minor-medium).**
1. **Palette**: `enemies.json:"Atta01" pal "ORG"` (`enemies.json:194`) but GM is `PI_MOB_RED` (`Atta_init2:2`). Port draws Atta orange; should be red.
2. **Bob phase**: GM bobs off the **global** `g.counter1` (`Atta_update:31,33`); port bobs off the **local** `counter` (48..240 offset). Cosmetic phase drift only.

**Fix sketch:** Change `Atta01.pal` to `"RED"` in enemies.json. For exactness, drive the bob gate/direction from a global frame counter rather than the local one.

---

## 2. ZoraA — river spitter (HP 6 / XP 30)

**GM behavior** (`Zora_update.gml`, `Zora_init2.gml`, `Zora_udp.gml`):
- `timer` = standing/tall vs ducked/short; swaps BodyHB/cs offset rows (`Zora_update:3-13`).
- Shoot roll: `if!(g.counter1&$3F) && rand()&$1 → shoot_timer=$A`(10) (`Zora_update:17-21`).
- COLLISION_VER==2: head-in-view gate toggles `ocs` bits so the head is only hittable when on screen (`Zora_update:31-45`).
- Face PC every 64 frames: `if!(g.counter1&$3F) facing_dir=dir_to_pc` (`Zora_update:64`).
- Stand cycle: `if!timer` → `if!g.counter1 timer=$50`(80f standing), and calls `Enemy_update_2` (horizontal ledge pace) (`Zora_update:70-77`).
- Shoot: `shoot_timer--`; at 0, spawns Bullet2 at mouth. Default (`mod_ZoraProjectileXY` off): standing → `_xl+=14`(fwd)/`-8`(back), `_yt+=4`; ducked → `_yt+=12` (`Zora_update:100-113`). Projectile Bullet2 ver1, `PI_MOB_RED` bullet (`Zora_update:117`). Body palette `PI_MOB_BLU` (`Zora_init2:2`).

**Port** (`enemy_emplace.gd:481-494` `_tick_zora`; `enemies.json "ZoraA"`, hh=32):
- `(counter&63)==0 && rnd&1 → sub_state=10`; face every 64; `timer==0 && counter==0 → timer=80`; sub_state decrements, at 0 shoots Bullet2 at `sy=yt+4`(standing)/`yt+16`, `sx=xl±8`.
- Movement: **stationary** (no `Enemy_update_2` pace). HP 6/XP 30, pal BLU, proj bullet2 ver1 — all match.

**Verdict: MISMATCH (movement + spit offset), both already in `DEFERRED.md:47`.**
- GM Zora walks/paces the ledge and stands on a cycle (`Zora_update:70-77`); port is a fixed stationary spitter.
- Spit offset: GM `+14/-8` x, `+4/+12` y (`Zora_update:106-113`); port `±8` x, `+4/+16` y. Minor projectile-origin drift.

**Fix sketch:** Port `Enemy_update_2/3` ledge pacing (shared with Aruroda — same DEFERRED item). Match the mouth spawn offsets to the GM `+14/-8`,`+4/+12` values.

---

## 3. Octorok01 — hop-turret / walker (HP 4 / XP 10; EastA 12/20; v3 PUR)

**GM behavior** (`Octorok_update.gml`, `Octorok_init2.gml`):
- `ABL_JUMP|ABL_SHOT` always; `ABL_WALK` only ver 2 (`Octorok_init2:26-28`).
- Non-walkers face PC (`if!(abilities&ABL_WALK) facing_dir=dir_to_pc`) (`Octorok_update:16`).
- Hop: `if abilities&ABL_JUMP && !(counter&$7F)` → `vspd=$E0`(224=−2px/f) every 128f (`Octorok_update:22-25`).
- Spit at apex: when `!vspd || vspd<vspd_grav`, if `ABL_SHOT && is_facing_pc && slot free` → GOC1 Rock2 at `(xl,yt)` (`Octorok_update:47-54`).
- Ver 2 walk: turn at walls (`cs&$3` → negate hspd/face), `updateX`, face+move toward PC on `counter $40,$C0` with `hspd=$08*dir` (0.5px/f) (`Octorok_update:60-73`); plus a second grounded shot gated by `timer=rand()|$80` (`Octorok_update:80-90`).
- Projectile Rock2 ver1 (`Octorok_init2:31`). Palettes: v3 `PI_MOB_PUR` (spr_Octorok2 art); EastA non-v3 `PI_MOB_BLU` with **HP_IDX=$08→hp resolves, XP_IDX=$0C→xp** (`Octorok_init2:44-54`).

**Port** (`enemy_walker.gd` `make_octorok`/`_def_for "Octorok01"`/OCTOROK tick `:270-300`):
- hops `(counter&127)==0→vspd=224`; spit at apex `ogr==2 && (vspd==0||1) && facing==to_pc → rock2`; v2 walks: `cs&3` turn, `(counter<<1)&255==128` face+move `walk_hspd*dir`, plus random-cooldown grounded spit. EastA override `set_vitals(12,20)` + BLU (`enemy_walker.gd:210-213`). v3 PUR art. `walk_speed=8`.

**Verdict: MATCH (behavior-faithful approximation).** Hop cadence, apex spit, wall-turn, EastA 12/20 stat override, v3 PUR all reproduced. Minor: v2 second shot uses a probability cooldown vs GM's `timer=rand|$80`; grounded-spit RNG stream not bit-exact (project convention).

---

## 4. GeldA — Geldarm, segmented sand worm (HP 6 / XP 15)

**GM behavior** (`Geldarm_update.gml`, `Geldarm_init2.gml`, `Geldarm_udp.gml`, `Geldarm_draw.gml`):
- Segments: `SEGMENTS = 4 + (rand()&$3) + (update_idx&$1)` = 4–7 (OG 5) (`Geldarm_init2:41`). `SEGMENT_H`=16, `SEGMENT_OVERLAP`=3; height `(SEG+1)*16 − SEG*3 − 1` (`Geldarm_init2:46-51`). Stands on ground (`get_ground_y`, `set_xlyt(id,xl,GROUND_Y-HEIGHT)`) (`Geldarm_init2:53-63`).
- Scrunch axis (`scrunch_dir`: 0 idle, +1 `DIFF_DW` down, −2 `DIFF_UP` up) (`Geldarm_init2:69-73`).
- Scrunch branch `if scrunch_dir!=0`: inner gate `if (scrunch_dir || !timer)` — **`scrunch_dir` is always nonzero here so the `!timer` is dead code**; movement runs every frame. `SEGMENTS>5 && counter1&1` adds an extra +sign step. At `yt>=MAX_Y`: `scrunch_dir=DIFF_UP(−2)`, `timer=$80`(128) — but the up phase runs immediately next frame and re-sets `timer=5` (`Geldarm_update:9-45`).
- Extended branch: `if ocsH1` head/neck column collides; **sword touch → scrunch DOWN** (`scrunch_dir=DIFF_DW`, `timer=1`, `_StrikeEnemy`); body touch hurts Link (`Geldarm_update:53-70`). While scrunching, `canDrawScrunchHB=0` → column has NO hitbox (Link slips under) (`Geldarm_update:1,37`).
- Draw: xScale flips every 16f, head sways ±1 every 32f (frozen while scrunching), segments telescope head-down (`Geldarm_udp`, `Geldarm_draw`).

**Port** (`enemy_emplace.gd` GELDARM: `place_px:133-146`, `_tick_geldarm:415-429`, `_geldarm_hit:244-259`, draw `:539-556`):
- `segments = 4 + (randi()&3)` (**missing `+(update_idx&1)`** → 4–6, not 4–7). height formula matches. Scrunch down (extra step `segments>5 && counter&1`), at `max_y` → `scrunch_dir=-2, timer=128`; **rising gated on `timer==0`**. Hit model + column-no-hitbox-while-scrunching + head-always-hittable all reproduced. Rooted `xl=spawn_xl`. z_index=-1.

**Verdict: MISMATCH (2).**
1. **128-frame bottom pause (likely a bug).** Port only rises when `timer==0` (`enemy_emplace.gd:424`), so it PAUSES 128f fully scrunched. In GM the up movement runs unconditionally (the `scrunch_dir ||` short-circuit makes `!timer` unreachable) and `timer` is overwritten to 5 on the first up frame — **GM has no bottom pause**. Port adds a hitch GM doesn't have. *(Confidence: high from code read; worth a probe.)*
2. **Segment count range**: port 4–6 vs GM 4–7 (`+(update_idx&1)` dropped). Cosmetic.

**Fix sketch:** Drop the `timer==0` gate on the rising branch so it telescopes back up immediately after touching `max_y` (mirror GM's dead-`!timer`). Add `+ (update_idx & 1)` to the segment count if that identity is available.

---

## 5. GlzmA — Gellzem, dripping eye-worm (HP 8 / XP 25; ver2 4 eyes / XP 40)

**GM behavior** (`Gellzem_update.gml`, `Gellzem_init2.gml`, `Gellzem_udp.gml`, `Gellzem_draw.gml`):
- Calls `Geldarm_init2()` then overrides — **never scrunches** (own update). `EYE_CNT = 3 + (ver==2)` (`Gellzem_init2:44`). `revive_type=1`, `REVIVE_DELAY_1=$30`(48) (`Gellzem_init2:5,58`). Eye layout `EYE_BASE_Y = GROUND_Y − ($3<<3) − (CNT−1)*EYE_SPACING`, `EYE_H`=8 (`Gellzem_init2:47-49`). Eye HB 4×4 (`Gellzem_init2:100-102`).
- Per-eye: live eye hit by sword → `dl_tmr_revive=REVIVE_DELAY_1`, `_StrikeEnemy`, downstab pogo (`Gellzem_update:64-86`). Body sword: downstab pogo / else `pushback_pc_and_go($8,0)` + `_HitShield`; never damages (`Gellzem_update:96-120`).
- Death: all eyes down → `stun_timer = DELAY_EXPL($=CNT*8) + $21`(33); chimes each 8f during removal; at `stun_timer==1` `damage_gob(hp)` (`Gellzem_update:24-42`).

**Port** (`enemy_emplace.gd` GELLZEM: `make:87-96`, `_tick_gellzem:306-314`, `_gellzem_eye_y:319-321`, `_gellzem_hit:327-354`, staged death `tick:186-192`):
- `eye_cnt = 3+(ver==2)`, ver2 `set_vitals(8,40)`. revive 48, `expl = cnt*8+33`, chimes each 8f. eye_y matches base formula. Eye HB 4×4, body never damages, downstab pogo, `_HitShield`. Rooted.

**Verdict: MATCH.** One known minor gap: eye-HB ±1 x-nudge by flip is centered in the port (`DEFERRED.md:44`).

---

## 6. Balshot01 — ZALiA wall ball turret

**GM behavior** (`Balshot_update.gml`, `Balshot_init1.gml`, `Balshot_init2.gml`, `Balshot_udp.gml`):
- `Shoot_cooldown=$5F`(95), `Shoot_timer=1` (`Balshot_init1:31-32`). Decrement→0→fire→re-arm (`Balshot_update:4-6`).
- Fire: **projectile `Bullet1` ver1** (`Balshot_init1:15-18`), `projectile_hspd=$20`(32), `attack_level=$3` (`Balshot_init1:20-21`). Spawn x = `x + ww_*facing + (proj_w>>1)*facing + 1*facing`, y = `y − (proj_h>>1)` (`Balshot_update:11-16`). Shot flagged `is_from_spawner`, `despawn_offscreen_hor=false`.
- **Swordable**: `if ocsHV2(id) GOB_body_collide_pc_sword()`; `if hp<=0` removes its solid tiles (`Balshot_update:19-31`). Writes solid footprint at init (`Balshot_init2:145-152`). Palette `PI_BGR1` (background — camouflaged) (`Balshot_init1:9`). Extras parsed: `_Cooldown`, `_Delay`, `_ProjectileObject/Version/PaletteIndex/AttackLevel`, `_Speed` (`Balshot_init2:20-70`).

**Port** (`enemy_balshot.gd`; `main.gd:2486`):
- cooldown 95, timer 1, `proj_hspd=32`, `proj_atk=3`, footprint write, BGR material. **Fires `"bullet2"`** (`enemy_balshot.gd:657`) with `vspd=0`. Parses only `_Cooldown`/`_Speed` extras. No sword-collision / no `hp<=0` tile-removal (comment calls it "invincible").

**Verdict: MISMATCH (3).**
1. **Projectile object**: GM `Bullet1` ver1 (`Balshot_init1:15`); port `bullet2` (`enemy_balshot.gd:657`). Wrong projectile family (art/behavior). Port compensates with `vspd=0` for a straight shot but it's the wrong object. *(Recurring — see Mau.)*
2. **Not swordable / no death**: GM runs `GOB_body_collide_pc_sword` and removes tiles at `hp<=0` (`Balshot_update:19-31`); port never processes sword hits, so the turret can't be destroyed.
3. **Extras coverage**: port ignores `_Delay`, `_ProjectileObject/Version/PaletteIndex/AttackLevel` (`Balshot_init2:20-70`) — data-authored per-turret projectile config is dropped.

**Fix sketch:** Add a `bullet1` projectile kind and fire it; run a sword-collide check that on lethal damage clears the footprint tiles; parse the remaining `_Projectile*`/`_Delay` extras.

---

## 7. Eyenocc — ZALiA waypoint eye-mover — **NOT PORTED** (falls to SpawnMarker)

**GM behavior** (`Eyenocc_update.gml`, `Eyenocc_init1.gml`, `Eyenocc_init2.gml`, `Eyenocc_udp.gml`, `Eyenocc_draw.gml`) — full spec for the fix wave:
- A solid, invulnerable **puzzle block** that walks a scripted waypoint path, one leg per sword-stab. Occupies solid tiles (writes `TID_SOLID1` over its footprint, clears them as it moves) (`Eyenocc_init2:60-70`, `Eyenocc_update:60-70,90-100`).
- `SPEED1=$20`(32=2px/f) (`Eyenocc_init1:22`). `Jiggle_DURATION1=$20`(32) (`Eyenocc_init1:25`).
- **Sequence data**: from `dm_spawn[dk_spawn + STR_Sequence]` string like `"086B186B_1852_"` — `_`-delimited sequences, each 4 hex chars = a sub-waypoint `((v>>0)&$FF)<<3` X, `((v>>8)&$FF)<<3` Y (`Eyenocc_init2:40-70`). `sequence_num` hi-nibble = sequence index, lo-nibble = sub-step; persisted to `f.dm_quests[dk_spawn+STR_Sequence+STR_Num]` (`Eyenocc_update:33-36`).
- **IDLE** (`sub_state_IDLE`): eye OPEN_HALF; if not past the last sequence and on-screen (`ocsHV1`), runs `GOB_body_collide_pc_sword`. On sword hit (`CS_SW1`): jiggle, `hp` reset, advance `sequence_num += $10` (next sequence), compute Destination from `dm`, `hspd/vspd = SPEED1*sign(dest−src)`, → `sub_state_MOVING` (`Eyenocc_update:14-56`). Past last sequence → eye CLOSED (dormant).
- **MOVING**: `updateX/Y`; clears source tiles when it leaves the source rect; on reaching Destination snaps to it, writes solid tiles, advances the sub-step (`sequence_num++`) or returns to IDLE (`Eyenocc_update:66-135`).
- Draw: sprites OPEN_FULL/CLOSED/OPEN_HALF; a 1×N white pupil that tracks the PC's x (`Eyenocc_udp:20-40`, `Eyenocc_draw`). Palette `PI_MOB_ORG`; closed eye drawn `PI_GUI2`.
- Needs: the `_Sequence` dm builder + `f.dm_quests` persistence. Data already extracts (`DEFERRED.md:41,154`; `spawns.json` `Eyenocc_Sequence...` extras present).

**Verdict: NOT PORTED.** Spec above is build-ready; 3 spawns (`spawns.json:10285,15376,17039`).

**Fix sketch:** New `enemy_eyenocc.gd` (extends GameObj): IDLE/MOVING FSM, parse the `_Sequence` extra into waypoint arrays, write/clear solid tiles on arrival/departure, advance one leg per sword stab at `2px/f`, persist the sequence index; pupil-tracks-PC draw. Wire in `main.gd` before the `else` marker branch.

---

## 8. SmasherTrap01 — crusher trap — **NOT PORTED** (falls to SpawnMarker; `DEFERRED.md:155`)

**GM behavior** (`SmasherTrap01_update.gml`, `SmasherTrap01_update_ATTACK.gml`, `SmasherTrap01_init2.gml`, `SmasherTrapManager_*`):
- FSM `IDLE→DELAY→TELL→ATTACK→DONE` (`SmasherTrap01_update:110-180`).
- **IDLE**: fires when the PC's ground point (`csBtm`) is on the ground and inside `TriggerHB` (`SmasherTrap01_update:114-131`). Trigger type 2 plays `aud_play_combo1($13)`. → DELAY.
- **DELAY** / **TELL**: `DELAY_timer` / `TELL_timer` countdowns → ATTACK (`:139-162`).
- **ATTACK** (`SmasherTrap01_update_ATTACK`): cubic-ease slam. `progress=min(1,time/ACCEL_TIME)`, `speed = speed_MAX * progress^3`, head advances `floor(speed)*direction` along x OR y (`:222-356`). Collides solids/other traps → `aud_play_combo1($F)`, `ScreenShake_timer=$10`, → DONE (`:479-487`). Off-room → destroy (`:361-365`).
- **Crush PC**: full `get_stat_max(STR_Heart)` damage; halved when a damage-boost would push the PC clear (`:440-467`).
- Config via extras (`SmasherTrap01_init2`): `_Speed`, `_Delay`(DELAY_timer), `_Trap_Data` = 5 packs of (x,y) waypoints incl. custom `ww/hh` and x/y head start+end (`:835-996`); `_Trigger_Type/_Depth/_Position/_Size`. ver 2 rebuilds the wall's tile source so the trap looks like moving wall (`:1026-1148`). Managed/coordinated by `SmasherTrapManager`.

**Verdict: NOT PORTED.** Data already extracts byte-exact (24 rows/room, `_Trigger_Position`/`_Delay` ramp `128+max(28,120−12i)`/`_Trap_Data`; `DEFERRED.md:154-155`). Spawns at `spawns.json:15871+` (MazIs_153/154).

**Fix sketch:** New `smasher_trap.gd` (extends GameObj): IDLE/DELAY/TELL/ATTACK/DONE FSM, parse `_Trap_Data` waypoint packs + `_Trigger_*` + `_Delay`/`_Speed`; cubic-ease slam along one axis to a solid, screen-shake + `_combo1($F)` on impact; full-heart crush with the boost-out halving. Manager can stay implicit (self-coordinate). Ver-2 wall-tile mimicry can be a later polish.

---

## 9. Grunt (SpGrA→MoblB) — streamed Moblin marcher (HP 2 / XP 0)

**GM behavior** (`Grunt_update.gml`, `Grunt_init2.gml`, `Grunt_udp.gml`):
- `timer=8` always; march + gravity. Turn at walls: `(hspd<$80 && cs&$1) || (hspd&$80 && cs&$2)` → `hspd=byte_negate`, `facing_dir=byte_dir(hspd)` (re-faces), clear cs (`Grunt_update:40-46`). `updateX` if `!cs&$3`; `updateY`; ground clip (`:48-60`).
- Spear via `GOB_sword_collision_2a/1a` (guard/parry) (`Grunt_update:25-32`). `Grunt_udp`: `behavior=((counter1&$10)>>4)+3` (3 or 4 pose), legs anim on `counter1&$8`, spear x-offsets shift by pose (`Grunt_udp:6-30`). Palette `PI_MOB_ORG`.

**Port** (`enemy_walker.gd` GRUNT: def `:170-179`, tick `:300-310`, spear `_grunt_pose`/box `:380-410`):
- march, `cs&(1|2)` turn+`facing=-facing`, spear poke box on 16f cadence with guard parry (`_StrikeSolid`/pushback), 3/4 pose. HP 2/XP 0/pal ORG.

**Verdict: MATCH.** Faithful; wall-turn re-face and guardable spear both present.

**Spawner** (`Spawner_Grunt_update.gml` + `enemy_spawn_2`): gate `g.counter1&$7F` (every 128f), slot free, `with(MoblB) count sign(state)` cap **6** (`Spawner_Grunt_update:4-8`). `enemy_spawn_2`: `_X = viewXC + viewW_*sign(rand)` (grunt `_C1=1`) `−8 +1`; then override `HP_IDX=$02`, `hspd=$10*facing`, `set_xy(y = viewYT+$A8=168)`, `vspd=$20`, `facing=dir_to_pc` (`enemy_spawn_2:53-91`, `Spawner_Grunt_update:16-24`). Bulblin+disguise → spawner disabled (`Spawner_Grunt_init2`).
**Port** (`spawner.gd:1018-1043` `_tick_grunt`): every 128, cap 6, `sx=view_xc+240*side−7`, `sy=view_yt+168`, `hp=2` (MoblB def), `vspd=32`, `facing=dir_to_pc`; edge-mirror off pinned room edge. **MATCH** (Bulblin-disguise gate not ported — minor, town-specific).

---

## 10. Bago (SpBaA→Bago01) — leaping fish (HP 3)

**GM behavior** (`Bago_update.gml`, `Bago_init2.gml`):
- Despawn if `!stun_timer && !ocsH1` → `state=0` (`Bago_update:4-9`). On land (`vspd<$80 && cs&$4`): first touch faces PC + `solid_clip_correction`, `hspd=HSPD1*facing`($10=1px/f), `vspd=0` (`Bago_update:22-35`). Airborne: `updateY`, gravity `VSPD_GRAV=1` (`Bago_init2:24`).
- Spit: `if !timer && byte(yt−pc.yt+carry)<$11` (within 17px of PC row) → `timer=$70`(112); `if rand()<$80 && is_facing_pc` → GOC1 Rock2(ver1)/Fireball1(ver2 PalcG) (`Bago_update:38-52`, `Bago_init2:2-6`). `HSPD2=$20`(launch), `VSPD1=$C0+grav=$C1`(193). WestA: `ATTACK_LEVEL=$02`, `XP_IDX=$03` (`Bago_init2:33-39`).

**Port** (`enemy_bago.gd`): grav 1, land→face+walk 16, spit within 17px 50% 112f cooldown, fireball1 (ver2)/rock2, despawn off-view/below-room. Spawner sets vspd 193. HP 3, XP 20(ver2)/5.

**Verdict: MATCH** (spit, arc, land-walk, despawn faithful). Minor: WestA `ATTACK_LEVEL=2`/`XP_IDX=3` overrides not ported (`DEFERRED.md:51`).

**Spawner** (`Spawner_Bago_update.gml`): every 128f, cap 6 (`with(Bago01) sign(state)`), `_DIR=−sign_(rand&1)`; `_X = viewXC + viewW_*(−_DIR) + 8*_DIR − 8` (= a view edge), `_Y = viewYB − $18`(−24); `hspd=HSPD2*dir`(32), `vspd=VSPD1`(193); PalcG→ver2. PlatformRaft special-case offsets (`Spawner_Bago_update:20-55`).
**Port** (`spawner.gd:990-1012` `_tick_bago`): every 128, cap 6, random dir, `sx=view_xl` (dir>0) / `view_xl+480−16` (dir<0) — algebraically equals GM's edge formula; `sy=view_yt+270−24`, hspd 32, vspd 193, PalcG→ver2. **MATCH**; PlatformRaft case DEFERRED (`DEFERRED.md:37`).

---

## 11. Moby (SpMoA→MobyA) — diving bird (HP 3 / XP 2)

**GM behavior** (`Moby_update.gml`, `Moby_init2.gml`): if `yt>=pc.yt` → `hspd=$20*facing`(2px/f), `vspd=0` (level off into strafe); `updateY`;`updateX` (`Moby_update:11-20`). Palette `PI_MOB_ORG`, `DEPTH_FLYER`.
**Port** (`enemy_float.gd:199-212` `_tick_moby`): `yt>=pc.yt` → `hspd=32*facing, vspd=0`; step; far-cull >592px. HP 3/XP 2/pal ORG.
**Verdict: MATCH.**

**Spawner** (`Spawner_Moby_update` + `enemy_spawn_2`): every 128, cap 6, `_X = viewXC + $58*sign(rand)`(88) `−8`; `_Y = viewYT − $10`(−16); `vspd=$20`(32), `facing=dir_to_pc` (`enemy_spawn_2:53-91`). PlatformRaft ±$50 case.
**Port** (`spawner.gd:1049-1068` `_tick_moby`): `sx=view_xl+240+88*side−8`, `sy=view_yt−16`, `vspd=32`, `facing=dir_to_pc`. **MATCH**; raft case DEFERRED.

---

## 12. Mau (SpMaA→Mau_A) — zig-zag bat (XP 5; ver2 teleports)

**GM behavior** (`Mau_update.gml`, `Mau_init2.gml`):
- `GOB_update_2`; `counter++`. Shoot: `if!(counter&$3F)` (every 64f) `&& is_facing_pc && slot free` → GOC1 **Bullet1 ver2**, `PI_MOB_BLU` (`Mau_update:12-18`, `Mau_init2:20-23`).
- Zig-zag: `if counter&$20` vertical (`counter&$40 ? −VSPD1 : VSPD1`, `updateY`) else horizontal (`updateX`) — `HSPD1=VSPD1=$08`(0.5px/f) (`Mau_update:30-45`, `Mau_init2:33`).
- Ver2 anti-backstab: `if facing_dir==pc.facing_dir && dist>=MIN_DIST($18=24)` → teleport to PC's front (`facing=−pc.facing_dir`, mirror x) (`Mau_update:50-66`). `counter=$FF` init (first shot lands frame 1). Palette `PI_MOB_RED`.

**Port** (`enemy_float.gd:215-260` `_tick_mau`): `(counter&63)==0 && facing==to_pc` → shoot **`"bullet2"`**; `counter&32` vertical (248/8), else horizontal (8*dir); ver2 teleport `dist>=24`. `counter_init=255`. HP 2/XP 7(v2)/5, pal RED.

**Verdict: MISMATCH (1, medium).** Projectile: GM `Bullet1` **ver 2** (`Mau_init2:20-21`); port fires `bullet2` (`enemy_float.gd:222`). Same Bullet1-vs-bullet2 substitution as Balshot — the port appears to lack a `bullet1` kind. Zig-zag, teleport, shoot cadence otherwise faithful.

**Fix sketch:** Add a `bullet1` projectile (ver 2 for Mau) and fire it instead of `bullet2`.

**Spawner** (`Spawner_Mau_update` + `enemy_spawn_1`): exit if `g.counter1&$7F || g.view_at_rm_edge&$3` (every 128f AND view not at a room edge). `mod_Mau_SPAWN_FREQ` caps: case1 `LIMIT=max(3,6−others/2)`, case2 `≥3 on-screen Mau exit` (`Spawner_Mau_update:20-55`). `enemy_spawn_1`: facing from `Input.heldH` else rand; `_XL = viewXL + viewW*!facing − ww_ + carry`; `_YT = pc.yt+pc.hh−$22`(34); `hspd=HSPD1*facing`; `counter=$FF` (`enemy_spawn_1:11-38`).
**Port** (`spawner.gd:911-951` `_tick_edge_stream`, `main.gd:114` cap 4): every 128, view-not-at-edge gate, cap `child_cap`, side from input/rand, `sx`=view edge, `sy=pc.yt+HH−34`, `hspd=8*facing`, marches inward. **MATCH** (approx). Minor: fixed cap 4 vs GM's `mod`-dependent 3–6/3 cap.

---

## Spawner Mechanic (shared) — `Spawner_*_update` vs `spawner.gd`

| Axis | GM | Port | Verdict |
|---|---|---|---|
| Cadence | `g.counter1 & $7F` (every 128 **global** frames; 256 for NPC) | per-spawner `counter & 127` (period-128, not phase-synced) | MATCH (period); minor phase drift |
| Population cap | global `with(<Obj>) count sign(state)` ≥ N (room-wide) | per-spawner `_children` list ≥ `child_cap` | MATCH for 1-spawner rooms (documented `spawner.gd:810`) |
| Shot-pool gate | `available_update_idx_gob(MAX_GOB1)` / `avail_uidx_goc` | `Projectile.pool_free` for bullets; enemy slot implicit | MATCH (approx) |
| Activation | GOB streaming (updates only on-screen) | distance proxy `|Δx|>264 || |Δy|>180` skip (`spawner.gd:866`) | MATCH (proxy) |
| Edge/side spawn | `viewXC ± viewW_/$58/$88`, edge mirror off pinned room edge | replicated per emitter (`_tick_grunt/moby/bago/edge_stream`) | MATCH |
| Despawn | GOB off-view / `!ocsH1` → `state=0` | far-cull / `queue_free` per enemy | MATCH |
| Raft cases | Bago/Moby ±128/±80 vs PlatformRaft | none (no raft object) | DEFERRED (`DEFERRED.md:37`) |

---

## Summary Table

| Enemy | Verdict | Mismatches | Severity |
|---|---|---|---|
| Atta01 | MISMATCH | 2 | Medium (wrong palette ORG→RED) + Low (bob phase) |
| ZoraA | MISMATCH | 2 | Low (both DEFERRED: pace + spit offset) |
| Octorok01 | MATCH | 0 | — |
| GeldA (Geldarm) | MISMATCH | 2 | **Medium** (128f bottom-pause not in GM) + Low (seg range) |
| GlzmA (Gellzem) | MATCH | 0 | Low (eye-HB ±1 nudge, DEFERRED) |
| Balshot01 | MISMATCH | 3 | Medium (Bullet1→bullet2; not swordable; extras) |
| Eyenocc | NOT PORTED | — | Medium (puzzle mover, 3 spawns) |
| SmasherTrap01 | NOT PORTED | — | Medium (crusher, MazIs rooms) |
| Grunt (MoblB) | MATCH | 0 | Low (Bulblin-disguise gate) |
| Bago01 | MATCH | 0 | Low (WestA overrides, DEFERRED) |
| Moby (MobyA) | MATCH | 0 | — |
| Mau (Mau_A) | MISMATCH | 1 | Medium (Bullet1 v2 → bullet2) |
| Spawner mechanic | MATCH | — | Low (phase sync, raft cases) |

## Highest-impact fixes
1. **Geldarm 128-frame bottom pause** — port pauses fully-scrunched (`enemy_emplace.gd:424` `timer==0` gate); GM's `!timer` gate is dead code (`scrunch_dir ||` short-circuits) so it telescopes back up immediately. Drop the gate. *(Verify with a probe — highest-confidence behavior bug.)*
2. **Bullet1 vs bullet2 substitution** (Balshot + Mau) — both fire `bullet2`; GM uses `Bullet1` (Balshot ver1, Mau ver2). Add a `bullet1` projectile kind and use it.
3. **Atta palette ORG→RED** — one-line `enemies.json` fix (`Atta_init2:2` = `PI_MOB_RED`).
4. **Balshot swordability + death** — port never runs sword collision or clears its footprint at `hp<=0` (`Balshot_update:19-31`); it can't be destroyed.
5. **Port Eyenocc + SmasherTrap01** — both land as inert markers; specs above are build-ready and their spawn data already extracts byte-exact.

---

## Wave 5 build notes (2026-07-08) — Eyenocc + SmasherTrap01 PORTED

Both objects were falling to `SpawnMarker`; now dispatched in `main.gd`
`_populate_spawns` (new `elif oname == "Eyenocc"` / `"SmasherTrap01"` branches,
groups `enemies`/`smashers`, z 48). Suite `probe_enemy_ai` (ALL ENEMY-AI CHECKS
PASSED, +`_enemy_fidelity_w5_checks`) and `probe_load_all` (PROBE_OK) green;
soaks `MazIs_153` (Smasher) and `MazIs_218` (Eyenocc) 900f no crashes.

### `godot/scripts/eyenocc.gd` (class Eyenocc)
- Solid invulnerable puzzle block. `SPEED1=$20`=2px/f; IDLE(eye OPEN_HALF)→sword
  stab advances `sequence_num += $10`→MOVING through all sub-waypoints of that
  sequence→back to IDLE; past last sequence = CLOSED dormant.
- `_Sequence` parse verbatim from `Eyenocc_init2:50-95` (`_`-split, `len>>2` subs,
  4-hex → X=`(v&$FF)<<3` / Y=`((v>>8)&$FF)<<3`). Trailing odd chars dropped as GM does.
- Solid footprint written on placement + on each arrival, cleared on leaving the
  source rect (shared `solid` grid, value 1). Pupil is a 2px black bar tracking the
  PC x by ±1 in the half-open pose (`Eyenocc_udp:35-36`).
- **Sub-step chain precedence**: GM `sequence_num&$F< count` is implemented with the
  *intended* semantics `(sequence_num & $F) < count` (the multi-sub data e.g.
  `20A201B2` requires chaining; a literal GML operator-precedence read makes it dead).
- **DEVIATION / TODO GM parity**: sequence progress persists **in-session only**
  (static `_progress` dict keyed by scene#spawn_idx), not to the SaveGame quest map
  (`f.dm_quests[dk+STR_Sequence+STR_Num]`). Closed-eye `PI_GUI2` recolor approximated
  by drawing the closed sprite un-swapped.

### `godot/scripts/smasher_trap.gd` (class SmasherTrap)
- FSM IDLE→DELAY→TELL→ATTACK→DONE (`SmasherTrap01_update`). Trigger fires when the
  grounded PC's feet enter the `_Trigger_Position/_Size` box; `_Delay`→DELAY_timer,
  `TELL_timer=$30`(48). ATTACK = cubic ease `speed=3*progress^3`,
  `progress=min(1,time/60)` (ROOM_SPEED_BASE=60), `floor(speed)` px/f along one axis.
- `_Trap_Data` parsed as 10×4-hex (ww, hh, x head start/end, y head start/end) per
  `init2:151-179` + `init3` direction (`sign_(end>start)`); spawn xy from `init2:183-192`
  (the data x,y are 0,0 — `place_px` uses the computed spawn). Stops flush on the first
  solid column/row **or another SmasherTrap** (group `smashers`), then `_StrikeSolid` +
  DONE; off-room → `queue_free`.
- Crush = `get_stat_max(Heart)` lethal (`player._apply_damage(HP_MAX<<1)`, halved on the
  boost-out edge), mirroring `backwall.gd`.
- **SKIPPED (TODO GM parity)**: ver-2 wall-tile mimicry (`init2` case 2 / draw surfaces);
  PC-riding (`update_go_xy_on_moving_platform`); screen shake (Main has no
  `g.ScreenShake_timer` system — impact plays audio only); the `SmasherTrapManager`
  coordinator (traps self-trigger). The push/qualify crush is a simplified port of
  `_update_ATTACK:174-264` (shove PC to the leading edge, lethal if pinned on the far side).

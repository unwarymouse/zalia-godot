# TEAM B — Flyers & Floaters: GM-vs-Port Fidelity Ledger

Research-only audit (no code changed). 14 enemies. GM sources = `ZALiA-src/scripts/`;
port = `godot/scripts/` + `godot/data/enemies.json`; dispatch = `godot/scripts/main.gd`.
All 4.4 signed-byte constants quoted verbatim (×16 storage; bytes ≥128 negative).

---

## 0. Two cross-cutting findings (read first)

### 0a. Moa_A / Moa_B are the OPPOSITE of the task table (port is CORRECT, table is wrong)
`GameObjectData_Create.gml:2647-2649` registers **`Moa_A` → `Moa_update` ("Moa", the flying eye)**;
`:2661-2663` registers **`Moa_B` → `FieryMoa_update` ("FieryMoa")**. The task table (and
`notes/z2_enemy_reference.md:58-59`) has these swapped. The port routes them per the *real*
GObjData: `main.gd:1784` `Moa_B`→`EnemyFieryMoa`, `main.gd:1939`+`enemy_float._def_for:88` `Moa_A`→`Kind.MOA`.
So the *mapping* is right; the HP/XP fed into each is wrong (see 0b + Moa/FieryMoa rows).

### 0b. HP/XP roster values are systematically wrong vs GObjData index resolution
`GO_set_prop_values.gml:41-45`: `hp = dl_HP[HP_IDX]`, `xp = dl_XP[XP_IDX]` where the indices are
prop2 fields 4 and 6. Resolving the real `data_go_prop2` rows through `init_data_hp.gml` /
`init_data_xp.gml` (0-based lists) gives numbers that do **not** match `enemies.json` (which the
ambush/emplace/ground families feed straight into `set_vitals`). `enemies.json` appears to have
inherited the approximate `z2_enemy_reference.md` column instead. Base-row resolution:

| Enemy (ver1 row) | prop2 hp/xp idx | dl_HP / dl_XP → **GM value** | port value (json/hardcode) | Δ |
|---|---|---|---|---|
| Ache01 `:2169` | $03 / $03 | **3 / 3** | 2 / 3 | HP −1 |
| Bagin01 `:2229` | $03 / $05 | **3 / 5** | 2 / 2 | HP −1, XP −3 |
| Blaze01 `:2273` | $06 / $05 | **8 / 5** (but see Blaze row) | 1 / 2 | large — UNVERIFIED (HostileFire_init_1) |
| Boon01 `:2311` | $06 / $10 | **8 / 50** | 2 / 5 | HP −6, **XP −45** |
| DeelA `:2416` | $03 / $02→EastA $05 | **3 / 5** | 3 / 5 | ok (init2 EastA override) |
| MagnA `:2607` | $01 / $0A | **1 / 10** | 4 / 10 | HP +3 (sword-clank makes HP academic) |
| Moa_A `:2651` | $06 / $0A | **8 / 10** | 4 / 10 | HP −4 |
| Moa_B(FieryMoa) `:2669` | $0A / $10 | **16 / 50** | 4 / 10 | **HP −12, XP −40** |
| Ra__A `:2740` | $12 / $0C | **56 / 20** (mod_Ra_HP: 32) | 2 / 3 | **HP −54/−30, XP −17** |
| Snaraa `:2755` | $0D / $05 | **24 / 5** | 4 / 10 | **HP −20**, XP +5 |
| Wheep `:2835` | $02 / $07 | **2 / 7** | 3 / 5 | HP +1, XP −2 |
| Bot_A `:2333` | $04→area $03 / $02 | **3-4 / 2** | 3 / 2 | ok (area override) |
| BubbA `:2356` | HPbe / XPc2 (consts) | ~250-255 / ~90 | 250-255 / 90 | ok |
| Blooby `:2288` | HPMax / XPa0 | 255 / (no drop) | 255 / 0 | ok (invincible bumper) |

`dl_HP` index→value: 0,1,2,3,4,6,8,10,12,14,16,18,20,24,28,32,40,48,56,64,72,80,96,112,128,144,168,**192**,216,248,250,255…
`dl_XP` index→value: 0,1,2,3,4,5,6,7,8,9,10,15,20,25,30,40,**50**,60,70,80,90,100,150,200,250,300…

**Highest-impact HP/XP fixes: Ra (2→56/32), FieryMoa (4/10→16/50), Snaraa (4→24), Boon XP (5→50).**
NOTE: several rows carry area-specific `_init2` overrides (Ache TownA, Deeler EastA, Bot West/Palc,
Bubble PalcG) — those must be honored per-area, not baked into one json number.

---

## 1. Ache (Ache01) — GM `Ache_update`/`_init2`/`_udp`
**GM spec:** roosts at `IDLE_Y = (yt>>3)<<3` (`Ache_init2:` IDLE_Y line). Idle re-faces PC each frame.
Attack qualification (`Ache_update` `!behavior` block) is elaborate: computes room "page" count
(`cam_x_range()>>8`), page index, in-attack-distance test `byte(goDist1()+attack_dist) < byte(attack_dist<<1)`
(`attack_dist=$20`=32), and three mutually-exclusive scenarios `_A1/_A2/_A3` gating whether/which
direction to dive, further gated by `is_hostile || !(g.counter0&$7F)`. On dive:
`hspd = (8*bit_dir(dir))&$FF`; **`vspd=$40`(64) if hostile else `vspd=$20`(32)**; `behavior=1`.
Arc: `updateX()`, `vspd=(vspd-1)&$FF` each frame, `updateY()`, snaps back to `IDLE_Y` when `yt<IDLE_Y`.
Ver 2 (Acheman): at dive apex `vspd==0` sets `acheManTimer=ACHEMAN_DUR($30=48)`; while counting,
at `acheManTimer==ACHEMAN_DUR>>1`($18=24) spits `Fireball1` ver2 from `(xl, yt+2)` toward PC
(`Ache_update:` DB53 block). Body touch only if `is_hostile`. Palette ver2 RED / ver1 BLU (`_init2`).
**Port:** `enemy_ambush.gd` `Kind.ACHE`, `_tick_ache` (dispatch `main.gd:1811`).
**Verdict: MISMATCH (behavior simplified + wrong non-hostile dive speed).**
- Dive speed: GM non-hostile `vspd=$20`(32); port always `vspd=64` (`enemy_ambush.gd:134` "hostile dive"). MISMATCH.
- Attack trigger: GM's page/scenario/`counter0&$7F` qualification replaced by bare `absi(pc-x)<attack_dist`
  (`enemy_ambush.gd:129`). Ache will attack in cases GM wouldn't and vice-versa. MISMATCH (approximation).
- Acheman apex fireball timing `_ache_timer==ACHEMAN_DUR>>1`==24 and `Fireball1@(xl,yt+2)`: MATCH (`:126-127`).
- HP: GM 3, port 2 (see §0b). MISMATCH.
**Fix:** restore non-hostile `vspd=32`; port the `is_hostile||!(counter0&0x7F)` gate and (at least) the
in-distance test so idle→attack cadence matches; set HP 3.

## 2. Bagin (Bagin01) — GM `Bagin_update`/`_init2`/`_udp`/`Bagin_update_1`
**GM spec:** bob-leap-lob emplacement. `_init2`: `VSPD1=$C0`(192 leap), `TERMINAL_VELOCITY=5`,
`DIST_ATK=$28`(40), `y_idle=spawn_yt-2`, `y_dive=y_idle+$10`(+16), `DUR_COOLDOWN_ATK=$40`(64),
`counter=$60`(96). ver2 projectile = `RisingBubble` ver1. IDLE bob: `counter=(counter+1)&$7F`,
`_DIR=-1|+1` on `counter&$40`, `y_off_float` stepped at `counter&$3F>=$20`(32) and `>=$30`(48).
Leap when `atk_cooldown_timer==0 && abs(pc.x-x)<=DIST_ATK`: `vspd=VSPD1`, sub_state JUMP. JUMP:
`updateY`, `vspd=(vspd+1)`; **ver2 only** (`if(projectile ...)`) spawns bubble at apex `vspd==0`
from `(x-4, yt)`. RESF (resurface): replacement `timer` delay, then rise 1px on `!(counter1&$1)`
until `yt<=y_idle` → `atk_cooldown_timer=DUR_COOLDOWN_ATK`, `counter=$60`. `Bagin_update_1`:
**on death (`state!=NORMAL && !hp`) spawns a replacement Bagin at spawn that resurfaces from RESF**
(a respawn-from-the-water mechanic; also runs while stunned).
**Port:** `enemy_emplace.gd` `Kind.BAGIN`, `_tick_bagin` (`:372`), setup `:128-131`.
**Verdict: MISMATCH (respawn missing; projectile gated wrong; rise cadence uses local counter).**
- Constants leap 192, DIST 40, y_idle/y_dive, cooldown 64, counter 96, bob steps 32/48: MATCH (`:375-409`).
- **`Bagin_update_1` death-respawn: NOT PORTED.** GM Bagins re-emerge on death; port just dies. MISMATCH.
- Apex bubble: GM fires only when `projectile` set (ver2); port fires whenever `proj_kind!=""`
  (`:395`) and json always assigns `risingbubble` — will lob on ver1 too. MISMATCH (version gate).
- Resurface rise: GM `!(g.counter1&1)` (global parity); port `counter&1` (local) (`:404`) — phase differs. Minor MISMATCH.
- HP/XP: GM 3/5, port 2/2. MISMATCH.
**Fix:** port `Bagin_update_1` respawn; gate apex bubble on `ver==2`; drive rise from a global frame parity; fix HP/XP.

## 3. Blaze (Blaze01) — GM `Blaze_update`/`_init1`/`_init2`/`_udp`
**GM spec:** multi-form fire. `_init1`: `HSPD_JUMP_DEF=$10`(16), `VSPD_JUMP_1=$E5`(229),
`vspd_MAX=$7<<4`(112), `DUR_DELAY_JUMP=$80`(128), `DUR_FADE1=$30`, size=2. ver1 stationary flame
(RED), ver2 hopping flame (ORG, `ABL_JUMP`, leaves ember `SPR_KID` for `DUR_KID=$40`(64) via `dg_kids`
3-grid), ver6 Old-Kasuto sized flame (size 1-3 from `_Size` extras; size1 pops on touch; hp=$FF).
ver1/2 gravity branch: on floor `cs&4`, if `vspd>$0E`(14) bounce (`vspd=$F1`(241) if `>$30`(48) else `$F8`(248),
`hspd=(hspd>>1)|(hspd&$80)`); else land, and if `ABL_JUMP && !timer && !ogr` jump toward PC
(`hspd=hspd_jump*dir_to_pc`, `vspd=vspd_jump`) + drop kid; delay-jump timer adj `-$20`(OGR_OTHR) or
±$20 at 25%. Off ground: `vspd=(vspd+1)`, clamp to `vspd_MAX`. ver3/4/5 = torch/effect flames (fade timer, hp=$FF).
**Port:** `enemy_blaze.gd` (`make` `main.gd:1782`). ver1/2/6 handled; ver3/4/5 deferred (no q1 spawns).
**Verdict: MATCH (behavior) / UNVERIFIED (HP).**
- All constants (16/229/112/128/64, bounce 241/248 at thresh 14/48, hspd halve, delay-jump ±32): MATCH
  (`enemy_blaze.gd:31-35, 92-116`).
- ver6 size clamp + size1 pop + hp255: MATCH (`:70-73, 148-172`).
- HP: json 1; GObjData row01 idx$06→8 — but `Blaze_init2 ver1` routes through `HostileFire_init_1`
  which was not read; cannot confirm final HP. UNVERIFIED — flag for a look at `HostileFire_init_1.gml`.
**Fix:** verify HP via `HostileFire_init_1`; ver3/4/5 remain a documented deferral (OK).

## 4. Boon (Boon01) — GM `Boon_update`/`_init2`/`_udp`
**GM spec:** sky bomber. `_init2`: `HSPD=VSPD=$20`(32), projectile `Rock3` ver1,
`GROUND_Y = rm_h-($03<<3)` then `get_ground_y`. Drops rock when `(yt&$FF)<$80`(128) &&
`!(g.counter1&$1F)`(every 32f) — spawned with hspd=vspd=0 (a straight drop). Reset when `!counter`:
`set_xy(g.view_xl_og+rand()+8, viewYT()-hh)`; else random burst `timer=(rand&$F)|$8`(8-15),
`behavior=rand&$3`. Move-down override when `yt>=GROUND_Y-$20 || yt>=viewYB()-$30 || yt<=reset_y+$50`(80).
Else `behavior&2` = horizontal (`hspd=HSPD*sign`), else vertical (`vspd=VSPD*-sign`).
**Port:** `enemy_ambush.gd` `Kind.BOON`, `_tick_boon` (`:1814`).
**Verdict: MATCH (approximated) with XP mismatch.**
- Speeds 32, rock every 32f, hspd0/vspd0 drop, burst timer 8-15 & behavior&3, reset$50=80: MATCH (`enemy_ambush.gd:229-262`).
- View-relative bounds approximated with player-relative offsets (`ground_y-32`, `player.yt+120/+200`,
  `reset_y+80`); GM uses `viewYB()-$30`(48) — port `+120` is a looser proxy. Minor MISMATCH (view model).
- Rock cadence uses local `_frames` not `g.counter1` (`:243`) — phase offset only.
- **XP: GM 50 (XP_IDX $10), port 5.** HP: GM 8, port 2. MISMATCH.
**Fix:** set XP 50 / HP 8; tighten the down-move thresholds to the real view rects if the view model allows.

## 5. Deeler (DeelA) — GM `Deeler_update`/`_init2`/`_udp`
**GM spec:** ceiling spider. `_init2`: `HANG_DIST_DEF=$60`(96, minus drawYOff 2), `targetY_up=spawn yt`,
`targetY_dw=up+hangDist`. Drop trigger: `_IN_DIST_ATK = abs(pc.x-x)+DC91_carry < $40+ww_`(64+8),
`&& !(rand&$1F)`(1/32) `&& !ocs`. counter 0=idle,1=descend,2=climb,$80=dropped(v2). Descend `vspd=$20`(32),
climb `vspd=$F0`(240 up). ver2 at bottom detaches: `counter=$80, vspd=$20, timer=$20`(32). Dropped hop:
`timer=$40|(rand&$3F)`, `hspd=$20*facing`, `vspd=$E8|(rand&$7)`(232|..), gravity `vspd+1`, lands on `cs&4`.
Web drawn between roost and body (`_udp` F04B separation math).
**Port:** `enemy_ambush.gd` `Kind.DEELER`, `_tick_deeler` (`:1812`), web draw `:_draw`.
**Verdict: MATCH.**
- HANG_DIST 96, in-dist 72, 1/32 gate, vspd 32/240, detach 32/32, hop timer 64|rand, hspd 32, vspd 232|7,
  gravity, land-snap: all MATCH (`enemy_ambush.gd:148-207`). Web line drawn (`_draw`).
- Drops `DC91_carry` term and `!ocs` gate (off-screen suppression) — negligible approximation.
- HP/XP 3/5 (EastA override) MATCH.
**Fix:** none required; optional `!ocs`/carry parity.

## 6. Magnot (MagnA) — GM `Magnot_update`/`_init2`/`_udp`
**GM spec:** wall-clinging spike-ball trigger-lunger. `_init2`: `SPEED1=$20`(32), `Idle_DURATION1=$40`(64),
`move_dirs` by ver (1=$3 horiz, 2=$C vert, 3=$F both), trigger hitbox = body ± `_REACH=$08`. When idle
timer 0 and stationary and `ocsHV2` (≥8px w & any h on-camera): if `auto_return_state` lunge toward PC on
the axis; else lunge only if PC moving AND overlaps the trigger hitbox. `speed1=$20` toward PC. On any
`cs&$F` collision: stop, snap to `round8`, toggle `auto_return_state`, `Idle_timer=64`. Sword react `SWDc`
(spike-ball → sword clank, not damage). `_udp` tracks PC with an 8-direction pupil (cosmetic).
**Port:** `enemy_emplace.gd` `Kind.MAGNOT`, `_tick_magnot` (`:497`), `make` `:69-70`.
**Verdict: MATCH (mostly) — sword-clank react + pupil unverified.**
- SPEED 32, idle 64, move_dirs [3,12,15], PC-moving gate, cs&$F stop+snap+toggle: MATCH (`:497-524`).
- Trigger reach: GM uses body±8 hitbox; port uses `absi<24` proxy (`:503-504`). Minor MISMATCH.
- Sword-clank: GM `react_sword=SWDc`; whether the port's react-mask reproduces the clank (vs letting the
  4-HP body be killed) NOT verified here — see `game_obj.gd:279` note. UNVERIFIED.
- Pupil eye-tracking (`_udp`): not ported (cosmetic). Documented gap.
- HP: GObjData idx1→1; port 4 (academic if sword clanks). Flag.
**Fix:** confirm `SWDc` clank is honored; optionally use the true ±8 trigger box; add pupil if desired.

## 7. Moa (Moa_A, flying eye) — GM `Moa_update`/`_init2`/`_udp`
**GM spec:** floating eye that tracks PC horizontally *with momentum*. default branch:
`hspd += global.pc.hspd + DC91_carry(id)`; `hspd = hspd + ((8*facing)&$FF) + carry` (accumulates the
player's own horizontal velocity + an 8/16-px pull toward PC), `updateX`, then restores base hspd.
Vertical: when `!counter && !timer` pick `vspd=±$08` based on band `_DIST=yt-view_yt_og` (`<$48` force down,
`>=$C8` force up, else random); turning: `updateY`, decrement hspd toward `$20*-impel_dir`, then
`timer=$20`(32). ver1 pal RED (`PIb`), ver2 PUR. HP idx $06→8, XP $0A→10.
**Port:** `enemy_float.gd` `Kind.MOA`, `_tick_moa` (`:164`) via `main.gd:1939`→`EnemyFloat.make("Moa_A")`.
**Verdict: MISMATCH (momentum model dropped + HP wrong).**
- GM's `hspd += pc.hspd + carry` momentum accumulation replaced by flat `hspd=8*facing` (`:167`). MISMATCH.
- Vertical band: GM view-top-relative `$48`/`$C8` with `vspd=±8`; port map/player-relative `-96/+32`,
  flip every 64f (`:171-177`). Approximation. MISMATCH.
- **HP: `_def_for` hardcodes 4 (`:91`); GM 8.** ver2 (PUR, HP idx$11→48, XP TownA idx$0E→30) not handled. MISMATCH.
**Fix:** port the pc.hspd+carry accumulation; use view-relative vertical band; set HP 8; add ver2 stats.

## 8. Fiery Moa (Moa_B) — GM `FieryMoa_update`/`_init2` (draw shares `Moa_udp`)
**GM spec:** never homes — sweeps the room. `hspd=$20`(32=2px/f), vertical sway `vspd=±$04` on
`g.counter1&$10`. `counter&3` 4-phase FSM: (0) spawn at the view edge PC moves toward, set `hspd=$20*-sign(pc.hspd_dir)`,
timer $10/$50 (moving/still) + a wideview `_extra` cross-time term; (1) cross toward PC (timer $40);
(2) turn around (decrement hspd toward `-hspd_dir_reset`, `y-1`); (3) cross back toward the view edge,
dropping `Flame1` when `!(g.counter1&$2F)`(48f) `&& !(cs&4)`, until it leaves the view → `timer=$BF`(191) wait.
`RESET_Y = room_height-$6B`. projectile `Flame1` ver1. HP idx $0A→16, XP $10→50.
**Port:** `enemy_fierymoa.gd` (`main.gd:1784`), `St.CROSS/WAIT`.
**Verdict: MISMATCH (FSM simplified — documented — + HP/XP wrong).**
- HSPD 32, sway ±4 on counter&16, fire every 48f, flame2 hspd0 drop, re-enter at PC height: MATCH (`:35-38, 92-131`).
- GM's 4-phase `counter&3` turn-around + `_extra` cross-time timing collapsed to CROSS/WAIT (`WAIT_DUR=64`
  vs GM `$BF`=191). MISMATCH (documented approximation in the file header).
- Fireball object: GM `Flame1`; port drops `"flame2"` (`:117`). Possible wrong projectile. MISMATCH — verify.
- **HP/XP: port reads json `Moa_B` = 4/10; GM 16/50** (`:69`). MISMATCH.
**Fix:** set HP 16 / XP 50; confirm the drop should be `Flame1` not `flame2`; optionally port the 4-phase turn timing.

## 9. Ra (Ra__A) — GM `Ra_update`/`_init2`/`Ra_update_1a`
**GM spec:** masked drifter, vertical sine + horizontal drift. `_init2` by ver: `HSPD` $10/$18/$18 (16/24/24),
`VSPD_MAX` $30/$2E/$38 (48/46/56), `SPAWN_YOFF` $20/$24/$30 (32/36/48), `VSPD_CHANGE=2`. In-view:
`vspd=(vspd+vspd_change)`, flip `vspd_change` at `VSPD_MAX*sign`; `updateY`,`updateX`. Off-view /
cam-at-edge → `Ra_update_1a`: repositions at the view edge at `pc.yt+hh_-SPAWN_YOFF`, `hspd=HSPD*facing`.
HP idx $12→**56** (mod_Ra_HP → $0F→32), XP $0C→20.
**Port:** `enemy_ambush.gd` `Kind.RA`, `_tick_ra` (`:1816`), `make` sets `_vspd_max` per ver `:` .
**Verdict: MISMATCH (ver2/3 hspd wrong, SPAWN_YOFF fixed, HP/XP way off).**
- Sine accumulate + flip at VSPD_MAX: MATCH. `_vspd_max` 48/46/56 by ver: MATCH (`make`).
- **hspd: port always `16*facing` (`:_tick_ra`); GM ver2/3 use `$18`=24.** MISMATCH.
- SPAWN_YOFF: port hardcodes 32 (`yt=player.yt+16-32`); GM 32/36/48 by ver. MISMATCH.
- **HP: port 2 vs GM 56 (or 32 modded); XP 3 vs 20.** Major MISMATCH.
- Palette: json PUR; GObjData `PIc`. Verify PUR==PIc mapping.
**Fix:** make ver2/3 hspd 24 and SPAWN_YOFF 36/48; set HP 56 (respect `mod_Ra_HP`→32) and XP 20.

## 10. Snaraa (Snaraa) — GM `Snaraa_update`(+`_1/_2/_3/_4`)/`_init1`/`_init2`/`_udp`
**GM spec:** wall-camouflaged floor-lunge snake. `_init1`: `HSPD_MIN=$04`(4), `HSPD_MAX=$30`(48),
`AGRO_DIST0=$C0`(192), `AGRO_DUR=$30`(48), `SETTLE_DUR=$1C`(28), `COOLDOWN_DUR=$C0-$1C`(164),
pal `PI_BGR3` (background camouflage) swapping to `palidx_def` on attack. FSM IDLE→AGRO→ATK1→LNDG→SETL:
IDLE triggers when `ocsHV4(self)&&ocsHV4(pc)` (fully on-camera) `&& is_facing_pc && abs(x-pc.x)<=agro_distance
&& pc vertically overlaps`. ATK1 accelerates `clamp(|hspd|+1, MIN,MAX)` along a tile-grid path
(`Snaraa_update_1/2` compute `rc_a/rc_b` solid-tile targets). LNDG decelerates by the remaining path
fraction. SETL waits then COOLDOWN. HP idx $0D→**24**, XP $05→5.
**Port:** `enemy_snaraa.gd` (`main.gd:1790`).
**Verdict: MATCH (feel) — HP wrong, camouflage deferred.**
- Constants 4/48/192/48/28/164: MATCH (`:29-35`). FSM IDLE/AGRO/ATK/LAND/SETTLE: MATCH.
- Tile-grid path math (`Snaraa_update_1/2/3` rc_a/rc_b) approximated as "dash until wall or overran
  agro range" (`:ATK/LAND`). Documented approximation. Acceptable.
- Trigger drops the `ocsHV4` fully-on-camera gate (port uses facing + range + vertical overlap). Minor.
- Palette: GM draws with BGR camouflage; port draws BLU visibly (`:make`, documented — needs tile-palette pipeline).
- **HP: port 4 vs GM 24; XP 10 vs GM 5.** MISMATCH.
**Fix:** set HP 24 / XP 5; BGR camouflage remains a documented deferral.

## 11. Wheep (Wheep) — GM `Wheep_update`/`_init1`/`_init2`/`_udp`
**GM spec:** trivial. `Wheep_update`: `enemy_collide_pc_body` on `cs&CS_BD1`, `GOB_update_2`, then
`set_xy(id, x, y+get_hover_y_adj(3))` — a pure stationary hover-bob (arg 3 selects the wave amplitude).
`_udp`: `facing_dir = sign_(g.counter1&$8)` (flips every 8f). HP idx $02→2, XP $07→7.
**Port:** `enemy_ground.gd` `Kind.WHEEP` (`main.gd:1799`), tick `:` `(counter&7)==0 → yt±1 on counter&32`.
**Verdict: MATCH (approx) — HP/XP off, hover fn unverified.**
- Hover-bob: port ±1px every 8f, wave from bit5 (`enemy_ground.gd` WHEEP branch). GM `get_hover_y_adj(3)`
  exact curve not read — port is a plausible triangle approximation. Mostly MATCH; exact amplitude UNVERIFIED.
- **HP: port 3 vs GM 2; XP 5 vs GM 7.** MISMATCH.
**Fix:** set HP 2 / XP 7; optionally match `get_hover_y_adj(3)` exactly.

## 12. Bot (Bot_A) — GM `Bot_update`/`_init2`/`init_vars_Bot`/`_udp`
**GM spec:** classic gel. `init_vars_Bot`: `HSPD_JUMP_DEF=$10`(16), `INIT_VEL_DEF=$E5`(229),
`TERM_VEL_DEF=$50`(80), `VSPD_INC_DEF=2`, **`HSPD_WALK1=$20`(32), `HSPD_WALK2=$40`(64)**.
ver1 Bot = `ABL_WALK | ABL_JUMP` (BLU); ver2 Bit = `ABL_WALK | ABL_RUN_` (RED); ver4 Nyb = walk+run (PUR).
Jump (grounded `cs&4`): chance `!(rand&$7F)` (ver3 = proximity) → `hspd=hspd_jump*dir_to_pc`, `vspd=INIT_VEL`.
**Walk (`cs&4 && ABL_WALK`)**: `is_idle` toggles walk/idle periods (`$C0|rand` idle / `$40|rand` walk),
`walk_dir=sign_(~rand&1)`, steps `HSPD_WALK1/2` (RUN alternates fast/slow on `counter1<$80`). **Bot does NOT split.**
HP: base idx$04→4, area overrides West/Town idx$03→3, PalcG $11→48. XP idx$02→2.
**Port:** `enemy_bot.gd` (`main.gd:1924`).
**Verdict: MISMATCH (ground-walk AI entirely missing).**
- Jump constants 16/229/80/2 and grounded random hop: MATCH (`enemy_bot.gd:20-23, 68-72`).
- **`ABL_WALK` ground walking (is_idle/walk period toggling, HSPD_WALK 32/64, RUN alternation):
  NOT PORTED.** Port Bot only ever hops in place — ver1 Bot and ver2 Bit should patrol/walk. MISMATCH.
- ver2 Bit `ABL_RUN_` alternating fast/slow, ver3 proximity-jump, ver4 Nyb: not implemented (`set_version` sets pal only).
- Task table's "splits when hit" is INCORRECT — neither GM nor port splits (Bot has no split code). Note only.
- HP 3 / XP 2: MATCH-ish (area override). OK.
**Fix:** port the `ABL_WALK` walk/idle-period FSM with HSPD_WALK 32/64 and the RUN alternation for Bit.

## 13. Bubble (BubbA) — GM `Bubble_update`/`_init2`/`_udp`/`_draw`(+`Bubble_cling_*`)
**GM spec:** `ver` is a bit-flag mask. `_init2`: `VER_BIT_FAST=$02, STAB=$04, GIAN=$08, DORM=$10, CLNG=$20`.
`SPEED1=$10`(16), `SPEED2=$20`(32). Diagonal drift by `_Direction` mask (default `$A`=LFT|UP), ricochets off
walls (`cs`) AND view edges (`ocs&$04` normal / `ocs&$1F` giant → half/any width off). Touch drains 2 MP
every other frame (`mp_drain_counter&$1`→`adjust_stat(0,-2)`). GIANT splits into two FAST bubbles when
`hp<dl_HP[$1B]`($1B=27→**192**). DORMANT rests on floor invincible until a `Flame1` overlaps → wakes with a
random horizontal + `-spdBase` upward launch. STAB variant reverses direction on sword/proj hit. `SWDa` = takes
normal sword damage (NOT sword-immune). PalcG buff: HP idx$1F→255, atk 4.
**Port:** `enemy_bubble.gd` (`main.gd:1936/2274`).
**Verdict: MATCH.**
- FAST/GIANT/DORM flags, SPEED 16/32, GIANT split at hp<192, MP drain −2 every other frame, DORMANT
  Flame1 wake with random+upward launch, wall+view-edge ricochet (giant any-edge): MATCH (`:16-24, 152-303`).
- CLING wall-crawl approximated as a normal bouncer (`:make`, documented deferral).
- STAB direction-reversal not implemented (`_combat` just applies damage) — no quest-1 STAB spawns (documented). Minor gap.
- Task desc "sword-immune" is WRONG for this game's data (`SWDa`); port correctly makes it killable.
  (The `sword_immune=true` `BubbA` in `enemy_float._def_for:86` is a DEAD/legacy path — dispatch never routes here.)
**Fix:** none critical; port STAB dir-reversal + CLING if those spawns ever appear; delete dead `enemy_float` BubbA def.

## 14. Blooby (Blooby) — GM `Blooby_update`/`_init1`/`_init2`/`_udp`
**GM spec:** ZALiA-original bouncing pogo BUMPER — no HP pipeline, no touch damage, no `enemy_collide_pc_body`.
`_init1`: `hspd_PUSHBACK=$30`(48), `BounceVelocity_BASE=1.4`, `ReactionAnim_DUR1=((8*3)<<1)-1`=47,
`XC/YC` patrol bounds = cam ± half dims. Moves 4.4 both axes inside the box, edges inject cs bits, reflects
only while moving toward the hit side. Re-faces PC every 64f while `hspd==0`. Sword (IDLE only): falling
DOWNSTAB → Link bounces up `-max(1.3, |pc.vspd|*1.4)` (ver2: fixed `$FA`=−6 + centre-8px band gate); STAND/CROUCH
stab → `pushback_pc(x,$30)` + control lock; UPSTAB → nothing. ver2 then blink-cooldown chain `$C`→`$80`→`$10`
(12/128/16). HP `HPMax`=255 (invincible). pal ver1 PUR / ver2 RED (`_init2`).
**Port:** `enemy_bumper.gd` (`main.gd:1930/2095`).
**Verdict: MATCH.**
- PUSHBACK 48, BOUNCE_BASE 1.4, REACT_DUR 47, CD chain 12/128/16, patrol-box reflect, 64f re-face,
  DOWNSTAB bounce (ver2 −6 + centre band), STAND/CROUCH pushback+lock, UPSTAB no-op, invincible: MATCH (`:35-45, 253-320`).
- No touch/sword damage (correctly a bumper, not an enemy): MATCH.
- Spawn-arg parse: named-form dev-intent flag (`DEV_INTENT_NAMED_ARGS`) — documented, user eyeball pending.
**Fix:** none.

---

## Summary table

| Enemy | Verdict | Mismatches | Severity |
|---|---|--|--|
| Ache | MISMATCH | 3 (non-hostile dive 64 vs 32; attack-trigger logic; HP) | Med |
| Bagin | MISMATCH | 4 (death-respawn NOT PORTED; projectile version-gate; rise parity; HP/XP) | Med-High |
| Blaze | MATCH / UNVERIFIED | 1 (HP via HostileFire_init_1 unread) | Low |
| Boon | MISMATCH | 3 (view-bound proxy; **XP 5 vs 50**; HP) | Med |
| Deeler | MATCH | 0 | — |
| Magnot | MATCH / UNVERIFIED | 2 (trigger box ±8 vs 24; SWDc clank + pupil unverified; HP academic) | Low-Med |
| Moa (Moa_A) | MISMATCH | 3 (momentum/carry dropped; vertical band; HP 4 vs 8; ver2 stats) | Med |
| FieryMoa (Moa_B) | MISMATCH | 3 (4-phase FSM collapsed; Flame1 vs flame2; **HP/XP 4/10 vs 16/50**) | Med-High |
| Ra | MISMATCH | 4 (ver2/3 hspd 16 vs 24; SPAWN_YOFF fixed; **HP 2 vs 56/32**; XP) | High |
| Snaraa | MATCH / MISMATCH | 2 (path-grid approx OK; **HP 4 vs 24**; XP; camouflage deferred) | Med |
| Wheep | MATCH / MISMATCH | 2 (HP/XP 3/5 vs 2/7; hover curve unverified) | Low |
| Bot | MISMATCH | 1 big (ABL_WALK ground-walk AI NOT PORTED; Bit run) | High |
| Bubble (BubbA) | MATCH | 0 critical (STAB/CLING deferred; dead float def) | — |
| Blooby | MATCH | 0 | — |

## Highest-impact fixes
1. **Roster-wide HP/XP re-derivation from GObjData indices** (§0b): Ra 2→56/32, FieryMoa 4/10→16/50,
   Snaraa 4→24, Boon XP 5→50, Moa 4→8, plus honoring per-area `_init2` overrides. Single systemic fix
   touching `enemies.json` + the two hardcoded defs (`enemy_float._def_for` Moa_A, `enemy_fierymoa.make`).
2. **Bot ground-walk AI (`ABL_WALK`)** — Bot/Bit currently only hop in place; port the is_idle/walk-period
   FSM with `HSPD_WALK1/2` 32/64 and the Bit RUN alternation.
3. **Ache non-hostile dive speed** (`vspd 64→32`) and **Ra ver2/3 hspd 24 + SPAWN_YOFF 36/48** — cheap, exact.
4. **Bagin `Bagin_update_1` death-respawn** — a whole missing mechanic (Bagins re-emerge from the water on death).
5. **FieryMoa projectile object** — confirm GM drops `Flame1`, not the port's `flame2`; verify Bagin's apex
   bubble is gated on `ver==2`.

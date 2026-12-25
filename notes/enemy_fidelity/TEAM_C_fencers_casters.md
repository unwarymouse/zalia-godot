# Team C fidelity ledger — Fencers + Casters (12 enemies)

Research-only GM-vs-port audit. Every GM claim cites `file:line` against
`ZALiA-src/scripts/*.gml`; port claims cite `godot/scripts/*.gd` /
`godot/data/enemies.json`. No port code was changed.

Movement math is 4.4 signed-byte fixed point (speed stored ×16; bytes ≥128 =
negative). `g.counter1` = global frame counter; `timer`/`counter` are per-object.

---

## 0. Shared fencer core (read once, referenced per-enemy)

The "duel" enemies (Moblin, Geru, Fokka, Iron Knuckle — and boss knights) share
a behavior enum and a common attack/guard pipeline:

- **Behavior enum** (`IronKnuckle_init2.gml:11-17`, `Fokka_init2.gml:5-12`,
  `Moblin_init2.gml:13-19`): `BVR_IDLE 0 / BVR_DRWH 1 (draw high) / BVR_ATKH 2
  (stab high) / BVR_DRWL 3 (draw low) / BVR_ATKL 4 (stab low) / BVR_THRW 5`.
  A draw state (odd) transitions to its stab (even) when `timer` hits 0
  (`IronKnuckle_update.gml:56-63`). `DUR_ATK_DRAW=$18` (24f windup),
  `DUR_ATK_STAB=$10` (16f live blade) (`IronKnuckle_init2.gml:36-38`).
- **Enemy sword hitbox** — `GOB_sword_collision_1a()`
  (`GOB_sword_collision_1a.gml`): computes SwordHB, and if it hits the PC BODY,
  damages the PC (`enemy_collide_pc_body`). Bosses add extra knockback (:19-30).
- **Enemy-stab PARRY** — `GOB_sword_collision_2a()`
  (`GOB_sword_collision_2a.gml`): computes SwordHB, and if it hits the PC's
  **shield** (`collide_pc_shield`), the stab is parried: `pushback_pc_and_go`,
  plays `dk_StrikeSolid`, returns true (no PC damage). Attackers call `2a`
  first, and only fall through to `1a` if the parry missed
  (`Moblin_update.gml:19-24`, `IronKnuckle_update.gml:47-52`).
- **PC-sword-vs-enemy-shield** — `GOB_shield_collision_1a()`
  (`GOB_shield_collision_1a.gml`): builds the ShieldHB and, if the PC's sword or
  projectile hits it, **blocks** it (sword clank → `pc_sword_collided_solid_body`,
  disintegrate PC projectile, *ding*), returns true → the enemy `exit`s its whole
  update that frame (`Geru_update.gml:100-104`, `Fokka_update.gml:58-62`,
  `IronKnuckle_update.gml:71-76`).
- **ShieldHB table** (`GOB_update_shield_offsets.gml` + `g.dg_ShieldHB`): idx 1 =
  LOW guard, idx 2 = HIGH guard; xoff picked by facing (`[#idx,!facing_dir]`).
  Port mirror: `godot/data/combat.json:1789` `shield_hb` = `{1:[14,0,18,3,9],
  2:[14,0,0,3,14]}` (`[xoff_r, xoff_l, yoff, w, h]`), read via
  `combat_data.gd:22`. Guard **low** box sits at yoff 18 h 9; **high** at yoff 0
  h 14. This table is used by both `enemy_walker.gd:444` and
  `enemy_jumper.gd:365`.

**Port core coverage:** Iron Knuckle and Fokka port the DRW→ATK FSM + reactive
ShieldHB faithfully (`enemy_walker.gd:625` `_brain_irkn`, `enemy_jumper.gd:275`
`_tick_fokka`). Geru and Moblin do **not** — they run the *generic* fencer path
(`enemy_walker.gd:368-414`): a fixed 20-frame stab window on `counter&63`, a raw
blade `Rect2` that deals damage directly, and a shield that mirrors the PC guard
on `counter&7`. Crucially the generic path implements **no enemy-stab parry**
(`GOB_sword_collision_2a`) — a shielding player cannot parry a Geru/Moblin stab —
and no version variants. See those two entries for the full gap.

**HP/XP chain:** each enemy's `GObjData` row (lines in the task table) feeds
`GO_set_prop_values.gml:23-26` (`hp=dl_HP[HP_IDX]`, `xp=dl_XP[XP_IDX]`). Port
values live in `enemies.json` or `enemy_walker.gd:_def_for`; all 12 match the
task table (verified below).

**Spawn dispatch (port):** `main.gd:1770-1846` maps json `ai` tags to classes;
`main.gd:1934/2105` route the *named* objects (MoblA/GeruA/GeruB/IrKnA) — which
are **absent from enemies.json** — through `EnemyWalker.make()` +
`_def_for()` (`enemy_walker.gd:123-239`).

---

## 1. MoblA — Moblin (spear) · HP 8 XP 30 · GObjData 1225

**GM spec** (`Moblin_update.gml`, `Moblin_init2.gml`, `Moblin_udp.gml`):
- Full spear-fencer FSM. Versions 1 orange / 2 red / 3 blue
  (`Moblin_update.gml:5-7`). `attack_dist = ATCK_DIST1 $60` (v1) else
  `ATCK_DIST2 $16` (`:9-11`, init2:44-46).
- Behavior enum extends the shared set with poses: `BVR_IDL1 0 / BVR_DRWL 1 /
  BVR_ATKL 2 / BVR_DRWH 3 / BVR_ATKH 4 / BVR_THRW 5` (`Moblin_init2.gml:13-19`).
- While `behavior==ATKL||ATKH`: `update_EF11()` then parry-first melee —
  `if(!GOB_sword_collision_2a()) GOB_sword_collision_1a()` (`:14-30`).
- On `timer==0`: DRWH→ATKH, DRWL→ATKL, else 0 (`:34-38`); resets
  `timer=DUR_ATK_STAB $10` (:53).
- **Spear THROW**: only on entering `BVR_ATKH` for v1/v3 with a free GOC slot;
  spawns `Spear` at `_XL=xl+(ver==3)`, `_YT=yt+5`, `hspd=$28*facing` (40=2.5px/f),
  `vspd=$E8` (−24 = −1.5 px/f up) (`:40-52`).
- `DUR_ATK_STAB=$10`, `DUR_ATK_DRAW=$18`; `HSPD_PACE 2`, `HSPD_CHASE $10`,
  `AGRO_DIST $A0` (init2:22-49). SwordHB `xoff 4/8, yoff 9, w14 h1` (:66-74).

**Port** (`enemy_walker.gd`, `_def_for`+`make` "MoblA"): `Kind.MOBLIN`,
`throws_spears=true`, HP 8 / XP 30, palette ORG (`:146-153, 217-218`). Runs the
plain GERU/MOBLIN approach-walk branch (`:312-325`) plus the spear block
(`:350-363`): throws `Projectile.spear` at `xl+(ww|−8), yt+5`, `facing`, when
`|Δx|<128 && counter&127==0`, cooldown `attack_timer=64`. **`fencer` is NOT set
for MoblA** (only `throws_spears`), so Moblin gets no ShieldHB and no melee stab.

**Verdict: MISMATCH (major, ~5).**
1. **No melee attack at all.** GM Moblin's core is high/low draw→stab with a live
   SwordHB (`Moblin_update.gml:14-30`); the port has zero melee — only a thrown
   spear. A cornered Moblin should stab; port one just walks into you.
2. **No shield / no parry.** GM has the full ShieldHB + `GOB_sword_collision_2a`
   parry pipeline; MoblA in port has `fencer=false` → no guard, no stab-parry.
3. **Throw cadence wrong.** GM throws as a *product of the attack FSM* (on the
   ATKH transition, gated by `attack_dist`/version); port throws on a bare
   `counter&127==0` timer with a fixed range 128. Different rhythm and trigger.
4. **Version behavior collapsed.** GM v1 (orange, dist $60) vs v2/v3 (dist $16),
   and only v1/v3 throw; port has a single MoblA (ORG, no ver switch).
5. **Spear velocity unverified.** GM `hspd=$28 (2.5px/f), vspd=$E8 (−1.5 up)`;
   port uses `Projectile.spear` — its speed constants were not confirmed here.

**Fix sketch:** promote MoblA to a real fencer brain (reuse the IrKn DRW→ATK
machine or extend the generic path) with the spear throw wired to the ATKH
transition and gated by version + `attack_dist`; set the ShieldHB and route the
stab through a parry check. Confirm `Projectile.spear` hspd=40 / vspd=−24.

---

## 2. GeruA — Geru (sheet 1) · HP 8 XP 30 · GObjData 1129
## 3. GeruB — Geru (sheet 2 variant) · HP 8 XP 30 · GObjData 1129

GeruA and GeruB run the *same* `Geru_update`; only the sprite sheet differs
(`Geru_init2.gml:17-21` picks `spr_Geru_1x` vs `_2x`). Audited together.

**GM spec** (`Geru_update.gml`, 256 lines):
- 3 versions: v1 orange (Lance, melee), v2 red (Club, melee), v3 blue
  (Mace1 = **projectile**) (`:3-5`). `attack_dist = $40` (v3) else `$18` (`:9-10`).
- v1 has its own attack cadence: behaviors 2 & 5 do parry-first melee
  (`GOB_sword_collision_2a`→`_1a`), stepping behavior 1→…→ resets at 4/≥7,
  `timer=$C` (`:22-46`).
- v2/v3 branch: on `timer==0` step behavior; at behavior 2 do melee (guarded by
  `spells_active&SPL_RFLC` / `items&ITM_SHLD` check), and **v3 throws Mace1**
  from `_XL = xl ± $10/8` at `yt` if in range + free slot, then behavior=0
  (`:48-84`). `timer=5` between phases (:88).
- **PC-sword-vs-shield**: reactive `ShieldHB_idx = LOW + !Input.dHeld` on a
  `rand()&3` gate when the PC presses attack (`:96-100`); then
  `GOB_shield_collision_1a()` — on block, `exit` (`:102-106`).
- Movement: faces PC (`dir_to_pc`), mirrors PC hspd / square-waves when idle,
  halved (`:170-247`). Attack *starts* gated by `counter & _val` where
  `_val=$1F` (v1) / `$3F` (v2/v3) (`:210-236`); orange may pick high (behavior 4)
  on `rand&1 || Input.dHeld`. Despawns below `cam_yb_max+$18` (`:117-121`).

**Port** (`enemy_walker.gd`, `_def_for`+`make` "GeruA"/"GeruB"): `Kind.GERU`,
`fencer=true`, HP 8 / XP 30, palette **ORG**, sprites `spr_Geru_{1,2}{A,B}`
(`:137-145, 215-216`). Runs the generic approach-walk (`:312-325`) + **generic
fencer** stab window (`:368-414`): stab on `|Δx|<40 && counter&63==0`,
`attack_timer=20`, raw blade `Rect2(xl+(ww|−14), yt+10, 14,4)` → direct damage;
shield mirrors PC guard on `counter&7`; sword-vs-shield clank at `:420-428`.

**Verdict: MISMATCH (major, ~6).**
1. **No version variants.** GM has orange-lance / red-club / blue-**Mace1-thrower**;
   port has one ORG melee Geru. Geru **blue's projectile is entirely missing**.
2. **No enemy-stab parry.** GM stab runs `GOB_sword_collision_2a` first (a
   shielding PC parries it, both pushed back); generic port stab is unblockable
   raw damage.
3. **Attack cadence wrong.** GM starts attacks on `counter&$1F` (v1) / `counter&$3F`
   (v2/v3) with `timer=$18`/`$C`/`5` phase timing; port uses `counter&63` →
   `attack_timer=20` fixed. Different windup and rhythm.
4. **Reactive shield model differs.** GM sets `ShieldHB_idx = LOW+!Input.dHeld`
   on a `rand&3` gate only when the PC presses attack (a feint-beatable read);
   port force-mirrors the PC's crouch every 8 frames (`:411-414`) — a different,
   more deterministic guard.
5. **attack_dist mismatch.** GM `$18`(24)/`$40`(64 for blue); port stab range is a
   hardcoded 40 (`:372`).
6. **Movement simplification.** GM's mirror/square-wave-halved approach vs the
   port's binary "walk toward at speed 16 or stop" (`:322-325`).

**Fix sketch:** give Geru a real per-version brain (share the IrKn/Fokka FSM),
add the blue Mace1 projectile throw, gate attack starts on `counter&$1F/$3F`, and
route the stab through the shield-parry check with the GM reactive `ShieldHB_idx`
read.

---

## 4. GoriA — Goriya (boomerang) · HP 8 XP 30 · GObjData 1150

**GM spec** (`Goriya_update.gml`, `Goriya_init2.gml`): pure thrower, no
shield/melee. `attack_dist ATK_DIST $60` (96). Behaviors `IDLE 0 / ATK1 1 (low) /
ATK2 3 (high)` (init2:8-10). On `behavior && !timer` with a free slot and in
range (`inRange(x,view) || |Δx|<attack_dist`): spawn `Boomerang` at
`(xl, yt + $11*(behavior==ATK1))` — LOW throw drops 17px — with `vspd=$F0`
(−16, up) for high else `rand()&$10`; then behavior=0 (`:6-30`).

**Port** (`enemy_walker.gd` `make_thrower(...,"goriya")` + `_brain_update_1` +
`_tick_thrower_attacks`): `thrower_brain`, `throw_kind="boomerang"`,
`attack_dist_px=96` (`:90-92`). Throw at `sy = yt+(17 if low else 0)`,
`p.vspd = 240 if high else randi()&16` (`:593-595`); attack mask 127 for boomerang
v1 (`:579`), windup 24, stance-read high/low mix (`:600-616`); 3-zone
Enemy_update_1 movement (`:557-574`). json `GoriA`: hp8 xp30 ORG dist96 (`:107-120`).

**Verdict: MATCH (minor notes).** Throw offsets (low +17), velocities ($F0=240
high, rand&16 low), range 96, and v1 128-frame window all match. The GM `_YT`
maps `behavior==ATK1` (low)→+17, which the port reproduces. Minor: GM picks
low/high purely from its behavior state; the port adds an explicit stance-read
mix (`_throw_high` from `GameInput.D`) — a reasonable reconstruction of the same
"attack the opposite line" idea but not literally in `Goriya_update`. Palette ORG
matches (init2 comment). No mismatch severe enough to flag.

---

## 5. DairA — Daira (axe) · HP 10 XP 50 · GObjData 1084

**GM spec** (`Daira_update.gml`, `Daira_init2.gml`): axe lizard-man. v1 orange
melee-only (`attack_dist $1E`=30), v2 red also throws (`$37`=55). On `behavior &&
!timer`: behavior++; at behavior 2 do parry-first melee (`GOB_sword_collision_2a`
guarded by RFLC/SHLD → `_1a`) **and** v2 throws `Axe` via `GOC1_create(xl,yt,…)`
if `ocsH3` (fully on-screen) + free slot + in range (`:15-44`); resets behavior at
`3+(ver==1)` else `timer=5` (`:46-53`). Projectile = `Axe` (init2:9-12).

**Port** (`make_thrower(...,"daira")`): `melee_axe=true`,
`attack_dist_px = 55 if v2 else 30`, `throw_kind="axe"` only for v2 (`:93-97`).
`_tick_thrower_attacks`: on window (`counter&63==0`, `|Δx|<attack_dist`, grounded)
`attack_timer=24`; at timer 12 throws the axe (v2) and swings a melee box
`Rect2(xl+(ww|−20), yt+4, 20,16)` (`:596-599`); `_throw_high=false` always
(`:607`). json `DairA`: hp10 xp50 RED axe (`:158-170`).

**Verdict: MATCH (minor, ~2).** Core faithful: v1/v2 range split (30/55), v2-only
throw, melee swing, `Axe` projectile.
1. **Melee is raw damage, no parry.** GM routes it through
   `GOB_sword_collision_2a`→`1a` (a shielding PC parries); port axe box deals
   direct damage. (Shared with the generic-fencer gap.)
2. **Palette single-version.** json is RED only; GM v1 is orange. If a v1 Daira
   spawns it renders red. Minor.
Also unverified: GM throw requires `ocsH3` (whole body on-screen) — port only
checks grounded + range.

**Fix sketch:** route the axe swing through the shield-parry check; add a v1
orange palette; optionally gate the throw on full-on-screen like `ocsH3`.

---

## 6. GumaA — Guma (bolo) · HP 10 XP 50 · GObjData 1164

**GM spec** (`Guma_update.gml`, `Guma_init2.gml`): pacing bolo-lobber.
`if(!g.counter1) vspd=$D0` (jump once per 256 global frames, `:5`). While
`counter<$D8 && !(counter&$1F)`: behavior++, `timer=$F` (`:7-12`). On `timer==1`
+ free slot: spawn `Bolo`, `hspd=(hspd>>1)|(hspd&$80)` (halved), `vspd=$D5`
(`:15-24`). `hspd = counter&$40 ? −8 : +8` (`:27-28`). Faces PC every 16f
(`if!(g.counter1&$F)`, `:64`). **Palette `PI_MOB_RED`** (init2:9).

**Port** (`enemy_caster.gd` GUMA, `_tick_pacer`): hop `vspd=208 ($D0)` on
`_frames&255==0` (`:131-132`); `counter<216 && counter&31==0` → behavior++,
`timer=15` (`:134-136`); `timer==1` → shoot bolo, `hspd=(hspd>>1)|sign`,
`p.vspd=213 ($D5)` (`:137-142`); `hspd=248/8` by `counter&64` (`:150`); re-face
every 16f (`:164-165`). json `GumaA`: hp10 xp50 **ORG** bolo (`:216-227`).

**Verdict: MISMATCH (1, cosmetic-but-real).** Behavior/timers/velocities all
match GM exactly (216=$D8, 15=$F, 208=$D0, 213=$D5). **Palette is wrong:**
`Guma_init2.gml:9` sets `PI_MOB_RED`, but `enemies.json:218` has `"pal":"ORG"`.

**Fix sketch:** change `GumaA.pal` to `"RED"` in enemies.json.

---

## 7. DoomA — Doomknocker (mace) · HP 10 XP 70 · GObjData 1099

**GM spec** (`Doomknocker_update.gml`, `_init2`): pacer with a **returning**
Mace2. `if!(counter&$7F) timer=$10` (`:6`). On `timer==1` + free slot: spawn
`Mace2`, set its `counter=$40` (turnaround timer) (`:8-15`). `hspd = counter&$40
? −8 : +8` (`:18-19`). Jump `if(!g.counter1) vspd=$D0` (`:22`). Faces PC every
frame (`:55`). Projectile `Mace2`, **palette `PI_MOB_BLU`** (init2:6-11).

**Port** (`enemy_caster.gd` DOOMKNOCKER, `_tick_pacer`): `counter&127==0` →
`timer=16`; `timer==1` → shoot mace2, `p._counter=64` (`:144-149`); hop
`vspd=208` on `_frames&255`; `hspd=248/8` by `counter&64`; face PC every frame
(`:164-165`). json `DoomA`: hp10 xp70 **BLU** mace2 (`:326-338`).

**Verdict: MATCH.** Timers (127=$7F, 16=$10), mace turnaround counter 64=$40,
hop, pacing, palette BLU — all faithful. (Mace2 return arc lives in
`projectile.gd` "mace2: out 64f back 128f" — out of Team C scope but consistent.)

---

## 8. FokuA — Fokka walking (flame) · HP 8 XP 50 · GObjData 1111

Note the name collision: **FokuA = Fokkeru** (`Fokkeru_update`), the *walking*
flame bird — distinct from FokkA (Fokka, entry 9). Port disambiguates by
projectile `flame2` (`main.gd:1806-1809`).

**GM spec** (`Fokkeru_update.gml`, `_init2`): walks, faces PC. `counter&$3F==0` +
free slot → spawn `Flame2`, `vspd=$E0` (−32, up), `hspd=$10*facing` (`:19-27`).
On landing (`cs&4`): random `hspd = $4<<(_VAL>1)` (4 or 8), sign from `_VAL&1`,
`vspd = $F0<<(rand&1)` (random low hop) (`:37-48`). Projectile `Flame2`, **palette
`PI_MOB_RED`** (init2:5-10).

**Port** (`enemy_jumper.gd` FOKKERU, `_tick_fokkeru`): `counter&63==0` → shoot
flame2, `vspd=224 ($E0)`, `hspd=16*facing`; on land random `hspd=4<<..`,
`vspd=(240<<(rnd&1))` (`:333-354`). json `FokuA`: hp8 xp50 RED flame2 (`:349-362`).

**Verdict: MATCH.** Throw window ($3F), flame velocities ($E0=224 up,
$10=16 across), random-hop landing all match. Palette RED matches.

---

## 9. FokkA — Fokka flying (sword beam) · HP 10 XP 100 · GObjData 1104

**GM spec** (`Fokka_update.gml`, `Fokka_init2.gml`): bird-knight sword-beam
fencer. Full shared FSM (behavior 1-4). On ATKH/ATKL with `abilities&ABL_SHOT`
(set in init2:126) + free slot: spawn `SwordBeam` at `(xl, yt + $A*(ATKL))`,
behavior=0 (`:24-33`); else parry-first melee (`:35-40`). Draw→stab on `timer==0`,
`timer=DUR_ATK_STAB $10` (`:42-49`). `GOB_shield_collision_1a` block-and-`exit`
(`:58-62`). Jump on `cs&4 && !(rand&$1F)`: `hspd=HSPD_JUMP $18`, `vspd=JUMP_VEL
$C8` (200) (`:139-145`). Grounded pace mirrors PC hspd / square-waves, halved
(`:147-155`). Reactive shield: airborne PC → track height (`pc.yt+5>=yt ? LOW :
HIGH`), grounded → read attack button + `Input.dHeld` (`:126-135`). Attack start
gated `counter & _VAL` where `_VAL=$3F` (v1) / `$1F` (v2 blue) → `timer=DUR_ATK_DRAW
$18` (`:172-186`). SwordHB `xoff8 yoff16 w14 h1` (init2:118-127).

**Port** (`enemy_jumper.gd` FOKKA, `_tick_fokka`): attack FSM (behavior 1/2 draw →
+2 → 3/4 attack, `timer=16`); beam `_shoot(proj, xl, yt+(10 if b==4), facing)`
(`:280-283`); `_stab_hit`; jump on `grounded && rnd&31==0` `hspd=24 vspd=200`
(`:306-309`); pace mirror/square-wave halved (`:311-318`); shield tracks PC
height/inputs (`:301-304`); attack mask `31 if v2 else 63`, `timer=24`
(`:319-324`). json `FokkA`: hp10 xp100 BLU swordbeam_e (`:302-314`).

**Verdict: MATCH (minor, ~2).** FSM, beam, jump ($18/$C8=24/200), attack cadence
(v1 $3F / v2 $1F), draw/stab windows (24/16), reactive shield all faithful.
1. **Stab Y not height-differentiated.** GM high stab hits higher, low stab
   `yt+$A` lower; port `_stab_hit` uses a fixed `yt+10` blade regardless of
   ATKH/ATKL (`:268-271`). The *beam* Y is differentiated (`:281`), the melee
   blade is not.
2. **Internal behavior numbering differs** from GM (port 1=DRWH 2=DRWL 3=ATKH
   4=ATKL vs GM 1=DRWH 2=ATKH 3=DRWL 4=ATKL). Self-consistent, no behavioral
   effect, but a reading trap. Not a true mismatch.

**Fix sketch:** split `_stab_hit` into high vs low blade Y for Fokka (and reuse
for IrKn/Stalfos) so the stance-read attack can be dodged by height.

---

## 10. IrKnA — Iron Knuckle (RED@2 / BLU@3) · HP 16 XP 100 · GObjData 1169

**GM spec** (`IronKnuckle_update.gml` 644 lines, `_init2`,
`_update_ShieldHB_idx`): the signature duelist. Shared DRW→ATK FSM; BLU (v3) /
Rebonack have `abilities&ABL_SHOT` and fire a `SwordBeam` on ATK (else melee,
`:31-53`). Shield ALWAYS up (`ShieldHB_idx=LOW` init, never 0). `GOB_shield_collision_1a`
block-`exit` (`:71-76`). **Revenge flurry**: as hit-stun ends (`stun_timer==2`)
`attack_tokens = $4|(rand&3)` = 4-7 quick attacks (`:145`). Aggro band
`inRange(yt-pc.yt, _MIN,_MAX)` with mod defaults `_MIN=-7 _MAX=47`
(`:150-156`); `ATTACK_DIST=$1C`(28) or `$60`(96 for beam) (`:159-311`, per
`mod_IronKnuckle_AggroAI` 0-3). Reactive `ShieldHB_idx` — ShieldAI 0: off-row
track PC height (`pc.yt+$A>=yt ? LOW:HIGH`), same-row read attack button with a
`rand & ($3>>ver==1)` gate (v1 ~50%, v2/3 ~75%) (`_update_ShieldHB_idx:9-23`).
Duel dance mirrors PC hspd / square-waves halved (`:318-345`). Sentry pace
`DUR_PACE $50`, turn on stand leg. Attack start (AttackAI 0): `!(counter&$3F)` or
spend a token; 1/16 → `counter=$20` sooner (`:370-395`). Windup `DUR_ATK_DRAW $18`.

**Port** (`enemy_walker.gd` `_brain_irkn` + `_irkn_shield`, `make`/`_def_for`
"IrKnA"): `irkn_brain`, `fencer`, `attack_dist_px=28`, `_irkn_beam = ver==3`,
`shield_idx=1` always, HP 16 / XP 100, palette by version ORG/RED/BLU
(`:163-232`). Ports AggroAI **case 3** and ShieldAI **case 0**: aggro band
`dy in [-7,47]`, `atk_dist = 96 if beam else 28` (`:657-667`); revenge tokens
`4|(randi&3)` read before `vitals_tick` (`:263-264`); beam vs melee split with
`Projectile.pool_free` (`:630-643`); duel dance mirror/square-wave halved
(`:675-682`); attack start `counter&63`, 1/16→`counter=32`; windup 24; sentry
pace `DUR_PACE 80` (`:701-712`); reactive shield tracks height / reads attack
button with `randi & (1 if v1 else 3)` (`:718-722`).

**Verdict: MATCH (minor / config, ~2).** The most faithful of the twelve —
FSM, revenge flurry, aggro band, attack-dist beam split, reactive shield gate,
attack cadence, sentry pace all present and constant-exact.
1. **Melee stab Y not height-split (same as Fokka):** `_brain_irkn` uses
   `yt+(2 if ATKH else 12)` blade (`:640`) — actually this one *is* differentiated,
   good. No issue.
2. **`GOB_sword_collision_2a` parry not modeled:** the melee blade
   (`:641-643`) deals direct damage; GM IrKn melee still goes through the
   parry-first path (`IronKnuckle_update.gml:47-52`). A shielding PC can't parry
   an IrKn stab in the port. (Low severity — IrKn shield-vs-PC is the star
   mechanic and that IS ported.)
3. **Mod-default assumption (UNVERIFIED):** the port hardcodes AggroAI case 3 +
   ShieldAI case 0. Whether the GM ships with `mod_IronKnuckle_AggroAI==3` /
   `ShieldAI==0` as the *shipped* defaults was not confirmed against the mod-flag
   init — if the shipped default is AggroAI 0, the aggro qualification differs
   (OG uses `goDist1()` byte-math, not `abs(x-pc.x)`).

**Fix sketch:** confirm the shipped `mod_IronKnuckle_*` defaults against the
globals init; route the IrKn melee stab through a PC-shield parry check for
completeness.

---

## 11. MagoA — Mago (flame caster) · HP 6 XP 50 · GObjData 1196

**GM spec** (`Mago_update.gml`, `Mago_init2.gml`): teleporting flame mage,
`counter` counts DOWN. `$FF-$E0` fade-in (`update_EF11` on `counter&1`);
`$DF-$C0` solid + body-collide, **cast at `counter==ATK_CUE-2` (ATK_CUE=$D2 →
$D0=208)**: spawn `Flame1`, OG path `_YY=yt+hh-$10`, `hspd=$C*facing` (12)
(`:59-96`, OG block :263-276); `$BF-$A0` fade-out; `$9F-$00` gone, **teleport at
`counter==0`** to `_x = g.view_xl_og + rand() + ww_` (`:116-125`, OG :299-303) —
i.e. within the NES view page (≈ `pc.x-128 .. pc.x+127`). **Palette
`PI_MOB_ORG`** (`Mago_init2.gml:4`).

**Port** (`enemy_caster.gd` MAGO, `_tick_mago`, `is_solid_phase`): `counter`
down; cast at `counter==208` `Flame1` at `(xl+8*facing, yt+hh-16)`, `hspd=12*facing`
(`:172-178`); solid phase `192..223` (`:93-94`); teleport at `counter==0` →
`xl = clampi(player.xl-240 + (randi&255) + 8, …)`, `counter=255` (`:181-183`);
fade-blink draw (`:219-224`). json `MagoA`: hp6 xp50 **RED** flame1 (`:279-291`).

**Verdict: MISMATCH (~2).**
1. **Teleport X distribution is biased/wrong.** GM lands in
   `view_xl_og + rand()` ≈ `pc.x−128 .. pc.x+127` (centered on the PC). Port uses
   `pc.xl−240 + rand(0..255) + 8` = `pc.x−232 .. pc.x+23` — shifted ~112px LEFT
   of the GM window, so Mago reappears biased to the player's left instead of
   centered. (`:182` vs `Mago_update.gml:120`.)
2. **Palette wrong.** `Mago_init2.gml:4` = `PI_MOB_ORG`; `enemies.json:288` =
   `"pal":"RED"`.
Cast timing (208=$D0), solid window ($C0-$DF=192-223), flame hspd 12, spawn Y
(`yt+hh-16`) all match.

**Fix sketch:** change the teleport target to `clamp(view_xl_og + randi()&255 +
ww, …)` (use the actual `view_xl_og` = `clamp(pc.x-128, …)`), and set `MagoA.pal`
to `"ORG"`.

---

## 12. WizaA — Wizzrobe (teleport; SoundWave) · HP 6 XP 50 · GObjData 1324

**GM spec** (`Wizard_update.gml`, `Wizard_init2`): teleporting wizzrobe,
`counter` down; `behavior` flags solid-state for the SoundWave. `$FF-$C0`
fade-in (`update_EF11` on `counter&1`), then `exit` (`:11-17`). **Cast at
`counter==$B0` (176)** if `!ocs` + free slot: spawn `SoundWave` at
`_XX = xl+$D` (facing R) / `xl-$6` (L), `_YY=yt+$10`, set its `counter=1+!facing`
(`:22-37`). `counter&$80` ($BF-80): `behavior=1` (solid), body-collide
(`:41-48`). `$7F-$40` fade-out. `<$40`: **teleport**, per
`mod_Wizard_TELEPORT_AREA`: **case 0 (OG)** = map-page-1 only
(`_xl=rand(); if>=$E0 halve; +=$100`) (`:57-90`). SoundWave is unblockable
(shield can't stop it; REFLECT returns it). **Palette `PI_MOB_RED`**
(`Wizard_init2.gml:4`).

**Port** (`enemy_caster.gd` WIZARD, `_tick_wizard`, `is_solid_phase`): `counter`
down; return while `counter>=192` (`:192-193`); cast at `counter==176` `SoundWave`
at `sx = xl+13 / xl-6`, `yt+16` (`:194-196`); `counter&128 → behavior=1` (`:197-198`);
teleport `counter<64` → `x = pc.xl-240 + rand&255 + 64`, clamp,
`prevent_spawn_in_pc` (+48 if within 24px), `counter=255` (`:199-206`); solid
phase `(counter&128)!=0 && counter<192` (`:95-96`). json `WizaA`: hp6 xp50 **PUR**
soundwave (`:253-265`). SoundWave unblockable + REFLECT handled in `projectile.gd`
(`:17,101,212-219`).

**Verdict: MISMATCH (~2).**
1. **Palette wrong.** `Wizard_init2.gml:4` = `PI_MOB_RED`; `enemies.json:255`
   = `"pal":"PUR"`.
2. **Teleport-area model differs (config / likely intentional mod).** GM shipped
   default is `mod_Wizard_TELEPORT_AREA` **case 0** = wizards teleport only inside
   map page 1 (`Wizard_update.gml:62-70`). Port implements a PC-relative teleport
   (`pc.x−240 .. pc.x+79` + `prevent_spawn_in_pc`) — this matches GM **case 1**,
   not case 0. UNVERIFIED whether the port intends the mod; flagging as a
   behavior difference to confirm against the shipped mod-flag default.
Cast frame (176=$B0), spawn offsets (+$D/−6, yt+$10), solid window (`counter&128
&& <192`), unblockable/reflect SoundWave all match.

**Fix sketch:** set `WizaA.pal` to `"RED"`; decide whether OG page-1-locked
teleport (case 0) or the PC-relative mod (case 1) is intended, and align — the
port currently silently ships the mod.

---

## Summary table

| # | Enemy | Verdict | Mismatches | Severity |
|---|-------|---------|-----------|----------|
| 1 | MoblA Moblin | **MISMATCH** | ~5 | **HIGH** — no melee, no shield, no ver/throw variants |
| 2 | GeruA Geru | **MISMATCH** | ~6 | **HIGH** — generic stub, no blue Mace1, no parry/ver |
| 3 | GeruB Geru | **MISMATCH** | ~6 | **HIGH** — same as GeruA (shared brain) |
| 4 | GoriA Goriya | MATCH | 0 (minor notes) | low |
| 5 | DairA Daira | MATCH | ~2 | low — no parry, single palette |
| 6 | GumaA Guma | MISMATCH | 1 | **MED** — palette ORG≠RED (behavior exact) |
| 7 | DoomA Doomknocker | MATCH | 0 | none |
| 8 | FokuA Fokkeru | MATCH | 0 | none |
| 9 | FokkA Fokka | MATCH | ~2 | low — flat stab Y, internal enum reorder |
| 10 | IrKnA Iron Knuckle | MATCH | ~2 | low/config — no melee parry, mod-default assumption |
| 11 | MagoA Mago | MISMATCH | ~2 | **MED** — teleport biased left, palette ORG≠RED |
| 12 | WizaA Wizzrobe | MISMATCH | ~2 | **MED** — palette RED≠PUR, teleport-area = mod not OG |

## Highest-impact fixes (priority order)

1. **Rebuild Moblin (MoblA) and Geru (GeruA/GeruB) as real fencers.** Both are
   currently the generic approach-walk + crude stab stub: Moblin has no melee or
   shield at all; Geru has no version variants and Geru-blue's **Mace1
   projectile is entirely missing**. These are two of the game's signature
   duelists and are the weakest ports in the set. Reuse the already-faithful
   IrKn/Fokka DRW→ATK + reactive-ShieldHB machinery.
2. **Fix three wrong palettes** (data-only, one-line each): `GumaA` ORG→RED,
   `MagoA` RED→ORG, `WizaA` PUR→RED — each contradicts its `*_init2.gml`
   `GO_init_palidx`.
3. **Fix Mago's teleport window** — port lands the mage ~112px left of the GM
   window (`pc.x−240+rand` vs GM `view_xl_og+rand`), making it reappear biased
   away from the player.
4. **Add the enemy-stab PARRY path** to the generic fencers (Geru/Moblin/Daira)
   and IrKn melee: GM runs `GOB_sword_collision_2a` first so a correctly-timed
   PC shield parries the stab (pushback, no damage); the port stabs are currently
   unblockable raw damage.
5. **Resolve the Wizzrobe/IronKnuckle mod-default questions** — confirm the
   shipped `mod_Wizard_TELEPORT_AREA` (port ships case 1, OG is case 0) and
   `mod_IronKnuckle_AggroAI/ShieldAI` defaults so the port's hardcoded choices
   match what GM actually ships.

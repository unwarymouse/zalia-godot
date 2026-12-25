# Carock ATK_2 / ATK_3 — Research (unported mechanics)

**Size estimate: L (large).**
Not because ATK_2/ATK_3 are individually huge, but because they are gated on
`ver==2` (the PENDANT/NECKLACE Carock), and the current `boss_carock.gd` is a
*simplified stand-in* — it does not implement the real Carock sub-state FSM even
for the base attack. A faithful port means rebuilding Carock as a proper
sub-state machine (ATK_1A/B/C/D + ATK_2A/B + ATK_3A/B), adding a `ver` axis, a
telegraphed-column flame system (`dg_Attack3`), a descending flame-wall sweep,
the SPRITE_FORWARD pose, and the canonical reflect-only damage gate.

---

## 0. Scope-defining finding (read first)

**ATK_2 and ATK_3 belong to `ver==2` Carock only — the "PENDANT / NECKLACE"
overworld boss, NOT the Palace-4 boss.**

- Every branch that runs ATK_2/ATK_3 is guarded by `ver==2`:
  - Selection into ATK_2/ATK_3: `Carock_update.gml:212-215`
    `if (ver==2 && (g.mod_CAROCK_ATK_2 || g.mod_CAROCK_ATK_3) && !attack_timer && hp<(g.dl_HP[|HP_IDX]>>1))`
  - ATK_3 column decrement/spawn head: `Carock_update.gml:53-54` `if (ver==2 && g.mod_CAROCK_ATK_3)`
  - ATK_3 column telegraph draw: `Carock_draw.gml:7-8` `if (ver==2 && g.mod_CAROCK_ATK_3)`
  - `Carock_init2.gml:3` comment: `//ver=1: Normal, ver=2: PENDANT Carock`
- The two spawns (`data_spawn` arg 3 = version, confirmed `data_spawn.gml:11-13`):
  - **Palace 4 = ver 1** (Normal): `rm_data_init_Palc_D.gml:578` and `:601`
    `data_spawn(rm+STR_PRIO,Carock01,$1, ...) // Carock 1`
  - **East Hyrule room `$51` = ver 2** (PENDANT, guards the NECKLACE item):
    `rm_data_init_East_A.gml:2883` `data_spawn(rm+STR_PRIO,Carock01,$2, x3,y3, STR_Arena...) // Carock 2`
    (arena palette override `PAL_MOB_SET3` at `:2875-2877`, comment: *"So Carock's
    outline color is dark red instead of black"*).

**Both spawns are already present in the port data:** `godot/data/spawns.json`
- `EastA_077` → room `_EastA_51`, `"obj":"Carock01","ver":2,"x":496,"y":384,"arena_x":512` (line ~5393)
- PalcD → `"obj":"Carock01","ver":1,"x":904,"y":160,"arena_x":392` (line ~23428)

But `main.gd:2339-2348` constructs `BossCarock.new()` **without passing `ver`**,
and `boss_carock.gd` has no `ver` concept at all. So the ver-2 encounter in
`_EastA_51`, if reached, currently runs the same simplified behavior as Palace 4
and never triggers ATK_2/ATK_3. **The premise "the shipped Palace boss uses
attacks the port lacks" is inaccurate: the Palace-4 (ver-1) Carock never uses
ATK_2/ATK_3. The gap is the ver-2 East_A boss.**

---

## 1. Full Carock lifecycle & attack FSM

Lifecycle scripts (ZALiA-src/scripts, mirrored in extracted/code as `gml_Script_Carock_*`):
`Carock_init2` (create), `Carock_update` (step), `Carock_update_1` (pick new x),
`Carock_update_2` (ver-2 death drift), `Carock_udp` (draw-property/pose select),
`Carock_draw` (sprite + ATK_3 telegraph), `Carock_set_Attack2x` (ATK_2 sweep
origin), `Carock_end` (frees `dg_Attack3`).

### 1.1 Frame head (every step) — `Carock_update.gml`
1. `Boss_update_1()` (`:5`) — battle start/end/qualify. Returns false until the
   camera locks onto the arena (`Boss_update_start.gml`), which also sets
   `start_timer` per boss. **Carock start_timer = `$40` = 64** (`Boss_update_start.gml:31`;
   matches port `director.start_timer = 64`, `boss_carock.gd:25`).
2. `Boss_HPBar_udp()` (`:21`).
3. `Boss_update_4()` (`:25`) — arena gate handshake; blocks until gates open.
4. `start_timer` intro delay countdown (`:34-38`).
5. `Boss_update_5()` (`:44`) — sets pending death if state left NORMAL.
6. `behavior = 0` (`:45`) then `facing_dir = dir_to_pc(id)` (`:46`).
   `dir_to_pc` = `+1` if PC left of `xl` else `-1` (`dir_to_pc.gml:5-6`).
7. **ver-2 ATK_3 column engine** (`:53-74`) — see §1.5.
8. `attack_timer--` if nonzero (`:81-82`); `sub_state_timer--` if nonzero (`:87-88`).
9. `switch(sub_state)` — the sub-state machine.

### 1.2 Sub-states — enumerated in `Carock_init2.gml:126-138`
```
sub_state_ATTACK_1A = 1  // Fade in
sub_state_ATTACK_1B = 2  // Shoot SoundWave (base attack)
sub_state_ATTACK_1C = 3  // Fade out
sub_state_ATTACK_1D = 4  // Find/set new x  (+ decide ATK_2 / ATK_3)
sub_state_ATTACK_2A = 5  // Atk 2 (flame-wall sweep)
sub_state_ATTACK_2B = 6  // Delay after atk 2
sub_state_ATTACK_3A = 7  // Atk 3 (telegraphed ground-flame columns)
sub_state_ATTACK_3B = 8  // Delay after atk 3
sub_state       = sub_state_ATTACK_1A
sub_state_timer = DURATION1   // $10 = 16
```
Durations (`Carock_init2.gml:104-123`), all verbatim:
```
DURATION1 = $10 (16)   // fade / vuln window / generic step
DURATION2 = $20 (32)   // post-ATK2 recovery (ATK_2B)
DURATION3 = $D0 (208)  // ATK_2A total duration (== Attack2_CUE0)
DURATION4 = $20 (32)
DURATION5 = DURATION4+DURATION4 = $40 (64)
DURATION6 = $05 (5)    // extra vuln time (mod_Carock_VulnDur), wider arena
DURATION7 = $13F (319) // min attack_timer between special attacks (ver-2)
DURATION8 = $FF (255)  // random add to attack_timer
attack_timer = DURATION7 + irandom(DURATION8)  // 319..574 frames
```

### 1.3 Base attack (ATK_1) — the only thing the port approximates
- **1A Fade in** (`:95-107`): hold `sub_state_timer` frames; `update_EF11()` on
  odd frames (flicker). Then `sub_state_timer = DURATION1` (`+DURATION6` if
  `g.mod_Carock_VulnDur`, `:105`) — **this is Carock's vulnerability window** — go 1B.
- **1B Shoot** (`:118-177`): at `sub_state_timer==$08` (8) with no current
  collision (`!ocs`) and a free projectile slot (`avail_uidx_goc(MAX_GOC1)!=UIDX_NULL`),
  spawn the base projectile:
  - `projectile_OBJ = SoundWave`, `projectile_VER = 1` (`Carock_init2.gml:46-49`).
    (A ver-2 low-HP Fireball1 substitution exists at `:128-140` but is wrapped in
    `if (0)` — **disabled**, do not port.)
  - Spawn offset: `_DIST = $0D + (!!facing_dir)` = 13 or 14; `_XL = x + _DIST*facing_dir - $04` (`:148-150`).
  - Vertical: 50% chance `_YT = yb-$20` (high) if PC is far (`abs(x-pc.x) > $A<<3` = 80px),
    else `_YT = yb-$10` (`:153-156`).
  - `GOC1_create(_XL,_YT, facing_dir, SoundWave, 1, id)`; the wave's `counter = 3 + !facing_dir` (`:158-161`).
  - `behavior = 1` (`:165`) — **only frame Carock is a valid reflect target** (see §2).
  - Body-collision with PC each frame (`GOB_body_collide_pc_body_1a`, `enemy_collide_pc_body`, `:167-169`).
- **1C Fade out** (`:188-197`): hold `DURATION1`, flicker on odd frames → 1D.
- **1D Pick next** (`:208-270`): when timer hits 0:
  - **ver-2 special-attack gate** (`:212-215`): `ver==2 && (mod_CAROCK_ATK_2||mod_CAROCK_ATK_3) && !attack_timer && hp < HP>>1`.
    - 50% (`irandom(1)`) **AND** `mod_CAROCK_ATK_3` → set up ATK_3 (see §1.5), `sub_state_timer=Attack3_DURATION0 ($100)`, go 3A (`:217-253`).
    - else → **ATK_2**: `sub_state_timer = DURATION3 ($D0)`, go 2A (`:255-260`).
  - otherwise → `Carock_update_1()` teleport, `stun_timer=0`, `sub_state_timer=DURATION1`, go 1A (`:264-269`).

**Teleport target** — `Carock_update_1.gml`: `_x = arena_xl + ww_ + irandom(arena_w-ww)`;
if within `ww_ + pc.ww_ + $14`(20) pad of PC, push to opposite side (`:9-16`). `set_xy(id,_x,y)`.

### 1.4 ATK_2 — descending flame-wall sweep (ver-2)
**Constants** (`Carock_init2.gml:52-68`), with the source's own worked arithmetic
(arena_w assumed `$1C0`=448px=56 tiles for the ver-2 East arena):
```
Attack2_PROJECTILE = Flame1
Attack2_DURATION1  = $FF (255)   // (cooldown, informational)
Attack2_SPACING    = $04<<3 = $20 (32 px)
Attack2_xl         = arena_xl                     // reset by Carock_set_Attack2x()
Attack2_YT (ver2)  = ((viewYT()>>3)+$03)<<3       // 3 tiles below view top (:57)
Attack2_TIMING     = $01<<3 = $08 (8)
Attack2_CUE0 = $D0 (208)
Attack2_CUE1 = $D0-$38 = $98 (152)
Attack2_CUE2 = $98 - ((arena_w div $20)*8) = $98-$70 = $28 (40)   // arena_w=$1C0
Attack2_CUE3 = $28-$18 = $10 (16)
Attack2_CUE4 = $00 (0)
Attack2_CUE5 = min($98+$18,$D0) = $B0 (176)
Attack2_dir  = sign_(irandom(1))  // +1 / -1 : sweep left→right or right→left
```
`Carock_set_Attack2x.gml`: `Attack2_xl = arena_xl + ((arena_w-8) * (!!Attack2_dir))`
then `+= (irandom((Attack2_SPACING>>3)-1)<<3) * -Attack2_dir` (jitter 0..24px inward).
So the sweep starts at one arena edge and steps inward.

**2A behavior** (`Carock_update.gml:280-329`) — countdown from `DURATION3 ($D0)`:
- Carock pinned to arena center high slot: `set_xy(id, arena_x, Attack2_YT+hh_)`; `stun_timer=0` (`:283-284`).
- Flicker within cue windows via `update_EF11()` (`:287-294`).
- **Flame spawn** (`:298-315`): when `sub_state_timer <= Attack2_CUE1 ($98)` **and**
  `!(sub_state_timer & (Attack2_TIMING-1=7))` → every 8 frames. Guarded by
  `wINwAll(Attack2_xl,8, arena_xl,arena_w)` (inside arena) and a free slot. Each spawn:
  `GOC1_create(Attack2_xl, Attack2_YT, facing_dir, Flame1, -1, id)` with
  `hspd=0; vspd=0; float_tmr=$20 (32); timer -= float_tmr` (`:304-311`).
  Then `Attack2_xl += Attack2_SPACING * -Attack2_dir` (`:314`) — walks the spawn
  point across the arena. Net effect: a **row of Flame1 hovering at the top of the
  arena, spawned column-by-column across its width, that then descends** (see Flame1 §1.6).
- On timer 0 (`:321-328`): re-roll `Attack2_dir`, `Carock_set_Attack2x()`, drop
  Carock back to atk1 y (`set_xy(id, x, spawn_yt+sprite_index_yoff)`),
  `sub_state_timer=DURATION2 ($20)`, go 2B.
- **2B** (`:340-349`): recovery; on 0 → `Carock_update_1()` teleport,
  `attack_timer = DURATION7+irandom(DURATION8)`, `sub_state_timer=DURATION1`, go 1A.

### 1.5 ATK_3 — telegraphed ground-flame columns (ver-2)
**Constants** (`Carock_init2.gml:73-101`):
```
Attack3_PROJECTILE = Flame1
Attack3_Y          = GROUND_Y - 8
Attack3_DURATION0  = $100 (256)   // ATK_3A total
Attack3_DURATION1  = $A0  (160)   // ATK_3B recovery / base column delay
Attack3_DURATION2  = $18  (24)
Attack3_CUE0 = $10 (16)
Attack3_CUE1 = DURATION0-$20 = $E0 (224)
Attack3_CUE2 = CUE0+DURATION2 = $28 (40)
Attack3_CUE3 = CUE1-DURATION2 = $C8 (200)
Attack3_CUE4 = DURATION0-$10 = $F0 (240)
FlameSmall_SPRITE   = spr_Flame_Small_1a
FlameSmall_SPRITE_Y = GROUND_Y - (height/2)   // 8x8 sprite ⇒ GROUND_Y-4
```
**Column x table** `dg_Attack3` (grid 14 wide × 3 tall), built `:93-101`.
Traced (`arena_xl`-relative, `+4` centering, pairs 8px apart):
```
pair0: xl+44,  xl+52
pair1: xl+100, xl+108
pair2: xl+156, xl+164
pair3: xl+212, xl+220
pair4: xl+268, xl+276
pair5: xl+324, xl+332
pair6: xl+380, xl+388
```
Row 0 = x position; rows 1,2 = per-column timers.

**Setup at selection** (`Carock_update.gml:217-253`): pick a random even
`_IDX = irandom((count>>1)-1)<<1` → the pair `(_IDX, _IDX+1)` is the **guaranteed
safe gap** (never spawns). Every other column's timer (row 1) =
`Attack3_DURATION1 ($A0) + _dur`, where `_dur += irandom(8)+4` per shuffled column
→ **staggered eruption order** across columns. `sub_state_timer=$100`, go 3A.

**Column engine** (runs at update head, `:53-74`; identical gate in draw):
`if (sub_state != ATTACK_3A || sub_state_timer <= Attack3_CUE4 ($F0=240))`.
Since 3A starts at 256, columns begin ~16 frames in. For each column with a live
timer: `dg[#_i,1]--`; when it hits 0, spawn a **real** `Flame1`:
`GOC1_create(dg[#_i,0]-4, Attack3_Y-8, facing_dir, Flame1, -1, id)` with `hspd=0;vspd=0` (`:67-71`).
**Telegraph draw** (`Carock_draw.gml:13-23`): while a column timer is nonzero, draw
`spr_Flame_Small_1a` at the column x / `FlameSmall_SPRITE_Y` when
`timer<=$20 (32)` or `timer&$1` (blink), palette `PI_MOB_ORG`, xscale `sign_(timer&$4)`.
Net effect: **small flames blink at ground level to warn, then full Flame1 pillars
erupt in a staggered subset of columns, leaving one safe 2-column gap.**

**3A pose/pin** (`:359-383`): Carock pinned center (`set_xy(id, arena_x, Attack2_YT+hh_)`),
flicker within CUE0..CUE1 windows. On 0: drop to atk1 y (`set_xlyt(id, xl, spawn_yt)`),
`sub_state_timer=Attack3_DURATION1 ($A0)`, go 3B.
**3B** (`:394-403`): recovery; on 0 → teleport, reset `attack_timer`, go 1A.

### 1.6 Projectiles spawned
- **SoundWave** (object id via `objects/SoundWave.object.gmx`, sprite `spr_SoundWave1`,
  parent `ProjectileHostile`). `update_SoundWave.gml` — reflect-aware (§2). Base ATK_1 only.
- **Flame1** (`objects/Flame1.object.gmx`, sprite `spr_Flame1` 8×16, `xorig 4,yorig 8`,
  parent `ProjectileHostile`). `init_Flame1.gml`: `timer=$FF`, `vspd_adj=1` (gravity
  1/16 px/f² accumulation), `float_tmr=0`, fade cues `FADE_CUE1=$50, FADE_CUE2=$38, FADE_CUE3=$1C`.
  `update_Flame1.gml`: while `timer`, horizontal decay of `hspd` every 8 frames (`:18-24`),
  floor clip via `collisionProjCS` (`:26-31`), and **`float_tmr` (set to 32 by ATK_2)
  suspends vertical fall** (`:33-37`) — the ATK_2 flames hover then drop.
  `Projectile_update_3a` applies `vspd=(vspd+vspd_adj)&$FF` then moves. Pure hostile
  fire — **no reflect handling; cannot damage Carock.**
- **spr_Flame_Small_1a** (8×8) — telegraph-only sprite for ATK_3 (drawn, not an object).

### 1.7 Poses / SPRITE_FORWARD — `Carock_udp.gml`
```
SPRITE_IDLE    = spr_Carock_1a         (init2:29)
SPRITE_ATTACK  = spr_Carock_1b         (init2:30)
SPRITE_FORWARD = spr_Carock_2a_1_v2_WRB (init2:31)  // alt spr_Carock_2a_WRB commented :32
```
- Default: IDLE during 1A, else ATTACK (`:7-9`).
- **ATK_2 pose ladder** (ver-2, `:13-49`), by `sub_state_timer` (counts down from 208):
  `>= $B0`(176): xScale=Attack2_dir, IDLE (wind-up) →
  `<= $98`(152): xScale=Attack2_dir, ATTACK (spawning) →
  `< $73`: **xScale=1, SPRITE_FORWARD** (facing the screen — the "conductor" pose) →
  `< $4D`: xScale=-Attack2_dir, ATTACK →
  `< $28`(40): xScale=-Attack2_dir, IDLE (wind-down).
- **ATK_3 pose** (ver-2, `:53-58`): always `xScale=1; SPRITE_FORWARD`.
- **ver-2 death** (`:65-73`): during `state_EXPLODE` / early pending-death, `xScale=1; SPRITE_FORWARD`.
  (`Carock_update_2.gml` drifts Carock to center and blinks him out during the explode delay.)

So `spr_Carock_2a_1_v2_WRB` (SPRITE_FORWARD) draws **only in ver-2**, during the mid
of ATK_2, all of ATK_3, and the ver-2 death animation.

---

## 2. REFLECT interaction & damage gate

Canonically Carock is hurt **only by his own SoundWave reflected back onto him.**
`update_SoundWave.gml:6-35`:
```
if (reflected && source_inst exists && source_inst.hp
 && source_inst.state == state_NORMAL && source_inst.behavior)
{
    // both bodies' hitboxes refreshed, then rect-overlap test
    if (rectInRect(BodyHB..., source_inst.BodyHB...)) {
        state = state_EXPLODE; disintegrate_counter = $F2;
        with(source_inst) {
            _DAMAGE = 2;                 // is_ancestor_(object_index, Carock01, WizaA)
            damage_gob(id, _DAMAGE, true);
            if (is_ancestor(object_index, Carock01)) Boss_update_5(); // -> pending death
        }
    }
}
```
Key gates:
- `reflected` must be set (the wave was bounced by the player's shield/REFLECT).
- `source_inst.behavior` must be truthy — Carock sets `behavior=0` every frame
  (`Carock_update.gml:45`) and `behavior=1` only during ATK_1B shoot (`:165`).
  **So Carock is only a valid reflect target during his own base-attack shoot window.**
- Damage per reflected hit = **2**; `set_vitals` HP in port = 300 (GM `g.dl_HP[|HP_IDX]`,
  `+$02` XP index in quest 2, `Carock_init2.gml:147-151`).

**ATK_2/ATK_3 implications:** their projectiles are `Flame1`, a `ProjectileHostile`
with no reflect branch (`update_Flame1.gml`). Reflecting them does nothing; they
are pure damage hazards to the player. **ATK_2/ATK_3 do not add or change any
damage path to Carock — the only way to hurt him remains the reflected SoundWave
from ATK_1.** During ATK_2/ATK_3 he is at arena center with `behavior==0`, i.e.
**invulnerable** even to a reflected wave.

> Open item: the current port lets the **sword** damage Carock in a vuln window
> (`boss_carock.gd:101-104`). That path is non-canonical — GM Carock's only
> `damage_gob` call is the reflected wave. Confirm his react/hittable mask before
> deciding whether sword should ever connect (see §5).

---

## 3. Spawn reality & what the boss frame already handles

- **ver-1 (Palace 4):** room `Palc_D`, `data_spawn(...Carock01,$1, $71<<3,y3, Arena_x=clm3<<3)`
  (`rm_data_init_Palc_D.gml:578`; alt layout `:601`). Row extras in that palace add a
  CrystalHolder (`CrHoA`) and infinite magic-jar respawners (`Myu_A`) for the fight
  (`:534-536`). Port data: PalcD entry `ver:1, arena_x:392`.
- **ver-2 (PENDANT/NECKLACE):** East Hyrule room `$51`, `data_spawn(...Carock01,$2, x3,y3, Arena_x=x4)`
  (`rm_data_init_East_A.gml:2883`), arena mob-palette override `PAL_MOB_SET3` (`:2875-2877`).
  Port data: `EastA_077` → `_EastA_51`, `ver:2, x:496, y:384, arena_x:512`.
- **Boss frame already ported** (`boss_director.gd`): WAITING→SEALING (camera pin +
  ArenaGate + `pc_lock`) → INTRO (`start_timer`, Carock=64) → DUEL (`frame_gate`,
  `boss_director.gd:30-70`), HP bar (`draw_hp_bar`, `:138`), and `boss_death_tick`
  in `boss_carock.gd:48`. `main.gd:2347` passes `director.arena_x`. These are
  version-agnostic and stay.
- **What must change:** `main.gd:2339-2348` does **not** pass `ver` to `BossCarock`,
  and `boss_carock.gd` has no `ver`, no sub-state FSM, no ATK_2/ATK_3, no
  SPRITE_FORWARD, no `Attack2_YT`/`arena_w`-derived cue timing, no `dg_Attack3`.

---

## 4. Mod flags — `init_mod_control_props.gml`

Each flag is written twice (OG value then override); **the second assignment wins**:
```
:475  mod_Carock_VulnDur = 0;  // OG
:476  mod_Carock_VulnDur = 1;  // ACTIVE: +DURATION6 ($5) vuln frames for wide arena
:478  mod_CAROCK_ATK_2   = 0;  // OG (off)
:479  mod_CAROCK_ATK_2   = 1;  // ACTIVE
:481  mod_CAROCK_ATK_3   = 0;  // OG (off)
:482  mod_CAROCK_ATK_3   = 1;  // ACTIVE
```
So shipped: `mod_CAROCK_ATK_2 = mod_CAROCK_ATK_3 = mod_Carock_VulnDur = 1`.

Branch sites:
- `mod_Carock_VulnDur`: `Carock_update.gml:105` (adds `DURATION6=$5` to the 1A→1B vuln window).
- `mod_CAROCK_ATK_2`: selection `Carock_update.gml:213`; pose ladder `Carock_udp.gml:13`.
- `mod_CAROCK_ATK_3`: selection `Carock_update.gml:217`; column engine `Carock_update.gml:53`;
  telegraph draw `Carock_draw.gml:8`; (selection also `:212-213` combined).

Because these mods ship as `1`, the port should treat them as **always on for ver-2**
(hard-code true, or expose as constants). They have no effect on ver-1.

---

## 5. Gap table — GM vs current `boss_carock.gd`

| Aspect | GM (ver-2 Carock) | Port `boss_carock.gd` | Gap |
|---|---|---|---|
| Version axis | ver 1 / ver 2 (`init2:3,11`) | none — single class | Add `ver`; `main.gd:2339-2348` must pass `s.ver` |
| Attack structure | 8 sub-states (`update:91-404`) | ad-hoc `visible_timer/hidden_timer` teleport loop (`:58-110`) | Rebuild as sub-state FSM |
| Base projectile | SoundWave, reflect-only damage (`update:158`, `update_SoundWave`) | `Projectile.spear` w/ small-flame tex, `hspd=32*facing` (`:81-93`) | Wrong object & damage model |
| Damage gate | reflected SoundWave only, dmg 2, during `behavior==1` (`update_SoundWave:6-33`) | sword in vuln window `visible_timer>100` (`:101-104`) | Non-canonical sword path |
| ATK_2 flame-wall sweep | Flame1 row across top, 8-frame cadence, sweeps arena (`update:280-315`, `udp:13-49`) | absent | **New** |
| ATK_3 telegraphed columns | `dg_Attack3` 14-col grid, staggered erupt, safe-gap pair (`update:53-74,217-253`, `draw:13-23`) | absent | **New** |
| SPRITE_FORWARD pose | `spr_Carock_2a_1_v2_WRB` in ATK_2 mid / ATK_3 / death (`udp:33,57,71`) | only idle/attack (`_draw:115`) | **New** sprite + pose logic |
| Special-attack cadence | `attack_timer=$13F+irandom($FF)`; entry `hp<HP/2` (`init2:123`, `update:214`) | none | **New** |
| Teleport target | `Carock_update_1` arena-relative w/ PC pad | random `player.xl ± (64..127)` (`:63-64`) | Replace with `Carock_update_1` math |
| Start intro delay | `start_timer=$40=64` | `director.start_timer=64` (`:25`) | ✓ matches |
| Arena / gates / HP / death | Boss_update_1/4/5 + Boss_update_start | `boss_director` (`:21,50`) | ✓ framework present |

---

## 6. Port integration sketch

1. **`main.gd:2339-2348`** — pass version: `bossc.ver = int(s.get("ver", 1))`
   before `node = bossc`. (Data already carries `ver`.)
2. **`boss_carock.gd`** — add `var ver := 1` and rebuild `tick()` as a real
   sub-state machine mirroring `Carock_update`:
   - Reuse existing `director.frame_gate` for the update_1/4/start_timer head (keep).
   - Port ATK_1A/B/C/D with the SoundWave spawn (needs a reflect-aware SoundWave —
     see step 4) and the `Carock_update_1` teleport.
   - Gate ATK_2/ATK_3 selection on `ver == 2 and hp < max_hp/2 and attack_timer == 0`.
   - Port constants **verbatim** from §1.4/§1.5 (`Attack2_*`, `Attack3_*`, `DURATION*`).
     Note `Attack2_CUE2` / `arena_w div $20` depend on the ver-2 arena width — derive
     `arena_w` from the sealed arena (director) rather than hard-coding `$1C0`.
3. **New projectile behavior — Flame1 (ATK_2/ATK_3):** the port already ships the
   art (`godot/assets/enemies/spr_Flame1_0.png`). Model a hostile falling flame:
   `vspd_adj = 1` gravity (4.4 fixed, `/16 px/f`), `float_tmr` to suspend fall
   (ATK_2 sets 32), floor-clip on solid, `timer=$FF` lifespan with fade. Check
   whether `projectile.gd` can host a `flame()` factory or a small dedicated class;
   the base wave attack in `boss_carock.gd:86` already loads
   `spr_Flame_Small_1a_0.png`, so a `Projectile.flame(...)` is the natural add.
4. **Reflect-aware SoundWave:** the canonical damage path. Needs a projectile that
   (a) carries `source_inst`, `reflected`, `behavior`, and (b) on reflected re-overlap
   with Carock's body while `behavior==1`, applies 2 damage + triggers death.
   Cross-check `player_beam.gd` / the shield-reflect pipeline for an existing
   `reflected` flag before adding a new class.
5. **ATK_3 column system:** port `dg_Attack3` as a fixed 14-entry array of arena-relative
   x (§1.5 table), per-column countdown timers, the random safe-gap pair, staggered
   `_dur` delays, blink telegraph (`spr_Flame_Small_1a`, `PI_MOB_ORG`), and real Flame1
   eruption when a timer hits 0.
6. **Sprites/art to add** (only these are missing from `godot/assets/enemies/`):
   - `spr_Carock_2a_1_v2_WRB_0.png` (SPRITE_FORWARD) — present at
     `extracted/sprites/spr_Carock_2a_1_v2_WRB/spr_Carock_2a_1_v2_WRB_0.png` and
     `ZALiA-src/sprites/images/`. 32×48, `xorig 16, yorig 24`.
   - (optional) `spr_Carock_2a_WRB_0.png` — the commented-out alt forward pose; skip unless needed.
   - Already present: `spr_Carock_1a_0.png`, `spr_Carock_1b_0.png`, `spr_Flame1_0.png`,
     `spr_Flame_Small_1a_0.png`.
7. **Palette:** ver-2 arena forces `PAL_MOB_SET3` (dark-red outline) via room data
   (`East_A:2875-2877`). Port currently `apply_mob_palette("PUR")` (`:33`) — the
   ver-2 encounter should use the East_A dark-red mob set, wired through the same
   scene-palette mechanism used elsewhere.

---

## 7. Proposed probe pins (GML-derived expected values)

All ver-2 only. Cite in probe comments.

| Pin | Expected | Source |
|---|---|---|
| `start_timer` (Carock intro) | `64` (`$40`) | `Boss_update_start.gml:31` |
| Sub-state enum order | 1A=1…3B=8 | `Carock_init2.gml:126-137` |
| ATK_1 vuln window | `DURATION1=16` (+5 if VulnDur) | `init2:104`, `update:104-105` |
| SoundWave spawn frame | `sub_state_timer==8` in 1B | `update:121` |
| SoundWave dmg / reflect gate | dmg `2`, needs `reflected && behavior==1` | `update_SoundWave.gml:28-33`, `update:45,165` |
| Special-attack cadence | `attack_timer = 319 + rand(0..255)` | `init2:119-123` |
| ATK_2 entry condition | `ver==2 && hp<HP/2 && attack_timer==0` | `update:212-215` |
| ATK_2 duration | `DURATION3 = 208` (`$D0`) | `init2:106` |
| ATK_2 flame cadence | every 8 frames while `timer<=152` | `update:298-299` |
| ATK_2 spacing | `32 px` (`$20`) | `init2:54` |
| ATK_2 cues | CUE1=152, CUE2=40, CUE3=16, CUE5=176 | `init2:61-65` |
| ATK_2 float_tmr | `32` (`$20`) | `update:309` |
| ATK_3 pick chance | `50% AND mod_CAROCK_ATK_3` | `update:217-218` |
| ATK_3 duration | 3A=`256`(`$100`), 3B=`160`(`$A0`) | `init2:80-81` |
| ATK_3 columns | 14 (7 pairs), safe-gap = 1 pair | `init2:93-101`, `update:222-235` |
| ATK_3 column x (xl-rel) | 44,52,100,108,156,164,212,220,268,276,324,332,380,388 | traced from `init2:94-101` |
| ATK_3 column engine start | `sub_state_timer<=240` (`$F0`) into 3A | `update:53-57` |
| SPRITE_FORWARD id | `spr_Carock_2a_1_v2_WRB` | `init2:31`, `udp:33,57` |

---

## 8. Open questions / missing files

- **None missing from source** — every referenced script/object/sprite is present in
  both `ZALiA-src/` and `extracted/`. All constants above are from hand-source, not
  the `ev()`-mangled decompile, so the `_a++`-in-subexpression hazard does not apply.
- **Verify (not blocking):**
  1. Carock's **react/hittable mask** — does any generic sword pipeline reach him, or
     is the port's sword-vuln window (`boss_carock.gd:101-104`) purely a port invention?
     GM shows only the reflected-wave `damage_gob`. Read `init_body_hb_data.gml` (Carock
     entry) and the sword-vs-boss react path to settle whether sword must be blocked.
  2. **`reflected` provenance** — where the shield/REFLECT sets `reflected` on a
     SoundWave in the port (check `player_beam.gd` and shield collision) before adding
     a reflect-aware SoundWave class.
  3. **ver-2 arena width** at runtime in `_EastA_51` — needed to derive `Attack2_CUE2`
     and the `arena_w div $20` sweep count; take it from the sealed arena rather than
     assuming the source's worked `$1C0`.
  4. Whether the `_EastA_51` overworld side-scroll scene is reachable/entered in the
     current port build (data exists; confirm the scene loads and seals an arena).

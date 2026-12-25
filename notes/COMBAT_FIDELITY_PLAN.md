# Combat Fidelity Plan — ✅ ALL 8 PHASES COMPLETE (2026-07-03)

Phases 1-8 all done and probe-verified. Summary of 6-8 below; 1-5 in PROGRESS section.
- **P6 shields**: EnemyWalker fencers (Geru/IrKn) carry a stance-mirrored `shield_idx`
  (1 low / 2 high), updated on an 8-frame cadence to mirror the player's stance
  (beatable by feinting), dropped while the fencer stabs. `shield_rect()` from
  combat.json shield_hb; sword hitting it = _StrikeSolid clank + pushback (no damage).
  Pixel-verified (high (114,100,3,14) / low (114,118,3,9)).
- **P7 beam**: `player_beam.gd` — fired on the first active stand/crouch-stab frame at
  hp==MAX with no FIRE spell (attack_bits 0->nonzero edge, `beam_request` consumed by
  main._fire_beam). Flies 5px/f, damages enemies (sword_power), stopped by walls +
  enemy shields, sparkles out at range. Probe: fires at full HP, not below.
- **P8 break tiles**: `player.sword_scan_point()` (PC_update_2b SCS, per-stance) → main
  checks break_grid: 160/168 = sword-SMASH (clears 2x2 from solid+break grids, erases
  the TileMapLayer cells, poof + _BlockBreak); 163/171 = CRUMBLE under the feet after
  18f (unlocks the session-3 deferred crumble hazard). Pixel-verified scan points.
  Live check: beam spawns + flies in PalcA_012 with no errors. Both probes green.

---

# Combat Fidelity Plan (researched 2026-07-03)

Everything below is read directly from the decompiled GML. Exact scripts cited so
implementation can diff against ground truth. **The big realization: combat is not a
set of small patches — it's one coherent SYSTEM in the GM code** (hitbox tables → hit
resolution → reaction states → death pipeline), and we should port it as such.

---

## 1. Ground truth — how ZALiA combat actually works

### 1.1 Hitbox tables (not ad-hoc rects)
- **Enemy hurtboxes**: `BodyHB_idx` per object/version → row in `g.dg_BODY_HB`
  = (xoff, yoff, w, h, r). Set via the HB codes in GameObjectData_Create
  (`HBa..HBaj` constants = indices 1..~98). `update_body_hb_1a.gml`.
- **Enemy shields**: `ShieldHB_idx` → `dg_SHIELD_HB`-style row; idx 0 = no shield.
  Fencers flip between `ShieldHB_IDX_LOW`/`_LOW+1` (low/high guard) by *watching the
  player*: Geru re-guards on `Input.Attack_pressed` (`rand&3` chance) and by player
  height (`(pc.yt+10) < yt`). `Geru_update.gml:70-77,117`.
- **PC sword**: TWO boxes.
  - `SwordHB` (the blade): per-stance offsets from `PC_update_SwordHB_xy.gml`:
    attack_bits 1=stand(x: 4+20·face, y: yt+0), 2=crouch(y: yt+16), 4=down(x+8,
    y: yt+33), 8=up(y: yt-4). Plus `PC_update_sword_hb.gml` fine offsets
    (yoff 7 normal stabs / 0 for up+down) and the **preserved original-game reach
    exploit** behind `mod_fix_og_swordhb_exploit` (+2px when no master sword).
  - `SwordHB2` (wide "contact" box, active on stand/crouch bits only, +3px height,
    y+10 when crouching): used for grounded-enemy contact logic.
- **attack_bits**: 1 stand-stab, 2 crouch-stab, 4 downstab, 8 upstab — computed from
  behavior each frame; everything keys off these bits.

### 1.2 Hit resolution — `GOB_body_collide_pc_sword.gml` (the heart)
Order of checks when a sword box overlaps an enemy BodyHB:
1. `react_sword` bit filter: low byte = which attack_bits can HURT it;
   bits 8-15 = **armored vs those attacks** → `pc_sword_colliding_solid_body()`
   (StrikeSolid clank + pushback, no damage — master sword pierces this tier);
   bits 24-31 = "collide but zero damage".
2. Upstab whiff rule: `behavior_STAB_UP && pc.yt < enemy.yt` → no hit.
3. Downstab hit → `PC_set_bounce()` (pogo!): `vspd = vspd_bounce`
   (3 mod variants: set / max / add). Upstab hit → `pc.vspd = 0` (stall).
4. One hit per overlap via enemy `cs |= 32` latch (cleared when boxes separate).
5. `damage_gob(id, get_pc_attack_damage())`:
   - **damage = `dl_ATTACK_DAMAGE[f.level_atk]`** = [1,2,3,4,6,9,12,18,24,28]
     (PC_init:326). My current flat SWORD_POWER=2 ≈ level-2. Real per-enemy HP via
     dl_HP indices — already extracted (stats.json).
   - enemy `stun_timer = 48` (`STUN_DURATION1`, init_vars_go_2a).
   - hp>0 → **mutual pushback** `pushback_pc_and_go(id)`: PC gets 4 (unless
     downstabbing), enemy gets `hspd_pushback = 12` away from PC — **doubled to 24
     if already stunned** (`set_go_hspd_pushbback`).
   - hp≤0 → EnemyDeath sound, `state = state_EXPLODE`, pushback zeroed.

### 1.3 Enemy pushback physics — `GOB_update_1.gml`
While `hspd_pushback != 0`: it OVERRIDES hspd every frame and decays toward 0 by
1/frame (byte math). Enemies check it: e.g. Geru exits its AI early during pushback
(`_hspdPB_COPY` guard). Stunned enemies also *flash* (palette cycle) and their AI is
frozen (`if (stun_timer) { GOB_update_2(); exit; }` pattern in every enemy).

### 1.4 PC pushback + damage feel
- `pushback_pc(from_x, amount)`: **skipped if the push direction is into a wall**
  (`cs&1`/`cs&2` checks) — prevents wall-clip. Amount from enemies = 13 (touch),
  4 (armored clank), 10 (spikes, no-inst).
- `g.control1_timer = Pushback_DURATION (24)`: player loses horizontal control
  for 24 frames after an armored clank (this is why trading hits with Iron
  Knuckles feels committal).
- Boss-class sword hits (`is_ancestor(,25)` = Boss): extra launch —
  `pc.vspd <<= 1` and `pc.hspd = 24 away` (GOB_sword_collision_1a).
- **Damage flicker is a PALETTE CYCLE, not alpha blink**: while `stun_timer`,
  `palidx = dg_PI_SEQ[is_cucco][(stun_timer>>1) & 3]` — Link strobes through 4
  palettes every 2 frames (the NES rainbow). PC_udp:44-46.
- iframes: `iframes_timer = 4` + `stun_timer = 32` (Stun_DURATION1); both gate
  re-damage; fairy-rescue path uses iframes=2.

### 1.5 Death pipeline — `state_EXPLODE_step` / `state_DROP_step`
- EXPLODE: poof anim `spr_Explosion1A/1B` (377/379) for `explosion_DURATION1`;
  bosses additionally: screen-flash palettes (`Flash_Pal/SpellFlash/Flash_Bgr`),
  `_Boss_Explode` sound, and (mod) screen shake pattern.
- DROP: enemy hides; **its XP value floats upward** (`xp_can_draw`, y-- every other
  frame for `XP_RISE_DURATION`) then banks into `f.xpPending` (XP trickles into the
  counter — another Zelda II signature).
- Drops: `drop_bits` per enemy (JAR1|BAG1 or JAR2|BAG3 classes) →
  `update_kill_count`: global `kill_count1/2` vs thresholds `KILL_COUNT1/2` →
  every Nth qualifying kill forces a jar/bag drop (`drop_item_obj`), skipping
  spawner-spawned enemies. This is the "every 6th kill" economy.

### 1.6 Sword beam — `update_pc_proj_1a` + `spawn_pc_proj_2a`
- Qualify: `f.hp >= max` (or `max-32` with the beam mod + master sword + atk≥4)
  and NOT the FIRE spell (GM `spells_active & 16` = FIRE).
- Spawn timing: **exactly the first active frame of a stab**
  (`attack_phase-1 == stab_type && attack_timer == DURATION1-1`).
- Beam = PCProj TypeID_BEAM (sprites 356/363): flies straight, `timeout` counts;
  at `CUE1` → `state_EXPLODE` (disintegrate sparkle at max range). Enemy shields
  stop it (`GOB_shield_collision_1a` → `state_EXPLODE` + `_HitShield`).
  Master sword: a second beam may fly once the first passes `CUE2` age.
  Damage: same `get_pc_attack_damage()` path via GOB_body_collide_pc_proj.
- FIRE spell replaces beam with fire projectile at atk≥4 (2 tokens).

### 1.7 Sword vs world — `PC_update_2b` (SCS = sword collision scan)
Per-stance scan points (stand y+3 @ x+20·face; crouch y+19; down x+4,y+36;
up y-4): reads the BREAK tile grid → `break_block(clm,row)` (removes tile from
`dg_solid` + `dg_RmTile_Break`, spawns debris/anim, may reveal hidden). This is
"sword hits wall" in ZALiA terms: breakable blocks react; armored *enemies* are
what clank (StrikeSolid) — plain walls do NOT clank in this game.

---

## 2. Gap table (current port vs target)

| System | Now | Target |
|---|---|---|
| Enemy hurtboxes | full-sprite rects | dg_BODY_HB rows per object/ver |
| Sword box | 16×5 approx, stand/crouch only | exact 2-box, 4 stances + bits + bounce/stall |
| Down/up stab | poses only, no hitbox | attack_bits 4/8 + pogo bounce + upstab rules |
| Damage | flat 2 | dl_ATTACK_DAMAGE[level] + react_sword filters |
| Enemy hit reaction | hp-, 8f white flash | stun 48f + palette flash + pushback 12/24 w/ decay + AI freeze |
| PC pushback | fixed hspd, no wall check | wall-aware pushback_pc + control1_timer 24 + boss launch |
| PC damage visual | none | 4-palette strobe every 2f while stunned |
| Enemy death | instant queue_free | EXPLODE poof → DROP rising XP → kill-count jar/bag drops |
| Armor/shields | "frontal = block" heuristic | ShieldHB idx + stance-watching guard + react_sword armor tiers |
| Sword beam | absent | full-HP beam, exact spawn frame, timeout sparkle, shield-stopped |
| Sword vs tiles | absent | SCS scan → break_block on BREAK tiles |

## 3. Architecture decision

Port it as **one shared CombatCore on GameObj**, not per-enemy patches:
- `combat.json` (new extractor): dg_BODY_HB + shield tables, per-object HB/CS/
  react/drop codes from GameObjectData_Create's `data_go_prop2` rows, attack
  damage list, stun/pushback constants.
- GameObj gains: `body_hb` (from idx), `shield_hb`, `react_sword`, `stun_timer`,
  `hspd_pushback` (+decay in a shared `pushback_tick()`), `state`
  (NORMAL/EXPLODE/DROP) with shared step functions and poof/XP drawing.
- Player gains: `attack_bits`, exact `sword_hb()`/`sword_hb2()`, `PC_set_bounce`,
  beam spawner, SCS scan, stun palette strobe, `control1_timer`.
- One `resolve_sword_hit(enemy)` used by EVERY enemy — replaces the 8 copies of
  ad-hoc "sword intersects me" logic (bot/walker/float/bosses all converge).
- Enemy ticks get a uniform prologue: `if state != NORMAL: shared_state_step();
  return` and `if stun_timer: pushback-only`. Fencers move their guard logic into
  data (shield idx swaps) instead of bespoke booleans.

## PROGRESS
- **Phase 1 DONE** (combat.json + open questions, see §6).
- **Phase 2 DONE** (2026-07-03): `combat_data.gd` loader; exact `sword_box()` (4
  stances, pixel-verified: stand xl+8/yt+7, crouch yt+23, down xl-8/yt+33, up
  xl-4/yt-4; 15×4; left mirrors to xl-22); `sword_box2()` contact box; `attack_bits()`;
  down/up thrust stances added in `_update_vertical` (airborne+dir+skill, skills=3
  granted); spell bits CORRECTED (FAIRY 8 / FIRE 16 / REFLECT 32) across player/main/
  projectile; reaction primitives `pogo_bounce`/`upstab_stall`/`upstab_hits`/
  `on_sword_connect` (pixel/logic unit-tested); `--hitboxes` + H debug overlay in main.
  Probe gained exact-geometry + pogo/whiff asserts; low-enemy kill tests now
  CROUCH-stab (exact stand-stab correctly misses grounded 16px gels — real Z2 feel).
  Also hardened GameAudio to no-op off-tree (probe noise). Full rollout of pogo/stall
  to all enemies happens in phase 3's centralized resolution.

- **Phase 3 DONE** (2026-07-03): GameObj combat core — `stun_timer`, `hspd_pushback`,
  `pushback_tick` (GOB_update_1 byte-decay both signs), `set_pushback` (stun-doubling),
  `damage_from_sword` (damage_gob: stun 48 → dmg → mutual pushback), `resolve_sword_hit`
  (centralized: one-hit `_sword_latch`, upstab whiff + pogo/stall via on_sword_connect,
  player.sword_power damage). Player: wall-aware `pushback()` + `control1_timer` (24f
  input lock, gated in _update_horizontal). Enemy stun strobe (palette cycle) in
  vitals_tick. Rewired Bot / EnemyWalker (roster + fencers keep frontal block) /
  EnemyFloat through resolve_sword_hit; bosses keep hurt() (arena-locked, no pushback).
  **KEY FINDING: sword hits push enemies 24 not 12** — damage_gob sets stun BEFORE the
  pushback call, so set_go_hspd_pushbback always doubles (12<<1). Probe caught my wrong
  =12 expectation. Merged Player/GameObj duplicate stun_timer. Probe +8 combat-core
  asserts (damage/stun/pushback/decay/wall-skip/control-lock). Both probes green.

- **Phases 4 + 5 DONE** (2026-07-03):
  - P4: PC 4-palette damage strobe (modulate cycle while stunned, PC_udp:44);
    boss-touch LAUNCH — `take_damage_from(from_x, is_boss)` → vspd<<1 + hspd flung 24
    away (GOB_sword_collision_1a); wired into all 9 boss body/attack hits.
  - P5: GameObj DEATH PIPELINE — DState NORMAL/EXPLODE/DROP. `die_start` (poof + kill
    count), `death_tick` (EXPLODE 37f → DROP: XP number rises 32f → Player.xp trickle
    → free; one-shot `_death_done` guard), `death_draw` (spr_Explosion1A/1B / rising XP
    number), `_spawn_drop` (ItmE0 jar / ItmF0 bag via ItemPickup). `kill_count1/2`
    thresholds=6 force drops; `drop_class` from combat.json DRPb(type1)/DRPc(type2).
    XP now awarded at DROP END (trickle), not on the hit. Bot/Walker/Float rewired
    (tick: `if death_tick(): return`; _draw: `if dstate: death_draw(); return`; kill →
    die_start inside resolve_sword_hit). Bosses keep instant death (own flash).
  - Probe +5 asserts (boss launch vspd/hspd, EXPLODE→DROP→XP-once, 6-kill→1-drop).
    Kill-detection switched from `dead` flag to `dstate != NORMAL` (death is multi-frame
    now). Both probes green. **Phases 6-8 remain: ShieldHB stance guards, sword beam, break-tiles.**

## 4. Phased implementation (each phase = probe-verified, shippable)

1. **Data**: extract HB/shield tables + per-object combat rows + spells_active
   bit audit (GM: 16=FIRE — our FAIRY squats on it; renumber ours to GM's real
   bit map from cast_spell.gml). Output combat.json. *Risk: prop2 arg decoding.*
2. **PC sword exact**: attack_bits, both boxes, 4 stances, downstab pogo
   (vspd_bounce), upstab stall/whiff rules, HB debug-draw toggle in viewer.
3. **Hit resolution core**: resolve_sword_hit + damage_gob port (level damage,
   stun 48, mutual pushback w/ stun-doubling, one-hit latch), GOB_update_1
   pushback decay, wall-aware pushback_pc, control1_timer.
4. **Reactions & visuals**: enemy stun palette flash + AI freeze; PC 4-palette
   strobe; boss-touch launch (vspd<<1 + 24).
5. **Death pipeline**: EXPLODE poof sprites → DROP rising XP → xpPending trickle
   → kill-count jar/bag drops (uses existing ItemPickup).
6. **Shields/armor**: shield HB tables, stance-watching guards (Geru/IrKn/
   Moblin low-high), react_sword armor tiers + StrikeSolid clank + master-sword
   pierce rule; downstab bounces off armor.
7. **Sword beam**: PCProj (beam type), spawn-frame rule, CUE timeout sparkle,
   shield interception, full-HP gate (+master-sword double).
8. **Sword vs world**: SCS points + break_block (needs the BREAK-tile removal
   path: clear dg_solid cell + hide tile + debris poof — also unlocks the
   deferred crumble-tile hazard from session 3).
9. **Probe suite**: sandbox probe with scripted duels (fencer guard-break,
   pogo chain, beam range/shield-stop, pushback distances vs GM-derived
   expected values, kill-count drop cadence).

Suggested order rationale: 2→3 give the biggest feel delta immediately;
5 makes kills satisfying; 6 makes duels honest; 7-8 are self-contained toppings.

## 5. Verification strategy
- Extend probe_player with numeric assertions per phase (pushback displacement
  curves, stun durations, bounce vspd, beam lifetime in px).
- Add `--hitboxes` debug overlay (draw SwordHB/SwordHB2/BodyHB/ShieldHB rects)
  for eyeball comparison against GM's own debug drawers (GO_draw_body_hb etc.).
- Side-by-side spot checks vs the original game where feel is subjective
  (pogo cadence on Bots, IrKn clank spacing).

## 6. Open questions — RESOLVED in phase 1 (2026-07-03)
- **dg_BODY_HB** = `init_body_hb_data.gml` (41 rows [xoff,yoff,w,h,r]); shields =
  `init_shield_hb_data.gml` (11 rows). HB_ADJ_X/Y=0, W/H=+1. → `combat.json`.
- **react_sword**: 255 for standard enemies (all 4 stances hurt, NO sword-armor).
  Armor tiers (bits 8-15) appear ONLY on bosses (Ganon=0xFF00) and items
  (0xFF0000FF = collide-but-zero-damage). So enemy "blocking" is ENTIRELY the
  ShieldHB stance system (Geru/IrKn/Moblin: ShieldHB_IDX_LOW=1/HGH=2), not react_sword.
  → phase 6 simplifies: most enemies just die when any stab connects.
- **vspd_bounce** = VSPD_BOUNCE1 = **254** (-2px pogo up). Default
  `mod_HowDownStabAffectsVSPD = 0` → variant "set" (`vspd = vspd_bounce`).
- **Stun flash**: PC uses `dg_PI_SEQ[is_cucco][(stun_timer>>1)&3]` (4-palette strobe
  every 2f). Enemies cycle palidx while stunned. Port as a palette/modulate strobe.
- **BONUS — spell bits corrected**: GM real map SHIELD=1 JUMP=2 LIFE=4 FAIRY=8
  FIRE=16 REFLECT=32 (from dm_Spell _Name reg). My port had FAIRY=16/REFLECT=4 —
  WRONG. Beam gate = `!(spells_active & 16)` (no FIRE). Fix in phase 2 spell renumber.

### combat.json contents (phase 1 output)
- `body_hb` (41), `shield_hb` (11): [xoff,yoff,w,h,r] rows.
- `objects` (150): per (name,ver) {pal, body_hb, cs_off, hp_idx, atk_lvl, xp_idx,
  respawn, drop, react_sword, react_proj/thun/enigma, drop_tag DRPa/b/c}.
- `attack_damage`: [1,2,3,4,6,9,12,18,24,28] (by f.level_atk).
- `consts`: sword 15×4, sword2 15×4 yoff-5, vspd_bounce 254, stun_pc 32 / stun_enemy 48,
  pushback_dur 24 / pushback_pc 4 / pushback_go 12.
- `spell_bits`: corrected map above.

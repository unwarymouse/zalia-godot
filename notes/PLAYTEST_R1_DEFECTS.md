# PLAYTEST ROUND 1 — user combat defect reports (2026-07-11)

User-observed vs GM, verbatim. Fix standard = the GM-fidelity ruling (faithful
port). Research each in the GML FIRST (cite), then plan below, then code.

1. **Link's shield doesn't block sword attacks or enemy bullets** — axes and
   maces are not blocked. (GM: PC shield collision vs enemy sword/projectile
   classes — find the PC-side shield HB + which projectile kinds check it;
   likely GOB_shield_collision / PC react tables.)
2. **Stalfos' shield doesn't block Link's attacks** — and it should protect
   against Link's DOWNSTAB too. (GM: Stalfos ShieldHB + the sword-vs-shield
   resolution incl. the downthrust case.)
3. **Wosu spawn speed is fixed** — GM spawns them at random speeds.
   (Spawner_Wosu / Wosu_init: find the authored speed roll.)
4. **Wosu should spawn AGAINST Link's facing when he moves** — spawn-side
   selection reads the PC's facing/motion. (Spawner_Wosu_update side pick.)
5. **Link's sword beam travels farther than GM** — find the GM beam
   range/lifetime (PC proj tables / update_pc_proj) and the port's value.
6. **World-spawned PBags HANG IN THE AIR** — authored PBag pickups should
   fall/ground-snap like other items (Item gravity vs the spawn path; note
   Batch-1-era "drops fall" work covered kill-drops — the authored-spawn
   path may differ).
7. **Link stands still during the key-door animation** (he currently moves?)
   — pc_lock during LockedDoor open; AND he must remain HURTABLE during such
   animation locks (GM: pc_lock freezes input, not the damage pipeline —
   verify take-damage runs under lock; cross-check with the dialogue-tick
   model already shipped, g_Step order).

STATUS: dispatched to a Fable agent (research→plan sections appended here→
code→verify). Suite + soaks + fresh eyeball list per the standing gates.

---

# RESEARCH + FIX SPECS (2026-07-11, playtest-round-1 agent)

## D1 — PC shield (blocks bullets + enemy swords; axes/maces are GM-conditional)

### GM truth

**PC ShieldHB** lives on the PC's OWN grid (`PC_init.gml:426-472`), row
`ShieldHB_IDX = 0`, with `_adj1 = -1` and `g.HB_ADJ_X = 0`
(`g_Create.gml:256`):

- W = 5, H = 12 (stand == crouch, W2/H2 copy W1/H1, :441-444)
- XOFF_RIGHT = 14 + 0 + (−1) = **13**; XOFF_LEFT = −1 + 0 + (−1) = **−2**
- YOFF_STAND = **2**; YOFF_CROUCH = **17**

`PC_update_shield_hb.gml:10-35` picks xoff by `xScale` (GM truthiness: −1 is
falsy → LEFT), yoff by `Input.dHeld` (crouch), then `update_shield_hb.gml`:
`ShieldHB_x = xl + xoff; ShieldHB_y = yt + yoff`. So:
**stand-right = (xl+13, yt+2, 5, 12); crouch shifts y to yt+17.**

**Enemy projectiles vs the shield** (`Projectile_collision_1a.gml:14-70`,
reached by EVERY projectile kind via `Projectile_update_1a.gml:12` /
`Projectile_update_3a.gml`): plain rect test of the shot's BodyHB vs
ShieldHB — NO facing/height heuristic. Reaction = the shot's `react_shield`
bitfield (`data_go_prop3`, values `GameObjectData_Create.gml:79-94`):
byte0 = unconditional {4 reverse, 2 bounce, 1 disintegrate}; byte1 = the
same bits but CONDITIONAL on REFLECT active (`g.spells_active & 32`) or the
LV2 shield item (`f.items & 4096` = ItmAE "_SHIELD"); reverse's condition is
REFLECT only (:25). byte2 == 2 → `_StrikeSolid` sound, else `_HitShield`
(:60-67). Blocked → `collided_shield = 1` (the shot never touches the PC
again, `:1-4`); disintegrate = `set_xy(x, y−2); state = EXPLODE;
disintegrate_counter = 242`; bounce = `hspd = (8 * −facing) & 255; vspd =
248` (keeps flying/falling, no explode).

Per-kind classes (`GameObjectData_Create.gml:1353-1534`):

| react_shield | Kinds (port names) | Behavior on the BASIC shield |
|---|---|---|
| PSa2 = 0x010001 | bullet1, bullet1v2, bullet2, rock1, ProjectileHostile (= enemy **swordbeam_e**) | disintegrate ALWAYS, _HitShield |
| PSa4 = 0x010101 | fireball1, flame1, flame2, flame2v1, rock3, drop, rising bubble | blocked ONLY w/ REFLECT or the _SHIELD item; else passes → body hit |
| PSa5 = 0x020101 | **axe, bolo, mace1, mace2** | same conditional block; _StrikeSolid when blocked |
| PSb2 = 0x010002 | boomerang, rock2, spear, energyball (SpikeBall1) | BOUNCE always (hspd 8 backwards, vspd 248) |
| PSc5 = 0x010405 | soundwave | disintegrate ALWAYS; REVERSED w/ REFLECT (reflected=1, hspd = max(abs,32) away from PC, vspd/counter 0 for obj 246) |

→ **The user's axe/mace half is GM-TRUE**: with only the basic shield they
are NOT blocked. They ARE blocked with the _SHIELD item (bit 4096) or
REFLECT. FLAG for the user. Bullets/beams/rocks must block ALWAYS — that is
the port gap.

**Enemy swords vs the shield** (`GOB_sword_collision_2a.gml`): enemy SwordHB
vs PC ShieldHB → `pushback_pc_and_go(id)` (PC shoved 4 w/
`g.control1_timer = Pushback_DURATION = 24` PC_init:351; the ENEMY shoved 12
away) + `_StrikeSolid`, return 1 → caller skips the blade-damage pass
(`IronKnuckle_update.gml:16-19` `if (!GOB_sword_collision_2a())
GOB_sword_collision_1a();`). No damage. NO from-front/height heuristic — the
box position IS the guard.

### Port gap

- No `Player.shield_box()` exists at all.
- `projectile.gd` (~:340-372) uses an invented "from the front + height
  matches guard" heuristic, blocks every kind (except a wrong `unblockable`
  SoundWave flag), and `queue_free()`s blocked shots.
- Enemy blades: `enemy_walker.gd` fencer stab (:416-419) and IrKn melee
  (:976-980) hit the body with NO parry; `_duel_blade` (:940-959) and the
  Grunt spear (:470) parry on the invented front/height heuristic;
  `enemy_jumper.gd _stab_hit` (:313-316, Stalfos + Fokka) has no parry.

### Fix spec

1. `player.gd`: add `shield_box() -> Rect2` — GML literals above (facing by
   `x_scale`, crouch by behavior CROUCH/STAB_CROUCH... **no**: GM keys crouch
   on `Input.dHeld` — use `GameInput.held & GameInput.D` to match
   PC_update_shield_hb:18).
2. `projectile.gd`: replace the heuristic with shield-box overlap + a
   react_shield class per kind (table above); blocked → `collided_shield`
   latch; disintegrate → reuse the kind's explode/despawn path (y−2 nudge +
   disint visual where available, else free after the flash); bounce →
   hspd/vspd per GM, keep flying; soundwave → disint always / reverse w/
   REFLECT (drop `unblockable`).
3. Shared enemy-blade parry: helper implementing GOB_sword_collision_2a
   (blade ∩ `player.shield_box()` → `_StrikeSolid`, `player.pushback(x, 4)`,
   `player.control1_timer = 24`, enemy `hspd_pushback = 12` away, return
   blocked). Wire into: fencer stab, IrKn melee, _duel_blade, Grunt spear
   (all enemy_walker.gd), Stalfos/Fokka `_stab_hit` (enemy_jumper.gd).

STATUS D1: **FIXED (port) + PARTIAL GM-TRUE (axes/maces need the _SHIELD
item or REFLECT — flagged)** — implemented 2026-07-11; suite 7/7 green.
Files: player.gd (`shield_box()`), projectile.gd (REACT_SHIELD table +
Projectile_collision_1a decode + collided_shield latch + rock2 flat-pin
vspd_adj=2 per init_Rock2:3; `unblockable` removed — SoundWave is PSc5),
game_obj.gd (`pc_shield_parry`), enemy_walker.gd (fencer stab / Grunt spear /
_duel_blade / IrKn melee all parry off the real shield box; the front/height
heuristic is gone), enemy_jumper.gd (`_stab_hit` parry). Pins: probe_enemy_ai
+7 (parry ×3, bullet2/axe/axe+item/spear classes), probe_player +3 (shield
literals). Known simplification (pre-existing pattern): a shield-disintegrated
shot frees instantly instead of GM's ~7f EXPLODE flash.

## D2 — Stalfos shield (must block Link, incl. DOWNSTAB)

### GM truth

`Stalfos_init2.gml:42-45`: `ShieldHB_IDX = ShieldHB_IDX_HGH = 2` — and
NOTHING ever changes it (`Stalfos_udp` has no ShieldHB writes). Row 2 of
`g.dg_ShieldHB` (`init_shield_hb_data.gml:11-15`, HB_ADJ W/H = +1,
g_Create:258-259) = xoff_r 14 / xoff_l 0, yoff 0, w 3, h 14 → a permanent
3×14 column at the skull, `(xl+14 | xl+0, yt, 3, 14)` — port combat.json
shield_hb["2"] = [14, 0, 0, 3, 14] matches.

`Stalfos_update.gml:11-14`: `GOB_shield_collision_1a()` runs EVERY frame
(before the stab/jump brain) and on block EXITS the whole update (no walk,
no stab, no touch damage that frame). `GOB_shield_collision_1a.gml:14-19`:
PC SwordHB ∩ ShieldHB → `pc_sword_colliding_solid_body()`:
`_StrikeSolid`; **if PC behavior == STAB_DOWN → `PC_set_bounce()` (Link
pogo-bounces off the shield — the downstab protection), else
`pushback_pc_and_go(id)`** (PC 4 + Stalfos 12). Also stops the PC beam
(:6-13, explode + _HitShield — port player_beam already does this).

### Port gap

`enemy_jumper.gd:303-310`: shield_idx mirrors the player's guard on an
8-frame cadence and is ZEROED while `behavior != 0` (its own stab) — at
sword range the Stalfos is stabbing nearly continuously, so its shield is
OFF (the user's report). The clank branch (:190-196) also lacks the
downthrust bounce and is gated on `hurt_cd`.

### Fix spec

- Stalfos: `shield_idx = 2` fixed at make(); delete the cadence/mirror
  block (it is a FOKKA-only mechanic — `Fokka_update` DOES track guard
  height, keep :345-349 for Fokka).
- Clank branch (jumper + walker paths): if PC behavior == STAB_DOWN →
  `player.pogo_bounce()` + _StrikeSolid (no pushback), else the parry shove;
  drop the hurt_cd gate (GM is per-frame; the shove self-clears); on clank
  skip sword-resolve AND touch damage that frame (GM exit).

STATUS D2: **FIXED** — implemented 2026-07-11; suite 7/7 green. Files:
enemy_jumper.gd (Stalfos `shield_idx = 2` permanent at make(); the guard-
mirroring cadence deleted — Fokka keeps its real GM guard tracking; the clank
check moved BEFORE the brain, exits the whole tick), game_obj.gd
(`enemy_shield_clank`: _StrikeSolid + DOWNSTAB pogo-bounce / mutual
pushback), enemy_walker.gd (same clank at the interactions head, exits the
frame; the fencer guard now keys on Down HELD per Geru_update:75 and is never
zeroed mid-stab). Pins: probe_enemy_ai +3 (idx 2, downstab clank+bounce,
stand-stab mutual pushback). Soaks: PalcA_042 / PalcA_005 autostab clean.

## D3 — Wosu spawn speed roll / D4 — spawn side vs Link's motion

### GM truth

`Spawner_Wosu_update.gml`: every 128 frames (`!(g.counter1 & 127)`), view
not at a room edge, < 4 live Wosu: `_RAND = rand()` then
`enemy_spawn_1(96, 1)` and the emit's hspd is OVERRIDDEN:
**`hspd = (20 * facing) & 255` if `_RAND & 2` else `(12 * facing) & 255`**
(1.25 / 0.75 px/f, 50/50). Y = ground scan − hh − 8 (:19).

`enemy_spawn_1.gml:4-11`: side pick — if `Input.heldH` (bitmask R=1|L=2):
`facing = -sign_(heldH & 1)` → **Right held → facing −1 → spawns at the
RIGHT view edge** (`_XL = viewXL() + viewW() * !facing_dir`, GM truthiness
!(−1)=1) **marching left AT Link — i.e. against his motion**; Left held →
`sign_(0) = −1` → facing +1 → LEFT edge marching right. No input → random
side (`-sign_(rand() & 1)`).

`Wosu_init2.gml:4-25`: the dir-to-PC facing + `_Direction` override run ONLY
for DATA spawns (`if (!is_undefined(dk_spawn))`); spawner emits keep the
enemy_spawn_1 facing. HSPD1 = 16 (data-spawn walk speed).

### Port gap

`spawner.gd _tick_edge_stream` already rolls 12/20 and picks the side from
held input correctly — but `enemy_ground.gd:138-142` `_faced_once` clobbers
BOTH on the first tick: `facing = to_pc; hspd = (walk_hspd=16 * facing)` —
every Wosu ends up at fixed speed 16 aimed at the PC. (It also clobbers a
data-spawn `_Direction` facing set by main.gd:3040.)

### Fix spec

`enemy_ground.gd`: the `_faced_once` block must NOT clobber a Wosu whose
spawner already set facing+hspd (spawner-fed = `spawn_idx < 0`), and must
not clobber a data-spawn `_Direction` override (mirror GM: init2 reads the
override AFTER dir-to-pc — main.gd already applies it after make(), so the
first-tick clobber must go entirely for Wosu; data-spawn facing is set at
make time instead, toward the PC per Wosu_init2:8 `sign_(x < pc_spawn_x)`,
which `to_pc` approximates — keep to_pc for data spawns w/o dir override).

STATUS D3/D4: **FIXED** — implemented 2026-07-11; suite 7/7 green. The
spawner roll (12/20) and side pick were already GM-correct in spawner.gd;
the bug was enemy_ground.gd's first-tick clobber (facing=to_pc, hspd=16).
Fix: only an UNSEEDED Wosu (hspd 0) gets the Wosu_init2 defaults; a
"_Direction" data override now survives via `dir_overridden` (set in
main.gd's dir threading). Pins: probe_enemy_ai +2 (spawner-fed keeps
side+speed; data-spawn faces the PC at hspd 16). Soak: PalcD_003 (the SpWoA
room) clean.

## D5 — sword beam range

### GM truth

`spawn_pc_proj.gml:104`: beam `hspd = (32 * facing) & 255` = **2 px/f**.
`PCProj_init_vars.gml:3-10`: DURATION0=14, DURATION1=32, CUE1 = 256−14 =
242, timeout_BEAM1 = 242−32 = **210**, timeout_BEAM2 = 242−60 = **182**
(with `f.items & 32768` = ItmA7 "_SWORD", spawn_pc_proj:53-60).
`update_pc_proj.gml:13-29`: timeout +1/frame; at ==242 → EXPLODE
(disintegrate_counter=242, +2/frame → 7 explode frames, still moving via
update_pc_proj_1b, but EXPLODE no longer damages — collide_pc_proj skips
non-NORMAL states). **Flight = 32 frames × 2 px/f = 64 px** (120 px with
the _SWORD item). Also dies the frame it leaves the view (:update_pc_proj_1b
ocsH4).

### Port gap

`player_beam.gd`: SPEED = 5.0 px/f, LIFE = 40 → **200 px** — 3× the GM
range and 2.5× the speed.

### Fix spec

SPEED 2, LIFE = 32 (60 when `Player.items & 32768`); explode = 7 frames
(counter 242 += 2 → wrap), still moving during the sparkle. Update
probe_player's beam pin if it encodes the old range (derivation above).

STATUS D5: **FIXED** — implemented 2026-07-11; suite 7/7 green. Files:
player_beam.gd — SPEED 5→2 px/f, LIFE 40→32 (60 with `Player.items & 32768`,
the _SWORD item), EXPLODE keeps drifting at 2 px/f with disintegrate +2/f
(7 frames), and the damage branch no longer stops the beam (GM's
GOB_body_collide_pc_proj damage branch never explodes it — the beam PIERCES
with a per-overlap latch, cs&64 model) + the GM 12-px enemy shove. Pins:
probe_player +3 (explodes tick 32 at +62 px; EXPLODE drift; _SWORD tick 60 at
+118 px).

## D6 — world-spawned PBags hang in the air

### GM truth

`Item_update.gml` sub_state_IDLE calls `Item_update_vertical()` every frame;
`Item_update_vertical.gml`: for EVERY item except "_RFAIRY": gravity
`vspd = (vspd + 1) & 255` (1/16 px/f²) + `updateY()`; on ground
(`cs & 4`) → clip-correct, and non-PBAG items landing with vspd ≥ 14 BOUNCE
(vspd 240 if ≥ 48 else 247, y−1) — **"_PBAG" never bounces** (vspd = 255).
"_RFAIRY" floats (also ITEM_BIT 256 → vspd 0, Item_update:4-13) and
ground-snaps to floor−16 at init (Item_init_2:14-18). There is NO
authored-vs-drop distinction — ALL placed Items fall.

→ The round-2 port ruling "authored pickups keep their exact data position /
gravity on placed items was a port invention" (item_pickup.gd:49-52,
from the t7 R2-D11 map observation) is **SUPERSEDED by this read** — GM
Items all run the same gravity. (Whatever the t7 map observation saw, the
GML is unambiguous; if the heart-house map genuinely floats in GM it can
only be because something solid sits under it in GM's grid — the port runs
the same landing scan and will land it the same way.)

### Fix spec

`item_pickup.gd`: gravity for ALL items except `_RFAIRY` (byte math: vspd
+1/frame, 4.4 step, terminal 112); PBag lands dead (no bounce); other
_KEY/_JAR-class items get the GM landing bounce; _RFAIRY ground-snaps
floor−16−hh at place time. Keep the sword-collect rule as-is.

STATUS D6: **FIXED** — implemented 2026-07-11; suite 7/7 green. Files:
main.gd (authored ItemPickup spawns get the GameObj.DropFall byte-fall rider,
_RFAIRY exempt), item_pickup.gd (the invented float-fall deleted; `dropped`
kept as identity metadata only, with an in-place SUPERSEDED note for the t7
R2-D11 ruling), npc.gd (given items get the same rider), game_obj.gd
(_spawn_drop comment updated). Pins: probe_player +1 (placed PBag falls and
rests bottom-on-floor). The 12 authored quest-1 PBags (e.g. _EastA_C/_11/_4A,
_PalcC_4/_C, _PalcE_13) now land; the single authored map item (_TownA_89
ItmK8) falls too — GM runs the identical gravity.

## D7 — Link must FREEZE (but stay hurtable) during the key-door open

### GM truth

`LockedDoor_update.gml:99-124`: on unlock (counter=1) while touching
(`cs & 16`): **`global.pc.hspd = 0; global.pc.vspd = 0; g.pc_lock =
16777215`**, `_Open_LockedDoor` sound, openedLocks latch. Then :2-33: 18
frames of ceremony (`counter++` to 18; `LockedDoor_udp:15-19` slides the
halves apart 1px/frame), at 18 → spark GOC (obj 229 EXPLODE) +
**`g.pc_lock = 0`** + `state = 0` (door gone — the barrier exists the whole
18 frames). Under full lock the PC rung (`PC_update_1.gml:224-234`) still
runs `PC_update_1d` + hitboxes; **`enemy_collide_pc_body.gml` →
`PC_take_damage` has NO pc_lock gate** — enemies tick from
update_GameObjectMgr and CAN hit the locked PC (same model as the shipped
dialogue-tick precedent).

### Port gap

`locked_door.gd tick`: `_open_now()` opens instantly — collision cleared the
same frame, no pc_lock, Link keeps walking during the (cosmetic, 48f) rise.
Port `player.pc_lock` (PStateLocked) already exists and
`take_damage_from` has no lock gate → hurtable-under-lock is already
correct.

### Fix spec

`locked_door.gd`: unlock starts an 18-frame ceremony — sound + consume +
`player.hspd = 0; player.vspd = 0; player.pc_lock = true` (only when
touching, per GM cs&16); barrier cells stay solid; door halves slide 1px/f
(reuse open_off, capped to the ceremony); at frame 18: cells cleared,
`player.pc_lock = false`, door vanishes. (GM's spark GOC = a 1-shot
disintegrate flash; port draws nothing extra — noted, cosmetic.)

STATUS D7: **FIXED** — implemented 2026-07-11; suite 7/7 green. Files:
locked_door.gd — 18-frame ceremony (counter model): sound + consume at start,
touching PC frozen (`player.pc_lock = true`, hspd/vspd zeroed — PStateLocked
already keeps the damage pipeline live, so Link IS hurtable), barrier solid
until frame 18, halves slide 1 px/f, then the door vanishes and the lock
releases. Applies to the keyed, switch (ver 2) and challenge (ver 3) paths.
GM's spark GOC (obj 229 EXPLODE flash) is not drawn — cosmetic omission.
Pins: probe_palace +7 (ceremony start/freeze/solid/17-18 boundary/lock
release, switch-door ceremony).

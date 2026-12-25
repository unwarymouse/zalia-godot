# RESEARCH — fidelity-polish bundle (11 small items)

Research-only pass, 2026-07-10. Ground truth read from `ZALiA-src/scripts/*.gml`
(same content as `extracted/code/gml_Script_*.gml` — the extraction is a verified
1:1 mirror, see `EXTRACTION_FIDELITY_AUDIT.md`; cite either name, the basename
greps both). Port state read from `godot/scripts` / `godot/world` / `godot/ui`
at HEAD. Each section is self-contained for an independent coding slice:
GM truth → port today → exact delta → probe pin → size.

**Premise corrections up front** (details in the sections):

- **§9 PBag counter — the DEFERRED premise is WRONG.** GM's pause ITEM tab has
  NO P-Bag counter (its three icon counters are lives / keys / kakusu —
  `PauseMenu_Create.gml:210-237`, `PauseMenu_update.gml:56-69`). The port's
  three counters already match GM exactly. Recommend closing DEFERRED.md:213.
- **§1 boss gravity — partially stale.** Only Helmethead + Gooma still apply
  port-invented gravity; Rebonack/Carock/Barba/Thunderbird/Ganon do not
  (session-20+ rework). The hand-tuned spawn offsets, however, are all still
  live in `main.gd` and all but one are wrong.
- **§4 Wizard teleport — the shipped GM default is case 2**, not case 0/1:
  `init_mod_control_props.gml:414-416` assigns 0, then 1, then **2** (last
  write wins) = "teleport in any mappage with room-edge padding".
- **§8 door leaf** — the leaf tiles come from **ts_Man_made_1a_WRB** (the
  "tileset-7" in older notes is the `dl_tileset` slot index, not the asset);
  tsrc $D8/$D9 = 216/217 ✓.
- **§11 Spawner_Rock** — quest-1 data has **11** SpRoA rows, not 9
  (spawns.json census below).
- **§6 SpikeTrapD** — besides `_SubState`, the port also ignores the authored
  `_Attack_Duration60` (=96f; port hardcodes 64f).

---

## 1. Boss draw-model sweep + Boss_init_2b anchor audit

DEFERRED.md "Combat" §60-61; plan of record = `notes/BOSS_CHAIN_PLAN.md`
Phase 5 (+ §6.11 for the Horsehead-only derivation already done).

### 1.1 The shared GM machinery (verbatim)

- `Boss_init_1.gml:11-17` — placeholder arena: `arena_w = viewW()-$20` (480−32
  = 448 with the widescreen surface; port viewport = 480×270,
  `project.godot:28`), `arena_x = $180` (384).
- `Boss_init_2.gml:6-8` — **arena_x = the spawn row's `_Arena_x` extra** (falls
  back to `g.rm_w_`, the room-centre). Every boss row in spawns.json carries
  `arena_x` already (e.g. PalcA_012 `_Arena_x180`=384).
- `Boss_init_2.gml:13-29` (default case) — find the ceiling above `arena_x`,
  then wall-scan LEFT along that row for `arena_xl`; clamp; `arena_w =
  min((arena_x-arena_xl)<<1, viewW())`; re-centre `arena_xl/xr` symmetric
  about `arena_x`. (Ganon2 has its own case at :33-40.)
- `Boss_init_2a.gml` — `GROUND_Y = get_ground_y(arena_x, ((viewYC()>>8)+1)<<8
  − $18, -1, default)` — the real floor scanned at the **arena centre**.
- `Boss_init_2.gml:70-74` — ArenaGates at `arena_xl-8` / `arena_xr` for every
  boss EXCEPT Thunderbird01 / ShadowLonk01 / Ganon* (port matches:
  `gates_enabled=false` in those three).
- **`Boss_init_2b.gml` (whole file, 10 lines):**

  ```gml
  if (argument0 == -1)
  {   argument0 = (arena_w>>1) - ((arena_w>>1)-abs(x-arena_x));  } // = abs(x-arena_x)
  var _DIR = sign_(global.pc.x<arena_x);
  set_xy(id, arena_x+(argument0*_DIR), y);
  ```

  X ONLY. `-1` = keep the authored |x−arena_x| distance. `sign_(0) == -1`
  (trap #3), so: PC left of arena centre → boss on the **right** side; PC at
  or right of centre → boss on the **left**. **Y is never touched by 2b.**
- **Gravity canon re-verified:** `Boss_update_2.gml` (used by "HorseHead,
  HelmetHead, Gooma" per its own header) calls `updateX()` only — **no
  updateY, no gravity, ever**. Bosses that DO move vertically do it
  explicitly: Thunderbird `updateY()` with a ±$10 oscillating vspd (a bob,
  vspd_grav=0 — `Thunderbird_update.gml:96-110`), Ganon2/3 battle jumps with
  a real `VSPD_GRAV` (`Ganon2_update.gml:309-310,411-428`,
  `Ganon3_update.gml:294`), ShadowBoss PC-style physics (`GRAV_ADD=$3C`,
  `TERMINAL_VELOCITY=4`, `ShadowBoss_init2.gml:48-51`), RebonackA a direct
  hover bob (`RebonackA_update_hover.gml:4` `set_xy(id, x,
  y+get_hover_y_adj(2))`).

Placement sprites (= collision ww/hh at init2 time; `extracted/meta` ids →
`sprites.json` sizes): Horsehead **306 spr_Horsehead_body1A 16×48**,
Helmethead **309 spr_Helmethead_body_1 16×32**, RebonackA **539
spr_Placement_32x32**, Carock **318 spr_Carock_1a 32×48**, Gooma **322
spr_Gooma_Placement 24×48**, Barba **328 spr_Barba_Placement 16×16**,
Thunderbird **333 spr_Thunderbird_Placement 32×80**, ShadowBoss **539 32×32**
(`GameObjectData_Create.gml:825-877`). `ww_/hh_` = halves
(`init_vars_go_1a.gml:15-18`); GM x/y = instance CENTRE; data-spawn (x,y) =
TOP-LEFT (canon #2, round-trips).

### 1.2 Per-boss net anchor (top-left terms, so it maps onto `place_px`)

| Boss | GM X after init2 | GM top-left Y after init2 | GM vertical motion | GML cite |
|---|---|---|---|---|
| Horsehead | arena_x ± \|spawn_xc−arena_x\|, side opposite PC | raw `spawn_yt` (PalcA_012: 168, feet 216) | none | `Horsehead_init2.gml:56` `Boss_init_2b(-1)` |
| Helmethead | same flip as Horsehead (2b(-1), :8) | **GROUND_Y − 32** (ground-snapped!) | none (GM) | `Helmethead_init2.gml:8,112` — `set_xy(id, x, GROUND_Y-hh_)` is the LAST line |
| RebonackA | arena_x ± _DIST; `_DIST = (arena_w>>1) + $28·sign_(arena_w==PAGE_W)` → half-arena **+40 if arena_w==256, −40 otherwise** (sign_(0)=−1); then `facing_dir = -sign_(x-arena_x)` (face centre) | **spawn_yt − 2** ("MOD: seems a little low", :95) | hover bob only | `RebonackA_init2.gml:88-95` |
| Carock v1 | 2b(-1) flip of the authored X (authored far off-arena — he teleports every attack cycle anyway, `sub_state_ATTACK_1D`) | **GROUND_Y(at arena_xl+8) − 48**: `spawn_yt = GROUND_Y-hh; set_xy(..., spawn_yt+yoff)` | teleports; Y pinned to spawn_yt at each attack reset (`Carock_update` :325/:379) | `Carock_init2.gml:36-43` |
| Carock v2 | randomized column inside the half-arena on the PC's side (`:11-23`) | same GROUND_Y−48 | ditto | `Carock_init2.gml:11-23,36-43` |
| Gooma | 2b(-1) flip (:9) | **raw spawn_yt** (PalcE_006: 160, feet 208) — NO ground snap in GM | none | `Gooma_init2.gml:8-9` |
| Barba | raw spawn_xl (never calls 2b) | **starts hidden: `YT_HIDE = viewYB()+8`** (`set_xlyt(id, xl, YT_HIDE)`) | its own rise/descend FSM | `Barba_init2.gml:29-30` |
| Thunderbird | arena_x ± (**viewW_() + ww_ + $10** = 240+16+16 = **272**) — fully off-view, opposite the PC, flies in | raw spawn_yt (PalcG_021: 96) | updateY bob (±1.0 px/f oscillation), dives scripted | `Thunderbird_init2.gml:8-9` |
| ShadowBoss | raw (no 2b, no set_xy) | raw | PC-style gravity | `ShadowBoss_init2.gml` (whole) |
| Ganon1 | raw X | `g.rm_h − hh` top (feet at room bottom); defeated/fought branches re-place (:57-76) | battle scripts | `Ganon1_init2.gml:15,57-76` |
| Ganon2 | **`g.rm_w + 8 + ww_`** centre (fully off the right edge) | `GROUND_Y − hh` top | VSPD_GRAV jumps | `Ganon2_init2.gml:16-17` |
| Ganon3 | raw X (own arena scan, :8-27) | `GROUND_Y − hh` top | updateY | `Ganon3_init2.gml:9,62` |

### 1.3 Port today (all in `main.gd` dispatch, `place_px` = top-left)

| Boss | main.gd | Hand offset | Port gravity? |
|---|---|---|---|
| Horsehead | :2466-2479 | none (raw — Phase-5-derived, correct except the side-flip) | no (`boss_horsehead.gd:84`) |
| Helmethead | :2455-2464 | none (raw) | **YES — port-invented** (`boss_helmethead.gd:87-94`: `step_y_44` + VSPD_INC, land-snap `yt -= (yt+HH)&7`) |
| Rebonack | :2445-2453 | **y−16** | no (`base_y` hover) |
| Carock | :2422-2433 | **x clamped ≥16, y−32**; `_ground_y = yt+HH` derives the floor FROM the offset spawn (`boss_carock.gd:155-159`) | no (teleporter) |
| Gooma | :2434-2443 | **y−32** | **YES — port-invented** (`boss_gooma.gd:105-113`, +2 grav, terminal 80, land-snap) |
| Barba | :2392-2400 | none | no (own HIDE/RISE FSM, starts HIDE ✓) |
| Thunderbird | :2401-2410 | **y−40 (clamped ≥24)**; X raw (no off-screen re-anchor) | manual dive vel only |
| Ganon | :2411-2420 | **x,y clamped ≥32, y−32** (single-skull stand-in) | no |
| ShadowLonk | :2481-2492 | none (raw ✓) | PC-style ✓ |

### 1.4 Exact deltas (the audit's punch list)

1. **Side-flip missing everywhere** (incl. Horsehead): implement
   `Boss_init_2b` in `BossDirector` (it already owns `arena_x`) — given the
   spawn centre and the PC x at seal time, `xc = arena_x + |spawn_xc-arena_x| *
   (+1 if pc.x < arena_x else -1)`; per-boss argument overrides: Rebonack
   `(arena_w>>1) ∓ 40`, Thunderbird `272`.
2. **Helmethead**: remove the gravity block; place top-left =
   `ground_scan(arena_x) − 32` at spawn (use `player.solid` +
   `get_ground_y`-equivalent, scanning down from the view band like
   `Boss_init_2a`). Rest position today is *approximately* right only because
   the invented gravity lands on the same floor.
3. **Gooma**: remove the −32 and the gravity; place raw. GM Gooma stands at
   the authored spot from frame 0.
4. **Rebonack**: replace −16 with **−2** (`RebonackA_init2.gml:95`), add the
   ±40 side placement + face-centre.
5. **Thunderbird**: replace −40 with **raw Y**; X = arena_x ± 272 off-view
   (he must FLY IN — GM's intro look).
6. **Carock**: replace −32 with the GROUND_Y scan at `arena_xl+8`:
   `top = ground − 48`. Stop deriving `_ground_y` from the spawn row.
7. **Ganon**: out of this slice — the single-skull is a conscious stand-in
   (DEFERRED "Ganon real 3-form chain"). Record the three formulas above for
   whenever that project lands.
8. **Barba**: GM starts at `viewYB()+8` (below the view) — verify the port's
   HIDE state draws nothing above the lava before rise; placement itself is
   raw-x ✓.

### 1.5 Probe pins

In probe_palace (synthetic room, known floor row):
- `bp_anchor_hh`: Helmethead top == ground−32 with NO vspd applied after 10
  ticks (assert `vspd == 0` and yt unchanged).
- `bp_anchor_gooma`: Gooma yt == authored spawn_yt after 10 ticks.
- `bp_anchor_side`: with a fake PC at x < arena_x, Horsehead xc ==
  arena_x + |spawn_xc−arena_x|; with PC right → the mirror.
- `bp_anchor_tb`: Thunderbird spawn xc == arena_x ± 272, yt == authored.
- Literals to pin: 272 (=240+16+16), −2 (Rebonack), 40 (Rebonack PAGE_W term),
  32/48 (Helmethead/Carock heights).

**Size: M** (BossDirector 2b helper + 6 dispatch edits + 2 gravity removals +
probes + soaks in 5 boss rooms). No extractor work — `arena_x` is already in
the data.

---

## 2. Per-area stat overrides for json enemies

DEFERRED.md:281-283 ("Per-area stat overrides not yet threaded").

### 2.1 GM ground truth — the four `<Enemy>_init2` area switches

Stat tables: `init_data_hp.gml` (`dl_HP`: idx→hp; idx 0→**0**, 8→**12**),
`init_data_xp.gml` (`dl_XP`: idx 0→0, 3→3, 5→5, $0A→10, $0E→**30**).
`g.area_name` compares against area constants (port equivalent:
`GameObj.area_prefix`, main.gd:2230).

**Ache** (`Ache_init2.gml:27-50`, ver 1 only):

| area | field | GM value | base (`GameObjectData_Create.gml:961` Ache01: hp_idx 3, atk 1, xp_idx 3) |
|---|---|---|---|
| EastA | ATTACK_LEVEL | **$02** | 1 |
| EastA | XP_IDX | **$05** → 5 xp | 3 |
| TownA | ATTACK_LEVEL | **$03** | 1 |
| TownA | HP_IDX | **$00** → **hp 0** (dies to any hit) | 3 |
| TownA | XP_IDX | **$00** → 0 xp | 3 |
| TownA | RESPAWN_TYPE | **$00** | 1 |
| TownA | DROP_BITS | **$00** (never drops) | DRPb |

**Deeler** (`Deeler_init2.gml:58-84`):

| ver | area | overrides | base (`:1094-1095` — v1: hp3/atk1/xp2; v2: hp4/atk1/xp3) |
|---|---|---|---|
| 1 | EastA | ATTACK_LEVEL **$03**, HP_IDX **$08**→hp 12, XP_IDX **$05**→5 | |
| 2 | EastA | HP_IDX **$08**→hp 12, XP_IDX **$0A**→10 | |

**Moa** (`Moa_init2.gml:32-42`, ver 2 + TownA only): palidx PUR (re-applied),
XP_IDX **$0E**→**30 xp** (base v2 xp_idx 16→50), DROP_BITS **$00**.

**Bago** (`Bago_init2.gml:30-35`, ALL vers): WestA → ATTACK_LEVEL **$02**
(base 3), XP_IDX **$03**→3 xp (base xp_idx 5→5).

Note the prompt's list missed: Ache TownA atk **3** + respawn 0 + drop 0, and
Deeler EastA atk **3**.

### 2.2 Port today

- Stats come from `enemies.json` (Ache01 hp3/xp3, ver2 hp8/xp10; DeelA
  hp3/xp2, ver2 hp4/xp3 — bases all GM-correct) via `EnemyAmbush.make`
  (`enemy_ambush.gd:48-67`) / `EnemyFloat._def_for` (Moa v1 8/10, v2 48/50 —
  `enemy_float.gd:91-92`) / `EnemyBago.make` (`enemy_bago.gd:34`
  `set_vitals(3, 20 if v2 else 5)` — GM-correct base).
- `attack_level` comes from `combat.json` rows via `GameObj.set_combat`
  (`game_obj.gd:198`).
- **NO area overrides exist for any of the four.** The machinery is there:
  `GameObj.area_prefix` is set before `_populate_spawns` (main.gd:2230) and is
  already consumed by `enemy_bot.gd:51/81`, `enemy_walker.gd:230`,
  `enemy_bubble.gd:117` — this slice extends the same pattern.

### 2.3 Fix shape

In `_make_regular_enemy` after `set_combat` (or in each family ctor, matching
where Bot does it): a small const table keyed `(obj, ver, area_prefix)` →
`{hp, xp, atk, drop_off, respawn}`; apply hp/xp via `set_vitals`, atk via
`attack_level`, drop via `drop_class = ""`. Values verbatim from §2.1
(hp/xp already resolved through the tables: Ache TownA 0/0 atk3 no-drop
no-respawn; Ache EastA atk2 xp5; Deeler EastA v1 12/5 atk3, v2 12/10;
Moa v2 TownA xp30 no-drop; Bago WestA atk2 xp3).

### 2.4 Probe pin

probe_enemy_ai: construct each of the four with `GameObj.area_prefix` forced
to the override area and assert the literals (e.g. `ache_town.hp == 0 and
ache_town.xp == 0 and ache_town.attack_level == 3`; `bago_west.attack_level
== 2 and bago_west.xp == 3`; `deeler_east_v2.hp == 12 and xp == 10`;
`moa2_town.xp == 30`). Reset area_prefix after.

**Size: S.**

---

## 3. Zora ledge-pace + Aruroda movement (`Enemy_update_2/3`)

DEFERRED.md:43,47.

### 3.1 GM ground truth — the shared pacer, decoded

**`Enemy_update_2.gml` (whole file — "Used by: Aruroda, Zora"):**

```gml
if (counter&$40) exit;               // move 64f, pause 64f, alternating
if!(counter&$3F)                     // first frame of each move period
{
    var _C1 = $18;                   // facing right: $18
    if(!facing_dir) _C1 += $10;      //  facing LEFT (-1 is FALSY): $28
    _C1 = wINwAll(x-_C1,$30, 0,cam_x_range());   // room-range containment test
    if (counter&$80 && _C1) frwd_bkwd = -facing_dir;  // 2nd period: back up
    else                    frwd_bkwd =  facing_dir;
}
if (frwd_bkwd) hspd =  ($08*facing_dir)&$FF;         // frwd_bkwd == +1
else           hspd = (($10*facing_dir)&$FF) ^ $FF;  // frwd_bkwd == -1 (~x = -x-1)
```

- `wINwAll(ax,aw,bx,bw)` = `ax>=bx && ax+aw<=bx+bw` (window fully inside);
  `cam_x_range() = cam_xr_max()-cam_xl_min()`. So `_C1` ≈ "is the $30-wide
  band starting $18/$28 left of me inside the room's camera span" — an
  edge-proximity gate on the back-up move, NOT a ledge probe.
- **The ±1-truthiness makes the speeds asymmetric by facing** (traps #1):
  - facing **+1**: periods with `frwd_bkwd=+1` → hspd $08 = **+0.5 px/f**
    (forward); back-up periods → `~$10` = $EF = **−1.0625 px/f**.
  - facing **−1**: "forward" assigns `frwd_bkwd=-1` → falsy → hspd
    `($F0)^$FF` = $0F = **+0.9375 px/f (i.e. BACKWARD, away from facing)**;
    the "back-up" periods give `frwd_bkwd=+1` → hspd $F8 = **−0.5 px/f
    (toward facing)**. This inversion is the authentic shipped behavior —
    port it as written, don't "fix" it.
- Cycle: counter bits — move during $00-3F and $80-BF, frozen $40-7F/$C0-FF.
  Direction re-decided only at counter ≡ 0 (mod 128 within move windows:
  counter==0 and ==128).

**`Enemy_update_3.gml` (whole file — "Aruroda, Tonne, Zora") — vertical:**

```gml
if (vspd<$80 && cs&$4) { solid_clip_correction(vspd && vspd<$80); vspd=0; exit; }
if (vspd&$80 || !(cs&$4)) { if (vspd&$80 && cs&$8) vspd=0; updateY(); }
```

Grounded → clip + stop; airborne → `updateY()` fall (both set `VSPD_GRAV=2`
→ 0.125 px/f², `Zora_init2.gml:21-22` / `Aruroda_init2.gml:14-15`). So the
pacer CAN walk off a ledge and falls — "ledge pace" = pace + gravity, there
is no ledge-turn.

**Zora lifecycle** (`Zora_update.gml`): `timer`>0 = STANDING tall (BodyHB/cs
swap :4-13; timer decremented by the framework,
`update_GameObjectMgr.gml:36`); stand triggered by `if(!g.counter1) timer =
$50` (:74 — 80f tall every 256f); **while not standing**: `counter++` +
`Enemy_update_2()` (:72-77) — i.e. Zora paces only while ducked. `hspd = 0`
every frame AFTER updateX (:68) — the pacer rewrites it next tick. Facing:
`dir_to_pc` every 64f (:65). Shooting: at `!(g.counter1&$3F)` a coin-flip
(`rand()&1`) arms `shoot_timer=$A` (:17-21); on expiry spawns Bullet2 with
the **mod_ZoraProjectileXY=1** mouth-accurate spawn (default 1,
`init_mod_control_props.gml:362-363`): standing → x (right) / x−8 (left),
_yt = yt+4; ducked → x+8 / xl, _yt = y (:90-106).

**Aruroda lifecycle** (`Aruroda_update.gml`): every frame `counter++` +
`Enemy_update_2()` (:49-51 — paces constantly, no stand phase);
`Enemy_update_3()` vertical (:7); facing `dir_to_pc` every 64f (:46); eye
opens when `(dl_RandomOG[1+idx]^$FF)&$FC == 0` (4/256 chance) → 32f
(`DUR_EYE_OPEN=$20`); tail-forward when `RandomOG[2+idx]&$3F == 0` (1/64) →
16f; the fireball fires at exactly `tmr_tail_forward == DUR_TAIL_FORWARD-8`
gated on `ocsH2` + GOC pool (:55-64). Eye-closed = shield-all
(`GOB_shield_collision_1a`, :11-16), pierced only by `f.items&ITM_SWRD`.

### 3.2 Port today

`enemy_emplace.gd` — `_tick_zora` (:537-550) and `_tick_aruroda` (:322-336):
timers/shots/facing are ported (Zora 80f stand, coin-flip shot, mouth spawn
approx; Aruroda 4/256 eye, 1/64 tail, fire at tick 8) but **hspd is never
set — both are stationary**, and there is no Enemy_update_3 fall (a Zora
spawned over a gap would float).

### 3.3 Fix shape

Add a shared `_pace_tick()` to EnemyEmplace implementing §3.1 verbatim
(counter windows, the `_C1` room-band test against `solid_w<<3`, the
truthiness-asymmetric speed table as four literal cases) + `step_x_44` when
`!(cs&3)`, and a `_fall_tick()` (Enemy_update_3: grounded→vspd 0, else
step_y_44 with grav 2). Zora calls pace only when `timer == 0`; Aruroda
every frame. Keep the port's existing shot/eye code untouched.

### 3.4 Probe pin

probe_enemy_ai, flat synthetic floor: run a facing-right Zora (timer forced
0) 256 ticks and pin the displacement pattern: net +32px over counter
$00-3F (64f × 0.5), 0 over $40-7F; with counter forced to $80 and the room
band satisfied, hspd byte == $EF. Facing-left case: hspd byte == $0F on the
"forward" window (the inversion literal). Aruroda: same helper, plus an
off-ledge spawn falls (yt increases) and clips to the floor.

**Size: M** (small code, but the truthiness table + windows need the probe
trace to get right).

---

## 4. Wizard / Mago teleport targeting

DEFERRED.md:48.

### 4.1 GM ground truth

**Wizard** (WizaA, `Wizard_update.gml`) — counter counts DOWN from $FF;
phases: $FF-C0 hidden (64f), $BF-80 solid+dangerous (`behavior=1`), shot at
exactly counter==$B0 (`GOC1_create` SoundWave at xl+$D / xl−$6, yt+$10,
:25-38), $7F-40 flicker, at counter<$40 → **teleport** (:57-93):

- case 0 (OG): `_xl = rand(); if (_xl>=$E0) _xl >>= 1; _xl += $100` —
  page-1-locked ($100-$1FF band).
- case 1: `_x = g.view_xl_og + irandom($100)` clamped to cam range +
  `prevent_spawn_in_pc`.
- **case 2 (SHIPPED DEFAULT** — `init_mod_control_props.gml:414-416`, last
  assignment wins**):**

  ```gml
  var _PAD = PAGE_W>>2;                             // 64
  var _x = max(cam_xl_min()+_PAD, g.view_xl_og);
  var _W = min(_x+PAGE_W, cam_xr_max()-_PAD) - _x;  // ≤256 window
  _x += irandom(_W);
  set_xy(id, _x,y);
  prevent_spawn_in_pc(id);
  ```

  i.e. a ≤256-wide window anchored at `max(room_left+64, OG-view-left)`,
  right-capped at `room_right_cam − 64`. `g.view_xl_og = clamp(pc.x−128, 0,
  rm_w−256)` (the OG 256-view left edge — same quantity the Stalfos-chain
  port already uses). `prevent_spawn_in_pc.gml`: if the new spot overlaps the
  PC body → relocate to exactly `pc.x + (ww_+8)·sign_(x−pc.x)`.
- Counter resets to 0 → wraps to $FF next frame (cycle = 256f).

**Mago** (`Mago_update.gml`) — counter down; $FF-E0 fade-in, $DF-C0 solid
(casts Flame1 at counter==ATK_CUE−2==$D0; `ATK_CUE=$D2`,
`Mago_init2.gml:13`; **mod_MAGO_ADJ1=1 default** → flame spawn_xl = `x +
4*facing_dir − ww_`, flame hspd $C·facing = 0.75 px/f), $BF-A0 fade-out,
$9F-00 gone (160f); teleport at counter==0 (:121-187):

```gml
var _RAND = rand();
var _x = g.view_xl_og + _RAND + ww_;      // view-based, NOT pc-centred
// mod_MAGO_ADJ3 (SHIPPED 1, init_mod_control_props.gml:410-411):
if (g.mod_MAGO_ADJ3 && _RAND&$1 && instance_number(object_index)==1)
{   _x = clamp(_x, global.pc.x-$30, global.pc.x+$30);   // ±48 half the time
    _x = clamp(_x, ww_, g.rm_w-ww_);  }
// mod_MAGO_ADJ2 (SHIPPED 0 — the ground-scan branch is OFF)
set_xy(id, _x,_y);
```

### 4.2 Port today (`enemy_caster.gd`)

- `_tick_wizard` (:200-219): phases/shot cadence GM-shaped ✓, but teleport =
  `player.xl - 240 + (randi()&255) + 64` (a pc-centred [pc−176, pc+79]
  band), clamp to room ±16/32, and a `<24px → +48` nudge for
  prevent_spawn_in_pc.
- `_tick_mago` (:181-196): teleport = `player.xl + 8 - 128 + (randi()&255)`
  — pc-centred approximation of view_xl_og; **no ADJ3 ±48 clamp**, no
  `ww_` term, no exact prevent_spawn_in_pc displacement.

### 4.3 Exact delta

Both should compute `view_xl_og = clampi(player.xl + 8 - 128, 0,
(solid_w<<3) - 256)` (the port already computes this exact quantity in
`enemy_jumper.gd` for the Stalfos chain — reuse). Then:
- Wizard: `left = maxi(64, view_xl_og)` (cam_xl_min()==0 for scrolling
  rooms; use the room-lock branch `rm_w_/2−240` only if the room is narrower
  than 480); `wleft..wleft+min(256, rm_w−64−wleft)`; `x = left +
  randi()%(W+1)`; prevent_spawn_in_pc = exact `pc.x ± (ww_+8)` displacement,
  not a nudge.
- Mago: `x = view_xl_og + (randi()&255) + ww_`; if `(rand&1) &&` this is the
  only live Mago → clamp to `pc.x ± 48`, then room-clamp `ww_..rm_w−ww_`.

### 4.4 Probe pin

probe_enemy_ai: force `randi` via a seeded stub (or drive the raw formula
with a known byte): pin that with pc at x=500 in a 1024-wide room, Mago
teleport x ∈ [372+ww_, 372+255+ww_] (view_xl_og=372) and the ADJ3 branch
clamps to [452,548]; Wizard case-2 window == [max(64,372),
min(372+256, rm_w−64)]. Pin the prevent_spawn_in_pc displacement literal
`pc.x + (ww_+8)`.

**Size: S.**

---

## 5. Item-drop fall exactness

DEFERRED.md:18.

### 5.1 GM ground truth — `Item_update_vertical.gml` (whole file)

Called every frame from `Item_update` sub_state_IDLE (:77). For every item
except the rescue fairy:

```gml
if (cs&$4)                                    // grounded
{   solid_clip_correction(vspd && vspd<$80);
    if (ITEM_TYPE != STR_PBAG && vspd >= $0E) // landing ≥ 0.875 px/f: BOUNCE
    {   if (vspd >= $30) vspd = $F0;          // hard (≥3.0): bounce -1.0 px/f
        else             vspd = $F7;          //  soft:       bounce -0.5625
        set_xy(id, x, y-1);                   // 1px unstick
    }
    else vspd = $FF;                          // PBag / slow: rest (-1/16)
}
vspd = (vspd+1)&$FF;                          // gravity: +1/16 px/f each frame
updateY();                                    // the 4.4 stepper (updateY.gml)
```

- **Gravity = exactly 1/16 px/f²** (the explicit `+1`; items have
  `vspd_grav == 0` — no assignment anywhere in Item_*, default 0 per
  `init_vars_phys_1a.gml:23` — so `updateY`'s own `vspd += vspd_grav` adds
  nothing).
- **No terminal-velocity clamp** for items (none in the file; drops never
  fall long enough to matter).
- **Landing bounce** (everything except PBags): one bounce at −1.0 px/f if it
  landed at ≥3.0, else −0.5625; then it re-falls and rests.
- At rest the byte oscillates $FF→$00 (rest is stable, no jitter).
- Struck-by-sword scatter: `stun_timer = $30` + `state_DROP` for PBags
  (`Item_update.gml:60-73`) — separate mechanism, already partly modeled.

### 5.2 Port today — `item_pickup.gd:48-75`

Float physics, drops only (`dropped` flag from `game_obj._spawn_drop`):
`_vspd = minf(_vspd + 0.25, 7.0)`, `position.y += _vspd`, land = snap bottom
to the tile it entered. **0.25/f² is 4× GM's accel; the 7.0 cap and the
snap-landing are inventions; no bounce.**

### 5.3 Fix shape

Give ItemPickup byte physics: `var vspd := 0` (byte); per tick if not
grounded (`solid` probe below feet as now): `vspd = (vspd+1)&255; y +=
signed(vspd>>4 with sub-accumulator)` — simplest faithful form is to reuse
`GameObj.step_y_44`'s math (or make ItemPickup extend the same helper). On
landing: implement the §5.1 branch verbatim (bounce vals $F0/$F7/1px lift,
PBag exception via `item_type == "_PBAG"`). Keep authored (non-drop) pickups
frozen as today (GM gravity applies to ALL items, but authored pickups sit
on ground/floats intentionally — the port's `dropped`-only gate is the
already-shipped t7 R2-D11 ruling; keep it).

### 5.4 Probe pin

probe_palace: spawn a drop 40px above a floor; pin frame-exact fall: after n
frames y-displacement == triangular sum of (k>>4) — concretely assert first
movement at frame 16 (vspd reaches $10 = 1.0 → 1px), landing produces vspd
$F7 bounce when impact vspd ∈ [$0E,$2F], $F0 when ≥$30, and a PBag lands
dead with no bounce.

**Size: S.**

---

## 6. SpikeTrapD `_SubState` phase offset

DEFERRED.md:231.

### 6.1 GM ground truth

`SpikeTrapD_init1.gml:11-15`: `sub_state_IDLE=0, COOLDOWN=1, ATTACKING=2;
sub_state = COOLDOWN` (default). Durations: `Cooldown_duration=$60` (96),
`Attack_duration=$40` (64), `Attack_DIST=$10`, `Attack_SPEED=$2` (:24-31).

`SpikeTrapD_init2.gml:23-29`: the `_SubState` extra sets `sub_state =
str_hex(<suffix>)`. Then the switch at :100-113 **seeds the matching timer**:

- `_SubState1` → COOLDOWN, `Cooldown_timer = Cooldown_duration` (jab after
  the full cooldown).
- `_SubState2` → ATTACKING, `Attack_timer = Attack_duration` (jabbing FROM
  ROOM LOAD, already extending).

`SpikeTrapD_update.gml`: COOLDOWN counts down (retracting toward spawn at
2px/f, :27-46) → at 0 plays `Attack_SOUND` + ATTACKING (:17-23); ATTACKING
extends to `spawn±Attack_DIST` at 2px/f, holds, at 0 clears the spike grid →
COOLDOWN (:57-77). With both durations authored $60 (see data below) the
full period is 192f; `_SubState2` traps run **96f out of phase** with
`_SubState1` traps → the authored alternating wave.

The `_Cooldown_Duration`/`_Attack_Duration` extras are parsed at init2
(:31-45) — **the MazIs walls author `_Attack_Duration60` = 96f, not the
64 default.**

### 6.2 The data (spawns.json, post loop-unroll)

- **MazIs_162** — 6 traps x∈{192,256,320,384,448,512}, all
  `_Cooldown_Duration60 _Attack_Duration60` and alternating
  `_SubState2 / _SubState1 / 2 / 1 / 2 / 1`.
- MazIs_168 (6 traps) / MazIs_169 (4) — `_SubState01` (=1, the default
  phase) + both durations $60.
- MazIs_161 — 1 trap, no _SubState/durations (defaults).

### 6.3 Port today — `spike_trap_d.gd:33-62`

Parses `_Spike_Count` + `_Attack_Direction` only; hardcodes `cooldown_dur =
96, attack_dur = 64, timer = cooldown_dur`. So (a) all six MazIs_162 traps
jab in sync, (b) the jab phase lasts 64f instead of the authored 96f (total
period 160f vs GM 192f — the wave drifts even ignoring phase).

### 6.4 Fix shape

In `make()`: parse `_SubState` (str_hex suffix → 1|2), `_Cooldown_Duration`,
`_Attack_Duration` (hex suffixes). Seed: state=ATTACKING+`timer=attack_dur`
for 2; state=COOLDOWN+`timer=cooldown_dur` for 1 (matching whatever state
enum the file uses — today it models phase with a single `timer` + a bool;
extend to the two-phase seed).

### 6.5 Probe pin

probe_palace: two traps made from synthetic rows `_SubState1`/`_SubState2` +
`_Attack_Duration60`: pin that at tick 0 the `2` trap is displaced from
spawn within 8 ticks while the `1` trap has not moved; the `1` trap first
leaves spawn at tick 97; both use attack_dur == 96.

**Size: S.**

---

## 7. Regenerating BREAK__03 block (code 168 / TID_BREAK3)

DEFERRED.md:405-412. Rooms: **EastA_138 + TownA_111** (the only two maps
with a `BREAK__03` tile layer — `scene_loader.gd:229-235` maps the layer
name to code 168; layer grep over `godot/data/rm_tile_data/*/*.json`).

### 7.1 GM ground truth — `tile_data_init.gml:825-1045` (the TID_BREAK3 block)

2×2 block (rc offsets 0000/0001/0100/0101), 8 frames, loop byte $FF. Frame
cue arithmetic (cues accumulate: `_cue += n` between frames):

| # | cue (frame count) | tsrc (TL,TR,BL,BR) | tileset | solid | unique (re-break code) | hidden |
|---|---|---|---|---|---|---|
| 1 reset/unbroken | $01 | `TSRC_BREAK3_A` = 82 83 92 93 | **ts_Man_made_7a_WRB** | TID_SOLID1 | TID_BREAK3 | $11 flag |
| 2 cracked | $02 | `TSRC_BREAK3_B` = 86 87 96 97 | 7a | **0** | **0** | $11 |
| 3 dust | $0A (10) | `TSRC_BREAK1_C` = 4F 4F 5F 5F | **ts_Man_made_1a_WRB** | 0 | 0 | $11 |
| 4 empty | $12 (18) | 00 00 00 00 | (ts 0) | 0 | 0 | **00** |
| 5 dust (regrow) | $92 (146) — **+$80 regen delay** | 4F 4F 5F 5F | 1a | 0 | 0 | $11 |
| 6 cracked | $9A (154) | 86 87 96 97 | **7a** | 0 | 0 | $11 |
| 7 unbroken | $9F (159) | 82 83 92 93 | 7a | **TID_SOLID1** | **TID_BREAK3** | $11 |
| 8 end | $A0 (160) | (same) | 7a | SOLID1 | BREAK3 | $11 |

Constants verbatim from the block + `ZALiA.project.gmx:16770-16904`
(TID_BREAK3=$A8=168, TSRC_BREAK3_A/B, TSRC_BREAK1_C).

Trigger: `break_block.gml` (sword+glove path) handles **160 and 168
identically** — writes the struck cell's break code into a free
`dg_tile_anim` slot with **frame num = 1** (0-based → starts at the CRACKED
frame, cue 2) and clears solid+break for the 2×2 immediately (:20-43). The
regen frames then RESTORE solid + the 168 break code at cue 159 — the block
regrows re-breakable ~128 frames after vanishing ("About 2 seconds" per the
`_cue += $80` comment).

### 7.2 Port today — `godot/world/tile_world.gd`

- `ANIM_SEQ` (:94-132) has 163, 171, 160 — each frame `[cue, tsrc×4, solid,
  break_code]`, all rendered from the single `ANIM_BG =
  "ts_Man_made_1a_WRB"` atlas (:92).
- `smash_block` (:301-330) — the sword path — clears the 2×2 permanently and
  plays `spawn_anim(160, ...)` for BOTH 160 and 168 (comment at :319 admits
  it: "renders as this standard break; regrow deferred").
- `write_tile` already re-arms break codes for {160,163,168,171} (:63-73) —
  the re-break write path exists.

### 7.3 Fix shape (the "168 addition")

1. Add a per-frame **tileset field** to ANIM_SEQ frames (5th element,
   default ANIM_BG) and have the frame renderer pick the atlas per frame —
   the only render change (168 needs 7a for frames 1-2/6-8, 1a for the dust).
   The 7a atlas ships already (`godot/assets/tilesets/ts_Man_made_7a_WRB.png`).
2. Add the 168 entry: frames
   `[2,(86 87 96 97),0,0,7a] [10,(4F 4F 5F 5F),0,0,1a] [18,(0,0,0,0),0,0]
   [146,(4F 4F 5F 5F),0,0,1a] [154,(86 87 96 97),0,0,7a]
   [159,(82 83 92 93),1,168,7a] [160,(82 83 92 93),1,168,7a]`
   — starting at cue 2 replicates GM's frame-num-1 seed; the final frames
   restore solid AND the break code via the existing `[.., solid,
   break_code]` machinery (`write_tile`), then the slot frees intact
   (loop:false, one-shot forward — GM's regen is forward frames, not the
   171-style reverse).
3. In `smash_block`: when the aligned block's code is 168, do NOT
   permanently erase — clear solid/break for the 2×2 (as break_block does)
   and `spawn_anim(168, ...)` instead of `spawn_anim(160)`.

Careful: TSRC nibbles = atlas col=low, row=high (tile_world:86 comment) —
$82 = row 8 col 2 of the 7a atlas.

### 7.4 Probe pin

probe_palace, synthetic grid: smash a 168 block → solid drops immediately;
at counter 18..145 the cells are empty; **at counter 159 the 2×2 is solid==1
AND break_tiles==168 again**; smash it a second time and it breaks again.
Pin literals 2/10/18/146/154/159/160 (cues) + the $80 gap.

**Size: S-M** (S once the per-frame tileset field exists; the field itself
touches the anim renderer — test 163/171/160 stay byte-identical).

---

## 8. Town door-leaf art (load-time stitch spec)

DEFERRED.md:89-94.

### 8.1 GM ground truth

- **Leaf assembly** — `g_create_sprites.gml:552-611`: `TownDoor1_SPR =
  sprite_create_with_tiles(...)` from tileset **`ts_Man_made_1a_WRB`**
  (:555), base tsrc `$D8` (216): a **2-wide × 4-tall** grid (rc offsets
  00,01 / 10,11 / 20,21 / 30,31 = 16×32 px) of tile $D8, EXCEPT the cell at
  rc "20" (row 2, col 0 — left column, 3rd row) which is `$D8+1` = **$D9
  (217), the doorknob** (:585-589). No flips.
- **Draw** — `NPC_draw_door.gml:13-27` (NPC_4/NPC_5 only, gated on
  `door_draw_state`):
  - any open state: the SPAN — `spr_1x1_WHT` stretched DOOR_W×DOOR_H at
    (door_draw_x−8, door_draw_y−16), colored
    `get_pal_color(p.pal_rm_curr, DOOR_PI, "B")` — the **"B" column color of
    the DOOR_PI palette**, i.e. the house's own dark interior tone, NOT
    near-black.
  - `door_draw_state_OPEN1` (half open) additionally draws the **LEFT half
    of the leaf at the RIGHT half of the opening**:
    `pal_swap_set(palette_image, DOOR_PI); draw_sprite_part(TownDoor1_SPR,0,
    0,0, DOOR_W>>1,DOOR_H, _xl+8,_yt); pal_swap_reset()` — an 8×32 strip
    (leaf column 0, which contains the knob) tinted through DOOR_PI.
- **DOOR_W/H** = $10/$20 (`init_vars_NPC.gml:36-37`).
- **DOOR_PI** — `NPC_init2.gml:296-309`: find the tile at
  `((DOOR_XC>>3)-1, DOOR_YC>>3)` whose tsrc is $D8/$D9 in ts_Man_made_1a_WRB
  (`tile_find_depth_by_tsrc`), map its layer depth → palette index via
  `p.dg_depth_pi[#idx,1]` (per-room per-layer palette registry,
  `p_init.gml:1057-1058`); fallback `global.PI_BGR2`.

### 8.2 Port today

`npc.gd:935-948`: door_state>0 → `draw_rect` at the pinned door rect,
`Color(0.03,0.03,0.03)` (near-black), full width for state 2, LEFT-half
width for state 1 — no leaf, no house tint (the :943 comment records the
gap). Ceremony timings/geometry already GM-keyed (door_xc, ground_y−8−32).

### 8.3 Coding spec (load-time stitch)

1. **Stitch the leaf texture** (static, once): load
   `res://assets/tilesets/ts_Man_made_1a_WRB.png`; blit a 16×32 image from
   8×8 cells — tsrc nibble decode col=low/row=high → tile $D8 = atlas
   (col 8, row 13) i.e. px rect (64,104,8,8); tile $D9 = (72,104,8,8).
   Layout: all 8 cells = $D8 except (x 0, y 16) = $D9. Cache as
   `static var _leaf_tex` (the `_zora_tex` pattern in enemy_emplace.gd:81
   is the model).
2. **Tint**: the tileset art is W/R/B-keyed (WRB naming) — same key scheme
   `Palette.mob_material`/`baked_mob_texture` already remap
   (`palette.gd:93-151`). For a first slice, tint via the scene's tile-layer
   material: at spawn, find the TileMapLayer whose cell at
   `((door_xc>>3)-1, ground_row)` uses atlas coords (8,13)/(9,13) (the GM
   depth scan) and reuse **that layer's material** on the leaf draw + read
   the span color from its palette table ("B" slot,
   `Palette.layer_palette`). Fallback: the PI_BGR2 field material. If layer
   introspection is awkward, `Palette.baked_mob_texture`-style baking with
   the layer palette's 4 colors gives the same pixels without a material.
3. **Draw** (replace npc.gd:944-948): state≥1 → span rect DOOR_W×DOOR_H in
   the B-column color; state==1 → also `draw_texture_rect_region(_leaf_tex,
   Rect2(dx+8, dy, 8, 32), Rect2(0,0,8,32))` with the tint from (2).
   (State 2 = span only, exactly GM.)

### 8.4 Probe pin

Visual-only (no display headless) — pin the data instead: probe_ui or
probe_palace asserts `_leaf_tex` is 16×32 and that the pixel at (2,18) ≠
pixel at (2,2) (knob cell differs from plank cell), plus the door span color
== the resolved layer-palette "B" entry, not Color(0.03,0.03,0.03).
End-of-batch eyeball item: half-open leaf visible with the house's color.

**Size: S-M** (S for stitch+draw; the M risk is the DOOR_PI layer-material
lookup).

---

## 9. PBag counter — PREMISE WRONG, recommend closing

DEFERRED.md:213 claims the pause ITEM tab should show a P-Bag count.
**GM shows no such counter:**

- The ITEM tab's icon counters are built at `PauseMenu_Create.gml:210-237` —
  exactly three rows: `SPR_ICON_PC1` (lives), `SPR_ICON_KEY`, `SPR_ICON_KSU`
  (kakusu).
- They're refreshed at `PauseMenu_update.gml:56-69`: lives, `f.kakusu_count`,
  and keys (`get_key_count` or "A" for the skeleton key). No P-Bag row.
  `PauseMenu_draw_inventory.gml` draws only those rows (:59-80).
- `f.dm_PBags` exists for **persistence and rando bookkeeping**, not display:
  `data_spawn.gml:181-191` counts authored P-Bags at boot
  (`f.dm_PBags[?_Count]`) and registers each with `_Acquired = 0`;
  `Item_update_1.gml:294` marks `_Acquired = true` on pickup;
  `item_acquired.gml:54-56` is the respawn suppressor; the only readers
  beyond save/load are FileSelect **rando** surfaces
  (`FileSelect_build_surfaces_2.gml:227-232`) — out of scope by the
  2026-07-04 rando decision.

**Port**: pause counters already = lives / keys / kakusu
(`ui/pause_menu.gd:865-876`) — GM-exact. P-Bag pickup persistence is covered
by `SaveGame.mark_consumed` (`item_pickup.gd:131-132`), the functional
equivalent of `_Acquired`.

**Action**: delete/annotate DEFERRED.md:213 (cite this section). If a
per-save "P-Bags collected" stat is ever wanted for parity with
`f.dm_PBags[?_Count]`, it's a 5-line SaveGame counter — but nothing in GM
displays it. **Size: N/A (doc-only).**

---

## 10. Service gradual StatRestore drain

DEFERRED.md:95-97.

### 10.1 GM ground truth

- **Arm**: dialogue `SUB_STATE_ACTN1`, `update_Dialogue.gml:727-744` —
  HEART service: `g.StatRestore_timer_hp = max(get_stat_max(STR_Heart), $FF)`
  (only if not already full); MAGIC likewise `_mp`. (The line numbers in the
  DEFERRED entry, 590-599, are the extracted-file offsets of this same
  block.) Timer constants: `g_Create.gml:3068-3070`
  (`StatRestore_DURATION1=$30` is the LevelUp top-up amount, not this path).
- **Freeze**: `NPC_update_2.gml:60-74` — UP inside DoorHB sets
  `gui_state_DIALOGUE2`, `pc.in_restore_house = true`, `g.pc_lock =
  PC_LOCK_ALL`. `PC_update_2a.gml:1` — `if (in_restore_house) exit` — the PC
  is not pose-updated/drawn while inside. Both released when the dialogue is
  destroyed (`update_Dialogue.gml:966-968`: `g.pc_lock=0;
  in_restore_house=false`).
- **Drain**: `update_stat_restore.gml` (called every gameplay frame,
  `g_Step_A2.gml:28` — i.e. it ticks AFTER the dialogue closes, during live
  play):

  ```gml
  if (_TIMER&$1  && StatRestore_timer_hp) { adjust_stat(2,0);  // +2 hp odd frames
      if (f.hp==_MAX_HP) timer_hp=0; else timer_hp--; }
  if (!(_TIMER&$1) && StatRestore_timer_mp) { adjust_stat(0,2); // +2 mp even frames
      if (f.mp==_MAX_MP) timer_mp=0; else timer_mp--; }
  ```

  `_TIMER = g.counter1` (mod_STAT_RESTORE_1 ships **1** →
  actually `g.counter0`, `init_mod_control_props.gml:147-148`). While either
  timer is live, `_CursorSpellMenu` re-plays whenever it isn't already
  playing (:34-35). **Rate = +2 per 2 frames = 1 hp (or mp) per frame
  average**; a 0→128 full heal ≈ 256 frames (~4.3s) of gameplay after the
  box closes. Timer armed to ≥$FF is a safety cap, not the duration.

### 10.2 Port today

`npc.gd:740-747` (serve press) → `main.gd:163-173 house_service`: **instant**
`Player.hp = Player.HP_MAX` / `mp = MP_MAX` + one `_House01` sound.

### 10.3 Fix shape — the drain already exists twice in the port

- `restore_fairy.gd` header (:10-14) documents its Sub.RSTR drain: +2 hp
  every odd counter frame + `_CursorSpellMenu` — the palace fairy IS this
  exact GM mechanism.
- `ui/level_up_menu.gd:_tick_stat_restore` (:228-241) — parity-alternated
  +2 hp/mp.

Slice: replace the instant set in `house_service("life"/"magic")` with
arming a `Main` (or Player-static) `restore_hp/mp` pair drained in the main
tick loop exactly as restore_fairy does (odd→hp+2 / even→mp+2,
`_CursorSpellMenu` while active, stop at max). Keep `"save"` instant. The
freeze needs nothing new — the served window (`_pc_hidden` +
`in_restore_house` model, npc.gd:743) already covers the dialogue span;
GM drains UNFROZEN after the box closes, which falls out naturally.

### 10.4 Probe pin

probe_ui (or probe_palace): serve a "life" house at hp 10/HP_MAX 64 → after
the box closes, hp increments +2 on alternating ticks (pin hp==12 after the
first odd tick, ==64 after exactly 54 ticks of drain), and the drain stops
dead (`restore_hp==0`) at max.

**Size: S.**

---

## 11. Spawner_Rock (SpRoA) edge-stream

DEFERRED.md:39.

### 11.1 GM ground truth

**`Spawner_Rock_init2.gml:34-48` — the Y-offset table (verbatim):**

```gml
dl_YOFF = { $00, $10, -$10, -$20, -$30, -$40, $00, $10 };   // $DC47-DC4E
for (i) dl_YOFF[i] += $3;   // and += the optional data "_YOFF" extra
```

→ effective offsets from `pc.yt`: **[+3, +19, −13, −29, −45, −61, +3, +19]**
(matches the OG comment `03,13,-0D,-1D,-2D,-3D,03,13`). Projectile = Rock1
ver 1 (obj **243**).

**`Spawner_Rock_update.gml` (whole file):**

- Cadence: fires only when `!(g.counter1&$1F)` — **every 32 frames** (:6).
- Pool gate: `avail_uidx_goc(4)` — needs a free slot among the FIRST 4 GOC
  slots (⇒ max ~4 live rocks); the spawn uses `uIdxSwap_goc` to force that
  slot (:11-14, 36).
- Direction: `_IDX = rand()&$7`; `_DIR = -1`, `+1 if _IDX&1` — 50/50 per
  spawn; **ver 2 (raft crossing): `_DIR = -PlatformRaft.hspd_dir`** (:19-23).
- Spawn point (wide-view branch): `_XL = viewXC() + viewW_()*-_DIR + 4*_DIR
  - 8` — the **view edge opposite the travel direction** (left edge when
  moving right), nudged 4px inward and 8px left; `_YT = pc.yt +
  dl_YOFF[_IDX] + 1` (:26-29). **The spawner's own position is irrelevant**
  (most data rows sit at 0,0).
- The rock: `hspd = $10*facing_dir` = **±1.0 px/f**, depth in front of
  water/fg terrain (:37-42). Rock1 flight = `update_Rock1.gml` →
  `Projectile_update_3a(despawn_offscreen_hor)` with **vspd_adj 0** — a
  dead-flat horizontal streamer that despawns off-view; atk level $01
  (`GameObjectData_Create.gml:3146-3148`).

### 11.2 The data (spawns.json census — 11 rows, not 9)

WestA_030 (240,192), WestA_029 ×2, WestA_240, WestA_093, WestA_078,
EastA_003, EastA_004, MazIs_102, MazIs_120, PalcA_015 — all ver 1; several
tagged `_Strong_Encounter`; most authored at (0,0) (position-irrelevant, see
above). No ver-2 rows in data — ver 2 is raft-spawned (ties into the
`data_Platform`/raft DEFERRED item, not this slice).

### 11.3 Port today

`main.gd:136` maps SpRoA → `["projectile", "", 3, 64]`; `spawner.gd:353-356`
fires a flat bolt `hspd = 32*dir` (**2.0 px/f — double speed**) from **the
spawner's position** — which for the (0,0)-authored rows means bolts stream
from the room corner; cadence 64f (half rate), fixed dir toward Link.

### 11.4 Fix shape

New spawner kind `rock_stream` (the `wosu_edge`/`moby_sky` kinds are the
pattern): every 32f, if under cap, `idx = randi()&7`; `dir = 1 if idx&1
else -1`; spawn at `x = cam_xc + (240 * -dir) + 4*dir - 8` (cam centre from
the camera main already exposes; 240 = viewW_), `y = player.yt +
YOFF[idx] + 1` with `const YOFF := [3,19,-13,-29,-45,-61,3,19]`; projectile
hspd `(16*dir)&255`, vspd 0, no gravity, despawn off-view horizontally;
cap 4 (GM's avail_uidx_goc(4)); z above fg water. Honor a data `_YOFF`
extra additively if present (none authored in quest 1 — checked).

### 11.5 Probe pin

probe_enemy_ai: drive a SpRoA spawner with a stubbed rand byte sequence: pin
YOFF literals (a rock spawned with idx 5 sits at pc.yt−61), the edge x
formula for both dirs, hspd byte $10/$F0, the 32f cadence, and that a 5th
concurrent rock is refused.

**Size: S.**

---

## Summary of premise corrections (for the return report)

1. **§9 PBag counter: wrong premise** — GM's pause ITEM tab has no P-Bag
   counter; port already matches GM. Close DEFERRED.md:213.
2. **§1: "still apply gravity" is stale for most bosses** — only Helmethead
   and Gooma retain invented gravity. The hand offsets ARE all still live;
   all but Horsehead/ShadowLonk/Barba(x) need re-derivation; side-flip
   missing for all.
3. **§4: the shipped Wizard mod default is case 2** (view-window + 64px room
   padding), not case 0 or 1.
4. **§11: 11 SpRoA spawn rows**, not 9; ver-2 (raft) exists only via the
   raft path, no data rows.
5. **§6: the MazIs walls also author `_Attack_Duration60` (=96f)** which the
   port ignores (hardcodes 64) — a second delta beyond `_SubState`.
6. **§8: the leaf tileset is `ts_Man_made_1a_WRB`** (asset name), not
   "tileset-7" (that was the dl_tileset slot index).
7. **§2: two extra overrides the ledger missed** — Ache TownA ATTACK_LEVEL 3
   + RESPAWN_TYPE 0, and Deeler EastA v1 ATTACK_LEVEL 3.

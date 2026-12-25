# SPAWN EXTRAS PLAN — the `_Data` pipeline + the SpawnMarker enemies

Status: **PHASES A-E SHIPPED 2026-07-05 (session 18; suite 7/7 + 8 soaks green).**
Landed: extractor extras capture (§2 — 3104 spawns, 0 legacy-field diffs,
1199 extras rows, 10 unresolved = GM's own broken `_Depth_Depth`/`p.PAL_NPC`
forms), quest-2 leak fix (77 spawns filtered via `Main.spawn_quest_ok`),
per-spawn `_PI` palettes (243) + named fields plumbed, **EnemyBumper Blooby**
(dev-intent named args; probe-pinned bounce/reflect/cooldown math),
**BoBoA** (generic hop, 56hp), **Aruroda** (eye-window armor + tail
fireballs; movement simplified stationary like Zora — DEFERRED),
**Gellzem** (eye-stack pillar + staged death; eye-HB x-nudge ±1 simplified).
probe_enemy_ai Area IX covers it all. Remaining: §4F Eyenocc (stretch,
deferred), BubbA ver-bitflag overhaul (own slice), SpRoA edge-streamer,
§5.1 MazIs eyeball decision below.
Scope: extend `scripts/extract_spawns.py` to capture the per-spawn extra args it
currently drops, plumb them through `spawns.json` → `main.gd` dispatch, then port
the enemies that need them: **Blooby (24 spawns), BoBoA (2), Aruroda01 (7),
GlzmA/Gellzem (3)**, stretch **Eyenocc (1)**. Also fixes two live fidelity bugs
the research surfaced: the **quest-2 spawn leak** and the **dropped per-spawn
`_PI` palettes / `_Direction` params** (BubbA et al.).

---

## 1. GM mechanics (all read + cited)

### 1.1 How data_spawn stores extras (`gml_Script_data_spawn.gml`)

Every arg after `(spawn_data, obj, ver, x, y)` is stored **raw and positionally**:

```gml
var _data_num = 1;
for (var _i = _arg; _i < argument_count; _i++) {
    var _datakey = "_Data" + hex_str(_data_num++);
    ds_map_set(g.dm_spawn, _SPAWN_DATAKEY + _datakey, _val);   // raw string/number
```

**Additionally**, a name ladder parses known prefixes into dedicated keys
(`string_pos` = substring-anywhere; the copy offset is always `len(name)+1`
regardless of where the match was — see the §1.4 quirk):

| extra prefix | stored key | parse | uses in rooms |
|---|---|---|---|
| `_PI<hex>` | `_pal_idx` (via data_spawn_3a) | str_hex | 280 |
| `_Qualified_Quest_Nums<QQ..>` | `_Qualified_Quest_Nums` | string tail (default `"0102"`) | 70×"01", 88×"02" |
| `_Depth<±dec>` | `_Depth` | **`real()` — DECIMAL, signed** | 23 |
| `_Direction<±hex>` | `_Direction` | str_hex(lettersdigits) × sign(`-` present) | 97 |
| `_Speed/_Duration/_Distance/_Timing/_Brightness/_Arena_x/_Treasure_Map/_Spell_ID<hex>` | same name | str_hex | 26/12/8/–/–/16/80/10 |
| `_Strong_Encounter`, `_Lit` | flag = 1 | presence | 172 / 708 |
| `_Sprite<name>`, `_Palette<s>`, `_Dialogue<dk>`, `_Quest_ID<s>` | string tail | — | ~90/–/142/– |
| `Eyenocc_Sequence<s>` | `_Sequence` | string tail | 1 |
| *anything else* (`_HSPD*`, `_XC_MIN/_XC_MAX`, `_YC_*`, `_Min_Y`, `_Size`, `_Type`, `_Clms`, `_SubState`, `_Side`, `_Delay`, `_AgroDistance`, `_Cooldown`, `_Trap_Data`, `_Skull`, `_Projectile_Object`, `_Projectile_Attack_Level`, `_Other_Objects_Can_Press`, `_YOFF`) | **`_DataN` only** | raw string; the CONSUMER parses | ~90 total |
| `_Rando_Hint` | rando | OUT OF SCOPE | 38 |

`str_hex` (gml_Script_str_hex): **uppercase-only** hex table; non-hex chars
shift in a 0 nibble; >8 chars keeps the LAST 8. `val(x, d)` (gml_Script_val) is
**only** undefined→default — it does NOT parse strings.

### 1.2 The quest gate — a LIVE port bug

`GameObject_create`:

```gml
var _val = ds_map_find_value(g.dm_spawn, dk_spawn + "_Qualified_Quest_Nums");
if (... && !string_pos(hex_str(f.quest_num), _val)) { state = 0; return -4; }
```

**88 spawns are `"02"`-only** (quest 2) and must NOT spawn in quest-1 play; the
port currently spawns them (extractor drops the extra). 70 more are `"01"`-only
(they'd vanish in quest 2 — moot while quest 2 is out of scope, but capture both).

### 1.3 `_Direction` is consumed two ways

- **Signed scalar** (most init2s): ±1 facing (e.g. SpDrA, Moa).
- **Bitmask** via `bit_dir` (Bubble_init2): `bit_dir(v & 3)` → hspd_dir
  (1=+1, 2=−1), `bit_dir(v & 12)` → vspd_dir (4=+1, 8=−1); default `10` =
  left+up. NB `"_Direction-1"` → −1 → `& 3 = 3`, `& 12 = 12` → right+down
  (two's-complement all-ones — GM does the same).
  The port must store the RAW parsed value and let each consumer interpret.

### 1.4 The Blooby string-form quirk (MazIs_A:761-765 — the only 5 in the game)

`data_spawn(..., 223, 1, x, y, "_HSPD_Direction±1", "_HSPD"+_val, "_XC_MIN"+hex_str(a), "_XC_MAX"+hex_str(b))`

- The ladder has NO `_HSPD`/`_XC_*` branch → these land **only** in `_Data1..4`
  as raw strings. `Blooby_init2` reads `_Data1..8` positionally as numbers →
  in GM, `sign_("_HSPD_Direction1")` is a mixed-type compare (GMS 1.4: error;
  with "show errors" off, the expression is swallowed → **those 5 Bloobys
  degrade to stationary**). Accident: `"_HSPD_Direction-1"` CONTAINS
  `"_Direction"` → the ladder sets `_Direction` = str_hex("ction-1"
  lettersdigits) = ±1 (lowercase chars shift 0s; the trailing digit survives) —
  correctly signed, but Blooby never reads the named key.
- **DECISION (recommend)**: port the *dev intent* — parse `_HSPD_Direction`,
  `_HSPD`, `_XC_MIN`, `_XC_MAX` by name into the positional slots Blooby
  expects (dir, hspd, then bounds into slots 5/6). The authored patrol bounds
  are clearly deliberate. Flag for the user's GM-vs-port eyeball on Maze
  Island: if GM's Bloobys there are visibly STATIONARY, flip to the degraded
  behavior (one switch in the Blooby ctor).

### 1.5 The enemies

**Blooby (obj 223, parent GOB2, 24 spawns — MazIs/Palc)** — a pogo BUMPER, not
an enemy: no HP, no touch damage, no sword damage.
- `Blooby_init1`: sprites 97/98 (`spr_Blooby_1a_1`/`_1b_1`, alternate on
  `g.counter1 & 8`), 100 (`spr_Blooby_2a_2`, reaction while
  `ReactionAnim_timer & 8`); bounds default to the camera clamp range ± half
  dims; `hspd_PUSHBACK = 48`; `BounceVelocity_BASE = 1.4`, `MIN = 1.3`;
  `ReactionAnim_DUR1 = 47`.
- `Blooby_init2`: `_Data1` sign→hspd_dir, `_Data2` clamp(0,32)→hspd (×dir),
  `_Data3/4` same for vspd (default dir −1, speed 0), `_Data5..8` →
  XC_MIN/XC_MAX/YC_MIN/YC_MAX. ver1 = PI_MOB_PUR, ver2 = PI_MOB_RED, then W/Y
  slots → C_WHT1, B/K → C_BLK1 (a custom 2-tone palette).
- `Blooby_update`: moves 4.4 both axes; **reflects** at the box bounds
  (injects cs bits when `csRgt1X >= XC_MAX + ww_` etc., reverses only when
  moving toward that side); re-faces the PC every 64f while `hspd == 0`.
  Sword: **down-stab** (falling) → Link's `vspd = -max(1.3, |pc_vspd|·1.4)`
  rounded, &255 (ver2 instead: fixed `vspd = 250` and requires an 8px-wide
  centered sword overlap); **stand/crouch stab** → `pushback_pc(x, 48)` +
  control lock; up-stab → nothing. Reaction: anim timer 47 + sounds
  `_ElevatorMove` + `_Stab` + step. ver2 then runs the cooldown ladder
  IDLE→(12)→CD0→(128)→CD1→(16)→CD2→IDLE, blinking (`can_draw_self =
  counter&1`) and flickering palette to PI_GUI2 (`Blooby_udp`).
- Port shape: new `EnemyBumper` class (extends GameObj, but NEVER calls
  resolve_sword_hit/take_damage — its own reaction logic), group "enemies".

**BoBoA (obj 54, 2 spawns)** — NO scripts anywhere (only GameObjectData/g_Create
rows): a pure generic Enemy. Port = `EnemyWalker.make_generic` with its
combat.json row + sprite `spr_BossBot1` copied. Add to enemies.json ROSTER.

**Aruroda01 (obj 42, 7 spawns, PI_MOB_BLU)** — desert scorpion
(`Aruroda_update`): Enemy_update_2/3 ledge pace (hspd forced 0 outside moves —
mostly stationary shuffle), re-faces PC every 64f; eye-open window
`tmr_eye_open = 32` on a `g.dl_RandomOG` roll; tail-forward window 16f on
another roll, firing **Fireball1 ver 2** (obj 236) at window frame 8 when
on-screen + pool free; while the eye is CLOSED the body is shield-solid
(`GOB_shield_collision_1a` — sword clanks, no damage) **unless
`f.items & 32768`**; eye open = vulnerable (normal GOB_update_2). Sprites:
idle 81 / walk 82 / head 83 / tail 85. Port: EnemyEmplace-style kind with a
port-side RNG in place of dl_RandomOG (cadence-exact is impossible without the
global RNG stream — match the PROBABILITIES: eye roll `!(rand^255 & 252)` ≈
1/64 per tick, tail roll `!(rand & 63)` = 1/64).

**GlzmA / Gellzem (obj 63, 3 spawns)** — static eye-cluster wall
(`Gellzem_update`): EYE_CNT eyes stacked at `EYE_BASE_Y + i·EYE_SPACING`
(constants in `Gellzem_init2` — READ AT IMPL), each eye has a revive timer;
sword hit on a live eye → eye down (revive delay by `revive_type`); ALL eyes
down → staged death: `stun_timer = DELAY_EXPL + 33`, `_StrikeEnemy` chime every
8f while it counts down, then `damage_gob(max hp)` = real death. Body contact
damages Link per eye hitboxes.

**Eyenocc (obj 224, 1 spawn, STRETCH)** — sequence mover: sword hit → advances
`sequence_num` (+16 & 240 | 1, persisted in `f.dm_quests`), walks to waypoint
`_Sequence<hex>_X/_Y` at SPEED1; waypoints come from the `Eyenocc_Sequence`
spawn extra (ladder → `_Sequence`) — the dm builder needs one more read
(`Eyenocc_init2`). Only 1 spawn; do last or defer.

### 1.6 Who else the extras pipeline unblocks (don't port now, just capture)

- **BubbA ×136** (`Bubble_init2`): `_Direction` bitmask + `_pal_idx`; ver
  BITFLAGS (FAST=2, STAB=4, GIANT=8, DORMANT=16, CLING=32); PalcG buff (HP row
  31, atk 4). The port's EnemyFloat ignores all of this today — biggest
  fidelity win after this plan's enemies.
- **SpDrA ×61 / SpBuA / SpRoA**: `_Direction`/`_Speed`/`_Delay`/`_Min_Y`/`_YOFF`.
- **SpTrA/SpTrB** (DEFERRED §palace): `_Trap_Data`, `_Speed`, `_Direction`.
- **PushA/SwchB/BarrA**: `_Other_Objects_Can_Press`, `_Type`, `_Side`, `_Clms`.
- **280 `_PI` spawns**: per-spawn mob palette overrides (e.g. PalcB_... red
  SpikeTrap `"_PI" + hex_str(global.PI_MOB_RED)`).

---

## 2. Extractor changes (`scripts/extract_spawns.py`)

1. **Generic capture**: in the `data_spawn` extras loop, evaluate every extra
   to a resolved string (`ev_str`: literals + tracked string vars +
   `hex_str(expr)` via `ev`) or number (plain `ev`), and mirror the GM ladder:
   - named keys → typed JSON fields with GM parse semantics:
     `"dir"` (`_Direction`: signed str_hex — store the signed int, consumers
     reinterpret), `"speed"`, `"duration"`, `"distance"`, `"timing"`,
     `"brightness"`, `"delay"` (str_hex), `"depth"` (signed DECIMAL `real()`),
     `"quest"` (`_Qualified_Quest_Nums` tail, e.g. "02"), `"pal"` (`_PI`:
     resolve `global.PI_MOB_ORG/RED/BLU/PUR` **symbolically** → "ORG"/"RED"/
     "BLU"/"PUR"; other PI symbols → record raw name, port maps or ignores),
     plus the already-captured lit/arena_x/dialogue/sprite/strong.
   - everything unmatched → `"extras": ["_HSPD_Direction-1", "_XC_MIN120", ...]`
     (resolved strings, positional order preserved = the `_DataN` slots).
   - keep all existing fields byte-identical (no churn in consumers).
2. **Ladder-order fidelity**: match GM's substring-anywhere matching AND its
   fixed `len+1` copy offset (so `"_HSPD_Direction-1"` also yields `dir: ±1` —
   exactly GM's accident, which is what makes the MazIs Bloobys face correctly).
3. **data_exit/data_Elev untouched.**
4. Regenerate + verify: total spawns stays 3104, skips stay ≤14; print
   histograms (`dir`/`pal`/`quest`/`extras` counts) and eyeball MazIs_A 761-765
   + a `_PI` SpikeTrap row in the output.

## 3. Port plumbing (`main.gd` + small helpers)

1. **Quest filter** (fidelity bug fix): in `_populate_spawns`, skip any spawn
   whose `quest` field exists and lacks `"01"` (GM `GameObject_create` −4).
   Cheap, immediate, affects 88 spawns.
2. **Per-spawn palette**: after `set_combat`, if `s.pal` in ORG/RED/BLU/PUR →
   `apply_mob_palette(s.pal, dungeon_scene)` (GM: `_pal_idx` beats the
   data-table palette; init2 overrides still beat both — port order:
   set_combat → spawn pal → AI ctor pal_override).
3. **Generic fields on the make path**: pass the spawn dict (or a small
   `SpawnArgs` struct: dir/speed/depth/delay/extras) into `_make_ai_enemy` /
   family `make()`s so consumers opt in per kind. `depth` → z_index nudge
   where present (GM GO_depth_init).
4. NO behavior change for kinds that don't read the new fields.

## 4. Enemy ports (order = value/effort)

| phase | enemy | spawns | shape | verify |
|---|---|---|---|---|
| A | quest filter + pal/dir plumbing | 88+280 | main.gd | probe: a "02" spawn is skipped; a `_PI` spawn gets the mat; suite green |
| B | **Blooby** | 24 | new `EnemyBumper` | probe: bounce math (`-max(1.3, |vspd|·1.4)&255`), bound reflect, ver2 cooldown ladder literals 12/128/16, pushback 48; soak MazIs + a Palc room |
| C | **BoBoA** | 2 | ROSTER row (generic walker) | load_all + spot soak |
| D | **Aruroda01** | 7 | EnemyEmplace kind | probe: closed-eye clank / open-eye damage windows; tail shot at window frame 8 |
| E | **Gellzem** | 3 | small dedicated class | read `Gellzem_init2` FIRST (EYE_CNT/spacing/revive consts); probe eye-down → staged explosion timing |
| F (stretch) | Eyenocc | 1 | sequence mover | needs `Eyenocc_init2` (_Sequence dm builder) read |

Sprite work per enemy: copy from `extracted/sprites/` (Blooby 97/98/100,
BoBoA spr_BossBot1, Aruroda 81/82/83/85, Gellzem TBD from init2) — add to
`extract_enemies.py` ROSTER or copy directly like the boss art.

## 5. Open questions / decisions

1. **MazIs string-form Bloobys**: dev-intent (moving patrols — RECOMMENDED)
   vs GM-degraded (stationary). One-flag switch; settle via the user's GM
   eyeball on Maze Island.
2. `f.items & 32768` (Aruroda eye-shield bypass) — which item is bit 15? Check
   items.json at impl; probably a late-game upgrade; port the gate verbatim.
3. dl_RandomOG cadences (Aruroda) — port matches probabilities, not the exact
   RNG stream (same convention as existing enemy ports).
4. BubbA ver-bitflag overhaul is EXPLICITLY out of this plan (its own slice;
   the data will already be captured).

## 6. What this plan does NOT touch

Randomizer extras (`_Rando_Hint`, `_Treasure_Map` hints), quest-2 behavior
beyond the filter, SpTr/Push/Swch/Barr objects (captured, not ported),
Kakusu (obj-98 family) counting, the `_Sequence` persistence schema beyond
Eyenocc's single spawn.

# RESEARCH — Extractor v2 slice (combat rows / exit open-flag / Challenge ver-2+4)

Research-only ground truth for three data-pipeline items (2026-07-10). No repo code
or data touched; the fix prototype ran from the session scratchpad, read-only vs
the repo. GML citations are `file:line` into `extracted/code/` unless a
`ZALiA-src/` path is given. Obj ids via `extracted/meta/objects_order.txt`.
**Diff-gating is the law for every fix below**: re-extract, whole-file diff,
ONLY the predicted delta may appear.

## Size estimates (port effort)

| # | Item | Size | One-liner |
|---|------|------|-----------|
| 1 | extract_combat `parse_objects` rewrite (sequential evaluator) | **M** | +52 objects, 41 corrected; but the consumer/probe reconciliation audit is the real work |
| 1b | .gd hardcode → json-read migration (spike traps, pushable, falling block) | **S** | mechanical; keep the two GML-cited runtime overrides |
| 2 | Generic exit open-flag census | **CLOSED** | capture is complete for in-scope content; DEFERRED item closes |
| 2b | `ev()` unary-minus fix (+2 dropped exits) | **XS** | one token rule; exact rows predicted below |
| 2c | Exit `type` token map completion (62 rows currently `null`) | **S** | resolve etA1/etA4/etB2/etB3 to ints; port routes doors by bit test |
| 3a | Challenge_BlockConfiguration **ver 2** (PalcF_028 shape match) | **M** | detector is a TileWorld.break_tiles read; needs BlckB chain-release fall |
| 3b | Challenge_SwitchB **ver 4** (MazIs_156/167 waterfall recede) | **S–M** | VIABLE — GM deletes the tile layer at init and draws a rect; no liquid-tile model needed |

---

## 1. extract_combat.py `parse_objects` — the GObjData row drops

### 1.1 The real mechanism (supersedes the session-27 "`_ATK1` row drop" framing)

The session-27 framing ("rows whose atk column uses a reassigned `_ATK1/_ATK2`
local are dropped") is **incomplete on both axes**. `parse_objects`
(`scripts/extract_combat.py:138-196`) has two structural defects:

**(a) Non-sequential symbol seeding.** The pre-pass
(`extract_combat.py:148-155`, regex `^(\w+) = (.+);$`) collects every
assignment in the file with later ones overwriting earlier — so every row is
evaluated against the **file-final** value of each local, not the value at the
row's position. `var X = e;` declarations never match the regex at all (line
starts with `var `), and assignments inside `if/else` braces never match
(indented). Rows are therefore not *dropped* by `_ATK1` — they are silently
**mis-valued** whenever a local's file-final value differs from its
at-that-line value.

**(b) `cur_obj` clobber — the actual total-drop mechanism.** Three idioms set
the current object in the GML:

| idiom | where used | extractor handling |
|---|---|---|
| `object = N;` then `o_name = object_get_name(object);` | env objects `gml_Script_GameObjectData_Create.gml:225-449`, projectiles `:1348-1534` | pattern 1 (`extract_combat.py:164-166`) sets `cur_obj = names[N]` correctly — then pattern 2 (`:169-172`) resolves the token `object` through the file-final syms (`object` = **249**, `:1529`) and clobbers `cur_obj` to `names[249]` = **BossExplosion** on the very next line |
| `var _obj = N;` / `_obj = N;` then `object_get_name(_obj)` | platforms/torch/items `:450-506` | same clobber; file-final `_obj` = **151** (`:502`) → everything collapses into **Item** |
| `object_get_name(<RealName>)` or `data_go_prop1(<digit>, …)` | items `:507+`, NPCs/enemies/bosses `:674+` | works (token in `name_to_id`, or digit prop1) |

Every block in the first two idioms collapses into one entry, each block
overwriting the previous per version key. **Verified signatures in the current
`godot/data/combat.json`**: `Item` has vers 01/02/03 where the GML authors
only 01 — 02 = MiniGame_Target_A "02" (`:500`), 03 = TorchA "03" (`:478`);
`BossExplosion` 02 = SpikeBall1 "02" (`:1520`), 03 = Fireball2 "03" (`:1435`).

### 1.2 Census

**Missing objects (52, all prop2-bearing blocks in the clobbered idioms):**

- Environment (`:225-449`, `object` idiom): GameObject(19), GameObjectB(22),
  ReFaA(199 RestoreFairy), ElevA(196), ElevatorB(197), LoDoA(198 LockedDoor),
  ArenaGateA(221), FaBlA(203 FallingBlock), BlckB(204), CrHoA(200
  CrystalHolder), SpStA(134 SpawnByStab), BarrA(201 Barrier), Barrier2(202),
  PushA(213 Pushable), PushableRefresher(214), SpTrA(206), SpTrB(207),
  SpTrC(208), SpikeTrapD(209), SmasherTrapManager(225), SmasherTrap01(227),
  FiRoA(217 FireRope) — 22 objects. (Blocks with no `data_go_prop2` rows —
  the dialogue/challenge objects 282-292/261-279 and SwitchA/B 211/212 —
  produce no entries either way.)
- Platforms/misc (`:450-506`, `_obj` idiom): PlatformA(254), PlatformB(255),
  PlatformCloud(256), PlatformRaft(257), TorchA(219), Cucco(222),
  Eyenocc(224), MnGmA(268), TargA(216) — 9 objects (Item(151) survives as the
  clobber sink, corrected below).
- Projectiles (`:1348-1534`, `object` idiom): ProjectileHostile(229),
  Axe(230), Bolo(231), Boomerang(232), Bullet1(233), Bullet2(234), Drop(235),
  Fireball1(236), Fireball2(237), Flame1(238), Flame2(239), Mace1(240),
  Mace2(241), RisingBubble(242), Rock1(243), Rock2(244), Rock3(245),
  SoundWave(246), Spear(247), SpikeBall1(250), SwordBeam(248) — 21 objects
  (BossExplosion(249) survives as the sink, corrected below).

**`_ATK`-family local reassignments** (the named symptom): declared
`:208-210` (`_ATK=1, _ATK1=1, _ATK2=4`); reassigned `:397` (`_ATK1=2`,
covers Pushable rows `:402-404`), `:410-411` (`_ATK1=3, _ATK2=6`, covers
SpikeTrapA `:416`), `:886-887` (`_ATK1=2, _ATK2=4`, covers Kakusu000-014
`:901-957`). Note `_ATK2=6` at `:411` is used by **no row** — a dead
assignment; the SpikeTrapA PalcF/PalcG attack 6 lives in a *runtime* override
(`gml_Script_SpikeTrapA_init2.gml:44-53`, `ATTACK_LEVEL = 6` per area), which
is why `spike_trap.gd:78` keeps an area branch (see §1.5).

**Reassigned locals that corrupt PRESENT entries** (file-final vs authored):

| local | reassignments (line=value) | file-final | corrupted rows |
|---|---|---|---|
| `_HB1` | 501=50, 649=3, 881=1, 1429=48 | 48 | Kakusu (authored 1), ItmB0/B1/C0/C4/C5 (authored 50), ItmF0/H0/S0 (authored 3) |
| `_CS1` | 650=6, 882=4, 1430=7 | 7 | Kakusu (4), ItmF0 (6) |
| `_HP1` | 866=31, 883=6 | 6 | Ganon1/Ganon2 (authored 31) |
| `_RSP` | 683=3, 823=0, 867=3, 890=0, 1055=3, 1090=3, 1115=3, 1182=3, 1248=2, 1308=3 | 3 | boss region `:823-865` (Horsehead, Helmethead, Rebonack A/B, Carock, Gooma, Barba, Thunderbird, ShadowLonk — authored 0), Kakusu (0), Octorok (2) |
| `_SWD` | 651=255, 892=255, 1007=SWDe, if/else `:1280/1284` (unmatched — indented) | 4278190335 | Kakusu/ItmF0 (authored 255), StalA (authored **247**, mod-gated, see below) |
| `_PRJ` | 893=3, 1008=65280 | 65280 | Kakusu rows authored `_PRJ`=3 (`:901,905,929,937,949(?),953`) |
| `_SPL` | 895=0, 1054=1 | 1 | Kakusu (authored 0) |
| `_PI1` | 617/648/880/1006=PIa, 1428=PIb — **all unresolvable** (`PIa = global.PI_MOB_ORG` fails `evx`) | never set → pal `null` | Kakusu, ItmC3, ItmF0, Blaze 03-05 all lose their authored ORG palette |
| `_DRP` | 891=DRPa | raw token | Kakusu `drop_tag` extracted as literal `"_DRP"` instead of `DRPa` |

**`if (g.mod_*)` sites inside prop2 authoring** (2): `:1260-1267` `mod_Ra_HP`
(then hp 15 / else 18) and `:1278-1285` `mod_STALFOS_CONTROL1` (then
`_SWD=SWDd`=247 / else 255). Mod defaults are **last-assignment-wins** in
`gml_Script_init_mod_control_props.gml`: `mod_Ra_HP` (`:148-149`) = **1**,
`mod_STALFOS_CONTROL1` (`:150-151`) = **1**, `mod_REFLECT_more_obj`
(`:82-83`) = 1 (prop3-only, unextracted). The current extractor effectively
takes the *else* branch (last line wins in its flat regex world), so Ra hp and
StalA react_sword are both mod-OFF values — wrong vs the live game.

### 1.3 Fix design — sequential evaluator (evaluator-v2 family)

Rewrite `parse_objects` as an ordered line-walk (same family as `parse_grid`
and extract_spawns' interpreter):

1. Walk `GameObjectData_Create.gml` top to bottom; maintain `syms`
   sequentially. Accept both `var X = e;` and `X = e;` (strip `var `).
2. Track **palette provenance**: `PIa..PIj = global.PI_*` seed a tag map
   (PIa→ORG … PId→PUR, PIe-h→BGR1-4); `_PI1 = PIa` copies the tag; a prop2
   arg that is a tag-bearing token resolves `pal` through it (only ORG/RED/
   BLU/PUR are meaningful to `apply_mob_palette`, matching current behavior).
3. Track **drop provenance**: `_DRP = DRPa/b/c` records the tag so
   `drop_tag` lands as `"DRPa"` (the port's `drop_class()` maps DRPb/DRPc;
   anything else = 0, so `_DRP`→`DRPa` is behavior-neutral but clean).
4. `cur_obj`: `object = N;` / `_obj = N;` update syms; `o_name =
   object_get_name(TOK)` resolves TOK via `name_to_id` first, then via the
   now-correct sequential `syms[TOK]` → `names[…]`. Keep the digit
   `data_go_prop1(\d+, …)` pattern (it also covers the one assignment-form
   site `:1249` `o_name = data_go_prop1(83, "Octorok", 234)`).
5. `if (g.mod_X) { … } else { … }`: select the branch from a mod-defaults
   table read mechanically from `init_mod_control_props.gml` (last assignment
   wins). Only 2 prop2 sites exist; implement generally (brace matching, as
   in extract_spawns' `_skip_block`).
6. Count and print skipped/unresolvable rows (silent-drop discipline,
   z2-analysis-toolkit Recipe 2 checklist).

A prototype of exactly this design was built and run read-only
(scratchpad `proto_parse_objects_v2.py`, 2026-07-10); everything in §1.4 is
its measured output, cross-checked by hand derivation.

### 1.4 Predicted diff (exact — this IS the diff gate)

`combat.json → objects` only; `body_hb`, `shield_hb`, `attack_damage`,
`enemy_damage`, `consts`, `spell_bits` must be **byte-identical**.
`spawns.json` untouched by this item.

- **+52 new objects** (the census list in §1.2). 150 → 202 entries.
- **0 objects removed.**
- **41 objects changed, 63 version-rows** — by class:
  - `Item`: vers 02/03 **removed** (clobber artifacts); 01 unchanged.
  - `BossExplosion`: vers 02/03 **removed**; 01 unchanged.
  - `Kakusu000-014` (15 rows): pal null→`ORG`, body_hb 48→1, cs_off 7→4,
    respawn 3→0, react_sword 4278190335→255, react_enigma 1→0 (where
    authored `_SPL`), react_proj 65280→3 (only vers authored `_PRJ`:
    Kakusu000/001/007/009/013/014), drop_tag `"_DRP"`→`"DRPa"`.
  - Boss respawn 3→0: Horsehead01, Helmethead01, Rebonack01A(01/02),
    Rebonack01B(01/02), Carock01(01/02), Gooma01(01/02), Barba01,
    Thunderbird01, ShadowLonk01.
  - `Ganon1`/`Ganon2` 01: hp_idx 6→31.
  - `Octorok01` 01/02/03: respawn 3→2.
  - `Ra__A` 01: hp_idx 18→**15** (mod_Ra_HP=1 branch).
  - `StalA` 01/02: react_sword 4278190335→**247** (mod_STALFOS_CONTROL1=1).
  - `Blaze01` 03/04/05: pal null→ORG. `ItmC3` 01: pal null→ORG.
  - `ItmB0/ItmB1` 01+02, `ItmC0/C4/C5` 01: body_hb 48→50.
    `ItmH0/ItmS0` 01: body_hb 48→3.
  - `ItmF0` (Bag_Points) 01-0A (10 rows): pal→ORG, body_hb 48→3,
    cs_off 7→6, react_sword→255.

**Hand-derived verification anchors** (derive-before-run, Recipe 6):

| row | derivation | predicted |
|---|---|---|
| `SpTrA` 01 | `:416` PIc→BLU, HBaa=80, CSf=9, `_ATK1`=3 (set `:410`), RSPd=3, SWDc=65280 | `{pal BLU, body_hb 80, cs_off 9, hp 0, atk 3, xp 0, respawn 3, react_sword 65280}` |
| `PushA` 01/02/03 | `:402-404` PIa→ORG, hb 0, CSe=8, `_ATK1`=2 (set `:397`), RSPd=3, SWDc | `{pal ORG, body_hb 0, cs_off 8, atk 2, respawn 3, react_sword 65280}` |
| `Kakusu000` 01 | `:901` with `:880-896` locals | `{pal ORG, body_hb 1, cs_off 4, hp 6, atk 2, xp 16, respawn 0, react_sword 255, react_proj 3, react_thun 2, react_enigma 0}` |
| `Ra__A` 01 | `:1262` (mod_Ra_HP **on**) | `hp_idx 15` (else-row 18 must NOT appear) |
| `FaBlA` 01 | `:370` PIe (BGR — stays null in pal), HBa, CSa, HPMax=31, atk **1**, SWDe | `{pal null, body_hb 1, cs_off 4, hp 31, atk 1, respawn 0, react_sword 4278190335}` |
| `SpikeTrapD` 01 | `:432` PId→PUR, hb −1, atk 4 literal | `{pal PUR, body_hb -1, atk 4, respawn 3, react_sword 65280}` |

### 1.5 Migration reconciliation — the coding wave MUST do these together

Session-27 Phase 1 hardcoded the missing objects' attack levels from raw GML.
With the json fixed, **json becomes source**; hardcodes become json reads,
except GML-cited *runtime* overrides which stay in code:

| file:line | today | after fix |
|---|---|---|
| `godot/scripts/spike_trap.gd:76-78` | `atk = 6 if PalcF/PalcG else 3` hardcode | base 3 ← json `SpTrA 01 atk_lvl`; **KEEP** the PalcF/G→6 branch as a cited override (`SpikeTrapA_init2.gml:44-53` — runtime, not data) |
| `godot/scripts/spike_trap.gd:100` | SpTrB `atk = 3` hardcode | ← json `SpTrB 01/02 atk_lvl` |
| `godot/scripts/spike_trap_d.gd:38-39` | `atk = 4` hardcode | ← json `SpikeTrapD 01 atk_lvl` |
| `godot/scripts/pushable.gd:55-56` | `atk = 2` hardcode | ← json `PushA 01 atk_lvl` |
| `godot/scripts/falling_block.gd:31-37` | `make(term_atk := 1)`, PalcG=$03 passed by spawner | base 1 ← json `FaBlA 01`; **KEEP** the PalcG override (`FallingBlock_init2.gml:17` — runtime) |
| stale comments naming "extractor drops": `spike_trap.gd:76`, `spike_trap_d.gd:38`, `falling_block.gd:33`, `pushable.gd:55`, `crystal_barrier.gd:22` | | reword — the rows exist now (crystal_barrier stays hand-built as a Node2D; just fix the comment) |

**Consumers whose live behavior changes** (audit list — these are *bug fixes*
per GML, but each needs a probe/soak eye):

- `game_obj.gd:190-205 set_combat` (called at spawn, `main.gd:2880/2185/2378`)
  reads body_hb / react_sword / react_proj / react_thun / atk_lvl / respawn /
  pal. Kakusu family: hitbox row 48→1 (48 is the 8×8 projectile box — Kakusu
  bodies have been wrong-boxed), sword/projectile react masks change, and
  **pal ORG now applies → Kakusu get the dungeon mob palette** (visual
  change; user-eyeball item).
- `main.gd:1936` respawn class per spawn row: the 52 recovered objects stop
  defaulting to 2 — e.g. TorchA/ElevA/SpikeTraps→3, LockedDoor→0. Audit the
  respawn bookkeeping (probe_palace LockedDoor pins `respawn_type` 0/1 at
  `probe_palace.gd:1427/1436` — those literals came from GML and should
  survive; re-derive if they conflict).
- Boss respawn 3→0 rows: BossDirector adoption path — check nothing reads
  respawn before adoption.
- `StalA` react_sword 247 (= 255 with bit 3 cleared, mod_STALFOS_CONTROL1):
  verify which attack_bit is 8 in the sword pipeline (downthrust?) and that
  the port's react_sword consumer honors it (felt change: some stab class
  clanks off Stalfos).
- `Ra__A` hp 18→15, `Ganon1/2` hp 6→31: check whether those .gd read hp from
  json or hardcode (Node2D bosses keep their own paths per DEFERRED).
- Probe policy: any probe literal pinning an OLD json value is pinning an
  extractor bug — re-derive from GML (this doc + Recipe 6), never from port
  output. `probe_enemy_ai.gd:1413-1416` pins `body_hb` grid rows —
  unaffected (grid untouched).

### 1.6 Adjacent gaps recorded (not in this slice)

- `data_go_prop3` (PB/PS parry-strength/parry-spark rows, `:79-94` constants,
  used by every projectile block) is **not extracted at all**; with
  `mod_REFLECT_more_obj = 1` the mod-ON unions apply. Needed for
  REFLECT-spell/parry fidelity work.
- `data_REFLECT_vuln` lists (REFLECT-spell vulnerability, dozens of calls)
  unextracted — FIRE/REFLECT spell dependency.
- The optional 14th prop2 arg (brightness, e.g. TorchA `:476-478` trailing
  `1`, FireRope `_bright1`) is not captured (dark-room work reads `_Lit`
  extras instead — fine today).

---

## 2. Generic exit open-flag extraction — census: **COMPLETE, close it**

**Authoring**: `ZALiA-src/scripts/data_exit.gml:11` — arg 2 `_OPEN` ("bol,
interactable. true: interactable, false: non-interactable"), stored at `:104`
(`g.dm_rm[?_EXIT_NAME+STR_Open] = _OPEN`). Runtime consumer
`PC_update_1c:163` (already enforced game-wide in the port since session 21).

**Capture**: `scripts/extract_spawns.py:799-804` — `op = ev(args[2])`,
default open=1 only if unresolvable.

**Mechanical census (2026-07-10, all `gml_Script_rm_data_init_*.gml`)**:

- 1811 `data_exit` calls total. The open arg is a **literal `0` or `1` in
  every single call** (0×153, 1×1658; zero variables/expressions) — so the
  flag capture itself can never miss on an extracted row.
- spawns.json: 1797 exits, 151 with `open:0`.
- Reconciliation of the 14 missing rows (and the 2 missing open-0s):
  - **12 × TownB** (`rm_data_init_Town_B.gml`) — includes BOTH missing
    open=0 rows (`Town_B.gml:66` street continue-door `EXM0, etB0, 0` and
    `:148` an `_a++`-numbered door, open 0). Root cause: the TownB street
    rooms' `set_rm_data` tile arg is `"_Tile" + area + "000"` (bare `area`
    variable — `Town_B.gml:31,74,113`), an idiom used **only in Town_B**
    (grep-verified), which none of the extractor's three tile patterns
    resolve → the rooms are never registered, so every row in them drops.
    **TownB is out of scope by user decision** (z2-change-control) — record,
    don't fix.
  - **2 in-scope exits, both open=1**, dropped by an `ev()` grammar gap:
    **unary minus on a symbol**. `rm_data_init_DthMt_A.gml:666`
    (`data_exit(EXR0, etA0, 1, clm2, -rows3, …)`) and
    `rm_data_init_Palc_F.gml:468` (`data_exit(EXD0, etA1, 1, -CLMS1, …)`).
    These are the only two unary-minus-on-symbol args in ALL creator calls
    game-wide (data_spawn/data_spawn_2a/data_exit/data_Platform/data_Elev —
    grep-verified).

**VERDICT**: the DEFERRED line "other data_exit open=0 doorways game-wide may
exist — only exit-0-with-challenge is handled" **closes**. Every in-scope
authored-closed exit is already in spawns.json with `open:0`, and the
enforcement + opener inventory (NPC_5 handshake, LATCH_EXITS, challenge
ver-1/3) shipped in sessions 19-21. Also fix the stale comment at
`godot/scripts/challenge_switch.gd:8` ("an arg the exit extractor drops" —
it hasn't been dropped since session 21).

### 2b. Rider fix — `ev()` unary minus (+2 exits, exact predicted rows)

Fix: in `ev()`'s token loop (`extract_spawns.py:172-191`), resolve a token
matching `-NAME` as `-syms[NAME]` (and/or a pre-pass
`(?<![\w)])-(\w+)` substitution). Predicted spawns.json delta — exactly two
new exit rows, everything else byte-identical:

- `_DthMt_2C` (rm 44, tile `DthMt_038` 128×32 → clms0=128, row0=0;
  `row3 = row0+8` `:661`, `rows3 = 32`, `rows4 = 40`):
  `{"name":"_DthMt_2C10","num":16,"type":0,"x":129,"y":-32,"w":2,"h":40,
  "spawn_x":124,"spawn_y":3,"goto":"OW","open":1}` — sibling anchor: the
  extracted `_DthMt_2C11` `{x 129, y 8, w 2, h 56, spawn 124/20}` confirms
  the same dim math.
- `_PalcF_12` (rm 18, tile `PalcF_016` 128×32 → clms1 = 128+64 = 192;
  `row_e2/row_e3` = 31/27; CLMS1=32 `RoomData_Create:109`):
  `{"name":"_PalcF_1240","num":64,"type":<see 2c — etA1>,"x":-32,"y":31,
  "w":192,"h":16,"spawn_x":47,"spawn_y":27,"goto":"_PalcF_1580","open":1}`
  — this is the room's pit-catcher band (paired `data_pit(exit_name_d0,0,2)`
  `Palc_F.gml:469`); today PalcF_12's bottom pit has NO exit row at all.

### 2c. Adjacent finding — exit `type` token map incomplete (62 rows)

`extract_spawns.py:794` maps only `{etA0:0, etB0:16, etC0:32, etD0:64}`.
Authored token census: etA0×1376, etC0×194, etB0×177, **etA1×31, etA4×19,
etB2×6, etB3×6** — the last four extract as `type: null` (61 rows present +
the 1 dropped `_PalcF_1240`). Values (`RoomData_Create:417-434` +
`g_Create:1198-1207`): `etA1 = 0|262144` (FallScene_BIT_DOWN), `etA4 = 0|4`
(EXIT_BIT_VERT1), `etB2 = 16|65536` (DOOR|FallScene_RIGHT), `etB3 =
16|131072` (DOOR|FallScene_LEFT).

Port impact (`main.gd:1407-1461`): null-typed rows fall past the
`etype == 16` door branch into the standard num-routing. By num, the 61
null rows split: num 64/65 ×29 + 128/129 ×19 + 32 ×1 (the etA1/etA4
standard-with-flags exits) — these route correctly today via the
`num & 64/128/32` edge tests, and only the GM *fall-scene transition
flavor* is missing; but num 0 ×11 + num 1 ×1 = the **12 etB2/etB3 doors**.
The num-1 row works by accident (the trailing else is a press-UP door);
the **11 num-0 doors hit `num == 0: continue` ("entry anchor") and are
DEAD — real cross-area travel doors that cannot be entered in the port
today**: `_EastA_F00↔_WestA_4100`, `_EastA_1B00↔_TownA_5401` (open:0),
`_EastA_4200↔_WestA_4900` (open:0), `_EastA_6400↔_TownA_7800`,
`_EastA_6500↔_PalcH_600` (the Hidden-Palace connector!), and
`_PalcG_5900↔_PalcG_5A00`. All 12 have real gotos — none are
self-referential anchors. Fix: resolve the tokens to their integer values
in the extractor, and route doors by bit test (`type & 16`, likewise
`& 32`/`& 64`), keeping the FallScene/VERT bits (0x40000/0x20000/0x10000/4)
for future fall-scene fidelity. Predicted diff: 61 exits `type null→int`,
plus the 2 new rows from §2b. In-game verify after the fix: enter
`_EastA_6500 → _PalcH_600`.

Also recorded: `data_pit` (15 calls) has no extractor handler (separate,
small; the `_PalcF_1240` row above is consumed by it in GM).

---

## 3. Challenge ver-2 (PalcF_028) + Challenge_SwitchB ver-4 (waterfalls)

### 3.0 Identity correction

PalcF_028's challenge is **`Challenge_BlockConfiguration` (obj 261) ver 2**
(`data_spawn_2a`, spawns.json `PalcF_028` at (560,352)) — *not*
Challenge_SwitchB ver 2. `Challenge_SwitchB` ver 2 (a plate-driven 2×2
block-toggle using `Blocks_TSRC "EEEFFEFF"` + `Challenge_SwitchB_update_1a`)
has **zero spawns game-wide** (census: SwitchB spawns are ver 3 PalcZ_004,
ver 4 MazIs_156/167, ver 1 MazIs_160/170) — unused content, no port work.

### 3.1 Ver-2 Challenge_BlockConfiguration — mechanism (full read)

Room roster (spawns.json `PalcF_028`): the challenge (560,352); a
`Spawner_FallingBlock` ver 2 `_ClmsB` (560,256); a `BlckB` ver 1 `_ChainHang`
`_PIBGR2` (504,272); `Kakusu014` (the stab switch driving the spawner —
shipped); 5 Bot_A; an ElevA.

**Init** (`gml_Script_Challenge_BlockConfiguration_init.gml`):

- Target shape = an **11×8 bitmap** authored as strings (`:9-17`):
  ```
  00000000000
  00011111000
  00111111100
  01110101110
  11111111111
  11111111111
  01111111110
  00000000000
  ```
  loaded row-major into `dg_config` (`:19-29`). States CHCK=1/CLEN=2/SPWN=3/
  END=4; `sub_state = CHCK`, `timer1 = 0`.
- Ver-2 init (`:34-73`): walks the room's PRXM spawn grid, restoring each
  spawn's defeated count from `f.dm_quests[get_defeated_dk() + datakey]`
  (`get_defeated_dk` = `"_File_Quest"+quest+"_Defeated_"`). For the spawn
  descending from obj **98 = Kakusu** (i.e. the room's Kakusu014): if
  permanently defeated → the challenge **destroys itself** (`:61-65`,
  unwinnable without the switch); else if
  `f.dm_challenges[challenge_id+"_Complete"]` → jump straight to **SPWN**
  (`:66-69`, re-apply the reward on re-entry).

**Update** (`gml_Script_Challenge_BlockConfiguration_update.gml`):

- **CHCK** (every frame, early-exit): all 88 cells must satisfy
  `configBit == isVal(dg_RmTile_Break[(xl>>3)+(j<<1), (yt>>3)+(i<<1)] & 255,
  160, 168)` (`:8-21`). `isVal` = equality-with-any (`gml_Script_isVal`), so
  bit-1 cells must hold a break tile **160 or 168** and bit-0 cells must not.
  The 2-cell pitch = 16-px blocks; anchor cell = (70,44) (xl 560>>3, yt
  352>>3). The player builds the shape from **falling blocks** (the spawner's
  blocks land and write 2×2 break-160 masonry — already how
  `falling_block.gd` works via `TileWorld.write_tile`).
- On match (`:22-37`): persist Complete; `with(Spawner_FallingBlock)
  state = 0` (off; `mod_destroy_go_on_death`=1 also destroys it);
  `timer1 = 255` (cleanup cap), `timer = 32` → **CLEN**.
- **CLEN** (`:39-72`): after the 32f pause, on frames where
  `g.counter1 & 3 != 0` (3 of 4), break ONE 160/168 block per frame,
  scanning a 2-pitch band from the view-top-aligned `_Y` down to `yt+16`
  (`break_block(_clm,_row)` = the normal crumble). When the scan finds
  nothing (or timer1 runs out): `timer = 12` → **SPWN**.
- **SPWN** ver-2 (`:86-109`): `with (BlckB)` — if `Chain_hang` →
  `Chain_connected = 0` (**releases the chained block**, first BlckB only);
  else clears 4 tiles at depth 144. Sounds `_BlockBreak` + `_BridgeCrumble`;
  `timer = 4` → **END**: `_Secret` sound, destroy (`:114-126`).

**BlckB chain release** (`gml_Script_BlockB_init2.gml:28-30` — `_ChainHang`
extra sets `Chain_hang`; `gml_Script_BlockB_update.gml:3-12,28-45` — on
`Chain_connected` 1→0, a fall-delay then a real `updateY()` 4.4 fall capped
at VSPD_MAX; on landing (`cs & 4`) it becomes a normal ground block and
writes its tiles). A falling BlckB **crushes Kakusu** (`kakusu.gd:385,411`
already models "lethal only via a moving BlckB").

**Port readiness / design (size M)**:

- Detector: direct read of `TileWorld.break_tiles` (codes already stored —
  `tile_world.gd:63-74` `write_tile` keeps 160/163/168/171; falling blocks
  write the 160 family) at 2-pitch from the challenge anchor. No new tile
  model needed.
- New `challenge_blockconfig.gd` (ver-2 only): config table as a cited
  const; CHCK poll; win → SaveGame.challenges persist + spawner
  `is_active=false`/off + the CLEN cadence (1 break/frame at `counter1&3`,
  view-top→yt+16 band, 255f cap) + BlckB release + sounds + destroy.
  Init-time re-entry paths: Kakusu014 in `SaveGame.kakusu` → don't create;
  Complete → immediate reward re-application.
- **Missing piece**: `block_b.gd` has no chain state (grep: zero `Chain`
  hits) — needs `_ChainHang` extra parsing (the spawn row carries it),
  chain-link draw (optional first pass), and the release-fall (reuse
  falling_block's fall/land/write pattern).
- Probe (probe_palace): write the shape into `break_tiles` directly, assert
  win fires; assert a wrong cell (e.g. an "eye" at config (5,3) filled)
  does NOT fire; spawner off; cleanup cadence count; BlckB
  `Chain_connected=0` release; SaveGame one-shot re-entry.

### 3.2 Ver-4 Challenge_SwitchB — waterfall recede (MazIs_156/167)

**Rooms** (spawns.json): SwchB plate (336,376) `_PIBGR2`, two `_Lit` TorchA
(120,424)/(336,424), ver-4 challenge at (0,0) (room-scoped, position
irrelevant); MazIs_156 additionally two BlckB. Tile json layer
`"FG0303, LIQUID_03 DIR_04 SPEED_01"` holds **two waterfalls per room,
identical in both rooms**: cols 22-25 and 32-35 × rows 35-63 → px rects
**XL 176 and 256, YT 280, 32 wide × 232 tall** (4 cols × 29 rows each).

**Init** (`gml_Script_Challenge_SwitchB_init.gml:60-146`): finds the tile
depth layer whose registered name contains `"LIQUID_03"` (`:65-78`), sets
its own draw depth just above it; scans the layer column-wise via
`tile_layer_find` into `Water_dm` records — per contiguous run: `_XL/_YT`
(top-left), `_Clms` (width along the top row), `_Rows` (first column's tile
count), `_Width/_Height` (<<3), `_Current_*` = full, `_Active=1`
(`:95-143`); then **`tile_layer_delete(_depth)` (`:144`) — GM removes the
whole tile layer at init and re-renders the waterfall procedurally from the
rect**. This is the load-bearing discovery: the DEFERRED assumption that
ver-4 "needs a liquid-layer model" (tile mutation) is wrong — GM itself
models the waterfall as a parametric rectangle from init onward.

**Update** (`gml_Script_Challenge_SwitchB_update.gml`):

- Plates: `complete` toggles on BOTH edges (`:44-50`), but the ceremony walks
  IDLE→CHANGING1 (pc_lock=0xFFFFFF `:64`) →(32f `DUR_DELAY2`)→ CHANGING2
  (**no ver-4 action, no sound** — ver-3's `_Open_LockedDoor` is ver-3 only)
  →(16f `DUR_DELAY3`)→ CHANGING3 (pc_lock=0) → COMPLETE1→2→COMPLETE, and
  **ver 4 has no COMPLETE→IDLE reset** (`:168-181`) — sub_state parks in
  COMPLETE forever. Ver 4 also writes **no `dm_challenges` persistence**
  (`:83-88` only syncs SwchB visuals) → the drain is one-shot **per room
  visit**; re-entering restores the full waterfall. pc_lock ceremony ≈ 48f,
  identical shape to the shipped ver-3 in `challenge_switch.gd`.
- Recede driver (`:184-248`, every frame once `sub_state != IDLE`): per
  active waterfall — while `Current_Width > 2`: every 8th frame
  (`!(counter1 & 7)`) width −2 px, `Current_XL = XL + ((Width −
  Current_Width) >> 1)` (symmetric shrink toward center). When width ≤ 2:
  `Current_YT += 1 + (counter1 & 1)` (top edge sinks ~1.5 px/f) and
  `Current_Height = Height − (Current_YT − YT)` until 0 → `_Active = 0`.
  Full drain ≈ (32−2)/2×8 = 120f narrow phase + ~155f sink phase.
- Burnable coupling (`:189-220`, runs regardless of sub_state): any LIT
  burnable (`BurnableMgr.dg_Burnable` col 2) whose (x,y) lies inside an
  active fall's CURRENT rect (only while `w > 8`) is extinguished (cols
  2/3/4 zeroed) — fire fizzles under the waterfall until it recedes.
  `BurnableMgr` (`gml_Script_BurnableMgr_update`) ignites
  `dg_RmTile_Burnable` cells 1/2 from `BIT_FIR1` projectiles — i.e. the
  **FIRE spell**, itself unported; the rooms' `"FG0204, BURNABLE_01"`
  layers have no port consumer today.
- GM liquid code note: LIQUID_03's hazard code **174 is read by no gameplay
  consumer** (PC drown tests 172 only — `player.gd:653-665` mirrors GM;
  grep of `PC_*` for 174/liquid: no hits). The recede needs **no**
  `tw.liquid` mutation.

**Draw** (`gml_Script_Challenge_SwitchB_draw.gml`): two cached surfaces —
a 16×8 "lip" strip stamped from tileset tile `TSRC1+2 = 242` of
`ts_Natural_1a_WRB` (`:27-41`), and a per-fall body surface of tile
`TSRC2 = 248` stamped with random ±1 flips (`:47-73`). Per frame: lip drawn
across the current width with `xoff = 3*sign(counter1&4) + ((cur_xl−xl)&7)`
shimmer; body drawn via `draw_surface_part` cropped to the CURRENT rect,
v-scrolled by `YOFF1 = 8 − (counter1 & 7)` (1 px/f), `YOFF0=3` down-shift,
`YOFF2=2` lip overlap, centered crop `(_surf_w − _w) >> 1`, under the mob
palette swap (`:76-102`). `_end` frees the surfaces/map.

**Feasibility verdict: a minimal targeted ver-4 is VIABLE — size S-M.**

- Have already: SwchB plates (`pressure_plate.gd`), the exact ceremony
  machinery (`challenge_switch.gd` ver-1/3 — add a ver-4 branch), per-layer
  `TileMapLayer` nodes with the Tiled names + the `tw.liquid` grid
  (`scene_loader.gd:216-254`).
- Build: on ver-4 init, locate + hide/free the `LIQUID_03` TileMapLayer
  (mirror of `tile_layer_delete`); build the two rect records (scan the
  layer cells or `tw.liquid == 174` runs — expected literals above); a
  draw node with two pre-rendered textures (242 lip, 248-flip body) and the
  exact recede cadence; no persistence (GM-exact one-shot per visit).
- **Defer explicitly**: the burnable-extinguish coupling — meaningless until
  FIRE + a Burnable port exist (both already in DEFERRED). Honest note:
  what the puzzle *gates* in these rooms is burnables behind the falls, so
  a minimal ver-4 delivers the felt content (plates → the falls drain) but
  not a new traversal unlock; the rooms are traversal-identical pre/post
  recede in today's port either way.
- Probe (probe_palace, MazIs_156): 2 records with literals XL 176/256,
  YT 280, w 32, h 232; press plates → 48f pc_lock; +8f → width 30; narrow
  phase ends at w=2 after ~120f; sink phase ~1.5px/f; `_Active` 0 at
  height 0; layer hidden; fresh re-entry restores both falls.

---

## Suggested slicing (extractor changes first, each diff-gated)

1. **Slice A** — extract_spawns `ev()` unary-minus + exit-type token map:
   predicted diff = +2 exit rows (§2b literals) + 61 `type` null→int,
   byte-identical otherwise. Port-side: door routing by `type & 16`
   (+ verify one etB2 door in-game). Close the DEFERRED open-flag item and
   fix the stale `challenge_switch.gd:8` comment.
2. **Slice B** — extract_combat sequential `parse_objects`: predicted diff =
   §1.4 exactly. Same wave: §1.5 hardcode→json migration + consumer audit +
   suite; user-eyeball list: Kakusu palette/hitboxes, Stalfos sword
   response, spike/pushable damage unchanged in PalcF/G.
3. **Slice C** — Challenge_BlockConfiguration ver 2 (needs the BlckB
   chain-release extension).
4. **Slice D** — Challenge_SwitchB ver 4 minimal (no Burnable coupling).

## Open questions

1. `main.gd:1936` respawn-class semantics for the 52 recovered objects —
   does any current probe/soak depend on the default-2 fallback? (Audit in
   Slice B; the GML values are authoritative.)
2. StalA react_sword 247: which sword attack bit is 8, and does the port's
   react_sword consumer already mask per-bit? (Determines whether the change
   is felt.)
3. etB2/etB3 door behavior in GM's PC exit scan: confirm `PC_update_1c`
   tests the DOOR bit (`& 16`) rather than equality before switching the
   port to bit tests (one grep + read; expected yes given the composed
   constants).
4. Ver-2's `challenge_id` derivation (`init_vars_Challenge_2a`) — the port
   persists by scene key (as ver-1/3 already do); byte-exact key parity is
   not required unless save-compat with GM saves ever matters (it doesn't).
5. Ver-4 in MazIs_167: same waterfall literals as 156 (verified identical
   footprints); the BlckB pair exists only in 156 — no ver-4 interaction
   (they're the room's own puzzle furniture).

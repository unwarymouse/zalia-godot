# TEAM A — Walkers & crawlers + Hoppers & jumpers — GM-vs-port fidelity ledger

Research-only audit. Sources: official GML in `ZALiA-src/scripts/`, port in
`godot/scripts/` + `godot/data/enemies.json`. Every claim cited `file:line`.
4.4 signed-byte math throughout (spd ×16; byte ≥128 = negative).

---

## ⚠️ Cross-cutting finding: HP/XP index resolution (READ FIRST)

The GM stat chain is: `GameObjectData_Create.gml` prop2 **hp/xp columns are
INDICES**, resolved `hp = g.dl_HP[HP_IDX]`, `xp = g.dl_XP[XP_IDX]`
(`GO_set_prop_values.gml`, task-cited :23-26; and see BossBot below).

`init_data_hp.gml:10-40` → index→value:
`0:0 1:1 2:2 3:3 4:4 5:6 6:8 7:10 8:12 9:14 10:16 11:18 12:20 13:24 14:28 15:32 16:40 17:48 18:56 …`

`init_data_xp.gml:13-56` → index→value:
`0..7 = 0..7 ; 8:8 9:9 10:10 11:15 12:20 13:25 14:30 15:40 16:50 17:60 18:70 … 22:150`

**Proof the index model is right, not literal:** `BossBot_update.gml:6` +
`GameObjectData_Create.gml:2323` — BoBoA `hp=$12`; the code comment says "spawns
w/ $38 hp" ($38 = 56); `dl_HP[$12=18] = 56`. Literal $12 would be 18. ✔ So the
index model holds. Octorok base `hp=$04` → `dl_HP[4]=4`, which matches its port
value 4 — also confirms.

**The problem:** `godot/data/enemies.json` (and the canon `notes/z2_enemy_reference.md`)
resolve SOME enemies by this index (BoBoA 56, Aruroda 32, Boggnipp 3) but give
much LOWER numbers for others than the GML index yields (Aneru, Leever, Megmat,
Tektite, StalA, Lowder, Myu, Girubokku). The reference doc's own `GObjData`
line citations are STALE (it cites `Aneru … GObjData:966`, but line 966 in the
current file is `Challenge_SpellSequenceA`; Aneru is at :2180) — so its HP
column is built against an older data table and is not trustworthy. Per the
project rule "official GML is authoritative", I report the **GML-resolved**
values below and mark the json deltas as MISMATCH **(needs human adjudication —
possible intentional rebalance, but currently undocumented in DEFERRED.md)**.

Per-enemy GML-resolved HP/XP vs json (row cites under each enemy):

| Enemy | GML hp idx→val | GML xp idx→val | json hp/xp | HP match? | XP match? |
|---|---|---|---|---|---|
| Aneru01 v1/2 | $08→12 | $0C→20 | 3 / 5 | ✗ | ✗ |
| Aneru01 v3 | $08→12 | $0E→14 | 3 / 5 | ✗ | ✗ |
| Myu_A | $03→3 | $03→3 | 2 / 2 (`_def`) | ✗ | ✗ |
| LeevA | $0A→16 | $0A→10 | 4 / 10 | ✗ | ✔ |
| LowdA | $04→4 | $03→3 | 2 / 2 | ✗ | ✗ |
| MegmA | $04→4 | $05→5 | 2 / 3 | ✗ | ✗ |
| WosuA | $02→2 | 0 | 2 / 2 | ✔ | ✗ (xp 2 vs 0) |
| Stallakk | $07→10 | $0D→25 | 6 / 30 | ✗ | ✗ |
| GiruA | $0A→16 | $0C→20 | 6 / 15 (`_def`) | ✗ | ✗ |
| Aruroda01 | $0F→32 | $16→150 | 32 / 150 | ✔ | ✔ |
| Boggnipp01 | $03→3 | $05→5 | 3 / 5 | ✔ | ✔ |
| StalA v1 | $06→8 | $0E→30 | 6 / 30 | ✗ | ✔ |
| TektA | $0D→24 | $10→50 | 4 / 10 | ✗ | ✗ |
| Tyell | HPbf(255) | 0 | 255 / 0 | ✔ | ✔ |
| BoBoA | $12→56 | 0 | 56 / 0 | ✔ | ✔ |

This single issue produces ~9 of the HP/XP mismatches counted per-enemy below.
Highest-impact item in this batch. (If the intent was to match the reference
doc, then the reference doc + json BOTH need a re-extraction pass against the
current `GameObjectData_Create.gml`.)

---

## WALKERS & CRAWLERS

### 1. Aneru01 (red Octorok) — `Aneru_update.gml` (= `Octorok_update.gml`)
**GM spec.** `Aneru_update.gml:4` calls `Octorok_update()` verbatim.
- Data row `GameObjectData_Create.gml:2184-2186`: v1/2 `PIc hp$08 xp$0C`, v3 `PIb hp$08 xp$0E`.
- `Aneru_init2.gml:7` `VSPD_GRAV=2`. Abilities per ver (`:12-37`): v1 = JUMP+SHOT, proj **Rock2 v1**; v2 = JUMP+SHOT+WALK, Rock2 v1; **v3 = JUMP+SHOT, proj Fireball1 v1** (`:31-36`).
- Jump: `Octorok_update.gml:26-30` on `counter&$7F==0` (frames 0,128) `vspd=$E0` (−32 = −2.0 px/f). Gravity `vspd_grav=2`.
- Shot at apex: `:55-64` when `vspd==0 || vspd<grav`, if `is_facing_pc` and a GOC slot free → `GOC1_create(xl,yt,…)`.
- Walk (v2 only, `:73-89`): wall `cs&3` → flip facing & `hspd=byte_negate`; `updateX`; on `(counter<<1)&$FF==$80` (frames 64,192) re-face pc, `hspd=$08*facing` (0.5 px/f).
- v2 grounded shot: `:94-106` `timer=rand()|$80`, fires when `cs&4 && is_facing_pc`.

**Port.** `main.gd:1780` → `EnemyWalker.make_octorok` → `Kind.OCTOROK`, `can_hop=true` (`enemy_walker.gd:104-107,271-303`). json `Aneru01` `enemies.json:51-63`.

**Verdict: MISMATCH (3).**
1. **Projectile for v3.** GM v3 fires **Fireball1** (`Aneru_init2.gml:34`); port hard-codes `spawn_enemy_shot("rock2", …)` for ALL vers (`enemy_walker.gd:284,303`). The ctor comment even acknowledges "236 (v3)" but the code never uses it. Aneru v3 spits the wrong projectile.
2. **HP** 12 (GML) vs 3 (json). 3. **XP** 20/14 (GML) vs 5 (json). (see cross-cutting.)
*Hop-turret vs walk split, jump vspd $E0, apex-shot, 0.5 px/f walk all match.*

**Fix sketch.** Route Aneru v3 to `fireball1` (add a per-ver projectile to `make_octorok`/def); reconcile Aneru HP/XP with the GML index table.

---

### 2. Myu_A — `Myu_update.gml` (= `Bot_update.gml`)
**GM spec.** `Myu_update.gml:4` calls `Bot_update()`. `Myu_init2.gml`:
- `:4` `init_vars_Bot()`; `:9` `GO_init_palidx(PI_MOB_BLU)` → **BLU**; `:11` `abilities|=ABL_WALK` (no JUMP).
- Data row `:2712` `PIc hp$03($03=3) xp$03(3)`.
- HP/XP overrides: PalcC-F `XP_IDX=$05` (`:19-21`); PalcG/H `ATTACK_LEVEL=4, HP_IDX=$0D(→24), XP_IDX=$0A(→10)` (`:24-35`).
- **Bot AI** (`Bot_update.gml`): ground WALK bot — alternates idle/walk *periods* (`:140-147` `is_idle` flips; idle timer `$C0|rand&$3F`, walk timer `$40|rand&$3F`; `walk_dir = random ±1`); while walking, on `counter&$F ∈{3,$F}` sets `hspd = HSPD_WALK2/1 * walk_dir` (`:114-132`). It **wanders**, it does not home on the PC (no JUMP bit for Myu).

**Port.** `main.gd:1934` → `EnemyWalker.make("Myu_A")` → `Kind.GERU` (`enemy_walker.gd:203-204`), `_def_for Myu_A` `:154-162` hp2/xp2, palette `RED`(v2)/`ORG`, approach_dist 4096, walk_speed 4. GERU path (`:312-325`) walks straight toward the PC every frame.

**Verdict: MISMATCH (4).**
1. **Wrong AI family.** GM Myu = Bot_update (random idle/walk wander); port = Geru (relentless approach-the-PC walk). Fundamentally different movement.
2. **Palette** BLU (GML `Myu_init2.gml:9`) vs RED/ORG (port `:160`).
3. **HP** 3 (GML) vs 2 (port). 4. **XP** 3 (GML) vs 2 (port). Also the Palc HP/XP/attack-level overrides are entirely absent.

**Fix sketch.** Give Myu a real Bot-wander brain (or route Myu_A through `EnemyBot`), set palette BLU, hp/xp to the index values, and add the palace HP/XP/attack overrides.

---

### 3. LeevA (Leever) — `Leever_update.gml`
**GM spec.** Burrowing sand-cycle, 4 sub-states (`Leever_init2.gml:13-17`): NEWXY→SURFC→MOVEX→SBMRG.
- NEWXY (`Leever_update.gml:29-63`): X = `view_xl_og + rand + ww_`, Y from `Leever_in_ground_y`; face pc; `hspd=$10*dir` (=16, 1 px/f); `timer=$50`(80).
- SURFC (`:71-93`): while `timer<$1A(26) && !(timer&1)` rise `y-1`; then `timer=$30|(rand>>1)`.
- MOVEX (`:101-134`): move while solid ground ahead, else force submerge; `timer=$20`(32).
- SBMRG (`:142-164`): while `timer&1` sink `y+1`; `timer=$30|(rand>>1)`.

**Port.** `main.gd:1824` → `EnemyEmplace.Kind.LEEVER`, `_tick_leever` (`enemy_emplace.gd:431-476`). json `LeevA` `enemies.json:171-181`.

**Verdict: MATCH (behavior) / MISMATCH (1 stat).**
- State machine, timers ($50→80, $30|→48|, $20→32), rise/sink cadence, hspd 16, ground-ahead abort all match (`:435-476`).
- Minor: NEWXY X anchor uses `player.xl-240+rnd` (PC-relative proxy) vs GM `view_xl_og+rnd` (camera-left). Acceptable proxy; note if camera ≠ PC-128 in edge rooms.
- **HP** 16 (GML `:2581` `hp$0A`) vs 4 (json). XP 10 matches.

**Fix sketch.** Reconcile Leever HP to the index value; optionally use true camera-left for the NEWXY anchor.

---

### 4. LowdA (Lowder) — `Lowder_update.gml`
**GM spec.** Crawler.
- `:28` `hspd = (hspd<<is_facing_pc)&$FF` — DOUBLE speed while facing PC; updateX; restore.
- Aggro qual `_C1a = pc.yt+$10 >= yt` (`:37`); walk-off-ledge qual `_C1b = pc.yt-$08>=yt && ver==2` (`:39`).
- Edge `_C2a` (was grounded, now not), falling `_C2b`, room-edge `_C3a = xl<cam_xl_min() || xr>cam_xr_max()` (`:42`).
- Ground: clip-correct, vspd=0. Falling/crawl-down: `updateY2($20,3)` = grav 32 term 3 (`:51`).
- Turn `cs&3 || (_C2a && !_C1b) || _C3a` → flip, `updateX` twice (`:57-67`).
- Aggro charge: `_C1a && !timer && cs&4` → face pc, `hspd=8*facing`, `timer=$A0`(160) (`:71-79`).

**Port.** `main.gd:1795` → `EnemyGround.Kind.LOWDER`, `_tick_lowder` (`enemy_ground.gd:165-201`). json `LowdA` `enemies.json:64-74`.

**Verdict: MATCH (behavior) / MISMATCH (2 stat + 1 minor).**
- Speed-double, ledge/version rules, `step_y2(32,3)`, double-updateX turn, `timer=160` all match.
- Minor: room-edge proxy `xl<player.xl-248 || xl+ww>player.xl+264` (`:184`) vs GM `cam_xl_min/cam_xr_max`.
- **HP** 4 (GML `:2591` `hp$04`) vs 2 (json). **XP** 3 (GML `xp$03`) vs 2 (json).

**Fix sketch.** Reconcile HP/XP; consider true camera bounds for the room-edge turn.

---

### 5. MegmA (Megmat) — `Megmat_update.gml`
**GM spec.** Perpetual hopper.
- Ceiling `cs&8` → `vspd=0`, `y+1` (`:15-19`); wall `cs&3` → flip, `hspd=(-hspd)` (`:23-27`); `updateX`.
- Land `cs&4` (`:33-39`): re-face pc, `hspd=$8*facing` (0.5 px/f), `vspd=$FB+(rand&$1)` (251/252 — literal-px updateY2, NOT 4.4).
- `updateY2($30,$30)` = grav 48, term 48 (`:43`).

**Port.** `main.gd:1793` → `EnemyGround.Kind.MEGMAT`, `_tick_megmat` (`enemy_ground.gd:147-160`). json `MegmA` `enemies.json:2-12`.

**Verdict: MATCH (behavior) / MISMATCH (2 stat).**
- `step_y2(48,48)` (`:159`), `vspd=251+(randi()&1)` (`:158`), `hspd=8*facing`, ceiling/wall/land order all match.
- **HP** 4 (GML `:2640` `hp$04`) vs 2 (json). **XP** 5 (GML `xp$05`) vs 3 (json).

**Fix sketch.** Reconcile HP/XP.

---

### 6. WosuA (Wosu) — `Wosu_update.gml`
**GM spec.** Loping runner.
- `Wosu_init2.gml:41-42` `HSPD1=$10`(16, 1.0 px/f); `hspd=HSPD1*facing`. `:9` `GO_init_palidx(PI_MOB_ORG)` → **ORG**. `:44` `vspd_grav=2`.
- `Wosu_update.gml:13-18`: on `cs&4` → clip-correct, `vspd=$F0` (240 = −16 = −1.0 px/f bounce), `counter=!counter`.
- Wall `cs&3` flip (`:28-32`). ver2 on `state_EXPLODE` spawns Flame1 at `x-4` (`:38-45`).

**Port.** `main.gd:1797` → `EnemyGround.Kind.WOSU`, `_tick_wosu` (`enemy_ground.gd:204-219`), death flame `die_start` `:94-101`. json `WosuA` `enemies.json:134-146`.

**Verdict: MISMATCH (2 + 1 stat).**
1. **Speed.** json `speed:24` (`enemies.json:139`) → port runs at 24 (1.5 px/f); GM `Wosu_init2.gml:41` `HSPD1=$10`=16 (1.0 px/f). Too fast.
2. **Palette.** json `pal:"PUR"` (`:136`); GM `Wosu_init2.gml:9` = **ORG**.
3. **XP** 0 (GML `:2855` `xp 0`) vs 2 (json). (HP 2 matches.)
- Bounce vspd=240, counter toggle, wall-flip, ver2 death-flame all match.

**Fix sketch.** Set WosuA speed 16 and palette ORG in enemies.json; set xp 0. (Note: the `SpWoA` spawner stream uses its own 12/20 hspd — `spawner.gd:101-103` — that's a separate path.)

---

### 7. Stallakk (walking Stalfos) — `Stallakk_update.gml`
**GM spec.** Ground pacer w/ sword thrust — **NOT** the hopping Stalfos.
- Sub-states IDLE1 (stand; `timer==$08` flips facing), IDLE2 (walk `Idle_HSPD*facing`), ATTACK0 (delay `$08`), ATTACK (`Attack_HSPD*facing`, re-face on `counter1&$3F`) — `Stallakk_update.gml:74-137`.
- Attack trigger (`:53-69`): when facing PC, `abs(x-pc.x)<=Attack_DIST` and vertical overlap → `timer=Attack_Delay_DUR($08)`, ATTACK0.
- ATTACK state extends a SwordHB (`:16-24` `GOB_sword_collision_1a`). Height 16×32 body, no chain, no gravity hop.
- Data row `:2784` `PIb $67 $19 hp$07(→10) xp$0D(→25)`; palette PIb.

**Port.** json `Stallakk` `enemies.json:315-325` tags `ai:"stalfos"`, `arch:"hop"`, Stalfos sprites → `main.gd:1803` routes to **`EnemyJumper.Kind.STALFOS`** (the *hopping* Stalfos with chain-hang, `enemy_jumper.gd:205-266`).

**Verdict: MISMATCH (major — wrong AI, 4).**
1. **Whole AI wrong.** Stallakk is routed to StalA's hopping/chain-hang/jump brain. GM Stallakk paces (stand↔walk), never hangs from a chain, never hops; it attacks with a lunging sword-thrust at `Attack_DIST`. Completely different feel + the chain graphic will draw on a floor pacer.
2. **HP** 10 (GML) vs 6 (json). 3. **XP** 25 (GML) vs 30 (json). 4. **Palette** PIb (varies) vs ORG (json).

**Fix sketch.** Give Stallakk its own pacer brain (IDLE1/IDLE2/ATTACK0/ATTACK with `Idle_HSPD`/`Attack_HSPD` and a sword-thrust hitbox at `Attack_DIST`); stop routing it through the hopping Stalfos; fix hp/xp/palette. Needs `Stallakk_init2.gml` for the exact `Idle_HSPD`/`Attack_HSPD`/`Attack_DIST`/durations (NOT YET READ — name it as a required source).

---

### 8. GiruA (Girubokku) — `Girubokku_update.gml`
**GM spec.** Slow hover-crawler with a FRONT SHIELD.
- `Girubokku_init2.gml:8` `GO_init_palidx(PI_MOB_RED)` → **RED**; `:13-14` `ShieldHB_IDX=6`.
- `Girubokku_update.gml`: while `!timer`: bob — on `counter&$20`, `vspd = counter&$40 ? -8 : +8`, `updateY` (`:11-15`); `counter++`; re-face pc on `!(counter&$3F)` (`:20`); `hspd=8*facing`, `updateX` (`:22-23`).
- **Shield/eye:** `:29-35` `if(!GOB_shield_collision_1a() || f.items&ITM_SWRD)` → the front shield **blocks the sword** (clank) unless the level-2 sword pierces; on a passing hit, `1/32` chance `timer=$3F` (eye-open window during which it holds still).
- Data row `:2518` `hp$0A(→16) xp$0C(→20)`, PIb.

**Port.** `main.gd:1939` → `EnemyFloat.make("GiruA")` → `Kind.GIRU`, `_tick_giru` (`enemy_float.gd:182-197`), `_def_for GiruA` `:95-101` hp6/xp15 palette ORG.

**Verdict: MISMATCH (2 behavior + 3 stat).**
1. **No shield.** Port `_tick_giru` has zero shield/clank/eye-open logic — Girubokku's defining trait (sword-immune from the front unless upgraded) is missing. It's a plain damageable bobber.
2. **No lvl-2-sword-pierce / eye-open freeze** window.
3. **Palette** ORG (port `:99`) vs RED (GML). 4. **HP** 6 vs 16. 5. **XP** 15 vs 20.
- Vertical bob (±8, counter gates) and 8*facing crawl match.

**Fix sketch.** Add a `ShieldHB_idx=6` front-shield clank (pierced only with `items&SWORD`) and the 1/32 eye-open freeze to the GIRU tick; fix palette RED and hp/xp.

---

### 9. Aruroda01 (32-HP mini-boss) — `Aruroda_update.gml`
**GM spec.**
- `Aruroda_init2.gml:4` palette BLU; `:14` `vspd_grav=2`; `:18-19` proj **Fireball1 v2**; `:24` `ShieldHB_IDX=$FF` (shield copies body dims); `:28-32` `DUR_EYE_OPEN=$20`(32), `DUR_TAIL_FORWARD=$10`(16).
- `Aruroda_update.gml`: `GO_update_cs`; `Enemy_update_3` (vertical/clip); while `!tmr_eye_open` the shield copies body HB and `GOB_shield_collision_1a` (`:11-16`) — **sword-immune while eye closed** unless `f.items&ITM_SWRD` (`:23-27`).
- Movement: `GOB_update_1`, `updateX` if `!(cs&3)` (`:40-44`); re-face pc on `!(counter1&$3F)` (`:46`); `Enemy_update_2` sets hspd (a wandering ledge-pacer) (`:51`).
- Timers: eye-open rolled `!((RandomOG^$FF)&$FC)` → 32f (`:55`); tail-forward `!(RandomOG&$3F)` → 16f (`:56`); at tail frame `DUR-8` and on-screen → `GOC1_create` Fireball1 (`:58-64`).
- Data row `:2198` `hp$0F(→32) xp$16(→150)`.

**Port.** `main.gd:1830` → `EnemyEmplace.Kind.ARURODA`, `_tick_aruroda` (`enemy_emplace.gd:266-301`), hit model `:285-301`. json `Aruroda01` `enemies.json:372-384`.

**Verdict: MATCH (mostly) / MISMATCH (1: movement).**
- HP 32 ✔, XP 150 ✔, palette BLU ✔, Fireball1 v2 ✔, eye-open shield-immune + lvl2-pierce ✔ (`:285-301`), tail-fire at frame 8 ✔ (`:271-273`), re-face 64f ✔, eye/tail probabilities matched (`:276-279`).
1. **Movement.** GM Aruroda paces/wanders via `Enemy_update_2/3` (`Aruroda_update.gml:8,51`); the port comment (`enemy_emplace.gd:264-265`) states it's "simplified to stationary, like Zora (DEFERRED)". So it doesn't move. Conscious gap, but a fidelity miss.

**Fix sketch.** Port the `Enemy_update_2` ledge-pace so Aruroda ambles + turns at walls instead of standing still.

---

## HOPPERS & JUMPERS

### 10. Boggnipp01 — `Boggnipp_update.gml` / `_init1/2`
**GM spec.** Flying charge-hopper (no gravity).
- `Boggnipp_init1.gml`: `HSPD_PACE=$0C`(12), `HSPD_CHARGE=$20`(32), `VSPD_JUMP=$EA`(234), `ATTACK_DIST=$50`(80), `AGRO_DIST=+$80`(208), `RESET_DIST=+$20`(112), `YT_IDLE=-$05` (`:30-43`).
- `Boggnipp_init2.gml:11-17`: hover at `spawn_yt+YT_IDLE`, `hspd_impel=dir_to_pc`, `hspd=HSPD_PACE*impel`.
- `Boggnipp_update.gml`: wall/room-edge reverse (`:33-55`); states IDLE (pace, reverse every 256f, aggro when `abs(x-pc)<=AGRO_DIST` & vertical band → CHARGE) / CHARGE (accel to `HSPD_CHARGE`, strike dist halved if PC closing → JUMP if speed ≥ half) / JUMP (short arc back to `YT_IDLE`) / RESET (back off `RESET_DIST`). `facing=hspd_impel`.
- Data row `:2300` `hp$03(3) xp$05(5)`, PIb.

**Port.** `main.gd:1786` → `EnemyBoggnipp.make`, full brain `enemy_boggnipp.gd`.

**Verdict: MATCH.**
- All constants verbatim: `HSPD_PACE 12`, `HSPD_CHARGE 32`, `VSPD_JUMP 234`, `ATTACK_DIST 80`, `AGRO 208`, `RESET 112`, `YT_OFFSET -5` (`enemy_boggnipp.gd:11-17`). State machine + accel-ramp + jump-arc + edge reverse + `facing=impel` all match (`:101-140`). HP 3/XP 5 ✔.
- Minor: palette hard-set ORG (`:44-45`) — data row is PIb; if PIb≠ORG here, verify. Vertical aggro band `≤32` (`:107`) vs GM `(pc.hh-hh_)+$10` (`:88`) ≈40 — small.

**Fix sketch.** None required; optionally align the aggro vertical band constant.

---

### 11. StalA (hopping Stalfos) — `Stalfos_update.gml`
**GM spec.**
- Inert until on-camera: `:7-15` if `!counter && !wINwAll(xl,ww,view_xl_og,VIEW_W_OG)` → pin at `spawn_yt`, hspd 0, exit. `counter=1` marks detach (`:24`).
- Chain hang (`Stalfos_init2` `mod_STALFOS_CHAIN`) — anchor re-snap to ceiling.
- Behavior 0 idle/1 drawback/2 stab/3 downstab; `timer=$F`(15) per phase (`:65-100`).
- Grounded (`:203-243`): `hspd=0`; if `dist>=$1E`(30) approach; else if `!timer && !vspd && !behavior`: roll `rand&3` → stab (`behavior=val<3`, timer 15) OR jump `vspd=$CD`(205); close-range hspd is the **asymmetric $0A right / $F2(−14) left** (`:215-219,238-239`).
- Upthrust immune: `:117` `if pc.behavior==STAB_UP SwordHB_collidable=false`. Shield via `GOB_shield_collision_1a`.
- Data row `:2395` v1 `hp$06(→8) xp$0E(→30)`.

**Port.** `main.gd:1803` (ai `stalfos`) → `EnemyJumper.Kind.STALFOS`, `_tick_stalfos` (`enemy_jumper.gd:205-266`), chain `_setup_chain` `:397-415`. json `StalA` `enemies.json:75-85`.

**Verdict: MATCH (mostly) / MISMATCH (2).**
- On-camera gate (`:208-220`), chain hang, approach `hspd=10*facing` (`:249`), dist 30 (`:248`), stab pulses timer 15 (`:229,254`), jump `vspd=205` (`:256`), upstab-whiff (`:157-158`), shield mirror all match.
1. **Left/right speed asymmetry lost.** GM close-range uses `hspd=$0A` right / `$F2`(−14) left (`Stalfos_update.gml:217-219`); the port uses a symmetric `10*facing`. The intentional "left is faster than right" quirk isn't reproduced.
2. **HP** 8 (GML index) vs 6 (json). (XP 30 ✔.)

**Fix sketch.** Reproduce the $0A/$F2 asymmetric close-range hspd; set HP 8.

---

### 12. TektA (Tektite) — `Tektite_update.gml`
**GM spec.**
- Leap gate on `vspd&$2 || !vspd` (`:28`); `counter==$10`→`$F1` wrap else `+1` (`:31-33`); at `counter==$F8 && !(rand&1) && cs&4` → `vspd=$C5`(197), `y-1` (`:37-43`).
- Land clip-correct/vspd0 (`:56-61`); re-aim ONLY when `!vspd` (`:73-77`); airborne keeps prior facing, `hspd=$10*facing`(16) (`:79-86`).
- Bullet2: `!(counter1&$3F) && !(rand&1)` → `GOC1_create` Bullet2, red pal (`:94-105`).
- BodyHB short/tall swap on `(counter+8+carry)&$FF >= $10` (`:112-113`).
- Data row `:2420` `hp$0D(→24) xp$10(→50)`, `SWDc PRJb`.

**Port.** `main.gd:1801` → `EnemyJumper.Kind.TEKTITE`, `_tick_tektite` (`enemy_jumper.gd:169-200`). json `TektA` `enemies.json:121-133`.

**Verdict: MATCH (behavior) / MISMATCH (2 stat + 1 minor).**
- `vspd=197`, counter `16→241`, `counter==248` jump, hspd 16, ground-only re-aim, Bullet2 on 64f window all match (`:172-199`).
1. **HP** 24 (GML index) vs 4 (json). 2. **XP** 50 (GML) vs 10 (json).
3. Minor: the BodyHB short/tall mid-hop swap (`Tektite_update.gml:112-113`) isn't modeled (port draws only). Small hitbox-timing gap.

**Fix sketch.** Fix HP/XP to 24/50; optionally add the mid-hop hitbox height swap.

---

### 13. Tyell (ZALiA original) — `Tyell_update.gml` / `_init2` / `Tyell_update_1`
**GM spec.** Disguised breakable brick that launches at the PC.
- `Tyell_init2.gml:84-90` writes itself as a 2×2 UNIQUE breakable+solid tile; `:95` `timer=IDL1_DUR`.
- Manager promotes one at a time within AGRO_DIST; after `LaunchCountdown`, aims along one axis at `AIM_SPD`, lines up the PC, then charges the perpendicular axis at `ATCK_SPD`, shattering on any solid (`Tyell_update.gml:130-227`); `Tyell_update_1.gml` clears its 4 tiles.
- ver: v1 vertical-first, v2 horizontal-first (`:145-150,180-208`); `ATK_LEVEL` shifts aim `+$10` (`:194-195`).
- Data row `:2444` `hp HPbf(255) xp 0`, PIg.

**Port.** `main.gd:2463` → `EnemyTyell.make`, full brain `enemy_tyell.gd`.

**Verdict: MATCH (UNVERIFIED constants).**
- IDLE→COUNTDOWN→ATK1(aim)→ATK2(charge)→shatter, manager cap 1 (nearest idle), self-drawn block + solid footprint, ver axis split, atk_level +16, smash-by-glove-sword all present (`enemy_tyell.gd:76-219`).
- **UNVERIFIED:** the constants `AGRO_DIST=192`, `AIM_SPD=16`, `ATCK_SPD=48`, `ATK_DELAY1=16`, `LaunchCountdown 80+rand64` (`:17-21,45`) come from `Tyell_init1.gml`, which I did **not** read — name it as the source to confirm these five numbers.
- HP 255 / XP 0 ✔ (port `set_vitals(255,0)` `:44`).

**Fix sketch.** Verify the five launch constants against `Tyell_init1.gml`; otherwise faithful.

---

### 14. BoBoA (BossBot, 56 HP) — `BossBot_update.gml` / `_1` / `_2`
**GM spec.**
- Split trigger `:5-11`: `if !hp || hp < dl_HP[HP_IDX]-8` → `state=0`, `BossBot_update_2` (spawn Bots), exit.
- Hide/reveal (`:18-40`): behavior 0 HIDING faces pc via `DC91_carry`; `_ATTACK_DIST=ATK_DIST` (+8 if vertically close, `:28`); `_IN_DIST = abs(x-pc.x)+carry < ATTACK_DIST`; enter behavior 1 REVEAL when in-dist.
- Attack (`BossBot_update_1.gml`): `updateY`; on `cs&4 && !(rand&$7)` → face pc, `hspd=$10*facing`(16), `vspd=$E8`(232), re-updateY (`:10-22`); `updateX` if `!(cs&4) && !(cs&3)`.
- Burst (`BossBot_update_2.gml`): 5× `Bot_A` v1 at xOff `-24,-24,-8,-8,8` / yOff `4,8,0,8,4`; each `hspd=(RandomOG&$1F)+$F0`, `vspd=$D0`(208), `HP_IDX=$1C`, `stun_timer=1`.
- Data row `:2323` `hp$12(→56) xp 0`, PIc.

**Port.** `main.gd:1788` → `EnemyBossBot.make`, brain `enemy_bossbot.gd`. json `BoBoA` `enemies.json:362-370`.

**Verdict: MATCH / MISMATCH (1 minor).**
- HP 56 ✔, XP 0 ✔, split threshold `hp < max-8` ✔ (`:68`), hop `rand&7==0`, `hspd 16`, `vspd 232` ✔ (`:97-100`), 5-Bot burst offsets `[-24,-24,-8,-8,8]/[4,8,0,8,4]` ✔, child `vspd 208`, `hspd (rand&31)+240`, `stun 1` ✔ (`:115-133`).
1. Minor: `ATK_DIST=48` (`enemy_bossbot.gd:9`) is **UNVERIFIED** vs `BossBot_init2.gml` (not read). The GM `ATK_DIST` constant lives there — confirm 48. Also GM's `DC91_carry` distance contribution and the HIDING/REVEAL vs plain-in-dist distinction are approximated (`:81-86`).
- Palette: port BLU (`:42-43`) — data row PIc; verify PIc maps to BLU here.

**Fix sketch.** Confirm `ATK_DIST` and palette against `BossBot_init2.gml`; otherwise faithful.

---

## SUMMARY TABLE

| Enemy | Verdict | Mismatches | Severity |
|---|---|---|---|
| Aneru01 | MISMATCH | 3 (v3 projectile, HP, XP) | MED (projectile), LOW (stats*) |
| Myu_A | MISMATCH | 4 (AI family, palette, HP, XP) | HIGH |
| LeevA | MATCH / stat | 1 (HP) | LOW* |
| LowdA | MATCH / stat | 2 (HP, XP) | LOW* |
| MegmA | MATCH / stat | 2 (HP, XP) | LOW* |
| WosuA | MISMATCH | 3 (speed, palette, XP) | MED |
| Stallakk | MISMATCH | 4 (wrong AI, HP, XP, palette) | HIGH |
| GiruA | MISMATCH | 5 (no shield, no eye/pierce, palette, HP, XP) | HIGH |
| Aruroda01 | MATCH / gap | 1 (stationary; movement deferred) | MED |
| Boggnipp01 | MATCH | 0 | — |
| StalA | MATCH / stat | 2 (L/R speed asym, HP) | LOW-MED |
| TektA | MATCH / stat | 3 (HP, XP, hitbox swap) | LOW-MED* |
| Tyell | MATCH (unverif) | 0 (5 constants unverified) | LOW |
| BoBoA | MATCH | 1 (ATK_DIST unverified) | LOW |

*HP/XP severity depends on adjudicating the cross-cutting index-resolution issue.

## HIGHEST-IMPACT FIXES
1. **Systematic HP/XP under-set** — `enemies.json` (+ canon reference doc) disagree with the GML `dl_HP`/`dl_XP` index resolution for Aneru(12/20), Leever(16), Megmat(4), Tektite(24/50), StalA(8), Lowder(4), Myu(3), Stallakk(10/25), Girubokku(16/20). Proven correct for BoBoA(56)/Aruroda(32). Needs a re-extraction/adjudication pass; the reference doc's line cites are stale (966≠Aneru).
2. **Stallakk uses the wrong AI wholesale** — routed to the hopping chain-Stalfos brain; it should be a ground pacer with a sword-thrust (needs `Stallakk_init2.gml`).
3. **Myu uses the wrong AI** — Geru approach-walker instead of Bot random-wander; also palette BLU, HP/XP, palace overrides missing.
4. **Girubokku has no front shield / eye-open mechanic** — its defining sword-immunity (idx 6, pierced only by the lvl-2 sword) is absent; palette RED, HP/XP wrong.
5. **Aneru v3 fires rock2 instead of Fireball1**; **WosuA runs at 24 not 16 and is PUR not ORG**.

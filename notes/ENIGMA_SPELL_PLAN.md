# ENIGMA (spell bit 64) — the last unported spell

Port of GameMaker spell bit **64** = `_ENIGMA` (Zelda II "SPELL"). GM has 9
spells; the port shipped 8 (PROTECT 1 / JUMP 2 / HEAL(LIFE) 4 / FAIRY 8 /
FIRE 16 / REFLECT 32 / THUNDER 128 / SUMMON 256). This closes the set.

All GM citations are `extracted/code/gml_Script_*.gml:line`. Randomizer,
quest 2, TownB, cucco branches are OUT OF SCOPE by standing user ruling — the
`Rando_*` / `_Randomize_Enemy_ENIGMA` legs below are documented for
completeness but **not** ported.

---

## 1. Effect spec — what ENIGMA does

The cast pipeline is already generic in the port; only the **effect** is new.

### 1.1 Cast (already handled by the port's generic path — no new work)

`cast_spell.gml` (the shared cast, run for every spell):
- `:4-8` sets `spell_cast_this_frame`, `spell_selected`, `spells_active |= 64`,
  appends 64 to `dl_spell_history`, clears `spell_ready`.
- `:9-16` flash timers; `:11` `if (_SPELL_CAST & 480)` → `Flash_Bgr_timer`
  (background flash) — **64 & 480 = 64**, so ENIGMA flashes the background.
- `:70` plays `_Cast_Spell`. `:71-74` the extra combo (`_Boomerang` +
  `_StrikeEnemy`) is **THUNDER-only** (`& 128`) — ENIGMA gets no extra sound.

Port `main._cast_spell()` already reproduces all of this generically:
`spell_ready & 480` → `_bgr_flash = 32`, `record_spell_cast()`,
`player.spell_flash_timer = 32`, `_Cast_Spell`. **Nothing to add for cast
presentation.** MP cost + the effect dispatch are the only new pieces.

### 1.2 The effect — `update_spell_effects.gml:61-146` (bit 64 branch)

| step | GM | port |
|---|---|---|
| clear the active bit | `:63 spells_active &= -65` | port applies at cast time (THUNDER precedent), single-shot |
| Magical Key House lock | `:65-68` if `rm_name == dm_rm["_MagicalKeyHouse_SceneName"]` and `!cutscene_house_built` → `pc_lock = 16777215` | **DEFERRED — gap** (see §6): the `cutscene_build_house_1` cutscene is unported; setting `pc_lock` with no cutscene to release it would softlock. Not wired. |
| iterate enemies | `:69-77` `dl_gob1` backwards; skip `-4` slots | port iterates `get_nodes_in_group("enemies")` (snapshot) |
| per-enemy gate | `:79 if (!state \|\| !react_spell) break;` (skip dead or non-reacting — GM `break` in `with(single-inst)` = "skip, continue loop") | `dstate == NORMAL and react_spell > 0` |
| on-camera gate | `:83-87 GO_update_cam_vars(); if (!ocsHV3(id)) break;` (`ocsHV3 = !(ocs&4) && ocs<224`) | reuse THUNDER's on-camera proxy `absf(pos.x - cam.x) <= 272` |
| kill original | `:88-89 timer = 0; state = 0;` | silent removal `queue_free()` — **no XP / no drop / no `_EnemyDeath`** (GM `state=0` bypasses the damage/kill reward path; using the port's `die_start()` would wrongly fire `_kill_count_drop()` and let ENIGMA farm drops). See §6 note on respawn-permission. |
| pick transform target | `:90-105` switch(react_spell): `default(=1)→obj 52 Bot_A ver1`; `2→obj 40 Ache01 ver1`; `3→obj 199 ReFaA ver1` | `enigma_target()` on GameObj |
| randomizer swap | `:106-131` gated on `_Randomize_Enemy_ENIGMA` | OUT OF SCOPE — not ported |
| spawn target | `:132-141` `GameObject_create(xl, yt, _obj, _ver, -1, _PI)`; **if Bot_A ver1 → `hp = 0`** | `_make_regular_enemy("Bot_A", 1, xl, yt)` → `cur_hp = 0` |

**Object ids** (`extracted/meta/objects_order.txt`): 40=`Ache01`, 52=`Bot_A`,
199=`ReFaA` (Restore Fairy).

### 1.3 `react_spell` (the "ReactEnigma" column)

- `data_go_prop2.gml:58-62,117-119` — the 13th arg `_REACT_SP` →
  `dm_go_prop[objver + "_ReactEnigma"]`.
- `GO_set_prop_values.gml:19-20` — `react_spell = dm_go_prop[..._ReactEnigma]`.

**Roster (from the port's already-extracted `combat.json` `react_enigma`
field): 76 object-versions carry `react_enigma == 1`; NONE carry 2 or 3.**
That is essentially the whole regular roster (Octorok, Moblin/Mobl, Bot,
Wosu, Daira, Iron Knuckle/IrKn, Tektite, Zora, Moa, Wheep, Stal, …). Bosses
carry 0 (immune), matching GM.

**Consequence:** the `2→Ache01` and `3→ReFaA` switch legs are **dead in
shipped GM** (no enemy can trigger them). Only `default→Bot_A ver1, hp=0` is
reachable. The port implements the full switch verbatim (`enigma_target()`)
but only the Bot_A leg is exercised; Ache01 (obj 40) is unported and ReFaA
(obj 199) exists as `restore_fairy.gd` — both documented as unreachable in §6.

### 1.4 "Bot_A hp=0" semantics (verified, not guessed)

GM has **no passive hp≤0 death**: `damage_gob.gml:10` is the only `hp<=0`
kill, and `GOB_update_2.gml` has no hp check. So a Bot spawned with `hp=0`
does **not** self-destruct — it lingers as a **1-hit-kill husk** (any damage
→ `hp<0` → dies) that still deals contact damage until struck. This is the
Zelda II "SPELL turns enemies into weak Bots" behaviour.

The port matches this exactly: regular enemies have no passive `cur_hp<=0`
death (only the damage handlers + `boss_death_tick` check it —
`game_obj.gd:102/260/288/445`). So `EnemyBot` with `cur_hp = 0` lingers as a
1-hit husk. **No divergence.**

---

## 2. MP cost — `init_data_spells_1a.gml:72-81` (bitNum(64) = row 6)

GM cost is level-scaled (column = `level_mag` 0..8); `_MAX = 240` = "not
castable at this level":

| mag level | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 |
|---|---|---|---|---|---|---|---|---|---|
| ENIGMA (64) | 240 | 224 | 192 | 160 | 96 | 64 | 48 | 32 | 24 |
| THUNDER (128) | 240 | 240 | 240 | 240 | 240 | 240 | 200 | 128 | 96 |

ENIGMA is the **most expensive spell early** (224 base — the highest base of
any spell) yet is **cheaper than THUNDER at every shared level** (floor 24 vs
96 = 1:4).

**Port value = 16.** The port uses a flat per-bit `SPELL_COSTS` (the Phase-H
"units question", documented at `main.gd:132-137`). The port's own most-recent
derivation rule (the SUMMON comment, `main.gd:134-137`) maps GM's **level-9
floor** onto the port scale where THUNDER's floor 96 = 64 (ratio 2/3).
Applying it: ENIGMA floor 24 × 2/3 = **16** — and 16 is an existing bucket
(HEAL/FAIRY). Respects "ENIGMA cheaper than THUNDER (64)". Display is
`cost >> 1` = **8** in the SPELL tab (`pause_menu._draw_spell_tab`).
(MP_MAX 64, cap 128 → very castable.)

---

## 3. Teach site — New Kasuto wizard (already data-wired)

- `g_Create.gml:1883` `dm_Spell["_Town_Name_ENIGMA"] = "_New_Kasuto"`.
- Menu/acquisition order (`g_Create.gml:1850-1867`): PROTECT, JUMP, HEAL,
  FAIRY, FIRE, REFLECT, **ENIGMA**, THUNDER, SUMMON → 64 sits between
  REFLECT(32) and THUNDER(128).
- Teach mechanism (`NPC_init2.gml:224` → `update_Dialogue_1a.gml:63-88`
  NPC_7): the wizard's spawn carries `_Spell_Bit`; talking sets
  `f.spells |= bit` (page A) when not yet known; `mod_AcquireSpellRequirement`
  is authored ON so the magic-capacity gate (page C) is unreachable.

**Port status: already wired, no code change.** `npc.gd:1071-1095` teaches
`spell_id` data-driven; the extracted port spawn data already places the New
Kasuto wizard at room `_TownA_69` (obj NPC_7) with **`spell_id = 64`**
(`spawns.json`; `main.gd:3119` loads it). `npc.gd:1208` SPELL_NAMES and
`:1223` SPELL_TOWN_NUM already include `64:"ENIGMA"` / `64:7`. The teach only
mattered nothing before because 64 was unselectable/uncastable; once §4 lands
it works end-to-end.

---

## 4. Menu / selection — already generic (no menu code change)

`pause_menu._tick_spell_input` (`:198-210`) rotates `spell_selected` over all
`SPELL_COUNT = 9` bits via `_bit_num`/`1<<idx` (ENIGMA = index 6, bit 64),
skipping unlearned; `_draw_spell_tab` (`:294-315`) draws any learned bit and
reads its cost from `main.SPELL_COSTS` via `_cast_cost`. So once
`SPELL_COSTS[64]` exists and 64 is in `SPELL_ORDER`, ENIGMA shows in the SPELL
tab and is selectable/queued automatically. Stale comment at
`pause_menu.gd:44-45` ("SPELL_ORDER caps at 32 … tail three never render")
gets corrected.

---

## 5. Consumers — who reads an ENIGMA cast

1. **`spell_history` / tablet clues** (`player.gd:261,268`): `record_spell_cast`
   appends 64; NPC_C spell-sequence tablets already name it (`npc.gd:1209`
   `64:"ENIGMA"`). A tablet whose sequence contains 64 becomes completable the
   moment casts record. **Free** — already wired.
2. **Ganon3 SlimeSpawn / Bot-eject hook** (`boss_ganon3.gd:1762-1807`, GM
   `Ganon3_SlimeSpawn_update`): edge-detects `spell_history` tail == 64
   (`SPL_ENIGMA`), arms `6 + rand(4)` tokens / timer $40, ejects one `Bot_A`
   ver 4 per 16f beat (exactly 4 per cast). **Already coded & LIVE** — fires
   the moment a real 64 cast lands in `spell_history`. Verify only; header
   notes at `:64/:1164/:1762-1768` still say "ENIGMA unported" → report-only
   patch (§7, boss file not editable this run).

---

## 6. Gaps / dead code (documented, evidence-backed)

- **Magical Key House lock** (`update_spell_effects.gml:65-68`): the
  ENIGMA-in-the-house `pc_lock` arms `cutscene_build_house_1` (the house
  reveal). The port has only the audio theme (`snd_MagicalKeyHouse`), NOT the
  cutscene (`cutscene_build_house_1.gml` / `Cutscene_MagicalKeyHouse_update.gml`
  unported). Wiring `pc_lock` with no cutscene to lift it would softlock, so it
  is **not** wired; a code comment cites the GM lines. DEFERRED entry supplied.
- **`react_spell` 2→Ache01 / 3→ReFaA legs**: unreachable in shipped GM (0
  enemies carry 2 or 3, verified against `combat.json`). Implemented in
  `enigma_target()` verbatim for code-faithfulness; Ache01 (obj 40) is
  unported (would fall to the generic marker if ever reached), ReFaA (obj 199)
  = `restore_fairy.gd`. No live path.
- **Transform respawn-permission**: GM `state = 0` marks the enemy dead for
  the connected-area visit; the port's silent `queue_free` skips
  `record_kill`, so a transformed enemy respawns on room re-entry. Minor
  deviation, chosen to avoid the drop/XP-farm exploit that `die_start()` would
  introduce. Noted, not blocking.
- **Randomizer legs** (`update_spell_effects.gml:106-131`,
  `_Randomize_Enemy_ENIGMA`): OUT OF SCOPE, not ported.

---

## 7. Change set (files)

**Owned (editing):**
- `game_obj.gd`: `+var react_spell`; load `react_enigma` in `set_combat`;
  `+enigma_target()`.
- `main.gd`: `SPELL_COSTS[64]=16`; `SPELL_ORDER` insert 64; `_cast_spell` case
  64 → `_enigma_transform()`; `+_enigma_transform()`; `_SPELL_NAMES[64]`;
  `_cycle_spell` mask 63→255; comment fix at :177.
- `pause_menu.gd`: correct stale comment :44-45.
- `probe_player.gd`: `enigma_target()` + `react_spell` load + `record_spell_cast(64)` pins.
- `probe_ui.gd`: `SPELL_COSTS[64]` / `_cast_cost(64)=16` / cast-deducts-16 / menu-shows-ENIGMA pins.

**Report-only patches (not editable this run):** `boss_ganon3.gd` header
notes (:64/:1164/:1767-1768); `save_game.gd` bit-registry doc; `DEFERRED.md`
ENIGMA closure; `HANDOFF.md` next-menu.

---

## 8. STATUS

- [x] game_obj.gd react_spell field + set_combat load + enigma_target() (SHIPPED)
- [x] main.gd SPELL_COSTS[64]=16 / SPELL_ORDER / _cast_spell case 64 /
  _enigma_transform() / _SPELL_NAMES[64] / _cycle_spell mask (SHIPPED)
- [x] pause_menu.gd stale comment corrected (SHIPPED)
- [x] probe_player: 7 ENIGMA pins green (enigma_target 0/1/2/3, react_enigma
  data present, husk-lingers-at-0, record_spell_cast(64) seam)
- [x] probe_ui: 5 ENIGMA pins green (roster index 6, _bit_num 7,
  selected_gm_name, SPELL_COSTS[64]=16, SPELL_ORDER.has(64))
- [x] SUITE 7/7 green, zero SCRIPT ERRORs
- [x] SOAKS: EastA_053 10/10 transformed, WestA_053 8/8, PalcG_046 5/9
  (on-camera gate proven), TownA_096 New-Kasuto town loads clean; every cast
  deducts MP 64->48 (-16) and lands 64 on spell_history tail
- [x] Ganon3 hook: SEAM pinned (spell_history tail==64); full Bot-ejection in
  _PalcH_22 -> eyeball list (not headless-reachable outside the boss fight)
- report-only: boss_ganon3.gd header note (§7), DEFERRED §Combat closure

---

## 9. Magical Key House reveal cutscene (session 30, 2026-07-12) — the §6 gap CLOSED

GM sources (all read, cited):
- **Arm** (`update_spell_effects.gml:61-68`): on an ENIGMA cast while
  `g.rm_name == dm_rm["_MagicalKeyHouse_SceneName"]` and
  `!g.cutscene_house_built` -> `pc_lock = 16777215`.
- **Room wiring** (`rm_data_init_Town_A.gml:589-595`): the New Kasuto street
  room `_TownA_14` / tile **TownA_027**; `data_spawn_cutscene(283, 1,
  21<<3, (row0+27)<<3, PI_BGR4, 176)` = the Cutscene_MagicalKeyHouse driver
  at **CLM 21 / ROW row0+27 / palette BGR4 / depth 176**; the EXM0 door exit
  `_TownA_1400` (authored open:0, goto _TownA_6A20) is registered as
  `_MagicalKeyHouse_ExitName`.
- **Driver** (`Cutscene_MagicalKeyHouse_update.gml`): runs while
  `spell_last_used() == 64` or the cutscene is live (so re-entering the room
  with ENIGMA still the last-cast spell AUTO-REBUILDS — GM-true QoL);
  first live frame plays theme `_MagicalKeyHouse` (registered NIKO-SET ONLY,
  Audio_Create:443-450 -> silent on other sets); on finish sets the door
  `Exit.open = 1`; re-asserts pc_lock every frame while building.
- **Builder** (`cutscene_build_house_1.gml`): DIR=-1 (rises), SPEED=
  bit1st(4)=2 -> a build step every 4 frames (`ctr & 3`); step k stamps data
  rows 0..k-1 at screen rows ROW-k..ROW-1 (the house climbs one row per
  step, each step re-stamps the grown partial); `_BridgeCrumble` per step;
  at k == MKH_ROWS(16): `cutscene_house_built=1`, lock released. First call
  seeds `ctr = (counter1 & 3) + 1`; completion at ctr 68 (~1.1 s).
  tile_change_1a with 5 args = ART ONLY (no solid writes).
- **House art** (`g_Create.gml:1914-1923`): 10x16 tile grid from tileset id
  7 = ts_Man_made_1a_WRB (BE/BF wall pair, DC/DD door) and id 35 =
  ts_SolidColors01_8x8 (F3 fill); the dl_tileset find_index/find_value
  round-trip is identity. Decode (row-major, 0 = empty):
  row0 `[0,0,BE,BF,BE,BF,BE,BF,0,0]`, row1 `[0,BE,BF,BE,DC,DD,BF,BE,BF,0]`,
  rows2-15 `[BE,BF,BE,BF,F3,F3,BE,BF,BE,BF]`.
- **Persistence: NONE** — `cutscene_house_built` resets on every room start
  (`g_Room_Start.gml:235,976`); exits rebuild closed. Per-visit reveal.

Port (main.gd, leader-coded):
- consts MKH_* + the 3 row shapes; state `_mkh_active/_mkh_ctr/_mkh_built`
  reset with `closed_exits` at populate; new `opened_exits` runtime dict
  (cleared per populate) consulted at the `_check_exits` open:0 gate — the
  authored data stays pristine (unlike the SaveGame-backed latch mutation).
- `_cast_spell` case 64 arms `player.pc_lock` in-room (:65-68); the driver
  `_mkh_tick()` (from `_tick_side_scroll`) starts off `spell_history` tail
  == 64, replicating the auto-rebuild.
- Stamps on a dedicated `L_MKH` TileMapLayer (TileDB.scene_set, z 40 runtime
  band, material = scene meta `bgr4_material` — the spawn's PI_BGR4), art
  only, zeros erase. ROW = world.h - 5 (= row0+27), CLM 21.
- Sounds through GameAudio: `_MagicalKeyHouse` resolves only on the Niko set
  (Phase D set-overlay makes the GM gating automatic), `_BridgeCrumble` per
  step.

STATUS: [x] SHIPPED (2026-07-12): 5 mkh_ pins in probe_ui; suite 7/7 zero SCRIPT ERRORs; headless END-TO-END soak TownA_027 --play --castspell=64 -> `MKH: house built (ctr 68), door _TownA_1400 open` (the exact GM completion counter 17<<2); TownA_007 soak clean; build 7:16 PM.

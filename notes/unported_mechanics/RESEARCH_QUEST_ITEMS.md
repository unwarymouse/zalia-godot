# RESEARCH — The five wise-house quest-item ACQUISITION flows

Research-only ground truth for **how the player GETS** the water-of-life flower
(Mido), the trophy (Ruto), the lost mirror (Saria), the kidnapped child
(Darunia), and Bagu's note. The wise-house *gates* are already ported
(`npc.gd:505-519 _quest_complete()`); this doc is about the pickups upstream of
those gates and the consumers downstream. **No code, data, or existing doc was
modified.**

GML citations are `ZALiA-src/scripts/<file>.gml:line` (preferred) cross-checked
against `extracted/code/gml_Script_<file>.gml` (identical build). Obj ids resolve
via `GameObjectData_Create.gml` / `g_Create.gml`; the two source copies of every
item script are byte-identical.

Reading conventions (project law): data-spawn `(x,y)` = **TOP-LEFT**; item bits
are `f.items` flags; `row0 = rows0-32` is the bottom-page row base (0 for a
single-page 256px room), so `y = (row0+N)<<3`.

---

## TL;DR (read first)

**All five quest items are ordinary world-item pickups — none is NPC-granted,
event-spawned, or gated behind a boss/cave puzzle.** Each is an `Itm C-class`
object (`ItmC0`–`ItmC4`), `IS_HOLD_ITEM`, collected by **body touch** (the
overhead-hold ceremony), which runs `Item_update_1()` → `f.items |= ITEM_BIT`.
The port already models this exactly: `items.json` registers all six ItmC with
the correct bits, `spawns.json` places all five at the GM-exact coordinates,
`item_pickup.gd` runs the touch→hold→bit→jingle→flash→consume flow, and the
spawn dispatcher (`main.gd:2441`) instantiates them and skips consumed rows
(`main.gd:2197`). **The pickups themselves are WORKS for all five.**

The only real gaps are **downstream of the pickup**:
1. **Bagu's note → Saria bridge crossing is ABSENT** (the whole
   `Cutscene_SariaBridge` / `BuildBridge` system is unported; the port's
   `_Saria_Bridge` case in `_quest_complete` is unreachable dead code because the
   Riverman is NPC_9, not a door).
2. **Quest-giver acknowledgment dialogue** ("YOU SAVED THE TROPHY!", "THE WATER
   OF LIFE!") is unported — but that is the subject of the sibling doc
   **`RESEARCH_QUEST_DIALOGUE.md`** (slices 1–2 there); not re-derived here.
3. The **"Returned TROPHY in Ruto"** display (`ItmC0` ver 2, `sub_state_NONI`) is
   **vestigial in this build** — no `data_spawn` places it and nothing sets
   `sub_state_NONI`. There is no give-back step; holding the bit is the whole
   quest.

### Size estimates (port effort remaining)

| Item | Verdict | Size | What's left |
|---|---|---|---|
| Flower / Water-of-Life (Mido, `ItmC3`) | **WORKS** | **S** | verify reachability of Moruge Swamp scene in-game |
| Trophy (Ruto, `ItmC0`) | **WORKS** | **S** | verify Tantari-Desert scene; ItmC0 v2 return-display is vestigial, skip |
| Mirror (Saria, `ItmC2`) | **WORKS** | **S** | verify Saria-Cemetery scene; note Saria-town access depends on gap #1 |
| Child (Darunia, `ItmC4`) | **WORKS** | **S** | verify dark Maze-Island cave scene |
| Bagu's note (`ItmC1`) | **PARTIAL** | **M** | pickup WORKS + sets bit; **river crossing (BuildBridge cutscene) ABSENT** |

The pickup layer is done; every "S" is verification, not code. The one "M" is
the note's river-crossing consumer.

---

## 0. The item model (shared by all five)

### 0.1 Object identity, type, bit, hold-flag — verbatim

`g_Create.gml` builds the `dm_ITEM` registry. The five wise-house items
(`g_Create.gml:1657-1732`):

```
_obj=183 ItmC0  _bit=262144   _Item_Type="_TROPHY"  _Hold_Item=1  _spr=SPR_ITEM_TROPHY(473)
_obj=184 ItmC1  _bit=65536    _Item_Type="_NOTE"    _Hold_Item=1  _spr=446 (spr_Item_Map!)
_obj=185 ItmC2  _bit=131072   _Item_Type="_MIRROR"  _Hold_Item=1  _spr=462
_obj=186 ItmC3  _bit=524288   _Item_Type="_FLOWER"  _Hold_Item=1  _spr=SPR_ITEM_MEDICINE(505)
_obj=187 ItmC4  _bit=1048576  _Item_Type="_CHILD"   _Hold_Item=1  _spr=472
```
(`ItmC5`=188 `_BOTTLE` bit 2097152 is the **quest-2** blood bottle — out of scope.)

`SPR_ITEM_MEDICINE` default = **505** (`g_Create.gml:1303-1312`: `476` only if
`mod_MedicinePlantItem`, which is off in the OG build). Bagu's note deliberately
reuses the **map sprite 446** (`spr_Item_Map`) — it is not a bug.

The bits match `quest_is_complete.gml` verbatim: `ITM_TRPH`=262144, `ITM_NOTE`=
65536, `ITM_MIRR`=131072, `ITM_MEDI`=524288, `ITM_CHLD`=1048576
(`quest_is_complete.gml:19,28,37,58,93`), and the port's `npc.gd:509-518`
mirrors them exactly.

Object→NPC-id mapping (for the gates/consumers below), from
`GameObjectData_Create.gml:674` (`NPC_0`=136) counting up: **NPC_5=141**
(wise-house door), **NPC_7=143** (wizard), **NPC_8=144**, **NPC_9=145**
(Riverman / townsperson).

### 0.2 The pickup mechanism — body-touch hold ceremony

`Item_init.gml:70-71` → `init_vars_go_A` + `init_vars_Item`;
`GameObject_create.gml:65-71` reads the registry into the instance:
```
ITEM_BIT     = dm_ITEM[_OBJ_NAME + "_Bit"]
ITEM_TYPE    = dm_ITEM[object_name + "_Item_Type"]
IS_HOLD_ITEM = dm_ITEM[_OBJ_NAME + "_Hold_Item"]   // = 1 for all five
```
`Item_update.gml:30-53` (the `sub_state_IDLE` hold branch):
```
if (IS_HOLD_ITEM && cs&CS_BD1 && !pc.ogr && !pc.HoldItem_timer) {
    Item_update_1();                       // sets f.items |= ITEM_BIT
    pc.HoldItem_timer = pc.HoldItem_DURATION;  // $70 = 112f overhead freeze
    pc.HoldItem_inst = id; ... sub_state = sub_state_HELD; exit;
}
```
`CS_BD1` = body/contact sensor: the item is grabbed by **standing on/touching
it while grounded** (`!pc.ogr`), NOT by the sword. (Sword pickup — the
`cs&CS_SW1` branch at `Item_update.gml:60-74` — applies only to non-hold items:
keys/jars/pbags.)

`Item_update_1.gml` per-type (identical body for all five, e.g. `:186-198`):
```
case STR_TROPHY / STR_NOTE / STR_MIRROR / STR_FLOWER / STR_CHILD:
    f.items |= ITEM_BIT;                                   // the quest bit
    _can_flash = true;
    aud_play_sound(get_audio_theme_track(dk_GetItem+"01"));// _GetItem01 jingle
```
Tail (`Item_update_1.gml:319-325`): `_can_flash` → `Flash_Pal_timer`,
`Flash_Bgr_timer`, `SpellFlash_PC_timer` all = `SpellFlash_DURATION1` ($20=32f)
— Link and the background flash.

### 0.3 Anti-respawn: acquired items don't reappear

`go_spawn_priorities.gml:45`: `if (!item_acquired(_item_id))` — GM skips
spawning an item whose bit/record is already set. For a main item,
`item_acquired.gml:21-24` returns true when `f.items & _ITEM_BIT`. So once you
hold the trophy bit, the trophy never re-spawns.

**Port equivalent:** `item_pickup.gd:132 SaveGame.mark_consumed(scene_key,
spawn_i)` on collect + `main.gd:2197 if Svc.save.is_consumed(...): continue` at
spawn. Functionally identical for these single-instance items (the port keys on
the spawn slot rather than the `f.items` bit, which is fine since each item is
placed exactly once).

### 0.4 Port pickup verdict (applies to all five)

`item_pickup.gd:87-134` implements 0.2–0.3 faithfully: hold items collect on
`Rect2` touch (`:86`), set `Player.items |= int(e.bit)` (`:110-114`),
`begin_hold_item` + `_GetItem01` + `spell_flash_timer=32` + `screen_flash`
(`:120-128`), `mark_consumed` (`:132`). `items.json` bit/type/hold/sprite for all
six ItmC match §0.1 exactly, and all five sprite PNGs are present
(`spr_Item_Trophy_0.png`, `spr_Item_Map_0.png`, `spr_Item_Mirror_0.png`,
`spr_Bottle_7a_0.png`, `spr_Item_Child_0.png`). **Pickup = WORKS.**

---

## 1. Water-of-Life Flower / MEDICINE — Mido — `ItmC3` (obj 186, bit 524288)

**GML ground truth.** Physical world pickup, `_FLOWER` type. Spawned in West
Hyrule room 90 ("Moruge Swamp"):
```
rm_data_init_West_A.gml:1693-1699
  rm_num = 90;  set_rm_data(area+hex_str(90), MUS_THEWILD, "_Color"..C_RED1,
                            "_Tile"+area_WA+"028", "_ow_axis00",
                            "_Map_Area_Name"+_MapAreaName_MORUGE_SWAMP);
  _dk_spawn_item0 = data_spawn(rm+"_PRIO", 186, 1, 429, (row0+18)<<3);
```
Unconditional `_PRIO` spawn (quest 1). `data_path_conditions(exit_l0,
_dk_spawn_item0)` at `:1700` is a **randomizer logic-graph edge**, not a
gameplay gate. Acquisition: touch → `f.items |= 524288` → `_GetItem01` + flash
(§0.2).

**Spawn/data reality.** Port `spawns.json → tiles/WestA_028/spawns[0]`:
`{obj:ItmC3, ver:1, x:429, y:400}`. `y=400` ⇒ `row0+18=50 ⇒ row0=32` (a 2-page-
tall room, 512px); the extractor's `apply_room_dims` handles the multi-page
offset. Matches GM exactly.

**Downstream consumer (the gate).** Mido's spell house = NPC_5 spawned with
`_Quest_ID_Mido_Spell` (`rm_data_init_Town_A.gml:270`, sprite "Barb", dialogue
`DK0503`). The door opens when `quest_is_complete(Mido_Spell)` →
`f.items & ITM_MEDI` (`quest_is_complete.gml:35-39`). Port: `npc.gd:513-514`
`"_Mido_Spell": (Player.items & 524288) != 0`. **Gate = PORTED.**

**Port verdict: WORKS.** Pickup registered + placed + collectible; gate wired.
The medicine bottle draws with the animated liquid overlay (`item_pickup.gd:142`
`_FLOWER → spr_Bottle_7a_Liquid_*`, from `Item_draw.gml:5-42`). Only open action
is an in-game reachability check of the Moruge-Swamp scene.

---

## 2. Trophy — Ruto — `ItmC0` (obj 183, bit 262144)

**GML ground truth.** `_TROPHY` type, West Hyrule room 54 ("Tantari Desert",
`_Dark00` room):
```
rm_data_init_West_A.gml:1088-1098
  rm_num = 54;  set_rm_data(area+hex_str(54), MUS_THEWILD, "_Dark00",
                            "_Tile"+area_WA+"238", ...
                            "_Map_Area_Name"+_MapAreaName_TANTARI_DESERT);
  data_spawn(rm+"_PRIO", 219, 1, x3, y4, "_Lit");   // a lit torch
  data_spawn(rm+"_PRXM", 67,  2, 288, y3);          // one guarding enemy
  _dk_spawn_item0 = data_spawn(rm+"_PRIO", 183, 1, 157, (row3+2)<<3);
```
`row3=row0+22`, so `y=(row0+24)<<3` = 192 in a single-page room. Dark cave-like
scene with one enemy (obj 67 v2); no hard gate. Acquisition: touch →
`f.items |= 262144`.

**Spawn/data reality.** Port `spawns.json → rooms/_WestA_36/spawns[2]`:
`{obj:ItmC0, ver:1, x:157, y:192}`. (Keyed under `rooms/_WestA_36` — room 0x36=54
— rather than the tile section because rm54 reuses shared tile `WestA_238`; a
port keying detail, coordinates match GM.)

**Downstream — the trophy RETURN is vestigial.** `Item_init.gml:42-43` /
`Item_init_2.gml:15-16` document `ItmC0 v2 = "Returned TROPHY in Ruto"` and
`Item_update.gml:131` has a `sub_state_NONI` ("Non-Interactive") case commented
`// isVer(id,ItmC0,2) // Returned TROPHY in Ruto`. **But in this build there is
NO `data_spawn(...,183,2,...)` anywhere and nothing assigns `sub_state =
sub_state_NONI`** (grep: `ItmC0` literal appears only in `GameObjectData_Create`
+ `g_Create` sprite-copy; `sub_state_NONI` only as enum + dead case). So there
is **no give-back step and no returned-trophy display** — holding `ITM_TRPH` is
the entire quest. The `ItmC0 02` sprite copy at `g_Create.gml:1664` is leftover
plumbing.

**Gate.** Ruto's NPC_5 spawned with `_Quest_ID_Ruto_Spell`
(`rm_data_init_Town_A.gml:125`, sprite "Jill", dialogue `DK0501`);
`quest_is_complete.gml:17-21` → `f.items & ITM_TRPH`. Port `npc.gd:509-510`
`"_Ruto_Spell": (Player.items & 262144) != 0`. **Gate = PORTED.**

**Port verdict: WORKS.** Do NOT port the `NONI` return-display — it does not
exist in the shipping game.

---

## 3. Lost Mirror — Saria — `ItmC2` (obj 185, bit 131072)

**GML ground truth.** `_MIRROR` type, West Hyrule room 55 ("Saria Cemetery"):
```
rm_data_init_West_A.gml:1101-1118
  rm_num = 55;  set_rm_data(area+hex_str(55), MUS_THEWILD, "_Color"..,
                            "_Tile"+area_WA+"010", ...
                            "_Map_Area_Name"+_MapAreaName_SARIA_CEMETERY);
  data_spawn(rm+"_PRIO", 136, 1, 568, (row0+16)<<3, "_Dialogue"+DK000E, "_Rando_Hint");
  data_spawn(rm+"_PRXM", 52, ...) x4    // graveyard mobs
  data_spawn(rm+"_PRXM", 67, 2, ...) x2
  _dk_spawn_item0 = data_spawn(rm+"_PRIO", 185, 1, 536, (row0+18)<<3);
```
`y=(row0+18)<<3` = 144 (single page). Guarded by regular enemies (52, 67); an
NPC (136 = NPC_0, a sign/hint with `DK000E`) is present but grants nothing.
Acquisition: touch → `f.items |= 131072`.

**Spawn/data reality.** Port `spawns.json → tiles/WestA_010/spawns[7]`:
`{obj:ItmC2, ver:1, x:536, y:144}`. Matches GM exactly.

**Gate.** Saria's NPC_5 with `_Quest_ID_Saria_Spell`
(`rm_data_init_Town_A.gml:209`, "Zoey", `DK0502`); `quest_is_complete.gml:26-30`
→ `f.items & ITM_MIRR`. Port `npc.gd:511-512` → `& 131072`. **Gate = PORTED.**

**Cross-dependency (important).** Saria Town — where both the Saria spell house
AND the mirror-cemetery region sit — is on the far side of the river gated by
Bagu's note in the OG (see §5). If the port's overworld does not model the
river-man block, Saria is freely reachable and the mirror pickup is fine; if it
does, reaching the mirror requires §5 first. **Verify overworld connectivity.**

**Port verdict: WORKS** (pickup + gate). Reachability contingent on §5.

---

## 4. Kidnapped Child — Darunia — `ItmC4` (obj 187, bit 1048576)

**GML ground truth.** `_CHILD` type, Maze Island room 4 (a `_Dark00` cave):
```
rm_data_init_MazIs_A.gml:67-74
  rm_num = 4;  set_rm_data(area+hex_str(4), MUS_THEWILD, "_Dark00",
                           "_Tile"+area_MI+"003", ...
                           "_Map_Area_Name"+_MapAreaName_MAZE_ISLAND, ...);
  data_spawn(rm+"_PRIO", 219, 1, 64,  (row0+11)<<3);  // torches (dark room)
  data_spawn(rm+"_PRIO", 219, 1, 448, (row0+23)<<3);
  data_spawn(rm+"_PRXM", 64,  2, 640, (row0+22)<<3);  // one guarding enemy
  _dk_spawn_item0 = data_spawn(rm+"_PRIO", 187, 1, 949, (row0+22)<<3);
```
`y=(row0+22)<<3` = 176; `x=949` places it far right in a multi-page-**wide**
room. Dark room — needs the CANDLE lit to see, but the pickup itself is
touch-based and works in the dark. Acquisition: touch → `f.items |= 1048576`.

**Spawn/data reality.** Port `spawns.json → tiles/MazIs_003/spawns[3]`:
`{obj:ItmC4, ver:1, x:949, y:176}`. Matches GM exactly.

**Gate.** Darunia's NPC_5 with `_Quest_ID_Darunia_Spell`
(`rm_data_init_Town_A.gml:442`, "Barb", `DK0505`); `quest_is_complete.gml:55-59`
→ `f.items & ITM_CHLD`. Port `npc.gd:515-516` → `& 1048576`. **Gate = PORTED.**

**Port verdict: WORKS.** Verify the dark-cave scene (dark-room lighting is
already Phase-1 shipped per project memory) and that `x=949` lands correctly in
the wide room (extractor `apply_room_dims` covers the page offset).

---

## 5. Bagu's Note — Saria bridge / Riverman — `ItmC1` (obj 184, bit 65536)

**GML ground truth (pickup).** `_NOTE` type, sprite 446 (the map/scroll art).
Spawned **inside a house** in Town_A (room 95, a `_Town_House`, `MUS_HOUSE1`):
```
rm_data_init_Town_A.gml:1122-1132
  rm_num = 95;  set_rm_data(area+hex_str(95), MUS_HOUSE1, "_Tile"+area_TA+"074", "_ow_axis0");
  ds_map_set(g.dm_rm, rm+"_Town_House", 1);
  data_spawn(rm+"_PRIO", 145, 1, 6<<3, y3, "_PI"..PIb, "_Dialogue"+DK0900, "_Sprite_Jack"); // NPC_9 v1 "Jack" (Bagu)
  ...
  _dk_spawn_item0 = data_spawn(rm+"_PRIO", 184, 1, (6+4)<<3, (row3+2)<<3);  // the note, x=80
```
So the note is a floor pickup in Bagu's house (`NPC_9` v1 "Jack" stands there,
dialogue `DK0900`). Acquisition: touch → `f.items |= 65536`. **The note is NOT
granted by Jack — it is a physical pickup** (Jack is a plain townsperson).

**Spawn/data reality.** Port `spawns.json → tiles/TownA_074/spawns[1]`:
`{obj:ItmC1, ver:1, x:80, y:200}` (`x=(6+4)<<3=80`, `y=(row0+25)<<3=200`).
Matches GM exactly. Sprite = `spr_Item_Map` (446), present.

**Downstream consumer — the RIVER CROSSING (this is the gap).** Two Riverman
NPCs (`NPC_9` **ver 2**, `_Quest_ID_Saria_Bridge`) guard the bridge in Town_A:
```
rm_data_init_Town_A.gml:854,866
  data_spawn(rm+"_PRIO", 145, 2, x3, y3, ..., "_Dialogue"+DK0901, "_Sprite_Cole", "_Quest_ID_Saria_Bridge");
  data_spawn(rm+"_PRIO", 145, 2, x3, y3, ..., "_Dialogue"+DK0901, "_Sprite_Finn", "_Quest_ID_Saria_Bridge");
```
Talking to a Riverman with the note runs the NPC_9 dialogue branch:
```
update_Dialogue_1a.gml:115-125  (case NPC_9, ver 2)
  if (f.items & 65536) {                                     // has NOTE
      var _SCENE = dm_rm["_Saria_Bridge_Scene"] (def "_TownA_06");
      f.dm_quests[BuildBridge_QUAL_DK + _SCENE] = 1;         // arm the bridge
      dialogue_ver = "B";                                    // page 09_01_B
  }
```
`BuildBridge_QUAL_DK = "_Bridge_Qualified"` (`f_init.gml:134`). The armed flag is
consumed by a dedicated cutscene that lays bridge tiles so Link can cross:
```
cutscene_build_bridge_1.gml:1-84   (fires when g.mod_BuildBridge_COND==2 &&
  dm_quests[_Bridge_Qualified+scene]): steps CLM_L→CLM_R laying tile_change_1a
  rows, plays "_BridgeCrumble", clears g.pc_lock when done.
Cutscene_SariaBridge_init.gml:36  BUILD_QUAL_DK = f.BuildBridge_QUAL_DK + g.rm_name;
```
The note's real purpose (as in Zelda II) is **ACCESS**: crossing this bridge is
what opens the route to Saria town — i.e. to the Saria spell house (§3) and the
mirror region.

**Port state.**
- **Pickup: WORKS** — same touch→bit→ceremony as the others; `ItmC1` registered
  (bit 65536) and placed at (80,200).
- **`_Saria_Bridge` gate case: DEAD CODE** — `npc.gd:517-518` returns
  `Player.items & 65536`, but `_quest_complete()` is only called from
  `_tick_door` for `is_interior` (NPC_5) doors (`npc.gd:393`). The Riverman is
  **NPC_9**, which the port treats as a stationary dialogue anchor
  (`npc.gd:168`, `:325`) — never a door — so the `_Saria_Bridge` branch is
  unreachable.
- **Bridge cutscene: ABSENT** — grep of `godot/scripts` finds no `BuildBridge`,
  no `_Bridge_Qualified`, no Saria-bridge cutscene (the only `bridge` hits are
  `kakusu.gd`'s unrelated crumble-bridge cells). No `dm_quests`-style persistent
  quest map exists yet (`save_game.gd` has pushables/crystals, not a generic
  string→bool quest map).
- **Riverman acknowledgment page (`09_01_B`) also unported** — see sibling
  `RESEARCH_QUEST_DIALOGUE.md` slice 2 (data is present; selector missing).

**Port verdict: PARTIAL.** Note pickup works and sets the bit; the entire
river-crossing consumer (Riverman note-branch → `_Bridge_Qualified` flag →
`Cutscene_SariaBridge` tile build) is unimplemented.

---

## 6. Port integration sketch

**Pickups (all five): nothing to do.** Already WORKS end-to-end. If a probe
fails, it will be a *scene reachability* issue, not a pickup issue.

**Bagu's note river crossing (the one real feature, size M):**
1. **Riverman note branch.** In `npc.gd`, for `NPC_9` ver 2 with quest_id
   `_Saria_Bridge`: when `Player.items & 65536`, (a) select dialogue page "B"
   (folds into `RESEARCH_QUEST_DIALOGUE.md` slice 2), and (b) write a persistent
   `SaveGame.quests["_Bridge_Qualified" + scene] = true`. This needs a new
   generic quest map on `SaveGame` (a `Dictionary<String,bool>`), which slices
   3–5 of the dialogue doc also want — build it once.
2. **Bridge cutscene.** Port `cutscene_build_bridge_1.gml` as a small scene
   driver: when the qualified flag is set for the current scene and Link enters
   the trigger x-band, step-lay the bridge tiles left→right (`tile_change_1a`
   equivalent on the port's tile layer), play `_BridgeCrumble`, lock/unlock
   `pc_lock`. Verify `g.mod_BuildBridge_COND` default first (see Open Questions)
   — if the default is not 2, the crossing may auto-complete without the
   x-band/cutscene and the port logic differs.
3. **Overworld connectivity.** Confirm whether the port's overworld actually
   blocks the Saria route pre-bridge. If it doesn't (bridge already walkable),
   then #1–#2 are cosmetic and Saria/§3 are already reachable — decide whether
   to model the block at all (may be OUT of scope like other quest-2 content).

**Do NOT build:** the `ItmC0` v2 "returned trophy" display (§2 — vestigial), and
`ItmC5` (quest-2 blood bottle — out of scope).

---

## 7. Proposed probe pins (GML-derived expectations)

Pickup pins (one per item; drive touch, tick, assert). Expected literals from
§0.1:

| Scene (tile) | Obj | Place player at | Assert after touch |
|---|---|---|---|
| `WestA_028` | ItmC3 | (429,400) | `Player.items & 524288 != 0`; item consumed; `HoldItem` ceremony armed |
| `WestA_238`/room `_WestA_36` | ItmC0 | (157,192) | `Player.items & 262144 != 0`; consumed |
| `WestA_010` | ItmC2 | (536,144) | `Player.items & 131072 != 0`; consumed |
| `MazIs_003` | ItmC4 | (949,176) | `Player.items & 1048576 != 0`; consumed |
| `TownA_074` | ItmC1 | (80,200) | `Player.items & 65536 != 0`; consumed |

Shared assertions per pickup (from §0.2): after the collect frame
`player.HoldItem_timer` (port `begin_hold_item`) is armed for 112f,
`spell_flash_timer == 32`, `_GetItem01` played, and `SaveGame.is_consumed(scene,
spawn_i)` is true (so a second room-load does not re-spawn it — §0.3).

Gate pins (already-portable, assert against `_quest_complete`): set
`Player.items = bit` and assert the matching NPC_5 door opens —
Ruto/262144, Saria/131072, Mido/524288, Darunia/1048576. These likely already
pass; they pin the §0.1↔`npc.gd:509-518` bit table against regression.

Bridge pin (once ported): with `Player.items & 65536`, talk to the Riverman
(NPC_9 v2), then assert `SaveGame.quests["_Bridge_Qualified"+scene] == true` and
that the bridge tiles become solid/walkable.

---

## 8. Open questions / files to name

- **`g.mod_BuildBridge_COND` default.** `init_mod_control_props.gml:52-54`
  assigns 0, then 1, then 2 on consecutive lines (decompiled artifact — the true
  runtime default is whichever the option system ends on). Needed to know
  whether the bridge builds via the x-band cutscene (`==2`) or immediately.
  **Read `init_mod_control_props.gml` in full + the OptionsMenu default that
  overrides it.**
- **`Cutscene_SariaBridge` full lifecycle.** This doc characterized
  `cutscene_build_bridge_1.gml` (the tile-laying core) and
  `Cutscene_SariaBridge_init.gml:36` (the qual key). Not yet read:
  `Cutscene_SariaBridge_update.gml` (if present) and how the cutscene object is
  spawned/entered — **name and read the remaining `*SariaBridge*` scripts**
  before porting §6.2.
- **Overworld river-man block.** Whether the port's overworld/scene graph gates
  the Saria route on the bridge at all — determines if §5 is required-path or
  cosmetic. **Verify in-game** (no source answer; it's a port-content question).
- **Scene reachability of the four West/Maze item rooms.** All placements verify
  against GM, but whether the port's overworld exit graph actually reaches
  Tantari Desert / Saria Cemetery / Moruge Swamp / Maze-Is dark cave needs an
  **in-game walk** — outside static analysis.
- **Riverman acknowledgment page** and all other quest-giver acknowledgments:
  owned by **`RESEARCH_QUEST_DIALOGUE.md`** (slices 1–2). Not re-derived here.

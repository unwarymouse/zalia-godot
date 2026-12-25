# RESEARCH — Quest EVENTS + runtime-opened exits

Research-only ground truth for the progression plumbing the port lacks: the three
force-opened exits, the Mido-church despawn chain, the Nabooru fountain quest, the
New-Kasuto container gate, and the `f.dm_quests` persistence model. **No code touched.**

Citations are `file:line` into `ZALiA-src/scripts/*.gml` (the preferred ground truth);
macro-resolved string literals are confirmed against `extracted/code/gml_Script_*.gml`.
Port side = `godot/scripts/main.gd`, `npc.gd`, `save_game.gd`, `player.gd`,
`item_pickup.gd`, `godot/data/spawns.json`.

## TL;DR — the one mechanism that ties it together

The three "runtime-opened exits" are **not** unlocked by a fee, a boss kill, or a
dialogue flag. They are **shortcut doors you unlock by emerging through them from the
far side.** Each starts `open = 0` (drawn as a shut door). You reach the destination
room by another route; when you walk back out through the special door you *arrive at*
it, so `exitName == f.reen`, and `Exit_construct` opens it **and latches it forever** by
writing `f.dm_quests[<key>_Open] = true`. The only writer of those three keys is
`Exit_construct` itself. Nabooru and New-Kasuto are a *different* family: they gate an
**NPC_5 wise-house door** through `quest_is_complete()` (fountain flag / magic-container
count), and the port already has the door-toggle hook for that family — it just returns
`false` for both quests today.

## Size estimates (port effort)

| # | Event | Size | One-liner |
|---|-------|------|-----------|
| 1 | Three force-opened exits (MidoChurch / FastTravel02 / FastTravel03) | **M** | needs an `f.reen`-equivalent latch in `_travel` + a persistent `SaveGame.quests` set that re-applies `open=1` on room build |
| 2 | MidoChurch church-door NPC despawn | **S** | one gate in `npc.gd` mirroring `NPC_init2:72-78` (despawn the church-door talker once `_MidoChurch_Open`) — rides on #1 |
| 3 | Nabooru fountain quest | **L** | the flag writer is the whole "defeat all Tyell → CreateWaterfall" scene (room `_EastA_59`); the *gate* (NPC_5 door) is trivial once the flag exists |
| 4 | New-Kasuto container count | **S–M** | compare is `cont_cnt_mp() >= CONT_MAX_MP-1`; the port's MP-container model diverges (16-unit/8-max vs GM 32-unit/9-max) so the constant must be re-derived |
| 5 | FastTravel02/03 "events" | **M** | same latch as #1 — they are discovered shortcuts, no fee/dialogue |
| 6 | `f.dm_quests` persistence model | **S** | add one `SaveGame.quests: {String: bool}` map + save/load wiring |

---

## 1. The three force-opened exits — `Exit_construct` (ZALiA-src `Exit_construct.gml:69-108`)

### 1.1 GML ground truth (verbatim structure)

```
open = val(g.dm_rm[?   exitName+STR_Open]);          // 69  base = data_exit _OPEN (0 for these)
open = val(f.dm_rando[?exitName+STR_Open], open);    // 70  rando override (OUT of scope)

_datakey = dk_MidoChurch;                            // 73
if(!open
&&  exitName==val(g.dm_rm[?_datakey+STR_Exit+STR_Name])   // this exit IS the MidoChurch exit
&& (exitName==f.reen || val(f.dm_quests[?_datakey+STR_Open])) )   // arriving through it, OR already latched
{   open = true;   f.dm_quests[?_datakey+STR_Open] = open;  }     // 78  OPEN + LATCH

_datakey = dk_FastTravel+"02";  ... same shape ...    // 81-86
_datakey = dk_FastTravel+"03";  ... same shape ...    // 89-94

if (val(g.dm_rm[?exitName+"_Draw"+STR_Open+STR_Exit]))  // 102
{   is_draw_open_exit = true;  }                         // draws the special openable-door graphic
```

Macro-resolved literals (`extracted/code/gml_Script_Exit_construct.gml:45-61`):
`_datakey` = `"_MidoChurch"`, `"_FastTravel02"`, `"_FastTravel03"`; the flag key is
`_datakey + "_Open"` → **`_MidoChurch_Open`**, **`_FastTravel02_Open`**,
**`_FastTravel03_Open`** in `f.dm_quests`.

### 1.2 The condition read, per exit

Each block fires when **both**:
- `exitName == g.dm_rm[<key>_Exit_Name]` — i.e. this Exit instance is the designated one
  (set in room data, §1.4), AND
- `exitName == f.reen` **OR** `f.dm_quests[<key>_Open]` is already truthy.

`f.reen` = **the exit you arrived at** in the current room. Proof:
`update_change_room_1a.gml:39` — `f.reen = exit_leave.goToExitName;` (leaving via exit E sets
`f.reen` to E's destination-exit name in the next room). So "emerge through the door" ⇒
`f.reen` == that door ⇒ it opens ⇒ the same line persists it in `f.dm_quests`.

### 1.3 Who SETS the flag (the writer trace)

**The only writer of these three keys is `Exit_construct` itself** (lines 78 / 86 / 94).
There is no dialogue branch, event object, or boss kill. I grepped every
`f.dm_quests[?…] =` assignment in `ZALiA-src/scripts` and every `dk_MidoChurch` /
`dk_FastTravel` reference:
- `init_save_data1.gml:15` sets `_MidoChurch_Open = 0` on new game (extracted
  `gml_Script_init_save_data1.gml:7`: `ds_map_set(dm_quests,"_MidoChurch_Open",0)`).
- `Exit_construct.gml:78/86/94` are the sole setters-to-true.
- `NPC_init2.gml:72-78` only **reads** `_MidoChurch_Open` (§2).

So the "event" is pure traversal: latch-on-emerge. Path (b) `val(f.dm_quests[…])` only ever
fires because path (a) `exitName==f.reen` fired on a prior visit and wrote the flag.

> Note — the **Moai mouth** (`Cutscene_MoaiOpenMouth2_update.gml:89-93`) is a *different*
> opener: it writes `f.dm_quests[?dk_spawn+STR_Open]` under the **cutscene's own** `dk_spawn`
> (not `_MidoChurch`), and it opens the **church→Great-Palace** exit (`_EastA_1B…`, room `_TownA_54`
> MID1; spawned `rm_data_init_Town_A.gml:2089`). It is adjacent to the church but is NOT one of
> the three task exits. Don't conflate it.

### 1.4 What each exit is + where it's declared (rooms)

| Key | Exit name (port) | Declared | Room → dest | `open` | GM comment |
|-----|------------------|----------|-------------|--------|-----------|
| `_MidoChurch` | **`_TownA_A01`** | `rm_data_init_Town_A.gml:544-546` | `_TownA_A` (Mido, $0A) → `_TownA_54` (church interior, via `_TownA_5420`) | 0 | "MID 1, Church door ground level" |
| `_FastTravel02` | **`_TownA_1900`** | `rm_data_init_Town_A.gml:1295-1297` | `_TownA_19` (Nabooru backside, $19) → `_TownA_78` (Dragon Isl, via `_TownA_7810`) | 0 | "MID 0, Fast Travel to Dragon Isl" |
| `_FastTravel03` | **`_WestA_4000`** | `rm_data_init_West_A.gml:2475-2477` | `_WestA_40` (outside house, $40) → `_WestA_41` (via `_WestA_4110`) | 0 | "MID 0" / "track if the door to the house has been opened" |

Exit-name formula: `area + hex_str(rm_num) + hex_str(exit_num)` (`data_exit.gml:33`); the
`_OPEN` arg (3rd) is `0` for all three. The port extractor keeps the 2-digit exit-num but
strips leading zeros on the **room** grouping key (`_TownA_A`, not `_TownA_0A`).

Each also carries `<exit>_Draw_Open_Exit = true` (`rm_data_init_Town_A.gml:545,1296`,
`rm_data_init_West_A.gml:2476`) → `is_draw_open_exit` → the special "openable door" art.
**This trait is the clean discriminator** for "an exit the reen-latch may open" (the port
JSON does not currently carry it — see §1.6).

### 1.5 Data reality in `spawns.json` (verified)

All three are present as **`type: 16` (DOOR), `open: 0`**:
- `_TownA_A01` — `spawns.json:67057`, goto `_TownA_5420`, open 0.
- `_TownA_1900` — `spawns.json:68007`, goto `_TownA_7810`, open 0.
- `_WestA_4000` — `spawns.json:73807`, goto `_WestA_4110`, open 0.

The **far-side return exits exist and are `open: 1`** (so you *can* emerge into the near
room today): `…goto:"_TownA_1900"` at `:69625`, `…goto:"_WestA_4000"` at `:73873`, and the
church's `_TownA_A00` (top door, open 1) at `:67044`. **Consequence:** in the port you can
walk *into* `_TownA_19` / `_WestA_40` / `_TownA_A` from the far side, but the near door stays
`open:0` forever, so `_check_exits` never lets you back through and the shortcut never forms.

Port gate: `main.gd:1343-1345` — `if int(e.get("open", 1)) == 0: continue` (the PC exit scan
skips `open==0`; GM `PC_update_1c:163`). No runtime opener flips these three.

### 1.6 Port integration sketch

**Files:** `main.gd` (`_travel`, room-build/populate, `closed_exits` neighborhood),
`save_game.gd` (new `quests` map).

The port already has the two hooks needed:
1. **The arrival exit is known.** `main.gd:1470-1483` — `_travel()` resolves
   `dest_exit` (the goto-named exit in the destination room) and lands the PC there.
   `dest_exit` **is** the `f.reen` equivalent.
2. **Exits are runtime-mutable dicts.** `npc.gd:526-528` `_toggle_exit()` already sets
   `door_exit["open"] = 1` on the shared `spawn_db` exit dict; `_check_exits` reads it live
   (`main.gd:1343`). The reen-latch reuses the exact same mutation.

Proposed flow:
- In `_travel()`, after `dest_exit` is resolved: if `dest_exit` is a "draw-open" quest door
  (see discriminator below) → `SaveGame.quests[str(dest_exit.name)] = true` and
  `dest_exit["open"] = 1`.
- On **room build/populate** (where `closed_exits.clear()` runs, `main.gd:2146`): for every
  exit in the room, `if SaveGame.quests.get(exit.name, false): exit["open"] = 1`. This
  re-applies the latch after `SceneLoader.build_scene` rebuilds from `spawn_db` (the JSON is
  always `open:0`, so persistence must live in the save, not the JSON).

**Discriminator options** (pick one):
- (a) Hard-code the three names (`_TownA_A01`, `_TownA_1900`, `_WestA_4000`) — smallest, exact.
- (b) Regenerate `spawns.json` to carry `"draw_open": true` from `<exit>_Draw_Open_Exit`, then
  latch any `type==16 && open==0 && draw_open` exit on arrival — matches GM's general rule and
  future-proofs (data re-extraction gate applies).

### 1.7 Proposed probe pins (GML-derived expectations)

- `spawns.json` invariants: `_TownA_A01.open == 0`, `_TownA_1900.open == 0`,
  `_WestA_4000.open == 0`; each `type == 16`; gotos `_TownA_5420` / `_TownA_7810` / `_WestA_4110`.
- After a simulated arrival at `_TownA_1900` (set `f.reen` equiv): `SaveGame.quests["_TownA_1900"]`
  == true AND the live room's `_TownA_1900.open` == 1.
- Re-build `_TownA_19` with `SaveGame.quests` populated → the door comes back `open == 1`
  (persistence survives scene rebuild). Fresh save → `open == 0`.

---

## 2. MidoChurch chain — church-door NPC despawn (`NPC_init2.gml:72-78`)

### 2.1 Ground truth

```
if (dialogue_datakey==val(g.dm_rm[?"MidoChurchDoor"+dk_DialogueDatakey])   // 72
&&  val(f.dm_quests[?dk_MidoChurch+STR_Open]) )                            // 74
{   state = 0;   exit;  }                                                   // 76-77  despawn (state 0 frees the slot)
```

- `"MidoChurchDoor"+dk_DialogueDatakey` = the invisible church-door talker's dialogue key,
  set to `DK0008` at `rm_data_init_Town_A.gml:535`.
- That talker is spawned `rm_data_init_Town_A.gml:536`:
  `data_spawn(rm+STR_PRIO, NPC_0, $1, $3C<<3, y3, STR_Dialogue + DK0008)` — an **NPC_0 ver 1
  (Invisible)** dialogue anchor sitting in front of the closed church door in room `_TownA_A`.

### 2.2 Full trigger chain (who / where / what key)

1. You enter the Mido church complex via the **always-open TOP door** `_TownA_A00`
   (open 1, → `_TownA_5A20`, "MID 0, Church door top level", `rm_data_init_Town_A.gml:543`).
2. Traverse the interior; the Moai opens the Great-Palace path (§1.3 note).
3. You **exit the church at ground level** (room `_TownA_54` LFT0 → `_TownA_A` MID1). Arriving
   sets `f.reen == _TownA_A01`, so `Exit_construct` opens `_TownA_A01` **and** writes
   `f.dm_quests["_MidoChurch_Open"] = true` (§1).
4. Now, whenever room `_TownA_A` is (re)built, `NPC_init2:72-78` sees `_MidoChurch_Open` truthy
   and **despawns the invisible church-door talker**, and `Exit_construct` re-opens the door.
   The church door in the overworld is a permanent two-way shortcut, and the "it's locked"
   dialogue is gone.

So talking to the church-door NPC does **nothing** to the flag — it is talk-only flavor
(the "who do you talk to" answer: nobody sets the flag via dialogue). The single mutation is
the emerge-latch.

### 2.3 Port state (confirmed)

`npc.gd` ships the mirror one-shot and ver-3 gate but **not** this read:
- `npc.gd:151` `is_oneshot = obj_name=="NPC_0" and spawn_ver==3` (mirror, `NPC_0_update:10-13`).
- `_quest_complete()` (`npc.gd:505-519`) covers the NPC_5 item-bit quests only.
- **No** `_MidoChurch_Open` read anywhere; the invisible NPC_0 ver-1 church-door talker
  persists forever and `_TownA_A01` stays `open:0`. Mido church interior is currently
  unreachable in the port.

### 2.4 Integration + probe

- Add to the NPC-populate path: if `obj_name=="NPC_0"` and this spawn's dialogue key ==
  the church-door key **and** `SaveGame.quests.get("_TownA_A01", false)` → skip the spawn
  (GM `state=0`). Rides entirely on #1's `SaveGame.quests`.
- Probe: with `quests["_TownA_A01"]` set, building `_TownA_A` yields **no** church-door NPC_0
  and `_TownA_A01.open == 1`; fresh save → NPC present, door `open 0`.
- Open question: the church-door talker's exact `dialogue_datakey` in the port JSON (it is
  `DK0008` GML-side). Confirm the extracted spawn row carries `"_Dialogue" "0008"` so the
  gate can key off it rather than a hard-coded name.

---

## 3. Nabooru fountain quest (`quest_is_complete.gml:44-50`)

### 3.1 Ground truth (the read)

```
case QuestID_Nabooru_Spell:                                              // 44
    var _TOWN_NAME = val(g.dm_town[?STR_Town+STR_Name+hex_str(argument0)], STR_Nabooru);
    return val(f.dm_quests[?_TOWN_NAME+STR_Quest+STR_Complete]);         // 47
    //if (f.items & ITM_WATR) return true;                               // 48  (old item-bit path, disabled)
```

Reads **`f.dm_quests["_Nabooru_Quest_Complete"]`** — a flag, **not** an item bit (the old
`ITM_WATR` line is commented out). `STR_Nabooru` = `"_Nabooru"`, `STR_Quest+STR_Complete`
= `"_Quest_Complete"`.

### 3.2 The flag writer — the CreateWaterfall scene

`Cutscene_CreateWaterfall_update.gml:182` — `f.dm_quests[?STR_Nabooru+STR_Quest+STR_Complete] = true;`
fired inside a `_complete` gate that means **every Tyell enemy in the room is dead** and no
remaining enemy is still sword/beam/FIRE-vulnerable (`:42-180`; Tyell check `:53-57`, sword
`:89-108`, projectile `:121-126`). On completion it also deletes the 3 water-blocking tile
blocks, shows the waterfall layer, and raises the aquifer water (`:180-198`).

**Where:** room **`_EastA_59`** — "Nabooru quest cave system. Nabooru water source rm"
(`rm_data_init_East_A.gml:3152-3164`); the cutscene is `data_spawn_cutscene(Cutscene_CreateWaterfall,1,0,0)`
at `:3164`, and `g.dm_rm["NabooruQuest_RM_NAME"] = rm` at `:3159`. The dark aquifer room is
seeded with Tyell/TyellManager enemies (`:3169+`, `MagoA` etc.).

Idempotency / re-entry: `Cutscene_CreateWaterfall_init_2.gml:17-36` — on room build, if
`quest_is_complete(QuestID_Nabooru_Spell)` it deletes blocks + shows waterfall + raises water
and destroys itself; else it spawns a `LoDoA` LockedDoor. `Fountain_1_init.gml:55-60` hides the
Nabooru-town fountain water sprite (`can_draw_self=false`) until the quest is complete.

### 3.3 What it gates — the Nabooru wise-house door

- The Nabooru **NPC_5 (Quest)** stands in room `_TownA_D` (Nabooru town, $0D) at
  `rm_data_init_Town_A.gml:672`, tagged `STR_Quest+STR_ID + QuestID_Nabooru_Spell`.
- She gates the house door **`_TownA_D00`** (MID0, `open:0`, → `_TownA_5520`,
  `rm_data_init_Town_A.gml:675`; port `spawns.json:67254`). This is the Nabooru wise-man /
  spell-giver house.
- Mechanism: `NPC_init2.gml:320-334` binds NPC_5 to its co-located Exit; `NPC_4_update`'s
  counter ceremony (served window) opens that door only when
  `quest_is_complete(dk_spawn quest id)` (`NPC_4_update.gml:36`) — and
  `update_Dialogue_1a.gml:67-74` flips her to the "B" (thankful) dialogue + writes
  `f.dm_quests[g.town_name+"_Quest_Complete"]` when complete.

So: **defeat all the fountain-cave Tyell enemies → `_Nabooru_Quest_Complete` → the Nabooru
wise-house door opens** (and the town fountain visibly flows).

### 3.4 Port state + integration

`npc.gd:505-519 _quest_complete()` has **no** `_Nabooru_Spell` case → falls to the default
`return false` (the `npc.gd:647` comment confirms it's deliberately stubbed). So the door
stays `open:0`. The NPC_5 door-toggle machinery already exists (`npc.gd:526-528`,
`_tick_door`), so once the flag exists this is a one-line gate.

- **`SaveGame.quests["_Nabooru_Quest_Complete"] = true`** is the flag to store (§6).
- Full port of the CreateWaterfall scene (Tyell roster, all-dead detection, block/waterfall
  tile mutation, LockedDoor) is the **L** part; the *gate* is trivial. Scope check: this is a
  quest-1 mechanic (not the OUT-of-scope quest 2), so in-scope.
- Probe: `_quest_complete()` with `quests["_Nabooru_Quest_Complete"]` set returns true for
  the Nabooru NPC_5 → `_TownA_D00.open` flips 1 during her served window; unset → stays 0.

---

## 4. New-Kasuto container count (`quest_is_complete.gml:100-108`)

### 4.1 Ground truth

```
case QuestID_NewKasuto_Container:                                    // 100
    switch(g.mod_QuestNewKasuto){
    case 0:{return cont_cnt_mp()>=f.CONT_MAX_MP-1; break;} // OG     // 103
    case 1:{return true; break;}                                     // 104
    }
```

- `cont_cnt_mp()` (`cont_cnt_mp.gml:2`) = `cont_piece_cnt_mp() div f.CONT_PIECE_PER_MP` =
  the count of **magic** containers collected.
- Constants (`f_init.gml:138-153`): `CONT_MIN=3`, **`CONT_MAX=9`** → `CONT_MAX_MP=9`,
  `CONT_PIECE_PER=3`. `Container_AMT=$20=32` (`get_stat_max.gml:5`), so `MP_MAX = 9*32 = 288`
  at cap, start `3*32 = 96`.
- **SUPERSEDED 2026-12-24:** the shipped value is 1, not 0. `init_mod_control_props.gml:84-85`
  writes 0 and then 1, and nothing writes it later, so the house has no condition.
- **Threshold: `cont_cnt_mp() >= 8`** (8 of the 9 magic containers). `mod_QuestNewKasuto`
  default is 0 (OG); mode 1 = always true. (Counts **magic** containers only — heart
  containers are `cont_cnt_hp()`, not read here.)

### 4.2 What it gates — the New-Kasuto wise-house door

- NPC_5 (Quest) tagged `QuestID_NewKasuto_Container` sits in room `_TownA_12`
  (New Kasuto West, $12) at `rm_data_init_Town_A.gml:887`.
- Gates house door **`_TownA_1200`** (MID0, `open:0`, → `_TownA_5820`,
  `rm_data_init_Town_A.gml:892`; port `spawns.json:67567`) — the New-Kasuto magic wise-man
  house. (Same NPC_5/NPC_4 door ceremony as §3.3.)
- Distinct from `QuestID_NewKasuto_Spell` (`quest_is_complete.gml:64` → always `true`); the
  **Container** quest is the one that reads container count.

### 4.3 Data reality — the port's container model DIVERGES (important)

GM: 1 magic container = **32** MP; containers span **3..9**; `cont_cnt_mp() = MP_MAX/32`;
gate at **≥ 8 of 9**.

Port: 1 magic container = **16** MP (`item_pickup.gd:101-102`,
`Player.MP_MAX = mini(128, MP_MAX + 16)`; `hud.gd:11` "1 container = 16 hp"); `MP_MAX` starts
**64** (= 4×16) and caps **128** (= 8×16) (`player.gd:251`). The port tracks **only `MP_MAX`**
(an int) — there is no discrete 3..9 container count.

Consequences:
- A port container count is computable today as `Player.MP_MAX / 16`, spanning **4..8**.
- But the port **maxes at 8** containers where GM maxes at 9, so the literal `>= CONT_MAX_MP-1
  (=8)` is **not a drop-in**: in the port `>=8` means "fully maxed", whereas GM means "one
  below max (8 of 9)". The constant must be **re-derived** for the port model
  (e.g. `MP_MAX/16 >= 7` for "one below the port's max of 8", or "`MP_MAX >= max-16`").
- The porter must decide: (a) re-express the threshold in the port's 16-unit/8-max model, or
  (b) adopt GM's 32-unit/9-container model (96..288). Flag this as a conscious gap, not a
  silent port.

### 4.4 Port state + integration + probe

`_quest_complete()` (`npc.gd:505-519`) has **no** `_NewKasuto_Container` case → default
`false` → door `_TownA_1200` never opens. To port:
- Add the case: `return (Player.MP_MAX / 16) >= <chosen_threshold>` (with `<chosen_threshold>`
  decided per §4.3; recommend documenting the choice in `DEFERRED.md`).
- Probe: set `MP_MAX` to the max (128) → case true, `_TownA_1200.open` flips 1 during the
  NPC_5 served window; `MP_MAX=64` (start) → false. Pin the chosen threshold literal with a
  comment citing `quest_is_complete.gml:103` + `f_init.gml:139` (`CONT_MAX=9`).

---

## 5. FastTravel02 / 03 — what the "events" ARE (gameplay)

**They are not fees, dialogues, or boss kills. They are discovered shortcuts** unlocked by
the §1 emerge-latch. Full chains:

**FastTravel02 (`_TownA_1900`, room `_TownA_19` Nabooru backside ↔ `_TownA_78` Dragon Isl):**
1. `_TownA_1900` starts `open:0`, drawn shut (`rm_data_init_Town_A.gml:1295-1297`, `_Draw_Open_Exit`).
2. Reach Dragon Island (`_TownA_78`) by the normal route (overworld / the paired open exit).
3. Walk from `_TownA_78` back toward `_TownA_19` via the exit whose goto is `_TownA_1900`
   (`spawns.json:69625`, open 1). Arriving sets `f.reen == _TownA_1900` →
   `Exit_construct.gml:81-86` opens it + writes `f.dm_quests["_FastTravel02_Open"] = true`.
4. The Nabooru-backside door is now a permanent two-way fast-travel shortcut.

**FastTravel03 (`_WestA_4000`, room `_WestA_40` outside-house ↔ `_WestA_41` inside):**
1. `_WestA_4000` starts `open:0` (`rm_data_init_West_A.gml:2475-2477`; comment literally
   "track if the door to the house has been opened").
2. Reach `_WestA_41` the far way (through the Northern-Islands house interior chain).
3. Emerge via `_WestA_41 → _WestA_40` (goto `_WestA_4000`, `spawns.json:73873`, open 1) →
   `f.reen == _WestA_4000` → `Exit_construct.gml:89-94` opens + latches `_FastTravel03_Open`.
4. The house door is now permanently open (the "fast travel to Northern Islands" hub).

> `g_Room_Start.gml:1216-1246` lights **torches outside a town fast-travel entrance** once the
> town's `<town>_FastTravel_ExitA` is open — cosmetic confirmation the shortcut is live. That is
> the separate **town** fast-travel-tunnel family (`<town>_FastTravel_Exit_A/B`, e.g.
> `rm_data_init_Town_A.gml:159-160`), NOT `_FastTravel02/03`; don't confuse the two.

Port state + integration: identical to §1.6 (they share `Exit_construct`). Probe: §1.7.

---

## 6. The `f.dm_quests` persistence model → `SaveGame`

### 6.1 Every dm_quests key these events touch

| Key (literal) | Type | Written by | Read by |
|---------------|------|-----------|---------|
| `_MidoChurch_Open` | bool | `Exit_construct.gml:78` (reen-latch) | `Exit_construct:74`, `NPC_init2:74` |
| `_FastTravel02_Open` | bool | `Exit_construct.gml:86` | `Exit_construct:85` |
| `_FastTravel03_Open` | bool | `Exit_construct.gml:94` | `Exit_construct:93` |
| `_Nabooru_Quest_Complete` | bool | `Cutscene_CreateWaterfall_update.gml:182`; also `update_Dialogue_1a.gml:71` (NPC_5, generic `town+_Quest_Complete`) | `quest_is_complete.gml:47`; `Cutscene_CreateWaterfall_init_2:17`; `Fountain_1_init:57` |
| `_New_Kasuto_Quest_Complete` | bool | `update_Dialogue_1a.gml:71` (NPC_5 generic) | (reflective; the gate itself reads container count, `quest_is_complete.gml:103`) |
| init: `_MidoChurch_Open=0` | — | `init_save_data1.gml:15` | — |

Two authoring patterns in `f.dm_quests`:
- **Named keys** (this cluster): fixed strings `"_MidoChurch"`, `"_FastTravel02/03"`,
  `"_Nabooru"/"_New_Kasuto" + "_Quest_Complete"`. These are what the port needs.
- **`dk_spawn + <suffix>`** keys (the broader `dm_quests` — Pushables `_XL/_YT`, Kakusu
  `_Complete`, Barriers `_State`, Moai `_Open`/`_TurnedIn`, spawn `_Complete`): per-spawn
  datakey + suffix. Several already have `SaveGame` homes (see §6.2).

### 6.2 Mapping to the port's `SaveGame` (`save_game.gd`)

Existing `SaveGame` static maps and their `dm_quests`/`dm_*` analogues:
- `challenges` ← `f.dm_challenges "<id>_Complete"` (`save_game.gd:75-83`).
- `kakusu` ← `f.dm_kakusu` (`:41-57`).
- `barriers` ← `f.dm_quests "<rm>_Barrier<i>_State"` (`:62-70`).
- `pushables` ← `f.dm_quests "<dk>_XL/_YT"` (`:24-36`).
- `consumed` / `explored` — pickups + `f.dm_explored` (`:16-20`).

**Gap:** there is **no** map for the named-key quest flags in §6.1. Add one:

```gdscript
## GM f.dm_quests named-key flags: opened shortcut doors (Exit_construct reen-latch)
## + town quest-complete flags. Key = the GM dm_quests string, value = true.
static var quests := {}   # e.g. "_TownA_1900": true, "_Nabooru_Quest_Complete": true
static func set_quest(key: String) -> void: quests[key] = true
static func quest_done(key: String) -> bool: return quests.get(key, false)
```

Key-choice note: the GM flags are `_MidoChurch_Open` etc. (keyed by *quest datakey*), but the
port's natural handle is the **exit name** (`_TownA_A01`), since the port mutates exit dicts
by name and `dm_rm[<dk>_Exit_Name]` maps dk→exit-name 1:1. Either is fine; storing exit names
avoids a second lookup table. For the Nabooru/NewKasuto town flags, store the GM literal
(`_Nabooru_Quest_Complete`) since `_quest_complete()` keys off the quest, not an exit.

**Persistence wiring (critical):** `SaveGame.save()` (`:105-121`) currently serializes only
`consumed` + `explored` — `barriers`/`challenges`/`kakusu`/`pushables` are session-only static
vars, never written to disk. The new `quests` map must be added to **both** the `save()` data
dict **and** `load_save()` (`:125-166`), or the shortcuts re-lock across a save/reload.

### 6.3 What a port "quests" map must store

Minimum for this cluster:
1. Opened shortcut doors (Exit_construct reen-latch): `_TownA_A01`, `_TownA_1900`,
   `_WestA_4000` (or GM keys `_MidoChurch_Open` / `_FastTravel02_Open` / `_FastTravel03_Open`).
2. Town quest-complete flags read by `_quest_complete()`: `_Nabooru_Quest_Complete`,
   `_New_Kasuto_Quest_Complete`.
Applied at: room build (re-open latched exits; despawn the church-door NPC) and NPC_5
door-tick (read the town flag). Persisted in `save()`/`load_save()`.

---

## Open questions / missing files

- **No file is missing** — every script cited exists in both `ZALiA-src/scripts` and
  `extracted/code`. The three exits, both quest-house doors, and all flags are confirmed in
  `godot/data/spawns.json`.
- **Decision, not a gap — the New-Kasuto threshold (§4.3):** the port's 16-unit/8-max magic
  container model can't take GM's `>= CONT_MAX_MP-1 (=8 of 9)` literally. The porter must pick
  the port-model equivalent and record it (recommend `DEFERRED.md`).
- **Confirm the church-door talker's dialogue key** in the extracted spawn row (GML `DK0008`)
  so §2's despawn gate can key off the dialogue datakey rather than a hard-coded exit name.
- **`_Draw_Open_Exit` is not in `spawns.json`** — if the port wants the general (non-hard-coded)
  discriminator (§1.6 option b), a `spawns.json` re-extraction is needed to surface it (data
  re-extraction gate applies). Hard-coding the three names (option a) avoids that.

# RESEARCH — Secrets / Triggers cluster

Research-only ground-truth for 4 small mechanics + 2 reality checks. No code touched.
GML citations are `file:line` into `extracted/code/` unless a `ZALiA-src/` path is given.
Sprite/obj ids resolved via `extracted/meta/objects_order.txt` / `sprites_order.txt`.

## Size estimates (port effort)

| # | Item | Size | One-liner |
|---|------|------|-----------|
| 1 | NPC_C spell-sequence secret (ver 1/2 tile-cover break, ver 3 Kakusu reveal) | **L** | needs a spell-cast history buffer + per-new-game sequence generation + 3 ver paths + persistence; ver-1/2 tile-cover removal alone is M |
| 2 | Kakusu009 waypoint teleporter | **M** | waypoint hex parse + teleport-on-hit + BlckB-crush kill; defeat→count path already exists |
| 3 | Kakusu011 external advance (**trigger RESOLVED**) | **S–M** | it *is* the ver-3 NPC_C in the same room; wire the `with(Kakusu)` sub_state poke + the leap |
| 4a | Boss gate-open PC re-lock ceremony | **S** | port `ArenaGateA_update` DSTR + `ArenaGateA_step` ST_CTRL |
| 4b | `mod_ScreenShake` on boss explosion | **S** | default 1; consumer in `state_EXPLODE_step` |
| 4c | Boss chain-kill Spawner parity | **XS** | add one `with(Spawner)` kill loop |
| 5 | LockedDoor ver-2 / SwitchA reality check | verdict | ver-2 doors REAL (9); SwitchA DEAD (0); DEFERRED.md attribution is **wrong** |
| 6 | Pushable statue sprite-override reality check | verdict | no override data exists anywhere; defensive/legacy code |

---

## 1. NPC_C spell-sequence secret

**Object:** `NPC_C` = obj **148**. Invisible anchor (sprite 533, `NPC_init2` `_SPLSQ` branch).
**Port today:** `godot/scripts/npc.gd:88-92,152,263` — `covers_hole = (obj_name=="NPC_C" and spawn_ver != 3)`; lays a permanent 2×2 solid plug at the feet = GM's *initial* state, never removed. No spell logic.

### 1.1 All three NPC_C spawns (there are exactly 3)

Structure note: spawns live at `spawns.json → tiles/<Room>/spawns` (NOT `rooms/`; `rooms/` is tile/exit metadata). Only `id 148` rows:

| Room | ver | x,y (TOP-LEFT) | dialogue | GM authoring comment | Effect |
|------|-----|------|----------|----------------------|--------|
| **WestA_036** | 1 | 248,168 | `0C_00_` | "Tablet locking path to **SHIELD** ITEM" | 2×2 tile-cover break |
| **EastA_075** | 2 | 384,80 | `0C_01_` | "Tablet locking path to **NECKLACE** ITEM" | 2×2 tile-cover break |
| **EastA_087** | 3 | 504,168 | `0C_02_` | "**Kakusu011** in Kasuto Cemetery" | reveals Kakusu011 (item 3) |

Dialogue comments: `ZALiA-src/scripts/init_data_dialogue.gml:2744,2754,2764`.
(WestA_036 is the "King's Tomb hole cover" of the memory index; GM calls it the Shield tablet.)

### 1.2 State machine — `NPC_init2` `_SPLSQ` branch + `NPC_C_update`

Sub-state enum built in `gml_Script_NPC_init2.gml` (`_SPLSQ = object_index == NPC_C`):
`SUB_STATE_SEQ=1, CMPL1=2, CMPL2=3, CMPL3=4, DONE=5`; `sub_state = SUB_STATE_SEQ`.

**Required sequence source** (`NPC_init2`, verbatim):
```
var _datakey = dialogue_datakey + "_Spell" + "_Sequence";
var _val = hex_str(128); _val += hex_str(128); _val += hex_str(128); _val += hex_str(128);
_val = val(ds_map_find_value(g.DIALOGUE_WINDOW.dm_dialogue, _datakey), _val);
SPELL_SEQ = _val;                          // default fallback = "80808080" = THUNDER x4
SpellHist_COUNT1 = ds_list_size(g.dl_spell_history);   // baseline at spawn
SpellSeq_COUNT   = string_length(SPELL_SEQ) >> 1;       // #spells = hex-pairs
```

**Cast-history recording:** `gml_Script_cast_spell.gml:7` — `ds_list_add(dl_spell_history, _SPELL_CAST)` (global `g.dl_spell_history`, append-only per cast; `_SPELL_CAST` = spell bit).

**Compare/unlock:** `gml_Script_spell_sequence_is_complete.gml` — matches the **last** `SpellSeq_COUNT` entries of `dl_spell_history` (above the `SpellHist_COUNT1` baseline) byte-for-byte against `SPELL_SEQ` (`str_hex(argument0,_i)` vs `dl_spell_history[_IDX+_i]`). Returns 0 until they line up.

**`NPC_C_update` ladder** (`gml_Script_NPC_C_update.gml`):
- `SUB_STATE_SEQ` (:44): if `!timer && !is_talking && spell_sequence_is_complete(SPELL_SEQ)` →
  `ds_map_set(f.dm_quests, dk_spawn + "_Complete", 1)`; `timer = p.SpellFlash_PC_timer + 4`; `sub_state = CMPL1`.
- `SUB_STATE_CMPL1` (:53):
  - **ver == 3** → `with (Kakusu) { timer = 0; sub_state = SUB_STATE_CMPL1; }`; self `sub_state = DONE`; `if instance_exists(Kakusu) aud_play_sound("_Secret")`.  ← **this is item 3's trigger**
  - **ver 1/2** → play `_Open_LockedDoor` + `_BlockBreak`; `sub_state = CMPL2`.
- `SUB_STATE_CMPL2` (:73): play `_Secret`; `sub_state = CMPL3`.
- `SUB_STATE_CMPL3` (:82): remove the 2×2 cover —
  ```
  for (_i=0;_i<4;_i++){ _xl=Block_XL+((_i&1)<<3); _yt=Block_YT+((_i>1)<<3); tile_change_1a(0,_xl,_yt,-1,0,0); }
  ```
  (`,0` = clear solid); `sub_state = DONE`.

`Block_XL = xl; Block_YT = yt + hh` (set in `NPC_init2` non-ver3 branch).

### 1.3 Initial cover + persistence (`NPC_init2` non-ver3 branch)

```
if (!is_undefined(dk_spawn) && !val(ds_map_find_value(f.dm_quests, dk_spawn + "_Complete"))) {
    for (_i=0;_i<4;_i++){ ... tile_change_1a(0,_x,_y,-1,0,1); }   // ,1 = SET solid plug
} else { sub_state = SUB_STATE_DONE; }                            // already solved -> stay open
```
- **Once-only key:** `f.dm_quests[dk_spawn + "_Complete"] = 1` (written at `SUB_STATE_SEQ`). On reload, the plug is not re-laid and `sub_state=DONE`.
- **ver-3 persistence** (`NPC_init2`, ver3 block): scans `g.dg_spawn_prio` for `is_ancestor(row_obj, 98)` (98 = **Kakusu**); if that row's **col 13** flag is set → `sub_state = DONE` (Kakusu already defeated → no re-reveal).
- **Dialogue gating:** top of `NPC_C_update` — for ver 3, `with (Kakusu) if (sub_state != SUB_STATE_SEQU) _qual = 0`, so `NPC_update_2` (the talk logic) only runs while the Kakusu is still hidden.
- Aside: `NPC_C_update:6` sets `dk_spawn + "_Translated" = 1` when `f.items & 1024` (Hylian-text ability) while talking — cosmetic, unrelated to the unlock.

### 1.4 Sequences are PROCEDURAL, not static

The `<datakey>_Spell_Sequence` map value is **generated at new-game**, not authored:
`gml_Script_generate_spell_sequences.gml`, called by `gml_Script_new_quest_init_puzzles.gml:38`, itself called from `gml_Script_FileSelect_Step.gml:128 new_quest_init_puzzles(_count)` (and `Rando_generate.gml:240`). Arg = `_CAST_SPELL_COUNT` clamped 1..4 (difficulty).

Seeds (first spell per tablet) then shuffle-append from spell groups:
- case 0 (`0C_00`, Shield): first = **32** (REFLECT)
- case 1 (`0C_01`, Necklace): first = **64** (ENIGMA)
- case 2 (`0C_02`, Kakusu011): first = **64** (ENIGMA)
- group1 `{1,2,16}`, group2 `{4,8}`, group3 `{32,64}`, each shuffled; final list length = `_CAST_SPELL_COUNT`, then whole list shuffled.

Spell bits (`g_Create.gml:1850-1865`): `1=PROTECT 2=JUMP 4=HEAL 8=FAIRY 16=FIRE 32=REFLECT 64=ENIGMA 128=THUNDER`.

**Result is written to** `dm_dialogue[<datakey>_Spell_Sequence]` and `f.dm_quests[...]`; the NPC reads it in 1.2. If it were never generated the fallback `80808080` (THUNDER×4) applies.

### 1.5 Port state / integration sketch

- **dialogue.json GAP:** `godot/data/dialogue.json` has **no** `0C_00/01/02` keys and **no** `_Spell_Sequence` keys (grep = 0). Both the NPC dialogue AND the sequence storage are unported. Author-time: `extract_dialogue.py` does not emit these; the sequence isn't even in the GM source at author-time (it's runtime-generated).
- **No spell-cast history in the port yet:** `Player.spells_learned` (`player.gd:254`) is a *learned-spells* bitmask; there is no `dl_spell_history` equivalent. Add a small append-only ring (or last-4 buffer) fed by the cast path.
- **Two decisions for the port:** (a) replicate `generate_spell_sequences` at new-game with a difficulty knob, or (b) freeze a fixed sequence per tablet. The seed spells (32/64/64) + group tables give an exact generator if fidelity is wanted.
- **ver-1/2 path** (Shield/Necklace tablets): reuse the existing 2×2 solid plug in `npc.gd` (already laid) + a `TileWorld.write_tile(... clear solid)` removal on completion + `f.dm_quests[dk+"_Complete"]` → `SaveGame`. This half is **M** on its own.
- **ver-3 path** couples to item 3 below.

**Proposed probe pins (GML-derived):**
- completion latch `timer = p.SpellFlash_PC_timer + 4` before CMPL1.
- 2×2 clear offsets: `(0,0),(8,0),(0,8),(8,8)` from `Block_XL,Block_YT` (`Block_YT = yt + hh`).
- default sequence `0x80,0x80,0x80,0x80`; seed spells REFLECT(32)/ENIGMA(64)/ENIGMA(64).

---

## 2. Kakusu009 — waypoint teleporter

**Object:** `Kakusu009` = obj **110**. **Room: `TownA_111`** — spawn `id 110 ver 1 x0 y0`, extras `_Treasure_Map02` +
`_Locations7827781D6C1564155C2B4C2B3C15342744155415782B78155C154C2B4C153C153419342754156C15781D782B`.
**Port today:** DEFERRED — `kakusu.gd:14` lists "009 (waypoint teleport)"; not in `CONFIG`, falls through to SpawnMarker.

### 2.1 Waypoint data source + parse (`gml_Script_Kakusu009_init2.gml`)

```
dg_sequence = ds_grid_create(0, 3);
// find the "_Data##" entry that contains "_Locations", strip the prefix:
_pos = string_pos("_Locations", _val); _val = string_copy(_val, _pos+len, ...); _DATA = _val;
_COUNT = string_length(_DATA) >> 2;                 // 4 hex chars per waypoint
for (_i=0;_i<_COUNT;_i++){
    _rc = str_hex(string_copy(_DATA,(_i<<2)+1,4));
    ds_grid_set(dg_sequence,_i,1, ((_rc>>0)&255)<<3);   // waypoint X px = low byte * 8
    ds_grid_set(dg_sequence,_i,2, ((_rc>>8)&255)<<3);   // waypoint Y px = high byte * 8
}
spawn_xl = dg_sequence[0][1]; spawn_yt = dg_sequence[0][2]; set_xy(id, spawn_xl, spawn_yt);
```
So each waypoint = **2 bytes (tileX, tileY), each `<<3`**. The port's `x0 y0` in spawns.json is ignored — the object relocates to waypoint 0. Fallback (no `_Locations`) = single waypoint at room center `(rm_w_>>3<<3, rm_h_>>3<<3)`.

Decoded first few waypoints of the TownA_111 string (`7827 781D 6C15 6415 ...`): `(0x78*8,0x27*8)=(960,312)`, `(960,232)`, `(864,168)`, `(800,168)` … (23 waypoints total: `len 92 >> 2`).

### 2.2 Behavior + kill (`gml_Script_Kakusu_update.gml`, `object_index == Kakusu009` blocks)

- **Reactive only when awake:** if `stun_timer` → `react_sword/proj/thunder = 0`, else re-enable. So it can't be re-hit while stunned.
- **On a hit** (`hp < max` and `cs & 96` [body contact] or `spell_last_used() & 128` [THUNDER]): `hp = max; stun_timer = STUN_DURATION1 >> 1; state = state_NORMAL`. It survives and stuns.
- **Teleport on stun-expiry** (`stun_timer == 1`): `sequence_idx = (sequence_idx + 1) % _COUNT; set_xy(next waypoint)`. Each hit warps it one waypoint along the ring.
- **Actual kill = crush by a falling block:**
  ```
  with (BlckB) if (vspd && body_collide_body(id, other.id)) {
      with (other.id) { damage_gob(id, max(hp,0), 0); Kakusu_update_defeated(); } exit;
  }
  ```
  `BlckB` = obj **204**. Only a *moving* BlckB landing on it deals lethal damage.

### 2.3 Defeat → count (`gml_Script_Kakusu_update_defeated.gml`)

On `state == state_EXPLODE` and not already recorded:
```
f.kakusu_count = dm_kakusu["_Defeated_Count"] + 1;
dm_kakusu["_Defeated_Count"] = f.kakusu_count;
dm_kakusu[dk_spawn] = 1;
dm_kakusu[hex_str(count)+"_Sprite_Type"] = _TYPE;   // 0/1/2 by body_type/eyes_type
```
`get_kakusu_count()` returns `dm_kakusu["_Defeated_Count"]` (feeds the Maze-Island Moai).
**Port has this already:** `save_game.gd:39-52` (`kakusu` dict, `defeat_kakusu`, `_Defeated_Count`).

### 2.4 Integration sketch
- Add `"Kakusu009"` to `kakusu.gd CONFIG` with a `Special.WAYPOINT`; parse the `_Locations` extra into a `PackedVector2Array`; on hit → restore hp + stun + advance index + `set_xy`; keep the `falling_blocks` group crush check already used by `Kakusu014` (`kakusu.gd:317`).
- **Probe pins:** waypoint count = `len(hex)>>2` (=23 for TownA_111); waypoint px = `byte*8`; stun on hit = `STUN_DURATION1 >> 1`; lethal only via moving `BlckB`.

---

## 3. Kakusu011 — external advance **[TRIGGER RESOLVED]**

**Object:** `Kakusu011` = obj **112**. **Room `EastA_087` (Kasuto Cemetery).**
**Co-located with the ver-3 NPC_C:** Kakusu011 at `x504,y184`; NPC_C ver3 at `x504,y168` (dialogue `0C_02_`) — same column, NPC 16px above.

### 3.1 The trigger

`Kakusu011_init2` builds its own enum `SUB_STATE_SEQU=1, CMPL1=2, ACTV=3` and starts `sub_state = SUB_STATE_SEQU`. Its update (`gml_Script_Kakusu011_update.gml`):
- `SUB_STATE_SEQU`: **does nothing** (inert — this is why the port called it "external advance").
- `SUB_STATE_CMPL1`: `facing_dir = dir_to_pc_(id); hspd = hspd_jump*facing_dir; vspd = VSPD_REVEAL; ogr = 1; aud_play_sound("_StrikeEnemy"); sub_state = SUB_STATE_ACTV` — leaps out of hiding toward the PC.
- `SUB_STATE_ACTV`: runs `Kakusu_update()` — a normal flying/jumping enemy (`init2` sets `abilities 2|8|4|32`, `projectile_OBJ 238`, `HSPD_JUMP_2`, `VSPD_JUMP_HGH2`).

**What advances SEQU→CMPL1:** `gml_Script_NPC_C_update.gml:57-66`, the ver-3 branch of `SUB_STATE_CMPL1`:
```
with (Kakusu) { timer = 0; sub_state = SUB_STATE_CMPL1; }
```
Inside `with (Kakusu)`, both `sub_state` and `SUB_STATE_CMPL1` resolve to the **Kakusu instance's** own vars, so this writes `Kakusu011.sub_state = 2` (its CMPL1). Next frame Kakusu011 leaps out. **The external advancer is the co-located ver-3 NPC_C completing its spell sequence** (§1.2/§1.4, `0C_02_` = ENIGMA-led).

**Corpus proof of uniqueness:** grep `SUB_STATE_CMPL1` + `with (Kakusu` across `extracted/code` — the *only* writers of a Kakusu `sub_state` from outside are `NPC_C_update:23` (a read, the `_qual` gate) and `NPC_C_update:60` (this write). Nothing else touches Kakusu011's sub_state. No missing file.

Full loop: complete the room's generated spell sequence at the invisible NPC_C → NPC_C reaches CMPL1 (ver3) → pokes Kakusu011 to CMPL1 → it wakes as an active enemy → kill it (base `BlckB` crush / normal damage) → `Kakusu_update_defeated` counts it. The NPC's ver-3 persistence check (§1.3, `dg_spawn_prio` col 13 = Kakusu defeated) prevents re-reveal.

### 3.2 Integration sketch
- Once §1's spell-history + NPC_C ver-3 completion exists, this is a thin add: `"Kakusu011"` config with `Special.SEQ_REVEAL`, `revealed=false`, inert until the room's NPC_C signals completion (a group lookup or a direct `EastA_087`-room signal), then apply the leap (`hspd = hspd_jump*dir_to_pc`, `vspd = VSPD_REVEAL`, play `_StrikeEnemy`) and run normal enemy logic.
- **Probe pins:** `sub_state` 1→2→3; leap `hspd = HSPD_JUMP_2(48) * facing`; `vspd = VSPD_REVEAL (= vspd_jump = VSPD_JUMP_HGH2 = 144)`.

---

## 4. Boss Phase-6 remainder bits (GML-locate only)

### 4a. Gate-open PC re-lock ceremony after boss death

Driven by **`gml_Script_ArenaGateA_update.gml`** (ArenaGate object, not the boss):
- `SUB_STATE_DONE`: when `is_undefined(boss) || !instance_exists(boss) || !boss.state` → `timer = 32; sub_state = SUB_STATE_DSTR`.
- `SUB_STATE_DSTR`:
  ```
  for (_i=0;_i<DOOR_ROWS;_i++) tile_change_1a(0, xl, DOOR_Y+(_i<<3), -1, 0, 0);   // re-open gate tiles
  g.pc_lock = 16777215;                                                            // 0xFFFFFF = RE-LOCK
  aud_play_sound("_Open_LockedDoor"); aud_play_sound("_EnemyDeath");
  timer = explosion_DURATION1;   // = 37
  state = state_EXPLODE;
  ```
Then **`gml_Script_ArenaGateA_step.gml`** releases it: `state==state_EXPLODE && timer<=1 → ST_CTRL`; in `ST_CTRL`:
```
g.view_lock &= ~g.view_lock_boss; g.view_lock |= g.view_lock_rm; g.view_lock_boss = 0;
ViewCatchUp_init();
switch(ViewCatchUp_VER){ default: g.pc_lock = 0; case 1/2: if(!ViewCatchUp_state) g.pc_lock = 0; }
Audio.can_play_mus_rm_body = 1; state = 0; if (mod_destroy_go_on_death) GO_destroy_1a();
```
So the PC is **re-locked (`pc_lock=0xFFFFFF`) during the gate-open animation, then unlocked (`pc_lock=0`) once ViewCatchUp settles.** `view_lock_boss` was set to `3` at fight start (`Boss_update_start.gml:10`).
No-gate fallback: `gml_Script_GameObjectB_step.gml:42` (only when `mod_NoBossKeyDrop && !instance_exists(ArenaGate)`) lifts `view_lock_boss` directly.

### 4b. `mod_ScreenShake` on the boss explosion

- **Flag / default:** `gml_Script_init_mod_control_props.gml:13-14` — `mod_ScreenShake = 0;` then `mod_ScreenShake = 1;` (last write wins → **default 1 / enabled**).
- **Consumer (boss explode):** `gml_Script_state_EXPLODE_step.gml:28` —
  ```
  g.ScreenShake_timer = 0; g.ScreenShake_strength_x = 0; g.ScreenShake_strength_y = 0;
  if (g.mod_ScreenShake && timer < (g.BOSS_DEATH_FLASH_CUE - 8) && timer & 1 && timer > 15) {
      var _ADD = (timer & 15) == 1;
      g.ScreenShake_timer = 1;
      g.ScreenShake_strength_x = 2 + _ADD;
      g.ScreenShake_strength_y = 2 + _ADD;
  }
  ```
  (`BOSS_DEATH_FLASH_CUE = 104`, `g_Create.gml:1948`. `_Boss_Explode` sound fires at `timer == BOSS_DEATH_FLASH_CUE`.)
- **Render application:** `gml_Script_Surface_Step.gml:42` — gated on a *second* flag: `if (g.ScreenShake_user_pref && g.ScreenShake_timer)` → `ScreenShake_xoff = (irandom(strength_x-1)+1)*choose(1,-1)` (and y), applied as a surface/view offset. **Port note:** honour BOTH `mod_ScreenShake` (content default 1) and `ScreenShake_user_pref` (user setting).
- Other consumer: `gml_Script_update_spell_effects.gml:12` (Thunder), plus `SmasherTrap01_update_ATTACK.gml`.

### 4c. Boss chain-kill Spawner parity

`gml_Script_Boss_update_end.gml` — on death (`g.view_lock_boss && pending_death && !stun_timer`):
```
despawn_all_goc(); aud_play_sound("_StrikeEnemy"); audio_group_stop_all(1);
Audio.can_play_mus_rm_body = 0; Audio.can_play_boss_music = 0; state = state_EXPLODE;
for (_i=31;_i>=0;_i--){                              // (1) the gob list — port already does this
    with (g.go_mgr.dl_gob1[_i]) if (state == state_NORMAL) damage_gob(id, max(hp,0), 0);
}
with (Spawner) {                                     // (2) ALSO every Spawner — PORT MISSES THIS
    if (state == state_NORMAL) damage_gob(id, max(hp,0), 0);
}
```
**Parity gap:** the port kills the active-gob list only; GM additionally kills **every `Spawner` instance** (obj-family `Spawner`, e.g. the falling-block / enemy spawners). Fix = append the `with(Spawner)` `state_NORMAL → damage_gob(full hp)` loop.
Death entry constants (`gml_Script_Boss_update_5.gml`): `pending_death=1; timer=255; stun_timer=EXPLODE_DELAY1`. `EXPLODE_DELAY1=127` (`init_vars_gob_1a.gml:5`), `explosion_DURATION1=37` (`init_vars_go_2a.gml:3`), `XP_RISE_DURATION=32` (`g_Create.gml:1925`).

---

## 5. Reality check — LockedDoor ver-2 / SwitchA

**Object naming trap:** the GM object is `LoDoA` = obj **198** (scripts named `gml_Script_LockedDoor_*`; port = `godot/scripts/locked_door.gd`). Searching "LockedDoor"/"lock" in spawns.json returns 0 — the spawn `obj` value is `LoDoA`.

**Counts (quest-1 spawns.json):**
- **LoDoA total: 42** → ver 1 = **33** (keyed), ver 2 = **9**.
- ver-2 rooms: `MazIs_144, TownA_077, TownA_123 (×2), TownA_130, TownA_129, TownA_110, WestA_061, _PalcG_5A` (extras `_Side1`/`_Side2`, one `_Respawn01`).
- **`Challenge_SwitchA` (obj 263) spawns: 0.** Only `Challenge_SwitchB` = **5**. (`SwitchB/C/D` = objs 264/265/266; `SwitchA_update` script exists but is never instantiated in quest 1.)

**What the ver-2 "switch button" actually is** — self-contained, NOT a SwitchA link:
- `gml_Script_LockedDoor_init2.gml:24-40`: reads the spawn's `_Side<n>` extra → `switch_side = str_hex(...) & 3`.
- `gml_Script_LockedDoor_draw.gml:9`: `if (ver == 2 && switch_side && counter < 2)` draws `SPR_3A` (sprite **714** = the "Locked_Door_2b" button) offset `±SWITCH_XOFF(12)` on the side(s) named by `switch_side & 1`/`& 2`.
- `gml_Script_LockedDoor_update.gml:86`: `switch_side == 3 || (switch_side==1 && x<pc.x) || (switch_side==2 && x>=pc.x)` — a **position-gated key-use** rule (which side you may unlock from). No `Challenge_SwitchA` reference anywhere in the LockedDoor scripts.

**VERDICT:** DEFERRED.md's claim that "Locked_Door_2b switch-button art rides the ver-2 SwitchA link mechanic" is **mis-attributed**. The ver-2 switch-button (SPR_3A/714) is driven by the door's own `switch_side` field from the `_Side1/_Side2` spawn extras — a self-contained side-gated unlock. It is **real, portable content** (9 doors). The `Challenge_SwitchA` "link mechanic" it supposedly rides is **genuinely dead content in quest 1 (0 spawns)**. Recommend: correct the DEFERRED.md note, and (if desired) port the ver-2 `switch_side` art + side-gated key rule independently of any Switch object.

---

## 6. Reality check — Pushable statue sprite-overrides

**Object:** `PushA` = obj **213** (GM script family `gml_Script_Pushable_*`; port = `pushable.gd`).

**Counts:** **21 PushA spawn rows.** Every one carries **only** `pal` + `extras:["_PIBGRx"]` (palette index). **No sprite field, no `_Sprite`/`Statue` extra on any row.** (Rooms: EastA_097/119/135×4/138×4/139/140/147, MazIs_217, PalcF_034, PalcZ_004/005, TownA_117, WestA_097×3.)

**Sprite is chosen only by `ver`** (`gml_Script_Pushable_init2.gml:2-16`):
- ver 1/2 (default) → `GO_sprite_init(g.Pushable_SPR1)`, `Pushable_SPR1 = 595 = spr_Statue_4b` (`g_Create.gml:1104`).
- ver 3 → `GO_sprite_init(g.Pushable_SPR2)`, `Pushable_SPR2 = 597 = spr_Statue_4d` (`g_Create.gml:1105`).

**The named variants (Statue_4a/5a/5b/7a/8a) are never assigned.** They appear ONLY in the init2 hitbox guard
`if (isVal(sprite_index, 594,595,598,599,601,602)) { if (sprite_index == spr_Statue_5a) BodyHB_yoff += 1; else += 3; }`
(sprite ids: 594=4a, 595=4b, 597=4d, 598=5a, 599=5b, 601=7a, 602=8a — `sprites_order.txt:595-603`). Corpus grep: `spr_Statue_5a` and the `598/599/601/602` sprite constants are referenced **only** in `Pushable_init2` — no `with(PushA)`, no data path, ever sets `sprite_index` to a non-default variant.

**Where a room-editor override *would* live — and why it doesn't exist here:** ZALiA is a **single-frame data-driven engine**. `ZALiA-src/rooms/` contains only **11** `.room.gmx` files — engine frames (`rmA_Action`, `rmB_Death`, `rmB_FileSelect`, …), **not** the ~700 logical rooms. Every logical-room spawn (incl. PushA) is emitted by `data_spawn(rm + "_PRIO", 213, ver, x, y, …)` in `rm_data_init_East_A/West_A/Town_A/MazIs_A/Palc_F.gml` (e.g. `rm_data_init_East_A.gml:1685`) and mirrored by `scripts/extract_spawns.py`. There are **no per-logical-room GM room-editor instances**, hence **no `creation_code` and no `sprite_index` instance override** to capture. Grep of `ZALiA-src/rooms` for `PushA`/`spr_Statue_*` = 0.

**VERDICT:** the Statue_4a/5a/5b/7a/8a instance sprite-overrides **do not exist as data anywhere in this build's inputs** — not in `data_spawn` args (all 21 rows are default), not in room instances (the engine has none for logical rooms), and no runtime code assigns them. The `isVal` check is **defensive/legacy** (variants presumably used in an earlier design or reserved for other quests/rando). In quest 1 every PushA is `spr_Statue_4b` (ver 1/2) or `spr_Statue_4d` (ver 3). No port action needed beyond the ver-based default (which `pushable.gd` can already do). If the extra variants are ever wanted, the source data is simply absent and would have to be re-authored.

---

## Open questions / missing files
- **None blocking.** Every claim above resolves within `extracted/code/` + `ZALiA-src/` + `spawns.json`.
- The NPC_C spell sequences are **runtime-generated** (`generate_spell_sequences`), so there is no static "sequence string" to extract — this is a design fact, not a missing file. A port must either replicate the generator (seeds 32/64/64 + group tables + difficulty count) or freeze a chosen sequence.
- `dialogue.json` lacks `0C_00/01/02*` and `*_Spell_Sequence` keys — an extraction/authoring gap for item 1, not a missing GM source (dialogue text lives in `ZALiA-src/scripts/init_data_dialogue.gml:2735-2790`; note `_str` there is Hylian glyph filler `STR_THUNDER…`, the readable clue is the generated one).

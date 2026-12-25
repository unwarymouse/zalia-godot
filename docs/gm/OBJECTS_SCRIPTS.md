# Object hierarchy & scripts

Areas **2** (object hierarchy) and **6** (scripts) of the
[docs/gm](README.md) set. The full 313-row tree in the appendix is
mechanically generated from `extracted/meta/objects.json`.

---

## §1 Object hierarchy

### 1.1 The family tree (313 objects; indices = engine object ids)

```
GameObject (19)                      the GO root: position/sprite/palette/depth
├─ GameObjectA (20)
│  └─ Lonk (21)                      THE PLAYER (persistent; PLAYER_AI §1)
├─ GameObjectB (22)                  "big" actors: vitals, CS sensors, combat
│  ├─ GOB1 (23)                      ── enemies (32-slot pool dl_gob1)
│  │  └─ Enemy (24)
│  │     ├─ Boss (25)                Horsehead01, Helmethead01, Rebonack01A/B,
│  │     │                           Carock01, Gooma01, Barba01, Thunderbird01,
│  │     │                           ShadowLonk01, Ganon* (+HelmetheadHead01 28)
│  │     └─ ~58 enemy types          Ache01…ZoraA (+ Slog under Aneru01)
│  └─ GOB2 (116)                     ── everything else alive (dl_gob2, unbounded)
│     ├─ Spawner (117)
│     │  ├─ SpawnerHostile (118)     Sp**A emitters
│     │  ├─ SpawnerFriendly (131)    SpNPA
│     │  └─ SpawnerStab (133)        SpStA (statue ambush)
│     ├─ NPC (135)                   NPC_0..NPC_D
│     ├─ Item (151)                  pickups (SAVE_INVENTORY §2.3)
│     ├─ Elevator (195), ElevatorB
│     ├─ ProjectileFriendly (—), ProjectileHostile (229)  21 GOC kinds
│     └─ env objects                 ArenaGate, Barrier*, LoDoA, CrHoA,
│                                    Kakusu*, Burnable…
├─ GameObjectC (228)                 projectile root (dl_goc1 32 / dl_goc2 6)
├─ GameObjectD (252)
│  └─ Platform (253)                 platforms, spike/smasher traps, pushers,
│                                    toggling paths, TorchA, TileSwapper*
├─ GameObjectE (259)
│  └─ Challenge (260)                arena/puzzle controllers
├─ GameObjectF (280)
│  └─ Cutscene (281)                 scripted sequences
└─ GameObjectG (293)                 managers (BurnableMgr, Burnable1, …)
```

Non-GO roots: the engine managers (`obj_start`, `g` 5, `p` 6, `f` 7,
`Input` 4, `Audio` 2, `GameObjectData` 9, `Rando` 10, `GameObjectMgr` 18,
`Surface`, `Overworld` 17), the eight screen objects, HUD, Exit, and dev
tools. Persistent objects (23): ENGINE_SPINE §1.2.

### 1.2 The ancestor protocol

`GameObject_create` branches on `is_ancestor(object_index, N)`
(`gml_Script_GameObject_create.gml`) — these ids are the engine's type
tags:

| id | family | create-time treatment |
|---|---|---|
| 23 | GOB1/enemies | `add_to_update_list_b1` → 32-slot `dl_gob1`; full ⇒ spawn returns −4 |
| 24 | Enemy | draw-offset + depth defaults |
| 25 | Boss | faces the PC; arena init chain (`Boss_init_2*`) |
| 116 | GOB2 | appended to `dl_gob2` (slot reuse of dead entries first) |
| 147/149 | NPC_B/NPC_D | disguise-blocking NPCs |
| 151 | Item | sprite/BIT/TYPE/HOLD from `dm_ITEM`; disguise reset |
| 253 | Platform | `scr_step = scr_update`, no facing/speed init |
| 260 | Challenge | `challenge_id = OBJVER`, stepped after the pools (ENGINE_SPINE §2.4) |

Six lifecycle scripts bind per object name via `dm_go_scr`
(`_ini1/_ini2/_updt/_udp/_draw_/_iend` + `_dstr`, `_rmen_` — 
`gml_Script_GameObject_create_1a.gml`); `scr_step` is the live pointer the
pools call.

### 1.3 go_mgr storage

`dl_gob1` (32, prefilled −4) · `dl_goc1` (32) · `dl_goc2` (6, friendly
projectiles) · `dl_gob2` (unbounded) — `gml_Script_GameObjectMgr_Create.gml`.
Pump order + 4-frame cleanup: ENGINE_SPINE §2.4.

---

## §2 Scripts

### 2.1 Census (mechanical; counting method per README)

**2,066 GML files = 1,901 `gml_Script_*` + 165 `gml_Object_*` event stubs.**
Prefix taxonomy of the 1,901:

| category | count |
|---|---|
| per-enemy AI (+ misc unprefixed) | 615 |
| world objects (NPC/Item/Elevator/platforms/traps/exits) | 247 |
| engine/update helpers (g_*, update_*, set_/get_*, view/room/cam) | 221 |
| bosses (Boss_* + 8 named bosses + ArenaGate) | 121 |
| UI/menus | 104 |
| data/init builders (data_*, init_*, rm_data_init_*, GameObjectData) | 95 |
| GameObject framework (GO_/GOB_/GOC_/GameObject*/go_spawn) | 78 |
| randomizer | 78 |
| presentation/palette | 58 |
| cutscenes | 57 |
| challenges | 54 |
| dev/debug/boot | 46 |
| player (PC_*) | 41 |
| spawners | 34 |
| overworld | 24 |
| audio | 13 |
| input | 11 |
| save/load | 4 |

### 2.2 Naming conventions

- `<Name>_init2` / `_update` / `_udp` / `_draw`: the per-object lifecycle
  roles (config / brain / pose-select / layered draw) — PLAYER_AI §2.1.
- `_1/_1a/_1b/_1c/_2/_2a…` suffixes: sequential sub-passes of one logical
  routine (e.g. the `g_Room_Start` chain, `PC_update_*` — ENGINE_SPINE §1.4,
  PLAYER_AI §1.2/1.3). The letters are call-order within the number.
- `data_*` scripts are pure registry writers run once at boot;
  `init_vars_*` are per-instance field initializers.
- `_Old1`-suffixed scripts are dead prior versions kept in the project.
- Script indices (as stored in `dm_go_scr` bindings) resolve to names via
  `extracted/meta/scripts_index.json`.

### 2.3 Appendix — the 313-object table (generated)

Legend: **P** = persistent; events use GM type+subtype (`Step1` = Begin
Step, `Other4` = Room Start, `Other3` = Game End, `Other5` = Room End,
`Draw64/73/74/75` = GUI draws).

<!-- BEGIN GENERATED OBJECT TABLE (from extracted/meta/objects.json) -->
| idx | object (indent = depth) | pers | events |
|---|---|---|---|
| 0 | obj_start |  | Create0,Step1 |
| 1 | obj_view_init | P | - |
| 2 | Audio | P | Create0,Other3,Other4 |
| 3 | Sound | P | - |
| 4 | Input | P | Create0,Other3,Other4,Other75 |
| 5 | g | P | Create0,Draw0,Other3,Other4,Other5,Step1 |
| 6 | p | P | Create0,Draw0,Other3,Other4,Other5 |
| 7 | f | P | Create0,Other3 |
| 8 | RoomData |  | Create0 |
| 9 | GameObjectData |  | Create0 |
| 10 | Rando |  | Create0,Destroy0 |
| 11 | DeathScreen |  | Create0,Draw0,Step1 |
| 12 | NextLifeScreen |  | Create0,Draw0,Step1 |
| 13 | GameOverScreen |  | Create0,Draw0,Step1 |
| 14 | ContinueSaveScreen |  | Create0,Draw0,Other5,Step1 |
| 15 | FileSelect | P | Create0,Destroy0,Draw0,Other3,Other4,Other5,Step1 |
| 16 | TitleScreen |  | Create0,Draw0,Other5 |
| 17 | Overworld | P | Create0,Draw0,Other3,Other4 |
| 18 | GameObjectMgr | P | Create0,Other3 |
| 19 | GameObject |  | Destroy0,Draw0,Other3,Other5 |
| 20 | &nbsp;&nbsp;GameObjectA |  | - |
| 21 | &nbsp;&nbsp;&nbsp;&nbsp;Lonk | P | - |
| 22 | &nbsp;&nbsp;GameObjectB |  | Draw0 |
| 23 | &nbsp;&nbsp;&nbsp;&nbsp;GOB1 |  | - |
| 24 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Enemy |  | - |
| 25 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Boss |  | Draw0 |
| 26 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Horsehead01 |  | - |
| 27 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Helmethead01 |  | - |
| 29 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Rebonack01A |  | - |
| 30 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Rebonack01B |  | - |
| 31 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Carock01 |  | - |
| 32 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Gooma01 |  | - |
| 33 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Barba01 |  | - |
| 34 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Thunderbird01 |  | - |
| 35 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;ShadowLonk01 |  | - |
| 36 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Ganon |  | - |
| 37 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Ganon1 |  | - |
| 38 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Ganon2 |  | - |
| 39 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Ganon3 |  | - |
| 28 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;HelmetheadHead01 |  | Create0 |
| 40 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Ache01 |  | Create0 |
| 41 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Aneru01 |  | Create0 |
| 85 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Slog |  | Create0 |
| 42 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Aruroda01 |  | Create0 |
| 43 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Atta01 |  | - |
| 44 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Backwall01 |  | - |
| 45 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Bagin01 |  | - |
| 46 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Bago01 |  | - |
| 47 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Balshot01 |  | - |
| 48 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Blaze01 |  | Create0 |
| 49 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Boggnipp01 |  | - |
| 50 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Boon01 |  | Create0 |
| 51 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Bot |  | - |
| 52 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Bot_A |  | - |
| 53 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Bot_B |  | - |
| 54 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;BoBoA |  | Create0 |
| 55 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;BubbA |  | Create0 |
| 56 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;CappA |  | - |
| 57 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;DairA |  | Create0 |
| 58 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;DeelA |  | Create0 |
| 59 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;DoomA |  | Create0 |
| 60 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;FokkA |  | Create0 |
| 61 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;FokuA |  | Create0 |
| 62 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;GeldA |  | - |
| 63 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;GlzmA |  | - |
| 64 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;GeruA |  | Create0 |
| 65 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;GeruB |  | Create0 |
| 66 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;GiruA |  | Create0 |
| 67 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;GoriA |  | Create0 |
| 68 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Growkke |  | - |
| 69 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;MoblB |  | - |
| 70 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;GumaA |  | Create0 |
| 71 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;IrKnA |  | - |
| 72 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;LeevA |  | Create0 |
| 73 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;LowdA |  | Create0 |
| 74 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;MagnA |  | - |
| 75 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;MagoA |  | - |
| 76 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Mau_A |  | Create0 |
| 77 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;MegmA |  | Create0 |
| 78 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Moa_A |  | - |
| 79 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Moa_B |  | - |
| 80 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;MoblA |  | Create0 |
| 81 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;MobyA |  | Create0 |
| 82 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Myu_A |  | Create0 |
| 83 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Octorok01 |  | Create0 |
| 84 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Ra__A |  | - |
| 86 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Snaraa |  | - |
| 87 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;StfnA |  | Create0 |
| 88 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;StalA |  | Create0 |
| 89 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Stallakk |  | - |
| 90 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;TektA |  | Create0 |
| 91 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;TonnA |  | - |
| 92 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;TyellManager |  | - |
| 93 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Tyell |  | - |
| 94 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Wheep |  | - |
| 95 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;WizaA |  | Create0 |
| 96 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;WosuA |  | Create0 |
| 97 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;ZoraA |  | Create0 |
| 98 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Kakusu |  | - |
| 99 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;KakusuA |  | - |
| 100 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;KakusuB |  | - |
| 101 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Kakusu000 |  | - |
| 102 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Kakusu001 |  | - |
| 103 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Kakusu002 |  | - |
| 104 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Kakusu003 |  | - |
| 105 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Kakusu004 |  | - |
| 106 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Kakusu005 |  | - |
| 107 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Kakusu006 |  | - |
| 108 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Kakusu007 |  | - |
| 109 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Kakusu008 |  | - |
| 110 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Kakusu009 |  | - |
| 111 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Kakusu010 |  | - |
| 112 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Kakusu011 |  | - |
| 113 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Kakusu012 |  | - |
| 114 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Kakusu013 |  | - |
| 115 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Kakusu014 |  | - |
| 116 | &nbsp;&nbsp;&nbsp;&nbsp;GOB2 |  | - |
| 117 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Spawner |  | - |
| 118 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;SpawnerHostile |  | - |
| 119 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Spawner_Boggnipp |  | - |
| 120 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;SpBaA |  | - |
| 121 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;SpPoA |  | - |
| 122 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;SpBuA |  | - |
| 123 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;SpDrA |  | - |
| 124 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;SpGrA |  | - |
| 125 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;SpMaA |  | - |
| 126 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;SpMoA |  | - |
| 127 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;SpRoA |  | - |
| 128 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;SpWoA |  | - |
| 129 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;SpBlA |  | - |
| 130 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Spawner_FallingBlock |  | - |
| 131 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;SpawnerFriendly |  | - |
| 132 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;SpNPA |  | - |
| 133 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;SpawnerStab |  | - |
| 134 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;SpStA |  | - |
| 135 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;NPC |  | - |
| 136 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;NPC_0 |  | - |
| 137 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;NPC_1 |  | - |
| 138 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;NPC_2 |  | - |
| 139 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;NPC_3 |  | - |
| 140 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;NPC_4 |  | - |
| 141 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;NPC_5 |  | - |
| 142 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;NPC_6 |  | - |
| 143 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;NPC_7 |  | - |
| 144 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;NPC_8 |  | - |
| 145 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;NPC_9 |  | - |
| 146 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;NPC_A |  | - |
| 147 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;NPC_B |  | - |
| 148 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;NPC_C |  | - |
| 149 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;NPC_D |  | - |
| 150 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Zelda |  | - |
| 151 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Item |  | - |
| 152 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;ItmA0 |  | - |
| 153 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;ItmA1 |  | - |
| 154 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;ItmA2 |  | - |
| 155 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;ItmA3 |  | - |
| 156 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;ItmA4 |  | - |
| 157 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;ItmA5 |  | - |
| 158 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;ItmA6 |  | - |
| 159 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;ItmA7 |  | - |
| 160 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;ItmA8 |  | - |
| 161 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;ItmA9 |  | - |
| 162 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;ItmAA |  | - |
| 163 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;ItmAB |  | - |
| 164 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;ItmAC |  | - |
| 165 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;ItmAD |  | - |
| 166 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;ItmAE |  | - |
| 167 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;ItmAF |  | - |
| 168 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;ItmK0 |  | - |
| 169 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;ItmK1 |  | - |
| 170 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;ItmK2 |  | - |
| 171 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;ItmK3 |  | - |
| 172 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;ItmK4 |  | - |
| 173 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;ItmK5 |  | - |
| 174 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;ItmK6 |  | - |
| 175 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;ItmK7 |  | - |
| 176 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;ItmK8 |  | - |
| 177 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;ItmK9 |  | - |
| 178 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;ItmKA |  | - |
| 179 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;ItmKB |  | - |
| 180 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;ItmD8 |  | - |
| 181 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;ItmB0 |  | - |
| 182 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;ItmB1 |  | - |
| 183 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;ItmC0 |  | - |
| 184 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;ItmC1 |  | - |
| 185 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;ItmC2 |  | - |
| 186 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;ItmC3 |  | - |
| 187 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;ItmC4 |  | - |
| 188 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;ItmC5 |  | - |
| 189 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;ItmD0 |  | - |
| 190 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;ItmE0 |  | - |
| 191 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;ItmF0 |  | - |
| 192 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;ItmG0 |  | - |
| 193 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;ItmH0 |  | - |
| 194 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;ItmS0 |  | - |
| 195 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Elevator |  | - |
| 196 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;ElevA |  | - |
| 197 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;ElevatorB |  | - |
| 198 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;LoDoA |  | - |
| 199 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;ReFaA |  | - |
| 200 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;CrHoA |  | - |
| 201 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;BarrA |  | - |
| 202 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Barrier2 |  | - |
| 203 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;FaBlA |  | - |
| 204 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;BlckB |  | - |
| 205 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;SpikeTrap |  | - |
| 206 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;SpTrA |  | - |
| 207 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;SpTrB |  | - |
| 208 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;SpTrC |  | - |
| 209 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;SpikeTrapD |  | - |
| 210 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Switch |  | - |
| 211 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;SwchA |  | - |
| 212 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;SwchB |  | - |
| 213 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;PushA |  | - |
| 214 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;PushableRefresher |  | - |
| 215 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Target |  | - |
| 216 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;TargA |  | - |
| 217 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;FiRoA |  | - |
| 218 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Torch |  | - |
| 219 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;TorchA |  | - |
| 220 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;ArenaGate |  | - |
| 221 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;ArenaGateA |  | - |
| 222 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Cucco |  | - |
| 223 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Blooby |  | - |
| 224 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Eyenocc |  | - |
| 225 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;SmasherTrapManager |  | - |
| 226 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;SmasherTrap |  | - |
| 227 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;SmasherTrap01 |  | - |
| 228 | &nbsp;&nbsp;GameObjectC |  | - |
| 229 | &nbsp;&nbsp;&nbsp;&nbsp;ProjectileHostile |  | Draw0 |
| 230 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Axe |  | - |
| 231 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Bolo |  | - |
| 232 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Boomerang |  | - |
| 233 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Bullet1 |  | - |
| 234 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Bullet2 |  | - |
| 235 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Drop |  | - |
| 236 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Fireball1 |  | - |
| 237 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Fireball2 |  | - |
| 238 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Flame1 |  | - |
| 239 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Flame2 |  | - |
| 240 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Mace1 |  | - |
| 241 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Mace2 |  | - |
| 242 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;RisingBubble |  | - |
| 243 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Rock1 |  | - |
| 244 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Rock2 |  | - |
| 245 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Rock3 |  | - |
| 246 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;SoundWave |  | - |
| 247 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Spear |  | - |
| 248 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;SwordBeam |  | - |
| 249 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;BossExplosion |  | - |
| 250 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;SpikeBall1 |  | - |
| 251 | &nbsp;&nbsp;&nbsp;&nbsp;ProjectileFriendly |  | Create0,Draw0 |
| 252 | &nbsp;&nbsp;GameObjectD |  | - |
| 253 | &nbsp;&nbsp;&nbsp;&nbsp;Platform |  | - |
| 254 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;PlatformA |  | - |
| 255 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;PlatformB |  | - |
| 256 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;PlatformCloud |  | - |
| 257 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;PlatformRaft |  | - |
| 258 | &nbsp;&nbsp;&nbsp;&nbsp;BurnableMgr | P | Create0,Draw0,Other3,Other4 |
| 259 | &nbsp;&nbsp;GameObjectE |  | - |
| 260 | &nbsp;&nbsp;&nbsp;&nbsp;Challenge |  | - |
| 261 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Challenge_BlockConfiguration |  | - |
| 262 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Challenge_IntermittentPlatformSequence |  | Draw0 |
| 263 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Challenge_SwitchA |  | - |
| 264 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Challenge_SwitchB |  | - |
| 265 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Challenge_SwitchC |  | - |
| 266 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Challenge_SwitchD |  | - |
| 267 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;MiniGame |  | - |
| 268 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;MnGmA |  | - |
| 269 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;TogglingPathDirection |  | - |
| 270 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;TogglingPathDirectionA |  | - |
| 271 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;TogglingPathDirectionB |  | - |
| 272 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Challenge_DefeatAll |  | - |
| 273 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Challenge_DefeatAllA |  | - |
| 274 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Challenge_LightTorches |  | - |
| 275 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Challenge_LightTorchesA |  | - |
| 276 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Challenge_SpellSequence |  | - |
| 277 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Challenge_SpellSequenceA |  | - |
| 278 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Challenge_PushableMatching1 |  | - |
| 279 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Challenge_Secret01 |  | - |
| 280 | &nbsp;&nbsp;GameObjectF |  | - |
| 281 | &nbsp;&nbsp;&nbsp;&nbsp;Cutscene |  | - |
| 282 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Cutscene_SariaBridge |  | - |
| 283 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Cutscene_MagicalKeyHouse |  | - |
| 284 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Cutscene_EnterFromChimney |  | - |
| 285 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Cutscene_ShadowBoss_1 |  | - |
| 286 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Cutscene_ShadowBoss_2 |  | - |
| 287 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Cutscene_GameEnd_1A |  | - |
| 288 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Cutscene_GameEnd_1B |  | - |
| 289 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Cutscene_MoaiOpenMouth_1 |  | - |
| 290 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Cutscene_MoaiOpenMouth2 |  | - |
| 291 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Cutscene_CreateWaterfall |  | - |
| 292 | &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Cutscene_FloorTrap_1 |  | - |
| 293 | &nbsp;&nbsp;GameObjectG |  | - |
| 294 | Exit |  | Create0,Draw0 |
| 295 | HUD |  | Create0,Draw0,Step0 |
| 296 | Menu |  | Create0 |
| 297 | &nbsp;&nbsp;PauseMenu | P | Create0,Draw0,Other3 |
| 298 | &nbsp;&nbsp;LevelUpMenu | P | Create0,Draw0,Other3 |
| 299 | &nbsp;&nbsp;DialogueWindow | P | Create0,Draw0,Other3 |
| 300 | &nbsp;&nbsp;OptionsMenu | P | Create0,Draw0,Other3 |
| 301 | &nbsp;&nbsp;QuitAppMenu | P | Create0,Draw0 |
| 302 | TileSwapperStart |  | Create0,Draw0,Step2 |
| 303 | TileSwapperEnd |  | Create0,Draw0,Step2 |
| 304 | Dev_StabToCheat | P | Create0,Draw0,Other3,Other4,Other5,Step1 |
| 305 | FrameIndicator | P | Create0,Draw0 |
| 306 | ValDisplay2 |  | Create0,Draw0,Step1 |
| 307 | Tester1 |  | Create0 |
| 308 | PaletteEditor | P | Create0,Draw0,Draw74,Other3,Other4,Step1 |
| 309 | Dev_RmWarper | P | Create0,Draw0,Other3,Other4,Step1 |
| 310 | RandoDebug01 |  | Create0,Other5,Step0 |
| 311 | GraphicsEffectsEditor | P | Create0,Draw64,Other3,Step0 |
| 312 | Surface | P | Create0,Draw0,Draw73,Draw74,Draw75,Other3,Step0 |
<!-- END GENERATED OBJECT TABLE -->

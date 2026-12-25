# ZALiA — Enemy Reference

> **⚠ CORRECTIONS (2026-07-08, enemy-fidelity audit — trust the ledgers in
> `notes/enemy_fidelity/` over this doc where they disagree):**
> 1. The HP/XP columns below are UNRESOLVED table indices for ~15 enemies —
>    the real values go through `dl_HP`/`dl_XP` (`GO_set_prop_values.gml:41-45`).
>    `enemies.json` is now extracted correctly (extract_enemies.py Wave 1).
> 2. `Moa_A` and `Moa_B` are SWAPPED here: GM registers Moa_A→Moa_update
>    (flying eye) and Moa_B→FieryMoa_update.
> 3. Bot does NOT split when hit (no split code in GM).
> 4. Bubble (BubbA) is NOT sword-immune (row SWDa — killable).
> 5. `GeruB` is NOT "Geru sheet 2" — it is **RockGeru** (its own scripts,
>    a wall-hiding rock-thrower; GObjData:2501-2506, hp 1 / xp 50).
> 6. The `GObjData:` line numbers below are stale (e.g. Aneru is at :2180,
>    not :966) — grep `ZALiA-src/scripts/GameObjectData_Create.gml` fresh.

Every enemy in the ZALiA fan-game (GameMaker 1.4 → Godot port), pulled from the
extracted GM spawn tables and stat registry. Each identity is tagged by its
authoritative GM AI script (`IronKnuckle_update` → Iron Knuckle), not guessed;
HP/XP are the GM originals. **47** field enemies · **4** spawner-streamed · **9** bosses.

> Styled/interactive version: `notes/z2_enemy_reference.html`. Palette codes are the
> four real GM color variants (ORG/RED/BLU/PUR); `—` = not individually resolved.

## Reading the sources

Each row cites two GM scripts — the enemy’s behaviour script (its name) and its
row in the master data table. HP/XP resolve through this chain:

1. **Name** — the enemy’s own AI script, `gml_Script_<Name>_update.gml` (Iron Knuckle
   ← `IronKnuckle_update`, Wizzrobe ← `Wizard_update`, BoBo ← `BossBot_update`).
2. **Indices** — authored per enemy in `GameObjectData_Create.gml`:
   `data_go_prop1(id,"Name",spr)` + `data_go_prop2(…,HP_IDX,XP_IDX,…)` at the cited line
   (`GObjData:<line>`).
3. **Resolution** — `GO_set_prop_values.gml:23-26` reads them back:
   `hp = dl_HP[HP_IDX]`, `xp = dl_XP[XP_IDX]`.
4. **Value tables** — `init_data_hp.gml` (40-step HP list) and `init_data_xp.gml`
   (37-step XP list) hold the numbers.

Some enemies also set `HP_IDX` directly in their own `<Name>_init2.gml` — Octorok `:35`,
Myu `:15`, Bot `:71+`, Bubble `:83`, Ache `:38`, Deeler `:52`; bosses Horsehead `:32`,
Helmethead `:39`, Gooma `:21+`. The 33 stat-registered enemies are mirrored in
`godot/data/enemies.json`; the other 14 are the probe-pinned roster in
`docs/gm/PLAYER_AI.md §2.4`.

## Walkers & crawlers
*ground melee · 9* — Approach on foot and strike in close — the backbone of every field and cave.

| GM object | Enemy | HP | XP | Pal | Source |
|---|---|--:|--:|:--:|---|
| `Aneru01` | Aneru <sub>(red Octorok — reuses Octorok AI)</sub> | 3 | 5 | RED | `Aneru_update` · `GObjData:966` |
| `Myu_A` | Myu <sub>(tiny creeper)</sub> | 2 | 2 | RED | `Myu_update` · `GObjData:1244` |
| `LeevA` | Leever <sub>(burrows, surfaces to charge)</sub> | 4 | 10 | ORG | `Leever_update` · `GObjData:1178` |
| `LowdA` | Lowder <sub>(armored beetle)</sub> | 2 | 2 | ORG | `Lowder_update` · `GObjData:1184` |
| `MegmA` | Megmat <sub>(mole; pops from the ground)</sub> | 2 | 3 | ORG | `Megmat_update` · `GObjData:1207` |
| `WosuA` | Wosu <sub>(wolf-man; fast (spd 24))</sub> | 2 | 2 | PUR | `Wosu_update` · `GObjData:1328` |
| `Stallakk` | Stalfos <sub>(walking skeleton variant)</sub> | 6 | 30 | ORG | `Stallakk_update` · `GObjData:1294` |
| `GiruA` | Girubokku <sub>(port enemy_ground family)</sub> | — | — | ORG | `Girubokku_update` · `GObjData:1145` |
| `Aruroda01` | Aruroda <sub>(heavy mini-boss (32 HP))</sub> | 32 | 150 | BLU | `Aruroda_update` · `GObjData:975` |

## Flyers & floaters
*aerial · 14* — Drift, dive, and swoop — many ignore terrain entirely.

| GM object | Enemy | HP | XP | Pal | Source |
|---|---|--:|--:|:--:|---|
| `Ache01` | Ache <sub>(bat; fireball spit)</sub> | 2 | 3 | BLU | `Ache_update` · `GObjData:959` |
| `Bagin01` | Bagin <sub>(rising-bubble lobber)</sub> | 2 | 2 | RED | `Bagin_update` · `GObjData:989` |
| `Blaze01` | Blaze <sub>(flame mote)</sub> | 1 | 2 | RED | `Blaze_update` · `GObjData:1012` |
| `Boon01` | Boon <sub>(drops rocks)</sub> | 2 | 5 | ORG | `Boon_update` · `GObjData:1031` |
| `DeelA` | Deeler <sub>(ceiling spider; drops on a thread)</sub> | 3 | 5 | RED | `Deeler_update` · `GObjData:1092` |
| `MagnA` | Magnot <sub>(wall-clinger)</sub> | 4 | 10 | PUR | `Magnot_update` · `GObjData:1191` |
| `Moa_B` | Moa <sub>(flying eye)</sub> | 4 | 10 | PUR | `Moa_update` · `GObjData:1212` |
| `Moa_A` | Fiery Moa <sub>(flaming eye variant)</sub> | — | — | ORG | `FieryMoa_update` · `GObjData:1220` |
| `Ra__A` | Ra <sub>(masked drifter)</sub> | 2 | 3 | PUR | `Ra_update` · `GObjData:1258` |
| `Snaraa` | Snaraa <sub>(ZALiA original)</sub> | 4 | 10 | PUR | `Snaraa_update` · `GObjData:1274` |
| `Wheep` | Wheep <sub>(will-o'-wisp)</sub> | 3 | 5 | BLU | `Wheep_update` · `GObjData:1319` |
| `Bot_A` | Bot <sub>(gel; splits when hit)</sub> | 3 | — | RED | `Bot_update` · `GObjData:1041` |
| `BubbA` | Bubble <sub>(sword-immune magic drainer)</sub> | — | — | ORG | `Bubble_update` · `GObjData:1052` |
| `Blooby` | Blooby <sub>(ZALiA original)</sub> | — | — | PUR | `Blooby_update` · `GObjData:1021` |

## Hoppers & jumpers
*leaping · 5* — Close distance in arcs; time your stab for the apex or the landing.

| GM object | Enemy | HP | XP | Pal | Source |
|---|---|--:|--:|:--:|---|
| `Boggnipp01` | Boggnipp <sub>(fast hopper (spd 16))</sub> | 3 | 5 | ORG | `Boggnipp_update` · `GObjData:1026` |
| `StalA` | Stalfos <sub>(hopping skeleton)</sub> | 6 | 30 | BLU | `Stalfos_update` · `GObjData:1287` |
| `TektA` | Tektite <sub>(spider; bullet spit)</sub> | 4 | 10 | BLU | `Tektite_update` · `GObjData:1299` |
| `Tyell` | Tyell <sub>(ZALiA original)</sub> | — | — | ORG | `Tyell_update` · `GObjData:1310` |
| `BoBoA` | BoBo <sub>(boss-bot; 56 HP, no XP)</sub> | 56 | 0 | BLU | `BossBot_update` · `GObjData:1036` |

## Fencers
*sword duel · 10* — The signature Zelda II enemy — a shielded duelist that guards high or low and reads your stance. Attack the opposite line.

| GM object | Enemy | HP | XP | Pal | Source |
|---|---|--:|--:|:--:|---|
| `MoblA` | Moblin <sub>(spear thrusts)</sub> | 8 | 30 | ORG | `Moblin_update` · `GObjData:1225` |
| `GeruA` | Geru <sub>(sheet 1 fencer)</sub> | 8 | 30 | ORG | `Geru_update` · `GObjData:1129` |
| `GeruB` | Geru <sub>(sheet 2 variant)</sub> | 8 | 30 | ORG | `Geru_update` · `GObjData:1129` |
| `GoriA` | Goriya <sub>(boomerang)</sub> | 8 | 30 | ORG | `Goriya_update` · `GObjData:1150` |
| `DairA` | Daira <sub>(axe thrower)</sub> | 10 | 50 | RED | `Daira_update` · `GObjData:1084` |
| `GumaA` | Guma <sub>(bolo)</sub> | 10 | 50 | ORG | `Guma_update` · `GObjData:1164` |
| `DoomA` | Doomknocker <sub>(mace)</sub> | 10 | 70 | BLU | `Doomknocker_update` · `GObjData:1099` |
| `FokuA` | Fokka <sub>(walking; flame)</sub> | 8 | 50 | RED | `Fokkeru_update` · `GObjData:1111` |
| `FokkA` | Fokka <sub>(flying; sword beam)</sub> | 10 | 100 | BLU | `Fokka_update` · `GObjData:1104` |
| `IrKnA` | Iron Knuckle <sub>(duel sentry; RED@2 · BLU@3)</sub> | 16 | 100 | ORG | `IronKnuckle_update` · `GObjData:1169` |

## Casters
*spellcasters · 2* — Teleport and hurl magic — the reason you learn the Reflect spell.

| GM object | Enemy | HP | XP | Pal | Source |
|---|---|--:|--:|:--:|---|
| `MagoA` | Mago <sub>(magician; flame)</sub> | 6 | 50 | RED | `Mago_update` · `GObjData:1196` |
| `WizaA` | Wizzrobe <sub>(teleporter; sound-wave bolt)</sub> | 6 | 50 | PUR | `Wizard_update` · `GObjData:1324` |

## Emplacements & turrets
*rooted · 7* — Fixed or burrowing attackers that hold ground and fire on a cycle.

| GM object | Enemy | HP | XP | Pal | Source |
|---|---|--:|--:|:--:|---|
| `Atta01` | Atta <sub>(wall turret; flame)</sub> | 2 | 2 | ORG | `Atta_update` · `GObjData:980` |
| `ZoraA` | Zora <sub>(river spitter)</sub> | 6 | 30 | BLU | `Zora_update` · `GObjData:1335` |
| `Octorok01` | Octorok <sub>(hop-turret; v2 walks · v3 PUR · EastA 12/20)</sub> | 4 | 10 | RED | `Octorok_update` · `GObjData:1249` |
| `GeldA` | Geldarm <sub>(sand worm; segmented)</sub> | 6 | 15 | ORG | `Geldarm_update` · `GObjData:1117` |
| `GlzmA` | Gellzem <sub>(dripping worm)</sub> | 8 | 25 | RED | `Gellzem_update` · `GObjData:1122` |
| `Balshot01` | Balshot <sub>(ZALiA turret)</sub> | — | — | RED | `Balshot_update` · `GObjData:1003` |
| `Eyenocc` | Eyenocc <sub>(ZALiA original)</sub> | — | — | PUR | `Eyenocc_update` |

## Spawner-streamed
*emitted · 4* — never placed directly; poured in continuously by `Sp**` emitter objects at the screen edge.

| GM object | Enemy | HP | XP | Pal | Source |
|---|---|--:|--:|:--:|---|
| `SpGrA→MoblB` | Grunt <sub>(Moblin marcher streamed from the view edge)</sub> | 2 | 0 | ORG | `Grunt_update` · `GObjData:1234` |
| `SpBaA→Bago01` | Bago <sub>(fish; leaps from the water line)</sub> | 3 | — | BLU | `Bago_update` · `GObjData:996` |
| `SpMoA→MobyA` | Moby <sub>(bird; dives from above)</sub> | 3 | 2 | BLU | `Moby_update` · `GObjData:1239` |
| `SpMaA→Mau_A` | Mau <sub>(bat; zig-zags, v2 teleports)</sub> | — | 5 | PUR | `Mau_update` · `GObjData:1201` |

## Bosses
*guardians · 9* — palace guardians on the shared `Boss_update` chain; a camera lock + closing gates seal each arena. HP scales by quest/phase (omitted).

| Boss | Role | Source |
|---|---|---|
| **Horsehead** | palace guardian — leaping mace | `Horsehead_update` · `GObjData:825` |
| **Helmethead** | dual-shield knight; guards high & low | `Helmethead_update` · `GObjData:829` |
| **Rebonack** | mounted lancer — dismounts to an Iron Knuckle | `RebonackA_update` · `GObjData:833` |
| **Carock** | teleporting wizard behind a barrier | `Carock_update` · `GObjData:845` |
| **Gooma** | flail swinger | `Gooma_update` · `GObjData:850` |
| **Barba** | dragon; rises from the floor | `Barba_update` · `GObjData:855` |
| **Thunderbird** | flaming bird — needs Thunder to wound | `Thunderbird_update` · `GObjData:859` |
| **Shadow Link** | your own mirror; the final duel | `ShadowBoss_update` · `GObjData:863` |
| **Ganon** | 3-phase endgame fight (ZALiA) | `Ganon1_update` · `GObjData:869` |

## Provenance

Generated from the extracted GM sources at `Q:claude_codez2-gm-port`. Chain:
`GameObjectData_Create.gml` (per-enemy rows) → `GO_set_prop_values.gml:23-26` →
`init_data_hp.gml` / `init_data_xp.gml` (value tables); identities from
`<Name>_update.gml`; roster from `godot/data/enemies.json` + `docs/gm/PLAYER_AI.md §2.4`.
ZALiA is built on the classic Zelda II bestiary plus a few originals (Tyell, Snaraa,
Blooby, Eyenocc, Girubokku, Balshot). Bubble is sword-immune; Octorok / Iron Knuckle /
Myu carry per-area palette + stat variants. `GObjData` = `GameObjectData_Create.gml`.

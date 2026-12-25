# QUEST 2 — plan (task #184 research; EXECUTING as task #198, session 36b)

~~User-set (2026-07-16): "just research and come up with a preliminary plan
(will probably check again after playtest)". NO CODE has been written.
Implementation is GATED on a post-playtest user ruling.~~ **UNPARKED by user
2026-07-17 ("Weekend is here… quest 2 / randomizer development") — task #198
executes Q0-Q6.** Leader-researched directly in the GML; every claim cited
file:line. **The Q0 verify-pass results + corrections are at the bottom of
this file — read them; three §-claims above them are amended there.**

STATUS: `[ ]` open · `[~]` coded, unverified · `[x]` verified.

## The headline: quest 2 is a DELTA, not a second game

GM's quest 2 reuses the entire quest-1 world and layers five delta systems
on top. Better still, the port's data pipeline already carries most of the
raw material — the biggest single system (spawn gating) is ALREADY LIVE.

## How GM quest 2 works (the mechanism census)

### 1. Entry = New Game+ at the credits (Cutscene_GameEnd_1B_update.gml:436-476)
At the end-of-credits Triforce screen, **Pause** re-inits the SAME file as
quest 2 (`init_new_save_file(file_num, 2)`, :454) and **carries over**:
`skills` (thrusts), `spells` (all 8 learned), `level_atk/mag/lif`, AND
`Cucco_skills` + `CuccoSpell2_Acquired` (:446-475 — the cucco upgrade
survives into quest 2). Items/containers/keys/progress reset to new-file
defaults. `game_completed_count++`. (**Magic_pressed** at the same screen =
back to title WITHOUT the rollover, :436-441.) `f.quest_num` clamps 1..2 on
load (file_load.gml:22).

### 2. Per-quest ROOM DATA (g_Room_Start.gml:257-263 + :288-344)
`file_data_quest_num` = 2 for `_ROOM_A` rooms when `quest_num > 1` (verify
the exact sub-condition at :258-263 when coding); the tile FILE resolves via
`<scene>_FileName_Quest<NN>` (get_scene_tile_file_name.gml), palettes via
`get_palette_via_file_data(..., file_data_quest_num)` (p_Room_Start:83-111).
**Exactly 7 rooms author a quest-2 alternate tile** (set_rm_data_1a call
census — the only callers):
- PalcB → tile `PalcB_019` (Palc_B.gml:489)
- PalcD → `PalcD_026` (:331), PalcE → `PalcE_026` (:188) + `PalcE_029` (:609)
- PalcF → `PalcF_019` (:556)
- PalcG → `PalcG_065` (:1461 — the room with the obj-32 Arena spawn; the
  quest-2 variant of the ShadowLonk arena area)
- TownA → `TownA_072` (Town_A.gml:1090 — an Old-Kasuto-area house room)
**All 7 alternate tile JSONs are ALREADY EXTRACTED** in
godot/data/rm_tile_data/ ✔ (checked) — they were extracted as tiles, just
never referenced. The port only needs the `_FileName_Quest02` mapping.

### 3. SPAWN gating — ALREADY LIVE in the port
`_Qualified_Quest_Nums01/02` spawn extras (data_spawn.gml:192;
GameObject_create.gml:32 `string_pos(hex_str(quest_num), val)`).
**The port's spawns.json already carries these** (`quest` extras: 56
quest-1-only + 78 quest-2-only rows ✔ counted) **and `spawn_quest_ok`
already filters them** — quest-2 spawns materialize the moment
`Player.quest_num` can be 2. Two sibling gates to port: OW item spawns
(Overworld_Room_Start.gml:112-113, same string_pos idiom) and the
g_Room_Start_2.gml:40 consumer (identify at coding time).

### 4. BOSS quest-2 buffs (per-boss init2/update branches)
`mod_Quest2BossDifficulty` ships **1** (init_mod_control_props.gml:171-172 ✔
last-write-wins). Bosses with `quest_num > 1` branches (implement verbatim
at coding time): Horsehead (init2:8,:30 + update:41), Helmethead (init2:37 +
update:80 behind the mod), **RebonackA (init2:15,:22 + `Proj_USE = quest>1`
:56 — the knight gains a projectile)**, Carock (init2:87), Gooma
(init2:19-40), Barba (init2:111 + update:227/:247 — faster/more Attack3),
ShadowBoss (init2:31). Ganon1/2 track per-quest battle counts
(`_Battle_Count_Quest<NN>`, Ganon1_init1:24).

### 5. Story/UI deltas
- **Zelda is AWAKE in quest 2**: Zelda ver-1 spawns only quest ≥ 2, ver-2
  only quest 1 (Zelda_init2.gml:4 — sleeping vs awake at North Castle);
  the GameEnd room plays `_WakeZelda2` in quest ≥ 2 (Audio_Room_Start:38).
- **Endings differ**: Cutscene_GameEnd_1A:44, GameEnd_1B:481, and the
  ShadowBoss_2 ceremony has ~10 quest-branches (init:23, draw:1,
  update:12/74/94/123/144/154/219/462) — quest 2 alters the reveal/Triforce
  beats. Map at coding time.
- **Pause ITEM tab**: the MASK (512) and BOTTLE (2097152) icons are HIDDEN
  during quest 1 even when owned (PauseMenu_udp.gml:394) — note: the port
  currently shows the MASK icon in quest 1, a small fidelity delta worth
  folding in NOW-ish; AllKey icon repositions by quest (:455).
  PauseMenu_update:18 has one more quest branch (identify at coding).
- **Per-quest progress namespaces**: the defeated-boss registry
  (`_File_Quest<NN>_Defeated_`, get_defeated_dk.gml), the quest timer
  (`_Quest<NN>_Duration`, file_save:63/file_load:23), Ganon battle counts.
  The port's save is one-quest-shaped here — needs the namespace.
- **FileSelect**: the file card resolves palettes per quest
  (get_palette_via_file_data + `g.file_data_quest_num`, g_Create:335) — a
  quest-2 save's card tints differently; `FileSelect_get_file_seed(file,
  quest)` + `_Target_Game_Order` differs by quest (FileSelect_Step.gml:
  137-143 — quest 2 list = [4,4,5,5,8,8,8,3,7,13] vs quest 1
  [2,6,9,9,10,11,11,4,5,8]; identify the consumer at coding — likely the
  boulder/spell-sequence generation lane, some of which the port already
  ports per-save).

## What the port already has (bigger than expected)

- `quest_num` in the save schema (kept as a seam since 2026-07-04).
- `spawn_quest_ok` + the quest extras in spawns.json (§3 — LIVE).
- All 7 quest-2 alternate tile JSONs extracted (§2).
- The cucco carry-over fields (`cucco_skills`/`cucco2`) — session 33.
- `_WakeZelda2` and the GameEnd chain exist; the quest branches are the gap.

## The preliminary phases (sizes are estimates)

- [x] Q0. **Leader verify pass at coding time**: g_Room_Start:258-263 exact
      file_data_quest_num condition; g_Room_Start_2:40 consumer;
      PauseMenu_update:18; the `_Target_Game_Order` consumer; the
      init_new_save_file(2) default-vs-carry exact field list. (S)
      **DONE session 36b — results + corrections appended below.**
- [x] Q1. **Entry lane**: credits-screen Pause → quest-2 rollover on the
      same slot (carry skills/spells/levels/cucco; reset items/containers/
      keys/progress; `game_completed_count`); Magic = title, no rollover;
      FileSelect loads/schedules quest_num from the save (+ the quest-2
      card tint if cheap). (M)
- [x] Q2. **Per-quest room data**: extractor slice emitting the
      `_FileName_Quest02` map (7 rooms) + per-quest palette file rows;
      main.gd scene build picks the quest-2 tile when quest_num == 2
      (diff-gated regen — additions only). (M)
- [x] Q3. **Spawn-gate siblings**: Player.quest_num threaded (replaces the
      constant); OW item spawn quest filter; the g_Room_Start_2 consumer.
      The main spawn filter needs NOTHING (already live). (S)
- [x] Q4. **Boss buffs**: the 7 boss quest-branches verbatim (+ Rebonack
      Proj_USE; mod_Quest2BossDifficulty=1 Helmethead arm; Ganon per-quest
      battle counts). (M)
- [x] Q5. **Story/UI deltas**: Zelda ver swap + _WakeZelda2; the
      GameEnd/ShadowBoss_2 quest branches; pause MASK/BOTTLE icon gating +
      AllKey position; per-quest defeated/timer namespaces in the save. (M-L)
- [x] Q6. **Verify**: q2_ probe pins (rollover carry list, tile-file pick,
      spawn filter both ways, boss init deltas, pause gating); a quest-2
      boot soak (`--quest2` flag) + palace tile-swap soaks + the full
      suite + export + docs. (M)

**ALL PHASES Q0-Q6 SHIPPED (task #198, session 36b, 2026-07-17).** Suite
7/7 zero SCRIPT ERROR; 6 soaks clean (2 quest-1 regressions + PalcB_016/
WestA_000/PalcD_025 under --quest2 + the WestA_000 q1 regression); build
re-exported. Conscious gaps -> DEFERRED.md "Quest-2 residue (#198)"
(SB2 reveal cinematic + BOTTLE grant, Barba Attack3, Gooma v2 palette,
q1-duration residue, Target_Game_Order list, Zelda re-talk). The A/B
visual digest is task #202 (re-queued behind the randomizer, parked on the editor reopen). User gate: the eyeball/playtest list in the
session-36b handoff.

Rough total: comparable to the Halloween batch (one solid session, maybe
two with the ending-cinematic branches).

## Open questions (park for the ruling)

1. Does the user want the quest-2 unlock STRICT (only via credits Pause,
   GM-exact) or also a debug/OTHER-row shortcut? (GM's only other path is
   dev_start_pc_with — a dev script.)
2. ~~The pause-menu MASK-icon hiding in quest 1~~ **RESOLVED early — shipped
   in the R6 smalls batch (2026-07-16, SMALLS_R6_PLAN P6):
   PauseMenu.item_icon_visible gates bits 512/2097152 on quest_num > 1.**
   Q5 keeps only the AllKey reposition note (N/A — port tab layout).
3. Randomizer stays parked — every `f.dm_rando`/seed lookup in the quest-2
   lane keeps the no-op provider (the entry rollover touches rando seeds,
   GameEnd_1B:477-560 — skip that arm entirely).


---

## Q0 VERIFY-PASS RESULTS (task #198, session 36b, 2026-07-17)

Every named unknown resolved by reading the extraction. Three corrections to
the sections above are marked **CORRECTION**.

### The five named verifications

1. **file_data_quest_num condition (g_Room_Start.gml:257-265) — VERIFIED.**
   `file_data_quest_num = 1; if (_ROOM_A && f.quest_num > 1)` and the key
   `_scene_used + "_FileName_Quest02"` exists in `dm_rm` (or `f.dm_rando` —
   no-op for the port) -> `file_data_quest_num = 2`. The actual file name then
   resolves at :344-346 (`_FileName_Quest<hex_str(q)>`, rando-overridable) and
   feeds `db_rm_data_Room_Start`; `get_scene_tile_file_name.gml` is the same
   lookup. Palettes: p_Room_Start.gml:83-91 keys `dm_scene_palette` by the
   RESOLVED FILE name (`_dk + "_BGR"`) — **the port loads palettes from the
   tile JSON itself (Palette.scene_table), so the 7 alternate files bring
   their palettes for free**; no separate palette rows needed (amends Q2's
   "per-quest palette file rows").
2. **g_Room_Start_2.gml:39-41 consumer — IDENTIFIED: the dark-room brightness
   accumulator.** While summing torch `_Brightness` contributions into
   `rm_brightness`, each spawn's `_Qualified_Quest_Nums` extra gates the row:
   `is_undefined(_val) || !is_string(_val) || string_pos(hex_str(f.quest_num),
   _val)`. Port: the brightness lane must apply the same spawn_quest_ok test.
3. **PauseMenu_update.gml:18-45 — IDENTIFIED: per-quest ITEM-tab x-positions.**
   q1 x = 20/36/56/76/93 for NOTE/MIRR/TRPH/MEDI/CHLD; q2 = 17/31/48/65/81
   plus the BOTTLE icon at x=96 (POSITIONING_VER != 3) with a 2-state sprite by
   `f.dm_quests _Bottle01_State`. **N/A — no code owed**: the port's ITEM tab
   draws its own 8-per-row grid (pause_menu.gd:850-856), same ruling as the
   AllKey reposition. The MASK/BOTTLE quest-1 hiding already reads
   `SaveGame.quest_num > 1` (R6 `item_icon_visible`) -> auto-un-hides in q2.
4. **`_Target_Game_Order` consumer — FOUND: MiniGameA_init.gml:46-58** (the
   TargA shooting-gallery minigame peels 2 hex chars per play as the case
   selector; refills from `_Reset`). **The minigame is UNPORTED** (DEFERRED
   "MiniGameA water seat" + "shuffle NOT generated" entries) -> the order
   generation (q2 list [4,4,5,5,8,8,8,3,7,13], FileSelect_Step:137-158)
   **stays parked with the minigame**; recorded here so the list ships with it.
5. **init_new_save_file(file, 2) default-vs-carry — EXACT.**
   `init_new_save_file.gml`: clamp file 1..3 -> `set_save_props_def()` (the
   FULL reset: quest_num=1, deaths, lives=3, levels 1/1/1, xp/spells/skills/
   Cucco_skills/crystals/items/keys/locks/jars/PBags/dolls 0, containers
   default, `dm_explored`/`dm_kakusu`/`dm_challenges`/`dm_quests` CLEARED,
   reen=NEW_FILE, cont_run_town_num=0, game_completed_count=0) -> quest_num =
   arg2 -> `dm_quests _Quest_Started = 0` -> `file_save` ->
   `_Quest02_Duration = 0`. The CARRY lives in the CALLER
   (Cutscene_GameEnd_1B_update.gml:442-476): snapshot **Cucco_skills,
   CuccoSpell2_Acquired, skills, spells, level_atk, level_mag, level_lif** ->
   init -> restore all 7 + `set_saved_value` each + `cont_run_town_num = 0`.
   GM quirk kept verbatim: `f.game_completed_count++` at :453 runs BEFORE the
   reset — **the increment is always wiped** (net 0; the port tracks no such
   counter -> nothing owed). Both exits (:562-573): black-out beat ->
   `goto_title_rm()`. The Magic path (:436-441) does the same common resets
   (stop music, QuestTimer_state=0, spawn_data_set_default) without the
   rollover. The rando arm (:477-560, seeds + `_CanUseStartWithSelections` +
   `Rando_randomize_file`) is skipped whole (no-op provider ruling).

### CORRECTIONS to the sections above

- **CORRECTION (§5 Zelda): the ver polarity was stated BACKWARDS.**
  Zelda_init2.gml:2-9 destroys ver 1 when `quest_num >= 2` and ver 2 when
  `quest_num == 1` => **ver 1 = the quest-1 (sleeping) Zelda; ver 2 = the
  quest-2 (awake) Zelda**. Ver-2 presentation (init2:37-54): sub_state IDLE,
  sprite SPR_POSE1 (533, spr_Zelda_Pose_3a), seats herself at `rm_w_ + 24`,
  MOVES the PC to `rm_w_ - 24` (+ respawn anchors), dialogue "0Z_01_" ver
  "01"; until `_Zelda_Dialogue_State_Quest02` is set -> ver "02" +
  auto `NPC_activate_dialogue()`. Update: the flag latches once her caught
  item is acquired. (Neither gate applies inside the GameEnd1B room.)
- **CORRECTION (open question 1): the "ZELDA" REGISTER name IS a real GM
  quest-2 entry**, not card-cosmetic. FileSelect_register_file.gml:20-30:
  non-rando, `string_pos("ZELDA", name) && string_count(" ", name) ==
  len-5` -> `_QUEST_NUM = 2` -> `init_new_save_file(file, 2)`. (The old
  "only other path is dev_start_pc_with" claim was wrong.) Register also
  writes BOTH quests' file seeds (:33-34). => the port implements BOTH
  GM-exact entries (ZELDA-name + credits-Pause); the "extra shortcut row"
  question to the user survives only as "want a third, non-GM path?".
- **CORRECTION (§2 wording): `_scene_used` in the `_FileName_Quest02` keys is
  the ROOM name** (`"_PalcB_13"` form, set_rm_data_1a arg0), not the
  file-form scene name. The port keys scenes by the quest-1 FILE name, so the
  extractor emits **q1-file -> q2-file** pairs by pairing the 2-arg call
  (quest 1) with the 3-arg call (quest 2) inside the same room block — the 7
  rows: rm_data_init_Palc_B.gml:489 (PalcB_019), Palc_D.gml:331 (PalcD_026),
  Palc_E.gml:188 (PalcE_026) / :609 (PalcE_029), Palc_F.gml:556 (PalcF_019),
  Palc_G.gml:1461 (PalcG_065), Town_A.gml:1090 (TownA_072).

### Boss quest-2 deltas — exact literals (dl_HP/dl_XP = init_data_hp/xp.gml)

dl_HP: [10]=16 [12]=20 [13]=24 [14]=28 [15]=32 [18]=56 [20]=72 [22]=96
[23]=112 [25]=144 [27]=192 [29]=248 [36]=576 · dl_XP: [21]=100 [22]=150
[23]=200 [24]=250 [25]=300 [26]=400 [27]=500 [28]=600 [30]=800

| Boss | GML | Quest 1 (port today) | Quest 2 |
|---|---|---|---|
| Horsehead | init2:8-14,30-43 + update:41-77 | hp 32 / xp 100; rematch (dungeon != 1) hp 56 / xp 150 | HP_IDX=20 -> **72**, XP_IDX 21+2=23 -> **200**; rematch stacks +3/+1 -> **112 / 250**. PLUS the Mace1 ranged attack: proj obj 240 (Mace1) ver 1; IDLE + `abs(x-pc.x) >= 48` (DISTANCE2) + facing + ProjAttack_timer1 elapsed (init 16) -> DRAWBACK(15); at SWING timer==14 if still facing+far -> GOC1 Mace1 at (x+10*dir, yb-22); retimer = 96 +/- irandom(32) + timer, min 80 |
| Helmethead | init2:37-64 + update:80-83 | hp 16 / xp 300 / **atk 6 — PORT DEFECT, see below** | HP_IDX=22 -> **96**, XP_IDX=26 -> **400**, attack_level **6**, + ONE SpDrA (obj 123) ver 1 at a shuffled ceiling column from {CLM-22, CLM-8, CLM+6, CLM+20}*8 (CLM = arena_x>>3), y=CEILING_Y; and (mod_Quest2BossDifficulty=1) Head_spawn_timer += 24 |
| RebonackA | init2:15-26,56-69 | hp 16 / (A pays no XP — B pays 301) | HP_IDX 10+4=14 -> **28**; ver-1 XP_IDX+=2 (A's slot, unpaid — no code owed); **Proj_USE**: obj 239 (Flame2), 1 token, fired mid-charge (update:96-133: token refills each turn; while riding at `abs8b(hspd) > hspd_SWAY(4)` toward _DIR -> Flame2 at (arena_x + DIST1*-_DIR, Proj_YT), DIST1 = arena_x-(arena_xl+8), Proj_YT = ArenaGate DOOR_Y-32 else (rm_row0+13)<<3) |
| Carock | init2:87-91 | hp 16(v1)/20(v2), xp 300 | xp XP_IDX 25+2=27 -> **500** (hp unchanged) |
| Gooma | init2:16-44 | **PORT DEFECT: hp 20** (GM v1 q1 = dl_HP[25] = **144**), xp 300 | v1 HP_IDX=27 -> **192**; v2 = 36 -> **576** (both quests); XP_IDX 25+1=26 -> **400** |
| Barba | init2:111-118 + update:227,247 | hp 192 / xp 600 | HP_IDX 27+2=29 -> **248**, XP_IDX 28+2=30 -> **800**; update: `Attack3_timer += 8` and `Attack3_tokens += 3` when q>=2 |
| ShadowLonk | ShadowBoss_init2:31-39 | battle music `_ShadowBoss01` | battle music `_ShadowBoss02` (only quest branch) |
| Ganon1/2 | Ganon1_init1:5 | port hardcodes `..._Quest01` keys | `Fought/Defeated` datakeys BUILT with `hex_str(f.quest_num)` — thread |

**TWO QUEST-1 FIDELITY DEFECTS found by this pass** (both sit on the exact
lines Q4 edits — fixed with it, flagged for the eyeball list):
1. **Helmethead body attack_level = 6 in quest 1** (boss_helmethead.gd:65-67,
   probe pin probe_enemy_ai:653). GM: the body raise to 6 lives INSIDE the
   `quest_num > 1` branch (init2:43-44 of the 65-line file — the port comment
   cites an ":85" that does not exist in this extraction); quest-1 body tier
   is the data-grid **4**. (update:59-60's `ATTACK_LEVEL = 4` is the FIRED
   projectile inside `with(GOC1_create...)` — that part of the port comment
   is right.) New pin derivation: q1 = 4 (combat.json), q2 = 6 (init2:43).
2. **Gooma hp 20** (boss_gooma.gd:44 `set_vitals(20, 300)`, never overridden;
   no DEFERRED deviation recorded). GM Gooma_init2:16-38 overrides the data
   grid: ver-1 q1 `dl_HP[25]` = **144** (q2 192), ver-2 `dl_HP[36]` = **576**.

### Story/audio corners (Q5 exact keys)

- GameEnd_1A_update:44-50: ending theme = **`_WakeZelda02`** when q>=2 (vs
  `_WakeZelda`). Audio_Room_Start:38: the GameEnd1B ROOM theme swaps
  `_WakeZelda` -> **`_WakeZelda2`** when q>=2 — TWO DISTINCT KEYS, port both
  verbatim against audio_themes.json.
- Cutscene_ShadowBoss_2 quest branches: init:23, draw:1, update:12/74/94/
  123/144/154/219/462 — read + port with the cutscene edit.
- GameEnd_1B:481 (seed XOR) sits inside the skipped rando arm — nothing owed.

### Entry-lane port shape (Q1, verified against the port)

- SaveGame already carries `quest_num` (schema + card + save/load) and
  `register_slot(n, name, quest)`; file_select.gd:423 already registers via
  `quest_for_name` (ZELDA seam). **The gap is READERS**: nothing consumes
  `SaveGame.quest_num` into gameplay. Threading = point the gameplay sites at
  it (no new Player field — SaveGame is the `f.*` analog).
- The credits rollover slots into cutscene_gameend_1b.gd RPLY_1A (:355-368):
  today Pause and SELECT both just reset to title ("quest-2 init PARKED"
  comment). Split: `pause_pressed` -> rollover (carry 7 fields, re-register
  slot as quest 2, reset progress maps, save) -> RSET; `sel_edge` -> RSET
  only. GM's `spawn_data_set_default()` (:441) is a no-op for the port (spawn
  permissions rebuild per room; consumed-state lives in the save being reset).

---

## RESIDUE BATCH (task #205, session 39 — user-pulled 2026-07-17)

STATUS: `[ ]` open · `[~]` coded, unverified · `[x]` verified.

### Ground truth (read pass, session 39, all cited)

**Ledger corrections found during the read pass (no code owed):**
- DEFERRED:125 Horsehead quest-2 mace throw — **ALREADY SHIPPED (#198)**:
  boss_horsehead.gd:134-162 is the full Horsehead_update.gml:41-77 ladder
  (IDLE far-gate + ProjAttack timer, SWING-frame Mace1 at (x+10*dir, yb-22),
  retimer 96 ± irandom(32) + timer floor 80) and :53-56 the HP_IDX=20 ->
  dl_HP[20]=72 / XP_IDX+2 q2 rows. Row ticks with this batch.
- DEFERRED:1395 GameEnd RPLY half — **ALREADY SHIPPED (#198 + #203 R6a)**:
  cutscene_gameend_1b.gd RPLY_1A (:354-370) splits Pause -> SaveGame.
  quest2_rollover() (7-field carry + re-register + rando regen) vs SELECT ->
  reset only. Remaining rider (NEW, post-R6b): GM RPLY also clears the hint
  recorder + scrubs `_Found_Hint` from the `_Rando_Data.txt` sidecar
  (GameEnd_1B_update.gml:486-506) — quest2_rollover predates R6b and keeps
  both. `game_completed_count++` (:453): still no port counter, nothing owed
  in-game (no reader the port surfaces) — recorded, not coded.
- DEFERRED:805 "bottle spawn not in spawns.json" — **STALE**: spawns.json
  tile WestA_000 carries `ItmC5 ver 1 quest 02` at (360,152) (#198 quest
  threading). The Ganon1 ritual gate (boss_ganon1.gd:590) becomes
  player-reachable in quest 2 once S1 below writes `_Bottle01_State`.

**S1. SB2 quest-2 reveal + bottle grant** (Cutscene_ShadowBoss_2, obj 286):
- init:23-41: Blood_COLOR = C_RED3 (p_init:78 BGR 10456 -> **#D82800**),
  Bottle_SPR1 = 513 (**spr_Item_Bottle_8d**, empty), Bottle_SPR2 = 512
  (**spr_Item_Bottle_8c**, filled+cork), BottleTop_SPRITE = 510 (never drawn
  — dead), BottleLiquid_SPR = 515 (**spr_Item_Bottle_8_Liquid_1a_1**),
  Boss_PI = PI_GUI4 (the repurposed hologram slot), Boss_Raise_DIST = 32.
- update:12-17: q2 zeroes Boss/Bottle/Blood can_draw EVERY frame before the
  switch (states re-assert).
- POST_BATTLE1 grey rewrite (:39-45): at Flash_Bgr==1 the Boss_PI slot
  becomes build_pal(C_GRY1, C_GRY4, C_BLK1, C_BLK1) = W/R/B/G
  **[#BCBCBC, #3E3E3E, #010101, #010101]** (p_init:52/55 BGR 12369084/
  4079166) + BackgroundColor_scene = C_BLK1. No quest-1 consumer
  (DEFERRED:1401) — the port builds it as the q2 hologram body material.
- REVEAL_TK tail q2 (:158-173): Boss_x = ARENA_X, Boss_y = pc.y-24,
  Target_y = Boss_y-32, Bottle_x = Boss_x, Bottle_y = pc.y-22, ALL flash
  timers zeroed, `_Cast_Spell`, timer 64 -> FILL_BOTTLE1. (No _GameClear —
  :144-147 is q1-only, already ported.)
- FILL_BOTTLE1 (:239-287): solid once risen 3/4 else blink counter1&1;
  while timer: Boss_pi at _IDX=(timer>>1)&3 -> 0: Boss_PI else
  dg_PI_SEQ[4][_IDX] = **[SPELL_PC1, SPELL_PC2, SPELL_PC1]** (p_init:
  1061-1064 — the spell-flash palettes); after: purple flicker
  (counter1&T && counter1&(T>>1) -> PI_MOB_PUR), T=8 halved to 4 past 3/4
  risen; y-- every counter1&15==0; at target -> timer 32 -> FB2.
- FB2 (:288-308): +bottle drawn, purple T=4; timer out -> `_StrikeEnemy`,
  timer 48 -> FB3.  FB3 (:309-342): while timer Boss_pi cycles (timer>>1)&3
  [Boss_PI, ORG, RED, BLU]; then blood column init (x=Boss_x, yt=Boss_y,
  h=2, yb_MAX=Bottle_y+7) -> FB4.
- FB4 (:343-373): blood yb+2 every counter1&7==0 to MAX; purple T=2; at MAX:
  BottleLiquid_level=1, **`_Bottle01_State` = 1** (f.dm_quests) -> FB5.
- FB5 (:374-392): level++ every counter1&15==0 to >=6 -> timer 32 -> FB6.
  FB6 (:393-406): blood blinks counter1&1; out -> blood off, level 0,
  Bottle_spr = SPR2 -> FB7.
- FB7 (:407-435): body falls (vspd = min(vspd+1,7) every counter1&7==0);
  past viewYB+48 -> bottle to (pc.x, pc.y-23), PC behavior_HOLD_ITEM2
  (**skin col 12**, PC_init:62), music stop + `_GetItem01` jingle,
  timer 192 -> HOLD_BOTTLE.
- HOLD_BOTTLE (:436-460): timer out -> StatRestore hp/mp armed, IDLE,
  pc_lock 0, cutscene 0, view_lock released -> DONE. **NO forced exit** —
  quest 2 releases the player in the room (the game continues; GameEnd is
  Ganon3's EXIT_RM, Ganon3_update:324-346). The port's current q2 path
  through _force_mid_exit is REPLACED by this lane.
- DONE q2 (:226-237): TK repositioned once to (ARENA_X+16, ground-8).
- :462-483 TK block (q2, sub_state > REVEAL_TK): keeper visible, counter
  advances until HOLD_BOTTLE then frozen at 24; "sub_state 2" at DONE.
- draw:8-29: body = draw_pc_skin(Boss_x+4, Boss_y, behavior_DAMAGE, Boss_pi)
  (DAMAGE skin col from dm_skins); blood = spr_1x1_WHT (id 525) stretched,
  tinted Blood_COLOR — port: 1px draw_rects at (Blood_x-1, yt, 1, h-1) +
  (Blood_x, yt, 1, h); liquid = sprite-515 band draw_sprite_part(0,
  16-(lvl+1), 8, lvl) at (Bottle_x-4, Bottle_y+8-(lvl+1)) under pal_swap
  PI_MOB_RED; bottle = draw_sprite_(Bottle_spr) at (Bottle_x, Bottle_y)
  (SpriteMeta origin).
- Port dialect (recorded): the GM room-palette strReplaceAt rewrite of the
  PI_GUI4 slot becomes a per-layer ShaderMaterial on the hologram canvas
  (single consumer in the room); the blood 1x1-sprite stretch becomes
  draw_rect.

**S2. Barba Attacks_VER-3 volley + quest-2 bumps** (Barba_update:173-258):
- Attacks_VER = 3 UNCONDITIONALLY (Barba_init2:21) — the volley is BASE
  behavior; quest 2 only bumps numbers. Tokens: Attack1_Tokens =
  4 + (irandom(2) - 1) (Barba_refresh_Attack1_tokens; BASE 4, VARIENCE 2);
  one token spent per ATTACK emergence (:161-164). GM quirk: `!Attacks_VER
  == 3` (:165) parses (!Attacks_VER)==3 = never true, so the ATTACK-end
  refresh NEVER fires — tokens refresh ONLY at volley exhaustion (:233).
  Ported verbatim as: refresh only after the volley.
- Volley entry (DECEND grounded, :244-253): tokens3 = 8 + 3*(q2)
  + ((HP-hp) div (HP/3))*2, then += irandom(round_(tokens3*0.25));
  timer3 = 64+irandom(64).
- ATTACK3 (:173-238): boss stays hidden; timer3-- to 0; if tokens3:
  tokens3--, shuffle the pit list, pick [0] at 3/4 (irandom(3)!=0) else [1]
  (the _dist1/_dist2 computations are DEAD — computed, never read);
  spawn **Flame2 ver 2** (obj 239, GObjData:1445-1452, atk 5, PI RED) at
  xl = pit_cx-4 + 4*(-dir), yt = Liquid_YT, dir = sign_(pit_cx < pc.x);
  override HSPD1 = (14*dir)&255, VSPD1 = 212, hspd=vspd=0 (== the ver-2
  init defaults, init_Flame2:19-27). Retimer: 16 + **8*(q2)** +
  round_(hp/(HP/3))*2 + irandom(32) (:226-229). Exhausted -> refresh
  tokens, timer = 96 (DURATION3) -> HIDE.
- Flame2 ver 2 (init_Flame2/update_Flame2): Launch_timer 16 — held frozen
  crackling (aud_play_fire(1)/frame), then hspd=HSPD1 vspd=VSPD1 vspd_adj=1
  + aud_play_combo1(19); lands like ver 1 (bounce at vspd $20..$7F -> $F0,
  burn; will_slide = !irandom(9) = 10% pre-rolled at INIT, slide ±$10
  toward the PC 255f else park 48f) EXCEPT no landing crackle re-fire
  (update_Flame2's ver-2 landing case is empty).
- Port shape (recorded): rides boss_barba.gd's simplified FSM (the DEFERRED
  Barba base-model deviations stand) — tokens + the volley state bolt onto
  HIDE/RISE/ATTACK/SINK; pit list = the port's `pits` census; Liquid_YT =
  the port's `lava_y`; projectile = new "flame2v2" kind in projectile.gd
  (flame2v1 + the 16f launch hold + the 10% slide pre-roll).

**S3. Gooma ver-2 recolor** (Gooma_init2:45-50): ver 2 (PalcG_029) =
GO_init_palidx(PI_MOB_RED) + the room RED slot rewritten
build_pal(C_WHT1, C_RED3, C_BLK1, C_BLK1) = W/R/B/G
**[#FCFCFC, #D82800, #010101, #010101]**. Port: a custom ShaderMaterial on
the ver-2 Gooma (the room-slot rewrite has one consumer — recorded dialect).

**S4. Rollover riders** (GameEnd_1B_update:486-506): quest2_rollover()
clears RandoData.hints_recorder + rewrites the slot's `_Rando_Data.txt`
sidecar without its `_Found_Hint` key (file otherwise intact, GM verbatim).
Plus S6's duration stash.

**S5. Zelda ver-2 manual re-talk** (Zelda_update:1-32): ver 2 IS on the NPC
talk system (NPC_update_1/2/3) — talking to her replays the current page
(dialogue_ver "02"; the `_Zelda_Dialogue_State_Quest02` latch never sets on
the authored bare spawn). Zelda_update_talk_sound supplies the talk blip.
Port: ZeldaNPC v2 gains a talk trigger that reopens the 0Z_01_ page-02 text.

**S6. Quest-1 duration residue** (file_save:63 model): GM keeps
`_Quest01_Duration` dormant beside `_Quest02_Duration` after the rollover.
Port: quest2_rollover stashes the pre-reset seconds as save key
`quest_dur_q1` (dormant, no reader — GM-shape); save()/load carry it.

**OUT OF BATCH (assessed, stays parked):** `_Target_Game_Order` q2 list —
its only consumer MiniGameA is 2,855+219+25 lines of unported GML (a whole
shooting-gallery minigame). The DEFERRED:607 row stands; ships with the
minigame if ever ported.

### Execution

- [x] S1 SB2 q2 reveal+bottle lane (SHIPPED session 39): cutscene_
      shadowboss2.gd — Sub enum FILL1..FILL7/HOLD_BOTTLE, per-frame q2 flag
      zeroing, the REVEAL_TK q2 tail (anchors + zeroed flashes + _Cast_Spell
      + timer 64), the full FILL ladder (grey-hologram rise w/ spell-PI
      cycle -> purple flickers T8/4/2 -> the ORG/RED/BLU strobe -> blood
      column -> `_Bottle01_State`=1 -> 6-band fill -> blink-out + cork ->
      body fall -> bottle-to-hands HOLD_ITEM2 col 12 + _GetItem01), the
      RELEASE-in-room DONE (no forced exit; TK re-seated ARENA_X+16 w/
      _hide_tk_npc on re-entry), the :462-483 TK counter block, holo_mat
      (GREY build_pal + mob PIs over the 5-key skin coding), _draw_body/
      _draw_fx (blood draw_rects, 515 band region, 8d/8c RED-baked).
      Asset spr_Item_Bottle_8_Liquid_1a_1_0.png -> assets/items (from the
      sprites_all mirror — the extractor's first-wins registration skips
      items/, noted). HOLD_TRIFORCE reverted to q1-only semantics.
- [x] S2 Barba volley + flame2v2 + q2 bumps (SHIPPED session 39):
      boss_barba.gd ATTACK3 state + attack1_tokens (spend per emergence;
      refresh ONLY at volley exhaustion = the :165 precedence quirk) +
      the GM token/timer formulas incl. the q2 +3/+8 bumps + _gm_round
      banker's; projectile.gd "flame2v2" kind (16f launch hold w/ crackle,
      HSPD1/VSPD1 arm + _BridgeCrumble+_Boomerang = combo1(19), 10% slide
      pre-roll, no landing re-crackle) sharing the flame2v1 landing model.
- [x] S3 Gooma ver-2 recolor (SHIPPED session 39): boss_gooma.gd _v2_mat
      [#FCFCFC,#D82800,#010101,#010101] + an apply_mob_palette override so
      the room-slot semantics survive light sweeps.
- [x] S4+S6 rollover riders (SHIPPED session 39): save_game.gd
      quest2_rollover clears RandoData.hints_recorder + scrubs `_Found_Hint`
      from the sidecar (:486-506) + stashes quest_dur_q1 (persisted,
      hydrated; additive key).
- [x] S5 Zelda v2 re-talk (SHIPPED session 39): zelda.gd in_talk_range/
      talk (greet_text threaded by main's dispatch) + the 64f re-face
      clock; main.gd talk loop accepts ZeldaNPC.
- [x] Verify (session 39): 17 new q5_ pins (4 ui / 8 palace / 5 enemy_ai —
      rollover scrub/duration, the full SB2 q2 ladder drive incl.
      _Bottle01_State + the no-exit release, Zelda gating, Barba
      tokens/volley/exhaustion, flame2v2 launch, Gooma v2 material);
      suite 7/7 ZERO SCRIPT ERROR; 5 soaks clean (PalcF_033 Barba walk-R
      5000f, PalcG_029 q2 Gooma, PalcG_064 q2 SB room, WestA_000 q2
      Zelda/bottle, PalcA_016 vanilla regression); build re-exported
      (2026-07-17 23:18). Ledger ticks in DEFERRED.md (:125/:603/:604/
      :605/:606/:608/:1395/:1401).

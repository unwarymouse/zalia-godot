# RESEARCH: AUDIO pipeline — GM sound model, usage census, gap list, extract_sounds.py design

**Status:** research only, nothing coded. Citations are `extracted\code\gml_Script_*.gml`
(decompiled build — EXTRACTION_FIDELITY_AUDIT.md verified sounds reconcile 1:1 with
`ZALiA-src\`, so extracted line numbers are authoritative; the same scripts exist as
`ZALiA-src\scripts\*.gml`). Port citations are `godot\...`. All counts below were
produced mechanically (census scripts over the full 2,066-file GML corpus, 2026-07-10).

## Size estimate: **M** overall, in three separable slices

- **S — `scripts/extract_sounds.py` + regenerate `audio_themes.json` + copy the 22
  missing files.** Pure data work; the theme registry parse already 90%-exists in
  `extract_music.py` (one regex bug to avoid, §6.1).
- **S/M — `game_audio.gd` keepalive-loop API + the fire-sound service + 2 one-line
  call-site fixes.** The GM "loops" are retrigger keepalives, not stream loops (§1.6)
  — that makes this small.
- **M (optional fidelity, separate decisions) — music-model nuances:** jingles that
  stop/restart room music, one-instance-per-asset SFX restart, `_Intro_CanPlay`
  arming, per-dungeon music (`_Dungeon7`/`_Dungeon8`). Each is an adopt-or-DEFER
  decision (§5.4, §7).

**Out of scope (user decisions already on record):** alt audio sets (Zelda1 / FDS /
Niko / SteelCrescent / Wyng / IsabelleChiming / Castlevania2 / Random — Options
Phase G), randomizer sounds, TownB minigame (§7), Halloween town-music shuffle,
title-screen timing tracks (UI Phase I).

---

## 1. GM SOUND MODEL

### 1.1 The asset space (the FOURTH id space)

GM sound ids are **resource-order integers**, resolved via
`extracted\meta\sounds.json` — a JSON **array** of 498 entries; **array position =
sound id**; each entry `{Name, File, GroupID, Volume, ...}`. Same rule as
scripts/sprites/objects: never resolve by name-guessing or sorting.

- 498 sounds total: **GroupID 1 = music (403), GroupID 2 = SFX (94), plus `snd_0`
  (GroupID 0, empty placeholder)** (`meta/sounds.json`).
- On-disk payload: `extracted\sounds\` — 498 files, **404 .ogg + 94 .wav**, filenames
  exactly match every `sounds.json` `File` field (verified: 0 missing).
- `ZALiA-src\sound\` holds the same 498 assets as `*.sound.gmx` metadata (which
  declares `<audioGroup>`) + payload in `sound\audio\` (339 mp3 / 158 wav / 1 ogg —
  GM compiled mp3→ogg). **Use `extracted\sounds\` as the extractor source**: ogg/wav
  import natively in Godot and are the compiled truth.
- ~340 of the 403 music files are **alt-audio-set variants** (mus_Wyng*, mus_SteelCrescent*,
  mus_NikoTengoku*, mus_IsabelleChiming*, mus_Castlevania2*, mus_ZeldaII_FDS*, ...).
  The `_Default` (NES) set — the only set in port scope — references just **79 unique
  files** (mechanically derived, §5.3). "13% of sounds shipped" overstates the gap:
  the port ships 57/79 of what the Default set can ever play.

### 1.2 The Audio object and the theme registry

A persistent `Audio` manager instance (created in the boot chain,
`gml_Object_Audio_Create_0.gml` → `Audio_Create()`, 4,270 lines) owns one big
string-keyed `dm` ds_map. Everything audio is **theme-keyed**: a *theme* is a string
like `"_Stab"` or `"_Overworld_Standard"`; per *audio set* it maps to a sound asset.

`add_sound_data(sound, vol, theme, set[, intro[, loop]])`
(`gml_Script_add_sound_data.gml`) is the registry builder:

- **Group from name prefix**: `dm["_AudioGroup_" + first-3-chars(name)]`, default 2
  (`add_sound_data.gml:42-43`); the prefix map is `"_AudioGroup_snd"→2`,
  `"_AudioGroup_mus"→1` (`Audio_Create.gml:19-20`). So `snd_*` = SFX group,
  `mus_*` = music group, purely by name.
- Per-sound volume: `dm[name+"_Volume"] = vol` (clamped 0–1, `add_sound_data.gml:6,45`).
- Theme→asset: `dm[theme+set] = sound` (first write wins, `:48-52`), plus
  `dm[theme+set+"_Body"]`, `dm[theme+set+"_Intro"]`, and — only when the 6th arg is
  passed — `dm[theme+set+"_Loop"]` (`:53-56`). **No call in `Audio_Create` ever passes
  the 6-arg loop form** (grep verified); the only `_Loop` write is
  `mus_Wyng1_Credits → 0` (`Audio_Create.gml:2868-2874`, alt set). Loop behavior in
  the Default set comes ONLY from the play call's loop argument.
- Intro bookkeeping: `dm[body_name+"_Intro"] = intro`, `dm[intro_name+"_Body"] = body`,
  `dm[theme+"_Intro_CanPlay"] = 1` (`:61-77`).
- Theme/track counting keys (`_Theme_Count`, `theme+"_Track"+hex_str(n)`, `_Unique_Track...`)
  power the RANDOM sets and the Options audio browser (`:90-156`) — out of scope.

**Registry census** (mechanical parse of `Audio_Create`): **90 themes declared, 87
with a `_Default`-set row.** The 3 without: `_Jingle01` (declared then immediately
overwritten — dead, `Audio_Create.gml:452-453`), `_ThunderBird` (alt-set rows only,
`:1731-1762` — on the Default set it resolves to nothing and the boss-music ladder
falls back to `_Boss01`, see §1.5), `_FileSelect` (default row behind
`asset_get_index("mus_Broomietunes_FileSelect01")`, `:2033-2039`).

**Parser trap:** the FIRST theme is declared `var _theme = "_GannonLaugh";`
(`Audio_Create.gml:139`) — every later one is plain `_theme = "..."`. A regex without
`(?:var )?` silently drops `_GannonLaugh` from the registry. `extract_music.py:42`
has exactly this bug (harmless there, since no room plays `_GannonLaugh`, but it must
not be copied into the new extractor). Other builder idioms the parse must handle:
`_theme = _town_name;` (town themes), `_theme = "_Dungeon" + hex_str(++_a);` with
`_a = 0` resets, `_theme = "_Battle" + hex_str(_i);`.

### 1.3 `aud_play_sound` — the single play gate

`aud_play_sound(sound[, priority=255[, loop=0[, volume=-1[, theme]]]])`
(`gml_Script_aud_play_sound.gml:1-55`):

1. `-1` in priority/loop/volume slots means "use default" (`:4-19`). Volume default =
   the registered `dm[name+"_Volume"]`, else 1; always clamped 0–1.
2. **Music-group sounds** (`sound_is_audio_group(track, 1)` — a one-liner reading the
   `_AudioGroup` key, `gml_Script_sound_is_audio_group.gml:1`):
   `audio_group_stop_all(1)` — playing ANY music stops ALL music — then plays and
   records `mus_rm_inst`, plus `dm_music_inst` bookkeeping (`:25-44`). The
   interrupted-track memo (`:27-30`) only fires for `_SceneMusicThemeException02`
   assets, which are **all alt-set tracks** (Wyng + Castlevania2 ids 191-199,
   `Audio_Create.gml:3900-4020`) — the resume-at-position feature never applies to
   the Default set.
3. **SFX-group sounds**: `audio_stop_sound(asset)` then `audio_play_sound(...)`
   (`:45-49`) — **one instance per asset; a replay RESTARTS the sound**, never
   overlaps itself.
4. Gain applied per-instance (`:50-53`); on top of that sit the group gains:
   `mus_vol`/`snd_vol` sliders 0–10, default `Volume_DEFAULT = 5` →
   `audio_group_set_gain(group, vol/10, 0)` (`Audio_Create.gml:131-135`);
   `aud_toggle_snd`/`aud_toggle_mus` mute by zeroing the group gain
   (`gml_Script_aud_toggle_snd.gml`, `aud_toggle_mus.gml`).

### 1.4 Theme resolution

- `get_audio_theme_track(theme)` = `dm[theme + audio_set]` with fallback
  `dm[theme + dl_AUDIO_SETS[0]]` i.e. `theme + "_Default"`
  (`gml_Script_get_audio_theme_track.gml:9-10`); `audio_set = "_Default"` at boot
  (`Audio_Create.gml:130`). RANDOM sets divert to `get_audio_theme_track_random`.
- `get_audio_theme_track_intro(track)` = `dm[name+"_Intro"]`, else the track itself
  (`gml_Script_get_audio_theme_track_intro.gml:1`).
- `get_audio_set_by_theme(theme)` — resolves which set a RANDOM pick landed on
  (`gml_Script_get_audio_set_by_theme.gml`) — alt-set machinery, out of scope.

**Port-relevant simplification: on the Default set,
`get_audio_theme_track(T)` ≡ `dm[T + "_Default"]` — a static table.** That is exactly
what `godot/data/audio_themes.json` mirrors today.

### 1.5 The music engine (room themes, intros, boss music)

Frame spine: `Audio_update()` runs every frame at `g_Step.gml:28`;
`Audio_Room_Start()` on every room entry (`gml_Object_Audio_Other_4.gml`);
`update_low_hp_sound()` inside the gameplay tick (`g_Step_A2.gml:15`).

**`Audio_Room_Start` (`gml_Script_Audio_Room_Start.gml`)** picks `rm_music_theme`:

- Base: `g.dm_rm[rm_name+"_Music"]` — the per-scene theme from `set_rm_data`
  (`:26`), overridable by rando (`:27`).
- Specials: ContinueSave room forces `"_ContinueSave"` (`:28-31`); Bulblin town
  without disguise forces `"_Battle02"` (`:34-37`); quest-2 WakeZelda (`:38-41`);
  overworld area-name → `_Overworld_DeathMountain/MazeIsland/ValleyOfDeath/Dragmire/
  Makarrha/Standard` (`:63-89`); Halloween shuffle (`:93-121`, seasonal, out).
- Body/intro: same theme as before ⇒ music **continues across rooms** (no restart);
  a different body ⇒ `audio_group_stop_all(1)` + `mus_rm_inst = aud_play_sound(0)` —
  **the empty `snd_0` is played as a placeholder** so `mus_rm_inst` exists but
  isn't playing (`:152-164`), and the real start happens next frame in
  `Audio_update_2`. During room transitions `can_play_mus_rm_body = 0` defers it.
- Intro arming: intros play once per "arming"; `_Intro_CanPlay` flags are re-armed
  by LEAVING the area class (e.g. all 8 `_DungeonN` flags re-arm while not in a
  dungeon, all town flags while not in a town — `:173-303`). Net effect: the palace
  intro plays on palace entry, not on every in-palace room change.

**`Audio_update_2` (`gml_Script_Audio_update_2.gml`)** is the sequencer:

- In-file intro+body looping via `name+"_Intro_Length"` / `"_Body_Length"` seconds
  (`:1-18`; the length table `Audio_Create.gml:4020-4100` covers only Wyng assets —
  alt set, ignore).
- **Boss ladder** (`:19-29`): when `can_play_boss_music` and nothing is playing —
  if the Boss has `MusicBattle_BODY` and its intro just finished, loop the body
  (`aud_play_sound(BODY, PRIORITY_TOP, 1, -1, THEME)`); **else fall back to
  `get_audio_theme_track("_Boss01")` looped**. This is how `_ThunderBird` (no
  Default row) gets `_Boss01` music on the Default set.
- **Room music start** (`:30-76`): play intro once (`_Intro_CanPlay`), else body
  with `loop = (asset == mus_rm_body)` — i.e. **intros play un-looped, bodies loop**
  (`:56`). After a music-group jingle (GetItem/LevelUp/...) stopped the room music,
  this same block **restarts the room body from the top** once the jingle ends.

**Boss music** (`gml_Script_Boss_set_MusicBattle_props.gml`,
`Boss_play_battle_music.gml`): each boss init passes a theme string —
`"_Boss01"` for Barba/Carock/Gooma/Helmethead/Horsehead/Rebonack
(`gml_Script_Horsehead_init1.gml:2` et al.), `"_Ganon1"` (`Ganon1_init1.gml:143`),
`"_Ganon2"` (`Ganon2_init1.gml:9`), `"_Ganon3"` (`Ganon3_init1.gml:89`),
`"_ThunderBird"` (`Thunderbird_init2.gml:18`), `"_ShadowBoss01"`/`"_ShadowBoss02"`
by quest (`ShadowBoss_init2.gml:30-39`). `Boss_play_battle_music` plays the intro
un-looped (or the body looped if no intro) at `PRIORITY_TOP` and sets
`can_play_boss_music = 1`.

### 1.6 The "loops" — ALL SFX loops are retrigger KEEPALIVES, not stream loops

Grep-verified: **`loop=1` is passed only for music bodies** (title body, boss body,
minigame music, options preview, GameEnd cutscenes — 10 sites total). Every
continuous SFX in the game is a *keepalive* pattern instead:

| Loop | Pattern | Source |
|---|---|---|
| **Fire crackle** (torches, fire projectiles, burnables) | Callers set a request flag EVERY frame: `aud_play_fire(flag[, vol])` writes `dl_snd_fire[1]=1, [2]=vol` (`gml_Script_aud_play_fire.gml`). `Audio_update_1:9-33` services it: if requested and (current crackle not playing OR refractory expired) → reload refractory from slot 4 (**7 frames**) and play a RANDOM one of `SND_FIRE_1A..D` (ids 46-49, `snd_Fire_1a..1d.wav`, `Audio_Create.gml:497-515`, `SND_FIRE_VER = 1`); if NOT requested this frame → `audio_stop_sound` the crackle. `dl_snd_fire` layout: [0]=current asset, [1]=request flag, [2]=vol override, [3]=refractory counter, [4]=7, [5..8]=the 4 crackles. | callers: `TorchA_update.gml:55,64`, `update_Fireball1/2.gml:3`, `update_Flame1.gml:3`, `update_Flame2.gml:6,22`, `spawn_pc_proj.gml:113`, `update_pc_proj.gml:36`, `BurnableMgr_update_1a.gml:36`, `Pushable_update.gml:166` |
| **Boomerang whirl** | On odd `counter1` frames while flying: `if (!audio_is_playing(track("_Boomerang"))) aud_play_sound(...)` (`gml_Script_update_Boomerang.gml:4-9`). Stops by ceasing to retrigger (tail plays out). | PC + Goriya boomerangs |
| **Fairy flight** | `aud_play_fairy1()` = same not-playing-then-play keepalive on `_FairyFly` (`gml_Script_aud_play_fairy1.gml`). | fairy-spell form (`PC_update_1.gml:427`), rescue-fairy flight (`PC_update_1.gml:21`), Zelda's talk beeps on odd non-space chars (`Zelda_update_talk_sound.gml:10`) |
| **Low-HP beep** | `update_low_hp_sound()` per gameplay frame: while `f.hp < LowHPSound_HP_AMT (=32)`, keepalive `_LowHPBeep`; after `PLAY_LIMIT1 (=8)` plays, `mod_LOW_HP_SOUND (=1, init_mod_control_props.gml:23)` thins it to one burst per 128 frames (`gml_Script_update_low_hp_sound.gml`, constants `Audio_Create.gml:2911-2914`). | `g_Step_A2.gml:15` |

**Consequence for the port:** `game_audio.gd` does NOT need looping streams for SFX —
it needs (a) an `is_playing`-style keepalive API and (b) a small per-frame fire
service (§6.3). The music player already loops bodies.

### 1.7 `aud_play_combo1` — canned multi-sound chords

`gml_Script_aud_play_combo1.gml` defines 23 cases (0-22), each 2-4 theme plays,
some with raw ids/volumes. **Cases actually called** (whole-corpus grep):

| Case | Sounds | Callers |
|---|---|---|
| 2 | `_BridgeCrumble` + `_CursorSpellMenu` | `ArenaGateA_update.gml:28` (gate clank — already inlined in port `arena_gate.gd`), `Growkke_update.gml:23` (lose-segment, `LoseSegmentSound_NUM = 2`, `Growkke_init1.gml:2`) |
| 3 | `_BridgeCrumble` + `_ElevatorMove` | `Kakusu001_update.gml:17,77,89`, `Cutscene_CreateWaterfall_update.gml:128` |
| 7 | `_BridgeCrumble` + `_BlockBreak` | `Cutscene_FloorTrap_1_update.gml:33`, `Ganon2_update_battle.gml:52`, `update_Dialogue.gml:657` |
| 11 | `_StrikeEnemy` + `_EnemyDeath` | `Ganon2_update.gml:86` |
| 12 | `_StrikeEnemy` + `_EnemyDeath` + `_Open_LockedDoor` | `Ganon2_update.gml:130`, `Ganon3_update.gml:186` |
| 13 | `_BlockBreak` + `_StrikeEnemy`(0.5) | `Ganon3_update.gml:115` |
| 15 | raw 76 `snd_ZeldaII_BassNote01` + raw 188 `snd_SuperMarioBros3_CanonFiring_2ndPart`(0.7) + `_BlockBreak`(0.4) + raw 163 `snd_Z1_Step_1a` | `Ganon1_update_battle.gml:111,196`, `SmasherTrap01_update_ATTACK.gml:216` |
| 16 | raw 45 `snd_Boomerang_1a` + raw 42 `snd_Strike_Enemy_1a` | `cast_spell.gml:73` (spell-cast chord; port plays only `_Cast_Spell` — see §5.2) |
| 17 | `snd_ZeldaII_FDS_EncounterEnter`(0.6, asset_get_index) + raw 159 `snd_Z1_Secret` | `d_l0__oo__0l_b.gml:19,47` (easter egg: hold Up 256f in one dialogue — cosmetic) |
| 18 | `snd_ZeldaII_FDS_Flute`(0.6) + raw 75 `snd_Flute_Item_1a` | `d_l0__oo__0l_b.gml:23,51` |
| 19 | `_BridgeCrumble` + `_Boomerang` | `SmasherTrap01_update.gml:15`, `update_Flame2.gml:12` |

Cases 0,1,4,5,6,8,9,10,14,20,21,22 have **no callers** (dead variants). The rando
seed screen calls a variable case (out of scope). Recommendation: keep combos
**inlined at port call sites** (the port already does this for case 2); this table
is the reference.

### 1.8 Everything else that plays sound (constant-resolved sites)

Nearly every per-object `*_SOUND` constant resolves to a theme track at init:
`Kakusu_init.gml:4` (`_Secret`), `Switch_init.gml:7` + `SpikeTrapD_init1.gml:20` +
`OptionsMenu BACK_SOUND1` (`_Stab`), `Challenge_SwitchB_init.gml:55` (`_BlockBreak`),
`Challenge_SwitchC_init.gml:19` (`_ElevatorMove`), `Gellzem_init2.gml:5` (`_HitShield`),
`Barrier2_init2.gml:23-24` (`_Fanfare`), `CrystalHolder_init2.gml:29-30`
(`_PlaceCrystal`), `Ganon3_init1.gml:90-91` (`_GameClear`), `Ganon_init_1.gml:32-33`
(jump = `_WalkWater01`), `init_vars_MiniGame.gml:15-18` / `NPC_B_init.gml:129-132`
(`_Encounter_Enter/_Leave` + `_Minigame01`), `DialogueWindow_Create.gml:124` /
`update_Dialogue.gml:28` (writ sound = `_TypeChar`), `OptionsMenu_Create.gml:41-43`
(`_ChooseChar`/`_Stab`/`_CursorSpellMenu`), `Overworld_Create.gml:141-142`
(`_ChooseChar`/`_CursorFileSelect`), `Overworld_Create.gml:394` (`_Warp_Flute`).
Raw `Audio.*` ids: `SND_BOSS_ROAR = 145 snd_Z1_Boss_Roar_1a` (`Boss_Roar_update.gml:11`,
`Ganon3_update.gml:22`), `SND_STEP_1A = 163 snd_Z1_Step_1a` (`Blooby_update.gml:104`,
`NPC_B_update.gml:179`, `Ganon3_update_battle_1c.gml:32`), `SND_TYPE_CHR2 = 167
snd_Z1_TypeCharacter01` (rando FileSelect only) — all defined
`Audio_Create.gml:491-495`. `Challenge_Secret01_init_1.gml:17` reads the dm key
**`"_Cast_Spell_Default"` directly** (theme+set concatenation — the pattern behind
the port's bad-key bug, §5.2). Dialogue page-advance =
`aud_play_AdvanceDialogue()` = `_WalkWater02` + `_CursorSpellMenu` ×2
(`gml_Script_aud_play_AdvanceDialogue.gml`, called `update_Dialogue.gml:572`).
Encounter transitions: `_Encounter_Enter` entering an OW encounter,
`_Encounter_Leave` leaving a room with encounter types
(`update_change_room.gml:29,36`); falling-scene transition = `_FallScene_Sound` +
music stop (`update_change_room.gml:120-123`). Game over = `_GannonLaugh`
(`GameOverScreen_Create.gml:12`). Item pickups: `_GetItem01` for most items,
`_GetItem02` for maps + heart/magic containers + 1UP dolls (`Item_update_1.gml:1-2,
98-104,145,157,194`), `_StabItem` for keys (`:166`), `_Fairy_Greeting` + fairy logic
(`Item_update.gml:11`). XP tick = `_XPTick` (`update_xp.gml:32`).

---

## 2. USAGE CENSUS

157 GML files contain a sound-play call. Themes reached via
`get_audio_theme_track("...")` literals (count = call sites in the corpus, example =
first caller; **bold = played by a GM system the port has already built**):

| Theme | Sites | Example caller | Port plays it? |
|---|---|---|---|
| **_StrikeEnemy** | 32 | `Barrier2_update.gml:74` | yes |
| **_BlockBreak** | 27 | `Challenge_BlockConfiguration_update.gml:105` | yes |
| **_BridgeCrumble** | 24 | `BlockB_update.gml:51` | yes |
| **_CursorSpellMenu** | 16 | `ContinueSaveScreen_step.gml:39` | yes |
| **_ElevatorMove** | 15 | `Blooby_update.gml:102` | yes |
| **_Stab** | 14 | `Blooby_update.gml:103` | yes |
| **_Cast_Spell** | 13 | `Cutscene_GameEnd_1A_update.gml:97` | yes |
| **_ItemDrop** | 12 | `ContinueSaveScreen_step.gml:50` | yes |
| **_OpenGUI** | 12 | `Dev_RmWarper_Create.gml:2` | yes |
| **_Secret** | 10 | `Challenge_BlockConfiguration_update.gml:123` | yes |
| **_EnemyDeath** | 9 | `ArenaGateA_update.gml:64` | yes |
| **_StrikeSolid** | 8 | `CrystalHolder_update.gml:48` | yes |
| **_HitShield** | 7 | `Fenser_update.gml:26` | yes |
| **_Fanfare** | 7 | `Cutscene_CreateWaterfall_update.gml:150` | yes |
| **_PC_Damage** | 6 | `Backwall_update.gml:135` | yes |
| **_Open_LockedDoor** | 6 | `ArenaGateA_update.gml:63` | yes |
| **_Sword_Beam** | 5 | `Barrier_init2.gml:72` | yes |
| _CursorFileSelect | 5 | `Dev_RmWarper_Create.gml:4` | no (FileSelect/OW pause — deferred UI) |
| **_WalkWater02** | 5 | `Ganon_init_1.gml:33` | **NO — dialogue advance chord (§5.2)** |
| **_Boomerang** | 4 | `aud_play_combo1.gml:89` | **NO — whirl keepalive (§5.2)** |
| **_Boss_Explode** | 4 | `Ganon2_update.gml:91` | yes |
| _ChooseChar | 4 | `GraphicsEffectsEditor_Create.gml:571` | no (menus — deferred UI) |
| **_Encounter_Enter** | 4 | `MiniGameA_init.gml:3` | yes |
| **_Encounter_Leave** | 4 | `MiniGameA_init.gml:4` | **NO (§5.2)** |
| **_TypeChar** | 4 | `DialogueWindow_Create.gml:124` | yes |
| **_Fairy_Greeting** | 3 | `Item_update.gml:11` | yes |
| _GetSpell | 3 | `Dev_StabToCheat_Step.gml:102` | yes |
| **_StabItem** | 3 | `Item_update_1.gml:166` | **NO — key pickup (§5.2)** |
| **_GannonLaugh** | 2 | `GameOverScreen_Create.gml:12` | **calls it, but it NO-OPS (§5.1)** |
| **_FairyFly** | 2 | `aud_play_fairy1.gml:1` | **NO — fairy keepalive (§5.2)** |
| **_LowHPBeep** | 2 | `update_low_hp_sound.gml:21` | **NO (§5.2)** |
| _CursorRegisterName | 2 | `FS_cursor_char_move.gml:43` | no (register-name UI — deferred) |
| **_RaiseBarrier** | 2 | `Barrier_update_1.gml:16` | yes |
| **_WalkWater01** | 2 | `Ganon_init_1.gml:32` | **NO — Ganon jump (§5.2)** |
| **_XPTick** | 2 | `update_xp.gml:32` | yes |
| **_GetItem01** | 2 | `Cutscene_ShadowBoss_2_update.gml:431` | yes |
| _Boss01 | 1 | `Audio_update_2.gml:27` | yes (music.json) |
| _Credits | 1 | `Cutscene_GameEnd_1B_update.gml:207` | no (endgame cutscenes unbuilt) |
| _EliminateFile | 1 | `FileSelect_Eliminate_update.gml:33` | no (deferred UI) |
| **_FallScene_Sound** | 1 | `update_change_room.gml:122` | **NO (§5.2)** |
| **_Flute** | 1 | `Overworld_Step.gml:246` | yes |
| _GameClear | 1 | `Cutscene_ShadowBoss_2_update.gml:146` | no (endgame) |
| _LevelUp | 1 | `update_LevelUp_1a.gml:49` | yes |
| _MagicalKeyHouse | 1 | `Cutscene_MagicalKeyHouse_update.gml:9` | no (cutscene unbuilt) |
| **_PC_Death** | 1 | `PC_update_death.gml:7` | yes |
| _SaveGame | 1 | `update_Dialogue.gml:455` | yes |

Plus themes reached **only through variables/strings** (§1.8):
`_PlaceCrystal` (port: yes), `_Minigame01` (no — scope question §7),
`_Warp_Flute` (no — rando flute-warp path, OUT per RESEARCH_FLUTE_WARP.md),
`_GetItem02` (**NO — maps/containers, §5.2**), boss music themes
`_Ganon1/_Ganon2/_Ganon3/_ShadowBoss01/_ShadowBoss02/_ThunderBird` (**music gaps
§5.2**), and all room-music themes (towns/dungeons/overworld/house/basement/battle/
title/fileselect/continuesave/wakezelda — port covers 18 of them via `music.json`).

Raw-id / `asset_get_index` plays outside combos: title timing pair ids 3/4
(`Audio_update.gml:9,13` — **silent "no_volume" tracks** used as a clock for title
screen sequencing; UI Phase I), `snd_0` placeholder (`Audio_Room_Start.gml:160`),
`Audio.SND_BOSS_ROAR`/`SND_STEP_1A` (§1.8), `59 snd_Sword_Beam_1a`
(`Barrier_update_2.gml:128`).

**Registered-but-never-played themes** (GM-dead; skip): `_ZeldaTalk`, `_SpikeTrap`
(SpikeTrapD actually uses `_Stab`), `_Jingle01`.

---

## 3. ASSET REALITY

| Where | What | Counts |
|---|---|---|
| `extracted\sounds\` | compiled payload, names = `sounds.json` `File` | 498 (404 ogg + 94 wav); 0 missing vs sounds.json |
| `extracted\meta\sounds.json` | **the sound-id space** (array pos = id) | 498 entries; GroupID 1=403 mus, 2=94 snd, 0=1 (`snd_0`) |
| `ZALiA-src\sound\` | `*.sound.gmx` metadata (+`<audioGroup>`) | 498 |
| `ZALiA-src\sound\audio\` | source payload | 498 (339 mp3 / 158 wav / 1 ogg) |
| `godot\assets\sounds\` | port SFX + jingles (SFX pool loads ONLY from here — `game_audio.gd:57`) | 51 files (34 `snd_*.wav` + 17 `mus_*.ogg` jingles) |
| `godot\assets\music\` | room/boss music (`main.gd:548` loads only from here) | 12 files |
| unique shipped | | **57** of 498 (11.4%) — but of the **79** files the `_Default` set can reference, 57 shipped ⇒ **22 missing** (§5.3) |
| `godot\data\audio_themes.json` | theme → {file, vol} for the SFX pool | 59 keys — **hand-maintained; NO script generates it** (grep of `scripts/` confirms; `game_audio.gd:4`'s "from scripts/ audio extraction" comment is aspirational). This is the pipeline hole. |
| `godot\data\music.json` | themes (file/vol/intro) + rooms map | 18 themes, 634 rooms — generated by `scripts/extract_music.py` |

`extract_music.py` (read in full): parses `set_rm_data` 2nd args per scene for the
rooms map (town-name variables handled), parses `Audio_Create` `_Default` rows for
theme files (with the `var _theme` regex bug, §1.2), normalizes `_Battle01→_Battle1`
etc., copies referenced files **copy-if-absent** into `godot/assets/music/`, and
carries a `CODE_TRIGGERED = ["_Boss01", "_Boss_Explode"]` list for themes started by
code rather than room data (`extract_music.py:133-136`). Known conscious
simplification (its docstring): all palaces map to `_Dungeon1` although GM keys
dungeon music off `dungeon_num` (`Audio_Room_Start.gml:58-61`) — so Great Palace
(`_Dungeon7` = `mus_Great_Palace_*`) and Dragmire tower (`_Dungeon8` =
`mus_Broomietunes_DragmireTower`) currently play Palace 1 music (§7).

---

## 4. PORT PLAYER (current state)

**`godot/scripts/game_audio.gd`** (70 lines, read in full) — static SFX pool:
- Lazy `_ensure(host)`: loads `res://data/audio_themes.json` once, builds a pool of
  **8 `AudioStreamPlayer`s** on the host (`:14-26`).
- `play(theme, host=null)`: **silent no-op** when off-tree (headless probes) or when
  the theme key or file is missing (`:47-60`); stream cache; round-robin player pick
  (`:61-66`) — NOTE: overlapping identical SFX are possible (GM restarts instead,
  §1.3); volume = `linear_to_db(clamp(vol, 0.05, 1.0))` (`:68`).
- `pause_all(paused)` sets `stream_paused` on the pool (`:31-34`; driven by
  `main.gd:644` for the DEL engine pause); `set_pitch(scale)` (`:39-42`;
  `main.gd:663`, PgUp/PgDn engine speed).
- **No loop / keepalive / is_playing API of any kind.**

**`godot/services/audio.gd`** — `AudioService` autoload facade: `Svc.audio.play(t)`
→ `GameAudio.play(t, self)` (the service node is the host, so callers don't pass
one). `probe_services.gd:20-31` checks only that the autoload is absent under `-s`,
that `ServiceBoot.install` registers `Svc.audio`, and idempotence — **no
registry-content audio checks exist yet** (§6.5 proposes them).

**Music — `godot/scripts/main.gd`**: one `music_player: AudioStreamPlayer`
(`:239,320-322`, fixed −6 dB); `_play_music(theme)` (`:538-565`) dedupes on the
current theme (music continues across same-theme rooms — matches GM), stops,
resolves `music_db.themes[theme]`, silent no-op when missing, sets `body.loop=true`,
plays `intro` un-looped first with a one-shot `finished` → body chain (matches GM's
intro→body, minus the arming model); scene entries call it with
`music_db.rooms[scene]` fallback `"_Battle1"` (`:510,976,1544`); overworld =
`"_Overworld_Standard"` (`:534`, no per-area variants — §5.2); boss seal =
`_play_music("_Boss01")` (`boss_director.gd:80`); death stops music + `_PC_Death`
(`:781-786` — GM-cited); `resume_room_music()` after gate ceremonies (`:1673-1675`);
pause via `stream_paused` (`:642-643`), pitch (`:661-662`).

**Port play-site census** (all of `GameAudio.play` / `Svc.audio.play` / ui `_sfx`):
**33 distinct theme strings** across ~45 files; top: `_StrikeEnemy`(22),
`_StrikeSolid`(13), `_HitShield`(12).

---

## 5. THE GAP LIST

### 5.1 Port PLAYS it, registry misses it → silent no-op today (bug class)

1. **`_GannonLaugh`** — `ui/death_screen.gd:237` (GameOver phase, correctly cited to
   `GameOverScreen_Create.gml:12`) but the key is absent from `audio_themes.json`
   AND `snd_Laugh_Ganon_1a.wav` (id 38, `Audio_Create.gml:139-141`) is not shipped.
   GameOver is silent. (Already ledgered in DEFERRED.md:392-394.)
2. **`_Cast_Spell_Default`** — `scripts/challenge_secret.gd` (2 sites) copied GM's
   raw dm key (`Challenge_Secret01_init_1.gml:17`, theme+set concatenation) instead
   of the theme name. The port registry keys plain themes ⇒ no-op. Fix: play
   `"_Cast_Spell"` (or have the extractor also emit `<theme>_Default` alias keys —
   not recommended; fix the call site).

### 5.2 GM plays it in a PORTED system, port never plays it (behavior gaps)

Mechanism gaps (need `game_audio.gd` API, §6.3):
1. **Fire crackle keepalive** — torches (incl. dark-room candle mechanics already
   shipped), Fireball1/2, Flame1/2, PC fire projectile, burnables (§1.6 callers).
   Files `snd_Fire_1a-d.wav` not shipped. Also flagged by
   `notes/LIGHTING_DARK_ROOMS_PLAN.md` Phase 2 ("fire SFX loop 20f") and
   DEFERRED.md:216.
2. **Boomerang whirl keepalive** — `update_Boomerang.gml:4-9`; port has Goriya
   throwers; entry `_Boomerang` exists in audio_themes.json + file shipped —
   only the keepalive call is missing. (DEFERRED.md:53.)
3. **Fairy-fly keepalive** — fairy spell form + rescue-fairy (both PORTED player
   states) + Zelda talk. Entry `_FairyFly` exists (→ `snd_Item_Drop_1a.wav`, the
   GM-correct default, `Audio_Create.gml:458`).
4. **Low-HP beep service** — `update_low_hp_sound` (constants §1.6). Entry
   `_LowHPBeep` exists, file shipped; needs the per-frame service + counters.

One-shot triggers simply not wired (entries/files mostly already shipped):
5. **`_Encounter_Leave`** when leaving an encounter room (`update_change_room.gml:36`)
   — port plays only `_Encounter_Enter` (`main.gd:1289`).
6. **Dialogue page-advance chord** `aud_play_AdvanceDialogue` (= `_WalkWater02` +
   `_CursorSpellMenu`×2, `update_Dialogue.gml:572`) — port dialogue advances silently
   (`dialogue_box.gd` has only `_OpenGUI`/`_TypeChar`).
7. **`_StabItem`** on key pickup (`Item_update_1.gml:166`).
8. **`_GetItem02`** for maps + heart/magic containers + 1UP dolls
   (`Item_update_1.gml:98-104,145,157,194`) — port plays `_GetItem01` for everything
   (`item_pickup.gd:122`); file `mus_GetItem02.ogg` already shipped.
9. **Spell-cast chord** — GM `cast_spell.gml:73` = combo 16 (raw `snd_Boomerang_1a`
   + `snd_Strike_Enemy_1a`) ON TOP of the `_Cast_Spell` jingle path; port plays only
   `_Cast_Spell` (`main.gd:220,918`). Low priority; verify by ear.
10. **`_FallScene_Sound`** + music stop on falling-scene transitions
    (`update_change_room.gml:120-123`).
11. **Boss roar** — `Boss_Roar_update.gml:11` (`snd_Z1_Boss_Roar_1a`, not shipped);
    also Ganon3. Check which ported bosses spawn Boss_Roar objects before wiring.
12. **Blooby step** (`Blooby_update.gml:102-104` plays `_ElevatorMove`+`_Stab`+
    `SND_STEP_1A` — port `enemy_bumper.gd` plays the first two; raw
    `snd_Z1_Step_1a` missing).
13. **`_GannonLaugh`** (see 5.1).

Music gaps (extend `extract_music.py` CODE_TRIGGERED or the rooms map):
14. **Ganon fight music** — `_Ganon1` (file = `mus_Boss_Battle_1a`, same as
    `_Boss01`), `_Ganon2` (`mus_Shadow_Link_1a`, shipped in assets/sounds),
    `_Ganon3` (`mus_Ganon_Battle1_Intro/Body`, NOT shipped) — port has
    `boss_ganon.gd` but all bosses get `_Boss01`.
15. **ShadowBoss music** — `_ShadowBoss01/02` (`mus_Broomietunes_darklink_Intro/
    Body`, NOT shipped) — port has `boss_shadowlonk.gd`.
16. **`_ThunderBird`** — no Default row; GM Default-set behavior = `_Boss01`
    fallback (§1.5). Port already plays `_Boss01` ⇒ **correct by accident; document,
    don't change.**
17. **`_ContinueSave`** music (`mus_Z1_GameOver_1a`, shipped) at the death
    CONTINUE/SAVE screen (`Audio_Room_Start.gml:28-31`) — port death screen is
    silent after the laugh.
18. **Per-area overworld themes** — GM picks `_Overworld_DeathMountain/MazeIsland/
    ValleyOfDeath/Dragmire/Makarrha` by area name (`Audio_Room_Start.gml:63-89`);
    port hardcodes `_Overworld_Standard` (`main.gd:534`). All variants share the
    same Default files (`mus_Overworld_Intro/Body_1a`) EXCEPT the arming flags ⇒
    zero audible difference on the Default set. Document, don't change (matters
    only for alt sets).
19. **`_Dungeon7`/`_Dungeon8`** (Great Palace / Dragmire tower music) — conscious
    extract_music simplification; needs `dungeon_num` data to fix (§7).

Deferred-UI / endgame (not gaps yet — their systems are unbuilt):
`_ChooseChar`, `_CursorFileSelect`, `_CursorRegisterName`, `_EliminateFile`,
`_Title` (+ silent timing tracks ids 3/4), `_FileSelect`, `_Credits`, `_GameClear`,
`_WakeZelda/2` jingle usage in GameEnd cutscenes, `_MagicalKeyHouse`,
`_Minigame01` (§7), Options volume sliders / audio-set picker (Phase G),
`_Warp_Flute` (rando, OUT).

### 5.3 File-level gap — the 22 files the Default set needs but the port lacks

Mechanically computed (all 87 Default theme rows + intros + the Audio-object raw-id
extras, diffed against shipped assets; the shipped 57 all remain referenced):

| File (in `extracted\sounds\`) | Needed by |
|---|---|
| `snd_Fire_1a.wav` … `snd_Fire_1d.wav` (4) | fire keepalive pool (ids 46-49) |
| `snd_Laugh_Ganon_1a.wav` | `_GannonLaugh` |
| `snd_Z1_Boss_Roar_1a.wav` | `Audio.SND_BOSS_ROAR` |
| `snd_Z1_Step_1a.wav` | `Audio.SND_STEP_1A` + combo 15 |
| `snd_Z1_TypeCharacter01.wav` | `Audio.SND_TYPE_CHR2` (rando UI — copy anyway, trivial) |
| `snd_ZeldaII_BassNote01.wav` | combo 15 (Ganon1 stomp) |
| `snd_SuperMarioBros3_CanonFiring_2ndPart.wav` | combo 15 |
| `snd_Default_Title_Intro_no_volume.wav`, `snd_Default_Title_no_volume.wav` | title timing clock (Phase I) |
| `mus_Ganon_Battle1_Intro.ogg`, `mus_Ganon_Battle1_Body.ogg` | `_Ganon3` |
| `mus_Broomietunes_darklink_Intro.ogg`, `mus_Broomietunes_darklink_Body.ogg` | `_ShadowBoss01/02` |
| `mus_Great_Palace_Intro_1a.ogg`, `mus_Great_Palace_Body_1a.ogg` | `_Dungeon7` |
| `mus_Minigame1_Intro.ogg`, `mus_Minigame1.ogg` | `_Minigame01` (scope §7) |
| `mus_Title_Intro_1a.ogg`, `mus_Title_Body_1a.ogg` | `_Title` (Phase I) |

(`_Dungeon8`'s `mus_Broomietunes_DragmireTower.ogg` is already shipped — it doubles
as `audio_themes.json`'s `_Overworld_Makarrha` entry.)

### 5.4 Semantics divergences (document; adopt selectively)

- **Jingles vs music**: GM music-group jingles (`_GetItem01/02`, `_LevelUp`,
  `_SaveGame`, `_GetSpell`, `_Fanfare`, `_PlaceCrystal`, `_GameClear`) STOP room
  music (group-stop) and the body restarts from the top afterwards
  (`aud_play_sound.gml:31` + `Audio_update_2.gml:30-76`). Port plays them through
  the SFX pool OVER the still-running music. Audibly different; adopting needs a
  `Main` jingle path (stop music → play jingle → restart body on finish).
- **SFX restart**: GM = one instance per asset, replay restarts (§1.3). Port pool
  can overlap the same sound. Rapid-fire sounds (sword, XP tick, cursor) can double
  up.
- **Intro arming** (`_Intro_CanPlay`): GM plays the theme intro once per area entry
  (§1.5); port plays it on every theme CHANGE — close, but e.g. dungeon→house→same
  dungeon replays the intro where GM would not (flags re-arm only via
  title/overworld/non-dungeon transit). Minor.
- **Volume floor**: port clamps volume to ≥0.05 (`game_audio.gd:68`); GM clamps 0–1
  (a 0-vol play is silent). No Default-set row uses 0, so harmless today.
- **Group gain sliders** (`snd_vol`/`mus_vol` /10, toggle keys
  `Audio_update_1.gml:1-8`) — port has fixed −6 dB music, unity SFX. Phase G.

---

## 6. EXTRACTOR DESIGN — `scripts/extract_sounds.py`

Follow `extract_sprites.py` conventions exactly: read-mostly, **copy-if-absent /
never overwrite / never delete**, idempotent re-runs, a printed summary + a gap
report, `main()` guard, `BASE`-relative paths.

### 6.1 Inputs

1. `extracted/meta/sounds.json` — the id space (array pos = id; `File`, `GroupID`).
2. `extracted/code/gml_Script_Audio_Create.gml` — the theme registry. Parse rules
   (extend `extract_music.theme_files()`; do NOT copy its bug):
   - `(?:var )?_theme = "..."` (**the `var` prefix — _GannonLaugh**, §1.2);
   - `_theme = _town_name;` after `(?:var )?_town_name = "..."`;
   - `_theme = "<prefix>" + hex_str(++_a);` with `_a = 0;` resets (dungeons);
   - `_theme = "_Battle" + hex_str(_i);`;
   - Default rows: `add_sound_data(<id>, <vol>, _theme, "_Default"[, <intro-id>])`
     — first row per theme wins (GM first-write-wins, `add_sound_data.gml:49-52`);
   - `_FileSelect`'s guarded default (`add_sound_data(_val, 1, _theme, "_Default")`
     behind `asset_get_index("mus_Broomietunes_FileSelect01")`) — resolve the name
     via sounds.json.
3. A literal EXTRAS table (cited constants, this doc §1.6/§1.7/§1.8): fire ids
   46-49 + refractory 7; `SND_BOSS_ROAR` 145; `SND_STEP_1A` 163; `SND_TYPE_CHR2`
   167; title timing 3/4; combo raw ids 42, 45, 55, 75, 76, 159, 163, 188 (+ the two
   FDS `asset_get_index` layers of combos 17/18 at vol 0.6).
4. Census verification (optional but cheap): grep `extracted/code` for
   `get_audio_theme_track("...")` literals; every hit must resolve in the parsed
   registry — report any that don't (catches future re-extractions drifting).

### 6.2 Outputs

1. **Regenerate `godot/data/audio_themes.json`** (this becomes script-owned, closing
   the hand-maintained hole): every parsed Default theme whose file is **snd-group
   OR is one of the jingle mus-themes the SFX pool plays** — simplest faithful rule:
   emit ALL 87 Default rows as `{theme: {file, vol}}` (superset of today's 59; keys
   the port never plays are harmless — `play()` is a lookup). Keep today's shape
   (`file`, `vol`) so `game_audio.gd` needs no format change; add `"intro"` only if
   the jingle-path decision (§5.4) is adopted.
2. **Copy files copy-if-absent**: audio_themes entries → `godot/assets/sounds/`;
   plus the EXTRAS table files → `godot/assets/sounds/`. (Music themes/rooms stay
   `extract_music.py`-owned → `godot/assets/music/`; keep the two-dir split that
   `game_audio.gd:57` / `main.gd:548` hardcode.)
3. **Extend `extract_music.py`** (small diff, same run): fix the `var _theme` regex;
   add to `CODE_TRIGGERED`: `_Ganon1`, `_Ganon2`, `_Ganon3`, `_ShadowBoss01`,
   `_ShadowBoss02`, `_ContinueSave` (+ `_Title`/`_FileSelect` when Phase I lands).
4. **Gap report** `notes/SOUND_GAP_REPORT.md` (mirror of SPRITE_GAP_REPORT):
   referenced-but-missing-in-extracted (bug class), filled-this-run, and the census
   of extracted sounds the port doesn't reference bucketed OUT-OF-SCOPE (alt-set
   prefixes: `mus_Wyng*`, `mus_SteelCrescent*`, `mus_NikoTengoku*`,
   `mus_IsabelleChiming*`, `mus_Castlevania2*`, `*_FDS_*`, `snd_Niko*`,
   `snd_Wyng*`, rando/dev) vs CANDIDATE.
5. Print the reminder: run `Q:/godot_v4.7/Godot_v4.7-stable_win64_console.exe
   --headless --path godot --import` afterwards so the new wav/ogg get `.import`s.

### 6.3 `game_audio.gd` wiring (the loops)

All additions are behavior-first mirrors of §1.6 — **no stream looping**:

```gdscript
# -- keepalive loops (GM: if (!audio_is_playing(track)) aud_play_sound(track)) --
static var _keep := {}                     # theme -> dedicated AudioStreamPlayer
static func keepalive(theme: String, host: Node = null) -> void:
    # call every frame the loop should be alive; retriggers only when the
    # dedicated player is idle (one instance per theme = GM one-per-asset)
```
Callers: boomerang projectile tick (odd `counter1` frames, `update_Boomerang.gml:4`),
player fairy/rescue states, the low-HP service. No stop() needed — GM lets tails
ring out (§1.6).

```gdscript
# -- fire service (Audio_update_1:9-33) --
static var _fire_req := false
static var _fire_vol := -1.0
static func fire_request(vol := -1.0) -> void: ...   # per-frame, like aud_play_fire
static func fire_tick() -> void:  # main.gd calls once per frame, AFTER entity ticks
    # if requested && (!playing || refractory==0): refractory = 7;
    #   play a random one of snd_Fire_1a..1d;  else if !requested: stop it.
    # then clear the request (GM clears dl_snd_fire[1] every frame)
```
Callers: torch/flame/fireball/burnable ticks → `GameAudio.fire_request()`;
`main.gd` `_physics_process` tail → `GameAudio.fire_tick()`.

```gdscript
# -- low-HP beep (update_low_hp_sound; g_Step_A2:15) --
# main.gd side-scroll tick: if Player.hp < 32: keepalive-with-counters
# (counter1 < 8 free plays, then only when !(counter2 & 127); reset both when hp >= 32)
```

Optional fidelity (decide, then DEFERRED-ledger if declined): one-instance-per-asset
restart in `play()` (scan the pool for a player with the same stream and restart it);
the jingle stop/restart-music path (§5.4).

Call-site fixes bundled with the batch: `challenge_secret.gd` `"_Cast_Spell_Default"`
→ `"_Cast_Spell"`; add `_Encounter_Leave` (room-exit path), `_StabItem` (key pickup),
`_GetItem02` (maps/containers in `item_pickup.gd`), dialogue-advance chord
(`dialogue_box.gd`).

### 6.4 Idempotence / audit properties

- Re-running never changes a byte once converged (copy-if-absent + deterministic
  `json.dump(..., indent=1)` with sorted keys).
- The JSON regeneration is the one intentional overwrite (like
  `extract_items.py` regenerating items.json) — diff-reviewable, and the census
  check (§6.1.4) fails loudly if a used theme lost its file.

### 6.5 Proposed probe pins (probe_services extension, or a small `probe_audio` section)

Derived from GM literals, not port output (per z2-research-methodology):

1. Registry integrity: `audio_themes.json` parses; **every entry's `file` exists**
   under `godot/assets/sounds/` (catches copy failures).
2. `_GannonLaugh` → `snd_Laugh_Ganon_1a.wav`, vol 1.0 (`Audio_Create.gml:139-141`).
3. `_Boomerang` → `snd_Boomerang_1a.wav` (id 45, `:181`); `_FairyFly` →
   `snd_Item_Drop_1a.wav` (id 57, `:458` — the GM-correct oddity).
4. `_Sword_Beam` vol 0.6 + `_StrikeSolid` vol 0.6 (`:171,184` — the only non-1.0
   Default SFX vols; pins the vol column end-to-end).
5. Fire service: 4 crackle files present; refractory literal **7**
   (`Audio_Create.gml:511`); `fire_tick()` with no request stops the player;
   two same-frame `keepalive("_Boomerang")` calls produce ONE playing player.
6. Low-HP literals: threshold 32, free-play limit 8 (`Audio_Create.gml:2911-2914`).
7. `GameAudio.play("_NoSuchTheme")` no-ops without error (the documented headless
   contract, `game_audio.gd:46-54`).
8. `music.json`: `_Boss01` present and its file exists in `assets/music/`
   (pins the boss-seal music path).

---

## 7. OPEN QUESTIONS

1. **Minigame scope** — `_Minigame01` + `_Encounter_*` game sounds ride
   `MiniGameA`/`NPC_B` (the wager games). TownB is OUT; are the TownA game NPCs in?
   If out, drop `mus_Minigame1*` from the copy list (2 files).
2. **Great Palace / Dragmire music** (`_Dungeon7/8`): fixing needs each palace's
   `dungeon_num` (GM: `g.dungeon_num` set per scene; `Audio_Room_Start.gml:60`).
   Which extractor should own a scene→dungeon_num map — extend `extract_music.py`
   rooms parse, or does `scene_view.json` already imply it? **Needs a follow-up
   read of `set_rm_data`/`g_Room_Start` dungeon_num assignment before coding.**
3. **Jingle stop/restart-music semantics** (§5.4) — adopt now, or DEFERRED entry?
   (User-audible: GetItem/LevelUp currently layer over music; GM silences it.)
4. **One-instance-per-asset SFX restart** — adopt in `play()` or ledger the
   divergence?
5. **Boss roar coverage** — which ported bosses spawn `Boss_Roar` GOBs (grep
   `data_spawn`/boss inits) before wiring `SND_BOSS_ROAR`.
6. **`_Intro_CanPlay` arming** — accept the port's per-theme-change intro model
   (simplest), or mirror GM's re-arm flags? Suggest: ledger as conscious
   simplification unless the user notices dungeon-intro replays.
7. **Options Phase G hooks** — extractor could already emit per-set tables
   (`audio_themes.<set>.json`) later; design keeps that possible (the parser sees
   all sets' rows) but emits Default-only now.

---

## Appendix: verification commands

```bash
# id space + files reconcile (expect 498 / 0 missing)
python -c "import json,os;s=json.load(open('extracted/meta/sounds.json'));d=set(os.listdir('extracted/sounds'));print(len(s),sum(1 for e in s if e['File'] not in d))"
# the var-prefixed first theme (the regex trap)
grep -n 'var _theme = ' extracted/code/gml_Script_Audio_Create.gml   # :139 _GannonLaugh
# loop=1 plays are music-only
grep -rn 'aud_play_sound([^;]*' extracted/code | grep ', 1, -1\|, 1);' | grep -v combo
# port no-op keys today
grep -rn '_Cast_Spell_Default\|_GannonLaugh' godot --include=*.gd
```

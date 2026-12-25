# QUEST PROGRESSION PLUMBING — plan of record

**Session 27 (2026-07-09).** Research COMPLETE (3 parallel Opus agents,
leader spot-checks done). **Coding is GATED behind UNPORTED_MECHANICS_PLAN
Phase 7 completion** (user directive). Ground truth lives in:

- `notes/unported_mechanics/RESEARCH_QUEST_ITEMS.md` (the 5 pickups + Bagu-note downstream)
- `notes/unported_mechanics/RESEARCH_QUEST_EVENTS.md` (self-latching exits / Nabooru / containers / SaveGame shape)
- `notes/unported_mechanics/RESEARCH_QUEST_DIALOGUE.md` (update_Dialogue_1a ladder + JSON audit)

Standing rules as ever: GML literals verbatim + cited, probe pins GML-derived,
full suite per wave, eyeball list per batch.

## Research verdicts (what changed vs the DEFERRED premises)

1. **4 of 5 quest items ALREADY WORK end-to-end** (ItmC0-C4 ordinary hold-item
   pickups; bits, placement, pickup ceremony all ported). The "quest-ITEM
   acquisition flows" DEFERRED item was mostly stale. The ONE gap: **Bagu's
   note downstream** — Riverman NPC_9 v2 branch (`update_Dialogue_1a.gml:115-125`
   → `f.dm_quests[_Bridge_Qualified]`) + the `Cutscene_SariaBridge` tile-laying
   cutscene are ABSENT; the port's `_Saria_Bridge` case in `_quest_complete` is
   unreachable dead code (Riverman is NPC_9, not NPC_5).
2. **"Returned Trophy" (ItmC0 v2 / sub_state_NONI) is vestigial** — nothing
   spawns it, nothing sets NONI. DO NOT PORT.
3. **The 3 "quest-open" exits are SELF-LATCHING shortcut doors** — no fee/boss:
   emerging through a closed exit from the far side (`exitName == f.reen`,
   `update_change_room_1a.gml:39`) opens it and latches
   `f.dm_quests[<key>_Open]` forever (`Exit_construct.gml:73-94`, the ONLY
   writer). MidoChurch `_TownA_A01`, FastTravel02 `_TownA_1900`, FastTravel03
   `_WestA_4000` — all present in spawns.json with open:0 today; the port has
   no reen-latch so the Mido church is currently unreachable.
   `_MidoChurch_Open` also despawns the church door-talker NPC_0 ver1
   (`NPC_init2.gml:72-78`).
4. **Nabooru fountain** = kill ALL Tyells in `_EastA_59` →
   `Cutscene_CreateWaterfall_update.gml:182` writes
   `_Nabooru_Quest_Complete` + drops the water-block tiles + raises the
   aquifer. Gates wise-house `_TownA_D00`.
5. **New Kasuto** = `cont_cnt_mp() >= CONT_MAX_MP-1` — 8 of GM's 9 magic
   containers (`quest_is_complete.gml:103`; Container_AMT=32, CONT_MAX=9).
   **PORT DIVERGENCE**: the port models 16 MP/container, cap 128 (8
   containers). Port the SEMANTICS ("all but one container found"), i.e.
   containers-found >= port-max-1, documented as a derived-equivalent literal
   (do NOT relitigate the MP scale here). PLUS the latent bug found by the
   dialogue agent: `npc.gd _quest_complete()` matches `_NewKasuto_Spell` but
   the spawn's real quest_id is `_NewKasuto_Container` — the gate can never
   fire today.
6. **Dialogue data is COMPLETE** — every stateful page key (A/B/C/D/E) the GM
   ladder can pick already exists in dialogue.json (audited). The entire gap
   is npc.gd's page SELECTOR: only wizard-D and master-B are ported; NPC_5
   quest givers never acknowledge (B pages), Riverman always refuses, NPC_9
   talked_to_count vers (≥4/≥7), Error friend, Malo/Talo BOOK chain all
   missing. Full ladder table = RESEARCH_QUEST_DIALOGUE.
7. **SaveGame latent bug (leader-verified)**: `pushables`/`kakusu`/`barriers`/
   `challenges` static maps are NEVER serialized — session-only. Any
   quests map must not repeat this; fix the four existing maps in the same
   slice.

## Coding waves (start ONLY after UNPORTED_MECHANICS Phase 7 is integrated)

### Wave A — foundations (S+S+S, one agent)
- **QP0 SaveGame persistence**: serialize + load `pushables`/`kakusu`/
  `barriers`/`challenges` (bump SAVE_VERSION only if key shapes demand it —
  additive keys don't), and add the new `quests` map (string-key set:
  `_MidoChurch_Open`, `_FastTravel02_Open`, `_FastTravel03_Open`,
  `_Bridge_Qualified`, `_Nabooru_Quest_Complete`, …) with accessor helpers.
- **QP1 self-latching exits**: in main.gd `_travel()` (the arrival hook at
  ~:1470-1483 knows the arrival exit), replicate `Exit_construct:73-94`: if
  the arrival exit is one of the latchable keys and authored open:0 → set
  open + write `quests[<key>_Open]`; `_check_exits`/scene-build honors the
  latch on rebuild. + NPC_0 ver1 church-talker despawn on `_MidoChurch_Open`
  (npc.gd, `NPC_init2.gml:72-78` model). Read Exit_construct fully first for
  the exact key-scoping (which exits participate).
- **QP3 New-Kasuto gate fix**: `_NewKasuto_Spell` → `_NewKasuto_Container`
  quest_id + the derived-equivalent container compare (semantics: all but
  one), both cited (GML literal + the port-divergence note).
**Probes**: SaveGame round-trip (save→wipe→load → all maps restored);
exit-latch (arrive-through → open + persisted); NewKasuto gate at
containers==max-1. probe_services + probe_overworld or probe_ui as fits.
**Soaks**: TownA Mido church walk; save/load cycle.

### Wave B — dialogue ladder + Riverman/bridge (M + M/L, one agent; owns npc.gd)
- **QP4 stateful page selector**: port the `update_Dialogue_1a` ladder as
  npc.gd `_pick_ver()` per the research doc's table — NPC_5 B-on-complete
  (reuses `_quest_complete()`), NPC_8 B-on-ITM_FRY1, NPC_9 ver switch (v2
  Riverman B-on-note, v4/v5/vF `talked_to_count` ≥4/≥7 B/C, v6
  `_ErrorFriend`, vA/B/C `_Malo_State`/`_Talo_State` BOOK chain), keeping the
  shipped wizard-D/master-B picks. `talked_to_count` per-instance;
  quest flags via the Wave-A `quests` map.
- **QP5 Riverman → SariaBridge**: the v2 dialogue branch arms
  `_Bridge_Qualified` (`update_Dialogue_1a.gml:115-125`); port
  `Cutscene_SariaBridge` / `cutscene_build_bridge_1.gml` — the tile-laying
  ceremony across the river (TileWorld writes + pc_lock + cadence, read the
  GML fully; check `mod_BuildBridge_COND` default in
  init_mod_control_props.gml). Persist the built bridge (quests flag +
  scene-build applies tiles).
**Probes**: page picks for 3-4 representative NPCs under state X vs Y
(probe_ui); bridge-flag arm + tile row appears (probe_overworld or palace).
**Soaks**: the Riverman room before/after note; Saria crossing.

### Wave C — Nabooru waterfall (M, one agent; parallel with B — no npc.gd)
- **QP2**: Tyell-clear detector in `_EastA_59` → the CreateWaterfall
  ceremony (`Cutscene_CreateWaterfall_update.gml`: flag write at :182,
  water-block tile drops, aquifer raise — read the full cutscene; port the
  tile mutations via TileWorld + the cadence/sounds; pc_lock if GM locks).
  Persist via the `quests` flag; scene-build applies the post-quest tiles.
**Probes**: all-Tyells-dead → flag + tile delta (probe_palace or enemy_ai
as fits — coordinate file ownership with Wave B).
**Soaks**: EastA_059 kill-all run; Nabooru wise-house door opens after.

## Verification matrix (every wave)
Full 7-probe suite + wave soaks + DEFERRED/plan STATUS updates + user
eyeball list. probe_player detached-launch rule; kill only own PIDs.

## STATUS
- Research: DONE (2026-07-09, session 27)
- Wave A: **DONE (2026-07-10)** — QP0 SaveGame now serializes pushables/kakusu/
  barriers/challenges + a new `quests` set (set_quest/has_quest; Vector2i encoded
  as [x,y], loaded unconditionally like spell_sequences); QP1 self-latching exits
  (main.gd LATCH_EXITS + reen_latch_exit in _travel + open_latched_exits on build +
  the NPC_0 church-door despawn keyed off authored identity since the extractor
  dropped its runtime dialogue key); QP3 New-Kasuto gate fixed to `_NewKasuto_Container`
  with the derived-equivalent container compare `(MP_MAX/16) >= 128/16-1` (=7, port
  16-unit/8-max model of GM's `cont_cnt_mp()>=CONT_MAX_MP-1`). Suite 7/7 green +
  TownA_000 soak clean. Probes: probe_services `qpa_*` round-trip, probe_overworld
  QPA latch/church/New-Kasuto blocks.
- Wave B: **DONE (2026-07-10)** — QP4 `npc.gd _pick_ver()` ports the `update_Dialogue_1a`
  ladder (default "A" `update_Dialogue.gml:182`, final key datakey+ver `:188`): NPC_5→B on
  `_quest_complete()` (added the `_Nabooru_Spell`→`_Nabooru_Quest_Complete` gate for Wave C);
  NPC_8→B on ITM_FRY1/256; NPC_9 v2 Riverman→B on ITM_NOTE/65536 + arms `_Bridge_Qualified`;
  v4/v5 `talked_to_count>=4`; vF ≥4/≥7→B/C +`_Scroblin_Open_Path`; v6 `_ErrorFriend` (written
  by v7); vA/vB/vC BOOK chain via `_Malo_State`/`_Talo_State`; `talked_to_count`++ per talk
  (`NPC_activate_dialogue:23`); wizard-D/master-B unchanged. QP5 `cutscene_saria_bridge.gd`
  (new) ports Cutscene_SariaBridge + cutscene_build_bridge_1: river-gap scan, both-ends build
  1col/8f, PC-lock, `_BridgeCrumble`, planks TSRC $A0 solid-2 / rails $B0 solid-0 across
  TownA_004 cols 56..87 row 25; spawned+driven from an NPC in the bridge room, persisted via
  `_Bridge_Qualified` + rebuilt on scene re-entry. Suite: probe_ui (27 new `qpb_` pins) +
  services/player/enemy_ai/overworld/load_all green. Deferred: Scroblin v8, Talo page-C item
  hand-off, Hylian font flip (DEFERRED.md).
- Wave C: **DONE (2026-07-10)** — QP2 Nabooru waterfall: new `cutscene_waterfall.gd`
  (CutsceneWaterfall) room-keyed onto `_EastA_59` (tile EastA_022) in main.gd
  `_populate_spawns` (extractor drops Cutscene rows). Detector = GM CHECK1 (all Tyells
  dead AND any react_sword/react_proj-vulnerable Enemy dead — MagoA react_sword 255
  blocks; torches/NPCs excluded, they aren't GM `Enemy`); on clear -> `set_quest`
  `_Nabooru_Quest_Complete` (update:182) + pc_lock (update:200) + erase the 27 Block_DEPTH
  cells (BG0202, cols 45-53/rows 14-16, update_1a) + `_BridgeCrumble`/`_ElevatorMove`
  (aud_play_combo1(3)) then DUR2=16 -> `_Fanfare` + ACTV2 waterfall(1row/8f)/aquifer
  (1px/4f, yoff_MAX 20) then pc_lock release (update:324). Persistence: on rebuild with
  the flag, `setup()` erases blocks + raises FG0203 aquifer immediately, no ceremony
  (init_2:17-30). DEFERRED (DEFERRED.md): in-cave LockedDoor (LoDoA), waterfall row grow-in
  DRAW, VISIBLE_00 reveal (BG0403 already drawn). **npc.gd patch NEEDED (Wave B owns it):**
  `_quest_complete()` has no `_Nabooru_Spell` case -> add `"_Nabooru_Spell": return
  SaveGame.has_quest("_Nabooru_Quest_Complete")` (spawn quest_id confirmed
  `_Nabooru_Spell`, TownA_011). Suite 7/7 green (palace 14 new qpc_ + services + enemy_ai +
  player self-exit); EastA_022 soak clean (watcher spawns, no SCRIPT ERROR).

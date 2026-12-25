# RESIDUE R2 — town/NPC niceties (plan of record)

Researched + written 2026-07-10 (session 28 residue sweep, R2 lane). Scope =
every OPEN town/NPC item in DEFERRED.md, per the HANDOFF session-28 next-menu
line ("town/NPC niceties"). File fence for this lane: npc.gd,
town-specific scripts, dialogue_box.gd (only where a nicety genuinely needs
it), this doc. main.gd / player.gd / game_obj.gd / enemy_*.gd / probes are
READ-ONLY — required changes there are reported as exact patches for the
leader.

Standing exclusions honored: TownB, quest 2, cucco, randomizer, Anarkhya,
Ganon/endgame (W7), credits/cutscenes (W8), ENIGMA-the-spell (blocked on W7).

STATUS legend: SHIPPED / ALREADY-CLOSED / OUT-OF-SCOPE / DEFERRED(+reason).

---

## Enumerated ledger (all open town/NPC items found in DEFERRED.md)

| # | DEFERRED.md item (line) | Verdict |
|---|---|---|
| 1 | Bulblin disguise system (:210) | OUT-OF-SCOPE (TownB) — see §1 |
| 2 | Spell-tablet text placeholder (:270) | SHIPPED — §2 tablet cluster |
| 3 | Enemies frozen during dialogue (:276) | DEFERRED — main.gd owned; patch proposed, §3 |
| 4 | NPC_2 "turns into Ache/Bot" gag (:305) | SHIPPED (normal mode; Halloween arm deferred) — §4 |
| 5 | GM LIMIT counts ALL live NPCs (:307) | SHIPPED — §5 |
| 6 | TownB street rooms missing (:309) | OUT-OF-SCOPE (standing TownB exclusion) |
| 7 | NPC sprite exact-mapping re-verify (:310) | SHIPPED (3 real fixes + full table verified) — §6 |
| 8 | Dialogue movement lock per-axis (:311) | ALREADY-CLOSED by research (premise) — §7 |
| 9 | Nabooru `_Nabooru_Spell` gate "REMAINING" note (:234) | ALREADY-CLOSED (QP4 shipped it) — §8 |
| 10 | Talo page C / BOOK item hand-off (:301 sub-part 2) | SHIPPED — §9 catch-item cluster |
| 11 | Hylian-translation dialogue chord (§Audio :979) | SHIPPED — §2 tablet cluster |
| 12 | Boulder-Circle NPC hint dialogue (§Overworld :113) | SHIPPED — §10 wizard page D |
| — | BONUS found in the same GML: "ORC MASSAGE" greet gag | SHIPPED — §11 |
| — | BONUS: @@@ save-name dialogue swap | DEAD CONTENT (verdict recorded) — §12 |

---

## §1 Bulblin disguise system — OUT-OF-SCOPE (TownB), evidence

- The disguise arms ONLY in the Bulblin town when the MASK item is held:
  `g_Room_Start.gml` (ZALiA-src) :322 `Disguise_enabled = false`, :326-329
  `if (town_name==STR_Bulblin) if (f.items&ITM_MASK) Disguise_enabled = true`.
- The MASK item is ItmAD (`items.json`: bit 512, `_MASK`) — **zero quest-1
  spawn rows** game-wide (spawns.json scan, tiles + rooms).
- Every Bulblin NPC row lives in TownB_060..TownB_096 (spawn census) — TownB
  is OUT by user decision 2026-07-04.
- The pause-map "???" hard-gate (`PauseMenu_update:59-62`) already matches the
  undisguised state by default (DEFERRED.md's own note). Nothing to build in
  quest 1.

## §2 Spell-tablet Hylian text + BOOK translate + chord — SHIPPED

GML ground truth:

- The 3 tablet dialogues 0C_00_/0C_01_/0C_02_ author page A with
  `STR_Font = spr_Font_Hyrulian` and a seed string later OVERWRITTEN at
  new-quest time (`init_data_dialogue.gml:2744-2775`; the port's
  dialogue.json still carries the seed `_THUNDER<_THUNDER<...`).
- `generate_spell_sequences.gml:100-140` writes at generation time:
  page A = `get_random_lorem_dlg(count, true)` (Hylian gibberish), page B =
  the spell NAMES joined by CHAR_END_LINE1 ('<'), via
  `string_letters(g.dm_Spell[hex(bit)+"_Name"])`.
- Names registry (extracted `gml_Script_g_Create.gml:1850-1867`):
  1=_PROTECT, 2=_JUMP, 4=_HEAL, 8=_FAIRY, 16=_FIRE, 32=_REFLECT, 64=_ENIGMA,
  128=_THUNDER, 256=_SUMMON. `string_letters` strips the underscore.
- Lorem list = 40 words "LOREM".."PARIATUR" (`g_Create.gml:866-905`,
  ZALiA-src g_Create dl_LOREM); tablets use single-word-per-line, one line
  per sequence entry (`get_random_lorem_dlg.gml`, `_SINGLE=true`).
- Ver pick (`update_Dialogue_1a.gml` NPC_C case, ZALiA-src :326-333):
  `(f.items&ITM_BOOK && HylianText_read) → 'B'` else 'A'.
- The translate beat (`update_Dialogue.gml` SUB_STATE_ACTN0, ZALiA-src
  :694-702): at end-of-dialogue press, if page-A font == spr_Font_Hyrulian
  && !HylianText_read && f.items & ITM_BOOK (1024) →
  `HylianText_read = true; aud_play_AdvanceDialogue(); timer = $20;` then the
  box RECONSTRUCTS (now ver B, normal font). No BOOK → box closes normally.
- `aud_play_AdvanceDialogue.gml` = `_WalkWater02` + `_CursorSpellMenu` ×2.
- HylianText_read resets while not talking (`NPC_C_update.gml:24`) and at box
  open (`update_Dialogue.gml:87`) → re-opening re-shows Hylian first.
- Font sheet: `extracted/sprites/spr_Font_Hyrulian/` = 53 8x8 frames, same
  charset indexing as the port's UIFont glyphs (draw_text_ charset); glyphs
  are baked white+blue — copied AS-IS.

Port implementation:

- `dialogue_box.gd`: per-page Hylian flag + `open_tablet(hy_text, alt_text)`;
  Hylian pages render from `assets/ui/font_hy/gNN.png` (53 frames copied from
  the extraction, scratch copy script; charset == UIFont.CHARSET); the
  end-of-dialogue press runs the translate beat (chord + 32f hold + swap to
  the translated page in the normal font) when `Player.items & 1024`.
- `npc.gd` NPC_C talk(): builds the lorem page (4 single-word lines seeded
  from the persisted sequence bits + tablet idx — same determinism note as
  save_game.gd's spell_sequences: GM's own strings are randomize()-seeded and
  can't byte-match; stable per save) + the translated page (names from the
  seq bits, '<'-joined), and opens the tablet box.
- Known latent gap surfaced (NOT a regression): a generated sequence may
  contain bit 64 (ENIGMA — group tables {32,64}); ENIGMA is the last
  unported spell (W7-blocked), so such a tablet shows "ENIGMA" in the clue
  but cannot be completed until ENIGMA lands. Generator shipped session 27;
  out of this lane's scope.

## §3 Enemies keep updating during dialogue — DEFERRED (main.gd owned)

- GM: `Audio_update`/timers/`g_Step_A2` all run under the DIALOGUE gui states
  (`g_Step.gml:122-153`); only the PC is locked (`NPC_activate_dialogue.gml:7`
  `g.pc_lock = PC_LOCK_ALL`).
- Port: main.gd `_tick_side_scroll` dialogue branch (main.gd:1201-1226) ticks
  ONLY NPCs + the townsfolk spawner + audio holds; enemies stay frozen —
  recorded conservative deviation (towns had no enemies).
- NEW interaction note: the §4 gag now puts a live Ache/Bot in town; a later
  dialogue freezes it (GM keeps it hopping). Cosmetically minor; the exact
  patch for the leader is in the final report (tick group "enemies"
  non-NPC members during dialogue). Restore condition unchanged otherwise.

## §4 NPC_2 "friendly turns into Ache/Bot" gag — SHIPPED (normal mode)

GML (`update_Dialogue.gml` SUB_STATE_CLOS1, extracted :690-745): when the box
CLOSES and `dialogue_source.object_index == NPC_2`:

- Normal mode (live in the shipped game): town ∈ {_Saria, _Darunia} AND
  `dl_RandomOG[2] < 103`. Object = Ache01 (40) by default; Bot_A (52) when
  `!(dl_RandomOG[3] & 1)`. (Halloween mode — real-clock Oct 31 only,
  `g_Create.gml:55` — widens to all 8 towns, 35% Bot, non-hostile.)
- Cap `instance_number(_obj) < 6`; NPC despawns (`state = 0`); spawn at the
  NPC's (xl, yt), ver 1, palette PI_MOB_BLU.
- Ache01: `facing_dir = NPC facing; behavior = 3; vspd = 0; hspd = 0;
  hp = 0; IDLE_Y = ((yt >> 8) << 8) + 64`.
- Bot_A: `facing_dir = -sign_(rand() & 1)` (sign_(0) = −1 → &1==0 gives +1);
  `vspd = INIT_VEL_DEF` (229 = −27/16 px/f hop, `init_vars_Bot.gml:13`);
  `hspd = (hspd_jump * facing) & 255` (hspd_jump = HSPD_JUMP_DEF = 16);
  `hp = 0` (dies to any hit).
- `is_hostile = !Halloween1_enabled` → hostile in normal mode (port default).

Port (npc.gd only): on the crosser's box-close transition (`_tick_cross`,
obj NPC_2 only — placed NPC_3 crossers don't gag, and no NPC_2 rows exist in
spawn data), read the town from data/music.json (street rooms carry the town
theme — the same source main.spawn_townsperson uses), sample
`GmRandom.byte(2)/byte(3)` (Main ticks the LFSR every side-scroll frame,
main.gd:1193, including during dialogue — GM-equal sampling), count live
EnemyAmbush(ACHE)/EnemyBot(!is_myu) vs 6, then build the monster via
`get_parent()._make_regular_enemy(name, 1, xl, yt, {"pal": "BLU"})` (the
spawner._emit pattern — adds "enemies", places top-left, applies the pal) and
apply the per-case fields. EnemyAmbush's TownA set_combat already lands
hp 0 / xp 0 / atk 3 (`Ache_init2.gml:27-50`, shipped); Bot gets `hp = 0`
explicitly (GM does exactly that; XP row stays data).

DEFERRED within: the Halloween arm (all-towns + 35% Bot + NON-HOSTILE
cosplay). The port has no `is_hostile` lever on GameObj (game_obj.gd is
fenced to the leader); porting the spawn without the non-hostile flag would
make Oct-31 towns actively dangerous — worse than absence. Restore = add an
`is_hostile` no-contact-damage flag to GameObj, then wire
`Halloween1_enabled = (month==10 && day==31)` + the `irandom(99) >= 65` obj
pick + the 8-town gate. (The Halloween dialogue-swap block
`update_Dialogue:315-320` stays out with it.)

## §5 Townsfolk LIMIT counts ALL live NPCs — SHIPPED

- GM `Spawner_NPC_update.gml:12-19`: `with (NPC) _count += (!!state); if
  (_count >= LIMIT) exit` — LIMIT = 8 (`Spawner_NPC_init2.gml:5`). `with(NPC)`
  iterates NPC's children = NPC_0..NPC_D (+Zelda) — meta/objects.json Parent
  chains — i.e. door ladies, wizards, signs, tablets and fairies all count.
- Port counted only group "townsfolk" (spawned/placed crossers) —
  spawner.gd:440.
- Fix INSIDE the fence: `NPC.make()` now adds every NPC to group "townsfolk"
  (Godot group membership activates on enter-tree), so the existing
  spawner.gd count becomes the GM census with zero spawner.gd changes. The
  oneshot (NPC_0 v3) despawn also leaves the group explicitly, like
  `_despawn_cross` (GM state=0 frees the slot at once).
- Probe check: probe_enemy_ai:1186/1215 only assert one instance's
  membership before/after cull — unaffected. No probe asserts group size.

## §6 NPC sprite exact-mapping re-verification — SHIPPED

Verified against `NPC_data_init.gml` (ZALiA-src, whole file) — the port's
CHAR_SPRITE letter map is EXACT for the 10 townsfolk names:
Jill=B, Zoey=A ("Lady thin w/ pot on head"), Jack=C, Barb=D, Bill=E, Joey=F,
Mary=G, Finn=H (single-frame), Tony=I (single-frame), Adam=J ("Spell
Giver"). No changes.

Three REAL quest-1 defects fixed (authored sprite names npc.gd mis-mapped):

| Name | GM sprites (NPC_data_init) | Quest-1 spawn | Was |
|---|---|---|---|
| Cole | spr_Riverman_FDS (both frames) | TownA_085 NPC_9 v2 (Riverman, 09_01_) | letter "C" = Jack the fat man |
| Ache | spr_Ache1 / spr_Ache2 ("Wings open") | _TownA_49 NPC_9 v4 (Nabooru Ache, 09_04_) | hash-fallback letter |
| Bot | spr_Bot_Norm / spr_Bot_Squish | _TownA_46 NPC_9 v5 (Saria Bot, 09_05_) | hash-fallback letter |

- Draw anchor: every NPC_x uses placement sprite 533 = spr_Placement_16x32,
  origin (8,16) (`GameObjectData_Create.gml:685/706/724`; meta/sprites.json).
  GM draws the swapped art at `(spawn_xl + 8 − ox, spawn_yt + 16 − oy)` —
  for 16x32 art (origin 8,16) that is exactly (spawn_xl, spawn_yt) (the
  port's current zero-offset draw, unchanged); for the 16x16 Ache/Bot art
  (origin 8,8) it is (spawn_xl, spawn_yt + 8) — mid-box. Implemented via
  SpriteMeta origins so existing townsfolk render byte-identically.
- Palettes: all three rows author `_PI PUR` (spawns.json pal field); main.gd
  doesn't pass s.pal to NPC.make, so CHAR_PAL gains Cole/Ache/Bot = "PUR"
  (each name appears exactly once in quest 1). The general fix (apply s.pal
  in main.gd's NPC branch) is proposed as an optional leader patch.
- The npc.gd Cole→"C"/Zant→"J" guesses are corrected; Zant
  (spr_Fairy_Monster_1a/2a) has its only spawn in TownB_096 → stays a
  fallback-only name, documented.
- NPC_9 v5's `is_idle = sign(counter1&$80)` write (`NPC_9_update.gml:8-9`) is
  DEAD on NPCs — is_idle is only consumed by Bot_udp/Bot_update (enemy
  scripts); NPC frame selection is `NPC_get_sub_sprite_idx` (walking only).
  Not ported, on purpose.
- Riverman art pulled via `scripts/extract_sprites.py` (it scans .gd load()
  refs; Ache/Bot art already bundled).

## §7 Dialogue movement lock "per-axis" — ALREADY-CLOSED (research verdict)

`NPC_activate_dialogue.gml:7` sets `g.pc_lock = PC_LOCK_ALL` — the dialogue
lock is ALL axes in GM, so the port's full PC freeze during a box is
behavior-equal ON THE PC. The genuinely different part (world keeps ticking
in GM) is item §3's deviation, not a lock-axis issue. The DEFERRED line
should be folded into §3's entry (leader edit — DEFERRED.md is fenced).

## §8 Nabooru `_Nabooru_Spell` gate — ALREADY-CLOSED

DEFERRED.md :234 still says "REMAINING gate wiring ... `_quest_complete()`
still lacks a `_Nabooru_Spell` case". VERIFIED CLOSED: npc.gd:694-699 has the
case returning `SaveGame.has_quest("_Nabooru_Quest_Complete")` (QP4 Wave B
shipped it; the same file's `_pick_ver` NPC_5 path routes through it). The
DEFERRED note is stale (leader edit).

## §9 NPC item hand-off (Bagu note / Talo BOOK / fairy-friend heart) — SHIPPED

GML ground truth:

- `NPC_catch_item.gml`: at NPC_init2 time (for `_BAGU` = NPC_9 v1, `_TALO` =
  NPC_9 v$C, `_FAIRY` = NPC_8 v1 — `NPC_init2.gml:106-113`), the NPC absorbs
  the co-located live Item (state=0, remembers dk_spawn/obj/ver/ITEM_ID).
- Talo state derivation (`NPC_init2.gml:153-165`): if `_Talo_State` set:
  caught-something → `_Talo_State = 1` ("Take this item" = page B); nothing
  to catch (item consumed) → `_Talo_State = 2` (page C "nothing left",
  `update_Dialogue_1a` $C case :233-243). State 2 is DERIVED per room entry
  from item-consumedness — no numeric persistence needed (the port's boolean
  `quests` set stays untouched).
- `NPC_update_3.gml`: right after this NPC's box closes, if an item is held:
  spawn it (`vspd = 1`, ITEM_ID carried, `dk_ItemDrop` sound), then undefine
  so re-talking doesn't duplicate. Call sites: NPC_9 v1 Bagu always, NPC_9
  v$C Talo only while `_Talo_State == 1` (`NPC_9_update.gml:12-17`); NPC_8
  gated on `f.items & ITM_FRY1` (256) (`NPC_8_update.gml:6-9`); spawn pos =
  pc x/y for NPC_9, own x/y for NPC_8.
- Room data (spawns.json): TownA_074 Bagu + ItmC1 (the NOTE, bit 65536);
  TownA_118 Talo + ItmAA (the BOOK, bit 1024); TownA_089 NPC_8 v1 + ItmB0
  (heart-container piece) at the same coords.

Port (npc.gd only): first-tick catch (all room spawns exist by the first
group tick) — find the live ItemPickup, record {obj, scene_key, spawn_i},
free it; on the box-close transition, rebuild via `ItemPickup.make(obj)` with
the ORIGINAL scene_key/spawn_i (so pickup marks the authored row consumed —
`item_pickup.gd:148-149`), `dropped = true` (the port's fall model ≙ GM
vspd=1), placed at the player (NPC_9) / at the NPC (NPC_8), `_ItemDrop`
played, one-shot cleared. `_pick_ver` NPC_9 v12 now returns "C" when
`_Talo_State` is armed and nothing was caught. Groups: "enemies" (tick) +
"spawned" (rebuilt with the scene).

Effect: the note/BOOK/heart no longer lie in the open — they pop from the
NPC after the right dialogue, exactly GM's ceremony. This also un-defers the
BOOK half of the stateful-dialogue chain (§Towns/NPCs sub-part 2) — Talo
page C is now reachable.

## §10 Boulder-Circle hint = the wizard's page D — SHIPPED

- `update_Dialogue.gml` (ZALiA-src :284-310, NPC_7 case): when the ladder
  picked ver "D" (spell already known), GM REPLACES the page text with:
  `"BOULDER" '<' "CIRCLE..." '>' string(town_num)+ordinal+" IS" '<' dir`,
  where dir = `f.dm_quests["_Boulder_Circle_Order"+hex(town_num)+"_Dialogue"]`
  (fallback "...") and ordinal = ST/ND/RD for towns 1-3 else TH.
- The order/dialogue keys are generated per save
  (`new_quest_init_puzzles.gml:20-52`) — already ported as
  `SaveGame.boulder_order/boulder_dialogue` (save_game.gd:225-263; its own
  comment names update_Dialogue.gml:289 as this hook).
- town_num order (`init_data_town_1a.gml`): 1 Rauru, 2 Ruto, 3 Saria,
  4 Mido, 5 Nabooru, 6 Darunia, 7 New Kasuto, 8 Old Kasuto (9 Bulblin=TownB).
- Port town_num source: the wizard spawn's authored `spell_id` — GM's own
  town↔spell registry is 1:1 (`g_Create.gml:1877-1884` _Town_Name_PROTECT=
  _Rauru ... _THUNDER=_Old_Kasuto): {1:1, 2:2, 4:3, 8:4, 16:5, 32:6, 64:7,
  128:8}. The Mido second wizard (NPC_7 v2, 07_08_, spell_id 8) maps to Mido
  = 4, matching GM (both Mido wizards report the 4th boulder).
- All 9 quest-1 wizard dialogue entries author the truncated seed
  "BOULDER<CIRCLE...>" for D — the port was showing it as-is (no direction).
  npc.gd talk() now composes the full GM string when it picks D.
- The NPC_9 $E "boulder hint" ver-write is commented out in GM
  (`update_Dialogue_1a.gml` ZALiA-src :247-249) — stays page A, GM-correct
  as npc.gd already documents. Nothing else to do.

## §11 BONUS — "ORC MASSAGE" greet gag — SHIPPED

`update_Dialogue.gml` (ZALiA-src :262-271): NPC_4 ver 1 (heal-life house),
dialogue_ver "A", `!irandom($800)` (1 in 2049) → the greet page becomes
"WOULD YOU<LIKE ORC<MASSAGE?". Ported in npc.gd talk() for the service
greet (v1 life house only, randi() % 2049 == 0).

## §12 BONUS verdict — @@@ save-name dialogue swap = DEAD CONTENT

`update_Dialogue.gml` substitutes `global.USE_PLAYER_NAME_INDICATOR` ("@@@",
`g_Create.gml:933`) and the dk_DynamicDialogue A/B name-length variants —
but every authored @@@ entry is gated on `global.SWAP_LINK_NAME_WITH_SAVE_NAME`
which ships **false** (`g_Create.gml:932`), so the entries never exist at
runtime and no shipped dialogue contains "@@@". No port work; do not re-open.

---

## Verification plan

- Full 7-probe suite, zero SCRIPT ERROR lines (project standard).
- Soaks: TownA_007 (street; townsfolk spawner + LIMIT), TownA_004/TownA_074
  walk-through not scriptable headless — covered by probe-shaped checks +
  eyeball list instead; default boot soak TownA_000.
- Proposed probe pins (probe files are fenced — exact check code in the
  final report, literals all GML-derived):
  - LIMIT census: an NPC.make product is in group "townsfolk".
  - Gag literals: threshold byte 103; obj pick parity (RandomOG[3] & 1);
    cap 6; Bot INIT_VEL 229 / hspd ±16; Ache IDLE_Y = ((yt>>8)<<8)+64.
  - Tablet: translated page = seq-bit names '<'-joined; chord components.
  - Catch-item: NPC absorbs the co-located ItemPickup on first tick; give on
    box close carries the original spawn_i.

## RESULTS (2026-07-10, end of the R2 lane run)

- **Full suite 7/7 GREEN, zero SCRIPT ERRORs, zero FAILs**: services 97 OK /
  player 96 / enemy_ai 593 / palace 347 / overworld 163 / load_all PROBE_OK /
  ui 220. (An earlier mid-run enemy_ai pass showed 7 `gn3_` FAILs — the W7
  Ganon3 agent's in-flight checks in THEIR fenced files; they converged green
  before this final pass.)
- **Soaks clean** (QUIT line, no SCRIPT ERROR): TownA_007 street,
  TownA_074 (Bagu), TownA_118 (Talo), TownA_089 (fairy-friend), TownA_004
  (Saria bridge room), PalcA_016 baseline, default boot TownA_000. The
  town-soak "2 resources still in use at exit" notice = the town-intro OGG
  stream statics (pre-existing W2 audio; absent in the palace soak).
- **Functional pass**: a throwaway `-s` harness (deleted after the run)
  exercised every new path — 38/38 OK (catch/give/state-2 derivation, fairy
  ITM_FRY1 gate, tablet Hylian→translate beat incl. the no-BOOK close, the
  boulder-clue compositions 1ST/3RD/8TH, the gag town gate + Ache field set +
  despawn, CHAR_DIRECT art + draw offsets, LIMIT group membership).
- New assets: `godot/assets/ui/font_hy/g00..g52.png` (53 Hyrulian glyphs,
  copied verbatim from `extracted/sprites/spr_Font_Hyrulian/`) +
  `godot/assets/enemies/spr_Riverman_FDS_0.png` (via extract_sprites.py,
  "filled 1 across 1 sprites"). `--headless --import` run (54 assets).
- Files changed: `godot/scripts/npc.gd`, `godot/scripts/dialogue_box.gd`,
  the two asset additions, this doc. No fenced file touched.

## LEADER ADDENDUM (post-run, 2026-07-10)

Applied by the leader: the simple probe pins (townsfolk-census + Bot +8y in
probe_enemy_ai, both green) and all 11 DEFERRED.md ledger edits. NOT yet
applied: the complex Talo-chain / NPC_2-gag / tablet-clue runtime pins — the
report's sketch mixes code with commentary, and contrary to the run report
these do NOT appear in this plan doc's verification section (the throwaway
harness was deleted). Author them properly at the probe_batch4 fold (grand
wrap), using the report sketch + npc.gd's real API (_caught_obj/_talo_state/
_pick_ver verified to exist).

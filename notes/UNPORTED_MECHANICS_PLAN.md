# UNPORTED MECHANICS CAMPAIGN — plan of record

**Session 27 (2026-07-09).** Research phase COMPLETE (5 parallel Opus agents,
leader-verified spot checks on every keystone claim). This doc gates the
coding phases per the rewrite directive (document-first). Detailed ground
truth lives in the per-topic research docs — this plan cites, it does not
duplicate:

- `notes/unported_mechanics/RESEARCH_PLATFORMS.md` (PlatformA / Intermittent
  / Kakusu001)
- `notes/unported_mechanics/RESEARCH_CAROCK.md` (ATK_2/3 + ver model + REFLECT)
- `notes/unported_mechanics/RESEARCH_FLUTE_WARP.md` (flute + §8 leader addendum)
- `notes/unported_mechanics/RESEARCH_BUBBLE_CLING.md` (dg_cling subsystem)
- `notes/unported_mechanics/RESEARCH_SECRETS_TRIGGERS.md` (NPC_C / Kakusu009/
  011 / LoDoA ver-2 / statue overrides / boss Phase-6 bits)

Standing rules apply to every phase: GML literals verbatim (4.4 byte math),
probe pins derived from GML never from port output, full 7-probe suite after
every phase, `--headless --import` after new `class_name` files, kill stray
Godot procs, end each batch with the user eyeball list.

## Research VERDICTS that change the ledger (apply to DEFERRED.md in Phase 0)

| Old DEFERRED premise | Verdict | Evidence |
|---|---|---|
| "Tornado01 = the flute warp animation" | **Warp is RANDOMIZER-ONLY** (`g.Rando_FLUTE_WARPING` gate, `Overworld_Step.gml:277-288`) → stays OUT of scope with quest 2/rando. The in-scope flute is River-Devil banish + Three-Eye-Rock reveal. | RESEARCH_FLUTE_WARP §1-2 |
| "LockedDoor_2b buttons ride the ver-2 SwitchA link" | **WRONG attribution.** Ver-2 LoDoA (9 quest-1 rows) unlocks by its own `switch_side` position gate from `_Side1/_Side2` extras (`LockedDoor_init2:24`); `Challenge_SwitchA` = 0 spawns = dead content. | RESEARCH_SECRETS_TRIGGERS §5 |
| "Pushable statue instance sprite-overrides" | **DEAD — no such data exists.** No PushA row carries a sprite extra; sprite is ver-only (4b ver1/2, 4d ver3); Statue_4a/5a/… are init2 guard-only. Close the item. | RESEARCH_SECRETS_TRIGGERS §6 |
| "Kakusu011 external advance, mechanism unknown" | **RESOLVED**: co-located ver-3 NPC_C in EastA_087 runs `with(Kakusu){sub_state=CMPL1}` on spell-sequence completion (`NPC_C_update.gml:74-80` — leader-verified). | RESEARCH_SECRETS_TRIGGERS §3 |
| "IntermittentPlatformSequence (2 spawns, MazIs)" | Rooms are **EastA_109 (ver3) + WestA_071 (ver2)**, not MazIs (verified vs spawns.json). | RESEARCH_PLATFORMS §2 |
| "BubbA CLING 14 spawns MazIs_170/171 + PalcE" | 14 confirmed, but set = **MazIs_170/171 + PalcE_014/023 + PalcG_047** (verified vs spawns.json). | RESEARCH_BUBBLE_CLING §6 |
| "Carock ATK_2/3 = missing Palace-4 boss attacks" | **Scope correction**: ATK_2/3 are gated on `ver==2` — the **PENDANT/NECKLACE Carock in EastA_077**. PalcD boss is ver-1 and never uses them. ALSO: the port's Carock sword-vuln window is **non-canonical** — GM Carock is hurt only by his own reflected SoundWave (dmg 2, `update_SoundWave.gml:7-33`, leader-verified). | RESEARCH_CAROCK |

## Phases (priority-ordered; each is its own gated batch)

### Phase 0 — Ledger corrections (S, no gameplay code)
Apply the verdict table above to DEFERRED.md (SUPERSEDED notes in place, never
silent rewrites). Close: statue overrides (dead), SwitchA attribution
(rewritten as the ver-2 `switch_side` item), Tornado01 (randomizer note).

### Phase 1 — attack_level threading for bosses + direct-contact sites (S/M, FELT)
Leader-researched (session 27). combat.json already carries per-boss `atk_lvl`
(`GO_set_prop_values.gml:16` model): Horsehead 3, Helmethead 4 (but
`Helmethead_init2.gml:85` OVERRIDES to $06 unconditionally — SUPERSEDED
during Phase 1: the leader's "drops to 4 mid-fight" reading of
`Helmethead_update.gml:85` was WRONG; that line sits inside a
`with(GOC1_create...)` and sets the FIRED PROJECTILE's tier to 4, the body
stays 6), Rebonack A4/B1, Carock 4, Gooma 6, Barba 6,
Thunderbird 6, ShadowLonk 5, HelmetheadHead 2, Ganon1/2/3 9/8/10.
Hazard overrides: SpikeTrapA PalcF/G $06 (`SpikeTrapA_init2.gml:73-74`),
FallingBlock PalcG $03, Bubble giant $04 (`Bubble_init2.gml:112`), Myu $04,
Blaze 0 (`Blaze_init2.gml:130`).
**Work:** every direct `take_damage_from(x, is_boss)` call site (~40: all
bosses, spike traps, falling block, bubble, blaze, tyell, boggnipp, snaraa,
fierymoa, bossbot, pushable crush, kakusu, projectiles, crystal barrier,
emplace, jumper, walker duel blade) passes the object's real `attack_level`;
per-boss init2 read for overrides before trusting the json value. Node2D trio
(Barba/Thunderbird/Ganon) need the field added.
**Probes:** pin 3-4 representative sites (Thunderbird 6, Helmethead 6→4 flip,
SpikeTrapA PalcF 6, Blaze 0). **NOTE: FELT** — late bosses now hit at their
real tier (Thunderbird touch at level_lif 1 = the harsh GM column). Flag
loudly in the eyeball list.

### Phase 2 — Platform cluster (M+M+L)
Per RESEARCH_PLATFORMS. Three sub-slices, one batch:
- **PlatformA** (`platform_a.gd` NEW, or extend platform_raft's footprint
  pattern): ver-1 linear waypoint platform, one-way solid (`solid_type=2`),
  `_Path` = 8-char YYYYXXXX hex blocks centered by +ww_/+hh_, hspd 16/24 =
  1.0/1.5 px/f; PC carry = the platform_raft dx/dy rider model. 10 rows, all
  MazIs. Dispatch in main.gd.
- **Challenge_IntermittentPlatformSequence** (`challenge_intermittent.gd`
  NEW): rock platforms waving in/out of the shared solid grid (write 1 while
  FULL, clear on exit), fixed cadence TELL 24 / ANIM 24 / FULL 144
  (`_CASE=3`), art spr_Platform_Rock_01a/b/c, sounds _BlockBreak/
  _BridgeCrumble, PC-edge direction reversal. EastA_109 ver3 (12 platforms) +
  WestA_071 ver2 (9).
- **Kakusu001** (extend `kakusu.gd` in place): 5-anchor scan of the room's
  one-way ledges (dg_solid & 2, left→right), step-in-order CHLG_1A→1B FSM,
  final step reveals a hopping Kakusu (launch hspd 224 = −2, vspd 158 =
  −6.125 px/f); defeat feeds the existing SaveGame.kakusu path. DthMt_015.
  **Pre-check DONE (leader, 2026-07-09):** DthMt_015's solid grid carries
  exactly 10 one-way cells (solid_type 2) on row 22, cols 16-49 — the
  5×2-cell ledge set the GM scan expects. The scan has real data.
**Soaks:** MazIs_138/142 (platforms carry), EastA_109 (wave cadence),
DthMt_015 (anchor scan count = 5).

### Phase 3 — BubbA CLING (L)
Per RESEARCH_BUBBLE_CLING: CLING state inside `enemy_bubble.gd` (NOT a
subclass, NOT CSSensors — 9 individual probe points vs its 2-point-OR
topology; `GameObj.collide_solid_grid` is the 1:1 GM match). dg_cling 9×9
transcribed in the doc; asymmetric −5/+4 cross (POINT_OFF=4, sign_(0)=−1);
inside-corner turn / outside-corner wrap (`^$3`/`^$C` side flip) / detach
only at outside corner into space; chain tiles + off-camera = walls; initial
attach drift by `_Direction`; ver 34 doubles spdBase $10→$20 (1→2 px/f);
skull rotates `rotation*90°` about (8,8), aura stays upright; combat
unchanged; PalcG rows get attack_level 4 (couples with Phase 1).
Cling bubbles never split/STAB/ricochet (update exits before those).
**Probes:** the doc's P1-P5 pins (init math, cross geometry, grid constants);
P6 positional trace = hand-run against MazIs_170's real solids during
implementation. **Soaks:** MazIs_170/171, PalcE_023.

### Phase 4 — Carock: canon damage model + ver-2 PENDANT encounter (L, FELT)
Per RESEARCH_CAROCK. Two sub-slices:
- **4a Fidelity fix (both vers):** remove the non-canonical sword-vuln
  window; Carock takes damage ONLY from his reflected SoundWave hitting his
  body while `behavior==1` (during ATK_1B shoot), dmg 2
  (`update_SoundWave.gml:7-33`). Check the port's SoundWave reflect path
  carries `source_inst` + `reflected` provenance.
- **4b Ver threading + ATK_2/3:** main.gd passes `ver` to the Carock
  dispatch; ver-2 = EastA_077 PENDANT Carock (dark-red pal) adds the full
  8-substate FSM (init2:126-137): ATK_2 flame-wall sweep (Flame1 every 8f,
  32px spacing, float_tmr $20, dur $D0=208, cues 152/40/16/176) + ATK_3
  ground columns (14-column dg_Attack3 x-table, random 2-column safe gap,
  spr_Flame_Small_1a blink telegraph → real Flame1 pillars; 3A $100=256, 3B
  $A0=160). SPRITE_FORWARD = spr_Carock_2a_1_v2_WRB (copy `_0.png` to
  assets) during ATK_2 middle / all ATK_3 / ver-2 death drift
  (`Carock_udp.gml:33,57,71`). Flame1 hazards never hurt Carock; he's
  invulnerable (behavior 0) during ATK_2/3. Reuses the shipped player_flame
  Flame1 class if compatible — else HostileFire path.
  Mods `mod_Carock_VulnDur`/`_ATK_2`/`_ATK_3` all ship 1
  (`init_mod_control_props.gml:475-482`).
**Probes:** the doc's ~18 pins. **Soaks:** PalcD_025 (boss unchanged
behavior + new damage gate), EastA_077 (seal, ATK_2/3 cadence). **FELT**:
Carock difficulty changes (no more sword window) — flag in the eyeball list.

### Phase 5 — Spell-sequence secrets + Kakusu009 (M-L)
Per RESEARCH_SECRETS_TRIGGERS §1-3:
- **Spell-cast history + sequences:** port `generate_spell_sequences`
  (procedural per new-game — NOT extractable data; save it in SaveGame),
  `dl_spell_history` ring recorded in `cast_spell.gml:7` model, and
  `spell_sequence_is_complete` compare. NPC_C gains the SUB_STATE_SEQ→CMPL1
  FSM: ver1 WestA_036 Shield tablet (dlg `0C_00_`), ver2 EastA_075 Necklace
  tablet (`0C_01_`), ver3 EastA_087 (`0C_02_`) advances Kakusu011 via the
  verified `with(Kakusu)` handshake + _Secret jingle. Unlock actions per ver
  (tile change / reveal) — read each ver's CMPL branch during coding.
  dialogue.json lacks the `0C_0X_` keys → extract_dialogue slice.
- **Kakusu009** (TownA_111): waypoint teleporter — `_Locations…` hex extra
  (2 bytes ×8, 23 waypoints); hit = stun + teleport to next waypoint; lethal
  only via moving BlckB crush; feeds the existing defeat-count path.
**Soaks:** WestA_036 (sequence complete → unlock), EastA_087 (Kakusu011
leaps), TownA_111 (teleport chain).

### Phase 6 — LoDoA ver-2 switch-doors + boss Phase-6 tail (S+S)
- **Ver-2 LoDoA** (9 rows: TownA×5, MazIs_144, WestA_061, _PalcG_5A):
  `switch_side` position-gated unlock from `_Side1/_Side2` extras
  (`LockedDoor_init2:24`, `_update:86`), button art SPR_3A=714
  (spr_Locked_Door_2b) — this also un-defers the P3-sweep art item.
- **Boss Phase-6 remainder:** gate-open pc re-lock ceremony
  (`ArenaGateA_update` DSTR + `pc_lock=0xFFFFFF`, released in ST_CTRL);
  mod_ScreenShake=1 during state_EXPLODE (`state_EXPLODE_step:28`; render
  honors ScreenShake_user_pref — port as an Options-ready flag);
  spawner chain-kill parity (`Boss_update_end.gml` `with(Spawner)` loop —
  port kills gobs only today).
**Soaks:** TownA_077 (switch door), any boss kill (re-lock + shake + spawner
kill).

### Phase 7 — Flute (M, OW)
Per RESEARCH_FLUTE_WARP (+§8): new extractor slice over
`game/ow_tile_data/OverworldData01.txt` (MK_OWRC_* keys from the
`ZALiA.project.gmx` constants block; River-Devil Monster layer +
Three-Eye-Rock OWRC + under-tiles) → new ow data json. Port the OW
Attack-button use hook (first OW item-use: `ow_player`/`main._tick_overworld`,
Attack while standing still, `Player.items & 0x10`), flute tune freeze
(`flute_timer = round(sound_length*60)+8`), then exactly one of: River-Devil
banish on the faced tile (swap to path/TSRC_BRDG1B $B3 + fanfare,
`Overworld_Step.gml:520-537`) or Three-Eye-Rock reveal two tiles south
(`:549-564`, once via Open flag). NO Tornado01 (randomizer). NO side-scroll
flute effect (negative pin).
**Soaks:** OW cell at the River Devil; OW at Three-Eye-Rock.

## Verification matrix (every phase)
1. `--headless --import` if new class_name files.
2. Full 7-probe suite (services, player, enemy_ai, palace, overworld,
   load_all, ui) — one probe per command, kill strays, 3s between runs;
   probe_player is launched detached (never exits after its OK line).
3. Phase soaks as listed.
4. DEFERRED.md + this doc's STATUS block updated per phase.
5. End-of-batch user eyeball list (no display here).

## STATUS
- Phase 0: DONE (2026-07-09 session 27 — DEFERRED.md verdicts applied)
- Phase 1: DONE (2026-07-09) — real `attack_level` threaded through all ~40
  direct `take_damage_from` sites (bosses, hazards, enemies, one boss
  projectile). GameObj sites pass the combat.json-loaded `attack_level`; Node2D
  bosses (Barba 6 / Thunderbird 6 / Ganon→Ganon3 10) gained an `ATTACK_LEVEL`
  const; init2 overrides ported via `set_combat` overrides or make()-time sets
  (Helmethead 4→6 body + fired shot 4; Blaze ver6→0; Bubble PalcG→4; SpikeTrapA
  PalcF/G→6; FallingBlock PalcG→3). **Discovery:** combat.json is MISSING every
  `_ATK1`/`_ATK2` variable-indexed hazard row (SpikeTrapA/B/C/D, FallingBlock,
  Barrier, Pushable) — extract_combat.py can't resolve the reassigned var — so
  their tiers are set from the raw `GameObjectData_Create` data_go_prop2 lines
  (SpikeTrapA 3, SpikeTrapB 3, SpikeTrapD 4, FallingBlock 1, Barrier 6,
  Pushable 2). Probes: 5 enemy_ai pins (enemy_damage 16/224, Thunderbird 6,
  Helmethead 6, Blaze-ver6 0) + 2 palace pins (SpikeTrapA base 3 / PalcF 6).
  Fixed a probe_palace crystal-barrier cascade (barrier now hits at its real
  atk 6 = 224 @ lif1, one-shotting the lif-1 test PC; probe now models an
  endgame lif-8 PC, matching where BarrA lives). Full 7-probe suite green.
  Deferred: per-shooter generic projectile tiers (GOC objects carry no
  data-grid ATTACK_LEVEL); kakusu.gd:325 (owned by another agent).
- Phase 2: DONE (2026-07-09) — platform cluster shipped. **PlatformA**
  (`godot/scripts/platform_a.gd`, class PlatformA): ver-1 YYYYXXXX waypoint decode
  (+ww_/+hh_ centering, stored as raw-TL so xl/yt compare directly), DELAY1 64 /
  DELAY2 16 pauses, hspd/vspd 4.4 (16=1.0, 24=1.5), one-way (value 2) ww×8
  footprint cloned from platform_raft, PC carry with the raft dx model PLUS the
  vertical dy branch (update_go_xy_on_moving_platform L34-38) for the two MazIs_159
  vertical platforms; plank/gear draw from spr_Elevator_2a_WRB(545)/gear(548).
  **Challenge_IntermittentPlatformSequence** (`challenge_intermittent.gd`,
  ChallengeIntermittent): 5-state per-platform machine, _CASE=3 cadence
  (24/24/144, DUR_START 128, DUR_SLEEP 255), writes value 1 into the shared solid
  grid at FULL and clears at ANIM_OUT, ver→table (ver3=**11** platforms case3 /
  ver2=9 case2), rock sprites 589/590/591, _BlockBreak/_BridgeCrumble, PC-edge
  restart-direction flip, HIDDEN1 dark gate, large-room rm_row0 (+32) shift.
  **Kakusu001** (extended `kakusu.gd`): Special.PLATFORM_PUZZLE, 5-anchor `&2`
  scan (cols 16,24,32,40,48 / row22 in DthMt_015), CHLG_1A→1B step FSM, reveal
  launch hspd 224 / vspd 158, defeat feeds SaveGame kakusu count. ALSO landed the
  Phase-1-deferred kakusu.gd:325 fix (take_damage_from now passes attack_level).
  **DEVIATION (documented):** research doc + probe premise said ver3=12 platforms;
  both extracted/ AND ZALiA-src agree it is **11** (case 3, an incremental `_a++`
  build) — the "12" was the dead case-1 test table. Probe pins the correct 11.
  Simplifications (DEFERRED.md): PlatformA ver-2 circular (no live spawn),
  PlatformA solid clip-correction + gear spin, Kakusu001 tile-camouflage surface
  (faint-block hint instead). 12 new probe_palace pins (all green); soaks
  MazIs_138 / EastA_109 / DthMt_015 markers=0, 900f clean; full suite green.
- Phase 3: DONE (2026-07-09) — full BubbA CLING wall-crawler inside
  `enemy_bubble.gd` (no subclass): `_tick_cling` runs the GM frame order
  (updateX/Y free drift -> `_cling_update_1a` overwrites pos/vel to hug the wall
  -> contact damage + -2 MP/other-frame -> exit before split/STAB/ricochet). The
  9-point probe cross (-5/+4 asymmetry, POINT_OFF=4), the dg_cling 9x9 state grid
  (col-major PackedInt32Array; corner-index cross-reference [5,6]=2/[5,8]=4/
  [6,6]=1/[6,8]=3/[7,6]=3/[7,8]=4/[8,6]=1/[8,8]=2 verbatim from cling_init:86-96),
  Case A inside-corner 90 turn (coin-flip via `randi()&1` when both perpendicular
  sides open), Case B outside-corner wrap (`^$3`/`^$C` side flip) / detach-only-
  into-open-space, initial `_Direction` attach drift, ver-34 spdBase $10->$20
  doubling, and the skull-only `rotation*90` draw (aura upright) all ported with
  GML citations. Chain-tile-as-wall DEFERRED (TileWorld exposes no chain grid;
  none of the 14 cling rooms carry moving-platform chains); off-camera-as-wall
  approximated by room bounds (= the pan rect for these single-page rooms).
  Probes: P1-P6 in probe_enemy_ai (init math, -5/+4 cross, grid constants, ver-34
  doubling, PalcG buff atk4/HP255, no-split/no-ricochet negative pin, and a
  hand-derived 8-step synthetic crawl trace: floor-crawl -> inside corner ->
  wall-climb with the exact positions/side-flips/rotation). Full suite green;
  MazIs_170/171 + PalcE_023 soaks clean (bubbles spawn/attach/tick verified).
- Phase 4: DONE (2026-07-09) — `boss_carock.gd` rebuilt as the real 8-substate
  FSM. **4a:** sword-vuln window removed; Carock takes damage ONLY from his own
  reflected SoundWave hitting his body while `state==NORMAL && behavior!=0`
  (behavior=1 only in ATK_1B), dmg 2 (`update_SoundWave.gml:6-33`) — the
  reflect+2 now lives in `projectile.gd` (owner_go/behavior-gated), replacing a
  non-canonical dmg-4 generic-boss loop; SoundWave carries `owner_go=self`
  provenance; HP set to dl_HP[hp_idx] (16/20); react_sword=255 reconciled in a
  comment (sword-collide never invoked on him). **4b:** `ver` threaded through
  main.gd's dispatch; ver-2 (EastA_077 PENDANT) = dark-red outline + ATK_2
  flame-wall sweep (8f cadence / 32px spacing / float_tmr 32 / dur 208 / cues
  152·40·16·176) + ATK_3 telegraphed columns (14-col dg_Attack3 table, random
  2-col safe gap, blink→pillar, 3A 256 / 3B 160); Flame1 reuses
  `Projectile.make("flame1")` (float_tmr added); SPRITE_FORWARD art extracted.
  Mods VulnDur/ATK_2/ATK_3 ship as 1 (consts). 18 `crk_` probe pins (FSM
  literals + x-table + reflect-dmg-2 + behavior-gate negative + sword-negative +
  ver-gate + ATK_2 cadence/spacing); probe_enemy_ai + probe_services green;
  PalcD_025 (arena_x=392) + EastA_077 (arena_x=512) soaks seal, no crashes.
  **FELT:** PalcD Carock is now reflect-only (no sword window) — a real
  difficulty change. Minor cosmetic deferrals logged in DEFERRED.md.
- Phase 5: DONE (2026-07-09) — spell-cast history (`player.gd` `spell_history` +
  `record_spell_cast`, runtime-only per cast_spell.gml:12), procedural per-save
  sequence generation (`save_game.gd` `generate_spell_sequences`: GM seeds 32/64/64
  + shuffled group tables {1,2,16}/{4,8}/{32,64}, count=4, persisted) + tail-compare
  (`spell_sequence_is_complete`); NPC_C SEQ→CMPL1→CMPL2→CMPL3→DONE FSM in `npc.gd`
  (ver1 WestA_036 0C_00_ / ver2 EastA_075 0C_01_ break the 2×2 plug + `_Complete`
  latch; ver3 EastA_087 0C_02_ pokes the co-located Kakusu011). Kakusu011
  (`Special.SEQ_REVEAL` leap-out) + Kakusu009 (`Special.WAYPOINT` teleporter, **22**
  waypoints — GML-verified rm_data_init_Town_A:2893-2894 (11+11), NOT the doc's 23)
  in `kakusu.gd`. `extract_dialogue.py` captures the 0C_0X_ tablet keys (dialogue.json
  +3 keys; also corrected a stale-cur 0B_01_ B corruption). Probes: seq_ pins
  (probe_ui) + k9_ pins (probe_palace) green; full 7-probe suite green;
  WestA_036/EastA_087/TownA_111 900f soaks clean. DEFERRED: cast-record call site is
  `main.gd:_cast_spell` (forbidden — one line to add); Kakusu009 crush needs the
  BlockB falling mechanic (block_b.gd static); tablet shows the authored Hylian
  placeholder, not the runtime-readable clue.
- Phase 6: DONE (2026-07-10) — **6a** ver-2 LoDoA switch doors in `locked_door.gd`
  (`apply_extras` decodes `_SideN`→`switch_side`&3 + `_RespawnNN` per
  LockedDoor_init2:24-43; key-free unlock = PC grounded on the button side,
  LockedDoor_update:86 `_C1` + `cs&4`; SPR_3A=714 spr_Locked_Door_2b buttons
  drawn ±SWITCH_XOFF(12) at +YOFF(16) while closed, LockedDoor_draw:9-19;
  respawn_type 0 latches SaveGame consumed = dm_openedLocks, type 1
  (MazIs_144 `_Respawn01`) session-only; extras threaded in main.gd's LoDoA
  dispatch; art pulled via extract_sprites.py). **6b** boss tail: ArenaGate
  DSTR now RE-LOCKS the PC (pc_lock=0xFFFFFF, ArenaGateA_update:62) through a
  37f gate explosion (explosion_DURATION1, init_vars_go_2a:3) then releases
  (ST_CTRL, ArenaGateA_step:19); mod_ScreenShake ported (state_EXPLODE_step:28
  window odd/17..95, strength 2 +1 every 16f; `BossDirector.tick_explosion_shake`
  → cam.offset in main; `screen_shake_enabled` static = ScreenShake_user_pref
  default 1, g_Create:247 — Options-ready); spawner chain-kill parity
  (Boss_update_end:23 `with(Spawner)`) added to BOTH boss death paths
  (GameObj.boss_death_tick + BossDirector.death_tick). ld2_/bp6_ pins in
  probe_palace. Simplification kept: the PC isn't frozen during the ver-2
  door's 18f open swing (same pre-existing deviation as the ver-1 key doors).
- Phase 7: DONE (2026-07-10) — plain OW flute shipped. New `scripts/extract_ow_flute.py`
  → `godot/data/ow_flute.json`: **exactly 1 River-Devil cell** authored (owrc $8A8D =
  clm 141/row 138, under-tile $04B3 = TSRC_BRDG1B $B3/ts4 — the research §7 open count
  is resolved) + Three-Eye-Rock $ABAC (clm 172/row 171, opens `_PalcF_00`, reveal tile
  TSRC_PALA02+1 = $91/ts4). `ow_player.gd`: Attack-while-standing trigger
  (Overworld_Step:117,271-273, ITM_FLUT $10), 144f tune freeze (round(2.2629s×60)+8 =
  FLUTE_DURATION1 $88+$8; :332 / Create:217), banish-first/reveal-else priority
  (:520-564); swaps write the SHARED ow_tiles/ow_solid buffers + L_OW_TSRC set_cell
  (in-tree proven) + the ow_world open flag; session latches reset on town/dungeon
  transit (g_Room_Start:610-649 — port proxy: OW re-entry from a `_Palc`/`_Town`
  room). `move_dir` now inits 1 (GM pc_dir $1, Overworld_Create:160). 24 `flt_` pins
  in probe_overworld (green); probe_services green; soaks `--owcell=141,137` +
  `--owcell=172,169` 600f clean. Tornado01 warp NOT ported (randomizer-only); the
  Jump/hammer branch untouched. Deferred: the transit reset restores only the flute
  cells — generalize when boulders/hammer/boots OW tile events port (GM resets the
  whole dg_tsrc/dg_solid grid).

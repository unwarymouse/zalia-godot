# Batch: boss-ledger close-outs + options leftovers (items 1-4, session 31)

User-set (2026-07-13): "get to work on items 1, 2, 3, 4" = (1) Boss FIDELITY
polish remainder, (2) options leftovers (DEV TOOLS page / custom skins / OTHER
rows), (3) Ganon 3-form chain tail, (4) Ganon1 W5 simplifications. Leader-coded.

STATUS: `[ ]` open · `[~]` coded, unverified · `[x]` verified (suite 7/7 + soaks).

---

## Item 1 — Boss FIDELITY polish (DEFERRED:524) = FULLY STALE → tick

Verify-then-act result: every §4-8 remainder shipped in later batches, confirmed
in code this session:
- Phase-5 side-flip / fine anchors → `BossDirector.init_2b_xc` (boss_director
  :158), used by 6 bosses incl. Thunderbird `_DIST=272` + Rebonack (BM2 #105).
- Phase-6 "STILL OPEN" list → 127f strobe + chain-kill + `_Boss_Explode`
  (game_obj.gd:575-600 + boss_director.gd:339-395, BM1); gate-open PC re-lock →
  arena_gate.gd:108-124 (DSTR re-lock 0xFFFFFF → 37f explosion → ST_CTRL
  release; session-27 boss tail).
- Node2D unification → death ceremony (BM1 #104) + react_proj beam framework
  (session-30 tail 8) + fire clank (tail 9).
- Draw sweep → batch 3 #144 (7 bosses, layers/origins).
- Ganon 3-form → W5-W7 #139.
- [x] 1a. Tick DEFERRED:524 with the above citations; add a close-out note to
  BOSS_CHAIN_PLAN's stale "STILL OPEN"/"Phase-7 remainder" lines.

## Items 3+4 — Ganon simplification ledger: upgrades + re-records

Candidates audited (boss_ganon1/2/3):
- [x] 3a. **Ganon2 SpikeBall1 EXPLODE disintegrate — VERIFIED ALREADY SHIPPED**
  (session 30): Ganon2's slots spawn STANDARD Projectiles (`spawn_enemy_shot`,
  SLOT_PROJ = energyball/flame2v1/rock1) and projectile.gd:354 already seeds
  `start_disint(242)` on the energyball (= SpikeBall1 v02) terrain boom with
  the SpikeBall1_update.gml:29 citation. The W6 ledger line "port frees
  (bullet1 precedent)" predates that slice → re-record as shipped.
- [x] 3b/4a. **counter1 free-running audit** (all 3 forms) — VERIFIED, no code
  change: all three increment at the TOP of tick(), directly after the
  `if dead: return` guard (gn1:485, gn2:532, gn3:827 — read in place this
  session), so the proxies run through seal/intro/battle exactly like GM's
  g.counter1; the only pause is death, where GM's boss equally halts. Phase
  offset vs the true global remains the sole difference (nothing cross-reads
  it). Probe drives (`g.counter1 = 0x10` probe_enemy_ai:4267) untouched.
- [x] 4b. **SUMMON6 BGR4 timing — VERIFIED EQUIVALENT**: the port already
  documents the mapping inline (boss_ganon1.gd:687-689 "at flash end
  (Flash_Bgr_timer==2 = 30f in)"); the flash seeds 32 at the state boundary
  and ==2 lands 30f in — same frame as the port's state-local count. Ledger
  line updated from "a global timer the port doesn't track" to "equivalent
  by construction".
- [x] 4c. Re-record the conscious keeps with fresh citations: EntryWalk vs GM's
  WalkTo lock-juggle (GM's own comment calls it jank); Moai-carry elevator
  snap; play_file volumes; fixed-32f screen_flash vs Flash trios (class-wide
  ceremony decision); every-frame collision vs GO_can_collide_this_frame;
  PAL_MOB_SET3 / PB2 PUR-row cosmetics.

## Item 2 — options leftovers

### 2c. OTHER rows (7 candidates — consumer census done)
| Row | Flag | Consumer | Ruling |
|---|---|---|---|
| BLACK BGR | `all_bg_black_only` | update_Pallete_1a:66-69: backdrop color = C_BLK1 | **PORT NOW** (one branch) |
| FEATHER (DOUBLE JUMP) | `DoubleJump_state` | jump_tokens model: PC_init:379 seed `1+(items&0x8000000!=0)`; update_vertical:38-57 ground/air reseed gated `DoubleJump_state && items&134217728`; PC_set_jump:1 requires token, :71 decrements, :64/:68 StabFrenzy interplay | **PORT NOW** (token plumbing in player.gd vertical) |
| STAB FRENZY | `mod_StabFrenzy` | charge: PC_init:324-325 DURATION=(atk_ph1*3)+atk_ph2, PC_update_1e:6 increment gate, resets PC_update_1:402/:481 + set_jump:64/:68; consume: `charged>128 && Attack_held` = attack re-trigger (attack_1:1-5), D-input inject (update_1:517-520), hspd_max>>1 (horizontal:1-4) | **PORT NOW** (contained gates) |
| MARK HIDDEN OW EXITS | `HiddenExitIndicator_enabled` | Overworld_udp:230-260 sparkle anim over `HiddenExitIndicator_dg` — needs the hidden-exit grid BUILDER ported | DEFER (own slice; spec captured here) |
| GAME FONT | `game_font_idx` | 17 files; the swap lives inside draw_text_ — needs alternate font-sheet EXTRACTION + UIFont plumbing | DEFER (own slice) |
| IT'S HALLOWEEN? | `Halloween1_enabled` | 20 files: audio sets + AdditionalBGGraphics + art swaps — a seasonal theme | DEFER (own slice) |
| GEE | `gui_state_GEE` | its own GUI state = shader-config page + shader pipeline | DEFER (own slice) |
- [x] 2c-1. BLACK BGR row + backdrop branch.
- [x] 2c-2. DOUBLE JUMP row + jump_tokens plumbing (item bit 134217728 = FEATHER).
- [x] 2c-3. STAB FRENZY row + charge counter + 3 gates.
- [x] 2c-4. DEFERRED updates for the 4 deferred rows (specs + citations above).

### 2a. DEV TOOLS 1:1 page (19 rows, OptionsMenu_Create:215-280)
GM rows + flags (DevTools_update; ALL rows avail per option_is_avail; draw =
Draw_DevTools: OFF/ON, HIDE/SHOW, NO/YES texts, numeric 0-2 for outlines,
PI_DARK1 dim for off-values, +4 gaps before rows 2/10/18):
0 DEV TOOLS STATE (`DevTools_state`, saved) · 1 SET ALL TO DEFAULT (zero all +
`_BlockBreak`) · 2 APP PERFORMANCE (`can_show_debug_overlay` → FPS/perf text) ·
3 HITBOXES (`can_draw_hb` → port hitbox_overlay.visible) · 4 SOLID COLLISION
POINTS (`can_draw_cs`) · 5 XY POINTS (`canDraw_ogXY`) · 6 OG CAMERA OUTLINE
(`can_draw_og_cam_outline` → 256x240 window rect) · 7 HP (`can_draw_hp` →
enemy cur_hp text) · 8 SPRITE OUTLINES (`canDrawSprOutline` 0-2) · 9 APP FRAME
COUNT (3 counters, saved) · 10 EXITS (`can_draw_Exit_hb`) · 11 HIGHLIGHT SOLID
TILES (`can_show_t_solid`) · 12 HIGHLIGHT UNIQUE TILES (`can_show_t_unique`) ·
13 COMPLETE DUNGEON MAPS (`dev_DungeonMapShowAll` + refresh) · 14 ADD ITEMS
CHEAT (`use_StabToCheat`) · 15 FASTER MOVEMENT (`DevDash_state`, saved) ·
16 EDIT BACKGROUND COLOR / 17 EDIT ROOM COLORS (PaletteEditor launches) ·
18 BACK.
Port bindings: 3 → the existing HitboxOverlay; 2/4/5/6/7/9/10/11 → new cheap
draws on the SAME overlay (it owns the debug canvas + camera math); 13 → map
show-all flag read by the pause MAP tab; 15 → a player speed shift; 14 →
StabToCheat IF Dev_StabToCheat_Step ports cheaply, else dim; 8/12/16/17 → DIM
(GM-renderer-specific / PaletteEditor unported) with DEFERRED notes.
- [x] 2a-1. DevFlags registry (static; rows 0/2/9/15 persist via user prefs —
      OptionsMenu.PREFS_PATH user://options.json, matching UserPreferences.txt).
- [x] 2a-2. Page.DEV_TOOLS in options_menu.gd (19 rows, GM draw spec,
      row-16/17 dim + row-8/12 dim; row 1 = SET ALL + `_BlockBreak`;
      master row 0 dims rows 2..17 when OFF — GM parity via DevTools_state).
- [x] 2a-3. Overlay consumers (hb / cs / xy / cam / hp / frame / exits /
      t_solid; APP PERFORMANCE = FPS+memory text). HitboxOverlay reworked:
      `visible = DevFlags master && any sub-flag` per frame; per-draw gates.
- [x] 2a-4. FASTER MOVEMENT ruling: DevDash consumers are ALL cucco-scoped
      (PC_update_1:341-375, `if (is_cucco && ...)` — verified this session)
      → row DIM, parked with cucco (no port speed hack invented). ADD ITEMS
      CHEAT: Dev_StabToCheat_Step = a 293-line cheat ladder → row DIM (the
      debug panel covers grants). Dungeon-map show-all read in the pause
      MAP tab (explored OR map_show_all).

### 2b. Custom skin folder
GM PC_init:118-145: scan `custom_playercharacter_graphics/` (create if
missing), up to 4 files (.png/.jpg/.jpeg/.gif), name split on FIRST `_` →
`Char_Creator.png`; registered via PC_init_add_spritesheet(sprite, char,
creator, -1, source_is_file=1). The draw (draw_pc_skin:67-98) carves pose
cells from the file with draw_sprite_part_ = EXACTLY the port's existing
sheet-region model (PCSkins 1024x448 sheets) → a custom sheet in the same
layout plugs in directly.
- [x] 2b-1. Boot scan (exe dir in export / project dir in editor via
      `OS.get_executable_path()` vs `res://` guard, `--custom-skins-dir`
      probe override) + PCSkins registry append (name/creator/ImageTexture,
      max 4, `custom: true`).
- [x] 2b-2. player.gd sheet swap accepts a runtime Texture2D
      (`PCSkins.skin_texture(idx)` — file-backed skins bypass the res://
      path load); options SKIN page + BY credit read the appended entries
      automatically (same registry API).

## Verification
- [x] V. imports + suite 7/7 (0 SCRIPT ERROR) + soaks: TownA_007 (dbl-jump/
  frenzy flags OFF default = no behavior change), PalcH_032 (ganon2 spikeball
  flash), OW WestA (BLACK BGR flag), options-menu open/navigate soak.
  New pins: probe_ui (DEV TOOLS page rows/values/dims + prefs round-trip,
  BLACK BGR flag, custom-skin registry), probe_player (jump_tokens ladder +
  feather gate + StabFrenzy charge/consume/hspd gates), probe_enemy_ai
  (gn2_ spikeball disint seed 242 + wrap-free).

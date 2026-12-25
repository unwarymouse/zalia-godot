# Hygiene smalls: IrKn mod-flag confirm + SpikeTrapD `_Depth` (session 32, task #175)

User-set (2026-07-13). Verify-then-act on two DEFERRED tails. Leader-coded.

STATUS: `[ ]` open · `[~]` coded, unverified · `[x]` verified (suite 7/7 + soak).

## (a) IrKn AggroAI/ShieldAI mod-flag defaults — CONFIRMED (docs + 1 micro-fix)

GM shipped values (init_mod_control_props.gml:135-144, straight-line
assignments, last-write-wins — the established Wizard-TELEPORT precedent):
`mod_IronKnuckle_AggroAI = 3`, `AggroAI2 = 1`, `AggroAI3 = 1`,
`ShieldAI = 0`, `AttackAI = 0`. No other writer game-wide (grep: only
init_mod_control_props + the two consumers).

Port (enemy_walker.gd `_brain_irkn` + `_irkn_shield`) vs the GM consumers:
- Y band: `dy >= -7 and dy <= 47` == inRange(yt−pc.yt, _MIN −7, _MAX 47)
  with AggroAI2=1 (_MAX 47, IronKnuckle_update.gml:85-88) and AggroAI3=1
  (_MIN −7, :90-93). ✓
- AggroAI case 3 (:146-171): `_QUAL_ATTACK = _IN_DIST_Y && |x−pc.x| <=
  ATTACK_DIST` (28, 96 with abilities&32) ✓ port lines 987-997.
  `_QUAL_AGGRO = _IN_DIST_Y && ocsH2 && (is_facing_pc || wINw(x,1,
  view_xl_og,256))` — the port's documented wide-form approximation
  (`gap <= 256` for ocsH2, `gap <= 128` for the view window) stands as
  recorded; the mod-flag QUESTION (which case ships) is settled: case 3. ✓
- ShieldAI case 0 (IronKnuckle_update_ShieldHB_idx.gml:1-25): off-row guard
  tracks the PC height ((pc.yt+10) >= yt → LOW), same-row reads the attack
  button with mask `3 >> is_ver(id,71,1)` (ver 1 = 50%, else 75%) ✓ port
  `_irkn_shield` 1048-1052 exactly. The case-1 delay-shield machinery is
  UNSHIPPED — correctly absent from the port. ✓
- AttackAI case 0 (:202-219): tokens / `counter & 63` window / `_RAND & 15`
  → counter=32 re-window / the `_RAND&1`-coin + `_RAND&4`-vs-dHeld stance
  pick ✓ port 1013-1029.
- **One micro-divergence found**: the in-range duel pace square wave reads
  `g.counter1 & 64` (IronKnuckle_update.gml:187) — the GLOBAL frame counter
  (all IrKns pace in phase) — while the port read its instance `counter`.
  Fix: `GameObj.gcounter1 & 64`.

## (b) SpikeTrapD `_Depth` — RESOLVED = 160; fold + port z (real visible gap)

- `dm_TILE_DEPTH` is a CONSTANT table: dl_TILE_DEPTHS literals 128,144,160,
  176,224,240,256,272 and their negatives (g_Create.gml:777-793 extracted =
  ZALiA-src g_Create.gml:1560-1648); the naming loop (i=1 pass) yields
  BG01..BG08 = the positives, FG01..FG08 = the negatives (`if (_depth)` is
  GML-1.4 truthiness `> 0.5` → negatives take the FG branch — the same
  ruling as the REFUTED Geldarm note; the src comments say exactly
  "positive +/negative −"). **dm_TILE_DEPTH["BG03"] = 160**, cross-checked
  by the author's own hardcoded `"_Trigger_Depth160"` (MazIs_A_2.gml:1053).
- Consumer: SpikeTrapD_init2.gml:4 `Spike_depth = val(dm_spawn[dk+"_Depth"],
  depth)` then :57 `GO_depth_init(Spike_depth + 1)` → the authored MazIs
  up-firing floor rows draw at GM depth **161** — between BG06/BG07
  (240/256, behind them... in front of them) and BG02 (144): in FRONT of
  the back-wall/window layers, BEHIND the front wall/pillar/floor-art
  layer. That's what hides the retracted shaft so the spikes "emerge".
- Port today: spike z_index 30 > every BG layer z (layer_i 0..7) → the
  buried shafts draw OVER the floor art in all 6 authored rooms (161/162 +
  the :1158/:1193 rooms) — a real, visible layering divergence → FOLD.
- Extractor gap: `_data1 = "_Depth" + string(val(ds_map_find_value(
  g.dm_TILE_DEPTH, "BG03")))` doesn't fold → MazIs_161's extras carry
  None and MazIs_162's carry a STALE `_Trigger_Position010001C0` (the
  unresolved var kept its previous value). extract_spawns.py already has
  the `_Depth` named handler (→ `depth` field); only the map lookup fold
  is missing.

## The changes
- [x] A1. enemy_walker.gd: IrKn pace wave `counter & 64` →
      `GameObj.gcounter1 & 64` (IronKnuckle_update.gml:187 g.counter1);
      header comment gains the confirmed-defaults citation.
- [x] B1. scripts/extract_spawns.py: constant `DM_TILE_DEPTH` (BG01-08 /
      FG01-08 from g_Create:777-793) + ev() pre-fold of
      `val(ds_map_find_value(g.dm_TILE_DEPTH, "KEY"))` (and the bare form).
      Regen spawns.json; diff-gate = ONLY the obj-209 MazIs rows gain
      `_Depth160` extras + `depth: 160`.
- [x] B2. spike_trap_d.gd: `TILE_DEPTH_NAME` table +
      `z_for_gm_depth(scene_root, gm_depth)` — z = max z_index of the
      drawn tile layers whose GM depth (name tag BGxx/FGxx) > gm_depth
      (tie resolves over via tree order; none deeper → −1); main.gd
      SpikeTrapD dispatch applies it when the row authors `depth`
      (GO_depth_init(Spike_depth + 1) → gm_depth = depth + 1).
- [x] P. pins (probe_enemy_ai: ik_ pace-wave-source + shipped-defaults
      literals; probe_palace: sd_ BG03=160 table pin, z_for_gm_depth on a
      fake layer stack, spawns.json MazIs_161/162 depth-160 data pins).
- [x] V. regen diff-gate + suite 7/7 + MazIs_161/162 soaks + export +
      DEFERRED (:555 tick, :1250 tick) + HANDOFF + memory.

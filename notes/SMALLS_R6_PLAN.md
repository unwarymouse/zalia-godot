# Smalls batch R6 (task #187): FASTER MOVEMENT + [P] cosmetics + MASK gate + assets

STATUS: `[ ]` open · `[~]` coded, unverified · `[x]` verified.

User-set 2026-07-16. Leader-researched, all claims GML-cited.

## Research findings (the load-bearing facts)

**S1 FASTER MOVEMENT (DEV TOOLS row 15)** — a two-stage cheat:
- The row toggles `DevDash_state` 0↔1 = ARMED (DevTools_update:264
  `!sign(...)`; value text draws `sign()` → OFF/ON, Draw_DevTools:95);
  persisted raw (`_DevDash_State`, save_game_pref:34 — the port already
  saves/loads it, options_menu.gd:694/:738).
- The DASH itself = Input_GameTesting.gml:8-14 (called every frame from
  g_Step): while `GP_Other6_held && DevTools_state && DevDash_state &&
  !app_paused && !pc.ogr` → state = 2, else `sign(state)`. GP_Other6
  default = 32776 = **gp_shoulderrb (RIGHT TRIGGER)**, gamepad-only
  (Input_Create:74). `!pc.ogr` = GROUNDED (ogr 0 = grounded).
- The only consumers are the cucco caps (`== 2`, PC_update_1:361/:370) —
  already live. So: un-dim the row + port the RT-hold promotion.

**S2 Halloween `_mob_pal`** (p_Room_Start.gml:184-270): in Halloween rooms
of the 8 THEME_TOWNS, the 4 mob palette rows starting at PI_MOB_ORG (=
ORG, RED, BLU, PUR — p_init:183-192 order) splice to a fixed spooky ramp:
ORG [VLT1,VLT2,YLW4,BLK1], RED [VLT1,ORG3,BLK1,BLK1], BLU
[RED3,ORG4,BLK1,BLK1], PUR [VLT1,PNK3,BLK1,BLK1]. Applies in `_Town_House`
rooms AND `_Town_Outside` rooms (except _Old_Kasuto outside, :255); other
room kinds (basements) get none (:261). The port's mob materials are
CACHE-KEYED variants (game_obj.gd:838 — the "_t" town set precedent), so
the old "shared statics" blocker dissolves: add a "_hw" variant.

**S3 cucco/disguise palettes** (the #183 [P]): GM draws the whole PC
through the row set in update_Pallete_1a:1-62 — cucco = PI_CUCCO1 `+
sign(items & 8192) + sign(spells_active & 1)` (ring/shield tiers, same
offsets as PC1→3), disguised-cucco = PI_DISGUISE_CUCCO. Authored rows
(p_init:763-766 + the :997-1007 assembly): CUC1 [WHT1,ORG2,GRN3,BLK1],
CUC2 [WHT1,ORG2,RED3,BLK1], CUC3 [WHT1,ORG2,BLU3,BLK1], CUC5 (disguise)
[WHT1,RED3,BLK1,BLK1]. **Current port defect**: the _WRB chicken art rides
`Player._pal_mat` (W→skin-tan, R→tunic-green, B→hair-brown) — a tan
chicken with a green comb; the disguise flip-book inherits the same wrong
map. The HUMAN costume (PI_DISGUISE_PC = PAL_PC_C) stays on the skin
system — the recorded #179 true-color-skin deviation owns the human PC.

**S4 LockedDoor open anim** (LockedDoor_draw:5-7 + _udp:15-19): the two
`SPR_2A` end-halves draw at drawY ∓ `openYOff` with the face at drawY;
`openYOff = 16 − counter` → over the 18-frame ceremony the halves
CONVERGE into the middle (top slides down c px, bottom up c px, face
static, halves drawn under the face), then the door vanishes with the
spark. The port's current anim = a whole-door rise (locked_door.gd:194).

**S5 held-item cucco mirror** (Item_update.gml:53-67, sub_state_HELD):
narrow items (ww<16): human `X -= ww_`; cucco `X += ww_ * -xScale`
(facing mirror); plus `Y -= sign(pc_is_cucco())` (1px raise).

**S6 pause MASK/BOTTLE gate** (PauseMenu_udp.gml:394): item icons for bits
512 (MASK) and 2097152 (BOTTLE) draw only when `quest_num > 1`. The
AllKey quest reposition (:455) is N/A — the port's ITEM tab is its own
GM-inspired layout. Port gate reads SaveGame.quest_num (the "ZELDA" seam).

**S7 MiniGameA seat** — **N/A**: the minigame system is unported
(npc.gd:1373 DEFERRED row). The GM behavior for the record: minigame
start STRIPS the cucco/fairy form (spells_active &= -9 + spell flash,
MiniGameA_update:5-11) and seats at `yb - (16 >> pc_is_cucco())` (:16).
Parks with the minigame row.

**S8 asset completeness** (measured): sprites extracted 6,391 PNGs
(727 sprites, 8.3 MB) vs 687 shipped; sounds extracted 498 files (302 MB
incl. music) vs 430 shipped — the memory "7%/13%" stat was stale on the
sound side. Copy the missing-by-basename files into
`godot/assets/sprites_all/` + `godot/assets/sounds_all/` (packed, unused,
zero player-visible change) via a rerunnable script that reports counts.

## Phases

- [x] P1. **FASTER MOVEMENT**: un-dim `dt_dash` (value = ON/OFF from
      `sign(DevFlags.dash)`, desc = hold-RT usage), toggle
      `DevFlags.dash = 0 if sign() else 1` in _adjust/_activate (pref
      already wired); main.gd per-frame promotion verbatim: RT held
      (axis > 0.5) && DevFlags.state && DevFlags.dash && gameplay unpaused
      && player grounded → dash = 2 else sign(dash). (S)
- [x] P2. **Halloween mob ramp**: extract_palettes.py adds
      `"mob_halloween"` (diff-gate: all existing keys byte-equal);
      `GameObj.halloween_town_mob` static flag set at populate under the
      GM room qualification (house theme, or non-house non-basement
      outside when town != _Old_Kasuto); apply_mob_palette "_hw" key
      variant reading the new set. (S-M)
- [x] P3. **Cucco palettes**: extract_palettes.py adds `"pc_cucco"`
      {cucco1/2/3, disguise} rows; player.gd `_pal_variant()`/material
      builder gains cucco keys — while `is_cucco`, c_to W/R/B/G = the
      tier row (1 + sign(items&8192) + sign(spells_active&1));
      disguised-cucco = the CUC5 row (covers the flip-book). (M)
- [x] P4. **LockedDoor converge anim**: _draw rewritten to the GM
      3-piece model — halves at local y `counter` / `32 − counter`
      (openYOff = 16−counter), face static at 16, halves under the face;
      closed = counter 0. (S)
- [x] P5. **Held-item cucco mirror**: the Player._draw hold block gains
      the cucco X facing-mirror + 1px raise. (S)
- [x] P6. **Pause MASK/BOTTLE quest gate**: _draw_item_tab skips bits
      512/2097152 while SaveGame.quest_num < 2. (S)
- [x] P7. **Asset completeness**: scripts/complete_assets.py copies
      missing-by-basename sprites/sounds into assets/sprites_all +
      assets/sounds_all; run + `--headless --import`; counts recorded
      here. (S script, M import time)
- [x] P8. **Verify**: pins (ui: dt_dash row live + MASK gate; player:
      cucco tier material colors + disguise row; enemy/obj: _hw mob
      variant colors), suite 7/7, soaks (`--halloween` town,
      `--cucco`, palace door), export, DEFERRED/HANDOFF updates. (M)

## Verification (2026-07-16)

Suite 7/7, 0 SCRIPT ERROR. 14 new r6_ pins (ui: dash row live+disarmed,
MASK/BOTTLE gate both quests, mob_halloween rows + _hw material on/off;
player: cucco variants 10-13 + PAL_CUC1 colors) + the stale dt_ dim pin
updated. Soaks clean: TownA --halloween, WestA_022 --cucco, PalcA_041
(locked door). Build exported 2026-07-16 11:25 PM (~330 MB — +30 MB from
the completeness assets).

## Recorded N/A + notes

- MiniGameA seat parks with the unported minigame (S7 above).
- AllKey pause reposition: port tab layout is its own (S6).
- Human Halloween/Bulblin costume palette: stays on the skin system
  (deviation #179 — deliberate).
- GM pref quirk kept: `_DevDash_State` saves RAW (can persist a 2
  mid-hold; heals on the next promotion frame).

## P7 results (fill at run time)

- sprites copied: 5,927 PNGs across 264 sprite dirs -> assets/sprites_all (7.8 MB)
- sounds copied: 78 files -> assets/sounds_all (27 MB)

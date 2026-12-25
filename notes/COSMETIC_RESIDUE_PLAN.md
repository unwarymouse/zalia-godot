# COSMETIC RESIDUE PLAN — the 7 known cosmetic gaps (2026-07-11)

Leader plan of record. Standing context: the USER GM-FIDELITY RULING
(2026-07-11) — "the final beta is a faithful port of the GM game" — so every
item here resolves TOWARD GM, no felt-gates. Three parallel Opus agents
C1/C2/C3, disjoint fences, research→plan-update→code→verify each. STATUS
lines = ground truth; agents update their own section only. Each item's
citations were already gathered by prior agents (pointers below) — RE-VERIFY
them in the GML yourself before coding; never guess.

## FENCES (hard rules; nothing else is running)
- **C1 owns**: npc.gd, palette.gd, tests/probe_palace.gd, §C1 STATUS lines.
- **C2 owns**: enemy_tyell.gd, tile_world.gd, the Gellzem class file (find it
  — Gellzem shipped in SPAWN_EXTRAS), tests/probe_enemy_ai.gd, §C2 lines.
- **C3 owns**: game_obj.gd, main.gd, cutscene_gameend_1b.gd, ui/*,
  tests/probe_ui.gd + tests/probe_player.gd, §C3 lines.
- EVERYONE: any other file = report exact patches. DEFERRED.md / HANDOFF.md
  = report text. Probe literals from GML only. Kill only your own PIDs.
  If a suite failure traces into a sibling-owned file: wait ~10 min, re-run
  once, report as a sibling observation.

## C1 — NPC palette shade-variants + the Moblin townsperson
### C1.1 PAL_NPC_* shade-variant strings
DEFERRED §Towns (L4 residual): NPC_6 masters author the `PAL_NPC_PUR4`
variant string (NPC_init2:218) and _EastA_25's Bill gets `"_Palette"+
PAL_NPC_BLU1` (East_A:569, consumed GameObject_create:140-144). The port's
fixed mob sets model palette CLASSES only. TASK: decode what the PAL_NPC_*
strings DO in GM (find their tables — likely p_init / palette data; how a
"PUR4"/"BLU1" differs from the base set), then extend Palette/mob-material
generation to those shade rows and thread the two authored sites. If the
census shows more PAL_NPC_* sites game-wide, thread them all (census first).
STATUS: DECODED + CODED (C1). A "palette" = 48-char hex = 8 colors (WRBGYMKC)
×6 hex (color_str); build_pal fills the 4 meaningful W/R/B/G slots = exactly the
port's 4-color mob palette. PAL_NPC_* = p.* consts (p_init.gml:776-788); C_* ints
are byte-order R=lo/G/B=hi (VERIFIED: C_RED3=#D82800, C_PUR3=#8000F0 match the
port mob sets). Decoded W/R/B/G rows: BLU1(:778)=[#FCBCB0,#2038EC,#010101,
#010101]; PUR1(:780)=[#FCBCB0,#8000F0,#010101,#010101]; PUR4(:785)=[#FCBCB0,
#A7A9A7,#44009C,#010101]. CONSUME: `_Palette` extra → data_spawn:352-357 →
GameObject_create:140-144 strReplaceAt overwrites the room's palidx slot +
change_pal (room-wide in GM; port models it per-NPC = the observable). CENSUS
(exhaustive): 2 authored `_Palette` spawns — Bill East_A:569 (NPC_9 v10, DK090A,
BLU1, PIc) + Barb West_A:722 (NPC_1 v1, DK010C, PUR1, PId); + 1 init2 forced —
NPC_6 masters (obj142 Finn v1 / Tony v2, both Town_A) PUR4. Port data keeps the
`_Palette` value as a null extra at its slot → keyed the 2 by GML identity
(obj+ver+dlg). CODED: palette.gd npc_variant_material() + npc.gd apply_gm_palette
threads all 3. FINDING (out of this fence → DEFERRED): p_Room_Start:135-141 loads
PAL_NPC_SET1 into TownA mob slots so ALL TownA RED/PUR/BLU NPCs differ from mob
by the flesh W-slot — a room-palette-assembly change that also recolors town mobs
(C2/C3 territory); surfaced, not done here.
### C1.2 TownA_075 forced Moblin sprite
DEFERRED §Towns: NPC_init2:53-55 forces sprite 415 (`_MOBLN`) on that
townsperson; port draws generic villager art (palette already right: PUR).
TASK: thread the sprite override through NPC.make/CHAR_DIRECT-style path
(sprite 415 = resolve via sprites_order/meta; ship frames via
extract_sprites.py if absent). Census: does any other row use the forced-
sprite mechanic? Thread all found.
STATUS: DECODED + CODED (C1). `_MOBLN` = is_ver(id,145,3) = NPC_9 ver3
(NPC_init2:24-25) → NPC_init2:53-55 `_sprite = 415`. Sprite 415 (sprites_order)
= spr_NPC_Moblin_1a_1, 16×32 origin (8,16) = the placement origin → draw_off
(0,0) (standard sheet, no offset). CENSUS (exhaustive): exactly 1 forced-sprite
row — East_A:1754 (NPC_9 v3, x104, `_PI`+PId=PUR, DK010D) in room `_EastA_6B`
whose TILE key is TownA_075 (set_rm_data:1749 cross-area tile borrow) → hence the
"TownA_075" label. Port keeps that spawn under tiles["TownA_075"].spawns (obj
NPC_9 v3, pal PUR) and _populate_spawns reads tiles[scene].spawns, so the port
DID render it as a generic hash-fallback villager with the correct PUR palette
(matches the DEFERRED note). The other is_ver forced sprites (533 sign/invis/
splsq, fairy) are already modeled. Palette already correct (mob PUR2 == port
mob_field PUR, room forces PAL_MOB_SET4 at :1750). CODED: shipped the PNG
(extracted → godot/assets/enemies/spr_NPC_Moblin_1a_1_0.png) + npc.gd make()
NPC_9-v3 branch loads it.

## C2 — Tyell modeling tail + Gellzem nudge
### C2.1 EastA_022 glove-crumble tint
DEFERRED §L4.2 residual: the glove-smash crumble (TileWorld ANIM 160) plays
bgr1-tinted on the shared runtime layer; GM plays it at the brick's own
depth (= BGR2 in EastA_022). TASK: route the break-anim for cells whose art
lives on a per-palette sibling layer (enemy_tyell.gd `L_TYELL_<pal>` from
L4) through that layer/material. PalcG rooms must stay bit-identical.
STATUS: DONE. GM proof: break_block.gml stores brick `_DEPTH =
dl_TILE_DEPTHS[dg_RmTile_Break>>8]` in anim slot col 6; tile_anim_change_frame
.gml:20-23,39 redraws each crumble frame (authored `_depth=-1`, tile_data_init
:421) at that depth via tile_change_1a → crumble plays at the brick's OWN
layer/palette (EastA_022 depth 144 = BGR2). CODE: tile_world.gd smash_block
captures the L_TYELL_<pal> layer's material at the smashed cell BEFORE the
erase sweep, threads it to spawn_anim → the anim draws on a per-material anim
layer instead of the shared bgr1 runtime layer. PalcG (BGR1) → bgr1 anim layer
= bit-identical palette. Pinned probe_enemy_ai _l4_tyell_palette_checks.
### C2.2 Tyell disguise hidden-in-dark bit + depth-as-layer-choice
enemy_tyell.gd header deviations: the disguise tile's HIDDEN=1 →
tile_visibility gating is not modeled, and `_Data01` depth is keyed off pal
rather than modeled as a layer CHOICE. TASK: re-read tile_change_1a +
scene_enter_add_tiles + tile_visibility for what GM authors; model the
hidden bit (dark-room Tyells should vanish/appear per brightness like other
HIDDEN tiles — check whether any authored Tyell room is dark); implement
depth→layer selection properly IF it can diverge from pal (prove it can't
for shipped rooms → then document-as-exact is acceptable, pin it).
STATUS: DONE. HIDDEN bit: Tyell_init2:65,71 authors the disguise tile with
`_HIDDEN=1` → tile_change_1a:54-56 tile_hidden_update_1a → tile_visibility
(hide 01 = invisible in dark, visible when lit). ALL 3 authored Tyell rooms
are dark-class (EastA_022/PalcG_031/PalcG_035 ∈ scene_dark, class 1) so the
bit MATTERS. CODE: enemy_tyell.gd now ALWAYS relocates the disguise onto
L_TYELL_<pal> with meta hide_val=1 and registers it with TileWorld, which
polls rm_brightness and toggles visibility (solidity unchanged — still a solid
invisible wall, GM-exact). Depth-as-layer-choice: PROVEN exact — p_init.gml
:685-704 gives depth 128→BGR1, 144→BGR2 (idx=(depth-128)/16 +PI_BGR1); the
authored `_PI` == depth-palette for all 43 shipped spawns (EastA=BGR2/144,
PalcG=BGR1/128 default), so pal-keyed model can't diverge. Pinned:
EnemyTyell.depth_to_bgr(128/144) + the room census in probe_enemy_ai.
### C2.3 Gellzem eye-HB x-nudge
DEFERRED §Enemies: GM offsets the 4px eye hitbox ±1 by flip; port centers
it. TASK: find the GML site (Gellzem_update/GOB hb tables), apply the
flip-side nudge, pin both facings.
STATUS: DONE. GM site = Gellzem_update.gml:26-40 (NOT a static HB table). Per
eye i: sc=sign_(~i&1) → +1 even / −1 odd; base xx = x−(EYE_W>>1) = xl (x=xl+4
via BodyHB, EYE_W=8 spr_Eye_2a); ±1 sway nudge `xx += sc*(xScale==sc)` where
xScale = (g.counter1&16)?+1:−1 (Geldarm_udp:6-13, set via update_EF11 at the
TOP of the frame). hb_x = even: xx−1+(EYE_W−EYE_HB_W)=xx+3; odd: xx+EYE_HB_XOFF
=xx+1 (EYE_HB_XOFF=1, EYE_HB_W=4, init2:49-51). Net (both facings): hb_x = xl +
(3 if even else 0) + (1 if flip). Port centered all at xl+2 — WRONG for every
eye. CODE: enemy_emplace.gd _gellzem_eye_hb(i) helper (uses counter&16, the
draw's existing sway proxy) replaces the inline `Rect2(xl+2,…)`; pinned both
flip states × both parities in probe_enemy_ai AREA IX.

## C3 — text palette ladders + global-frame anim sync
### C3.1 Credits/font 3-slot text palettes
DEFERRED §GameEnd: GM text draws through 3-slot palette ladders (credits:
title PNK4→WHT1, names BLU4/VLT3/VLT2→WHT1, from p_init BGR ints — W8
converted to single colors). TASK: decode GM's text-palette model (how the
font sheet's slots map; which UI texts use ladders beyond credits — dialogue?
HUD?), implement multi-slot font tinting (shader or per-slot recolor like
Palette.mob_material), and restore the credits ladders exactly. Scope to
where GM actually uses ladders — cite each.
STATUS: DONE (C3, 2026-07-11). MODEL: draw_text_.gml draws each glyph via
draw_sprite_ under pal_swap_set(palette_image, PI); spr_Font1 (sprite 649) glyphs use
exactly 2 index colors — WHITE(255,255,255)=base slot0(W) BODY, BLUE(0,0,255)=base
slot2(B) DROP-SHADOW (base order "WRBGYMKC", p_init:3-46). Credits write a 3-slot string
at get_pal_pos(PI)=PI*PAL_CHAR_PER_PAL+1 via change_pal(strReplaceAt(pal_rm_new,_,PAL_LEN
=18,PAL#)) (GameEnd_1B_update:306-407) → white→slot0(_C1), blue→slot2(_C3); red/slot1(_C2)
unused by glyph. PIs: title=PI_MOB_PUR, names=PI_GUI1, staff=PI_MOB_BLU (init:65-79).
LADDERS (init:55-79, GM BGR int→RGB): TITL white PNK4#A80010→PNK3#E40058→PNK2#FC74B4→
WHT1#FCFCFC, blue PNK4→PNK4→PNK4→PNK3; NAME white BLU4#0000A8→VLT3#2038EC→VLT2#5C94FC→
WHT1, blue BLU4→BLU4→BLU4→VLT3; STAF/header white WHT1 blue GRY3#747474 (static PAL1);
THE_END + clear-label default PI_GUI1=build_pal(WHT1,RED3,VLT3) (p_init:747) → white WHT1
blue VLT3. Port DROPPED the shadow (font/gNN.png = white body only), so W8's single colors
lost slots. CENSUS of text LADDERS (temporal palette animation): the CREDITS are the ONLY
one. spell_unaffordable_pi/spell_futile_pi (p_Room_Start:315-6) are PERMUTATIONS (state-
selected, not ladders). Static 2-tone default text game-wide (HUD/dialogue/menus PI_GUI1 =
white+VLT3 shadow) is a real gap but NOT a ladder → DEFERRED, not this batch. FIX: ADDITIVE
UIFont.draw_2slot (shadow atlas assets/ui/spr_Font1_shadow.png + white body, per-string
colors, no shader); rewire cutscene_gameend_1b.gd text; pin ladder colors in probe_ui.
CODED (owned files only): scripts/extract_font_shadow.py bakes the blue drop-shadow →
assets/ui/spr_Font1_shadow.png (53 glyphs, 424×8); ui_font.gd +draw_2slot(body,shadow)
+_shadow_glyph slicer (additive, existing draw() untouched); cutscene_gameend_1b.gd all 8
text draws → draw_2slot with GM slot0/slot2 colors (shadow derived from body's ladder
index). VERIFIED: probe_ui 7 new checks (shadow ladders, STAF/GUI shadows, PAL4 pairing,
atlas slices 8×8, 'A' = 21 shadow px) GREEN; suite 7/7 GREEN 0 SCRIPT ERROR; credits soak
WestA_059 14000f clean. DEFERRED (new, NOT a ladder → not this batch): default PI_GUI1 text
game-wide is 2-tone white/VLT3 in GM but single-white in port (drop-shadow missing on all
HUD/dialogue/menus) — general felt change, route UIFont.draw() through draw_2slot(VLT3).
### C3.2 Global-frame animation sync (g.counter1)
DEFERRED §Enemies: GM animates enemies off the global g.counter1 so same-type
enemies animate in LOCKSTEP; the port uses per-instance counters. TASK:
locate the port's animation-counter reads (game_obj.gd draw/anim helpers +
any enemy overrides), introduce the shared frame counter (main already has a
per-frame tick — expose it the way GM's g.counter1 works, incl. its wrap),
and switch the GM-lockstep consumers to it. CAREFUL: some counters drive
BEHAVIOR (Barba seg_xoff uses `counter` as the g.counter1 proxy — behavior
must stay identical); only the GM-global consumers move. Census first, list
every switched site with its GML citation; per-instance timers that GM also
keeps per-instance STAY per-instance.
STATUS: DONE — mechanism + census; enemy switches = reported patches (C3, 2026-07-11).
GM: counter1=(counter1+1)&255 per gameplay
frame (update_game_timers.gml:54), reset 0 on room entry (g_Room_Start:1014), freezes in
pause menus. FIX (my owned files): GameObj.counter1 static; main.gd increments it once per
non-frozen side-scroll frame (after sim_frozen gate, before enemy ticks) + resets 0 in
_show_scene; probe_player pins the mechanism + synthetic lockstep. Bosses are SINGLETONS →
their per-instance counter1/counter proxies (Ganon boss_ganon1:80/485, Barba seg_xoff,
Horsehead, Gooma/HelmetHead legs, ShadowLonk, Carock) are already behavior-identical and
reset at spawn — SWITCHING them would change phase → they STAY (plan's Barba warning
honored). Lockstep only matters for MULTI-INSTANCE enemies; their draw-site switches are
REPORTED PATCHES (enemy files are not C3-owned). SWITCH (GM g.counter1, cite each):
bago:133 GOB_udp_1(8); boggnipp:152 GOB_udp_1(8<<idle); fierymoa:118 FieryMoa_update:3
g.counter1&16; bossbot:142 BossBot_udp (g.counter1&16)>>4; walker:534/536 Octorok/Geru/
Moblin/Grunt_udp g.counter1&8; walker:737 Enemy_update_1:123 g.counter1&64 (BEHAVIOR wave);
blaze:203 Blaze_udp g.counter1&ANIM_SPEED (xScale); float:283 MOA/MOBY/BUBBLE (Moa_udp&16/
Moby GOB_udp_1(8)/Bubble_udp); ground:351 LOWDER Lowder_udp GOB_udp_1(8); npc.gd:1520
NPC hover (C1 file). enemy_emplace (C2 file): ARURODA Aruroda_udp !(g.counter1&4), ZORA
Zora_udp !(g.counter1&_val), BAGIN/LEEVER/GELDARM GOB_udp_1/g.counter1 — report to C2.
Already-global Engine.get_physics_frames() sites (ground:345 Stallakk, bot:230/248,
caster:312/323, walker:603/659, ambush:319) → recommend GameObj.counter1 (room-entry
reset) but already lockstep. KEEP per-instance (GM instance counter): Wosu (counter&1),
Atta (counter window), Megmat (vspd-based), Bot roll (walk_counter), FieryMoa state
(counter&3), Blaze wobble (timer). CODED (owned files): static is GameObj.GCOUNTER1 (not
`counter1` — bosses/challenges declare an instance `counter1`; GDScript forbids the shadow);
main.gd increments GameObj.gcounter1 once per non-frozen frame (after sim_frozen, before the
enemy pump) + resets 0 in _swap; probe_player pins wrap + bit-read. My edits are BEHAVIOR-
NEUTRAL (gcounter1 inert until the reported enemy patches route reads to it). VERIFIED:
suite 7/7 GREEN 0 SCRIPT ERROR; DthMt_006 (6 Octoroks) + TownA_007 soaks clean. Enemy draw
switches = REPORTED PATCHES in the C3 handoff (counter&N → GameObj.gcounter1&N; per-kind
guards for ground/float; npc.gd→C1; enemy_emplace→C2). Cross-ref: C2's Gellzem eye-HB uses
counter&16 (g.counter1 proxy) — fine as a singleton.

## GATES (each agent)
--headless --import after new class_name files; FULL canonical-7 suite green,
ZERO "SCRIPT ERROR" lines; soaks for touched rooms (EastA_022 + PalcG_031 for
C2; a town + _TownA_67/_EastA_25 for C1; the credits roll 14000f + a
multi-enemy room for C3); report = verdicts, citations, patches for fenced
files, DEFERRED text, eyeball list. Leader integrates + grand-gates + build.

## LEADER-STASHED: C3.2 enemy draw-site patches (apply + gate, then build)
Switch `counter & N` -> `GameObj.gcounter1 & N` at: enemy_bago.gd:133,
enemy_boggnipp.gd:152, enemy_fierymoa.gd:118, enemy_bossbot.gd:142,
enemy_blaze.gd:203 (all &8). Guarded: enemy_ground.gd:350-352 LOWDER-only
(`var anim := GameObj.gcounter1 if kind == Kind.LOWDER else counter`);
enemy_float.gd:283 MOA/MOBY-only; enemy_walker.gd:534+:536 (&8) and :737
(&64 — BEHAVIOR, Daira/Goriya patrol wave, Enemy_update_1:123 — playtest);
npc.gd ~:1552 hover flutter (&8); enemy_emplace.gd :748 ARURODA (&4),
:785 ZORA (& 8/4 by ver), :790 generic (&8) — KEEP Atta + Gellzem branches.
Optional Engine.get_physics_frames() sites -> gcounter1: enemy_ground.gd:345,
enemy_bot.gd:230/248, enemy_caster.gd:312/323, enemy_walker.gd:603/659,
enemy_ambush.gd:319. KEEP per-instance: Wosu &1, Atta, Megmat, Bot roll,
Deeler/Caster state, FieryMoa &3, Blaze wobble, all boss singletons.
DEFERRED texts to apply: credits-ladder RESOLVED; NEW residual = game-wide
GUI text misses the VLT3 drop-shadow (p_init:747, route UIFont.draw through
draw_2slot — felt, own gate); anim-sync mechanism RESOLVED + mask-flattening
residual (&8 vs GM &16/&32/&4) = separate item.

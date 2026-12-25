# HANDOFF ARCHIVE — sessions 21 through 32g (frozen 2026-07-16)

The full session-banner history moved out of HANDOFF.md when it was
consolidated after the in-scope backlog emptied. Nothing here was edited —
this is the verbatim stack for archaeology. The live resume doc is the
repo-root HANDOFF.md.

---

# ZALiA Port — Session Handoff (2026-07-16, session 32 → next)

> ## ✅ SESSION 32g: HALLOWEEN H2-H6 SHIPPED — the theme is COMPLETE (task #180)
> Suite 7/7 (0 SCRIPT ERROR); 16 hw_ pins; town/prop/starsky/off-season
> soaks; extractor diff-gates byte-identical; fresh build 8:22 PM. With the
> costume (32f) this closes the LAST in-scope OTHER row — **the in-scope
> backlog is now EMPTY except the playtest gate (#155)**.
>
> With IT'S HALLOWEEN? = YES (auto-ON every real Oct 31): the 7 towns get
> a twinkling night sky + moon, autumn-recolored room art (8 bespoke town
> ramps + house variants), flickering jack-o-lanterns and skulls where
> authored, the shelf trophy in the TownA_024 house becomes a pumpkin,
> town music swaps to a per-session shuffled pool (incl. two Castlevania 2
> tracks), signs read GHOST TOWN OF RAURU etc., townsfolk have a 25%%
> Castlevania costume chance, EVERY town house can pop a harmless
> trick-or-treater (35%% Bot), and Link wears his costume (32f). BONUS
> year-round fidelity: the authored night skies (DthMt etc.) now render —
> GM never gated those on Halloween, and the port had never drawn them.
>
> **Eyeball**: flag ON -> tour Rauru: black sky w/ twinkling stars + the
> moon top-right, orange/violet town art, spooky sign, costumed villagers,
> spooky lines, different music per town; enter a house (recolored, the
> ceiling sky persists via the interior rule) and talk — a harmless
> monster may pop out; MazIs_166 has authored pumpkins. Flag OFF: all of
> it vanishes BUT DthMt_000's star sky stays (year-round, GM-true).

> ## ✅ SESSION 32f: player DISGUISE costume + the Halloween flag (task #179)
> The HALLOWEEN dependency shipped (suite 7/7, 0 SCRIPT ERROR; 7 dg_ pins;
> town walk-through + palace soaks w/ `--halloween`; fresh build 8:00 PM).
> Plan = notes/DISGUISE_COSTUME_PLAN.md. SCOPE (research-proven, 4 Opus
> agents + leader verification): the DISGUISE is separable from the CUCCO
> player mode — the costume ships; the chicken moveset/spell/rage stays
> parked (its Halloween guards are a no-op without the cucco spell).
>
> **What ships**: the "IT'S HALLOWEEN?" OTHER row (auto-ON every real
> Oct 31, GM-verbatim; pref `_Halloween01`); with it ON, Link wears the
> costume in the 7 quest-1 towns — the skin atlas's Body02 row + a
> per-room-random head style (both were shipped in the atlas all along),
> poses clamped to idle/walk/crouch, and the SWORD IS BLOCKED while
> costumed (GM truth). Rooms with breakable tiles disarm it. Recomputed
> every room entry, never saved.
>
> **Eyeball**: OPTIONS → OTHER → IT'S HALLOWEEN? = YES, then enter any
> town street: Link renders in the costume with one of two mask heads
> (re-rolled per room), walks/crouches normally, CANNOT stab, and talks
> to NPCs fine; houses keep the costume; palaces/OW never show it; NO =
> zero delta anywhere. The rest of the theme (sky/pumpkins/music/
> dialogue/costume townsfolk/palettes) = the HALLOWEEN slices below.

> ## ▶ NEXT TASK: code the HALLOWEEN slices (plan READY, no code written)
> Session 32e researched "IT'S HALLOWEEN?" with 4 Opus agents and wrote
> **notes/HALLOWEEN_THEME_PLAN.md** — full GM truth (auto-ON every real
> Oct 31; NIAO decor pool: procedural StarSky + Moon + Jackolanterns +
> Skulls + trophy→pumpkin swap; shuffled 6-track town-music pool incl. two
> Castlevania 2 tracks; ~48-key spooky dialogue remap; 25% Castlevania NPC
> costumes; all-towns candy houses w/ non-hostile monsters; 8-town palette
> re-skin) + the port design (halloween.gd flag + niao.json/_halloween_remap
> extractor additions + night_sky_layer/halloween_props + the audio/dialogue
> /townsfolk branches). Execute as H1-H6 + P/V (2-3 slices; H6 palette
> re-skin last). SCOPE FLAG for the user: the PC disguise/cucco-moveset arm
> is recommended DEFER (depends on the parked cucco systems). After
> HALLOWEEN the in-scope OTHER backlog is EMPTY — only the playtest gate
> (#155) remains.

> ## ✅ SESSION 32d: GEE SHIPPED — the GraphicsEffectsEditor (task #177)
> The retro-shader pipeline + its config menu are in (suite 7/7, 0 SCRIPT
> ERROR; 24 gee_ pins; TownA/PalcA `--gee` soaks; fresh build 7:15 PM).
> Plan = notes/GEE_SHADER_PAGE_PLAN.md (all boxes verified; one SUPERSEDED
> note — the sim IS frozen under gui_state_GEE, g_Step.gml:76).
>
> **Pipeline** (scripts/gee_effects.gd): an FX CanvasLayer between the game
> canvas and the UI (raised to layer 10) running the GM chain —
> Saturation/Brightness -> Scanlines -> Bloom -> Blur — as verbatim canvas
> shaders over the screen texture; HUD/menus stay unshaded. Master ships
> OFF. DETAIL 2-4X flips the window to canvas_items scaling so the effects
> get true sub-game-pixel resolution (GM's surface-scale mechanism).
> **Menu** (ui/graphics_effects_menu.gd): OPTIONS -> OTHER -> GRAPHICS
> EFFECTS EDITOR opens the GM accordion (its own gui_state; closing returns
> to GAMEPLAY, not the options menu — GM quirk kept). All 16 parameters,
> per-param fine/medium(CTRL)/large(SHIFT) steps, eager pref saves, RESTORE
> = boot snapshot, the inverted+mirrored scanlines slider. Prefs GM-verbatim
> incl. the nested _Graphics_Effects_Preferences blob.
>
> **Eyeball**: OPTIONS -> OTHER -> GRAPHICS EFFECTS EDITOR; turn EFFECTS
> STATE ON — the game behind the menu blooms/scanlines instantly and edits
> preview live. Walk around with effects on (HUD must stay clean/unshaded),
> try DETAIL 2X-4X (scanline density changes), toggle each effect, RESTORE
> ALL DEFAULTS, close (drops to gameplay), reopen after a restart (prefs
> persist). Also confirm the game LOOKS IDENTICAL with the master OFF (the
> default) — the layer flip only happens while enabled.
>
> Remaining in-scope backlog: HALLOWEEN theme only (+ the playtest gate
> #155, sessions 28-32d).

> ## ✅ SESSION 32b: hygiene smalls — IrKn mod-flags CONFIRMED + SpikeTrapD `_Depth` folded (task #175)
> Both DEFERRED tails closed (suite 7/7, 0 SCRIPT ERROR; 7 new ik_/sd_ pins;
> MazIs_161/162/168 soaks; regen diff-gate exact; fresh build 6:33 PM).
> Plan = notes/HYGIENE_IRKN_SPIKED_PLAN.md.
>
> **IrKn mod-flags**: the shipped defaults (AggroAI 3, band −7..47,
> ShieldAI 0, AttackAI 0 — last-write-wins in init_mod_control_props) match
> the port on every consumer; the only real divergence found was the duel
> pace square wave reading the instance counter instead of the GLOBAL
> g.counter1 — fixed, so all Iron Knuckles now pace in phase like GM.
>
> **SpikeTrapD `_Depth`**: resolved dm_TILE_DEPTH["BG03"] = 160 (constant
> table; the author hardcodes the same value elsewhere). The extractor now
> folds it — 17 MazIs floor-spike rows (161/162/168/169) regained their
> authored draw depth — and the port maps GM depth 161 into the scene z
> ladder: the retracted spike shafts now hide BEHIND the front wall/floor
> art and visibly "emerge" through it, instead of drawing over the room art.
>
> **Eyeball**: Maze Island rooms 161/162/168/169 (the up-firing floor-spike
> gauntlets): while retracted, the spikes should be invisible (hidden under
> the floor art) and rise up through it on the cadence; Iron Knuckle duels
> look the same as before (the pace-wave phase shift is subtle).
>
> Remaining in-scope backlog: HALLOWEEN theme + GEE shader page (own
> slices) + the standing playtest gate (#155, sessions 28-32b).

> ## ✅ SESSION 32: Cutscene_ShadowBoss_1 — the Shadow pre-fight intro (task #174)
> The last unported quest-1 cinematic shipped (suite 7/7, 0 SCRIPT ERROR;
> 12 new sb1_ pins; 3 PalcG_064 soaks incl. the full quest chain to
> _WestA_00; fresh build BELOW). Plan = notes/SB1_PREFIGHT_INTRO_PLAN.md.
>
> Walking into the Great-Palace arena now plays the whole GM intro: the
> camera latches at the arena centre and Link locks up; the Triforce Keeper
> (with his pedestal triforce pulsing beside him) blinks out and vanishes;
> a long white flash lands on a deep-violet sky (C_MGN3) while Link
> strobes; the whole room art AND the boss black out to silhouettes
> (build_pal C_BLK1 over the boss + every BGR palette) and the music dies;
> the Shadow then leaps up-and-right OUT of Link (damage pose, vspd −4 /
> hspd 19), lands, crouches in wait — battle music hits and control
> returns as the duel arms. The blackout + violet sky persist through the
> fight (they are the flash-restore target, so mid-duel casts restore the
> violet exactly like GM) and reset on any room re-entry. The keeper is
> untalkable while the intro owns him (GM sub_state 1) and stays gone
> afterward; the already-defeated re-entry skips straight to the SB2
> Triforce-ceremony replay as before.
>
> **Eyeball**: enter PalcG_064 fresh (Great Palace, the mirror-duel arena)
> and watch the intro: old-man blink-out → flash → violet-sky silhouette
> room → the Shadow moulding out of Link → crouch → music + fight. Check
> the room art blacks out COMPLETELY (no colored leftovers), the violet
> sky stays for the whole duel (cast REFLECT mid-fight: the flash should
> restore violet, not grey), dying and re-entering replays the intro with
> restored room colors, and the post-win Triforce ceremony still runs.

> ## ▶ NEXT TASKS (user-set 2026-07-13, fresh session)
> 1. **Cutscene_ShadowBoss_1 pre-fight intro** (task #174) — the last
>    unported quest-1 cinematic: obj 285, camera latch at the arena, the
>    Shadow moulding out of Link, BGR blackout
>    (`Cutscene_ShadowBoss_1_update.gml`; DEFERRED entry near :1242). The
>    ShadowLonk fight itself already works — this is the presentation beat
>    before it. Research → plan doc → code → suite → PalcG_064 soak.
> 2. **Hygiene smalls** (task #175) — (a) IrKn AggroAI/ShieldAI mod-flag
>    defaults, UNVERIFIED tail (DEFERRED :555): prove the port hardcodes
>    match GM shipped defaults, fix or tick; (b) SpikeTrapD `_Depth` extra
>    (DEFERRED :1250): MazIs_161 + 5 rooms carry a runtime dm_TILE_DEPTH
>    draw-depth the extractor can't fold — resolve the value, check the
>    port z-layering, fold or record. Verify-then-act on both.
>
> Remaining in-scope backlog after these: HALLOWEEN theme + GEE shader page
> (both own slices) — plus the standing **playtest gate** (task #155):
> everything from sessions 28-31b awaits eyes; the eyeball lists live in the
> session banners below, entry point notes/PLAYTEST_CHECKLIST.md §A. Also
> waiting on the user: the MazIs Blooby stationary-vs-patrol GM eyeball
> (DEFERRED sub-item).


> ## ✅ SESSION 31b: GAME FONT + MARK HIDDEN OVERWORLD EXITS (OTHER rows)
> The two feasible deferred OTHER rows shipped (suite 7/7, 0 SCRIPT ERROR;
> 15 new gf_/hx_ pins; WestA/TownA/PalcA + --owcell OW soaks; fresh build
> BELOW). Plan = notes/OTHER_ROWS_FONT_SPARKLE_PLAN.md.
>
> **GAME FONT**: GM ships 8 interchangeable 8x8 fonts (spr_Font1 +
> spr_Font4..10) — all share the charset AND the white-body/blue-shadow
> 2-slot model, so the drop-shadow generalizes. New extract_game_fonts.py
> bakes 16 body/shadow sheets; `UIFont.game_font` swaps the glyph source
> (font 0 = the shipped atlas, zero-risk default) and EVERY 8x8 text draw
> follows — HUD, dialogue, pause, level-up, credits — while the 6x6 menu
> fonts stay fixed, exactly like GM. OTHER row cycles 0-7, persists as
> `_Game_Font`.
>
> **MARK HIDDEN OVERWORLD EXITS**: the 29 authored `_Hidden_Exits_Help`
> cells extracted to ow_hidden_exits.json; new OWHiddenExits node ports the
> Overworld_udp sparkle verbatim (32-frame visible windows w/ 50%-random
> off-gaps, ±1px jitter re-rolls, 24-solid + 8-blink cadence, the 3-sprite
> pop ladder with scale flips). Lives beside the boots sparkle in the OW
> lifecycle; row persists as `_Overworld_Mark_Hidden_Exit`, default OFF.
>
> **Eyeball**: OPTIONS → OTHER → GAME FONT: cycle it and ALL game text
> (HUD numbers, dialogue, pause) should restyle instantly, including each
> font's own violet drop-shadow; font 0 = the classic look. MARK HIDDEN
> OVERWORLD EXITS ON → on the world map, tiles hiding secret exits (29 of
> them — e.g. around the deserts/forests) pulse a small white pop sparkle
> in bursts. HALLOWEEN + GEE remain the only unported OTHER rows (own
> slices).

> ## ✅ SESSION 31: BOSS-LEDGER CLOSE-OUTS + OPTIONS LEFTOVERS (items 1-4)
> User-set batch (suite 7/7, 0 SCRIPT ERROR; 21 new pins fz_/dj_/dt_/ot_/cs_;
> TownA/PalcA/WestA soaks clean; fresh build BELOW). Plan =
> notes/BOSS_OPTIONS_TAIL_PLAN.md.
>
> **Items 1/3/4 = verify-then-tick (docs only, all claims code-checked)**:
> the BOSS_CHAIN §4-8 remainder had FULLY shipped across BM1/BM2/W5-W7 +
> tails 8/9 (DEFERRED:524 ticked w/ citations; BOSS_CHAIN carries a close-out
> note); Ganon2 SpikeBall disintegrate was ALREADY covered (its slots spawn
> standard Projectiles; projectile.gd:354 seeds 242); the Ganon counter1
> proxies free-run (top-of-tick, verified) and SUMMON6 timing is equivalent
> by construction — both re-recorded as conscious keeps.
>
> **Item 2 = the code.** (a) DEV TOOLS 1:1 page: the GM 19-row page is a
> real options sub-page (new DevFlags registry; HitboxOverlay grew the
> layers: perf FPS+mem, cs sensor dots, XY cross, OG 256x240 cam outline,
> enemy HP text, frame counters, exit rects, solid-tile tint; COMPLETE
> DUNGEON MAPS = pause-map show-all; rows 0/2/9 persist under the GM pref
> keys; SPRITE OUTLINES / UNIQUE TILES / ADD ITEMS CHEAT / FASTER MOVEMENT
> (cucco-scoped!) / PALETTE EDITOR rows dim w/ reasons). The debug panel
> keeps BACKSLASH/=. (b) Custom skins: `custom_playercharacter_graphics/`
> next to the exe, up to 4 `Char_Creator.png` full-sheet images (16x7 64px
> cells), appended after the 44 built-ins, file-backed textures; options
> SKIN page + BY credit pick them up. (c) Three GM OTHER rows: BACKGROUND
> COLOR BLACK ONLY, STAB FRENZY (full charge/latch/auto-restab/half-speed
> model, needs the SWORD item), FEATHER DOUBLE JUMP (jump_tokens +1 with
> the FEATHER). All default OFF → zero default-behavior change. GAME FONT /
> HIDDEN OW EXITS / HALLOWEEN / GEE stay deferred w/ verified consumers.
>
> **Eyeball**: OPTIONS → DEV TOOLS shows the 19-row GM page (toggle
> HITBOXES/HP/EXITS etc. and see the overlays in-game; dim rows show their
> reasons). OPTIONS → OTHER gained the 3 rows — turn STAB FRENZY on (needs
> the sword upgrade item), hold Attack ~1.5s and Link should chain-stab at
> half walk speed; DOUBLE JUMP + the feather = a mid-air jump; BLACK BGR
> blacks the sky. Drop a `Name_Creator.png` skin sheet in
> custom_playercharacter_graphics/ next to ZALiA.exe and it appears in
> PLAYER SKIN.


> ## ✅ SESSION 30 TAIL 9: UNIFIED PC-PROJECTILE CLANKS TO GM (FIRE react_proj>>8 + silent beam)
> Closes DEFERRED lines 121 + 122 (suite 7/7, 0 SCRIPT ERROR; EastA_077 +
> PalcF_033 + TownA_007 FIRE-cast soaks clean; fresh build **11:10 PM**, 301 MB). Plan =
> notes/PROJECTILE_CLANK_UNIFY_PLAN.md. GM source: GOB_body_collide_pc_proj.gml
> — one `react_proj>>8 & _BITS` branch (beam=bit1, fire=bit2) that STOPS +
> disintegrates the projectile, is SILENT, and shoves the enemy 12*facing.
>
> - **FIRE now clanks** (`player_flame`): the flame gained the `react_proj>>8 &
>   BIT_FIR1` branch — it STOPS + disintegrates off armored bodies (the ~55
>   `0xFF00` clank foes + the Node2D bosses via a boss-group scan) instead of
>   phasing through, and shoves the enemy 12. Added a beam-style disintegrate
>   sparkle (Disintegrate1/2). Bubble-wake `extinguish()` still frees at once.
> - **Beam clank now GM-exact** (`player_beam`): dropped `_StrikeSolid` (GM
>   body-clank is silent — the `_HitShield` clank is the shield path only) and
>   added the enemy pushback (12*facing) it was missing. Node2D bosses clank
>   silent + no push (they don't slide).
>
> **Eyeball**: cast FIRE at an armored enemy (Iron Knuckle, Wizzrobe, a fencer's
> shield, or risen Barba) — the flame should visibly STOP and sparkle out at the
> enemy instead of flying through, and nudge it back. Firing the sword BEAM at
> the same enemies: same visible stop+sparkle, and the enemy gets shoved — but
> now SILENTLY (no more metal-clank SFX on the body-clank; the shield block still
> plays `_HitShield`).

> ## ✅ SESSION 30 TAIL 8: NODE2D BOSSES ON THE react_proj BEAM FRAMEWORK + DEATH-SOUND FIX
> Closes DEFERRED line 120 (suite 7/7, 0 SCRIPT ERROR; PalcF_033 Barba +
> PalcG_021 Thunderbird soaks clean; fresh build **10:33 PM**, 301 MB). Plan =
> notes/BOSS_REACT_PROJ_PLAN.md.
>
> The death CEREMONY for Barba/Thunderbird was already wired (BM1: director
> start_death→death_tick strobe→chain-kill→explosion→gate). The residual gap:
> the PC sword **beam couldn't clank off them** — they're `Node2D`, and
> `PlayerBeam` skips any node that `is not GameObj`, so beams flew straight
> through. Fixed: both bosses now carry `react_proj = 0xFF00` (combat.json =
> GObjData) + a `beam_rects()` provider; `PlayerBeam.tick` scans the `boss`
> group for non-GameObj nodes and clanks the beam off them (`react_proj>>8` →
> `_spend()` + `_StrikeSolid`, GM GOB_body_collide_pc_proj), no HP loss —
> consistent with the ~55 GameObj clank enemies. GameObj bosses (Ganon1/2/3
> etc.) stay excluded; their scripted endings own the beam.
>
> Also fixed a real copy-paste bug: both bosses played `_PC_Death` (the
> **player** death sound) on the killing blow → now `_EnemyDeath` (GM
> damage_gob.gml:14, matching the GameObj death path).
>
> **Eyeball**: fire a full-HP sword beam at Barba (rise from the lava) and at
> Thunderbird — the beam should visibly STOP and sparkle out (disintegrate) at
> the boss instead of passing through, without denting its HP (only the sword
> head/face hit wounds them). On the killing sword blow you should hear the
> enemy-death sound, not Link's death jingle.
>
> Two parallel sub-items DEFERRED (roster-wide, not per-boss): the FIRE
> projectile has no `react_proj>>8` clank for ANY enemy; and GM's beam
> body-clank is silent while the port plays `_StrikeSolid` roster-wide.

> ## ✅ SESSION 30 TAIL 7: GM 32-UNIT HP/MP + CENTRAL STAT-RESTORE + GAME-WIDE DROP-SHADOW
> Both user-set items shipped (suite 7/7, 0 SCRIPT ERROR; side/palace/OW soaks
> clean; fresh build **9:37 PM**). Plan = notes/STAT_UNITS_AND_SHADOW_PLAN.md.
>
> **(a) Game-wide GUI drop-shadow** — `UIFont.draw()` now lays the recovered
> VLT3 (#2038EC) shadow slice under every 8x8 glyph (GM PI_GUI1 =
> build_pal(WHT1,RED3,VLT3), p_init.gml:747) via the C3.1 shadow atlas.
> Layout-neutral (same advance); all 39 draw() sites inherit it. `draw_small`
> (options 6x6) stays flat — spr_Font2/3 are single-tone white, GM never
> shadows them. **Eyeball: dialogue / HUD numbers / pause / level-up text
> should read 2-tone (white body + a thin violet shadow) — check legibility.**
>
> **(b) HP/MP → GM 32-per-container scale.** The port ran 16/container
> (HP_MAX 64) while combat.json `enemy_damage` is the GM 32-scale table
> applied raw (tier-4 = 96) — the player was HALF as durable as the damage
> rows assume. Now: `get_stat_max = (cont_pieces div 3) * 32`, start **3
> containers = 96 HP/MP**, cap **288**; `_HEART`/`_MAGIC` items are ONE PIECE
> (3 = +1 container) — the old whole-container model gave 3x the max HP the
> spawn tables intend. New central `Player.update_stat_restore()` (verbatim
> update_stat_restore.gml: gradual +2/parity HP/MP timer fills + PENDANT
> items&16384 passive MP trickle + _CursorSpellMenu keepalive) runs in the
> gameplay tick; LIFE spell seeds `timer_hp += 48` gradual (was instant +32);
> HUD cell = 32; save persists cont_pieces (old saves derive (max/16)*3);
> NewKasuto gate = GM `cont_cnt_mp() >= 8`. **Divergences kept**: start 96
> (up from 64); crystal ceremony stays an instant full-heal (save checkpoint);
> large jars still flat +16. **Eyeball: HP feels tougher / survives hits that
> used to near-kill; container pieces need 3 to add a heart; LIFE + jars +
> the healer house fill the bar gradually with the restore chime.**
>
> level_up_menu needed NO change — its own parity counter fills to HP_MAX
> (mirrors GM's mod_STAT_RESTORE_1 counter0-during-menu path), scales for free.

> ## ✅ SESSION 30 TAIL 6: LEVEL-UP MENU CHROME = GM
> level_up_menu.gd's draw rebuilt to the GM window (suite 7/7; combat-grind +
> town soaks clean; fresh build **8:45 PM**): ts_Menu01 TSRC frame with the
> NEXT/UP header box + its T-junctions (Create:78-103), section separators at
> rows 4/9/14/19, the REAL level pips (spr_icon_sword_1b/bottle_1a/shield_1a
> = SPR_ICON 678-680) + the real selector arrow (689), the stacked NEXT/UP
> label, GM positioning (get_menu_x ≈ x 224 +56 two-page, y 62 — was
> screen-centered), and contents that reveal DURING the slide like GM's
> partial surface. Eyeball: bank enough XP to pop the menu — it should look
> like the GM window (framed box left-of-centre-right, sword/bottle/shield
> pip rows, arrow cursor, WILL GO UP under the selected stat, the leveled
> stat's pips blinking through the ceremony while its NEXT cost ticks up).

> ## ✅ SESSION 30 TAIL 5: DISINT FLASH + DOOR SPARK + ANIM MASKS + TOWN PALETTES
> Four more DEFERRED slices closed (suite 7/7; TownA/PalcA_041-door/EastA
> soaks clean; fresh build **8:21 PM**):
> - **Projectile disintegrate flash**: blocked/terrain'd shots now flash the
>   GM 361/362 sprite pair 12-16 frames before dying (Projectile_step:14-40;
>   shared `start_disint`, seeds 242/244/242) instead of vanishing instantly.
> - **LockedDoor open spark**: the GOC-229 poof (counter 240, 16 frames) now
>   pops at the door base when the unlock ceremony ends.
> - **Anim-sync mask un-flattening**: FieryMoa/BossBot &16, Boggnipp
>   8<<idle, Bagin per-substate cadence + the GM yScale somersault on its
>   leap, fairy flutter &4, RestoreFairy bob on g.counter1, Myu back to its
>   instance counter&12. Geldarm writhe kept per-instance (Gellzem pairing).
> - **TownA = PAL_NPC_SET1**: palettes.json `mob_town` (flesh #FCBCB0
>   W-slot on RED/BLU/PUR, BLU = violet #2038EC); apply_mob_palette routes
>   TownA scenes there. Eyeball: townsfolk flesh-toned, blue villagers
>   VIOLET, and the NPC_2 gag's Ache/Bot recolor with them (GM-true).

> ## ✅ SESSION 30 TAIL 4: FENCER CADENCE + PROJECTILE TIERS + PC-FIRE REWRITE
> Three DEFERRED combat slices closed (suite 7/7; EastA-autostab + PalcB-boss
> soaks clean; fresh build **7:58 PM**):
> - **Fencer guard cadence = STALE ENTRY, verify-then-act**: every live
>   fencer already guards GM-exactly on the PC's ATTACK press (duel Geru /
>   IrKn / Stalfos / Fokka); the flagged 8-frame Down-poll was DEAD CODE —
>   deleted, zero behavior change.
> - **Projectile contact tiers SHIPPED — old ledger claim WRONG**: GM loads
>   every GOC's attack_level from the data grid (GO_set_prop_values:7-8);
>   Projectile.ATK_LV now applies combat.json's real tiers (axe 4, mace1 5,
>   bolo 3, soundwave 4, fireball1 2, spear 2, ...). FELT: axes/maces/wizard
>   waves hit MUCH harder — GM/NES-true, not a bug.
> - **PC FIRE flame REWRITTEN**: it's the PC-proj FIRE mode, not the enemy
>   Flame1 — a STRAIGHT 2.0 px/f flame (updateX only: no gravity/friction/
>   floor roll, flies through terrain like the beam) that dies leaving the
>   256-wide OG window; y-flip flicker on counter1&4; the wrong _Cast_Spell
>   at spawn removed (GM plays only the fire crackle). Eyeball: stab with
>   FIRE on — the flame should fly straight and level to about a half-screen
>   and vanish, crackling, flickering.

> ## ✅ SESSION 30 TAIL 3: R2 GAMEPLAY SMALLS (projectile 8×16 + corpse window)
> Both DEFERRED behavioral slices SHIPPED (entries updated in place; suite
> 7/7, EastA_053-autostab/PalcA_012-boss/MazIs_145 soaks clean; fresh build
> **7:35 PM**):
> - **Projectile mask 8×16**: both projectile.gd collision rects (shield/
>   body `me` + reflected-wave-vs-caster) now use GM's mask-529 box — 8 wide
>   × 16 TALL at (xl, yt) (GO_set_sprite_index:4-5). Behavioral pin: a body
>   12px under a shot's top now takes the hit. FELT change: shots are a full
>   tile tall — crouch/head-graze interactions go NES-true.
> - **Death corpse window**: dying enemies stay DRAWN, stun-strobing, for
>   the first 13 explosion frames (can_draw_self = timer≥24,
>   state_EXPLODE_step:58-65) — death_body_visible() gate across all 18
>   enemy `_draw`s; poofs/XP moved to a DeathFX CHILD so they layer OVER the
>   corpse un-strobed (GM GameObjectB_Draw order). BONUS: fixed the latent
>   `_explo` cache-shape collision between boss_explo_draw and death_draw
>   (boss shower now uses its own `_explo_flat`). 5 cw_ pins.
> - Eyeball: kill an Octorok — the body should flash colors for ~1/4 s with
>   poofs bursting over it, THEN vanish into the poof; duck under Octorok
>   rocks/Zora fireballs — a shot at head height should still clip a
>   crouching Link like the NES.

> ## ✅ SESSION 30 TAIL 2: MAGICAL KEY HOUSE REVEAL CUTSCENE SHIPPED
> ENIGMA's one deferred sub-feature (cutscene_build_house_1) is in — plan =
> ENIGMA_SPELL_PLAN §9, DEFERRED entry ticked. Cast ENIGMA in New Kasuto's
> street (TownA_027): pc_lock + the 10×16 Magic-Key house rises one row per
> 4 frames (GM MKH_TSRC_DATA decode, BGR4-materialed L_MKH layer, art-only),
> _BridgeCrumble per step, completion at ctr 68 opens the _TownA_1400 door
> (new main.gd `opened_exits` runtime override; per-visit like GM).
> Re-entering with ENIGMA still last-cast auto-rebuilds (GM-true). 5 mkh_
> pins; suite 7/7; headless end-to-end proof (`--scene=TownA_027 --play
> --castspell=64` → "MKH: house built (ctr 68)"); fresh build **7:16 PM**.
> NOTE for soaks: bare `--scene=` runs are the FLY VIEWER — add `--play`
> (+ `--spawncell=`) for a live Link. Eyeball: cast SPELL(ENIGMA) in New
> Kasuto → the house should rise from the ground over ~1 s with the crumble
> tick, then its door admits you to the Magic Key room (_TownA_6A).

> ## ✅ SESSION 30 TAIL: EXTRACTOR HYGIENE (ev() residue + dungeon_maps regen)
> Both DEFERRED tooling items SHIPPED (entries updated in place, all
> diff-gated, suite 7/7 zero SCRIPT ERRORs, fresh build 2026-07-12 6:56 PM):
> - **ev() residue CLOSED**: extract_spawns.py folds global sprite handles
>   (G_INT + **sprites_order.txt — the REAL sprite-id space; sprites.json
>   array order is NOT it**), sign_(cond) (GM >0→1 else −1), viewW/viewH,
>   and an `_AgroDistance` extras branch (before `_Distance` — substring
>   trap). Regen delta = exactly 4 sites: Ganon1 arena spawn (PalcH_064)
>   −768/512 → **224/376** GM-true; `_EastA_3A00` exit return col 0 → 50;
>   7 MazIs_145/146 Snaraa spawns regain **agro_distance 456** and
>   enemy_snaraa.gd consumes it (was const 192). New DEFERRED note:
>   SpikeTrapD `_Depth` extras stay unresolvable (runtime dm_TILE_DEPTH;
>   port z is fixed — cosmetic only).
> - **dungeon_maps.json regen**: delta = the predicted drift — PalcG gains
>   the two PalcG_064 ShadowLonk-connector entrances (pages 5/7), PalcH
>   drops the bogus `PalcH_255` artifact. MAP-tab pins green.
> - Eyeball list: MazIs Snaraa rooms (snakes should now lunge from nearly a
>   full screen away — 456px), the Great-Palace map page connector doors,
>   EastA_058's middle exit drop-back position, and (quest-2-gated) the
>   Ganon arena statue spawn.

> ## ✅ SESSION 30 (2026-07-12): OPTIONS PARITY PHASE D — AUDIO SETS SHIPPED (leader-coded)
> Plan of record = `notes/OPTIONS_PARITY_PLAN.md` §Phase D (D1-D5 STATUS
> lines = truth, all DONE). **The full GM multi-set audio system is live**:
> - **D1 extractors**: NEW `scripts/extract_audio_sets.py` → `godot/data/
>   audio_sets.json` (585 add_sound_data rows / 90 themes / 49 music themes /
>   13-set list incl RANDOM + RANDOM-CUSTOM; the battle for-loop literally
>   unrolled; exc01/exc02 flags, Wyng loop windows, rando gates, _Loop 0)
>   + 339 alt files copied (~275 MB); extract_music v3 adds
>   `exception_rooms` (98) to music.json — Default themes/rooms diff-gated
>   byte-identical. FINDING: alt SFX gaps are GM-TRUE (snd_ZeldaII_FDS_
>   PCDamage isn't in the build — GM's asset gate fails too; FDS = music only).
> - **D2 engine**: NEW `scripts/audio_sets.gd` (AudioSets: resolve w/
>   _Default fallback, RANDOM pools w/ rando1 25%/rando2 gates + Qualified,
>   re-pick only on theme change per Audio_Room_Start:124-130); main.gd
>   `_theme_entry` (Default path byte-identical), exc01 roadside-room
>   redirect (OW-area branch only — data-proven all 98 rooms have
>   town/dungeon=0), per-track volume, Wyng single-file loop-window seek
>   service, exc02 jingle resume + 0.5 s fade; GameAudio set-overlay for SFX.
> - **D3 row live**: ◄► cycles 13 sets w/ GM percentage carry on the playing
>   stream (intro semantics exact); prefs `_Music_Set`/`_Audio_Random_Custom`.
> - **D4**: the CUSTOMIZE RANDOM AUDIO page (rows/sub-menus/3-state
>   indicators/START toggles/SPACE+pad-Y preview/footer legend), reachable by
>   confirming the row on RANDOM-CUSTOM. GM's Qualified index-space mismatch
>   (page = _Track_Music idx, resolver = unique idx) replicated + commented.
> - **D5**: 20 `aud_` pins in probe_ui; suite 7/7 ZERO SCRIPT ERRORs; soaks
>   title/side/OW on Default PLUS Wyng-side / Random1-OW / RandomCustom-town /
>   Niko-title (via a temp `_Music_Set` pref) all clean. GOTCHA logged:
>   AudioStreamWAV wants `loop_mode`, not `.loop` (Wyng ships .wav — caught
>   by the alt-set soak). Fresh **build/ZALiA.exe 2026-07-12 6:32 PM =
>   301.2 MB** (alt banks +130 MB packed — GM ships them all).
> - AWAITING playtest: O-menu → AUDIO SET cycling mid-song (FDS/Niko/Zelda1/
>   Isabelle/Nomaph x5/Wyng), Wyng intro→body loop seam, jingle-resume on an
>   alt set (grab an item mid-town-theme), RANDOM/RANDOM-CUSTOM + the
>   customize page, prefs persistence across restarts.

> ## ✅ SESSION 28 TAIL + SESSION 29 (2026-07-11/12) — PLAYTEST IS LIVE AND "SURPRISINGLY PLAYABLE" (user)
> Everything below this block happened after the mega-slate wrap, all gated
> (suite 7/7, zero SCRIPT ERRORs, per-batch soaks):
> - **COSMETIC WAVE C1-C3 + integration DONE** (plan = notes/COSMETIC_RESIDUE_PLAN.md,
>   all STATUS DONE + the leader-stash applied): PAL_NPC shade variants exact
>   (masters PUR4/Bill BLU1/Barb PUR1), Moblin townsperson sprite, Tyell
>   hidden-in-dark + crumble tint + depth proof, Gellzem eye nudge, credits
>   2-slot text ladders (the font's DROP-SHADOW slot was missing entirely —
>   shadow atlas shipped), global anim lockstep (GameObj.gcounter1, 22 sites).
> - **PLAYTEST ROUND 1 DONE** (user's 7 combat reports; plan+research =
>   notes/PLAYTEST_R1_DEFECTS.md): PC shield = the REAL ShieldHB + react_shield
>   classes (axes/maces = GM-TRUE conditional on the _SHIELD item/REFLECT —
>   flagged to the user); Stalfos permanent skull shield + downstab POGO;
>   Wosu random speed + against-motion side (a first-tick clobber); beam
>   range 200px→GM 62px + pierce; ALL items fall (t7 R2-D11 SUPERSEDED);
>   key-door 18f pc_lock ceremony w/ hurtability. 3 residuals in DEFERRED.
> - **DEBUG TOOLING SHIPPED** (ui/debug_menu.gd + main.gd, debug-gated, zero
>   gameplay effect): INS tab = mouse-select + arrow NUDGE (±1/Shift ±8) +
>   live authored-vs-current DELTA readout + LOG →
>   `screenshots/alignment_log.txt`; TLS tab = item/spell checkboxes,
>   brightness override slider, quest-flag viewer/toggler; status bar shows
>   `via <exit> → <room> entry <exit>` per transition. BACKSLASH = panel,
>   `=` = crosshair, DEL = pause-while-typing.
> - **Fresh build/ZALiA.exe = 2026-07-11 9:06 AM** (162.9 MB; contains ALL of
>   the above). alignment_log.txt is the new defect-intake channel: the user
>   nudges misaligned objects in-game and hands over the log.
> - **PLAYTEST ROUND 2 OPEN** (plan = notes/PLAYTEST_R2_DEFECTS.md): R2-D1
>   DONE — the title never animated: the W4 frame-count music model skipped
>   GM's FIRST crawl reset (body-loop start = silent-stream position 0,
>   update_TitleScreen.gml:7-16); title_screen.gd:177 `>`→`>=` fires k=0 at
>   intro end (8.5 s) → logo scrolls in and rests at y=0, story crawl ~34 s
>   later, ~60 s cycle. R2-D2 DONE — MaskWideView boot pillarbox ported
>   (112px bars, peel 0.25px/f when the logo starts rising; boot-only,
>   Start kills it; 4 msk_ pins). R2-D3 DONE — FileSelect fairy cursor was
>   4px right/8px low: spr_FairyA/B have origin (4,8) that GM draw_sprite_
>   honors (fairy top = doll top). R2-D4 DONE — title sword 8px right/32px
>   low: same origin class (16x64 origin (8,32); GM anchor (256,164) → true
>   top-left (248,132), user's debug pointer (255,196) = the blade's
>   bottom-center to the pixel). R2-D5 DONE — HUD meter HEAD art had its GM
>   blue frame stripped (the bar's left wall lives in the head tile); both
>   head PNGs rebuilt from extracted masters w/ the container's normalize
>   map (#FFFFFF→#FCFCFC, #0000FF→#2038EC). R2-D6 DONE — death explosion
>   is a MIRROR PAIR (GOB_draw_death_explosions xscale ±1 — the art is a
>   half-burst), 1A/1B by timer window (8..23), gcounter1&4 y-flip,
>   one poof per 16px height; corpse-visible window (timer>=24) logged in
>   DEFERRED §Enemies. R2-D7 DONE — projectile art sat 8px right of its
>   hitbox: the facing mirror pivoted about 16 on 8-wide art (all projectile
>   sprites are [8,16,4,8] = the mask-529 geometry; GM art top-left =
>   (xl, yt+1)); pivot→8 + DRAW_YOFF 1. NEW DEFERRED: GM projectile hitbox
>   is 8x16 (mask), port collides 8x8 — behavioral slice. R2-D8 DONE —
>   knockback model made GM-exact: only the 13 GOB_update_1 consumers slide
>   (Enemy_update_1 generics/Stalfos/IK/Geru/Fokka/Fokkeru/Doomknocker/
>   Stallakk/Stalfoon/Zora/Aruroda/Guma/standing bosses); the 19
>   stun-freeze families (Bot/Octorok/Ache/Bago/Moa/Tektite/BubbA/...)
>   now FREEZE in place — mid-air HANG — w/ interactions live
>   (GameObj.stun_freeze_tick + per-kind pushback gates across 11 enemy
>   files; full censuses in PLAYTEST_R2_DEFECTS §R2-D8). Fresh build =
>   **2026-07-12 3:10 PM**.
> - **OPTIONS PARITY CAMPAIGN A-C DONE (2026-07-12, leader-coded, NO agents —
>   user directive; plan = notes/OPTIONS_PARITY_PLAN.md, all STATUS lines =
>   truth)**: the O-key menu is now the GM screen — Phase A: GM window
>   (translucent 0.9 sheet + TSRC frame + info divider + row-reveal anim +
>   footer descriptions w/ ◄► arrows + 6x6 Font2/Font3 baked into UIFont)
>   + FULLSCREEN STATE / APP SCALE rows ('F' + CTRL+G global chords,
>   update_game_window_1a), DEV TOOLS row → the debug panel, AUDIO SET
>   display row, RANDO greyed. Phase B: **the port gained GAMEPAD support**
>   (GameInput GM defaults DPad/A jump/X attack/Start pause/Select magic-
>   cast; keyboard unchanged) + the EDIT CONTROLS remap page (GM swap
>   semantics, `_Input_Preferences`). Phase C: **PLAYER SKIN system** —
>   extract_pc_skins.py (44 sheets + data/pc_skins.json in PC_init order),
>   PCSkins registry, player.gd sheet swap (skin 0 = shipped atlas) + the
>   GM Shield02/Sword02 ITEM ROWS fidelity fix, options row w/ BY credit +
>   palette-baked walk preview, `_PC_Sprite_Set` pref. 5 skn_ pins.
>   Phase D (audio sets) = dispatch-gated, NOT started. Gate: suite 7/7
>   per phase + side/OW/title soaks 0 SCRIPT ERRORs; fresh build =
>   **2026-07-12 5:20 PM** (171.1 MB). GOTCHA (documented): headless soak
>   flags MUST follow a `--` separator — main reads
>   OS.get_cmdline_user_args(); without `--` the game boots the TITLE lane
>   and never quits (the "hung soak" was invocation error, not a
>   regression).
> - **USER GM-FIDELITY RULING (standing)**: the final beta = a faithful port;
>   felt-gates resolve toward GM. Applied: dialogue-tick, knight HP 48, abs()
>   exit heights, palettes.
> - **NEXT MENU**: ➊ ~~OPTIONS PARITY PHASE D~~ DONE (session 30, top
>   banner). ➋ continue the playtest
>   (checklist §A/§G + re-test the R1/R2 fixes; axes/maces through the basic
>   shield are GM-TRUE, not a bug) — intake = playtest reports +
>   screenshots/alignment_log.txt → fix rounds (R3, ...). ➌ the three cited
>   slices: TownA NPC palette SET (flesh W-slot, DEFERRED §Towns), game-wide
>   GUI text drop-shadow (DEFERRED §GameEnd tail), anim-sync residuals incl.
>   grunt-pose/duel-wave behavior rulings (DEFERRED §Enemies). ➍
>   conscious-deviation RE-AUDIT vs the ruling (Batch-0 style verify pass
>   over every open DEFERRED deviation). ➎ smalls: Magical Key House
>   cutscene, ShadowBoss_1 intro, dungeon_maps resync, level-up chrome,
>   Halloween arm, blocked-shot/door-spark visuals, fencer guard cadence,
>   death-explosion corpse window, projectile 8x16 hitbox slice. ➏
>   ARCHITECTURE ENDGAME (main.gd dissolution). PARKED: quest-2 everything,
>   Anarkhya, replay.

> ## 🌊 SESSION 28 (2026-07-10) — THE MEGA SLATE + DEFERRED BATCHES (read first)
> **Plan of record = `notes/MEGA_SLATE_PLAN.md`** (5 campaigns, waves W1-W8,
> per-wave STATUS one-liners = ground truth). Research = 6 docs in
> `notes/unported_mechanics/` (AUDIO, TITLE_FILESELECT, GANON_FORMS, OW_TAIL,
> POLISH_BUNDLE, EXTRACTOR_V2). All coding on sub-agents (user directive:
> FABLE default; batches 0-2 were explicitly Opus). Gate standard held all
> session: full suite green, ZERO SCRIPT ERRORs, no strays.
>
> **STATE AT HANDOFF:**
> - **W1-W6 DONE** ✅ (each gated 7/7+): W1 extractor v2 (combat.json +52
>   objects/41 corrected; 62 exit types; 11 dead cross-area doors revived incl
>   the GREAT-PALACE CONNECTOR `_EastA_6500→_PalcH_600` — soak-proven both
>   ways). W2 audio (extract_sounds.py; 22 files; keepalive/fire mechanisms;
>   GannonLaugh fixed) ∥ polish-A (Zora/Aruroda pace, SpikeTrapD phases, drop
>   fall+bounce, 168-regen block, town door-leaf art, healer drain). W3 OW
>   tail (View&2 28 scenes; BOOTS OCEAN EXPLOIT FIXED → 410 authored cells;
>   bait; FALL SCENES; hammer ladder + boulder circle) ∥ polish-B (boss
>   anchor audit + side-flips — FELT; per-area stats; wizard case-2 teleport;
>   SpRoA edge streams). W4 title lane (Mode {TITLE,FILE_SELECT}; 3-slot
>   FileSelect + REGISTER + save migration; GM continue rule; Options menu;
>   goto_title; fast paths preserved) ∥ challenges (PalcF_028 Bot-mural
>   shape puzzle + real falling BlockB; MazIs waterfall recede). W5 Ganon1
>   Moai (summon ritual/floor-pound fight; enemy_damage rows 9-15 data bug
>   fixed). W6 Ganon2 advancing wall (crystal weak point, 3 projectile slots).
> - **W7 DONE** ✅ (survived 2 host crashes + a spend-limit cut via transcript
>   resumes): NEW boss_ganon3.gd — the real `_PalcH_22` slime+skull final
>   battle (3 rounds, rock-rain sky, rotated wall-cling darts, THUNDER freeze
>   + FIRE burn hooks, ENIGMA Bot-eject hook gated) + the room-21 cameo +
>   victory→`game_end_state=1` forced door to `_WestA_3B`; the single-skull
>   boss_ganon.gd stand-in DELETED; 75 gn3_ pins in probe_enemy_ai.
> - **W8 DONE** ✅ — **THE GAME IS FINISHABLE**: quest-1 Triforce ceremony
>   (cutscene_shadowboss2.gd, GM-exact ladder), Zelda wake
>   (cutscene_gameend_1a.gd + zelda.gd), curtain/kiss/THE END/credits/
>   quest-clock tableau (cutscene_gameend_1b.gd, 24 entries verbatim incl.
>   "PROGRAMER"), post-credits → title. Proven hands-off in ONE soak:
>   ShadowLonk kill → ceremony → North Castle → Zelda wake → kiss → credits →
>   title. Ganon3's quest-2 arrival uses the same receiver (pc_lock
>   GM-persistence patch leader-applied to boss_ganon3.gd). **SCOPE RULING
>   (user)**: the Ganon chain is quest-2-only in GM; built anyway,
>   reachability stays quest-2-gated. 68 ge_ pins (probe_palace) + 17
>   (probe_ui); quest clock = fixed-1/60s deviation (DEFERRED §GameEnd).
> - **RESIDUE R1+R2 DONE** ✅ (parallel Fable agents, leader-integrated): R1 =
>   real Tyell brick camouflage/tile-break + the IDL1 128f gate
>   (leader-landed), Wosu far-cull, Rebonack riderless horse, ShadowLonk GM
>   8-hit duel + 255 death-fall (the invented explosion/1000-XP REMOVED),
>   Barba/Thunderbird dark-room dimming; Gooma overlay 365 = GM DEAD CODE
>   (mod flag 0 — no change, ledger corrected). R2 = Hylian glyph tablets +
>   BOOK-translate chord, the Bagu/Talo/fairy item hand-off chain, NPC_2
>   Ache/Bot gag, boulder-circle wizard hints, Riverman/Ache/Bot real art +
>   the Triforce-Keeper (leader-applied W8 patch C in npc.gd), GM NPC census
>   vs LIMIT 8. Plans = notes/residue/RESIDUE_R{1,2}_*.md (the R2 doc has a
>   leader addendum: its complex Talo/gag/tablet probe pins are still TO
>   AUTHOR — the report's sketch was unverified).
> - **DEFERRED BATCHES 0-4 DONE** ✅ (user-ordered, Opus 0-2 / Fable 3-4):
>   B0 ledger hygiene (22 verified ticks — DEFERRED.md is TRUSTWORTHY again);
>   B1 react_sword masks APPLIED (FELT: Tektite/Zora/Magnot clank, Wizzrobe
>   sword-inert; fire-bit fix `&1`→`&2`) + torch crackle + THUNDER-teach
>   confirmed (Old Kasuto); B2 audio semantics (jingles stop→resume music,
>   town-intro re-arming, per-area OW themes, THUNDER chord, fire keeps
>   crackling through dialogue — the old title was inverted); B3 boss DRAW
>   sweep (FLIP POLARITY WAS INVERTED on 4 bosses; Rebonack rider re-layered;
>   Thunderbird 8px + real palettes; all 7 on the Horsehead pattern); B4
>   smasher PC-riding+shake, raft gate (verified obtainable PalcC_017)+bob+
>   sway (DistantWater = GM dead code), dark-rooms Phase 2 light-gated tiles.
> - **GRAND WRAP DONE** ✅ (2026-07-10 late session): grand gate 8/8 green,
>   0 SCRIPT ERRORs, no strays; probe_batch4 FOLDED into probe_palace (46 b4_
>   checks, re-verified green) and deleted — the suite is the canonical 7
>   files again; **consolidated playtest checklist =
>   `notes/PLAYTEST_CHECKLIST.md`** (W7/W8/R1/R2 eyeball tables verbatim +
>   pointers for W1-W6/batches/session-27); **fresh `build/ZALiA.exe`
>   exported** (2026-07-10 10:31 PM, 162.9 MB, 0 export errors; note: a
>   piped `Select-Object -First N` KILLS a running godot export — capture to
>   a variable instead); memory updated.
> - **POST-SLATE TAIL ALL DONE (2026-07-11)**: ENIGMA (all 9 spells) + the
>   full L1-L4 leftovers wave (notes/LEFTOVERS_PLAN.md, every STATUS DONE) +
>   the **USER GM-FIDELITY RULING** ("the final beta = a faithful port of the
>   GM game; felt-gates resolve toward GM") executed: dialogue-tick patch
>   APPLIED (enemies move during boxes), Rebonack knight HP 48, abs()
>   exit-height extractor fold (6 rows GM-true, diff-gated), L4 authored
>   palettes (121/134 NPC rows corrected; CHAR_PAL guess retired) + EastA_022
>   BGR2 bricks. Final gate 7/7 zero SCRIPT ERRORs; **fresh build/ZALiA.exe
>   2026-07-11 3:29 AM** (earlier exports lack all of this).
> - **NEXT MENU**: ➊ **PLAYTEST GATE (user — the big one)**:
>   notes/PLAYTEST_CHECKLIST.md §A first, then §G (the post-slate additions),
>   then §B-§E. Pure validation now — no decisions ride on it except defect
>   hunting. ➋ post-playtest fix round (defect ledger → campaign, as always)
>   + the small opens: conscious-deviation RE-AUDIT vs the GM-fidelity ruling
>   (Batch-0-style verify pass), Halloween gag arm (is_hostile lever, now
>   unblocked), Magical Key House cutscene, dungeon_maps.json resync,
>   TownA_075 Moblin sprite, PAL shade-variant strings, crumble tint.
>   ➌ the ARCHITECTURE ENDGAME (main.gd dissolution, SpawnTable Resources,
>   §II.2 debt table). PARKED to the very end by user ruling: Anarkhya,
>   quest-2-lite reachability (+ the Ganon1 arena sprite-handle extractor
>   item), deterministic replay.
> - Probe hygiene notes: probe_player SELF-EXITS now; zero-SCRIPT-ERROR is
>   the standard; soak flags need the `--` separator and `--play`
>   (`--scene=` alone is fly-mode); smasher rails = MazIs_154/155 (not 153).
>
> ## ⚙️ SESSION 27 (2026-07-09/10) — UNPORTED MECHANICS + QUEST PLUMBING
> TWO full campaigns, research→plan→code, run by parallel Opus sub-agents with
> leader verification. **Final gate: full 7-probe suite green with ZERO SCRIPT
> ERRORs on every probe** (a project first), no strays. ALL AWAITING PLAYTEST.
> **NOTE: user directive — future sub-agent waves run on FABLE, not Opus.**
>
> **CAMPAIGN 1 — UNPORTED MECHANICS** (plan+STATUS = `notes/
> UNPORTED_MECHANICS_PLAN.md`; research = `notes/unported_mechanics/RESEARCH_*
> .md`, 5 docs, all leader-spot-verified). 8 phases, all DONE:
> P0 ledger corrections (Tornado01=randomizer-only; SwitchA attribution wrong —
> ver-2 LoDoA has its own `switch_side` gate; statue overrides = dead data;
> Kakusu011 trigger RESOLVED = co-located ver-3 NPC_C). P1 **attack_level
> threading** (~40 direct take_damage_from sites now pass real tiers — FELT:
> Thunderbird/Barba 6, Ganon 10, PalcF/G spikes 6, Blaze-v6 0/knockback-only;
> Helmethead body 6 + its shots 4; discovery: extract_combat.py drops
> `_ATK1/_ATK2`-reassigned hazard rows → hazards hardcoded from GML, extractor
> fix = spawned chip). P2 **platforms**: platform_a.gd (10 MazIs waypoint
> planks, one-way footprint + rider carry), challenge_intermittent.gd
> (EastA_109 ver3=11! + WestA_071 ver2=9 rock waves, TELL24/ANIM24/FULL144),
> Kakusu001 DthMt_015 5-ledge step puzzle. P3 **BubbA CLING** (enemy_bubble.gd:
> dg_cling 9×9 grid, −5/+4 cross, corner turn/wrap/detach, skull-only rotation;
> 14 rows MazIs_170/171+PalcE_014/023+PalcG_047). P4 **Carock** (FELT):
> reflect-only damage BOTH vers (sword window was non-canonical; reflected
> SoundWave dmg 2 while behavior==1) + the ver-2 PENDANT Carock EastA_077 w/
> full ATK_2 flame-wall + ATK_3 column FSM + SPRITE_FORWARD art. P5
> **spell-sequence secrets**: cast history + per-save generated sequences +
> NPC_C tablet FSM (WestA_036 shield / EastA_075 necklace / EastA_087 →
> Kakusu011 leap-out) + Kakusu009 TownA_111 22-waypoint teleporter (leader
> applied the main.gd cast hook). P6 **ver-2 switch doors** (9 rooms, side-
> gated press, button art, town-latch vs `_Respawn01`) + **boss tail**: death
> screen-shake (GM window/amplitude), gate-open PC re-lock ceremony (~0.6s),
> spawner chain-kill. P7 **flute**: extract_ow_flute.py + ow_player.gd —
> Attack-while-still, 144f tune, River-Devil banish (1 cell, →bridge $B3),
> Three-Eye-Rock reveal (2 south → _PalcF_00), GM transit-reset persistence.
>
> **CAMPAIGN 2 — QUEST PROGRESSION PLUMBING** (plan+STATUS = `notes/
> QUEST_PLUMBING_PLAN.md`; research = RESEARCH_QUEST_{ITEMS,EVENTS,DIALOGUE}
> .md). Verdicts: 4/5 quest items ALREADY worked; dialogue data 100% complete
> (gap was the selector); the 3 "quest-open exits" are SELF-LATCHING shortcut
> doors; 2 latent bugs found+fixed (SaveGame maps never serialized; NewKasuto
> gate matched a quest_id that doesn't exist). Waves A/B/C all DONE:
> A: SaveGame now serializes pushables/kakusu/barriers/challenges + new
> `quests` set; reen-latch exits (_TownA_A01 Mido church / _TownA_1900 /
> _WestA_4000) + church-talker despawn; NewKasuto container gate fixed
> (fires at 7/8 containers, derived-equivalent of GM's 8/9). B: the FULL
> update_Dialogue_1a page ladder in npc.gd (NPC_5 B-on-complete incl Nabooru,
> NPC_8 fairy, NPC_9 Riverman/talk-counts/ErrorFriend/BOOK chain) + the
> **Saria bridge cutscene** (Riverman note → _Bridge_Qualified → both-ends
> plank build, TownA_004 cols 56-87). C: **Nabooru waterfall** (EastA_022 =
> room _EastA_59 — kill all Tyells+MagoA → 27-cell water-block clear +
> aquifer + _Nabooru_Quest_Complete → her wise-house door).
>
> **LEADER FIXES (harness quality, all landed):** probe_player now EXITS on
> its own (dead-code quit() moved — no more detached-launch dance);
> probe_enemy_ai Area VIII RESURRECTED (typed-array assignment; its 8 checks
> pass, no drift) — the two long-documented probe defects are CLOSED; missing
> GanonSkull Nose/Pupils art copied (%-format loads invisible to the
> pipeline scanner); boss_barba setup_pits empty-grid guard.
>
> **EYEBALL LIST (consolidated, session 27):**
> - FELT: bosses/hazards hit at REAL damage tiers at low life levels
>   (Thunderbird/Barba touch ≈ 224 at lif-1; Ganon worse). Old-Kasuto fires
>   now knockback-only. Carock (PalcD) can ONLY be hurt by REFLECTing his
>   wave back — confirm not unbeatable.
> - MazIs: riding planks (129/138/142/143/159), wall-hugging bubbles
>   (170/171, slow vs fast), EastA_109 + WestA_071 rock-wave crossings.
> - EastA_077: the NEW PENDANT-Carock fight (flame wall + fire columns).
> - DthMt_015: invisible 5-ledge hop puzzle → Kakusu reveals.
> - Tablets: WestA_036 cast-sequence → hole opens; EastA_087 → Kakusu leaps;
>   TownA_111 teleporting Kakusu.
> - Ver-2 switch doors: TownA_077 etc. open from the button side only, no key.
> - Boss kill: screen shakes during explosion; Link re-locked ~0.6s while
>   the gate explodes.
> - Flute (needs flute item): banish the River Devil / reveal Three-Eye-Rock;
>   both reset when entering a town/palace (GM parity).
> - Quest flow: Mido church shortcut latches open (talker gone); FastTravel
>   doors latch; quest givers acknowledge held items (page B) + doors open;
>   Riverman accepts Bagu's note → the Saria bridge builds; Nabooru waterfall
>   quest (EastA_022 clear-all) → her door; NewKasuto door at 7 containers;
>   kakusu/barrier/challenge/pushable progress now SURVIVES save/load.
>
> ## 🎇 SESSION 26 cont. — P2/P3/P4 EFFECT+HAZARD+BOSS ART SWEEP
> Tasks #115-117 done; **suite 7/7 green** (probe pin updated: the town sign
> DRAWS now); AWAITING playtest. Full wired/deferred ledger = `DEFERRED.md`
> "P2/P3/P4 sweep" §. Highlights: real **rising-XP digit sprites** on kills;
> sword-beam **disintegrate** frames; **town signs** render (NPC_0 ver2 was
> wrongly invisible — pole+board composite); wizard **cast pose** on spell
> teach; **Gooma's real ball-and-chain** at the GM orbit/lash tables (circles
> gone; new `Palette.baked_mob_texture()` bakes a 2nd palette into art since
> GM swaps palettes mid-draw); **Ganon skull** = exact 6-piece preset
> composite; **Helmethead draws its current head** (4-head shipped MoreHead
> roster + walking legs); Barba 3-state mouth; Thunderbird 2nd wing layer;
> **Balshot** real eye-open/closed art (wrong-variant fix); Blaze ver-6 size
> art; PushMatch door = real blocks + explosion bursts (new scene
> `bgr3_material`); **LockedDoor keyhole** middle on keyed doors (sandwich was
> inverted); pause-menu **kakusu counter icon**. Deferred (blocked on
> unported mechanics): Ganon form-chain art bundle, Carock ATK_2/3 pose,
> flute Tornado, SwitchA door buttons, IntermittentPlatformSequence object,
> ElevatorB body art, Pushable statue instance-overrides.
> **EYEBALL LIST**: kill anything (XP number = pixel digits, floats up); fire
> a full-HP sword beam into a wall/enemy (sparkle burst); read a town sign
> (sign is VISIBLE now); learn a spell (wizard raises arms ~1s); PalcE Gooma
> (real mace ball + chain, body walk/twirl/lash poses); PalcB Helmethead
> (head on body, pops 3 helmets incl the new 4th design, legs walk); PalcH
> Ganon (nose+pupils on the skull); PalcC Rebonack->Barba rooms (mouth opens
> in 2 stages when breathing); Thunderbird (double wing shimmer); MazIs
> Balshot walls (eye opens before each shot); Old Kasuto fires (small/large
> variants); EastA_138 push puzzle (real blocks explode on clear); any keyed
> palace door (keyhole visible mid-door); pause menu ITEM tab (3rd counter =
> kakusu icon).
>
> ## 🎬 SESSION 26 (2026-07-09) — P1 ENEMY-ANIMATION CAMPAIGN COMPLETE
> Tasks #110-114 all done; **suite 7/7 green** (probe_player 96 OK); AWAITING
> playtest. Full per-enemy detail + the DEAD/OOS art ledger = `DEFERRED.md`
> "Sprite animation" §. Wired 14 enemies: **Zora** (duck/stand trio; old
> region-clip drew the ducked head 16px above its hitbox — fixed), **Bot**
> (idle Norm/Squish vs moving Norm/Ball on the WALK counter; hand-copied PNGs
> replaced with pipeline `_0` frames), **Moblin** (real Low_Stab/Low_Draw walk
> pair — was drawing the never-selected High_DrawA/B — + spear-piece overlays
> per behavior phase), **Doomknocker** (arm+legs+body layers), **Goriya**
> (B1/B2 attack poses), **Fokkeru** (legs+mouth composite), **Atta** (wrong
> `spr_Atta_1a` variant → shipped 1a_1/1b_2), **Magnot** (wrong 1a/1b → shipped
> 1d + spikes underlay + PC-tracking pupil), **Tektite** (legs overlay + GM
> crouch-window pose), **Guma** (wind-up arm), **Deeler** (real 3-link web
> thread), **Geru** (full 4-pose shield table + arm/club/lance overlays),
> **Daira** (swing arm). `draw_gm` gained a `vflip` param (GM yScale -1 arm
> mirroring). NPC variety = TownB-only (OUT of scope), documented. Remaining
> census: P2 effects 40 / P3 hazards 36 / P4 boss 12 / P5 unported 25 / UI 75
> (regenerate via `python scripts/classify_sprite_gaps.py`).
> **EYEBALL LIST (17 rooms/enemies)**: EastA_000 Zora (duck↔stand, walks Low
> poses); any cave Bot (squish only while idle, ball flash while hopping);
> WestA Moblin (low-pose walk, spear visible on draw/stab); PalcG Doomknocker
> (arm during throw, legs animate); EastA forest Goriya (attack pose on
> boomerang); MazIs Fokkeru (legs+mouth both animate); EastA_060-ish Moa rooms
> unchanged; desert Atta (new body art + volley pose); palace Magnot (eye
> pupil follows Link, spikes visible); DthMt Tektite (legs under body,
> crouch before hop); swamp Guma (arm on throw); forest Deeler (segmented web
> while dropping); desert Geru all 3 colors (shield-up poses, lance/club
> draws); swamp Daira (axe arm swings).
>
> ## 🔬 SESSION 25 cont. (2026-07-09) — AUDIT + SPRITE PIPELINE + ANIM PILOT
> Suite green throughout. Backlog = `DEFERRED.md`; P1 anim worklist = tasks #110-114.
>
> **A. Palace defect fixes (user t15/t16) — AWAITING playtest.** Stalfos floor-clip:
> `enemy_jumper.gd` inline `yt -= foot&7` → `solid_clip_correction(1)` (GM
> Stalfos_update:205). Block-break "candle": `tile_world.smash_block` spawned a Torch
> as debris → now routes through `spawn_anim` with the verified TID_BREAK1 crack→dust
> frames (break_block.gml). Gellzem: NOT a bug (GM colors it RED, Geldarm PUR — port
> faithful); added `z_index=-1` so it draws behind pillars (Gellzem_init2→Geldarm_init2).
> Elevator chains: `HALF_W 12→14` (GM ww_; chains hang at ±10 not ±8) + hand-tuned
> `CHAIN_XOFF=2`. DEFERRED: BREAK__03 regenerating block renders one-shot.
>
> **B. Dev tools — DEL pause + engine speed.** DEL = engine pause (freezes ALL graphics
> + sound; distinct from ENTER menu) via `GameObj.engine_paused` static (early-returns
> main._physics_process; clouds/item_pickup/dialogue typewriter also gate on it; audio
> frozen via music_player.stream_paused + GameAudio.pause_all). HitboxOverlay + DebugMenu
> keep running so the hitbox viewer stays live for a paused screenshot. PgUp/PgDn = speed
> ±25% (0.25–1.0×) — **NOT Engine.time_scale** (proved it's a delta-scaler, no effect on
> this frame-based sim); real lever = `Engine.physics_ticks_per_second = 60×`; audio
> pitch follows. Bright-green **SPEED: X%** label top-right (debug_menu.gd, positioned
> absolutely — the overlay Control is 0-size under a CanvasLayer). HOME json records
> engine_speed + engine_paused. Scene-nav moved PgUp/PgDn → `[`/`]`. Files: main.gd,
> game_obj.gd, game_audio.gd, debug_menu.gd, cloud_layer.gd, item_pickup.gd, dialogue_box.gd.
>
> **C. EXTRACTION FIDELITY AUDIT (5 Opus) — `EXTRACTION_FIDELITY_AUDIT.md`.** Verdict:
> **`extracted/` is a faithful, COMPLETE, same-build (1.7.12.0 / HEAD a4725be) mirror of
> `ZALiA-src/`.** Scripts 1901/1901 (0 logic drift — decompiler artifacts only), objects
> 313/313 + 165 events, sprites 727/727 frame-complete + 6391 frames pixel-identical +
> origins exact, rooms/sounds/tilesets/shaders 1:1. **DON'T re-audit the extraction.** The
> real gap = the PORT PIPELINE subsets it (~7% of sprite frames, ~13% of sounds reach
> godot/). Accidental gaps: no extract_sprites.py (fixed, D) + no sound extractor
> (GameOver silent — DEFERRED). Memory: `z2-extraction-fidelity-verified.md`.
>
> **D. SPRITE PIPELINE + Fokka ANIM PILOT.** NEW `scripts/extract_sprites.py` (repeatable
> art-copy; Geldarm-class guard = verifies every referenced sprite exists in extracted at
> full frame count; scans .gd load() calls so wiring auto-pulls art) + `scripts/
> classify_sprite_gaps.py` (regenerates `notes/SPRITE_ANIMATION_WORKLIST.md`; strips GM
> comments so dead prototype art isn't counted). Port's referenced sprites are provably
> complete; the gap is 415 unreferenced → **P1 = 48 alt-pose sprites for spawned enemies**.
> **PILOT: Fokka DONE** (`enemy_jumper.gd _draw_fokka` — body pose walk/idle/jump by shield
> height + draw→stab arm overlay via `FOKKA_ARM_XOFF`; clone of the shipped IronKnuckle
> `_draw_irkn`; renders correct in MazIs_226). **Stallakk = already GM-faithful** (its
> Arm/Head/Chest sprites are dead art in a /* */ block — caught the classifier's comment
> bug). Template + the ~46 remaining P1 enemies (Zora 6, Bot 5, Moblin/Doomknocker 3, …)
> = DEFERRED.md "Sprite animation" §, tasks #110-114.
>
> ## 🛠️ SESSION 25 — DEBUG MENU + DEBUG START (dev tooling, read first)
> User-requested in-game debug tools (NOT GM content; all off by default). Suite
> **7/7 green**. NEW `godot/ui/debug_menu.gd` (`DebugMenu`, added to `$UI` in
> main._ready): **BACKSLASH** toggles a clickable button panel (top-left, ~10%
> transparent-grey bg); **`=`** toggles a yellow mouse crosshair + on-screen x,y
> (repurposed from cam-zoom, which is now numpad `+` only). 14 buttons →
> `main.debug_action(id)` (plays `_Sword_Beam` on add/activate, `_StrikeEnemy` on
> remove): INV (`Player.debug_invincible` — blocks the two enemy-damage entry
> points in player.gd; drown/lava still lethal), REFILL, ATKUp/MAGUP/LIFUP
> (atk_level/level_mag/level_lif +1 cap9), STABUP/STABDOWN (toggle skills bit2/bit1),
> QItm/NQItm (quest-item mask), ITEMS (equipment mask; toggles off if RAFT held),
> Heart/MAG/PBAG/KEY (spawn ItmB0/B1/F0/D0 at screen-mid, Link's Y). HOME-key
> screenshot json now records `debug_mouse{screen,area}` when the crosshair is on.
> Quest-vs-equip masks computed from items.json by type (main.gd `_EQUIP_ITEM_TYPES`
> / `_QUEST_ITEM_TYPES`). **START CHANGED: `HOME_SCENE = "TownA_000"`** (was
> TownA_007), spawn `(116,18)` + entry-walk left ("approaching from the right");
> **`Player.spells_learned`/`items`/`skills` all default 0** (no spells/items at
> start). Boot soaks now land in TownA_000; smoke-tested every button headless
> (all masks/toggles correct, no crashes). Files: main.gd, player.gd, debug_menu.gd(NEW).
> **UPDATE (same session): panel scaled 0.5 (all 14 buttons fit) + TWO tabs.** Tab
> ACT = the 14 action buttons; tab INS = a hitbox inspector: **VIEW** toggles the
> hitbox overlay (independent of the `=` mouse; only VIEW toggles it), **CLR** drops
> the last selection. With the `=` mouse ON, LEFT-CLICK the world to select a hitbox
> by priority link>enemy>npc>object>terrain (`main.debug_pick_at`/`debug_object_info`,
> priority + realtime per-frame info verified headless); the INS tab shows live info
> for every selection. PLAYTEST: BACKSLASH menu + tabs + click buttons; INS tab VIEW/
> CLR + click objects to inspect; `=` crosshair; HOME screenshot has the mouse coords.
> **UPDATE 2: INS viewer = 3-column key:value grid on a 30%-solid dark-grey bg
> (`debug_object_info` now returns [header, "k: v"...]).** Plus a TOWN FIDELITY FIX:
> the townsfolk spawner was frozen while a dialogue box was open (the dialogue branch
> `return`ed before the spawners tick at ~:738, so the street emptied out during a
> long box) -- now the `kind=="townsfolk"` spawner keeps ticking during dialogue (GM
> freezes only the PC; enemies/other spawners stay frozen). Verified headless: held a
> box open 480f, townsfolk stayed populated + a new one spawned. main.gd:_tick_side_scroll.
>
> ## ✅ SESSION 24 — SHARED-TILE SPAWNS (room ≠ tile) SHIPPED
> Leader (runtime) + 1 Opus teammate (extractor). Suite **7/7 green** + a runtime
> proof; AWAITING playtest. Plan + STATUS = `notes/SHARED_TILE_SPAWNS_PLAN.md`.
> **The port now keys spawns by ROOM, matching GM (`data_spawn_3a`).** Previously
> ~236 rooms shared a tile file and all showed the tile OWNER's spawns; the extractor
> dropped the rest (816 rows / ~134 rooms with distinct content). Fix, 4 phases:
> (0) `current_room` reliability — death re-entry preserves the real room
> (`_death_room` snapshot/restore around the `_show_scene` rebuild); `_room_for_scene`
> prefers the tile owner (`tiles[scene].room`) for boot/`--scene`/load. (1) extractor
> emits every non-owner shared-tile room's rows to `rooms[rm].spawns` (all 4 handlers
> + empty-init + per-room dk_bind; diff-gated: **tiles byte-identical, +816 rows / 153
> rooms**). (2) loader `_populate_spawns` selects `rooms[current_room].spawns` by
> PRESENCE (`has("spawns")`) + the tile-match guard (empty non-owner rooms show
> nothing → the 9 owner-NPC leaks gone). (3) save re-key: `_room_key()`(=current_room)
> now keys the ~10 `scene_key` sites + `_dead_key` + `is_consumed` reads (fixes a
> pre-existing shared-tile save-collision); crystal_holder split scene/room; SaveGame
> **v2** clean-resets consumed+explored on older saves (scalars kept, user-approved).
> **Recovered:** the 4 town wizards teach the RIGHT spell (Saria LIFE / Darunia
> REFLECT / New-Kasuto ENIGMA / Old-Kasuto THUNDER — were all Rauru's SHIELD), the
> EastA_012 caves' own 8-enemy set, PalcG distinct encounters + 34 elevators. Runtime
> proof (temp `--room=` hook, removed): owner→TILE, non-owner→ROOM, empty→n=0.
> Files: main.gd, save_game.gd, crystal_holder.gd, extract_spawns.py, spawns.json.
> **PLAYTEST:** visit Saria/Darunia/Kasuto wizard houses (correct spell now); an
> EastA forest cave (lighter enemy set); die inside a shared-tile room (keeps its own
> spawns). NOTE: existing alpha saves clean-reset collected-items/map on first load.
>
> ## ✅ SESSION 23 — PLAYER SYSTEMS + SWORD-BEAM FIX SHIPPED
> Group leader + 2 Opus teammates. Suite **7/7 green** + a live death soak;
> AWAITING playtest. Plan + per-part STATUS = `notes/PLAYER_SYSTEMS_PLAN.md`.
> Four parts, all shipped:
>
> **0. SWORD-BEAM / FLAME Y (user t13 screenshots).** The beam spawned at a flat
> `yt+8` regardless of stance; GM ties it to `stab_type` (spawn_pc_proj.gml:86-95):
> standing `yt+0`, crouching `yt+10` → standing was 8px low, crouch 2px high
> (exact match). Fixed `main._fire_beam`; also `_fire_flame` (same latent bug, GM
> 4/13 vs the port's flat 12). main.gd only.
>
> **1. PC LEVELING (keystone).** NEW `godot/ui/level_up_menu.gd` — the auto-pop
> LevelUpMenu (GM update_LevelUp 10-case ladder). Player gains `level_mag` +
> `xp_pending/xp_next/xp_drain` + the GM-verbatim `DG_XP_NEXT` table +
> `update_xp/apply_level/recompute_xp_next(_on_load)`. Kills now feed `xp_pending`
> (drained per frame → pops the menu at `xp>=xp_next`); raising ATK/MAG/LIF
> immediately changes damage/defense (consumers already existed); cap-9 → +1 life;
> MAGIC/LIFE level-ups run the MP/HP StatRestore. HUD shows real xpNext + all 3
> levels; save persists mag/lif. **Follow-on still open:** thread attack_level
> through BOSS/direct contact-damage sites now that level_lif can rise (DEFERRED).
>
> **2. DOWN/UP-THRUST MASTERS.** NPC_6 teaches the skills via dialogue (like the
> NPC_7 wizard): `npc.gd` `is_master` + a teach branch (ver1→downthrust bit1 /
> ver2→upthrust bit2, page B on revisit). The masters were ABSENT from spawn data
> — both live in town-basement rooms sharing tile `TownA_096` (×8); the tile-keyed
> extractor kept only the owner. Surgical fix: `extract_spawns.py` attributes NPC_6
> per-room + `main._populate_spawns` prefers a room's own spawns via current_room
> (diff-gated: 0 tile changes, +2 rooms — Mido `_TownA_64` down / Darunia
> `_TownA_67` up). `skills` now saved/loaded. **Gap logged:** the other 6
> shared-tile basements still show the owner's NPC (general room≠tile limit).
>
> **3. GM DEATH PRESENTATION.** NEW `godot/ui/death_screen.gd` — DeathScreen →
> NextLife | GameOver → Continue/Save, the four GM rooms as sub-phases. Player
> `is_dead`/`death_count`/`on_death`/`_start_death`; main opens it once the death-
> stun expires; `death_refresh` restores hp/mp (lives−1 moved into the chain).
> Live soak proved DEATH→NextLife(lives−1)→re-entry with no hang. **Gaps:**
> `_GannonLaugh` audio + a title room (SAVE/QUIT save-then-reenter) unbuilt.
>
> Probe deltas: probe_player +9 (leveling + xp-pending drain), probe_ui +3 (death
> chain), probe_enemy_ai +7 (masters). Files: main.gd, player.gd, npc.gd, hud.gd,
> game_obj.gd, save_game.gd, item_pickup.gd, boss_{barba,ganon,rebonack,
> thunderbird}.gd, menu_director.gd, extract_spawns.py, spawns.json + NEW
> level_up_menu.gd / death_screen.gd + 3 probes. **PLAYTEST:** stand/crouch beam Y;
> level-up pop on an XP threshold + pick a stat; Mido/Darunia basement masters
> teach down/up-stab; die → the DeathScreen chain → continue. Backlog = `DEFERRED.md`.

> ## ⭐ SESSION 21 END STATE (read this first)
> Rounds R1-R5 of the town/camera/map fidelity campaign are ALL SHIPPED and
> verified (suite 7/7 green after every round; soaks clean) — **everything is
> AWAITING the user's playtest**. Round ledgers, newest first, live at the top
> of `notes/TOWN_FIDELITY_PLAN.md` (R5 → R4 → R3 → R2 → R1); each README-style
> STATUS block names the changed files. Backlog = `DEFERRED.md`.
> **NEW (session 22, 2026-07-07/08): ENEMY FIDELITY CAMPAIGN — ALL 6 WAVES
> SHIPPED (suite 7/7 green after every wave + final; AWAITING playtest).**
> Plan + per-wave ✅ STATUS = `notes/ENEMY_FIDELITY_PLAN.md`; evidence = 4
> agent ledgers in `notes/enemy_fidelity/` (TEAM_A-D + Wave 5 build notes).
> Official GM source cloned at `ZALiA-src\` (per-object .gml — prefer it
> over `extracted/code`). Shipped: W1 GML-resolved stats (extract_enemies.py
> prop2→dl_HP/dl_XP; 72 json corrections + `ver_stats` per-ver overlay in
> main.gd; hardcoded IrKn/Moblin/Geru/Moa_A/Giru/Bot defs per-ver; bullet1/
> bullet1v2/mace1 kinds; Balshot/Mau/Aneru-v3/FieryMoa correct shots; Wosu
> spd 16), W2 Stallakk floor-pacer (EnemyGround.Kind.STALLAKK, ai tag
> "stallakk") + Myu = EnemyBot.set_myu() wanderer, W3 Moblin/Geru real duel
> FSMs (`_brain_duel` in enemy_walker: draw→stab ladders, spear/Mace1,
> dHeld stance odds, GM pacing, shield-PARRY), W4 Bot walk FSM + Bagin
> death-respawn + Girubokku shield/pierce + Balshot killable + Mago
> teleport centred + Ra ver constants, W5 NEW `eyenocc.gd` +
> `smasher_trap.gd` (delegated build, 15 probe checks; TODOs: SaveGame
> sequence persistence, ver-2 wall mimicry, PC-riding, screen shake),
> W6 docs (z2_enemy_reference.md corrections banner, DEFERRED entries,
> dead Myu path removed). REFUTED (don't re-open): Geldarm 128f pause,
> Ache non-hostile dive (GML truthiness >0.5 / is_hostile always true).
> DEFERRED: RockGeru (GeruB) identity port, per-area Ache/Deeler/Moa
> overrides, enemy attack_level model, mod-default confirms (DEFERRED.md
> "Enemy fidelity campaign"). NOTE: enemy HP is now GM-scale (Fokkeru 144,
> Zora 48, Atta 32...) matched to the dl_ATTACK_DAMAGE sword table — the
> game gets HARDER, as GM intends.
> **SESSION 22d MEGA-BATCH — SHIPPED (2026-07-08, suite 7/7 green + soaks,
> AWAITING playtest).** Group-leader + 2 Opus teammates. (1) **Boss death
> ceremony**: BossDirector.death_tick/death_draw/start_death (127f strobe →
> music-stop + room chain-kill → 255f EXPLODE shower + flash/_Boss_Explode cue
> 104 → free, gate opens on b.dead) — Barba+Ganon adopt it; Thunderbird keeps
> its ShadowLonk transition. Ganon 3-form chain DEFERRED (1878-line content
> project). (2) **THUNDER spell** (bit 128): learnable/castable screen-clear
> damaging on-screen enemies by react_thun tier (1 all/2 −50/3 −2); Thunderbird
> "needs Thunder to wound" (sword clanks until hp<max). combat.json spell_bits +
> react_thun/atk_lvl now read by GameObj. (3) **attack_level contact damage**:
> extracted dg_enemy_damage table (extract_combat.py), threaded via combat_tail
> (field enemies scale by tier + SHIELD/RING mitigation); Player.level_lif=1
> (leveling deferred → boss/special contact stays tier-1, see DEFERRED). (4)
> **RockGeru** (teammate B): GeruB is its own wall-hiding rock-thrower
> (enemy_rockgeru.gd; whack-a-mole FSM + pc.yt>>5 vspd lookup, rock3 reuse);
> removed from EnemyWalker duel path. (5) **data_Platform + PlatformRaft**
> (teammate A): extract_spawns.py handler (+14 rows diff-gated) + platform_raft.gd
> (PC-carry via moving one-way footprint); **PlatformA ×10 still SpawnMarker**
> (dispatch follow-up). (6) **Smasher ver-2 wall camouflage** (teammate A):
> FGWALL tile sampling (MazIs_155/164). Files: boss_director/barba/ganon/
> thunderbird.gd, game_obj.gd, player.gd, combat_data.gd, main.gd,
> enemy_walker.gd, enemy_rockgeru.gd(NEW), platform_raft.gd(NEW), smasher_trap.gd,
> extract_combat.py, extract_spawns.py, probe_enemy_ai.gd, combat.json,
> spawns.json. PLAYTEST: boss kills (Barba/Ganon explosion+gate), THUNDER cast +
> Thunderbird gate, harder field-enemy touch damage, RockGeru (EastA_002), raft
> ferry (EastA_100), ver-2 smashers (MazIs_155).
>
> **BOSS FIDELITY BATCH 1 — SHIPPED (2026-07-08, suite 7/7 green, AWAITING
> playtest).** Plan+STATUS = `notes/BOSS_CHAIN_PLAN.md` §7. All 6 GameObj
> bosses now draw the boss-side HP bar (was Horsehead-only). The 3 Node2D
> bosses (Barba/Thunderbird/Ganon) got: GM-correct HP (Barba 16→192,
> Thunderbird 24→192, Ganon 32→24 — were ~12× too weak), real sword damage
> (`Player.sword_power()` not flat SWORD_POWER=2), correct XP (600/900/900),
> and **BossDirector adoption** — arena seal + camera lock + HP bar + start_timer
> (Barba gates 255 / TB no-gate 144 / Ganon no-gate 0); main.gd unchanged (it
> already keys the camera pin off `"director" in b`). Soaks: Thunderbird +
> Ganon seal clean. **PLAYTEST FLAG: Barba (PalcF_033)** — only Node2D boss with
> gates; didn't seal in the headless walk-soak (lava-room traversal artifact,
> no crash) — verify its seal/gate/HP-bar in-game. **DEFERRED (Phase-7
> remainder):** Node2D death ceremony (127f strobe/chain-kill/EXPLODE/gate
> DSTR — they keep queue_free death, gate opens on b.dead), Ganon 3-form chain,
> fine anchors. probe `_boss_fidelity_checks` pins the vitals + HP-bar math.
>
> **OW ENCOUNTER RATE — RESOLVED/NON-ISSUE (2026-07-08):** the "~3.5× too
> fast" item was already fixed by the faithful-blob rewrite; `_tick_ow_monsters`
> decrements the spawn timer once per 21-frame slow tick and re-arms with raw
> GM biome units (VOLCA 3/CEMET 9/…/FIELD 32). OVERWORLD.md §8 findings 1-2
> marked SUPERSEDED; only the Bait item (`&2048`) lure stays open.
> **Open next-ups:** enemy-fidelity playtest, boss fidelity polish
> (BOSS_CHAIN_PLAN §4-8, task of record), RockGeru port, `data_Platform`
> extractor handler (14 missing PlatformRaft rows), FastTravel02/03 +
> MidoChurch quest-opens, OW encounter rate (~3.5× too fast — user decision).
> **Probe gotchas (cost 37 min this session):** `probe_player` prints
> PROBE_PLAYER_OK then NEVER exits (quit() unreachable) — launch it detached
> with stdout redirected to a file and poll for the verdict, then kill;
> `probe_enemy_ai` has a pre-existing SCRIPT ERROR that skips Area VIII but
> still ends "ALL ENEMY-AI CHECKS PASSED". Always kill stray Godot processes
> + sleep 3s between probe runs, ONE probe per command.
> Useful soak recipes: `--headless -- --scene=TownA_000 --play --autostab
> --frames=900` (town), `-- --owcell=83,93 --walk=R --frames=1200` (walks
> right into Rauru; expect `OW_ENTER _TownA_1 -> TownA_000 via _TownA_120`).

> ## ✅ ALSO DONE (session 21, 2026-07-07): ROUND 5 (t10 camera / t11 menu map / t12 town tail)
> Ledger + STATUS = TOWN_FIDELITY_PLAN.md R5 section. **t10**: OW camera drift
> was the scene-browser free-cam (main.gd `_process`) panning on arrows while
> `player == null` on the overworld — now also guards `ow_player` (GM: the OW
> view IS Link, `ow_pc_xy`). **t11**: pause window fill = the scene backdrop
> colour (Main.backdrop_color; GM BackgroundColor_scene); the OW paper map now
> uses GM's DEDICATED 8×8 map tileset ts_Overworld_8x8_01 via the authored
> dm_terrain table (NEW scripts/extract_map_terrain.py → data/map_terrain.json;
> 31×18 window on the room's OW cell, blinking water, tree edge/shadow rules);
> terrain + tears clip properly; town area names extracted ("RAURU" not "???",
> +61). **t12**: NPC walk frames freeze while talking/stopped
> (NPC_get_sub_sprite_idx); towns enterable from BOTH sides (extract_ow_world
> merges same-cell exit objects slot-wise + per-slot access_room; probe
> re-pinned); fast-travel street doors get their lit TorchA (extract_spawns
> `fast_travel` stamp × 8 towns); Link always draws over NPCs/door (R4 z-51
> hack deleted — PC depth −33 vs NPC −17); serve press GM-exact: ceremony
> PAUSES with the door open while the serve box is up (is_talking) and Link
> is HIDDEN (pc.in_restore_house = skipped PC draw), restored on close.
> Suite 7/7 + town/OW soaks green. AWAITING playtest.
>
> ## ✅ ALSO DONE (session 21, 2026-07-07): TOWN FIDELITY ROUND 4 (t9: dialog)
> dialogue_box.gd rewritten GM-exact (details = TOWN_FIDELITY_PLAN R4 section):
> fixed 14×10 window at ((viewXC−8)>>4)<<4 / viewYT+46 (the GM top-right box —
> was bottom-centre covering Link), 2-rows/frame grow with _OpenGUI on open+close,
> typewriter 3/6/27 cadence + _TypeChar per glyph, per-page SkipType extracted
> (CLOSE dismisses mid-type / TOEND reveals / NONE ignores) via on_press().
> Link-invisible-at-door = GM DEPTH mechanism (door NPC z 51 > player 50 while
> door art up — the span covers him). Music-on-talk bug = the old _House01 play
> in talk() (streamed house MUSIC as a sfx) — removed. Suite 7/7 green.
>
> ## ✅ ALSO DONE (session 21, 2026-07-07): TOWN FIDELITY ROUND 3 (t8 defects)
> Interaction + door gating; suite 7/7 + 3 soaks green, AWAITING playtest.
> Ledger at the top of `notes/TOWN_FIDELITY_PLAN.md` (R3 section). Shipped:
> **talk gate** (NPC_update_2: door NPCs talkable only at counter 0 + ≥20px off
> the door + grounded Link — no more mid-ceremony re-talks); **exit `open`
> extracted + enforced** (151 authored-closed exits; PC scan skips closed —
> closed doors + palace one-way ceiling drops now real; NPC_5 toggles her
> co-located exit for the served window and it force-closes on scene build);
> **quest gate** = GM's quest_is_complete item-bit switch (Mido flower 524288,
> Ruto trophy, Saria mirror, Darunia child, Bagu's note; Nabooru/NK deferred);
> **wizard already-taught → page D** (extract_dialogue now resolves `_dlg`-var
> + copy-form pages, +32 pages; NPC_7 teaches its `_Spell_ID` bit). Deferred:
> MidoChurch/FastTravel quest-opens, quest-item acquisition flows.
>
> ## ✅ ALSO DONE (session 21, 2026-07-07): TOWN FIDELITY ROUND 2 (t7 defects)
> User t7 playtest → 6 evidence pairs → full re-research → **all 4 phases shipped
> same session; suite 7/7 + 4 town soaks green; AWAITING playtest.** Ledger +
> STATUS at the top of `notes/TOWN_FIDELITY_PLAN.md` (R2 section). Highlights:
> **GM NPCs have NO gravity** (placement = authored data + init2 snaps) — the
> port's gravity-settle invention caused the buried/hidden townsfolk (32px into
> the floor at z 0 BEHIND houses), the mid-air spawn drops, and an off-room
> void-faller → removed, per-class place_px snap instead. **D6 root-caused:
> main.gd froze the whole world during dialogue** so the NPC_4 greet timer never
> counted → service ladies never walked to their doors; GM freezes only the PC →
> NPCs now tick while the box is up. Door dark-span now PINNED at the authored
> door rect (was riding the rising NPC). The t7 "orange men" = GM's INVISIBLE
> sprite-533 anchors (NPC_0 v1/v2 sign, NPC_C spell-seq) — now invisible; the
> "NPC in the air" at the heart house = the floating FAIRY (NPC_8 v1, correct
> sprite now); placed items float again (only enemy drops fall). Town streets
> now play their TOWN THEME (extract_music `_town_name1` — 25 rooms were on
> `_Battle1`); special-town gossip keys 02_04_-02_07_ wired. King's Tomb: NPC_C
> 2×2 SOLID hole cover (GM tile_change is solid-only). Deferred: NPC_C spell-seq
> mechanic, church-door quest gate, enemies-during-dialogue.
>
> ## ✅ ALSO DONE (session 21, 2026-07-07): EXTRACTOR LOOP UNROLLER
> Plan + status = **`notes/EXTRACTOR_LOOP_UNROLL_PLAN.md`**. extract_spawns.py
> now replays `for`/`repeat`/`while` loops (indexed walk + loop stack, cap 64,
> unresolvable-cond→false+warn) and supports `+=` accumulation, `++`/`--`
> statements, `&`/`div`, `max`/`min`, comparisons, 2-arg `hex_str(v,w)`.
> **Diff-gated: +78 spawns in exactly the 8 loop rooms** (SmasherTrap01 rails
> 2→24×2 w/ byte-exact `_Trigger_Position/_Delay-ramp/_Trap_Data`; Bot columns
> 1→10/12; SpikeTrapD wall 1→6 w/ alternating `_SubState2/1`; TorchA row 1→4;
> Boon01 flocks 0→3×2) **+ game-wide `+=` healing**: 13 tiles' stale stacked
> positions spread to authored spots (MazIs_068 torches, PalcG/EastA Tyell,
> PalcC_020 Myu) and 9 rooms' exits fixed incl. 7 town street-door landings
> (`clm3 += 4`). Census corrections: Eyenocc only needed `+=` (sequences now
> real); IntermittentPlatformSequence was never blocked. NEW finding →
> DEFERRED: `data_Platform` (PlatformRaft ×14) has no extractor handler.
> Suite 7/7 + load_all green. Consumers: Bot/Torch/Boon/SpikeTrapD rows are
> LIVE; SmasherTrap01/Eyenocc land as markers until their object ports
> (now unblocked, in DEFERRED). Open next-ups: boss fidelity §4-8,
> SmasherTrap01/Eyenocc ports, data_Platform handler.


> ## ✅ DONE (session 21, 2026-07-07): TOWN FIDELITY — all 5 waves shipped
> The 5-wave plan below was EXECUTED end-to-end. Suite **7/7 green** after every
> wave; awaiting user playtest. Per-wave status + the changed-file list live at the
> top of **`notes/TOWN_FIDELITY_PLAN.md`**. What shipped: (W1) `extract_spawns.py`
> models the `g.dm_rm` "Backside" writes + resolves `val(ds_map_find_value(...),
> DEFAULT)` with a DEFAULT fallback + binds `_exit = data_exit(...)` (fixes
> `_exit2=_exit` chains) + clears-never-leaks — 089 LEFT now `_TownA_A02` / RIGHT
> `_TownA_6F20` (diff-gated: only the 8 Backside interiors + 2 non-town D2/anti-stale
> wins); `extract_dialogue.py` captures the direct `_DKxxxx+"X"` set-form (+18 keys,
> real townsfolk gossip `02_00_`–`02_07_`). (W2) `ver` threaded; townsfolk are
> one-way crossers (per-VER 16/12/8/12, ±352 cull, no turn-around). (W3) one context
> page per open + `-P` cost glue ("60-P TO PLAY", "5000-P"). (W4) door ceremony
> re-keyed to the GM `counter` axis + `ver`→TYPE + pointInRect service + NPC_5
> inside-start/emerge. (W5) door leaf art = unextractable PNG → DEFERRED. Probe
> guards added to `probe_overworld` (connection round-trip + negative soak) and
> `probe_enemy_ai` (townsfolk cross, dialogue cost, counter-FSM ceremony, NPC_5).
> **NEXT UP now = boss FIDELITY (BOSS_CHAIN_PLAN §4-8)** + the extractor
> loop-unroller; town deferrals in `DEFERRED.md` (Towns/NPCs). Research trail below.
>
> ### (original research banner) ⭐ TOWN FIDELITY — research + plan
> A 3-opus-subagent research pass (led + independently GML-verified by me) into
> the user's t6 town flaws is DONE. **RESEARCH + PLAN ONLY — no code written.**
> The master plan is **`notes/TOWN_FIDELITY_PLAN.md`** (read it first); details in
> `notes/TOWN_RESEARCH_NPCS_DIALOGUE.md`, `notes/TOWN_RESEARCH_CONNECTIONS.md`,
> `notes/TOWN_RESEARCH_SERVICE_DOORS.md`. The 4 town flaws are **two families**:
> - **(1) EXTRACTOR can't eval the GML (DATA bugs).** Town house connections are
>   scrambled NOT by the port (its runtime routing is faithful; GM return =
>   static goto, `update_change_room_1a.gml:22`, no entry-memory) but by an
>   extractor stale-symbol leak on `_exit1 = val(ds_map_find_value(g.dm_rm,
>   town+"_Backside_ExitA"), DEFAULT)` — `ev_str` can't eval the `val()` call so
>   the prev room's exit name leaks forward (TownA_089 LEFT extracted `_TownA_600`
>   → should be `_TownA_0A02`; 8 town interiors affected). Fix = take the
>   `val(…,DEFAULT)` fallback (proven default==runtime) + CLEAR-never-leave-stale.
>   Also: missing townsfolk gossip `02_00_`–`02_07_` = `extract_dialogue.py:20`
>   drops the direct `_DK…+"X"` set-form. **Same class as the session-20
>   variable-tile / hex_str / loop-unroll extractor gaps → "extractor evaluator
>   v2" backlog (plan §4).**
> - **(2) PORT logic ≠ GM script (BEHAVIOR bugs):** townsfolk should ONE-WAY
>   CROSS (`NPC_3_update`, per-VER hspd 16/12/8/12, despawn ±352px) not
>   back-and-forth pace; `-P` is a LITERAL cost token (GM glues the price;
>   `NPC_D_update:52-56` / `update_Dialogue:207-211`) + GM shows ONE context page
>   not paginate-all; door ceremony must run on GM `counter` boundaries
>   (open-flag@64, close@126, inside@128) with `ver`→HEART/MAGIC/SAVER + NPC_5
>   gating.
> - **PLAN = 5 dependency-ordered waves.** START with **Wave 1** (the two surgical
>   extractor fixes) — it corrects the connection chain AND restores real townsfolk
>   dialogue in one diff-gated batch, and unblocks Waves 2–4. Then W2 (ver-thread +
>   townsfolk cross AI), W3 (one-page dialogue + `-P` cost), W4 (door-ceremony
>   re-key, needs W1), W5 (art; `TownDoor1_SPR` = runtime tile-assembly, no PNG →
>   likely deferred). Each wave = its own gated batch (port literals from GML,
>   probe w/ GML-derived expecteds, soak, eyeball). Also-open: boss FIDELITY
>   (BOSS_CHAIN_PLAN §4-8) + the extractor loop-unroller.

> **SESSION 20 = PORT_GAP_AUDIT phases G/H/I/J.** Suite **7/7 green** after every
> batch; soaks clean; stray Godot procs killed. Full detail + every deviation is
> in `notes/PORT_GAP_AUDIT.md` STATUS blocks (the source of truth) and
> `DEFERRED.md`. What shipped this session:
>
> - **Phase G (challenges):** NEW `challenge_secret.gd` — the WestA_056
>   stand-still-at-the-headstone ghost (1800f still → spr_NPC_B ghost reveals,
>   drifts +160px, drops the ItmF0 P-bag, once-only via challenge_done). 6 probe
>   checks. Research revised the Phase-G universe (spawns live in
>   `tiles[<tile>].spawns`): DefeatAll/LightTorches/SwitchA/C/SpellSequence = 0
>   quest-1 rows (→ Phase J ledger); PushableMatching1 / BlockConfiguration /
>   SwitchB-v4 / Kakusu001/011 DEFERRED w/ citations (datakey/liquid-layer/
>   room-grid coupling).
> - **Phase H (spell tail):** NEW `player_flame.gd` — the FIRE-spell Flame1
>   fireball (FIRE-stab launches it instead of the suppressed beam; rolls +
>   friction + floor-hop + 255f fade). `enemy_bubble.gd._wake()`: a Flame1
>   overlap wakes a DORMANT bubble into a live bouncer (un-gates MazIs_084's
>   floor of 37 dormant bubbles). Player gate (player.gd:967) + main consume/tick
>   ("player_flames"). 4 probe checks. DEFERRED: BubbA CLING wall-crawl (still a
>   bouncer), THUNDER (not in the 6-spell set).
> - **Phase I (bosses) — AUDIT:** boss chain is already comprehensive — all 9
>   bosses dispatched incl. `boss_shadowlonk.gd` (Dark-Link mirror duel), the
>   Rebonack→IrKn dismount add, Helmethead head-pops. ONE gap: the Shadow's
>   in-game TRIGGER is unresolved (GM creates it via a `Cutscene_ShadowBoss`
>   object not in the extracted data) → reachable only via debug KEY_L. Cited in
>   DEFERRED; no wrong-room guess made.
> - **Phase J (never-spawned sweep):** all 20 named families (Platform*, SpBlA,
>   SpTrC, SwchA, TargA, StfnA, Slog, CappA, Growkke, TonnA, MnGmA, FiRoA, FaBlA,
>   ElevatorB, Toggling*, Raft) = **0 quest-1 rows** — definitively never-spawned.
>   The one real catch: NEW Spawner kind `boggnipp_edge` +
>   `SPAWNER_MAP["Spawner_Boggnipp"]` (Phase C shipped the enemy, not its
>   spawner) — EastA_052 soak now `spawners=2 markers=0`. The SPAWNED report now
>   prints `spawners=N` separately.
>
> Files added: `challenge_secret.gd`, `player_flame.gd`, `challenge_pushmatch.gd`.
> Edited: `main.gd` (Secret01/PushMatch/Shadow dispatch + flame consume/tick +
> Boggnipp SPAWNER_MAP + spawners= report + PRXM ShadowLonk exclusion),
> `player.gd` (FIRE→flame gate), `enemy_bubble.gd` (dormant wake), `spawner.gd`
> (boggnipp_edge), `extract_spawns.py` (variable-tile resolution),
> `probe_palace.gd` (+14 Phase G/H checks).
>
> **POST-J follow-ups (also session 20, suite green):**
> - **Extractor slice → Challenge_PushableMatching1 SHIPPED** (`challenge_pushmatch.gd`):
>   the "mangled" datakey was the extractor's `hex_str` missing GM's even-pad;
>   decoded it = the GML default layout, and row0 derives from the spawn Y — so
>   ported with NO extractor change. SmasherTrap01/Eyenocc/IntermittentPlatform
>   still deferred: they need extractor LOOP-UNROLLING (per-instance data is
>   `+=`-built inside `for` loops) — a bigger project, not a slice.
> - **Shadow-fight TRIGGER WIRED**: obj 35 = `ShadowLonk01` IS data-spawned in
>   PalcG_064, but the row was dropped (variable tile name `"_Tile"+_file`).
>   Fixed `extract_spawns.py` to resolve tracked string vars (surgical: one room
>   game-wide), regenerated spawns.json, added a `ShadowLonk01` boss dispatch +
>   PRXM exclusion. PalcG_064 soak: `BOSS_SEAL arena_x=512`. The Dark-Link fight
>   now triggers from its room instead of debug KEY_L only.
>
> NEXT UP = boss FIDELITY polish (BOSS_CHAIN_PLAN §4-8: HP-bar/anchor audit,
> death exactness, Node2D unification, draw sweep) + the extractor loop-unroller
> (for SmasherTrap/Eyenocc). The session-19 handoff follows.

---

# ZALiA Port — Session Handoff (2026-07-06, session 19 → next)

> **SESSION 19 = the PORT_GAP_AUDIT campaign.** A full coverage audit
> (`notes/PORT_GAP_AUDIT.md` — the plan of record) found which GM objects were
> falling to `SpawnMarker` or running wrong-brained generics, root-caused four
> user defects, and laid out phases A–J. This session shipped **A, B, C, E,
> D-partial, F**, plus a town-defect recheck (t4). **Suite 7/7 green after every
> batch; all soaks clean; awaiting user playtest.** Standing rules unchanged
> (read the GML, 4.4 byte math, probe per feature, `--headless --import` after
> new `class_name`, kill stray Godot procs, no display → end with an eyeball
> list). Cold probe runs take ~60–150s (load_all ~200s) — **don't set an 80s
> timeout and mistake slowness for a hang.**

## What shipped this session (all verified: suite 7/7 + soaks)

**Phase A — Overworld feel** (`ow_player.gd`, `ow_monster.gd`, `main.gd`):
GM `move_SYS=1` — **1.0 px/f integer stepping** (was 0.75 float = the 25%-slow
Link + the direction-switch camera hitch), swamp 0.5. Encounter blob system
rewritten faithfully: `_ENC_TABLE` 4×4 (no "none" outcome; strong in 3/4 cols;
fairy only col 3), GmRandom chance ladder, up-to-4-blob passes w/ slot-skip,
biome-axis ±32/64 placement, 16f re-aim + 2-tile homing, 21-frame slow-tick
cooldown, entry-8 + post-battle +2 grace. probe_overworld +14.

**Phase B — Iron Knuckle** (`enemy_walker.gd`): adopted GM's exact BVR numbering
(the port had reordered it, breaking arm bit-math); body = 4 SHIELD-STANCE
sprites + walk↔idle toggle (not anim frames); arm overlay via 6-phase
`IRKN_ARM_XOFF` drawn BEHIND the body; DUR_ATK_DRAW 24; reactive `_irkn_shield`
(reads the attack button); aggro band −7..47; ver-3 fires a sword beam. +21
probe checks.

**Phase C — 6 wrong-brained generics** (147 rows): Aneru→Octorok
(`make_octorok`); NEW `enemy_blaze.gd` (v1 floor-flame / v2 ember-hopper /
v6 sized), `enemy_fierymoa.gd` (edge strafer + fireball), `enemy_boggnipp.gd`
(charge-hopper), `enemy_bossbot.gd` (brute → 5-Bot burst), `enemy_snaraa.gd`
(lunge FSM). Routed via a NAME match at the top of `_make_ai_enemy`. +16 checks.

**Phase D — MazIs hazards, 3 of 6** (21/31 rows): NEW `spike_trap_d.gd`
(spike bar jab), `enemy_balshot.gd` (ball turret), `block_b.gd` (solid block).
probe_palace +12. **DEFERRED (need an EXTRACTOR slice first — the spawn rows
lack the data):** SmasherTrap01 (`_Trap_Data` head coords), Eyenocc
(`_Sequence<n>_X/Y` waypoints), Challenge_IntermittentPlatformSequence
(data_spawn_2a HIDDEN, x/y=0).

**Phase E — Tyell** (28 rows): NEW `enemy_tyell.gd` — camouflaged brick, manager
cap 1 (via "tyells" group nearest-idle; TyellManager rows skipped), random
LaunchCountdown → line-up axis → perpendicular charge → shatter on wall; glove
sword-smash breaks an idle one. +6 checks.

**Phase F — Living towns** (the "dead towns" fix): NEW Spawner "townsfolk" kind +
`main.spawn_townsperson` (every 256f, <8 live, wandering NPC from the view edge).
Then the **t4 recheck** (3 user-reported town defects, all fixed):
- **townsfolk dialogue** — was hash-picking RANDOM quest dialogue (river-guard
  note / map-seller 5-pager). Now `main.TOWNSFOLK_GOSSIP` = `02_5X_` gossip keys.
- **NPC_4/NPC_5 door ceremony** — `npc.gd` `Cerem` state machine: pace near door
  → GREET → walk TO_DOOR → OPENING (door_state) → STEP_IN (vanish) → INSIDE
  (entry_open ~62f: press UP served / interior exit; door shuts) → COME_OUT →
  IDLE. +8 checks.
- **DialogueBox pagination** — `dialogue_box.gd` `open_pages()`/`advance()`: one
  page per prompt, each auto-fits its own small window (no more full-screen box),
  blinking ▼ when more; NPC passes `talk_pages`, Main's button advances. +8.

## Files added this session
`enemy_blaze.gd`, `enemy_fierymoa.gd`, `enemy_boggnipp.gd`, `enemy_bossbot.gd`,
`enemy_snaraa.gd`, `spike_trap_d.gd`, `enemy_balshot.gd`, `block_b.gd`,
`enemy_tyell.gd`. Heavily edited: `enemy_walker.gd` (IrKn), `main.gd` (OW blobs +
dispatch + townsperson), `ow_player.gd`, `ow_monster.gd`, `npc.gd` (door
ceremony + gossip), `dialogue_box.gd` (pagination). Probes: `probe_overworld`,
`probe_enemy_ai`, `probe_palace`, `probe_ui`.

## Town GM-code reference (for continuing town work)
Full list is in `notes/PORT_GAP_AUDIT.md` §3 Phase-F block. Key files:
`gml_Script_Spawner_NPC_update.gml`/`_init2` (townsfolk spawner) →
`main.spawn_townsperson`; `gml_Script_NPC_4_update.gml` (door ceremony counter
phases) → `npc.gd` `Cerem`; `gml_Script_NPC_init2.gml` (DOOR_XC/GROUND_Y geom,
`spr_525`/`TownDoor1` art — NOT extracted); `gml_Script_NPC_draw_door.gml`;
`gml_Script_update_Dialogue.gml`(+`_1a`) + `g_Create.gml:315-317` (control
chars `_`/`<`/`>`) → `dialogue_box.gd`; `gml_Script_NPC_data_init.gml`
(name→sprite table); `data/dialogue.json` (gossip `02_5X_` only; shops `0B_/0D_`).

## Recurring gotchas (re-learned)
- **Don't redeclare base `GameObj` fields** — `ogr` collided in `enemy_blaze.gd`.
  Grep `game_obj.gd` for the name first.
- **Probe var-name collisions** — `_init` is one big scope; `blk` already existed
  in `probe_palace` (renamed blkb/bals/sptd/pspd).
- **Group queries + `get_tree()` fail out-of-tree under `-s`** — guard with
  `is_inside_tree()` (Tyell manager cap; DialogueBox `_layout` viewport fallback;
  add the node to `get_root()` when a probe needs `get_tree()`).
- **PackedArray shared-buffer writes** propagate to all readers (the grid model);
  a spike-cell write has damage but no ART, so SpikeTrapD self-draws + self-damages.

## What's next (priority order)
1. **Extractor slice** to unlock the D/E/F deferrals: capture SmasherTrap
   `_Trap_Data` (head start/end hex), Eyenocc `_Sequence<n>_X/Y`, the HIDDEN
   Challenge data; extract the Zelda sleep sprite + regular `02_0X_` gossip.
   THEN port SmasherTrap01 / Eyenocc / Challenge_IntermittentPlatformSequence /
   Zelda / Kakusu009.
2. **Audit Phase G** — challenge family (Challenge_SwitchB ver 2/4,
   DefeatAll(A)/LightTorches(A) keyless-LoDoA reward chains, Secret01,
   PushableMatching1, BlockConfiguration, remaining Kakusu 001/011).
3. **Audit Phase H** — FIRE/THUNDER spells (unlock react masks + wake DORMANT
   bubbles) + BubbA CLING wall-crawler (research already in the memory note).
4. **Audit Phase I** — Shadow/Dark-Link fight (`ShadowBoss_init2`, PalcH —
   creation source still unresolved) + HelmetheadHead01/Rebonack01B boss adds.
5. **Audit Phase J** — never-spawned families sweep (Platform*, SpBlA, SpTrC,
   SwchA, TargA, StfnA, Slog, CappA, Growkke, TonnA, MnGmA, FiRoA, FaBlA).

## Anchors
- Plan of record: `notes/PORT_GAP_AUDIT.md` (STATUS blocks in §3 = ground truth).
- Backlog ledger: `DEFERRED.md`. Auto-memory: `z2-gm-port-project.md`.
- Godot bin: `Q:/godot_v4.7/Godot_v4.7-stable_win64_console.exe`; run from
  `Q:\claude_code` against `--path godot`. Temp start scene = Saria TownA_007.
- Probe suite: `services player enemy_ai palace overworld load_all ui`. The
  `scenes` SCRIPT ERROR in probe_enemy_ai:987 is a PRE-EXISTING probe defect
  (Area VIII silently skipped) — the suite still reports ALL PASSED.

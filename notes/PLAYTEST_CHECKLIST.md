# PLAYTEST CHECKLIST — sessions 27-28 consolidated (2026-07-10)

Everything below is CODED + probe/soak-gated but **never seen on a display**.
This file consolidates the eyeball lists from the session-28 endgame slice
(W7/W8/R1/R2, verbatim from the agents' final reports) and points at the
rest. Suite state at write time: 7/7 probes green, 0 SCRIPT ERRORs
(probe_batch4 folded into probe_palace and deleted).

Launch: `run.bat`, or
`Q:/godot_v4.7/Godot_v4.7-stable_win64_console.exe --path Q:/claude_code/z2-gm-port/godot -- --scene=<Room> --play`

---

## A. THE HEADLINE — quest 1 is finishable (W8)

1. **Great Palace boss room (PalcG_064)**: beat Shadow Lonk → music cuts,
   white flash, background goes black; Link auto-walks to the arena centre;
   the old man **blinks in** beside him, Triforce over his head; victory
   fanfare; Link raises the Triforce one-handed ~7s while hearts/magic refill
   with the cursor chime; auto-exit through the door. Re-enter afterwards:
   the ceremony **replays** (GM behavior).
2. **North Castle arrival (WestA_000)**: silence → the Wake-Zelda theme; Link
   both-hands-overhead at the door; three Triforce sparks split and rise
   (~10s); big flash; **sleeping Zelda sits up**; auto-door.
3. **Throne alcove (_WestA_3B)**: Zelda stands, speaks "YOU SAVED HYRULE..."
   (fairy warble type-out, box floating above the couple); the **red curtain
   falls** to ankle height; the kiss step; **THE END**; credits music; curtain
   completes, middle rises leaving side drapes; credits roll (pink titles /
   blue-violet names, ~7s each; Enter skips once past the first card);
   Triforce tableau + `-CLEAR QUEST TIME- H:MM:SS` (real playtime) + THANKS;
   Enter or Shift → black → **title screen**.
4. Pause menu must NOT open and the HUD stays hidden through all three rooms;
   the quest timer on a fresh file starts 0:00:00 and survives save/continue.

## B. Ganon chain (quest-2-gated content, W5-W7 — reach via debug/scene jumps)

1. **PalcH_064 (Ganon1 Moai)** and **PalcH_032 (Ganon2 advancing wall)** play
   as before (regression check).
2. **Room-21 cameo (`--scene=PalcH_033 --play`)**: after Ganon2 dies, the pale
   slime hops right across and exits; re-entry shows no slime.
3. **Room 22 (PalcH_255)**: approach the slime → Link locks, 2×2 blocks seal
   the left door bottom-to-top with block-break chords → Ganon battle music
   (intro→body) → HP bar appears (**this fight only** — Ganon1/2 have none).
4. **The fight**: 8 body stabs flash/stun him → the skull bursts out with a
   roar and orbits; sword the skull (bar drains in thirds); between rounds:
   hop-chase (duckable), red-sky **rock rain** (shield-blockable), rotated
   wall-cling + darts. THUNDER freezes him; FIRE flames burst on his body.
5. **Victory**: 3rd-round explosion shower + white flash → silence → ground
   snap → victory fanfare → auto-exit → arrives at **North Castle** and the
   Zelda ceremony/credits play (the quest-2 super-ending path).

## C. Residue R1 — enemies/bosses (verbatim table)

| Where | What to look at | Wrong looks like |
|---|---|---|
| PalcG_031/035 | Wall bricks at y≈32 indistinguishable from the wall until one flies; a brick DETACHES (art vanishes, leaving a walk-through hole) and glides, then charges; one arms at a time but a new one can arm while another flies. NOTE: bricks now wait **~2s (128f) after room entry** before the first launch (IDL1 gate) | Grey spr_Block blocks instead of wall bricks; two holes/no hole; wrong palette |
| Same rooms | Sword-poke a flying brick / let it hit you: 3-frame crumble (crack → dust) mid-air, `_BlockBreak`, no poof, no XP | White poof/XP digits |
| Same rooms, glove | Smash an idle brick: standard block-break crumble, the enemy never appears | Block sprite lingers or a poof plays |
| EastA_022 | The 14 disguise bricks' color vs the surrounding wall (authored BGR2; drawn under room BGR1) | Clearly off-tint bricks → apply the R1 report's patch B |
| PalcA_005 / PalcC_002 | Stand still ~30s: Wosu keep streaming even after earlier ones marched off | Stream dries up at 4 total |
| PalcC_012 (Rebonack) | At dismount the EMPTY-saddle horse keeps hovering/drifting and clanks your sword; kill the knight fast → the horse pops a mirrored explosion and fades | Horse vanishing at dismount; a rider still visible |
| PalcG_064 (ShadowLonk) | Each sword hit: BLUE strobe every 2f, damage pose, knockback; **8 hits total**; the kill = he falls through the floor off-screen, repeating damage sounds, **no explosion** | White flash; 2-3-hit kill; the old explosion shower |
| PalcF_033 (Barba), PalcG_021 (Thunderbird), candle only | Both bosses render DIM like other enemies in dark rooms; Thunderbird stays dim after turning blue; Barba's death ceremony brightens to lit | Full-brightness boss in a dim room |

## D. Residue R2 — towns/NPCs (verbatim table)

| Where | What to look at | Wrong looks like |
|---|---|---|
| TownA_085 (Saria Riverman house) | The Riverman is the FDS riverman sprite, purple | The fat "Jack" townsman |
| _TownA_49 (Nabooru, dlg 09_04_) / _TownA_46 (Saria, 09_05_) | A purple ACHE (bat) / a purple BOT as talkable townsfolk | Human letters; art floating 8px high or buried |
| TownA_074 (Bagu's cabin) | The NOTE is NOT on the floor; after talking it pops at Link's feet and falls; grab → hold-item ceremony | Note lying in the open pre-talk; nothing after the box; duplicate on re-talk |
| TownA_118 (Talo's house) | BOOK invisible until Malo→Anju arm the chain; Talo gives it; after taking + re-entering, Talo says the "nothing left" page | BOOK grabbable off the floor; page C before receiving it |
| TownA_089 (fairy house) | Heart piece NOT floating mid-air; drops from the fairy after ITM_FRY1 + talk | Heart floating from room entry |
| WestA_036 / EastA_075 / EastA_087 (tablets) | Tablet text = HYLIAN SQUIGGLES (white+blue glyphs); with the BOOK, pressing at the end plays a chord, ~half-second hold, then re-types the clue as spell names; without the BOOK it just closes | Latin "_THUNDER" filler; clue without the BOOK; chord on ordinary advances |
| Any visited wizard (e.g. Rauru basement) | Revisit reads "BOULDER / CIRCLE... / 1ST IS / <direction>" (varies per save; Nth matches the town, Mido = 4th) | The old truncated line with no direction |
| Saria/Darunia streets | Occasionally (~40% of talks) a wanderer's box close swaps them for a BLUE one-hit Ache (flies up) or Bot (hops) — it CAN hurt you; never in other towns; never house/door NPCs | Firing in Rauru/Mido; multi-hit monster; red/orange color |
| Heal-life houses | ~1/2049 greets: "WOULD YOU LIKE ORC MASSAGE?" — don't hunt it | Appearing often |
| _PalcG_36 pre-fight | The old man in the Shadow room wears the **Triforce-Keeper robe** (leader-applied W8 patch C) | Villager letter art |

## E. Earlier session-27/28 surface (pointers — also unvalidated)

- **W1-W6 + batches 0-4 lists**: per-wave in `notes/MEGA_SLATE_PLAN.md`
  STATUS lines + the batch plan docs (`notes/residue/`,
  `notes/unported_mechanics/`). Highlights to spot-check: title screen +
  3-slot FileSelect + continue rule; Great-Palace connector door
  (EastA_065 bridge → PalcH); boots ocean edge (no deep-sea walking);
  react_sword clanks (Tektite/Zora/Magnot clank, Wizzrobe sword-inert);
  jingles pause→resume music; per-area OW themes; dark rooms + torch
  walk-by lighting; smasher riding; raft bob/sway.
- **Session 27**: `notes/UNPORTED_MECHANICS_PLAN.md` +
  `notes/QUEST_PLUMBING_PLAN.md` phase lists (platforms, BubbA cling,
  Carock pendant fight, spell-seq secrets, switch doors, flute banish/
  reveal, Saria bridge cutscene, Nabooru waterfall, dialogue ladders).

## F. Known-open cosmetics to NOT report as bugs

- ENIGMA (bit 64) is the last unported spell — a tablet clue can name it;
  that tablet is uncompletable for now (DEFERRED §Combat).
- Enemies freeze during dialogue boxes (incl. a gag-spawned Ache/Bot) —
  conscious deviation, DEFERRED §Towns.
- Credits text is single-color per line (GM palette-ladder approximation).
- Townsfolk colors ride CHAR_PAL guesses except Riverman/Ache/Bot/Keeper
  (authored-palette threading is an open optional crumb).

---

## G. Post-slate additions (ENIGMA + L-wave + L4 + GM-fidelity ruling, 2026-07-11)

**Build note: use the 2026-07-11 3:29 AM ZALiA.exe — earlier exports lack all of this.**

1. **ENIGMA**: learn it from the New Kasuto wizard; SPELL tab shows it (cost 8
   displayed) between REFLECT and THUNDER; cast in a crowd → on-screen enemies
   become one-hit Bot husks (they still hurt you until struck); off-screen ones
   survive. Cast at Ganon3 → ~4 Bot minions eject. An ENIGMA-naming tablet is
   completable. The New Kasuto Magic-Key house does NOT build (known gap).
2. **Rebonack (PalcC_012)**: the dismounted knight now takes ~48 HP of hits
   (GM value — a much longer duel) and dies with the full boss ceremony
   (2s strobe → 4s shower + flash/shake); the horse mirrors the shower and
   never insta-poofs; total XP 301.
3. **ShadowLonk**: falls slightly floatier (GM terminal velocity).
4. **Dialogue boxes**: enemies KEEP MOVING and can hit you mid-text (GM-true,
   ruling-applied) — includes gag-spawned Ache/Bots in towns.
5. **Town signs**: no longer mob-red — they match the town's background family.
   Wizards = ORANGE robes; save-house ladies = BLUE; the Mido upthrust master =
   PURPLE; many street-folk robes shift to authored colors.
6. **EastA_022**: the 14 disguise bricks match the masonry (BGR2); PalcG bricks
   unchanged. Waterfall challenge still completes.
7. **North Castle music** = overworld theme (was basement); `_WestA_3B`'s side
   doors are real North-Palace exits (invisible during the locked ending).
8. **Six exit triggers got GM-true heights** (EastA_A7 / MazIs_88 / MazIs_8D /
   MazIs_FA / WestA_FA / WestA_FE rooms) — flag any door that feels off there.
9. **Eyenocc eyes** (MazIs_143/158): stab partway, save+reload → resumes at the
   same sequence step.

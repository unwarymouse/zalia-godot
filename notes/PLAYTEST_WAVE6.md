# Wave 6 playtest list (2026-12-24)

Changed to follow the original's scripts and checked by automated tests only, never on a screen.
If something looks wrong, compare it with the original game first.

## Saves (check this first)

- Load a file in which you took items or opened doors: they stay taken and open. Before, they came
  back after every load.
- Starting or continuing a file gives 3 lives plus one for each life doll you own.

## Link, enemies, bosses (any file)

- Link's sword blade is white, no longer light blue.
- Enemies, bosses and townspeople turn and change pose one frame later than before.
- Octorok and Aneru: the mouth opens and shuts the right way round. Balshots facing left are
  mirrored. Atta always faces right. The Stalfos shows his arm only on the ground. Snaraa has his
  own colours, not the wall's. Defeated enemies keep moving for part of their death.
- An enemy killed with the sword finishes its step: it may take a last step or still shoot. A Moblin
  or orange Daira killed on the very step it goes idle explodes for a shorter time (rare).
- The red Wosu's flame appears 8 px further right, under it.
- Rooms for these: WestA_039 and PalcA_011 (Moblins, Iron Knuckles), DthMt_003 and EastA_006
  (Octorok), MazIs_149 (Balshots), MazIs_146 (Snaraa in the wall), PalcG_019 (BossBot, unseen until
  Link is near), PalcA_015 (Gellzem's eyes), EastA_004 (Boon), PalcD_006 (Ra drifting in),
  EastA_162 (Guma's first throw), EastA_000 (Zora, Aruroda).
- Horsehead, Helmethead, Gooma, Barba, Thunderbird, Rebonack: the picture moves one step behind
  the hitbox. Carock's fades and Barba's neck follow the original's timing.
- XP: Carock 400 (second form 500), Gooma 500 (second form 1500), Barba 700, Thunderbird 1000.
- Barba (PalcF_033): killed just as he reaches the top, he explodes without flash and sound. That
  is an oddity of the original.
- Rebonack's knight (PalcC_012): strobes in a standing pose, vanishes at the flash.
- The Shadow (PalcG_064): still crouches at the moment Link is let go.
- Smasher traps (MazIs_154, 155, 164), rafts and moving platforms: Link and enemies stay firmly on
  top while riding. No automated run shows this.
- Ganon 2 and 3: the test bot cannot finish these fights.

## Overworld (any file)

- With a palace map item the overworld marks what you have not found: small slimes (Kakusu),
  hearts, magic bottles, life dolls. With map 1, leave the North Palace: a slime on the palace's own
  square, a heart five squares north. Found ones disappear at the next overworld entry.

## Towns and Zelda

- Second quest, WestA_000: the awake Zelda takes the bottle and hands it over as her text closes.
- With item hints on, the "?" sits right over walkers and also shows for signs.

## File select

- The seed is 8 item icons. The main page shows a panel for a randomized file under the cursor.
- The RANDO editor looks and acts as in the original: the cursor moves once per press; in START
  ITEMS, Up/Down change the item and only Select moves the cursor; only Start opens RANDO.
- SHUFFLE SCENES and SHUFFLE OVERWORLD GRAPHICS are the port's own rows, last before BACK.

## OPTIONS > RANDO OPTIONS

- Ten rows. The settings are global, as in the original: with PALETTE on, a normal file is
  recoloured too. 1 = Link and palaces, 2 = other rooms as well. It acts at the next room.
- Making a new normal file turns colours, scenes, dungeon graphics and overworld graphics off.
- With enemies randomized, seven dark rooms start with lit torches. With scenes shuffled, dark rooms
  have torches at the entrance you use.

## Randomized files

- Start dolls you choose are gone from the world. Link's hair keeps its colour. Rooms that share a
  tile file each have their own colours. With shuffled bosses, a boss room's exit leads to the
  square of the palace it stands in. Files made earlier keep their old colours and exits.

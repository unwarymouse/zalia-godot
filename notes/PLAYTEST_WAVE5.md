# Wave 5 playtest list (2026-12-22)

Everything here was changed to follow the original's scripts and has only been checked by
automated tests, never on a screen. If something looks wrong, compare it with the original
game first: many of these look odd there too.

## Changes to get used to first

- **Keyboard:** WASD or arrows, Space = jump, Ctrl = attack, T = magic, Enter = pause.
  Z, X and C do nothing any more. The debug heal key moved from T to F8 (F2 since 2026-12-24).
- **Debug keys** (B, G, I, K, L, P, 0, Tab, F5-F9, Page Up/Down ...) and the speed and room texts
  are off. Turn them on in OPTIONS > DEV TOOLS > DEV TOOLS STATE; the choice is saved. A start
  with `--scene=` or `--debugkeys` has them on. Switching off also undoes slow motion, freeze,
  hitboxes and the debug panel.
- **Saving:** the game no longer saves by itself after a boss or at the crystal statue. Only the
  save screen, the save NPC and the file menu save.
- **Where a file starts:** in the last town whose save house was used, else at the North Palace.
  CONTINUE after dying in a palace starts at its entrance. Older saves start at the North Palace
  once.
- **Controller:** buttons have the original's names and places, triggers can be chosen too, and
  picking a button already in use swaps the two.
- Window starts at scale 4 (3 on a 1080p screen). F = fullscreen, Ctrl+G = window size.
- Music is louder than before.

## Link

- Flash and hurt colours; blinks only at the end of the invulnerable time.
- Walk speed of the animation, crouch after a hard landing, no jump out of a hit.
- Downthrust works when walking off a ledge. Up-stab stops his rise while it touches an enemy.
- A near miss does not wound; it only clanks on armoured enemies.
- One sword beam at a time (two with the upgrades). Beams and flames go through walls.
- Shallow water slows him and splashes. The rescue fairy needs the fairy item.
- Tiles at chest height block him. Jumping off a moving platform keeps part of its speed.

## Rooms, doors, lifts

- About 0.7 s of blank between rooms; music starts when the room shows; short walk-in.
- The room shows for two frames before its enemies appear. Enemies face left at first.
- Leaving needs Link's middle to pass the screen edge. Doors need Up pressed anew, on the
  floor row. Two town pipes are entered with Down.
- No jumping off lifts. Lifts stop during dialogues.
- Maze Island: four cage lifts, and the exit puzzle down, right, right, up.
- Locked doors push Link back instead of being walls.
- Death brings Link back at the exit he came in by.
- **New:** coming down the chimney of the houses in Mido, Darunia and Nabooru, Link falls out
  of the fireplace.
- **New:** coming from the east into the Mido house, he stands behind a stone face; it opens
  row by row and he walks out. It stays open.

- **New:** water, lava and waterfalls move in every room.
- **New:** clouds and sky colours as in the original: storm clouds on the road to the Great Palace;
  Maze Island fields, Bulblin and others no longer have a black or wrong sky.
- **New:** bubbles crawl along platform chains on Maze Island (`MazIs_AA`, `MazIs_AB`).

- After the black screen the room stands empty for two frames, then Link, enemies, torches, items,
  doors and lifts appear together. That gap is the original's. Before, the torches, items, doors
  and lifts flickered in it.
- Dark caves: 35 more rooms are dark without the candle, all in the east: the caves `_EastA_8` to
  `_EastA_14`, `_EastA_34`, and the DRAGMIRE caves `_EastA_80` to `_EastA_B2`. They were always
  bright in the port by mistake. Rooms with two lit torches stay bright.

## Overworld

- **New:** water moves. The flute's whirlwind carries Link.
- No HUD. Landing cells on Death Mountain and Maze Island. Raft sprite, four-way walking.
- Falling into a hole shows the picture with dithered stripe ends.
- Flute, hammer and encounters: no early encounters in the north-west start region.

## Towns

- Wise men and sword teachers start talking by themselves, cast on Link, refill magic and open
  the pause menu on SPELL. The FAIRY teacher turns Link into a cucco.
- Leaving a room ends a talk silently. Enemies and shots keep moving during dialogues.
- Old Kasuto: no doubled fires, own enemy colours.
- Nabooru's fountain cave: dry until the quest is done, then blocks crack, water falls row by
  row, a door opens at the end.
- The headstone ghost (West Hyrule): stand on the headstone facing right for 30 seconds with
  no button held.
- Medicine is a plain plant, without liquid.
- **New:** wise men move while they wait. Bagu has the ferryman's portrait on his wall. The house
  Bot rolls about, the house Ache hangs upside down.
- **New:** Bulblin: two townspeople fly, its wizard has wings, monsters walk its streets.
- **New:** you can talk to people from a little further away, but to signs only from close up.
  People turn to Link about once a second. A door lady turns to her door while the text is up.
- **New:** correct texts: the signs in Rauru, Bulblin and the fast-travel caves, the locked church
  door in Mido, the hero's grave (ERDRICK), the hint about a heart in North Castle field.
- **New:** running water in town fountains (Nabooru's only after its quest), skulls and a child's
  picture on walls, the trophy on Ruto's shelf after its quest.

## Items

- **New:** a heart or magic piece is held up as a blinking container; short tune for a piece, long
  one when a container is full. The screen flashes only for real items, not for maps or dolls.
- **New:** the sword lies upside down on its pedestal; the fairy hovers and flutters.

## Enemies

- **New:** all enemies, townspeople and some items are drawn 1 px lower than before, so feet touch
  the floor as in the original.
- Hit and dying enemies cycle through four colour sets. Stunned enemies do not hurt by touch.
- Moa, Bago, Ra, Mau, Moby, Snaraa, Wosu and Moblins drain experience by touch.
- Iron Knuckle patrol and duel; a low stab beats a standing shield.
- Geldarm rises slowly and is white. Tall ones die with two explosions.
- Ache and Deeler hang upside down. Magnot reacts only in its own corridor.
- A giant bubble splits into two fast ones. Bago goes through walls. Bots fly off ledges.
- Goriya's boomerang drifts and drops after the shield. Axes, maces and rocks spin.
- Shots hit walls at their middle. Flames sit a few pixels lower.
- Kakusu: small slimes with eyes and mouth; some invisible until revealed.
- **New:** spike rollers are blue unless marked red and touch only with their lower half; the
  sword clanks on them, and destroys them with the sword upgrade.
- **New:** the giant Bot is drawn 8 px further right, over its hitbox.
- **New:** the eye turrets on Maze Island do not hurt by touch; some shoot fireballs and start
  half a second late.

## Solid objects

- Gear platforms carry Link, enemies and items. The raft bobs and sits 4 px lower.
- Smashers shake, strike, push and squash. Push blocks clank, explode when broken, do not come
  back during the visit. One can fall into the room below.
- Falling palace blocks can be smashed without harm.
- Pressure plates react only at floor height.

## Palaces

- **New:** the pause map shows every floor of a palace, not only the entrance floor, and uncovers
  room by room.
- The crystal can be placed; life and magic refill slowly; the last barrier opens one pillar per
  crystal. The lava wall in the last palace has moving waves and drowns Link.
- Dark rooms are dark from their first picture; before, they flashed up bright for a moment.
- Enemies and bosses use the palace's colours. Dark rooms flicker shots to the room's colours.
- The second quest's Triforce wall in East Hyrule opens with a ceremony.

## Bosses

- **New:** Horsehead, Helmethead and Gooma walk in short steps, are pushed back by hits, turn
  only every half second. Their mace or ball throws Link further and turns them to him.
- **New:** Gooma swings the ball about 3/4 s before lashing. Only his lower body can be hit.
- **New:** Barba is hit only at the head, only while it is fully on screen; the neck is harmless.
- **New:** after a hit you must pull the sword back before the next one counts (Barba,
  Thunderbird, turrets).
- Arena walls and gates; red screen when a boss dies; the screen shakes with black edges.
- Ganon: solid bodies, stabbing the big Moai clanks, colours and flashing, the last form's sky
  turns red, then brown.
- The shadow boss falls fully off the screen.
- **New:** the Triforce Keeper moves while you walk up to her.

## HUD and menus

- HUD positions, next-level icon, spell name flash, mirrored lives icon.
- Pause menu unrolls from the top; items grid, life dolls, containers, maps, feather. Only A/B
  (jump/attack) turn pages. Closing from the map shows the previous page.
- Map paper unrolls; the big palace map scrolls with the arrows.
- Level-up menu icons and refill.
- Options: back with pad B, Esc or Backspace; settings wrap; FORCE GAMEOVER asks yes or no.
- File select: icons 4 px up-left, the magic button moves the cursor.
- Title text in step with the music. Scanlines and bloom cover HUD and menus.

## Hidden jokes

- Hold pad Up for about 4 seconds at Bagu (scrambled Link) or at "I AM ERROR" (scrambled
  letters). Link is also scrambled on April 1st.

## A question only the original can answer

- The bumpers in the Maze Island room `_MazIs_FE` (tile file `MazIs_254`): do they move from
  side to side in the original, or stand still? In the port they move.

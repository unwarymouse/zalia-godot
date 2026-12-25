# Playtest: bug sweep, third pass (2026-12-24)

Checked by script in the project and in the exported program, seen by nobody. Rooms can be reached with the room jump of DEV
TOOLS STATE. `PLAYTEST_SWEEP.md` and `PLAYTEST_PASS2.md` come first.

**Used up is used up**
- [ ] Healing fairy in `_PalcA_7`: use her, leave the room, come back: she is gone. Leave the palace and come back: she is there.
- [ ] A statue that gives a jar (`_PalcA_00`): take the jar, leave, come back: nothing more comes out. Strike it and leave the jar:
  it can be struck again at the next visit.
- [ ] The same with a statue that sends out a knight: dead means no second one before the palace was left.

**Comes back in time**
- [ ] The shaft `_PalcC_11` and the wide room `_MazIs_9`: an enemy you killed is back as soon as its place was out of view and
  comes in again. More enemies than before. Too hard anywhere?

**ENIGMA**
- [ ] Cast it with a statue in view: only the enemies become Bots, the statue still gives its jar.
- [ ] Kill the Bot, leave the room, come back: neither the Bot nor the enemy it was is there.

**Save held by another program**
- [ ] Only if a backup or a virus scanner ever gets in the way: the slot shows DAMAGED. Open the file screen again a moment
  later: the game is there. Do not erase it.

**Six small things that now match the original** (2026-12-24)
- [ ] Hit an Iron Knuckle so that he dies and leave the room at once: he is there again. Wait until he is gone: he stays away.
- [ ] Wound an Iron Knuckle, run far away, come back: he still has his wounds (fewer blows than a fresh one).
- [ ] Save house: the jingle comes after the last letter. Close the box early: no jingle, saved all the same.
- [ ] Target game in `_TownA_90`: Link walks to his place, picks up speed and stops exactly there.
- [ ] Full screen (F): no mouse pointer over the game. Back in the window: it is there again.
- [ ] `ZALiA.exe` has the heart in the Explorer, in the window's corner and in the taskbar, and the window is called ZALiA.

**Changing the game with files** (2026-12-24, `docs/MODDING.txt`)
- [ ] Tiled opens `rm_tile_data\TownA\TownA_000.json` with its tiles. Move some, save, enter the room again: the change is there.
- [ ] A picture from `assets_original.zip`, painted over and put in `assets` in the same subfolder: it is in the game after a new start.
- [ ] Take the file away again: the original picture is back.
- [ ] A picture in `custom_dungeon_graphics` and a new randomizer game with palace tiles on: one palace looks like it.

**The overworld in Tiled** (2026-12-24, `docs/MODDING.txt`)
- [ ] Tiled opens `ow_tile_data\OvrwA_00.json`: ground, markers and walls can be seen, each in its layer.
- [ ] Move both markers of Rauru (column 86, row 93) a few tiles, paint wood where the town was, save, start again: the town is at the
  new place, Link walks in and out there, and the old place is wood.
- [ ] Take the changed map away again: everything is as before.

**Two things that now match the original** (2026-12-24, in the normal game too)
- [ ] The cave at column 101, row 105, south-east of Rauru, is gone: a mountain. It is only there when items are shuffled. The same for
  the boulder on the pass south of Rauru: break it and walk through, no cave opens.
- [ ] Break a boulder, open the map in the pause menu: the boulder is gone there too.

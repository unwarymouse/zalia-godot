# Playtest: bug sweep, second pass (2026-12-24)

Nothing here was seen on a screen or heard. `notes/PLAYTEST_SWEEP.md` (first pass) comes first; this list is what the second
pass added. Rooms can be reached with the room jump of DEV TOOLS STATE.

**The two new messages.** Make a copy of `%APPDATA%/Godot/app_userdata/zalia-godot` first.
- [ ] Put a few letters into `save_2.json` and delete `save_2.json.bak`: the file screen shows DAMAGED, the slot can only be
  erased, and `save_2.damaged` keeps the old text.
- [ ] Make a save read-only (Explorer, Properties), then save in a save house: SAVE FAILED at the top for four seconds, no
  jingle. Readable over a bright room? SAVE & QUIT: the CONTINUE screen stays.

**Room changes**
- [ ] Go down a pipe in a town, press Escape while Link sinks, YES, CONTINUE: he starts where a run starts and stays there.
- [ ] The same in the fall between two palace rooms. The CONTINUE screen takes keys at once; its music comes a moment later.
- [ ] Press O, then Escape, just as a room changes: both menus can be seen and used, and the change goes on afterwards.
- [ ] Press O the moment a room appears: the enemies come only after the menu is closed.

**Cucco**
- [ ] Turn into the cucco and back, on the ground and in the air: no jump, no sinking into the floor. The wise man's lesson: the
  cucco stands on the floor at once.
- [ ] Bounce off a Blooby with the down thrust (`_EastA_B3`): a little higher than before.
- [ ] Enter the shooting gallery as the cucco: feet on the floor.

**Menus, doors, sound**
- [ ] Level-up menu, Escape, NO, Escape again at once, YES. At the next level-up the prices and the XP are right.
- [ ] Bulblin with the MASK: the daughter's door opens, lets Link in and shuts. A new file without the MASK in the same
  session: one door leaf only.
- [ ] Boss rooms: the gates shut and open as they should.
- [ ] A music set of the SteelCrescent kind: after a jingle and a quick room change the next track has its full volume.

**Window, keys, pads** (no test can do these)
- [ ] Hold Right, Alt + Tab away, come back: Link must not keep running.
- [ ] Full screen and back, very small and very wide windows. On a screen of 1366 x 768 the picture is only twice its size, with
  wide borders.
- [ ] Pull the pad out while playing and in the controls page, put it back.
- [ ] Visit the merchant in `_TownA_90` twice: same colours.

**The exported game**
- [ ] Start `ZALiA.exe`, play a few minutes, save, quit, start again, load. Play the ending if you have a file near it.

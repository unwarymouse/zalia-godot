# ZALiA in Godot

A port of **ZALiA** (*Zelda Again: Link is Adventuresome*) from GameMaker: Studio 1.4 to Godot 4.7.

[ZALiA](https://github.com/ZA-LiA/ZALiA) is HoverBat's fan game based on *Zelda II: The Adventure of Link*. Its gameplay is a direct
translation of the original's assembly code, with a lot of new content on top. This port aims to play exactly like it: the same speeds,
hitboxes, enemies and random numbers, down to seeds of the original randomizer that build the same world here.

This is an unofficial fan project. It has no connection to Nintendo, and it is not made by the ZALiA team. If you just want the original
game, get it [from HoverBat](https://hoverbat.itch.io/ziiaol).

**This is still a beta.** I have yet to beat Hard mode myself, so expect some bugs and rough edges. If you find one, please
[open an issue](https://github.com/unwarymouse/zalia-godot/issues).

## What is in it

**From the original**

- the whole adventure: overworld, towns, caves, all palaces, every boss, the ending, and the second quest (793 rooms)
- the randomizer: items, spells, enemies, palaces, bosses, towns, scenes, costs and colours, with hints
- 44 skins for Link and several sets of music and sounds
- the original's options, among them the DEV TOOLS page

**Added by this port**

- **Hard mode** (DIFFICULTY on the REGISTER page): more and stronger enemies. On Normal the game stays like the original.
- **Adventures** in the folder `mods`, which you choose when you register a name, and an **editor** inside the program for rooms,
  enemies, doors, the overworld, texts and the numbers of the game. It shows a map of the rooms, looks for problems, and can also make
  variants of enemies, such as a Stalfos that shoots.
- **Files next to the program** take the place of the built-in ones, in the way of classic Doom mods. Whatever is missing comes from the
  program.
- SELF-HEALING on the DEV TOOLS page, and safer saves: a damaged file is marked, and the game tells you when saving failed.

## Playing

Everything is on the [releases page](https://github.com/unwarymouse/zalia-godot/releases). Only the Windows version has been tested;
those for Android and Mac have started in test environments, but are otherwise untested.

- **Windows:** unpack the zip and start `ZALiA.exe`.
- **Android:** open the `.apk` on the phone and allow the installation. You need a controller, there are no buttons on the screen.
- **Mac:** unpack the zip and read `MAC.txt` first; the Mac asks before it starts an app from outside the App Store.

| | Keyboard | Controller |
|---|---|---|
| Move | WASD or arrow keys | D-pad |
| Jump | Space | A |
| Attack | Ctrl | X |
| Magic | T | Back |
| Pause | Enter | Start |
| Options | O | both shoulder buttons + Y |
| Fullscreen | F | |
| Sounds, music on or off | N, M | |

The buttons of the controller can be changed in the options, the keys cannot, as in the original.
With several controllers, or an adapter that shows up as several, the game follows the one you press a button on;
CONTROLLER SLOT and AUTODETECT on the page EDIT CONTROLS keep it to one.

On Windows the saves are in `%APPDATA%\Godot\app_userdata\zalia-godot`. On Android they are inside the app and go when you remove it.

## Mods and the editor

To play an adventure, unpack it into the folder `mods` and choose it at ADVENTURE on the page REGISTER YOUR NAME. Once you
have one, the game can also unpack the next zip for you; on Android it always does. To make one:

```
ZALiA.exe --edit mymod      open the editor; makes mods\mymod if it is not there
ZALiA.exe --mod mymod       play it at once
ZALiA.exe --mod example     play the small example from the release zip
```

[docs/MODDING.txt](docs/MODDING.txt) explains everything: the editor, variants of enemies, maps in Tiled, tables, pictures and sounds.

Take adventures only from people you trust. The game has not been checked against files made to do harm.

## Building it

You need Godot **4.7** (the standard version, not .NET). For an `.exe` you also need its export templates.

```
godot --headless --path godot --import        once after cloning, and after adding a script with a class_name
godot --path godot                            play
godot --headless --path godot --export-release "Windows Desktop" ../build/ZALiA.exe
```

Make the folder `build` before you export. The first import takes a minute or two. If an import after an update prints script errors
about unknown classes, run it once more.

To pack a release with the maps, the tables, the example adventure and the licences next to the program (needs Python with Pillow),
and to make the Android app with the licences in it:

```
python scripts/make_release.py build/ZALiA.exe build/ZALiA.zip
python scripts/make_android_release.py <path of Godot> build/ZALiA.apk
```

Start options for development go after `--`:

```
godot --path godot -- --room=_PalcA_D --play          start in a room
godot --path godot -- --room=_PalcA_D --play --hard   the same in Hard mode
godot --headless --path godot -- --room=_TownA_1 --play --frames=600    run 600 frames and quit
```

## Tests

Seven probes compare the port with values worked out from the original's code. Run them after every change:

```
godot --headless --path godot -s tests/probe_player.gd
```

The others are `probe_services`, `probe_enemy_ai`, `probe_palace`, `probe_overworld`, `probe_load_all` and `probe_ui`. The exit code
proves nothing; read the last lines and look for `FAIL` and `SCRIPT ERROR`.

Two bigger suites play the real game, from the title screen to boss fights (PowerShell 7; the path to Godot stands at the top of
`godot/tests/sweep/godot.ps1`). They use save folders of their own.

```
godot/tests/sweep/pass1/run_tests.ps1 -Root .
godot/tests/sweep/pass2/run_tests.ps1 -Root .
```

## Where things are

| Folder | |
|---|---|
| `godot/` | the port: `scripts/` (game), `core/` (arithmetic, random numbers, mod files), `ui/`, `editor/`, `data/` (tables), `tests/` |
| `extracted/` | the original's code and data, taken out of the game. The reference for everything; never edited |
| `scripts/` | tools that turn `extracted/` into `godot/data`, and the one that packs a release |
| `docs/` | the modding guide, licences, and notes on how the original works (`docs/gm/`) |
| `notes/` | plans and research from the work so far |

Rooms are data, not Godot scenes: there is one scene, and `godot/scripts/main.gd` steps the game by hand, 60 times a second at 480 x 270.

If you want to change the code, read these first:

- [GM_PORTING_PLAYBOOK.md](GM_PORTING_PLAYBOOK.md): how to read the original's code and carry it over
- [ARCHITECTURE.md](ARCHITECTURE.md): how the original and the port are built
- [GM_ARCHITECTURE.md](GM_ARCHITECTURE.md): collisions, hitboxes and attacks
- [PORT_HANDOFF.md](PORT_HANDOFF.md): what has been done, and why it is the way it is

Two rules matter most. The original's speeds are signed bytes in sixteenths of a pixel (`godot/core/fixed_math.gd`), and they stay that
way, because that arithmetic is how the game feels. And nobody guesses what the original does: its code is in `extracted/code/`.

## What is missing

- The editor cannot change pictures and sounds yet. That works by hand, see the modding guide.
- A few rows of the original's developer tools, and its own test keys.
- One set of controller buttons counts for every controller; the original keeps one for each model.

[DEFERRED.md](DEFERRED.md) has the full list, with reasons.

## Credits and licences

- **ZALiA** by [HoverBat](https://github.com/HoverBat1) and the people who contributed to it, music, sounds and skins included.
  Its licence is in [docs/licenses/ZALiA.txt](docs/licenses/ZALiA.txt) and has to come with every copy.
- **The port's own code** is under the same terms: [LICENSE](LICENSE).
- **Godot Engine**: [docs/licenses/GODOT.txt](docs/licenses/GODOT.txt).
- *Zelda II: The Adventure of Link* and its characters belong to Nintendo.

"""Pack the Mac app that Godot exported (preset macOS, as a .zip) for players.

    python scripts/make_mac_release.py <exported zip> <new zip>

ZALiA.app, ZALiA Editor.command, MAC.txt, MODDING.txt and licenses/. The mods are not beside the app but in the player's
Library folder (ModInfo.beside): a Mac starts a downloaded app from another place, where nothing lies next to it.
"""
import os
import sys
import zipfile

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
MAC = """ZALiA in Godot, for the Mac (beta)

STARTING IT THE FIRST TIME
The app is not signed with a paid Apple account, so the Mac refuses it at first.
1. Double-click ZALiA. A message says that it could not be checked. Close it.
2. Open System Settings > Privacy & Security, scroll down and click "Open Anyway".
3. Start it again and confirm. From then on it starts like any other app.
"ZALiA Editor.command" may ask for the same once more.

KEYS
Move: WASD or arrows. Jump: Space. Attack: X or Ctrl. Magic: T. Pause: Enter. Options: O. Fullscreen: F.
Use X with the arrow keys: Ctrl with an arrow key changes the desktop on a Mac.
In the editor, Cmd takes the place of Ctrl.

YOUR FILES
Saves:  ~/Library/Application Support/Godot/app_userdata/zalia-godot
Mods:   the folder game/mods in there
To get there: in the Finder, Go > Go to Folder, and paste the line above.
Unpack an adventure into that folder and choose it in the game: REGISTER YOUR NAME, row ADVENTURE. Or from the Terminal:
open -n ZALiA.app --args --mod NAME
The maps, tables and pictures to start from, which MODDING.txt describes, are in the Windows zip.
"""


def main(src: str, target: str) -> None:
    if os.path.exists(target):
        sys.exit("%s is there already" % target)

    def text(name: str, s: str, mode: int = 0o644) -> None:
        i = zipfile.ZipInfo("ZALiA/" + name, stamp)
        i.create_system, i.external_attr, i.compress_type = 3, (0o100000 | mode) << 16, zipfile.ZIP_DEFLATED
        out.writestr(i, s.encode())

    with zipfile.ZipFile(src) as z, zipfile.ZipFile(target, "w", zipfile.ZIP_DEFLATED) as out:
        stamp = z.infolist()[0].date_time
        for i in z.infolist():
            app, _, rest = i.filename.partition(".app/")
            n = zipfile.ZipInfo("ZALiA/ZALiA.app/" + rest, i.date_time)
            mode = 0o755 if "/MacOS/" in i.filename or i.is_dir() else 0o644
            n.create_system, n.compress_type = 3, zipfile.ZIP_DEFLATED
            n.external_attr = ((0o040000 if i.is_dir() else 0o100000) | mode) << 16
            out.writestr(n, z.read(i))
        text("ZALiA Editor.command", '#!/bin/sh\ncd "$(dirname "$0")" && open -n ZALiA.app --args --edit\n', 0o755)
        text("MAC.txt", MAC)
        for f in ("MODDING.txt", "licenses/GODOT.txt", "licenses/ZALiA.txt"):
            text(f, open(os.path.join(ROOT, "docs", f), encoding="utf-8").read())


if __name__ == "__main__":
    main(*sys.argv[1:3])

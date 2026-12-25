"""Extract each scene's backdrop (sky/clear) colour from the GM rm_data_init_*
scripts, so outdoor scenes get their blue sky instead of a black void.

set_rm_data(room, ..., "_Color"+COLORn_, "_Tile"+area+"NNN", ...) sets the room's
"_BackgroundColor" (p_Room_Start -> global.BackgroundColor_scene -> draw_clear).
The colour is color_str(p.C_xxx); C_xxx are BGR ints in p_init
(r = c&255, g = (c>>8)&255, b = (c>>16)&255). Default (no _Color arg) = black.
Keyed by SCENE/tile name, and by room ("_WestA_1E") for the rooms that share a map with
another room but not its colour. Output: godot/data/scene_backdrop.json
"""
import json
import os
import re
from collections import Counter

from extract_niao import CODE, read_rooms

OUT = os.path.join(os.path.dirname(__file__), "..", "godot", "data", "scene_backdrop.json")


def bgr_to_hex(c: int) -> str:
    return "#{:02X}{:02X}{:02X}".format(c & 255, (c >> 8) & 255, (c >> 16) & 255)


def main() -> None:
    pinit = open(os.path.join(CODE, "gml_Script_p_init.gml"), encoding="utf-8").read()
    colors = {m.group(1): bgr_to_hex(int(m.group(2)))
              for m in re.finditer(r"^(C_[A-Z0-9_]+) = (\d+);", pinit, re.M)}
    out, rooms = {}, {}
    for room, args in read_rooms()[1].items():
        args = [a for a in args if isinstance(a, str)]
        tile = next((a[len("_Tile_"):] for a in args if a.startswith("_Tile_")), None)
        name = next((a[len("_Color"):] for a in args if a.startswith("_Color")), "C_BLK1")
        if tile is None:
            continue
        if out.setdefault(tile, colors[name]) != colors[name]:
            rooms[room] = colors[name]
    json.dump({**out, **rooms}, open(OUT, "w"))
    print("wrote %s : %d scenes + %d rooms; %s"
          % (OUT, len(out), len(rooms), dict(Counter(out.values()).most_common())))


if __name__ == "__main__":
    main()

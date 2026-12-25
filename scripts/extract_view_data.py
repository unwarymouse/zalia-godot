"""Extract each scene's _View_Data (camera view-lock bits) from the GM
rm_data_init_* scripts, for faithful multi-page room handling.

set_rm_data(room, ..., "_Tile"+area+"NNN", ["_ViewXX"], ...) sets the room's
_View_Data to 1 by DEFAULT, overridden to str_hex(XX) by a "_ViewXX" arg.
Bits (used by rm_is_bottom_page_locked and g_Room_Start view-lock):
  bit 1 (View & 1) -> BOTTOM-page lock: camera pinned to the bottom page, so
                      the spawn is clamped down to the bottom (default!)
  bit 2 (View & 2) -> HORIZONTAL centre-lock: camera centred (also implied by a
                      2-page-wide room)
Keyed by SCENE/tile name (what the port loads). A room may show a tile file of
another area ("_Tile" + area_PZ + "010" in rm_data_init_MazIs_A.gml:340): the
name in the argument counts, not the script's own area.
Output: godot/data/scene_view.json
"""
import re
import glob
import os
import json

CODE = os.path.join(os.path.dirname(__file__), "..", "extracted", "code")
OUT = os.path.join(os.path.dirname(__file__), "..", "godot", "data", "scene_view.json")

# rm_data_init_<CODE>.gml  ->  its `area`
AREA = {
    "West_A": "WestA_", "East_A": "EastA_", "DthMt_A": "DthMt_",
    "MazIs_A": "MazIs_", "Town_A": "TownA_", "Town_B": "TownB_",
    "Palc_A": "PalcA_", "Palc_B": "PalcB_", "Palc_C": "PalcC_",
    "Palc_D": "PalcD_", "Palc_E": "PalcE_", "Palc_F": "PalcF_",
    "Palc_G": "PalcG_", "Palc_H": "PalcH_", "Palc_Z": "PalcZ_",
}


def main() -> None:
    out = {}
    rd = open(os.path.join(CODE, "gml_Script_RoomData_Create.gml"), encoding="utf-8-sig").read()
    areas = dict(re.findall(r'^\s*(area_[A-Z]{2}) = "_(\w+_)";', rd, re.M))   # :307-322
    for path in glob.glob(os.path.join(CODE, "gml_Script_rm_data_init_*.gml")):
        base = os.path.basename(path)
        m = re.search(r"rm_data_init_([A-Za-z]+_[A-Za-z])", base)
        if not m or m.group(1) not in AREA:
            continue
        areas["area"] = AREA[m.group(1)]
        for line in open(path, encoding="utf-8-sig"):
            if "set_rm_data(" not in line:
                continue
            nm = re.search(r'"_Tile" \+ (area\w*) \+ "(\d{3})"|"_Tile_(\w{5}_\d{3})"', line)
            if not nm:
                if '"_Tile' in line:
                    print("no row (default 1): " + line.strip()[:90])
                continue
            scene = nm.group(3) or areas[nm.group(1)] + nm.group(2)
            vm = re.search(r'"_View([0-9A-Fa-f]{2})"', line)
            view = int(vm.group(1), 16) if vm else 1     # default 1
            out[scene] = view
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    with open(OUT, "w") as f:
        json.dump(out, f)
    from collections import Counter
    hist = Counter(out.values())
    print("wrote %s : %d scenes; view histogram %s; WestA_076=%s WestA_000=%s"
          % (OUT, len(out), dict(sorted(hist.items())),
             out.get("WestA_076"), out.get("WestA_000")))


if __name__ == "__main__":
    main()

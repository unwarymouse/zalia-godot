"""Extract per-room map area names (dm_rm "<rm>_Map_Area_Name") for the pause
map's label ("NORTH CASTLE" inside WestA_000 etc.).

GM: PauseMenu_update.gml:69 reads dm_rm[g.rm_name + "_Map_Area_Name"], set by
the rm_data_init_* scripts via
    rm_num = N;
    set_rm_data(area + hex_str(rm_num), ..., "_Map_Area_Name" + _MapAreaName_X);
with the name vars declared at each file's head. set_rm_data.gml itself names
every palace room (:38-117) and town room (:172-202, init_data_town_1a.gml)
that has no name of its own; any other room reads "???". Room keys are area prefix +
hex(rm_num); the port's current_room strings use the same hex digits with
leading zeros stripped, so the JSON is keyed by prefix + DECIMAL rm_num and
the loader parses the port suffix as hex.

Output: godot/data/room_area_names.json  { "_WestA_:0": "NORTH CASTLE", ... }
"""
import json
import os
import re

CODE = os.path.join(os.path.dirname(__file__), "..", "extracted", "code")
OUT = os.path.join(os.path.dirname(__file__), "..", "godot", "data",
                   "room_area_names.json")

FILES = [  # (script, area prefix)
    ("gml_Script_rm_data_init_West_A.gml", "_WestA_"),
    ("gml_Script_rm_data_init_East_A.gml", "_EastA_"),
    ("gml_Script_rm_data_init_DthMt_A.gml", "_DthMt_"),
    ("gml_Script_rm_data_init_MazIs_A.gml", "_MazIs_"),
    ("gml_Script_rm_data_init_MazIs_A_1.gml", "_MazIs_"),
    ("gml_Script_rm_data_init_MazIs_A_2.gml", "_MazIs_"),
    ("gml_Script_rm_data_init_Town_A.gml", "_TownA_"),
    # Town_B unparked 2026-07-16 (CUCCO_TOWNB_PLAN): "BULBLIN" rows — the
    # pause map shows them only while disguised (PauseMenu_update.gml:59-71)
    ("gml_Script_rm_data_init_Town_B.gml", "_TownB_"),
] + [("gml_Script_rm_data_init_Palc_%s.gml" % p, "_Palc%s_" % p) for p in "ABCDEFGH"]

PALACE = {"_PalcA_": "PARAPA PALACE", "_PalcB_": "MIDORO PALACE",
          "_PalcC_": "ISLAND PALACE", "_PalcD_": "MAZE ISLAND PALACE",
          "_PalcE_": "PALACE ON THE SEA", "_PalcF_": "3-EYE ROCK PALACE",
          "_PalcG_": "GREAT PALACE", "_PalcH_": "DRAGMIRE TOWER"}
TOWN = {"_Rauru": "RAURU", "_Ruto": "RUTO", "_Saria": "SARIA", "_Mido": "MIDO",
        "_Nabooru": "NABOORU", "_Darunia": "DARUNIA", "_New_Kasuto": "NEW KASUTO",
        "_Old_Kasuto": "KASUTO", "_Bulblin": "BULBLIN"}
TOWN_VAR = re.compile(r'_town_name1 = "(\w+)"')
TOWN_ARG = re.compile(r'"_Town"\s*\+\s*_town_name1|"_Town(_\w+)"')

NAME_VAR = re.compile(r'var (_MapAreaName_\w+) = "([^"]*)"')
RM_SET = re.compile(r'rm_num = (\d+)')
RM_INC = re.compile(r'rm_num\+\+|rm_num \+= (\d+)')
AREA_SET = re.compile(r'set_rm_data\([^;]*"_Map_Area_Name" \+ (_MapAreaName_\w+)')
# Town_A glues key+value into ONE literal: ..., "_Map_Area_NameRAURU");
AREA_LIT = re.compile(r'set_rm_data\([^;]*"_Map_Area_Name([^"]+)"')


def main() -> None:
    out: dict[str, str] = {}
    names: dict[str, str] = {}          # var -> name, shared across MazIs parts
    rm_num = 0
    town = ""
    for fname, prefix in FILES:
        path = os.path.join(CODE, fname)
        if not os.path.exists(path):
            print("missing", fname)
            continue
        with open(path, encoding="utf-8", errors="replace") as f:
            for line in f:
                m = NAME_VAR.search(line)
                if m:
                    names[m.group(1)] = m.group(2)
                m = RM_SET.search(line)
                if m:
                    rm_num = int(m.group(1))
                elif RM_INC.search(line):
                    m2 = RM_INC.search(line)
                    rm_num += int(m2.group(1)) if m2.group(1) else 1
                m = TOWN_VAR.search(line)
                if m:
                    town = m.group(1)
                if line.lstrip().startswith("set_rm_data("):
                    m = TOWN_ARG.search(line)
                    if prefix in PALACE:
                        out[f"{prefix}:{rm_num}"] = PALACE[prefix]
                    elif m:
                        out[f"{prefix}:{rm_num}"] = TOWN[m.group(1) or town]
                m = AREA_SET.search(line)
                if m and m.group(1) in names:
                    out[f"{prefix}:{rm_num}"] = names[m.group(1)]
                else:
                    m = AREA_LIT.search(line)
                    if m:
                        out[f"{prefix}:{rm_num}"] = m.group(1)
    with open(OUT, "w") as f:
        json.dump(out, f, indent=0)
    print(f"wrote {OUT}: {len(out)} room names")
    for k in list(out)[:6]:
        print(" ", k, "->", out[k])


if __name__ == "__main__":
    main()

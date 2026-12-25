"""extract_ow_hidden_exits.py — the hidden-overworld-exit marker cells.

GM builds `HiddenExitIndicator_dg` while parsing the OW Tiled JSON
(Overworld_init_data_1.gml:701-708): every NONZERO tile of the authored
`_Hidden_Exits_Help` tilelayer appends its (clm,row). The MARK HIDDEN
OVERWORLD EXITS option (OptionsMenu_Other_update:75-87,
`g.HiddenExitIndicator_enabled`) then sparkles those cells in the OW
(Overworld_udp:229-297 / Overworld_Draw:26-40 — ported in ow_hidden_exits.gd).

Output: godot/data/ow_hidden_exits.json {"cells": [[clm,row], ...]}.

Run from repo root: python scripts/extract_ow_hidden_exits.py
"""
import json
import os

OW = os.path.join(os.path.dirname(__file__), "..", "godot", "data",
                  "ow_tile_data", "OvrwA_00.json")
OUT = os.path.join(os.path.dirname(__file__), "..", "godot", "data",
                   "ow_hidden_exits.json")

j = json.load(open(OW, encoding="utf-8-sig"))
w = int(j["width"])
cells = []
for lay in j.get("layers", []):
    if "_Hidden_Exits_Help" in str(lay.get("name", "")) \
            and lay.get("type") == "tilelayer":
        for i, v in enumerate(lay.get("data", [])):
            if v:
                cells.append([i % w, i // w])
with open(OUT, "w") as f:
    json.dump({"cells": cells}, f, indent=1)
print(f"wrote {OUT}: {len(cells)} hidden-exit cells")

"""Extract the pause-map OW terrain lookup (dm_terrain) from PauseMenu_Create.

GM's OW paper map does NOT scale the world tiles down -- each 16x16 overworld
tile maps through the authored table
    dm_terrain["_TSRC_16x16_to_8x8__Layer1/2" + hex(ts_list_idx) + hex(tile)]
to an 8x8 tile in the DEDICATED map tileset bg 38 = ts_Overworld_8x8_01
(PauseMenu_Create.gml:741-917; drawn by PauseMenu_draw_map.gml:8-29 at
8px/cell). ts list indexes (g_Create dl_tileset order 31,32,33,34,37,41,38...):
bg 37 (ts_Overworld_1) = 4, bg 41 (ts_OverworldAnim01) = 5.

The values are local var constants: literals, `NAME + 1` chains, and the
`_i = 248; var X = _i++;` solid-colour run -- a tiny sequential evaluator
covers all of them.

Output: godot/data/map_terrain.json
  { "layer1": { "<ts_idx>:<tile>": tsrc8, ... }, "layer2": { ... } }
"""
import json
import os
import re

SRC = os.path.join(os.path.dirname(__file__), "..", "extracted", "code",
                   "gml_Script_PauseMenu_Create.gml")
OUT = os.path.join(os.path.dirname(__file__), "..", "godot", "data",
                   "map_terrain.json")

TS_IDX = {"_TS1_IDX_": 4, "_TS2_IDX_": 5}   # dl_tileset positions of bg 37 / 41

VAR_LIT = re.compile(r"^(?:var )?(\w+) = (\d+);")
VAR_INC = re.compile(r"^var (\w+) = (\w+)\+\+;")
VAR_ADD = re.compile(r"^var (\w+) = (\w+) \+ (\d+);")
VAR_COPY = re.compile(r"^var (\w+) = (\w+);")
DK_SET = re.compile(r'^_dk = "(_TSRC_16x16_to_8x8__Layer\d)";|^var _dk = "(_TSRC_16x16_to_8x8__Layer\d)";')
MAP_SET = re.compile(
    r"^ds_map_set\(dm_terrain, _dk \+ (_TS\d_IDX_) \+ hex_str\((\d+)\), (\w+)\);")


def main() -> None:
    env: dict[str, int] = {}
    layers: dict[str, dict[str, int]] = {"layer1": {}, "layer2": {}}
    layer = None
    for line in open(SRC, encoding="utf-8", errors="replace"):
        line = line.strip()
        m = DK_SET.match(line)
        if m:
            name = m.group(1) or m.group(2)
            layer = "layer1" if name.endswith("Layer1") else "layer2"
            continue
        m = VAR_INC.match(line)
        if m and m.group(2) in env:
            env[m.group(1)] = env[m.group(2)]
            env[m.group(2)] += 1
            continue
        m = VAR_ADD.match(line)
        if m and m.group(2) in env:
            env[m.group(1)] = env[m.group(2)] + int(m.group(3))
            continue
        m = VAR_LIT.match(line)
        if m:
            env[m.group(1)] = int(m.group(2))
            continue
        m = VAR_COPY.match(line)
        if m and m.group(2) in env:
            env[m.group(1)] = env[m.group(2)]
            continue
        m = MAP_SET.match(line)
        if m and layer is not None:
            ts_idx = TS_IDX[m.group(1)]
            tile = int(m.group(2))
            val = env.get(m.group(3))
            if val is None:
                print("UNRESOLVED value:", line)
                continue
            layers[layer]["%d:%d" % (ts_idx, tile)] = val
    with open(OUT, "w") as f:
        json.dump(layers, f, indent=0)
    print("wrote %s : layer1=%d layer2=%d entries"
          % (OUT, len(layers["layer1"]), len(layers["layer2"])))
    # spot checks against the GML (Create:784 tile 48 -> _TSRC_SOLID_GREEN1=253;
    # :826 TS2 248 -> _TSRC_PATH1=240; layer2 :916 TS2 248 -> _TSRC_MONSTER1=232)
    assert layers["layer1"]["4:48"] == 253, layers["layer1"]["4:48"]
    assert layers["layer1"]["5:248"] == 240
    assert layers["layer2"]["5:248"] == 232
    print("spot checks OK")


if __name__ == "__main__":
    main()

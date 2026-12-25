"""Bake the overworld exit spawn cells from the Tiled OW map's `_AccessOw`
properties, so leaving a room to the overworld drops Link on the correct
walkable tile (the GM offsets the entrance cell; the raw entrance is often a
solid water/wall cell).

Each `_Exit_*` object carries `_RmName` and `_AccessOw` (e.g. "10+00+01_1, ").
Per the GM (Overworld_init_data_1): a group `NN s RR s CC _ D` means exit-num
NN, row-offset (sign s, hex RR), col-offset (sign s, hex CC), facing dir D.
The overworld spawn = (entrance_row + roff, entrance_clm + coff).

Keyed by the entrance cell "clm,row" (unique per exit, and matches ow_map.json's
`exits` which the port already looks up), value {col, row, dir}.
Output: godot/data/ow_tile_data/ow_exit_spawns.json
"""
import json
import os

OW = os.path.join(os.path.dirname(__file__), "..", "godot", "data",
                  "ow_tile_data", "OvrwA_00.json")
OUT = os.path.join(os.path.dirname(__file__), "..", "godot", "data",
                   "ow_tile_data", "ow_exit_spawns.json")


def _off(sign: str, hexval: str) -> int:
    v = int(hexval, 16)
    return v if sign == "+" else (-v if sign == "-" else 0)


def main() -> None:
    j = json.load(open(OW, encoding="utf-8-sig"))
    out = {}
    signs = set()
    for layer in j["layers"]:
        if layer.get("type") != "objectgroup" or "_Exit_" not in layer.get("name", ""):
            continue
        for o in layer.get("objects", []):
            props = {p["name"]: p["value"] for p in o.get("properties", [])}
            acc = props.get("_AccessOw")
            if not acc or "_RmName" not in props:
                continue
            clm = int(o["x"]) // 16
            # _Exit_* objects are Tiled TILE objects (have a gid) -> anchored at
            # the BOTTOM-left, so the object's cell row is y/16 - 1.
            row = int(o["y"]) // 16 - 1
            grp = acc.split(",")[0].strip()          # primary OW access
            if len(grp) < 10:
                continue
            signs.add(grp[2])
            signs.add(grp[5])
            roff = _off(grp[2], grp[3:5])
            coff = _off(grp[5], grp[6:8])
            d = grp.rsplit("_", 1)[-1][:1]
            direction = int(d, 16) if d and d in "0123456789abcdefABCDEF" else 0
            out["%d,%d" % (clm, row)] = {"col": clm + coff, "row": row + roff,
                                         "dir": direction}
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    with open(OUT, "w") as f:
        json.dump(out, f)
    print("wrote %s : %d exit spawns; offset sign chars seen %s"
          % (OUT, len(out), sorted(signs)))


if __name__ == "__main__":
    main()

"""data/tile_walls.json: what a tile of the original usually is for Link. picture -> {tile: 1 wall, 2 platform}; a tile
that is not there is no wall, or the original has it both ways. Only layers behind Link count.

    python scripts/make_tile_walls.py [<project folder>]
"""
import glob
import json
import os
import re
import sys
from collections import Counter, defaultdict

ROOT = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
DATA = os.path.join(ROOT, "godot", "data")
GID = 0x1FFFFFFF
LEAST, SURE = 4, 0.75                          # so many uses, so large a share


def main() -> None:
    seen = defaultdict(Counter)
    for file in sorted(glob.glob(os.path.join(DATA, "rm_tile_data", "**", "*.json"), recursive=True)):
        with open(file, encoding="utf-8-sig") as f:
            m = json.load(f)
        walls = next((l for l in m.get("layers", []) if l["name"].startswith("SOLIDS") and "data" in l), None)
        if walls is None:
            continue
        kind = [((v - 1) & GID) & 255 if v else 0 for v in walls["data"]]
        sets = sorted((t["firstgid"], os.path.basename(t.get("source", "")).split(".")[0]) for t in m["tilesets"])
        for l in m["layers"]:
            if l.get("type") != "tilelayer" or not re.match(r"BG\d\d", l["name"]):
                continue
            for i, v in enumerate(l["data"][:len(kind)]):
                if v:
                    first, name = [s for s in sets if s[0] <= v & GID][-1]
                    seen[name, (v & GID) - first][kind[i]] += 1
    out = defaultdict(dict)
    for (name, tile), n in sorted(seen.items()):
        what, times = n.most_common(1)[0]
        if what in (1, 2) and sum(n.values()) >= LEAST and times >= SURE * sum(n.values()):
            out[name][str(tile)] = what
    with open(os.path.join(DATA, "tile_walls.json"), "w", encoding="utf-8", newline="\n") as f:
        json.dump(out, f, separators=(",", ":"))
    print("%d pictures, %d tiles" % (len(out), sum(map(len, out.values()))))


main()

#!/usr/bin/env python3
"""Pre-classify palace FGWALL tiles for the R5 dungeon-tileset randomizer.

Offline twin of the GM runtime census set_rm_data_1a.gml:83-266 (and of the
generator's own disk parse, Rando_randomize_dungeon_tilesets.gml:135-260 —
both use the same class lists and produce the same grid): for every palace
tile file, find the tileset whose "source" contains the area's canonical
dungeon tileset name, scan every layer whose name contains "FGWALL01_01",
and classify each matching-tileset TSRC into a wall-type code:

    corner TL=10 TR=9 BL=6 BR=5   side T=8 B=4 L=2 R=1   FILL=16
    (bitfield: 1=right edge, 2=left edge, 4=bottom edge, 8=top edge)

Also records the FGWALL bounds (min/max over ALL matching-tileset cells,
set_rm_data_1a:201-219 — updated whether or not the cell classified) and
the full FGWALL01_01 layer-name strings (the `_WallStyle01<file><layer>`
marker keys are built from them).

Output: godot/data/wall_data.json =
  { "<file>": {"w", "h", "xl", "xr", "yt", "yb",
               "layers": [full layer names], "grid": base64 row-major bytes},
    ... }
Only files with at least one classified (nonzero) cell are emitted (the
GM `_wall_part_data_was_set` gate). Deterministic: sorted keys, sorted files.
"""
import base64
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DATA = ROOT / "godot" / "data"
OUT = DATA / "wall_data.json"

# Rando_randomize_dungeon_tilesets.gml:66 / set_rm_data_1a.gml:86-108
AREAS = {
    "PalcA": "ts_DungeonA01",
    "PalcB": "ts_DungeonB01",
    "PalcC": "ts_DungeonC01",
    "PalcD": "ts_DungeonD01",
    "PalcE": "ts_DungeonE01",
    "PalcF": "ts_DungeonF01",
    "PalcG": "ts_DungeonG01",
}

# The shared class lists (set_rm_data_1a.gml:58-80 ==
# Rando_randomize_dungeon_tilesets.gml:67-89, verbatim).
CORNER_TL = {0, 4, 76, 78, 96, 100}
CORNER_TR = {3, 7, 77, 79, 99, 103}
CORNER_BL = {48, 52, 112, 116, 124, 126}
CORNER_BR = {51, 55, 115, 119, 125, 127}
SIDE_T = {1, 2, 5, 6, 64, 65, 97, 98, 101, 102, 104, 105}
SIDE_B = {49, 50, 53, 54, 82, 83, 113, 114, 117, 118, 120, 121}
SIDE_L = {16, 20, 32, 36, 68, 84, 92, 94, 106, 108, 110, 122}
SIDE_R = {19, 23, 35, 39, 71, 87, 93, 95, 107, 109, 111, 123}
FILL = set(
    [8, 9, 10, 11, 12, 13, 14, 15]
    + [17, 18, 21, 22, 24, 25, 26, 27, 28, 29, 30, 31]
    + [33, 34, 37, 38, 40, 41, 42, 43, 44, 45, 46, 47]
    + [56, 57, 58, 59, 60, 61, 62, 63]
    + [66, 67, 69, 70, 72, 73, 74, 75]
    + [80, 81, 85, 86, 88, 89, 90, 91]
)


def classify(tsrc: int) -> int:
    if tsrc in CORNER_TL:
        return 10
    if tsrc in CORNER_TR:
        return 9
    if tsrc in CORNER_BL:
        return 6
    if tsrc in CORNER_BR:
        return 5
    if tsrc in SIDE_T:
        return 8
    if tsrc in SIDE_B:
        return 4
    if tsrc in SIDE_L:
        return 2
    if tsrc in SIDE_R:
        return 1
    if tsrc in FILL:
        return 16
    return 0


def process_file(path: Path, ts_name: str):
    j = json.loads(path.read_text(encoding="utf-8"))
    ts_idx = -1
    for i, ts in enumerate(j.get("tilesets", [])):
        if ts_name in str(ts.get("source", "")):
            ts_idx = i
            break
    if ts_idx == -1:
        return None
    w = int(j["width"])
    h = int(j["height"])
    grid = bytearray(w * h)
    xl = xr = yt = yb = None
    layers = []
    was_set = False
    for layer in j.get("layers", []):
        lname = str(layer.get("name", ""))
        if "FGWALL01_01" not in lname:
            continue
        layer_marked = False
        for k, gid in enumerate(layer.get("data", [])):
            if gid == 0:
                continue
            clm = k % w
            row = k // w
            t = abs((gid - 1) & 0x3FFFFFFF)
            tsrc = t & 255
            if ((t >> 8) & 255) != ts_idx:
                continue
            code = classify(tsrc)
            if code:
                grid[row * w + clm] = code
                was_set = True
            if was_set:
                layer_marked = True
            # bounds update for EVERY matching-tileset cell (:201-219)
            xl = clm if xl is None else min(xl, clm)
            xr = clm + 1 if xr is None else max(xr, clm + 1)
            yt = row if yt is None else min(yt, row)
            yb = row + 1 if yb is None else max(yb, row + 1)
        if layer_marked:
            layers.append(lname)
    if not was_set:
        return None
    return {
        "w": w, "h": h,
        "xl": xl, "xr": xr, "yt": yt, "yb": yb,
        "layers": layers,
        "grid": base64.b64encode(bytes(grid)).decode("ascii"),
    }


def main() -> int:
    out = {}
    stats = []
    for area in sorted(AREAS):
        adir = DATA / "rm_tile_data" / area
        if not adir.is_dir():
            print(f"WARNING: missing area dir {adir}", file=sys.stderr)
            continue
        n = 0
        for f in sorted(adir.glob(f"{area}_*.json")):
            entry = process_file(f, AREAS[area])
            if entry is not None:
                out[f.stem] = entry
                n += 1
        stats.append(f"{area}: {n} files with wall data")
    OUT.write_text(json.dumps(out, sort_keys=True, separators=(",", ":")),
                   encoding="utf-8")
    for s in stats:
        print(s)
    print(f"wrote {OUT} ({len(out)} files, {OUT.stat().st_size} bytes)")
    return 0


if __name__ == "__main__":
    sys.exit(main())

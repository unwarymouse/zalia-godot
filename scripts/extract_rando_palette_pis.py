#!/usr/bin/env python3
"""Bake the palette-rando support data (R4f) -> godot/data/rando_palette_pis.json.

1. PER-FILE LAYER-PI CENSUS -- Rando_randomize_palettes.gml:145-241 walks each
   file's layers in g.dm_tile_layer_data, a table written out in
   init_tile_layer_data.gml (Layer01 up; the order differs from the layer order
   in the tile files).  BG0x/FG0x names carry the palette number in chars
   pos+4..+5: 2-4 are BGR2-4, everything else BGR1; names with LIQUID or
   BURNABLE mark theirs as PROTECTED.  The census keeps the distinct
   UNPROTECTED ones in table order, up to the BGR count (4).
2. NAMED COLOURS -- p_init.gml's `C_XXXN = <int>;` ladder (GM BGR ints ->
   "#RRGGBB"), the tunic/bright colour sources of randomize_palettes:262-283.
"""
import io
import json
import os
import re

BASE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LAYERS = os.path.join(BASE, "extracted", "code", "gml_Script_init_tile_layer_data.gml")
PINIT = os.path.join(BASE, "extracted", "code", "gml_Script_p_init.gml")
OUT = os.path.join(BASE, "godot", "data", "rando_palette_pis.json")

BGR_COUNT = 4
LAYER_RE = re.compile(r'^ds_map_set\(_dm, "(\w+)_Layer([0-9A-F]{2})_Name", "(.*)"\);$')
COLOR_RE = re.compile(r'^(C_[A-Z0-9_]+) = (\d+);$')


def bgr_hex(c: int) -> str:
    return "#%02X%02X%02X" % (c & 255, (c >> 8) & 255, (c >> 16) & 255)


def main() -> None:
    named = {}
    for raw in io.open(PINIT, encoding="utf-8").read().splitlines():
        m = COLOR_RE.match(raw.strip())
        if m:
            named.setdefault(m.group(1), bgr_hex(int(m.group(2))))
    # the tunic-list sources must all resolve (randomize_palettes:269-283)
    need = ["C_WHT2", "C_GRY4", "C_BLK1"]
    for fam in ["BLU", "VLT", "PUR", "MGN", "PNK", "RED", "ORG", "YLW",
                "YGR", "GRN", "GRB", "CYN"]:
        need += ["C_%s%d" % (fam, t) for t in (1, 2, 3, 4)]
    missing = [n for n in need if n not in named]
    assert not missing, f"named colours missing from p_init: {missing}"

    layers: dict[str, list] = {}
    for raw in io.open(LAYERS, encoding="utf-8").read().splitlines():
        m = LAYER_RE.match(raw.strip())
        if m:
            rows = layers.setdefault(m.group(1), [])
            assert int(m.group(2), 16) == len(rows) + 1, raw
            rows.append(m.group(3))

    def layer_pis(names):
        for n in names:
            pos = n.find("BG0")
            if pos < 0:
                pos = n.find("FG0")
            if pos < 0:
                continue
            v = int(n[pos + 4:pos + 6], 16)
            assert v != 5, n                 # PI_BGR5 = -1 in GM; no layer uses it
            yield n, (v - 1 if v in (2, 3, 4) else 0)

    tiles = {}
    for name, names in layers.items():
        protected: set[int] = set()
        for n, pi in layer_pis(names):
            if "LIQUID" in n or "BURNABLE" in n:
                protected.add(pi)
        used: list[int] = []
        for n, pi in layer_pis(names):
            if pi not in protected and pi not in used:
                used.append(pi)
                if len(used) >= BGR_COUNT:
                    break
        tiles[name] = {"used": used, "protected": sorted(protected)}

    assert len(tiles) > 500, f"suspiciously few tiles: {len(tiles)}"
    # spot pins read off the table: WestA_000 = BG0101 BG0202 BG0301 BG0502 BG0603
    assert tiles["WestA_000"]["used"] == [0, 1, 2], tiles["WestA_000"]
    burnables = [t for t in ("MazIs_217", "TownA_085", "WestA_100")
                 if t in tiles and tiles[t]["protected"]]
    assert burnables, "no protected PIs found in the known burnable rooms"

    json.dump({"named_colors": named, "tiles": tiles},
              open(OUT, "w", encoding="utf-8"), indent=1)
    print(f"tiles: {len(tiles)}, named colours: {len(named)}, "
          f"burnable-protected sample: {burnables}")


if __name__ == "__main__":
    main()

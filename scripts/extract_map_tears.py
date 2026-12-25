"""Extract the pause-map scroll-paper TEAR pattern (dg_map_edge).

GM hand-authors the ragged paper edges in PauseMenu_Create.gml (line ~621+):
a MapPaper_CLMS x MapPaper_ROWS (32x19) grid cleared to -1, then sparse
`ds_grid_set(dg_map_edge, <clm>, <row>, <val>)` cells tracked by a walking
`_clm` cursor (`_clm++`) with `_row = _rows - 1`. The draw
(PauseMenu_draw_map.gml:38-64): tile x = (val & 15) << 3 in ts_Menu01 row 0
(val 254 = the special full-tile), 8x8 parts, x-flip when !(val & 64) is
false... precisely: x_scale = sign_(val==254 || !(val&64)), y_scale =
sign_(val==254 || !(val&128)), and a flipped tile shifts +8 on that axis.

Output: godot/data/map_tears.json {"clms":32, "rows":19, "cells":[[c,r,v],...]}
"""
import json
import os
import re

SRC = os.path.join(os.path.dirname(__file__), "..", "extracted", "code",
                   "gml_Script_PauseMenu_Create.gml")
OUT = os.path.join(os.path.dirname(__file__), "..", "godot", "data",
                   "map_tears.json")

SET = re.compile(r'ds_grid_set\(dg_map_edge, (\w+), (\w+), (\d+)\)')


def main() -> None:
    clms, rows = 32, 19            # MapPaper_CLMS / Window_ROWS_DEF-2-2
    cells: list[list[int]] = []
    clm = 0
    row_last = rows - 1
    in_section = False
    with open(SRC, encoding="utf-8", errors="replace") as f:
        for line in f:
            if "dg_map_edge = ds_grid_create" in line:
                in_section = True
                continue
            if not in_section:
                continue
            if "_clm = 0" in line:
                clm = 0
            elif "_clm++" in line:
                clm += 1
            m = SET.search(line)
            if m:
                c = clm if m.group(1) == "_clm" else int(m.group(1))
                r = row_last if m.group(2) == "_row" else int(m.group(2))
                cells.append([c, r, int(m.group(3))])
            # the section ends when the file moves on (heuristic: surface vars)
            if in_section and "MenuMap_srf" in line and cells:
                break
    with open(OUT, "w") as f:
        json.dump({"clms": clms, "rows": rows, "cells": cells}, f)
    print(f"wrote {OUT}: {len(cells)} tear cells")
    print("sample:", cells[:8])


if __name__ == "__main__":
    main()

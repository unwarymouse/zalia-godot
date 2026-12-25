#!/usr/bin/env python3
"""extract_minigame_courses.py -> godot/data/minigame_courses.json (task #206).

Bakes the MiniGameA target courses out of the unrolled GML
(gml_Script_MiniGameA_init.gml):

- ver 1 (Moby fly-bys, sword): the `switch (choose(_CASE))` courses —
  `default:` (order-ids outside the authored 2..13, incl. the empty-order
  "00" edge) + cases 2..13, ~30 rows each of
  [dir, y_slot, hspd, vspd, delay]. Case 14 is the DEV random generator +
  course dumper (init:2453-2672, `sdm(...)`) — never in an order list,
  excluded by design.
- ver 2 (Bagin lob-ups, beam): the fixed 32-row course (init:2673-2853);
  col 2 = the launch COLUMN index (x = stand ± (col+5)<<3 - 8), col 4 =
  _VSPD_A 192 (-64 launch under gravity 1).

Symbols resolve per init_vars_MiniGame.gml (HSPD_0..8 = 0..64 by 8s,
HSPD_A/B = 255/254, VSPD_A..H = 255..248, DELAY_0..7). Y_08/Y_09 stay
symbolic ("Y08"/"Y09" = GROUND_Y-16/-32, runtime-resolved). The one
runtime `choose(DELAY_5, DELAY_6, DELAY_7)` (init:69) becomes a list.

Deterministic; assertion battery at the bottom. Rerun any time.
"""

import json
import os
import re

BASE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = os.path.join(BASE, "extracted", "code", "gml_Script_MiniGameA_init.gml")
OUT = os.path.join(BASE, "godot", "data", "minigame_courses.json")

SYM = {
    "_DIR_RGT": 1, "_DIR_LFT": -1,
    "Y_08": "Y08", "Y_09": "Y09",
    "HSPD_0": 0, "HSPD_1": 8, "HSPD_2": 16, "HSPD_3": 24, "HSPD_4": 32,
    "HSPD_5": 40, "HSPD_6": 48, "HSPD_7": 56, "HSPD_8": 64,
    "HSPD_A": 255, "HSPD_B": 254,
    "VSPD_0": 0, "VSPD_A": 255, "VSPD_B": 254, "VSPD_C": 253, "VSPD_D": 252,
    "VSPD_E": 251, "VSPD_F": 250, "VSPD_G": 249, "VSPD_H": 248,
    "DELAY_0": 0, "DELAY_1": 5, "DELAY_2": 10, "DELAY_3": 16, "DELAY_4": 32,
    "DELAY_5": 64, "DELAY_6": 128, "DELAY_7": 192,
    # ver-2 locals (init:2680-2691)
    "_X_00": 0, "_X_01": 1, "_X_02": 2, "_X_03": 3, "_X_04": 4, "_X_05": 5,
    "_X_06": 6, "_X_07": 7, "_X_08": 8, "_X_09": 9, "_X_0A": 10,
    "_VSPD_A": 192,
}

SET_RE = re.compile(r"ds_grid_set\(dg_SEQ,\s*[^,]+,\s*(\d),\s*(.+?)\);")
CASE_RE = re.compile(r"^\s*case (\d+):")


def val(expr):
    expr = expr.strip()
    ch = re.match(r"choose\((.+)\)$", expr)
    if ch:
        return [val(a) for a in ch.group(1).split(",")]
    if expr in SYM:
        return SYM[expr]
    # small arithmetic forms, e.g. `HSPD_4 + 4` (course tuning offsets)
    m = re.match(r"^(\w+)\s*([+-])\s*(\d+)$", expr)
    if m:
        base = SYM[m.group(1)] if m.group(1) in SYM else int(m.group(1))
        assert not isinstance(base, str), expr    # no offsets on Y slots
        return base + int(m.group(3)) * (1 if m.group(2) == "+" else -1)
    return int(expr)


def parse_region(lines):
    """Sequential ds_grid_set(col 1..5) groups -> rows [c1..c5]."""
    rows, cur = [], {}
    for ln in lines:
        m = SET_RE.search(ln)
        if not m:
            continue
        col = int(m.group(1))
        if col == 0:
            continue                       # runtime instance-id column
        if col == 1 and cur:
            rows.append([cur.get(c) for c in (1, 2, 3, 4, 5)])
            cur = {}
        cur[col] = val(m.group(2))
    if cur:
        rows.append([cur.get(c) for c in (1, 2, 3, 4, 5)])
    return rows


def main():
    txt = open(SRC, encoding="utf-8", errors="ignore").read().splitlines()
    # region bounds (verified against the case map; 1-based line numbers)
    #   inner course switch: 60 .. 2452 (case 14 dev block starts at 2453)
    #   ver-2 course: 2673 .. 2853
    inner = txt[59:2452]
    # split the inner switch into default + case N regions
    marks = [(0, "1")]                     # `default:` = the fallback course
    for i, ln in enumerate(inner):
        m = CASE_RE.match(ln)
        if m:
            marks.append((i, m.group(1)))
    courses = {}
    for k, (start, cid) in enumerate(marks):
        end = marks[k + 1][0] if k + 1 < len(marks) else len(inner)
        rows = parse_region(inner[start:end])
        if rows:
            courses[cid] = rows
    ver2 = parse_region(txt[2672:2853])

    # ---- assertions -------------------------------------------------------
    assert sorted(int(k) for k in courses) == [1] + list(range(2, 14)), \
        sorted(courses)
    for cid, rows in courses.items():
        assert len(rows) == 30, (cid, len(rows))
        for r in rows:
            assert r[0] in (1, -1) and r[1] in ("Y08", "Y09") and r[3] == 0, (cid, r)
    assert len(ver2) == 32, len(ver2)
    assert all(r[1] == 2 and r[2] == 0 and r[3] == 192 for r in ver2)
    # every order-list id resolves to an authored course
    for order in ([2, 6, 9, 9, 10, 11, 11, 4, 5, 8],       # quest 1
                  [4, 4, 5, 5, 8, 8, 8, 3, 7, 13]):        # quest 2
        for cid in order:
            assert str(cid) in courses, cid
    # the init:69 choose survives as a list on the default course row 0
    assert courses["1"][0][4] == [64, 128, 192], courses["1"][0]

    out = {"ver1": courses, "ver2": ver2}
    with open(OUT, "w", encoding="utf-8") as f:
        json.dump(out, f, separators=(",", ":"))
    print("courses:", len(courses), "x30 rows + ver2", len(ver2), "->", OUT)


if __name__ == "__main__":
    main()

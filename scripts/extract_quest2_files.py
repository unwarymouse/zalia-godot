"""Extract the QUEST 2 alternate tile-file map -> godot/data/quest2_files.json.

GM source of truth: `set_rm_data_1a(<room>, <file>, 2)` calls in the
rm_data_init_* area scripts write `dm_rm[<room> + "_FileName_Quest02"]`
(gml_Script_set_rm_data_1a.gml:1-12); g_Room_Start.gml:257-265 then loads that
FILE instead of the quest-1 one when `f.quest_num > 1`. Exactly 7 rows ship
(incl. the mod_P5HorseHead-gated PalcE_029 row — the mod ships 1,
init_mod_control_props.gml:187 last-write-wins).

The port keys scenes by the QUEST-1 file name, so this extractor emits
q1-file -> q2-file pairs: for each 3-arg call, the nearest PRECEDING tile-file
reference in the same script (`set_rm_data_1a(room, file)` 2-arg, or the
`"_Tile" + <file>` argument of `set_rm_data`) is that room's quest-1 file.
File-name expressions (`area_XX + "NNN"`) resolve via the script's own
string-var assignments, then normalize GM-style
(string_letters + "_" + string_digits, set_rm_data_1a.gml:4).

Deterministic; asserts exactly 7 rows and that every target JSON exists.
"""
import io
import json
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CODE = os.path.join(ROOT, "extracted", "code")
OUT = os.path.join(ROOT, "godot", "data", "quest2_files.json")
TILE_DIR = os.path.join(ROOT, "godot", "data", "rm_tile_data")

RX_Q2 = re.compile(r"set_rm_data_1a\(\s*([A-Za-z_]\w*)\s*,\s*(.+?),\s*2\s*\)")
RX_Q1_1A = re.compile(r"set_rm_data_1a\(\s*([A-Za-z_]\w*)\s*,\s*(.+?)\s*\)\s*;")
RX_TILE = re.compile(r'"_Tile"\s*\+\s*([^,\)]+)')
RX_ASSIGN = re.compile(r'^([A-Za-z_]\w*)\s*=\s*(.+?);\s*$')


def norm(name: str) -> str:
    """GM set_rm_data_1a.gml:4: string_letters(f) + "_" + string_digits(f)."""
    letters = "".join(c for c in name if c.isalpha())
    digits = "".join(c for c in name if c.isdigit())
    return letters + "_" + digits


def resolve(expr: str, consts: dict) -> str:
    """Evaluate a GML concat of string literals and known string vars."""
    out = []
    for part in expr.split("+"):
        part = part.strip()
        if part.startswith('"') and part.endswith('"'):
            out.append(part[1:-1])
        elif part in consts:
            out.append(consts[part])
        else:
            raise ValueError("unresolvable token %r in %r" % (part, expr))
    return "".join(out)


def string_consts(lines) -> dict:
    """All simple `<ident> = <string-expr>;` assignments in the script."""
    consts = {}
    for ln in lines:
        m = RX_ASSIGN.match(ln.strip())
        if not m:
            continue
        try:
            consts[m.group(1)] = resolve(m.group(2), consts)
        except ValueError:
            pass
    return consts


def main() -> int:
    # the area_XX file-prefix vars ("_PalcB_"...) are assigned once in
    # RoomData_Create.gml:300+ and shared by every rm_data_init script
    base = string_consts(io.open(os.path.join(CODE, "gml_Script_RoomData_Create.gml"),
                                 encoding="utf-8", errors="replace").read().splitlines())
    pairs = {}
    detail = []
    for fn in sorted(os.listdir(CODE)):
        if not fn.startswith("gml_Script_rm_data_init_"):
            continue
        path = os.path.join(CODE, fn)
        lines = io.open(path, encoding="utf-8", errors="replace").read().splitlines()
        consts = dict(base)
        consts.update(string_consts(lines))
        for i, ln in enumerate(lines):
            m = RX_Q2.search(ln)
            if not m:
                continue
            q2 = norm(resolve(m.group(2), consts))
            # back-scan for the room's quest-1 tile file
            q1 = None
            for j in range(i - 1, -1, -1):
                prev = lines[j]
                if "set_rm_data_1a(" in prev and RX_Q2.search(prev) is None:
                    m1 = RX_Q1_1A.search(prev)
                    if m1:
                        q1 = norm(resolve(m1.group(2), consts))
                        break
                if "set_rm_data(" in prev:
                    mt = RX_TILE.search(prev)
                    if mt:
                        q1 = norm(resolve(mt.group(1), consts))
                        break
            if q1 is None:
                raise SystemExit("no quest-1 file found above %s:%d" % (fn, i + 1))
            pairs[q1] = q2
            detail.append((fn.replace("gml_Script_rm_data_init_", "").replace(".gml", ""),
                           i + 1, q1, q2))

    for area, lineno, q1, q2 in detail:
        print("%-10s :%-5d %s -> %s" % (area, lineno, q1, q2))
    if len(pairs) != 7:
        raise SystemExit("expected exactly 7 quest-2 rows, got %d" % len(pairs))
    for q1, q2 in pairs.items():
        for f in (q1, q2):
            p = os.path.join(TILE_DIR, f[:5], f + ".json")
            if not os.path.isfile(p):
                raise SystemExit("tile JSON missing: %s" % p)

    with io.open(OUT, "w", encoding="utf-8", newline="\n") as f:
        json.dump({k: pairs[k] for k in sorted(pairs)}, f, indent=1)
        f.write("\n")
    print("wrote %s (%d rows)" % (OUT, len(pairs)))
    return 0


if __name__ == "__main__":
    sys.exit(main())

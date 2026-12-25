"""Bake Rando_init_location_data.gml into godot/data/rando_locations.json.

R2 of RANDOMIZER_PLAN.md (task #200). The GML authors the randomizer's
location database as 174 sequential `Rando_add_location(rm, slot, cat,
obscure, desc, item_type, type_num[, safe])` calls, each followed by an
`_ALLKEY_Rating` row and `_Hint%02X` rows. Some locations are quest-gated
(`QUEST_NUM == 2`, `INCLUDE_BOTTLE_LOCATION && QUEST_NUM == 2`) and some
HINTS are gated on other randomizers being OFF (`!TownLocations/
!DungeonLocations/!DungeonBoss_WILL_RANDOMIZE`).

Location NUMBERS are assigned sequentially at generation time
(Rando_add_location.gml:14) AFTER the quest filter, so this bake keeps the
AUTHORED ORDER plus condition tags and the port generator numbers rows
itself. The tail of the GML (:1509-1584 — overlay count rows + the
spawn-datakey resolution pass against g.dm_spawn) is generation-time CODE,
not data — it is ported in R3, not baked here.

Verbatim-arg policy: string args are taken as authored (incl. `<` line
breaks); LocCatID_* vars resolve to the literals from Rando_generate.gml:
261-275; _ALLKEY_RATINGn = n (:1-5); simple local string vars (_datakey)
are tracked for the `_datakey + "_Rauru"` description idiom (:1496-1507).
"""
import io
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "extracted" / "code" / "gml_Script_Rando_init_location_data.gml"
OUT = ROOT / "godot" / "data" / "rando_locations.json"

# Rando_generate.gml:261-275 (verbatim)
LOC_CAT = {
    "LocCatID_West01": "_West01", "LocCatID_West02": "_West02",
    "LocCatID_Nabo01": "_Nabo01", "LocCatID_Daru01": "_Daru01",
    "LocCatID_Kasu01": "_Kasu01", "LocCatID_DMtn01": "_DMtn01",
    "LocCatID_Maze01": "_Maze01", "LocCatID_NIsl01": "_NIsl01",
    "LocCatID_VOD01": "_VOD01", "LocCatID_Sari01": "_Sari01",
    "LocCatID_RMtn01": "_RMtn01", "LocCatID_SCon01": "_SCon01",
    "LocCatID_DragMr": "_Drag01", "LocCatID_Dngn01": "_Dngn01",
    "LocCatID_Town01": "_Town01",
}
RATING = {f"_ALLKEY_RATING{n}": n for n in range(1, 6)}

# condition-line -> tag (Rando_init_location_data census: 6+1 location
# gates, 8/90/65 hint gates, 1 DEBUG block)
COND_TAGS = {
    "if (QUEST_NUM == 2)": "quest2",
    "if (INCLUDE_BOTTLE_LOCATION && QUEST_NUM == 2)": "bottle_quest2",
    "if (!TownLocations_WILL_RANDOMIZE)": "no_town_rando",
    "if (!DungeonLocations_WILL_RANDOMIZE)": "no_dungeon_loc_rando",
    "if (!DungeonBoss_WILL_RANDOMIZE)": "no_dungeon_boss_rando",
    "if (DEBUG)": "debug",
}

ADD_RE = re.compile(r"^(?:var )?_loc_num = Rando_add_location\((.*)\);$")
RATING_RE = re.compile(
    r'^ds_map_set\(dm_LOCATIONS, hex_str\(_loc_num\) \+ "_ALLKEY" \+ "_Rating", (\w+)\);$')
HINT_RE = re.compile(
    r'^ds_map_set\(dm_LOCATIONS, hex_str\(_loc_num\) \+ "_Hint" \+ hex_str\(\+\+_a\), (.*)\);$')
VAR_RE = re.compile(r"^(?:var )?(\w+) = (.*);$")
TAIL_MARKER = "Location_COUNT = val(ds_map_find_value(dm_LOCATIONS"


def split_args(s: str) -> list[str]:
    """Split GML args at top-level commas (strings may contain commas)."""
    out, cur, depth, in_str = [], "", 0, False
    for ch in s:
        if in_str:
            cur += ch
            if ch == '"':
                in_str = False
            continue
        if ch == '"':
            in_str = True
            cur += ch
        elif ch == "(":
            depth += 1
            cur += ch
        elif ch == ")":
            depth -= 1
            cur += ch
        elif ch == "," and depth == 0:
            out.append(cur.strip())
            cur = ""
        else:
            cur += ch
    if cur.strip():
        out.append(cur.strip())
    return out


def eval_expr(expr: str, strvars: dict) -> object:
    """Resolve a GML arg: int literal, string literal, known var, or a
    `+`-concatenation of string pieces. Anything else is a hard error."""
    expr = expr.strip()
    if re.fullmatch(r"-?\d+", expr):
        return int(expr)
    if expr in RATING:
        return RATING[expr]
    if expr in LOC_CAT:
        return LOC_CAT[expr]
    # concatenation of string literals / string vars
    parts = split_plus(expr)
    if len(parts) > 1 or (expr.startswith('"') and expr.endswith('"')):
        s = ""
        for p in parts:
            p = p.strip()
            if p.startswith('"') and p.endswith('"'):
                s += p[1:-1]
            elif p in strvars:
                s += strvars[p]
            else:
                raise SystemExit(f"unresolvable string piece: {p!r} in {expr!r}")
        return s
    if expr in strvars:
        return strvars[expr]
    raise SystemExit(f"unresolvable arg: {expr!r}")


def split_plus(s: str) -> list[str]:
    out, cur, in_str = [], "", False
    for ch in s:
        if in_str:
            cur += ch
            if ch == '"':
                in_str = False
            continue
        if ch == '"':
            in_str = True
            cur += ch
        elif ch == "+":
            out.append(cur)
            cur = ""
        else:
            cur += ch
    out.append(cur)
    return [p for p in (x.strip() for x in out) if p]


def main() -> None:
    lines = io.open(SRC, encoding="utf-8").read().splitlines()
    locations: list[dict] = []
    cond_stack: list[str] = []   # tags of open condition blocks
    pending: list[str] = []      # tag awaiting its "{"
    strvars: dict[str, str] = {}
    stats = {"ratings": 0, "hints": 0}

    in_switch = False                # inside `switch (QUEST_NUM)` (_PalcG_29 :1445-1453)
    for raw in lines:
        line = raw.strip()
        if TAIL_MARKER in line:
            break                      # generation-time tail: R3 code, not data
        if line == "switch (QUEST_NUM)":
            in_switch = True
            pending.append("switch")
            continue
        m = re.match(r"case (\d+):$", line)
        if m and in_switch:
            cond_stack[-1] = "quest" + m.group(1)
            continue
        if line.startswith("switch"):
            raise SystemExit(f"unknown switch: {line!r}")
        if line in COND_TAGS:
            pending.append(COND_TAGS[line])
            continue
        if line.startswith("if (") and line not in COND_TAGS:
            raise SystemExit(f"unknown condition: {line!r}")
        if line == "{":
            if pending:
                cond_stack.append(pending.pop())
            else:
                cond_stack.append("")  # anonymous block (none expected)
            continue
        if line == "}":
            if not cond_stack:
                raise SystemExit("unbalanced }")
            if in_switch and cond_stack[-1] in ("quest1", "quest2"):
                in_switch = False
            cond_stack.pop()
            continue
        if "debug" in cond_stack:
            continue
        conds = [c for c in cond_stack if c]

        m = ADD_RE.match(line)
        if m:
            args = split_args(m.group(1))
            if len(args) not in (7, 8):
                raise SystemExit(f"unexpected arg count {len(args)}: {line!r}")
            vals = [eval_expr(a, strvars) for a in args]
            row = {
                "rm": vals[0], "slot": vals[1], "cat": vals[2],
                "obscure": vals[3], "desc": vals[4], "type": vals[5],
                "type_num": vals[6], "safe": vals[7] if len(vals) > 7 else 0,
                "cond": conds[0] if conds else None,
                "allkey_rating": 0, "hints": [],
            }
            # rm authored via the FallingKey marker var (:1388-1389) — the
            # generator special-cases this location (Rando_add_location:46-49)
            if args[0].strip() == "FallingKey_RM_NAME":
                row["falling_key"] = 1
            locations.append(row)
            if len(conds) > 1:
                raise SystemExit(f"nested location conds unsupported: {conds}")
            continue

        m = RATING_RE.match(line)
        if m:
            locations[-1]["allkey_rating"] = RATING[m.group(1)]
            stats["ratings"] += 1
            continue

        m = HINT_RE.match(line)
        if m:
            text = eval_expr(m.group(1), strvars)
            loc = locations[-1]
            # a hint's own gate = conditions beyond the location's gate
            extra = [c for c in conds if c != loc["cond"]]
            if len(extra) > 1:
                raise SystemExit(f"stacked hint conds unsupported: {extra}")
            loc["hints"].append([text, extra[0] if extra else None])
            # after the `switch (QUEST_NUM)` one block serves the location of either quest
            if loc["cond"] == "quest2" and len(locations) > 1 \
                    and locations[-2]["cond"] == "quest1":
                locations[-2]["hints"].append([text, extra[0] if extra else None])
            stats["hints"] += 1
            continue

        m = VAR_RE.match(line)
        if m and m.group(1) not in ("_loc_num", "_a"):
            try:
                v = eval_expr(m.group(2), strvars)
            except SystemExit:
                continue               # non-string locals are irrelevant
            if isinstance(v, str):
                strvars[m.group(1)] = v
            continue

    # --- assertion battery (counts measured in the R0 census) ---------------
    assert len(locations) == 174, f"want 174 locations, got {len(locations)}"
    assert stats["hints"] == 519, f"want 519 hints, got {stats['hints']}"
    assert stats["ratings"] == 128, f"want 128 ratings, got {stats['ratings']}"
    gated = [l for l in locations if l["cond"]]
    assert len(gated) == 9, f"want 9 gated locations, got {len(gated)}"
    assert sum(1 for l in gated if l["cond"] == "quest2") == 7
    assert sum(1 for l in gated if l["cond"] == "quest1") == 1
    assert sum(1 for l in gated if l["cond"] == "bottle_quest2") == 1
    # spot pins straight from the GML head/tail
    l0 = locations[0]
    assert (l0["rm"], l0["type"], l0["obscure"], l0["allkey_rating"]) == \
        ("_EastA_4A", "_PBAG", 3, 1), l0
    assert l0["hints"][0] == ["THE<&<IS IN A<SWAMP CAVE.", None], l0["hints"]
    last = locations[-1]
    assert (last["rm"], last["desc"], last["cond"]) == \
        ("_TownB_60", "_Spell_Location_Bulblin", "quest2"), last
    spell_locs = [l for l in locations if l["type"] == "_Spell"]
    assert len(spell_locs) == 9, len(spell_locs)   # 8 towns + Bulblin (q2)
    hint_conds = {h[1] for l in locations for h in l["hints"]}
    assert hint_conds <= {None, "no_town_rando", "no_dungeon_loc_rando",
                          "no_dungeon_boss_rando"}, hint_conds

    by_type: dict[str, int] = {}
    for l in locations:
        by_type[l["type"]] = by_type.get(l["type"], 0) + 1
    out = {
        "_meta": {
            "source": "extracted/code/gml_Script_Rando_init_location_data.gml",
            "extractor": "scripts/extract_rando_locations.py",
            "locations": len(locations), "hints": stats["hints"],
            "allkey_ratings": stats["ratings"], "by_type": by_type,
            "note": "authored order preserved; location numbers are assigned "
                    "at generation time after quest filtering "
                    "(Rando_add_location.gml:14). Tail resolution pass "
                    "(init_location_data:1509-1584) is R3 generator code.",
        },
        "locations": locations,
    }
    OUT.write_text(json.dumps(out, indent=1, ensure_ascii=False) + "\n",
                   encoding="utf-8", newline="\n")
    print(f"OK {OUT.name}: {len(locations)} locations, {stats['hints']} hints, "
          f"{stats['ratings']} ratings; by_type={by_type}")


if __name__ == "__main__":
    sys.exit(main())

#!/usr/bin/env python3
"""Bake the randomizer HINT data (R6b) -> godot/data/rando_hints.json.

Three GM sources:

1. THE SEED SET -- init_data_dialogue.gml's 39 `ds_map_set(g.dm_RandoHints,
   _dk, 1)` lines mark which dialogue datakeys are hint-capable (the only
   file that writes them; verified by repo-wide grep, session 38b).
2. THE VANILLA-HINT MARKS -- the same file's `_dk + "A" + "_Hint"` rows that run
   (a `switch (13)` runs its case 13 only, init_data_dialogue.gml:667-716):
   dialogues that were hints in vanilla.  Under item rando WITHOUT a
   generated hint for that NPC they fall back to the "SORRY" lines
   (update_Dialogue.gml:148-158).
3. THE HINT-NPC CENSUS -- GM builds g.dm_RandoHints' numbered rows at DATA
   LOAD (data_spawn.gml:360-400): every spawn whose `_Dialogue<dk>` extras
   dk is in the seed set gets a number, its room, a per-room scene ordinal
   (authored row order) and an area (the room's town, else "_Other").
   The port replays that walk over spawns.json -- BOTH branches (tiles
   owner rooms then rooms-branch non-owner lists; the session-35b lesson) --
   and numbers the hints in GM's order: init_data_spawn's areas one after the
   other, each by room number.  The randomizer shuffles these numbers, so a
   seed only gives GM's hints if they agree.  The per-room scene ordinals are
   what Rando_is_qual_hint_location keys on -- asserted below against every
   case id of that switch.

The `"_Rando_Hint"` extras tag writes `<dk>_Rando_Hint_Qualified`
(data_spawn.gml:409) -- ZERO consumers in GM 1.7.12; not baked.
"""
import io
import json
import os
import re

import gml_branches

BASE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DLG = os.path.join(BASE, "extracted", "code", "gml_Script_init_data_dialogue.gml")
QUAL = os.path.join(BASE, "extracted", "code",
                    "gml_Script_Rando_is_qual_hint_location.gml")
SPAWNS = os.path.join(BASE, "godot", "data", "spawns.json")
OUT = os.path.join(BASE, "godot", "data", "rando_hints.json")

VAR_RE = re.compile(r'^(?:var )?(_\w+) = (.+);$')
SEED_RE = re.compile(r'^ds_map_set\(g\.dm_RandoHints, (_\w+), 1\);$')
MARK_RE = re.compile(r'^ds_map_set\(_dm, (_\w+) \+ "A" \+ "_Hint", 1\);$')
SWITCH_RE = re.compile(r'^switch \((\d+)\)$')
CASE_RE = re.compile(r'^case "(_\w+?)(\d\d)":$')


# init_data_spawn.gml: the order the areas are read in
AREAS = ["WestA", "EastA", "DthMt", "MazIs", "PalcA", "PalcB", "PalcC", "PalcD",
         "PalcE", "PalcF", "PalcG", "PalcH", "TownA", "TownB"]


def resolve(expr: str, strvars: dict):
    expr = expr.strip()
    if expr.startswith('"') and expr.endswith('"'):
        return expr[1:-1]
    if expr in strvars:
        return strvars[expr]
    return None


def taken(lines: list) -> list:
    """`lines` without the cases a switch on a plain number never reaches."""
    out, i = [], 0
    while i < len(lines):
        m = SWITCH_RE.match(lines[i].strip())
        if not m:
            out.append(lines[i])
            i += 1
            continue
        end = gml_branches._block(lines, i + 1)
        on = False
        for s in (t.strip() for t in lines[i + 2:end]):
            if c := re.match(r"^case (\d+):$", s):
                on = on or c[1] == m[1]
            elif s == "default:":
                raise SystemExit("unhandled default at line %d" % (i + 1))
            elif s == "break;":
                if on:
                    break
            elif on:
                out.append(s)
        i = end + 1
    return out


def main() -> None:
    # --- 1+2: seed set + vanilla marks from init_data_dialogue.gml ---------
    seed_dks: list[str] = []
    marks: list[str] = []
    mark_lines = 0
    strvars: dict[str, str] = {}
    for raw in taken(io.open(DLG, encoding="utf-8").read().splitlines()):
        line = raw.strip()
        m = SEED_RE.match(line)
        if m:
            v = resolve(m.group(1), strvars)
            assert v is not None, f"unresolved seed var: {line!r}"
            if v not in seed_dks:      # GM re-marks are idempotent map sets
                seed_dks.append(v)
            continue
        m = MARK_RE.match(line)
        if m:
            mark_lines += 1
            v = resolve(m.group(1), strvars)
            assert v is not None, f"unresolved mark var: {line!r}"
            mv = v + "A"
            if mv not in marks:      # switch cases re-mark the same _dk;
                marks.append(mv)     # idempotent map sets in GM too
            continue
        m = VAR_RE.match(line)
        if m:
            v = resolve(m.group(2), strvars)
            if isinstance(v, str):
                strvars[m.group(1)] = v

    assert len(seed_dks) == 39, f"want 39 seed dks, got {len(seed_dks)}"
    assert mark_lines == 12, f"want 12 mark LINES, got {mark_lines}"
    assert len(marks) == 12, f"want 12 unique marks, got {len(marks)}"
    assert "01_02_" in seed_dks and "00_0B_" in seed_dks, seed_dks[:5]
    assert "01_02_A" in marks and "00_0D_A" in marks, marks[:5]

    # --- 3: the census walk over spawns.json (both branches) ---------------
    sp = json.load(open(SPAWNS, encoding="utf-8"))
    towns = sp["towns"]
    hints: list[dict] = []
    per_rm: dict[str, int] = {}

    def rm_gm(rm: str) -> str:
        # GM hex_str pads to EVEN length (gml_Script_hex_str.gml tail), so GM
        # room names are always 2-hex-digit ("_TownA_01"); the port canonical
        # form is unpadded ("_TownA_1").  data_spawn's census _Rm_Name is the
        # 9-char GM form and Rando_is_qual_hint_location switches on it.
        return rm[:7] + "%02X" % int(rm[7:], 16)

    def add_rows(rm: str, rows: list) -> None:
        for row in rows:
            dk = row.get("dialogue")
            if dk not in seed_dks:
                continue
            per_rm[rm] = per_rm.get(rm, 0) + 1
            hints.append({
                "num": len(hints) + 1,
                "dk": dk,
                "rm": rm,
                "rm_gm": rm_gm(rm),
                "scene_num": per_rm[rm],
                "area": towns.get(rm, "_Other"),
            })

    for tv in sp["tiles"].values():
        add_rows(tv["room"], tv.get("spawns", []))
    for rm, rv in sp["rooms"].items():
        add_rows(rm, rv.get("spawns", []))

    hints.sort(key=lambda h: (AREAS.index(h["rm"][1:6]), int(h["rm"][7:], 16),
                              h["scene_num"]))
    for i, h in enumerate(hints):
        h["num"] = i + 1

    # --- assertion battery: every qual-switch case id exists ----------------
    qual_ids = set()
    for raw in io.open(QUAL, encoding="utf-8").read().splitlines():
        m = CASE_RE.match(raw.strip())
        if m:
            qual_ids.add((m.group(1), int(m.group(2), 16)))
    assert len(qual_ids) == 38, f"want 38 qual cases, got {len(qual_ids)}"
    have = {(h["rm_gm"], h["scene_num"]) for h in hints}
    missing = sorted(q for q in qual_ids if q not in have)
    assert not missing, f"qual-switch ids missing from census: {missing}"
    # town spot pins straight from the switch's expectations
    by_id = {(h["rm_gm"], h["scene_num"]): h for h in hints}
    assert by_id[("_TownA_01", 1)]["area"] == "_Rauru"
    assert by_id[("_TownA_4A", 1)]["area"] == "_Darunia"
    assert by_id[("_WestA_24", 1)]["area"] == "_Other"

    out = {
        "_meta": {
            "sources": ["gml_Script_init_data_dialogue.gml (seed dks + "
                        "vanilla _Hint marks)",
                        "godot/data/spawns.json (census walk, both branches)"],
            "note": "census numbering = GM's (areas in load order, rooms by "
                    "number); per-room scene ordinals authored-exact (asserted vs the "
                    "Rando_is_qual_hint_location switch)",
        },
        "seed_dks": seed_dks,
        "vanilla_hint_marks": marks,
        "hint_count": len(hints),
        "hints": hints,
    }
    json.dump(out, open(OUT, "w", encoding="utf-8"), indent=1)
    from collections import Counter
    print(f"seed dks: {len(seed_dks)}, vanilla marks: {len(marks)}, "
          f"census: {len(hints)} hint NPCs in {len(per_rm)} rooms")
    print("areas:", dict(Counter(h["area"] for h in hints)))


if __name__ == "__main__":
    main()

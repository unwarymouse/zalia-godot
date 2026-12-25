#!/usr/bin/env python3
"""Extract the town-rando authored rows (R5 S5 census) from
rm_data_init_Town_A/B into godot/data/town_rando.json.

GM authors these rows at init (readers: Rando_randomize_town_locations +
NPC_init2:80 + g_Room_Start:821):
  <town>_Rando_Town_End_Exit_Left / _Right   (value = exit name)
  <town>_Backside_Exit[A-D]                  (value = exit name)
  <town>_FastTravel_ExitA / B                (value = exit name)
  <rm>_Rando_LandLocked = 1
plus the OWRC_TOWN_*1 globals (Overworld_init_data:25-34 <- the OW data
file's _OWRC_<town>01 rows).

Technique (the S4 boss-row scan): walk the GML line by line simulating the
authoring context (area / _town_name1 / rm_num / the _a exit-slot counter),
compute each data_exit's returned exit name (data_exit:14-22 / :129), and
capture the ds_map_set family rows.  Exit names are then resolved against
godot/data/spawns.json so the output uses the PORT dialect (rooms are
non-padded hex except where the port kept GM padding, e.g. _TownB_00).

Cross-checks (hard failures): every captured exit must exist in spawns.json;
the 8 FastTravel-A exits must match spawns' fast_travel-stamped exits; the
OWRC_TOWN values derived from ow_world.json town cells (excluding LandLocked
access rooms) must equal the OW data file's _OWRC_<town>01 rows.
"""
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
CODE = ROOT / "extracted" / "code"
DATA = ROOT / "godot" / "data"
OW_DATA_FILE = ROOT / "game" / "ow_tile_data" / "OverworldData01.txt"

# RoomData_Create:334-410 <- g_Create:1187-1191
EXIT_CONST = {}
for base, val in (("EXM", 0), ("EXR", 16), ("EXL", 32), ("EXD", 64), ("EXU", 128)):
    for i in range(8 if base == "EXM" else 5):
        EXIT_CONST[f"{base}{i}"] = val + i

FILES = [("_TownA_", "gml_Script_rm_data_init_Town_A.gml"),
         ("_TownB_", "gml_Script_rm_data_init_Town_B.gml")]


def hex_str(n):  # GM hex_str: uppercase, even length
    s = "%X" % n
    return ("0" + s) if len(s) & 1 else s


def main():
    spawns = json.loads((DATA / "spawns.json").read_text())
    rooms_db = spawns["rooms"]
    towns_db = spawns["towns"]

    def resolve_room(area, rm_num):
        for key in (area + "%X" % rm_num, area + hex_str(rm_num)):
            if key in rooms_db:
                return key
        raise SystemExit(f"room not in spawns.json: {area}{'%X' % rm_num}")

    def resolve_exit(area, rm_num, slot):
        rm = resolve_room(area, rm_num)
        for x in rooms_db[rm]["exits"]:
            if int(x["num"]) == slot:
                return x["name"]
        raise SystemExit(f"exit slot {slot} not in spawns.json room {rm}")

    towns = {}
    landlocked = []

    def town_rec(name):
        return towns.setdefault(name, {"end_left": None, "end_right": None,
                                       "backside": {}, "fasttravel": {}})

    for area_gm, fname in FILES:
        area = None
        town1 = None
        rm_num = None
        a_ctr = None          # the `_a` exit-slot counter (only EXM0 inits matter)
        last_exit = None      # port-dialect name of the last data_exit return
        exit2 = None          # `_exit2`: B-alias or the preserved earlier D
        datakey = None        # the pending _datakey (fasttravel A/B)

        for ln, line in enumerate((CODE / fname).read_text().splitlines(), 1):
            line = line.strip()

            m = re.match(r"area = (area_T[AB]);", line)
            if m:
                area = {"area_TA": "_TownA_", "area_TB": "_TownB_"}[m.group(1)]
                continue
            m = re.match(r'(?:var )?_town_name1 = "(\w+)";', line)
            if m:
                town1 = m.group(1)
                continue
            m = re.match(r"rm_num = (\d+);", line)
            if m:
                rm_num = int(m.group(1))
                continue
            m = re.match(r"_a = (EX[MRLDU]\d);", line)
            if m:
                a_ctr = EXIT_CONST[m.group(1)]
                continue
            if re.match(r"_a = 0;", line):
                a_ctr = None  # NIAO counter context, not an exit slot
                continue

            m = re.match(r"(?:var )?_exit = data_exit\((\w+)(\+\+)?,", line)
            if m is None and "data_exit(" in line:
                # uncaptured data_exit: still consume the _a counter
                m2 = re.match(r"data_exit\((\w+)(\+\+)?,", line)
                if m2 and m2.group(2):
                    if a_ctr is None:
                        raise SystemExit(f"{fname}:{ln}: _a++ without EXM0 init")
                    a_ctr += 1
                continue
            if m:
                arg, inc = m.group(1), m.group(2)
                if inc:
                    if a_ctr is None:
                        raise SystemExit(f"{fname}:{ln}: _a++ without EXM0 init")
                    slot = a_ctr
                    a_ctr += 1
                elif arg in EXIT_CONST:
                    slot = EXIT_CONST[arg]
                else:
                    raise SystemExit(f"{fname}:{ln}: unhandled data_exit arg {arg}")
                last_exit = resolve_exit(area, rm_num, slot)
                continue
            if re.match(r"(?:var )?_exit = ", line):
                last_exit = None  # plain string assignment (goto reuse)
                continue

            # `_exit2`: either an alias of the just-authored B exit, or the
            # val()-preserved earlier D row (Ruto :834 / Nabooru :907)
            if re.match(r"(?:var )?_exit2 = _exit;", line):
                exit2 = last_exit
                continue
            m = re.match(r'(?:var )?_exit2 = val\(ds_map_find_value\(g\.dm_rm, '
                         r'_town_name1 \+ "_Backside" \+ "_Exit" \+ "D"\)', line)
            if m:
                exit2 = town_rec(town1)["backside"].get("D")
                assert exit2, f"{fname}:{ln}: D preserve-read with no earlier D"
                continue
            if re.match(r"(?:var )?_exit2 = ", line):
                exit2 = None  # goto-string assignment (e.g. Saria rm 68)
                continue

            m = re.match(r'(?:var )?_datakey = _town_name1 \+ "_FastTravel" \+ "_Exit" \+ "([AB])";', line)
            if m:
                datakey = m.group(1)
                continue

            if not line.startswith("ds_map_set(g.dm_rm,"):
                continue
            if re.search(r'"_Rando" \+ "_Town" \+ "_End" \+ "_Exit" \+ "_(Left|Right)"', line):
                side = "end_left" if "_Left" in line else "end_right"
                assert last_exit, f"{fname}:{ln}: end-exit capture without data_exit"
                town_rec(town1)[side] = last_exit
            elif re.search(r'"_Backside" \+ "_Exit" \+ "([A-D])", (_exit2?)\)', line):
                mb = re.search(r'"_Backside" \+ "_Exit" \+ "([A-D])", (_exit2?)\)', line)
                letter, var = mb.group(1), mb.group(2)
                v = exit2 if var == "_exit2" else last_exit
                assert v, f"{fname}:{ln}: backside {letter} capture with no value"
                town_rec(town1)["backside"][letter] = v
            elif "ds_map_set(g.dm_rm, _datakey, _exit);" in line:
                assert last_exit and datakey, f"{fname}:{ln}: fasttravel capture ctx"
                town_rec(town1)["fasttravel"][datakey] = last_exit
                datakey = None
            elif re.search(r'rm \+ "_Rando" \+ "_LandLocked"', line):
                landlocked.append(resolve_room(area, rm_num))

    # ---- OWRC cross-check: ow_world.json town cells vs the OW data file ----
    ow = json.loads((DATA / "ow_world.json").read_text())
    town_owrc = {}
    for k, c in ow.get("cells", {}).items():
        first = next((a for a in c.get("access_rm", []) if a), "")
        if not str(first).startswith("_Town"):
            continue
        room = None
        for cand in (first[:-2], first[:-3]):  # strip 2-digit slot; _TownB_00 keeps pad
            if cand in rooms_db:
                room = cand
                break
        if room is None or room in landlocked:
            continue  # the LandLocked exclusion picks Saria01 over Saria02
        town = towns_db.get(room)
        if town is None:
            raise SystemExit(f"ow cell {k}: room {room} has no town in spawns.json")
        col, row = (int(p) for p in k.split(","))
        owrc = (row << 8) | col
        if town_owrc.setdefault(town, owrc) != owrc:
            raise SystemExit(f"town {town}: conflicting OW cells")

    src = OW_DATA_FILE.read_text(encoding="utf-8", errors="replace")
    file_rows = {"_" + t: int(float(v)) for t, v in
                 re.findall(r'_OWRC_([A-Za-z_0-9]+?)01\\":\s*([0-9.]+)', src)
                 if ("_" + t) in town_owrc}
    for t, v in file_rows.items():
        if town_owrc.get(t) != v:
            raise SystemExit(f"OWRC mismatch {t}: ow_world {town_owrc.get(t)} vs file {v}")
    print(f"OWRC cross-check OK: {len(file_rows)} towns match the OW data file")

    # ---- fast-travel cross-check vs spawns' stamped exits ----
    stamped = {}
    for rn, r in rooms_db.items():
        for x in r.get("exits", []):
            if "fast_travel" in x:
                stamped[x["fast_travel"]] = x["name"]
    for t, rec in towns.items():
        ft_a = rec["fasttravel"].get("A")
        if ft_a and t in stamped and stamped[t] != ft_a:
            raise SystemExit(f"fasttravel A mismatch {t}: {ft_a} vs stamped {stamped[t]}")
    print(f"fast-travel cross-check OK: {len(stamped)} stamped exits agree")

    for t, rec in towns.items():
        rec["owrc"] = town_owrc.get(t, -1)

    out = {"towns": towns, "landlocked": sorted(landlocked)}
    (DATA / "town_rando.json").write_text(json.dumps(out, indent=1, sort_keys=True))
    for t in sorted(towns):
        r = towns[t]
        print(f"{t}: L={r['end_left']} R={r['end_right']} "
              f"bs={sorted(r['backside'].items())} ft={sorted(r['fasttravel'].items())} "
              f"owrc={r['owrc']}")
    print(f"landlocked ({len(landlocked)}): {sorted(landlocked)}")
    print("EXTRACT_TOWN_RANDO_OK")


if __name__ == "__main__":
    main()

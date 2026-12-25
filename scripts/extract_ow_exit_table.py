"""Bake GM's room <-> overworld cell tables, one row per exit.

GM keeps two keys in g.dm_rm (all from Overworld_init_data_2.gml, the shipped
OVERWORLD_INIT_METHOD 3):
  <exitName>_OWRC / _ow_dir   where Link lands, and the way he faces, when he
                              leaves a room by that exit
                              (update_change_room_1a.gml:72-90; dir 15 = keep)
  <rm_name>_OWRC              the cell the room belongs to (pause map,
                              PauseMenu_udp.gml:139; g_Room_Start.gml:418-428).
                              Town and palace rooms without a row of their own
                              get their town's / palace's (set_rm_data.gml:26-172)
  <rm_name>_show_ow_pos       0 = entering the room leaves pcrc_map alone
                              (g_Room_Start.gml:424; set_rm_data.gml:211 = 1)
  <rm_name>_ow_axis           & 3 = g.rm_ow_dir, how the map figure is turned
                              (g_Room_Start.gml:740; PauseMenu_udp.gml:506-509)
"place" says which rooms have their cell from a town or palace of the map, and
from which one: a changed map (scripts/ow_map_tables.gd) moves them with it.
An exit to the overworld with no row gets data_exit.gml:98-104's default,
g.OWRC_NO_EXIT_DATA = North Palace + 16 (Overworld_init_data.gml:50).

GM writes room numbers with two hex digits (_EastA_01, exit _EastA_0120); the
port's spawns.json drops the zero (_EastA_1, _EastA_120), so rows are written
under the port's names.
Output: godot/data/ow_exit_table.json
"""
import glob
import json
import os
import re

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
GML = os.path.join(ROOT, "extracted", "code", "gml_Script_Overworld_init_data_2.gml")
OWDATA = os.path.join(ROOT, "game", "ow_tile_data", "OverworldData01.txt")
SPAWNS = os.path.join(ROOT, "godot", "data", "spawns.json")
OUT = os.path.join(ROOT, "godot", "data", "ow_exit_table.json")


def norm(name: str, exit_len: int) -> str:
    """Area + two-digit room number + exit number."""
    area, num = re.fullmatch(r"(_\w{5}_)([0-9A-F]+)", name).groups()
    room, ex = (num[:-exit_len], num[-exit_len:]) if exit_len else (num, "")
    return area + format(int(room, 16), "02X") + ex


def cell(owrc: int) -> list:
    return [owrc & 255, owrc >> 8]


def parse() -> tuple:
    rooms, exits, dirs = {}, {}, {}
    scene, owrc = "", 0
    val = lambda t: owrc if t.strip() == "_owrc" else int(t)
    pre = r"ds_map_set\(g\.dm_rm, "
    for line in open(GML, encoding="utf-8"):
        s = line.strip()
        if m := re.match(r'(?:var )?_scene_id = "([^"]+)"', s):
            scene = m[1]
        elif m := re.match(r"(?:var )?_owrc = (\d+);", s):
            owrc = int(m[1])
        elif m := re.match(pre + r'_scene_id \+ "_OWRC", (.+)\);', s):
            rooms[scene] = val(m[1])
        elif m := re.match(pre + r'"(\w+?)_OWRC", (.+)\);', s):
            rooms[m[1]] = val(m[2])
        elif m := re.match(pre + r'_scene_id \+ "(..)" \+ "_OWRC", (.+)\);', s):
            exits[scene + m[1]] = val(m[2])
        elif m := re.match(pre + r'_scene_id \+ "(..)" \+ "_ow_dir", (.+)\);', s):
            dirs[scene + m[1]] = val(m[2])
        elif "_OWRC" in s and "dm_rm" in s:
            raise SystemExit("unparsed row: " + s)
    return rooms, exits, dirs


DUNGEON = {"_PalcA_": "_Parapa_Palace01", "_PalcB_": "_Midoro_Palace01",
           "_PalcC_": "_Island_Palace01", "_PalcD_": "_Maze_Island_Palace01",
           "_PalcE_": "_Palace_On_The_Sea01", "_PalcF_": "_Three_Eye_Rock_Palace01",
           "_PalcG_": "_Great_Palace01", "_PalcH_": "_Dragmire_Tower01"}
TOWN2 = {"g.OWRC_TOWN_SARI2": "_Saria02"}


def add_set_rm_data(rooms: dict, dm: dict, default: int) -> tuple:
    """set_rm_data.gml: the town / palace fallback, then an explicit "_OWRC" arg.
    Returns (rooms read, rooms with _show_ow_pos 0, room -> _ow_axis, room -> its place)."""
    n, hidden, axis, place = 0, set(), {}, {}
    areas = {r[:7] for r in json.load(open(SPAWNS, encoding="utf-8"))["rooms"]}
    for path in sorted(glob.glob(os.path.join(ROOT, "extracted", "code", "gml_Script_rm_data_init_*.gml"))):
        stem = os.path.basename(path)[len("gml_Script_rm_data_init_"):-4]
        parts = stem.split("_")
        area = "_%s_" % (parts[0] if len(parts[0]) == 5 else parts[0] + parts[1])   # _DthMt_, _MazIs_
        if area not in areas:
            raise SystemExit("no room of spawns.json is in area " + area)
        num, town, var = None, "", {"ow_axis": 0, "_ow_axis": 0}
        for line in open(path, encoding="utf-8"):
            s = line.strip()
            if m := re.match(r"(?:var )?rm_num = (\d+);", s):
                num = int(m[1])
            elif re.match(r"rm_num(\+\+|\s*\+=)", s):
                raise SystemExit("unhandled rm_num step in " + stem)
            elif m := re.match(r'(?:var )?_town_name1 = "(\w+)";', s):
                town = m[1]
            elif m := re.match(r'(?:var )?(_?ow_axis) = (?:"_ow_axis)?(\d+)"?;', s):
                var[m[1]] = int(m[2])
            elif s.startswith("set_rm_data(area + hex_str(rm_num)"):
                n += 1
                room = area + format(num, "02X")
                key = DUNGEON.get(area)
                if key is None:
                    if m := re.search(r'"_Town"\s*\+\s*_town_name1', s):
                        key = town + "01"
                    elif m := re.search(r'"_Town(_\w+)"', s):
                        key = m[1] + "01"
                if key is not None and room not in rooms:
                    rooms[room] = int(dm.get("_OWRC" + key, default))
                    place[room] = key
                if m := re.search(r'"_OWRC" \+ hex_str\(([\w.]+)\)', s):
                    rooms[room] = int(dm["_OWRC" + TOWN2[m[1]]])
                    place[room] = TOWN2[m[1]]
                if '"_show_ow_pos00"' in s:
                    hidden.add(room)
                if m := re.search(r'"_ow_axis(\d\d)"', s):
                    axis[room] = int(m[1], 16) & 3
                elif m := re.search(r'"_ow_axis" \+ hex_str\((\w+)( \^ 1)?\)', s):
                    v = int(m[1]) if m[1].isdigit() else var[m[1]]
                    axis[room] = (v ^ (1 if m[2] else 0)) & 3
                elif re.search(r", _ow_axis[,)]", s):
                    axis[room] = var["_ow_axis"] & 3
                elif "_ow_axis" in s:
                    raise SystemExit("unparsed axis: " + s)
    return n, hidden, axis, place


def main() -> None:
    rooms, exits, dirs = parse()
    raw = json.JSONDecoder().raw_decode(open(OWDATA, encoding="utf-8-sig").read())[0]["_Map0"]
    dm = json.loads(raw) if isinstance(raw, str) else raw
    npalace = int(dm["_OWRC_North_Palace01"])
    default = npalace + 16
    n_rows = len(rooms)
    n_set, hidden, axis, place = add_set_rm_data(rooms, dm, npalace)
    spawns = json.load(open(SPAWNS, encoding="utf-8"))["rooms"]
    out = {"north_palace": cell(npalace), "no_exit_data": cell(default),
           "rooms": {}, "exits": {}, "hide_pos": [], "axis": {}, "place": {}}
    missing = []
    for room, info in spawns.items():
        r = rooms.get(norm(room, 0))
        if r is not None:
            out["rooms"][room] = cell(r)
        if norm(room, 0) in place:
            out["place"][room] = place[norm(room, 0)]
        if norm(room, 0) in hidden:
            out["hide_pos"].append(room)
        if axis.get(norm(room, 0), 0):
            out["axis"][room] = axis[norm(room, 0)]
        for x in info.get("exits", []):
            if x.get("goto") != "OW":
                continue
            key = norm(x["name"], 2)
            if info.get("encounter") or key not in exits:   # data_exit.gml:98
                out["exits"][x["name"]] = cell(default) + [1]
                if not info.get("encounter"):
                    missing.append(x["name"])
            else:
                out["exits"][x["name"]] = cell(exits[key]) + [dirs.get(key, 1)]
    with open(OUT, "w", newline="\n") as f:
        json.dump(out, f, separators=(",", ":"))
    print("wrote %s: %d room rows (%d in the table, %d rooms read), %d exits, %d hidden, %d turned, %d by the default: %s" % (
        OUT, len(out["rooms"]), n_rows, n_set, len(out["exits"]),
        len(out["hide_pos"]), len(out["axis"]), len(missing), missing))


if __name__ == "__main__":
    main()

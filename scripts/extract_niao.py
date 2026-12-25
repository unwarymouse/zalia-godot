"""The sky, fountains, fires and other scenery each room sets out with data_NIAO_1a
(rm_data_init*.gml, read by NIAO_Room_Start.gml) -> godot/data/niao.json:
{"<room>": [{"init": script id, "ver", "rc", "pal", "data": [...]}]} in slot order.
The scripts are straight assignments and calls, which this runs line by line."""
import collections
import glob
import json
import os
import re

from extract_spawns import apply_room_dims

BASE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CODE = os.path.join(BASE, "extracted", "code")
OUT = os.path.join(BASE, "godot", "data", "niao.json")
OLD_KASUTO_FIRE = 2                       # init_mod_control_props.gml mod_OldKasutoFire


class Name(str):
    """A constant of the game (global.PI_MOB_RED, g.SPR_ITEM_TROPHY), kept by name."""


class Unknown(Exception):
    pass


def hex_str(v, n=None):                   # hex_str.gml
    if isinstance(v, str):
        return v
    v &= 0xFFFFFFFF
    s = "%X" % v if v else ""
    if n is None:
        s = s or "00"
        return "0" + s if len(s) & 1 else s
    return s.rjust(max(1, min(8, n)), "0")[-n:]


FUNCS = {"hex_str": hex_str, "color_str": str, "string": str, "max": max, "min": min, "abs": abs,
         "sign_": lambda v: 1 if v > 0.5 else -1, "string_length": len}


def split_args(s):
    out, depth, quote, cur = [], 0, False, ""
    for ch in s:
        if ch == '"':
            quote = not quote
        if not quote:
            depth += ch in "([" 
            depth -= ch in ")]"
            if ch == "," and depth == 0:
                out.append(cur.strip())
                cur = ""
                continue
        cur += ch
    return out + [cur.strip()]


def ev(expr, env):
    post = re.findall(r"\b(\w+)\+\+", expr)
    e = re.sub(r"\b(\w+)\+\+", r"\1", expr)
    e = re.sub(r"\b(?:global|g|p|f)\.(\w+)", r"NAME('\1')", e)
    e = e.replace("||", " or ").replace("&&", " and ").replace(" div ", " // ")
    try:
        v = eval(e, {"__builtins__": {}, "NAME": Name, **FUNCS}, env)
    except Exception as x:
        raise Unknown("%s (%s)" % (expr, x))
    for k in post:
        env[k] += 1
    return v


def room_key(rm):                         # spawns.json leaves the leading zero out
    area, num = rm[:7], int(rm[7:], 16)
    return area + ("%X" % num if num else "00")


def run(text, env, rows, rooms):
    skip = None                           # inside a case of mod_OldKasutoFire not taken
    fire = False
    for raw in text.split("\n"):
        line = raw.strip()
        if line == "switch (g.mod_OldKasutoFire)":
            fire = True
        elif fire and line.startswith("case "):
            skip = int(line[5:-1]) != OLD_KASUTO_FIRE
        elif fire and raw == "}":
            fire = skip = False
        if skip:
            continue
        m = re.match(r"(?:var )?(\w+) ([+-]?=) (.+);$", line)
        if m:
            k, op, x = m.groups()
            m2 = re.match(r"\w+\((.*)\)$", x)
            try:
                v = ev(x, env)
                env[k] = env[k] + v if op == "+=" else env[k] - v if op == "-=" else v
            except (Unknown, KeyError, TypeError):
                env.pop(k, None)
        elif line.startswith("set_rm_data("):
            a = split_args(line[len("set_rm_data("):line.rfind(")")])
            env["rm"] = env["rm_name"] = ev(a[0], env)       # set_rm_data.gml:336
            for i, x in enumerate(a):
                try:
                    a[i] = ev(x, env)
                except Unknown:
                    pass
            for x in a:
                if isinstance(x, str) and x.startswith("_Tile_"):
                    apply_room_dims(env, x[len("_Tile_"):])
            if re.match(r"_\w{5}_[0-9A-F]{2}$", a[0]):
                rooms[room_key(a[0])] = a
        elif line.startswith("data_NIAO_1a("):
            a = [ev(x, env) for x in split_args(line[len("data_NIAO_1a("):line.rfind(")")])]
            rm, slot = a[0].split("_NIAO")
            rows[room_key(rm)][int(slot)] = {
                "init": a[3], "ver": a[2], "rc": a[1], "pal": a[4] if len(a) > 4 else -1,
                "data": a[5:]}


def read_rooms():
    """(rows: {room: {slot: object}}, rooms: {room: its set_rm_data arguments})"""
    rows = collections.defaultdict(dict)
    rooms = {}
    base = {}
    for a in ("WestA", "EastA", "DthMt", "MazIs", "TownA", "TownB", "PalcA", "PalcB", "PalcC",
              "PalcD", "PalcE", "PalcF", "PalcG", "PalcH", "PalcZ"):
        base["area_" + {"WestA": "WA", "EastA": "EA", "DthMt": "DM", "MazIs": "MI",
                        "TownA": "TA", "TownB": "TB"}.get(a, a)] = "_%s_" % a
    create = open(os.path.join(CODE, "gml_Script_RoomData_Create.gml"), encoding="utf-8").read()
    run(create, base, rows, rooms)
    families = collections.defaultdict(list)
    for f in sorted(glob.glob(os.path.join(CODE, "gml_Script_rm_data_init*.gml"))):
        families[re.sub(r"_\d$", "", os.path.basename(f)[:-4])].append(f)
    for fam in sorted(families):          # the parts of a split script share its variables
        env = dict(base)
        for f in families[fam]:
            run(open(f, encoding="utf-8").read(), env, rows, rooms)
    return rows, rooms


def main():
    rows, _rooms = read_rooms()
    out = {}
    for rm in rows:
        out[rm] = [rows[rm][i] for i in sorted(rows[rm])]
    json.dump(out, open(OUT, "w", encoding="utf-8"), indent=1)
    print("rooms:", len(out), "objects:", sum(len(v) for v in out.values()))


if __name__ == "__main__":
    main()

#!/usr/bin/env python3
"""Worlds of the original game -> godot/tests/rando_gm_worlds.json (README.md here).

usage: make_fixture.py <cases.json> <folder with the oracle's out_* files> <start_log.txt> <rng.txt> <colors.txt>

Per world and group of rows: how many rows and the md5 of them all, spelled the way the
port spells them (room numbers without leading zeros). probe_services seeds_ builds the
same worlds and compares.
"""
import collections, hashlib, json, os, re, struct, sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
AREAS = r"(WestA|EastA|DthMt|MazIs|Palc[A-H]|Town[AB])"
ROOM = re.compile("_" + AREAS + r"_0([1-9A-F])(?=[0-9A-F]{2}(?![0-9A-F])|(?![0-9A-F]))")     # with or without an exit


def port_spelling(s):
    """Room _WestA_04 is _WestA_4 in the port, but room 00 stays _WestA_00."""
    return re.sub(r"^_Dungeon0(\d)$", r"_Dungeon\1", ROOM.sub(r"_\1_\2", s))


def canon(v):
    """One spelling for a value: whole numbers without a point, JSON text by sorted keys."""
    if isinstance(v, str):
        if v.strip()[:1] in ("{", "["):
            return canon(json.loads(v))
        return port_spelling(v)
    if isinstance(v, dict):
        return "{" + ",".join("%s:%s" % (port_spelling(k), canon(v[k])) for k in sorted(v)) + "}"
    if isinstance(v, list):
        return "[" + ",".join(map(canon, v)) + "]"
    return str(int(v)) if float(v) == int(v) else repr(v)


def group(k):
    for pre, g in (("_Randomize_Enemy", "enemies"), ("_Enemy_", "ladders"), ("_XP", "ladders"),
                   ("_Level_Cost", "ladders"), ("_Spell_Cost", "ladders"), ("_Rando_Hint", "hints"),
                   ("_Zelda_Hint", "hints"), ("_SceneRando", "scenes")):
        if k.startswith(pre):
            return g
    return "rooms" if re.match(r"_%s_|[0-9A-F]{6}_Exit$" % AREAS, k) else "items"


def colours(s):
    return ["#" + (s[i + 4:i + 6] + s[i + 2:i + 4] + s[i:i + 2]).upper() for i in range(0, len(s), 6)]


def palettes(rows, quest, rm, scene_pal):
    """GM saves a room's whole palette; what the roll changed in it."""
    out = {}
    for k, v in rows.items():
        c = colours(v)
        if k in ("_Palette_PC01", "_Palette_Cucco01"):
            out[k] = "/".join(",".join(c[t * 8:t * 8 + 3]) for t in range(3))
            continue
        room = k[len("_Palette_Rando"):]
        if room[1:5] == "Palc":                      # one palette per dungeon; the arenas differ
            area = "area" + room[:7]
            row = ",".join(c[0:16] + [c[26]])
            out.setdefault(area, collections.Counter())[row] += 1
            continue
        f = rm.get(room + "_FileName_Quest01")
        if quest == 2:
            f = rm.get(room + "_FileName_Quest02") or f
        base = colours(scene_pal[f + "_BGR"])
        cols = sorted({i // 8 for i, (x, y) in enumerate(zip(base, c)) if x != y})
        assert len(cols) < 2, (k, cols)
        if cols:
            out[port_spelling(room)] = "%d,%s" % (cols[0], ",".join(c[cols[0] * 8:cols[0] * 8 + 8]))
    return {k: v if isinstance(v, str) else v.most_common(1)[0][0] for k, v in out.items()}


def wall_grid(s):
    """ds_grid_write text -> "w,h,cell,..." by rows, cell = sheet<<8|tile"""
    b = bytes.fromhex(s)
    _ver, w, h = struct.unpack("<III", b[:12])
    vals, o = [], 12
    while o < len(b):
        t, = struct.unpack("<I", b[o:o + 4])
        vals.append(int(struct.unpack("<d" if t == 0 else "<q", b[o + 4:o + 12])[0]))
        o += 12
    return ",".join(map(str, [w, h] + [vals[x * h + y] for y in range(h) for x in range(w)]))


def digest(rows):
    lines = "\n".join("%s=%s" % (k, rows[k]) for k in sorted(rows))
    return [len(rows), hashlib.md5(lines.encode()).hexdigest()]


def world(case, out, rm, scene_pal):
    raw = lambda what: json.JSONDecoder().raw_decode(
        open(os.path.join(out, "out_%s_%s.txt" % (case["name"], what)), encoding="latin1").read())[0]
    rows = json.loads(raw("data")["_Quest%02d_Rando_Data" % case["quest"]])
    pal = {k: rows.pop(k) for k in list(rows) if k.startswith("_Palette_")}
    groups = collections.defaultdict(dict)
    for k, v in rows.items():
        if re.match(r"_Palc._.._Palette$", k):       # nothing reads it
            continue
        if k == "_Rando_Seed":
            v = int(v) & 0xFFFFFFFF
        k = port_spelling(k)
        groups[group(k)][k] = canon(v)
    groups["palettes"] = palettes(pal, case["quest"], rm, scene_pal)
    for k, v in raw("tiles").items():
        grid = re.match(r"_WallStyle\d\d\w{5}_\d{3}$", k)
        if not grid and k.startswith("_WallStyle"):  # names of layers; the port has more of them
            continue
        groups["walls"][k] = hashlib.md5(wall_grid(v).encode()).hexdigest() if grid else canon(v)
    return dict(case, groups={g: digest(r) for g, r in sorted(groups.items())})


def main():
    cases, out, starts, rng, cols = sys.argv[1:6]
    dump = lambda n: json.load(open(os.path.join(out, n), encoding="latin1"))
    rm, scene_pal = dump("dump_rm.json"), dump("dump_scene_palette.json")
    fix = {"worlds": [world(c, out, rm, scene_pal) for c in json.load(open(cases))],
           "starts": open(starts).read().split("\n")[:-1]}
    dice, seed = {}, None
    for line in open(rng):
        w = line.split()
        if w and w[0] == "SEED":
            seed = dice.setdefault(w[1], {}) if w[1] in ("0", "777", "-1", "-1764976072") else None
        elif w and seed is not None:
            if w[0] in ("random1", "irandomN", "irandom_big", "irandom_range", "choose5"):
                seed[w[0]] = list(map(float, w[1:13]))
            elif w[0] == "shuffle23":                # its last number is the next irandom(2147483646)
                seed[w[0]] = [int(x) for x in w[1:] if x.isdigit()]
    fix["dice"] = dice
    lines = open(cols).read().split("\n")
    fix["hsv_of"] = [list(map(lambda x: int(float(x)), l.split()[1:])) for l in lines if l.startswith("G ")][::300]
    fix["make_hsv"] = [list(map(int, l.split()[1:])) for l in lines if l.startswith("M ")][::300]
    with open(os.path.join(ROOT, "godot", "tests", "rando_gm_worlds.json"), "w", newline="\n") as f:
        json.dump(fix, f, indent=1)


if __name__ == "__main__":
    main()

"""Extract per-dungeon pause-map tile grids -> godot/data/dungeon_maps.json.

Mini-interprets the GM boot-time dungeon-map builder (data_dungeon_2 / _2a,
seeded per dungeon by RoomData_Create:953-988) over the already-extracted
room/exit graph (godot/data/spawns.json "rooms") plus the rm_data GML for
what extract_spawns drops: data_Elev shaft rows, MAP_DATAKEY1 per-page
overrides, and the get_dk_dungeon_entrance seeds.

Faithful bits (all read 2026-07-05, UI plan addendum A3):
- data_exit page math incl. the RIGHT-edge column remap (data_exit:25-35,
  54-68); EXIT_DIR RIGHT=16 LEFT=32 DOWN=64 UP=128 (g_Create:1187-1191).
- sign_(0) = -1 (gml_Script_sign_): entering through a RIGHT exit shifts
  the new room LEFT (data_dungeon_2a:37-40).
- The recursion guard keys the target room by the exit's PAGE_X — a GM
  quirk kept as-is (data_dungeon_2a:327-340).
- Shaft rows: |dest_row_count| = shaft_digit + 1, default "01" -> 2
  (data_Elev:17-41); shaft filler tsrc 96 (2a:249-300).
- Shape table base 48 (2a:117-221); negative-coordinate normalization
  (data_dungeon_2).

Output: {"<dungeon 1..8>": {"clms": N, "rows": N, "tiles": [
  {"clm","row","tsrc","sx","sy","room","tile","page"[,"elev":[[room,page],[room,page]]]}],
  "entrances": [{"room","page","dir","open"}]}}
"tile" (the room's tile file) is only for saves from before the marks were kept by room.
"""
import json
import os
import re

BASE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CODE = os.path.join(BASE, "extracted", "code")
TILE_DIR = os.path.join(BASE, "godot", "data", "rm_tile_data")

RIGHT, LEFT, DOWN, UP = 16, 32, 64, 128


def sign_(v):
    return 1 if v > 0 else -1  # GM sign_: zero counts NEGATIVE


def load_rooms():
    d = json.load(open(os.path.join(BASE, "godot", "data", "spawns.json"),
                       encoding="utf-8"))
    return d["rooms"]


_dims_cache = {}


def tile_dims(tile):
    if tile not in _dims_cache:
        sub = tile[:5]
        path = os.path.join(TILE_DIR, sub, tile + ".json")
        j = json.load(open(path, encoding="utf-8"))
        _dims_cache[tile] = (int(j["width"]), int(j["height"]))
    return _dims_cache[tile]


def map_tsrc_names():
    """The pictures by name: RoomData_Create.gml:270-302, 255 = blank (MAP_TSRC_BLANK)."""
    names = {}
    for raw in open(os.path.join(CODE, "gml_Script_RoomData_Create.gml"), encoding="utf-8"):
        m = re.match(r"^(MAP_TSRC_\w+) = (.+);", raw.strip())
        if m:
            names[m.group(1)] = tsrc_value(m.group(2), names)
    return names


def tsrc_value(expr, names):
    """`N`, `NAME` or `NAME + N`."""
    return sum(names[t] if t in names else int(t) for t in expr.split(" + "))


def parse_gml_extras():
    """Per palace file: data_Elev shaft rows per exit name, MAP_DATAKEY1
    overrides per (rm, page), and the entrance registry seeds."""
    shaft = {}      # exit_name -> |dest_row_count|
    override = {}   # (rm, page) -> {"tsrc": v, "sx": v, "sy": v}
    entrance = {}   # dungeon -> exit_name
    names = map_tsrc_names()
    ex_const = {"EXR0_": "10", "EXL0_": "20", "EXD0_": "40", "EXU0_": "80",
                "EXR0": 16, "EXL0": 32, "EXD0": 64, "EXU0": 128}
    # RoomData_Create.gml:387-410: EXD0..4 = EXIT_DIR_DOWN + 0..4, EXU0..4 =
    # EXIT_DIR_UP + 0..4 (the pit exits are EXD0/EXD1)
    for _k in range(1, 5):
        ex_const["EXD%d" % _k] = 64 + _k
        ex_const["EXU%d" % _k] = 128 + _k
    for fname in sorted(os.listdir(CODE)):
        if not fname.startswith("gml_Script_rm_data_init_Palc"):
            continue
        area = None
        rm_num = None
        last_exit = None
        dungeon_num = None
        page_rm = None      # the room of `_datakey = MAP_DATAKEY1 + rm + "_Page"`
        next_a = 0          # `_a`, the counter many of the scripts' lines share
        for raw in open(os.path.join(CODE, fname), encoding="utf-8"):
            line = raw.strip()
            m = re.match(r"^(?:var )?_a = (\d+);", line)
            if m:
                next_a = int(m.group(1))
                continue
            a = next_a
            next_a += line.count("_a++")
            m = re.match(r"^area = area_(\w+);", line)
            if m:
                area = "_Palc" + m.group(1)[-1] + "_"
                continue
            m = re.match(r"^(?:var )?_DUNGEON_NUM = (\d+);", line)
            if m:
                dungeon_num = int(m.group(1))
                continue
            m = re.match(r"^rm_num = (\d+);", line)
            if m:
                rm_num = int(m.group(1))
                continue
            if area is None or rm_num is None:
                continue
            rm = area + ("%X" % rm_num if rm_num else "00")     # as spawns.json has them
            # exit assignment (for the entrance seed that follows it)
            m = re.match(r"^(?:var )?_exit = data_exit\((\w+),", line)
            if m and m.group(1) in ex_const:
                v = ex_const[m.group(1)]
                last_exit = rm + ("%02X" % v if isinstance(v, int) else v)
                continue
            m = re.match(r"ds_map_set\(g\.dm_rm, get_dk_dungeon_entrance\((_DUNGEON_NUM|\d+)\), _exit\);", line)
            if m and last_exit:
                dn = dungeon_num if m.group(1) == "_DUNGEON_NUM" else int(m.group(1))
                if dn:
                    entrance[dn] = last_exit
                continue
            # data_pit(exit, clm_count, row_count) (data_pit.gml:1-2) stores the
            # exit's _Destination_Row_Count -- the same key data_Elev fills, read
            # by data_dungeon_2a.gml:43-47 (row offset) and :317-320 (vertical
            # exits without it are skipped). exit = the last `_exit = data_exit`
            # or set_rm_data's exit_name_d0/d1 = rm + "40"/"41" (set_rm_data.gml:
            # 376-377).
            m = re.match(r"^data_pit\((_exit|exit_name_d0|exit_name_d1), (-?\d+), (-?\d+)\);", line)
            if m:
                pname = {"_exit": last_exit, "exit_name_d0": rm + "40",
                         "exit_name_d1": rm + "41"}[m.group(1)]
                if pname:
                    shaft[pname] = int(m.group(3))
                continue
            # data_Elev(EXIT_NUMS_expr, x, y[, "SHAFT"])
            if line.startswith("data_Elev("):
                inner = line[len("data_Elev("):line.rfind(")")]
                parts = [p.strip() for p in inner.split(",")]
                nums = "".join(ex_const.get(t.strip(), "")
                               for t in parts[0].split("+"))
                shaft_str = None
                if len(parts) >= 4:
                    ms = re.match(r'^"([0-9A-Fa-f]+)"$', parts[3])
                    if ms:
                        shaft_str = ms.group(1)
                count = len(nums) // 2
                if count == 0:
                    continue
                s = shaft_str if shaft_str else "01" * count
                if len(s) & 1:
                    s = "0" + s
                while len(s) // 2 < count:
                    s += "01"
                for i in range(count):
                    exnum = nums[i * 2:i * 2 + 2]
                    digit = int(s[i * 2:i * 2 + 2], 16)
                    shaft[rm + exnum] = min(max(digit, 1), 16) + 1
                continue
            # MAP_DATAKEY1 overrides: <room's key> + "NN" | hex_str(_a++) | hex_str(_a - 1), then
            # + "_TSRC" | "_ScaleX" | "_ScaleY", and the value
            m = re.match(r"^(?:var )?_datakey = (.+);", line)
            if m:
                page_rm = rm if m.group(1) == 'MAP_DATAKEY1 + rm + "_Page"' else None
                continue
            m = re.match(r'ds_map_set\(g\.dm_rm, (_datakey|MAP_DATAKEY1 \+ rm \+ "_Page") \+ '
                         r'(?:"(\w+)"|hex_str\(_a(\+\+| - 1)\)) \+ "_(TSRC|ScaleX|ScaleY)", (.+)\);', line)
            if m:
                key_rm = page_rm if m.group(1) == "_datakey" else rm
                page = int(m.group(2), 16) if m.group(2) else a - (m.group(3) == " - 1")
                override.setdefault((key_rm, page), {})[
                    {"TSRC": "tsrc", "ScaleX": "sx", "ScaleY": "sy"}[m.group(4)]
                ] = tsrc_value(m.group(5), names)
    return shaft, override, entrance


class DungeonBuild:
    def __init__(self, rooms, shaft, override, dungeon):
        self.rooms = rooms
        self.shaft = shaft
        self.override = override
        self.dungeon = dungeon
        self.tiles = []          # committed tile dicts
        self.rc = {}             # (clm,row) -> tsrc (shaft dedupe)
        self.placed = {}         # (rm, page) -> (clm, row); guard + from-lookup
        self.guard_px = set()    # (rm, page_x) — the GM page_x guard quirk
        self.lft = self.rgt = self.top = self.btm = None

    def room(self, rm):
        return self.rooms.get(rm)

    def pages(self, rm):
        w, h = tile_dims(self.rooms[rm]["tile"])
        return max(1, w >> 5), max(1, h >> 5)

    def exit_page(self, rm, e):
        """data_exit's page math over the raw extracted args."""
        px_max, py_max = self.pages(rm)
        num = e["num"]
        exit_clm, pc_clm = e["x"], e["spawn_x"]
        if num & RIGHT:
            exit_clm = (exit_clm & 31) + (px_max << 5)
            pc_clm = (pc_clm & 31) + ((px_max - 1) << 5)
        if px_max == 2 and num & (RIGHT | LEFT):
            v = 2 * -sign_(num & RIGHT)
            exit_clm += v
            pc_clm += v
        clm = pc_clm if num & (DOWN | UP) else exit_clm
        page_x = min(max(clm >> 5, 0), px_max - 1)
        page_y = min(max(e["spawn_y"] >> 5, 0), py_max - 1)
        return page_x, page_y, page_y * px_max + page_x

    def find_exit(self, name):
        rm = name[:-2]
        r = self.room(rm)
        if r is None:
            return None
        for e in r["exits"]:
            if e["name"] == name:
                return e
        return None

    def drc(self, exit_name):
        return self.shaft.get(exit_name, 0)

    def build(self, exit_curr, exit_from):
        e_curr = self.find_exit(exit_curr)
        if e_curr is None:
            return
        rm = exit_curr[:-2]
        r = self.room(rm)
        px_max, py_max = self.pages(rm)
        num = e_curr["num"]
        if exit_from == -1:
            clm1 = row1 = 0
            if num & RIGHT:
                clm1 = px_max - 1
            exit_from = exit_curr
        else:
            e_from = self.find_exit(exit_from)
            if e_from is None:
                return
            from_rm = exit_from[:-2]
            _, _, from_page = self.exit_page(from_rm, e_from)
            if (from_rm, from_page) not in self.placed:
                return
            fclm, frow = self.placed[(from_rm, from_page)]
            cpx, cpy, _ = self.exit_page(rm, e_curr)
            clm1 = fclm - cpx
            if num & (RIGHT | LEFT):
                clm1 += sign_(num & LEFT)   # RIGHT entry: sign_(0) = -1
            row1 = frow - cpy
            if num & (DOWN | UP):
                # entered via the room's UP exit (128) -> the room lies
                # BELOW (+count); DOWN entry: sign_(0) = -1 -> above.
                count = max(abs(self.drc(exit_from)), abs(self.drc(exit_curr)))
                row1 += count * sign_(num & UP)
        # register every page of this room
        pages = px_max * py_max
        dirs_grid = {}
        for page in range(pages):
            page_x = page % px_max
            page_y = page // px_max
            clm = clm1 + page_x
            row = row1 + page_y
            self.placed[(rm, page)] = (clm, row)
            self.guard_px.add((rm, page_x))
            self._bounds(clm, row)
            # first matching exit per direction ON this page
            dirs = 0
            for j in range(4):
                for k in range(16):
                    want = ((1 << j) << 4) | k
                    e = self.find_exit(rm + "%02X" % want)
                    if e is None:
                        continue
                    if self.exit_page(rm, e)[2] != page:
                        continue
                    dirs |= (want >> 4)
                    break
            dirs_grid[(page_x, page_y)] = dirs
        # elevator shaft exits of this room
        elev_exits = []
        for i in range(2):
            for j in range(16):
                name = rm + "%02X" % ((64 << i) + j)
                e = self.find_exit(name)
                if e is None:
                    break
                if (e["type"] or 0) & 240 == 32:      # EXIT_TYPE_ELEVATOR
                    elev_exits.append((name, e))
        # commit page tiles
        for page_y in range(py_max):
            for page_x in range(px_max):
                page = page_y * px_max + page_x
                dirs = dirs_grid[(page_x, page_y)]
                tsrc, sx, sy = self._shape(dirs, page_x, page_y, px_max, py_max)
                ov = self.override.get((rm, page))
                if ov:
                    tsrc = ov.get("tsrc", tsrc)
                    sx = sign_(ov["sx"]) if "sx" in ov else sx
                    sy = sign_(ov["sy"]) if "sy" in ov else sy
                clm = clm1 + page_x
                row = row1 + page_y
                self.rc[(clm, row)] = tsrc
                self.tiles.append({"clm": clm, "row": row, "tsrc": tsrc,
                                   "sx": sx, "sy": sy, "room": rm,
                                   "tile": r["tile"], "page": page})
                # shaft filler below/above vertical exits on this page
                if dirs & 12:
                    for name, e in elev_exits:
                        if self.exit_page(rm, e)[2] != page:
                            continue
                        d = e["num"] >> 4
                        if not (dirs & d):
                            continue
                        vdir = sign_(d & 4)           # DOWN(4) +1, UP(8) -1
                        count = abs(self.drc(name))
                        goto = e.get("goto")
                        links = [[rm, page]]
                        if goto and goto != "OW":
                            ge = self.find_exit(goto)
                            if ge is not None and self.room(goto[:-2]) is not None:
                                links.append([goto[:-2],
                                              self.exit_page(goto[:-2], ge)[2]])
                        for mstep in range(1, count):
                            srow = row1 + page_y + mstep * vdir
                            if (clm, srow) in self.rc:
                                continue
                            self.rc[(clm, srow)] = 96
                            self._bounds(clm, srow)
                            self.tiles.append({"clm": clm, "row": srow,
                                               "tsrc": 96, "sx": 1, "sy": 1,
                                               "room": rm, "tile": r["tile"], "page": page,
                                               "elev": links})
        # recurse through this room's other exits
        for i in range(4):
            for j in range(16):
                want = ((1 << i) << 4) + j
                name = rm + "%02X" % want
                e = self.find_exit(name)
                if e is None:
                    break
                if want & (DOWN | UP) and self.drc(name) == 0:
                    continue
                goto = e.get("goto")
                if not goto or goto == "OW":
                    continue
                target_rm = goto[:-2]
                if name == exit_curr or goto == exit_from or target_rm == rm:
                    continue
                if not target_rm.startswith("_Palc"):
                    continue
                ge = self.find_exit(goto)
                if ge is None:
                    continue
                gpx = self.exit_page(target_rm, ge)[0]
                if (target_rm, gpx) in self.guard_px:   # GM page_x guard quirk
                    continue
                self.build(goto, name)

    def _bounds(self, clm, row):
        self.lft = clm if self.lft is None else min(self.lft, clm)
        self.rgt = clm if self.rgt is None else max(self.rgt, clm)
        self.top = row if self.top is None else min(self.top, row)
        self.btm = row if self.btm is None else max(self.btm, row)

    def _shape(self, dirs, px, py, px_max, py_max):
        """data_dungeon_2a:117-221 verbatim."""
        c0 = px == 0
        c1 = px == px_max - 1
        c2 = py == 0
        c3 = py == py_max - 1
        count = bin(dirs).count("1")
        horz = dirs & 3
        vert = dirs & 12
        sx = -sign_(dirs & 2)
        sy = -sign_(1 if (dirs & 12) == 8 else 0)
        tsrc = 48
        pages = px_max * py_max
        if pages == 1:
            if count == 1:
                tsrc += 1 + (1 if vert > 0 else 0)
            elif count == 2:
                tsrc += 4 + (1 if vert > 0 else 0) + (1 if (horz and vert) else 0)
            elif count == 3:
                tsrc += 8 + (1 if vert == 12 else 0)
            elif count == 4:
                tsrc += 12
        elif py_max == 1:
            tsrc += 16
            if c0 or c1:
                if c0:
                    sx = -1
                if dirs:
                    tsrc += 1
                    tsrc += (1 if count > 1 else 0) << 1
                    tsrc += (1 if count > 2 else 0) << 1
                    tsrc += (0 if horz else 1)
            else:
                tsrc += 16
                tsrc += (1 if count > 0 else 0)
                tsrc += (1 if count > 1 else 0)
        elif px_max == 1:
            tsrc += 24
            if c2 or c3:
                if c2:
                    sy = -1
                if dirs:
                    tsrc += 1
                    tsrc += (1 if count > 1 else 0) << 1
                    tsrc += (1 if count > 2 else 0) << 1
                    tsrc += (1 if vert > 0 else 0)
            else:
                tsrc += 8
                tsrc += (1 if count > 0 else 0)
                tsrc += (1 if count > 1 else 0)
        elif c0 or c1 or c2 or c3:
            tsrc += 40
            if px == 0:
                sx = -1
            if py == 0:
                sy = -1
            if (c0 and c2) or (c1 and c2) or (c0 and c3) or (c1 and c3):
                tsrc += (1 if horz > 0 else 0)
                tsrc += (1 if vert > 0 else 0) << 1
            else:
                tsrc += 4
                tsrc += (1 if (c2 or c3) else 0) << 1
                tsrc += (1 if dirs > 0 else 0)
        return tsrc, sx, sy


def main():
    rooms = load_rooms()
    shaft, override, entrance = parse_gml_extras()
    print(f"shaft exits: {len(shaft)}; overrides: {len(override)}; "
          f"entrances: {entrance}")
    out = {}
    for d in range(1, 9):
        area = "_Palc" + "ABCDEFGH"[d - 1] + "_"
        seed = entrance.get(d)
        if seed is None:
            seed = area + "00" + ("10" if d == 2 else "20")
        b = DungeonBuild(rooms, shaft, override, d)
        b.build(seed, -1)
        if not b.tiles:
            print(f"dungeon {d}: NO TILES (seed {seed})")
            continue
        offx = -b.lft if b.lft < 0 else 0
        offy = -b.top if b.top < 0 else 0
        for t in b.tiles:
            t["clm"] += offx
            t["row"] += offy
        ents = []
        for rm, r in rooms.items():
            if not rm.startswith(area):
                continue
            for e in r["exits"]:
                g = e.get("goto")
                if g and (g == "OW" or not g.startswith(area)):
                    ents.append({"room": rm, "page": b.exit_page(rm, e)[2],
                                 "dir": e["num"] >> 4, "open": 1})
        out[str(d)] = {"clms": b.rgt - b.lft + 1, "rows": b.btm - b.top + 1,
                       "tiles": b.tiles, "entrances": ents}
        print(f"dungeon {d}: {len(b.tiles)} tiles, "
              f"{out[str(d)]['clms']}x{out[str(d)]['rows']}, seed {seed}")
    dst = os.path.join(BASE, "godot", "data", "dungeon_maps.json")
    json.dump(out, open(dst, "w", encoding="utf-8"), indent=1)
    print("wrote", dst)


if __name__ == "__main__":
    main()

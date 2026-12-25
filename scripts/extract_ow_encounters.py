"""Parse the overworld encounter tables from gml_Script_Overworld_Create.gml
into godot/data/ow_encounters.json.

Biomes (Overworld_init_data_biome): a biome is a set of overworld TILE indices
(low byte of tsrc within the static land tileset _TS1 = TILESET1_TS_IDX<<8).
Encounter params (Overworld_init_data_encounter1): per biome cooldown, instance
duration, and a spawn-chance byte string (weak/strong/fairy/none thresholds).
Room table: ds_map_set(dm_enc, "_Rm"+biome+area+zone, room) -> which encounter
scene a biome+area+zone touch loads (e.g. _Rm_FIELD_WestA_01 -> _WestA_22).

Output: { "biome_tiles": {biome:[tile...]}, "params": {biome:{cooldown,duration,
          chances:[...]}}, "rooms": {"biome+area+zone": "_WestA_22"} }
"""
import json
import os
import re

CODE = os.path.join(os.path.dirname(__file__), "..", "extracted", "code",
                    "gml_Script_Overworld_Create.gml")
OUT = os.path.join(os.path.dirname(__file__), "..", "godot", "data", "ow_encounters.json")


def _norm_room(rmname: str) -> str:
    prefix, num = rmname[:7], rmname[7:]
    try:
        return prefix + format(int(num, 16), "X")
    except ValueError:
        return rmname


def main() -> None:
    src = open(CODE, encoding="utf-8").read()

    # --- biome tile masks: Overworld_init_data_biome("_FIELD", hex_str(_TS1|32,4)+...)
    # only the mask args are wrapped in hex_str(_TS1|NN, 4); the later special/
    # primary/secondary args are bare `_TS1 | NN` and must be excluded.
    biome_tiles = {}
    for m in re.finditer(r'Overworld_init_data_biome\("(_[A-Z_]+)",\s*(.+?)\);', src):
        biome = m.group(1)
        tiles = [int(t) for t in re.findall(r"hex_str\(_TS1 \| (\d+),\s*4\)", m.group(2))]
        biome_tiles[biome] = tiles

    # --- params: Overworld_init_data_encounter1(_biome, has, canSpawn, cooldown, dur, "CHANCES")
    #     _biome is the value the preceding biome() call returned -> track it.
    params = {}
    cur_biome = None
    for line in src.splitlines():
        mb = re.search(r'Overworld_init_data_biome\("(_[A-Z_]+)"', line)
        if mb:
            cur_biome = mb.group(1)
        me = re.search(r"Overworld_init_data_encounter1\((.+)\)\s*;", line)
        if me and cur_biome:
            call = me.group(1)
            p = {}
            # args: (_biome, has, canSpawn, cooldown, duration, "CHANCES")
            # cooldown = the first bare integer after the 3 flag args; duration
            # can be a val(...) -> skip. chances = the trailing quoted hex string.
            nums = re.findall(r"(?<![\w.])(\d+)(?![\w.])", call)
            # nums[0..2] = has/canSpawn (1,1), cooldown is nums[2] or [3]
            ints = [int(n) for n in nums]
            # drop the two leading flag "1"s: cooldown is the first value > 2
            for n in ints:
                if n > 2:
                    p["cooldown"] = n
                    break
            mc = re.search(r'"([0-9A-Fa-f]{2,})"', call)
            if mc:
                s = mc.group(1)
                p["chances"] = [int(s[i:i + 2], 16) for i in range(0, len(s), 2)]
            params[cur_biome] = p

    # --- room table: ds_map_set(dm_enc, "_Rm"+BIOME + _area + "ZZ", _area + "RR")
    #     _area is a tracked string var; RHS may reference another entry via val(...).
    rooms = {}
    area = None
    pending_refs = []
    for line in src.splitlines():
        ma = re.search(r'_area = "(_[A-Za-z]+_)"', line)
        if ma:
            area = ma.group(1)
            continue
        mr = re.search(r'ds_map_set\(dm_enc, "(_Rm[A-Z_]+)"\s*\+\s*_area\s*\+\s*"(\w+)",\s*(.+)\);', line)
        if not mr or area is None:
            continue
        key = mr.group(1) + area + mr.group(2)   # e.g. _Rm_FIELD_WestA_01
        rhs = mr.group(3).strip()
        m1 = re.match(r'_area \+ "(\w+)"', rhs)
        if m1:
            rooms[key] = _norm_room(area + m1.group(1))
        elif rhs.startswith('"') and rhs.endswith('"'):
            rooms[key] = _norm_room(rhs.strip('"'))
        else:
            mref = re.search(r'"(_Rm[A-Za-z_0-9]+)"', rhs)   # val(ds_map_find_value(dm_enc,"..."))
            if mref:
                pending_refs.append((key, mref.group(1)))
    for key, ref in pending_refs:               # resolve cross-references
        if ref in rooms:
            rooms[key] = rooms[ref]

    out = {"biome_tiles": biome_tiles, "params": params, "rooms": rooms}
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    with open(OUT, "w") as f:
        json.dump(out, f, indent=1)
    print("wrote %s : %d biomes, %d params, %d room-table entries"
          % (OUT, len(biome_tiles), len(params), len(rooms)))
    print("  FIELD tiles:", biome_tiles.get("_FIELD"),
          "| _Rm_FIELD_WestA_01 =", rooms.get("_Rm_FIELD_WestA_01"),
          "| _Rm_SWAMP_WestA_01 =", rooms.get("_Rm_SWAMP_WestA_01"))


def _int_or(tok: str, default: int) -> int:
    try:
        return int(tok)
    except ValueError:
        return default


if __name__ == "__main__":
    main()

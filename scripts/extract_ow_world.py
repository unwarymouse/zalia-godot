"""Bake the overworld exit/entry registry + encounter-area zones from the Tiled
OvrwA_00.json, matching the GM's Overworld_init_data_1 build of `dm`.

Per _Exit_* object (a Tiled TILE object -> bottom-left anchored, real row = y/16-1):
  _RmName   scene room id (e.g. "_TownA_01")
  _Open     0/1 (entrance walkable)
  _AccessRm "R L D U" -- 4 two-hex room-exit nums for walking dir R(1)/L(2)/D(4)/U(8);
            "FF" = you cannot enter walking that way. This is how caves/towns are
            entered (arrival + facing) and how the spawn side is chosen.
            GM (init_data_1:854) GUARD: if string_lettersdigits(_AccessRm) == "0"
            the object is a landing-only marker -- it registers NO entry/room/exit
            (only its _AccessOw matters, handled by extract_ow_exit_spawns.py).
  _Info     metadata; may contain "_Special_Encounter" / "NO_ENCOUNTER" / "_Rando".

Room-id / exit-name convention is INCONSISTENT in spawn_db (towns strip leading
zeros: "_TownA_2"; palace room 0 keeps them: "_PalcA_00"). So instead of guessing,
we validate each candidate exit name against the real exit list in spawns.json and
adopt the owning room id from there -- palaces resolve to "_PalcA_00" / "_PalcA_0020"
while towns/caves stay byte-identical.

Also the AREA_<area>_<zone> object layers = encounter/area rect zones (fill the
GM dg_area) used to pick the encounter room by biome+area+zone.

Output: godot/data/ow_world.json
  { "cells": { "clm,row": {room, open, access_rm:[R,L,D,U|null], special_enc, no_enc} },
    "zones": [ {area, zone, col, row, w, h} ] }   # area like "_WestA_", zone "01"
"""
import json
import os
import re

OW = os.path.join(os.path.dirname(__file__), "..", "godot", "data",
                  "ow_tile_data", "OvrwA_00.json")
SPAWNS = os.path.join(os.path.dirname(__file__), "..", "godot", "data", "spawns.json")
OUT = os.path.join(os.path.dirname(__file__), "..", "godot", "data", "ow_world.json")


def _norm_room(rmname: str) -> str:
    """OW _RmName is 2-hex-padded ("_TownA_02"); spawn_db room ids usually strip the
    leading zero ("_TownA_2"). Normalise to the common case; the exit-name lookup
    below reconciles the exceptions (palace room 0 stays "_PalcA_00")."""
    prefix, num = rmname[:7], rmname[7:]
    try:
        return prefix + format(int(num, 16), "X")
    except ValueError:
        return rmname


def _load_exit_owner() -> dict:
    """{exit_name: owning_room_id} for every exit in spawns.json."""
    owner = {}
    spawns = json.load(open(SPAWNS, encoding="utf-8"))
    for rid, r in spawns.get("rooms", {}).items():
        for e in r.get("exits", []):
            owner[str(e.get("name", ""))] = rid
    return owner


def main() -> None:
    j = json.load(open(OW, encoding="utf-8-sig"))
    exit_owner = _load_exit_owner()
    cells = {}
    zones = []
    skipped_markers = 0
    for L in j["layers"]:
        if L.get("type") != "objectgroup":
            continue
        name = L.get("name", "")
        if name.startswith("AREA_") and "NAMES" not in name:
            # AREA_WestA_01 -> area "_WestA_", zone "01"
            rest = name[len("AREA_"):]          # "WestA_01"
            zone = rest[-2:]
            area = "_" + rest[:-2]              # "_WestA_"  (keeps trailing "_")
            for o in L.get("objects", []):
                zones.append({
                    "area": area, "zone": zone,
                    "col": int(o["x"]) >> 4, "row": int(o["y"]) >> 4,
                    "w": int(o.get("width", 0)) >> 4, "h": int(o.get("height", 0)) >> 4,
                })
            continue
        if "_Exit" not in name or "Hidden" in name:
            continue
        for o in L.get("objects", []):
            props = {p["name"]: p["value"] for p in o.get("properties", [])}
            if "_AccessRm" not in props or "_RmName" not in props:
                continue
            # GM guard: landing-only markers (_AccessRm reduces to "0") register no
            # entry -- so they can't clobber the real entry sharing the same cell.
            if re.sub(r"[^0-9A-Za-z]", "", str(props["_AccessRm"])) == "0":
                skipped_markers += 1
                continue
            clm = int(o["x"]) >> 4
            row = (int(o["y"]) >> 4) - 1        # TILE object: bottom-left anchor
            raw = str(props["_RmName"])
            norm = _norm_room(raw)
            slots = str(props["_AccessRm"]).split()
            access = []
            access_room = []                 # owning room PER SLOT (GM derives the
            room = norm                      # room from the exit name, change_room_1a:91)
            for s in slots[:4]:
                s = s.upper()
                if s == "FF":
                    access.append(None)
                    access_room.append(None)
                    continue
                # pick whichever candidate exit name actually exists in spawn_db
                # (norm first -- the town/cave common case; raw for palace room 0).
                exit_name = None
                slot_room = norm
                for cand in (norm + s, raw + s):
                    if cand in exit_owner:
                        exit_name = cand
                        slot_room = exit_owner[cand]
                        room = slot_room
                        break
                access.append(exit_name if exit_name is not None else norm + s)
                access_room.append(slot_room)
            while len(access) < 4:
                access.append(None)
                access_room.append(None)
            info = str(props.get("_Info", ""))
            # Towns put TWO exit objects on the SAME cell (e.g. Rauru 86,93:
            # "_TownA_01" access "20 FF 20 FF" = walking-R enters the LEFT
            # street; "_TownA_02" "FF 10 FF 10" = walking-L/U enters the RIGHT
            # one). GM's per-direction ds_map_set MERGES them (init_data_1:
            # 913-928 only writes non-FF slots; _Open/_RmName take the LAST
            # object's values) -- so merge slot-wise instead of clobbering
            # (the t12 "can't enter a town from the left" defect).
            key = "%d,%d" % (clm, row)
            prev = cells.get(key)
            if prev is not None:
                access = [a if a is not None else b
                          for a, b in zip(access, prev["access_rm"])]
                access_room = [a if a is not None else b
                               for a, b in zip(access_room, prev["access_room"])]
            cells[key] = {
                "room": room,
                "open": int(props.get("_Open", 0)),
                "access_rm": access,             # [R, L, D, U] exit names
                "access_room": access_room,      # [R, L, D, U] owning rooms
                "special_enc": "_Special_Encounter" in info,
                "no_enc": "NO_ENCOUNTER" in info,
            }
            if "_Rando" in info:               # shut unless the items are shuffled (g_Room_Start.gml:560-583)
                cells[key]["rando"] = True
    out = {"cells": cells, "zones": zones}
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    with open(OUT, "w") as f:
        json.dump(out, f)
    print("wrote %s : %d exit cells, %d area zones, %d landing-markers skipped"
          % (OUT, len(cells), len(zones), skipped_markers))
    pc = cells.get("100,60")
    print("  palace check 100,60 ->", pc)


if __name__ == "__main__":
    main()

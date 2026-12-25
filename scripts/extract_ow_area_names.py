"""Extract the overworld area-name grid (dg_AreaNames) for the pause map's
area label ("NORTH CASTLE" etc.).

GM builds `global.OVERWORLD.dg_AreaNames` (256x256 ds_grid of strings) from
ow_tile_data/OverworldData01.txt and the PauseMenu reads it per PC cell
(`PauseMenu_update.gml:65`: dg_AreaNames[pcrc & 255, pcrc >> 8]). The blob is
ds_grid_write hex: 12-byte header [marker, w=256, h=256], then per cell a
uint32 tag; tag 1 = string (uint32 length + bytes). Grid order is COLUMN-major
(clm*256 + row), same as dg_tsrc.

Output: godot/data/ow_tile_data/ow_area_names.json
  { "w":256, "h":256, "names": [unique strings...],
    "cells": base64(one byte per cell = index into names) }
"""
import json
import struct
import base64
import os

GAME = os.path.join(os.path.dirname(__file__), "..", "game", "ow_tile_data",
                    "OverworldData01.txt")
OUT = os.path.join(os.path.dirname(__file__), "..", "godot", "data",
                   "ow_tile_data", "ow_area_names.json")


def main() -> None:
    with open(GAME, encoding="utf-8", errors="replace") as f:
        data = json.load(f)
    blob = bytes.fromhex(data["dg_AreaNames"])
    marker, w, h = struct.unpack_from("<III", blob, 0)
    assert (w, h) == (256, 256), (marker, w, h)
    off = 12
    names: list[str] = []
    name_idx: dict[str, int] = {}
    cells = bytearray(w * h)
    for i in range(w * h):
        tag = struct.unpack_from("<I", blob, off)[0]
        off += 4
        if tag == 1:  # string
            ln = struct.unpack_from("<I", blob, off)[0]
            off += 4
            s = blob[off:off + ln].decode("ascii", errors="replace")
            off += ln
        elif tag == 0:  # double (unused cells)
            off += 8
            s = "???"
        elif tag == 10:  # int64
            off += 8
            s = "???"
        else:
            raise ValueError(f"unknown tag {tag} at cell {i}")
        if s not in name_idx:
            name_idx[s] = len(names)
            names.append(s)
        idx = name_idx[s]
        assert idx < 256
        cells[i] = idx
    with open(OUT, "w") as f:
        json.dump({"w": w, "h": h, "names": names,
                   "cells": base64.b64encode(bytes(cells)).decode()}, f)
    print(f"wrote {OUT}: {len(names)} unique names")
    print("names:", names[:20])


if __name__ == "__main__":
    main()

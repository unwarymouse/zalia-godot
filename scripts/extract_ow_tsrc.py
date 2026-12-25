"""Decode the overworld's runtime tile-source grid (dg_tsrc_def) from the GM
save blob into a compact grid the Godot port can render.

The GM renders the overworld from `dg_tsrc` (a 256x256 ds_grid), NOT from the
Tiled OvrwA_00.json layers — the Tiled `main1` layer is incomplete (palace /
moat / feature cells are empty), which shows up as black holes in the port.
`dg_tsrc_def` lives in ow_tile_data/OverworldData01.txt as a `ds_grid_write`
hex blob: a 12-byte header ([marker, width=256, height=256]) then one 12-byte
cell each = uint32 type-tag + int64 value. The value is a TSRC code:
  tile index  = tsrc & 255       (cell in a 16x16 overworld tileset)
  tileset idx = (tsrc >> 8) & 255 (dl_tileset index; 4 = ts_Overworld_1 static,
                5 = ts_OverworldAnim01 animated — the water tiles live here, so
                rendering them through the static tileset shows magenta slots)
Grid order is COLUMN-major: cell (clm,row) == linear index clm*256 + row
(verified: matches Tiled main1 tile in 4483/4509 overlapping cells).

BOOTS WALKABILITY (W3 OW-tail fix): the OST_BOOTS branch of the walk gate
(Overworld_Step.gml:68-77, OST_BOOTS1 $11 gmx:16146) is DEAD in the shipped
build — dg_solid_def holds only 0/1. The LIVE boots mechanism is the
`dg_ChangeTiles_Boots` tile-change event (411 authored cells, rows
[owrc, solid=0, tsrc=$0580, ...]; built Overworld_init_data_1.gml:757-772,
applied by Overworld_tile_change_2a("BOOTS01") from Item_update_1.gml:50 on
pickup and g_Room_Start.gml:623 on transit re-apply: dg_solid[cell] <- 0,
dg_tsrc[cell] <- $0580). So walk type 2 (= boots-passable water) is ONLY the
member cells that are solid deep water in the defaults (410 of 411); every
other solid deep-water cell stays plain solid 1 EVEN WITH BOOTS (48,715 world
deep-water cells; only these open up). One authored outlier — owrc $8996
(clm 150, row 137) — is an already-walkable land tile $0408 that the event
merely REPAINTS as deep water (dg_solid write 0 is a no-op there): it stays
walk type 0 and is exported in ow_boots.json for the visual repaint.

Output: godot/data/ow_tile_data/ow_tsrc.json  {w, h, cells: base64(w*h*2 bytes)}
where the pair at 2*(clm*256 + row) is [tile = tsrc & 255, tileset = (tsrc>>8) & 255].
Plus:   godot/data/ow_boots.json — the 411 dg_ChangeTiles_Boots member cells
(feeds the boots walkability probe + the BTI sparkle subsystem,
Overworld_Step.gml:699-799 / Overworld_Create.gml:749-790).
"""
import json
import struct
import base64
import os

GAME = os.path.join(os.path.dirname(__file__), "..", "game", "ow_tile_data",
                    "OverworldData01.txt")
OUT = os.path.join(os.path.dirname(__file__), "..", "godot", "data",
                   "ow_tile_data", "ow_tsrc.json")
OUT_BOOTS = os.path.join(os.path.dirname(__file__), "..", "godot", "data",
                         "ow_boots.json")


def _decode_grid(blob: bytes, expect_wh=None):
    """Decode a ds_grid_write blob -> (w, h, flat column-major list). Cells are
    tagged: tag 0 = GM real (double), tag 10 = int64; some solid cells store 1
    as a double (1.0), so we must honour the tag."""
    marker, w, h = struct.unpack_from("<III", blob, 0)
    if expect_wh is not None:
        assert (w, h) == expect_wh, (marker, w, h)
    off = 12
    out = [0] * (w * h)
    for i in range(w * h):
        tag = struct.unpack_from("<I", blob, off)[0]
        off += 4
        if tag == 0:
            out[i] = int(round(struct.unpack_from("<d", blob, off)[0]))
        else:
            out[i] = struct.unpack_from("<q", blob, off)[0]
        off += 8
    assert off == len(blob), (off, len(blob))
    return w, h, out


def main() -> None:
    top = json.loads(open(GAME, encoding="utf-8-sig").read())
    w, h, tsrc = _decode_grid(bytes.fromhex(top["dg_tsrc_def"]), (256, 256))
    _, _, solid_raw = _decode_grid(bytes.fromhex(top["dg_solid_def"]), (256, 256))

    # dg_ChangeTiles_Boots: N x 8, rows [owrc, solid, tsrc, ts, 0,0,0,0]
    # (Overworld_init_data_1.gml:757-772; applied Overworld_tile_change_2a)
    bw, bh, bgrid = _decode_grid(bytes.fromhex(top["dg_ChangeTiles_Boots"]))
    assert bh == 8, (bw, bh)
    boots_cells = []
    boots_member = set()
    for i in range(bw):
        owrc = bgrid[i * bh + 0]
        b_solid = bgrid[i * bh + 1]
        b_tsrc = bgrid[i * bh + 2]
        clm, row = owrc & 0xFF, (owrc >> 8) & 0xFF
        boots_member.add(clm * 256 + row)
        boots_cells.append({
            "owrc": owrc, "hex": format(owrc, "04X"), "clm": clm, "row": row,
            "solid": b_solid, "tsrc": b_tsrc,
            "tile": b_tsrc & 0xFF, "tset": (b_tsrc >> 8) & 0xFF,
            # default terrain under the event (for probes / the outlier repaint)
            "def_solid": solid_raw[clm * 256 + row],
            "def_tsrc": tsrc[clm * 256 + row],
        })

    cells = bytearray(w * h * 2)               # [tile, tileset] per cell
    solid = bytearray(w * h)                    # 0 walk / 1 block / 2 boots-water
    tsets = {}
    stypes = {0: 0, 1: 0, 2: 0}
    for i in range(w * h):
        tile = tsrc[i] & 255
        tset = (tsrc[i] >> 8) & 255
        cells[2 * i] = tile
        cells[2 * i + 1] = tset
        tsets[tset] = tsets.get(tset, 0) + 1
        # typed walkability (Overworld_Step:68-77 + tile_change_2a): type 2
        # (boots-passable) ONLY for solid dg_ChangeTiles_Boots members; all
        # other solid terrain — including the rest of the deep-water ocean —
        # is plain solid 1 (the old blanket water=2 rule was the ocean-walk
        # exploit: 48,715 cells passable instead of the 410 authored ones).
        if solid_raw[i] == 0:
            s = 0
        elif i in boots_member:
            s = 2                               # authored boots crossing
        else:
            s = 1                               # mountain / tree / wall / ocean
        solid[i] = s
        stypes[s] += 1
    out = {"w": w, "h": h,
           "cells": base64.b64encode(bytes(cells)).decode(),
           "solid": base64.b64encode(bytes(solid)).decode()}
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    with open(OUT, "w") as f:
        json.dump(out, f)
    print("wrote %s : %dx%d, tileset hist %s, solid hist(0walk/1block/2boots) %s, %d bytes"
          % (OUT, w, h, dict(sorted(tsets.items())), stypes, os.path.getsize(OUT)))

    outlier = [c for c in boots_cells if c["def_solid"] == 0]
    boots_out = {
        "_meta": {
            "source": "game/ow_tile_data/OverworldData01.txt (dg_ChangeTiles_Boots)",
            "gml": "Overworld_init_data_1.gml:757-772 (build); "
                   "Overworld_tile_change_2a.gml (apply: dg_solid<-0, dg_tsrc<-$0580); "
                   "callers Item_update_1.gml:50 + g_Room_Start.gml:623; "
                   "BTI sparkle consumer Overworld_Step.gml:699-799 + "
                   "Overworld_Create.gml:749-790",
            "note": "410 members sit on solid deep water $0580 (walk type 2); "
                    "outlier $8996 is walkable land $0408 the event repaints "
                    "as water (stays walk type 0).",
        },
        "count": len(boots_cells),
        "cells": boots_cells,
    }
    with open(OUT_BOOTS, "w") as f:
        json.dump(boots_out, f, indent=1)
        f.write("\n")
    print("wrote %s : %d boots cells (%d solid-water members -> type 2, %d "
          "already-walkable outlier(s): %s)"
          % (OUT_BOOTS, len(boots_cells), len(boots_cells) - len(outlier),
             len(outlier), ", ".join("$" + c["hex"] for c in outlier)))


if __name__ == "__main__":
    main()

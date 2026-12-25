"""Extract the HAMMER overworld data (boulders, hidden town/house reveals, the
Boulder Circle) plus the OW FALL-SCENE cells from the GM overworld data blob.

HAMMER (Overworld_Step.gml:117-269): while standing still, a fresh Jump press
with `f.items & ITM_HAMM` ($40, gmx:16163) hammers the FACED tile (pc cell +
pc_dir sign). Effect is INSTANT (no swing pose, Overworld_udp.gml:34 keeps the
walk sheet) — dk_BlockBreak + Overworld_tile_change_1a (dg_tsrc <- tsrc,
dg_solid <- 0; the *solid arg defaults 0, tile_change_1a:18-22). Ladder in
checked order:
  a) owrc == dm[MK_OWRC_TWN_NEWK1] ("_OWRC_New_Kasuto01", gmx:16857) && !_Open
     -> _Open=1, tile -> (4<<8)|TSRC_TOWN08 = $0472 (gmx:16826), BlockBreak +
     Fanfare.                                        (Overworld_Step:144-161)
  b) dm["_Forest_Hammer"+hex(owrc)] exists -> switch on the numeric tail:
     case $0101: if !_Open -> _Open=1, tile -> (4<<8)|TSRC_HOUSE04 = $04EF
     (TSRC_HOUSE01 $EC + 3, gmx:16827-16830), "_Secret" + BlockBreak.
     default: tile -> $0420 grass + BlockBreak.      (Overworld_Step:162-188)
  c) tsrc low byte == TSRC_TREE01 $30 EXACTLY (gmx:16808; NOT $31-$33)
     -> tile -> (4<<8)|TSRC_GRAS01 = $0420 (gmx:16796) + BlockBreak.
                                                      (Overworld_Step:189-195)
  d) tsrc low byte in [TSRC_BOUL01 .. +7] = [$60..$67] (gmx:16820)
     -> tile -> dm[hex(owrc)+"_TSRC_Under_Boulder"] else default
     (4<<8)|TSRC_PATH03 = $04D5 (gmx:16833) + BlockBreak.
                                                      (Overworld_Step:196-217)
  e) Boulder-Circle bookkeeping inside (d): break order appended
     (list-index+1 into dl_BoulderCircle_OWRC, authored compass order
     N,NE,E,SE,S,SW,W,NW); at EXACTLY 8 breaks compared to the save-shuffled
     f.dm_quests _Boulder_Circle_OrderNN (new_quest_init_puzzles.gml:20-52);
     on match _Complete=1 (SAVED) + centre swaps to
     BoulderCircle_center_TSRC = (4<<8)|TSRC_HOLE01 = $04C8 (gmx:16837;
     Overworld_Create.gml:308-312) walkable + "_Secret".
                                                      (Overworld_Step:219-267)
     Centre owrc = NORTH owrc + $0300 (Overworld_init_data_1.gml:1191; baked
     $C13E, Overworld_init_data_2.gml:2784-2792). Circle boulders + broke
     order re-arm on EVERY overworld entry (g_Room_Start.gml:734-765); the
     centre hole re-applies each OW entry while _Complete (the one PERSISTENT
     hammer effect). All other swaps + _Open flags reset on town/palace
     transit (g_Room_Start.gml:605-649).

FALL CELLS (OW side of the fall scenes): global.OVERWORLD.dm
`<HHHH>_CutScene` names a cut-scene consumed by qual_fall_scene()/
get_fall_scene_type() (qual_fall_scene.gml:5, get_fall_scene_type.gml:6-12)
when LEAVING the overworld through that cell (encounter entries never fall).
'_Fall_04' resolves through g.dm_cut_scene to FallScene_BIT_DOWN $040000 >>
FallScene_BITS_SHIFT $10 -> direction 4 = DOWN (g_Create.gml:2301-2330).
Census: 249 _CutScene keys, 7 non-zero, ALL '_Fall_04'. Presentation:
FallScene_DURATION1 = $6D = 109 frames (g_Create.gml:3582).

SOURCE: game/ow_tile_data/OverworldData01.txt — dg_boulders (18x4 grid blob:
[owrc, state=1, under_tsrc, 0]) + the `_Map0` dm keys. Template:
extract_ow_flute.py (same `_Map0` walk, same grid decoder).

Output: godot/data/ow_hammer.json (deterministic, re-runnable, idempotent).
"""
import json
import struct
import os

HERE = os.path.dirname(__file__)
GAME = os.path.join(HERE, "..", "game", "ow_tile_data", "OverworldData01.txt")
OUT = os.path.join(HERE, "..", "godot", "data", "ow_hammer.json")

# --- GM constants (citations in the module docstring) ---
TILESET1_TS_IDX = 4
TSRC_TOWN08 = 0x72        # gmx:16826 — New Kasuto reveal
TSRC_HOUSE04 = 0xEF       # gmx:16827-16830 ($EC+3) — hidden house reveal
TSRC_GRAS01 = 0x20        # gmx:16796 — forest smash
TSRC_TREE01 = 0x30        # gmx:16808 — the ONLY hammerable tree tile
TSRC_BOUL01 = 0x60        # gmx:16820 — boulders $60..$67
TSRC_PATH03 = 0xD5        # gmx:16833 — boulder default under-tile
TSRC_HOLE01 = 0xC8        # gmx:16837 — circle centre hole
FALL_DIR = {"_Fall_01": 1, "_Fall_02": 2, "_Fall_04": 4, "_Fall_08": 8}


def _hex4(owrc: int) -> str:
    return format(owrc & 0xFFFF, "04X")


def _pack(tsrc: int) -> dict:
    return {"tsrc": tsrc, "tile": tsrc & 0xFF, "tset": (tsrc >> 8) & 0xFF}


def _decode_grid(blob: bytes):
    """ds_grid_write blob -> (w, h, flat column-major list); honours the
    per-cell double/int64 tag (same decoder as extract_ow_tsrc.py)."""
    _, w, h = struct.unpack_from("<III", blob, 0)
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
    dm = json.loads(top["_Map0"])

    # ---- dg_boulders: 18 x 4 [owrc, state, under_tsrc, 0] ------------------
    bw, bh, bg = _decode_grid(bytes.fromhex(top["dg_boulders"]))
    assert bh == 4, (bw, bh)
    boulders = []
    for i in range(bw):
        owrc = bg[i * bh + 0]
        rec = {"owrc": owrc, "hex": _hex4(owrc),
               "clm": owrc & 0xFF, "row": (owrc >> 8) & 0xFF,
               "state": bg[i * bh + 1]}   # written 1 at bake, never read back
        rec.update({"under_" + k: v for k, v in _pack(bg[i * bh + 2]).items()})
        # cross-check the dm mirror key (_TSRC_Under_Boulder)
        mirror = dm.get(_hex4(owrc) + "_TSRC_Under_Boulder")
        assert mirror is not None and int(round(float(mirror))) == bg[i * bh + 2], \
            (rec["hex"], mirror, bg[i * bh + 2])
        boulders.append(rec)

    # ---- Boulder Circle: 8 compass owrcs + centre --------------------------
    circle = []
    for i in range(8):
        key = "_OWRC_Boulder_Circle_%02X" % (i + 1)
        circle.append(int(dm[key]))
    center = circle[0] + 0x0300           # init_data_1:1191 (baked $C13E)
    circle_out = {
        "owrcs": circle,                   # compass order N,NE,E,SE,S,SW,W,NW
        "center_owrc": center, "center_hex": _hex4(center),
        "center_clm": center & 0xFF, "center_row": (center >> 8) & 0xFF,
    }
    circle_out.update({"center_" + k: v
                       for k, v in _pack((TILESET1_TS_IDX << 8) | TSRC_HOLE01).items()})

    # ---- New Kasuto marker --------------------------------------------------
    nk_owrc = int(dm["_OWRC_New_Kasuto01"])
    nkh = _hex4(nk_owrc)
    new_kasuto = {
        "owrc": nk_owrc, "hex": nkh,
        "clm": nk_owrc & 0xFF, "row": (nk_owrc >> 8) & 0xFF,
        "room": dm.get(nkh + "_RmName", ""),
        "open_default": int(round(float(dm.get(nkh + "_Open_Default", 0)))),
    }
    new_kasuto.update({"town_" + k: v
                       for k, v in _pack((TILESET1_TS_IDX << 8) | TSRC_TOWN08).items()})

    # ---- Forest-Hammer cells (per-cell "_Forest_Hammer<HHHH>" keys) --------
    forest = []
    for k, v in dm.items():
        if not (k.startswith("_Forest_Hammer") and len(k) == len("_Forest_Hammer") + 4):
            continue
        owrc = int(k[-4:], 16)
        h4 = _hex4(owrc)
        value = int(str(v).rsplit("_", 1)[-1], 16)   # "_Forest_Hammer_0101" -> $0101
        rec = {"owrc": owrc, "hex": h4, "clm": owrc & 0xFF,
               "row": (owrc >> 8) & 0xFF, "value": value,
               "room": dm.get(h4 + "_RmName", ""),
               "open_default": int(round(float(dm.get(h4 + "_Open_Default", 0))))}
        rec.update({"house_" + k2: v2
                    for k2, v2 in _pack((TILESET1_TS_IDX << 8) | TSRC_HOUSE04).items()})
        forest.append(rec)
    forest.sort(key=lambda r: r["owrc"])

    # ---- the boulder on the pass at Rauru (g_Room_Start.gml:476-500) ---------
    rp = int(dm["_RauruPass_OWRC"])

    # ---- OW fall-scene cells (_CutScene != '0') -----------------------------
    falls = []
    for k, v in dm.items():
        if not k.endswith("_CutScene") or v == "0":
            continue
        owrc = int(k[:4], 16)
        h4 = _hex4(owrc)
        falls.append({"owrc": owrc, "hex": h4, "clm": owrc & 0xFF,
                      "row": (owrc >> 8) & 0xFF, "cutscene": v,
                      "dir": FALL_DIR[v], "room": dm.get(h4 + "_RmName", "")})
    falls.sort(key=lambda r: r["owrc"])

    out = {
        "_meta": {
            "source": "game/ow_tile_data/OverworldData01.txt (dg_boulders + _Map0)",
            "gml": "Overworld_Step.gml:117-269 (hammer ladder), "
                   "g_Room_Start.gml:605-649 (transit reset) + :734-765 "
                   "(circle re-arm), new_quest_init_puzzles.gml:20-52 "
                   "(save-shuffled order), qual_fall_scene.gml + "
                   "get_fall_scene_type.gml + g_Create.gml:2301-2330 (falls)",
            "boulder_default_under": {"tile": TSRC_PATH03, "tset": TILESET1_TS_IDX},
            "grass_tile": TSRC_GRAS01, "tree_tile": TSRC_TREE01,
            "boulder_lo": TSRC_BOUL01, "boulder_hi": TSRC_BOUL01 + 7,
        },
        "new_kasuto": new_kasuto,
        "forest_hammer": forest,
        "boulders": boulders,
        "circle": circle_out,
        "fall_cells": falls,
        "rauru_pass": [rp & 0xFF, (rp >> 8) & 0xFF],
    }
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    with open(OUT, "w") as f:
        json.dump(out, f, indent=1)
        f.write("\n")
    print("wrote %s : %d boulders, circle centre $%s, new-kasuto $%s -> %s, "
          "%d forest-hammer cell(s), %d fall cell(s)"
          % (os.path.relpath(OUT), len(boulders), circle_out["center_hex"],
             new_kasuto["hex"], new_kasuto["room"], len(forest), len(falls)))
    for b in boulders:
        print("  boulder $%s (clm=%3d,row=%3d) under=$%04X" %
              (b["hex"], b["clm"], b["row"], b["under_tsrc"]))
    for r in falls:
        print("  fall $%s (clm=%3d,row=%3d) %s dir=%d -> %s" %
              (r["hex"], r["clm"], r["row"], r["cutscene"], r["dir"], r["room"]))


if __name__ == "__main__":
    main()

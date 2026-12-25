"""Extract the plain-flute overworld data (River-Devil banish cells +
Three-Eye-Rock palace reveal) from the GM overworld data blob.

The flute (Attack button, standing still, on the overworld) plays a tune and at
its end does exactly ONE of:
  1. River-Devil banish -- if the FACED cell is an active River-Devil cell, swap
     it to the under-tile (or a path/bridge fallback) + fanfare, permanently
     (session, not saved). `Overworld_Step.gml:503-545`.
  2. Three-Eye-Rock reveal -- if the cell TWO rows SOUTH is MK_OWRC_PAL_THRE1 and
     not yet Open, swap that cell to the palace tile + mark Open + fanfare.
     `Overworld_Step.gml:546-573`.

SOURCE: game/ow_tile_data/OverworldData01.txt -- the baked GM `dm` overworld map
(json_encode of `_dm_save_data`; the map itself is the nested string under key
`_Map0`, see Overworld_init_data_1.gml:1771-1776). The flute keys are authored by
Overworld_init_data_1.gml (Monster object layer -> River_Devil state/under/index;
line 877-880, 945-953) and the MK_OWRC_PAL_THRE1 map key (Overworld_init_data.gml:57).

GM key formats (verbatim from the parsed dm):
  _OWRC_River_Devil<II>              = owrc           (STR_OWRC+STR_River_Devil+"01"; MK_OWRC_RDVL1, gmx:16860)
  <HHHH>_River_Devil_State          = 1              (hex_str(owrc,4)+STR_River_Devil+STR_State)
  <HHHH>_River_Devil                = index value    (str_hex("01")=1; picks path vs bridge)
  <HHHH>_TSRC_Under_River_Devil     = under-tile tsrc (BG default beneath the monster tile)
  _OWRC_Three_Eye_Rock_Palace01     = owrc           (MK_OWRC_PAL_THRE1, gmx:16847)
  <HHHH>_Open                       = 0/1            palace-open latch
  <HHHH>_RmName                     = "_PalcF_00"    the palace room

CONSTANTS (ZALiA.project.gmx constants block, verbatim):
  TILESET1_TS_IDX = 4   (Overworld_Create.gml:57,60 = ds_list index of ts_Overworld_1;
                         extract_ow_tsrc convention: 4 = static land, 5 = animated water)
  TSRC_PATH02  = $D4    (gmx:16832)                 river-devil default banish (no under-tile)
  TSRC_BRDG1B  = $B3    (gmx:16835-16836; TSRC_BRDG1A $B2 + 1)  banish when River_Devil==1
  TSRC_PALA02  = $90    (gmx:16823); palace reveal = TSRC_PALA02+1 = $91   (Overworld_Step.gml:562)

Output: godot/data/ow_flute.json   (deterministic, re-runnable, idempotent).
"""
import json
import os

HERE = os.path.dirname(__file__)
GAME = os.path.join(HERE, "..", "game", "ow_tile_data", "OverworldData01.txt")
OUT = os.path.join(HERE, "..", "godot", "data", "ow_flute.json")

# --- GM constants (see module docstring for citations) ---
TILESET1_TS_IDX = 4
TSRC_PATH02 = 0xD4
TSRC_BRDG1B = 0xB3
TSRC_PALA02 = 0x90
TSRC_PALACE_REVEAL = TSRC_PALA02 + 1        # $91  Overworld_Step.gml:562

STR_OWRC = "_OWRC"
STR_RIVER_DEVIL = "_River_Devil"
STR_THREE = "_Three_Eye_Rock_Palace"        # STR_Three_Eye_Rock_Palace, gmx:16536


def _hex4(owrc: int) -> str:
    """GM hex_str(owrc, 4): upper-case, zero-padded to 4 (Overworld_init_data_1:506)."""
    return format(owrc & 0xFFFF, "04X")


def _pack(tsrc: int) -> dict:
    """Split a GM tsrc code into the port's [tile, tileset] pair (extract_ow_tsrc)."""
    return {"tsrc": tsrc, "tile": tsrc & 0xFF, "tset": (tsrc >> 8) & 0xFF}


def main() -> None:
    top = json.loads(open(GAME, encoding="utf-8-sig").read())
    dm = json.loads(top["_Map0"])

    # ---- River-Devil cells: scan the indexed _OWRC_River_Devil<II> list ----
    rivers = []
    for i in range(1, 256):                 # GM authors "01".."FF"; only 01 present
        idx = "%02X" % i
        key = STR_OWRC + STR_RIVER_DEVIL + idx
        if key not in dm:
            continue
        owrc = int(dm[key])
        h = _hex4(owrc)
        state = int(round(float(dm.get(h + "_River_Devil_State", 0))))
        rd_val = int(round(float(dm.get(h + STR_RIVER_DEVIL, 0))))
        under = dm.get(h + "_TSRC_Under_River_Devil")
        # Overworld_Step.gml:527-535 -- prefer the under-tile; else path/bridge by value.
        if under is not None:
            banish_tsrc = int(round(float(under)))
            under_present = True
        else:
            low = TSRC_BRDG1B if rd_val == 1 else TSRC_PATH02
            banish_tsrc = (TILESET1_TS_IDX << 8) | low
            under_present = False
        rec = {"owrc": owrc, "hex": h, "clm": owrc & 0xFF, "row": (owrc >> 8) & 0xFF,
               "index": idx, "state": state, "rd_value": rd_val,
               "under_present": under_present}
        rec.update({"banish_" + k: v for k, v in _pack(banish_tsrc).items()})
        # fallbacks (used only if a future cell lacks an under-tile)
        rec["fallback_path_tsrc"] = (TILESET1_TS_IDX << 8) | TSRC_PATH02
        rec["fallback_bridge_tsrc"] = (TILESET1_TS_IDX << 8) | TSRC_BRDG1B
        rivers.append(rec)
    rivers.sort(key=lambda r: r["owrc"])

    # ---- Three-Eye-Rock palace (MK_OWRC_PAL_THRE1 = "..01") ----
    thre_key = STR_OWRC + STR_THREE + "01"
    three_eye = None
    if thre_key in dm:
        owrc = int(dm[thre_key])
        h = _hex4(owrc)
        palace_tsrc = (TILESET1_TS_IDX << 8) | TSRC_PALACE_REVEAL
        three_eye = {
            "owrc": owrc, "hex": h, "clm": owrc & 0xFF, "row": (owrc >> 8) & 0xFF,
            "open": int(round(float(dm.get(h + "_Open", 0)))),
            "room": dm.get(h + "_RmName", ""),
            # the player triggers the reveal standing 2 rows NORTH (Overworld_Step:549-550)
            "trigger_clm": owrc & 0xFF, "trigger_row": ((owrc >> 8) & 0xFF) - 2,
        }
        three_eye.update({"palace_" + k: v for k, v in _pack(palace_tsrc).items()})

    out = {
        "_meta": {
            "source": "game/ow_tile_data/OverworldData01.txt (_Map0)",
            "gml": "Overworld_Step.gml:503-573 (effects), :271-335 (trigger)",
            "tileset1_ts_idx": TILESET1_TS_IDX,
            "note": "session-persistent, NOT saved (GM: no save keys for these).",
        },
        "river_devils": rivers,
        "three_eye": three_eye,
    }
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    with open(OUT, "w") as f:
        json.dump(out, f, indent=1)
        f.write("\n")
    print("wrote %s : %d river-devil cell(s), three_eye=%s"
          % (os.path.relpath(OUT), len(rivers), "yes" if three_eye else "no"))
    for r in rivers:
        print("  river-devil owrc=0x%04X (clm=%d,row=%d) state=%d value=%d "
              "-> banish tile=$%02X tset=%d (under=%s)"
              % (r["owrc"], r["clm"], r["row"], r["state"], r["rd_value"],
                 r["banish_tile"], r["banish_tset"], r["under_present"]))
    if three_eye:
        print("  three-eye owrc=0x%04X (clm=%d,row=%d) open=%d room=%s "
              "-> palace tile=$%02X tset=%d; trigger from (clm=%d,row=%d)"
              % (three_eye["owrc"], three_eye["clm"], three_eye["row"],
                 three_eye["open"], three_eye["room"], three_eye["palace_tile"],
                 three_eye["palace_tset"], three_eye["trigger_clm"],
                 three_eye["trigger_row"]))


if __name__ == "__main__":
    main()

"""Bake the Halloween data files (HALLOWEEN_THEME_PLAN H3/H6):

  godot/data/starsky.json  — the dg_StarSky_data table (g_Create.gml:873-1088:
      72 stars x [color-seq idx, x, y] on a 256x256 tile) + the 4-color
      twinkle sequence (p.dg_color_seq COLUMN 1 rows 0-3, p_init.gml:661-665:
      GRY3/BLU4/BLU2/WHT1 — the surface bake reads
      dg_color_seq[1][(star_idx + surface_i) % 4], g_Draw.gml:7-23).
  godot/data/halloween_palettes.json — the p_Room_Start.gml:184-271 per-town
      BGR re-skin ramps: 4 slices x 4 colors = the BGR1..BGR4 layer palettes,
      per town + the shared _House variant. GM colors are $BBGGRR ints in
      p_init.gml — converted to #RRGGBB here. (The _mob_pal ramp is a
      recorded DEFER — see DEFERRED.md.)
"""
import json
import os
import re

BASE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CODE = os.path.join(BASE, "extracted", "code")


def gm_colors():
    """Every `C_XXX = <int>;` in p_init.gml -> '#RRGGBB' (GM ints are BGR)."""
    cols = {}
    for line in open(os.path.join(CODE, "gml_Script_p_init.gml"), encoding="utf-8"):
        m = re.match(r"(C_\w+) = (\d+);", line.strip())
        if m:
            v = int(m.group(2))
            cols[m.group(1)] = "#%02X%02X%02X" % (v & 255, (v >> 8) & 255, (v >> 16) & 255)
    return cols


def starsky():
    src = open(os.path.join(CODE, "gml_Script_g_Create.gml"), encoding="utf-8").read()
    block = src[src.find("dg_StarSky_data = ds_grid_create"):src.find("StarSky_dl_surfaces")]
    sets = re.findall(r"ds_grid_set\(dg_StarSky_data, _dg_w, (\d), (\d+)\);", block)
    stars = []
    cur = {}
    for row, val in sets:
        cur[int(row)] = int(val)
        if len(cur) == 3:
            stars.append([cur[0], cur[1], cur[2]])   # [seq idx, x, y]
            cur = {}
    assert len(stars) * 3 == len(sets), (len(stars), len(sets))
    return stars


def town_ramps(cols):
    src = open(os.path.join(CODE, "gml_Script_p_Room_Start.gml"), encoding="utf-8").read()
    block = src[src.find("if (global.Halloween1_enabled && g.room_type"):]
    block = block[:block.find("if (_pal != 0)")]
    ramps = {}
    cur_key = None
    house_done = False
    for line in block.splitlines():
        line = line.strip()
        m = re.match(r'case "(_\w+)":', line)
        if m:
            cur_key = m.group(1)
            ramps[cur_key] = []
            continue
        if "_Town\" + \"_House\"" in line or '"_Town" + "_House"' in line:
            cur_key = "_House"
            ramps[cur_key] = []
            continue
        m = re.match(r"_pal \+?= build_pal\((C_\w+), (C_\w+), (C_\w+), (C_\w+),", line)
        if m and cur_key is not None:
            ramps[cur_key].append([cols[m.group(i)] for i in range(1, 5)])
    return {k: v for k, v in ramps.items() if len(v) == 4}


def main():
    cols = gm_colors()
    stars = starsky()
    seq = [cols["C_GRY3"], cols["C_BLU4"], cols["C_BLU2"], cols["C_WHT1"]]
    json.dump({"stars": stars, "seq": seq},
        open(os.path.join(BASE, "godot", "data", "starsky.json"), "w"), indent=1)
    print("stars:", len(stars), "seq:", seq)
    ramps = town_ramps(cols)
    json.dump(ramps,
        open(os.path.join(BASE, "godot", "data", "halloween_palettes.json"), "w"), indent=1)
    print("ramps:", sorted(ramps.keys()))


if __name__ == "__main__":
    main()

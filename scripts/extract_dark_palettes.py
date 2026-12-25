"""Extract the dark-room + PC palette constants -> godot/data/dark_palettes.json.

Source: gml_Script_p_init.gml (all structure read + cited 2026-07-05,
LIGHTING_DARK_ROOMS_PLAN §4a):
- C_* colour ints (GM BGR order) and `build_pal(W,R,B,G,Y,M,K,C)` leaves
  (-1 = C_*0 default; -2 = second-bank remap Y<-Warg M<-Rarg K<-Barg C<-Garg).
- Dark room palettes dg_pal_rm_dark (p_init:894-918): columns CAV1/DGN1/DGN2,
  row 0 (brightness 0) = _RM_PAL_00/10/12 (mobs = _MOB00 black silhouettes),
  row 1 (brightness 1) = _RM_PAL_01/11/13 (mobs = _MOB01-04 dim colours).
  Only the BGR x4 + MOB x4 slices differ per class; the fixed head PAL_SET3
  carries the dark PC (PAL_PC_7).
- PC palettes (p_init:753-762): PC1 lit PAL_PC_1 (skin-replaced at runtime),
  PC2 = SHIELD red tunic, PC3 = shield+ring, PAL_PC_7 = dark PC.
The rooms' dark classes (set_rm_data "_Dark<idx>") are in spawns.json, extract_spawns.py.
"""
import json
import os
import re

BASE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CODE = os.path.join(BASE, "extracted", "code")

ORDER = "WRBGYMKC"


def bgr_hex(v):
    # GM colour ints are $BBGGRR; emit #RRGGBB
    return "#%02X%02X%02X" % (v & 255, (v >> 8) & 255, (v >> 16) & 255)


def main():
    src = open(os.path.join(CODE, "gml_Script_p_init.gml"), encoding="utf-8").read()
    consts = {}
    for m in re.finditer(r"^(?:var )?(C_[A-Z0-9_]+) = (\d+);", src, re.M):
        consts[m.group(1)] = int(m.group(2))
    # aliases (C_SWDH = C_WHT1; p_init:610)
    for m in re.finditer(r"^(?:var )?(C_[A-Z0-9_]+) = (C_[A-Z0-9_]+);", src, re.M):
        if m.group(2) in consts:
            consts[m.group(1)] = consts[m.group(2)]
    defaults = [consts.get("C_%s0" % c) for c in
                ("WHT", "RED", "BLU", "GRN", "YLW", "MGN", "BLK", "CYN")]

    def build_pal(args):
        vals = []
        for i in range(8):
            a = args[i] if i < len(args) else -1
            if isinstance(a, str):
                a = consts[a]
            vals.append(a)
        out = []
        for i in range(8):
            v = vals[i]
            if v == -1:
                v = defaults[i]
            if v == -2:
                # second bank mirrors the first four ARGS (build_pal.gml:78-100)
                src_i = i - 4
                v = vals[src_i]
                if v == -1 or v is None:
                    v = defaults[src_i]
            out.append(bgr_hex(v))
        return out

    pals = {}
    for m in re.finditer(r"^(?:var )?(PAL_[A-Z0-9_]+|_MOB0\d|_BGR0[0-9A-F]) = build_pal\(([^;]+)\);", src, re.M):
        raw = [a.strip() for a in m.group(2).split(",")]
        args = []
        ok = True
        for a in raw:
            if re.fullmatch(r"-?\d+", a):
                args.append(int(a))
            elif a in consts:
                args.append(a)
            else:
                ok = False   # ds_list refs etc. (PAL_BASE) — not needed here
                break
        if ok:
            pals[m.group(1)] = build_pal(args)

    need = ["PAL_PC_1", "PAL_PC_2", "PAL_PC_3", "PAL_PC_7", "PAL_PC_A", "PAL_PC_B",
            "_MOB00", "_MOB01", "_MOB02", "_MOB03", "_MOB04",
            "_BGR00", "_BGR01", "_BGR02", "_BGR04", "_BGR07", "_BGR08",
            "_BGR09", "_BGR0A", "_BGR0B"]
    missing = [n for n in need if n not in pals]
    if missing:
        raise SystemExit("unresolved palettes: %s" % missing)

    grp2 = [pals["_MOB00"]] * 4
    grp3 = [pals["_MOB0%d" % i] for i in (1, 2, 3, 4)]
    classes = {
        # class idx (dm_rm _DarkRoom) -> brightness -> {bgr x4, mob x4}
        "0": {"0": {"bgr": [pals[x] for x in ("_BGR01", "_BGR01", "_BGR0B", "_BGR02")], "mob": grp2},
              "1": {"bgr": [pals[x] for x in ("_BGR09", "_BGR09", "_BGR0B", "_BGR02")], "mob": grp3}},
        "1": {"0": {"bgr": [pals[x] for x in ("_BGR04", "_BGR02", "_BGR0B", "_BGR02")], "mob": grp2},
              "1": {"bgr": [pals[x] for x in ("_BGR07", "_BGR08", "_BGR0B", "_BGR02")], "mob": grp3}},
        "2": {"0": {"bgr": [pals[x] for x in ("_BGR04", "_BGR02", "_BGR00", "_BGR02")], "mob": grp2},
              "1": {"bgr": [pals[x] for x in ("_BGR07", "_BGR08", "_BGR0A", "_BGR02")], "mob": grp3}},
    }

    out = {
        "pc": {"lit1": pals["PAL_PC_1"], "lit2": pals["PAL_PC_2"],
               "lit3": pals["PAL_PC_3"], "dark1": pals["PAL_PC_7"],
               "dark2": pals["PAL_PC_A"], "dark3": pals["PAL_PC_B"]},
        "mob_dark_b1": {"ORG": grp3[0], "RED": grp3[1], "BLU": grp3[2], "PUR": grp3[3]},
        "mob_dark_b0": {"ORG": grp2[0], "RED": grp2[1], "BLU": grp2[2], "PUR": grp2[3]},
        "classes": classes,
    }
    dst = os.path.join(BASE, "godot", "data", "dark_palettes.json")
    json.dump(out, open(dst, "w", encoding="utf-8"), indent=1)
    print("wrote", dst)


if __name__ == "__main__":
    main()

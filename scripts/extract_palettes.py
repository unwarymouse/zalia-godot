"""Extract ZALiA palette constants from decompiled p_init.gml -> godot/data/palettes.json.

Also sanity-decodes one map's palette table (v3 path) to eyeball colors.

GM colors are BGR ints: r = c & 255, g = (c >> 8) & 255, b = (c >> 16) & 255.
"""
import json
import os
import re

BASE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CODE = os.path.join(BASE, "extracted", "code")
OUT = os.path.join(BASE, "godot", "data", "palettes.json")


def gm_to_hex(c: int) -> str:
    return "#{:02X}{:02X}{:02X}".format(c & 255, (c >> 8) & 255, (c >> 16) & 255)


def main() -> None:
    src = open(os.path.join(CODE, "gml_Script_p_init.gml"), encoding="utf-8").read()

    # 1. C_* constants (first assignment wins; they're straight literals)
    consts = {}
    for m in re.finditer(r"^(C_[A-Z0-9_]+) = (\d+);", src, re.M):
        consts.setdefault(m.group(1), int(m.group(2)))
    print(f"constants: {len(consts)}")

    def val(tok: str) -> int:
        tok = tok.strip()
        if tok.isdigit():
            return int(tok)
        if tok in consts:
            return consts[tok]
        raise KeyError(tok)

    # 2. dl_COLOR (v3 master list): 256 x C_ERR0 then sequential ds_list_set(dl_COLOR, ++_a, X).
    # Each 16-color NES row has only 13-14 real colors; the GM jumps to the next
    # 16-boundary with `_a = (_a & 240) + 15` (leaving the forbidden-black slots
    # 0x0E/0x0F/... unset). MUST honour that jump or every color from 0x0E on is
    # shifted (+2/+4/+6 per row) -> e.g. NES 0x30 white resolves to peach.
    dl_color = [consts.get("C_ERR0", 0)] * 256
    a = -1
    sec = src[src.index("dl_COLOR = ds_list_create()"):src.index("global.dl_COLOR01")]
    for m in re.finditer(
            r"ds_list_set\(dl_COLOR, \+\+_a, ([A-Za-z0-9_]+)\)"
            r"|_a = \(_a & 240\) \+ 15|_a \+= (\d+)|_a = (\d+)", sec):
        if m.group(1):
            a += 1
            dl_color[a] = val(m.group(1))
        elif m.group(0).startswith("_a = (_a & 240)"):
            a = (a & 240) + 15          # snap to top of the current 16-block
        elif m.group(2):
            a += int(m.group(2))
        elif m.group(3):
            a = int(m.group(3))
    print(f"dl_COLOR filled through index {a}")

    # 3. dl_COLOR01 (v4 master grid, 10 columns)
    dl_color01 = []
    for m in re.finditer(r"ds_list_add\(global\.dl_COLOR01, ([A-Za-z0-9_]+)\);", src):
        dl_color01.append(val(m.group(1)))
    print(f"dl_COLOR01: {len(dl_color01)} entries ({len(dl_color01)/10:.1f} rows of 10)")

    base_order = "WRBGYMKC"
    base_names = ["C_WHT0", "C_RED0", "C_BLU0", "C_GRN0", "C_YLW0", "C_MGN0", "C_BLK0", "C_CYN0"]
    out = {
        "base_order": base_order,
        "base_colors": [gm_to_hex(consts[n]) for n in base_names],
        "slot_default_black": gm_to_hex(consts["C_BLK1"]),
        "bgr_count": 4,
        "colors_per_palette": 8,
        "colorgrid_clms": 10,
        "dl_COLOR": [gm_to_hex(c) for c in dl_color],
        "dl_COLOR01": [gm_to_hex(c) for c in dl_color01],
        # v3 numeric PERMUT_NN -> order string (scene_enter_add_tiles, after _permut--)
        "permut_v3": {"2": "WBRGYKMC", "3": "RWBGMYKC", "4": "RBWGMKYC",
                      "5": "BWRGKYMC", "6": "BRWGKMYC"},
        # PAL_MOB_SET1 (field) / SET2 (dungeon), slots [W, R, B, G] (p_init:767+)
        "mob_field": {
            "ORG": [gm_to_hex(consts[c]) for c in ("C_WHT1", "C_ORG2", "C_RED3", "C_BLK1")],
            "RED": [gm_to_hex(consts[c]) for c in ("C_WHT1", "C_RED3", "C_BLK1", "C_BLK1")],
            "BLU": [gm_to_hex(consts[c]) for c in ("C_WHT1", "C_CYN2", "C_CYN4", "C_BLK1")],
            "PUR": [gm_to_hex(consts[c]) for c in ("C_WHT1", "C_PUR3", "C_BLK1", "C_BLK1")],
        },
        "mob_dungeon": {
            "ORG": [gm_to_hex(consts[c]) for c in ("C_WHT1", "C_ORG2", "C_RED3", "C_BLK1")],
            "RED": [gm_to_hex(consts[c]) for c in ("C_WHT1", "C_RED3", "C_ORG4", "C_BLK1")],
            "BLU": [gm_to_hex(consts[c]) for c in ("C_WHT1", "C_BLU2", "C_BLU4", "C_BLK1")],
            "PUR": [gm_to_hex(consts[c]) for c in ("C_WHT1", "C_PUR3", "C_BLK1", "C_BLK1")],
        },
        # PAL_NPC_SET1 (p_init.gml:776-786): _TownA_ rooms load THIS into the
        # mob palette slots (p_Room_Start.gml:135-137) — flesh C_RED1 W-slot;
        # ORG = PAL_MOB_ORG1 unchanged; BLU = full violet (C_VLT3).
        "mob_town": {
            "ORG": [gm_to_hex(consts[c]) for c in ("C_WHT1", "C_ORG2", "C_RED3", "C_BLK1")],
            "RED": [gm_to_hex(consts[c]) for c in ("C_RED1", "C_RED3", "C_BLK1", "C_BLK1")],
            "BLU": [gm_to_hex(consts[c]) for c in ("C_RED1", "C_VLT3", "C_BLK1", "C_BLK1")],
            "PUR": [gm_to_hex(consts[c]) for c in ("C_RED1", "C_PUR3", "C_BLK1", "C_BLK1")],
        },
        # Halloween town-mob ramp (p_Room_Start.gml:189-192): spliced over the
        # 4 rows at PI_MOB_ORG (= ORG/RED/BLU/PUR, p_init:183-192 order) in
        # Halloween rooms of the 8 towns (houses + outsides, except the
        # _Old_Kasuto outside which zeroes it, :255).
        "mob_halloween": {
            "ORG": [gm_to_hex(consts[c]) for c in ("C_VLT1", "C_VLT2", "C_YLW4", "C_BLK1")],
            "RED": [gm_to_hex(consts[c]) for c in ("C_VLT1", "C_ORG3", "C_BLK1", "C_BLK1")],
            "BLU": [gm_to_hex(consts[c]) for c in ("C_RED3", "C_ORG4", "C_BLK1", "C_BLK1")],
            "PUR": [gm_to_hex(consts[c]) for c in ("C_VLT1", "C_PNK3", "C_BLK1", "C_BLK1")],
        },
        # PC cucco palette rows (p_init.gml:763-766 authored, :997-1007
        # assembled): PI_CUCCO1..3 pick by tier `1 + sign(items & 8192) +
        # sign(spells_active & 1)` (update_Pallete_1a:62); PI_DISGUISE_CUCCO
        # = PAL_CUC5 — the row the disguise flip-book draws with.
        "pc_cucco": {
            "cucco1": [gm_to_hex(consts[c]) for c in ("C_WHT1", "C_ORG2", "C_GRN3", "C_BLK1")],
            "cucco2": [gm_to_hex(consts[c]) for c in ("C_WHT1", "C_ORG2", "C_RED3", "C_BLK1")],
            "cucco3": [gm_to_hex(consts[c]) for c in ("C_WHT1", "C_ORG2", "C_BLU3", "C_BLK1")],
            "disguise": [gm_to_hex(consts[c]) for c in ("C_WHT1", "C_RED3", "C_BLK1", "C_BLK1")],
        },
    }
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    json.dump(out, open(OUT, "w"), indent=1)
    print("wrote", OUT)

    # ---- sanity decode: EastA_014 palette table (data_system v3)
    jmap = json.load(open(os.path.join(BASE, "game", "rm_tile_data", "EastA", "EastA_014.json"),
                          encoding="utf-8-sig"))
    lay = next(L for L in jmap["layers"] if "palette" in L["name"])
    ver = 3
    for L in jmap["layers"]:
        if "tile_data_system" in L["name"] or "palette-v." in L["name"]:
            ver = int(L["name"].split("v.")[1][:2], 16)
    clms = jmap["width"]
    data = lay["data"]
    print(f"map palette layer='{lay['name']}' ver={ver}")
    for j in range(4):
        row = []
        for k in range(8):
            idx = clms * k + j + 1
            if ver < 4:
                idx += 1 + clms
            gid = int(data[idx])
            if gid != 0:
                tsrc = (abs((gid - 1) & 0x3FFFFFFF)) & 255
                if ver >= 4:
                    ci = (((tsrc >> 4) & 15) * 10) + (tsrc & 15)
                    col = gm_to_hex(dl_color01[ci]) if ci < len(dl_color01) else "#F0F"
                else:
                    col = gm_to_hex(dl_color[tsrc])
            elif base_order[k] == "G":
                col = out["slot_default_black"]
            else:
                col = out["base_colors"][k]
            row.append(col)
        print(f"  BGR{j+1}: " + " ".join(row))


if __name__ == "__main__":
    main()

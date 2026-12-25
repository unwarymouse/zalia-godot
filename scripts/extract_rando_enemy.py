#!/usr/bin/env python3
"""extract_rando_enemy.py — bake the enemy-randomizer data tables (task #203 R4c).

Sources (all in extracted/, the decompiled ground truth):
  - gml_Script_g_Create.gml:1957-2007    -> the 3 STATIC OBJVER pools
    (dl_RandoEnemy_OBJVER1 = the A1 base list + extras, OBJVER2, OBJVER3;
    `object_get_name(X)` of a decompiled identifier is the identifier itself)
  - gml_Script_Rando_init_enemy_data.gml -> the 75 RandoData_enemy(obj, ver,
    diff[, enigma, dripper]) rows; replicated bucket logic per
    gml_Script_RandoData_enemy.gml:15-55 (dedupe by `<OBJVER>_Difficulty`,
    per-tier indexed buckets, RandoEnemy_difficulty_MAX)
  - gml_Script_rm_data_init_*.gml        -> rooms whose set_rm_data(...) call
    carries the "_EnemyRandoOmit" extra (set_rm_data.gml:304-309 writes
    g.dm_rm[<room>_EnemyRandoOmit]); room = <area from filename> + hex2(rm_num)
  - gml_Script_GameObjectData_Create.gml -> data_go_prop1(object, _, SPRITE):
    dm_go_prop `<name>_Width/_Height` = the placement sprite's dims
    (data_go_prop1.gml:9-10), the enemy-swap resize inputs
    (g_Room_Start_1a:95-108)
  - extracted/meta/objects_order.txt / sprites.json -> index resolution

Output: godot/data/rando_enemies.json (deterministic; byte-identical reruns).
"""
import json
import os
import re
import sys

BASE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CODE = os.path.join(BASE, "extracted", "code")
META = os.path.join(BASE, "extracted", "meta")
OUT = os.path.join(BASE, "godot", "data", "rando_enemies.json")


def read(p):
    with open(p, encoding="utf-8") as f:
        return f.read()


def load_objects():
    idx2name = {}
    for line in open(os.path.join(META, "objects_order.txt"), encoding="utf-8"):
        parts = line.rstrip("\n").split("\t")
        if len(parts) == 2 and parts[0].isdigit():
            idx2name[int(parts[0])] = parts[1]
    return idx2name


def load_sprites():
    return json.load(open(os.path.join(META, "sprites.json"), encoding="utf-8"))


def hex2(n):
    """GM hex_str: uppercase hex padded to EVEN length (2 digits here)."""
    s = "%X" % n
    return s if len(s) % 2 == 0 else "0" + s


def parse_pools():
    """g_Create.gml pool lists. `object_get_name(Bot_A) + "01"` -> "Bot_A01"."""
    src = read(os.path.join(CODE, "gml_Script_g_Create.gml"))
    lists = {"dl_RandoEnemy_OBJVER_A1": [], "dl_RandoEnemy_OBJVER1": [],
             "dl_RandoEnemy_OBJVER2": [], "dl_RandoEnemy_OBJVER3": []}
    term = re.compile(r'object_get_name\((\w+)\)\s*\+\s*"([0-9A-F]{2})"')
    for m in re.finditer(r"ds_list_add\((dl_RandoEnemy_OBJVER\w*),\s*(.+?)\);", src):
        lst, args = m.group(1), m.group(2)
        if lst not in lists:
            continue
        for t in term.finditer(args):
            lists[lst].append(t.group(1) + t.group(2))
    if "ds_list_copy(dl_RandoEnemy_OBJVER1, dl_RandoEnemy_OBJVER_A1)" not in src:
        sys.exit("pool parse: the OBJVER1 = copy(A1) seed line is gone — re-read g_Create")
    pool1 = lists["dl_RandoEnemy_OBJVER_A1"] + lists["dl_RandoEnemy_OBJVER1"]
    return {"1": pool1, "2": lists["dl_RandoEnemy_OBJVER2"], "3": lists["dl_RandoEnemy_OBJVER3"]}


def parse_enemy_data(idx2name):
    """Rando_init_enemy_data rows -> the dm_RandoEnemy model (RandoData_enemy)."""
    src = read(os.path.join(CODE, "gml_Script_Rando_init_enemy_data.gml"))
    rows = []
    for m in re.finditer(r"RandoData_enemy\(([^)]+)\);", src):
        args = [int(a.strip()) for a in m.group(1).split(",")]
        while len(args) < 5:
            args.append(0)
        rows.append(args)
    # replicate RandoData_enemy.gml: 3 families (plain / ENIGMA / Dripper);
    # dedupe on the per-objver datakey; per-tier buckets keep authored order
    difficulty = {}
    tiers = {"plain": {}, "enigma": {}, "dripper": {}}
    seen = {"plain": set(), "enigma": set(), "dripper": set()}
    diff_max = 1
    for obj, ver, d, de, dd in rows:
        name = idx2name[obj]
        objver = name + hex2(ver)
        for fam, dv in (("plain", d), ("enigma", de), ("dripper", dd)):
            if fam != "plain" and not dv:
                continue
            if objver in seen[fam]:
                continue
            seen[fam].add(objver)
            if fam == "plain":
                difficulty[objver] = dv
            tiers[fam].setdefault(str(dv), []).append(
                {"obj": name, "ver": ver, "objver": objver})
            diff_max = max(diff_max, dv)
    return rows, difficulty, tiers, diff_max


# The `area` each omit-carrying rm_data file runs under (RoomData_Create.gml:
# 308 area_WA = "_WestA_" / :311 area_MI = "_MazIs_"; rm_data_init_West_A.gml:
# 21 `area = area_WA`, the MazIs pair inherits area from the A-chain). A NEW
# file carrying "_EnemyRandoOmit" fails loud so the map gets extended by hand.
OMIT_AREA_BY_FILE = {
    "gml_Script_rm_data_init_MazIs_A_1.gml": "_MazIs_",
    "gml_Script_rm_data_init_MazIs_A_2.gml": "_MazIs_",
    "gml_Script_rm_data_init_West_A.gml": "_WestA_",
}


def parse_omit_rooms():
    """rm_data_init files: rm_num = N; ... set_rm_data(area + hex_str(rm_num),
    ... "_EnemyRandoOmit") (set_rm_data.gml:304-309). Emit BOTH the GM
    padded-hex form and the port-canonical unpadded form."""
    out = set()
    for fn in sorted(os.listdir(CODE)):
        if not fn.startswith("gml_Script_rm_data_init_"):
            continue
        src = read(os.path.join(CODE, fn))
        if "_EnemyRandoOmit" not in src:
            continue
        if fn not in OMIT_AREA_BY_FILE:
            sys.exit(f"omit parse: NEW omit-carrying file {fn} — add its area "
                     "to OMIT_AREA_BY_FILE (read the file's `area =` source)")
        area = OMIT_AREA_BY_FILE[fn]
        rm_num = None
        for line in src.splitlines():
            mm = re.match(r"\s*rm_num = (\d+);", line)
            if mm:
                rm_num = int(mm.group(1))
                continue
            if "set_rm_data(" in line and '"_EnemyRandoOmit"' in line:
                if rm_num is None or "area + hex_str(rm_num)" not in line:
                    sys.exit(f"omit parse: unexpected set_rm_data shape in {fn}: {line.strip()}")
                out.add(area + hex2(rm_num))
                out.add(area + ("%X" % rm_num))     # port-canonical unpadded
    return sorted(out)


def parse_go_prop(idx2name, sprites):
    """GameObjectData_Create data_go_prop1 rows, both authored forms:
      1. `object = N;` ... `data_go_prop1(object, _, SPR);`
      2. `data_go_prop1(<N>, "Name", SPR);`   (direct literal index)"""
    src = read(os.path.join(CODE, "gml_Script_GameObjectData_Create.gml"))
    cur = None
    out = {}
    for line in src.splitlines():
        m = re.match(r"\s*object = (\d+);", line)
        if m:
            cur = int(m.group(1))
            continue
        m = re.match(r"\s*(?:o_name = )?data_go_prop1\((object|\d+),\s*[^,]+,\s*(\d+)\);", line)
        if m:
            if m.group(1) == "object":
                if cur is None:
                    sys.exit("go_prop parse: data_go_prop1 before any `object =`")
                oidx = cur
            else:
                oidx = int(m.group(1))
            spr = int(m.group(2))
            name = idx2name[oidx]
            out[name] = {"idx": oidx,
                         "w": int(sprites[spr]["Width"]),
                         "h": int(sprites[spr]["Height"])}
    return out


def main():
    idx2name = load_objects()
    sprites = load_sprites()
    pools = parse_pools()
    rows, difficulty, tiers, diff_max = parse_enemy_data(idx2name)
    omit = parse_omit_rooms()
    go_prop = parse_go_prop(idx2name, sprites)

    # ---- assertion battery (fail loud, never emit a half table) ----
    assert len(rows) == 75, f"RandoData_enemy rows: {len(rows)} != 75"
    assert diff_max == 4, f"RandoEnemy_difficulty_MAX {diff_max} != 4"
    assert len(pools["3"]) == 5, f"pool 3 (spawners) {len(pools['3'])} != 5"
    assert "TektA01" in pools["1"] and go_prop["TektA"]["idx"] == 90, \
        "TektA (the -16 resize object, g_Room_Start_1a:104) missing/misindexed"
    assert "Bot_A01" in pools["1"] and "BubbA01" in pools["2"], "pool spot-check"
    assert "_MazIs_40" in omit and "_WestA_" in "".join(omit), \
        "omit rooms: MazIs 64+ / WestA rows expected"
    for ov in difficulty:
        assert 1 <= difficulty[ov] <= 4, f"tier out of range: {ov}"
    # every pool objver must resolve go_prop sizes (the resize consumer)
    for pool in pools.values():
        for ov in pool:
            nm = ov[:-2]
            assert nm in go_prop, f"pool objver {ov}: no go_prop row for {nm}"

    data = {
        "_source": "extract_rando_enemy.py (task #203 R4c) — g_Create pools,"
                   " Rando_init_enemy_data tiers, rm_data _EnemyRandoOmit,"
                   " GameObjectData_Create placement sizes",
        "pools": pools,
        "difficulty": difficulty,
        "tiers": tiers["plain"],
        "enigma_tiers": tiers["enigma"],
        "dripper_tiers": tiers["dripper"],
        "difficulty_max": diff_max,
        "omit_rooms": omit,
        "go_prop": go_prop,
    }
    with open(OUT, "w", encoding="utf-8", newline="\n") as f:
        json.dump(data, f, indent=1, sort_keys=True)
        f.write("\n")
    print(f"rando_enemies.json: pools {len(pools['1'])}/{len(pools['2'])}/"
          f"{len(pools['3'])}, {len(difficulty)} tiered objvers, "
          f"{len(omit)} omit-room keys, {len(go_prop)} go_prop sizes")


if __name__ == "__main__":
    main()

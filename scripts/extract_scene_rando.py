#!/usr/bin/env python3
"""Extract the scene-rando GROUP registration (R5 S6 / plan S1 census) from
the rm_data_init area files into godot/data/scene_rando.json.

Offline twin of data_scene_rando.gml (261 lines), called 584x with `rm`
(RoomData_Create:944-987 order; Town files never call it):

  ELIGIBILITY (:3-142): `_Enc_Type` scenes are out (set_rm_data element
  "_Encounter<hex>"); each PRIO/PRXM spawn: dm_ITEM-typed objects are fine
  (every _CAN_HAVE_* item flag is hard-coded 1); other objects disqualify
  the scene when is_ancestor of 198 LockedDoor / 213 Pushable / 98 Kakusu /
  25 boss.

  GROUP ID (:143-206) = exit signature ("_Exits:" + per exit
  `_Exit<num>_Type<t>_Open<o>` over dl_exit_dirs [0,16,32,64,128] x j 0..15,
  break at the first missing num per dir) + "---" + path signature
  ("_Paths:" + each path's `_Conditions_ID` in authoring order;
  SceneRando_ItemPositioning_METHOD == 2 (g_Create:102, constant) drops an
  _Item path when that item's distinct-conditions list is exactly
  ["_None"]).  `_BRIGHTNESS_ID` (:207-226) is computed and NEVER used —
  dead code, not extracted.

Path rows come from data_path_conditions.gml (79 lines, ~2,100 calls):
`_Conditions_ID` = "_Path:" + _Exit<o2><dest> + "(" + conds "_&&_" join +
")"; dest = "_Exit" + the dest exit's 2-digit slot, or "_Item" +
hex_str(per-scene item ordinal) (data_spawn:152-154 counter, authoring
order).  Call args are always tracked locals (exit_name_* = data_exit
returns, _dk_spawn_item* = data_spawn returns) — verified corpus-wide.

Exit types/opens come from godot/data/spawns.json (the authored statics);
item objects from g_Create's dm_ITEM registrations; ancestry from
extracted/meta/objects.json (index == GM object id).
"""
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
CODE = ROOT / "extracted" / "code"
DATA = ROOT / "godot" / "data"

AREAS = {"area_WA": "_WestA_", "area_EA": "_EastA_", "area_DM": "_DthMt_",
         "area_MI": "_MazIs_", "area_PA": "_PalcA_", "area_PB": "_PalcB_",
         "area_PC": "_PalcC_", "area_PD": "_PalcD_", "area_PE": "_PalcE_",
         "area_PF": "_PalcF_", "area_PG": "_PalcG_", "area_PH": "_PalcH_",
         "area_PZ": "_PalcZ_", "area_TA": "_TownA_", "area_TB": "_TownB_",
         "area_OA": "_OvrwA_"}

EXIT_CONST = {}
for base, val in (("EXM", 0), ("EXR", 16), ("EXL", 32), ("EXD", 64), ("EXU", 128)):
    for i in range(8 if base == "EXM" else 5):
        EXIT_CONST[f"{base}{i}"] = val + i

# RoomData_Create:944-987 call order (Town files never register scenes)
FILES = ["West_A", "East_A", "DthMt_A", "MazIs_A", "MazIs_A_1", "MazIs_A_2",
         "Palc_A", "Palc_B", "Palc_C", "Palc_D", "Palc_E", "Palc_F",
         "Palc_G", "Palc_H"]

DISQ = (198, 213, 98, 25)     # LockedDoor / Pushable / Kakusu / boss ancestors
EXIT_DIRS = (0, 16, 32, 64, 128)   # g_Create:1192-1197 dl_exit_dirs


def hex_str(n):
    s = "%X" % n
    return ("0" + s) if len(s) & 1 else s


def item_obj_ids():
    """g_Create dm_ITEM registrations: `_obj = N;` ... `_Item_Type", "..."`."""
    src = (CODE / "gml_Script_g_Create.gml").read_text()
    ids = set()
    cur = None
    for line in src.splitlines():
        m = re.match(r"(?:var )?_obj = (\d+);", line.strip())
        if m:
            cur = int(m.group(1))
        elif '_Item" + "_Type"' in line and cur is not None:
            ids.add(cur)
    return ids


def ancestry(objects):
    name_to_id = {o["Name"]: i for i, o in enumerate(objects)}
    def is_anc(oid, anc):
        seen = 0
        while oid is not None and seen < 32:
            if oid == anc:
                return True
            par = objects[oid]["Parent"]
            oid = name_to_id.get(par) if par else None
            seen += 1
        return False
    return is_anc


def main():
    spawns = json.loads((DATA / "spawns.json").read_text())
    rooms_db = spawns["rooms"]
    objects = json.loads((ROOT / "extracted" / "meta" / "objects.json").read_text())
    is_anc = ancestry(objects)
    item_ids = item_obj_ids()
    if len(item_ids) < 30:
        sys.exit(f"dm_ITEM census too small: {len(item_ids)}")

    def resolve_room(area, rm_num):
        for key in (area + "%X" % rm_num, area + hex_str(rm_num)):
            if key in rooms_db:
                return key
        return None

    # ---- pass 1: line-scan the authoring context ----
    scene_order = []            # rm keys in set_rm_data order (per registration)
    scene = {}                  # rm -> {"enc":bool,"objs":[ids],"paths":[(name,conds)],
                                #        "items":{ordinal:[distinct conds]}}
    registered = []             # rms passed to data_scene_rando, call order
    # instance vars persist across the chained init scripts (GM `with` scope)
    area = None
    rm_num = None
    rm = None
    a_ctr = None
    locs = {}                   # ident -> ("EXIT", exit_name) | ("ITEM", rm, ordinal)
    for stem in FILES:
        src = (CODE / f"gml_Script_rm_data_init_{stem}.gml").read_text()
        for ln, raw in enumerate(src.splitlines(), 1):
            line = raw.strip()
            m = re.match(r"area = (area_\w+);", line)
            if m:
                area = AREAS[m.group(1)]
                continue
            m = re.match(r"rm_num = (\d+);", line)
            if m:
                rm_num = int(m.group(1))
                continue
            m = re.match(r"_a = (EX[MRLDU]\d);", line)
            if m:
                a_ctr = EXIT_CONST[m.group(1)]
                continue
            if re.match(r"_a = 0;", line):
                a_ctr = None
                continue
            if line.startswith("set_rm_data("):
                r = resolve_room(area, rm_num)
                if r is None:
                    sys.exit(f"{stem}:{ln}: room {area}{rm_num:X} not in spawns.json")
                rm = r
                if rm not in scene:
                    scene[rm] = {"enc": False, "objs": [], "paths": [],
                                 "items": {}, "item_cond": {}}
                    scene_order.append(rm)
                if re.search(r'"[^"]*_Encounter', line):
                    scene[rm]["enc"] = True    # set_rm_data.gml:277-284
                continue
            # data_exit — track name-captures AND keep the _a counter honest
            m = re.match(r"(?:var )?(\w+) = data_exit\((\w+)(\+\+)?,", line)
            m2 = re.match(r"data_exit\((\w+)(\+\+)?,", line) if m is None else None
            if m or m2:
                arg = m.group(2) if m else m2.group(1)
                inc = m.group(3) if m else m2.group(2)
                slot = None
                if inc:
                    if a_ctr is None:
                        sys.exit(f"{stem}:{ln}: _a++ without init")
                    slot = a_ctr
                    a_ctr += 1
                elif arg in EXIT_CONST:
                    slot = EXIT_CONST[arg]
                if m and slot is not None:
                    locs[m.group(1)] = ("EXIT", rm + "%02X" % slot)
                elif m:
                    locs.pop(m.group(1), None)   # string-named exit: not used
                continue
            # data_spawn — item ordinal counter (data_spawn:151-154) + obj list
            m = re.match(r'(?:var )?(?:(\w+) = )?data_spawn\(rm \+ "_(PRIO|PRXM)", (\d+),', line)
            if m:
                oid = int(m.group(3))
                scene[rm]["objs"].append(oid)
                if oid in item_ids:
                    n = len(scene[rm]["items"]) + 1
                    scene[rm]["items"][n] = []
                    if m.group(1):
                        locs[m.group(1)] = ("ITEM", rm, n)
                elif m.group(1):
                    locs.pop(m.group(1), None)
                continue
            # data_path_conditions(origin, dest, *conds)
            m = re.match(r"data_path_conditions\(([^;]*)\);", line)
            if m:
                parts = [p.strip() for p in re.findall(r'"[^"]*"|[^,]+', m.group(1))]
                # exit_name_<d><n> are INSTANCE vars precomputed by
                # set_rm_data:364-383 (m/r/l/d/u = slot base 0/16/32/64/128)
                def ename(ident):
                    mm = re.fullmatch(r"exit_name_([mrldu])(\d)", ident)
                    if mm is None:
                        return None
                    base = {"m": 0, "r": 16, "l": 32, "d": 64, "u": 128}[mm.group(1)]
                    return rm + "%02X" % (base + int(mm.group(2)))
                o = ename(parts[0])
                d = locs.get(parts[1])
                if d is None and ename(parts[1]):
                    d = ("EXIT", ename(parts[1]))
                if o is None or d is None:
                    sys.exit(f"{stem}:{ln}: unresolved path args {parts[:2]}")
                pn_o = "_Exit" + o[-2:]
                if d[0] == "ITEM":
                    pn_d = "_Item" + hex_str(d[2])
                else:
                    pn_d = "_Exit" + d[1][-2:]
                conds = [p.strip('"') for p in parts[2:]]
                cstr = "_&&_".join(conds)
                scene[rm]["paths"].append((pn_o + pn_d, cstr))
                if d[0] == "ITEM":
                    v = cstr if cstr else "_None"
                    lst = scene[rm]["items"][d[2]]
                    if v not in lst:
                        lst.append(v)     # data_path_conditions:65-69 distinct
                    # data_path_conditions:31-44 _path_condition_id +
                    # :75-79 accumulator = val(existing, "") + "-" + id per
                    # item-destination path, in authoring order (the
                    # g_Room_Start_1 item-position match key, S1-CODE-ADDENDUM B)
                    pcid = "_Path:" + pn_o + pn_d + "(" + cstr + ")"
                    ic = scene[rm]["item_cond"]
                    ic[d[2]] = ic.get(d[2], "") + "-" + pcid
                continue
            if line.startswith("data_scene_rando(rm);"):
                registered.append(rm)
                continue
            if "data_scene_rando(" in line:
                sys.exit(f"{stem}:{ln}: unexpected data_scene_rando arg: {line}")

    # ---- pass 2: replay data_scene_rando per registered scene ----
    groups = {}                 # group_id -> [scenes] (first-appearance order)
    group_order = []
    eligible = []
    for rm in registered:
        sc = scene[rm]
        if sc["enc"]:
            continue                                  # :14-16
        ok = True
        for oid in sc["objs"]:
            if oid in item_ids:
                continue                              # :36-139 items allowed
            if any(is_anc(oid, dq) for dq in DISQ):
                ok = False                            # :151-193 exit
                break
        if not ok:
            continue
        # exit signature (:143-167)
        by_num = {int(x["num"]): x for x in rooms_db[rm].get("exits", [])}
        parts = []
        for d in EXIT_DIRS:
            for j in range(16):
                num = d | j
                if num not in by_num:
                    break
                x = by_num[num]
                parts.append("_Exit%s_Type%s_Open%s" % (
                    hex_str(num), hex_str(int(x.get("type", 0))),
                    hex_str(int(x.get("open", 0)))))
        gid = "_Exits:" + "-".join(parts)
        # path signature (:168-206), METHOD == 2 item-"_None" skip
        pparts = []
        for pname, cstr in sc["paths"]:
            if "_Item" in pname:
                i0 = pname.index("_Item")
                ord_ = int(pname[i0 + 5:i0 + 7], 16)
                if sc["items"].get(ord_) == ["_None"]:
                    continue                          # :188-195
            pparts.append("_Path:%s(%s)" % (pname, cstr))
        gid += "---" + "_Paths:" + "-".join(pparts)
        # GM builds "_Paths:" then joins with "-" BETWEEN ids (prefix always)
        eligible.append(rm)
        if gid not in groups:
            groups[gid] = []
            group_order.append(gid)
        groups[gid].append(rm)

    multi = [g for g in group_order if len(groups[g]) > 1]

    # ---- pass 3: the g_Room_Start_1 merge inputs (S1-CODE-ADDENDUM C) ----
    # class_b (g_Room_Start_1b.gml): _OBJECT truthy AND NOT descendant of
    # 151 Item / 218 Torch AND descendant of one of the enemy/obstacle set;
    # class_d (g_Room_Start_1d.gml): descendant of 24 Enemy / 117 Spawner /
    # 217 FiRoA / 205 SpikeTrap.  is_anc(oid, X) = X is an (inclusive)
    # ancestor of oid == GM is_ancestor_ (object_is_ancestor + equality,
    # gml_Script_is_ancestor_.gml:3).
    CLASS_B_SET = (119, 123, 130, 133, 196, 198, 199, 204, 205, 210, 213,
                   223, 224, 226, 45, 47, 49, 74, 86)   # 1b:4
    CLASS_D_SET = (24, 117, 217, 205)                   # 1d:2
    class_b = [oid for oid in range(len(objects))
               if oid and not (is_anc(oid, 151) or is_anc(oid, 218))       # 1b:2
               and any(is_anc(oid, a) for a in CLASS_B_SET)]               # 1b:4
    class_d = [oid for oid in range(len(objects))
               if any(is_anc(oid, a) for a in CLASS_D_SET)]                # 1d:2

    # items (per eligible scene): [{ord, cond}] in authoring order.  cond =
    # the item's accumulated _Path_Conditions_ID row (data_path_conditions:
    # 78), "" when no path targets it.  Scenes with zero items omitted.
    items_out = {}
    for rm in eligible:
        sc = scene[rm]
        if not sc["items"]:
            continue
        items_out[rm] = [{"ord": n, "cond": sc["item_cond"].get(n, "")}
                         for n in sorted(sc["items"])]

    # safe_pos (per eligible scene): [[x, y, cond], ...] from the scene's
    # tile-file `_Item_Position_Options` / `ItemPositions01` layer
    # (set_rm_data_1a.gml:224-262).  Scenes with none omitted.
    def safe_positions(tile_file):
        area5 = tile_file.split("_")[0]
        p = DATA / "rm_tile_data" / area5 / (tile_file + ".json")
        if not p.exists():
            return []                                   # 1a: missing file skip
        j = json.loads(p.read_text())
        out = []
        for layer in j.get("layers", []):
            nm = layer.get("name", "")
            if "_Item_Position_Options" not in nm and "ItemPositions01" not in nm:
                continue                                # 1a:224
            w = int(layer["width"])                     # rm_w >> 3 (tiles wide)
            for idx, v in enumerate(layer.get("data", [])):
                if not v:                               # 1a:231
                    continue
                t = abs((v - 1) & 0x3FFFFFFF)           # 1a:233-235
                tsrc = t & 255                          # 1a:236
                if tsrc == 238:
                    cond = "_None"                      # 1a:252-254
                elif tsrc == 14:
                    cond = "_JUMP"                      # 1a:255-257
                else:
                    continue
                clm = idx % w                           # 1a:239-242 (+1 each)
                row = idx // w
                out.append([(clm + 1) << 3, (row + 1) << 3, cond])  # 1a:248-249
        return out

    safe_out = {}
    for rm in eligible:
        sp = safe_positions(rooms_db[rm]["tile"])
        if sp:
            safe_out[rm] = sp

    out = {"groups": [{"id": g, "scenes": groups[g]} for g in group_order],
           "eligible": eligible,
           "class_b": class_b, "class_d": class_d,
           "items": items_out, "safe_pos": safe_out}
    (DATA / "scene_rando.json").write_text(json.dumps(out, indent=1))
    n_sc = sum(len(groups[g]) for g in multi)
    print(f"registered calls: {len(registered)}; eligible: {len(eligible)}; "
          f"groups: {len(group_order)}; shuffle groups (>1): {len(multi)} "
          f"covering {n_sc} scenes")
    print(f"class_b: {len(class_b)}; class_d: {len(class_d)}; "
          f"items scenes: {len(items_out)}; safe_pos scenes: {len(safe_out)}")
    for g in multi[:12]:
        print("  [%d] %s | %s" % (len(groups[g]), " ".join(groups[g][:8]),
                                  g[:100]))
    print("EXTRACT_SCENE_RANDO_OK")


if __name__ == "__main__":
    main()

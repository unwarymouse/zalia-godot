"""Extract the dm_ITEM registry -> godot/data/items.json.

Source: gml_Script_g_Create.gml's dm_ITEM builder (blocks of
    _obj = <N>; _name = object_get_name(_obj); _bit = <B>; _spr = <expr>;
    ds_map_set(dm_ITEM, _name + "_Item" + "_Type", "<TYPE>");
    ds_map_set(dm_ITEM, _name + "_Hold" + "_Item", 1);        # optional
).
Replaces the hand-written items.json whose non-literal sprites were wrong
(session-18 screenshot pass: ItmB0 heart drew spr_Item_Map_2b, ItmA8 fairy
drew a sword). Non-literal _spr expressions are resolved against g_Create's
own constant assignments plus the known list lookups:
    dl_Fairy_SPRITES[0] = 665 (g_Create:1094-1096)
    SPR_ITEM_MEDICINE   = 476 / 505 per g_Create:1301-1308, keyed on the LAST
                          mod_MedicinePlantItem assignment in
                          init_mod_control_props.gml (:90-91 -> 1 -> 476);
                          g_Create:227 runs that script before :1301
Emits per object-asset-name: {type, sprite_id, sprite, bit, hold}.
"""
import json
import os
import re

BASE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CODE = os.path.join(BASE, "extracted", "code")
META = os.path.join(BASE, "extracted", "meta")


def load_order(fname):
    out = {}
    for line in open(os.path.join(META, fname), encoding="utf-8"):
        parts = line.rstrip("\n").split("\t")
        if len(parts) >= 2 and parts[0].isdigit():
            out[int(parts[0])] = parts[1]
    return out


def main():
    objects = load_order("objects_order.txt")
    sprites = load_order("sprites_order.txt")
    src = open(os.path.join(CODE, "gml_Script_g_Create.gml"),
               encoding="utf-8").read()

    # Pass 1: scalar int constants assigned anywhere in g_Create
    # (SPR_CONT_PIECE_HP = 488; SPR_ITEM_CROSS = 442; ...). Later
    # assignments win, matching GM's sequential execution.
    consts = {}
    for m in re.finditer(r"^(?:global\.)?([A-Z][A-Z0-9_]+) = (\d+);", src, re.M):
        consts[m.group(1)] = int(m.group(2))
    # g_Create:1301-1308: SPR_ITEM_MEDICINE = 476 if mod_MedicinePlantItem
    # else 505. The mod is set by init_mod_control_props (called at
    # g_Create:227, before :1301); GM runs it top to bottom, so the LAST
    # assignment wins (:90 `= 0;` then :91 `= 1;`).
    mod_src = open(os.path.join(CODE, "gml_Script_init_mod_control_props.gml"),
                   encoding="utf-8").read()
    mod_vals = re.findall(r"^mod_MedicinePlantItem = (\d+);", mod_src, re.M)
    if not mod_vals:
        raise SystemExit("mod_MedicinePlantItem not assigned in init_mod_control_props.gml")
    consts["SPR_ITEM_MEDICINE"] = 476 if int(mod_vals[-1]) else 505
    consts["dl_Fairy_SPRITES_0"] = 665  # g_Create:1094-1096

    def resolve_spr(expr):
        expr = expr.strip()
        if re.fullmatch(r"\d+", expr):
            return int(expr)
        m = re.fullmatch(r"(?:global\.)?([A-Z][A-Z0-9_]+)", expr)
        if m and m.group(1) in consts:
            return consts[m.group(1)]
        if "dl_Fairy_SPRITES, 0" in expr:
            return consts["dl_Fairy_SPRITES_0"]
        return None

    items = {}
    cur = None  # {obj, bit, spr, type, hold}
    for raw in src.splitlines():
        line = raw.strip()
        m = re.match(r"(?:var )?_obj = (\d+);", line)
        if m:
            cur = {"obj": int(m.group(1)), "bit": 0, "spr": None,
                   "type": None, "hold": 0}
            continue
        if cur is None:
            continue
        m = re.match(r"(?:var )?_bit = (\d+);", line)
        if m:
            cur["bit"] = int(m.group(1))
            continue
        m = re.match(r"(?:var )?_spr = (.+);", line)
        if m:
            cur["spr"] = resolve_spr(m.group(1))
            continue
        m = re.match(r'ds_map_set\(dm_ITEM, _name \+ "_Item" \+ "_Type", "([^"]+)"\);', line)
        if m:
            cur["type"] = m.group(1)
            continue
        if re.match(r'ds_map_set\(dm_ITEM, _name \+ "_Hold" \+ "_Item", 1\);', line):
            cur["hold"] = 1
            continue
        # a completed block is committed when its type has been seen and we
        # hit the next block or leave the builder; commit eagerly on type+spr
        if cur["type"] is not None:
            name = objects.get(cur["obj"])
            if name and name not in items:
                sid = cur["spr"]
                items[name] = {
                    "type": cur["type"],
                    "sprite_id": sid,
                    "sprite": sprites.get(sid),
                    "bit": cur["bit"],
                    "hold": cur["hold"],
                }
            elif name:
                # later duplicate rows only add the hold flag in practice
                items[name]["hold"] = items[name]["hold"] or cur["hold"]

    dst = os.path.join(BASE, "godot", "data", "items.json")
    old = {}
    if os.path.exists(dst):
        old = json.load(open(dst, encoding="utf-8"))
    gone = sorted(set(old) - set(items))
    changed = sorted(k for k in set(old) & set(items)
                     if old[k].get("sprite") != items[k].get("sprite"))
    print(f"parsed {len(items)} dm_ITEM rows "
          f"(old file: {len(old)}; dropped: {gone}; sprite fixes: {changed})")
    unresolved = [k for k, v in items.items() if v["sprite_id"] is None]
    if unresolved:
        print("UNRESOLVED sprites (fix resolve_spr):", unresolved)
    json.dump(items, open(dst, "w", encoding="utf-8"), indent=1, sort_keys=True)
    print(f"wrote {dst}")


if __name__ == "__main__":
    main()

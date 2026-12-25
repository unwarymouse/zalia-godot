#!/usr/bin/env python3
"""Emit godot/data/drip_overdraw.json — the AUTHORED drip-source 4-tile
overdraw rows for every scene that hosts a Spawner_Drop (obj 123 SpDrA).

Replays gml_Script_scene_enter_add_tiles.gml:462-505 over each drip scene's
authored tile-add rows (the Tiled JSON layers the port ships in
godot/data/rm_tile_data/<pfx>/<scene>.json), in authoring order (layer array
order, then row-major within a layer). First qualifying add wins (GM gates on
`is_undefined(DropSpawner_dm[_dk + "_Tileset_"])`).

Also runs the C2 dungeon-brick 72/168 checker census
(scene_enter_add_tiles.gml:440-460) over ALL scene tile JSONs.

GM tileset ids (the `_ts` the drip test compares against 8 / the dungeon pool)
come from get_scene_ts_data.gml: `_ts = g.dm_tileset[bank_name]`, and
g_Create.gml:344-345 builds dm_tileset as `background_get_name(_ts) -> _ts`.
So a bank's GM ts == its index in extracted/meta/backgrounds.json. Palette-
permutation banks (ts_*_RWB ...) alias to their base art the way the port's
TileDB.ALIASES does (tile_db.gd:16-26) so they resolve to the same ts GM's
pal-swap renders them as.
"""
import json, os, sys

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
RM_DIR = os.path.join(REPO, "godot", "data", "rm_tile_data")
SPAWNS = os.path.join(REPO, "godot", "data", "spawns.json")
BACKGROUNDS = os.path.join(REPO, "extracted", "meta", "backgrounds.json")
OUT = os.path.join(REPO, "godot", "data", "drip_overdraw.json")

GID_MASK = 0x1FFFFFFF

# tile_db.gd:16-26 ALIASES (palette permutation / near-match -> shipped base art)
ALIASES = {
    "ts_Natural_1a_BWR": "ts_Natural_1a_WRB",
    "ts_Natural_1a_RBW": "ts_Natural_1a_WRB",
    "ts_Natural_1a_RWB": "ts_Natural_1a_WRB",
    "ts_Natural_1a_WBR": "ts_Natural_1a_WRB",
    "ts_Natural_1a_BRW": "ts_Natural_1a_WRB",
    "ts_Man_made_1a_RWB": "ts_Man_made_1a_WRB",
    "ts_Man_made_1a_BRW": "ts_Man_made_1a_WRB",
    "Natural_2a": "ts_Natural_2a_WRB",
    "ts_Overworld_1a": "ts_Overworld_1",
}

# GM dungeon-pool tilesets (scene_enter_add_tiles.gml:440/:486): Cave01(6),
# DungeonA-G(15-21), DungeonAlt01-08(23-30).
DUNGEON_POOL = {6, 15, 16, 17, 18, 19, 20, 21, 23, 24, 25, 26, 27, 28, 29, 30}
# C2 checker values (scene_enter_add_tiles.gml:442): A1=72 family, B1=168 family
CHECKER = {72, 73, 88, 89, 168, 169, 184, 185}


def bg_ordinals():
    bg = json.load(open(BACKGROUNDS, encoding="utf-8"))
    return {b["Name"]: i for i, b in enumerate(bg)}


def bank_ts(basename, ords):
    name = ALIASES.get(basename, basename)
    return ords.get(name, -1)


def load_scene(scene):
    p = os.path.join(RM_DIR, scene[:5], scene + ".json")
    with open(p, encoding="utf-8-sig") as f:
        return json.load(f)


def scene_banks(j, ords):
    banks = []
    for ts in j.get("tilesets", []):
        stem = os.path.splitext(os.path.basename(str(ts.get("source", ""))))[0]
        banks.append((int(ts.get("firstgid", 1)), bank_ts(stem, ords)))
    banks.sort()
    return banks


def cell_ts_tsrc(raw, banks):
    """Mirror scene_loader._paint_layer: gid = raw & GID_MASK; bank = last
    firstgid <= gid; tsrc = gid - firstgid (banks are 256 apart)."""
    gid = raw & GID_MASK
    bi = len(banks) - 1
    while bi > 0 and banks[bi][0] > gid:
        bi -= 1
    return banks[bi][1], gid - banks[bi][0]


def drawn_layers(j):
    """Layers scene_enter_add_tiles.gml:273 streams as tile adds: name contains
    'BG0' or 'FG0' and NOT 'SOLIDS'. Yields (name, data) in array order."""
    for L in j.get("layers", []):
        if str(L.get("type", "")) != "tilelayer":
            continue
        n = str(L.get("name", ""))
        if ("BG0" in n or "FG0" in n) and "SOLIDS" not in n:
            yield n, L.get("data", [])


def drip_row(j, banks):
    """Replay scene_enter_add_tiles.gml:462-505. Returns {"ts","cells"} or None."""
    for _name, data in drawn_layers(j):
        for raw in data:
            if not raw:
                continue
            ts, tsrc = cell_ts_tsrc(int(raw), banks)
            # ts == 8 art (:467-484)
            if ts == 8:
                if 0 <= ((tsrc >> 4) & 15) <= 4 and 0 <= (tsrc & 15) <= 3:
                    hi = tsrc & 240
                    if (tsrc & 15) >= 2:
                        a, t9 = hi | 2, hi | 3
                    else:
                        a, t9 = hi | 0, hi | 1
                    return {"ts": ts, "cells": [a, t9, hi | 4, hi | 5]}
            # dungeon-pool art (:486-503)
            elif ts in DUNGEON_POOL:
                if tsrc in (224, 225, 226, 227):
                    if tsrc in (226, 227):
                        a, t9 = 226, 227
                    else:
                        a, t9 = 224, 225
                    return {"ts": ts, "cells": [a, t9, 240, 241]}
    return None


def main():
    ords = bg_ordinals()
    spawns = json.load(open(SPAWNS, encoding="utf-8"))
    tiles = spawns["tiles"]

    drip_scenes = sorted(
        s for s, info in tiles.items()
        if any(sp.get("obj") == "SpDrA" for sp in info.get("spawns", []))
    )

    out = {}
    no_row = []
    for scene in drip_scenes:
        j = load_scene(scene)
        banks = scene_banks(j, ords)
        row = drip_row(j, banks)
        if row is not None:
            out[scene] = row
        else:
            no_row.append(scene)

    out = dict(sorted(out.items()))
    with open(OUT, "w", encoding="utf-8") as f:
        json.dump(out, f, indent="\t", ensure_ascii=False)
        f.write("\n")

    print("drip scenes (SpDrA): %d" % len(drip_scenes))
    print("authored overdraw rows emitted: %d" % len(out))
    print("drip scenes with NO qualifying add (runtime fallback lane): %d"
          % len(no_row))
    print("  ", no_row)
    print("-> %s" % OUT)

    # ---- C2 census: checker-range dungeon-pool cells across ALL scene JSONs ----
    if "--census" in sys.argv:
        census_c2(ords)


def census_c2(ords):
    total = 0
    would_mutate = 0
    hit_scenes = {}
    for pfx in sorted(os.listdir(RM_DIR)):
        d = os.path.join(RM_DIR, pfx)
        if not os.path.isdir(d):
            continue
        for fn in sorted(os.listdir(d)):
            if not fn.endswith(".json"):
                continue
            scene = fn[:-5]
            with open(os.path.join(d, fn), encoding="utf-8-sig") as f:
                j = json.load(f)
            banks = scene_banks(j, ords)
            w = int(j.get("width", 0))
            for _name, data in drawn_layers(j):
                for k, raw in enumerate(data):
                    if not raw:
                        continue
                    ts, tsrc = cell_ts_tsrc(int(raw), banks)
                    if ts in DUNGEON_POOL and tsrc in CHECKER:
                        total += 1
                        clm = k % w
                        row = k // w
                        off1 = ((tsrc >> 4) & 1) != (row & 1)
                        if (clm & 2) or ((row + off1) & 2):
                            would_mutate += 1
                        hit_scenes[scene] = hit_scenes.get(scene, 0) + 1
    print("\n=== C2 CENSUS (checker 72/168 in dungeon-pool tilesets) ===")
    print("total cells matching {ts in pool, tsrc in checker}: %d" % total)
    print("of which the :445 predicate would MUTATE (+2/+36): %d" % would_mutate)
    print("scenes with hits: %d" % len(hit_scenes))
    for s in sorted(hit_scenes):
        print("  %s: %d" % (s, hit_scenes[s]))


if __name__ == "__main__":
    main()

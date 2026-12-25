"""Bake sprite metadata for the Godot port.

sprites_order.txt (resource index -> name, from dump_sprites_order.csx) +
sprites.json (name-keyed dims/origins) ->
  godot/data/sprites_meta.json  {name: [w, h, origin_x, origin_y]}

The GM draws every sprite at (anchor - origin) and mirrors about the anchor
(draw_sprite_ext xScale) -- the port's draw_gm() needs these origins.
"""
import json
import os

BASE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
META = os.path.join(BASE, "extracted", "meta")
OUT = os.path.join(BASE, "godot", "data", "sprites_meta.json")


def main() -> None:
    sj = {s["Name"]: s for s in json.load(open(os.path.join(META, "sprites.json")))}
    order = {}
    for line in open(os.path.join(META, "sprites_order.txt"), encoding="utf-8"):
        line = line.rstrip("\n")
        if not line:
            continue
        i, name = line.split("\t")
        order[int(i)] = name

    meta = {}
    for name, s in sj.items():
        meta[name] = [s.get("Width", 16), s.get("Height", 16),
                      s.get("OriginX", 0), s.get("OriginY", 0)]

    json.dump({"sprites": meta, "order": {str(k): v for k, v in order.items()}},
              open(OUT, "w"), separators=(",", ":"))
    print("wrote %s : %d sprites, %d order entries" % (OUT, len(meta), len(order)))
    for i in (160, 545, 547, 548, 549):
        n = order.get(i, "?")
        print("  id %d = %s %s" % (i, n, meta.get(n)))


if __name__ == "__main__":
    main()

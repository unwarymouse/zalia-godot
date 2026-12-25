"""What Hard mode needs to put more enemies into a room -> godot/data/hard_extras.json.

    python scripts/make_hard_extras.py

Read by godot/scripts/hard_extras.gd. From the tables made before (spawns.json, entity_values.json,
scene_backdrop.json, niao.json and the maps in rm_tile_data):

  caves     rooms outside towns and palaces that count as a cave: those that need the candle ("dark"), and those
            with a black backdrop, no sky or clouds drawn into it and a roof over at least half of their floor.
            On Maze Island the roof is not asked for: the inner rooms of the maze are often drawn without one.
  roads     rooms that are the scene of an encounter without the tag of one: the fights on the road to the Great
            Palace and the one that waits in the East (_Special_Encounter in rm_data_init_East_A.gml)
  kinds     every kind that counts as an enemy. With "stand" it can be copied; the others hang on something of their
            own room (water, a wall, a trap) and only count:
              "stand"  floor, chain (Stalfos under a ceiling), ceiling (hangers) or air
              "h"      from the row's y to the floor it stands on, "room" free height where more is needed
              "vers"   the versions to copy, missing = all
              "roams"  true: flies, or goes where it likes; not into a room with a pit
              "last"   true: copied only where nothing else is, or for these versions only
  next      "kind:version" -> its next stronger version. Both are placed somewhere in the original.
  puzzles, bosses, traps, sources   objects; a source has what it lets in, how many at once and, where that
            stands on a floor, "copy"
"""
import collections, json, os

DATA = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "godot", "data")

FLOOR = {
    16: ["Aneru01", "Bot_A", "LowdA", "MegmA", "Myu_A", "Octorok01"],
    32: ["Aruroda01", "DairA", "DoomA", "FokkA", "FokuA", "GeldA", "GeruA", "GoriA", "GumaA", "IrKnA", "MagoA", "MoblA",
         "MoblB", "Stallakk", "TektA", "WizaA", "WosuA"],
}
AIR = ["Atta01", "Boggnipp01", "Boon01", "BubbA", "GiruA", "Moa_A", "Moa_B", "Ra__A"]
CEILING = ["Ache01", "DeelA"]
# these count and are not copied: they need water (Bagin01, ZoraA), a wall or a rock of their own (Snaraa, GeruB,
# Balshot01), are part of a trap (Blaze01, MagnA, Wheep), or one is enough (BoBoA, GlzmA)
ONLY_COUNT = ["Bagin01", "ZoraA", "Snaraa", "GeruB", "Balshot01", "Blaze01", "MagnA", "Wheep", "BoBoA", "GlzmA"]
MORE = {
    "GeldA": {"h": 16, "room": 128},                 # up to 8 parts: Geldarm_init2.gml:33-40
    "LeevA": {"stand": "floor", "h": 16, "roams": True},   # comes up where Link is: Leever_update.gml:18-31
    "Ache01": {"roams": True},                       # its dive carries it far
    "Atta01": {"roams": None},                       # a nest, stays where it is
    "Boggnipp01": {"h": 16},
    "BubbA": {"vers": [1, 2], "last": True},         # cannot be killed; the others cling to a wall or sleep on a floor
    "Moa_A": {"vers": [1, 2], "last": [2]},          # version 2 is not seen without the Cross: Moa_update.gml:7-10
    "Bot_A": {"vers": [1, 2]},                       # version 4 belongs to one room's crowd
}
LADDERS = [["Ache01", 1, 2], ["BubbA", 1, 2], ["DairA", 1, 2], ["DeelA", 1, 2], ["FokkA", 1, 2], ["GeruA", 1, 2, 3],
           ["GoriA", 1, 2, 3], ["IrKnA", 1, 2, 3], ["MoblA", 1, 2, 3], ["Ra__A", 1, 2, 3], ["StalA", 1, 2], ["Bot_A", 1, 2]]
PUZZLES = ["PushA", "PushableRefresher", "SwchB", "PlatformA", "PlatformRaft", "SmasherTrap01", "Spawner_FallingBlock",
           "Tyell", "TyellManager", "Eyenocc", "Backwall01",        # and all Challenge_*
           "Kakusu001", "Kakusu014",                 # a path of platforms, a switch with falling blocks
           "BarrA", "ReFaA"]                         # hold Link still for long: the crystal barrier, the healing fairy
TRAPS = ["SpTrA", "SpTrB", "SpTrC", "SpikeTrapD", "FiRoA", "Blaze01", "MagnA"]
# main.gd SPAWNER_MAP: what it lets in and how many at once
SOURCES = {"SpGrA": ["MoblB", 6, True], "SpWoA": ["WosuA", 4, True], "SpBaA": ["Bago01", 6, False],
           "SpMoA": ["MobyA", 6, False], "SpMaA": ["Mau_A", 4, False], "Spawner_Boggnipp": ["Boggnipp01", 3, False]}
SKY = (1324, 1336)                                   # Cloud_1_init, the stars
ROAD_TILE = "EastA_012"                              # the encounter _EastA_43 on the volcano


def load(p):
    with open(os.path.join(DATA, p), encoding="utf-8") as f:
        return json.load(f)


def roof(tile):
    """The part of the columns with a floor that has something solid over it."""
    m = load("rm_tile_data/%s/%s.json" % (tile[:5], tile))
    w, h = m["width"], m["height"]
    s = next(l["data"] for l in m["layers"] if l["name"].startswith("SOLIDS"))
    s = [v and (abs((v - 1) & 0x1FFFFFFF) & 1) for v in s]
    under = floors = 0
    for c in range(w):
        col = [s[y * w + c] for y in range(h)]
        y = h - 1
        while y >= 0 and not col[y]:
            y -= 1
        while y >= 0 and col[y]:
            y -= 1
        if y < 0:
            continue
        floors += 1
        under += any(col[:y])
    return under / max(1, floors)


def main():
    db = load("spawns.json")
    rooms, backdrop, niao, values = db["rooms"], load("scene_backdrop.json"), load("niao.json"), load("entity_values.json")
    book = load("entity_kinds.json")["kinds"]
    special = {c["room"] for c in load("ow_world.json")["cells"].values() if c.get("special_enc")}

    caves, roads = [], []
    for k, v in rooms.items():
        if k in db["towns"] or k[1:5] in ("Town", "Palc") or "encounter" in v:
            continue
        if v["tile"] == ROAD_TILE or k in special:
            roads.append(k)
        elif "dark" in v:
            caves.append(k)
        elif backdrop.get(v["tile"]) == "#010101" and not any(n["init"] in SKY for n in niao.get(k, [])) \
                and (k.startswith("_MazIs_") or roof(v["tile"]) >= 0.5):
            caves.append(k)

    placed = collections.Counter()
    for sec in ("rooms", "tiles"):
        for v in db[sec].values():
            for s in v.get("spawns", []):
                placed[s["obj"], s["ver"]] += 1

    kinds = {k: {"stand": "floor", "h": h} for h, ks in FLOOR.items() for k in ks}
    kinds["StalA"] = {"stand": "chain", "h": 32}
    kinds.update({k: {"stand": "air", "h": 16, "roams": True} for k in AIR})
    kinds.update({k: {"stand": "ceiling", "h": 16} for k in CEILING})
    kinds.update({k: {} for k in ONLY_COUNT})
    for k, m in MORE.items():
        kinds.setdefault(k, {}).update(m)
        kinds[k] = {a: b for a, b in kinds[k].items() if b is not None}
    known = {k for k, v in book.items() if v["group"] == "Enemies"}
    assert not known ^ set(kinds) ^ {"Bago01", "Mau_A", "MobyA", "Blooby", "Eyenocc", "Tyell"}, known ^ set(kinds)

    up = {}
    for name, *vers in LADDERS:
        for a, b in zip(vers, vers[1:]):
            assert placed[name, a] and placed[name, b], (name, a, b)
            va, vb = values["%s:%d" % (name, a)], values["%s:%d" % (name, b)]
            assert max(vb["hp"]) >= max(va["hp"]) or name == "Bot_A", (name, a, b)     # a Bot's 48 are the Great Palace's
            up["%s:%d" % (name, a)] = b

    out = {
        "caves": sorted(caves), "roads": sorted(roads), "kinds": dict(sorted(kinds.items())), "next": up,
        "puzzles": PUZZLES + sorted(k for k in book if k.startswith("Challenge_")),
        "bosses": sorted(k for k, v in book.items() if v["group"] == "Bosses"),
        "traps": TRAPS,
        "sources": {k: dict({"kind": a, "most": n}, **({"copy": True} if c else {})) for k, (a, n, c) in SOURCES.items()},
    }
    with open(os.path.join(DATA, "hard_extras.json"), "w", encoding="utf-8", newline="\n") as f:
        f.write("{\n" + ",\n".join('"%s": %s' % (k, json.dumps(v, separators=(",", ":"))) for k, v in out.items()) + "\n}\n")
    n = collections.Counter(k[1:6] for k in caves)
    print("caves %d %s, roads %d, kinds %d" % (len(caves), dict(n), len(roads), len(kinds)))


if __name__ == "__main__":
    main()

"""What the editor (godot/editor) knows about the things that stand in a room -> godot/data/entity_kinds.json.

    python scripts/extract_entity_kinds.py

From the rows of spawns.json: the number of the object in the original, its versions, how it is brought in, which
settings it takes and the values the original uses. The sizes come from the object table (rando_enemies.json go_prop,
made from GameObjectData_Create.gml), the names and groups from NAMES below. The pictures are made by
godot/tools/entity_pictures.gd.
"""
import collections, json, os, re

HERE = os.path.dirname(os.path.abspath(__file__))
DATA = os.path.join(HERE, "..", "godot", "data")

# object -> name in the editor, by group
NAMES = {
    "Enemies": {
        "Ache01": "Ache", "Aneru01": "Aneru", "Aruroda01": "Aruroda", "Atta01": "Atta", "Bagin01": "Bagin",
        "Bago01": "Bago", "Balshot01": "Balshot (cannon)", "Blaze01": "Blaze (flame)", "Blooby": "Blooby",
        "BoBoA": "Boss Bot", "Boggnipp01": "Boggnipp", "Boon01": "Boon", "Bot_A": "Bot", "BubbA": "Bubble",
        "DairA": "Daira", "DeelA": "Deeler", "DoomA": "Doomknocker", "Eyenocc": "Eyenocc", "FokkA": "Fokka",
        "FokuA": "Fokkeru", "GeldA": "Geldarm", "GeruA": "Geru", "GeruB": "Rock Geru", "GiruA": "Girubokku",
        "GlzmA": "Gellzem", "GoriA": "Goriya", "GumaA": "Guma", "IrKnA": "Iron Knuckle", "LeevA": "Leever",
        "LowdA": "Lowder", "MagnA": "Magnot", "MagoA": "Mago", "Mau_A": "Mau", "MegmA": "Megmat", "Moa_A": "Moa",
        "Moa_B": "Fiery Moa", "MoblA": "Moblin", "MoblB": "Grunt", "MobyA": "Moby", "Myu_A": "Myu",
        "Octorok01": "Octorok", "Ra__A": "Ra", "Snaraa": "Snaraa", "StalA": "Stalfos", "Stallakk": "Stallakk",
        "TektA": "Tektite", "Tyell": "Tyell", "Wheep": "Wheep", "WizaA": "Wizard", "WosuA": "Wosu", "ZoraA": "Zora",
    },
    "Bosses": {
        "Horsehead01": "Horsehead", "Helmethead01": "Helmethead", "Rebonack01A": "Rebonack", "Carock01": "Carock",
        "Gooma01": "Gooma", "Barba01": "Barba", "Thunderbird01": "Thunderbird", "ShadowLonk01": "Shadow Link",
        "Ganon1": "Ganon, part 1", "Ganon2": "Ganon, part 2", "Ganon3": "Ganon, part 3",
    },
    "Enemy sources": {
        "SpBaA": "Bagos from the water", "SpBuA": "Bullet launcher", "SpDrA": "Drops from above", "SpGrA": "Grunts from the sky",
        "SpMaA": "Maus from the side", "SpMoA": "Mobys from the sky", "SpPoA": "Bubbles from below",
        "SpRoA": "Rocks from the side", "SpWoA": "Wosus from the side", "Spawner_Boggnipp": "Boggnipps from the side",
        "Spawner_FallingBlock": "Falling blocks",
    },
    "People": {
        "NPC_0": "Sign or talking spot", "NPC_1": "Person who stands", "NPC_3": "Person who walks by",
        "NPC_4": "House: life, magic or save", "NPC_5": "Woman with a quest", "NPC_6": "Knight who teaches",
        "NPC_7": "Wise man with a spell", "NPC_8": "Person of the river", "NPC_9": "Person with a role",
        "NPC_A": "Bagu", "NPC_B": "Game host", "NPC_C": "Stone tablet", "NPC_D": "Shop keeper",
        "SpNPA": "Townspeople from the side", "Zelda": "Zelda",
    },
    "Items": {
        "ItmA0": "Candle", "ItmA1": "Glove", "ItmA2": "Raft", "ItmA3": "Boots", "ItmA4": "Flute", "ItmA5": "Cross",
        "ItmA6": "Hammer", "ItmA7": "Sword", "ItmA8": "Rescue fairy", "ItmA9": "Bracelet", "ItmAA": "Book", "ItmAB": "Meat",
        "ItmAC": "Necklace", "ItmAD": "Mask", "ItmAE": "Shield", "ItmAF": "Ring", "ItmB0": "Heart container piece",
        "ItmB1": "Magic container piece", "ItmC0": "Trophy", "ItmC1": "Note", "ItmC2": "Mirror", "ItmC3": "Flower",
        "ItmC4": "Child", "ItmC5": "Bottle", "ItmD0": "Key", "ItmE0": "Magic jar", "ItmF0": "Bag of points",
        "ItmG0": "Life doll", "ItmK6": "Skull key", "ItmK7": "Feather", "ItmK8": "Treasure map 1", "ItmK9": "Treasure map 2",
        "ReFaA": "Healing fairy", "SpStA": "Statue with something in it",
    },
    "Doors, lifts, platforms": {
        "LoDoA": "Locked door", "ElevA": "Lift", "PlatformA": "Moving platform", "PlatformRaft": "Raft",
        "BarrA": "Crystal barrier", "Barrier2": "Barrier of the Great Palace",
    },
    "Blocks and traps": {
        "PushA": "Block to push", "PushableRefresher": "Brings a pushed block back", "BlckB": "Block", "SwchB": "Floor switch",
        "SpTrA": "Spike trap, slides", "SpTrB": "Spike trap, rolls", "SpTrC": "Spike trap, circles",
        "SpikeTrapD": "Spikes in the floor", "SmasherTrap01": "Smasher", "FiRoA": "Fire rope", "Backwall01": "Moving wall",
        "TorchA": "Torch", "CrHoA": "Crystal statue",
    },
    "Secrets and puzzles": {
        "Kakusu001": "Kakusu 1 (five ledges)", "Kakusu002": "Kakusu 2 (sits still)", "Kakusu003": "Kakusu 3 (downward stab)",
        "Kakusu004": "Kakusu 4 (sits still)", "Kakusu005": "Kakusu 5 (all torches)", "Kakusu006": "Kakusu 6 (stab the place)",
        "Kakusu008": "Kakusu 8 (hops)", "Kakusu009": "Kakusu 9 (falling block)", "Kakusu010": "Kakusu 10 (stab the place)",
        "Kakusu011": "Kakusu 11 (spell of the tablet)", "Kakusu012": "Kakusu 12 (sits still)",
        "Kakusu014": "Kakusu 14 (falling blocks)", "Challenge_BlockConfiguration": "Puzzle: blocks in the right place",
        "Challenge_IntermittentPlatformSequence": "Puzzle: platforms that come and go",
        "Challenge_PushableMatching1": "Puzzle: push the blocks", "Challenge_Secret01": "Puzzle: the bag that walks",
        "Challenge_SwitchB": "Puzzle: floor switches", "TyellManager": "Leader of the Tyells",
    },
}
# the ones no room of the original has; made by the sources above
EXTRA = {"Bago01": 46, "Mau_A": 76, "MoblB": 69, "MobyA": 81, "ItmK7": 175}
VERSIONS = {
    "NPC_4": {"1": "Life", "2": "Magic", "3": "Save"}, "NPC_0": {"1": "Talking spot", "2": "Sign"},
    "SpStA": {"1": "Magic jar", "2": "Magic jar or enemy"}, "LoDoA": {"1": "Needs a key", "2": "Opened by a switch"},
    "BubbA": {}, "TorchA": {"1": "On a stand", "3": "On the wall"}, "NPC_D": {"1": "Sells treasure map 2", "2": "Sells treasure map 1"},
    "Challenge_SwitchB": {"1": "Opens a locked door", "3": "Opens the first door of the room", "4": "Stops the waterfall"},
}
SKIP = {"obj", "id", "ver", "x", "y", "trigger", "extras"}
# setting -> [name in the editor, its mark among the "extras", how the value stands behind the mark]. The game reads
# some settings from the field and some from the extras, so the editor keeps both the same.
#   s = as it is, d = decimal, h2/h4 = hexadecimal with so many digits, flag = the mark alone, "" = no mark
FIELDS = {
    "pal": ["Colour", "_PI", "s"], "dir": ["Direction", "_Direction", "d"], "strong": ["Only in strong encounters", "_Strong_Encounter", "flag"],
    "quest": ["Only in quest", "_Qualified_Quest_Nums", "s"], "lit": ["Burns from the start", "_Lit", "flag"],
    "brightness": ["Brightness", "_Brightness", "d"], "arena_x": ["Left edge of the arena", "_Arena_x", "h4"],
    "distance": ["Distance at which it acts", "_Distance", "h2"], "agro_distance": ["Distance at which it attacks", "_AgroDistance", "h4"],
    "speed": ["Speed", "_Speed", "h2"], "duration": ["Time", "_Duration", "h2"], "dialogue": ["Text", "_Dialogue", "s"],
    "sprite": ["Looks like", "_Sprite_", "s"], "quest_id": ["Quest", "_Quest_ID", "s"], "spell_id": ["Spell", "_Spell_ID", "d"],
    "depth": ["Drawing depth", "_Depth", "d"], "treasure_map": ["Shown on treasure map", "_Treasure_Map", "h2"],
    "sequence": ["Places it goes to", "Eyenocc_Sequence", "s"], "target_i": ["Number of the block", "_TargetSpawn", "d"],
    "arrow": ["Arrow", "", ""], "length": ["Length", "", ""], "angle": ["Angle at the start", "", ""], "path": ["Path", "", ""],
    "start": ["Starting point of the path", "", ""], "hspd": ["Speed across", "", ""], "vspd": ["Speed up and down", "", ""],
    "width": ["Width", "", ""], "exit_data": ["Exits it serves (20 left, 10 right, 40 down, 80 up)", "", ""],
    "exit_rows": ["Rows of its exits", "", ""], "shaft_rows": ["Rows of the shaft", "", ""],
}
# settings that the game reads only from the extras
MARKS = {
    "_Clms": ["Width in tiles", "h2"], "_Reset_y": ["Height it returns to", "h2"], "_Type": ["Kind of drop", "h2"],
    "_Side": ["Opened by the switch on side", "h2"], "_Respawn": ["Closes again", "h2"], "_Cooldown": ["Pause", "h2"],
    "_Delay": ["Delay", "h2"], "_Size": ["Size", "h2"], "_Other_Objects_Can_Press": ["Blocks can press it", "flag"],
    "_Skull": ["Looks like a skull", "flag"], "_Spike_Count": ["Number of spikes", "h2"], "_ChainHang": ["Hangs on a chain", "flag"],
    "_Cooldown_Duration": ["Time inside", "h2"], "_Attack_Duration": ["Time outside", "h2"], "_Min_Y": ["Highest place", "h2"],
    "_Phase": ["Phase", "h2"],
}
HIDE = {("SpikeTrapD", "duration"), ("Backwall01", "depth"), ("SmasherTrap01", "depth"), ("GiruA", "depth")}


FORMS = {"d": lambda v: str(int(v)), "h2": lambda v: "%02X" % int(v), "h4": lambda v: "%04X" % int(v), "s": str, "flag": lambda v: ""}


def written(row, f, v):
    """How the row has the setting `f` in its extras: a key of FORMS, "" = not at all, None = in no way known here."""
    mark = MARK_OF.get((row["obj"], f), FIELDS[f][1])
    there = [e for e in row.get("extras", []) if isinstance(e, str) and mark and e.startswith(mark)]
    if not there:
        return ""
    for how in [FIELDS[f][2]] + list(FORMS):
        try:
            if mark + FORMS[how](v) in there:
                return how
        except (ValueError, TypeError):
            pass
    return None


MIXED = {("NPC_7", "spell_id")}              # one of ten with four digits
# kinds that call a setting otherwise
MARK_OF = {("Blooby", "dir"): "_HSPD_Direction", ("SpikeTrapD", "dir"): "_Attack_Direction"}


def main():
    spawns = json.load(open(os.path.join(DATA, "spawns.json"), encoding="utf-8"))
    prop = json.load(open(os.path.join(DATA, "rando_enemies.json"), encoding="utf-8"))["go_prop"]
    seen = collections.defaultdict(lambda: {"n": 0, "id": 0, "vers": collections.Counter(), "trig": collections.Counter(),
                                            "sets": collections.defaultdict(collections.Counter),
                                            "forms": collections.defaultdict(collections.Counter), "notes": collections.Counter()})
    for owner in list(spawns["tiles"].values()) + list(spawns["rooms"].values()):
        for row in owner.get("spawns", []):
            k = seen[row["obj"]]
            k["n"] += 1
            k["id"] = row["id"]
            k["vers"][str(row["ver"])] += 1
            k["trig"][row["trigger"]] += 1
            for f, v in row.items():
                if f not in SKIP and (row["obj"], f) not in HIDE:
                    k["sets"][f][json.dumps(v)] += 1
                    k["forms"][f][written(row, f, v)] += 1
            for e in row.get("extras", []):
                for m in MARKS:
                    if isinstance(e, str) and re.fullmatch(m + "[0-9A-F]*", e):
                        k["notes"][m] += 1
    for o, i in EXTRA.items():
        seen[o]["id"] = i
        seen[o]["vers"]["1"] += 1
        seen[o]["trig"]["PRXM" if not o.startswith("Itm") else "PRIO"] += 1
    known = {o for g in NAMES.values() for o in g}
    assert set(seen) == known, sorted(set(seen) ^ known)
    out = {}
    for group, kinds in NAMES.items():
        for o, name in kinds.items():
            k = seen[o]
            size = prop.get(o, {})
            row = {"name": name, "group": group, "id": k["id"], "w": size.get("w", 16) or 16, "h": size.get("h", 16) or 16,
                   "trigger": k["trig"].most_common(1)[0][0], "vers": sorted(k["vers"], key=int)}
            if VERSIONS.get(o):
                row["ver_names"] = VERSIONS[o]
            if k["sets"]:
                row["sets"] = {f: [json.loads(v) for v, _ in c.most_common(40)] for f, c in sorted(k["sets"].items())}
            forms = {}
            for f, c in sorted(k["forms"].items()):
                how = c.most_common(1)[0][0]
                assert len(c) == 1 and how is not None or (o, f) in MIXED, (o, f, c)
                mark = MARK_OF.get((o, f), FIELDS[f][1])
                if [mark, how] != FIELDS[f][1:]:
                    forms[f] = [mark, how] if how else ["", ""]
            if forms:
                row["written"] = forms
            hide = sorted(f for (obj, f) in HIDE if obj == o)
            if hide:
                row["hide"] = hide
            if k["notes"]:
                row["marks"] = sorted(k["notes"])
            out[o] = row
    assert {f for r in out.values() for f in r.get("sets", {})} <= set(FIELDS)
    line = lambda d: ",\n".join("  %s: %s" % (json.dumps(o), json.dumps(r)) for o, r in d.items())
    with open(os.path.join(DATA, "entity_kinds.json"), "w", encoding="utf-8", newline="\n") as f:
        f.write('{\n "fields": {\n%s\n },\n "marks": {\n%s\n },\n "kinds": {\n%s\n }\n}\n' % (line(FIELDS), line(MARKS), line(out)))
    print(len(out), "kinds,", sum(len(r["vers"]) for r in out.values()), "versions")


main()

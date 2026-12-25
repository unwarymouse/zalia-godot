"""Extract per-scene music themes + theme->file map -> godot/data/music.json.

Room music, by ROOM: the 2nd argument of set_rm_data, which writes `<room>_Music`
(set_rm_data.gml:311-319); Audio_Room_Start.gml:26 reads it by the room's name. A theme
that names no track ("0", "171", "_Basement") is kept as it is: that room is silent.
Theme files: Audio_Create `add_sound_data(<id>, <vol>, _theme, "_Default"[, intro])`
with _theme tracked through the "_Dungeon"+hex(++_a) and "_Battle"+i idioms.
"""
import json
import os
import re
import shutil

from extract_spawns import room_hex, split_args

BASE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CODE = os.path.join(BASE, "extracted", "code")

def theme_files():
    sounds = json.load(open(os.path.join(BASE, "extracted", "meta", "sounds.json")))
    src = open(os.path.join(CODE, "gml_Script_Audio_Create.gml"), encoding="utf-8").read()
    themes = {}
    by_name = {s["Name"]: i for i, s in enumerate(sounds)}
    cur = None
    cur_asset = None   # last `_val = asset_get_index("...")` name (W4: _FileSelect
                       # registers its Default body via _val, Audio_Create.gml:2035-2038)
    a_counter = 0
    battle_i = 0
    town = None
    for line in src.splitlines():
        line = line.strip()
        m = re.match(r'(?:var )?_town_name = "([^"]+)";', line)
        if m:
            town = m.group(1)
            continue
        if line == "_theme = _town_name;" and town:
            cur = town
            continue
        # (?:var )? matters: the FIRST theme is `var _theme = "_GannonLaugh";`
        # (Audio_Create.gml:139) — without it that theme is silently dropped
        # (RESEARCH_AUDIO.md §1.2 regex trap).
        m = re.match(r'(?:var )?_theme = "([^"]+)";', line)
        if m:
            cur = m.group(1)
            continue
        m = re.match(r'_theme = "([A-Za-z_]+)" \+ hex_str\(\+\+_a\);', line)
        if m:
            a_counter += 1
            cur = "%s%X" % (m.group(1), a_counter)
            continue
        if re.match(r'_a = 0;', line):
            a_counter = 0
            continue
        m = re.match(r'_theme = "_Battle" \+ hex_str\(_i\);', line)
        if m:
            battle_i += 1
            # GM hex_str zero-pads to even length ("_Battle01"/"_Battle02");
            # the port normalizes 01 -> "_Battle1" but keeps "_Battle02"
            # (the code-forced Bulblin-undisguised theme) GM-named
            cur = "_Battle1" if battle_i == 1 else "_Battle%02X" % battle_i
            continue
        m = re.match(r'(?:var )?_val = asset_get_index\("([^"]+)"\);', line)
        if m:
            cur_asset = m.group(1)
            continue
        # `_val`-indirect Default rows (the _FileSelect idiom): resolve the
        # tracked asset name through sounds.json.
        m = re.match(r'add_sound_data\(_val, ([0-9.]+), _theme, "_Default"(?:, (\d+))?\)', line)
        if m and cur and cur not in themes and cur_asset in by_name:
            intro = int(m.group(2)) if m.group(2) else None
            themes[cur] = {
                "file": sounds[by_name[cur_asset]]["File"],
                "vol": float(m.group(1)),
                "intro": sounds[intro]["File"] if intro is not None else None,
            }
            continue
        m = re.match(r'add_sound_data\((\d+), ([0-9.]+), _theme, "_Default"(?:, (\d+))?\)', line)
        if m and cur and cur not in themes:
            body = int(m.group(1))
            intro = int(m.group(3)) if m.group(3) else None
            themes[cur] = {
                "file": sounds[body]["File"],
                "vol": float(m.group(2)),
                "intro": sounds[intro]["File"] if intro is not None else None,
            }
    # _Battle02 is registered inside a real GML `for` loop (Audio_Create.gml:
    # 2248-2277), so the line-scan above only catches iteration 1 (_Battle1).
    # Its Default row is the SAME body/vol as _Battle1 (add_sound_data(22, 1,
    # _theme, "_Default"), :2281 — sound 22 mus_Battle_Main_1a, no intro).
    if "_Battle1" in themes:
        themes.setdefault("_Battle02", dict(themes["_Battle1"]))
    return themes


def room_music():
    """room -> theme, the rooms with the "_SceneMusicThemeException01" tag
    (set_rm_data.gml:292-300, read by Audio_Room_Start.gml:45), and room -> "House" or
    "Outside" (`<room>_Town_House`, `_Town_Outside`: Audio_Room_Start.gml:115,
    p_Room_Start.gml:193-200; most rooms of a town have neither). RoomData_Create.gml is
    followed line by line through the rm_data_init_* scripts it calls, because mus0, mus1
    and _town_name1 keep their value from room to room."""
    env = {}
    rooms = {}
    exc = set()
    kinds = {}

    def value(expr):
        out = []
        for part in expr.split(" + "):
            part = part.strip()
            if part.startswith('"'):
                out.append(part.strip('"'))
            elif part.startswith("Audio."):
                m = re.search(r"^%s = add_sound_data\((\d+)" % part[6:], audio, re.M)
                out.append(m.group(1))                 # a sound's number, no theme
            else:
                out.append(env.get(part, part))
        return "".join(out)

    def theme_of(area, music):
        if "_Dungeon" in music:                        # set_rm_data.gml:313-317
            num = "ABCDEFGH".index(area[5]) + 1 if area.startswith("_Palc") else 1
            return "_Dungeon%X" % num
        return "_Battle1" if music == "_Battle01" else music    # the registry's name

    def run(script):
        path = os.path.join(CODE, "gml_Script_%s.gml" % script)
        for line in open(path, encoding="utf-8"):
            line = line.strip()
            m = re.match(r"^(rm_data_init_\w+)\(\);", line)
            if m:
                run(m.group(1))
                continue
            m = re.match(r"^(?:var )?(area|area_\w+|mus0|mus1|MUS_\w+|_town_name1|rm_num) = ([^;]+);", line)
            if m:
                env[m.group(1)] = value(m.group(2))
                continue
            m = re.match(r'^ds_map_set\(g\.dm_rm, rm \+ "_Town" \+ "_(House|Outside)", 1\);', line)
            if m:
                kinds[env["area"] + room_hex(int(env["rm_num"]))] = m.group(1)
                continue
            if not line.startswith("set_rm_data(area + hex_str(rm_num),"):
                continue
            area = env["area"]
            args = split_args(line[len("set_rm_data("):line.rindex(")")])
            room = area + room_hex(int(env["rm_num"]))
            if args[1] != "-1":
                rooms[room] = theme_of(area, value(args[1]))
            if '"_SceneMusicThemeException01"' in args:
                exc.add(room)

    audio = open(os.path.join(CODE, "gml_Script_Audio_Create.gml"), encoding="utf-8").read()
    run("RoomData_Create")
    return rooms, exc, kinds


# Themes started by CODE, not by room data (never appear in set_rm_data):
# _Boss01 = Boss_play_battle_music (Boss_update_start seal — BOSS_CHAIN_PLAN §6.2);
# _Boss_Explode = the boss-death jingle (Audio_Create:207, boss Phase 6);
# _Ganon1/2/3 + _ShadowBoss01/02 = per-boss MusicBattle themes passed at boss
# init (Ganon1_init1.gml:143, Ganon2_init1.gml:9, Ganon3_init1.gml:89,
# ShadowBoss_init2.gml:30-39 — Boss_set_MusicBattle_props);
# _ContinueSave = the death CONTINUE/SAVE screen force
# (Audio_Room_Start.gml:28-31). _Title/_FileSelect (W4 title lane): the B-rooms
# never appear in set_rm_data's tile scan (rmB_* have no rm_data_init), so the
# SceneDirector starts them by code — _Title = add_sound_data(6,1,_theme,
# "_Default",5) (Audio_Create.gml:1985, body mus_Title_Body_1a + intro
# mus_Title_Intro_1a), _FileSelect registered at Audio_Create.gml:2033.
# The six per-area overworld themes are picked by CODE from the area name at
# Link's OW cell (Audio_Room_Start.gml:63-89), not by a room's set_rm_data, so
# only the areas that happen to host a side-scroll room (MazeIsland/Standard/
# ValleyOfDeath) reach the room scan. List all six here so main.gd's OW music
# switch can resolve every theme. All share mus_Overworld_Body_1a on the Default
# set (already shipped), so no new file is copied.
CODE_TRIGGERED = ["_Boss01", "_Boss_Explode", "_Ganon1", "_Ganon2", "_Ganon3",
                  "_ShadowBoss01", "_ShadowBoss02", "_ContinueSave",
                  "_Title", "_FileSelect",
                  # W8: Cutscene_GameEnd_1B starts the credits roll by code
                  # (Cutscene_GameEnd_1B_update.gml:200-232; Default set =
                  # sound 36 mus_End_Credits_1a, Audio_Create.gml:2502-2504,
                  # no intro -> loops as the room body)
                  "_Credits",
                  "_Overworld_Standard", "_Overworld_DeathMountain",
                  "_Overworld_MazeIsland", "_Overworld_ValleyOfDeath",
                  "_Overworld_Dragmire", "_Overworld_Makarrha",
                  # TownB unparked (CUCCO_TOWNB_PLAN X2): undisguised Bulblin
                  # forces _Battle02 by code (Audio_Room_Start.gml:34-37;
                  # Default body = sound 22 mus_Battle_Main_1a, same file as
                  # _Battle1 — Audio_Create.gml:2281)
                  "_Battle02",
                  # MiniGameA_init.gml:5, NPC_B_init.gml:131
                  "_Minigame01",
                  # Audio_Room_Start.gml:38-41, the ending room in the second quest
                  "_WakeZelda2"]


def main():
    themes = theme_files()
    rooms, exc_rooms, kinds = room_music()
    used = sorted(set(rooms.values()) | set(CODE_TRIGGERED))
    print(f"themes with default files: {len(themes)}; rooms: {len(rooms)}; used themes: {used[:20]}")
    os.makedirs(os.path.join(BASE, "godot", "assets", "music"), exist_ok=True)
    resolved = {}
    missing = set()
    for t in used:
        if t in themes:
            resolved[t] = themes[t]
        else:
            missing.add(t)
    print("themes missing from registry:", sorted(missing))
    copied = 0
    for t, e in resolved.items():
        for key in ("file", "intro"):
            f = e.get(key)
            if f:
                src = os.path.join(BASE, "extracted", "sounds", f)
                dst = os.path.join(BASE, "godot", "assets", "music", f)
                if os.path.exists(src) and not os.path.exists(dst):
                    shutil.copy(src, dst)
                    copied += 1
    print(f"copied {copied} music files")
    print(f"exception rooms (_SceneMusicThemeException01): {len(exc_rooms)}")
    json.dump({"themes": resolved, "rooms": rooms,
               "exception_rooms": sorted(exc_rooms), "town_kinds": kinds},
              open(os.path.join(BASE, "godot", "data", "music.json"), "w"), indent=1)
    print("wrote godot/data/music.json")


if __name__ == "__main__":
    main()

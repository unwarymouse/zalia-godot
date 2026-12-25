"""Extract the FULL multi-set audio registry -> godot/data/audio_sets.json +
ship every alt-set file it references (OPTIONS_PARITY_PLAN SSPhase D).

GM model (Audio_Create.gml + add_sound_data.gml):
  every `add_sound_data(<body>, <vol>, _theme, <set>[, <intro>])` row writes
  dm[theme+set] (first-write-wins per theme+set, add_sound_data.gml:49-52) and
  appends to the theme's ordered _Track list; the _Track_Music sublist (rows
  whose file starts "mus", add_sound_data.gml:42-43) feeds the RANDOM pools and
  the AudioCustom page. get_audio_theme_track.gml resolves dm[theme+set] with
  the dm[theme+"_Default"] fallback.

Parse idioms (censused 2026-07-12; 622 rows, 513 non-Default):
  set arg   : "_StringLiteral" | _set_ZELDA2_FDS | _set_ZELDA1 (header vars)
  body arg  : numeric id | _val   (tracked `_val = asset_get_index("...")`)
  vol arg   : numeric | _VOL_*    (header vars; _VOL_WYNG2 = min(+0.15,1))
  intro arg : numeric id | max(0, asset_get_index("..."))
  theme     : same _theme idioms as extract_sounds.py (var-prefix trap,
              _town_name, "_Dungeon"+hex_str(++_a)) PLUS the battle for-loop
              (Audio_Create.gml:2249-...): a LITERAL 2-iteration `for` whose
              body is unrolled here -- pass _i keeps only its `case _i:` block,
              the shared tail rows register for BOTH _Battle1 and _Battle2.

Side registries (all cited):
  sets           dl_AUDIO_SETS order + _Audio_Set_Creator_Name (Create:24-129)
                 + _Random1/_RandomCustom appended (:124-129)
  exc01_sets     per-set _SceneMusicThemeException01 flags (:52-120)
  exc02_themes   per-theme _SceneMusicThemeException02 rows (:413-2798)
  exc01_assets   the _dl1 asset list (:2926-4013; RANDOM-set room redirect,
                 Audio_Room_Start.gml:47)
  exc02_assets   the _dl2 asset list (same region; also numeric-id adds)
  loop_windows   per-asset _Intro_Length/_Body_Length (:4020-4129, Wyng)
  rando1/rando2  per-asset _Rando_Value01/02 flags (:4130-...; RANDOM gates,
                 get_audio_theme_track_random.gml)
  loop0_files    per-asset `"_Loop", 0` overrides (:2873, Wyng credits)

Output godot/data/audio_sets.json:
  {sets:[{key,name}], exc01_sets:[], themes:{theme:{desc, alt:{set:
   {file,vol,intro}}, tracks:[{set,file,vol,intro,music}]}},
   music_themes:[ordered], exc02_themes:[], exc01_assets:[], exc02_assets:[],
   loop_windows:{file:[intro,body]}, rando1:[], rando2:[], loop0_files:[]}

Default entries are included in alt/tracks for uniform resolution; the script
ASSERTS they match godot/data/music.json + audio_themes.json (diff-gate).
"""
import json
import os
import re
import shutil

BASE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CODE = os.path.join(BASE, "extracted", "code")
SRC = os.path.join(BASE, "extracted", "sounds")
DST_SND = os.path.join(BASE, "godot", "assets", "sounds")
DST_MUS = os.path.join(BASE, "godot", "assets", "music")

# dl_AUDIO_SETS order (Audio_Create.gml:24-129; every asset gate passes -- the
# shipped build carries all sets) + display names, then the two RANDOM rows.
SETS = [
    ("_Default", "ZELDA II (NES)"),
    ("_Zelda2_FDS", "ZELDA II (FDS)"),
    ("_Nikos8BitStereo", "NIKOS 8BIT STEREO (Z2 8BS STYLE)"),
    ("_Zelda1", "THE LEGEND OF ZELDA 1"),
    ("_IsabelleChiming", "ISABELLE CHIMING (VRC6 OST)"),
    ("_SteelCrescent", "Nomaph"),
    ("_SteelCrescent2", "Nomaph - ALT"),
    ("_SteelCrescent3", "Nomaph - NES PLUS"),
    ("_SteelCrescent4", "Nomaph - SKUG"),
    ("_SteelCrescent5", "Nomaph - SYNTH"),
    ("_Wyng", "WYNG - ORCHESTRAL SOUNDTRACK"),
    ("_Random1", "RANDOM"),
    ("_RandomCustom", "RANDOM-CUSTOM"),
]
# sets whose _SceneMusicThemeException01 flag is registered (Create:52-120).
# _Castlevania2/_IsabelleChiming2 are flagged too but never cycle-reachable.
EXC01_SETS = ["_IsabelleChiming", "_IsabelleChiming2", "_SteelCrescent",
              "_SteelCrescent2", "_SteelCrescent3", "_SteelCrescent4",
              "_SteelCrescent5", "_Wyng", "_Castlevania2"]

SET_VARS = {"_set_ZELDA1": "_Zelda1", "_set_ZELDA2_FDS": "_Zelda2_FDS"}

ROW = re.compile(
    r'add_sound_data\((\d+|_val),\s*([0-9.]+|_VOL_\w+|max\(_VOL_\w+, [0-9.]+\)),'
    r'\s*_theme,\s*'
    r'("(?:[^"]+)"|_set_\w+)(?:,\s*(\d+|max\(0, asset_get_index\("([^"]+)"\)\)))?\)')
BATTLE_FOR = 'for (_i = 1; _i <= 2; _i++)'


def unroll_battle(lines, start):
    """Return (unrolled_lines, next_index) for the literal battle for-loop at
    `start` (Audio_Create.gml:2249). Pass _i keeps its own `case _i:` block;
    everything else in the loop body runs for both _Battle1 and _Battle2."""
    depth = 0
    body = []
    i = start + 1                       # the `{` line
    while i < len(lines):
        ln = lines[i]
        depth += ln.count("{") - ln.count("}")
        body.append(ln)
        i += 1
        if depth <= 0 and len(body) > 1:
            break
    out = []
    for it in (1, 2):
        case = None                     # None = shared, else the active case
        for ln in body:
            m = re.match(r'case (\d+):', ln)
            if m:
                case = int(m.group(1))
                continue
            if ln == "break;":
                case = None
                continue
            if case is not None and case != it:
                continue
            if ln == '_theme = "_Battle" + hex_str(_i);':
                out.append('_theme = "_Battle%X";' % it)
                continue
            if ln == 'ds_map_set(dm, _theme + "_Description", "BATTLE " + string(_i));':
                out.append('ds_map_set(dm, _theme + "_Description", "BATTLE %d");'
                           % it)
                continue
            out.append(ln)
    return out, i


def parse(sounds):
    names = {e["Name"]: i for i, e in enumerate(sounds)}
    src = open(os.path.join(CODE, "gml_Script_Audio_Create.gml"),
               encoding="utf-8").read()
    vols = {}                    # _VOL_* header vars (Audio_Create.gml:7-15)
    themes = {}                  # theme -> {desc, alt:{set:entry}, tracks:[]}
    order = []                   # theme first-registration order
    music_order = []             # theme first-MUSIC-registration order
    exc02_themes = []
    exc01_assets, exc02_assets = [], []
    rando1, rando2 = [], []
    loop0 = []
    pend_len = {}                # asset file -> [intro_len, body_len]
    st = {"cur": None, "a": 0, "town": None, "val": None}
    stats = {"rows": 0, "unmatched": []}

    def handle(line):
        m = re.match(r'var (_VOL_\w+) = ([0-9.]+);', line)
        if m:
            vols[m.group(1)] = float(m.group(2))
            return
        m = re.match(r'var (_VOL_\w+) = min\((_VOL_\w+) \+ ([0-9.]+), 1\);', line)
        if m:
            vols[m.group(1)] = min(vols[m.group(2)] + float(m.group(3)), 1.0)
            return
        m = re.match(r'(?:var )?_town_name = "([^"]+)";', line)
        if m:
            st["town"] = m.group(1)
            return
        if line == "_theme = _town_name;" and st["town"]:
            st["cur"] = st["town"]
            return
        m = re.match(r'(?:var )?_theme = "([^"]+)";', line)
        if m:
            st["cur"] = m.group(1)
            return
        m = re.match(r'_theme = "([A-Za-z_]+)" \+ hex_str\(\+\+_a\);', line)
        if m:
            st["a"] += 1
            st["cur"] = "%s%X" % (m.group(1), st["a"])
            return
        if re.match(r'_a = 0;', line):
            st["a"] = 0
            return
        if re.match(r'_theme = ds_map_find_value', line):
            st["cur"] = None       # the Qualified-init loop (Create:2880-2889)
            return
        m = re.match(r'(?:var )?_val = asset_get_index\("([^"]+)"\);', line)
        if m:
            st["val"] = names.get(m.group(1))
            return
        # ---- side registries -------------------------------------------------
        if re.match(r'ds_map_set\(dm, "_SceneMusicThemeException02" \+ _theme, 1\);',
                    line):
            if st["cur"] and st["cur"] not in exc02_themes:
                exc02_themes.append(st["cur"])
            return
        m = re.match(r'ds_map_set\(dm, _theme \+ "_Description", "([^"]+)"\);', line)
        if m and st["cur"]:
            t = themes.setdefault(st["cur"], {"desc": None, "alt": {}, "tracks": []})
            if t["desc"] is None:
                t["desc"] = m.group(1)
            if st["cur"] not in order:
                order.append(st["cur"])
            return
        m = re.match(r'ds_list_add\((_dl1|_dl2)((?:, (?:_val|\d+))+)\);', line)
        if m:
            tgt = exc01_assets if m.group(1) == "_dl1" else exc02_assets
            for arg in re.findall(r'(_val|\d+)', m.group(2)):
                sid = st["val"] if arg == "_val" else int(arg)
                if sid is not None:
                    fn = sounds[sid]["File"]
                    if fn not in tgt:
                        tgt.append(fn)
            return
        m = re.match(r'ds_map_set\(dm, audio_get_name\(_val\) \+ "(_Intro|_Body)" '
                     r'\+ "_Length", ([0-9.]+)\);', line)
        if m and st["val"] is not None:
            fn = sounds[st["val"]]["File"]
            pend_len.setdefault(fn, [0.0, 0.0])
            pend_len[fn][0 if m.group(1) == "_Intro" else 1] = float(m.group(2))
            return
        m = re.match(r'ds_map_set\(dm, audio_get_name\(_val\) \+ (_dk1|_dk2), 1\);',
                     line)
        if m and st["val"] is not None:
            fn = sounds[st["val"]]["File"]
            tgt = rando1 if m.group(1) == "_dk1" else rando2
            if fn not in tgt:
                tgt.append(fn)
            return
        if re.match(r'ds_map_set\(dm, audio_get_name\(_val\) \+ "_Loop", 0\);',
                    line):
            if st["val"] is not None:
                fn = sounds[st["val"]]["File"]
                if fn not in loop0:
                    loop0.append(fn)
            return
        # ---- registry rows ---------------------------------------------------
        if "add_sound_data(" not in line:
            return
        m = ROW.match(line)
        if not m:
            if re.match(r'add_sound_data\([^,]+,[^,]+, _theme', line):
                stats["unmatched"].append(line)      # theme row the regex missed
            return
        if st["cur"] is None:
            return
        cur = st["cur"]
        body = st["val"] if m.group(1) == "_val" else int(m.group(1))
        if body is None:
            return                        # asset gate would have failed
        va = m.group(2)
        mm = re.match(r'max\((_VOL_\w+), ([0-9.]+)\)', va)
        if mm:                            # max(_VOL_STCR, 0.8) idiom
            vol = max(vols[mm.group(1)], float(mm.group(2)))
        else:
            vol = vols[va] if va.startswith("_VOL_") else float(va)
        vol = max(0.0, min(vol, 1.0))     # add_sound_data.gml:6 clamp
        sarg = m.group(3)
        sset = SET_VARS[sarg] if sarg in SET_VARS else sarg.strip('"')
        intro = None
        if m.group(4):
            if m.group(5):                # max(0, asset_get_index("..."))
                intro = names.get(m.group(5))
            else:
                intro = int(m.group(4))
                if intro == 0:
                    intro = None
        stats["rows"] += 1
        t = themes.setdefault(cur, {"desc": None, "alt": {}, "tracks": []})
        if cur not in order:
            order.append(cur)
        fn = sounds[body]["File"]
        is_mus = sounds[body]["Name"].startswith("mus")
        if is_mus and cur not in music_order:
            music_order.append(cur)
        entry = {"file": fn, "vol": vol,
                 "intro": sounds[intro]["File"] if intro is not None else None}
        if sset not in t["alt"]:          # first write wins per theme+set
            t["alt"][sset] = entry
        t["tracks"].append({"set": sset, "file": fn, "vol": vol,
                            "intro": entry["intro"], "music": 1 if is_mus else 0})

    lines = [ln.strip() for ln in src.splitlines()]
    i = 0
    while i < len(lines):
        if lines[i] == BATTLE_FOR:
            body, i = unroll_battle(lines, i)
            for ln in body:
                handle(ln)
            continue
        handle(lines[i])
        i += 1

    loop_windows = {k: v for k, v in pend_len.items() if v[0] or v[1]}
    reg = {
        "sets": [{"key": k, "name": n} for k, n in SETS],
        "exc01_sets": EXC01_SETS,
        "themes": {k: themes[k] for k in order},
        "music_themes": music_order,
        "exc02_themes": exc02_themes,
        "exc01_assets": exc01_assets,
        "exc02_assets": exc02_assets,
        "loop_windows": loop_windows,
        "rando1": rando1,
        "rando2": rando2,
        "loop0_files": loop0,
    }
    return reg, stats


def main():
    sounds = json.load(open(os.path.join(BASE, "extracted", "meta", "sounds.json")))
    reg, stats = parse(sounds)
    themes = reg["themes"]
    n_rows = sum(len(t["tracks"]) for t in themes.values())
    n_alt = sum(1 for t in themes.values() for tr in t["tracks"]
                if tr["set"] != "_Default")
    print(f"themes: {len(themes)}  rows: {n_rows}  non-Default rows: {n_alt}  "
          f"music themes: {len(reg['music_themes'])}")
    if stats["unmatched"]:
        print(f"UNMATCHED theme rows ({len(stats['unmatched'])}):")
        for ln in stats["unmatched"]:
            print("  ", ln)
        raise SystemExit("regex missed registry rows")

    # ---- diff-gate: Default entries must match the shipped registries --------
    music = json.load(open(os.path.join(BASE, "godot", "data", "music.json")))
    at = json.load(open(os.path.join(BASE, "godot", "data", "audio_themes.json")))
    bad = []
    for t, e in music["themes"].items():
        # music.json has the original's name (hex_str(2) = "02", Audio_Create.gml:2250)
        d = themes.get({"_Battle02": "_Battle2"}.get(t, t), {}).get("alt", {}).get("_Default")
        if d is None or d["file"] != e["file"] or d["vol"] != e["vol"] \
                or d["intro"] != e.get("intro"):
            bad.append(("music.json", t, e, d))
    for t, e in at.items():
        d = themes.get(t, {}).get("alt", {}).get("_Default")
        if d is None or d["file"] != e["file"] or d["vol"] != e["vol"]:
            bad.append(("audio_themes.json", t, e, d))
    if bad:
        for b in bad:
            print("DIFF-GATE MISMATCH:", b)
        raise SystemExit("Default entries diverge from the shipped registries")
    print("diff-gate OK: every Default entry matches music.json/audio_themes.json")

    # ---- copy the referenced alt files ---------------------------------------
    os.makedirs(DST_SND, exist_ok=True)
    os.makedirs(DST_MUS, exist_ok=True)
    need = set()
    for t in themes.values():
        for tr in t["tracks"]:
            need.add(tr["file"])
            if tr["intro"]:
                need.add(tr["intro"])
    copied, missing = 0, []
    for fn in sorted(need):
        if os.path.exists(os.path.join(DST_SND, fn)) \
                or os.path.exists(os.path.join(DST_MUS, fn)):
            continue
        src = os.path.join(SRC, fn)
        if not os.path.exists(src):
            missing.append(fn)
            continue
        dst = DST_MUS if fn.startswith("mus") else DST_SND
        shutil.copy(src, os.path.join(dst, fn))
        copied += 1
    print(f"referenced files: {len(need)}  copied new: {copied}")
    if missing:
        print("MISSING FROM extracted/sounds:", missing)

    out = os.path.join(BASE, "godot", "data", "audio_sets.json")
    json.dump(reg, open(out, "w"), indent=1)
    print(f"wrote {out}")
    print("REMINDER: run Q:/godot_v4.7/Godot_v4.7-stable_win64_console.exe "
          "--headless --path godot --import for the new wav/ogg")


if __name__ == "__main__":
    main()

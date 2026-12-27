"""Pack an exported ZALiA.exe with everything a player or modder gets (docs/MODDING.txt).

    python scripts/make_release.py <exported ZALiA.exe> <new zip>

ZALiA/ZALiA.exe
ZALiA/MODDING.txt
ZALiA/ZALiA Editor.bat            ZALiA.exe --edit
ZALiA/mods/example                a small adventure, made by godot/tools/make_example_mod.gd
ZALiA/licenses                    docs/licenses: of the engine (scripts/write_licenses.gd) and of the original game; both ask for it
ZALiA/rm_tile_data, ow_tile_data   the maps; their tilesets point to ZALiA/tiled, so that Tiled finds them
ZALiA/data                         the tables, those that stand in one line written out
ZALiA/tiled                        a .tsx and its picture for every tileset the maps name
ZALiA/assets                       empty: pictures, sounds and music put here take the place of the built-in ones
ZALiA/custom_*                     empty: the original's two folders
ZALiA/assets_original.zip          the built-in pictures and sounds (without the 270 MB of music), to start from
The game sees that maps and tables are unchanged (core/mod_files.gd) and uses its own.
"""
import io
import json
import os
import re
import sys
import time
import zipfile

from PIL import Image

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
GODOT = os.path.join(ROOT, "godot")
TILESETS = os.path.join(GODOT, "assets", "tilesets")
# not for editing: pictures packed as text, or lists that the game fills up by itself
SKIP_TABLES = {"wall_data.json", "tile_walls.json", "tilesets_manifest.json", "entity_kinds.json", "entity_pictures.json", "entity_values.json"}
SKIP_ASSETS = {"music", "sounds_all", "icon", "editor"}


def read_json(path: str):
    with open(path, encoding="utf-8-sig") as f:
        return json.load(f)


def flat(v) -> str:
    return json.dumps(v, ensure_ascii=False)


def write_out(v, ind: str = "") -> str:
    """JSON with one entry in a line; short things without a table in them stay together."""
    if not isinstance(v, (dict, list)) or not v:
        return flat(v)
    items = v.values() if isinstance(v, dict) else v
    if len(flat(v)) <= 100 and (ind or isinstance(v, list)) and not any(isinstance(x, dict) for x in items):
        return flat(v)
    deep = ind + " "
    if isinstance(v, dict):
        rows = ["%s%s: %s" % (deep, flat(k), write_out(x, deep)) for k, x in v.items()]
    else:
        rows = [deep + write_out(x, deep) for x in v]
    a, b = "{}" if isinstance(v, dict) else "[]"
    return "%s\n%s\n%s%s" % (a, ",\n".join(rows), ind, b)


def aliases() -> dict:
    """tile_db.gd ALIASES: tilesets that are another one in other colours"""
    src = open(os.path.join(GODOT, "scripts", "tile_db.gd"), encoding="utf-8").read()
    return dict(re.findall(r'"(\w+)": "(\w+)"', re.search(r"const ALIASES := \{(.*?)\n\}", src, re.S)[1]))


def tiled_sets(names: dict) -> dict:
    """file in tiled/ -> bytes. names: tileset -> size of a tile in the maps that use it"""
    out, alias = {}, aliases()
    for name, px in sorted(names.items()):
        path = os.path.join(TILESETS, alias.get(name, name) + ".png")
        if os.path.exists(path):
            raw = open(path, "rb").read()
        else:                                  # an aid of the author's that did not come with the game
            buf = io.BytesIO()
            Image.new("RGBA", (16 * px, 16 * px), (0, 0, 0, 0)).save(buf, "PNG")
            raw = buf.getvalue()
        w, h = Image.open(io.BytesIO(raw)).size
        if "16x16" in name or w >= 256:
            px = 16
        elif "8x8" in name:
            px = 8
        out[name + ".png"] = raw
        out[name + ".tsx"] = (
            '<?xml version="1.0" encoding="UTF-8"?>\n'
            '<tileset version="1.10" tiledversion="1.11.2" name="%s" tilewidth="%d" tileheight="%d" '
            'tilecount="%d" columns="%d">\n <image source="%s.png" width="%d" height="%d"/>\n</tileset>\n'
            % (name, px, px, (w // px) * (h // px), w // px, name, w, h)).encode()
    return out


KEPT = re.compile(r"\.(bak|txt|tmp|(damaged|outside)\d*)$")   # what the editor puts beside the files of a mod


def main(exe: str, target: str) -> None:
    if os.path.exists(target):
        sys.exit("%s is there already" % target)
    files, names = {}, {}
    data = os.path.join(GODOT, "data")
    for sub in ("rm_tile_data", "ow_tile_data"):
        for d, _, fs in os.walk(os.path.join(data, sub)):
            for f in sorted(fs):
                rel = os.path.relpath(os.path.join(d, f), data).replace("\\", "/")
                if not f.endswith(".json") or (sub == "ow_tile_data" and "OvrwA_" not in f):
                    continue
                m = read_json(os.path.join(d, f))
                for t in m["tilesets"]:
                    name = os.path.basename(t["source"])[:-4]
                    names[name] = min(names.get(name, 99), m["tilewidth"])
                    t["source"] = "../" * rel.count("/") + "tiled/%s.tsx" % name
                files[rel] = json.dumps(m, ensure_ascii=False, separators=(",", ":")).encode()
    for f in sorted(os.listdir(data)):
        if f.endswith(".json") and f not in SKIP_TABLES:
            text = open(os.path.join(data, f), encoding="utf-8-sig").read()
            if text.count("\n") < 10:
                v = json.loads(text)
                text = write_out(v) + "\n"
                assert json.loads(text) == v and flat(json.loads(text)) == flat(v), f
            files["data/" + f] = text.encode()
    for f, raw in tiled_sets(names).items():
        files["tiled/" + f] = raw
    docs = ("MODDING.txt", "licenses/GODOT.txt", "licenses/ZALiA.txt")
    for f in docs:
        files[f] = open(os.path.join(ROOT, "docs", f), encoding="utf-8").read().replace("\n", "\r\n").encode()
    files["ZALiA Editor.bat"] = b'@start "" "%~dp0ZALiA.exe" --edit\r\n'
    for d, _, fs in os.walk(os.path.join(ROOT, "mods", "example")):
        for f in sorted(fs):
            if not KEPT.search(f):
                path = os.path.join(d, f)
                files[os.path.relpath(path, ROOT).replace("\\", "/")] = open(path, "rb").read()

    inner = io.BytesIO()
    with zipfile.ZipFile(inner, "w", zipfile.ZIP_DEFLATED) as z:
        for d, ds, fs in os.walk(os.path.join(GODOT, "assets")):
            rel = os.path.relpath(d, GODOT).replace("\\", "/")
            if rel.count("/") == 1 and rel.split("/")[1] in SKIP_ASSETS:
                ds[:] = []
                continue
            for f in sorted(fs):
                if not f.endswith(".import"):
                    z.write(os.path.join(d, f), rel + "/" + f)
    part = target + ".tmp"                     # only a whole zip gets the name
    try:
        with zipfile.ZipFile(part, "w", zipfile.ZIP_DEFLATED, compresslevel=6) as z:
            z.write(exe, "ZALiA/ZALiA.exe")
            for f, raw in files.items():
                z.writestr("ZALiA/" + f, raw)
            z.writestr("ZALiA/assets_original.zip", inner.getvalue(), zipfile.ZIP_STORED)
            for d in ("assets", "custom_playercharacter_graphics", "custom_dungeon_graphics"):
                e = zipfile.ZipInfo("ZALiA/%s/" % d, time.localtime()[:6])
                e.external_attr = 0o40755 << 16 | 0x10
                z.writestr(e, "")
        os.rename(part, target)
    finally:
        if os.path.exists(part):
            os.remove(part)
    print("%s: %d files, %.0f MB; %d tilesets for Tiled, %.1f MB of pictures and sounds" % (
        target, len(files) + 2, os.path.getsize(target) / 1e6, len(names), len(inner.getvalue()) / 1e6))


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])

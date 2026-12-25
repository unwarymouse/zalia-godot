#!/usr/bin/env python3
"""classify_sprite_gaps.py — turn the sprite gap census into a prioritized worklist.

For every UNREFERENCED extracted sprite (the 308 "gameplay candidates" from
extract_sprites.py), classify by fidelity payoff:
  P1 alt-pose for a PORTED enemy  — shares a family with a sprite already bundled
                                    in assets/enemies AND is referenced by GM code
  P2 effect / projectile
  P3 hazard / object / terrain
  P4 boss (extra poses / parts)
  P5 unported enemy (used by GM code, but the port has no bundled art for it)
  UI title/menu/inventory chrome
  CUT never referenced by any GM code (dead/editor/unused art) -> omit

"Referenced by GM code" = the sprite name appears in any extracted/code/*.gml,
which is the ground truth for whether the shipped game ever draws it.
Writes notes/SPRITE_ANIMATION_WORKLIST.md.  Read-only (no asset changes).
"""

import glob
import json
import os
import re
from collections import defaultdict

BASE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
EX_SPR = os.path.join(BASE, "extracted", "sprites")
# The SOURCE (ZALiA-src) references sprites by NAME. The decompiled extracted/code
# folds names to numeric indices (spr_Slog1 -> 244), so name-search there is useless.
SRC = os.path.join(BASE, "ZALiA-src")
ASSETS = os.path.join(BASE, "godot", "assets")
OUT = os.path.join(BASE, "notes", "SPRITE_ANIMATION_WORKLIST.md")

SKIP_DIRS = {"tilesets", "music", "sounds"}
OOS = ("spr_PCSkin", "spr_Castlevania", "spr_Placement", "spr_chicken", "spr_Cucco",
       "spr_Font", "spr_Rando", "spr_Editor", "spr_Debug", "spr_Title", "spr_FileSelect")

# curated family -> bucket for non-enemy art (leading alpha token after spr_)
EFFECT = {"GanonSkull", "Rising", "EnergyBall", "Explosion", "Fire", "Flame", "Aura",
          "Skull", "Wing", "Tornado", "Drop", "SpikeBall", "Balshot", "Projectile",
          "Fairy", "Lance", "Bubble", "Spark", "Beam", "Fireball", "Boomerang",
          "Boom", "Splash", "Poof", "Smoke", "Bolt", "Shot", "Flash"}
HAZARD = {"Spike", "Platform", "Switch", "Block", "Blcok", "Statue", "Fountain",
          "Column", "Pole", "Stone", "Doorway", "Locked", "kakusu", "Elevator",
          "PillarHead", "ItemContainer", "SignBoard", "Backwall", "Barrier",
          "Pushable", "Gate", "Bridge", "Chain", "Moai"}
BOSS = {"Barba", "Carock", "Ganon", "Gooma", "Helmethead", "Thunderbird",
        "Boss", "Rebonack", "Shadow", "Horsehead"}
UI = {"Item", "Button", "arrow", "CheckMark", "icon", "Menu", "Text", "Triforce",
      "copyright", "Game", "ColorGrid", "color", "Moon", "Heart", "Cursor",
      "Digit", "Number", "Box", "Frame", "Bar", "Map", "Logo", "Zelda", "Doll",
      "CandyCorn", "Word", "Letter", "SelectBox", "Selector"}


def family(name):
    m = re.match(r"spr_([A-Za-z]+)", name)
    return m.group(1) if m else name


def frames(name):
    return len(glob.glob(os.path.join(EX_SPR, name, "*.png")))


def main():
    # referenced base names split by asset dir (bundled_enemy_families = ported art)
    bundled_enemy_fams = set()
    referenced = set()
    for root, dirs, files in os.walk(ASSETS):
        dirs[:] = [d for d in dirs if d not in SKIP_DIRS]
        if os.path.basename(root) in SKIP_DIRS:
            continue
        for f in files:
            m = re.match(r"^(.*)_\d+\.png$", f)
            if not m:
                continue
            referenced.add(m.group(1))
            if os.path.basename(root) == "enemies":
                bundled_enemy_fams.add(family(m.group(1)))

    all_ex = sorted(d for d in os.listdir(EX_SPR) if os.path.isdir(os.path.join(EX_SPR, d)))
    candidates = [n for n in all_ex if n not in referenced and not n.startswith(OOS)]

    # a family is a REAL ported enemy only if the game actually SPAWNS it (bundled
    # art alone over-claims -- e.g. spr_Slime is bundled but never spawned = cut).
    sp = json.load(open(os.path.join(BASE, "godot", "data", "spawns.json"), encoding="utf-8"))
    # GM abbreviates object names (Moblin -> MoblA), so match on a 4-char stem of
    # the spawn obj's alpha prefix vs the sprite family (mobl==mobl, stal==stal),
    # which still drops cut families (slim has no spawn).
    spawned_stems = set()
    for coll in (sp.get("rooms", {}), sp.get("tiles", {})):
        for rv in coll.values():
            for s in (rv.get("spawns") or []):
                if isinstance(s, dict) and s.get("obj"):
                    m = re.match(r"[A-Za-z]+", str(s["obj"]))
                    if m:
                        spawned_stems.add(m.group(0).lower()[:4])

    def is_spawned_enemy(fam):
        return fam.lower()[:4] in spawned_stems

    # code-reference map: sprite -> set(referencing source files). Scan the SOURCE
    # scripts + object event code (both name-based). Object files carry the object
    # name in the filename (<Obj>.object.gmx).
    src_files = (glob.glob(os.path.join(SRC, "scripts", "*.gml"))
                 + glob.glob(os.path.join(SRC, "objects", "*.object.gmx")))
    names_re = re.compile(r"\b(" + "|".join(re.escape(n) for n in candidates) + r")\b")
    used_in = defaultdict(set)
    for fp in src_files:
        try:
            txt = open(fp, encoding="utf-8-sig", errors="ignore").read()
        except OSError:
            continue
        # strip GM comments -- sprites referenced ONLY inside /* */ or // are dead
        # prototype art (e.g. Stallakk's Arm/Head/Chest live only in a comment block),
        # and must NOT count as "used by the shipped game".
        txt = re.sub(r"/\*.*?\*/", " ", txt, flags=re.S)
        txt = re.sub(r"//[^\n]*", " ", txt)
        tag = ("obj:" + os.path.basename(fp).split(".object.gmx")[0]) \
            if fp.endswith(".object.gmx") else os.path.basename(fp)
        for m in set(names_re.findall(txt)):
            used_in[m].add(tag)

    buckets = defaultdict(list)
    for n in candidates:
        fam = family(n)
        used = n in used_in
        # specific categories win before the generic "shares a family with a
        # bundled enemy sprite" fallback -- the port bundles hazard/effect/boss art
        # in assets/enemies too, so that fallback alone over-claims P1.
        if not used:
            buckets["CUT"].append(n)
        elif fam in BOSS:
            buckets["P4_boss"].append(n)
        elif fam in EFFECT:
            buckets["P2_effect"].append(n)
        elif fam in HAZARD:
            buckets["P3_hazard"].append(n)
        elif fam in UI:
            buckets["UI"].append(n)
        elif fam in bundled_enemy_fams and is_spawned_enemy(fam):
            buckets["P1_ported_enemy"].append(n)
        else:
            buckets["P5_unported_or_review"].append(n)

    def famroll(names):
        r = defaultdict(lambda: [0, 0])   # family -> [sprite_count, frame_count]
        for n in names:
            r[family(n)][0] += 1
            r[family(n)][1] += frames(n)
        return sorted(r.items(), key=lambda kv: -kv[1][1])

    def ref_objs(n):
        return sorted(f[4:] for f in used_in.get(n, ()) if f.startswith("obj:"))

    order = [
        ("P1_ported_enemy", "P1 — Alt-poses for ALREADY-PORTED enemies (highest payoff)"),
        ("P2_effect", "P2 — Effects / projectiles"),
        ("P4_boss", "P4 — Boss extra poses / parts"),
        ("P3_hazard", "P3 — Hazards / objects / terrain"),
        ("P5_unported_or_review", "P5 — Unported enemies / needs review (art + behavior)"),
        ("UI", "UI — title / menu / inventory chrome (low gameplay priority)"),
        ("CUT", "CUT — never referenced by GM code (dead/editor/unused art — SKIP)"),
    ]
    with open(OUT, "w", encoding="utf-8") as fp:
        fp.write("# Sprite animation worklist (classify_sprite_gaps.py)\n\n")
        fp.write("The %d unreferenced gameplay-candidate sprites from the gap census, "
                 "split by fidelity payoff. \"Used\" = referenced by GM code.\n\n" % len(candidates))
        fp.write("| Bucket | sprites | frames |\n|---|--:|--:|\n")
        for key, _ in order:
            ns = buckets.get(key, [])
            fp.write("| %s | %d | %d |\n" % (key, len(ns), sum(frames(n) for n in ns)))
        fp.write("\n")
        for key, title in order:
            ns = buckets.get(key, [])
            fp.write("## %s — %d sprites\n\n" % (title, len(ns)))
            if not ns:
                fp.write("_(none)_\n\n")
                continue
            fp.write("| family | sprites | frames | referencing objects |\n")
            fp.write("|---|--:|--:|---|\n")
            fam_objs = defaultdict(set)
            for n in ns:
                for o in ref_objs(n):
                    fam_objs[family(n)].add(o)
            for fam, (sc, fc) in famroll(ns):
                objs = ", ".join(sorted(fam_objs.get(fam, ()))[:6]) or "—"
                fp.write("| %s | %d | %d | %s |\n" % (fam, sc, fc, objs))
            fp.write("\n")

    print("=== classify_sprite_gaps.py ===  candidates:", len(candidates))
    for key, _ in order:
        ns = buckets.get(key, [])
        print("  %-24s %3d sprites  %4d frames" % (key, len(ns), sum(frames(n) for n in ns)))
    print("worklist ->", os.path.relpath(OUT, BASE))


if __name__ == "__main__":
    main()

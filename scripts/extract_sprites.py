#!/usr/bin/env python3
"""extract_sprites.py — repeatable, auditable sprite-frame copy + gap census.

Why this exists (EXTRACTION_FIDELITY_AUDIT.md): the decompiled `extracted/` is a
COMPLETE mirror of the source, but the port's sprite art was previously hand-copied
outside the extractor family — no single script owned it, so it was neither
repeatable nor auditable. That is how the Geldarm "wrong _WRB variant" slipped in
(both variants existed in extracted/; the port just pointed at the wrong one).

This script does three things, all read-mostly (it only ADDS frame files, never
deletes or overwrites):

 1. VERIFY — for every sprite the port references (assets/ + enemies.json +
    items.json), confirm `extracted/sprites/<name>/` exists with the full declared
    frame count. A referenced sprite that is MISSING or SHORT in extracted is a
    wrong-name / wrong-variant bug (the Geldarm class) -> reported as an ERROR.
 2. FILL — idempotently copy any missing frame PNGs for referenced sprites into
    their existing asset dir (copy-if-absent; existing files untouched).
 3. GAP CENSUS — classify every extracted sprite the port does NOT reference into
    OUT-OF-SCOPE (skins, editor markers, cucco, sprite-fonts, randomizer) vs
    GAMEPLAY-CANDIDATE (enemy/item/npc/hazard/boss art the port could still want),
    and write notes/SPRITE_GAP_REPORT.md so the real remaining animation content
    is a concrete, prioritizable list instead of a vague "~7% of frames".

Run: python scripts/extract_sprites.py   (idempotent; re-run any time)
"""

import json
import os
import re
import shutil
from collections import Counter

BASE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
EX_SPR = os.path.join(BASE, "extracted", "sprites")
ASSETS = os.path.join(BASE, "godot", "assets")
DATA = os.path.join(BASE, "godot", "data")
REPORT = os.path.join(BASE, "notes", "SPRITE_GAP_REPORT.md")

# Out-of-scope sprite families the port CORRECTLY omits (cosmetic / editor / cut).
# Absent sprites matching these are not gameplay gaps.
OOS_PREFIXES = [
    ("spr_PCSkin", "alt PC skins (cosmetic; only Link is ported)"),
    ("spr_Castlevania", "Castlevania crossover skins (cosmetic)"),
    ("spr_Placement", "GM editor placement markers (dev-time, not drawn in game)"),
    ("spr_chicken", "cucco (DEFERRED: cucco OUT)"),
    ("spr_Cucco", "cucco (DEFERRED: cucco OUT)"),
    ("spr_Font", "sprite fonts (port renders text via recolored gNN glyphs)"),
    ("spr_Rando", "randomizer (OUT of scope)"),
    ("spr_Editor", "editor / dev tooling"),
    ("spr_Debug", "debug / dev tooling"),
    ("spr_Title", "title screen (deferred UI)"),
    ("spr_FileSelect", "file-select screen (deferred UI)"),
]


def declared_frames(name):
    """Extracted frame PNGs for a sprite (auditor-verified == source declared)."""
    d = os.path.join(EX_SPR, name)
    if not os.path.isdir(d):
        return None
    return sorted(f for f in os.listdir(d) if re.match(r"^%s_\d+\.png$" % re.escape(name), f))


def referenced_sprites():
    """base_name -> target asset dir the port loads it from (or None = infer)."""
    refs = {}
    # (a) whatever already lives in assets/ is definitively referenced. Skip
    # tilesets/ (+ music/sounds) — those are separate asset classes sourced from
    # extracted/tilesets, not extracted/sprites, so they'd false-positive as
    # "missing sprites".
    SKIP_DIRS = {"tilesets", "music", "sounds"}
    for root, dirs, files in os.walk(ASSETS):
        dirs[:] = [d for d in dirs if d not in SKIP_DIRS]
        if os.path.basename(root) in SKIP_DIRS:
            continue
        for f in files:
            m = re.match(r"^(.*)_\d+\.png$", f)
            if m:
                refs.setdefault(m.group(1), root)
    # (b) enemies.json spr_a/spr_b -> assets/enemies
    ej = os.path.join(DATA, "enemies.json")
    if os.path.exists(ej):
        for e in json.load(open(ej, encoding="utf-8")).values():
            for k in ("spr_a", "spr_b"):
                if e.get(k):
                    refs.setdefault(e[k], os.path.join(ASSETS, "enemies"))
    # (c) items.json sprite -> assets/items
    ij = os.path.join(DATA, "items.json")
    if os.path.exists(ij):
        for it in json.load(open(ij, encoding="utf-8")).values():
            if isinstance(it, dict) and it.get("sprite"):
                refs.setdefault(it["sprite"], os.path.join(ASSETS, "items"))
    # (d) literal frame loads in GDScript, e.g.
    #   load("res://assets/enemies/spr_Fokka_Walk1_0.png")
    # so wiring an enemy's new animation poses AUTO-pulls their art on the next run
    # (closes the wire->extract loop; makes the sprite pipeline repeatable).
    gd_re = re.compile(r"res://assets/(\w+)/(\w+)_\d+\.png")
    for root, _dirs, files in os.walk(os.path.join(BASE, "godot")):
        if os.sep + ".godot" in root:
            continue
        for f in files:
            if not f.endswith(".gd"):
                continue
            try:
                txt = open(os.path.join(root, f), encoding="utf-8", errors="ignore").read()
            except OSError:
                continue
            for d, name in gd_re.findall(txt):
                if d not in SKIP_DIRS:
                    refs.setdefault(name, os.path.join(ASSETS, d))
    return refs


def is_oos(name):
    for pref, why in OOS_PREFIXES:
        if name.startswith(pref):
            return why
    return None


def main():
    refs = referenced_sprites()
    missing, short, filled = [], [], []

    for name, target in sorted(refs.items()):
        if is_oos(name):
            continue                                  # don't fill cosmetic/font art
        frames = declared_frames(name)
        if frames is None:
            missing.append(name)                      # referenced but NOT in extracted (variant/name bug)
            continue
        have = {f for f in os.listdir(target)} if os.path.isdir(target) else set()
        present = sum(1 for f in frames if f in have)
        if present < len(frames):
            short.append((name, present, len(frames)))
            os.makedirs(target, exist_ok=True)
            for f in frames:
                if f not in have:
                    shutil.copy(os.path.join(EX_SPR, name, f), os.path.join(target, f))
                    filled.append(os.path.join(os.path.basename(target), f))

    # gap census over every extracted sprite the port does not reference
    all_ex = sorted(d for d in os.listdir(EX_SPR) if os.path.isdir(os.path.join(EX_SPR, d)))
    absent = [n for n in all_ex if n not in refs]
    oos, candidates = [], []
    for n in absent:
        why = is_oos(n)
        (oos if why else candidates).append((n, len(declared_frames(n) or []), why))

    # candidate prefix rollup (the actionable gameplay art)
    cbuck = Counter()
    for n, _fc, _ in candidates:
        m = re.match(r"^(spr_[A-Za-z]+)", n)
        cbuck[m.group(1) if m else n] += 1

    os.makedirs(os.path.dirname(REPORT), exist_ok=True)
    with open(REPORT, "w", encoding="utf-8") as fp:
        fp.write("# Sprite gap report (extract_sprites.py)\n\n")
        fp.write("Repeatable audit of `extracted/sprites` vs what the Godot port bundles.\n\n")
        fp.write("## Referenced-sprite integrity\n")
        fp.write("- Referenced sprites (assets + enemies.json + items.json): **%d**\n" % len(refs))
        fp.write("- MISSING from extracted (wrong name/variant — the Geldarm class): **%d**\n" % len(missing))
        for n in missing:
            fp.write("  - `%s`\n" % n)
        fp.write("- Filled (frames copied this run): **%d** across %d sprites\n" % (len(filled), len(short)))
        for n, p, t in short:
            fp.write("  - `%s`  %d -> %d frames\n" % (n, p, t))
        fp.write("\n## Gap census — extracted sprites the port does NOT reference: %d\n" % len(absent))
        fp.write("### Out-of-scope (correctly omitted): %d sprites\n" % len(oos))
        ob = Counter()
        for n, _fc, why in oos:
            ob[why] += 1
        for why, c in ob.most_common():
            fp.write("- %d — %s\n" % (c, why))
        fp.write("\n### GAMEPLAY CANDIDATES (real remaining art, prioritize): %d sprites\n" % len(candidates))
        fp.write("Prefix rollup:\n\n")
        for k, v in cbuck.most_common():
            fp.write("- **%s** — %d sprites\n" % (k, v))
        fp.write("\nFull candidate list (name — frames):\n\n")
        for n, fc, _ in sorted(candidates):
            fp.write("- `%s` (%d)\n" % (n, fc))

    print("=== extract_sprites.py ===")
    print("referenced sprites          :", len(refs))
    print("MISSING from extracted (bug):", len(missing), missing if missing else "")
    print("filled frames this run      :", len(filled), "across", len(short), "sprites")
    print("absent (unreferenced)       :", len(absent),
          "(%d out-of-scope, %d gameplay candidates)" % (len(oos), len(candidates)))
    print("top gameplay-candidate prefixes:", dict(cbuck.most_common(10)))
    print("report ->", os.path.relpath(REPORT, BASE))


if __name__ == "__main__":
    main()

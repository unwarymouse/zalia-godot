"""Generate godot/data/enemies.json for the minor-enemy roster.

Sprites come from meta/objects.json (each object's default sprite); animation
pairs are derived by naming convention (...1/...2 or ..._1a/_1b) and verified
against extracted/sprites. Archetype/palette/vitals are hand-tuned per type
(walk = ground chaser, hop = bot-style hopper, float = giru-style hover).
"""
import json
import os
import re
import shutil

BASE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SPR = os.path.join(BASE, "extracted", "sprites")
CODE = os.path.join(BASE, "extracted", "code")
SRC = os.path.join(BASE, "ZALiA-src", "scripts")   # official GM source (canonical)
OUTDIR = os.path.join(BASE, "godot", "assets", "enemies")

objs = {o["Name"]: o for o in json.load(open(os.path.join(BASE, "extracted", "meta", "objects.json")))}
objs_by_idx = json.load(open(os.path.join(BASE, "extracted", "meta", "objects.json")))
smeta = {x["Name"]: x for x in json.load(open(os.path.join(BASE, "extracted", "meta", "sprites.json")))}

# ---------------------------------------------------------------------------
# GML stat resolution (ENEMY_FIDELITY_PLAN Wave 1).
# GM prop2 hp/xp columns are INDICES into dl_HP/dl_XP
# (GO_set_prop_values.gml:41-45); palettes come from the prop2 PI token,
# overridden by an unconditional GO_init_palidx() in the enemy's _init2
# (GM init order: prop2 lookup, then init2 runs).
# ---------------------------------------------------------------------------
PAL_TOK = {"PIa": "ORG", "PIb": "RED", "PIc": "BLU", "PId": "PUR"}


def _parse_dl(fname, list_name):
    vals = []
    src = open(os.path.join(SRC, fname), encoding="utf-8-sig").read()
    for m in re.finditer(r"ds_list_add\(%s,\s*(\$[0-9A-Fa-f]+|\d+)\);" % list_name, src):
        t = m.group(1)
        vals.append(int(t[1:], 16) if t.startswith("$") else int(t))
    return vals


DL_HP = _parse_dl("init_data_hp.gml", "dl_HP")
DL_XP = _parse_dl("init_data_xp.gml", "dl_XP")
assert DL_HP[8] == 12 and DL_XP[12] == 20, "dl tables misparsed"


def _tok_val(tok):
    tok = tok.strip()
    if tok.startswith("$"):
        return int(tok[1:], 16)
    if re.fullmatch(r"\d+", tok):
        return int(tok)
    return None


def prop2_rows(obj_name):
    """{ver_int: (pal, hp, xp)} from the data_go_prop2 rows following the
    object's o_name assignment (GameObjectData_Create.gml or an _init2)."""
    rows = {}
    for fname in ["GameObjectData_Create.gml"] + sorted(os.listdir(SRC)):
        path = os.path.join(SRC, fname)
        if not fname.endswith(".gml") or not os.path.isfile(path):
            continue
        src = open(path, encoding="utf-8-sig").read()
        if ("object_get_name(%s)" % obj_name) not in src:
            continue
        active = False
        for line in src.splitlines():
            if re.match(r"\s*o_name\s*=", line):
                # block boundary: o_name = object_get_name(X) OR data_go_prop1(X,...)
                active = bool(re.search(
                    r"object_get_name\(%s\)|data_go_prop1\(\s*%s\s*," % (obj_name, obj_name), line))
                continue
            if not active or line.strip().startswith("//"):
                continue
            # `else data_go_prop2(...)` = the non-shipped branch of a mod gate
            # (only pair: mod_Ra_HP, shipped default 1 -> the `if` row is live)
            if line.strip().startswith("else"):
                continue
            m = re.search(r'data_go_prop2\(o_name\+"(\d+)",(.*)\)\s*;', line)
            if m:
                cols = [c.strip() for c in m.group(2).split(",")]
                # cols: pal, hb, cs, hp, atk, xp, rsp, drp, swd, prj, ...
                pal = PAL_TOK.get(cols[0])
                hp_i, xp_i = _tok_val(cols[3]), _tok_val(cols[5])
                rows[int(m.group(1))] = (
                    pal,
                    DL_HP[hp_i] if hp_i is not None else None,
                    DL_XP[xp_i] if xp_i is not None else None)
        if rows:
            return rows
    return rows


def init2_pal(gml_name):
    """Unconditional (column-0) GO_init_palidx override in <name>_init2.gml."""
    path = os.path.join(SRC, "%s_init2.gml" % gml_name)
    if not os.path.exists(path):
        return None
    for line in open(path, encoding="utf-8-sig"):
        m = re.match(r"GO_init_palidx\(global\.PI_MOB_(\w+)\);", line)
        if m:
            return m.group(1)
    return None


# name: (archetype, palette, hp, xp, speed)  -- pal/hp/xp are FALLBACKS ONLY;
# the GML resolution above overrides them (diff printed at the end).
ROSTER = {
    "MegmA":      ("walk", "ORG", 2, 3, 12),
    "Ache01":     ("float", "BLU", 2, 3, 8),
    "GeldA":      ("walk", "ORG", 6, 15, 4),
    "Bagin01":    ("float", "RED", 2, 2, 6),
    "Aneru01":    ("walk", "RED", 3, 5, 8),
    "LowdA":      ("walk", "ORG", 2, 2, 8),
    "StalA":      ("hop",  "BLU", 6, 30, 16),
    "DeelA":      ("float", "RED", 3, 5, 6),
    "Blaze01":    ("float", "RED", 1, 2, 10),
    "GoriA":      ("walk", "ORG", 8, 30, 12),
    "TektA":      ("hop",  "BLU", 4, 10, 16),
    "WosuA":      ("walk", "PUR", 2, 2, 16),   # Wosu_init2 HSPD1=$10 (16 = 1 px/f)
    "Ra__A":      ("float", "PUR", 2, 3, 8),
    "DairA":      ("walk", "RED", 10, 50, 12),
    "LeevA":      ("walk", "ORG", 4, 10, 8),
    "Moa_B":      ("float", "PUR", 4, 10, 8),
    "Atta01":     ("walk", "ORG", 2, 2, 10),
    "Wheep":      ("float", "BLU", 3, 5, 6),
    "GumaA":      ("walk", "ORG", 10, 50, 8),
    "Boon01":     ("float", "ORG", 2, 5, 10),
    "MagnA":      ("float", "PUR", 4, 10, 6),
    "WizaA":      ("float", "PUR", 6, 50, 8),
    "ZoraA":      ("walk", "BLU", 6, 30, 6),
    "MagoA":      ("float", "RED", 6, 50, 8),
    "Boggnipp01": ("hop",  "ORG", 3, 5, 16),
    "FokkA":      ("hop",  "BLU", 10, 100, 24),
    "Stallakk":   ("walk", "ORG", 6, 30, 12),
    "DoomA":      ("walk", "BLU", 10, 70, 12),
    "Snaraa":     ("float", "PUR", 4, 10, 8),
    "FokuA":      ("walk", "RED", 8, 50, 12),
    # SPAWN_EXTRAS_PLAN §4C-E (GameObjectData rows: dl_HP/dl_XP indices resolved)
    "BoBoA":      ("hop",  "BLU", 56, 0, 8),    # BossBot: hp_idx 18=56, xp row 0, no scripts
    "Aruroda01":  ("walk", "BLU", 32, 150, 4),  # hp_idx 15=32, xp_idx 22=150
    "GlzmA":      ("walk", "RED", 8, 25, 0),    # Gellzem: hp_idx 6=8, xp_idx 13=25 (ver2: 15=40)
}

# objects.json default sprite is the wrong art root for these; force the body
# pair the port classes draw from. Geldarm/Gellzem MUST use the _WRB variant:
# GM Geldarm_init2/Gellzem_init2 set SEGMENT_SPR=spr_Geldarm2_WRB (red = the
# pal-swap MAIN color). The plain spr_Geldarm2 is white+blue (no red), so under
# the port's palette shader the pillar body only hits the SHADOW slot and the
# PUR purple / RED bright-red never render (looked muddy/orange).
SPRITE_OVERRIDE = {
    "Aruroda01": "spr_Aruroda_body1",
    "GlzmA": "spr_Geldarm1_WRB",
    "GeldA": "spr_Geldarm1_WRB",
}

# obj name -> GML script prefix (gml_Script_<prefix>_update / _init2)
GML_NAME = {
    "MegmA": "Megmat", "Ache01": "Ache", "GeldA": "Geldarm", "Bagin01": "Bagin",
    "Aneru01": "Aneru", "LowdA": "Lowder", "StalA": "Stalfos", "DeelA": "Deeler",
    "Blaze01": "Blaze", "GoriA": "Goriya", "TektA": "Tektite", "WosuA": "Wosu",
    "Ra__A": "Ra", "DairA": "Daira", "LeevA": "Leever", "Moa_B": "FieryMoa",
    "Atta01": "Atta", "Wheep": "Wheep", "GumaA": "Guma", "Boon01": "Boon",
    "MagnA": "Magnot", "WizaA": "Wizard", "ZoraA": "Zora", "MagoA": "Mago",
    "Boggnipp01": "Boggnipp", "FokkA": "Fokka", "Stallakk": "Stallakk",
    "DoomA": "Doomknocker", "Snaraa": "Snaraa", "FokuA": "Fokkeru",
    "Aruroda01": "Aruroda", "GlzmA": "Gellzem",   # BoBoA: no GML scripts at all
}

# obj name -> faithful-AI tag consumed by the port's dispatch (main.gd).
# Tags land now; each porting phase claims its tags (unclaimed -> generic arch).
AI = {
    "MegmA": "megmat", "LowdA": "lowder", "WosuA": "wosu", "Wheep": "wheep",
    "TektA": "tektite", "StalA": "stalfos", "Stallakk": "stallakk",
    "FokkA": "fokka", "FokuA": "fokka",
    "Ache01": "ache", "DeelA": "deeler", "Boon01": "boon", "Ra__A": "ra",
    "Atta01": "atta", "Bagin01": "bagin", "GeldA": "geldarm",
    "LeevA": "leever", "ZoraA": "zora", "MagnA": "magnot",
    "GoriA": "goriya", "DairA": "daira", "GumaA": "guma", "DoomA": "doomknocker",
    "MagoA": "caster", "WizaA": "caster",
    "Aneru01": "octorok",   # GM: Aneru_update() just calls Octorok_update()
    "Aruroda01": "aruroda", "GlzmA": "gellzem",   # BoBoA stays generic (scriptless)
}

# GM projectile object ids -> port Projectile.make kinds
PROJ_KIND = {
    230: "axe", 231: "bolo", 232: "boomerang", 233: "bullet1", 234: "bullet2",
    235: "dripdrop", 236: "fireball1", 237: "fireball2", 238: "flame1",
    239: "flame2v1", 240: "mace1", 241: "mace2", 242: "risingbubble",
    243: "rock1", 244: "rock2", 245: "rock3", 246: "soundwave",
    247: "spear", 248: "swordbeam_e",
}


def gml_props(obj_name):
    """(projectile_kind, projectile_ver, attack_dist) parsed from the enemy's
    GM init2 script; Nones where absent."""
    gml = GML_NAME.get(obj_name)
    if gml is None:
        return None, None, None
    path = os.path.join(CODE, f"gml_Script_{gml}_init2.gml")
    if not os.path.exists(path):
        return None, None, None
    src = open(path, encoding="utf-8-sig").read()
    proj = None
    m = re.search(r"projectile_OBJ = (\d+);", src)
    if m:
        proj = PROJ_KIND.get(int(m.group(1)))
    pver = None
    m = re.search(r"projectile_VER = (\d+);", src)
    if m:
        pver = int(m.group(1))
    dist = None
    m = re.search(r"(?:ATK_DIST|attack_dist) = (\d+);", src)
    if m:
        dist = int(m.group(1))
    return proj, pver, dist


def find_pair(sprite):
    """Derive (frame_a, frame_b) sprite names by convention, verified on disk."""
    if sprite is None or not os.path.isdir(os.path.join(SPR, sprite)):
        return None, None
    cands = []
    if sprite[-1].isdigit():
        stem = sprite[:-1]
        cands = [(stem + "1", stem + "2")]
    # frame digit BEFORE a suffix, e.g. spr_Geldarm1_WRB -> (..1_WRB, ..2_WRB)
    m = re.search(r"(\d)(?=\D*$)", sprite)
    if m and not sprite[-1].isdigit():
        i = m.start()
        cands.append((sprite[:i] + "1" + sprite[i + 1:], sprite[:i] + "2" + sprite[i + 1:]))
    if sprite.endswith("a"):
        cands.append((sprite, sprite[:-1] + "b"))
    for a, b in cands:
        if os.path.isdir(os.path.join(SPR, a)) and os.path.isdir(os.path.join(SPR, b)):
            return a, b
    return sprite, sprite


out = {}
copied = set()
diffs = []
for name, (arch, pal, hp, xp, speed) in ROSTER.items():
    o = objs.get(name, {})
    a, b = find_pair(SPRITE_OVERRIDE.get(name, o.get("Sprite")))
    if a is None:
        print("SKIP (no sprite):", name)
        continue
    for s in (a, b):
        if s not in copied:
            shutil.copy(os.path.join(SPR, s, s + "_0.png"), os.path.join(OUTDIR, s + "_0.png"))
            copied.add(s)
    # --- GML stat resolution (overrides the hand-tuned fallbacks) ---
    rows = prop2_rows(name)
    ver_stats = {}
    if rows:
        base = rows.get(1) or rows[min(rows)]
        g_pal, g_hp, g_xp = base
        p_ov = init2_pal(GML_NAME.get(name, ""))
        if p_ov:
            g_pal = p_ov
        for vn, (vp, vh, vx) in sorted(rows.items()):
            if vn == 1:
                continue
            ov = {}
            if vh is not None and vh != g_hp:
                ov["hp"] = vh
            if vx is not None and vx != g_xp:
                ov["xp"] = vx
            if vp and not p_ov and vp != g_pal:
                ov["pal"] = vp
            if ov:
                ver_stats[str(vn)] = ov
        for label, old, new in (("pal", pal, g_pal), ("hp", hp, g_hp), ("xp", xp, g_xp)):
            if new is not None and new != old:
                diffs.append("%-11s %s: %s -> %s" % (name, label, old, new))
        pal = g_pal or pal
        hp = g_hp if g_hp is not None else hp
        xp = g_xp if g_xp is not None else xp
    else:
        print("WARN: no prop2 rows for", name, "- hand-tuned values kept")
    h = smeta.get(a, {}).get("Height", 16)
    out[name] = {"arch": arch, "pal": pal, "hp": hp, "xp": xp, "speed": speed,
                 "spr_a": a, "spr_b": b, "h": 32 if h > 24 else 16}
    if ver_stats:
        out[name]["ver_stats"] = ver_stats
    if name in AI:
        out[name]["ai"] = AI[name]
    proj, pver, dist = gml_props(name)
    if proj:
        out[name]["projectile"] = proj
    if pver is not None:
        out[name]["projectile_ver"] = pver
    if dist is not None:
        out[name]["attack_dist"] = dist

json.dump(out, open(os.path.join(BASE, "godot", "data", "enemies.json"), "w"), indent=1)
print(len(out), "roster enemies,", len(copied), "sprites copied")
print("--- GML stat diffs vs hand-tuned (%d) ---" % len(diffs))
for d in diffs:
    print(d)

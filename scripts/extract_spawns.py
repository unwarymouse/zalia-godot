"""Extract per-room enemy/object spawns from the decompiled rm_data_init_* GML.

The generated GML follows rigid idioms, so a tiny line interpreter suffices:
  area = area_EA;                      # area prefix var (from RoomData_Create)
  rm_num = 14;                         # logical room number (hex_str -> key)
  set_rm_data(area + hex_str(rm_num), MUS_X, "_Tile" + area_EA + "014", ...)
  row3 = row0 + 23;  y3 = row3 << 3;   # simple integer expressions
  data_spawn(rm + "_PRXM", 65, 1, 240, y4);   # (key, obj_id, ver, x, y, ...)

Output: godot/data/spawns.json keyed by TILE FILE name (what the viewer loads):
  { "EastA_002": {"room": "_EastA_02", "spawns":
      [{"obj": "GeruB", "id": 65, "ver": 1, "x": 240, "y": 96, "trigger": "PRXM"}]} }
"""
import json
import math
import os
import re

import gml_branches

BASE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CODE = os.path.join(BASE, "extracted", "code")
OUT = os.path.join(BASE, "godot", "data", "spawns.json")
# data_NIAO_1a rows are extract_niao.py's.
TILE_DIR = os.path.join(BASE, "godot", "data", "rm_tile_data")

NUM = re.compile(r"^-?\d+$")

# sprite_get_width/height of the LITERAL placement sprites that room-data
# expressions measure (spr_Placement_*). Populated in main() from
# extracted/meta/sprites.json; ev() folds sprite_get_width(spr_NAME) so
# assignments like West_A:1211 `clm3 = (x0 - (sprite_get_width(
# spr_Placement_16x32) >> 1)) >> 3` EVALUATE instead of being skipped (which
# left clm3 stale -> the _WestA_3B00 exit x/spawn_x came out 30/31 not 62/63).
# Runtime-global sprite HANDLES (g.Ganon1_SPRITE1 in Palc_H:217-218) resolve
# through G_INT: every plain `NAME = <int>;` assignment in g_Create.gml,
# consulted ONLY inside sprite_get_width/height (Ganon1_SPRITE1 = 624 =
# spr_Moai_1a 64x136, g_Create.gml:1949 — the PalcH_064 arena spawn was
# x=-768 from stale clms3/rows3; DEFERRED "ev() same-bug residue").
SPRITE_W = {}
SPRITE_H = {}
SPRITE_W_ID = []
SPRITE_H_ID = []
G_INT = {}


def load_sprite_dims():
    path = os.path.join(BASE, "extracted", "meta", "sprites.json")
    for s in json.load(open(path, encoding="utf-8")):
        SPRITE_W[s["Name"]] = int(s["Width"])
        SPRITE_H[s["Name"]] = int(s["Height"])
    # sprite ID space = sprites_order.txt line order (sprites.json array order
    # is NOT it: [624] there = spr_SpellItem01; the order file's 624 =
    # spr_Moai_1a, matching ZALiA-src g_Create.gml:3337 and the mask-529 =
    # spr_Placement_08x16 pins)
    for line in open(os.path.join(BASE, "extracted", "meta",
                                  "sprites_order.txt"), encoding="utf-8"):
        i, name = line.rstrip("\n").split("\t")
        SPRITE_W_ID.append(SPRITE_W.get(name, 0))
        SPRITE_H_ID.append(SPRITE_H.get(name, 0))
    for raw in open(os.path.join(CODE, "gml_Script_g_Create.gml"),
                    encoding="utf-8"):
        m = re.match(r"^(\w+) = (\d+);$", raw.strip())
        if m:
            G_INT.setdefault("g." + m.group(1), int(m.group(2)))


def apply_room_dims(syms, tile):
    """set_rm_data() recomputes the room-dimension-derived vars (clms0, clmA,
    rows0, row0=rows0-32 the BOTTOM-page base, ...) from the room's tile size.
    Without this, multi-page rooms' spawns/exits use the seed defaults (row0=0,
    clmA=0) and land at the top-left instead of the bottom-right."""
    path = os.path.join(TILE_DIR, tile[:5], tile + ".json")
    try:
        j = json.load(open(path, encoding="utf-8-sig"))
    except OSError:
        return
    # g_Room_Start rounds the px size down to a whole page (256), min 256
    rm_w = max(256, ((int(j["width"]) * 8) >> 8) << 8)
    rm_h = max(256, ((int(j["height"]) * 8) >> 8) << 8)
    clms0 = rm_w >> 3
    rows0 = rm_h >> 3
    row0 = rows0 - 32
    c0 = syms.get("CLMS0", 64)
    ct0 = syms.get("CLMT0", 8)
    r0 = syms.get("ROWS0", 64)
    d1 = syms.get("DIST1", 68)
    syms.update({
        "rm_w": rm_w, "rm_h": rm_h, "rm_w_": rm_w >> 1, "rm_h_": rm_h >> 1,
        "pages_x": rm_w >> 8, "pages_y": rm_h >> 8,
        "pages": (rm_w >> 8) * (rm_h >> 8),
        "clms0": clms0, "clms1": clms0 + c0, "clm0": clms0 - 32,
        "clm1": clms0 >> 1, "clm2": clms0 + 1, "clmA": clms0 - 4,
        "clmt0": clms0 - ct0,
        "rows0": rows0, "rows1": rows0 + r0, "row0": row0, "row1": rows0 >> 1,
        "row2": row0 + 24, "row_e0": row0 - 15, "row_e1": row0 + 5,
        "row_e2": row0 + 31, "row_e3": row0 + 27, "row_e4": row0 + 2,
        "row_e5": row0 + 20,
        "x0": rm_w >> 1, "xt0": d1, "xt1": rm_w - d1,
        "y0": row0 << 3, "y2": (row0 + 24) << 3,
    })


def load_objects():
    names = {}
    for line in open(os.path.join(BASE, "extracted", "meta", "objects_order.txt"), encoding="utf-8"):
        i, name = line.rstrip("\n").split("\t")
        names[int(i)] = name
    return names


def seed_symbols():
    """Numeric constants from RoomData_Create + areas map."""
    syms = {}
    areas = {}
    src = open(os.path.join(CODE, "gml_Script_RoomData_Create.gml"), encoding="utf-8").read()
    # sequential pass so derived constants (rows1 = rows0 + ROWS0, ...) resolve;
    # viewW()/viewH() are the fixed 480x270 game view
    for raw in src.splitlines():
        line = raw.strip()
        m = re.match(r"^(?:var )?(\w+) = (.+);$", line)
        if not m:
            continue
        expr = m.group(2).replace("viewW()", "480").replace("viewH()", "270")
        pm = re.match(r"global\.(PI_\w+)$", expr)   # palette-index symbols
        if pm:
            syms[m.group(1)] = "PI:" + pm.group(1)
            continue
        if re.search(r"[a-zA-Z_]\w*\(", expr):  # other function calls: skip
            continue
        v = ev(expr, syms)
        if v is not None:
            syms[m.group(1)] = v
    for m in re.finditer(r'^(area_\w+) = "([^"]+)";', src, re.M):
        areas[m.group(1)] = m.group(2)
    # string constants (dialogue DK vars etc.)
    for m in re.finditer(r'^(\w+) = "([^"]+)";', src, re.M):
        syms.setdefault(m.group(1), m.group(2))
    # exit-name constants (EXIT_DIR_MID=0 RIGHT=16 LEFT=32 DOWN=64 UP=128)
    for base, prefix, count in ((0, "EXM", 8), (16, "EXR", 5), (32, "EXL", 5),
                                (64, "EXD", 5), (128, "EXU", 5)):
        for i in range(count):
            syms[f"{prefix}{i}"] = base + i
    return syms, areas


PARENS = re.compile(r"\(([^()]*)\)")
POSTINC = re.compile(r"^(\w+)\+\+$")
POSTDEC = re.compile(r"^(\w+)--$")
# max/min immediately before an innermost paren = a foldable call (the
# SmasherTrap delay ramp: `_delay += max(_val1, _val3 - (_val2 * _i))`)
MINMAX_TAIL = re.compile(r"\b(max|min)$")
# single-arg foldable functions: sprite_get_width/height(spr_NAME) via SPRITE_W/H,
# string_length(VAR) via a tracked string, abs(EXPR) via recursive ev. Lets ev()
# reduce these calls to their constant so the surrounding assignment resolves
# (see SPRITE_W note above, the _WestA_3B00 / _WestA_3B goto:null riders, and
# the abs() exit-height cluster East_A:2612 / MazIs_A:688 / MazIs_A_2:272,408 —
# 6 exit-h rows, GM-fidelity ruling 2026-07-11 — and sign_(cond): GM sign_.gml
# returns 1 for >0 else -1 (sign_(0) = -1!); the arg may be a comparison
# (`clm4 = clm3 + sign_(clm3 < clm1)`, East_A:973 — the EastA_058 middle-exit
# return column came out stale 0).
FN1_TAIL = re.compile(r"\b(sprite_get_width|sprite_get_height|string_length|abs|sign_)$")


# GM dm_TILE_DEPTH is a CONSTANT registry (g_Create.gml:777-793 dl_TILE_DEPTHS
# literals + the :808-856 naming loop; ZALiA-src g_Create.gml:1560-1648):
# BG01..BG08 = the positive depths (back), FG01..FG08 = the negatives (front)
# -- `if (_depth)` is GML-1.4 truthiness (> 0.5), so negatives take the FG
# branch. Folding it resolves the MazIs SpikeTrapD `_Depth` extras
# (MazIs_A_2:966/987/1158/1193; the author hardcodes the same value as
# "_Trigger_Depth160" at :1053).
_TILE_DEPTHS = [128, 144, 160, 176, 224, 240, 256, 272]
DM_TILE_DEPTH = {}
for _i, _d in enumerate(_TILE_DEPTHS):
    DM_TILE_DEPTH["BG0%d" % (_i + 1)] = _d
    DM_TILE_DEPTH["FG0%d" % (_i + 1)] = -_d

_DM_TD_VAL = re.compile(r'val\(ds_map_find_value\(g\.dm_TILE_DEPTH,\s*"(\w+)"\)\)')
_DM_TD_BARE = re.compile(r'ds_map_find_value\(g\.dm_TILE_DEPTH,\s*"(\w+)"\)')


def _fold_tile_depth(m):
    key = m.group(1)
    return str(DM_TILE_DEPTH[key]) if key in DM_TILE_DEPTH else m.group(0)


def ev(expr, syms):
    """Evaluate the tiny expression grammar: int | name | name++/-- |
    a OP b (left assoc), OP in + - * << >> & div, max/min(a, b, ...),
    with nested parens. Returns None if unresolvable. name++/-- mutate
    syms (GM post-increment/decrement)."""
    expr = expr.strip()
    # the fixed 480x270 game view (same fold as seed_symbols; MazIs_A_2:512
    # `hex_str(viewW() - 24, 4)` = the Snaraa _AgroDistance01C8 data packs)
    if "view" in expr:
        expr = expr.replace("viewW()", "480").replace("viewH()", "270")
    # constant-table fold (see DM_TILE_DEPTH above); val(x) of a folded
    # literal is the literal
    if "dm_TILE_DEPTH" in expr:
        expr = _DM_TD_VAL.sub(_fold_tile_depth, expr)
        expr = _DM_TD_BARE.sub(_fold_tile_depth, expr)
    # substitute ALL post-increments/decrements left-to-right BEFORE
    # tokenizing: the "+ "/"- " operator split otherwise eats the second
    # char of a trailing "_a++" inside sub-expressions ("x3 + (_dist *
    # _a++)" lost 4 of PalcA_010's six torches — session-18 round 5)
    def _pi(m):
        n = m.group(1)
        if n in syms and isinstance(syms[n], int):
            v = syms[n]
            syms[n] = v + 1
            return str(v)
        return m.group(0)
    def _pd(m):
        n = m.group(1)
        if n in syms and isinstance(syms[n], int):
            v = syms[n]
            syms[n] = v - 1
            return str(v)
        return m.group(0)
    if "++" in expr:
        expr = re.sub(r"(\w+)\+\+", _pi, expr)
    if "--" in expr:
        expr = re.sub(r"(\w+)--", _pd, expr)
    # reduce innermost parens to literals; a paren preceded by max/min is a
    # call — split its (already paren-free) args on commas and fold
    while True:
        m = PARENS.search(expr)
        if m is None:
            break
        fn = MINMAX_TAIL.search(expr[:m.start()])
        if fn is not None:
            args = [ev(a, syms) for a in m.group(1).split(",")]
            if None in args or not args:
                return None
            v = max(args) if fn.group(1) == "max" else min(args)
            expr = expr[:fn.start()] + str(v) + expr[m.end():]
            continue
        sfn = FN1_TAIL.search(expr[:m.start()])
        if sfn is not None:
            arg = m.group(1).strip()
            name = sfn.group(1)
            if name == "string_length":
                sv = syms.get(arg)
                fv = len(sv) if isinstance(sv, str) else None
            elif name == "sprite_get_width":
                fv = SPRITE_W.get(arg)
                if fv is None and arg in G_INT and G_INT[arg] < len(SPRITE_W_ID):
                    fv = SPRITE_W_ID[G_INT[arg]]       # g.<handle> = sprite id
            elif name == "abs":
                av = ev(arg, syms)
                fv = abs(av) if isinstance(av, int) else None
            elif name == "sign_":
                # GM sign_.gml: argument0 > 0 -> 1 else -1 (comparisons are
                # 1/0 in GM, so sign_(a < b) = 1 when true, -1 when false;
                # sign_(0) = -1). Comparison args via ev_cond; numeric args
                # keep the strict >0 rule (ev_cond's truthy test would call
                # sign_(-3) positive).
                if CMP_SPLIT.search(arg):
                    sv = ev_cond(arg, syms)
                else:
                    av = ev(arg, syms)
                    sv = (av > 0) if isinstance(av, int) else None
                fv = None if sv is None else (1 if sv else -1)
            else:                                      # sprite_get_height
                fv = SPRITE_H.get(arg)
                if fv is None and arg in G_INT and G_INT[arg] < len(SPRITE_H_ID):
                    fv = SPRITE_H_ID[G_INT[arg]]
            if fv is None:
                return None
            expr = expr[:sfn.start()] + str(fv) + expr[m.end():]
            continue
        v = ev(m.group(1), syms)
        if v is None:
            return None
        expr = expr[:m.start()] + str(v) + expr[m.end():]
    # standalone post-inc/dec: handle BEFORE the operator split, whose
    # "+ "/"- " rules otherwise mistake the second char for a binary op and
    # mangle the token (this silently dropped every house-door exit).
    m = POSTINC.match(expr)
    if m and m.group(1) in syms:
        v = syms[m.group(1)]
        syms[m.group(1)] = v + 1
        return v
    m = POSTDEC.match(expr)
    if m and m.group(1) in syms:
        v = syms[m.group(1)]
        syms[m.group(1)] = v - 1
        return v
    toks = re.split(r"\s*(<<|>>|\+\s|-\s|\*|&|\bdiv\b)\s*", expr + " ")
    val = None
    op = None
    for t in toks:
        t = t.strip()
        if t in ("+", "-", "<<", ">>", "*", "&", "div"):
            op = t
            continue
        if t == "":
            continue
        m = POSTINC.match(t)
        if m and m.group(1) in syms:
            v = syms[m.group(1)]
            syms[m.group(1)] = v + 1
        elif NUM.match(t):
            v = int(t)
        elif t in syms and isinstance(syms[t], int):
            v = syms[t]
        elif t.startswith("-") and t[1:] in syms and isinstance(syms[t[1:]], int):
            # unary minus on a tracked symbol: exactly 2 creator-call args
            # game-wide use it (grep-verified) -- `-rows3` rm_data_init_DthMt_A
            # .gml:666 and `-CLMS1` rm_data_init_Palc_F.gml:468; without this
            # rule both data_exit rows were silently dropped.
            v = -syms[t[1:]]
        else:
            return None
        if val is None:
            val = v
        elif op == "+":
            val += v
        elif op == "-":
            val -= v
        elif op == "*":
            val *= v
        elif op == "<<":
            val <<= v
        elif op == ">>":
            val >>= v
        elif op == "&":
            val &= v
        elif op == "div":
            val //= v     # GM div: integer division (operands here positive)
    return val


CMP_SPLIT = re.compile(r"(<=|>=|==|!=|<(?!<)|>(?!>))")


def ev_cond(expr, syms):
    """Loop-condition evaluator: `a < b` etc. -> bool, or a bare truthy int.
    None when unresolvable (caller treats as FALSE + warns)."""
    parts = CMP_SPLIT.split(expr.strip(), maxsplit=1)
    if len(parts) == 3:
        a = ev(parts[0], syms)
        b = ev(parts[2], syms)
        if a is None or b is None:
            return None
        return {"<": a < b, ">": a > b, "<=": a <= b, ">=": a >= b,
                "==": a == b, "!=": a != b}[parts[1]]
    v = ev(expr, syms)
    return None if v is None else v != 0


def hex_str(n):
    """GM 1-arg hex_str(value): "00" for zero, else an even number of digits
    (gml_Script_hex_str.gml:10-17, 39-42)."""
    s = room_hex(n)
    return "0" + s if len(s) & 1 else s


def room_hex(n):
    """A room number as this project writes it in its room names ("_PalcC_4"
    where the original has "_PalcC_04"). Only for names of rooms and exits."""
    if n == 0:
        return "00"
    s = ""
    n &= 4294967295
    while n:
        s = "0123456789ABCDEF"[n & 15] + s
        n >>= 4
    return s


def gm_hex_str_w(n, w):
    """GM 2-arg hex_str(value, width): width clamped 1..8; zero -> '0'*w;
    shorter -> left-pad zeros; longer -> first w chars (GM's string_copy
    index-clamp; unreachable for this data, mirrored for exactness)."""
    w = max(1, min(8, w))
    if n == 0:
        return "0" * w
    s = ""
    n &= 4294967295
    while n:
        s = "0123456789ABCDEF"[n & 15] + s
        n >>= 4
    if len(s) < w:
        return "0" * (w - len(s)) + s
    if len(s) > w:
        return s[:w]
    return s


def gm_str_hex(s):
    """gml_Script_str_hex: uppercase-only hex table; non-hex chars shift in a 0
    nibble (max(0, pos-1)); >8 chars keeps the LAST 8."""
    if not s:
        return 0
    if len(s) > 8:
        s = s[-8:]
    r = 0
    for ch in s:
        r = (r << 4) | max(0, "0123456789ABCDEF".find(ch))
    return r


def letdig(s):
    """GM string_lettersdigits: strip everything but letters and digits."""
    return re.sub(r"[^A-Za-z0-9]", "", s)


# global.PI_* palette indices resolved SYMBOLICALLY (runtime values live in
# dm_pi; the port only needs the palette NAME -- SPAWN_EXTRAS_PLAN §2.1)
PI_NAME = {"PI_MOB_ORG": "ORG", "PI_MOB_RED": "RED", "PI_MOB_BLU": "BLU",
           "PI_MOB_PUR": "PUR", "PI_BGR1": "BGR1", "PI_BGR2": "BGR2",
           "PI_BGR3": "BGR3", "PI_BGR4": "BGR4"}


def resolve_pi(expr, syms):
    """'_PI' extras: '"_PI" + hex_str(<sym>)' where <sym> is global.PI_* or a
    local var assigned from one (tracked as "PI:<name>"). -> pal name or None."""
    m = re.match(r'"_PI" \+ hex_str\((.+)\)$', expr.strip())
    if not m:
        return None
    tok = m.group(1).strip()
    gm = re.match(r"global\.(PI_\w+)$", tok)
    if gm:
        return PI_NAME.get(gm.group(1), gm.group(1))
    v = syms.get(tok)
    if isinstance(v, str) and v.startswith("PI:"):
        return PI_NAME.get(v[3:], v[3:])
    return None


def resolve_pal_arg(expr, syms):
    """data_Platform's POSITIONAL palette arg (data_Platform arg 4): either a
    literal `global.PI_*` or a local var tracked as 'PI:<name>' (e.g. the East_A
    rafts' `_pi = global.PI_BGR1`). -> palette name, or None when it is -1 /
    unresolvable (data_spawn_2a only records the pal when _PAL_IDX+1 is truthy)."""
    tok = expr.strip()
    gm = re.match(r"global\.(PI_\w+)$", tok)
    if gm:
        return PI_NAME.get(gm.group(1), gm.group(1))
    v = syms.get(tok)
    if isinstance(v, str) and v.startswith("PI:"):
        return PI_NAME.get(v[3:], v[3:])
    return None


def resolve_extra(expr, syms, areas):
    """One data_spawn extra arg -> its GM runtime value: int | str |
    ("PAL", name) for the _PI form | None when unresolvable."""
    expr = expr.strip()
    pal = resolve_pi(expr, syms)
    if pal is not None:
        return ("PAL", pal)
    v = ev(expr, syms)
    if v is not None:
        return v
    return ev_str(expr, syms, areas)


_ATOF = re.compile(r"[ \t\n\v\f\r]*([+-]?(?:\d+\.?\d*|\.\d+)(?:[eE][+-]?\d+)?)")


def gm_real(s):
    """GM 1.4 real(<string>) as the shipped runner does it: F_Real (ZALiA.exe
    VA 0x51a1c0, registered at 0x51e91d with the "real" name string) converts a
    string RValue via 0x552180, whose string case (0x5521be) is MSVC's
    `atof(s)` wrapper (0x6ab1d8 -> _atof_l(s, NULL)). atof parses the longest
    leading decimal prefix and returns 0.0 when there is none, so
    real("_Depth-26") = 0 -- no error, no digit filtering."""
    m = _ATOF.match(s)
    return float(m.group(1)) if m else 0.0


def apply_extra_ladder(named, s):
    """Mirror gml data_spawn's else-if name ladder over a resolved string extra:
    substring-anywhere matching with the tail cut at len(name) REGARDLESS of the
    match position (GM quirk kept deliberately -- "_HSPD_Direction-1" also
    yields dir=-1, exactly like GM; SPAWN_EXTRAS_PLAN §1.4)."""
    def tail(name):
        return s[len(name):]
    if "_Qualified_Quest_Nums" in s:
        named["quest"] = tail("_Qualified_Quest_Nums")
    elif "_Depth" in s:
        named["depth"] = int(gm_real(tail("_Depth")))   # real(): signed DECIMAL
    elif "_Strong_Encounter" in s:
        named["strong"] = True
    elif "_Arena_x" in s:
        named["arena_x"] = gm_str_hex(tail("_Arena_x"))
    elif "_Treasure_Map" in s:
        named["treasure_map"] = gm_str_hex(tail("_Treasure_Map"))
    elif "_Direction" in s:
        t = tail("_Direction")
        v = gm_str_hex(letdig(t))
        named["dir"] = -v if "-" in t else v
    elif "_Speed" in s:
        named["speed"] = gm_str_hex(tail("_Speed"))
    elif "_Duration" in s:
        named["duration"] = gm_str_hex(tail("_Duration"))
    elif "_AgroDistance" in s:
        # MUST precede "_Distance" ("_AgroDistance" contains it): Snaraa's
        # custom aggro radius (Snaraa_init2.gml:26-36, hex tail = 456 for the
        # 7 MazIs_145/146 spawns)
        named["agro_distance"] = gm_str_hex(tail("_AgroDistance"))
    elif "_Distance" in s:
        named["distance"] = gm_str_hex(tail("_Distance"))
    elif "_Timing" in s:
        named["timing"] = gm_str_hex(tail("_Timing"))
    elif "_Lit" in s:
        named["lit"] = True
    elif "_Brightness" in s:
        named["brightness"] = gm_str_hex(tail("_Brightness"))
    elif "_Sprite" in s:
        named["sprite"] = tail("_Sprite").lstrip("_")   # port keeps "Zoey" form
    elif "_Palette" in s:
        named["palette"] = tail("_Palette")
    elif "_Dialogue" in s:
        named["dialogue"] = tail("_Dialogue")
    elif "_Rando_Hint" in s:
        pass                                            # rando: out of scope
    elif "_Quest_ID" in s:
        named["quest_id"] = tail("_Quest_ID")
    elif "_Spell_ID" in s:
        named["spell_id"] = gm_str_hex(tail("_Spell_ID"))
    elif "Eyenocc_Sequence" in s:
        named["sequence"] = tail("Eyenocc_Sequence")


def hex2(n):
    return "%02X" % (n & 255)


def ev_str(expr, syms, areas):
    """Evaluate a string-concat expression from the exit-goto grammar:
    "lit" | area_XX | EX??_ (2-digit hex of the exit const) | rm_num_ |
    hex_str(expr) | tracked string vars — joined with '+'. None if unresolvable."""
    parts = [p.strip() for p in expr.split("+")]
    # re-join parts that belong to a hex_str(...) split on inner '+'
    merged = []
    depth = 0
    for p in parts:
        if depth > 0:
            merged[-1] += " + " + p
        else:
            merged.append(p)
        depth += p.count("(") - p.count(")")
    out = ""
    for p in merged:
        p = p.strip()
        if p.startswith('"') and p.endswith('"'):
            out += p.strip('"')
        elif p in areas:
            out += areas[p]
        elif p.endswith("_") and p[:-1] in syms and re.match(r"^EX[A-Z]\d+_$", p):
            out += hex2(syms[p[:-1]])
        elif p in syms and isinstance(syms[p], str):
            out += syms[p]
        elif p.startswith("hex_str(") and p.endswith(")"):
            # 1-arg = GM default form; 2-arg = width form hex_str(v, w)
            # (the SmasherTrap `hex_str(x3, 4)` position packs)
            ha = split_args(p[8:-1])
            v = ev(ha[0], syms) if ha else None
            if v is None:
                return None
            if len(ha) >= 2:
                w = ev(ha[1], syms)
                if w is None:
                    return None
                out += gm_hex_str_w(v, w)
            else:
                out += hex_str(v)
        elif p.startswith("string(") and p.endswith(")"):
            inner = p[7:-1].strip()
            # GM string() of a STRING returns it unchanged: East_A:919-925
            # `var _depth = "_Depth-26"; ... "_Depth" + string(_depth)` =
            # "_Depth_Depth-26" (the EastA_088 GiruA rows).
            if inner in syms and isinstance(syms[inner], str):
                out += syms[inner]
                continue
            if inner.startswith('"') and inner.endswith('"'):
                out += inner.strip('"')
                continue
            v = ev(inner, syms)                # GM string(): DECIMAL text
            if v is None:
                return None
            out += str(v)
        elif p.startswith("object_get_name(") and p.endswith(")"):
            out += p[len("object_get_name("):-1].strip()
        else:
            return None
    return out


def normalize_exit_name(s, area):
    """-> '_Area_' + unpadded-room-hex + 2-digit exit num, or None."""
    if s.startswith("_"):
        prefix = s[:7]
        rest = s[7:]
    else:
        prefix = area
        rest = s
    if len(rest) == 4:
        return prefix + room_hex(int(rest[:2], 16)) + rest[2:]
    if len(rest) == 3:
        return prefix + rest
    return None


def main():
    obj_names = load_objects()
    seed, areas = seed_symbols()
    branch_settings = gml_branches.settings(CODE)
    load_sprite_dims()

    out = {}
    rooms = {}
    towns = {}   # rm name -> town (_Rauru...): set_rm_data "_Town"+name extras
    room_of_tile = {}
    owner_is_match = {}   # tile -> bool: current owner's area prefix matches tile
    fast_travel = {}   # exit NAME -> town (_Rauru...): the torch-marked doors
    total = 0
    skipped = 0
    unresolved = 0
    unresolved_samples = []
    files = sorted(f for f in os.listdir(CODE) if f.startswith("gml_Script_rm_data_init_"))
    prev_base = None
    syms = {}
    dk_bind = {}
    dm_rm = {}
    area = None
    for fname in files:
        # rm_data_init_MazIs_A_1/_2 are DECOMPILER SPLITS of one GM function
        # (they never re-assign `area`, and reference locals like MUS_THEWILD
        # from the base file) — carry parser state across a split family;
        # every whole file starts fresh. Before this, all rooms declared in
        # the _1/_2 continuations (MazIs_064.., MazIs_128..) were dropped.
        base = re.sub(r"(_\d+)?\.gml$", "", fname)
        if base != prev_base:
            syms = dict(seed)
            dk_bind = {}   # local var name -> (tile, 1-based spawn index)
            # g.dm_rm is GM's global room-data map; the town "Backside" chain
            # (rm_data_init_Town_A) stashes a street door's exit NAME into it and
            # a later house room reads it back for its return goto. It is a single
            # sequential function, so modelling the writes here makes the reads
            # runtime-exact. Self-contained per rm_data_init family, so reset it.
            dm_rm = {}
            area = None
        prev_base = base
        rm = None
        tile = None
        # --- LOOP REPLAY ENGINE (EXTRACTOR_LOOP_UNROLL_PLAN.md) ---
        # The decompiled GML builds spawn columns inside for/repeat/while
        # loops (8 sites: SmasherTrap01 rails, Bot columns, SpikeTrapD wall,
        # TorchA row, Boon01 flocks) and packs data strings with `+=`. A
        # straight line pass reads each body ONCE, so those rooms were
        # undercounted (or, for `div`-spaced Boon01, dropped). Walk the file
        # by index with a loop stack; every jump re-feeds the same dispatch.
        # Braces are always on their own lines in this decompiler's output.
        text = open(os.path.join(CODE, fname), encoding="utf-8").read()
        # a datakey stored under a name and read back on the next line (Town_A.gml:296-297)
        for name, sym in re.findall(r'ds_map_set\(g\.dm_rm, "(\w+)", (DK\w+)\);', text):
            text = text.replace('ds_map_find_value(g.dm_rm, "%s")' % name, sym)
        lines_raw = gml_branches.resolve(text.splitlines(), branch_settings)
        li = 0
        depth = 0
        loop_stack = []   # {kind, body_i, close_depth, cond/step/remaining, iters}
        LOOP_CAP = 64     # runaway guard: bail + warn past this many iterations
        def _skip_block(h):
            # h = index of a loop header whose body must NOT run: return the
            # index just past the matching `}` (depth counter net unchanged).
            d = 0
            k = h + 1
            while k < len(lines_raw):
                s = lines_raw[k].strip()
                if s == "{":
                    d += 1
                elif s == "}":
                    d -= 1
                    if d == 0:
                        return k + 1
                k += 1
            return k
        while li < len(lines_raw):
            line = lines_raw[li].strip()
            li += 1              # pre-advance: dispatch `continue`s stay valid
            if line == "{":
                depth += 1
                continue
            if line == "}":
                depth -= 1
                if loop_stack and loop_stack[-1]["close_depth"] == depth:
                    st = loop_stack[-1]
                    st["iters"] += 1
                    again = False
                    if st["iters"] < LOOP_CAP:
                        if st["kind"] == "repeat":
                            st["remaining"] -= 1
                            again = st["remaining"] > 0
                        else:
                            if st["kind"] == "for":
                                ev(st["step"], syms)      # `_i++` mutates syms
                            c = ev_cond(st["cond"], syms)
                            if c is None:
                                print(f"WARN unresolvable loop cond '{st['cond']}' in {fname}")
                            again = bool(c)
                    else:
                        print(f"WARN loop cap hit in {fname} (body @{st['body_i']})")
                    if again:
                        depth += 1
                        li = st["body_i"]
                    else:
                        loop_stack.pop()
                continue
            m = re.match(r"^repeat \((.+)\)$", line)
            if m:
                n = ev(m.group(1), syms)
                if li < len(lines_raw) and lines_raw[li].strip() == "{":
                    if n is None or n <= 0:
                        if n is None:
                            print(f"WARN unresolvable repeat count in {fname}: {line}")
                        li = _skip_block(li - 1)
                    else:
                        loop_stack.append({"kind": "repeat", "body_i": li + 1,
                                           "close_depth": depth, "remaining": n,
                                           "iters": 0})
                        depth += 1
                        li += 1
                continue
            m = re.match(r"^for \((.+?); (.+?); (.+?)\)$", line)
            if m:
                init, cond, step = m.group(1), m.group(2), m.group(3)
                mi = re.match(r"^(?:var )?(\w+) = (.+)$", init)
                if mi:
                    v = ev(mi.group(2), syms)
                    if v is not None:
                        syms[mi.group(1)] = v
                    else:
                        syms.pop(mi.group(1), None)
                if li < len(lines_raw) and lines_raw[li].strip() == "{":
                    c = ev_cond(cond, syms)
                    if c is None:
                        print(f"WARN unresolvable for cond in {fname}: {line}")
                    if not c:
                        li = _skip_block(li - 1)
                    else:
                        loop_stack.append({"kind": "for", "body_i": li + 1,
                                           "close_depth": depth, "cond": cond,
                                           "step": step, "iters": 0})
                        depth += 1
                        li += 1
                continue
            m = re.match(r"^while \((.+)\)$", line)
            if m:
                cond = m.group(1)
                if li < len(lines_raw) and lines_raw[li].strip() == "{":
                    c = ev_cond(cond, syms)
                    if c is None:
                        print(f"WARN unresolvable while cond in {fname}: {line}")
                    if not c:
                        li = _skip_block(li - 1)
                    else:
                        loop_stack.append({"kind": "while", "body_i": li + 1,
                                           "close_depth": depth, "cond": cond,
                                           "iters": 0})
                        depth += 1
                        li += 1
                continue
            # <rm>_Exit_Sequence: leave this room by these exits, in this order, and the
            # last one leads somewhere else (update_change_room_1a.gml:51-70)
            if rm is not None and rm in rooms and line == '_dk = rm + "_Exit" + "_Sequence";':
                rooms[rm]["exit_sequence"] = {"names": [], "goto": ""}
            m = re.match(r"ds_map_set\(g\.dm_rm, _dk \+ hex_str\(\+\+_a\), rm \+ (.+)\);$", line)
            if m and "exit_sequence" in rooms.get(rm, {}):
                rooms[rm]["exit_sequence"]["names"].append(rm + ev_str(m.group(1), syms, areas))
                continue
            m = re.match(r'ds_map_set\(g\.dm_rm, _dk \+ "_Complete" \+ "_Exit" \+ "_Name", (.+)\);$',
                         line)
            if m and "exit_sequence" in rooms.get(rm, {}):
                rooms[rm]["exit_sequence"]["goto"] = ev_str(m.group(1), syms, areas)
                continue
            m = re.match(r"(?:var )?_val = (EX[A-Z]\d_);$", line)
            if m:
                lift_exit = ev_str(m.group(1), syms, areas)
            # <spawn>_Elevator_Spawn_Row<exit>: where a lift inside one room waits, by the
            # exit Link comes from (Elevator_init2.gml:80-103)
            m = re.match(r'ds_map_set\(g\.dm_spawn, _dk \+ "_Elevator" \+ "_Spawn" \+ "_Row"'
                         r' \+ _val, (.+)\);$', line)
            if m and rm is not None:
                rows = rooms.get(rm, {}).get("spawns") if room_of_tile.get(tile) != rm \
                    else out[tile]["spawns"]
                lift = [e for e in rows if e.get("obj") == "ElevA"][-1]
                lift.setdefault("exit_rows", {})[str(int(lift_exit, 16))] \
                    = ev(m.group(1), syms)
                continue
            # <spawn>_Arrow: the arrow in a tunnel sign's window (rm_data_init_Town_A.gml:
            # 1391...1526, always right after its data_spawn; DialogueWindow_Draw.gml:127)
            m = re.match(r'ds_map_set\(g\.dm_spawn, spawn_datakey \+ "_Arrow", (\d+)\);$', line)
            if m:
                rows = rooms[rm]["spawns"] if room_of_tile.get(tile) != rm \
                    else out[tile]["spawns"]
                rows[-1]["arrow"] = int(m.group(1))
                continue
            # `_data += EXPR;` / `_delay += EXPR;` / `_dist -= EXPR;` — GM accumulation. Extend
            # the existing symbol by type; unresolvable -> CLEAR (never leave stale).
            m = re.match(r"^(?:var )?(\w+) ([+-])= (.+);$", line)
            if m:
                lhs, rhs = m.group(1), m.group(3).strip()
                # strip one balanced outer paren pair: `_data += (a + b);`
                while rhs.startswith("(") and rhs.endswith(")"):
                    d2 = 0
                    ok = True
                    for j2, ch in enumerate(rhs):
                        d2 += (ch == "(") - (ch == ")")
                        if d2 == 0 and j2 < len(rhs) - 1:
                            ok = False
                            break
                    if not ok:
                        break
                    rhs = rhs[1:-1].strip()
                cur = syms.get(lhs)
                if isinstance(cur, str):
                    sv = ev_str(rhs, syms, areas)
                    if sv is not None:
                        syms[lhs] = cur + sv
                    else:
                        syms.pop(lhs, None)
                elif isinstance(cur, int):
                    v = ev(rhs, syms)
                    if v is not None:
                        syms[lhs] = cur + v if m.group(2) == "+" else cur - v
                    else:
                        syms.pop(lhs, None)
                continue
            # standalone `_a--;` / `_a++;` statements (while-loop counters)
            m = re.match(r"^(\w+)(\+\+|--);$", line)
            if m and isinstance(syms.get(m.group(1)), int):
                syms[m.group(1)] += 1 if m.group(2) == "++" else -1
                continue
            m = re.match(r"^area = (area_\w+);", line)
            if m and m.group(1) in areas:
                area = areas[m.group(1)]
                # mirror into syms so the `"_Tile" + <var>` fallback resolves
                # the bare-`area` tile idiom — Town_B.gml:31/74/113 are the
                # only 3 rooms in the game authored as `"_Tile" + area + "00N"`
                # (the _TownB_00/01/02 streets were silently dropped without it)
                syms["area"] = area
                continue
            # normalize assignment-form calls: "_x = data_spawn(...)" etc.
            # Keep the assigned NAME: `var _dk = data_spawn(...)` binds _dk to
            # the row's datakey; a later spawn's extras can reference it
            # ("..._SpawnDatakey" + _dk — the PushableRefresher target, §2.2).
            m2 = re.match(r"^(?:var )?(\w+) = ((?:data_spawn|data_spawn_2a|data_exit)\(.+)$", line)
            pending_dk = None
            pending_exit_var = None
            if m2:
                line = m2.group(2)
                if line.startswith("data_spawn"):
                    pending_dk = m2.group(1)
                elif line.startswith("data_exit"):
                    # `_exit = data_exit(...)` returns the exit NAME; bind it so
                    # `_exit2 = _exit` return chains and ds_map_set stashes resolve
                    # instead of leaking the previous room's value.
                    pending_exit_var = m2.group(1)
            m = re.match(r"^(?:var )?(\w+) = (.+);$", line)
            if m and not m.group(2).startswith("data_"):
                rhs = m.group(2)
                pm = re.match(r"global\.(PI_\w+)$", rhs)   # palette-index symbol
                if pm:
                    syms[m.group(1)] = "PI:" + pm.group(1)
                    continue
                # `_x = val(ds_map_find_value(g.dm_rm, KEY), DEFAULT)` — the town
                # "Backside" return-goto reader. ev_str can't evaluate the val()
                # call, so today the assignment silently no-ops and the PREVIOUS
                # room's _exit1/_exit2 leaks forward (TownA_089 LEFT -> _TownA_600
                # instead of the street door). Model g.dm_rm: use the stashed
                # writer value if we have it (runtime-exact), else the authored
                # DEFAULT. CLEAR on total failure -- never leave a stale value.
                mval = re.match(
                    r"^val\(ds_map_find_value\(g\.dm_rm,\s*(.+?)\),\s*(.+)\)$", rhs)
                if mval:
                    key = ev_str(mval.group(1), syms, areas)
                    resolved = dm_rm.get(key) if key is not None else None
                    if resolved is None:
                        resolved = ev_str(mval.group(2), syms, areas)
                    if resolved is not None:
                        syms[m.group(1)] = resolved
                    else:
                        syms.pop(m.group(1), None)
                    continue
                # `_val = string_copy(STR, INDEX, COUNT)` (GM 1-indexed substring).
                # Only West_A:1215 `string_copy(_exit, string_length(_exit) - 3, 2)`
                # -> _val = "00", which feeds the GameEnd room's L/R return gotos
                # (_val + EXR0_/EXL0_ -> _WestA_0010/_WestA_0020). Skipped before
                # (function-call rhs) so both exits came out goto:null. STR is a
                # tracked string; INDEX may nest string_length (ev folds it).
                msc = re.match(r"^string_copy\((.+)\)$", rhs)
                if msc:
                    sa = split_args(msc.group(1))
                    if len(sa) == 3:
                        base = syms.get(sa[0].strip())
                        if not isinstance(base, str):
                            base = ev_str(sa[0], syms, areas)
                        idx = ev(sa[1], syms)
                        cnt = ev(sa[2], syms)
                        if isinstance(base, str) and idx is not None and cnt is not None:
                            syms[m.group(1)] = base[idx - 1:idx - 1 + cnt]
                    continue
                # arithmetic rhs: ev() handles nested parens — only FUNCTION
                # CALLS (`name(`) are out of its grammar, EXCEPT the foldable
                # single-arg calls ev() now reduces (sprite_get_width/height,
                # string_length — the _WestA_3B00 clm3 rider). The old `"(" not in
                # rhs` guard silently skipped `y3 = (row0 + 11) << 3;`
                # re-assignments, leaving y3 STALE from an earlier room — the
                # t3 "stalfos hangs at the wrong height" bug (PalcA_006 StalA
                # authored (row0+11)<<3 = 88, extracted as a stale 184).
                if not re.search(r"\w\(", rhs) or re.search(
                        r"\b(?:sprite_get_width|sprite_get_height|string_length|abs|sign_)\(", rhs):
                    v = ev(rhs, syms)
                    if v is not None:
                        syms[m.group(1)] = v
                        if m.group(1) == "rm_num":
                            syms["rm_num_"] = hex_str(v)
                        continue
                # `_exit2 = _exit` return-chain: propagate a bare tracked string
                # var so the sibling return goto resolves instead of leaking (D2).
                if rhs.isidentifier() and isinstance(syms.get(rhs), str):
                    syms[m.group(1)] = syms[rhs]
                    continue
                if '"' in rhs or "hex_str(" in rhs or "area_" in rhs:
                    sv = ev_str(rhs, syms, areas)
                    if sv is not None:
                        syms[m.group(1)] = sv
                continue
            if line.startswith("set_rm_data("):
                rm = None
                tile = None
                if area is None or "rm_num" not in syms:
                    continue
                rm = area + room_hex(syms["rm_num"])
                # town attribution (set_rm_data.gml:126-137): a "_Town"+name
                # extras arg stamps dm_rm[<rm>_Town_Num] — the rando hint
                # census's _Area source (data_spawn.gml:11-12,378-389). Two
                # authored forms: literal "_Town_Rauru" and "_Town" +
                # _town_name1 (Town_B). Validated against the dm_town census
                # (init_data_town_1a.gml) so "_Town_Outside"-style dm_rm keys
                # can't leak in.
                VALID_TOWNS = ("_Rauru", "_Ruto", "_Saria", "_Mido",
                               "_Nabooru", "_Darunia", "_New_Kasuto",
                               "_Old_Kasuto", "_Bulblin")
                mt = re.search(r'"_Town" \+ (\w+)', line)
                tn = None
                if mt and isinstance(syms.get(mt.group(1)), str):
                    tn = syms[mt.group(1)]
                else:
                    mt = re.search(r'"_Town(_\w+?)"', line)
                    if mt and mt.group(1) in VALID_TOWNS:
                        tn = mt.group(1)
                if tn in VALID_TOWNS:
                    towns[rm] = tn
                # tile arg: "_Tile" + area_XX + "NNN"  |  "_Tile<name>"  |
                # "_Tile" + <tracked string var> (only PalcG_064, the ShadowLonk
                # room — `var _file = area_PG + "064"`; without this its obj-35
                # spawn is dropped and the Shadow fight has no in-game trigger)
                m = re.search(r'"_Tile" \+ (area_\w+) \+ "(\w+)"', line)
                if m and m.group(1) in areas:
                    tile = (areas[m.group(1)] + m.group(2)).lstrip("_")
                else:
                    m = re.search(r'"_Tile([^"]+)"', line)
                    if m:
                        tile = m.group(1).lstrip("_")
                    else:
                        m = re.search(r'"_Tile" \+ (\w+)(?: \+ "(\w+)")?', line)
                        if m and isinstance(syms.get(m.group(1)), str):
                            tile = (syms[m.group(1)] + (m.group(2) or "")).lstrip("_")
                if tile is not None:
                    # OWNERSHIP = the room whose area prefix matches the tile's
                    # (main.gd:2193-2200's rule; the loader trusts tiles[t].room
                    # first). Plain file-sort "first wins" mis-binds a cross-area
                    # tile when a BORROWING room sorts earlier than the tile's home
                    # room (e.g. _MazIs_C0 before _WestA_00 for WestA_000, or the
                    # _DthMt_* rooms before their _WestA_* homes). Prefer the first
                    # area-matching room; if a later match supersedes an earlier
                    # borrower, hand it the tile and demote the borrower to its own
                    # per-room list (rows already accumulated get moved, not lost).
                    is_match = (area == "_" + tile[:5] + "_")
                    if tile not in room_of_tile:
                        room_of_tile[tile] = rm
                        owner_is_match[tile] = is_match
                        out[tile] = {"room": rm, "spawns": []}
                    elif is_match and not owner_is_match.get(tile, False) \
                            and room_of_tile[tile] != rm:
                        old = room_of_tile[tile]
                        rooms.setdefault(old, {"tile": tile, "exits": []})["spawns"] \
                            = out[tile]["spawns"]
                        room_of_tile[tile] = rm
                        owner_is_match[tile] = True
                        out[tile] = {"room": rm, "spawns": []}
                    rooms[rm] = {"tile": tile, "exits": []}
                    # set_rm_data.gml:268-276: "_Dark" + hex -> dm_rm _DarkRoom
                    for a in split_args(line[line.index("(") + 1:line.rindex(")")])[2:]:
                        v = resolve_extra(a, syms, areas)
                        if isinstance(v, str) and v.startswith("_Dark"):
                            rooms[rm]["dark"] = gm_str_hex(v[len("_Dark"):])
                        elif v is None and "_Dark" in a:
                            print("UNRESOLVED dark arg:", rm, a)
                    # NON-OWNER of an already-seen tile: seed an authoritative
                    # per-room spawn list so an authored-EMPTY shared-tile room
                    # shows nothing (kills the owner-NPC leak) instead of falling
                    # back to the tile owner's rows. Owner rooms keep their rows in
                    # the tile list and get no per-room `spawns` key.
                    if room_of_tile[tile] != rm:
                        rooms[rm]["spawns"] = []
                    apply_room_dims(syms, tile)   # per-room clms0/row0/clmA/...
                    m = re.search(r'"_Encounter"', line)
                    if m:
                        rooms[rm]["encounter"] = 1
                continue
            if line.startswith("ds_map_set(g.dm_rm,"):
                # capture exit-NAME stashes into the g.dm_rm model so a later
                # val(ds_map_find_value(g.dm_rm, KEY), DEFAULT) reader resolves
                # runtime-exact (the town "Backside" chain). Only string values
                # matter; numeric/flag stashes fail ev_str and are ignored.
                inner = line[len("ds_map_set("):line.rfind(")")]
                a = split_args(inner)
                if len(a) == 3:
                    k = ev_str(a[1], syms, areas)
                    if k is not None:
                        # `ds_map_set(g.dm_rm, _exit + "_Draw_Open_Exit", 1)`
                        # (rm_data_init_Town_A/_West_A, 12 sites) -> the exit is
                        # an "open hole" door (Exit_construct:63-65 is_draw_open_
                        # exit; Exit_draw:9-16 draws the C_BLK1 ww x 32 hole when
                        # LIVE-open). data_exit already appended the row, so stamp
                        # draw_open onto it. `_exit` is a tracked exit NAME local.
                        if k.endswith("_Draw_Open_Exit"):
                            exn = k[:-len("_Draw_Open_Exit")]
                            for _ex in rooms.get(rm, {}).get("exits", []):
                                if _ex.get("name") == exn:
                                    _ex["draw_open"] = 1
                                    break
                            continue
                        vexpr = a[2].strip()
                        v = syms[vexpr] if isinstance(syms.get(vexpr), str) \
                            else ev_str(vexpr, syms, areas)
                        if v is not None:
                            dm_rm[k] = v
                            # town fast-travel doors: `dm_rm[town+"_FastTravel_
                            # _ExitA"] = _exit` marks the street exit that gets
                            # the lit TorchA at room start (g_Room_Start:817-864)
                            # only the town's ExitA (street door) gets the torch
                            # (g_Room_Start:821 tests town+"_FastTravel_ExitA");
                            # the ExitB rows are the interiors' network keys.
                            mft = re.match(r"^(_\w+?)_FastTravel_ExitA$", k)
                            if mft and isinstance(v, str):
                                fast_travel[v] = mft.group(1)
                continue
            if line.startswith("data_exit(") and rm is not None and rm in rooms:
                inner = line[len("data_exit("):line.rfind(")")]
                args = split_args(inner)
                if len(args) < 9:
                    continue
                num = ev(args[0], syms)
                vals = [ev(a, syms) for a in args[3:9]]
                if num is None or None in vals:
                    skipped += 1
                    continue
                if pending_exit_var is not None:
                    # bind `_exit` to this row's NAME (same form as the registry
                    # entry below) so return chains + ds_map stashes resolve.
                    syms[pending_exit_var] = rm + hex2(num)
                goto = None
                if len(args) >= 10:
                    g = args[9].strip()
                    if NUM.match(g) and int(g) == 0:
                        goto = "OW"
                    else:
                        gs = ev_str(g, syms, areas)
                        if gs is not None:
                            goto = normalize_exit_name(gs, area)
                # exit TYPE (arg[1]): base types etA0/B0/C0/D0 = STANDARD/DOOR/
                # ELEVATOR/PIPE (g_Create.gml:1198-1201: 0/16/32/64) plus the
                # composed tokens the data actually uses (RoomData_Create.gml:
                # 417-427): etA1 = etA0|FallScene_BIT_DOWN(262144), etA4 =
                # etA0|EXIT_BIT_VERT1(4), etB2 = etB0|FallScene_BIT_RIGHT(65536),
                # etB3 = etB0|FallScene_BIT_LEFT(131072) (fall_scene_* locals =
                # g.FallScene_BIT_* :329-331; bits g_Create.gml:1202-1207).
                # The PC exit scan routes on (exit_type & 240) -- PC_update_1c:
                # 208 -- so the port bit-tests the low nibble class; the
                # FallScene/VERT flavor bits ride along for future fall-scene
                # fidelity.
                etype = {"etA0": 0, "etB0": 16, "etC0": 32, "etD0": 64,
                         "etA1": 0 | 262144, "etA4": 0 | 4,
                         "etB2": 16 | 65536, "etB3": 16 | 131072}.get(args[1].strip())
                # arg[2] = _OPEN: only OPEN exits are traversable (the PC exit
                # scan requires it -- PC_update_1c:163 `if (open && rectInRect`).
                # Authored-closed doors (church, wise-man interiors) stay shut
                # until an NPC/quest toggles them.
                op = ev(args[2], syms)
                exit_entry = {
                    "name": rm + hex2(num), "num": num, "type": etype,
                    "x": vals[0], "y": vals[1], "w": vals[2], "h": vals[3],
                    "spawn_x": vals[4], "spawn_y": vals[5], "goto": goto,
                    "open": 1 if op is None else (1 if op else 0),
                }
                # data_exit optional args (data_exit.gml:113-124): arg[10] =
                # _DOOR_ID (Exit_construct:76-84 switch 0 -> Doorway1_SPR / 1 ->
                # sprite 717 doorway art), arg[11] = _PAL_IDX (the exit palette,
                # Exit_construct:86 GO_init_palidx). Both are OPTIONAL trailing
                # args -- emit only when authored (door_id only the 0/1 art
                # cases, GM's -1 default means no doorway sprite).
                if len(args) >= 11:
                    did = ev(args[10], syms)
                    if did is not None and did in (0, 1):
                        exit_entry["door_id"] = did
                if len(args) >= 12:
                    pal = resolve_pal_arg(args[11], syms)
                    if pal is not None:
                        exit_entry["pal_idx"] = pal
                # A second data_exit with the same name writes over the first and
                # keeps its place in the list (data_exit.gml:40, 74-85, 128-131):
                # _MazIs_FA10, rm_data_init_MazIs_A.gml:692-693.
                exl = rooms[rm]["exits"]
                at = [x["name"] for x in exl].index(exit_entry["name"]) \
                    if any(x["name"] == exit_entry["name"] for x in exl) else len(exl)
                exl[at:at + 1] = [exit_entry]
                continue
            # data_Elev(EXIT_NUMS, cx, cy [, SHAFT_ROWS]) -> a PRIO Elevator (obj
            # 196) at TILE (cx,cy); GM Elevator_init2 reads _x/_y with <<3, so the
            # args are tile coords (unlike data_spawn's pixel args). EXIT_NUMS is a
            # concat of 2-hex exit-num strings (EXD0_="40" down, EXU0_="80" up) for
            # the shaft exits this elevator serves; 0 = decorative (serves none).
            if line.startswith("data_Elev(") and rm is not None and tile is not None:
                inner = line[len("data_Elev("):line.rfind(")")]
                args = split_args(inner)
                if len(args) < 3:
                    continue
                a0 = args[0].strip()
                exit_data = "" if (NUM.match(a0) and int(a0) == 0) \
                    else ev_str(a0, syms, areas)
                cx = ev(args[1], syms)
                cy = ev(args[2], syms)
                if exit_data is None or cx is None or cy is None:
                    skipped += 1
                    continue
                entry = {
                    "obj": "ElevA", "id": 196, "ver": 1,
                    "x": cx << 3, "y": cy << 3, "trigger": "PRIO",
                    "exit_data": exit_data,
                }
                if len(args) >= 4:
                    sr = args[3].strip().strip('"')
                    if sr:
                        entry["shaft_rows"] = sr
                # NON-OWNER shared-tile room: per-room list (rooms[rm].spawns);
                # OWNER: the tile list. Owner path byte-unchanged.
                if room_of_tile.get(tile) != rm:
                    rooms.setdefault(rm, {"tile": tile, "exits": []}) \
                        .setdefault("spawns", []).append(entry)
                else:
                    out[tile]["spawns"].append(entry)
                total += 1
                continue
            if line.startswith("data_spawn(") and rm is not None and tile is not None:
                inner = line[len("data_spawn("):line.rfind(")")]
                args = split_args(inner)
                if len(args) < 5:
                    continue
                trigger = "PRXM" if "_PRXM" in args[0] else "PRIO"
                oid = ev(args[1], syms)
                ver = ev(args[2], syms)
                x = ev(args[3], syms)
                y = ev(args[4], syms)
                if None in (oid, ver, x, y):
                    skipped += 1
                    continue
                # A tile file owned by an EARLIER room (quest variant, or a shared
                # town-basement tile) can hold only the OWNER's rows in the tile-
                # keyed spawn list. A NON-OWNER shared-tile room's rows are
                # attributed to its PER-ROOM list (rooms[rm].spawns) so the loader
                # can pick them via current_room. Generalizes the session-23 NPC_6
                # master mechanism to EVERY object; owner rows stay in the tile list
                # (byte-unchanged) so each row lands in exactly one list.
                non_owner = room_of_tile.get(tile) != rm
                # datakey producer/consumer key: the per-room branch binds by rm,
                # the owner branch by tile. Producer + consumer always share a room
                # (sequential in one set_rm_data), so this row's non_owner flag
                # selects the matching key space.
                dk_key = rm if non_owner else tile
                # extras: EVERY arg past y lands raw+positional in _Data1..N AND
                # runs data_spawn's name ladder (SPAWN_EXTRAS_PLAN §1.1/§2)
                named = {}
                extras = []
                for extra in args[5:]:
                    # "<...>Datakey" + _dk  (§2.2): the RETURN VALUE of an
                    # earlier data_spawn names the TARGET row (PushableRefresher
                    # "_SpawnDatakey", Challenge_Secret01 "_NPC_Spawn_Datakey")
                    dm = re.search(r'\+\s*(\w+)\s*$', extra.strip()) \
                        if "Datakey" in extra else None
                    if dm is not None and dm.group(1) in dk_bind \
                            and dk_bind[dm.group(1)][0] == dk_key:
                        named["target_i"] = dk_bind[dm.group(1)][1]
                        extras.append("_TargetSpawn%d" % named["target_i"])
                        continue
                    val = resolve_extra(extra, syms, areas)
                    if isinstance(val, tuple):           # ("PAL", name): _PI arg
                        extras.append("_PI" + val[1])
                        named.setdefault("pal", val[1])  # GM: first _PI wins
                        continue
                    if val is None:
                        unresolved += 1
                        if len(unresolved_samples) < 8:
                            unresolved_samples.append(extra[:70])
                        extras.append(None)              # keep slot alignment
                        continue
                    extras.append(val)
                    if isinstance(val, str):             # ladder: strings only
                        apply_extra_ladder(named, val)
                entry = {
                    "obj": obj_names.get(oid, "obj_%d" % oid),
                    "id": oid, "ver": ver, "x": x, "y": y, "trigger": trigger,
                }
                entry.update(named)
                if extras:
                    entry["extras"] = extras
                if non_owner:
                    # per-room list keyed by the room id (rooms[rm] exists from
                    # set_rm_data; non-owner rooms were pre-seeded spawns=[]). The
                    # loader picks it via current_room.
                    spawn_list = rooms.setdefault(rm, {"tile": tile, "exits": []}) \
                        .setdefault("spawns", [])
                    spawn_list.append(entry)
                    total += 1
                    if pending_dk:                        # `var _dk = data_spawn(...)`
                        dk_bind[pending_dk] = (rm, len(spawn_list))
                    continue
                out[tile]["spawns"].append(entry)
                total += 1
                if pending_dk:                            # `var _dk = data_spawn(...)`
                    dk_bind[pending_dk] = (tile, len(out[tile]["spawns"]))
                continue
            if line.startswith("data_spawn_2a(") and rm is not None and tile is not None:
                # challenge-form spawns (§2.1): data_spawn_2a(tag, obj, ver, x,
                # y, [pal_idx], extras...) — no trigger arg; tag is arg 0
                # ("_Challenge"). ~10 rows game-wide (Challenge_SwitchB 264 ×5,
                # 261/262 ×3, 278/279 ×2).
                inner = line[len("data_spawn_2a("):line.rfind(")")]
                args = split_args(inner)
                if len(args) < 5:
                    continue
                non_owner = room_of_tile.get(tile) != rm
                oid = ev(args[1], syms)
                ver = ev(args[2], syms)
                x = ev(args[3], syms)
                y = ev(args[4], syms)
                if None in (oid, ver, x, y):
                    skipped += 1
                    continue
                named = {}
                extras = []
                for extra in args[6:]:
                    val = resolve_extra(extra, syms, areas)
                    if isinstance(val, tuple):
                        extras.append("_PI" + val[1])
                        named.setdefault("pal", val[1])
                        continue
                    if val is None:
                        unresolved += 1
                        extras.append(None)
                        continue
                    extras.append(val)
                    if isinstance(val, str):
                        apply_extra_ladder(named, val)
                entry = {
                    "obj": obj_names.get(oid, "obj_%d" % oid),
                    "id": oid, "ver": ver, "x": x, "y": y,
                    "trigger": "CHALLENGE",
                }
                entry.update(named)
                if extras:
                    entry["extras"] = extras
                if non_owner:
                    spawn_list = rooms.setdefault(rm, {"tile": tile, "exits": []}) \
                        .setdefault("spawns", [])
                    spawn_list.append(entry)
                    total += 1
                    if pending_dk:
                        dk_bind[pending_dk] = (rm, len(spawn_list))
                    continue
                out[tile]["spawns"].append(entry)
                total += 1
                if pending_dk:
                    dk_bind[pending_dk] = (tile, len(out[tile]["spawns"]))
                continue
            if line.startswith("data_spin_trap(") and rm is not None and tile is not None:
                # data_spin_trap(obj, ver, x, y, [pal_idx], [length], [spin dir],
                # [rev duration], [angle]) -- SpikeTrapC (208) / FireRope (217).
                # data_spin_trap.gml:11 registers the row through data_spawn_3a(
                # rm_name + "_PRIO", ...) -- a PRIO row at THIS call's position
                # (the per-trigger ordinal the spawn datakey / rando derive from),
                # pal stored only when != -1 (data_spawn_3a.gml:30-33). Then
                # :12-27 stash the optional positional args under the datakey:
                # _Length, _MoveDir (raw; init2 applies sign()), _Duration, and
                # _Angle = arg mod 360. Any further arg is NEVER read -- the five
                # MazIs_A_2 calls passing "_Qualified_Quest_Nums02" as arg 9 get
                # no quest gate in GM (GameObject_create.gml:29-37 reads only the
                # dm_spawn key, which data_spin_trap never writes). Previously no
                # handler existed, so all 38 shipped calls were silently dropped.
                # Each arg is evaluated exactly once, in order (`_a++` mutates).
                inner = line[len("data_spin_trap("):line.rfind(")")]
                args = split_args(inner)
                if len(args) < 4:
                    continue
                oid = ev(args[0], syms)
                ver = ev(args[1], syms)
                x = ev(args[2], syms)
                y = ev(args[3], syms)
                if None in (oid, ver, x, y):
                    skipped += 1
                    continue
                entry = {
                    "obj": obj_names.get(oid, "obj_%d" % oid),
                    "id": oid, "ver": ver, "x": x, "y": y, "trigger": "PRIO",
                }
                if len(args) > 4:                       # arg 4: palette index
                    pal = resolve_pal_arg(args[4], syms)
                    if pal is not None:
                        entry["pal"] = pal
                for ai, key in ((5, "length"), (6, "dir"), (7, "duration"),
                                (8, "angle")):
                    if len(args) > ai:
                        av = ev(args[ai], syms)
                        if av is None:
                            unresolved += 1
                            if len(unresolved_samples) < 8:
                                unresolved_samples.append(args[ai][:70])
                            continue
                        if key == "angle":
                            # GM `mod` truncates toward zero (sign of dividend)
                            av = int(math.fmod(av, 360))
                        entry[key] = av
                if room_of_tile.get(tile) != rm:
                    rooms.setdefault(rm, {"tile": tile, "exits": []}) \
                        .setdefault("spawns", []).append(entry)
                else:
                    out[tile]["spawns"].append(entry)
                total += 1
                continue
            if line.startswith("data_Platform(") and rm is not None and tile is not None:
                # data_Platform(obj, ver, x, y, [pal_idx], [dir], [start], [path],
                # [hspd], [vspd], [width]) -> data_spawn_2a(STR_Platform, ...) with
                # the STR_Direction/Start/Path/HSPD/VSPD/Width named stashes. No
                # handler existed, so PlatformRaft (257, East_A x4) and PlatformA
                # (254, MazIs_A_2 x10) were silently dropped (DEFERRED session-21).
                # x/y are the placement TOP-LEFT (data_Platform names them _XL/_YT).
                inner = line[len("data_Platform("):line.rfind(")")]
                args = split_args(inner)
                if len(args) < 4:
                    continue
                oid = ev(args[0], syms)
                ver = ev(args[1], syms)
                x = ev(args[2], syms)
                y = ev(args[3], syms)
                if None in (oid, ver, x, y):
                    skipped += 1
                    continue
                entry = {
                    "obj": obj_names.get(oid, "obj_%d" % oid),
                    "id": oid, "ver": ver, "x": x, "y": y, "trigger": "PRIO",
                }
                if len(args) > 4:                       # arg 4: palette index
                    pal = resolve_pal_arg(args[4], syms)
                    if pal is not None:
                        entry["pal"] = pal
                if len(args) > 5:                       # arg 5: direction sign_()
                    dv = ev(args[5], syms)
                    if dv is not None:
                        entry["dir"] = 1 if dv > 0 else -1   # GM sign_(0) = -1
                if len(args) > 6:                       # arg 6: start path index
                    sv = ev(args[6], syms)
                    if sv is not None:
                        entry["start"] = sv
                if len(args) > 7:                       # arg 7: path ("_Dock" | rc pack)
                    pv = ev_str(args[7], syms, areas)
                    if pv is not None:
                        entry["path"] = pv
                if len(args) > 8:                       # arg 8/9: hspd/vspd ($10 = 1px/f)
                    hv = ev(args[8], syms)
                    if hv is not None:
                        entry["hspd"] = hv
                if len(args) > 9:
                    vv = ev(args[9], syms)
                    if vv is not None:
                        entry["vspd"] = vv
                if len(args) > 10:                      # arg 10: width override (px)
                    wv = ev(args[10], syms)
                    if wv is not None:
                        entry["width"] = wv
                # NON-OWNER shared-tile room: per-room list; OWNER: the tile list.
                if room_of_tile.get(tile) != rm:
                    rooms.setdefault(rm, {"tile": tile, "exits": []}) \
                        .setdefault("spawns", []).append(entry)
                else:
                    out[tile]["spawns"].append(entry)
                total += 1
                continue

    # stamp the fast-travel town onto its exit row (torch spawn cue for Main)
    n_ft = 0
    for rr in rooms.values():
        for ex in rr.get("exits", []):
            t = fast_travel.get(ex["name"])
            if t:
                ex["fast_travel"] = t
                n_ft += 1
    print(f"fast-travel exits stamped: {n_ft} (of {len(fast_travel)} keys)")
    json.dump({"tiles": out, "rooms": rooms, "towns": towns},
              open(OUT, "w"), indent=1)
    print(f"town-attributed rooms: {len(towns)}")
    n_with = sum(1 for v in out.values() if v["spawns"])
    print(f"tiles: {len(out)} ({n_with} with spawns), spawns: {total}, skipped: {skipped}")
    print(f"unresolved extras: {unresolved} {unresolved_samples}")
    # top spawned objects + new named-field histogram
    from collections import Counter
    c = Counter(s["obj"] for v in out.values() for s in v["spawns"])
    print("top objects:", c.most_common(12))
    nf = Counter()
    for v in out.values():
        for s in v["spawns"]:
            for k in ("quest", "pal", "dir", "speed", "depth", "duration",
                      "distance", "timing", "brightness", "treasure_map",
                      "quest_id", "spell_id", "sequence", "palette", "extras"):
                if k in s:
                    nf[k] += 1
    print("named extras:", dict(nf))
    print("MazIs_254 Blooby:", [s for v in [out.get("MazIs_254", {"spawns": []})]
                                for s in v["spawns"] if s["obj"] == "Blooby"][:2])
    print("EastA_002:", json.dumps(out.get("EastA_002", {}), indent=1)[:400])


def split_args(s):
    args = []
    depth = 0
    cur = ""
    in_str = False
    for ch in s:
        if ch == '"':
            in_str = not in_str
        if not in_str:
            if ch in "([":
                depth += 1
            elif ch in ")]":
                depth -= 1
            elif ch == "," and depth == 0:
                args.append(cur.strip())
                cur = ""
                continue
        cur += ch
    if cur.strip():
        args.append(cur.strip())
    return args


if __name__ == "__main__":
    main()

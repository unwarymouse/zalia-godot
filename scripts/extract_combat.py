"""Extract the ZALiA combat system tables -> godot/data/combat.json.

Sources (all decompiled GML):
  init_body_hb_data.gml    -> dg_BODY_HB rows  [xoff, yoff, w, h, r]
  init_shield_hb_data.gml  -> dg_ShieldHB rows [xoff, yoff, w, h, r]
  GameObjectData_Create    -> per-(object,ver) data_go_prop2 rows:
      {pal, body_hb, cs_off, hp_idx, atk_lvl, xp_idx, respawn, drop,
       react_sword, react_proj, react_thun, react_enigma, xp_drain}
  PC_init                  -> dl_ATTACK_DAMAGE, sword box sizes, bounce/stun/pushback
Constants: HB_ADJ_X/Y=0, W/H=1 (g_Create). sprite_get_width(...) resolved from
sprites.json. spell bits (dm_Spell _Name registration): SHIELD=1 JUMP=2 LIFE=4
FAIRY=8 FIRE=16 REFLECT=32.
"""
import json
import os
import re

BASE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CODE = os.path.join(BASE, "extracted", "code")
OUT = os.path.join(BASE, "godot", "data", "combat.json")

HB_ADJ = {"HB_ADJ_X": 0, "HB_ADJ_Y": 0, "HB_ADJ_W": 1, "HB_ADJ_H": 1}
# data_go_prop2 palette codes (GameObjectData_Create: PIa = global.PI_MOB_ORG ...)
PI_NAMES = {"PIa": "ORG", "PIb": "RED", "PIc": "BLU", "PId": "PUR"}
smeta = {x["Name"]: x for x in json.load(open(os.path.join(BASE, "extracted", "meta", "sprites.json")))}
# known sprite dims used inside the HB tables; the Ganons are ids 624, 339 and 127 (g_Create)
GANON = {"g.Ganon1_SPRITE1": "spr_Moai_1a", "g.Ganon2_SPRITE1": "spr_Ganon_Form2_1a",
         "g.Ganon3_SPRITE1": "spr_Slime_Body1_Large1a"}
SPR_W = {"spr_Placement_64x08": 64, "spr_Placement_16x32": 16,
         "spr_Zelda_Placement_1": smeta.get("spr_Zelda_Placement_1", {}).get("Width", 16),
         "spr_cloud_2a": smeta.get("spr_cloud_2a", {}).get("Width", 16),
         **{k: smeta[n]["Width"] for k, n in GANON.items()}}
SPR_H = {"spr_Placement_16x32": 32,
         "spr_Zelda_Placement_1": smeta.get("spr_Zelda_Placement_1", {}).get("Height", 32),
         "spr_cloud_2a": smeta.get("spr_cloud_2a", {}).get("Height", 16),
         **{k: smeta[n]["Height"] for k, n in GANON.items()}}


GRID_W = {"dg_BODY_HB": 255, "dg_ShieldHB": 255}


def evx(tok, syms):
    """Compat shim for the object/attack parsers: evaluate a plain arithmetic
    expression (int literals, HB_ADJ, sprite_get, local vars) with no grid refs."""
    return _eval(tok, syms, {}, "")


def _eval(expr, syms, rows, grid):
    """Evaluate a GML hitbox-table expression: int literals, +/- << >> and parens,
    local vars (syms), HB_ADJ_*, sprite_get_width/height(), ds_grid_width/height(),
    and ds_grid_get(<grid>, ROW, COL) self-refs (ROW may itself be a var/expr).
    Returns None if anything is unresolvable."""
    expr = expr.strip()
    expr = re.sub(r"sprite_get_width\(([\w.]+)\)",
                  lambda m: str(SPR_W.get(m.group(1), 16)), expr)
    expr = re.sub(r"sprite_get_height\(([\w.]+)\)",
                  lambda m: str(SPR_H.get(m.group(1), 16)), expr)
    expr = re.sub(r"ds_grid_width\([\w.]+\)", str(GRID_W.get(grid, 255)), expr)
    expr = re.sub(r"ds_grid_height\([\w.]+\)", "5", expr)
    gg = re.compile(r"ds_grid_get\(" + re.escape(grid) + r",\s*([^,]+?),\s*(\d+)\)")

    def _gg(m):
        r = _eval(m.group(1), syms, rows, grid)
        if r is None:
            return "None"
        return str(rows.get(int(r), [0, 0, 0, 0, 0])[int(m.group(2))])

    prev = None
    while prev != expr:                      # resolve nested/repeated grid gets
        prev = expr
        expr = gg.sub(_gg, expr)

    def _name(m):
        n = m.group(0)
        if n in HB_ADJ:
            return str(HB_ADJ[n])
        if n in syms and syms[n] is not None:
            return str(syms[n])
        return "None"

    expr = re.sub(r"[A-Za-z_]\w*", _name, expr)
    if "None" in expr:
        return None
    try:
        return int(eval(expr, {"__builtins__": {}}, {}))   # ints, + - << >> ( )
    except Exception:
        return None


def parse_grid(fname, grid, default_fill=False):
    """Return {row: [c0..c4]} for every ds_grid_set(<grid>, row, col, expr). A tiny
    interpreter tracks local var assignments (var X = e; X = e; X++) so the
    variable-indexed rows (var _I1 = 26; _i++; ...) and shift/paren/grid_get
    expressions the old parser dropped are all captured. `default_fill` replays the
    GM's fill loop first so unset rows get the default [2,3,13,11] instead of 0s."""
    rows = {}
    syms = {}
    lines = [l.rstrip("\n").strip() for l in open(os.path.join(CODE, fname), encoding="utf-8")]

    if default_fill:
        # the fill loop's body (row token = the loop var) precedes the first
        # explicit digit-indexed row; evaluate it to get the default row.
        default = [0, 0, 0, 0, 0]
        for line in lines:
            m = re.match(rf"ds_grid_set\({grid}, (\w+), (\d+), (.+)\);", line)
            if not m:
                continue
            if m.group(1).isdigit():
                break
            v = _eval(m.group(3), {}, {}, grid)
            if v is not None and int(m.group(2)) < 5:
                default[int(m.group(2))] = v
        for r in range(GRID_W.get(grid, 255)):
            rows[r] = list(default)

    for line in lines:
        m = re.match(r"([A-Za-z_]\w*)\+\+;", line)          # X++;
        if m and syms.get(m.group(1)) is not None:
            syms[m.group(1)] += 1
            continue
        m = re.match(r"(?:var )?([A-Za-z_]\w*) = (.+);", line)   # X = expr;
        if m and not m.group(2).startswith("ds_grid_set"):
            syms[m.group(1)] = _eval(m.group(2), syms, rows, grid)
            continue
        m = re.match(rf"ds_grid_set\({grid}, (\w+), (\d+), (.+)\);", line)
        if not m:
            continue
        rt, col, expr = m.group(1), int(m.group(2)), m.group(3)
        row = int(rt) if rt.isdigit() else syms.get(rt)
        if row is None:
            continue
        row = int(row)
        val = _eval(expr, syms, rows, grid)
        rows.setdefault(row, [0, 0, 0, 0, 0])
        if val is not None and col < 5:
            rows[row][col] = val
    return rows


def parse_cs_rows():
    """{row: 16 offsets} of dg_CS_OFF (init_cs_points_data.gml): top 1/2, bottom 1/2,
    right 1/2, left 1/2, x then y (setCSOffsets.gml)."""
    lines = [l.rstrip("\n") for l in open(os.path.join(
        CODE, "gml_Script_init_cs_points_data.gml"), encoding="utf-8")]
    lines = _resolve_mod_branches(lines, parse_mod_defaults())
    ids = [l.rstrip("\n").split("\t")[-1] for l in open(os.path.join(
        BASE, "extracted", "meta", "sprites_order.txt"), encoding="utf-8")]
    boss = {}
    for l in open(os.path.join(CODE, "gml_Script_g_Create.gml"), encoding="utf-8"):
        m = re.match(r"(Ganon\d_SPRITE1) = (\d+);", l.strip())
        if m:
            boss[m.group(1)] = ids[int(m.group(2))]
    grid, syms = {}, {}

    def size(m):
        name = m.group(2)
        return str(smeta[boss.get(name[2:], name)][{"width": "Width", "height": "Height"}[m.group(1)]])

    def ev(e):
        e = re.sub(r"sprite_get_(width|height)\(([\w.]+)\)", size, e)
        e = re.sub(r"ds_grid_get\(dg_CS_OFF, (\d+), (\d+)\)",
                   lambda m: "(%d)" % grid[int(m.group(1))][int(m.group(2))], e)
        return int(eval(e, {"__builtins__": {}}, syms))

    for l in lines:
        l = l.strip()
        m = re.match(r"ds_grid_set\(dg_CS_OFF, (\d+), (\d+), (.+)\);$", l)
        if m:
            grid.setdefault(int(m.group(1)), [0] * 16)[int(m.group(2))] = ev(m.group(3))
            continue
        m = re.match(r"(?:var )?(_\w+) = (.+);$", l)
        if m and "ds_grid_width" not in m.group(2):
            syms[m.group(1)] = ev(m.group(2))
        else:
            assert l.startswith("ds_grid_resize") or "ds_grid_width" in l, l
    return grid


def parse_mod_defaults():
    """Shipped mod-flag defaults: init_mod_control_props.gml assigns each
    mod_* several times in a row -- the LAST assignment wins at runtime.
    Only integer-literal assignments are tracked (the two flags the prop2
    authoring branches on -- mod_Ra_HP:148-149 and mod_STALFOS_CONTROL1:150-151,
    both final=1 -- are int literals; the handful of expression-valued mods
    like mod_ContinueFrom never gate combat rows)."""
    mods = {}
    for line in open(os.path.join(CODE, "gml_Script_init_mod_control_props.gml"),
                     encoding="utf-8"):
        m = re.match(r"^(mod_\w+) = (-?\d+);", line.strip())
        if m:
            mods[m.group(1)] = int(m.group(2))
    return mods


def _resolve_mod_branches(lines, mods):
    """Flatten `if (g.mod_X) { A } else { B }` into the branch the shipped mod
    defaults select (brace-matched, decompiler puts braces on their own lines).
    Non-mod lines pass through in order. GameObjectData_Create's only branch
    sites are mod gates (grep-verified); anything else passes through."""
    out = []
    i = 0
    n = len(lines)

    def block_close(j):          # j = index of a "{" line -> index of its "}"
        d = 0
        while j < n:
            s = lines[j].strip()
            if s == "{":
                d += 1
            elif s == "}":
                d -= 1
                if d == 0:
                    return j
            j += 1
        return n

    while i < n:
        s = lines[i].strip()
        m = re.match(r"^if \(g\.(mod_\w+)\)$", s)
        if m and i + 1 < n and lines[i + 1].strip() == "{":
            close = block_close(i + 1)
            body = lines[i + 2:close]
            els = []
            k = close + 1
            if k + 1 < n and lines[k].strip() == "else" and lines[k + 1].strip() == "{":
                eclose = block_close(k + 1)
                els = lines[k + 2:eclose]
                k = eclose + 1
            chosen = body if mods.get(m.group(1), 0) else els
            out.extend(_resolve_mod_branches(chosen, mods))
            i = k
            continue
        out.append(lines[i])
        i += 1
    return out


def parse_objects():
    """Per-(object,ver) combat rows from GameObjectData_Create data_go_prop2.

    SEQUENTIAL line-walk (evaluator-v2, RESEARCH_EXTRACTOR_V2 §1.3): locals take
    their value AS OF the row's line (the old whole-file regex prepass used each
    local's file-FINAL value, mis-valuing every row after a reassignment), and
    `o_name = object_get_name(object/_obj)` resolves the CURRENT object id (the
    old parser resolved it through the file-final id -- every `object = N` /
    `var _obj = N` block collapsed into BossExplosion(249)/Item(151), dropping
    52 objects). `if (g.mod_*)` rows take the shipped-mod branch
    (init_mod_control_props last-write-wins: mod_Ra_HP=1 -> Ra hp 15,
    mod_STALFOS_CONTROL1=1 -> StalA react_sword SWDd=247)."""
    names = {}
    for l in open(os.path.join(BASE, "extracted", "meta", "objects_order.txt"), encoding="utf-8"):
        i, n = l.rstrip("\n").split("\t")
        names[int(i)] = n
    name_to_id = {v: k for k, v in names.items()}
    mods = parse_mod_defaults()
    lines = _resolve_mod_branches(
        open(os.path.join(CODE, "gml_Script_GameObjectData_Create.gml"),
             encoding="utf-8").read().splitlines(), mods)

    fields = ["pal", "body_hb", "cs_off", "hp_idx", "atk_lvl", "xp_idx",
              "respawn", "drop", "react_sword", "react_proj", "react_thun", "react_enigma", "xp_drain"]
    syms = {}       # name -> int|None (None = unresolvable AT THIS LINE, blocks eval)
    pal_tag = {}    # name -> global PI name ("PI_MOB_ORG"...): palette provenance
    drop_tag = {}   # name -> "DRPa"/"DRPb"/"DRPc": drop-class provenance
    # only the four mob palettes are meaningful to apply_mob_palette; BGR/PC/GUI
    # palette-indexed rows keep pal null exactly like the old extractor.
    pal_name = {"PI_MOB_ORG": "ORG", "PI_MOB_RED": "RED",
                "PI_MOB_BLU": "BLU", "PI_MOB_PUR": "PUR"}
    out = {}
    cur_obj = None
    rows_total = 0
    rows_skipped = 0
    for raw in lines:
        line = raw.strip()
        if line in ("{", "}", "else", ""):
            continue
        # o_name = object_get_name(TOK): TOK is a literal object name, or a local
        # (object/_obj) holding the CURRENT id -- resolved via the sequential syms.
        m = re.match(r"o_name = object_get_name\((\w+)\);", line)
        if m:
            tok = m.group(1)
            if tok in name_to_id:
                cur_obj = tok
            else:
                v = syms.get(tok)
                cur_obj = names.get(v) if isinstance(v, int) else None
            continue
        # o_name = data_go_prop1(id, "...", ...) -> id names the object (the one
        # assignment-form site :1249 Octorok, plus the digit-form Item lines)
        m = re.match(r"(?:o_name = )?data_go_prop1\((\d+),", line)
        if m:
            cur_obj = names.get(int(m.group(1))) or cur_obj
            continue
        m = re.match(r'data_go_prop2\(o_name \+ "(\w+)", (.+)\);', line)
        if m:
            rows_total += 1
            if cur_obj is None:
                rows_skipped += 1
                continue
            ver = m.group(1)
            args = [a.strip() for a in m.group(2).split(",")]
            row = {}
            for i, f in enumerate(fields):
                if i < len(args):
                    row[f] = evx(args[i], syms)
            # palette (arg 0): resolve through the provenance tag (PIa..PId ->
            # ORG/RED/BLU/PUR; _PI1 = PIa copies the tag); literal 0/-1 stay
            # numeric from evx; BGR/PC/GUI tags stay null.
            if args and args[0] in pal_tag:
                row["pal"] = pal_name.get(pal_tag[args[0]])
            # drop (arg 7): symbolic class tag (DRPa none / DRPb JAR1|BAG1 /
            # DRPc JAR2|BAG3); a tracked local (_DRP = DRPa) yields its tag.
            if len(args) > 7:
                row["drop_tag"] = drop_tag.get(args[7], args[7])
            out.setdefault(cur_obj, {})[ver] = row
            continue
        # sequential assignment: `var X = e;` / `X = e;` -- palette tags, drop
        # tags, then plain arithmetic. Unresolvable CLEARS the symbol (a stale
        # earlier value must never leak into later rows).
        m = re.match(r"(?:var )?(\w+) = (.+);$", line)
        if m:
            name, rhs = m.group(1), m.group(2).strip()
            gm = re.match(r"global\.(PI_\w+)$", rhs)
            if gm:                              # PIa = global.PI_MOB_ORG
                pal_tag[name] = gm.group(1)
                continue
            if rhs in pal_tag:                  # _PI1 = PIa (tag copy)
                pal_tag[name] = pal_tag[rhs]
                continue
            if rhs in ("DRPa", "DRPb", "DRPc"):  # _DRP = DRPa (tag copy)
                drop_tag[name] = rhs
            else:
                drop_tag.pop(name, None)        # reassigned away from a tag
            pal_tag.pop(name, None)
            syms[name] = evx(rhs, syms)         # DRPa=0 resolves; DRPb/c -> None
            continue
    print(f"parse_objects: {rows_total} prop2 rows -> {len(out)} objects"
          f" ({rows_skipped} skipped: no current object)")
    return out


def parse_reflect_vuln():
    """dm_go_prop REFLECT_Vulnerable lists -> {OBJVER: [OBJVER, ...]}.

    data_REFLECT_vuln.gml:1-10 writes `<arg0>_REFLECT_Vulnerable<hex_str(i)>`
    = arg_i for i = 1..argc-1 (plus a `..._Vulnerable<arg_i>` = 1 membership
    key nobody reads back); GameObject_create.gml:92-101 (only while
    g.mod_REFLECT_more_obj, 1 in the shipped build) rebuilds dl_ProjVuln by
    walking `<OBJVER>_REFLECT_Vulnerable<hex_str(++i)>` from 1 until a key is
    missing, OBJVER = object_get_name(object_index) + hex_str(ver)
    (GameObject_create / GOC1_create: _OBJ_NAME + hex_str(ver); hex_str pads an
    odd-length hex to 2 digits, so ver 1..255 -> "%02X"). Every call in
    GameObjectData_Create has the shape
    `data_REFLECT_vuln(o_name + "VV", object_get_name(Obj) + "VV", ...)`:
    o_name is the CURRENT `o_name = object_get_name(TOK)` /
    `o_name = data_go_prop1(id, ...)` value (a bare data_go_prop1 call does not
    assign it). The map writes are replayed in file order (a repeated key
    overwrites index-wise) on the shipped-mod branch of every `if (g.mod_*)`.
    GameObjectData_Create runs once at boot (no quest / file dependency)."""
    names = {}
    for l in open(os.path.join(BASE, "extracted", "meta", "objects_order.txt"), encoding="utf-8"):
        i, n = l.rstrip("\n").split("\t")
        names[int(i)] = n
    name_to_id = {v: k for k, v in names.items()}
    mods = parse_mod_defaults()
    raw_lines = open(os.path.join(CODE, "gml_Script_GameObjectData_Create.gml"),
                     encoding="utf-8").read().splitlines()
    calls_in_file = sum(l.count("data_REFLECT_vuln(") for l in raw_lines)
    lines = _resolve_mod_branches(raw_lines, mods)
    syms = {}
    o_name = None
    dm = {}           # (key_prefix, index) -> entry, the dm_go_prop writes
    calls = 0
    for raw in lines:
        line = raw.strip()
        m = re.match(r"o_name = object_get_name\((\w+)\);$", line)
        if m:
            tok = m.group(1)
            if tok in name_to_id:
                o_name = tok
            else:
                v = syms.get(tok)
                o_name = names.get(v) if isinstance(v, int) else None
            continue
        m = re.match(r"o_name = data_go_prop1\((\d+),", line)
        if m:
            o_name = names.get(int(m.group(1)))
            continue
        m = re.match(r'o_name = "(.*)";$', line)
        if m:
            o_name = m.group(1)
            continue
        m = re.match(r'data_REFLECT_vuln\(o_name \+ "([0-9A-F]{2})", (.+)\);$', line)
        if m:
            calls += 1
            assert o_name, "data_REFLECT_vuln with no resolvable o_name: " + line
            key = o_name + m.group(1)
            args = [a.strip() for a in m.group(2).split(",")]
            assert args, "data_REFLECT_vuln with no entries (exits at :1-4): " + line
            for i, a in enumerate(args, 1):
                am = re.match(r'object_get_name\((\w+)\) \+ "([0-9A-F]{2})"$', a)
                assert am and am.group(1) in name_to_id, "unresolved vuln entry: " + a
                dm[(key, i)] = am.group(1) + am.group(2)
            continue
        m = re.match(r"(?:var )?(\w+) = (.+);$", line)
        if m:
            syms[m.group(1)] = evx(m.group(2).strip(), syms)
    out = {}
    for key in sorted({k for k, _ in dm}):
        lst = []
        i = 1
        while (key, i) in dm:            # GameObject_create.gml:97-100
            lst.append(dm[(key, i)])
            i += 1
        out[key] = lst
    assert calls == calls_in_file, f"data_REFLECT_vuln: parsed {calls} of {calls_in_file} calls"
    print(f"parse_reflect_vuln: {calls} data_REFLECT_vuln calls ({calls_in_file} in file)"
          f" -> {len(out)} OBJVER lists")
    return out


def parse_attack_damage():
    src = open(os.path.join(CODE, "gml_Script_PC_init.gml"), encoding="utf-8").read()
    dmg = {}
    for m in re.finditer(r"ds_list_set\(dl_ATTACK_DAMAGE, (\d+), (\d+)\)", src):
        dmg[int(m.group(1))] = int(m.group(2))
    return [dmg.get(i, 0) for i in range(max(dmg) + 1)]


def parse_enemy_damage():
    """dg_enemy_damage[#pc_lvl(0-8), atk_lvl(0-15)] (data_stat_damage.gml) ->
    enemy_damage[atk_lvl] = [9 pc-level values]. GM PC_take_damage:
    _DAMAGE = dg_enemy_damage[f.level_lif-1, INST.attack_level].

    Rows 0-8 are literal ints; rows 9-15 are written through a running local
    (`var _val = 112;` then `_val += 16;` between rows — data_stat_damage.gml:
    83-151, so atk 9..15 = 112/128/144/160/160/176/192, flat across pc levels;
    note rows 12 AND 13 share one _val). The old literal-only regex silently
    zeroed those rows (W5 Ganon fix: Ganon1 contact atk 9 needs 112)."""
    src = open(os.path.join(CODE, "gml_Script_data_stat_damage.gml"),
               encoding="utf-8-sig").read()
    tbl = [[0] * 9 for _ in range(16)]
    val = None  # the running `_val` local
    for line in src.splitlines():
        m = re.match(r"\s*var _val = (\d+);", line)
        if m:
            val = int(m.group(1))
            continue
        m = re.match(r"\s*_val \+= (\d+);", line)
        if m:
            val += int(m.group(1))
            continue
        m = re.match(r"\s*ds_grid_set\(dg_enemy_damage,\s*(\d+),\s*(\d+),\s*(\d+|_val)\);", line)
        if m:
            pc, atk = int(m.group(1)), int(m.group(2))
            v = val if m.group(3) == "_val" else int(m.group(3))
            if 0 <= atk < 16 and 0 <= pc < 9 and v is not None:
                tbl[atk][pc] = v
    assert tbl[1][0] == 16 and tbl[2][0] == 32, "enemy_damage misparsed"
    assert tbl[9][0] == 112 and tbl[10][0] == 128 and tbl[15][8] == 192, \
        "enemy_damage _val rows misparsed (data_stat_damage.gml:83-151)"
    return tbl


def main():
    combat = {
        "body_hb": parse_grid("gml_Script_init_body_hb_data.gml", "dg_BODY_HB", True),
        "shield_hb": parse_grid("gml_Script_init_shield_hb_data.gml", "dg_ShieldHB"),
        "cs_off": {str(k): v for k, v in parse_cs_rows().items()},
        "objects": parse_objects(),
        "attack_damage": parse_attack_damage(),
        "enemy_damage": parse_enemy_damage(),
        "consts": {
            "sword_w": 15, "sword_h": 4,          # 14+1, 3+1
            "sword2_w": 15, "sword2_h": 4, "sword2_yoff": -5,
            "vspd_bounce": 254,                    # -2 px (pogo up)
            "stun_pc": 32, "stun_enemy": 48,
            "pushback_dur": 24, "pushback_pc": 4, "pushback_go": 12,
        },
        "spell_bits": {"SHIELD": 1, "JUMP": 2, "LIFE": 4, "FAIRY": 8,
                       "FIRE": 16, "REFLECT": 32, "THUNDER": 128},
        "reflect_vuln": parse_reflect_vuln(),
    }
    # normalize grid keys to str for JSON
    combat["body_hb"] = {str(k): v for k, v in combat["body_hb"].items()}
    combat["shield_hb"] = {str(k): v for k, v in combat["shield_hb"].items()}
    json.dump(combat, open(OUT, "w"), indent=1)

    print(f"body_hb rows: {len(combat['body_hb'])}, shield rows: {len(combat['shield_hb'])}")
    print(f"objects with combat data: {len(combat['objects'])}")
    print(f"attack_damage: {combat['attack_damage']}")
    # spot-check a few known enemies
    for name in ["Bot_A", "GeruA", "Horsehead01", "IrKnA", "Octorok01"]:
        o = combat["objects"].get(name, {})
        v1 = o.get("01", o.get("1", {}))
        print(f"  {name}: body_hb={v1.get('body_hb')} hp_idx={v1.get('hp_idx')} "
              f"atk_lvl={v1.get('atk_lvl')} react_sw={v1.get('react_sword')} "
              f"xp_idx={v1.get('xp_idx')} drop={v1.get('drop')}")


if __name__ == "__main__":
    main()

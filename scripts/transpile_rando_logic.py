"""Transpile the randomizer's world-logic GML into godot/scripts/rando_qual.gd.

R3 of RANDOMIZER_PLAN.md (task #201). Inputs: Rando_is_qual_location.gml
(the 1,993-line qualification switch), Rando_is_qual_location_1a.gml, and
every Rando_can_*.gml predicate (~40 files). Output: ONE generated GDScript
file of `static func <name>(g, ...)` functions — `g` is the RandoGen
instance carrying placed-lists/settings/overlay state.

CLOSED GRAMMAR: the GML decompile is one-statement-per-line with braces on
their own lines; this translator handles exactly the constructs censused in
session 37b (switch/case, if/else, for, var/assign/+=/++/--, return, break,
the Rando_* call vocabulary, val()/ds_map_find_value on the four censused
maps, string helpers, && || !). ANY unrecognized line or call is a HARD
ERROR — no guessing (rule N2). Regenerable + diff-gated (the loop-unroller
culture, tasks #74-76).

Call/identifier mapping (RandoGen provides the right-hand sides):
  Rando_is_attainable(a, ...)        -> g.is_attainable([a, ...])
  Rando_are_attainable(a, ...)       -> g.are_attainable([a, ...])
  Rando_attainable_key_count(e)      -> g.attainable_key_count(e)
  Rando_is_qual_location(e[, i])     -> RandoQual.is_qual_location(g, e[, i])
  Rando_is_qual_location_1a()        -> RandoQual.is_qual_location_1a(g)
  Rando_can_X(args...)               -> RandoQual.can_X(g, args...)
  val(ds_map_find_value(dm_save_data, K)[, D])   -> g.sd(K[, D=0])
  val(ds_map_find_value(g.dm_dungeon, K)[, D])   -> g.dungeon_num(K[, D=0])
  ds_map_find_value(f.dm_quests, K)  -> g.quests(K)      (may return null)
  ds_map_find_value(g.dm_Spell, E)   -> g.spell_map(E)   (may return null)
  ds_map_find_value(dm_save_data, K) -> g.sd(K, 0)       (bare = val default)
  is_undefined(x)                    -> (x == null)
  string_pos(a, b)                   -> g.gml_string_pos(a, b)
  string_copy(s, a, b)               -> g.gml_string_copy(s, a, b)
  string_length(s)                   -> g.gml_string_length(s)
  QUEST_NUM                          -> g.quest_num
  required_spell                     -> g.required_spell
  ItemLocations_* / KeyLocations_* / SpellLocations_* / SkillLocations_*
                                     -> g.<same name lowercased>
  global.Rando_RauruPass_VER         -> g.rauru_pass_ver
"""
import io
import re
import sys
from glob import glob
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SRC_DIR = ROOT / "extracted" / "code"
OUT = ROOT / "godot" / "scripts" / "rando_qual.gd"

SETTINGS_VARS = {
    "ItemLocations_DARKROOM_DIFFICULTY": "g.darkroom_difficulty",
    "ItemLocations_LIMIT_OBSCURE": "g.limit_obscure",
    "ItemLocations_WILL_RANDOMIZE": "g.item_locations_on",
    "ItemLocations_INCLUDE_PBAG": "g.include_pbag",
    "KeyLocations_WILL_RANDOMIZE": "g.key_locations_on",
    "SpellLocations_WILL_RANDOMIZE": "g.spell_locations_on",
    "SkillLocations_WILL_RANDOMIZE": "g.skill_locations_on",
    "TownLocations_WILL_RANDOMIZE": "g.town_locations_on",
    "DungeonLocations_WILL_RANDOMIZE": "g.dungeon_locations_on",
    "DungeonBoss_WILL_RANDOMIZE": "g.dungeon_boss_on",
    "QUEST_NUM": "g.quest_num",
    "required_spell": "g.required_spell",
    "global.Rando_RauruPass_VER": "g.rauru_pass_ver",
}


def die(fname: str, ln: int, msg: str, line: str = "") -> None:
    raise SystemExit(f"{fname}:{ln}: {msg}\n  {line.strip()}")


# ---------------------------------------------------------------- expressions
def split_args(s: str) -> list[str]:
    out, cur, depth, instr = [], "", 0, False
    for ch in s:
        if instr:
            cur += ch
            if ch == '"':
                instr = False
            continue
        if ch == '"':
            instr = True
            cur += ch
        elif ch == "(":
            depth += 1
            cur += ch
        elif ch == ")":
            depth -= 1
            cur += ch
        elif ch == "," and depth == 0:
            out.append(cur.strip())
            cur = ""
        else:
            cur += ch
    if cur.strip():
        out.append(cur.strip())
    return out


def find_call(expr: str, name: str) -> tuple[int, int, str] | None:
    """Locate name(...) in expr -> (start, end_after_paren, argstr)."""
    i = 0
    while True:
        i = expr.find(name + "(", i)
        if i < 0:
            return None
        if i > 0 and (expr[i - 1].isalnum() or expr[i - 1] == "_"):
            i += 1
            continue
        depth, j, instr = 0, i + len(name), False
        while j < len(expr):
            ch = expr[j]
            if instr:
                if ch == '"':
                    instr = False
            elif ch == '"':
                instr = True
            elif ch == "(":
                depth += 1
            elif ch == ")":
                depth -= 1
                if depth == 0:
                    return (i, j + 1, expr[i + len(name) + 1:j])
            j += 1
        return None


def tx_expr(expr: str, fname: str, ln: int, locals_: set) -> str:
    expr = expr.strip()

    # innermost-first rewriting of the call vocabulary
    changed = True
    while changed:
        changed = False
        for name in ("val", "ds_map_find_value", "Rando_is_attainable",
                     "Rando_are_attainable", "Rando_attainable_key_count",
                     "Rando_is_qual_location_1a", "Rando_is_qual_location",
                     "is_undefined", "string_pos", "string_copy",
                     "string_length"):
            hit = find_call(expr, name)
            if hit is None:
                continue
            s, e, argstr = hit
            args = split_args(argstr)
            # only rewrite when the args contain no UNRESOLVED nested calls
            if any(find_call(a, n2) for a in args for n2 in
                   ("val", "ds_map_find_value", "Rando_is_attainable",
                    "Rando_are_attainable", "Rando_attainable_key_count",
                    "Rando_is_qual_location_1a", "Rando_is_qual_location",
                    "is_undefined", "string_pos", "string_copy",
                    "string_length")) or \
               any(re.search(r"Rando_can_\w+\(", a) for a in args):
                continue
            raw_args = list(args)
            if name == "ds_map_find_value":
                # the map TARGET is a raw GM identifier, never translated
                args = [raw_args[0].strip()] + \
                    [tx_atoms(a, fname, ln, locals_) for a in raw_args[1:]]
            else:
                args = [tx_atoms(a, fname, ln, locals_) for a in raw_args]
            if name == "val":
                if len(args) == 1:
                    rep = args[0] if args[0].startswith("g.sd(") \
                        or args[0].startswith("g.dungeon_num(") \
                        else f"g.gml_val({args[0]})"
                elif len(args) == 2:
                    inner = args[0]
                    for pfx in ("g.sd(", "g.dungeon_num("):
                        if inner.startswith(pfx) and inner.endswith(", 0)"):
                            rep = inner[:-4] + f", {args[1]})"
                            break
                    else:
                        rep = f"g.gml_val({args[0]}, {args[1]})"
                else:
                    die(fname, ln, f"val() arg count {len(args)}", expr)
            elif name == "ds_map_find_value":
                if len(args) != 2:
                    die(fname, ln, "ds_map_find_value arity", expr)
                target = args[0]
                if target == "dm_save_data":
                    rep = f"g.sd({args[1]}, 0)"
                elif target == "g.dm_dungeon":
                    rep = f"g.dungeon_num({args[1]}, 0)"
                elif target == "f.dm_quests":
                    rep = f"g.quests({args[1]})"
                elif target == "g.dm_Spell":
                    rep = f"g.spell_map({args[1]})"
                else:
                    die(fname, ln, f"unmapped map target {target!r}", expr)
            elif name == "Rando_is_attainable":
                rep = "g.is_attainable([%s])" % ", ".join(args)
            elif name == "Rando_are_attainable":
                rep = "g.are_attainable([%s])" % ", ".join(args)
            elif name == "Rando_attainable_key_count":
                rep = f"g.attainable_key_count({args[0]})"
            elif name == "Rando_is_qual_location_1a":
                rep = "RandoQual.is_qual_location_1a(g)"
            elif name == "Rando_is_qual_location":
                rep = "RandoQual.is_qual_location(g, %s)" % ", ".join(args)
            elif name == "is_undefined":
                rep = f"({args[0]} == null)"
            elif name == "string_pos":
                rep = f"g.gml_string_pos({args[0]}, {args[1]})"
            elif name == "string_copy":
                rep = f"g.gml_string_copy({args[0]}, {args[1]}, {args[2]})"
            elif name == "string_length":
                rep = f"g.gml_string_length({args[0]})"
            expr = expr[:s] + rep + expr[e:]
            changed = True
    # predicate calls
    while True:
        m = re.search(r"(?<![\w.])Rando_(can_\w+)\(", expr)
        if not m:
            break
        hit = find_call(expr, "Rando_" + m.group(1))
        s, e, argstr = hit
        args = [tx_expr(a, fname, ln, locals_) for a in split_args(argstr)]
        rep = "RandoQual.%s(g%s)" % (m.group(1),
                                     "".join(", " + a for a in args))
        expr = expr[:s] + rep + expr[e:]
    return tx_atoms(expr, fname, ln, locals_)


ATOM_OK = re.compile(r'"[^"]*"|\d+|&&|\|\||[!()<>=+\-*,]|>=|<=|==|!=|\bg\.\w+\(|\bRandoQual\.\w+\(')


def tx_atoms(expr: str, fname: str, ln: int, locals_: set) -> str:
    # operator + bare-identifier mapping; leave rewritten calls intact
    out, i = "", 0
    while i < len(expr):
        ch = expr[i]
        if ch == '"':
            j = expr.find('"', i + 1)
            out += expr[i:j + 1]
            i = j + 1
            continue
        m = re.match(r"[A-Za-z_][A-Za-z_0-9.]*", expr[i:])
        if m:
            word = m.group(0)
            nxt = expr[i + len(word):i + len(word) + 1]
            if word.startswith("g.") or word.startswith("RandoQual."):
                # already-translated field or call: copy through (with its
                # balanced arg list when a call follows)
                j = i + len(word)
                if nxt == "(":
                    depth = 0
                    while j < len(expr):
                        if expr[j] == "(":
                            depth += 1
                        elif expr[j] == ")":
                            depth -= 1
                            if depth == 0:
                                j += 1
                                break
                        j += 1
                out += expr[i:j]
                i = j
                continue
            if word in SETTINGS_VARS:
                out += SETTINGS_VARS[word]
            elif word in locals_:
                out += word
            elif word in ("null",):
                out += word
            else:
                die(fname, ln, f"unknown identifier {word!r}", expr)
            i += len(word)
            continue
        if expr.startswith("&&", i):
            out += " and "
            i += 2
        elif expr.startswith("||", i):
            out += " or "
            i += 2
        elif ch == "!" and expr[i:i + 2] != "!=":
            out += "not "
            i += 1
        else:
            out += ch
            i += 1
    return re.sub(r"\s+", " ", out).strip()


# ---------------------------------------------------------------- statements
def transpile_body(lines, fname, start, end, indent, locals_, out):
    """lines[start:end] -> GDScript appended to out. Returns nothing."""
    i = start
    emitted = False
    while i < end:
        raw = lines[i]
        line = raw.strip()
        ln = i + 1
        if line == "" or line == "{" or line == "}":
            i += 1
            continue
        if line.startswith("switch ("):
            subject = tx_expr(line[8:-1].rstrip(")"), fname, ln, locals_)
            # block extent
            bstart, bend = block_extent(lines, i, fname)
            out.append(indent + f"match {subject}:")
            j = bstart + 1
            have_default = False
            while j < bend:
                l2 = lines[j].strip()
                if l2.startswith("case "):
                    labels = [l2[5:-1].strip()]
                    j += 1
                    while lines[j].strip().startswith("case "):
                        labels.append(lines[j].strip()[5:-1].strip())
                        j += 1
                    cstart, cend = case_extent(lines, j, bend)
                    out.append(indent + "\t" + ", ".join(labels) + ":")
                    n0 = len(out)
                    transpile_body(lines, fname, cstart, cend, indent + "\t\t",
                                   set(locals_), out)
                    if len(out) == n0:
                        out.append(indent + "\t\tpass")
                    j = cend
                elif l2 == "default:":
                    have_default = True
                    j += 1
                    cstart, cend = case_extent(lines, j, bend)
                    out.append(indent + "\t_:")
                    n0 = len(out)
                    transpile_body(lines, fname, cstart, cend, indent + "\t\t",
                                   set(locals_), out)
                    if len(out) == n0:
                        out.append(indent + "\t\tpass")
                    j = cend
                elif l2 in ("{", "}", "", "break;"):
                    j += 1
                else:
                    die(fname, j + 1, "unexpected line in switch", lines[j])
            if not have_default:
                out.append(indent + "\t_:")
                out.append(indent + "\t\tpass")
            i = bend + 1
            emitted = True
            continue
        if line.startswith("if (") or line.startswith("else if ("):
            is_else = line.startswith("else")
            cond = line[line.find("(") + 1:line.rfind(")")]
            cond_t = tx_expr(cond, fname, ln, locals_)
            kw = "elif" if is_else else "if"
            out.append(indent + f"{kw} {cond_t}:")
            bstart, bend = block_extent(lines, i, fname)
            n0 = len(out)
            transpile_body(lines, fname, bstart + 1, bend, indent + "\t",
                           set(locals_), out)
            if len(out) == n0:
                out.append(indent + "\tpass")
            i = bend + 1
            emitted = True
            continue
        if line == "else":
            out.append(indent + "else:")
            bstart, bend = block_extent(lines, i, fname)
            n0 = len(out)
            transpile_body(lines, fname, bstart + 1, bend, indent + "\t",
                           set(locals_), out)
            if len(out) == n0:
                out.append(indent + "\tpass")
            i = bend + 1
            emitted = True
            continue
        m = re.match(r"for \(var (\w+) = 0; \1 < (\w+); \1\+\+\)$", line)
        if m:
            var, bound = m.group(1), m.group(2)
            if bound not in locals_:
                die(fname, ln, f"for bound {bound!r} not a local", line)
            locals_.add(var)
            out.append(indent + f"for {var} in {bound}:")
            bstart, bend = block_extent(lines, i, fname)
            n0 = len(out)
            transpile_body(lines, fname, bstart + 1, bend, indent + "\t",
                           set(locals_), out)
            if len(out) == n0:
                out.append(indent + "\tpass")
            i = bend + 1
            emitted = True
            continue
        m = re.match(r"var (\w+) = (.*);$", line)
        if m:
            locals_.add(m.group(1))
            out.append(indent + "var %s = %s" %
                       (m.group(1), tx_expr(m.group(2), fname, ln, locals_)))
            i += 1
            emitted = True
            continue
        m = re.match(r"(\w+) (\+=|-=|=) (.*);$", line)
        if m and (m.group(1) in locals_ or m.group(1) in SETTINGS_VARS):
            tgt = SETTINGS_VARS.get(m.group(1), m.group(1))
            rhs = tx_expr(m.group(3), fname, ln, locals_)
            # GM adds booleans as ints
            if m.group(2) in ("+=", "-=") and re.search(r" and | or ", rhs):
                rhs = f"int({rhs})"
            out.append(indent + f"{tgt} {m.group(2)} {rhs}")
            i += 1
            emitted = True
            continue
        m = re.match(r"(\w+)(\+\+|--);$", line)
        if m and m.group(1) in locals_:
            out.append(indent + "%s %s= 1" %
                       (m.group(1), "+" if m.group(2) == "++" else "-"))
            i += 1
            emitted = True
            continue
        if line.startswith("return "):
            out.append(indent + "return " +
                       ("int(%s)" % tx_expr(line[7:-1], fname, ln, locals_)
                        if re.search(r"[<>]=?|==", line) else
                        tx_expr(line[7:-1], fname, ln, locals_)))
            i += 1
            emitted = True
            continue
        if line == "break;":
            out.append(indent + "break")
            i += 1
            emitted = True
            continue
        if line == "exit;":
            out.append(indent + "return 0")
            i += 1
            emitted = True
            continue
        die(fname, ln, "unrecognized statement", line)
    return emitted


def block_extent(lines, header_i, fname):
    """Given the line index of a header (if/else/for/switch), return the
    (index_of_open_brace, index_of_close_brace)."""
    j = header_i + 1
    if lines[j].strip() != "{":
        die(fname, j + 1, "expected '{' after header", lines[j])
    depth = 0
    k = j
    while k < len(lines):
        s = lines[k].strip()
        if s == "{":
            depth += 1
        elif s == "}":
            depth -= 1
            if depth == 0:
                return (j, k)
        k += 1
    die(fname, j + 1, "unclosed block", "")


def case_extent(lines, start, bend):
    """A case body runs to its `break;`/`return`-then-`break;` or the next
    case/default at depth 0. Returns (start, end_exclusive)."""
    depth = 0
    k = start
    while k < bend:
        s = lines[k].strip()
        if s == "{":
            depth += 1
        elif s == "}":
            depth -= 1
        elif depth == 0:
            if s == "break;":
                return (start, k)   # break consumed by caller loop (skipped)
            if s.startswith("case ") or s == "default:":
                return (start, k)
        k += 1
    return (start, bend)


def transpile_file(path: Path, fn_name: str, params: str, out: list,
                   head_locals: set, skip_head: int) -> None:
    lines = io.open(path, encoding="utf-8").read().splitlines()
    out.append("")
    out.append("")
    out.append(f"## GENERATED from {path.name}")
    out.append(f"static func {fn_name}({params}) -> int:")
    n0 = len(out)
    transpile_body(lines, path.name, skip_head, len(lines), "\t",
                   set(head_locals), out)
    if len(out) == n0:
        out.append("\tpass")
    # GML scripts fall off the end returning 0
    if not out[-1].strip().startswith("return"):
        out.append("\treturn 0")


def main() -> None:
    out = [
        "class_name RandoQual",
        "## GENERATED FILE — do not hand-edit. Regenerate with:",
        "##   python scripts/transpile_rando_logic.py",
        "## Source: Rando_is_qual_location(.gml/_1a) + every Rando_can_*.gml",
        "## (the randomizer world graph), transpiled with a CLOSED grammar —",
        "## see the script header for the exact call/identifier mapping.",
        "## `g` is the RandoGen instance (state + helpers).",
    ]

    # 1. the big qualification switch: head is
    #    var _LOCATION_ID = argument[0]; var _ITEM_ID = ...(argument[1]);
    #    var _RM_NAME = string_copy(...); required_spell = 0;
    big = SRC_DIR / "gml_Script_Rando_is_qual_location.gml"
    lines = io.open(big, encoding="utf-8").read().splitlines()
    assert lines[0].startswith("var _LOCATION_ID = argument[0];"), lines[0]
    assert lines[6].startswith("var _RM_NAME = string_copy"), lines[6]
    assert lines[7] == "required_spell = 0;", lines[7]
    out.append("")
    out.append("")
    out.append("## GENERATED from gml_Script_Rando_is_qual_location.gml")
    out.append("static func is_qual_location(g, _LOCATION_ID: String, "
               "_ITEM_ID: String = \"undefined\") -> int:")
    out.append("\tvar _RM_NAME = g.gml_string_copy(_LOCATION_ID, 1, "
               "\"_WestA_\".length() + 2)")
    out.append("\tg.required_spell = 0")
    transpile_body(lines, big.name, 8, len(lines),
                   "\t", {"_LOCATION_ID", "_ITEM_ID", "_RM_NAME"}, out)
    if not out[-1].strip().startswith("return"):
        out.append("\treturn 0")

    # 2. the Great-Palace requirement counter (_1a): no arguments
    transpile_file(SRC_DIR / "gml_Script_Rando_is_qual_location_1a.gml",
                   "is_qual_location_1a", "g", out, set(), 0)

    # 3. every predicate. can_reach_CrystalHolder takes a dungeon-name arg
    #    (var _DUNGEON_NAME = argument0), the rest are zero-arg.
    preds = sorted(SRC_DIR.glob("gml_Script_Rando_can_*.gml"))
    assert len(preds) >= 30, len(preds)
    for p in preds:
        name = p.stem.replace("gml_Script_Rando_", "")
        first = io.open(p, encoding="utf-8").readline().strip()
        if first.startswith("var _DUNGEON_NAME = argument0;"):
            transpile_file(p, name, "g, _DUNGEON_NAME: String", out,
                           {"_DUNGEON_NAME"}, 1)
        else:
            transpile_file(p, name, "g", out, set(), 0)

    OUT.write_text("\n".join(out) + "\n", encoding="utf-8", newline="\n")
    n_funcs = sum(1 for l in out if l.startswith("static func"))
    print(f"OK {OUT.name}: {n_funcs} functions, {len(out)} lines "
          f"({len(preds)} predicates + is_qual_location + _1a)")


if __name__ == "__main__":
    sys.exit(main())

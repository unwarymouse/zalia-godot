"""The branches the rm_data_init scripts take on fixed settings (`switch (global.Rando_RauruPass_VER)`,
`if (g.mod_P5HorseHead)` ...): each setting's last assignment in its create script decides."""
import os
import re

_WHERE = {
    "global.Rando_RauruPass_VER": "gml_Script_g_Create.gml",
    "g.FileCleaning01_STATE": "gml_Script_g_Create.gml",
    "g.mod_OldKasutoFire": "gml_Script_init_mod_control_props.gml",
    "g.mod_P5HorseHead": "gml_Script_init_mod_control_props.gml",
}


def settings(code_dir):
    out = {}
    for name, fname in _WHERE.items():
        bare = name.split(".", 1)[1]
        src = open(os.path.join(code_dir, fname), encoding="utf-8").read()
        out[name] = int(re.findall(r"^\s*(?:global\.)?%s = (-?\d+);" % re.escape(bare), src, re.M)[-1])
    return out


def _block(lines, i):
    """lines[i] is `{`: the index of its `}`."""
    d = 0
    for k in range(i, len(lines)):
        s = lines[k].strip()
        d += (s == "{") - (s == "}")
        if d == 0:
            return k
    raise ValueError("unbalanced block at line %d" % (i + 1))


def resolve(lines, consts):
    """`lines` with every branch not taken, and the switch / if / else frames, blanked out."""
    out = list(lines)
    i = 0
    while i < len(out):
        s = out[i].strip()
        m = re.match(r"^(switch|if) \(([\w.]+)\)$", s)
        if not m:
            i += 1
            continue
        if m.group(2) not in consts:
            raise ValueError("no value known for `%s`" % s)
        value = consts[m.group(2)]
        end = _block(out, i + 1)
        keep = set()
        if m.group(1) == "if":
            if value > 0.5:
                keep = set(range(i + 2, end))
            if end + 1 < len(out) and out[end + 1].strip() == "else":
                last = _block(out, end + 2)
                if value <= 0.5:
                    keep = set(range(end + 3, last))
                end = last
        else:
            on = False
            depth = 0
            for k in range(i + 2, end):
                t = out[k].strip()
                depth += (t == "{") - (t == "}")
                c = re.match(r"^case (-?\d+):$", t)
                if c and depth == 0:
                    on = on or int(c.group(1)) == value
                elif t == "break;" and depth == 0:
                    if on:
                        break
                elif on:
                    keep.add(k)
        for k in range(i, end + 1):
            if k not in keep:
                out[k] = ""
        i += 1
    return out

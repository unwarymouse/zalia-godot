"""Extract dialogue registry (init_data_dialogue.gml) -> godot/data/dialogue.json.

Entries: `_dk = _DKxxxx;` selects a datakey ("TT_NN_" — TT = town/group hex);
`ds_map_set(_dm, _dk + "A", "TEXT");` adds page A/B/C... Text uses `<` control
codes for line/pause formatting.
"""
import json
import os
import re

BASE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = os.path.join(BASE, "extracted", "code", "gml_Script_init_data_dialogue.gml")
OUT = os.path.join(BASE, "godot", "data", "dialogue.json")

src = open(SRC, encoding="utf-8").read()


def joined(m):
    """string_upper("_Rauru") -> "_RAURU"; string_letters() keeps the letters only."""
    word = m.group(2)
    if "string_letters" in m.group(1):
        word = re.sub("[^A-Za-z]", "", word)
    return '"' + word.upper() + '"'


# Town names are joined to the text: "___ TO<_ " + string_upper("_Rauru") (:615-624, :1184).
src = re.sub(r'(string_upper\((?:string_letters\()?)"(\w+)"\)+(?=\)| \+)', joined, src)
src = re.sub(r'(?<=[^\w]) "([^"\n]*)" \+ "([^"\n]*)"(?: \+ "([^"\n]*)")?\);',
             lambda m: ' "%s%s%s");' % (m.group(1), m.group(2), m.group(3) or ""), src)
dks = dict(re.findall(r'var (_DK\w+) = "([^"]+)";', src))

# One wording out of several: `switch (1)`, `switch (g.mod_QUEST_MIRROR)`. Only the case that
# runs may write; a setting has the value init_mod_control_props.gml leaves it with.
mods = {}
with open(os.path.join(BASE, "extracted", "code", "gml_Script_init_mod_control_props.gml"),
          encoding="utf-8") as f:
    for name, val in re.findall(r"^(mod_\w+) = (\d+);", f.read(), re.M):
        mods[name] = int(val)


def chosen(text):
    out = []
    want = None      # the case the open switch runs; None = no switch, or one not known here
    here = None
    for ln in text.splitlines():
        m = re.match(r"switch \((?:g\.)?(\w+)\)$", ln)
        if m:
            want = int(m.group(1)) if m.group(1).isdigit() else mods[m.group(1)]
            here = None
            continue
        if want is not None:
            m = re.match(r"    case (\d+):$", ln)
            if m:
                here = int(m.group(1))
                continue
            if ln == "}":
                want = None
                continue
            if here != want:
                continue
        out.append(ln)
    return "\n".join(out)


src = chosen(src)

texts = {}
cur = None
dlg_vars = {}   # _dlg1 = "..." helper vars (the wise-man B/C/D pages use them)
# The spell-sequence tablets (0C_00_/0C_01_/0C_02_, init_data_dialogue:1237-1259)
# use a COMPUTED datakey `_dk = _dk1 + hex_str(_a++) + "_";` (_dk1="0C_") and a
# `_str` body built via `+=`, so the literal-only regexes below miss them. Track
# _dk1/_a and the _str accumulator so `_dk = _dk1 + hex_str(_a++) + "_"` resolves
# to the real key and `ds_map_set(_dm, _dk + "A", _str)` picks up the text.
dk1_val = ""
a_counter = 0
set_re = re.compile(r'ds_map_set\(_dm, _dk \+ "(\w)", "(.*)"\);$')
# page set via a tracked VARIABLE: ds_map_set(_dm, _dk + "D", _dlg4); — the
# wizard already-taught/come-back pages were silently dropped (literal-only
# regex), which is why NPC_7 re-talks showed the learn page (t8-8).
setvar_re = re.compile(r'ds_map_set\(_dm, _dk \+ "(\w)", (\w+)\);$')
# page copied from an earlier page of the same entry:
# ds_map_set(_dm, _dk + "D", ds_map_find_value(_dm, _dk + "B"));
setcopy_re = re.compile(
    r'ds_map_set\(_dm, _dk \+ "(\w)", ds_map_find_value\(_dm, _dk \+ "(\w)"\)\);$')
# per-page SKIP TYPE: ds_map_set(_dm, _dk + "A" + _DK_SKIP, SkipType_TOEND);
# CLOSE (default) = attack mid-type dismisses; TOEND = attack reveals the rest;
# NONE = attack ignored while typing (update_Dialogue:344-365). Stored as
# "<page>_skip" beside the page text (consumers filter on 1-char page keys).
skip_re = re.compile(r'ds_map_set\(_dm, _dk \+ "(\w)" \+ _DK_SKIP, (SkipType_\w+)\);$')
# NUMERIC-page rows (the quest-2 Zelda 0Z_01_ greet, init_data_dialogue:1305-
# 1316): pages keyed `_dk + hex_str(_a)` ("01"/"02") instead of a letter, with
# the same _DK_SKIP sibling. The SWAP_LINK_NAME if-arm concatenates a var (not
# a pure literal) so only the else-arm literal lands — same page, one bump.
# Stored as 2-hex page keys ("01") — no collision with the 1-char letter pages.
skipnum_re = re.compile(r'ds_map_set\(_dm, _dk \+ hex_str\(_a\) \+ _DK_SKIP, (SkipType_\w+)\);$')
setnum_re = re.compile(r'ds_map_set\(_dm, _dk \+ hex_str\(_a\+\+\), "(.*)"\);$')
# direct-datakey set-form: ds_map_set(_dm, _DK0200 + "A", "...") — used for the
# townsfolk gossip (02_00_-02_07_, 02_40_-02_43_) and other lines that don't go
# through the _dk cursor. extract_dialogue previously matched only the _dk form,
# so these were silently dropped and the port had to hardcode Halloween gossip.
setdk_re = re.compile(r'ds_map_set\(_dm, (_DK\w+) \+ "(\w)", "(.*)"\);$')
# the Halloween indirection map (init_data_dialogue.gml:1319-1486):
# ds_map_set(_dm, "_Halloween" + _DK0000, _dk); -> normalKey => the current
# _dk cursor (the spooky replacement block). Emitted to
# godot/data/halloween_dialogue_remap.json (its own file so npc.gd's
# hash-fallback over dialogue.json keys never sees a non-page entry).
remap_re = re.compile(r'ds_map_set\(_dm, "_Halloween" \+ (_DK\w+), (\w+)\);$')
halloween_remap = {}
for line in src.splitlines():
    line = line.strip()
    m = re.match(r"(?:var )?_dk = (_DK\w+);", line)
    if m:
        cur = dks.get(m.group(1))
        continue
    m = remap_re.match(line)
    if m:
        src_key = dks.get(m.group(1))
        dst_key = cur if m.group(2) == "_dk" else dks.get(m.group(2))
        if src_key and dst_key:
            halloween_remap[src_key] = dst_key
        continue
    m = re.match(r'_dk = "([^"]+)";', line)
    if m:
        cur = m.group(1)
        continue
    # spell-sequence tablets: track the prefix, the counter, the computed datakey,
    # and the `_str` body (built with +=). hex_str(_a) is 2-digit zero-padded.
    m = re.match(r'(?:var )?_dk1 = "([^"]+)";$', line)
    if m:
        dk1_val = m.group(1)
        continue
    m = re.match(r'(?:var )?_a = (\d+);$', line)
    if m:
        a_counter = int(m.group(1))
        continue
    if line == '_dk = _dk1 + hex_str(_a++) + "_";':
        cur = "%s%02X_" % (dk1_val, a_counter)
        a_counter += 1
        continue
    m = re.match(r'_str = "(.*)";$', line)
    if m:
        dlg_vars["_str"] = m.group(1)
        continue
    m = re.match(r'_str \+= "(.*)";$', line)
    if m:
        dlg_vars["_str"] = dlg_vars.get("_str", "") + m.group(1)
        continue
    m = re.match(r'(?:var )?(_dlg\w*) = "(.*)";$', line)
    if m:
        dlg_vars[m.group(1)] = m.group(2)
        continue
    m = skip_re.match(line)
    if m and cur:
        texts.setdefault(cur, {})[m.group(1) + "_skip"] = m.group(2).replace("SkipType_", "")
        continue
    m = skipnum_re.match(line)
    if m and cur:
        texts.setdefault(cur, {})["%02X_skip" % a_counter] = m.group(1).replace("SkipType_", "")
        continue
    m = setnum_re.match(line)
    if m and cur:
        texts.setdefault(cur, {})["%02X" % a_counter] = m.group(1)
        a_counter += 1
        continue
    m = setdk_re.match(line)
    if m:
        dk = dks.get(m.group(1))
        if dk:
            texts.setdefault(dk, {})[m.group(2)] = m.group(3)
        continue
    m = set_re.match(line)
    if m and cur:
        texts.setdefault(cur, {})[m.group(1)] = m.group(2)
        continue
    m = setvar_re.match(line)
    if m and cur and m.group(2) in dlg_vars:
        texts.setdefault(cur, {})[m.group(1)] = dlg_vars[m.group(2)]
        continue
    m = setcopy_re.match(line)
    if m and cur and m.group(2) in texts.get(cur, {}):
        texts[cur][m.group(1)] = texts[cur][m.group(2)]

json.dump(texts, open(OUT, "w"), indent=1)
json.dump(halloween_remap, open(OUT.replace("dialogue.json", "halloween_dialogue_remap.json"), "w"), indent=1)
print("halloween remap entries:", len(halloween_remap))
print(len(texts), "dialogue entries ->", OUT)
for k in list(texts)[:3]:
    print(k, texts[k])

"""Extract the GM audio THEME registry -> godot/data/audio_themes.json + ship
the sound files the _Default set references (RESEARCH_AUDIO.md SS6).

Sources:
  extracted/meta/sounds.json          the sound-id space (ARRAY POS = id; the
                                      4th id space -- never resolve by name sort)
  gml_Script_Audio_Create.gml         theme registry: add_sound_data(<id>, <vol>,
                                      _theme, "_Default"[, <intro-id>]) rows.
                                      First write per theme wins
                                      (add_sound_data.gml:49-52).

Parse idioms handled (RESEARCH_AUDIO.md SS1.2 / SS6.1):
  (var )_theme = "...";               NOTE the var prefix -- the FIRST theme is
                                      `var _theme = "_GannonLaugh";`
                                      (Audio_Create.gml:139). extract_music.py:42
                                      lacked `(?:var )?` and silently dropped it.
  _theme = _town_name;                town themes (9 towns)
  _theme = "_Dungeon" + hex_str(++_a) with `_a = 0;` resets (dungeons 1-8)
  for(...)_theme = "_Battle"+hex_str(_i)  the 2-case battle switch: each Default
                                      row inside the loop is the NEXT battle
                                      (case 1 -> _Battle1 id 22, case 2 ->
                                      _Battle2 id 23, Audio_Create.gml:2248-...)
  _val = asset_get_index("name");     guarded rows -- `_FileSelect`'s Default row
                                      is add_sound_data(_val, 1, ...) behind
                                      asset_get_index("mus_Broomietunes_
                                      FileSelect01") (Audio_Create.gml:2033-2039);
                                      resolved via sounds.json (id 200).

Outputs:
  godot/data/audio_themes.json        ALL Default rows {theme: {file, vol}}
                                      (script-owned now; was hand-maintained)
  copy-if-absent sound files          snd_* (GroupID 2) -> godot/assets/sounds/
                                      mus_* (GroupID 1) -> godot/assets/music/
                                      "absent" = missing from BOTH dirs, so the
                                      jingles already in assets/sounds and the
                                      music already in assets/music never dup.
  notes/SOUND_GAP_REPORT.md           gap census (mirror of SPRITE_GAP_REPORT)

Run `Q:/godot_v4.7/Godot_v4.7-stable_win64_console.exe --headless --path godot
--import` afterwards so new wav/ogg get .import files.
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

# Raw-id plays outside the theme registry (cited literals, RESEARCH_AUDIO SS1.6-1.8).
# id -> why the file must ship.
EXTRAS = {
    # fire crackle pool: SND_FIRE_VER=1, vol 0.8, dl_snd_fire refractory slot = 7
    # (Audio_Create.gml:497-515); serviced by Audio_update_1:9-33
    46: "fire keepalive pool SND_FIRE_1A (Audio_Create.gml:502)",
    47: "fire keepalive pool SND_FIRE_1B (Audio_Create.gml:503)",
    48: "fire keepalive pool SND_FIRE_1C (Audio_Create.gml:504)",
    49: "fire keepalive pool SND_FIRE_1D (Audio_Create.gml:505)",
    # Audio-object raw-id members (Audio_Create.gml:491-495)
    145: "Audio.SND_BOSS_ROAR (Boss_Roar_update.gml:11, Ganon3_update.gml:22)",
    163: "Audio.SND_STEP_1A (Blooby_update.gml:104, NPC_B_update.gml:179, combo 15)",
    167: "Audio.SND_TYPE_CHR2 (rando FileSelect; trivial, ship anyway)",
    # title timing clock -- silent vol-0 tracks (Audio_Create.gml:2905-2906,
    # played Audio_update.gml:9,13; UI Phase I)
    3: "title timing clock intro (add_sound_data(3, 0), Audio_Create.gml:2905)",
    4: "title timing clock body (add_sound_data(4, 0), Audio_Create.gml:2906)",
    # aud_play_combo1 raw ids (RESEARCH_AUDIO SS1.7 -- called cases only)
    42: "combo 16 spell-cast chord layer (cast_spell.gml:73)",
    45: "combo 16 spell-cast chord layer (cast_spell.gml:73)",
    55: "combo raw id (aud_play_combo1) -- also the _Cast_Spell theme file",
    75: "combo 18 flute layer (d_l0__oo__0l_b.gml:23,51)",
    76: "combo 15 Ganon1-stomp bass note (Ganon1_update_battle.gml:111,196)",
    159: "combo 17 secret layer -- also the _Secret theme file",
    188: "combo 15 Ganon1-stomp cannon layer (Ganon1_update_battle.gml:111,196)",
}
# NOT copied: the two FDS asset_get_index layers of combos 17/18
# (snd_ZeldaII_FDS_EncounterEnter / snd_ZeldaII_FDS_Flute) -- alt-set assets for
# a cosmetic easter egg; out of scope with the other alt sets.

# Theme rows parsed into the registry but whose FILE is deliberately NOT shipped
# yet: FileSelect UI is unbuilt (UI Phase H/I). The row is harmless (play() is a
# lookup); the file ships with the Title/FileSelect wave.
DEFER_COPY = {"_FileSelect"}

# Bucketing for UNREFERENCED files only — referenced files never hit these
# (e.g. snd_Z1_Secret/mus_Z1_GameOver_1a are Default rows and stay in scope;
# any unreferenced snd_Z1_*/Castlevania2 asset is alt-set material).
ALT_SET_PREFIXES = (
    "mus_Wyng", "mus_SteelCrescent", "mus_NikoTengoku", "mus_IsabelleChiming",
    "mus_Castlevania2", "mus_ZeldaII_FDS", "mus_Zelda1", "mus_Z1_",
    "snd_Niko", "snd_Wyng", "snd_ZeldaII_FDS", "snd_Zelda1", "snd_Z1_",
    "snd_Castlevania2",
)


def parse_registry(sounds):
    """Audio_Create Default rows -> ordered {theme: {id, vol, intro}}."""
    names = {e["Name"]: i for i, e in enumerate(sounds)}
    src = open(os.path.join(CODE, "gml_Script_Audio_Create.gml"),
               encoding="utf-8").read()
    themes = {}
    cur = None
    a_counter = 0
    battle_mode = False
    battle_i = 0
    town = None
    pending_val = None          # last `_val = asset_get_index("...")` id (or -1)
    for line in src.splitlines():
        line = line.strip()
        m = re.match(r'(?:var )?_town_name = "([^"]+)";', line)
        if m:
            town = m.group(1)
            continue
        if line == "_theme = _town_name;" and town:
            cur = town
            battle_mode = False
            continue
        m = re.match(r'(?:var )?_theme = "([^"]+)";', line)   # the _GannonLaugh trap
        if m:
            cur = m.group(1)
            battle_mode = False
            continue
        m = re.match(r'_theme = "([A-Za-z_]+)" \+ hex_str\(\+\+_a\);', line)
        if m:
            a_counter += 1
            cur = "%s%X" % (m.group(1), a_counter)
            battle_mode = False
            continue
        if re.match(r'_a = 0;', line):
            a_counter = 0
            continue
        if re.match(r'_theme = "_Battle" \+ hex_str\(_i\);', line):
            # the 2-case battle switch: each Default row = the next battle
            battle_mode = True
            battle_i = 0
            cur = None
            continue
        if re.match(r'_theme = ds_map_find_value', line):
            cur = None          # re-registration loop over existing themes
            battle_mode = False
            continue
        m = re.match(r'(?:var )?_val = asset_get_index\("([^"]+)"\);', line)
        if m:
            pending_val = names.get(m.group(1), -1)
            continue
        m = re.match(
            r'add_sound_data\((\d+|_val), ([0-9.]+), _theme, "_Default"(?:, (\d+))?\)',
            line)
        if not m:
            continue
        if battle_mode:
            battle_i += 1
            cur = "_Battle%X" % battle_i
        if cur is None:
            continue
        body = pending_val if m.group(1) == "_val" else int(m.group(1))
        if body is None or body < 0:
            continue
        if cur not in themes:   # first write wins (add_sound_data.gml:49-52)
            themes[cur] = {
                "id": body,
                "vol": float(m.group(2)),
                "intro": int(m.group(3)) if m.group(3) else None,
            }
    return themes


def present(fname):
    return (os.path.exists(os.path.join(DST_SND, fname))
            or os.path.exists(os.path.join(DST_MUS, fname)))


def copy_file(sounds, sid, copied, missing_src):
    e = sounds[sid]
    fname = e["File"]
    if present(fname):
        return
    src = os.path.join(SRC, fname)
    if not os.path.exists(src):
        missing_src.append(fname)
        return
    dst_dir = DST_MUS if e["GroupID"] == 1 else DST_SND
    shutil.copy(src, os.path.join(dst_dir, fname))
    copied.append((fname, "music" if e["GroupID"] == 1 else "sounds"))


def main():
    sounds = json.load(open(os.path.join(BASE, "extracted", "meta", "sounds.json")))
    reg = parse_registry(sounds)
    print(f"parsed {len(reg)} Default theme rows")

    # census cross-check: every get_audio_theme_track("...") literal in the corpus
    # must resolve (catches re-extraction drift; RESEARCH_AUDIO SS6.1.4).
    # GM-dead exception: _ThunderBird has alt-set rows only -- the boss ladder
    # falls back to _Boss01 on the Default set (Audio_update_2.gml:19-29).
    used = set()
    pat = re.compile(r'get_audio_theme_track\("([^"]+)"\)')
    for fname in os.listdir(CODE):
        if fname.endswith(".gml"):
            for mm in pat.finditer(open(os.path.join(CODE, fname),
                                        encoding="utf-8", errors="replace").read()):
                used.add(mm.group(1))
    unresolved = sorted(t for t in used if t not in reg and t != "_ThunderBird")
    if unresolved:
        print("WARNING: literal themes with no Default row:", unresolved)

    os.makedirs(DST_SND, exist_ok=True)
    os.makedirs(DST_MUS, exist_ok=True)
    copied = []
    missing_src = []
    for theme, row in reg.items():
        if theme in DEFER_COPY:
            continue
        copy_file(sounds, row["id"], copied, missing_src)
        if row["intro"] is not None:
            copy_file(sounds, row["intro"], copied, missing_src)
    for sid in EXTRAS:
        copy_file(sounds, sid, copied, missing_src)

    out = {t: {"file": sounds[r["id"]]["File"], "vol": r["vol"]}
           for t, r in reg.items()}
    json.dump(out, open(os.path.join(BASE, "godot", "data", "audio_themes.json"),
                        "w"), indent=1, sort_keys=True)
    print(f"wrote godot/data/audio_themes.json ({len(out)} themes)")
    print(f"copied {len(copied)} files:")
    for f, d in sorted(copied):
        print(f"  {f} -> assets/{d}")
    if missing_src:
        print("MISSING FROM extracted/sounds:", missing_src)

    # ---- gap report ----------------------------------------------------------
    shipped = set(os.listdir(DST_SND)) | set(os.listdir(DST_MUS))
    shipped = {f for f in shipped if not f.endswith(".import")}
    referenced = set()
    for t, r in reg.items():
        referenced.add(sounds[r["id"]]["File"])
        if r["intro"] is not None:
            referenced.add(sounds[r["intro"]]["File"])
    referenced |= {sounds[i]["File"] for i in EXTRAS}
    unshipped_ref = sorted(referenced - shipped)
    unref = [e for e in sounds if e["File"] not in referenced and e["Name"] != "snd_0"]
    out_of_scope = [e["File"] for e in unref if e["Name"].startswith(ALT_SET_PREFIXES)]
    candidates = [e["File"] for e in unref if not e["Name"].startswith(ALT_SET_PREFIXES)]
    rep = os.path.join(BASE, "notes", "SOUND_GAP_REPORT.md")
    with open(rep, "w", encoding="utf-8") as f:
        f.write("# SOUND GAP REPORT (generated by scripts/extract_sounds.py)\n\n")
        f.write("Registry: %d Default theme rows (Audio_Create parse; first-write-"
                "wins per add_sound_data.gml:49-52) + %d cited raw-id extras.\n\n"
                % (len(reg), len(EXTRAS)))
        f.write("## Referenced but missing from extracted/sounds (bug class)\n\n")
        f.write("none\n\n" if not missing_src
                else "".join("- %s\n" % x for x in missing_src) + "\n")
        f.write("## Referenced but not shipped (deferred copies)\n\n")
        for x in unshipped_ref:
            why = "; ".join(t for t in DEFER_COPY
                            if sounds[reg[t]["id"]]["File"] == x) or "?"
            f.write("- %s (theme %s -- UI Phase H/I, row kept, file deferred)\n"
                    % (x, why))
        if not unshipped_ref:
            f.write("none\n")
        f.write("\n## Copied this run\n\n")
        f.write("".join("- %s -> assets/%s\n" % (a, b) for a, b in sorted(copied))
                or "none (converged)\n")
        f.write("\n## Extracted sounds the port does not reference\n\n")
        f.write("OUT-OF-SCOPE (alt audio sets / rando / seasonal): %d files "
                "(prefixes %s)\n\n" % (len(out_of_scope),
                                       ", ".join(ALT_SET_PREFIXES)))
        f.write("CANDIDATE (default-set adjacent, unreferenced by the parsed "
                "registry + extras):\n\n")
        f.write("".join("- %s\n" % x for x in sorted(candidates)) or "none\n")
    print(f"wrote {rep}")
    print("REMINDER: run Q:/godot_v4.7/Godot_v4.7-stable_win64_console.exe "
          "--headless --path godot --import for the new wav/ogg")


if __name__ == "__main__":
    main()

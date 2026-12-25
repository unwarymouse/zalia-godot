"""Asset-pipeline completeness pass (SMALLS_R6_PLAN P7).

The port ships only the assets its code references; everything else from the
verified-faithful extraction sits in extracted/ only. This copies every
extracted sprite PNG / sound file whose BASENAME is not already shipped
anywhere under godot/assets into:

  godot/assets/sprites_all/<sprite_name>/<frame>.png
  godot/assets/sounds_all/<file>

Pure hygiene: nothing references these at runtime; they ride the PCK so
future work never blocks on a missing asset. Rerunnable (skips existing).
Tilesets are deliberately excluded: TileDB loads from tilesets_manifest.json,
and unmanifested files would be dead weight with a confusing home.
"""
import os
import shutil

BASE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ASSETS = os.path.join(BASE, "godot", "assets")
X_SPRITES = os.path.join(BASE, "extracted", "sprites")
X_SOUNDS = os.path.join(BASE, "extracted", "sounds")
OUT_SPR = os.path.join(ASSETS, "sprites_all")
OUT_SND = os.path.join(ASSETS, "sounds_all")


def shipped_basenames(exts):
    names = set()
    for root, dirs, files in os.walk(ASSETS):
        # don't count our own output dirs as "shipped elsewhere"
        dirs[:] = [d for d in dirs if d not in ("sprites_all", "sounds_all")]
        for f in files:
            if os.path.splitext(f)[1].lower() in exts:
                names.add(f.lower())
    return names


def main():
    have_png = shipped_basenames({".png"})
    have_snd = shipped_basenames({".ogg", ".wav", ".mp3"})

    spr_copied = spr_dirs = 0
    for spr in sorted(os.listdir(X_SPRITES)):
        src_dir = os.path.join(X_SPRITES, spr)
        if not os.path.isdir(src_dir):
            continue
        did = False
        for f in sorted(os.listdir(src_dir)):
            if not f.lower().endswith(".png") or f.lower() in have_png:
                continue
            dst_dir = os.path.join(OUT_SPR, spr)
            os.makedirs(dst_dir, exist_ok=True)
            dst = os.path.join(dst_dir, f)
            if not os.path.exists(dst):
                shutil.copy2(os.path.join(src_dir, f), dst)
                spr_copied += 1
                did = True
        if did:
            spr_dirs += 1

    snd_copied = 0
    os.makedirs(OUT_SND, exist_ok=True)
    for f in sorted(os.listdir(X_SOUNDS)):
        if os.path.splitext(f)[1].lower() not in (".ogg", ".wav", ".mp3"):
            continue
        if f.lower() in have_snd:
            continue
        dst = os.path.join(OUT_SND, f)
        if not os.path.exists(dst):
            shutil.copy2(os.path.join(X_SOUNDS, f), dst)
            snd_copied += 1

    print(f"sprites: copied {spr_copied} PNGs across {spr_dirs} sprite dirs -> {OUT_SPR}")
    print(f"sounds:  copied {snd_copied} files -> {OUT_SND}")


if __name__ == "__main__":
    main()

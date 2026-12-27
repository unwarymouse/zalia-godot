"""Export the Android app with the licences in it; Godot and the original game both ask that they come with every copy.

    python scripts/make_android_release.py <path of Godot> <new apk>

Godot has to know the Android SDK and Java (editor settings), and the key comes from GODOT_ANDROID_KEYSTORE_RELEASE_PATH, _USER
and _PASSWORD. Keep that key: a phone takes an update only if it is signed with the same one. The licences lie in the app under
assets/licenses. For a new version raise version/code and version/name of the preset Android.
"""
import os
import shutil
import subprocess
import sys
import zipfile

ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
FILES = ("GODOT.txt", "ZALiA.txt")


def main(godot: str, target: str) -> None:
    target = os.path.abspath(target)
    if os.path.exists(target):
        sys.exit("%s is there already" % target)
    there = os.path.join(ROOT, "godot", "licenses")      # only while it exports: they have their place in docs
    os.mkdir(there)
    try:
        for f in FILES:
            shutil.copy(os.path.join(ROOT, "docs", "licenses", f), there)
        code = subprocess.run([godot, "--headless", "--path", os.path.join(ROOT, "godot"), "--export-release", "Android", target]).returncode
    finally:
        shutil.rmtree(there)
    if code != 0 or not os.path.exists(target):
        if os.path.exists(target):
            os.remove(target)                            # without a signature, for example: no phone takes it
        sys.exit("Godot has made no app that can be used (%d), see above" % code)
    with zipfile.ZipFile(target) as z:
        missing = [f for f in FILES if "assets/licenses/" + f not in z.namelist()]
    if missing:
        os.remove(target)
        sys.exit("not in the app: %s" % ", ".join(missing))
    print("%s: %d MB, with %s" % (target, os.path.getsize(target) // 1000000, " and ".join(FILES)))


if __name__ == "__main__":
    main(*sys.argv[1:3])

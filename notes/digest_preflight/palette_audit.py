"""Task #196 pixel-exact palette audit: sample captured framebuffer PNGs
(GEE OFF, native 480x270) against palettes.json contract hexes."""
from PIL import Image
import os

PF = r"Q:\claude_code\z2-gm-port\notes\digest_preflight"
R7 = r"Q:\claude_code\z2-gm-port\notes\digest_r7"

def hexes_in(path, box=None):
    im = Image.open(path).convert("RGB")
    if box:
        im = im.crop(box)
    return {"#%02X%02X%02X" % c for c, _ in
            [(c, n) for n, c in im.getcolors(maxcolors=100000)]}

def lane(name, path, box, expect, forbid=()):
    got = hexes_in(path, box)
    missing = [h for h in expect if h.upper() not in got]
    hit_forbid = [h for h in forbid if h.upper() in got]
    ok = not missing and not hit_forbid
    print(f"[{'PASS' if ok else 'FAIL'}] {name}")
    for h in expect:
        print(f"    expect {h}: {'present' if h.upper() in got else 'MISSING'}")
    for h in forbid:
        print(f"    forbid {h}: {'ABSENT ok' if h.upper() not in got else 'PRESENT (fail)'}")
    return ok

results = []
# Lane 1: cucco tier accents (pc_cucco rows; crop = cucco region of shots 01-03)
CUCCO_BOX = (215, 180, 285, 235)
results.append(lane("cucco1 base (white/orange/GREEN accent)",
    os.path.join(PF, "01_cucco_base_TownA_001.png"), CUCCO_BOX,
    ["#FCFCFC", "#FC9838", "#00A800"]))
results.append(lane("cucco2 ring (RED accent, green gone)",
    os.path.join(PF, "02_cucco_ring_red.png"), CUCCO_BOX,
    ["#FCFCFC", "#FC9838", "#D82800"], forbid=["#00A800"]))
results.append(lane("cucco3 shield (BLUE accent)",
    os.path.join(PF, "03_cucco_shield_blue.png"), CUCCO_BOX,
    ["#FCFCFC", "#FC9838", "#0070EC"]))
# Lane 2: Bulblin disguise flip-book = PAL_CUC5 white/red
results.append(lane("disguise flip-book (white/red)",
    os.path.join(PF, "19_townb_mask_cucco_disguise.png"), (210, 180, 300, 230),
    ["#FCFCFC", "#D82800"]))
# Lane 5: burnable-room fixed splice (MazIs_217)
results.append(lane("burnable splice green/red-brown",
    os.path.join(R7, "02_mazis217_ignite.png"), None,
    ["#70BC3C", "#9F271F"]))
results.append(lane("burnable splice third color #676633",
    os.path.join(R7, "01_mazis217_bushes_boot.png"), None,
    ["#676633"]))

print()
print(f"TOTAL: {sum(results)}/{len(results)} lanes PASS")

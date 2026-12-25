"""extract_game_fonts.py — the 8 GAME FONT sheets (body + shadow masks).

GM's GAME FONT option (OptionsMenu_Other_update:64-74) cycles `game_font_idx`
over `dl_game_font = [649, 655..661]` (g_Create:323-326) = spr_Font1 +
spr_Font4..spr_Font10 — draw_text_.gml:10 picks the glyph sprite from it for
every DEFAULT-font text draw. All 8 fonts are 53-frame 8x8 sprites in the same
charset order, and all use the 2-index W/B model (WHITE = body slot, BLUE =
drop-shadow slot — the spr_Font1 convention, extract_font_shadow.py).

Bakes, per font i (0..7):
  godot/assets/ui/game_fonts/font{i}_body.png    (424x8: white body pixels)
  godot/assets/ui/game_fonts/font{i}_shadow.png  (424x8: blue shadow pixels)
Both are white-on-transparent masks at glyph x = charset_idx * 8, so
UIFont._glyph/_shadow_glyph slice them exactly like the Font2/Font3 sheets.

Font 0 (spr_Font1) is baked too for uniformity, but ui_font.gd keeps serving
font 0 from the shipped gNN.png + spr_Font1_shadow.png atlas (zero-risk
default path).

Run from repo root: python scripts/extract_game_fonts.py
"""
import os
from PIL import Image

FONTS = ["spr_Font1", "spr_Font4", "spr_Font5", "spr_Font6", "spr_Font7",
         "spr_Font8", "spr_Font9", "spr_Font10"]     # dl_game_font order
SRC = "extracted/sprites"
OUT_DIR = "godot/assets/ui/game_fonts"
GLYPHS, W, H = 53, 8, 8
WHITE, BLUE = (255, 255, 255), (0, 0, 255)

os.makedirs(OUT_DIR, exist_ok=True)
for fi, name in enumerate(FONTS):
    body = Image.new("RGBA", (W * GLYPHS, H), (0, 0, 0, 0))
    shadow = Image.new("RGBA", (W * GLYPHS, H), (0, 0, 0, 0))
    stray = 0
    for g in range(GLYPHS):
        fp = os.path.join(SRC, name, f"{name}_{g}.png")
        im = Image.open(fp).convert("RGBA")
        assert im.size == (W, H), f"{fp} is {im.size}"
        px = im.load()
        bpx, spx = body.load(), shadow.load()
        for y in range(H):
            for x in range(W):
                r, gg, b, a = px[x, y]
                if a == 0:
                    continue
                # spr_Font1 glyph 16 ('?') carries one #FCFCFC art pixel --
                # near-white counts as body (verified the only stray game-wide)
                if (r, gg, b) == WHITE or (r >= 250 and gg >= 250 and b >= 250):
                    bpx[g * W + x, y] = (255, 255, 255, 255)
                elif (r, gg, b) == BLUE:
                    spx[g * W + x, y] = (255, 255, 255, 255)
                else:
                    stray += 1
    body.save(os.path.join(OUT_DIR, f"font{fi}_body.png"))
    shadow.save(os.path.join(OUT_DIR, f"font{fi}_shadow.png"))
    tag = "" if stray == 0 else f"  WARNING: {stray} non-W/B pixels"
    print(f"font{fi} ({name}): body+shadow baked{tag}")
print("done: 16 sheets ->", OUT_DIR)

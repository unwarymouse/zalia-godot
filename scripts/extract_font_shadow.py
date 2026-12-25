"""extract_font_shadow.py — the game font's DROP-SHADOW slot.

GM draws text (draw_text_.gml) via draw_sprite_ under pal_swap_set(palette_image,
PI): each spr_Font1 (sprite 649) glyph is a 2-index image — WHITE(255,255,255) =
base slot0 (W) = the BODY, BLUE(0,0,255) = base slot2 (B) = the DROP-SHADOW
(base color order "WRBGYMKC", p_init.gml:3-46). The port's assets/ui/font/gNN.png
kept only the white body; this recovers the blue shadow pixels as a white-on-
transparent mask sheet so UIFont.draw_2slot can tint body + shadow independently
(the credits ladders, cutscene_gameend_1b.gd). Glyph N (N = charset index, same
order as ui_font.gd CHARSET) lives at sheet x = N*8.

Run from repo root: python scripts/extract_font_shadow.py
"""
import os
from PIL import Image

SRC = "extracted/sprites/spr_Font1"
OUT = "godot/assets/ui/spr_Font1_shadow.png"
GLYPH_W, GLYPH_H = 8, 8
BLUE = (0, 0, 255)
WHITE = (255, 255, 255)

frames = []
n = 0
while os.path.exists(os.path.join(SRC, f"spr_Font1_{n}.png")):
    frames.append(os.path.join(SRC, f"spr_Font1_{n}.png"))
    n += 1
assert frames, f"no spr_Font1 frames under {SRC}"

sheet = Image.new("RGBA", (GLYPH_W * len(frames), GLYPH_H), (0, 0, 0, 0))
body_mismatch = 0
for idx, fp in enumerate(frames):
    im = Image.open(fp).convert("RGBA")
    assert im.size == (GLYPH_W, GLYPH_H), f"{fp} is {im.size}, expected 8x8"
    px = im.load()
    out = Image.new("RGBA", (GLYPH_W, GLYPH_H), (0, 0, 0, 0))
    opx = out.load()
    for y in range(GLYPH_H):
        for x in range(GLYPH_W):
            r, g, b, a = px[x, y]
            if a == 0:
                continue
            if (r, g, b) == BLUE:
                opx[x, y] = (255, 255, 255, 255)      # shadow slot -> white mask
            elif (r, g, b) != WHITE:
                body_mismatch += 1                    # sanity: only W/B expected
    sheet.paste(out, (idx * GLYPH_W, 0))

os.makedirs(os.path.dirname(OUT), exist_ok=True)
sheet.save(OUT)
print(f"wrote {OUT}: {len(frames)} glyphs, {sheet.size[0]}x{sheet.size[1]}")
if body_mismatch:
    print(f"WARNING: {body_mismatch} non-W/non-B opaque pixels (unexpected 3rd index)")
else:
    print("OK: every opaque font pixel is WHITE(body) or BLUE(shadow) — 2-slot confirmed")

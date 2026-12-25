"""extract_pc_skins.py — the 44 built-in PC skin spritesheets (OPTIONS PARITY
Phase C, notes/OPTIONS_PARITY_PLAN.md).

GM's PC is always drawn through a skin sheet (PC_draw.gml:57 -> draw_pc_skin):
each skin is a 112-subimage sprite of 64x64 cells (16 columns x 7 rows;
origin (32,32)). subimage = row*16 + behavior_column (PC_init.gml:43-71):
rows Shield01=0 Shield02=1 Body01=2 Body02=3 Sword01=4 Sword02=5 (+6 extras).
This assembles each sprite's frames into ONE 1024x448 sheet PNG and writes the
registry data/pc_skins.json in the PC_init_add_spritesheet CALL ORDER
(PC_init.gml:73-116) — that order IS the OptionsMenu cycle order (idx 0-43,
default 0 = Link / sprite 19 = PCSkin_DEFAULT_SPRITE, PC_init.gml:72).

Diff-gate: exactly 44 skins, 112 frames each, every frame 64x64.

Run from repo root: python scripts/extract_pc_skins.py
"""
import json
import os
import sys
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SPRITES = os.path.join(ROOT, "extracted", "sprites")
OUT_DIR = os.path.join(ROOT, "godot", "assets", "pc_skins")
OUT_JSON = os.path.join(ROOT, "godot", "data", "pc_skins.json")
META = os.path.join(ROOT, "godot", "data", "sprites_meta.json")

CELL = 64
COLS = 16
ROWS = 7           # 112 frames
FRAMES = COLS * ROWS

# PC_init.gml:73-116 verbatim (sprite_id, name, creator) — REGISTRY ORDER.
SKINS = [
    (19, "Link", "Kazunobu Shimizu"),
    (24, "Gamelon Zelda", "Broomietunes"),
    (25, "Mike Jones", "Broomietunes"),
    (34, "Wolf Link", "Epsilon The Dragon"),
    (33, "Overworld Link", "Epsilon The Dragon"),
    (62, "Basil", "wolf0s"),
    (38, "Nyus", "HoverBat"),
    (37, "Dark Link", "HoverBat"),
    (39, "Scribbles", "HoverBat"),
    (31, "Simon Belmont", "Cryonisis"),
    (48, "Wario", "Wyng"),
    (47, "Meat", "Wyng"),
    (60, "Succubus Hunter", "Snowy, Wyng"),
    (46, "Cornelius", "Lori, Red3445"),
    (59, "Mipha", "RippedSnorlax"),
    (56, "Amida Link", "Ok Impala, Revility, Falchion22, dartvaderx"),
    (45, "Marth", "Link580"),
    (22, "Diddy Kong", "Artisano"),
    (43, "Erdrick", "Kowalth"),
    (44, "Orpheus", "Kowalth"),
    (27, "Banjo", "Charade"),
    (55, "Shadow Link", "Nightmare James"),
    (61, "Pleasing Link Colors", "Nomaph"),
    (21, "Stonuckle", "anarkhya"),
    (26, "Popolon", "Broomietunes"),
    (57, "CharaChimera", "RetroFrito"),
    (58, "Roy", "RetroFrito"),
    (36, "Caelius", "HoverBat"),
    (54, "Bokoblin", "Mister Mike, Nomaph"),
    (20, "Lonk", "4IFalcon"),
    (29, "Princess Zelda", "Crim"),
    (30, "Rygar", "Crim"),
    (28, "Lee Brothers", "Crim"),
    (35, "Hepper", "Glottal"),
    (40, "Shadow", "Irenepunmaster"),
    (23, "Gail", "Broomietunes"),
    (50, "Ganondorf", "Mister Mike"),
    (32, "Jason", "Debilitante"),
    (42, "Vase Lady", "Jarachi Kid"),
    (49, "Chrom", "Mister Mike"),
    (53, "Zelda 1 Link", "Mister Mike"),
    (51, "Parutamu", "Mister Mike"),
    (52, "Stalfos", "Mister Mike"),
    (41, "Shantae", "Jarachi Kid"),
]


def main() -> int:
    with open(META, "r", encoding="utf-8") as f:
        meta = json.load(f)
    order = meta["order"]
    os.makedirs(OUT_DIR, exist_ok=True)
    assert len(SKINS) == 44, f"registry has {len(SKINS)} entries, expected 44"

    registry = []
    for idx, (sid, name, creator) in enumerate(SKINS):
        spr = order[str(sid)]
        src = os.path.join(SPRITES, spr)
        frames = [p for p in os.listdir(src) if p.endswith(".png")]
        assert len(frames) == FRAMES, f"{spr}: {len(frames)} frames, expected {FRAMES}"
        sheet = Image.new("RGBA", (COLS * CELL, ROWS * CELL), (0, 0, 0, 0))
        for i in range(FRAMES):
            img = Image.open(os.path.join(src, f"{spr}_{i}.png")).convert("RGBA")
            assert img.size == (CELL, CELL), f"{spr}_{i}: {img.size}, expected 64x64"
            sheet.paste(img, ((i % COLS) * CELL, (i // COLS) * CELL))
        out_name = "skin_%02d.png" % idx
        sheet.save(os.path.join(OUT_DIR, out_name))
        registry.append({"name": name, "creator": creator, "sheet": out_name,
                         "sprite_id": sid})
        print(f"[{idx:2d}] {name} ({creator}) <- {spr}")

    with open(OUT_JSON, "w", encoding="utf-8") as f:
        json.dump({"cell": CELL, "cols": COLS, "rows": ROWS,
                   "skins": registry}, f, indent=1)
    print(f"OK: 44 sheets -> {OUT_DIR}, registry -> {OUT_JSON}")
    return 0


if __name__ == "__main__":
    sys.exit(main())

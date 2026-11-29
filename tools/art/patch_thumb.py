"""v0.8 devlog thumbnail: the four ranges sliced into one panorama (spring -> winter),
the Windage logo and the patch title underneath. Drawn at 640x360, saved 2x (1280x720).

Run: python patch_thumb.py r1.png r2.png r3.png r4.png
  rN = clean in-game shots of act N (godot --path . -- --act=N --clean --auto --shot=rN.png)"""
import os
import sys
from pix import Canvas
from palette import P
from pngread import read_png
import font

OUT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", "itch", "devlog_v0.8.png"))
W, H, RANGE_H = 640, 360, 200
SLANT = 0.3          # diagonal seams between seasons
SEASONS = ["SPRING", "SUMMER", "AUTUMN", "WINTER"]
SEASON_COL = ["g4", "y3", "au3", "n1"]


def glyph_text(s, col, shadow="ink"):
    """Pixel-font text on its own canvas (1px drop shadow) so it can be scaled crisply."""
    w = sum(max(len(r) for r in font.G.get(ch, font.G["?"]).split("/")) + 1 for ch in s) + 1
    c = Canvas(w, 9)
    cx = 0
    for ch in s:
        rows = font.G.get(ch, font.G["?"]).split("/")
        for j, row in enumerate(rows):
            for i, p in enumerate(row):
                if p == "#":
                    c.set(cx + i + 1, j + 1, P[shadow])
        for j, row in enumerate(rows):
            for i, p in enumerate(row):
                if p == "#":
                    c.set(cx + i, j, P[col])
        cx += max(len(r) for r in rows) + 1
    return c


def centered(canvas, img, y):
    canvas.paste(img, (W - img.w) // 2, y)


def seam_x(i, y):
    return 160 * i + (y - RANGE_H / 2) * SLANT


def main(shots):
    srcs = [read_png(p) for p in shots]
    c = Canvas(W, H, P["ink"])
    # panorama: each pixel comes from the season whose slice it falls in
    for y in range(RANGE_H):
        for x in range(W):
            k = 0
            while k < 3 and x >= seam_x(k + 1, y):
                k += 1
            c.set(x, y, srcs[k].get(x, y))
        for i in range(1, 4):  # seams: ink line with a light edge
            sx = int(round(seam_x(i, y)))
            c.set(sx - 1, y, P["ink"])
            c.set(sx, y, P["ink"])
            c.set(sx + 1, y, P["p2"])
    # season names at the top of each slice
    for i, name in enumerate(SEASONS):
        t = glyph_text(name, SEASON_COL[i]).scaled(2)
        cx = int(seam_x(i, 16) + seam_x(i + 1, 16)) // 2 if i < 3 else int(seam_x(3, 16) + W) // 2
        if i == 0:
            cx = int(seam_x(1, 16)) // 2
        c.paste(t, cx - t.w // 2, 10)
    # bottom panel
    c.rect(0, RANGE_H, W, 2, P["ink"])
    c.rect(0, RANGE_H + 2, W, 1, P["y2"])
    c.rect(0, RANGE_H + 3, W, H - RANGE_H - 3, P["n0"])
    for y in range(RANGE_H + 3, H):  # faint scanline texture
        if y % 4 == 0:
            c.rect(0, y, W, 1, P["ink2"])
    logo = read_png(os.path.join(os.path.dirname(__file__), "..", "..", "assets", "ui", "logo.png"))
    centered(c, logo, RANGE_H + 12)
    title = glyph_text("THE SEASONS UPDATE", "y3").scaled(4)
    centered(c, title, RANGE_H + 56)
    sub = glyph_text("v0.8  -  OUT NOW", "p2").scaled(2)
    centered(c, sub, RANGE_H + 98)
    tag = glyph_text("4 RANGES  -  WEATHER  -  RIVAL SHOOTERS  -  COZY NEW MUSIC", "sky2").scaled(1)
    centered(c, tag, RANGE_H + 124)
    c.scaled(2).save(OUT)
    print("->", OUT)


if __name__ == "__main__":
    main(sys.argv[1:5])

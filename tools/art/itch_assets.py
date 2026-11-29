"""itch.io page art. Run: python itch_assets.py [screenshot pngs to upscale...]
- cover.png: 630x500 action shot (drawn at 210x167, scaled 3x so every pixel is the same size)
- any game screenshots passed in are upscaled 2x (640x360 -> 1280x720) with nearest-neighbour."""
import os
import sys
from pix import Canvas
from palette import P
import shooter
import sprites as S
import logo
import font
from pngread import read_png

OUT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", "itch"))
os.makedirs(OUT, exist_ok=True)


def text(c, s, x, y, col):
    cx = x
    for ch in s:
        rows = font.G.get(ch, font.G["?"]).split("/")
        for j, row in enumerate(rows):
            for i, p in enumerate(row):
                if p == "#":
                    c.set(cx + i + 1, y + j + 1, P["ink"])
                    c.set(cx + i, y + j, col)
        cx += max(len(r) for r in rows) + 1
    return cx - x


def cover():
    W, H = 210, 167
    c = Canvas(W, H)
    hz = 96
    sky = S.sky()
    c.paste(sky, 0, hz - sky.h + 4)
    c.paste(S.ridge(4, 640, 40, 34, 0.6, [P["mtn0"], P["mtn1"], P["mtn2"]], snow=P["cloud1"]), -200, hz - 38)
    c.paste(S.treeline(640, 14), 0, hz - 12)
    c.paste(S.ground(), 0, hz)
    c.paste(S.berm(140, 9), 96, hz - 6)
    # targets downrange: steel far, paper nearer
    steel = S.steel_target(5)
    c.paste(steel, 182, hz + 14 - steel.h)
    paper = S.paper_target(7)
    c.paste(paper, 150, hz + 34 - paper.h)
    for (x, y) in [(136, hz + 34), (170, hz + 15)]:
        c.paste(S.distance_post(), x, y - 10)
    # windsock blowing hard
    c.paste(S.pole(34), 112, hz + 10)
    c.paste(S.windsock_state(2)[1], 113, hz + 8)
    # firing point + shooter mid-recoil
    deck_y = 146
    c.paste(S.firing_deck(130, 12), -30, deck_y)
    sh = shooter.compose(recoil=2)
    c.paste(sh, 4, deck_y - 24 - shooter.HEADROOM)
    # muzzle flash, smoke and the tracer heading for the paper target's bullseye
    # barrel tip at recoil 2: rifle x = 27-2, last barrel column 37, barrel row 6 (+6 base)
    mx, my = 4 + 25 + 38, deck_y - 24 + 12
    c.paste(S.muzzle_flash()[0], mx, my - 4)
    c.paste(S.smoke()[2], mx - 10, my - 16)
    tx, ty = 150 + paper.w // 2, hz + 34 - paper.h + 9
    c.line(mx + 14, my, mx + 14 + (tx - mx - 14) * 3 // 5, my + (ty - my) * 3 // 5, P["y3"])
    c.paste(S.sparkle()[3], tx - 3, ty - 3)
    for x in range(0, W, 64):
        c.paste(S.grass_strip(0), x, H - 10)
    # logo + tagline
    lg = logo.logo()
    c.paste(lg, (W - lg.w) // 2, 6)
    tag = "Read the wind. Push the record."
    tw = text(Canvas(300, 12), tag, 0, 0, P["y3"])
    plate_x = (W - tw) // 2 - 4
    c.rect(plate_x, 47, tw + 8, 13, P["ink"])
    c.rect(plate_x + 1, 48, tw + 6, 11, P["n1"])
    text(c, tag, plate_x + 4, 49, P["y3"])
    big = c.scaled(3)
    out = Canvas(630, 500)
    out.paste(big, 0, 0)
    out.save(os.path.join(OUT, "cover.png"))
    return out


if __name__ == "__main__":
    cover()
    for i, path in enumerate(sys.argv[1:]):
        cv = read_png(path)
        cv.scaled(2).save(os.path.join(OUT, "screenshot_%d.png" % (i + 1)))
    print("itch assets ->", OUT)

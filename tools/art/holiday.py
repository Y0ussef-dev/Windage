"""Holiday Village (limited-time December range): dusk sky, snowy village with lit windows,
string lights, a snowman, and the festive targets (gift boxes, ornaments on a bough)."""
from pix import Canvas, dither, rng
from palette import P
import sprites as S

INK = P["ink"]
BULBS = ["r2", "y3", "sky2", "$2"]


def dusk_sky():
    """Deep blue overhead fading to a warm glow on the horizon, with a few stars."""
    c = Canvas(S.VIEW_W, S.HORIZON + 4)
    stops = [(0, P["n0"]), (34, P["n1"]), (68, P["n2"]), (96, P["hz0"]), (S.HORIZON, P["hz2"])]
    for y in range(c.h):
        for k in range(len(stops) - 1):
            y0, c0 = stops[k]
            y1, c1 = stops[k + 1]
            if y0 <= y <= y1:
                band = max(0.0, ((y - y0) / max(1, y1 - y0) - 0.55) / 0.45)
                for x in range(S.VIEW_W):
                    c.set(x, y, c1 if dither(x, y, band) else c0)
                break
        else:
            for x in range(S.VIEW_W):
                c.set(x, y, stops[-1][1])
    R = rng(41)
    for _ in range(70):
        x, y = R.randrange(S.VIEW_W), R.randrange(0, 60)
        c.set(x, y, P["cloud"] if R.random() < 0.3 else P["sn1"])
    return c


def _cottage(c, x, base, w, h, wall, R):
    """Little house: snowy pitched roof, glowing windows, a chimney."""
    roof_h = w // 2
    top = base - h
    c.rect(x, top, w, h, P[wall + "1"] if wall != "w" else P["w1"])
    c.rect(x, top, w, 1, P[wall + "2"] if wall != "w" else P["w2"])
    for wx in range(x + 2, x + w - 3, 5):  # windows, warm light
        c.rect(wx, top + 3, 2, 3, P["y3"])
        c.set(wx, top + 3, P["cloud"])
        c.set(wx + 1, top + 5, P["y1"])
    if w >= 12:
        c.rect(x + w // 2 - 1, base - 4, 3, 4, P["w0"])  # door
    for k in range(roof_h + 1):  # roof, snow on the slopes
        y = top - k
        x0, x1 = x - 1 + k, x + w - k
        for xx in range(x0, x1 + 1):
            c.set(xx, y, P["sn3"] if (k > 0 or dither(xx, y, 0.5)) else P["sn2"])
        c.set(x0, y, P["sn1"])
    cx = x + w - 4
    c.rect(cx, top - roof_h + 1, 2, roof_h - 1, P["m2"])  # chimney
    c.set(cx, top - roof_h + 1, P["sn3"])
    c.set(cx + 1, top - roof_h + 1, P["sn3"])
    if R.random() < 0.7:  # wisp of smoke
        for k, dx in enumerate([0, 1, 1, 2, 2]):
            c.set(cx + dx, top - roof_h - 1 - k, P["sm1"] if k < 3 else P["sm0"])


def village(w=S.VIEW_W, h=30):
    """Horizon band: snowy pines strung with coloured lights between cottages."""
    c = Canvas(w, h)
    pines = S.snowy_pines(w, 26)
    c.paste(pines, 0, h - 26)
    R = rng(17)
    for y in range(h - 26, h):  # fairy lights on the pines
        for x in range(w):
            col = c.get(x, y)
            if col[3] and col in (P["tree1"], P["tree0"]) and R.random() < 0.05:
                c.set(x, y, P[BULBS[R.randrange(4)]])
    x = 6
    while x < w - 20:
        cw = R.choice([12, 14, 16, 18])
        ch = R.choice([7, 8, 9])
        _cottage(c, x, h - 1, cw, ch, R.choice(["rk", "w", "n", "cg"]), R)
        x += cw + R.randrange(14, 40)
    for x in range(w):
        c.set(x, h - 1, P["sn2"])
    return c


def deck_lights(w=130):
    """String of fairy lights sagging along the front of the firing deck."""
    c = Canvas(w, 8)
    ys = []
    for x in range(w):
        t = (x % 26) / 26.0
        y = 1 + int(round(3.0 * (1 - (2 * t - 1) ** 2)))  # sags between hooks
        c.set(x, y, P["ink2"])
        ys.append(y)
    for i, x in enumerate(range(4, w - 3, 6)):
        y = ys[x] + 1
        col = BULBS[i % 4]
        c.set(x, y, P["m2"])
        c.rect(x - 1 + (i % 2), y + 1, 2, 2, P[col])
        c.set(x - 1 + (i % 2), y + 1, P["cloud"])  # glint
    return c


def dusk_peaks():
    """The winter peaks at twilight: snow goes lilac-blue, nothing reads as daylight."""
    c = S.alpine_peaks(winter=True)
    remap = {P["sn3"]: P["ws2"], P["cloud"]: P["ws2"], P["cloud1"]: P["ws1"], P["sn2"]: P["ws1"],
             P["sn1"]: P["ws0"], P["sn0"]: P["n2"], P["mtn2"]: P["ws0"], P["mtn1"]: P["n2"], P["mtn0"]: P["n1"]}
    for y in range(c.h):
        for x in range(c.w):
            col = c.get(x, y)
            if col in remap:
                c.set(x, y, remap[col])
    return c


def snowman():
    """Foreground snowman: three stacked balls, coal eyes, carrot nose, red scarf, top hat."""
    c = Canvas(24, 36)
    c.disc(12, 28, 7.5, P["sn3"])
    c.disc(12, 18, 5.5, P["sn3"])
    c.disc(12, 10, 4.2, P["sn3"])
    for y in range(c.h):  # shade the right-hand side of each ball
        for x in range(c.w):
            if c.get(x, y) == P["sn3"] and c.get(x + 2, y)[3] == 0:
                c.set(x, y, P["sn1"])
    c.set(11, 9, INK)
    c.set(14, 9, INK)
    c.set(15, 11, P["c1"])
    c.set(16, 11, P["c2"])
    for y in (16, 19, 22):  # coal buttons
        c.set(12, y, INK)
    for x in range(8, 17):  # scarf
        c.set(x, 14, P["r2"])
        c.set(x, 15, P["r1"])
    c.rect(7, 15, 2, 5, P["r1"])
    c.rect(8, 4, 9, 2, P["m1"])  # top hat
    c.rect(9, 0, 7, 4, P["m1"])
    c.hline(9, 15, 3, P["r2"])
    for (x0, y0, x1, y1) in [(6, 18, 2, 14), (18, 18, 22, 13)]:  # twig arms
        c.line(x0, y0, x1, y1, P["w1"])
    c.outline(INK)
    return c


def gift_target(r, wrap, bow):
    """Gift box with a ribbon cross and a bow; same footprint as the paper target."""
    side = 2 * r + 4
    post_h = max(3, r + 2)
    w, h = side + 2, side + 2 + post_h
    c = Canvas(w, h)
    for px in (2, w - 4):
        c.rect(px, side, 2, post_h + 1, P["w2"])
        c.vline(px + 1, side, side + post_h, P["w1"])
    c.rect(1, 2, side, side - 1, P[wrap + "2"])
    c.hline(1, side, side, P[wrap + "1"])
    c.vline(side, 2, side, P[wrap + "1"])
    c.rect(1, 2, side, max(1, side // 6), P[wrap + "1"])  # lid edge
    cx = 1 + side // 2
    cy = 1 + side // 2
    rb = max(1, r // 4)
    c.rect(cx - rb // 2, 2, rb, side - 1, P[bow + "3"])
    c.rect(1, cy - rb // 2, side, rb, P[bow + "3"])
    if r >= 5:
        c.disc(cx, cy, max(1.2, r * 0.3), P[bow + "2"])  # bow knot doubles as the bullseye
    c.set(cx - 2, 1, P[bow + "3"])
    c.set(cx + 2, 1, P[bow + "3"])
    c.outline(INK)
    return c


def bauble(tier, col):
    """Glass ornament with a little metal cap and a glint."""
    w = S.CLAY_W[tier]
    d = w
    c = Canvas(w + 2, d + 3)
    c.disc(1 + w / 2.0, 2 + d / 2.0, w / 2.0, P[col + "1"])
    c.disc(1 + w / 2.0 - 0.6, 2 + d / 2.0 - 0.6, max(0.8, w / 2.0 - 1.2), P[col + "2"])
    if w >= 4:
        c.set(1 + w // 2 - 1, 2 + d // 2 - 1, P["cloud"])
    c.set(1 + w // 2, 1, P["m4"])
    c.outline(INK)
    return c


def garland_rack(tier):
    """Evergreen bough on two posts, with red berries; ornaments sit along it."""
    c = S.clay_rack(tier)
    R = rng(tier + 3)
    for y in range(c.h):
        for x in range(c.w):
            col = c.get(x, y)
            if y <= 2 and col[3] and col != INK:
                c.set(x, y, P["tree2"] if (x + y) % 3 else P["tree1"])
    for x in range(2, c.w - 2, 4):
        if R.random() < 0.6:
            c.set(x, 1, P["r2"])
    return c


ORNAMENT_COLS = ["r", "sky", "y"]
GIFT_COLS = [("r", "y"), ("$", "r"), ("n", "y")]


def cocoa_icon():
    """Mug of hot cocoa with marshmallows and a curl of steam (26x18, shop icon)."""
    c = Canvas(26, 18)
    c.rect(8, 7, 10, 9, P["r2"])            # mug
    c.rect(8, 7, 2, 9, P["r3"])
    c.rect(16, 7, 2, 9, P["r1"])
    c.hline(8, 17, 15, P["r1"])
    for x in range(9, 13):                   # candy stripe band
        c.set(x + 2, 11, P["cloud"])
    c.rect(18, 9, 3, 1, P["r1"])             # handle
    c.rect(20, 9, 1, 4, P["r1"])
    c.rect(18, 12, 3, 1, P["r1"])
    c.rect(9, 7, 8, 1, P["d1"])              # cocoa
    for x, y in [(10, 6), (13, 6), (15, 7)]:  # marshmallows
        c.rect(x, y, 2, 2, P["cloud"])
    for x, y in [(11, 4), (12, 3), (12, 2), (13, 1), (14, 4), (15, 3), (15, 2)]:  # steam
        c.set(x, y, P["sm1"])
    c.outline(INK)
    return c


def giftcard_icon():
    """Red gift card with a gold ribbon and bow (26x18, shop icon)."""
    c = Canvas(26, 18)
    c.rect(3, 4, 20, 12, P["r1"])
    c.rect(3, 4, 20, 2, P["r2"])
    c.rect(9, 4, 2, 12, P["y2"])             # ribbon
    c.rect(3, 9, 20, 2, P["y2"])
    for x, y in [(7, 2), (8, 3), (12, 2), (11, 3)]:  # bow loops
        c.set(x, y, P["y3"])
    c.rect(9, 3, 2, 1, P["y3"])
    for x, y in [(16, 6), (17, 6), (18, 6), (16, 7), (17, 8), (18, 9), (16, 10), (17, 10), (18, 10)]:  # $ sign
        c.set(x, y, P["cloud"])
    c.vline(17, 5, 11, P["cloud"])
    c.outline(INK)
    return c

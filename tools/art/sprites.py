"""Targets, effects, props, background layers, UI skin and icons."""
import math
from pix import Canvas, dither, rng, CLEAR
from palette import P, keyed

INK = P["ink"]

# ---------------------------------------------------------------- targets

TARGET_RADII = [10, 7, 5, 3]  # size tiers: near -> far


def paper_target(r, holes=()):
    side = 2 * r + 4
    post_h = max(3, r + 2)
    w, h = side + 2, side + 2 + post_h
    c = Canvas(w, h)
    # posts
    for px in (2, w - 4):
        c.rect(px, side, 2, post_h + 1, P["w2"])
        c.vline(px + 1, side, side + post_h, P["w1"])
    # paper
    c.rect(1, 1, side, side, P["p2"])
    c.hline(1, side, side, P["p1"])
    c.vline(side, 1, side, P["p1"])
    cx = cy = 1 + side / 2
    c.disc(cx, cy, r, INK)
    c.disc(cx, cy, r - 1, P["p2"])
    if r >= 5:
        c.disc(cx, cy, r * 0.66, INK)
        c.disc(cx, cy, r * 0.66 - 1, P["ink2"])
        if r >= 9:
            c.disc(cx, cy, r * 0.48, P["p2"])
            c.disc(cx, cy, r * 0.48 - 1, P["ink2"])
        c.disc(cx, cy, r * 0.3, P["r1"])
        c.disc(cx - 0.4, cy - 0.4, max(0.8, r * 0.3 - 1), P["r2"])
    else:
        c.disc(cx, cy, r * 0.75, P["ink2"])
        c.set(int(cx), int(cy), P["r2"])
        if r >= 3:
            c.set(int(cx) - 1, int(cy) - 1, P["r2"])
    c.outline(INK)
    return c


def steel_target(r):
    post_h = max(3, r + 2)
    w = 2 * r + 8
    top = 3
    h = top + 2 * r + 3 + post_h
    c = Canvas(w, h)
    # frame: posts + crossbar
    c.rect(1, 1, w - 2, 2, P["w2"])
    c.hline(1, w - 2, 2, P["w1"])
    c.rect(1, 1, 2, h - 2, P["w2"])
    c.rect(w - 3, 1, 2, h - 2, P["w2"])
    c.vline(2, 3, h - 2, P["w1"])
    c.vline(w - 2, 3, h - 2, P["w1"])
    cx, cy = w / 2, top + 2 + r
    # chains
    c.vline(int(cx) - 1, 3, int(cy - r), P["m3"])
    # plate
    c.disc(cx, cy, r, P["m2"])
    c.disc(cx - 0.6, cy - 0.6, r - 1, P["m3"])
    c.disc(cx - r * 0.3, cy - r * 0.3, max(0.8, r * 0.45), P["m4"])
    if r >= 5:
        c.set(int(cx - r * 0.4), int(cy - r * 0.45), P["m5"])
    c.outline(INK)
    return c


CLAY_W = [7, 5, 4, 3]
CLAYS_PER_RACK = 5


def clay_piece(tier):
    """Single clay pigeon seen from the side: shallow orange dome with a dark rim."""
    w = CLAY_W[tier]
    h = max(2, (w + 1) // 2)
    c = Canvas(w + 2, h + 2)
    for y in range(h):
        inset = max(0, (h - 1 - y) - (0 if y else 0))
        x0, x1 = 1 + (inset if y == 0 else 0), w - (inset if y == 0 else 0)
        for x in range(x0, x1 + 1):
            col = P["c1"]
            if y == 0:
                col = P["c2"]
            if y == h - 1:
                col = P["c0"]
            c.set(x, y + 1, col)
    if w >= 5:
        c.set(2, 2, P["p2"])  # glint
    c.outline(INK)
    return c


def clay_rack(tier):
    """Wooden stand the clays sit on. Clays are separate sprites placed on the plank."""
    w = CLAY_W[tier]
    slot = w + 1
    width = CLAYS_PER_RACK * slot + 5
    post_h = max(3, [10, 7, 5, 3][tier] + 2)
    c = Canvas(width, post_h + 3)
    c.rect(1, 0, width - 2, 2, P["w2"])
    c.hline(1, width - 2, 0, P["w3"])
    for px in (2, width - 4):
        c.rect(px, 2, 2, post_h, P["w2"])
        c.vline(px + 1, 2, post_h + 1, P["w1"])
    c.outline(INK)
    return c


def mover_rail(tier):
    """Track a steel plate slides along."""
    width = [44, 34, 24, 16][tier]
    c = Canvas(width, 5)
    c.rect(1, 1, width - 2, 2, P["m3"])
    c.hline(1, width - 2, 1, P["m4"])
    for px in (1, width - 3):
        c.rect(px, 0, 2, 5, P["w2"])
    c.outline(INK)
    return c


def mover_plate(r):
    """Round steel plate on a short post with a little sled foot (rides the rail)."""
    post_h = max(2, r // 2 + 2)
    w = 2 * r + 4
    h = 2 * r + 3 + post_h + 2
    c = Canvas(w, h)
    cx, cy = w / 2, 1 + r + 0.5
    c.rect(int(cx) - 1, int(cy + r) - 1, 2, post_h + 2, P["m2"])
    c.rect(int(cx) - 3, h - 3, 6, 2, P["m1"])
    c.disc(cx, cy, r, P["r1"])
    c.disc(cx - 0.6, cy - 0.6, r - 1, P["r2"])
    c.disc(cx - r * 0.3, cy - r * 0.3, max(0.8, r * 0.4), P["r3"])
    if r >= 5:
        c.disc(cx, cy, r * 0.35, P["p2"])
    c.outline(INK)
    return c


def splash():
    c = Canvas(2, 2)
    c.set(0, 0, P["m5"])
    c.set(1, 0, P["m4"])
    c.set(0, 1, P["m4"])
    c.set(1, 1, P["m3"])
    return c


def hole():
    c = Canvas(2, 2)
    c.set(0, 0, INK)
    c.set(1, 0, P["ink2"])
    c.set(0, 1, P["ink2"])
    c.set(1, 1, P["p0"])
    return c


# ---------------------------------------------------------------- effects

def muzzle_flash():
    frames = []
    shapes = [
        # big flash
        [
            "......y.......",
            "...y..Yy..y...",
            "....yYUYyy....",
            "yyYYUUUUUYYyy.",
            "..YUUWWWUUYYyy",
            "yyYYUUUUUYYyy.",
            "....yYUYyy....",
            "...y..Yy..y...",
            "......y.......",
        ],
        [
            "..............",
            "......y.......",
            ".....yYy......",
            "..yYYUUUYy....",
            "..YUUWWUUYy...",
            "..yYYUUUYy....",
            ".....yYy......",
            "......y.......",
            "..............",
        ],
        [
            "..............",
            "..............",
            "..............",
            "...yYYy.......",
            "...YUUYy......",
            "...yYYy.......",
            "..............",
            "..............",
            "..............",
        ],
    ]
    pal = keyed({"y": "y1", "Y": "y2", "U": "y3", "W": "cloud"})
    for s in shapes:
        c = Canvas(14, 9)
        c.blit(s, 0, 0, pal)
        frames.append(c)
    return frames


def puff_frames(n, size, cols, seed, rise=0.6, grow=1.0, nblobs=4):
    """Generic dithered puff that grows, rises and dissolves."""
    R = rng(seed)
    blobs = [(R.uniform(-0.3, 0.3), R.uniform(-0.2, 0.2), R.uniform(0.55, 1.0)) for _ in range(nblobs)]
    frames = []
    for i in range(n):
        t = i / (n - 1)
        c = Canvas(size, size)
        base_r = size * 0.2 * (0.8 + grow * t)
        fade = max(0.0, (t - 0.35) / 0.65)
        for (bx, by, br) in blobs:
            cx = size / 2 + bx * size * (0.3 + t * 0.5)
            cy = size * 0.62 + by * size * 0.5 - rise * t * size * 0.4
            r = base_r * br
            for y in range(size):
                for x in range(size):
                    d = math.hypot(x + 0.5 - cx, y + 0.5 - cy)
                    if d <= r:
                        if dither(x, y, fade * 0.95):
                            continue
                        shade = cols[0] if d > r - 1.2 else (cols[2] if (y + 0.5 - cy) < -r * 0.3 else cols[1])
                        cur = c.get(x, y)
                        if cur[3] == 0 or shade != cols[0]:
                            c.set(x, y, shade)
        frames.append(c)
    return frames


def smoke():
    return puff_frames(7, 18, [P["sm0"], P["sm1"], P["sm2"]], 7, rise=1.0, grow=1.4, nblobs=5)


def dust():
    return puff_frames(5, 12, [P["d2"], P["d3"], P["d4"]], 3, rise=0.8, grow=1.0, nblobs=4)


def sparkle():
    shapes = [
        ["...", ".U.", "..."],
        [".Y.", "YUY", ".Y."],
        ["..Y..", "..U..", "YUWUY", "..U..", "..Y.."],
        ["...Y...", "...U...", "...U...", "YUUWUUY", "...U...", "...U...", "...Y..."],
        ["Y.....Y", ".......", "...U...", "..UWU..", "...U...", ".......", "Y.....Y"],
    ]
    pal = keyed({"Y": "y2", "U": "y3", "W": "cloud"})
    frames = []
    for s in shapes:
        c = Canvas(7, 7)
        off = (7 - len(s)) // 2
        c.blit(s, off, off, pal)
        frames.append(c)
    return frames


def casing():
    pal = keyed({"o": "ink", "y": "y1", "Y": "y2", "U": "y3"})
    shapes = [
        ["....", "oYUo", "oyyo", "...."],
        [".o..", "oYo.", ".oUo", "..o."],
        ["....", "oyYo", "oUYo", "...."],
        ["..o.", ".oYo", "oUo.", ".o.."],
    ]
    frames = []
    for s in shapes:
        c = Canvas(4, 4)
        c.blit(s, 0, 0, pal)
        frames.append(c)
    return frames


# ---------------------------------------------------------------- props

def windsock():
    """4-frame windsock on short arm (pole is separate)."""
    frames = []
    for i in range(4):
        c = Canvas(20, 10)
        sag = [0, 1, 1, 0][i]
        wob = [0, 1, 0, -1][i]
        # 5 segments, alternating orange/white, tapering
        for s in range(5):
            x0 = 1 + s * 4
            hgt = 7 - s
            y0 = 1 + (s * sag) // 2 + (wob if s >= 3 else 0)
            colr = P["c1"] if s % 2 == 0 else P["p2"]
            shade = P["c0"] if s % 2 == 0 else P["p0"]
            c.rect(x0, y0 + (7 - hgt) // 2, 4, hgt, colr)
            c.hline(x0, x0 + 3, y0 + (7 - hgt) // 2 + hgt - 1, shade)
        c.outline(INK)
        frames.append(c)
    return frames


SOCK_SIZE = 22
SOCK_ATTACH = (1, 2)


def windsock_state(level):
    """4 frames of a windsock. level 0 = calm (hanging), 1 = breeze, 2 = strong (straight out).
    Sock is attached at SOCK_ATTACH and blows to the right (flip in-engine for left)."""
    base_angle = [78, 40, 6][level]
    wobble = [3, 7, 4][level]
    flutter = [0.2, 0.8, 1.2][level]
    frames = []
    for f in range(4):
        c = Canvas(SOCK_SIZE, SOCK_SIZE)
        ang = math.radians(base_angle + wobble * math.sin(f * math.pi / 2))
        dx, dy = math.cos(ang), math.sin(ang)
        ax, ay = SOCK_ATTACH[0] + 0.5, SOCK_ATTACH[1] + 0.5
        L = 17.0 if level else 15.0
        for y in range(SOCK_SIZE):
            for x in range(SOCK_SIZE):
                px, py = x + 0.5 - ax, y + 0.5 - ay
                s = px * dx + py * dy
                if s < 0 or s > L:
                    continue
                # tail flutters perpendicular to the axis
                wave = math.sin(s * 0.55 + f * math.pi / 2) * flutter * (s / L)
                perp = (-px * dy + py * dx) - wave
                rad = 3.4 - s * 0.13
                if abs(perp) <= rad:
                    stripe = int(s // 3.6) % 2
                    col = P["c1"] if stripe == 0 else P["p2"]
                    if perp > rad - 1.2:
                        col = P["c0"] if stripe == 0 else P["p0"]
                    c.set(x, y, col)
        c.outline(INK)
        # mounting ring
        c.set(SOCK_ATTACH[0], SOCK_ATTACH[1], P["m4"])
        frames.append(c)
    return frames


def pole(h):
    c = Canvas(3, h)
    c.vline(1, 0, h - 1, P["m3"])
    c.vline(0, 0, h - 1, P["m4"])
    c.vline(2, 0, h - 1, P["m2"])
    c.rect(0, 0, 3, 1, P["m4"])
    return c


def distance_post():
    pal = keyed({"o": "ink", "W": "p2", "w": "p1", "R": "r2", "r": "r1", "B": "w2", "b": "w1"})
    s = [
        "ooooooo",
        "oWWWWWo",
        "oWwwwWo",
        "oWWWWWo",
        "ooooooo",
        "..oBo..",
        "..oBo..",
        "..obo..",
        "..obo..",
        "..ooo..",
    ]
    c = Canvas(7, 10)
    c.blit(s, 0, 0, pal)
    return c


def ammo_crate():
    pal = keyed({"o": "ink", "G": "o2", "g": "o1", "t": "o0", "Y": "y2", "M": "m3"})
    s = [
        "oooooooooooooo",
        "oGGGGGGGGGGGGo",
        "oggggggggggggo",
        "ooooooooooooo.",
        "oGGGGGGGGGGGGo",
        "oGGYYGGGGGGGGo",
        "oGGYYGGGGGGMGo",
        "oggggggggggggo",
        "otttttttttttto",
        "oooooooooooooo",
    ]
    c = Canvas(14, 10)
    c.blit(s, 0, 0, pal)
    return c


def spotting_scope():
    pal = keyed({"o": "ink", "G": "m3", "g": "m2", "x": "m1", "L": "l1", "H": "m4"})
    s = [
        "..oooooooo.",
        ".oHHHHHHGLo",
        "ooGGGGGGgLo",
        "..oogggooo.",
        "....oxo....",
        "....oxo....",
        "...ox.xo...",
        "..ox...xo..",
        ".ox.....xo.",
        ".oo.....oo.",
    ]
    c = Canvas(11, 10)
    c.blit(s, 0, 0, pal)
    return c


def water_bottle():
    pal = keyed({"o": "ink", "B": "n3", "b": "n2", "W": "p2"})
    s = [".oo.", "oWWo", ".oo.", "oBBo", "oBbo", "oWbo", "oBbo", "oBbo", "oooo"]
    c = Canvas(4, 9)
    c.blit(s, 0, 0, pal)
    return c


STAFF_PAL = keyed({
    "o": "ink", "C": "g2", "c": "g1", "S": "s2", "s": "s1", "T": "k2", "t": "k1",
    "P": "n2", "p": "n1", "B": "d1", "R": "r2", "r": "r1", "W": "p2", "w": "p1",
    "K": "k2", "k": "k1", "G": "w2", "g": "w1", "Y": "p2",
})

# kneeling spotter peering into the spotting scope (faces right)
SPOTTER = [
    "........oooo...",
    ".......oCCCCo..",
    "......oCCCCCCoo",
    "......occcooooo",
    "......oSSSSo...",
    "......oSSSoo...",
    ".......oSSso...",
    ".....ooTTTo....",
    "....oTTTTTTooo.",
    "....oTTTtTTSSo.",
    "....otTTTttoo..",
    "...oPPPPPPo....",
    "...oPPPPPPPPo..",
    "...oPPpppPPPPo.",
    "..oBBo...oBBBo.",
    "..oooo...ooooo.",
]

# coach with a clipboard (faces right)
COACH = [
    "...oooo.....",
    "..oRRRRo....",
    "..oRRRRRoo..",
    "..oSSSSoo...",
    "..oSSoSo....",
    "...oSSSo....",
    "..oWWWWWo...",
    ".oWWWWWWWo..",
    ".oWWwWWoGGo.",
    ".oWwWWWoGYGo",
    ".oWwWWWSGYGo",
    ".oSoWWWooGGo",
    "..oKKKKKo...",
    "..oKKoKKo...",
    "..oKkoKko...",
    "..oSSoSSo...",
    "..oSSoSSo...",
    "..oSsoSso...",
    "..oSSoSSo...",
    "..oWWoWWo...",
    ".oBBBoBBBo..",
    ".oooooooo...",
]


def staff_frames(rows, bob_rows):
    """2-frame idle: frame 2 nods the top `bob_rows` rows down by a pixel."""
    w, h = max(len(r) for r in rows), len(rows)
    a = Canvas(w, h)
    a.blit(rows, 0, 0, STAFF_PAL)
    b = Canvas(w, h)
    b.blit(rows[bob_rows:], 0, bob_rows, STAFF_PAL)
    b.blit(rows[:bob_rows], 0, 1, STAFF_PAL)
    return [a, b]


def firing_deck(w=130, h=12):
    c = Canvas(w, h)
    c.rect(0, 0, w, h, P["w2"])
    c.hline(0, w - 1, 0, P["w3"])
    for y in (4, 8):
        c.hline(0, w - 1, y, P["w1"])
    R = rng(11)
    for row in range(3):
        x = R.randint(5, 30)
        while x < w:
            c.vline(x, row * 4 + 1, row * 4 + 3, P["w1"])
            x += R.randint(18, 34)
        for _ in range(w // 10):
            c.set(R.randint(0, w - 1), row * 4 + R.randint(1, 3), P["w3"])
    c.hline(0, w - 1, h - 1, P["w0"])
    c.hline(0, w - 1, h - 2, P["w1"])
    # legs
    out = Canvas(w, h + 4)
    out.paste(c, 0, 0)
    for lx in range(4, w - 4, 30):
        out.rect(lx, h, 3, 4, P["w0"])
    out.outline(INK)
    return out


# ---------------------------------------------------------------- background

VIEW_W, VIEW_H = 640, 200
HORIZON = 118


def sky():
    c = Canvas(VIEW_W, HORIZON + 4)
    stops = [(0, P["sky0"]), (40, P["sky1"]), (85, P["sky2"]), (HORIZON, P["sky3"])]
    for y in range(c.h):
        for k in range(len(stops) - 1):
            y0, c0 = stops[k]
            y1, c1 = stops[k + 1]
            if y0 <= y <= y1:
                t = (y - y0) / max(1, (y1 - y0))
                # only dither in the band near the boundary for clean bands
                band = max(0.0, (t - 0.55) / 0.45)
                for x in range(VIEW_W):
                    c.set(x, y, c1 if dither(x, y, band) else c0)
                break
        else:
            for x in range(VIEW_W):
                c.set(x, y, stops[-1][1])
    return c


def cloud(seed, w, h):
    R = rng(seed)
    c = Canvas(w, h)
    base = h - 3
    blobs = []
    x = 6
    while x < w - 6:
        r = R.uniform(h * 0.25, h * 0.48)
        blobs.append((x, base - r * 0.7, r))
        x += R.uniform(r * 0.8, r * 1.4)
    for (bx, by, r) in blobs:
        c.disc(bx, by, r, P["cloud2"])
    for (bx, by, r) in blobs:
        c.disc(bx - 0.5, by - 1, r - 1, P["cloud1"])
    for (bx, by, r) in blobs:
        c.disc(bx - 1.5, by - 2, r - 2.5, P["cloud"])
    # flat bottom
    for y in range(base + 1, h):
        for x in range(w):
            c.set(x, y, CLEAR)
    for x in range(w):
        if c.get(x, base)[3]:
            c.set(x, base, P["cloud2"])
    return c


def ridge(seed, w, h, amp, rough, cols, snow=None):
    R = rng(seed)
    pts = []
    # midpoint displacement
    n = 64
    vals = [0.0] * (n + 1)
    vals[0], vals[n] = R.random(), R.random()
    step, scale = n, 1.0
    while step > 1:
        half = step // 2
        for i in range(half, n, step):
            vals[i] = (vals[i - half] + vals[i + half]) / 2 + R.uniform(-scale, scale) * 0.5
        step = half
        scale *= rough
    lo, hi = min(vals), max(vals)
    c = Canvas(w, h)
    heights = []
    for x in range(w):
        f = x / (w - 1) * n
        i = min(n - 1, int(f))
        t = f - i
        v = (vals[i] * (1 - t) + vals[i + 1] * t - lo) / (hi - lo + 1e-9)
        heights.append(int(h - 1 - v * amp))
    for x in range(w):
        top = heights[x]
        # sun from the left: faces that slope down to the right are lit
        slope = heights[min(w - 1, x + 3)] - heights[max(0, x - 3)]
        lit = slope > 1
        for y in range(top, h):
            depth = (y - top) / max(1, h - top)
            col = cols[2] if (lit and depth < 0.55) else cols[1]
            if lit and 0.45 <= depth < 0.55 and dither(x, y, 0.5):
                col = cols[1]
            if y == top:
                col = cols[2]
            c.set(x, y, col)
        if snow and h - top > amp * 0.75:
            for y in range(top, min(h, top + 2)):
                c.set(x, y, snow)
    return c


def treeline(w, h):
    R = rng(5)
    c = Canvas(w, h)
    x = -4
    while x < w + 4:
        r = R.uniform(4, 8)
        cy = h - r * 0.8 - R.uniform(0, 3)
        c.disc(x, cy, r, P["tree0"])
        x += R.uniform(r * 0.7, r * 1.2)
    # highlight pass
    R = rng(5)
    x = -4
    while x < w + 4:
        r = R.uniform(4, 8)
        cy = h - r * 0.8 - R.uniform(0, 3)
        for yy in range(int(cy - r), int(cy)):
            for xx in range(int(x - r), int(x + r)):
                if (xx + 0.5 - (x - 1)) ** 2 + (yy + 0.5 - (cy - 1)) ** 2 <= (r - 2) ** 2 and c.get(xx, yy)[3]:
                    c.set(xx, yy, P["tree1"] if not dither(xx, yy, 0.25) else P["tree0"])
        for yy in range(int(cy - r), int(cy - r * 0.3)):
            for xx in range(int(x - r), int(x)):
                if (xx + 0.5 - (x - 2)) ** 2 + (yy + 0.5 - (cy - 2.5)) ** 2 <= (r - 3.5) ** 2 and c.get(xx, yy)[3]:
                    c.set(xx, yy, P["tree2"])
        x += R.uniform(r * 0.7, r * 1.2)
    for xx in range(w):
        c.set(xx, h - 1, P["tree0"])
    return c


def ground():
    """Mowed-stripe field in perspective from horizon to bottom of view."""
    h = VIEW_H - HORIZON
    c = Canvas(VIEW_W, h)
    # perspective stripes: stripe boundaries closer together near horizon
    y = 0.0
    k = 0
    bounds = []
    while y < h:
        bounds.append(int(y))
        y += 2 + (y / h) ** 1.3 * 16
        k += 1
    bounds.append(h)
    R = rng(21)
    for i in range(len(bounds) - 1):
        col = P["g2"] if i % 2 == 0 else P["g3"]
        for yy in range(bounds[i], bounds[i + 1]):
            for x in range(VIEW_W):
                c.set(x, yy, col)
        # soft edge dither between stripes
        yy = bounds[i + 1]
        if yy < h:
            other = P["g3"] if i % 2 == 0 else P["g2"]
            for x in range(VIEW_W):
                if dither(x, yy, 0.5):
                    c.set(x, yy, col)
    # haze near horizon
    for yy in range(0, 6):
        for x in range(VIEW_W):
            if dither(x, yy, 1 - yy / 6):
                c.set(x, yy, P["g1"] if yy > 2 else P["tree2"])
    # grass flecks
    for _ in range(900):
        x, yy = R.randint(0, VIEW_W - 1), R.randint(6, h - 1)
        dep = yy / h
        if R.random() < dep:
            c.set(x, yy, P["g4"] if R.random() < 0.5 else P["g1"])
            if dep > 0.5 and R.random() < 0.5:
                c.set(x, yy - 1, P["g4"])
    return c


def berm(w, h):
    """Dirt backstop berm along the horizon behind the targets."""
    c = Canvas(w, h)
    for x in range(w):
        edge = 2 + int(1.5 * math.sin(x * 0.09) + 1.0 * math.sin(x * 0.23 + 1))
        if x < 10:
            edge = max(edge, h - int(x * h / 10))
        if x > w - 10:
            edge = max(edge, h - int((w - x) * h / 10))
        for y in range(edge, h):
            if y == edge:
                col = P["g2"]
            elif y == edge + 1:
                col = P["g1"] if dither(x, y, 0.5) else P["d3"]
            else:
                col = P["d2"] if y < h - 2 else P["d1"]
                if dither(x, y, 0.15):
                    col = P["d3"]
            c.set(x, y, col)
    return c


def grass_strip(frame):
    """Foreground tuft strip, 2-frame sway, tileable 64px."""
    w, h = 64, 10
    c = Canvas(w, h)
    R = rng(33)
    for i in range(22):
        x = R.randint(0, w - 1)
        hgt = R.randint(3, 9)
        lean = (1 if frame else 0) * (1 if R.random() < 0.7 else 0)
        col = [P["g1"], P["g2"], P["g3"]][R.randint(0, 2)]
        for j in range(hgt):
            yy = h - 1 - j
            xx = x + (lean if j > hgt * 0.6 else 0)
            c.set(xx % w, yy, col)
            if j == hgt - 1:
                c.set(xx % w, yy, P["g4"])
    for x in range(w):
        c.set(x, h - 1, P["g1"])
    return c


# ---------------------------------------------------------------- desert range (act 2)

def desert_sky():
    c = Canvas(VIEW_W, HORIZON + 4)
    stops = [(0, P["ds0"]), (45, P["ds1"]), (90, P["ds2"]), (HORIZON, P["ds3"])]
    for y in range(c.h):
        for k in range(len(stops) - 1):
            y0, c0 = stops[k]
            y1, c1 = stops[k + 1]
            if y0 <= y <= y1:
                band = max(0.0, ((y - y0) / max(1, y1 - y0) - 0.55) / 0.45)
                for x in range(VIEW_W):
                    c.set(x, y, c1 if dither(x, y, band) else c0)
                break
        else:
            for x in range(VIEW_W):
                c.set(x, y, stops[-1][1])
    return c


def _mesa_heights(seed, w, h, low, high):
    """Flat-topped buttes with steep sides: plateaus joined by cliffs."""
    R = rng(seed)
    hs = []
    cur = R.randint(low, high)
    while len(hs) < w:
        target = R.choice([R.randint(low, high), R.randint(0, low // 2 + 1)])
        # cliff toward the next plateau
        while cur != target and len(hs) < w:
            step = R.choice([2, 3, 3, 4])
            cur = cur + min(step, target - cur) if target > cur else cur - min(step, cur - target)
            hs.append(cur)
        for _ in range(R.randint(14, 70)):
            if len(hs) >= w:
                break
            hs.append(cur)
    return hs


def mesas(w=VIEW_W, h=46):
    """Two layers: hazy far mesas behind, banded red-rock buttes in front."""
    c = Canvas(w, h)
    far = _mesa_heights(12, w, h, 18, 40)
    near = _mesa_heights(31, w, h, 8, 26)
    for x in range(w):
        top = h - far[x]
        for y in range(top, h):
            col = P["hz1"]
            if y == top:
                col = P["hz2"]
            elif (y - top) % 6 == 5 and dither(x, y, 0.5):
                col = P["hz0"]
            c.set(x, y, col)
    for x in range(w):
        if near[x] <= 0:
            continue
        top = h - near[x]
        lit = x > 0 and near[x - 1] < near[x]  # left-facing cliff catches the sun
        for y in range(top, h):
            depth = y - top
            col = P["rk2"]
            if depth % 5 == 3:
                col = P["rk1"]  # rock strata
            if depth == 0:
                col = P["rk4"]
            elif depth == 1:
                col = P["rk3"]
            if lit and depth > 0:
                col = P["rk3"]
            if y > h - 4 and dither(x, y, 0.5):
                col = P["rk1"]
            c.set(x, y, col)
    return c


def _saguaro(c, x, base, hgt, cols):
    """Little saguaro cactus: trunk + one or two arms."""
    for y in range(base - hgt, base):
        c.set(x, y, cols[1])
        c.set(x + 1, y, cols[0])
    c.set(x, base - hgt, cols[2])
    if hgt >= 7:
        ay = base - hgt // 2
        c.set(x - 1, ay, cols[1])
        c.set(x - 2, ay, cols[1])
        c.set(x - 2, ay - 1, cols[1])
        c.set(x - 2, ay - 2, cols[2])
        if hgt >= 9:
            by = base - hgt // 2 - 2
            c.set(x + 2, by, cols[0])
            c.set(x + 3, by, cols[0])
            c.set(x + 3, by - 1, cols[1])
            c.set(x + 3, by - 2, cols[2])


def desert_scrub(w=VIEW_W, h=14):
    """Horizon line of scrub bushes and small saguaros (replaces the treeline)."""
    R = rng(44)
    c = Canvas(w, h)
    x = 0
    while x < w:
        if R.random() < 0.28:
            _saguaro(c, x, h - 1, R.randint(6, 11), [P["cg0"], P["cg1"], P["cg2"]])
            x += R.randint(8, 18)
        else:
            r = R.uniform(1.5, 3.2)
            c.disc(x, h - 1 - r * 0.6, r, P["cg0"] if R.random() < 0.5 else P["k1"])
            c.set(x - 1, int(h - 2 - r), P["cg1"])
            x += R.randint(4, 10)
    for xx in range(w):
        c.set(xx, h - 1, P["sd1"])
    return c


def desert_ground():
    """Sand flat with raked stripes, pebbles and dry grass tufts."""
    h = VIEW_H - HORIZON
    c = Canvas(VIEW_W, h)
    y = 0.0
    bounds = []
    while y < h:
        bounds.append(int(y))
        y += 2 + (y / h) ** 1.3 * 16
    bounds.append(h)
    for i in range(len(bounds) - 1):
        col = P["sd2"] if i % 2 == 0 else P["sd3"]
        for yy in range(bounds[i], bounds[i + 1]):
            for x in range(VIEW_W):
                c.set(x, yy, col)
    for yy in range(0, 6):  # heat haze near the horizon
        for x in range(VIEW_W):
            if dither(x, yy, 1 - yy / 6):
                c.set(x, yy, P["sd1"] if yy > 2 else P["hz1"])
    R = rng(52)
    for _ in range(700):
        x, yy = R.randint(0, VIEW_W - 1), R.randint(6, h - 1)
        dep = yy / h
        if R.random() < dep:
            r = R.random()
            if r < 0.45:
                c.set(x, yy, P["sd4"])
            elif r < 0.8:
                c.set(x, yy, P["sd1"])
            else:  # pebble
                c.set(x, yy, P["rk1"])
                if dep > 0.5:
                    c.set(x + 1, yy, P["sd0"])
    return c


def desert_berm(w, h):
    c = Canvas(w, h)
    for x in range(w):
        edge = 2 + int(1.5 * math.sin(x * 0.09) + 1.0 * math.sin(x * 0.23 + 1))
        if x < 10:
            edge = max(edge, h - int(x * h / 10))
        if x > w - 10:
            edge = max(edge, h - int((w - x) * h / 10))
        for y in range(edge, h):
            col = P["rk3"] if y == edge else (P["rk2"] if y < h - 2 else P["rk1"])
            if y > edge and dither(x, y, 0.15):
                col = P["sd1"]
            c.set(x, y, col)
    return c


def desert_strip(frame):
    """Foreground dry grass + stones, 2-frame sway, tileable 64px."""
    w, h = 64, 10
    c = Canvas(w, h)
    R = rng(61)
    for i in range(16):
        x = R.randint(0, w - 1)
        hgt = R.randint(2, 7)
        lean = (1 if frame else 0) * (1 if R.random() < 0.7 else 0)
        col = [P["k1"], P["k2"], P["sd1"]][R.randint(0, 2)]
        for j in range(hgt):
            xx = x + (lean if j > hgt * 0.6 else 0)
            c.set(xx % w, h - 1 - j, col if j < hgt - 1 else P["k3"])
    for i in range(5):
        x = R.randint(2, w - 4)
        c.set(x, h - 2, P["rk1"])
        c.set(x + 1, h - 2, P["rk2"])
        c.set(x, h - 3, P["rk3"])
    for x in range(w):
        c.set(x, h - 1, P["sd1"])
    return c


def big_saguaro():
    """Foreground hero cactus beside the firing point."""
    c = Canvas(18, 34)
    cols = [P["cg0"], P["cg1"], P["cg2"], P["cg3"]]
    # trunk
    c.rect(7, 2, 4, 32, cols[1])
    c.vline(10, 3, 33, cols[0])
    c.vline(8, 3, 33, cols[2])
    c.rect(7, 1, 4, 1, cols[2])
    # arms
    c.rect(2, 12, 5, 3, cols[1])
    c.rect(2, 5, 3, 8, cols[1])
    c.vline(3, 5, 13, cols[2])
    c.rect(11, 17, 5, 3, cols[1])
    c.rect(13, 9, 3, 9, cols[1])
    c.vline(14, 9, 18, cols[2])
    # spine ribs
    for y in range(4, 33, 3):
        c.set(9, y, cols[3])
    c.outline(INK)
    return c


def tumbleweed():
    """4-frame rolling tumbleweed."""
    frames = []
    R = rng(70)
    pts = [(R.uniform(0, 6.283), R.uniform(1.5, 4.5)) for _ in range(26)]
    for f in range(4):
        c = Canvas(11, 11)
        rot = f * 1.5708 / 2
        for (a, r) in pts:
            x = 5 + math.cos(a + rot) * r
            y = 5 + math.sin(a + rot) * r
            c.set(int(round(x)), int(round(y)), P["k1"] if r > 3 else P["k2"])
        c.disc(5.5, 5.5, 1.8, P["k1"])
        c.outline(P["d0"])
        frames.append(c)
    return frames


# ---------------------------------------------------------------- alpine range (act 3)

def _md_heights(seed, w, amp, rough, n=128):
    R = rng(seed)
    vals = [0.0] * (n + 1)
    vals[0], vals[n] = R.random(), R.random()
    step, scale = n, 1.0
    while step > 1:
        half = step // 2
        for i in range(half, n, step):
            vals[i] = (vals[i - half] + vals[i + half]) / 2 + R.uniform(-scale, scale) * 0.5
        step = half
        scale *= rough
    lo, hi = min(vals), max(vals)
    out = []
    for x in range(w):
        f = x / (w - 1) * n
        i = min(n - 1, int(f))
        t = f - i
        out.append((vals[i] * (1 - t) + vals[i + 1] * t - lo) / (hi - lo + 1e-9) * amp)
    return out


def alpine_peaks(w=VIEW_W, h=80, winter=False):
    """Two ranges of jagged peaks; snow above the snowline, lit faces on the left.
    winter=True buries them almost to the base."""
    c = Canvas(w, h)
    boost = 0.5 if winter else 0.0
    for layer, (seed, amp, rough, rock, rock_lit, snow, snow_shade, snowline) in enumerate([
        (8, 74, 0.68, P["mtn1"], P["mtn2"], P["cloud1"], P["cloud2"], 0.42 + boost),
        (19, 46, 0.62, P["mtn0"], P["mtn1"], P["cloud"], P["cloud2"], 0.30 + boost),
    ]):
        hs = _md_heights(seed, w, amp, rough)
        # Pixel-artist lighting, sun on the left: the climbing (left) face of each peak is
        # lit; past the summit the shadow edge runs diagonally down to the right.
        sm = [sum(hs[max(0, x - 3):x + 4]) / len(hs[max(0, x - 3):x + 4]) for x in range(w)]
        peaks = [x for x in range(1, w - 1) if sm[x] >= sm[x - 1] and sm[x] > sm[x + 1]]
        prev_peak = [-1] * w
        last = -1
        for x in range(w):
            if x in peaks:
                last = x
            prev_peak[x] = last
        for x in range(w):
            top = int(h - 1 - hs[x])
            climbing = sm[min(w - 1, x + 1)] >= sm[max(0, x - 1)]
            p = prev_peak[x]
            for y in range(top, h):
                depth = (y - top) / max(1.0, hs[x])
                elev = h - 1 - y
                if climbing or p < 0:
                    lit = True
                else:
                    lit = (x - p) < (hs[p] - elev) * 0.6  # diagonal shadow edge from the summit
                # snowline wanders smoothly along the range
                in_snow = depth < snowline * (0.85 + 0.15 * math.sin(x * 0.09 + layer * 2.0) + 0.05 * math.sin(x * 0.31))
                if in_snow:
                    col = snow if lit else snow_shade
                    if depth > snowline * 0.6 and dither(x, y, 0.5):
                        col = rock_lit if lit else rock
                else:
                    col = rock_lit if lit else rock
                c.set(x, y, col)
    return c


def pine_band(w=VIEW_W, h=26):
    """Dense pine forest on the near slopes (replaces the treeline)."""
    R = rng(23)
    c = Canvas(w, h)
    c.rect(0, h - 6, w, 6, P["tree0"])
    x = -4
    while x < w + 4:
        th = R.randint(10, 22)
        base = h - R.randint(2, 6)
        for j in range(th):
            half = int((j / th) * th * 0.32) + 1
            y = base - th + j
            for xx in range(x - half, x + half + 1):
                col = P["tree1"] if xx > x else P["tree2"]
                if xx == x - half or j % 4 == 3:
                    col = P["tree0"]
                c.set(xx, y, col)
        c.set(x, base - th, P["cloud1"])  # a dusting of snow on the tip
        c.vline(x, base, base + 2, P["d1"])
        x += R.randint(3, 7)
    return c


def alpine_ground():
    """Mown meadow with wildflowers."""
    c = ground()
    R = rng(81)
    h = c.h
    flowers = [P["r2"], P["y3"], P["n3"], P["cloud"], P["c2"], P["r3"]]
    for _ in range(420):
        x, y = R.randint(0, VIEW_W - 1), R.randint(8, h - 1)
        if R.random() < y / h:
            col = flowers[R.randint(0, len(flowers) - 1)]
            c.set(x, y, col)
            if y > h * 0.6 and R.random() < 0.5:
                c.set(x + 1, y, col)
    return c


def alpine_berm(w, h):
    c = Canvas(w, h)
    R = rng(91)
    for x in range(w):
        edge = 1 + int(2 * math.sin(x * 0.11) + 1.2 * math.sin(x * 0.29 + 2))
        if x < 10:
            edge = max(edge, h - int(x * h / 10))
        if x > w - 10:
            edge = max(edge, h - int((w - x) * h / 10))
        for y in range(max(0, edge), h):
            col = P["m4"] if y == edge else (P["m3"] if y < h - 3 else P["m2"])
            if y > edge and R.random() < 0.12:
                col = P["m2"]
            c.set(x, y, col)
    return c


def alpine_strip(frame):
    c = grass_strip(frame)
    R = rng(95)
    for i in range(7):
        x = R.randint(1, 62)
        y = R.randint(3, 7)
        c.set(x, y, [P["r2"], P["y3"], P["cloud"], P["n3"]][i % 4])
    return c


def big_pine():
    c = Canvas(28, 54)
    cx = 14
    for tier, (top, bottom, half) in enumerate([(2, 18, 6), (10, 30, 9), (20, 44, 12)]):
        for y in range(top, bottom):
            hw = int((y - top) / (bottom - top) * half) + 1
            for x in range(cx - hw, cx + hw + 1):
                col = P["tree1"] if x >= cx else P["tree2"]
                if (y - top) % 5 == 4:
                    col = P["tree0"]
                c.set(x, y, col)
        for x in range(cx - half + 2, cx - half + 5):  # snow on the branch ends
            c.set(x, bottom - 1, P["cloud1"])
    c.rect(cx - 1, 44, 3, 10, P["w1"])
    c.vline(cx + 1, 44, 53, P["w0"])
    c.set(cx, 1, P["cloud"])
    c.outline(INK)
    return c


# ---------------------------------------------------------------- autumn (act 3, Alpine Ridge)

def autumn_band(w=VIEW_W, h=26):
    """Forest edge in autumn: round orange/red/gold trees mixed with dark pines."""
    R = rng(27)
    c = Canvas(w, h)
    c.rect(0, h - 6, w, 6, P["tree0"])
    x = -4
    while x < w + 4:
        base = h - R.randint(2, 6)
        if R.random() < 0.3:  # an evergreen among the colours
            th = R.randint(12, 22)
            for j in range(th):
                half = int((j / th) * th * 0.3) + 1
                for xx in range(x - half, x + half + 1):
                    c.set(xx, base - th + j, P["tree0"] if xx > x else P["tree1"])
        else:
            r = R.uniform(4.5, 8)
            cy = base - r - 2
            tone = R.choice([("au1", "au2", "au3"), ("au2", "au3", "au4"), ("au0", "au1", "au2")])
            c.disc(x, cy, r, P[tone[0]])
            c.disc(x - 1, cy - 1, r - 1.5, P[tone[1]])
            c.disc(x - 2, cy - 2, max(1.0, r - 4), P[tone[2]])
            c.vline(x, int(cy + r - 1), base + 2, P["d1"])
        x += R.randint(4, 8)
    return c


def autumn_ground():
    """Golden autumn grass in mown stripes, scattered with fallen leaves."""
    h = VIEW_H - HORIZON
    c = ground()
    swap = {P["g2"]: P["am2"], P["g3"]: P["am3"], P["g1"]: P["am1"], P["g4"]: P["au4"], P["tree2"]: P["am1"]}
    for i, col in enumerate(c.px):
        if col in swap:
            c.px[i] = swap[col]
    R = rng(83)
    for _ in range(520):
        x, y = R.randint(0, VIEW_W - 1), R.randint(8, h - 1)
        if R.random() < y / h:
            col = P[R.choice(["au1", "au2", "au3", "au4"])]
            c.set(x, y, col)
            if y > h * 0.55:
                c.set(x + 1, y, col)
    return c


def autumn_strip(frame):
    c = grass_strip(frame)
    swap = {P["g1"]: P["am1"], P["g2"]: P["am2"], P["g3"]: P["am3"], P["g4"]: P["au4"]}
    for i, col in enumerate(c.px):
        if col in swap:
            c.px[i] = swap[col]
    R = rng(97)
    for i in range(8):
        x, y = R.randint(1, 62), R.randint(5, 8)
        c.set(x, y, P[["au1", "au2", "au3"][i % 3]])
    return c


def big_maple():
    """Foreground autumn maple: a round crown of reds and golds."""
    c = Canvas(34, 50)
    R = rng(55)
    for (cx, cy, r) in [(17, 16, 12), (9, 20, 8), (25, 21, 8), (17, 8, 8)]:
        c.disc(cx, cy, r, P["au1"])
    for (cx, cy, r) in [(15, 14, 9), (8, 18, 5), (24, 19, 5), (16, 7, 5)]:
        c.disc(cx, cy, r, P["au2"])
    for _ in range(40):
        x, y = R.randint(4, 29), R.randint(2, 28)
        if c.get(x, y)[3]:
            c.set(x, y, P[R.choice(["au3", "au4"])])
    c.rect(15, 28, 4, 22, P["w1"])
    c.vline(18, 28, 49, P["w0"])
    c.line(16, 32, 10, 25, P["w1"])
    c.line(18, 31, 24, 25, P["w1"])
    c.outline(INK)
    return c


# ---------------------------------------------------------------- winter (act 4, Frostline)

def winter_sky():
    c = Canvas(VIEW_W, HORIZON + 4)
    stops = [(0, P["ws0"]), (40, P["ws1"]), (85, P["ws2"]), (HORIZON, P["ws3"])]
    for y in range(c.h):
        for k in range(len(stops) - 1):
            y0, c0 = stops[k]
            y1, c1 = stops[k + 1]
            if y0 <= y <= y1:
                band = max(0.0, ((y - y0) / max(1, y1 - y0) - 0.55) / 0.45)
                for x in range(VIEW_W):
                    c.set(x, y, c1 if dither(x, y, band) else c0)
                break
        else:
            for x in range(VIEW_W):
                c.set(x, y, stops[-1][1])
    return c


def snowy_pines(w=VIEW_W, h=26):
    """Pine forest under heavy snow: white on the sunlit side of every tier."""
    c = pine_band(w, h)
    R = rng(29)
    for y in range(h):
        for x in range(w):
            col = c.get(x, y)
            if col[3] and col in (P["tree2"], P["tree1"]):
                above = c.get(x, y - 1)
                if above[3] == 0 or R.random() < 0.35:
                    c.set(x, y, P["sn3"] if col == P["tree2"] else P["sn2"])
    for x in range(w):  # snow at the forest floor
        c.set(x, h - 1, P["sn2"])
        c.set(x, h - 2, P["sn1"] if dither(x, h - 2, 0.5) else P["tree0"])
    return c


def snowfield():
    """Snowfield in soft stripes (wind-packed snow), blue shadows, glints."""
    h = VIEW_H - HORIZON
    c = Canvas(VIEW_W, h)
    y = 0.0
    bounds = []
    while y < h:
        bounds.append(int(y))
        y += 2 + (y / h) ** 1.3 * 16
    bounds.append(h)
    for i in range(len(bounds) - 1):
        col = P["sn2"] if i % 2 == 0 else P["sn3"]
        for yy in range(bounds[i], bounds[i + 1]):
            for x in range(VIEW_W):
                c.set(x, yy, col)
    for yy in range(0, 6):
        for x in range(VIEW_W):
            if dither(x, yy, 1 - yy / 6):
                c.set(x, yy, P["sn1"])
    R = rng(64)
    for _ in range(600):
        x, yy = R.randint(0, VIEW_W - 1), R.randint(6, h - 1)
        if R.random() < yy / h:
            r = R.random()
            if r < 0.5:
                c.set(x, yy, P["sn1"])  # little drifts' shadows
                if yy > h * 0.5:
                    c.set(x + 1, yy, P["sn1"])
            elif r < 0.85:
                c.set(x, yy, P["cloud"])  # glints
            else:
                c.set(x, yy, P["sn0"])
    return c


def snow_bank(w, h):
    c = Canvas(w, h)
    for x in range(w):
        edge = 2 + int(1.5 * math.sin(x * 0.07) + 1.0 * math.sin(x * 0.19 + 1))
        if x < 10:
            edge = max(edge, h - int(x * h / 10))
        if x > w - 10:
            edge = max(edge, h - int((w - x) * h / 10))
        for y in range(edge, h):
            c.set(x, y, P["sn3"] if y == edge else (P["sn2"] if y < h - 2 else P["sn1"]))
    return c


def snow_strip(frame):
    """Foreground snow drifts with a few frozen grass tips."""
    w, h = 64, 10
    c = Canvas(w, h)
    R = rng(71)
    for x in range(w):
        top = h - 3 + int(round(1.5 * math.sin(x * 0.2 + frame * 0.4) + math.sin(x * 0.53)))
        for y in range(max(0, top), h):
            c.set(x, y, P["sn3"] if y == top else P["sn2"])
    for i in range(6):
        x = R.randint(1, 62)
        for j in range(R.randint(2, 4)):
            c.set(x + (frame if j > 1 else 0), h - 3 - j, P["am1"])
    return c


def deck_snow(w=130):
    """Snow lying on the firing deck (drawn over the deck in winter)."""
    R = rng(77)
    c = Canvas(w, 4)
    for x in range(w):
        depth = 2 + (1 if math.sin(x * 0.3) + R.uniform(-0.6, 0.6) > 0.4 else 0)
        for y in range(depth):
            c.set(x, y, P["sn3"] if y == 0 else P["sn2"])
        if R.random() < 0.15:
            c.set(x, depth, P["sn1"])
    return c


def big_snow_pine():
    c = big_pine()
    for y in range(c.h):
        for x in range(c.w):
            col = c.get(x, y)
            if col in (P["tree2"],) or (col == P["tree1"] and c.get(x, y - 1) == P["ink"]):
                c.set(x, y, P["sn3"])
            elif col == P["cloud1"]:
                c.set(x, y, P["sn3"])
    return c


ROCK_COL_W = [30, 22, 16, 10]


def rock_column(tier, h=90):
    """Natural rock outcrop raising an uphill target onto a ledge: grassy flat top,
    jagged sides that flare out toward the ground. Cropped to height in-engine (from the top)."""
    top_w = ROCK_COL_W[tier]
    flare = 0.35
    W = int(top_w + h * flare * 2) + 2
    c = Canvas(W, h)
    R = rng(100 + tier)
    cx = W / 2
    jag_l = [R.randint(0, 2) for _ in range(h)]
    jag_r = [R.randint(0, 2) for _ in range(h)]
    for y in range(h):
        half = top_w / 2 + y * flare
        x0 = int(cx - half) + jag_l[y]
        x1 = int(cx + half) - jag_r[y]
        for x in range(x0, x1):
            u = (x - x0) / max(1, x1 - x0)
            col = P["m4"] if u < 0.25 else (P["m3"] if u < 0.7 else P["m2"])
            if (y // 4 + x // 6) % 5 == 0 and u > 0.2:
                col = P["m2"]  # cracks / ledges
            if y > 2 and R.random() < 0.03:
                col = P["g2"]  # a bit of moss
            c.set(x, y, col)
    for y in range(3):  # grassy lip on top
        half = top_w / 2 + y * flare
        for x in range(int(cx - half), int(cx + half)):
            c.set(x, y, P["g3"] if y < 2 else P["g1"])
    c.outline(INK)
    return c


# ---------------------------------------------------------------- UI skin

def panel(fill, light, dark, edge=INK):
    c = Canvas(16, 16)
    c.rect(0, 0, 16, 16, fill)
    c.hline(1, 14, 1, light)
    c.vline(1, 1, 14, light)
    c.hline(1, 14, 14, dark)
    c.vline(14, 1, 14, dark)
    # outline with clipped corners
    c.hline(1, 14, 0, edge)
    c.hline(1, 14, 15, edge)
    c.vline(0, 1, 14, edge)
    c.vline(15, 1, 14, edge)
    c.set(0, 0, CLEAR)
    c.set(15, 0, CLEAR)
    c.set(0, 15, CLEAR)
    c.set(15, 15, CLEAR)
    c.set(1, 1, edge)
    c.set(14, 1, edge)
    c.set(1, 14, edge)
    c.set(14, 14, edge)
    return c


def button(face, light, dark, pressed=False):
    c = Canvas(12, 12)
    top = 1 if pressed else 0
    # drop shadow
    if not pressed:
        c.rect(1, 2, 10, 10, P["ink"])
    c.rect(1, top, 10, 10 if not pressed else 10, face)
    c.hline(2, 9, top + 1, light)
    c.hline(2, 9, top + 8, dark)
    c.hline(1, 10, top, INK)
    c.hline(1, 10, top + 9, INK)
    c.vline(0, top + 1, top + 8, INK)
    c.vline(11, top + 1, top + 8, INK)
    if not pressed:
        c.hline(1, 10, 11, INK)
        c.hline(1, 10, 10, INK)
        c.set(0, 9, INK)
        c.set(11, 9, INK)
        c.rect(1, 10, 10, 1, dark)
        c.hline(1, 10, 11, INK)
    else:
        c.hline(1, 10, 11, INK)
    return c


def bar_frame():
    c = Canvas(8, 8)
    c.rect(1, 1, 6, 6, P["n0"])
    c.hline(1, 6, 0, INK)
    c.hline(1, 6, 7, INK)
    c.vline(0, 1, 6, INK)
    c.vline(7, 1, 6, INK)
    c.hline(1, 6, 1, P["ink"])
    return c


def bar_fill(col, light, dark):
    c = Canvas(4, 6)
    c.rect(0, 0, 4, 6, col)
    c.hline(0, 3, 0, light)
    c.hline(0, 3, 5, dark)
    return c


def slider_grabber(hover=False):
    pal = keyed({"o": "ink", "Y": "y3" if hover else "y2", "y": "y1", "U": "cloud" if hover else "y3"})
    s = [
        "ooooooo",
        "oUYYYyo",
        "oYYYYyo",
        "oYYYYyo",
        "oYYYYyo",
        "oyyyyyo",
        ".oyyyo.",
        "..oyo..",
        "...o...",
    ]
    c = Canvas(7, 9)
    c.blit(s, 0, 0, pal)
    return c


def slider_track():
    c = Canvas(6, 5)
    c.rect(0, 0, 6, 5, INK)
    c.rect(1, 1, 4, 3, P["n0"])
    c.hline(1, 4, 3, P["n1"])
    return c


ICON_PAL = keyed({
    "o": "ink", "G": "$2", "g": "$1", "h": "$0",
    "Y": "y3", "y": "y2", "u": "y1",
    "R": "r2", "r": "r1",
    "W": "cloud", "w": "p1",
    "N": "n3", "n": "n2",
    "M": "m4", "m": "m3", "x": "m2",
    "K": "k2", "k": "k1",
    "B": "w2", "b": "w1",
    "S": "sky2", "s": "sky1",
    "C": "c1",
})

ICONS = {
    "cash": [
        "..........",
        "oooooooooo",
        "oGGGGGGGGo",
        "oGhGGyGhGo",
        "oGGGyYyGGo",
        "oGhGGyGhGo",
        "oGGGGGGGGo",
        "oggggggggo",
        "oooooooooo",
        "..........",
    ],
    "rep": [
        "....oo....",
        "...oYYo...",
        "...oYyo...",
        "oooYYyyooo",
        "oYYYYyyyuo",
        ".oYYyyyuo.",
        "..oYyyuo..",
        ".oYyuoyuo.",
        ".oyuo.ouo.",
        ".ooo...oo.",
    ],
    "aim": [
        "....oo....",
        "..ooRRoo..",
        ".oR.oo.Ro.",
        ".o..oo..o.",
        "oRooRRooRo",
        "oRooRRooRo",
        ".o..oo..o.",
        ".oR.oo.Ro.",
        "..ooRRoo..",
        "....oo....",
    ],
    "handling": [
        "..........",
        "...ooo....",
        "..oMMMo...",
        ".oMxxxMo..",
        "oMxoooxMo.",
        "oMxo.oxMoo",
        "oMxoooxMoM",
        ".oMxxxMo.o",
        "..oMMMo...",
        "...ooo....",
    ],
    "fieldcraft": [
        "..........",
        "....oo....",
        "...oBBo...",
        "...oBbo...",
        "...oBbo...",
        "...oBbo...",
        "...oBbo...",
        "..oKKKko..",
        ".oKKKKkko.",
        ".oooooooo.",
    ],
    "target": [
        "..oooooo..",
        ".oWWWWWWo.",
        "oWooooooWo",
        "oWoWWWWoWo",
        "oWoWRRWoWo",
        "oWoWRRWoWo",
        "oWoWWWWoWo",
        "oWooooooWo",
        ".oWWWWWWo.",
        "..oooooo..",
    ],
    "wind": [
        "..........",
        "......ooo.",
        "oooooooSSo",
        "oSSSSSSSo.",
        "ooooooooo.",
        "..........",
        "ooooooooo.",
        "osssssssso",
        "oooooooSso",
        "......ooo.",
    ],
    "clock": [
        "..oooooo..",
        ".oWWWWWWo.",
        "oWWWoWWWWo",
        "oWWWoWWWWo",
        "oWWWoWWWWo",
        "oWWWoooWWo",
        "oWWWWWWWWo",
        "owwWWWWwwo",
        ".owwwwwwo.",
        "..oooooo..",
    ],
    "bullet": [
        "..........",
        "...oo.....",
        "..oMmo....",
        "..oMmo....",
        "..oYuo....",
        "..oYuo....",
        "..oYuo....",
        "..oYuo....",
        "..oooo....",
        "..........",
    ],
    "scope": [
        "..........",
        "..........",
        "oooooooooo",
        "oSMMMMMmxo",
        "osmmmmmxxo",
        "oooooooooo",
        "...oxxo...",
        "...oooo...",
        "..........",
        "..........",
    ],
    "land": [
        "..o.......",
        "..oRRRo...",
        "..oRRRRRo.",
        "..oRrrrro.",
        "..ooooooo.",
        "..o.......",
        "..o.......",
        "..o.......",
        "oogggggoo.",
        "oooooooooo",
    ],
    "bipod": [
        "..........",
        "oooooooooo",
        "oMMMMMMMMo",
        "oooooooooo",
        "...oxxo...",
        "..oxoox...",
        "..ox..xo..",
        ".ox....xo.",
        ".ox....xo.",
        ".oo....oo.",
    ],
    "lock": [
        "..........",
        "...oooo...",
        "..oxoox...",
        "..ox..xo..",
        ".oooooooo.",
        ".oyyyyyuo.",
        ".oyyooyuo.",
        ".oyyyyyuo.",
        ".ouuuuuuo.",
        ".oooooooo.",
    ],
    "up": [
        "....oo....",
        "...oGGo...",
        "..oGGGgo..",
        ".oGGGGgho.",
        "ooooGgoooo",
        "...oGgo...",
        "...oGgo...",
        "...oGgo...",
        "...ohho...",
        "...oooo...",
    ],
}


TROPHY = [
    "..oooooo..",
    "ooYYYYyuoo",
    "oyoYYYyuoy",
    "oyoYYYyuoy",
    ".ooYYyuoo.",
    "...oYuo...",
    "....oo....",
    "...oyuo...",
    "..oYyyuo..",
    "..oooooo..",
]

MEDAL = [
    ".oRo..oNo.",
    ".oRRooNNo.",
    "..oRooNo..",
    "...oCCo...",
    "..oCDCco..",
    ".oCDCCCco.",
    ".oCCCCcco.",
    "..occcco..",
    "...oooo...",
    "..........",
]

CARTRIDGE = [
    "....oo....",
    "...oTto...",
    "...oTto...",
    "...oBbo...",
    "...oBbo...",
    "...oKko...",
    "...oBbo...",
    "...oBbo...",
    "...oBbo...",
    "...oooo...",
]

# ammo id -> (tip light, tip dark, band light, band dark)
AMMO_COLORS = {
    "match": ("m5", "m4", "n3", "n2"),
    "tracer": ("r2", "r1", "r2", "r1"),
    "heavy": ("m3", "m2", "m2", "m1"),
    "hand": ("y3", "y2", "k2", "k1"),
    "rapid": ("sky2", "sky1", "sky2", "sky1"),
    "gold": ("y3", "y1", "y3", "y2"),
}


def icons():
    out = {}
    for k, rows in ICONS.items():
        c = Canvas(10, 10)
        c.blit(rows, 0, 0, ICON_PAL)
        out[k] = c
    c = Canvas(10, 10)
    c.blit(TROPHY, 0, 0, ICON_PAL)
    out["trophy"] = c
    for i, cols in enumerate([("y3", "y2", "y1"), ("m5", "m4", "m3"), ("c2", "c1", "c0")]):
        pal = dict(ICON_PAL)
        pal.update(keyed({"D": cols[0], "C": cols[1], "c": cols[2]}))
        c = Canvas(10, 10)
        c.blit(MEDAL, 0, 0, pal)
        out["medal_%d" % (i + 1)] = c
    for aid, (t, tt, k, kk) in AMMO_COLORS.items():
        pal = dict(ICON_PAL)
        pal.update(keyed({"T": t, "t": tt, "B": "y2", "b": "y1", "K": k, "k": kk}))
        c = Canvas(10, 10)
        c.blit(CARTRIDGE, 0, 0, pal)
        out["ammo_" + aid] = c
    return out


def away_sign():
    """Little wooden sign with a clock: 'back soon'."""
    c = Canvas(16, 20)
    c.rect(7, 10, 2, 10, P["w1"])
    c.vline(7, 10, 19, P["w2"])
    c.rect(1, 1, 14, 10, P["w2"])
    c.hline(1, 14, 1, P["w3"])
    c.hline(1, 14, 10, P["w1"])
    c.hline(1, 14, 5, P["w1"])
    c.disc(8, 6, 3.6, P["p2"])
    c.vline(7, 4, 6, INK)
    c.hline(7, 9, 6, INK)
    c.outline(INK)
    return c

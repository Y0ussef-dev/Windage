"""Prone sport shooter, facing right. Built from layered parts so frames can offset parts."""
from pix import Canvas, hex_rgba
from palette import keyed

FW, FH = 72, 32
HEADROOM = 4  # empty rows above the head for tall accessories; the rig offsets the sprite back up

PAL = keyed({
    "o": "ink",
    # cap (worn backwards)
    "R": "r2", "r": "r1", "q": "r0",
    # skin
    "S": "s2", "s": "s1", "z": "s0",
    # ear muffs
    "Y": "y2", "y": "y1", "U": "y3",
    # shirt
    "N": "n3", "n": "n2", "b": "n1",
    # pants / boots
    "K": "k3", "k": "k2", "j": "k1", "J": "k0",
    "D": "d2", "d": "d1", "e": "d0",
    # rifle wood
    "W": "w3", "w": "w2", "v": "w1", "V": "w0",
    # metal
    "H": "m4", "h": "m3", "G": "m2", "g": "m1", "x": "m0", "X": "m5",
    # lens
    "L": "l1", "l": "l0",
    # mat
    "A": "o2", "a": "o1", "t": "o0",
})

MAT = [
    "..ooooooooooooooooooooooooooooooooooooooooooooooooo.",
    ".oAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAo",
    ".oaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaao",
    "..ttttttttttttttttttttttttttttttttttttttttttttttttt.",
]

# legs lying flat, boot toes down at left
LEGS = [
    ".ooo........................",
    "oDDDo.......................",
    "oDDdo.oooooooooooooooooooooo",
    "oDdeooJjjjjjjjjjJjjjjjjjjjjj",
    "oddeoKKKKKKKKKKKkKKKKKKKKKKK",
    "odeeokkkkkkkkkkkjkkkkkkkkkkk",
    "oeeeojjjjjjjjjjjjjjjjjjjjjjj",
    ".ooooooooooooooooooooooooooo",
]

# back rises toward the shoulders (propped on elbows)
TORSO = [
    "...........ooooo..",
    "........oooNNNNNo.",
    "......ooNNNNNNNNNo",
    "....ooNNNNNNNNNNNo",
    "...oNNNNNNNNNNNNNo",
    "..oNNNNNNNNNNNNNNo",
    ".onNNNNnNNNNNNNNno",
    "ognNnnnnNNNNNNnnno",
    "ognnnnnnnnnnnnnnno",
    "ognnnbnnnnnnnnnnbo",
    "ogbbbbbbbbbbbbbbbo",
    ".ooooooooooooooooo",
]

# near arm: shoulder -> elbow on mat -> forearm up to grip
ARM = [
    "..oooo....",
    ".oNNNNo...",
    ".onNNno...",
    "..onnno...",
    "..onnnoo..",
    "..obnnno..",
    "...obbbo..",
    "....ooo...",
]
FOREARM = [
    "......oo",
    ".....osz",
    "....osso",
    "...onno.",
    "..onnbo.",
    "..obbo..",
    "..ooo...",
]

HEAD = [
    "....oooooo..",
    "..oorrRRRRo.",
    ".orrRRRRRRRo",
    "oqqrRRRRRRRo",
    "oqqorrrrrrro",
    ".ooooozSSSSo",
    "...oUYYosSSo",
    "...oYyyosSoS",
    "...oYyyoSSSo",
    "....oyoszSo.",
    ".....ooooo..",
]

# rifle: wood stock, black action, scope, barrel, bipod
RIFLE = [
    "............ooooooooooooooo..........",
    "...........oHHHHHHHHHHHHHhoo.........",
    "..........oolhhhhhhhhhhhhhGLo........",
    "...........oggggggggggggggggo........",
    "..............oxo......oxo...........",
    "oooooooooooooogGGGGGGGGGgooooooooooooo",
    "oVWWWWWWWWWWWogHHHHHHHHHHHHHHHHHHHHHHGo",
    "oVwwwwwwwwwwwoGGGGGGGGGGGgggggggggggggo",
    "oVvvvvvvvvvvvvogggggxgggoooooooooooooo.",
    "oVVoooooovvvvVoooooooxoo....oxo........",
    "ooo.....ooVvVo.....oo.......oxo........",
    "..........oVVo.............ox.ox.......",
    "...........oo.............ox...xo......",
    "..........................ox....xo.....",
    ".........................ox......xo....",
    ".........................oo......oo....",
]

BOLT_KNOB = {  # bolt handle positions relative to rifle origin (frame of cycle)
    0: [(20, 8), (20, 9)],
    1: [(20, 7), (21, 6)],
    2: [(17, 7), (18, 6)],
    3: [(20, 7), (21, 6)],
}


ALL_LAYERS = ("body", "rifle", "arms")


def compose(breath=0, recoil=0, bolt=None, hand_on_bolt=False, layers=ALL_LAYERS, pal=None, acc=None, rifle_post=None,
            body_post=None):
    """Draw one frame. `layers` picks which parts to draw (so skins can be stacked in-engine),
    `pal` overrides palette chars, `acc` draws an accessory overlay, `rifle_post` patterns the rifle."""
    P_ = dict(PAL)
    if pal:
        P_.update(pal)
    c = Canvas(FW, FH)
    base_y = 6 + HEADROOM
    lift = 1 if recoil >= 2 else 0
    rx, ry = 27 - recoil, base_y + 1 - lift
    hx, hy = 26 - recoil, base_y - 4 - lift
    ax, ay = 30 - recoil // 2, base_y + 10
    fx, fy = 33 - recoil + (6 if hand_on_bolt else 0), base_y + 9 - (1 if hand_on_bolt else 0)
    if "body" in layers:
        c.blit(MAT, 0, base_y + 18, P_)
        c.blit(LEGS, 1, base_y + 11, P_)
        torso = TORSO if breath == 0 else TORSO[:6] + [TORSO[6]] + TORSO[6:]
        c.blit(torso, 20, base_y + 7 - breath, P_)
        c.blit(HEAD, hx, hy, P_)
    if "rifle" in layers:
        c.blit(RIFLE, rx, ry, P_)
        for (kx, ky) in BOLT_KNOB[bolt if bolt is not None else 0]:
            c.set(rx + kx, ry + ky, P_["H"])
        if rifle_post:
            rifle_post(c, rx, ry, P_)
    if "arms" in layers:
        c.blit(ARM, ax, ay, P_)
        c.blit(FOREARM, fx, fy, P_)
    if body_post and ("body" in layers or "arms" in layers):
        body_post(c, {"torso": (20, base_y + 7 - breath), "arm": (ax, ay)}, P_)
    if acc:
        acc(c, {"head": (hx, hy), "forearm": (fx, fy)})
    return c


# animation -> list of compose() kwargs, shared by every layer so they stay in sync
ANIMS = {
    "idle": [dict(breath=0), dict(breath=0), dict(breath=1), dict(breath=1)],
    "fire": [dict(recoil=3), dict(recoil=2), dict(recoil=1), dict(recoil=0)],
    "bolt": [dict(hand_on_bolt=True, bolt=b) for b in (0, 1, 2, 3, 0)],
}
ANIM_FPS = {"idle": 2.5, "fire": 18, "bolt": 12}


def frames(**kw):
    return {name: [compose(**f, **kw) for f in spec] for name, spec in ANIMS.items()}


# ---------------------------------------------------------------- cosmetics

def _H(h):
    return hex_rgba(h)


OUTFITS = {
    "default": {},
    "club": {"R": "n3", "r": "n2", "q": "n1", "N": "r2", "n": "r1", "b": "r0", "K": "m4", "k": "m3", "j": "m2", "J": "m1"},
    "pro": {"R": "m2", "r": "m1", "q": "m0", "N": "o2", "n": "o1", "b": "o0", "D": "m2", "d": "m1", "e": "m0"},
    "hunter": {"R": "g2", "r": "g1", "q": "g0", "N": "c2", "n": "c1", "b": "c0"},
    "arctic": {"R": "n3", "r": "n2", "q": "n1", "N": "cloud", "n": "cloud1", "b": "cloud2",
               "K": "m5", "k": "m4", "j": "m3", "J": "m2", "D": "m3", "d": "m2", "e": "m1"},
    "sweater": {"N": "g2", "n": "g1", "b": "g0"},
    "snowsuit": {"R": "sky2", "r": "sky1", "q": "sky0", "N": "cloud", "n": "ws3", "b": "ws1",
                 "K": "sky3", "k": "sky2", "j": "sky1", "J": "sky0", "D": "ws1", "d": "ws0", "e": "n1"},
    "soldier": {"R": "m1", "r": "m0", "q": "ink", "N": "r2", "n": "r1", "b": "r0",
                "K": "n2", "k": "n1", "j": "n0", "J": "n0", "D": "m1", "d": "m0", "e": "ink"},
}
OUTFIT_POST = {"sweater": "zigzag", "soldier": "soldier_trim"}

RIFLES = {
    "default": ({}, None),
    "walnut": ({"W": "w2", "w": "w1", "v": "w0", "V": "#3a1e22"}, None),
    "gold": ({"W": "m2", "w": "m1", "v": "m0", "V": "ink", "H": "#fff3b0", "h": "y3", "G": "y2", "g": "y1", "x": "y0"}, None),
    "neon": ({"W": "#ff5ad1", "w": "#d43aa8", "v": "#8f2470", "V": "#5a1448",
              "H": "#c8fbff", "h": "#5ad8f0", "G": "#2a9ad0", "g": "#2a6a9a", "x": "#1e3a5a"}, None),
    "camo": ({"G": "o2", "g": "o1", "x": "o0", "H": "k3", "h": "k2"}, "camo"),
    "candy": ({}, "candy"),
    "gingerbread": ({"W": "d2", "w": "d1", "v": "d0", "V": "ink2"}, "icing"),
    "frosted": ({"W": "sky1", "w": "sky0", "v": "n2", "V": "n1"}, "flakes"),
}


def _resolve(over):
    from palette import P as PP
    return {k: (_H(v) if v.startswith("#") else PP[v]) for k, v in over.items()}


def _camo(c, rx, ry, P_):
    """Blotchy greens/browns over the wooden stock; pattern is anchored to the rifle so it moves with recoil."""
    from palette import P as PP
    wood = {P_["W"], P_["w"], P_["v"], P_["V"]}
    cols = [PP["g1"], PP["g0"], PP["k1"], PP["o2"]]
    for y in range(c.h):
        for x in range(c.w):
            if c.get(x, y) in wood:
                u, v = x - rx, y - ry
                k = ((u * 7 + v * 13) // 5 + (u // 3) * 3 + (v // 2) * 5) % 7
                if k < 4:
                    c.set(x, y, cols[k])


def _candy(c, rx, ry, P_):
    """Candy-cane stock: diagonal red and white stripes over the wood, shading kept."""
    from palette import P as PP
    light = {P_["W"]: 0, P_["w"]: 0, P_["v"]: 1, P_["V"]: 1}
    for y in range(c.h):
        for x in range(c.w):
            k = light.get(c.get(x, y))
            if k is not None:
                red = ((x - rx) - (y - ry)) // 2 % 2 == 0
                c.set(x, y, PP[("r2", "r1")[k] if red else ("cloud", "cloud1")[k]])


def _icing(c, rx, ry, P_):
    """Gingerbread stock: a white icing squiggle along the wood."""
    from palette import P as PP
    wood = {P_["W"], P_["w"], P_["v"], P_["V"]}
    wave = [0, 1, 2, 1]
    for x in range(c.w):
        y = ry + 6 + wave[(x - rx) % 4]
        if c.get(x, y) in wood:
            c.set(x, y, PP["cloud"])


def _flakes(c, rx, ry, P_):
    """Frosted stock: little snowflakes scattered over the ice-blue wood."""
    from palette import P as PP
    wood = {P_["W"], P_["w"], P_["v"], P_["V"]}
    for (dx, dy) in [(3, 7), (7, 8), (11, 7), (2, 9), (9, 9), (12, 10)]:
        x, y = rx + dx, ry + dy
        if c.get(x, y) in wood:
            c.set(x, y, PP["cloud"])


def _soldier_trim(c, pos, P_):
    """Toy-soldier jacket: gold belt and a row of gold buttons."""
    from palette import P as PP
    shirt = {P_["N"], P_["n"], P_["b"]}
    tx, ty = pos["torso"]
    for x in range(tx, tx + 18):
        if c.get(x, ty + 9) in shirt:
            c.set(x, ty + 9, PP["y2"])
    for (dx, dy) in [(15, 4), (15, 6), (14, 8)]:
        if c.get(tx + dx, ty + dy) in shirt:
            c.set(tx + dx, ty + dy, PP["y3"])


def _zigzag(c, pos, P_):
    """Christmas-jumper band knitted across the chest and sleeve: red zigzag on white."""
    from palette import P as PP
    shirt = {P_["N"], P_["n"], P_["b"]}
    tx, ty = pos["torso"]
    for x in range(tx, tx + 18):
        for dy in (6, 7, 8):
            y = ty + dy
            if c.get(x, y) in shirt:
                zig = 6 + (x // 2) % 2 + (1 if (x // 2) % 4 == 2 else 0)
                c.set(x, y, PP["r2"] if dy == zig else PP["cloud"])
    ax, ay = pos["arm"]
    for x in range(ax, ax + 10):
        y = ay + 2
        if c.get(x, y) in shirt:
            c.set(x, y, PP["r2"] if x % 2 else PP["cloud"])


def _recolor_part(c, rows, ox, oy, mapping):
    for j, row in enumerate(rows):
        for i, ch in enumerate(row):
            if ch in mapping:
                c.set(ox + i, oy + j, mapping[ch])


def _acc_sweatband(c, pos):
    from palette import P as PP
    hx, hy = pos["head"]
    for i, col in zip(range(6, 11), ["p2", "r2", "p2", "r2", "p2"]):
        c.set(hx + i, hy + 5, PP[col])


def _acc_headband(c, pos):
    from palette import P as PP
    hx, hy = pos["head"]
    for i in range(6, 11):
        c.set(hx + i, hy + 5, PP["ink"] if i % 2 else PP["cloud"])
    # tails flapping behind the head
    for (dx, dy, col) in [(3, 5, "ink"), (2, 5, "cloud"), (1, 6, "ink"), (0, 6, "cloud"), (-1, 7, "ink")]:
        c.set(hx + dx, hy + dy, PP[col])


def _acc_shades(c, pos):
    from palette import P as PP
    hx, hy = pos["head"]
    for i in (8, 9, 10):
        c.set(hx + i, hy + 7, PP["m0"])
        c.set(hx + i, hy + 6, PP["ink"])
    c.set(hx + 9, hy + 7, PP["m3"])  # glint


def _acc_earmuffs(c, pos):
    from palette import P as PP
    hx, hy = pos["head"]
    _recolor_part(c, HEAD, hx, hy, {"U": PP["cloud"], "Y": PP["y3"], "y": PP["y2"]})
    c.set(hx + 4, hy + 6, PP["cloud"])


def _acc_champcap(c, pos):
    from palette import P as PP
    hx, hy = pos["head"]
    _recolor_part(c, HEAD, hx, hy, {"R": PP["y3"], "r": PP["y2"], "q": PP["y1"]})
    c.set(hx + 7, hy + 2, PP["cloud"])  # little star badge
    c.set(hx + 7, hy + 1, PP["r2"])


def _acc_santa(c, pos):
    """Santa hat over the cap: red cone flopping back, white fur band and pom-pom."""
    from palette import P as PP
    hx, hy = pos["head"]
    _recolor_part(c, HEAD, hx, hy, {"R": PP["r2"], "r": PP["r1"], "q": PP["r1"]})  # red over any outfit's cap
    for i in range(1, 11):  # fur band along the cap's lower edge
        if HEAD[4][i] in "rq":
            c.set(hx + i, hy + 4, PP["cloud"] if i % 3 else PP["cloud1"])
    for (dx, dy, col) in [(4, -1, "ink"), (5, -1, "ink"), (6, -1, "ink"), (3, 0, "ink"),
                          (3, -1, "ink"), (2, -1, "ink"), (1, 0, "ink"), (2, 0, "r1"), (1, 1, "r1"),
                          (0, 1, "ink"), (4, 0, "r2"), (0, 2, "cloud"), (-1, 2, "cloud1"),
                          (0, 3, "cloud1"), (-1, 3, "ink"), (-1, 1, "ink"), (-2, 2, "ink")]:
        c.set(hx + dx, hy + dy, PP[col])


def _acc_antlers(c, pos):
    """Felt reindeer antlers on a headband."""
    from palette import P as PP
    hx, hy = pos["head"]
    for base, side in ((5, -1), (9, 1)):
        for (dx, dy, col) in [(0, 0, "d1"), (0, -1, "d2"), (0, -2, "d2"), (side, -2, "d3"), (0, -3, "d3"),
                              (2 * side, -3, "d3"), (-side, -4, "d3")]:
            c.set(hx + base + dx, hy + dy, PP[col])
    c.set(hx + 7, hy + 0, PP["r2"])  # tiny red bell on the band


def _acc_elfhat(c, pos):
    """Green elf hat over the cap: a long point flopping back with a gold bell."""
    from palette import P as PP
    hx, hy = pos["head"]
    _recolor_part(c, HEAD, hx, hy, {"R": PP["g3"], "r": PP["g2"], "q": PP["g1"]})
    for (dx, dy, col) in [(4, -1, "ink"), (5, -1, "ink"), (6, -1, "ink"), (3, -1, "ink"), (4, 0, "g3"),
                          (2, -2, "ink"), (3, -2, "ink"), (2, -1, "g2"), (1, -2, "ink"), (1, -1, "g2"),
                          (0, -2, "ink"), (0, -1, "g1"), (-1, -1, "ink"), (-1, 0, "y3"), (-2, 0, "ink"),
                          (-1, 1, "y1"), (-2, 1, "ink"), (0, 0, "ink")]:
        c.set(hx + dx, hy + dy, PP[col])


def _acc_scarf(c, pos):
    """Red and white striped knit scarf, tail trailing back over the shoulder."""
    from palette import P as PP
    hx, hy = pos["head"]
    for i, x in enumerate(range(4, 11)):
        c.set(hx + x, hy + 10, PP["r2"] if i % 2 == 0 else PP["cloud"])
        c.set(hx + x, hy + 11, PP["r1"] if i % 2 == 0 else PP["cloud1"])
    for (dx, dy, col) in [(3, 10, "r2"), (2, 11, "cloud"), (1, 11, "r2"), (0, 12, "cloud"), (-1, 12, "r1"),
                          (3, 11, "r1"), (-2, 13, "ink"), (0, 13, "ink")]:
        c.set(hx + dx, hy + dy, PP[col])


def _acc_gloves(c, pos):
    from palette import P as PP
    fx, fy = pos["forearm"]
    _recolor_part(c, FOREARM, fx, fy, {"s": PP["k2"], "z": PP["k1"]})


ACCESSORIES = {
    "sweatband": _acc_sweatband,
    "headband": _acc_headband,
    "shades": _acc_shades,
    "earmuffs": _acc_earmuffs,
    "champcap": _acc_champcap,
    "gloves": _acc_gloves,
    "santa": _acc_santa,
    "antlers": _acc_antlers,
    "elfhat": _acc_elfhat,
    "scarf": _acc_scarf,
}


BODY_POSTS = {"zigzag": _zigzag, "soldier_trim": _soldier_trim}
RIFLE_POSTS = {"camo": _camo, "candy": _candy, "icing": _icing, "flakes": _flakes}


def outfit_frames(oid, layer):
    post = BODY_POSTS.get(OUTFIT_POST.get(oid, ""))
    return frames(layers=(layer,), pal=_resolve(OUTFITS[oid]), body_post=post)


def rifle_frames(rid):
    over, post = RIFLES[rid]
    return frames(layers=("rifle",), pal=_resolve(over), rifle_post=RIFLE_POSTS.get(post))


def acc_frames(aid):
    return frames(layers=(), acc=ACCESSORIES[aid])


# ---------------------------------------------------------------- shop / locker icons
ICON_W, ICON_H = 26, 18
ICON_CROP = {"acc": (20, HEADROOM - 2), "outfit": (16, 9 + HEADROOM), "rifle": (25, 7 + HEADROOM)}  # top-left of the crop per slot


def cosmetic_icon(slot, cid):
    """A close crop of the idle shooter wearing one cosmetic (head, chest or rifle stock)."""
    outfit = cid if slot == "outfit" else "default"
    rifle = cid if slot == "rifle" else "default"
    bp = BODY_POSTS.get(OUTFIT_POST.get(outfit, ""))
    over, post = RIFLES[rifle]
    full = Canvas(FW, FH)
    full.paste(compose(layers=("body",), pal=_resolve(OUTFITS[outfit]), body_post=bp), 0, 0)
    full.paste(compose(layers=("rifle",), pal=_resolve(over), rifle_post=RIFLE_POSTS.get(post)), 0, 0)
    full.paste(compose(layers=("arms",), pal=_resolve(OUTFITS[outfit]), body_post=bp), 0, 0)
    if slot == "acc":
        full.paste(compose(layers=(), acc=ACCESSORIES[cid]), 0, 0)
    ox, oy = ICON_CROP[slot]
    c = Canvas(ICON_W, ICON_H)
    for y in range(ICON_H):
        for x in range(ICON_W):
            c.set(x, y, full.get(ox + x, oy + y))
    return c

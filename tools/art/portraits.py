"""Rival portraits: 16x16 hand-keyed busts on an 18x18 framed backdrop.

Each rival is a list of 16 rows. Shared keys:
  o outline   S skin   s skin shade   d skin dark   e eye   W white
Per-rival keys (H/h hair, A/a hat or accent, C/c/k clothing) come from the rival's palette.
"""
from pix import Canvas
from palette import P, keyed

BASE = {"o": "ink", "S": "s2", "s": "s1", "d": "s0", "e": "ink", "W": "cloud"}

RIVALS = {
    # Dale Pruitt: blaze-orange hunting cap, walrus moustache, red plaid flannel
    "dale": {
        "bg": ("g2", "g3"),
        "pal": {"A": "c1", "a": "c0", "H": "d1", "h": "d0", "C": "r1", "c": "r0", "k": "ink2"},
        "rows": [
            "................",
            ".....oooooo.....",
            "....oAAAAAAo....",
            "...oAAAAAAaAo...",
            "..ooooooooooooo.",
            "...oHSSSSSSHo...",
            "...oSeSSSSeSo...",
            "..osSSSSSSSSso..",
            "...oSSSSdSSSo...",
            "...oSHHHHHHSo...",
            "...osHhSShHso...",
            "....osSSSSso....",
            "...ooCodddoCoo..",
            "..oCkCCoooCkCCo.",
            ".oCkCkCCCCkCkCCo",
            ".oCCkCCCCCCkCCCo",
        ],
    },
    # Rosa Vega: flat-brim sun hat, long dark hair, turquoise neckerchief
    "rosa": {
        "bg": ("sd2", "sd3"),
        "pal": {"A": "k2", "a": "k1", "H": "m1", "h": "m0", "C": "w2", "c": "w1", "k": "ds0", "K": "ds1"},
        "rows": [
            "................",
            "......oooo......",
            ".....oAAAAo.....",
            "....oAAAAAAo....",
            ".ooooaaaaaaoooo.",
            "..oHHSSSSSSHHo..",
            "..oHSeSSSSeSHo..",
            "..oHSSSSSSSSHo..",
            "..oHSSSSdSSSHo..",
            "..oHSSSSSSSSHo..",
            "..oHsSSddSSsHo..",
            "..oHHsSSSSsHHo..",
            "..oHHoKKKKoHHo..",
            ".oCHokKKKKkoHCo.",
            ".oCCcokKKkocCCo.",
            ".oCCCCcookcCCCo.",
        ],
    },
    # Henrik Aas: green knit beanie, big grey beard, heavy wool collar
    "henrik": {
        "bg": ("au2", "au3"),
        "pal": {"A": "cg2", "a": "cg1", "H": "m4", "h": "m3", "C": "w1", "c": "w0", "k": "p1"},
        "rows": [
            "................",
            ".....oooooo.....",
            "....oAaAaAAo....",
            "...oAAaAaAaAo...",
            "...oaaaaaaaao...",
            "...oSSSSSSSSo...",
            "...oSeSSSSeSo...",
            "..osSSSSSSSSso..",
            "...oSSSSdSSSo...",
            "...oHHHSSHHHo...",
            "...oHHHHHHHHo...",
            "...ohHHHHHHho...",
            "..ooohHHHHhooo..",
            ".okkkoohhookkko.",
            ".oCkkCCooCCkkCo.",
            ".oCCCCcCCcCCCCo.",
        ],
    },
    # Ingrid Solheim: knit headband over a blonde braid, red-and-white ski jacket
    "ingrid": {
        "bg": ("sn1", "sn2"),
        "pal": {"A": "r2", "a": "cloud", "H": "y3", "h": "y2", "C": "r1", "c": "r0", "k": "cloud"},
        "rows": [
            "................",
            ".....oooooo.....",
            "....oHHHHHHo....",
            "...oAaAaAaAao...",
            "...oAaAaAaAao...",
            "...oHSSSSSShoo..",
            "...oSeSSSSeSohH.",
            "..osSSSSSSSSsohH",
            "...oSSSSdSSSoohH",
            "...oSSSSSSSSo.oh",
            "...osSSddSSso.oh",
            "....osSSSSso..oH",
            "...oCCodddoCCooo",
            "..oCkkCoooCkkCo.",
            ".oCCkkCCCCCkkCCo",
            ".oCCCCCcCcCCCCCo",
        ],
    },
    # Cal "Clutch" Mercer: slick blond quiff, mirrored shades, navy sponsor jacket with gold trim
    "cal": {
        "bg": ("y1", "y2"),
        "pal": {"H": "y3", "h": "y2", "A": "m1", "a": "sky2", "C": "n2", "c": "n1", "k": "y3"},
        "rows": [
            "................",
            "......ooooooo...",
            ".....oHHHHHHHo..",
            "....oHHhHHHHHo..",
            "...oHhHHHhhHHo..",
            "...ohSSSSSShho..",
            "...oAaAAAAaAAo..",
            "..osAAAAoAAAAso.",
            "...oSSSSdSSSSo..",
            "...oSSSSSSSoSo..",
            "...oSSSSoooSSo..",
            "....osSSSSSso...",
            "...ooCodddoCoo..",
            "..oCCkCoooCkCCo.",
            ".oCCCkCCCCCkCCCo",
            ".oCcCkCCWCCkCcCo",
        ],
    },
}


# ---- the rest of the field: four hand-keyed head shapes, re-dressed per shooter
FIELD_SHAPES = {
    "cap": [
        "................",
        "................",
        ".....oooooo.....",
        "....oAAAAAAo....",
        "...oAAAAAAaAo...",
        "...oooooooooooo.",
        "...oHSSSSSSHo...",
        "...oSeSSSSeSo...",
        "..osSSSSSSSSso..",
        "...oSSSSdSSSo...",
        "...osSSddSSso...",
        "....osSSSSso....",
        "...ooCodddoCoo..",
        "..oCCCCoooCCCCo.",
        ".oCkCCCCCCCCkCCo",
        ".oCCCCCCCCCCCCCo",
    ],
    "short": [
        "................",
        "................",
        ".....oooooo.....",
        "....oHHHHHHo....",
        "...oHHhHHHHHo...",
        "...oHhSSSShHo...",
        "...oHSSSSSSHo...",
        "...oSeSSSSeSo...",
        "..osSSSSSSSSso..",
        "...oSSSSdSSSo...",
        "...osSSddSSso...",
        "....osSSSSso....",
        "...ooCodddoCoo..",
        "..oCkCCoooCCkCo.",
        ".oCCkCCCCCCCkCCo",
        ".oCCCCCCCCCCCCCo",
    ],
    "beanie": [
        "................",
        ".....oooooo.....",
        "....oAaAaAAo....",
        "...oAAaAaAaAo...",
        "...oaaaaaaaao...",
        "...oHSSSSSSHo...",
        "...oSeSSSSeSo...",
        "..osSSSSSSSSso..",
        "...oSSSSdSSSo...",
        "...oSSSSSSSSo...",
        "...osSSddSSso...",
        "....osSSSSso....",
        "...ooCodddoCoo..",
        "..oCCkCoooCkCCo.",
        ".oCCCkCCCCCkCCCo",
        ".oCCCkCCCCCkCCCo",
    ],
    "long": [
        "................",
        "................",
        ".....oooooo.....",
        "....oHHHHHHo....",
        "...oHHHhHHHHo...",
        "..oHHSSSSSShHo..",
        "..oHSeSSSSeSHo..",
        "..oHSSSSSSSSHo..",
        "..oHSSSSdSSSHo..",
        "..oHsSSddSSsHo..",
        "..oHHsSSSSsHHo..",
        "..oHHosSSsoHHo..",
        "..oHHCodddoCHo..",
        ".oCHCCCoooCCHCo.",
        ".oCCkCCCCCCCkCCo",
        ".oCCCCCCCCCCCCCo",
    ],
}
SKINS = [("s2", "s1", "s0"), ("d4", "d3", "d2"), ("w3", "w2", "w1"), ("d3", "d2", "d1")]

## (shape, skin, hair H/h, hat A/a, shirt C/c, trim k, backdrop) for FIELD_NAMES in game.gd, in order
FIELD = [
    ("cap",    2, ("ink2", "ink"), ("n2", "n1"),   ("$1", "$0"),   "cloud", ("m3", "m4")),  # J. Okafor
    ("long",   0, ("y3", "y2"),    ("m3", "m2"),   ("sky1", "sky0"), "cloud", ("sky2", "sky3")),  # M. Lindqvist
    ("beanie", 0, ("c1", "c0"),    ("r1", "r0"),   ("m2", "m1"),   "m4",    ("g2", "g3")),  # T. Brennan
    ("short",  1, ("d1", "d0"),    ("m3", "m2"),   ("au2", "au1"), "y3",    ("k2", "k3")),  # A. Novak
    ("cap",    0, ("w1", "w0"),    ("k2", "k1"),   ("tree1", "tree0"), "k3", ("cg2", "cg3")),  # R. Kowalski
    ("long",   3, ("ink2", "ink"), ("m3", "m2"),   ("r2", "r1"),   "y3",    ("rk3", "rk4")),  # S. Moreau
    ("short",  0, ("ink2", "ink"), ("m3", "m2"),   ("m4", "m3"),   "n2",    ("n3", "sky1")),  # K. Ito
    ("beanie", 1, ("ink2", "ink"), ("y2", "y1"),   ("n2", "n1"),   "y3",    ("hz1", "hz2")),  # L. Haddad
]


def _framed(rows, pal_map, bg_keys):
    assert len(rows) == 16 and all(len(x) == 16 for x in rows)
    c = Canvas(18, 18)
    bg, bg2 = P[bg_keys[0]], P[bg_keys[1]]
    c.rect(0, 0, 18, 18, P["ink"])
    c.rect(1, 1, 16, 16, bg)
    for y in range(1, 9):          # soft light from the top-left
        for x in range(1, 17):
            if x + y < 11:
                c.set(x, y, bg2)
    c.blit(rows, 1, 1, keyed(pal_map))
    return c


def field_portrait(i):
    shape, skin, hair, hat, shirt, trim, bgk = FIELD[i]
    S, s, d = SKINS[skin]
    pal = dict(BASE)
    pal.update({"S": S, "s": s, "d": d, "H": hair[0], "h": hair[1], "A": hat[0], "a": hat[1],
                "C": shirt[0], "c": shirt[1], "k": trim})
    return _framed(FIELD_SHAPES[shape], pal, bgk)


def portrait(rid):
    r = RIVALS[rid]
    rows = r["rows"]
    assert len(rows) == 16 and all(len(x) == 16 for x in rows), rid
    c = Canvas(18, 18)
    bg, bg2 = P[r["bg"][0]], P[r["bg"][1]]
    c.rect(0, 0, 18, 18, P["ink"])
    c.rect(1, 1, 16, 16, bg)
    for y in range(1, 9):          # soft light from the top-left
        for x in range(1, 17):
            if x + y < 11:
                c.set(x, y, bg2)
    pal = dict(BASE)
    pal.update(r["pal"])
    c.blit(rows, 1, 1, keyed(pal))
    return c


# Santa hat drawn over any portrait during the holiday event (16x16 bust coordinates)
SANTA = [
    "......oooo......",
    ".....oRRRRoo....",
    "....oRRRRRRrro..",
    "...oRRRRRRRrrWWo",
    "..oWWWWWWWWWWoWo",
]


def santa(c):
    out = Canvas(c.w, c.h)
    out.paste(c, 0, 0)
    out.blit(SANTA, 1, 1, keyed({"o": "ink", "R": "r2", "r": "r1", "W": "cloud"}))
    return out


def portraits():
    out = {"rival_" + k: portrait(k) for k in RIVALS}
    for i in range(len(FIELD)):
        out["field_%d" % i] = field_portrait(i)
    # you: the shooter from the range (red cap, navy jacket) on a gold "it's you" backdrop
    pal = dict(BASE)
    pal.update({"H": "d1", "h": "d0", "A": "r2", "a": "r1", "C": "n2", "c": "n1", "k": "y3"})
    out["you"] = _framed(FIELD_SHAPES["cap"], pal, ("y2", "y3"))
    for k in list(out):
        out[k + "_xmas"] = santa(out[k])
    return out


if __name__ == "__main__":
    import sys
    out = sys.argv[1]
    ps = list(portraits().values())
    sheet = Canvas(22 * 7, 22 * 2)
    for i, p in enumerate(ps):
        sheet.paste(p, (i % 7) * 22, (i // 7) * 22)
    sheet.scaled(6).save(out)

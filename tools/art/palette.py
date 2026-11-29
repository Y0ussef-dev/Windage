"""Project palette. Hue-shifted ramps: shadows lean purple/blue, highlights lean warm."""
from pix import hex_rgba as H

P = {
    # outline / darks
    "ink": H("#191426"),
    "ink2": H("#2b2440"),
    # sky
    "sky0": H("#3d6fc4"),
    "sky1": H("#5b97e0"),
    "sky2": H("#8cc2f2"),
    "sky3": H("#c3e6fb"),
    "cloud": H("#ffffff"),
    "cloud1": H("#e4eefa"),
    "cloud2": H("#b4c6e6"),
    # far land
    "mtn0": H("#6f88c4"),
    "mtn1": H("#8aa3d6"),
    "mtn2": H("#a9c0e6"),
    "tree0": H("#24464f"),
    "tree1": H("#2f6050"),
    "tree2": H("#3f7f57"),
    # grass
    "g0": H("#2b5038"),
    "g1": H("#3d7240"),
    "g2": H("#5a9a45"),
    "g3": H("#80bd4f"),
    "g4": H("#aed865"),
    # dirt / berm
    "d0": H("#4a2f2c"),
    "d1": H("#6e4637"),
    "d2": H("#9a6a48"),
    "d3": H("#c4965e"),
    "d4": H("#e2be82"),
    # wood
    "w0": H("#5a2e2e"),
    "w1": H("#8c4a35"),
    "w2": H("#b8703f"),
    "w3": H("#dc9c58"),
    # skin
    "s0": H("#9c5a4a"),
    "s1": H("#d4896a"),
    "s2": H("#f2bb92"),
    # red (cap, bullseye)
    "r0": H("#7a2440"),
    "r1": H("#c23a3f"),
    "r2": H("#f0604a"),
    "r3": H("#ff9a72"),
    # navy (shirt, UI)
    "n0": H("#1f2347"),
    "n1": H("#2f3a6e"),
    "n2": H("#43579c"),
    "n3": H("#6a84c8"),
    # khaki
    "k0": H("#5c4a3c"),
    "k1": H("#8f7656"),
    "k2": H("#bba27a"),
    "k3": H("#ddc99c"),
    # steel / gun
    "m0": H("#1e1e2c"),
    "m1": H("#33354a"),
    "m2": H("#4e536c"),
    "m3": H("#7a829c"),
    "m4": H("#b2bccf"),
    "m5": H("#e6eef5"),
    # yellow / brass
    "y0": H("#8a4a26"),
    "y1": H("#d0822e"),
    "y2": H("#f4b84a"),
    "y3": H("#ffe27a"),
    # olive mat
    "o0": H("#3a3a2a"),
    "o1": H("#55553a"),
    "o2": H("#74744c"),
    # paper
    "p0": H("#bdae8f"),
    "p1": H("#e3d8bd"),
    "p2": H("#fbf4e2"),
    # clay orange
    "c0": H("#a8402a"),
    "c1": H("#e8703a"),
    "c2": H("#ffa458"),
    # green money
    "$0": H("#2d7a4a"),
    "$1": H("#4fb25a"),
    "$2": H("#8ee27a"),
    # smoke
    "sm0": H("#8d8ea8"),
    "sm1": H("#bfc2d4"),
    "sm2": H("#e8eaf2"),
    # desert: sand
    "sd0": H("#9c6b43"),
    "sd1": H("#c99358"),
    "sd2": H("#e0b273"),
    "sd3": H("#efcf96"),
    "sd4": H("#fbe7bf"),
    # desert: red rock (shadows lean purple, light leans orange)
    "rk0": H("#4e2433"),
    "rk1": H("#7c3530"),
    "rk2": H("#ad5538"),
    "rk3": H("#d6834e"),
    "rk4": H("#f0b06f"),
    # desert: hazy far mesas
    "hz0": H("#a67a8a"),
    "hz1": H("#c69a97"),
    "hz2": H("#e2bdaa"),
    # desert sky (warm horizon)
    "ds0": H("#4a74c0"),
    "ds1": H("#7ea6d8"),
    "ds2": H("#c2d6e4"),
    "ds3": H("#f6dcbc"),
    # cactus / scrub
    "cg0": H("#284236"),
    "cg1": H("#3f6a43"),
    "cg2": H("#6b9a52"),
    "cg3": H("#9cc46a"),
    # autumn leaves
    "au0": H("#5a2a2a"),
    "au1": H("#9c3f22"),
    "au2": H("#d46a2a"),
    "au3": H("#e8a23c"),
    "au4": H("#f4cf6a"),
    # autumn grass (dry, golden)
    "am0": H("#5e5a2a"),
    "am1": H("#857c34"),
    "am2": H("#ad9e46"),
    "am3": H("#cbb760"),
    # snow (shadows lean blue-violet)
    "sn0": H("#8a98c4"),
    "sn1": H("#b4c2e2"),
    "sn2": H("#dbe5f3"),
    "sn3": H("#f6faff"),
    # winter sky (overcast)
    "ws0": H("#6f84ad"),
    "ws1": H("#9caecc"),
    "ws2": H("#c4d0e2"),
    "ws3": H("#e2e8f1"),
    # lens
    "l0": H("#3a7ab8"),
    "l1": H("#9fe0ff"),
}


def keyed(mapping):
    """Map single chars -> palette colours for blit()."""
    return {k: P[v] for k, v in mapping.items()}

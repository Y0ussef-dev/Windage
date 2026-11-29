"""Game icon: bullseye with a bullet hole dead centre. Exports PNGs + a multi-size Windows .ico."""
import struct
import io
import os
from pix import Canvas, dither, write_png
from palette import P

INK = P["ink"]


def _app_frame(c, top, bot):
    """Rounded-square background with a dithered vertical gradient."""
    n = c.w
    r = 5
    for y in range(n):
        for x in range(n):
            cx = min(max(x, r), n - 1 - r)
            cy = min(max(y, r), n - 1 - r)
            if (x - cx) ** 2 + (y - cy) ** 2 > r * r:
                continue
            c.set(x, y, bot if dither(x, y, y / (n - 1)) else top)


def icon32():
    c = Canvas(32, 32)
    _app_frame(c, P["sky1"], P["n2"])
    c.disc(16, 16, 12, INK)
    c.disc(16, 16, 11, P["p2"])
    c.disc(16, 16, 8, INK)
    c.disc(16, 16, 7, P["ink2"])
    c.disc(16, 16, 5, P["p2"])
    c.disc(16, 16, 4, P["ink2"])
    c.disc(16, 16, 3, P["r1"])
    c.disc(15.6, 15.6, 2.2, P["r2"])
    # bullet hole, dead centre
    c.set(16, 16, INK)
    c.set(15, 16, INK)
    c.set(16, 15, INK)
    c.set(15, 15, P["ink2"])
    c.set(13, 12, P["r3"])  # glint
    for (x, y) in [(9, 9), (23, 10), (24, 22)]:  # stray holes in the paper
        c.set(x, y, INK)
    return c


def icon16():
    """Hand-tuned 16px version (taskbar/title bar) rather than a blurry downscale."""
    c = Canvas(16, 16)
    for y in range(16):
        for x in range(16):
            if (x in (0, 15) and y in (0, 1, 14, 15)) or (y in (0, 15) and x in (0, 1, 14, 15)):
                continue
            c.set(x, y, P["n2"] if dither(x, y, y / 15) else P["sky1"])
    c.disc(8, 8, 6.5, INK)
    c.disc(8, 8, 5.5, P["p2"])
    c.disc(8, 8, 4, INK)
    c.disc(8, 8, 3, P["ink2"])
    c.disc(8, 8, 1.8, P["r2"])
    c.set(8, 8, INK)
    c.set(7, 7, INK)
    return c


def _png_bytes(canvas):
    path = os.path.join(os.path.dirname(__file__), "_tmp_icon.png")
    write_png(path, canvas.w, canvas.h, canvas.px)
    with open(path, "rb") as f:
        data = f.read()
    os.remove(path)
    return data


def write_ico(path, canvases):
    """ICO container holding PNG-compressed images (supported since Windows Vista)."""
    blobs = [_png_bytes(c) for c in canvases]
    header = struct.pack("<HHH", 0, 1, len(blobs))
    offset = 6 + 16 * len(blobs)
    entries = b""
    for c, b in zip(canvases, blobs):
        w = 0 if c.w >= 256 else c.w
        h = 0 if c.h >= 256 else c.h
        entries += struct.pack("<BBBBHHII", w, h, 0, 0, 1, 32, len(b), offset)
        offset += len(b)
    with open(path, "wb") as f:
        f.write(header + entries + b"".join(blobs))


def export(out_dir):
    os.makedirs(out_dir, exist_ok=True)
    big = icon32()
    small = icon16()
    big.save(os.path.join(out_dir, "icon_32.png"))
    big.scaled(8).save(os.path.join(out_dir, "icon.png"))  # 256x256 for Godot/Steam
    # 48px = the 16px art at 3x (stays pixel-crisp; 32->48 would need a blurry 1.5x)
    write_ico(os.path.join(out_dir, "icon.ico"), [small, big, small.scaled(3), big.scaled(2), big.scaled(4), big.scaled(8)])

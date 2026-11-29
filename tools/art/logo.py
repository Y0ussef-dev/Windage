"""Title logo: the game font at 3x with a gold gradient, ink outline and drop shadow,
plus a small crosshair-and-bullseye mark."""
import os
from pix import Canvas
from palette import P
import font

SCALE = 3


def _text_mask(s):
    w = 0
    cols = []
    for ch in s:
        rows = font.G[ch].split("/")
        cols.append((rows, w))
        w += max(len(r) for r in rows) + 1
    m = Canvas(w, 9)
    for rows, x0 in cols:
        for j, row in enumerate(rows):
            for i, p in enumerate(row):
                if p == "#":
                    m.set(x0 + i, j, P["cloud"])
    return m


def logo(text="WINDAGE"):
    mask = _text_mask(text).scaled(SCALE)
    pad = 4
    c = Canvas(mask.w + pad * 2 + 2, mask.h + pad * 2 + 3)
    ramp = [P["y3"], P["y3"], P["y2"], P["y2"], P["y1"]]
    body = Canvas(c.w, c.h)
    for y in range(mask.h):
        for x in range(mask.w):
            if mask.get(x, y)[3]:
                band = min(len(ramp) - 1, int(y / mask.h * len(ramp)))
                col = ramp[band]
                # bright top edge on each stroke
                if y > 0 and not mask.get(x, y - 1)[3]:
                    col = P["cloud"]
                body.set(pad + x, pad + y, col)
    body.outline(P["ink"], diagonal=True)
    # thick drop shadow
    for dy in (1, 2, 3):
        for y in range(c.h):
            for x in range(c.w):
                if body.get(x, y)[3] and not c.get(x, y + dy)[3]:
                    c.set(x, y + dy, P["ink2"])
    c.paste(body, 0, 0)
    return c


def export(out_dir):
    os.makedirs(out_dir, exist_ok=True)
    logo().save(os.path.join(out_dir, "logo.png"))

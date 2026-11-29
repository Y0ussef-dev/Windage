"""Tiny pixel-art toolkit: palette-indexed drawing + dependency-free PNG writer."""
import struct
import zlib
import random


def hex_rgba(h, a=255):
    h = h.lstrip("#")
    return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16), a)


def write_png(path, w, h, px):
    """px: flat list of (r,g,b,a) tuples, len w*h."""
    raw = bytearray()
    for y in range(h):
        raw.append(0)
        for x in range(w):
            raw.extend(px[y * w + x])

    def chunk(tag, data):
        out = struct.pack(">I", len(data)) + tag + data
        return out + struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF)

    data = b"\x89PNG\r\n\x1a\n"
    data += chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 6, 0, 0, 0))
    data += chunk(b"IDAT", zlib.compress(bytes(raw), 9))
    data += chunk(b"IEND", b"")
    with open(path, "wb") as f:
        f.write(data)


CLEAR = (0, 0, 0, 0)


class Canvas:
    def __init__(self, w, h, fill=CLEAR):
        self.w, self.h = w, h
        self.px = [fill] * (w * h)

    def set(self, x, y, c):
        if c is None:
            return
        if 0 <= x < self.w and 0 <= y < self.h:
            self.px[y * self.w + x] = c

    def get(self, x, y):
        if 0 <= x < self.w and 0 <= y < self.h:
            return self.px[y * self.w + x]
        return CLEAR

    def rect(self, x, y, w, h, c):
        for yy in range(y, y + h):
            for xx in range(x, x + w):
                self.set(xx, yy, c)

    def hline(self, x0, x1, y, c):
        for x in range(min(x0, x1), max(x0, x1) + 1):
            self.set(x, y, c)

    def vline(self, x, y0, y1, c):
        for y in range(min(y0, y1), max(y0, y1) + 1):
            self.set(x, y, c)

    def line(self, x0, y0, x1, y1, c):
        dx, dy = abs(x1 - x0), -abs(y1 - y0)
        sx, sy = (1 if x0 < x1 else -1), (1 if y0 < y1 else -1)
        err = dx + dy
        while True:
            self.set(x0, y0, c)
            if x0 == x1 and y0 == y1:
                break
            e2 = 2 * err
            if e2 >= dy:
                err += dy
                x0 += sx
            if e2 <= dx:
                err += dx
                y0 += sy

    def disc(self, cx, cy, r, c):
        """Filled circle centred on pixel-centre (cx,cy can be .5)."""
        for y in range(int(cy - r - 1), int(cy + r + 2)):
            for x in range(int(cx - r - 1), int(cx + r + 2)):
                if (x + 0.5 - cx) ** 2 + (y + 0.5 - cy) ** 2 <= r * r:
                    self.set(x, y, c)

    def blit(self, rows, ox, oy, pal, flip=False):
        """rows: list of strings; '.' and ' ' are transparent."""
        for j, row in enumerate(rows):
            w = len(row)
            for i, ch in enumerate(row):
                if ch in ". ":
                    continue
                x = ox + (w - 1 - i if flip else i)
                self.set(x, oy + j, pal[ch])

    def paste(self, other, ox, oy):
        for y in range(other.h):
            for x in range(other.w):
                c = other.px[y * other.w + x]
                if c[3] > 0:
                    self.set(ox + x, oy + y, c)

    def outline(self, c, diagonal=False):
        """Add 1px outline around all opaque pixels (outside only)."""
        src = list(self.px)
        nb = [(1, 0), (-1, 0), (0, 1), (0, -1)]
        if diagonal:
            nb += [(1, 1), (-1, -1), (1, -1), (-1, 1)]
        for y in range(self.h):
            for x in range(self.w):
                if src[y * self.w + x][3] > 0:
                    continue
                for dx, dy in nb:
                    xx, yy = x + dx, y + dy
                    if 0 <= xx < self.w and 0 <= yy < self.h and src[yy * self.w + xx][3] > 0:
                        self.px[y * self.w + x] = c
                        break

    def save(self, path):
        write_png(path, self.w, self.h, self.px)

    def scaled(self, s, bg=None):
        out = Canvas(self.w * s, self.h * s, bg if bg else CLEAR)
        for y in range(self.h):
            for x in range(self.w):
                c = self.px[y * self.w + x]
                if c[3] == 0:
                    continue
                for yy in range(s):
                    for xx in range(s):
                        out.px[(y * s + yy) * out.w + x * s + xx] = c
        return out


def strip(frames):
    """Pack equal-size canvases horizontally into one sheet."""
    w, h = frames[0].w, frames[0].h
    sheet = Canvas(w * len(frames), h)
    for i, f in enumerate(frames):
        sheet.paste(f, i * w, 0)
    return sheet


BAYER4 = [
    [0, 8, 2, 10],
    [12, 4, 14, 6],
    [3, 11, 1, 9],
    [15, 7, 13, 5],
]


def dither(x, y, t):
    """True if pixel should take the 'next' colour for blend factor t in [0,1]."""
    return BAYER4[y % 4][x % 4] < t * 16


def rng(seed):
    return random.Random(seed)

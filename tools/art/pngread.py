"""Minimal PNG reader (8-bit RGB/RGBA, non-interlaced) -> pix.Canvas. Stdlib only."""
import struct
import zlib
from pix import Canvas


def read_png(path):
    d = open(path, "rb").read()
    i = 8
    w = h = 0
    ct = 6
    idat = b""
    while i < len(d):
        L = struct.unpack(">I", d[i:i + 4])[0]
        t = d[i + 4:i + 8]
        c = d[i + 8:i + 8 + L]
        if t == b"IHDR":
            w, h, _bd, ct = struct.unpack(">IIBB", c[:10])
        elif t == b"IDAT":
            idat += c
        i += 12 + L
    raw = zlib.decompress(idat)
    bpp = 4 if ct == 6 else 3
    stride = w * bpp
    prev = bytearray(stride)
    p = 0
    cv = Canvas(w, h)
    for y in range(h):
        f = raw[p]
        p += 1
        line = bytearray(raw[p:p + stride])
        p += stride
        for x in range(stride):
            a = line[x - bpp] if x >= bpp else 0
            b = prev[x]
            c2 = prev[x - bpp] if x >= bpp else 0
            if f == 1:
                line[x] = (line[x] + a) & 255
            elif f == 2:
                line[x] = (line[x] + b) & 255
            elif f == 3:
                line[x] = (line[x] + (a + b) // 2) & 255
            elif f == 4:
                pa, pb, pc = abs(b - c2), abs(a - c2), abs(a + b - 2 * c2)
                line[x] = (line[x] + (a if pa <= pb and pa <= pc else (b if pb <= pc else c2))) & 255
        for x in range(w):
            o = x * bpp
            cv.px[y * w + x] = (line[o], line[o + 1], line[o + 2], line[o + 3] if bpp == 4 else 255)
        prev = line
    return cv

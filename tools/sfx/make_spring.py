"""Act 1 - Spring, The Backyard: sunny ukulele strum, wooden marimba tune, soft bass,
brush + shaker groove. 104 BPM, G major, 16 bars. Writes assets/music/range_day.wav."""
from music_lib import ks, marimba, bass, kick, brush, shaker, mix, new_buf, finish, R

BPM = 104
E = 60.0 / BPM / 2
BARS = 16
CHORDS = ["G", "C", "G", "D",
          "G", "C", "D", "G",
          "C", "G", "C", "D",
          "G", "C", "D", "G"]
UKE = {"G": [62, 67, 71, 74], "C": [64, 67, 72, 76], "D": [62, 66, 69, 74]}  # strum voicings
ROOT = {"G": 43, "C": 48, "D": 50}
STRUM = [(0, 1, 0.13), (2, 1, 0.09), (3, -1, 0.07), (5, -1, 0.07), (6, 1, 0.09), (7, -1, 0.07)]  # D-DU-UDU
MEL = {
    4: [(71, 2), (74, 2), (79, 2), (78, 1), (76, 1)],
    5: [(76, 3), (74, 1), (72, 4)],
    6: [(74, 2), (78, 2), (76, 2), (74, 2)],
    7: [(71, 4), (67, 2), (None, 2)],
    8: [(72, 2), (76, 2), (79, 4)],
    9: [(78, 2), (76, 2), (74, 4)],
    10: [(72, 2), (74, 2), (76, 2), (72, 2)],
    11: [(74, 6), (None, 2)],
    12: [(79, 2), (78, 2), (76, 2), (74, 2)],
    13: [(76, 2), (79, 2), (76, 2), (72, 2)],
    14: [(74, 2), (76, 2), (78, 2), (81, 2)],
    15: [(79, 6), (None, 2)],
}

loop = BARS * 8 * E
buf = new_buf(loop + 3.0)

for b, ch in enumerate(CHORDS):
    notes = UKE[ch]
    for e, direction, vol in STRUM:
        t = (b * 8 + e) * E + R.uniform(0, 0.006)
        order = notes if direction > 0 else notes[::-1]
        for i, m in enumerate(order):  # a strum rolls across the strings
            mix(buf, ks(m, ring=0.55, bright=0.4, damp=0.994), t + i * 0.011, vol)
    mix(buf, bass(ROOT[ch], 1.0), b * 8 * E, 0.32, cut=3.5 * E)
    mix(buf, bass(ROOT[ch] + 7, 1.0), (b * 8 + 4) * E, 0.24, cut=3.5 * E)

for b, notes in MEL.items():
    t = b * 8 * E
    for m, ln in notes:
        if m is not None:
            mix(buf, marimba(m), t, 0.30)
            mix(buf, marimba(m - 12), t, 0.10)  # a lower bar doubles it for body
        t += ln * E

K, BR, SH = kick(), brush(), shaker()
for b in range(BARS):
    for e in range(8):
        t = (b * 8 + e) * E
        if e in (0, 4):
            mix(buf, K, t)
        if e in (2, 6):
            mix(buf, BR, t)
        if e % 2 == 1:
            mix(buf, SH, t)

finish("range_day", buf, loop, cutoff=5200)

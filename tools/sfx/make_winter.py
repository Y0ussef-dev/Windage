"""Act 4 - Winter, Frostline: fireside felt piano. Gentle broken-chord left hand, a simple
singing right hand, soft brushes. 76 BPM, C major, 16 bars. Writes assets/music/winter.wav."""
from music_lib import felt_piano, brush, shaker, mix, new_buf, finish, R

BPM = 76
E = 60.0 / BPM / 2
CHORDS = ["C", "F", "C", "G",
          "C", "F", "G", "C",
          "F", "C", "F", "G",
          "C", "F", "G", "C"]
BARS = len(CHORDS)
LH = {  # root, fifth, tenth, fifth, octave, fifth, tenth, fifth
    "C": [48, 55, 64, 55, 60, 55, 64, 55],
    "F": [41, 48, 57, 48, 53, 48, 57, 48],
    "G": [43, 50, 59, 50, 55, 50, 59, 50],
}
RH = [
    [(None, 4), (67, 2), (72, 2)],
    [(72, 3), (74, 1), (72, 2), (69, 2)],
    [(67, 6), (64, 2)],
    [(67, 4), (None, 2), (71, 2)],
    [(72, 2), (76, 2), (79, 3), (77, 1)],
    [(76, 2), (74, 2), (72, 4)],
    [(74, 2), (71, 2), (67, 2), (71, 2)],
    [(72, 6), (None, 2)],
    [(77, 3), (76, 1), (74, 2), (72, 2)],
    [(76, 4), (72, 4)],
    [(74, 2), (77, 2), (81, 2), (79, 2)],
    [(79, 4), (74, 4)],
    [(76, 2), (79, 2), (84, 3), (83, 1)],
    [(81, 2), (77, 2), (76, 2), (74, 2)],
    [(74, 2), (76, 2), (74, 2), (71, 2)],
    [(72, 8)],
]

loop = BARS * 8 * E
buf = new_buf(loop + 3.5)

for b, ch in enumerate(CHORDS):
    for e, m in enumerate(LH[ch]):
        t = (b * 8 + e) * E + R.uniform(0, 0.008)
        v = 0.2 if e == 0 else 0.11
        mix(buf, felt_piano(m), t, v, cut=8 * E - e * E + 0.4, release=6.0)  # pedal: ring to bar end

for b, notes in enumerate(RH):
    t = b * 8 * E
    for m, ln in notes:
        if m is not None:
            mix(buf, felt_piano(m), t + R.uniform(0, 0.006), 0.30, cut=ln * E + 0.25, release=7.0)
        t += ln * E

BR, SH = brush(0.045), shaker(0.02)
for b in range(BARS):
    for e in range(8):
        t = (b * 8 + e) * E
        if e in (2, 6):
            mix(buf, BR, t)
        elif e % 2 == 1:
            mix(buf, SH, t)

finish("winter", buf, loop, cutoff=4200)

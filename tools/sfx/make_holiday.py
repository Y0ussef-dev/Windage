"""Holiday Village (December event): a cosy "Jingle Bells" (J. L. Pierpont, 1857, public domain).
Stride felt piano, upright bass, marimba then piano on the tune, soft sleigh bells and brushes.
112 BPM, G major, 32 bars (the tune twice). Writes assets/music/holiday.wav."""
from music_lib import felt_piano, marimba, bass, brush, noise_hit, mix, new_buf, finish, R

BPM = 112
E = 60.0 / BPM / 2
CHORDS = ["G", "G", "G", "G", "C", "G", "A", "D",
          "G", "G", "G", "G", "C", "G", "D", "G"] * 2
ROOT = {"G": 43, "C": 48, "D": 50, "A": 45}
VOICE = {"G": [59, 62, 67], "C": [60, 64, 67], "D": [57, 62, 66], "A": [57, 61, 64]}
B, D5, G4, A4, C5 = 71, 74, 67, 69, 72
TUNE = [  # (midi, eighths) per bar
    [(B, 2), (B, 2), (B, 4)],
    [(B, 2), (B, 2), (B, 4)],
    [(B, 2), (D5, 2), (G4, 3), (A4, 1)],
    [(B, 8)],
    [(C5, 2), (C5, 2), (C5, 3), (C5, 1)],
    [(C5, 2), (B, 2), (B, 2), (B, 1), (B, 1)],
    [(B, 2), (A4, 2), (A4, 2), (B, 2)],
    [(A4, 4), (D5, 4)],
    [(B, 2), (B, 2), (B, 4)],
    [(B, 2), (B, 2), (B, 4)],
    [(B, 2), (D5, 2), (G4, 3), (A4, 1)],
    [(B, 8)],
    [(C5, 2), (C5, 2), (C5, 3), (C5, 1)],
    [(C5, 2), (B, 2), (B, 2), (B, 1), (B, 1)],
    [(D5, 2), (D5, 2), (C5, 2), (A4, 2)],
    [(G4, 8)],
]

BARS = len(CHORDS)
loop = BARS * 8 * E
buf = new_buf(loop + 3.5)

for b, ch in enumerate(CHORDS):
    t = b * 8 * E
    # stride: bass on 1 and 3, soft chord on 2 and 4
    mix(buf, bass(ROOT[ch], 1.0), t, 0.30, cut=3.6 * E)
    mix(buf, bass(ROOT[ch] + 7, 1.0), t + 4 * E, 0.22, cut=3.6 * E)
    for beat in (2, 6):
        for i, m in enumerate(VOICE[ch]):
            mix(buf, felt_piano(m), t + beat * E + i * 0.006 + R.uniform(0, 0.004), 0.08, cut=1.6 * E, release=9.0)

# the tune: marimba the first time round, felt piano (an octave up, softer) the second
for half in (0, 1):
    for i, notes in enumerate(TUNE):
        t = (half * 16 + i) * 8 * E
        for m, ln in notes:
            if half == 0:
                mix(buf, marimba(m), t, 0.30)
                mix(buf, marimba(m - 12), t, 0.10)
            else:
                mix(buf, felt_piano(m + 12), t + R.uniform(0, 0.005), 0.20, cut=ln * E + 0.2, release=8.0)
                mix(buf, felt_piano(m), t, 0.10, cut=ln * E + 0.2, release=8.0)
            t += ln * E

# sleigh bells on the eighths (soft, low-passed), brushes on 2 and 4
bells = [noise_hit(0.09, 0.55, 38, 0.028) for _ in range(3)]
BR = brush(0.05)
for b in range(BARS):
    for e in range(8):
        t = (b * 8 + e) * E
        mix(buf, bells[(b + e) % 3], t + R.uniform(0, 0.004), 1.0 if e % 2 == 0 else 0.6)
        if e in (2, 6):
            mix(buf, BR, t)

finish("holiday", buf, loop, cutoff=4600)

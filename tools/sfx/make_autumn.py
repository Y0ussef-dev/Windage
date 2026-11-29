"""Act 3 - Autumn, Alpine Ridge: a cosy folk waltz. Guitar oom-pah-pah, tremolo mandolin
melody, round bass. 3/4 at 132 BPM, F major, 32 bars (the tune rests for the first 4 of the
second half so the guitar can breathe). Writes assets/music/alpine.wav."""
from music_lib import ks, bass, brush, mix, new_buf, finish, R

BPM = 132
Q = 60.0 / BPM  # quarter note (one beat of the waltz)
PROG = ["F", "Bb", "F", "C",
        "F", "Bb", "C", "F",
        "Bb", "F", "Bb", "C",
        "F", "Bb", "C", "F"]
CHORDS = PROG * 2
BARS = len(CHORDS)
ROOT = {"F": 41, "Bb": 46, "C": 48}
TRIAD = {"F": [57, 60, 65], "Bb": [58, 62, 65], "C": [55, 60, 64]}
# melody in beats (quarters)
TUNE = [
    [(69, 1), (72, 1), (77, 1)],
    [(74, 2), (72, 1)],
    [(69, 2), (65, 1)],
    [(67, 3)],
    [(69, 1), (72, 1), (77, 1)],
    [(79, 2), (77, 1)],
    [(76, 1), (74, 1), (72, 1)],
    [(77, 3)],
    [(74, 1), (77, 1), (74, 1)],
    [(72, 2), (69, 1)],
    [(70, 1), (74, 1), (77, 1)],
    [(76, 3)],
    [(77, 1), (76, 1), (74, 1)],
    [(74, 2), (70, 1)],
    [(72, 1), (76, 1), (79, 1)],
    [(77, 3)],
]
MEL = {b: TUNE[b] for b in range(16)}
for b in range(4, 16):
    MEL[16 + b] = TUNE[b]

loop = BARS * 3 * Q
buf = new_buf(loop + 3.0)

for b, ch in enumerate(CHORDS):
    t = b * 3 * Q
    # oom: low bass string on beat 1 (alternate to the fifth every other bar)
    root = ROOT[ch] + (7 if b % 2 else 0)
    mix(buf, ks(root, ring=1.6, bright=0.25, damp=0.996), t + R.uniform(0, 0.005), 0.42)
    mix(buf, bass(ROOT[ch] - 12 + 12, 1.4), t, 0.18, cut=2.6 * Q)
    # pah-pah: soft chord plucks on beats 2 and 3
    for beat in (1, 2):
        for i, m in enumerate(TRIAD[ch]):
            mix(buf, ks(m, ring=0.7, bright=0.3, damp=0.993), t + beat * Q + i * 0.009 + R.uniform(0, 0.004), 0.13)
    mix(buf, brush(0.05), t + Q)
    mix(buf, brush(0.05), t + 2 * Q)

# mandolin: bright doubled strings; long notes are tremolo-picked (the cosy folk shimmer)
for b, notes in MEL.items():
    t = b * 3 * Q
    for m, beats in notes:
        dur = beats * Q
        if beats >= 2:
            k = 0
            step = Q / 4
            while k * step < dur - 0.02:
                v = 0.15 if k == 0 else 0.09
                mix(buf, ks(m, ring=0.35, bright=0.5, damp=0.995), t + k * step, v)
                mix(buf, ks(m, ring=0.35, bright=0.5, damp=0.995, cents=3), t + k * step + 0.004, v * 0.7)
                k += 1
        else:
            mix(buf, ks(m, ring=0.8, bright=0.5, damp=0.996), t, 0.22)
            mix(buf, ks(m, ring=0.8, bright=0.5, damp=0.996, cents=3), t + 0.004, 0.15)
        t += dur

finish("alpine", buf, loop, cutoff=4800)

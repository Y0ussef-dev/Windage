"""Act 2 - Summer, Red Mesa: a sunny campfire tune. Stdlib only. Run: python make_desert.py

Fingerpicked rhythm guitar, a second guitar on the melody, soft round bass, cajon, brushes
and shaker. Strings use fractional-delay Karplus-Strong so every note is in tune.
92 BPM, D major, 16 bars. Writes assets/music/desert.wav.
"""
import math
import os
import random
import struct
import wave

SR = 44100
TAU = 2 * math.pi
OUT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", "assets", "music"))
R = random.Random(21)

BPM = 92
E = 60.0 / BPM / 2  # eighth note
BARS = 16


def freq(m):
    return 440.0 * 2 ** ((m - 69) / 12)


def ks_pluck(buf, t0, f, vol, ring=1.2, bright=0.3, damp=0.996):
    """Karplus-Strong string with a fractional delay, so every note is in tune.
    Loop delay = N + frac + 0.5 (the averaging filter adds half a sample) = SR / f."""
    D = SR / f - 0.5
    N = int(D)
    fr = D - N
    total = int(ring * SR)
    y = 0.0
    out = []
    for _ in range(N + 2):  # excitation: soft (low-passed) noise burst
        y += bright * (R.uniform(-1, 1) - y)
        out.append(y)
    fade = int(0.08 * SR)
    for k in range(N + 2, total):
        a = 0.5 * (out[k - N] + out[k - N - 1])
        b = 0.5 * (out[k - N - 1] + out[k - N - 2])
        out.append(damp * ((1 - fr) * a + fr * b))
    i0 = int(t0 * SR)
    for k, v in enumerate(out):
        p = i0 + k
        if p >= len(buf):
            break
        env = 1.0 if k < total - fade else (total - k) / fade
        buf[p] += v * vol * env


def bass(buf, t0, dur, f, vol):
    """Round upright-ish bass: sine + a little second harmonic, soft attack, gentle decay."""
    i0 = int(t0 * SR)
    for k in range(int((dur + 0.3) * SR)):
        t = k / SR
        env = min(1.0, t / 0.012) * math.exp(-t * 2.6) * (1.0 if t < dur else math.exp(-(t - dur) * 14))
        v = math.sin(TAU * f * t) + 0.18 * math.sin(TAU * 2 * f * t)
        if i0 + k < len(buf):
            buf[i0 + k] += v * env * vol


def lowpass(s, cutoff):
    a = 1 - math.exp(-TAU * cutoff / SR)
    y = 0.0
    out = []
    for v in s:
        y += a * (v - y)
        out.append(y)
    return out


# ---------------------------------------------------------------- arrangement
CHORDS = ["D", "G", "D", "A",
          "D", "G", "A", "D",
          "G", "D", "G", "A",
          "D", "G", "A", "D"]
VOICING = {  # open-position guitar shapes (MIDI): bass, fifth, inner, top
    "D": [50, 57, 62, 66],
    "G": [43, 50, 55, 59],
    "A": [45, 52, 57, 61],
}
PICK = [0, 2, 3, 2, 1, 2, 3, 2]  # travis picking: bass, inner, top, inner, alt-bass...

# lead guitar, D major pentatonic, enters on the 2nd and 4th phrases (room to breathe)
LEAD = {
    4: [(69, 2), (74, 2), (78, 3), (76, 1)],
    5: [(74, 2), (71, 2), (74, 4)],
    6: [(73, 2), (76, 2), (73, 2), (69, 2)],
    7: [(74, 6), (None, 2)],
    10: [(None, 4), (71, 2), (74, 2)],
    11: [(76, 3), (73, 1), (69, 4)],
    12: [(78, 2), (76, 2), (74, 2), (76, 2)],
    13: [(79, 3), (78, 1), (74, 4)],
    14: [(76, 2), (73, 2), (71, 2), (69, 2)],
    15: [(74, 6), (None, 2)],
}

loop = int(BARS * 8 * E * SR)
buf = [0.0] * (loop + int(2.5 * SR))

# rhythm guitar
for b, ch in enumerate(CHORDS):
    v = VOICING[ch]
    for e in range(8):
        t = (b * 8 + e) * E + R.uniform(0.0, 0.006)  # human timing
        on_beat = e in (0, 4)
        ks_pluck(buf, t, freq(v[PICK[e]]), 0.30 if on_beat else 0.17,
                 ring=1.5 if on_beat else 0.9, bright=0.28, damp=0.995)

# lead guitar: brighter pick, rings a little longer
for b, notes in LEAD.items():
    t = b * 8 * E
    for m, ln in notes:
        if m is not None:
            ks_pluck(buf, t + R.uniform(0.0, 0.004), freq(m), 0.36,
                     ring=ln * E + 0.7, bright=0.5, damp=0.997)
        t += ln * E

# bass: root on beat 1, fifth on beat 3 (one octave under the guitar's bass string)
for b, ch in enumerate(CHORDS):
    root = VOICING[ch][0] - 12
    bass(buf, b * 8 * E, 3.5 * E, freq(root), 0.16)
    bass(buf, (b * 8 + 4) * E, 3.5 * E, freq(root + 7), 0.12)

# percussion: cajon thump on 1 & 3, brush on 2 & 4, light shaker on the off-beats
for b in range(BARS):
    for e in range(8):
        n0 = int((b * 8 + e) * E * SR)
        if e in (0, 4):
            for k in range(int(0.16 * SR)):
                t = k / SR
                if n0 + k < len(buf):
                    buf[n0 + k] += math.sin(TAU * (62 * math.exp(-t * 18) + 50) * t) * math.exp(-t * 17) * 0.18
        if e in (2, 6):
            y = 0.0
            for k in range(int(0.14 * SR)):
                y += 0.18 * (R.uniform(-1, 1) - y)
                if n0 + k < len(buf):
                    buf[n0 + k] += y * math.exp(-k / SR * 22) * 0.07
        if e % 2 == 1:
            y = 0.0
            for k in range(int(0.06 * SR)):
                y += 0.25 * (R.uniform(-1, 1) - y)
                if n0 + k < len(buf):
                    buf[n0 + k] += y * math.exp(-k / SR * 55) * 0.035

# seamless loop: fold the ringing tail back onto the start
mix = buf[:loop]
for i in range(loop, len(buf)):
    mix[i - loop] += buf[i]
mix = lowpass(mix, 5200)

# level: match the other range tracks (~-25 dB RMS), never above -6 dBFS peak
rms = math.sqrt(sum(v * v for v in mix) / len(mix))
g = 10 ** (-25.0 / 20) / max(1e-9, rms)
peak = max(abs(v) for v in mix) * g
if peak > 10 ** (-6 / 20):
    g *= 10 ** (-6 / 20) / peak
with wave.open(os.path.join(OUT, "desert.wav"), "wb") as w:
    w.setnchannels(1)
    w.setsampwidth(2)
    w.setframerate(SR)
    w.writeframes(b"".join(struct.pack("<h", int(max(-1.0, min(1.0, v * g)) * 32767)) for v in mix))
print("desert -> %s  loop %.1fs" % (OUT, loop / SR))

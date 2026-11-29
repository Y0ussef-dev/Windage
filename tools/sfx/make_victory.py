"""Victory jingle (event wins and the ending). Stdlib only. Run: python make_victory.py
Writes assets/music/victory.wav (short, non-looping)."""
import math
import os
import struct
import wave

SR = 44100
EIGHTH = 60.0 / 84 / 2
OUT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", "assets", "music"))
TAU = 2 * math.pi


def freq(m):
    return 440.0 * 2 ** ((m - 69) / 12)


def add_note(buf, t0, dur, f, vol, kind):
    """Additive-sine instruments with natural decays."""
    n0 = int(t0 * SR)
    tail = {"pluck": 1.2, "bass": 0.5, "pad": 0.6}[kind]
    n1 = min(len(buf), int((t0 + dur + tail) * SR))
    for i in range(n0, n1):
        t = (i - n0) / SR
        if kind == "pluck":  # marimba-like: bright attack, warm fast decay
            env = min(1.0, t / 0.004) * math.exp(-t * 4.5)
            v = math.sin(TAU * f * t) + 0.22 * math.sin(TAU * 2 * f * t) * math.exp(-t * 10) \
                + 0.06 * math.sin(TAU * 4.0 * f * t) * math.exp(-t * 25)
        elif kind == "bass":  # round sine bass
            env = min(1.0, t / 0.01) * math.exp(-t * 2.2)
            if t > dur:
                env *= math.exp(-(t - dur) * 12)
            v = math.sin(TAU * f * t) + 0.15 * math.sin(TAU * 2 * f * t)
        else:  # pad: slow swell, slight tremolo
            a = min(1.0, t / 0.35)
            env = a * (1.0 if t < dur else math.exp(-(t - dur) * 6)) * (0.9 + 0.1 * math.sin(TAU * 4.0 * t))
            v = math.sin(TAU * f * t) + 0.08 * math.sin(TAU * 2 * f * t)
        buf[i] += v * env * vol


def play_line(buf, notes, vol, kind, start=0.0):
    t = start
    for m, ln in notes:
        if m is not None:
            add_note(buf, t, ln * EIGHTH, freq(m), vol, kind)
        t += ln * EIGHTH


def lowpass(s, cutoff):
    a = 1 - math.exp(-TAU * cutoff / SR)
    y = 0.0
    out = []
    for v in s:
        y += a * (v - y)
        out.append(y)
    return out


def save(name, buf, peak_db):
    peak = max(1e-6, max(abs(v) for v in buf))
    g = 10 ** (peak_db / 20) / peak
    os.makedirs(OUT, exist_ok=True)
    with wave.open(os.path.join(OUT, name + ".wav"), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(b"".join(struct.pack("<h", int(max(-1.0, min(1.0, v * g)) * 32767)) for v in buf))


FAN = [(60, 1), (64, 1), (67, 1), (72, 3), (None, 1), (71, 1), (72, 6)]
fb = [0.0] * int(3.2 * SR)
play_line(fb, FAN, 0.34, "pluck")
play_line(fb, [(m + 7 if m else None, l) for m, l in FAN], 0.12, "pluck", start=0.02)
for m in (48, 55, 60, 64):
    add_note(fb, 0.0, 1.6, freq(m), 0.07, "pad")
play_line(fb, [(36, 3), (31, 3), (36, 8)], 0.4, "bass")
save("victory", lowpass(fb, 3000), -8.0)
print("victory ->", OUT)

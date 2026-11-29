"""Trailer score for Windage. 100 BPM, every section lines up with scripts/trailer.gd's cut list.
Soft sine-based timbres. Run: python make_trailer_music.py"""
import math
import os
import random
import struct
import wave

SR = 44100
BEAT = 0.6           # 100 BPM
BAR = BEAT * 4
LENGTH = 45.0
TAU = 2 * math.pi
R = random.Random(11)
OUT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", "assets", "music"))

# ---- cue sheet (seconds) - mirrored in scripts/trailer.gd
T_RISER1 = 3.6       # bullet cam
T_IMPACT1 = 6.0      # logo slam
T_GROOVE = 8.4       # montage starts
T_BUILD = 27.0       # rapid cuts
T_DROP = 30.6        # silence: "ALL THE WAY TO"
T_BOOM2 = 31.2       # "THE WORLD CHAMPIONSHIP"
T_RISER2 = 32.4      # final bullet cam
T_IMPACT2 = 34.8     # WORLD CHAMPION
T_END = 38.4         # end card
CARD_HITS = [8.4, 12.6, 16.2, 19.2, 23.4]

buf = [0.0] * int(LENGTH * SR)


def freq(m):
    return 440.0 * 2 ** ((m - 69) / 12)


def add(i, v):
    if 0 <= i < len(buf):
        buf[i] += v


def note(t0, dur, m, vol, kind):
    f = freq(m)
    n0 = int(t0 * SR)
    tail = {"pluck": 1.0, "bass": 0.4, "pad": 1.5, "bell": 2.0}[kind]
    for i in range(n0, min(len(buf), int((t0 + dur + tail) * SR))):
        t = (i - n0) / SR
        if kind == "pluck":
            env = min(1.0, t / 0.004) * math.exp(-t * 5.0)
            v = math.sin(TAU * f * t) + 0.2 * math.sin(TAU * 2 * f * t) * math.exp(-t * 10)
        elif kind == "bell":  # soft fanfare bell
            env = min(1.0, t / 0.005) * math.exp(-t * 2.2)
            v = math.sin(TAU * f * t) + 0.3 * math.sin(TAU * 3 * f * t) * math.exp(-t * 6)
        elif kind == "bass":
            env = min(1.0, t / 0.01) * math.exp(-t * 3.0) * (1.0 if t < dur else math.exp(-(t - dur) * 14))
            v = math.sin(TAU * f * t) + 0.12 * math.sin(TAU * 2 * f * t)
        else:  # pad
            a = min(1.0, t / 0.5)
            env = a * (1.0 if t < dur else math.exp(-(t - dur) * 3.0)) * (0.92 + 0.08 * math.sin(TAU * 3 * t))
            v = math.sin(TAU * f * t) + 0.06 * math.sin(TAU * 2 * f * t)
        add(i, v * env * vol)


def chord(t0, dur, notes, vol):
    for m in notes:
        note(t0, dur, m, vol, "pad")


def kick(t0, vol=0.55):
    n0 = int(t0 * SR)
    for i in range(int(0.25 * SR)):
        t = i / SR
        f = 80 * math.exp(-t * 18) + 40
        add(n0 + i, math.sin(TAU * f * t) * math.exp(-t * 11) * vol)


def soft_noise(t0, dur, vol, cutoff, attack=0.001, decay=30.0, swell=False):
    a = 1 - math.exp(-TAU * cutoff / SR)
    y = 0.0
    n0 = int(t0 * SR)
    n = int(dur * SR)
    for i in range(n):
        y += a * (R.uniform(-1, 1) - y)
        t = i / SR
        env = (t / dur) ** 2 if swell else min(1.0, t / attack) * math.exp(-t * decay)
        add(n0 + i, y * env * vol)


def clap(t0):
    soft_noise(t0, 0.12, 0.35, 1800, decay=35)


def boom(t0, vol=1.0):
    """Trailer impact: deep sine drop + dark noise thud."""
    n0 = int(t0 * SR)
    for i in range(int(1.6 * SR)):
        t = i / SR
        f = 60 * math.exp(-t * 3) + 32
        add(n0 + i, math.sin(TAU * f * t) * math.exp(-t * 2.2) * 0.9 * vol)
    soft_noise(t0, 0.6, 0.5 * vol, 600, decay=7)


def riser(t0, dur, vol=0.45):
    soft_noise(t0, dur, vol, 900, swell=True)
    n0 = int(t0 * SR)
    ph = 0.0
    for i in range(int(dur * SR)):
        t = i / SR
        f = 110 * 2 ** (t / dur * 1.5)
        ph += TAU * f / SR
        add(n0 + i, math.sin(ph) * (t / dur) ** 1.5 * 0.18 * vol / 0.45)


def heartbeat(t0, t1, vol=0.35):
    t = t0
    while t < t1:
        kick(t, vol)
        kick(t + 0.22, vol * 0.6)
        t += 1.2


CHORDS = {"C": [48, 52, 55], "Am": [45, 48, 52], "F": [41, 45, 48], "G": [43, 47, 50]}
ROOT = {"C": 36, "Am": 33, "F": 29, "G": 31}
PROG = ["C", "Am", "F", "G"]
MOTIF = [(64, 2), (67, 2), (72, 3), (71, 1), (69, 2), (67, 2), (64, 4),
         (65, 2), (64, 2), (62, 2), (60, 2), (62, 3), (64, 1), (67, 4)]  # in eighths


def groove(t0, t1, intense=False):
    bar = 0
    t = t0
    while t < t1 - 0.01:
        ch = PROG[bar % 4]
        chord(t, BAR - 0.05, [m + 12 for m in CHORDS[ch]], 0.035)
        for b in range(4):
            bt = t + b * BEAT
            if bt >= t1:
                break
            if b in (0, 2):
                kick(bt)
            if b in (1, 3):
                clap(bt)
            note(bt, BEAT * 0.9, ROOT[ch] + (0 if b % 2 == 0 else 7), 0.36, "bass")
            for s in range(4 if intense else 2):
                soft_noise(bt + s * BEAT / (4 if intense else 2), 0.05, 0.06, 3000, decay=60)
        bar += 1
        t += BAR


def motif(t0, t1, octave=0, vol=0.26):
    t = t0
    i = 0
    while t < t1 - 0.01:
        m, ln = MOTIF[i % len(MOTIF)]
        note(t, ln * BEAT / 2, m + octave, vol, "pluck")
        t += ln * BEAT / 2
        i += 1


# 0 - 6: cold open
chord(0.0, T_IMPACT1 - 0.2, [57, 60, 64], 0.05)
heartbeat(0.6, T_RISER1, 0.3)
riser(T_RISER1, T_IMPACT1 - T_RISER1)
# 6: logo slam
boom(T_IMPACT1)
chord(T_IMPACT1, T_GROOVE - T_IMPACT1 - 0.3, [48, 55, 60, 64], 0.06)
note(T_IMPACT1, 1.0, 72, 0.25, "bell")
# 8.4 - 30.6: montage groove + motif
groove(T_GROOVE, T_DROP, intense=False)
motif(T_GROOVE + BAR * 2, T_BUILD)
motif(T_BUILD, T_DROP, octave=12, vol=0.18)
motif(T_BUILD, T_DROP, octave=0, vol=0.22)
for i in range(int((T_DROP - T_BUILD) / (BEAT / 4))):
    soft_noise(T_BUILD + i * BEAT / 4, 0.04, 0.05, 3200, decay=70)
riser(T_BUILD + BAR * 0.5, T_DROP - T_BUILD - BAR * 0.5, 0.35)
for t in CARD_HITS:
    boom(t, 0.35)
# 30.6: drop to (almost) silence, then the championship hit
chord(T_DROP, 0.5, [45, 52, 57], 0.03)
boom(T_BOOM2, 0.9)
chord(T_BOOM2, T_IMPACT2 - T_BOOM2, [45, 48, 52, 57], 0.05)
heartbeat(T_RISER2, T_IMPACT2, 0.3)
riser(T_RISER2, T_IMPACT2 - T_RISER2, 0.5)
# 34.8: champion - big hit, fanfare, a last burst of groove
boom(T_IMPACT2, 1.1)
for k, (m, ln) in enumerate([(72, 1), (76, 1), (79, 1), (84, 4)]):
    note(T_IMPACT2 + sum(l for _, l in [(72, 1), (76, 1), (79, 1), (84, 4)][:k]) * BEAT / 2, ln * BEAT / 2, m - 12, 0.3, "bell")
groove(T_IMPACT2, T_END, intense=True)
chord(T_IMPACT2, T_END - T_IMPACT2, [48, 52, 55, 60], 0.04)
# 38.4 - 45: end card
boom(T_END, 0.6)
chord(T_END, LENGTH - T_END - 1.6, [36, 48, 55, 60, 64], 0.06)
motif(T_END + 0.6, T_END + 0.6 + BAR * 1.5, vol=0.2)
note(LENGTH - 2.2, 1.5, 72, 0.22, "bell")

# gentle low-pass + fade-out of the last second, normalise to -3 dBFS
a = 1 - math.exp(-TAU * 3500 / SR)
y = 0.0
for i in range(len(buf)):
    y += a * (buf[i] - y)
    buf[i] = y
fade = int(1.0 * SR)
for i in range(fade):
    buf[len(buf) - fade + i] *= 1 - i / fade
peak = max(abs(v) for v in buf)
g = 10 ** (-3 / 20) / peak
with wave.open(os.path.join(OUT, "trailer.wav"), "wb") as w:
    w.setnchannels(1)
    w.setsampwidth(2)
    w.setframerate(SR)
    w.writeframes(b"".join(struct.pack("<h", int(max(-1, min(1, v * g)) * 32767)) for v in buf))
print("trailer score -> %s (%.1fs)" % (os.path.join(OUT, "trailer.wav"), LENGTH))

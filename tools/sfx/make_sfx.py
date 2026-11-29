"""Sound effects for Windage, tuned for long sessions. Stdlib only. Run: python make_sfx.py

Rules for sounds you hear hundreds of times an hour:
- no square/saw waves and no bright noise: sines and low-passed noise only
- short, soft decays; nothing above ~3 kHz carries much energy
- the most frequent sounds (shot, bolt, hit, cash) are the quietest and come in variants
- the gunshot is heard "through ear muffs": a deep, rounded thump, not a crack
"""
import math
import os
import random
import struct
import wave

SR = 44100
TAU = 2 * math.pi
OUT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", "assets", "sfx"))
os.makedirs(OUT, exist_ok=True)
R = random.Random(42)


def n(sec):
    return int(sec * SR)


def save(name, s, peak_db=-3.0):
    peak = max(1e-6, max(abs(v) for v in s))
    g = 10 ** (peak_db / 20) / peak
    with wave.open(os.path.join(OUT, name + ".wav"), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(b"".join(struct.pack("<h", int(max(-1, min(1, v * g)) * 32767)) for v in s))


def lp(s, cutoff):
    a = 1 - math.exp(-TAU * cutoff / SR)
    y = 0.0
    out = []
    for v in s:
        y += a * (v - y)
        out.append(y)
    return out


def hp(s, cutoff):
    low = lp(s, cutoff)
    return [v - l for v, l in zip(s, low)]


def noise(L):
    return [R.uniform(-1, 1) for _ in range(L)]


def env(L, decay, attack=0.003):
    a = max(1, n(attack))
    return [(i / a if i < a else 1.0) * math.exp(-(i / SR) / decay) for i in range(L)]


def mul(a, b):
    return [x * y for x, y in zip(a, b)]


def mix(*tracks):
    L = max(len(t) for t in tracks)
    return [sum(t[i] for t in tracks if i < len(t)) for i in range(L)]


def at(s, sec):
    return [0.0] * n(sec) + s


def sine(L, f, f_end=None, ph=0.0):
    out = []
    for i in range(L):
        ff = f if f_end is None else f * (f_end / f) ** (i / L)
        ph += TAU * ff / SR
        out.append(math.sin(ph))
    return out


def tone(f, dur, decay, vol=1.0, partials=((1, 1.0),), attack=0.004):
    """Soft bell/pluck: a few sine partials with exponential decay."""
    L = n(dur)
    out = [0.0] * L
    for mult, amp in partials:
        s = sine(L, f * mult)
        e = env(L, decay / mult ** 0.5, attack)
        for i in range(L):
            out[i] += s[i] * e[i] * amp * vol
    return out


# ---------------------------------------------------------------- gunshot (3 variants)
# Heard through ear muffs: a low "thoomp" with a short muffled body and a soft room tail.
for k in range(3):
    L = n(0.7)
    thump = mul(sine(L, 95 + k * 8, 42), env(L, 0.09, 0.002))
    body = mul(lp(lp(noise(L), 700 + k * 80), 900), env(L, 0.06, 0.001))
    tail = mul(lp(lp(noise(L), 260), 300), env(L, 0.22, 0.02))
    snap = mul(lp(noise(n(0.02)), 2200), env(n(0.02), 0.006, 0.0005))  # just a hint of transient
    save("shot_%d" % (k + 1), mix([v * 1.0 for v in thump], [v * 0.9 for v in body], [v * 0.8 for v in tail], [v * 0.15 for v in snap]), -4.0)

# ---------------------------------------------------------------- bolt: soft wooden-metal clack, slide, clack
def clack(f=900, decay=0.012):
    L = n(0.05)
    return mix(mul(lp(lp(noise(L), 900), 1200), env(L, decay, 0.0006)), tone(f * 0.6, 0.05, decay * 1.4, 0.45))


slide = mul(lp(lp(noise(n(0.09)), 700), 900), [0.12] * n(0.09))
save("bolt", mix(clack(820), at(slide, 0.05), at(clack(700, 0.014), 0.15), at(clack(620, 0.016), 0.23)), -9.0)

# ---------------------------------------------------------------- impacts
L = n(0.12)
save("hit_paper", mix(mul(lp(noise(L), 1400), env(L, 0.018, 0.001)), tone(420, 0.12, 0.03, 0.5)), -9.0)
# steel: a warm gong rather than a bright ping
save("ding", tone(660, 1.4, 0.5, 1.0, ((1, 1.0), (2.01, 0.28), (2.76, 0.12))), -8.0)
L = n(0.2)
save("miss", mix(mul(lp(noise(L), 500), env(L, 0.05, 0.002)), mul(sine(L, 80, 45), env(L, 0.06))), -10.0)
# clay: a soft crack and a few small crumbs, all low-passed
L = n(0.32)
crumbs = [0.0] * L
for _ in range(10):
    s = R.randint(n(0.01), n(0.2))
    for i in range(n(0.012)):
        if s + i < L:
            crumbs[s + i] += R.uniform(-1, 1) * (1 - i / n(0.012)) * 0.6
save("shatter", lp(lp(mix(mul(lp(noise(n(0.04)), 1400), env(n(0.04), 0.012, 0.0005)), crumbs, tone(520, 0.1, 0.02, 0.4)), 1300), 1600), -10.0)

# ---------------------------------------------------------------- rewards & UI (sine bells, quiet)
save("cash", mix(tone(1320, 0.18, 0.05, 0.6), at(tone(1760, 0.22, 0.06, 0.5), 0.045)), -16.0)
save("bullseye", mix(*[at(tone(f, 0.5, 0.18, 0.6, ((1, 1.0), (2, 0.15))), i * 0.07) for i, f in enumerate([784, 988, 1175, 1568])]), -10.0)
save("levelup", mix(*[at(tone(f, 0.45, 0.16, 0.6, ((1, 1.0), (2, 0.12))), i * 0.08) for i, f in enumerate([523, 659, 784, 1047])]), -10.0)
save("buy", mix(*[at(tone(f, 0.35, 0.12, 0.6), i * 0.06) for i, f in enumerate([659, 880, 1175])]), -11.0)
save("click", tone(1200, 0.05, 0.012, 0.6), -18.0)


# ---------------------------------------------------------------- target up / down: wooden knocks
def knock():
    L = n(0.09)
    return mix(mul(sine(L, 230, 170), env(L, 0.025, 0.0006)), mul(lp(noise(L), 900), env(L, 0.01, 0.0004)))


save("target_up", mix(knock(), at(knock(), 0.09)), -10.0)
L = n(0.4)
save("target_fall", mix(mul(lp(noise(L), 600), env(L, 0.1, 0.05)), at(knock(), 0.24)), -10.0)

# ---------------------------------------------------------------- weather
# wind ambience loop (6 s, seamless) and gust whoosh
L = n(6.0)
wn = lp(lp(noise(L), 450), 600)
swell = [0.55 + 0.25 * math.sin(TAU * i / L * 2) + 0.2 * math.sin(TAU * i / L * 5 + 1) for i in range(L)]
wind = mul(wn, swell)
xf = n(0.5)
for i in range(xf):
    kf = i / xf
    wind[i] = wind[i] * kf + wind[L - xf + i] * (1 - kf)
save("wind", wind[: L - xf], -6.0)
L = n(1.2)
save("gust", mul(lp(lp(noise(L), 500), 700), [math.sin(math.pi * i / L) ** 2 for i in range(L)]), -8.0)
# rain ambience loop: soft hiss + gentle scattered drops, everything low-passed
L = n(8.0)
rain = [v * 0.5 for v in lp(lp(noise(L), 800), 1000)]
for _ in range(900):
    s = R.randint(0, L - n(0.03))
    f = R.uniform(500, 1200)
    for i in range(n(0.025)):
        rain[s + i] += math.sin(TAU * f * i / SR) * math.exp(-i / SR * 220) * R.uniform(0.05, 0.16)
rain = lp(lp(rain, 1500), 1800)
xf = n(0.6)
for i in range(xf):
    kf = i / xf
    rain[i] = rain[i] * kf + rain[L - xf + i] * (1 - kf)
save("rain", rain[: L - xf], -8.0)
print("sfx ->", OUT)

"""Instrument kit for Windage's range music. Stdlib only.

* Everything is plucked or struck and decays naturally (no sustained pads or vibrato leads).
* Every pitch is exact: Karplus-Strong uses a fractional delay, partials are harmonic.
* finish() folds the tail into a seamless loop and levels each track to ~-25 dB RMS.
"""
import math
import os
import random
import struct
import wave

SR = 44100
TAU = 2 * math.pi
OUT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", "assets", "music"))
R = random.Random(5)


def freq(m):
    return 440.0 * 2 ** ((m - 69) / 12)


def new_buf(seconds):
    return [0.0] * int(seconds * SR)


def mix(buf, sample, t0, vol=1.0, cut=None, release=10.0):
    """Add a rendered note at t0. `cut` (seconds) lets a damper fade it out early."""
    i0 = int(t0 * SR)
    n = len(sample)
    c = n if cut is None else min(n, int(cut * SR))
    lim = len(buf) - i0
    for k in range(min(n, lim)):
        g = vol if k < c else vol * math.exp(-(k - c) / SR * release)
        if k >= c and g < 1e-4:
            break
        buf[i0 + k] += sample[k] * g


# ---------------------------------------------------------------- plucked strings
def ks(m, ring=1.2, bright=0.3, damp=0.996, cents=0.0):
    """Karplus-Strong string (guitar / ukulele / mandolin / harp). Fractional delay = in tune."""
    f = freq(m) * 2 ** (cents / 1200)
    D = SR / f - 0.5
    N = int(D)
    fr = D - N
    total = int(ring * SR)
    y = 0.0
    out = []
    for _ in range(N + 2):
        y += bright * (R.uniform(-1, 1) - y)
        out.append(y)
    for k in range(N + 2, total):
        a = 0.5 * (out[k - N] + out[k - N - 1])
        b = 0.5 * (out[k - N - 1] + out[k - N - 2])
        out.append(damp * ((1 - fr) * a + fr * b))
    fade = int(0.06 * SR)
    for k in range(max(0, total - fade), total):
        out[k] *= (total - k) / fade
    # remove the DC/noise offset of the burst so plucks don't thump
    mean = sum(out[: N + 2]) / (N + 2)
    return [v - mean * math.exp(-k / (0.01 * SR)) for k, v in enumerate(out)]


# ---------------------------------------------------------------- struck (cached per pitch)
_cache = {}


def _osc(buf, f, amp, decay, n):
    """Recursive sine oscillator with exponential decay (cheap, exact pitch)."""
    w = TAU * f / SR
    c2 = 2 * math.cos(w)
    s1, s0 = math.sin(-w), 0.0  # y[-1], y[0]
    d = math.exp(-decay / SR)
    g = amp
    for k in range(n):
        buf[k] += s0 * g
        s1, s0 = s0, c2 * s0 - s1
        g *= d


def felt_piano(m, length=3.2):
    """Soft felt piano: harmonic partials (a touch of string stiffness), highs damped fast,
    two strings ~0.8 cents apart for warmth, a muffled hammer."""
    key = ("pf", m, length)
    if key in _cache:
        return _cache[key]
    n = int(length * SR)
    out = [0.0] * n
    f = freq(m)
    B = 0.00012
    low = max(0.0, (60 - m) / 24.0)  # low notes ring longer and darker
    for k in range(1, 9):
        fk = k * f * math.sqrt(1 + B * k * k)
        if fk > 7000:
            break
        amp = 1.0 / (k ** 1.7)
        dec = 1.4 + 1.1 * k - low * 0.6
        _osc(out, fk, amp * 0.5, dec, n)
        if k <= 2:
            _osc(out, fk * 2 ** (0.8 / 1200), amp * 0.5, dec * 1.05, n)
        else:
            _osc(out, fk, amp * 0.5, dec, n)
    y = 0.0
    for k in range(int(0.025 * SR)):  # hammer felt
        y += 0.05 * (R.uniform(-1, 1) - y)
        out[k] += y * 0.25 * (1 - k / (0.025 * SR))
    att = int(0.004 * SR)
    for k in range(att):
        out[k] *= k / att
    _cache[key] = out
    return out


def marimba(m, length=1.6):
    """Wooden bar: fundamental + its tuned 4th partial (real marimbas are tuned harmonic)."""
    key = ("mb", m, length)
    if key in _cache:
        return _cache[key]
    n = int(length * SR)
    out = [0.0] * n
    f = freq(m)
    _osc(out, f, 1.0, 3.2, n)
    _osc(out, 4 * f, 0.22, 14.0, n)
    _osc(out, 10 * f, 0.03, 40.0, n) if 10 * f < 9000 else None
    att = int(0.003 * SR)
    for k in range(att):
        out[k] *= k / att
    _cache[key] = out
    return out


def bass(m, length=1.2):
    """Round upright-ish bass, soft attack."""
    key = ("bs", m, length)
    if key in _cache:
        return _cache[key]
    n = int(length * SR)
    out = [0.0] * n
    f = freq(m)
    _osc(out, f, 1.0, 2.4, n)
    _osc(out, 2 * f, 0.22, 4.0, n)
    _osc(out, 3 * f, 0.06, 7.0, n)
    att = int(0.015 * SR)
    for k in range(att):
        out[k] *= k / att
    _cache[key] = out
    return out


# ---------------------------------------------------------------- soft percussion
def kick(vol=0.22):
    n = int(0.18 * SR)
    return [math.sin(TAU * (60 * math.exp(-k / SR * 18) + 48) * k / SR) * math.exp(-k / SR * 16) * vol
            for k in range(n)]


def noise_hit(length, smooth, decay, vol):
    out = []
    y = 0.0
    for k in range(int(length * SR)):
        y += smooth * (R.uniform(-1, 1) - y)
        out.append(y * math.exp(-k / SR * decay) * vol)
    return out


def brush(vol=0.07):
    return noise_hit(0.16, 0.18, 20, vol)


def shaker(vol=0.035):
    return noise_hit(0.06, 0.28, 55, vol)


# ---------------------------------------------------------------- mastering
def lowpass(s, cutoff):
    a = 1 - math.exp(-TAU * cutoff / SR)
    y = 0.0
    out = []
    for v in s:
        y += a * (v - y)
        out.append(y)
    return out


def finish(name, buf, loop_seconds, cutoff=5000, rms_db=-25.0, peak_db=-6.0):
    """Fold the ringing tail onto the loop start (seamless), soften, level, write 16-bit WAV."""
    loop = int(loop_seconds * SR)
    out = buf[:loop]
    for i in range(loop, len(buf)):
        out[i - loop] += buf[i]
    out = lowpass(out, cutoff)
    rms = math.sqrt(sum(v * v for v in out) / len(out))
    g = 10 ** (rms_db / 20) / max(1e-9, rms)
    peak = max(abs(v) for v in out) * g
    if peak > 10 ** (peak_db / 20):
        g *= 10 ** (peak_db / 20) / peak
    os.makedirs(OUT, exist_ok=True)
    with wave.open(os.path.join(OUT, name + ".wav"), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(b"".join(struct.pack("<h", int(max(-1.0, min(1.0, v * g)) * 32767)) for v in out))
    print("%s -> loop %.1fs" % (name, loop / SR))

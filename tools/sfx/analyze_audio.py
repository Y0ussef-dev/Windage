"""Measure a WAV: loudness (RMS), peak, spectral centroid, and how much energy sits in
the 2 kHz+ range. Usage: python analyze_audio.py file.wav [file2.wav ...]"""
import cmath
import math
import struct
import sys
import wave


def read(path):
    with wave.open(path) as w:
        sr = w.getframerate()
        n = w.getnframes()
        ch = w.getnchannels()
        raw = w.readframes(n)
    s = struct.unpack("<%dh" % (n * ch), raw)
    # mix down to mono
    return sr, [sum(s[i * ch:(i + 1) * ch]) / (ch * 32768.0) for i in range(n)]


def spectrum(x):
    n = len(x)
    win = [x[i] * (0.5 - 0.5 * math.cos(2 * math.pi * i / (n - 1))) for i in range(n)]
    out = []
    for k in range(n // 2):
        acc = 0j
        step = cmath.exp(-2j * math.pi * k / n)
        w = 1 + 0j
        for v in win:
            acc += v * w
            w *= step
        out.append(abs(acc))
    return out


def analyze(path):
    sr, s = read(path)
    rms = math.sqrt(sum(v * v for v in s) / len(s))
    peak = max(abs(v) for v in s)
    N = 1024
    cents, harsh = [], []
    for wi in range(6):
        start = int(len(s) * (wi + 0.5) / 7)
        mag = spectrum(s[start:start + N])
        p = [m * m for m in mag]
        tot = sum(p) or 1e-12
        freqs = [k * sr / N for k in range(len(p))]
        cents.append(sum(f * e for f, e in zip(freqs, p)) / tot)
        harsh.append(sum(e for f, e in zip(freqs, p) if f >= 2000) / tot)
    print("%-28s RMS %5.1f dBFS  peak %5.1f dBFS  centroid %5.0f Hz  energy>2kHz %4.1f%%" % (
        path.split("\\")[-1], 20 * math.log10(rms + 1e-9), 20 * math.log10(peak + 1e-9),
        sum(cents) / len(cents), 100 * sum(harsh) / len(harsh)))


for p in sys.argv[1:]:
    analyze(p)

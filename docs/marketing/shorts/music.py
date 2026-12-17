# 마선생 숏폼 배경음악: 직접 합성한 잔잔한 곡 (저작권 없음, 외부 음원 없음)
# python3 music.py <out.wav> [seconds]
import sys, wave
import numpy as np

SR = 48000
BPM = 76
BEAT = 60 / BPM
BAR = BEAT * 4
dur = float(sys.argv[2]) if len(sys.argv) > 2 else 26.0
N = int(SR * dur)
rng = np.random.default_rng(7)

def hz(m): return 440 * 2 ** ((m - 69) / 12)

# D장조 진행: Dmaj9 - Bm7 - Gmaj7 - Asus4/A (MIDI)
CHORDS = [
    ([50], [62, 66, 69, 73, 76]),
    ([47], [62, 66, 69, 71, 74]),
    ([43], [62, 66, 67, 71, 74]),
    ([45], [61, 64, 69, 71, 76]),
]
L = np.zeros(N); R = np.zeros(N)

def add(sig, start, pan=0.0, gain=1.0):
    i = int(start * SR)
    if i >= N: return
    sig = sig[: N - i] * gain
    L[i:i + len(sig)] += sig * np.sqrt(0.5 * (1 - pan))
    R[i:i + len(sig)] += sig * np.sqrt(0.5 * (1 + pan))

def pad(freq, length):
    t = np.arange(int(length * SR)) / SR
    s = np.zeros_like(t)
    for d in (-0.0018, 0.0, 0.0021):
        f = freq * (1 + d)
        s += np.sin(2 * np.pi * f * t) + 0.25 * np.sin(4 * np.pi * f * t) + 0.08 * np.sin(6 * np.pi * f * t)
    att, rel = 1.2, 1.4
    env = np.minimum(1, t / att) * np.minimum(1, np.maximum(0, (length - t) / rel))
    return s * env * (1 + 0.08 * np.sin(2 * np.pi * 0.3 * t))

def keys(freq, length=2.2):  # 부드러운 건반 소리
    t = np.arange(int(length * SR)) / SR
    s = np.zeros_like(t)
    for k, a in enumerate([1, 0.45, 0.18, 0.08, 0.03], 1):
        s += a * np.sin(2 * np.pi * freq * k * t * (1 + 0.0004 * k)) * np.exp(-t * (2.2 + 1.3 * k))
    return s * np.minimum(1, t / 0.006)

def bass(freq, length):
    t = np.arange(int(length * SR)) / SR
    return (np.sin(2 * np.pi * freq * t) + 0.15 * np.sin(4 * np.pi * freq * t)) * np.minimum(1, t / 0.05) * np.exp(-t * 0.6)

bars = int(np.ceil(dur / BAR)) + 1
ARP = [0, 2, 1, 3, 4, 3, 1, 2]  # 8분음표 아르페지오
for b in range(bars):
    lows, highs = CHORDS[b % 4]
    t0 = b * BAR
    for j, m in enumerate(highs[:4]):
        add(pad(hz(m - 12), BAR + 1.6), t0, pan=(-.5, .5, -.2, .2)[j], gain=0.09)
    for m in lows:
        add(bass(hz(m), BAR), t0, gain=0.22)
        add(bass(hz(m), BAR / 2), t0 + BAR / 2, gain=0.12)
    if b >= 1:  # 첫 마디는 패드만
        for k, idx in enumerate(ARP):
            if b % 2 == 1 and k == 7: continue
            vel = 0.16 * (1.0 if k % 2 == 0 else 0.72) * (0.92 + 0.16 * rng.random())
            add(keys(hz(highs[idx] + 12)), t0 + k * BEAT / 2 + rng.normal(0, 0.006), pan=0.35 * np.sin(k), gain=vel)

# 리버브: 감쇠하는 노이즈 임펄스와 FFT 컨볼루션
ir_len = int(2.8 * SR)
ti = np.arange(ir_len) / SR
def ir(): return rng.standard_normal(ir_len) * np.exp(-ti * 2.4)
def conv(x, h):
    n = 1 << int(np.ceil(np.log2(len(x) + len(h))))
    return np.fft.irfft(np.fft.rfft(x, n) * np.fft.rfft(h, n), n)[: len(x)]
irL, irR = ir(), ir()
wl, wr = conv(L, irL), conv(R, irR)
wl /= np.max(np.abs(wl)) + 1e-9; wr /= np.max(np.abs(wr)) + 1e-9
dl, dr = L / (np.max(np.abs(L)) + 1e-9), R / (np.max(np.abs(R)) + 1e-9)
outL = 0.72 * dl + 0.38 * wl; outR = 0.72 * dr + 0.38 * wr
t = np.arange(N) / SR
fade = np.minimum(1, t / 1.0) * np.minimum(1, (dur - t) / 2.5)
out = np.stack([outL, outR], 1) * fade[:, None]
out = out / np.max(np.abs(out)) * 0.8
with wave.open(sys.argv[1], 'wb') as w:
    w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR)
    w.writeframes((out * 32767).astype('<i2').tobytes())
print('wrote', sys.argv[1], dur, 's')

# สาหร่าย (Sargassum-like seaweed) — ref: r2-4-coral.jpeg (row 3, 1) · three wavy zig-zag fronds, dark green + yellow-green
import sys
sys.path.insert(0, 'D:/Roblox/food/models')
import reefkit as R

NAME = 'Seaweed'
STUDS = 6.5  # x2 game scale (sea life): real 0.75 m -> 6 x 0.75 / 0.7 modelled
PALETTE = dict(G1='3a9a3a', G2='2a7a2c', Y1='9ac83a', Y2='7aa82a', HD='5a4a2a', LF='b8e070')
GLOW = set()
FRONDS = [(-0.09, 0.02, 0.62, ('G1', 'G2')), (0.0, -0.03, 0.72, ('Y1', 'Y2')), (0.1, 0.03, 0.58, ('G1', 'G2'))]
SEG = 0.06
BONES = [('root', (0, 0, 0), (0, 0, 0.05), None)]
for i, (x, y, h, ks) in enumerate(FRONDS):
    BONES += [(f'f{i}a', (x, y, 0.03), (x, y, h / 3), 'root'), (f'f{i}b', (x, y, h / 3), (x, y, 2 * h / 3), f'f{i}a'),
              (f'f{i}c', (x, y, 2 * h / 3), (x, y, h), f'f{i}b')]
PREVIEW = dict(target=(0, 0, 0.35), ortho=1.0, pitch=15, shots=[('Gust', 10)], loop='Idle')


def build(K):
    K.span(-0.16, 0.12, -0.16, 0.18, 0.0, 0.03, 'HD', 'root')   # holdfast
    for i, (x, y, h, (k1, k2)) in enumerate(FRONDS):
        n = int(h / SEG)
        for s in range(n):
            z0 = 0.03 + s * SEG
            off = 0.025 * (1 if (s // 2 + i) % 2 else -1)     # zig-zag every two steps
            seg = 'abc'[min(2, int(3 * (z0 - 0.03) / h))]
            K.span(y - 0.022, y + 0.022, x + off - 0.024, x + off + 0.024, z0, z0 + SEG, k1 if s % 3 else k2, f'f{i}{seg}')
            if s % 3 == 1:   # little leaf nubs sticking out
                K.span(y - 0.012, y + 0.012, x + off + 0.024, x + off + 0.05, z0 + 0.01, z0 + 0.04, 'LF', f'f{i}{seg}')


def idle(f):
    ph = R.TAU * f / 56
    r = {'root_loc': (0, 0, 0.003 * R.S(ph))}   # holdfast lifts a hair with each pull of the fronds
    for i in range(3):
        for j, s in enumerate('abc'):
            r[f'f{i}{s}'] = (5 * R.S(ph - i * 0.8 - j * 0.7), 4 * R.S(ph * 0.5 + i - j * 0.6), 0)
    return r


def gust(f):
    k = R.EASE(f / 4) * (1 - R.EASE((f - 5) / 20))
    r = idle(f)
    for i in range(3):
        for j, s in enumerate('abc'):
            r[f'f{i}{s}'] = (r[f'f{i}{s}'][0] + (8 + 4 * j) * k * (1 + 0.3 * R.S(f + i)), r[f'f{i}{s}'][1], 0)
    return r


CLIPS = {'Idle': (56, idle), 'Gust': (30, gust)}

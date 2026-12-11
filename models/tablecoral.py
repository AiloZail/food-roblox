# ปะการังโต๊ะ (Acropora table coral) — ref: r2-4-coral.jpeg (top 3) · stout stalk, wide flat yellow plate in stepped rings
import sys
sys.path.insert(0, 'D:/Roblox/food/models')
import reefkit as R

NAME = 'TableCoral'
STUDS = 8.0  # x2 game scale (sea life): real 1.3 m across -> 6 x 1.3 / 1.0 modelled
PALETTE = dict(Y1='f2c840', Y2='e0b02a', Y3='f8dc78', YD='b88a20', ST='c89a30', SD='9a7420')
GLOW = set()
BONES = [('root', (0, 0, 0), (0, 0, 0.1), None), ('stalk', (0, 0, 0), (0, 0, 0.3), 'root'), ('plate', (0, 0, 0.3), (0, 0, 0.42), 'stalk')]
for i in range(6):
    a = R.TAU * i / 6
    BONES.append((f'rim{i}', (0.32 * R.C(a), 0.32 * R.S(a), 0.31), (0.5 * R.C(a), 0.5 * R.S(a), 0.31), 'plate'))
PREVIEW = dict(target=(0, 0, 0.3), ortho=1.4, pitch=30, shots=[('Gust', 12)], loop='Idle')


def build(K):
    # stalk: chunky column + foot + knobbly bark
    K.span(-0.07, 0.07, -0.07, 0.07, 0.0, 0.3, 'ST', 'stalk')
    K.span(-0.11, 0.11, -0.11, 0.11, 0.0, 0.05, 'SD', 'stalk')
    K.span(-0.03, 0.03, 0.07, 0.09, 0.12, 0.2, 'SD', 'stalk')
    K.span(-0.03, 0.03, -0.09, -0.07, 0.16, 0.24, 'SD', 'stalk')
    K.span(0.07, 0.09, -0.03, 0.03, 0.1, 0.18, 'SD', 'stalk')
    K.span(-0.09, -0.07, -0.03, 0.03, 0.18, 0.26, 'SD', 'stalk')
    # plate: inner disc on the plate bone, outer ring split into 6 rim pieces that flex
    R.disc(K, 0.32, 0.29, 0.33, 'Y2', 'plate', 0.04)
    R.disc(K, 0.24, 0.33, 0.36, 'Y1', 'plate', 0.04)
    R.disc(K, 0.15, 0.36, 0.39, 'Y3', 'plate', 0.04)
    R.disc(K, 0.07, 0.39, 0.41, 'Y1', 'plate', 0.035)
    import math
    v = 0.04
    for i in range(-13, 13):
        for j in range(-13, 13):
            xc, yc = (i + 0.5) * v, (j + 0.5) * v
            rr = math.hypot(xc, yc)
            if 0.32 <= rr <= 0.5:
                sec = int(((math.atan2(yc, xc) + math.tau / 12) % math.tau) / (math.tau / 6))
                edge = rr > 0.46
                K.span(j * v, (j + 1) * v, i * v, (i + 1) * v, 0.295 + (0.005 if edge else 0), 0.325 - (0.005 if edge else 0),
                       'YD' if edge else ('Y2' if (i + j) % 2 else 'Y1'), f'rim{sec}')


RIMS = [f'rim{i}' for i in range(6)]


def idle(f):
    ph = R.TAU * f / 64
    r = {'plate': (0.8 * R.S(ph), 0.8 * R.S(ph * 0.5 + 1), 0), 'stalk': (0.4 * R.S(ph + 0.5), 0, 0)}
    for i, b in enumerate(RIMS):   # rim pieces flutter in a ring wave
        a = R.TAU * i / 6
        t = 2.0 * R.S(ph - a)
        r[b] = (t * R.S(a), -t * R.C(a), 0)
    return r


def gust(f):
    k = R.EASE(f / 4) * (1 - R.EASE((f - 5) / 20))
    r = idle(f)
    for i, b in enumerate(RIMS):
        a = R.TAU * i / 6
        t = 6 * k * R.S(f * 1.1 + i)
        r[b] = (r[b][0] + t * R.S(a), r[b][1] - t * R.C(a), 0)
    r['plate'] = (r['plate'][0] + 3 * k * R.S(f * 0.8), r['plate'][1], 0)
    return r


CLIPS = {'Idle': (64, idle), 'Gust': (30, gust)}

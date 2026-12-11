# ปะการังสมอง (Platygyra, brain coral) — ref: r2-4-coral.jpeg (top 1) · pink dome with darker maze grooves
import sys, math
sys.path.insert(0, 'D:/Roblox/food/models')
import reefkit as R

NAME = 'BrainCoral'
STUDS = 6.0  # x2 game scale (sea life): real 0.9 m dome -> 6 x 0.9 / 0.9 modelled (0.64 tall)
PALETTE = dict(P1='e86a8a', P2='c84a6e', P3='f49ab0', PD='9a3050', PB='b85a78')
GLOW = set()
BONES = [('root', (0, 0, 0), (0, 0, 0.1), None), ('body', (0, 0, 0.0), (0, 0, 0.4), 'root')]
PREVIEW = dict(target=(0, 0, 0.2), ortho=1.2, pitch=28, shots=[('Shiver', 10)], loop='Idle')


def maze(i, j):   # ridge unless the cell sits on one of the wavy groove lines (brain-coral valleys)
    a = (i + round(1.6 * math.sin(j * 0.55))) % 4 == 0
    b = (j + round(1.6 * math.sin(i * 0.5 + 1))) % 5 == 0 and (i // 4) % 2 == 0
    return not (a or b)


def build(K):
    v, Rr = 0.05, 0.45
    n = int(Rr * 2 / v)
    for i in range(n):
        for j in range(n):
            x0, y0 = -Rr + i * v, -Rr + j * v
            xc, yc = x0 + v / 2, y0 + v / 2
            d2 = xc * xc + yc * yc
            if d2 > Rr * Rr:
                continue
            h = 0.06 + 0.56 * math.sqrt(1 - d2 / (Rr * Rr))
            h = round(h / 0.02) * 0.02
            if maze(i, j):
                K.span(y0, y0 + v, x0, x0 + v, 0.0, h, 'P1', 'body')
                K.span(y0 + 0.008, y0 + v - 0.008, x0 + 0.008, x0 + v - 0.008, h, h + 0.016, 'P3', 'body')   # ridge crest
            else:
                K.span(y0, y0 + v, x0, x0 + v, 0.0, h - 0.03, 'PD', 'body')
    R.disc(K, Rr + 0.02, 0.0, 0.03, 'PB', 'body', 0.05)   # skirt where it meets the rock


def idle(f):   # rigid, but the polyps make the surface "breathe" and the current rocks it a hair
    return {'body': (0.8 * R.S(R.TAU * f / 64), 0.6 * R.S(R.TAU * f / 32 + 1), 0), 'root_loc': (0, 0, 0.004 * R.S(R.TAU * f / 64))}


def shiver(f):
    k = 1 - R.EASE(f / 24)
    return {'body': (2.5 * k * R.S(f * 2.2), 2.5 * k * R.S(f * 1.7 + 1), 0)}


CLIPS = {'Idle': (64, idle), 'Shiver': (24, shiver)}

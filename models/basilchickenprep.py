# ไก่สับบนเขียง (ผัดกะเพราไก่ ขั้นเตรียม): a low heap of knobbly pale pink chopped chicken chunks, a few loose bits,
# and the bone taken out lying beside it. Ref: design/refs/food/basil-chicken-items-r2.jpg item b (approved 2026-12-17).
# Round 2, built like BasilPorkPrep / BasilChickenRaw (approved): 1 cm cells in cm units (basilset.Cm), many shades,
# a stud on every top cell. ~26 chunks (Voronoi round spiral centres), each knobbly (cells a step up or down), deep
# creases between chunks so they read apart. Six wedges meat1..6 (the board adds them a chop at a time) + 'bone'.
import math, os, random, sys
sys.path.insert(0, 'D:/Roblox/food/models')
import basilset as BS

NAME = 'BasilChickenPrep'
STUDS = 0.06   # per cm: x2 game scale, the heap is a real ~22 cm across -> 1.3 studs
# C1..C3 pale salmon pink (light, main, deep), CD underside, CS the studs' lit tops; bone like BasilChickenRaw
PALETTE = dict(C1='f8d0c6', C2='f0bcb2', C3='e4a8a2', CD='d6979a', CS='fcdcd4',
               BN='e8dabc', BL='f2e8d0', BD='d2c09c', BK='bea884')
GLOW = set()
NOSTUD = set(PALETTE)
MEAT = [f'meat{i + 1}' for i in range(6)]
BONES = BS.cm_bones([('root', (0, 0, 0), (0, 0, 0.02), None)] + [(b, (0, 0, 0), (0, 0, 0.02), 'root') for b in MEAT + ['bone']])
PREVIEW = dict(target=(3, -3, 3), ortho=55, pitch=40, shots=[], loop='Idle')
V = 0.01
R, H = 0.1, 0.02   # heap radius and height (m)
TOPS = ('C1', 'C2', 'C2', 'C1')


def wedge(x, y):
    return MEAT[int((math.atan2(y, x) % math.tau) / math.tau * 6) % 6]


def cell(K, x, y, h, top, b):
    """one 1 cm column: deep shade under, main band, the top cell, a stud"""
    if h > 2 * V:
        K.span(y - V / 2, y + V / 2, x - V / 2, x + V / 2, 0, h - 2 * V, 'CD', b)
    if h > V:
        K.span(y - V / 2, y + V / 2, x - V / 2, x + V / 2, max(0, h - 2 * V), h - V, 'C3', b)
    K.span(y - V / 2, y + V / 2, x - V / 2, x + V / 2, h - V, h, top, b)
    BS.pip(K, x, y, h, 'CS', b)


def build(K):
    K = BS.Cm(K)
    rng = random.Random(5)
    chunks = []
    for i in range(14):
        a, r = i * 2.39996 + 0.7, R * 0.95 * math.sqrt((i + 0.5) / 14)
        chunks.append((r * math.cos(a) + rng.uniform(-0.006, 0.006), r * math.sin(a) * 0.9 + rng.uniform(-0.006, 0.006),
                       rng.choice(TOPS), rng.choice((0, 1, 1)) * V))
    n = int(R / V) + 2
    for i in range(-n, n):
        for j in range(-n, n):
            x, y = (i + 0.5) * V, (j + 0.5) * V
            r = math.hypot(x, y / 0.9)
            d = sorted(((x - cx) ** 2 + (y - cy) ** 2, k) for k, (cx, cy, _, _) in enumerate(chunks))
            (d0, k0), (d1, _) = d[0], d[1]
            if math.sqrt(d0) > 0.027 + 0.004 * math.sin(i * 1.7 + j * 2.3):   # the heap's edge follows the chunks
                continue
            gap = math.sqrt(d1) - math.sqrt(d0)
            cx, cy, top, bump = chunks[k0]
            if gap < 0.005:   # the crease between chunks: down low, so they read apart
                h = V if r < R * 0.5 else 0
            else:   # each chunk a flat-topped lump, its rim a step lower, a knob or two on top
                h = H * max(0.0, 1 - (math.hypot(cx, cy / 0.9) / R) ** 2) + V + bump - (V if gap < 0.012 or d0 > 0.019 ** 2 else 0)
                if gap > 0.012 and d0 < 0.019 ** 2 and (i * 7 + j * 13 + k0) % 9 == 0:
                    h += V
                h = max(V, round(h / V) * V)
            if h:
                cell(K, x, y, h, top if h > V else 'C3', wedge(x, y))
    for i in range(7):   # loose bits round the edge: single cubes and little crosses (ref)
        a, r = math.tau * (i + rng.uniform(0, 0.4)) / 7 + 1.0, R + rng.uniform(0.018, 0.03)
        x, y = round(r * math.cos(a) / V) * V + V / 2, round(r * math.sin(a) * 0.9 / V) * V + V / 2
        b = wedge(x, y)
        cell(K, x, y, V * (2 if i % 3 == 0 else 1), 'C1', b)
        if i % 3 == 0:
            for dx, dy in ((V, 0), (0, V), (-V, 0)):
                cell(K, x + dx, y + dy, V, 'C2', b)
    # the thigh bone taken out (ref: beside the heap, screen-right): a square shaft, two-lobed knuckles at both ends
    bx, by, L, z = 0.03, -0.165, 0.09, 0.0
    K.span(by - 0.013, by + 0.013, bx - L, bx + L, z, z + 0.02, 'BN', 'bone')
    K.span(by - 0.01, by + 0.01, bx - L, bx + L, z + 0.02, z + 0.025, 'BL', 'bone')
    K.span(by - 0.0135, by - 0.0125, bx - L + 0.01, bx + L - 0.01, z + 0.002, z + 0.014, 'BD', 'bone')
    for e in (-1, 1):
        x0 = bx + e * L
        for s in (-1, 1):
            K.span(by + s * 0.003, by + s * 0.024, x0 - 0.016, x0 + 0.016, z, z + 0.026, 'BN', 'bone')
            K.span(by + s * 0.005, by + s * 0.022, x0 - 0.014, x0 + 0.014, z + 0.026, z + 0.03, 'BL', 'bone')
            K.span(by + s * 0.006, by + s * 0.02, x0 + e * 0.016, x0 + e * 0.021, z + 0.004, z + 0.024, 'BN', 'bone')
            K.span(by + s * 0.024, by + s * 0.025, x0 - 0.012, x0 + 0.012, z + 0.004, z + 0.02, 'BD', 'bone')
        K.span(by - 0.003, by + 0.003, x0 - 0.012, x0 + 0.012, z, z + 0.022, 'BD', 'bone')


CLIPS = {'Idle': (12, lambda f: {})}

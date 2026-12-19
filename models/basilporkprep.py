# หมูสับบนเขียง (ผัดกะเพราหมูสับ ขั้นเตรียม): a loose heap of uneven raw pink mince bits, a few cream fat bits, single bits
# rolled off round the edge. Ref: design/refs/food/basil-pork-items-r2.jpg item b (approved 2026-12-17).
# Round 3, built like BasilPorkRaw (approved): 1 cm cells in cm units (basilset.Cm), many shades, a stud on every top cell.
# The heap is ~70 lumps of 2-4 cells (Voronoi round random centres), each its own shade and height so the lumps read
# apart; six wedges, one bone each (meat1..6), so the board can add them a chop at a time; they recolour to cooked.
import math, os, random, sys
sys.path.insert(0, 'D:/Roblox/food/models')
import basilset as BS

NAME = 'BasilPorkPrep'
STUDS = 0.06   # per cm: x2 game scale (small food), the heap is a real ~22 cm across -> 1.3 studs
# M1..M3 pink shades (light, main, deep), MD the underside, MF fat, MS the studs' lit tops (pink / fat)
PALETTE = dict(M1='f4c6bc', M2='eab0a8', M3='da9a9a', MD='ca8c8e', MF='efd9c8', MS='f8d4cc', FS='f6e8dc')
GLOW = set()
NOSTUD = set(PALETTE)
MEAT = [f'meat{i + 1}' for i in range(6)]
BONES = BS.cm_bones([('root', (0, 0, 0), (0, 0, 0.02), None)] + [(b, (0, 0, 0), (0, 0, 0.02), 'root') for b in MEAT])
PREVIEW = dict(target=(0, 0, 3), ortho=50, pitch=40, shots=[], loop='Idle')
V = 0.01
R, H = 0.11, 0.05   # heap radius and height (m)


def wedge(x, y):
    return MEAT[int((math.atan2(y, x) % math.tau) / math.tau * 6) % 6]


def build(K):
    K = BS.Cm(K)
    rng = random.Random(3)
    # lump centres scattered over the heap, each with its shade, its own height bump and fat or not
    lumps = []
    for i in range(80):
        a, r = i * 2.39996, R * math.sqrt((i + 0.5) / 80)
        lumps.append((r * math.cos(a) + rng.uniform(-0.004, 0.004), r * math.sin(a) * 0.92 + rng.uniform(-0.004, 0.004),
                      rng.choice(('M1', 'M2', 'M2', 'M3')), rng.choice((0, 0, 1, 1, 2)) * V))
    n = int(R / V) + 2
    for i in range(-n, n):
        for j in range(-n, n):
            x, y = (i + 0.5) * V, (j + 0.5) * V
            d = sorted(((x - lx) ** 2 + (y - ly) ** 2, k) for k, (lx, ly, _, _) in enumerate(lumps))
            (d0, k0), (d1, _) = d[0], d[1]
            r = math.hypot(x, y / 0.92)
            if r > R + rng.uniform(-0.004, 0.006):
                continue
            lx, ly, key, bump = lumps[k0]
            if rng.random() < 0.06:   # a small bit of fat here and there on top (ref: a dozen, scattered)
                key = 'MF'
            border = math.sqrt(d1) - math.sqrt(d0) < 0.006          # the crease between two lumps sits lower
            h = H * max(0.0, 1 - (r / R) ** 2) + V + bump - (2 * V if border else 0.0)
            h = max(V, round(h / V) * V)
            b = wedge(x, y)
            if h > 2 * V:
                K.span(y - V / 2, y + V / 2, x - V / 2, x + V / 2, 0, h - 2 * V, 'MD', b)
            if h > V:
                K.span(y - V / 2, y + V / 2, x - V / 2, x + V / 2, max(0, h - 2 * V), h - V, 'M3' if key != 'MF' else 'MF', b)
            K.span(y - V / 2, y + V / 2, x - V / 2, x + V / 2, h - V, h, key, b)
            BS.pip(K, x, y, h, 'FS' if key == 'MF' else 'MS', b)
    for i in range(16):   # single bits rolled off round the edge (ref: a dozen, some fat)
        a, r = math.tau * (i + rng.uniform(0, 0.5)) / 16, R + rng.uniform(0.012, 0.028)
        x, y = round(r * math.cos(a) / V) * V + V / 2, round(r * math.sin(a) * 0.92 / V) * V + V / 2
        key = 'MF' if i % 4 == 2 else rng.choice(('M1', 'M2'))
        b = wedge(x, y)
        K.span(y - V / 2, y + V / 2, x - V / 2, x + V / 2, 0, V, key, b)
        BS.pip(K, x, y, V, 'FS' if key == 'MF' else 'MS', b)
        if i % 3 == 0:   # some are two cells
            K.span(y - V / 2, y + V / 2, x + V / 2, x + 3 * V / 2, 0, V, key, b)
            BS.pip(K, x + V, y, V, 'FS' if key == 'MF' else 'MS', b)


CLIPS = {'Idle': (12, lambda f: {})}

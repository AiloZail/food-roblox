# หมูสับผัดในกระทะ (ผัดกะเพราหมูสับ ขั้นสุก): a heap of crumbly browned mince lumps with fried garlic chunks and red chilli
# slices through it, a few lumps rolled off. Ref: design/refs/food/basil-pork-items-r2.jpg item c (approved 2026-12-17):
# ~40 knobbly brown lumps, 14 garlic chunks, 8 chilli slices, no sauce pool, no leaves.
# Built like BasilPorkRaw / BasilPorkPrep (approved): 1 cm cells in cm units, many shades, a stud on every top cell.
# Bones: meat1..6 (wedges of the heap, as BasilPorkPrep), bit1..8 (the chilli and garlic, a pinch each).
import math, random, sys
sys.path.insert(0, 'D:/Roblox/food/models')
import basilset as BS

NAME = 'BasilPorkCooked'
STUDS = 0.06   # per cm: x2 game scale (small food)
# sauce-glazed mince: KR dark rim of each lump, K3 deep, K2 main red-brown, K1 warm light, KC lump crown,
# KS studs' lit tops, KG glossy sauce glints, KD the shadowed crevices and underside
PALETTE = dict(KR='8c4e28', K3='a05c32', K2='b6723e', K1='c8864a', KC='d89c5c', KS='e4b074', KG='f8d29a', KD='7c4424',
               **BS.BITS)
GLOW = set()
NOSTUD = set(PALETTE)
MEAT = [f'meat{i + 1}' for i in range(6)]
BITS = [f'bit{i + 1}' for i in range(8)]
BONES = BS.cm_bones([('root', (0, 0, 0), (0, 0, 0.02), None)] + [(b, (0, 0, 0), (0, 0, 0.02), 'root') for b in MEAT + BITS])
PREVIEW = dict(target=(0, 0, 3), ortho=50, pitch=40, shots=[], loop='Idle')
V = 0.01


def wedge(x, y, names):
    return names[int((math.atan2(y, x) % math.tau) / math.tau * len(names)) % len(names)]


def column(K, x, y, h, key, b, z0=0.0):
    """one 1 cm column from z0: shadow below, a deep band, the coloured top cell"""
    if h > z0 + 2 * V:
        K.span(y - V / 2, y + V / 2, x - V / 2, x + V / 2, z0, h - 2 * V, 'KD', b)
    if h > z0 + V:
        K.span(y - V / 2, y + V / 2, x - V / 2, x + V / 2, max(z0, h - 2 * V), h - V, 'K3', b)
    K.span(y - V / 2, y + V / 2, x - V / 2, x + V / 2, h - V, h, key, b)


def heap(K, rng, R=0.12, H=0.02, z0=0.0, lumps_n=40, rolled=9, garlic=14, chilli=7, meat=MEAT, bits=BITS):
    """the stir-fried mince heap (shared with BasilPorkDish): R heap radius, H its rise under the lumps (low, as the ref),
    z0 the floor it sits on; round crumbly lumps (ref: ~40 knobbly balls), each a dome 3-5 cells across with a dark rim"""
    def base(x, y):
        return z0 + round(H * max(0.0, 1 - (math.hypot(x, y / 0.92) / R) ** 2) / V) * V

    lumps = []
    for i in range(lumps_n):
        a, r = i * 2.39996, (R - 0.012) * math.sqrt((i + 0.5) / lumps_n)
        lumps.append((r * math.cos(a) + rng.uniform(-0.003, 0.003), r * math.sin(a) * 0.92 + rng.uniform(-0.003, 0.003),
                      rng.uniform(0.0135, 0.0165), rng.choice((0, 0, 1)) * V))
    n = int(R / V) + 3
    for i in range(-n, n):
        for j in range(-n, n):
            x, y = (i + 0.5) * V, (j + 0.5) * V
            best = None
            for lx, ly, lr, lift in lumps:
                t = math.hypot(x - lx, y - ly) / lr
                if t < 1:
                    h = base(lx, ly) + lift + V * (1 + round(2 * (1 - t * t)))
                    if best is None or h > best[0]:
                        best = (h, t)
            b = wedge(x, y, meat)
            if best is None:   # crevice between lumps: a dark floor, no stud
                if math.hypot(x, y / 0.92) < R - 0.01:
                    K.span(y - V / 2, y + V / 2, x - V / 2, x + V / 2, z0, max(z0 + V, base(x, y)), 'KD', b)
                continue
            h, t = best
            if t > 0.75 and rng.random() < 0.3:   # knobbly, flower-like edge: a notch off the rim
                h -= V
            if t > 0.72:
                key = 'KR'
            elif t < 0.35:
                key = 'KC'
            else:
                key = rng.choice(('K2', 'K1', 'K1'))
            column(K, x, y, h, key, b, z0)
            BS.pip(K, x, y, h, 'KG' if rng.random() < 0.12 else ('K2' if key == 'KR' else 'KS'), b)
    for i in range(rolled):   # lumps rolled off round the edge (ref: some 2x2, some single)
        a, r = math.tau * (i + rng.uniform(0, 0.5)) / rolled, R + rng.uniform(0.012, 0.026)
        x, y = round(r * math.cos(a) / V) * V + V / 2, round(r * math.sin(a) * 0.92 / V) * V + V / 2
        b = wedge(x, y, meat)
        cells = ((0, 0), (V, 0), (0, V), (V, V))[:(4 if i % 2 == 0 else 1)]
        for dx, dy in cells:
            column(K, x + dx, y + dy, z0 + V, 'K1' if len(cells) == 1 else 'K2', b, z0)
            BS.pip(K, x + dx, y + dy, z0 + V, 'KS', b)
    # garlic and chilli strewn over the heap, sitting on its surface
    kinds = ['g'] * garlic + ['c'] * chilli
    rng.shuffle(kinds)
    for i, k in enumerate(kinds):
        a, r = i * 2.39996 + 0.7, (R - 0.012) * math.sqrt((i + 0.5) / len(kinds))
        x, y = r * math.cos(a), r * math.sin(a) * 0.92
        z = base(x, y) + 3 * V
        (BS.chilli if k == 'c' else BS.garlic)(K, wedge(x, y, bits), (x, y, z), rng.uniform(0, math.pi), 1.1 if k == 'c' else 1.0)
    return base


def build(K):
    K = BS.Cm(K)
    heap(K, random.Random(5))
    BS.chilli(K, 'bit5', (-0.09, -0.095, 0), 0.3, 0.7)   # the small loose chilli bit at the front (ref)


CLIPS = {'Idle': (12, lambda f: {})}

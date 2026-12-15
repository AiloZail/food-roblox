# ต้มยำกุ้งหม้อไฟ (the served dish, user chose C 2026-12-15) — ref: design/refs/food/tomyum-ABC.webp C; the lime leaf is the
# figure-8 one of tomyum-items.webp 5. Units are studs, Z up, front = -Y. Two handles left and right.
import math, os, random, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)) if '__file__' in globals() else 'D:/Roblox/food/models')
import foodkit as F
import tomyumkit as T

NAME = 'TomYumDish'
STUDS = 1.0
TAU = math.tau
PALETTE = dict(
    M1='92979c', M2='7f858b', M3='a2a7ac', MD='5c6268',             # the metal, its shades, inside the chimney
    SO='e8642a', SL='f08a4c', OI='c93418',                             # creamy soup, its light swirls, chilli oil
    CR='d4261c', CG='4f9a34', CO='45a03c',                             # chilli, its stalk, coriander
    **{k: T.RAW[k] for k in ('MB', 'MC', 'MG', 'LB', 'LG', 'KL', 'KD', 'KS')}, **T.COOK['prawn'],
)
GLOW = set()
NOSTUD = set(PALETTE) - {'M1', 'M2', 'M3'}
BONES = [('root', (0, 0, 0), (0, 0, 0.1), None), ('pot', (0, 0, 0), (0, 0, 0.1), 'root'), ('food', (0, 0, 0.7), (0, 0, 0.9), 'pot')]
PREVIEW = dict(target=(0, 0, 0.5), ortho=3.1, pitch=42, shots=[('Serve', 10)], loop='Idle')
N = 16
TOP = 0.84   # the soup


def ring(K, r, w, z0, z1, n=N, ks=('M1', 'M2'), b='pot'):
    """a wall of flat facets, two greys so the bricks show"""
    for i in range(n):
        a = TAU * i / n
        K.box(((r - w / 2) * math.cos(a), (r - w / 2) * math.sin(a), (z0 + z1) / 2),
              (w, 2 * math.tan(math.pi / n) * r, z1 - z0), ks[i % len(ks)], b, (0, 0, math.degrees(a)))


def disc(K, r, z0, z1, k, b, hole=0.0, v=0.1):
    """a round plate out of strips, with a round hole"""
    n = round(r / v)
    for j in range(-n, n):
        y = (j + 0.5) * v
        w = math.sqrt(max(r * r - y * y, 0))
        h = math.sqrt(max(hole * hole - y * y, 0))
        for x0, x1 in (((-w, -h), (h, w)) if h else ((-w, w),)):
            K.span(y - v / 2, y + v / 2, x0, x1, z0, z1, k, b)


def build(K):
    # foot, stem, belly in steps, wall
    ring(K, 0.62, 0.4, 0, 0.1)
    ring(K, 0.5, 0.3, 0.1, 0.17, ks=('M2', 'M1'))
    ring(K, 0.32, 0.2, 0.17, 0.44, 8, ('M2', 'MD'))
    ring(K, 0.72, 0.5, 0.44, 0.54, ks=('M2', 'M1'))
    ring(K, 0.88, 0.3, 0.54, 0.67)
    ring(K, 1.0, 0.11, 0.67, 0.98, ks=('M1', 'M3'))
    # the handles
    for s in (-1, 1):
        for y in (-0.2, 0.2):
            K.span(y - 0.045, y + 0.045, *sorted((s * 0.98, s * 1.22)), 0.78, 0.87, 'M3', 'pot')
        K.span(-0.245, 0.245, *sorted((s * 1.22, s * 1.31)), 0.78, 0.87, 'M3', 'pot')
    # the chimney
    disc(K, 0.2, 0.62, 0.74, 'MD', 'pot')
    ring(K, 0.27, 0.085, 0.62, 1.24, 8, ('M1', 'M3'))
    ring(K, 0.35, 0.08, 0.62, 0.95, 8, ('M2', 'M1'))
    # the soup, its swirls and oil
    disc(K, 0.9, 0.7, TOP, 'SO', 'food', 0.3)
    rng = random.Random(4)
    for i in range(26):
        a, r = TAU * (i + rng.random() * 0.6) / 26, rng.uniform(0.42, 0.84)
        w, oil = rng.uniform(0.05, 0.09), i % 2
        K.box((r * math.cos(a), r * math.sin(a), TOP + 0.005), (w, w * rng.uniform(1, 1.8), 0.03), 'OI' if oil else 'SL', 'food',
              (0, 0, math.degrees(a)))
    T.prawn(K, 'food', (-0.59, 0.1, TOP), 15)
    T.prawn(K, 'food', (0.6, 0.12, TOP), 165 - 252 + 360, 0.2)
    T.prawn(K, 'food', (0.08, -0.6, TOP), 110 - 252 + 360, 0.19)
    T.mushroom(K, 'food', (-0.45, 0.57, TOP), 30)
    T.mushroom(K, 'food', (-0.1, 0.68, TOP), 5)
    T.leaf(K, 'food', (0.27, 0.44, TOP + 0.05), -14, 6)
    T.leaf(K, 'food', (0.33, 0.43, TOP + 0.05), -58, 4)
    for (x0, y0), (x1, y1) in (((-0.72, -0.3), (-0.38, -0.52)), ((-0.6, -0.24), (-0.3, -0.36))):
        m = ((x0 + x1) / 2, (y0 + y1) / 2, TOP + 0.05)
        K.limb((x0, y0, TOP + 0.05), m, 0.08, 0.08, 'LG', 'food')
        K.limb(m, (x1, y1, TOP + 0.05), 0.1, 0.1, 'LB', 'food')
    for x, y, d in ((0.5, -0.52, 35), (0.66, -0.3, 70)):
        c, s = math.cos(math.radians(d)), math.sin(math.radians(d))
        z = TOP + 0.04
        K.limb((x, y, z), (x + 0.15 * c, y + 0.15 * s, z), 0.085, 0.07, 'CR', 'food')
        K.limb((x, y, z), (x - 0.08 * c, y - 0.08 * s, z), 0.05, 0.05, 'CR', 'food')
        K.limb((x + 0.15 * c, y + 0.15 * s, z), (x + 0.22 * c, y + 0.22 * s, z + 0.03), 0.035, 0.035, 'CG', 'food')
    for x, y in ((0.4, -0.3), (0.36, -0.37), (0.45, -0.36), (-0.2, -0.43), (-0.26, -0.5)):
        K.box((x, y, TOP + 0.04), (0.075, 0.075, 0.03), 'CO', 'food', (0, 0, 45 * ((x * 100) % 2)))
        K.box((x + 0.03, y + 0.03, TOP + 0.055), (0.045, 0.045, 0.03), 'CG', 'food')


CLIPS = {'Idle': (48, lambda f: F.simmer(f, 48, ['food'], 0.4)), 'Serve': (40, lambda f: F.serve(f, ['food'], 0.12))}

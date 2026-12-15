# ผัดกะเพราหมึก: every loose piece of the dish, drawn once and used on the board, in the mortar, on the prep plate, in the
# wok and on the served plate. Refs (design/prompts/40-basil-squid-wok.md): basil-squid-items.webp 1-6,
# basil-squid-wok-states.webp 1-6, states-1-chili-garlic.jpg (the pounded heap, bottom left).
# Units are studs (wrappers set STUDS = 1), Z up, front = -Y. Each piece is its own bone, so the game moves, tosses and
# drops it alone, and recolours it by part code: COOK (same table in Config/KitchenLook.Basil.Cook).
import math, random

TAU = math.tau
PALETTE = dict(
    # squid raw: rings RG / RS (shade) / RT (gets the sauce stain), tentacles TG / TS, head HG, fin edge FE, eye EY
    RG='f0b9b4', RS='dd9f9c', RT='f0b9b4', TG='f0b9b4', TS='d99a98', HG='f4c8c3', FE='e2a6a2', EY='1c1a22', WH='ffffff',
    LF='4fb83e', LD='3c9c31', LV='7c4a8e',          # basil leaf, its shade, the purple vein
    CB='e0372a', CD='b4241c', GB='f3e6c0', GD='dcc892',   # chilli and garlic bits
    PO='e8c544', PB='f2d76a',                       # what lies in the bottom of the wok (oil) and its bubbles
)
COOK = dict(
    squid=dict(RG='f4e8ca', RS='dccaa2', RT='c28d52', TG='b87294', TS='8c4c70', HG='c98aa8', FE='dccaa2'),
    squidburnt=dict(RG='9a683a', RS='6e4526', RT='3a2416', TG='6a4038', TS='3c2420', HG='6a4038', FE='6e4526'),
    leaf=dict(LF='3f8a42', LD='2f6b34', LV='9aa24a'),
    leafburnt=dict(LF='23201a', LD='15130f', LV='2e281c'),
    bits=dict(CB='cf2c1e', CD='9c1f14', GB='eec05c', GD='cf953a'),
    bitsburnt=dict(CB='3a1a12', CD='24120c', GB='4a3018', GD='2c1c10'),
    poolfry=dict(PO='e27f26', PB='f2b04a'),
    poolsauce=dict(PO='8f5526', PB='ab7038'),
    poolburnt=dict(PO='2a1c14', PB='3a281c'),
)
GLOW = set()
NOSTUD = {'EY', 'WH', 'PB'}
RINGS = 6
R_RING, T_RING, W_RING = 0.25, 0.2, 0.075   # outer radius, height, wall
LEAVES = 8
BITS = 8


def ring(K, b, seed, at=(0, 0, 0), s=1.0, up='z'):
    """a thick squid ring: 12 facets, a lighter top half, three facets that take the sauce stain"""
    rng = random.Random(seed)
    stain = set(rng.sample(range(12), 3))
    n, r, w, t = 12, (R_RING - W_RING / 2) * s, W_RING * s, T_RING * s
    seg = 2 * math.tan(math.pi / n) * (r + w / 2)
    for i in range(n):
        a = TAU * (i + 0.5) / n
        for j, (f0, f1) in enumerate(((0, 0.55), (0.55, 1))):
            k = 'RT' if i in stain and (j == 1 or i % 2) else 'RG' if j else 'RS'
            out = 0.0 if j else 0.012 * s   # the lower half a hair proud: stepped, as drawn
            K.box((at[0] + (r + out) * math.cos(a), at[1] + (r + out) * math.sin(a), at[2] + (f0 + f1) / 2 * t),
                  (w, seg, (f1 - f0) * t), k, b, (0, 0, math.degrees(a)))


def arms(K, b, at, s, curled):
    """the tentacle clump: a stub of the head, arms fanned to the front (-Y); cooked they curl up at the ends"""
    x, y, z = at
    K.span(y - 0.02 * s, y + 0.2 * s, x - 0.13 * s, x + 0.13 * s, z, z + 0.17 * s, 'HG', b)
    K.span(y + 0.2 * s, y + 0.27 * s, x - 0.09 * s, x + 0.09 * s, z + 0.02 * s, z + 0.14 * s, 'TG', b)
    n = 7
    for i in range(n):
        u = (i - (n - 1) / 2) / ((n - 1) / 2)   # -1 .. 1
        a = -math.pi / 2 + u * (1.15 if curled else 0.85)
        p = (x + 0.09 * u * s, y - 0.01 * s, z + 0.07 * s)
        steps = 5 if curled else 4
        ln = (0.11 if curled else 0.14) * s * (1 if i % 2 else 1.12)
        for j in range(steps):
            q = (p[0] + ln * math.cos(a), p[1] + ln * math.sin(a), z + (0.04 + (0.03 * j if curled and j > 2 else 0)) * s)
            w = (0.085 - 0.012 * j) * s
            K.limb(p, q, w, w, 'TG' if (i + j) % 2 else 'TS', b, 0.01 * s)
            p = q
            a += (0.75 if curled else 0.16) * (1 if u >= 0 else -1) * (j + 1) / 3


def leaf(K, b, at=(0, 0, 0), s=1.0, turn=0.0, tilt=0.0):
    """a holy basil leaf: oval with a jagged edge, the vein raised along the middle"""
    from mathutils import Matrix, Vector
    R = Matrix.Rotation(turn, 3, 'Z') @ Matrix.Rotation(tilt, 3, 'X')
    W = (0.1, 0.22, 0.2, 0.3, 0.24, 0.26, 0.14, 0.07)
    L = 0.075 * s
    for i, w in enumerate(W):
        y = (i - (len(W) - 1) / 2) * L
        K.box(Vector(at) + R @ Vector((0, y, 0.025 * s)), (w * s, L, 0.05 * s), 'LF' if i % 2 else 'LD', b, R=R)
    K.box(Vector(at) + R @ Vector((0, 0, 0.055 * s)), (0.035 * s, 0.5 * s, 0.055 * s), 'LV', b, R=R)


def bits(K, b, seed, at=(0, 0, 0), s=1.0, n=6):
    """a pinch of pounded chilli and garlic, spread flat"""
    rng = random.Random(seed)
    for i in range(n):
        a, r = rng.uniform(0, TAU), 0.2 * s * math.sqrt(rng.random())
        red = i % 3 != 2
        w = (rng.uniform(0.09, 0.15) if red else rng.uniform(0.07, 0.1)) * s
        d = (0.055 if red else 0.075) * s
        k = rng.choice(('CB', 'CB', 'CD')) if red else rng.choice(('GB', 'GD'))
        K.box((at[0] + r * math.cos(a), at[1] + r * math.sin(a), at[2] + d / 2), (w, d, d), k, b, (0, 0, rng.uniform(0, 180)))


def paste(K, b, at=(0, 0, 0), R=0.34, H=0.26, seed=3):
    """the pounded chilli and garlic heap, as it comes out of the mortar"""
    rng = random.Random(seed)
    V = 0.085
    n = int(R / V) + 1
    for i in range(-n, n):
        for j in range(-n, n):
            x, y = (i + 0.5) * V, (j + 0.5) * V
            r = math.hypot(x, y) / R
            if r > 1:
                continue
            h = H * (1 - r * r) ** 0.7 * (0.75 + 0.5 * rng.random()) + 0.05
            K.span(at[1] + y - V / 2, at[1] + y + V / 2, at[0] + x - V / 2, at[0] + x + V / 2, at[2], at[2] + h,
                   rng.choice(('CB', 'CB', 'CB', 'CD', 'CD', 'GB')), b)


def pool(K, b, R, h, at=(0, 0, 0), seed=1, bubbles=12):
    """what lies in the bottom: a puddle with an uneven edge (oil, orange oil, brown sauce) and its bubbles"""
    rng = random.Random(seed)
    V = 0.1
    n = int(R / V) + 1
    for j in range(-n, n):
        y = (j + 0.5) * V
        if abs(y) >= R:
            continue
        w = math.sqrt(R * R - y * y)
        K.span(at[1] + y - V / 2, at[1] + y + V / 2, at[0] - w + rng.uniform(0, 0.1) * R, at[0] + w - rng.uniform(0, 0.1) * R,
               at[2], at[2] + h, 'PO', b)
    for _ in range(bubbles):
        a, r = rng.uniform(0, TAU), R * 0.85 * math.sqrt(rng.random())
        w = rng.choice((0.04, 0.055, 0.07)) * R / 0.9
        x, y = at[0] + r * math.cos(a), at[1] + r * math.sin(a)
        K.span(y - w / 2, y + w / 2, x - w / 2, x + w / 2, at[2] + h - 0.005, at[2] + h + 0.022, 'PB', b)


# where the pieces rest in the wok / on the plate (basil-squid-wok-states.webp 3-5): x, y in a circle of radius 1
RING_AT = [(-0.28, 0.5), (0.22, 0.55), (-0.62, 0.08), (-0.02, 0.06), (0.55, 0.22), (-0.34, -0.42)]
ARMS_AT = (0.36, -0.22)
LEAF_AT = [(-0.02, 0.82, 1.2), (0.75, 0.5, 0.5), (-0.72, 0.5, 2.4), (-0.2, 0.28, 0.2), (0.28, 0.12, 2.0), (-0.8, -0.35, 0.8),
           (0.02, -0.62, 1.9), (0.8, -0.2, 2.9)]
BIT_AT = [(-0.1, 0.35), (0.35, 0.3), (-0.45, 0.25), (0.05, -0.1), (-0.3, -0.12), (0.6, -0.05), (-0.05, -0.42), (0.3, -0.6)]

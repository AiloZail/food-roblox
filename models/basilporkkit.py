# ผัดกะเพราหมูสับ: the pork pieces (the block as bought, a mince clump, chilli slice, garlic chunk) drawn once for the raw,
# board, wok and plate models; chicken (basilchickenkit) uses the same mince with its own colours.
# Ref: design/refs/food/basil-pork-items-r2.jpg (approved 2026-12-17): a pink block marbled with cream fat, a loose heap of
# small uneven pink bits with a few cream fat bits, crumbly browned mince with garlic and chilli, the plate.
# Units are studs, Z up. The game recolours by part code: PORK_COOK swaps raw -> cooked.
import math, random

TAU = math.tau
# MP mince/meat top, MS its shade, MF fat bit, MK cooked fleck (raw: same as MS)
PORK_RAW = dict(MP='f0b6b4', MS='e2a0a0', MF='f6ebe2', MK='e2a0a0')
PORK_COOK = dict(MP='c8915e', MS='ab7846', MF='d8ac7c', MK='8e5a32')
PORK_BURNT = dict(MP='2e1a10', MS='1c100a', MF='3a2416', MK='140a06')
# the whole block: BP pink, BD deeper pink, BF the marbling fat
BLOCK = dict(BP='ecb4b2', BD='dc9e9e', BF='f6ebe2')
# chilli slice, garlic chunk (the cooked kind, as on the plate)
BITS = dict(CS='d8322a', CE='a8221c', GA='f2e6c4', GS='dccb9e')
PALETTE = dict(PORK_RAW, **BLOCK, **BITS)


def block(K, b, at=(0, 0, 0), s=1.0):
    """the block as bought (item a): a rounded oblong slab with stepped edges, pink with wavy cream fat marbling that runs
    over the top and down the sides, darker pink patches"""
    V = 0.065 * s
    A, Bw, H = 0.66 * s, 0.4 * s, 0.42 * s
    n, m = int(A / V) + 1, int(Bw / V) + 1
    fat = lambda x, y, z: abs(math.sin(x / s * 5.2 + 2.2 * math.sin(y / s * 6.5 + z / s * 4)) + 0.35 * math.sin(y / s * 9)) < 0.42
    dark = lambda x, y, z: math.sin(x / s * 11 + 1.3) * math.sin(y / s * 9 + z / s * 7) > 0.55
    for i in range(-n, n):
        for j in range(-m, m):
            x, y = (i + 0.5) * V, (j + 0.5) * V
            r = (abs(x / A) ** 3 + abs(y / Bw) ** 3) ** (1 / 3)        # a rounded oblong
            if r > 1:
                continue
            h = H * (1 - 0.3 * r ** 6) + V * 0.5 * (((i * 7 + j * 3) % 5) == 0)   # a few raised steps on top
            x0, y0 = at[0] + x - V / 2, at[1] + y - V / 2
            col = lambda z: 'BF' if fat(x, y, z) else ('BD' if dark(x, y, z) else 'BP')
            if r > 1 - 1.6 * V / Bw:   # the edge: three bands, so the marbling runs down the side
                for k in range(3):
                    z0, z1 = h * k / 3, h * (k + 1) / 3
                    K.span(y0, y0 + V, x0, x0 + V, at[2] + z0, at[2] + z1, col((z0 + z1) / 2), b)
            else:
                K.span(y0, y0 + V, x0, x0 + V, at[2], at[2] + h, col(h), b)


def clump(K, b, at, size, rng, knobs=3, fat=False):
    """one bit of mince: a core cube with a few smaller cubes stuck on (an uneven lump, never a neat cube)"""
    k = 'MF' if fat else 'MP'
    K.box((at[0], at[1], at[2] + size / 2), (size, size * rng.uniform(0.85, 1.1), size * rng.uniform(0.8, 1.0)), k, b,
          (0, 0, rng.uniform(0, 90)))
    if fat:
        return
    for _ in range(knobs):
        a = rng.uniform(0, TAU)
        w = size * rng.uniform(0.45, 0.65)
        d = size * 0.5
        K.box((at[0] + d * math.cos(a), at[1] + d * math.sin(a), at[2] + rng.uniform(0.25, 0.8) * size),
              (w, w, w * rng.uniform(0.8, 1.1)), rng.choice(('MP', 'MS', 'MK')), b, (0, 0, rng.uniform(0, 90)))


def heap(K, bones, at=(0, 0, 0), R=0.55, H=0.24, n=90, size=0.085, seed=3, fat=0.08, knobs=3, loose=10, s=1.0):
    """a loose heap of mince bits on a low dome, split into len(bones) wedges (one bone each, so the board can add or take
    them a bit at a time); a few single bits rolled off round the edge"""
    rng = random.Random(seed)
    R, H, size = R * s, H * s, size * s
    nb = len(bones)
    for i in range(n):
        a, rr = rng.uniform(0, TAU), R * math.sqrt(rng.random())
        z = H * (1 - (rr / R) ** 2) ** 0.8 * rng.uniform(0.55, 1.0) - size * 0.4
        b = bones[int((a % TAU) / TAU * nb) % nb]
        clump(K, b, (at[0] + rr * math.cos(a), at[1] + rr * math.sin(a) * 0.9, at[2] + max(0.0, z)),
              size * rng.uniform(0.8, 1.25), rng, knobs, rng.random() < fat)
    for i in range(loose):
        a, rr = TAU * (i + rng.uniform(0, 0.6)) / loose, R * rng.uniform(1.05, 1.3)
        b = bones[int((a % TAU) / TAU * nb) % nb]
        w = size * rng.uniform(0.55, 0.85)
        K.box((at[0] + rr * math.cos(a), at[1] + rr * math.sin(a) * 0.9, at[2] + w / 2), (w, w, w),
              'MF' if i % 4 == 3 else 'MP', b, (0, 0, rng.uniform(0, 90)))


def chilli(K, b, at, s=1.0, turn=0.0):
    """a slice of fresh red chilli, long and rounded, darker at one end"""
    rot = (0, 0, math.degrees(turn))
    ca, sa = math.cos(turn), math.sin(turn)
    K.box((at[0], at[1], at[2] + 0.03 * s), (0.15 * s, 0.055 * s, 0.05 * s), 'CS', b, rot)
    K.box((at[0] + 0.085 * s * ca, at[1] + 0.085 * s * sa, at[2] + 0.025 * s), (0.03 * s, 0.045 * s, 0.04 * s), 'CE', b, rot)


def garlic(K, b, at, s=1.0, turn=0.0):
    """a chunk of fried garlic: a pale wedge"""
    K.box((at[0], at[1], at[2] + 0.03 * s), (0.075 * s, 0.06 * s, 0.055 * s), 'GA', b, (0, 0, math.degrees(turn)))
    K.box((at[0], at[1], at[2] + 0.065 * s), (0.05 * s, 0.04 * s, 0.018 * s), 'GS', b, (0, 0, math.degrees(turn) + 20))


def toppings(K, b, at, R, chillis, garlics, z, s=1.0, seed=11):
    """chilli slices and garlic chunks strewn over a heap of radius R, top height z(r)"""
    rng = random.Random(seed)
    kinds = [chilli] * chillis + [garlic] * garlics
    rng.shuffle(kinds)
    for i, f in enumerate(kinds):   # golden-angle spread, so the pieces never pile on one another
        a, rr = i * 2.39996 + rng.uniform(-0.2, 0.2), R * math.sqrt((i + 0.5) / len(kinds))
        f(K, b, (at[0] + rr * math.cos(a), at[1] + rr * math.sin(a) * 0.9, at[2] + z(rr)), s, rng.uniform(0, math.pi))


# where the six wok heaps sit, x, y in a circle of radius 1 (one wedge of the mince each)
MEAT_AT = [(-0.4, 0.35), (0.3, 0.4), (-0.55, -0.15), (0.05, -0.02), (0.5, -0.1), (-0.15, -0.5)]


# --- round 2 (user 2026-12-17: "ไม่น่ากินเหมือนอันเก่า"): the old food's way (TomYum, BasilDish): smooth bright pieces, no
# stud texture on the food, few readable shapes. Used by the dishes.
COOKED2 = dict(MP='c27838', MS='9c5626', MK='e0a058', MF='d89048')   # browned mince: body, dark under, light top, speck
LEAF2 = dict(LA='3c9c3c', LB='4cb04a', LC='7ed06a')                   # holy basil leaf: shade, body, vein


def blob(K, b, at, size, rng):
    """one crumbly lump of browned mince (ref d): a round knobbly blob, a dark underside, a lighter top, never a cube"""
    x, y, z = at
    w = size
    K.box((x, y, z + w * 0.3), (w, w * 0.8, w * 0.6), 'MS', b, (0, 0, rng.uniform(0, 90)))
    K.box((x, y, z + w * 0.42), (w * 0.8, w, w * 0.62), 'MP', b, (0, 0, rng.uniform(0, 90)))
    K.box((x, y, z + w * 0.62), (w * 0.62, w * 0.62, w * 0.5), 'MK', b, (0, 0, rng.uniform(0, 90)))
    for _ in range(3):   # knobs round the rim
        a = rng.uniform(0, TAU)
        k = w * 0.32
        K.box((x + w * 0.46 * math.cos(a), y + w * 0.46 * math.sin(a), z + w * 0.3), (k, k, k), 'MP', b, (0, 0, rng.uniform(0, 90)))


def leaf2(K, b, at, s=1.0, turn=0.0, tilt=0.0):
    """a wilted holy basil leaf as in the ref plates: a flat pointed oval with a toothed edge, two greens, a pale midrib flush
    on top (not a raised bar)"""
    from mathutils import Matrix, Vector
    R = Matrix.Rotation(turn, 3, 'Z') @ Matrix.Rotation(tilt, 3, 'X')
    W = (0.06, 0.12, 0.16, 0.18, 0.18, 0.165, 0.14, 0.11, 0.07, 0.035)
    L = 0.032 * s
    o = Vector(at)
    for i, w in enumerate(W):
        y = (i - (len(W) - 1) / 2) * L
        K.box(o + R @ Vector((0, y, 0.012 * s)), (w * s, L, 0.024 * s), 'LB', b, R=R)
        K.box(o + R @ Vector((w * s * (0.25 if i % 2 else -0.25), y, 0.0)), (w * s * 0.5, L * 0.9, 0.02 * s), 'LA', b, R=R)
    K.box(o + R @ Vector((0, -L * 0.5, 0.0255 * s)), (0.016 * s, L * (len(W) - 2), 0.004 * s), 'LC', b, R=R)
    K.box(o + R @ Vector((0, -L * (len(W) / 2 + 0.8), 0.01 * s)), (0.016 * s, L * 1.6, 0.016 * s), 'LC', b, R=R)   # stalk

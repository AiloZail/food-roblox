# ต้มยำกุ้ง: the loose pieces, drawn once and used on the board, in the pot and in the served hot pot (tomyumdish.py).
# Ref: design/refs/food/tomyum-items.webp. Base colours are raw; COOK recolours by part code. `at` = the middle of the piece
# on what it lies on, `s` = scale (1 = the served dish), `turn` in degrees.
import math

TAU = math.tau
RAW = dict(
    P1='b4bac0', P2='a3aab2', PW='d9dcdc', PT='3e4852',               # peeled prawn, its stripes, the tail
    H1='647891', H2='8195ad',   # shell, as prawnraw.py's B1 B2; the pulled-off head is that model's own
    MB='8d7a66', MG='a8937a', MC='e6d4ac',                             # straw mushroom: cap, gills, cut face
    LB='dde8a0', LG='9cc458', LT='6fa838', LF='f3f0cc',                # lemongrass: bulb, middle, top, split fibres
    KL='2f8a3a', KD='237030', KS='5fb85c',                             # lime leaf and its vein
    GA='e2c79a', GR='a9804e', GC='efe0b4', GP='dd9a94',                # galangal: skin, rings, cut face, shoots and slice rim
)
COOK = dict(
    prawn=dict(P1='ec6038', P2='f0764e', PW='f8e4d2', PT='d8341f'),
    head=dict(H1='e04a24', H2='ee6c3c'),
)
LEAF_W = (0.07, 0.14, 0.16, 0.1, 0.05, 0.13, 0.2, 0.21, 0.16, 0.08)


def frame(turn, tilt=0.0):
    from mathutils import Matrix
    return Matrix.Rotation(math.radians(turn), 3, 'Z') @ Matrix.Rotation(math.radians(tilt), 3, 'X')


def prawn(K, b, at, turn, R=0.2, s=1.0):
    """peeled, curled into a C, the tail fan on; `turn` = where the cut end lies"""
    x, y, z = at
    R *= s
    n, t0 = 9, math.radians(turn)
    step = math.radians(252) / n
    for i in range(n):
        a = t0 + step * (i + 0.5)
        w = (0.17 - 0.008 * i) * s
        k = 'PT' if i == n - 1 else 'PW' if i in (0, 3, 6) else ('P1', 'P2')[i % 2]
        K.box((x + R * math.cos(a), y + R * math.sin(a), z + 0.055 * s), (w, 2 * math.tan(step / 2) * (R + w / 2), (0.17 - 0.006 * i) * s),
              k, b, (0, 0, math.degrees(a)))
    a = t0 + step * n
    p = (x + R * math.cos(a), y + R * math.sin(a), z + 0.06 * s)
    for d in (a + math.pi / 2 - 0.35, a + math.pi / 2 + 0.35):
        K.limb(p, (p[0] + 0.17 * s * math.cos(d), p[1] + 0.17 * s * math.sin(d), z + 0.08 * s), 0.075 * s, 0.05 * s, 'PT', b)


def shell(K, b, at, turn, s=1.0):
    """one loose ring of shell, standing like a little arch"""
    from mathutils import Vector
    M, o = frame(turn), Vector(at)
    for x, y, z, l, w, h, k in ((0, 0, 0.125, 0.14, 0.16, 0.03, 'H2'), (0, 0.095, 0.065, 0.13, 0.03, 0.13, 'H1'),
                                (0, -0.095, 0.065, 0.13, 0.03, 0.13, 'H1')):
        K.box(o + M @ (Vector((x, y, z)) * s), (l * s, w * s, h * s), k, b, R=M)


def mushroom(K, b, at, turn, s=1.0):
    """half a straw mushroom, the cut face up"""
    from mathutils import Vector
    R, o = frame(turn), Vector(at)

    def put(u, v, w, d, z0, z1, k):
        K.box(o + R @ (Vector((u, v, (z0 + z1) / 2)) * s), (w * s, d * s, (z1 - z0) * s), k, b, R=R)
    for v, w in ((-0.14, 0.18), (-0.07, 0.27), (0.0, 0.3), (0.07, 0.26), (0.14, 0.17)):
        put(0, v, w + 0.05, 0.07, -0.02, 0.07, 'MB')
        put(0, v, w, 0.07, 0.07, 0.1, 'MC')
    for e in (-1, 1):
        put(e * 0.075, 0.03, 0.035, 0.13, 0.1, 0.125, 'MG')


def button(K, b, at, s=1.0):
    """a whole straw mushroom: an egg, cream below and grey-brown on top"""
    x, y, z = at
    for z0, z1, r, k in ((0, 0.07, 0.12, 'MC'), (0.07, 0.16, 0.15, 'MC'), (0.16, 0.25, 0.155, 'MG'), (0.25, 0.32, 0.125, 'MB'), (0.32, 0.37, 0.075, 'MB')):
        r *= s
        for x0, x1, d in ((-0.6, 0.6, 1), (0.6, 1, 0.6), (-1, -0.6, 0.6)):
            K.span(y - d * r, y + d * r, x + x0 * r, x + x1 * r, z + z0 * s, z + z1 * s, k, b)


def leaf(K, b, at, turn, tilt=0.0, s=1.0, part=(0, 10)):
    """the figure-8 lime leaf: a small lobe, a waist, a bigger lobe; `part` = the rows left of a torn one"""
    from mathutils import Vector
    R = frame(turn, tilt)
    L = 0.042 * s
    o = Vector(at)
    i0, i1 = part
    for i in range(i0, i1):
        w = LEAF_W[i] * s * (0.7 if i1 - i0 < 10 and i in (i0, i1 - 1) else 1)   # the torn edge is ragged
        K.box(o + R @ Vector((0, i * L, 0)), (w, L, 0.04 * s), 'KL' if i % 2 else 'KD', b, R=R)
    a, e = max(i0, 1), min(i1, 8)
    K.box(o + R @ Vector((0, (a + e - 1) / 2 * L, 0.018 * s)), (0.02 * s, (e - a) * L, 0.03 * s), 'KS', b, R=R)


def lemongrass(K, b, at, turn, s=1.0, bruised=True):
    """a piece of stalk along y, the bulb in front; bruised = flat and split, the pale fibres showing"""
    from mathutils import Vector
    M, o = frame(turn), Vector(at)

    def put(x, y, z, w, l, h, k):
        K.box(o + M @ (Vector((x, y, z)) * s), (w * s, l * s, h * s), k, b, R=M)
    if bruised:
        for y0, y1, w, k in ((-0.3, -0.12, 0.17, 'LB'), (-0.12, 0.12, 0.15, 'LG'), (0.12, 0.3, 0.13, 'LT')):
            for e in (-1, 1):
                put(e * w * 0.36, (y0 + y1) / 2, 0.035, w * 0.4, y1 - y0, 0.07, k)
            put(0, (y0 + y1) / 2, 0.025, w * 0.34, y1 - y0, 0.05, 'LF')
        put(0.015, -0.02, 0.062, 0.02, 0.4, 0.03, 'LB')
        return
    for y0, y1, w, k in ((-0.62, -0.58, 0.1, 'LF'), (-0.58, -0.34, 0.16, 'LB'), (-0.34, 0.0, 0.125, 'LB'), (0.0, 0.34, 0.105, 'LG'), (0.34, 0.62, 0.09, 'LT')):
        put(0, (y0 + y1) / 2, 0.08, w, y1 - y0, w, k)
    put(0.04, 0.7, 0.09, 0.04, 0.2, 0.04, 'LT')
    put(-0.035, 0.68, 0.07, 0.04, 0.14, 0.04, 'LG')


def slice_(K, b, at, turn, s=1.0):
    """a thin round of galangal"""
    from mathutils import Vector
    M, o = frame(turn), Vector(at)
    for y, w in ((-0.1, 0.14), (-0.05, 0.22), (0, 0.25), (0.05, 0.22), (0.1, 0.14)):
        K.box(o + M @ (Vector((0, y, 0.02)) * s), ((w + 0.04) * s, 0.05 * s, 0.04 * s), 'GP', b, R=M)
        if abs(y) < 0.1:
            K.box(o + M @ (Vector((0, y, 0.04)) * s), ((w - 0.02) * s, 0.05 * s, 0.05 * s), 'GC', b, R=M)


def galangal(K, b, at, s=1.0):
    """the knob: a thick lying root with rings, two stubs, pink shoots, the cut end to the right"""
    x, y, z = at

    def put(x0, x1, y0, y1, z0, z1, k):
        K.span(y + y0 * s, y + y1 * s, x + x0 * s, x + x1 * s, z + z0 * s, z + z1 * s, k, b)
    u = -0.42
    for i, (l, r) in enumerate(((0.12, 0.1), (0.03, 0.125), (0.14, 0.135), (0.03, 0.15), (0.16, 0.15), (0.03, 0.16), (0.14, 0.145), (0.03, 0.15), (0.1, 0.13))):
        put(u, u + l, -r, r, 0, 2 * r * 0.95, 'GR' if i % 2 else 'GA')
        u += l
    put(u, u + 0.03, -0.1, 0.1, 0.03, 0.21, 'GC')
    put(-0.2, -0.04, 0.12, 0.34, 0.02, 0.2, 'GA')
    put(-0.19, -0.05, 0.34, 0.37, 0.04, 0.18, 'GR')
    put(0.06, 0.2, -0.3, -0.13, 0.02, 0.17, 'GA')
    put(0.08, 0.18, -0.36, -0.3, 0.04, 0.14, 'GP')
    put(-0.38, -0.29, -0.04, 0.05, 0.18, 0.34, 'GP')
    put(-0.36, -0.31, -0.02, 0.03, 0.34, 0.42, 'LG')
    put(0.12, 0.2, 0.02, 0.1, 0.26, 0.4, 'GP')
    put(0.14, 0.18, 0.04, 0.08, 0.4, 0.5, 'LG')

# ผัดกะเพราหมูกรอบ: the crispy pork pieces (the slab as bought, one bite-size cube, a crackling crumb) drawn once for the
# raw, board, wok and plate models. Ref: design/refs/food/basil-crispypork-items-r2.jpg (approved 2026-12-17): a slab with
# bubbled golden crackling on top (darker scorched patches, raised blisters) over wavy layers of cream fat and pink-brown
# meat; seven cubes each showing the layers, the crackling on top or on one side; crumbs of crackling.
# Units are studs, Z up. CRISPY_COOK swaps raw -> glazed in sauce.
import math, random

TAU = math.tau
# KG crackling, KB blister (lighter), KD scorched patch, L1 cream fat, L2 pink meat, L3 brown meat
CRISPY_RAW = dict(KG='ecbc66', KB='f6d68c', KD='bc7c3c', L1='f4e6d8', L2='e2b4a6', L3='bc8470')
CRISPY_COOK = dict(KG='e0a654', KB='ecc06e', KD='a8682e', L1='e8cca4', L2='cc9a74', L3='a4704c')
CRISPY_BURNT = dict(KG='3a2414', KB='4a3020', KD='1c100a', L1='4a3424', L2='3a2416', L3='24160c')
PALETTE = dict(CRISPY_RAW)
# the layers under the crackling, top down: (share of the height, part code)
LAYERS = [(0.16, 'L1'), (0.17, 'L2'), (0.14, 'L1'), (0.2, 'L2'), (0.33, 'L3')]


def slab(K, b, at=(0, 0, 0), s=1.0, seed=4):
    """the slab as bought (item a): an oblong block with slightly uneven stepped edges; the layers wave a little along the
    sides; the crackling on top is gold with scorched patches and raised blisters"""
    rng = random.Random(seed)
    V = 0.07 * s
    A, Bw, H, C = 0.8 * s, 0.42 * s, 0.5 * s, 0.1 * s
    n, m = int(A / V), int(Bw / V)
    for i in range(-n, n):
        for j in range(-m, m):
            x, y = (i + 0.5) * V, (j + 0.5) * V
            edge = i in (-n, n - 1) or j in (-m, m - 1)
            if edge and rng.random() < 0.18:           # a nick out of the edge here and there
                continue
            x0, y0 = at[0] + x - V / 2, at[1] + y - V / 2
            h = H + (V * 0.3 if rng.random() < 0.12 else 0.0)
            if edge:   # the side: the layers, each band's line waving along the edge
                z = 0.0
                w = 0.025 * math.sin(x / s * 9 + y / s * 7)
                for k, (share, key) in enumerate(reversed(LAYERS)):
                    z1 = z + share * (H - C) + (w if 0 < k < len(LAYERS) - 1 else 0)
                    K.span(y0, y0 + V, x0, x0 + V, at[2] + z, at[2] + z1, key, b)
                    z = z1
                K.span(y0, y0 + V, x0, x0 + V, at[2] + z, at[2] + h, 'KG', b)
            else:
                K.span(y0, y0 + V, x0, x0 + V, at[2], at[2] + H - C, 'L2', b)
                patch = math.sin(x / s * 7 + 1) * math.sin(y / s * 9 + 2) > 0.6
                K.span(y0, y0 + V, x0, x0 + V, at[2] + H - C, at[2] + h, 'KD' if patch else 'KG', b)
    for _ in range(7):                                   # raised blisters: small slabs sitting on the crackling
        x, y = rng.uniform(-A + 0.12 * s, A - 0.12 * s), rng.uniform(-Bw + 0.1 * s, Bw - 0.1 * s)
        w = rng.choice((2, 3)) * V
        K.span(at[1] + y, at[1] + y + V * 2, at[0] + x, at[0] + x + w, at[2] + H + V * 0.35, at[2] + H + V * 0.35 + 0.05 * s, 'KB', b)


def cube(K, b, at=(0, 0, 0), s=1.0, face=(0, 0, 1), turn=0.0, size=(0.3, 0.28, 0.3)):
    """one bite-size cube (item b): the layers stacked toward `face`, which carries the gold crackling (up, or out to one
    side when the cube lies tipped over). size = across, across, along the layers; a little uneven, never a neat cube"""
    from mathutils import Matrix, Vector
    f = Vector(face).normalized()
    # local z -> face; then spin round the world z
    Rz = Matrix.Rotation(turn, 3, 'Z')
    up = Vector((0, 0, 1))
    Rf = Matrix.Identity(3) if (f - up).length < 1e-6 else up.rotation_difference(f).to_matrix()
    R = Rz @ Rf
    W, D, H = (v * s for v in size)
    C = 0.06 * s
    zc = H / 2 if abs(f.z) > 0.5 else max(W, D) / 2      # stand it on the board
    c = Vector((at[0], at[1], at[2] + zc))
    z = -H / 2
    for share, key in reversed(LAYERS):
        t = share * (H - C)
        K.box(c + R @ Vector((0, 0, z + t / 2)), (W, D, t), key, b, R=R)
        z += t
    K.box(c + R @ Vector((0, 0, z + C / 2)), (W * 1.02, D * 1.02, C), 'KG', b, R=R)
    K.box(c + R @ Vector((W * 0.15, -D * 0.1, z + C + 0.012 * s)), (W * 0.35, D * 0.3, 0.024 * s), 'KB', b, R=R)   # a blister


def crumb(K, b, at, s=1.0, turn=0.0):
    """a crumb of crackling: a small gold chip"""
    K.box((at[0], at[1], at[2] + 0.025 * s), (0.07 * s, 0.06 * s, 0.05 * s), 'KG', b, (0, 0, math.degrees(turn)))


# the seven cubes as they lie in item b: (x, y, which way the crackling faces, turn); the middle one and the back-right
# one show it on top, the rest have tipped over and show it on their outer side
OUT = lambda a: (math.cos(a), math.sin(a), 0)
CUBE_AT = [(0.0, 0.0, (0, 0, 1), 0.3), (0.32, 0.38, (0, 0, 1), 0.1), (-0.3, 0.38, OUT(2.4), 0.0), (-0.48, -0.05, OUT(3.3), 0.0),
           (0.48, -0.05, OUT(0.0), 0.0), (-0.26, -0.44, OUT(4.2), 0.0), (0.26, -0.44, OUT(5.2), 0.0)]
CRUMB_AT = [(-0.62, 0.3), (0.62, 0.3), (0.7, -0.4), (-0.7, -0.4), (0.0, -0.72), (0.12, 0.66), (-0.05, -0.8)]

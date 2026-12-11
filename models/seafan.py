# กัลปังหา (gorgonian sea fan) — ref: r2-4-coral.jpeg (top 4) · flat purple lattice of branches on a short stem
import sys, random
sys.path.insert(0, 'D:/Roblox/food/models')
import reefkit as R

NAME = 'SeaFan'
STUDS = 6.5  # x2 game scale (sea life): real 1.1 m tall -> 6 x 1.1 / 1.02 modelled
PALETTE = dict(V1='a050c8', V2='8a3cb0', V3='c088e0', VD='6a2a8a')
GLOW = set()
rng = random.Random(11)
SIDES = []
for i, dx in enumerate((-1.2, -0.45, 0.0, 0.45, 1.2)):
    m = (dx * dx + 1) ** 0.5
    SIDES.append(R.tree(rng, (0.0, 0.0, 0.16), (dx / m, 0.0, 1 / m), 0.14, 0.03, 4, kids=(2, 3), spread=0.7, shrink=0.86, lift=0.5, plane='xz'))
BONES = [('root', (0, 0, 0), (0, 0, 0.1), None), ('stem', (0, 0, 0), (0, 0, 0.16), 'root')]
for i in range(5):
    BONES.append((f'f{i}', SIDES[i][0][0], SIDES[i][0][1], 'stem'))
PREVIEW = dict(target=(0, 0, 0.5), ortho=1.3, pitch=12, yaw=20, shots=[('Gust', 12)], loop='Idle')


def build(K):
    K.span(-0.04, 0.04, -0.05, 0.05, 0.0, 0.17, 'VD', 'stem')
    K.span(-0.06, 0.06, -0.08, 0.08, 0.0, 0.04, 'V2', 'stem')
    for i, segs in enumerate(SIDES):
        for a, c, w, depth in segs:
            K.limb(a, c, w, w * 0.8, 'V1' if depth > 1 else 'V3' if depth == 0 else 'V2', f'f{i}', w * 0.5)


def idle(f):   # the whole fan rocks forward-back across the current (its flat face catches the water)
    ph = R.TAU * f / 56
    r = {'stem': (3 * R.S(ph), 0, 0)}
    for i in range(5):
        r[f'f{i}'] = (3 * R.S(ph - 0.6 - 0.3 * i), 0, 1.5 * R.S(ph * 0.5 + i))
    return r


def gust(f):
    k = R.EASE(f / 5) * (1 - R.EASE((f - 6) / 22))
    r = idle(f)
    r['stem'] = (r['stem'][0] + 12 * k * R.C(f * 0.5), 0, 0)
    return r


CLIPS = {'Idle': (56, idle), 'Gust': (32, gust)}

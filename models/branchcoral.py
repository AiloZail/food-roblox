# ปะการังกิ่ง (Acropora, staghorn/branching coral) — ref: r2-4-coral.jpeg (top 2) · orange forked branches, paler tips
import sys, random
sys.path.insert(0, 'D:/Roblox/food/models')
import reefkit as R

NAME = 'BranchCoral'
STUDS = 5.5  # x2 game scale (sea life): real 0.8 m tall -> 6 x 0.8 / 0.88 modelled
PALETTE = dict(O1='f08a40', O2='e06e2c', O3='f8b878', OD='b85a20')
GLOW = set()
rng = random.Random(7)
MAIN = []
for i, (ang, lean, z0) in enumerate(((0.3, 0.9, 0.24), (1.5, 0.6, 0.2), (2.6, 1.1, 0.26), (3.8, 0.7, 0.22), (5.0, 1.0, 0.25))):
    d = (lean * R.C(ang), lean * R.S(ang), 1.0)
    m = (d[0] ** 2 + d[1] ** 2 + 1) ** 0.5
    MAIN.append(R.tree(rng, (0.04 * R.C(ang), 0.04 * R.S(ang), z0), (d[0] / m, d[1] / m, 1 / m), 0.24, 0.06, 2, kids=(2, 3), spread=0.75, shrink=0.8, lift=0.9))
BONES = [('root', (0, 0, 0), (0, 0, 0.1), None), ('trunk', (0, 0, 0), (0, 0, 0.24), 'root')]
for i, segs in enumerate(MAIN):
    a, c = segs[0][0], segs[0][1]
    BONES.append((f'b{i}', a, c, 'trunk'))
PREVIEW = dict(target=(0, 0, 0.4), ortho=1.3, pitch=20, shots=[('Gust', 14)], loop='Idle')


def build(K):
    K.span(-0.07, 0.07, -0.07, 0.07, 0.0, 0.26, 'O2', 'trunk')
    K.span(-0.05, 0.05, -0.09, 0.09, 0.0, 0.08, 'OD', 'trunk')
    for i, segs in enumerate(MAIN):
        for a, c, w, depth in segs:
            K.limb(a, c, w, w, 'O1' if depth > 0 else 'O2', f'b{i}', w * 0.6)
            if depth == 0:   # pale growing tip
                tip = tuple(c[j] + (c[j] - a[j]) * 0.12 for j in range(3))
                K.limb(c, tip, w * 0.8, w * 0.8, 'O3', f'b{i}', 0.0)


BS = ['trunk'] + [f'b{i}' for i in range(5)]


def idle(f):
    r = R.sway(f, 64, BS[1:], amp=2.5, lag=1.1)
    r['trunk'] = (0.6 * R.S(R.TAU * f / 64), 0, 0)
    return r


def gust(f):   # a diver's kick wash: every branch bends away, then springs back with a wobble
    k = R.EASE(f / 5) * (1 - R.EASE((f - 6) / 26))
    r = idle(f)
    for i, b in enumerate(BS[1:]):
        r[b] = (r[b][0] + 9 * k + 3 * k * R.S(f * 0.9 + i), r[b][1] + 4 * k * R.S(f * 0.7 + i), 0)
    return r


CLIPS = {'Idle': (64, idle), 'Gust': (36, gust)}

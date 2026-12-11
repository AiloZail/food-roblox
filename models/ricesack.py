# กระสอบข้าวสาร (cloth sack of rice) — ref: H-ingredients.jpeg · cream cloth sack, open rolled-down top showing white rice,
# printed blue band, sags and bulges
import sys, math, random
sys.path.insert(0, 'D:/Roblox/food/models')
import foodkit as F

NAME = 'RiceSack'
STUDS = 4.5  # x1.5 game scale (big ingredient, sits on the floor): real 0.6 m -> 4.5 x 0.6 / 0.6 modelled
PALETTE = dict(CL='e8dcc0', C2='d4c6a4', C3='f2e8d0', SM='b8a888', BB='4a7ac8', B2='3a62a8', RC='fbf6e8', R2='eae0c8', RD='c84a3a')
GLOW = set()
BONES = [('root', (0, 0, 0), (0, 0, 0.05), None), ('sack', (0, 0, 0), (0, 0, 0.35), 'root'), ('top', (0, 0, 0.35), (0, 0, 0.5), 'sack')]
PREVIEW = dict(target=(0, 0, 0.25), ortho=0.9, pitch=25, yaw=-30, shots=[('Plop', 8)], loop='Idle')


def build(K):
    # body: bulging layers, widest at the bottom third
    lay = [(0.0, 0.03, 0.2, 0.15), (0.03, 0.12, 0.25, 0.2), (0.12, 0.24, 0.255, 0.205), (0.24, 0.33, 0.235, 0.185)]
    for i, (z0, z1, ax, ay) in enumerate(lay):
        F.ell(K, ax, ay, z0, z1, 'CL' if i != 0 else 'C2', 'sack', 0.02)
    # printed band and a red rice-grain logo on the front
    F.ell(K, 0.258, 0.208, 0.17, 0.21, 'BB', 'sack', 0.02)
    K.span(-0.21, -0.206, -0.05, 0.05, 0.1, 0.15, 'C3', 'sack')
    for x in (-0.03, 0.0, 0.03):
        K.span(-0.212, -0.208, x - 0.008, x + 0.008, 0.11, 0.14, 'RD', 'sack')
    # side seams
    for sx in (-1, 1):
        K.span(-0.03, 0.03, sx * 0.255 - 0.004, sx * 0.255 + 0.004, 0.04, 0.31, 'SM', 'sack')
    # top: rolled-down cuff, rice heaped inside (own bone: flops)
    F.ell(K, 0.22, 0.175, 0.33, 0.36, 'C2', 'top', 0.02, 0.18, 0.135)
    F.ell(K, 0.235, 0.19, 0.36, 0.39, 'C3', 'top', 0.02, 0.18, 0.135)
    F.ell(K, 0.18, 0.135, 0.33, 0.37, 'RC', 'top', 0.02)
    F.ell(K, 0.13, 0.1, 0.37, 0.4, 'RC', 'top', 0.02)
    F.ell(K, 0.07, 0.05, 0.4, 0.415, 'RC', 'top', 0.02)
    rng = random.Random(2)
    for i in range(14):
        a = rng.uniform(0, math.tau)
        r = rng.uniform(0.04, 0.12)
        x, y = r * math.cos(a), r * 0.77 * math.sin(a)
        z = 0.4 if r < 0.1 else 0.37
        K.span(y - 0.006, y + 0.006, x - 0.01, x + 0.01, z, z + 0.006, 'R2', 'top')
    # grains spilled at the foot
    for x, y in ((-0.12, -0.24), (-0.08, -0.27), (0.1, -0.25), (0.14, -0.22), (0.02, -0.29)):
        K.span(y - 0.004, y + 0.004, x - 0.007, x + 0.007, 0.0, 0.006, 'RC', 'sack')


def idle(f):   # sack breathes and slumps a touch, the cuff flops
    ph = F.TAU * f / 64
    return {'sack': (0.8 * F.S(ph), 0.8 * F.S(ph + 1.5), 0), 'top': (2 * F.S(ph + 0.6), 2 * F.S(ph + 2.1), 0)}


def plop(f):   # tapped: sack hops and lands with a squashy wobble
    u = min(f / 10, 1)
    land = (1 - F.EASE((f - 10) / 14)) if f >= 10 else 0
    return {'root_loc': (0, 0, 0.06 * F.S(math.pi * u)), 'sack': (5 * land * F.S(f * 1.4), 3 * land * F.S(f * 1.1), 0),
            'top': (10 * land * F.S(f * 1.4 - 0.8), 6 * land * F.S(f * 1.1 - 0.8), 0)}


CLIPS = {'Idle': (64, idle), 'Plop': (32, plop)}

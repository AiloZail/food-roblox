# ข้าวสวย (plate of steamed rice) — ref: G-dishes.jpeg col 4 · round white plate, rice moulded into a stepped dome
import sys, math, random
sys.path.insert(0, 'D:/Roblox/food/models')
import foodkit as F

NAME = 'RicePlate'
STUDS = 3.0  # x2 game scale (hand-held dish): real 0.27 m plate -> 6 x 0.27 / 0.54 modelled
PALETTE = dict(PL='e6ecf2', PS='c8d0d8', PR='d6dee6', PB='4a7ac8', RC='fbf3dc', R2='eadcb8', R3='fff8e6')
GLOW = set()
BONES = [('root', (0, 0, 0), (0, 0, 0.05), None), ('plate', (0, 0, 0), (0, 0, 0.05), 'root'), ('rice', (0, 0, 0.05), (0, 0, 0.2), 'plate')]
PREVIEW = dict(target=(0, 0, 0.06), ortho=0.7, pitch=40, shots=[('Serve', 10)], loop='Idle')


def build(K):
    F.plate(K, 0.27, 0.27)
    for i, (r, z0, z1) in enumerate(((0.16, 0.048, 0.08), (0.145, 0.08, 0.11), (0.12, 0.11, 0.135), (0.085, 0.135, 0.152), (0.045, 0.152, 0.162))):
        F.ell(K, r, r, z0, z1, 'RC' if i % 2 == 0 else 'R3', 'rice')
    rng = random.Random(9)
    for i in range(30):   # grains on the steps
        lvl = rng.randrange(4)
        r = (0.16, 0.145, 0.12, 0.085)[lvl] - 0.012
        z = (0.08, 0.11, 0.135, 0.152)[lvl]
        a = rng.uniform(0, math.tau)
        x, y = r * math.cos(a), r * math.sin(a)
        K.span(y - 0.005, y + 0.005, x - 0.009, x + 0.009, z, z + 0.005, 'R2', 'rice')


CLIPS = {'Idle': (48, lambda f: F.simmer(f, 48, ['rice'], 0.5)), 'Serve': (40, lambda f: F.serve(f, ['rice']))}

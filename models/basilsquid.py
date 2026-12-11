# ข้าวกะเพราหมึก (stir-fried squid with holy basil on rice) — ref: G-dishes.jpeg col 3 · round plate, rice mound, brown sauce,
# squid rings, basil leaves, red chili, a little squid head with tentacles
import sys, math, random
sys.path.insert(0, 'D:/Roblox/food/models')
import foodkit as F

NAME = 'BasilSquid'
STUDS = 3.0  # x2 game scale (hand-held dish): real 0.27 m plate -> 6 x 0.27 / 0.54 modelled
PALETTE = dict(PL='e6ecf2', PS='c8d0d8', PR='d6dee6', PB='4a7ac8', RC='fbf3dc', R2='eadcb8', SC='8a5a2a', S2='6e4420', RG='f2e6c8', RI='d8b890',
               BS='3a9a3a', B2='2a7a2c', CR='e03a2a', SQ='c8889a', S3='a86a80')
GLOW = set()
BONES = [('root', (0, 0, 0), (0, 0, 0.05), None), ('plate', (0, 0, 0), (0, 0, 0.05), 'root'),
         ('food', (0, 0, 0.05), (0, 0, 0.14), 'plate'), ('squid', (0.07, 0.06, 0.12), (0.07, 0.06, 0.16), 'food')]
PREVIEW = dict(target=(0, 0, 0.05), ortho=0.7, pitch=45, shots=[('Serve', 10)], loop='Idle')


def ring(K, cx, cy, z, r, b):   # squid ring lying flat: square ring with a pinkish inside edge
    t = 0.014
    for (y0, y1, x0, x1) in ((cy - r, cy - r + t, cx - r, cx + r), (cy + r - t, cy + r, cx - r, cx + r),
                             (cy - r + t, cy + r - t, cx - r, cx - r + t), (cy - r + t, cy + r - t, cx + r - t, cx + r)):
        K.span(y0, y1, x0, x1, z, z + 0.018, 'RG', b)
    K.span(cy - r + t, cy + r - t, cx - r + t, cx + r - t, z, z + 0.004, 'RI', b)


def build(K):
    F.plate(K, 0.27, 0.27)
    # rice mound: stacked discs, grains as small cream bumps
    F.ell(K, 0.2, 0.2, 0.048, 0.07, 'RC', 'food')
    F.ell(K, 0.17, 0.17, 0.07, 0.09, 'RC', 'food')
    rng = random.Random(4)
    for i in range(26):
        a, rr = rng.uniform(0, math.tau), rng.uniform(0.15, 0.19)
        x, y = rr * math.cos(a), rr * math.sin(a)
        K.span(y - 0.006, y + 0.006, x - 0.01, x + 0.01, 0.07 if rr > 0.172 else 0.09, (0.07 if rr > 0.172 else 0.09) + 0.006, 'R2', 'food')
    # sauce pool on top, slightly off-centre
    F.ell(K, 0.13, 0.12, 0.09, 0.1, 'SC', 'food', cx=0.0, cy=0.01)
    F.ell(K, 0.08, 0.07, 0.1, 0.104, 'S2', 'food', cx=-0.02, cy=0.0)
    # squid rings, basil leaves, chili slices
    for cx, cy in ((-0.06, -0.05), (0.04, -0.07), (-0.08, 0.05), (0.01, 0.0)):
        ring(K, cx, cy, 0.104, 0.032, 'food')
    for j, (x, y, a) in enumerate(((0.08, -0.01, 0.4), (-0.02, 0.08, 1.9), (-0.11, -0.01, 3.0), (0.06, 0.09, 5.0), (0.1, -0.08, 2.4))):
        d = (math.cos(a), math.sin(a), 0.15)
        K.limb((x, y, 0.108), (x + 0.05 * d[0], y + 0.05 * d[1], 0.115), 0.032, 0.008, 'BS' if j % 2 else 'B2', 'food', 0.0)
    for x, y, a in ((-0.03, -0.1, 0.8), (0.11, 0.03, 2.2), (-0.05, 0.1, 4.0)):
        K.limb((x, y, 0.108), (x + 0.03 * math.cos(a), y + 0.03 * math.sin(a), 0.112), 0.014, 0.01, 'CR', 'food', 0.0)
    # small squid head with curling tentacles (own bone: wriggles)
    sx, sy = 0.07, 0.06
    K.span(sy - 0.02, sy + 0.02, sx - 0.018, sx + 0.018, 0.104, 0.13, 'SQ', 'squid')
    K.span(sy + 0.02, sy + 0.045, sx - 0.012, sx + 0.012, 0.106, 0.124, 'S3', 'squid')
    for i in range(6):
        a = math.pi * 1.0 + (i - 2.5) * 0.35
        p = (sx + 0.015 * math.cos(a), sy + 0.015 * math.sin(a), 0.106)
        q = (sx + 0.05 * math.cos(a), sy + 0.05 * math.sin(a) - 0.01, 0.108)
        K.limb(p, q, 0.009, 0.009, 'SQ', 'squid', 0.0)
        K.limb(q, (q[0] + 0.012 * math.cos(a + 1.2), q[1] + 0.012 * math.sin(a + 1.2), 0.11), 0.007, 0.007, 'S3', 'squid', 0.0)


CLIPS = {'Idle': (48, lambda f: F.simmer(f, 48, ['food', 'squid'], 0.8)), 'Serve': (40, lambda f: F.serve(f, ['food', 'squid']))}

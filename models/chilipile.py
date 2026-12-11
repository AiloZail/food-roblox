# พริกกอง (pile of fresh bird's-eye chilies, red and green) — ref: H-ingredients.jpeg
import sys, math, random
sys.path.insert(0, 'D:/Roblox/food/models')
import gardenkit as G
import chili as CH

NAME = 'ChiliPile'
STUDS = 6.0  # x2 game scale (ingredient): real 0.2 m pile -> 6 x 0.2 / 0.2 modelled (chili pods drawn ~2x real so they read)
PALETTE = dict(CR='e0302a', C2='b82420', CG='6ac040', CC='3a7a2a', CH='f05a40')
GLOW = set()
# (x, y, z, angle, red, layer bone)
PODS = []
_r = random.Random(8)
for i in range(16):
    lay = 0 if i < 9 else 1 if i < 14 else 2
    rr = (0.085, 0.05, 0.015)[lay] * math.sqrt(_r.random())
    a = _r.uniform(0, math.tau)
    PODS.append((rr * math.cos(a), rr * math.sin(a), (0.0, 0.03, 0.058)[lay], _r.uniform(0, math.tau), _r.random() < 0.65, f'l{lay}'))
BONES = [('root', (0, 0, 0), (0, 0, 0.05), None), ('l0', (0, 0, 0), (0, 0, 0.03), 'root'), ('l1', (0, 0, 0.03), (0, 0, 0.06), 'l0'),
         ('l2', (0, 0, 0.06), (0, 0, 0.09), 'l1')]
PREVIEW = dict(target=(0, 0, 0.04), ortho=0.45, pitch=35, shots=[('Hop', 8)], loop='Idle')


def build(K):
    for x, y, z, a, red, b in PODS:   # pods lie almost flat, pointing out from the centre
        d = (math.cos(a), math.sin(a), 0.12)
        p = (x - 0.05 * d[0], y - 0.05 * d[1], z + 0.016)
        CH.pepper(K, p, d, red, b)
        if red:   # highlight stripe along the top of the pod
            m = G.add(p, d, 0.05)
            K.limb(G.add(p, (0, 0, 0.016), 1), G.add(m, (0, 0, 0.016), 1), 0.012, 0.005, 'CH', b, -0.01)


def idle(f):   # the pile settles and shifts a hair, top pods roll
    ph = G.TAU * f / 48
    return {'l0': (0.4 * G.S(ph), 0, 0), 'l1': (1.2 * G.S(ph + 1), 1.0 * G.S(ph * 2), 0), 'l2': (2.5 * G.S(ph + 2), 2 * G.S(ph * 2 + 1), 3 * G.S(ph))}


def hop(f):    # tapped: layers bounce up one after another
    r = {}
    for i, b in enumerate(('l0', 'l1', 'l2')):
        u = min(max((f - i * 2) / 10, 0), 1)
        r[b] = (6 * G.S(math.pi * u) * (1 if i % 2 else -1), 0, 10 * G.S(math.pi * u) * i)
    r['root_loc'] = (0, 0, 0.03 * G.S(math.pi * min(f / 10, 1)))
    return r


CLIPS = {'Idle': (48, idle), 'Hop': (24, hop)}

# กะเพรากำ (bunch of holy basil tied with twine) — ref: H-ingredients.jpeg · purple stems bundled, twine bow, leafy top, flower spikes
import sys, math, random
sys.path.insert(0, 'D:/Roblox/food/models')
import gardenkit as G

NAME = 'BasilBunch'
STUDS = 6.0  # x2 game scale (ingredient): real 0.3 m -> 6 x 0.3 / 0.3 modelled
PALETTE = dict(L1='6cc844', L2='58b03a', L3='8cd860', VN='9a5a8a', ST='7a4a6a', S2='5e3456', TW='d8b070', T2='b08a48',
               FL='b070c8', F2='8a50a8')
GLOW = set()
STEMS = [(-0.03, -0.02, 0.5), (0.0, 0.02, 0.2), (0.03, -0.01, -0.3), (-0.015, 0.03, 1.3), (0.02, 0.035, -1.0), (0.0, -0.035, 2.4)]
BONES = [('root', (0, 0, 0), (0, 0, 0.05), None), ('bunch', (0, 0, 0.0), (0, 0, 0.14), 'root'),
         ('top0', (0, 0, 0.14), (-0.06, 0.0, 0.3), 'bunch'), ('top1', (0, 0, 0.14), (0.06, 0.0, 0.3), 'bunch')]
PREVIEW = dict(target=(0, 0, 0.14), ortho=0.6, pitch=15, yaw=-30, shots=[('Hop', 10)], loop='Idle')


def build(K):
    rng = random.Random(5)
    for i, (x, y, a) in enumerate(STEMS):   # stems stand in a bundle, cut ends at the bottom, fan open above the tie
        b = 'top0' if x <= 0 else 'top1'
        K.limb((x * 0.6, y * 0.6, 0.0), (x, y, 0.14), 0.016, 0.016, 'ST' if i % 2 else 'S2', 'bunch', 0.0)
        top = (x * 2.4 + 0.05 * math.cos(a), y * 2.4 + 0.05 * math.sin(a), 0.28 + 0.02 * (i % 3))
        K.limb((x, y, 0.14), top, 0.014, 0.014, 'ST', b, 0.0)
        G.leaves_along(K, rng, (x, y, 0.14), top, 7, 0.085, 0.075, rng.choice(('L1', 'L2', 'L3')), 'VN', b, up=0.4, start=0.3, phase=a)
        if i % 2 == 0:
            G.spike(K, top, 0.07, 4, 'FL', 'F2', b)
        else:
            G.leaf(K, top, (0.2, 0.0, 1), 0.06, 0.05, 'L3', None, b)
    # twine: two wraps round the bundle and a bow on the front
    for z, k in ((0.1, 'TW'), (0.118, 'T2')):
        K.span(-0.045, 0.045, -0.045, 0.045, z, z + 0.014, k, 'bunch')
    K.limb((0.0, -0.045, 0.11), (-0.035, -0.06, 0.14), 0.014, 0.01, 'TW', 'bunch', 0.0)
    K.limb((0.0, -0.045, 0.11), (0.035, -0.06, 0.14), 0.014, 0.01, 'TW', 'bunch', 0.0)
    K.limb((0.0, -0.047, 0.108), (-0.02, -0.055, 0.06), 0.01, 0.008, 'T2', 'bunch', 0.0)
    K.limb((0.0, -0.047, 0.108), (0.02, -0.055, 0.065), 0.01, 0.008, 'T2', 'bunch', 0.0)


def idle(f):   # leafy tops nod in a breeze, the bundle sways on its cut ends
    r = G.sway(f, 64, ['top0', 'top1'], amp=4)
    r['bunch'] = (1.5 * G.S(G.TAU * f / 64), 0, 1.5 * G.S(G.TAU * f / 128))
    return r


def hop(f):    # picked up: hops, the tops whip and settle
    up = G.S(math.pi * min(f / 14, 1.0))
    r = {k: (v[0] + w[0], v[1] + w[1], 0) for (k, v), w in zip(G.sway(f, 64, ['top0', 'top1'], 4).items(), G.shake(f, ['top0', 'top1'], 14).values())}
    r['bunch'] = (0, 0, 20 * up)
    r['root_loc'] = (0, 0, 0.08 * up)
    return r


CLIPS = {'Idle': (64, idle), 'Hop': (32, hop)}

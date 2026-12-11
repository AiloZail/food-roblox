# พริก (bird's-eye chili) 3 growth stages — ref: F-garden.jpeg row 2 · sprout, flowering plant with white flowers, bush of red/green chilies
import sys, random, math
sys.path.insert(0, 'D:/Roblox/food/models')
import gardenkit as G

STUDS = 6.5  # x2 game scale (small plant): mature 0.6 m -> 6 x 0.6 / 0.55 modelled; same for all stages
PALETTE = dict(L1='4aac44', L2='3a943a', L3='6cc858', VN='3a7a34', ST='4a8a2e', FW='f6f6f0', FY='f0d040', CR='e0302a',
               C2='b82420', CG='6ac040', CC='3a7a2a', SO='5a3a22')
GLOW = set()


def make(stage):
    rng = random.Random(21 + stage)
    if stage == 1:
        br = [((0, 0, 0), (0, 0, 0.1), 'stem', 3, 0.06, 0.045)]
    elif stage == 2:
        br = [((0, 0, 0), (0, 0, 0.3), 'stem', 6, 0.12, 0.07)]
        for i, (dx, dy, z0, z1) in enumerate(((0.12, 0.02, 0.1, 0.3), (-0.11, 0.05, 0.12, 0.32), (0.0, -0.12, 0.08, 0.27))):
            br.append(((0, 0, z0), (dx, dy, z1), f'b{i}', 4, 0.11, 0.065))
    else:
        br = [((0, 0, 0), (0, 0, 0.36), 'stem', 6, 0.12, 0.07)]
        for i, (dx, dy, z0, z1) in enumerate(((0.16, 0.03, 0.1, 0.36), (-0.15, 0.06, 0.12, 0.38), (0.03, -0.16, 0.08, 0.33),
                                               (-0.05, 0.16, 0.14, 0.4), (0.12, -0.12, 0.16, 0.42))):
            br.append(((0, 0, z0), (dx, dy, z1), f'b{i}', 6, 0.11, 0.065))
    bones = [('root', (0, 0, 0), (0, 0, 0.05), None)]
    for a, c, b, *_ in br:
        bones.append((b, a, c, 'root' if b == 'stem' else 'stem'))
    return br, bones, rng


def flower(K, p, bone):
    s = 0.012
    K.span(p[1] - s * 2.2, p[1] + s * 2.2, p[0] - s, p[0] + s, p[2], p[2] + s, 'FW', bone)
    K.span(p[1] - s, p[1] + s, p[0] - s * 2.2, p[0] + s * 2.2, p[2] + 0.002, p[2] + s - 0.002, 'FW', bone)
    K.span(p[1] - s * 0.6, p[1] + s * 0.6, p[0] - s * 0.6, p[0] + s * 0.6, p[2] + s, p[2] + s * 1.6, 'FY', bone)


def pepper(K, p, d, red, bone):
    """chili pod pointing along d: green cap, 2 tapering body pieces, tip"""
    d = G.norm(d)
    cap = G.add(p, d, 0.02)
    m = G.add(cap, d, 0.05)
    t = G.add(m, d, 0.04)
    k1, k2 = ('CR', 'C2') if red else ('CG', 'CC')
    K.limb(p, cap, 0.026, 0.026, 'CC', bone, 0.0)
    K.limb(cap, m, 0.032, 0.032, k1, bone, 0.0)
    K.limb(m, t, 0.022, 0.022, k1, bone, 0.0)
    K.limb(t, G.add(t, d, 0.015), 0.012, 0.012, k2, bone, 0.0)


def build_stage(K, stage):
    br, _, rng = make(stage)
    K.span(-0.03, 0.03, -0.03, 0.03, 0.0, 0.012, 'SO', 'stem')
    if stage == 1:   # two round seed leaves + first true leaf
        G.stem(K, (0, 0, 0), (0, 0, 0.1), 0.018, 'ST', 'stem')
        G.leaf(K, (0, 0, 0.1), (1, 0.1, 0.5), 0.07, 0.05, 'L3', None, 'stem')
        G.leaf(K, (0, 0, 0.1), (-1, -0.1, 0.5), 0.07, 0.05, 'L3', None, 'stem')
        G.leaf(K, (0, 0, 0.07), (0.1, 1, 0.3), 0.05, 0.04, 'L1', None, 'stem')
        return
    for a, c, b, n, L, w in br:
        G.stem(K, a, c, 0.022 if b == 'stem' else 0.016, 'ST', b)
        G.leaves_along(K, rng, a, c, n, L, w, rng.choice(('L1', 'L2', 'L1')), 'VN', b, up=0.15, start=0.4)
        if stage == 2:
            flower(K, G.add(c, (0, 0, 0.005)), b)
        else:
            for j in range(3):   # chilies stick up and out round the branch tip
                ang = rng.uniform(0, math.tau)
                p = G.add(c, (0.03 * math.cos(ang), 0.03 * math.sin(ang), -0.02 * j))
                pepper(K, p, (0.5 * math.cos(ang), 0.5 * math.sin(ang), 1.0), j != 1 or rng.random() < 0.4, b)
            if b == 'b1':
                flower(K, G.add(c, (0.0, 0.03, 0.0)), b)


def clips(stage):
    br, bones, _ = make(stage)
    names = [b[0] for b in bones[1:]]
    return {'Idle': (64, lambda f: G.sway(f, 64, names, amp=3.0)),
            'Rustle': (32, lambda f: {k: (v[0] + w[0], v[1] + w[1], 0) for (k, v), w in
                                      zip(G.sway(f, 64, names).items(), G.shake(f, names).values())})}

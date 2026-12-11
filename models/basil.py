# กะเพรา (holy basil) 3 growth stages — ref: F-garden.jpeg row 1 · purple stems, green leaves with purple veins, purple flower spikes
# One file, three models: set STAGE via the module name basil1/basil2/basil3 (thin wrappers below import this).
import sys, random
sys.path.insert(0, 'D:/Roblox/food/models')
import gardenkit as G

STUDS = 5.4  # x2 game scale (small plant): mature 0.45 m -> 6 x 0.45 / 0.5 modelled; same for all stages so it grows
PALETTE = dict(L1='6cc844', L2='58b03a', L3='8cd860', VN='9a5a8a', ST='6a3a5a', SG='5a8a3a', FL='b070c8', F2='8a50a8', SO='5a3a22')
GLOW = set()


def make(stage):
    rng = random.Random(3 + stage)
    if stage == 1:
        br = [((0, 0, 0), (0, 0, 0.11), 'stem', 4, 0.07, 0.05, False)]
    elif stage == 2:
        br = [((0, 0, 0), (0, 0, 0.32), 'stem', 8, 0.1, 0.065, False),
              ((0, 0, 0.1), (0.1, 0.03, 0.26), 'b0', 6, 0.09, 0.06, False),
              ((0, 0, 0.14), (-0.09, 0.06, 0.28), 'b1', 6, 0.09, 0.06, False),
              ((0, 0, 0.12), (0.02, -0.1, 0.25), 'b2', 4, 0.09, 0.06, False)]
    else:
        br = [((0, 0, 0), (0, 0, 0.4), 'stem', 10, 0.1, 0.082, True)]
        for i, (dx, dy, z0, z1) in enumerate(((0.16, 0.04, 0.08, 0.32), (-0.15, 0.07, 0.1, 0.34), (0.05, -0.16, 0.09, 0.3),
                                               (-0.06, 0.17, 0.12, 0.36), (0.14, -0.12, 0.14, 0.38))):
            br.append(((0, 0, z0), (dx, dy, z1), f'b{i}', 8, 0.09, 0.08, True))
    bones = [('root', (0, 0, 0), (0, 0, 0.05), None)]
    for a, c, b, *_ in br:
        bones.append((b, a, c, 'root' if b == 'stem' else 'stem'))
    return br, bones, rng


def build_stage(K, stage):
    br, _, rng = make(stage)
    K.span(-0.03, 0.03, -0.03, 0.03, 0.0, 0.012, 'SO', 'stem')   # little soil mound
    for a, c, b, n, L, w, fl in br:
        G.stem(K, a, c, 0.022 if b == 'stem' else 0.016, 'ST' if stage > 1 else 'SG', b)
        G.leaves_along(K, rng, a, c, n, L, w, rng.choice(('L1', 'L2', 'L1', 'L3')), 'VN' if stage > 1 else None, b, start=0.35)
        if fl:
            G.spike(K, c, 0.12, 5, 'FL', 'F2', b)
        else:   # bud of leaves on the tip
            G.leaf(K, c, (0.3, 0.0, 1), L * 0.6, w * 0.7, 'L3', None, b)
            G.leaf(K, c, (-0.3, 0.0, 1), L * 0.6, w * 0.7, 'L3', None, b)


def clips(stage):
    br, bones, _ = make(stage)
    names = [b[0] for b in bones[1:]]
    return {'Idle': (64, lambda f: G.sway(f, 64, names, amp=3.0)),
            'Rustle': (32, lambda f: {k: (v[0] + w[0], v[1] + w[1], 0) for (k, v), w in
                                      zip(G.sway(f, 64, names).items(), G.shake(f, names).values())})}

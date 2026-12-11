# มะนาว (lime tree) 3 growth stages — ref: F-garden.jpeg row 3 · sapling, leafy tree with blocky canopy, tree with limes
import sys, random, math
sys.path.insert(0, 'D:/Roblox/food/models')
import gardenkit as G

STUDS = 9.0  # x1.5 game scale (big: tree): mature 2.1 m -> 4.5 x 2.1 / 1.05 modelled; same for all stages
PALETTE = dict(T1='7a5030', T2='5e3c22', T3='94643c', G1='3a9a40', G2='2e8034', G3='54b04c', G4='266a2c', LM='a8d838', LH='d0ec70',
               LS='5a8a20', SO='5a3a22')
GLOW = set()


def make(stage):
    if stage == 1:
        bones = [('root', (0, 0, 0), (0, 0, 0.05), None), ('trunk', (0, 0, 0), (0, 0, 0.42), 'root')]
    else:
        bones = [('root', (0, 0, 0), (0, 0, 0.05), None), ('trunk', (0, 0, 0), (0, 0, 0.45), 'root'),
                 ('canopy', (0, 0, 0.45), (0, 0, 0.95), 'trunk')]
    return bones


# canopy blocks: (cx, cy, z0, half x, half y, height, key) — stacked, offset, every size distinct so no faces line up
BLOCKS = [(0.0, 0.0, 0.5, 0.33, 0.31, 0.22, 'G2'), (0.0, 0.0, 0.72, 0.25, 0.235, 0.14, 'G1'), (0.0, 0.0, 0.86, 0.13, 0.125, 0.08, 'G3'),
          (0.27, 0.05, 0.56, 0.13, 0.145, 0.17, 'G1'), (-0.265, -0.03, 0.55, 0.14, 0.155, 0.18, 'G3'),
          (0.04, 0.255, 0.57, 0.155, 0.12, 0.165, 'G3'), (-0.03, -0.26, 0.58, 0.165, 0.125, 0.155, 'G1'),
          (0.18, -0.17, 0.7, 0.1, 0.095, 0.1, 'G3'), (-0.17, 0.16, 0.69, 0.105, 0.11, 0.11, 'G1'), (0.0, 0.0, 0.46, 0.2, 0.19, 0.045, 'G4')]
LIMES = [(0.44 * math.cos(a), 0.44 * math.sin(a), z) for a, z in ((0.2, 0.6), (1.0, 0.66), (1.9, 0.58), (2.7, 0.68), (3.5, 0.6),
                                                                  (4.3, 0.66), (5.1, 0.59), (5.8, 0.7))]
LIMES += [(0.06, 0.05, 0.98), (0.27, 0.06, 0.465), (-0.2, 0.18, 0.465), (0.05, -0.27, 0.465)]


def build_stage(K, stage):
    K.span(-0.06, 0.06, -0.06, 0.06, 0.0, 0.015, 'SO', 'trunk')
    if stage == 1:   # thin sapling, three twigs each with a little 2-block leaf tuft
        G.stem(K, (0, 0, 0), (0, 0, 0.42), 0.03, 'T1', 'trunk')
        for (dx, dy, z0, z1) in ((0.1, 0.02, 0.2, 0.3), (-0.09, 0.04, 0.26, 0.36), (0.01, -0.08, 0.3, 0.4)):
            G.stem(K, (0, 0, z0), (dx, dy, z1), 0.02, 'T3', 'trunk')
            K.span(dy - 0.045, dy + 0.045, dx - 0.05, dx + 0.05, z1, z1 + 0.035, 'G2', 'trunk')
            K.span(dy - 0.028, dy + 0.028, dx - 0.03, dx + 0.03, z1 + 0.035, z1 + 0.055, 'G3', 'trunk')
        K.span(-0.04, 0.04, -0.045, 0.045, 0.42, 0.455, 'G2', 'trunk')
        K.span(-0.025, 0.025, -0.027, 0.027, 0.455, 0.475, 'G3', 'trunk')
        return
    # trunk with root flare and a fork into the canopy
    K.span(-0.05, 0.05, -0.05, 0.05, 0.0, 0.42, 'T1', 'trunk')
    K.span(-0.035, 0.035, 0.05, 0.065, 0.06, 0.38, 'T2', 'trunk')        # bark ridges + knots
    K.span(0.05, 0.062, -0.02, 0.03, 0.1, 0.33, 'T2', 'trunk')
    K.span(-0.062, -0.05, -0.03, 0.015, 0.16, 0.3, 'T3', 'trunk')
    K.span(-0.02, 0.025, -0.062, -0.05, 0.22, 0.26, 'T2', 'trunk')
    K.span(-0.08, 0.08, -0.08, 0.08, 0.0, 0.05, 'T2', 'trunk')
    for sx, sy in ((1, 0), (-1, 0), (0, 1), (0, -1)):                  # root flare
        K.span(sy * 0.08 - 0.025 if sy else -0.025, sy * 0.08 + 0.025 if sy else 0.025,
               sx * 0.08 - 0.025 if sx else -0.025, sx * 0.08 + 0.025 if sx else 0.025, 0.0, 0.03, 'T3', 'trunk')
    for d in ((0.14, 0.05, 0.56), (-0.13, -0.04, 0.55), (0.03, 0.14, 0.57)):
        G.stem(K, (0, 0, 0.38), d, 0.045, 'T1', 'trunk')
    for n, (cx, cy, z0, hx, hy, h, k) in enumerate(BLOCKS):
        K.span(cy - hy, cy + hy, cx - hx, cx + hx, z0, z0 + h, k, 'canopy')
        if h < 0.09:
            continue
        pk = 'G4' if k == 'G3' else 'G3'
        for j, (fx, fz) in enumerate(((-0.45, 0.3), (0.35, 0.62))):   # leaf-shade patches on every side face
            zz = z0 + h * fz
            px = cx + hx * fx
            K.span(cy - hy - 0.006, cy - hy, px - 0.035, px + 0.035, zz - 0.025, zz + 0.025, pk, 'canopy')
            K.span(cy + hy, cy + hy + 0.006, px - 0.03 + 0.01 * j, px + 0.03, zz - 0.02, zz + 0.03, pk, 'canopy')
            py = cy + hy * fx
            K.span(py - 0.035, py + 0.035, cx - hx - 0.006, cx - hx, zz - 0.02, zz + 0.025, pk, 'canopy')
            K.span(py - 0.03, py + 0.035, cx + hx, cx + hx + 0.006, zz - 0.025, zz + 0.02, pk, 'canopy')
    if stage == 3:
        for x, y, z in LIMES:
            K.span(y - 0.035, y + 0.035, x - 0.035, x + 0.035, z - 0.035, z + 0.035, 'LM', 'canopy')
            K.span(y - 0.02, y + 0.02, x - 0.039, x - 0.034, z + 0.0, z + 0.022, 'LH', 'canopy')   # shine
            K.span(y - 0.008, y + 0.008, x - 0.008, x + 0.008, z + 0.035, z + 0.05, 'LS', 'canopy')


def clips(stage):
    names = [b[0] for b in make(stage)[1:]]
    return {'Idle': (80, lambda f: G.sway(f, 80, names, amp=1.6, lag=1.0)),
            'Rustle': (32, lambda f: {k: (v[0] + w[0], v[1] + w[1], 0) for (k, v), w in
                                      zip(G.sway(f, 80, names, amp=1.6).items(), G.shake(f, names, amp=5).values())})}

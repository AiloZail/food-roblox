# ชั้นเครื่องปรุงข้างเตา (prompt 38, user passed A and D 2026-12-15) — ref: design/refs/kitchen/spice-rack-A.webp, the bottles also in
# spice-rack-D-items.webp. Teak rack, two shelves, stepped sides, a stud rail before each; nine things on it, every one its own
# bone (head at its foot) so the game can lift and tip it alone. Units are studs, Z up, front = -Y.
import math

NAME = 'SpiceRack'
STUDS = 1.0
PALETTE = dict(
    T1='b9773a', T2='a5662f', T3='c88748', TR='c58243', TD='8a5326',       # teak: three planks, rail, dark edge
    GA='c9e3ea', LW='f4f2ee', LB='9a6a42', LR='d8302a',                     # glass, label bands
    DS='1e1a1c', FS='e2761c', F2='f0983c', OY='3f2217', OL='ecd968', O2='d9c04c', CS='dd4a1e', C2='ee6a38',
    BK='2a2a2e', RC='d42a2a', GC='2f8f3e',
    PP='b6a68c', SW='f5f5f7', ST='b4b8be', S4='565b63', LI='3fa3dc', L2='6bbce8', SP='7d5a6e', S6='93707f', GR='c3b6bb', SN='cbb592',
)
GLOW = set()
NOSTUD = set(PALETTE) - {'T1', 'T2', 'T3', 'TR', 'TD', 'LI', 'L2'}
W, SIDE, BACK, H = 1.6, 0.14, 0.5, 2.7
LOW, HIGH = 0.24, 1.74                                                      # the shelves' tops
# name -> x on its shelf; y middle
ROW1 = dict(soy=-1.15, fish=-0.575, oyster=0.0, oil=0.575, chili=1.15)
ROW2 = dict(pepper=-1.06, msg=-0.42, salt=0.3, paste=1.02)
AT = {n: (x, -0.02, LOW) for n, x in ROW1.items()} | {n: (x, 0.1, HIGH) for n, x in ROW2.items()}
BONES = [('root', (0, 0, 0), (0, 0, 0.1), None)] + [(n, p, (p[0], p[1], p[2] + 0.1), 'root') for n, p in AT.items()]
PREVIEW = dict(target=(0, 0, 1.35), ortho=4.0, pitch=22, shots=[], loop='Idle')


def planks(K, y0, y1, x0, x1, z0, z1, seed, along='x'):
    """a wooden face: rows of planks in three tones with staggered joints"""
    n = max(1, round((z1 - z0) / 0.18))
    h = (z1 - z0) / n
    for i in range(n):
        a, b = z0 + i * h, z0 + (i + 1) * h
        lo, hi = (x0, x1) if along == 'x' else (y0, y1)
        cut = lo + (hi - lo) * (0.3, 0.62, 0.45)[(i + seed) % 3]
        for j, (p, q) in enumerate(((lo, cut), (cut, hi))):
            k = ('T1', 'T2', 'T3', 'T1')[(i * 2 + j + seed) % 4]
            if along == 'x':
                K.span(y0, y1, p, q, a, b, k, 'root')
            else:
                K.span(p, q, x0, x1, a, b, k, 'root')


def rnd(K, b, r, z0, z1, k):
    """a round slice of a bottle: five columns, stepped like the ref, no overlap"""
    x, y, z = AT[b]
    for x0, x1, d in ((-0.45, 0.45, 1), (0.45, 0.8, 0.8), (-0.8, -0.45, 0.8), (0.8, 1, 0.45), (-1, -0.8, 0.45)):
        K.span(y - d * r, y + d * r, x + x0 * r, x + x1 * r, z + z0, z + z1, k, b)


def sq(K, b, w, z0, z1, k, c=0.06):
    """a square slice with cut corners (the tubs)"""
    x, y, z = AT[b]
    K.span(y - w, y + w, x - w + c, x + w - c, z + z0, z + z1, k, b)
    for s in (-1, 1):
        K.span(y - w + c, y + w - c, *sorted((x + s * (w - c), x + s * w)), z + z0, z + z1, k, b)


def slices(K, b, rows):
    z = 0
    for r, top, k in rows:
        rnd(K, b, r, z, top, k)
        z = top


def holes(K, b, z):
    x, y, z0 = AT[b]
    for dx, dy in ((0, 0), (0.07, 0.04), (-0.07, 0.04), (0.04, -0.07), (-0.04, -0.07)):
        K.span(y + dy - 0.014, y + dy + 0.014, x + dx - 0.014, x + dx + 0.014, z0 + z - 0.01, z0 + z + 0.02, 'S4', b)


def build(K):
    span = K.span
    # sides: deep at the foot, stepping back to the middle, and again at the top
    prof = [(0.12, 0.7, -0.5), (0.7, 0.8, -0.42), (0.8, 0.9, -0.34), (0.9, 2.12, -0.26), (2.12, 2.27, -0.16), (2.27, 2.42, -0.04),
            (2.42, 2.57, 0.1), (2.57, H, 0.24)]
    for s in (-1, 1):
        x0, x1 = sorted((s * (W - SIDE), s * W))
        for i, (z0, z1, f) in enumerate(prof):
            planks(K, f, BACK, x0, x1, z0, z1, i + (s > 0), 'y')
        for y0, y1 in ((-0.5, -0.28), (0.28, 0.5)):
            span(y0, y1, *sorted((s * (W - 0.26), s * W)), 0, 0.12, 'TD', 'root')
    i = W - SIDE
    # shelves, the boards behind them, the rails before them
    span(-0.5, BACK, -i, i, 0.12, LOW, 'T3', 'root')
    span(-0.26, BACK, -i, i, HIGH - 0.12, HIGH, 'T3', 'root')
    planks(K, BACK - 0.1, BACK, -i, i, LOW, 0.6, 1)
    planks(K, BACK - 0.1, BACK, -i, i, HIGH, H, 0)
    span(-0.5, -0.41, -i, i, 0.5, 0.6, 'TR', 'root')
    span(-0.26, -0.17, -i, i, HIGH + 0.22, HIGH + 0.31, 'TR', 'root')
    # bottom shelf
    slices(K, 'soy', [(.21, .04, 'GA'), (.24, .2, 'DS'), (.265, .6, 'LB'), (.24, .72, 'DS'), (.2, .79, 'DS'), (.15, .86, 'DS'),
                      (.1, 1.0, 'GA'), (.135, 1.18, 'BK')])
    slices(K, 'fish', [(.2, .04, 'GA'), (.225, .14, 'FS'), (.25, .46, 'LW'), (.18, .56, 'F2'), (.21, .64, 'FS'), (.235, .84, 'FS'),
                       (.18, .92, 'F2'), (.11, 1.0, 'GA'), (.135, 1.17, 'RC')])
    slices(K, 'oyster', [(.24, .04, 'GA'), (.26, .14, 'OY'), (.28, .24, 'LW'), (.28, .4, 'LR'), (.28, .5, 'LW'), (.26, .66, 'OY'),
                         (.21, .74, 'OY'), (.155, .8, 'OY'), (.11, .86, 'GA'), (.145, 1.03, 'RC')])
    slices(K, 'oil', [(.22, .05, 'O2'), (.255, .16, 'OL'), (.23, .2, 'O2'), (.255, .31, 'OL'), (.23, .35, 'O2'), (.255, .46, 'OL'),
                      (.2, .5, 'O2'), (.19, .6, 'OL'), (.2, .64, 'O2'), (.255, .77, 'OL'), (.23, .81, 'O2'), (.255, .92, 'OL'),
                      (.2, 1.0, 'O2'), (.13, 1.07, 'GA'), (.135, 1.25, 'RC')])
    slices(K, 'chili', [(.2, .04, 'GA'), (.225, .16, 'CS'), (.25, .5, 'LW'), (.225, .64, 'CS'), (.19, .71, 'C2'), (.145, .79, 'CS'),
                        (.105, .9, 'CS'), (.09, 1.04, 'GA'), (.13, 1.22, 'GC')])
    # top shelf
    for b, k, cap in (('pepper', 'PP', 'ST'), ('msg', 'SW', 'RC')):
        slices(K, b, [(.2, .04, 'GA'), (.19, .18, k), (.175, .32, k), (.155, .46, 'GA'), (.17, .63, cap)])
        holes(K, b, .63)
    sq(K, 'salt', .24, 0, .04, 'GA')
    sq(K, 'salt', .26, .04, .3, 'SW')
    sq(K, 'salt', .25, .3, .38, 'GA')
    sq(K, 'salt', .3, .38, .54, 'LI')
    sq(K, 'salt', .2, .54, .57, 'L2')
    sq(K, 'paste', .24, 0, .04, 'GR')
    sq(K, 'paste', .26, .04, .32, 'SP')
    x, y, z = AT['paste']
    r = 0.3                                                                  # the rim: four walls round the paste
    for y0, y1, x0, x1 in ((-r, -r + .07, -r + .05, r - .05), (r - .07, r, -r + .05, r - .05),
                           (-r + .07, r - .07, -r, -r + .07), (-r + .07, r - .07, r - .07, r)):
        span(y + y0, y + y1, x + x0, x + x1, z + .32, z + .44, 'GR', 'paste')
    span(y - .23, y + .23, x - .23, x + .23, z + .32, z + .37, 'S6', 'paste')
    span(y - .1, y + .12, x - .16, x + .08, z + .37, z + .41, 'SP', 'paste')
    K.limb((x + .02, y, z + .36), (x + .3, y - .04, z + .72), .07, .05, 'SN', 'paste')


CLIPS = {'Idle': (12, lambda f: {})}

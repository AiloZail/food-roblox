"""fresh market stall, part VEG: the greens and dry goods counter (slots 1-10, x from -X to SEA). From 2: a counter of
open wooden crates with produce inside, stepped crate shelves behind it with baskets, sacks and jars on top. From 1: a
blue plastic sheet draped over the counter front in loose folds, plastic crates at the -X end. Each slot keeps its own
woven basket (the game sets the goods in it). Nothing is laid on a grid: widths, heights, tilts and fills all vary."""
import math, os, random, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from fm_common import *

POSTS = (-X - 0.05, -X + 4.3 * SLOT)                                        # fm_frame's back posts stand at y 0.5 here


def pieces(rng, x0, x1, lo, hi):
    """split x0..x1 into random lengths lo..hi (no tiny tail); bounded loop"""
    out, x = [], x0
    for _ in range(200):
        if x >= x1 - 1e-6:
            break
        w = min(rng.uniform(lo, hi), x1 - x)
        if x1 - (x + w) < lo * 0.6:
            w = x1 - x
        out.append((x, x + w))
        x += w
    return out


def rbox(K, cx, cy, a, dx, dy, z, size, k, rot=(0, 0, 0)):
    """box at offset (dx, dy) from (cx, cy) turned a degrees about z with it"""
    c, s = math.cos(math.radians(a)), math.sin(math.radians(a))
    K.box((cx + dx * c - dy * s, cy + dx * s + dy * c, z), size, k, 'root', (rot[0], rot[1], a + rot[2]))


def weave(K, cx, cy, z0, z1, r, n, k, t=0.03, a0=0.0):
    """n-sided basket wall of tilted-free plates, one per side"""
    L = 2 * (r + t / 2) * math.tan(math.pi / n) + 0.01
    for i in range(n):
        a = a0 + TAU * i / n
        K.box((cx + r * math.cos(a), cy + r * math.sin(a), (z0 + z1) / 2), (t, L, z1 - z0), k, 'root', (0, 0, math.degrees(a)))


def heap(K, rng, cx, cy, z, r, keys, size, n, lift=0.5, sx=1.0):
    """produce mounded higher in the middle: a chunky core in the produce colour, loose pieces turned every way on it"""
    m = size[2] * 1.1
    K.box((cx, cy, z + m / 2), (2 * r * sx * 0.9, 2 * r * 0.85, m), keys[-1], 'root', (0, 0, rng.uniform(-4, 4)))
    for i in range(max(3, round(n * 0.7))):
        a, rr = rng.uniform(0, TAU), r * math.sqrt(rng.uniform(0.15, 1))
        s = [d * rng.uniform(0.85, 1.15) for d in size]
        K.box((cx + rr * math.cos(a) * sx, cy + rr * math.sin(a), z + m * 0.8 + s[2] / 2 + (r - rr) * lift), s, keys[i % len(keys)], 'root',
              (rng.uniform(-25, 25), rng.uniform(-25, 25), rng.uniform(0, 180)))


def fill(K, rng, kind, cx, cy, z, r, sx=1.0):
    u = rng.uniform
    if kind == 'greens':                                                     # leaf bunches lean out of the middle
        n = 6
        for i in range(n):
            a = TAU * i / n + u(-0.3, 0.3)
            K.box((cx + r * 0.45 * math.cos(a), cy + r * 0.45 * math.sin(a), z + 0.06), (0.05, u(0.08, 0.11), u(0.13, 0.17)),
                  ('VG', 'V2', 'G3')[i % 3], 'root', (u(25, 40), 0, math.degrees(a) - 90))
        K.box((cx, cy, z + 0.07), (0.08, 0.08, 0.13), 'V2', 'root', (u(-8, 8), u(-8, 8), u(0, 90)))
    elif kind == 'cabbage':
        for i in range(3):
            a = TAU * i / 3 + u(-0.4, 0.4)
            c = (cx + r * 0.45 * math.cos(a), cy + r * 0.45 * math.sin(a), z + 0.065)
            K.box(c, (0.13, 0.13, 0.12), ('V2', 'G2', 'V2')[i], 'root', (u(-12, 12), u(-12, 12), u(0, 90)))
            K.box((c[0], c[1], c[2] + 0.02), (0.15, 0.09, 0.07), 'VG', 'root', (u(-15, 15), 0, u(0, 180)))
    elif kind == 'lemongrass':                                               # stalks laid along x, leafy tips one end
        for i in range(5):
            y = cy + (i - 2) * 0.03 + u(-0.01, 0.01)
            zz = z + 0.03 + (2 - abs(i - 2)) * 0.02
            rz = u(-8, 8)
            K.box((cx - 0.04, y, zz), (0.3, 0.03, 0.03), 'LM', 'root', (0, u(-4, 4), rz))
            K.box((cx + 0.16, y, zz + 0.015), (0.14, 0.035, 0.02), 'G2', 'root', (0, u(-12, -4), rz))
        K.box((cx - 0.03, cy, z + 0.05), (0.025, 0.16, 0.07), 'MB', 'root', (0, 0, u(-6, 6)))   # twine
    else:
        keys, size, n = {'chili': (('CR', 'TM', 'CR'), (0.07, 0.025, 0.025), 12), 'lime': (('LM', 'L2'), (0.05, 0.05, 0.05), 8),
                         'garlic': (('CW', 'AW'), (0.055, 0.055, 0.05), 8), 'shallot': (('LD', 'SR', 'RD'), (0.045, 0.045, 0.05), 9),
                         'tomato': (('TM', 'CR'), (0.06, 0.06, 0.055), 8), 'ginger': (('MA', 'MB', 'FG'), (0.08, 0.04, 0.035), 8),
                         'potato': (('MB', 'MA'), (0.07, 0.06, 0.055), 7), 'egg': (('CW', 'AW'), (0.04, 0.04, 0.05), 9)}[kind]
        heap(K, rng, cx, cy, z, r, keys, size, max(4, round(n * min(0.8, 0.4 + 0.1 * sx))), sx=sx)


def basket(K, rng, cx, cy, z, r, kind, n=8):
    """small round display basket heaped with one kind of produce"""
    a0 = rng.uniform(0, 1)
    K.box((cx, cy, z + 0.015), (r * 1.5, r * 1.5, 0.03), 'BD', 'root', (0, 0, math.degrees(a0)))
    weave(K, cx, cy, z, z + rng.uniform(0.06, 0.08), r, 7, 'BA', a0=a0)
    fill(K, rng, kind, cx, cy, z + 0.03, r * 0.8)


def sack(K, rng, cx, cy, z, top):
    """plump burlap sack, its mouth rolled down over a heap of rice, beans or dried chili"""
    a, h, w = rng.uniform(0, 45), rng.uniform(0.22, 0.28), rng.uniform(0.2, 0.24)
    lean = (rng.uniform(-3, 3), rng.uniform(-3, 3), 0)
    rbox(K, cx, cy, a, 0, 0, z + h * 0.45, (w, w, h * 0.9), 'MA', lean)
    rbox(K, cx, cy, a + 45, 0, 0, z + h * 0.45, (w * 0.95, w * 0.95, h * 0.8), 'MA', lean)
    rbox(K, cx, cy, a + 22, 0, 0, z + h * 0.9, (w * 1.05, w * 1.05, 0.07), 'MB', (lean[0] + 5, lean[1], 0))   # rolled mouth
    heap(K, rng, cx, cy, z + h * 0.9, w * 0.3, top, (0.05, 0.05, 0.04), 3, lift=0.3)


def jar(K, rng, cx, cy, z, k):
    h = rng.uniform(0.12, 0.16)
    a = rng.uniform(0, 45)
    rbox(K, cx, cy, a, 0, 0, z + h / 2, (0.09, 0.09, h), k)
    rbox(K, cx, cy, a + 45, 0, 0, z + h * 0.5, (0.1, 0.1, h * 0.7), k)         # eight-sided body
    rbox(K, cx, cy, a, 0, 0, z + h + 0.015, (0.08, 0.08, 0.03), 'CL')         # lid


def can(K, rng, cx, cy, z):
    h = 0.1
    a = rng.uniform(0, 45)
    rbox(K, cx, cy, a, 0, 0, z + h / 2, (0.07, 0.07, h), 'S3')
    rbox(K, cx, cy, a, 0, 0, z + h / 2, (0.08, 0.08, h * 0.5), rng.choice(('PB', 'CR', 'LY')))   # label band


def pcrate(K, rng, cx, cy, z, a, k, k2, w=0.42, d=0.3, h=0.24, kind=None):
    """plastic market crate, turned a little: body, slat bands on all sides, a thicker top rim, goods heaped inside"""
    rbox(K, cx, cy, a, 0, 0, z + h / 2, (w, d, h), k)
    for i in range(2):
        rbox(K, cx, cy, a, 0, 0, z + 0.06 + i * 0.08, (w - 0.08, d + 0.024, 0.035), k2)
        rbox(K, cx, cy, a, 0, 0, z + 0.06 + i * 0.08 + 0.002, (w + 0.024, d - 0.08, 0.035), k2)
    rbox(K, cx, cy, a, 0, 0, z + h - 0.01, (w + 0.016, d + 0.016, 0.03), k)
    if kind:
        c, s = math.cos(math.radians(a)), math.sin(math.radians(a))
        for j in (-1, 1):
            fill(K, rng, kind, cx + j * w * 0.22 * c, cy + j * w * 0.22 * s, z + h - 0.06, 0.1)


def wood_crate(K, rng, x0, x1, y0, y1, z0, z1, kind, back=None):
    """open wooden crate lying with its mouth to the front (-y): dark inside, a rail round the mouth, goods inside"""
    span, u = K.span, rng.uniform
    k, k2 = rng.choice((('W1', 'W2'), ('W4', 'W2'), ('W2', 'W1'), ('W4', 'W1')))
    span(y0 + 0.13, back or y1, x0 + 0.02, x1 - 0.02, z0 + 0.02, z1 - 0.02, 'W3', 'root')           # dark inside
    t = u(0.035, 0.05)
    span(y0, y0 + 0.04, x0, x1, z1 - t, z1, k, 'root')                                               # top rail
    span(y0, y0 + 0.04, x0, x1, z0, z0 + u(0.035, 0.05), k, 'root')                                  # bottom rail
    for xx in (x0, x1 - 0.045):                                                                       # end boards stand proud
        span(y0 - 0.008, y1, xx, xx + 0.045, z0, z1 + 0.008, k2, 'root')
    if kind:                                                                                           # crate full of goods
        zt = z0 + (z1 - z0) * rng.uniform(0.4, 0.55)
        span(y0 + 0.035, y0 + 0.2, x0 + 0.05, x1 - 0.05, z0 + 0.03, zt, FULL[kind], 'root')
        if kind in ('greens', 'cabbage'):
            for (a, b) in pieces(rng, x0 + 0.06, x1 - 0.06, 0.35, 0.6):
                fill(K, rng, kind, (a + b) / 2, y0 + 0.11, zt - 0.03, 0.08)
        else:
            w = (x1 - x0) / 2 - 0.09
            fill(K, rng, kind, (x0 + x1) / 2, y0 + 0.11, zt - 0.02, 0.08, sx=w / 0.08)


FULL = dict(garlic='CW', shallot='SR', lime='L2', egg='AW', ginger='MB', tomato='CR', potato='MB', cabbage='G2', greens='VG')


def build(K, rng):
    span, u = K.span, rng.uniform
    # --- counter body: a low row of open crates showing their goods, a taller tier behind the sheet
    kinds = ['garlic', 'cabbage', 'potato', 'shallot', 'ginger', 'lime', 'cabbage', 'garlic', 'potato', 'tomato', 'shallot']
    zl = 0
    for i, (x0, x1) in enumerate(pieces(rng, -X, SEA, 0.65, 1.1)):
        zl = u(0.3, 0.37)
        wood_crate(K, rng, x0 + 0.008, x1 - 0.008, YF + u(0.0, 0.012), YB, 0.0, zl, kinds[i % len(kinds)])
        span(YF + 0.005, YB - 0.02, x0 + 0.015, x1 - 0.015, zl + 0.005, H - 0.05, rng.choice(('W2', 'W3')), 'root')   # upper tier
    # --- counter top: three rows of boards, joints staggered, alternate rows a hair lower
    for j, (y0, y1) in enumerate(((YF - 0.04, -0.13), (-0.13, 0.12), (0.12, YB))):
        for (x0, x1) in pieces(rng, -X - 0.04, SEA, 1.3, 2.8):
            span(y0, y1 - 0.006, x0, x1 - 0.008, H - 0.05, H - 0.006 * (j % 2), rng.choice(('W1', 'W4', 'W1')), 'root')
    # --- each slot's woven basket: floor top exactly H + 0.03, the game sets the goods in it
    for s_ in range(VEG):
        cx, a0 = slot_x(s_) + GOODS_DX, u(0, 1)
        for (fw, fd) in ((0.38, 0.26), (0.26, 0.38)):                    # floor: a cross of two boards, round enough under the goods
            K.box((cx, BASKET_Y, H + 0.015), (fw, fd, 0.03), 'BD', 'root', (0, 0, math.degrees(a0)))
        weave(K, cx, BASKET_Y, H, H + 0.085, 0.215, 10, 'BA', a0=a0)
        for i in range(10):                                                  # rim, its plates not quite level
            a = a0 + TAU * (i + 0.5) / 10
            L = 2 * 0.24 * math.tan(math.pi / 10) + 0.015
            K.box((cx + 0.218 * math.cos(a), BASKET_Y + 0.218 * math.sin(a), H + 0.093 + (i % 2) * 0.006), (0.045, L, 0.022),
                  'BD', 'root', (0, 0, math.degrees(a)))
    # --- blue plastic sheet over the counter front: one lip on top, strips hanging in loose folds, a ragged hem
    sx0, sx1 = -X + u(0.15, 0.35), SEA - u(0.0, 0.1)
    span(YF - 0.055, YF + 0.025, sx0, sx1, H - 0.01, H + 0.012, 'AB', 'root')
    strips = pieces(rng, sx0, sx1, 0.2, 0.45)
    for i, (x0, x1) in enumerate(strips):
        end = i in (0, len(strips) - 1)                                      # corners droop lower
        zb = H - u(0.3, 0.38) - (0.1 if end else 0)
        yy = YF - 0.05 - (i % 2) * 0.008 - u(0, 0.004)
        K.box(((x0 + x1) / 2, yy, (H + zb) / 2), (x1 - x0 + 0.012, 0.022, H - zb), 'AB', 'root', (u(-4, 1), u(-1.5, 1.5), 0))
        if i:                                                                # a fold where two strips meet, hanging lowest
            zf = zb - u(0.02, 0.07)
            K.box((x0, YF - 0.062, (H + zf) / 2 - 0.01), (0.045, 0.045, H - zf - 0.02), rng.choice(('AB', 'AB', 'PB')), 'root',
                  (u(-5, 0), u(-2, 2), 45))
    # --- step one: low crates on their side along the back of the counter, baskets and jars on top (dealt from a
    # shuffled deck so neighbours differ but nothing repeats in step)
    deck, used = ['greens', 'chili', 'lime', 'tomato', 'greens', 'jars', 'chili', 'bundle', 'garlic', None, 'shallot', 'greens'], []
    rng.shuffle(deck)
    for i, (x0, x1) in enumerate(pieces(rng, -X + 0.02, SEA - 0.02, 0.55, 1.05)):
        z1 = H + u(0.16, 0.2)
        wood_crate(K, rng, x0 + 0.01, x1 - 0.01, 0.125, 0.34, H, z1, ('garlic', None, 'shallot', 'lime', None, 'egg', 'ginger', None, 'tomato')[i % 9])
        for (a, b) in pieces(rng, x0 + 0.05, x1 - 0.05, 0.34, 0.55):
            c, what = (a + b) / 2 + u(-0.03, 0.03), deck[len(used) % len(deck)]
            used.append(what)
            if what == 'jars':
                jar(K, rng, c - 0.04, 0.22, z1, rng.choice(('LD', 'PT', 'GB')))
                can(K, rng, c + 0.06, 0.25, z1)
            elif what == 'bundle':
                fill(K, rng, 'lemongrass', c, 0.23, z1, 0.1)
            elif what:
                basket(K, rng, c, 0.23 + u(-0.02, 0.02), z1, min((b - a) / 2 - 0.02, 0.12), what)
    # --- step two: taller crates at the very back, only in some bays, a sack or basket on top
    n2 = 0
    for (x0, x1) in pieces(rng, -X + 0.1, SEA - 0.1, 0.5, 1.2):
        if any(x0 - 0.12 < p < x1 + 0.12 for p in POSTS) or rng.random() < 0.3:
            continue
        z1 = H + u(0.36, 0.44)
        span(YB + 0.002, 0.5, x0 + 0.03, x1 - 0.03, 0.0, H, 'W3', 'root')                        # stand under it
        wood_crate(K, rng, x0 + 0.01, x1 - 0.01, 0.345, 0.52, H, z1, None)
        c = (x0 + x1) / 2 + u(-0.1, 0.1)
        what = ('basket', 'jars', 'basket', 'sack', 'jars', 'basket')[n2 % 6]
        n2 += 1
        if what == 'sack':
            sack(K, rng, c, 0.39, z1, rng.choice((('CW', 'AW'), ('CR', 'TM'))))
        elif what == 'jars':
            for j, k in enumerate(rng.sample(('LD', 'PT', 'GB', 'MO'), 3)):
                jar(K, rng, c + (j - 1) * 0.12, 0.43 + u(-0.03, 0.03), z1, k)
        else:
            basket(K, rng, c, 0.43, z1, 0.11, rng.choice(('greens', 'chili', 'garlic', 'lime')))
    # --- the -X end: plastic crates stacked a little skew, a sack leaning on them, one crate on the ground in front
    pcrate(K, rng, -X - 0.33, -0.08, 0.0, u(-6, 6), 'CR', 'SR', 0.44, 0.32, 0.26)
    pcrate(K, rng, -X - 0.3, -0.06, 0.262, u(-10, 10), 'AB', 'PB', 0.42, 0.3, 0.24, 'cabbage')
    pcrate(K, rng, -X - 0.62, 0.3, 0.0, u(10, 25), 'LM', 'L2', 0.38, 0.28, 0.22, 'lime')
    sack(K, rng, -X - 0.7, -0.22, 0.0, ('CW', 'AW'))
    pcrate(K, rng, -X + 2.6, -0.47, 0.0, u(-8, 8), 'CR', 'SR', 0.4, 0.18, 0.2, 'lime')

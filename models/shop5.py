# ร้าน Lv5 ภัตตาคารริมเล — ref: design/refs/shop/I-shop5-night.jpeg + I-shop-levels.jpeg (5th): a raised open Thai
# pavilion: red tiered gable roof with gold bargeboards, gold finials at the ridge ends and eave corners, a gold-framed
# blank sign, wooden deck with turned-post railing and front steps, a serving counter of bowls, four tables with
# chairs, a lantern at each corner, string lights inside, a palm in a planter on each side.
import sys, math
sys.path.insert(0, 'D:/Roblox/food/models')
from shopkit import floor, table, chair, lantern, lights, rail, palm, legs
S, TAU = math.sin, math.tau

NAME = 'Shop5'
STUDS = 4.5  # x1.5 game scale for buildings (user 2026-12-10 picked B); real-scale value was 3.0; deck 5.0 x 3.8 m, 5.4 m to the finials
PALETTE = dict(W1='b98250', W2='a06c3c', W3='83552c', W4='65401f', NL='8d929b', RD='c8383a', R2='a82e31', R3='86252a',
               GD='e8b83a', G4='c8962a', SG='efe2c0', LT='ffd27a', BK='2a2c31', ME='a8adb5', CL='f0e2b0', WH='f4f1e8',
               GN='4f9a4a', G2='6fbe5a', PT='e8e2d0', SO='5a3a20', BW='e8e2d0', FD='f0a040', TR='8a5a32', T2='6e4526',
               RD2='e04a3a')
GLOW = {'LT'}
X0, X1, Y0, Y1, DZ, EZ = -2.5, 2.5, -1.9, 1.9, 0.6, 3.0     # deck box, deck top, eave height
CORN = [(X0 + 0.1, Y0 + 0.1), (X1 - 0.1, Y0 + 0.1), (X0 + 0.1, Y1 - 0.1), (X1 - 0.1, Y1 - 0.1)]
BONES = [('root', (0, 0, 0), (0, 0, 0.3), None)] + \
        [(f'lan{i}', (x + (0.25 if x > 0 else -0.25), y + (0.25 if y > 0 else -0.25), EZ - 0.02),
          (x + (0.25 if x > 0 else -0.25), y + (0.25 if y > 0 else -0.25), EZ - 0.4), 'root') for i, (x, y) in enumerate(CORN)] + \
        [('lights', (0, 0, EZ - 0.1), (0, 0, EZ - 0.4), 'root'),
         ('palmL', (X0 - 0.6, -1.0, 2.9), (X0 - 0.6, -1.0, 3.2), 'root'),
         ('palmR', (X1 + 0.6, 0.9, 2.9), (X1 + 0.6, 0.9, 3.2), 'root')]
PREVIEW = dict(target=(0, 0, 2.4), ortho=7.5, shots=[('Busy', 25)], loop='Idle')


def finial(span, x, y, z, sx, sy, bone, h=0.5):
    """chofa-style hook: a stepped gold horn curling up and outward from (x, y, z), sx/sy = outward direction"""
    for i in range(5):
        ox, oy = sx * 0.06 * i, sy * 0.06 * i
        zz = z + i * h / 5
        w = 0.07 - 0.008 * i
        span(y + oy - w, y + oy + w, x + ox - w, x + ox + w, zz, zz + h / 5, 'GD' if i % 2 == 0 else 'G4', bone)
    tx, ty = x + sx * 0.36, y + sy * 0.36
    span(ty - 0.035, ty + 0.035, tx - 0.035, tx + 0.035, z + h, z + h + 0.12, 'GD', bone)


def build(K):
    span = K.span
    # deck on stout posts, fascia, plank floor
    for x in (X0 + 0.1, -0.8, 0.8, X1 - 0.1):
        for y in (Y0 + 0.1, 0.0, Y1 - 0.1):
            span(y - 0.1, y + 0.1, x - 0.1, x + 0.1, 0.0, DZ - 0.06, 'W4', 'root')
    floor(span, X0, X1, Y0, Y1, DZ, 'root')
    span(Y0 - 0.05, Y0, X0, X1, DZ - 0.22, DZ, 'W3', 'root')
    span(Y1, Y1 + 0.05, X0, X1, DZ - 0.22, DZ, 'W3', 'root')
    span(Y0, Y1, X0 - 0.05, X0, DZ - 0.22, DZ, 'W3', 'root')
    span(Y0, Y1, X1, X1 + 0.05, DZ - 0.22, DZ, 'W3', 'root')
    # front steps at the right of the front edge (x 1.0..2.0)
    for s in range(3):
        z = DZ * (s + 1) / 3
        y0 = Y0 - 0.3 * (3 - s)
        span(y0, y0 + 0.3, 1.0, 2.0, z - 0.06, z, 'W1', 'root')
        span(y0, y0 + 0.3, 0.98, 1.04, 0.0, z - 0.06, 'W3', 'root')
        span(y0, y0 + 0.3, 1.96, 2.02, 0.0, z - 0.06, 'W3', 'root')
    # pavilion posts (6) up to the eave, with gold capitals and dark bases
    posts = [(X0 + 0.15, Y0 + 0.15), (0.0, Y0 + 0.15), (X1 - 0.15, Y0 + 0.15),
             (X0 + 0.15, Y1 - 0.15), (0.0, Y1 - 0.15), (X1 - 0.15, Y1 - 0.15)]
    for x, y in posts:
        span(y - 0.11, y + 0.11, x - 0.11, x + 0.11, DZ, EZ, 'W2', 'root')
        span(y - 0.14, y + 0.14, x - 0.14, x + 0.14, DZ, DZ + 0.18, 'W4', 'root')
        span(y - 0.14, y + 0.14, x - 0.14, x + 0.14, EZ - 0.18, EZ - 0.1, 'GD', 'root')
        span(y - 0.12, y + 0.12, x - 0.12, x + 0.12, EZ - 0.1, EZ, 'G4', 'root')
    # railing all round except the step opening
    rail(span, 'x', X0, 0.95, Y0 + 0.04, DZ, DZ + 0.75, 'root')
    rail(span, 'x', 2.05, X1, Y0 + 0.04, DZ, DZ + 0.75, 'root')
    rail(span, 'x', X0, X1, Y1 - 0.04, DZ, DZ + 0.75, 'root')
    rail(span, 'y', Y0, Y1, X0 + 0.04, DZ, DZ + 0.75, 'root')
    rail(span, 'y', Y0, Y1, X1 - 0.04, DZ, DZ + 0.75, 'root')
    # beams around the top of the posts
    span(Y0 + 0.02, Y0 + 0.28, X0, X1, EZ, EZ + 0.18, 'W4', 'root')
    span(Y1 - 0.28, Y1 - 0.02, X0, X1, EZ, EZ + 0.18, 'W4', 'root')
    span(Y0, Y1, X0 + 0.02, X0 + 0.28, EZ, EZ + 0.18, 'W4', 'root')
    span(Y0, Y1, X1 - 0.28, X1 - 0.02, EZ, EZ + 0.18, 'W4', 'root')
    # lower roof tier: wide eave all round (hip), red courses stepping in
    for i in range(3):
        o = 0.55 - i * 0.2
        span(Y0 - o, Y1 + o, X0 - o, X1 + o, EZ + 0.18 + i * 0.12, EZ + 0.3 + i * 0.12, ('RD', 'R2', 'RD')[i], 'root')
    span(Y0 - 0.6, Y1 + 0.6, X0 - 0.6, X1 + 0.6, EZ + 0.12, EZ + 0.18, 'GD', 'root')     # gold eave edge
    # upper roof: steep gable, ridge along x, courses stepping in; gold bargeboards on both gable ends
    ZR, RISE, N = EZ + 0.54, 1.7, 12
    for i in range(N):
        inset = (Y1 - Y0 + 0.4) / 2 * i / N
        span(Y0 - 0.2 + inset, Y1 + 0.2 - inset, X0 + 0.25, X1 - 0.25, ZR + i * RISE / N, ZR + (i + 1) * RISE / N,
             'RD' if i % 2 == 0 else 'R2', 'root')
        for xa, xb in ((X0 + 0.15, X0 + 0.25), (X1 - 0.25, X1 - 0.15)):                      # bargeboard steps
            span(Y0 - 0.2 + inset, Y0 - 0.2 + inset + 0.14, xa, xb, ZR + i * RISE / N, ZR + (i + 1) * RISE / N, 'GD', 'root')
            span(Y1 + 0.2 - inset - 0.14, Y1 + 0.2 - inset, xa, xb, ZR + i * RISE / N, ZR + (i + 1) * RISE / N, 'GD', 'root')
    # gable triangles (wood) with a gold sunburst pattern, both ends
    for i in range(N - 1):
        inset = (Y1 - Y0 + 0.4) / 2 * (i + 1) / N
        for xa, xb in ((X0 + 0.25, X0 + 0.3), (X1 - 0.3, X1 - 0.25)):
            span(Y0 - 0.2 + inset, Y1 + 0.2 - inset, xa, xb, ZR + i * RISE / N, ZR + (i + 1) * RISE / N, 'R3', 'root')
    for xa, xb in ((X0 + 0.24, X0 + 0.25), (X1 - 0.25, X1 - 0.24)):
        for dz, w in ((0.2, 0.12), (0.28, 0.32), (0.36, 0.52), (0.44, 0.32), (0.52, 0.12)):       # gold lozenge
            span(-w / 2, w / 2, xa, xb, ZR + dz, ZR + dz + 0.08, 'GD', 'root')
        span(-0.08, 0.08, xa - 0.002, xa, ZR + 0.32, ZR + 0.44, 'RD2', 'root') if xa < 0 else \
            span(-0.08, 0.08, xb, xb + 0.002, ZR + 0.32, ZR + 0.44, 'RD2', 'root')                  # red jewel in it
    span(-0.1, 0.1, X0 + 0.15, X1 - 0.15, ZR + RISE, ZR + RISE + 0.1, 'GD', 'root')          # ridge
    # finials: two on the ridge ends, four on the lower eave corners
    finial(span, X0 + 0.2, 0.0, ZR + RISE + 0.1, -1, 0, 'root', 0.55)
    finial(span, X1 - 0.2, 0.0, ZR + RISE + 0.1, 1, 0, 'root', 0.55)
    for x, y in ((X0 - 0.55, Y0 - 0.55), (X1 + 0.55, Y0 - 0.55), (X0 - 0.55, Y1 + 0.55), (X1 + 0.55, Y1 + 0.55)):
        finial(span, x, y, EZ + 0.18, 1 if x > 0 else -1, 1 if y > 0 else -1, 'root', 0.3)
    # gold-framed blank sign on the front of the upper roof
    span(Y0 - 0.32, Y0 - 0.26, 0.2, 2.0, EZ + 0.5, EZ + 1.0, 'GD', 'root')
    span(Y0 - 0.33, Y0 - 0.32, 0.28, 1.92, EZ + 0.56, EZ + 0.94, 'SG', 'root')
    span(Y0 - 0.335, Y0 - 0.33, 0.4, 1.8, EZ + 0.74, EZ + 0.76, 'G4', 'root')
    # serving counter at the back-left with bowls and a pot, a shelf of jars behind
    span(Y1 - 0.75, Y1 - 0.25, X0 + 0.35, X0 + 1.85, DZ, DZ + 0.9, 'W2', 'root')
    span(Y1 - 0.77, Y1 - 0.23, X0 + 0.33, X0 + 1.87, DZ + 0.9, DZ + 0.95, 'W1', 'root')
    for i in range(3):
        span(Y1 - 0.76, Y1 - 0.75, X0 + 0.42 + i * 0.48, X0 + 0.82 + i * 0.48, DZ + 0.12, DZ + 0.78, 'W3', 'root')
    for i, k in enumerate(('BW', 'FD', 'BW')):
        span(Y1 - 0.6, Y1 - 0.38, X0 + 0.45 + i * 0.32, X0 + 0.67 + i * 0.32, DZ + 0.95, DZ + 1.05, k, 'root')
    span(Y1 - 0.62, Y1 - 0.34, X0 + 1.45, X0 + 1.75, DZ + 0.95, DZ + 1.22, 'ME', 'root')
    span(Y1 - 0.2, Y1 - 0.12, X0 + 0.35, X0 + 1.85, DZ + 1.4, DZ + 1.44, 'W4', 'root')
    for i, k in enumerate(('CL', 'RD2', 'GN', 'FD')):
        span(Y1 - 0.2, Y1 - 0.12, X0 + 0.45 + i * 0.35, X0 + 0.6 + i * 0.35, DZ + 1.44, DZ + 1.64, k, 'root')
    # four tables with chairs
    for tx, ty in ((-0.95, -0.7), (0.9, -0.3), (0.2, 1.05), (1.75, 0.9)):
        table(span, tx, ty, 'root', w=0.75, d=0.65, z=DZ)
        chair(span, tx, ty - 0.55, 1, 'root', z=DZ)
        chair(span, tx, ty + 0.55, -1, 'root', z=DZ)
    # corner lanterns hung off the eave, string lights across the inside
    for i, (x, y) in enumerate(CORN):
        lantern(span, x + (0.25 if x > 0 else -0.25), y + (0.25 if y > 0 else -0.25), EZ + 0.1, f'lan{i}', frame='W4', s=1.2)
    lights(K, [(X0 + 0.2, Y0 + 0.25, EZ - 0.05), (0.0, Y0 + 0.25, EZ - 0.05), (X1 - 0.2, Y0 + 0.25, EZ - 0.05)], 0.25, 'lights')
    lights(K, [(X0 + 0.2, 0.0, EZ - 0.05), (X1 - 0.2, 0.0, EZ - 0.05)], 0.3, 'lights')
    lights(K, [(X0 + 0.2, Y1 - 0.25, EZ - 0.05), (X1 - 0.2, Y1 - 0.25, EZ - 0.05)], 0.25, 'lights')
    # palms in white planters either side
    palm(K, X0 - 0.6, -1.0, 0.0, 'root', 'palmL', h=2.9)
    palm(K, X1 + 0.6, 0.9, 0.0, 'root', 'palmR', h=2.9)
    # detail level C: back has a water jar + a stack of plates, sides get hanging garlands on the posts
    span(Y1 + 0.1, Y1 + 0.5, -1.5, -1.1, 0.0, 0.55, 'T2', 'root')
    span(Y1 + 0.14, Y1 + 0.46, -1.46, -1.14, 0.55, 0.6, 'W4', 'root')
    legs(span, 1.2, 1.9, Y1 + 0.1, Y1 + 0.5, 0.0, 0.5, 'W4', 'root', 0.05)
    span(Y1 + 0.08, Y1 + 0.52, 1.18, 1.92, 0.5, 0.55, 'W2', 'root')
    for i in range(4):
        span(Y1 + 0.18, Y1 + 0.42, 1.3 + i * 0.15, 1.42 + i * 0.15, 0.55, 0.62, 'BW', 'root')
    for x, y in posts:
        for j, k in enumerate(('RD2', 'WH', 'RD2')):                                          # garland bands
            span(y - 0.125, y + 0.125, x - 0.125, x + 0.125, EZ - 0.5 - j * 0.14, EZ - 0.44 - j * 0.14, k, 'root')


def idle(f):   # lanterns sway out of step, string lights swing, palm fronds rock in the sea breeze
    ph = TAU * f / 120
    d = {f'lan{i}': (6 * S(ph + i * 1.3), 0, 4 * S(ph * 2 + i)) for i in range(4)}
    d['lights'] = (5 * S(ph * 2), 0, 0)
    d['palmL'] = (5 * S(ph), 4 * S(ph + 1), 6 * S(ph * 0.5))
    d['palmR'] = (4 * S(ph + 2), 5 * S(ph + 3), 6 * S(ph * 0.5 + 1))
    return d


def busy(f):   # click: a strong gust through the pavilion, everything swings wider and settles
    u = f / 60
    k = S(math.pi * u)
    d = idle(f)
    for i in range(4):
        d[f'lan{i}'] = (22 * k * S(TAU * u * 2 + i), 0, 10 * k)
    d['lights'] = (20 * k * S(TAU * u * 1.5), 0, 0)
    d['palmL'] = (15 * k, 8 * k, 6 * S(TAU * u))
    d['palmR'] = (15 * k, -8 * k, 6 * S(TAU * u + 1))
    return d


CLIPS = {'Idle': (120, idle), 'Busy': (60, busy)}

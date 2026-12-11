# ท่าเรือ — ref: design/refs/pier/J-pier-boat.jpeg (approved 2026-12-10): plank deck on round-ish posts, a lower
# landing step in front, a ladder down to the water at the left end, car tyres hung on the posts as fenders, a coil of
# rope, two orange floats, a stack of blue fish crates, a wooden chest and a lamp post with a hanging lantern.
# The long-tail boat is its own model (longtail.py); the water is the game's sea, so no base plate.
import sys, math
sys.path.insert(0, 'D:/Roblox/food/models')
from kitchenkit import rows, ring, disc
S, TAU = math.sin, math.tau
EASE = lambda u: (lambda c: c * c * (3 - 2 * c))(min(max(u, 0.0), 1.0))

NAME = 'Pier'
STUDS = 4.5  # x1.5 game scale for big things (user 2026-12-10 picked B); real-scale value was 3.0:~3 studs per real metre; deck 6.0 x 2.4 m, 1.0 m above the water
PALETTE = dict(W1='a8743f', W2='8f5f33', W3='764b28', W4='5a381d', NL='8d929b', KN='4a2c16',
               TY='26282d', T2='3a3d44', RP='d8bf8a', R2='b89c64', OR='f07a2a', O2='d9601c', WH='e8ecef',
               BL='2f7fd0', B2='2564a8', B3='1c4c80', CH='9a6a3a', C2='7c522a', ME='8d929b', M2='5f646c',
               LT='ffd27a', GN='4f8a4a', G2='6fae5a', BR='e8e2d0', RS='b85418', BK='24262b')
GLOW = {'LT'}
X0, X1, Y0, Y1, DZ, PL = -3.0, 3.0, -1.2, 1.2, 1.0, 0.06   # deck extents, deck top, plank thickness
POSTS = [(x, y) for x in (-2.9, -1.0, 1.0, 2.9) for y in (-1.1, 1.1)]
TYRES = [('tyreA', -1.0, -1.1, -1), ('tyreB', 1.0, -1.1, -1), ('tyreC', 2.9, 1.1, 1)]   # bone, post x, y, side
BONES = [('root', (0, 0, 0), (0, 0, 0.3), None),
         ('deck', (0, 0, 0.0), (0, 0, DZ), 'root'),
         ('lamp', (2.55, 0.85, 2.35), (2.55, 0.85, 2.05), 'deck'),
         ('floatA', (-0.4, 0.55, DZ + 0.16), (-0.4, 0.55, DZ + 0.32), 'deck'),
         ('floatB', (0.05, 0.6, DZ + 0.16), (0.05, 0.6, DZ + 0.32), 'deck'),
         ('lid', (1.95, 0.95, DZ + 0.42), (1.95, 0.75, DZ + 0.42), 'deck')] + \
        [(b, (x, y + 0.12 * s, DZ - 0.05), (x, y + 0.12 * s, DZ - 0.45), 'deck') for b, x, y, s in TYRES]
PREVIEW = dict(target=(0, 0, 0.9), ortho=6.0, shots=[('Open', 30)], loop='Idle')


def vring(span, cx, cz, r_in, r_out, y0, y1, k, bone, step=0.04):
    """ring standing up in the x-z plane (a tyre seen from the front), y0..y1 thick"""
    for z0, z1, w in rows(r_out, cz, step):
        zc = (z0 + z1) / 2
        hi = math.sqrt(max(r_in * r_in - (zc - cz) ** 2, 0)) if abs(zc - cz) < r_in else 0
        hi = round(hi / 0.01) * 0.01
        if hi <= 0: span(y0, y1, cx - w, cx + w, z0, z1, k, bone)
        else:
            span(y0, y1, cx - w, cx - hi, z0, z1, k, bone)
            span(y0, y1, cx + hi, cx + w, z0, z1, k, bone)


def ball(span, cx, cy, cz, r, k, bone, step=0.04):
    n = int(round(2 * r / step))
    for i in range(n):
        z0 = cz - r + i * step; zc = z0 + step / 2 - cz
        rr = math.sqrt(max(r * r - zc * zc, 0))
        if rr > 0.02: disc(span, round(rr / 0.01) * 0.01, z0, z0 + step, k, bone, cx=cx, cy=cy, step=step)


def build(K):
    span = K.span
    # posts: from the water up through the deck, bollard tops on the outer posts, weed + barnacles at the waterline
    for x, y in POSTS:
        top = DZ + (0.32 if abs(x) > 2 or y < 0 else 0.0)
        span(y - 0.09, y + 0.09, x - 0.09, x + 0.09, 0.0, top, 'W3', 'deck')
        span(y - 0.1, y + 0.1, x - 0.1, x + 0.1, top - 0.03, top, 'W4', 'deck')            # cap
        span(y - 0.095, y + 0.095, x - 0.095, x + 0.095, 0.0, 0.14, 'GN', 'deck')          # weed band
        span(y - 0.097, y + 0.097, x - 0.03, x + 0.02, 0.14, 0.2, 'G2', 'deck')
        for dz in (0.24, 0.31):
            span(y - 0.096, y - 0.09, x - 0.06 + dz / 10, x - 0.03 + dz / 10, dz, dz + 0.03, 'BR', 'deck')   # barnacles
        if top > DZ:                                                                       # rope wrapped on the bollard
            span(y - 0.1, y + 0.1, x - 0.1, x + 0.1, DZ + 0.12, DZ + 0.16, 'RP', 'deck')
            span(y - 0.1, y + 0.1, x - 0.1, x + 0.1, DZ + 0.17, DZ + 0.21, 'R2', 'deck')
    # stringers under the planks + cross braces between the post rows
    for y in (-0.95, 0.0, 0.95):
        span(y - 0.06, y + 0.06, X0, X1, DZ - PL - 0.12, DZ - PL, 'W4', 'deck')
    for x in (-2.0, 0.0, 2.0):
        span(Y0 + 0.1, Y1 - 0.1, x - 0.04, x + 0.04, 0.45, 0.53, 'W4', 'deck')
    # planks across the deck: 0.2 m boards, small gaps, three tones, nail pairs at each stringer, grain streaks
    x, i = X0, 0
    while x < X1 - 1e-6:
        k = ('W1', 'W2', 'W1', 'W3')[i % 4]
        x1 = min(x + 0.18, X1)
        span(Y0, Y1, x, x1, DZ - PL, DZ, k, 'deck')
        for y in (-0.95, 0.0, 0.95):
            for dx in (0.04, 0.14):
                span(y - 0.012, y + 0.012, x + dx - 0.012, x + dx + 0.012, DZ, DZ + 0.006, 'NL', 'deck')
        gy = -0.6 + 0.37 * ((i * 7) % 5)
        span(gy, gy + 0.3, x + 0.07, x + 0.085, DZ, DZ + 0.004, 'W4', 'deck')
        if i % 5 == 2:
            span(gy - 0.3, gy - 0.26, x + 0.05, x + 0.09, DZ, DZ + 0.005, 'KN', 'deck')    # knot
        x = x1 + 0.02; i += 1
    # fascia boards along the deck edges (front/back) and ends
    span(Y0 - 0.04, Y0, X0, X1, DZ - 0.2, DZ, 'W3', 'deck')
    span(Y1, Y1 + 0.04, X0, X1, DZ - 0.2, DZ, 'W3', 'deck')
    # lower landing in front (for climbing out of the boat): small deck on its own posts
    LX0, LX1, LY0, LY1, LZ = -2.6, -1.3, -2.3, -1.24, 0.5
    for px in (LX0 + 0.08, LX1 - 0.08):
        span(LY0 + 0.02, LY0 + 0.16, px - 0.07, px + 0.07, 0.0, LZ, 'W3', 'deck')
        span(LY0 + 0.02, LY0 + 0.16, px - 0.075, px + 0.075, 0.0, 0.12, 'GN', 'deck')
    xx, j = LX0, 0
    while xx < LX1 - 1e-6:
        span(LY0, LY1, xx, min(xx + 0.16, LX1), LZ - PL, LZ, ('W2', 'W1')[j % 2], 'deck')
        span(LY0 + 0.1, LY0 + 0.122, xx + 0.06, xx + 0.082, LZ, LZ + 0.006, 'NL', 'deck')
        xx += 0.18; j += 1
    for s in range(2):                                                                     # two steps up to the deck
        z = LZ + 0.17 * (s + 1)
        span(-1.24 - 0.22 * (1 - s) - 0.2, -1.24 - 0.22 * (1 - s), -2.4, -1.5, z - 0.05, z, 'W1', 'deck')
        span(-1.24 - 0.22 * (1 - s) - 0.2, -1.24 - 0.22 * (1 - s), -2.4, -2.34, LZ, z - 0.05, 'W3', 'deck')
        span(-1.24 - 0.22 * (1 - s) - 0.2, -1.24 - 0.22 * (1 - s), -1.56, -1.5, LZ, z - 0.05, 'W3', 'deck')
    # ladder down the left end into the water
    for y in (-0.25, 0.25):
        span(y - 0.03, y + 0.03, X0 - 0.12, X0 - 0.06, 0.0, DZ + 0.3, 'W3', 'deck')
    for z in (0.15, 0.4, 0.65, 0.9):
        span(-0.25, 0.25, X0 - 0.12, X0 - 0.07, z, z + 0.04, 'W2', 'deck')
    span(-0.28, 0.28, X0 - 0.13, X0 - 0.05, 0.0, 0.12, 'GN', 'deck')
    # tyres hung on the posts by a short rope
    for b, px, py, s in TYRES:
        yo = py + s * 0.12
        y0, y1 = (yo - 0.06, yo + 0.04) if s < 0 else (yo - 0.04, yo + 0.06)
        vring(span, px, DZ - 0.33, 0.1, 0.22, y0, y1, 'TY', b)
        oy0, oy1 = (y0 - 0.012, y0) if s < 0 else (y1, y1 + 0.012)                          # tread band on the outer face
        vring(span, px, DZ - 0.33, 0.13, 0.19, oy0, oy1, 'T2', b)
        span(yo - 0.015, yo + 0.015, px - 0.015, px + 0.015, DZ - 0.12, DZ - 0.04, 'RP', b)
    # coil of rope near the middle: stacked rings, loose tail
    for i2, (r_out, k) in enumerate(((0.22, 'RP'), (0.2, 'R2'), (0.18, 'RP'))):
        ring(span, 0.1, r_out, DZ + i2 * 0.03, DZ + (i2 + 1) * 0.03, k, 'deck', cx=-1.6, cy=0.55)
    for i2 in range(6):
        span(0.72 + i2 * 0.04, 0.76 + i2 * 0.04, -1.47 + 0.02 * S(i2), -1.43 + 0.02 * S(i2), DZ, DZ + 0.025, 'RP', 'deck')
    # two orange floats with a white band, each rocks on its own
    for b, cx, cy in (('floatA', -0.4, 0.55), ('floatB', 0.05, 0.6)):
        ball(span, cx, cy, DZ + 0.17, 0.16, 'OR', b)
        disc(span, 0.165, DZ + 0.16, DZ + 0.19, 'WH', b, cx=cx, cy=cy, step=0.04)
        span(cy - 0.02, cy + 0.02, cx - 0.02, cx + 0.02, DZ + 0.33, DZ + 0.36, 'BK', b)
    # blue fish crates: two on the deck, one on top; slotted sides, darker rims, handle holes
    for cx, cy, z in ((0.55, 0.6, DZ), (1.1, 0.6, DZ), (0.82, 0.62, DZ + 0.3)):
        span(cy - 0.22, cy + 0.22, cx - 0.26, cx + 0.26, z, z + 0.3, 'BL', 'deck')
        span(cy - 0.225, cy + 0.225, cx - 0.265, cx + 0.265, z + 0.26, z + 0.3, 'B2', 'deck')
        for sx in (-0.15, 0.0, 0.15):
            span(cy - 0.226, cy - 0.22, cx + sx - 0.05, cx + sx + 0.05, z + 0.06, z + 0.2, 'B3', 'deck')    # front slots
            span(cy + 0.22, cy + 0.226, cx + sx - 0.05, cx + sx + 0.05, z + 0.06, z + 0.2, 'B3', 'deck')    # back slots
        span(cy - 0.08, cy + 0.08, cx - 0.266, cx - 0.26, z + 0.2, z + 0.25, 'B3', 'deck')          # handle holes
        span(cy - 0.08, cy + 0.08, cx + 0.26, cx + 0.266, z + 0.2, z + 0.25, 'B3', 'deck')
    # wooden chest with metal bands and a lock; the lid opens
    CX, CY = 1.95, 0.75
    span(CY - 0.2, CY + 0.2, CX - 0.32, CX + 0.32, DZ, DZ + 0.42, 'CH', 'deck')
    span(CY - 0.16, CY + 0.16, CX - 0.28, CX + 0.28, DZ + 0.1, DZ + 0.42, 'W4', 'deck')            # hollow inside
    span(CY - 0.21, CY + 0.21, CX - 0.33, CX + 0.33, DZ, DZ + 0.05, 'C2', 'deck')
    for bx in (-0.24, 0.24):
        span(CY - 0.205, CY + 0.205, CX + bx - 0.03, CX + bx + 0.03, DZ, DZ + 0.42, 'ME', 'deck')
    span(CY - 0.205, CY - 0.2, CX - 0.04, CX + 0.04, DZ + 0.3, DZ + 0.38, 'M2', 'deck')                 # lock plate
    for k2, dz in (('WH', 0.11), ('OR', 0.13)):
        span(CY - 0.1, CY + 0.08, CX - 0.2 + dz, CX - 0.05 + dz, DZ + 0.1, DZ + 0.1 + dz * 0.6, k2, 'deck')   # stuff inside
    span(CY - 0.2, CY + 0.2, CX - 0.32, CX + 0.32, DZ + 0.42, DZ + 0.52, 'CH', 'lid')
    span(CY - 0.21, CY + 0.21, CX - 0.33, CX + 0.33, DZ + 0.52, DZ + 0.55, 'C2', 'lid')
    for bx in (-0.24, 0.24):
        span(CY - 0.205, CY + 0.205, CX + bx - 0.03, CX + bx + 0.03, DZ + 0.42, DZ + 0.56, 'ME', 'lid')
    span(CY - 0.215, CY - 0.205, CX - 0.03, CX + 0.03, DZ + 0.4, DZ + 0.47, 'M2', 'lid')               # hasp
    # lamp post at the back right: post, arm, hook, lantern (glows at night)
    LX, LY = 2.55, 1.05
    span(LY - 0.06, LY + 0.06, LX - 0.06, LX + 0.06, DZ, 2.55, 'W3', 'deck')
    span(LY - 0.1, LY + 0.1, LX - 0.1, LX + 0.1, DZ, DZ + 0.08, 'W4', 'deck')
    span(LY - 0.24, LY + 0.04, LX - 0.04, LX + 0.04, 2.45, 2.52, 'W3', 'deck')                          # arm
    span(LY - 0.24, LY - 0.1, LX - 0.035, LX + 0.035, 2.33, 2.37, 'W4', 'deck')                         # brace
    span(0.81, 0.83, LX - 0.01, LX + 0.01, 2.36, 2.45, 'M2', 'lamp')                                    # hook
    span(0.74, 0.96, LX - 0.11, LX + 0.11, 2.08, 2.11, 'M2', 'lamp')                                    # lantern base
    span(0.76, 0.94, LX - 0.09, LX + 0.09, 2.11, 2.3, 'LT', 'lamp')
    for ox, oy in ((-0.09, -0.09), (0.09, -0.09), (-0.09, 0.09), (0.09, 0.09)):
        span(0.85 + oy - 0.012, 0.85 + oy + 0.012, LX + ox - 0.012, LX + ox + 0.012, 2.11, 2.3, 'BK', 'lamp')
    span(0.73, 0.97, LX - 0.12, LX + 0.12, 2.3, 2.34, 'M2', 'lamp')                                     # roof
    span(0.79, 0.91, LX - 0.06, LX + 0.06, 2.34, 2.36, 'M2', 'lamp')
    # detail level C: rust drips on the chest bands, a fish-scale stain by the crates, a mooring cleat on the front
    span(CY - 0.206, CY - 0.2, CX - 0.26, CX - 0.235, DZ + 0.12, DZ + 0.22, 'RS', 'deck')
    span(0.25, 0.4, 0.4, 0.62, DZ, DZ + 0.003, 'WH', 'deck')
    for cx in (-0.2, 2.0):
        span(Y0 + 0.04, Y0 + 0.12, cx - 0.14, cx + 0.14, DZ, DZ + 0.04, 'M2', 'deck')                    # cleat base
        span(Y0 + 0.06, Y0 + 0.1, cx - 0.04, cx + 0.04, DZ + 0.04, DZ + 0.1, 'M2', 'deck')
        span(Y0 + 0.05, Y0 + 0.11, cx - 0.16, cx + 0.16, DZ + 0.1, DZ + 0.13, 'ME', 'deck')
    # back side: a hung life ring on the fascia, coiled hose of rope on a hook
    vring(span, -0.8, DZ - 0.25, 0.12, 0.22, Y1 + 0.04, Y1 + 0.1, 'OR', 'deck')
    vring(span, -0.8, DZ - 0.25, 0.15, 0.19, Y1 + 0.1, Y1 + 0.11, 'WH', 'deck')


def idle(f):   # lantern swings, tyres sway on their ropes, floats rock: the pier breathes with the swell
    ph = TAU * f / 120
    return {'lamp': (6 * S(ph), 4 * S(ph * 2 + 1), 0),
            'tyreA': (5 * S(ph + 0.4), 0, 3 * S(ph)), 'tyreB': (4 * S(ph + 1.6), 0, 3 * S(ph + 2)),
            'tyreC': (5 * S(ph + 2.4), 0, 2 * S(ph + 1)),
            'floatA': (5 * S(ph * 2), 6 * S(ph * 2 + 1), 0), 'floatB': (4 * S(ph * 2 + 2), 5 * S(ph * 2 + 3), 0),
            'deck': (0.5 * S(ph), 0, 0.4 * S(ph + 1)),          # whole deck leans a hair with the swell
            'lid': (-3 * max(0.0, S(ph * 3)) ** 4, 0, 0)}        # lid ticks up now and then (something inside)


def open_(f):  # chest lid swings open, holds, closes; lantern rocks harder
    u = f / 90
    a = 100 * (EASE(u / 0.3) if u < 0.6 else 1 - EASE((u - 0.6) / 0.35))
    d = idle(f)
    d['lid'] = (-a, 0, 0)
    d['lamp'] = (14 * S(TAU * f / 45), 6 * S(TAU * f / 30), 0)
    return d


CLIPS = {'Idle': (120, idle), 'Open': (90, open_)}

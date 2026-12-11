# ศาลาไทย ขนาดเล่นจริง (ร้านหรู) — ref: design/refs/shop/I-shop5-night.jpeg + I-shop-levels.jpeg (5th).
# Same look as shop5.py (stand miniature) but sized for play (GDD 2026-12-10 "เลือกร้านตอนเริ่มรอบ"): the deck is an empty
# 81 x 58 stud floor where the player places tables, kitchen gear and decor; posts only on the edge so nothing blocks it.
# Sizes are set against the avatar (R15 = 5.16 studs = 1.15 m here): rail at waist, ceiling ~3x avatar, steps <= 0.7 stud.
import sys, math
sys.path.insert(0, 'D:/Roblox/food/models')
from shopkit import floor, lantern, lights, palm, plant
S, TAU = math.sin, math.tau

# A/B/C options for "มืดไปหน่อยแยกโซนให้ดูดีๆหน่อย" (user 2026-12-11): every option is brighter (pale floor, cream
# ceiling, lanterns inside with lights) and zones the floor: kitchen back-right, dining, entrance. They differ in HOW the
# kitchen is set apart: A floor only, B the perimeter railing reused as a divider, C a bright ceiling panel + stone floor.
# Only building parts and things from the approved images (railing, lanterns, string lights): no new furniture models.
VARIANT = globals().get('VARIANT', 'A')   # set by shop5fullA/B/C.py before exec'ing this file
NAME = 'Shop5Full' + VARIANT
STUDS = 4.5  # x1.5 game scale for buildings (user 2026-12-10 picked B); deck 18 x 13 m = 81 x 58.5 studs
PALETTE = dict(W1='b98250', W2='a06c3c', W3='83552c', W4='65401f', NL='8d929b', RD='c8383a', R2='a82e31', R3='86252a',
               GD='e8b83a', G4='c8962a', SG='efe2c0', LT='ffd27a', BK='2a2c31', ME='a8adb5', CL='f0e2b0', WH='f4f1e8',
               GN='4f9a4a', G2='6fbe5a', PT='e8e2d0', SO='5a3a20', TR='8a5a32', T2='6e4526', RD2='e04a3a')
VAR = {'A': dict(F1='dcb98a', F2='cfa874', F3='c39a63', K1='f2f1ea', K2='a9d3e6', CE='f1e3c6', RU='c8383a'),
       'B': dict(F1='d2ab78', F2='c49a66', F3='b88c58', K1='c8683e', K2='b05a35', CE='e2c79a', RU='c8383a'),
       'C': dict(F1='dcb98a', F2='cfa874', F3='c39a63', K1='c4c7cc', K2='aeb3ba', CE='ece0c6', RU='b8bcc2'),
       # K = closed kitchen (user 2026-12-11 "มันต้องเป็นครัวปิดสิ"): A's bright floor + a walled kitchen room
       'K': dict(F1='dcb98a', F2='cfa874', F3='c39a63', K1='f2f1ea', K2='a9d3e6', CE='f1e3c6', RU='c8383a')}[VARIANT]
PALETTE.update(VAR)
GLOW = {'LT'}
X0, X1, Y0, Y1 = -9.0, 9.0, -6.5, 6.5
DZ, EZ = 0.6, 4.0                       # deck top, eave (ceiling ~15 studs above the deck)
RAIL = 0.65                             # rail height above the deck (avatar waist)
FRONT = (-2.2, 2.2)                     # front entrance (steps) — the customer door
BACK = (5.0, 7.6)                       # back steps out to the garden
PX = (X0 + 0.2, -4.5, 0.0, 4.5, X1 - 0.2)
PY = (Y0 + 0.2, -2.2, 2.2, Y1 - 0.2)
# no post in the front entrance (one at x=0 blocked the steps)
POSTS = [(x, Y0 + 0.2) for x in PX if x != 0.0] + [(x, Y1 - 0.2) for x in PX] + \
        [(x, y) for x in (X0 + 0.2, X1 - 0.2) for y in PY[1:3]]
LANS = [(X0 - 0.55, Y0 - 0.55), (X1 + 0.55, Y0 - 0.55), (X0 - 0.55, Y1 + 0.55), (X1 + 0.55, Y1 + 0.55)]
LY = 0.0 if VARIANT == 'C' else Y0 - 0.7          # string lights: interior rows (C) or the front eave
BONES = [('root', (0, 0, 0), (0, 0, 0.3), None)] + \
        [(f'lan{i}', (x, y, EZ + 0.17), (x, y, EZ - 0.5), 'root') for i, (x, y) in enumerate(LANS)] + \
        [(b, (0, y, EZ + 0.17), (0, y, EZ - 0.5), 'root') for b, y in (('hangF', -3.8), ('hangM', -0.8), ('hangB', 4.8))] + \
        [('lights', (0, LY, EZ + 0.1), (0, LY, EZ - 0.4), 'root'),   # pivot on the string's own line, or it seesaws
         ('palmL', (X0 - 2.2, Y0 - 3.0, 5.1), (X0 - 2.2, Y0 - 3.0, 5.6), 'root'),
         ('palmR', (X1 + 2.2, Y0 - 3.0, 5.1), (X1 + 2.2, Y0 - 3.0, 5.6), 'root'),
         ('plantA', (FRONT[0] - 0.6, Y0 - 0.5, 0.0), (FRONT[0] - 0.6, Y0 - 0.5, 0.5), 'root'),
         ('plantB', (FRONT[1] + 0.6, Y0 - 0.5, 0.0), (FRONT[1] + 0.6, Y0 - 0.5, 0.5), 'root')]
PREVIEW = dict(target=(0, 0, 3.0), ortho=13.0, shots=[('Busy', 25)], loop='Idle')

# invisible collision boxes (y0, y1, x0, x1, z0, z1) in metres: the visual boxes do not collide (ModelBuild), these do
COLLIDE = [(Y0, Y1, X0, X1, 0.0, DZ)]
KX0, KX1, KY0, KY1 = -1.0, X1, 3.0, Y1   # kitchen zone (back right, by the back steps to the garden)
if VARIANT == 'K':
    KY0 = 2.0   # closed kitchen 1 m deeper (user: "ทำให้ลึกขึ้น"): the 14-stud fridge fits turned sideways


class Scaled:
    """proxy K that scales a helper's geometry by s about (cx, cy, cz): reuse the stand-size shopkit helpers at play size"""
    def __init__(self, K, s, cx, cy, cz):
        self.K, self.s, self.c = K, s, (cx, cy, cz)

    def span(self, y0, y1, x0, x1, z0, z1, k, b):
        s, (cx, cy, cz) = self.s, self.c
        self.K.span(cy + y0 * s, cy + y1 * s, cx + x0 * s, cx + x1 * s, cz + z0 * s, cz + z1 * s, k, b)

    def limb(self, a, c, w, d, k, b):
        s, (cx, cy, cz) = self.s, self.c
        f = lambda p: (cx + p[0] * s, cy + p[1] * s, cz + p[2] * s)
        self.K.limb(f(a), f(c), w * s, d * s, k, b)


def rail(span, axis, a0, a1, c, bone='root'):
    """waist-high railing for the play-size deck: top + mid rail, square balusters every 0.3 m, a collider over it"""
    def bx(p0, p1, q0, q1, z0, z1, k):
        if axis == 'x': span(q0, q1, p0, p1, z0, z1, k, bone)
        else: span(p0, p1, q0, q1, z0, z1, k, bone)
    bx(a0, a1, c - 0.07, c + 0.07, DZ + RAIL - 0.1, DZ + RAIL, 'W2')
    bx(a0, a1, c - 0.04, c + 0.04, DZ + 0.2, DZ + 0.27, 'W2')
    p = a0 + 0.12
    while p < a1 - 0.15:
        bx(p, p + 0.08, c - 0.035, c + 0.035, DZ, DZ + RAIL - 0.1, 'W3')
        p += 0.3
    if axis == 'x': COLLIDE.append((c - 0.1, c + 0.1, a0, a1, DZ, DZ + RAIL))
    else: COLLIDE.append((a0, a1, c - 0.1, c + 0.1, DZ, DZ + RAIL))


def steps(span, x0, x1, yedge, sgn):
    """three steps down from the deck edge yedge, going out in direction sgn (-1 front, +1 back), with side stringers"""
    for s in range(3):
        top = DZ * (s + 1) / 4
        ya, yb = sorted((yedge + sgn * 0.32 * (3 - s), yedge + sgn * 0.32 * (2 - s)))
        span(ya, yb, x0, x1, top - 0.05, top, 'W1', 'root')
        span(ya, yb, x0 + 0.05, x1 - 0.05, 0.0, top - 0.05, 'W3', 'root')
        COLLIDE.append((ya, yb, x0, x1, 0.0, top))
    ya, yb = sorted((yedge, yedge + sgn * 0.96))
    for xa in (x0 - 0.08, x1):
        span(ya, yb, xa, xa + 0.08, 0.0, DZ * 0.75 + 0.06, 'W4', 'root')


def hang(K, x, y, bone, drop=1.0):
    """a lantern of the approved style hung on a cord from the ceiling (bone swings the row)"""
    top = EZ + 0.17
    K.span(y - 0.015, y + 0.015, x - 0.015, x + 0.015, top - drop, top, 'BK', bone)
    lantern(K.span, x, y, top - drop, bone, frame='W4', s=2.0)


def wall(span, axis, a0, a1, c, z0, z1, bone='root'):
    """board wall 0.08 m thick along x (axis 'x', at y = c) or y (at x = c), vertical boards, with a collider"""
    a, i = a0, 0
    while a < a1 - 1e-6:
        b = min(a + 0.3, a1)
        k = ('W1', 'W2')[i % 2]
        if axis == 'x': span(c - 0.04, c + 0.04, a, b, z0, z1, k, bone)
        else: span(a, b, c - 0.04, c + 0.04, z0, z1, k, bone)
        a = b; i += 1
    if z0 < DZ + 1.0:                                       # parts above head height need no collider
        if axis == 'x': COLLIDE.append((c - 0.06, c + 0.06, a0, a1, z0, z1))
        else: COLLIDE.append((a0, a1, c - 0.06, c + 0.06, z0, z1))


def kitchen_walls(span):
    """the kitchen room: front wall (door + serving hatch), left wall, back wall (back door), right wall; trims"""
    TOP, DOOR = EZ + 0.17, DZ + 2.0                         # walls meet the ceiling; doors 9 studs high
    ky, kb, kx, kr = KY0, KY1 - 0.5, KX0, X1 - 0.5          # back/right walls sit inside the posts and rails
    D0, D1, H0, H1 = -0.6, 1.0, 2.0, 5.0                    # door and serving hatch along the front wall
    wall(span, 'x', kx, D0, ky, DZ, TOP)
    wall(span, 'x', D0, D1, ky, DOOR, TOP)
    wall(span, 'x', D1, H0, ky, DZ, TOP)
    wall(span, 'x', H0, H1, ky, DZ, DZ + 0.8)
    wall(span, 'x', H0, H1, ky, DZ + 1.7, TOP)
    wall(span, 'x', H1, kr, ky, DZ, TOP)
    wall(span, 'y', ky + 0.04, kb - 0.04, kx, DZ, TOP)
    wall(span, 'x', kx, BACK[0], kb, DZ, TOP)
    wall(span, 'x', BACK[0], BACK[1], kb, DOOR, TOP)
    wall(span, 'x', BACK[1], kr, kb, DZ, TOP)
    wall(span, 'y', ky + 0.04, kb - 0.04, kr, DZ, TOP)
    # dark frames round the doors, a gold-trimmed serving shelf through the hatch, a skirting board on the dining side
    for a, b in ((D0, D1), (BACK[0], BACK[1])):
        y = ky if a == D0 else kb
        for xa in (a - 0.1, b):
            span(y - 0.07, y + 0.07, xa, xa + 0.1, DZ, DOOR + 0.1, 'W4', 'root')
        span(y - 0.07, y + 0.07, a - 0.1, b + 0.1, DOOR, DOOR + 0.1, 'W4', 'root')
    span(ky - 0.25, ky + 0.25, H0 - 0.05, H1 + 0.05, DZ + 0.8, DZ + 0.86, 'W3', 'root')
    span(ky - 0.27, ky - 0.25, H0 - 0.05, H1 + 0.05, DZ + 0.78, DZ + 0.86, 'GD', 'root')
    for xa in (H0 - 0.1, H1):
        span(ky - 0.07, ky + 0.07, xa, xa + 0.1, DZ + 0.8, DZ + 1.8, 'W4', 'root')
    span(ky - 0.07, ky + 0.07, H0 - 0.1, H1 + 0.1, DZ + 1.7, DZ + 1.8, 'W4', 'root')
    COLLIDE.append((ky - 0.25, ky + 0.25, H0, H1, DZ + 0.8, DZ + 0.86))
    for a, b in ((kx, D0 - 0.1), (D1 + 0.1, H0 - 0.1), (H1 + 0.1, kr)):
        span(ky - 0.06, ky - 0.04, a, b, DZ, DZ + 0.12, 'W4', 'root')
    span(ky + 0.04, kb - 0.04, kx - 0.06, kx - 0.04, DZ, DZ + 0.12, 'W4', 'root')


def zones(K):
    """floor by zone (dining planks, kitchen tiles, entrance runner/path), lights inside, and the variant's divider"""
    span = K.span
    fk = ('F1', 'F2', 'F1', 'F3')
    floor(span, X0, X1, Y0, KY0, DZ, 'root', board=0.4, keys=fk)
    floor(span, X0, KX0, KY0, Y1, DZ, 'root', board=0.4, keys=fk)
    t, i = 0.5, 0
    x = KX0
    while x < KX1 - 1e-6:                                   # kitchen: checker tiles
        y, j = KY0, 0
        while y < KY1 - 1e-6:
            span(y, min(y + t, KY1), x, min(x + t, KX1), DZ - 0.06, DZ, 'K1' if (i + j) % 2 == 0 else 'K2', 'root')
            y += t; j += 1
        x += t; i += 1
    if VARIANT == 'C':                                      # stone path from the steps
        for n in range(6):
            y = Y0 + n * 0.75
            for xx, k in ((-1.2, 'RU' if n % 2 else 'K2'), (0.05, 'K2' if n % 2 else 'RU')):
                span(y + 0.05, y + 0.7, xx, xx + 1.15, DZ, DZ + 0.02, k, 'root')
    else:                                                   # red runner with gold edges to the middle of the room
        span(Y0, -1.5, -1.3, 1.3, DZ, DZ + 0.02, 'RU', 'root')
        for xa in (-1.42, 1.3):
            span(Y0, -1.5, xa, xa + 0.12, DZ, DZ + 0.025, 'GD', 'root')
        span(-1.62, -1.5, -1.42, 1.42, DZ, DZ + 0.025, 'GD', 'root')
    # lanterns inside: two rows over the dining room, one row at the back (kitchen too, except C)
    for x in (-6.5, -2.2, 2.2, 6.5):
        hang(K, x, -3.8, 'hangF')
        hang(K, x, -0.8, 'hangM')
    for x in ((-6.5, -3.5) if VARIANT == 'C' else (-6.5, -3.5, 1.0, 4.0, 7.0)):
        hang(K, x, 4.8, 'hangB')
    if VARIANT == 'B':                                      # the perimeter railing reused to fence the kitchen, 2 gaps
        rail(span, 'x', KX0, 1.0, KY0)
        rail(span, 'x', 3.0, KX1 - 0.3, KY0)
        rail(span, 'y', KY0, 4.2, KX0)
        rail(span, 'y', 5.6, KY1 - 0.3, KX0)
        for x, y in ((KX0, KY0), (1.0, KY0), (3.0, KY0), (KX0, 4.2), (KX0, 5.6)):
            span(y - 0.08, y + 0.08, x - 0.08, x + 0.08, DZ, DZ + RAIL + 0.08, 'W4', 'root')
    if VARIANT == 'K':                                      # closed kitchen: board walls to the ceiling
        kitchen_walls(span)
    if VARIANT == 'C':                                      # bright white ceiling panel over the kitchen with lamps
        span(KY0 + 0.3, KY1 - 0.5, KX0 + 0.3, KX1 - 0.5, EZ - 0.45, EZ - 0.35, 'WH', 'root')
        for x in (KX0 + 0.5, KX1 - 0.7):
            for y in (KY0 + 0.5, KY1 - 0.7):
                span(y - 0.02, y + 0.02, x - 0.02, x + 0.02, EZ - 0.35, EZ + 0.17, 'ME', 'root')
        for x in (0.3, 2.6, 4.9, 7.2):
            for y in (3.9, 5.2):
                span(y - 0.3, y + 0.3, x - 0.3, x + 0.3, EZ - 0.48, EZ - 0.45, 'LT', 'root')
        for y in (-2.3, 1.5):                               # string lights over the dining room, between lantern rows
            lights(K, [(X0 + 0.5, y, EZ + 0.12), (X1 - 0.5, y, EZ + 0.12)], 0.45, 'lights', every=0.6)
    else:                                                   # string lights along the front eave
        lights(K, [(X0 + 0.2, Y0 - 0.7, EZ + 0.1), (0.0, Y0 - 0.7, EZ + 0.1), (X1 - 0.2, Y0 - 0.7, EZ + 0.1)], 0.4, 'lights', every=0.6)


def finial(span, x, y, z, sx, sy, h):
    """chofa-style gold horn curling up and outward from (x, y, z); sx/sy = outward direction"""
    for i in range(5):
        ox, oy, zz, w = sx * 0.15 * i, sy * 0.15 * i, z + i * h / 5, 0.17 - 0.02 * i
        span(y + oy - w, y + oy + w, x + ox - w, x + ox + w, zz, zz + h / 5, 'GD' if i % 2 == 0 else 'G4', 'root')
    tx, ty = x + sx * 0.9, y + sy * 0.9
    span(ty - 0.08, ty + 0.08, tx - 0.08, tx + 0.08, z + h, z + h + 0.3, 'GD', 'root')


def build(K):
    span = K.span
    # under the deck: dark infill, stilts round the edge, a fascia board; plank floor on top
    span(Y0 + 0.12, Y1 - 0.12, X0 + 0.12, X1 - 0.12, 0.0, DZ - 0.2, 'W4', 'root')
    span(Y0, Y1, X0, X1, DZ - 0.2, DZ - 0.06, 'W3', 'root')
    x = X0
    while x < X1 - 0.1:
        for y in (Y0, Y1 - 0.18):
            span(y, y + 0.18, x, x + 0.18, 0.0, DZ - 0.2, 'W2', 'root')
        x += 1.5
    for y in (Y0 + 1.5, Y0 + 3.0, Y0 + 4.5, Y0 + 6.0, Y0 + 7.5, Y0 + 9.0, Y0 + 10.5, Y0 + 12.0):
        for xx in (X0, X1 - 0.18):
            span(y, y + 0.18, xx, xx + 0.18, 0.0, DZ - 0.2, 'W2', 'root')
    span(Y0 - 0.06, Y0, X0 - 0.06, X1 + 0.06, DZ - 0.26, DZ, 'W2', 'root')
    span(Y1, Y1 + 0.06, X0 - 0.06, X1 + 0.06, DZ - 0.26, DZ, 'W2', 'root')
    span(Y0, Y1, X0 - 0.06, X0, DZ - 0.26, DZ, 'W2', 'root')
    span(Y0, Y1, X1, X1 + 0.06, DZ - 0.26, DZ, 'W2', 'root')
    zones(K)
    steps(span, *FRONT, Y0, -1)
    steps(span, *BACK, Y1, 1)
    # posts on the edge only (open floor for placing), dark bases, gold capitals, red-white garlands
    for x, y in POSTS:
        span(y - 0.18, y + 0.18, x - 0.18, x + 0.18, DZ, EZ, 'W2', 'root')
        span(y - 0.23, y + 0.23, x - 0.23, x + 0.23, DZ, DZ + 0.35, 'W4', 'root')
        span(y - 0.23, y + 0.23, x - 0.23, x + 0.23, EZ - 0.4, EZ - 0.2, 'GD', 'root')
        span(y - 0.2, y + 0.2, x - 0.2, x + 0.2, EZ - 0.2, EZ, 'G4', 'root')
        for j, k in enumerate(('RD2', 'WH', 'RD2')):
            span(y - 0.19, y + 0.19, x - 0.19, x + 0.19, EZ - 0.9 - j * 0.18, EZ - 0.8 - j * 0.18, k, 'root')
        COLLIDE.append((y - 0.23, y + 0.23, x - 0.23, x + 0.23, DZ, EZ))
    # railing round the deck, open at the front entrance and the back steps
    yf, yb, xl, xr = Y0 + 0.2, Y1 - 0.2, X0 + 0.2, X1 - 0.2
    for a, b in ((xl, FRONT[0]), (FRONT[1], xr)):
        rail(span, 'x', a, b, yf)
    for a, b in ((xl, BACK[0]), (BACK[1], xr)):
        rail(span, 'x', a, b, yb)
    rail(span, 'y', yf, yb, xl)
    rail(span, 'y', yf, yb, xr)
    # beams on the posts, wood ceiling, gold eave edge, three red courses stepping in (lower hip tier)
    for y0, y1, x0, x1 in ((Y0, Y0 + 0.4, X0, X1), (Y1 - 0.4, Y1, X0, X1), (Y0 + 0.4, Y1 - 0.4, X0, X0 + 0.4),
                           (Y0 + 0.4, Y1 - 0.4, X1 - 0.4, X1)):
        span(y0, y1, x0, x1, EZ, EZ + 0.17, 'W4', 'root')
    span(Y0 - 1.1, Y1 + 1.1, X0 - 1.1, X1 + 1.1, EZ + 0.17, EZ + 0.25, 'CE', 'root')   # pale ceiling
    span(Y0 - 1.2, Y0 - 1.1, X0 - 1.2, X1 + 1.2, EZ + 0.12, EZ + 0.3, 'GD', 'root')
    span(Y1 + 1.1, Y1 + 1.2, X0 - 1.2, X1 + 1.2, EZ + 0.12, EZ + 0.3, 'GD', 'root')
    span(Y0 - 1.1, Y1 + 1.1, X0 - 1.2, X0 - 1.1, EZ + 0.12, EZ + 0.3, 'GD', 'root')
    span(Y0 - 1.1, Y1 + 1.1, X1 + 1.1, X1 + 1.2, EZ + 0.12, EZ + 0.3, 'GD', 'root')
    for i in range(3):
        o = 1.0 - i * 0.35
        span(Y0 - o, Y1 + o, X0 - o, X1 + o, EZ + 0.25 + i * 0.15, EZ + 0.4 + i * 0.15, ('RD', 'R2', 'RD')[i], 'root')
    # upper roof: steep gable (ridge along x) with gold stepped bargeboards and a dark gable face with a gold lozenge
    ZR, RISE, N = EZ + 0.7, 4.0, 16
    W = (Y1 - Y0 + 0.8) / 2
    gx0, gx1 = X0 + 0.6, X1 - 0.6
    for i in range(N):
        inset = W * i / N
        za, zb = ZR + i * RISE / N, ZR + (i + 1) * RISE / N
        span(Y0 - 0.4 + inset, Y1 + 0.4 - inset, gx0, gx1, za, zb, 'RD' if i % 2 == 0 else 'R2', 'root')
        for xa, xb in ((gx0 - 0.25, gx0), (gx1, gx1 + 0.25)):
            span(Y0 - 0.4 + inset, Y0 - 0.4 + inset + 0.35, xa, xb, za, zb, 'GD', 'root')
            span(Y1 + 0.4 - inset - 0.35, Y1 + 0.4 - inset, xa, xb, za, zb, 'GD', 'root')
            if i < N - 1:
                inn = W * (i + 1) / N
                span(Y0 - 0.4 + inn, Y1 + 0.4 - inn, xa + (0.13 if xa < 0 else 0), xb - (0 if xa < 0 else 0.13), za, zb, 'R3', 'root')
    for sgn, xf in ((-1, gx0 - 0.12), (1, gx1 + 0.12)):         # on the recessed gable face
        for dz, w in ((0.6, 0.3), (0.8, 0.8), (1.0, 1.3), (1.2, 0.8), (1.4, 0.3)):
            span(-w / 2, w / 2, xf - (0.02 if sgn < 0 else 0), xf + (0 if sgn < 0 else 0.02), ZR + dz, ZR + dz + 0.2, 'GD', 'root')
        span(-0.2, 0.2, xf - (0.04 if sgn < 0 else 0.02), xf + (-0.02 if sgn < 0 else 0.04), ZR + 0.9, ZR + 1.2, 'RD2', 'root')
    span(-0.25, 0.25, gx0 - 0.25, gx1 + 0.25, ZR + RISE, ZR + RISE + 0.2, 'GD', 'root')
    finial(span, gx0 - 0.15, 0.0, ZR + RISE + 0.2, -1, 0, 1.4)
    finial(span, gx1 + 0.15, 0.0, ZR + RISE + 0.2, 1, 0, 1.4)
    for x, y in ((X0 - 1.1, Y0 - 1.1), (X1 + 1.1, Y0 - 1.1), (X0 - 1.1, Y1 + 1.1), (X1 + 1.1, Y1 + 1.1)):
        finial(span, x, y, EZ + 0.3, 1 if x > 0 else -1, 1 if y > 0 else -1, 0.8)
    # gold-framed blank sign standing on the lower roof above the entrance
    span(Y0 - 0.55, Y0 - 0.45, -3.0, 3.0, EZ + 0.7, EZ + 2.0, 'GD', 'root')
    span(Y0 - 0.57, Y0 - 0.55, -2.8, 2.8, EZ + 0.9, EZ + 1.85, 'SG', 'root')
    span(Y0 - 0.58, Y0 - 0.57, -2.4, 2.4, EZ + 1.35, EZ + 1.4, 'G4', 'root')
    # host stand by the entrance (luxury shop)
    hx, hy = FRONT[1] + 0.9, Y0 + 0.9
    span(hy - 0.25, hy + 0.25, hx - 0.35, hx + 0.35, DZ, DZ + 0.75, 'W2', 'root')
    span(hy - 0.28, hy + 0.28, hx - 0.38, hx + 0.38, DZ + 0.75, DZ + 0.8, 'GD', 'root')
    span(hy - 0.12, hy + 0.12, hx - 0.18, hx + 0.18, DZ + 0.8, DZ + 0.82, 'SG', 'root')
    COLLIDE.append((hy - 0.28, hy + 0.28, hx - 0.38, hx + 0.38, DZ, DZ + 0.8))
    # outside: big corner lanterns, palms in planters at the front corners, potted plants beside the steps
    for i, (x, y) in enumerate(LANS):
        lantern(span, x, y, EZ + 0.12, f'lan{i}', frame='W4', s=3.0)
    for b, x in (('palmL', X0 - 2.2), ('palmR', X1 + 2.2)):          # clear of the eave
        palm(Scaled(K, 1.6, x, Y0 - 3.0, 0.0), 0, 0, 0, 'root', b, h=3.2)   # 5.1 m, planter 0.8 m
        COLLIDE.append((Y0 - 3.0 - 0.44, Y0 - 3.0 + 0.44, x - 0.44, x + 0.44, 0.0, 0.68))
    for b, x in (('plantA', FRONT[0] - 0.6), ('plantB', FRONT[1] + 0.6)):
        plant(Scaled(K, 2.0, x, Y0 - 0.5, 0.0).span, 0, 0, 0, 'root', b, h=0.5)


def idle(f):   # lanterns sway out of step, string lights swing, palms rock in the sea breeze, plants nod
    ph = TAU * f / 120
    d = {f'lan{i}': (5 * S(ph + i * 1.3), 0, 4 * S(ph * 2 + i)) for i in range(4)}
    d['lights'] = (3 * S(ph * 2), 0, 0)
    for i, b in enumerate(('hangF', 'hangM', 'hangB')):
        d[b] = (3 * S(ph + i * 1.7), 0, 0)
    d['palmL'] = (4 * S(ph), 3 * S(ph + 1), 5 * S(ph * 0.5))
    d['palmR'] = (3 * S(ph + 2), 4 * S(ph + 3), 5 * S(ph * 0.5 + 1))
    d['plantA'] = (4 * S(ph * 2), 3 * S(ph * 2 + 1), 0)
    d['plantB'] = (3 * S(ph * 2 + 2), 4 * S(ph * 2 + 3), 0)
    return d


def busy(f):   # click: a strong gust through the pavilion, everything swings wider and settles
    u = f / 60
    k = S(math.pi * u)
    d = idle(f)
    for i in range(4):
        d[f'lan{i}'] = (18 * k * S(TAU * u * 2 + i), 0, 8 * k)
    d['lights'] = (12 * k * S(TAU * u * 1.5), 0, 0)
    d['palmL'] = (12 * k, 6 * k, 5 * S(TAU * u))
    d['palmR'] = (12 * k, -6 * k, 5 * S(TAU * u + 1))
    return d


CLIPS = {'Idle': (120, idle), 'Busy': (60, busy)}

# ท่าเรือยาว L: ref design/refs/pier/L-pier-long.jpg (approved 2026-12-12, prompt 11). The same wood, tyres, rope,
# floats, fish crates, chest and lantern as the short Pier (pier.py, ref J), but twice as long: it starts on the sand
# with three wide steps, runs straight out over the lagoon on post pairs about every 2 m that go down through the water
# into the sea floor (weed and barnacles at the waterline), and ends in a lower landing on the -y side for the boat,
# a ladder down into the water at the very end, and the sea-end clutter.
# Axes (same as pier.py): -x = seaward (Roblox +x after the mirror), -y = the landing side (Roblox -z), z = 0 = water.
# The water and sand are the game's terrain, so no base plate. No Collide data: WorldService adds walk boxes.
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kitchenkit import ring, disc
from pier import vring, ball, PALETTE as PIER_PALETTE, GLOW
import thaiseaside as T   # set T props (squid rack, crab bucket, fish traps, net pile) dress the middle of the deck

S, TAU = math.sin, math.tau
EASE = lambda u: (lambda c: c * c * (3 - 2 * c))(min(max(u, 0.0), 1.0))

NAME = 'PierLong'
STUDS = 4.5  # x1.5 game scale for big things (same as Pier): deck 12 x 2.4 m = 54 x 10.8 studs, top 1.0 m = 4.5 studs
X0, X1, Y0, Y1, DZ, PL = -6.0, 6.0, -1.2, 1.2, 1.0, 0.06   # deck extents (X0 = sea end), deck top, plank thickness
FLOOR = -5.6                                               # post feet: past the deepest sea floor under the deck (-25 studs)
PXS = (-5.9, -4.0, -2.0, 0.0, 2.0, 4.0, 5.9)               # post pairs about every 2 m
POSTS = [(x, y) for x in PXS for y in (-1.1, 1.1)]
LX0, LX1, LY0, LY1, LZ = -5.5, -3.7, -2.3, -1.24, 0.5      # lower landing on the -y side near the sea end
TYRES = [('tyreA', -2.0, -1.1, -1), ('tyreB', 2.0, -1.1, -1), ('tyreC', -5.9, 1.1, 1), ('tyreD', 0.0, 1.1, 1)]
LAMP = (-5.55, 1.05)                                       # lamp post at the sea-end corner on the +y side
CHEST = (-4.75, 0.75)
CRATES = ((-3.85, 0.6, DZ), (-3.3, 0.6, DZ), (-3.58, 0.62, DZ + 0.3))
FLOATS = (('floatA', -2.55, 0.55), ('floatB', -2.1, 0.6))
ROPE = (-1.4, 0.6)
# Middle of the deck (user 2026-12-12 "ทำให้มันไม่โล่งหน่อย", then "ตกแต่งให้มันเกี่ยวข้องกัน ... เป็นธรรมชาติหน่อย"): set T
# props built by their own builders in thaiseaside.py, scaled so their studs match (T.STUDS 3.5 -> 4.5 here), turned a
# little off the deck lines and grouped as one fisherman's working day: the squid rack drying today's catch over a wet
# patch, the crab traps just emptied with the crab bucket beside them and a rope to the post, the net folded by the
# shore bollard and tied to it. They keep their own bones and motion.
TS = T.STUDS / STUDS
PALETTE = dict(PIER_PALETTE)
TKEY = {}
for _k, _c in T.PALETTE.items():          # same key + same colour: share it; a clash gets a fresh key
    if PALETTE.get(_k, _c) == _c: PALETTE[_k] = _c; TKEY[_k] = _k
    else:
        _n = next(a + b for a in 'QXZJ' for b in '0123456789' if a + b not in PALETTE and a + b not in T.PALETTE)
        PALETTE[_n] = _c; TKEY[_k] = _n
BODY = [T.ROOT, ('body', (0, 0, 0), (0, 0, 0.3), 'root')]
# (builder, centre x, centre y on the deck, yaw degrees, bone prefix, the prop's bones); the prop's 'root' becomes 'deck'
PROPS = [(T.build_rack, 1.05, 0.68, 6, 'rk', T.RACK_BONES),
         (T.build_traps, 3.4, 0.8, 165, 'ft', BODY),
         (T.build_bucket, 2.5, 0.62, 30, 'cb', T.CRAB_BONES),
         (T.build_netpile, 5.0, 0.55, 8, 'np', BODY)]


def _tp(p, cx, cy, yaw):
    c, s = math.cos(math.radians(yaw)), math.sin(math.radians(yaw))
    x, y = p[0] * TS, p[1] * TS
    return (cx + x * c - y * s, cy + x * s + y * c, DZ + p[2] * TS)


def _bmap(pre, bones):
    m = {'root': 'deck'}
    m.update({n: pre + n for n, *_ in bones if n != 'root'})
    return m


class Sub:
    """the K a set-T builder sees: turns, moves and scales every box onto the deck, renames colour keys and bones"""
    def __init__(self, K, cx, cy, yaw, bmap):
        from mathutils import Euler
        self.K, self.cx, self.cy, self.yaw, self.bm = K, cx, cy, yaw, bmap
        self.Rz = Euler((0, 0, math.radians(yaw))).to_matrix()
        self.Euler = Euler

    def span(self, y0, y1, x0, x1, z0, z1, k, bone):
        self.box(((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2), (abs(x1 - x0), abs(y1 - y0), abs(z1 - z0)), k, bone)

    def box(self, c, s, k, bone, rot=(0, 0, 0), R=None):
        R = R if R is not None else self.Euler([math.radians(a) for a in rot]).to_matrix()
        self.K.box(_tp(c, self.cx, self.cy, self.yaw), tuple(a * TS for a in s), TKEY[k], self.bm[bone],
                   R=self.Rz @ R)

    def limb(self, a, c, w, d, k, bone, extend=0.0):
        t = lambda p: _tp(p, self.cx, self.cy, self.yaw)
        self.K.limb(t(a), t(c), w * TS, d * TS, TKEY[k], self.bm[bone], extend * TS)


PROP_BONES = [(_bmap(pre, bs)[n], _tp(h, cx, cy, yaw), _tp(t, cx, cy, yaw), _bmap(pre, bs)[p])
              for _, cx, cy, yaw, pre, bs in PROPS for n, h, t, p in bs if n != 'root']


def scene(K):
    """what ties the middle together: wet wood under the drying squid, ropes from the trap and the net to the posts"""
    span = K.span
    for y0, y1, x0, x1 in ((0.45, 0.8, 0.55, 1.05), (0.55, 0.9, 1.05, 1.45), (0.3, 0.5, 0.8, 1.2)):
        span(y0, y1, x0, x1, DZ, DZ + 0.004, 'W4', 'deck')
    for i in range(5):                                                   # drips
        span(0.62 + 0.05 * (i % 2), 0.66 + 0.05 * (i % 2), 0.7 + 0.17 * i, 0.74 + 0.17 * i, DZ, DZ + 0.006, 'W3', 'deck')
    rope = lambda a, b: K.limb(a, b, 0.035, 0.035, 'RP', 'deck', 0.02)
    rope((3.95, 0.72, DZ + 0.2), (3.97, 0.97, DZ + 0.12))                 # trap tail to the post at x 4
    rope((3.97, 0.97, DZ + 0.12), (3.9, 1.0, DZ + 0.28))
    rope((5.62, 0.95, DZ + 0.03), (5.78, 1.05, DZ + 0.03))               # net float line to the shore bollard
    rope((5.78, 1.05, DZ + 0.03), (5.82, 1.06, DZ + 0.18))
    for x, y in ((2.2, 0.28), (2.32, 0.2)):                               # water splashed from the crab bucket
        span(y, y + 0.12, x, x + 0.2, DZ, DZ + 0.004, 'W4', 'deck')

BONES = [('root', (0, 0, 0), (0, 0, 0.3), None),
         ('deck', (0, 0, 0.0), (0, 0, DZ), 'root'),
         ('lamp', (LAMP[0], 0.85, 2.35), (LAMP[0], 0.85, 2.05), 'deck'),
         ('lid', (CHEST[0], CHEST[1] + 0.2, DZ + 0.42), (CHEST[0], CHEST[1], DZ + 0.42), 'deck')] + \
        [(b, (x, y, DZ + 0.16), (x, y, DZ + 0.32), 'deck') for b, x, y in FLOATS] + \
        [(b, (x, y + 0.12 * s, DZ - 0.05), (x, y + 0.12 * s, DZ - 0.45), 'deck') for b, x, y, s in TYRES] + \
        PROP_BONES
PREVIEW = dict(target=(0, 0, -1.6), ortho=13.0, shots=[('Open', 30)], loop='Idle')


def posts(span):
    """post pairs from the sea floor up through the deck, bollard tops, weed + barnacles at the waterline,
    a cross beam above the water and a darker, weedy stretch below it"""
    for x, y in POSTS:
        top = DZ + 0.32
        span(y - 0.09, y + 0.09, x - 0.09, x + 0.09, FLOOR, top, 'W3', 'deck')
        span(y - 0.1, y + 0.1, x - 0.1, x + 0.1, top - 0.03, top, 'W4', 'deck')            # cap
        span(y - 0.095, y + 0.095, x - 0.095, x + 0.095, -1.2, 0.14, 'W4', 'deck')          # wet, dark below the line
        span(y - 0.096, y + 0.096, x - 0.096, x + 0.096, -0.05, 0.14, 'GN', 'deck')         # weed band
        span(y - 0.097, y + 0.097, x - 0.03, x + 0.02, 0.14, 0.2, 'G2', 'deck')
        span(y - 0.097, y + 0.097, x + 0.03, x + 0.06, -0.6, -0.05, 'G2', 'deck')           # weed hanging down
        for dz in (0.24, 0.31, -0.35):
            span(y - 0.096, y - 0.09, x - 0.06 + dz / 10, x - 0.03 + dz / 10, dz, dz + 0.03, 'BR', 'deck')   # barnacles
        if x in (-5.9, -2.0, 2.0, 5.9):                                                    # rope on some bollards
            span(y - 0.1, y + 0.1, x - 0.1, x + 0.1, DZ + 0.12, DZ + 0.16, 'RP', 'deck')
            span(y - 0.1, y + 0.1, x - 0.1, x + 0.1, DZ + 0.17, DZ + 0.21, 'R2', 'deck')
    for x in PXS:                                                                          # cross beam per pair
        span(Y0 + 0.1, Y1 - 0.1, x - 0.04, x + 0.04, 0.45, 0.53, 'W4', 'deck')
        span(Y0 + 0.1, Y1 - 0.1, x - 0.035, x + 0.035, -2.6, -2.52, 'W4', 'deck')           # low brace under water


def deck(span):
    # stringers under the planks, fascia boards along both sides
    for y in (-0.95, 0.0, 0.95):
        span(y - 0.06, y + 0.06, X0, X1, DZ - PL - 0.12, DZ - PL, 'W4', 'deck')
    span(Y0 - 0.04, Y0, X0, X1, DZ - 0.2, DZ, 'W3', 'deck')
    span(Y1, Y1 + 0.04, X0, X1, DZ - 0.2, DZ, 'W3', 'deck')
    # planks across the deck: 0.2 m boards, small gaps, three tones, nails on every other board, grain, knots
    x, i = X0, 0
    while x < X1 - 1e-6:
        k = ('W1', 'W2', 'W1', 'W3')[i % 4]
        x1 = min(x + 0.18, X1)
        span(Y0, Y1, x, x1, DZ - PL, DZ, k, 'deck')
        if i % 2 == 0:
            for y in (-0.95, 0.0, 0.95):
                span(y - 0.012, y + 0.012, x + 0.08, x + 0.104, DZ, DZ + 0.006, 'NL', 'deck')
        gy = -0.6 + 0.37 * ((i * 7) % 5)
        span(gy, gy + 0.3, x + 0.07, x + 0.085, DZ, DZ + 0.004, 'W4', 'deck')
        if i % 5 == 2:
            span(gy - 0.3, gy - 0.26, x + 0.05, x + 0.09, DZ, DZ + 0.005, 'KN', 'deck')
        x = x1 + 0.02; i += 1


def shore_steps(span):
    """three wide steps down from the shore end of the deck onto the sand, with side stringers"""
    for s in range(3):
        z = DZ - 0.25 * (s + 1)                       # treads at 0.75, 0.5, 0.25
        xa = X1 + 0.3 * s; xb = xa + 0.3
        span(Y0 + 0.1, Y1 - 0.1, xa, xb, z - 0.06, z, ('W1', 'W2', 'W1')[s], 'deck')
        span(Y0 + 0.1, Y1 - 0.1, xb - 0.04, xb, z - 0.25, z - 0.06, 'W3', 'deck')            # riser
        span(Y0 + 0.13, Y0 + 0.155, xa + 0.14, xa + 0.164, z, z + 0.006, 'NL', 'deck')
        span(Y1 - 0.155, Y1 - 0.13, xa + 0.14, xa + 0.164, z, z + 0.006, 'NL', 'deck')
    for y in (Y0 + 0.02, Y1 - 0.1):                                                         # stringers, stepped
        for s in range(3):
            span(y, y + 0.08, X1 + 0.3 * s, X1 + 0.3 * (s + 1), -0.1, DZ - 0.25 * (s + 1) - 0.06, 'W3', 'deck')


def landing(span):
    """lower landing on the -y side for climbing out of the boat, two steps up to the deck, a cleat"""
    for px in (LX0 + 0.08, (LX0 + LX1) / 2, LX1 - 0.08):
        span(LY0 + 0.02, LY0 + 0.16, px - 0.07, px + 0.07, FLOOR, LZ, 'W3', 'deck')
        span(LY0 + 0.015, LY0 + 0.165, px - 0.075, px + 0.075, -0.05, 0.12, 'GN', 'deck')
        span(LY0 + 0.015, LY0 + 0.165, px - 0.075, px + 0.075, -1.2, -0.05, 'W4', 'deck')
    span(LY0 + 0.04, LY0 + 0.14, LX0, LX1, 0.22, 0.3, 'W4', 'deck')                        # rail under the boards
    xx, j = LX0, 0
    while xx < LX1 - 1e-6:
        span(LY0, LY1, xx, min(xx + 0.16, LX1), LZ - PL, LZ, ('W2', 'W1')[j % 2], 'deck')
        if j % 2 == 0:
            span(LY0 + 0.1, LY0 + 0.122, xx + 0.06, xx + 0.082, LZ, LZ + 0.006, 'NL', 'deck')
        xx += 0.18; j += 1
    for s in range(2):
        z = LZ + 0.17 * (s + 1)
        ya, yb = -1.24 - 0.22 * (1 - s) - 0.2, -1.24 - 0.22 * (1 - s)
        span(ya, yb, LX0 + 0.1, LX1 - 0.4, z - 0.05, z, 'W1', 'deck')
        span(ya, yb, LX0 + 0.1, LX0 + 0.16, LZ, z - 0.05, 'W3', 'deck')
        span(ya, yb, LX1 - 0.46, LX1 - 0.4, LZ, z - 0.05, 'W3', 'deck')
    cx = LX1 - 0.25                                                                        # mooring cleat
    span(LY0 + 0.04, LY0 + 0.12, cx - 0.14, cx + 0.14, LZ, LZ + 0.04, 'M2', 'deck')
    span(LY0 + 0.06, LY0 + 0.1, cx - 0.04, cx + 0.04, LZ + 0.04, LZ + 0.1, 'M2', 'deck')
    span(LY0 + 0.05, LY0 + 0.11, cx - 0.16, cx + 0.16, LZ + 0.1, LZ + 0.13, 'ME', 'deck')


def ladder(span):
    """ladder down the sea end into the water"""
    for y in (-0.25, 0.25):
        span(y - 0.03, y + 0.03, X0 - 0.12, X0 - 0.06, -1.0, DZ + 0.3, 'W3', 'deck')
    for z in (-0.6, -0.35, -0.1, 0.15, 0.4, 0.65, 0.9):
        span(-0.25, 0.25, X0 - 0.12, X0 - 0.07, z, z + 0.04, 'W2', 'deck')
    span(-0.28, 0.28, X0 - 0.13, X0 - 0.05, -0.05, 0.12, 'GN', 'deck')


def clutter(span):
    # tyres hung on the posts by a short rope
    for b, px, py, s in TYRES:
        yo = py + s * 0.12
        y0, y1 = (yo - 0.06, yo + 0.04) if s < 0 else (yo - 0.04, yo + 0.06)
        vring(span, px, DZ - 0.33, 0.1, 0.22, y0, y1, 'TY', b)
        oy0, oy1 = (y0 - 0.012, y0) if s < 0 else (y1, y1 + 0.012)
        vring(span, px, DZ - 0.33, 0.13, 0.19, oy0, oy1, 'T2', b)
        span(yo - 0.015, yo + 0.015, px - 0.015, px + 0.015, DZ - 0.12, DZ - 0.04, 'RP', b)
    # coil of rope with a loose tail
    rx, ry = ROPE
    for i2, (r_out, k) in enumerate(((0.22, 'RP'), (0.2, 'R2'), (0.18, 'RP'))):
        ring(span, 0.1, r_out, DZ + i2 * 0.03, DZ + (i2 + 1) * 0.03, k, 'deck', cx=rx, cy=ry, step=0.04)
    for i2 in range(6):
        span(ry + 0.17 + i2 * 0.04, ry + 0.21 + i2 * 0.04, rx + 0.13 + 0.02 * S(i2), rx + 0.17 + 0.02 * S(i2),
             DZ, DZ + 0.025, 'RP', 'deck')
    # two orange floats with a white band
    for b, cx, cy in FLOATS:
        ball(span, cx, cy, DZ + 0.17, 0.16, 'OR', b)
        disc(span, 0.165, DZ + 0.16, DZ + 0.19, 'WH', b, cx=cx, cy=cy, step=0.04)
        span(cy - 0.02, cy + 0.02, cx - 0.02, cx + 0.02, DZ + 0.33, DZ + 0.36, 'BK', b)
    # blue fish crates: two on the deck, one on top
    for cx, cy, z in CRATES:
        span(cy - 0.22, cy + 0.22, cx - 0.26, cx + 0.26, z, z + 0.3, 'BL', 'deck')
        span(cy - 0.225, cy + 0.225, cx - 0.265, cx + 0.265, z + 0.26, z + 0.3, 'B2', 'deck')
        for sx in (-0.15, 0.0, 0.15):
            span(cy - 0.226, cy - 0.22, cx + sx - 0.05, cx + sx + 0.05, z + 0.06, z + 0.2, 'B3', 'deck')
            span(cy + 0.22, cy + 0.226, cx + sx - 0.05, cx + sx + 0.05, z + 0.06, z + 0.2, 'B3', 'deck')
        span(cy - 0.08, cy + 0.08, cx - 0.266, cx - 0.26, z + 0.2, z + 0.25, 'B3', 'deck')
        span(cy - 0.08, cy + 0.08, cx + 0.26, cx + 0.266, z + 0.2, z + 0.25, 'B3', 'deck')
    span(0.25, 0.4, CRATES[1][0] + 0.3, CRATES[1][0] + 0.52, DZ, DZ + 0.003, 'WH', 'deck')    # fish-scale stain
    # wooden chest with metal bands and a lock; the lid opens
    CX, CY = CHEST
    span(CY - 0.2, CY + 0.2, CX - 0.32, CX + 0.32, DZ, DZ + 0.42, 'CH', 'deck')
    span(CY - 0.16, CY + 0.16, CX - 0.28, CX + 0.28, DZ + 0.1, DZ + 0.42, 'W4', 'deck')
    span(CY - 0.21, CY + 0.21, CX - 0.33, CX + 0.33, DZ, DZ + 0.05, 'C2', 'deck')
    for bx in (-0.24, 0.24):
        span(CY - 0.205, CY + 0.205, CX + bx - 0.03, CX + bx + 0.03, DZ, DZ + 0.42, 'ME', 'deck')
    span(CY - 0.205, CY - 0.2, CX - 0.04, CX + 0.04, DZ + 0.3, DZ + 0.38, 'M2', 'deck')
    span(CY - 0.206, CY - 0.2, CX - 0.26, CX - 0.235, DZ + 0.12, DZ + 0.22, 'RS', 'deck')          # rust drip
    for k2, dz in (('WH', 0.11), ('OR', 0.13)):
        span(CY - 0.1, CY + 0.08, CX - 0.2 + dz, CX - 0.05 + dz, DZ + 0.1, DZ + 0.1 + dz * 0.6, k2, 'deck')
    span(CY - 0.2, CY + 0.2, CX - 0.32, CX + 0.32, DZ + 0.42, DZ + 0.52, 'CH', 'lid')
    span(CY - 0.21, CY + 0.21, CX - 0.33, CX + 0.33, DZ + 0.52, DZ + 0.55, 'C2', 'lid')
    for bx in (-0.24, 0.24):
        span(CY - 0.205, CY + 0.205, CX + bx - 0.03, CX + bx + 0.03, DZ + 0.42, DZ + 0.56, 'ME', 'lid')
    span(CY - 0.215, CY - 0.205, CX - 0.03, CX + 0.03, DZ + 0.4, DZ + 0.47, 'M2', 'lid')
    # lamp post at the sea-end corner: post, arm, hook, lantern (glows at night)
    LX, LY = LAMP
    span(LY - 0.06, LY + 0.06, LX - 0.06, LX + 0.06, DZ, 2.55, 'W3', 'deck')
    span(LY - 0.1, LY + 0.1, LX - 0.1, LX + 0.1, DZ, DZ + 0.08, 'W4', 'deck')
    span(LY - 0.24, LY + 0.04, LX - 0.04, LX + 0.04, 2.45, 2.52, 'W3', 'deck')
    span(LY - 0.24, LY - 0.1, LX - 0.035, LX + 0.035, 2.33, 2.37, 'W4', 'deck')
    span(0.81, 0.83, LX - 0.01, LX + 0.01, 2.36, 2.45, 'M2', 'lamp')
    span(0.74, 0.96, LX - 0.11, LX + 0.11, 2.08, 2.11, 'M2', 'lamp')
    span(0.76, 0.94, LX - 0.09, LX + 0.09, 2.11, 2.3, 'LT', 'lamp')
    for ox, oy in ((-0.09, -0.09), (0.09, -0.09), (-0.09, 0.09), (0.09, 0.09)):
        span(0.85 + oy - 0.012, 0.85 + oy + 0.012, LX + ox - 0.012, LX + ox + 0.012, 2.11, 2.3, 'BK', 'lamp')
    span(0.73, 0.97, LX - 0.12, LX + 0.12, 2.3, 2.34, 'M2', 'lamp')
    span(0.79, 0.91, LX - 0.06, LX + 0.06, 2.34, 2.36, 'M2', 'lamp')
    # mooring cleats on the boat side, a life ring hung on the back fascia
    for cx in (-3.0, -1.0):
        span(Y0 + 0.04, Y0 + 0.12, cx - 0.14, cx + 0.14, DZ, DZ + 0.04, 'M2', 'deck')
        span(Y0 + 0.06, Y0 + 0.1, cx - 0.04, cx + 0.04, DZ + 0.04, DZ + 0.1, 'M2', 'deck')
        span(Y0 + 0.05, Y0 + 0.11, cx - 0.16, cx + 0.16, DZ + 0.1, DZ + 0.13, 'ME', 'deck')
    vring(span, -1.0, DZ - 0.25, 0.12, 0.22, Y1 + 0.04, Y1 + 0.1, 'OR', 'deck')
    vring(span, -1.0, DZ - 0.25, 0.15, 0.19, Y1 + 0.1, Y1 + 0.11, 'WH', 'deck')


def build(K):
    span = K.span
    posts(span); deck(span); shore_steps(span); landing(span); ladder(span); clutter(span)
    for fn, cx, cy, yaw, pre, bs in PROPS:
        fn(Sub(K, cx, cy, yaw, _bmap(pre, bs)))
    scene(K)


CRAB_IDLE = T.crab_clips()['Idle'][1]   # 60-frame loop: runs twice in our 120


def idle(f):   # lantern swings, tyres sway on their ropes, floats rock, squid and fish sway, the crab waves;
    ph = TAU * f / 120   # the long deck itself stays still
    crab = {'cb' + b: v for b, v in CRAB_IDLE(f).items()}
    twitch = max(0.0, S(ph * 4)) ** 6 * S(f * 1.9)      # a fish caught in the trap kicks it now and then
    return {**crab, 'ftbody': (0, 2.5 * twitch, 0), 'npbody': (0.8 * S(ph + 2), 0, 0.6 * S(ph * 2)),
            'rksquid': (3 * S(ph), 1.8 * S(2 * ph), 0), 'rkfish': (3 * S(ph + 1.4), 1.8 * S(2 * ph + 1), 0),
            'lamp': (6 * S(ph), 4 * S(ph * 2 + 1), 0),
            'tyreA': (5 * S(ph + 0.4), 0, 3 * S(ph)), 'tyreB': (4 * S(ph + 1.6), 0, 3 * S(ph + 2)),
            'tyreC': (5 * S(ph + 2.4), 0, 2 * S(ph + 1)), 'tyreD': (4 * S(ph + 3.1), 0, 3 * S(ph + 0.5)),
            'floatA': (5 * S(ph * 2), 6 * S(ph * 2 + 1), 0), 'floatB': (4 * S(ph * 2 + 2), 5 * S(ph * 2 + 3), 0),
            'lid': (-3 * max(0.0, S(ph * 3)) ** 4, 0, 0)}


def open_(f):  # chest lid swings open, holds, closes; lantern rocks harder
    u = f / 90
    a = 100 * (EASE(u / 0.3) if u < 0.6 else 1 - EASE((u - 0.6) / 0.35))
    d = idle(f)
    d['lid'] = (-a, 0, 0)
    d['lamp'] = (14 * S(TAU * f / 45), 6 * S(TAU * f / 30), 0)
    return d


CLIPS = {'Idle': (120, idle), 'Open': (90, open_)}

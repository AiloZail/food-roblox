# ชุด S หน้าร้านและตลาด (ref: design/refs/equipment/S-shop-props.jpg). Units metres at real size, Z up, front = -Y.
# STUDS 4.5 = x1.5 game scale for furniture and stalls (user 2026-12-10 picked B). No text anywhere: the shop sign and the
# A-frame board carry pictures only. Top-level imports are plain Python (clipscale.py imports the wrappers); landkit
# (mathutils) is imported inside the builders that need it, which only run in Blender.
import math, os, random, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from tableware import disc, ring, faceted_wall
from idlekit import part, bone, wave, wobble, gust, sway

TAU = math.tau
STUDS = 4.5
PALETTE = dict(
    W1='a8743f', W2='8a5a30', W3='6a4222', W4='c08850', NL='5a5a5a',
    AR='d8352c', AW='f6f2ea', AB='2f5fb8',
    CR='d8281c', LM='7cc43a', L2='5aa02c', MG='f2c230', MO='e8a020', VG='3f9e3a', V2='68c050', TM='e8442c',
    BA='d8b878', BD='b8955a',
    ST='c4cad2', S2='9aa1ab', S3='e2e6ea', HK='3a3a40', CL='e9e4d8',
    PT='c4703a', P2='a85a2c', SO='5a3a22', GN='3f9a3a', G2='5ab84f', G3='2c7a2c',
    RP='c8a86a', R2='a88a50', MA='d2b47a', MB='b89458',
    PL='f4f6f8', PB='3d6fc4', FG='c8742a', FC='6a3a1a', FL='e8a04a', EO='ffa230', EM='ff5a1c',
    BW='bfe3f2', CG='5aa83a', C2='3f8a2c', CW='f4f0e0', SW='f6f6f6',
    Q1='3fa06a', Q2='3f8ad0', Q3='4ab8b0', QH='e6f6f2',
    LR='e03a2a', LO='f08a2a', LY='f2c84a', LD='a8281c', GB='e0a92a', BK='2a2a2a',
    PY='ffd83a', PF='ffd83a', PK='b8874a', RD='d8352c', SR='b02a22',
)
GLOW = {'EO', 'EM'}
GLASS = {'Q1', 'Q2', 'Q3'}
BONES = [('root', (0, 0, 0), (0, 0, 0.1), None)]
STATIC = {'Idle': (60, lambda f: {})}


def legs4(span, x0, x1, y0, y1, z0, z1, k, w=0.07):
    for x in (x0, x1 - w):
        for y in (y0, y1 - w):
            span(y, y + w, x, x + w, z0, z1, k, 'root')


# ---------- market stalls ----------
def awning(K, keys, x0, x1, yb, zb, yf, zf, n=7):
    """striped sloping awning from the back edge (yb, zb) down to the front (yf, zf), scalloped valance on the front"""
    ang = math.degrees(math.atan2(zb - zf, yb - yf))
    ln = math.hypot(yb - yf, zb - zf) + 0.06
    w = (x1 - x0) / n
    for i in range(n):
        x = x0 + (i + 0.5) * w
        k = keys[i % 2]
        K.box((x, (yb + yf) / 2, (zb + zf) / 2 + 0.03), (w, ln, 0.05), k, 'root', (-ang, 0, 0))
        K.span(yf - 0.04, yf - 0.01, x - w / 2, x + w / 2, zf - 0.13, zf + 0.02, k, 'valance')        # valance tab
        K.span(yf - 0.04, yf - 0.01, x - w / 2 + 0.03, x + w / 2 - 0.03, zf - 0.17, zf - 0.13, k, 'valance')
    K.span(yb - 0.03, yb + 0.05, x0 - 0.04, x1 + 0.04, zb - 0.02, zb + 0.06, 'W3', 'root')          # back beam


def stall_frame(K, closed):
    span = K.span
    X, Y, H = 0.75, 0.42, 0.85
    if closed:   # counter with a planked front, top overhangs
        for i in range(10):
            x = -X + 0.02 + i * 0.146
            span(-Y, -Y + 0.04, x, x + 0.14, 0.0, H - 0.05, ('W1', 'W2', 'W4')[i % 3], 'root')
        span(-Y + 0.04, Y, -X + 0.02, X - 0.02, 0.0, H - 0.05, 'W3', 'root')
        span(-Y - 0.01, -Y + 0.05, -X, X, 0.08, 0.14, 'W3', 'root')
        span(-Y - 0.01, -Y + 0.05, -X, X, H - 0.2, H - 0.14, 'W3', 'root')
    else:        # open table: legs, a low shelf rail, a front cross brace
        legs4(span, -X + 0.04, X - 0.04, -Y + 0.04, Y - 0.04, 0.0, H - 0.05, 'W3')
        span(-Y + 0.04, -Y + 0.1, -X + 0.1, X - 0.1, 0.25, 0.31, 'W2', 'root')
        K.limb((-X + 0.1, -Y + 0.07, 0.3), (-0.05, -Y + 0.07, H - 0.08), 0.05, 0.04, 'W2', 'root')
    for i in range(5):   # top boards
        y = -Y - 0.04 + i * 0.18
        span(y, y + 0.17, -X - 0.05, X + 0.05, H - 0.05, H, ('W1', 'W4')[i % 2], 'root')
    for x in (-X, X - 0.07):   # posts: back taller so the awning slopes forward
        span(-Y, -Y + 0.07, x, x + 0.07, H, 1.9, 'W2', 'root')
        span(Y - 0.07, Y, x, x + 0.07, 0.0, 2.15, 'W2', 'root')
        span(-Y + 0.07, Y - 0.07, x + 0.01, x + 0.06, 1.85, 1.91, 'W3', 'root')


def basket_of(K, cx, cy, z, fill, rng):
    """shallow woven basket heaped with produce"""
    disc(K.span, 0.11, z, z + 0.03, 'BD', 'root', cx=cx, cy=cy, step=0.04)
    ring(K.span, 0.11, 0.14, z + 0.03, z + 0.09, 'BA', 'root', cx=cx, cy=cy, step=0.04)
    ring(K.span, 0.12, 0.15, z + 0.09, z + 0.11, 'BD', 'root', cx=cx, cy=cy, step=0.04)
    if fill == 'greens':
        for i in range(7):
            a = TAU * i / 7
            K.box((cx + 0.06 * math.cos(a), cy + 0.06 * math.sin(a), z + 0.14), (0.1, 0.05, 0.1), ('VG', 'V2')[i % 2], 'root',
                  (rng.uniform(-30, 30), rng.uniform(-30, 30), math.degrees(a)))
        K.box((cx, cy, z + 0.17), (0.08, 0.08, 0.1), 'V2', 'root', (0, 0, 20))
        return
    keys, s, n = {'chili': (('CR', 'TM'), 0.04, 14), 'lime': (('LM', 'L2'), 0.06, 9), 'mango': (('MG', 'MO'), 0.08, 5),
                  'tomato': (('TM', 'CR'), 0.065, 8)}[fill]
    for i in range(n):
        a, r = rng.uniform(0, TAU), rng.uniform(0, 0.08)
        zz = z + 0.08 + s / 2 + (0.08 - r) * 0.6
        sz = (s * 1.6, s * 0.7, s * 0.7) if fill == 'chili' else ((s * 1.3, s, s) if fill == 'mango' else (s, s, s))
        K.box((cx + r * math.cos(a), cy + r * math.sin(a), zz), sz, keys[i % 2], 'root', (0, rng.uniform(-15, 15), rng.uniform(0, 180)))


def build_market_stall(K):
    """morning fresh-food stall: red and white awning over an open table of baskets (replaces the yellow Market_* boxes)"""
    stall_frame(K, closed=False)
    awning(K, ('AR', 'AW'), -0.8, 0.8, 0.45, 2.15, -0.6, 1.85)
    rng = random.Random(3)
    for (cx, cy), fill in zip(((-0.5, -0.18), (-0.1, -0.2), (0.32, -0.16), (-0.32, 0.18), (0.08, 0.2), (0.48, 0.18)),
                              ('chili', 'lime', 'mango', 'greens', 'tomato', 'lime')):
        basket_of(K, cx, cy, 0.85, fill, rng)


def pot(K, cx, cy, z, r, h, k='ST', k2='S2'):
    ring(K.span, r - 0.02, r, z, z + h, k, 'root', cx=cx, cy=cy, step=0.04)
    disc(K.span, r, z, z + 0.02, k2, 'root', cx=cx, cy=cy, step=0.04)
    ring(K.span, r - 0.02, r + 0.015, z + h - 0.02, z + h, k2, 'root', cx=cx, cy=cy, step=0.04)
    K.span(cy - 0.015, cy + 0.015, cx - r - 0.05, cx - r, z + h - 0.06, z + h - 0.03, 'HK', 'root')
    K.span(cy - 0.015, cy + 0.015, cx + r, cx + r + 0.05, z + h - 0.06, z + h - 0.03, 'HK', 'root')


def build_tool_stall(K):
    """morning equipment shop: blue and white awning over a planked counter, a shelf of pots, wok, mortar and bowls
    (replaces the blue Shop_* boxes)"""
    span = K.span
    stall_frame(K, closed=True)
    awning(K, ('AB', 'AW'), -0.8, 0.8, 0.45, 2.15, -0.6, 1.85)
    span(0.24, 0.4, -0.68, 0.68, 1.3, 1.34, 'W1', 'root')                       # back shelf
    for x in (-0.6, 0.0, 0.6):
        K.limb((x, 0.38, 1.14), (x, 0.26, 1.3), 0.04, 0.03, 'W3', 'root')
    pot(K, -0.45, 0.32, 1.34, 0.09, 0.14)
    pot(K, -0.15, 0.32, 1.34, 0.07, 0.12, 'S3', 'ST')
    for i in range(3):                                                         # bowl stack on the shelf
        disc(span, 0.07 - i * 0.004, 1.34 + i * 0.03, 1.37 + i * 0.03, ('CL', 'PB', 'CL')[i], 'root', cx=0.2, cy=0.32, step=0.03)
    disc(span, 0.06, 1.34, 1.4, 'CL', 'root', cx=0.48, cy=0.32, step=0.03)
    # on the counter: wok, mortar and pestle, ladle, stacked bowls
    disc(span, 0.12, 0.85, 0.88, 'HK', 'root', cx=-0.4, cy=-0.05, step=0.04)
    ring(span, 0.12, 0.17, 0.88, 0.94, 'HK', 'root', cx=-0.4, cy=-0.05, step=0.04)
    span(-0.065, -0.035, -0.69, -0.57, 0.9, 0.93, 'W2', 'root')
    faceted_wall(K, lambda d: 0.08 + d * 0.5, lambda d: 0.045 + d * 0.5, 0.85, 0.97, ['HK', 'S2'], 'root', v=0.03, layer=0.04)
    K.limb((0.08, -0.02, 0.93), (0.16, -0.08, 1.08), 0.04, 0.04, 'W2', 'root')
    pot(K, 0.4, -0.02, 0.85, 0.1, 0.11)
    K.limb((0.55, -0.2, 0.86), (0.25, -0.2, 0.87), 0.03, 0.02, 'S3', 'root')


# ---------- front of house ----------
def build_host_stand(K):
    """host podium where you rearrange the shop (replaces HostStand): planked body, slanted top, a pot plant and a bowl"""
    span = K.span
    span(-0.27, 0.27, -0.33, 0.33, 0.0, 0.08, 'W3', 'root')
    for i in range(6):
        x = -0.27 + i * 0.09
        span(-0.2, 0.2, x, x + 0.088, 0.08, 0.98, ('W1', 'W2', 'W4')[i % 3], 'root')
    span(-0.215, -0.19, -0.27, 0.27, 0.18, 0.24, 'W3', 'root')
    span(-0.215, -0.19, -0.27, 0.27, 0.86, 0.92, 'W3', 'root')
    K.box((0, -0.02, 1.0), (0.66, 0.5, 0.05), 'W2', 'root', (-8, 0, 0))
    K.box((0, -0.02, 1.028), (0.6, 0.44, 0.02), 'W1', 'root', (-8, 0, 0))
    faceted_wall(K, lambda d: 0.06 + d * 0.3, lambda d: 0.0, 1.03, 1.15, ['PT', 'P2'], 'root', v=0.03, layer=0.04)   # pot
    disc(span, 0.06, 1.15, 1.16, 'SO', 'root', step=0.03)
    for i in range(4):
        a = TAU * i / 4 + 0.4
        K.limb((0, 0, 1.15), (0.1 * math.cos(a), 0.1 * math.sin(a), 1.3), 0.06, 0.02, ('GN', 'G2')[i % 2], 'leaves')
    disc(span, 0.06, 1.05, 1.09, 'L2', 'root', cx=0.18, cy=-0.08, step=0.03)  # bowl of limes
    for dx, dy in ((0.16, -0.09), (0.2, -0.06), (0.18, -0.11)):
        span(dy - 0.02, dy + 0.02, dx - 0.02, dx + 0.02, 1.09, 1.12, 'LM', 'root')


def build_shop_sign(K):
    """hanging picture sign (replaces ShopSign): gallows post, two ropes, a plank board showing a grilled fish on a plate
    over flames. The board swings on its own bone."""
    span = K.span
    span(-0.06, 0.06, -0.7, -0.58, 0.0, 2.5, 'W2', 'root')                     # post
    span(-0.1, 0.1, -0.74, -0.54, 0.0, 0.12, 'W3', 'root')
    span(-0.05, 0.05, -0.7, 0.62, 2.36, 2.46, 'W2', 'root')                    # arm
    K.limb((-0.6, 0.0, 1.95), (-0.25, 0.0, 2.38), 0.06, 0.06, 'W3', 'root')    # brace
    for x in (-0.32, 0.32):
        span(-0.012, 0.012, x - 0.012, x + 0.012, 2.12, 2.36, 'RP', 'board')   # ropes
        span(-0.03, 0.03, x - 0.03, x + 0.03, 2.3, 2.38, 'R2', 'root')
    for i in range(4):                                                         # board planks
        z = 1.48 + i * 0.16
        span(-0.03, 0.03, -0.45, 0.45, z, z + 0.155, ('W1', 'W4')[i % 2], 'board')
    for a, b, c, d in ((-0.035, 0.035, -0.47, 0.47), ):
        span(a, b, c, d, 2.12, 2.16, 'W3', 'board')
        span(a, b, c, d, 1.44, 1.48, 'W3', 'board')
        span(a, b, -0.47, -0.43, 1.44, 2.16, 'W3', 'board')
        span(a, b, 0.43, 0.47, 1.44, 2.16, 'W3', 'board')
    yf = -0.035
    # picture on the front face (-y): white plate ellipse, grilled fish, flames below
    for j in range(7):
        zc = 1.84 + (j - 3) * 0.04
        w = 0.32 * math.sqrt(max(1 - ((j - 3) / 3.6) ** 2, 0))
        span(yf - 0.012, yf, -w, w, zc - 0.02, zc + 0.02, 'PL' if 0 < j < 6 else 'PB', 'board')
    for i in range(8):                                                         # fish body, head at -x
        x = -0.22 + i * 0.05
        h = 0.07 * math.sin(math.pi * (0.15 + 0.8 * i / 8)) ** 0.7
        span(yf - 0.024, yf - 0.012, x, x + 0.05, 1.84 - h, 1.84 + h, 'FG' if i % 2 else 'FL', 'board')
        if i % 2 == 0 and 0 < i < 7:
            span(yf - 0.028, yf - 0.024, x + 0.015, x + 0.03, 1.84 - h * 0.8, 1.84 + h * 0.8, 'FC', 'board')   # grill marks
    span(yf - 0.024, yf - 0.012, 0.18, 0.24, 1.78, 1.9, 'FG', 'board')          # tail
    span(yf - 0.03, yf - 0.024, -0.2, -0.17, 1.85, 1.88, 'BK', 'board')         # eye
    for i, x in enumerate((-0.2, -0.1, 0.0, 0.1, 0.2)):                          # flames
        hh = 0.1 + 0.04 * (i % 2)
        span(yf - 0.02, yf, x - 0.035, x + 0.035, 1.5, 1.5 + hh, 'EM', 'board')
        span(yf - 0.026, yf - 0.02, x - 0.018, x + 0.018, 1.5, 1.5 + hh * 0.7, 'EO', 'board')


SIGN_BONES = BONES + [('board', (0, 0, 2.36), (0, 0, 2.0), 'root')]
SIGN_CLIPS = {'Idle': (150, lambda f: {'board': (5 * math.sin(TAU * f / 150) + 2 * math.sin(TAU * f / 50), 0, 0)})}


def build_queue_rope(K):
    """queue line (replaces Door): two posts with knob caps, a sagging braided rope, a woven mat in front"""
    span = K.span
    for x in (-0.6, 0.6):
        span(0.1, 0.3, x - 0.1, x + 0.1, 0.0, 0.06, 'W3', 'root')
        span(0.16, 0.24, x - 0.04, x + 0.04, 0.06, 0.9, 'W2', 'root')
        span(0.15, 0.25, x - 0.05, x + 0.05, 0.9, 0.95, 'W1', 'root')
        span(0.17, 0.23, x - 0.03, x + 0.03, 0.95, 1.0, 'W3', 'root')
    prev = (-0.6, 0.2, 0.86)
    n = 10
    for i in range(1, n + 1):
        u = i / n
        p = (-0.6 + 1.2 * u, 0.2, 0.86 - 0.22 * 4 * u * (1 - u))
        K.limb(prev, p, 0.04, 0.04, ('RP', 'R2')[i % 2], 'rope')
        prev = p
    t = 0.12                                                                   # woven mat
    for i in range(9):
        for j in range(5):
            x, y = -0.54 + i * t, -0.62 + j * t
            span(y, y + t, x, x + t, 0.0, 0.025, ('MA', 'MB')[(i + j) % 2], 'root')
    for y0, y1 in ((-0.64, -0.62), (-0.02, 0.0)):
        span(y0, y1, -0.56, 0.56, 0.0, 0.03, 'R2', 'root')


def build_a_frame(K):
    """A-frame sandwich board: two leaning boards, the front one shows a fresh coconut drink picture"""
    A = 12.0
    sa, ca = math.sin(math.radians(A)), math.cos(math.radians(A))

    def px(u0, u1, v0, v1, n0, n1, k, side=-1):
        """box in the board plane: u along x, v up the board, n out of its face; side -1 = front board"""
        u, v, n = (u0 + u1) / 2, (v0 + v1) / 2, (n0 + n1) / 2
        y = side * (0.24 - v * sa) + side * n * ca
        z = v * ca + n * sa
        K.box((u, y, z), (u1 - u0, n1 - n0, v1 - v0), k, 'root', (side * A, 0, 0))

    for side in (-1, 1):
        with part(K, 'front' if side < 0 else 'root'):
            for u0 in (-0.32, 0.27):
                px(u0, u0 + 0.05, 0.0, 1.0, 0.0, 0.04, 'W2', side)                   # rails
            px(-0.32, 0.32, 0.95, 1.02, 0.0, 0.04, 'W3', side)                     # top bar
            px(-0.27, 0.27, 0.12, 0.95, 0.005, 0.03, 'W1', side)                   # panel
            px(-0.32, 0.32, 0.1, 0.14, 0.0, 0.045, 'W3', side)
    with part(K, 'front'):
        _a_frame_picture(px)


def _a_frame_picture(px):
    px(-0.22, 0.22, 0.24, 0.88, 0.03, 0.04, 'BW')                              # canvas (front only)
    for j in range(9):                                                         # coconut: stepped round shape
        v = 0.36 + j * 0.04
        w = 0.15 * math.sqrt(max(1 - ((j - 4) / 4.6) ** 2, 0))
        px(-w - 0.02, w - 0.02, v, v + 0.04, 0.04, 0.05, 'CG' if j % 3 else 'C2')
    px(-0.12, 0.08, 0.68, 0.72, 0.05, 0.058, 'CW')                              # cut top
    px(-0.08, 0.04, 0.72, 0.74, 0.05, 0.058, 'CW')
    for i in range(4):                                                         # straw going up and right
        px(0.0 + i * 0.03, 0.025 + i * 0.03, 0.7 + i * 0.035, 0.74 + i * 0.035, 0.05, 0.06, ('SW', 'CR')[i % 2])
    px(0.11, 0.135, 0.83, 0.86, 0.05, 0.06, 'SW')
    px(-0.13, 0.09, 0.66, 0.68, 0.05, 0.056, 'C2')                              # rim under the cut top


def build_glass_floats(K):
    """three glass fishing floats hanging together in a rope net (decor); the bundle sways on its own bone"""
    span = K.span
    balls = ((-0.06, 0.0, 0.45, 0.1, 'Q1'), (0.09, 0.01, 0.38, 0.095, 'Q2'), (0.0, -0.02, 0.2, 0.1, 'Q3'))
    for cx, cy, cz, r, k in balls:
        n = 8
        for i in range(n):
            zc = -r + (i + 0.5) * 2 * r / n
            rr = math.sqrt(max(r * r - zc * zc, 0))
            if rr > 0.02:
                disc(span, rr, cz + zc - r / n, cz + zc + r / n, k, 'net', cx=cx, cy=cy, step=0.04)
        ring(span, r - 0.01, r + 0.012, cz - 0.008, cz + 0.008, 'RP', 'net', cx=cx, cy=cy, step=0.04)   # net bands
        span(cy - r - 0.012, cy - r, cx - 0.008, cx + 0.008, cz - r * 0.8, cz + r * 0.8, 'RP', 'net')
        span(cy - 0.008, cy + 0.008, cx - r - 0.012, cx - r, cz - r * 0.8, cz + r * 0.8, 'RP', 'net')
        span(cy - 0.008, cy + 0.008, cx + r, cx + r + 0.012, cz - r * 0.8, cz + r * 0.8, 'RP', 'net')
        span(cy - r * 0.5 - 0.02, cy - r * 0.5, cx - r * 0.45, cx - r * 0.25, cz + r * 0.3, cz + r * 0.55, 'QH', 'net')   # shine
        K.limb((cx, cy, cz + r), (0.0, 0.0, 0.68), 0.015, 0.015, 'R2', 'net')
    ring(span, 0.02, 0.045, 0.68, 0.72, 'RP', 'net', step=0.02)
    span(-0.01, 0.01, -0.03, 0.03, 0.72, 0.8, 'RP', 'net')                       # hanging loop
    K.limb((0.0, 0.0, 0.1), (0.02, 0.0, 0.0), 0.015, 0.015, 'R2', 'net')          # tail knot


FLOAT_BONES = BONES + [('net', (0, 0, 0.8), (0, 0, 0.4), 'root')]
FLOAT_CLIPS = {'Idle': (140, lambda f: {'net': (3 * math.sin(TAU * f / 140), 0, 4 * math.sin(TAU * f / 70))})}


def build_potted_plant(K):
    """terracotta pot with a broad-leaf plant (banana-like leaves on long stalks); the leaves sway"""
    import landkit as L
    faceted_wall(K, lambda d: 0.14 + d * 0.15, lambda d: 0.0, 0.0, 0.33, ['PT', 'PT', 'P2'], 'root', v=0.04, layer=0.055)
    ring(K.span, 0.17, 0.22, 0.33, 0.39, 'P2', 'root', step=0.04)
    disc(K.span, 0.18, 0.33, 0.37, 'SO', 'root', step=0.04)
    leaves = ((10, 0.75, 0.42), (80, 0.95, 0.46), (150, 0.7, 0.4), (215, 0.88, 0.44), (285, 0.8, 0.42), (330, 1.0, 0.38))
    for i, (yaw, h, ln) in enumerate(leaves):
        a = math.radians(yaw)
        top = (0.08 * math.cos(a), 0.08 * math.sin(a), h)
        K.limb((0.02 * math.cos(a), 0.02 * math.sin(a), 0.36), top, 0.03, 0.03, 'G3', 'leaves')
        L.frond(K, top, yaw, [-35, -5, 25, 50], [ln * 0.28, ln * 0.3, ln * 0.25, ln * 0.2], [0.2, 0.26, 0.22, 0.12],
                ['GN', 'G2'] if i % 2 else ['G2', 'GN'], 'leaves', t=0.025, rib='G3')


PLANT_BONES = BONES + [('leaves', (0, 0, 0.38), (0, 0, 0.8), 'root')]
PLANT_CLIPS = {'Idle': (120, lambda f: {'leaves': (2.5 * math.sin(TAU * f / 120), 2 * math.sin(TAU * f / 80 + 1), 0)})}


LANT_X = (-0.72, -0.36, 0.0, 0.36, 0.72)
LANT_KEYS = ('LR', 'LO', 'LY', 'LO', 'LR')


def rope_z(x):
    return 1.2 - 0.18 * (1 - (x / 0.95) ** 2)


def build_lantern_string(K):
    """string of five paper lanterns on a sagging cord between two hooks; each lantern sways on its own bone"""
    span = K.span
    prev = (-0.95, 0.0, rope_z(-0.95))
    for i in range(1, 13):
        x = -0.95 + 1.9 * i / 12
        p = (x, 0.0, rope_z(x))
        K.limb(prev, p, 0.014, 0.014, 'BK', 'root')
        prev = p
    for x in (-0.95, 0.95):
        span(-0.02, 0.02, x - 0.02, x + 0.02, 1.18, 1.24, 'HK', 'root')
    for i, (x, k) in enumerate(zip(LANT_X, LANT_KEYS)):
        b = f'lan{i + 1}'
        top = rope_z(x)
        span(-0.008, 0.008, x - 0.008, x + 0.008, top - 0.08, top, 'BK', b)
        disc(span, 0.04, top - 0.11, top - 0.08, 'BK', b, cx=x, step=0.02)
        z = top - 0.11
        for j, r in enumerate((0.06, 0.08, 0.092, 0.095, 0.09, 0.078, 0.06)):
            disc(span, r, z - 0.032, z, k, b, cx=x, step=0.04)
            if j % 2:   # rib line: one thin darker disc a hair wider
                disc(span, r + 0.004, z - 0.008, z, 'LD', b, cx=x, step=0.04)
            z -= 0.032
        disc(span, 0.04, z - 0.025, z, 'BK', b, cx=x, step=0.02)
        span(-0.012, 0.012, x - 0.012, x + 0.012, z - 0.12, z - 0.025, 'GB', b)   # tassel
        span(-0.02, 0.02, x - 0.02, x + 0.02, z - 0.14, z - 0.1, 'GB', b)


LANT_BONES = BONES + [(f'lan{i + 1}', (x, 0, rope_z(x)), (x, 0, rope_z(x) - 0.3), 'root') for i, x in enumerate(LANT_X)]
LANT_CLIPS = {'Idle': (120, lambda f: {f'lan{i + 1}': (5 * math.sin(TAU * f / 120 + i * 0.9), 0, 3 * math.sin(TAU * f / 60 + i))
                                       for i in range(5)})}


def build_bench(K):
    """plain wooden bench: two-plank seat, splayed leg frames, a stretcher"""
    with part(K, 'bench'):
        _bench(K)


def _bench(K):
    span = K.span
    span(-0.17, -0.005, -0.62, 0.62, 0.42, 0.47, 'W1', 'root')
    span(0.005, 0.17, -0.62, 0.62, 0.42, 0.47, 'W4', 'root')
    for x in (-0.46, 0.46):
        for sgn in (-1, 1):
            K.limb((x, sgn * 0.16, 0.0), (x, sgn * 0.1, 0.42), 0.06, 0.06, 'W3', 'root')
        span(-0.15, 0.15, x - 0.03, x + 0.03, 0.36, 0.42, 'W2', 'root')
        span(-0.14, 0.14, x - 0.025, x + 0.025, 0.12, 0.17, 'W2', 'root')
    span(-0.025, 0.025, -0.46, 0.46, 0.12, 0.17, 'W2', 'root')
    for x in (-0.55, -0.2, 0.2, 0.55):                                          # nail heads
        for y in (-0.09, 0.09):
            span(y - 0.01, y + 0.01, x - 0.01, x + 0.01, 0.47, 0.475, 'NL', 'root')


# ---------- idle clips (user 2026-12-12: every model moves; the friend's style, see idlekit.py) ----------
L = 120


def _valance(f):   # sea breeze lifts the scalloped valance, like the friend's ShopTable cloth
    a = 0.5 + 0.5 * math.sin(TAU * 2 * f / L)
    g = 0.3 * math.sin(TAU * 6 * f / L)
    return {'valance': (-(12 * a + 3 * g), 0, 0)}


STALL_BONES = BONES + [bone('valance', (0, -0.625, 1.87))]
LONGCART_EDGE = (-0.55, 1.98, 0.5, 2.2)   # cloth front y, z and back y, z
LONGCART_BONES = BONES + [bone('valance', (0, -0.58, 1.98))]
STALL_CLIPS = {'Idle': (L, _valance)}

AFRAME_BONES = BONES + [bone('front', (0, -0.03, 0.98))]
AFRAME_CLIPS = {'Idle': (L, lambda f: {'front': sway(f, L, -2.5)})}   # the breeze nudges the front board, like the chalkboard

BENCH_BONES = BONES + [bone('bench', (0, 0.16, 0.0))]
BENCH_CLIPS = {'Idle': (L, lambda f: {'bench': (-abs(wobble(f - 20, 3.5)), 0, 0)})}   # sat on: tips forward a hair, settles

HOST_BONES = BONES + [bone('leaves', (0, 0, 1.15))]
HOST_CLIPS = {'Idle': (L, lambda f: {'leaves': (wave(f, L, 10) + wave(f, L, 2, 4), wave(f, L, 8, 2, 1), 0)})}

ROPE_BONES = BONES + [bone('rope', (0, 0.2, 0.86))]
ROPE_CLIPS = {'Idle': (L, lambda f: {'rope': sway(f, L, 7)})}   # the sagging rope swings between the posts


# ---------- morning stall price card (prompt 55 A, refs/ui/thai-price-ABC.webp top row) ----------
def build_price_card(K):
    """Thai fresh-market price card: a torn piece of yellow cardboard pushed onto a bamboo skewer. The flat PF face
    (one box, so the game finds it by name) carries the picture and price the game paints on; nothing is drawn here"""
    span = K.span
    W, H, MID = 0.58, 0.46, 0.58                                               # card width, height, middle above the ground
    x0, z0 = -W / 2, MID - H / 2
    rng = random.Random(55)
    n = 12
    for i in range(n):                                                         # torn top and bottom: columns of uneven height
        cx0 = x0 + i * W / n
        top = MID + H / 2 + rng.choice((0.0, 0.012, 0.024, -0.012))
        bot = z0 + rng.choice((0.0, 0.012, -0.012, 0.024))
        span(-0.012, 0.0, cx0, cx0 + W / n, bot, top, 'PY', 'root')
        span(0.0, 0.012, cx0 + 0.006, cx0 + W / n + 0.006, bot - 0.01, top - 0.008, 'PK', 'root')  # brown torn edge behind
    span(-0.016, -0.012, x0 + 0.035, x0 + W - 0.035, z0 + 0.03, z0 + H - 0.03, 'PF', 'root')  # the painted face
    for j in range(5):                                                         # bamboo skewer behind the card, ringed at its nodes
        zb = j * 0.15
        span(0.012, 0.042, -0.015, 0.015, zb, min(zb + 0.15, MID + 0.12), 'BA', 'root')
        span(0.01, 0.044, -0.017, 0.017, zb + 0.13, zb + 0.15, 'BD', 'root')


# ---------- morning shop: one long market cart (prompt 56, refs/ui/long-cart.webp) ----------
CART_SLOTS = 4          # GameConfig.Shop.StallSlots + Decor.StallSlots
CART_SLOT = 5 / STUDS   # Layout.ShopRow.dx: one slot every 5 studs


def cart_wheel(K, L, cx, cy, cz, r, n=12):
    """thaiseaside.wheel, but neighbouring rim plates alternate in thickness so their overlapping ends never share a
    face plane (same-plane faces flicker in Roblox: user 2026-12-16 "ระวังเรื่อง texture จะซ้อนกัน")"""
    for i in range(n):
        a0, a1 = TAU * i / n, TAU * (i + 1) / n
        t = 0.07 if i % 2 else 0.08
        L.plate(K, (cx + r * math.cos(a0), cy, cz + r * math.sin(a0)), (cx + r * math.cos(a1), cy, cz + r * math.sin(a1)),
                t, t, 'W2', 'root', extend=0.03)
    for i in range(6):
        a = TAU * i / 6
        L.plate(K, (cx, cy, cz), (cx + r * math.cos(a), cy, cz + r * math.sin(a)), 0.035, 0.035, 'W3', 'root')
    K.span(cy - 0.06, cy + 0.06, cx - 0.06, cx + 0.06, cz - 0.06, cz + 0.06, 'W3', 'root')


def cart_stool(span, cx, cy):
    """shopkit.stool with its two seat slabs at different heights, so their tops don't share a plane"""
    for dx, dy in ((-1, -1), (1, -1), (-1, 1), (1, 1)):
        span(cy + dy * 0.12 - 0.03, cy + dy * 0.12 + 0.03, cx + dx * 0.12 - 0.03, cx + dx * 0.12 + 0.03, 0.0, 0.4, 'SR', 'root')
    span(cy - 0.16, cy + 0.16, cx - 0.16, cx + 0.16, 0.4, 0.45, 'RD', 'root')
    span(cy - 0.13, cy + 0.13, cx - 0.18, cx + 0.18, 0.39, 0.44, 'RD', 'root')


def cart_awning(K, X, Y, H):
    """the long cart's roof (refs/ui/long-cart.webp): a near-flat striped cloth laid on a wooden frame, a honey beam
    along its top, round scallops hanging straight off the front edge and the cloth folded down over both short ends"""
    span = K.span
    yf, zf, yb, zb = LONGCART_EDGE                                             # front and back edge of the cloth
    ang = math.degrees(math.atan2(zb - zf, yb - yf))
    ln = math.hypot(yb - yf, zb - zf)
    def z_at(y):
        return zf + (y - yf) * (zb - zf) / (yb - yf)
    for x in (-X, X - 0.07):                                                   # corner posts only, under the cloth
        span(-Y, -Y + 0.07, x, x + 0.07, H, z_at(-Y) - 0.06, 'W1', 'root')
        span(Y - 0.07, Y, x, x + 0.07, H, z_at(Y) - 0.06, 'W1', 'root')
        K.box((x + 0.035, 0, z_at(0) - 0.09), (0.06, 2 * Y + 0.1, 0.06), 'W2', 'root', (-ang, 0, 0))   # rafter
    span(yf + 0.02, yf + 0.09, -X - 0.02, X + 0.02, zf - 0.08, zf - 0.02, 'W2', 'root')   # front rail under the edge
    n = 2 * round(X / 0.26)
    w = 2 * (X + 0.1) / n
    for i in range(n):
        x = -X - 0.1 + (i + 0.5) * w
        k = ('AR', 'AW')[i % 2]
        K.box((x, (yb + yf) / 2, (zb + zf) / 2 + 0.025), (w, ln + 0.02, 0.05), k, 'root', (-ang, 0, 0))
        for (z0, z1, inset) in ((zf - 0.11, zf + 0.0, 0.0), (zf - 0.16, zf - 0.11, 0.025), (zf - 0.19, zf - 0.16, 0.07)):
            span(yf - 0.03, yf, x - w / 2 + inset, x + w / 2 - inset, z0, z1, k, 'valance')   # round scallop
    m = 5                                                                      # short ends: cloth folds down
    for sx in (-1, 1):
        for j in range(m):
            y0 = yf + j * (yb - yf) / m
            y1 = y0 + (yb - yf) / m
            zt = z_at((y0 + y1) / 2)
            xo = sx * (X + 0.115)                                              # just past the cloth's side edge
            span(y0, y1, min(xo, xo - sx * 0.03), max(xo, xo - sx * 0.03), zt - 0.12, zt, ('AR', 'AW')[j % 2], 'root')
    span(yb - 0.02, yb + 0.07, -X - 0.14, X + 0.14, zb, zb + 0.08, 'W1', 'root')   # honey beam along the top
    span(yb - 0.02, yb + 0.07, -X - 0.14, -X - 0.08, zb - 0.06, zb, 'W2', 'root')
    span(yb - 0.02, yb + 0.07, X + 0.08, X + 0.14, zb - 0.06, zb, 'W2', 'root')


def build_long_cart(K):
    """long wooden market cart: planked deck on four spoked wheels, handles out the +x end, one long red and cream
    awning on six posts; a red stool and a woven bamboo tray at the -x end. The deck is left bare: the game stands
    the goods and their price cards on it, one slot every CART_SLOT"""
    import thaiseaside as T                                                    # needs mathutils: Blender only
    span = K.span
    X, Y, H = CART_SLOTS * CART_SLOT / 2 + 0.12, 0.42, 0.75
    for i in range(5):                                                         # deck boards along the cart
        y = -Y - 0.04 + i * 0.18
        span(y, y + 0.17, -X - 0.05, X + 0.05, H - 0.06, H, ('W1', 'W4')[i % 2], 'root')
    for x in [-X + (j + 1) * 2 * X / CART_SLOTS for j in range(CART_SLOTS - 1)]:   # board seams between the slots
        span(-Y - 0.045, Y + 0.05, x - 0.012, x + 0.012, H - 0.062, H - 0.055, 'W3', 'root')
    for sy in (-1, 1):                                                         # side aprons with a dark rail
        span(sy * Y - 0.04, sy * Y + 0.04, -X, X, H - 0.22, H - 0.06, 'W1', 'root')
        span(sy * Y - 0.05, sy * Y + 0.05, -X, X, H - 0.25, H - 0.21, 'W2', 'root')
    for x in (-X + 0.04, X - 0.04):
        span(-Y, Y, x - 0.04, x + 0.04, H - 0.22, H - 0.06, 'W2', 'root')
    for wx in (-X + 0.5, X - 0.75):                                            # four spoked wheels on two axles
        for sy in (-Y - 0.09, Y + 0.09):
            cart_wheel(K, T.L, wx, sy, 0.4, 0.38)
        span(-Y - 0.1, Y + 0.1, wx - 0.04, wx + 0.04, 0.36, 0.44, 'W4', 'root')
        span(-0.04, 0.04, wx - 0.04, wx + 0.04, 0.44, H - 0.22, 'W3', 'root')
    for sy in (-0.3, 0.3):                                                     # prop legs and handles at the +x end
        span(sy - 0.04, sy + 0.04, X - 0.2, X - 0.12, 0.0, H - 0.22, 'W3', 'root')
        span(sy - 0.035, sy + 0.035, X, X + 0.7, H - 0.14, H - 0.07, 'W2', 'root')
        span(sy - 0.045, sy + 0.045, X + 0.55, X + 0.72, H - 0.15, H - 0.06, 'W4', 'root')
    span(-0.3, 0.3, X + 0.42, X + 0.48, H - 0.13, H - 0.08, 'W3', 'root')
    cart_awning(K, X, Y, H)
    cart_stool(span, -X - 0.45, -0.15)
    disc(span, 0.26, 0.0, 0.03, 'BD', 'root', cx=-X - 0.5, cy=0.45, step=0.04)   # woven bamboo tray (kradong)
    ring(span, 0.26, 0.3, 0.0, 0.06, 'BA', 'root', cx=-X - 0.5, cy=0.45, step=0.04)

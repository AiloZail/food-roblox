# เครื่องปั่นน้ำจิ้มซีฟู้ด (เบต้าร้านย่าง): stainless countertop blender with a clear jar.
# Ref (approved 2026-12-19 "ผ่านทั้งคู่"): design/refs/food/seafood-dip-set.jpg (top) and seafood-dip-blend-states-v2.jpg
# (empty jar / whole ingredients / blending / seasoning / jar lifted to pour / lid popped). Units metres at real size, Z up,
# front = -Y (knob face). STUDS 4.5 = x1.5 like the pots (thaicookware.BIG). Plain math only so clipscale.py can import it.
# Bones the game drives: jar (lifts off the base to pour), lid (pops off), fill (chopped sauce, scale Z for the level;
# hide it for the empty jar), knob (turns while blending).
import math, os, random, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from idlekit import bone, wave
from tableware import disc

NAME = 'DipBlender'
STUDS = 4.5
PALETTE = dict(
    B1='c8cacc', B2='b0b3b6', B3='dadcde', B4='909397',       # light neutral greys (ref reads as matte plastic-steel), light to dark
    BK='2b2c30', B5='3e4046',                                  # black coupling, feet
    GA='dfeef2', GB='e8f6fa', GM='b9c4c8',                     # clear jar, corner ribs, measure marks
    G1='9ad84e', G2='7cc63c', G3='c2e67a',                    # chopped green chilli / coriander, lime to yellow-green
    GW='e6eaa8', KW='f2f2f2',                                  # pale garlic bits, knob mark
)
GLASS = {'GA', 'GB'}
NOSTUD = ('GA', 'GB', 'GM', 'KW')                              # the jar reads as smooth plastic in the ref
GLOW = set()
BONES = [('root', (0, 0, 0), (0, 0, 0.1), None), bone('jar', (0, 0, 0.135)), bone('fill', (0, 0, 0.176), 'jar'),
         bone('lid', (0, 0, 0.405), 'jar'), bone('knob', (0, -0.11, 0.07))]
PREVIEW = dict(target=(0, 0, 0.23), ortho=0.6, pitch=22, shots=[('Blend', 0)], loop='Idle')

Z0, Z1, WB, WT, T = 0.168, 0.4, 0.058, 0.08, 0.005   # jar bottom/top z, half-width at bottom/top, wall
GAP = 0.006                                           # >= 0.02 stud between faces that must not touch (x1.5 scale)


def oct_ring(K, w, c, t, z0, z1, k, b):
    """square ring with chamfered corners (the jar's 8-sided section): four flat walls + four 45 degree corner boards"""
    K.span(-w, -w + t, -(w - c), w - c, z0, z1, k, b)
    K.span(w - t, w, -(w - c), w - c, z0, z1, k, b)
    K.span(-(w - c), w - c, -w, -w + t, z0, z1, k, b)
    K.span(-(w - c), w - c, w - t, w, z0, z1, k, b)
    for sx in (1, -1):
        for sy in (1, -1):
            m = w - c / 2 - t * 0.35
            K.box((sx * m, sy * m, (z0 + z1) / 2), (c * 1.414 + t, t, z1 - z0), k, b, (0, 0, -45 * sx * sy))


def oct_slab(K, w, c, z0, z1, k, b):
    """solid 8-sided slab"""
    K.span(-w, w, -(w - c), w - c, z0, z1, k, b)
    K.span(-(w - c), w - c, -w, w, z0, z1, k, b)
    for sx in (1, -1):
        for sy in (1, -1):
            K.box((sx * (w - c / 2), sy * (w - c / 2), (z0 + z1) / 2), (c * 1.414, c * 0.72, z1 - z0), k, b, (0, 0, -45 * sx * sy))


def jw(z):   # jar outer half-width at height z
    return WB + (WT - WB) * (z - Z0) / (Z1 - Z0)


def base(K):
    """stepped steel motor base: black plate on four feet, lower body with corner pillars, upper body a step in"""
    for sx in (1, -1):
        for sy in (1, -1):
            K.span(sy * 0.078 - 0.016, sy * 0.078 + 0.016, sx * 0.078 - 0.016, sx * 0.078 + 0.016, 0.0, 0.01, 'B5', 'root')
    K.span(-0.102, 0.102, -0.102, 0.102, 0.008, 0.02, 'BK', 'root')
    K.span(-0.098, 0.098, -0.098, 0.098, 0.02, 0.085, 'B1', 'root')
    K.span(-0.09, 0.09, -0.09, 0.09, 0.085, 0.122, 'B3', 'root')
    K.span(-0.078, 0.078, -0.078, 0.078, 0.122, 0.135, 'B2', 'root')
    for sx in (1, -1):                                                       # corner pillars, lower and upper
        for sy in (1, -1):
            for h, ww, za, zb, k in ((0.1, 0.024, 0.022, 0.083, 'B3'), (0.092, 0.018, 0.087, 0.12, 'B1')):
                K.span(min(sy * h, sy * (h - ww)), max(sy * h, sy * (h - ww)), min(sx * h, sx * (h - ww)), max(sx * h, sx * (h - ww)), za, zb, k, 'root')
    for sx in (1, -1):                                                       # side panel seam
        K.span(-0.05, 0.05, sx * 0.1 - 0.002, sx * 0.1 + 0.002, 0.03, 0.075, 'B2', 'root')
    K.span(-0.1 - 0.003, -0.1 + 0.001, -0.07, 0.07, 0.03, 0.08, 'B2', 'root')   # recessed front panel behind the knob
    K.span(0.099, 0.103, -0.07, 0.07, 0.03, 0.08, 'B2', 'root')                  # back panel
    for x, z in ((-0.03, 0.108), (0.0, 0.114), (0.03, 0.108)):              # speed dots on an arc above the knob
        K.span(-0.094, -0.09 + 0.001, x - 0.003, x + 0.003, z - 0.003, z + 0.003, 'BK', 'root')


def knob(K):
    """big round dial on the front face, a raised grip bar and a white pointer"""
    y0, zc = -0.103, 0.063
    for r, a, b, k in ((0.046, y0 - 0.004, y0, 'B4'), (0.043, y0 - 0.01, y0 - 0.004, 'B3'), (0.035, y0 - 0.012, y0 - 0.01, 'B1')):
        n = 5
        for i in range(-n, n + 1):                                           # round face from stacked bars
            x = i * r / (n + 0.5)
            h = math.sqrt(max(r * r - x * x, 0))
            K.span(a, b, x - r / (2 * n + 1), x + r / (2 * n + 1), zc - h, zc + h, k, 'knob')
    K.span(y0 - 0.02, y0 - 0.011, -0.006, 0.006, zc - 0.03, zc + 0.03, 'B3', 'knob')   # grip bar
    K.span(y0 - 0.0215, y0 - 0.0195, -0.002, 0.002, zc + 0.012, zc + 0.027, 'KW', 'knob')


def jar(K):
    oct_slab(K, 0.068, 0.018, 0.135, 0.15, 'BK', 'jar')                       # black drive coupling, stepped collar
    oct_slab(K, 0.062, 0.016, 0.15, Z0, 'B5', 'jar')
    for sx in (1, -1):                                                       # notches in the collar
        K.span(-0.012, 0.012, sx * 0.0625 - 0.003, sx * 0.0625 + 0.003, 0.152, 0.164, 'BK', 'jar')
    K.span(-0.0655, -0.0615, -0.01, 0.01, 0.152, 0.164, 'BK', 'jar')       # coupling latch
    oct_slab(K, WB, 0.012, Z0, Z0 + 0.008, 'GA', 'jar')                      # jar floor
    # tapered clear wall: four flat faces + four chamfered corners, each ONE leaning box (smooth like the ref, 8 parts)
    th = math.atan((WT - WB) / (Z1 - Z0))
    H, zm, wm = (Z1 - Z0) / math.cos(th), (Z0 + Z1) / 2, (WB + WT) / 2
    C = 0.018                                                                # corner chamfer at mid height
    for ang in (0, 90, 180, 270):
        a = math.radians(ang)
        ox, oy = math.sin(a), -math.cos(a)                                   # outward normal (ang 0 = front, -Y)
        r = wm - T / 2
        K.box((ox * r, oy * r, zm), (2 * (wm - C) + 0.006, T, H), 'GA', 'jar', (math.degrees(th), 0, ang))
        K.box((ox * (wm + 0.0015), oy * (wm + 0.0015), zm - 0.004), (0.008, 0.003, H - 0.03), 'GB', 'jar', (math.degrees(th), 0, ang))   # rib
    thc = math.degrees(math.atan(math.sqrt(2) * math.tan(th)))
    for sx in (1, -1):
        for sy in (1, -1):
            psi = math.degrees(math.atan2(sx, -sy))
            r = (wm - C / 2) * math.sqrt(2) - T / 2
            K.box((sx * r / math.sqrt(2), sy * r / math.sqrt(2), zm), (C * math.sqrt(2) + 0.008, T, H / math.cos(math.radians(thc)) * math.cos(th)),
                  'GA', 'jar', (thc, 0, psi))
    for i, z in enumerate((0.28, 0.305, 0.33, 0.355, 0.38)):                 # measure marks on the front, right of the rib
        w = jw(z) + 0.001
        K.box((0.023 + 0.005 * (i % 2 == 0), -w, z), (0.008 + 0.006 * (i % 2 == 0), 0.0015, 0.002), 'GM', 'jar', (math.degrees(th), 0, 0))
    oct_ring(K, WT + 0.004, 0.022, 0.014, Z1 - 0.004, Z1 + 0.014, 'B1', 'jar')   # grey rim band
    c = WT - 0.009                                                           # clear pour lip on the front-left corner
    K.box((-c - 0.014, -c - 0.014, Z1 - 0.004), (0.07, 0.036, 0.012), 'GA', 'jar', (0, -12, 45))    # tilts up toward the tip
    K.box((-c - 0.034, -c - 0.034, Z1 - 0.0), (0.024, 0.024, 0.008), 'GB', 'jar', (0, -18, 45))
    # handle on +x: big D from just under the rim to just above the coupling, tall opening
    K.span(-0.016, 0.016, WT - 0.002, WT + 0.075, 0.366, 0.39, 'B1', 'jar')
    K.span(-0.016, 0.016, WT + 0.05, WT + 0.076, 0.196, 0.39, 'B3', 'jar')
    K.span(-0.01, 0.01, WT + 0.076, WT + 0.08, 0.212, 0.374, 'B2', 'jar')
    K.span(-0.016, 0.016, jw(0.196) - 0.002, WT + 0.06, 0.196, 0.216, 'B1', 'jar')


def lid(K):
    zl = Z1 + 0.014
    oct_slab(K, WT + 0.012, 0.028, zl, zl + 0.012, 'B1', 'lid')              # wide lid plate
    for sx in (1, -1):                                                       # notched rim: teeth stand out round the edge
        for u in (-0.05, -0.025, 0.0, 0.025, 0.05):
            r = WT + 0.012
            K.span(u - 0.006, u + 0.006, sx * r - 0.004, sx * r + 0.004, zl + 0.002, zl + 0.01, 'B2', 'lid')
            K.span(sx * r - 0.004, sx * r + 0.004, u - 0.006, u + 0.006, zl + 0.002, zl + 0.01, 'B2', 'lid')
    oct_slab(K, 0.064, 0.018, zl + 0.012, zl + 0.019, 'B3', 'lid')           # raised inner square
    oct_ring(K, 0.05, 0.014, 0.01, zl + 0.019, zl + 0.024, 'GA', 'lid')      # clear ring round the cap
    K.span(-0.04, 0.04, -0.04, 0.04, zl + 0.019, zl + 0.025, 'B2', 'lid')    # feeder cap
    K.span(-0.034, 0.034, -0.034, 0.034, zl + 0.025, zl + 0.037, 'B3', 'lid')
    for sx in (1, -1):                                                       # 2x2 studs (too small for the stud texture)
        for sy in (1, -1):
            disc(K.span, 0.008, zl + 0.037, zl + 0.044, 'B3', 'lid', cx=sx * 0.017, cy=sy * 0.017, step=0.004)


def fill(K):
    """jar ~60% full of chopped green chilli, garlic and coriander root: a tapered core plus loose chunks"""
    rng = random.Random(79)
    za, layers = Z0 + 0.008, 6
    for i in range(layers):
        zb = za + 0.017
        oct_slab(K, jw(za) - T - GAP - 0.007, 0.014, za, zb, 'G2', 'fill')   # core kept back so chips make the surface
        za = zb
    top = za
    keys = ['G1'] * 6 + ['G2'] * 2 + ['G3'] * 7 + ['GW'] * 4
    for i in range(70):                                                     # small flat chips heaped on top
        w = jw(top) - T - GAP - 0.006
        x, y = rng.uniform(-w, w), rng.uniform(-w, w)
        s = rng.uniform(0.01, 0.018)
        K.box((x, y, top + rng.uniform(-0.004, 0.012) * (1 - max(abs(x), abs(y)) / w)), (s, s * rng.uniform(0.6, 1.0), s * 0.6),
              keys[i % len(keys)], 'fill', (rng.uniform(-35, 35), rng.uniform(-35, 35), rng.uniform(0, 90)))
    for i in range(150):                                                     # flat chips pressed to the sides so the wall reads chopped
        z = rng.uniform(Z0 + 0.012, top - 0.004)
        s = rng.uniform(0.01, 0.016)
        w = jw(z) - T - GAP - s * 0.4
        u = rng.uniform(-w + 0.02, w - 0.02)
        x, y = [(u, -w), (u, w), (-w, u), (w, u)][rng.randrange(4)]
        K.box((x, y, z), (s, s * 0.8, s * 0.6), keys[(i * 7) % len(keys)], 'fill', (rng.uniform(-30, 30), rng.uniform(-30, 30), rng.uniform(0, 90)))


class _CapLen(list):
    # shortcut: studlib grows every box by 0.06 mm x its index for preview z-fight (export keeps true size); with ~500 tiny
    # chips that made late boxes ~3 cm too big in the preview. Cap the index at 40 here; drop once studlib caps it itself.
    def __len__(self):
        return min(list.__len__(self), 40)


def build(K):
    K.BOXES = _CapLen(K.BOXES)
    base(K)
    knob(K)
    jar(K)
    lid(K)
    fill(K)


L = 60


def _blend(f):   # whirring: jar buzzes, the chopped mix spins, the knob sits turned to high
    return {'jar': (wave(f, L, 1.2, 15), wave(f, L, 1.0, 13, 1.3), 0), 'fill': (0, 0, f * 24), 'knob': (0, 70, 0)}   # (rx, ry, rz) about world axes


CLIPS = {'Idle': (L, lambda f: {}), 'Blend': (L, _blend)}

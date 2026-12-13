# ของริมทะเลแบบไทย (set T) — ref: design/refs/land/T-thai-seaside.jpg, casuarina from T-pine-fix.jpg (approved 2026-12-12):
# squid drying rack, bamboo fish traps, folded fishing net with floats, beached boat bow with three-colour cloth and
# garlands, hammock between two palms, striped beach umbrella with a deck chair, coconut cart, swing under a tree,
# casuarina (weeping needles), spirit house on its post, a blue bucket with a red crab.
# Size (user 2026-12-12 "ดูเรื่องขนาดด้วยนะ"): things people use are at believable size next to the 5.2-stud player,
# STUDS 3.5 per metre; the casuarina is scenery like the palms (4.5). No sand base: they sit on the beach Terrain.
import os, sys, math, random
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import landkit as L
from kitchenkit import disc, ring
from mathutils import Vector

STUDS = 3.5
PALETTE = dict(W1='a8743f', W2='8f5f33', W3='764b28', W4='5a381d',
               SQ='f2ece0', SS='dccfbe', FI='a9b6c2', F2='7c8a98', BK='24262b',
               BM='cfa865', B2='ae8a4e', B3='8a6a38',
               NG='2f7a5a', N2='3e9a70', N3='225c44', FB='3a3d44', RP='c8a874',
               HB='2f7fd0', H2='e8ecef', HR='c84030', HY='f2c43a', HP='ec6aa8', HG='4cb04a', HW='f6f2e4', HO='f08a2a',
               TR='9c8e7e', T2='8a7c6c', T3='afa190', TB='7c7062', G1='5cb43c', G2='7cc850', G3='459a30', G4='357c28', GB='6b4a2a',
               NB='8a4f26', ND='5a3419', CG='8cc23a', CH='b8dc5a', CW='f2f0dc', ST='e8e2d0',
               UB='2a6cc8', UW='f4f6f8', UP='c8ccd2',
               SW='f4f2ea', S2='dcd8cc', GO='e8b830', G5='c8941e', RR='c83a2a', RG='2e8a4a', RO='e86a2a',
               BU='2f86d8', BD='2468b0', CR='e8503a', C2='c43a26', CE='24262b',
               CN='4e9a4a', C3='6cb65a', C4='3e8040', CT='7a5a3e')
GLOW = set()
C, S = math.cos, math.sin
ROOT = ('root', (0, 0, 0), (0, 0, 0.3), None)
STATIC = {'Idle': (60, lambda f: {})}


def sway(bones, amp=2.0, L=90):
    def pose(f, k=1.0, LL=L):
        ph = math.tau * f / LL
        return {b: (a * k * S(ph + i * 1.4), a * k * 0.6 * S(2 * ph + i), 0) for i, (b, a) in enumerate(bones)}
    return {'Idle': (L, lambda f: pose(f)), 'Gust': (60, lambda f: pose(f, 2.0, 60))}


# ---------- 1. squid drying rack ----------
RACK_BONES = [ROOT, ('frame', (0, 0, 0), (0, 0, 1.8), 'root'), ('squid', (0, 0, 1.72), (0, 0, 1.3), 'frame'),
              ('fish', (0, -0.05, 1.12), (0, -0.05, 0.8), 'frame')]


def build_rack(K):
    for x in (-1.05, 1.05):
        for sy in (-1, 1):
            K.limb((x, sy * 0.55, 0), (x, sy * 0.04, 1.86), 0.09, 0.09, 'W2', 'frame', 0.04)
        K.span(-0.32, 0.32, x - 0.045, x + 0.045, 0.6, 0.67, 'W3', 'frame')       # cross tie
        K.span(-0.06, 0.06, x - 0.06, x + 0.06, 1.8, 1.92, 'W4', 'frame')          # lashing
    K.span(-0.04, 0.04, -1.25, 1.25, 1.72, 1.8, 'W1', 'frame')                      # top pole
    K.span(-0.32, -0.25, -1.12, 1.12, 1.12, 1.19, 'W1', 'frame')                    # lower pole (front)
    for i in range(6):   # squid: mantle with a fin, tentacles fanning below, hung by a string
        x = -0.85 + 0.34 * i
        K.span(-0.005, 0.005, x - 0.005, x + 0.005, 1.6, 1.72, 'BK', 'squid')
        K.span(-0.05, 0.05, x - 0.07, x + 0.07, 1.3, 1.6, 'SQ', 'squid')
        K.span(-0.04, 0.04, x - 0.1, x + 0.1, 1.5, 1.58, 'SS', 'squid')
        K.span(-0.052, -0.05, x - 0.02, x - 0.005, 1.34, 1.36, 'BK', 'squid')
        for j in range(4):
            tx = x - 0.06 + 0.04 * j
            K.span(-0.015, 0.015, tx - 0.012, tx + 0.012, 1.12 + 0.03 * (j % 2), 1.3, 'SS', 'squid')
    for i in range(5):   # fish hung by the tail, head down
        x = -0.72 + 0.36 * i
        y = -0.285
        K.span(y - 0.005, y + 0.005, x - 0.005, x + 0.005, 1.04, 1.12, 'BK', 'fish')
        K.span(y - 0.025, y + 0.025, x - 0.05, x + 0.05, 1.0, 1.05, 'F2', 'fish')     # tail
        K.span(y - 0.03, y + 0.03, x - 0.055, x + 0.055, 0.7, 1.0, 'FI', 'fish')
        K.span(y - 0.032, y + 0.032, x - 0.03, x + 0.03, 0.78, 0.98, 'F2', 'fish')
        K.span(y - 0.035, y - 0.03, x - 0.02, x + 0.0, 0.74, 0.76, 'BK', 'fish')


# ---------- 2. bamboo fish traps ----------
def slat_tube(K, x0, x1, r0, r1, cz, n, keys, bone, w=0.045):
    """tube along x made of n slats (r0 at x0 -> r1 at x1), slats sit on a circle in the y-z plane"""
    for i in range(n):
        a = math.tau * i / n
        p0 = Vector((x0, r0 * C(a), cz + r0 * S(a)))
        p1 = Vector((x1, r1 * C(a), cz + r1 * S(a)))
        L.plate(K, p0, p1, w, w * 0.6, keys[i % len(keys)], bone, roll=math.degrees(a))


def hoop_x(K, x, r, cz, k, bone, n=14, t=0.05):
    for i in range(n):
        a0, a1 = math.tau * i / n, math.tau * (i + 1) / n
        p0 = Vector((x, r * C(a0), cz + r * S(a0)))
        p1 = Vector((x, r * C(a1), cz + r * S(a1)))
        L.plate(K, p0, p1, t, t, k, bone, extend=0.02)


def build_traps(K):
    # long trap lying on its side, a funnel mouth at -x
    cz, r = 0.32, 0.3
    slat_tube(K, -0.7, 0.55, r, r * 0.9, cz, 16, ('BM', 'B2'), 'long')
    slat_tube(K, 0.55, 0.75, r * 0.9, 0.08, cz, 10, ('B2',), 'long')                 # closed tail
    slat_tube(K, -0.7, -0.35, r, 0.1, cz, 12, ('B3',), 'long')                        # funnel inside the mouth
    for x in (-0.66, -0.2, 0.25, 0.52):
        hoop_x(K, x, r + 0.03 - 0.02 * (x > 0.4), cz, 'B3', 'long')
    # dome trap standing up beside it
    cx, cy = 0.35, 0.75
    for i in range(14):
        a = math.tau * i / 14
        base = Vector((cx + 0.36 * C(a), cy + 0.36 * S(a), 0))
        mid = Vector((cx + 0.33 * C(a), cy + 0.33 * S(a), 0.32))
        top = Vector((cx + 0.14 * C(a), cy + 0.14 * S(a), 0.58))
        k = 'BM' if i % 2 else 'B2'
        L.plate(K, base, mid, 0.05, 0.03, k, 'body', extend=0.03)
        L.plate(K, mid, top, 0.045, 0.03, k, 'body', extend=0.03)
    for z, rr in ((0.04, 0.37), (0.3, 0.35), (0.5, 0.24)):
        ring(K.span, rr - 0.04, rr + 0.01, z, z + 0.05, 'B3', 'body', cx=cx, cy=cy, step=0.04)
    disc(K.span, 0.15, 0.58, 0.64, 'B3', 'body', cx=cx, cy=cy, step=0.04)


# ---------- 3. folded fishing net with floats ----------
def build_netpile(K):
    rng = random.Random(6)
    layers = [(0.0, 0.16, 0.75, 0.55, 'N3'), (0.16, 0.3, 0.7, 0.5, 'NG'), (0.3, 0.42, 0.62, 0.44, 'NG'), (0.42, 0.5, 0.5, 0.36, 'N2')]
    for i, (z0, z1, hx, hy, k) in enumerate(layers):
        dx = 0.04 * (i % 2)
        b = 'top' if i == len(layers) - 1 else 'body'
        K.span(-hy, hy, -hx + dx, hx + dx, z0, z1, k, b)
        K.span(-hy - 0.03, hy + 0.03, -hx + 0.08 + dx, hx - 0.08 + dx, z0 + 0.02, z1 - 0.02, k, b)   # rolled fold
    for i in range(7):   # mesh lines over the top and front
        x = -0.42 + 0.14 * i
        K.span(-0.36, 0.36, x - 0.012, x + 0.012, 0.5, 0.515, 'N2', 'top')
        K.span(-0.552, -0.55 + 0.0, x - 0.012, x + 0.012, 0.02, 0.42, 'N2', 'body')
    for j in range(5):
        y = -0.28 + 0.14 * j
        K.span(y - 0.012, y + 0.012, -0.48, 0.48, 0.5, 0.515, 'N2', 'top')
    # float line round the foot: rope with dark floats
    pts = [(-0.85, -0.62, 0.05), (0.0, -0.7, 0.05), (0.85, -0.6, 0.05), (0.9, 0.0, 0.05), (0.85, 0.62, 0.05), (-0.2, 0.68, 0.05), (-0.85, 0.55, 0.05), (-0.9, -0.1, 0.05)]
    for a, b in zip(pts, pts[1:]):
        L.plate(K, a, b, 0.035, 0.035, 'RP', 'body', extend=0.02)
        for u in (0.3, 0.75):
            p = Vector(a) + (Vector(b) - Vector(a)) * u
            K.span(p.y - 0.06, p.y + 0.06, p.x - 0.08, p.x + 0.08, 0.0, 0.11, 'FB', 'body')


# ---------- 4. beached boat bow with three-colour cloth ----------
BOW_BONES = [ROOT, ('hull', (0, 0, 0), (0, 0, 0.5), 'root'), ('cloth', (1.45, 0, 1.8), (1.45, 0, 1.2), 'hull')]


def build_bow(K):
    # hull: stacked planks narrowing toward the bow (+x), rising at the stem
    for i in range(9):
        x0 = -1.2 + 0.28 * i
        u = i / 8
        w = 0.62 * (1 - 0.75 * u ** 1.6)
        rise = 0.25 * u ** 2
        K.span(-w * 0.75, w * 0.75, x0, x0 + 0.3, 0.0 + rise, 0.14 + rise, 'W3', 'hull')               # keel strake
        K.span(-w, w, x0, x0 + 0.3, 0.14 + rise, 0.5 + rise * 1.6, 'W1', 'hull')                       # sides
        K.span(-w + 0.06, w - 0.06, x0 - 0.01, x0 + 0.31, 0.3 + rise, 0.52 + rise * 1.6, 'W4', 'hull')  # dark inside
        K.span(-w - 0.02, w + 0.02, x0, x0 + 0.3, 0.42 + rise * 1.6, 0.5 + rise * 1.6, 'HB', 'hull')     # blue band
        K.span(-w - 0.025, w + 0.025, x0, x0 + 0.3, 0.5 + rise * 1.6, 0.56 + rise * 1.6, 'W2', 'hull')   # gunwale
    K.span(-0.62, 0.62, -1.32, -1.2, 0.0, 0.56, 'W2', 'hull')            # cut end (the rest of the boat is off-model)
    # stem post: rises from the bow in three tilted pieces, a cap block
    L.plate(K, (1.15, 0, 0.6), (1.42, 0, 1.3), 0.18, 0.16, 'W2', 'hull')
    L.plate(K, (1.42, 0, 1.3), (1.55, 0, 1.85), 0.16, 0.15, 'W1', 'hull')
    K.span(-0.1, 0.1, 1.46, 1.66, 1.82, 1.92, 'W3', 'hull')
    # three-colour cloth tied round the post with long tails, a marigold + jasmine garland hanging down the front
    for k, z in (('HP', 1.42), ('HY', 1.52), ('HG', 1.62)):
        K.span(-0.12, 0.12, 1.36 + (z - 1.42) * 0.2, 1.6 + (z - 1.42) * 0.2, z, z + 0.08, k, 'cloth')
    for j, (k, dy, ln) in enumerate((('HP', -0.1, 0.85), ('HY', -0.04, 1.0), ('HG', 0.03, 0.8), ('HB', 0.09, 0.7))):
        K.span(dy - 0.035, dy + 0.035, 1.62 + 0.03 * j, 1.66 + 0.03 * j, 1.5 - ln, 1.5, k, 'cloth')
    for i in range(10):
        z = 1.75 - 0.1 * i
        x = 1.6 - 0.02 * i + 0.03 * (i % 2)
        k = 'HO' if i % 2 else 'HW'
        K.span(-0.18 - 0.005 * i, -0.11 - 0.005 * i, x - 0.04, x + 0.04, z - 0.05, z + 0.03, k, 'cloth')
        K.span(0.11 + 0.005 * i, 0.18 + 0.005 * i, x - 0.04, x + 0.04, z - 0.05, z + 0.03, k, 'cloth')


# ---------- 5. hammock between two palms ----------
HAM_PALMS = [(-1.7, 0.0, 'pa'), (1.7, 0.1, 'pb')]


def ham_bones():
    out = [ROOT]
    for x, y, p in HAM_PALMS:
        out.append((p, (x, y, 0), (x, y, 3.4), 'root'))
        out.append((p + 'crown', (x, y, 3.4), (x, y, 3.9), p))
    out.append(('hammock', (0, 0.05, 1.25), (0, 0.05, 0.6), 'root'))
    return out


def build_hammock(K):
    for x, y, p in HAM_PALMS:
        lean = 0.25 if x < 0 else -0.2
        pts = L.curve((x, y, 0), (x + lean * 0.3, y, 1.7), (x + lean, y, 3.4), 6)
        L.trunk(K, pts, 0.36, 0.28, ('TR', 'T3', 'TR', 'T2'), 'TB', lambda i: p, (0.5, 0.2, 'TB'))
        top = pts[-1]
        L.crown(K, top, 0.2, ('GB', 'G4', 'TB'), p + 'crown')
        for i in range(7):
            yaw = 360 * i / 7 + (20 if x < 0 else 0)
            L.frond(K, (top[0], top[1], top[2] + 0.05), yaw, (-15, 8, 30, 55), (0.35, 0.4, 0.35, 0.3),
                    (0.26, 0.42, 0.38, 0.24), ('G1', 'G2', 'G1', 'G3'), p + 'crown', rib='G4')
        for i in range(3):
            a = math.radians(40 + 120 * i)
            L.nut(K, (top[0] + 0.24 * C(a), top[1] + 0.24 * S(a), top[2] - 0.28), 0.2, 'NB', 'ND', p + 'crown')
    # hammock: ropes from the trunks to spreader bars, a sagging diamond-mesh bed between them
    xa, xb, z = -1.5, 1.52, 1.3
    sag = 0.62
    n = 10
    for i in range(n):
        u0, u1 = i / n, (i + 1) / n
        x0, x1 = -0.95 + 1.9 * u0, -0.95 + 1.9 * u1
        z0, z1 = 0.95 - sag * 4 * u0 * (1 - u0), 0.95 - sag * 4 * u1 * (1 - u1)
        for j in range(4):   # strips across the bed, alternate tones = mesh look
            y = -0.33 + 0.22 * j
            L.plate(K, (x0, y + 0.05, z0), (x1, y + 0.05, z1), 0.16, 0.04, ('CW', 'ST')[(i + j) % 2], 'hammock', extend=0.02)
        for sy in (-0.39, 0.49):   # edge cords
            L.plate(K, (x0, sy, z0 + 0.04), (x1, sy, z1 + 0.04), 0.035, 0.035, 'RP', 'hammock', extend=0.02)
    for xe, xt in ((-0.95, xa), (0.95, xb)):
        K.span(-0.42, 0.52, xe - 0.03, xe + 0.03, 0.93, 0.99, 'W2', 'hammock')                     # spreader
        for sy in (-0.39, 0.05, 0.49):
            L.plate(K, (xe, sy, 0.98), (xt, 0.05, z), 0.025, 0.025, 'RP', 'hammock')
        K.span(-0.05, 0.15, xt - 0.05, xt + 0.05, z - 0.06, z + 0.06, 'RP', 'hammock')


# ---------- 6. beach umbrella and deck chair ----------
UMB_BONES = [ROOT, ('pole', (0.4, 0.3, 0), (0.4, 0.3, 2.2), 'root'), ('chair', (-0.3, -0.2, 0), (-0.3, -0.2, 0.5), 'root')]


def build_umbrella(K):
    px, py = 0.4, 0.3
    K.span(py - 0.03, py + 0.03, px - 0.03, px + 0.03, 0, 2.15, 'UP', 'pole')
    K.span(py - 0.06, py + 0.06, px - 0.06, px + 0.06, 1.0, 1.08, 'UP', 'pole')
    n = 10
    for i in range(n):   # canopy panels sloping out and down, blue and white alternating, a scalloped hem
        a0 = math.tau * i / n
        am = a0 + math.pi / n
        top = Vector((px, py, 2.2))
        rim = Vector((px + 1.15 * C(am), py + 1.15 * S(am), 1.82))
        k = 'UB' if i % 2 else 'UW'
        L.plate(K, top + (rim - top) * 0.04, rim, 0.72, 0.05, k, 'pole', extend=0.05)
        L.plate(K, top + (rim - top) * 0.45, top + (rim - top) * 0.98, 0.42, 0.05, k, 'pole')
        hem = rim + Vector((0, 0, -0.08))
        K.box(hem, (0.3, 0.3, 0.12), k, 'pole', rot=(0, 0, math.degrees(am)))
        L.plate(K, top + Vector((0, 0, -0.06)), rim + Vector((0, 0, -0.05)), 0.03, 0.03, 'UP', 'pole')       # rib
    K.span(py - 0.08, py + 0.08, px - 0.08, px + 0.08, 2.2, 2.3, 'UW', 'pole')
    K.span(py - 0.04, py + 0.04, px - 0.04, px + 0.04, 2.3, 2.4, 'UP', 'pole')
    # deck chair facing -y: wooden side frames, a striped sling seat sloping back
    cx, cy = -0.3, -0.2
    for sx in (-0.3, 0.3):
        L.plate(K, (cx + sx, cy - 0.55, 0), (cx + sx, cy + 0.35, 0.9), 0.05, 0.06, 'W1', 'chair')          # back leg
        L.plate(K, (cx + sx, cy - 0.35, 0), (cx + sx, cy - 0.05, 0.45), 0.05, 0.06, 'W2', 'chair')          # front leg
        L.plate(K, (cx + sx, cy - 0.62, 0.44), (cx + sx, cy - 0.05, 0.44), 0.05, 0.06, 'W2', 'chair')       # arm
    for i in range(5):
        u0, u1 = i / 5, (i + 1) / 5
        p0 = Vector((cx, cy - 0.5 + 0.8 * u0, 0.2 + 0.7 * u0 ** 1.3))
        p1 = Vector((cx, cy - 0.5 + 0.8 * u1, 0.2 + 0.7 * u1 ** 1.3))
        for j, k in enumerate(('UB', 'UW', 'UB', 'UW', 'UB')):
            o = Vector((-0.24 + 0.12 * j, 0, 0))
            L.plate(K, p0 + o, p1 + o, 0.12, 0.03, k, 'chair', extend=0.01)


# ---------- 7. coconut cart ----------
def wheel(K, cx, cy, cz, r, k, k2, bone, n=12):
    for i in range(n):   # rim as short plates round a circle in the x-z plane, then spokes
        a0, a1 = math.tau * i / n, math.tau * (i + 1) / n
        L.plate(K, (cx + r * C(a0), cy, cz + r * S(a0)), (cx + r * C(a1), cy, cz + r * S(a1)), 0.07, 0.07, k, bone, extend=0.03)
    for i in range(6):
        a = math.tau * i / 6
        L.plate(K, (cx, cy, cz), (cx + r * C(a), cy, cz + r * S(a)), 0.035, 0.035, k2, bone)
    K.span(cy - 0.06, cy + 0.06, cx - 0.06, cx + 0.06, cz - 0.06, cz + 0.06, k2, bone)


def young_coconut(K, x, y, z, bone, k='CG', k2='CH'):
    """trimmed young coconut: a block body, a narrower stepped point on top"""
    K.span(y - 0.12, y + 0.12, x - 0.12, x + 0.12, z, z + 0.16, k, bone)
    K.span(y - 0.09, y + 0.09, x - 0.09, x + 0.09, z + 0.16, z + 0.24, k2, bone)
    K.span(y - 0.045, y + 0.045, x - 0.045, x + 0.045, z + 0.24, z + 0.3, 'CW', bone)


def build_cart(K):
    # box on a frame, two spoked wheels at the middle, handles out the back (+x), a prop leg at the front
    K.span(-0.38, 0.38, -0.65, 0.55, 0.62, 0.68, 'W3', 'body')
    for (y0, y1, x0, x1) in ((-0.38, -0.33, -0.65, 0.55), (0.33, 0.38, -0.65, 0.55), (-0.38, 0.38, -0.65, -0.6), (-0.38, 0.38, 0.5, 0.55)):
        K.span(y0, y1, x0, x1, 0.68, 0.98, 'W1', 'body')
        K.span(y0 - 0.005, y1 + 0.005, x0 - 0.005, x1 + 0.005, 0.8, 0.83, 'W2', 'body')
    for sy in (-0.3, 0.3):
        L.plate(K, (0.5, sy, 0.75), (1.2, sy, 0.95), 0.06, 0.06, 'W2', 'body')
        K.span(sy - 0.04, sy + 0.04, 1.15, 1.3, 0.92, 0.99, 'W4', 'body')
    K.span(-0.05, 0.05, -0.6, -0.52, 0.0, 0.62, 'W2', 'body')
    for sy in (-0.46, 0.46):
        wheel(K, -0.05, sy, 0.36, 0.34, 'W2', 'W3', 'body')
    K.span(-0.5, 0.5, -0.09, -0.01, 0.32, 0.4, 'W4', 'body')            # axle
    rng = random.Random(3)
    spots = [(x, y) for x in (-0.47, -0.2, 0.07, 0.34) for y in (-0.18, 0.12)]
    for x, y in spots:
        young_coconut(K, x, y, 0.68, 'body')
    for x, y in ((-0.33, -0.03), (-0.06, -0.03), (0.2, -0.03)):
        young_coconut(K, x, y, 0.92, 'body')
    K.span(-0.012, 0.012, -0.072, -0.048, 1.2, 1.45, 'CW', 'straw')      # straw in the top one
    L.plate(K, (-0.06, 0, 1.45), (-0.0, 0, 1.52), 0.024, 0.024, 'HP', 'straw')


# ---------- 8. swing under a tree ----------
SWING_BONES = [ROOT, ('tree', (0, 0, 0), (0, 0, 2.6), 'root'), ('canopy', (0, 0, 2.6), (0, 0, 4.2), 'tree'),
               ('swing', (-1.0, 0, 2.15), (-1.0, 0, 0.5), 'tree')]


def build_swing(K):
    # trunk with buttress roots and a long low branch reaching out to -x for the swing
    K.span(-0.3, 0.3, -0.3, 0.3, 0, 2.7, 'W2', 'tree')
    K.span(-0.24, 0.24, 0.3, 0.34, 0.3, 2.2, 'W3', 'tree')
    for sx, sy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
        K.span(sy * 0.36 - (0.08 if sx else 0.2), sy * 0.36 + (0.08 if sx else 0.2),
               sx * 0.36 - (0.2 if sx else 0.08), sx * 0.36 + (0.2 if sx else 0.08), 0, 0.45, 'W3', 'tree')
    L.plate(K, (0.0, 0, 2.05), (-1.45, 0, 2.25), 0.2, 0.2, 'W2', 'tree', extend=0.1)
    L.plate(K, (-1.4, 0, 2.25), (-1.9, 0, 2.6), 0.14, 0.14, 'W2', 'tree')
    L.plate(K, (0.1, 0, 2.5), (0.9, 0.2, 3.1), 0.18, 0.18, 'W2', 'tree')
    # canopy: chunky stepped leaf blocks (big cubes, the ref's toy-brick look), darker underneath
    rng = random.Random(4)
    blobs = [(0, 0, 3.4, 1.0), (-0.9, 0.1, 3.1, 0.75), (0.9, 0.2, 3.25, 0.8), (-0.3, -0.7, 3.3, 0.7), (0.3, 0.75, 3.35, 0.7),
             (-1.7, 0.0, 2.85, 0.55), (0.1, 0.0, 4.0, 0.7), (-0.7, 0.4, 3.8, 0.5), (0.7, -0.4, 3.75, 0.55)]
    for x, y, z, s in blobs:
        K.span(y - s, y + s, x - s, x + s, z - s * 0.55, z - s * 0.2, 'G4', 'canopy')
        K.span(y - s * 0.95, y + s * 0.95, x - s * 0.95, x + s * 0.95, z - s * 0.2, z + s * 0.25, 'G3', 'canopy')
        K.span(y - s * 0.7, y + s * 0.7, x - s * 0.7, x + s * 0.7, z + s * 0.25, z + s * 0.5, 'G1', 'canopy')
        e = s * 0.3
        K.span(y - e, y + e, x - s - 0.08, x - s + e, z - e, z + e * 0.6, 'G1', 'canopy')
    # the swing: two ropes from the branch to a plank seat
    for sy in (-0.26, 0.26):
        K.span(sy - 0.02, sy + 0.02, -1.02, -0.98, 0.47, 2.15, 'RP', 'swing')
        K.span(sy - 0.04, sy + 0.04, -1.04, -0.96, 2.12, 2.2, 'RP', 'swing')
    K.span(-0.36, 0.36, -1.15, -0.85, 0.42, 0.48, 'W1', 'swing')
    K.span(-0.36, 0.36, -1.15, -0.85, 0.4, 0.42, 'W3', 'swing')


def swing_clips():
    def pose(f, L=90, k=1.0):
        ph = math.tau * f / L
        return {'canopy': (1.2 * k * S(ph), 0.8 * k * S(ph + 1), 0), 'swing': (0, 4 * k * S(ph), 0)}
    return {'Idle': (90, lambda f: pose(f)), 'Swing': (60, lambda f: pose(f, 60, 5.0))}


# ---------- 9. casuarina (สนทะเล): weeping needle curtains on a slim trunk ----------
CAS = [(-0.9, 0.2, 4.4), (0.95, -0.1, 4.9), (-0.7, -0.4, 6.0), (0.75, 0.35, 6.4), (0.0, 0.0, 7.6), (-1.15, 0.3, 3.3),
       (1.05, 0.2, 3.7)]


def cas_bones():
    out = [ROOT, ('trunk', (0, 0, 0), (0, 0, 4.0), 'root'), ('top', (0, 0, 4.0), (0, 0, 7.6), 'trunk')]
    for i, (x, y, z) in enumerate(CAS):
        par = 'top' if z > 4.2 else 'trunk'
        out.append(('cl%d' % i, (x * 0.3, y * 0.3, z - 0.4), (x, y, z), par))
    return out


def build_casuarina(K):
    rng = random.Random(12)
    pts = [(0, 0, 0), (0.05, 0, 1.5), (-0.05, 0, 3.0), (0.08, 0, 4.5), (0, 0, 6.0), (0.02, 0, 7.4)]
    for i, (a, b) in enumerate(zip(pts, pts[1:])):
        w = 0.42 - 0.06 * i
        L.plate(K, a, b, w, w, ('W2', 'W3')[i % 2], 'trunk' if b[2] <= 4.6 else 'top', extend=0.08)
    for sx, sy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
        K.span(sy * 0.3 - 0.12, sy * 0.3 + 0.12, sx * 0.3 - 0.12, sx * 0.3 + 0.12, 0, 0.3, 'W3', 'trunk')
    for i, (x, y, z) in enumerate(CAS):
        b = 'cl%d' % i
        base = Vector((x * 0.25, y * 0.25, z - 0.55))
        tip = Vector((x, y, z))
        L.plate(K, base, tip, 0.11, 0.11, 'W2', b)
        s = 0.5 if z < 7 else 0.4
        K.span(y - s, y + s, x - s * 0.8, x + s * 0.8, z - 0.05, z + 0.12, 'C3', b)        # needle cap, a small hump
        K.span(y - s * 0.8, y + s * 0.8, x - s, x + s, z - 0.04, z + 0.11, 'C3', b)
        K.span(y - s * 0.55, y + s * 0.55, x - s * 0.55, x + s * 0.55, z + 0.12, z + 0.26, 'CN', b)
        for j in range(22):   # drooping needle strands: thin, long, hanging from the cap edge
            a = math.tau * j / 16 + rng.uniform(-0.15, 0.15)
            r = s * rng.uniform(0.6, 1.0)
            p0 = Vector((x + r * C(a), y + r * S(a), z))
            ln = rng.uniform(1.0, 1.9)
            p1 = p0 + Vector((C(a) * 0.12, S(a) * 0.12, -ln * 0.55))
            p2 = p1 + Vector((C(a) * 0.05, S(a) * 0.05, -ln * 0.45))
            k = ('CN', 'C3', 'C4')[j % 3]
            L.plate(K, p0, p1, 0.06, 0.05, k, b, extend=0.02)
            L.plate(K, p1, p2, 0.05, 0.04, k, b, extend=0.02)


def cas_clips():
    bones = [('trunk', 0.4), ('top', 0.9)] + [('cl%d' % i, 3.0) for i in range(len(CAS))]
    return sway(bones, L=120)


# ---------- 10. spirit house (ศาลพระภูมิ) ----------
def build_spirit(K):
    # stepped base, white post, a platform with a balustrade, the house with gold trim and a two-tier roof
    K.span(-0.32, 0.32, -0.32, 0.32, 0, 0.12, 'S2', 'body')
    K.span(-0.24, 0.24, -0.24, 0.24, 0.12, 0.22, 'SW', 'body')
    K.span(-0.11, 0.11, -0.11, 0.11, 0.22, 1.25, 'SW', 'body')
    K.span(-0.13, 0.13, -0.13, 0.13, 0.7, 0.76, 'GO', 'body')
    K.span(-0.2, 0.2, -0.2, 0.2, 1.18, 1.3, 'S2', 'body')                      # capital
    K.span(-0.55, 0.55, -0.6, 0.6, 1.3, 1.38, 'SW', 'body')                    # platform
    K.span(-0.57, 0.57, -0.62, 0.62, 1.36, 1.4, 'GO', 'body')
    for i in range(7):   # balustrade posts along the front and back, rails on the sides
        x = -0.55 + 0.183 * i
        for y in (-0.52, 0.52):
            K.span(y - 0.025, y + 0.025, x - 0.025, x + 0.025, 1.4, 1.55, 'SW', 'body')
    for y in (-0.52, 0.52):
        K.span(y - 0.03, y + 0.03, -0.58, 0.58, 1.55, 1.59, 'GO', 'body')
    for x in (-0.58, 0.58):
        K.span(-0.52, 0.52, x - 0.03, x + 0.03, 1.55, 1.59, 'GO', 'body')
    # house body: white walls, gold pillars at the corners, a red-and-gold door in front
    K.span(-0.3, 0.3, -0.38, 0.38, 1.4, 1.95, 'SW', 'body')
    for sx in (-1, 1):
        for sy in (-1, 1):
            K.span(sy * 0.3 - 0.04, sy * 0.3 + 0.04, sx * 0.38 - 0.04, sx * 0.38 + 0.04, 1.4, 1.98, 'GO', 'body')
    K.span(-0.31, -0.3, -0.12, 0.12, 1.45, 1.82, 'RR', 'body')
    K.span(-0.315, -0.305, -0.14, 0.14, 1.82, 1.86, 'GO', 'body')
    K.span(-0.315, -0.305, -0.01, 0.01, 1.45, 1.82, 'GO', 'body')
    # roofs: each tier = two sloping panels (orange centre, green edge) with a gold barge board and finials
    for tier, (z0, hw, hd, h) in enumerate(((1.98, 0.5, 0.42, 0.28), (2.22, 0.36, 0.3, 0.34))):
        for sy in (-1, 1):
            a = Vector((0, sy * hd, z0))
            b = Vector((0, 0, z0 + h))
            for x0, x1, k in ((-hw, -hw * 0.6, 'RG'), (-hw * 0.6, hw * 0.6, 'RO'), (hw * 0.6, hw, 'RG')):
                c = (x0 + x1) / 2
                L.plate(K, a + Vector((c, 0, 0)), b + Vector((c, 0, 0)), abs(x1 - x0), 0.05, k, 'body', extend=0.02)
        for sx in (-1, 1):   # gold gable boards and the chofa horns at the ends of the ridge
            for sy in (-1, 1):
                L.plate(K, (sx * hw, sy * hd, z0), (sx * hw, 0, z0 + h), 0.05, 0.06, 'GO', 'body', extend=0.02)
            K.span(-0.03, 0.03, sx * hw - 0.03, sx * hw + 0.03, z0 + h, z0 + h + 0.1, 'GO', 'body')
            L.plate(K, (sx * hw, 0, z0 + h + 0.1), (sx * (hw + 0.07), 0, z0 + h + 0.18), 0.04, 0.04, 'GO', 'body')
            for sy in (-1, 1):
                L.plate(K, (sx * hw, sy * hd, z0), (sx * (hw + 0.05), sy * (hd + 0.05), z0 + 0.08), 0.035, 0.035, 'GO', 'body')
        K.span(-0.035, 0.035, -hw, hw, z0 + h - 0.02, z0 + h + 0.03, 'GO', 'body')
    # spire on top, garlands on the front rail
    for i, (s, h) in enumerate(((0.07, 0.08), (0.055, 0.08), (0.04, 0.08), (0.025, 0.1), (0.012, 0.08))):
        z = 2.59 + sum(r[1] for r in ((0.07, 0.08), (0.055, 0.08), (0.04, 0.08), (0.025, 0.1))[:i])
        K.span(-s, s, -s, s, z, z + h, 'GO' if i % 2 == 0 else 'G5', 'body')
    for j, x in enumerate((-0.45, 0.45)):
        for i in range(4):
            k = ('HO', 'HY', 'HW', 'HO')[i]
            K.span(-0.58, -0.53, x - 0.04, x + 0.04, 1.55 - 0.07 * i, 1.6 - 0.07 * i, k, f'g{j + 1}')
        K.span(-0.585, -0.525, x - 0.02, x + 0.02, 1.22, 1.3, 'RR', f'g{j + 1}')


# ---------- 11. bucket with a crab ----------
CRAB_BONES = [ROOT, ('bucket', (0, 0, 0), (0, 0, 0.36), 'root'), ('crab', (0, 0, 0.36), (0, 0, 0.5), 'bucket'),
              ('clawL', (0.08, -0.05, 0.42), (0.14, -0.08, 0.55), 'crab'), ('clawR', (-0.08, -0.05, 0.42), (-0.14, -0.08, 0.55), 'crab')]


def build_bucket(K):
    for i, (z0, z1, r) in enumerate(((0.0, 0.04, 0.15), (0.04, 0.12, 0.16), (0.12, 0.2, 0.17), (0.2, 0.28, 0.18), (0.28, 0.34, 0.19))):
        ring(K.span, r - 0.025, r, z0, z1, 'BU' if i % 2 else 'BD', 'bucket', step=0.05)
    disc(K.span, 0.15, 0.0, 0.03, 'BD', 'bucket', step=0.05)
    ring(K.span, 0.175, 0.205, 0.33, 0.36, 'BU', 'bucket', step=0.05)
    disc(K.span, 0.16, 0.26, 0.27, 'HB', 'bucket', step=0.05)                     # water inside
    for sx in (-1, 1):   # white wire handle, lying back over the rim
        K.span(-0.015, 0.015, sx * 0.2 - 0.015, sx * 0.2 + 0.015, 0.26, 0.34, 'UW', 'bucket')
    for a, b in (((0.2, 0, 0.3), (0.12, 0.2, 0.18)), ((0.12, 0.2, 0.18), (-0.12, 0.2, 0.18)), ((-0.12, 0.2, 0.18), (-0.2, 0, 0.3))):
        L.plate(K, (a[0], a[1], a[2] + 0.05), (b[0], b[1], b[2] + 0.2), 0.025, 0.025, 'UW', 'bucket')
    # crab on top: shell, eye stalks, legs gripping the rim, claws raised (own bones: they wave)
    K.span(-0.07, 0.06, -0.1, 0.1, 0.36, 0.42, 'CR', 'crab')
    K.span(-0.05, 0.04, -0.07, 0.07, 0.42, 0.45, 'C2', 'crab')
    for sx in (-1, 1):
        K.span(-0.085, -0.07, sx * 0.03 - 0.01, sx * 0.03 + 0.01, 0.42, 0.48, 'CR', 'crab')
        K.span(-0.09, -0.07, sx * 0.03 - 0.016, sx * 0.03 + 0.016, 0.48, 0.505, 'CE', 'crab')
        for j in range(3):
            y = -0.03 + 0.04 * j
            L.plate(K, (sx * 0.09, y, 0.38), (sx * 0.17, y + 0.02, 0.36), 0.025, 0.025, 'C2', 'crab')
            L.plate(K, (sx * 0.17, y + 0.02, 0.36), (sx * 0.2, y + 0.03, 0.3), 0.022, 0.022, 'C2', 'crab')
        cl = 'clawL' if sx > 0 else 'clawR'
        L.plate(K, (sx * 0.08, -0.05, 0.42), (sx * 0.13, -0.08, 0.5), 0.035, 0.035, 'CR', cl)
        K.span(-0.11, -0.06, sx * 0.13 - 0.04, sx * 0.13 + 0.04, 0.5, 0.56, 'CR', cl)
        K.span(-0.11, -0.08, sx * 0.13 - 0.015, sx * 0.13 + 0.015, 0.56, 0.6, 'C2', cl)
        K.span(-0.11, -0.08, sx * 0.13 + sx * 0.02 - 0.012, sx * 0.13 + sx * 0.02 + 0.012, 0.56, 0.59, 'CR', cl)


def crab_clips():
    def wave(f, L=60, k=1.0):
        ph = math.tau * f / L
        return {'clawL': (12 * k * max(0, S(ph)), 0, 8 * k * S(2 * ph)), 'clawR': (12 * k * max(0, S(ph + math.pi)), 0, -8 * k * S(2 * ph)),
                'crab': (0, 0, 3 * k * S(ph))}
    return {'Idle': (60, lambda f: wave(f)), 'Snap': (30, lambda f: wave(f, 30, 2.0))}


# ---------- idle clips (user 2026-12-12: every model moves; the friend's style, see idlekit.py) ----------
from idlekit import bone as _bone, wave as _wave, gust as _gust, sway as _sway   # noqa: E402

_L = 120
CART_BONES = [ROOT, ('body', (0, 0, 0), (0, 0, 0.3), 'root'), _bone('straw', (-0.06, 0, 1.2), 'body')]
CART_CLIPS = {'Idle': (_L, lambda f: {'straw': (_wave(f, _L, 8), _wave(f, _L, 6, 2, 1), 0)})}   # the straw sways in the top coconut

TRAP_BONES = [ROOT, ('body', (0, 0, 0), (0, 0, 0.3), 'root'), _bone('long', (0, 0, 0.32), 'body')]
TRAP_CLIPS = {'Idle': (_L, lambda f: {'long': (_wave(f, _L, 5) + _gust(f, _L, 4, at=0.5), 0, 0)})}   # the long trap rolls a little on the sand

NETP_BONES = [ROOT, ('body', (0, 0, 0), (0, 0, 0.3), 'root'), _bone('top', (0, 0, 0.42), 'body')]
NETP_CLIPS = {'Idle': (_L, lambda f: {'top': (_wave(f, _L, 4) + _gust(f, _L, 5, at=0.4), _wave(f, _L, 3, 2, 1), 0)})}   # wind lifts the top fold

SPIRIT_BONES = [ROOT, ('body', (0, 0, 0), (0, 0, 0.3), 'root')] + [_bone(f'g{j + 1}', (x, -0.555, 1.6), 'body') for j, x in enumerate((-0.45, 0.45))]
SPIRIT_CLIPS = {'Idle': (_L, lambda f: {f'g{j + 1}': (_sway(f, _L, 7, j * 0.9)[0], 0, _wave(f, _L, 4, 2, j)) for j in range(2)})}   # garlands sway

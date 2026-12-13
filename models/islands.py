# เกาะหินและพืชบนเกาะ (set O2) — refs: design/refs/land/O2-A.jpg, O2-B.jpg, O2-C.jpg (approved 2026-12-12, all three used):
#   A = pieces that cap the Terrain rock islets inside the dive area (moss caps, drapes, vines, cliff plants: จันทน์ผา ปรง ไทร)
#   B = whole limestone karst islets in stud style, far outside the dive area (backdrop to the horizon, never visited)
#   C = coconut-palm clusters for the small sand islets near the shore / in the lagoon
# Same scale as the palms (STUDS 4.5). A/C have no base rock (they sit on Terrain); B carries its own rock and runs 3 m
# below the waterline (origin = water surface at the islet's centre).
import os, sys, math, random
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import landkit as L
import palms as P
import jungle as J
from mathutils import Vector

STUDS = 4.5
PALETTE = dict(P.PALETTE)
PALETTE.update(G5='2a5a24', LL='9ccc4a', LY='bcd850', VN='5a6a2e', V2='7a8a3a', RT='cdc5b4', R5='aaa290', R6='8e8676',
               SW='d8d4c4', SG='4a5a3a', CY='6a4a2e', C2='87603a', FP='e868a8', F2='c84a88', FY='f2d040',
               GR='b4a85a', GS='8e8a44', GG='6a9a3a', PG='2f6a34', PL='4a8a3e', PD='24502a', RF='d8402a', OF='e8802a',
               RK='3a3430', R1='a9a59d', R2='dcd0b4', R3='d08a4a', R4='8f7058', RD='4c4642', WL='5a5450')
GLOW = set()
C, S = math.cos, math.sin
ROOT = ('root', (0, 0, 0), (0, 0, 0.3), None)
GREENS = ('G4', 'G3', 'G1', 'G2', 'LL')


class Shift:
    """proxy builder: moves everything by (dx, dy, dz) and renames bones, so jungle/palms builders can be reused"""
    def __init__(self, K, d, bone_map):
        self.K, self.d, self.m = K, Vector(d), bone_map

    def span(self, y0, y1, x0, x1, z0, z1, k, bone):
        d = self.d
        self.K.span(y0 + d.y, y1 + d.y, x0 + d.x, x1 + d.x, z0 + d.z, z1 + d.z, k, self.m(bone))

    def box(self, c, s, k, bone, rot=(0, 0, 0), R=None):
        self.K.box(Vector(c) + self.d, s, k, self.m(bone), rot=rot, R=R)

    def limb(self, a, c, w, dd, k, bone, extend=0.0):
        self.K.limb(Vector(a) + self.d, Vector(c) + self.d, w, dd, k, self.m(bone), extend)


def clumps(K, rng, cx, cy, z0, rx, ry, h, n, bone, keys=GREENS, smin=0.32, smax=0.6, core=True):
    """dense mat of shrubs over a squashed dome: a dark stepped core, then n leafy clumps (block + smaller top) on its
    surface in mixed greens, lighter toward the top"""
    zf = lambda x, y: z0 + h * math.sqrt(max(0.0, 1 - ((x - cx) / rx) ** 2 - ((y - cy) / ry) ** 2))
    if core:
        rows = 4
        for i in range(rows):
            u0, u1 = i / rows, (i + 1) / rows
            f = math.sqrt(max(0.05, 1 - ((u0 + u1) / 2) ** 2))
            K.span(cy - ry * f * 0.95, cy + ry * f * 0.95, cx - rx * f * 0.95, cx + rx * f * 0.95, z0 + h * u0 * 0.92,
                   z0 + h * u1 * 0.92, ('G5', 'G4', 'G3', 'G3')[i], bone)
    for j in range(n):
        a = rng.uniform(0, math.tau)
        r = math.sqrt(rng.uniform(0, 1)) * 0.98
        x, y = cx + rx * r * C(a), cy + ry * r * S(a)
        z = zf(x, y)
        s = rng.uniform(smin, smax)
        t = (z - z0) / max(h, 1e-3)
        k = keys[min(len(keys) - 1, int(t * (len(keys) - 1) + rng.uniform(-0.6, 1.2)))]
        K.span(y - s / 2, y + s / 2, x - s / 2, x + s / 2, z - s * 0.55, z + s * 0.3, k, bone)
        K.span(y - s * 0.32, y + s * 0.32, x - s * 0.32, x + s * 0.32, z + s * 0.3, z + s * 0.48,
               keys[min(len(keys) - 1, keys.index(k) + 1)], bone)


def drips(K, rng, cx, cy, z0, rx, ry, n, depth, bone, front_only=False):
    """leafy clumps hanging down over the rim of a cap"""
    for j in range(n):
        a = rng.uniform(math.pi * 1.15, math.pi * 1.85) if front_only else rng.uniform(0, math.tau)
        x, y = cx + rx * 0.97 * C(a), cy + ry * 0.97 * S(a)
        d = rng.uniform(depth * 0.4, depth)
        s = rng.uniform(0.25, 0.42)
        z = z0 + 0.1
        while d > 0:
            seg = min(d, rng.uniform(0.25, 0.45))
            K.span(y - s / 2, y + s / 2, x - s / 2, x + s / 2, z - seg, z, rng.choice(('G3', 'G1', 'G2')), bone)
            z -= seg
            d -= seg
            s *= 0.85


def sprouts(K, rng, pts, bone, n=5, ln=0.5):
    """little leafy plants poking out of a cap: a fan of plates"""
    for (x, y, z) in pts:
        for i in range(n):
            a = math.tau * i / n + rng.uniform(-0.3, 0.3)
            d = Vector((C(a) * 0.6, S(a) * 0.6, 0.8)).normalized()
            L.plate(K, (x, y, z), Vector((x, y, z)) + d * ln * rng.uniform(0.7, 1.1), 0.16, 0.04,
                    rng.choice(('G2', 'LL', 'G1')), bone)


# ================= A: pieces for the Terrain rock islets =================
def build_cap(K):
    rng = random.Random(21)
    clumps(K, rng, 0, 0, 0, 2.5, 2.1, 1.4, 110, 'body')
    drips(K, rng, 0, 0, 0, 2.5, 2.1, 16, 1.0, 'body')
    sprouts(K, rng, [(0.6, 0.2, 1.45), (-0.8, -0.5, 1.2), (0.2, -1.1, 1.0)], 'leaves')


def build_drape(K):
    rng = random.Random(22)
    K.span(-0.7, 0.7, -1.8, 1.8, -0.35, 0.15, 'G5', 'body')
    clumps(K, rng, 0, 0.05, 0.1, 1.8, 0.75, 0.55, 60, 'body', core=False)
    for j in range(14):   # long clumps hanging down the cliff in front (-y)
        x = -1.6 + 3.2 * j / 13 + rng.uniform(-0.1, 0.1)
        d = rng.uniform(0.8, 2.4) if j % 3 else rng.uniform(2.0, 3.0)
        s = rng.uniform(0.35, 0.5)
        z = 0.0
        y = -0.72
        while d > 0:
            seg = min(d, rng.uniform(0.3, 0.5))
            K.span(y - s / 2, y + s / 2, x - s / 2, x + s / 2, z - seg, z, rng.choice(('G4', 'G3', 'G1', 'G2')),
                   'hangA' if j % 2 else 'hangB')
            z -= seg
            d -= seg
            s *= 0.88
            y -= 0.04


def build_tuft(K):
    rng = random.Random(23)
    clumps(K, rng, 0, 0, 0, 0.85, 0.7, 0.65, 24, 'body')
    drips(K, rng, 0, 0, 0, 0.85, 0.7, 5, 0.5, 'body')
    sprouts(K, rng, [(0.1, 0.0, 0.7)], 'leaves', n=6, ln=0.45)


VINE_GROUPS = ['vineA', 'vineB', 'vineC']


def build_vines(K):
    rng = random.Random(24)
    K.span(-0.3, 0.3, -1.4, 1.4, 0, 0.35, 'G4', 'body')
    clumps(K, rng, 0, 0, 0.3, 1.4, 0.32, 0.3, 20, 'body', core=False, smin=0.25, smax=0.4)
    for j in range(16):
        x = -1.3 + 2.6 * j / 15 + rng.uniform(-0.05, 0.05)
        y = rng.uniform(-0.25, 0.2)
        ln = rng.uniform(2.0, 3.8)
        b = VINE_GROUPS[j % 3]
        k = 'VN' if j % 3 else 'V2'
        L.plate(K, (x, y, 0.05), (x + rng.uniform(-0.1, 0.1), y, -ln), 0.06, 0.06, k, b)
        z = -0.25
        while z > -ln + 0.1:   # leaves along the vine
            sg = 1 if int(-z * 4) % 2 else -1
            K.span(y - 0.07, y + 0.07, x + sg * 0.03, x + sg * 0.18, z - 0.07, z + 0.05, rng.choice(('G3', 'G1', 'G2')), b)
            z -= rng.uniform(0.22, 0.4)


TREE_BONES = [ROOT, ('body', (0, 0, 0), (0, 0, 0.3), 'root'), ('tree', (0.3, 0.1, 0.7), (0.3, 0.1, 2.8), 'body')]


def build_mound_tree(K):
    rng = random.Random(25)
    clumps(K, rng, 0, 0, 0, 1.9, 1.6, 1.0, 60, 'body')
    drips(K, rng, 0, 0, 0, 1.9, 1.6, 8, 0.7, 'body')
    tx, ty = 0.3, 0.1
    L.plate(K, (tx, ty, 0.6), (tx - 0.15, ty, 2.0), 0.24, 0.24, 'R5', 'tree')
    L.plate(K, (tx - 0.15, ty, 2.0), (tx - 0.05, ty, 2.7), 0.18, 0.18, 'R5', 'tree')
    for (dx, dy, z, s) in ((-0.15, 0.0, 2.75, 0.75), (-0.75, 0.15, 2.25, 0.55), (0.45, -0.1, 2.35, 0.55)):
        x, y = tx + dx, ty + dy
        if dx:
            L.plate(K, (tx - 0.12, ty, z - 0.35), (x, y, z - 0.05), 0.1, 0.1, 'R5', 'tree')
        for a in range(4):   # cross-shaped leaf pad: four big leaves round a centre block
            ang = a * math.pi / 2 + 0.3
            L.plate(K, (x, y, z), (x + s * C(ang), y + s * S(ang), z - 0.08), 0.34, 0.07, ('G2', 'LL')[a % 2], 'tree')
        K.span(y - 0.12, y + 0.12, x - 0.12, x + 0.12, z - 0.02, z + 0.1, 'G1', 'tree')


DRAGON_HEADS = [((0.0, 0.0, 0.3), (-0.7, -0.2, 1.3), (-1.5, -0.1, 1.9), 'headA'),
                ((-0.7, -0.2, 1.3), (-0.4, 0.1, 2.3), (-0.6, 0.2, 2.9), 'headB'),
                ((0.0, 0.0, 0.3), (0.6, 0.1, 1.1), (1.3, 0.3, 1.5), 'headC')]


def dragon_bones():
    out = [ROOT, ('body', (0, 0, 0), (0, 0, 0.3), 'root')]
    for a, b, c, n in DRAGON_HEADS:
        out.append((n, b, c, 'body'))
    return out


def build_dragon(K):
    """จันทน์ผา: pale grey forking stems out of a crack, each ending in a firework of long thin dark sword leaves"""
    rng = random.Random(26)
    clumps(K, rng, 0, 0, -0.1, 0.55, 0.45, 0.35, 10, 'body', smin=0.22, smax=0.35)
    for a, b, c, n in DRAGON_HEADS:
        L.plate(K, a, b, 0.2, 0.2, 'RT', 'body', extend=0.08)
        L.plate(K, b, c, 0.16, 0.16, 'SW', n, extend=0.08)
        L.plate(K, Vector(b) + Vector((0, 0, 0.1)), Vector(c) + Vector((0, 0, 0.1)), 0.05, 0.05, 'R5', n)
        cc = Vector(c)
        for i in range(18):   # sword leaves bursting round the tip, drooping a little
            yaw = math.tau * i / 18 + rng.uniform(-0.15, 0.15)
            up = rng.uniform(-0.5, 1.2)
            d = Vector((C(yaw) * C(up), S(yaw) * C(up), S(up)))
            ln = rng.uniform(0.6, 0.95)
            mid = cc + d * ln * 0.6
            tip = mid + Vector((d.x, d.y, d.z - 0.5)).normalized() * ln * 0.42
            k = ('PG', 'PD', 'PL')[i % 3]
            L.plate(K, cc, mid, 0.09, 0.035, k, n, extend=0.03)
            L.plate(K, mid, tip, 0.06, 0.03, k, n, extend=0.02)
        K.span(cc.y - 0.12, cc.y + 0.12, cc.x - 0.12, cc.x + 0.12, cc.z - 0.1, cc.z + 0.12, 'PD', n)


CYCAD_FR = [(i * 360 / 11 + (14 if i % 2 else 0), 1.35 + 0.15 * (i % 3)) for i in range(11)]


def cycad_bones():
    out = [ROOT, ('body', (0, 0, 0), (0, 0, 1.3), 'root')]
    for i, (yaw, ln) in enumerate(CYCAD_FR):
        a = math.radians(yaw)
        out.append(('fr%d' % i, (0, 0, 1.35), (C(a) * 0.5, S(a) * 0.5, 1.8), 'body'))
    return out


def build_cycad(K):
    """ปรง: short thick trunk of staggered diamond scales, a crown of stiff feathery fronds"""
    for i in range(7):
        z0 = 0.18 * i
        w = 0.32 - 0.012 * i
        off = 0.03 if i % 2 else -0.03
        K.span(-w + off, w + off, -w - off, w - off, z0, z0 + 0.18, 'CY' if i % 2 else 'C2', 'body')
        K.span(-w * 0.7, w * 0.7, -w - 0.04, w + 0.04, z0 + 0.04, z0 + 0.14, 'C2' if i % 2 else 'CY', 'body')
        K.span(-w - 0.04, w + 0.04, -w * 0.7, w * 0.7, z0 + 0.04, z0 + 0.14, 'C2' if i % 2 else 'CY', 'body')
    K.span(-0.36, 0.36, -0.36, 0.36, 0, 0.12, 'CY', 'body')
    K.span(-0.22, 0.22, -0.22, 0.22, 1.26, 1.42, 'G4', 'body')
    sh = Shift(K, (0, 0, 1.2), lambda b: b.replace('fern', 'fr'))
    for i, (yaw, ln) in enumerate(CYCAD_FR):
        J.fern_frond(sh, yaw, ln, 'fr%d' % i, n=8)


BANYAN_BONES = [ROOT, ('body', (0, 0, 0), (0, 0, 0.3), 'root'), ('crown', (0, 0, 1.6), (0, 0, 3.2), 'body')]


def build_banyan(K):
    """ไทรรากรัดหิน: a leafy crown on a short pale trunk; pale roots spread and wrap down over a rounded rock top
    (the rock itself is Terrain: roots follow a sphere of radius 2.4 centred 2.4 below the trunk foot)"""
    rng = random.Random(27)
    Rr, cz = 2.4, -2.4
    K.span(-0.32, 0.32, -0.32, 0.32, 0, 1.7, 'RT', 'body')
    K.span(-0.26, 0.26, -0.34, 0.34, 0.3, 1.4, 'R5', 'body')
    for i in range(12):
        a = math.tau * i / 12 + rng.uniform(-0.15, 0.15)
        prev = Vector((0.25 * C(a), 0.25 * S(a), 0.35))
        w = 0.2
        for j in range(1, 7):   # follow the rock surface downward
            th = 0.18 * j + rng.uniform(-0.04, 0.04)
            p = Vector((Rr * S(th) * C(a), Rr * S(th) * S(a), cz + Rr * C(th) + 0.06))
            L.plate(K, prev, p, w, w * 0.75, ('RT', 'R5', 'SW')[(i + j) % 3], 'body', extend=0.06)
            if j == 3 and i % 3 == 0:   # side root
                a2 = a + 0.35
                q = Vector((Rr * S(th + 0.35) * C(a2), Rr * S(th + 0.35) * S(a2), cz + Rr * C(th + 0.35) + 0.05))
                L.plate(K, p, q, w * 0.7, w * 0.5, 'R5', 'body')
            prev = p
            w *= 0.9
    for (x, y, z, s) in ((0, 0, 2.6, 1.6), (-1.1, 0.4, 2.2, 1.1), (1.0, -0.3, 2.25, 1.2), (0.2, 1.0, 2.15, 1.0),
                         (-0.3, -1.0, 2.2, 1.0), (0.1, 0.1, 3.1, 1.0)):
        J.leaf_pad(K, x, y, z, s, 'crown', rng, keys=('G4', 'G3', 'G1', 'G2'), accents=('LL', 'LY'), n_acc=2)
    for (a, b) in (((0, 0, 1.6), (-1.0, 0.35, 2.15)), ((0, 0, 1.6), (0.95, -0.3, 2.2)), ((0, 0, 1.6), (0.2, 0.95, 2.1)),
                   ((0, 0, 1.6), (-0.3, -0.95, 2.15)), ((0, 0, 1.6), (0, 0, 2.6))):
        L.plate(K, a, b, 0.16, 0.16, 'RT', 'crown')
    for i in range(5):   # aerial roots hanging from the crown
        x, y = rng.uniform(-1.2, 1.2), rng.uniform(-1.0, 1.0)
        L.plate(K, (x, y, 2.1), (x, y, 0.9 + rng.uniform(-0.3, 0.3)), 0.045, 0.045, 'R5', 'crown')


# ================= B: whole limestone karst islets (stud rock) =================
def karst(K, rng, cell, extent, H, seed, bone='body'):
    """vertical rock columns on a grid: wet dark foot, streaked body (orange / cream / grey by column = vertical
    streaks), dark crevice columns, green jungle cap spilling down the upper part"""
    nx = int(extent[0] / cell)
    ny = int(extent[1] / cell)
    hmax = max(H(i * cell, j * cell) for i in range(-nx, nx + 1) for j in range(-ny, ny + 1))
    cols = []
    for i in range(-nx, nx + 1):
        for j in range(-ny, ny + 1):
            x, y = i * cell, j * cell
            h = H(x, y)
            if h <= 0.5:
                continue
            h = round(h / 0.45) * 0.45
            cols.append((x, y, h))
    for x, y, h in cols:
        n = math.sin(x * 1.7 + seed) * math.cos(y * 0.9 - seed) + rng.uniform(-0.4, 0.4)
        tone = 'R3' if n > 0.95 else ('R2' if n > 0.45 else ('R1' if n > -0.75 else 'R4'))
        crev = rng.random() < 0.12
        w = cell / 2 * (0.8 if crev else 1.0)
        top_green = h > hmax * 0.66 or (h > hmax * 0.42 and rng.random() < 0.4)
        gz = h - (rng.uniform(1.4, 3.2) if top_green else 0)
        if not top_green and h > hmax * 0.3 and rng.random() < 0.25:
            gz = h - 0.45                                 # a little ledge of green
        K.span(y - w, y + w, x - w, x + w, -3.0, 0.9, 'RK', bone)
        mid = 0.9 + (gz - 0.9) * rng.uniform(0.35, 0.7)
        K.span(y - w, y + w, x - w, x + w, 0.9, mid, 'RD' if crev else tone, bone)
        tone2 = tone if rng.random() < 0.6 else rng.choice(('R1', 'R2', 'R3'))
        if gz > mid:
            K.span(y - w, y + w, x - w, x + w, mid, gz, 'RD' if crev else tone2, bone)
        if gz < h:
            g = rng.choice(('G4', 'G3', 'G3', 'G1'))
            K.span(y - cell / 2, y + cell / 2, x - cell / 2, x + cell / 2, gz, h, g, bone)
            if h > hmax * 0.55:   # rounded shrub clumps piled on top: the thick jungle cap
                s = cell * rng.uniform(1.0, 1.45)
                k = rng.choice(('G3', 'G1', 'G1', 'G2'))
                K.span(y - s / 2, y + s / 2, x - s / 2, x + s / 2, h, h + s * 0.7, k, bone)
                K.span(y - s * 0.32, y + s * 0.32, x - s * 0.32, x + s * 0.32, h + s * 0.7, h + s * 0.95,
                       'G2' if k != 'G2' else 'LL', bone)
    return cols, hmax


PLANTS = []   # cliff-plant bases of the last build (the karst wrappers dry-run the builder to place one bone per plant)


def cliff_plants(K, rng, cols, hmax, n, bone='body'):
    """a few จันทน์ผา bursts sticking sideways out of the upper rock; each on its own bone plant1..n so it sways"""
    edge = [c for c in cols if hmax * 0.35 < c[2] < hmax * 0.85]
    rng.shuffle(edge)
    PLANTS.clear()
    for i, (x, y, h) in enumerate(edge[:n]):
        r = math.hypot(x, y) or 1
        d = Vector((x / r, y / r, 0))
        base = Vector((x, y, h * rng.uniform(0.75, 0.95))) + d * 0.6
        PLANTS.append(tuple(base))
        bone = f'plant{i + 1}'
        tip = base + d * 1.2 + Vector((0, 0, 0.8))
        L.plate(K, base, tip, 0.22, 0.22, 'SW', bone)
        for i in range(10):
            yaw = math.tau * i / 10
            dd = Vector((C(yaw), S(yaw), rng.uniform(-0.3, 0.9))).normalized()
            L.plate(K, tip, tip + dd * 1.0, 0.14, 0.06, ('PG', 'PD', 'PL')[i % 3], bone)


def build_karst_tall(K):
    rng = random.Random(31)
    def H(x, y):
        r = math.hypot(x * 1.1, y)
        return 24.0 - 15.0 * max(0.0, (r - 2.2) / 3.2) ** 1.4 + 1.2 * S(x * 1.3) * C(y * 1.1) if r < 6.2 else 0
    cols, hmax = karst(K, rng, 1.0, (6.2, 6.2), H, 1.0)
    cliff_plants(K, rng, cols, hmax, 4)


def build_karst_wide(K):
    rng = random.Random(32)
    def H(x, y):
        r = math.hypot(x / 12.0, y / 10.0)
        return 15.0 * (1 - r ** 4) + 1.5 * S(x * 0.6) * C(y * 0.7) if r < 1 else 0
    cols, hmax = karst(K, rng, 1.7, (12.0, 10.0), H, 2.0)
    cliff_plants(K, rng, cols, hmax, 6)


def build_karst_twin(K):
    rng = random.Random(33)
    def H(x, y):
        a = math.hypot((x + 5.0) * 1.05, y)
        b = math.hypot(x - 5.5, (y - 0.5) * 1.1)
        ha = 19.0 - 12.0 * max(0.0, (a - 1.8) / 3.0) ** 1.4 if a < 5.0 else 0
        hb = 14.0 - 9.0 * max(0.0, (b - 1.6) / 2.6) ** 1.4 if b < 4.3 else 0
        saddle = 2.2 if (abs(y) < 2.4 and -2 < x < 3) else 0
        return max(ha, hb, saddle) + (0.8 * S(x * 1.4) * C(y) if max(ha, hb) > 0 else 0)
    cols, hmax = karst(K, rng, 1.1, (10.5, 5.5), H, 3.0)
    cliff_plants(K, rng, cols, hmax, 5)


# ================= C: palm clusters for the small sand islets =================
P.SPECS['isA1'] = dict(p=((-0.7, 0.2, 0.4), (-1.0, 0.2, 3.0), (-1.6, 0.3, 5.6)), n=9, w=(0.5, 0.36), cr=0.26,
                       outer=(7, 2.7, 18, 44, 0), inner=(3, 1.9, 40, 40, 50), nuts=4, flare=None)
P.SPECS['isA2'] = dict(p=((0.4, -0.3, 0.4), (0.7, -0.3, 2.4), (1.5, -0.4, 4.3)), n=7, w=(0.46, 0.34), cr=0.24,
                       outer=(6, 2.3, 18, 44, 30), inner=(3, 1.7, 40, 40, 80), nuts=3, flare=None)
P.SPECS['isB'] = dict(p=((0.2, 0.3, 0.4), (0.35, 0.3, 3.6), (0.55, 0.3, 6.8)), n=10, w=(0.48, 0.36), cr=0.26,
                      outer=(7, 2.7, 18, 44, 15), inner=(3, 1.9, 40, 40, 70), nuts=4, flare=None)


def islet_bones(palms_list, extra=()):
    out = [ROOT, ('body', (0, 0, 0), (0, 0, 0.3), 'root')]
    for key, pre in palms_list:
        out += P.plan(key, pre)[2]
    return out + list(extra)


def islet_clips(palms_list, extra=()):
    trunk, fronds = [], []
    for key, pre in palms_list:
        trunk += [(pre + '_trunk1', 0.5), (pre + '_trunk2', 1.0), (pre + '_crown', 1.4)]
        fronds += [(name, yaw, 5.0 if tier == 'o' else 3.5) for name, tier, yaw, *_ in P.plan(key, pre)[3]]
    def idle(f, L=120, amp=1.0, gust=0.0):
        p = L_wind(f, L, trunk, fronds, amp, gust)
        ph = math.tau * f / L
        for i, b in enumerate(extra):
            p[b[0]] = (3 * amp * S(2 * ph + i), 2 * amp * S(ph + i), 0)
        return p
    return {'Idle': (120, lambda f: idle(f)), 'Gust': (90, lambda f: idle(f, 90, 1.6, 1.2))}


L_wind = L.wind


def flowers(K, rng, pts, bone):
    for (x, y, z) in pts:
        K.span(y - 0.12, y + 0.12, x - 0.05, x + 0.05, z, z + 0.1, 'FP', bone)
        K.span(y - 0.05, y + 0.05, x - 0.12, x + 0.12, z, z + 0.1, 'FP', bone)
        K.span(y - 0.035, y + 0.035, x - 0.035, x + 0.035, z + 0.1, z + 0.13, 'FY', bone)


def cube_bush(K, x, y, z, s, k, k2, bone):
    """round-ish green cube bush (the 'brick ball' shrubs of O2-C)"""
    K.span(y - s / 2, y + s / 2, x - s * 0.4, x + s * 0.4, z, z + s * 0.9, k, bone)
    K.span(y - s * 0.4, y + s * 0.4, x - s / 2, x + s / 2, z, z + s * 0.9, k, bone)
    K.span(y - s * 0.38, y + s * 0.38, x - s * 0.38, x + s * 0.38, z + s * 0.9, z + s, k2, bone)


def islet_base(K, rng, rx, ry, h, bone='body'):
    clumps(K, rng, 0, 0, -0.2, rx, ry, h, int(rx * ry * 9), bone, keys=('G5', 'G4', 'G3', 'G1', 'LL'), smin=0.3, smax=0.55)


ISL_A = [('isA1', 'a'), ('isA2', 'b')]
FERN_A = [('fernA%d' % i, (0, 0, 0.3), (0, 0, 0.8), 'body') for i in range(2)]


def build_islet_a(K):
    rng = random.Random(41)
    islet_base(K, rng, 2.6, 2.2, 0.6)
    for key, pre in ISL_A:
        P.build_palm(K, key, pre)
    for i, (fx, fy) in enumerate(((-1.6, -1.0), (1.4, 1.1))):
        sh = Shift(K, (fx, fy, 0.25), lambda b, i=i: 'fernA%d' % i)
        for yaw, ln in J.FERN[::2]:
            J.fern_frond(sh, yaw, ln * 0.7, 'f', n=7)
    for (x, y, s, k, k2) in ((1.7, -0.9, 0.9, 'G3', 'G1'), (-1.8, 0.9, 0.8, 'G1', 'G2'), (0.4, 1.7, 0.75, 'G3', 'G2'),
                             (-0.5, -1.8, 0.8, 'LL', 'LY'), (2.0, 0.4, 0.6, 'G1', 'LL')):
        cube_bush(K, x, y, 0.2, s, k, k2, 'body')
    flowers(K, rng, [(-1.2, -1.4, 0.5), (-1.9, -0.3, 0.45), (1.1, 1.6, 0.5), (0.9, -1.5, 0.55), (-0.2, 1.9, 0.4)], 'body')


ISL_B = [('isB', 'a')]
LEAF_B = [('leafB%d' % i, (0, 0, 0.3), (0, 0, 1.2), 'body') for i in range(3)]


def big_leaf_plant(K, rng, x, y, bone, n=6, ln=1.3):
    """banana-like plant: wide paddle leaves fanning up and out, a lighter midrib"""
    base = Vector((x, y, 0.25))
    for i in range(n):
        a = math.tau * i / n + rng.uniform(-0.2, 0.2)
        d = Vector((C(a) * 0.55, S(a) * 0.55, 0.85)).normalized()
        mid = base + d * ln * 0.55
        tip = mid + Vector((d.x * 1.4, d.y * 1.4, -0.15)).normalized() * ln * 0.5
        L.plate(K, base, mid, 0.08, 0.08, 'G3', bone)
        k = ('G2', 'G1', 'LL')[i % 3]
        L.plate(K, mid - d * 0.15, tip, 0.5, 0.05, k, bone, extend=0.05)
        L.plate(K, mid - d * 0.15 + Vector((0, 0, 0.03)), tip + Vector((0, 0, 0.03)), 0.06, 0.02, 'G4', bone)


def build_islet_b(K):
    rng = random.Random(42)
    islet_base(K, rng, 2.4, 2.1, 0.55)
    P.build_palm(K, 'isB', 'a')
    for i, (x, y) in enumerate(((-1.2, -0.7), (1.2, -0.8), (-0.3, 1.3))):
        big_leaf_plant(K, rng, x, y, 'leafB%d' % i)


GRASS_C = [('grassC%d' % i, (0, 0, 0.2), (0, 0, 0.8), 'body') for i in range(3)]


def build_islet_c(K):
    rng = random.Random(43)
    islet_base(K, rng, 2.8, 2.3, 0.45)
    drips(K, rng, 0, 0, -0.2, 2.8, 2.3, 14, 0.8, 'body')
    for (x, y, s, k, k2) in ((-1.0, 0.6, 1.0, 'G3', 'G1'), (0.3, 0.9, 0.85, 'LL', 'LY'), (1.2, -0.2, 0.9, 'G1', 'G2'),
                             (-0.2, -0.6, 0.7, 'G3', 'G2'), (-1.8, -0.6, 0.6, 'G1', 'LL')):
        cube_bush(K, x, y, 0.15, s, k, k2, 'body')
    for i, (gx, gy) in enumerate(((0.9, 1.6), (-0.9, -1.5), (1.9, 0.8))):
        sh = Shift(K, (gx, gy, 0.15), lambda b, i=i: 'grassC%d' % i)
        J.build_grass(sh)
    flowers(K, rng, [(0.5, -1.4, 0.4), (-1.6, 1.3, 0.35)], 'body')



class _DryRun:   # stands in for studlib while a wrapper dry-runs a builder to learn where the plants go
    span = box = limb = wedge = cyl = sym = staticmethod(lambda *a, **k: None)


def karst_bones(build):
    build(_DryRun)
    return [ROOT, ('body', (0, 0, 0), (0, 0, 0.3), 'root')] + \
        [('plant%d' % (i + 1), p, (p[0], p[1], p[2] + 0.5), 'body') for i, p in enumerate(PLANTS)]


def karst_clips(bones):
    plants = [b[0] for b in bones if b[0].startswith('plant')]

    def idle(f, L=120, k=1.0):   # the cliff plants nod in the sea wind, out of step
        ph = math.tau * f / L
        return {b: (4 * k * S(ph + i * 1.3), 3 * k * S(2 * ph + i), 0) for i, b in enumerate(plants)}
    return {'Idle': (120, lambda f: idle(f)), 'Gust': (60, lambda f: idle(f, 60, 2.0))}

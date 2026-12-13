# ต้นไม้และพุ่มหลังหาด (set N) — ref: design/refs/land/N-jungle.jpg (approved 2026-12-12): big sea-almond tree with flat
# tiered leaf pads and red/orange turning leaves (หูกวาง), a smaller one, screw pine on stilt roots with an orange fruit
# (เตยทะเล), a round leafy bush, beach morning glory creeping on the sand (ผักบุ้งทะเล), a dry beach-grass tuft, a fern.
# Same scale as the palms (STUDS 4.5, user chose "A ขนาดตอนนี้" 2026-12-12). No sand base: they stand on Terrain.
# Wrappers: seaalmond.py seaalmondsmall.py screwpine.py beachbush.py beachvine.py beachgrass.py beachfern.py
import os, sys, math, random
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import landkit as L
from mathutils import Vector

STUDS = 4.5
PALETTE = dict(TK='8a7c6c', T2='766858', T3='9e9080', TD='5e5246',
               G1='4e9a3a', G2='6cb84a', G3='3c7e30', G4='2e6426', LL='8cc85a',
               RF='d8402a', OF='e8802a',
               PB='7a5232', P2='5e3e24', P3='94683e', PG='3a8a3a', PL='5aa84a', PD='2c6a2c', FO='e88a2a', F2='c8661a',
               FL='c050b0', F3='e488d4', FW='f4ecd8', VS='4a8a34',
               GR='b4a85a', GS='8e8a44', GG='6a9a3a')
GLOW = set()
C, S = math.cos, math.sin


# ---------- sea almond: trunk + tiers of flat leaf pads on stepped branches ----------
def almond_plan(big):
    rng = random.Random(7 if big else 11)
    H = 2.6 if big else 2.4
    tiers = ([(2.9, 2.6, 6, 0), (3.7, 1.9, 6, 30), (4.5, 1.2, 5, 10), (5.2, 0.0, 1, 0)] if big else
             [(2.8, 1.5, 5, 20), (3.6, 1.0, 4, 60), (4.3, 0.0, 1, 0)])
    pads = []
    for ti, (z, r, n, yaw0) in enumerate(tiers):
        for i in range(n):
            a = math.radians(yaw0 + 360 * i / n + rng.uniform(-14, 14))
            rr = r * rng.uniform(0.85, 1.05)
            size = (2.0 if big else 1.6) * (1.0 - 0.1 * ti) * rng.uniform(0.9, 1.1)
            pads.append((rr * C(a), rr * S(a), z + rng.uniform(-0.15, 0.15), size, ti, i))
    nb = 4 if big else 3
    bones = [('root', (0, 0, 0), (0, 0, 0.3), None), ('trunk', (0, 0, 0), (0, 0, H), 'root')]
    for b in range(nb):
        a = math.radians(45 + 360 * b / nb)
        bones.append(('branch%d' % b, (0, 0, H), (C(a) * 1.5, S(a) * 1.5, H + 1.2), 'trunk'))
    bones.append(('top', (0, 0, H), (0, 0, H + 2.5), 'trunk'))
    def bone_of(x, y, r):
        if r < 0.3:
            return 'top'
        a = (math.degrees(math.atan2(y, x)) - 45) % 360
        return 'branch%d' % int(((a + 180 / nb) % 360) // (360 / nb))
    return H, pads, bones, bone_of


def leaf_pad(K, x, y, z, s, bone, rng, keys=('G3', 'G1', 'G2', 'LL'), accents=('RF', 'OF'), n_acc=3):
    """flat leaf cluster: a dark wide bottom plate, a main layer, a lighter smaller top, notched edge tiles, accents"""
    t = 0.16
    K.span(y - s * 0.5, y + s * 0.5, x - s * 0.58, x + s * 0.58, z, z + t, keys[0], bone)
    K.span(y - s * 0.6, y + s * 0.6, x - s * 0.45, x + s * 0.45, z + 0.01, z + t + 0.01, keys[0], bone)
    K.span(y - s * 0.42, y + s * 0.42, x - s * 0.48, x + s * 0.48, z + t, z + 2 * t, keys[1], bone)
    K.span(y - s * 0.24, y + s * 0.3, x - s * 0.28, x + s * 0.22, z + 2 * t, z + 3 * t, keys[2], bone)
    for j in range(6):   # leaf tiles poking out round the rim, a hair lower
        a = j * math.tau / 6 + rng.uniform(-0.3, 0.3)
        r = s * rng.uniform(0.55, 0.68)
        cx, cy = x + r * C(a), y + r * S(a)
        e = s * 0.16
        K.span(cy - e, cy + e, cx - e, cx + e, z - 0.03, z + t - 0.03, keys[1 + j % 2], bone)
    for j in range(n_acc):
        a = rng.uniform(0, math.tau)
        r = s * rng.uniform(0.3, 0.6)
        cx, cy = x + r * C(a), y + r * S(a)
        e = s * 0.09
        K.span(cy - e, cy + e, cx - e * 1.4, cx + e * 1.4, z + t * 2 - 0.02, z + t * 2 + 0.06, accents[j % len(accents)], bone)


def build_almond(K, big):
    H, pads, _, bone_of = almond_plan(big)
    rng = random.Random(3)
    w0 = 0.7 if big else 0.5
    # trunk: two stacked blocks narrowing + bark strips + root flare buttresses
    K.span(-w0 / 2, w0 / 2, -w0 / 2, w0 / 2, 0, H * 0.55, 'TK', 'trunk')
    K.span(-w0 * 0.42, w0 * 0.42, -w0 * 0.42, w0 * 0.42, H * 0.55, H + 0.3, 'T3', 'trunk')
    K.span(-w0 * 0.2, w0 * 0.1, w0 / 2, w0 / 2 + 0.05, 0.3, H * 0.5, 'T2', 'trunk')
    K.span(-w0 / 2 - 0.05, -w0 / 2, -w0 * 0.1, w0 * 0.25, 0.5, H * 0.6, 'T2', 'trunk')
    for sx, sy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
        bx, by = sx * (w0 / 2 + 0.16), sy * (w0 / 2 + 0.16)
        hx, hy = (0.18, 0.12) if sx else (0.12, 0.18)
        K.span(by - hy, by + hy, bx - hx, bx + hx, 0, 0.5, 'TD', 'trunk')
        K.span(by * 0.8 - hy * 0.7, by * 0.8 + hy * 0.7, bx * 0.8 - hx * 0.7, bx * 0.8 + hx * 0.7, 0.5, 0.85, 'TK', 'trunk')
    # branches: from the trunk top out to each pad, stepping up (two limbs: out, then up)
    for (x, y, z, s, ti, i) in pads:
        r = math.hypot(x, y)
        b = bone_of(x, y, r)
        if r > 0.3:
            start = Vector((0, 0, min(H - 0.2 + ti * 0.5, z - 0.5)))
            knee = Vector((x * 0.55, y * 0.55, z - 0.35))
            end = Vector((x, y, z))
            wb = 0.24 - 0.04 * ti
            K.limb(start, knee, wb, wb, 'TK' if ti % 2 == 0 else 'T3', b, 0.12)
            K.limb(knee, end, wb * 0.8, wb * 0.8, 'T3', b, 0.1)
        else:
            K.limb((0, 0, H), (0, 0, z), 0.3, 0.3, 'TK', b)
        leaf_pad(K, x, y, z, s, b, rng, n_acc=3 if s > 1 else 2)


def almond_clips(big):
    _, _, bones, _ = almond_plan(big)
    br = [b[0] for b in bones if b[0].startswith('branch') or b[0] == 'top']
    def idle(f, L=120, amp=1.0):
        ph = math.tau * f / L
        p = {'trunk': (0.3 * amp * S(ph), 0.5 * amp * S(ph + 0.6), 0)}
        for i, b in enumerate(br):
            p[b] = (1.6 * amp * S(ph * 2 + i * 1.3), 1.2 * amp * S(ph + i), 0)
        return p
    return {'Idle': (120, lambda f: idle(f)), 'Gust': (90, lambda f: idle(f, 90, 2.2))}


# ---------- screw pine: stilt roots, forked trunks, spiky leaf rosettes, one orange fruit ----------
PINE_HEADS = [((0, 0, 2.2), (-0.9, 0.2, 3.5), 'headA'), ((0, 0, 2.0), (0.9, -0.1, 3.2), 'headB'),
              ((0, 0, 1.6), (0.15, 0.8, 3.9), 'headC')]


def pine_bones():
    out = [('root', (0, 0, 0), (0, 0, 0.3), None), ('trunk', (0, 0, 0), (0, 0, 2.2), 'root')]
    for a, b, n in PINE_HEADS:
        out.append((n, b, (b[0], b[1], b[2] + 0.8), 'trunk'))
    return out


def rosette(K, c, n, ln, bone, rng, keys=('PG', 'PL', 'PD')):
    """spiky leaf crown: n long narrow plates fanning out and up from c, each with a drooping tip"""
    c = Vector(c)
    for i in range(n):
        yaw = math.tau * i / n + rng.uniform(-0.2, 0.2)
        up = rng.uniform(0.15, 0.85) if i % 3 else rng.uniform(0.9, 1.3)
        d = Vector((C(yaw) * C(up), S(yaw) * C(up), S(up)))
        l1 = ln * rng.uniform(0.75, 1.0)
        mid = c + d * l1 * 0.6
        tip = mid + Vector((d.x, d.y, d.z - 0.9)).normalized() * l1 * 0.45
        k = keys[i % len(keys)]
        L.plate(K, c, mid, 0.14, 0.05, k, bone, extend=0.04)
        L.plate(K, mid, tip, 0.1, 0.05, k, bone, extend=0.02)
    K.span(c.y - 0.16, c.y + 0.16, c.x - 0.16, c.x + 0.16, c.z - 0.12, c.z + 0.12, 'PD', bone)


def build_pine(K):
    rng = random.Random(5)
    # stilt roots: from the trunk at 1.1-1.4 m down and out to the sand, with a little foot each
    for i in range(7):
        a = math.tau * i / 7 + 0.3
        top = Vector((0.12 * C(a), 0.12 * S(a), 1.0 + 0.1 * (i % 3)))
        knee = Vector((0.5 * C(a), 0.5 * S(a), 0.55))
        foot = Vector((0.85 * C(a + 0.15), 0.85 * S(a + 0.15), 0.0))
        K.limb(top, knee, 0.11, 0.11, 'PB' if i % 2 else 'P3', 'trunk', 0.06)
        K.limb(knee, foot, 0.1, 0.1, 'PB', 'trunk', 0.06)
        K.span(foot.y - 0.08, foot.y + 0.08, foot.x - 0.08, foot.x + 0.08, 0, 0.06, 'P2', 'trunk')
    K.limb((0, 0, 0.9), (0, 0, 2.2), 0.28, 0.28, 'PB', 'trunk')
    for z in (1.3, 1.7, 2.05):   # leaf-scar rings
        K.span(-0.16, 0.16, -0.16, 0.16, z, z + 0.05, 'P2', 'trunk')
    for a, b, n in PINE_HEADS:
        a, b = Vector(a), Vector(b)
        mid = a + (b - a) * 0.5 + Vector((0, 0, 0.15))
        K.limb(a, mid, 0.2, 0.2, 'PB', 'trunk', 0.08)
        K.limb(mid, b, 0.17, 0.17, 'P3', n, 0.08)
        for u in (0.3, 0.65):
            p = a + (b - a) * u
            K.span(p.y - 0.12, p.y + 0.12, p.x - 0.12, p.x + 0.12, p.z, p.z + 0.04, 'P2', n if u > 0.5 else 'trunk')
        rosette(K, b, 13, 1.15, n, rng)
    # the fruit hangs under head B: stacked orange blocks with a darker grid of facets
    hb = Vector(PINE_HEADS[1][1]) + Vector((0.35, -0.25, -0.75))
    K.limb(Vector(PINE_HEADS[1][1]) + Vector((0.1, -0.05, -0.1)), hb + Vector((0, 0, 0.3)), 0.05, 0.05, 'P2', 'headB')
    for zi, (h, w) in enumerate(((0.1, 0.22), (0.16, 0.34), (0.16, 0.38), (0.14, 0.32), (0.1, 0.2))):
        z = hb.z - 0.33 + sum(r[0] for r in ((0.1, 0.22), (0.16, 0.34), (0.16, 0.38), (0.14, 0.32))[:zi])
        K.span(hb.y - w / 2, hb.y + w / 2, hb.x - w / 2, hb.x + w / 2, z, z + h, 'FO' if zi % 2 else 'F2', 'headB')
        if zi in (1, 2, 3):
            e = w / 2 + 0.012
            for sg in (-1, 1):
                K.span(hb.y + sg * e - 0.012, hb.y + sg * e + 0.012, hb.x - 0.04, hb.x + 0.04, z + 0.03, z + h - 0.03, 'F2', 'headB')
                K.span(hb.y - 0.04, hb.y + 0.04, hb.x + sg * e - 0.012, hb.x + sg * e + 0.012, z + 0.03, z + h - 0.03, 'F2', 'headB')


def pine_clips():
    def idle(f, L=120, amp=1.0):
        ph = math.tau * f / L
        p = {'trunk': (0.4 * amp * S(ph), 0.6 * amp * S(ph + 0.8), 0)}
        for i, (_, _, n) in enumerate(PINE_HEADS):
            p[n] = (3 * amp * S(2 * ph + i * 2), 2.5 * amp * S(ph + i), 2 * amp * S(ph * 2 + i))
        return p
    return {'Idle': (120, lambda f: idle(f)), 'Gust': (90, lambda f: idle(f, 90, 2.0))}


# ---------- round bush: a stepped dome of leaf blocks studded with clover leaf tiles ----------
def build_bush(K):
    rng = random.Random(9)
    R, Z0, ZH = 1.45, 0.0, 2.0   # a squashed lumpy dome
    n = 9
    for i in range(n):
        z0 = Z0 + ZH * i / n
        z1 = Z0 + ZH * (i + 1) / n
        u = (z0 + z1) / 2 / ZH
        r = R * math.sqrt(max(0.05, 1 - (u * 1.05) ** 2)) * (1.0 if i else 0.9)
        k = ('G4', 'G4', 'G3', 'G3', 'G1', 'G1', 'G2', 'G2', 'LL')[i]
        bone = 'leaves' if i else 'base'
        K.span(-r * 0.86, r * 0.86, -r, r, z0, z1, k, bone)
        K.span(-r, r, -r * 0.86, r * 0.86, z0 + 0.005, z1 - 0.005, k, bone)
        K.span(-r * 0.66, r * 0.66, -r * 1.06, r * 1.06, z0 + 0.01, z1 - 0.01, k, bone) if i < 6 else None
    # lumps: smaller domes pushing out of the sides so the outline is not a cake
    for j in range(7):
        a = j * math.tau / 7 + rng.uniform(-0.2, 0.2)
        cz = rng.uniform(0.5, 1.2)
        rr = rng.uniform(0.45, 0.6)
        cx, cy = 1.05 * C(a), 1.05 * S(a)
        for q in range(3):
            w = rr * (1, 0.8, 0.5)[q]
            zz = cz - rr * 0.6 + q * rr * 0.45
            K.span(cy - w, cy + w, cx - w, cx + w, zz, zz + rr * 0.45, ('G3', 'G1', 'G2')[q], 'leaves')
    # clover tiles all over the surface: little 4-leaf crosses standing proud of the dome
    for j in range(110):
        z = rng.uniform(0.2, 1.95)
        u = z / ZH
        r = R * math.sqrt(max(0.0, 1 - (u * 1.05) ** 2)) + rng.uniform(0.0, 0.25)
        a = rng.uniform(0, math.tau)
        x, y = r * C(a), r * S(a)
        k = 'LL' if z > 1.5 else ('G2' if rng.random() < 0.55 else 'G1')
        e = rng.uniform(0.13, 0.19)
        K.span(y - e, y + e, x - e * 0.45, x + e * 0.45, z - 0.07, z + 0.07, k, 'leaves')
        K.span(y - e * 0.45, y + e * 0.45, x - e, x + e, z - 0.07, z + 0.07, k, 'leaves')


# ---------- beach morning glory: runners on the sand, round leaves, purple trumpets ----------
VINE_FLOWERS = []


def build_vine(K):
    VINE_FLOWERS.clear()
    rng = random.Random(4)
    runs = [((-1.8, -0.4), (-0.6, -0.9), (0.6, -0.3), (1.8, -0.7)),
            ((-1.5, 0.6), (-0.3, 0.2), (0.7, 0.8), (1.7, 0.4)),
            ((-0.6, -0.9), (-0.9, 0.1), (-0.3, 0.2)),
            ((0.6, -0.3), (0.9, 0.5), (0.7, 0.8))]
    flowers = 0
    for run in runs:
        for (a, b) in zip(run, run[1:]):
            A, B = Vector((a[0], a[1], 0.04)), Vector((b[0], b[1], 0.04))
            L.plate(K, A, B, 0.07, 0.06, 'VS', 'vine', extend=0.05)
            n = int((B - A).length / 0.32)
            for i in range(n):
                p = A + (B - A) * ((i + 0.5) / n)
                side = Vector((-(B - A).y, (B - A).x, 0)).normalized() * (0.18 if i % 2 else -0.18)
                c = p + side
                e = rng.uniform(0.12, 0.15)
                k = 'G1' if i % 3 else 'G2'
                K.span(c.y - e, c.y + e, c.x - e * 0.75, c.x + e * 0.75, 0.02, 0.08, k, 'vine')
                K.span(c.y - e * 0.75, c.y + e * 0.75, c.x - e, c.x + e, 0.02, 0.08, k, 'vine')
                if i % 3 == 1 and flowers < 7:
                    flowers += 1
                    f = p - side * 0.9
                    VINE_FLOWERS.append((f.x, f.y, 0.06))
                    fb = f'flower{flowers}'
                    K.span(f.y - 0.11, f.y + 0.11, f.x - 0.11, f.x + 0.11, 0.06, 0.2, 'FL', fb)
                    K.span(f.y - 0.15, f.y + 0.15, f.x - 0.07, f.x + 0.07, 0.2, 0.26, 'F3', fb)
                    K.span(f.y - 0.07, f.y + 0.07, f.x - 0.15, f.x + 0.15, 0.2, 0.26, 'F3', fb)
                    K.span(f.y - 0.04, f.y + 0.04, f.x - 0.04, f.x + 0.04, 0.26, 0.27, 'FW', fb)


# ---------- beach grass: a tuft of tall thin blades, dry gold to green ----------
GRASS_BONES = ['grass0', 'grass1', 'grass2']


def build_grass(K):
    rng = random.Random(8)
    for i in range(34):
        a = rng.uniform(0, math.tau)
        r = rng.uniform(0, 0.55)
        base = Vector((r * C(a), r * S(a), 0))
        lean = Vector((C(a) * rng.uniform(0.1, 0.35), S(a) * rng.uniform(0.1, 0.35), 1)).normalized()
        h = rng.uniform(0.7, 1.25)
        mid = base + lean * h * 0.55
        tip = mid + (lean + Vector((C(a) * 0.4, S(a) * 0.4, 0))).normalized() * h * 0.45
        k = ('GR', 'GS', 'GG')[i % 3]
        b = GRASS_BONES[i % 3]
        K.limb(base, mid, 0.06, 0.04, k, b, 0.03)
        K.limb(mid, tip, 0.045, 0.03, k, b, 0.02)


# ---------- fern: a rosette of arching fronds with leaflets ----------
FERN = [(i * 360 / 9 + (12 if i % 2 else 0), 1.5 + 0.25 * (i % 3)) for i in range(9)]


def fern_frond(K, yaw, ln, bone, n=9):
    """fern frond: a thin rib arching up and over, leaflets (pinnae) both sides, longest in the middle, shorter at the tip"""
    y = math.radians(yaw)
    d = Vector((C(y), S(y), 0))
    side = Vector((-S(y), C(y), 0))
    pts = []
    for i in range(n + 1):
        u = i / n
        pts.append(Vector((0, 0, 0.12)) + d * (ln * u) + Vector((0, 0, ln * (1.7 * u - 1.75 * u * u))))
    for i in range(n):
        a, b = pts[i], pts[i + 1]
        L.plate(K, a, b, 0.07, 0.06, 'G4', bone, extend=0.04)
        if i == 0:
            continue
        u = (i + 0.5) / n
        pl = 0.32 * math.sin(math.pi * min(1.0, u * 1.1)) + 0.08
        m = (a + b) / 2
        tang = (b - a).normalized()
        for sg in (1, -1):
            out = (side * sg + tang * 0.35).normalized()
            tip = m + out * pl + Vector((0, 0, -0.05))
            L.plate(K, m, tip, 0.13 * (1 - 0.4 * u) + 0.05, 0.04, ('G1', 'G2')[(i + (sg > 0)) % 2], bone)


def build_fern(K):
    for i, (yaw, ln) in enumerate(FERN):
        fern_frond(K, yaw, ln, 'fern%d' % i)
    K.span(-0.16, 0.16, -0.16, 0.16, 0, 0.18, 'G4', 'root')


def fern_bones():
    out = [('root', (0, 0, 0), (0, 0, 0.3), None)]
    for i, (yaw, ln) in enumerate(FERN):
        a = math.radians(yaw)
        out.append(('fern%d' % i, (0, 0, 0.12), (C(a) * 0.5, S(a) * 0.5, 0.5), 'root'))
    return out


def sway_clips(bones, amp=3.0, fronds=None):
    def idle(f, L=90, k=1.0):
        ph = math.tau * f / L
        p = {}
        for i, b in enumerate(bones):
            if fronds:
                y = math.radians(fronds[i])
                w = amp * k * S(2 * ph + i * 1.9)
                p[b] = (-S(y) * w, C(y) * w, 0)
            else:
                p[b] = (amp * k * S(ph + i * 1.2), amp * k * 0.7 * S(2 * ph + i), 0)
        return p
    return {'Idle': (90, lambda f: idle(f)), 'Gust': (60, lambda f: idle(f, 60, 2.0))}

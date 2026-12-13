# ต้นมะพร้าวริมหาด (set M) — ref: design/refs/land/M-palms.jpg (approved 2026-12-12): tall straight palm, leaning palm,
# short stubby palm, twin palm from one foot, fallen coconuts with a dry frond. Stacked grey-brown trunk blocks with
# ring bands, a bud of plate-fronds stepping out and drooping, a cluster of green and brown coconuts under the crown.
# Wrappers: palmtall.py palmlean.py palmshort.py palmtwin.py coconutsfallen.py. No sand base (Terrain beach in game).
# Bones: <p>_trunk1 (foot -> mid), <p>_trunk2 (mid -> top), <p>_crown, one bone per frond <p>_f<i> -> sway in the wind.
import os, sys, math
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import landkit as L

STUDS = 4.5   # x1.5 game scale for big things (same as Pier): a 7 m palm stands ~31 studs
PALETTE = dict(TR='9c8e7e', T2='8a7c6c', T3='afa190', TB='7c7062', TF='7c6f60',
               G1='5cb43c', G2='7cc850', G3='459a30', G4='357c28', GB='6b4a2a',
               NG='a6c23a', NH='c4d65a', NB='8a4f26', ND='5a3419', DF='c8a46a', D2='a8844e')
GLOW = set()

# palm specs: trunk bezier (p0, p1, p2), segments, widths, crown size, frond tiers, coconuts
SPECS = {
    'tall': dict(p=((0, 0, 0), (0.18, 0, 3.2), (0.4, 0, 6.3)), n=11, w=(0.66, 0.46), cr=0.32,
                 outer=(8, 3.6, 18, 44, 10), inner=(4, 2.4, 40, 40, 46), nuts=6, flare=(0.95, 0.34)),
    'lean': dict(p=((0, 0, 0), (2.4, 0, 1.3), (3.7, 0, 5.0)), n=11, w=(0.66, 0.46), cr=0.32,
                 outer=(8, 3.4, 18, 44, 25), inner=(4, 2.3, 40, 40, 70), nuts=5, flare=(0.95, 0.3)),
    'short': dict(p=((0, 0, 0), (0, 0, 1.4), (0.08, 0, 2.7)), n=5, w=(0.95, 0.78), cr=0.36,
                  outer=(7, 2.6, 32, 34, 0), inner=(4, 2.0, 55, 30, 36), nuts=4, flare=(1.25, 0.5)),
    'twinA': dict(p=((-0.35, 0, 0), (-0.45, 0, 3.4), (-0.6, 0, 6.6)), n=11, w=(0.62, 0.42), cr=0.28,
                  outer=(7, 3.2, 18, 44, 5), inner=(3, 2.2, 40, 40, 60), nuts=5, flare=None),
    'twinB': dict(p=((0.35, 0, 0), (1.1, 0, 2.2), (2.8, 0, 4.2)), n=8, w=(0.56, 0.4), cr=0.26,
                  outer=(7, 2.8, 18, 44, 40), inner=(3, 2.0, 40, 40, 95), nuts=4, flare=None),
}


def plan(key, pre):
    """bones + frond list for one palm (deterministic, used by both BONES and build)"""
    s = SPECS[key]
    pts = L.curve(*s['p'], s['n'])
    mid = pts[s['n'] // 2]
    top = pts[-1]
    bones = [(pre + '_trunk1', pts[0], mid, 'root'), (pre + '_trunk2', mid, top, pre + '_trunk1'),
             (pre + '_crown', top, (top[0], top[1], top[2] + 0.4), pre + '_trunk2')]
    fr = []
    for tier, (cnt, ln, rise, droop, yaw0) in (('o', s['outer']), ('i', s['inner'])):
        for i in range(cnt):
            yaw = yaw0 + 360 * i / cnt + (7 if i % 2 else -5)
            name = '%s_f%s%d' % (pre, tier, i)
            d = (math.cos(math.radians(yaw)), math.sin(math.radians(yaw)))
            z = top[2] + (0.1 if tier == 'o' else 0.2)
            base = (top[0] + d[0] * s['cr'] * 0.6, top[1] + d[1] * s['cr'] * 0.6, z)
            tip = (base[0] + d[0] * ln * 0.5, base[1] + d[1] * ln * 0.5, base[2])
            fr.append((name, tier, yaw, ln, rise, droop, base))
            bones.append((name, base, tip, pre + '_crown'))
    return pts, top, bones, fr


def build_palm(K, key, pre):
    s = SPECS[key]
    pts, top, _, fr = plan(key, pre)
    half = s['n'] // 2
    flare = (s['flare'][0], s['flare'][1], 'TF') if s['flare'] else None
    L.trunk(K, pts, s['w'][0], s['w'][1], ('TR', 'T3', 'TR', 'T2'), 'TB',
            lambda i: pre + ('_trunk1' if i < half else '_trunk2'), flare)
    L.crown(K, top, s['cr'], ('GB', 'G4', 'TB'), pre + '_crown')
    for name, tier, yaw, ln, rise, droop, base in fr:
        if tier == 'o':   # long outer frond: rises, runs level, folds down at the tip
            f = (0.17, 0.24, 0.23, 0.2, 0.16)
            L.frond(K, base, yaw, (-rise, 4, droop * 0.5, droop, droop * 1.45), [ln * x for x in f],
                    (0.44, 0.74, 0.8, 0.64, 0.4), ('G1', 'G2', 'G1', 'G3', 'G1'), name, rib='G4')
        else:             # shorter inner frond, steeper up
            f = (0.24, 0.28, 0.26, 0.22)
            L.frond(K, base, yaw, (-rise, -rise * 0.3, droop * 0.5, droop), [ln * x for x in f],
                    (0.4, 0.64, 0.6, 0.38), ('G2', 'G1', 'G2', 'G1'), name, rib='G3')
    # coconuts hang in a ring under the crown, green and brown mixed
    n = s['nuts']
    for i in range(n):
        a = math.radians(20 + 360 * i / n)
        r = s['cr'] + 0.16
        z = top[2] - 0.5 - (0.2 if i % 2 else 0)
        green = i % 3 != 2
        L.nut(K, (top[0] + r * math.cos(a), top[1] + r * math.sin(a), z), 0.44 if green else 0.4,
              'NG' if green else 'NB', 'NH' if green else 'ND', pre + '_crown')


def bones_for(keys_pres):
    out = [('root', (0, 0, 0), (0, 0, 0.3), None)]
    for key, pre in keys_pres:
        out += plan(key, pre)[2]
    return out


def clips_for(keys_pres):
    trunk, fronds = [], []
    for key, pre in keys_pres:
        trunk += [(pre + '_trunk1', 0.6), (pre + '_trunk2', 1.2), (pre + '_crown', 1.6)]
        fronds += [(name, yaw, 5.0 if tier == 'o' else 3.5) for name, tier, yaw, *_ in plan(key, pre)[3]]
    return {'Idle': (120, lambda f: L.wind(f, 120, trunk, fronds, amp=1.0)),
            'Gust': (90, lambda f: L.wind(f, 90, trunk, fronds, amp=1.6, gust=1.2))}


def build_fallen(K):
    """three brown coconuts and a dry frond on the sand"""
    for (x, y, s) in ((-0.55, -0.1, 0.36), (0.05, 0.35, 0.34), (-0.1, -0.55, 0.32)):
        L.nut(K, (x, y, s * 0.55), s, 'NB', 'ND', 'nuts')
    # dry frond: a rib lying on the sand with thin leaflets angled back on both sides
    a, b = (0.2, -0.3, 0.05), (2.0, 0.5, 0.12)
    L.plate(K, a, b, 0.09, 0.07, 'D2', 'frond')
    import mathutils
    A, B = mathutils.Vector(a), mathutils.Vector(b)
    d = (B - A).normalized()
    side = mathutils.Vector((-d.y, d.x, 0))
    for i in range(1, 9):
        p = A + (B - A) * (i / 9.5)
        ln = 0.55 * (1 - 0.06 * i)
        for sg in (1, -1):
            q = p + (side * sg * 0.85 - d * 0.5).normalized() * ln
            q.z = 0.04 + 0.03 * ((i + (sg > 0)) % 2)
            L.plate(K, p, q, 0.06, 0.035, 'DF' if (i + (sg > 0)) % 2 else 'D2', 'frond')

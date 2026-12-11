# ร้าน Lv2 เพิงไม้ — ref: design/refs/shop/I-shop-levels.jpeg (2nd): a raised bamboo hut with a blue corrugated gable
# roof, bamboo railing, front steps, lanterns at the front corners; outside, two wooden tables with crate seats.
import sys, math
sys.path.insert(0, 'D:/Roblox/food/models')
from shopkit import floor, table, lantern, rail, roof
S, TAU = math.sin, math.tau

NAME = 'Shop2'
STUDS = 4.5  # x1.5 game scale for buildings (user 2026-12-10 picked B); real-scale value was 3.0; hut 2.8 x 2.4 m, 3.3 m to the ridge
PALETTE = dict(W1='c9925a', W2='b07a46', W3='8f5f33', W4='6e4526', NL='8d929b', BM='d8c25a', B2='b89f3c', B3='8f7a2a',
               BL='4f7fb8', BU='3f6a9c', RD='e04a3a', LT='ffd27a', BK='2a2c31', ME='a8adb5', CL='f0e2b0', WH='f4f1e8',
               GN='4f9a4a', G2='6fbe5a', CR='a8743f', C2='8a5a2e', TN='e8d2a0', JR='c8783a')
GLOW = {'LT'}
HX0, HX1, HY0, HY1, FZ, EZ = -1.6, 1.2, -0.6, 1.6, 0.5, 2.3    # hut floor box, floor height, eave height
BONES = [('root', (0, 0, 0), (0, 0, 0.3), None),
         ('lanL', (HX0 + 0.1, HY0 - 0.15, EZ - 0.05), (HX0 + 0.1, HY0 - 0.15, EZ - 0.4), 'root'),
         ('lanR', (HX1 - 0.1, HY0 - 0.15, EZ - 0.05), (HX1 - 0.1, HY0 - 0.15, EZ - 0.4), 'root'),
         ('cloth', (-0.2, HY0 - 0.02, EZ - 0.1), (-0.2, HY0 - 0.02, EZ - 0.4), 'root')]
PREVIEW = dict(target=(0, 0.2, 1.3), ortho=5.0, shots=[('Busy', 20)], loop='Idle')


def bamboo(span, x, y, z0, z1, bone, w=0.06):
    """bamboo pole: segments with darker node rings every 0.35 m"""
    z = z0
    while z < z1 - 1e-6:
        z2 = min(z + 0.35, z1)
        span(y - w, y + w, x - w, x + w, z, z2 - 0.02, 'BM', bone)
        span(y - w - 0.01, y + w + 0.01, x - w - 0.01, x + w + 0.01, z2 - 0.02, z2, 'B3', bone)
        z = z2


def build(K):
    span = K.span
    # stilts + corner posts (bamboo), a floor of planks, bamboo floor edge
    for x in (HX0, HX1):
        for y in (HY0, HY1):
            bamboo(span, x, y, 0.0, EZ + 0.1, 'root', 0.07)
    for x in (-0.2,):
        for y in (HY0, HY1):
            bamboo(span, x, y, 0.0, FZ, 'root', 0.06)
    floor(span, HX0, HX1, HY0, HY1, FZ, 'root')
    span(HY0 - 0.05, HY0, HX0, HX1, FZ - 0.12, FZ, 'B2', 'root')
    span(HY1, HY1 + 0.05, HX0, HX1, FZ - 0.12, FZ, 'B2', 'root')
    # railing (bamboo look) on the sides and front, gap for the steps in the middle front
    rail(span, 'y', HY0, HY1, HX0, FZ, FZ + 0.75, 'root', k='BM', kp='B2', gap=0.14)
    rail(span, 'y', HY0, HY1, HX1, FZ, FZ + 0.75, 'root', k='BM', kp='B2', gap=0.14)
    rail(span, 'x', HX0, -0.6, HY0, FZ, FZ + 0.75, 'root', k='BM', kp='B2', gap=0.14)
    rail(span, 'x', 0.2, HX1, HY0, FZ, FZ + 0.75, 'root', k='BM', kp='B2', gap=0.14)
    # back wall of woven bamboo (alternating mats) with a shelf of jars
    for i in range(14):
        x0 = HX0 + i * (HX1 - HX0) / 14
        for j in range(5):
            z0 = FZ + j * 0.36
            span(HY1 - 0.04, HY1, x0, x0 + (HX1 - HX0) / 14, z0, z0 + 0.36, 'B2' if (i + j) % 2 else 'BM', 'root')
    span(HY1 - 0.3, HY1 - 0.04, HX0 + 0.2, HX1 - 0.2, FZ + 1.2, FZ + 1.24, 'W3', 'root')
    for i, k in enumerate(('JR', 'CL', 'RD', 'JR', 'GN', 'CL')):
        x = HX0 + 0.3 + i * 0.4
        span(HY1 - 0.24, HY1 - 0.1, x, x + 0.14, FZ + 1.24, FZ + 1.44, k, 'root')
        span(HY1 - 0.22, HY1 - 0.12, x + 0.02, x + 0.12, FZ + 1.44, FZ + 1.48, 'W4', 'root')
    # serving counter inside at the back, with a wok and plates
    span(HY1 - 0.7, HY1 - 0.1, HX0 + 0.1, HX0 + 1.4, FZ, FZ + 0.85, 'W2', 'root')
    span(HY1 - 0.72, HY1 - 0.08, HX0 + 0.08, HX0 + 1.42, FZ + 0.85, FZ + 0.9, 'W1', 'root')
    for i in range(3):
        span(HY1 - 0.71, HY1 - 0.7, HX0 + 0.15 + i * 0.42, HX0 + 0.5 + i * 0.42, FZ + 0.15, FZ + 0.75, 'W3', 'root')
    span(HY1 - 0.55, HY1 - 0.25, HX0 + 0.3, HX0 + 0.65, FZ + 0.9, FZ + 1.0, 'BK', 'root')
    span(HY1 - 0.5, HY1 - 0.3, HX0 + 0.9, HX0 + 1.2, FZ + 0.9, FZ + 0.95, 'WH', 'root')
    # steps up the front
    for s in range(2):
        z = FZ * (s + 1) / 2
        span(HY0 - 0.32 * (2 - s), HY0 - 0.32 * (1 - s), -0.6, 0.2, z - 0.05, z, 'W1', 'root')
        span(HY0 - 0.32 * (2 - s), HY0 - 0.32 * (1 - s), -0.6, -0.54, 0.0, z - 0.05, 'W3', 'root')
        span(HY0 - 0.32 * (2 - s), HY0 - 0.32 * (1 - s), 0.14, 0.2, 0.0, z - 0.05, 'W3', 'root')
    # roof: rafters, blue corrugated gable with alternating ribs, ridge cap
    for x in (HX0, -0.2, HX1):
        span(HY0 - 0.35, HY1 + 0.35, x - 0.04, x + 0.04, EZ, EZ + 0.08, 'B3', 'root')
    roof(span, HX0 - 0.15, HX1 + 0.15, HY0 - 0.45, HY1 + 0.45, EZ + 0.08, 0.9, 9, 'BL', 'BU', 'root')
    span((HY0 + HY1) / 2 - 0.1, (HY0 + HY1) / 2 + 0.1, HX0 - 0.2, HX1 + 0.2, EZ + 0.98, EZ + 1.04, 'BU', 'root')
    # gable ends: triangle of bamboo mat under the roof, front and back
    for i in range(8):
        z0 = EZ + 0.08 + i * 0.1
        inset = (HY1 - HY0 + 0.9) / 2 * (i + 1) / 9
        span(HY0 - 0.45 + inset, HY1 + 0.45 - inset, HX0 - 0.04, HX0, z0, z0 + 0.1, 'B2' if i % 2 else 'BM', 'root')
        span(HY0 - 0.45 + inset, HY1 + 0.45 - inset, HX1, HX1 + 0.04, z0, z0 + 0.1, 'B2' if i % 2 else 'BM', 'root')
    # lanterns on the front corners + a short banner cloth over the steps
    lantern(span, HX0 + 0.1, HY0 - 0.15, EZ - 0.05, 'lanL', frame='W4')
    lantern(span, HX1 - 0.1, HY0 - 0.15, EZ - 0.05, 'lanR', frame='W4')
    span(HY0 - 0.04, HY0, -0.6, 0.2, EZ - 0.12, EZ - 0.05, 'W3', 'root')
    for i in range(4):
        x0 = -0.58 + i * 0.2
        span(HY0 - 0.03, HY0 - 0.01, x0, x0 + 0.18, EZ - 0.42, EZ - 0.12, 'RD' if i % 2 == 0 else 'WH', 'cloth')
    # outside on the right: two tables with fish-crate seats
    for tx, ty in ((2.0, -0.2), (2.0, 1.2)):
        table(span, tx, ty, 'root', w=0.75, d=0.65)
        for cx in (tx - 0.6, tx + 0.6):
            span(ty - 0.18, ty + 0.18, cx - 0.2, cx + 0.2, 0.0, 0.4, 'CR', 'root')
            span(ty - 0.185, ty + 0.185, cx - 0.205, cx + 0.205, 0.36, 0.4, 'C2', 'root')
            span(ty - 0.185, ty - 0.18, cx - 0.12, cx + 0.12, 0.12, 0.28, 'C2', 'root')
    # detail level C: water jar by the steps, a broom on the side, a rice sack under the floor, a towel on the rail
    span(HY0 - 0.5, HY0 - 0.2, 0.45, 0.75, 0.0, 0.45, 'JR', 'root')
    span(HY0 - 0.46, HY0 - 0.24, 0.49, 0.71, 0.45, 0.5, 'C2', 'root')
    K.limb((HX0 - 0.1, 0.6, 0.0), (HX0 - 0.1, 0.9, 1.2), 0.03, 0.03, 'W3', 'root')
    span(0.45, 0.75, HX0 - 0.18, HX0 - 0.02, 0.0, 0.25, 'TN', 'root')
    span(0.2, 0.6, -1.2, -0.7, 0.0, 0.4, 'TN', 'root')
    span(0.3, 0.5, HX1 + 0.04, HX1 + 0.06, FZ + 0.45, FZ + 0.75, 'WH', 'root')


def idle(f):   # lanterns swing out of step, the banner cloth ripples
    ph = TAU * f / 100
    return {'lanL': (7 * S(ph), 0, 4 * S(ph * 2)), 'lanR': (6 * S(ph + 1.7), 0, 4 * S(ph * 2 + 1)),
            'cloth': (-10 * (0.5 + 0.5 * S(ph * 2)), 0, 0)}


def busy(f):   # click: a sea breeze through the hut, everything swings wider then settles
    u = f / 60
    d = idle(f)
    k = S(math.pi * u)
    d['lanL'] = (20 * k * S(TAU * u * 2), 0, 8 * k)
    d['lanR'] = (18 * k * S(TAU * u * 2 + 1), 0, -8 * k)
    d['cloth'] = (-40 * k, 0, 0)
    return d


CLIPS = {'Idle': (100, idle), 'Busy': (60, busy)}

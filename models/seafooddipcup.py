# ถ้วยน้ำจิ้มซีฟู้ด (เบต้าร้านย่าง): chunk 3 of the seafood dip set (ref design/refs/food/seafood-dip-set.jpg, the three cream
# cups under the pot; blend-states-v2 panel 5). Cream stud cup: small foot, a row of slope panels curving in to the foot,
# near-upright wall panels, a flat rim of curved tiles with two studs each, a studded floor inside. The friend's DipCup
# (tableware.build_dip_cup: white with a blue band, fish sauce) is a different cup, so it is only the style reference.
# Units metres at real size, Z up, front = -Y. STUDS 6.0 = x2 hand-held, like tableware.py. Plain math only.
# Bones the game drives: sauce (hide = empty cup, scale Z = level, pivot on the floor). Same dip as DipPot.sauce().
import math, os, random, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import tableware as T
from tableware import disc, ring
from idlekit import bone
from dipblender import _CapLen

NAME = 'SeafoodDipCup'
STUDS = T.STUDS
PALETTE = dict(C1='e8dfc6', C2='d6cbad', C3='a89a7a', S1='c3c845', S2='93ab2c', S3='6f9a2a', SY='e6d25a', SG='f5eec6',
               SR='d2382c')   # C1 tiles and panels, C2 slope row + foot (ref shades them darker), C3 seams; S* the dip (DipPot)
GLOW = set()
NOSTUD = ('S1', 'S2', 'S3', 'SY', 'SG', 'SR')

N, OFF = 10, 9                  # ten panels round (ref); offset so no panel sits square to the axes (no coplanar faces)
T_W = 0.006                     # panel thickness
FT = 0.0175                     # floor top = third base layer's top (ref: shallow inside, studded floor in view)
ZS = 0.036                      # full dip level (rim tiles 0.04-0.046)
BONES = T.BONES + [bone('sauce', (0, 0, FT))]
PREVIEW = dict(target=(0, 0, 0.022), ortho=0.15, pitch=30, shots=[])


def panels(K, r0, z0, r1, z1, k, pad=0.002):
    """N flat panels whose inner face runs from (r0, z0) up to (r1, z1); width set at the wider end so the inner edges
    overlap and the outer edges leave a V seam (ref: gaps between the cup's plates)"""
    a = math.atan2(r1 - r0, z1 - z0)
    ln = math.hypot(r1 - r0, z1 - z0) + pad
    w = 2 * max(r0, r1) * math.tan(math.pi / N) * 1.01
    rc = (r0 + r1) / 2 + math.cos(a) * T_W / 2 + math.sin(a) * pad / 2       # pad lengthens the panel upward only
    zc = (z0 + z1) / 2 - math.sin(a) * T_W / 2 + math.cos(a) * pad / 2
    for i in range(N):
        t = math.radians(OFF + i * 360 / N)
        K.box((rc * math.cos(t), rc * math.sin(t), zc), (T_W, w, ln), k, 'root', (0, math.degrees(a), math.degrees(t)))


def cup(K):
    disc(K.span, 0.031, 0.0, 0.008, 'C2', 'root', step=0.004)                      # small flat foot (ref)
    for z0, ro in ((0.007, 0.034), (0.0105, 0.0385)):   # rounded base curving in to the foot, stacked
        ring(K.span, ro - 0.007, ro, z0, z0 + 0.0035, 'C2', 'root', step=0.003)   # like DipCup
    disc(K.span, 0.042, 0.014, FT, 'C2', 'root', step=0.003)   # third layer is the floor: no second face under the floor top
    panels(K, 0.0398, 0.016, 0.0428, 0.041, 'C1')   # bottom sunk into the floor                                   # wall
    ring(K.span, 0.046, 0.0475, 0.0415, 0.0425, 'C3', 'root', step=0.004)          # seam floor, shows only in the rim seams
    ri, ro = 0.039, 0.0515                                                        # thin ring, small overhang (ref)
    rc = (ri + ro) / 2
    for i in range(N):
        t = math.radians(OFF + i * 360 / N)
        for j in range(2):   # tile in two radial strips, each as wide as its inner edge allows: thin stepped seams, no overlap
            a, b = ri + (ro - ri) * j / 2, ri + (ro - ri) * (j + 1) / 2
            m = (a + b) / 2
            K.box((m * math.cos(t), m * math.sin(t), 0.043), (b - a, 2 * a * math.tan(math.pi / N) * 0.995, 0.004), 'C1', 'root',
                  (0, 0, math.degrees(t)))
        for d in (-8, 8):                                                          # two studs per tile
            u = t + math.radians(d)
            K.cyl((rc * math.cos(u), rc * math.sin(u), 0.0445), (rc * math.cos(u), rc * math.sin(u), 0.047), 0.0026, 'C1', 'root')
    for x in range(-3, 4):                                                         # studded floor (empty cup in the ref)
        for y in range(-3, 4):
            px, py = x * 0.0085, y * 0.0085
            if math.hypot(px, py) < 0.031:
                K.cyl((px, py, FT - 0.0005), (px, py, FT + 0.003), 0.0028, 'C1', 'root')


def sauce(K):
    disc(K.span, 0.040, FT - 0.001, 0.024, 'S1', 'sauce', step=0.004)
    disc(K.span, 0.044, 0.024, ZS, 'S1', 'sauce', step=0.004)
    rng = random.Random(79)
    keys = ['SG'] * 6 + ['SR'] * 3 + ['S2'] * 5 + ['S3'] * 4 + ['SY']
    for i in range(64):                                                            # chopped chilli, garlic, coriander on top
        rr, t = 0.037 * math.sqrt(rng.random()), rng.uniform(0, 2 * math.pi)
        k = keys[i % len(keys)]
        s = rng.uniform(0.0025, 0.0035) if k != 'SR' else rng.uniform(0.002, 0.003)
        h = s * 0.8 if k == 'SG' else 0.002
        K.box((rr * math.cos(t), rr * math.sin(t), ZS + h / 2 - 0.0005), (s, s * rng.uniform(0.6, 1.0), h), k, 'sauce', (0, 0, rng.uniform(0, 90)))


def build(K):
    K.BOXES = _CapLen(K.BOXES)
    cup(K)
    if not os.environ.get('DIPCUP_EMPTY'):   # preview only: render the empty cup of the ref (the game hides the sauce bone)
        sauce(K)


CLIPS = {'Idle': (60, lambda f: {})}

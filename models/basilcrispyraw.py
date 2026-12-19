# หมูกรอบชิ้นใหญ่ (ผัดกะเพราหมูกรอบ ของที่ซื้อมา): one slab, bubbled golden crackling on top over stripes of fat and meat.
# Ref: design/refs/food/basil-crispypork-items-r2.jpg item a (approved 2026-12-17). Round 2: built like basilporkraw.py
# (the approved pork block) - a 1 cm grid drawn in cm through basilset.Cm, one stud knob per top cell, many shades:
# a wavy stripe stack down the sides (dark meat, pink, cream fat, pink, fat, pale pink, white fat under the skin),
# a thick orange crackling skin on top with raised blistered plates, brown scorch spots and a rounded stepped rim.
# One bone, so the board can pick it up whole.
import math, os, sys
sys.path.insert(0, 'D:/Roblox/food/models')
import basilset as BS

NAME = 'BasilCrispyRaw'
STUDS = 0.06   # per cm: x2 game scale, a real 22 x 13.6 x 6.5 cm slab -> 1.3 x 0.8 x 0.4 studs
# crackling: KM main, KL light plate, KD shade, KB scorch blister, KH/KJ the studs' lit tops
# side stripes: MD deep meat, MP pink, ML pale pink, FW white fat, FC cream fat
PALETTE = dict(KM='dea040', KL='f0c060', KD='c27c2c', KB='b4682a', KR='d29234', KH='efb653', KJ='f8d27c', KS='c07630',
               MD='a8644a', MP='d8a088', ML='ecc4a8', MK='c48670', FW='f6eadc', FC='f0dcbc')
GLOW = set()
NOSTUD = set(PALETTE)   # studs are modelled knobs (basilset.pip), as on the approved pork block
BONES = BS.cm_bones([('root', (0, 0, 0), (0, 0, 0.02), None), ('slab', (0, 0, 0), (0, 0, 0.02), 'root')])
PREVIEW = dict(target=(0, 0, 3), ortho=42, pitch=40, shots=[], loop='Idle')
V = 0.01
A, B, H = 0.10, 0.066, 0.07
SKIN = 0.013   # crackling thickness


def bands(x, y):
    """the stripe stack (bottom z, colour) for one column; the boundaries wave along the slab like the ref's layers"""
    t = x * 1.0 + y * 0.6
    w = lambda a, f, p: a * math.sin(t * f + p)
    return [(0.0, 'MD'), (0.009 + w(0.002, 50, 1), 'MK'), (0.014 + w(0.002, 40, 0), 'MP'),
            (0.022 + w(0.003, 35, 2), 'FC'), (0.027 + w(0.002, 55, 1), 'MP'), (0.034 + w(0.002, 30, 3), 'ML'),
            (0.040 + w(0.002, 45, 0.5), 'FC'), (0.044 + w(0.0015, 60, 2), 'FW')]


def plate(x, y):
    """raised blistered plates of crackling on top (ref: lighter 2-4 cell patches standing proud)"""
    for cx, cy, rx, ry in ((-0.06, 0.03, 0.022, 0.014), (-0.01, 0.045, 0.016, 0.012), (0.045, 0.035, 0.022, 0.015),
                           (0.075, -0.01, 0.015, 0.02), (-0.075, -0.025, 0.018, 0.016), (0.0, -0.005, 0.02, 0.013),
                           (0.035, -0.045, 0.02, 0.012), (-0.035, -0.05, 0.014, 0.01)):
        if abs(x - cx) < rx and abs(y - cy) < ry:
            return True
    return False


def scorch(x, y):
    """brown blistered spots where the skin caught (ref: a few dark irregular blobs)"""
    for cx, cy, rx, ry in ((-0.02, 0.022, 0.014, 0.008), (0.03, 0.01, 0.012, 0.012), (0.06, -0.03, 0.01, 0.014),
                           (-0.055, 0.0, 0.008, 0.012), (0.01, -0.035, 0.014, 0.006), (-0.04, 0.045, 0.006, 0.006),
                           (0.075, 0.045, 0.008, 0.006)):
        if abs(x - cx) < rx and abs(y - cy) < ry:
            return True
    return False


def shade(x, y):
    return math.sin(x * 41 + y * 67) * math.sin(x * 19 - y * 53 + 1) > 0.3


def build(K):
    K = BS.Cm(K)
    nx, ny = int(A / V) + 1, int(B / V) + 1
    rr = lambda x, y: (abs(x / A) ** 12 + abs(y / B) ** 12) ** (1 / 12)
    out = lambda x, y, k=1: any(rr(x + dx * k * V, y + dy * k * V) > 1 for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)))
    for i in range(-nx, nx):
        for j in range(-ny, ny):
            x, y = (i + 0.5) * V, (j + 0.5) * V
            r = rr(x, y)
            if r > 1.0:
                continue
            edge = out(x, y)                             # the wall shows
            rim = edge                              # the crackling rounds over the top edge: outer ring a step lower
            top = H - (0.005 if rim else 0.0) + (0.005 if plate(x, y) and not rim else 0.0)
            if x < -0.09 and y < -0.04:
                top -= 0.004                             # a chipped front-left corner, as in the ref
            sk = top - SKIN
            if edge:   # the wall shows: the full stripe stack, then the skin
                bs = bands(x, y)
                for n, (z0, c) in enumerate(bs):
                    z1 = bs[n + 1][0] if n + 1 < len(bs) else sk
                    if z1 > z0:
                        if c in ('MP', 'ML') and shade(x, y + z0):
                            c = 'MK' if c == 'MP' else 'MP'
                        K.span(y - V / 2, y + V / 2, x - V / 2, x + V / 2, z0, min(z1, sk), c, 'slab')
                K.span(y - V / 2, y + V / 2, x - V / 2, x + V / 2, sk, sk + SKIN * 0.45, 'KS' if rim else 'KD', 'slab')
                z = sk + SKIN * 0.45
            else:      # inside: one hidden filler, then the skin
                K.span(y - V / 2, y + V / 2, x - V / 2, x + V / 2, 0.0, sk, 'FW', 'slab')
                z = sk
            c = 'KB' if scorch(x, y) else ('KL' if plate(x, y) else ('KR' if shade(x, y) else 'KM'))
            if rim and c != 'KB':
                c = 'KD' if shade(x, y) else 'KR'
            K.span(y - V / 2, y + V / 2, x - V / 2, x + V / 2, z, top, c, 'slab')
            knob = {'KL': 'KJ', 'KB': 'KS', 'KD': 'KM'}.get(c, 'KH')
            BS.pip(K, x, y, top, knob, 'slab')


CLIPS = {'Idle': (12, lambda f: {})}

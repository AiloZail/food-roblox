# สะโพกไก่ (ผัดกะเพราไก่ ของที่ซื้อมา): one bone-in chicken thigh lying on its side.
# Ref: design/refs/food/basil-chicken-items-r2.jpg item a (approved 2026-12-17). Round 2, built like basilporkraw.py
# (the approved pork block): 1 cm cells drawn in cm (basilset.Cm), a stud knob on every top cell, many shades.
# Long axis +x: the pink cut face with the round bone end at -x (faces the 3/4 camera), a cream-yellow skin saddle over
# the top and down the -y side with a raised stepped edge, bare pink meat tapering to the bone at +x, bone knuckle at the end.
# One bone, so the board can pick it up whole.
import math, os, sys
sys.path.insert(0, 'D:/Roblox/food/models')
import basilset as BS

NAME = 'BasilChickenRaw'
STUDS = 0.06   # per cm: x2 game scale, a real ~20 cm thigh with its bone -> ~1.3 studs long
# meat: MM main, ML light, MD shade, MK deep, MF cut-face light; skin: SM main, SL light, SD shade, SK deep edge;
# bone: BN main, BL light, BD shade, BP pink cartilage; MH/SH: the studs' lit tops
PALETTE = dict(MM='f0bab6', ML='f8ccc8', MD='e4a8a6', MK='d8989a', MF='fad6d0',
               SM='eed8a8', SL='f6e6c2', SD='dec496', SK='cfb280',
               BN='efe4c8', BL='faf4e2', BD='d8c8a4', BP='eeb8b6', MH='f8cccc', SH='fcf0c8')
GLOW = set()
NOSTUD = set(PALETTE)   # studs are modelled knobs (basilset.pip)
BONES = BS.cm_bones([('root', (0, 0, 0), (0, 0, 0.02), None), ('thigh', (0, 0, 0), (0, 0, 0.02), 'root')])
PREVIEW = dict(target=(2, 0, 3), ortho=40, pitch=40, shots=[], loop='Idle')
V = 0.01
ZC = 0.046     # the long axis' height
KZ = 0.95      # the round section is a little squashed
X0, X1 = -0.085, 0.09   # meat from the cut face to where it ends on the bone


def radius(x):
    """meat radius along the thigh: a rounded front, a full body, a taper onto the bone"""
    if x < -0.06:
        return 0.054 - 0.014 * ((-0.06 - x) / 0.025) ** 2
    if x < 0.025:
        return 0.054
    t = min(1.0, (x - 0.025) / 0.065)
    return 0.054 - 0.04 * (0.5 - 0.5 * math.cos(math.pi * t))


def front(y):
    return X0 + 0.034 * (abs(y) / 0.054) ** 2


def skin(x, th):
    """the skin saddle, by position along the thigh and angle round it (th: 90 deg = top, 0 = the -y side, -90 = under)"""
    if th < -60 or th > 150:
        return False
    a = -0.076 + 0.003 * math.sin(th * 0.11)   # wavy front edge, a step lower down
    b = 0.018 - 0.00012 * max(0.0, 90 - th) + 0.007 * math.sin(th * 0.16) + 0.003 * math.sin(th * 0.41)   # back edge slants forward down the side
    return a < x < b


def hsh(*v):
    return (math.sin(sum(c * k for c, k in zip(v, (127.1, 311.7, 74.7)))) * 43758.5453) % 1.0


def meat(x, y, z, face):
    h = hsh(x, y, z)
    if face:   # the cut end reads as rings like the ref: pale middle, pink band, darker rim
        r = math.hypot(y / 0.054, (z - ZC) / 0.05) + 0.12 * (h - 0.5)
        return 'MF' if r < 0.45 else ('ML' if r < 0.7 else ('MM' if r < 0.88 else 'MD'))
    return 'ML' if h < 0.22 else ('MD' if h < 0.42 else ('MK' if h < 0.5 else 'MM'))


def build(K):
    K = BS.Cm(K)
    for i in range(int(X0 / V) - 1, int(X1 / V) + 1):
        x = (i + 0.5) * V
        if not X0 <= x <= X1:
            continue
        R = radius(x)
        for j in range(-7, 7):
            y = (j + 0.5) * V
            if x < front(y) or abs(y) >= R:
                continue
            q = math.sqrt(R * R - y * y) * KZ
            th = math.degrees(math.atan2(q, -y))
            Rs = R + 0.006 if skin(x, th) else R   # the skin stands proud of the meat
            if abs(y) >= Rs:
                continue
            dome = 0.7 + 0.3 * min(1.0, (x - front(y) + V / 2) / 0.03) ** 0.5   # the cut end rounds off like the ref
            q = math.sqrt(Rs * Rs - y * y) * KZ * dome
            zb, zt = max(0.0, ZC - q), ZC + q
            face = x - front(y) < V
            cells, z = [], zb
            while z < zt - 1e-6:
                z1 = min(zt, (math.floor(z / V + 1e-6) + 1) * V)
                zm = (z + z1) / 2
                r = math.hypot(y, (zm - ZC) / (KZ * dome))
                thc = math.degrees(math.atan2((zm - ZC) / KZ, -y))
                out = Rs - r < 0.015 or z1 >= zt - 1e-6
                if out and skin(x, thc) and not face:
                    c = 'SK' if z1 >= zt - 1e-6 and not skin(x - V, thc) else ('SL' if z1 >= zt - 1e-6 else ('SD' if hsh(x, y, zm) < 0.12 else 'SM'))
                else:
                    c = meat(x, y, zm, face)
                cells.append((z, z1, c))
                z = z1
            k0 = 0   # one box per run of one colour up the column
            for k in range(1, len(cells) + 1):
                if k == len(cells) or cells[k][2] != cells[k0][2]:
                    K.span(y - V / 2, y + V / 2, x - V / 2, x + V / 2, cells[k0][0], cells[k - 1][1], cells[k0][2], 'thigh')
                    k0 = k
            top = cells[-1][2]
            BS.pip(K, x, y, zt, 'SH' if top in ('SL', 'SK', 'SM', 'SD') else 'MH', 'thigh')
    # the round bone end showing on the cut face: a cream ring with a pink marrow, standing a little proud
    fx, by, bz = front(0.0) - 0.004, -0.006, 0.034
    K.span(by - 0.016, by + 0.016, fx, fx + 0.006, bz - 0.011, bz + 0.011, 'BL', 'thigh')
    K.span(by - 0.011, by + 0.011, fx, fx + 0.006, bz - 0.016, bz + 0.016, 'BL', 'thigh')
    K.span(by - 0.016, by - 0.011, fx - 0.001, fx + 0.004, bz - 0.011, bz + 0.006, 'BN', 'thigh')
    K.span(by - 0.007, by + 0.007, fx - 0.0015, fx + 0.002, bz - 0.007, bz + 0.007, 'BP', 'thigh')
    # bone shaft out of the meat, then the knuckle: two lobes and a pink cartilage cap
    K.span(-0.013, 0.013, 0.08, 0.124, ZC - 0.011, ZC + 0.008, 'BN', 'thigh')
    K.span(-0.011, 0.011, 0.08, 0.124, ZC + 0.008, ZC + 0.012, 'BL', 'thigh')
    K.span(-0.0115, -0.0105, 0.09, 0.12, ZC - 0.008, ZC + 0.004, 'BD', 'thigh')
    for s in (-1, 1):
        K.span(s * 0.004, s * 0.025, 0.122, 0.15, ZC - 0.016, ZC + 0.014, 'BN', 'thigh')
        K.span(s * 0.006, s * 0.023, 0.124, 0.148, ZC + 0.014, ZC + 0.018, 'BL', 'thigh')
        K.span(s * 0.006, s * 0.023, 0.15, 0.155, ZC - 0.008, ZC + 0.008, 'BP', 'thigh')
    K.span(-0.004, 0.004, 0.124, 0.146, ZC - 0.01, ZC + 0.01, 'BD', 'thigh')
    # two raised skin tabs low on the -y side (the ref's stepped flap)
    for x, z in ((-0.035, 0.016), (-0.005, 0.022)):
        K.span(-0.058, -0.0545, x - 0.008, x + 0.008, z - 0.007, z + 0.007, 'SM', 'thigh')


CLIPS = {'Idle': (12, lambda f: {})}

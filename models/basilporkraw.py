# หมูก้อน (ผัดกะเพราหมูสับ ของที่ซื้อมา): one pink pork block marbled with cream fat.
# Ref: design/refs/food/basil-pork-items-r2.jpg item a (approved 2026-12-17). Round 2 (user: "ไม่น่ากินเหมือนอันเก่า"):
# built the way prawnraw.py / saltfish.py are, in real metres on a fine grid with many shades: each column of 1 cm cells
# carries the marbling through its height, the top cell of every column is the lighter shade, the bottom the darker,
# a cream fat cap steps down the front-left corner, darker pink patches and fat flecks on the sides.
# One bone, so the board can pick it up whole.
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)) if '__file__' in globals() else 'D:/Roblox/food/models')
sys.path.insert(0, 'D:/Roblox/food/models')
import basilset as BS

NAME = 'BasilPorkRaw'
STUDS = 0.06   # per cm (basilset.Cm): x2 game scale (small food), a real 24 x 14 x 7 cm block -> 1.4 x 0.8 x 0.4 studs
# pink: PM main, PL top light, PD shade, PK deep patch; fat: FM main, FL top light, FD shade
PALETTE = dict(PM='e2a0a0', PL='eab0ae', PD='cc8a8e', PK='cf868e', FM='f2dccc', FL='f6e6d8', FD='dfc4b2', PH='f6c4c0', FH='fffaf2')   # PH/FH: the studs' lit tops
GLOW = set()
NOSTUD = set(PALETTE)   # the ref's small studs are modelled knobs (basilset.pip); the 1-stud texture would smear
BONES = BS.cm_bones([('root', (0, 0, 0), (0, 0, 0.02), None), ('block', (0, 0, 0), (0, 0, 0.02), 'root')])
PREVIEW = dict(target=(0, 0, 4), ortho=50, pitch=40, shots=[], loop='Idle')
V = 0.01
A, B, H = 0.12, 0.068, 0.078


def fat_top(x, y):
    """the fat seen from above (ref a): two looping cream bands round the big lean eyes, and one across the middle"""
    ring = lambda cx, cy, rx, ry: abs(math.hypot((x - cx) / rx, (y - cy) / ry) - 1)
    return ring(-0.045, 0.012, 0.04, 0.035) < 0.2 or ring(0.045, -0.008, 0.045, 0.04) < 0.17 or \
        abs(x - 0.002 - 0.25 * y) < 0.006


def fat_side(x, y, z):
    """the fat down the sides: wavy streaks along the block, one climbing diagonal"""
    t = x + y
    return abs(z - 0.038 - 0.012 * math.sin(t * 45)) < 0.0045 or abs(z - 0.018 - 0.01 * math.sin(t * 38 + 2)) < 0.004 or \
        abs((z - 0.02) - 0.5 * (t - 0.03)) < 0.004 or abs((z - 0.03) + 0.6 * (t + 0.09)) < 0.0035


def patch(x, y, z):
    return math.sin(x * 61 + 1.3) * math.sin(y * 73 + z * 47 + 0.4) > 0.15


def height(x, y):
    """flat top with stepped, rounded edges; the front-left corner sits a step lower (the fat cap steps down there)"""
    r = (abs(x / A) ** 3 + abs(y / B) ** 3) ** (1 / 3)
    h = H - (0.01 if r > 0.86 else 0.0) - (0.01 if r > 0.95 else 0.0)
    if x < -0.06 and y < -0.02:
        h -= 0.01
    if 0.02 < x < 0.07 and 0.0 < y < 0.04:
        h += 0.005   # a slightly proud lump of lean
    return h, r


def build(K):
    K = BS.Cm(K)
    nx, ny = int(A / V), int(B / V)
    for i in range(-nx, nx):
        for j in range(-ny, ny):
            x, y = (i + 0.5) * V, (j + 0.5) * V
            h, r = height(x, y)
            if r > 1.0:
                continue
            edge = r > 0.75   # every ring whose wall shows, steps included
            cap = x < -0.05 and y < -0.01 and edge   # the cream fat rind round the front-left corner
            # run up the column, one box per stretch of one colour
            cells = []
            nz = int(round(h / V))
            for k in range(nz):
                z = (k + 0.5) * V
                f = (cap and z > h * 0.6) or (fat_top(x, y) if k == nz - 1 else fat_side(x, y, z))
                if k == nz - 1:
                    c = 'FL' if f else 'PL'
                elif k == 0:
                    c = 'FD' if f else 'PD'
                else:
                    c = 'FM' if f else ('PK' if edge and patch(x, y, z) else ('PL' if edge and math.sin((x - y) * 90 + z * 120) > 0.75 else 'PM'))
                cells.append(c)
            if not edge:   # inside: only the top two cells show
                cells = [cells[-2]] * (nz - 1) + [cells[-1]]
            k0 = 0
            for k in range(1, nz + 1):
                if k == nz or cells[k] != cells[k0]:
                    z1 = h if k == nz else k * V
                    K.span(y - V / 2, y + V / 2, x - V / 2, x + V / 2, k0 * V, z1, cells[k0], 'block')
                    k0 = k
            BS.pip(K, x, y, h, 'FH' if cells[-1] == 'FL' else 'PH', 'block')   # the studs on top, one per cell, as in the ref


CLIPS = {'Idle': (12, lambda f: {})}

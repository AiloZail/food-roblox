# เนื้อวัวดิบ (ผัดกะเพราเนื้อ ของที่ซื้อมา): one ribeye-like steak, deep red with a cream fat cap round the back edge,
# a curving fat seam (a "C" round the left eye of lean) and a fat line climbing up the front to split off the right lobe.
# Ref: design/refs/food/basil-beef-items.webp item a (approved 2026-12-17). Round 2: built the way the approved
# BasilPorkRaw is (1 cm cells drawn in cm, many shades, a stud knob on every top cell). One bone, so the board picks it up whole.
import math, os, sys
sys.path.insert(0, 'D:/Roblox/food/models')
import basilset as BS

NAME = 'BasilBeefRaw'
STUDS = 0.06   # per cm (basilset.Cm): x2 game scale, a real 24 x 15 x 4 cm steak -> 1.4 x 0.9 x 0.24 studs
# red: RM main top, RL lit, RS side, RD deep side/bottom, RK dark patch on the side; fat: FM top, FS side, FD shade;
# RH / FH the studs' lit tops, RG a wet sheen on a few studs (the ref's glint)
PALETTE = dict(RM='cc4442', RL='d85250', RS='b0403e', RD='8e2a2c', RK='9c3234', FM='f0cdb0', FS='e2bca2', FD='c8a088',
               RH='e06260', FH='fde2cc', RG='f8c4bc')
GLOW = set()
NOSTUD = set(PALETTE)   # the ref's small studs are modelled knobs (basilset.pip)
BONES = BS.cm_bones([('root', (0, 0, 0), (0, 0, 0.02), None), ('steak', (0, 0, 0), (0, 0, 0.02), 'root')])
PREVIEW = dict(target=(0, 0, 2), ortho=45, pitch=40, shots=[], loop='Idle')
V = 0.01
A, B, H = 0.125, 0.08, 0.04


def outline(x, y):
    """top-view shape (ref a): a slab narrower and rounder at the left end, a squarer right end with a notch cut into
    it between the back fat lobe and the front lobe; returns r (<= 1 inside) for the edge rings"""
    w = B * (0.78 + 0.22 * (x + A) / (2 * A))
    r = (abs(x / A) ** (2.2 if x < 0 else 4) + abs(y / w) ** 3) ** (1 / 3)
    if x > 0.095 and 0.005 < y < 0.03:   # the notch at the right end
        return 1.1
    return r


def fat(x, y, r):
    """cream fat on top (ref a): a one-cell rim round the back and the left end, a C seam concentric with the left end
    (its lower arm runs along the front and hooks up), the line climbing from the front to the back right, a knot by the notch"""
    if r > 0.9 and (y > 0.01 or x < -0.075):
        return True
    c = math.hypot((x + 0.04) / 0.062, y / 0.05)
    if abs(c - 1) < 0.13 and x < -0.035:
        return True
    if abs(y + 0.05) < 0.006 and -0.04 < x < 0.0 or abs(x - 0.0) < 0.006 and -0.055 < y < -0.03:
        return True
    if abs((x - 0.045) - 0.55 * (y + 0.08)) < 0.0075:
        return True
    if 0.085 < x < 0.11 and 0.03 < y < 0.045 or abs(y - 0.0) < 0.005 and 0.085 < x < 0.1:
        return True
    return False


def side_fat(x, y, r):
    """fat down the walls: the back cap and the climbing line show on the sides; the left end's wall stays red"""
    return (r > 0.9 and y > 0.01 and x > -0.075) or abs((x - 0.045) - 0.55 * (y + 0.08)) < 0.0075


def build(K):
    K = BS.Cm(K)
    nx, ny = int(A / V) + 1, int(B / V) + 1
    for i in range(-nx, nx):
        for j in range(-ny, ny):
            x, y = (i + 0.5) * V, (j + 0.5) * V
            r = outline(x, y)
            if r > 1.0:
                continue
            h = H - (V if r > 0.93 else 0.0)            # the rim steps down one cell, as the ref's edge does
            edge = r > 0.8
            top_fat = fat(x, y, r)
            nz = int(round(h / V))
            cells = []
            for k in range(nz):
                z = (k + 0.5) * V
                f = side_fat(x, y, r) if k < nz - 1 else top_fat
                if k == nz - 1:
                    c = 'FM' if f else ('RL' if (i * 7 + j * 3) % 11 == 0 else 'RM')
                elif k == 0:
                    c = 'FD' if f else 'RD'
                else:
                    t = math.sin(x * 83 + z * 140 + y * 50)
                    c = 'FS' if f else ('RK' if t > 0.6 else ('RL' if t < -0.75 else 'RS'))
                cells.append(c)
            if not edge:
                cells = [cells[-2]] * (nz - 1) + [cells[-1]]
            k0 = 0
            for k in range(1, nz + 1):
                if k == nz or cells[k] != cells[k0]:
                    z1 = h if k == nz else k * V
                    K.span(y - V / 2, y + V / 2, x - V / 2, x + V / 2, k0 * V, z1, cells[k0], 'steak')
                    k0 = k
            glint = top_fat is False and abs((x - 0.02) - 0.4 * y) < 0.006 and -0.01 < y < 0.03   # the wet sheen line
            BS.pip(K, x, y, h, 'FH' if top_fat else ('RG' if glint else 'RH'), 'steak')


CLIPS = {'Idle': (12, lambda f: {})}

# กะเพราหลายเนื้อ รอบ 2: the pieces every basil meat model shares, so the five meats and every stage look designed together
# (design/BRIEF-ALL.md ข้อ 4). Units metres, built like prawnraw.py / saltfish.py: axis-aligned spans on a 1 cm grid.
import math

CELL = 0.01


def pip(K, x, y, z, key, bone, s=1.0):
    """one stud on a top face, as the refs draw them (one per 1 cm cell, ~20 across a pork block): a small square knob,
    a shade lighter than the face it sits on (the lit top of the stud, as the ref draws it)"""
    w, h = 0.0064 * s, 0.004 * s
    K.span(y - w / 2, y + w / 2, x - w / 2, x + w / 2, z, z + h, key, bone)


U = 100.0   # draw in centimetres: studlib's preview grows every box by 0.2 mm + 0.06 mm per box (in model units), which on
            # 1 cm cells in metres swallows the studs; in cm it is 1/100 of that. STUDS = studs per cm (0.06 = x2 scale).


class Cm:
    """wraps the builder so a model written in metres is drawn in centimetres"""

    def __init__(self, K):
        self.K = K

    def span(self, *a):
        self.K.span(*(v * U for v in a[:6]), *a[6:])

    def box(self, c, s, k, b, rot=(0, 0, 0), R=None):
        self.K.box(tuple(v * U for v in c), tuple(v * U for v in s), k, b, rot, R)


def cm_bones(bones):
    return [(n, tuple(v * U for v in h), tuple(v * U for v in t), p) for n, h, t, p in bones]


# the chilli and garlic every basil meat shares (wok and plate), from the r2 refs: a long red chilli slice with darker
# ends and a lit top, a pale fried garlic chunk. Metres; draw them inside a Cm-wrapped build.
BITS = dict(CR='e4281e', CD='b01812', CL='ff6a50', GA='f4e4b4', GL='fcf2d2', GD='d8c290')


def chilli(K, b, at, turn=0.0, s=1.0):
    """a slice of fresh red chilli, ~3 cm long, lying flat at `turn` (radians)"""
    from mathutils import Matrix, Vector
    R = Matrix.Rotation(turn, 3, 'Z')
    o = Vector(at)
    L, W, H = 0.03 * s, 0.009 * s, 0.008 * s
    K.box(o + R @ Vector((0, 0, H / 2)), (L * 0.62, W, H), 'CR', b, R=R)
    for e in (1, -1):
        K.box(o + R @ Vector((e * L * 0.4, 0, H * 0.45)), (L * 0.2, W * 0.85, H * 0.9), 'CD', b, R=R)
    K.box(o + R @ Vector((0, -W * 0.15, H + 0.0008 * s)), (L * 0.45, W * 0.35, 0.0016 * s), 'CL', b, R=R)


def garlic(K, b, at, turn=0.0, s=1.0):
    """a chunk of fried garlic, ~1.5 cm, a pale wedge with a lighter top and a shaded side"""
    from mathutils import Matrix, Vector
    R = Matrix.Rotation(turn, 3, 'Z')
    o = Vector(at)
    K.box(o + R @ Vector((0, 0, 0.004 * s)), (0.014 * s, 0.011 * s, 0.008 * s), 'GD', b, R=R)
    K.box(o + R @ Vector((0.001 * s, 0, 0.0095 * s)), (0.012 * s, 0.01 * s, 0.003 * s), 'GA', b, R=R)
    K.box(o + R @ Vector((0.002 * s, 0.001 * s, 0.0118 * s)), (0.007 * s, 0.006 * s, 0.0016 * s), 'GL', b, R=R)


# the served plate every basil meat shares (ref r2 item d): a white oval-ish enamel plate, blue band round the rim,
# a pale grey step line inside the rim, a flat well. Cells of 1 cm so its edge steps like the ref.
PLATE = dict(PW='f4f6f8', PS='d4dae0', PG='c2cad2', PB='2f5fb8', PK='22489a')
PLATE_R = 0.145   # radius (m): ~1.75 studs across in game, the size of the old BasilDish plate
WELL_Z = 0.008    # the well's top, where the food sits


def plate(K, b='plate', R=PLATE_R):
    n = int(R / CELL) + 1
    for i in range(-n, n):
        for j in range(-n, n):
            x, y = (i + 0.5) * CELL, (j + 0.5) * CELL
            r = math.hypot(x, y / 0.94) / R
            if r > 1:
                continue
            c = CELL / 2
            edge = any(math.hypot(x + dx, y / 0.94 + dy) / R > 1 for dx, dy in ((CELL, 0), (-CELL, 0), (0, CELL), (0, -CELL)))
            if edge:        # outer lip: a thin blue line on its side and top
                K.span(y - c, y + c, x - c, x + c, 0.002, 0.005, 'PS', b)
                K.span(y - c, y + c, x - c, x + c, 0.005, 0.007, 'PK', b)
                K.span(y - c, y + c, x - c, x + c, 0.007, 0.013, 'PW', b)
                K.span(y - c, y + c, x - c, x + c, 0.013, 0.016, 'PB', b)
            elif r > 0.8:   # raised white rim
                K.span(y - c, y + c, x - c, x + c, 0.002, 0.016, 'PW', b)
            elif r > 0.76:  # grey step line down into the well
                K.span(y - c, y + c, x - c, x + c, 0.002, 0.012, 'PG', b)
            else:           # well, on a foot ring
                K.span(y - c, y + c, x - c, x + c, 0.0 if r < 0.6 else 0.002, WELL_Z, 'PW' if r < 0.72 else 'PS', b)


# holy basil leaf (ref: pointed oval, deep green, a pale midrib), lying flat or tipped up; cells 0.8 cm along its length
LEAF = dict(LM='3f8a3a', LD='2c6a2c', LL='5aa84a', LV='86c46a')


def leaf(K, b, at, turn=0.0, tilt=0.0, s=1.0):
    from mathutils import Matrix, Vector
    Rm = Matrix.Rotation(turn, 3, 'Z') @ Matrix.Rotation(-tilt, 3, 'Y')
    o = Vector(at)
    n, c, W, T = 10, 0.0058 * s, 0.028 * s, 0.003 * s
    for u in range(n):
        w = W * math.sin(math.pi * (u + 0.6) / (n + 0.4)) ** 0.8
        p = Vector(((u + 0.5) * c, 0, T / 2))
        K.box(o + Rm @ p, (c, w, T), 'LD' if u in (0, n - 1) else 'LM', b, R=Rm)
        if w > 0.012 * s:   # a dark rim on the shaded edge
            K.box(o + Rm @ (p + Vector((0, -w / 2 + 0.002 * s, T / 2 + 0.0006 * s))), (c, 0.004 * s, 0.0012 * s), 'LD', b, R=Rm)
        if 0 < u < n - 1:   # midrib
            K.box(o + Rm @ (p + Vector((0, 0, T / 2 + 0.001 * s))), (c, 0.0022 * s, 0.002 * s), 'LV', b, R=Rm)

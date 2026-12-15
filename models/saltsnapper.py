# ปลาเผาเกลือ ingredient: a red snapper that gets stuffed, packed in salt one side at a time, and grilled.
# Refs (approved 2026-12-15, design/prompts/39-fish-board.md): fish-board-items-v2.webp slots 2-4, fish-cook-states.webp
# 1-5. v2: v1 pasted salt tiles on snapper.py and lost the fish shape (user: "โมเดลเหมือนไม่ตรงกับรูป"), so this one is
# sculpted from the pictures: one side-view cell grid, stacked in terraces toward each flank, like the drawn contours.
# One model shows every stage; the game hides and recolours parts:
#   - body: the raw fish · herb: lemongrass ends and a kaffir leaf out of the belly
#   - crustP / crustN: the salt of each flank, mouth to tail, fins wrapped too. Boxes are cut at BINS lengths, so rubbing
#     can show it stretch by stretch · grainP / grainN: loose grains on a flank that is still bare
# Codes end in the flank, like PrawnRaw (P = +x, N = -x), so each side cooks on its own; herb codes have no flank.
# Char spots and cracks are cells of the crust itself (no plates on top), salt-coloured until the fire reaches them: COOK.
import math, os, random, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)) if '__file__' in globals() else 'D:/Roblox/food/models')

NAME = 'SaltSnapper'
STUDS = 3.0  # a little under the catch (3.83): it lies on the round board (radius 1.05) and across a grill slot
ZC = 0.32
RAW = dict(R1='e4523c', R2='cf3f2e', R3='f2a28c', RH='ea6a50', GC='a93226', FN='e8705a', FD='c4432f', MO='5a1c18',
           RM='8e2a20', WH='f6f2ea', EY='1c1a22')
SALT = dict(SC='f7f5ef', SD='e6e4dd', SB='eeece5', CH='f7f5ef', CS='f7f5ef', CK='f7f5ef', FS='f1efe9', GR='fbfaf6')
HERB = dict(LW='d3e6a0', LG='aed170', KL='2f8f3a', KS='6cc05e')
PALETTE = {c + s: v for c, v in {**RAW, **SALT}.items() for s in ('P', 'N')}
PALETTE.update(HERB)
# the side that faced the fire, per stage (fish-cook-states.webp 2-4); codes left out keep their raw colour
COOK = dict(
    half=dict(SC='f1e9d8', SD='e2d6bf', SB='ece2cd', CH='efe0c0', CS='e8cf9f', CK='f1e9d8', FS='e9dfcb', EY='a9a6a2', RM='b9977c'),
    cooked=dict(SC='f4efe3', SD='e3d9c5', SB='ece4d3', CH='d9b06c', CS='3a2a20', CK='f4efe3', FS='dedad0', EY='f4f1ea', RM='b58a5e'),
    burnt=dict(SC='5a4132', SD='e9e3d8', SB='a8693c', CH='6e4529', CS='1d1613', CK='120d0b', FS='7a4526', EY='f4f1ea',
               RM='1d1613', MO='120d0b'))
GLOW = set()
NOSTUD = {k + s for k in ('EY', 'WH', 'RM') for s in 'PN'}   # the eye stays smooth
BONES = [('root', (0, 0, 0), (0, 0, 0.2), None), ('body', (0, 0, ZC), (0, 0.1, ZC), 'root'),
         ('herb', (0, 0.03, ZC - 0.17), (0, 0.13, ZC - 0.17), 'body')] + [
    (b, (0, 0, ZC), (0, 0.1, ZC), 'root') for b in ('crustP', 'crustN', 'grainP', 'grainN')]
PREVIEW = dict(target=(0, 0, ZC), ortho=1.3, pitch=20, shots=[], loop='Idle')

C = 0.03      # cell
LV = 0.024    # terrace height
Y0 = -0.45    # snout
NY, NZ = 33, 21   # cells head to tail, belly to back (row NZ // 2 is the middle)
BINS = 6      # stretches of crust along the body
BIN = 5       # cells per stretch (the last one is longer: the tail)
#        y     top    bottom (from the middle line)
PROF = [(-0.45, 0.02, 0.055), (-0.42, 0.045, 0.085), (-0.36, 0.09, 0.12), (-0.27, 0.135, 0.15), (-0.15, 0.17, 0.17),
        (0.0, 0.165, 0.16), (0.10, 0.13, 0.13), (0.18, 0.09, 0.09), (0.25, 0.06, 0.06), (0.32, 0.05, 0.05)]
EYE = (-0.33, 0.045)
MOUTH = {(0, 9), (1, 9)}   # cells of the slit between the jaws
#         y, z, core radius, halo radius (metres): round and all different, as drawn
SPOTS = [(-0.255, 0.06, 0.01, 0.031), (-0.195, -0.03, 0.031, 0.044), (-0.105, 0.09, 0.031, 0.061), (-0.045, -0.06, 0.031, 0.061),
         (0.045, 0.06, 0.031, 0.044), (0.105, -0.06, 0.01, 0.044), (0.195, 0.03, 0.01, 0.044), (0.285, 0.0, 0.01, 0.031)]
CRACKS = [[(8, 11), (9, 11), (10, 10), (11, 10), (12, 9), (12, 8)], [(16, 13), (16, 12), (17, 11), (18, 11), (19, 10)],
          [(6, 7), (7, 7), (8, 6), (9, 6)], [(20, 8), (21, 8), (21, 7)]]


def cell(i, j):
    return Y0 + (i + 0.5) * C, (j - NZ // 2) * C


def prof(y):
    for (ya, ta, ba), (yb, tb, bb) in zip(PROF, PROF[1:]):
        if ya <= y <= yb:
            f = (y - ya) / (yb - ya)
            return ta + f * (tb - ta), ba + f * (bb - ba)
    return None


def fin(i, j):
    """thin cells outside the body: 'FN' web, 'FD' spine; None where there is no fin"""
    y, z = cell(i, j)
    if y > 0.31:   # forked tail
        out = min(0.06 + (y - 0.31) * 1.0, 0.17)
        return ('FD' if (j % 2) else 'FN') if (y - 0.43) * 1.3 < abs(z) <= out else None
    t, b = prof(y)
    if -0.21 < y < 0.21 and 0 < z - t <= (0.075 if i % 2 else 0.05) * min(1, (y + 0.25) / 0.1) - max(0, y) * 0.1:
        return 'FD' if i % 2 else 'FN'
    if 0.12 < y < 0.22 and 0 < -z - b <= 0.06 or -0.2 < y < -0.1 and 0 < -z - b <= 0.06:
        return 'FD' if i % 2 else 'FN'
    return None


def raw_level(i, j, grow=0.0):
    """terraces of the body at a cell (0 = outside it); `grow` swells the body for the salt coat"""
    y, z = cell(i, j)
    p = prof(y)
    if not p:
        return 0
    h = (p[0] if z > 0 else p[1]) + grow
    u = abs(z) / h
    if u > 1:
        return 0
    w = 0.62 * (p[0] + p[1]) / 2 + grow
    return max(1, round(w * (1 - u ** 2.3) ** 0.6 / LV))


def rects(cells, code, hidden, cut=None):
    """cover `cells` with few rectangles of one code; hidden cells go with anything; none crosses a column in `cut`"""
    todo, out = set(cells), []
    for s in sorted(cells, key=lambda q: (q in hidden, q)):
        if s not in todo:
            continue
        k = code(s)
        fits = lambda q: q in todo and (q in hidden or code(q) == k)
        best = None
        for first in (0, 1):
            i0 = i1 = s[0]
            j0 = j1 = s[1]
            for axis in (first, 1 - first):
                while axis == 0 and (i1 + 1) not in (cut or ()) and all(fits((i1 + 1, j)) for j in range(j0, j1 + 1)):
                    i1 += 1
                while axis == 0 and i0 not in (cut or ()) and all(fits((i0 - 1, j)) for j in range(j0, j1 + 1)):
                    i0 -= 1
                while axis == 1 and all(fits((i, j1 + 1)) for i in range(i0, i1 + 1)):
                    j1 += 1
                while axis == 1 and all(fits((i, j0 - 1)) for i in range(i0, i1 + 1)):
                    j0 -= 1
            r = (i0, i1 + 1, j0, j1 + 1)
            if best is None or (r[1] - r[0]) * (r[3] - r[2]) > (best[1] - best[0]) * (best[3] - best[2]):
                best = r
        todo -= {(i, j) for i in range(best[0], best[1]) for j in range(best[2], best[3])}
        out.append((best, k))
    return out


def terraces(K, sx, level, code, bone, x_of, skip=lambda q, k: False, cut=None):
    """stack the level map outward from the middle plane; each terrace shows the code of the cells that end on it"""
    s = 'P' if sx > 0 else 'N'
    for k in range(1, max(level.values()) + 1):
        cells = {q for q, n in level.items() if n >= k and not skip(q, k)}
        hidden = {q for q in cells if level[q] > k}
        for (i0, i1, j0, j1), c in rects(cells, code, hidden, cut):
            K.span(Y0 + i0 * C, Y0 + i1 * C, sx * x_of(k - 1), sx * x_of(k), ZC + (j0 - NZ // 2 - 0.5) * C,
                   ZC + (j1 - NZ // 2 - 0.5) * C, c + s, bone)


GRID = [(i, j) for i in range(NY) for j in range(NZ)]
BODY = {q: raw_level(*q) for q in GRID if raw_level(*q)}
for _q in MOUTH:
    BODY[_q] = 1
FINS = {q: fin(*q) for q in GRID if q not in BODY and fin(*q)}


def raw_code(q):
    y, z = cell(*q)
    t, b = prof(y)
    if q in MOUTH:
        return 'MO'
    if abs(y + 0.245 - 0.25 * z * z / 0.04 * 0.2) < C / 2 and -0.6 * b < z < 0.7 * t:
        return 'GC'
    if z < -0.45 * b:
        return 'R3'
    if z > 0.6 * t:
        return 'R2'
    return 'RH' if y < -0.25 else 'R1'


def raw(K, sx):
    s = 'P' if sx > 0 else 'N'
    terraces(K, sx, BODY, raw_code, 'body', lambda k: k * LV)
    for (i0, i1, j0, j1), c in rects(FINS, FINS.get, ()):
        K.span(Y0 + i0 * C, Y0 + i1 * C, 0, sx * (0.016 if c == 'FD' else 0.011), ZC + (j0 - NZ // 2 - 0.5) * C,
               ZC + (j1 - NZ // 2 - 0.5) * C, c + s, 'body')
    # pectoral fin: rays fanning back and down, flat on the flank
    x = max(BODY.values()) * LV
    for n, (y, z, L) in enumerate(((-0.215, -0.01, 0.12), (-0.215, -0.035, 0.14), (-0.205, -0.06, 0.13), (-0.195, -0.085, 0.09))):
        K.span(y, y + L, sx * (x - 0.03), sx * (x + 0.006 + 0.003 * (n % 2)), ZC + z - 0.0125, ZC + z + 0.0125,
               ('FD' if n % 2 else 'FN') + s, 'body')


def eye(K, sx):
    """round stepped eye, proud enough to look out of the salt"""
    s = 'P' if sx > 0 else 'N'
    y, z = EYE[0], ZC + EYE[1]
    x = BODY[eye_cell()] * LV + 0.0165
    # every edge and top at least 0.008 from the next colour's: ModelBuild pushes closer faces apart and broke the eye up
    for a, b, k, d in ((0.050, 0.030, 'RM', 0.0), (0.041, 0.022, 'WH', 0.009), (0.014, 0.014, 'EY', 0.018)):
        K.span(y - a, y + a, sx * (0.02 + d), sx * (x + d), z - b, z + b, k + s, 'body')
        if a != b:
            K.span(y - b, y + b, sx * (0.02 + d), sx * (x + d), z - a, z + a, k + s, 'body')


def eye_cell():
    return min(GRID, key=lambda q: math.dist(cell(*q), EYE))


def salted():
    """the salt coat's terraces: the body swollen by one cell, fins and their rims wrapped thin, a lumpy surface"""
    rng = random.Random(5)
    out = {}
    for i, j in GRID:
        n = raw_level(i, j, 0.03)
        near = any((i + a, j + b) in FINS for a in (-1, 0, 1) for b in (-1, 0, 1) if a == 0 or b == 0)
        if n > 2 and rng.random() < 0.06:
            n += 1
        if math.dist(cell(i, j), EYE) < 0.085:
            n = min(n, max(BODY.get((i, j), 0), BODY[eye_cell()]))   # the salt dips round the eye
        n = max(n, 2 if (i, j) in FINS or near and (i < 24 or (i, j) in BODY) else 0)
        if n:
            out[(i, j)] = n
    for q in MOUTH:
        out.pop(q, None)
    return out


SALTED = salted()


def salt_code(q):
    y, z = cell(*q)
    if q not in BODY and raw_level(*q, 0.03) == 0 or y > 0.3:
        return 'FS'
    for sy, sz, core, halo in SPOTS:
        d = math.hypot(y - sy, z - sz)
        if d <= core:
            return 'CS'
        if d <= halo:
            return 'CH'
    if any(q in c for c in CRACKS):
        return 'CK'
    b = prof(y)[1]
    if z < -0.6 * b:
        return 'SB'
    return 'SD' if random.Random(q[0] * 131 + q[1] * 17).random() < 0.08 else 'SC'


def crust(K, sx):
    s = 'P' if sx > 0 else 'N'
    terraces(K, sx, SALTED, salt_code, 'crust' + s, lambda k: k and k * LV + 0.007,
             skip=lambda q, k: BODY.get(q, 0) >= k + 1, cut={BIN * n for n in range(1, BINS)})


def grains(K, sx):
    s = 'P' if sx > 0 else 'N'
    rng = random.Random(3)
    spots = [q for q in BODY if BODY[q] >= 3 and cell(*q)[0] > -0.22]
    for i, j in rng.sample(spots, 10):
        y, z = cell(i, j)
        a, x = rng.choice((0.007, 0.01)), BODY[(i, j)] * LV
        K.span(y - a, y + a, sx * x, sx * (x + 2 * a), ZC + z - a, ZC + z + a, 'GR' + s, 'grain' + s)


def herbs(K, bone='herb'):
    """the stuffing looks out of the belly slit: cut lemongrass ends and a figure-8 kaffir lime leaf"""
    for y, dy, L, x in ((-0.055, -0.02, 0.135, -0.014), (-0.01, 0.0, 0.15, 0.012), (0.03, 0.02, 0.125, -0.01)):
        a, b = (x, y, ZC - 0.12), (x, y + dy, ZC - 0.12 - L)
        # end to end, never nested (ModelBuild pushes nearly level faces of two colours apart)
        for e0, e1, w, k in ((0, 0.5 * L, 0.041, 'LG'), (0.5 * L, L, 0.036, 'LW')):
            p, q = (tuple(o + (v - o) / L * e for o, v in zip(a, b)) for e in (e0, e1))
            K.limb(p, q, w, w, k, bone)
    for y0, y1, z0, z1 in ((0.06, 0.12, 0.17, 0.235), (0.07, 0.11, 0.16, 0.245), (0.082, 0.1, 0.235, 0.26),
                           (0.062, 0.13, 0.265, 0.315), (0.072, 0.12, 0.252, 0.33)):
        K.span(y0, y1, -0.007, 0.007, ZC - z1 + 0.03, ZC - z0 + 0.03, 'KL', bone)
    K.span(0.088, 0.096, -0.01, 0.01, ZC - 0.292, ZC - 0.14, 'KS', bone)


def fish(K, sides=(1, -1), parts=('raw', 'salt', 'grain', 'herb')):
    for sx in sides:
        if 'raw' in parts:
            raw(K, sx)
            eye(K, sx)
        if 'salt' in parts:
            crust(K, sx)
        if 'grain' in parts:
            grains(K, sx)
    if 'herb' in parts:
        herbs(K)


def build(K):
    fish(K)


CLIPS = {'Idle': (12, lambda f: {})}

# ร้าน Lv4 ร้านสองชั้น — ref: design/refs/shop/I-shop-levels.jpeg (4th): a two-storey wooden shop, open front
# downstairs under a red tiled pent roof, a balcony upstairs on the left, teal window shutters, a red gable roof on
# top, string lights along both eaves, a blank sign, tables and chairs outside, potted plants.
import sys, math
sys.path.insert(0, 'D:/Roblox/food/models')
from shopkit import floor, table, chair, plant, lights, rail, roof
S, TAU = math.sin, math.tau

NAME = 'Shop4'
STUDS = 4.5  # x1.5 game scale for buildings (user 2026-12-10 picked B); real-scale value was 3.0; 3.2 x 2.4 m, 5.6 m to the ridge
PALETTE = dict(W1='b98250', W2='a06c3c', W3='83552c', W4='65401f', NL='8d929b', RD='d8473a', R2='b23a2f', R3='8f2e26',
               TL='2fa39a', T2='22807a', SG='d9b88a', S2='b8955f', LT='ffd27a', BK='2a2c31', ME='a8adb5', CL='f0e2b0',
               WH='f4f1e8', GN='4f9a4a', G2='6fbe5a', PT='b86a3a', SO='5a3a20', BW='e8e2d0', FD='f0a040', GY='9aa0a8',
               SK='6fb3d8')
GLOW = {'LT'}
X0, X1, Y0, Y1 = -1.6, 1.6, 0.0, 2.4
F1, F2, TOP = 0.25, 2.65, 4.85            # ground floor, upper floor, top of upper walls
BONES = [('root', (0, 0, 0), (0, 0, 0.3), None),
         ('shutL', (-0.05, -0.02, 3.4), (-0.05, -0.02, 4.0), 'root'),
         ('shutR', (1.25, -0.02, 3.4), (1.25, -0.02, 4.0), 'root'),
         ('lights', (0, -0.9, F2 - 0.1), (0, -0.9, F2 - 0.4), 'root'),
         ('plantA', (-1.95, -0.6, 0.3), (-1.95, -0.6, 0.8), 'root'),
         ('plantB', (1.95, -0.4, 0.3), (1.95, -0.4, 0.8), 'root')]
PREVIEW = dict(target=(0, 0.3, 2.6), ortho=6.5, shots=[('Busy', 25)], loop='Idle')


def hboards(span, y0, y1, x0, x1, z0, z1, bone, h=0.2, keys=('W2', 'W1', 'W2', 'W3')):
    """clapboard wall: horizontal boards, each lapped slightly proud of the one above"""
    z, i = z0, 0
    while z < z1 - 1e-6:
        span(y0, y1, x0, x1, z, min(z + h, z1), keys[i % len(keys)], bone)
        z += h; i += 1


def sideboards(span, x0, x1, y0, y1, z0, z1, bone, h=0.2, keys=('W2', 'W1', 'W2', 'W3')):
    z, i = z0, 0
    while z < z1 - 1e-6:
        span(y0, y1, x0, x1, z, min(z + h, z1), keys[i % len(keys)], bone)
        z += h; i += 1


def build(K):
    span = K.span
    # ground floor: footing, plank floor, back + side walls, front open between corner posts with a counter
    span(Y0, Y1, X0, X1, 0.0, F1 - 0.06, 'GY', 'root')
    floor(span, X0, X1, Y0, Y1, F1, 'root', keys=('W3', 'W4'))
    hboards(span, Y1 - 0.06, Y1, X0, X1, F1, F2, 'root')
    sideboards(span, X0, X0 + 0.06, Y0, Y1 - 0.06, F1, F2, 'root')
    sideboards(span, X1 - 0.06, X1, Y0, Y1 - 0.06, F1, F2, 'root')
    for x in (X0, -0.05, X1 - 0.12):
        span(Y0 - 0.06, Y0 + 0.06, x, x + 0.12, F1, F2, 'W4', 'root')
    span(0.3, 0.8, -1.3, 1.3, F1, F1 + 0.95, 'W2', 'root')                             # counter
    span(0.28, 0.82, -1.32, 1.32, F1 + 0.95, F1 + 1.0, 'W1', 'root')
    for i in range(5):
        span(0.29, 0.3, -1.25 + i * 0.52, -0.85 + i * 0.52, F1 + 0.15, F1 + 0.8, 'W3', 'root')
    for i, k in enumerate(('BW', 'FD', 'BW', 'CL', 'BW', 'FD')):
        x = -1.15 + i * 0.4
        span(0.4, 0.62, x, x + 0.22, F1 + 1.0, F1 + 1.1, k, 'root')
    for z in (1.6, 2.1):                                                                # back shelves
        span(Y1 - 0.32, Y1 - 0.06, X0 + 0.15, X1 - 0.15, z, z + 0.04, 'W4', 'root')
        for i in range(7):
            x = X0 + 0.3 + i * 0.42
            span(Y1 - 0.26, Y1 - 0.1, x, x + 0.16, z + 0.04, z + 0.28, ('CL', 'RD', 'GN', 'FD', 'BW', 'TL', 'CL')[i], 'root')
    # upper floor: slab + clapboard walls on all sides, two front windows with teal shutters
    span(Y0 - 0.06, Y1, X0, X1, F2 - 0.1, F2, 'W4', 'root')
    hboards(span, Y1 - 0.06, Y1, X0, X1, F2, TOP, 'root')
    sideboards(span, X0, X0 + 0.06, Y0, Y1 - 0.06, F2, TOP, 'root')
    sideboards(span, X1 - 0.06, X1, Y0, Y1 - 0.06, F2, TOP, 'root')
    # front upper wall with two window holes (x -1.05..-0.05 behind the balcony door, 0.35..1.25 window)
    for x0, x1 in ((X0, -1.05), (-0.05, 0.35), (1.25, X1)):
        hboards(span, Y0, Y0 + 0.06, x0, x1, F2, TOP, 'root')
    for x0, x1 in ((-1.05, -0.05), (0.35, 1.25)):
        hboards(span, Y0, Y0 + 0.06, x0, x1, F2, F2 + 0.6, 'root')
        hboards(span, Y0, Y0 + 0.06, x0, x1, 4.2, TOP, 'root')
        span(Y0 + 0.03, Y0 + 0.04, x0, x1, F2 + 0.6, 4.2, 'SK', 'root')                 # glass
        span(Y0 - 0.02, Y0 + 0.06, (x0 + x1) / 2 - 0.03, (x0 + x1) / 2 + 0.03, F2 + 0.6, 4.2, 'WH', 'root')   # mullion
        span(Y0 - 0.06, Y0 + 0.06, x0 - 0.05, x1 + 0.05, F2 + 0.54, F2 + 0.6, 'W4', 'root')                    # sill
    # shutters held open beside each window, on their own bones (swing with the wind)
    for b, xh, sg in (('shutL', -0.05, 1), ('shutR', 1.25, 1)):
        for i in range(3):
            z0 = F2 + 0.6 + i * 0.53
            span(-0.04, -0.0, xh, xh + 0.3, z0, z0 + 0.5, 'TL', b)
            for j in range(3):
                span(-0.05, -0.04, xh + 0.03, xh + 0.27, z0 + 0.08 + j * 0.14, z0 + 0.14 + j * 0.14, 'T2', b)
    for xh in (-1.35, 0.05):
        for i in range(3):
            z0 = F2 + 0.6 + i * 0.53
            span(-0.04, -0.0, xh, xh + 0.3, z0, z0 + 0.5, 'TL', 'root')
            for j in range(3):
                span(-0.05, -0.04, xh + 0.03, xh + 0.27, z0 + 0.08 + j * 0.14, z0 + 0.14 + j * 0.14, 'T2', 'root')
    # balcony on the left: deck over the pent roof edge, railing, a small table
    floor(span, X0, -0.05, -0.75, Y0, F2, 'root')
    span(-0.8, -0.75, X0, -0.05, F2 - 0.15, F2, 'W3', 'root')
    rail(span, 'x', X0, -0.05, -0.77, F2, F2 + 0.8, 'root')
    rail(span, 'y', -0.75, Y0, X0 + 0.03, F2, F2 + 0.8, 'root')
    for x in (X0, -0.15):
        span(-0.8, -0.7, x, x + 0.1, 0.0, F2, 'W4', 'root')                              # balcony posts to the ground
    span(-0.55, -0.25, -0.9, -0.5, F2, F2 + 0.6, 'W2', 'root')
    span(-0.58, -0.22, -0.93, -0.47, F2 + 0.6, F2 + 0.64, 'W1', 'root')
    # pent roof over the ground-floor front (right part, under the window), red tiles stepping down to the front
    for i in range(4):
        y0 = -0.9 + i * 0.24
        span(y0, y0 + 0.26, -0.05, X1 + 0.15, F2 - 0.4 + i * 0.1, F2 - 0.3 + i * 0.1, 'RD' if i % 2 == 0 else 'R2', 'root')
    span(-0.94, -0.9, -0.05, X1 + 0.15, F2 - 0.48, F2 - 0.36, 'R3', 'root')
    for x in (-0.05, X1 + 0.05):
        span(-0.9, -0.8, x, x + 0.1, 0.0, F2 - 0.4, 'W4', 'root')                        # pent posts
    # sign board on the pent roof front
    span(-0.98, -0.94, 0.25, 1.35, F2 - 0.78, F2 - 0.42, 'W4', 'root')
    span(-0.99, -0.98, 0.3, 1.3, F2 - 0.74, F2 - 0.46, 'SG', 'root')
    span(-0.995, -0.99, 0.38, 1.22, F2 - 0.61, F2 - 0.59, 'S2', 'root')
    # main gable roof, ridge along x; gable fill at the ends; ridge cap
    roof(span, X0 - 0.25, X1 + 0.25, Y0 - 0.35, Y1 + 0.35, TOP, 1.1, 10, 'RD', 'R2', 'root')
    span((Y0 + Y1) / 2 - 0.12, (Y0 + Y1) / 2 + 0.12, X0 - 0.3, X1 + 0.3, TOP + 1.1, TOP + 1.18, 'R3', 'root')
    for i in range(9):
        z0 = TOP + i * 0.11
        inset = (Y1 - Y0 + 0.7) / 2 * (i + 1) / 10
        for xa, xb in ((X0 - 0.02, X0 + 0.04), (X1 - 0.04, X1 + 0.02)):
            span(Y0 - 0.35 + inset, Y1 + 0.35 - inset, xa, xb, z0, z0 + 0.11, 'W2' if i % 2 else 'W1', 'root')
    # string lights: along the pent roof edge and the top eave
    lights(K, [(-0.05, -0.92, F2 - 0.5), (1.75, -0.92, F2 - 0.5)], 0.12, 'lights')
    lights(K, [(X0 - 0.2, Y0 - 0.38, TOP - 0.05), (X1 + 0.2, Y0 - 0.38, TOP - 0.05)], 0.15, 'root')
    # outside: two tables with chairs on the right, potted plants either side
    for tx, ty in ((2.4, 0.4), (2.4, 1.8)):
        table(span, tx, ty, 'root', w=0.7, d=0.6)
        chair(span, tx, ty - 0.55, 1, 'root')
        chair(span, tx, ty + 0.55, -1, 'root')
    plant(span, -1.95, -0.6, 0.0, 'root', 'plantA', h=0.6)
    plant(span, 1.95, -0.4, 0.0, 'root', 'plantB', h=0.5)
    # detail level C: back stairs up to the balcony side, a gas meter, rain barrel, side lamp, aircon box
    for s in range(6):
        z = 0.4 * (s + 1)
        span(1.0 + s * 0.22, 1.25 + s * 0.22, X0 - 0.55, X0 - 0.05, z - 0.06, z, 'W2', 'root')
    span(1.0, 2.35, X0 - 0.58, X0 - 0.55, 0.0, 2.6, 'W4', 'root')
    span(Y1 + 0.0, Y1 + 0.12, 0.5, 0.8, 0.8, 1.2, 'GY', 'root')
    span(Y1 + 0.05, Y1 + 0.5, -1.2, -0.75, 0.0, 0.7, 'SK', 'root')
    span(1.4, 1.48, X1 + 0.0, X1 + 0.08, 1.8, 2.1, 'LT', 'root')
    span(Y1 + 0.0, Y1 + 0.3, 0.9, 1.4, F2 + 0.4, F2 + 0.8, 'WH', 'root')
    span(Y1 + 0.3, Y1 + 0.31, 1.0, 1.3, F2 + 0.45, F2 + 0.75, 'GY', 'root')


def idle(f):   # shutters knock gently, the string lights sway, plants nod
    ph = TAU * f / 120
    return {'shutL': (0, 0, -6 - 4 * S(ph)), 'shutR': (0, 0, -6 - 4 * S(ph + 1.5)),
            'lights': (6 * S(ph * 2), 0, 0), 'plantA': (5 * S(ph * 2), 3 * S(ph * 2 + 1), 0),
            'plantB': (4 * S(ph * 2 + 2), 4 * S(ph * 2 + 3), 0)}


def busy(f):   # click: a gust flaps both shutters out and back, lights swing wide
    u = f / 60
    k = S(math.pi * u)
    d = idle(f)
    d['shutL'] = (0, 0, -6 - 55 * k)
    d['shutR'] = (0, 0, -6 - 55 * k * (0.8 + 0.2 * S(TAU * u)))
    d['lights'] = (18 * k * S(TAU * u * 1.5), 0, 0)
    return d


CLIPS = {'Idle': (120, idle), 'Busy': (60, busy)}

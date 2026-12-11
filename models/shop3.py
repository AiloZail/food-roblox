# ร้าน Lv3 ร้านห้องแถว — ref: design/refs/shop/I-shop-levels.jpeg (3rd): a wooden shophouse box with a flat studded
# roof and parapet, a blank sign board on top, folding doors swung open, a counter of bowls inside, a raised deck
# out front with tables and stools, a potted plant and a stone step.
import sys, math
sys.path.insert(0, 'D:/Roblox/food/models')
from shopkit import floor, table, plant, legs
S, TAU = math.sin, math.tau
EASE = lambda u: (lambda c: c * c * (3 - 2 * c))(min(max(u, 0.0), 1.0))

NAME = 'Shop3'
STUDS = 4.5  # x1.5 game scale for buildings (user 2026-12-10 picked B); real-scale value was 3.0; shop 3.0 x 2.0 m, 2.9 m tall, deck 1.6 m
PALETTE = dict(W1='b98250', W2='a06c3c', W3='83552c', W4='65401f', NL='8d929b', SG='d9b88a', S2='b8955f', GY='9aa0a8',
               G3='7a8088', RD='e04a3a', R2='b8362a', LT='ffd27a', BK='2a2c31', ME='a8adb5', CL='f0e2b0', WH='f4f1e8',
               GN='4f9a4a', G2='6fbe5a', PT='b86a3a', SO='5a3a20', BW='e8e2d0', FD='f0a040', SK='6fb3d8')
GLOW = {'LT'}
X0, X1, Y0, Y1, Z0, Z1 = -1.5, 1.5, 0.0, 2.0, 0.3, 2.9      # shop box (front wall at y = 0)
DX0, DX1 = -0.75, 0.75                                        # doorway
BONES = [('root', (0, 0, 0), (0, 0, 0.3), None),
         ('doorL', (DX0, -0.02, 1.2), (DX0, -0.02, 1.8), 'root'),
         ('doorR', (DX1, -0.02, 1.2), (DX1, -0.02, 1.8), 'root'),
         ('leaf', (1.0, -0.4, 0.6), (1.0, -0.4, 1.0), 'root'),
         ('flag', (X1 - 0.2, 0.2, 3.4), (X1 - 0.2, 0.2, 3.0), 'root')]
PREVIEW = dict(target=(0, 0.3, 1.4), ortho=5.0, shots=[('Busy', 25)], loop='Idle')


def boards(span, y0, y1, x0, x1, z0, z1, bone, w=0.16, keys=('W2', 'W1', 'W2', 'W3')):
    """wall of vertical boards between x0..x1 (front/back walls)"""
    x, i = x0, 0
    while x < x1 - 1e-6:
        span(y0, y1, x, min(x + w, x1), z0, z1, keys[i % len(keys)], bone)
        x += w; i += 1


def sboards(span, x0, x1, y0, y1, z0, z1, bone, w=0.16, keys=('W2', 'W1', 'W2', 'W3')):
    """side wall of vertical boards between y0..y1"""
    y, i = y0, 0
    while y < y1 - 1e-6:
        span(y, min(y + w, y1), x0, x1, z0, z1, keys[i % len(keys)], bone)
        y += w; i += 1


def build(K):
    span = K.span
    # stone footing, floor, walls of boards; front wall has the doorway
    span(Y0 - 0.02, Y1 + 0.02, X0 - 0.02, X1 + 0.02, 0.0, Z0, 'GY', 'root')
    for x in (X0 + 0.3, 0.0, X1 - 0.3):
        span(Y0 - 0.025, Y0 - 0.02, x - 0.15, x + 0.15, 0.08, 0.2, 'G3', 'root')      # vents in the footing
    floor(span, X0, X1, Y0, Y1, Z0 + 0.04, 'root', keys=('W3', 'W4'))
    boards(span, Y0, Y0 + 0.06, X0, DX0, Z0, Z1, 'root')
    boards(span, Y0, Y0 + 0.06, DX1, X1, Z0, Z1, 'root')
    boards(span, Y0, Y0 + 0.06, DX0, DX1, 2.2, Z1, 'root')
    boards(span, Y1 - 0.06, Y1, X0, X1, Z0, Z1, 'root')
    sboards(span, X0, X0 + 0.06, Y0 + 0.06, Y1 - 0.06, Z0, Z1, 'root')
    sboards(span, X1 - 0.06, X1, Y0 + 0.06, Y1 - 0.06, Z0, Z1, 'root')
    for x in (X0, X1 - 0.1):                                                              # corner posts
        for y in (Y0 - 0.02, Y1 - 0.08):
            span(y, y + 0.1, x, x + 0.1, Z0, Z1, 'W4', 'root')
    span(Y0 - 0.04, Y0, DX0 - 0.06, DX1 + 0.06, 2.2, 2.28, 'W4', 'root')                  # door head
    # side windows (sky-blue glass) with shutters held open + a sill, on the outside face of each side wall
    for xa, xb in ((X0 - 0.012, X0), (X1, X1 + 0.012)):
        span(0.7, 1.3, xa, xb, 1.3, 1.9, 'SK', 'root')
        span(0.65, 1.35, min(xa, xb) - 0.03, max(xa, xb) + 0.03, 1.24, 1.3, 'W4', 'root')
        for yy in (0.48, 1.32):
            span(yy, yy + 0.2, min(xa, xb) - 0.02, max(xa, xb) + 0.02, 1.3, 1.9, 'W3', 'root')
    # flat roof: slab with studs, a parapet lip, a sign board on top of the front
    span(Y0 - 0.1, Y1 + 0.1, X0 - 0.1, X1 + 0.1, Z1, Z1 + 0.12, 'W3', 'root')
    span(Y0 - 0.1, Y1 + 0.1, X0 - 0.1, X0 + 0.02, Z1 + 0.12, Z1 + 0.24, 'W4', 'root')
    span(Y0 - 0.1, Y1 + 0.1, X1 - 0.02, X1 + 0.1, Z1 + 0.12, Z1 + 0.24, 'W4', 'root')
    span(Y1 - 0.02, Y1 + 0.1, X0 + 0.02, X1 - 0.02, Z1 + 0.12, Z1 + 0.24, 'W4', 'root')
    span(Y0 - 0.1, Y0 + 0.02, X0 + 0.02, X1 - 0.02, Z1 + 0.12, Z1 + 0.24, 'W4', 'root')
    span(Y0 - 0.08, Y0 - 0.02, -1.0, 1.0, Z1 + 0.24, Z1 + 0.8, 'W4', 'root')              # sign frame
    span(Y0 - 0.1, Y0 - 0.08, -0.92, 0.92, Z1 + 0.3, Z1 + 0.74, 'SG', 'root')               # blank sign face
    span(Y0 - 0.11, Y0 - 0.1, -0.85, 0.85, Z1 + 0.5, Z1 + 0.52, 'S2', 'root')
    for x in (-0.8, 0.8):
        span(Y0 - 0.02, Y0 + 0.08, x - 0.03, x + 0.03, Z1 + 0.24, Z1 + 0.7, 'W4', 'root')   # sign struts
    # little pennant on a pole at the roof corner
    span(0.17, 0.23, X1 - 0.23, X1 - 0.17, Z1 + 0.24, 3.45, 'ME', 'root')
    span(0.19, 0.21, X1 - 0.17, X1 + 0.25, 3.15, 3.4, 'RD', 'flag')
    span(0.19, 0.21, X1 + 0.25, X1 + 0.38, 3.22, 3.33, 'R2', 'flag')
    # folding doors swung open flat against the front wall (two leaves per side, hinged on the doorway edge)
    for b, sg, xe in (('doorL', -1, DX0), ('doorR', 1, DX1)):
        for i in range(2):
            a, c = sorted((xe + sg * 0.37 * i, xe + sg * 0.37 * (i + 1)))
            span(-0.05, -0.0, a, c, Z0, 2.18, 'W1' if i else 'W2', b)
            span(-0.06, -0.05, a + 0.06, c - 0.06, Z0 + 0.15, Z0 + 0.85, 'W3', b)          # lower panel
            span(-0.06, -0.05, a + 0.06, c - 0.06, Z0 + 1.0, 2.05, 'W3', b)                # upper panel
            span(-0.065, -0.06, c - 0.1 if sg < 0 else a + 0.04, c - 0.04 if sg < 0 else a + 0.1, 1.2, 1.26, 'ME', b)   # pull
    # counter of bowls just inside, shelves on the back wall
    span(0.5, 0.95, -1.2, 0.6, Z0 + 0.04, Z0 + 0.95, 'W2', 'root')
    span(0.48, 0.97, -1.22, 0.62, Z0 + 0.95, Z0 + 1.0, 'W1', 'root')
    for i, k in enumerate(('BW', 'FD', 'BW', 'BW', 'FD')):
        x = -1.1 + i * 0.32
        span(0.6, 0.82, x, x + 0.22, Z0 + 1.0, Z0 + 1.1, k, 'root')
        span(0.64, 0.78, x + 0.04, x + 0.18, Z0 + 1.1, Z0 + 1.12, 'FD' if k == 'BW' else 'RD', 'root')
    for z in (1.5, 2.0):
        span(Y1 - 0.3, Y1 - 0.06, X0 + 0.1, X1 - 0.1, z, z + 0.04, 'W4', 'root')
        for i in range(6):
            x = X0 + 0.25 + i * 0.45
            span(Y1 - 0.25, Y1 - 0.1, x, x + 0.16, z + 0.04, z + 0.26, ('CL', 'RD', 'GN', 'CL', 'FD', 'BW')[i], 'root')
    # a hanging lamp in the doorway
    span(-0.31, -0.29, -0.01, 0.01, 2.0, 2.2, 'BK', 'root')
    span(-0.36, -0.24, -0.06, 0.06, 1.88, 2.0, 'LT', 'root')
    # front deck on short posts, two steps on the left, two tables with stools
    for x in (X0 + 0.05, 0.0, X1 + 0.35):
        span(-1.6, -1.5, x - 0.05, x + 0.05, 0.0, Z0 - 0.06, 'W4', 'root')
    floor(span, X0, X1 + 0.4, -1.6, Y0, Z0, 'root')
    span(-1.65, -1.6, X0, X1 + 0.4, Z0 - 0.12, Z0, 'W3', 'root')
    span(-1.3, -0.7, X0 - 0.35, X0, 0.0, 0.15, 'GY', 'root')                               # stone step
    span(-1.28, -0.72, X0 - 0.33, X0 - 0.02, 0.15, 0.17, 'G3', 'root')
    for tx in (-0.55, 0.85):
        table(span, tx, -0.9, 'root', w=0.7, d=0.6, z=Z0)
        for cx in (tx - 0.5, tx + 0.5):
            legs(span, cx - 0.14, cx + 0.14, -1.04, -0.76, Z0, Z0 + 0.42, 'W3', 'root', 0.05)
            span(-1.06, -0.74, cx - 0.16, cx + 0.16, Z0 + 0.42, Z0 + 0.46, 'W1', 'root')
    plant(span, 1.0, -0.4, Z0, 'root', 'leaf')
    # detail level C: back has a water tank + pipe, a power box and wires; sides get a hose reel and a crate
    span(Y1 + 0.05, Y1 + 0.55, -0.9, -0.3, 0.0, 0.9, 'SK', 'root')
    span(Y1 + 0.08, Y1 + 0.52, -0.87, -0.33, 0.9, 0.95, 'G3', 'root')
    span(Y1 + 0.0, Y1 + 0.05, -0.62, -0.58, 0.6, 2.6, 'G3', 'root')
    span(Y1 + 0.0, Y1 + 0.06, 0.6, 0.9, 1.6, 2.0, 'GY', 'root')
    span(Y1 + 0.06, Y1 + 0.07, 0.7, 0.8, 1.75, 1.85, 'RD', 'root')
    span(Y1 + 0.0, Y1 + 0.03, 0.74, 0.76, 2.0, 2.9, 'BK', 'root')
    span(0.3, 0.6, X1, X1 + 0.08, 0.6, 0.9, 'GN', 'root')
    span(1.2, 1.6, X0 - 0.45, X0 - 0.05, 0.0, 0.35, 'W3', 'root')
    span(1.22, 1.58, X0 - 0.43, X0 - 0.07, 0.35, 0.4, 'W4', 'root')


def idle(f):   # doors creak in the breeze, the pennant flutters, the plant nods
    ph = TAU * f / 110
    return {'doorL': (0, 0, 4 + 3 * S(ph)), 'doorR': (0, 0, -4 - 3 * S(ph + 1.3)),
            'leaf': (5 * S(ph * 2), 4 * S(ph * 2 + 1), 0), 'flag': (0, 0, 15 * S(ph * 4) + 8 * S(ph * 7))}


def busy(f):   # click: doors swing out from the wall to wave guests in, then fold back
    u = f / 70
    k = EASE(u / 0.3) if u < 0.6 else 1 - EASE((u - 0.6) / 0.4)
    d = idle(f)
    d['doorL'] = (0, 0, 4 + 50 * k)
    d['doorR'] = (0, 0, -4 - 50 * k)
    return d


CLIPS = {'Idle': (110, idle), 'Busy': (70, busy)}

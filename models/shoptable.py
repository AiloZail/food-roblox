# โต๊ะพับ + ผ้าปูลายตาราง (หน้าร้าน) — ref: design/refs/equipment/C-shopfront.jpeg (item 2): grey folding X legs, red-and-white
# checked plastic cloth hanging over the front and back edges. 0.9 x 0.6 m top, 0.72 m tall.
import math
TAU = math.tau

NAME = 'ShopTable'
STUDS = 4.5  # x1.5 game scale for big equipment (user 2026-12-10 picked B); real-scale value was 3.0:~3 studs per real metre (user: "ให้เทียบกับขนาดของตัวในเกมนะ")
PALETTE = dict(CR='e0463a', CW='f6f2ea', LG='a9aeb6', LD='7a7f88', BK='2e2e33', TP='d9d4c8', J1='c4321f', J2='f7f5ee', J3='a5642a', J4='e8d9a0', JL='e6e8ec', PK='f4b6c8', WD='8a5a32', CS='e8c98a')
GLOW = set()
H, X, Y, T = 0.72, 0.45, 0.30, 0.075   # top height, half length, half depth, cloth tile
BONES = [('root', (0, 0, 0), (0, 0, 0.3), None),
         ('clothF', (0, -Y, H), (0.1, -Y, H), 'root'),
         ('clothB', (0, Y, H), (0.1, Y, H), 'root')]
PREVIEW = dict(target=(0, 0, 0.4), ortho=1.6, shots=[('Flutter', 12)], loop='Flutter')


def tile(i, j):
    return 'CR' if (i + j) % 2 == 0 else 'CW'


def build(K):
    span = K.span
    # folding legs: an X on each side (stepped diagonals), feet and the top frame
    for sx in (1, -1):
        x = sx * (X - 0.08)
        for i in range(12):
            z0 = 0.02 + i * (H - 0.08) / 12; z1 = z0 + (H - 0.08) / 12 + 0.01
            t = i / 11
            for sgn in (1, -1):
                yc = sgn * (-0.22 + 0.44 * t)
                span(yc - 0.022, yc + 0.022, x - 0.015, x + 0.015, z0, z1, 'LG', 'root')
        span(-0.01, 0.01, x - 0.02, x + 0.02, H / 2 - 0.02, H / 2 + 0.02, 'LD', 'root')   # pivot bolt
        for sgn in (1, -1):
            span(sgn * 0.22 - 0.035, sgn * 0.22 + 0.035, x - 0.02, x + 0.02, 0.0, 0.025, 'BK', 'root')
    span(-0.24, 0.24, -X + 0.06, X - 0.06, H - 0.06, H - 0.03, 'LD', 'root')         # frame
    span(-Y, Y, -X, X, H - 0.03, H - 0.005, 'TP', 'root')                             # table top
    # cloth on top: red sheet + white tiles (fewer parts)
    span(-Y, Y, -X, X, H - 0.005, H + 0.006, 'CR', 'root')
    ni, nj = int(2 * X / T), int(2 * Y / T)
    for i in range(ni):
        for j in range(nj):
            span(-Y + j * T, -Y + (j + 1) * T, -X + i * T, -X + (i + 1) * T, H - 0.005, H + 0.008, tile(i, j), 'root') if tile(i, j) == 'CW' else None
    # side drops (left/right) fixed, front/back drops on their own bones so they flutter
    for sx in (1, -1):
        for j in range(nj):
            for k in range(3):
                x0, x1 = sorted((sx * X, sx * (X + 0.008)))
                span(-Y + j * T, -Y + (j + 1) * T, x0, x1, H - (k + 1) * T, H - k * T, tile(j, k), 'root')
    for nm, sy in (('clothF', -1), ('clothB', 1)):
        for i in range(ni):
            for k in range(4):
                y0, y1 = sorted((sy * Y, sy * (Y + 0.008)))
                span(y0, y1, -X + i * T, -X + (i + 1) * T, H - (k + 1) * T, H - k * T + 0.008, tile(i, k), nm)
    # detail level C (user pick 2026-12-10): every side gets something to look at
    Z = H + 0.008
    span(-0.06, 0.06, -0.11, 0.11, Z, Z + 0.015, 'LD', 'root')                     # condiment caddy: four jars
    for i, k in enumerate(('J1', 'J2', 'J3', 'J4')):
        x = -0.095 + i * 0.05
        span(-0.045, 0.045, x, x + 0.04, Z + 0.015, Z + 0.075, k, 'root')
        span(-0.04, 0.04, x + 0.005, x + 0.035, Z + 0.075, Z + 0.09, 'JL', 'root')
    span(-0.01, 0.01, -0.11, 0.11, Z + 0.09, Z + 0.12, 'LD', 'root')               # caddy handle
    span(-0.05, 0.05, 0.22, 0.32, Z, Z + 0.11, 'PK', 'root')                       # tissue roll
    span(-0.015, 0.015, 0.255, 0.285, Z + 0.11, Z + 0.115, 'LG', 'root')
    span(-0.04, 0.04, -0.34, -0.26, Z, Z + 0.12, 'WD', 'root')                     # chopstick cup
    for d in (-0.02, 0.0, 0.02):
        span(d - 0.005, d + 0.005, -0.31 + d, -0.30 + d, Z + 0.12, Z + 0.20, 'CS', 'root')
    for sx in (1, -1):
        span(-0.20, 0.20, sx * (X - 0.08) - 0.01, sx * (X - 0.08) + 0.01, 0.10, 0.12, 'LD', 'root')   # foot bar


def flutter(f):   # sea breeze lifts the hanging cloth, back lags the front
    a = 0.5 + 0.5 * math.sin(TAU * f / 60)
    b = 0.5 + 0.5 * math.sin(TAU * (f - 12) / 60)
    g = 0.3 * math.sin(TAU * f * 3 / 60)
    return {'clothF': (-(14 * a + 3 * g), 0, 0), 'clothB': (10 * b + 2 * g, 0, 0)}


CLIPS = {'Flutter': (60, flutter)}

# ร้าน Lv1 แผงริมหาด — ref: design/refs/shop/I-shop-levels.jpeg (1st): a wooden food cart on two wheels under a
# red-and-white striped awning, a black charcoal grill beside it, a prep table, two folding tables with red stools.
import sys, math
sys.path.insert(0, 'D:/Roblox/food/models')
from shopkit import table, stool, legs
S, TAU = math.sin, math.tau

NAME = 'Shop1'
STUDS = 4.5  # x1.5 game scale for buildings/furniture (user 2026-12-10 picked B); real-scale value was 3.0; footprint ~4 x 3.4 m
PALETTE = dict(W1='c9925a', W2='b07a46', W3='8f5f33', W4='6e4526', NL='8d929b', RD='e04a3a', R2='b8362a', WH='f4f1e8',
               BK='2a2c31', B2='3d4047', ME='a8adb5', CO='ff6a2a', LT='ffd27a', GL='bfe6ff', CL='f0e2b0', GN='4f9a4a',
               G2='6fbe5a', PT='b86a3a', SO='5a3a20', FD='f0a040', F2='e86a3a', TN='e8d2a0')
GLOW = {'CO', 'LT'}
GLASS = {'GL'}
BONES = [('root', (0, 0, 0), (0, 0, 0.3), None),
         ('awning', (0, -0.2, 2.0), (0, -0.4, 2.0), 'root'),
         ('wheel', (-1.02, 0.6, 0.32), (-1.1, 0.6, 0.32), 'root'),
         ('sign', (0, -0.32, 1.72), (0, -0.32, 1.45), 'root')]
PREVIEW = dict(target=(0, 0, 0.9), ortho=4.2, shots=[('Busy', 20)], loop='Idle')


def build(K):
    span = K.span
    # cart body: plank box on a frame, drawer fronts, handle bar out the right end
    span(0.3, 1.0, -0.95, 0.95, 0.42, 0.9, 'W2', 'root')
    for x in (-0.95, -0.32, 0.32):
        span(0.29, 0.3, x + 0.04, x + 0.59, 0.48, 0.84, 'W1', 'root')                  # drawer panels
        span(0.285, 0.29, x + 0.26, x + 0.37, 0.64, 0.68, 'ME', 'root')                 # knobs
    span(0.28, 1.02, -0.97, 0.97, 0.36, 0.42, 'W4', 'root')                             # chassis
    span(0.28, 1.02, -0.97, 0.97, 0.9, 0.95, 'W3', 'root')                              # counter top lip
    span(0.6, 0.7, 0.97, 1.35, 0.7, 0.75, 'W4', 'root')                                 # push handle
    span(0.5, 0.8, 1.3, 1.36, 0.7, 0.75, 'W4', 'root')
    span(0.62, 0.68, -0.9, -0.84, 0.0, 0.36, 'W4', 'root')                              # front prop leg
    # wheel on the left side (spins a little as the cart settles)
    K.cyl((-1.0, 0.6, 0.32), (-1.08, 0.6, 0.32), 0.32, 'W3', 'wheel')
    K.cyl((-1.08, 0.6, 0.32), (-1.12, 0.6, 0.32), 0.08, 'ME', 'wheel')
    for a in range(4):
        ang = TAU * a / 8
        K.limb((-1.085, 0.6 + 0.3 * math.cos(ang), 0.32 + 0.3 * math.sin(ang)),
               (-1.085, 0.6 - 0.3 * math.cos(ang), 0.32 - 0.3 * math.sin(ang)), 0.03, 0.03, 'W4', 'wheel')
    # glass display on the counter with skewers inside, a steel pot and a ladle
    span(0.55, 0.95, -0.85, 0.15, 0.95, 1.3, 'GL', 'root')
    span(0.54, 0.96, -0.86, 0.16, 1.3, 1.33, 'W3', 'root')
    for i in range(5):
        x = -0.75 + i * 0.18
        span(0.65, 0.85, x, x + 0.05, 0.98, 1.02, 'FD' if i % 2 else 'F2', 'root')
    span(0.5, 0.85, 0.35, 0.75, 0.95, 1.2, 'ME', 'root')
    span(0.48, 0.87, 0.33, 0.77, 1.18, 1.22, 'B2', 'root')
    span(0.66, 0.69, 0.55, 0.58, 1.2, 1.45, 'ME', 'root')
    # awning: four posts, striped canvas sloping down to the front, scalloped flap edge (bone)
    for x in (-1.0, 1.0):
        for y in (-0.25, 1.05):
            span(y - 0.03, y + 0.03, x - 0.03, x + 0.03, 0.9, 2.05 + (0.15 if y > 0 else 0), 'ME', 'root')
    for i in range(10):
        x0 = -1.1 + i * 0.22
        k = 'RD' if i % 2 == 0 else 'WH'
        for j in range(4):
            y0 = -0.3 + j * 0.36
            span(y0, y0 + 0.36, x0, x0 + 0.22, 2.0 + 0.05 * j, 2.05 + 0.05 * j, k, 'root')
        span(-0.34, -0.3, x0, x0 + 0.22, 1.82, 2.03, k, 'awning')                             # flap
        span(-0.34, -0.3, x0 + 0.05, x0 + 0.17, 1.76, 1.82, k, 'awning')                      # scallop
    span(1.05, 1.1, -1.12, 1.12, 2.13, 2.2, 'R2', 'root')                                      # back edge trim
    # little menu board hanging off the front bar (blank: the game writes on it)
    span(-0.33, -0.31, -0.01, 0.01, 1.62, 1.82, 'ME', 'sign')
    span(-0.35, -0.31, -0.25, 0.25, 1.4, 1.62, 'BK', 'sign')
    span(-0.355, -0.35, -0.22, 0.22, 1.43, 1.59, 'B2', 'sign')
    # charcoal grill on legs, glowing coals, a grate, skewers on it
    GX, GY = -1.65, 0.55
    legs(span, GX - 0.28, GX + 0.28, GY - 0.2, GY + 0.2, 0.0, 0.62, 'BK', 'root', 0.04)
    span(GY - 0.22, GY + 0.22, GX - 0.3, GX + 0.3, 0.62, 0.85, 'BK', 'root')
    span(GY - 0.18, GY + 0.18, GX - 0.26, GX + 0.26, 0.85, 0.87, 'CO', 'root')
    for i in range(6):
        span(GY - 0.19, GY + 0.19, GX - 0.26 + i * 0.1, GX - 0.24 + i * 0.1, 0.88, 0.9, 'ME', 'root')
    for i in range(3):
        span(GY - 0.15 + i * 0.12, GY - 0.11 + i * 0.12, GX - 0.2, GX + 0.2, 0.9, 0.94, 'FD', 'root')
    span(GY - 0.23, GY + 0.23, GX - 0.31, GX + 0.31, 0.3, 0.34, 'B2', 'root')                  # ash shelf
    span(GY + 0.22, GY + 0.24, GX - 0.05, GX + 0.05, 0.7, 0.78, 'ME', 'root')                  # vent
    # prep table on the right: cutting board, bottles, a basket of limes
    PX, PY = 1.7, 0.6
    legs(span, PX - 0.35, PX + 0.35, PY - 0.3, PY + 0.3, 0.0, 0.78, 'W3', 'root', 0.05)
    span(PY - 0.32, PY + 0.32, PX - 0.38, PX + 0.38, 0.78, 0.83, 'W1', 'root')
    span(PY - 0.15, PY + 0.1, PX - 0.3, PX + 0.05, 0.83, 0.86, 'TN', 'root')
    for i, k in enumerate(('RD', 'CL', 'GN')):
        span(PY + 0.12, PY + 0.2, PX + 0.08 + i * 0.09, PX + 0.15 + i * 0.09, 0.83, 1.0, k, 'root')
    span(PY - 0.25, PY - 0.08, PX + 0.12, PX + 0.32, 0.83, 0.9, 'W3', 'root')
    for dx in (0.15, 0.22, 0.28):
        span(PY - 0.2, PY - 0.13, PX + dx - 0.03, PX + dx + 0.03, 0.9, 0.94, 'G2', 'root')
    span(PY - 0.28, PY + 0.28, PX - 0.33, PX + 0.33, 0.25, 0.28, 'W2', 'root')                 # lower shelf
    span(PY - 0.2, PY + 0.0, PX - 0.25, PX - 0.05, 0.28, 0.5, 'WH', 'root')                     # ice box
    span(PY - 0.21, PY + 0.01, PX - 0.26, PX - 0.04, 0.5, 0.53, 'RD', 'root')
    # two folding tables with red stools in front
    for tx, ty in ((-0.8, -1.2), (0.9, -1.0)):
        table(span, tx, ty, 'root', w=0.7, d=0.6, h=0.7, top='W1', leg='ME')
        stool(span, tx - 0.55, ty, 'root')
        stool(span, tx + 0.55, ty + 0.05, 'root')
    # detail level C: back of the cart gets a gas bottle + a towel, the left side a hanging pan, ground scraps
    span(1.02, 1.28, -0.6, -0.36, 0.0, 0.5, 'RD', 'root')
    span(1.1, 1.2, -0.52, -0.44, 0.5, 0.58, 'ME', 'root')
    span(1.0, 1.02, 0.2, 0.5, 0.55, 0.85, 'WH', 'root')
    span(0.5, 0.7, -0.99, -0.97, 0.55, 0.8, 'B2', 'root')
    span(0.58, 0.62, -0.985, -0.975, 0.8, 0.9, 'ME', 'root')


def idle(f):   # breeze: the awning flap lifts and settles, the menu board swings, the wheel creaks back and forth
    ph = TAU * f / 96
    return {'awning': (-8 * (0.5 + 0.5 * S(ph)) - 3 * S(ph * 3), 0, 0), 'sign': (6 * S(ph + 0.6), 0, 3 * S(ph * 2)),
            'wheel': (4 * S(ph * 0.5), 0, 0)}


def busy(f):   # a gust when the stall is clicked: the flap snaps up, the board spins half round and back
    u = f / 60
    d = idle(f)
    d['awning'] = (-35 * S(math.pi * min(u * 1.6, 1)), 0, 0)
    d['sign'] = (10 * S(TAU * u * 2), 0, 25 * S(math.pi * u))
    return d


CLIPS = {'Idle': (96, idle), 'Busy': (60, busy)}

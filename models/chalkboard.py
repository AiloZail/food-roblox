# กระดานพยากรณ์ (หน้าร้าน) — ref: design/refs/equipment/C-shopfront.jpeg (item 4): A-frame wooden easel, black board, a
# cross bar. The board carries chalk doodles (a fish, a bowl, dashes) since the menu text is drawn by the game UI later.
import math
TAU = math.tau

NAME = 'Chalkboard'
STUDS = 4.5  # x1.5 game scale for big equipment (user 2026-12-10 picked B); real-scale value was 3.0:~3 studs per real metre; 1.0 m tall, 0.6 m wide
PALETTE = dict(W1='a06a3c', W2='87562e', W3='6d4424', BB='2b2b2f', CW='f4f1e8', CY='f2d04a', CP='f08aa0', CB='7cc6f0', ME='9aa0a8', ER='3d6fb0', EF='d9d4c8', CD2='6a6a70', RP='c9a26a', FT='222226')
GLOW = set()
HT, HW = 1.0, 0.30
BONES = [('root', (0, 0, 0), (0, 0, 0.3), None),
         ('front', (0, 0, HT), (0.1, 0, HT), 'root'),            # front panel hangs from the top hinge
         ('back', (0, 0, HT), (0.1, 0, HT), 'root')]
PREVIEW = dict(target=(0, 0, 0.5), ortho=1.6, shots=[('Sway', 15)], loop='Sway')
LEAN = 0.22   # foot distance from the hinge line (front panel feet at y=-LEAN)


def panel(span, sy, bone, board):
    # stepped lean: 10 slices from the hinge (y=0, z=HT) down to the feet (y=sy*LEAN, z=0)
    n = 10
    for i in range(n):
        z0 = HT - (i + 1) * HT / n; z1 = HT - i * HT / n + 0.005
        yc = sy * LEAN * (i + 0.5) / n
        for x0, x1 in ((-HW, -HW + 0.05), (HW - 0.05, HW)):
            span(yc - 0.02, yc + 0.02, x0, x1, z0, z1, 'W2', bone)                          # side rails
        if board and 0.32 < z0 < HT - 0.08:
            span(yc - 0.012, yc + 0.012, -HW + 0.05, HW - 0.05, z0, z1, 'BB', bone)         # board
    zc = HT - 0.06; yc = sy * LEAN * 0.06
    span(yc - 0.022, yc + 0.022, -HW, HW, zc - 0.05, zc, 'W1', bone)                        # top rail
    zb = 0.30; yb = sy * LEAN * (1 - zb / HT)
    span(yb - 0.024, yb + 0.024, -HW, HW, zb - 0.05, zb, 'W1', bone)                        # bottom rail / ledge
    if board:
        span(yb - 0.06, yb, -HW + 0.05, HW - 0.05, zb - 0.01, zb, 'W3', bone)              # chalk ledge
        span(yb - 0.05, yb - 0.03, -0.10, -0.04, zb, zb + 0.02, 'CW', bone)                 # chalk sticks
        span(yb - 0.05, yb - 0.03, 0.02, 0.06, zb, zb + 0.02, 'CY', bone)


def doodles(span, bone):
    # flat chalk shapes just proud of the board; board plane: y = -LEAN*(1 - z/HT) - 0.012
    def at(z): return -LEAN * (1 - z / HT) - 0.014
    def mark(x0, x1, z0, z1, k):
        y = at((z0 + z1) / 2)
        span(y - 0.004, y, x0, x1, z0, z1, k, bone)
    # fish (body + tail + eye) top-left
    mark(-0.20, -0.06, 0.78, 0.82, 'CW'); mark(-0.18, -0.08, 0.76, 0.84, 'CW'); mark(-0.06, -0.03, 0.75, 0.85, 'CW')
    mark(-0.18, -0.16, 0.80, 0.82, 'BB')
    # bowl (rice) top-right
    mark(0.06, 0.20, 0.78, 0.80, 'CY'); mark(0.08, 0.18, 0.75, 0.78, 'CY'); mark(0.09, 0.17, 0.80, 0.84, 'CW')
    # price dashes and stars
    for i, k in enumerate(('CP', 'CB', 'CW')):
        z = 0.64 - i * 0.08
        mark(-0.20, 0.02, z, z + 0.02, k)
        mark(0.10, 0.18, z, z + 0.02, 'CY')


def build(K):
    panel(K.span, -1, 'front', True)
    panel(K.span, 1, 'back', False)
    doodles(K.span, 'front')
    for sx in (1, -1):
        K.span(-0.025, 0.025, sx * HW - 0.01 if sx > 0 else sx * HW - 0.0, sx * HW + 0.01 if sx > 0 else sx * HW + 0.02, HT - 0.04, HT + 0.01, 'ME', 'root')  # hinges
    # detail level C (user pick 2026-12-10): every side gets something to look at
    span = K.span
    yb = -LEAN * (1 - 0.30 / HT)
    span(yb - 0.05, yb - 0.02, 0.10, 0.20, 0.30, 0.33, 'ER', 'front')             # eraser on the ledge
    span(yb - 0.05, yb - 0.02, 0.10, 0.20, 0.33, 0.34, 'EF', 'front')
    def at(z): return -LEAN * (1 - z / HT) - 0.014
    for x0, x1, z0, z1 in ((-0.22, -0.08, 0.40, 0.44), (0.04, 0.22, 0.86, 0.89), (-0.05, 0.10, 0.46, 0.49)):
        y = at((z0 + z1) / 2)
        span(y - 0.003, y, x0, x1, z0, z1, 'CD2', 'front')                          # chalk dust smudges
    span(-0.12, 0.12, -HW + 0.01, -HW + 0.02, 0.45, 0.46, 'RP', 'root')              # rope that stops the legs spreading
    span(-0.12, 0.12, HW - 0.02, HW - 0.01, 0.45, 0.46, 'RP', 'root')
    for sy, bone in ((-1, 'front'), (1, 'back')):
        for sx in (1, -1):
            yc = sy * LEAN * 0.95
            span(yc - 0.025, yc + 0.025, sx * (HW - 0.025) - 0.03, sx * (HW - 0.025) + 0.03, 0.0, 0.02, 'FT', bone)   # rubber feet


def sway(f):   # breeze nudges the front panel; the back leg barely moves
    a = math.sin(TAU * f / 90)
    return {'front': (2.2 * a, 0, 0), 'back': (-0.6 * a, 0, 0)}


CLIPS = {'Sway': (90, sway)}

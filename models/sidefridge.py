# ตู้เย็นข้างเตา (ครัวขั้นต่อไป) — ref: design/refs/equipment/B-kitchen-upgrade.jpeg (row 4): small blue-grey under-counter
# fridge, one door with a long handle on the right, vent grille at the bottom, short feet. Hollow inside, lit, stocked.
EASE = lambda u: u * u * (3 - 2 * u)

NAME = 'SideFridge'
STUDS = 4.5  # x1.5 game scale for big equipment (user 2026-12-10 picked B); real-scale value was 3.0:~3 studs per real metre (user: "ให้เทียบกับขนาดของตัวในเกมนะ"); 0.6 x 0.6 x 0.85 m
PALETTE = dict(B1='7f9bb5', B2='9db5cb', B3='66809a', B4='465a70', CH='c9ced6', BK='222226', VT='2f3e4e', IW='eef3f6',
               IS='cfd8de', LT='fff6d8', GB='4fb06a', RB='e0463a', YB='f2c531', MK='f4f4ee', BL='3d7fd6', FS='f08a5d', CD='2a3038', LB='f4f1e8', BU='2a2a2e', RS='b8bec6')
GLOW = {'LT'}
W, D, H = 0.30, 0.30, 0.85
BONES = [('root', (0, 0, 0), (0, 0, 0.3), None), ('door', (-W, -D, 0.50), (-W, -D, 0.65), 'root')]
PREVIEW = dict(target=(0, 0, 0.45), ortho=1.5, shots=[('Open', 24)], loop='Open')


def build(K):
    span, sym = K.span, K.sym
    for sx in (1, -1):
        for sy in (1, -1):
            span(sy * 0.22 - 0.035, sy * 0.22 + 0.035, sx * 0.22 - 0.035, sx * 0.22 + 0.035, 0.0, 0.05, 'BK', 'root')
    span(D - 0.04, D, -W, W, 0.05, H, 'B1', 'root')                                 # back
    sym(-D, D - 0.04, W - 0.04, W, 0.05, H, 'B3', 'root')                           # sides
    span(-D, D - 0.04, -W + 0.04, W - 0.04, H - 0.04, H, 'B2', 'root')              # top
    span(-D, D - 0.04, -W + 0.04, W - 0.04, 0.05, 0.22, 'B4', 'root')               # base with the compressor
    for i in range(2):
        for j in range(3):
            x = -0.20 + j * 0.15
            span(-D - 0.01, -D, x, x + 0.10, 0.09 + i * 0.06, 0.12 + i * 0.06, 'VT', 'root')   # vent slots
    # inside
    span(D - 0.06, D - 0.04, -W + 0.04, W - 0.04, 0.22, H - 0.04, 'IW', 'root')
    sym(-D + 0.02, D - 0.06, W - 0.06, W - 0.04, 0.22, H - 0.04, 'IW', 'root')
    span(-D + 0.02, D - 0.06, -W + 0.06, W - 0.06, 0.50, 0.52, 'IS', 'root')
    span(0.10, 0.20, -0.10, 0.10, H - 0.07, H - 0.04, 'LT', 'root')
    span(-0.05, 0.15, -0.20, -0.06, 0.22, 0.30, 'GB', 'root')                       # greens box
    span(-0.02, 0.12, 0.02, 0.10, 0.22, 0.40, 'RB', 'root')                         # chilli sauce
    span(0.00, 0.10, 0.03, 0.09, 0.40, 0.44, 'YB', 'root')
    span(-0.10, 0.16, 0.12, 0.22, 0.22, 0.28, 'BL', 'root')                         # fish tray
    span(-0.06, 0.12, 0.14, 0.20, 0.28, 0.30, 'FS', 'root')
    span(-0.05, 0.15, -0.20, -0.04, 0.52, 0.62, 'MK', 'root')                       # milk
    span(-0.02, 0.14, 0.00, 0.20, 0.52, 0.60, 'YB', 'root')                         # container
    # door (bone 'door', hinged on its left edge -X), long handle on the right
    span(-D - 0.04, -D, -W, W, 0.22, H - 0.04, 'B2', 'door')
    span(-D - 0.05, -D - 0.04, -W + 0.04, W - 0.04, 0.26, H - 0.08, 'B1', 'door')
    span(-D - 0.08, -D - 0.05, W - 0.08, W - 0.05, 0.40, 0.70, 'CH', 'door')
    for z in (0.30, 0.70):
        span(-D - 0.05, -D - 0.04, -W, -W + 0.03, z, z + 0.05, 'CH', 'door')       # hinges
    # detail level C (user pick 2026-12-10): every side gets something to look at
    for i in range(7):                                                              # condenser grid (back)
        z = 0.28 + i * 0.075
        span(D, D + 0.015, -0.20, 0.20, z, z + 0.02, 'CD', 'root')
    for i in range(7):
        x = -0.18 + i * 0.06
        span(D + 0.015, D + 0.022, x, x + 0.008, 0.26, 0.78, 'CD', 'root')
    span(D, D + 0.02, 0.20, 0.22, 0.02, 0.20, 'BK', 'root')                         # cord + plug
    span(D, D + 0.22, 0.20, 0.22, 0.0, 0.02, 'BK', 'root')
    span(D + 0.22, D + 0.28, 0.19, 0.23, 0.0, 0.04, 'BK', 'root')
    span(D, D + 0.005, -0.24, -0.10, 0.10, 0.18, 'LB', 'root')                      # rating label
    for i, k in enumerate(('RB', 'BL', 'GB')):
        span(D + 0.005, D + 0.008, -0.22, -0.12 - i * 0.02, 0.155 - i * 0.02, 0.165 - i * 0.02, k, 'root')
    for sx in (1, -1):
        span(D - 0.02, D + 0.02, min(sx * 0.26, sx * W), max(sx * 0.26, sx * W), H - 0.08, H, 'BU', 'root')  # corner bumpers
        span(D, D + 0.007, sx * 0.25 - 0.01, sx * 0.25 + 0.01, 0.80, 0.82, 'RS', 'root')
    span(-D - 0.058, -D - 0.05, -0.20, -0.06, 0.56, 0.70, 'LB', 'door')             # note on the door
    for i in range(3):
        span(-D - 0.061, -D - 0.058, -0.18, -0.10 + (i % 2) * 0.02, 0.66 - i * 0.025, 0.668 - i * 0.025, 'BL', 'door')
    span(-D - 0.065, -D - 0.058, -0.14, -0.12, 0.69, 0.71, 'RB', 'door')            # pin magnet
    span(-D - 0.062, -D - 0.05, 0.02, 0.10, 0.36, 0.40, 'YB', 'door')               # fish magnet
    span(-D - 0.062, -D - 0.05, 0.10, 0.13, 0.35, 0.41, 'YB', 'door')
    span(-D - 0.065, -D - 0.062, 0.04, 0.05, 0.38, 0.39, 'BK', 'door')
    # sides too (user: "ด้านข้างด้วยสิ")
    for i in range(3):
        span(-0.20 + i * 0.13, -0.11 + i * 0.13, -W - 0.01, -W, 0.09, 0.13, 'VT', 'root')   # side vents (-X)
    span(-0.15, 0.05, -W - 0.005, -W, 0.45, 0.65, 'LB', 'root')                    # temperature chart
    for i, k in enumerate(('BL', 'GB', 'YB', 'RB')):
        span(-0.13, -0.03 + i * 0.02, -W - 0.008, -W - 0.005, 0.60 - i * 0.04, 0.62 - i * 0.04, k, 'root')
    span(0.0, 0.04, W, W + 0.04, 0.72, 0.76, 'CH', 'root')                          # towel hook (+X)
    span(-0.04, 0.08, W + 0.02, W + 0.035, 0.42, 0.74, 'GB', 'root')
    span(-0.04, 0.08, W + 0.035, W + 0.038, 0.50, 0.53, 'IW', 'root')
    span(-0.20, -0.14, W, W + 0.02, 0.56, 0.64, 'CH', 'root')                      # bottle opener


def open_(f):
    if f < 14: a = EASE(f / 14) * 1.05
    elif f < 20: a = 1.05 - 0.05 * EASE((f - 14) / 6)
    elif f < 52: a = 1
    elif f < 64: a = 1 - EASE((f - 52) / 12)
    else: a = 0
    return {'door': (0, 0, -100 * a)}


CLIPS = {'Open': (80, open_)}

# ตู้เย็น 2 ประตู (ครัวเริ่มต้น) — ref: design/refs/equipment/A-kitchen-starter.jpeg (row 4)
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))   # idlekit
D = 3   # detail level C picked by the user 2026-12-10 (1 = A, 2 = B)
EASE = lambda u: u * u * (3 - 2 * u)

NAME = 'Fridge'
STUDS = 4.9635  # x1.5 game scale for big equipment (user 2026-12-10 picked B); real-scale value was 3.309:real scale: ~3 studs per real metre = in-game R15 body 5.16 studs as a 1.7 m adult, 1.5 m two-door (user: "ต้องขนาดให้สมจริงๆด้วยนะ", "ให้เทียบกับขนาดของตัวในเกมนะ")
PALETTE = dict(B1='7f9bb5', B2='9db5cb', B3='66809a', B4='465a70', CH='c9ced6', BK='222226', VT='2f3e4e', IW='eef3f6', IS='cfd8de', LT='fff6d8', GB='4fb06a', RB='e0463a', YB='f2c531', MK='f4f4ee', BL='3d7fd6', CD='2a3038', CU='c8743a', LB='f4f1e8', BU='2a2a2e', RS='b8bec6')
GLOW = {'LT'}
BONES = [('root', (0, 0, 0), (0, 0, 0.3), None),
         ('doorTop', (0.38, -0.32, 1.06), (0.38, -0.32, 1.2), 'root'),
         ('doorBot', (0.38, -0.32, 0.53), (0.38, -0.32, 0.7), 'root')]
PREVIEW = dict(target=(0, 0, 0.68), ortho=2.2, shots=[('Open', 22)], loop='Open')


def build(K):
    span, sym = K.span, K.sym
    for sx in (1, -1):
        span(-0.24, -0.16, 0.28 * sx - 0.06, 0.28 * sx + 0.06, 0.0, 0.06, 'BK', 'root')
        span(0.16, 0.24, 0.28 * sx - 0.06, 0.28 * sx + 0.06, 0.0, 0.06, 'BK', 'root')
    # cabinet = shell (back, sides, top, bottom, middle divider) so the doors open onto a real inside
    span(0.24, 0.30, -0.38, 0.38, 0.06, 1.32, 'B1', 'root')                          # back
    sym(-0.30, 0.24, 0.32, 0.38, 0.06, 1.32, 'B1', 'root')                           # sides
    span(-0.30, 0.24, -0.32, 0.32, 1.26, 1.32, 'B1', 'root')                         # top
    span(-0.30, 0.24, -0.32, 0.32, 0.06, 0.26, 'B1', 'root')                         # base (vents in front)
    span(-0.30, 0.24, -0.32, 0.32, 0.80, 0.86, 'B1', 'root')                         # freezer / fridge divider
    # inside: white lining, glass shelves, light strip, food
    span(0.22, 0.24, -0.32, 0.32, 0.26, 1.26, 'IW', 'root')
    sym(-0.28, 0.22, 0.30, 0.32, 0.26, 1.26, 'IW', 'root')
    span(-0.28, 0.22, -0.30, 0.30, 0.52, 0.54, 'IS', 'root')                         # shelf
    span(-0.28, 0.22, -0.30, 0.30, 1.02, 1.04, 'IS', 'root')                         # freezer shelf
    span(-0.08, 0.08, -0.20, 0.20, 1.22, 1.26, 'LT', 'root')                         # light (freezer)
    span(-0.08, 0.08, -0.20, 0.20, 0.76, 0.80, 'LT', 'root')                         # light (fridge)
    span(-0.06, 0.10, -0.26, -0.16, 0.26, 0.44, 'MK', 'root')                        # milk carton
    span(-0.04, 0.08, -0.24, -0.18, 0.44, 0.47, 'BL', 'root')
    span(-0.10, 0.06, -0.08, 0.10, 0.26, 0.34, 'GB', 'root')                         # veg box
    span(-0.02, 0.06, 0.16, 0.22, 0.26, 0.46, 'RB', 'root')                          # sauce bottle
    span(-0.01, 0.05, 0.17, 0.21, 0.46, 0.50, 'YB', 'root')
    span(-0.10, 0.08, -0.22, 0.04, 0.54, 0.62, 'BL', 'root')                         # fish tray
    span(-0.06, 0.04, -0.18, 0.00, 0.62, 0.65, 'IS', 'root')
    span(-0.04, 0.12, 0.08, 0.24, 0.54, 0.66, 'YB', 'root')                          # container
    span(-0.10, 0.10, -0.24, 0.22, 0.86, 0.96, 'IS', 'root')                         # ice tray
    span(-0.06, 0.10, -0.10, 0.18, 1.04, 1.14, 'BL', 'root')                         # frozen box
    sym(-0.28, 0.28, 0.38, 0.39, 0.08, 1.30, 'B3', 'root')                           # side step
    span(-0.30, 0.30, -0.38, 0.38, 1.32, 1.36, 'B2', 'root')                         # top (studded)
    span(-0.305, -0.30, -0.36, 0.36, 0.08, 0.24, 'B4', 'root')                       # kick plate
    for i in range(4):                                                               # vent slots
        for z in (0.11, 0.17):
            span(-0.31, -0.305, -0.30 + i * 0.16, -0.20 + i * 0.16, z, z + 0.025, 'VT', 'root')
    # doors: hinge on the right edge (x=+0.38), handle left
    for b, z0, z1 in (('doorTop', 0.82, 1.30), ('doorBot', 0.26, 0.80)):
        span(-0.34, -0.30, -0.37, 0.37, z0, z1, 'B2', b)
        span(-0.345, -0.34, -0.35, 0.35, z0 + 0.02, z1 - 0.02, 'B1', b)
        span(-0.37, -0.345, -0.32, -0.27, z0 + (z1 - z0) * 0.35, z0 + (z1 - z0) * 0.75, 'CH', b)

    if D >= 1:   # A: condenser grid on the back + power cord and plug
        for i in range(10):
            z = 0.36 + i * 0.08
            span(0.30, 0.315, -0.26, 0.26, z, z + 0.02, 'CD', 'root')
            x = 0.26 if i % 2 == 0 else -0.28
            if i < 9: span(0.30, 0.315, x, x + 0.02, z, z + 0.10, 'CD', 'root')
        for i in range(9):
            x = -0.24 + i * 0.06
            span(0.315, 0.322, x, x + 0.008, 0.34, 1.16, 'CD', 'root')
        span(0.30, 0.32, -0.30, -0.28, 0.02, 0.20, 'BK', 'root')
        span(0.30, 0.52, -0.30, -0.28, 0.0, 0.02, 'BK', 'root')
        span(0.52, 0.58, -0.31, -0.27, 0.0, 0.04, 'BK', 'root')
        for x in (-0.305, -0.285):
            span(0.58, 0.60, x, x + 0.01, 0.015, 0.025, 'CH', 'root')
    if D >= 2:   # B: compressor, rating label, corner bumpers, front hinge caps + badge
        span(0.30, 0.40, -0.10, 0.18, 0.06, 0.24, 'BK', 'root')
        span(0.31, 0.39, -0.08, 0.16, 0.24, 0.26, 'VT', 'root')
        span(0.30, 0.31, 0.10, 0.26, 1.18, 1.27, 'LB', 'root')
        for i, k in enumerate(('RB', 'BL', 'GB')):
            span(0.31, 0.313, 0.12, 0.24 - i * 0.03, 1.245 - i * 0.02, 1.255 - i * 0.02, k, 'root')
        for sx in (1, -1):
            for z0, z1 in ((1.22, 1.32), (0.06, 0.16)):
                span(0.30, 0.34, min(sx * 0.30, sx * 0.38), max(sx * 0.30, sx * 0.38), z0, z1, 'BU', 'root')
        for z1 in (1.30, 0.80):
            span(-0.36, -0.30, 0.38, 0.40, z1 - 0.06, z1 - 0.01, 'CH', 'root')
        span(-0.355, -0.345, 0.04, 0.22, 1.22, 1.26, 'CH', 'doorTop')
        span(-0.358, -0.355, 0.06, 0.20, 1.235, 1.245, 'B4', 'doorTop')
    if D >= 3:   # C: copper pipes, screws, side panel seams, door magnets and a note
        for x in (0.02, 0.12):
            span(0.32, 0.335, x, x + 0.015, 0.26, 0.37, 'CU', 'root')
        span(0.32, 0.335, 0.02, 0.135, 0.30, 0.315, 'CU', 'root')
        for sx in (1, -1):
            for z in (0.18, 1.14):
                span(0.30, 0.307, sx * 0.34 - 0.01, sx * 0.34 + 0.01, z, z + 0.02, 'RS', 'root')
        sym(-0.30, 0.24, 0.38, 0.39, 0.29, 0.31, 'B4', 'root')
        sym(-0.30, 0.24, 0.38, 0.39, 1.05, 1.07, 'B4', 'root')
        span(-0.358, -0.345, -0.22, -0.10, 0.58, 0.70, 'LB', 'doorBot')              # note
        for i in range(3):
            span(-0.361, -0.358, -0.20, -0.12 + (i % 2) * 0.02, 0.66 - i * 0.025, 0.668 - i * 0.025, 'BL', 'doorBot')
        span(-0.365, -0.358, -0.17, -0.15, 0.69, 0.71, 'RB', 'doorBot')               # pin magnet
        span(-0.362, -0.345, 0.06, 0.14, 0.44, 0.48, 'YB', 'doorBot')                 # fish magnet
        span(-0.362, -0.345, 0.14, 0.17, 0.43, 0.49, 'YB', 'doorBot')
        span(-0.365, -0.362, 0.08, 0.09, 0.46, 0.47, 'BK', 'doorBot')
        span(-0.362, -0.345, 0.00, 0.06, 1.00, 1.06, 'GB', 'doorTop')                 # round magnet
    # sides too (user: "ด้านข้างด้วยสิ")
    span(-0.20, 0.05, -0.40, -0.39, 0.70, 1.04, 'LB', 'root')                       # calendar (-X side)
    span(-0.20, 0.05, -0.403, -0.40, 0.96, 1.04, 'RB', 'root')
    for i in range(4):
        span(-0.18, 0.03, -0.402, -0.40, 0.74 + i * 0.05, 0.75 + i * 0.05, 'VT', 'root')
    span(-0.085, -0.065, -0.405, -0.39, 1.05, 1.07, 'CH', 'root')
    for i in range(3):
        span(-0.20 + i * 0.14, -0.10 + i * 0.14, -0.40, -0.39, 0.12, 0.16, 'VT', 'root')   # side vents
    span(0.0, 0.04, 0.39, 0.43, 0.95, 0.99, 'CH', 'root')                           # towel hook (+X side)
    span(-0.04, 0.08, 0.41, 0.425, 0.62, 0.97, 'GB', 'root')                        # towel
    span(-0.04, 0.08, 0.425, 0.428, 0.70, 0.73, 'IW', 'root')
    span(-0.22, -0.16, 0.39, 0.41, 0.80, 0.88, 'CH', 'root')                        # bottle opener


def idle(f):   # user 2026-12-12 "every model moves": the compressor kicks in, the door seals puff open a crack and thunk shut
    from idlekit import rattle
    return {'doorTop': (0, 0, rattle(f - 40, 3, n=2, gap=10)), 'doorBot': (0, 0, rattle(f - 46, 2.5, n=2, gap=10))}


def open_(f):   # top door then bottom door, staggered
    def sw(t):
        if t < 0: return 0
        if t < 16: return EASE(t / 16)
        if t < 40: return 1
        if t < 54: return 1 - EASE((t - 40) / 14)
        return 0
    return {'doorTop': (0, 0, 105 * sw(f)), 'doorBot': (0, 0, 105 * sw(f - 10))}


CLIPS = {'Idle': (120, idle), 'Open': (90, open_)}

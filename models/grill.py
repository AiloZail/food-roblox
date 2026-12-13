# เตาถ่าน 1 ช่อง (ครัวเริ่มต้น) — ref: design/refs/equipment/A-kitchen-starter.jpeg (row 1)
# Box rig (lihfolk-stud-voxel). Units metres, Z up, front = -Y, left = +X. STUDS 5 -> ~4 studs tall.
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))   # idlekit
S, TAU = math.sin, math.tau
EASE = lambda u: u * u * (3 - 2 * u)

NAME = 'Grill'
STUDS = 4.5  # x1.5 game scale for big equipment (user 2026-12-10 picked B); real-scale value was 3.0:real scale: ~3 studs per real metre = in-game R15 body 5.16 studs as a 1.7 m adult, 0.8 m tall cabinet (user: "ต้องขนาดให้สมจริงๆด้วยนะ", "ให้เทียบกับขนาดของตัวในเกมนะ")
PALETTE = dict(RD='d8392b', RL='ef5a44', RS='b42a20', RU='7e1c16', GR='2a2a2f', GD='17171a',
               GL='ff8a1f', CH='b9bdc6', TY='1d1d21', WM='6b6f78', VT='3b1511', FB='241714', AS='6d6a66', WD='8a5a32', WH='f2f2ee')
GLOW = {'GL'}
BONES = [('root', (0, 0, 0), (0, 0, 0.3), None),
         ('body', (0, 0, 0.12), (0, 0, 0.6), 'root'),
         ('door', (0.20, -0.37, 0.34), (0.20, -0.37, 0.5), 'body')]
PREVIEW = dict(target=(0, 0, 0.45), ortho=1.9, shots=[('Open', 20)], loop='Open')


def build(K):
    span, sym = K.span, K.sym
    # cabinet: main red, lighter top band, darker sides, dark underside
    # cabinet built round a firebox opening (x -0.20..0.20, z 0.22..0.46, 0.40 deep) behind the door
    span(0.06, 0.34, -0.54, 0.54, 0.12, 0.66, 'RD', 'body')                         # back block
    span(-0.34, 0.06, -0.54, -0.20, 0.12, 0.66, 'RD', 'body')                        # left of opening
    span(-0.34, 0.06, 0.20, 0.54, 0.12, 0.66, 'RD', 'body')                          # right of opening
    span(-0.34, 0.06, -0.20, 0.20, 0.12, 0.22, 'RD', 'body')                         # below
    span(-0.34, 0.06, -0.20, 0.20, 0.46, 0.66, 'RD', 'body')                         # above
    # firebox lining (dark), ash tray, glowing embers
    span(0.04, 0.06, -0.20, 0.20, 0.22, 0.46, 'FB', 'body')
    span(-0.34, 0.06, -0.20, -0.18, 0.22, 0.46, 'FB', 'body')
    span(-0.34, 0.06, 0.18, 0.20, 0.22, 0.46, 'FB', 'body')
    span(-0.34, 0.06, -0.20, 0.20, 0.44, 0.46, 'FB', 'body')
    span(-0.30, 0.04, -0.18, 0.18, 0.22, 0.25, 'AS', 'body')                        # ash tray
    span(-0.31, -0.29, -0.06, 0.06, 0.25, 0.28, 'CH', 'body')                       # tray pull
    for i, (x, w, h) in enumerate(((-0.11, 0.05, 0.05), (-0.02, 0.06, 0.07), (0.08, 0.05, 0.045), (0.02, 0.04, 0.03))):
        span(-0.20 + i * 0.03, -0.06 + i * 0.02, x - w, x + w, 0.25, 0.25 + h, 'GL', 'body')
    span(-0.34, 0.34, -0.54, 0.54, 0.12, 0.15, 'RU', 'body')
    sym(-0.32, 0.32, 0.54, 0.56, 0.16, 0.64, 'RS', 'body')                  # side panels step out
    span(-0.355, -0.34, -0.52, 0.52, 0.50, 0.515, 'RU', 'body')            # front seam under top band
    # top rim frame round the grate + corner stud blocks
    span(-0.38, 0.38, -0.60, 0.60, 0.66, 0.74, 'RL', 'body')
    for sx in (1, -1):
        span(-0.34, 0.34, 0.44 * sx, 0.58 * sx, 0.74, 0.78, 'RD', 'body')   # raised side blocks (studded)
    # grate: dark frame, glowing coal bed sunk below, bars above
    span(-0.30, 0.30, -0.44, 0.44, 0.735, 0.745, 'GD', 'body')
    span(-0.26, 0.26, -0.40, 0.40, 0.745, 0.77, 'GL', 'body')
    span(-0.31, -0.27, -0.44, 0.44, 0.745, 0.80, 'GR', 'body')
    span(0.27, 0.31, -0.44, 0.44, 0.745, 0.80, 'GR', 'body')
    for i in range(9):
        x = -0.36 + i * 0.09
        span(-0.27, 0.27, x - 0.015, x + 0.015, 0.765, 0.80, 'GR', 'body')
    # front door (own bone, hinge on its right edge at x=+0.20, latch left like the ref): vents + latch
    span(-0.37, -0.34, -0.20, 0.20, 0.22, 0.46, 'RL', 'door')
    for i in range(5):
        x = -0.02 + i * 0.045
        span(-0.38, -0.37, x, x + 0.025, 0.25, 0.31, 'VT', 'door')
    span(-0.39, -0.37, -0.16, -0.11, 0.30, 0.38, 'CH', 'door')              # latch handle
    span(-0.38, -0.37, 0.165, 0.19, 0.27, 0.30, 'GR', 'door')              # hinge nubs
    span(-0.38, -0.37, 0.165, 0.19, 0.38, 0.41, 'GR', 'door')
    # casters
    for sx in (1, -1):
        for sy in (1, -1):
            span(0.25 * sy - 0.05, 0.25 * sy + 0.05, 0.45 * sx - 0.05, 0.45 * sx + 0.05, 0.08, 0.12, 'WM', 'body')
            span(0.25 * sy - 0.04, 0.25 * sy + 0.04, 0.45 * sx - 0.035, 0.45 * sx + 0.035, 0.0, 0.08, 'TY', 'root')

    # detail level C (user pick 2026-12-10): every side gets something to look at
    span(0.34, 0.35, -0.40, 0.40, 0.26, 0.28, 'VT', 'body')                          # back louvres
    span(0.34, 0.35, -0.40, 0.40, 0.34, 0.36, 'VT', 'body')
    span(0.34, 0.35, -0.40, 0.40, 0.42, 0.44, 'VT', 'body')
    for sx in (1, -1):
        for z in (0.18, 0.58):
            span(0.34, 0.35, sx * 0.48 - 0.015, sx * 0.48 + 0.015, z, z + 0.03, 'CH', 'body')   # back screws
    for y in (-0.20, 0.17):
        span(y, y + 0.03, 0.56, 0.60, 0.52, 0.56, 'CH', 'body')                   # towel-bar mounts (+X side)
    span(-0.20, 0.20, 0.59, 0.61, 0.52, 0.55, 'CH', 'body')                       # towel bar
    for y in (-0.08, -0.04):
        span(y, y + 0.012, 0.595, 0.607, 0.34, 0.52, 'CH', 'body')                # tongs hanging off the bar
    span(0.02, 0.04, -0.60, -0.56, 0.56, 0.60, 'GR', 'body')                      # hook (-X side)
    span(0.02, 0.04, -0.585, -0.565, 0.42, 0.56, 'WD', 'body')                    # spatula handle
    span(-0.01, 0.07, -0.585, -0.57, 0.31, 0.42, 'CH', 'body')                    # spatula blade
    span(-0.35, -0.34, -0.48, -0.26, 0.55, 0.61, 'CH', 'body')                    # name plate
    span(-0.353, -0.35, -0.45, -0.29, 0.575, 0.585, 'RU', 'body')
    span(-0.355, -0.34, 0.30, 0.42, 0.28, 0.40, 'CH', 'body')                     # heat gauge
    span(-0.36, -0.355, 0.315, 0.405, 0.295, 0.385, 'WH', 'body')
    span(-0.365, -0.36, 0.355, 0.365, 0.34, 0.38, 'RU', 'body')                   # needle


def idle(f):   # user 2026-12-12 "every model moves": the hot door ticks on its latch as the heat pushes it
    from idlekit import rattle
    return {'door': (0, 0, rattle(f - 20, 3, n=3, gap=6) + rattle(f - 80, 2, n=2, gap=6))}


def open_(f):   # door swings open (anticipation, overshoot), holds, swings shut with a small bounce
    L = 90
    if f < 20: a = EASE(f / 20) * 1.06
    elif f < 28: a = 1.06 - 0.06 * EASE((f - 20) / 8)
    elif f < 60: a = 1
    elif f < 74: a = 1 - EASE((f - 60) / 14)
    else: a = -0.04 * S(math.pi * (f - 74) / 16)
    return {'door': (0, 0, 100 * a)}


CLIPS = {'Idle': (120, idle), 'Open': (90, open_)}

# เคาน์เตอร์สแตนเลส (ครัวเริ่มต้น) — ref: design/refs/equipment/A-kitchen-starter.jpeg (row 5)
NAME = 'Counter'
STUDS = 5.4645  # x1.5 game scale for big equipment (user 2026-12-10 picked B); real-scale value was 3.643:real scale: ~3 studs per real metre = in-game R15 body 5.16 studs as a 1.7 m adult, 0.85 m worktop (user: "ต้องขนาดให้สมจริงๆด้วยนะ", "ให้เทียบกับขนาดของตัวในเกมนะ")
PALETTE = dict(S1='c2c6cd', S2='dde0e5', S3='9a9fa8', S4='6d727b', BK='2a2a2e', PW='f2f2ee', RB='e0463a', RD='a8301f', WD='8a5a32')
GLOW = set()
BONES = [('root', (0, 0, 0), (0, 0, 0.3), None)]
PREVIEW = dict(target=(0, 0, 0.4), ortho=1.9, shots=[('Idle', 5)], loop='Idle')


def build(K):
    span = K.span
    span(-0.36, 0.36, -0.62, 0.62, 0.62, 0.68, 'S2', 'root')                         # top
    span(-0.365, 0.365, -0.625, 0.625, 0.60, 0.62, 'S3', 'root')                     # lip
    for sx in (1, -1):
        for sy in (1, -1):
            x, y = 0.56 * sx, 0.30 * sy
            span(y - 0.04, y + 0.04, x - 0.04, x + 0.04, 0.04, 0.60, 'S1', 'root')    # legs
            span(y - 0.045, y + 0.045, x - 0.045, x + 0.045, 0.0, 0.04, 'BK', 'root') # feet
            span(y - 0.02, y + 0.02, x - 0.02, x + 0.02, 0.68, 0.70, 'S3', 'root')    # rivet studs on top corners
    span(-0.30, 0.30, -0.56, 0.56, 0.16, 0.20, 'S1', 'root')                         # shelf
    span(-0.31, -0.30, -0.56, 0.56, 0.16, 0.20, 'S3', 'root')
    span(-0.30, 0.30, -0.56, 0.56, 0.52, 0.60, 'S4', 'root')                         # apron under top
    # detail level C (user pick 2026-12-10): every side gets something to look at
    span(-0.31, -0.30, -0.22, 0.22, 0.53, 0.59, 'S1', 'root')                       # drawer front
    span(-0.325, -0.31, -0.07, 0.07, 0.55, 0.57, 'S3', 'root')                      # drawer pull
    span(0.33, 0.36, -0.62, 0.62, 0.68, 0.78, 'S1', 'root')                         # back splash
    span(0.31, 0.33, -0.50, 0.50, 0.74, 0.755, 'S3', 'root')                        # utensil rail
    for x, ln, k in ((-0.36, 0.12, 'S3'), (-0.24, 0.10, 'WD'), (0.30, 0.14, 'S3')):
        span(0.30, 0.31, x, x + 0.015, 0.74 - ln, 0.745, k, 'root')                   # hanging ladle, spoon, whisk
        span(0.28, 0.31, x - 0.02, x + 0.035, 0.74 - ln - 0.04, 0.74 - ln, k, 'root')
    for sx in (1, -1):
        span(-0.26, 0.26, 0.56 * sx - 0.02, 0.56 * sx + 0.02, 0.08, 0.10, 'S3', 'root')  # leg braces
    for i in range(4):                                                               # plate stack on the shelf
        r = 0.10 - (i % 2) * 0.01
        span(-0.05 - r, -0.05 + r, -0.38 - r, -0.38 + r, 0.20 + i * 0.02, 0.22 + i * 0.02, 'PW', 'root')
    span(-0.12, 0.16, 0.12, 0.44, 0.20, 0.32, 'RB', 'root')                          # basket
    for x in (0.16, 0.24, 0.32):
        span(-0.125, -0.12, x, x + 0.04, 0.24, 0.29, 'RD', 'root')                    # basket slots
    span(-0.08, 0.12, 0.16, 0.40, 0.32, 0.35, 'RD', 'root')

    # sides too (user: "ด้านข้างด้วยสิ")
    span(-0.10, 0.06, -0.635, -0.625, 0.40, 0.68, 'RB', 'root')                     # tea towel over the -X end
    span(-0.10, 0.06, -0.625, -0.55, 0.68, 0.69, 'RB', 'root')
    span(-0.10, 0.06, -0.638, -0.635, 0.46, 0.48, 'PW', 'root')
    span(-0.08, -0.06, 0.62, 0.70, 0.50, 0.52, 'S3', 'root')                         # paper-roll bracket (+X end)
    span(0.06, 0.08, 0.62, 0.70, 0.50, 0.52, 'S3', 'root')
    span(-0.06, 0.06, 0.64, 0.70, 0.42, 0.56, 'PW', 'root')                          # paper roll



import math
EASE = lambda u: u * u * (3 - 2 * u)

def idle(f):   # placed-down bounce: hop up, land with a tilt, settle (loops on the stand)
    L = 60
    if f < 10: h, t = 0.08 * math.sin(math.pi * f / 10), 4 * math.sin(math.pi * f / 10)
    elif f < 30: h, t = 0.0, -3 * math.exp(-(f - 10) / 5) * math.cos((f - 10) * 0.9)
    else: h, t = 0.0, 0.0
    return {'root': (t, 0, 0), 'root_loc': (0, 0, h)}


CLIPS = {'Idle': (60, idle)}

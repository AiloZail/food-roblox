# เตาถ่านหลายช่อง (ครัวขั้นต่อไป) — ref: design/refs/equipment/B-kitchen-upgrade.jpeg (row 2): long red cabinet, three grill
# bays in a row, knobs, a long handle bar, four doors. Bays are real pits with glowing coals; doors open on charcoal sacks.
import math
EASE = lambda u: u * u * (3 - 2 * u)

NAME = 'LongGrill'
STUDS = 4.5  # x1.5 game scale for big equipment (user 2026-12-10 picked B); real-scale value was 3.0:~3 studs per real metre (user: "ให้เทียบกับขนาดของตัวในเกมนะ"); 1.6 m long, 0.8 m tall
PALETTE = dict(RD='d8392b', RL='ef5a44', RS='b42a20', RU='7e1c16', GR='2a2a2f', GD='17171a', ST='9aa0a8', GL='ff8a1f',
               CH='c9ced6', KN='55595f', IN='241714', SK='c9a66b', SD='8a6a3c', CO='2b2b2b', WH='f2f2ee', WD='8a5a32', MT='a8552a', MD='7e3a1a', FN='d9b878')
GLOW = {'GL'}
TOP, W, D = 0.80, 0.80, 0.30
DOORS = (('dA', -W + 0.03, -0.41, -1), ('dB', -0.39, -0.03, 1), ('dC', 0.03, 0.39, -1), ('dD', 0.41, W - 0.03, 1))
BONES = [('root', (0, 0, 0), (0, 0, 0.3), None)] + [
    (n, ((x0 if s < 0 else x1), -D, 0.30), ((x0 if s < 0 else x1), -D, 0.45), 'root') for n, x0, x1, s in DOORS]
PREVIEW = dict(target=(0, 0, 0.5), ortho=2.6, shots=[('Open', 40)], loop='Open')


def build(K):
    span, sym = K.span, K.sym
    for sx in (1, -1):
        for sy in (1, -1):
            span(sy * 0.24 - 0.04, sy * 0.24 + 0.04, sx * 0.72 - 0.05, sx * 0.72 + 0.05, 0.0, 0.08, 'RU', 'root')
    span(-D, D, -W, W, 0.08, 0.12, 'RU', 'root')
    span(D - 0.03, D, -W, W, 0.12, 0.62, 'RD', 'root')                              # back (lower cabinet)
    sym(-D, D - 0.03, W - 0.03, W, 0.12, 0.62, 'RS', 'root')
    span(-D, D - 0.03, -0.03, 0.03, 0.12, 0.50, 'RD', 'root')                       # middle divider
    span(D - 0.05, D - 0.03, -W + 0.03, W - 0.03, 0.12, 0.50, 'IN', 'root')         # dark lining
    span(-D, D, -W, W, 0.50, 0.62, 'RD', 'root')                                    # control band
    span(-D - 0.01, -D, -W + 0.02, W - 0.02, 0.505, 0.615, 'RL', 'root')
    span(-D - 0.04, -D - 0.01, -0.30, 0.30, 0.545, 0.575, 'CH', 'root')             # long handle bar
    for x in (-0.66, -0.52, 0.52, 0.66):
        span(-D - 0.04, -D - 0.01, x - 0.03, x + 0.03, 0.53, 0.59, 'KN', 'root')
    # charcoal sacks inside
    for x in (-0.55, 0.20):
        span(-0.12, 0.22, x, x + 0.26, 0.12, 0.38, 'SK', 'root')
        span(-0.10, 0.20, x + 0.02, x + 0.24, 0.38, 0.42, 'SD', 'root')
        span(-0.06, 0.14, x + 0.06, x + 0.20, 0.42, 0.44, 'CO', 'root')
    # top: steel frame round three pits; each pit = dark walls, glowing coal bed, bars on top
    span(-D, D, -W, W, 0.62, 0.64, 'GD', 'root')                                    # pit floor
    span(-D, -0.24, -W, W, 0.64, TOP, 'ST', 'root')                                 # front rim
    span(0.24, D, -W, W, 0.64, TOP, 'ST', 'root')                                   # back rim
    for xa, xb in ((-W, -0.74), (-0.27, -0.25), (0.25, 0.27), (0.74, W)):
        span(-0.24, 0.24, xa, xb, 0.64, TOP, 'ST', 'root')                          # end + bay dividers
    for cx in (-0.50, 0.0, 0.50):
        span(-0.22, 0.22, cx - 0.23, cx + 0.23, 0.64, 0.67, 'GL', 'root')           # coal bed
        for i in range(8):
            x = cx - 0.21 + i * 0.06
            span(-0.24, 0.24, x - 0.012, x + 0.012, TOP - 0.03, TOP, 'GR', 'root')  # bars
    for xa, xb in ((-W - 0.02, -W + 0.06), (W - 0.06, W + 0.02)):
        span(-D, D, xa, xb, TOP, TOP + 0.04, 'RD', 'root')                          # raised red end caps
    for n, x0, x1, s in DOORS:
        span(-D - 0.02, -D + 0.01, x0, x1, 0.14, 0.48, 'RD', n)
        hx = x1 - 0.06 if s < 0 else x0 + 0.06
        span(-D - 0.04, -D - 0.02, hx - 0.012, hx + 0.012, 0.25, 0.37, 'CH', n)
    # detail level C (user pick 2026-12-10): every side gets something to look at
    for z in (0.20, 0.28, 0.36):
        span(D, D + 0.01, -0.60, 0.60, z, z + 0.02, 'GD', 'root')                  # back louvres
    for sx in (1, -1):
        for z in (0.16, 0.56):
            span(D, D + 0.008, sx * 0.70 - 0.012, sx * 0.70 + 0.012, z, z + 0.024, 'ST', 'root')  # back screws
        x = sx * 0.40
        span(-D - 0.015, -D - 0.01, x - 0.05, x + 0.05, 0.525, 0.595, 'ST', 'root')  # heat gauges
        span(-D - 0.02, -D - 0.015, x - 0.04, x + 0.04, 0.535, 0.585, 'WH', 'root')
        span(-D - 0.025, -D - 0.02, x - 0.005, x + 0.005, 0.55, 0.58, 'RU', 'root')
    for y in (-0.10, 0.10):
        span(y, y + 0.03, W + 0.02, W + 0.06, 0.40, 0.44, 'ST', 'root')            # end hooks (+X)
    span(-0.10, -0.07, W + 0.03, W + 0.05, 0.22, 0.40, 'WD', 'root')               # grill brush handle
    span(-0.12, -0.05, W + 0.03, W + 0.06, 0.14, 0.22, 'GD', 'root')               # bristles
    span(0.10, 0.112, W + 0.035, W + 0.047, 0.24, 0.40, 'ST', 'root')              # tongs
    span(0.12, 0.132, W + 0.035, W + 0.047, 0.24, 0.40, 'ST', 'root')
    for i, x in enumerate((-0.12, -0.04, 0.04, 0.12)):                             # pork satay on the middle pit
        span(-0.22, 0.20, x - 0.005, x + 0.005, TOP, TOP + 0.01, 'WD', 'root')
        for j in range(4):
            y = -0.14 + j * 0.08
            span(y, y + 0.05, x - 0.02, x + 0.02, TOP + 0.002, TOP + 0.03, 'MT' if (i + j) % 2 else 'MD', 'root')
    # sides too (user: "ด้านข้างด้วยสิ")
    for y in (-0.02,):
        span(y, y + 0.03, -W - 0.06, -W - 0.02, 0.40, 0.44, 'ST', 'root')          # hook (-X end)
    span(-0.005, 0.015, -W - 0.05, -W - 0.03, 0.20, 0.40, 'WD', 'root')            # bamboo fan handle
    span(-0.10, 0.12, -W - 0.05, -W - 0.035, 0.04, 0.20, 'FN', 'root')             # fan blade
    for y in (-0.06, 0.0, 0.06):
        span(y, y + 0.01, -W - 0.055, -W - 0.05, 0.05, 0.20, 'WD', 'root')        # fan ribs


def open_(f):   # doors open in a ripple left to right, hold, close in the same order
    out = {}
    for i, (n, _, _, s) in enumerate(DOORS):
        t = f - i * 5
        if t < 0: a = 0
        elif t < 14: a = EASE(t / 14)
        elif t < 44: a = 1
        elif t < 58: a = 1 - EASE((t - 44) / 14)
        else: a = 0
        out[n] = (0, 0, 95 * a * s)
    return out


CLIPS = {'Open': (90, open_)}

# เตาผัด + กระทะ (ครัวขั้นต่อไป) — ref: design/refs/equipment/B-kitchen-upgrade.jpeg (row 1): red cabinet with knobs and
# two doors, burner ring with blue flame, big round steel wok with two loop handles.
# Real metres; STUDS 3 = avatar scale (in-game R15 body 5.16 studs as a 1.7 m adult). Doors open onto a real inside (gas tank).
import math, sys
sys.path.insert(0, 'D:/Roblox/food/models')
from kitchenkit import disc, ring
EASE = lambda u: u * u * (3 - 2 * u)

NAME = 'WokStove'
STUDS = 4.5  # x1.5 game scale for big equipment (user 2026-12-10 picked B); real-scale value was 3.0:~3 studs per real metre (user: "ให้เทียบกับขนาดของตัวในเกมนะ"); cabinet 0.8 m tall, wok 0.56 m across
PALETTE = dict(RD='d8392b', RL='ef5a44', RS='b42a20', RU='7e1c16', GR='3a3a40', GD='1c1c20', CH='c9ced6', KN='55595f',
               W1='b8bcc4', W2='8d929b', W3='6e737c', FL='3a8bff', FC='9fd2ff', IN='2a1a18', TK='e0b030', TV='777b83', HS='e07a1f', FS2='8a4a1c', SY='2a1a12', IG='ff3b2e', LB='f4f1e8', RB2='e0463a')
GLOW = {'FL', 'FC'}
TOP = 0.80
BONES = [('root', (0, 0, 0), (0, 0, 0.3), None),
         ('wok', (0, 0.28, TOP + 0.08), (0, 0.38, TOP + 0.08), 'root'),     # pivot at the back lip: tossing tips the front up
         ('doorL', (-0.32, -0.30, 0.30), (-0.32, -0.30, 0.45), 'root'),
         ('doorR', (0.32, -0.30, 0.30), (0.32, -0.30, 0.45), 'root')]
PREVIEW = dict(target=(0, 0, 0.6), ortho=1.9, shots=[('Toss', 14), ('Open', 30)], loop='Toss')


def build(K):
    span, sym = K.span, K.sym
    W, D = 0.36, 0.30
    # legs + cabinet shell (open front behind two doors) + darker plinth
    for sx in (1, -1):
        for sy in (1, -1):
            span(sy * 0.24 - 0.04, sy * 0.24 + 0.04, sx * 0.30 - 0.04, sx * 0.30 + 0.04, 0.0, 0.08, 'RU', 'root')
    span(-D, D, -W, W, 0.08, 0.12, 'RU', 'root')                                    # floor
    span(D - 0.03, D, -W, W, 0.12, TOP, 'RD', 'root')                               # back
    sym(-D, D - 0.03, W - 0.03, W, 0.12, TOP, 'RS', 'root')                         # sides
    span(-D, D - 0.03, -W + 0.03, W - 0.03, 0.50, 0.56, 'RD', 'root')               # shelf / control band
    span(-D - 0.01, -D + 0.02, -W + 0.03, W - 0.03, 0.56, TOP - 0.03, 'RL', 'root') # control panel face
    span(-D, D, -W, W, TOP - 0.03, TOP, 'RL', 'root')                               # worktop
    # inside: dark lining, yellow gas tank with grey valve
    span(D - 0.05, D - 0.03, -W + 0.03, W - 0.03, 0.12, 0.50, 'IN', 'root')
    span(-0.10, 0.14, -0.12, 0.12, 0.12, 0.40, 'TK', 'root')
    span(-0.04, 0.08, -0.06, 0.06, 0.40, 0.44, 'TV', 'root')
    # knobs on the control panel
    for x in (-0.24, -0.10, 0.10, 0.24):
        span(-D - 0.04, -D - 0.01, x - 0.03, x + 0.03, 0.64, 0.70, 'KN', 'root')
        span(-D - 0.05, -D - 0.04, x - 0.01, x + 0.01, 0.66, 0.70, 'CH', 'root')
    # burner: dark grate ring, blue flame ring with a pale core, pan supports
    ring(span, 0.10, 0.16, TOP, TOP + 0.02, 'GD', 'root')
    ring(span, 0.06, 0.10, TOP, TOP + 0.03, 'FL', 'root')
    ring(span, 0.04, 0.06, TOP, TOP + 0.02, 'FC', 'root')
    for a in range(4):
        c, s = math.cos(a * math.pi / 2), math.sin(a * math.pi / 2)
        span(s * 0.13 - 0.015, s * 0.13 + 0.015, c * 0.13 - 0.015, c * 0.13 + 0.015, TOP + 0.02, TOP + 0.08, 'GR', 'root')
    # wok (own bone): stepped bowl, wider each layer, thin wall, two loop handles on the sides
    B = TOP + 0.08
    layers = ((0.10, 0.00, 'W3'), (0.16, 0.03, 'W2'), (0.21, 0.06, 'W2'), (0.25, 0.095, 'W1'), (0.28, 0.13, 'W1'))
    disc(span, 0.10, B, B + 0.02, 'W3', 'wok')
    for (r0, z0, _), (r1, z1, k) in zip(layers, layers[1:]):
        ring(span, r0 - 0.015, r1, B + z0 + 0.0, B + z1, k, 'wok')
    for sx in (1, -1):
        span(-0.06, -0.04, 0.27 * sx, 0.36 * sx, B + 0.11, B + 0.13, 'W3', 'wok')
        span(0.04, 0.06, 0.27 * sx, 0.36 * sx, B + 0.11, B + 0.13, 'W3', 'wok')
        span(-0.06, 0.06, 0.34 * sx, 0.36 * sx, B + 0.11, B + 0.13, 'W3', 'wok')
    # doors (own bones, hinged on the outer edges)
    for nm, sx in (('doorL', -1), ('doorR', 1)):
        x0, x1 = sorted((sx * 0.01, sx * (W - 0.03)))
        span(-D - 0.02, -D + 0.01, x0, x1, 0.14, 0.48, 'RD', nm)
        hx = sx * 0.06
        span(-D - 0.04, -D - 0.02, hx - 0.012, hx + 0.012, 0.26, 0.38, 'CH', nm)
    # detail level C (user pick 2026-12-10): every side gets something to look at
    span(D, D + 0.06, 0.17, 0.26, 0.08, 0.14, 'CH', 'root')                        # gas regulator (back)
    span(D, D + 0.03, 0.20, 0.23, 0.14, 0.70, 'HS', 'root')                         # orange gas hose
    span(D, D + 0.03, 0.10, 0.23, 0.67, 0.70, 'HS', 'root')
    for sx in (1, -1):
        for z in (0.18, 0.70):
            span(D, D + 0.008, sx * 0.30 - 0.012, sx * 0.30 + 0.012, z, z + 0.024, 'CH', 'root')   # back screws
    span(-0.16, 0.16, W, W + 0.10, 0.56, 0.58, 'CH', 'root')                       # side spice rack (+X)
    span(-0.16, 0.16, W + 0.09, W + 0.10, 0.58, 0.62, 'CH', 'root')
    span(-0.13, -0.07, W + 0.02, W + 0.08, 0.58, 0.72, 'FS2', 'root')              # fish sauce
    span(-0.115, -0.085, W + 0.035, W + 0.065, 0.72, 0.76, 'RB2', 'root')
    span(-0.03, 0.03, W + 0.02, W + 0.08, 0.58, 0.70, 'SY', 'root')                # soy sauce
    span(-0.02, 0.02, W + 0.035, W + 0.065, 0.70, 0.74, 'CH', 'root')
    span(0.06, 0.13, W + 0.02, W + 0.08, 0.58, 0.66, 'RB2', 'root')                # chilli jar
    span(0.06, 0.13, W + 0.02, W + 0.08, 0.66, 0.68, 'LB', 'root')
    span(0.00, 0.02, -W - 0.04, -W, 0.70, 0.74, 'GR', 'root')                      # hook (-X)
    span(0.00, 0.02, -W - 0.03, -W - 0.01, 0.48, 0.70, 'CH', 'root')               # ladle
    span(-0.04, 0.06, -W - 0.05, -W - 0.01, 0.40, 0.48, 'CH', 'root')
    span(-D - 0.015, -D - 0.01, -0.20, 0.20, 0.72, 0.75, 'CH', 'root')             # name strip
    span(-D - 0.03, -D - 0.01, -0.02, 0.02, 0.63, 0.67, 'IG', 'root')               # igniter button
    for nm, sx in (('doorL', -1), ('doorR', 1)):
        for z in (0.40, 0.43):
            x0, x1 = sorted((sx * 0.12, sx * 0.28))
            span(-D - 0.025, -D - 0.02, x0, x1, z, z + 0.015, 'RU', nm)            # door vent slots


def toss(f):   # stir-fry toss: wok dips back, flicks the front up, falls back with a small bounce (2 tosses per loop)
    u = (f % 24) / 24
    if u < 0.25: a = -0.3 * EASE(u / 0.25)
    elif u < 0.45: a = -0.3 + 1.3 * EASE((u - 0.25) / 0.20)
    elif u < 0.75: a = 1 - EASE((u - 0.45) / 0.30)
    else: a = 0.08 * math.sin(math.pi * (u - 0.75) / 0.25)
    return {'wok': (-16 * a, 0, 0), 'root_loc': (0, 0, 0)}


def open_(f):   # click: doors swing open on the gas tank, hold, close
    if f < 16: a = EASE(f / 16)
    elif f < 50: a = 1
    elif f < 64: a = 1 - EASE((f - 50) / 14)
    else: a = 0
    return {'doorL': (0, 0, -95 * a), 'doorR': (0, 0, 95 * a)}


CLIPS = {'Toss': (48, toss), 'Open': (72, open_)}

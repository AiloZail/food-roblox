# กระเป๋าตาข่าย — ref: design/refs/equipment/D-diving.jpeg (item 4): dark teal mesh bag, yellow drawstring, black belt clip.
# Mesh is real openings, with the catch visible inside (hollow rule, PROFILE 9/12).
import sys, math
sys.path.insert(0, 'D:/Roblox/food/models')
from kitchenkit import disc, ring
S, TAU = math.sin, math.tau

NAME = 'CatchBag'
STUDS = 6.0  # x2 game scale for small/handheld/catch items (user 2026-12-10 picked B: "เหมือนเราไปเที่ยวเมืองมด"); real-scale value was 3.0:~3 studs per real metre; bag 0.48 m tall, 0.3 m across
PALETTE = dict(M1='2f6b74', M2='245860', M3='3f838c', YL='f4cf2e', Y2='d6ad16', BK='24262b', B2='3a3d44', GR='8d929b',
               WH='f4f1e8', R1='e8683f', R2='f6ab80', SH='efe2c8', S2='c08a58', EY='1c1a22')
GLOW = set()
R = 0.15
BONES = [('root', (0, 0, 0), (0, 0, 0.1), None),
         ('bag', (0, 0, 0.0), (0, 0, 0.3), 'root'),
         ('fish', (0, 0.03, 0.08), (0, -0.08, 0.08), 'bag'),
         ('cord', (0.0, -0.11, 0.44), (0.0, -0.11, 0.3), 'bag')]
PREVIEW = dict(target=(0, 0, 0.25), ortho=0.9, shots=[('Sway', 10)], loop='Sway')


def build(K):
    span = K.span
    disc(span, R, 0.0, 0.025, 'M2', 'bag')                                   # reinforced base
    for z in (0.1, 0.18, 0.26, 0.34):
        ring(span, R - 0.012, R, z, z + 0.012, 'M1', 'bag')                  # hoops
    ring(span, 0.1, 0.13, 0.42, 0.44, 'M1', 'bag')                           # neck
    ring(span, 0.098, 0.115, 0.44, 0.46, 'M3', 'bag')                        # rim
    for i in range(18):                                                      # vertical cords
        a = TAU * i / 18
        x, y = (R - 0.006) * math.cos(a), (R - 0.006) * math.sin(a)
        span(y - 0.006, y + 0.006, x - 0.006, x + 0.006, 0.025, 0.42, 'M1', 'bag')
        xn, yn = 0.115 * math.cos(a), 0.115 * math.sin(a)
        span(yn - 0.005, yn + 0.005, xn - 0.005, xn + 0.005, 0.38, 0.44, 'M1', 'bag')
    for i in range(9):                                                       # crown points on the rim
        a = TAU * i / 9
        x, y = 0.107 * math.cos(a), 0.107 * math.sin(a)
        span(y - 0.01, y + 0.01, x - 0.01, x + 0.01, 0.46, 0.48, 'M3', 'bag')
    # detail level C (user picked C for every model): catch inside (fish, shell), drawstring + toggle + tag,
    # belt clip + strap on the side, base studs + drain mark; all 4 sides + underside
    span(-0.08, 0.06, -0.02, 0.02, 0.025, 0.075, 'R1', 'fish')               # a small snapper lying inside
    span(-0.08, 0.06, -0.021, 0.021, 0.025, 0.04, 'R2', 'fish')
    span(0.06, 0.1, -0.006, 0.006, 0.03, 0.08, 'R1', 'fish')
    span(-0.06, -0.045, -0.022, 0.022, 0.055, 0.065, 'EY', 'fish')
    span(0.02, 0.08, 0.03, 0.1, 0.025, 0.045, 'SH', 'bag')                   # shell
    for x in (0.045, 0.065, 0.085):
        span(0.025, 0.075, x, x + 0.006, 0.045, 0.048, 'S2', 'bag')
    ring(span, 0.13, 0.142, 0.405, 0.42, 'YL', 'bag')                        # drawstring round the neck
    span(-0.155, -0.13, -0.02, 0.02, 0.37, 0.43, 'YL', 'cord')               # cord ends hanging at the front
    for dx in (-0.012, 0.012):
        span(-0.16, -0.15, dx - 0.005, dx + 0.005, 0.22, 0.37, 'YL', 'cord')
    span(-0.17, -0.145, -0.02, 0.02, 0.3, 0.34, 'BK', 'cord')                # cord toggle
    span(-0.175, -0.17, -0.008, 0.008, 0.31, 0.33, 'GR', 'cord')
    span(-0.165, -0.155, -0.03, 0.03, 0.19, 0.22, 'Y2', 'cord')              # knotted ends
    span(-0.162, -0.158, 0.03, 0.07, 0.24, 0.29, 'WH', 'cord')               # tag
    span(-0.163, -0.162, 0.038, 0.062, 0.26, 0.265, 'B2', 'cord')
    span(-0.03, 0.03, R, R + 0.02, 0.16, 0.36, 'BK', 'bag')                  # belt clip strap (+x side)
    span(-0.04, 0.04, R + 0.02, R + 0.045, 0.28, 0.34, 'B2', 'bag')
    span(-0.025, 0.025, R + 0.045, R + 0.05, 0.29, 0.33, 'GR', 'bag')
    span(-0.02, 0.02, R + 0.02, R + 0.04, 0.16, 0.2, 'GR', 'bag')
    for a in range(4):                                                       # base feet (underside)
        x, y = 0.09 * math.cos(a * TAU / 4 + 0.6), 0.09 * math.sin(a * TAU / 4 + 0.6)
        span(y - 0.015, y + 0.015, x - 0.015, x + 0.015, -0.006, 0.0, 'B2', 'bag')
    span(-0.02, 0.02, -0.02, 0.02, -0.004, 0.0, 'BK', 'bag')


def sway(f):   # hung on a belt: bag swings, cords lag behind, the fish inside flips its tail
    ph = TAU * f / 48
    return {'bag': (3 * S(ph), 0, 4 * S(ph * 0.5)), 'cord': (12 * S(ph - 0.8), 6 * S(ph - 1.2), 0),
            'fish': (0, 0, 14 * max(S(ph * 2), 0) * (1 if f < 24 else 0))}


CLIPS = {'Sway': (48, sway)}

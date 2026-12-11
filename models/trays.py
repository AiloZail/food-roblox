# ถาด / ถาดใหญ่ (ครัวขั้นต่อไป) — ref: design/refs/equipment/B-kitchen-upgrade.jpeg (row 6): round steel tray with a raised
# rim, larger rectangular tray. Shown stacked: the round tray spins down and settles on the big one like a dropped coin.
import math, sys
sys.path.insert(0, 'D:/Roblox/food/models')
from kitchenkit import disc, ring
TAU = math.tau

NAME = 'Trays'
STUDS = 6.0  # x2 game scale for small/handheld/catch items (user 2026-12-10 picked B: "เหมือนเราไปเที่ยวเมืองมด"); real-scale value was 3.0:~3 studs per real metre; round 0.36 m, rectangular 0.50 x 0.36 m
PALETTE = dict(T1='d4d8de', T2='b5bac2', T3='8d929b', T4='6e737c', CR='e0463a', CW='f6f2ea')
GLOW = set()
BONES = [('root', (0, 0, 0), (0, 0, 0.1), None), ('round', (0, 0, 0.03), (0, 0, 0.12), 'root')]
PREVIEW = dict(target=(0, 0, 0.04), ortho=0.8, shots=[('Settle', 20)], loop='Settle')


def build(K):
    span = K.span
    # big rectangular tray: floor + stepped rim
    span(-0.18, 0.18, -0.25, 0.25, 0.0, 0.012, 'T2', 'root')
    span(-0.17, 0.17, -0.24, 0.24, 0.012, 0.016, 'T1', 'root')
    for a, b, c, d in ((-0.18, -0.16, -0.25, 0.25), (0.16, 0.18, -0.25, 0.25), (-0.16, 0.16, -0.25, -0.23), (-0.16, 0.16, 0.23, 0.25)):
        span(a, b, c, d, 0.012, 0.03, 'T3', 'root')
    # round tray (own bone) resting on it
    disc(span, 0.17, 0.03, 0.04, 'T2', 'round')
    disc(span, 0.15, 0.04, 0.043, 'T1', 'round')
    ring(span, 0.15, 0.18, 0.04, 0.055, 'T3', 'round')
    # detail level C (user pick 2026-12-10): every side gets something to look at
    span(-0.04, 0.04, -0.25, -0.246, 0.016, 0.026, 'T4', 'root')                    # handle cut-outs
    span(-0.04, 0.04, 0.246, 0.25, 0.016, 0.026, 'T4', 'root')
    for i in range(3):                                                              # folded checked napkin
        for j in range(3):
            span(0.04 + j * 0.035, 0.075 + j * 0.035, 0.12 + i * 0.035, 0.155 + i * 0.035, 0.016, 0.026, 'CR' if (i + j) % 2 == 0 else 'CW', 'root')
    span(-0.15, -0.14, 0.10, 0.22, 0.016, 0.022, 'T1', 'root')                       # spoon
    span(-0.16, -0.13, 0.20, 0.24, 0.016, 0.024, 'T1', 'root')
    span(-0.12, -0.11, 0.10, 0.22, 0.016, 0.022, 'T1', 'root')                       # fork
    for d in (-0.012, 0.0, 0.012):
        span(-0.12 + d, -0.115 + d, 0.22, 0.24, 0.016, 0.022, 'T1', 'root')
    ring(span, 0.08, 0.10, 0.043, 0.046, 'T2', 'round')                               # pressed ring


def settle(f):   # wobbling coin: tilt precesses round while dying away, then rests; one spin-drop per loop
    u = f / 75
    if u < 0.8:
        amp = 9 * (1 - u / 0.8) ** 1.5
        ph = TAU * (u * 6 + 3 * u * u)
        return {'round': (amp * math.sin(ph), amp * math.cos(ph), 0)}
    return {'round': (0, 0, 0)}


CLIPS = {'Settle': (75, settle)}

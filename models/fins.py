# ตีนกบ — ref: design/refs/equipment/D-diving.jpeg (item 3): pair of bright yellow fins, black foot pockets, two studs
import math
S, TAU = math.sin, math.tau

NAME = 'Fins'
STUDS = 6.0  # x2 game scale for small/handheld/catch items (user 2026-12-10 picked B: "เหมือนเราไปเที่ยวเมืองมด"); real-scale value was 3.0:~3 studs per real metre; each fin 0.62 m long, 0.2 m wide (pair lies side by side)
PALETTE = dict(Y1='f4cf2e', Y2='d6ad16', Y3='ffe266', BK='24262b', B2='3a3d44', GR='8d929b', WH='f4f1e8', BL='2f6fb5')
GLOW = set()
FX0 = 0.13
BONES = [('root', (0, 0, 0), (0, 0, 0.1), None)]
for sx, s in ((1, 'L'), (-1, 'R')):
    BONES.append((f'blade.{s}', (FX0 * sx, 0.08, 0.03), (FX0 * sx, -0.2, 0.03), 'root'))
PREVIEW = dict(target=(0, -0.05, 0.05), ortho=1.0, shots=[('Kick', 10)], loop='Kick')


def build(K):
    span = K.span
    for sx, s in ((1, 'L'), (-1, 'R')):
        cx, b = FX0 * sx, f'blade.{s}'
        # foot pocket (black, hollow opening at the heel side +y)
        span(0.08, 0.30, cx - 0.07, cx + 0.07, 0.0, 0.02, 'BK', 'root')
        span(0.08, 0.30, cx - 0.07, cx - 0.055, 0.02, 0.08, 'BK', 'root')
        span(0.08, 0.30, cx + 0.055, cx + 0.07, 0.02, 0.08, 'BK', 'root')
        span(0.08, 0.22, cx - 0.055, cx + 0.055, 0.065, 0.08, 'BK', 'root')
        span(0.08, 0.12, cx - 0.055, cx + 0.055, 0.02, 0.065, 'BK', 'root')
        span(0.24, 0.30, cx - 0.055, cx + 0.055, 0.02, 0.03, 'B2', 'root')     # heel floor inside the opening
        # blade: widens toward the tip, thin
        for i, (y0, y1, w) in enumerate(((0.0, 0.08, 0.075), (-0.10, 0.0, 0.085), (-0.20, -0.10, 0.095), (-0.30, -0.20, 0.1))):
            span(y0, y1, cx - w, cx + w, 0.015, 0.03, 'Y1', b)
        # detail level C (user picked C for every model): side rails, lengthwise channels, vents, tip edge, studs,
        # heel strap + buckle, logo, underside grip ridges; all 4 sides + underside
        for y0, y1, w in ((0.0, 0.08, 0.075), (-0.10, 0.0, 0.085), (-0.20, -0.10, 0.095), (-0.30, -0.20, 0.1)):
            for e in (1, -1):
                span(y0, y1, cx + e * (w - 0.014), cx + e * w, 0.03, 0.045, 'Y2', b)        # side rails
            for xo in (-0.03, 0.03):
                span(y0, y1, cx + xo - 0.006, cx + xo + 0.006, 0.03, 0.034, 'Y2', b)        # channels
            span(y0 + 0.02, y1 - 0.02, cx - 0.06, cx + 0.06, 0.011, 0.015, 'Y2', b)         # underside ridges
        span(-0.31, -0.30, cx - 0.1, cx + 0.1, 0.015, 0.03, 'Y2', b)                       # tip edge
        span(-0.30, -0.29, cx - 0.086, cx + 0.086, 0.03, 0.036, 'Y3', b)
        for y in (0.01, 0.045):
            span(y, y + 0.02, cx - 0.045, cx - 0.015, 0.012, 0.033, 'BK', b)                 # vent slots
            span(y, y + 0.02, cx + 0.015, cx + 0.045, 0.012, 0.033, 'BK', b)
        for y in (-0.06, -0.15):
            span(y - 0.012, y + 0.012, cx - 0.012, cx + 0.012, 0.03, 0.045, 'Y3', b)          # two studs
        span(-0.25, -0.22, cx - 0.03, cx + 0.03, 0.03, 0.033, 'BL', b)                       # logo
        span(-0.245, -0.225, cx - 0.02, cx + 0.0, 0.033, 0.035, 'WH', b)
        span(0.29, 0.31, cx - 0.075, cx + 0.075, 0.03, 0.05, 'B2', 'root')                   # heel strap
        span(0.20, 0.24, cx + 0.07 * sx, cx + 0.085 * sx, 0.035, 0.065, 'GR', 'root')        # buckle (outer side)
        span(0.21, 0.23, cx + 0.085 * sx, cx + 0.09 * sx, 0.04, 0.06, 'BK', 'root')
        span(0.14, 0.2, cx - 0.04, cx + 0.04, 0.08, 0.083, 'B2', 'root')                     # size mark on top
        for y in (0.12, 0.18, 0.24):
            span(y, y + 0.02, cx - 0.05, cx + 0.05, -0.003, 0.0, 'B2', 'root')               # sole grip


def kick(f):   # flutter kick: blades flex up and down, left and right out of phase
    ph = TAU * f / 40
    return {'blade.L': (16 * S(ph), 0, 0), 'blade.R': (-16 * S(ph), 0, 0)}


CLIPS = {'Kick': (40, kick)}

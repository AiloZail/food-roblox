# ถังออกซิเจน — ref: design/refs/equipment/D-diving.jpeg (item 1): yellow tank, black bands, black valve, back plate + harness
import sys, math
sys.path.insert(0, 'D:/Roblox/food/models')
from kitchenkit import disc, ring
S, TAU = math.sin, math.tau
EASE = lambda u: u * u * (3 - 2 * u)

NAME = 'ScubaTank'
STUDS = 6.0  # x2 game scale for small/handheld/catch items (user 2026-12-10 picked B: "เหมือนเราไปเที่ยวเมืองมด"); real-scale value was 3.0:~3 studs per real metre (R15 body 5.16 studs = 1.7 m); tank 0.72 m tall incl. valve
PALETTE = dict(Y1='f2c230', Y2='d9a51f', BK='24262b', B2='3a3d44', GR='9aa0a8', CH='c9ced6', WH='f4f1e8', RD='d8413a',
               GN='4caf50', GL='e6f2f7', OR='f08a2c')
GLOW = set()
BONES = [('root', (0, 0, 0), (0, 0, 0.2), None),
         ('tank', (0, 0, 0.0), (0, 0, 0.3), 'root'),
         ('knob', (0, 0, 0.67), (0, 0, 0.72), 'tank'),
         ('hose', (0.065, 0, 0.64), (0.065, 0, 0.3), 'tank')]
PREVIEW = dict(target=(0, 0, 0.36), ortho=1.0, shots=[('Hiss', 12)], loop='Hiss')


def build(K):
    span = K.span
    disc(span, 0.098, 0.0, 0.06, 'BK', 'tank')                       # rubber boot
    disc(span, 0.09, 0.06, 0.52, 'Y1', 'tank')                       # body
    disc(span, 0.075, 0.52, 0.56, 'Y1', 'tank')                      # shoulder
    disc(span, 0.055, 0.56, 0.59, 'Y1', 'tank')
    disc(span, 0.025, 0.59, 0.62, 'CH', 'tank')                      # neck
    span(-0.03, 0.03, -0.035, 0.035, 0.62, 0.67, 'CH', 'tank')       # valve block
    span(-0.014, 0.014, 0.035, 0.065, 0.63, 0.655, 'GR', 'tank')     # outlet to the hose
    span(-0.015, 0.015, -0.05, -0.035, 0.632, 0.652, 'CH', 'tank')   # burst-disc nut
    disc(span, 0.032, 0.67, 0.695, 'BK', 'knob')                     # knob
    for a in range(4):
        x, y = 0.034 * math.cos(a * TAU / 4), 0.034 * math.sin(a * TAU / 4)
        span(y - 0.006, y + 0.006, x - 0.006, x + 0.006, 0.672, 0.693, 'B2', 'knob')
    span(-0.008, 0.008, -0.008, 0.008, 0.695, 0.705, 'CH', 'knob')
    # hose + pressure gauge hanging on the +x side
    span(-0.012, 0.012, 0.062, 0.076, 0.31, 0.64, 'BK', 'hose')
    span(-0.036, 0.036, 0.06, 0.09, 0.22, 0.31, 'B2', 'hose')
    span(-0.03, 0.03, 0.09, 0.093, 0.23, 0.30, 'GL', 'hose')
    span(-0.026, -0.004, 0.093, 0.095, 0.275, 0.29, 'GN', 'hose')
    span(0.004, 0.026, 0.093, 0.095, 0.275, 0.29, 'RD', 'hose')
    span(-0.003, 0.003, 0.093, 0.096, 0.24, 0.285, 'BK', 'hose')
    # detail level C (user picked C for every model): cam bands + buckles, back plate + harness, label, sheen,
    # test sticker, boot drain holes; all 4 sides + underside
    for z in (0.17, 0.37):
        ring(span, 0.09, 0.1, z, z + 0.045, 'BK', 'tank')
        span(0.1, 0.115, -0.025, 0.025, z + 0.005, z + 0.04, 'GR', 'tank')
        span(0.115, 0.12, -0.01, 0.01, z + 0.01, z + 0.035, 'CH', 'tank')
    span(0.12, 0.14, -0.075, 0.075, 0.08, 0.5, 'B2', 'tank')         # back plate
    for x in (-0.05, 0.05):
        span(0.14, 0.165, x - 0.014, x + 0.014, 0.12, 0.48, 'BK', 'tank')   # shoulder straps
        span(0.12, 0.165, x - 0.014, x + 0.014, 0.48, 0.52, 'BK', 'tank')
        span(0.165, 0.172, x - 0.016, x + 0.016, 0.28, 0.31, 'GR', 'tank')  # strap buckles
        span(0.165, 0.17, x - 0.008, x + 0.008, 0.07, 0.12, 'BK', 'tank')    # strap tails
    span(0.14, 0.145, -0.06, 0.06, 0.44, 0.46, 'GR', 'tank')
    span(-0.093, -0.09, -0.04, 0.04, 0.24, 0.34, 'WH', 'tank')       # front label
    span(-0.095, -0.093, -0.036, 0.036, 0.315, 0.33, 'RD', 'tank')
    for z in (0.26, 0.275, 0.29):
        span(-0.095, -0.093, -0.03, 0.02 if z < 0.29 else 0.0, z, z + 0.006, 'B2', 'tank')
    span(-0.073, -0.07, -0.065, -0.05, 0.07, 0.5, 'Y2', 'tank')       # shading streak
    span(-0.073, -0.07, 0.05, 0.065, 0.07, 0.5, 'Y2', 'tank')
    span(-0.015, 0.015, -0.093, -0.09, 0.11, 0.15, 'GN', 'tank')      # hydro-test sticker (-x side)
    span(-0.01, 0.01, -0.095, -0.093, 0.12, 0.14, 'WH', 'tank')
    span(-0.015, 0.015, 0.09, 0.093, 0.46, 0.5, 'OR', 'tank')         # +x: date ring sticker
    span(-0.093, -0.09, -0.02, 0.02, 0.48, 0.5, 'BK', 'tank')          # front: neck stamp
    for x, y in ((-0.04, -0.04), (0.04, -0.04), (-0.04, 0.04), (0.04, 0.04)):
        span(y - 0.01, y + 0.01, x - 0.01, x + 0.01, -0.004, 0.0, 'B2', 'tank')   # boot drain holes


def hiss(f):   # someone cracks the valve: knob quarter-turns, the hose jumps, tank rocks, knob turns back
    if f < 8: c = EASE(f / 8)
    elif f < 30: c = 1
    else: c = 1 - EASE(min((f - 30) / 10, 1))
    j = S(TAU * f / 6) * c * (1 - f / 48)
    return {'knob': (0, 0, -90 * c), 'hose': (0, 8 * j, 0), 'tank': (1.5 * j, 0, 0)}


CLIPS = {'Hiss': (48, hiss)}

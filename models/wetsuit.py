# ชุดดำน้ำ + หน้ากาก + ท่อหายใจ — ref: design/refs/equipment/D-diving.jpeg (item 2): dark blue short wetsuit laid flat,
# clear mask and yellow snorkel beside it
import math
S, TAU = math.sin, math.tau

NAME = 'Wetsuit'
STUDS = 6.0  # x2 game scale for small/handheld/catch items (user 2026-12-10 picked B: "เหมือนเราไปเที่ยวเมืองมด"); real-scale value was 3.0:~3 studs per real metre; suit 1.0 m long laid flat, mask 0.18 m, snorkel 0.42 m
PALETTE = dict(N1='1f3f7a', N2='2a56a0', N3='15305c', BK='24262b', B2='3a3d44', ZP='c9ced6', OR='f08a2c', WH='f4f1e8',
               YL='f4cf2e', Y2='d6ad16', GL='bfe4f2', CL='d8ecf2')
GLOW = set()
T = 0.04
BONES = [('root', (0, 0, 0), (0, 0, 0.1), None),
         ('slv.L', (0.17, -0.3, T), (0.32, -0.3, T), 'root'), ('slv.R', (-0.17, -0.3, T), (-0.32, -0.3, T), 'root'),
         ('leg.L', (0.08, 0.2, T), (0.08, 0.45, T), 'root'), ('leg.R', (-0.08, 0.2, T), (-0.08, 0.45, T), 'root'),
         ('mask', (0.47, -0.3, 0.03), (0.47, -0.2, 0.03), 'root'), ('snork', (0.6, 0.0, 0.03), (0.6, 0.2, 0.03), 'root')]
PREVIEW = dict(target=(0.15, 0, 0.05), ortho=1.6, shots=[('Flutter', 10)], loop='Flutter')


def build(K):
    span = K.span
    # suit (front = -y is the collar end), lies flat
    span(-0.38, 0.20, -0.17, 0.17, 0.0, T, 'N1', 'root')                    # torso
    span(-0.42, -0.38, -0.09, 0.09, 0.0, T + 0.01, 'N3', 'root')            # collar
    span(-0.40, -0.36, -0.06, 0.06, T, T + 0.012, 'N1', 'root')
    for sx, s in ((1, 'L'), (-1, 'R')):
        span(-0.38, -0.22, 0.17 * sx, 0.32 * sx, 0.0, T, 'N1', f'slv.{s}')  # short sleeves
        span(-0.38, -0.22, 0.32 * sx, 0.34 * sx, 0.0, T + 0.004, 'N2', f'slv.{s}')   # cuff
        span(0.20, 0.45, 0.01 * sx, 0.16 * sx, 0.0, T, 'N1', f'leg.{s}')   # short legs
        span(0.45, 0.47, 0.01 * sx, 0.16 * sx, 0.0, T + 0.004, 'N2', f'leg.{s}')     # cuff
    # detail level C (user picked C for every model): side panels, seams, zip + pull, chest logo, knee pads,
    # shoulder panels, back panel underneath, mask frame/lens/skirt/strap/buckles, snorkel tube/mouthpiece/purge/clip
    for sx, s in ((1, 'L'), (-1, 'R')):
        span(-0.20, 0.18, 0.12 * sx, 0.17 * sx, T, T + 0.004, 'N2', 'root')          # side panels
        span(-0.36, -0.24, 0.09 * sx, 0.17 * sx, T, T + 0.004, 'N2', 'root')         # shoulder yokes
        span(-0.21, -0.20, 0.0, 0.12 * sx, T + 0.004, T + 0.007, 'N3', 'root')       # waist seam
        span(-0.24, 0.18, 0.118 * sx, 0.122 * sx, T + 0.004, T + 0.007, 'N3', 'root')
        span(-0.37, -0.23, 0.2 * sx, 0.204 * sx, T, T + 0.004, 'N3', f'slv.{s}')    # sleeve seam
        span(0.30, 0.38, 0.04 * sx, 0.13 * sx, T, T + 0.006, 'N3', f'leg.{s}')      # knee pad
        for y in (0.31, 0.33, 0.35):
            span(y, y + 0.008, 0.05 * sx, 0.12 * sx, T + 0.006, T + 0.008, 'B2', f'leg.{s}')
        span(0.22, 0.44, 0.012 * sx, 0.016 * sx, T, T + 0.004, 'N3', f'leg.{s}')    # inner leg seam
        span(-0.30, 0.15, 0.05 * sx, 0.1 * sx, -0.004, 0.0, 'N2', 'root')           # back panel (underside)
    span(-0.38, 0.05, -0.008, 0.008, T, T + 0.006, 'ZP', 'root')                    # front zip
    for i in range(10):
        y = -0.37 + i * 0.042
        span(y, y + 0.012, -0.012, 0.012, T + 0.006, T + 0.008, 'B2', 'root')       # zip teeth
    span(-0.43, -0.37, -0.012, 0.012, T + 0.01, T + 0.016, 'ZP', 'root')            # zip pull
    span(-0.48, -0.43, -0.008, 0.008, T + 0.012, T + 0.016, 'BK', 'root')
    span(-0.30, -0.25, 0.035, 0.085, T + 0.004, T + 0.008, 'OR', 'root')            # chest logo
    span(-0.29, -0.26, 0.045, 0.075, T + 0.008, T + 0.01, 'WH', 'root')
    # mask lying face up beside the suit
    mx, my = 0.47, -0.25
    span(my - 0.05, my + 0.05, mx - 0.09, mx + 0.09, 0.0, 0.05, 'BK', 'mask')       # frame
    span(my - 0.04, my + 0.04, mx - 0.08, mx + 0.08, 0.05, 0.054, 'GL', 'mask')     # lens
    span(my + 0.03, my + 0.06, mx - 0.025, mx + 0.025, 0.0, 0.035, 'CL', 'mask')    # nose pocket
    span(my - 0.035, my - 0.015, mx - 0.07, mx - 0.04, 0.054, 0.056, 'WH', 'mask')  # lens shine
    span(my - 0.055, my + 0.055, mx - 0.095, mx + 0.095, 0.0, 0.012, 'CL', 'mask')  # silicone skirt
    for e in (1, -1):
        span(my - 0.015, my + 0.015, mx + e * 0.095, mx + e * 0.115, 0.01, 0.04, 'B2', 'mask')    # buckles
        span(my - 0.012, my + 0.012 + 0.1, mx + e * 0.115, mx + e * 0.13, 0.0, 0.012, 'BK', 'mask')  # strap
    span(my + 0.1, my + 0.125, mx - 0.13, mx + 0.13, 0.0, 0.012, 'BK', 'mask')
    # snorkel: yellow tube lying along y, curved top, clear flex section, black mouthpiece + purge valve
    sx0 = 0.62
    span(-0.22, 0.12, sx0 - 0.015, sx0 + 0.015, 0.0, 0.03, 'YL', 'snork')
    span(-0.26, -0.22, sx0 - 0.015, sx0 + 0.015, 0.0, 0.045, 'YL', 'snork')
    span(-0.27, -0.26, sx0 - 0.018, sx0 + 0.018, 0.0, 0.048, 'Y2', 'snork')
    for i in range(4):
        y = 0.12 + i * 0.025
        span(y, y + 0.015, sx0 - 0.016, sx0 + 0.016, 0.0, 0.032, 'CL', 'snork')
        span(y + 0.015, y + 0.025, sx0 - 0.013, sx0 + 0.013, 0.002, 0.028, 'CL', 'snork')
    span(0.22, 0.26, sx0 - 0.03, sx0 + 0.03, 0.0, 0.035, 'BK', 'snork')              # purge valve
    span(0.20, 0.24, sx0 - 0.06, sx0 - 0.03, 0.005, 0.03, 'BK', 'snork')            # mouthpiece
    span(-0.12, -0.09, sx0 - 0.03, sx0 - 0.015, 0.0, 0.035, 'B2', 'snork')          # keeper clip
    for y in (-0.18, -0.05, 0.06):
        span(y, y + 0.01, sx0 - 0.016, sx0 + 0.016, 0.0, 0.032, 'Y2', 'snork')        # tube bands


def flutter(f):   # sea breeze over the drying rack: sleeves and legs lift and settle, mask and snorkel nudge
    ph = TAU * f / 60
    return {'slv.L': (0, -6 * max(S(ph), 0), 0), 'slv.R': (0, 6 * max(S(ph + 0.6), 0), 0),
            'leg.L': (5 * max(S(ph + 1.2), 0), 0, 0), 'leg.R': (5 * max(S(ph + 1.8), 0), 0, 0),
            'mask': (0, 0, 3 * S(ph)), 'snork': (0, 0, -2 * S(ph + 1))}


CLIPS = {'Flutter': (60, flutter)}

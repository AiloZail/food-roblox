# กุ้งกุลาดำ (Penaeus monodon) — ref: design/refs/sea/models/r2-1-lagoon.jpeg · raw = dark grey-blue with black + yellow bands
import math
S, TAU = math.sin, math.tau
EASE = lambda u: u * u * (3 - 2 * u)

NAME = 'Prawn'
STUDS = 2.21  # x2 game scale for small/handheld/catch items (user 2026-12-10 picked B: "เหมือนเราไปเที่ยวเมืองมด"); real-scale value was 1.105:real scale: ~3 studs per real metre = in-game R15 body 5.16 studs as a 1.7 m adult, 0.28 m with rostrum + fan (user: "ต้องขนาดให้สมจริงๆด้วยนะ", "ให้เทียบกับขนาดของตัวในเกมนะ")
PALETTE = dict(B1='647891', B2='8195ad', B3='475569', BK='1c2027', YL='e6c14a', LG='d9a27a', AN='c79f80', EY='141418', WH='e8eef2',
               SP='2e3a4c', UB='9aa8b8', LJ='b07e5c', AD='8a6a52')
GLOW = set()
ZC = 0.12
SEG = [(-0.08, -0.02, 0.070), (-0.02, 0.04, 0.066), (0.04, 0.10, 0.060), (0.10, 0.16, 0.052), (0.16, 0.21, 0.044), (0.21, 0.26, 0.036)]
SEGB = ['abd1', 'abd1', 'abd2', 'abd2', 'abd3', 'abd3']
BONES = [('root', (0, 0, 0), (0, 0, 0.1), None),
         ('body', (0, -0.08, ZC), (0, -0.3, ZC), 'root'),
         ('abd1', (0, -0.08, ZC), (0, 0.04, ZC), 'body'),
         ('abd2', (0, 0.04, ZC), (0, 0.16, ZC), 'abd1'),
         ('abd3', (0, 0.16, ZC), (0, 0.26, ZC), 'abd2'),
         ('fan', (0, 0.26, ZC), (0, 0.36, ZC), 'abd3'),
         ('swim', (0, 0.06, ZC - 0.06), (0, 0.06, ZC - 0.1), 'abd1'),
         ('ant.L', (0.03, -0.32, ZC + 0.03), (0.03, -0.5, ZC + 0.03), 'body'),
         ('ant.R', (-0.03, -0.32, ZC + 0.03), (-0.03, -0.5, ZC + 0.03), 'body')]
PREVIEW = dict(target=(0, -0.05, 0.12), ortho=1.3, shots=[('Flick', 6)], loop='Idle')


def build(K):
    span, sym = K.span, K.sym
    # carapace: stepped box, darker underside, rostrum spike
    span(-0.30, -0.08, -0.07, 0.07, ZC - 0.06, ZC + 0.05, 'B1', 'body')
    span(-0.28, -0.08, -0.05, 0.05, ZC + 0.05, ZC + 0.08, 'B2', 'body')
    span(-0.30, -0.08, -0.06, 0.06, ZC - 0.07, ZC - 0.06, 'B3', 'body')
    span(-0.40, -0.28, -0.012, 0.012, ZC + 0.04, ZC + 0.06, 'B2', 'body')            # rostrum
    span(-0.36, -0.28, -0.012, 0.012, ZC + 0.06, ZC + 0.075, 'BK', 'body')
    span(-0.22, -0.20, -0.071, 0.071, ZC - 0.05, ZC + 0.05, 'BK', 'body')             # carapace band
    for sx in (1, -1):                                                                  # stalked eyes
        span(-0.33, -0.29, 0.05 * sx, 0.07 * sx, ZC + 0.02, ZC + 0.05, 'B3', 'body')
        span(-0.35, -0.31, 0.06 * sx, 0.09 * sx, ZC + 0.03, ZC + 0.07, 'EY', 'body')
        span(-0.345, -0.33, 0.085 * sx, 0.092 * sx, ZC + 0.055, ZC + 0.065, 'WH', 'body')
    for i in range(5):                                                                  # walking legs
        y = -0.26 + i * 0.035
        sym(y, y + 0.014, 0.03, 0.05, ZC - 0.13, ZC - 0.06, 'LG', 'body')
    # abdomen: segments with black + yellow bands at each joint
    for (y0, y1, h), b in zip(SEG, SEGB):
        span(y0, y1, -0.065, 0.065, ZC - h, ZC + h * 0.7, 'B1', b)
        span(y0, y1, -0.045, 0.045, ZC + h * 0.7, ZC + h, 'B2', b)
        span(y1 - 0.016, y1, -0.067, 0.067, ZC - h + 0.005, ZC + h + 0.003, 'BK', b)
        span(y1 - 0.022, y1 - 0.016, -0.067, 0.067, ZC + h * 0.2, ZC + h + 0.003, 'YL', b)
    # tail fan: 4 paddles + telson
    span(0.26, 0.37, -0.012, 0.012, ZC - 0.02, ZC + 0.02, 'B2', 'fan')
    for sx in (1, -1):
        span(0.27, 0.36, 0.015 * sx, 0.06 * sx, ZC - 0.01, ZC + 0.008, 'B1', 'fan')
        span(0.33, 0.36, 0.015 * sx, 0.06 * sx, ZC - 0.011, ZC + 0.009, 'BK', 'fan')
        span(0.34, 0.36, 0.06 * sx, 0.07 * sx, ZC - 0.011, ZC + 0.009, 'YL', 'fan')
    # swimmerets under the abdomen (one bone, they ripple)
    for i in range(4):
        y = -0.04 + i * 0.06
        sym(y, y + 0.02, 0.02, 0.04, ZC - 0.11, ZC - 0.05, 'LG', 'swim')
    # antennae: long thin, sweeping back along the body
    for sx, s in ((1, 'L'), (-1, 'R')):
        span(-0.38, -0.30, 0.025 * sx, 0.035 * sx, ZC + 0.03, ZC + 0.04, 'AN', f'ant.{s}')
        span(-0.40, -0.38, 0.03 * sx, 0.04 * sx, ZC + 0.04, ZC + 0.10, 'AN', f'ant.{s}')
        span(-0.38, -0.05, 0.04 * sx, 0.055 * sx, ZC + 0.10, ZC + 0.115, 'AN', f'ant.{s}')
        span(-0.05, 0.30, 0.055 * sx, 0.07 * sx, ZC + 0.10, ZC + 0.115, 'AN', f'ant.{s}')
    # detail level C (user picked C for every model): rostrum teeth, carapace groove + spine + speckles, antennal scales,
    # antennules, mouthparts, leg joints + claws, pleuron rims, abdomen ridge, pale underside plates, swimmeret fringes,
    # tail-fan rays, telson spine, segmented antennae
    for i in range(4):
        y = -0.39 + i * 0.025
        span(y, y + 0.01, -0.006, 0.006, ZC + 0.075, ZC + 0.088, 'BK', 'body')
    span(-0.37, -0.355, -0.006, 0.006, ZC + 0.03, ZC + 0.04, 'BK', 'body')
    span(-0.28, -0.10, -0.008, 0.008, ZC + 0.08, ZC + 0.088, 'B3', 'body')
    for sx in (1, -1):
        span(-0.17, -0.15, 0.07 * sx, 0.074 * sx, ZC, ZC + 0.04, 'BK', 'body')
        span(-0.15, -0.13, 0.07 * sx, 0.074 * sx, ZC - 0.04, ZC, 'BK', 'body')
        span(-0.27, -0.255, 0.07 * sx, 0.084 * sx, ZC + 0.01, ZC + 0.022, 'B2', 'body')
        for y, z in ((-0.29, -0.02), (-0.25, 0.03), (-0.24, -0.03), (-0.19, 0.02), (-0.12, 0.02), (-0.11, -0.03)):
            span(y, y + 0.014, 0.07 * sx, 0.074 * sx, ZC + z, ZC + z + 0.014, 'SP', 'body')
        for y in (-0.25, -0.15):
            span(y, y + 0.014, 0.02 * sx, 0.034 * sx, ZC + 0.08, ZC + 0.084, 'SP', 'body')
        span(-0.37, -0.29, 0.03 * sx, 0.058 * sx, ZC, ZC + 0.01, 'B2', 'body')
        span(-0.375, -0.365, 0.05 * sx, 0.06 * sx, ZC - 0.002, ZC + 0.012, 'BK', 'body')
        span(-0.43, -0.30, 0.014 * sx, 0.022 * sx, ZC + 0.02, ZC + 0.028, 'AN', 'body')
        span(-0.46, -0.43, 0.010 * sx, 0.016 * sx, ZC + 0.022, ZC + 0.028, 'AN', 'body')
        span(-0.45, -0.43, 0.022 * sx, 0.03 * sx, ZC + 0.018, ZC + 0.024, 'AN', 'body')
        span(-0.32, -0.27, 0.008 * sx, 0.024 * sx, ZC - 0.09, ZC - 0.06, 'LG', 'body')
        span(-0.35, -0.31, 0.012 * sx, 0.02 * sx, ZC - 0.085, ZC - 0.075, 'LJ', 'body')
        for i in range(5):
            y = -0.26 + i * 0.035
            span(y - 0.002, y + 0.016, 0.028 * sx, 0.052 * sx, ZC - 0.1, ZC - 0.092, 'LJ', 'body')
            if i < 3:
                span(y - 0.003, y + 0.017, 0.027 * sx, 0.053 * sx, ZC - 0.14, ZC - 0.13, 'LJ', 'body')
    for k, ((y0, y1, h), b) in enumerate(zip(SEG, SEGB)):
        for sx in (1, -1):
            span(y0 + 0.004, y1 - 0.024, 0.065 * sx, 0.069 * sx, ZC - h, ZC - h + 0.012, 'B3', b)
            span(y0 + 0.012, y0 + 0.026, 0.065 * sx, 0.069 * sx, ZC + 0.004, ZC + 0.016, 'SP', b)
        if k >= 2:
            span(y0, y1 - 0.022, -0.006, 0.006, ZC + h, ZC + h + 0.008, 'B3', b)
        span(y0 + 0.004, y1 - 0.024, -0.045, 0.045, ZC - h - 0.004, ZC - h, 'UB', b)
    for i in range(4):
        y = -0.04 + i * 0.06
        sym(y - 0.002, y + 0.022, 0.018, 0.042, ZC - 0.12, ZC - 0.11, 'AN', 'swim')
        sym(y - 0.001, y + 0.021, 0.019, 0.041, ZC - 0.085, ZC - 0.078, 'LJ', 'swim')
    for sx in (1, -1):
        for xr in (0.03, 0.045):
            span(0.275, 0.328, (xr - 0.0025) * sx, (xr + 0.0025) * sx, ZC + 0.008, ZC + 0.012, 'B3', 'fan')
        span(0.28, 0.325, 0.02 * sx, 0.055 * sx, ZC - 0.014, ZC - 0.01, 'UB', 'fan')
    span(0.37, 0.385, -0.005, 0.005, ZC - 0.006, ZC + 0.006, 'YL', 'fan')
    span(0.27, 0.35, -0.004, 0.004, ZC + 0.02, ZC + 0.024, 'B3', 'fan')
    for sx, s in ((1, 'L'), (-1, 'R')):
        for i in range(5):
            y = -0.35 + i * 0.06
            span(y, y + 0.01, 0.038 * sx, 0.057 * sx, ZC + 0.098, ZC + 0.117, 'AD', f'ant.{s}')
        for i in range(6):
            y = -0.02 + i * 0.06
            span(y, y + 0.01, 0.053 * sx, 0.072 * sx, ZC + 0.098, ZC + 0.117, 'AD', f'ant.{s}')


def idle(f):
    ph = TAU * f / 40
    return {'ant.L': (6 * S(ph * 2), 0, 8 * S(ph)), 'ant.R': (6 * S(ph * 2 + 1), 0, -8 * S(ph + 0.7)),
            'swim': (20 * S(ph * 3), 0, 0), 'abd1': (2 * S(ph), 0, 0), 'abd3': (3 * S(ph - 0.6), 0, 0), 'fan': (5 * S(ph - 1.2), 0, 0),
            'root_loc': (0, 0, 0.01 * S(ph))}


def flick(f):   # tail snap: abdomen curls under fast, body shoots backward (+Y) and up, then uncurls and settles
    if f < 4: c = EASE(f / 4)
    elif f < 14: c = 1 - EASE((f - 4) / 10)
    else: c = 0
    back = 0.45 * EASE(min(f / 10, 1)) * (1 - EASE(max(0, (f - 24) / 16)))
    up = 0.12 * S(math.pi * min(f / 20, 1))
    return {'abd1': (35 * c, 0, 0), 'abd2': (40 * c, 0, 0), 'abd3': (45 * c, 0, 0), 'fan': (30 * c, 0, 0),
            'ant.L': (-15 * c, 0, 10 * c), 'ant.R': (-15 * c, 0, -10 * c), 'root_loc': (0, back, up)}


CLIPS = {'Idle': (40, idle), 'Flick': (40, flick)}

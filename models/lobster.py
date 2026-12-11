# กุ้งมังกรเจ็ดสี (Panulirus versicolor) — ref: design/refs/sea/models/r2-3-deep.jpeg (row 2) · teal body, white spots, thick white antennae, black-white banded legs
import math
S, TAU = math.sin, math.tau
EASE = lambda u: u * u * (3 - 2 * u)

NAME = 'Lobster'
STUDS = 2.6  # x2 game scale (catch items): real 0.3 m body -> 6 x 0.3 / 0.7 modelled
PALETTE = dict(T1='3f9aa0', T2='5cb4b4', T3='2e7478', OL='8a8a5a', BK='1e2226', WT='eef0ec', SP='e8f4f0', EY='141418',
               WH='f4f4f4', AN='e4e6e2', AB='2a2e30', UB='c8d6d0', YL='c8b45a', LJ='6a5a3a')
GLOW = set()
ZC = 0.12
SEG = [(-0.06, 0.0, 0.07), (0.0, 0.06, 0.066), (0.06, 0.12, 0.062), (0.12, 0.18, 0.056), (0.18, 0.24, 0.05), (0.24, 0.29, 0.044)]
SEGB = ['abd1', 'abd1', 'abd2', 'abd2', 'abd3', 'abd3']
LEGY = (-0.27, -0.23, -0.19, -0.15, -0.11)
BONES = [('root', (0, 0, 0), (0, 0, 0.1), None),
         ('body', (0, -0.06, ZC), (0, -0.3, ZC), 'root'),
         ('abd1', (0, -0.06, ZC), (0, 0.06, ZC), 'body'),
         ('abd2', (0, 0.06, ZC), (0, 0.18, ZC), 'abd1'),
         ('abd3', (0, 0.18, ZC), (0, 0.29, ZC), 'abd2'),
         ('fan', (0, 0.29, ZC), (0, 0.40, ZC), 'abd3'),
         ('legs', (0, -0.19, ZC - 0.05), (0, -0.19, ZC - 0.12), 'body'),
         ('ant.L', (0.04, -0.32, ZC + 0.06), (0.08, -0.5, ZC + 0.2), 'body'),
         ('ant.R', (-0.04, -0.32, ZC + 0.06), (-0.08, -0.5, ZC + 0.2), 'body')]
PREVIEW = dict(target=(0, -0.05, 0.14), ortho=1.3, shots=[('Flick', 6)], loop='Idle')


def build(K):
    span, sym = K.span, K.sym
    # carapace: chunky, spiny, teal with olive shading low on the sides
    span(-0.30, -0.06, -0.08, 0.08, ZC - 0.06, ZC + 0.05, 'T1', 'body')
    span(-0.29, -0.06, -0.06, 0.06, ZC + 0.05, ZC + 0.08, 'T2', 'body')
    span(-0.30, -0.06, -0.081, 0.081, ZC - 0.06, ZC - 0.03, 'OL', 'body')
    span(-0.29, -0.07, -0.07, 0.07, ZC - 0.07, ZC - 0.06, 'UB', 'body')
    for sx in (1, -1):
        span(-0.34, -0.30, 0.03 * sx, 0.06 * sx, ZC + 0.04, ZC + 0.10, 'T3', 'body')     # horns over the eyes
        span(-0.35, -0.33, 0.035 * sx, 0.05 * sx, ZC + 0.10, ZC + 0.12, 'WT', 'body')
        span(-0.33, -0.30, 0.06 * sx, 0.085 * sx, ZC + 0.03, ZC + 0.06, 'EY', 'body')
        span(-0.325, -0.315, 0.085 * sx, 0.088 * sx, ZC + 0.045, ZC + 0.055, 'WH', 'body')
        for y in (-0.26, -0.20, -0.14, -0.09):                                       # spines along the top edge
            span(y, y + 0.014, 0.05 * sx, 0.062 * sx, ZC + 0.08, ZC + 0.095, 'T3', 'body')
    # abdomen with dark joint bands + white edge
    for (y0, y1, h), b in zip(SEG, SEGB):
        span(y0, y1, -0.07, 0.07, ZC - h, ZC + h * 0.7, 'T1', b)
        span(y0, y1, -0.05, 0.05, ZC + h * 0.7, ZC + h, 'T2', b)
        span(y1 - 0.012, y1, -0.072, 0.072, ZC - h + 0.006, ZC + h + 0.003, 'AB', b)
        span(y1 - 0.018, y1 - 0.012, -0.072, 0.072, ZC + h * 0.3, ZC + h + 0.003, 'WT', b)
    # tail fan
    span(0.29, 0.39, -0.015, 0.015, ZC - 0.02, ZC + 0.02, 'T2', 'fan')
    for sx in (1, -1):
        span(0.30, 0.38, 0.015 * sx, 0.07 * sx, ZC - 0.01, ZC + 0.01, 'T1', 'fan')
        span(0.36, 0.38, 0.015 * sx, 0.07 * sx, ZC - 0.011, ZC + 0.011, 'OL', 'fan')
    # legs: 5 pairs, black-and-white bands, one bone (they paddle together)
    for i, y in enumerate(LEGY):
        for sx in (1, -1):
            span(y, y + 0.018, 0.06 * sx, 0.12 * sx, ZC - 0.05, ZC - 0.035, 'WT', 'legs')
            span(y, y + 0.018, 0.10 * sx, 0.12 * sx, ZC - 0.10, ZC - 0.05, 'BK', 'legs')
            span(y, y + 0.018, 0.10 * sx, 0.12 * sx, ZC - 0.13, ZC - 0.10, 'WT', 'legs')
            span(y + 0.002, y + 0.016, 0.104 * sx, 0.116 * sx, ZC - 0.15, ZC - 0.13, 'BK', 'legs')
    # antennae: thick, white, spiny bases with black bands, sweep up and back
    for sx, s in ((1, 'L'), (-1, 'R')):
        b = f'ant.{s}'
        span(-0.40, -0.30, 0.03 * sx, 0.06 * sx, ZC + 0.04, ZC + 0.07, 'AN', b)
        span(-0.37, -0.355, 0.028 * sx, 0.062 * sx, ZC + 0.038, ZC + 0.072, 'BK', b)
        span(-0.46, -0.40, 0.035 * sx, 0.058 * sx, ZC + 0.05, ZC + 0.12, 'AN', b)
        span(-0.45, -0.43, 0.033 * sx, 0.06 * sx, ZC + 0.08, ZC + 0.095, 'BK', b)
        span(-0.46, -0.10, 0.042 * sx, 0.054 * sx, ZC + 0.12, ZC + 0.135, 'AN', b)
        span(-0.10, 0.30, 0.05 * sx, 0.06 * sx, ZC + 0.135, ZC + 0.146, 'AN', b)
    # detail level C: white spots (top, sides), carapace groove, abdomen side plates with spots, swimmerets + pale belly
    # plates, antennule pair with banding, mouthparts, tail-fan rays, telson tip
    for y, x in ((-0.27, 0.02), (-0.23, -0.03), (-0.18, 0.025), (-0.14, -0.02), (-0.10, 0.01)):
        span(y, y + 0.014, x, x + 0.014, ZC + 0.08, ZC + 0.084, 'SP', 'body')
    for sx in (1, -1):
        for y, z in ((-0.26, 0.0), (-0.21, 0.025), (-0.16, -0.005), (-0.11, 0.02)):
            span(y, y + 0.016, 0.08 * sx, 0.084 * sx, ZC + z, ZC + z + 0.016, 'SP', 'body')
        span(-0.18, -0.165, 0.08 * sx, 0.084 * sx, ZC - 0.03, ZC + 0.05, 'T3', 'body')
        span(-0.36, -0.30, 0.012 * sx, 0.02 * sx, ZC + 0.0, ZC + 0.012, 'AN', 'body')
        span(-0.42, -0.36, 0.01 * sx, 0.016 * sx, ZC + 0.002, ZC + 0.01, 'BK', 'body')
        span(-0.33, -0.29, 0.01 * sx, 0.024 * sx, ZC - 0.09, ZC - 0.06, 'LJ', 'body')
    for k, ((y0, y1, h), b) in enumerate(zip(SEG, SEGB)):
        for sx in (1, -1):
            span(y0 + 0.004, y1 - 0.02, 0.07 * sx, 0.074 * sx, ZC - h, ZC - h + 0.02, 'T3', b)
            span(y0 + 0.012, y0 + 0.026, 0.07 * sx, 0.074 * sx, ZC + 0.004, ZC + 0.018, 'SP', b)
        span(y0 + 0.02, y0 + 0.034, -0.03 + 0.02 * (k % 3), -0.016 + 0.02 * (k % 3), ZC + h, ZC + h + 0.004, 'SP', b)
        span(y0 + 0.004, y1 - 0.02, -0.045, 0.045, ZC - h - 0.004, ZC - h, 'UB', b)
        sym(y0 + 0.01, y0 + 0.03, 0.02, 0.04, ZC - h - 0.03, ZC - h - 0.004, 'YL', b)
    for sx in (1, -1):
        for xr in (0.03, 0.05):
            span(0.305, 0.355, (xr - 0.0025) * sx, (xr + 0.0025) * sx, ZC + 0.01, ZC + 0.014, 'T3', 'fan')
    span(0.39, 0.4, -0.006, 0.006, ZC - 0.006, ZC + 0.006, 'WT', 'fan')


def idle(f):   # in its crevice: big antennae sweep, legs shift, tail breathes
    ph = TAU * f / 48
    return {'ant.L': (6 * S(ph), 0, 10 * S(ph * 0.5)), 'ant.R': (6 * S(ph + 1.2), 0, -10 * S(ph * 0.5 + 0.8)),
            'legs': (5 * S(ph * 2), 0, 0), 'abd3': (2 * S(ph - 0.6), 0, 0), 'fan': (4 * S(ph - 1.2), 0, 0),
            'root_loc': (0, 0, 0.004 * S(ph))}


def flick(f):   # tail snap backward into the den, antennae swing forward as a shield, settles
    c = EASE(f / 4) if f < 4 else 1 - EASE((f - 4) / 10) if f < 14 else 0
    back = 0.35 * EASE(min(f / 10, 1)) * (1 - EASE(max(0, (f - 24) / 16)))
    return {'abd1': (30 * c, 0, 0), 'abd2': (35 * c, 0, 0), 'abd3': (40 * c, 0, 0), 'fan': (30 * c, 0, 0),
            'ant.L': (-20 * c, 0, -10 * c), 'ant.R': (-20 * c, 0, 10 * c), 'legs': (-15 * c, 0, 0), 'root_loc': (0, back, 0.03 * c)}


CLIPS = {'Idle': (48, idle), 'Flick': (40, flick)}

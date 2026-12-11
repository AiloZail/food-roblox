# กั้ง (Harpiosquilla / Oratosquilla, mantis shrimp) — ref: design/refs/sea/models/r2-2-reef.jpeg (row 6) · grey-green, dark bands, folded raptorial claws
import math
S, TAU = math.sin, math.tau
EASE = lambda u: u * u * (3 - 2 * u)

NAME = 'Mantis'
STUDS = 2.3  # x2 game scale (catch items): real 0.25 m -> 6 x 0.25 / 0.65 modelled
PALETTE = dict(G1='a3b09a', G2='c0cab6', G3='7e8c76', BK='2c3a30', LG='b8c2ae', EY='141418', EG='4a6a5a', WH='f2f4ee',
               AN='c6ccbc', UB='d8ddd0', OR='d08a5a', SP='e8ece2', RD='8a4a3a')
GLOW = set()
ZC = 0.07
SEG = [(-0.08 + i * 0.063, -0.08 + (i + 1) * 0.063) for i in range(6)]
BONES = [('root', (0, 0, 0), (0, 0, 0.1), None),
         ('body', (0, -0.08, ZC), (0, -0.25, ZC), 'root'),
         ('abd1', (0, -0.08, ZC), (0, 0.11, ZC), 'body'),
         ('abd2', (0, 0.11, ZC), (0, 0.30, ZC), 'abd1'),
         ('fan', (0, 0.30, ZC), (0, 0.38, ZC), 'abd2'),
         ('swim', (0, 0.05, ZC - 0.04), (0, 0.05, ZC - 0.07), 'abd1'),
         ('rapt.L', (0.04, -0.15, ZC), (0.04, -0.25, ZC), 'body'),
         ('rapt.R', (-0.04, -0.15, ZC), (-0.04, -0.25, ZC), 'body'),
         ('ant.L', (0.02, -0.26, ZC + 0.03), (0.06, -0.4, ZC + 0.06), 'body'),
         ('ant.R', (-0.02, -0.26, ZC + 0.03), (-0.06, -0.4, ZC + 0.06), 'body')]
PREVIEW = dict(target=(0, 0.0, 0.07), ortho=0.9, shots=[('Strike', 6)], loop='Idle')


def build(K):
    span, sym = K.span, K.sym
    # head shield + eyes on stalks
    span(-0.20, -0.08, -0.06, 0.06, ZC - 0.035, ZC + 0.035, 'G1', 'body')
    span(-0.19, -0.08, -0.045, 0.045, ZC + 0.035, ZC + 0.045, 'G2', 'body')
    span(-0.24, -0.20, -0.02, 0.02, ZC - 0.01, ZC + 0.02, 'G1', 'body')
    for sx in (1, -1):
        span(-0.27, -0.24, 0.01 * sx, 0.025 * sx, ZC + 0.01, ZC + 0.04, 'G3', 'body')
        span(-0.29, -0.255, 0.008 * sx, 0.038 * sx, ZC + 0.035, ZC + 0.065, 'EG', 'body')
        span(-0.292, -0.287, 0.014 * sx, 0.032 * sx, ZC + 0.045, ZC + 0.055, 'EY', 'body')
        span(-0.292, -0.288, 0.02 * sx, 0.026 * sx, ZC + 0.057, ZC + 0.062, 'WH', 'body')
    # abdomen: 6 flat segments, dark band at the back of each
    for k, (y0, y1) in enumerate(SEG):
        b = 'abd1' if k < 3 else 'abd2'
        w = 0.07 - 0.003 * k
        span(y0, y1, -w, w, ZC - 0.035, ZC + 0.03, 'G1', b)
        span(y0, y1, -w * 0.8, w * 0.8, ZC + 0.03, ZC + 0.04, 'G2', b)
        span(y1 - 0.02, y1, -w - 0.002, w + 0.002, ZC - 0.02, ZC + 0.042, 'BK', b)
    # tail fan: telson + uropods with dark patches and pale tips
    span(0.30, 0.37, -0.03, 0.03, ZC - 0.012, ZC + 0.012, 'G1', 'fan')
    for sx in (1, -1):
        span(0.30, 0.36, 0.03 * sx, 0.075 * sx, ZC - 0.008, ZC + 0.008, 'G3', 'fan')
        span(0.33, 0.36, 0.04 * sx, 0.065 * sx, ZC - 0.009, ZC + 0.009, 'BK', 'fan')
        span(0.36, 0.38, 0.045 * sx, 0.075 * sx, ZC - 0.008, ZC + 0.008, 'SP', 'fan')
    # raptorial claws folded under the head (own bones): upper arm + jackknife dactyl with spines
    for sx, s in ((1, 'L'), (-1, 'R')):
        b = f'rapt.{s}'
        span(-0.25, -0.14, 0.03 * sx, 0.055 * sx, ZC - 0.03, ZC - 0.005, 'LG', b)
        span(-0.24, -0.13, 0.032 * sx, 0.053 * sx, ZC - 0.05, ZC - 0.03, 'G2', b)
        for k in range(4):
            span(-0.23 + k * 0.025, -0.222 + k * 0.025, 0.036 * sx, 0.05 * sx, ZC - 0.06, ZC - 0.05, 'WH', b)
        span(-0.255, -0.24, 0.03 * sx, 0.055 * sx, ZC - 0.05, ZC - 0.005, 'OR', b)
    # walking legs (3 pairs) + swimmerets
    for i in range(3):
        y = -0.12 + i * 0.025
        sym(y, y + 0.01, 0.03, 0.06, ZC - 0.07, ZC - 0.035, 'LG', 'body')
    for i in range(4):
        y = -0.06 + i * 0.045
        sym(y, y + 0.016, 0.015, 0.04, ZC - 0.06, ZC - 0.035, 'UB', 'swim')
    # antennae (long, thin) + antennal scales
    for sx, s in ((1, 'L'), (-1, 'R')):
        b = f'ant.{s}'
        span(-0.32, -0.24, 0.02 * sx, 0.028 * sx, ZC + 0.03, ZC + 0.038, 'AN', b)
        span(-0.42, -0.32, 0.028 * sx, 0.036 * sx, ZC + 0.038, ZC + 0.046, 'AN', b)
        span(-0.30, -0.25, 0.03 * sx, 0.05 * sx, ZC + 0.015, ZC + 0.022, 'OR', b)
    # detail level C: mottle on head shield (top + sides), carinae ridges on segments, pale undersides, leg joints,
    # antennule pairs, telson spines, side spots on every segment
    for y, x in ((-0.18, 0.02), (-0.15, -0.03), (-0.12, 0.01), (-0.1, -0.035)):
        span(y, y + 0.014, x, x + 0.014, ZC + 0.045, ZC + 0.049, 'G3', 'body')
    for sx in (1, -1):
        span(-0.18, -0.10, 0.06 * sx, 0.064 * sx, ZC - 0.01, ZC + 0.01, 'G3', 'body')
        span(-0.14, -0.126, 0.06 * sx, 0.064 * sx, ZC + 0.012, ZC + 0.026, 'BK', 'body')
    for k, (y0, y1) in enumerate(SEG):
        b = 'abd1' if k < 3 else 'abd2'
        w = 0.07 - 0.003 * k
        for xr in (-0.03, 0.03):
            span(y0 + 0.006, y1 - 0.024, xr - 0.004, xr + 0.004, ZC + 0.04, ZC + 0.046, 'G3', b)
        for sx in (1, -1):
            span(y0 + 0.01, y0 + 0.026, w * sx, (w + 0.004) * sx, ZC - 0.015, ZC + 0.005, 'G3', b)
        span(y0 + 0.004, y1 - 0.024, -w * 0.8, w * 0.8, ZC - 0.039, ZC - 0.035, 'UB', b)
    for i in range(3):
        y = -0.12 + i * 0.025
        sym(y - 0.001, y + 0.011, 0.058, 0.062, ZC - 0.05, ZC - 0.04, 'G3', 'body')
    for sx in (1, -1):
        span(-0.30, -0.24, 0.004 * sx, 0.01 * sx, ZC + 0.02, ZC + 0.026, 'AN', 'body')
        span(-0.32, -0.30, 0.004 * sx, 0.014 * sx, ZC + 0.022, ZC + 0.028, 'AN', 'body')
        span(0.37, 0.385, 0.01 * sx, 0.02 * sx, ZC - 0.006, ZC + 0.006, 'WH', 'fan')
    span(0.37, 0.39, -0.005, 0.005, ZC - 0.006, ZC + 0.006, 'WH', 'fan')
    span(0.30, 0.36, -0.006, 0.006, ZC + 0.012, ZC + 0.018, 'RD', 'fan')


def idle(f):   # peering from its burrow: antennae flick, claws twitch, swimmerets ripple
    ph = TAU * f / 40
    return {'ant.L': (8 * S(ph * 2), 0, 10 * S(ph)), 'ant.R': (8 * S(ph * 2 + 1), 0, -10 * S(ph + 0.7)),
            'swim': (20 * S(ph * 3), 0, 0), 'rapt.L': (5 * max(0, S(ph * 3)), 0, 0), 'rapt.R': (5 * max(0, S(ph * 3 + 1)), 0, 0),
            'abd2': (2 * S(ph), 0, 0), 'fan': (4 * S(ph - 0.8), 0, 0), 'root_loc': (0, 0, 0.004 * S(ph))}


def strike(f):   # the punch: claws flick forward in 2 frames, lunge, snap back
    if f < 2: c = 0
    elif f < 4: c = (f - 2) / 2
    elif f < 10: c = 1
    else: c = 1 - EASE(min((f - 10) / 8, 1))
    lunge = -0.05 * c
    r = idle(f)
    r['rapt.L'] = (-70 * c, 0, 0); r['rapt.R'] = (-70 * c, 0, 0)
    r['body'] = (-6 * c, 0, 0); r['root_loc'] = (0, lunge, 0.01 * c)
    return r


CLIPS = {'Idle': (40, idle), 'Strike': (36, strike)}

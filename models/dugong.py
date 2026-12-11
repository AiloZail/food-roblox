# พะยูน (Dugong dugon) — ref: r2-6-bigsea.jpeg (row 5) · smooth grey, round body, broad down-turned snout disc, paddle flippers, whale-like fluke
import math
S, TAU = math.sin, math.tau
EASE = lambda u: (lambda v: v * v * (3 - 2 * v))(min(max(u, 0.0), 1.0))

NAME = 'Dugong'
STUDS = 17.0  # x2 game scale (sea life): real 2.7 m -> 6 x 2.7 / 0.95 modelled
PALETTE = dict(D1='a4a8ac', D2='8a8e94', D3='c4c6c8', SN='b4b6b8', FN='949aa0', SC='7c8088', EY='1c1a22', WH='f4f6f8',
               NS='5a5e64', BR='d6d6d2')
GLOW = set()
ZC = 0.2
# body sections: (y0, y1, half height, half width, bone)
SEC = [(-0.40, -0.34, 0.07, 0.08, 'head'), (-0.34, -0.26, 0.095, 0.11, 'head'), (-0.26, -0.14, 0.12, 0.14, 'body'),
       (-0.14, 0.0, 0.13, 0.15, 'body'), (0.0, 0.12, 0.12, 0.14, 'body'), (0.12, 0.22, 0.095, 0.11, 'tail1'),
       (0.22, 0.32, 0.065, 0.075, 'tail1'), (0.32, 0.40, 0.04, 0.045, 'tail2')]
BONES = [('root', (0, 0, 0), (0, 0, 0.1), None), ('body', (0, 0.05, ZC), (0, -0.2, ZC), 'root'),
         ('head', (0, -0.26, ZC), (0, -0.45, ZC - 0.03), 'body'), ('tail1', (0, 0.12, ZC), (0, 0.32, ZC), 'body'),
         ('tail2', (0, 0.32, ZC), (0, 0.55, ZC), 'tail1'),
         ('fl.L', (0.13, -0.2, ZC - 0.06), (0.24, -0.12, ZC - 0.12), 'body'), ('fl.R', (-0.13, -0.2, ZC - 0.06), (-0.24, -0.12, ZC - 0.12), 'body')]
PREVIEW = dict(target=(0, 0, 0.2), ortho=1.3, shots=[('Breathe', 20)], loop='Idle')


def build(K):
    span, limb, zc = K.span, K.limb, ZC
    for y0, y1, h, w, b in SEC:
        span(y0, y1, -w, w, zc - h, zc - 0.3 * h, 'D3', b)
        span(y0, y1, -w, w, zc - 0.3 * h, zc + 0.5 * h, 'D1', b)
        span(y0, y1, -0.8 * w, 0.8 * w, zc + 0.5 * h, zc + h, 'D2', b)
        if h > 0.09:
            span(y0 + 0.01, y1 - 0.01, -0.55 * w, 0.55 * w, zc + h, zc + h + 0.008, 'D2', b)
    # scars and pale blotches on the back + flanks (dugongs are always scratched up)
    at = lambda y: next(x for x in SEC if x[0] <= y < x[1])
    for y, x, ln in ((-0.24, 0.05, 0.08), (-0.12, -0.06, 0.1), (0.02, 0.03, 0.08), (0.14, -0.02, 0.06)):
        y0, y1, h, w, b = at(y)
        top = zc + h + (0.008 if h > 0.09 else 0)
        span(y, min(y + ln, y1 - 0.012), x - 0.006, x + 0.006, top, top + 0.006, 'SC', b)
    for sx in (1, -1):
        for y, fz in ((-0.24, 0.1), (-0.12, -0.1), (0.02, 0.2)):
            y0, y1, h, w, b = at(y)
            span(y + 0.01, min(y + 0.06, y1 - 0.01), w * sx, (w + 0.008) * sx, zc + fz * h - 0.02, zc + fz * h + 0.02, 'BR', b)
    # snout disc: wide, flat, turned down, with whisker pad, nostrils on top, little eyes
    span(-0.46, -0.40, -0.075, 0.075, zc - 0.10, zc + 0.03, 'SN', 'head')
    span(-0.475, -0.46, -0.06, 0.06, zc - 0.11, zc - 0.01, 'SN', 'head')
    span(-0.478, -0.475, -0.045, 0.045, zc - 0.10, zc - 0.03, 'D2', 'head')
    for sx in (1, -1):
        for j in range(3):
            span(-0.477, -0.475, (0.012 + 0.012 * j) * sx, (0.016 + 0.012 * j) * sx, zc - 0.07 + 0.012 * j, zc - 0.064 + 0.012 * j, 'NS', 'head')
        span(-0.44, -0.425, 0.02 * sx, 0.035 * sx, zc + 0.03, zc + 0.036, 'NS', 'head')
        span(-0.36, -0.345, 0.095 * sx, 0.101 * sx, zc + 0.015, zc + 0.033, 'EY', 'head')
        span(-0.358, -0.352, 0.101 * sx, 0.103 * sx, zc + 0.025, zc + 0.031, 'WH', 'head')
        span(-0.46, -0.41, 0.075 * sx, 0.08 * sx, zc - 0.09, zc - 0.06, 'D3', 'head')                  # mouth pad
    # flippers + fluke
    for s, sx in (('L', 1), ('R', -1)):
        limb((0.13 * sx, -0.2, zc - 0.06), (0.25 * sx, -0.11, zc - 0.13), 0.08, 0.025, 'FN', f'fl.{s}', 0.02)
        limb((0.20 * sx, -0.14, zc - 0.1), (0.25 * sx, -0.11, zc - 0.13), 0.05, 0.03, 'D2', f'fl.{s}', 0.01)
    for i in range(5):
        y = 0.40 + i * 0.03
        half = 0.05 + 0.04 * i if i < 4 else 0.2
        span(y, y + 0.03, -half, half, zc - 0.012, zc + 0.012, 'FN' if i < 4 else 'D2', 'tail2')
    for sx in (1, -1):
        span(0.49, 0.55, 0.07 * sx, 0.2 * sx, zc - 0.012, zc + 0.012, 'FN', 'tail2')
    span(0.40, 0.53, -0.015, 0.015, zc + 0.012, zc + 0.02, 'D2', 'tail2')


def swim(f, L, amp):   # fluke beats up and down (mammal), flippers steer
    ph = TAU * f / L
    return {'tail1': (8 * amp * S(ph), 0, 0), 'tail2': (16 * amp * S(ph - 1.0), 0, 0), 'body': (-2 * amp * S(ph + 0.8), 0, 0),
            'head': (2 * S(ph * 0.5), 0, 0), 'fl.L': (0, -8 * S(ph), 0), 'fl.R': (0, 8 * S(ph), 0),
            'root_loc': (0, 0, 0.01 * amp * S(ph + 1.6))}


def idle(f):   # drifts along the bottom, snout down, ploughing seagrass with little nods
    r = swim(f, 48, 0.5)
    r['head'] = (14 + 5 * S(TAU * f / 12), 0, 2 * S(TAU * f / 48))
    r['body'] = (r['body'][0] + 5, 0, 0)
    return r


def breathe(f):   # rises to the surface nose first, breathes, sinks back
    r = swim(f, 32, 1.2)
    up = EASE(f / 26) * (1 - EASE((f - 54) / 22))
    r['body'] = (r['body'][0] - 22 * up + 5 * (1 - up), 0, 0)
    r['head'] = (14 * (1 - up) - 8 * up, 0, 0)
    r['root_loc'] = (0, 0, 0.3 * up)
    return r


CLIPS = {'Idle': (48, idle), 'Breathe': (80, breathe)}

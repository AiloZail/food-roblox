# ปลาไหลมอเรย์ (Gymnothorax, yellow-margin moray) — ref: r2-6-bigsea.jpeg (row 1) · olive-yellow, dark mottles, fin ridge, open toothy mouth
import math
S, TAU = math.sin, math.tau
EASE = lambda u: (lambda v: v * v * (3 - 2 * v))(min(max(u, 0.0), 1.0))

NAME = 'Moray'
STUDS = 7.5  # x2 game scale (sea life): real 1.3 m -> 6 x 1.3 / 1.04 modelled
PALETTE = dict(Y1='b8a830', Y2='948622', Y3='d4ca6a', DK='5a5418', FN='a89a28', FE='d8cc40', MO='a8302a', TT='f4f0e0',
               EY='1c1a22', WH='f4efe6', NS='7a6e1c')
GLOW = set()
ZC = 0.12
N = 7
Y0, Y1 = -0.36, 0.50
SEG = [Y0 + (Y1 - Y0) * i / N for i in range(N + 1)]


def H(y):   # body half-height along the length
    return 0.08 if y < 0.0 else 0.08 - 0.055 * (y / Y1) ** 1.4


BONES = [('root', (0, 0, 0), (0, 0, 0.1), None), ('head', (0, Y0, ZC), (0, -0.5, ZC), 'root'),
         ('jaw', (0, -0.37, ZC - 0.012), (0, -0.52, ZC - 0.012), 'head')]
for i in range(N):
    BONES.append((f's{i}', (0, SEG[i], ZC), (0, SEG[i + 1], ZC), 'head' if i == 0 else f's{i - 1}'))
PREVIEW = dict(target=(0, 0, 0.12), ortho=1.3, shots=[('Lunge', 14)], loop='Idle')


def build(K):
    span, zc = K.span, ZC
    w = 0.05
    # head: roof, side walls framing the mouth, red mouth roof, upper teeth, snout, nostril tubes, eyes, gill hole
    span(-0.52, Y0, -w, w, zc + 0.005, zc + 0.075, 'Y1', 'head')
    span(-0.50, Y0, -0.75 * w, 0.75 * w, zc + 0.075, zc + 0.082, 'Y2', 'head')
    for sx in (1, -1):
        a0, b0 = sorted((0.6 * w * sx, w * sx)); span(-0.52, Y0, a0, b0, zc - 0.01, zc + 0.005, 'Y1', 'head')
        for j, ty in enumerate((-0.505, -0.48, -0.455, -0.43)):
            a, b = sorted((0.48 * w * sx, 0.6 * w * sx))
            span(ty, ty + 0.01, a, b, zc - 0.022 + 0.003 * (j % 2), zc - 0.006, 'TT', 'head')
        a, b = sorted((w * sx, (w + 0.006) * sx))
        span(-0.475, -0.455, a, b, zc + 0.038, zc + 0.06, 'EY', 'head')
        a2, b2 = sorted(((w + 0.006) * sx, (w + 0.008) * sx))
        span(-0.472, -0.464, a2, b2, zc + 0.05, zc + 0.057, 'WH', 'head')
        span(-0.40, -0.388, a, b, zc - 0.005, zc + 0.012, 'DK', 'head')                     # gill hole
        a3, b3 = sorted((0.25 * w * sx, 0.6 * w * sx))
        span(-0.545, -0.52, a3, b3, zc + 0.05, zc + 0.065, 'NS', 'head')                    # nostril tubes
    span(-0.50, Y0, -0.6 * w, 0.6 * w, zc - 0.006, zc + 0.005, 'MO', 'head')
    span(-0.535, -0.52, -0.8 * w, 0.8 * w, zc + 0.005, zc + 0.05, 'Y1', 'head')
    # lower jaw: floor, tongue, lower teeth (between the upper ones)
    span(-0.53, -0.37, -0.85 * w, 0.85 * w, zc - 0.05, zc - 0.02, 'Y3', 'jaw')
    span(-0.50, -0.38, -0.45 * w, 0.45 * w, zc - 0.02, zc - 0.015, 'MO', 'jaw')
    for sx in (1, -1):
        a, b = sorted((0.5 * w * sx, 0.7 * w * sx))
        for ty in (-0.493, -0.468, -0.443, -0.418):
            span(ty, ty + 0.01, a, b, zc - 0.02, zc - 0.008, 'TT', 'jaw')
    # body: belly / flank / back bands per segment, dark mottles on both flanks, fin ridge on top and below
    for i in range(N):
        ya, yb, b = SEG[i], SEG[i + 1], f's{i}'
        h = H((ya + yb) / 2)
        wb = h * 0.7
        span(ya, yb, -wb, wb, zc - h, zc - 0.3 * h, 'Y3', b)
        span(ya, yb, -wb, wb, zc - 0.3 * h, zc + 0.5 * h, 'Y1', b)
        span(ya, yb, -0.75 * wb, 0.75 * wb, zc + 0.5 * h, zc + h, 'Y2', b)
        L = yb - ya
        for j in range(4):
            for sx in (1, -1):
                fz = (-0.15, 0.25, 0.0, 0.35)[(i + j) % 4]
                py = ya + L * (0.08 + 0.23 * j)
                ww = wb if fz < 0.45 else 0.75 * wb
                a, c = sorted((ww * sx, (ww + 0.008) * sx))
                span(py, py + L * 0.2, a, c, zc + (fz - 0.25) * h, zc + (fz + 0.12) * h, 'DK', b)
        top = zc + h
        span(ya, yb, -0.008, 0.008, top, top + 0.02 + 0.006 * (i % 2), 'FN', b)
        span(ya + 0.01, yb - 0.01, -0.006, 0.006, top + 0.02 + 0.006 * (i % 2), top + 0.026 + 0.006 * (i % 2), 'FE', b)
        if ya >= 0.0:
            span(ya, yb, -0.007, 0.007, zc - h - 0.016, zc - h, 'FN', b)
    span(SEG[-1], SEG[-1] + 0.03, -0.006, 0.006, zc - 0.02, zc + 0.03, 'FE', f's{N - 1}')   # tail tip


def wave(f, L, amp, speed=1.0):
    ph = TAU * f / L * speed
    r = {f's{i}': (0, 0, amp * (3 + 2.2 * i) * S(ph - 0.8 * i)) for i in range(N)}
    r['head'] = (0, 0, amp * 4 * S(ph + 0.8))
    return r


def idle(f):   # sways in its hole, mouth slowly opens and shuts to breathe (water over the gills)
    r = wave(f, 48, 0.6)
    r['jaw'] = (6 + 10 * (0.5 + 0.5 * S(TAU * f / 48 * 2)), 0, 0)
    r['root_loc'] = (0, 0, 0.01 * S(TAU * f / 48))
    return r


def lunge(f):   # pulls back, snaps forward with mouth wide, slides back
    k = EASE(f / 6) * (1 - EASE((f - 8) / 4)) if f < 12 else 0.0
    out = EASE((f - 6) / 4) * (1 - EASE((f - 16) / 14))
    r = wave(f, 48, 0.3)
    r['jaw'] = (8 + 34 * out, 0, 0)
    r['head'] = (-8 * out, 0, r['head'][2])
    r['root_loc'] = (0, 0.06 * k - 0.12 * out, 0.02 * out)
    return r


CLIPS = {'Idle': (48, idle), 'Lunge': (40, lunge)}

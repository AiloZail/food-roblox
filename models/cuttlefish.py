# หมึกกระดอง (Sepia pharaonis) — ref: design/refs/sea/models/r2-1-lagoon.jpeg (row 5) · broad mottled brown mantle, zebra bands, wavy fin skirt
import math
S, TAU = math.sin, math.tau
EASE = lambda u: u * u * (3 - 2 * u)

NAME = 'Cuttlefish'
STUDS = 2.9  # x2 game scale (catch items): real 0.3 m incl. arms -> 6 x 0.3 / 0.62 modelled
PALETTE = dict(M1='b88458', M2='9a6440', M3='5e3a22', M4='d8b48a', BL='ead8bc', FE='f0dcb8', FS='a87048', AR='a8704a',
               AS='e6c8a4', EY='141418', IR='d6b04a', WH='f8f4ea', SP='7a4a2a', IRD='e8d0a8')
GLOW = set()
ZC = 0.20
MANT = ((-0.05, 0.05, 0.11, 0.065), (0.05, 0.25, 0.13, 0.075), (0.25, 0.36, 0.11, 0.065), (0.36, 0.42, 0.07, 0.045))
FINS = 4
BONES = [('root', (0, 0, 0), (0, 0, 0.1), None),
         ('body', (0, 0.0, ZC), (0, 0.4, ZC), 'root'),
         ('head', (0, -0.05, ZC), (0, -0.14, ZC), 'body')]
for i in range(FINS):
    y = 0.0 + i * 0.105
    BONES += [(f'fin.L{i}', (0.12, y, ZC), (0.18, y, ZC), 'body'), (f'fin.R{i}', (-0.12, y, ZC), (-0.18, y, ZC), 'body')]
ARMS = [('arm.TL', 0.03, 0.025), ('arm.TR', -0.03, 0.025), ('arm.BL', 0.03, -0.025), ('arm.BR', -0.03, -0.025)]
for n, x, z in ARMS:
    BONES.append((n, (x, -0.14, ZC + z), (x, -0.3, ZC + z), 'head'))
PREVIEW = dict(target=(0, 0.05, 0.2), ortho=1.1, shots=[('Jet', 10)], loop='Idle')


def mw(y):
    return next(((w, h) for y0, y1, w, h in MANT if y0 <= y < y1), (MANT[-1][2], MANT[-1][3]))


def build(K):
    span = K.span
    # mantle: broad flat oval, pale belly, dark-banded back
    for y0, y1, w, h in MANT:
        span(y0, y1, -w, w, ZC - h, ZC + h * 0.5, 'M2', 'body')
        span(y0, y1, -w * 0.82, w * 0.82, ZC + h * 0.5, ZC + h, 'M1', 'body')
        span(y0, y1, -w * 0.85, w * 0.85, ZC - h - 0.008, ZC - h, 'BL', 'body')
    # fin skirt: thin plate the whole length on both sides, 4 bones each side -> travelling wave
    for i in range(FINS):
        y = 0.0 + i * 0.105
        y0, y1 = max(-0.05, y - 0.0525), min(0.42, y + 0.0525)
        w = mw(y)[0]
        for sx, s in ((1, 'L'), (-1, 'R')):
            b = f'fin.{s}{i}'
            span(y0, y1, w * sx, (w + 0.04) * sx, ZC - 0.012, ZC - 0.002, 'FS', b)
            span(y0, y1, (w + 0.04) * sx, (w + 0.052) * sx, ZC - 0.013, ZC - 0.001, 'FE', b)
            span(y0 + 0.01, y1 - 0.01, (w + 0.052) * sx, (w + 0.058) * sx, ZC - 0.012, ZC - 0.006, 'FE', b)
    # head + eyes (W-shaped pupil read as a dark bar with a dip)
    span(-0.14, -0.05, -0.08, 0.08, ZC - 0.05, ZC + 0.045, 'M2', 'head')
    span(-0.13, -0.05, -0.065, 0.065, ZC + 0.045, ZC + 0.06, 'M1', 'head')
    for sx in (1, -1):
        span(-0.12, -0.07, 0.08 * sx, 0.09 * sx, ZC - 0.01, ZC + 0.04, 'IR', 'head')
        span(-0.115, -0.075, 0.09 * sx, 0.096 * sx, ZC + 0.008, ZC + 0.022, 'EY', 'head')
        span(-0.1, -0.09, 0.09 * sx, 0.096 * sx, ZC + 0.0, ZC + 0.008, 'EY', 'head')
        span(-0.112, -0.104, 0.096 * sx, 0.099 * sx, ZC + 0.024, ZC + 0.032, 'WH', 'head')
        span(-0.125, -0.065, 0.075 * sx, 0.08 * sx, ZC + 0.04, ZC + 0.05, 'M3', 'head')    # brow ridge
    # arms: short thick bundle, 2 per bone
    for n, x, z in ARMS:
        for dx in (-0.014, 0.014):
            span(-0.27, -0.14, x + dx - 0.011, x + dx + 0.011, ZC + z - 0.011, ZC + z + 0.011, 'AR', n)
        span(-0.30, -0.27, x - 0.014, x + 0.014, ZC + z - 0.008, ZC + z + 0.008, 'M2', n)
    # detail level C: zebra bands over the back, mottling (top, sides, belly), mantle rim, iridescent fin edge spots,
    # arm suckers + arm bands, siphon, cuttlebone ridge, mantle tip
    for k in range(8):
        y = -0.03 + k * 0.055
        w, h = mw(y)
        span(y, y + 0.02, -0.82 * w, 0.82 * w, ZC + h, ZC + h + 0.005, 'M3', 'body')
        span(y + 0.02, y + 0.03, -0.5 * w, -0.2 * w, ZC + h, ZC + h + 0.005, 'M3', 'body')
        span(y + 0.008, y + 0.03, 0.2 * w, 0.45 * w, ZC + h, ZC + h + 0.005, 'M4', 'body')
        for sx in (1, -1):
            span(y + 0.01, y + 0.03, w * sx, (w + 0.005) * sx, ZC - 0.5 * h, ZC + 0.3 * h, 'M3' if k % 2 else 'SP', 'body')
            span(y + 0.035, y + 0.05, 0.82 * w * sx, (0.82 * w + 0.005) * sx, ZC + 0.6 * h, ZC + 0.9 * h, 'M4', 'body')
        span(y, y + 0.015, 0.3 * w, 0.45 * w, ZC - h - 0.012, ZC - h - 0.008, 'AS', 'body')
    span(-0.05, 0.40, -0.008, 0.008, ZC + 0.08, ZC + 0.086, 'M4', 'body')         # cuttlebone ridge
    span(-0.056, -0.05, -0.112, 0.112, ZC - 0.06, ZC + 0.04, 'M3', 'body')      # mantle rim
    span(0.42, 0.43, -0.02, 0.02, ZC - 0.02, ZC + 0.02, 'M3', 'body')
    span(-0.10, -0.05, -0.016, 0.016, ZC - 0.07, ZC - 0.05, 'M4', 'head')        # siphon
    for i in range(FINS):
        y = 0.0 + i * 0.105
        w = mw(y)[0]
        for sx, s in ((1, 'L'), (-1, 'R')):
            span(y - 0.02, y + 0.0, (w + 0.044) * sx, (w + 0.05) * sx, ZC - 0.001, ZC + 0.002, 'IRD', f'fin.{s}{i}')
            span(y - 0.03, y + 0.03, (w + 0.01) * sx, (w + 0.03) * sx, ZC - 0.002, ZC + 0.001, 'M3', f'fin.{s}{i}')
    for n, x, z in ARMS:
        zi = ZC + z + (0.011 if z > 0 else -0.011)
        for j in range(3):
            y = -0.255 + j * 0.035
            span(y, y + 0.014, x - 0.028, x + 0.028, zi, zi + (0.004 if z > 0 else -0.004), 'M3', n)
        if z < 0:
            for j in range(4):
                y = -0.26 + j * 0.03
                for dx in (-0.014, 0.014):
                    span(y, y + 0.008, x + dx - 0.004, x + dx + 0.004, ZC + z - 0.015, ZC + z - 0.011, 'AS', n)


def fins(ph, amp):
    r = {}
    for i in range(FINS):
        a = amp * S(ph - i * 1.2)
        r[f'fin.L{i}'] = (0, -a, 0); r[f'fin.R{i}'] = (0, a, 0)
    return r


def idle(f):   # hovering low over the sand: skirt ripples nose to tail, arms curl a little
    ph = TAU * f / 40
    r = fins(ph, 26)
    for k, (n, x, z) in enumerate(ARMS):
        r[n] = (6 * S(ph + k) * (1 if z > 0 else -1), 0, 4 * S(ph + k * 0.7) * (1 if x > 0 else -1))
    r['root_loc'] = (0, 0, 0.01 * S(ph))
    return r


def jet(f):   # startle: arms bunch, jets backward, skirt tucks, glides back to rest
    c = EASE(f / 5) if f < 5 else 1 if f < 28 else 1 - EASE(min((f - 28) / 14, 1))
    back = 0.6 * (1 - math.exp(-max(f - 4, 0) / 6)) * (1 - EASE(max(0, (f - 32) / 16)))
    r = fins(TAU * f / 8, 10 * (1 - c) + 8)
    for n, x, z in ARMS:
        r[n] = (-12 * c * (1 if z > 0 else -1), 0, -10 * c * (1 if x > 0 else -1))
    r['root_loc'] = (0, back, 0.03 * c)
    return r


CLIPS = {'Idle': (40, idle), 'Jet': (48, jet)}

# หมึกสาย (Octopus cyanea / Amphioctopus) — ref: design/refs/sea/models/r2-2-reef.jpeg (row 3) · red-brown bulb, 8 curling arms with suckers
import math
S, C, TAU = math.sin, math.cos, math.tau
EASE = lambda u: u * u * (3 - 2 * u)

NAME = 'Octopus'
STUDS = 5.0  # x2 game scale (catch items): real 0.6 m arm span -> 6 x 0.6 / 0.72 modelled
PALETTE = dict(O1='c0573a', O2='a84630', O3='d87a5a', O4='8a3624', SK='f0c4aa', SR='d89880', EY='141418', IR='e8c070',
               WH='f8f4ec', PP='e09070')
GLOW = set()
N = 8
ANG = [math.radians(22.5 + 45 * i) for i in range(N)]
R0, R1, R2, R3 = 0.06, 0.19, 0.31, 0.36
BONES = [('root', (0, 0, 0), (0, 0, 0.1), None),
         ('body', (0, 0.02, 0.08), (0, 0.02, 0.3), 'root'),
         ('mantle', (0, 0.06, 0.16), (0, 0.15, 0.3), 'body')]
for i, a in enumerate(ANG):
    d = (C(a), S(a))
    BONES.append((f'a{i}', (R0 * d[0], R0 * d[1], 0.06), (R1 * d[0], R1 * d[1], 0.03), 'body'))
    BONES.append((f't{i}', (R1 * d[0], R1 * d[1], 0.03), (R2 * d[0], R2 * d[1], 0.05), f'a{i}'))
PREVIEW = dict(target=(0, 0, 0.1), ortho=1.0, pitch=28, shots=[('Hide', 14)], loop='Idle')


def P(a, r, z):
    return (r * C(a), r * S(a), z)


def build(K):
    span, limb, box, frame = K.span, K.limb, K.box, K.frame
    # head (eyes) low and forward, mantle bulb up and back
    span(-0.08, 0.06, -0.075, 0.075, 0.04, 0.12, 'O2', 'body')
    span(-0.06, 0.05, -0.06, 0.06, 0.12, 0.15, 'O1', 'body')
    span(0.0, 0.20, -0.085, 0.085, 0.14, 0.26, 'O1', 'mantle')
    span(0.02, 0.18, -0.065, 0.065, 0.26, 0.30, 'O3', 'mantle')
    span(0.04, 0.16, -0.095, 0.095, 0.16, 0.24, 'O1', 'mantle')
    span(0.20, 0.23, -0.06, 0.06, 0.16, 0.24, 'O2', 'mantle')
    for sx in (1, -1):
        span(-0.06, -0.01, 0.075 * sx, 0.09 * sx, 0.10, 0.15, 'O3', 'body')          # eye turret
        span(-0.055, -0.015, 0.09 * sx, 0.096 * sx, 0.11, 0.14, 'IR', 'body')
        span(-0.05, -0.02, 0.096 * sx, 0.1 * sx, 0.12, 0.13, 'EY', 'body')
        span(-0.05, -0.042, 0.1 * sx, 0.102 * sx, 0.13, 0.136, 'WH', 'body')
    span(-0.09, -0.08, -0.03, 0.03, 0.05, 0.08, 'O4', 'body')                       # siphon
    # arms: 3 tapering segments per arm; root segment on a{i}, outer + curled tip on t{i}
    for i, a in enumerate(ANG):
        limb(P(a, R0, 0.06), P(a, R1, 0.03), 0.05, 0.035, 'O2', f'a{i}', 0.01)
        limb(P(a, R1, 0.03), P(a, R2, 0.04), 0.036, 0.026, 'O1', f't{i}', 0.01)
        limb(P(a, R2, 0.04), P(a, R3, 0.09), 0.024, 0.02, 'O3', f't{i}', 0.008)
        limb(P(a, R3 - 0.01, 0.09), P(a, R3 - 0.04, 0.12), 0.016, 0.014, 'O3', f't{i}', 0.006)
    span(-0.06, 0.06, -0.06, 0.06, 0.035, 0.045, 'SR', 'body')                     # web / mouth disc underside
    span(-0.015, 0.015, -0.015, 0.015, 0.03, 0.035, 'O4', 'body')
    # detail level C: suckers along every arm (underside + outer face of the curl), skin bumps and dark mottling on the
    # mantle (top, sides, back), papillae over the eyes, web between arm roots, pale arm edges
    for i, a in enumerate(ANG):
        R = frame(P(a, R0, 0.0), P(a, R3, 0.0))
        for j in range(6):
            r = 0.08 + j * 0.04
            z = 0.06 - 0.03 * (r - R0) / (R1 - R0) if r < R1 else 0.03 + 0.01 * (r - R1) / (R2 - R1) if r < R2 else 0.05
            w = 0.05 if r < R1 else 0.036
            b = f'a{i}' if r < R1 else f't{i}'
            box(P(a, r, z - (0.035 if r < R1 else 0.026) / 2 - 0.004), (0.016, 0.016, 0.008), 'SK', b, R=R)
        box(P(a, R3 + 0.006, 0.08), (0.012, 0.012, 0.012), 'SK', f't{i}', R=R)
        box(P(a, R3 - 0.025, 0.125), (0.012, 0.012, 0.01), 'SK', f't{i}', R=R)
        box(P(a, (R0 + R1) / 2, 0.06), (0.05, 0.012, 0.01), 'O4', f'a{i}', R=R)
    for y, x, z in ((0.05, 0.04, 0.30), (0.11, -0.03, 0.30), (0.15, 0.03, 0.30), (0.08, 0.0, 0.30)):
        span(y, y + 0.02, x - 0.01, x + 0.01, z, z + 0.008, 'O2', 'mantle')
    for sx in (1, -1):
        for y, z in ((0.05, 0.19), (0.1, 0.21), (0.13, 0.17)):
            span(y, y + 0.025, 0.095 * sx, 0.1 * sx, z, z + 0.025, 'O4', 'mantle')
        span(-0.05, -0.02, 0.075 * sx, 0.085 * sx, 0.15, 0.165, 'PP', 'body')
    span(0.23, 0.235, -0.04, 0.04, 0.18, 0.22, 'O4', 'mantle')
    span(0.06, 0.14, -0.045, 0.045, 0.30, 0.305, 'O2', 'mantle')


def curl(i, alpha):   # tip-lift about the arm's horizontal normal (alpha < 0 lifts)
    a = ANG[i]
    return (alpha * -S(a), alpha * C(a), 0)


def idle(f):   # arms wave in a ripple round the body, mantle breathes
    ph = TAU * f / 48
    r = {'mantle': (4 * S(ph * 2), 0, 0), 'body': (0, 0, 3 * S(ph)), 'root_loc': (0, 0, 0.006 * S(ph * 2))}
    for i in range(N):
        r[f'a{i}'] = curl(i, -8 - 8 * S(ph + i * 0.8))
        r[f't{i}'] = curl(i, -15 - 18 * S(ph + i * 0.8 - 0.9))
    return r


def hide(f):   # shrinks into its hole: arms roll up tight over the body, then slowly unfurl
    c = EASE(min(f / 6, 1)) if f < 30 else 1 - EASE(min((f - 30) / 18, 1))
    r = idle(f)
    for i in range(N):
        r[f'a{i}'] = tuple(v * (1 - c) for v in r[f'a{i}'])
        r[f'a{i}'] = tuple(x + y for x, y in zip(r[f'a{i}'], curl(i, -45 * c)))
        r[f't{i}'] = tuple(x + y for x, y in zip(tuple(v * (1 - c) for v in r[f't{i}']), curl(i, -80 * c)))
    r['root_loc'] = (0, 0, -0.03 * c)
    r['mantle'] = (-10 * c, 0, 0)
    return r


CLIPS = {'Idle': (48, idle), 'Hide': (48, hide)}

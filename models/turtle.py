# เต่าตนุ (Chelonia mydas, green turtle) — ref: r2-6-bigsea.jpeg (row 4) · olive shell with brown/gold scutes, green scaly head + flippers
import math
S, TAU = math.sin, math.tau
EASE = lambda u: (lambda v: v * v * (3 - 2 * v))(min(max(u, 0.0), 1.0))

NAME = 'Turtle'
STUDS = 6.5  # x2 game scale (sea life): real 1.0 m -> 6 x 1.0 / 0.92 modelled (beak to shell tip)
PALETTE = dict(G1='8aa040', G2='6e8430', G3='a8bc5c', SC='7a5226', SG='c89a3a', SE='5e6e2a', PL='d8cc8a', SK='5a6a24',
               EY='1c1a22', WH='f4efe6', BK='4a4a30')
GLOW = set()
# shell layers: (z0, z1, half length, half width, key)
LAY = [(0.10, 0.14, 0.27, 0.22, 'PL'), (0.14, 0.20, 0.31, 0.26, 'SE'), (0.20, 0.25, 0.28, 0.23, 'G2'), (0.25, 0.29, 0.23, 0.18, 'G1'),
       (0.29, 0.32, 0.16, 0.11, 'G1')]
FL = {'L': ((0.2, -0.17, 0.175), (0.34, -0.11, 0.165), (0.47, 0.07, 0.15)), 'R': ((-0.2, -0.17, 0.175), (-0.34, -0.11, 0.165), (-0.47, 0.07, 0.15))}
RL = {'L': ((0.16, 0.22, 0.16), (0.30, 0.34, 0.15)), 'R': ((-0.16, 0.22, 0.16), (-0.30, 0.34, 0.15))}
BONES = [('root', (0, 0, 0), (0, 0, 0.1), None), ('body', (0, 0.1, 0.2), (0, -0.1, 0.2), 'root'),
         ('head', (0, -0.29, 0.2), (0, -0.46, 0.22), 'body')]
for s in 'LR':
    a, b, c = FL[s]
    BONES += [(f'fl.{s}', a, b, 'body'), (f'fl2.{s}', b, c, f'fl.{s}'), (f'rl.{s}', RL[s][0], RL[s][1], 'body')]
PREVIEW = dict(target=(0, 0, 0.2), ortho=1.4, pitch=30, shots=[('Breathe', 20)], loop='Idle')


def build(K):
    span, limb = K.span, K.limb
    for z0, z1, hy, hx, k in LAY:
        span(-hy, hy, -hx, hx, z0, z1, k, 'body')
    # scutes: raised brown plates with gold rims on the top two layers and round the ring below
    for cy in (-0.1, 0.0, 0.1):
        span(cy - 0.045, cy + 0.045, -0.045, 0.045, 0.32, 0.327, 'SG', 'body')
        span(cy - 0.035, cy + 0.035, -0.035, 0.035, 0.327, 0.332, 'SC', 'body')
    for sx in (1, -1):
        for cy in (-0.13, 0.0, 0.13):
            a, b = sorted((0.115 * sx, 0.175 * sx))
            span(cy - 0.045, cy + 0.045, a, b, 0.29, 0.296, 'SG', 'body')
            a, b = sorted((0.125 * sx, 0.165 * sx))
            span(cy - 0.035, cy + 0.035, a, b, 0.296, 0.3, 'SC', 'body')
        for cy in (-0.2, -0.07, 0.07, 0.2):
            a, b = sorted((0.185 * sx, 0.225 * sx))
            span(cy - 0.04, cy + 0.04, a, b, 0.25, 0.255, 'SC', 'body')
        for cy in (-0.26, -0.15, -0.04, 0.07, 0.18, 0.27):                     # marginal scute ticks round the rim
            a, b = sorted((0.26 * sx, 0.266 * sx))
            span(cy - 0.02, cy + 0.02, a, b, 0.155, 0.185, 'SG', 'body')
    span(-0.31, -0.305, -0.08, 0.08, 0.155, 0.185, 'SG', 'body')
    span(0.31, 0.32, -0.06, 0.06, 0.12, 0.17, 'SE', 'body')                     # shell tail point
    span(0.27, 0.33, -0.025, 0.025, 0.1, 0.13, 'G2', 'body')                    # little tail
    # head + neck: scaly plates, beak, eyes
    span(-0.36, -0.29, -0.06, 0.06, 0.15, 0.23, 'G2', 'head')
    span(-0.47, -0.36, -0.085, 0.085, 0.13, 0.265, 'G1', 'head')
    span(-0.49, -0.47, -0.06, 0.06, 0.14, 0.235, 'G1', 'head')
    span(-0.495, -0.49, -0.045, 0.045, 0.15, 0.168, 'BK', 'head')               # beak edge
    span(-0.46, -0.37, -0.06, 0.06, 0.265, 0.271, 'SK', 'head')                # top scale plates
    span(-0.43, -0.39, -0.03, 0.03, 0.256, 0.26, 'G3', 'head')
    for sx in (1, -1):
        a, b = sorted((0.085 * sx, 0.092 * sx))
        span(-0.445, -0.42, a, b, 0.205, 0.23, 'EY', 'head')
        a2, b2 = sorted((0.092 * sx, 0.094 * sx))
        span(-0.442, -0.435, a2, b2, 0.219, 0.226, 'WH', 'head')
        span(-0.395, -0.37, a, b, 0.17, 0.2, 'SK', 'head')                    # cheek scale
        span(-0.47, -0.45, a, b, 0.15, 0.162, 'SK', 'head')                    # mouth corner
    # flippers: long front paddles (2 bones), short rear paddles, darker trailing edge + scale spots
    for s in 'LR':
        a, b, c = FL[s]
        limb(a, b, 0.13, 0.035, 'G1', f'fl.{s}', 0.03)
        limb(b, c, 0.11, 0.026, 'G1', f'fl2.{s}', 0.02)
        limb(b, c, 0.06, 0.03, 'G3', f'fl2.{s}', -0.1)
        limb(b, c, 0.04, 0.03, 'SK', f'fl2.{s}', -0.06)
        limb(RL[s][0], RL[s][1], 0.1, 0.028, 'G1', f'rl.{s}', 0.02)
        limb(RL[s][0], RL[s][1], 0.04, 0.032, 'SK', f'rl.{s}', -0.04)


def stroke(f, L, amp):   # front flippers sweep down + back together (sea turtles fly, they do not paddle), rears steer
    ph = TAU * f / L
    k = S(ph)
    return {'fl.L': (0, -22 * amp * k, 10 * amp * S(ph - 1.2)), 'fl.R': (0, 22 * amp * k, -10 * amp * S(ph - 1.2)),
            'fl2.L': (0, -14 * amp * S(ph - 0.6), 0), 'fl2.R': (0, 14 * amp * S(ph - 0.6), 0),
            'rl.L': (0, -6 * S(ph * 0.5), 8 * S(ph * 0.5)), 'rl.R': (0, 6 * S(ph * 0.5), -8 * S(ph * 0.5)),
            'body': (2 * amp * S(ph + 1.6), 0, 0), 'head': (3 * S(ph * 0.5), 0, 4 * S(ph * 0.5)),
            'root_loc': (0, 0, 0.02 * amp * S(ph + 1.6))}


def idle(f):   # glides between slow strokes, then dips its head to graze the seagrass
    r = stroke(f, 64, 0.8)
    g = EASE((f - 34) / 6) * (1 - EASE((f - 56) / 6))
    r['head'] = (r['head'][0] + 18 * g + 4 * g * S(TAU * f / 8), 0, r['head'][2])
    r['body'] = (r['body'][0] + 6 * g, 0, 0)
    return r


def breathe(f):   # strong strokes, climbs and tips its head up to breathe, then sinks back
    r = stroke(f, 24, 1.3)
    up = EASE(f / 24) * (1 - EASE((f - 48) / 22))
    r['body'] = (r['body'][0] - 16 * up, 0, 0)
    r['head'] = (r['head'][0] - 14 * up, 0, r['head'][2])
    r['root_loc'] = (0, 0, r['root_loc'][2] + 0.25 * up)
    return r


CLIPS = {'Idle': (64, idle), 'Breathe': (72, breathe)}

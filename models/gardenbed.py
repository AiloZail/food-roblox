# แปลงผัก (raised garden bed) — ref: F-garden.jpeg bottom-left · light wood planks, corner posts with caps, dark studded soil
# Animated so it is never dead still: a little earthworm pokes out of the soil and wriggles back in.
import sys, math
sys.path.insert(0, 'D:/Roblox/food/models')
import gardenkit as G

NAME = 'GardenBed'
STUDS = 5.4  # x1.5 game scale (furniture): real 1.2 m -> 4.5 x 1.2 / 1.0 modelled
PALETTE = dict(W1='d8b47a', W2='c49a5e', W3='e8cc98', WG='a87e48', PC='f0d8a8', SO='5a3a22', S2='4a2e1a', S3='6e4a2c', WM='e89aa0',
               W5='c87880')
GLOW = set()
BONES = [('root', (0, 0, 0), (0, 0, 0.1), None), ('bed', (0, 0, 0), (0, 0, 0.3), 'root'),
         ('worm', (0.18, -0.12, 0.2), (0.18, -0.12, 0.3), 'bed'), ('worm2', (0.18, -0.12, 0.26), (0.18, -0.12, 0.33), 'worm')]
PREVIEW = dict(target=(0, 0, 0.15), ortho=1.4, pitch=32, shots=[('Wiggle', 12)], loop='Idle')
H = 0.28


def build(K):
    span = K.span
    # soil block with stud bumps (the bed's stud texture does the rest)
    span(-0.44, 0.44, -0.44, 0.44, 0.02, 0.22, 'SO', 'bed')
    for i in range(6):
        for j in range(6):
            x, y = -0.33 + i * 0.132, -0.33 + j * 0.132
            k = 'S3' if (i * 5 + j * 3) % 7 == 0 else 'S2'
            span(y - 0.025, y + 0.025, x - 0.025, x + 0.025, 0.22, 0.236, k, 'bed')
    # four walls of two stacked planks each, groove between, grain lines on the outer face
    for side in range(4):
        for row, (z0, z1, k) in enumerate(((0.0, 0.135, 'W1'), (0.14, H, 'W3'))):
            if side < 2:   # front / back walls run along X
                y = -0.5 if side == 0 else 0.44
                span(y, y + 0.06, -0.44, 0.44, z0, z1, k, 'bed')
                gy = y - 0.004 if side == 0 else y + 0.06
                for g, (gx0, gx1) in enumerate(((-0.4, -0.12), (-0.02, 0.3), (-0.3, 0.05), (0.12, 0.4))):
                    if g // 2 == row:
                        gz = z0 + (0.04 if g % 2 else 0.085)
                        span(gy, gy + 0.004, gx0, gx1, gz, gz + 0.01, 'WG', 'bed')
            else:          # left / right walls run along Y
                x = -0.5 if side == 2 else 0.44
                span(-0.44, 0.44, x, x + 0.06, z0, z1, k, 'bed')
                gx = x - 0.004 if side == 2 else x + 0.06
                for g, (gy0, gy1) in enumerate(((-0.38, -0.05), (0.05, 0.36), (-0.25, 0.1), (0.18, 0.4))):
                    if g // 2 == row:
                        gz = z0 + (0.045 if g % 2 else 0.09)
                        span(gy0, gy1, gx, gx + 0.004, gz, gz + 0.01, 'WG', 'bed')
        # groove between the planks
    span(-0.505, -0.5, -0.44, 0.44, 0.135, 0.14, 'WG', 'bed')
    span(0.5, 0.505, -0.44, 0.44, 0.135, 0.14, 'WG', 'bed')
    span(-0.44, 0.44, -0.505, -0.5, 0.135, 0.14, 'WG', 'bed')
    span(-0.44, 0.44, 0.5, 0.505, 0.135, 0.14, 'WG', 'bed')
    # corner posts + caps
    for sx in (-1, 1):
        for sy in (-1, 1):
            x0, y0 = (0.44 if sx > 0 else -0.56), (0.44 if sy > 0 else -0.56)
            span(y0, y0 + 0.12, x0, x0 + 0.12, 0.0, 0.33, 'W2', 'bed')
            span(y0 + 0.02, y0 + 0.1, x0 + 0.02, x0 + 0.1, 0.33, 0.35, 'PC', 'bed')
    # earthworm: two segments that rise out of the soil
    span(-0.135, -0.105, 0.165, 0.195, 0.2, 0.26, 'WM', 'worm')
    span(-0.13, -0.11, 0.17, 0.19, 0.255, 0.258, 'W5', 'worm')
    span(-0.133, -0.107, 0.167, 0.193, 0.26, 0.31, 'WM', 'worm2')
    span(-0.128, -0.112, 0.172, 0.188, 0.31, 0.318, 'W5', 'worm2')


def worm(f, L, up, wig):
    ph = G.TAU * f / L
    return {'worm': (wig * G.S(ph * 3), wig * 0.6 * G.S(ph * 2 + 1), 0), 'worm2': (wig * 1.5 * G.S(ph * 3 - 0.8), 0, 0),
            'bed': (0, 0, 0)}


def idle(f):   # worm peeks out, looks around, sinks back; the bed itself creaks a hair
    out = G.EASE((f - 10) / 8) * (1 - G.EASE((f - 50) / 8))
    r = worm(f, 32, out, 10 * out)
    r['root_loc'] = (0, 0, 0)
    r['bed'] = (0.3 * G.S(G.TAU * f / 72), 0, 0)
    r['worm'] = (r['worm'][0] - 60 * (1 - out), r['worm'][1], 0)   # tipped flat into the soil when hidden
    return r


def wiggle(f):   # poked: worm shoots up and wriggles hard, then dives
    out = G.EASE(f / 4) * (1 - G.EASE((f - 26) / 6))
    r = worm(f, 12, out, 18 * out)
    r['bed'] = (0, 0, 0)
    r['worm'] = (r['worm'][0] - 60 * (1 - out), r['worm'][1], 0)
    return r


CLIPS = {'Idle': (72, idle), 'Wiggle': (36, wiggle)}

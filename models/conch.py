# หอยชักตีน (Laevistrombus canarium, dog conch) — ref: design/refs/sea/models/r2-1-lagoon.jpeg (row 2) · cream shell, brown blotches, flared lip, eye stalks
import math
S, TAU = math.sin, math.tau
EASE = lambda u: u * u * (3 - 2 * u)

NAME = 'Conch'
STUDS = 2.6  # x4 like the counter bell (real 0.09 m would be 0.5 stud at x2): 12 x 0.09 / 0.42 modelled
PALETTE = dict(C1='e8d4aa', C2='f2e6c8', C3='cdb488', BR='a8663a', BD='7c4626', LP='f6eedc', AP='c98a5a', AD='8a5232',
               FT='d6b88a', FS='9a6a40', OP='6e4424', EY='141418', IR='e6c870', WH='f8f6f0', ST='c8aa7c')
GLOW = set()
BONES = [('root', (0, 0, 0), (0, 0, 0.1), None),
         ('shell', (0, 0.04, 0.03), (0, 0.04, 0.2), 'root'),
         ('foot', (0, 0.02, 0.02), (0, -0.2, 0.02), 'root'),
         ('eye.L', (0.03, -0.18, 0.04), (0.05, -0.24, 0.13), 'shell'),
         ('eye.R', (-0.03, -0.18, 0.04), (-0.05, -0.24, 0.13), 'shell')]
WHORL = [(0.14, 0.20, 0.022, 0.10, 0.14), (0.08, 0.14, 0.045, 0.07, 0.17), (0.02, 0.08, 0.07, 0.05, 0.19),
         (-0.12, 0.02, 0.10, 0.03, 0.22), (-0.18, -0.12, 0.08, 0.04, 0.18)]
PREVIEW = dict(target=(0, 0, 0.1), ortho=0.75, shots=[('Hop', 12)], loop='Idle')


def build(K):
    span, sym = K.span, K.sym
    # shell: stepped spire, apex at the back (+Y), wide body whorl
    for y0, y1, w, z0, z1 in WHORL:
        span(y0, y1, -w, w, z0, z1, 'C1', 'shell')
        span(y0, y1, -w * 0.7, w * 0.7, z1, z1 + 0.012, 'C2', 'shell')
    span(0.20, 0.23, -0.01, 0.01, 0.11, 0.13, 'C3', 'shell')                  # spire tip
    # flared outer lip (right side) + aperture groove
    span(-0.17, 0.0, 0.10, 0.13, 0.035, 0.20, 'LP', 'shell')
    span(-0.15, -0.02, 0.10, 0.104, 0.05, 0.18, 'AP', 'shell')
    span(-0.17, -0.14, 0.10, 0.125, 0.02, 0.035, 'LP', 'shell')                # stromboid notch tab
    # detail level C: brown blotches (top, both sides, back), spiral ridges between whorls, lip edge + aperture shading,
    # growth lines, underside of the shell + columella
    for y, x, z, sz in ((-0.09, 0.03, 0.232, 0.035), (-0.03, -0.05, 0.232, 0.03), (0.04, 0.02, 0.202, 0.025), (0.1, -0.01, 0.182, 0.02)):
        span(y, y + sz, x, x + sz, z, z + 0.004, 'BR', 'shell')
    for sx in (1, -1):
        for y, z in ((-0.10, 0.09), (-0.06, 0.15), (-0.02, 0.06), (0.03, 0.12), (0.09, 0.1), (0.15, 0.115)):
            w = next(w for y0, y1, w, z0, z1 in WHORL if y0 <= y < y1)
            if sx > 0 and y < 0.0:
                continue
            span(y, y + 0.03, w * sx, (w + 0.005) * sx, z, z + 0.035, 'BR', 'shell')
            span(y + 0.008, y + 0.022, (w + 0.005) * sx, (w + 0.008) * sx, z + 0.01, z + 0.025, 'BD', 'shell')
        for y0, y1, w, z0, z1 in WHORL[:4]:
            span(y1 - 0.006, y1, -w - 0.004, w + 0.004, z1 - 0.02, z1 + 0.004, 'C3', 'shell')
    span(-0.17, 0.0, 0.13, 0.134, 0.05, 0.19, 'C2', 'shell')
    for y in (-0.15, -0.11, -0.07, -0.03):
        span(y, y + 0.006, 0.134, 0.137, 0.06, 0.18, 'C3', 'shell')
    span(-0.12, 0.02, -0.06, 0.06, 0.024, 0.03, 'C3', 'shell')                 # shell underside
    span(-0.18, -0.12, -0.03, 0.03, 0.034, 0.04, 'AD', 'shell')
    span(0.2, 0.204, -0.008, 0.008, 0.112, 0.128, 'BD', 'shell')
    # foot (bone): soft speckled sole, sickle operculum at its back end, snout
    span(-0.24, 0.02, -0.055, 0.055, 0.0, 0.03, 'FT', 'foot')
    span(-0.30, -0.24, -0.016, 0.016, 0.004, 0.024, 'FT', 'foot')
    span(-0.302, -0.296, -0.008, 0.008, 0.008, 0.018, 'FS', 'foot')
    span(0.02, 0.07, -0.012, 0.012, 0.004, 0.022, 'OP', 'foot')
    span(0.07, 0.09, -0.008, 0.008, 0.002, 0.012, 'OP', 'foot')
    for y in (-0.22, -0.17, -0.12, -0.07, -0.02):
        for sx in (1, -1):
            span(y, y + 0.014, 0.055 * sx, 0.059 * sx, 0.008, 0.02, 'FS', 'foot')
        span(y + 0.02, y + 0.034, -0.02, -0.006, 0.03, 0.034, 'FS', 'foot')
        span(y, y + 0.014, 0.01, 0.024, -0.004, 0.0, 'FS', 'foot')
    # eye stalks: thin stalk, eye ball on the tip (ringed, dark pupil, shine)
    for sx, s in ((1, 'L'), (-1, 'R')):
        b = f'eye.{s}'
        span(-0.205, -0.185, 0.025 * sx, 0.04 * sx, 0.03, 0.10, 'ST', b)
        span(-0.235, -0.205, 0.022 * sx, 0.043 * sx, 0.095, 0.115, 'ST', b)
        span(-0.26, -0.22, 0.015 * sx, 0.05 * sx, 0.11, 0.15, 'IR', b)
        span(-0.264, -0.244, 0.02 * sx, 0.045 * sx, 0.12, 0.145, 'EY', b)
        span(-0.268, -0.264, 0.03 * sx, 0.038 * sx, 0.135, 0.142, 'WH', b)


def idle(f):   # eyes look around on their stalks, foot breathes
    ph = TAU * f / 48
    return {'eye.L': (10 * S(ph), 0, 14 * S(ph * 0.5)), 'eye.R': (10 * S(ph + 1.4), 0, -14 * S(ph * 0.5 + 0.8)),
            'shell': (1.5 * S(ph), 0, 0), 'foot': (0, 0, 0)}


def hop(f):   # the "chak-tin" leap: operculum digs in, shell rocks back, whole snail vaults forward and lands
    t = min(f / 22, 1)
    arc = S(math.pi * t) if f < 22 else 0
    crouch = EASE(min(f / 6, 1)) * (1 - EASE(min(max(f - 6, 0) / 4, 1)))
    fwd = -0.16 * EASE(t)
    if f > 30:
        fwd *= 1 - EASE(min((f - 30) / 18, 1))     # creep back to the start so the loop sits still
    return {'shell': (-12 * crouch + 10 * arc, 0, 0), 'foot': (25 * crouch - 15 * arc, 0, 0),
            'eye.L': (-20 * arc, 0, 0), 'eye.R': (-20 * arc, 0, 0), 'root_loc': (0, fwd, 0.08 * arc)}


CLIPS = {'Idle': (48, idle), 'Hop': (48, hop)}

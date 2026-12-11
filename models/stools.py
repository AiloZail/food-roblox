# เก้าอี้พลาสติก (หน้าร้าน) — ref: design/refs/equipment/C-shopfront.jpeg (item 3): a stack of three red and two yellow
# plastic street-food stools, splayed legs with window cut-outs, studded square seat. Each stool 0.45 m tall, stacked 0.07 m apart.
import math
TAU = math.tau
EASE = lambda u: u * u * (3 - 2 * u)

NAME = 'Stools'
STUDS = 4.5  # x1.5 game scale for big equipment (user 2026-12-10 picked B); real-scale value was 3.0:~3 studs per real metre (user: "ให้เทียบกับขนาดของตัวในเกมนะ")
PALETTE = dict(R1='e0463a', R2='c23328', R3='9c271f', Y1='f5cf36', Y2='dcb21f', Y3='b98f12', HO='5a1a14', HY='8a6a0c')
GLOW = set()
SH, STEP = 0.45, 0.07
STACKS = (('R', -0.21, 3), ('Y', 0.21, 2))
BONES = [('root', (0, 0, 0), (0, 0, 0.3), None),
         ('topR', (-0.21 - 0.17, 0, SH + STEP * 2 - 0.05), (-0.21 - 0.17, 0.1, SH + STEP * 2 - 0.05), 'root'),
         ('topY', (0.21 + 0.17, 0, SH + STEP - 0.05), (0.21 + 0.17, 0.1, SH + STEP - 0.05), 'root')]
PREVIEW = dict(target=(0, 0, 0.3), ortho=1.3, shots=[('Wobble', 18)], loop='Wobble')


def stool(span, cx, z, c, bone):
    k1, k2, k3 = c + '1', c + '2', c + '3'
    top = z + SH
    span(-0.15, 0.15, cx - 0.15, cx + 0.15, top - 0.03, top, k1, bone)                 # seat
    for y0, y1, x0, x1 in ((-0.15, -0.13, -0.15, 0.15), (0.13, 0.15, -0.15, 0.15), (-0.13, 0.13, -0.15, -0.13), (-0.13, 0.13, 0.13, 0.15)):
        span(y0, y1, cx + x0, cx + x1, top - 0.08, top - 0.03, k2, bone)               # apron
    # legs splay out in 3 steps; a band ties them at mid height
    for i, (w, z0, z1) in enumerate(((0.15, SH - 0.20, SH - 0.08), (0.165, SH - 0.33, SH - 0.20), (0.18, 0.0, SH - 0.33))):
        for sx in (1, -1):
            for sy in (1, -1):
                span(sy * w - 0.03, sy * w + 0.03 if sy > 0 else sy * w + 0.03, cx + sx * w - 0.03, cx + sx * w + 0.03, z + z0, z + z1, k2 if i < 2 else k3, bone)
    for y0, y1, x0, x1 in ((-0.18, -0.15, -0.165, 0.165), (0.15, 0.18, -0.165, 0.165), (-0.15, 0.15, -0.18, -0.15), (-0.15, 0.15, 0.15, 0.18)):
        span(y0, y1, cx + x0, cx + x1, z + SH - 0.27, z + SH - 0.24, k2, bone)          # mid band
        span(y0, y1, cx + x0, cx + x1, z + 0.0, z + 0.03, k3, bone)                     # foot ring


def build(K):
    for c, cx, n in STACKS:
        for i in range(n):
            stool(K.span, cx, i * STEP, c, ('top' + c) if i == n - 1 else 'root')
    # detail level C (user pick 2026-12-10): every side gets something to look at
    span = K.span
    for c, cx, n in STACKS:
        top = (n - 1) * STEP + SH
        bone = 'top' + c
        span(-0.02, 0.02, cx - 0.02, cx + 0.02, top, top + 0.003, 'HO' if c == 'R' else 'HY', bone)   # drain hole
        for sx in (1, -1):
            for sy in (1, -1):
                span(sy * 0.12 - 0.01, sy * 0.12 + 0.01, cx + sx * 0.12 - 0.01, cx + sx * 0.12 + 0.01, top, top + 0.006, c + '2', bone)   # grip nubs
        for sy in (1, -1):
            y0, y1 = sorted((sy * 0.18, sy * 0.183))
            for i in range(3):
                z = 0.05 + i * 0.03
                span(y0, y1, cx - 0.15, cx + 0.15, z, z + 0.012, c + '3', 'root')   # moulded ribs on the bottom stool


def wobble(f):   # the top stool of each stack rocks on one edge and settles; yellow follows red
    def rock(t):
        if t < 0 or t > 40: return 0
        return 9 * math.exp(-t / 12) * math.sin(TAU * t / 16)
    return {'topR': (0, rock(f), 0), 'topY': (0, -rock(f - 30), 0)}


CLIPS = {'Wobble': (90, wobble)}

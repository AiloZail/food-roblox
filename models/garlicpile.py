# กระเทียม 2 หัว + กลีบ (the garlic beside the mortar, never runs out) — ref: design/refs/food/states-1-chili-garlic.jpg row 2
# col 1: cream bulbs with purple-streaked wedges and a short stalk, a few loose cloves. Units are studs.
import math, os, sys
NAME = 'GarlicPile'
STUDS = 1.0
PALETTE = dict(G1='f1e8d6', G2='dccbb8', GP='b89ab4', GS='d8c49a', CL='ecd2a8', CP='c99a86')
GLOW = set()
CLOVES = [(0.34, -0.2, 0.5), (0.1, -0.34, 2.4), (-0.3, -0.26, 1.2)]
BONES = [('root', (0, 0, 0), (0, 0, 0.1), None), ('bulbs', (0, 0, 0), (0, 0, 0.1), 'root')] + [
    (f'clove{i + 1}', (x, y, 0), (x, y, 0.1), 'root') for i, (x, y, _) in enumerate(CLOVES)]
PREVIEW = dict(target=(0, 0, 0.2), ortho=1.4, pitch=32, shots=[], loop='Idle')


def bulb(K, x, y, r, b):
    n = 8
    for i in range(n):
        a = math.tau * i / n
        for z0, z1, f in ((0.0, 0.25, 0.8), (0.22, 0.7, 1.0), (0.66, 0.95, 0.72), (0.9, 1.1, 0.4)):
            k = ('G1', 'G2')[i % 2] if z0 != 0.22 else ('G1', 'GP')[i % 4 == 1]
            K.box((x + r * f * 0.55 * math.cos(a), y + r * f * 0.55 * math.sin(a), (z0 + z1) / 2 * r * 1.3),
                  (r * f * 0.8, 2 * math.tan(math.pi / n) * r * f * 0.95, (z1 - z0) * r * 1.3), k, b, (0, 0, math.degrees(a)))
    K.box((x, y, r * 1.6), (r * 0.3, r * 0.3, r * 0.5), 'GS', b)
    K.box((x, y, r * 1.86), (r * 0.38, r * 0.38, r * 0.1), 'G2', b)


def build(K):
    bulb(K, -0.16, 0.06, 0.24, 'bulbs')
    bulb(K, 0.2, 0.2, 0.2, 'bulbs')
    for i, (x, y, a) in enumerate(CLOVES):
        b, d = f'clove{i + 1}', math.degrees(a)
        c, s = math.cos(a), math.sin(a)
        for u, w, h in ((-0.1, 0.07, 0.07), (-0.03, 0.12, 0.12), (0.05, 0.11, 0.11), (0.12, 0.06, 0.06)):
            K.box((x + u * c, y + u * s, h / 2), (0.085, w, h), 'CP' if u == 0.12 else 'CL', b, (0, 0, d))


CLIPS = {'Idle': (12, lambda f: {})}

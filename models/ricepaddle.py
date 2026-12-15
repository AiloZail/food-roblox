# ทัพพีคดข้าว — ref: design/refs/food/basil-squid-items.webp 7: white plastic, wide rounded blade covered in bumps, short
# handle with a hole near its end. Units are studs; lies flat, blade to the front (-Y), root at the middle of the blade.
import math
NAME = 'RicePaddle'
STUDS = 1.0
PALETTE = dict(P1='f6f7f8', P2='dfe3e8', P3='ffffff', P4='c2c8d0', RC='fbf7ea', R2='ece4cc')
GLOW = set()
BONES = [('root', (0, 0, 0), (0, 0, 0.1), None), ('paddle', (0, 0, 0), (0, 0, 0.1), 'root'), ('scoop', (0, 0, 0.06), (0, 0, 0.2), 'paddle')]
PREVIEW = dict(target=(0, 0.35, 0.05), ortho=2.0, pitch=50, shots=[], loop='Idle')
V = 0.07


def build(K):
    for j in range(-6, 6):
        y = (j + 0.5) * V
        w = 0.3 * math.sqrt(max(1 - (y / 0.42) ** 2, 0)) if abs(y) < 0.42 else 0
        if y > 0.1:
            w = max(w, 0.09)
        if w > 0.03:
            K.span(y - V / 2, y + V / 2, -w, w, 0.0, 0.05, 'P1', 'paddle')
    for i in range(-3, 4):
        for j in range(-4, 3):
            x, y = i * 0.085, j * 0.1
            if (x / 0.26) ** 2 + (y / 0.38) ** 2 < 1:
                K.span(y - 0.018, y + 0.018, x - 0.018, x + 0.018, 0.04, 0.078, 'P2', 'paddle')
    K.span(0.38, 1.1, -0.075, 0.075, 0.0, 0.07, 'P1', 'paddle')
    K.span(0.4, 0.98, -0.03, 0.03, 0.06, 0.1, 'P2', 'paddle')
    K.span(1.1, 1.22, -0.1, 0.1, 0.0, 0.08, 'P1', 'paddle')
    K.span(1.02, 1.1, -0.04, 0.04, 0.06, 0.1, 'P4', 'paddle')
    for i, (r, z0, z1) in enumerate(((0.25, 0.05, 0.14), (0.2, 0.13, 0.22), (0.12, 0.21, 0.28))):   # a scoop of rice on the blade
        K.span(-r * 1.15, r * 1.15, -r * 0.8, r * 0.8, z0, z1, 'RC' if i % 2 == 0 else 'R2', 'scoop')
        K.span(-r * 0.8, r * 0.8, -r, r, z0, z1, 'RC' if i % 2 == 0 else 'R2', 'scoop')


CLIPS = {'Idle': (12, lambda f: {})}

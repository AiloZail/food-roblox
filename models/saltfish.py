# ปลาเผาเกลือ (salt-crusted grilled fish) — ref: G-dishes.jpeg col 2 · rectangular plate, banana leaf, whole fish in a white
# salt crust with char marks, grey-gold head, brown tail and fins
import sys, math
sys.path.insert(0, 'D:/Roblox/food/models')
import foodkit as F

NAME = 'SaltFish'
STUDS = 3.4  # x2 game scale (hand-held dish): real 0.4 m plate -> 6 x 0.4 / 0.7 modelled
PALETTE = dict(PL='e6ecf2', PS='c8d0d8', PR='d6dee6', PB='4a7ac8', BL='3a9a3a', B2='2e8030', BV='6cc054', SW='f6f6f2', S2='e2e2dc', CH='3a3430',
               HD='a8a48a', H2='c8b070', EY='1c1a22', IR='e8c040', WH='f4efe6', TF='8a6a4a', T2='6a4a30', MO='5a4a3a')
GLOW = set()
BONES = [('root', (0, 0, 0), (0, 0, 0.05), None), ('plate', (0, 0, 0), (0, 0, 0.05), 'root'),
         ('fish', (0, -0.2, 0.06), (0, 0.2, 0.06), 'plate'), ('tail', (0, 0.22, 0.07), (0, 0.32, 0.07), 'fish')]
PREVIEW = dict(target=(0, 0, 0.04), ortho=0.85, pitch=40, yaw=-60, shots=[('Serve', 10)], loop='Idle')


def build(K):
    span = K.span
    # rectangular plate with stepped rim
    span(-0.3, 0.3, -0.16, 0.16, 0.0, 0.012, 'PS', 'plate')
    span(-0.36, 0.36, -0.22, 0.22, 0.012, 0.03, 'PL', 'plate')
    for (y0, y1, x0, x1) in ((-0.36, -0.33, -0.22, 0.22), (0.33, 0.36, -0.22, 0.22), (-0.33, 0.33, -0.22, -0.19), (-0.33, 0.33, 0.19, 0.22)):
        span(y0, y1, x0, x1, 0.03, 0.044, 'PR', 'plate')
    # banana leaf with lighter vein stripes
    span(-0.32, 0.32, -0.17, 0.17, 0.03, 0.036, 'BL', 'plate')
    span(-0.32, 0.32, -0.01, 0.01, 0.036, 0.039, 'BV', 'plate')
    for i in range(9):
        y = -0.28 + i * 0.07
        span(y, y + 0.008, -0.16, -0.02, 0.036, 0.038, 'B2', 'plate')
        span(y + 0.02, y + 0.028, 0.02, 0.16, 0.036, 0.038, 'B2', 'plate')
    # fish lying on its side (head at -Y): crust body built in layers, belly lower and wider
    prof = [(-0.2, 0.05), (-0.15, 0.08), (-0.08, 0.1), (0.0, 0.105), (0.08, 0.095), (0.15, 0.07), (0.2, 0.045), (0.24, 0.03)]
    z = 0.039
    for (ya, wa), (yb, wb) in zip(prof, prof[1:]):
        w = (wa + wb) / 2
        span(ya, yb, -w, w, z, z + 0.03, 'S2', 'fish')
        span(ya, yb, -w * 0.8, w * 0.8, z + 0.03, z + 0.055, 'SW', 'fish')
        span(ya + 0.005, yb - 0.005, -w * 0.5, w * 0.5, z + 0.055, z + 0.07, 'SW', 'fish')
    for y in (-0.1, -0.03, 0.04, 0.11):   # char stripes across the crust
        w = 0.08 if abs(y) < 0.1 else 0.06
        span(y, y + 0.018, -w * 0.7, w * 0.7, z + 0.055, z + 0.074, 'CH', 'fish')
        span(y + 0.002, y + 0.016, w * 0.78, w * 0.86, z + 0.03, z + 0.05, 'CH', 'fish')
    for j, (dy, dx) in enumerate(((-0.06, 0.03), (0.0, -0.04), (0.08, 0.02), (0.14, -0.01))):   # salt crumbs
        span(dy, dy + 0.012, dx, dx + 0.012, z + 0.07, z + 0.078, 'S2', 'fish')
    # head: grey-gold, gill line, eye, open mouth
    span(-0.3, -0.2, -0.065, 0.065, z, z + 0.05, 'HD', 'fish')
    span(-0.29, -0.21, -0.05, 0.05, z + 0.05, z + 0.065, 'H2', 'fish')
    span(-0.21, -0.2, -0.07, 0.07, z + 0.004, z + 0.06, 'T2', 'fish')
    span(-0.31, -0.3, -0.03, 0.03, z + 0.01, z + 0.035, 'MO', 'fish')
    span(-0.27, -0.245, -0.012, 0.013, z + 0.065, z + 0.07, 'IR', 'fish')
    span(-0.264, -0.252, -0.006, 0.007, z + 0.07, z + 0.073, 'EY', 'fish')
    # fins: dorsal along +X edge, pelvic/anal along -X edge, tail fan (own bone, flicks)
    for i in range(5):
        y = -0.14 + i * 0.06
        span(y, y + 0.045, 0.1 if abs(y) < 0.1 else 0.085, 0.13 if abs(y) < 0.1 else 0.11, z + 0.005, z + 0.015, 'TF', 'fish')
    span(-0.12, -0.06, -0.13, -0.1, z + 0.005, z + 0.015, 'TF', 'fish')
    span(0.05, 0.12, -0.12, -0.095, z + 0.005, z + 0.015, 'TF', 'fish')
    span(0.24, 0.27, -0.025, 0.025, z, z + 0.03, 'S2', 'tail')
    for i in range(4):
        y = 0.27 + i * 0.02
        w = 0.035 + 0.018 * i
        span(y, y + 0.02, -w, w, z + 0.002, z + 0.014, 'TF' if i % 2 == 0 else 'T2', 'tail')


CLIPS = {'Idle': (48, lambda f: F.simmer(f, 48, ['fish', 'tail'], 0.6)), 'Serve': (40, lambda f: F.serve(f, ['fish', 'tail']))}

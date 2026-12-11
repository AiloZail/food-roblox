# กุ้งเผา (grilled giant river prawns) — ref: G-dishes.jpeg col 1 · oval white plate, 4 curled orange prawns with char marks
# and blue claws, little bowl of green seafood dipping sauce
import sys, math
sys.path.insert(0, 'D:/Roblox/food/models')
import foodkit as F

NAME = 'GrilledPrawns'
STUDS = 3.4  # x2 game scale (hand-held dish): real 0.32 m plate -> 6 x 0.32 / 0.56 modelled
PALETTE = dict(PL='e6ecf2', PS='c8d0d8', PR='d6dee6', PB='4a7ac8', P1='f07a3a', P2='e05a28', P3='f8a060', CH='3a2418', HD='e86a30', EY='1c1a22',
               WH='f4efe6', BC='3a6ad0', AN='e88a50', BW='f0f0ea', SG='7ac040', SR='e03a2a', SD='4a8a2a')
GLOW = set()
PRAWNS = [(-0.16 + i * 0.09, 0.02 * abs(i - 1.5)) for i in range(4)]
BONES = [('root', (0, 0, 0), (0, 0, 0.05), None), ('plate', (0, 0, 0), (0, 0, 0.05), 'root')]
BONES += [(f'p{i}', (x, y + 0.05, 0.05), (x, y - 0.1, 0.05), 'plate') for i, (x, y) in enumerate(PRAWNS)]
BONES += [('bowl', (0.22, -0.2, 0.05), (0.22, -0.2, 0.1), 'plate')]
PREVIEW = dict(target=(0, 0, 0.04), ortho=0.75, pitch=40, shots=[('Serve', 10)], loop='Idle')


def prawn(K, x, y, b):
    """prawn lying on its side along -Y (head at -Y), tail curling back under at +Y"""
    z = 0.048
    segs = [(-0.13, -0.06, 0.03, 0.028, 'HD'), (-0.06, -0.02, 0.029, 0.026, 'P1'), (-0.02, 0.02, 0.027, 0.025, 'P2'),
            (0.02, 0.055, 0.025, 0.023, 'P1'), (0.055, 0.085, 0.022, 0.021, 'P2')]
    for i, (y0, y1, h, w, k) in enumerate(segs):
        K.span(y + y0, y + y1, x - w, x + w, z, z + 2 * h, k, b)
        if i > 0:   # pale segment band at the front of each tail segment
            K.span(y + y0, y + y0 + 0.006, x - w - 0.003, x + w + 0.003, z + 0.004, z + 2 * h - 0.004, 'P3', b)
        if i in (1, 3):   # char marks from the grill
            K.span(y + y0 + 0.008, y + y0 + 0.022, x - w * 0.6, x + w * 0.3, z + 2 * h, z + 2 * h + 0.004, 'CH', b)
    # curled tail: two pieces turning down and back under the body, tail fan
    K.limb((x, y + 0.085, z + 0.02), (x, y + 0.115, z + 0.005), 0.034, 0.03, 'P1', b, 0.01)
    K.limb((x, y + 0.115, z + 0.005), (x, y + 0.1, z - 0.002), 0.036, 0.012, 'P2', b, 0.012)
    # head details: eye, rostrum, blue claws, antennae, legs
    for sx in (1, -1):
        K.span(y - 0.115, y - 0.1, x + 0.03 * sx - 0.004, x + 0.03 * sx + 0.004, z + 0.04, z + 0.052, 'EY', b)
        K.limb((x + 0.02 * sx, y - 0.1, z + 0.02), (x + 0.045 * sx, y - 0.17, z + 0.015), 0.012, 0.012, 'AN', b, 0.0)
        K.limb((x + 0.045 * sx, y - 0.17, z + 0.015), (x + 0.05 * sx, y - 0.22, z + 0.012), 0.016, 0.014, 'BC', b, 0.0)
        K.limb((x + 0.01 * sx, y - 0.13, z + 0.05), (x + 0.03 * sx, y - 0.27, z + 0.04), 0.005, 0.005, 'AN', b, 0.0)
        for j in range(3):
            K.limb((x + 0.02 * sx, y - 0.05 + j * 0.03, z + 0.005), (x + 0.04 * sx, y - 0.04 + j * 0.03, z - 0.003), 0.006, 0.006, 'AN', b, 0.0)
    K.limb((x, y - 0.13, z + 0.045), (x, y - 0.17, z + 0.05), 0.01, 0.01, 'P1', b, 0.0)


def build(K):
    F.plate(K, 0.32, 0.3)
    for i, (x, y) in enumerate(PRAWNS):
        prawn(K, x, y, f'p{i}')
    # dipping bowl: square white bowl, green sauce with red chili and green bits
    bx, by = 0.22, -0.2
    K.span(by - 0.045, by + 0.045, bx - 0.045, bx + 0.045, 0.048, 0.06, 'BW', 'bowl')
    for (y0, y1, x0, x1) in ((by - 0.045, by - 0.033, bx - 0.045, bx + 0.045), (by + 0.033, by + 0.045, bx - 0.045, bx + 0.045),
                             (by - 0.033, by + 0.033, bx - 0.045, bx - 0.033), (by - 0.033, by + 0.033, bx + 0.033, bx + 0.045)):
        K.span(y0, y1, x0, x1, 0.06, 0.09, 'BW', 'bowl')
    K.span(by - 0.033, by + 0.033, bx - 0.033, bx + 0.033, 0.06, 0.082, 'SG', 'bowl')
    for j, (dx, dy, k) in enumerate(((-0.015, -0.01, 'SR'), (0.012, 0.014, 'SR'), (0.016, -0.016, 'SD'), (-0.012, 0.016, 'SD'), (0.0, 0.0, 'SR'))):
        K.span(by + dy - 0.005, by + dy + 0.005, bx + dx - 0.005, bx + dx + 0.005, 0.082, 0.086, k, 'bowl')


BS = [f'p{i}' for i in range(4)] + ['bowl']
CLIPS = {'Idle': (48, lambda f: F.simmer(f, 48, BS[:4], 1.2)), 'Serve': (40, lambda f: F.serve(f, BS))}

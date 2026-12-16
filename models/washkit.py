# ล้างจาน (user 2026-12-16: plates-furniture-ABC.webp row B; wash-ABC.webp row A; leftovers differ per dish: bones only after
# the fish). Units are studs, Z up, front = -Y. One wrapper file per model (plateshelf.py, dirtyrack.py, ...).
import math, os, random, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import tomyumkit as T
from tableware import disc, ring

TAU = math.tau
ROOT = [('root', (0, 0, 0), (0, 0, 0.1), None)]
CLIPS = {'Idle': (12, lambda f: {})}
WOOD = dict(W1='8a4f28', W2='6f3d1e', W3='a3623a', W4='57301a')
BAMBOO = dict(B1='d2b26a', B2='b8954e', B3='e4cb8c', B4='8f6f36')
TIN = dict(A1='b4bac1', A2='9da4ac', A3='cdd2d8', A4='7b828a')
PLATE = dict(PL='f4f6f8', PS='d5dbe2', PR='e6ebf0', PB='3d6fc4')


def shelf(K):
    """dark wood, two slatted floors, rails at the sides, a stepped board at the back"""
    s = K.span
    X, Y = 1.8, 1.15                                        # post middles
    for x in (-X, X):
        for y, h in ((-Y, 3.3), (Y, 4.0)):
            s(y - 0.14, y + 0.14, x - 0.14, x + 0.14, 0, h, 'W1', 'root')
            s(y - 0.18, y + 0.18, x - 0.18, x + 0.18, h, h + 0.14, 'W3', 'root')
    for z in (0.62, 2.22):                                  # the floors: a frame and slats
        for y in (-Y, Y):
            s(y - 0.09, y + 0.09, -X + 0.14, X - 0.14, z - 0.12, z + 0.12, 'W2', 'root')
        for x in (-X, X):
            s(-Y + 0.14, Y - 0.14, x - 0.09, x + 0.09, z - 0.12, z + 0.12, 'W2', 'root')
        for i in range(8):
            x = -1.47 + i * 0.42
            s(-Y + 0.09, Y - 0.09, x - 0.15, x + 0.15, z, z + 0.09, 'W1' if i % 2 else 'W3', 'root')
    for x in (-X, X):                                       # side rails over both floors
        s(-Y + 0.14, Y - 0.14, x - 0.07, x + 0.07, 2.98, 3.14, 'W3', 'root')
        for i in range(5):
            y = -0.8 + i * 0.4
            s(y - 0.06, y + 0.06, x - 0.05, x + 0.05, 2.34, 2.98, 'W2', 'root')
    s(Y - 0.08, Y + 0.08, -X + 0.14, X - 0.14, 2.75, 2.95, 'W3', 'root')    # back
    for i in range(9):
        x = -1.4 + i * 0.35
        s(Y - 0.05, Y + 0.05, x - 0.06, x + 0.06, 2.34, 2.75, 'W2', 'root')
    for i, w in enumerate((1.66, 1.3, 0.9, 0.5)):
        s(Y - 0.07, Y + 0.07, -w, w, 2.95 + i * 0.22, 3.17 + i * 0.22, 'W1' if i % 2 else 'W3', 'root')


def clean(K):
    """one plate of the shelf's stacks: few boxes, its blue edge shows in a pile"""
    disc(K.span, 0.6, 0, 0.07, 'PS', 'root', step=0.15)
    disc(K.span, 0.75, 0.07, 0.115, 'PB', 'root', step=0.15)
    disc(K.span, 0.68, 0.115, 0.15, 'PL', 'root', step=0.15)
    disc(K.span, 0.45, 0.115, 0.158, 'PR', 'root', step=0.15)


def rack(K):
    """bamboo table with a dented tin basin on it"""
    s = K.span
    X, Y, H = 1.65, 1.1, 1.75
    for x in (-X, X):
        for y in (-Y, Y):
            s(y - 0.15, y + 0.15, x - 0.15, x + 0.15, 0, H, 'B1', 'root')
            for z in (0.12, 0.72, 1.3):
                s(y - 0.18, y + 0.18, x - 0.18, x + 0.18, z, z + 0.08, 'B2', 'root')
    for y in (-Y, Y):
        s(y - 0.08, y + 0.08, -X, X, 0.38, 0.54, 'B3', 'root')
        for e in (-1, 1):                                   # the slanted props
            K.limb((e * 1.5, y, 0.6), (e * 0.85, y, H - 0.1), 0.12, 0.12, 'B2', 'root')
    for x in (-X, X):
        s(-Y, Y, x - 0.08, x + 0.08, 0.38, 0.54, 'B3', 'root')
    for i in range(9):                                      # the top: canes, light and dark, nodes out of step
        y = -1.16 + i * 0.29
        s(y - 0.13, y + 0.13, -1.82, 1.82, H, H + 0.2, 'B1' if i % 2 else 'B3', 'root')
        x = -1.1 + (i * 0.73) % 2.2
        s(y - 0.135, y + 0.135, x - 0.04, x + 0.04, H, H + 0.215, 'B4', 'root')
    for x in (-1.82, 1.82):
        s(-1.36, 1.36, x - 0.12, x + 0.12, H - 0.04, H + 0.24, 'B2', 'root')
    z0 = H + 0.2
    disc(s, 0.85, z0, z0 + 0.08, 'A4', 'root', step=0.1)
    for j, (r, a, b) in enumerate(((0.9, 0.04, 0.26), (0.99, 0.24, 0.48), (1.07, 0.46, 0.68), (1.17, 0.66, 0.78))):
        for i in range(16):
            t = TAU * i / 16
            K.box(((r - 0.05) * math.cos(t), (r - 0.05) * math.sin(t), z0 + (a + b) / 2), (0.1, 2 * math.tan(math.pi / 16) * r, b - a),
                  'A3' if j == 3 else ('A1', 'A1', 'A2')[(i * 3 + j) % 3], 'root', (0, 0, math.degrees(t)))


def sponge(K):
    s = K.span
    s(-0.25, 0.25, -0.38, 0.38, 0, 0.1, 'SG', 'root')
    s(-0.25, 0.25, -0.38, 0.38, 0.1, 0.36, 'SY', 'root')
    rng = random.Random(3)
    for _ in range(12):                                     # its holes, on top and in front
        x, y = rng.uniform(-0.32, 0.32), rng.uniform(-0.19, 0.19)
        s(y - 0.025, y + 0.025, x - 0.025, x + 0.025, 0.33, 0.364, 'SO', 'root')
    for _ in range(7):
        x, z = rng.uniform(-0.32, 0.32), rng.uniform(0.16, 0.31)
        s(-0.254, -0.22, x - 0.025, x + 0.025, z - 0.025, z + 0.025, 'SO', 'root')


# ---------- what is left of each dish ("mess" bone, over the same plate) ----------
Z = 0.1
MESS = dict(
    BR='8a4a1e', BD='6a3414', BO='efe6d2', EY='2a1a12', SA='ffffff', GS='8db83a', GD='5f8f28',
    OR='f0762e', OD='c9501c', HE='ffb27a', ST='c99a5a', LI='8ccf3a', LW='e6f5b0', RC='f7ecc8', RD='e2d09a',
    LE='3f7a2c', LV='2c5a20', CH='d4261c', SQ='f3e0d6', SP='d99aa6', TO='e8642a', OI='c93418',
    **{k: T.RAW[k] for k in ('MB', 'MC', 'MG', 'LB', 'LG', 'KL', 'KD', 'KS')})


def smear(K, seed, keys, n, r0=0.08, r1=0.6):
    rng = random.Random(seed)
    for _ in range(n):
        a, r = rng.uniform(0, TAU), rng.uniform(r0, r1)
        w, d = rng.uniform(0.08, 0.2), rng.uniform(0.05, 0.1)
        K.box((r * math.cos(a), r * math.sin(a), Z + 0.01), (w, d, 0.022), rng.choice(keys), 'mess', (0, 0, math.degrees(a) + 90))


def pool(K, k, rx, ry, cx=0.0, cy=0.0):
    for j in range(-5, 5):
        y = (j + 0.5) * ry / 5
        w = rx * math.sqrt(1 - (y / ry) ** 2) * (1 + 0.14 * math.sin(j * 2.3))
        K.span(cy + y - ry / 10, cy + y + ry / 10, cx - w, cx + w, Z, Z + 0.018, k, 'mess')


def prawn_bits(K, x, y, yaw, head=True):
    """a torn off head with its eye and whiskers, or an empty tail shell"""
    c, s = math.cos(math.radians(yaw)), math.sin(math.radians(yaw))
    at = lambda u, v, z: (x + u * c - v * s, y + u * s + v * c, Z + z)
    if head:
        for u, w, k in ((-0.1, 0.17, 'OD'), (0, 0.15, 'OR'), (0.1, 0.1, 'OR'), (0.18, 0.05, 'HE')):
            K.box(at(u, 0, 0.065), (0.1, w, 0.11), k, 'mess', (0, 0, yaw))
        for e in (-1, 1):
            K.box(at(0.1, e * 0.06, 0.12), (0.045, 0.045, 0.045), 'EY', 'mess', (0, 0, yaw))
            K.limb(at(0.18, e * 0.02, 0.06), at(0.36, e * 0.13, 0.04), 0.02, 0.02, 'OD', 'mess')
    else:
        for u, k in ((-0.08, 'OR'), (0, 'HE'), (0.08, 'OR')):
            K.box(at(u, 0, 0.05), (0.075, 0.14, 0.07), k, 'mess', (0, 0, yaw))
        for e in (-1, 1):
            K.limb(at(0.1, 0, 0.04), at(0.24, e * 0.09, 0.04), 0.07, 0.05, 'OD', 'mess')


def left_prawn(K):
    """grilled prawns: heads, tails, the bare stick, a squeezed lime, green seafood sauce"""
    pool(K, 'GS', 0.2, 0.15, 0.33, 0.3)
    smear(K, 2, ['GS', 'GD', 'OD'], 9)
    K.limb((-0.72, -0.1, Z + 0.03), (0.6, -0.38, Z + 0.03), 0.045, 0.045, 'ST', 'mess')
    K.limb((-0.25, -0.2, Z + 0.035), (-0.1, -0.23, Z + 0.035), 0.06, 0.06, 'BD', 'mess')
    prawn_bits(K, -0.3, 0.22, 150)
    prawn_bits(K, 0.05, 0.02, 20)
    prawn_bits(K, -0.02, 0.45, 60, False)
    prawn_bits(K, 0.42, -0.1, -50, False)
    for i, (w, k) in enumerate(((0.2, 'LI'), (0.15, 'LW'), (0.09, 'LI'))):
        K.box((-0.42, -0.36, Z + 0.04 + i * 0.03), (w, w * 0.75, 0.05), k, 'mess', (0, 0, 25))


def left_fish(K):
    """salt-crusted sea bass: the skeleton, crumbs of salt, a little brown"""
    pool(K, 'BR', 0.6, 0.27, -0.02, 0)
    smear(K, 4, ['BR', 'BD'], 8)
    z = Z + 0.02
    for x0, x1, w in ((-0.6, -0.5, 0.07), (-0.5, -0.4, 0.12), (-0.4, -0.3, 0.15)):
        K.span(-w, w, x0, x1, z, z + 0.1, 'BO', 'mess')
    K.span(-0.03, 0.03, -0.49, -0.43, z + 0.06, z + 0.115, 'EY', 'mess')
    K.span(-0.03, 0.03, -0.3, 0.42, z + 0.02, z + 0.07, 'BO', 'mess')
    for i in range(6):
        x, l = -0.2 + i * 0.1, 0.2 - i * 0.018
        for e in (-1, 1):
            K.box((x + 0.03, e * l / 2, z + 0.04), (0.035, l, 0.035), 'BO', 'mess', (0, 0, e * -18))
    for e in (-1, 1):
        K.box((0.5, e * 0.08, z + 0.04), (0.2, 0.07, 0.035), 'BO', 'mess', (0, 0, e * 32))
    rng = random.Random(8)
    for _ in range(10):
        a, r = rng.uniform(0, TAU), rng.uniform(0.35, 0.6)
        K.box((r * math.cos(a), r * math.sin(a), Z + 0.03), (0.055, 0.055, 0.05), 'SA', 'mess', (0, 0, rng.uniform(0, 90)))


def basil(K, x, y, yaw, s=1.0):
    c, n = math.cos(math.radians(yaw)), math.sin(math.radians(yaw))
    for u, w in ((-0.15, 0.1), (-0.07, 0.18), (0.01, 0.2), (0.09, 0.14), (0.16, 0.06)):
        K.box((x + u * s * c, y + u * s * n, Z + 0.035), (0.08 * s, w * s, 0.03), 'LE', 'mess', (0, 0, yaw))
    K.box((x, y, Z + 0.045), (0.36 * s, 0.025, 0.03), 'LV', 'mess', (0, 0, yaw))


def left_squid(K):
    """basil squid: dark sauce, two leaves, chilli, one ring nobody took"""
    pool(K, 'BR', 0.5, 0.33, 0.04, -0.02)
    pool(K, 'BD', 0.22, 0.13, 0.16, 0.08)
    smear(K, 6, ['BR', 'BD', 'BR'], 12, 0.3, 0.62)
    basil(K, -0.28, 0.2, 35)
    basil(K, 0.3, -0.26, -20, 0.8)
    for i in range(8):
        t = TAU * i / 8
        K.box((0.16 + 0.12 * math.cos(t), 0.26 + 0.12 * math.sin(t), Z + 0.06), (0.055, 0.11, 0.08), 'SP' if i % 4 == 0 else 'SQ', 'mess', (0, 0, math.degrees(t)))
    for x, y, d in ((-0.1, -0.2, 20), (-0.4, -0.12, 70), (0.05, 0.0, -35), (0.45, 0.1, 50), (-0.15, 0.45, 5)):
        K.box((x, y, Z + 0.04), (0.11, 0.05, 0.04), 'CH', 'mess', (0, 0, d))


def left_rice(K):
    """rice: grains stuck in clumps"""
    rng = random.Random(5)
    for cx, cy, n, r in ((-0.22, 0.16, 16, 0.2), (0.26, -0.1, 12, 0.17), (-0.05, -0.35, 7, 0.14), (0.3, 0.38, 4, 0.1)):
        pool(K, 'RD', r * 0.8, r * 0.6, cx, cy)
        for _ in range(n):
            a, q = rng.uniform(0, TAU), r * math.sqrt(rng.random())
            K.box((cx + q * math.cos(a), cy + q * math.sin(a), Z + 0.035 + 0.04 * (1 - q / r)), (0.09, 0.045, 0.045),
                  'RC' if rng.random() < 0.7 else 'RD', 'mess', (0, 0, rng.uniform(0, 180)))


def left_tomyum(K):
    """tom yum goong: orange broth with chilli oil, lemongrass, a lime leaf, half a mushroom, a prawn tail"""
    pool(K, 'TO', 0.56, 0.42)
    for x, y, w in ((-0.3, 0.1, 0.1), (0.1, -0.24, 0.08), (0.32, 0.05, 0.11), (0.0, 0.2, 0.07), (-0.1, -0.1, 0.06), (0.2, 0.28, 0.06)):
        K.box((x, y, Z + 0.02), (w, w * 0.8, 0.02), 'OI', 'mess', (0, 0, x * 200))
    smear(K, 9, ['TO', 'OI'], 8, 0.45, 0.63)
    K.limb((-0.5, -0.12, Z + 0.05), (-0.28, -0.24, Z + 0.05), 0.09, 0.09, 'LG', 'mess')
    K.limb((-0.28, -0.24, Z + 0.05), (-0.04, -0.37, Z + 0.05), 0.11, 0.11, 'LB', 'mess')
    T.leaf(K, 'mess', (0.2, 0.1, Z + 0.05), -35, 0, 0.9)
    T.mushroom(K, 'mess', (-0.22, 0.3, Z + 0.03), 25, 0.75)
    prawn_bits(K, 0.3, -0.25, 40, False)
    K.box((0.05, 0.0, Z + 0.05), (0.13, 0.055, 0.05), 'CH', 'mess', (0, 0, 60))


def dirty(left):
    def build(K):
        disc(K.span, 0.58, 0, 0.03, 'PS', 'plate', step=0.12)
        disc(K.span, 0.84, 0.03, 0.09, 'PL', 'plate', step=0.12)
        ring(K.span, 0.7, 0.84, 0.09, 0.13, 'PR', 'plate', step=0.07)
        ring(K.span, 0.74, 0.8, 0.13, 0.15, 'PB', 'plate', step=0.07)
        left(K)
    return build


def dirty_spec(name, left):
    return dict(NAME=name, STUDS=1.0, PALETTE={**PLATE, **MESS}, GLOW=set(), NOSTUD=set(PLATE) | set(MESS), CLIPS=CLIPS, build=dirty(left),
                BONES=ROOT + [('plate', (0, 0, 0), (0, 0, 0.1), 'root'), ('mess', (0, 0, 0), (0, 0, 0.1), 'plate')],
                PREVIEW=dict(target=(0, 0, 0.1), ortho=2.0, pitch=50, shots=[], loop='Idle'))


def spec(name, palette, build, z, ortho, pitch=28, plain=()):
    return dict(NAME=name, STUDS=1.0, PALETTE=palette, GLOW=set(), NOSTUD=set(plain), CLIPS=CLIPS, build=build, BONES=ROOT,
                PREVIEW=dict(target=(0, 0, z), ortho=ortho, pitch=pitch, shots=[], loop='Idle'))

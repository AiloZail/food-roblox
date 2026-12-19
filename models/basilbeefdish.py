# จานกะเพราเนื้อ ไม่ราดข้าว (the served dish): the curled seared slices from BasilBeefCooked (approved 2026-12-18) on the
# shared plate, in a wide glossy sauce pool, holy basil leaves tucked between them and red chilli slices on top.
# Ref: design/refs/food/basil-beef-items.webp item d: ~11 slices in a low spread heap, ~9 leaves, ~8 chilli, a sauce pool
# filling most of the well, no garlic. Built like the approved BasilPorkDish / BasilCrispyDish: bones plate + food.
import math, random, sys
sys.path.insert(0, 'D:/Roblox/food/models')
import basilset as BS
import basilbeefcooked as C

NAME = 'BasilBeefDish'
STUDS = 0.06
# sauce: SA main amber-brown, SL lit gloss, SD darker where it pools at the meat
PALETTE = dict(C.PALETTE, **BS.PLATE, **BS.LEAF, **BS.BITS, SA='a8682e', SL='d09a52', SD='8a4e24')
GLOW = set()
NOSTUD = set(PALETTE)
BONES = BS.cm_bones([('root', (0, 0, 0), (0, 0, 0.1), None), ('plate', (0, 0, 0), (0, 0, 0.1), 'root'),
                     ('food', (0, 0, 0.01), (0, 0, 0.05), 'plate')])
PREVIEW = dict(target=(0, 0, 3), ortho=50, pitch=40, shots=[], loop='Idle')
V = 0.01
SAUCE_T = 0.003
# a low spread heap that fits the well (ref d: ~11 slices, smaller than in the wok picture): the slices are cut 6 x 4.5 cm

C.NL, C.NW, C.ARCH = 8, 6, 0.016
# found by a quick packing search (6 on the sauce, 5 resting over them, none more than two up), so the heap stays low
PLACES = [(0.0034, 0.0025, 1.0561), (0.0428, 0.0557, 2.4851), (-0.0675, -0.0163, 2.7996), (-0.0305, 0.0474, 0.9751),
          (0.0643, -0.0311, 0.8585), (-0.0238, -0.0606, 1.0342), (0.0298, -0.0404, 0.2841), (0.0393, 0.0066, 1.8517),
          (-0.0453, 0.0108, 1.722), (0.0042, -0.0425, 2.1303), (-0.0361, 0.0156, 1.6437)]


def build(K):
    K = BS.Cm(K)
    rng = random.Random(9)
    BS.plate(K)
    z = BS.WELL_Z
    for i in range(-12, 12):   # the sauce pool: a thin glossy layer filling most of the well, ragged edge
        for j in range(-12, 12):
            x, y = (i + 0.5) * V, (j + 0.5) * V
            r = math.hypot(x, y / 0.92)
            if r < 0.104 + rng.uniform(-0.007, 0.005):
                t = rng.random()
                K.span(y - V / 2, y + V / 2, x - V / 2, x + V / 2, z, z + SAUCE_T,
                       'SL' if t < 0.16 else ('SD' if t < 0.3 and r < 0.07 else 'SA'), 'food')
    hmap = C.heap(K, random.Random(11), places=PLACES, bones=['food'], z0=z + SAUCE_T + 0.001)

    def top(x, y, reach=0.012):   # the highest thing within `reach` of (x, y), so a leaf or chilli clears it
        n = int(reach / C.G) + 1
        gx, gy = math.floor(x / C.G), math.floor(y / C.G)
        return max([z + SAUCE_T] + [hmap.get((gx + a, gy + b), -1.0) for a in range(-n, n + 1) for b in range(-n, n + 1)])

    def along(x, y, turn, L, reach=0.006):   # the highest point under a piece of length L laid from (x, y) at turn
        return max(top(x + t * L * math.cos(turn), y + t * L * math.sin(turn), reach) for t in (0, 0.25, 0.5, 0.75, 1))

    for k in range(9):   # leaves tucked between the slices and round the heap's edge, tips out (ref: ~9, deep green)
        a = k * math.tau / 9 + 0.2 + rng.uniform(-0.15, 0.15)
        r = (0.045, 0.07, 0.058)[k % 3]
        x, y = r * math.cos(a), r * math.sin(a) * 0.92
        turn = a + rng.uniform(-0.6, 0.6)
        BS.leaf(K, 'food', (x, y, along(x, y, turn, 0.055) + 0.0035), turn, 0.0, 0.85)
    for k in range(8):   # chilli slices scattered over the meat and the sauce (ref: ~8)
        a = k * math.tau / 8 + 0.6
        r = 0.015 + 0.075 * ((k * 3) % 8) / 8
        x, y = r * math.cos(a), r * math.sin(a) * 0.92
        turn = a + rng.uniform(-0.6, 0.6)
        BS.chilli(K, 'food', (x, y, along(x - 0.015 * math.cos(turn), y - 0.015 * math.sin(turn), turn, 0.03) + 0.0035), turn, 0.9)


CLIPS = {'Idle': (48, lambda f: __import__('foodkit').simmer(f, 48, ['food'], 0.6)),
         'Serve': (40, lambda f: __import__('foodkit').serve(f, ['food'], 2.5))}

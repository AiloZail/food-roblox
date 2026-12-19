# จานกะเพราหมูสับ ไม่ราดข้าว (the served dish): the stir-fried mince heap from BasilPorkCooked (approved 2026-12-18) on the
# shared plate, in a thin brown sauce pool, holy basil leaves tucked round it and a sprig of four on top.
# Ref: design/refs/food/basil-pork-items-r2.jpg item d: ~30 lumps, 8 leaves + sprig, 7 chilli, ~12 garlic, sauce pool.
import math, random, sys
sys.path.insert(0, 'D:/Roblox/food/models')
import basilset as BS
import basilporkcooked as C

NAME = 'BasilPorkDish'
STUDS = 0.06
PALETTE = dict(C.PALETTE, **BS.PLATE, **BS.LEAF, SA='a65e2a', SL='c8823e')
GLOW = set()
NOSTUD = set(PALETTE)
BONES = BS.cm_bones([('root', (0, 0, 0), (0, 0, 0.1), None), ('plate', (0, 0, 0), (0, 0, 0.1), 'root'),
                     ('food', (0, 0, 0.01), (0, 0, 0.05), 'plate')])
PREVIEW = dict(target=(0, 0, 3), ortho=50, pitch=40, shots=[], loop='Idle')
V = 0.01


def build(K):
    K = BS.Cm(K)
    rng = random.Random(8)
    BS.plate(K)
    z = BS.WELL_Z
    for i in range(-11, 11):   # the sauce pool: a thin glossy layer, ragged edge, lit cells here and there
        for j in range(-11, 11):
            x, y = (i + 0.5) * V, (j + 0.5) * V
            if math.hypot(x, y / 0.9) < 0.108 + rng.uniform(-0.006, 0.006):
                K.span(y - V / 2, y + V / 2, x - V / 2, x + V / 2, z, z + 0.003, 'SL' if rng.random() < 0.15 else 'SA', 'food')
    base = C.heap(K, rng, R=0.098, H=0.01, z0=z + 0.003, lumps_n=34, rolled=6, garlic=12, chilli=7,
                  meat=['food'], bits=['food'])
    for k in range(8):   # leaves tucked round the heap, tips pointing out and up
        a = k * math.tau / 8 + 0.3
        x, y = 0.055 * math.cos(a), 0.055 * math.sin(a) * 0.92
        BS.leaf(K, 'food', (x, y, base(x, y) + 2 * V), a + rng.uniform(-0.4, 0.4), 0.12, 1.0)
    zt = base(0, 0) + 3 * V
    for k in range(4):   # the sprig on top
        BS.leaf(K, 'food', (0, 0, zt), k * math.tau / 4 + 0.5, 0.3, 0.8)


CLIPS = {'Idle': (48, lambda f: C.BS and __import__('foodkit').simmer(f, 48, ['food'], 0.6)),
         'Serve': (40, lambda f: __import__('foodkit').serve(f, ['food'], 2.5))}

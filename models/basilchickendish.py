# จานกะเพราไก่ ไม่ราดข้าว (the served dish): the golden chicken heap from BasilChickenCooked (approved 2026-12-18) on the
# shared plate, in a glossy amber-brown sauce pool, big holy basil leaves lying through it and a sprig on top.
# Ref: design/refs/food/basil-chicken-items-r2.jpg item d: ~35 lumps, 6 big leaves + a 4-leaf sprig, ~8 chilli,
# ~4 garlic, a sauce pool filling the well. Round 2, built like BasilPorkDish (shared plate, leaf, chilli, garlic).
import math, random, sys
sys.path.insert(0, 'D:/Roblox/food/models')
import basilset as BS
import basilporkcooked as C
import basilchickencooked as CC

NAME = 'BasilChickenDish'
STUDS = 0.06
# sauce on the plate: SE edge, SA main, SB light, SG glint (a touch deeper than in the wok: it has pooled)
PALETTE = dict(CC.PALETTE, **BS.PLATE, **BS.LEAF, SE='b8823c', SA='cc9a50', SB='dcae62', SG='f6d896')
GLOW = set()
NOSTUD = set(PALETTE)
BONES = BS.cm_bones([('root', (0, 0, 0), (0, 0, 0.1), None), ('plate', (0, 0, 0), (0, 0, 0.1), 'root'),
                     ('food', (0, 0, 0.01), (0, 0, 0.05), 'plate')])
PREVIEW = dict(target=(0, 0, 3), ortho=50, pitch=40, shots=[], loop='Idle')
V = 0.01


def build(K):
    K = BS.Cm(K)
    rng = random.Random(11)
    BS.plate(K)
    z = BS.WELL_Z
    for i in range(-11, 11):   # the sauce pool, filling most of the well: ragged edge, light streaks, glints
        for j in range(-11, 11):
            x, y = (i + 0.5) * V, (j + 0.5) * V
            r = math.hypot(x, y / 0.9)
            edge = 0.094 + 0.005 * math.sin(math.atan2(y, x) * 5 + 1)
            if r < edge:
                h = rng.random()
                key = 'SE' if r > edge - V else ('SG' if h < 0.1 else ('SB' if h < 0.35 else 'SA'))
                K.span(y - V / 2, y + V / 2, x - V / 2, x + V / 2, z, z + 0.003, key, 'food')
    base = C.heap(K, rng, R=0.082, H=0.01, z0=z + 0.003, lumps_n=30, rolled=6, garlic=4, chilli=8,
                  meat=['food'], bits=['food'])
    for k in range(6):   # big leaves lying through the heap, tips out (ref: six, as long as two lumps)
        a = k * math.tau / 6 + 0.4
        x, y = 0.042 * math.cos(a), 0.042 * math.sin(a) * 0.92
        BS.leaf(K, 'food', (x, y, base(x, y) + 2 * V), a + rng.uniform(-0.5, 0.5), 0.04, 1.05)
    zt = base(0, 0) + 3 * V
    for k in range(4):   # the sprig on top
        BS.leaf(K, 'food', (0.005, 0.01, zt), k * math.tau / 4 + 0.3, 0.25, 0.75)


CLIPS = {'Idle': (48, lambda f: __import__('foodkit').simmer(f, 48, ['food'], 0.6)),
         'Serve': (40, lambda f: __import__('foodkit').serve(f, ['food'], 2.5))}

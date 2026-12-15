# จานกะเพราหมึก ไม่ราดข้าว (the served dish) — ref: design/refs/food/basil-squid-items.webp 6: rings, curled arms, wilted leaves
# and red chilli in brown sauce. The plate is the game's own blue-rimmed one (foodkit.plate, as RicePlate), the food is
# basilkit in its cooked colours, so the plate always matches what left the wok. Units are studs.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)) if '__file__' in globals() else 'D:/Roblox/food/models')
sys.path.insert(0, 'D:/Roblox/food/models')
import basilkit as B
import foodkit as F

NAME = 'BasilDish'
STUDS = 1.0
PALETTE = dict(B.PALETTE, PL='e6ecf2', PS='c8d0d8', PR='d6dee6', P4='4a7ac8')
for _k in ('squid', 'leaf', 'bits', 'poolsauce'):
    PALETTE.update(B.COOK[_k])
GLOW, NOSTUD = B.GLOW, B.NOSTUD
BONES = [('root', (0, 0, 0), (0, 0, 0.1), None), ('plate', (0, 0, 0), (0, 0, 0.1), 'root'), ('food', (0, 0, 0.1), (0, 0, 0.3), 'plate')]
PREVIEW = dict(target=(0, 0, 0.1), ortho=2.6, pitch=45, shots=[('Serve', 10)], loop='Idle')
S, R, Z = 0.8, 0.6, 0.1


class M:   # foodkit.plate is drawn in metres at 3 studs each
    def __init__(self, K):
        self.K = K

    def span(self, *a):
        k = 'P4' if a[6] == 'PB' else a[6]
        self.K.span(*(v * 3.2 for v in a[:6]), k, a[7])


def build(K):
    F.plate(M(K), 0.27, 0.27)
    B.pool(K, 'food', 0.64, 0.03, (0, 0, Z), seed=5, bubbles=6)
    z = Z + 0.03
    for i, p in enumerate(B.LEAF_AT):
        B.leaf(K, 'food', (p[0] * R, p[1] * R, z + 0.01 * (i % 3)), S, p[2], 0.15 * (-1) ** i)
    for i, p in enumerate(B.BIT_AT):
        B.bits(K, 'food', 20 + i, (p[0] * R, p[1] * R, z + 0.05), S * 0.8, 4)
    for i, p in enumerate(B.RING_AT):
        B.ring(K, 'food', 40 + i, (p[0] * R, p[1] * R, z + 0.06), S)
    B.arms(K, 'food', (B.ARMS_AT[0] * R, B.ARMS_AT[1] * R, z + 0.06), S, True)


CLIPS = {'Idle': (48, lambda f: F.simmer(f, 48, ['food'], 0.6)), 'Serve': (40, lambda f: F.serve(f, ['food'], 0.15))}

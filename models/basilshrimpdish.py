# จานกะเพรากุ้ง ไม่ราดข้าว (the served dish): curled orange shrimp, wilted basil and chilli in brown sauce on the game's
# blue-rimmed plate. Ref: design/refs/food/basil-shrimp-items-r2.jpg item d (approved 2026-12-17). Built like BasilDish.
import os, sys
sys.path.insert(0, 'D:/Roblox/food/models')
import basilkit as B
import basilshrimpkit as K2
import foodkit as F
from basildish import M

NAME = 'BasilShrimpDish'
STUDS = 1.0
PALETTE = dict(B.PALETTE, **K2.PALETTE, PL='e6ecf2', PS='c8d0d8', PR='d6dee6', P4='4a7ac8')
for _k in ('leaf', 'bits', 'poolsauce'):
    PALETTE.update(B.COOK[_k])
PALETTE.update(K2.SHRIMP_COOK)
GLOW, NOSTUD = set(), B.NOSTUD
BONES = [('root', (0, 0, 0), (0, 0, 0.1), None), ('plate', (0, 0, 0), (0, 0, 0.1), 'root'), ('food', (0, 0, 0.1), (0, 0, 0.3), 'plate')]
PREVIEW = dict(target=(0, 0, 0.1), ortho=2.6, pitch=45, shots=[('Serve', 10)], loop='Idle')
S, R, Z = 0.8, 0.6, 0.1


def build(K):
    F.plate(M(K), 0.27, 0.27)
    B.pool(K, 'food', 0.64, 0.03, (0, 0, Z), seed=5, bubbles=6)
    z = Z + 0.03
    for i, p in enumerate(B.LEAF_AT):
        B.leaf(K, 'food', (p[0] * R, p[1] * R, z + 0.01 * (i % 3)), S, p[2], 0.15 * (-1) ** i)
    for i, p in enumerate(B.BIT_AT):
        B.bits(K, 'food', 20 + i, (p[0] * R, p[1] * R, z + 0.05), S * 0.8, 4)
    for i, p in enumerate(K2.DISH_AT):
        K2.shrimp(K, 'food', (p[0] * R * 1.1, p[1] * R * 1.1, z + 0.04 + 0.03 * (i == 3)), S * 0.78, p[2])


CLIPS = {'Idle': (48, lambda f: F.simmer(f, 48, ['food'], 0.6)), 'Serve': (40, lambda f: F.serve(f, ['food'], 0.15))}

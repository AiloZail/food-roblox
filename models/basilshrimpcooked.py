# กุ้งในกระทะ (ผัดกะเพรากุ้ง): the loose pieces as they lie in the wok, cooked colours: sauce pool, chilli-garlic bits,
# five curled shrimp, basil leaves. Ref: design/refs/food/basil-shrimp-items-r2.jpg item c (approved 2026-12-17).
# Same layout and bone names as BasilFood (pool, bitN, leafN) plus shrimpN, so the wok code can treat both alike.
# Raw shrimp in the wok = recolour shrimpN with basilshrimpkit.SHRIMP_RAW; burnt = SHRIMP_BURNT.
import os, sys
sys.path.insert(0, 'D:/Roblox/food/models')
import basilkit as B
import basilshrimpkit as K2

NAME = 'BasilShrimpCooked'
STUDS = 1.0
PALETTE = dict(B.PALETTE, **K2.PALETTE)
for _k in ('leaf', 'bits', 'poolsauce'):
    PALETTE.update(B.COOK[_k])
PALETTE.update(K2.SHRIMP_COOK)
GLOW, NOSTUD = set(), B.NOSTUD
R = 0.86
H = (0, 0, 0)
AT = {'pool': H}
AT.update({f'bit{i + 1}': (p[0] * R, p[1] * R, 0.05) for i, p in enumerate(B.BIT_AT)})
AT.update({f'shrimp{i + 1}': (p[0] * 1.1, p[1] * 1.1, 0.06) for i, p in enumerate(K2.SHRIMP_AT)})
AT.update({f'leaf{i + 1}': (p[0] * R, p[1] * R, 0.09) for i, p in enumerate(B.LEAF_AT)})
BONES = [('root', H, (0, 0, 0.1), None)] + [(b, p, (p[0], p[1], p[2] + 0.1), 'root') for b, p in AT.items()]
PREVIEW = dict(target=(0, 0, 0.1), ortho=2.6, pitch=50, shots=[], loop='Idle')


def build(K):
    B.pool(K, 'pool', 0.9, 0.05)
    for i in range(B.BITS):
        B.bits(K, f'bit{i + 1}', 20 + i, AT[f'bit{i + 1}'])
    for i, p in enumerate(K2.SHRIMP_AT):
        K2.shrimp(K, f'shrimp{i + 1}', AT[f'shrimp{i + 1}'], 1.1, p[2])
    for i, p in enumerate(B.LEAF_AT):
        B.leaf(K, f'leaf{i + 1}', AT[f'leaf{i + 1}'], 1.0, p[2], 0.12 * (-1) ** i)


CLIPS = {'Idle': (12, lambda f: {})}

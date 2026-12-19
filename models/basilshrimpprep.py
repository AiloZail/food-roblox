# กุ้งแกะเปลือกบนเขียง (ผัดกะเพรากุ้ง ขั้นเตรียม): three peeled tail-on shrimp, raw grey, and the shell pile beside them.
# Ref: design/refs/food/basil-shrimp-items-r2.jpg item b (approved 2026-12-17). The whole raw shrimp is PrawnRaw.
# Each shrimp and the pile is its own bone; the shrimp recolour to cooked with basilshrimpkit.SHRIMP_COOK.
import os, sys
sys.path.insert(0, 'D:/Roblox/food/models')
import basilkit as B
import basilshrimpkit as K2

NAME = 'BasilShrimpPrep'
STUDS = 1.0
PALETTE = dict(K2.PALETTE)
GLOW, NOSTUD = set(), B.NOSTUD
AT = {'shrimp1': (-0.7, 0.2, 0), 'shrimp2': (0.15, 0.5, 0), 'shrimp3': (-0.35, -0.55, 0), 'shells': (0.6, -0.35, 0)}
BONES = [('root', (0, 0, 0), (0, 0, 0.1), None)] + [(b, p, (p[0], p[1], 0.1), 'root') for b, p in AT.items()]
PREVIEW = dict(target=(0, 0, 0.08), ortho=2.0, pitch=45, shots=[], loop='Idle')


def build(K):
    for i, b in enumerate(('shrimp1', 'shrimp2', 'shrimp3')):
        K2.shrimp(K, b, AT[b], 1.2, (0.2, 0.0, 0.6)[i])
    K2.shells(K, 'shells', AT['shells'], 1.5)


CLIPS = {'Idle': (12, lambda f: {})}

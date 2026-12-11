# พริก ระยะ 1 (chili, growth stage 1) — ref: F-garden.jpeg row 2 col 1 · builder in chili.py
import sys
sys.path.insert(0, 'D:/Roblox/food/models')
import chili as B

NAME = 'Chili1'
STUDS, PALETTE, GLOW = B.STUDS, B.PALETTE, B.GLOW
BONES = B.make(1)[1]
PREVIEW = dict(target=(0, 0, 0.2), ortho=0.8, pitch=22, shots=[('Rustle', 6)], loop='Idle')


def build(K):
    B.build_stage(K, 1)


CLIPS = B.clips(1)

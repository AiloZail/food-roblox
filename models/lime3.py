# มะนาว ระยะ 3 (lime tree, growth stage 3) — ref: F-garden.jpeg row 3 col 3 · builder in limetree.py
import sys
sys.path.insert(0, 'D:/Roblox/food/models')
import limetree as B

NAME = 'Lime3'
STUDS, PALETTE, GLOW = B.STUDS, B.PALETTE, B.GLOW
BONES = B.make(3)
PREVIEW = dict(target=(0, 0, 0.45), ortho=1.4, pitch=20, shots=[('Rustle', 6)], loop='Idle')


def build(K):
    B.build_stage(K, 3)


CLIPS = B.clips(3)

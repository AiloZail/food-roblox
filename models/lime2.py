# มะนาว ระยะ 2 (lime tree, growth stage 2) — ref: F-garden.jpeg row 3 col 2 · builder in limetree.py
import sys
sys.path.insert(0, 'D:/Roblox/food/models')
import limetree as B

NAME = 'Lime2'
STUDS, PALETTE, GLOW = B.STUDS, B.PALETTE, B.GLOW
BONES = B.make(2)
PREVIEW = dict(target=(0, 0, 0.45), ortho=1.4, pitch=20, shots=[('Rustle', 6)], loop='Idle')


def build(K):
    B.build_stage(K, 2)


CLIPS = B.clips(2)

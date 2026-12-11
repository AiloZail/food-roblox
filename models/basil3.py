# กะเพรา ระยะ 3 (holy basil, growth stage 3) — ref: F-garden.jpeg row 1 col 3 · builder in basil.py
import sys
sys.path.insert(0, 'D:/Roblox/food/models')
import basil as B

NAME = 'Basil3'
STUDS, PALETTE, GLOW = B.STUDS, B.PALETTE, B.GLOW
BONES = B.make(3)[1]
PREVIEW = dict(target=(0, 0, 0.2), ortho=0.8, pitch=22, shots=[('Rustle', 6)], loop='Idle')


def build(K):
    B.build_stage(K, 3)


CLIPS = B.clips(3)

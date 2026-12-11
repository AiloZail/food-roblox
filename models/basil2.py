# กะเพรา ระยะ 2 (holy basil, growth stage 2) — ref: F-garden.jpeg row 1 col 2 · builder in basil.py
import sys
sys.path.insert(0, 'D:/Roblox/food/models')
import basil as B

NAME = 'Basil2'
STUDS, PALETTE, GLOW = B.STUDS, B.PALETTE, B.GLOW
BONES = B.make(2)[1]
PREVIEW = dict(target=(0, 0, 0.2), ortho=0.8, pitch=22, shots=[('Rustle', 6)], loop='Idle')


def build(K):
    B.build_stage(K, 2)


CLIPS = B.clips(2)

# หัวเรือผูกผ้าสามสี — builder in thaiseaside.py (ref: design/refs/land/T-thai-seaside.jpg)
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import thaiseaside as B

NAME = 'BoatBow'
PALETTE, GLOW = B.PALETTE, B.GLOW
STUDS = B.STUDS
BONES = B.BOW_BONES
PREVIEW = dict(target=(0.3, 0, 0.9), ortho=3.6, pitch=20, shots=[])


def build(K):
    B.build_bow(K)


CLIPS = B.sway([('cloth', 4.0)])

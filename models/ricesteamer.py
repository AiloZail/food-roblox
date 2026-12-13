# หวดนึ่งข้าวเหนียว: builder in thaicookware.py (ref: design/refs/equipment/U-thai-cookware.jpg)
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import thaicookware as B

NAME = 'RiceSteamer'
STUDS, PALETTE, GLOW = B.BIG, B.PALETTE, B.GLOW
BONES = B.HUAD_BONES
PREVIEW = dict(target=(0, 0, 0.12), ortho=0.8, pitch=25, shots=[])


def build(K):
    B.build_rice_steamer(K)


CLIPS = B.HUAD_CLIPS

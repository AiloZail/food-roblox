# ครก: builder in kitchenprops.py (ref: design/refs/equipment/R-kitchen-props.jpg)
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kitchenprops as B

NAME = 'Mortar'
STUDS, PALETTE, GLOW = B.HAND, B.PALETTE, B.GLOW
BONES = B.MORTAR_BONES
PREVIEW = dict(target=(0, 0, 0.15), ortho=1.0, pitch=30, shots=[])


def build(K):
    B.build_mortar(K)


CLIPS = B.MORTAR_CLIPS

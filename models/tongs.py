# ที่คีบ: builder in kitchenprops.py (ref: design/refs/equipment/R-kitchen-props.jpg)
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kitchenprops as B

NAME = 'Tongs'
STUDS, PALETTE, GLOW = B.HAND, B.PALETTE, B.GLOW
BONES = B.TONGS_BONES
PREVIEW = dict(target=(0, 0, 0.15), ortho=1.0, pitch=30, shots=[])


def build(K):
    B.build_tongs(K)


CLIPS = B.TONGS_CLIPS

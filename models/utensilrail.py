# ราวแขวนตะหลิว: builder in kitchenprops.py (ref: design/refs/equipment/R-kitchen-props.jpg)
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kitchenprops as B

NAME = 'UtensilRail'
STUDS, PALETTE, GLOW = B.BIG, B.PALETTE, B.GLOW
BONES = B.RAIL_BONES
PREVIEW = dict(target=(0, 0, 0.15), ortho=1.0, pitch=30, shots=[])


def build(K):
    B.build_utensil_rail(K)


CLIPS = B.RAIL_CLIPS

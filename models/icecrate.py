# ลังน้ำแข็งใส่ปลา: builder in kitchenprops.py (ref: design/refs/equipment/R-kitchen-props.jpg)
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kitchenprops as B

NAME = 'IceCrate'
STUDS, PALETTE, GLOW = B.BIG, B.PALETTE, B.GLOW
BONES = B.CRATE_BONES
PREVIEW = dict(target=(0, 0, 0.15), ortho=1.0, pitch=30, shots=[])


def build(K):
    B.build_ice_crate(K)


CLIPS = B.CRATE_CLIPS

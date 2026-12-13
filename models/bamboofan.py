# พัดไม้ไผ่: builder in kitchenprops.py (ref: design/refs/equipment/R-kitchen-props.jpg)
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kitchenprops as B

NAME = 'BambooFan'
STUDS, PALETTE, GLOW = B.HAND, B.PALETTE, B.GLOW
BONES = B.FAN_PROP_BONES
PREVIEW = dict(target=(0, 0, 0.15), ortho=1.0, pitch=30, shots=[])


def build(K):
    B.build_bamboo_fan(K)


CLIPS = B.FAN_PROP_CLIPS

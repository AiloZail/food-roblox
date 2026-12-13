# ป้ายร้านรูปปลาย่าง: builder in shopfront.py (ref: design/refs/equipment/S-shop-props.jpg)
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import shopfront as B

NAME = 'ShopSignPic'
STUDS, PALETTE, GLOW = B.STUDS, B.PALETTE, B.GLOW
GLASS = B.GLASS
BONES = B.SIGN_BONES
PREVIEW = dict(target=(0, 0, 0.8), ortho=2.6, pitch=20, shots=[])


def build(K):
    B.build_shop_sign(K)


CLIPS = B.SIGN_CLIPS

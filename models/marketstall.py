# แผงตลาดของสด: builder in shopfront.py (ref: design/refs/equipment/S-shop-props.jpg)
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import shopfront as B

NAME = 'MarketStall'
STUDS, PALETTE, GLOW = B.STUDS, B.PALETTE, B.GLOW
GLASS = B.GLASS
BONES = B.STALL_BONES
PREVIEW = dict(target=(0, 0, 0.8), ortho=2.6, pitch=20, shots=[])


def build(K):
    B.build_market_stall(K)


CLIPS = B.STALL_CLIPS

# รถเข็นคันยาวแผงตอนเช้า: builder in shopfront.py (ref: design/refs/ui/long-cart.webp, prompt 56)
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import shopfront as B

NAME = 'LongCart'
STUDS, PALETTE, GLOW = B.STUDS, B.PALETTE, B.GLOW
GLASS = B.GLASS
BONES = B.LONGCART_BONES
PREVIEW = dict(target=(0.2, 0, 1.0), ortho=6.4, pitch=20, shots=[])


def build(K):
    B.build_long_cart(K)


CLIPS = B.STALL_CLIPS

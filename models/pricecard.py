# ป้ายราคากระดาษลังเหลืองเสียบไม้ไผ่ แผงตอนเช้า: builder in shopfront.py (ref: design/refs/ui/thai-price-ABC.webp row A, prompt 55)
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import shopfront as B

NAME = 'PriceCard'
STUDS, PALETTE, GLOW = B.STUDS, B.PALETTE, B.GLOW
BONES = B.BONES
PREVIEW = dict(target=(0, 0, 0.5), ortho=1.2, pitch=12, shots=[])


def build(K):
    B.build_price_card(K)


CLIPS = B.STATIC

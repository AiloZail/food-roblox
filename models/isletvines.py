# ม่านเถาวัลย์ห้อยหน้าผา — builder in islands.py (ref: design/refs/land/O2-A.jpg)
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import islands as B

NAME = 'IsletVines'
STUDS, PALETTE, GLOW = B.STUDS, B.PALETTE, B.GLOW
BONES = [B.ROOT, ('body', (0, 0, 0), (0, 0, 0.3), 'root')] + [(b, (0, 0, 0.1), (0, 0, -2.0), 'body') for b in B.VINE_GROUPS]
PREVIEW = dict(target=(0, 0, -1.4), ortho=5, pitch=20, shots=[])


def build(K):
    B.build_vines(K)


CLIPS = B.J.sway_clips(B.VINE_GROUPS, amp=2.0)

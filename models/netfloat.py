# กองแหกับทุ่นส้ม — builder in beachdecor.py (ref: design/refs/land/P-beach-decor.jpg)
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import beachdecor as B

NAME = 'NetFloat'
STUDS, PALETTE, GLOW = B.STUDS, B.PALETTE, B.GLOW
BONES = B.NET_BONES
PREVIEW = dict(target=(0.4, 0, 0.3), ortho=3.2, pitch=28, shots=[])


def build(K):
    B.build_net(K)


CLIPS = B.NETF_CLIPS

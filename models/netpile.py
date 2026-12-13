# แหพับกองกับทุ่นลอย — builder in thaiseaside.py (ref: design/refs/land/T-thai-seaside.jpg)
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import thaiseaside as B

NAME = 'NetPile'
PALETTE, GLOW = B.PALETTE, B.GLOW
STUDS = B.STUDS
BONES = B.NETP_BONES
PREVIEW = dict(target=(0, 0, 0.25), ortho=2.6, pitch=20, shots=[])


def build(K):
    B.build_netpile(K)


CLIPS = B.NETP_CLIPS

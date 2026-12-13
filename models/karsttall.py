# เกาะหินปูนยอดแหลม (ฉากหลัง) — builder in islands.py (ref: design/refs/land/O2-B.jpg)
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import islands as B

NAME = 'KarstTall'
STUDS, PALETTE, GLOW = B.STUDS, B.PALETTE, B.GLOW
BONES = B.karst_bones(B.build_karst_tall)   # one bone per cliff plant (dry run of the builder)
PREVIEW = dict(target=(0, 0, 10), ortho=34, pitch=20, shots=[])


def build(K):
    B.build_karst_tall(K)


CLIPS = B.karst_clips(BONES)

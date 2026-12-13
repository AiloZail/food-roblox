# เปลญวนระหว่างมะพร้าว — builder in thaiseaside.py (ref: design/refs/land/T-thai-seaside.jpg)
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import thaiseaside as B

NAME = 'Hammock'
PALETTE, GLOW = B.PALETTE, B.GLOW
STUDS = B.STUDS
BONES = B.ham_bones()
PREVIEW = dict(target=(0, 0, 2.0), ortho=5.5, pitch=20, shots=[])


def build(K):
    B.build_hammock(K)


CLIPS = B.sway([('hammock', 2.5), ('pacrown', 2.0), ('pbcrown', 2.0)])

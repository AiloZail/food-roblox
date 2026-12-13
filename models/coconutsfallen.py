# มะพร้าวหล่นกับทางมะพร้าวแห้ง — builder in palms.py (ref: design/refs/land/M-palms.jpg, bottom middle)
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import palms as B

NAME = 'CoconutsFallen'
STUDS, PALETTE, GLOW = B.STUDS, B.PALETTE, B.GLOW
BONES = [('root', (0, 0, 0), (0, 0, 0.3), None), ('nuts', (0, 0, 0), (0, 0, 0.3), 'root'),
         ('frond', (0.2, -0.3, 0.05), (1.0, 0.1, 0.05), 'root')]
PREVIEW = dict(target=(0.5, 0, 0.2), ortho=3.4, pitch=30, shots=[])


def build(K):
    B.build_fallen(K)




def idle(f, L=120):   # a gust lifts the dry frond's tip off the sand and lets it drop; the nuts sit still
    from idlekit import gust, wave
    deg = gust(f, L, 4, at=0.3, width=0.4) + gust(f, L, 3, at=0.75, width=0.2) + wave(f, L, 1, 3) + 1
    x, y = 1.8, 0.8
    r = (x * x + y * y) ** 0.5
    return {'frond': (deg * y / r, -deg * x / r, 0)}


CLIPS = {'Idle': (120, idle)}

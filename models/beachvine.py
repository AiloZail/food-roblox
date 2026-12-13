# ผักบุ้งทะเล — builder in jungle.py (ref: design/refs/land/N-jungle.jpg)
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import jungle as B

NAME = 'BeachVine'
STUDS, PALETTE, GLOW = B.STUDS, B.PALETTE, B.GLOW


class _DryRun:   # learn where the builder puts the flowers (seeded random), one bone each
    span = box = limb = staticmethod(lambda *a, **k: None)


B.build_vine(_DryRun)
BONES = [('root', (0, 0, 0), (0, 0, 0.3), None), ('vine', (0, 0, 0), (0, 0, 0.3), 'root')] + \
    [(f'flower{i + 1}', p, (p[0], p[1], p[2] + 0.2), 'vine') for i, p in enumerate(B.VINE_FLOWERS)]
PREVIEW = dict(target=(0, 0, 0.1), ortho=4.5, pitch=16, shots=[])


def build(K):
    B.build_vine(K)




def idle(f, L=120):   # each flower nods on its stalk in the breeze, out of step; the runners stay flat on the sand
    import math
    ph = math.tau * f / L
    return {f'flower{i + 1}': (9 * math.sin(ph + i * 1.1), 7 * math.sin(2 * ph + i * 0.7), 0) for i in range(len(B.VINE_FLOWERS))}


CLIPS = {'Idle': (120, idle)}

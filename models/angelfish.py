# ปลาสินสมุทร (Pomacanthus imperator, emperor angelfish) — ref: r2-5-reeffish.jpeg (top row 4) · blue/yellow stripes, dark mask, yellow tail
import sys
sys.path.insert(0, 'D:/Roblox/food/models')
import fishkit as F, reeffish as RF

NAME = 'Angelfish'
STUDS = 2.57  # x2 game scale (sea life): real 0.3 m -> 6 x 0.3 / 0.70 modelled
PALETTE = dict(B1='3a6ad0', B2='2a3c9a', B3='1e2470', FN='f2cc20', FD='c89c10', YS='f4d82c', MK='1c2058', LB='7ab4e8', EY='1c1a22',
               WH='f4efe6', MO='2a2a50', S1='3a5ab8', S2='2a3c9a', LL='2a3c9a', GC='1e2470', OP='5a8ae0', IR='f0d040', BS='3a4aa8')
GLOW = set()
P = RF.deep(back='B2', side='B1', belly='B3', fin='FN', fin2='FD', wk=0.34, scales=[(-0.6, 'S2')],
            dorsal=[(-0.12, 0.22, 0.07)], anal=[(0.0, 0.22, 0.07)])
BONES = F.bones(P)
PREVIEW = dict(target=(0, 0, 0.32), ortho=1.1, shots=[('Dart', 8)], loop='Swim')


def build(K):
    F.build(K, P)
    for ya, yb, h, w, b in F.sections(P):                                          # yellow horizontal stripes
        a, e = max(ya, -0.15), min(yb, 0.22)
        if e - a > 0.01:
            for f in (-0.35, -0.05, 0.25, 0.6, 0.85):
                F.mark(K, P, a + 0.002, f, e - a - 0.004, 0.018, 'YS', 0.012)
    RF.band(K, P, -0.30, -0.215, 'LB', -0.4, 0.9, 0.012)                           # pale blue face
    RF.band(K, P, -0.245, -0.215, 'MK', -0.2, 1.0, 0.013)                          # dark mask through the eye
    RF.band(K, P, -0.19, -0.165, 'MK', -1.0, 0.95, 0.013)                          # dark shoulder bar
    RF.band(K, P, -0.12, 0.08, 'B3', -1.0, -0.55, 0.013)                           # dark belly patch


CLIPS = {'Idle': (40, lambda f: F.swim(f, L=40, amp=0.6)), 'Swim': (40, lambda f: F.swim(f, L=40, amp=0.6)), 'Dart': (48, F.dart)}

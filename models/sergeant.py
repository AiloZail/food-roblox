# ปลาสลิดหินลายเหลืองดำ (Abudefduf vaigiensis, sergeant major) — ref: r2-5-reeffish.jpeg (top row 1) · yellow back, silver belly, 5 black bars
import sys
sys.path.insert(0, 'D:/Roblox/food/models')
import fishkit as F, reeffish as RF

NAME = 'Sergeant'
STUDS = 1.29  # x2 game scale (sea life): real 0.15 m -> 6 x 0.15 / 0.70 modelled
PALETTE = dict(Y1='f0d43a', Y2='dcb81c', W1='dfe6ea', FN='cfd6dc', FD='9aa4ac', BK='1c1c20', EY='1c1a22', WH='f4efe6', MO='6a6a60',
               S1='eef2f4', S2='c9a618', LL='b8a040', GC='8a8a80', OP='e8ecee', IR='e8d870', BS='f6f8f8')
GLOW = set()
P = RF.deep(back='Y2', side='Y1', belly='W1', fin='FN', fin2='FD', wk=0.36,
            dorsal=[(-0.14 + i * 0.04, -0.11 + i * 0.04, 0.06) for i in range(9)])
BONES = F.bones(P)
PREVIEW = dict(target=(0, 0, 0.32), ortho=1.1, shots=[('Dart', 8)], loop='Swim')


def build(K):
    F.build(K, P)
    RF.band(K, P, -0.30, 0.20, 'W1', -1.0, -0.15, 0.006)                 # silver lower half
    for y in (-0.17, -0.09, -0.01, 0.07, 0.15):
        RF.band(K, P, y, y + 0.022, 'BK', -0.55, 1.0, 0.014)
    for i in range(9):                                                   # yellow tips on the spiny dorsal
        ya = -0.14 + i * 0.04
        zb = P['zc'] + P['hat'](ya) - 0.01 + 0.06
        K.span(ya, ya + 0.03, -0.011, 0.011, zb - 0.012, zb, 'Y1', F.bone_at(P, ya))


CLIPS = {'Idle': (32, lambda f: F.swim(f, L=32, amp=0.7)), 'Swim': (32, lambda f: F.swim(f, L=32, amp=0.7)), 'Dart': (48, F.dart)}

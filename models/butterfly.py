# ปลาผีเสื้อ (Chaetodon, butterflyfish) — ref: r2-5-reeffish.jpeg (top row 2) · bright yellow, black eye bar edged white, pointed snout
import sys
sys.path.insert(0, 'D:/Roblox/food/models')
import fishkit as F, reeffish as RF

NAME = 'Butterfly'
STUDS = 1.2  # x2 game scale (sea life): real 0.15 m -> 6 x 0.15 / 0.75 modelled (snout)
PALETTE = dict(Y1='f6d82c', Y2='e8c018', Y3='f8e88a', FN='f2cc20', FD='c89c10', BK='1c1c20', W1='f4f2ea', EY='1c1a22', WH='f4efe6',
               MO='3a3020', S1='f8e070', S2='d8b010', LL='d8b420', GC='c8a010', OP='f8e680', IR='f4f0e0', BS='faf0b8')
GLOW = set()
P = RF.deep(back='Y2', side='Y1', belly='Y3', fin='FN', fin2='FD')
BONES = F.bones(P)
PREVIEW = dict(target=(0, 0, 0.32), ortho=1.1, shots=[('Dart', 8)], loop='Swim')


def build(K):
    F.build(K, P)
    zc = P['zc']
    K.span(-0.36, -0.30, -0.018, 0.018, zc - 0.02, zc + 0.012, 'Y2', 'body')       # pointed snout for picking at coral
    K.span(-0.362, -0.355, -0.01, 0.01, zc - 0.012, zc + 0.002, 'MO', 'body')
    RF.band(K, P, -0.255, -0.215, 'BK', -0.9, 1.0, 0.012)                          # eye bar
    RF.band(K, P, -0.215, -0.19, 'W1', -0.8, 0.9, 0.012)
    for i in range(10):                                                            # faint diagonal ray lines on the flank
        y = -0.15 + i * 0.03
        F.mark(K, P, y, -0.2 + (i % 3) * 0.25, 0.008, 0.08, 'Y2', 0.009)


def peck(f):   # hovers and pecks at the coral: head nods, fins scull
    g = F.swim(f, L=36, amp=0.5)
    g['body'] = (8 * max(0, F.S(F.TAU * f / 18)), 0, g['body'][2])
    return g


CLIPS = {'Idle': (36, peck), 'Swim': (36, peck), 'Dart': (48, F.dart)}

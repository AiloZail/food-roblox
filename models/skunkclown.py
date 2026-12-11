# ปลาการ์ตูนส้มขาวลายเดียว (Amphiprion akallopisos, skunk clownfish) — ref: r2-5b-skunk-turnaround.png + r2-5 (bottom row 2) · orange, one white stripe along the back
import sys
sys.path.insert(0, 'D:/Roblox/food/models')
import fishkit as F, reeffish as RF

NAME = 'SkunkClown'
STUDS = 0.83  # x2 game scale (sea life): real 0.10 m -> 6 x 0.10 / 0.72 modelled
PALETTE = dict(O1='f08a30', O2='e07020', O3='f6a860', FN='f08a30', FD='c86818', W1='f8f6f0', EY='1c1a22', WH='f4efe6',
               MO='a04a10', S1='f6a050', S2='d06818', LL='d87020', GC='b85a10', OP='f8a058', IR='f0c060', BS='f8c090')
GLOW = set()
P = RF.oval(back='O2', side='O1', belly='O3', fin='FN', fin2='FD')
BONES = F.bones(P)
PREVIEW = dict(target=(0, 0, 0.26), ortho=1.1, shots=[('Dart', 8)], loop='Idle')


def build(K):
    F.build(K, P)
    zc = P['zc']
    # the single white stripe: snout tip along the top of the back to the tail base, and up the dorsal fin base
    K.span(-0.31, -0.26, -0.012, 0.012, zc + 0.03, zc + 0.05, 'W1', 'body')
    for ya, yb, h, w, b in F.sections(P):
        if yb <= -0.26 or ya >= 0.27:
            continue
        a, e = max(ya, -0.26), min(yb, 0.27)
        K.span(a, e, -0.014, 0.014, zc + h, zc + h + 0.008, 'W1', b)
    for ya, yb, hgt in P['dorsal']:
        K.span(ya, yb, -0.0125, 0.0125, zc + P['hat'](ya) - 0.01, zc + P['hat'](ya) + 0.008, 'W1', F.bone_at(P, ya))


def hover(f):
    g = F.swim(f, L=20, amp=0.5)
    g['root_loc'] = (0, 0.01 * F.S(F.TAU * f / 40), 0.012 * F.S(F.TAU * f / 20))
    return g


CLIPS = {'Idle': (40, hover), 'Swim': (40, hover), 'Dart': (48, F.dart)}

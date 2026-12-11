# ปลาอินทรี (Scomberomorus commerson) — ref: design/refs/sea/models/r2-3-deep.jpeg (row 5) · blue-grey back, silver, wavy vertical bars, lunate tail, finlets
import sys
sys.path.insert(0, 'D:/Roblox/food/models')
import fishkit as F

NAME = 'KingMackerel'
STUDS = 5.94  # x2 game scale (catch items): real 1.0 m -> 6 x 1.0 / 1.01 modelled
PALETTE = dict(K1='aebfcc', K2='4e6c86', K3='e3eaee', FN='5c7892', FD='3c5268', EY='1c1a22', WH='f4f6f6', MO='3a4a58',
               S1='c8d4dc', S2='98acbb', LL='6a8196', GC='3c5268', OP='c4d2dc', IR='dfe6ea', BS='f2f6f8', WB='6f8698')
GLOW = set()
PROF = [(-0.48, 0.03), (-0.42, 0.065), (-0.34, 0.09), (-0.22, 0.105), (-0.06, 0.11), (0.10, 0.10), (0.22, 0.075), (0.31, 0.045), (0.37, 0.03)]
P = dict(zc=0.24, prof=PROF, wk=0.6, back='K2', side='K1', belly='K3', fin='FN', fin2='FD', t1=0.04, t2=0.28,
         pecw=0.068, pecy=-0.30, eye=(-0.39, 0.265, 0.02), eyew=0.035, caudal=(0.16, 0.20), fork=1.4,
         dorsal=[(-0.24 + i * 0.03, -0.22 + i * 0.03, 0.05) for i in range(8)] + [(0.06, 0.13, 0.07)]
                + [(0.17 + i * 0.03, 0.185 + i * 0.03, 0.025) for i in range(4)],
         anal=[(0.08, 0.14, 0.06)] + [(0.17 + i * 0.03, 0.185 + i * 0.03, 0.022) for i in range(4)],
         gill=-0.32, op=0.015, scales=[(-0.6, 'S1'), (-0.1, 'S2')], sstep=0.05, web=1, keel=1, pelvic=(-0.22, -0.18), vent=0.06)
P['hat'] = F.hat_from(PROF)
BONES = F.bones(P)
PREVIEW = dict(target=(0, -0.05, 0.24), ortho=1.6, shots=[('Dart', 8)], loop='Swim')


def build(K):
    F.build(K, P)
    # thin wavy vertical bars: three short pieces per bar, each nudged along the body so the bar wiggles
    for i in range(13):
        y = -0.20 + i * 0.035
        for f, dy in ((-0.2, 0.0), (0.12, 0.008), (0.36, -0.004), (0.62, 0.006)):
            F.mark(K, P, y + dy, f, 0.01, 0.07 if f < 0.5 else 0.05, 'WB', 0.011)


def fast(f):   # open-water speedster: stiff body, quick tail
    return F.swim(f, L=24, amp=0.6)


CLIPS = {'Idle': (24, fast), 'Swim': (24, fast), 'Dart': (48, F.dart)}

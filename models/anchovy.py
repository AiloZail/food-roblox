# ปลากะตัก (Stolephorus, anchovy) — ref: r2-5-reeffish.jpeg (bottom row 5) · ONE small slim silver fish.
# The school is made in the sea by code (many copies, each swims and scatters on its own) — user 2026-12-10
# "ปลามันต้องแยกเป็นตัวๆไหมอะ": the first version baked 11 fish into one model.
import sys
sys.path.insert(0, 'D:/Roblox/food/models')
import fishkit as F

NAME = 'Anchovy'
STUDS = 0.75  # x2 game scale (sea life): real 0.08 m -> 6 x 0.08 / 0.64 modelled
PALETTE = dict(A1='c8d0d8', A2='7a8a9c', A3='eef2f6', FN='b4bec8', FD='8a96a2', SB='e8eef4', EY='1c1a22', WH='f4f6f8', MO='4a5560',
               S1='dde3e9', S2='96a4b2', LL='5a6a7a', GC='6a7886', OP='d4dce4', IR='e8ecf0', BS='f6f8fa')
GLOW = set()
PROF = [(-0.32, 0.03), (-0.27, 0.06), (-0.18, 0.075), (-0.06, 0.08), (0.06, 0.075), (0.16, 0.06), (0.22, 0.04), (0.26, 0.03)]
P = dict(zc=0.2, prof=PROF, wk=0.6, back='A2', side='A1', belly='A3', fin='FN', fin2='FD', t1=0.04, t2=0.20,
         pecw=0.05, pecy=-0.20, eye=(-0.26, 0.215, 0.018), eyew=0.03, caudal=(0.12, 0.10), fork=1.4,
         dorsal=[(-0.02, 0.05, 0.04)], anal=[(0.10, 0.16, 0.03)],
         gill=-0.20, op=0.025, scales=[(-0.6, 'S1')], sstep=0.04, pelvic=(-0.06, -0.03), vent=0.1)
P['hat'] = F.hat_from(PROF)
BONES = F.bones(P)
PREVIEW = dict(target=(0, 0, 0.2), ortho=0.9, shots=[('Dart', 8)], loop='Swim')


def build(K):
    F.build(K, P)
    # the bright silver side stripe anchovies are known by
    for ya, yb, h, w, b in F.sections(P):
        a, e = max(ya, -0.24), min(yb, 0.22)
        if e - a > 0.01:
            F.mark(K, P, a + 0.002, 0.05, e - a - 0.004, 0.02, 'SB', 0.012)


CLIPS = {'Idle': (20, lambda f: F.swim(f, L=20, amp=0.8)), 'Swim': (20, lambda f: F.swim(f, L=20, amp=0.8)), 'Dart': (48, F.dart)}

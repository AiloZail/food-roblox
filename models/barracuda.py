# ปลาสาก (Sphyraena barracuda / jello) — ref: design/refs/sea/models/r2-3-deep.jpeg (row 4) · long silver, dark bars, toothy pointed jaw
import sys
sys.path.insert(0, 'D:/Roblox/food/models')
import fishkit as F

NAME = 'Barracuda'
STUDS = 6.0  # x2 game scale (catch items): real 1.0 m -> 6 x 1.0 / 1.0 modelled
PALETTE = dict(B1='c9d0d4', B2='8c979e', B3='eef1f2', FN='a9b3b8', FD='6f7a80', EY='1c1a22', WH='f4f6f6', MO='4c5458',
               S1='dde2e4', S2='b3bcc1', LL='7d878d', GC='5f686e', OP='d6dcdf', IR='e4e8e8', BS='f8f9f9', BR='3c444a', TH='fafaf4')
GLOW = set()
PROF = [(-0.50, 0.025), (-0.44, 0.05), (-0.36, 0.07), (-0.24, 0.085), (-0.08, 0.09), (0.08, 0.085), (0.20, 0.07), (0.30, 0.05), (0.36, 0.035)]
P = dict(zc=0.22, prof=PROF, wk=0.75, back='B2', side='B1', belly='B3', fin='FN', fin2='FD', t1=0.0, t2=0.26,
         pecw=0.068, pecy=-0.30, eye=(-0.40, 0.235, 0.018), eyew=0.03, caudal=(0.14, 0.13), fork=1.2,
         dorsal=[(-0.10, -0.02, 0.07), (0.16, 0.22, 0.06)], anal=[(0.17, 0.23, 0.05)],
         gill=-0.33, op=0.025, scales=[(-0.6, 'S1'), (-0.1, 'S2')], sstep=0.05, pelvic=(-0.08, -0.03), vent=0.12)
P['hat'] = F.hat_from(PROF)
BONES = F.bones(P)
PREVIEW = dict(target=(0, -0.05, 0.22), ortho=1.6, shots=[('Dart', 8)], loop='Swim')


def build(K):
    F.build(K, P)
    zc = P['zc']
    # jutting lower jaw + a row of teeth on each side of the gape
    K.span(-0.53, -0.47, -0.018, 0.018, zc - 0.035, zc - 0.02, 'B2', 'body')
    for i in range(4):
        y = -0.505 + i * 0.022
        for sx in (1, -1):
            K.span(y, y + 0.008, 0.014 * sx, 0.021 * sx, zc - 0.02, zc - 0.008, 'TH', 'body')
    # dark angled bars along the upper flank (2 steps = a slant), spots low down
    for i in range(12):
        y = -0.22 + i * 0.04
        F.mark(K, P, y, 0.18, 0.014, 0.022, 'BR', 0.011)
        F.mark(K, P, y + 0.01, 0.38, 0.014, 0.02, 'BR', 0.011)
        F.mark(K, P, y + 0.018, 0.62, 0.012, 0.03, 'BR', 0.011)
        if i % 2:
            F.mark(K, P, y + 0.02, -0.4, 0.012, 0.012, 'B2', 0.011)


def cruise(f):   # patrolling: long slow body wave
    return F.swim(f, L=44, amp=0.7)


CLIPS = {'Idle': (44, cruise), 'Swim': (44, cruise), 'Dart': (48, F.dart)}

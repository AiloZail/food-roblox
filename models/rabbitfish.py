# ปลาสลิดหินทะเล (Siganus canaliculatus) — ref: design/refs/sea/models/r2-1-lagoon.jpeg (row 4) · olive-brown, small white spots, long spiny dorsal
import sys
sys.path.insert(0, 'D:/Roblox/food/models')
import fishkit as F

NAME = 'Rabbitfish'
STUDS = 1.83  # x2 game scale (catch items, user 2026-12-10 "เล็ก B x2"): real 0.25 m -> 3 studs/m x2 = 6 x 0.25 / 0.82 modelled
PALETTE = dict(O1='8f8a52', O2='6c6a3a', O3='cbc49a', FN='b9aa72', FD='857a48', EY='1c1a22', WH='f4efe6', MO='4a4426',
               S1='a8a26c', S2='7d7944', S3='5c5a30', LL='5e5a30', GC='4e4a26', OP='a29c62', IR='d8c27a', BS='ddd6b0', SW='f1ecd6')
GLOW = set()
PROF = [(-0.34, 0.05), (-0.30, 0.11), (-0.24, 0.17), (-0.14, 0.21), (-0.02, 0.22), (0.10, 0.20), (0.20, 0.14), (0.27, 0.08), (0.32, 0.05)]
P = dict(zc=0.32, prof=PROF, wk=0.42, back='O2', side='O1', belly='O3', fin='FN', fin2='FD', t1=0.04, t2=0.24,
         pecw=0.09, pecy=-0.20, eye=(-0.275, 0.36, 0.02), eyew=0.05, caudal=(0.16, 0.15), fork=0.3,
         dorsal=[(-0.20 + i * 0.04, -0.17 + i * 0.04, 0.09 - 0.003 * i) for i in range(10)],
         anal=[(0.02, 0.18, 0.06), (-0.06, -0.03, 0.05)],
         gill=-0.20, op=0.035, scales=[(-0.6, 'S1'), (-0.1, 'S2'), (0.75, 'S3')], sstep=0.04, web=1, pelvic=(-0.17, -0.12), vent=0.04)
P['hat'] = F.hat_from(PROF)
BONES = F.bones(P)
PREVIEW = dict(target=(0, 0, 0.32), ortho=1.3, shots=[('Dart', 8)], loop='Swim')


def build(K):
    F.build(K, P)
    # small white spots scattered over the flanks (offset grid so they miss the scale bricks)
    for i in range(14):
        y = -0.20 + i * 0.032
        for j, f in enumerate((-0.5, -0.15, 0.12, 0.36, 0.62)):
            jy, jz = ((i * 7 + j * 3) % 5) * 0.004, ((i * 3 + j * 5) % 3 - 1) * 0.05
            if (i + j) % 2 == 0 and y < 0.24:
                F.mark(K, P, y + jy, f + jz, 0.009, 0.009, 'SW', 0.011)


def graze(f):   # nibbling seagrass: head dips, tail sculls slowly
    g = F.swim(f, L=40, amp=0.6)
    g['root_loc'] = (0, 0, 0.015 * F.S(F.TAU * f / 20))
    return g


CLIPS = {'Idle': (40, graze), 'Swim': (40, graze), 'Dart': (48, F.dart)}

# ปลากะพงแดง (Lutjanus argentimaculatus) — ref: design/refs/sea/models/r2-2-reef.jpeg (row 5)
import os, sys, math
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)) if '__file__' in globals() else 'D:/Roblox/food/models')
sys.path.insert(0, 'D:/Roblox/food/models')
import fishkit as F

NAME = 'Snapper'
STUDS = 3.83  # x2 game scale for small/handheld/catch items (user 2026-12-10 picked B: "เหมือนเราไปเที่ยวเมืองมด"); real-scale value was 1.915:real scale: ~3 studs per real metre = in-game R15 body 5.16 studs as a 1.7 m adult, 0.6 m adult (user: "ต้องขนาดให้สมจริงๆด้วยนะ", "ให้เทียบกับขนาดของตัวในเกมนะ")
PALETTE = dict(R1='e8683f', R2='c64b2f', R3='f6ab80', FN='f07c4e', FD='c4553a', EY='1c1a22', WH='f4efe6', MO='6e2418',
               S1='ea9364', S2='d35a36', S3='a93d25', LL='9e3a24', GC='8f2f1f', OP='f28a5e', IR='e2a83e', BS='fbc9a4')
GLOW = set()
PROF = [(-0.42, 0.05), (-0.37, 0.11), (-0.30, 0.16), (-0.20, 0.19), (-0.08, 0.20), (0.04, 0.18), (0.14, 0.13), (0.22, 0.08), (0.28, 0.05)]
P = dict(zc=0.32, prof=PROF, wk=0.5, back='R2', side='R1', belly='R3', fin='FN', fin2='FD', t1=0.02, t2=0.20,
         pecw=0.104, pecy=-0.22, eye=(-0.335, 0.355, 0.034), eyew=0.055, caudal=(0.20, 0.15), fork=0.6,
         dorsal=[(-0.22 + i * 0.04, -0.19 + i * 0.04, 0.10 - 0.004 * i) for i in range(8)] + [(0.10, 0.20, 0.07)],
         anal=[(0.06, 0.18, 0.06), (-0.12, -0.04, 0.05)],
         gill=-0.255, scales=[(-0.6, 'S1'), (-0.12, 'S2'), (0.08, 'S2'), (0.7, 'S3')], sstep=0.04, web=1, pelvic=(-0.19, -0.13), vent=0.05)
P['hat'] = F.hat_from(PROF)
BONES = F.bones(P)
PREVIEW = dict(target=(0, 0, 0.32), ortho=1.5, shots=[('Dart', 8)], loop='Swim')


def build(K):
    F.build(K, P)


CLIPS = {'Idle': (36, F.swim), 'Swim': (36, F.swim), 'Dart': (48, F.dart)}

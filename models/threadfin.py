# ปลาทรายแดง (Nemipterus hexodon) — ref: design/refs/sea/models/r2-3-deep.jpeg (row 3) · pink, yellow stripes, yellow fins, upper tail filament
import sys
sys.path.insert(0, 'D:/Roblox/food/models')
import fishkit as F

NAME = 'Threadfin'
STUDS = 1.76  # x2 game scale (catch items): real 0.25 m -> 6 x 0.25 / 0.85 modelled (filament extra)
PALETTE = dict(P1='f08c8c', P2='e06a72', P3='f8c6bc', FN='f2c531', FD='d19a18', EY='1c1a22', WH='f4efe6', MO='a8424a',
               S1='f3a39c', S3='c95560', LL='c84e58', GC='b8434e', OP='f6a6a0', IR='f2c74a', BS='fbd8d0', YS='f6d44c')
GLOW = set()
PROF = [(-0.36, 0.05), (-0.31, 0.10), (-0.24, 0.13), (-0.12, 0.145), (0.0, 0.14), (0.12, 0.12), (0.20, 0.09), (0.27, 0.06), (0.31, 0.045)]
P = dict(zc=0.28, prof=PROF, wk=0.45, back='P2', side='P1', belly='P3', fin='FN', fin2='FD', t1=0.04, t2=0.22,
         pecw=0.07, pecy=-0.22, eye=(-0.285, 0.31, 0.024), eyew=0.04, caudal=(0.18, 0.17), fork=1.2,
         dorsal=[(-0.22, 0.20, 0.06)], anal=[(0.04, 0.20, 0.05)],
         gill=-0.20, op=0.035, scales=[(-0.6, 'S1'), (0.75, 'S3')], sstep=0.04, pelvic=(-0.20, -0.15), vent=0.02)
P['hat'] = F.hat_from(PROF)
BONES = F.bones(P)
PREVIEW = dict(target=(0, 0.05, 0.28), ortho=1.3, shots=[('Dart', 8)], loop='Swim')


def build(K):
    F.build(K, P)
    zc = P['zc']
    # yellow stripes nose to tail base, one section at a time (they follow the stepped body)
    for ya, yb, h, w, b in F.sections(P):
        a, e = max(ya, -0.19), min(yb, 0.26)
        for f in (-0.32, 0.02, 0.52):
            if e - a > 0.01:
                F.mark(K, P, a + 0.002, f, e - a - 0.004, 0.014, 'YS', 0.012)
    # the long trailing filament off the upper tail lobe
    y0 = PROF[-1][0]
    L, H = P['caudal']
    K.span(y0 + L, y0 + L + 0.06, -0.008, 0.008, zc + H - 0.016, zc + H, 'FN', 'tail2')
    K.span(y0 + L + 0.06, y0 + L + 0.13, -0.006, 0.006, zc + H, zc + H + 0.012, 'FN', 'tail2')
    # yellow snout stripe under the eye
    F.mark(K, P, -0.30, -0.2, 0.06, 0.01, 'YS', 0.012)


CLIPS = {'Idle': (32, lambda f: F.swim(f, L=32)), 'Swim': (32, lambda f: F.swim(f, L=32)), 'Dart': (48, F.dart)}

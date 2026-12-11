# ฉลามครีบดำ (Carcharhinus melanopterus, blacktip reef shark) — ref: r2-6-bigsea.jpeg (row 3) · pale blue-grey, white belly, black fin tips
import sys
sys.path.insert(0, 'D:/Roblox/food/models')
import sharkkit as SK, fishkit as F

NAME = 'Blacktip'
STUDS = 8.0  # x2 game scale (sea life): real 1.4 m -> 6 x 1.4 / 1.05 modelled
PALETTE = dict(B1='a8bccc', B2='8aa0b4', WB='f2f4f4', FN='9cb2c4', BT='1c1c22', GS='6a7e90', EY='1c1a22', WH='f4f6f8', MO='4a5866',
               LN='c4d2dc')
GLOW = set()
PROF = [(-0.52, 0.03), (-0.46, 0.06), (-0.36, 0.085), (-0.22, 0.10), (-0.08, 0.10), (0.06, 0.085), (0.18, 0.06), (0.28, 0.04),
        (0.36, 0.028)]
P = dict(zc=0.3, prof=PROF, wk=0.85, back='B2', side='B1', belly='WB', fin='FN', tip='BT', t1=0.06, t2=0.22,
         pec=(-0.24, 0.22, 0.14), pecx=0.07, eye=(-0.42, 0.025), gills=[-0.33, -0.31, -0.29, -0.27, -0.25],
         dorsals=[((-0.16, 0.02), 0.15, 6), ((0.20, 0.25), 0.04, 2)], lows=[((0.02, 0.08), 0.05, 2), ((0.22, 0.26), 0.035, 2)],
         caudal=(0.22, 0.17, 0.10))
BONES = SK.bones(P)
PREVIEW = dict(target=(0, 0, 0.3), ortho=1.4, shots=[('Dart', 8)], loop='Swim')


def build(K):
    SK.build(K, P)
    zc = P['zc']
    # pale flank streak (the white "hip" band of the blacktip), mouth line, nostrils
    for sx in (1, -1):
        for ya, yb, h, w, b in SK.sections(P):
            if -0.08 <= ya < 0.18:
                K.span(ya, yb, w * sx, (w + 0.008) * sx, zc - 0.25 * h + 0.004, zc - 0.05 * h, 'LN', b)
        K.span(-0.48, -0.40, 0.045 * sx, 0.053 * sx, zc - 0.035, zc - 0.03, 'MO', 'body')
        K.span(-0.505, -0.495, 0.012 * sx, 0.02 * sx, zc - 0.02, zc - 0.012, 'MO', 'body')


def swim(f):
    return SK.cruise(f, L=48, amp=0.8)


CLIPS = {'Idle': (48, swim), 'Swim': (48, swim), 'Dart': (48, F.dart)}

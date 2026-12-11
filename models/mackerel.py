# ปลาทู (Rastrelliger kanagurta) — ref: design/refs/sea/models/r2-2-reef.jpeg (row 4)
import sys, math
sys.path.insert(0, 'D:/Roblox/food/models')
import fishkit as F

NAME = 'Mackerel'
STUDS = 1.916  # x2 game scale for small/handheld/catch items (user 2026-12-10 picked B: "เหมือนเราไปเที่ยวเมืองมด"); real-scale value was 0.958:real scale: ~3 studs per real metre = in-game R15 body 5.16 studs as a 1.7 m adult, 0.3 m (user: "ต้องขนาดให้สมจริงๆด้วยนะ", "ให้เทียบกับขนาดของตัวในเกมนะ")
PALETTE = dict(G1='bcd6cf', G2='3f6f68', G3='e4ecec', ST='24463f', FN='f2c531', FD='c99a1a', EY='1c1a22', WH='f4efe6', MO='4a5a5a',
               BD='8fa9a5', LL='7f9f98', GC='2f5550', OP='d3e3df', IR='ece0a0', BS='f4f8f8')
GLOW = set()
PROF = [(-0.46, 0.04), (-0.40, 0.08), (-0.32, 0.12), (-0.20, 0.14), (-0.06, 0.14), (0.08, 0.12), (0.18, 0.09), (0.26, 0.05), (0.32, 0.03)]
P = dict(zc=0.28, prof=PROF, wk=0.6, back='G2', side='G1', belly='G3', fin='FN', fin2='FD', t1=0.04, t2=0.22,
         pecw=0.087, pecy=-0.30, eye=(-0.37, 0.31, 0.026), eyew=0.045, caudal=(0.16, 0.17), fork=1.2,
         dorsal=[(-0.18, -0.06, 0.07), (0.06, 0.12, 0.06)] + [(0.15 + i * 0.03, 0.165 + i * 0.03, 0.025) for i in range(3)],
         anal=[(0.06, 0.12, 0.05)] + [(0.15 + i * 0.03, 0.165 + i * 0.03, 0.022) for i in range(3)],
         gill=-0.34, op=0.04, scales=[(-0.6, 'BD'), (-0.15, 'BD')], sstep=0.05, keel=1, pelvic=(-0.25, -0.21), vent=0.055)
P['hat'] = F.hat_from(PROF)
BONES = F.bones(P)
PREVIEW = dict(target=(0, 0, 0.28), ortho=1.5, shots=[('Dart', 8)], loop='Swim')


def build(K):
    F.build(K, P)
    # wavy dark bars over the back (stand 0.01 proud), on the bone of their section
    zc = P['zc']
    for i in range(12):
        y = -0.30 + i * 0.045
        h = P['hat'](y); w = h * P['wk']
        b = F.bone_at(P, y)
        for sx in (1, -1):
            K.span(y, y + 0.018, w * sx, (w + 0.008) * sx, zc + 0.1 * h, zc + 0.45 * h, 'ST', b)
            K.span(y + 0.01, y + 0.028, 0.75 * w * sx, (0.75 * w + 0.008) * sx, zc + 0.45 * h, zc + h, 'ST', b)
        K.span(y, y + 0.018, -0.75 * w - 0.004, 0.75 * w + 0.004, zc + h, zc + h + 0.006, 'ST', b)


def idle(f):
    return F.swim(f, L=28)


CLIPS = {'Idle': (28, idle), 'Swim': (28, idle), 'Dart': (48, F.dart)}

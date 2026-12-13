# ลูกค้า: ยาย (grandmother) — ref: B-stud-people.jpeg top-right · grey hair in a bun, cream flower-print blouse, maroon
# patterned pha sin (sarong), woven basket bag, sandals
import sys
sys.path.insert(0, 'D:/Roblox/food/models')
import os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))  # any machine: peoplekit sits beside this file
import peoplekit as H

NAME = 'CustGranny'
STUDS = 5.5  # customers match the R15 avatar (~5.2 studs tall), see peoplekit.py
PALETTE = dict(H.FACEPAL, SK='c89060', S2='a8744a', WR='9a6a44', HR='a8a8ac', H2='c8c8cc', H3='8a8a90', SH='f4e8d0', S3='e0d0b0',
               FR='e88a8a', FB='8ab0d8', FY='e8c060', SR='8a2a3a', SG='d8a040', S4='6a1e2c', BK='d8b47a', B2='b8945a', FF='6a4a30', FS='3a2a20')
GLOW = set()
BONES = H.bones()
P = dict(H.FACEROLES, skin='SK', skin2='S2', hand='SK', legk='SK', head='SK', shirt='SH', shirt2='S3', pants='SR', pants2='S4',
         shoe='FF', strap='FS', pants_z=None, sleeve_z=0.44, lid='S2', brow='H3')
PREVIEW = H.PREVIEW
SCALES = H.SCALES
NOSTUD = H.FACE_KEYS | {'SK', 'S2', 'WR'}


def build(K):
    span = K.span
    H.body(K, P)
    H.faces(K, P)
    for sx in (1, -1):   # wrinkles, ears
        span(H.FACE_Y - 0.003, H.FACE_Y + 0.01, 0.07 * sx - 0.035, 0.07 * sx + 0.035, 0.8, 0.808, 'WR', 'head')
        span(H.FACE_Y - 0.003, H.FACE_Y + 0.01, 0.12 * sx - 0.012, 0.12 * sx + 0.012, 0.7, 0.72, 'WR', 'head')
        span(-0.03, 0.03, 0.17 * sx, 0.185 * sx, 0.7, 0.78, 'S2', 'head')
    # grey hair swept back + bun on the back of the head
    span(-0.17, 0.18, -0.18, 0.18, 0.88, 0.95, 'HR', 'head')
    span(-0.13, 0.15, -0.14, 0.14, 0.95, 0.97, 'H2', 'head')
    for sx in (1, -1):
        span(-0.1, 0.18, 0.17 * sx, 0.186 * sx, 0.76, 0.88, 'HR', 'head')
    span(0.16, 0.18, -0.17, 0.17, 0.7, 0.88, 'HR', 'head')
    span(0.1, 0.26, -0.08, 0.08, 0.9, 1.06, 'H2', 'head')
    span(0.12, 0.24, -0.1, 0.1, 0.92, 1.04, 'HR', 'head')
    span(0.14, 0.22, -0.11, 0.11, 0.95, 1.01, 'H3', 'head')
    # blouse buttons and flower print
    for z in (0.38, 0.44, 0.5):
        span(-0.099, -0.095, -0.008, 0.008, z, z + 0.014, 'S3', 'hips')
    H.flowers(K, [(-0.1, 0.52), (0.09, 0.47), (-0.06, 0.4), (0.12, 0.38)], -0.095, 'FR', 'FY', 'hips', 0.016)
    H.flowers(K, [(-0.03, 0.5), (0.04, 0.37)], -0.095, 'FB', 'FY', 'hips', 0.014)
    H.flowers(K, [(-0.08, 0.48), (0.07, 0.4)], 0.095, 'FR', 'FY', 'hips', 0.016, d=1)
    # pha sin: long tube on the hips (feet show below), gold border and diamond rows
    span(-0.115, 0.115, -0.17, 0.17, 0.1, 0.36, 'SR', 'hips')
    span(-0.118, 0.118, -0.173, 0.173, 0.1, 0.125, 'SG', 'hips')
    for row, z in enumerate((0.17, 0.24, 0.31)):
        for i in range(5):
            x = -0.14 + i * 0.07 + (0.035 if row % 2 else 0)
            if abs(x) > 0.15:
                continue
            span(-0.12, -0.115, x - 0.014, x + 0.014, z - 0.006, z + 0.006, 'SG', 'hips')
            span(-0.12, -0.115, x - 0.006, x + 0.006, z - 0.014, z + 0.014, 'SG', 'hips')
            span(0.115, 0.12, x - 0.014, x + 0.014, z - 0.006, z + 0.006, 'S4', 'hips')
    # woven basket bag hanging from the left hand
    for i, (z0, z1, k) in enumerate(((0.08, 0.12, 'BK'), (0.12, 0.16, 'B2'), (0.16, 0.2, 'BK'), (0.2, 0.235, 'B2'))):
        span(-0.08, 0.08, 0.27, 0.36, z0, z1, k, 'fore.L')
    K.limb((0.28, -0.05, 0.235), (0.22, 0.0, 0.29), 0.016, 0.016, 'B2', 'fore.L', 0.0)
    K.limb((0.35, 0.05, 0.235), (0.24, 0.0, 0.29), 0.016, 0.016, 'B2', 'fore.L', 0.0)


CLIPS = H.clips()

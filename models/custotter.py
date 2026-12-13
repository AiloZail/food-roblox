# ลูกค้า: นากใหญ่ขนเรียบ (smooth-coated otter) — ref: C-animals.jpeg top-left · brown fur, cream muzzle and belly, whiskers,
# straw hat, teal flower shirt, thick flat tail
import sys
sys.path.insert(0, 'D:/Roblox/food/models')
import os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))  # any machine: peoplekit sits beside this file
import peoplekit as H

NAME = 'CustOtter'
STUDS = 5.5  # customers match the R15 avatar (~5.2 studs tall), see peoplekit.py
PALETTE = dict(H.FACEPAL, FU='9a5e36', F2='7a4626', CR='f0d8b0', NO='2a1a16', WH='3a2a22', SH='3ab8b0', S3='2a9890', FR='e8405a',
               FY='f8d840', FG='3a9a40', HB='e0c078', HC='d4b468', HD='c8a050')
GLOW = set()
TAIL = [('tail1', (0, 0.08, 0.3), (0, 0.24, 0.16), 'hips'), ('tail2', (0, 0.24, 0.16), (0, 0.4, 0.06), 'tail1')]
BONES = H.bones(TAIL)
P = dict(H.FACEROLES, skin='FU', skin2='F2', hand='F2', legk='FU', head='FU', shirt='SH', shirt2='S3', pants='FU', pants2='F2',
         shoe='F2', strap=None, pants_z=None, sleeve_z=0.47, lid='F2', brow='NO')
PREVIEW = H.PREVIEW
SCALES = H.SCALES
NOSTUD = H.FACE_KEYS | {'CR', 'NO'}
MY = H.FACE_Y - 0.06   # muzzle front


def build(K):
    span = K.span
    H.body(K, P)
    H.faces(K, P, mouth_y=MY, mouth_z=0.665, eye_z=0.775, mouth_w=0.03)
    # muzzle, nose, whiskers, round ears
    span(MY, H.FACE_Y, -0.1, 0.1, 0.63, 0.73, 'CR', 'head')
    span(MY - 0.01, MY, -0.03, 0.03, 0.7, 0.73, 'NO', 'head')
    for sx in (1, -1):
        for dz in (0.0, 0.02):
            K.limb((0.07 * sx, MY + 0.01, 0.69 + dz), (0.2 * sx, MY - 0.02, 0.7 + dz * 1.6), 0.006, 0.006, 'WH', 'head', 0.0)
        span(-0.02, 0.04, 0.12 * sx, 0.17 * sx, 0.92, 0.95, 'F2', 'head')
    # cream belly below the shirt, cream chin
    span(-0.098, -0.095, -0.07, 0.07, 0.28, 0.34, 'CR', 'hips')
    span(H.FACE_Y - 0.002, H.FACE_Y, -0.12, 0.12, 0.6, 0.63, 'CR', 'head')
    H.strawhat(K, 'HB', 'HC', 'HD', z=0.92, r=0.25)
    # shirt print and open collar
    H.flowers(K, [(-0.1, 0.5), (0.1, 0.52), (-0.05, 0.38), (0.11, 0.38)], -0.095, 'FR', 'FY', 'hips')
    H.flowers(K, [(0.02, 0.46), (-0.11, 0.43)], -0.095, 'FY', 'FR', 'hips', 0.016)
    H.flowers(K, [(-0.06, 0.48), (0.08, 0.4)], 0.095, 'FR', 'FY', 'hips', d=1)
    span(-0.101, -0.095, -0.03, 0.03, 0.53, 0.58, 'CR', 'hips')
    # tail: thick at the root, flat and tapering
    K.limb((0, 0.08, 0.3), (0, 0.24, 0.16), 0.12, 0.08, 'FU', 'tail1', 0.03)
    K.limb((0, 0.24, 0.16), (0, 0.42, 0.05), 0.08, 0.05, 'F2', 'tail2', 0.02)


def tail(name, f, r):
    ph = H.TAU * f / (24 if name == 'Walk' else 48)
    r['tail1'] = (0, 0, 10 * H.S(ph))
    r['tail2'] = (0, 0, 14 * H.S(ph - 0.8))
    return r


CLIPS = H.clips(tail)

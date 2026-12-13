# ลูกค้า: ลุงชาวประมง (local fisherman) — ref: B-stud-people.jpeg top 2nd + the 3 mood poses · blue bucket hat, faded blue
# shirt with buttons and pockets, red-white checked pakama round the neck, patched navy shorts, sandals
import sys
sys.path.insert(0, 'D:/Roblox/food/models')
import os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))  # any machine: peoplekit sits beside this file
import peoplekit as H

NAME = 'CustFisher'
STUDS = 5.5  # customers match the R15 avatar (~5.2 studs tall), see peoplekit.py
PALETTE = dict(H.FACEPAL, SK='c68a54', S2='a87040', HR='1e1a1a', SH='5a7aaa', S3='46628e', BT='2e3e5a', PK='d83a3a', PW='f6f2ea',
               PA='34406a', P2='283258', PT='4a5a86', HT='4a6aa8', H2='3c5890', FF='5a3a22', FS='3a2414', WR='8a5a34')
GLOW = set()
BONES = H.bones()
P = dict(H.FACEROLES, skin='SK', skin2='S2', hand='SK', legk='SK', head='SK', shirt='SH', shirt2='S3', pants='PA', pants2='P2',
         shoe='FF', strap='FS', pants_z=0.16, sleeve_z=0.47, lid='S2', brow='HR')
PREVIEW = H.PREVIEW
SCALES = H.SCALES
NOSTUD = H.FACE_KEYS | {'SK', 'S2', 'WR'}


def build(K):
    span = K.span
    H.body(K, P)
    H.faces(K, P)
    for sx in (1, -1):
        span(-0.03, 0.03, 0.17 * sx, 0.185 * sx, 0.7, 0.78, 'S2', 'head')            # ears
        span(-0.12, 0.14, 0.17 * sx, 0.176 * sx, 0.8, 0.88, 'HR', 'head')            # hair under the hat
        span(H.FACE_Y - 0.004, H.FACE_Y + 0.01, 0.07 * sx - 0.04, 0.07 * sx + 0.03, 0.8, 0.815, 'HR', 'head')   # brows
    span(0.16, 0.166, -0.15, 0.15, 0.8, 0.88, 'HR', 'head')
    span(H.FACE_Y - 0.003, H.FACE_Y + 0.01, -0.05, -0.02, 0.715, 0.722, 'WR', 'head')   # smile line
    span(H.FACE_Y - 0.003, H.FACE_Y + 0.01, 0.02, 0.05, 0.715, 0.722, 'WR', 'head')
    # bucket hat: sloped brim (two steps), crown, top studs come from the stud faces
    span(-0.22, 0.22, -0.23, 0.23, 0.87, 0.895, 'H2', 'head')
    span(-0.2, 0.2, -0.21, 0.21, 0.895, 0.915, 'HT', 'head')
    span(-0.175, 0.175, -0.185, 0.185, 0.915, 1.03, 'HT', 'head')
    span(-0.15, 0.15, -0.16, 0.16, 1.03, 1.05, 'H2', 'head')
    for x, z in ((0.1, 0.96), (-0.06, 0.99), (0.13, 1.0)):                          # faded spots
        span(-0.177, -0.175, x - 0.018, x + 0.018, z - 0.014, z + 0.014, 'H2', 'head')
    # shirt: placket with buttons, two chest pockets, open collar
    span(-0.099, -0.095, -0.012, 0.012, 0.34, 0.54, 'S3', 'hips')
    for z in (0.37, 0.42, 0.47, 0.52):
        span(-0.103, -0.099, -0.008, 0.008, z, z + 0.016, 'BT', 'hips')
    for sx in (1, -1):
        span(-0.1, -0.095, 0.04 * sx, 0.11 * sx, 0.42, 0.48, 'S3', 'hips')
        span(-0.1, -0.095, 0.04 * sx, 0.11 * sx, 0.48, 0.49, 'BT', 'hips')
    # pakama (checked cloth): band round the neck, two tails hanging down the chest
    for (y0, y1, x0, x1) in ((-0.1, -0.08, -0.13, 0.13), (0.08, 0.1, -0.13, 0.13), (-0.08, 0.08, -0.13, -0.11), (-0.08, 0.08, 0.11, 0.13)):
        H.checker(K, y0, y1, x0, x1, 0.56, 0.6, 'PK', 'PW', 'hips', 0.02)
    for sx in (1, -1):
        H.checker(K, -0.112, -0.098, 0.035 * sx, 0.095 * sx, 0.4, 0.56, 'PK', 'PW', 'hips', 0.02)
    # patched shorts
    for sx, s in ((1, 'L'), (-1, 'R')):
        span(-0.068, -0.065, 0.04 * sx, 0.08 * sx, 0.2, 0.24, 'PT', f'leg.{s}')
    span(-0.093, -0.09, 0.05, 0.1, 0.29, 0.33, 'PT', 'hips')


CLIPS = H.clips()

# ลูกค้า: เต่าทะเลแก่ (old green sea turtle) — ref: C-animals.jpeg top-right · green skin, big patterned shell on the back,
# cream plastron, red patterned sarong, cloth bag on a cross-body strap
import sys
sys.path.insert(0, 'D:/Roblox/food/models')
import os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))  # any machine: peoplekit sits beside this file
import peoplekit as H

NAME = 'CustTurtle'
STUDS = 5.5  # customers match the R15 avatar (~5.2 studs tall), see peoplekit.py
PALETTE = dict(H.FACEPAL, GS='7ab04a', G2='5a8e34', G3='96c860', PL='e8d49a', P2='ccb478', SH1='4a8a3a', SH2='3a7030', SHR='c8a060',
               SR='c8303a', SG='e8b030', S4='9a2028', BG='e8dcc0', B2='d0b890', BS='c87870')
GLOW = set()
BONES = H.bones()
P = dict(H.FACEROLES, skin='GS', skin2='G2', hand='GS', legk='GS', head='GS', shirt='PL', shirt2='P2', pants='SR', pants2='S4',
         shoe='G2', strap=None, pants_z=None, sleeve_z=0.6, lid='G2', brow='G2')
PREVIEW = H.PREVIEW
SCALES = H.SCALES
NOSTUD = H.FACE_KEYS | {'GS', 'G2', 'G3'}
MY = H.FACE_Y - 0.04


def build(K):
    span = K.span
    H.body(K, P)
    # beak-like snout, skin spots, heavy brow
    span(MY, H.FACE_Y, -0.11, 0.11, 0.62, 0.72, 'G3', 'head')
    H.faces(K, P, mouth_y=MY, mouth_z=0.655, eye_z=0.775, mouth_w=0.04)
    span(H.FACE_Y - 0.012, H.FACE_Y, -0.15, 0.15, 0.82, 0.84, 'G2', 'head')
    for x, y, z in ((0.17, 0.0, 0.85), (-0.17, 0.05, 0.75), (0.17, 0.08, 0.7)):
        span(y - 0.02, y + 0.02, x - 0.004 if x > 0 else x - 0.002, x + 0.002 if x < 0 else x + 0.004, z - 0.02, z + 0.02, 'G3', 'head')
    span(-0.1, 0.1, -0.12, 0.12, 0.92, 0.94, 'G3', 'head')
    # plastron plates on the chest
    for z in (0.4, 0.47, 0.54):
        span(-0.099, -0.095, -0.12, 0.12, z, z + 0.008, 'P2', 'hips')
    span(-0.099, -0.095, -0.004, 0.004, 0.34, 0.58, 'P2', 'hips')
    # shell: domed back, rim, hex-ish scutes
    span(0.095, 0.2, -0.21, 0.21, 0.28, 0.66, 'SH1', 'hips')
    span(0.2, 0.26, -0.17, 0.17, 0.32, 0.62, 'SH1', 'hips')
    span(0.26, 0.29, -0.11, 0.11, 0.38, 0.56, 'SH2', 'hips')
    span(0.09, 0.205, -0.225, 0.225, 0.26, 0.29, 'SHR', 'hips')
    for x, z in ((0.0, 0.47), (-0.11, 0.4), (0.11, 0.4), (-0.11, 0.55), (0.11, 0.55)):
        span(0.26 if x == 0 else 0.2, 0.264 if x == 0 else 0.205, x - 0.04, x + 0.04, z - 0.05, z + 0.05, 'SH2', 'hips')
    # sarong to the knees
    span(-0.115, 0.115, -0.17, 0.17, 0.14, 0.36, 'SR', 'hips')
    span(-0.118, 0.118, -0.173, 0.173, 0.14, 0.16, 'SG', 'hips')
    for row, z in enumerate((0.2, 0.27)):
        for i in range(5):
            x = -0.14 + i * 0.07 + (0.035 if row % 2 else 0)
            if abs(x) > 0.15:
                continue
            span(-0.12, -0.115, x - 0.014, x + 0.014, z - 0.006, z + 0.006, 'SG', 'hips')
            span(-0.12, -0.115, x - 0.006, x + 0.006, z - 0.014, z + 0.014, 'SG', 'hips')
    # cross-body strap (left shoulder to right hip) and cloth bag
    K.limb((0.12, -0.104, 0.585), (-0.14, -0.104, 0.36), 0.024, 0.008, 'BS', 'hips', 0.0)
    span(-0.14, -0.08, -0.22, -0.1, 0.26, 0.38, 'BG', 'hips')
    span(-0.145, -0.14, -0.2, -0.12, 0.3, 0.34, 'B2', 'hips')


CLIPS = H.clips()

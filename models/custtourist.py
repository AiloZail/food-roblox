# ลูกค้า: นักท่องเที่ยวตัวแดง (sunburnt tourist) — ref: B-stud-people.jpeg top-left · straw hat with red band, yellow
# flower shirt, camera on a strap, khaki cargo shorts, flip-flops
import sys
sys.path.insert(0, 'D:/Roblox/food/models')
import os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))  # any machine: peoplekit sits beside this file
import peoplekit as H

NAME = 'CustTourist'
STUDS = 5.5  # customers match the R15 avatar (~5.2 studs tall), see peoplekit.py
PALETTE = dict(H.FACEPAL, SK='f4a088', S2='d8846c', BL='f06a5a', HR='e0b060', SH='f2c838', S3='d8a820', FR='e8403a', FW='fbf6ea',
               FG='3a9a40', FY='f8e070', PA='c8b080', P2='a89060', FF='6a4a30', FS='3a2a20', HB='e0c078', HC='d4b468', HD='c83a32',
               CM='3a3a40', CL='8aa0b8', CS='2a2a2e')
GLOW = set()
BONES = H.bones()
P = dict(H.FACEROLES, skin='SK', skin2='S2', hand='SK', legk='SK', head='SK', shirt='SH', shirt2='S3', pants='PA', pants2='P2',
         shoe='FF', strap='FS', pants_z=0.17, sleeve_z=0.47, lid='S2', brow='HR')
PREVIEW = H.PREVIEW
SCALES = H.SCALES
NOSTUD = H.FACE_KEYS | {'SK', 'S2', 'BL'}


def build(K):
    span = K.span
    H.body(K, P)
    H.faces(K, P)
    # sunburn blush, ears, blond sideburns
    for sx in (1, -1):
        span(H.FACE_Y - 0.003, H.FACE_Y + 0.01, 0.075 * sx - 0.03, 0.075 * sx + 0.03, 0.69, 0.71, 'BL', 'head')
        span(-0.03, 0.03, 0.17 * sx, 0.185 * sx, 0.7, 0.78, 'S2', 'head')
        span(-0.04, 0.12, 0.17 * sx, 0.176 * sx, 0.8, 0.9, 'HR', 'head')
    span(0.16, 0.166, -0.15, 0.15, 0.78, 0.9, 'HR', 'head')
    H.strawhat(K, 'HB', 'HC', 'HD')
    # open collar, flower print front + back + sleeves
    span(-0.101, -0.095, -0.035, 0.035, 0.53, 0.58, 'SK', 'hips')
    span(-0.102, -0.095, -0.07, -0.035, 0.55, 0.58, 'S3', 'hips')
    span(-0.102, -0.095, 0.035, 0.07, 0.55, 0.58, 'S3', 'hips')
    H.flowers(K, [(-0.1, 0.5), (0.11, 0.52), (-0.08, 0.37), (0.04, 0.4), (0.12, 0.36)], -0.095, 'FR', 'FY', 'hips')
    H.flowers(K, [(-0.06, 0.48), (0.08, 0.42), (-0.1, 0.38)], 0.095, 'FW', 'FY', 'hips', d=1)
    for x, z in ((0.06, 0.53), (-0.12, 0.44)):
        span(-0.1, -0.095, x - 0.016, x + 0.016, z - 0.008, z + 0.008, 'FG', 'hips')
    for sx, s in ((1, 'L'), (-1, 'R')):
        H.flowers(K, [(0.205 * sx, 0.53)], -0.062, 'FR', 'FY', f'arm.{s}', 0.016)
    # camera on a strap
    K.limb((-0.12, -0.096, 0.58), (-0.02, -0.105, 0.47), 0.014, 0.008, 'CS', 'hips', 0.0)
    K.limb((0.12, -0.096, 0.58), (0.02, -0.105, 0.47), 0.014, 0.008, 'CS', 'hips', 0.0)
    span(-0.14, -0.095, -0.06, 0.06, 0.42, 0.48, 'CM', 'hips')
    span(-0.155, -0.14, -0.02, 0.02, 0.43, 0.47, 'CL', 'hips')
    span(-0.13, -0.11, 0.035, 0.055, 0.48, 0.495, 'CS', 'hips')
    # cargo pockets
    for sx, s in ((1, 'L'), (-1, 'R')):
        span(-0.03, 0.03, 0.142 * sx, 0.148 * sx, 0.2, 0.26, 'P2', f'leg.{s}')


CLIPS = H.clips()

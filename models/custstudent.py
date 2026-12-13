# ลูกค้า: นักเรียนหญิง (schoolgirl) — ref: B-stud-people.jpeg top 3rd · black bob with bangs, white blouse, navy bow,
# pleated navy skirt, navy backpack, white socks, black shoes
import sys
sys.path.insert(0, 'D:/Roblox/food/models')
import os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))  # any machine: peoplekit sits beside this file
import peoplekit as H

NAME = 'CustStudent'
STUDS = 5.5  # customers match the R15 avatar (~5.2 studs tall), see peoplekit.py
PALETTE = dict(H.FACEPAL, SK='f4cca4', S2='dcae88', BL='f4a0a0', HR='1c1c22', H2='2e2e38', SH='f8f8f6', S3='dcdee4', BW='24305a',
               SN='2a3668', SD='1e2850', SO='fbfbf8', SB='1a1a1e', BP='2a3a6a', B2='1e2c54', BT='c8ccd4')
GLOW = set()
BONES = H.bones()
P = dict(H.FACEROLES, skin='SK', skin2='S2', hand='SK', legk='SK', head='SK', shirt='SH', shirt2='S3', pants='SN', pants2='SD',
         shoe='SB', strap=None, pants_z=None, sleeve_z=0.47, lid='S2', brow='HR')
PREVIEW = H.PREVIEW
SCALES = H.SCALES
NOSTUD = H.FACE_KEYS | {'SK', 'S2', 'BL'}


def build(K):
    span = K.span
    H.body(K, P)
    H.faces(K, P)
    for sx in (1, -1):
        span(H.FACE_Y - 0.003, H.FACE_Y + 0.01, 0.08 * sx - 0.025, 0.08 * sx + 0.025, 0.69, 0.705, 'BL', 'head')
    # bob haircut: cap, sides to the jaw, back, straight bangs
    span(-0.18, 0.18, -0.19, 0.19, 0.9, 0.97, 'HR', 'head')
    span(-0.15, 0.15, -0.16, 0.16, 0.97, 0.99, 'H2', 'head')
    for sx in (1, -1):
        span(-0.17, 0.18, 0.17 * sx, 0.19 * sx, 0.64, 0.9, 'HR', 'head')
        span(-0.17, -0.12, 0.172 * sx, 0.188 * sx, 0.62, 0.64, 'HR', 'head')
    span(0.16, 0.18, -0.17, 0.17, 0.64, 0.9, 'HR', 'head')
    span(H.FACE_Y - 0.018, H.FACE_Y, -0.17, 0.17, 0.82, 0.9, 'HR', 'head')
    for x in (-0.1, 0.0, 0.1):
        span(H.FACE_Y - 0.02, H.FACE_Y - 0.018, x - 0.03, x + 0.03, 0.825, 0.895, 'H2', 'head')
    # blouse: collar points, buttons, navy bow
    for sx in (1, -1):
        K.limb((0.0, -0.1, 0.58), (0.06 * sx, -0.1, 0.54), 0.04, 0.008, 'S3', 'hips', 0.0)
    for z in (0.38, 0.44, 0.5):
        span(-0.099, -0.095, -0.008, 0.008, z, z + 0.014, 'BT', 'hips')
    span(-0.115, -0.1, -0.015, 0.015, 0.535, 0.565, 'BW', 'hips')
    for sx in (1, -1):
        span(-0.112, -0.1, 0.015 * sx, 0.05 * sx, 0.53, 0.57, 'BW', 'hips')
        K.limb((0.01 * sx, -0.108, 0.535), (0.03 * sx, -0.108, 0.49), 0.016, 0.01, 'BW', 'hips', 0.0)
    # pleated skirt on the hips (legs swing under it)
    span(-0.11, 0.11, -0.17, 0.17, 0.2, 0.34, 'SN', 'hips')
    for i in range(7):
        x = -0.15 + i * 0.05
        span(-0.114, -0.11, x - 0.008, x + 0.008, 0.2, 0.32, 'SD', 'hips')
        span(0.11, 0.114, x - 0.008, x + 0.008, 0.2, 0.32, 'SD', 'hips')
    # socks
    for sx, s in ((1, 'L'), (-1, 'R')):
        span(-0.06, 0.06, 0.015 * sx, 0.135 * sx, 0.045, 0.12, 'SO', f'leg.{s}')
    # backpack + straps over the shoulders
    span(0.095, 0.2, -0.13, 0.13, 0.32, 0.56, 'BP', 'hips')
    span(0.2, 0.215, -0.09, 0.09, 0.34, 0.46, 'B2', 'hips')
    span(0.1, 0.19, -0.12, 0.12, 0.56, 0.58, 'B2', 'hips')
    for sx in (1, -1):
        span(-0.1, 0.095, 0.08 * sx, 0.11 * sx, 0.575, 0.59, 'B2', 'hips')
        span(-0.104, -0.095, 0.08 * sx, 0.11 * sx, 0.4, 0.575, 'B2', 'hips')


CLIPS = H.clips()

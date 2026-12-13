# ลูกค้า: นกนางนวล (seagull) — ref: C-animals.jpeg top 3rd · white head and body, yellow beak and webbed feet, grey wing
# tips, white blouse collar, navy pleated skirt, grey tail feathers
import sys
sys.path.insert(0, 'D:/Roblox/food/models')
import os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))  # any machine: peoplekit sits beside this file
import peoplekit as H

NAME = 'CustGull'
STUDS = 5.5  # customers match the R15 avatar (~5.2 studs tall), see peoplekit.py
PALETTE = dict(H.FACEPAL, WH='f8f8f6', W2='e2e4e8', GR='9aa0a8', G2='7a8088', YB='f0b830', Y2='d8981c', SN='2a3668', SD='1e2850',
               CO='dcdee4')
GLOW = set()
BONES = H.bones([('beak', (0, H.FACE_Y, 0.71), (0, H.FACE_Y - 0.14, 0.7), 'head')])
P = dict(H.FACEROLES, skin='WH', skin2='W2', hand='GR', legk='YB', head='WH', shirt='WH', shirt2='W2', pants='SN', pants2='SD',
         shoe='YB', strap=None, pants_z=None, sleeve_z=0.49, sleeve='W2', sleeve2='GR', lid='W2', brow='G2')
PREVIEW = H.PREVIEW
SCALES = H.SCALES
NOSTUD = H.FACE_KEYS | {'YB', 'Y2'}


def build(K):
    span = K.span
    H.body(K, P)
    H.faces(K, P, mouth_y=False, eye_z=0.79, eye_x=0.085)
    # beak (own bone: clacks open in the happy / angry moods)
    span(H.FACE_Y - 0.14, H.FACE_Y, -0.04, 0.04, 0.7, 0.74, 'YB', 'beak')
    span(H.FACE_Y - 0.15, H.FACE_Y - 0.12, -0.03, 0.03, 0.68, 0.72, 'Y2', 'beak')
    span(H.FACE_Y - 0.1, H.FACE_Y, -0.035, 0.035, 0.68, 0.7, 'Y2', 'beak')
    # head feather step, wing feathers on the arms (layered tips)
    span(-0.13, 0.13, -0.14, 0.14, 0.92, 0.95, 'W2', 'head')
    for sx, s in ((1, 'L'), (-1, 'R')):
        span(0.05, 0.075, 0.15 * sx, 0.25 * sx, 0.3, 0.5, 'GR', f'fore.{s}')
        span(0.05, 0.09, 0.16 * sx, 0.24 * sx, 0.22, 0.3, 'G2', f'fore.{s}')
        span(0.05, 0.07, 0.15 * sx, 0.25 * sx, 0.44, 0.56, 'W2', f'arm.{s}')
        # thin yellow legs: cover the wide default leg with a slimmer look by toes
        for dx in (0.03, 0.075, 0.12):
            span(-0.135, -0.105, (dx - 0.012) * sx, (dx + 0.012) * sx, 0.0, 0.02, 'Y2', f'leg.{s}')
    # blouse collar points + skirt
    for sx in (1, -1):
        K.limb((0.0, -0.1, 0.58), (0.06 * sx, -0.1, 0.53), 0.045, 0.008, 'CO', 'hips', 0.0)
    span(-0.11, 0.11, -0.17, 0.17, 0.2, 0.34, 'SN', 'hips')
    for i in range(7):
        x = -0.15 + i * 0.05
        span(-0.114, -0.11, x - 0.008, x + 0.008, 0.2, 0.32, 'SD', 'hips')
        span(0.11, 0.114, x - 0.008, x + 0.008, 0.2, 0.32, 'SD', 'hips')
    # tail feathers out the back
    span(0.11, 0.2, -0.08, 0.08, 0.26, 0.3, 'GR', 'hips')
    span(0.2, 0.24, -0.06, 0.06, 0.27, 0.29, 'G2', 'hips')


def beak(name, f, r):
    if name in ('Happy', 'Angry', 'HappyChat', 'AngryFist', 'AngryPoint', 'AngryStomp') or (name == 'Moods' and (f < 40 or 80 <= f < 120)):
        r['beak'] = (10 + 8 * H.S(H.TAU * f / 8), 0, 0)
    else:
        r['beak'] = (1.5 * H.S(H.TAU * f / 48), 0, 0)
    return r


CLIPS = H.clips(beak)

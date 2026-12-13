# ลูกค้า: ลิงแสม (crab-eating macaque) — ref: C-animals.jpeg top 2nd + the 3 mood poses · grey fur, pink face with a muzzle,
# pink ears, blue tee, white towel round the neck, long tail curling up
import sys
sys.path.insert(0, 'D:/Roblox/food/models')
import os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))  # any machine: peoplekit sits beside this file
import peoplekit as H

NAME = 'CustMonkey'
STUDS = 5.5  # customers match the R15 avatar (~5.2 studs tall), see peoplekit.py
PALETTE = dict(H.FACEPAL, FU='8e8a86', F2='6e6a66', F3='a8a4a0', PF='e8b49a', P2='c89478', NO='8a5a4a', SH='6a94c8', S3='5880b4',
               TW='f8f8f2', T2='dcdcd4')
GLOW = set()
TAIL = [('tail1', (0, 0.09, 0.3), (0, 0.26, 0.2), 'hips'), ('tail2', (0, 0.26, 0.2), (0, 0.34, 0.42), 'tail1'),
        ('tail3', (0, 0.34, 0.42), (0, 0.3, 0.6), 'tail2')]
BONES = H.bones(TAIL)
P = dict(H.FACEROLES, skin='FU', skin2='P2', hand='PF', legk='FU', head='FU', shirt='SH', shirt2='S3', pants='FU', pants2='F2',
         shoe='PF', strap=None, pants_z=None, sleeve_z=0.47, lid='P2', brow='F2')
PREVIEW = H.PREVIEW
SCALES = H.SCALES
NOSTUD = H.FACE_KEYS | {'PF', 'P2', 'NO'}
MY = H.FACE_Y - 0.05


def build(K):
    span = K.span
    H.body(K, P)
    # pink face plate (eyes sit on it), muzzle below with nostrils, brow ridge
    span(H.FACE_Y - 0.012, H.FACE_Y, -0.14, 0.14, 0.62, 0.84, 'PF', 'head')
    span(MY, H.FACE_Y - 0.012, -0.09, 0.09, 0.63, 0.72, 'PF', 'head')
    span(MY - 0.004, MY, -0.025, 0.025, 0.7, 0.712, 'NO', 'head')
    span(H.FACE_Y - 0.02, H.FACE_Y - 0.012, -0.13, 0.13, 0.81, 0.83, 'P2', 'head')
    H.faces(K, P, mouth_y=MY, mouth_z=0.66, eye_z=0.765, mouth_w=0.032, eye_y=H.FACE_Y - 0.012)   # eyes on the pink plate, not under it
    for sx in (1, -1):   # big round ears with pink inside
        span(-0.03, 0.04, 0.17 * sx, 0.22 * sx, 0.7, 0.82, 'FU', 'head')
        span(-0.034, -0.03, 0.18 * sx, 0.21 * sx, 0.72, 0.8, 'PF', 'head')
    span(-0.14, 0.14, -0.15, 0.15, 0.92, 0.96, 'F3', 'head')                        # tuft on top
    # tee neck + towel over the shoulders hanging down the front
    for (y0, y1, x0, x1) in ((-0.1, -0.08, -0.13, 0.13), (0.08, 0.1, -0.13, 0.13), (-0.08, 0.08, -0.13, -0.11), (-0.08, 0.08, 0.11, 0.13)):
        span(y0, y1, x0, x1, 0.56, 0.6, 'TW', 'hips')
    for sx in (1, -1):
        span(-0.112, -0.098, 0.04 * sx, 0.1 * sx, 0.38, 0.56, 'TW', 'hips')
        span(-0.114, -0.112, 0.04 * sx, 0.1 * sx, 0.38, 0.395, 'T2', 'hips')
    # grey belly below the tee, fur cuffs on hands
    span(-0.098, -0.095, -0.07, 0.07, 0.28, 0.33, 'F3', 'hips')
    # tail
    K.limb((0, 0.09, 0.3), (0, 0.26, 0.2), 0.05, 0.05, 'FU', 'tail1', 0.02)
    K.limb((0, 0.26, 0.2), (0, 0.34, 0.42), 0.045, 0.045, 'FU', 'tail2', 0.02)
    K.limb((0, 0.34, 0.42), (0, 0.3, 0.6), 0.04, 0.04, 'F2', 'tail3', 0.02)


def tail(name, f, r):
    ph = H.TAU * f / (24 if name == 'Walk' else 48)
    amp = 1.8 if name.startswith('Angry') or name == 'Moods' else 1.0
    r['tail1'] = (0, 0, 8 * amp * H.S(ph))
    r['tail2'] = (8 * amp * H.S(ph - 0.7), 0, 0)
    r['tail3'] = (12 * amp * H.S(ph - 1.4), 0, 0)
    return r


CLIPS = H.clips(tail)

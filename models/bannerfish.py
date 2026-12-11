# ปลาโนรี (Heniochus, bannerfish) — ref: r2-5-reeffish.jpeg (top row 3) · white with 2 black bands, yellow rear, long white dorsal banner
import sys
sys.path.insert(0, 'D:/Roblox/food/models')
import fishkit as F, reeffish as RF

NAME = 'Bannerfish'
STUDS = 1.54  # x2 game scale (sea life): real 0.18 m -> 6 x 0.18 / 0.70 modelled (banner extra)
PALETTE = dict(W1='f4f4ee', W2='e2e2da', W3='f8f8f4', FN='f2d22a', FD='c8a818', BK='1c1c20', YL='f4d02c', EY='1c1a22', WH='f4efe6',
               MO='4a4a40', S1='eaeae2', S2='d8d8d0', LL='c8c8c0', GC='9a9a92', OP='f0f0ea', IR='e8e2c0', BS='fafaf6', BN='fafaf8')
GLOW = set()
P = RF.deep(back='W2', side='W1', belly='W3', fin='FN', fin2='FD', wk=0.28,
            dorsal=[(-0.14 + i * 0.04, -0.11 + i * 0.04, 0.05) for i in range(9)])
BONES = F.bones(P) + [('banner', (0, -0.12, 0.32 + 0.25), (0, 0.1, 0.32 + 0.45), 'body')]
PREVIEW = dict(target=(0, 0, 0.4), ortho=1.3, shots=[('Dart', 8)], loop='Swim')


def build(K):
    F.build(K, P)
    zc = P['zc']
    K.span(-0.34, -0.30, -0.015, 0.015, zc - 0.015, zc + 0.01, 'W2', 'body')
    K.span(-0.342, -0.338, -0.008, 0.008, zc - 0.01, zc + 0.002, 'MO', 'body')
    RF.band(K, P, -0.24, -0.15, 'BK', -1.0, 1.0, 0.012)                            # front band through the eye
    RF.band(K, P, -0.02, 0.07, 'BK', -1.0, 0.7, 0.012)                             # mid band
    RF.band(K, P, 0.07, 0.25, 'YL', -0.6, 1.0, 0.012)                              # yellow rear
    RF.band(K, P, -0.30, -0.26, 'BK', -0.2, 0.3, 0.012)                            # dark snout mark
    # the banner: a long white dorsal ray sweeping up and back (own bone, trails as it swims)
    hz = zc + P['hat'](-0.12)
    for i in range(7):
        y0 = -0.12 + i * 0.035
        z0 = hz + 0.04 + i * 0.03
        K.span(y0, y0 + 0.04, -0.01, 0.01, z0, z0 + 0.04, 'BN', 'banner')
    K.span(-0.12, -0.08, -0.012, 0.012, hz - 0.005, hz + 0.05, 'BN', 'banner')


def swim(f):
    g = F.swim(f, L=36, amp=0.6)
    g['banner'] = (6 * F.S(F.TAU * f / 36 - 1.2), 0, 8 * F.S(F.TAU * f / 36 - 1.6))
    return g


CLIPS = {'Idle': (36, swim), 'Swim': (36, swim), 'Dart': (48, F.dart)}

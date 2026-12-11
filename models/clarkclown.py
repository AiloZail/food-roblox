# ปลาการ์ตูนคลาร์ก (Amphiprion clarkii) — ref: r2-5-reeffish.jpeg (bottom row 1) · dark brown, 3 white bands, yellow snout + fins
import sys
sys.path.insert(0, 'D:/Roblox/food/models')
import fishkit as F, reeffish as RF

NAME = 'ClarkClown'
STUDS = 1.0  # x2 game scale (sea life): real 0.12 m -> 6 x 0.12 / 0.72 modelled
PALETTE = dict(D1='3a2418', D2='2a180e', D3='4a3020', FN='f2c420', FD='c89a10', W1='f6f4ee', YL='f2c420', EY='1c1a22', WH='f4efe6',
               MO='5a3a20', S1='4a3020', S2='22140c', LL='2a180e', GC='1e100a', OP='5a3a28', IR='e8b030', BS='e8c860')
GLOW = set()
P = RF.oval(back='D2', side='D1', belly='D3', fin='FN', fin2='FD')
BONES = F.bones(P)
PREVIEW = dict(target=(0, 0, 0.26), ortho=1.1, shots=[('Dart', 8)], loop='Idle')


def build(K):
    F.build(K, P)
    RF.band(K, P, -0.30, -0.25, 'YL', -1.0, 0.6, 0.012)                            # yellow snout + chin
    RF.band(K, P, -0.215, -0.19, 'W1', -1.0, 1.0, 0.012)                           # head band
    RF.band(K, P, -0.02, 0.02, 'W1', -1.0, 1.0, 0.012)                             # mid band
    RF.band(K, P, 0.23, 0.26, 'W1', -1.0, 1.0, 0.012)                              # tail band
    RF.band(K, P, -0.30, 0.1, 'YL', -1.0, -0.75, 0.014)                            # yellow belly edge


def hover(f):   # hovers over its anemone: short choppy strokes
    g = F.swim(f, L=20, amp=0.5)
    g['root_loc'] = (0, 0.01 * F.S(F.TAU * f / 40), 0.012 * F.S(F.TAU * f / 20))
    return g


CLIPS = {'Idle': (40, hover), 'Swim': (40, hover), 'Dart': (48, F.dart)}

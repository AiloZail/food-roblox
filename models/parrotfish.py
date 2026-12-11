# ปลานกแก้ว (Scarus, parrotfish) — ref: r2-5-reeffish.jpeg (top row 5) · teal-green, pink scale edges, beak, pink fin edges
import sys
sys.path.insert(0, 'D:/Roblox/food/models')
import fishkit as F

NAME = 'Parrotfish'
STUDS = 2.96  # x2 game scale (sea life): real 0.4 m -> 6 x 0.4 / 0.81 modelled
PALETTE = dict(T1='2cb8a0', T2='1e9a86', T3='7ad8c4', FN='2cb8a0', FD='e070b0', PK='e070b0', BK='e8f0e8', EY='1c1a22', WH='f4efe6',
               MO='a03070', S1='e070b0', S2='d060a0', LL='1e8a76', GC='147060', OP='48c8b0', IR='e8a040', BS='a8e8d8')
GLOW = set()
PROF = [(-0.36, 0.06), (-0.31, 0.11), (-0.24, 0.15), (-0.12, 0.17), (0.0, 0.17), (0.12, 0.15), (0.20, 0.11), (0.27, 0.07), (0.31, 0.055)]
P = dict(zc=0.28, prof=PROF, wk=0.5, back='T2', side='T1', belly='T3', fin='FN', fin2='FD', t1=0.04, t2=0.22,
         pecw=0.09, pecy=-0.20, eye=(-0.275, 0.33, 0.02), eyew=0.05, caudal=(0.14, 0.15), fork=0.5,
         dorsal=[(-0.20, 0.20, 0.05)], anal=[(0.02, 0.20, 0.05)],
         gill=-0.21, op=0.03, scales=[(-0.55, 'S1'), (-0.15, 'S2'), (0.25, 'S1'), (0.7, 'S2')], sstep=0.04, pelvic=(-0.18, -0.13), vent=0.03)
P['hat'] = F.hat_from(PROF)
BONES = F.bones(P)
PREVIEW = dict(target=(0, 0, 0.28), ortho=1.3, shots=[('Bite', 10)], loop='Swim')


def build(K):
    F.build(K, P)
    zc = P['zc']
    # beak (fused teeth) + pink lips + pink cheek stripe
    K.span(-0.40, -0.35, -0.035, 0.035, zc - 0.045, zc - 0.005, 'BK', 'body')
    K.span(-0.402, -0.36, -0.038, 0.038, zc - 0.028, zc - 0.022, 'PK', 'body')
    F.mark(K, P, -0.33, -0.2, 0.06, 0.02, 'PK', 0.012)
    F.mark(K, P, -0.30, 0.25, 0.04, 0.015, 'PK', 0.012)
    # pink rims on the dorsal and anal fins + tail edges
    for ya, yb, hgt in P['dorsal']:
        K.span(ya, yb, -0.012, 0.012, zc + P['hat'](ya) + hgt - 0.02, zc + P['hat'](ya) + hgt - 0.01, 'PK', 'body')
    y0 = PROF[-1][0] + P['caudal'][0] - 0.02
    K.span(y0, y0 + 0.02, -0.014, 0.014, zc - 0.15, zc + 0.15, 'PK', 'tail2')


def bite(f):   # crunches the coral: lunges forward, head dips twice, backs off
    g = F.swim(f, L=24, amp=0.5)
    k = F.S(F.TAU * f / 12) if f < 24 else 0
    g['body'] = (10 * max(0, k), 0, g['body'][2])
    g['root_loc'] = (0, -0.06 * F.S(min(f / 24, 1) * 3.1416), 0)
    return g


CLIPS = {'Idle': (40, lambda f: F.swim(f, L=40, amp=0.6)), 'Swim': (40, lambda f: F.swim(f, L=40, amp=0.6)), 'Bite': (36, bite)}

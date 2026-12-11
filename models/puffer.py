# ปลาปักเป้า (Arothron, white-spotted puffer) — ref: r2-5-reeffish.jpeg (bottom rows 3-4) · grey-brown, white spots, blunt snout; puffs into a ball
import sys, math
sys.path.insert(0, 'D:/Roblox/food/models')
import fishkit as F

NAME = 'Puffer'
STUDS = 2.65  # x2 game scale (sea life): real 0.3 m -> 6 x 0.3 / 0.68 modelled
PALETTE = dict(P1='6e6254', P2='544a40', P3='d8d2c4', FN='8a7e6c', FD='5a5046', SP='f2eee4', EY='1c1a22', WH='f4efe6', MO='3a3028',
               S1='5e5446', S2='463e34', LL='5a5046', GC='3e362c', OP='7a6e60', IR='c8b070', BS='e4dfd2', SN='8a7e6c')
GLOW = set()
PROF = [(-0.30, 0.08), (-0.26, 0.14), (-0.18, 0.18), (-0.06, 0.19), (0.06, 0.17), (0.16, 0.12), (0.22, 0.07), (0.26, 0.05)]
P = dict(zc=0.28, prof=PROF, wk=0.85, back='P2', side='P1', belly='P3', fin='FN', fin2='FD', t1=0.08, t2=0.20,
         pecw=0.165, pecy=-0.14, eye=(-0.23, 0.36, 0.022), eyew=0.1, caudal=(0.12, 0.10), fork=0.0,
         dorsal=[(0.10, 0.16, 0.07)], anal=[(0.10, 0.16, 0.06)],
         gill=-0.16, op=0.03, scales=[(-0.6, 'S1'), (0.75, 'S2')], sstep=0.05, pelvic=(-0.05, -0.04), vent=0.08)
P['hat'] = F.hat_from(PROF)
BONES = F.bones(P)
PREVIEW = dict(target=(0, 0, 0.28), ortho=1.1, shots=[('Puff', 20)], loop='Idle')


def build(K):
    F.build(K, P)
    zc = P['zc']
    # blunt beak-mouth
    K.span(-0.32, -0.30, -0.03, 0.03, zc - 0.04, zc + 0.0, 'SN', 'body')
    K.span(-0.322, -0.318, -0.02, 0.02, zc - 0.028, zc - 0.012, 'MO', 'body')
    # white spots all over (sides, back, tail) + little spines on the belly
    for i in range(11):
        y = -0.24 + i * 0.042
        for j, f in enumerate((-0.5, -0.15, 0.2, 0.55, 0.85)):
            if (i + j) % 2 == 0 and y < 0.24:
                F.mark(K, P, y + ((i * 3 + j) % 3) * 0.006, f, 0.012, 0.012, 'SP', 0.012)
    for ya, yb, h, w, b in F.sections(P):
        if yb - ya < 0.05:
            continue
        for sx in (0.5, -0.5):
            K.span(ya + 0.02, ya + 0.032, w * sx - 0.006, w * sx + 0.006, zc - h - 0.02, zc - h, 'P3', b)


def idle(f):   # slow putter: pectorals buzz, tail barely moves
    g = F.swim(f, L=40, amp=0.3)
    ph = F.TAU * f / 40
    g['pec.L'] = (0, 0, 18 + 24 * math.sin(ph * 6)); g['pec.R'] = (0, 0, -18 - 24 * math.sin(ph * 6))
    return g


def puff_k(f):   # 0..1: gulps water fast, holds round, slowly lets it out
    if f < 8: return (f / 8) ** 0.6
    if f < 40: return 1.0
    return max(0.0, 1 - (f - 40) / 20)


def puff(f):
    g = idle(f)
    k = puff_k(f)
    g['tail1'] = (0, 0, g['tail1'][2] * (1 - k)); g['tail2'] = (0, 0, g['tail2'][2] * (1 - k))
    g['root_loc'] = (0, 0, 0.05 * k)
    return g


CLIPS = {'Idle': (40, idle), 'Puff': (60, puff)}
SCALES = {'Puff': lambda f: {'body': 1 + 0.55 * puff_k(f)}}   # ModelAnimator scales the body bone (and its children) in game

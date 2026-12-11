# ปลาเก๋า (Epinephelus coioides) — ref: design/refs/sea/models/r2-3-deep.jpeg (row 1) · heavy body, tan/brown blotches, orange spots, big jaw
import sys
sys.path.insert(0, 'D:/Roblox/food/models')
import fishkit as F

NAME = 'Grouper'
STUDS = 5.12  # x2 game scale (catch items): real 0.7 m -> 6 x 0.7 / 0.82 modelled
PALETTE = dict(G1='a58e5c', G2='6e5634', G3='cdb98e', FN='7c5c38', FD='5a4026', EY='1c1a22', WH='f4efe6', MO='4a3420',
               S1='b49e6c', S2='8f7548', S3='5e4628', LL='5a4428', GC='4a3620', OP='b8a274', IR='c88a3a', BS='ddd0aa',
               BR='5c4428', OR='e2642a', LP='c0aa7c')
GLOW = set()
PROF = [(-0.42, 0.07), (-0.37, 0.13), (-0.30, 0.17), (-0.20, 0.19), (-0.08, 0.19), (0.04, 0.17), (0.14, 0.13), (0.22, 0.09), (0.27, 0.07)]
P = dict(zc=0.30, prof=PROF, wk=0.6, back='G2', side='G1', belly='G3', fin='FN', fin2='FD', t1=0.02, t2=0.20,
         pecw=0.118, pecy=-0.25, eye=(-0.345, 0.37, 0.024), eyew=0.06, caudal=(0.15, 0.13), fork=0.0,
         dorsal=[(-0.26 + i * 0.035, -0.235 + i * 0.035, 0.07) for i in range(9)] + [(0.06, 0.20, 0.08)],
         anal=[(0.08, 0.18, 0.07)],
         gill=-0.26, op=0.04, scales=[(-0.6, 'S1'), (-0.12, 'S2'), (0.75, 'S3')], sstep=0.045, web=1, pelvic=(-0.24, -0.18), vent=0.05)
P['hat'] = F.hat_from(PROF)
BONES = F.bones(P)
PREVIEW = dict(target=(0, 0, 0.30), ortho=1.3, shots=[('Dart', 8)], loop='Idle')


def build(K):
    F.build(K, P)
    zc = P['zc']
    # big lower jaw jutting forward + lip line
    K.span(-0.45, -0.40, -0.05, 0.05, zc - 0.075, zc - 0.04, 'LP', 'body')
    K.span(-0.452, -0.40, -0.052, 0.052, zc - 0.04, zc - 0.033, 'MO', 'body')
    # dark saddle blotches (wide) then orange spots on top
    for y, f in ((-0.16, 0.2), (-0.04, -0.3), (0.06, 0.25), (-0.10, 0.62), (0.12, -0.25), (0.15, 0.6)):
        F.mark(K, P, y, f, 0.05, 0.05, 'BR', 0.009)
    for i in range(9):
        y = -0.33 + i * 0.065
        for j, f in enumerate((-0.4, 0.0, 0.4, 0.68)):
            if (i + j) % 2 == 1 and y < 0.19:
                F.mark(K, P, y + 0.02, f + 0.05, 0.014, 0.014, 'OR', 0.013)
    # orange spots on the fins too
    for y in (-0.15, -0.05, 0.1, 0.16):
        K.span(y, y + 0.012, -0.0125, 0.0125, zc + P['hat'](y) + 0.025, zc + P['hat'](y) + 0.037, 'OR', F.bone_at(P, y))


def lurk(f):   # hovering at a cave mouth: fins scull, body barely moves, gills pump
    g = F.swim(f, L=48, amp=0.35)
    g['root_loc'] = (0, 0.01 * F.S(F.TAU * f / 48), 0.008 * F.S(F.TAU * f / 24))
    return g


def back_off(f):   # backs deeper into the crevice: reverse scull then a hard tail beat
    g = F.dart(f)
    g['root_loc'] = (0, 0.25 * min(f / 16, 1) * (1 - max(0, f - 32) / 16), 0)
    return g


CLIPS = {'Idle': (48, lurk), 'Swim': (48, lurk), 'Dart': (48, back_off)}

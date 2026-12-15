# ต้มยำกุ้ง: the cooking pot and its soup — ref: design/refs/food/tomyum-pot-states.webp. The soup's colours are painted in
# the game (KitchenLook.TomYum.Pot.Water); the food in it is TomYumBits. `foam` rises when it boils too long, `spill` = ruined.
import math, os, random, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)) if '__file__' in globals() else 'D:/Roblox/food/models')
import tomyumdish as D

NAME = 'TomYumPot'
STUDS = 1.0
TAU = math.tau
PALETTE = dict(M1='a3a8ae', M2='8f959c', M3='b4b9bf', MD='6c737b', SO='8fc4d4', SL='b4dde6', OI='a82414',
               F1='d9a468', F2='e8bd86', F3='b87c44', KR='f2ece0', KD='d8342a', KW='3a3f45')
GLOW = set()
NOSTUD = set(PALETTE) - {'M1', 'M2', 'M3'}
BONES = [('root', (0, 0, 0), (0, 0, 0.1), None)] + [(n, p, (p[0], p[1], p[2] + 0.1), 'root') for n, p in dict(
    pot=(0, 0, 0), soup=(0, 0, 0.7), oil=(0, 0, 0.7), foam=(0, 0, 0.7), spill=(0, 0, 0), knob=(0, -2.2, 0)).items()]
PREVIEW = dict(target=(0, 0, 0.4), ortho=4.6, pitch=42, shots=[], loop='Idle')
R, TOP = 1.3, 0.74


def build(K):
    D.ring(K, R - 0.04, 0.5, 0, 0.12, ks=('M2', 'M1'))
    D.disc(K, 0.9, 0.0, 0.1, 'M2', 'pot')
    D.ring(K, R, 0.1, 0.1, 0.94, ks=('M1', 'M2'))
    D.ring(K, R + 0.05, 0.16, 0.94, 1.04, ks=('M3', 'M1'))
    for s in (-1, 1):
        for y in (-0.28, 0.28):
            K.span(y - 0.06, y + 0.06, *sorted((s * 1.28, s * 1.56)), 0.68, 0.8, 'M3', 'pot')
        K.span(-0.34, 0.34, *sorted((s * 1.56, s * 1.69)), 0.68, 0.8, 'M3', 'pot')
    D.disc(K, 1.2, 0.6, TOP, 'SO', 'soup')
    rng = random.Random(7)
    for i in range(22):
        a, r = TAU * i / 22, rng.uniform(0.15, 1.05)
        w = rng.uniform(0.06, 0.11)
        K.box((r * math.cos(a), r * math.sin(a), TOP + 0.005), (w, w * rng.uniform(1, 2), 0.03), 'SL', 'soup', (0, 0, math.degrees(a)))
    for i in range(24):
        a, r = TAU * (i + 0.5) / 24, rng.uniform(0.2, 1.08)
        w = rng.uniform(0.05, 0.1)
        K.box((r * math.cos(a), r * math.sin(a), TOP + 0.015), (w, w, 0.03), 'OI', 'oil', (0, 0, 45 * (i % 2)))
    # foam: lumps round the wall, a few in the middle
    for i in range(26):
        a = TAU * i / 26
        r = rng.uniform(0.95, 1.1) if i % 4 else rng.uniform(0.2, 0.7)
        w = rng.uniform(0.2, 0.34)
        K.box((r * math.cos(a), r * math.sin(a), TOP + 0.03), (w, w, rng.uniform(0.1, 0.2)), ('F1', 'F2')[i % 2], 'foam', (0, 0, math.degrees(a)))
    # ruined: foam over the rim, run down the outside, a puddle
    for i in range(16):
        a = TAU * i / 16
        c, s, d = math.cos(a), math.sin(a), math.degrees(a)
        K.box((1.3 * c, 1.3 * s, 1.07), (0.34, 0.5, rng.uniform(0.1, 0.18)), ('F1', 'F2')[i % 2], 'spill', (0, 0, d))
        if i % 3 != 1:
            z = rng.uniform(0.1, 0.6)
            K.box((1.36 * c, 1.36 * s, (z + 1.0) / 2), (0.1, rng.uniform(0.16, 0.34), 1.0 - z), ('F1', 'F3')[i % 2], 'spill', (0, 0, d))
        if i % 4 == 0:
            K.box((1.45 * c, 1.45 * s, 0.03), (0.4, 0.5, 0.06), 'F3', 'spill', (0, 0, d))
    # the gas knob: a fat red one over the stove's own, faces the cook
    for dx, dz in ((0.2, 0.1), (0.14, 0.17), (0.1, 0.2)):
        K.box((0, -2.2, 0), (dx * 2, 0.16, dz * 2), 'KR', 'knob')
    K.box((0, -2.32, 0), (0.1, 0.14, 0.38), 'KD', 'knob')
    K.box((0, -2.4, 0.12), (0.06, 0.04, 0.1), 'KW', 'knob')


CLIPS = {'Idle': (12, lambda f: {})}

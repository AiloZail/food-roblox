# หญ้าทะเล (Enhalus/Thalassia seagrass clump) — ref: r2-4-coral.jpeg (row 2, 4) · tall flat green blades, paler tips
import sys, random
sys.path.insert(0, 'D:/Roblox/food/models')
import reefkit as R

NAME = 'Seagrass'
STUDS = 5.0  # x2 game scale (sea life): real 0.45 m -> 6 x 0.45 / 0.54 modelled
PALETTE = dict(G1='4aa83a', G2='3a8a2e', G3='7ac85a', G4='2e7024', TP='a8dc78')
GLOW = set()
rng = random.Random(5)
GROUP_C = [(-0.09, -0.06), (0.08, -0.07), (-0.07, 0.08), (0.09, 0.07)]
BLADES = []   # (x, y, h, key, group, orient)
for g, (gx, gy) in enumerate(GROUP_C):
    for k in range(5):
        BLADES.append((gx + rng.uniform(-0.07, 0.07), gy + rng.uniform(-0.06, 0.06), rng.uniform(0.32, 0.54),
                       rng.choice(('G1', 'G2', 'G1', 'G4')), g, k % 2))
BONES = [('root', (0, 0, 0), (0, 0, 0.1), None)]
for g, (gx, gy) in enumerate(GROUP_C):
    BONES += [(f'g{g}', (gx, gy, 0), (gx, gy, 0.2), 'root'), (f'g{g}t', (gx, gy, 0.2), (gx, gy, 0.45), f'g{g}')]
PREVIEW = dict(target=(0, 0, 0.25), ortho=0.9, pitch=18, shots=[('Gust', 10)], loop='Idle')


def build(K):
    for x, y, h, k, g, o in BLADES:
        hw, ht = (0.02, 0.006) if o else (0.006, 0.02)        # blades face different ways
        K.span(y - ht, y + ht, x - hw, x + hw, 0.0, 0.2, k, f'g{g}')
        K.span(y - ht, y + ht, x - hw, x + hw, 0.2, h - 0.05, k, f'g{g}t')
        K.span(y - ht * 0.8, y + ht * 0.8, x - hw * 0.8, x + hw * 0.8, h - 0.05, h, 'TP' if k != 'G4' else 'G3', f'g{g}t')
        if o:   # pale midrib on the wide face
            K.span(y - ht - 0.002, y + ht + 0.002, x - hw * 0.25, x + hw * 0.25, 0.06, 0.16, 'G3', f'g{g}')


def idle(f):
    ph = R.TAU * f / 48
    r = {}
    for g in range(4):
        r[f'g{g}'] = (4 * R.S(ph - g * 0.9), 2 * R.S(ph * 0.5 + g), 0)
        r[f'g{g}t'] = (7 * R.S(ph - g * 0.9 - 0.9), 3 * R.S(ph * 0.5 + g - 0.6), 0)
    return r


def gust(f):   # brushed aside as something swims through, then whips back
    k = R.EASE(f / 4) * (1 - R.EASE((f - 5) / 18))
    r = idle(f)
    for g in range(4):
        r[f'g{g}'] = (r[f'g{g}'][0] + 14 * k, r[f'g{g}'][1], 0)
        r[f'g{g}t'] = (r[f'g{g}t'][0] + 18 * k + 6 * k * R.S(f * 0.9 + g), r[f'g{g}t'][1], 0)
    return r


CLIPS = {'Idle': (48, idle), 'Gust': (28, gust)}

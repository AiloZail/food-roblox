# ไก่สับผัดในกระทะ (ผัดกะเพราไก่ ขั้นสุก): a heap of crumbly golden chicken lumps with fried garlic and red chilli through
# it, sitting in a glossy amber sauce that spreads out past the heap, a few lumps rolled off.
# Ref: design/refs/food/basil-chicken-items-r2.jpg item c (approved 2026-12-17): ~45 knobbly pale golden lumps with
# darker rims, ~8 garlic, ~9 chilli, a sauce pool. Round 2: the approved BasilPorkCooked heap (basilporkcooked.heap) in
# chicken colours, plus the sauce pool (user on the pork: "มันดูไม่น่ากินอะ" -> glossy sauce, many shades from the start).
# Bones: meat1..6 (wedges of heap and sauce), bit1..8 (chilli and garlic).
import math, random, sys
sys.path.insert(0, 'D:/Roblox/food/models')
import basilset as BS
import basilporkcooked as PC

NAME = 'BasilChickenCooked'
STUDS = 0.06   # per cm: x2 game scale (small food)
# the same keys as BasilPorkCooked, golden: KR lump rim, K3 deep, K2 main, K1 light, KC crown, KS studs, KG gloss, KD crevice
# sauce: SE edge, SA main, SB light, SG glint
PALETTE = dict(KR='b8844a', K3='c89656', K2='d8ac68', K1='e4be7c', KC='eed090', KS='f6dea4', KG='fff4cc', KD='a87440',
               SE='c08a44', SA='d4a258', SB='e0b468', SG='f8dc98', **BS.BITS)
GLOW = set()
NOSTUD = set(PALETTE)
MEAT, BITS = PC.MEAT, PC.BITS
BONES = PC.BONES
PREVIEW = dict(target=(0, 0, 3), ortho=50, pitch=40, shots=[], loop='Idle')
V = PC.V
R = 0.12
POOL = 0.004   # sauce depth; the heap sits on it


def pool(K, rng):
    """the glossy sauce under and round the heap: irregular edge with puddle lobes, darker edge, light streaks, glints"""
    n = int((R + 0.04) / V) + 1
    for i in range(-n, n):
        for j in range(-n, n):
            x, y = (i + 0.5) * V, (j + 0.5) * V
            a = math.atan2(y, x)
            edge = R + 0.018 + 0.012 * math.sin(a * 3 + 1) + 0.007 * math.sin(a * 7)
            r = math.hypot(x, y / 0.92)
            if r > edge:
                continue
            h = rng.random()
            key = 'SE' if r > edge - V else ('SG' if h < 0.1 else ('SB' if h < 0.4 else 'SA'))
            K.span(y - V / 2, y + V / 2, x - V / 2, x + V / 2, 0, POOL, key, PC.wedge(x, y, MEAT))


def build(K):
    K = BS.Cm(K)
    rng = random.Random(8)
    pool(K, rng)
    PC.heap(K, rng, R=R, H=0.025, z0=POOL, lumps_n=46, rolled=8, garlic=8, chilli=9)
    BS.chilli(K, 'bit5', (0.06, -0.13, POOL), 0.4, 0.7)   # the loose chilli bit at the front (ref)
    BS.garlic(K, 'bit2', (-0.1, -0.135, POOL), 0.8, 0.8)


CLIPS = {'Idle': (12, lambda f: {})}

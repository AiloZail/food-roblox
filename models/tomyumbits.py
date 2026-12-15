# ต้มยำกุ้ง: every ingredient of the board and the pot, each its own bone (Ui/Pieces takes them one by one) — ref:
# design/refs/food/tomyum-items.webp, laid out like the sheet. The whole raw prawn is PrawnRaw. Units are studs.
import math, os, random, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)) if '__file__' in globals() else 'D:/Roblox/food/models')
import tomyumkit as T

NAME = 'TomYumBits'
STUDS = 1.0
PALETTE = dict(T.RAW, GL='c4e2ec', G2='a9d0de', C1='6e1c12', C2='9a2c16', C3='d0521c', ST='b4b8be', S2='8d9299', BL='4f9fd6', MK='fbf6e6')
GLOW = set()
NOSTUD = set(PALETTE)
S = 1.25
AT = dict(
    shell1=(-1.55, 1.35, 0), shell2=(-2.0, 0.4, 0), body=(-1.35, 0.8, 0.04),
    stalk=(-0.55, 0.95, 0), piece1=(-0.1, 0.85, 0), piece2=(0.22, 0.8, 0), piece3=(0.54, 0.75, 0),
    root_=(1.5, 1.15, 0), slice1=(1.0, 0.45, 0), slice2=(1.36, 0.4, 0), slice3=(1.72, 0.46, 0),
    leaf=(-2.4, -1.25, 0.03), torn1=(-1.75, -1.2, 0.03), torn2=(-1.55, -1.0, 0.03),
    whole1=(-0.8, -0.6, 0), whole2=(-0.35, -0.5, 0), half1=(-0.75, -1.15, 0.03), half2=(-0.25, -1.1, 0.03),
    jar=(0.75, -0.85, 0), spoon=(0.83, -0.8, 0.5), can=(1.95, -0.85, 0),
)
BONES = [('root', (0, 0, 0), (0, 0, 0.1), None)] + [(n, p, (p[0], p[1], p[2] + 0.1), 'root') for n, p in AT.items()]
PREVIEW = dict(target=(0, 0.1, 0.2), ortho=6, pitch=48, shots=[], loop='Idle')


def facets(K, b, r, w, z0, z1, k, n=10):
    x, y, z = AT[b]
    for i in range(n):
        a = math.tau * i / n
        K.box((x + (r - w / 2) * math.cos(a), y + (r - w / 2) * math.sin(a), z + (z0 + z1) / 2),
              (w, 2 * math.tan(math.pi / n) * r, z1 - z0), k if isinstance(k, str) else k[i % len(k)], b, (0, 0, math.degrees(a)))


def build(K):
    T.shell(K, 'shell1', AT['shell1'], 20, S)
    T.shell(K, 'shell2', AT['shell2'], 70, S)
    T.prawn(K, 'body', AT['body'], -60, 0.2, S)
    T.lemongrass(K, 'stalk', AT['stalk'], -20, S, False)
    for i in (1, 2, 3):
        T.lemongrass(K, f'piece{i}', AT[f'piece{i}'], -20, S)
        T.slice_(K, f'slice{i}', AT[f'slice{i}'], 15 * i, S)
    T.galangal(K, 'root_', AT['root_'], S)
    T.leaf(K, 'leaf', AT['leaf'], -25, 0, 2)
    T.leaf(K, 'torn1', AT['torn1'], -15, 0, 2, (0, 6))
    T.leaf(K, 'torn2', AT['torn2'], -40, 0, 2, (5, 10))
    T.button(K, 'whole1', AT['whole1'], S)
    T.button(K, 'whole2', AT['whole2'], S * 1.08)
    T.mushroom(K, 'half1', AT['half1'], 20, S)
    T.mushroom(K, 'half2', AT['half2'], -25, S)
    # the chilli paste: what is in the jar shows through a low glass wall
    facets(K, 'jar', 0.33, 0.33, 0, 0.06, 'G2')
    facets(K, 'jar', 0.3, 0.3, 0.06, 0.52, ('C1', 'C2'))
    for z0, z1, r, k in ((0.06, 0.12, 0.345, 'GL'), (0.52, 0.6, 0.345, 'GL'), (0.6, 0.66, 0.31, 'G2'), (0.66, 0.73, 0.345, 'GL')):
        facets(K, 'jar', r, 0.05, z0, z1, k)
    x, y, _ = AT['jar']
    rng = random.Random(2)
    for i in range(12):
        a, r = math.tau * i / 12, rng.uniform(0.05, 0.22)
        w = rng.uniform(0.06, 0.1)
        K.box((x + r * math.cos(a), y + r * math.sin(a), 0.54), (w, w, 0.07), ('C3', 'C2', 'C1')[i % 3], 'jar', (0, 0, 40 * i))
    for i in range(10):
        a = math.tau * (i + 0.5) / 10
        K.box((x + 0.3 * math.cos(a), y + 0.3 * math.sin(a), rng.uniform(0.2, 0.45)), (0.03, 0.06, 0.06), 'C3', 'jar', (0, 0, math.degrees(a)))
    x, y, z = AT['spoon']
    K.limb((x, y, z), (x + 0.28, y + 0.1, z + 0.6), 0.06, 0.035, 'ST', 'spoon')
    K.limb((x + 0.26, y + 0.093, z + 0.56), (x + 0.33, y + 0.118, z + 0.71), 0.1, 0.04, 'ST', 'spoon')
    # the milk: an open can, its lid bent up at the back
    facets(K, 'can', 0.34, 0.34, 0, 0.05, 'S2', 12)
    for z0, z1, k in ((0.05, 0.25, ('ST', 'S2')), (0.25, 0.52, 'BL'), (0.52, 0.72, ('ST', 'S2'))):
        facets(K, 'can', 0.32, 0.06, z0, z1, k, 12)
    facets(K, 'can', 0.34, 0.06, 0.72, 0.78, 'ST', 12)
    facets(K, 'can', 0.27, 0.27, 0.6, 0.68, 'MK', 12)
    x, y, _ = AT['can']
    from mathutils import Vector
    R = T.frame(0, 62)
    for v, w in ((0.04, 0.3), (0.14, 0.46), (0.25, 0.5), (0.36, 0.46), (0.46, 0.3)):
        K.box(Vector((x, y + 0.24, 0.79)) + R @ Vector((0, v, 0)), (w, 0.11, 0.03), 'S2', 'can', R=R)


CLIPS = {'Idle': (12, lambda f: {})}

# ของในกระทะและบนเขียงของผัดกะเพราหมึก: the loose pieces (models/basilkit.py), each on its own bone, at rest as they lie in the
# wok. The game (Ui/BasilModel) takes the template apart into pieces; `head` and `fin` only exist on the whole raw squid.
import os, sys, math
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)) if '__file__' in globals() else 'D:/Roblox/food/models')
sys.path.insert(0, 'D:/Roblox/food/models')
import basilkit as B

NAME = 'BasilFood'
STUDS = 1.0
PALETTE, GLOW, NOSTUD = B.PALETTE, B.GLOW, B.NOSTUD
R = 0.86   # the pieces lie inside this radius
LOOK = os.environ.get('BASIL_LOOK')   # preview a stage: raw | cooked | burnt | board
if LOOK in ('cooked', 'burnt'):
    PALETTE = dict(PALETTE)
    e = 'burnt' if LOOK == 'burnt' else ''
    for k in ('squid', 'leaf', 'bits', 'pool'):
        PALETTE.update(B.COOK[k + (e or ('sauce' if k == 'pool' else ''))])
H = (0, 0, 0)


def at(p, z=0.0):
    return (p[0] * R, p[1] * R, z)


AT = {'pool': H, 'paste': H}
AT.update({f'bit{i + 1}': at(p, 0.05) for i, p in enumerate(B.BIT_AT)})
AT.update({f'ring{i + 1}': at(p, 0.06) for i, p in enumerate(B.RING_AT)})
AT.update({f'leaf{i + 1}': at(p, 0.09) for i, p in enumerate(B.LEAF_AT)})
AT.update(armsR=at(B.ARMS_AT, 0.06), armsC=at(B.ARMS_AT, 0.06), head=(0, 2.2, 0), fin=(1.2, 2.2, 0))
BONES = [('root', H, (0, 0, 0.1), None)] + [(b, p, (p[0], p[1], p[2] + 0.1), 'root') for b, p in AT.items()]
PREVIEW = dict(target=(0, 0.5, 0.1), ortho=4.2, pitch=50, shots=[], loop='Idle')


def build(K):
    show = {None: lambda b: True, 'raw': lambda b: not b.startswith(('leaf', 'armsC', 'paste', 'head', 'fin')),
            'board': lambda b: b in ('head', 'fin', 'paste', 'armsR', 'armsC')}.get(
        LOOK, lambda b: not b.startswith(('armsR', 'paste', 'head', 'fin')))
    draw = lambda b: show(b)
    if draw('pool'):
        B.pool(K, 'pool', 0.9, 0.05)
    if draw('paste'):
        B.paste(K, 'paste', AT['paste'])
    for i in range(B.BITS):
        b = f'bit{i + 1}'
        if draw(b):
            B.bits(K, b, 20 + i, AT[b])
    for i in range(B.RINGS):
        b = f'ring{i + 1}'
        if draw(b):
            B.ring(K, b, 40 + i, AT[b])
    for i, p in enumerate(B.LEAF_AT):
        b = f'leaf{i + 1}'
        if draw(b):
            B.leaf(K, b, AT[b], 1.0, p[2], 0.12 * (-1) ** i)
    if draw('armsR'):
        B.arms(K, 'armsR', AT['armsR'], 1.0, False)
    if draw('armsC'):
        B.arms(K, 'armsC', AT['armsC'], 1.0, True)
    if draw('head'):   # the eyes' block between the first ring and the arms, lying along Y (arms to -Y)
        x, y, z = AT['head']
        K.span(y - 0.14, y + 0.14, x - 0.17, x + 0.17, z - 0.17, z + 0.17, 'HG', 'head')
        K.span(y - 0.1, y + 0.1, x - 0.2, x + 0.2, z - 0.1, z + 0.12, 'HG', 'head')
        for sx in (1, -1):
            K.span(y - 0.06, y + 0.06, x + sx * 0.19, x + sx * 0.225, z - 0.02, z + 0.1, 'EY', 'head')
            K.span(y - 0.045, y - 0.005, x + sx * 0.21, x + sx * 0.245, z + 0.04, z + 0.08, 'WH', 'head')
    if draw('fin'):   # the tail tip: a stepped cone with a triangular fin each side
        x, y, z = AT['fin']
        for i, r in enumerate((0.23, 0.2, 0.165, 0.125, 0.08)):
            K.span(y + i * 0.1 - 0.02, y + (i + 1) * 0.1 - 0.02, x - r, x + r, z - r * 0.8, z + r * 0.8, 'RG' if i % 2 else 'HG', 'fin')
            K.span(y + i * 0.1 - 0.02, y + (i + 1) * 0.1 - 0.02, x - r * 0.75, x + r * 0.75, z - r, z + r, 'RG', 'fin')
        for sx in (1, -1):
            for i, w in enumerate((0.16, 0.3, 0.4, 0.34, 0.2)):
                K.span(y - 0.02 + i * 0.1, y + 0.08 + i * 0.1, x, x + sx * (w + 0.05), z + 0.02, z + 0.09,
                       'FE' if i % 2 else 'RG', 'fin')


CLIPS = {'Idle': (12, lambda f: {})}

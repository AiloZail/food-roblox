# Loose tom yum things drawn alone, only for their icons (design/mock/make_icons.py): KRUA_PIECE = Lemongrass | Mushroom | Milk | Paste
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import tomyumbits as B
import tomyumkit as T

PIECE = os.environ['KRUA_PIECE']
NAME, STUDS, PALETTE, GLOW, CLIPS = 'Icon' + PIECE, B.STUDS, B.PALETTE, B.GLOW, {}
NOSTUD = set(PALETTE)
BONES = [('root', (0, 0, 0), (0, 0, 0.1), None)]
ONLY = dict(Milk='can', Paste='jar').get(PIECE)
at = B.AT[ONLY] if ONLY else (0, 0, 0)
PREVIEW = dict(target=(at[0], at[1], 0.4 if ONLY else 0.15), ortho=2.4, pitch=30 if ONLY else 50, shots=[])


class One:
    """build()'s K, keeping only one thing"""
    def __init__(self, K):
        self.K = K

    def box(self, c, s, k, b, *a, **kw):
        if b == ONLY:
            self.K.box(c, s, k, 'root', *a, **kw)

    def limb(self, a, c, w, d, k, b, *r):
        if b == ONLY:
            self.K.limb(a, c, w, d, k, 'root', *r)

    def span(self, *a):
        if a[7] == ONLY:
            self.K.span(*a[:7], 'root')


def build(K):
    if ONLY:
        B.build(One(K))
    elif PIECE == 'Lemongrass':
        for i, (x, turn) in enumerate(((-0.28, 18), (0.02, 0), (0.3, -18))):
            T.lemongrass(K, 'root', (x, 0.02 * i, 0.05 * i), turn, 1.0, False)
    else:
        for x, y, s in ((-0.22, 0.05, 1.2), (0.24, 0.12, 1.0), (0.1, -0.28, 0.95)):
            T.button(K, 'root', (x, y, 0), s)

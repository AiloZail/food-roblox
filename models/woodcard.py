# ป้ายนับลูกค้าเดินออก (prompt 45, user picked A 2026-12-16) — ref: design/refs/ui/cards-ABC.webp row A. Studs, Z up, front = -Y.
# One bone, head in its middle; the faces are laid on in the game (Lib/WoodCards).
NAME = 'WoodCard'
STUDS = 1.0
PALETTE = dict(
    R1='b08a66', R2='a37d5a', R3='ba9673', # planks
    F1='a37c58', F2='b48d68', FS='c39e79',                # frame, studs on it
    HK='5a4636', RP='cfae7a',                             # hook, rope
)
GLOW = set()
NOSTUD = set(PALETTE)
AT = dict(board=(0, 0, 1.2))
BONES = [('root', (0, 0, 0), (0, 0, 0.1), None)] + [(n, p, (p[0], p[1], p[2] + 0.1), 'root') for n, p in AT.items()]
PREVIEW = dict(target=(0, 0, 1.2), ortho=6, pitch=10, shots=[], loop='Idle')


def build(K):
    def put(b, y0, y1, x0, x1, z0, z1, k):
        x, y, z = AT[b]
        K.span(y + y0, y + y1, x + x0, x + x1, z + z0, z + z1, k, b)

    # the board: planks in a frame, a row of studs along top and bottom, three hooks
    w, h = 2.15, 0.98
    for i, k in enumerate(('R2', 'R1', 'R3', 'R2')):
        z = -h + 0.2 + i * (2 * h - 0.4) / 4
        put('board', -0.06, 0.06, -w + 0.1, w - 0.1, z, z + (2 * h - 0.4) / 4 - 0.015, k)
    for s in (-1, 1):
        put('board', -0.12, 0.08, -w, w, *sorted((s * (h - 0.22), s * h)), 'F2')
        put('board', -0.12, 0.08, *sorted((s * (w - 0.16), s * w)), -h + 0.22, h - 0.22, 'F1')
        for i in range(14):
            x = -w + 0.2 + i * (2 * w - 0.4) / 13
            put('board', -0.18, -0.12, x - 0.07, x + 0.07, *sorted((s * (h - 0.18), s * (h - 0.04))), 'FS')
    for x in (-1.3, 0, 1.3):
        put('board', -0.24, -0.06, x - 0.05, x + 0.05, 0.6, 0.7, 'HK')
        put('board', -0.28, -0.22, x - 0.05, x + 0.05, 0.6, 0.8, 'HK')
        for s in (-1, 1):
            K.box((AT['board'][0] + x + s * 0.11, -0.2, AT['board'][2] + 0.54), (0.05, 0.05, 0.34), 'RP', 'board', (0, s * -35, 0))


CLIPS = {'Idle': (12, lambda f: {})}

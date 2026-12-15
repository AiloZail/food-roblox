# โกดังหลังครัว (prompt 43, user picked "แบบ 1 + 3" 2026-12-16) — ref: design/refs/kitchen/storeroom-2.webp. Loose pieces, one
# bone each (head at its foot, middle), that the game sets out and repeats: what is inside and the pictures on the boxes
# are the food's own models and icons. Units are studs, Z up, front = -Y.
import math

NAME = 'Storeroom'
STUDS = 1.0
PALETTE = dict(
    W1='a0663a', W2='8a5530', W3='ad7345', WD='7d4c2b', WB='b57c4c',        # the rack: three planks, dark posts, beams
    P1='d9b479', P2='c79f62',                                              # pallet
    C1='cf9f60', C2='c08e4f', C3='b17f43', CT='e6c995', CI='a5743b',        # cardboard: faces, flaps, edge, tape, inside
    B1='c99a55', B2='ae7f3e', B3='dcb473', BI='8d6430',                     # basket weave, rim, inside
    S1='c2a06c', S2='b08d59', S3='d3b582', RI='f7f4ea', R2='e8e3d2',        # sack, rice
)
GLOW = set()
NOSTUD = {'C1', 'CT', 'CI', 'BI', 'B1', 'B2', 'B3', 'S1', 'S2', 'S3', 'R2', 'C3', 'WD', 'P2'}
AT = dict(rack=(0, 0, 0), pallet=(3.2, -5.2, 0), box=(-4.4, -0.05, 3.75), open=(-4.4, -0.05, 0.35), shelf=(-9.2, -3.2, 0),
          basket=(-10.6, -2.9, 2.6), sack=(-6.0, -5.2, 0))
BONES = [('root', (0, 0, 0), (0, 0, 0.1), None)] + [(n, p, (p[0], p[1], p[2] + 0.1), 'root') for n, p in AT.items()]
PREVIEW = dict(target=(-2.5, -2, 3.2), ortho=20, pitch=24, shots=[], loop='Idle')
WOOD = ('W1', 'W2', 'W3', 'W1', 'W3', 'W2')


def build(K):
    from mathutils import Matrix

    def put(b, y0, y1, x0, x1, z0, z1, k):
        x, y, z = AT[b]
        K.span(y + y0, y + y1, x + x0, x + x1, z + z0, z + z1, k, b)

    def boards(b, y0, y1, x0, x1, z0, z1, n, keys=WOOD, gap=0.03):
        """a deck of boards running along x"""
        h = (y1 - y0) / n
        for i in range(n):
            put(b, y0 + i * h + gap / 2, y0 + (i + 1) * h - gap / 2, x0, x1, z0, z1, keys[i % len(keys)])

    # rack: three pairs of thick posts, two decks; the lowest boxes stand on the floor
    for px in (-6, 0, 6):
        for y0 in (-1.4, 0.95):
            put('rack', y0, y0 + 0.45, px - 0.24, px + 0.24, 0, 9.1, 'WD')
            put('rack', y0 - 0.05, y0 + 0.5, px - 0.3, px + 0.3, 0, 0.22, 'W2')
        for z in (1.6, 4.9, 8.2):
            put('rack', -0.95, 0.95, px - 0.12, px + 0.12, z, z + 0.3, 'W2')
    for z in (3.4, 6.6):
        for s in (-1, 1):
            a, c = (0.24, 5.76) if s > 0 else (-5.76, -0.24)
            for y0 in (-1.42, 1.14):
                put('rack', y0, y0 + 0.28, a, c, z - 0.42, z, 'WB')
            boards('rack', -1.14, 1.14, a, c, z - 0.14, z, 5)
    # pallet: five slats on three blocks' rows
    for x in (-1.0, 0, 1.0):
        put('pallet', -1.0, 1.0, x - 0.13, x + 0.13, 0, 0.23, 'P2')
    for i in range(5):
        y = -0.88 + i * 0.44
        put('pallet', y - 0.16, y + 0.16, -1.15, 1.15, 0.23, 0.35, 'P1')
    # closed box: the front stays plain for its picture
    w, d, h = 1.05, 0.95, 1.8
    put('box', -d, d, -w, w, 0, h - 0.06, 'C1')
    put('box', -d, -0.02, -w, w, h - 0.06, h, 'C2')
    put('box', 0.02, d, -w, w, h - 0.06, h, 'C2')
    put('box', -0.16, 0.16, -w - 0.01, w + 0.01, h - 0.04, h + 0.015, 'CT')
    for s in (-1, 1):
        put('box', -0.16, 0.16, *sorted((s * w, s * (w + 0.015))), h - 0.5, h, 'CT')
        put('box', -d - 0.012, -d, *sorted((s * (w - 0.07), s * w)), 0, h - 0.06, 'C3')
    put('box', -d - 0.012, -d, -w, w, 0, 0.07, 'C3')
    # open box: walls, the fill's floor, four flaps folded out
    h, t = 1.45, 0.1
    put('open', -d, -d + t, -w, w, 0, h, 'C1')
    put('open', d - t, d, -w, w, 0, h, 'C1')
    for s in (-1, 1):
        put('open', -d + t, d - t, *sorted((s * (w - t), s * w)), 0, h, 'C1')
    put('open', -d + t, d - t, -w + t, w - t, 0, 0.95, 'CI')
    x, y, z = AT['open']
    for s, rx in ((-1, 38), (1, -38)):
        a, L = math.radians(38), 0.62
        K.box((x, y + s * (d + L / 2 * math.cos(a)), z + h - L / 2 * math.sin(a)), (2 * w, L, 0.06), 'C2', 'open', (-s * 38, 0, 0))
        K.box((x + s * (w + L / 2 * math.cos(a)), y, z + h - L / 2 * math.sin(a)), (L, 2 * d - 0.06, 0.06), 'C2', 'open', (0, s * 38, 0))
    # low shelf: the lower deck sticks out before the upper, so both rows of baskets are seen and reached
    for px in (-2.75, 0, 2.75):
        put('shelf', 0.75, 1.0, px - 0.13, px + 0.13, 0, 3.0, 'W2')
        if px:                                                             # no middle post: it stood before the lower basket
            put('shelf', -1.0, -0.75, px - 0.13, px + 0.13, 0, 2.6, 'W2')
        put('shelf', -1.7, -1.45, px - 0.13, px + 0.13, 0, 0.55, 'W2')
        put('shelf', -0.75, 0.75, px - 0.09, px + 0.09, 2.2, 2.4, 'WD')
        put('shelf', -1.45, 0.75, px - 0.09, px + 0.09, 0.2, 0.4, 'WD')
    boards('shelf', -1.0, 1.0, -2.95, 2.95, 2.4, 2.6, 5, ('W3', 'WB', 'W1', 'WB', 'W3'))
    boards('shelf', -1.75, 0.75, -2.95, 2.95, 0.38, 0.55, 6, ('W3', 'WB', 'W1', 'WB', 'W3', 'W1'))
    put('shelf', 0.8, 0.95, -2.95, 2.95, 2.8, 3.0, 'WB')
    # basket: twelve-sided, three woven rows, widening to a rolled rim
    x, y, z = AT['basket']
    n = 12
    for row, (z0, z1, r) in enumerate(((0, 0.26, 0.72), (0.26, 0.52, 0.8), (0.52, 0.78, 0.88), (0.78, 0.92, 0.95))):
        for i in range(n):
            a = math.tau * (i + 0.5) / n
            k = 'B3' if row == 3 else ('B1', 'B2')[(i + row) % 2]
            K.box((x + r * math.cos(a), y + r * math.sin(a), z + (z0 + z1) / 2), (0.13 if row < 3 else 0.17, 2 * r * math.tan(math.pi / n) + 0.03, z1 - z0),
                  k, 'basket', R=Matrix.Rotation(a, 3, 'Z'))
    for e in (0.68, 0.48):
        g = math.sqrt(0.74 ** 2 - e ** 2)
        put('basket', -g, g, -e, e, 0.02, 0.5 if e > 0.5 else 0.505, 'BI')
    # rice sack: burlap, bulging in the middle, the mouth rolled down, rice heaped inside
    for z0, z1, r, k in ((0, 0.3, 0.86, 'S2'), (0.3, 0.75, 0.97, 'S1'), (0.75, 1.2, 1.0, 'S1'), (1.2, 1.6, 0.92, 'S1'), (1.6, 1.9, 0.98, 'S3')):
        for x0, x1, dd in ((-0.72, 0.72, 1), (0.72, 1, 0.72), (-1, -0.72, 0.72)):
            put('sack', -dd * r, dd * r, x0 * r, x1 * r, z0, z1, k)
    for z0, z1, r, k in ((1.9, 2.0, 0.78, 'R2'), (2.0, 2.12, 0.58, 'RI'), (2.12, 2.22, 0.32, 'RI')):
        put('sack', -r, r, -r * 0.75, r * 0.75, z0, z1, k)
        for s in (-1, 1):
            put('sack', -r * 0.7, r * 0.7, *sorted((s * r * 0.75, s * r)), z0, z1, k)


CLIPS = {'Idle': (12, lambda f: {})}

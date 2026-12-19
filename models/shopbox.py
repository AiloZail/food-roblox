# กล่องพัสดุจัดร้าน แบบ 1 กล่องกระดาษ (ผู้ใช้เลือก 2026-12-19): ref design/refs/shop/74-unbox-123.jpg row 1 panel b.
# v2-v3 (ผู้ใช้ "รูปยังไม่เหมือน ref เลย ... detail มันไม่มี"): soft darker vertical edges, a flap lip all round the top,
# flap fold lines on the lid, flat pale tape stopping short of the floor with a patch at each foot, two-cell outlined stamps
# (glass + umbrella, box + arrows), a big white sticker with a grey rim, creases and scuffs.
# ผู้ใช้ 2026-12-19 "มีสติกเกอร์ด้านหน้าแบบเป็นหมวดๆด้วยนะ": one 16 x 16 icon bone per category (CATS), the game shows
# one: Piece "ShopBox/root" + "ShopBox/i<Cat>" at the same CFrame (every bone sits on the origin).
# Units metres at real size, Z up, front = -Y. STUDS 4.5 = x1.5 like furniture (kitchenprops.BIG).
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kitchenprops as B

NAME = 'ShopBox'
STUDS = B.BIG
PALETTE = dict(CB='c2a582', CE='a68b67', CL='cdb491', CS='957b5a',          # kraft, edges, flap lip, creases/scuffs
               CD='c0a37c',                                                 # stamp ink
               TP='d6c39c', TL='e2d3b2', TE='c8b28a',                      # tape, its shine, its peeled ends
               WH='f6f4ee', GY='c9c6bd', IK='2a2624')                       # sticker, its rim, icon ink
GLOW = set()
NOSTUD = ('TP', 'TL', 'TE', 'WH', 'GY', 'IK', 'CD')

X, Y, H = 0.26, 0.25, 0.44      # half width, half depth, height (ref: near cube, a touch wider than tall)
C = 0.016                       # soft vertical edge: the corner cut
L = 0.012                       # flap lip height at the top
P = 0.0045                      # skin step: 0.02 stud at x1.5 (no shared faces)
W = 0.04                        # half tape width (ref: wide packing tape, about a sixth of the face)
SX0, SX1, SZ0, SZ1 = 0.058, 0.238, 0.125, 0.315   # sticker on the front, right of the tape (ref)

ICONS = {   # 16 x 16, top row first, '#' = ink: pixel art read at a glance, no text
    'Cook': [   # kettle grill (ref): three wavy steam lines, grated lid, rim with handles, round bowl, tripod legs
        '....#...#...#...', '...#...#...#....', '...#...#...#....', '....#...#...#...', '................',
        '..############..', '..#..#..#..#.#..', '################', '.##############.', '..############..',
        '...##########...', '.....######.....', '.......##.......', '.....#.##.#.....', '....#..##..#....',
        '...#...##...#...'],
    'Table': [  # dining table with a cloth edge and two stools
        '................', '................', '................', '################', '################',
        '.#.#.#.#.#.#.#..', '.##..........##.', '.##..........##.', '.##.###..###.##.', '.##.###..###.##.',
        '.##.#.#..#.#.##.', '.##.#.#..#.#.##.', '.##.#.#..#.#.##.', '.##.#.#..#.#.##.', '................',
        '................'],
    'Fridge': [  # two-door fridge on feet
        '..############..', '..#.....#....#..', '..#....##....#..', '..#....##....#..', '..#.....#....#..',
        '..############..', '..#..........#..', '..#.##.......#..', '..#.##.......#..', '..#.##.......#..',
        '..#..........#..', '..#..........#..', '..#..........#..', '..############..', '...##......##...',
        '................'],
    'Wash': [   # tap over a sink basin, a drop falling, the drain pipe
        '................', '......####......', '......#..##.....', '.........##.....', '..........#.....',
        '..........#.....', '................', '..........#.....', '##............##', '################',
        '################', '.##############.', '..############..', '.......##.......', '.......##.......',
        '.....######.....'],
    'Decor': [  # potted palm (the shop's decor plants)
        '....##....##....', '..####.##.####..', '.#####.##.#####.', '#....######....#', '...##.####.##...',
        '..##...##...##..', '.#.....##.....#.', '.......##.......', '.......##.......', '.......##.......',
        '....########....', '....########....', '.....######.....', '.....######.....', '......####......',
        '................'],
}
CATS = list(ICONS)
PREVIEW = dict(target=(0, 0, 0.23), ortho=0.75, pitch=25, shots=[])
BONES = B.BONES + [('i' + c, (0, 0, 0), (0, 0, 0.05), 'root') for c in CATS]

STAMP_A = (['.#...#.', '.#...#.', '..#.#..', '...#...', '...#...', '...#...', '..###..'],      # glass
           ['..###..', '.#...#.', '#######', '...#...', '...#...', '...#.#.', '....#..'])     # umbrella
STAMP_B = (['#######', '#..#..#', '#.....#', '#.....#', '#.....#', '#.....#', '#######'],      # box
           ['.#...#.', '###.###', '.#...#.', '.#...#.', '.#...#.', '.#...#.', '.......'])     # arrows up


def runs(rows):
    """('#' runs per row) -> (col0, col1, row) so each run is one box"""
    for r, line in enumerate(rows):
        c = 0
        while c < len(line):
            if line[c] == '#':
                e = c
                while e < len(line) and line[e] == '#':
                    e += 1
                yield c, e, r
                c = e
            else:
                c += 1


def on_face(K, face, a0, a1, z0, z1, k, bone='root', d0=0.0, d1=P):
    """a flat patch on one side face: a along the face (left to right seen from outside), depth d0..d1 out of it"""
    if face == 'F':
        K.span(-Y - d1, -Y - d0, a0, a1, z0, z1, k, bone)
    elif face == 'B':
        K.span(Y + d0, Y + d1, -a1, -a0, z0, z1, k, bone)
    elif face == 'L':
        K.span(-a1, -a0, -X - d1, -X - d0, z0, z1, k, bone)
    else:
        K.span(a0, a1, X + d0, X + d1, z0, z1, k, bone)


def grid(K, face, rows, a0, ztop, cell, k, bone, d0, d1):
    for c0, c1, r in runs(rows):
        on_face(K, face, a0 + c0 * cell, a0 + c1 * cell, ztop - (r + 1) * cell, ztop - r * cell, k, bone, d0, d1)


def body(K):
    K.span(-Y, Y, -X + C, X - C, 0.0, H - L, 'CB', 'root')              # kraft core, corners cut for soft edges
    K.span(-Y + C, Y - C, -X, X, 0.0, H - L, 'CB', 'root')
    for sx in (-1, 1):
        for sy in (-1, 1):
            K.box((sx * (X - C), sy * (Y - C), (H - L) / 2), (C * 1.414, C * 1.414, H - L), 'CE', 'root', (0, 0, 45))
    # the lid: two flaps meeting under the tape, a hair proud of the walls (flap lip, ref)
    for a, b in ((-X - P, -0.0015), (0.0015, X + P)):
        K.span(-Y - P, Y + P, a, b, H - L, H, 'CL', 'root')
    K.span(-Y + 0.01, Y - 0.01, -0.0015, 0.0015, H - L, H - 0.002, 'CS', 'root')   # dark gap between the flaps
    for sx in (-1, 1):                                                   # flap fold lines along both lid edges (ref)
        K.span(-Y + 0.012, -W - 0.006, sx * (X - 0.034) - 0.0015, sx * (X - 0.034) + 0.0015, H, H + P, 'CS', 'root')
        K.span(W + 0.006, Y - 0.012, sx * (X - 0.034) - 0.0015, sx * (X - 0.034) + 0.0015, H, H + P, 'CS', 'root')


def creases(K):
    """creases and scuffs printed just proud of the kraft (ref: faint lines near edges and corners)"""
    for face, a, z0, z1 in (('F', -0.21, 0.05, 0.2), ('F', 0.245, 0.33, 0.41), ('L', 0.2, 0.04, 0.16), ('L', 0.15, 0.22, 0.4),
                            ('B', -0.18, 0.1, 0.3), ('R', 0.17, 0.25, 0.4), ('R', -0.2, 0.03, 0.12)):
        on_face(K, face, a, a + 0.003, z0, z1, 'CS')
    for face, a0, a1, z in (('F', -0.23, -0.17, 0.4), ('L', -0.2, -0.12, 0.05), ('R', 0.05, 0.14, 0.38), ('B', 0.1, 0.2, 0.06)):
        on_face(K, face, a0, a1, z, z + 0.003, 'CS')


def tape(K):
    zt = H + P
    K.span(-Y - P, Y + P, -W, W, H, zt, 'TP', 'root')                    # along the seam, to the lip's outer face
    for a, b in ((-X - P, -W), (W, X + P)):                              # across, split at the seam strip: no doubled face
        K.span(-W, W, a, b, H, zt, 'TP', 'root')
    for face in 'FBLR':                                                  # down the middle of every side, stopping short
        on_face(K, face, -W, W, 0.07, H - L, 'TP')                       # of the floor (ref) ...
        on_face(K, face, -W, W, H - L, zt, 'TP', 'root', P, 2 * P)       # over the flap lip
        on_face(K, face, -W - 0.003, W + 0.003, 0.012, 0.055, 'TP')      # ... with a separate patch at the foot


def sticker(K):
    K.span(-Y - P, -Y, SX0, SX1, SZ0, SZ1, 'GY', 'root')                 # grey rim
    K.span(-Y - 2 * P, -Y - P, SX0 + 0.005, SX1 - 0.005, SZ0 + 0.005, SZ1 - 0.005, 'WH', 'root')
    cell = (SX1 - SX0 - 0.03) / 16
    only = os.environ.get('SHOPBOX_ICON')   # preview one sticker; the export carries them all
    for cat, rows in ICONS.items():
        if only and cat != only:
            continue
        grid(K, 'F', rows, SX0 + 0.015, SZ1 - 0.015, cell, 'IK', 'i' + cat, 2 * P, 3 * P)


def stamp(K, face, cells, a0, z0):
    """outlined two-cell stamp in brown ink (ref: glass + umbrella on the side, box + arrows by the sticker)"""
    cell, n, pad, t = 0.0075, 7, 0.006, 0.0025
    s = cell * n + 2 * pad
    w = 2 * s - t
    for b0, b1, c0, c1 in ((a0, a0 + w, z0, z0 + t), (a0, a0 + w, z0 + s - t, z0 + s), (a0, a0 + t, z0, z0 + s),
                           (a0 + w - t, a0 + w, z0, z0 + s), (a0 + s - t, a0 + s, z0 + t, z0 + s - t)):
        on_face(K, face, b0, b1, c0, c1, 'CD')
    for i, rows in enumerate(cells):
        grid(K, face, rows, a0 + i * (s - t) + pad, z0 + s - pad, cell, 'CD', 'root', 0.0, P)


def build(K):
    body(K)
    creases(K)
    tape(K)
    sticker(K)
    stamp(K, 'L', STAMP_A, -0.215, 0.31)    # side face, top left (ref)
    stamp(K, 'F', STAMP_B, 0.08, 0.02)      # under the sticker (ref)


CLIPS = {'Idle': (60, lambda f: {})}

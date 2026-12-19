# เนื้อหั่นบางบนเขียง (ผัดกะเพราเนื้อ ขั้นเตรียม): seven thin raw slices cut from BasilBeefRaw, laid in a fanned shingle,
# each slice lying over the far part of the one in front. Ref: design/refs/food/basil-beef-items.webp item b (approved 2026-12-17):
# long stepped-corner strips, flat marbled tops (no studs on the slices in the ref), a cream fat edge along the near side,
# a fat seam wandering along each, light pink and cream flecks. Round 2, drawn in cm like BasilBeefRaw (approved).
# Each slice is its own bone (slice1..7, front to back) so the board can add them one cut at a time.
import math, random, sys
sys.path.insert(0, 'D:/Roblox/food/models')
import basilset as BS

NAME = 'BasilBeefPrep'
STUDS = 0.06   # per cm: x2 game scale, like BasilBeefRaw
# red shades as BasilBeefRaw: RM main, RL lit fleck, RP pale pink fleck, RS side, RD underside; fat FM top, FS side
PALETTE = dict(RM='d84e4a', RL='e2665f', RP='ee928a', RK='b83a3a', RS='b0403e', RD='8e2a2c', FM='f0cdb0', FS='dcb498')
GLOW = set()
NOSTUD = set(PALETTE)
N = 7
SL = [f'slice{i + 1}' for i in range(N)]
BONES = BS.cm_bones([('root', (0, 0, 0), (0, 0, 0.02), None)] + [(b, (0, 0, 0), (0, 0, 0.02), 'root') for b in SL])
PREVIEW = dict(target=(0, 0, 2), ortho=45, pitch=40, shots=[], loop='Idle')
V = 0.0075           # 3/4-cm cells: ~18 along a slice, as the ref draws its marbling
L, W, T = 0.14, 0.07, 0.01   # slice length (Y), width (X), thickness (m)
TURN = math.radians(-28)
STEP = 0.042                   # each slice sits this far behind the one in front, along the fan
TILT = math.atan((T * 1.06 + 0.0035) / (STEP * math.cos(TURN)))   # each slice leans: near edge up on the slice in front, far edge on the board;
# the 3.5 mm is the 0.02-stud gap between faces (BRIEF ข้อ 4, no z-fighting)


def slice_(K, b, x0, y0, z0, rng, seam, tilt):
    from mathutils import Matrix, Vector
    Ry = Matrix.Rotation(tilt, 3, 'Y')   # local +X (near -> far edge) runs down toward the board
    # the fan's line of slices turns by TURN (so it runs across the view, as in the ref) but each slice keeps its own
    # heading: only its centre moves, so the slices sit skewed along the fan like a spread hand of cards
    S = Matrix.Rotation(TURN, 3, 'Z') @ Vector((x0, y0, 0)) - Vector((x0, y0, 0))
    o = Vector((x0 - W / 2, 0, z0 + W * math.sin(tilt)))

    def span(ya, yb, xa, xb, za, zb, c, b):   # a box in the slice's own frame (x from its near edge, z from its underside)
        xa, xb = xa - x0 + W / 2, xb - x0 + W / 2
        K.box(S + o + Ry @ Vector(((xa + xb) / 2, (ya + yb) / 2, (za + zb) / 2 - z0)), (xb - xa, yb - ya, zb - za), c, b, R=Ry)

    nx, ny = int(W / V), int(L / V)
    for j in range(ny):
        # stepped, rounded ends: the corner rows lose a cell or two each side
        e = min(j, ny - 1 - j)
        cut = 2 if e == 0 else (1 if e == 1 else 0)
        i0, i1 = cut, nx - cut
        y = y0 + (j + 0.5) * V - L / 2
        # underside and walls: one box for the row
        span(y - V / 2, y + V / 2, x0 + i0 * V - W / 2, x0 + i1 * V - W / 2, z0, z0 + T * 0.5, 'RD', b)
        run, k0 = [], i0
        for i in range(i0, i1):
            u = (i + 0.5) / nx                      # 0 near edge (front, -X) .. 1 far edge (+X)
            s = seam(j / ny)
            if i == i0 or (e < 2 and i == i1 - 1) or (e == 0):
                c = 'FM'                            # a one-cell fat edge along the near side and round the ends
            elif abs(u - s) < 0.06 and 0.2 < j / ny < 0.75:
                c = 'FM'                            # a short fat seam through the middle (the steak's C, cut across)
            else:
                t = rng.random()
                c = 'RP' if t < 0.14 else ('RL' if t < 0.38 else ('RK' if t < 0.41 else 'RM'))
            run.append(c)
        for i in range(i0, i1 + 1):                 # merge same-colour cells along the row
            if i == i1 or run[i - i0] != run[k0 - i0]:
                c = run[k0 - i0]
                xa, xb = x0 + k0 * V - W / 2, x0 + i * V - W / 2
                span(y - V / 2, y + V / 2, xa, xb, z0 + T * 0.5, z0 + T, c, b)
                k0 = i
        # the near wall, seen over the slice in front: red, a darker cell every third row
        span(y - V / 2, y + V / 2, x0 + i0 * V - W / 2 - 0.0004, x0 + i0 * V - W / 2, z0 + 0.001, z0 + T - 0.001,
               'RS' if j % 3 else 'RK', b)


def build(K):
    K = BS.Cm(K)
    rng = random.Random(7)
    for i, b in enumerate(SL):
        x0 = -0.1 + i * STEP
        y0 = 0.012 * math.sin(i * 0.5) + i * 0.004   # a slight fan: the back slices drift
        z0 = 0.0
        ph, amp = rng.uniform(0, 6), rng.uniform(0.12, 0.2)
        base = rng.uniform(0.35, 0.55)
        seam = lambda t, ph=ph, amp=amp, base=base: base + amp * math.sin(t * 5 + ph)
        slice_(K, b, x0, y0, z0, rng, seam, 0.0 if i == 0 else TILT)   # the front slice lies flat


CLIPS = {'Idle': (12, lambda f: {})}

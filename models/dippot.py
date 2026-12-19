# หม้อพักน้ำจิ้มซีฟู้ด (เบต้าร้านย่าง): chunk 2 of the seafood dip set. User 2026-12-19 "ใช้หม้อของเพื่อนดีกว่า ... ใช้ของเพื่อน":
# the friend's AluPot (thaicookware.build_alu_pot: same profile, colours, rim, lid, loop handles, dents) made hollow, with
# the dip inside and the new stainless ladle resting in it.
# Units metres at real size, Z up, front = -Y. STUDS 4.5 = x1.5 like AluPot. Plain math only so clipscale.py can import it.
# Bones the game drives: lid (rest = closed; pivot sits low and right so the rotation-only Open clip slides it over to lean
# on the right rim like the ref: centre ends ~0.9 R right, tilted 20 deg), sauce (hide = empty pot, scale Z = level, pivot
# on the floor), ladle (pivot = bowl centre; Scoop dips it).
import math, os, random, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import thaicookware as B
from idlekit import bone, wave
from tableware import disc, ring, _rows
from dipblender import _CapLen

NAME = 'DipPot'
STUDS = B.BIG
PALETTE = dict(B.PALETTE, S1='c3c845', S2='93ab2c', S3='6f9a2a', SY='e6d25a', SG='f5eec6', SR='d2382c', LS='a9aeb4', LD='8a8f96')   # LS: mid steel ladle, darker than the pot so it reads (ref)
GLOW = B.GLOW
NOSTUD = ('S1', 'S2', 'S3', 'SY', 'SG', 'SR')

RO, RW, FT = 0.16, 0.144, 0.02    # AluPot wall outer radius, inner radius (hollow), floor top
ZS = 0.15                         # full sauce level (rim top 0.185)
BOWL = (-0.015, 0.025, ZS + 0.02)   # ladle bowl centre, rim just above the dip

BONES = [('root', (0, 0, 0), (0, 0, 0.1), None), bone('lid', (0.106, 0, 0.185 - 0.405)), bone('sauce', (0, 0, FT)),
         bone('ladle', BOWL)]
PREVIEW = dict(target=(0, 0, 0.14), ortho=0.8, pitch=28, shots=[('Open', 0)])


def wall(K, z0, z1, k, r_in=None, r_out=None, step=0.03):
    """tableware.ring, but each row's hole stops short of its neighbours' outer edge, so steep side rows overlap and leave
    no see-through gap (ring() leaves slits where a thin wall meets a wide step; the friend's pot was solid so never showed it)"""
    r_in, r_out = r_in or RW, r_out or RO
    rows = list(_rows(r_out, 0.0, step, 0.002))
    for i, (y0, y1, w) in enumerate(rows):
        yc = (y0 + y1) / 2
        hi = math.sqrt(max(r_in * r_in - yc * yc, 0))
        for j in (i - 1, i + 1):
            if 0 <= j < len(rows):
                hi = min(hi, rows[j][2] - 0.012)
        if hi <= 0.004:
            K.span(y0, y1, -w, w, z0, z1, k, 'root')
        else:
            K.span(y0, y1, -w, -hi, z0, z1, k, 'root')
            K.span(y0, y1, hi, w, z0, z1, k, 'root')


def pot(K):
    """build_alu_pot's body, hollow: floor + stepped wall rings in the same layers and colours"""
    disc(K.span, 0.15, 0.0, FT, 'A2', 'root', step=0.03)
    keys = ['AL', 'A3', 'AL', 'AL']
    for i in range(4):
        wall(K, 0.02 + i * 0.04, 0.06 + i * 0.04, keys[i])
    wall(K, 0.17, 0.185, 'A3', 0.15, 0.172)
    wall(K, 0.18, 0.185, 'AL', RW, 0.15)             # inner lip under the rim, closes the top
    B.loop_handles(K, 0.16, 0.15, 'A4')
    for x, z in ((-0.07, 0.08), (0.05, 0.12), (0.1, 0.05)):                     # dents
        K.span(-0.163, -0.158, x - 0.02, x + 0.02, z - 0.015, z + 0.015, 'A2', 'root')


def lid(K):   # build_alu_pot's lid as is
    B.stack(K, [(0.185, 0.2, 0.165), (0.2, 0.215, 0.13), (0.215, 0.22, 0.09)], ['AL', 'A3', 'AL'], 'lid')
    K.span(-0.015, 0.015, -0.05, 0.05, 0.22, 0.25, 'A4', 'lid')
    K.span(-0.015, 0.015, -0.05, -0.035, 0.215, 0.25, 'A4', 'lid')
    K.span(-0.015, 0.015, 0.035, 0.05, 0.215, 0.25, 'A4', 'lid')


def sauce(K):
    rs = RW - 0.024   # ring rows (step 0.03) snap unevenly: keep the dip clear of the thin rows
    disc(K.span, rs, FT, ZS, 'S1', 'sauce', step=0.02)
    rng = random.Random(79)
    keys = ['SG'] * 6 + ['SR'] * 2 + ['S2'] * 4 + ['S3'] * 3 + ['SY'] * 3
    for i in range(105):                                                      # chopped chilli, garlic, coriander on top
        rr, t = rs * 0.92 * math.sqrt(rng.random()), rng.uniform(0, 2 * math.pi)
        x, y = rr * math.cos(t), rr * math.sin(t)
        if math.hypot(x - BOWL[0], y - BOWL[1]) < 0.062:
            continue
        k = keys[i % len(keys)]
        s = rng.uniform(0.007, 0.012) if k != 'SR' else rng.uniform(0.005, 0.008)
        h = s * 0.9 if k == 'SG' else 0.005
        K.box((x, y, ZS + h / 2), (s, s * rng.uniform(0.6, 1.0), h), k, 'sauce', (0, 0, rng.uniform(0, 90)))


def ladle(K):
    """the new stainless ladle (user 2026-12-19 "กระบวยเอาแบบที่เราสร้างใหม่"): round bowl with a rolled rim and dip inside,
    long thin handle up over the back-left rim, hook curled at the end"""
    bx, by, bz = BOWL
    for r, z0, z1, k in ((0.028, bz - 0.04, bz - 0.03, 'A3'), (0.042, bz - 0.03, bz - 0.016, 'LS'), (0.052, bz - 0.016, bz + 0.004, 'A3')):
        disc(K.span, r, z0, z1, k, 'ladle', cx=bx, cy=by, step=0.006)
    ring(K.span, 0.043, 0.058, bz + 0.004, bz + 0.016, 'LD', 'ladle', cx=bx, cy=by, step=0.006)   # rolled rim
    disc(K.span, 0.044, bz + 0.004, bz + 0.007, 'S1', 'ladle', cx=bx, cy=by, step=0.006)          # dip in the bowl
    for dx, dy, k in ((-0.012, 0.008, 'SG'), (0.012, -0.006, 'SR'), (0.002, 0.018, 'S2'), (0.01, 0.01, 'SG'), (-0.016, -0.012, 'SY')):
        K.box((bx + dx, by + dy, bz + 0.0095), (0.007, 0.006, 0.005), k, 'ladle')
    p0 = (bx - 0.045, by + 0.03, bz + 0.008)
    p1 = (-0.2, 0.09, 0.43)
    K.cyl(p0, p1, 0.0085, 'LS', 'ladle')
    p2 = (p1[0] - 0.006, p1[1] + 0.002, p1[2] + 0.03)                          # J hook: up, over, down, back in
    p3 = (p2[0] - 0.05, p2[1] + 0.019, p2[2] + 0.004)
    p4 = (p3[0] - 0.012, p3[1] + 0.005, p3[2] - 0.05)
    p5 = (p4[0] + 0.018, p4[1] - 0.007, p4[2] - 0.016)
    for a, b in ((p1, p2), (p2, p3), (p3, p4), (p4, p5)):
        K.cyl(a, b, 0.0085, 'LS', 'ladle')


def build(K):
    K.BOXES = _CapLen(K.BOXES)
    pot(K)
    lid(K)
    sauce(K)
    ladle(K)


L = 60
CLIPS = {'Idle': (L, lambda f: {}),
         'Open': (L, lambda f: {'lid': (0, 20, 0)}),                       # lid leans up on the right rim (ref)
         'Scoop': (L, lambda f: {'ladle': (wave(f, L, 14), 0, 0)})}       # ladle dips and lifts

# ผัดกะเพรากุ้ง: the shrimp pieces (peeled tail-on shrimp, the shell pile) drawn once for the board, wok and plate models.
# Ref: design/refs/food/basil-shrimp-items-r2.jpg (approved 2026-12-17), the raw shell matches PrawnRaw (prawn.py palette).
# Units are studs, Z up. Each piece goes on its own bone; the game recolours by part code: SHRIMP_COOK swaps raw -> cooked.
import math, random

TAU = math.tau
SHRIMP_RAW = dict(SB='d6dadd', SW='eceeef', SR='9ea6ad', TL='7c828c', TD='50566a')   # peeled: near white, grey shade, dark tail
SHRIMP_COOK = dict(SB='f4a676', SW='f9e0c8', SR='e88a5c', TL='d8623e', TD='b04a2e')  # curled orange, cream bands, red tail
SHRIMP_BURNT = dict(SB='7a3a1c', SW='9a6a4a', SR='4a2010', TL='4a2010', TD='2a120a')
SHELL = dict(HB='7d8ea3', HL='a3b1c2', HS='b8743e', HG='8a96a6')   # the peeled shells: blue-grey, pale edge, rust stain, leg sticks
PALETTE = dict(SHRIMP_RAW, **SHELL)
N_SEG = 6


def shrimp(K, b, at=(0, 0, 0), s=1.0, turn=0.0, curl=3.5):
    """a peeled shrimp, tail on, lying on its side in a C: thick end first, segments thinning round the curl to the fan.
    Each segment: a back block (SB) with a stripe on top (SR) and a paler belly block (SW) on the inside of the C."""
    r = 0.17 * s
    step = curl / N_SEG
    for i in range(N_SEG):
        a = turn + i * step
        t = (0.26 - 0.02 * i) * s          # radial thickness
        h = (0.21 - 0.017 * i) * s         # height off the board
        ln = 2 * r * math.sin(step / 2) * 1.35
        rot = (0, 0, math.degrees(a))
        c = lambda d: (at[0] + (r + d) * math.cos(a), at[1] + (r + d) * math.sin(a))
        x, y = c(t * 0.2)
        K.box((x, y, at[2] + h / 2), (t * 0.6, ln, h), 'SB', b, rot)
        x, y = c(-t * 0.3)
        K.box((x, y, at[2] + h * 0.45), (t * 0.42, ln * 0.92, h * 0.9), 'SW', b, rot)
        x, y = c(t * 0.32)
        K.box((x, y, at[2] + h + 0.012 * s), (t * 0.3, ln * 0.55, 0.024 * s), 'SR', b, rot)
    a = turn + (N_SEG - 0.5) * step               # the tail fan: three splayed paddles right off the last segment
    tx, ty = -math.sin(a), math.cos(a)
    bx, by = at[0] + r * math.cos(a) + tx * 0.03 * s, at[1] + r * math.sin(a) + ty * 0.03 * s
    for j, da in enumerate((-0.5, 0.0, 0.5)):
        aa = a + da
        px, py = bx - math.sin(aa) * 0.07 * s, by + math.cos(aa) * 0.07 * s
        K.box((px, py, at[2] + 0.025 * s), (0.09 * s, 0.15 * s, 0.04 * s), 'TL' if j != 1 else 'TD', b, (0, 0, math.degrees(aa)))


def shells(K, b, at=(0, 0, 0), s=1.0, seed=7, plates=7, sticks=4, flakes=3):
    """the peeled-off shells in a small heap (r2 item b): open curved shell plates (a floor and two walls, blue-grey with
    a pale rim and a rust stain), a few thin leg sticks poking out, small flakes round the edge. No heads."""
    rng = random.Random(seed)
    for i in range(plates):
        a, rr = rng.uniform(0, TAU), 0.15 * s * math.sqrt(rng.random())
        x, y = at[0] + rr * math.cos(a), at[1] + rr * math.sin(a)
        z = at[2] + (0.0 if rr > 0.08 * s else 0.05 * s)
        d = rng.uniform(0, 180)
        ca, sa = math.cos(math.radians(d)), math.sin(math.radians(d))
        p = lambda u: (x - u * sa, y + u * ca)   # u across the plate
        w, L, H = rng.uniform(0.13, 0.17) * s, 0.12 * s, 0.07 * s
        K.box((*p(0), z + 0.012 * s), (L, w, 0.024 * s), 'HB', b, (0, 0, d))
        for sx in (1, -1):
            K.box((*p(sx * (w / 2 - 0.012 * s)), z + H / 2 + 0.012 * s), (L * 0.95, 0.024 * s, H), 'HB', b, (0, 0, d))
            K.box((*p(sx * (w / 2 - 0.012 * s)), z + H + 0.022 * s), (L * 0.9, 0.03 * s, 0.02 * s), 'HL', b, (0, 0, d))
        K.box((*p(0), z + 0.026 * s), (L * 0.45, w * 0.5, 0.006 * s), 'HS', b, (0, 0, d))
    for i in range(sticks):
        a = TAU * (i + 0.2) / sticks + rng.uniform(-0.3, 0.3)
        x, y = at[0] + 0.12 * s * math.cos(a), at[1] + 0.12 * s * math.sin(a)
        K.box((x, y, at[2] + 0.09 * s), (0.16 * s, 0.018 * s, 0.018 * s), 'HG', b, (0, rng.uniform(-30, 30), math.degrees(a)))
    for i in range(flakes):
        a = TAU * (i + 0.6) / flakes
        x, y = at[0] + 0.25 * s * math.cos(a), at[1] + 0.22 * s * math.sin(a)
        K.box((x, y, at[2] + 0.01 * s), (0.05 * s, 0.04 * s, 0.02 * s), 'HS' if i % 2 else 'HL', b, (0, 0, rng.uniform(0, 90)))


# where the shrimp rest in the wok / on the plate, x, y in a circle of radius 1, and the C's start angle
SHRIMP_AT = [(-0.38, 0.38, 0.4), (0.3, 0.45, 2.2), (-0.45, -0.3, 4.4), (0.05, -0.02, 1.2), (0.42, -0.38, 3.3)]
# the plate holds seven (r2 item d): two at the back, three across the middle, two at the front
DISH_AT = [(-0.2, 0.55, 0.4), (0.38, 0.6, 2.2), (-0.62, 0.05, 4.4), (0.0, 0.08, 1.2), (0.62, 0.05, 3.3), (-0.3, -0.5, 5.2),
           (0.32, -0.5, 0.2)]

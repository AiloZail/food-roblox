# ผัดกะเพราเนื้อ: the beef pieces (the whole steak, one thin slice) drawn once for the raw, board, wok and plate models.
# Ref: design/refs/food/basil-beef-items.webp (approved 2026-12-17): a deep red steak with a cream fat edge, a fan of thin
# red slices, dark brown curled slices. Units are studs, Z up. The game recolours by part code: BEEF_COOK swaps raw -> cooked.
import math, random

TAU = math.tau
# BR top, BS side/underside, BM marbling streak, BF fat edge
BEEF_RAW = dict(BR='c8323c', BS='9c1e28', BM='e0707a', BF='f2dcc2')
BEEF_COOK = dict(BR='955a34', BS='6a3c1e', BM='b87a48', BF='dcae6c')
BEEF_BURNT = dict(BR='2e1a10', BS='1c100a', BM='3a2416', BF='4a3420')
PALETTE = dict(BEEF_RAW)


def steak(K, b, at=(0, 0, 0), s=1.0, seed=2):
    """the steak as bought: a stepped oval slab, cream fat along the +Y edge and round the end, a curved fat streak on top"""
    rng = random.Random(seed)
    V, A, Bh, H = 0.06 * s, 0.55 * s, 0.34 * s, 0.17 * s
    n = int(A / V) + 1
    for i in range(-n, n):
        for j in range(-n, n):
            x, y = (i + 0.5) * V, (j + 0.5) * V
            r = math.hypot(x / A, y / (Bh * (1.08 if y > 0 else 1.0)))
            if r > 1 - 0.05 * rng.random():
                continue
            fat = r > 0.84 and (y > 0.08 * s or x > 0.42 * s)
            streak = abs(math.hypot(x + 0.14 * s, y - 0.02 * s) - 0.17 * s) < V * 0.6 and x > -0.2 * s
            h = H * (1 - 0.35 * r * r)
            y0, x0 = at[1] + y - V / 2, at[0] + x - V / 2
            if fat:
                K.span(y0, y0 + V, x0, x0 + V, at[2], at[2] + h, 'BF', b)
                continue
            K.span(y0, y0 + V, x0, x0 + V, at[2], at[2] + h * 0.45, 'BS', b)
            K.span(y0, y0 + V, x0, x0 + V, at[2] + h * 0.45, at[2] + h, 'BM' if streak else 'BR', b)


def slice_(K, b, at=(0, 0, 0), s=1.0, turn=0.0, curl=0.0, seed=1):
    """one thin slice cut across the grain: a long oval, a thin fat line along one edge, pale marbling flecks on top.
    curl > 0 lifts the ends, waves the middle and thickens it, like a slice seared over high heat."""
    rng = random.Random(seed)
    n, L, W, T = 7, 0.5 * s, 0.28 * s, 0.035 * s * (1 + 0.7 * curl)
    seg = L / n
    ca, sa = math.cos(turn), math.sin(turn)
    rot = (0, 0, math.degrees(turn))
    F = 0.04 * s
    for i in range(n):
        u = (i + 0.5) / n * 2 - 1                         # -1 .. 1 along the slice
        z = at[2] + curl * s * (0.14 * u * u + 0.035 * math.sin(u * 4 + seed)) + T / 2
        w = W * math.sqrt(max(0.0, 1 - 0.75 * u * u)) * (1 + (rng.uniform(-0.1, 0.1) if curl else 0))
        lx = u * L / 2
        p = lambda off: (at[0] + lx * ca - off * sa, at[1] + lx * sa + off * ca)
        K.box((*p(-F / 2), z), (seg * 1.02, w - F, T), 'BR', b, rot)
        K.box((*p(w / 2 - F / 2), z - T * 0.1), (seg * 1.02, F, T * 0.8), 'BF', b, rot)
        K.box((*p(-F / 2), z - T * 0.35), (seg * 0.98, w - F * 1.2, T * 0.4), 'BS', b, rot)
        if i % 2:
            K.box((*p(rng.uniform(-0.3, 0.2) * w), z + T * 0.5), (seg * 0.5, w * 0.18, 0.008 * s), 'BM', b, rot)


# where the slices rest in the wok / on the plate: x, y in a circle of radius 1, and each slice's turn (radians)
SLICE_AT = [(-0.42, 0.42, 0.5), (0.3, 0.5, 2.4), (-0.6, -0.1, 1.6), (0.05, 0.1, 0.2), (0.55, 0.0, 1.1), (-0.3, -0.5, 2.9),
            (0.3, -0.48, 0.7)]

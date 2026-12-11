# Shared helpers for corals and sea plants (r2-4). Units metres, Z up, front = -Y.
import math, random
S, C, TAU = math.sin, math.cos, math.tau
EASE = lambda u: (lambda v: v * v * (3 - 2 * v))(min(max(u, 0.0), 1.0))


def rows(r, step, cx=0.0, cy=0.0):
    """rows (y0, y1, x0, x1) that fill a circle of radius r, quantised to `step`"""
    n = max(1, int(round(2 * r / step)))
    out = []
    for i in range(n):
        y0 = -r + i * 2 * r / n
        y1 = y0 + 2 * r / n
        yc = (y0 + y1) / 2
        hw = math.sqrt(max(r * r - yc * yc, 0.0))
        hw = max(step, round(hw / step) * step)
        out.append((cy + y0, cy + y1, cx - hw, cx + hw))
    return out


def disc(K, r, z0, z1, k, bone, step=0.04, cx=0.0, cy=0.0):
    for y0, y1, x0, x1 in rows(r, step, cx, cy):
        K.span(y0, y1, x0, x1, z0, z1, k, bone)


def tree(rng, p, d, L, w, depth, kids=(2, 3), spread=0.55, shrink=0.72, lift=0.35, plane=None):
    """branch segments [(a, c, w, depth)] of a coral tree; plane='xz' keeps it flat (sea fan)"""
    out = []
    c = tuple(p[i] + d[i] * L for i in range(3))
    out.append((p, c, w, depth))
    if depth == 0:
        return out
    for j in range(rng.randint(*kids)):
        ang = rng.uniform(0, TAU) if plane is None else (rng.choice((-1, 1)) * rng.uniform(0.3, 1.0))
        if plane is None:
            nd = (d[0] + spread * C(ang), d[1] + spread * S(ang), d[2] + lift)
        else:
            nd = (d[0] + spread * ang, 0.0, d[2] + lift)
        m = math.sqrt(sum(v * v for v in nd))
        nd = tuple(v / m for v in nd)
        out += tree(rng, c, nd, L * shrink * rng.uniform(0.85, 1.1), w * 0.82, depth - 1, kids, spread, shrink, lift, plane)
    return out


def sway(f, L, bones, amp=3.0, lag=0.7, axis=(1, 0.6)):
    """gentle current sway: every bone rocks on X and Y, later bones lag behind"""
    ph = TAU * f / L
    return {b: (amp * axis[0] * S(ph - lag * i), amp * axis[1] * S(ph * 0.5 + 1.3 - lag * i), 0) for i, b in enumerate(bones)}

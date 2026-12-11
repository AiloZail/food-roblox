# Shared helpers for dishes and ingredients (G-dishes.jpeg, H-ingredients.jpeg). Units metres, Z up, front = -Y.
import math
S, C, TAU = math.sin, math.cos, math.tau
EASE = lambda u: (lambda v: v * v * (3 - 2 * v))(min(max(u, 0.0), 1.0))


def ell_rows(ax, ay, v=0.02, ix=0.0, iy=0.0):
    """rows on a fixed v grid filling an ellipse ax x ay, minus an inner ellipse ix x iy; yields (y0, y1, [(x0, x1), ...])"""
    n = int(math.ceil(ay / v))
    for j in range(-n, n):
        yc = (j + 0.5) * v
        if abs(yc) >= ay:
            continue
        xo = round(ax * math.sqrt(1 - (yc / ay) ** 2) / v) * v
        if xo <= 0:
            continue
        if iy and abs(yc) < iy:
            xi = round(ix * math.sqrt(1 - (yc / iy) ** 2) / v) * v
            if 0 < xi < xo:
                yield j * v, (j + 1) * v, [(-xo, -xi), (xi, xo)]
                continue
        yield j * v, (j + 1) * v, [(-xo, xo)]


def ell(K, ax, ay, z0, z1, k, bone, v=0.02, ix=0.0, iy=0.0, cx=0.0, cy=0.0):
    for y0, y1, xs in ell_rows(ax, ay, v, ix, iy):
        for x0, x1 in xs:
            K.span(cy + y0, cy + y1, cx + x0, cx + x1, z0, z1, k, bone)


def plate(K, ax, ay, bone='plate', k1='PL', k2='PS', k3='PR', v=0.02, k4='PB'):
    """enamel plate: foot ring, flat well, stepped raised rim with a blue stripe on top (reads against white rice)"""
    ell(K, ax * 0.7, ay * 0.7, 0.0, 0.012, k2, bone, v)
    ell(K, ax, ay, 0.012, 0.03, k1, bone, v)
    ell(K, ax, ay, 0.03, 0.042, k3, bone, v, ax - 0.04, ay - 0.04)
    ell(K, ax - 0.012, ay - 0.012, 0.042, 0.048, k4, bone, v, ax - 0.03, ay - 0.03)


def serve(f, bones, lift=0.05):
    """click: the plate is lifted, offered forward and set down with a little rattle; food bones hop a beat later"""
    up = EASE(f / 8) * (1 - EASE((f - 16) / 8))
    r = {'root_loc': (0, -0.03 * up, lift * up), 'plate': (-5 * up, 0, 0)}
    rattle = (1 - EASE((f - 24) / 12)) if f > 24 else 0
    for i, b in enumerate(bones):
        hop = EASE((f - 3 - i) / 5) * (1 - EASE((f - 12 - i) / 6))
        r[b] = (4 * hop + 2 * rattle * S(f * 2 + i), 2 * rattle * S(f * 1.7 + i), 0)
    return r


def simmer(f, L, bones, amp=1.0):
    """idle: food quivers as if still hot (steam comes from the stand fx)"""
    ph = TAU * f / L
    r = {'plate': (0.5 * S(ph), 0.5 * S(ph + 1.6), 0)}   # plate rocks a hair on the table so no part is dead still
    for i, b in enumerate(bones):
        r[b] = (amp * S(ph * 2 + i * 1.3), amp * 0.7 * S(ph * 3 + i), 0)
    r['root_loc'] = (0, 0, 0)
    return r

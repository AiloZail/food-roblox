# Shared stepped-circle helpers for round kitchen props (wok, trays). span order is (y0, y1, x0, x1, z0, z1).
import math


def rows(r, cy=0.0, step=0.02):
    """stepped circle of radius r centred on y=cy: yields (y0, y1, half-width) rows"""
    n = int(round(2 * r / step))
    for i in range(n):
        y0 = cy - r + i * step; yc = y0 + step / 2
        w = math.sqrt(max(r * r - (yc - cy) ** 2, 0))
        if w > step * 0.3: yield y0, y0 + step, round(w / 0.01) * 0.01


def disc(span, r, z0, z1, k, bone, cx=0.0, cy=0.0, step=0.02):
    for y0, y1, w in rows(r, cy, step):
        span(y0, y1, cx - w, cx + w, z0, z1, k, bone)


def ring(span, r_in, r_out, z0, z1, k, bone, cx=0.0, cy=0.0, step=0.02):
    for y0, y1, w in rows(r_out, cy, step):
        yc = (y0 + y1) / 2
        hi = math.sqrt(max(r_in * r_in - (yc - cy) ** 2, 0)) if abs(yc - cy) < r_in else 0
        hi = round(hi / 0.01) * 0.01
        if hi <= 0: span(y0, y1, cx - w, cx + w, z0, z1, k, bone)
        else:
            span(y0, y1, cx - w, cx - hi, z0, z1, k, bone)
            span(y0, y1, cx + hi, cx + w, z0, z1, k, bone)

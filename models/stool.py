# เก้าอี้ลูกค้า 1 ตัว (prompt 34, user chose A 2026-12-14: "a") — ref: design/refs/shop/stool-ABC.jpg column 1: a red plastic
# Thai street stool standing alone, square studded seat with a soft chamfered edge, four splayed thin legs, tall window
# openings between the legs over a low band, open to the floor below it, one scuffed corner.
# Proportions from the ref (user 2026-12-14 "อยากให้ออกแบบมาให้ตรง"): about as tall as it is wide at the feet, seat 0.82
# of the foot width, thin legs round tall windows. Height = CustomerLook.SeatHeight (studs); STOOL_H overrides it to build the height options.
import os

NAME = 'Stool'
STUDS = 4.5  # same as Stools / ShopTable; game size = metres x 4.5
PALETTE = dict(R1='e0463a', R2='c23328', R3='9c271f', SC='f08a78')
GLOW = set()
H = float(os.environ.get('STOOL_H', '2.3')) / STUDS   # seat top, metres
F = 0.48 * H               # foot half width: as wide at the feet as it is tall
S = 0.82 * F               # seat half width
LEG = 0.13 * F             # leg half thickness: thin frame round big window openings, like the ref
BONES = [('root', (0, 0, 0), (0, 0, 0.1), None)]
PREVIEW = dict(target=(0, 0, H / 2), ortho=H * 2.4, shots=[('Still', 1)], loop='Still')


def build(K):
    span = K.span
    seat, rim, apron, band = 0.06 * H, 0.05 * H, 0.13 * H, 0.35 * H
    span(-S + 0.012, S - 0.012, -S + 0.012, S - 0.012, H - seat, H, 'R1', 'root')            # seat top (studded)
    span(-S, S, -S, S, H - seat - rim, H - seat, 'R1', 'root')                                # seat rim: the chamfer step
    t = 0.1 * S  # apron wall thickness
    za, zb = H - seat - rim - apron, H - seat - rim
    for y0, y1, x0, x1 in ((-S, -S + t, -S, S), (S - t, S, -S, S), (-S, S, -S, -S + t), (-S, S, S - t, S)):
        span(y0, y1, x0, x1, za, zb, 'R2', 'root')                                             # apron over the windows
    # legs splay out in 4 small steps from under the apron to the floor (reads as one slanted leg)
    w0, w2 = S - LEG, F - LEG
    n = 4
    for k in range(n):
        w = w0 + (w2 - w0) * (k + 0.5) / n
        z1, z0 = za - za * k / n, za - za * (k + 1) / n
        for sx in (1, -1):
            for sy in (1, -1):
                span(sy * w - LEG, sy * w + LEG, sx * w - LEG, sx * w + LEG, z0, z1 + 0.002, 'R2', 'root')
    # cut corners at the top of each window (the ref's openings are octagon-like): a small block inside each corner
    g = 0.07 * H
    w = w0 + (w2 - w0) * 0.5 / n
    for sx in (1, -1):
        for sy in (1, -1):
            i = w - LEG  # the leg's inner edge, where the window starts
            # on the x = sx*S face next to the leg at y = sy*w, and on the y = sy*S face next to the leg at x = sx*w
            span(*sorted((sy * i, sy * (i - g))), *sorted((sx * (S - t), sx * S)), za - g, za, 'R2', 'root')
            span(*sorted((sy * (S - t), sy * S)), *sorted((sx * i, sx * (i - g))), za - g, za, 'R2', 'root')
    for sx in (1, -1):
        for sy in (1, -1):  # worn darker foot under each leg
            w = w0 + (w2 - w0) * (n - 0.5) / n
            span(sy * w - LEG - 0.003, sy * w + LEG + 0.003, sx * w - LEG - 0.003, sx * w + LEG + 0.003, 0.0, 0.03 * H, 'R3', 'root')
    # low band ties the legs: the bottom of the window openings
    wb = w0 + (w2 - w0) * (1 - band / za)  # leg centre at band height
    b, bt = wb + LEG * 0.5, 0.06 * S
    for y0, y1, x0, x1 in ((-b, -b + bt, -b, b), (b - bt, b, -b, b), (-b, b, -b, -b + bt), (-b, b, b - bt, b)):
        span(y0, y1, x0, x1, band - 0.06 * H, band, 'R2', 'root')
    # one scuffed corner: pale scratches on the seat rim and down that leg
    e = 0.004
    span(S - 0.3 * S, S + e, S - 0.08 * S, S + e, H - seat - rim * 0.8, H - seat - rim * 0.3, 'SC', 'root')
    span(S - 0.08 * S, S + e, S - 0.25 * S, S + e, za + apron * 0.4, za + apron * 0.6, 'SC', 'root')
    span(w2 + LEG - e, w2 + LEG + e, w2 - 0.3 * LEG, w2 + 0.5 * LEG, 0.1 * band, 0.4 * band, 'SC', 'root')


def still(f):
    return {}


CLIPS = {'Still': (2, still)}

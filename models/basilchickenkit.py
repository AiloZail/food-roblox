# ผัดกะเพราไก่: the chicken pieces (the whole thigh, the bone) drawn once for the raw, board, wok and plate models; the
# mince itself is basilporkkit's heap in chicken colours. Ref: design/refs/food/basil-chicken-items-r2.jpg (approved
# 2026-12-17): a pink thigh with pale yellow skin over the top and a bone sticking out, a heap of chunky pale pink bits and
# the bone set beside it, pale golden crumbly mince. Units are studs, Z up. CHICKEN_COOK swaps raw -> cooked.
import math

# the mince (same part codes as basilporkkit, so the wok code recolours both alike)
CHICKEN_RAW = dict(MP='f2bcb0', MS='e4a89c', MF='f6d8cc', MK='e4a89c')
CHICKEN_COOK = dict(MP='e2c08c', MS='cca070', MF='ecd2a4', MK='b88a58')
CHICKEN_BURNT = dict(MP='3a2414', MS='24160c', MF='4a3020', MK='1c1008')
# the thigh: TP pink meat, TD its shade, TS yellow skin, TK skin shade; bone NB, its shade ND, the marrow NM
THIGH = dict(TP='f2c6be', TD='e4b0aa', TS='f4e8c8', TK='e8d6ae', NB='f4ecd8', ND='e0d4b6', NM='eab0a8')
PALETTE = dict(CHICKEN_RAW, **THIGH)


def thigh(K, b, at=(0, 0, 0), s=1.0):
    """the thigh as bought (item a): a rounded meaty lump lying on its side, the wide cut end at -x showing pink meat with
    the round bone end in it, pale yellow skin wrapped over the top and down the near side of the middle, tapering to the
    knee at +x where the bone sticks out with its knobbly end"""
    V = 0.06 * s
    x0, x1 = -0.5 * s, 0.32 * s
    for i in range(int((x1 - x0) / V)):
        x = x0 + (i + 0.5) * V
        u = (x - x0) / (x1 - x0)                                # 0 at the cut end, 1 at the knee
        f = math.sqrt(max(0.0, 1 - ((u - 0.25) / 0.78) ** 2)) * (1 - 0.55 * max(0.0, u - 0.3) / 0.7)   # wide end, tapering
        ry = s * (0.32 * f + 0.02)   # half width
        rz = s * (0.32 * f + 0.02)   # height
        n = int(ry / V) + 1
        for j in range(-n, n):
            y = (j + 0.5) * V
            if abs(y) > ry:
                continue
            h = rz * math.sqrt(max(0.0, 1 - (y / ry) ** 2)) * 2
            if h < V * 0.5:
                continue
            skin = 0.07 < u < 0.62 + 0.06 * math.sin(y / s * 14)       # the skin over the top half, ragged edge toward the knee
            end = i == 0
            top = 'TP' if end else ('TS' if skin else 'TP')
            side = 'TD' if end else ('TK' if skin else 'TD')
            K.span(at[1] + y - V / 2, at[1] + y + V / 2, at[0] + x - V / 2, at[0] + x + V / 2, at[2], at[2] + h * 0.55, side, b)
            K.span(at[1] + y - V / 2, at[1] + y + V / 2, at[0] + x - V / 2, at[0] + x + V / 2, at[2] + h * 0.55, at[2] + h, top, b)
    # the bone end in the cut face: a pale square ring with a pink middle, standing proud of the face
    zc = at[2] + 0.26 * s
    K.box((at[0] + x0 - 0.02 * s, at[1], zc), (0.04 * s, 0.14 * s, 0.14 * s), 'NB', b)
    K.box((at[0] + x0 - 0.045 * s, at[1], zc), (0.02 * s, 0.07 * s, 0.07 * s), 'NM', b)
    # the bone out of the knee: a shaft and a knobbly end
    bone(K, b, (at[0] + x1 + 0.08 * s, at[1], at[2] + 0.1 * s), 0.45 * s, 0.0, shaft_from=-0.25)


def bone(K, b, at=(0, 0, 0), L=0.75, turn=0.0, shaft_from=-0.5):
    """a thigh bone: a pale shaft with a knobbly two-lump end at each end (item b), lying flat; shaft_from > -0.5 keeps the
    near end hidden in the meat (item a)"""
    t = L / 0.75 * 0.12
    ca, sa = math.cos(turn), math.sin(turn)
    p = lambda u, v, z: (at[0] + u * ca - v * sa, at[1] + u * sa + v * ca, at[2] + z)
    rot = (0, 0, math.degrees(turn))
    u0 = shaft_from * L
    K.box(p((u0 + L * 0.4) / 2, 0, t / 2), (L * 0.4 - u0, t * 0.8, t * 0.8), 'NB', b, rot)
    K.box(p((u0 + L * 0.4) / 2, -t * 0.25, t * 0.86), (L * 0.4 - u0, t * 0.3, t * 0.12), 'ND', b, rot)   # its shade line
    for end in ((1,) if shaft_from > -0.5 else (1, -1)):
        u = end * L * 0.42
        for sv in (1, -1):                                   # the two round lumps of the joint
            K.box(p(u, sv * t * 0.55, t * 0.75), (t * 1.1, t * 1.0, t * 1.5), 'NB', b, rot)
        K.box(p(u + end * t * 0.45, 0, t * 0.75), (t * 0.4, t * 0.9, t * 1.2), 'ND', b, rot)

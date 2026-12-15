# กระทะไทยดำ ด้ามไม้ยาว (the wok of the stir-fry minigame) — ref: design/refs/equipment/thai-wok-ABC.jpg A (user picked A
# 2026-12-15): black faceted bowl with a thick rim, steel bracket with rivets, long square wooden handle.
# Units are studs. The bowl's floor is at z 0 in the middle; the handle points to the front (-Y) and up a little.
import os, sys, math
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)) if '__file__' in globals() else 'D:/Roblox/food/models')
sys.path.insert(0, 'D:/Roblox/food/models')

NAME = 'WokPan'
STUDS = 1.0
PALETTE = dict(K1='3c3d42', K2='2c2d32', K3='505259', K4='1f2024', KF='45474e', ST='b9bec6', S2='8b9099', RV='d7dbe0',
               W1='a8622e', W2='8a4c22', W3='c07a40', WH='5a3016')
GLOW = set()
BONES = [('root', (0, 0, 0), (0, 0, 0.2), None), ('pan', (0, 0, 0), (0, 0, 0.2), 'root')]
PREVIEW = dict(target=(0, -0.7, 0.3), ortho=4.6, pitch=45, shots=[], loop='Idle')
N = 16
#       z0    z1    radius of the inner face
WALL = [(0.0, 0.14, 0.86), (0.12, 0.30, 1.04), (0.28, 0.48, 1.18), (0.46, 0.66, 1.28)]
T = 0.11


def build(K):
    b = 'pan'
    v = 0.12
    for j in range(-8, 8):   # floor
        y = (j + 0.5) * v
        if abs(y) < 0.94:
            w = math.sqrt(0.94 ** 2 - y * y)
            K.span(y - v / 2, y + v / 2, -w, w, -0.08, 0.0, 'KF', b)
    for li, (z0, z1, r) in enumerate(WALL):
        for i in range(N):
            a = math.tau * (i + 0.5) / N
            seg = 2 * math.tan(math.pi / N) * (r + T) + 0.004
            K.box(((r + T / 2) * math.cos(a), (r + T / 2) * math.sin(a), (z0 + z1) / 2), (T, seg, z1 - z0),
                  (('K3', 'KF') if li < 3 else ('K1', 'K2'))[(i + li) % 2], b, (0, 0, math.degrees(a)))
    for i in range(N):   # outside skirt, darker and stepped; the thick rim on top
        a = math.tau * (i + 0.5) / N
        for z0, z1, r, k in ((-0.04, 0.16, 0.98, 'K4'), (0.14, 0.34, 1.16, 'K2'), (0.32, 0.5, 1.3, 'K1')):
            seg = 2 * math.tan(math.pi / N) * (r + 0.06) + 0.004
            K.box(((r + 0.03) * math.cos(a), (r + 0.03) * math.sin(a), (z0 + z1) / 2), (0.06, seg, z1 - z0), k, b, (0, 0, math.degrees(a)))
        r = 1.27
        K.box(((r + 0.1) * math.cos(a), (r + 0.1) * math.sin(a), 0.71), (0.2, 2 * math.tan(math.pi / N) * (r + 0.2), 0.12),
              'K2' if i % 2 else 'K1', b, (0, 0, math.degrees(a)))
    # handle: rivets inside the wall, steel bracket, square wood grip with a dark hole plug and a steel end cap
    up = math.radians(14)
    c, s = math.cos(up), math.sin(up)
    at = lambda d, x=0.0, h=0.0: (x, -(1.3 + d * c - h * s), 0.52 + d * s + h * c)
    R = (-14, 0, 0)
    for x, z in ((-0.13, 0.42), (0.13, 0.42), (0, 0.57)):
        K.box((x, -1.17, z), (0.09, 0.05, 0.09), 'RV', b)
    K.box(at(0.22), (0.26, 0.5, 0.16), 'ST', b, R)
    K.box(at(0.05), (0.4, 0.16, 0.2), 'S2', b, R)
    K.box(at(1.15), (0.32, 1.5, 0.3), 'W1', b, R)
    K.box(at(1.15, 0, 0.0), (0.36, 1.36, 0.2), 'W2', b, R)
    K.box(at(1.15, 0, 0.14), (0.2, 1.4, 0.08), 'W3', b, R)
    K.box(at(0.46), (0.4, 0.12, 0.36), 'S2', b, R)
    K.box(at(1.94), (0.36, 0.12, 0.34), 'S2', b, R)
    K.box(at(1.7, 0, 0.17), (0.1, 0.1, 0.06), 'WH', b, R)


CLIPS = {'Idle': (12, lambda f: {})}

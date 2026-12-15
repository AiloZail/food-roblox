# กำสมุนไพรยัดท้องปลา (herb bundle for the salt-crusted fish): ref design/refs/food/herb-bundle.png slot 4, leaves from
# slot 1 (approved 2026-12-15). Three bruised lemongrass stalks folded in half: the fold stands up at the back, the pale
# cut ends fan out at the front, the stalks cross under the tie, two figure-8 kaffir lime leaves stick out behind. Lies flat
# beside the board; the player drags it into the fish's belly once (kitchen-steps ปลาเผาเกลือ, A).
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)) if '__file__' in globals() else 'D:/Roblox/food/models')

NAME = 'HerbBundle'
STUDS = 3.0  # same as SaltSnapper: about half the fish's body long
PALETTE = dict(LB='eaf0c0', LW='cbe292', LG='a8d068', LT='86bd4e', KL='2f9a3e', KD='237a30', KS='7ad06a', TY='a9cf72')
GLOW = set()
BONES = [('root', (0, 0, 0), (0, 0, 0.05), None), ('bundle', (0, 0, 0.02), (0, 0.1, 0.02), 'root')]
PREVIEW = dict(target=(0, 0, 0.03), ortho=0.42, pitch=45, shots=[], loop='Idle')
B = 'bundle'
T = 0.018      # stalk thickness
TIE = -0.005   # y of the tie, where the stalks cross


def stalk(K, deg, z, back, front):
    """folded stalk through the tie at `deg` from the y axis: lower leg with the bulb, upper leg ending short beside it"""
    a = math.radians(deg)

    def at(d, zz, turn=0.0, side=0.0):
        t = a + math.radians(turn)
        return math.sin(t) * d + math.cos(a) * side, TIE + math.cos(t) * d - math.sin(a) * side, zz

    # end to end, never nested: ModelBuild pushes nearly level faces of two colours apart and the tips flew off
    for d0, d1, w, k in ((back, -front * 0.45, T, 'LG'), (-front * 0.45, -front * 0.72, T + 0.004, 'LW'),
                         (-front * 0.72, -front, T + 0.01, 'LB'), (-front, -front - 0.012, T, 'LW')):   # bulb, trimmed root end
        K.limb(at(d0, z), at(d1, z), w, w, k, B)
    up = z + 0.026
    K.limb(at(back, z - T * 0.3), at(back + 0.004, up + T * 0.3), T, T * 0.8, 'LT', B)   # the fold, standing up
    K.limb(at(back, up), at(0.01, z + 0.015), T, T, 'LW', B)                          # upper leg back down to the tie


def leaf(K, x, y, z, deg):
    """figure-8 kaffir lime leaf, flat: small lobe at the stem, waist, big lobe; `deg` = the way it points"""
    from mathutils import Matrix, Vector
    R = Matrix.Rotation(math.radians(-deg), 3, 'Z')

    def put(y0, y1, w, z0, z1, k):
        v = R @ Vector((0, (y0 + y1) / 2, 0))
        K.box((x + v.x, y + v.y, z + (z0 + z1) / 2), (2 * w, y1 - y0, z1 - z0), k, B, R=R)

    for n, (y0, y1, w) in enumerate(((0.0, 0.036, 0.013), (0.005, 0.031, 0.019), (0.036, 0.042, 0.007), (0.042, 0.092, 0.015),
                                     (0.047, 0.086, 0.022), (0.053, 0.079, 0.026))):
        put(y0, y1, w, 0, 0.006, 'KL')
    put(-0.008, 0.09, 0.0018, 0.006, 0.0085, 'KS')


def build(K):
    stalk(K, 24, 0.015, 0.08, 0.125)
    stalk(K, -22, 0.027, 0.09, 0.115)
    stalk(K, 3, 0.039, 0.10, 0.12)
    leaf(K, -0.018, 0.02, 0.02, -42)
    leaf(K, 0.02, 0.012, 0.02, 58)
    for x0, x1, z0, z1 in ((-0.02, 0.02, 0.054, 0.061), (-0.026, -0.019, 0.0, 0.056), (0.019, 0.026, 0.0, 0.056)):   # the tie
        K.span(TIE - 0.011, TIE + 0.011, x0, x1, z0, z1, 'TY', B)
    K.span(TIE - 0.013, TIE + 0.013, 0.002, 0.018, 0.059, 0.068, 'TY', B)   # its knot


CLIPS = {'Idle': (12, lambda f: {})}

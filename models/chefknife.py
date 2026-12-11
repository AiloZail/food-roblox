# มีดคม (ครัวขั้นต่อไป) — ref: design/refs/equipment/B-kitchen-upgrade.jpeg (row 5) gave a cleaver like the starter set, so
# per the note in prompts/03 it is made a long pointed chef knife to read as a different, sharper tool: tapered blade with a
# bright edge line and a stepped point, bolster, wooden handle with rivets. Shown standing on its edge, turning slowly.
import math
TAU = math.tau

NAME = 'ChefKnife'
STUDS = 6.0  # x2 game scale for small/handheld/catch items (user 2026-12-10 picked B: "เหมือนเราไปเที่ยวเมืองมด"); real-scale value was 3.0:~3 studs per real metre (user: "ให้เทียบกับขนาดของตัวในเกมนะ"); 0.33 m long
PALETTE = dict(ST='c9ced6', SL='f1f4f8', SD='8d929b', HD='8a5530', HN='5c3520', RV='d9dde3')
GLOW = set()
Z0 = 0.10   # float height above the pedestal
BONES = [('root', (0, 0, 0), (0, 0, 0.1), None), ('knife', (0, 0, Z0 + 0.03), (0, 0, Z0 + 0.13), 'root')]
PREVIEW = dict(target=(0, 0, Z0 + 0.03), ortho=0.6, shots=[('Spin', 15)], loop='Spin')


def build(K):
    span = K.span
    t = 0.008
    # blade along -X: height steps down towards the point, bright edge strip along the bottom, darker spine
    for i, (x0, x1, h) in enumerate(((-0.06, 0.0, 0.05), (-0.11, -0.06, 0.046), (-0.15, -0.11, 0.04),
                                     (-0.18, -0.15, 0.032), (-0.20, -0.18, 0.022), (-0.215, -0.20, 0.012))):
        span(-t, t, x0, x1, Z0, Z0 + h, 'ST', 'knife')
        span(-t - 0.001, t + 0.001, x0, x1, Z0, Z0 + 0.008, 'SL', 'knife')
    span(-t - 0.001, t + 0.001, -0.11, 0.0, Z0 + 0.044, Z0 + 0.05, 'SD', 'knife')
    span(-0.012, 0.012, 0.0, 0.015, Z0 + 0.012, Z0 + 0.056, 'SD', 'knife')         # bolster
    span(-0.013, 0.013, 0.015, 0.125, Z0 + 0.022, Z0 + 0.05, 'HD', 'knife')         # handle
    span(-0.014, 0.014, 0.115, 0.13, Z0 + 0.02, Z0 + 0.052, 'HN', 'knife')
    for x in (0.04, 0.07, 0.10):
        span(-0.014, 0.014, x, x + 0.008, Z0 + 0.032, Z0 + 0.04, 'RV', 'knife')
    # detail level C (user pick 2026-12-10): every side gets something to look at
    span(-t - 0.002, t + 0.002, -0.10, -0.06, Z0 + 0.026, Z0 + 0.032, 'SD', 'knife')   # etched maker's mark
    span(-t - 0.0015, t + 0.0015, -0.18, 0.0, Z0 + 0.008, Z0 + 0.011, 'SD', 'knife')   # bevel line above the edge
    span(-0.015, 0.015, 0.122, 0.13, Z0 + 0.03, Z0 + 0.042, 'RV', 'knife')            # end-cap pin


def spin(f):   # slow turntable with a gentle bob and a tilt so the edge catches the light
    return {'knife': (0, 8 * math.sin(TAU * f / 90), 360 * f / 90), 'root_loc': (0, 0, 0.02 * math.sin(TAU * f / 90))}


CLIPS = {'Spin': (90, spin)}

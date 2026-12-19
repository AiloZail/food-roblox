# รถสองแถวแดง: the lobby ride + the opening cutscene truck (refs: design/refs/ui/lobby/67-lobby-truck-123-r2.jpg panel 1 =
# outside, 72-lobby-ride-123.jpg panels 1-2 = inside; prompt design/prompts/67-lobby-truck-cutscene.md).
# Units are STUDS (STUDS = 1), Z up, front = -Y, ground at z = 0. Game vehicle space (Config/Cutscene): vehicle x = -x here,
# vehicle y = z - 1.5 (the invisible Vehicle box is 3 tall, its middle 1.5 up), vehicle z = y here. Sizes follow the old
# box truck (Cutscene.Truck): seat tops at 3.25 (vehicle 1.75) under the riders at vehicle x +-1.8, z 1.5 and 4.
import math

NAME = 'Songthaew'
STUDS = 1
PALETTE = dict(
    RD='d6382a', R2='a8261c', R3='dc3a2c', RK='741410',          # body red, dark red trim, light red roof top, shadow red
    ST='c4cad2', S2='8f969f', S3='e4e8ec', HK='2c2c30',          # steel, dark steel, chrome, black trim
    TY='2a2a2c', SG='4a4a52',                                    # tyre rubber, cab seats
    W1='b47c44', W2='8a5a30', W4='cc9658',                       # bench wood
    F1='5e5e62', F3='6a6a6e', F2='38383c',                       # floor slats, gaps
    HL='f6f0d2', AM='f2a024', TL='d81e18', WL='eeeeea',          # head lamp, amber, tail red, reverse white
    PY='f2d24a', BL='3a6ec4', RP='b48a52', BR='c8a040',                       # yellow plate (public transport), blue roof band, rope loop
    Q1='a8d4e8',                                                 # glass
)
GLOW = set()
GLASS = {'Q1'}
NOSTUD = ('Q1',)                                                 # glass: no studs (ModelBuild: Glass wins)
BONES = [('root', (0, 0, 0), (0, 0, 0.5), None),
         ('wheelF', (0, -3.8, 1.0), (0, -3.8, 1.5), 'root'),
         ('wheelR', (0, 4.2, 1.0), (0, 4.2, 1.5), 'root')]
L_ROLL = 30
CLIPS = {
    'Idle': (60, lambda f: {}),
    # one wheel turn per clip; the ride sets the playback speed from the vehicle's speed (wheel radius 1 stud)
    'Roll': (L_ROLL, lambda f: {'wheelF': (-360 * f / L_ROLL, 0, 0), 'wheelR': (-360 * f / L_ROLL, 0, 0)}),
}
PREVIEW = dict(target=(0, 0.2, 3.9), ortho=17, pitch=16, shots=[])

# ---- main measures ----
WR, WX0, WX1 = 1.0, 2.2, 3.0          # wheel radius, tyre inner / outer x
YF, YR = -3.8, 4.2                    # wheel centres (the old truck's)
FRONT, CABF, CABB = -6.2, -3.7, -0.6  # bonnet front face, windscreen foot, cab back face (bed starts here)
BED_END = 6.4
XB, XC = 3.0, 2.9                     # bed side / cab side outer x
Z_LOW, Z_BELT, Z_CABTOP = 1.3, 3.1, 4.8
Z_FLOOR = 2.22                        # slat tops
Z_WALL = 3.9                          # bed wall top (riders' backs), steel sill above
RY0, RY1 = -1.6, 7.0                  # roof canopy front / back
RX = 3.35                             # roof half width
Z_EAVE, ARCH = 6.95, 0.5              # roof top at the eaves, rise to the crown
RT = 0.2                              # roof plate thickness


def z_roof(x):
    return Z_EAVE + ARCH * (1 - (x / RX) ** 2)


def build(K):
    from mathutils import Matrix, Vector

    def B(x0, x1, y0, y1, z0, z1, k, bone='root'):
        K.span(min(y0, y1), max(y0, y1), min(x0, x1), max(x0, x1), min(z0, z1), max(z0, z1), k, bone)

    def M(x0, x1, y0, y1, z0, z1, k, bone='root'):
        """mirrored pair on both sides (x0, x1 given for the +x side)"""
        B(x0, x1, y0, y1, z0, z1, k, bone)
        B(-x0, -x1, y0, y1, z0, z1, k, bone)

    def tilt_y(x0, z0, x1, z1, y0, y1, t, k, off=0.0):
        """a plate from (x0,z0) to (x1,z1) across x, running y0..y1 along the truck, t thick below the line (off pushes it
        further down along its normal)"""
        dx, dz = x1 - x0, z1 - z0
        ln = math.hypot(dx, dz)
        ux = Vector((dx / ln, 0, dz / ln))
        n = Vector((-ux.z, 0, ux.x))                                 # up-facing normal
        c = Vector(((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2)) - n * (t / 2 + off)
        R = Matrix((ux, Vector((0, 1, 0)), n)).transposed()
        K.box(c, (ln + 0.04, y1 - y0, t), k, 'root', R=R)

    def arc_plates(y0, y1, t, k, off=0.0, n=10):
        for i in range(n):
            xa, xb = -RX + 2 * RX * i / n, -RX + 2 * RX * (i + 1) / n
            tilt_y(xa, z_roof(xa), xb, z_roof(xb), y0, y1, t, k, off)

    def cyl_x(xa, xb, y, z, r, k, bone='root', seg=16):
        K.cyl((xa, y, z), (xb, y, z), r, k, bone, seg)

    # ================= wheels, axles, running gear =================
    for yc, bone in ((YF, 'wheelF'), (YR, 'wheelR')):
        for s in (1, -1):
            cyl_x(s * WX0, s * WX1, yc, WR, WR, 'TY', bone, 20)                 # tyre
            cyl_x(s * (WX0 + 0.06), s * (WX0 - 0.0), yc, WR, 0.82, 'TY', bone, 20)   # inner sidewall bulge
            cyl_x(s * (WX1 - 0.01), s * (WX1 + 0.06), yc, WR, 0.6, 'S3', bone)  # big silver hub cap
            cyl_x(s * (WX1 + 0.06), s * (WX1 + 0.09), yc, WR, 0.44, 'S2', bone)  # inner ring
            cyl_x(s * (WX1 + 0.09), s * (WX1 + 0.14), yc, WR, 0.17, 'HK', bone)  # centre cap
            for i in range(5):                                                  # lug nuts
                a = math.tau * i / 5 + 0.3
                cy, cz = yc + 0.3 * math.cos(a), WR + 0.3 * math.sin(a)
                B(s * (WX1 + 0.09), s * (WX1 + 0.13), cy - 0.05, cy + 0.05, cz - 0.05, cz + 0.05, 'S3', bone)
        cyl_x(-WX0, WX0, yc, WR, 0.12, 'HK', 'root', 8)                         # axle
    M(1.15, 1.55, -6.0, BED_END, 1.1, 1.4, 'HK')                                # chassis rails
    B(-2.0, -1.0, 0.9, 2.6, 0.95, 1.4, 'S2')                                    # fuel tank
    B(-2.0, -1.0, 1.1, 2.4, 0.92, 0.95, 'HK')                                   # its strap
    K.cyl((1.0, 1.5, 0.9), (1.0, 6.75, 0.9), 0.1, 'S2', 'root', 8)              # exhaust
    K.cyl((1.0, 6.75, 0.9), (1.0, 6.9, 0.9), 0.13, 'HK', 'root', 8)
    M(2.25, 2.95, 5.45, 5.5, 0.45, 1.38, 'HK')                                  # mud flaps behind the rear wheels

    # ================= lower body with wheel arches =================
    def side_slab(x_in, x_out, y0, y1, z0, z1, k, arches, flare):
        """side panel y0..y1, z0..z1 with round arches cut over the wheels below z 2.3, a black stepped flare round each"""
        ZA = 2.32
        cuts = [(yc - 1.26, yc + 1.26, yc) for yc in arches if y0 < yc < y1]
        if z1 > ZA and z0 < ZA:
            M(x_in, x_out, y0, y1, ZA, z1, k)
            top = ZA
        else:
            top = z1
        ys = [y0] + [v for c in cuts for v in c[:2]] + [y1]
        for i in range(0, len(ys), 2):                                          # plain panel between the arches
            if ys[i + 1] - ys[i] > 1e-3:
                M(x_in, x_out, ys[i], ys[i + 1], z0, top, k)
        for a, b, yc in cuts:                                                   # stepped arch: columns hugging the tyre
            n = 12
            w = (b - a) / n
            for j in range(n):
                c0, c1 = a + j * w, a + (j + 1) * w
                d = min(abs(c0 - yc), abs(c1 - yc)) if not (c0 < yc < c1) else 0.0
                zb = max(z0, WR + math.sqrt(max(0.0, 1.22 ** 2 - d * d)))
                if zb < top - 0.02:
                    M(x_in, x_out, c0, c1, zb, top, k)
                M(x_out - 0.06, x_out + 0.08, c0, c1, max(z0, zb - 0.02), min(top, zb + 0.12), 'R2')   # flare lip
            M(WX0 - 0.2, WX0 - 0.06, a + 0.1, b - 0.1, 0.9, top, 'HK')          # dark wheel house behind the tyre
    side_slab(2.15, XC, FRONT, CABB - 0.3, Z_LOW, Z_BELT, 'RD', (YF,), True)   # bonnet + cab doors
    B(-2.15, 2.15, FRONT, CABB - 0.3, Z_LOW, Z_BELT, 'RD')                     # body core between the wheels
    side_slab(2.75, XB, CABB, 6.05, 1.4, Z_WALL, 'RD', (YR,), True)            # bed walls
    M(2.45, XB, 6.05, BED_END, 1.4, Z_WALL, 'RD')                              # rear corner posts (tail lamps)
    B(-2.45, 2.45, 6.25, BED_END, 1.4, 2.0, 'RD')                              # rear cross member under the gate hinge
    M(XC, XC + 0.03, FRONT + 0.15, CABB - 0.3, 2.94, 3.02, 'R2')               # waist line, cab
    M(XB, XB + 0.03, CABB, BED_END - 0.05, 2.94, 3.02, 'R2')                   # waist line, bed
    M(XC - 0.1, XC + 0.02, -3.4, -0.95, Z_LOW - 0.06, Z_LOW + 0.1, 'HK')      # rocker strip under the door
    B(XB, XB + 0.04, 0.9, 1.3, 3.25, 3.6, 'HK')                                # fuel cap
    B(XB + 0.04, XB + 0.06, 0.98, 1.22, 3.33, 3.52, 'S2')

    # ================= front: bonnet, grille, lamps, bumper, plate =================
    B(-2.6, 2.6, FRONT + 0.15, CABF - 0.05, Z_BELT, Z_BELT + 0.08, 'R3')       # raised bonnet panel
    B(-2.75, 2.75, FRONT - 0.05, FRONT, 1.5, Z_BELT - 0.05, 'RD')              # front face skin
    B(-1.55, 1.55, FRONT - 0.1, FRONT - 0.05, 1.95, 2.85, 'HK')                # grille
    for z in (2.05, 2.3, 2.55):
        B(-1.45, 1.45, FRONT - 0.15, FRONT - 0.1, z, z + 0.12, 'S3')           # chrome bars
    B(-1.65, 1.65, FRONT - 0.16, FRONT - 0.05, 2.85, 2.97, 'S3')               # grille surround
    M(1.55, 1.67, FRONT - 0.16, FRONT - 0.05, 1.95, 2.85, 'S3')
    B(-0.16, 0.16, FRONT - 0.2, FRONT - 0.15, 2.3, 2.62, 'S3')                 # badge (shape only)
    B(-0.08, 0.08, FRONT - 0.23, FRONT - 0.2, 2.38, 2.54, 'RD')
    M(1.75, 2.7, FRONT - 0.1, FRONT - 0.05, 2.2, 2.85, 'S3')                   # head lamp rim
    M(1.82, 2.63, FRONT - 0.15, FRONT - 0.1, 2.27, 2.78, 'HL')                 # lens
    M(2.0, 2.45, FRONT - 0.18, FRONT - 0.15, 2.4, 2.65, 'S3')                  # reflector bulb
    M(1.85, 2.6, FRONT - 0.1, FRONT - 0.05, 1.98, 2.15, 'AM')                  # indicator
    M(XC, XC + 0.04, FRONT + 0.1, FRONT + 0.45, 2.3, 2.6, 'AM')                # side marker
    B(-2.95, 2.95, FRONT - 0.45, FRONT - 0.05, 1.2, 1.7, 'S3')                 # bumper
    M(2.7, 2.95, FRONT - 0.05, FRONT + 0.5, 1.2, 1.7, 'S3')                    # its wrap-round ends
    B(-2.95, 2.95, FRONT - 0.48, FRONT - 0.45, 1.4, 1.5, 'HK')                 # rubber strip
    B(-0.82, 0.82, FRONT - 0.53, FRONT - 0.48, 1.24, 1.66, 'HK')               # plate frame
    B(-0.74, 0.74, FRONT - 0.57, FRONT - 0.53, 1.29, 1.61, 'PY')               # yellow plate, no letters
    M(0.5, 0.6, FRONT - 0.6, FRONT - 0.57, 1.52, 1.58, 'S3')                   # plate bolts
    B(-2.3, 2.3, FRONT - 0.3, FRONT + 0.2, 0.85, 1.2, 'HK')                    # skid plate

    # ================= cab: windscreen, pillars, glass, roof, back window, inside =================
    zs0, zs1 = Z_BELT + 0.02, Z_CABTOP + 0.02
    ysf, ysb = CABF, CABF + 0.72                                                # windscreen foot / head
    def screen_line(t, x0, x1, k, th, off=0.0):
        a = Vector((0, ysf, zs0)); b = Vector((0, ysb, zs1))
        u = (b - a).normalized(); nrm = Vector((0, -u.z, u.y))                  # points forward-up
        c = a + (b - a) * 0.5 + nrm * off
        R = Matrix((Vector((1, 0, 0)), u, nrm)).transposed()
        K.box(Vector(((x0 + x1) / 2, c.y, c.z)), (x1 - x0, (b - a).length * t, th), k, 'root', R=R)
    screen_line(1.0, -2.6, 2.6, 'Q1', 0.08)                                     # windscreen
    screen_line(1.06, 2.6, 2.9, 'RD', 0.22)                                     # A pillars
    screen_line(1.06, -2.9, -2.6, 'RD', 0.22)
    for x0 in (-2.0, 0.2):                                                      # wipers lying at the foot of the glass
        a = Vector((0, ysf, zs0)); b = Vector((0, ysb, zs1)); u = (b - a).normalized(); nrm = Vector((0, -u.z, u.y))
        c = a + u * 0.22 + nrm * 0.07
        K.box(Vector((x0 + 0.9, c.y, c.z)), (1.8, 0.06, 0.05), 'HK', 'root', R=Matrix((Vector((1, 0, 0)), u, nrm)).transposed())
    B(-XC, XC, CABF + 0.65, CABB, Z_CABTOP, Z_CABTOP + 0.3, 'RD')              # cab roof
    B(-XC + 0.15, XC - 0.15, CABF + 0.75, CABB - 0.1, Z_CABTOP + 0.3, Z_CABTOP + 0.36, 'R3')
    M(XC - 0.02, XC + 0.04, CABF + 0.68, CABB, Z_CABTOP - 0.04, Z_CABTOP + 0.06, 'HK')   # drip rail
    # side windows: glass slices under the slanted A pillar, B pillar, frame top
    for y0, y1, z1 in ((-3.55, -3.35, 3.5), (-3.35, -3.15, 3.95), (-3.15, -1.0, Z_CABTOP)):
        M(XC - 0.06, XC - 0.02, y0, y1, Z_BELT, z1, 'Q1')
    M(XC - 0.3, XC, -1.0, CABB, Z_BELT, Z_CABTOP, 'RD')                        # B pillar
    # door: seams, handle, mirror
    M(XC, XC + 0.03, -3.58, -3.54, Z_LOW + 0.1, Z_BELT - 0.08, 'R2')
    M(XC, XC + 0.03, -1.06, -1.02, Z_LOW + 0.1, Z_BELT - 0.08, 'R2')
    M(XC, XC + 0.05, -1.5, -1.2, 2.72, 2.82, 'S3')
    M(XC, 3.3, -3.32, -3.22, 3.3, 3.4, 'HK')                                   # mirror arm
    M(3.22, 3.4, -3.4, -3.2, 3.25, 3.85, 'RD')                                 # mirror shell
    M(3.24, 3.38, -3.2, -3.17, 3.3, 3.8, 'S3')                                 # mirror glass (faces back)
    # inside the cab, seen through the glass
    B(-2.6, 2.6, CABF + 0.1, CABF + 0.55, Z_BELT, Z_BELT + 0.3, 'HK')          # dashboard
    K.cyl((-1.3, CABF + 0.75, 3.5), (-1.3, CABF + 0.85, 3.62), 0.42, 'HK', 'root', 14)   # steering wheel (driver on the right)
    K.cyl((-1.3, CABF + 0.55, 3.35), (-1.3, CABF + 0.8, 3.55), 0.07, 'HK', 'root', 6)
    for x0, x1 in ((0.25, 2.35), (-2.35, -0.25)):                              # seat backs + headrests
        B(x0, x1, -1.45, -1.15, Z_BELT, 4.15, 'SG')
        B(x0 + 0.6, x1 - 0.6, -1.4, -1.2, 4.15, 4.5, 'SG')
    # cab back wall with its window (faces the bed)
    yb0, yb1 = CABB - 0.3, CABB
    B(-XC, XC, yb0, yb1, Z_BELT, 3.5, 'RD')
    B(-XC, XC, yb0, yb1, 4.5, Z_CABTOP, 'RD')
    M(1.8, XC - 0.3, yb0, yb1, 3.5, 4.5, 'RD')
    B(-1.8, 1.8, yb0 + 0.12, yb0 + 0.18, 3.5, 4.5, 'Q1')                       # back window
    B(-1.9, 1.9, yb1, yb1 + 0.04, 4.42, 4.52, 'HK')                            # rubber frame (bed side)
    B(-1.9, 1.9, yb1, yb1 + 0.04, 3.48, 3.58, 'HK')
    M(1.8, 1.9, yb1, yb1 + 0.04, 3.58, 4.42, 'HK')

    # ================= bed: floor, gate, lamps, bumper, step =================
    B(-2.75, 2.75, CABB, BED_END, 1.95, 2.12, 'F2')                            # floor base (shows in the gaps)
    for i in range(11):
        x0 = -2.75 + i * 0.5
        B(x0 + 0.03, x0 + 0.47, CABB, BED_END - 0.02, 2.12, Z_FLOOR, ('F1', 'F3')[i % 2])
    # tail lamps on the rear corner posts: tall red / amber / white stack in a black housing
    M(2.5, 2.95, BED_END, BED_END + 0.05, 2.25, 3.65, 'HK')
    M(2.56, 2.89, BED_END + 0.05, BED_END + 0.09, 2.95, 3.58, 'TL')
    M(2.56, 2.89, BED_END + 0.05, BED_END + 0.09, 2.66, 2.9, 'AM')
    M(2.56, 2.89, BED_END + 0.05, BED_END + 0.09, 2.32, 2.6, 'WL')
    # tailgate let down flat (the riders' back step), ribbed, held by two steel straps
    yg0, yg1 = BED_END + 0.02, BED_END + 1.2
    B(-2.4, 2.4, yg0, yg1, 1.98, 2.16, 'RD')
    for y in (yg0 + 0.3, yg0 + 0.6, yg0 + 0.9):
        B(-2.2, 2.2, y - 0.05, y + 0.05, 2.16, 2.2, 'R2')
    B(-2.4, 2.4, yg1, yg1 + 0.04, 2.0, 2.14, 'R2')
    for s in (1, -1):
        K.limb((s * 2.5, BED_END + 0.05, 3.25), (s * 2.3, yg1 - 0.08, 2.18), 0.05, 0.05, 'S2', 'root')
    B(-2.7, 2.7, BED_END + 0.05, BED_END + 0.45, 1.15, 1.6, 'S3')              # rear bumper
    B(-0.8, 0.8, BED_END + 0.45, BED_END + 0.49, 1.18, 1.57, 'HK')             # plate frame
    B(-0.72, 0.72, BED_END + 0.49, BED_END + 0.53, 1.23, 1.52, 'PY')           # yellow plate
    M(0.5, 0.6, BED_END + 0.53, BED_END + 0.56, 1.44, 1.5, 'S3')

    # ================= benches: wood slat seats + backrest on steel frames, facing in =================
    by0, by1 = 0.0, 6.0
    for s in (1, -1):
        for j, (x0, x1) in enumerate(((1.5, 1.84), (1.88, 2.22), (2.26, 2.6))):
            B(s * x0, s * x1, by0, by1, 3.12, 3.25, ('W1', 'W4', 'W1')[j])     # seat slats
        B(s * 1.46, s * 1.5, by0, by1, 3.02, 3.22, 'W2')                        # front edge board
        B(s * 1.5, s * 1.62, by0, by1, 2.98, 3.12, 'S2')                        # frame rails
        B(s * 2.48, s * 2.6, by0, by1, 2.98, 3.12, 'S2')
        for y in (0.1, 2.0, 3.95, 5.8):
            B(s * 1.62, s * 2.48, y, y + 0.1, 3.0, 3.1, 'S2')                   # cross bars
            B(s * 1.52, s * 1.64, y, y + 0.12, Z_FLOOR, 2.98, 'S2')             # legs
            B(s * 2.48, s * 2.6, y, y + 0.12, Z_FLOOR, 2.98, 'S2')
            B(s * 1.52, s * 2.6, y, y + 0.12, Z_FLOOR + 0.12, Z_FLOOR + 0.22, 'S2')   # foot rail
        B(s * 2.58, s * 2.7, by0, by1, 3.42, 3.66, 'W1')                        # backrest planks
        B(s * 2.58, s * 2.7, by0, by1, 3.7, 3.88, 'W4')
        for y in (0.3, 3.0, 5.6):
            B(s * 2.7, s * 2.75, y, y + 0.1, 3.38, 3.88, 'S2')                  # backrest brackets

    # ================= window frame: sill rail, posts, rear grab handles =================
    M(2.7, 3.06, CABB, BED_END, Z_WALL, Z_WALL + 0.18, 'ST')                   # sill rail
    z_post = Z_EAVE - 0.24
    for y in (CABB + 0.05, 2.2, 4.4):
        M(2.86, 3.0, y, y + 0.14, Z_WALL + 0.18, z_post, 'ST')
    M(2.86, 3.0, BED_END - 0.16, BED_END, Z_WALL + 0.18, z_post, 'ST')         # rear posts
    for z in (4.35, 6.0):                                                       # rear grab handles, outside the corners
        M(3.0, 3.3, BED_END - 0.15, BED_END - 0.01, z, z + 0.14, 'ST')
    M(3.3, 3.44, BED_END - 0.15, BED_END - 0.01, 4.35, 6.54, 'ST')

    # ================= canopy: arched red roof, steel rafters, blue band, red valance, hand loops =================
    arc_plates(RY0, RY1, RT, 'RD')
    arc_plates(RY0 + 0.25, RY1 - 0.25, 0.04, 'R3', off=-0.04 - 0.0)            # lighter skin on top (proud)
    for y in (RY0 - 0.1, RY1):                                                  # end caps along the arch
        arc_plates(y, y + 0.1, RT + 0.06, 'R2', off=-0.03)
    for y in (CABB + 0.05, 2.2, 4.4, BED_END - 0.16):                          # rafters under the roof over each post
        arc_plates(y, y + 0.14, 0.1, 'ST', off=RT + 0.02, n=10)
    M(2.82, 3.06, RY0, RY1, Z_EAVE - 0.24, Z_EAVE - 0.06, 'ST')               # eave beams on the posts
    M(3.12, 3.32, RY0, RY1, Z_EAVE - 0.34, Z_EAVE - 0.1, 'BL')                # blue band under the eaves
    for i, y in enumerate([RY0 + 0.1 + 0.3 * i for i in range(int((RY1 - RY0 - 0.2) / 0.3))]):
        M(2.64, 2.78, y, y + 0.26, Z_EAVE - (0.78, 0.62)[i % 2], Z_EAVE - 0.24, 'RD')   # valance tabs, cut edge
    M(2.68, 2.76, RY0 + 0.1, RY1 - 0.1, Z_EAVE - 0.66, Z_EAVE - 0.3, 'R2')      # dark backing in the slat gaps
    zu = lambda x: z_roof(x) - RT - 0.14                                        # under the rafters
    B(-0.08, 0.08, CABB + 0.25, BED_END - 0.22, zu(0.1) - 0.14, zu(0.1) - 0.01, 'S2')   # long beams under the rafters
    M(0.82, 0.98, CABB + 0.25, BED_END - 0.22, zu(1.0) - 0.14, zu(1.0) - 0.01, 'S2')     # (the loops hang from these)
    zb = zu(1.0) - 0.14                                                         # bottom of the loop beams
    for y in (0.9, 2.65, 4.4):
        for s in (1, -1):
            x = s * 0.9
            B(x - 0.08, x + 0.08, y - 0.12, y + 0.12, zb - 0.1, zb, 'BR')        # brass clamp
            B(x - 0.05, x + 0.05, y - 0.07, y + 0.07, zb - 0.34, zb - 0.1, 'RP')    # strap
            B(x - 0.07, x + 0.07, y - 0.1, y + 0.1, zb - 0.46, zb - 0.34, 'BR')     # brass buckle
            top = zb - 0.46
            # teardrop rope loop hanging along the truck: narrow neck, round bottom (ref 72)
            pts = [(0.0, 0.0)] + [(0.22 * math.sin(t), -0.42 - 0.22 * math.cos(t))
                                  for t in [math.radians(a) for a in (-70, -35, 0, 35, 70)]] + [(0.0, 0.0)]
            pts = pts[:1] + [(-0.14, -0.22)] + pts[1:-1] + [(0.14, -0.22)] + pts[-1:]
            for (y0, z0), (y1, z1) in zip(pts, pts[1:]):
                K.limb((x, y + y0, top + z0), (x, y + y1, top + z1), 0.06, 0.06, 'RP', 'root', extend=0.04)
    # front valance under the canopy's front edge ; slim rear valance with red markers
    for i in range(10):
        xa, xb = -RX + 2 * RX * i / 10, -RX + 2 * RX * (i + 1) / 10
        zt = min(z_roof(xa), z_roof(xb)) - RT - 0.02
        B(xa, xb, RY0 - 0.08, RY0, Z_EAVE - 0.5, zt, 'RD')
    B(-XC, XC, CABB - 0.3, CABB - 0.22, Z_CABTOP + 0.36, Z_EAVE - 0.5, 'RD')   # front wall over the cab back, up to the canopy
    M(XC - 0.1, XC + 0.04, CABB - 0.3, RY0, Z_CABTOP + 0.3, Z_EAVE - 0.5, 'RD')   # its side cheeks
    B(-RX, RX, RY1, RY1 + 0.08, Z_EAVE - 0.42, Z_EAVE - 0.18, 'RD')
    for x in (-2.4, 0.0, 2.4):
        B(x - 0.14, x + 0.14, RY1 + 0.08, RY1 + 0.12, Z_EAVE - 0.38, Z_EAVE - 0.22, 'TL')

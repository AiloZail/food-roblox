# render inside views of the saved Songthaew.blend (like refs 72 panel 1 and 2). blender -b out/Songthaew/Songthaew.blend --python inside.py -- <outdir>
import bpy, sys, math
from mathutils import Vector
out = sys.argv[sys.argv.index('--') + 1]
sc = bpy.context.scene
cam = bpy.data.objects.new('In', bpy.data.cameras.new('In')); sc.collection.objects.link(cam); sc.camera = cam
cam.data.type = 'PERSP'; cam.data.lens_unit = 'FOV'; cam.data.angle = math.radians(80); cam.data.clip_start = 0.05
sc.render.resolution_x, sc.render.resolution_y = 1280, 720
for nm, eye, look in (('in_side', (-2.5, 4.6, 6.7), (4.0, 2.2, 4.1)),        # Cutscene.Wait Eye / Look
                      ('in_side_low', (-2.5, 4.6, 5.8), (4.0, 2.2, 4.4)),   # suggested lower eye
                      ('in_back', (0.0, -0.2, 5.9), (0.0, 9.0, 3.6)),
                      ('in_front', (0.0, 6.0, 5.6), (0.0, -2.0, 4.6))):
    cam.location = eye
    cam.rotation_euler = (Vector(look) - Vector(eye)).to_track_quat('-Z', 'Y').to_euler()
    sc.render.filepath = out + '/' + nm + '.png'; bpy.ops.render.render(write_still=True)

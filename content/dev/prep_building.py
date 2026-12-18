"""Blender (headless): подготовить модель здания из GLB (Tripo) к импорту в Source 2.
blender -b --python prep_building.py -- <in.glb> <out_dir> <name> <height_units> [max_tris] [yaw_deg]
Делает: объединяет меши, упрощает до max_tris, ставит на землю (низ = 0, центр по XY), масштабирует
до высоты height_units, экспортирует <name>.fbx и текстуру <name>_color.png (плюс _emissive, если есть)."""
import bpy, sys, os
from mathutils import Vector

argv = sys.argv[sys.argv.index("--") + 1:]
src, out_dir, name, height = argv[0], argv[1], argv[2], float(argv[3])
max_tris = int(argv[4]) if len(argv) > 4 else 15000
yaw_deg = float(argv[5]) if len(argv) > 5 else 0.0  # поворот вокруг вертикали: здания в игре не вращаются
os.makedirs(out_dir, exist_ok=True)

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=src)
meshes = [o for o in bpy.context.scene.objects if o.type == "MESH"]
print("PREP meshes", len(meshes), [(o.name, len(o.data.polygons)) for o in meshes])
bpy.ops.object.select_all(action="DESELECT")
for o in meshes: o.select_set(True)
bpy.context.view_layer.objects.active = meshes[0]
if len(meshes) > 1: bpy.ops.object.join()
obj = bpy.context.view_layer.objects.active
bpy.ops.object.parent_clear(type="CLEAR_KEEP_TRANSFORM")
import math
obj.rotation_euler[2] += math.radians(yaw_deg)
bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)

def tris(o):
    return sum(len(p.vertices) - 2 for p in o.data.polygons)
t0 = tris(obj)
if t0 > max_tris:
    m = obj.modifiers.new("dec", "DECIMATE"); m.ratio = max_tris / t0
    bpy.ops.object.modifier_apply(modifier="dec")
print("PREP tris", t0, "->", tris(obj))

def bounds(o):
    vs = [o.matrix_world @ v.co for v in o.data.vertices]
    mn = Vector((min(v.x for v in vs), min(v.y for v in vs), min(v.z for v in vs)))
    mx = Vector((max(v.x for v in vs), max(v.y for v in vs), max(v.z for v in vs)))
    return mn, mx
mn, mx = bounds(obj)
print("PREP bounds before", tuple(round(v, 3) for v in mn), tuple(round(v, 3) for v in mx))
s = height / (mx.z - mn.z)
obj.location = Vector((-(mn.x + mx.x) / 2 * s, -(mn.y + mx.y) / 2 * s, -mn.z * s))
obj.scale = (s, s, s)
bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
mn, mx = bounds(obj)
print("PREP bounds after", tuple(round(v, 1) for v in mn), tuple(round(v, 1) for v in mx))
obj.name = name; obj.data.name = name
bpy.ops.object.shade_smooth()

# текстуры
for mat in obj.data.materials:
    if not mat or not mat.node_tree: continue
    mat.name = name
    for node in mat.node_tree.nodes:
        if node.type == "TEX_IMAGE" and node.image:
            img = node.image
            role = "color"
            for link in node.outputs[0].links:
                sock = link.to_socket.name.lower()
                if "emiss" in sock: role = "emissive"
                elif "normal" in sock or link.to_node.type == "NORMAL_MAP": role = "normal"
                elif "rough" in sock or "metal" in sock: role = "orm"
            path = os.path.join(out_dir, "%s_%s.png" % (name, role))
            img.filepath_raw = path; img.file_format = "PNG"; img.save()
            print("PREP texture", role, img.size[0], img.size[1], path)

bpy.ops.export_scene.fbx(filepath=os.path.join(out_dir, name + ".fbx"), use_selection=True,
                         apply_unit_scale=False, global_scale=1.0, bake_space_transform=True,
                         mesh_smooth_type="FACE", add_leaf_bones=False, path_mode="STRIP")
print("PREP done", os.path.join(out_dir, name + ".fbx"))

"""Build the Caution Works pair in a clean Blender session and export native part data."""
from math import radians
from pathlib import Path
import sys

import bpy
from mathutils import Matrix, Vector

ROOT = Path(__file__).resolve().parents[1]
MASTER = ROOT / "assets/Machines/Controls.blend"
MODULE = ROOT / "src/server/ControlParts.lua"
PALETTE = {
    "Rubber": ("14212B", "SmoothPlastic"),
    "Petrol": ("142F38", "Metal"),
    "Enamel": ("167C80", "SmoothPlastic"),
    "Cream": ("ECE8D5", "SmoothPlastic"),
    "Steel": ("9BB6B9", "Metal"),
    "Amber": ("FFBE35", "SmoothPlastic"),
    "Orange": ("E65B23", "SmoothPlastic"),
    "Signal": ("D63630", "SmoothPlastic"),
    "Glass": ("0B2831", "SmoothPlastic"),
    "Lamp": ("FFCC6B", "Neon"),
    "Mint": ("70F1D0", "Neon"),
}


def turn(axis, degrees):
    return Matrix.Rotation(radians(degrees), 3, axis)


# Native Part coordinates are Y up, +Z faces the viewer. Blender is Z up.
UP = turn("X", 90)
IDENTITY = Matrix.Identity(3)
CYLINDER = turn("Z", 90)  # turn a Roblox X-axis cylinder upright


def materials():
    table = {}
    for key, (hex_color, kind) in PALETTE.items():
        material = bpy.data.materials.new(key)
        rgb = [v / 255 for v in bytes.fromhex(hex_color)]
        linear = [v / 12.92 if v < .04045 else ((v + .055) / 1.055) ** 2.4 for v in rgb]
        material.diffuse_color = (*linear, 1)
        material.metallic = .6 if kind == "Metal" else 0
        material.roughness = .3 if key == "Signal" else .52
        if not material.node_tree:
            material.use_nodes = True
        inputs = material.node_tree.nodes["Principled BSDF"].inputs
        inputs["Base Color"].default_value = material.diffuse_color
        inputs["Roughness"].default_value = material.roughness
        inputs["Metallic"].default_value = material.metallic
        if kind == "Neon":
            inputs["Emission Color"].default_value = material.diffuse_color
            inputs["Emission Strength"].default_value = 1.25
        table[key] = material
    return table


class Machine:
    def __init__(self, name, display_x, palette):
        self.collection = bpy.data.collections.new(name)
        bpy.context.scene.collection.children.link(self.collection)
        self.shift = Vector((display_x, 0, 0))
        self.palette = palette

    def part(self, name, finish, size, pos, rotation=IDENTITY, solid=False, round_part=False):
        if round_part:
            bpy.ops.mesh.primitive_cylinder_add(vertices=48, radius=.5, depth=1)
            mesh = bpy.context.object.data
            mesh.transform(turn("Y", 90).to_4x4())
            for face in mesh.polygons:
                face.use_smooth = len(face.vertices) == 4
        else:
            bpy.ops.mesh.primitive_cube_add(size=1)
        obj = bpy.context.object
        obj.name = name
        obj.data.name = obj.name
        obj.data.materials.append(self.palette[finish])
        obj.location = self.shift + UP @ Vector(pos)
        obj.rotation_euler = (UP @ rotation).to_euler()
        obj.scale = size
        obj["shape"] = "Cylinder" if round_part else "Block"
        obj["solid"] = solid
        self.collection.objects.link(obj)
        bpy.context.collection.objects.unlink(obj)

    def drum(self, name, finish, diameter, low, high, solid=False, x=0, z=0):
        self.part(name, finish, (high-low, diameter, diameter),
                  (x, (low+high)/2, z), CYLINDER, solid, True)


def interlock(m):
    # Machined base. Only the broad steps, body, ring and button need physics.
    m.drum("Gasket", "Rubber", 5.22, 0, .16)
    m.drum("Flange", "Petrol", 5.34, .1, .37, True)
    m.drum("Foot", "Enamel", 4.58, .36, .54)
    m.drum("CopperBand", "Orange", 4.42, .53, .67)
    m.drum("FootLight", "Lamp", 4.32, .66, .75)
    m.drum("Motor", "Petrol", 3.94, .37, 2.22, True)
    m.drum("LowerSeal", "Rubber", 4.34, .75, .9)
    m.drum("MotorCase", "Cream", 4.04, .9, 2)
    m.drum("TopSeal", "Rubber", 4.42, 1.99, 2.17)
    m.drum("Shoulder", "Petrol", 4.88, 2.14, 2.265)
    m.drum("WarningBand", "Amber", 4.76, 2.23, 2.82, True)
    m.drum("Lip", "Petrol", 4.9, 2.8, 2.96)
    m.drum("Seat", "Rubber", 4.58, 2.94, 3.05, True)
    m.drum("SeatLight", "Lamp", 4.15, 3.03, 3.085)
    m.drum("Socket", "Steel", 3.96, 3.06, 3.13)
    m.drum("Bellows", "Rubber", 3.16, 3.11, 3.31)
    m.drum("SuspiciousButton", "Signal", 3.68, 3.28, 3.9, True)

    for i in range(8):
        angle = turn("Y", 22.5 + i*45)
        x, _, z = angle @ Vector((0, 0, 2.46))
        m.drum("AnchorBolt", "Steel", .21, .36, .47, x=x, z=z)
        m.part("Rib", "Enamel", (.35, 1.13, .21), angle @ Vector((0, 1.45, 2.05)), angle)
        m.part("RibInset", "Petrol", (.17, .8, .06), angle @ Vector((0, 1.45, 2.15)), angle)
    for i in range(20):
        angle = turn("Y", 18*i)
        m.part("Hazard", "Rubber", (.315, .68, .095),
               angle @ Vector((0, 2.525, 2.365)), angle @ turn("Z", -31))
    for i in range(8):
        angle = turn("Y", i*45)
        x, _, z = angle @ Vector((0, 0, 2.18))
        m.drum("Keeper", "Steel", .128, 3.03, 3.095, x=x, z=z)
    m.part("SerialBezel", "Rubber", (1.65, .86, .26), (0, 1.45, 2.032))
    m.part("Serial", "Petrol", (1.51, .72, .08), (0, 1.45, 2.18))
    for x in (-.7, .7):
        m.part("Rivet", "Steel", (.06, .065, .065), (x, 1.45, 2.22), turn("Y", -90), False, True)


def terminal(m):
    m.part("Sole", "Rubber", (4.5, .21, 2.57), (0, .105, 0))
    m.part("Skirt", "Petrol", (4.26, .29, 2.42), (0, .31, 0), solid=True)
    m.part("Pinstripe", "Orange", (3.85, .12, 2.12), (0, .5, 0))
    m.part("Boot", "Enamel", (3.62, .34, 1.92), (0, .7, 0))
    m.part("Cabinet", "Petrol", (3.22, 2.42, 1.7), (0, 1.91, 0), solid=True)
    m.part("Hatch", "Enamel", (2.46, 1.83, .1), (0, 1.85, .879))
    for side in (-1, 1):
        m.part("Rail", "Cream", (.22, 2.05, 1.9), (side*1.448, 1.88, 0))
        m.part("Handle", "Amber", (.28, .17, .19), (side*.91, 2.44, .99))
        m.part("Edge", "Enamel", (.055, 1.6, 1.11), (side*1.61, 1.78, 0))
    for i in range(4):
        m.part("Louver", "Rubber", (1.64, .08, .075), (0, 1.34+i*.17, .952))

    # Sloping keyboard under a rounded CRT hood.
    tilt = turn("X", 14)
    def deck(name, finish, size, x, height, z, solid=False):
        pos = Vector((0, 3.05, .43)) + tilt @ Vector((x, height, z))
        m.part(name, finish, size, pos, tilt, solid)
    deck("Desk", "Rubber", (4.46, .44, 2.7), 0, 0, 0, True)
    deck("KeyPlate", "Cream", (4.29, .125, 1.35), 0, .277, .63)
    deck("Slot", "Petrol", (2.6, .14, .78), 0, .4, .71)
    deck("ReturnKey", "Mint", (2.29, .2, .56), 0, .54, .71)
    for side in (-1, 1):
        deck("Guard", "Amber", (.23, .4, 1.27), side*1.53, .54, .66)
        deck("Grip", "Enamel", (.36, .59, 2.83), side*2.19, .04, 0)

    tilt = turn("X", -10)
    def head(name, finish, size, x, y, z, solid=False, cylinder=False):
        pos = Vector((0, 4.52, -.43)) + tilt @ Vector((x, y, z))
        m.part(name, finish, size, pos, tilt, solid, cylinder)
    head("RearCover", "Petrol", (4.25, 2.52, 1.3), 0, 0, -.31)
    head("ResetConsole", "Cream", (4.62, 2.25, 1.54), 0, 0, 0, True)
    for side in (-1, 1):
        head("Radius", "Cream", (4.61, 1.53, 1.53), 0, side*1.11, 0, solid=True, cylinder=True)
        head("EndCap", "Enamel", (.18, 1.36, 1.36), side*2.33, 1.11, 0, cylinder=True)
        head("Hub", "Petrol", (.22, .94, .94), side*2.37, 1.11, 0, cylinder=True)
        head("Index", "Amber", (.24, .18, .71), side*2.394, 1.11, 0)
    head("Bezel", "Petrol", (4.3, 2.12, .34), 0, 0, .855)
    head("Seal", "Rubber", (4.12, 1.95, .18), 0, 0, 1.05)
    head("Screen", "Glass", (3.96, 1.76, .078), 0, .036, 1.15)
    head("Pilot", "Mint", (3.95, .067, .084), 0, -.886, 1.15)
    head("Hood", "Enamel", (4.66, .128, 1.03), 0, 1.14, .981)
    head("HoodEdge", "Amber", (4.69, .15, .11), 0, 1.14, 1.51)
    for i in range(6):
        head("Vent", "Rubber", (.12, .064, .69), (i-2.5)*.32, 1.853, .01)
    m.drum("FootSocket", "Petrol", .66, 6.13, 6.51, x=-1.68, z=-.755)
    m.drum("TowerLight", "Mint", .47, 6.5, 7.02, x=-1.68, z=-.755)
    m.drum("RainCap", "Rubber", .54, 7, 7.12, x=-1.68, z=-.755)


def numbers(values):
    return ", ".join(f"{round(v, 6) or 0:g}" for v in values)


def export(machines):
    bpy.context.view_layer.update()
    rows = ["-- Generated by tools/blender_controls.py. Do not edit by hand.", "return {", "\tPalette = {"]
    for key, (color, kind) in PALETTE.items():
        rows.append(f'\t\t{key} = {{ Color3.fromHex("{color}"), Enum.Material.{kind} }},')
    rows.extend(["\t},", "\t-- Name, finish, cylinder, collision, native size, local transform"])
    count = 0
    for machine in machines:
        rows.append(f"\t{machine.collection.name} = {{")
        for obj in machine.collection.objects:
            pos, rot, size = obj.matrix_world.decompose()
            pos = UP.transposed() @ (pos - machine.shift)
            rot = UP.transposed() @ rot.to_matrix()
            assert min(size) >= .05 and abs(rot.determinant()-1) < .0001
            cf = numbers(pos)
            if not rot.is_identity and any(abs(rot[i][j] - IDENTITY[i][j]) > 1e-5 for i in range(3) for j in range(3)):
                cf += ", " + numbers(v for row in rot for v in row)
            cylinder = str(obj["shape"] == "Cylinder").lower()
            solid = str(bool(obj["solid"])).lower()
            rows.append(f'\t\t{{"{obj.name}", "{obj.active_material.name}", {cylinder}, {solid}, '
                        f'Vector3.new({numbers(size)}), CFrame.new({cf})}},')
            count += 1
        rows.append("\t},")
    assert count <= 145, count
    rows.append("}")
    MODULE.write_text("\n".join(rows) + "\n", encoding="utf8")
    print(f"Exported {count} parts from Blender")


bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.context.preferences.filepaths.save_version = 0
palette = materials()
pair = [Machine("Interlock", -3.25, palette), Machine("Recovery", 3.25, palette)]
interlock(pair[0])
terminal(pair[1])
export(pair)
bpy.ops.object.select_all(action="DESELECT")
for area in bpy.context.screen.areas:
    if area.type == "VIEW_3D":
        viewport = area.spaces.active
        viewport.shading.color_type = "MATERIAL"
        viewport.shading.show_cavity = True
        viewport.region_3d.view_location = (0, 0, 3.2)
        viewport.region_3d.view_distance = 14
        viewport.region_3d.view_rotation = (turn("Z", 17) @ turn("X", 66)).to_quaternion()
bpy.ops.wm.save_as_mainfile(filepath=str(MASTER), compress=True)

if "--preview" in sys.argv:
    # Draw review-only studio lights and type after the export and source save.
    scene = bpy.context.scene
    scene.render.engine = "CYCLES"
    scene.cycles.samples = 6
    scene.cycles.use_denoising = True
    scene.render.resolution_percentage = 100
    scene.render.resolution_x, scene.render.resolution_y = 990, 690
    scene.world = bpy.data.worlds.new("Studio")
    scene.world.color = (.43, .5, .6)
    scene.view_settings.view_transform = "Standard"
    for surface, words, size, shift, finish in [
        ("Screen", "RESET", .91, -.15, "Mint"),
        ("Screen", "CW-02  /  RECOVERY", .176, .55, "Cream"),
        ("Serial", "CW-01", .335, 0, "Cream"),
    ]:
        panel = bpy.data.objects[surface]
        location, rotation, scale = panel.matrix_world.decompose()
        bpy.ops.object.text_add(location=location + rotation @ Vector((0, shift, scale.z/2+.005)))
        obj = bpy.context.object
        obj.rotation_euler = rotation.to_euler()
        obj.data.body = words
        obj.data.align_x, obj.data.align_y = "CENTER", "CENTER"
        obj.data.size = size
        obj.data.materials.append(palette[finish])
    bpy.ops.object.camera_add(location=(7, -21, 11))
    scene.camera = bpy.context.object
    scene.camera.data.type = "ORTHO"
    scene.camera.data.ortho_scale = 13.8
    for position, power in [((-5, -6, 13), 1350), ((7, -6, 6), 500)]:
        bpy.ops.object.light_add(type="AREA", location=position)
        lamp = bpy.context.object
        lamp.data.energy = power
        lamp.data.size = 9
    for obj in scene.objects:
        if obj.type in {"LIGHT", "CAMERA"}:
            obj.rotation_euler = (Vector((0, 0, 3))-obj.location).to_track_quat("-Z", "Y").to_euler()
    scene.render.filepath = "//Geometry.png"
    bpy.ops.render.render(write_still=True)

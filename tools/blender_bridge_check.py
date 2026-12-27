"""Exercise the local mcp-for-blender add-on without starting another server."""
import argparse
import json
import os
from pathlib import Path

os.environ["DISABLE_TELEMETRY"] = "true"
from blender_mcp.server import BlenderConnection


def run(client, code, observe=False):
    response = client.send_command("execute_code", {"code": code}, read_only=observe)
    if not response["executed"]:
        raise RuntimeError("Blender did not execute the test")
    return json.loads(response["result"].strip().splitlines()[-1])


SNAPSHOT = """
import json
print(json.dumps([bpy.app.version_string, bpy.context.scene.name, bpy.data.is_dirty,
    sorted(o.name for o in bpy.data.objects), len(bpy.data.materials), len(bpy.data.meshes)]))
"""

CREATE = """
import json, bmesh, os
assert not os.path.exists(path)
scene = bpy.data.scenes.new("Bridge test")
mesh = bpy.data.meshes.new("Test cube mesh")
cube = bpy.data.objects.new("Bridge cube", mesh)
material = bpy.data.materials.new("Signal amber")
try:
    scene.collection.objects.link(cube)
    bm = bmesh.new()
    try:
        bmesh.ops.create_cube(bm, size=2)
        bm.to_mesh(mesh)
    finally:
        bm.free()
    mesh.materials.append(material)
    before = list(material.diffuse_color)
    material.diffuse_color = (1.0, 0.32, 0.025, 1.0)
    material.metallic = 0.35
    material.roughness = 0.28
    bpy.data.libraries.write(path, {scene}, compress=True)
    print(json.dumps(dict(before=before, after=list(material.diffuse_color))))
finally:
    bpy.data.scenes.remove(scene)
    bpy.data.objects.remove(cube, do_unlink=True)
    bpy.data.meshes.remove(mesh)
    bpy.data.materials.remove(material)
"""

VERIFY = """
import json
with bpy.data.libraries.load(path, link=False) as (src, dst):
    assert len(src.scenes) == 1
    dst.scenes = list(src.scenes)
scene = dst.scenes[0]
cube, = scene.objects
mesh = cube.data
mat = mesh.materials[0]
try:
    print(json.dumps(dict(vertices=len(mesh.vertices), faces=len(mesh.polygons),
        material=mat.name, rgba=list(mat.diffuse_color), metallic=mat.metallic)))
finally:
    bpy.data.scenes.remove(scene)
    bpy.data.objects.remove(cube, do_unlink=True)
    bpy.data.meshes.remove(mesh)
    bpy.data.materials.remove(mat)
"""


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--cube", type=Path, help="New .blend file for an isolated round-trip")
    args = parser.parse_args()
    client = BlenderConnection("127.0.0.1", 9876)
    try:
        initial = run(client, SNAPSHOT, True)
        print("Blender", initial[0], "connected")
        if not args.cube:
            return
        path = args.cube.resolve()
        if path.suffix != ".blend" or path.exists():
            raise ValueError("Choose a new .blend file")
        path.parent.mkdir(parents=True, exist_ok=True)
        prefix = f"path = {str(path)!r}\n"
        colors = run(client, prefix + CREATE)
        verified = run(client, prefix + VERIFY)
        assert (verified["vertices"], verified["faces"]) == (8, 6)
        assert colors["before"] != colors["after"] == verified["rgba"]
        assert run(client, SNAPSHOT, True) == initial
        print(json.dumps({"colors": colors, "reopened": verified, "scene_preserved": True}))
    finally:
        client.disconnect()


if __name__ == "__main__":
    main()

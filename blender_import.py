"""Import the LIVING FACADE AI OBJ export into Blender and save a .blend file."""
import bpy
from pathlib import Path

obj_path = Path.home() / "Downloads" / "LIVING_FACADE_AI_model.obj"
if not obj_path.exists():
    raise FileNotFoundError(
        f"OBJ not found: {obj_path}\n"
        "Download LIVING_FACADE_AI_model.obj from the website and place it in Downloads."
    )

# Clear the default scene.
bpy.ops.object.select_all(action="SELECT")
bpy.ops.object.delete(use_global=False)

# Import OBJ (Blender 4.x and older versions).
try:
    bpy.ops.wm.obj_import(filepath=str(obj_path))
except Exception:
    bpy.ops.import_scene.obj(filepath=str(obj_path))

# Name imported mesh objects clearly.
for obj in bpy.context.selected_objects:
    if obj.type == "MESH":
        obj.name = "LIVING_FACADE_AI_" + obj.name
        if obj.data:
            obj.data.name = obj.name + "_Mesh"

blend_path = obj_path.with_suffix(".blend")
bpy.ops.wm.save_as_mainfile(filepath=str(blend_path))
print("LIVING FACADE AI model imported and saved:", blend_path)

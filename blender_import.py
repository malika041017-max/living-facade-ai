# LIVING FACADE AI — optional Blender OBJ import helper
# Run from Blender's Scripting workspace. Select an exported .obj file when prompted.
import bpy
from pathlib import Path

def import_obj(filepath):
    filepath = str(Path(filepath).expanduser())
    if hasattr(bpy.ops.wm, "obj_import"):
        bpy.ops.wm.obj_import(filepath=filepath)
    else:
        bpy.ops.import_scene.obj(filepath=filepath)

class LIVINGFACADE_OT_import_obj(bpy.types.Operator):
    bl_idname = "living_facade.import_obj"
    bl_label = "Import LIVING FACADE AI OBJ"
    bl_options = {"REGISTER", "UNDO"}

    filepath: bpy.props.StringProperty(subtype="FILE_PATH")

    def execute(self, context):
        try:
            import_obj(self.filepath)
            self.report({"INFO"}, "LIVING FACADE AI OBJ imported")
            return {"FINISHED"}
        except Exception as exc:
            self.report({"ERROR"}, str(exc))
            return {"CANCELLED"}

    def invoke(self, context, event):
        context.window_manager.fileselect_add(self)
        return {"RUNNING_MODAL"}

def register():
    bpy.utils.register_class(LIVINGFACADE_OT_import_obj)

def unregister():
    bpy.utils.unregister_class(LIVINGFACADE_OT_import_obj)

if __name__ == "__main__":
    try:
        register()
        bpy.ops.living_facade.import_obj("INVOKE_DEFAULT")
    except Exception as exc:
        print("LIVING FACADE AI import helper:", exc)

"""LIVING FACADE AI — Blender OBJ import helper.

Open this file in Blender's Text Editor and click Run Script.
A file picker opens so you can select the OBJ exported by the website.
Compatible with Blender 3.x and 4.x.
"""
import bpy


def open_obj_file_browser():
    if bpy.app.version >= (4, 0, 0):
        bpy.ops.wm.obj_import('INVOKE_DEFAULT')
    else:
        bpy.ops.import_scene.obj('INVOKE_DEFAULT')


if __name__ == "__main__":
    open_obj_file_browser()

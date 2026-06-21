import os
import shutil

workspace = r"d:\MyApplication"
keep = ["scratch", "stitch_assets"]

for item in os.listdir(workspace):
    item_path = os.path.join(workspace, item)
    if item in keep:
        continue
    try:
        if os.path.isdir(item_path):
            shutil.rmtree(item_path)
            print(f"Deleted folder: {item}")
        else:
            os.remove(item_path)
            print(f"Deleted file: {item}")
    except Exception as e:
        print(f"Failed to delete {item}: {e}")

import json
import os

BASE_DIR = os.path.join(
    os.path.dirname(os.path.dirname(__file__)),
    "powerbi-project",
    "SpiceCraft_Retail_Analytics.Report",
    "definition",
    "pages",
)

for page_dir in sorted(os.listdir(BASE_DIR)):
    vis_dir = os.path.join(BASE_DIR, page_dir, "visuals")
    if not os.path.isdir(vis_dir):
        continue
    print(f"=== PAGE: {page_dir} ===")
    for v_id in sorted(os.listdir(vis_dir)):
        v_file = os.path.join(vis_dir, v_id, "visual.json")
        if os.path.exists(v_file):
            with open(v_file, "r", encoding="utf-8") as f:
                d = json.load(f)
            pos = d.get("position", {})
            v_type = d.get("visual", {}).get("visualType")
            txt = json.dumps(d)
            props = [chunk.split('"')[0] for chunk in txt.split('"Property": "')[1:]]
            print(
                f"  {v_id} | {str(v_type):<22} | "
                f"x:{pos.get('x'):>4}, y:{pos.get('y'):>4}, "
                f"w:{pos.get('width'):>4}, h:{pos.get('height'):>4} | Props: {props[:3]}"
            )

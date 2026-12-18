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
    page_path = os.path.join(BASE_DIR, page_dir, "page.json")
    if not os.path.exists(page_path):
        continue
    with open(page_path, "r", encoding="utf-8") as f:
        p_data = json.load(f)
    print(f"=== PAGE: {p_data.get('displayName')} ({page_dir}) ===")

    vis_dir = os.path.join(BASE_DIR, page_dir, "visuals")
    if not os.path.isdir(vis_dir):
        continue
    for v_id in sorted(os.listdir(vis_dir)):
        v_file = os.path.join(vis_dir, v_id, "visual.json")
        if os.path.exists(v_file):
            with open(v_file, "r", encoding="utf-8") as vf:
                v_data = json.load(vf)
            v_type = v_data.get("visual", {}).get("visualType")
            v_str = json.dumps(v_data)
            refs = []
            for chunk in v_str.split('"Entity": "')[1:]:
                entity = chunk.split('"')[0]
                prop = chunk.split('"Property": "')[1].split('"')[0] if '"Property": "' in chunk else "?"
                refs.append(f"{entity}[{prop}]")
            print(f"  Visual: {str(v_type):<22} | ID: {v_id} | Refs: {refs}")

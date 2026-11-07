# -*- coding: utf-8 -*-
import json
import sys

sys.stdout.reconfigure(encoding="utf-8")

with open("figma_bhaktivaani.json", "r", encoding="utf-8") as f:
    data = json.load(f)

print(f"Document Name: {data.get('name')}")
document = data["document"]

for p_idx, page in enumerate(document["children"]):
    print(f"\n--- Page {p_idx+1}: {page['name']} ---")
    children = page.get("children", [])
    print(f"Total top-level frames: {len(children)}")
    for c_idx, child in enumerate(children):
        print(f"  [{c_idx+1}] ID: {child['id']} | Type: {child['type']} | Name: {child['name']}")
        # Print sub-elements
        if "children" in child:
            for sub in child["children"]:
                print(f"      - Sub: ID: {sub['id']} | Type: {sub['type']} | Name: {sub['name']}")

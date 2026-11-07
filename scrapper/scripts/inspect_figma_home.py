# -*- coding: utf-8 -*-
import json
import sys

sys.stdout.reconfigure(encoding="utf-8")

with open("figma_bhaktivaani.json", "r", encoding="utf-8") as f:
    data = json.load(f)

page = data["document"]["children"][0]
home_frame = next(c for c in page["children"] if c["id"] == "7:435")

def inspect_summary(node, depth=0):
    indent = "  " * depth
    name = node.get("name", "")
    ntype = node.get("type", "")
    text = f' -> "{node.get("characters")}"' if ntype == "TEXT" else ""
    children = node.get("children", [])
    
    # print if frame or text
    if ntype in ["FRAME", "COMPONENT", "INSTANCE", "TEXT"] and depth <= 4:
        print(f"{indent}[{ntype}] {name}{text}")
        
    for ch in children:
        inspect_summary(ch, depth + 1)

print("=== HOME FRAME STRUCTURE ===")
inspect_summary(home_frame)

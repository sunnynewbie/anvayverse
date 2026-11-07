# -*- coding: utf-8 -*-
import json
import sys

sys.stdout.reconfigure(encoding="utf-8")

with open("figma_bhaktivaani.json", "r", encoding="utf-8") as f:
    data = json.load(f)

def dump_node(node, depth=0):
    indent = "  " * depth
    name = node.get("name", "")
    ntype = node.get("type", "")
    nid = node.get("id", "")
    
    text_content = ""
    if ntype == "TEXT":
        text_content = f' -> "{node.get("characters", "")}"'
        
    layout = ""
    if "layoutMode" in node:
        layout = f' [Layout: {node.get("layoutMode")}, gap={node.get("itemSpacing")}, p=({node.get("paddingTop")},{node.get("paddingRight")},{node.get("paddingBottom")},{node.get("paddingLeft")})]'
        
    bg = ""
    if "fills" in node and node["fills"]:
        fills = [f"{f.get('type')}:{f.get('color')}" for f in node["fills"] if f.get("visible", True)]
        bg = f" fills={fills}"

    print(f"{indent}- {name} ({ntype}, id={nid}){text_content}{layout}{bg}")
    
    for ch in node.get("children", []):
        dump_node(ch, depth + 1)

# Inspect Nav in Bhakti Vani Home (7:773)
page = data["document"]["children"][0]
for frame in page["children"]:
    for sub in frame.get("children", []):
        if "Nav" in sub.get("name", ""):
            print(f"\n=================== NAV IN {frame['name']} (ID: {sub['id']}) ===================")
            dump_node(sub, 0)

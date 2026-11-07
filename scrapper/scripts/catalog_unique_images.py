# -*- coding: utf-8 -*-
import json
import sys

sys.stdout.reconfigure(encoding="utf-8")

with open("scrapper/figma_bhaktivaani.json", "r", encoding="utf-8") as f:
    data = json.load(f)

page = data["document"]["children"][0]

def find_texts(node):
    texts = []
    if node.get("type") == "TEXT":
        t = node.get("characters", "").strip()
        if t: texts.append(t)
    for ch in node.get("children", []):
        texts.extend(find_texts(ch))
    return texts

def get_node_bbox(node):
    bb = node.get("absoluteBoundingBox", {})
    return f"{int(bb.get('width', 0))}x{int(bb.get('height', 0))}"

all_images = []

def scan_node(node, screen_name, parent_hierarchy=""):
    cur_path = f"{parent_hierarchy} > {node.get('name')}" if parent_hierarchy else node.get('name')
    for f in node.get("fills", []):
        if f.get("type") == "IMAGE":
            all_images.append({
                "screen": screen_name,
                "nodeId": node["id"],
                "nodeName": node.get("name"),
                "imageRef": f.get("imageRef"),
                "dimensions": get_node_bbox(node),
                "path": cur_path,
                "texts": find_texts(node)
            })
    for ch in node.get("children", []):
        scan_node(ch, screen_name, cur_path)

for screen in page["children"]:
    scan_node(screen, screen["name"])

# Unique imageRefs
unique_refs = {}
for img in all_images:
    r = img["imageRef"]
    if r not in unique_refs:
        unique_refs[r] = []
    unique_refs[r].append(img)

print(f"Total image node occurrences: {len(all_images)}")
print(f"Total unique images: {len(unique_refs)}")
print("\nUnique Image References & Associated Context:")
for idx, (ref, occurrences) in enumerate(unique_refs.items(), 1):
    occ = occurrences[0]
    print(f"\n[{idx}] Ref: {ref} | Node: {occ['nodeId']} | Dim: {occ['dimensions']}")
    print(f"    Screen: {occ['screen']}")
    print(f"    Path: {occ['path']}")
    # print nearest text in ancestor if available


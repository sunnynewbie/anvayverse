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
        if t:
            texts.append(t)
    for ch in node.get("children", []):
        texts.extend(find_texts(ch))
    return texts

def find_images(node):
    images = []
    for f in node.get("fills", []):
        if f.get("type") == "IMAGE":
            images.append({
                "nodeId": node["id"],
                "nodeName": node.get("name"),
                "imageRef": f.get("imageRef"),
            })
    for ch in node.get("children", []):
        images.extend(find_images(ch))
    return images

print("=== MAPPING FIGMA IMAGES TO CONTEXT & CATEGORIES ===")
for screen in page["children"]:
    print(f"\nSCREEN: {screen['name']} (ID: {screen['id']})")
    
    # Check top-level sections in this screen
    for section in screen.get("children", []):
        sec_images = find_images(section)
        if sec_images:
            sec_texts = find_texts(section)
            print(f"\n  Section / Container: {section['name']} (ID: {section['id']})")
            print(f"  Texts found: {sec_texts[:8]}")
            print(f"  Images ({len(sec_images)}):")
            for img in sec_images:
                print(f"    - Image Node: {img['nodeId']} | Ref: {img['imageRef']} | Name: {img['nodeName'][:40]}")


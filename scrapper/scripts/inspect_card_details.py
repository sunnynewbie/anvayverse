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

def find_image_fill(node):
    for f in node.get("fills", []):
        if f.get("type") == "IMAGE":
            return f.get("imageRef")
    return None

def walk_cards(node, screen_name):
    # If this node has an IMAGE fill or contains an image
    img_ref = find_image_fill(node)
    if img_ref:
        # Check nearby texts in parent or self
        return [(node["id"], node.get("name"), img_ref, find_texts(node))]
    
    results = []
    for ch in node.get("children", []):
        # If child or subchild has image, check its container
        results.extend(walk_cards(ch, screen_name))
    return results

# Let's inspect Deity Explorer (7:2)
print("=== DEITY EXPLORER CARDS ===")
deity_screen = [c for c in page["children"] if c["id"] == "7:2"][0]
for child in deity_screen["children"][0]["children"]:
    texts = find_texts(child)
    imgs = []
    def get_imgs(n):
        for f in n.get("fills", []):
            if f.get("type") == "IMAGE":
                imgs.append((n["id"], f.get("imageRef")))
        for c in n.get("children", []): get_imgs(c)
    get_imgs(child)
    if imgs or texts:
        print(f"Card ID: {child['id']} | Name: {child['name']}")
        print(f"  Texts: {texts}")
        print(f"  Images: {imgs}")


# -*- coding: utf-8 -*-
import json
import sys

sys.stdout.reconfigure(encoding="utf-8")

with open("figma_bhaktivaani.json", "r", encoding="utf-8") as f:
    data = json.load(f)

page = data["document"]["children"][0]

for frame in page["children"]:
    print(f"\n=======================================================")
    print(f"SCREEN: {frame['name']} (ID: {frame['id']})")
    print(f"=======================================================")
    
    texts = []
    def collect_texts(node):
        if node.get("type") == "TEXT":
            t = node.get("characters", "").strip()
            if t:
                texts.append(t)
        for ch in node.get("children", []):
            collect_texts(ch)
            
    collect_texts(frame)
    print("ALL TEXT LABELS:")
    # print unique or in-order
    for i, t in enumerate(texts[:40]): # first 40 texts
        t_clean = t.replace("\n", " ")
        print(f"  {i+1}. {t_clean}")
    if len(texts) > 40:
        print(f"  ... and {len(texts) - 40} more text elements.")

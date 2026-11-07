# -*- coding: utf-8 -*-
import json
import sys

sys.stdout.reconfigure(encoding="utf-8")

with open("scrapper/figma_bhaktivaani.json", "r", encoding="utf-8") as f:
    data = json.load(f)

page = data["document"]["children"][0]

def get_node_by_id(root, target_id):
    if root.get("id") == target_id:
        return root
    for ch in root.get("children", []):
        res = get_node_by_id(ch, target_id)
        if res: return res
    return None

def get_ancestors_and_texts(target_id):
    path_nodes = []
    def find_path(curr, target):
        path_nodes.append(curr)
        if curr.get("id") == target:
            return True
        for ch in curr.get("children", []):
            if find_path(ch, target):
                return True
        path_nodes.pop()
        return False
    find_path(data["document"], target_id)
    return path_nodes

def extract_texts(node):
    texts = []
    if node.get("type") == "TEXT":
        t = node.get("characters", "").strip()
        if t: texts.append(t)
    for ch in node.get("children", []):
        texts.extend(extract_texts(ch))
    return texts

# List of all image nodes found earlier
image_nodes = [
    # Deity Explorer
    ("7:49", "7da9213e1f4ffede2a034b9167d5ac75bab0a0b4"),
    ("7:140", "7174574c48ff20edf71c5dc2257d1a3e2a0b9e0f"),
    ("7:171", "ced8c0dd3ea4d27e31557552f2501b4a8f7039d3"),
    ("7:272", "0b814c8272eb0b2a04f1fe755348f911b93a7410"),
    ("7:284", "c5a21fa524a046bb02a71522e8c8ce8768f77bf8"),
    ("7:296", "4ac5e1370311f9488bfb1a9abd9a6e5d6bf8da18"),
    ("7:308", "c96fbda303c6c912755d123a49fe3974c8a1db05"),
    ("7:320", "abd7546955ef566e1d608c7a4bebcb2891c7a7d0"),
    ("7:332", "3c6539bc51cf1feca77c35c13ae6fd0731486e75"),
    ("7:344", "25911d761549f05496677de066ebfb299e12fa75"),
    ("7:356", "3b6473c219bd6ca9f859ee6d3d8b6b1c0dcc27bc"),
    ("7:368", "8069ae96065ff63bf80fa82568afce0efab31af7"),
    ("7:380", "61cc100d067268be04c9797c61d6f9e23bd7620d"),
    ("7:392", "9debc7df12bd5f8b448239701ea67ca4f7da4285"),
    ("7:407", "17d21af6426d274e44350c208319bf33b18c514a"),
    # Home Screen
    ("7:476", "d70482f762fbe214bf6019dfbbb4423024213ca5"),
    ("7:516", "1370a31e7e23bd294ec31e32f65421d545997903"),
    ("7:525", "5dcfbc53fe8c6c01c4573ebd622301260b0e016b"),
    ("7:536", "50ac8e95563663394126eeaa5e963b73e781bb27"),
    ("7:544", "035434be41d040dc1aedef82a9e91184b0ba0de2"),
    ("7:552", "aa4e2ef1b386f7c9c19635e75fb1e8d24ced1f31"),
    ("7:560", "52a974fb03e025e676ac371b7011fa0708c558de"),
    ("7:568", "9db191c35eff20747b0ed8d51e71a1c4fe4bfa58"),
    ("7:576", "d9ba31fefd0a319aa908db8e26979d50f3e331ab"),
    # Library Screen
    ("7:869", "1b2e731dc7ebc06ca00a7fb60053687d5367b47b"),
    ("7:914", "8c5bc8cab0d59b865cd3a93819b25a71c673ca0d"),
    ("7:959", "1ac6824d6896094b5d6e46dbd6f158e9ff3fd98f"),
    ("7:1004", "0d44d1aaac2fb96d7ff3131e2e1a2b219d0f2881"),
    ("7:1049", "c17171215549a4c05783c8e7e6ee9dc7572d15c4"),
    ("7:1094", "48543dad898b42512f5f58479a3b7ebaf52feb4d"),
    # Reader Screen
    ("7:1264", "ef843bbf7931aace29a2417878f6993c111e1472"),
    ("7:1355", "fdbcca41bfe0dcddbf33a5158cac2b4c470f0f1a")
]

print("=== EXACT MAPPING OF EACH IMAGE NODE ===")
for nid, iref in image_nodes:
    ancestors = get_ancestors_and_texts(nid)
    # The immediate parent or grandparent card
    parent_card = ancestors[-4] if len(ancestors) >= 4 else ancestors[-2]
    card_name = parent_card.get("name")
    card_texts = extract_texts(parent_card)
    print(f"\n[Node {nid}] Ref: {iref}")
    print(f"  Container: {card_name}")
    print(f"  Texts: {card_texts[:6]}")


# Comprehensive audit of offline JSON packs
import json
from pathlib import Path

packs_dir = Path(r"C:\Users\sunny\bhajan_scapper\application\data\exports\packs")
tax_deities_path = Path(r"C:\Users\sunny\bhajan_scapper\application\data\taxonomy\deities.json")

with open(tax_deities_path, "r", encoding="utf-8") as f:
    tax_deities = json.load(f)
tax_deity_ids = {d["id"] for d in tax_deities}

files = list(packs_dir.glob("*.json"))
print(f"Total JSON files in packs dir: {len(files)}")

errors = []
if len(files) != 35:
    errors.append(f"Expected 35 JSON files, found {len(files)}")

# Check index.json
index_path = packs_dir / "index.json"
if not index_path.exists():
    errors.append("index.json missing")
else:
    with open(index_path, "r", encoding="utf-8") as f:
        idx = json.load(f)
    if idx.get("totalDeities") != 34:
        errors.append(f"index.json totalDeities={idx.get('totalDeities')} != 34")
    if idx.get("totalWorks") != 99:
        errors.append(f"index.json totalWorks={idx.get('totalWorks')} != 99")
    pack_entries = idx.get("packs", [])
    if len(pack_entries) != 34:
        errors.append(f"index.json packs list length={len(pack_entries)} != 34")
    sum_works = sum(p["workCount"] for p in pack_entries)
    if sum_works != 99:
        errors.append(f"index.json sum of pack workCount={sum_works} != 99")

# Check individual deity packs
accounted_works = 0
accounted_stanzas = 0
for d_id in tax_deity_ids:
    pack_file = packs_dir / f"{d_id}.json"
    if not pack_file.exists():
        errors.append(f"Pack file {d_id}.json missing for deity {d_id}")
        continue
    try:
        with open(pack_file, "r", encoding="utf-8") as f:
            p_data = json.load(f)
        if p_data.get("deityId") != d_id:
            errors.append(f"{d_id}.json has mismatching deityId: '{p_data.get('deityId')}'")
        works = p_data.get("works", [])
        if p_data.get("workCount") != len(works):
            errors.append(f"{d_id}.json workCount ({p_data.get('workCount')}) != len(works) ({len(works)})")
        accounted_works += len(works)
        for w in works:
            stanzas = w.get("stanzas", [])
            accounted_stanzas += len(stanzas)
            for s in stanzas:
                if s.get("meaning") is not None:
                    errors.append(f"{d_id}.json work {w.get('slug')} stanza {s.get('order')} has non-null meaning")
                if not s.get("iast") or not s.get("iast").strip():
                    errors.append(f"{d_id}.json work {w.get('slug')} stanza {s.get('order')} missing iast")
    except Exception as e:
        errors.append(f"Failed to read/parse {d_id}.json: {e}")

print(f"Total accounted works across deity packs: {accounted_works}")
print(f"Total accounted stanzas across deity packs: {accounted_stanzas}")
print(f"Total errors found in packs: {len(errors)}")
if errors:
    for e in errors[:10]:
        print("  Error:", e)
else:
    print("ALL 35 OFFLINE JSON PACKS ARE 100% CLEAN AND COMPLIANT!")

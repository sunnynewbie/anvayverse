# -*- coding: utf-8 -*-
import json
import csv
import sys
from pathlib import Path

sys.stdout.reconfigure(encoding='utf-8')
ROOT = Path(r"C:\Users\sunny\bhajan_scapper\application")

# 1. Check Deities
with open(ROOT / "data" / "taxonomy" / "deities.json", "r", encoding="utf-8") as f:
    deities = json.load(f)

print("--- 1. DEITIES AUDIT ---")
deity_map = {}
for d in deities:
    d_id = d.get("id")
    deity_map[d_id] = d
    missing = [l for l in ['gu','gujlish','hi','sa','mr','bn','ta','te','en'] if not d.get(l)]
    if missing:
        print(f"Deity {d_id} missing: {missing}")
print(f"Total Deities: {len(deities)}")

# 2. Check Forms
with open(ROOT / "data" / "taxonomy" / "forms.json", "r", encoding="utf-8") as f:
    forms = json.load(f)

print("\n--- 2. FORMS AUDIT ---")
form_map = {}
for fm in forms:
    fm_id = fm.get("id")
    form_map[fm_id] = fm
    missing = [l for l in ['gu','gujlish','hi','sa','mr','bn','ta','te','en'] if not fm.get(l)]
    if missing:
        print(f"Form {fm_id} missing: {missing}")
print(f"Total Forms: {len(forms)}")

# 3. Check Works
with open(ROOT / "data" / "csv" / "works.csv", "r", encoding="utf-8") as f:
    works = list(csv.DictReader(f))

print(f"\n--- 3. WORKS AUDIT ({len(works)} works) ---")
missing_title_works = []
missing_deity_works = []
missing_form_works = []
missing_stanzas_works = []

LANGS = ['gu','gujlish','hi','sa','mr','bn','ta','te','en']

for i, w in enumerate(works):
    slug = w["slug"]
    title = json.loads(w["title"]) if w["title"].startswith("{") else {"gu": w["title"]}
    deity = json.loads(w["deity"]) if w["deity"].startswith("{") else {"gu": w["deity"]}
    form = json.loads(w["form"]) if w["form"].startswith("{") else {"gu": w["form"]}
    stanzas = json.loads(w["stanzas"]) if w["stanzas"] else []

    t_miss = [l for l in LANGS if not title.get(l)]
    d_miss = [l for l in LANGS if not deity.get(l)]
    f_miss = [l for l in LANGS if not form.get(l)]

    if t_miss:
        missing_title_works.append((i+1, slug, t_miss))
    if d_miss:
        missing_deity_works.append((i+1, slug, d_miss))
    if f_miss:
        missing_form_works.append((i+1, slug, f_miss))

    # Check stanzas
    stanza_issues = []
    for s_idx, s in enumerate(stanzas):
        s_lbl = s.get("label", {})
        if not isinstance(s_lbl, dict):
            s_lbl = {"gu": str(s_lbl)}
        l_miss = [l for l in LANGS if not s_lbl.get(l)]
        has_deva = bool(s.get("textDeva"))
        has_iast = bool(s.get("iast"))
        if l_miss or not has_deva or not has_iast:
            stanza_issues.append((s_idx, l_miss, has_deva, has_iast))
    
    if stanza_issues:
        missing_stanzas_works.append((i+1, slug, len(stanza_issues), len(stanzas)))

print(f"Works with missing title translations: {len(missing_title_works)}")
for item in missing_title_works:
    print("  Title missing:", item)

print(f"Works with missing deity translations: {len(missing_deity_works)}")
for item in missing_deity_works:
    print("  Deity missing:", item)

print(f"Works with missing form translations: {len(missing_form_works)}")
for item in missing_form_works:
    print("  Form missing:", item)

print(f"Works with stanza localization issues: {len(missing_stanzas_works)}")
for item in missing_stanzas_works:
    print("  Stanza issues:", item)

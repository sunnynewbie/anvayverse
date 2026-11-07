import csv
import json

csv.field_size_limit(2**31 - 1)

with open('data/raw/classical_stotras_crawled.json', 'r', encoding='utf-8') as f:
    raw_data = json.load(f)

raw_slugs = [x['slug'] for x in raw_data]

with open('data/csv/works.csv', 'r', encoding='utf-8') as f:
    works = list(csv.DictReader(f))

with open('data/csv/rightsRegister.csv', 'r', encoding='utf-8') as f:
    rights = list(csv.DictReader(f))

works_map = {w['slug']: w for w in works}
rights_map = {r['workSlug']: r for r in rights}

print(f"Total raw crawled works: {len(raw_slugs)}")
print(f"Total works.csv rows: {len(works)}")
print(f"Total rightsRegister.csv rows: {len(rights)}")

missing_in_works = [s for s in raw_slugs if s not in works_map]
missing_in_rights = [s for s in raw_slugs if s not in rights_map]

print(f"Crawled slugs missing in works.csv: {missing_in_works}")
print(f"Crawled slugs missing in rightsRegister.csv: {missing_in_rights}")

# Detailed check on stanzas for crawled works in works.csv
issues = []
sample_checks = []

# Diacritics to look for in IAST: ā, ī, ū, ṛ, ś, ṣ, ṃ, ḥ, ṭ, ḍ, ṇ
iast_diacritics = set("āīūṛṝḷḹṃḥṅñṭḍṇśṣ")

for slug in raw_slugs:
    if slug not in works_map:
        continue
    w = works_map[slug]
    r = rights_map.get(slug, {})
    
    stanzas = json.loads(w['stanzas'])
    raw_item = next(x for x in raw_data if x['slug'] == slug)
    raw_stanzas = raw_item.get('stanzas', [])
    
    # Check count match
    if len(stanzas) != len(raw_stanzas):
        issues.append(f"{slug}: stanza count mismatch works.csv ({len(stanzas)}) vs raw ({len(raw_stanzas)})")
        
    # Check rights
    if r.get('licence') != 'public_domain':
        issues.append(f"{slug}: licence is {r.get('licence')}")
    if r.get('sourceUrl') != raw_item.get('sourceUrl'):
        issues.append(f"{slug}: sourceUrl mismatch")
        
    for idx, s in enumerate(stanzas):
        order = s.get('order')
        if order != idx + 1:
            issues.append(f"{slug} stanza {idx}: bad order {order}")
        if s.get('meaning') is not None:
            issues.append(f"{slug} stanza {idx}: non-null meaning")
            
        guj = s.get('text', '')
        deva = s.get('textDeva', '')
        iast = s.get('iast', '')
        label = s.get('label', {})
        
        if not guj:
            issues.append(f"{slug} stanza {idx}: missing Gujarati text")
        if not deva:
            issues.append(f"{slug} stanza {idx}: missing Devanagari text")
        if not iast:
            issues.append(f"{slug} stanza {idx}: missing IAST text")
            
        # Check if iast has diacritics
        has_diacritics = any(c in iast_diacritics for c in iast)
        if not has_diacritics:
            # Some Sanskrit words might have few diacritics, but a full shloka almost certainly has long vowels or visarga/anusvara/sh/s
            issues.append(f"{slug} stanza {idx}: NO IAST DIACRITICS FOUND IN: {iast[:40]}")
            
        # Check label translations
        expected_langs = ['gu', 'gujlish', 'hi', 'sa', 'mr', 'bn', 'ta', 'te', 'en']
        missing_lbl = [l for l in expected_langs if not label.get(l)]
        if missing_lbl:
            issues.append(f"{slug} stanza {idx}: missing label languages {missing_lbl}")

    sample_checks.append({
        'slug': slug,
        'title': json.loads(w['title']).get('en'),
        'stanzas_count': len(stanzas),
        's1_deva': stanzas[0].get('textDeva', '')[:60],
        's1_guj': stanzas[0].get('text', '')[:60],
        's1_iast': stanzas[0].get('iast', '')[:60],
        'author': r.get('authorName'),
        'death': r.get('authorDeathYear'),
        'source': r.get('sourceUrl')
    })

print(f"Total stanza/rights issues found across 33 works: {len(issues)}")
if issues:
    for iss in issues[:10]:
        print(" ISSUE:", iss)

print("\n--- SAMPLE CHECKS (First 5 crawled works in works.csv) ---")
for sc in sample_checks[:5]:
    print(f"Slug: {sc['slug']} ({sc['title']})")
    print(f"  Author: {sc['author']} (Death: {sc['death']})")
    print(f"  Source: {sc['source']}")
    print(f"  Deva: {sc['s1_deva']}")
    print(f"  Guj : {sc['s1_guj']}")
    print(f"  IAST: {sc['s1_iast']}")
    print()

print("\n--- SAMPLE CHECKS (Last 3 crawled works in works.csv) ---")
for sc in sample_checks[-3:]:
    print(f"Slug: {sc['slug']} ({sc['title']})")
    print(f"  Author: {sc['author']} (Death: {sc['death']})")
    print(f"  Source: {sc['source']}")
    print(f"  Deva: {sc['s1_deva']}")
    print(f"  Guj : {sc['s1_guj']}")
    print(f"  IAST: {sc['s1_iast']}")
    print()

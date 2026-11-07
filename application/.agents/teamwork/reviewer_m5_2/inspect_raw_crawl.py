import json

with open('data/raw/classical_stotras_crawled.json', 'r', encoding='utf-8') as f:
    raw_data = json.load(f)

print(f"=== RAW CRAWL SNAPSHOT ANALYSIS ===")
print(f"Total items: {len(raw_data)}")

domains = {}
deities = {}
categories = {}
total_stanzas = 0
min_stanzas = 999
max_stanzas = 0

for item in raw_data:
    slug = item.get('slug')
    src = item.get('sourceUrl', '')
    domain = src.split('/')[2] if '://' in src else 'unknown'
    domains[domain] = domains.get(domain, 0) + 1
    d_id = item.get('deityId')
    deities[d_id] = deities.get(d_id, 0) + 1
    cat = item.get('category')
    categories[cat] = categories.get(cat, 0) + 1
    stanzas = item.get('stanzas', [])
    total_stanzas += len(stanzas)
    if len(stanzas) < min_stanzas: min_stanzas = len(stanzas)
    if len(stanzas) > max_stanzas: max_stanzas = len(stanzas)

print(f"Domains: {domains}")
print(f"Categories: {categories}")
print(f"Distinct deities ({len(deities)}): {sorted(list(deities.keys()))}")
print(f"Stanzas summary: total={total_stanzas}, min={min_stanzas}, max={max_stanzas}")

empty_or_bad = []
for item in raw_data:
    stanzas = item.get('stanzas', [])
    for s_idx, s in enumerate(stanzas):
        if not isinstance(s, str) or not s.strip():
            empty_or_bad.append((item.get('slug'), s_idx, type(s)))

print(f"Empty or bad raw stanzas: {len(empty_or_bad)}")

print("\nAll 33 raw crawled works:")
for idx, item in enumerate(raw_data):
    stanzas = item.get('stanzas', [])
    print(f"[{idx+1:02d}] {item.get('slug'):<35} | Deity: {item.get('deityId'):<15} | Stanzas: {len(stanzas):<2} | Source: {item.get('sourceUrl')}")

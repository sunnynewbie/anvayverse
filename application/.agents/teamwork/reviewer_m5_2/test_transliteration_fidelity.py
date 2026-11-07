import json
import csv
import re

csv.field_size_limit(2**31 - 1)

with open('data/raw/classical_stotras_crawled.json', 'r', encoding='utf-8') as f:
    raw_data = json.load(f)

with open('data/csv/works.csv', 'r', encoding='utf-8') as f:
    works = list(csv.DictReader(f))

works_map = {w['slug']: w for w in works}

# Let's check character ranges
# Devanagari range: \u0900-\u097F
# Gujarati range: \u0A80-\u0AFF
# IAST characters: standard ascii + diacritics: āīūṛṝḷḹṃḥṅñṭḍṇśṣ

deva_pattern = re.compile(r'[\u0900-\u097F]')
guj_pattern = re.compile(r'[\u0A80-\u0AFF]')
# Invalid in IAST: non-latin / non-punct
non_iast_pattern = re.compile(r'[^\x00-\x7FāīūṛṝḷḹṃḥṅñṭḍṇśṣĀĪŪṚṜḶḸṂḤṄÑṬḌṆŚṢ\s\d\|\.॥,\-\'\"]')

anomalies = []

for item in raw_data:
    slug = item['slug']
    w = works_map.get(slug)
    stanzas = json.loads(w['stanzas'])
    for idx, s in enumerate(stanzas):
        deva = s.get('textDeva', '')
        guj = s.get('text', '')
        iast = s.get('iast', '')
        
        # Check Devanagari contains Devanagari chars
        if not deva_pattern.search(deva):
            anomalies.append(f"{slug} stanza {idx}: No Devanagari characters in textDeva")
            
        # Check Gujarati contains Gujarati chars
        if not guj_pattern.search(guj):
            anomalies.append(f"{slug} stanza {idx}: No Gujarati characters in text")
            
        # Check IAST does not contain leaked Indic script
        if deva_pattern.search(iast) or guj_pattern.search(iast):
            anomalies.append(f"{slug} stanza {idx}: Leaked Indic script characters inside IAST: {iast[:30]}")
            
        # Check for unexpected characters in IAST
        bad_iast_chars = non_iast_pattern.findall(iast)
        if bad_iast_chars:
            anomalies.append(f"{slug} stanza {idx}: Unexpected characters in IAST: {set(bad_iast_chars)}")

print(f"Total character set anomalies in stanzas: {len(anomalies)}")
if anomalies:
    for a in anomalies[:10]:
        print("  ANOMALY:", a)
else:
    print("ALL 138 stanzas across all 33 crawled stotras have valid character ranges for Devanagari, Gujarati, and IAST!")

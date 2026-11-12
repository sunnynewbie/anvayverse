#!/usr/bin/env python3
"""
Updates scripts/data/katha/katha-vikram-betaal-universe.csv with full story text
extracted from scraped C. H. Tawney chapters.
"""
import csv
import json
import re
from pathlib import Path

ROOT = Path("c:/Users/sunny/bhajan_scapper")
RAW_DIR = ROOT / "scrapper/data/katha/vikram-betaal/raw"
CSV_PATH = ROOT / "scripts/data/katha/katha-vikram-betaal-universe.csv"

def clean_story(text: str) -> str:
    # Remove Wikisource footnotes / citations like *[[1]](...)
    text = re.sub(r'[*†‡]?\[\[?\d+\]?\]\(https?://[^\)]+\)', '', text)
    text = re.sub(r'\[\^?\d+\]', '', text)
    text = re.sub(r'​\d+', '', text)
    # Remove Wiki footnote lists at end of text like '1. [↑](...)'
    text = re.split(r'\n\s*1\.\s*\[↑\]', text)[0]
    # Remove Note. sections
    text = re.split(r'\n\s*Note\.\s*\n', text)[0]
    # Remove editorial dividers
    text = re.sub(r'\* \* \*', '', text)
    text = re.sub(r'[ \t]+', ' ', text)
    lines = [l.strip() for l in text.split('\n') if l.strip()]
    return '\n\n'.join(lines)

def extract_all_stories():
    stories = {}
    
    # ---------------- VB-00 & VB-01 (from Ch 75) ----------------
    d75 = json.loads((RAW_DIR / "tawney-ch075.json").read_text(encoding="utf-8"))["markdown"]
    p0_start = d75.find("_Here begins")
    if p0_start == -1: p0_start = d75.find("There is a city named Pratishth")
    p0_end = d75.find("Story of the prince, who was helped")
    stories["VB-00"] = clean_story(d75[p0_start:p0_end])

    p1_start = p0_end
    p1_end_m = re.search(r'and the king again set out to fetch him\.', d75[p1_start:])
    p1_end = p1_start + p1_end_m.end() if p1_end_m else d75.find("Note.")
    stories["VB-01"] = clean_story(d75[p1_start:p1_end])

    # ---------------- VB-02 to VB-24 (from Ch 76 to 98) ----------------
    for ch in range(76, 99):
        code = f"VB-{ch-74:02d}"
        data = json.loads((RAW_DIR / f"tawney-ch{ch:03d}.json").read_text(encoding="utf-8"))["markdown"]
        
        m_ch = re.search(rf'CHAPTER\s+[LXVIC]+\.?', data, re.I)
        start_idx = m_ch.end() if m_ch else 0
        m_vet = re.search(r'\(Vet[aá]la\s*\d+\s*\.?\)', data[start_idx:], re.I)
        if m_vet and m_vet.start() < 200:
            start_idx += m_vet.end()
            
        m_end = re.search(r'(?:left his shoulder and went (?:back|invisibly|through the air)|and the king resolutely set out on his former path|and the king again set out to fetch him|king Trivikramasena, with the corpse on his shoulder, went on in silence)', data[start_idx:], re.I)
        if m_end:
            dot_idx = data[start_idx + m_end.start():].find('.')
            if dot_idx != -1:
                end_idx = start_idx + m_end.start() + dot_idx + 1
            else:
                end_idx = start_idx + m_end.end()
        else:
            m_fallback = re.search(r'\n(?:\s*Note\b|\s*CHAPTER\s+[LXVIC]+)', data[start_idx:], re.I)
            end_idx = start_idx + m_fallback.start() if m_fallback else len(data)
            
        story_raw = data[start_idx:end_idx]
        stories[code] = clean_story(story_raw)

    # ---------------- VB-25 (from Ch 99) ----------------
    d99 = json.loads((RAW_DIR / "tawney-ch099.json").read_text(encoding="utf-8"))["markdown"]
    m_ch99 = re.search(r'CHAPTER\s+XCIX\.?', d99, re.I)
    start_99 = m_ch99.end() if m_ch99 else 0
    m_vet99 = re.search(r'\(Vet[aá]la\s*25\s*\.?\)', d99[start_99:], re.I)
    if m_vet99 and m_vet99.start() < 200:
        start_99 += m_vet99.end()
    m_end99 = re.search(r'\n(?:\s*Note\b|\s*\[?1\]?\s*\[↑\])', d99[start_99:], re.I)
    end_99 = start_99 + m_end99.start() if m_end99 else len(d99)
    stories["VB-25"] = clean_story(d99[start_99:end_99])

    return stories

def main():
    stories = extract_all_stories()
    print(f"Extracted {len(stories)} stories.")

    # Read existing CSV
    rows = []
    with open(CSV_PATH, 'r', encoding='utf-8') as f:
        reader = csv.DictReader(f)
        fieldnames = list(reader.fieldnames)
        for r in reader:
            rows.append(r)

    if 'full_story_en' not in fieldnames:
        fieldnames.append('full_story_en')

    # Update rows
    for r in rows:
        code = r['story_id']
        if code in stories:
            r['full_story_en'] = stories[code]
            print(f"  {code}: added full story ({len(stories[code].split())} words)")
        else:
            print(f"  [WARN] missing text for {code}")

    # Write back to CSV
    with open(CSV_PATH, 'w', encoding='utf-8', newline='') as f:
        writer = csv.DictWriter(f, fieldnames=fieldnames, quoting=csv.QUOTE_MINIMAL)
        writer.writeheader()
        writer.writerows(rows)

    print(f"\n[OK] Successfully updated {CSV_PATH} with all full stories!")

if __name__ == '__main__':
    main()

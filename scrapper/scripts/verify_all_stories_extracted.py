#!/usr/bin/env python3
"""
Accurately parse and verify story text extraction for all 26 Vikram & Betaal tales.
"""
import json
import re
from pathlib import Path

ROOT = Path("c:/Users/sunny/bhajan_scapper/scrapper/data/katha/vikram-betaal/raw")

def clean_story(text: str) -> str:
    # Remove Wikisource footnotes / citations
    text = re.sub(r'[*†]?\[\[?\d+\]?\]\(https?://[^\)]+\)', '', text)
    text = re.sub(r'\[\^?\d+\]', '', text)
    text = re.sub(r'​\d+', '', text)
    # Remove leading/trailing markers and excessive spaces
    text = re.sub(r'\* \* \*', '', text)
    text = re.sub(r'[ \t]+', ' ', text)
    lines = [l.strip() for l in text.split('\n') if l.strip()]
    return '\n\n'.join(lines)

stories = {}

# Ch 75 has VB-00 and VB-01
d75 = json.loads((ROOT / "tawney-ch075.json").read_text(encoding="utf-8"))["markdown"]
# Find VB-00
p0_start = d75.find("_Here begins")
if p0_start == -1: p0_start = d75.find("There is a city named Pratishth")
p0_end = d75.find("Story of the prince, who was helped")
vb00 = d75[p0_start:p0_end]
stories["VB-00"] = clean_story(vb00)

# VB-01
p1_start = p0_end
# End of VB-01 is where Vetala leaves shoulder
p1_end_m = re.search(r'and the king again set out to fetch him\.', d75[p1_start:])
p1_end = p1_start + p1_end_m.end() if p1_end_m else d75.find("Note.")
stories["VB-01"] = clean_story(d75[p1_start:p1_end])

# Ch 76 to 98 -> VB-02 to VB-24
for ch in range(76, 99):
    code = f"VB-{ch-74:02d}"
    data = json.loads((ROOT / f"tawney-ch{ch:03d}.json").read_text(encoding="utf-8"))["markdown"]
    
    # Locate CHAPTER heading for this chapter
    m_ch = re.search(rf'CHAPTER\s+[LXVIC]+\.?', data, re.I)
    start_idx = m_ch.end() if m_ch else 0
    # Next, skip (Vetála N) heading if present
    m_vet = re.search(r'\(Vet[aá]la\s*\d+\s*\.?\)', data[start_idx:], re.I)
    if m_vet and m_vet.start() < 200:
        start_idx += m_vet.end()
        
    # Story end: find where Vetala leaves shoulder, or for Ch 98 where King remains silent
    # Typically: "went back to that / his tree" or "left his shoulder and went back"
    m_end = re.search(r'(?:left his shoulder and went (?:back|invisibly|through the air)|and the king resolutely set out on his former path|and the king again set out to fetch him|king Trivikramasena, with the corpse on his shoulder, went on in silence)', data[start_idx:], re.I)
    if m_end:
        # include the sentence ending
        dot_idx = data[start_idx + m_end.start():].find('.')
        if dot_idx != -1:
            end_idx = start_idx + m_end.start() + dot_idx + 1
        else:
            end_idx = start_idx + m_end.end()
    else:
        # Fallback before "Note." or next CHAPTER
        m_fallback = re.search(r'\n(?:\s*Note\b|\s*CHAPTER\s+[LXVIC]+)', data[start_idx:], re.I)
        end_idx = start_idx + m_fallback.start() if m_fallback else len(data)
        
    story_raw = data[start_idx:end_idx]
    stories[code] = clean_story(story_raw)

# Ch 99 -> VB-25
d99 = json.loads((ROOT / "tawney-ch099.json").read_text(encoding="utf-8"))["markdown"]
m_ch99 = re.search(r'CHAPTER\s+XCIX\.?', d99, re.I)
start_99 = m_ch99.end() if m_ch99 else 0
m_vet99 = re.search(r'\(Vet[aá]la\s*25\s*\.?\)', d99[start_99:], re.I)
if m_vet99 and m_vet99.start() < 200:
    start_99 += m_vet99.end()
# End of VB-25 is before Note. or end of tale
m_end99 = re.search(r'\n(?:\s*Note\b|\s*\[?1\]?\s*\[↑\])', d99[start_99:], re.I)
end_99 = start_99 + m_end99.start() if m_end99 else len(d99)
stories["VB-25"] = clean_story(d99[start_99:end_99])

print(f"Successfully extracted all {len(stories)} stories!")
for code in sorted(stories.keys()):
    txt = stories[code]
    wcnt = len(txt.split())
    first_few = txt[:80].replace('\n', ' ')
    last_few = txt[-80:].replace('\n', ' ')
    print(f"{code}: {wcnt:5d} words | START: {first_few}... | END: ...{last_few}")

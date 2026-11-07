# -*- coding: utf-8 -*-
"""
Adversarial Copyright & Public Domain Scanner
Challenger 2 - Milestone 5
Scans works.csv, rightsRegister.csv, and offline JSON packs for:
1. Strictly null `meaning` fields across all stanzas.
2. Modern copyright notices, commentary, or editorial annotations.
3. Author death dates and antiquity (> 60 years post-mortem / pre-1965 / classical antiquity).
"""

import os
import sys
import csv
import json
import re
from pathlib import Path

csv.field_size_limit(2**31 - 1)

APP_ROOT = Path("c:/Users/sunny/bhajan_scapper/application")
SCRAPPER_ROOT = Path("c:/Users/sunny/bhajan_scapper/scrapper")

COPYRIGHT_PATTERNS = [
    re.compile(r"\bcopyright\b", re.IGNORECASE),
    re.compile(r"\ball\s+rights?\s+reserved\b", re.IGNORECASE),
    re.compile(r"©"),
    re.compile(r"\([cC]\)"),
    re.compile(r"\([pP]\)"),
    re.compile(r"\bisbn\b", re.IGNORECASE),
    re.compile(r"\btranslation\s+copyright\b", re.IGNORECASE),
    re.compile(r"\bcommentary\s+by\b", re.IGNORECASE),
    re.compile(r"\beditorial\s+note\b", re.IGNORECASE),
    re.compile(r"\breproduced\s+with\s+permission\b", re.IGNORECASE),
]

def scan_copyright_notices(text, context=""):
    """Returns any matched copyright pattern in text."""
    if not text or not isinstance(text, str):
        return []
    matches = []
    for pat in COPYRIGHT_PATTERNS:
        m = pat.search(text)
        if m:
            matches.append(f"{pat.pattern} matched '{m.group(0)}' in {context}")
    return matches

def main():
    print("=" * 80)
    print(" ADVERSARIAL COPYRIGHT & PUBLIC DOMAIN SCANNER (CHALLENGER 2)")
    print("=" * 80)

    total_checks = 0
    failures = []

    def check(condition, desc, error_msg=""):
        nonlocal total_checks
        total_checks += 1
        if condition:
            print(f"  [PASS] {desc}")
        else:
            print(f"  [FAIL] {desc} - {error_msg}")
            failures.append((desc, error_msg))

    # -------------------------------------------------------------------------
    # PART 1: Scan works.csv (Application & Scrapper)
    # -------------------------------------------------------------------------
    for repo_name, root_dir in [("application", APP_ROOT), ("scrapper", SCRAPPER_ROOT)]:
        works_csv_path = root_dir / "data" / "csv" / "works.csv"
        print(f"\nScanning works.csv in {repo_name} ({works_csv_path})...")

        with open(works_csv_path, "r", encoding="utf-8") as f:
            reader = list(csv.DictReader(f))

        check(len(reader) == 99, f"{repo_name} works.csv has exactly 99 works", f"Found {len(reader)}")

        non_null_meanings = []
        copyright_hits = []
        total_stanzas = 0

        for row_idx, row in enumerate(reader, start=1):
            slug = row["slug"]
            stanzas_json = row["stanzas"]
            try:
                stanzas = json.loads(stanzas_json)
            except Exception as e:
                failures.append((f"Row {row_idx} ({slug}) stanzas valid JSON", str(e)))
                continue

            for st_idx, st in enumerate(stanzas):
                total_stanzas += 1
                meaning = st.get("meaning")
                if meaning is not None:
                    non_null_meanings.append(f"Work {slug} stanza {st_idx}: {meaning}")

                # Scan text fields for modern commentary / copyright notices
                for field in ["text", "textDeva", "iast"]:
                    val = st.get(field, "")
                    hits = scan_copyright_notices(val, f"{slug}[{st_idx}].{field}")
                    if hits:
                        copyright_hits.extend(hits)

            # Check title and authorName
            for field in ["title", "authorName"]:
                val = row.get(field, "")
                hits = scan_copyright_notices(val, f"{slug}.{field}")
                if hits:
                    copyright_hits.extend(hits)

        check(
            len(non_null_meanings) == 0,
            f"100% of stanzas in {repo_name} works.csv have strictly null meaning ({total_stanzas} stanzas)",
            f"Violations: {non_null_meanings[:5]}"
        )
        check(
            len(copyright_hits) == 0,
            f"Zero modern copyright notices/commentary found in {repo_name} works.csv",
            f"Violations: {copyright_hits[:5]}"
        )

    # -------------------------------------------------------------------------
    # PART 2: Scan Offline Packs (application & scrapper)
    # -------------------------------------------------------------------------
    for repo_name, root_dir in [("application", APP_ROOT), ("scrapper", SCRAPPER_ROOT)]:
        packs_dir = root_dir / "data" / "exports" / "packs"
        print(f"\nScanning offline packs in {repo_name} ({packs_dir})...")

        pack_files = list(packs_dir.glob("*.json"))
        check(len(pack_files) == 35, f"{repo_name} has exactly 35 pack JSON files", f"Found {len(pack_files)}")

        pack_non_null_meanings = []
        pack_copyright_hits = []
        total_pack_works = 0

        for p in pack_files:
            try:
                with open(p, "r", encoding="utf-8") as f:
                    data = json.load(f)
            except Exception as e:
                failures.append((f"Pack {p.name} valid JSON", str(e)))
                continue

            if p.name == "index.json":
                # Verify index metadata
                check(data.get("totalDeities") == 34, f"{repo_name} index.json totalDeities == 34", f"Actual: {data.get('totalDeities')}")
                check(data.get("totalWorks") == 99, f"{repo_name} index.json totalWorks == 99", f"Actual: {data.get('totalWorks')}")
                continue

            # Deity pack
            works = data.get("works", [])
            total_pack_works += len(works)

            for w in works:
                slug = w.get("slug")
                for st_idx, st in enumerate(w.get("stanzas", [])):
                    meaning = st.get("meaning")
                    if meaning is not None:
                        pack_non_null_meanings.append(f"{p.name} -> {slug} stanza {st_idx}: {meaning}")

                    for field in ["text", "textDeva", "iast", "label"]:
                        val = st.get(field, "")
                        if isinstance(val, dict):
                            val = json.dumps(val)
                        hits = scan_copyright_notices(val, f"{p.name}->{slug}[{st_idx}].{field}")
                        if hits:
                            pack_copyright_hits.extend(hits)

                for field in ["title", "authorName"]:
                    val = w.get(field, "")
                    if isinstance(val, dict):
                        val = json.dumps(val)
                    hits = scan_copyright_notices(val, f"{p.name}->{slug}.{field}")
                    if hits:
                        pack_copyright_hits.extend(hits)

        check(
            len(pack_non_null_meanings) == 0,
            f"100% of stanzas in {repo_name} packs have strictly null meaning",
            f"Violations: {pack_non_null_meanings[:5]}"
        )
        check(
            len(pack_copyright_hits) == 0,
            f"Zero modern copyright notices/commentary found in {repo_name} packs",
            f"Violations: {pack_copyright_hits[:5]}"
        )

    # -------------------------------------------------------------------------
    # PART 3: Scan rightsRegister.csv & Verify Author Antiquity / Post-Mortem > 60 yrs
    # -------------------------------------------------------------------------
    for repo_name, root_dir in [("application", APP_ROOT), ("scrapper", SCRAPPER_ROOT)]:
        rights_csv_path = root_dir / "data" / "csv" / "rightsRegister.csv"
        works_csv_path = root_dir / "data" / "csv" / "works.csv"
        print(f"\nScanning rightsRegister.csv in {repo_name} ({rights_csv_path})...")

        with open(works_csv_path, "r", encoding="utf-8") as f:
            works_slugs = [r["slug"] for r in csv.DictReader(f)]

        with open(rights_csv_path, "r", encoding="utf-8") as f:
            records = list(csv.DictReader(f))

        check(len(records) == 99, f"{repo_name} rightsRegister.csv has exactly 99 records", f"Found {len(records)}")

        rights_slugs = [r["workSlug"] for r in records]
        slug_mismatch = set(works_slugs) ^ set(rights_slugs)
        check(len(slug_mismatch) == 0, f"1:1 slug alignment between works.csv and rightsRegister.csv in {repo_name}", f"Mismatches: {slug_mismatch}")

        licence_violations = []
        death_year_violations = []
        modern_author_violations = []

        for rec_idx, rec in enumerate(records, start=1):
            slug = rec.get("workSlug", "")
            author_name = rec.get("authorName", "")
            death_year = rec.get("authorDeathYear", "").strip()
            death_raw = rec.get("deathDateRaw", "").strip()
            note = rec.get("deathYearNote", "")
            licence = rec.get("licence", "").strip()

            # Check licence is strictly public_domain
            if licence != "public_domain":
                licence_violations.append(f"{slug}: licence is '{licence}'")

            # Check death year
            # Valid: 'pre-1965' or integer < 1965
            is_valid_death = False
            if death_year.lower() == "pre-1965" or death_raw.lower() == "pre-1965":
                is_valid_death = True
            elif death_year.isdigit() and int(death_year) < 1965:
                is_valid_death = True

            # If death year is digit and >= 1965, flag violation
            if death_year.isdigit() and int(death_year) >= 1965:
                modern_author_violations.append(f"{slug} ({author_name}): deathYear={death_year} >= 1965!")

            # Scan author string for year ranges (e.g. 1854-1914 or 1532-1623)
            # Find year ranges of the form YYYY-YYYY or YYYY
            # Make sure no death year in the range is >= 1965
            year_matches = re.findall(r"(\d{3,4})\s*[–\-]\s*(\d{3,4})", author_name)
            for b_str, d_str in year_matches:
                b, d = int(b_str), int(d_str)
                if d >= 1965:
                    modern_author_violations.append(f"{slug} ({author_name}): end year {d} >= 1965!")

            if not is_valid_death:
                death_year_violations.append(f"{slug} ({author_name}): deathYear='{death_year}', raw='{death_raw}'")

        check(
            len(licence_violations) == 0,
            f"100% of records in {repo_name} rightsRegister.csv have licence == 'public_domain'",
            f"Violations: {licence_violations[:5]}"
        )
        check(
            len(modern_author_violations) == 0,
            f"Zero modern authors (death year >= 1965) in {repo_name} rightsRegister.csv",
            f"Violations: {modern_author_violations[:5]}"
        )
        check(
            len(death_year_violations) == 0,
            f"100% of records in {repo_name} rightsRegister.csv have verified > 60 yrs post-mortem / classical antiquity",
            f"Violations: {death_year_violations[:5]}"
        )

    # -------------------------------------------------------------------------
    # PART 4: Summary & Verdict
    # -------------------------------------------------------------------------
    print("\n" + "=" * 80)
    print(f" TOTAL CHECKS EXECUTED: {total_checks}")
    print(f" TOTAL FAILURES       : {len(failures)}")
    print("=" * 80)

    if failures:
        print("FAILED AUDIT CHECKS:")
        for desc, err in failures:
            print(f" - {desc}: {err}")
        sys.exit(1)
    else:
        print("ALL COPYRIGHT, PUBLIC DOMAIN, AND DATA FIDELITY CHECKS PASSED CLEANLY.")
        sys.exit(0)

if __name__ == "__main__":
    main()

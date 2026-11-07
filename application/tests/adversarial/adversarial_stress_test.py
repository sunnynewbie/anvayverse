# -*- coding: utf-8 -*-
"""
Adversarial Stress Test Suite for Milestone 5
Verifies dataset integrity, RFC 4180 quoting, slug alignment, deity taxonomy representation,
stanza schema adherence, IAST transliteration with diacritics, null meaning enforcement,
and offline export pack parsing.
"""

import csv
import json
import re
import sys
import unittest
from pathlib import Path

BASE_DIR = Path(__file__).resolve().parent.parent.parent
DATA_DIR = BASE_DIR / "data"
CSV_DIR = DATA_DIR / "csv"
PACKS_DIR = DATA_DIR / "exports" / "packs"
TAXONOMY_DIR = DATA_DIR / "taxonomy"
RAW_DIR = DATA_DIR / "raw"

CANONICAL_LANGS = ["gu", "gujlish", "hi", "sa", "mr", "bn", "ta", "te", "en"]
TARGET_DIACRITICS = set("āīūṛśṣṃḥṭḍṇĀĪŪṚŚṢṂḤṬḌṆ")
SLUG_REGEX = re.compile(r"^[a-z0-9]+(?:-[a-z0-9]+)*$")
HTML_ENTITY_REGEX = re.compile(r"&(?:amp|quot|lt|gt|nbsp|#\d+|#x[0-9a-fA-F]+);")
ILLEGAL_CTRL_CHARS = set(chr(i) for i in list(range(0, 9)) + [11, 12] + list(range(14, 32)))


class AdversarialStressTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        # 1. Load works.csv
        cls.works_path = CSV_DIR / "works.csv"
        cls.assertTrue(cls.works_path.exists(), f"Missing {cls.works_path}")
        with open(cls.works_path, "r", encoding="utf-8") as f:
            cls.works_reader = csv.DictReader(f)
            cls.works_fieldnames = list(cls.works_reader.fieldnames)
            cls.works_rows = list(cls.works_reader)

        # 2. Load rightsRegister.csv
        cls.rights_path = CSV_DIR / "rightsRegister.csv"
        cls.assertTrue(cls.rights_path.exists(), f"Missing {cls.rights_path}")
        with open(cls.rights_path, "r", encoding="utf-8") as f:
            cls.rights_reader = csv.DictReader(f)
            cls.rights_fieldnames = list(cls.rights_reader.fieldnames)
            cls.rights_rows = list(cls.rights_reader)

        # 3. Load taxonomy deities
        cls.deities_path = TAXONOMY_DIR / "deities.json"
        cls.assertTrue(cls.deities_path.exists(), f"Missing {cls.deities_path}")
        with open(cls.deities_path, "r", encoding="utf-8") as f:
            cls.deities = json.load(f)

        # 4. Load taxonomy forms
        cls.forms_path = TAXONOMY_DIR / "forms.json"
        cls.assertTrue(cls.forms_path.exists(), f"Missing {cls.forms_path}")
        with open(cls.forms_path, "r", encoding="utf-8") as f:
            cls.forms = json.load(f)

        # 5. Load crawled snapshot if exists
        cls.crawled_path = RAW_DIR / "classical_stotras_crawled.json"
        if cls.crawled_path.exists():
            with open(cls.crawled_path, "r", encoding="utf-8") as f:
                cls.crawled_works = json.load(f)
        else:
            cls.crawled_works = []

    # ==========================================================================
    # DIMENSION 1: CSV RFC 4180 Integrity, Delimiters, Quoting & Fields
    # ==========================================================================
    def test_csv_01_works_row_and_column_count(self):
        """Verify works.csv has exactly 99 data rows and 16 canonical columns."""
        expected_cols = [
            "_id", "authorId", "authorName", "deity", "deityId", "durationMin",
            "form", "formId", "language", "occasionIds", "script", "slug",
            "stanzas", "status", "title", "version"
        ]
        self.assertEqual(len(self.works_rows), 99, f"Expected 99 works, found {len(self.works_rows)}")
        self.assertEqual(self.works_fieldnames, expected_cols, "works.csv column headers mismatch")

    def test_csv_02_works_no_missing_or_extra_fields_per_row(self):
        """Stress-test every row of works.csv for missing fields or delimiter drift."""
        optional_cols = {"authorId", "occasionIds"}
        for idx, row in enumerate(self.works_rows, start=1):
            for col in self.works_fieldnames:
                val = row.get(col)
                self.assertIsNotNone(val, f"Row {idx} ({row.get('slug')}): column '{col}' is None")
                if col not in optional_cols:
                    self.assertTrue(len(val.strip()) > 0, f"Row {idx} ({row.get('slug')}): column '{col}' is empty")

    def test_csv_03_rights_register_row_and_column_count(self):
        """Verify rightsRegister.csv has exactly 99 data rows and 11 canonical columns."""
        expected_cols = [
            "authorDeathYear", "authorName", "checkedBy", "checkedOn", "deathDateRaw",
            "deathYearNote", "licence", "proofLink", "revisionId", "sourceUrl", "workSlug"
        ]
        self.assertEqual(len(self.rights_rows), 99, f"Expected 99 rights records, found {len(self.rights_rows)}")
        self.assertEqual(self.rights_fieldnames, expected_cols, "rightsRegister.csv column headers mismatch")

    def test_csv_04_rights_register_no_missing_fields_per_row(self):
        """Stress-test every row of rightsRegister.csv for missing or blank fields."""
        for idx, row in enumerate(self.rights_rows, start=1):
            for col in self.rights_fieldnames:
                val = row.get(col)
                self.assertIsNotNone(val, f"Row {idx} ({row.get('workSlug')}): column '{col}' is None")
                self.assertTrue(len(val.strip()) > 0, f"Row {idx} ({row.get('workSlug')}): column '{col}' is empty")

    def test_csv_05_raw_file_rfc4180_and_control_characters(self):
        """Scan raw CSV files byte-by-byte for null bytes and illegal ASCII control chars."""
        for path in [self.works_path, self.rights_path]:
            raw_content = path.read_text(encoding="utf-8")
            # Null byte check
            self.assertNotIn("\x00", raw_content, f"Null byte detected in {path.name}")
            # Illegal control characters
            found_ctrl = [c for c in raw_content if c in ILLEGAL_CTRL_CHARS]
            self.assertEqual(found_ctrl, [], f"Illegal control characters detected in {path.name}")

    # ==========================================================================
    # DIMENSION 2: Primary Keys, Slugs & Bijective Foreign Key Alignment
    # ==========================================================================
    def test_slug_01_slug_format_conformance(self):
        """Verify all slugs match kebab-case regex ^[a-z0-9]+(?:-[a-z0-9]+)*$."""
        for w in self.works_rows:
            slug = w["slug"]
            self.assertTrue(SLUG_REGEX.match(slug), f"Invalid slug format: '{slug}'")

    def test_slug_02_works_slug_uniqueness(self):
        """Verify all 99 slugs in works.csv are strictly unique (no duplicates)."""
        slugs = [w["slug"] for w in self.works_rows]
        self.assertEqual(len(slugs), len(set(slugs)), "Duplicate slug detected in works.csv")

    def test_slug_03_rights_slug_uniqueness(self):
        """Verify all 99 workSlugs in rightsRegister.csv are strictly unique."""
        slugs = [r["workSlug"] for r in self.rights_rows]
        self.assertEqual(len(slugs), len(set(slugs)), "Duplicate workSlug detected in rightsRegister.csv")

    def test_slug_04_bijective_alignment_between_registries(self):
        """Verify exact 1:1 bijective alignment between works.csv and rightsRegister.csv."""
        works_slugs = set(w["slug"] for w in self.works_rows)
        rights_slugs = set(r["workSlug"] for r in self.rights_rows)
        missing_in_rights = works_slugs - rights_slugs
        orphans_in_rights = rights_slugs - works_slugs
        self.assertEqual(missing_in_rights, set(), f"Works missing rights records: {missing_in_rights}")
        self.assertEqual(orphans_in_rights, set(), f"Orphaned rights records: {orphans_in_rights}")

    def test_slug_05_author_name_consistency(self):
        """Verify authorName strictly matches between works.csv and rightsRegister.csv."""
        rights_map = {r["workSlug"]: r for r in self.rights_rows}
        for w in self.works_rows:
            r = rights_map[w["slug"]]
            self.assertEqual(
                w["authorName"], r["authorName"],
                f"authorName mismatch for {w['slug']}: '{w['authorName']}' vs '{r['authorName']}'"
            )

    # ==========================================================================
    # DIMENSION 3: Single Category Constraint (`stotra`) & Multi-lingual Labels
    # ==========================================================================
    def test_cat_01_all_crawled_target_works_belong_to_stotra(self):
        """Verify all crawled works belong strictly to category 'stotra'."""
        crawled_slugs = {x["slug"] for x in self.crawled_works}
        for w in self.works_rows:
            if w["slug"] in crawled_slugs:
                self.assertEqual(
                    w["formId"], "stotra",
                    f"Crawled work '{w['slug']}' has invalid formId '{w['formId']}', expected 'stotra'"
                )

    def test_cat_02_all_stotra_works_have_matching_localized_labels(self):
        """Verify every work with formId 'stotra' has complete matching labels in Gujarati, Hindi, English."""
        stotra_works = [w for w in self.works_rows if w["formId"] == "stotra"]
        self.assertGreaterEqual(len(stotra_works), 33, "Expected at least 33 stotra works")

        for w in stotra_works:
            form_obj = json.loads(w["form"])
            self.assertEqual(
                form_obj.get("gu"), "સ્તોત્ર",
                f"Work {w['slug']} form Gujarati label mismatch: {form_obj.get('gu')}"
            )
            self.assertEqual(
                form_obj.get("hi"), "स्तोत्र",
                f"Work {w['slug']} form Hindi label mismatch: {form_obj.get('hi')}"
            )
            self.assertEqual(
                form_obj.get("en"), "Stotra",
                f"Work {w['slug']} form English label mismatch: {form_obj.get('en')}"
            )
            for lang in CANONICAL_LANGS:
                self.assertTrue(
                    bool(form_obj.get(lang)),
                    f"Work {w['slug']} form missing translation for '{lang}'"
                )

    # ==========================================================================
    # DIMENSION 4: 34 Deities Taxonomy Representation
    # ==========================================================================
    def test_deity_01_all_34_taxonomic_deities_represented(self):
        """Verify that all 34 deities from deities.json have >= 1 verified work in works.csv."""
        taxonomy_deity_ids = {d["id"] for d in self.deities}
        self.assertEqual(len(taxonomy_deity_ids), 34, "Expected exactly 34 deities in taxonomy")

        deity_counts = {d_id: 0 for d_id in taxonomy_deity_ids}
        for w in self.works_rows:
            d_id = w["deityId"]
            self.assertIn(d_id, taxonomy_deity_ids, f"Work {w['slug']} has unknown deityId '{d_id}'")
            deity_counts[d_id] += 1

        unrepresented = [d_id for d_id, count in deity_counts.items() if count == 0]
        self.assertEqual(unrepresented, [], f"Deities with 0 works: {unrepresented}")

    def test_deity_02_deity_localization_dictionary_complete(self):
        """Verify that every work has a complete 9-language deity localization dictionary."""
        for w in self.works_rows:
            deity_obj = json.loads(w["deity"])
            for lang in CANONICAL_LANGS:
                val = deity_obj.get(lang)
                self.assertTrue(
                    bool(val and val.strip()),
                    f"Work {w['slug']} deity field missing '{lang}' translation"
                )

    # ==========================================================================
    # DIMENSION 5: Stanza Schema, IAST Diacritics & Strict Null Meaning
    # ==========================================================================
    def test_stanza_01_stanzas_valid_json_and_consecutive_order(self):
        """Verify stanzas JSON parses cleanly and maintains 1-based consecutive sequence."""
        for w in self.works_rows:
            stanzas = json.loads(w["stanzas"])
            self.assertIsInstance(stanzas, list, f"Work {w['slug']} stanzas is not a list")
            self.assertGreater(len(stanzas), 0, f"Work {w['slug']} has 0 stanzas")
            orders = [s.get("order") for s in stanzas]
            expected = list(range(1, len(stanzas) + 1))
            self.assertEqual(orders, expected, f"Work {w['slug']} bad stanza ordering: {orders}")

    def test_stanza_02_text_and_text_deva_non_empty(self):
        """Verify every stanza across all 99 works has non-empty text and textDeva."""
        for w in self.works_rows:
            stanzas = json.loads(w["stanzas"])
            for idx, s in enumerate(stanzas):
                text = s.get("text", "")
                text_deva = s.get("textDeva", "")
                self.assertTrue(
                    bool(text and text.strip()),
                    f"Work {w['slug']} stanza {idx+1} has empty text"
                )
                self.assertTrue(
                    bool(text_deva and text_deva.strip()),
                    f"Work {w['slug']} stanza {idx+1} has empty textDeva"
                )

    def test_stanza_03_strictly_null_meaning_across_all_stanzas(self):
        """Verify that meaning is STRICTLY null (None) across every stanza of every work."""
        for w in self.works_rows:
            stanzas = json.loads(w["stanzas"])
            for idx, s in enumerate(stanzas):
                meaning = s.get("meaning")
                self.assertIsNone(
                    meaning,
                    f"COPYRIGHT VIOLATION: Work {w['slug']} stanza {idx+1} has non-null meaning: {meaning}"
                )

    def test_stanza_04_iast_non_empty_across_all_stanzas(self):
        """Verify every stanza across all 99 works has non-empty IAST transliteration."""
        for w in self.works_rows:
            stanzas = json.loads(w["stanzas"])
            for idx, s in enumerate(stanzas):
                iast = s.get("iast", "")
                self.assertTrue(
                    bool(iast and iast.strip()),
                    f"Work {w['slug']} stanza {idx+1} has empty IAST transliteration"
                )

    def test_stanza_05_crawled_classical_stotras_have_valid_diacritics(self):
        """Verify every stanza of newly crawled classical stotras contains valid IAST diacritics."""
        crawled_slugs = {x["slug"] for x in self.crawled_works}
        for w in self.works_rows:
            if w["slug"] in crawled_slugs:
                stanzas = json.loads(w["stanzas"])
                for idx, s in enumerate(stanzas):
                    iast = s.get("iast", "")
                    has_diacritic = any(c in TARGET_DIACRITICS for c in iast)
                    self.assertTrue(
                        has_diacritic,
                        f"Work {w['slug']} stanza {idx+1} lacks valid IAST diacritic characters in: '{iast}'"
                    )

    def test_stanza_06_stanza_labels_complete_multilingual(self):
        """Verify every stanza has a complete 9-language dictionary in label."""
        for w in self.works_rows:
            stanzas = json.loads(w["stanzas"])
            for idx, s in enumerate(stanzas):
                label = s.get("label", {})
                self.assertIsInstance(label, dict, f"Work {w['slug']} stanza {idx+1} label is not a dict")
                for lang in CANONICAL_LANGS:
                    self.assertTrue(
                        bool(label.get(lang)),
                        f"Work {w['slug']} stanza {idx+1} label missing '{lang}' translation"
                    )

    # ==========================================================================
    # DIMENSION 6: Offline JSON Export Packs Stress Test
    # ==========================================================================
    def test_pack_01_all_35_packs_present_and_parse_cleanly(self):
        """Verify exactly 35 JSON pack files exist and parse without syntax errors."""
        pack_files = list(PACKS_DIR.glob("*.json"))
        self.assertEqual(len(pack_files), 35, f"Expected 35 JSON pack files, found {len(pack_files)}")

        for pf in pack_files:
            try:
                with open(pf, "r", encoding="utf-8") as f:
                    data = json.load(f)
                self.assertIsInstance(data, dict, f"Pack {pf.name} root is not a dict")
            except Exception as e:
                self.fail(f"Pack {pf.name} failed JSON parsing: {e}")

    def test_pack_02_index_manifest_integrity_and_sum(self):
        """Verify index.json manifests exactly 34 deities and 99 works with matching sum."""
        index_path = PACKS_DIR / "index.json"
        with open(index_path, "r", encoding="utf-8") as f:
            idx = json.load(f)

        self.assertEqual(idx.get("totalDeities"), 34, "index.json totalDeities mismatch")
        self.assertEqual(idx.get("totalWorks"), 99, "index.json totalWorks mismatch")

        packs_list = idx.get("packs", [])
        self.assertEqual(len(packs_list), 34, "index.json packs array length mismatch")
        sum_works = sum(p.get("workCount", 0) for p in packs_list)
        self.assertEqual(sum_works, 99, f"Sum of deity workCount ({sum_works}) does not equal 99")

    def test_pack_03_deity_pack_file_parity_with_works_csv(self):
        """Verify that every work in works.csv exists in its corresponding deity JSON pack."""
        works_by_deity = {}
        for w in self.works_rows:
            d_id = w["deityId"]
            works_by_deity.setdefault(d_id, []).append(w["slug"])

        for d_id, slugs in works_by_deity.items():
            pack_path = PACKS_DIR / f"{d_id}.json"
            self.assertTrue(pack_path.exists(), f"Missing deity pack file: {pack_path.name}")
            with open(pack_path, "r", encoding="utf-8") as f:
                pack_data = json.load(f)

            pack_slugs = [item["slug"] for item in pack_data.get("works", [])]
            self.assertEqual(
                sorted(slugs), sorted(pack_slugs),
                f"Deity pack {d_id}.json works do not match works.csv for deity {d_id}"
            )

    # ==========================================================================
    # DIMENSION 7: Adversarial Payload Fuzzing & Public Domain Verification
    # ==========================================================================
    def test_adv_01_no_raw_html_entities_in_text(self):
        """Stress-test for unescaped HTML entities in titles and verse texts."""
        for w in self.works_rows:
            stanzas = json.loads(w["stanzas"])
            for idx, s in enumerate(stanzas):
                for key in ["text", "textDeva", "iast"]:
                    val = s.get(key, "")
                    matches = HTML_ENTITY_REGEX.findall(val)
                    self.assertEqual(
                        matches, [],
                        f"Work {w['slug']} stanza {idx+1} {key} contains raw HTML entities: {matches}"
                    )

    def test_adv_02_public_domain_compliance_in_rights_register(self):
        """Verify licence is strictly 'public_domain' and authorDeathYear <= 1965 or 'pre-1965'."""
        for r in self.rights_rows:
            slug = r["workSlug"]
            self.assertEqual(
                r["licence"], "public_domain",
                f"Work {slug} has non-public-domain licence '{r['licence']}'"
            )
            death_year = r["authorDeathYear"]
            if death_year == "pre-1965":
                pass
            else:
                try:
                    dy_int = int(death_year)
                    self.assertLessEqual(
                        dy_int, 1965,
                        f"Work {slug} authorDeathYear {dy_int} exceeds 1965 public domain threshold"
                    )
                except ValueError:
                    self.fail(f"Work {slug} has invalid authorDeathYear: '{death_year}'")

            source_url = r["sourceUrl"]
            self.assertTrue(
                source_url.startswith("http://") or source_url.startswith("https://"),
                f"Work {slug} has invalid sourceUrl: '{source_url}'"
            )
            self.assertTrue(bool(r["checkedBy"].strip()), f"Work {slug} missing checkedBy")
            self.assertTrue(bool(r["proofLink"].strip()), f"Work {slug} missing proofLink")


def main():
    print("=" * 80)
    print("BHAKTI VANI: ADVERSARIAL STRESS TEST HARNESS (Milestone 5)")
    print("=" * 80)
    suite = unittest.defaultTestLoader.loadTestsFromTestCase(AdversarialStressTest)
    runner = unittest.TextTestRunner(verbosity=2, stream=sys.stdout)
    result = runner.run(suite)
    print("=" * 80)
    print(f"ADVERSARIAL TESTS RUN: {result.testsRun}")
    print(f"SUCCESSFUL: {result.testsRun - len(result.failures) - len(result.errors)}")
    print(f"FAILURES: {len(result.failures)}")
    print(f"ERRORS: {len(result.errors)}")
    print("=" * 80)
    if result.wasSuccessful():
        print("VERDICT: EMPIRICALLY ROBUST - ALL ADVERSARIAL STRESS TESTS PASSED CLEANLY")
        return 0
    else:
        print("VERDICT: DEFECTS DETECTED - ADVERSARIAL TESTS FAILED")
        return 1


if __name__ == "__main__":
    sys.exit(main())

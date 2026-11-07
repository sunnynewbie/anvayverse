# E2E Test Infra: Classical Devotional Texts Pipeline

## Test Philosophy
- Opaque-box, requirement-driven, independently derived from ORIGINAL_REQUEST.md.
- Methodology: Category-Partition + Boundary Value Analysis + Pairwise Interactions + Real-World End-to-End Workload Testing.

## Feature Inventory
| # | Feature | Source (requirement) | Tier 1 | Tier 2 | Tier 3 |
|---|---------|---------------------|:------:|:------:|:------:|
| 1 | Single Devotional Category (`stotra`) | ORIGINAL_REQUEST §R1 | 5 | 5 | ✓ |
| 2 | Multi-Deity Span (6 deities) | ORIGINAL_REQUEST §R1 | 5 | 5 | ✓ |
| 3 | Public Domain Rationale in `rightsRegister.csv` | ORIGINAL_REQUEST §R2 | 5 | 5 | ✓ |
| 4 | Clean Stanzas & Matching IAST | ORIGINAL_REQUEST §R3 | 5 | 5 | ✓ |
| 5 | Registries Integrity (`works.csv` & `rightsRegister.csv`) | ORIGINAL_REQUEST §R4 | 5 | 5 | ✓ |
| 6 | Offline JSON Export Packs | ORIGINAL_REQUEST §R4 | 5 | 5 | ✓ |
| 7 | MongoDB Atlas Sync (`works` & `works_v2`) | ORIGINAL_REQUEST §R4 | 5 | 5 | ✓ |
| 8 | Validation Suites & Zero Regressions | ORIGINAL_REQUEST Verification | 5 | 5 | ✓ |

## Test Architecture
- Test Runner: Python runner using `scrapper/venv/Scripts/python.exe`
- Test Location: `tests/e2e/test_classical_devotional_pipeline.py`
- Pass/Fail Semantics: Exit code 0, 100% assertions pass across all 4 Tiers.

## Real-World Application Scenarios (Tier 4)
| # | Scenario | Features Exercised | Complexity |
|---|----------|--------------------|------------|
| 1 | End-to-End Query via Live V2 API | F1, F2, F4, F7 | High |
| 2 | Full Localization Audit on Updated Registries | F1, F2, F4, F5 | High |
| 3 | Offline Export Packs Reload & Integrity Verification | F5, F6 | Medium |
| 4 | Zero Duplicate & Collection Parity Verification | F7 | Medium |
| 5 | Full Repository Pytest Regression Check | F8 | High |

## Coverage Thresholds
- Tier 1: ≥5 per feature
- Tier 2: ≥5 per feature (boundary and corner cases)
- Tier 3: Pairwise coverage of major feature interactions
- Tier 4: ≥5 realistic application scenarios

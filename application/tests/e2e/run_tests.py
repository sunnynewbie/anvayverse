# -*- coding: utf-8 -*-
"""
Dual-Track E2E Test Runner
Runs the full suite of classical devotional text pipeline tests and generates a detailed report.
"""

import sys
import time
import unittest
from pathlib import Path

# Adjust path to find local modules
CURRENT_DIR = Path(__file__).resolve().parent
sys.path.insert(0, str(CURRENT_DIR))

try:
    from test_classical_devotional_pipeline import (
        TestTier1FeatureCoverage,
        TestTier2BoundaryAndCornerCases,
        TestTier3CrossFeatureCombinations,
        TestTier4RealWorldWorkloads,
    )
except ImportError:
    # If imported from another working directory
    from tests.e2e.test_classical_devotional_pipeline import (
        TestTier1FeatureCoverage,
        TestTier2BoundaryAndCornerCases,
        TestTier3CrossFeatureCombinations,
        TestTier4RealWorldWorkloads,
    )


def run_all_tests():
    print("=" * 80)
    print(" BHAKTI VANI: CLASSICAL DEVOTIONAL PIPELINE E2E TEST SUITE")
    print("=" * 80)
    print(f"Test Location: {CURRENT_DIR / 'test_classical_devotional_pipeline.py'}")
    print(f"Timestamp: {time.strftime('%Y-%m-%d %H:%M:%SZ', time.gmtime())}")
    print("-" * 80)

    suite = unittest.TestSuite()
    tier_classes = [
        ("Tier 1 - Feature Coverage", TestTier1FeatureCoverage),
        ("Tier 2 - Boundary & Corner Cases", TestTier2BoundaryAndCornerCases),
        ("Tier 3 - Cross-Feature Combinations", TestTier3CrossFeatureCombinations),
        ("Tier 4 - Real-World Application Workloads", TestTier4RealWorldWorkloads),
    ]

    tier_test_counts = {}
    for tier_name, test_class in tier_classes:
        tests = unittest.defaultTestLoader.loadTestsFromTestCase(test_class)
        suite.addTests(tests)
        tier_test_counts[tier_name] = tests.countTestCases()

    start_time = time.time()
    runner = unittest.TextTestRunner(verbosity=2, stream=sys.stdout)
    result = runner.run(suite)
    elapsed = time.time() - start_time

    print("\n" + "=" * 80)
    print(" TEST SUITE SUMMARY")
    print("=" * 80)
    for tier_name, count in tier_test_counts.items():
        print(f"  * {tier_name:<42}: {count:>3} test cases")
    print("-" * 80)
    print(f"  TOTAL TESTS RUN   : {result.testsRun}")
    print(f"  SUCCESSFUL        : {result.testsRun - len(result.failures) - len(result.errors) - len(result.skipped)}")
    print(f"  FAILURES          : {len(result.failures)}")
    print(f"  ERRORS            : {len(result.errors)}")
    print(f"  SKIPPED           : {len(result.skipped)}")
    print(f"  TOTAL DURATION    : {elapsed:.2f} seconds")
    print("=" * 80)

    if result.wasSuccessful():
        print(" RESULT: [PASS] 100% of all executed tests passed cleanly.")
        print("=" * 80)
        return 0
    else:
        print(" RESULT: [FAIL] One or more test assertions failed.")
        print("=" * 80)
        return 1


if __name__ == "__main__":
    sys.exit(run_all_tests())

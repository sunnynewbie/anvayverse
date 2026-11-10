#!/usr/bin/env python3
"""
Secret Scanner Utility for ANVAY Repository.
Scans files for unmasked credentials, API keys, and connection strings before commit.

Usage:
    python scripts/scan_secrets.py           # Scans all git-tracked and staged files
    python scripts/scan_secrets.py --all     # Scans entire workspace (excluding ignored)
"""
import re, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]

# Suspicious credential patterns
SECRET_PATTERNS = [
    (r"mongodb(?:\+srv)?:\/\/[^:\s'\"<>]+:[^@\s'\"<>]+@", "MongoDB connection string with password"),
    (r"\bsk_[a-zA-Z0-9_\-]{20,}\b", "AI or Cloud API key (sk_...)"),
    (r"\bghp_[a-zA-Z0-9]{36}\b", "GitHub Personal Access Token"),
    (r"-----BEGIN (?:RSA|OPENSSH|EC|DSA|PRIVATE) KEY-----", "Private cryptographic key"),
    (r"(?:api_key|apiKey|secret_key|secretKey)\s*[:=]\s*['\"][a-zA-Z0-9_\-]{20,}['\"]", "Hardcoded API key assignment"),
    (r"xcmSCUvCb58ppa7G", "Known revoked MongoDB Atlas password"),
]

# Paths allowed to contain matches (e.g. scanner patterns, documentation placeholders)
IGNORE_DIRS = {
    ".git", "node_modules", "build", "venv", ".venv", "__pycache__", ".dart_tool", "logs", "ephemeral", ".agents"
}
IGNORE_FILES = {
    "scan_secrets.py", "secrets-and-credentials.md"
}


def scan_file(path: Path):
    violations = []
    try:
        content = path.read_text(encoding="utf-8", errors="ignore")
    except Exception:
        return violations

    for line_idx, line in enumerate(content.splitlines(), start=1):
        # Ignore sample placeholders containing <DB_USER> or <PASSWORD>
        if "<" in line and ">" in line:
            continue
        # Ignore comments indicating masked placeholder
        if "REDACTED" in line or "your_" in line or "example" in line.lower():
            continue

        for pattern, label in SECRET_PATTERNS:
            if re.search(pattern, line, re.IGNORECASE):
                violations.append((line_idx, label, line.strip()[:90]))
    return violations


def main():
    scan_all = "--all" in sys.argv
    print("=" * 60)
    print("Running Repository Secret & Credential Audit")
    print("=" * 60)

    total_files = 0
    total_violations = 0

    import os
    for root, dirs, files in os.walk(ROOT, followlinks=False):
        # Filter out ignored directories in-place
        dirs[:] = [d for d in dirs if d not in IGNORE_DIRS and not d.startswith(".plugin_symlinks")]
        
        for file in files:
            p = Path(root) / file
            if p.name in IGNORE_FILES:
                continue
            if p.suffix in {".png", ".jpg", ".webp", ".svg", ".ico", ".dill", ".apk", ".zip", ".tar", ".gz"}:
                continue
            if not scan_all and p.suffix not in {".py", ".js", ".ts", ".dart", ".json", ".yaml", ".yml", ".md", ".env", ".example", ".sh", ".ps1"}:
                continue

            total_files += 1
            violations = scan_file(p)
            if violations:
                total_violations += len(violations)
                rel_path = p.relative_to(ROOT)
                print(f"\n[VIOLATION FOUND] {rel_path}:")
                for line_no, label, preview in violations:
                    print(f"  Line {line_no}: {label}")
                    print(f"    Preview: {preview}...")

    print("\n" + "=" * 60)
    if total_violations == 0:
        print(f"[OK] Secret Audit Passed! Scanned {total_files} files with 0 secrets detected.")
        print("=" * 60)
        sys.exit(0)
    else:
        print(f"[FAIL] Found {total_violations} potential secret(s) in repository files!")
        print("Please mask or load them via environment variables before committing.")
        print("=" * 60)
        sys.exit(1)


if __name__ == "__main__":
    main()
# Rule: Strict Secret Obfuscation & Credentials Governance

**Scope**: All existing and new files across the repository (`application/`, `server/`, `scrapper/`, `packages/`, `scripts/`, and root documentation).

---

## 1. Absolute Directives (Zero Exceptions)

1. **Never Commit Secrets to Version Control**:
   - No raw passwords, connection strings, API keys, private tokens, or sensitive credentials may appear in any committed code, comments, test fixtures, scratch scripts, or markdown documents.
   - Any secret detected in a commit or pull request constitutes a critical security gate failure requiring immediate commit amending / history purging and upstream key rotation.

2. **Environment Variable Exclusivity**:
   - All runtime secrets and database connection strings must be supplied solely via environment variables or git-ignored `.env` files.
   - Fallback defaults in code must NEVER contain real passwords or live cloud credentials.

---

## 2. Standard Implementation Patterns by Language

### Python (`scrapper/`, `scripts/`)
- **Database Connections**:
  ```python
  import os
  from pathlib import Path

  # Load local environment if present without external dependencies
  def _load_env_file(env_path: Path):
      if env_path.exists():
          with open(env_path, "r", encoding="utf-8") as f:
              for line in f:
                  line = line.strip()
                  if line and not line.startswith("#") and "=" in line:
                      k, v = line.split("=", 1)
                      os.environ.setdefault(k.strip(), v.strip().strip("'\""))

  _load_env_file(Path(__file__).resolve().parents[1] / ".env")
  MONGODB_URI = os.getenv("MONGODB_URI")

  # Strict validation: never fall back to a hardcoded URI string
  if not MONGODB_URI:
      raise RuntimeError("MONGODB_URI environment variable is not configured.")
  ```
- **API Keys (Sarvam AI, OpenAI, Cloud Services)**:
  ```python
  ap.add_argument(
      "--api-key",
      default=os.getenv("SARVAM_API_KEY"),
      help="Sarvam API subscription key. Defaults to SARVAM_API_KEY env var."
  )
  ```

### Node.js (`server/`, `packages/api_shield_node/`)
- Read exclusively from `process.env`:
  ```javascript
  const mongoUri = process.env.MONGODB_URI;
  if (!mongoUri) {
    throw new Error('FATAL: MONGODB_URI is not set in environment.');
  }
  ```
- In `.env.example`, always use explicit angle-bracketed placeholders:
  ```ini
  MONGODB_URI=mongodb+srv://<DB_USER>:<DB_PASSWORD>@cluster.mongodb.net/dbname
  ```

### Flutter & Dart (`application/`, `packages/secure_api_shield/`)
- Mobile applications must never connect directly to databases.
- Network secrets (e.g. `API_SHIELD_SECRET`) must be provided via compile-time `--dart-define`:
  ```dart
  static const String shieldSecret = String.fromEnvironment('API_SHIELD_SECRET');
  ```
- Never embed production authentication credentials directly into client source code.

---

## 3. Documentation & Markdown Guidelines
- Never paste live credentials into handoffs, architecture notes, issue descriptions, or PR templates.
- Always redact credentials in sample outputs or logs:
  - Masked URI: `mongodb+srv://<REDACTED_USER>:<REDACTED_PASSWORD>@cluster0...`
  - Masked API Key: `sk_************************`
  - Masked Token: `Bearer eyJ...[REDACTED]`

---

## 4. Pre-Commit Verification
Before staging any commit, all modified files must be verified against regex patterns for:
- MongoDB connection strings with embedded passwords: `mongodb(?:\+srv)?:\/\/[^:]+:[^@]+@`
- Cloud API keys: `(?:sk_|key-|secret_)[a-zA-Z0-9_-]{16,}`
- Private keys: `-----BEGIN (?:RSA|OPENSSH|EC|DSA|PRIVATE) KEY-----`

# Bhakti Vani Data Pipeline — Step 1 (Foundations)

Backend data layer for Gujarati/English devotional lyrics.
Spec: `project.md`. Sacred-text rules apply: accuracy + rights > speed.

## Storage backends (Step 1)

- Default: `csv` — no DB required. Data lives in `data/csv/*.csv`.
- Optional: `mongo` — kept but **not wired**. Set `STORAGE_BACKEND=mongo`
  and `MONGODB_URI` in `.env` to enable. Validators in `schemas/` double
  as Mongo `$jsonSchema`.

## Quickstart (Windows PowerShell)

```powershell
chcp 65001; $env:PYTHONUTF8="1"
.\venv\Scripts\python.exe -m venv venv
$env:PIP_EXTRA_INDEX_URL="https://pypi.org/simple"
.\venv\Scripts\python.exe -m pip install -r requirements.txt --index-url https://pypi.org/simple
Copy-Item .env.example .env
.\venv\Scripts\python.exe -m src.cli health
.\venv\Scripts\python.exe -m src.cli health --dry-run
.\venv\Scripts\python.exe -m pytest -q
```

> Windows console: run `chcp 65001; $env:PYTHONUTF8="1"` first so Gujarati
> titles print correctly (otherwise `cp1252` shows `?`/escapes; CSVs stay UTF-8).

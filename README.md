# ANVAY Story World (અન્વય કથા વિશ્વ)

**ANVAY Story World** is a cross-platform Indian storytelling platform delivering illustrated, public-domain classics from **Panchatantra**, **Jataka Tales**, **Vikram & Betaal**, and **Hitopadesha** in **Gujarati, Hindi, and English**.

- **Repository:** [github.com/sunnynewbie/anvayverse](https://github.com/sunnynewbie/anvayverse)
- **Web Portal & API:** Express.js + Vercel (`public/` & `server/`)
- **Mobile App:** Flutter Clean Architecture + BLoC (`application/`)

---

## Story Worlds Catalog

| World | Collection | Highlights |
| :--- | :--- | :--- |
| **Panchatantra** | Classical fables & Lok Katha | 13+ stories with 16:9 paper-cutout scenes |
| **Jataka Tales** | Pali Buddhist Bodhisattva tales | 20 stories based on E. B. Cowell (1895) |
| **Vikram & Betaal** | Kathasaritsagara riddle tales | 26 stories with riddles & verdicts |
| **Hitopadesha** | Acharya Narayana's Niti-Katha | 16 stories across 48 unified 16:9 scenes |

---

## Architecture

- **`/application`** — Flutter app (`KathaHomePage`, `KathaExplorePage`, `KathaSearchPage`, `KathaBookmarksPage`, `KathaReaderPage`, `LanguageSettingsPage`) with 5-tab navigation and offline SWR caching.
- **`/server`** — Express.js API exposing `/api/katha/*`, `/api/share/:slug`, `/r/:slug`, `/api/languages`, `/api/events`, `/download`, and `/api/health`.
- **`/public`** — ANVAY Story World web portal (`index.html`, `css/story-world.css`, `js/story-world.js`), 16:9 scene assets, and Multi-APK downloads (`legacy.html` preserved for v1 archive).
- **`/scripts` & `/scrapper`** — Dataset builders, MongoDB Atlas seeders, and `scan_secrets.py` credential audit.

---

## Local Verification

```powershell
# Secret & credential audit
python scripts/scan_secrets.py

# Backend syntax & route check
node -c server/src/server.js

# Flutter static analysis & tests
flutter analyze application
```

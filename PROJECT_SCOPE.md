# Project Scope & Overview: ANVAY (અન્વય)

---

## 1. Executive Summary & Vision

**ANVAY (અન્વય)** is a devotional digital platform dedicated to preserving, structuring, and delivering authentic Indian devotional literature (Bhajans, Aartis, Stotras, Chalisas, Thaals, Mantras, etc.). 

While existing lyrics platforms often suffer from poor text quality, aggressive advertising, and copyright uncertainties, **ANVAY** is designed as a **sacred-text-first platform** prioritizing:
* **Accuracy and Authenticity** over sheer volume.
* **Rigorous Copyright and Provenance Gates** (only verified public-domain or openly licensed works).
* **Bilingual/Multi-script Accessibility** (native Gujarati script alongside standardized Gujlish transliteration, and multi-language support).
* **Modern, Distraction-Free User Experience** on mobile devices.

---

## 2. Business Objectives & Core Problems Solved

### Core Problems
1. **Scattered & Corrupted Texts:** Devotional lyrics across the web are often riddled with typos, informal edits, and missing stanzas.
2. **Language & Script Barriers:** Younger generations and diaspora users often understand and speak Gujarati/Hindi but cannot easily read the native script; they need high-quality phonetic transliteration (Gujlish) without losing script authenticity.
3. **Legal & Ethical Risks:** Many devotional apps scrape copyrighted contemporary commentaries or translations without attribution.
4. **Poor Offline Access:** Devotional singing and daily rituals (*Nitya Niyam*, temple visits, travel) require reliable offline reading without ad clutter.

### Business & User Goals
* Build a **canonical, verified repository** of classical and traditional devotional works.
* Provide an **intuitive cross-platform mobile application** (Flutter) optimized for readability, accessibility, and daily spiritual routines.
* Ensure a **secure, scalable backend and data pipeline** that verifies copyright and provenance before content is published.

---

## 3. Project Scope Breakdown

```
+--------------------------------------------------------------------------+
|                          ANVAY ECOSYSTEM                                 |
+------------------------------------+-------------------------------------+
| 1. DATA PIPELINE & GOVERNANCE      | 2. BACKEND & API SERVICES           |
| • Open-source & PD data crawlers   | • Express.js / Node.js API layer    |
| • Strict copyright & author gates  | • MongoDB & CSV dual-storage        |
| • Multi-level taxonomy engine      | • Swagger API documentation         |
| • Scholar human review workflow    | • End-to-end payload security       |
+------------------------------------+-------------------------------------+
| 3. SECURE INTEGRATION (SHIELD)     | 4. CLIENT EXPERIENCE (FLUTTER)      |
| • Custom client/server API shield  | • Distraction-free lyrics reader    |
| • Anti-tamper & request signing    | • Gujlish / Gujarati toggles        |
| • Rate-limiting & bot protection   | • Nitya Niyam & Daily Rituals       |
|                                    | • Offline-first library & packs     |
+------------------------------------+-------------------------------------+
```

### In-Scope (What the Project Covers)

#### A. Data Pipeline & Sacred Text Governance (`/scrapper`)
* **Source Registry & Controlled Ingestion:** Curated crawlers for public-domain works (author pre-1965 or 60+ year traditional public domain).
* **Taxonomy & Classification System:**
  * **Deity (દેવ):** Hierarchical mapping (e.g., Mataji → Ambaji, Khodiyar; Krishna → Dwarkadhish; Shiv, Hanuman, Ganesh, etc.).
  * **Occasion / Time (સમય-પ્રસંગ):** Time of day (Prabhat, Sandhya), Weekdays (Var), Tithi (Ekadashi, Punam), and Festivals (Navratri, Diwali, Shivratri).
  * **Form / Genre (પ્રકાર):** Aarti, Chalisa, Stotra, Bhajan, Prabhatiya, Garba, Thaal, etc.
* **Dual-Form Standardization:** Mandatory native script paired with standardized Gujlish transliteration.
* **Review & Audit Pipeline:** Multi-stage validation: `raw_sources` -> `candidate_works` -> `human review` -> `published works`.

#### B. Backend API & Storage Engine (`/server`)
* **RESTful Microservices:** Clean, modular API routes for Works, Deities, Forms, Occasions, Categories, and Packs.
* **Dual Storage Strategy:** Lightweight portable CSV file storage alongside scalable MongoDB for cloud deployments.
* **Interactive Documentation:** Integrated Swagger UI for testing and external integrations.

#### C. API Shield & Security Layer (`/packages`)
* **Secure API Shield:** Proprietary handshake and tamper-protection mechanism (`api_shield_node` and Dart `secure_api_shield`) ensuring client legitimacy and guarding backend endpoints from automated scrapers.

#### D. Mobile Application (`/application`)
* **Clean Architecture & Design System:** Built with Flutter using BLoC pattern, strictly aligned with Figma design specs.
* **Distraction-Free Reader:** Typography controls, night mode, high contrast, and smooth auto-scrolling for chanting and singing.
* **Nitya Niyam & Ritual Tracker:** Dedicated views for daily worship routines based on day, tithi, and time of day.
* **Offline-Ready:** Downloadable packs allowing complete offline usage during temple visits or travel.
* **Inclusive Accessibility:** Multi-language support (English, Gujarati, Hindi, Bengali, Marathi, Sanskrit, Tamil, Telugu) with full screen-reader semantic annotations.

---

### Out-of-Scope (What the Project Does NOT Do)

* ❌ **No Modern / Commercial Copyrighted Material:** The platform will **never** scrape commercial music sites, YouTube captions, or proprietary modern commentaries (e.g., ISKCON / Gita Press proprietary translations).
* ❌ **No AI-Hallucinated Bhavarth (Meanings):** The system strictly forbids automated generative AI creation of philosophical meanings or sacred stanzas; stanzas remain unaltered unless provided by human scholars.
* ❌ **No Monolithic Streaming Audio Platform:** Phase 1 focuses strictly on high-fidelity **lyrics, chanting texts, and metadata**. (Audio integration is confined to ambient loops or future companion media).
* ❌ **No Ad-Heavy Monetization:** Avoids disruptive banner ads or interstitial pop-ups that interfere with devotional use.

---

## 4. Key Stakeholders & Target Users

| Target Persona | Key Needs & Expectations | How ANVAY Delivers |
|---|---|---|
| **Daily Devotees (Elderly & Traditional Users)** | Large fonts, authentic Gujarati lyrics, predictable navigation, daily morning/evening prayers. | Distraction-free reader, Gujarati typography, Nitya Niyam shortcuts, high contrast UI. |
| **Youth & Global Diaspora** | Unable to read Gujarati fluently but want to sing along in prayers and family gatherings. | Phonetic Gujlish transliteration for every work, English UI, contextual explanations. |
| **Temple & Community Singers (Mandals)** | Fast lookup by Deity, Festival (Navratri, Janmashtami), and Genre (Garba, Thaal, Aarti); offline access. | Rapid search, facet filters (Deity + Occasion + Form), and offline content packs. |
| **Content Curators & Scholars** | Strict legal compliance, source citation, zero textual degradation. | Full audit history, provenance metadata, sign-off workflow. |

---

## 5. High-Level Project Roadmap & Milestones

```mermaid
flowchart LR
    M1["Phase 1: Foundations<br/>(Data Pipeline & Governance)"] --> M2["Phase 2: Backend & Security<br/>(API & Shield Protection)"]
    M2 --> M3["Phase 3: Mobile Experience<br/>(Flutter App & Offline Mode)"]
    M3 --> M4["Phase 4: Launch & Scale<br/>(Community Packs & Verification)"]
```

1. **Phase 1: Data Pipeline & Taxonomy (Completed/Stabilized)**
   * Canonical taxonomy definitions (Deities, Occasions, Forms).
   * Ingestion engine for public domain archives with schema validators.
2. **Phase 2: Cloud API & Platform Security (Current / Near-Completion)**
   * Node/Express REST endpoints deployed to cloud/Vercel.
   * `secure_api_shield` module to lock down API consumption.
3. **Phase 3: Mobile App Polish & Beta (In-Progress)**
   * Finalizing Flutter UI screens (Reader, Search, Nitya Niyam, Deities list).
   * Offline synchronization and language preferences.
4. **Phase 4: Curation Scaling & Community Rollout (Future)**
   * Scholar review dashboard for expanding the public-domain catalogue.
   * Curated offline festival packs (e.g., Navratri Garba Pack, Shravan Shiv Pack).

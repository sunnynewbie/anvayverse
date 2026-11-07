# Bhakti Vani API

Express REST API with full CRUD capabilities for Bhakti Vani devotional works, taxonomy, rights records, candidate works, and raw sources backed by MongoDB Atlas.

## Overview & Scrapper Alignment

The API is fully aligned with the latest schema and data changes from the scraper pipeline:
- **Works**: Full support for Sanskrit/Hindi/Gujarati/Awadhi (`language`), Devanagari & Gujarati (`script`), author credits (`authorName`), canonical URLs (`sourceUrl`), and sing-along stanza structures (`textDeva`, `iast`, `transliteratedBy`, `meaning`, `isRefrain`).
- **Deities (D00–D20)**: Full support for top-level deities (including newly added `D18` Kalabhairav, `D19` Ganga Mata, `D20` Annapurna Mata) and sub-deities (`parentId` hierarchy such as `D07-durga`, `D07-khodiyar`, etc.).
- **Forms**: 21 verified devotional forms (`aarti`, `chalisa`, `stotra`, `ashtak`, `stuti`, `kavach`, `bhajan`, etc.).
- **Occasions**: Support for occasion filtering across day of week (`var-*`), tithi (`tithi-*`), festivals (`tahevar-*`), and events (`prasang-*`).
- **CRUD Operations**: Complete Create, Read, Update, and Delete endpoints for Works, Deities, Forms, Occasions, Rights Register, Candidate Works, and Raw Sources.

---

## Authentication

All endpoints under `/api` (except `/api/health` and `/api/docs/*`) require **HTTP Basic Authentication**:

```http
Authorization: Basic <base64(username:password)>
```

Credentials are configured via `.env` (defaults to `API_USERNAME=bhakt`, `API_PASSWORD=vani123`).

---

## Interactive Documentation (Swagger UI)

Interactive OpenAPI 3.0 documentation is available at:
- **Swagger UI**: `http://localhost:6500/api/docs`
- **OpenAPI JSON Spec**: `http://localhost:6500/api/docs/swagger.json`

---

## Endpoints Summary

### Health (Public)
| Method | Endpoint | Description |
|---|---|---|
| `GET` | `/api/health` | Service health status and MongoDB connectivity |

### Works (`/api/works`)
| Method | Endpoint | Description |
|---|---|---|
| `GET` | `/api/works` | List published works (supports `deityId`, `formId`, `language`, `script`, `occasionIds`, `status`, `search`, `page`, `limit`) |
| `POST` | `/api/works` | Create a new work (requires `slug`, `title`, `deityId`, `formId`) |
| `GET` | `/api/works/:slug` | Get single work by slug |
| `PUT` / `PATCH` | `/api/works/:slug` | Update work fields (optional `incrementVersion=true`) |
| `DELETE` | `/api/works/:slug` | Delete work (optional `?cascade=true` to delete rights entry) |

### Deities (`/api/deities`)
| Method | Endpoint | Description |
|---|---|---|
| `GET` | `/api/deities` | List all deities (supports `?parentId=null` or `?parentId=D07`) |
| `POST` | `/api/deities` | Create deity (`id`, `gu`, `gujlish`, `parentId`) |
| `GET` | `/api/deities/:id` | Get deity by ID (e.g. `D01`, `D18`) |
| `PUT` | `/api/deities/:id` | Update deity name or hierarchy |
| `DELETE` | `/api/deities/:id` | Delete deity by ID |

### Forms (`/api/forms`)
| Method | Endpoint | Description |
|---|---|---|
| `GET` | `/api/forms` | List all devotional forms |
| `POST` | `/api/forms` | Create a new form (`id`, `gu`, `gujlish`) |
| `GET` | `/api/forms/:id` | Get form by ID (e.g. `aarti`, `stotra`) |
| `PUT` | `/api/forms/:id` | Update form name |
| `DELETE` | `/api/forms/:id` | Delete form by ID |

### Occasions (`/api/occasions`)
| Method | Endpoint | Description |
|---|---|---|
| `GET` | `/api/occasions` | List occasions (supports `?group=Var`, `?group=Tahevar`) |
| `POST` | `/api/occasions` | Create occasion (`id`, `gu`, `gujlish`, `group`, `group_gu`) |
| `GET` | `/api/occasions/:id` | Get occasion by ID (e.g. `var-som`) |
| `PUT` | `/api/occasions/:id` | Update occasion fields |
| `DELETE` | `/api/occasions/:id` | Delete occasion by ID |

### Rights Register (`/api/rightsRegister`)
| Method | Endpoint | Description |
|---|---|---|
| `GET` | `/api/rightsRegister` | List rights records (supports `licence`, `page`, `limit`) |
| `POST` | `/api/rightsRegister` | Create a rights record for a work |
| `GET` | `/api/rightsRegister/:slug` | Get rights/proof record by work slug |
| `PUT` | `/api/rightsRegister/:slug` | Update rights record |
| `DELETE` | `/api/rightsRegister/:slug` | Delete rights record |

### Candidate Works (`/api/candidate_works`)
| Method | Endpoint | Description |
|---|---|---|
| `GET` | `/api/candidate_works` | List candidate works under evaluation |
| `POST` | `/api/candidate_works` | Create candidate work entry |
| `GET` | `/api/candidate_works/:slug` | Get candidate work by slug |
| `PUT` | `/api/candidate_works/:slug` | Update candidate work status/scores |
| `DELETE` | `/api/candidate_works/:slug` | Delete candidate work |

### Raw Sources & Relations (`/api/raw_sources`)
| Method | Endpoint | Description |
|---|---|---|
| `GET` | `/api/raw_sources` | List raw sources |
| `POST` | `/api/raw_sources` | Create raw source entry |
| `GET` | `/api/raw_sources/:id` | Get raw source by ID |
| `PUT` | `/api/raw_sources/:id` | Update raw source |
| `DELETE` | `/api/raw_sources/:id` | Delete raw source |
| `GET` | `/api/raw_sources/:id/deities` | Linked deities for a raw source |
| `GET` | `/api/raw_sources/:id/forms` | Linked forms for a raw source |
| `GET` | `/api/deities/:id/raw_sources` | Raw sources linked to a deity |
| `GET` | `/api/forms/:id/raw_sources` | Raw sources linked to a form |

### Content Versions (`/api/contentVersions`)
| Method | Endpoint | Description |
|---|---|---|
| `GET` | `/api/contentVersions` | List release versions |
| `GET` | `/api/contentVersions/latest` | Get latest release version |
| `POST` | `/api/contentVersions` | Create a new release version record |

---

## Running the API & Tests

```bash
# Run unit & integration test suite (mocks DB, verifies all CRUD endpoints)
npm test

# Run in-process verification (verifies Swagger, auth, public endpoints)
npm run verify

# Start development server on port 6500
npm start
```


# Bhakti Vani API — Flutter Integration Guide (Fetch-Only)

This guide documents how the Bhakti Vani Flutter mobile application connects to the Express REST API to **fetch and display data**.

> **Architecture Principle:** The mobile application is **fetch-only (read-only)**. All content creation, scraping, validation, and curation occur in the backend pipeline. The Flutter app only queries the API to browse, search, and download devotional works, taxonomy, lyrics, and metadata for online and offline use.

---

## 1. Authentication

All endpoints under `/api` (except `/api/health` and `/api/docs/*`) require **HTTP Basic Auth**:

```http
Authorization: Basic <base64(username:password)>
```

Credentials are configured on the API server:
- `API_USERNAME=bhakt`
- `API_PASSWORD=vani123`

```dart
// Generate header in Dart:
final credentials = utf8.encode('$username:$password');
final basicAuthHeader = 'Basic ${base64Encode(credentials)}';
```

> **Security Note:** In production, store credentials securely using `flutter_secure_storage` or fetch short-lived tokens. Always use HTTPS for non-local builds.

---

## 2. Base URL Configuration

| Target | Base URL |
|---|---|
| Android Emulator | `http://10.0.2.2:6500` |
| iOS Simulator / macOS | `http://localhost:6500` |
| Physical Device (LAN) | `http://<DEV-MACHINE-IP>:6500` |
| Production Server | `https://api.bhaktivani.com` |

---

## 3. Available Fetch Endpoints

All responses are formatted in JSON with UTF-8 encoding (supporting Gujarati script `gu` and Devanagari `deva`).

| Method | Endpoint | Auth | Description |
|---|---|---|---|
| `GET` | `/api/health` | No | Service status and database connectivity |
| `GET` | `/api/docs/swagger.json` | No | OpenAPI 3.0.3 specification JSON |
| `GET` | `/api/works` | Yes | Paginated list of works (supports filtering by `deityId`, `formId`, `language`, `script`, `occasionIds`, `status`, `search`, `page`, `limit`) |
| `GET` | `/api/works/:slug` | Yes | Complete work details with full stanzas and lyrics |
| `GET` | `/api/deities` | Yes | List of all deities (supports `parentId` query for hierarchy) |
| `GET` | `/api/deities/:id` | Yes | Single deity details (e.g. `D01`, `D18`) |
| `GET` | `/api/forms` | Yes | List of all 21 devotional forms (`aarti`, `chalisa`, `stotra`, etc.) |
| `GET` | `/api/forms/:id` | Yes | Single form details |
| `GET` | `/api/occasions` | Yes | List of occasions (supports `group` filter e.g. `Var`, `Tahevar`) |
| `GET` | `/api/occasions/:id` | Yes | Single occasion details |
| `GET` | `/api/rightsRegister/:slug` | Yes | Copyright / public domain proof for a specific work |
| `GET` | `/api/contentVersions` | Yes | List of released content pack versions |
| `GET` | `/api/contentVersions/latest`| Yes | Latest released content version |
| `GET` | `/api/deities/:id/raw_sources` | Yes | Raw scraped sources linked to a deity (paginated) |
| `GET` | `/api/forms/:id/raw_sources` | Yes | Raw scraped sources linked to a form (paginated) |
| `GET` | `/api/raw_sources/:id/deities` | Yes | Deities linked to a raw source |
| `GET` | `/api/raw_sources/:id/forms` | Yes | Forms linked to a raw source |
| `GET` | `/api/media_assets` | Yes | List extracted Figma media assets (filter by `category`, `categoryId`, `screenContext`) |
| `GET` | `/api/media_assets/:id` | Yes | Single media asset details with asset path and dimensions |

---

## 4. Dart Response Models (Fetch / Read-Only)

### `ApiError`
```dart
class ApiError implements Exception {
  final String error;
  final int? statusCode;

  ApiError({required this.error, this.statusCode});

  factory ApiError.fromJson(Map<String, dynamic>? json, [int? status]) => ApiError(
        error: json?['error'] as String? ?? 'An unexpected error occurred',
        statusCode: status,
      );

  @override
  String toString() => 'ApiError($statusCode): $error';
}
```

### `Label` (Dual Gujarati & Gujlish Title)
```dart
class Label {
  final String gu;
  final String gujlish;

  const Label({this.gu = '', this.gujlish = ''});

  factory Label.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const Label();
    return Label(
      gu: json['gu'] as String? ?? '',
      gujlish: json['gujlish'] as String? ?? '',
    );
  }
}
```

### `WorkStanza` (Verse Lyrics & Sing-Along Transliteration)
```dart
class WorkStanza {
  final int order;
  final Label label;
  final String text; // Gujarati script lyrics
  final String? textDeva; // Devanagari script lyrics
  final String script; // 'gu' or 'deva'
  final String? transliteratedBy;
  final String? iast; // Romanized sing-along transliteration
  final String? meaning; // Gujarati / English meaning
  final bool isRefrain;

  const WorkStanza({
    required this.order,
    required this.label,
    required this.text,
    this.textDeva,
    this.script = 'gu',
    this.transliteratedBy,
    this.iast,
    this.meaning,
    this.isRefrain = false,
  });

  factory WorkStanza.fromJson(Map<String, dynamic> json) => WorkStanza(
        order: json['order'] as int? ?? 1,
        label: Label.fromJson(json['label'] as Map<String, dynamic>?),
        text: json['text'] as String? ?? '',
        textDeva: json['textDeva'] as String?,
        script: json['script'] as String? ?? 'gu',
        transliteratedBy: json['transliteratedBy'] as String?,
        iast: json['iast'] as String?,
        meaning: json['meaning']?.toString(),
        isRefrain: json['isRefrain'] as bool? ?? false,
      );
}
```

### `Work` (Canonical Devotional Work)
```dart
class Work {
  final String slug;
  final Label title;
  final String deityId;
  final Label? deity;
  final String formId;
  final Label? form;
  final List<String> occasionIds;
  final String? authorId;
  final String? authorName;
  final String language; // 'gu', 'sa', 'hi', 'awadhi'
  final String script; // 'gu', 'deva'
  final int? durationMin;
  final String status;
  final String? sourceUrl;
  final String licence;
  final int version;
  final String? thumbnailUrl;
  final String? coverImageUrl;
  final String? offeringImageUrl;
  final List<WorkStanza> stanzas;
  final String? createdAt;
  final String? updatedAt;

  const Work({
    required this.slug,
    required this.title,
    required this.deityId,
    this.deity,
    required this.formId,
    this.form,
    this.occasionIds = const [],
    this.authorId,
    this.authorName,
    this.language = 'gu',
    this.script = 'gu',
    this.durationMin,
    this.status = 'public_domain',
    this.sourceUrl,
    this.licence = 'public_domain',
    this.version = 1,
    this.thumbnailUrl,
    this.coverImageUrl,
    this.offeringImageUrl,
    this.stanzas = const [],
    this.createdAt,
    this.updatedAt,
  });

  factory Work.fromJson(Map<String, dynamic> json) => Work(
        slug: json['slug'] as String? ?? '',
        title: Label.fromJson(json['title'] as Map<String, dynamic>?),
        deityId: json['deityId'] as String? ?? '',
        deity: json['deity'] != null ? Label.fromJson(json['deity'] as Map<String, dynamic>?) : null,
        formId: json['formId'] as String? ?? '',
        form: json['form'] != null ? Label.fromJson(json['form'] as Map<String, dynamic>?) : null,
        occasionIds: (json['occasionIds'] as List<dynamic>?)?.map((e) => e as String).toList() ?? [],
        authorId: json['authorId'] as String?,
        authorName: json['authorName'] as String?,
        language: json['language'] as String? ?? 'gu',
        script: json['script'] as String? ?? 'gu',
        durationMin: json['durationMin'] as int?,
        status: json['status'] as String? ?? 'public_domain',
        sourceUrl: json['sourceUrl'] as String?,
        licence: json['licence'] as String? ?? 'public_domain',
        version: json['version'] as int? ?? 1,
        thumbnailUrl: json['thumbnailUrl'] as String?,
        coverImageUrl: json['coverImageUrl'] as String?,
        offeringImageUrl: json['offeringImageUrl'] as String?,
        stanzas: (json['stanzas'] as List<dynamic>?)
                ?.map((e) => WorkStanza.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
        createdAt: json['createdAt'] as String?,
        updatedAt: json['updatedAt'] as String?,
      );
}
```

### `TaxonomyItem` (Deity, Form, Occasion)
```dart
class TaxonomyItem {
  final String id;
  final String? parentId;
  final String gu;
  final String gujlish;
  final Label name;
  final String? group;
  final String? groupGu;
  final String? imageUrl;
  final String? avatarUrl;
  final String? mediaAssetId;

  const TaxonomyItem({
    required this.id,
    this.parentId,
    required this.gu,
    required this.gujlish,
    required this.name,
    this.group,
    this.groupGu,
    this.imageUrl,
    this.avatarUrl,
    this.mediaAssetId,
  });

  factory TaxonomyItem.fromJson(Map<String, dynamic> json) {
    final gu = json['gu'] as String? ?? (json['name']?['gu'] as String? ?? '');
    final gujlish = json['gujlish'] as String? ?? (json['name']?['gujlish'] as String? ?? '');
    return TaxonomyItem(
      id: json['id'] as String? ?? '',
      parentId: json['parentId'] as String?,
      gu: gu,
      gujlish: gujlish,
      name: Label(gu: gu, gujlish: gujlish),
      group: json['group'] as String?,
      groupGu: json['group_gu'] as String?,
      imageUrl: json['imageUrl'] as String?,
      avatarUrl: json['avatarUrl'] as String?,
      mediaAssetId: json['mediaAssetId'] as String?,
    );
  }
}
```

### `PaginatedResponse<T>`
```dart
class PaginatedResponse<T> {
  final List<T> items;
  final int page;
  final int limit;
  final int total;
  final int totalPages;

  const PaginatedResponse({
    required this.items,
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPages,
  });
}
```

### `Rights` & `ContentVersion`
```dart
class Rights {
  final String workSlug;
  final String authorName;
  final String licence;
  final String? proofLink;
  final String? sourceUrl;

  const Rights({
    required this.workSlug,
    this.authorName = 'Traditional',
    this.licence = 'public_domain',
    this.proofLink,
    this.sourceUrl,
  });

  factory Rights.fromJson(Map<String, dynamic> json) => Rights(
        workSlug: json['workSlug'] as String? ?? json['slug'] as String? ?? '',
        authorName: json['authorName'] as String? ?? 'Traditional',
        licence: json['licence'] as String? ?? 'public_domain',
        proofLink: json['proofLink'] as String?,
        sourceUrl: json['sourceUrl'] as String?,
      );
}

class ContentVersion {
  final int version;
  final String? releasedAt;
  final String? notes;

  const ContentVersion({
    required this.version,
    this.releasedAt,
    this.notes,
  });

  factory ContentVersion.fromJson(Map<String, dynamic> json) => ContentVersion(
        version: json['version'] as int? ?? 1,
        releasedAt: json['releasedAt'] as String?,
        notes: json['notes'] as String?,
      );
}

class MediaAsset {
  final String id;
  final Label? title;
  final String category; // 'deity', 'deity_avatar', 'hero', 'work', 'reader', 'branding'
  final String categoryId;
  final String? subCategory;
  final String? screenContext;
  final String figmaNodeId;
  final String imageRef;
  final String fileName;
  final String assetPath;
  final int? width;
  final int? height;
  final String format;
  final List<String> tags;

  const MediaAsset({
    required this.id,
    this.title,
    required this.category,
    required this.categoryId,
    this.subCategory,
    this.screenContext,
    required this.figmaNodeId,
    required this.imageRef,
    required this.fileName,
    required this.assetPath,
    this.width,
    this.height,
    this.format = 'png',
    this.tags = const [],
  });

  factory MediaAsset.fromJson(Map<String, dynamic> json) => MediaAsset(
        id: json['_id'] as String? ?? json['id'] as String? ?? '',
        title: json['title'] != null ? Label.fromJson(json['title'] as Map<String, dynamic>?) : null,
        category: json['category'] as String? ?? '',
        categoryId: json['categoryId'] as String? ?? '',
        subCategory: json['subCategory'] as String?,
        screenContext: json['screenContext'] as String?,
        figmaNodeId: json['figmaNodeId'] as String? ?? '',
        imageRef: json['imageRef'] as String? ?? '',
        fileName: json['fileName'] as String? ?? '',
        assetPath: json['assetPath'] as String? ?? '',
        width: (json['dimensions'] as Map<String, dynamic>?)?['width'] as int?,
        height: (json['dimensions'] as Map<String, dynamic>?)?['height'] as int?,
        format: json['format'] as String? ?? 'png',
        tags: (json['tags'] as List<dynamic>?)?.map((e) => e as String).toList() ?? [],
      );
}
```

---

## 5. Fetch-Only Bhakti Vani Client (Dart)

Add `http: ^1.1.0` to your `pubspec.yaml`:

```yaml
dependencies:
  flutter:
    sdk: flutter
  http: ^1.1.0
```

Implementation of `BhaktiVaniClient`:

```dart
import 'dart:convert';
import 'package:http/http.dart' as http;

import 'models/api_error.dart';
import 'models/content_version.dart';
import 'models/paginated_response.dart';
import 'models/rights.dart';
import 'models/taxonomy_item.dart';
import 'models/work.dart';

class BhaktiVaniClient {
  final String baseUrl;
  final String username;
  final String password;
  final http.Client _client;

  BhaktiVaniClient({
    required this.baseUrl,
    required this.username,
    required this.password,
    http.Client? client,
  }) : _client = client ?? http.Client();

  String get _basicAuthHeader {
    final credentials = utf8.encode('$username:$password');
    return 'Basic ${base64Encode(credentials)}';
  }

  Map<String, String> _headers() => {
        'Authorization': _basicAuthHeader,
        'Accept': 'application/json',
      };

  /// Internal GET helper that handles response decoding and status verification
  Future<T> _get<T>(String path, T Function(dynamic) fromJson, [Map<String, dynamic>? query]) async {
    final uri = Uri.parse('$baseUrl$path').replace(
      queryParameters: query?.map((k, v) => MapEntry(k, v.toString())),
    );

    final response = await _client.get(uri, headers: _headers());
    final statusCode = response.statusCode;

    if (statusCode >= 200 && statusCode < 300) {
      if (response.body.isEmpty) return fromJson({});
      final data = jsonDecode(response.body);
      return fromJson(data);
    }

    Map<String, dynamic>? errorBody;
    try {
      errorBody = jsonDecode(response.body) as Map<String, dynamic>?;
    } catch (_) {}
    throw ApiError.fromJson(errorBody, statusCode);
  }

  // ==========================================
  // Public Health Check
  // ==========================================

  Future<bool> isServiceHealthy() async {
    try {
      final uri = Uri.parse('$baseUrl/api/health');
      final res = await _client.get(uri, headers: {'Accept': 'application/json'});
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        return data['ok'] == true;
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  // ==========================================
  // Works Fetching
  // ==========================================

  /// Fetch paginated devotional works with optional filters.
  Future<PaginatedResponse<Work>> listWorks({
    String? deityId,
    String? formId,
    String? language,
    String? script,
    String? status,
    String? occasionIds,
    String? search,
    int page = 1,
    int limit = 20,
  }) async {
    final query = <String, dynamic>{
      'page': page,
      'limit': limit,
      if (deityId != null) 'deityId': deityId,
      if (formId != null) 'formId': formId,
      if (language != null) 'language': language,
      if (script != null) 'script': script,
      if (status != null) 'status': status,
      if (occasionIds != null) 'occasionIds': occasionIds,
      if (search != null) 'search': search,
    };

    return _get('/api/works', (data) {
      final list = (data['works'] as List<dynamic>?)
              ?.map((e) => Work.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [];
      return PaginatedResponse<Work>(
        items: list,
        page: data['page'] as int? ?? 1,
        limit: data['limit'] as int? ?? 20,
        total: data['total'] as int? ?? 0,
        totalPages: data['totalPages'] as int? ?? 0,
      );
    }, query);
  }

  /// Fetch full work details including all stanzas by slug.
  Future<Work> getWork(String slug) {
    return _get('/api/works/$slug', (data) => Work.fromJson(data as Map<String, dynamic>));
  }

  // ==========================================
  // Taxonomy Fetching
  // ==========================================

  /// Fetch all deities, optionally filtered by parent deity.
  Future<List<TaxonomyItem>> listDeities({String? parentId}) {
    return _get('/api/deities', (data) {
      return (data as List<dynamic>)
          .map((e) => TaxonomyItem.fromJson(e as Map<String, dynamic>))
          .toList();
    }, {
      if (parentId != null) 'parentId': parentId,
    });
  }

  /// Fetch single deity by ID (e.g. 'D01', 'D02', 'D18').
  Future<TaxonomyItem> getDeity(String id) {
    return _get('/api/deities/$id', (data) => TaxonomyItem.fromJson(data as Map<String, dynamic>));
  }

  /// Fetch all devotional forms ('aarti', 'chalisa', 'stotra', etc.).
  Future<List<TaxonomyItem>> listForms() {
    return _get('/api/forms', (data) {
      return (data as List<dynamic>)
          .map((e) => TaxonomyItem.fromJson(e as Map<String, dynamic>))
          .toList();
    });
  }

  /// Fetch all occasions, optionally filtered by group ('Var', 'Tahevar', etc.).
  Future<List<TaxonomyItem>> listOccasions({String? group}) {
    return _get('/api/occasions', (data) {
      return (data as List<dynamic>)
          .map((e) => TaxonomyItem.fromJson(e as Map<String, dynamic>))
          .toList();
    }, {
      if (group != null) 'group': group,
    });
  }

  // ==========================================
  // Rights / Licence Fetching
  // ==========================================

  /// Fetch copyright/public domain proof for a work.
  Future<Rights> getRights(String slug) {
    return _get('/api/rightsRegister/$slug', (data) => Rights.fromJson(data as Map<String, dynamic>));
  }

  // ==========================================
  // Content Version Check (for offline sync)
  // ==========================================

  /// Fetch the latest released content pack version.
  Future<ContentVersion> getLatestContentVersion() {
    return _get('/api/contentVersions/latest', (data) => ContentVersion.fromJson(data as Map<String, dynamic>));
  }

  /// Fetch history of content releases.
  Future<List<ContentVersion>> listContentVersions() {
    return _get('/api/contentVersions', (data) {
      return (data['versions'] as List<dynamic>?)
              ?.map((e) => ContentVersion.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [];
    });
  }

  // ==========================================
  // Media Assets Fetching
  // ==========================================

  /// Fetch media assets extracted from Figma with optional category/screen filter.
  Future<PaginatedResponse<MediaAsset>> listMediaAssets({
    String? category,
    String? categoryId,
    String? screenContext,
    String? tag,
    int page = 1,
    int limit = 50,
  }) {
    return _get('/api/media_assets', (data) {
      final list = (data['assets'] as List<dynamic>?)
              ?.map((e) => MediaAsset.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [];
      return PaginatedResponse<MediaAsset>(
        items: list,
        page: data['page'] as int? ?? 1,
        limit: data['limit'] as int? ?? 50,
        total: data['total'] as int? ?? 0,
        totalPages: data['totalPages'] as int? ?? 0,
      );
    }, {
      'page': page,
      'limit': limit,
      if (category != null) 'category': category,
      if (categoryId != null) 'categoryId': categoryId,
      if (screenContext != null) 'screenContext': screenContext,
      if (tag != null) 'tag': tag,
    });
  }

  /// Fetch single media asset by ID.
  Future<MediaAsset> getMediaAsset(String id) {
    return _get('/api/media_assets/$id', (data) => MediaAsset.fromJson(data as Map<String, dynamic>));
  }

  void dispose() => _client.close();
}
```

---

## 6. Flutter UI Usage Examples

### Example 1: Loading Deities Grid (Home Screen)
```dart
final client = BhaktiVaniClient(
  baseUrl: 'http://10.0.2.2:6500',
  username: 'bhakt',
  password: 'vani123',
);

// Fetch top-level deities with mapped Figma images
final deities = await client.listDeities(parentId: 'null');

for (final deity in deities) {
  print('${deity.id}: ${deity.name.gu} (${deity.name.gujlish})');
  if (deity.imageUrl != null) {
    print('  Image Asset: AssetImage("${deity.imageUrl}")');
  }
}
```

### Example 2: Filtering Works by Deity and Form
```dart
// Fetch all Chalisas for Lord Shiva (D02)
final response = await client.listWorks(
  deityId: 'D02',
  formId: 'chalisa',
  page: 1,
  limit: 20,
);

print('Found ${response.total} works:');
for (final work in response.items) {
  print('• ${work.title.gujlish} (${work.title.gu})');
}
```

### Example 3: Searching with Instant Auto-Complete
```dart
// Search across title and author
final searchResult = await client.listWorks(search: 'hanuman');

for (final item in searchResult.items) {
  print('${item.slug} — ${item.title.gujlish}');
}
```

### Example 4: Fetching Full Lyrics for the Sing-Along Reader
```dart
// Fetch complete stanzas with Gujarati and Romanized IAST lyrics + mapped artworks
final work = await client.getWork('shiv-tandav-stotram');

print('Title: ${work.title.gu}');
print('Author: ${work.authorName}');
print('Recital Duration: ~${work.durationMin} mins');
if (work.coverImageUrl != null) {
  print('Chanting Canvas Artwork: AssetImage("${work.coverImageUrl}")');
}
if (work.thumbnailUrl != null) {
  print('Catalog Thumbnail: AssetImage("${work.thumbnailUrl}")');
}

for (final stanza in work.stanzas) {
  print('\n[${stanza.label.gujlish}]');
  print('Gujarati: ${stanza.text}');
  if (stanza.iast != null) {
    print('Sing-along: ${stanza.iast}');
  }
}
```

### Example 5: Checking for New Content Packs (Sync)
```dart
final latest = await client.getLatestContentVersion();
final localInstalledVersion = 1;

if (latest.version > localInstalledVersion) {
  print('New content update available: v${latest.version} (${latest.notes})');
  // Trigger background fetch and local cache update
} else {
  print('App content is up-to-date.');
}
```

---

## 7. Error Handling Best Practices

```dart
try {
  final work = await client.getWork(requestedSlug);
  // Display work in Reader view
} on ApiError catch (e) {
  if (e.statusCode == 404) {
    // Show 'Bhajan not found' user message
  } else if (e.statusCode == 401) {
    // Re-authenticate or alert developer of invalid credentials
  } else if (e.statusCode == 503) {
    // Show 'Offline mode / Database unavailable' banner
  }
} catch (e) {
  // Handle network connectivity / socket drop
}
```

const swaggerJSDoc = require('swagger-jsdoc');

const options = {
  definition: {
    openapi: '3.0.3',
    info: {
      title: 'ANVAY API',
      version: '1.1.0',
      description: 'REST API with full CRUD capabilities for ANVAY devotional works, taxonomy, rights records, candidate works, and raw sources. Endpoints except /api/health and /api/docs require HTTP Basic Auth (Authorization: Basic <base64 username:password>).',
    },
    servers: [
      { url: 'http://localhost:6500', description: 'Local development server' },
    ],
    tags: [
      { name: 'KATHA', description: 'KATHA Epic Indian storytelling, universes, stories, segments, and content blocks' },
    ],
    components: {
      securitySchemes: {
        basicAuth: {
          type: 'http',
          scheme: 'basic',
          description: 'HTTP Basic Auth credentials. Configured via API_USERNAME and API_PASSWORD in .env.',
        },
      },
      schemas: {
        Label: {
          type: 'object',
          required: ['gu', 'gujlish'],
          properties: {
            gu: { type: 'string', description: 'Gujarati script label' },
            gujlish: { type: 'string', description: 'Gujlish (Gujarati in English letters) label' },
          },
        },
        TaxonomyItem: {
          type: 'object',
          required: ['id'],
          properties: {
            id: { type: 'string', description: 'Unique identifier (e.g. D01, D18, chalisa, var-som)' },
            parentId: { type: ['string', 'null'], description: 'Parent taxonomy id if hierarchical' },
            gu: { type: 'string', description: 'Gujarati name' },
            gujlish: { type: 'string', description: 'Gujlish name' },
            name: { $ref: '#/components/schemas/Label' },
            group: { type: ['string', 'null'], description: 'Occasion group name (e.g. Var, Tahevar)' },
            group_gu: { type: ['string', 'null'], description: 'Occasion group name in Gujarati' },
          },
        },
        WorkStanza: {
          type: 'object',
          required: ['order', 'text'],
          properties: {
            order: { type: 'integer', description: '1-based stanza sequence' },
            label: { $ref: '#/components/schemas/Label' },
            text: { type: 'string', description: 'Verse lyrics in Gujarati' },
            textDeva: { type: ['string', 'null'], description: 'Verse lyrics in Devanagari script' },
            script: { type: 'string', enum: ['gu', 'deva'], default: 'gu' },
            transliteratedBy: { type: ['string', 'null'] },
            iast: { type: ['string', 'null'], description: 'Romanized transliteration sing-along text' },
            meaning: { type: ['string', 'null'], description: 'Stanza meaning / explanation' },
            isRefrain: { type: 'boolean', default: false },
          },
        },
        Work: {
          type: 'object',
          required: ['slug', 'title', 'deityId', 'formId'],
          properties: {
            _id: { type: 'string' },
            slug: { type: 'string', description: 'Unique URL-friendly slug' },
            title: { $ref: '#/components/schemas/Label' },
            deityId: { type: 'string', description: 'Associated deity taxonomy ID (e.g. D01, D18)' },
            deity: { $ref: '#/components/schemas/Label' },
            formId: { type: 'string', description: 'Work form taxonomy ID (e.g. aarti, chalisa, stotra)' },
            form: { $ref: '#/components/schemas/Label' },
            occasionIds: { type: 'array', items: { type: 'string' } },
            authorId: { type: ['string', 'null'] },
            authorName: { type: ['string', 'null'], description: 'Author or composer credit (e.g. Tulsidas, Ravana)' },
            language: {
              type: 'string',
              enum: ['gu', 'hi', 'sa', 'mr', 'bn', 'ta', 'te', 'en', 'awadhi'],
              default: 'gu',
              description: 'Language of original composition (7 Indian languages + English)',
            },
            script: {
              type: 'string',
              enum: ['gu', 'deva', 'latn', 'beng', 'tamld', 'telu'],
              default: 'gu',
            },
            durationMin: { type: ['integer', 'null'], description: 'Estimated recital duration in minutes' },
            status: {
              type: 'string',
              enum: ['public_domain', 'permission_granted', 'own_content', 'licensed', 'pending', 'blocked'],
              default: 'public_domain',
            },
            sourceUrl: { type: ['string', 'null'], description: 'Canonical archive or source URL' },
            licence: { type: 'string', default: 'public_domain' },
            version: { type: 'integer', default: 1 },
            stanzas: { type: 'array', items: { $ref: '#/components/schemas/WorkStanza' } },
            createdAt: { type: 'string', format: 'date-time' },
            updatedAt: { type: 'string', format: 'date-time' },
          },
        },
        CreateWorkRequest: {
          type: 'object',
          required: ['slug', 'title', 'deityId', 'formId'],
          properties: {
            slug: { type: 'string', example: 'om-jai-shiv-omkara' },
            title: { $ref: '#/components/schemas/Label' },
            deityId: { type: 'string', example: 'D02' },
            deity: { $ref: '#/components/schemas/Label' },
            formId: { type: 'string', example: 'aarti' },
            form: { $ref: '#/components/schemas/Label' },
            occasionIds: { type: 'array', items: { type: 'string' }, example: ['var-som', 'tithi-pradosh'] },
            authorName: { type: 'string', example: 'Traditional' },
            language: { type: 'string', enum: ['gu', 'hi', 'sa', 'mr', 'bn', 'ta', 'te', 'en', 'awadhi'], default: 'gu' },
            script: { type: 'string', enum: ['gu', 'deva', 'latn', 'beng', 'tamld', 'telu'], default: 'gu' },
            durationMin: { type: 'integer', example: 5 },
            status: { type: 'string', enum: ['public_domain', 'permission_granted', 'own_content', 'licensed', 'pending', 'blocked'], default: 'public_domain' },
            sourceUrl: { type: 'string' },
            licence: { type: 'string', default: 'public_domain' },
            version: { type: 'integer', default: 1 },
            stanzas: { type: 'array', items: { $ref: '#/components/schemas/WorkStanza' } },
          },
        },
        UpdateWorkRequest: {
          type: 'object',
          properties: {
            title: { $ref: '#/components/schemas/Label' },
            deityId: { type: 'string' },
            deity: { $ref: '#/components/schemas/Label' },
            formId: { type: 'string' },
            form: { $ref: '#/components/schemas/Label' },
            occasionIds: { type: 'array', items: { type: 'string' } },
            authorName: { type: 'string' },
            language: { type: 'string', enum: ['gu', 'hi', 'sa', 'mr', 'bn', 'ta', 'te', 'en', 'awadhi'] },
            script: { type: 'string', enum: ['gu', 'deva', 'latn', 'beng', 'tamld', 'telu'] },
            durationMin: { type: 'integer' },
            status: { type: 'string' },
            sourceUrl: { type: 'string' },
            licence: { type: 'string' },
            version: { type: 'integer' },
            incrementVersion: { type: 'boolean', description: 'Increment version by 1' },
            stanzas: { type: 'array', items: { $ref: '#/components/schemas/WorkStanza' } },
          },
        },
        Rights: {
          type: 'object',
          required: ['workSlug'],
          properties: {
            workSlug: { type: 'string' },
            authorName: { type: 'string' },
            authorDeathYear: { type: ['string', 'integer', 'null'] },
            deathDateRaw: { type: ['string', 'null'] },
            deathYearNote: { type: ['string', 'null'] },
            licence: { type: 'string' },
            proofLink: { type: ['string', 'null'] },
            sourceUrl: { type: ['string', 'null'] },
            checkedBy: { type: ['string', 'null'] },
            checkedOn: { type: ['string', 'null'] },
            revisionId: { type: ['string', 'null'] },
          },
        },
        CreateRightsRequest: {
          type: 'object',
          required: ['workSlug'],
          properties: {
            workSlug: { type: 'string' },
            authorName: { type: 'string' },
            authorDeathYear: { type: 'string' },
            deathDateRaw: { type: 'string' },
            deathYearNote: { type: 'string' },
            licence: { type: 'string', default: 'public_domain' },
            proofLink: { type: 'string' },
            sourceUrl: { type: 'string' },
            checkedBy: { type: 'string' },
            revisionId: { type: 'string' },
          },
        },
        CandidateWork: {
          type: 'object',
          required: ['slug'],
          properties: {
            slug: { type: 'string' },
            title: { $ref: '#/components/schemas/Label' },
            deityId: { type: 'string' },
            formId: { type: 'string' },
            status: { type: 'string' },
            gate: { type: 'string' },
            reasons: { type: 'array', items: { type: 'string' } },
            scores: { type: 'object' },
            needsLabelReview: { type: 'boolean' },
            stanzas: { type: 'array', items: { $ref: '#/components/schemas/WorkStanza' } },
          },
        },
        RawSource: {
          type: 'object',
          properties: {
            _id: { type: 'string' },
            url: { type: 'string' },
            title: { type: 'string' },
            title_gujlish: { type: 'string' },
            content: { type: 'string', description: 'Full verse text' },
            relation: { type: 'string', enum: ['deity', 'form', 'both', 'none'] },
            deityIds: { type: 'array', items: { type: 'string' } },
            formIds: { type: 'array', items: { type: 'string' } },
            licence: { type: 'string' },
            language: { type: 'string' },
            occasionIds: { type: 'array', items: { type: 'string' } },
            author: { type: 'string' },
            authorDeathYear: { type: ['integer', 'string', 'null'] },
            hash: { type: 'string' },
            sourceBatch: { type: 'string' },
            retrievedAt: { type: 'string' },
            revisionId: { type: ['string', 'null'] },
            sourceName: { type: 'string' },
          },
        },
        Version: {
          type: 'object',
          required: ['version'],
          properties: {
            version: { type: 'integer' },
            releasedAt: { type: 'string' },
            notes: { type: 'string' },
            changeList: { type: 'string' },
          },
        },
        Health: {
          type: 'object',
          required: ['ok', 'service', 'db'],
          properties: {
            ok: { type: 'boolean' },
            service: { type: 'string' },
            db: { type: 'string' },
          },
        },
        Error: {
          type: 'object',
          required: ['error'],
          properties: {
            error: { type: 'string' },
          },
        },
        Success: {
          type: 'object',
          required: ['message'],
          properties: {
            message: { type: 'string' },
          },
        },
        MediaAsset: {
          type: 'object',
          required: ['_id', 'category', 'categoryId', 'fileName', 'assetPath'],
          properties: {
            _id: { type: 'string', example: 'img_deity_d02_shiv_banner' },
            title: { $ref: '#/components/schemas/Label' },
            category: { type: 'string', enum: ['deity', 'deity_avatar', 'hero', 'work', 'reader', 'branding'] },
            categoryId: { type: 'string', example: 'D02' },
            subCategory: { type: ['string', 'null'] },
            screenContext: { type: 'string', example: 'deity_explorer' },
            figmaNodeId: { type: 'string', example: '7:49' },
            imageRef: { type: 'string' },
            fileName: { type: 'string', example: 'd02_shiv_banner.png' },
            assetPath: { type: 'string', example: 'assets/images/deities/d02_shiv_banner.png' },
            dimensions: {
              type: 'object',
              properties: {
                width: { type: 'integer' },
                height: { type: 'integer' },
              },
            },
            format: { type: 'string', default: 'png' },
            tags: { type: 'array', items: { type: 'string' } },
          },
        },
        ListMediaAssetsResponse: {
          type: 'object',
          required: ['assets', 'page', 'limit', 'total', 'totalPages'],
          properties: {
            assets: { type: 'array', items: { $ref: '#/components/schemas/MediaAsset' } },
            page: { type: 'integer' },
            limit: { type: 'integer' },
            total: { type: 'integer' },
            totalPages: { type: 'integer' },
          },
        },
        ListWorksResponse: {
          type: 'object',
          required: ['works', 'page', 'limit', 'total', 'totalPages'],
          properties: {
            works: { type: 'array', items: { $ref: '#/components/schemas/Work' } },
            page: { type: 'integer' },
            limit: { type: 'integer' },
            total: { type: 'integer' },
            totalPages: { type: 'integer' },
          },
        },
        ListRightsResponse: {
          type: 'object',
          required: ['rights', 'page', 'limit', 'total', 'totalPages'],
          properties: {
            rights: { type: 'array', items: { $ref: '#/components/schemas/Rights' } },
            page: { type: 'integer' },
            limit: { type: 'integer' },
            total: { type: 'integer' },
            totalPages: { type: 'integer' },
          },
        },
        ListCandidateWorksResponse: {
          type: 'object',
          required: ['candidateWorks', 'page', 'limit', 'total', 'totalPages'],
          properties: {
            candidateWorks: { type: 'array', items: { $ref: '#/components/schemas/CandidateWork' } },
            page: { type: 'integer' },
            limit: { type: 'integer' },
            total: { type: 'integer' },
            totalPages: { type: 'integer' },
          },
        },
        ListRawSourcesResponse: {
          type: 'object',
          required: ['sources', 'page', 'limit', 'total', 'totalPages'],
          properties: {
            sources: { type: 'array', items: { $ref: '#/components/schemas/RawSource' } },
            page: { type: 'integer' },
            limit: { type: 'integer' },
            total: { type: 'integer' },
            totalPages: { type: 'integer' },
          },
        },
        ListVersionsResponse: {
          type: 'object',
          properties: {
            versions: { type: 'array', items: { $ref: '#/components/schemas/Version' } },
          },
        },
        RawSourceDeitiesResponse: {
          type: 'object',
          properties: {
            deityIds: { type: 'array', items: { type: 'string' } },
            deities: { type: 'array', items: { $ref: '#/components/schemas/TaxonomyItem' } },
          },
        },
        RawSourceFormsResponse: {
          type: 'object',
          properties: {
            formIds: { type: 'array', items: { type: 'string' } },
            forms: { type: 'array', items: { $ref: '#/components/schemas/TaxonomyItem' } },
          },
        },
        KathaUniverse: {
          type: 'object',
          required: ['id', 'slug', 'titleEn', 'titleGu', 'titleHi', 'coverAssetUrl', 'displayOrder'],
          properties: {
            _id: { type: 'string', example: 'u-ancient-wisdom' },
            id: { type: 'string', example: 'u-ancient-wisdom' },
            slug: { type: 'string', example: 'ancient-wisdom' },
            titleEn: { type: 'string', example: 'Ancient Wisdom & Folklore' },
            titleGu: { type: 'string', example: 'પંચતંત્ર અને લોકકથાઓ' },
            titleHi: { type: 'string', example: 'पंचतंत्र एवं लोककथाएं' },
            shortDescriptionEn: { type: 'string' },
            shortDescriptionGu: { type: 'string' },
            shortDescriptionHi: { type: 'string' },
            longDescriptionEn: { type: ['string', 'null'] },
            longDescriptionGu: { type: ['string', 'null'] },
            longDescriptionHi: { type: ['string', 'null'] },
            coverAssetUrl: { type: 'string' },
            displayOrder: { type: 'integer', example: 1 },
            status: { type: 'string', enum: ['published', 'draft', 'archived'], default: 'published' },
            storiesCount: { type: 'integer', example: 13 },
          },
        },
        KathaStory: {
          type: 'object',
          required: ['id', 'universeId', 'slug', 'titleEn', 'titleGu', 'titleHi', 'coverAssetUrl', 'displayOrder'],
          properties: {
            _id: { type: 'string', example: 'story-panchatantra-the-monkey-and-the-crocodile' },
            id: { type: 'string', example: 'story-panchatantra-the-monkey-and-the-crocodile' },
            universeId: { type: 'string', example: 'u-ancient-wisdom' },
            slug: { type: 'string', example: 'the-monkey-and-the-crocodile' },
            canonicalStoryKey: { type: ['string', 'null'], example: 'katha.panchatantra.the_monkey_and_the_crocodile' },
            titleEn: { type: 'string' },
            titleGu: { type: 'string' },
            titleHi: { type: 'string' },
            title: { type: 'string', description: 'Resolved title when lang query param is supplied' },
            introductionEn: { type: 'string' },
            introductionGu: { type: 'string' },
            introductionHi: { type: 'string' },
            introduction: { type: 'string', description: 'Resolved introduction when lang query param is supplied' },
            retellingNoteEn: { type: 'string' },
            retellingNoteGu: { type: 'string' },
            retellingNoteHi: { type: 'string' },
            retellingNote: { type: 'string', description: 'Resolved retelling note when lang query param is supplied' },
            coverAssetUrl: { type: 'string' },
            displayOrder: { type: 'integer', example: 1 },
            totalSegments: { type: 'integer', default: 1 },
            status: { type: 'string', default: 'published' },
            contentVersion: { type: 'integer', default: 1 },
            sources: { type: 'array', items: { type: 'object' } },
            fidelityNotes: { type: 'object' },
          },
        },
        KathaSegmentMetadata: {
          type: 'object',
          required: ['id', 'storyId', 'canonicalSegmentKey', 'displayOrder'],
          properties: {
            _id: { type: 'string', example: 'segment-panchatantra-the_monkey_and_the_crocodile' },
            id: { type: 'string', example: 'segment-panchatantra-the_monkey_and_the_crocodile' },
            storyId: { type: 'string', example: 'story-panchatantra-the-monkey-and-the-crocodile' },
            canonicalSegmentKey: { type: 'string', example: 'katha.panchatantra.the_monkey_and_the_crocodile' },
            displayOrder: { type: 'integer', example: 1 },
            titleEn: { type: ['string', 'null'] },
            titleGu: { type: ['string', 'null'] },
            titleHi: { type: ['string', 'null'] },
            title: { type: ['string', 'null'], description: 'Resolved title when lang query param is provided' },
            status: { type: 'string', default: 'published' },
            sources: { type: 'array', items: { type: 'object' } },
            illustrationBriefs: { type: 'array', items: { type: 'object' } },
          },
        },
        KathaSegmentDetail: {
          type: 'object',
          required: ['id', 'storyId', 'canonicalSegmentKey', 'displayOrder'],
          properties: {
            _id: { type: 'string' },
            id: { type: 'string' },
            storyId: { type: 'string' },
            canonicalSegmentKey: { type: 'string' },
            displayOrder: { type: 'integer' },
            titleEn: { type: ['string', 'null'] },
            titleGu: { type: ['string', 'null'] },
            titleHi: { type: ['string', 'null'] },
            title: { type: ['string', 'null'] },
            status: { type: 'string' },
            lang: { type: 'string', description: 'Present when specific lang query param was requested' },
            blocks: {
              type: 'array',
              description: 'Single-language resolved content blocks (present when lang is provided)',
              items: { type: 'object' },
            },
            localizedBlocks: {
              type: 'object',
              description: 'Full multilingual map { en: [...], hi: [...], gu: [...] } (present when lang is omitted)',
              properties: {
                en: { type: 'array', items: { type: 'object' } },
                hi: { type: 'array', items: { type: 'object' } },
                gu: { type: 'array', items: { type: 'object' } },
              },
            },
            sources: { type: 'array', items: { type: 'object' } },
            illustrationBriefs: { type: 'array', items: { type: 'object' } },
          },
        },
        KathaFeedResponse: {
          type: 'object',
          properties: {
            featuredStories: { type: 'array', items: { $ref: '#/components/schemas/KathaStory' } },
            universes: { type: 'array', items: { $ref: '#/components/schemas/KathaUniverse' } },
          },
        },
        KathaSearchResponse: {
          type: 'object',
          properties: {
            query: { type: 'string' },
            total: { type: 'integer' },
            stories: { type: 'array', items: { $ref: '#/components/schemas/KathaStory' } },
            quotes: {
              type: 'array',
              items: {
                type: 'object',
                properties: {
                  storyId: { type: 'string' },
                  segmentId: { type: 'string' },
                  lang: { type: 'string' },
                  type: { type: 'string' },
                  text: { type: 'string' },
                  speaker: { type: ['string', 'null'] },
                },
              },
            },
          },
        },
      },
    },
    security: [
      { basicAuth: [] },
    ],
    paths: {
      '/api/health': {
        get: {
          summary: 'Health check (public)',
          description: 'Returns service and DB connectivity status. No authentication required.',
          security: [],
          responses: {
            '200': {
              description: 'Service health status',
              content: { 'application/json': { schema: { $ref: '#/components/schemas/Health' } } },
            },
          },
        },
      },
      '/api/works': {
        get: {
          summary: 'List published works',
          description: 'Paginated list of devotional works. Supports filtering by deity, form, language, script, occasion, status, and text search.',
          parameters: [
            { name: 'deityId', in: 'query', schema: { type: 'string' }, description: 'Filter by deity ID (e.g. D01, D02, D18)' },
            { name: 'formId', in: 'query', schema: { type: 'string' }, description: 'Filter by form ID (e.g. aarti, chalisa, stotra)' },
            { name: 'language', in: 'query', schema: { type: 'string', enum: ['gu', 'hi', 'sa', 'mr', 'bn', 'ta', 'te', 'en', 'awadhi'] } },
            { name: 'script', in: 'query', schema: { type: 'string', enum: ['gu', 'deva', 'latn', 'beng', 'tamld', 'telu'] } },
            { name: 'status', in: 'query', schema: { type: 'string', enum: ['public_domain', 'permission_granted', 'own_content', 'licensed', 'pending', 'blocked', 'all'] } },
            { name: 'occasionIds', in: 'query', schema: { type: 'string' }, description: 'Comma-separated occasion IDs (e.g. "var-som,tithi-pradosh")' },
            { name: 'search', in: 'query', schema: { type: 'string' }, description: 'Text search across title, slug, or author' },
            { name: 'page', in: 'query', schema: { type: 'integer', default: 1 } },
            { name: 'limit', in: 'query', schema: { type: 'integer', default: 20 } },
          ],
          responses: {
            '200': {
              description: 'Paginated list of works',
              content: { 'application/json': { schema: { $ref: '#/components/schemas/ListWorksResponse' } } },
            },
            '401': { description: 'Unauthorized', content: { 'application/json': { schema: { $ref: '#/components/schemas/Error' } } } },
            '503': { description: 'Database unavailable', content: { 'application/json': { schema: { $ref: '#/components/schemas/Error' } } } },
          },
        },
        post: {
          summary: 'Create a new devotional work',
          description: 'Inserts a new verified devotional work into the catalog. Requires slug, title (gu/gujlish), deityId, and formId.',
          requestBody: {
            required: true,
            content: { 'application/json': { schema: { $ref: '#/components/schemas/CreateWorkRequest' } } },
          },
          responses: {
            '201': {
              description: 'Work created successfully',
              content: { 'application/json': { schema: { $ref: '#/components/schemas/Work' } } },
            },
            '400': { description: 'Validation error', content: { 'application/json': { schema: { $ref: '#/components/schemas/Error' } } } },
            '409': { description: 'Work slug conflict', content: { 'application/json': { schema: { $ref: '#/components/schemas/Error' } } } },
            '503': { description: 'Database unavailable', content: { 'application/json': { schema: { $ref: '#/components/schemas/Error' } } } },
          },
        },
      },
      '/api/works/{slug}': {
        get: {
          summary: 'Get work by slug',
          parameters: [
            { name: 'slug', in: 'path', required: true, schema: { type: 'string' } },
          ],
          responses: {
            '200': {
              description: 'Work document',
              content: { 'application/json': { schema: { $ref: '#/components/schemas/Work' } } },
            },
            '404': { description: 'Work not found', content: { 'application/json': { schema: { $ref: '#/components/schemas/Error' } } } },
          },
        },
        put: {
          summary: 'Update work by slug',
          parameters: [
            { name: 'slug', in: 'path', required: true, schema: { type: 'string' } },
          ],
          requestBody: {
            required: true,
            content: { 'application/json': { schema: { $ref: '#/components/schemas/UpdateWorkRequest' } } },
          },
          responses: {
            '200': {
              description: 'Updated work document',
              content: { 'application/json': { schema: { $ref: '#/components/schemas/Work' } } },
            },
            '404': { description: 'Work not found', content: { 'application/json': { schema: { $ref: '#/components/schemas/Error' } } } },
          },
        },
        patch: {
          summary: 'Partially update work by slug',
          parameters: [
            { name: 'slug', in: 'path', required: true, schema: { type: 'string' } },
          ],
          requestBody: {
            required: true,
            content: { 'application/json': { schema: { $ref: '#/components/schemas/UpdateWorkRequest' } } },
          },
          responses: {
            '200': {
              description: 'Updated work document',
              content: { 'application/json': { schema: { $ref: '#/components/schemas/Work' } } },
            },
            '404': { description: 'Work not found', content: { 'application/json': { schema: { $ref: '#/components/schemas/Error' } } } },
          },
        },
        delete: {
          summary: 'Delete work by slug',
          parameters: [
            { name: 'slug', in: 'path', required: true, schema: { type: 'string' } },
            { name: 'cascade', in: 'query', schema: { type: 'boolean' }, description: 'Also delete rightsRegister entry if true' },
          ],
          responses: {
            '200': {
              description: 'Deletion confirmation',
              content: { 'application/json': { schema: { $ref: '#/components/schemas/Success' } } },
            },
            '404': { description: 'Work not found', content: { 'application/json': { schema: { $ref: '#/components/schemas/Error' } } } },
          },
        },
      },
      '/api/deities': {
        get: {
          summary: 'List deities',
          parameters: [
            { name: 'parentId', in: 'query', schema: { type: 'string' }, description: 'Filter by parent deity (e.g. null, D07)' },
          ],
          responses: {
            '200': {
              description: 'List of deities',
              content: { 'application/json': { schema: { type: 'array', items: { $ref: '#/components/schemas/TaxonomyItem' } } } },
            },
          },
        },
        post: {
          summary: 'Create a new deity',
          requestBody: {
            required: true,
            content: {
              'application/json': {
                schema: {
                  type: 'object',
                  required: ['id', 'gu', 'gujlish'],
                  properties: {
                    id: { type: 'string', example: 'D21' },
                    parentId: { type: 'string', example: 'D07' },
                    gu: { type: 'string', example: 'આશાપુરા માતા' },
                    gujlish: { type: 'string', example: 'Ashapura Mata' },
                  },
                },
              },
            },
          },
          responses: {
            '201': {
              description: 'Created deity',
              content: { 'application/json': { schema: { $ref: '#/components/schemas/TaxonomyItem' } } },
            },
            '409': { description: 'Deity ID already exists', content: { 'application/json': { schema: { $ref: '#/components/schemas/Error' } } } },
          },
        },
      },
      '/api/deities/{id}': {
        get: {
          summary: 'Get deity by ID',
          parameters: [{ name: 'id', in: 'path', required: true, schema: { type: 'string' } }],
          responses: {
            '200': { content: { 'application/json': { schema: { $ref: '#/components/schemas/TaxonomyItem' } } } },
            '404': { description: 'Deity not found', content: { 'application/json': { schema: { $ref: '#/components/schemas/Error' } } } },
          },
        },
        put: {
          summary: 'Update deity by ID',
          parameters: [{ name: 'id', in: 'path', required: true, schema: { type: 'string' } }],
          requestBody: {
            required: true,
            content: {
              'application/json': {
                schema: {
                  type: 'object',
                  properties: {
                    parentId: { type: 'string' },
                    gu: { type: 'string' },
                    gujlish: { type: 'string' },
                  },
                },
              },
            },
          },
          responses: {
            '200': { content: { 'application/json': { schema: { $ref: '#/components/schemas/TaxonomyItem' } } } },
            '404': { description: 'Deity not found', content: { 'application/json': { schema: { $ref: '#/components/schemas/Error' } } } },
          },
        },
        delete: {
          summary: 'Delete deity by ID',
          parameters: [{ name: 'id', in: 'path', required: true, schema: { type: 'string' } }],
          responses: {
            '200': { content: { 'application/json': { schema: { $ref: '#/components/schemas/Success' } } } },
            '404': { description: 'Deity not found', content: { 'application/json': { schema: { $ref: '#/components/schemas/Error' } } } },
          },
        },
      },
      '/api/forms': {
        get: {
          summary: 'List forms',
          responses: {
            '200': {
              description: 'List of work forms',
              content: { 'application/json': { schema: { type: 'array', items: { $ref: '#/components/schemas/TaxonomyItem' } } } },
            },
          },
        },
        post: {
          summary: 'Create a new form',
          requestBody: {
            required: true,
            content: {
              'application/json': {
                schema: {
                  type: 'object',
                  required: ['id', 'gu', 'gujlish'],
                  properties: {
                    id: { type: 'string', example: 'shloka' },
                    gu: { type: 'string', example: 'શ્લોક' },
                    gujlish: { type: 'string', example: 'Shloka' },
                  },
                },
              },
            },
          },
          responses: {
            '201': { content: { 'application/json': { schema: { $ref: '#/components/schemas/TaxonomyItem' } } } },
            '409': { description: 'Form ID already exists', content: { 'application/json': { schema: { $ref: '#/components/schemas/Error' } } } },
          },
        },
      },
      '/api/forms/{id}': {
        get: {
          summary: 'Get form by ID',
          parameters: [{ name: 'id', in: 'path', required: true, schema: { type: 'string' } }],
          responses: {
            '200': { content: { 'application/json': { schema: { $ref: '#/components/schemas/TaxonomyItem' } } } },
            '404': { description: 'Form not found', content: { 'application/json': { schema: { $ref: '#/components/schemas/Error' } } } },
          },
        },
        put: {
          summary: 'Update form by ID',
          parameters: [{ name: 'id', in: 'path', required: true, schema: { type: 'string' } }],
          requestBody: {
            required: true,
            content: {
              'application/json': {
                schema: {
                  type: 'object',
                  properties: {
                    gu: { type: 'string' },
                    gujlish: { type: 'string' },
                  },
                },
              },
            },
          },
          responses: {
            '200': { content: { 'application/json': { schema: { $ref: '#/components/schemas/TaxonomyItem' } } } },
            '404': { description: 'Form not found', content: { 'application/json': { schema: { $ref: '#/components/schemas/Error' } } } },
          },
        },
        delete: {
          summary: 'Delete form by ID',
          parameters: [{ name: 'id', in: 'path', required: true, schema: { type: 'string' } }],
          responses: {
            '200': { content: { 'application/json': { schema: { $ref: '#/components/schemas/Success' } } } },
            '404': { description: 'Form not found', content: { 'application/json': { schema: { $ref: '#/components/schemas/Error' } } } },
          },
        },
      },
      '/api/occasions': {
        get: {
          summary: 'List occasions',
          parameters: [
            { name: 'group', in: 'query', schema: { type: 'string' }, description: 'Filter by occasion group (e.g. Var, Tahevar, Tithi)' },
          ],
          responses: {
            '200': {
              description: 'List of occasions',
              content: { 'application/json': { schema: { type: 'array', items: { $ref: '#/components/schemas/TaxonomyItem' } } } },
            },
          },
        },
        post: {
          summary: 'Create a new occasion',
          requestBody: {
            required: true,
            content: {
              'application/json': {
                schema: {
                  type: 'object',
                  required: ['id', 'gu', 'gujlish'],
                  properties: {
                    id: { type: 'string', example: 'tahevar-holi' },
                    group: { type: 'string', example: 'Tahevar' },
                    group_gu: { type: 'string', example: 'તહેવાર' },
                    gu: { type: 'string', example: 'હોળી' },
                    gujlish: { type: 'string', example: 'Holi' },
                  },
                },
              },
            },
          },
          responses: {
            '201': { content: { 'application/json': { schema: { $ref: '#/components/schemas/TaxonomyItem' } } } },
            '409': { description: 'Occasion ID already exists', content: { 'application/json': { schema: { $ref: '#/components/schemas/Error' } } } },
          },
        },
      },
      '/api/occasions/{id}': {
        get: {
          summary: 'Get occasion by ID',
          parameters: [{ name: 'id', in: 'path', required: true, schema: { type: 'string' } }],
          responses: {
            '200': { content: { 'application/json': { schema: { $ref: '#/components/schemas/TaxonomyItem' } } } },
            '404': { description: 'Occasion not found', content: { 'application/json': { schema: { $ref: '#/components/schemas/Error' } } } },
          },
        },
        put: {
          summary: 'Update occasion by ID',
          parameters: [{ name: 'id', in: 'path', required: true, schema: { type: 'string' } }],
          requestBody: {
            required: true,
            content: {
              'application/json': {
                schema: {
                  type: 'object',
                  properties: {
                    group: { type: 'string' },
                    group_gu: { type: 'string' },
                    gu: { type: 'string' },
                    gujlish: { type: 'string' },
                  },
                },
              },
            },
          },
          responses: {
            '200': { content: { 'application/json': { schema: { $ref: '#/components/schemas/TaxonomyItem' } } } },
            '404': { description: 'Occasion not found', content: { 'application/json': { schema: { $ref: '#/components/schemas/Error' } } } },
          },
        },
        delete: {
          summary: 'Delete occasion by ID',
          parameters: [{ name: 'id', in: 'path', required: true, schema: { type: 'string' } }],
          responses: {
            '200': { content: { 'application/json': { schema: { $ref: '#/components/schemas/Success' } } } },
            '404': { description: 'Occasion not found', content: { 'application/json': { schema: { $ref: '#/components/schemas/Error' } } } },
          },
        },
      },
      '/api/rightsRegister': {
        get: {
          summary: 'List rights records',
          parameters: [
            { name: 'licence', in: 'query', schema: { type: 'string' } },
            { name: 'page', in: 'query', schema: { type: 'integer', default: 1 } },
            { name: 'limit', in: 'query', schema: { type: 'integer', default: 20 } },
          ],
          responses: {
            '200': { content: { 'application/json': { schema: { $ref: '#/components/schemas/ListRightsResponse' } } } },
          },
        },
        post: {
          summary: 'Create a rights record',
          requestBody: {
            required: true,
            content: { 'application/json': { schema: { $ref: '#/components/schemas/CreateRightsRequest' } } },
          },
          responses: {
            '201': { content: { 'application/json': { schema: { $ref: '#/components/schemas/Rights' } } } },
            '409': { description: 'Rights entry already exists for work slug', content: { 'application/json': { schema: { $ref: '#/components/schemas/Error' } } } },
          },
        },
      },
      '/api/rightsRegister/{slug}': {
        get: {
          summary: 'Get rights record by work slug',
          parameters: [{ name: 'slug', in: 'path', required: true, schema: { type: 'string' } }],
          responses: {
            '200': { content: { 'application/json': { schema: { $ref: '#/components/schemas/Rights' } } } },
            '404': { description: 'Rights record not found', content: { 'application/json': { schema: { $ref: '#/components/schemas/Error' } } } },
          },
        },
        put: {
          summary: 'Update rights record by work slug',
          parameters: [{ name: 'slug', in: 'path', required: true, schema: { type: 'string' } }],
          requestBody: {
            required: true,
            content: { 'application/json': { schema: { $ref: '#/components/schemas/CreateRightsRequest' } } },
          },
          responses: {
            '200': { content: { 'application/json': { schema: { $ref: '#/components/schemas/Rights' } } } },
            '404': { description: 'Rights record not found', content: { 'application/json': { schema: { $ref: '#/components/schemas/Error' } } } },
          },
        },
        delete: {
          summary: 'Delete rights record by work slug',
          parameters: [{ name: 'slug', in: 'path', required: true, schema: { type: 'string' } }],
          responses: {
            '200': { content: { 'application/json': { schema: { $ref: '#/components/schemas/Success' } } } },
            '404': { description: 'Rights record not found', content: { 'application/json': { schema: { $ref: '#/components/schemas/Error' } } } },
          },
        },
      },
      '/api/candidate_works': {
        get: {
          summary: 'List candidate works',
          parameters: [
            { name: 'gate', in: 'query', schema: { type: 'string' } },
            { name: 'deityId', in: 'query', schema: { type: 'string' } },
            { name: 'formId', in: 'query', schema: { type: 'string' } },
            { name: 'status', in: 'query', schema: { type: 'string' } },
            { name: 'page', in: 'query', schema: { type: 'integer', default: 1 } },
            { name: 'limit', in: 'query', schema: { type: 'integer', default: 20 } },
          ],
          responses: {
            '200': { content: { 'application/json': { schema: { $ref: '#/components/schemas/ListCandidateWorksResponse' } } } },
          },
        },
        post: {
          summary: 'Create a candidate work',
          requestBody: {
            required: true,
            content: { 'application/json': { schema: { $ref: '#/components/schemas/CandidateWork' } } },
          },
          responses: {
            '201': { content: { 'application/json': { schema: { $ref: '#/components/schemas/CandidateWork' } } } },
            '409': { description: 'Candidate work already exists', content: { 'application/json': { schema: { $ref: '#/components/schemas/Error' } } } },
          },
        },
      },
      '/api/candidate_works/{slug}': {
        get: {
          summary: 'Get candidate work by slug',
          parameters: [{ name: 'slug', in: 'path', required: true, schema: { type: 'string' } }],
          responses: {
            '200': { content: { 'application/json': { schema: { $ref: '#/components/schemas/CandidateWork' } } } },
            '404': { description: 'Candidate work not found', content: { 'application/json': { schema: { $ref: '#/components/schemas/Error' } } } },
          },
        },
        put: {
          summary: 'Update candidate work by slug',
          parameters: [{ name: 'slug', in: 'path', required: true, schema: { type: 'string' } }],
          requestBody: {
            required: true,
            content: { 'application/json': { schema: { $ref: '#/components/schemas/CandidateWork' } } },
          },
          responses: {
            '200': { content: { 'application/json': { schema: { $ref: '#/components/schemas/CandidateWork' } } } },
            '404': { description: 'Candidate work not found', content: { 'application/json': { schema: { $ref: '#/components/schemas/Error' } } } },
          },
        },
        delete: {
          summary: 'Delete candidate work by slug',
          parameters: [{ name: 'slug', in: 'path', required: true, schema: { type: 'string' } }],
          responses: {
            '200': { content: { 'application/json': { schema: { $ref: '#/components/schemas/Success' } } } },
            '404': { description: 'Candidate work not found', content: { 'application/json': { schema: { $ref: '#/components/schemas/Error' } } } },
          },
        },
      },
      '/api/raw_sources': {
        get: {
          summary: 'List raw scraped sources',
          parameters: [
            { name: 'deityId', in: 'query', schema: { type: 'string' } },
            { name: 'formId', in: 'query', schema: { type: 'string' } },
            { name: 'licence', in: 'query', schema: { type: 'string' } },
            { name: 'search', in: 'query', schema: { type: 'string' } },
            { name: 'page', in: 'query', schema: { type: 'integer', default: 1 } },
            { name: 'limit', in: 'query', schema: { type: 'integer', default: 20 } },
          ],
          responses: {
            '200': { content: { 'application/json': { schema: { $ref: '#/components/schemas/ListRawSourcesResponse' } } } },
          },
        },
        post: {
          summary: 'Create raw source document',
          requestBody: {
            required: true,
            content: { 'application/json': { schema: { $ref: '#/components/schemas/RawSource' } } },
          },
          responses: {
            '201': { content: { 'application/json': { schema: { $ref: '#/components/schemas/RawSource' } } } },
          },
        },
      },
      '/api/raw_sources/{id}': {
        get: {
          summary: 'Get raw source by ID',
          parameters: [{ name: 'id', in: 'path', required: true, schema: { type: 'string' } }],
          responses: {
            '200': { content: { 'application/json': { schema: { $ref: '#/components/schemas/RawSource' } } } },
            '404': { description: 'Raw source not found', content: { 'application/json': { schema: { $ref: '#/components/schemas/Error' } } } },
          },
        },
        put: {
          summary: 'Update raw source by ID',
          parameters: [{ name: 'id', in: 'path', required: true, schema: { type: 'string' } }],
          requestBody: {
            required: true,
            content: { 'application/json': { schema: { $ref: '#/components/schemas/RawSource' } } },
          },
          responses: {
            '200': { content: { 'application/json': { schema: { $ref: '#/components/schemas/RawSource' } } } },
            '404': { description: 'Raw source not found', content: { 'application/json': { schema: { $ref: '#/components/schemas/Error' } } } },
          },
        },
        delete: {
          summary: 'Delete raw source by ID',
          parameters: [{ name: 'id', in: 'path', required: true, schema: { type: 'string' } }],
          responses: {
            '200': { content: { 'application/json': { schema: { $ref: '#/components/schemas/Success' } } } },
            '404': { description: 'Raw source not found', content: { 'application/json': { schema: { $ref: '#/components/schemas/Error' } } } },
          },
        },
      },
      '/api/raw_sources/{id}/deities': {
        get: {
          summary: 'Deities linked to a raw source',
          parameters: [{ name: 'id', in: 'path', required: true, schema: { type: 'string' } }],
          responses: {
            '200': { content: { 'application/json': { schema: { $ref: '#/components/schemas/RawSourceDeitiesResponse' } } } },
          },
        },
      },
      '/api/raw_sources/{id}/forms': {
        get: {
          summary: 'Forms linked to a raw source',
          parameters: [{ name: 'id', in: 'path', required: true, schema: { type: 'string' } }],
          responses: {
            '200': { content: { 'application/json': { schema: { $ref: '#/components/schemas/RawSourceFormsResponse' } } } },
          },
        },
      },
      '/api/deities/{id}/raw_sources': {
        get: {
          summary: 'Raw sources linked to a deity',
          parameters: [
            { name: 'id', in: 'path', required: true, schema: { type: 'string' } },
            { name: 'page', in: 'query', schema: { type: 'integer', default: 1 } },
            { name: 'limit', in: 'query', schema: { type: 'integer', default: 20 } },
          ],
          responses: {
            '200': { content: { 'application/json': { schema: { $ref: '#/components/schemas/ListRawSourcesResponse' } } } },
          },
        },
      },
      '/api/forms/{id}/raw_sources': {
        get: {
          summary: 'Raw sources linked to a form',
          parameters: [
            { name: 'id', in: 'path', required: true, schema: { type: 'string' } },
            { name: 'page', in: 'query', schema: { type: 'integer', default: 1 } },
            { name: 'limit', in: 'query', schema: { type: 'integer', default: 20 } },
          ],
          responses: {
            '200': { content: { 'application/json': { schema: { $ref: '#/components/schemas/ListRawSourcesResponse' } } } },
          },
        },
      },
      '/api/contentVersions': {
        get: {
          summary: 'List content release versions',
          responses: {
            '200': { content: { 'application/json': { schema: { $ref: '#/components/schemas/ListVersionsResponse' } } } },
          },
        },
        post: {
          summary: 'Create a new content release version',
          requestBody: {
            required: true,
            content: {
              'application/json': {
                schema: {
                  type: 'object',
                  properties: {
                    version: { type: 'integer', example: 2 },
                    notes: { type: 'string', example: 'Added Stotras and Chalisas' },
                    changeList: { type: 'string' },
                  },
                },
              },
            },
          },
          responses: {
            '201': { content: { 'application/json': { schema: { $ref: '#/components/schemas/Version' } } } },
          },
        },
      },
      '/api/contentVersions/latest': {
        get: {
          summary: 'Get latest content release version',
          responses: {
            '200': { content: { 'application/json': { schema: { $ref: '#/components/schemas/Version' } } } },
            '404': { description: 'No content versions found', content: { 'application/json': { schema: { $ref: '#/components/schemas/Error' } } } },
          },
        },
      },
      '/api/media_assets': {
        get: {
          summary: 'List extracted media assets',
          description: 'Fetch media assets with optional filtering by category (deity, hero, work, reader, branding), categoryId, or screenContext.',
          parameters: [
            { name: 'category', in: 'query', schema: { type: 'string', enum: ['deity', 'deity_avatar', 'hero', 'work', 'reader', 'branding'] } },
            { name: 'categoryId', in: 'query', schema: { type: 'string' }, description: 'Target category or deity id (e.g. D01, D02, var-som)' },
            { name: 'screenContext', in: 'query', schema: { type: 'string' } },
            { name: 'tag', in: 'query', schema: { type: 'string' } },
            { name: 'page', in: 'query', schema: { type: 'integer', default: 1 } },
            { name: 'limit', in: 'query', schema: { type: 'integer', default: 50 } },
          ],
          responses: {
            '200': {
              description: 'Paginated media assets list',
              content: { 'application/json': { schema: { $ref: '#/components/schemas/ListMediaAssetsResponse' } } },
            },
          },
        },
      },
      '/api/media_assets/{id}': {
        get: {
          summary: 'Get media asset by ID',
          parameters: [{ name: 'id', in: 'path', required: true, schema: { type: 'string' } }],
          responses: {
            '200': { content: { 'application/json': { schema: { $ref: '#/components/schemas/MediaAsset' } } } },
            '404': { description: 'Media asset not found', content: { 'application/json': { schema: { $ref: '#/components/schemas/Error' } } } },
          },
        },
      },
      '/api/katha/universes': {
        get: {
          summary: 'List all universes',
          description: 'Lists all storytelling universes from katha_universes sorted by displayOrder.',
          tags: ['KATHA'],
          parameters: [
            { name: 'status', in: 'query', schema: { type: 'string', enum: ['published', 'draft', 'all'] }, description: 'Filter by publication status' },
            { name: 'page', in: 'query', schema: { type: 'integer', default: 1 }, description: 'Page number for pagination' },
            { name: 'limit', in: 'query', schema: { type: 'integer', default: 20 }, description: 'Number of universes per page (max 100)' },
          ],
          responses: {
            '200': {
              description: 'List of universes sorted by displayOrder',
              content: { 'application/json': { schema: { type: 'array', items: { $ref: '#/components/schemas/KathaUniverse' } } } },
            },
            '500': { description: 'Server error', content: { 'application/json': { schema: { $ref: '#/components/schemas/Error' } } } },
          },
        },
      },
      '/api/katha/universes/{id}': {
        get: {
          summary: 'Get single universe by ID or slug',
          description: 'Returns single universe by id (e.g. u-ancient-wisdom) or slug (e.g. ancient-wisdom).',
          tags: ['KATHA'],
          parameters: [
            { name: 'id', in: 'path', required: true, schema: { type: 'string' }, description: 'Universe ID or slug' },
          ],
          responses: {
            '200': {
              description: 'Universe details',
              content: { 'application/json': { schema: { $ref: '#/components/schemas/KathaUniverse' } } },
            },
            '404': { description: 'Universe not found', content: { 'application/json': { schema: { $ref: '#/components/schemas/Error' } } } },
            '500': { description: 'Server error', content: { 'application/json': { schema: { $ref: '#/components/schemas/Error' } } } },
          },
        },
      },
      '/api/katha/feed': {
        get: {
          summary: 'Get mobile home and explore feed',
          description: 'Returns featured stories and recent universes for the mobile home/explore screen.',
          tags: ['KATHA'],
          parameters: [
            { name: 'lang', in: 'query', schema: { type: 'string', enum: ['en', 'hi', 'gu'] }, description: 'Preferred language code' },
          ],
          responses: {
            '200': {
              description: 'Mobile home feed data',
              content: { 'application/json': { schema: { $ref: '#/components/schemas/KathaFeedResponse' } } },
            },
            '500': { description: 'Server error', content: { 'application/json': { schema: { $ref: '#/components/schemas/Error' } } } },
          },
        },
      },
      '/api/katha/search': {
        get: {
          summary: 'Search stories and moral quotes',
          description: 'Full-text search across story titles, introductions, and moral quotes with query param q.',
          tags: ['KATHA'],
          parameters: [
            { name: 'q', in: 'query', required: true, schema: { type: 'string' }, description: 'Search keyword' },
            { name: 'lang', in: 'query', schema: { type: 'string', enum: ['en', 'hi', 'gu'] }, description: 'Preferred language code' },
          ],
          responses: {
            '200': {
              description: 'Matched stories and quotes',
              content: { 'application/json': { schema: { $ref: '#/components/schemas/KathaSearchResponse' } } },
            },
            '500': { description: 'Server error', content: { 'application/json': { schema: { $ref: '#/components/schemas/Error' } } } },
          },
        },
      },
      '/api/katha/stories': {
        get: {
          summary: 'List stories with filtering',
          description: 'Returns stories from katha_stories filtered by universeId, lang (en, hi, gu), and status.',
          tags: ['KATHA'],
          parameters: [
            { name: 'universeId', in: 'query', schema: { type: 'string' }, description: 'Filter by universe ID (e.g. u-ancient-wisdom)' },
            { name: 'lang', in: 'query', schema: { type: 'string', enum: ['en', 'hi', 'gu'] }, description: 'Resolve title/intro for specified language' },
            { name: 'status', in: 'query', schema: { type: 'string', enum: ['published', 'draft', 'all'] }, description: 'Filter by status' },
            { name: 'page', in: 'query', schema: { type: 'integer', default: 1 }, description: 'Page number for pagination' },
            { name: 'limit', in: 'query', schema: { type: 'integer', default: 20 }, description: 'Number of stories per page (max 100)' },
          ],
          responses: {
            '200': {
              description: 'List of matching stories',
              content: { 'application/json': { schema: { type: 'array', items: { $ref: '#/components/schemas/KathaStory' } } } },
            },
            '500': { description: 'Server error', content: { 'application/json': { schema: { $ref: '#/components/schemas/Error' } } } },
          },
        },
      },
      '/api/katha/stories/{idOrSlug}': {
        get: {
          summary: 'Get detailed story by ID or slug',
          description: 'Detailed story information by story _id, id, or URL-friendly slug.',
          tags: ['KATHA'],
          parameters: [
            { name: 'idOrSlug', in: 'path', required: true, schema: { type: 'string' }, description: 'Story ID or slug' },
            { name: 'lang', in: 'query', schema: { type: 'string', enum: ['en', 'hi', 'gu'] }, description: 'Resolve title/intro for specified language' },
          ],
          responses: {
            '200': {
              description: 'Detailed story document',
              content: { 'application/json': { schema: { $ref: '#/components/schemas/KathaStory' } } },
            },
            '404': { description: 'Story not found', content: { 'application/json': { schema: { $ref: '#/components/schemas/Error' } } } },
            '500': { description: 'Server error', content: { 'application/json': { schema: { $ref: '#/components/schemas/Error' } } } },
          },
        },
      },
      '/api/katha/stories/{storyId}/segments': {
        get: {
          summary: 'List segment metadata for a story',
          description: 'Returns lightweight segment metadata (excluding heavy localized content blocks) for a story.',
          tags: ['KATHA'],
          parameters: [
            { name: 'storyId', in: 'path', required: true, schema: { type: 'string' }, description: 'Story ID or slug' },
            { name: 'lang', in: 'query', schema: { type: 'string', enum: ['en', 'hi', 'gu'] }, description: 'Preferred language code for segment titles' },
          ],
          responses: {
            '200': {
              description: 'List of segment metadata',
              content: { 'application/json': { schema: { type: 'array', items: { $ref: '#/components/schemas/KathaSegmentMetadata' } } } },
            },
            '500': { description: 'Server error', content: { 'application/json': { schema: { $ref: '#/components/schemas/Error' } } } },
          },
        },
      },
      '/api/katha/segments/{segmentId}': {
        get: {
          summary: 'Get segment content blocks by ID or canonical key',
          description: 'If lang is provided, resolves and returns single-language blocks: [...]. If omitted, returns multilingual localizedBlocks: { en, hi, gu }.',
          tags: ['KATHA'],
          parameters: [
            { name: 'segmentId', in: 'path', required: true, schema: { type: 'string' }, description: 'Segment ID or canonical segment key' },
            { name: 'lang', in: 'query', schema: { type: 'string', enum: ['en', 'hi', 'gu'] }, description: 'Single language code to resolve content blocks' },
          ],
          responses: {
            '200': {
              description: 'Segment document with content blocks',
              content: { 'application/json': { schema: { $ref: '#/components/schemas/KathaSegmentDetail' } } },
            },
            '404': { description: 'Segment not found', content: { 'application/json': { schema: { $ref: '#/components/schemas/Error' } } } },
            '500': { description: 'Server error', content: { 'application/json': { schema: { $ref: '#/components/schemas/Error' } } } },
          },
        },
      },
    },
  },
  apis: ['./src/swagger.js'],
};

const swaggerSpec = swaggerJSDoc(options);

module.exports = { swaggerSpec };

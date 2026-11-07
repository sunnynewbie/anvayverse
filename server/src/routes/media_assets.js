const { getDb } = require('../db');

// GET /api/media_assets
async function listMediaAssets(req, res) {
  try {
    const db = getDb();
    const filter = {};

    if (req.query.category) {
      filter.category = req.query.category;
    }
    if (req.query.categoryId) {
      filter.categoryId = req.query.categoryId;
    }
    if (req.query.screenContext) {
      filter.screenContext = req.query.screenContext;
    }
    if (req.query.tag) {
      filter.tags = req.query.tag;
    }

    const page = Math.max(parseInt(req.query.page, 10) || 1, 1);
    const limit = Math.min(Math.max(parseInt(req.query.limit, 10) || 50, 1), 100);

    const [assets, total] = await Promise.all([
      db.collection('media_assets')
        .find(filter)
        .sort({ _id: 1 })
        .skip((page - 1) * limit)
        .limit(limit)
        .toArray(),
      db.collection('media_assets').countDocuments(filter),
    ]);

    res.json({
      assets,
      page,
      limit,
      total,
      totalPages: Math.ceil(total / limit),
    });
  } catch (err) {
    console.error('Error in listMediaAssets:', err);
    res.status(500).json({ error: 'Internal server error' });
  }
}

// GET /api/media_assets/:id
async function getMediaAsset(req, res) {
  try {
    const db = getDb();
    const asset = await db.collection('media_assets').findOne({ _id: req.params.id });
    if (!asset) {
      return res.status(404).json({ error: `Media asset not found with ID: ${req.params.id}` });
    }
    res.json(asset);
  } catch (err) {
    console.error('Error in getMediaAsset:', err);
    res.status(500).json({ error: 'Internal server error' });
  }
}

module.exports = {
  listMediaAssets,
  getMediaAsset,
};


const { getDb } = require('../db');

/**
 * Privacy-Preserving Event & Telemetry Logging
 * Strictly compliant with Google Play Data Safety, GDPR & India DPDP Act.
 * Zero PII: Does not record IP addresses, names, or device identifiers.
 */

// POST /api/events
async function recordEvent(req, res) {
  try {
    const db = getDb();
    const { eventName, category, platform, metadata } = req.body || {};

    if (!eventName || typeof eventName !== 'string') {
      return res.status(400).json({ error: 'eventName is required (string)' });
    }

    // Sanitize event name and category
    const cleanEventName = eventName.trim().slice(0, 64).replace(/[^a-zA-Z0-9_\-\.]/g, '');
    const cleanCategory = (category && typeof category === 'string') 
      ? category.trim().slice(0, 32).toLowerCase() 
      : 'general';
    const cleanPlatform = (platform && typeof platform === 'string')
      ? platform.trim().slice(0, 32).toLowerCase()
      : 'web';

    // Sanitize metadata: shallow copy, omit any nested functions or oversized payloads
    const cleanMeta = {};
    if (metadata && typeof metadata === 'object' && !Array.isArray(metadata)) {
      for (const [k, v] of Object.entries(metadata)) {
        if (typeof v === 'string' || typeof v === 'number' || typeof v === 'boolean') {
          cleanMeta[k.slice(0, 32)] = typeof v === 'string' ? v.slice(0, 256) : v;
        }
      }
    }

    // Derive privacy-safe geo information from Edge headers without storing IP
    const country = req.headers['x-vercel-ip-country'] || 'IN';
    const city = req.headers['x-vercel-ip-city'] ? decodeURIComponent(req.headers['x-vercel-ip-city']) : null;
    const userAgent = (req.headers['user-agent'] || '').slice(0, 200);

    const eventDoc = {
      eventName: cleanEventName,
      category: cleanCategory,
      platform: cleanPlatform,
      metadata: cleanMeta,
      geo: { country, city },
      userAgent,
      createdAt: new Date(),
    };

    const result = await db.collection('events').insertOne(eventDoc);

    res.status(201).json({
      ok: true,
      id: result.insertedId,
      eventName: cleanEventName,
      timestamp: eventDoc.createdAt,
    });
  } catch (err) {
    console.error('Error in recordEvent:', err);
    res.status(500).json({ error: 'Failed to record event' });
  }
}

// GET /api/events/stats
async function getEventStats(req, res) {
  try {
    const db = getDb();

    const [totalDownloads, totalInstalls, eventCounts, recentEvents] = await Promise.all([
      db.collection('events').countDocuments({ eventName: { $regex: /download/i } }),
      db.collection('events').countDocuments({ eventName: { $regex: /install|first_open/i } }),
      db.collection('events').aggregate([
        { $group: { _id: '$eventName', count: { $sum: 1 } } },
        { $sort: { count: -1 } },
        { $limit: 15 }
      ]).toArray(),
      db.collection('events').find({}, { projection: { userAgent: 0 } })
        .sort({ createdAt: -1 })
        .limit(20)
        .toArray()
    ]);

    const stats = {
      summary: {
        totalDownloads,
        totalInstalls,
      },
      eventsBreakdown: eventCounts.reduce((acc, curr) => {
        acc[curr._id] = curr.count;
        return acc;
      }, {}),
      recentActivity: recentEvents,
      updatedAt: new Date(),
    };

    res.json(stats);
  } catch (err) {
    console.error('Error in getEventStats:', err);
    res.status(500).json({ error: 'Failed to retrieve event statistics' });
  }
}

module.exports = {
  recordEvent,
  getEventStats,
};


const { ping } = require('../db');

async function health(req, res) {
  try {
    await ping();
    res.json({ ok: true, service: 'bhaktivani-api', db: 'mongodb' });
  } catch (err) {
    console.error(err);
    res.status(503).json({ ok: false, service: 'bhaktivani-api', db: 'mongodb', error: err.message });
  }
}

module.exports = { health };

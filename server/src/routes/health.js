const { ping } = require('../db');

async function health(req, res) {
  try {
    await ping();
    res.json({ ok: true, service: 'anvay-api', db: 'mongodb' });
  } catch (err) {
    console.error(err);
    res.status(503).json({ ok: false, service: 'anvay-api', db: 'mongodb', error: err.message });
  }
}

module.exports = { health };

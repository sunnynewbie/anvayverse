const helmet = require('helmet');
const cors = require('cors');
const mongoSanitize = require('express-mongo-sanitize');

// Security middleware bundle
function applySecurity(app) {
  // Set security HTTP headers
  app.use(helmet());

  // Enable CORS (allow all origins by default, can be restricted via env)
  const allowedOrigin = process.env.CORS_ORIGIN || '*';
  app.use(cors({ origin: allowedOrigin, credentials: true }));

  // Prevent HTTP Parameter Pollution attacks (Helmet already helps)
  // Parse JSON bodies with size limit (adjust as needed)
  app.use(require('express').json({ limit: '2mb' }));

  // Sanitize data to prevent NoSQL injection
  app.use(mongoSanitize({ replaceWith: '_' }));
}

module.exports = { applySecurity };

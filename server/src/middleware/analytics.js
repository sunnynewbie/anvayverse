const { v4: uuidv4 } = require('uuid');
const winston = require('winston');
const expressWinston = require('express-winston');

// Create a logger that writes JSON lines to logs/api-audit.log
const logger = winston.createLogger({
  level: 'info',
  format: winston.format.json(),
  transports: [
    new winston.transports.File({ filename: 'logs/api-audit.log' })
  ],
});

function analyticsMiddleware(app) {
  // Attach a request ID to every incoming request
  app.use((req, res, next) => {
    req.id = uuidv4();
    next();
  });

  // Log request/response details using express-winston
  app.use(
    expressWinston.logger({
      winstonInstance: logger,
      meta: true,
      // Include request ID, IP, method, URL, user-agent, response time
      msg: (req, res) => {
        return `requestId=${req.id} ${req.ip} ${req.method} ${req.originalUrl} ${res.statusCode} ${req.headers['user-agent'] || '-'} ${res.getHeader('X-Response-Time') || '-'}ms`;
      },
      expressFormat: false,
      colorize: false,
      ignoreRoute: function (req) {
        // Skip health check and swagger docs from heavy logging if desired
        return req.path.startsWith('/api/health') || req.path.startsWith('/api/docs');
      },
    })
  );

  // Add a response time header for later use
  app.use((req, res, next) => {
    const start = Date.now();
    res.on('finish', () => {
      const diff = Date.now() - start;
      res.setHeader('X-Response-Time', diff);
    });
    next();
  });
}

module.exports = { analyticsMiddleware };

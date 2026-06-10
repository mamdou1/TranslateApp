/**
 * Middleware Rate Limiting — protection contre les abus
 */
const rateLimit = require("express-rate-limit");
const logger = require("../config/logger");

module.exports = rateLimit({
  windowMs: parseInt(process.env.RATE_LIMIT_WINDOW_MS) || 60_000,
  max: parseInt(process.env.RATE_LIMIT_MAX_REQUESTS) || 100,
  standardHeaders: true,
  legacyHeaders: false,
  handler: (req, res) => {
    logger.warn(`Rate limit dépassé (IP: ${req.ip})`);
    res.status(429).json({
      error: "Trop de requêtes — réessayez dans un moment",
      retryAfter: Math.ceil(req.rateLimit.resetTime / 1000),
    });
  },
});

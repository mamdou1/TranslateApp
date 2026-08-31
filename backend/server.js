/**
 * ScreenTranslator — Point d'entrée du serveur Express
 */
require("dotenv").config();

const express = require("express");
const cors = require("cors");
const helmet = require("helmet");
const morgan = require("morgan");

const logger = require("./config/logger");
const rateLimiter = require("./middleware/rateLimiter");
const authMiddleware = require("./middleware/auth");
const translateRouter = require("./routes/translate.route");
const healthRouter = require("./routes/health.route");
const errorHandler = require("./middleware/errorHandler");

const app = express();
const PORT = process.env.PORT || 3000;

// ── Sécurité de base ─────────────────────────────────────────────────────────
app.use(helmet());
const configuredOrigin = process.env.CORS_ORIGIN;
const allowedOrigin = !configuredOrigin || configuredOrigin === "false"
  ? false
  : configuredOrigin;
app.use(cors({ origin: allowedOrigin }));

// ── Parsing ──────────────────────────────────────────────────────────────────
app.use(express.json({ limit: "50kb" })); // Texte uniquement, pas d'images

// ── Logging HTTP ─────────────────────────────────────────────────────────────
app.use(
  morgan("combined", {
    stream: { write: (msg) => logger.http(msg.trim()) },
  }),
);

// ── Rate Limiting ─────────────────────────────────────────────────────────────
app.use("/api/", rateLimiter);

// ── Routes publiques ─────────────────────────────────────────────────────────
app.use("/health", healthRouter);

// ── Routes protégées ─────────────────────────────────────────────────────────
app.use("/api", authMiddleware, translateRouter);

// ── 404 ──────────────────────────────────────────────────────────────────────
app.use((req, res) => {
  res.status(404).json({ error: "Route introuvable" });
});

// ── Gestionnaire d'erreurs global ────────────────────────────────────────────
app.use(errorHandler);

// ── Démarrage ────────────────────────────────────────────────────────────────
if (require.main === module) {
  app.listen(PORT, () => {
    logger.info(`✅  Serveur ScreenTranslator démarré sur le port ${PORT}`);
    logger.info(`🌐  LibreTranslate URL : ${process.env.LIBRETRANSLATE_URL}`);
    logger.info(
      `🌍  Traduction : ${process.env.DEFAULT_SOURCE_LANG} → ${process.env.DEFAULT_TARGET_LANG}`,
    );
  });
}

module.exports = app;

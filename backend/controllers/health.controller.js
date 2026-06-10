const { checkHealth } = require("../services/libreTranslateService");
const logger = require("../config/logger");

exports.healthCheck = async (req, res) => {
  const libreOk = await checkHealth();

  const status = {
    server: "ok",
    libretranslate: libreOk ? "ok" : "unavailable",
    timestamp: new Date().toISOString(),
    uptime: Math.floor(process.uptime()) + "s",
  };

  if (!libreOk) {
    logger.warn("HealthCheck : LibreTranslate ne répond pas");
    return res.status(503).json({ ...status, overall: "degraded" });
  }

  res.status(200).json({ ...status, overall: "ok" });
};

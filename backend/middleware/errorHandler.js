/**
 * Gestionnaire d'erreurs global Express
 */
const logger = require("../config/logger");

module.exports = (err, req, res, next) => {
  logger.error(`Erreur non gérée : ${err.message}`, { stack: err.stack });

  const status = err.status || 500;
  res.status(status).json({
    error:
      process.env.NODE_ENV === "production"
        ? "Erreur interne du serveur"
        : err.message,
  });
};

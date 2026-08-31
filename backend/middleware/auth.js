/**
 * Middleware d'authentification — vérifie la clé secrète de l'app Flutter
 * Le client Flutter doit envoyer : Authorization: Bearer <APP_SECRET_KEY>
 */
const logger = require("../config/logger");
const crypto = require("crypto");

module.exports = (req, res, next) => {
  const authHeader = req.headers["authorization"];

  if (!authHeader || !authHeader.startsWith("Bearer ")) {
    logger.warn(`Auth refusée — header manquant (IP: ${req.ip})`);
    return res.status(401).json({ error: "Non autorisé — clé API manquante" });
  }

  const token = authHeader.split(" ")[1];

  const expected = process.env.APP_SECRET_KEY;
  if (!expected) {
    logger.error("APP_SECRET_KEY n'est pas configurée");
    return res.status(503).json({ error: "Service non configuré" });
  }
  const valid = token.length === expected.length && crypto.timingSafeEqual(
    Buffer.from(token),
    Buffer.from(expected),
  );
  if (!valid) {
    logger.warn(`Auth refusée — clé invalide (IP: ${req.ip})`);
    return res.status(403).json({ error: "Accès interdit — clé API invalide" });
  }

  next();
};

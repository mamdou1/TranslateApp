/**
 * Route GET /health
 * Vérifie l'état du serveur Node.js ET de LibreTranslate
 * Utilisée par PM2 / monitoring pour s'assurer que tout tourne
 */
const express = require("express");
const router = express.Router();
const { healthCheck } = require("../controllers/health.controller");

router.get("/", healthCheck);

module.exports = router;

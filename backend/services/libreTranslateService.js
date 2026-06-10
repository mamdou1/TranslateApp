/**
 * Service LibreTranslate — Appels au moteur de traduction local
 * LibreTranslate tourne sur le même VPS, port 5000
 */
const axios = require("axios");
const logger = require("../config/logger");
const { withRetry } = require("../utils/retry");
const { LIBRETRANSLATE_TIMEOUT_MS } = require("../config/constants");

const LIBRE_URL = process.env.LIBRETRANSLATE_URL || "http://localhost:5000";
const API_KEY = process.env.LIBRETRANSLATE_API_KEY || "";

/**
 * Traduit un texte unique via LibreTranslate
 * @param {string} text   - Texte à traduire
 * @param {string} source - Langue source (ex: 'en')
 * @param {string} target - Langue cible (ex: 'fr')
 * @returns {Promise<string>} Texte traduit
 */
async function translateText(text, source = "en", target = "fr") {
  const payload = { q: text, source, target, format: "text" };
  if (API_KEY) payload.api_key = API_KEY;

  return withRetry(async () => {
    const response = await axios.post(`${LIBRE_URL}/translate`, payload, {
      timeout: LIBRETRANSLATE_TIMEOUT_MS,
      headers: { "Content-Type": "application/json" },
    });

    if (!response.data || !response.data.translatedText) {
      throw new Error("Réponse LibreTranslate invalide");
    }

    return response.data.translatedText;
  });
}

/**
 * Traduit un tableau de blocs OCR en parallèle
 * @param {Array}  blocks - Tableau de { id, text, bbox }
 * @param {string} source
 * @param {string} target
 * @returns {Promise<Array>} Tableau de { id, original, translated, bbox }
 */
async function translateBlocks(blocks, source = "en", target = "fr") {
  const start = Date.now();

  const results = await Promise.allSettled(
    blocks.map(async (block) => {
      const translated = await translateText(block.text, source, target);
      return {
        id: block.id,
        original: block.text,
        translated,
        bbox: block.bbox,
      };
    }),
  );

  const elapsed = Date.now() - start;
  logger.info(`Traduction de ${blocks.length} bloc(s) en ${elapsed}ms`);

  // Séparer succès et échecs
  const translated = [];
  const errors = [];

  results.forEach((result, i) => {
    if (result.status === "fulfilled") {
      translated.push(result.value);
    } else {
      logger.error(`Erreur bloc "${blocks[i].id}" : ${result.reason.message}`);
      // Fallback : retourner le texte original
      errors.push({
        id: blocks[i].id,
        original: blocks[i].text,
        translated: blocks[i].text, // texte original = fallback
        bbox: blocks[i].bbox,
        error: true,
      });
    }
  });

  return { translated: [...translated, ...errors], elapsed };
}

/**
 * Vérifie que LibreTranslate est disponible
 * @returns {Promise<boolean>}
 */
async function checkHealth() {
  try {
    const res = await axios.get(`${LIBRE_URL}/languages`, { timeout: 3000 });
    return Array.isArray(res.data) && res.data.length > 0;
  } catch {
    return false;
  }
}

module.exports = { translateText, translateBlocks, checkHealth };

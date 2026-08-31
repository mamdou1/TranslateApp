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
const MAX_CONCURRENCY = Math.max(1, Number(process.env.TRANSLATION_CONCURRENCY || 5));
const CACHE_LIMIT = Math.max(1, Number(process.env.TRANSLATION_CACHE_SIZE || 500));
const translationCache = new Map();

function cacheKey(text, source, target) {
  return `${source}:${target}:${text}`;
}

function remember(key, value) {
  if (translationCache.has(key)) translationCache.delete(key);
  translationCache.set(key, value);
  while (translationCache.size > CACHE_LIMIT) {
    translationCache.delete(translationCache.keys().next().value);
  }
}

/**
 * Traduit un texte unique via LibreTranslate
 * @param {string} text   - Texte à traduire
 * @param {string} source - Langue source (ex: 'en')
 * @param {string} target - Langue cible (ex: 'fr')
 * @returns {Promise<string>} Texte traduit
 */
async function translateText(text, source = "en", target = "fr") {
  const key = cacheKey(text, source, target);
  if (translationCache.has(key)) {
    const cached = translationCache.get(key);
    translationCache.delete(key);
    translationCache.set(key, cached);
    return cached;
  }
  const payload = { q: text, source, target, format: "text" };
  if (API_KEY) payload.api_key = API_KEY;

  const translated = await withRetry(async () => {
    const response = await axios.post(`${LIBRE_URL}/translate`, payload, {
      timeout: LIBRETRANSLATE_TIMEOUT_MS,
      headers: { "Content-Type": "application/json" },
    });

    if (!response.data || !response.data.translatedText) {
      throw new Error("Réponse LibreTranslate invalide");
    }

    return response.data.translatedText;
  });
  remember(key, translated);
  return translated;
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

  const results = new Array(blocks.length);
  let cursor = 0;
  async function worker() {
    while (cursor < blocks.length) {
      const index = cursor++;
      const block = blocks[index];
      try {
        results[index] = {
          status: "fulfilled",
          value: {
            id: block.id,
            original: block.text,
            translated: await translateText(block.text, source, target),
            bbox: block.bbox,
          },
        };
      } catch (reason) {
        results[index] = { status: "rejected", reason };
      }
    }
  }
  await Promise.all(
    Array.from({ length: Math.min(MAX_CONCURRENCY, blocks.length) }, worker),
  );

  const elapsed = Date.now() - start;
  logger.info(`Traduction de ${blocks.length} bloc(s) en ${elapsed}ms`);

  const translated = results.map((result, i) => {
    if (result.status === "fulfilled") {
      return result.value;
    }
    logger.error(`Erreur bloc "${blocks[i].id}" : ${result.reason.message}`);
    return {
      id: blocks[i].id,
      original: blocks[i].text,
      translated: blocks[i].text,
      bbox: blocks[i].bbox,
      error: true,
    };
  });

  return { translated, elapsed };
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

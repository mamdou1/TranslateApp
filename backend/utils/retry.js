/**
 * Utilitaire de retry avec backoff exponentiel
 * Utilisé pour les appels à LibreTranslate
 */
const logger = require("../config/logger");

/**
 * @param {Function} fn       - Fonction async à réessayer
 * @param {number}   retries  - Nombre de tentatives max (défaut: 2)
 * @param {number}   delay    - Délai initial en ms (défaut: 300)
 */
async function withRetry(fn, retries = 2, delay = 300) {
  let lastError;
  for (let attempt = 1; attempt <= retries; attempt++) {
    try {
      return await fn();
    } catch (err) {
      lastError = err;
      if (attempt < retries) {
        const wait = delay * Math.pow(2, attempt - 1);
        logger.warn(
          `Tentative ${attempt}/${retries} échouée — retry dans ${wait}ms : ${err.message}`,
        );
        await new Promise((r) => setTimeout(r, wait));
      }
    }
  }
  throw lastError;
}

module.exports = { withRetry };

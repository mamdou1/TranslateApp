/**
 * Constantes globales du projet
 */
module.exports = {
  // Langues supportées par LibreTranslate (v1 : EN -> FR uniquement)
  SUPPORTED_SOURCES: ["en"],
  SUPPORTED_TARGETS: ["fr"],

  // Limites de sécurité
  MAX_TEXT_LENGTH: 5000, // Caractères max par requête (une planche complète)
  MAX_BLOCKS_PER_REQUEST: 50, // Blocs OCR max par requête

  // Timeouts
  LIBRETRANSLATE_TIMEOUT_MS: 5000, // 5s max pour la traduction
  HEALTHCHECK_INTERVAL_MS: 30000, // Vérification LibreTranslate toutes les 30s

  // Nettoyage OCR
  OCR_CLEANUP_PATTERNS: [
    /[\x00-\x08\x0B\x0C\x0E-\x1F\x7F]/g, // Caractères de contrôle
    /\s{3,}/g, // Espaces multiples
  ],
};

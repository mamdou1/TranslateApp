/**
 * Utilitaires de nettoyage du texte OCR
 * Corrige les artefacts produits par Google ML Kit sur les polices manga
 */

/**
 * Nettoie un texte brut extrait par OCR
 * @param {string} rawText - Texte brut de l'OCR
 * @returns {string} Texte nettoyé
 */
function cleanOcrText(rawText) {
  if (!rawText || typeof rawText !== "string") return "";

  let text = rawText;

  // 1. Supprimer les caractères de contrôle invisibles
  text = text.replace(/[\x00-\x08\x0B\x0C\x0E-\x1F\x7F]/g, "");

  // 2. Normaliser les guillemets typographiques en guillemets droits
  text = text.replace(/[\u201C\u201D]/g, '"');
  text = text.replace(/[\u2018\u2019]/g, "'");

  // 3. Corriger les coupures de mots en fin de ligne (ex: "whe-\nre" -> "where")
  text = text.replace(/(\w)-\n(\w)/g, "$1$2");

  // 4. Remplacer les retours à la ligne isolés par des espaces (flux de bulles)
  text = text.replace(/([^\n])\n([^\n])/g, "$1 $2");

  // 5. Supprimer les espaces multiples
  text = text.replace(/\s{2,}/g, " ");

  // 6. Supprimer les caractères spéciaux parasites fréquents en OCR manga
  //    (barres verticales, underscores isolés, tirets multiples)
  text = text.replace(/(?<!\w)[|_]{1,2}(?!\w)/g, "");
  text = text.replace(/--{2,}/g, "—");

  // La suppression d'un artefact peut créer de nouveaux doubles espaces.
  text = text.replace(/\s{2,}/g, " ");

  // 7. Trim final
  text = text.trim();

  return text;
}

/**
 * Nettoie un tableau de blocs OCR
 * @param {Array} blocks - Tableau de blocs { id, text, bbox }
 * @returns {Array} Blocs avec texte nettoyé, blocs vides exclus
 */
function cleanBlocks(blocks) {
  return blocks
    .map((block) => ({ ...block, text: cleanOcrText(block.text) }))
    .filter((block) => block.text.length > 0);
}

module.exports = { cleanOcrText, cleanBlocks };

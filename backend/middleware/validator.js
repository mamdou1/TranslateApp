/**
 * Middleware de validation des requêtes de traduction
 */
const {
  MAX_TEXT_LENGTH,
  MAX_BLOCKS_PER_REQUEST,
  SUPPORTED_SOURCES,
  SUPPORTED_TARGETS,
} = require("../config/constants");

module.exports = (req, res, next) => {
  const { blocks, source, target } = req.body;

  if (!blocks || !Array.isArray(blocks) || blocks.length === 0) {
    return res
      .status(400)
      .json({ error: 'Le champ "blocks" (tableau) est requis' });
  }

  if (blocks.length > MAX_BLOCKS_PER_REQUEST) {
    return res.status(400).json({
      error: `Trop de blocs — maximum ${MAX_BLOCKS_PER_REQUEST} par requête`,
    });
  }

  for (const block of blocks) {
    if (!block.id || typeof block.id !== "string") {
      return res
        .status(400)
        .json({ error: 'Chaque bloc doit avoir un champ "id" (string)' });
    }
    if (!block.text || typeof block.text !== "string") {
      return res
        .status(400)
        .json({ error: 'Chaque bloc doit avoir un champ "text" (string)' });
    }
    if (block.text.length > MAX_TEXT_LENGTH) {
      return res.status(400).json({
        error: `Le bloc "${block.id}" dépasse ${MAX_TEXT_LENGTH} caractères`,
      });
    }
    const bbox = block.bbox;
    const coordinates = bbox && [bbox.x, bbox.y, bbox.width, bbox.height];
    if (
      !coordinates ||
      coordinates.some((value) => typeof value !== "number" || !Number.isFinite(value)) ||
      bbox.x < 0 || bbox.y < 0 || bbox.width <= 0 || bbox.height <= 0
    ) {
      return res
        .status(400)
        .json({
          error: `Le bloc "${block.id}" doit contenir une bbox valide {x, y, width, height}`,
        });
    }
  }

  if (new Set(blocks.map((block) => block.id)).size !== blocks.length) {
    return res.status(400).json({ error: "Les identifiants de blocs doivent être uniques" });
  }

  const src = source || process.env.DEFAULT_SOURCE_LANG || "en";
  const tgt = target || process.env.DEFAULT_TARGET_LANG || "fr";

  if (!SUPPORTED_SOURCES.includes(src)) {
    return res
      .status(400)
      .json({ error: `Langue source "${src}" non supportée` });
  }
  if (!SUPPORTED_TARGETS.includes(tgt)) {
    return res
      .status(400)
      .json({ error: `Langue cible "${tgt}" non supportée` });
  }

  req.validatedSource = src;
  req.validatedTarget = tgt;
  next();
};

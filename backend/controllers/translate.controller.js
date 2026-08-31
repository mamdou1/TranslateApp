const { cleanBlocks } = require("../utils/textCleaner");
const { translateBlocks } = require("../services/libreTranslateService");
const logger = require("../config/logger");

exports.translate = async (req, res, next) => {
  try {
    const { blocks } = req.body;
    const source = req.validatedSource;
    const target = req.validatedTarget;

    // 1. Nettoyage OCR
    const cleanedBlocks = cleanBlocks(blocks);

    if (cleanedBlocks.length === 0) {
      return res.status(200).json({
        success: true,
        results: [],
        meta: {
          totalBlocks: blocks.length,
          translatedBlocks: 0,
          failedBlocks: 0,
          elapsedMs: 0,
          source,
          target,
        },
        message: "Aucun texte valide après nettoyage OCR",
      });
    }

    logger.debug(
      `Traduction de ${cleanedBlocks.length} blocs (${source} -> ${target})`,
    );

    // 2. Traduction via LibreTranslate
    const { translated, elapsed } = await translateBlocks(
      cleanedBlocks,
      source,
      target,
    );

    // 3. Réponse
    res.status(200).json({
      success: true,
      results: translated,
      meta: {
        totalBlocks: blocks.length,
        translatedBlocks: translated.filter((b) => !b.error).length,
        failedBlocks: translated.filter((b) => b.error).length,
        elapsedMs: elapsed,
        source,
        target,
      },
    });
  } catch (err) {
    next(err);
  }
};

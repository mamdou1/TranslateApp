import 'package:flutter/material.dart';
import '../../../data/models/translation_block.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/text_overflow_handler.dart';

/// Calque de traduction — affiche les blocs français positionnés exactement
/// par-dessus les bulles anglaises d'origine (cf. CDC §2.1 F06).
class TranslationLayer extends StatelessWidget {
  final List<TranslationBlock> blocks;

  const TranslationLayer({super.key, required this.blocks});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: blocks.map((block) => _TranslatedBlock(block: block)).toList(),
    );
  }
}

/// Un bloc de traduction individuel positionné via Stack/Positioned
class _TranslatedBlock extends StatelessWidget {
  final TranslationBlock block;

  const _TranslatedBlock({required this.block});

  @override
  Widget build(BuildContext context) {
    final bbox = block.bbox;

    // Calcul de la taille de police adaptée (gestion overflow)
    final fontSize = TextOverflowHandler.computeFontSize(
      text     : block.translatedText,
      maxWidth : bbox.width,
      maxHeight: bbox.height,
      startSize: AppConstants.overlayDefaultFontSize,
    );

    // Texte potentiellement tronqué si police minimale atteinte
    final displayText = TextOverflowHandler.truncateIfNeeded(
      text     : block.translatedText,
      maxWidth : bbox.width,
      maxHeight: bbox.height,
    );

    return Positioned(
      left  : bbox.x,
      top   : bbox.y,
      width : bbox.width,
      height: bbox.height,
      child: Tooltip(
        // Affiche le texte complet au tap long si tronqué
        message : block.translatedText != displayText
            ? block.translatedText
            : '',
        child: Container(
          width : bbox.width,
          height: bbox.height,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            // Fond blanc masque le texte anglais d'origine
            color        : block.hasError
                ? Colors.orange.withValues(alpha: 0.85)
                : Colors.white.withValues(alpha: 0.95),
            borderRadius : BorderRadius.circular(4),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 1),
          child: Text(
            displayText,
            textAlign : TextAlign.center,
            style     : TextStyle(
              fontFamily: 'Roboto',
              fontSize  : fontSize,
              height    : 1.2,
              color     : block.hasError ? Colors.white : const Color(0xFF1E293B),
              fontWeight: FontWeight.w500,
            ),
            overflow: TextOverflow.clip,
          ),
        ),
      ),
    );
  }
}

import '../constants/app_constants.dart';

/// Gère l'overflow du texte traduit dans les bulles overlay.
/// Le français est en moyenne 20-30% plus long que l'anglais.
///
/// Stratégie (cf. CDC §2.1 F06) :
///   1. Réduire la taille de police par paliers de 1pt jusqu'à 7pt minimum
///   2. Si toujours trop long : tronquer avec ellipse "…"
class TextOverflowHandler {
  /// Calcule la taille de police adaptée pour que [text] tienne dans [maxWidth]
  /// et [maxHeight] pixels.
  static double computeFontSize({
    required String text,
    required double maxWidth,
    required double maxHeight,
    double startSize = AppConstants.overlayDefaultFontSize,
  }) {
    double fontSize = startSize;
    while (fontSize > AppConstants.overlayMinFontSize) {
      final fits = _textFits(text, maxWidth, maxHeight, fontSize);
      if (fits) return fontSize;
      fontSize -= AppConstants.overlayFontSizeStep;
    }
    return AppConstants.overlayMinFontSize;
  }

  /// Tronque [text] avec ellipse si nécessaire à la taille [fontSize] minimale
  static String truncateIfNeeded({
    required String text,
    required double maxWidth,
    required double maxHeight,
  }) {
    final minSize = AppConstants.overlayMinFontSize.toDouble();
    if (_textFits(text, maxWidth, maxHeight, minSize)) return text;

    // Tronquer progressivement
    String truncated = text;
    while (truncated.length > 3 &&
        !_textFits('$truncated…', maxWidth, maxHeight, minSize)) {
      truncated = truncated.substring(0, truncated.length - 1);
    }
    return '$truncated…';
  }

  /// Estimation approximative : 1 caractère ≈ fontSize * 0.55 px de large
  static bool _textFits(
      String text, double maxWidth, double maxHeight, double fontSize) {
    final charsPerLine = (maxWidth / (fontSize * 0.55)).floor();
    if (charsPerLine <= 0) return false;
    final lines = (text.length / charsPerLine).ceil();
    final requiredHeight = lines * (fontSize * 1.3);
    return requiredHeight <= maxHeight;
  }
}

/// Représente un bloc de texte OCR avec ses coordonnées et sa traduction.
/// Correspond exactement au format JSON échangé avec le backend.
class TranslationBlock {
  final String id;
  final String originalText;
  final String translatedText;
  final BoundingBox bbox;
  final bool hasError;

  const TranslationBlock({
    required this.id,
    required this.originalText,
    required this.translatedText,
    required this.bbox,
    this.hasError = false,
  });

  factory TranslationBlock.fromJson(Map<String, dynamic> json) {
    return TranslationBlock(
      id             : json['id'] as String,
      originalText   : json['original'] as String,
      translatedText : json['translated'] as String,
      bbox           : BoundingBox.fromJson(json['bbox'] as Map<String, dynamic>),
      hasError       : json['error'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toRequestJson() => {
    'id'  : id,
    'text': originalText,
    'bbox': bbox.toJson(),
  };

  Map<String, dynamic> toOverlayJson() => {
    'id': id,
    'text': translatedText.isEmpty ? originalText : translatedText,
    'bbox': bbox.toJson(),
    'error': hasError,
  };
}

/// Coordonnées cartésiennes d'un bloc de texte sur l'écran.
class BoundingBox {
  final double x;
  final double y;
  final double width;
  final double height;

  const BoundingBox({
    required this.x,
    required this.y,
    required this.width,
    required this.height,
  });

  factory BoundingBox.fromJson(Map<String, dynamic> json) => BoundingBox(
    x      : (json['x'] as num).toDouble(),
    y      : (json['y'] as num).toDouble(),
    width  : (json['width'] as num).toDouble(),
    height : (json['height'] as num).toDouble(),
  );

  Map<String, dynamic> toJson() => {
    'x': x, 'y': y, 'width': width, 'height': height,
  };
}

/// Réponse complète du backend pour une requête de traduction
class TranslationResponse {
  final bool success;
  final List<TranslationBlock> results;
  final TranslationMeta meta;

  const TranslationResponse({
    required this.success,
    required this.results,
    required this.meta,
  });

  factory TranslationResponse.fromJson(Map<String, dynamic> json) {
    return TranslationResponse(
      success : json['success'] as bool,
      results : (json['results'] as List)
          .map((e) => TranslationBlock.fromJson(e as Map<String, dynamic>))
          .toList(),
      meta    : TranslationMeta.fromJson(json['meta'] as Map<String, dynamic>),
    );
  }
}

/// Métadonnées de la réponse backend
class TranslationMeta {
  final int totalBlocks;
  final int translatedBlocks;
  final int failedBlocks;
  final int elapsedMs;

  const TranslationMeta({
    required this.totalBlocks,
    required this.translatedBlocks,
    required this.failedBlocks,
    required this.elapsedMs,
  });

  factory TranslationMeta.fromJson(Map<String, dynamic> json) => TranslationMeta(
    totalBlocks      : json['totalBlocks']      as int,
    translatedBlocks : json['translatedBlocks'] as int,
    failedBlocks     : json['failedBlocks']     as int,
    elapsedMs        : json['elapsedMs']        as int,
  );
}

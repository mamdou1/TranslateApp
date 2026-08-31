import 'dart:io';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import '../models/translation_block.dart';
import '../../core/constants/app_constants.dart';

/// Service OCR — Extraction du texte depuis une capture d'écran.
/// Utilise Google ML Kit en local (on-device), aucune donnée envoyée.
class OcrService {
  final TextRecognizer _recognizer = TextRecognizer(
    script: TextRecognitionScript.latin,
  );

  /// Analyse une image et retourne les blocs de texte détectés.
  /// [imageFile] : capture temporaire dans le cache privé de l'application.
  Future<List<TranslationBlock>> extractBlocks(File imageFile) async {
    final inputImage = InputImage.fromFile(imageFile);
    final RecognizedText recognized = await _recognizer.processImage(inputImage);

    final blocks = <TranslationBlock>[];
    int index = 0;

    for (final block in recognized.blocks) {
      // Une bulle/paragraphe par requête donne davantage de contexte au
      // traducteur et réduit fortement le nombre d'appels réseau.
      final text = block.lines.map((line) => line.text.trim()).join(' ').trim();
      if (text.length < AppConstants.ocrMinTextLength) continue;
      final rect = block.boundingBox;
      blocks.add(TranslationBlock(
          id           : 'block_${index.toString().padLeft(3, '0')}',
          originalText : text,
          translatedText: '', // sera rempli par TranslationService
          bbox: BoundingBox(
            x      : rect.left.toDouble(),
            y      : rect.top.toDouble(),
            width  : rect.width.toDouble(),
            height : rect.height.toDouble(),
          ),
      ));
      index++;
    }

    return blocks;
  }

  /// Libère les ressources ML Kit
  void dispose() => _recognizer.close();
}

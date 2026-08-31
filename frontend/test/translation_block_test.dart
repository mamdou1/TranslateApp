import 'package:flutter_test/flutter_test.dart';
import 'package:screentranslator/data/models/translation_block.dart';

void main() {
  test('désérialise un bloc traduit et conserve ses coordonnées', () {
    final block = TranslationBlock.fromJson({
      'id': 'bubble-1',
      'original': 'Hello',
      'translated': 'Bonjour',
      'bbox': {'x': 10, 'y': 20, 'width': 100, 'height': 40},
    });

    expect(block.translatedText, 'Bonjour');
    expect(block.bbox.width, 100);
    expect(block.toRequestJson()['text'], 'Hello');
    expect(block.toOverlayJson()['text'], 'Bonjour');
  });
}

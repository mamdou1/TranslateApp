import 'package:flutter_test/flutter_test.dart';
import 'package:screentranslator/core/utils/text_overflow_handler.dart';

void main() {
  test('réduit la police sans descendre sous le minimum', () {
    final size = TextOverflowHandler.computeFontSize(
      text: 'Une traduction française volontairement très longue',
      maxWidth: 60,
      maxHeight: 20,
    );
    expect(size, greaterThanOrEqualTo(7));
    expect(size, lessThanOrEqualTo(13));
  });

  test('tronque un texte qui ne tient pas', () {
    final value = TextOverflowHandler.truncateIfNeeded(
      text: 'Une traduction beaucoup trop longue',
      maxWidth: 20,
      maxHeight: 10,
    );
    expect(value, endsWith('…'));
  });
}

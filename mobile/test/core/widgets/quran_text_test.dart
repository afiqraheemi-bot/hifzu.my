import 'package:flutter_test/flutter_test.dart';
import 'package:hifzu_mobile/core/theme/hifzu_typography.dart';
import 'package:hifzu_mobile/core/widgets/quran_text.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('QuranText uses the shared Quran style with Arabic fallbacks', () {
    final style = QuranText.style();

    expect(style.fontFamilyFallback, HifzuTypography.quranFontFallback);
    expect(style.fontFamilyFallback, contains('Amiri'));
    expect(style.fontFamilyFallback, contains('Scheherazade New'));
    expect(style.fontFamilyFallback, contains('Noto Naskh Arabic'));
  });
}

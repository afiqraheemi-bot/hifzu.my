import 'package:flutter_test/flutter_test.dart';
import 'package:hifzu_mobile/features/live_recitation/domain/services/quran_arabic_normalizer.dart';

void main() {
  group('QuranArabicNormalizer.normalizeForComparison', () {
    test('strips harakat', () {
      expect(QuranArabicNormalizer.normalizeForComparison('قُلْ'), 'قل');
    });

    test('strips Quran annotation marks (U+06D6–U+06ED)', () {
      // ۖ is U+06D6 (waqaf)
      expect(QuranArabicNormalizer.normalizeForComparison('اللهۖ'), 'الله');
    });

    test('strips tatweel (kashida U+0640)', () {
      expect(
        QuranArabicNormalizer.normalizeForComparison('ٱلْكَـٰفِرُونَ'),
        QuranArabicNormalizer.normalizeForComparison('الكافرون'),
      );
    });

    test(
      'converts dagger alif (U+0670) to plain alef before stripping marks',
      () {
        expect(
          QuranArabicNormalizer.normalizeForComparison('مَـٰلِكِ'),
          QuranArabicNormalizer.normalizeForComparison('مالك'),
        );
        expect(
          QuranArabicNormalizer.normalizeForComparison('يَـٰٓأَيُّهَا'),
          'ياايها',
        );
      },
    );

    test(
      'matches contextual dagger alif above maqsurah and lexical waw forms',
      () {
        final cases = <String, String>{
          'عَلَىٰ': 'على',
          'تَرَىٰ': 'ترى',
          'وَٱلْحَيَوٰةَ': 'والحياة',
          'ٱلصَّلَوٰةَ': 'الصلاة',
          'ٱلزَّكَوٰةَ': 'الزكاة',
          'أَزْوَٰجٌ': 'ازواج',
          'أَمْوَٰلَهُمْ': 'اموالهم',
          'أَبْوَٰبٍ': 'ابواب',
          'وَٰحِدَةًۭ': 'واحدة',
        };

        for (final entry in cases.entries) {
          expect(
            QuranArabicNormalizer.normalizeForComparison(entry.key),
            QuranArabicNormalizer.normalizeForComparison(entry.value),
            reason: '${entry.key} should match ${entry.value}',
          );
        }
      },
    );

    test('unifies Alef Wasla (ٱ) to ا', () {
      final withWasla = QuranArabicNormalizer.normalizeForComparison('ٱللَّهِ');
      final withAlef = QuranArabicNormalizer.normalizeForComparison('اللَّهِ');
      expect(withWasla, withAlef);
    });

    test('unifies أ إ آ to ا', () {
      expect(QuranArabicNormalizer.normalizeForComparison('أحد'), 'احد');
      expect(QuranArabicNormalizer.normalizeForComparison('إنا'), 'انا');
      expect(QuranArabicNormalizer.normalizeForComparison('آمنوا'), 'امنوا');
    });

    test('unifies ؤ (waw+hamza U+0624) to و — Deepgram drops hamza', () {
      // Uthmani: يُؤْمِنُونَ → يومنون (Deepgram output matches after norm)
      expect(
        QuranArabicNormalizer.normalizeForComparison('يُؤْمِنُونَ'),
        QuranArabicNormalizer.normalizeForComparison('يومنون'),
      );
      expect(QuranArabicNormalizer.normalizeForComparison('ؤمن'), 'ومن');
    });

    test('unifies ئ (ya+hamza U+0626) to ي — Deepgram drops hamza', () {
      // Uthmani: يَئِسَ → ييس (Deepgram output matches after norm)
      expect(
        QuranArabicNormalizer.normalizeForComparison('يَئِسَ'),
        QuranArabicNormalizer.normalizeForComparison('ييس'),
      );
      expect(QuranArabicNormalizer.normalizeForComparison('ئذ'), 'يذ');
    });

    test('removes standalone hamza (ء) — interrogative Uthmani form matches '
        'Deepgram output that omits ء', () {
      // ءَامَنُوا (Uthmani) should match آمَنُوا (Deepgram output)
      expect(
        QuranArabicNormalizer.normalizeForComparison('ءَامَنُوا'),
        QuranArabicNormalizer.normalizeForComparison('آمَنُوا'),
      );
      expect(
        QuranArabicNormalizer.normalizeForComparison('ءَامَنُوا'),
        'امنوا',
      );
      // Interrogative hamza ء before أَ: ءَأَنتُمْ → Deepgram "أنتم"
      expect(
        QuranArabicNormalizer.normalizeForComparison('ءَأَنتُمْ'),
        QuranArabicNormalizer.normalizeForComparison('أَنتُمْ'),
      );
      // Mid-word ء: أَءِذَا → Deepgram "إذا"
      expect(
        QuranArabicNormalizer.normalizeForComparison('أَءِذَا'),
        QuranArabicNormalizer.normalizeForComparison('إِذَا'),
      );
      // Interrogative + fathers word: ءَابَآءَكُمْ → Deepgram "آباءكم"
      expect(
        QuranArabicNormalizer.normalizeForComparison('ءَابَآءَكُمْ'),
        QuranArabicNormalizer.normalizeForComparison('آبَاءَكُمْ'),
      );
    });

    test(
      'triple-alef pattern (ءَأَٰ) — known gap: double-alef not collapsed',
      () {
        // ءَأَٰلِهَتُنَا contains ء + أ + dagger-alif, producing اا after alef
        // unification. The اا→ا rule was removed because it collapsed the
        // legitimate double-alef in ياايها (يَـٰٓأَيُّهَا), which is far more
        // common. These 21 rare triple-alef words remain a known gap — they
        // produce اال... rather than ال..., so Deepgram output "آلهتنا"
        // (→الهتنا) will not match the Uthmani form (→اال هتنا).
        expect(
          QuranArabicNormalizer.normalizeForComparison('ءَأَٰلِهَتُنَا'),
          'االهتنا', // االهتنا — double-alef preserved
        );
        // Verify the gap: Deepgram form does NOT match Uthmani form
        expect(
          QuranArabicNormalizer.normalizeForComparison('ءَأَٰلِهَتُنَا'),
          isNot(QuranArabicNormalizer.normalizeForComparison('آلِهَتُنَا')),
        );
      },
    );

    test('unifies ya-maqsurah (ى) to ي', () {
      expect(QuranArabicNormalizer.normalizeForComparison('هدى'), 'هدي');
    });

    test('normalizes ta-marbuta (ة) to ه', () {
      expect(QuranArabicNormalizer.normalizeForComparison('رحمة'), 'رحمه');
    });

    test('strips Arabic-Indic digits', () {
      expect(QuranArabicNormalizer.normalizeForComparison('﴿١﴾'), '');
    });

    test('removes non-Arabic characters leaving only Arabic letters', () {
      expect(
        QuranArabicNormalizer.normalizeForComparison(
          'قُلۡ هُوَ ٱللَّهُ أَحَدٌ',
        ),
        'قل هو الله احد',
      );
    });

    test('Uthmani basmala normalizes to same form as plain form', () {
      const uthmani = 'بِسۡمِ ٱللَّهِ ٱلرَّحۡمَٰنِ ٱلرَّحِيمِ';
      const plain = 'بسم الله الرحمن الرحيم';
      expect(
        QuranArabicNormalizer.normalizeForComparison(uthmani),
        QuranArabicNormalizer.normalizeForComparison(plain),
      );
    });

    test('normalizes Al-Fatihah wasl article words to Deepgram-style tokens', () {
      final cases = <String, String>{
        'ٱلْحَمْدُ': 'الحمد',
        'لِلَّهِ': 'لله',
        'رَبِّ': 'رب',
        'ٱلْعَـٰلَمِينَ': 'العالمين',
        'الرَّحْمَـٰنِ': 'الرحمن',
        'ٱلرَّحْمَـٰنِ': 'الرحمن',
        'ٱلرَّحِيمِ': 'الرحيم',
      };

      for (final entry in cases.entries) {
        final normalizedExpected = QuranArabicNormalizer.normalizeForComparison(
          entry.key,
        );
        final normalizedReceived = QuranArabicNormalizer.normalizeForComparison(
          entry.value,
        );
        expect(
          normalizedExpected,
          normalizedReceived,
          reason:
              'expected_raw=${entry.key}, expected_normalized=$normalizedExpected, '
              'received_raw=${entry.value}, received_normalized=$normalizedReceived',
        );
      }
    });

    test('does not collapse distinct Al-Fatihah article words', () {
      expect(
        QuranArabicNormalizer.normalizeForComparison('الرَّحْمَـٰنِ'),
        isNot(QuranArabicNormalizer.normalizeForComparison('ٱلرَّحِيمِ')),
      );
      expect(
        QuranArabicNormalizer.normalizeForComparison('ٱلْعَـٰلَمِينَ'),
        isNot(QuranArabicNormalizer.normalizeForComparison('ٱلْمُؤْمِنِينَ')),
      );
    });

    test('empty string returns empty string', () {
      expect(QuranArabicNormalizer.normalizeForComparison(''), '');
    });
  });

  group('QuranArabicNormalizer harakat helpers', () {
    test('detects explicit harakat in manual or provider transcript', () {
      expect(QuranArabicNormalizer.hasExplicitHarakat('عَلَمَ'), isTrue);
      expect(QuranArabicNormalizer.hasExplicitHarakat('علم'), isFalse);
    });

    test('keeps short-vowel differences in harakat signature', () {
      expect(
        QuranArabicNormalizer.harakatSignature('عَلِمَ'),
        isNot(QuranArabicNormalizer.harakatSignature('عَلَمَ')),
      );
      expect(
        QuranArabicNormalizer.normalizeForComparison('عَلِمَ'),
        QuranArabicNormalizer.normalizeForComparison('عَلَمَ'),
      );
    });

    test('treats Al-Kafirun abadtum Uthmani and spoken forms equally', () {
      expect(
        QuranArabicNormalizer.normalizeForComparison('عَبَدتُّمْ'),
        QuranArabicNormalizer.normalizeForComparison('عَبَدْتُمْ'),
      );
      expect(
        QuranArabicNormalizer.harakatSignature('عَبَدتُّمْ'),
        QuranArabicNormalizer.harakatSignature('عَبَدْتُمْ'),
      );
    });

    test('identifies words that need cautious vowel matching', () {
      expect(
        QuranArabicNormalizer.isVowelSensitiveDisplayWord('عَلِمَ'),
        isTrue,
      );
      expect(
        QuranArabicNormalizer.isVowelSensitiveDisplayWord('قُلْ'),
        isFalse,
      );
    });
  });

  group('QuranArabicNormalizer.tokenize', () {
    test('splits Al-Ikhlas ayah 1 into 4 tokens', () {
      const text = 'قُلۡ هُوَ ٱللَّهُ أَحَدٌ';
      expect(QuranArabicNormalizer.tokenize(text).length, 4);
    });

    test('filters annotation tokens from result', () {
      // ج is a common waqaf annotation that appears mid-text
      const text = 'قُلۡ ج هُوَ';
      final tokens = QuranArabicNormalizer.tokenize(text);
      expect(tokens, isNot(contains('ج')));
      expect(tokens.length, 2);
    });

    test('returns empty list for empty input', () {
      expect(QuranArabicNormalizer.tokenize(''), isEmpty);
    });

    test('returns empty list for whitespace-only input', () {
      expect(QuranArabicNormalizer.tokenize('   '), isEmpty);
    });

    test('preserves word count for Al-Fatihah ayah 1', () {
      const basmala = 'بِسۡمِ ٱللَّهِ ٱلرَّحۡمَٰنِ ٱلرَّحِيمِ';
      expect(QuranArabicNormalizer.tokenize(basmala).length, 4);
    });
  });

  group('QuranArabicNormalizer.isAnnotationToken', () {
    test('identifies ج as annotation', () {
      expect(QuranArabicNormalizer.isAnnotationToken('ج'), isTrue);
    });

    test('identifies م as annotation', () {
      expect(QuranArabicNormalizer.isAnnotationToken('م'), isTrue);
    });

    test('identifies قلى as annotation', () {
      expect(QuranArabicNormalizer.isAnnotationToken('قلى'), isTrue);
    });

    test('does not flag regular Arabic words as annotations', () {
      expect(QuranArabicNormalizer.isAnnotationToken('الله'), isFalse);
      expect(QuranArabicNormalizer.isAnnotationToken('قُلۡ'), isFalse);
    });
  });

  group('QuranArabicNormalizer.isDisplayOnlyToken', () {
    // Unicode Quran annotation marks (U+06D6–U+06ED) — the 9 symbols found
    // across 2,719 ayat in the V1 Quran token scan report.

    test('ۖ (U+06D6 waqaf — 1682 occurrences) is display-only', () {
      expect(QuranArabicNormalizer.isDisplayOnlyToken('ۖ'), isTrue);
    });

    test('ۚ (U+06DA waqaf lazim — 1972 occurrences) is display-only', () {
      expect(QuranArabicNormalizer.isDisplayOnlyToken('ۚ'), isTrue);
    });

    test('ۗ (U+06D7 qaf above — 603 occurrences) is display-only', () {
      expect(QuranArabicNormalizer.isDisplayOnlyToken('ۗ'), isTrue);
    });

    test('۞ (U+06DE rub el-hizb — 199 occurrences) is display-only', () {
      expect(QuranArabicNormalizer.isDisplayOnlyToken('۞'), isTrue);
    });

    test('ۙ (U+06D9 lam above — 68 occurrences) is display-only', () {
      expect(QuranArabicNormalizer.isDisplayOnlyToken('ۙ'), isTrue);
    });

    test('ۘ (U+06D8 meem above — 22 occurrences) is display-only', () {
      expect(QuranArabicNormalizer.isDisplayOnlyToken('ۘ'), isTrue);
    });

    test('۩ (U+06E9 place of sajdah — 15 occurrences) is display-only', () {
      expect(QuranArabicNormalizer.isDisplayOnlyToken('۩'), isTrue);
    });

    test('ۛ (U+06DB high seen — 12 occurrences) is display-only', () {
      expect(QuranArabicNormalizer.isDisplayOnlyToken('ۛ'), isTrue);
    });

    test('ۜ (U+06DC high ain — 5 occurrences) is display-only', () {
      expect(QuranArabicNormalizer.isDisplayOnlyToken('ۜ'), isTrue);
    });

    // Named annotation tokens still identified correctly
    test('ج (waqaf guidance) is display-only', () {
      expect(QuranArabicNormalizer.isDisplayOnlyToken('ج'), isTrue);
    });

    test('م (waqaf lazim label) is display-only', () {
      expect(QuranArabicNormalizer.isDisplayOnlyToken('م'), isTrue);
    });

    test('س is display-only', () {
      expect(QuranArabicNormalizer.isDisplayOnlyToken('س'), isTrue);
    });

    test('قلى is display-only', () {
      expect(QuranArabicNormalizer.isDisplayOnlyToken('قلى'), isTrue);
    });

    // Real Arabic words must NOT be filtered
    test('does not flag الله as display-only', () {
      expect(QuranArabicNormalizer.isDisplayOnlyToken('الله'), isFalse);
    });

    test('does not flag ٱللَّهُ (Uthmani form) as display-only', () {
      expect(QuranArabicNormalizer.isDisplayOnlyToken('ٱللَّهُ'), isFalse);
    });

    test('does not flag قُلْ as display-only', () {
      expect(QuranArabicNormalizer.isDisplayOnlyToken('قُلْ'), isFalse);
    });

    test('empty string is not display-only (no-op guard)', () {
      expect(QuranArabicNormalizer.isDisplayOnlyToken(''), isFalse);
    });
  });

  group('_displayTokens alignment with tokenize — affected ayat from scan report', () {
    // Verifies that splitting on whitespace + isDisplayOnlyToken filter produces
    // the same word COUNT as QuranArabicNormalizer.tokenize for real ayah texts.

    String joinDisplayTokens(String first, String second) {
      if (first.isEmpty) return second;
      if (second.isEmpty) return first;
      return '$first $second';
    }

    List<String> displayTokens(String text) {
      final result = <String>[];
      var pendingPrefix = '';

      for (final raw in text.split(RegExp(r'\s+'))) {
        final trimmed = raw.trim();
        if (trimmed.isEmpty) continue;
        if (QuranArabicNormalizer.isDisplayOnlyToken(trimmed)) {
          if (result.isEmpty) {
            pendingPrefix = joinDisplayTokens(pendingPrefix, trimmed);
          } else {
            result[result.length - 1] = joinDisplayTokens(result.last, trimmed);
          }
          continue;
        }

        final expanded = QuranArabicNormalizer.displayExpansion(trimmed);
        if (expanded.isEmpty) continue;
        final first = pendingPrefix.isEmpty
            ? expanded.first
            : joinDisplayTokens(pendingPrefix, expanded.first);
        result.addAll([first, ...expanded.skip(1)]);
        pendingPrefix = '';
      }

      return List.unmodifiable(result);
    }

    void expectAligned(String label, String text) {
      final display = displayTokens(text);
      final normalized = QuranArabicNormalizer.tokenize(text);
      expect(
        display.length,
        normalized.length,
        reason:
            '$label: display=${display.length} vs normalized=${normalized.length}',
      );
    }

    test('Basmala (1:1) — no annotation marks, count matches', () {
      expectAligned('1:1', 'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ');
    });

    test('Al-Ikhlas (112:1) — no annotation marks, count matches', () {
      expectAligned('112:1', 'قُلْ هُوَ ٱللَّهُ أَحَدٌ');
    });

    test('2:5 — contains standalone ۖ (waqaf sign)', () {
      expectAligned(
        '2:5',
        'أُو۟لَٰٓئِكَ عَلَىٰ هُدًۭى مِّن رَّبِّهِمْ ۖ وَأُو۟لَٰٓئِكَ هُمُ ٱلْمُفْلِحُونَ',
      );
    });

    test('2:2 — contains two standalone ۛ (high seen)', () {
      expectAligned(
        '2:2',
        'ذَٰلِكَ ٱلْكِتَٰبُ لَا رَيْبَ ۛ فِيهِ ۛ هُدًۭى لِّلْمُتَّقِينَ',
      );
    });

    test('2:255 (Ayah al-Kursi) — 8 annotation marks: ۚ ۚ ۗ ۚ ۖ ۚ ۖ ۚ', () {
      expectAligned(
        '2:255',
        'ٱللَّهُ لَآ إِلَٰهَ إِلَّا هُوَ ٱلْحَىُّ ٱلْقَيُّومُ ۚ لَا تَأْخُذُهُۥ سِنَةٌۭ وَلَا نَوْمٌۭ ۚ لَّهُۥ مَا فِى ٱلسَّمَٰوَٰتِ وَمَا فِى ٱلْأَرْضِ ۗ مَن ذَا ٱلَّذِى يَشْفَعُ عِندَهُۥٓ إِلَّا بِإِذْنِهِۦ ۚ يَعْلَمُ مَا بَيْنَ أَيْدِيهِمْ وَمَا خَلْفَهُمْ ۖ وَلَا يُحِيطُونَ بِشَىْءٍۢ مِّنْ عِلْمِهِۦٓ إِلَّا بِمَا شَآءَ ۚ وَسِعَ كُرْسِيُّهُ ٱلسَّمَٰوَٰتِ وَٱلْأَرْضَ ۖ وَلَا يَـُٔودُهُۥ حِفْظُهُمَا ۚ وَهُوَ ٱلْعَلِىُّ ٱلْعَظِيمُ',
      );
    });

    test('5:41 — contains ۞ ۛ ۛ ۖ ۖ ۚ ۚ ۚ ۖ (9 display-only tokens)', () {
      expectAligned(
        '5:41',
        '۞ يَٰٓأَيُّهَا ٱلرَّسُولُ لَا يَحْزُنكَ ٱلَّذِينَ يُسَٰرِعُونَ فِى ٱلْكُفْرِ مِنَ ٱلَّذِينَ قَالُوٓا۟ ءَامَنَّا بِأَفْوَٰهِهِمْ وَلَمْ تُؤْمِن قُلُوبُهُمْ ۛ وَمِنَ ٱلَّذِينَ هَادُوا۟ ۛ سَمَّٰعُونَ لِلْكَذِبِ سَمَّٰعُونَ لِقَوْمٍ ءَاخَرِينَ لَمْ يَأْتُوكَ ۖ يُحَرِّفُونَ ٱلْكَلِمَ مِنۢ بَعْدِ مَوَاضِعِهِۦ ۖ يَقُولُونَ إِنْ أُوتِيتُمْ هَٰذَا فَخُذُوهُ وَإِن لَّمْ تُؤْتَوْهُ فَٱحْذَرُوا۟ ۚ وَمَن يُرِدِ ٱللَّهُ فِتْنَتَهُۥ فَلَن تَمْلِكَ لَهُۥ مِنَ ٱللَّهِ شَيْـًٔا ۚ أُو۟لَٰٓئِكَ ٱلَّذِينَ لَمْ يُرِدِ ٱللَّهُ أَن يُطَهِّرَ قُلُوبَهُمْ ۚ لَهُمْ فِى ٱلدُّنْيَا خِزْىٌۭ ۖ وَلَهُمْ فِى ٱلْءَاخِرَةِ عَذَابٌ عَظِيمٌۭ',
      );
    });

    test('display tokens preserve original Uthmani text (not normalized)', () {
      // Words in display tokens must NOT be stripped of harakat.
      const text = 'بِسْمِ ٱللَّهِ ۚ ٱلرَّحْمَٰنِ';
      final tokens = displayTokens(text);
      expect(tokens, contains('بِسْمِ')); // harakat preserved
      expect(tokens, contains('ٱللَّهِ ۚ')); // Alef wasla + mark preserved
      expect(tokens.length, QuranArabicNormalizer.tokenize(text).length);
    });
  });

  group('Huruf muqattaʿat — tokenize expands to spoken letter names', () {
    // U+0653 (Arabic Maddah Above ٓ) is in the harakat range U+064B–U+065F
    // and is stripped by normalizeForComparison, so الٓمٓ → الم → ['الف','لام','ميم'].

    test('tokenize الٓمٓ (2:1 Al-Baqara) → 3 spoken tokens', () {
      expect(
        QuranArabicNormalizer.tokenize('الٓمٓ', surahNumber: 2, ayahNumber: 1),
        ['الف', 'لام', 'ميم'],
      );
    });

    test('ordinary أَلَمْ does not expand to letter names', () {
      expect(QuranArabicNormalizer.tokenize('أَلَمْ'), ['الم']);
    });

    test('ordinary ٱلْمَرْءِ does not expand to letter names', () {
      expect(QuranArabicNormalizer.tokenize('ٱلْمَرْءِ'), ['المر']);
    });

    test('tokenize يسٓ (36:1 Ya-Sin) → 2 spoken tokens', () {
      expect(
        QuranArabicNormalizer.tokenize('يسٓ', surahNumber: 36, ayahNumber: 1),
        ['يا', 'سين'],
      );
    });

    test('يسٓ without matching Quran context stays a normal token', () {
      expect(QuranArabicNormalizer.tokenize('يسٓ'), ['يس']);
    });

    test('tokenize كٓهيعٓصٓ (19:1 Maryam) → 5 spoken tokens', () {
      expect(
        QuranArabicNormalizer.tokenize(
          'كٓهيعٓصٓ',
          surahNumber: 19,
          ayahNumber: 1,
        ),
        ['كاف', 'ها', 'يا', 'عين', 'صاد'],
      );
    });

    test('tokenize حمٓ (40:1 Ghafir) → 2 spoken tokens', () {
      expect(
        QuranArabicNormalizer.tokenize('حمٓ', surahNumber: 40, ayahNumber: 1),
        ['حا', 'ميم'],
      );
    });

    test('tokenize عٓسٓقٓ (42:2 Ash-Shura) → 3 spoken tokens', () {
      expect(
        QuranArabicNormalizer.tokenize(
          'عٓسٓقٓ',
          surahNumber: 42,
          ayahNumber: 2,
        ),
        ['عين', 'سين', 'قاف'],
      );
    });

    test('tokenize قٓ (50:1 Qaf) → single token قاف', () {
      expect(
        QuranArabicNormalizer.tokenize('قٓ', surahNumber: 50, ayahNumber: 1),
        ['قاف'],
      );
    });

    test('tokenize نٓ (68:1 Al-Qalam) → single token نون', () {
      expect(
        QuranArabicNormalizer.tokenize('نٓ', surahNumber: 68, ayahNumber: 1),
        ['نون'],
      );
    });

    test('displayExpansion الٓمٓ returns spoken letter list', () {
      expect(
        QuranArabicNormalizer.displayExpansion(
          'الٓمٓ',
          surahNumber: 2,
          ayahNumber: 1,
          tokenIndex: 1,
        ),
        ['الف', 'لام', 'ميم'],
      );
    });

    test(
      'displayExpansion on regular word returns singleton list with original token',
      () {
        const word = 'قُلْ';
        expect(QuranArabicNormalizer.displayExpansion(word), [word]);
      },
    );
  });

  group('Al-Kawthar Ayah 1 — normalization regression (108:1)', () {
    // إِنَّا أَعْطَيْنَـٰكَ ٱلْكَوْثَرَ
    // Deepgram Nova-3 strips hamza and diacritics. Each Uthmani word must
    // normalize to the same form as its Deepgram-style equivalent.

    test('إِنَّا normalizes to انا', () {
      expect(QuranArabicNormalizer.normalizeForComparison('إِنَّا'), 'انا');
    });

    test('أَعْطَيْنَـٰكَ with tatweel + dagger-alif normalizes to اعطيناك', () {
      // tatweel ـ removed → dagger alif ٰ → ا → strip harakat → unify أ→ا
      expect(
        QuranArabicNormalizer.normalizeForComparison('أَعْطَيْنَـٰكَ'),
        'اعطيناك',
      );
    });

    test('ٱلْكَوْثَرَ (Alef Wasla form) normalizes to الكوثر', () {
      expect(
        QuranArabicNormalizer.normalizeForComparison('ٱلْكَوْثَرَ'),
        'الكوثر',
      );
    });

    test('full ayah tokenizes to exactly 3 words: [انا, اعطيناك, الكوثر]', () {
      expect(
        QuranArabicNormalizer.tokenize('إِنَّا أَعْطَيْنَـٰكَ ٱلْكَوْثَرَ'),
        ['انا', 'اعطيناك', 'الكوثر'],
      );
    });

    test('single wrong last letter does not match — الكوثز ≠ الكوثر', () {
      expect(
        QuranArabicNormalizer.normalizeForComparison('الكوثز'),
        isNot(equals(QuranArabicNormalizer.normalizeForComparison('الكوثر'))),
      );
    });

    test('single wrong letter does not match — انب ≠ انا', () {
      expect(
        QuranArabicNormalizer.normalizeForComparison('انب'),
        isNot(equals(QuranArabicNormalizer.normalizeForComparison('انا'))),
      );
    });
  });
}

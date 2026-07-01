import 'package:hifzu_mobile/features/mushaf/domain/models/mushaf_page.dart';

/// Hardcoded Juz Amma pages for the prototype Mushaf renderer.
///
/// ## Data status
/// PROTOTYPE ONLY.  Text is Uthmani Mushaf Arabic (Hafs an Asim riwayah)
/// using the same encoding as the production API (`text_uthmani` field):
///   • ٱ (U+0671) — Alef Wasla on article prefixes
///   • ۡ (U+06E1) — Uthmani small high rounded zero (sukun)
///   • ٰ (U+0670) — Superscript alif (madd / alif khanjariyya)
///
/// Word boundaries follow Unicode space characters from the Uthmani corpus.
/// Do NOT edit individual word strings — treat them as immutable Quran text.
///
/// ## Line layout
/// Line breaks are approximate and represent one plausible typesetting.
/// A production renderer will re-flow lines based on font metrics and
/// true Mushaf page dimensions.
///
/// ## Pages modelled
///   Page 1  — Al-Fatihah (Surah 1, Juz 1)
///   Page 2  — Al-Ikhlas + Al-Falaq (Surahs 112–113, Juz 30)
///   Page 3  — An-Nas (Surah 114, Juz 30)
abstract final class JuzAmmaPrototypeData {
  static const List<MushafPage> pages = [_fatihahPage, _ikhlasFalaqPage, _nasPage];

  // ── Page 1 — Al-Fatihah ────────────────────────────────────────────────────

  static const _fatihahPage = MushafPage(
    pageNumber: 1,
    juzNumber: 1,
    lines: [
      // Basmala — ayah 1 in the Fatihah numbering of Hafs an Asim
      MushafLine(
        lineIndex: 0,
        type: MushafLineType.basmala,
        words: [
          MushafWord(text: 'بِسۡمِ',      surahNumber: 1, ayahNumber: 1, wordIndex: 1),
          MushafWord(text: 'ٱللَّهِ',      surahNumber: 1, ayahNumber: 1, wordIndex: 2),
          MushafWord(text: 'ٱلرَّحۡمَٰنِ', surahNumber: 1, ayahNumber: 1, wordIndex: 3),
          MushafWord(text: 'ٱلرَّحِيمِ',   surahNumber: 1, ayahNumber: 1, wordIndex: 4),
        ],
      ),
      // Ayah 2
      MushafLine(
        lineIndex: 1,
        words: [
          MushafWord(text: 'ٱلۡحَمۡدُ',    surahNumber: 1, ayahNumber: 2, wordIndex: 1),
          MushafWord(text: 'لِلَّهِ',       surahNumber: 1, ayahNumber: 2, wordIndex: 2),
          MushafWord(text: 'رَبِّ',         surahNumber: 1, ayahNumber: 2, wordIndex: 3),
          MushafWord(text: 'ٱلۡعَٰلَمِينَ', surahNumber: 1, ayahNumber: 2, wordIndex: 4),
        ],
      ),
      // Ayah 3
      MushafLine(
        lineIndex: 2,
        words: [
          MushafWord(text: 'ٱلرَّحۡمَٰنِ', surahNumber: 1, ayahNumber: 3, wordIndex: 1),
          MushafWord(text: 'ٱلرَّحِيمِ',   surahNumber: 1, ayahNumber: 3, wordIndex: 2),
        ],
      ),
      // Ayah 4
      MushafLine(
        lineIndex: 3,
        words: [
          MushafWord(text: 'مَٰلِكِ', surahNumber: 1, ayahNumber: 4, wordIndex: 1),
          MushafWord(text: 'يَوۡمِ',  surahNumber: 1, ayahNumber: 4, wordIndex: 2),
          MushafWord(text: 'ٱلدِّينِ', surahNumber: 1, ayahNumber: 4, wordIndex: 3),
        ],
      ),
      // Ayah 5
      MushafLine(
        lineIndex: 4,
        words: [
          MushafWord(text: 'إِيَّاكَ',    surahNumber: 1, ayahNumber: 5, wordIndex: 1),
          MushafWord(text: 'نَعۡبُدُ',    surahNumber: 1, ayahNumber: 5, wordIndex: 2),
          MushafWord(text: 'وَإِيَّاكَ',  surahNumber: 1, ayahNumber: 5, wordIndex: 3),
          MushafWord(text: 'نَسۡتَعِينُ', surahNumber: 1, ayahNumber: 5, wordIndex: 4),
        ],
      ),
      // Ayah 6
      MushafLine(
        lineIndex: 5,
        words: [
          MushafWord(text: 'ٱهۡدِنَا',       surahNumber: 1, ayahNumber: 6, wordIndex: 1),
          MushafWord(text: 'ٱلصِّرَٰطَ',     surahNumber: 1, ayahNumber: 6, wordIndex: 2),
          MushafWord(text: 'ٱلۡمُسۡتَقِيمَ', surahNumber: 1, ayahNumber: 6, wordIndex: 3),
        ],
      ),
      // Ayah 7 — line 1
      MushafLine(
        lineIndex: 6,
        words: [
          MushafWord(text: 'صِرَٰطَ',    surahNumber: 1, ayahNumber: 7, wordIndex: 1),
          MushafWord(text: 'ٱلَّذِينَ',  surahNumber: 1, ayahNumber: 7, wordIndex: 2),
          MushafWord(text: 'أَنۡعَمۡتَ', surahNumber: 1, ayahNumber: 7, wordIndex: 3),
          MushafWord(text: 'عَلَيۡهِمۡ', surahNumber: 1, ayahNumber: 7, wordIndex: 4),
        ],
      ),
      // Ayah 7 — line 2 (continued)
      MushafLine(
        lineIndex: 7,
        type: MushafLineType.continuedVerse,
        words: [
          MushafWord(text: 'غَيۡرِ',        surahNumber: 1, ayahNumber: 7, wordIndex: 5),
          MushafWord(text: 'ٱلۡمَغۡضُوبِ',  surahNumber: 1, ayahNumber: 7, wordIndex: 6),
          MushafWord(text: 'عَلَيۡهِمۡ',    surahNumber: 1, ayahNumber: 7, wordIndex: 7),
          MushafWord(text: 'وَلَا',          surahNumber: 1, ayahNumber: 7, wordIndex: 8),
          MushafWord(text: 'ٱلضَّآلِّينَ',  surahNumber: 1, ayahNumber: 7, wordIndex: 9),
        ],
      ),
    ],
  );

  // ── Page 2 — Al-Ikhlas + Al-Falaq ─────────────────────────────────────────

  static const _ikhlasFalaqPage = MushafPage(
    pageNumber: 2,
    juzNumber: 30,
    lines: [
      // Al-Ikhlas surah header
      MushafLine(
        lineIndex: 0,
        type: MushafLineType.surahHeader,
        words: [
          MushafWord(text: 'سُورَةُ ٱلۡإِخۡلَاصِ', surahNumber: 112, ayahNumber: 0, wordIndex: 1),
        ],
      ),
      // Al-Ikhlas Basmala
      MushafLine(
        lineIndex: 1,
        type: MushafLineType.basmala,
        words: [
          MushafWord(text: 'بِسۡمِ',      surahNumber: 112, ayahNumber: 0, wordIndex: 1),
          MushafWord(text: 'ٱللَّهِ',      surahNumber: 112, ayahNumber: 0, wordIndex: 2),
          MushafWord(text: 'ٱلرَّحۡمَٰنِ', surahNumber: 112, ayahNumber: 0, wordIndex: 3),
          MushafWord(text: 'ٱلرَّحِيمِ',   surahNumber: 112, ayahNumber: 0, wordIndex: 4),
        ],
      ),
      // Al-Ikhlas ayah 1
      MushafLine(
        lineIndex: 2,
        words: [
          MushafWord(text: 'قُلۡ',   surahNumber: 112, ayahNumber: 1, wordIndex: 1),
          MushafWord(text: 'هُوَ',   surahNumber: 112, ayahNumber: 1, wordIndex: 2),
          MushafWord(text: 'ٱللَّهُ', surahNumber: 112, ayahNumber: 1, wordIndex: 3),
          MushafWord(text: 'أَحَدٌ', surahNumber: 112, ayahNumber: 1, wordIndex: 4),
        ],
      ),
      // Al-Ikhlas ayah 2
      MushafLine(
        lineIndex: 3,
        words: [
          MushafWord(text: 'ٱللَّهُ',   surahNumber: 112, ayahNumber: 2, wordIndex: 1),
          MushafWord(text: 'ٱلصَّمَدُ', surahNumber: 112, ayahNumber: 2, wordIndex: 2),
        ],
      ),
      // Al-Ikhlas ayah 3
      MushafLine(
        lineIndex: 4,
        words: [
          MushafWord(text: 'لَمۡ',   surahNumber: 112, ayahNumber: 3, wordIndex: 1),
          MushafWord(text: 'يَلِدۡ', surahNumber: 112, ayahNumber: 3, wordIndex: 2),
          MushafWord(text: 'وَلَمۡ', surahNumber: 112, ayahNumber: 3, wordIndex: 3),
          MushafWord(text: 'يُولَدۡ', surahNumber: 112, ayahNumber: 3, wordIndex: 4),
        ],
      ),
      // Al-Ikhlas ayah 4
      MushafLine(
        lineIndex: 5,
        words: [
          MushafWord(text: 'وَلَمۡ',  surahNumber: 112, ayahNumber: 4, wordIndex: 1),
          MushafWord(text: 'يَكُن',   surahNumber: 112, ayahNumber: 4, wordIndex: 2),
          MushafWord(text: 'لَّهُۥ',  surahNumber: 112, ayahNumber: 4, wordIndex: 3),
          MushafWord(text: 'كُفُوًا', surahNumber: 112, ayahNumber: 4, wordIndex: 4),
          MushafWord(text: 'أَحَدٌ',  surahNumber: 112, ayahNumber: 4, wordIndex: 5),
        ],
      ),
      // Al-Falaq surah header
      MushafLine(
        lineIndex: 6,
        type: MushafLineType.surahHeader,
        words: [
          MushafWord(text: 'سُورَةُ ٱلۡفَلَقِ', surahNumber: 113, ayahNumber: 0, wordIndex: 1),
        ],
      ),
      // Al-Falaq Basmala
      MushafLine(
        lineIndex: 7,
        type: MushafLineType.basmala,
        words: [
          MushafWord(text: 'بِسۡمِ',      surahNumber: 113, ayahNumber: 0, wordIndex: 1),
          MushafWord(text: 'ٱللَّهِ',      surahNumber: 113, ayahNumber: 0, wordIndex: 2),
          MushafWord(text: 'ٱلرَّحۡمَٰنِ', surahNumber: 113, ayahNumber: 0, wordIndex: 3),
          MushafWord(text: 'ٱلرَّحِيمِ',   surahNumber: 113, ayahNumber: 0, wordIndex: 4),
        ],
      ),
      // Al-Falaq ayah 1
      MushafLine(
        lineIndex: 8,
        words: [
          MushafWord(text: 'قُلۡ',      surahNumber: 113, ayahNumber: 1, wordIndex: 1),
          MushafWord(text: 'أَعُوذُ',   surahNumber: 113, ayahNumber: 1, wordIndex: 2),
          MushafWord(text: 'بِرَبِّ',   surahNumber: 113, ayahNumber: 1, wordIndex: 3),
          MushafWord(text: 'ٱلۡفَلَقِ', surahNumber: 113, ayahNumber: 1, wordIndex: 4),
        ],
      ),
      // Al-Falaq ayah 2
      MushafLine(
        lineIndex: 9,
        words: [
          MushafWord(text: 'مِن',   surahNumber: 113, ayahNumber: 2, wordIndex: 1),
          MushafWord(text: 'شَرِّ', surahNumber: 113, ayahNumber: 2, wordIndex: 2),
          MushafWord(text: 'مَا',   surahNumber: 113, ayahNumber: 2, wordIndex: 3),
          MushafWord(text: 'خَلَقَ', surahNumber: 113, ayahNumber: 2, wordIndex: 4),
        ],
      ),
      // Al-Falaq ayah 3
      MushafLine(
        lineIndex: 10,
        words: [
          MushafWord(text: 'وَمِن',   surahNumber: 113, ayahNumber: 3, wordIndex: 1),
          MushafWord(text: 'شَرِّ',   surahNumber: 113, ayahNumber: 3, wordIndex: 2),
          MushafWord(text: 'غَاسِقٍ', surahNumber: 113, ayahNumber: 3, wordIndex: 3),
          MushafWord(text: 'إِذَا',   surahNumber: 113, ayahNumber: 3, wordIndex: 4),
          MushafWord(text: 'وَقَبَ',  surahNumber: 113, ayahNumber: 3, wordIndex: 5),
        ],
      ),
      // Al-Falaq ayah 4
      MushafLine(
        lineIndex: 11,
        words: [
          MushafWord(text: 'وَمِن',          surahNumber: 113, ayahNumber: 4, wordIndex: 1),
          MushafWord(text: 'شَرِّ',          surahNumber: 113, ayahNumber: 4, wordIndex: 2),
          MushafWord(text: 'ٱلنَّفَّٰثَٰتِ', surahNumber: 113, ayahNumber: 4, wordIndex: 3),
          MushafWord(text: 'فِي',            surahNumber: 113, ayahNumber: 4, wordIndex: 4),
          MushafWord(text: 'ٱلۡعُقَدِ',      surahNumber: 113, ayahNumber: 4, wordIndex: 5),
        ],
      ),
      // Al-Falaq ayah 5
      MushafLine(
        lineIndex: 12,
        words: [
          MushafWord(text: 'وَمِن',   surahNumber: 113, ayahNumber: 5, wordIndex: 1),
          MushafWord(text: 'شَرِّ',   surahNumber: 113, ayahNumber: 5, wordIndex: 2),
          MushafWord(text: 'حَاسِدٍ', surahNumber: 113, ayahNumber: 5, wordIndex: 3),
          MushafWord(text: 'إِذَا',   surahNumber: 113, ayahNumber: 5, wordIndex: 4),
          MushafWord(text: 'حَسَدَ',  surahNumber: 113, ayahNumber: 5, wordIndex: 5),
        ],
      ),
    ],
  );

  // ── Page 3 — An-Nas ───────────────────────────────────────────────────────

  static const _nasPage = MushafPage(
    pageNumber: 3,
    juzNumber: 30,
    lines: [
      // An-Nas surah header
      MushafLine(
        lineIndex: 0,
        type: MushafLineType.surahHeader,
        words: [
          MushafWord(text: 'سُورَةُ ٱلنَّاسِ', surahNumber: 114, ayahNumber: 0, wordIndex: 1),
        ],
      ),
      // An-Nas Basmala
      MushafLine(
        lineIndex: 1,
        type: MushafLineType.basmala,
        words: [
          MushafWord(text: 'بِسۡمِ',      surahNumber: 114, ayahNumber: 0, wordIndex: 1),
          MushafWord(text: 'ٱللَّهِ',      surahNumber: 114, ayahNumber: 0, wordIndex: 2),
          MushafWord(text: 'ٱلرَّحۡمَٰنِ', surahNumber: 114, ayahNumber: 0, wordIndex: 3),
          MushafWord(text: 'ٱلرَّحِيمِ',   surahNumber: 114, ayahNumber: 0, wordIndex: 4),
        ],
      ),
      // An-Nas ayah 1
      MushafLine(
        lineIndex: 2,
        words: [
          MushafWord(text: 'قُلۡ',     surahNumber: 114, ayahNumber: 1, wordIndex: 1),
          MushafWord(text: 'أَعُوذُ',  surahNumber: 114, ayahNumber: 1, wordIndex: 2),
          MushafWord(text: 'بِرَبِّ',  surahNumber: 114, ayahNumber: 1, wordIndex: 3),
          MushafWord(text: 'ٱلنَّاسِ', surahNumber: 114, ayahNumber: 1, wordIndex: 4),
        ],
      ),
      // An-Nas ayah 2
      MushafLine(
        lineIndex: 3,
        words: [
          MushafWord(text: 'مَلِكِ',   surahNumber: 114, ayahNumber: 2, wordIndex: 1),
          MushafWord(text: 'ٱلنَّاسِ', surahNumber: 114, ayahNumber: 2, wordIndex: 2),
        ],
      ),
      // An-Nas ayah 3
      MushafLine(
        lineIndex: 4,
        words: [
          MushafWord(text: 'إِلَٰهِ',  surahNumber: 114, ayahNumber: 3, wordIndex: 1),
          MushafWord(text: 'ٱلنَّاسِ', surahNumber: 114, ayahNumber: 3, wordIndex: 2),
        ],
      ),
      // An-Nas ayah 4
      MushafLine(
        lineIndex: 5,
        words: [
          MushafWord(text: 'مِن',          surahNumber: 114, ayahNumber: 4, wordIndex: 1),
          MushafWord(text: 'شَرِّ',        surahNumber: 114, ayahNumber: 4, wordIndex: 2),
          MushafWord(text: 'ٱلۡوَسۡوَاسِ', surahNumber: 114, ayahNumber: 4, wordIndex: 3),
          MushafWord(text: 'ٱلۡخَنَّاسِ',  surahNumber: 114, ayahNumber: 4, wordIndex: 4),
        ],
      ),
      // An-Nas ayah 5
      MushafLine(
        lineIndex: 6,
        words: [
          MushafWord(text: 'ٱلَّذِي',  surahNumber: 114, ayahNumber: 5, wordIndex: 1),
          MushafWord(text: 'يُوَسۡوِسُ', surahNumber: 114, ayahNumber: 5, wordIndex: 2),
          MushafWord(text: 'فِي',      surahNumber: 114, ayahNumber: 5, wordIndex: 3),
          MushafWord(text: 'صُدُورِ',  surahNumber: 114, ayahNumber: 5, wordIndex: 4),
          MushafWord(text: 'ٱلنَّاسِ', surahNumber: 114, ayahNumber: 5, wordIndex: 5),
        ],
      ),
      // An-Nas ayah 6
      MushafLine(
        lineIndex: 7,
        words: [
          MushafWord(text: 'مِنَ',       surahNumber: 114, ayahNumber: 6, wordIndex: 1),
          MushafWord(text: 'ٱلۡجِنَّةِ', surahNumber: 114, ayahNumber: 6, wordIndex: 2),
          MushafWord(text: 'وَٱلنَّاسِ', surahNumber: 114, ayahNumber: 6, wordIndex: 3),
        ],
      ),
    ],
  );
}

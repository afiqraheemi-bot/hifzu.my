import 'package:flutter/material.dart';
import 'package:hifzu_mobile/core/presentation/components/components.dart';
import 'package:hifzu_mobile/core/theme/hifzu_spacing.dart';
import 'package:hifzu_mobile/core/widgets/hifzu_page.dart';
import 'package:hifzu_mobile/core/widgets/quran_text.dart';

/// Developer-only fixture for manual QA of dense Uthmani combining marks.
///
/// This widget is intentionally not registered in production navigation.
/// Pump it in widget tests or mount it manually during local QA when validating
/// Quran rendering on a new Flutter engine, browser, or platform.
class QuranTypographyTestFixture extends StatelessWidget {
  const QuranTypographyTestFixture({super.key});

  static const stressStrings = [
    'قُلْ يَـٰٓأَيُّهَا ٱلْكَـٰفِرُونَ',
    'أُولَـٰئِكَ عَلَىٰ هُدًى',
    'الرَّحْمَـٰنِ الرَّحِيمِ',
    'مَالِكِ يَوْمِ الدِّينِ',
    'وَمِن شَرِّ غَاسِقٍ إِذَا وَقَبَ',
    'إِنَّآ أَعْطَيْنَـٰكَ ٱلْكَوْثَرَ',
  ];

  @override
  Widget build(BuildContext context) {
    return HifzuPage(
      maxWidth: 720,
      child: ListView.separated(
        padding: HifzuPageInsets.list,
        itemCount: stressStrings.length,
        separatorBuilder: (_, _) => const SizedBox(height: HifzuSpacing.md),
        itemBuilder: (context, index) => HifzuCard(
          child: QuranText(stressStrings[index], textAlign: TextAlign.center),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hifzu_mobile/core/theme/hifzu_palette.dart';
import 'package:hifzu_mobile/core/widgets/async_value_view.dart';
import 'package:hifzu_mobile/features/auth/presentation/widgets/auth_ui.dart';
import 'package:hifzu_mobile/features/hafazan/application/hafazan_providers.dart';
import 'package:hifzu_mobile/features/hafazan/domain/entities/quran.dart';

class QuranBrowserPage extends ConsumerWidget {
  const QuranBrowserPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Quran Browser')),
      body: AuthBackground(
        child: SafeArea(
          top: false,
          child: AsyncValueView(
            value: ref.watch(surahsProvider),
            onRetry: () => ref.invalidate(surahsProvider),
            data: (surahs) => ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              itemCount: surahs.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) => _SurahTile(
                surah: surahs[index],
                onTap: () => context.push(
                  '/quran/surahs/${surahs[index].id}',
                  extra: surahs[index],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SurahTile extends StatelessWidget {
  const _SurahTile({required this.surah, required this.onTap});

  final Surah surah;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: ListTile(
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: HifzuPalette.softPurple,
          foregroundColor: HifzuPalette.deepPurple,
          child: Text(
            '${surah.number}',
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
        title: Text(
          surah.name,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        subtitle: Text('${surah.ayahCount} ayahs'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              surah.nameArabic,
              textDirection: TextDirection.rtl,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: HifzuPalette.deepPurple,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.chevron_right),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hifzu_mobile/core/presentation/components/components.dart';
import 'package:hifzu_mobile/core/theme/hifzu_palette.dart';
import 'package:hifzu_mobile/core/theme/hifzu_theme.dart';

Widget _app(Widget child) {
  return MaterialApp(
    theme: hifzuLightTheme,
    home: Scaffold(body: Center(child: child)),
  );
}

void main() {
  group('HIFZU Component Library V2', () {
    testWidgets('HifzuButton supports variants, icons, loading and disabled', (
      tester,
    ) async {
      var tapped = 0;
      await tester.pumpWidget(
        _app(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              HifzuButton.primary(
                label: 'Mula',
                icon: const Icon(Icons.play_arrow_rounded),
                onPressed: () => tapped++,
              ),
              HifzuButton.secondary(label: 'Kedua', onPressed: () {}),
              HifzuButton.outline(label: 'Garis', onPressed: () {}),
              HifzuButton.ghost(label: 'Senya', onPressed: () {}),
              HifzuButton.danger(label: 'Padam', onPressed: () {}),
              const HifzuButton.primary(
                label: 'Memuatkan',
                onPressed: null,
                isLoading: true,
              ),
            ],
          ),
        ),
      );

      expect(find.text('Mula'), findsOneWidget);
      expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);
      expect(find.byType(HifzuLoadingIndicator), findsOneWidget);

      await tester.tap(find.text('Mula'));
      expect(tapped, 1);

      await tester.tap(find.byType(HifzuLoadingIndicator), warnIfMissed: false);
      expect(tapped, 1);
    });

    testWidgets('HifzuCard renders variants and tappable state', (
      tester,
    ) async {
      var tapped = false;
      await tester.pumpWidget(
        _app(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const HifzuCard(child: Text('Default card')),
              const HifzuCard.elevated(child: Text('Elevated card')),
              const HifzuCard.hero(child: Text('Hero card')),
              HifzuCard.soft(
                semanticLabel: 'Soft card action',
                onTap: () => tapped = true,
                child: const Text('Soft card'),
              ),
            ],
          ),
        ),
      );

      expect(find.text('Default card'), findsOneWidget);
      expect(find.text('Hero card'), findsOneWidget);
      await tester.tap(find.text('Soft card'));
      expect(tapped, isTrue);
    });

    testWidgets('headers, badges and chips render selectable states', (
      tester,
    ) async {
      var selected = false;
      await tester.pumpWidget(
        _app(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              HifzuSectionHeader(
                title: 'Misi aktif',
                subtitle: 'Teruskan hafazan anda',
                trailing: TextButton(
                  onPressed: () {},
                  child: const Text('Lihat'),
                ),
              ),
              const Wrap(
                children: [
                  HifzuBadge(label: 'Selesai', tone: HifzuBadgeTone.success),
                  HifzuBadge(
                    label: 'Perlu semak',
                    tone: HifzuBadgeTone.warning,
                  ),
                  HifzuBadge(label: 'Ralat', tone: HifzuBadgeTone.danger),
                  HifzuBadge(label: 'Info', tone: HifzuBadgeTone.info),
                  HifzuBadge(label: 'Khas', tone: HifzuBadgeTone.gold),
                ],
              ),
              HifzuChip(
                label: 'Dipilih',
                selected: true,
                onSelected: (value) => selected = value,
              ),
              const HifzuChip(label: 'Tidak aktif', disabled: true),
            ],
          ),
        ),
      );

      expect(find.text('Misi aktif'), findsOneWidget);
      expect(find.text('Teruskan hafazan anda'), findsOneWidget);
      expect(find.text('Khas'), findsOneWidget);

      await tester.tap(find.text('Dipilih'));
      expect(selected, isFalse);
    });

    testWidgets('loading indicator and empty state render branded feedback', (
      tester,
    ) async {
      var ctaTapped = false;
      await tester.pumpWidget(
        _app(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const HifzuLoadingIndicator(semanticLabel: 'Sedang memuatkan'),
              HifzuEmptyState(
                icon: Icons.auto_stories_rounded,
                title: 'Belum ada misi',
                body: 'Cipta misi hafazan pertama untuk bermula.',
                ctaLabel: 'Cipta Misi',
                onCtaPressed: () => ctaTapped = true,
              ),
            ],
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Belum ada misi'), findsOneWidget);
      await tester.tap(find.text('Cipta Misi'));
      expect(ctaTapped, isTrue);
    });

    testWidgets('dialog and bottom sheet containers render actions', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              HifzuDialog(
                title: 'Keluar sesi?',
                body: 'Kemajuan akan disimpan.',
                cancelLabel: 'Batal',
                confirmLabel: 'Keluar',
                tone: HifzuDialogTone.warning,
                onConfirm: () {},
              ),
              HifzuBottomSheet(
                title: 'Pilih Pelajar',
                body: const Text('Afiq'),
                actions: [
                  HifzuButton.outline(
                    label: 'Tambah pelajar',
                    onPressed: () {},
                  ),
                ],
              ),
            ],
          ),
        ),
      );

      expect(find.text('Keluar sesi?'), findsOneWidget);
      expect(find.text('Pilih Pelajar'), findsOneWidget);
      expect(find.text('Tambah pelajar'), findsOneWidget);
    });

    testWidgets('progress ring and avatar expose values', (tester) async {
      await tester.pumpWidget(
        _app(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: const [
              HifzuProgressRing(
                percentage: 72,
                semanticLabel: 'Kemajuan hafazan',
              ),
              HifzuStudentAvatar(name: 'Afiq Rahim', selected: true),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('72%'), findsOneWidget);
      expect(find.text('AR'), findsOneWidget);

      final ring = tester.widget<CircularProgressIndicator>(
        find.byType(CircularProgressIndicator),
      );
      expect(ring.backgroundColor, HifzuPalette.softPurple);
    });
  });
}

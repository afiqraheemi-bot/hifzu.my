import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hifzu_mobile/app/router/app_routes.dart';
import 'package:hifzu_mobile/core/presentation/components/components.dart';
import 'package:hifzu_mobile/core/widgets/quran_text.dart';
import 'package:hifzu_mobile/features/hafazan/application/hafazan_providers.dart';
import 'package:hifzu_mobile/features/hafazan/domain/entities/quran.dart';
import 'package:hifzu_mobile/features/live_recitation/domain/models/live_recitation_args.dart';
import 'package:hifzu_mobile/features/live_recitation/presentation/pages/live_recitation_page.dart';
import 'package:hifzu_mobile/features/mutalaah/presentation/pages/mutalaah_page.dart';
import 'package:hifzu_mobile/features/mutalaah/presentation/pages/mutalaah_read_page.dart';

void main() {
  testWidgets('Mutalaah shows Juz navigation and filters surahs', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          surahsProvider.overrideWith(
            (ref) async => const [_fatihah, _naba, _nas],
          ),
        ],
        child: const MaterialApp(home: MutalaahPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Mutalaah'), findsWidgets);
    expect(find.text('Navigasi Juz'), findsOneWidget);
    expect(find.text('Pilih Surah'), findsOneWidget);
    expect(find.text('Al-Fatihah'), findsOneWidget);
    expect(find.text('An-Naba'), findsOneWidget);

    final juzScroller = find.byWidgetPredicate(
      (widget) =>
          widget is Scrollable && widget.axisDirection == AxisDirection.right,
    );
    await tester.scrollUntilVisible(
      find.text('Juz 30'),
      400,
      scrollable: juzScroller,
    );
    await tester.tap(find.text('Juz 30'));
    await tester.pumpAndSettle();

    expect(find.text('Juz 30'), findsWidgets);
    expect(find.text('Al-Fatihah'), findsNothing);
    expect(find.text('An-Naba'), findsOneWidget);
    expect(find.text('An-Nas'), findsOneWidget);
  });

  testWidgets('Mutalaah reader renders QuranText only without translation', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          surahAyahsProvider.overrideWith(
            (ref, surah) async => const [
              Ayah(
                id: 'ayah-1',
                number: 1,
                text: 'قُلْ هُوَ ٱللَّهُ أَحَدٌ',
                translation: 'Say, He is Allah, One',
              ),
            ],
          ),
        ],
        child: const MaterialApp(
          home: MutalaahReadPage(surahId: 'surah-112', surah: _ikhlas),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(QuranText), findsWidgets);
    expect(find.text('Say, He is Allah, One'), findsNothing);
    expect(find.text('Pilih Sasaran Hafazan'), findsOneWidget);
    expect(find.text('Baca dengan AI'), findsOneWidget);
  });

  testWidgets('Mutalaah AI CTA uses the standard button component', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          surahAyahsProvider.overrideWith(
            (ref, surah) async => const [
              Ayah(id: 'ayah-1', number: 1, text: 'قُلْ هُوَ ٱللَّهُ أَحَدٌ'),
            ],
          ),
        ],
        child: MaterialApp.router(routerConfig: _mutalaahLiveRouter()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Baca dengan AI'), findsOneWidget);
    expect(find.widgetWithText(HifzuButton, 'Baca dengan AI'), findsOneWidget);
  });

  testWidgets('Mutalaah passes target ayah data to LiveRecitationPage', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          surahAyahsProvider.overrideWith(
            (ref, surah) async => const [
              Ayah(id: 'ayah-1', number: 1, text: 'قُلْ هُوَ ٱللَّهُ أَحَدٌ'),
            ],
          ),
        ],
        child: MaterialApp.router(routerConfig: _mutalaahLiveRouter()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Baca dengan AI'));
    await tester.pumpAndSettle();

    expect(find.text('Live Recitation Route'), findsOneWidget);
    expect(find.text('قُلْ هُوَ ٱللَّهُ أَحَدٌ'), findsOneWidget);
    expect(find.text('Al-Ikhlas'), findsOneWidget);
    expect(find.text('Ayah 1'), findsOneWidget);
    expect(find.text('mutalaah'), findsOneWidget);
    expect(find.text('Has next false'), findsOneWidget);
  });

  testWidgets('Mutalaah live next result opens the next ayah', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          surahAyahsProvider.overrideWith(
            (ref, surah) async => const [
              Ayah(id: 'ayah-1', number: 1, text: 'قُلْ هُوَ ٱللَّهُ أَحَدٌ'),
              Ayah(id: 'ayah-2', number: 2, text: 'ٱللَّهُ ٱلصَّمَدُ'),
            ],
          ),
        ],
        child: MaterialApp.router(
          routerConfig: _mutalaahLiveRouter(
            livePopsWithResults: ['${LiveRecitationPage.nextResultPrefix}94'],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Baca dengan AI').first);
    await tester.pumpAndSettle();

    expect(find.text('Live Recitation Route'), findsOneWidget);
    expect(find.text('ٱللَّهُ ٱلصَّمَدُ'), findsOneWidget);
    expect(find.text('Ayah 2'), findsOneWidget);
    expect(find.text('Has next false'), findsOneWidget);
  });

  testWidgets('Mutalaah AI CTA opens the tapped ayah', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          surahAyahsProvider.overrideWith(
            (ref, surah) async => const [
              Ayah(id: 'ayah-1', number: 1, text: 'قُلْ هُوَ ٱللَّهُ أَحَدٌ'),
              Ayah(id: 'ayah-2', number: 2, text: 'ٱللَّهُ ٱلصَّمَدُ'),
            ],
          ),
        ],
        child: MaterialApp.router(routerConfig: _mutalaahLiveRouter()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.dragUntilVisible(
      find.byKey(const ValueKey('mutalaah-ai-ayah-2')),
      find.byType(Scrollable).first,
      const Offset(0, -360),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('mutalaah-ai-ayah-2')));
    await tester.pumpAndSettle();

    expect(find.text('Live Recitation Route'), findsOneWidget);
    expect(find.text('ٱللَّهُ ٱلصَّمَدُ'), findsOneWidget);
    expect(find.text('Ayah 2'), findsOneWidget);
    expect(find.text('Has next false'), findsOneWidget);
  });

  testWidgets('Mutalaah reader close exits directly to Home', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          surahAyahsProvider.overrideWith(
            (ref, surah) async => const [
              Ayah(id: 'ayah-1', number: 1, text: 'قُلْ هُوَ ٱللَّهُ أَحَدٌ'),
            ],
          ),
        ],
        child: MaterialApp.router(routerConfig: _mutalaahLiveRouter()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Kembali'));
    await tester.pumpAndSettle();

    expect(find.text('Dashboard Home'), findsOneWidget);
    expect(find.byType(MutalaahReadPage), findsNothing);
  });

  testWidgets('Mutalaah reader close returns to previous page when pushed', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          surahAyahsProvider.overrideWith(
            (ref, surah) async => const [
              Ayah(id: 'ayah-1', number: 1, text: 'قُلْ هُوَ ٱللَّهُ أَحَدٌ'),
            ],
          ),
        ],
        child: MaterialApp.router(
          routerConfig: _mutalaahLiveRouter(initialLocation: '/parent'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open Mutalaah'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Kembali'));
    await tester.pumpAndSettle();

    expect(find.text('Mutalaah Parent'), findsOneWidget);
    expect(find.byType(MutalaahReadPage), findsNothing);
    expect(find.text('Dashboard Home'), findsNothing);
  });
}

GoRouter _mutalaahLiveRouter({
  String initialLocation = '/',
  List<String>? livePopsWithResults,
}) {
  final queuedResults = [...?livePopsWithResults];
  return GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: '/parent',
        builder: (context, _) => Scaffold(
          body: Column(
            children: [
              const Text('Mutalaah Parent'),
              ElevatedButton(
                onPressed: () => context.push('/read'),
                child: const Text('Open Mutalaah'),
              ),
            ],
          ),
        ),
      ),
      GoRoute(
        path: '/',
        builder: (_, _) =>
            const MutalaahReadPage(surahId: 'surah-112', surah: _ikhlas),
      ),
      GoRoute(
        path: '/read',
        builder: (_, _) =>
            const MutalaahReadPage(surahId: 'surah-112', surah: _ikhlas),
      ),
      GoRoute(
        path: AppRoutes.liveRecitation,
        builder: (context, state) {
          if (queuedResults.isNotEmpty) {
            final result = queuedResults.removeAt(0);
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (context.mounted) context.pop(result);
            });
            return const SizedBox.shrink();
          }
          final extra = LiveRecitationArgs.fromExtra(state.extra);
          return Scaffold(
            body: Column(
              children: [
                const Text('Live Recitation Route'),
                Text(extra.targetText),
                Text(extra.surahName ?? ''),
                Text('Ayah ${extra.ayahNumber}'),
                Text(extra.mode.name),
                Text('Has next ${extra.hasNextAyah}'),
              ],
            ),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.dashboard,
        builder: (_, _) => const Scaffold(body: Text('Dashboard Home')),
      ),
    ],
  );
}

const _fatihah = Surah(
  id: 'surah-1',
  number: 1,
  nameArabic: 'الفاتحة',
  name: 'Al-Fatihah',
  ayahCount: 7,
);

const _naba = Surah(
  id: 'surah-78',
  number: 78,
  nameArabic: 'النبأ',
  name: 'An-Naba',
  ayahCount: 40,
);

const _nas = Surah(
  id: 'surah-114',
  number: 114,
  nameArabic: 'الناس',
  name: 'An-Nas',
  ayahCount: 6,
);

const _ikhlas = Surah(
  id: 'surah-112',
  number: 112,
  nameArabic: 'الإخلاص',
  name: 'Al-Ikhlas',
  ayahCount: 4,
);

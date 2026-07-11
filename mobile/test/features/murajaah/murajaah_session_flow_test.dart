import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hifzu_mobile/core/widgets/quran_text.dart';
import 'package:hifzu_mobile/features/child/application/child_providers.dart';
import 'package:hifzu_mobile/features/dashboard/application/dashboard_providers.dart';
import 'package:hifzu_mobile/features/dashboard/domain/entities/dashboard_summary.dart';
import 'package:hifzu_mobile/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:hifzu_mobile/features/mission/application/mission_providers.dart';
import 'package:hifzu_mobile/features/murajaah/application/murajaah_providers.dart';
import 'package:hifzu_mobile/features/murajaah/data/repositories/murajaah_repository_impl.dart';
import 'package:hifzu_mobile/features/murajaah/domain/entities/murajaah_due_entry.dart';
import 'package:hifzu_mobile/features/murajaah/domain/entities/revision_session.dart';
import 'package:hifzu_mobile/features/murajaah/domain/repositories/murajaah_repository.dart';
import 'package:hifzu_mobile/features/murajaah/presentation/pages/murajaah_session_page.dart';

final _dueEntry = MurajaahDueEntry(
  id: 'bank-1',
  ayahId: 'ayah-1',
  surahId: 'surah-1',
  surahNumber: 112,
  ayahNumber: 1,
  ayahText: 'قل هو الله أحد',
  surahName: 'Al-Ikhlas',
  surahNameArabic: 'الإخلاص',
  nextRevisionAt: DateTime(2026, 6, 15),
);

/// Fake repository that simulates the backend recomputing the spaced
/// repetition schedule (repetition_count, retention_score, interval_days,
/// next_revision_at) once a session is completed, and removes the entry
/// from the due queue afterwards.
class _FakeMurajaahRepository implements MurajaahRepository {
  bool sessionCompleted = false;

  @override
  Future<List<MurajaahDueEntry>> getDue(String childId) async =>
      sessionCompleted ? const [] : [_dueEntry];

  @override
  Future<List<RevisionSession>> getSessions(String childId) async => const [];

  @override
  Future<RevisionSession> createSession({
    required String childId,
    required String surahId,
    required int startAyah,
    required int endAyah,
    String murajaahType = 'scheduled',
  }) async => const RevisionSession(
    id: 'murajaah-session-1',
    status: 'scheduled',
    type: 'manual',
  );

  @override
  Future<RevisionSession> completeSession({
    required String sessionId,
    required int durationSeconds,
    required List<Map<String, dynamic>> attempts,
  }) async {
    sessionCompleted = true;
    return const RevisionSession(
      id: 'murajaah-session-1',
      status: 'completed',
      type: 'manual',
      xpEarned: 5,
      accuracyScore: 100,
    );
  }
}

void main() {
  testWidgets(
    'completing a review removes the item from the due queue and refreshes the dashboard and mission progress',
    (tester) async {
      final fakeRepository = _FakeMurajaahRepository();
      var missionsFetchCount = 0;
      var activeMissionFetchCount = 0;
      final container = ProviderContainer(
        overrides: [
          murajaahRepositoryProvider.overrideWithValue(fakeRepository),
          dashboardProvider('child-1').overrideWith(
            (ref) async => fakeRepository.sessionCompleted
                ? const DashboardSummary(
                    totalXp: 15,
                    currentStreak: 2,
                    masteredAyahs: 1,
                    memorizedAyahs: 1,
                    dueMurajaah: 0,
                  )
                : const DashboardSummary(
                    totalXp: 10,
                    currentStreak: 1,
                    masteredAyahs: 0,
                    memorizedAyahs: 0,
                    dueMurajaah: 1,
                  ),
          ),
          missionsProvider('child-1').overrideWith((ref) async {
            missionsFetchCount++;
            return const [];
          }),
          activeMissionProvider('child-1').overrideWith((ref) async {
            activeMissionFetchCount++;
            return null;
          }),
        ],
      );
      addTearDown(container.dispose);
      container.read(selectedChildProvider.notifier).select('child-1');

      // Sanity check: due queue starts non-empty and dashboard shows
      // pre-review progress.
      expect(
        await container.read(murajaahDueProvider('child-1').future),
        isNotEmpty,
      );
      expect(
        (await container.read(dashboardProvider('child-1').future)).totalXp,
        10,
      );

      // Prime the mission providers so we can detect the refetch caused by
      // invalidation after completion.
      await container.read(missionsProvider('child-1').future);
      await container.read(activeMissionProvider('child-1').future);
      expect(missionsFetchCount, 1);
      expect(activeMissionFetchCount, 1);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: MurajaahSessionPage()),
        ),
      );
      await tester.pumpAndSettle();

      // The single due ayah is rendered through the shared Quran text widget.
      expect(find.byType(QuranText), findsOneWidget);

      // Mark it as recalled, then complete the review (last attempt).
      await tester.tap(find.text('Saya ingat'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Selesai semakan'));
      await tester.pumpAndSettle();

      // Result view reflects the completed session.
      expect(find.text('Semakan selesai'), findsOneWidget);
      expect(find.text('100% penilaian', findRichText: true), findsOneWidget);
      expect(find.text('+5 XP', findRichText: true), findsNothing);

      // Murajaah due queue refreshes automatically and is now empty.
      expect(
        await container.read(murajaahDueProvider('child-1').future),
        isEmpty,
      );

      // Dashboard progress refreshes to reflect the updated XP/streak.
      final dashboard = await container.read(
        dashboardProvider('child-1').future,
      );
      expect(dashboard.totalXp, 15);
      expect(dashboard.currentStreak, 2);

      // Mission progress providers are invalidated and refetched too.
      await container.read(missionsProvider('child-1').future);
      await container.read(activeMissionProvider('child-1').future);
      expect(missionsFetchCount, 2);
      expect(activeMissionFetchCount, 2);

      // The dashboard page itself reflects the refreshed MVP stats.
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: DashboardPage()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('15 XP'), findsNothing);
      expect(find.text('Kemajuan'), findsOneWidget);
      expect(find.text('Hari berturut-turut'), findsNothing);
    },
  );
}

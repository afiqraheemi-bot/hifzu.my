import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hifzu_mobile/app/app.dart';
import 'package:hifzu_mobile/core/storage/token_storage.dart';
import 'package:hifzu_mobile/core/widgets/quran_text.dart';
import 'package:hifzu_mobile/features/auth/application/auth_controller.dart';
import 'package:hifzu_mobile/features/auth/domain/entities/auth_session.dart';
import 'package:hifzu_mobile/features/bank_hafazan/data/repositories/bank_hafazan_repository_impl.dart';
import 'package:hifzu_mobile/features/bank_hafazan/domain/entities/bank_entry.dart';
import 'package:hifzu_mobile/features/bank_hafazan/domain/repositories/bank_hafazan_repository.dart';
import 'package:hifzu_mobile/features/child/application/child_providers.dart';
import 'package:hifzu_mobile/features/child/domain/entities/child.dart';
import 'package:hifzu_mobile/features/dashboard/data/repositories/dashboard_repository_impl.dart';
import 'package:hifzu_mobile/features/dashboard/domain/entities/dashboard_summary.dart';
import 'package:hifzu_mobile/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:hifzu_mobile/features/hafazan/data/repositories/hafazan_repository_impl.dart';
import 'package:hifzu_mobile/features/hafazan/domain/entities/hafazan_session.dart';
import 'package:hifzu_mobile/features/hafazan/domain/entities/quran.dart';
import 'package:hifzu_mobile/features/hafazan/domain/repositories/hafazan_repository.dart';
import 'package:hifzu_mobile/features/mission/data/repositories/mission_repository_impl.dart';
import 'package:hifzu_mobile/features/mission/domain/entities/mission.dart';
import 'package:hifzu_mobile/features/mission/domain/entities/mission_surah_option.dart';
import 'package:hifzu_mobile/features/mission/domain/repositories/mission_repository.dart';
import 'package:hifzu_mobile/features/murajaah/data/repositories/murajaah_repository_impl.dart';
import 'package:hifzu_mobile/features/murajaah/domain/entities/murajaah_due_entry.dart';
import 'package:hifzu_mobile/features/murajaah/domain/entities/revision_session.dart';
import 'package:hifzu_mobile/features/murajaah/domain/repositories/murajaah_repository.dart';

const _child = Child(
  id: 'child-1',
  name: 'Aisyah',
  totalXp: 0,
  learningLevel: 'beginner',
);
const _surah = Surah(
  id: 'surah-114',
  number: 114,
  nameArabic: 'الناس',
  name: 'An-Nas',
  ayahCount: 6,
);
const _ayah = Ayah(id: 'ayah-1', number: 1, text: 'قل أعوذ برب الناس');

/// No-op token storage so FlutterSecureStorage platform channel is never hit.
class _FakeTokenStorage implements TokenStorage {
  @override
  Future<String?> readAccessToken() async => null;
  @override
  Future<void> writeAccessToken(String token) async {}
  @override
  Future<void> clearAccessToken() async {}
  @override
  Future<String?> readSelectedChildId() async => null;
  @override
  Future<void> writeSelectedChildId(String id) async {}
  @override
  Future<void> clearSelectedChildId() async {}
}

class _AuthenticatedController extends AuthController {
  @override
  Future<AuthState> build() async => const AuthState(
    user: AuthUser(id: 'user-1', name: 'Parent', email: 'parent@example.com'),
  );
}

class _JourneyState {
  Mission? mission;
  final bank = <BankEntry>[];
}

class _FakeMissionRepository implements MissionRepository {
  _FakeMissionRepository(this.state);
  final _JourneyState state;

  @override
  Future<Mission> createMission({
    required String childId,
    required String surahId,
    required String surahName,
    required int startAyah,
    required int endAyah,
    DateTime? dueDate,
  }) async {
    state.mission = Mission(
      id: 'mission-1',
      title: 'Misi $surahName Ayah $startAyah-$endAyah',
      status: 'active',
      dueDate: dueDate,
      surahs: [
        MissionSurah(
          surahId: surahId,
          startAyah: startAyah,
          endAyah: endAyah,
          name: surahName,
        ),
      ],
    );
    return state.mission!;
  }

  @override
  Future<Mission?> getActiveMission(String childId) async =>
      state.mission?.status == 'active' ? state.mission : null;

  @override
  Future<List<Mission>> getMissions(String childId) async =>
      state.mission == null ? const [] : [state.mission!];

  @override
  Future<List<MissionSurahOption>> getSurahAvailability(String childId) async =>
      const [
        MissionSurahOption(surah: _surah, status: MissionSurahStatus.available),
      ];

  @override
  Future<Mission> startMission({
    required String childId,
    required String missionId,
  }) async => state.mission!;
}

class _FakeHafazanRepository implements HafazanRepository {
  _FakeHafazanRepository(this.state);
  final _JourneyState state;

  @override
  Future<HafazanSession> completeSession({
    required String sessionId,
    required int durationSeconds,
    required List<Map<String, dynamic>> attempts,
  }) async {
    final mission = state.mission!;
    state.mission = Mission(
      id: mission.id,
      title: mission.title,
      status: 'completed',
      dueDate: mission.dueDate,
      surahs: mission.surahs,
    );
    state.bank.add(
      BankEntry(
        id: 'bank-1',
        status: 'memorized',
        ayahId: _ayah.id,
        surahId: _surah.id,
        surahNumber: _surah.number,
        surahAyahCount: _surah.ayahCount,
        ayahNumber: _ayah.number,
        ayahText: _ayah.text,
        surahName: _surah.name,
        surahNameArabic: _surah.nameArabic,
        nextRevisionAt: DateTime(2026, 6, 16),
      ),
    );
    return const HafazanSession(
      id: 'session-1',
      status: 'completed',
      xpEarned: 10,
      startAyah: 1,
      endAyah: 1,
      repetitions: 1,
      accuracyScore: 100,
    );
  }

  @override
  Future<List<Ayah>> getAyahs({
    required String surahId,
    required int from,
    required int to,
  }) async => const [_ayah];

  @override
  Future<List<Surah>> getSurahs() async => const [_surah];

  @override
  Future<HafazanSession> startSession({
    required String childId,
    required String missionId,
    required String surahId,
    required int startAyah,
    required int endAyah,
  }) async => HafazanSession(
    id: 'session-1',
    status: 'in_progress',
    xpEarned: 0,
    startAyah: startAyah,
    endAyah: endAyah,
    repetitions: 0,
  );
}

class _FakeBankRepository implements BankHafazanRepository {
  _FakeBankRepository(this.state);
  final _JourneyState state;

  @override
  Future<List<BankEntry>> getEntries(String childId) async => state.bank;
}

class _FakeDashboardRepository implements DashboardRepository {
  _FakeDashboardRepository(this.state);
  final _JourneyState state;

  @override
  Future<DashboardSummary> getDashboard(String childId) async =>
      DashboardSummary(
        totalXp: state.bank.isEmpty ? 0 : 10,
        currentStreak: state.bank.isEmpty ? 0 : 1,
        masteredAyahs: 0,
        memorizedAyahs: state.bank.length,
        dueMurajaah: 0,
      );
}

class _FakeMurajaahRepository implements MurajaahRepository {
  @override
  Future<RevisionSession> completeSession({
    required String sessionId,
    required int durationSeconds,
    required List<Map<String, dynamic>> attempts,
  }) => throw UnimplementedError();

  @override
  Future<RevisionSession> createSession({
    required String childId,
    required String surahId,
    required int startAyah,
    required int endAyah,
    String murajaahType = 'scheduled',
  }) => throw UnimplementedError();

  @override
  Future<List<MurajaahDueEntry>> getDue(String childId) async => const [];

  @override
  Future<List<RevisionSession>> getSessions(String childId) async => const [];
}

void main() {
  testWidgets(
    'child selection opens learner shell and mission completion reaches the bank',
    (tester) async {
      tester.view.physicalSize = const Size(1000, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final journey = _JourneyState();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authControllerProvider.overrideWith(_AuthenticatedController.new),
            tokenStorageProvider.overrideWithValue(_FakeTokenStorage()),
            childrenProvider.overrideWith((ref) async => const [_child]),
            missionRepositoryProvider.overrideWithValue(
              _FakeMissionRepository(journey),
            ),
            hafazanRepositoryProvider.overrideWithValue(
              _FakeHafazanRepository(journey),
            ),
            bankHafazanRepositoryProvider.overrideWithValue(
              _FakeBankRepository(journey),
            ),
            dashboardRepositoryProvider.overrideWithValue(
              _FakeDashboardRepository(journey),
            ),
            murajaahRepositoryProvider.overrideWithValue(
              _FakeMurajaahRepository(),
            ),
          ],
          child: const HifzuApp(),
        ),
      );
      // ChildPage auto-selects the first child and redirects to Dashboard.
      await tester.pumpAndSettle();

      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Hafazan'), findsWidgets);
      expect(find.text('Murajaah'), findsWidgets);
      expect(find.text('Profile'), findsOneWidget);
      expect(find.byType(NavigationDestination), findsNWidgets(4));
      expect(find.text('Aisyah'), findsOneWidget);
      expect(find.text('Mutalaah'), findsOneWidget);
      expect(find.text('Baca sambil melihat Mushaf'), findsOneWidget);
      expect(find.text('Hafazan'), findsWidgets);
      expect(find.text('Murajaah'), findsWidgets);
      expect(find.text('Belum ada sasaran aktif'), findsOneWidget);
      expect(find.text('Kemajuan terkini'), findsOneWidget);
      expect(find.text('Misi aktif'), findsNothing);
      expect(find.text('Murajaah hari ini'), findsNothing);
      expect(find.text('Al-Quran'), findsNothing);
      expect(find.text('Hafazan Hari Ini'), findsNothing);
      expect(find.text('Lihat semua 114 surah'), findsNothing);

      await tester.tap(find.text('Mutalaah').first);
      await tester.pumpAndSettle();
      expect(find.text('Navigasi Juz'), findsOneWidget);
      expect(find.text('An-Nas'), findsOneWidget);
      expect(find.text('6 ayat'), findsOneWidget);
      expect(find.byType(QuranText), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Al-Quran'), findsNothing);
      expect(find.text('Home'), findsOneWidget);

      await tester.tap(find.text('Hafazan').last);
      await tester.pumpAndSettle();
      expect(find.text('Belum ada misi hafazan aktif'), findsOneWidget);

      await tester.tap(find.text('Misi Baharu'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byType(DropdownButtonFormField<MissionSurahOption>),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('114. An-Nas').last);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Ayat akhir'),
        '1',
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Cipta misi hafazan'));
      await tester.pumpAndSettle();

      expect(find.text('An-Nas'), findsOneWidget);
      expect(find.text('Ayah 1-1'), findsOneWidget);

      await tester.tap(find.text('Mulakan hafazan'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Saya ingat'));
      await tester.pump();
      await tester.tap(find.text('Selesai Hafazan'));
      await tester.pumpAndSettle();

      expect(find.text('Sesi selesai'), findsOneWidget);
      await tester.tap(find.text('Lihat Senarai Hafalan'));
      await tester.pumpAndSettle();

      expect(find.text('An-Nas'), findsOneWidget);
      expect(find.text('1/6 ayat · Ayah 1'), findsOneWidget);

      await tester.tap(find.text('Hafazan'));
      await tester.pumpAndSettle();
      expect(find.text('Belum ada misi hafazan aktif'), findsOneWidget);

      await tester.tap(find.text('Murajaah'));
      await tester.pumpAndSettle();
      expect(find.text('An-Nas'), findsOneWidget);
      expect(find.byType(TabBar), findsNothing);

      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      expect(find.text('Tukar pelajar'), findsOneWidget);
      expect(find.byTooltip('Profile'), findsNothing);
    },
  );
}

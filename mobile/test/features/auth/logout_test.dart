import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hifzu_mobile/app/app.dart';
import 'package:hifzu_mobile/core/storage/token_storage.dart';
import 'package:hifzu_mobile/features/auth/application/auth_controller.dart';
import 'package:hifzu_mobile/features/auth/domain/entities/auth_session.dart';
import 'package:hifzu_mobile/features/bank_hafazan/application/bank_hafazan_providers.dart';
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
import 'package:hifzu_mobile/features/mission/application/mission_providers.dart';
import 'package:hifzu_mobile/features/mission/data/repositories/mission_repository_impl.dart';
import 'package:hifzu_mobile/features/mission/domain/entities/mission.dart';
import 'package:hifzu_mobile/features/mission/domain/entities/mission_surah_option.dart';
import 'package:hifzu_mobile/features/mission/domain/repositories/mission_repository.dart';
import 'package:hifzu_mobile/features/murajaah/data/repositories/murajaah_repository_impl.dart';
import 'package:hifzu_mobile/features/murajaah/domain/entities/murajaah_due_entry.dart';
import 'package:hifzu_mobile/features/murajaah/domain/entities/revision_session.dart';
import 'package:hifzu_mobile/features/murajaah/domain/repositories/murajaah_repository.dart';
import 'package:hifzu_mobile/features/profile/presentation/pages/profile_page.dart';

// ---------------------------------------------------------------------------
// Fakes shared across tests
// ---------------------------------------------------------------------------

const _user = AuthUser(id: 'u1', name: 'Ibu Aisyah', email: 'ibu@example.com');
const _child = Child(
  id: 'child-1',
  name: 'Aisyah',
  totalXp: 0,
  learningLevel: 'beginner',
);

class _FakeTokenStorage implements TokenStorage {
  @override
  Future<String?> readAccessToken() async => 'token';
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

/// Starts authenticated; logout() clears state without hitting the network.
class _FakeAuthController extends AuthController {
  bool logoutCalled = false;

  @override
  Future<AuthState> build() async => const AuthState(user: _user);

  @override
  Future<void> logout() async {
    logoutCalled = true;
    state = const AsyncData(AuthState());
  }
}

class _FakeMissionRepository implements MissionRepository {
  @override
  Future<Mission> createMission({
    required String childId,
    required String surahId,
    required String surahName,
    required int startAyah,
    required int endAyah,
    DateTime? dueDate,
  }) => throw UnimplementedError();
  @override
  Future<Mission?> getActiveMission(String childId) async => null;
  @override
  Future<List<Mission>> getMissions(String childId) async => const [];
  @override
  Future<List<MissionSurahOption>> getSurahAvailability(String childId) async =>
      const [];
  @override
  Future<Mission> startMission({
    required String childId,
    required String missionId,
  }) => throw UnimplementedError();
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

// ---------------------------------------------------------------------------
// Tests
// ---------------------------------------------------------------------------

void main() {
  testWidgets('Profile page renders Log Keluar button', (tester) async {
    tester.view.physicalSize = const Size(1000, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = _FakeAuthController();
    final container = ProviderContainer(
      overrides: [
        authControllerProvider.overrideWith(() => controller),
        tokenStorageProvider.overrideWithValue(_FakeTokenStorage()),
        childrenProvider.overrideWith((ref) async => const [_child]),
        selectedChildProvider.overrideWith(() => SelectedChildController()),
        bankEntriesProvider(_child.id).overrideWith((ref) async => const []),
        activeMissionProvider(_child.id).overrideWith((ref) async => null),
      ],
    );
    addTearDown(container.dispose);
    container.read(selectedChildProvider.notifier).select(_child.id);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: ProfilePage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Log Keluar'), findsOneWidget);
    expect(find.text(_user.name), findsOneWidget);
    expect(find.text(_user.email), findsOneWidget);
    expect(find.text('Pemula'), findsNothing);
    expect(find.text('beginner'), findsNothing);
    expect(find.text('Profil Tahfiz'), findsOneWidget);
    expect(find.text('Tetapan'), findsOneWidget);
    expect(find.text('Hafaz Lebih Baik.'), findsWidgets);
  });

  testWidgets('Tapping Log Keluar clears auth state', (tester) async {
    final controller = _FakeAuthController();
    final container = ProviderContainer(
      overrides: [
        authControllerProvider.overrideWith(() => controller),
        tokenStorageProvider.overrideWithValue(_FakeTokenStorage()),
        childrenProvider.overrideWith((ref) async => const [_child]),
        selectedChildProvider.overrideWith(() => SelectedChildController()),
      ],
    );
    addTearDown(container.dispose);

    // Prime the auth state so it is AsyncData (authenticated).
    await container.read(authControllerProvider.future);
    expect(
      container.read(authControllerProvider).asData?.value.isAuthenticated,
      true,
    );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: ProfilePage()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Log Keluar'));
    await tester.pumpAndSettle();

    expect(controller.logoutCalled, true);
    expect(
      container.read(authControllerProvider).asData?.value.isAuthenticated,
      false,
    );
  });

  testWidgets(
    'After logout, app redirects to welcome and protected routes are inaccessible',
    (tester) async {
      tester.view.physicalSize = const Size(1000, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authControllerProvider.overrideWith(_FakeAuthController.new),
            tokenStorageProvider.overrideWithValue(_FakeTokenStorage()),
            childrenProvider.overrideWith((ref) async => const [_child]),
            missionRepositoryProvider.overrideWithValue(
              _FakeMissionRepository(),
            ),
            bankHafazanRepositoryProvider.overrideWithValue(
              _FakeBankHafazanRepository(),
            ),
            dashboardRepositoryProvider.overrideWithValue(
              _FakeDashboardRepository(),
            ),
            murajaahRepositoryProvider.overrideWithValue(
              _FakeMurajaahRepository(),
            ),
            hafazanRepositoryProvider.overrideWithValue(
              _FakeHafazanRepository(),
            ),
          ],
          child: const HifzuApp(),
        ),
      );
      await tester.pumpAndSettle(); // splash → ChildPage → Dashboard

      // Navigate to Profile from the dashboard header.
      await tester.tap(find.byTooltip('Profil'));
      await tester.pumpAndSettle();
      expect(find.text('Log Keluar'), findsOneWidget);

      // Log out.
      await tester.tap(find.text('Log Keluar'));
      await tester.pumpAndSettle();

      // Router redirects to onboarding (/welcome). Protected UI is gone.
      expect(find.text('Mulakan Perjalanan Anak'), findsOneWidget);
      expect(find.byType(NavigationDestination), findsNothing);
    },
  );
}

// Minimal fake required for the full-app test (bank entries in MurajaahPage).
class _FakeBankHafazanRepository implements BankHafazanRepository {
  @override
  Future<List<BankEntry>> getEntries(String childId) async => const [];
}

// Minimal fake required for the full-app test (surahsProvider in Dashboard).
class _FakeHafazanRepository implements HafazanRepository {
  @override
  Future<List<Surah>> getSurahs() async => const [];

  @override
  Future<List<Ayah>> getAyahs({
    required String surahId,
    required int from,
    required int to,
  }) async => const [];

  @override
  Future<HafazanSession> startSession({
    required String childId,
    required String missionId,
    required String surahId,
    required int startAyah,
    required int endAyah,
  }) => throw UnimplementedError();

  @override
  Future<HafazanSession> completeSession({
    required String sessionId,
    required int durationSeconds,
    required List<Map<String, dynamic>> attempts,
  }) => throw UnimplementedError();
}

class _FakeDashboardRepository implements DashboardRepository {
  @override
  Future<DashboardSummary> getDashboard(String childId) async =>
      const DashboardSummary(
        totalXp: 0,
        currentStreak: 0,
        masteredAyahs: 0,
        memorizedAyahs: 0,
        dueMurajaah: 0,
      );
}

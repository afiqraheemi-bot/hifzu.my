import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hifzu_mobile/app/router/app_routes.dart';
import 'package:hifzu_mobile/app/router/app_shell.dart';
import 'package:hifzu_mobile/core/feature_flags.dart';
import 'package:hifzu_mobile/features/auth/application/auth_controller.dart';
import 'package:hifzu_mobile/features/auth/presentation/pages/login_page.dart';
import 'package:hifzu_mobile/features/auth/presentation/pages/onboarding_page.dart';
import 'package:hifzu_mobile/features/auth/presentation/pages/register_page.dart';
import 'package:hifzu_mobile/features/auth/presentation/pages/splash_page.dart';
import 'package:hifzu_mobile/features/bank_hafazan/domain/entities/surah_hafalan_group.dart';
import 'package:hifzu_mobile/features/child/presentation/pages/child_page.dart';
import 'package:hifzu_mobile/features/child/presentation/pages/create_child_page.dart';
import 'package:hifzu_mobile/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:hifzu_mobile/features/hafazan/domain/entities/quran.dart';
import 'package:hifzu_mobile/features/hafazan/presentation/pages/hafazan_page.dart';
import 'package:hifzu_mobile/features/hafazan/presentation/pages/quran_browser_page.dart';
import 'package:hifzu_mobile/features/hafazan/presentation/pages/surah_detail_page.dart';
import 'package:hifzu_mobile/features/live_recitation/domain/models/live_recitation_session.dart';
import 'package:hifzu_mobile/features/live_recitation/presentation/pages/live_recitation_page.dart';
import 'package:hifzu_mobile/features/mission/presentation/pages/mission_create_page.dart';
import 'package:hifzu_mobile/features/mission/presentation/pages/mission_page.dart';
import 'package:hifzu_mobile/features/murajaah/presentation/pages/murajaah_page.dart';
import 'package:hifzu_mobile/features/murajaah/presentation/pages/murajaah_session_page.dart';
import 'package:hifzu_mobile/features/murajaah/presentation/pages/surah_hafalan_detail_page.dart';
import 'package:hifzu_mobile/features/mutalaah/presentation/pages/mutalaah_page.dart';
import 'package:hifzu_mobile/features/mutalaah/presentation/pages/mutalaah_read_page.dart';
import 'package:hifzu_mobile/features/profile/presentation/pages/profile_page.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final appRouterProvider = Provider<GoRouter>((ref) {
  final auth = ref.watch(authControllerProvider);
  final session = auth.asData?.value;

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppRoutes.splash,
    redirect: (context, state) {
      final path = state.uri.path;
      if (auth.isLoading) {
        return path == AppRoutes.splash ? null : AppRoutes.splash;
      }

      final isAuthenticated = session?.isAuthenticated ?? false;
      final isPublic =
          path == AppRoutes.onboarding ||
          path == AppRoutes.login ||
          path == AppRoutes.register;
      if (!isAuthenticated && path == AppRoutes.splash) {
        return AppRoutes.onboarding;
      }
      if (!isAuthenticated && !isPublic) return AppRoutes.onboarding;
      if (isAuthenticated && (isPublic || path == AppRoutes.splash)) {
        return AppRoutes.children;
      }
      return null;
    },
    routes: buildAppRoutes(),
  );
});

@visibleForTesting
List<RouteBase> buildAppRoutes({
  bool liveRecitationEnabled = FeatureFlags.liveRecitation,
}) {
  return [
    GoRoute(
      path: AppRoutes.splash,
      builder: (context, state) => const SplashPage(),
    ),
    GoRoute(
      path: AppRoutes.onboarding,
      builder: (context, state) => const OnboardingPage(),
    ),
    GoRoute(
      path: AppRoutes.login,
      builder: (context, state) => const LoginPage(),
    ),
    GoRoute(
      path: AppRoutes.register,
      builder: (context, state) => const RegisterPage(),
    ),
    GoRoute(
      path: AppRoutes.children,
      builder: (context, state) => const ChildPage(),
    ),
    GoRoute(
      path: AppRoutes.createChild,
      builder: (context, state) => const CreateChildPage(),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) =>
          AppShell(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.dashboard,
              builder: (context, state) => const DashboardPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.missions,
              builder: (context, state) => const MissionPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.murajaah,
              builder: (context, state) => const MurajaahPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.profile,
              builder: (context, state) => const ProfilePage(),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: AppRoutes.createMission,
      builder: (context, state) => const MissionCreatePage(),
    ),
    GoRoute(
      path: AppRoutes.hafazan,
      builder: (context, state) => const HafazanPage(),
    ),
    GoRoute(
      path: AppRoutes.quran,
      builder: (context, state) => const QuranBrowserPage(),
    ),
    GoRoute(
      path: AppRoutes.quranSurah,
      builder: (context, state) => SurahDetailPage(
        surahId: state.pathParameters['surahId']!,
        surah: state.extra is Surah ? state.extra! as Surah : null,
      ),
    ),
    GoRoute(
      path: AppRoutes.mutalaah,
      builder: (context, state) => const MutalaahPage(),
    ),
    GoRoute(
      path: AppRoutes.mutalaahSurah,
      builder: (context, state) => MutalaahReadPage(
        surahId: state.pathParameters['surahId']!,
        surah: state.extra is Surah ? state.extra! as Surah : null,
      ),
    ),
    GoRoute(
      path: AppRoutes.murajaahSession,
      builder: (context, state) => const MurajaahSessionPage(),
    ),
    GoRoute(
      path: AppRoutes.murajaahSurah,
      builder: (context, state) => SurahHafalanDetailPage(
        surahId: state.pathParameters['surahId']!,
        initialGroup: state.extra is SurahHafalanGroup
            ? state.extra! as SurahHafalanGroup
            : null,
      ),
    ),
    GoRoute(
      path: AppRoutes.senaraiHafalan,
      redirect: (context, state) => AppRoutes.murajaah,
    ),
    if (liveRecitationEnabled)
      GoRoute(
        path: AppRoutes.liveRecitation,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>? ?? {};
          return LiveRecitationPage(
            targetText: extra['targetText'] as String? ?? '',
            surahName: extra['surahName'] as String?,
            ayahNumber: extra['ayahNumber'] as int?,
            mode: extra['mode'] is LiveRecitationMode
                ? extra['mode'] as LiveRecitationMode
                : liveRecitationModeFromName(extra['mode'] as String?),
          );
        },
      ),
  ];
}

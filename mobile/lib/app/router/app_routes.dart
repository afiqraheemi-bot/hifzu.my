abstract final class AppRoutes {
  static const splash = '/splash';
  static const onboarding = '/welcome';
  static const login = '/login';
  static const register = '/register';
  static const children = '/children';
  static const createChild = '/children/create';
  static const dashboard = '/dashboard';
  static const mutalaah = '/mutalaah';
  static const mutalaahSurah = '/mutalaah/surah/:surahId';
  static const missions = '/missions';
  static const createMission = '/missions/create';
  static const hafazan = '/hafazan';
  static const quran = '/quran';
  static const quranSurah = '/quran/surahs/:surahId';
  static const murajaah = '/murajaah';
  static const murajaahSession = '/murajaah/session';
  static const murajaahSurah = '/murajaah/surah/:surahId';
  static const senaraiHafalan = '/senarai-hafalan';
  static const profile = '/profile';
  static const liveRecitation = '/live-recitation';

  static String mutalaahSurahPath(String surahId) => '/mutalaah/surah/$surahId';
  static String murajaahSurahPath(String surahId) => '/murajaah/surah/$surahId';
}

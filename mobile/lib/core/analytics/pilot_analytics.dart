import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hifzu_mobile/core/network/dio_provider.dart';

abstract final class PilotEvent {
  static const login = 'login';
  static const semakBacaanCompleted = 'semak_bacaan_completed';
  static const murajaahSessionCompleted = 'murajaah_session_completed';
  static const quranBrowserOpened = 'quran_browser_opened';
  static const pwaInstallPrompted = 'pwa_install_prompted';
  static const pwaInstalled = 'pwa_installed';
  static const logout = 'logout';
}

class PilotAnalyticsService {
  const PilotAnalyticsService(this._dio);

  final Dio _dio;

  void logEvent(String event, {Map<String, Object>? properties}) {
    if (kDebugMode) {
      debugPrint('[Analytics] $event${properties != null ? ' $properties' : ''}');
    }
    _dio
        .post<void>(
          '/api/v1/pilot/events',
          data: {
            'event': event,
            if (properties != null && properties.isNotEmpty)
              'properties': properties,
          },
        )
        .ignore();
  }
}

final pilotAnalyticsProvider = Provider<PilotAnalyticsService>(
  (ref) => PilotAnalyticsService(ref.watch(dioProvider)),
);

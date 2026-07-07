import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hifzu_mobile/core/network/dio_provider.dart';
import 'package:hifzu_mobile/features/live_recitation/domain/models/live_recitation_session.dart';

/// Credential returned by the backend live-session endpoint.
class LiveSttCredential {
  const LiveSttCredential({
    required this.wsUrl,
    required this.token,
    required this.authorizationType,
    required this.expiresAt,
    required this.provider,
    required this.config,
  });

  factory LiveSttCredential.fromJson(Map<String, dynamic> json) {
    return LiveSttCredential(
      wsUrl: json['ws_url'] as String,
      token: json['token'] as String,
      authorizationType: json['authorization_type'] as String? ?? 'bearer',
      expiresAt: DateTime.parse(json['expires_at'] as String),
      provider: json['provider'] as String,
      config: Map<String, dynamic>.from(json['config'] as Map? ?? {}),
    );
  }

  final String wsUrl;
  final String token;
  final String authorizationType;
  final DateTime expiresAt;
  final String provider;
  final Map<String, dynamic> config;

  bool get isExpired => DateTime.now().isAfter(expiresAt);

  int get sampleRate => (config['sample_rate'] as num?)?.toInt() ?? 16000;
  String get encoding => (config['encoding'] as String?) ?? 'linear16';
  int get channels => (config['channels'] as num?)?.toInt() ?? 1;
}

class LiveSttRemoteDataSource {
  const LiveSttRemoteDataSource(this._dio);

  final Dio _dio;

  Future<LiveSttCredential> createSession({
    required int sampleRate,
    int channels = 1,
    String encoding = 'linear16',
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/ai/stt/live-session',
        data: {
          'sample_rate': sampleRate,
          'channels': channels,
          'encoding': encoding,
        },
      );
      final data = response.data;
      if (data == null) {
        throw const LiveRecitationStartException(
          'Server returned an empty credential response.',
        );
      }
      return LiveSttCredential.fromJson(data);
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      if (status != null && status >= 400 && status < 500) {
        // 4xx responses are permanent failures — do not retry.
        final msg = status == 401 || status == 403
            ? 'Tidak dibenarkan memulakan sesi langsung.'
            : 'Tidak dapat memulakan sesi langsung. Sila cuba semula.';
        throw LiveRecitationStartException(msg);
      }
      rethrow; // Network / 5xx → controller will retry
    }
  }
}

final liveSttRemoteDataSourceProvider = Provider<LiveSttRemoteDataSource>((
  ref,
) {
  return LiveSttRemoteDataSource(ref.read(dioProvider));
});

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hifzu_mobile/core/network/dio_provider.dart';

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
    final response = await _dio.post<Map<String, dynamic>>(
      '/ai/stt/live-session',
      data: {
        'sample_rate': sampleRate,
        'channels': channels,
        'encoding': encoding,
      },
    );
    return LiveSttCredential.fromJson(response.data!);
  }
}

final liveSttRemoteDataSourceProvider = Provider<LiveSttRemoteDataSource>((
  ref,
) {
  return LiveSttRemoteDataSource(ref.read(dioProvider));
});

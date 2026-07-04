import 'package:flutter_test/flutter_test.dart';
import 'package:hifzu_mobile/features/live_recitation/data/datasources/live_stt_remote_data_source.dart';
import 'package:hifzu_mobile/features/live_recitation/data/datasources/live_stt_socket.dart';

void main() {
  group('liveSttSocketProtocolsFor', () {
    test('uses bearer subprotocol for Deepgram temporary JWT credentials', () {
      final credential = _credential(authorizationType: 'bearer');

      expect(liveSttSocketProtocolsFor(credential), [
        'bearer',
        'temporary-jwt',
      ]);
    });

    test('uses token subprotocol for token-style credentials', () {
      final credential = _credential(authorizationType: 'token');

      expect(liveSttSocketProtocolsFor(credential), ['token', 'temporary-jwt']);
    });

    test('defaults unknown authorization type to bearer', () {
      final credential = _credential(authorizationType: 'unknown');

      expect(liveSttSocketProtocolsFor(credential), [
        'bearer',
        'temporary-jwt',
      ]);
    });
  });
}

LiveSttCredential _credential({required String authorizationType}) {
  return LiveSttCredential(
    wsUrl: 'wss://api.deepgram.com/v1/listen?model=nova-3',
    token: 'temporary-jwt',
    authorizationType: authorizationType,
    expiresAt: DateTime(2026, 7, 4, 12),
    provider: 'deepgram',
    config: const {'encoding': 'linear16', 'sample_rate': 16000, 'channels': 1},
  );
}

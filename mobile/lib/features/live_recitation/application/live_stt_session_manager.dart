import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hifzu_mobile/features/live_recitation/application/speech_audio_streamer.dart';
import 'package:hifzu_mobile/features/live_recitation/data/datasources/live_stt_remote_data_source.dart';
import 'package:hifzu_mobile/features/live_recitation/data/datasources/live_stt_socket.dart';
import 'package:hifzu_mobile/features/live_recitation/domain/models/live_recitation_session.dart';

class LiveSttSessionHandle {
  LiveSttSessionHandle({
    required this.connection,
    required this.audioSubscription,
  });

  final LiveSttSocketConnection connection;
  final StreamSubscription<Uint8List> audioSubscription;
  Timer? keepAliveTimer;

  Stream<dynamic> get stream => connection.stream;
}

class LiveSttSessionManager {
  LiveSttSessionManager({
    required LiveSttRemoteDataSource dataSource,
    required SpeechAudioStreamer streamer,
    required LiveSttSocketConnector socketConnector,
  }) : _dataSource = dataSource,
       _streamer = streamer,
       _socketConnector = socketConnector;

  static const _keepAliveInterval = Duration(seconds: 5);

  final LiveSttRemoteDataSource _dataSource;
  final SpeechAudioStreamer _streamer;
  final LiveSttSocketConnector _socketConnector;

  Future<LiveSttSessionHandle> open({
    required void Function(Object error, StackTrace stack) onAudioError,
  }) async {
    final preferredSampleRate = SpeechAudioStreamer.preferredSampleRate();
    final credential = await _dataSource.createSession(
      sampleRate: preferredSampleRate,
      channels: SpeechAudioStreamer.channels,
      encoding: 'linear16',
    );
    _debugLog('credential received', provider: credential.provider);
    if (credential.isExpired) {
      throw const LiveRecitationStartException(
        'Live STT credential has expired.',
      );
    }

    final connection = _socketConnector.connect(credential);
    _debugLog('websocket connected', provider: credential.provider);

    try {
      final audioStream = await _streamer.start();
      _debugLog('microphone started', provider: credential.provider);
      final audioSubscription = audioStream.listen(
        (chunk) => _sendAudio(connection, chunk),
        onError: onAudioError,
      );

      return LiveSttSessionHandle(
        connection: connection,
        audioSubscription: audioSubscription,
      );
    } catch (_) {
      try {
        connection.sendCloseStream();
      } catch (_) {}
      await connection.close();
      await _streamer.stop();
      rethrow;
    }
  }

  void startKeepAlive(LiveSttSessionHandle handle) {
    handle.keepAliveTimer ??= Timer.periodic(_keepAliveInterval, (_) {
      try {
        handle.connection.sendKeepAlive();
      } catch (_) {}
    });
  }

  Future<void> close(LiveSttSessionHandle? handle) async {
    handle?.keepAliveTimer?.cancel();
    handle?.keepAliveTimer = null;
    await handle?.audioSubscription.cancel();
    await _streamer.stop();

    try {
      handle?.connection.sendCloseStream();
    } catch (_) {}
    await handle?.connection.close();
  }

  Future<void> stopAudioOnly(LiveSttSessionHandle? handle) async {
    unawaited(handle?.audioSubscription.cancel() ?? Future<void>.value());
    await _streamer.stop();
  }

  Future<void> closeConnectionOnly(LiveSttSessionHandle? handle) async {
    try {
      handle?.connection.sendCloseStream();
    } catch (_) {}
    await handle?.connection.close();
  }

  void _sendAudio(LiveSttSocketConnection connection, Uint8List chunk) {
    try {
      connection.sendAudio(chunk);
    } catch (_) {
      // WebSocket closed — controller reconnect logic will handle the stream.
    }
  }

  void _debugLog(String event, {String? provider}) {
    if (!kDebugMode) return;
    final parts = <String>[
      'LiveRecitation lifecycle: $event',
      if (provider != null) 'provider=$provider',
    ];
    debugPrint(parts.join(' | '));
  }
}

final liveSttSessionManagerProvider = Provider<LiveSttSessionManager>((ref) {
  return LiveSttSessionManager(
    dataSource: ref.read(liveSttRemoteDataSourceProvider),
    streamer: ref.read(speechAudioStreamerProvider),
    socketConnector: ref.read(liveSttSocketConnectorProvider),
  );
});

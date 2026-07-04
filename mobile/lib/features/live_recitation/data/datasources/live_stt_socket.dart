import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hifzu_mobile/features/live_recitation/data/datasources/live_stt_remote_data_source.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

abstract interface class LiveSttSocketConnection {
  Stream<dynamic> get stream;

  void sendAudio(Uint8List chunk);

  void sendKeepAlive();

  void sendCloseStream();

  Future<void> close();
}

abstract interface class LiveSttSocketConnector {
  LiveSttSocketConnection connect(LiveSttCredential credential);
}

class WebSocketLiveSttConnector implements LiveSttSocketConnector {
  const WebSocketLiveSttConnector();

  @override
  LiveSttSocketConnection connect(LiveSttCredential credential) {
    // Browser WebSocket API cannot set custom headers (e.g. Authorization).
    // Deepgram supports Auth Grant tokens as a URL query param — safe because
    // the token is a short-lived JWT (30s TTL) with asr:write scope only,
    // never the master API key. This also works on native platforms.
    final base = Uri.parse(credential.wsUrl);
    final uri = base.replace(
      queryParameters: {...base.queryParameters, 'token': credential.token},
    );
    final channel = WebSocketChannel.connect(uri);
    return WebSocketLiveSttConnection(channel);
  }
}

class WebSocketLiveSttConnection implements LiveSttSocketConnection {
  WebSocketLiveSttConnection(this._channel);

  final WebSocketChannel _channel;

  @override
  Stream<dynamic> get stream => _channel.stream;

  @override
  void sendAudio(Uint8List chunk) => _channel.sink.add(chunk);

  @override
  void sendKeepAlive() => _channel.sink.add('{"type":"KeepAlive"}');

  @override
  void sendCloseStream() => _channel.sink.add('{"type":"CloseStream"}');

  @override
  Future<void> close() => _channel.sink.close();
}

final liveSttSocketConnectorProvider = Provider<LiveSttSocketConnector>(
  (_) => const WebSocketLiveSttConnector(),
);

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
    // Browser WebSocket cannot set Authorization headers. Deepgram documents
    // Sec-WebSocket-Protocol as the browser-safe auth channel for Listen
    // WebSocket requests. The token here is the short-lived Auth Grant JWT,
    // never the master API key.
    final channel = WebSocketChannel.connect(
      Uri.parse(credential.wsUrl),
      protocols: liveSttSocketProtocolsFor(credential),
    );
    return WebSocketLiveSttConnection(channel);
  }
}

List<String> liveSttSocketProtocolsFor(LiveSttCredential credential) {
  final authType = credential.authorizationType.trim().toLowerCase();
  final scheme = switch (authType) {
    'token' => 'token',
    'bearer' => 'bearer',
    _ => 'bearer',
  };

  return [scheme, credential.token];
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

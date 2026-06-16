import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hifzu_mobile/features/hafazan/application/hafazan_providers.dart';
import 'package:hifzu_mobile/features/hafazan/domain/entities/hafazan_session.dart';
import 'package:hifzu_mobile/features/hafazan/domain/entities/quran.dart';
import 'package:hifzu_mobile/features/hafazan/presentation/pages/hafazan_page.dart';
import 'package:hifzu_mobile/features/mission/domain/entities/mission.dart';
import 'package:just_audio/just_audio.dart';

// ---------------------------------------------------------------------------
// Fake audio player — records calls without hitting the platform channel.
// ---------------------------------------------------------------------------

class _FakeAudioPlayer implements AudioPlayer {
  String? lastSetUrl;
  int stopCallCount = 0;
  int disposeCallCount = 0;

  @override
  Future<void> stop() async {
    stopCallCount++;
  }

  @override
  Future<Duration?> setUrl(
    String url, {
    Map<String, String>? headers,
    dynamic tag,
    Duration? initialPosition,
    bool preload = true,
  }) async {
    lastSetUrl = url;
    return null;
  }

  @override
  Future<void> play() async {}

  @override
  Future<void> dispose() async {
    disposeCallCount++;
  }

  // Unused members — delegate to throw so test failures are obvious.
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError(
    '${invocation.memberName} not implemented in _FakeAudioPlayer',
  );
}

// ---------------------------------------------------------------------------
// Fake flow controller — returns a preset state and delegates mutations to
// the real HafazanFlowController methods (which only touch local state).
// ---------------------------------------------------------------------------

const _ayah1 = Ayah(
  id: 'ayah-1',
  number: 1,
  text: 'بِسۡمِ ٱللَّهِ',
  audioUrl: 'https://audio.example/1',
);
const _ayah2 = Ayah(
  id: 'ayah-2',
  number: 2,
  text: 'ٱلۡحَمۡدُ لِلَّهِ',
  audioUrl: 'https://audio.example/2',
);

final _twoAyahState = HafazanFlowState(
  mission: const Mission(
    id: 'm1',
    title: 'Test Mission',
    status: 'active',
    surahs: [
      MissionSurah(surahId: 's1', startAyah: 1, endAyah: 2, name: 'Al-Fatihah'),
    ],
  ),
  session: const HafazanSession(
    id: 'session-1',
    status: 'in_progress',
    xpEarned: 0,
    startAyah: 1,
    endAyah: 2,
    repetitions: 0,
  ),
  attempts: const [
    HafazanAttemptDraft(ayah: _ayah1),
    HafazanAttemptDraft(ayah: _ayah2),
  ],
  startedAt: DateTime(2026, 6, 1),
);

class _FakeFlowController extends HafazanFlowController {
  _FakeFlowController(this._initial);
  final HafazanFlowState _initial;

  @override
  Future<HafazanFlowState> build() async => _initial;
}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

Widget _buildPage(_FakeAudioPlayer fakePlayer, HafazanFlowState initialState) {
  return ProviderScope(
    overrides: [
      hafazanFlowControllerProvider.overrideWith(
        () => _FakeFlowController(initialState),
      ),
      hafazanAudioPlayerProvider.overrideWithValue(fakePlayer),
    ],
    child: const MaterialApp(home: HafazanPage()),
  );
}

// ---------------------------------------------------------------------------
// Tests
// ---------------------------------------------------------------------------

void main() {
  testWidgets('Listen after moving to ayah 2 plays ayah 2 audio, not ayah 1', (
    tester,
  ) async {
    final fakePlayer = _FakeAudioPlayer();
    await tester.pumpWidget(_buildPage(fakePlayer, _twoAyahState));
    await tester.pumpAndSettle();

    // Tap Listen on ayah 1.
    await tester.tap(find.text('Dengar'));
    await tester.pumpAndSettle();
    expect(fakePlayer.lastSetUrl, 'https://audio.example/1');

    // Mark recall so "next" button is enabled, then advance to ayah 2.
    await tester.tap(find.text('Saya ingat'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ayat seterusnya'));
    await tester.pumpAndSettle();

    // Tap Listen on ayah 2 — must use ayah 2's URL.
    await tester.tap(find.text('Dengar'));
    await tester.pumpAndSettle();
    expect(fakePlayer.lastSetUrl, 'https://audio.example/2');
  });

  testWidgets('Moving to the next ayah stops any in-progress audio', (
    tester,
  ) async {
    final fakePlayer = _FakeAudioPlayer();
    await tester.pumpWidget(_buildPage(fakePlayer, _twoAyahState));
    await tester.pumpAndSettle();

    // Start playback on ayah 1.
    await tester.tap(find.text('Dengar'));
    await tester.pumpAndSettle();
    final stopCountAfterListen = fakePlayer.stopCallCount;

    // Advance to ayah 2 — the ref.listen callback must call stop().
    await tester.tap(find.text('Saya ingat'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ayat seterusnya'));
    await tester.pumpAndSettle();

    expect(
      fakePlayer.stopCallCount,
      greaterThan(stopCountAfterListen),
      reason: 'stop() must be called when currentIndex changes',
    );
  });

  testWidgets(
    'Repeat (Ulang) replays the current ayah, not the previously listened one',
    (tester) async {
      final fakePlayer = _FakeAudioPlayer();
      await tester.pumpWidget(_buildPage(fakePlayer, _twoAyahState));
      await tester.pumpAndSettle();

      // Repeat on ayah 1.
      await tester.tap(find.textContaining('Ulang'));
      await tester.pumpAndSettle();
      expect(fakePlayer.lastSetUrl, 'https://audio.example/1');

      // Navigate to ayah 2.
      await tester.tap(find.text('Saya ingat'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ayat seterusnya'));
      await tester.pumpAndSettle();

      // Repeat on ayah 2 — must use ayah 2's URL, not ayah 1's.
      await tester.tap(find.textContaining('Ulang'));
      await tester.pumpAndSettle();
      expect(fakePlayer.lastSetUrl, 'https://audio.example/2');
    },
  );

  testWidgets('Leaving the Hafazan page stops session audio', (tester) async {
    final fakePlayer = _FakeAudioPlayer();
    await tester.pumpWidget(_buildPage(fakePlayer, _twoAyahState));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Dengar'));
    await tester.pumpAndSettle();
    final stopCountAfterListen = fakePlayer.stopCallCount;

    await tester.pumpWidget(const MaterialApp(home: SizedBox()));
    await tester.pumpAndSettle();

    expect(fakePlayer.stopCallCount, greaterThan(stopCountAfterListen));
  });
}

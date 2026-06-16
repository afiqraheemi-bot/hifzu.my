import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hifzu_mobile/core/network/dio_provider.dart';
import 'package:hifzu_mobile/features/hafazan/data/datasources/hafazan_remote_data_source.dart';
import 'package:hifzu_mobile/features/hafazan/domain/entities/hafazan_session.dart';
import 'package:hifzu_mobile/features/hafazan/domain/entities/quran.dart';
import 'package:hifzu_mobile/features/hafazan/domain/repositories/hafazan_repository.dart';

class HafazanRepositoryImpl implements HafazanRepository {
  HafazanRepositoryImpl(this._remote);
  final HafazanRemoteDataSource _remote;
  @override
  Future<List<Surah>> getSurahs() => _remote.getSurahs();

  @override
  Future<List<Ayah>> getAyahs({
    required String surahId,
    required int from,
    required int to,
  }) => _remote.getAyahs(surahId: surahId, from: from, to: to);

  @override
  Future<HafazanSession> startSession({
    required String childId,
    required String missionId,
    required String surahId,
    required int startAyah,
    required int endAyah,
  }) => _remote.startSession(
    childId: childId,
    missionId: missionId,
    surahId: surahId,
    startAyah: startAyah,
    endAyah: endAyah,
  );

  @override
  Future<HafazanSession> completeSession({
    required String sessionId,
    required int durationSeconds,
    required List<Map<String, dynamic>> attempts,
  }) => _remote.completeSession(
    sessionId: sessionId,
    durationSeconds: durationSeconds,
    attempts: attempts,
  );
}

final hafazanRepositoryProvider = Provider<HafazanRepository>((ref) {
  return HafazanRepositoryImpl(HafazanRemoteDataSource(ref.watch(dioProvider)));
});

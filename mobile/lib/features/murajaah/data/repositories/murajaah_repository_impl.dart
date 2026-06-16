import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hifzu_mobile/core/network/dio_provider.dart';
import 'package:hifzu_mobile/features/murajaah/data/datasources/murajaah_remote_data_source.dart';
import 'package:hifzu_mobile/features/murajaah/domain/entities/murajaah_due_entry.dart';
import 'package:hifzu_mobile/features/murajaah/domain/entities/revision_session.dart';
import 'package:hifzu_mobile/features/murajaah/domain/repositories/murajaah_repository.dart';

class MurajaahRepositoryImpl implements MurajaahRepository {
  MurajaahRepositoryImpl(this._remote);
  final MurajaahRemoteDataSource _remote;

  @override
  Future<List<MurajaahDueEntry>> getDue(String childId) =>
      _remote.getDue(childId);

  @override
  Future<List<RevisionSession>> getSessions(String childId) =>
      _remote.getSessions(childId);

  @override
  Future<RevisionSession> createSession({
    required String childId,
    required String surahId,
    required int startAyah,
    required int endAyah,
    String murajaahType = 'scheduled',
  }) => _remote.createSession(
    childId: childId,
    surahId: surahId,
    startAyah: startAyah,
    endAyah: endAyah,
    murajaahType: murajaahType,
  );

  @override
  Future<RevisionSession> completeSession({
    required String sessionId,
    required int durationSeconds,
    required List<Map<String, dynamic>> attempts,
  }) => _remote.completeSession(
    sessionId: sessionId,
    durationSeconds: durationSeconds,
    attempts: attempts,
  );
}

final murajaahRepositoryProvider = Provider<MurajaahRepository>((ref) {
  return MurajaahRepositoryImpl(
    MurajaahRemoteDataSource(ref.watch(dioProvider)),
  );
});

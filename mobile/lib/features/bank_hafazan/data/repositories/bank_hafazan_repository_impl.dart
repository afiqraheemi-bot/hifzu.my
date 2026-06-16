import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hifzu_mobile/core/network/dio_provider.dart';
import 'package:hifzu_mobile/features/bank_hafazan/data/datasources/bank_hafazan_remote_data_source.dart';
import 'package:hifzu_mobile/features/bank_hafazan/domain/entities/bank_entry.dart';
import 'package:hifzu_mobile/features/bank_hafazan/domain/repositories/bank_hafazan_repository.dart';

class BankHafazanRepositoryImpl implements BankHafazanRepository {
  BankHafazanRepositoryImpl(this._remote);
  final BankHafazanRemoteDataSource _remote;
  @override
  Future<List<BankEntry>> getEntries(String childId) =>
      _remote.getEntries(childId);
}

final bankHafazanRepositoryProvider = Provider<BankHafazanRepository>((ref) {
  return BankHafazanRepositoryImpl(
    BankHafazanRemoteDataSource(ref.watch(dioProvider)),
  );
});

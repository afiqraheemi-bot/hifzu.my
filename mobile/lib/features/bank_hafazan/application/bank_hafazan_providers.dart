import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hifzu_mobile/features/bank_hafazan/data/repositories/bank_hafazan_repository_impl.dart';
import 'package:hifzu_mobile/features/bank_hafazan/domain/entities/bank_entry.dart';

final bankEntriesProvider = FutureProvider.family<List<BankEntry>, String>(
  (ref, childId) =>
      ref.watch(bankHafazanRepositoryProvider).getEntries(childId),
);

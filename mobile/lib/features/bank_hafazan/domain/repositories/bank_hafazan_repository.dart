import 'package:hifzu_mobile/features/bank_hafazan/domain/entities/bank_entry.dart';

abstract interface class BankHafazanRepository {
  Future<List<BankEntry>> getEntries(String childId);
}

import 'package:dio/dio.dart';
import 'package:hifzu_mobile/features/bank_hafazan/domain/entities/bank_entry.dart';

class BankHafazanRemoteDataSource {
  BankHafazanRemoteDataSource(this._dio);
  final Dio _dio;
  Future<List<BankEntry>> getEntries(String childId) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/children/$childId/bank-hafazan',
    );
    final items = response.data!['data'] as List<dynamic>;
    return items
        .map((item) => BankEntry.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}

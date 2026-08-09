import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_bill_manager/app/app_core/network/dio_client.dart';
import 'package:water_bill_manager/app/comitee/features/reports/consumer_statement/consumer_statement_model.dart';
import 'package:water_bill_manager/app/comitee/features/reports/due_report/data/due_details_report_model.dart';
import 'package:water_bill_manager/app/comitee/features/reports/due_report/data/due_report_model.dart';

class ReportRepository {
  const ReportRepository(this._dio);

  final Dio _dio;

  // TODO: move these alongside your other endpoint constants in ApiConstants
  // for consistency, rather than hardcoding them here.
  static const _consumerStatementPath =
      '/api/KhaneyPaniReport/ConsumerStatement';
  static const _dueReportsPath = '/KhaneyPaniReport/DueReports';
  static const _dueDetailsReportPath = '/KhaneyPaniReport/DueDetailsReport';

  Future<ConsumerStatement> getConsumerStatement(String houseHoldId) async {
    final response = await _dio.get<Map<String, dynamic>>(
      _consumerStatementPath,
      queryParameters: {'houseHoldId': houseHoldId},
    );
    final data = response.data?['Data'] as Map<String, dynamic>? ?? {};
    return ConsumerStatement.fromJson(data);
  }

  /// [houseHoldId] is optional — omit it to get dues across all consumers.
  Future<DueReports> getDueReports({String? houseHoldId}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      _dueReportsPath,
      queryParameters: houseHoldId != null
          ? {'houseHoldId': houseHoldId}
          : null,
    );
    final data = response.data?['Data'] as Map<String, dynamic>? ?? {};
    return DueReports.fromJson(data);
  }

  Future<DueDetailsReport> getDueDetailsReport(String houseHoldId) async {
    final response = await _dio.get<Map<String, dynamic>>(
      _dueDetailsReportPath,
      queryParameters: {'houseHoldId': houseHoldId},
    );
    final data = response.data?['Data'] as Map<String, dynamic>? ?? {};
    return DueDetailsReport.fromJson(data);
  }
}

final reportRepositoryProvider = Provider<ReportRepository>((ref) {
  final dio = ref.watch(dioProvider);
  return ReportRepository(dio);
});

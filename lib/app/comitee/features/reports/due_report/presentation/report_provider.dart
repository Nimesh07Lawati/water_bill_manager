import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_bill_manager/app/comitee/features/reports/consumer_statement/consumer_statement_model.dart';
import 'package:water_bill_manager/app/comitee/features/reports/due_report/data/due_details_report_model.dart';
import 'package:water_bill_manager/app/comitee/features/reports/due_report/data/report_repo.dart';
import 'package:water_bill_manager/app/comitee/features/reports/due_report/data/due_report_model.dart';

/// Consumer Statement — keyed by houseHoldId.
final consumerStatementProvider = FutureProvider.autoDispose
    .family<ConsumerStatement, String>((ref, houseHoldId) {
      final repo = ref.watch(reportRepositoryProvider);
      return repo.getConsumerStatement(houseHoldId);
    });

/// Due Reports — keyed by an optional houseHoldId (null = all consumers).
final dueReportsProvider = FutureProvider.autoDispose
    .family<DueReports, String?>((ref, houseHoldId) {
      final repo = ref.watch(reportRepositoryProvider);
      return repo.getDueReports(houseHoldId: houseHoldId);
    });

/// Due Details Report — keyed by houseHoldId.
final dueDetailsReportProvider = FutureProvider.autoDispose
    .family<DueDetailsReport, String>((ref, houseHoldId) {
      final repo = ref.watch(reportRepositoryProvider);
      return repo.getDueDetailsReport(houseHoldId);
    });

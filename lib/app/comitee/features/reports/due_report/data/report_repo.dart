import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_bill_manager/app/app_core/shared_screens/presnentation/providers/auth_provider.dart';
import 'package:water_bill_manager/app/comitee/features/reports/consumer_statement/consumer_statement_model.dart';
import 'package:water_bill_manager/app/comitee/features/reports/due_report/data/due_details_report_model.dart';
import 'package:water_bill_manager/app/comitee/features/reports/due_report/data/due_report_model.dart';

class ReportRepository {
  const ReportRepository(this._firestore);

  final FirebaseFirestore _firestore;

  Future<ConsumerStatement> getConsumerStatement(String houseHoldId) async {
    try {
      final doc = await _firestore
          .collection('reports_consumer_statements')
          .doc(houseHoldId)
          .get();
      if (doc.exists && doc.data() != null) {
        return ConsumerStatement.fromJson(doc.data()!);
      }
      final query = await _firestore
          .collection('reports_consumer_statements')
          .where('houseHoldId', isEqualTo: houseHoldId)
          .limit(1)
          .get();
      if (query.docs.isNotEmpty) {
        return ConsumerStatement.fromJson(query.docs.first.data());
      }
    } catch (_) {}
    return ConsumerStatement.fromJson({'houseHoldId': houseHoldId});
  }

  /// [houseHoldId] is optional — omit it to get dues across all consumers.
  Future<DueReports> getDueReports({String? houseHoldId}) async {
    try {
      if (houseHoldId != null) {
        final doc = await _firestore
            .collection('reports_dues')
            .doc(houseHoldId)
            .get();
        if (doc.exists && doc.data() != null) {
          return DueReports.fromJson(doc.data()!);
        }
      }
      final snapshot = await _firestore.collection('reports_dues').get();
      if (snapshot.docs.isNotEmpty) {
        return DueReports.fromJson({
          'items': snapshot.docs.map((d) => d.data()).toList(),
        });
      }
    } catch (_) {}
    return DueReports.fromJson({});
  }

  Future<DueDetailsReport> getDueDetailsReport(String houseHoldId) async {
    try {
      final doc = await _firestore
          .collection('reports_due_details')
          .doc(houseHoldId)
          .get();
      if (doc.exists && doc.data() != null) {
        return DueDetailsReport.fromJson(doc.data()!);
      }
    } catch (_) {}
    return DueDetailsReport.fromJson({'houseHoldId': houseHoldId});
  }
}

final reportRepositoryProvider = Provider<ReportRepository>((ref) {
  final firestore = ref.watch(firestoreProvider);
  return ReportRepository(firestore);
});

// --- OLD Dio/API-based implementation, kept for reference / future API restore ---
// class ReportRepository {
//   const ReportRepository(this._dio);
// 
//   final Dio _dio;
// 
//   static const _consumerStatementPath =
//       '/api/KhaneyPaniReport/ConsumerStatement';
//   static const _dueReportsPath = '/KhaneyPaniReport/DueReports';
//   static const _dueDetailsReportPath = '/KhaneyPaniReport/DueDetailsReport';
// 
//   Future<ConsumerStatement> getConsumerStatement(String houseHoldId) async {
//     final response = await _dio.get<Map<String, dynamic>>(
//       _consumerStatementPath,
//       queryParameters: {'houseHoldId': houseHoldId},
//     );
//     final data = response.data?['Data'] as Map<String, dynamic>? ?? {};
//     return ConsumerStatement.fromJson(data);
//   }
// 
//   Future<DueReports> getDueReports({String? houseHoldId}) async {
//     final response = await _dio.get<Map<String, dynamic>>(
//       _dueReportsPath,
//       queryParameters: houseHoldId != null
//           ? {'houseHoldId': houseHoldId}
//           : null,
//     );
//     final data = response.data?['Data'] as Map<String, dynamic>? ?? {};
//     return DueReports.fromJson(data);
//   }
// 
//   Future<DueDetailsReport> getDueDetailsReport(String houseHoldId) async {
//     final response = await _dio.get<Map<String, dynamic>>(
//       _dueDetailsReportPath,
//       queryParameters: {'houseHoldId': houseHoldId},
//     );
//     final data = response.data?['Data'] as Map<String, dynamic>? ?? {};
//     return DueDetailsReport.fromJson(data);
//   }
// }


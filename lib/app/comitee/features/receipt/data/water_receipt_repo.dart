import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fpdart/fpdart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_bill_manager/app/app_core/network/failure.dart';
import 'package:water_bill_manager/app/app_core/network/paginated_result.dart';
import 'package:water_bill_manager/app/app_core/shared_screens/presnentation/providers/auth_provider.dart';
import 'package:water_bill_manager/app/comitee/features/receipt/data/water_receipt_model.dart';
import 'package:water_bill_manager/app/comitee/features/receipt/data/add_water_receipt_model.dart';

abstract class WaterReceiptRepository {
  Future<Either<Failure, PaginatedResult<WaterReceiptModel>>>
  getWaterReceipts();

  Future<Either<Failure, WaterReceiptDetailModel>> addWaterReceipt(
    AddWaterReceiptRequest request,
  );
}

final waterReceiptRepositoryProvider = Provider<WaterReceiptRepository>((ref) {
  final firestore = ref.watch(firestoreProvider);
  return WaterReceiptRepositoryImpl(firestore);
});

class WaterReceiptRepositoryImpl implements WaterReceiptRepository {
  const WaterReceiptRepositoryImpl(this._firestore);
  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _receipts =>
      _firestore.collection('water_receipts');

  @override
  Future<Either<Failure, PaginatedResult<WaterReceiptModel>>>
  getWaterReceipts() async {
    try {
      final snapshot = await _receipts.orderBy('receiptDate', descending: true).get();
      final items = snapshot.docs
          .map((doc) => WaterReceiptModel.fromJson({...doc.data(), 'id': doc.id}))
          .toList();

      return Right(
        PaginatedResult<WaterReceiptModel>(
          items: items,
          totalItems: items.length,
          pageIndex: 1,
          pageSize: items.isEmpty ? 10 : items.length,
          totalPages: 1,
        ),
      );
    } on FirebaseException catch (e) {
      return Left(mapFirebaseExceptionToFailure(e));
    } catch (_) {
      return const Left(UnknownFailure('Failed to load water receipts.'));
    }
  }

  @override
  Future<Either<Failure, WaterReceiptDetailModel>> addWaterReceipt(
    AddWaterReceiptRequest request,
  ) async {
    try {
      final docRef = await _receipts.add(request.toJson());
      final doc = await docRef.get();
      return Right(WaterReceiptDetailModel.fromJson({...doc.data()!, 'id': doc.id}));
    } on FirebaseException catch (e) {
      return Left(mapFirebaseExceptionToFailure(e));
    } catch (_) {
      return const Left(UnknownFailure('Failed to add water receipt.'));
    }
  }
}

// --- OLD Dio/API-based implementation, kept for reference / future API restore ---
// class WaterReceiptRepositoryImpl implements WaterReceiptRepository {
//   WaterReceiptRepositoryImpl(this._apiClient);
//   final ApiClient _apiClient;
// 
//   @override
//   Future<Either<Failure, PaginatedResult<WaterReceiptModel>>>
//   getWaterReceipts() {
//     return _apiClient.get<PaginatedResult<WaterReceiptModel>>(
//       ApiConstants.filterWaterReceipt,
//       parser: (data) => PaginatedResult.fromJson(
//         (data as JsonMap)['Data'] as JsonMap,
//         WaterReceiptModel.fromJson,
//       ),
//     );
//   }
// 
//   @override
//   Future<Either<Failure, WaterReceiptDetailModel>> addWaterReceipt(
//     AddWaterReceiptRequest request,
//   ) {
//     return _apiClient.post<WaterReceiptDetailModel>(
//       ApiConstants.addWaterReceipt,
//       data: request.toJson(),
//       parser: (data) => WaterReceiptDetailModel.fromJson(
//         (data as JsonMap)['Data'] as JsonMap,
//       ),
//     );
//   }
// }


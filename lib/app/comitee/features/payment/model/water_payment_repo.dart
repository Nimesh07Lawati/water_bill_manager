import 'package:fpdart/fpdart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_bill_manager/app/app_core/network/api_client.dart';
import 'package:water_bill_manager/app/app_core/network/api_constant.dart';
import 'package:water_bill_manager/app/app_core/network/failure.dart';
import 'package:water_bill_manager/app/app_core/network/paginated_result.dart';
import 'package:water_bill_manager/app/comitee/features/payment/model/water_payment_model.dart';
import 'package:water_bill_manager/app/comitee/features/payment/model/add_water_payment_model.dart';

abstract class WaterPaymentRepository {
  Future<Either<Failure, PaginatedResult<WaterPaymentModel>>>
  getWaterPayments();

  Future<Either<Failure, bool>> addWaterPayment(AddWaterPaymentRequest request);
}

final waterPaymentRepositoryProvider = Provider<WaterPaymentRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return WaterPaymentRepositoryImpl(apiClient);
});

class WaterPaymentRepositoryImpl implements WaterPaymentRepository {
  const WaterPaymentRepositoryImpl(this._apiClient);
  final ApiClient _apiClient;

  @override
  Future<Either<Failure, PaginatedResult<WaterPaymentModel>>>
  getWaterPayments() {
    return _apiClient.get<PaginatedResult<WaterPaymentModel>>(
      ApiConstants.filterWaterPayment,
      parser: (data) => PaginatedResult.fromJson(
        (data as JsonMap)['Data'] as JsonMap,
        WaterPaymentModel.fromJson,
      ),
    );
  }

  @override
  Future<Either<Failure, bool>> addWaterPayment(
    AddWaterPaymentRequest request,
  ) {
    return _apiClient.post<bool>(
      ApiConstants.addWaterPayment,
      data: request.toJson(),
      parser: (data) => true,
    );
  }
}

// --- Firestore-backed implementation, kept for reference / future
// --- Firebase restore. ---
// class WaterPaymentRepositoryImpl implements WaterPaymentRepository {
//   const WaterPaymentRepositoryImpl(this._firestore);
//   final FirebaseFirestore _firestore;
//
//   CollectionReference<Map<String, dynamic>> get _payments =>
//       _firestore.collection('water_payments');
//
//   @override
//   Future<Either<Failure, PaginatedResult<WaterPaymentModel>>>
//   getWaterPayments() async {
//     try {
//       final snapshot =
//           await _payments.orderBy('paymentDate', descending: true).get();
//       final items = snapshot.docs
//           .map((doc) =>
//               WaterPaymentModel.fromJson({...doc.data(), 'id': doc.id}))
//           .toList();
//
//       return Right(
//         PaginatedResult<WaterPaymentModel>(
//           items: items,
//           totalItems: items.length,
//           pageIndex: 1,
//           pageSize: items.isEmpty ? 10 : items.length,
//           totalPages: 1,
//         ),
//       );
//     } on FirebaseException catch (e) {
//       return Left(mapFirebaseExceptionToFailure(e));
//     } catch (_) {
//       return const Left(UnknownFailure('Failed to load water payments.'));
//     }
//   }
//
//   @override
//   Future<Either<Failure, bool>> addWaterPayment(
//     AddWaterPaymentRequest request,
//   ) async {
//     try {
//       await _payments.add(request.toJson());
//       return const Right(true);
//     } on FirebaseException catch (e) {
//       return Left(mapFirebaseExceptionToFailure(e));
//     } catch (_) {
//       return const Left(UnknownFailure('Failed to add water payment.'));
//     }
//   }
// }

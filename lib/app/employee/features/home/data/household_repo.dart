import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fpdart/fpdart.dart';
import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';
import 'package:water_bill_manager/app/app_core/network/failure.dart';
import 'package:water_bill_manager/app/app_core/shared_screens/presnentation/providers/auth_provider.dart';
import 'package:water_bill_manager/app/employee/features/home/data/add_house_hold_model.dart';
import 'package:water_bill_manager/app/employee/features/home/data/house_hold_model.dart';
import 'package:water_bill_manager/app/employee/features/household/data/water_tariff_plan_model.dart';

abstract class HouseholdRepository {
  /// Fetches a paginated list of households, optionally filtered by [search].
  Future<Either<Failure, HouseholdData>> getHouseholdList({
    int pageIndex = 1,
    int pageSize = 10,
    String? search,
  });

  /// Fetches a single household by its Firestore document id.
  ///
  /// Returns `Right(null)` when no such document exists — a missing
  /// household is a normal outcome (stale QR sticker), not a failure.
  Future<Either<Failure, HouseholdItem?>> getHouseholdById(String householdId);

  /// Creates a new household/consumer record.
  Future<Either<Failure, bool>> addHousehold(AddHouseholdRequest request);

  /// Fetches the list of available water tariff plans for the household form.
  Future<Either<Failure, List<WaterTariffPlan>>> filterWaterTariffPlans();
}

/// Static water tariff plan options.
/// TODO: replace with Firestore-backed plans once tariff plan management is built.
const _defaultTariffPlans = [
  WaterTariffPlan(
    id: 'economic',
    name: 'Economic Tariff Plan',
    description: 'Lower fixed rate suited for low-consumption households.',
    isDefault: true,
  ),
  WaterTariffPlan(
    id: 'domestic',
    name: 'Domestic Tariff Plan',
    description: 'Standard rate for regular household water usage.',
    isDefault: false,
  ),
];

final householdRepositoryProvider = Provider<HouseholdRepository>((ref) {
  final firestore = ref.watch(firestoreProvider);
  return HouseholdRepositoryImpl(firestore);
});

/// Resolves a single household by document id.
///
/// This is the QR scanner's hot path, so it reads the one document
/// directly instead of downloading the whole `households` collection and
/// filtering client-side — a meter reader on field connectivity should
/// not pull every household record to scan one sticker.
final householdByIdProvider = FutureProvider.family<HouseholdItem?, String>((
  ref,
  householdId,
) async {
  final repo = ref.watch(householdRepositoryProvider);
  final result = await repo.getHouseholdById(householdId);
  return result.fold((_) => null, (item) => item);
});

/// Fetches the water tariff plan options for the Add Household form.
final waterTariffPlansProvider = FutureProvider<List<WaterTariffPlan>>((
  ref,
) async {
  final repo = ref.watch(householdRepositoryProvider);
  final result = await repo.filterWaterTariffPlans();
  return result.fold(
    (failure) =>
        throw failure, // FutureProvider surfaces this as AsyncError automatically
    (plans) => plans,
  );
});

class HouseholdRepositoryImpl implements HouseholdRepository {
  const HouseholdRepositoryImpl(this._firestore);
  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _households =>
      _firestore.collection('households');

  @override
  Future<Either<Failure, HouseholdData>> getHouseholdList({
    int pageIndex = 1,
    int pageSize = 10,
    String? search,
  }) async {
    try {
      final snapshot = await _households.orderBy('consumerName').get();

      var items = snapshot.docs
          .map((doc) => HouseholdItem.fromJson({...doc.data(), 'id': doc.id}))
          .toList();

      if (search != null && search.isNotEmpty) {
        final query = search.toLowerCase();
        items = items
            .where(
              (item) =>
                  item.id == search ||
                  item.consumerName.toLowerCase().contains(query),
            )
            .toList();
      }

      final totalItems = items.length;
      final totalPages = totalItems == 0 ? 1 : (totalItems / pageSize).ceil();
      final start = ((pageIndex - 1) * pageSize).clamp(0, totalItems);
      final end = (start + pageSize).clamp(0, totalItems);
      final pageItems = items.sublist(start, end);

      return Right(
        HouseholdData(
          items: pageItems,
          totalItems: totalItems,
          pageIndex: pageIndex,
          pageSize: pageSize,
          totalPages: totalPages,
          firstPage: 1,
          lastPage: totalPages,
          previousPage: pageIndex > 1 ? pageIndex - 1 : null,
          nextPage: pageIndex < totalPages ? pageIndex + 1 : null,
        ),
      );
    } on FirebaseException catch (e) {
      return Left(mapFirebaseExceptionToFailure(e));
    } catch (_) {
      return const Left(UnknownFailure('Failed to load households.'));
    }
  }

  @override
  Future<Either<Failure, HouseholdItem?>> getHouseholdById(
    String householdId,
  ) async {
    if (householdId.isEmpty) return const Right(null);
    try {
      final doc = await _households.doc(householdId).get();
      final data = doc.data();
      if (!doc.exists || data == null) return const Right(null);
      return Right(HouseholdItem.fromJson({...data, 'id': doc.id}));
    } on FirebaseException catch (e) {
      return Left(mapFirebaseExceptionToFailure(e));
    } catch (_) {
      return const Left(UnknownFailure('Failed to load household.'));
    }
  }

  @override
  Future<Either<Failure, bool>> addHousehold(
    AddHouseholdRequest request,
  ) async {
    try {
      await _households.add(request.toJson());
      return const Right(true);
    } on FirebaseException catch (e) {
      return Left(mapFirebaseExceptionToFailure(e));
    } catch (_) {
      return const Left(UnknownFailure('Failed to add household.'));
    }
  }

  @override
  Future<Either<Failure, List<WaterTariffPlan>>>
  filterWaterTariffPlans() async {
    return const Right(_defaultTariffPlans);
  }
}

// --- OLD Dio/API-based implementation, kept for reference / future API restore ---
// class HouseholdRepositoryImpl implements HouseholdRepository {
//   const HouseholdRepositoryImpl(this._apiClient);
//   final ApiClient _apiClient;
//
//   @override
//   Future<Either<Failure, HouseholdData>> getHouseholdList({
//     int pageIndex = 1,
//     int pageSize = 10,
//     String? search,
//   }) {
//     return _apiClient.get<HouseholdData>(
//       ApiConstants.filterHousehold,
//       queryParameters: {
//         'PageIndex': pageIndex,
//         'PageSize': pageSize,
//         if (search != null && search.isNotEmpty) 'Search': search,
//       },
//       parser: (data) =>
//           HouseholdData.fromJson(data['Data'] as Map<String, dynamic>),
//     );
//   }
//
//   @override
//   Future<Either<Failure, bool>> addHousehold(AddHouseholdRequest request) {
//     return _apiClient.post<bool>(
//       ApiConstants.addHousehold,
//       data: request.toJson(),
//       parser: (data) => true,
//     );
//   }
//
//   @override
//   Future<Either<Failure, List<WaterTariffPlan>>> filterWaterTariffPlans() {
//     return _apiClient.get<List<WaterTariffPlan>>(
//       ApiConstants.filterWaterTariffPlan,
//       parser: (data) => (data['Data']['Items'] as List)
//           .map((e) => WaterTariffPlan.fromJson(e as Map<String, dynamic>))
//           .toList(),
//     );
//   }
// }

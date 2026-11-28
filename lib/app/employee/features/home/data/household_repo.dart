import 'dart:typed_data';

import 'package:fpdart/fpdart.dart';
import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';
import 'package:water_bill_manager/app/app_core/network/api_client.dart';
import 'package:water_bill_manager/app/app_core/network/api_constant.dart';
import 'package:water_bill_manager/app/employee/features/home/data/add_house_hold_model.dart';
import 'package:water_bill_manager/app/employee/features/home/data/house_hold_model.dart';
import 'package:water_bill_manager/app/employee/features/home/data/update_house_hold_model.dart';
import 'package:water_bill_manager/app/employee/features/household/data/water_rate_slab_band_model.dart';
import 'package:water_bill_manager/app/employee/features/household/data/water_rate_slab_model.dart';
import 'package:water_bill_manager/app/employee/features/household/data/water_tariff_plan_model.dart';

abstract class HouseholdRepository {
  /// Removes a household outright. The id is a trailing path segment.
  ///
  /// The server answers 200 with no useful body, so success is the absence
  /// of a failure rather than anything returned.
  Future<Either<Failure, Unit>> deleteHousehold(String id);

  /// Replaces a household's record. See [UpdateHouseholdRequest] — the body
  /// carries every field, so a caller must send the household's current
  /// values for anything it does not mean to change.
  Future<Either<Failure, Unit>> updateHousehold(
    String id,
    UpdateHouseholdRequest request,
  );

  /// Fetches a paginated list of households, optionally filtered by [search].
  Future<Either<Failure, HouseholdData>> getHouseholdList({
    int pageIndex = 1,
    int pageSize = 10,
    String? search,
  });

  /// Resolves a single household by its id.
  ///
  /// Returns `Right(null)` when no such household exists — a missing
  /// household is a normal outcome (stale QR sticker), not a failure.
  Future<Either<Failure, HouseholdItem?>> getHouseholdById(String householdId);

  /// Creates a new household/consumer record.
  Future<Either<Failure, bool>> addHousehold(AddHouseholdRequest request);

  /// Fetches the list of available water tariff plans for the household form.
  Future<Either<Failure, List<WaterTariffPlan>>> filterWaterTariffPlans();

  /// Fetches the list of available water rate slabs for the household form.
  Future<Either<Failure, List<WaterRateSlab>>> filterWaterRateSlabs();

  /// Fetches the unit bands and rates inside one water rate slab.
  Future<Either<Failure, List<WaterRateSlabBand>>> getWaterRateSlabBands(
    String rateSlabId,
  );

  /// Downloads the server-generated QR image for a household.
  ///
  /// [qrCodePath] is the `qrCode` field off [HouseholdItem] — a path
  /// relative to the API host, e.g. `/khaneypani/<uuid>.png`.
  Future<Either<Failure, Uint8List>> getQrImage(String qrCodePath);
}

final householdRepositoryProvider = Provider<HouseholdRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return HouseholdRepositoryImpl(apiClient);
});

/// Resolves a single household by id — the QR scanner's hot path.
final householdByIdProvider = FutureProvider.family<HouseholdItem?, String>((
  ref,
  householdId,
) async {
  final repo = ref.watch(householdRepositoryProvider);
  final result = await repo.getHouseholdById(householdId);
  return result.fold((_) => null, (item) => item);
});

/// Loads a household's server-generated QR image, keyed by its `qrCode`
/// path. Not auto-disposed: the bytes are a few KB and the detail sheet
/// gets reopened often, so the second look is instant.
final householdQrImageProvider = FutureProvider.family<Uint8List, String>((
  ref,
  qrCodePath,
) async {
  final repo = ref.watch(householdRepositoryProvider);
  final result = await repo.getQrImage(qrCodePath);
  return result.fold((failure) => throw failure, (bytes) => bytes);
});

/// Fetches the water tariff plan options for the Add Household form.
///
/// Auto-disposed for the same reason as [waterRateSlabsProvider].
final waterTariffPlansProvider = FutureProvider.autoDispose<List<WaterTariffPlan>>((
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

/// Households as select-field options: one large unfiltered page, so a
/// dropdown can search them in place rather than opening a paginated sheet.
///
/// 200 rows is the same ceiling [HouseholdRepository.getHouseholdById] uses
/// when it falls back to scanning. Past that a form would silently stop
/// offering the tail of the register, and the field needs to go back to a
/// server-side search.
///
/// Auto-disposed for the same reason as [waterRateSlabsProvider]: a form
/// should see households added since the app started.
final householdOptionsProvider =
    FutureProvider.autoDispose<List<HouseholdItem>>((ref) async {
      final repo = ref.watch(householdRepositoryProvider);
      final result = await repo.getHouseholdList(pageSize: 200);
      return result.fold((failure) => throw failure, (data) => data.items);
    });

/// Fetches the water rate slab options for the forms that assign one.
///
/// Auto-disposed so each visit to a form re-reads the server. A plain
/// FutureProvider caches for the life of the app process, which meant a
/// slab added by the committee only appeared after a full app restart —
/// not after a pull-to-refresh, and not on reopening the form.
final waterRateSlabsProvider = FutureProvider.autoDispose<List<WaterRateSlab>>((
  ref,
) async {
  final repo = ref.watch(householdRepositoryProvider);
  final result = await repo.filterWaterRateSlabs();
  return result.fold((failure) => throw failure, (slabs) => slabs);
});

/// The bands inside one rate slab, keyed by slab id. Auto-disposed: it is
/// read while a slab is selected on a form, not kept for the session.
final waterRateSlabBandsProvider = FutureProvider.autoDispose
    .family<List<WaterRateSlabBand>, String>((ref, rateSlabId) async {
      final repo = ref.watch(householdRepositoryProvider);
      final result = await repo.getWaterRateSlabBands(rateSlabId);
      return result.fold((failure) => throw failure, (bands) => bands);
    });

class HouseholdRepositoryImpl implements HouseholdRepository {
  const HouseholdRepositoryImpl(this._apiClient);
  final ApiClient _apiClient;

  @override
  Future<Either<Failure, Unit>> deleteHousehold(String id) {
    return _apiClient.delete<Unit>(
      '${ApiConstants.deleteHousehold}/$id',
      parser: (_) => unit,
    );
  }

  @override
  Future<Either<Failure, Unit>> updateHousehold(
    String id,
    UpdateHouseholdRequest request,
  ) {
    return _apiClient.patch<Unit>(
      '${ApiConstants.updateHousehold}/$id',
      data: request.toJson(),
      parser: (_) => unit,
    );
  }

  @override
  Future<Either<Failure, HouseholdData>> getHouseholdList({
    int pageIndex = 1,
    int pageSize = 10,
    String? search,
  }) {
    return _apiClient.get<HouseholdData>(
      ApiConstants.filterHousehold,
      queryParameters: {
        'PageIndex': pageIndex,
        'PageSize': pageSize,
        if (search != null && search.isNotEmpty) 'Search': search,
      },
      parser: (data) =>
          HouseholdData.fromJson(data['Data'] as Map<String, dynamic>),
    );
  }

  /// FilterHouseHolds has no get-by-id form, so this asks the server to
  /// search on the id first and only falls back to pulling a larger page
  /// when that misses — a meter reader on field connectivity should not
  /// download every household record just to scan one sticker.
  @override
  Future<Either<Failure, HouseholdItem?>> getHouseholdById(
    String householdId,
  ) async {
    if (householdId.isEmpty) return const Right(null);

    HouseholdItem? findIn(HouseholdData data) =>
        data.items.where((item) => item.id == householdId).firstOrNull;

    final searched = await getHouseholdList(pageSize: 5, search: householdId);

    // Surface a failed search instead of silently retrying it wider.
    if (searched.isLeft()) return searched.map(findIn);

    final match = searched.fold<HouseholdItem?>((_) => null, findIn);
    if (match != null) return Right(match);

    // Search didn't hit on id — pull a bigger unfiltered page.
    final all = await getHouseholdList(pageSize: 200);
    return all.map(findIn);
  }

  @override
  Future<Either<Failure, bool>> addHousehold(AddHouseholdRequest request) {
    return _apiClient.post<bool>(
      ApiConstants.addHousehold,
      data: request.toJson(),
      parser: (data) => true,
    );
  }

  @override
  Future<Either<Failure, Uint8List>> getQrImage(String qrCodePath) {
    final url = ApiConstants.fileUrl(qrCodePath);
    if (url.isEmpty) {
      return Future.value(
        const Left(UnknownFailure('This household has no QR code yet.')),
      );
    }
    return _apiClient.getBytes(url);
  }

  @override
  Future<Either<Failure, List<WaterTariffPlan>>> filterWaterTariffPlans() {
    return _apiClient.get<List<WaterTariffPlan>>(
      ApiConstants.filterWaterTariffPlan,
      // Paginated like every other Filter* endpoint. Without explicit paging
      // the server applies its own default page, and anything added since
      // simply never reaches the dropdown.
      queryParameters: const {'PageIndex': 1, 'PageSize': 100},
      parser: (data) => (data['Data']['Items'] as List)
          .map((e) => WaterTariffPlan.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  @override
  Future<Either<Failure, List<WaterRateSlab>>> filterWaterRateSlabs() {
    return _apiClient.get<List<WaterRateSlab>>(
      ApiConstants.filterWaterRateSlab,
      queryParameters: const {'PageIndex': 1, 'PageSize': 100},
      parser: (data) => (data['Data']['Items'] as List)
          .map((e) => WaterRateSlab.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  @override
  Future<Either<Failure, List<WaterRateSlabBand>>> getWaterRateSlabBands(
    String rateSlabId,
  ) {
    return _apiClient.get<List<WaterRateSlabBand>>(
      ApiConstants.waterRateSlab,
      queryParameters: {'rateSlabId': rateSlabId},
      // `Data` is a bare array here, not the usual paginated object.
      parser: (data) {
        final bands = (data['Data'] as List? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(WaterRateSlabBand.fromJson)
            .toList();
        // The API returns them in order today; sorting makes the ladder
        // independent of that.
        bands.sort((a, b) => a.slabNumber.compareTo(b.slabNumber));
        return bands;
      },
    );
  }
}

// --- Static tariff plan catalogue, kept for reference. Used while the
// --- backend had no tariff plan table. ---
// const _defaultTariffPlans = [
//   WaterTariffPlan(
//     id: 'economic',
//     name: 'Economic Tariff Plan',
//     description: 'Lower fixed rate suited for low-consumption households.',
//     isDefault: true,
//   ),
//   WaterTariffPlan(
//     id: 'domestic',
//     name: 'Domestic Tariff Plan',
//     description: 'Standard rate for regular household water usage.',
//     isDefault: false,
//   ),
// ];

// --- Firestore-backed implementation, kept for reference / future
// --- Firebase restore. ---
// class HouseholdRepositoryImpl implements HouseholdRepository {
//   const HouseholdRepositoryImpl(this._firestore);
//   final FirebaseFirestore _firestore;
//
//   CollectionReference<Map<String, dynamic>> get _households =>
//       _firestore.collection('households');
//
//   @override
//   Future<Either<Failure, HouseholdData>> getHouseholdList({
//     int pageIndex = 1,
//     int pageSize = 10,
//     String? search,
//   }) async {
//     try {
//       final snapshot = await _households.orderBy('consumerName').get();
//
//       var items = snapshot.docs
//           .map((doc) => HouseholdItem.fromJson({...doc.data(), 'id': doc.id}))
//           .toList();
//
//       if (search != null && search.isNotEmpty) {
//         final query = search.toLowerCase();
//         items = items
//             .where(
//               (item) =>
//                   item.id == search ||
//                   item.consumerName.toLowerCase().contains(query),
//             )
//             .toList();
//       }
//
//       final totalItems = items.length;
//       final totalPages = totalItems == 0 ? 1 : (totalItems / pageSize).ceil();
//       final start = ((pageIndex - 1) * pageSize).clamp(0, totalItems);
//       final end = (start + pageSize).clamp(0, totalItems);
//       final pageItems = items.sublist(start, end);
//
//       return Right(
//         HouseholdData(
//           items: pageItems,
//           totalItems: totalItems,
//           pageIndex: pageIndex,
//           pageSize: pageSize,
//           totalPages: totalPages,
//           firstPage: 1,
//           lastPage: totalPages,
//           previousPage: pageIndex > 1 ? pageIndex - 1 : null,
//           nextPage: pageIndex < totalPages ? pageIndex + 1 : null,
//         ),
//       );
//     } on FirebaseException catch (e) {
//       return Left(mapFirebaseExceptionToFailure(e));
//     } catch (_) {
//       return const Left(UnknownFailure('Failed to load households.'));
//     }
//   }
//
//   @override
//   Future<Either<Failure, HouseholdItem?>> getHouseholdById(
//     String householdId,
//   ) async {
//     if (householdId.isEmpty) return const Right(null);
//     try {
//       final doc = await _households.doc(householdId).get();
//       final data = doc.data();
//       if (!doc.exists || data == null) return const Right(null);
//       return Right(HouseholdItem.fromJson({...data, 'id': doc.id}));
//     } on FirebaseException catch (e) {
//       return Left(mapFirebaseExceptionToFailure(e));
//     } catch (_) {
//       return const Left(UnknownFailure('Failed to load household.'));
//     }
//   }
//
//   @override
//   Future<Either<Failure, bool>> addHousehold(
//     AddHouseholdRequest request,
//   ) async {
//     try {
//       await _households.add(request.toJson());
//       return const Right(true);
//     } on FirebaseException catch (e) {
//       return Left(mapFirebaseExceptionToFailure(e));
//     } catch (_) {
//       return const Left(UnknownFailure('Failed to add household.'));
//     }
//   }
//
//   @override
//   Future<Either<Failure, List<WaterTariffPlan>>>
//   filterWaterTariffPlans() async {
//     return const Right(_defaultTariffPlans);
//   }
// }

// lib/features/finance/presentation/water_receipt_notifier.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_bill_manager/app/app_core/network/paginated_result.dart';
import 'package:water_bill_manager/app/comitee/features/receipt/data/water_receipt_model.dart';
import 'package:water_bill_manager/app/comitee/features/receipt/data/water_receipt_repo.dart';

class WaterReceiptNotifier
    extends AsyncNotifier<PaginatedResult<WaterReceiptModel>> {
  @override
  Future<PaginatedResult<WaterReceiptModel>> build() => _fetch();

  Future<PaginatedResult<WaterReceiptModel>> _fetch() async {
    final repo = ref.read(waterReceiptRepositoryProvider);
    final result = await repo.getWaterReceipts();
    return result.fold((failure) => throw failure, (data) => data);
  }

  Future<void> refresh() async {
    state = await AsyncValue.guard(_fetch);
  }
}

final waterReceiptNotifierProvider =
    AsyncNotifierProvider.autoDispose<
      WaterReceiptNotifier,
      PaginatedResult<WaterReceiptModel>
    >(WaterReceiptNotifier.new);

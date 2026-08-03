// lib/features/finance/presentation/water_receipt_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_bill_manager/app/app_core/network/failure.dart';
import 'package:water_bill_manager/app/comitee/features/receipt/data/water_receipt_model.dart';
import 'package:water_bill_manager/app/comitee/features/receipt/presentation/water_receipt_notifier.dart';

class WaterReceiptPage extends ConsumerStatefulWidget {
  const WaterReceiptPage({super.key});

  @override
  ConsumerState<WaterReceiptPage> createState() => _WaterReceiptPageState();
}

class _WaterReceiptPageState extends ConsumerState<WaterReceiptPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(waterReceiptNotifierProvider.notifier).refresh();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(waterReceiptNotifierProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Water Receipts')),
      body: state.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text(_errorMessage(err))),
        data: (page) => RefreshIndicator(
          onRefresh: () =>
              ref.read(waterReceiptNotifierProvider.notifier).refresh(),
          child: page.items.isEmpty
              ? const Center(child: Text('No receipts found.'))
              : ListView.separated(
                  itemCount: page.items.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) =>
                      _ReceiptTile(receipt: page.items[index]),
                ),
        ),
      ),
    );
  }

  String _errorMessage(Object err) {
    if (err is Failure) return err.message;
    return 'Something went wrong. Please try again.';
  }
}

class _ReceiptTile extends StatelessWidget {
  const _ReceiptTile({required this.receipt});
  final WaterReceiptModel receipt;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(receipt.receiptNo),
      subtitle: Text(
        'Bill: ${receipt.waterBillingId.substring(0, 8)}… · ${receipt.receiptDate}',
      ),
      trailing: Text('Method ${receipt.paymentMethod}'),
    );
  }
}

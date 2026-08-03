// lib/features/finance/presentation/water_billing_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_bill_manager/app/app_core/network/failure.dart';
import 'package:water_bill_manager/app/comitee/features/bill/data/water_bill_model.dart';
import 'package:water_bill_manager/app/comitee/features/bill/presentation/water_billing_notifier.dart';

class WaterBillingPage extends ConsumerWidget {
  const WaterBillingPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(waterBillingNotifierProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Water Billing')),
      body: state.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text(_errorMessage(err))),
        data: (page) => RefreshIndicator(
          onRefresh: () =>
              ref.read(waterBillingNotifierProvider.notifier).refresh(),
          child: page.items.isEmpty
              ? const Center(child: Text('No bills found.'))
              : ListView.separated(
                  itemCount: page.items.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) =>
                      _BillTile(bill: page.items[index]),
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

class _BillTile extends StatelessWidget {
  const _BillTile({required this.bill});
  final WaterBillingModel bill;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(bill.consumerName),
      subtitle: Text('${bill.billNumber} · ${bill.consumption} units'),
      trailing: Text(
        'Rs. ${bill.dueAmount.toStringAsFixed(0)}',
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: bill.billStatus == BillStatus.paid ? Colors.green : Colors.red,
        ),
      ),
    );
  }
}

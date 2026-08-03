// lib/app/comitee/features/payment/presentation/water_payment_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_bill_manager/app/app_core/network/failure.dart';
import 'package:water_bill_manager/app/comitee/features/payment/model/water_payment_model.dart';
import 'package:water_bill_manager/app/comitee/features/payment/presentation/water_payment_notifier.dart';

class WaterPaymentPage extends ConsumerStatefulWidget {
  const WaterPaymentPage({super.key});

  @override
  ConsumerState<WaterPaymentPage> createState() => _WaterPaymentPageState();
}

class _WaterPaymentPageState extends ConsumerState<WaterPaymentPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(waterPaymentNotifierProvider.notifier).refresh();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(waterPaymentNotifierProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Water Payments')),
      body: state.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text(_errorMessage(err))),
        data: (page) => RefreshIndicator(
          onRefresh: () =>
              ref.read(waterPaymentNotifierProvider.notifier).refresh(),
          child: page.items.isEmpty
              ? const Center(child: Text('No payments found.'))
              : ListView.separated(
                  itemCount: page.items.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) =>
                      _PaymentTile(payment: page.items[index]),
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

class _PaymentTile extends StatelessWidget {
  const _PaymentTile({required this.payment});
  final WaterPaymentModel payment;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(payment.consumerName),
      subtitle: Text('${payment.paymentNumber} · ${payment.paymentDate}'),
      trailing: Text(
        'Rs. ${payment.paidAmount.toStringAsFixed(0)}',
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          color: Colors.green,
        ),
      ),
    );
  }
}

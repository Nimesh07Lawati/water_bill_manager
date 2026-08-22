// lib/app/comitee/features/receipt/presentation/water_receipt_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_bill_manager/app/app_core/constants/enums/payment_methods.dart';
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
    final theme = Theme.of(context);
    final state = ref.watch(waterReceiptNotifierProvider);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        title: Text(
          'Water Receipts',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.onSurface,
          ),
        ),
        backgroundColor: theme.colorScheme.surface,
        foregroundColor: theme.colorScheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
      ),
      body: state.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => _ErrorView(
          message: _errorMessage(err),
          onRetry: () =>
              ref.read(waterReceiptNotifierProvider.notifier).refresh(),
        ),
        data: (page) => RefreshIndicator(
          onRefresh: () =>
              ref.read(waterReceiptNotifierProvider.notifier).refresh(),
          child: page.items.isEmpty
              ? const _EmptyView()
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemCount: page.items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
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

// ── Receipt tile ─────────────────────────────────────────────────────────────

class _ReceiptTile extends StatelessWidget {
  const _ReceiptTile({required this.receipt});
  final WaterReceiptModel receipt;

  static const _methodIcons = {
    PaymentMethod.cash: Icons.payments_rounded,
    PaymentMethod.creditCard: Icons.credit_card_rounded,
    PaymentMethod.debitCard: Icons.credit_card_rounded,
    PaymentMethod.bankTransfer: Icons.account_balance_rounded,
    PaymentMethod.mobilePayment: Icons.phone_android_rounded,
    PaymentMethod.cheque: Icons.receipt_long_rounded,
  };

  String _methodLabel(PaymentMethod m) {
    switch (m) {
      case PaymentMethod.cash:
        return 'Cash';
      case PaymentMethod.creditCard:
        return 'Credit Card';
      case PaymentMethod.debitCard:
        return 'Debit Card';
      case PaymentMethod.bankTransfer:
        return 'Bank Transfer';
      case PaymentMethod.mobilePayment:
        return 'Mobile Payment';
      case PaymentMethod.cheque:
        return 'Cheque';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final method = PaymentMethod.fromInt(receipt.paymentMethod);
    final icon = _methodIcons[method] ?? Icons.receipt_long_rounded;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.15),
        ),
      ),
      child: Column(
        children: [
          // ── Header: icon | centered title | method chip ────────────────
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Colors.purple.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: Colors.purple, size: 20),
              ),
              Expanded(
                child: Center(
                  child: Text(
                    'Jalakanya Khaneypani',
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.purple.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _methodLabel(method),
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: Colors.purple.shade700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),

          // ── Receipt date — below the header, matching bill/payment tiles
          Align(
            alignment: Alignment.center,
            child: Text(
              receipt.receiptDate,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Divider(
            height: 1,
            color: theme.colorScheme.outline.withValues(alpha: 0.1),
          ),
          const SizedBox(height: 12),

          // ── Fields — table format ────────────────────────────────────
          Table(
            columnWidths: const {0: FlexColumnWidth(1), 1: FlexColumnWidth(1)},
            children: [
              _row(theme, 'Receipt Number', receipt.receiptNo),
              _row(theme, 'Payment Number', receipt.paymentNumber),
              _row(
                theme,
                'Amount Paid',
                'Rs. ${receipt.paidAmount.toStringAsFixed(0)}',
                valueColor: Colors.purple.shade700,
                bold: true,
                isLast: true,
              ),
            ],
          ),
        ],
      ),
    );
  }

  TableRow _row(
    ThemeData theme,
    String label,
    String value, {
    Color? valueColor,
    bool bold = false,
    bool isLast = false,
  }) {
    return TableRow(
      decoration: isLast
          ? null
          : BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: theme.colorScheme.outline.withValues(alpha: 0.08),
                ),
              ),
            ),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 7),
          child: Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 7),
          child: Text(
            value,
            textAlign: TextAlign.right,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
              color: valueColor,
            ),
          ),
        ),
      ],
    );
  }
}

// ── Empty state ───────────────────────────────────────────────────────────────

class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerLow,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.description_outlined,
                  size: 40,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'No receipts found',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Receipts will appear here once issued',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Error state ───────────────────────────────────────────────────────────────

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              size: 40,
              color: Colors.redAccent,
            ),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            OutlinedButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}

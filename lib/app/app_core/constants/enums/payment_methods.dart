// lib/app/app_core/enums/payment_method.dart

enum PaymentMethod {
  cash(1),
  creditCard(2),
  debitCard(3),
  bankTransfer(4),
  mobilePayment(5),
  cheque(6);

  const PaymentMethod(this.value);
  final int value;

  static PaymentMethod fromInt(int value) {
    return PaymentMethod.values.firstWhere(
      (m) => m.value == value,
      orElse: () => PaymentMethod.cash,
    );
  }

  String get label => switch (this) {
    PaymentMethod.cash => 'Cash',
    PaymentMethod.creditCard => 'Credit Card',
    PaymentMethod.debitCard => 'Debit Card',
    PaymentMethod.bankTransfer => 'Bank Transfer',
    PaymentMethod.mobilePayment => 'Mobile Payment',
    PaymentMethod.cheque => 'Cheque',
  };
}

class CreateBillArgs {
  final String? customerName;
  final String? meterNumber;
  final String? billMonth;
  final int? previousReading;

  const CreateBillArgs({
    this.customerName,
    this.meterNumber,
    this.billMonth,
    this.previousReading,
  });
}

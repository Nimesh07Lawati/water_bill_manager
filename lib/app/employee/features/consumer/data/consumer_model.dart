class Consumer {
  final String id;
  final String name;
  final String address;
  final String phone;
  final double dueAmount;
  final bool isPaid;
  final String lastBillDate;

  const Consumer({
    required this.id,
    required this.name,
    required this.address,
    required this.phone,
    required this.dueAmount,
    required this.isPaid,
    required this.lastBillDate,
  });
}

// Dummy data — replace with API call
final dummyConsumers = [
  const Consumer(
    id: 'WB-00421',
    name: 'Raman Upanya',
    address: 'Damak-8, Jhapa',
    phone: '+977 9816068002',
    dueAmount: 850,
    isPaid: false,
    lastBillDate: 'Jun 15, 2025',
  ),
  const Consumer(
    id: 'WB-00422',
    name: 'Sita Sharma',
    address: 'Damak-5, Jhapa',
    phone: '+977 9801234567',
    dueAmount: 0,
    isPaid: true,
    lastBillDate: 'Jun 10, 2025',
  ),
  const Consumer(
    id: 'WB-00423',
    name: 'Hari Prasad',
    address: 'Damak-3, Jhapa',
    phone: '+977 9845678901',
    dueAmount: 1200,
    isPaid: false,
    lastBillDate: 'May 28, 2025',
  ),
  const Consumer(
    id: 'WB-00424',
    name: 'Gita Thapa',
    address: 'Damak-1, Jhapa',
    phone: '+977 9823456789',
    dueAmount: 0,
    isPaid: true,
    lastBillDate: 'Jun 12, 2025',
  ),
  const Consumer(
    id: 'WB-00425',
    name: 'Bikash Rai',
    address: 'Damak-6, Jhapa',
    phone: '+977 9867890123',
    dueAmount: 640,
    isPaid: false,
    lastBillDate: 'Jun 1, 2025',
  ),
];

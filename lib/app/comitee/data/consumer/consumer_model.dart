// ── Model ─────────────────────────────────────────────────────────────────────

class ConsumerModel {
  final String id;
  final String name;
  final String address;
  final String meterNumber;
  final String lastReading;
  final double outstandingDue;
  final bool isActive;

  const ConsumerModel({
    required this.id,
    required this.name,
    required this.address,
    required this.meterNumber,
    required this.lastReading,
    required this.outstandingDue,
    required this.isActive,
  });

  ConsumerModel copyWith({
    String? name,
    String? address,
    String? meterNumber,
    bool? isActive,
  }) => ConsumerModel(
    id: id,
    name: name ?? this.name,
    address: address ?? this.address,
    meterNumber: meterNumber ?? this.meterNumber,
    lastReading: lastReading,
    outstandingDue: outstandingDue,
    isActive: isActive ?? this.isActive,
  );
}

// ── Stub data (replace with Riverpod provider + API) ──────────────────────────

final stubConsumers = [
  const ConsumerModel(
    id: 'WB-00421',
    name: 'Raman Upanya',
    address: 'Damak-1, Jhapa',
    meterNumber: 'MT-1021',
    lastReading: '1,245 L',
    outstandingDue: 450,
    isActive: true,
  ),
  const ConsumerModel(
    id: 'WB-00422',
    name: 'Sita Sharma',
    address: 'Damak-3, Jhapa',
    meterNumber: 'MT-1022',
    lastReading: '980 L',
    outstandingDue: 0,
    isActive: true,
  ),
  const ConsumerModel(
    id: 'WB-00423',
    name: 'Hari Prasad',
    address: 'Damak-6, Jhapa',
    meterNumber: 'MT-1023',
    lastReading: '1,102 L',
    outstandingDue: 1200,
    isActive: true,
  ),
  const ConsumerModel(
    id: 'WB-00424',
    name: 'Gita Thapa',
    address: 'Damak-1, Jhapa',
    meterNumber: 'MT-1024',
    lastReading: '870 L',
    outstandingDue: 320,
    isActive: true,
  ),
  const ConsumerModel(
    id: 'WB-00425',
    name: 'Bikash Rai',
    address: 'Damak-6, Jhapa',
    meterNumber: 'MT-1025',
    lastReading: '1,340 L',
    outstandingDue: 0,
    isActive: false,
  ),
  const ConsumerModel(
    id: 'WB-00426',
    name: 'Sunita Karki',
    address: 'Damak-4, Jhapa',
    meterNumber: 'MT-1026',
    lastReading: '760 L',
    outstandingDue: 880,
    isActive: true,
  ),
  const ConsumerModel(
    id: 'WB-00427',
    name: 'Dipak Gurung',
    address: 'Damak-2, Jhapa',
    meterNumber: 'MT-1027',
    lastReading: '2,010 L',
    outstandingDue: 0,
    isActive: false,
  ),
  const ConsumerModel(
    id: 'WB-00428',
    name: 'Kamala Limbu',
    address: 'Damak-5, Jhapa',
    meterNumber: 'MT-1028',
    lastReading: '1,555 L',
    outstandingDue: 650,
    isActive: true,
  ),
];

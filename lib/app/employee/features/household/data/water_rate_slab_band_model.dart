/// One unit band inside a water rate slab, as returned by
/// `KhaneyPaniSetUp/WaterRateSlab?rateSlabId=`.
///
/// A slab is a ladder of these: each band charges [ratePerUnit] for
/// consumption falling between [fromUnit] and [toUnit].
///
/// Unlike the list endpoints, this one hands back PascalCase keys and a
/// bare `Data` array rather than a paginated `Data.Items` object.
class WaterRateSlabBand {
  const WaterRateSlabBand({
    required this.waterTariffId,
    required this.slabNumber,
    required this.fromUnit,
    required this.toUnit,
    required this.ratePerUnit,
  });

  final String waterTariffId;
  final int slabNumber;
  final int fromUnit;

  /// Null on the top band — it runs to whatever the meter reads.
  final int? toUnit;

  final double ratePerUnit;

  /// True when this band has no upper limit.
  bool get isOpenEnded => toUnit == null;

  factory WaterRateSlabBand.fromJson(Map<String, dynamic> json) =>
      WaterRateSlabBand(
        waterTariffId: json['WaterTariffId'] as String? ?? '',
        slabNumber: json['SlabNumber'] as int? ?? 0,
        fromUnit: json['FromUnit'] as int? ?? 0,
        toUnit: json['ToUnit'] as int?,
        ratePerUnit: (json['RatePerUnit'] as num?)?.toDouble() ?? 0,
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'WaterTariffId': waterTariffId,
    'SlabNumber': slabNumber,
    'FromUnit': fromUnit,
    'ToUnit': toUnit,
    'RatePerUnit': ratePerUnit,
  };
}

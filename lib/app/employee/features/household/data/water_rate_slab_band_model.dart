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

/// Reports where a slab's ladder fails to price every unit.
///
/// The endpoint is meant to return a rate for every unit range, starting at
/// 1 and running unbroken to an open-ended top band. Older slabs on the
/// server start at 11 or 51 and leave the units beneath them unpriced, so
/// this makes a malformed ladder visible where the slab is chosen rather
/// than leaving it to surface as a wrong bill.
///
/// Returns an empty list for a sound ladder.
List<String> slabCoverageIssues(List<WaterRateSlabBand> bands) {
  if (bands.isEmpty) return const [];

  final issues = <String>[];
  final sorted = [...bands]..sort((a, b) => a.fromUnit.compareTo(b.fromUnit));

  final first = sorted.first;
  if (first.fromUnit > 1) {
    issues.add(
      'Units 1\u2013${first.fromUnit - 1} are not priced \u2014 this slab '
      'starts at ${first.fromUnit}.',
    );
  }

  for (var i = 0; i < sorted.length - 1; i++) {
    final band = sorted[i];
    final next = sorted[i + 1];
    if (band.isOpenEnded) {
      issues.add('Band ${band.slabNumber} is open-ended but is not the last.');
      continue;
    }
    final expected = band.toUnit! + 1;
    if (next.fromUnit > expected) {
      issues.add(
        'Units $expected\u2013${next.fromUnit - 1} are not priced by any band.',
      );
    } else if (next.fromUnit < expected) {
      issues.add(
        'Bands ${band.slabNumber} and ${next.slabNumber} overlap at unit '
        '${next.fromUnit}.',
      );
    }
  }

  if (!sorted.last.isOpenEnded) {
    issues.add(
      'Nothing is priced above unit ${sorted.last.toUnit} \u2014 the top band '
      'has an upper limit.',
    );
  }

  return issues;
}

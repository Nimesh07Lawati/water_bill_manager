/// A water rate slab option, as returned by
/// `KhaneyPaniSetUp/FilterWaterRateSlab`.
///
/// The endpoint hands back only an id and a display name — the slab's
/// actual rate bands live server-side and are applied at billing time, so
/// there is nothing else for the household form to carry.
class WaterRateSlab {
  const WaterRateSlab({required this.id, required this.name});

  final String id;
  final String name;

  factory WaterRateSlab.fromJson(Map<String, dynamic> json) => WaterRateSlab(
    id: json['id'] as String? ?? '',
    name: json['name'] as String? ?? '',
  );

  Map<String, dynamic> toJson() => <String, dynamic>{'id': id, 'name': name};

  // Identity by id, so a slab selected in code — resolved from the id the
  // transaction-details endpoint reports for a household — matches the
  // instance in a dropdown's item list rather than relying on the two being
  // the same object.
  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is WaterRateSlab && other.id == id);

  @override
  int get hashCode => id.hashCode;
}

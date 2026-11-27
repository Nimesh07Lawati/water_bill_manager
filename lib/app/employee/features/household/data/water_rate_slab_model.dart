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
}

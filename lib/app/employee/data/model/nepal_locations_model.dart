import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';

class NepalMunicipality {
  final int id;
  final String name;
  final String type;
  const NepalMunicipality({
    required this.id,
    required this.name,
    required this.type,
  });

  factory NepalMunicipality.fromJson(Map<String, dynamic> j) =>
      NepalMunicipality(id: j['id'], name: j['name'], type: j['type']);
}

class NepalDistrict {
  final int id;
  final String name;
  final List<NepalMunicipality> municipalities;
  const NepalDistrict({
    required this.id,
    required this.name,
    required this.municipalities,
  });

  factory NepalDistrict.fromJson(Map<String, dynamic> j) => NepalDistrict(
    id: j['id'],
    name: j['name'],
    municipalities: (j['municipalities'] as List)
        .map((e) => NepalMunicipality.fromJson(e))
        .toList(),
  );
}

class NepalProvince {
  final int id;
  final String name;
  final List<NepalDistrict> districts;
  const NepalProvince({
    required this.id,
    required this.name,
    required this.districts,
  });

  factory NepalProvince.fromJson(Map<String, dynamic> j) => NepalProvince(
    id: j['id'],
    name: j['name'],
    districts: (j['districts'] as List)
        .map((e) => NepalDistrict.fromJson(e))
        .toList(),
  );
}

/// Loads and caches the province → district → municipality tree from assets.
class NepalLocationData {
  static List<NepalProvince>? _cache;

  static Future<List<NepalProvince>> load() async {
    if (_cache != null) return _cache!;
    final raw = await rootBundle.loadString('assets/data/nepal_locations.json');
    final decoded = jsonDecode(raw) as List;
    _cache = decoded.map((e) => NepalProvince.fromJson(e)).toList();
    return _cache!;
  }
}

final nepalProvincesProvider = FutureProvider<List<NepalProvince>>((ref) {
  return NepalLocationData.load();
});

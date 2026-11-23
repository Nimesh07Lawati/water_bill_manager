import 'package:water_bill_manager/app/app_core/utility/geo_coordinates.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:water_bill_manager/app/app_core/extension/page_route_extension.dart';

class PickLocationPage extends StatefulWidget {
  const PickLocationPage({super.key, this.initialLocation});

  final LatLng? initialLocation;

  @override
  State<PickLocationPage> createState() => _PickLocationPageState();
}

class _PickLocationPageState extends State<PickLocationPage> {
  static const _defaultCenter = LatLng(27.7172, 85.3240); // Kathmandu fallback
  final _mapController = MapController();
  LatLng? _picked;

  @override
  void initState() {
    super.initState();
    _picked = widget.initialLocation;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pick Household Location'),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: Colors.white,
        actions: [
          TextButton(
            onPressed: _picked == null
                ? null
                : () => Navigator.of(context).pop(_picked),
            child: Text(
              'Confirm',
              style: TextStyle(
                color: _picked == null
                    ? Colors.white.withValues(alpha: 0.5)
                    : Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: widget.initialLocation ?? _defaultCenter,
              initialZoom: 14,
              onTap: (tapPosition, latLng) {
                // flutter_map reports an *unwrapped* longitude once the user
                // pans past the antimeridian — tap after a lap east and it
                // hands back 378.05 rather than 18.05. Saved verbatim, that
                // value later crashes the map view's LatLngBounds, so fold it
                // back here, at the point it enters the record.
                setState(
                  () => _picked = LatLng(
                    latLng.latitude,
                    normalizeLongitude(latLng.longitude),
                  ),
                );
              },
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName:
                    'com.yourorg.water_bill_manager', // set to your actual applicationId
              ),
              if (_picked != null)
                MarkerLayer(
                  markers: [
                    Marker(
                      point: _picked!,
                      width: 40,
                      height: 40,
                      child: Icon(
                        Icons.location_on_rounded,
                        color: theme.colorScheme.primary,
                        size: 40,
                      ),
                    ),
                  ],
                ),
            ],
          ),
          if (_picked != null)
            Positioned(
              left: 16,
              right: 16,
              bottom: 16,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: const [
                    BoxShadow(color: Colors.black26, blurRadius: 6),
                  ],
                ),
                child: Text(
                  'Lat: ${_picked!.latitude.toStringAsFixed(6)}, '
                  'Lng: ${_picked!.longitude.toStringAsFixed(6)}',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

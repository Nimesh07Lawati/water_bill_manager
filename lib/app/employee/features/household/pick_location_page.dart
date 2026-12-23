import 'package:geolocator/geolocator.dart';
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
  final _permissionService = const PermissionService();

  LatLng? _picked;
  LatLng? _currentPosition;
  bool _isMapReady = false;
  bool _hasFramedCamera = false;
  bool _isLocating = false;

  @override
  void initState() {
    super.initState();
    _picked = widget.initialLocation;
    _requestPermissionAndLocate();
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  Future<void> _requestPermissionAndLocate({bool recenter = false}) async {
    final result = await _permissionService.request(AppPermission.location);
    if (!mounted) return;

    if (result == PermissionResult.granted) {
      await _fetchCurrentPosition(recenter: recenter);
      return;
    }

    if (recenter) {
      final isPermanent = result == PermissionResult.permanentlyDenied;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isPermanent
                ? 'Location permission is denied. Enable it in settings.'
                : 'Location permission is needed to show your location.',
          ),
          action: isPermanent
              ? SnackBarAction(
                  label: 'Settings',
                  onPressed: _permissionService.openSettings,
                )
              : null,
        ),
      );
    }
  }

  Future<void> _fetchCurrentPosition({bool recenter = false}) async {
    if (_isLocating) return;
    setState(() => _isLocating = true);

    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
        ),
      );
      if (!mounted) return;
      setState(() {
        _currentPosition = LatLng(position.latitude, position.longitude);
      });
    } catch (_) {
      if (mounted && recenter) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not get your location. Is GPS on?'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLocating = false);
    }

    if (!mounted) return;
    if (recenter) {
      _recenterOnMe();
    } else {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _centerOnCurrentIfUnset(),
      );
    }
  }

  void _centerOnCurrentIfUnset() {
    if (!_isMapReady || !mounted || _hasFramedCamera) return;
    if (widget.initialLocation != null || _picked != null) {
      _hasFramedCamera = true;
      return;
    }
    final position = _currentPosition;
    if (position == null) return;
    _mapController.move(position, 16);
    _hasFramedCamera = true;
  }

  void _recenterOnMe() {
    final position = _currentPosition;
    if (position == null || !_isMapReady) return;
    _mapController.move(position, 16);
    _hasFramedCamera = true;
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
              onMapReady: () {
                _isMapReady = true;
                _centerOnCurrentIfUnset();
              },
              onTap: (tapPosition, latLng) {
                // flutter_map reports an *unwrapped* longitude once the user
                // pans past the antimeridian — tap after a lap east and it
                // hands back 378.05 rather than 18.05. Saved verbatim, that
                // value later crashes the map view's LatLngBounds, so fold it
                // back here, at the point it enters the record.
                _hasFramedCamera = true;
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
              MarkerLayer(
                markers: [
                  if (_currentPosition != null)
                    Marker(
                      point: _currentPosition!,
                      width: 24,
                      height: 24,
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.blue,
                          border: Border.all(color: Colors.white, width: 3),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.3),
                              blurRadius: 4,
                            ),
                          ],
                        ),
                      ),
                    ),
                  if (_picked != null)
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
          Positioned(
            top: 12,
            right: 12,
            child: _MapControlButton(
              icon: Icons.my_location_rounded,
              tooltip: 'Centre on my location',
              isBusy: _isLocating,
              onTap: () {
                if (_currentPosition != null) {
                  _recenterOnMe();
                } else {
                  _requestPermissionAndLocate(recenter: true);
                }
              },
            ),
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

class _MapControlButton extends StatelessWidget {
  const _MapControlButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.isBusy = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(12),
      elevation: 2,
      child: Tooltip(
        message: tooltip,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: isBusy ? null : onTap,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: SizedBox(
              width: 20,
              height: 20,
              child: isBusy
                  ? const CircularProgressIndicator(strokeWidth: 2)
                  : Icon(icon, size: 20, color: theme.colorScheme.primary),
            ),
          ),
        ),
      ),
    );
  }
}

import 'dart:async';

import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';
import 'package:water_bill_manager/app/employee/data/model/house_hold_model.dart';
import 'package:water_bill_manager/app/employee/presentation/widgets/permission_denied_view.dart';

/// Map view for a list of households, backed by OpenStreetMap tiles via
/// flutter_map (no API key / billing needed, unlike Google Maps).
/// Shows device location (fetched manually via geolocator — flutter_map
/// has no built-in "my location" layer) and a marker per household.
class HouseholdMapView extends StatefulWidget {
  const HouseholdMapView({super.key, required this.items});

  final List<HouseholdItem> items;

  @override
  State<HouseholdMapView> createState() => _HouseholdMapViewState();
}

class _HouseholdMapViewState extends State<HouseholdMapView>
    with WidgetsBindingObserver {
  final MapController _mapController = MapController();
  final _permissionService = const PermissionService();

  String? _selectedHouseholdId;
  PermissionResult? _permissionResult;
  LatLng? _currentPosition;
  bool _hasFitBounds = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _requestPermission();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        _permissionResult == PermissionResult.permanentlyDenied) {
      _requestPermission();
    }
  }

  @override
  void didUpdateWidget(covariant HouseholdMapView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.items != widget.items) {
      _hasFitBounds = false;
      WidgetsBinding.instance.addPostFrameCallback((_) => _fitBounds());
    }
  }

  Future<void> _requestPermission() async {
    final result = await _permissionService.request(AppPermission.location);
    if (!mounted) return;
    setState(() => _permissionResult = result);

    if (result == PermissionResult.granted) {
      await _fetchCurrentPosition();
    }
  }

  Future<void> _fetchCurrentPosition() async {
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
      // Location fetch failed (e.g. GPS off) — map still works, just
      // without the device-location marker.
    }

    WidgetsBinding.instance.addPostFrameCallback((_) => _fitBounds());
  }

  void _onMarkerTap(HouseholdItem item) {
    setState(() => _selectedHouseholdId = item.id);
  }

  LatLng get _initialCenter {
    final located = widget.items.where((i) => i.hasLocation).toList();
    if (located.isNotEmpty) {
      final avgLat =
          located.map((i) => i.latitude).reduce((a, b) => a + b) /
          located.length;
      final avgLng =
          located.map((i) => i.longitude).reduce((a, b) => a + b) /
          located.length;
      return LatLng(avgLat, avgLng);
    }
    if (_currentPosition != null) return _currentPosition!;
    // Default: center of Nepal
    return const LatLng(28.3949, 84.1240);
  }

  /// Fit the camera to show all household markers + device location.
  void _fitBounds() {
    final located = widget.items.where((i) => i.hasLocation).toList();
    final points = [
      ...located.map((i) => LatLng(i.latitude, i.longitude)),
      if (_currentPosition != null) _currentPosition!,
    ];

    if (points.length < 2) return;

    _mapController.fitCamera(
      CameraFit.bounds(
        bounds: LatLngBounds.fromPoints(points),
        padding: const EdgeInsets.all(60),
      ),
    );
    _hasFitBounds = true;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (_permissionResult == null) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_permissionResult == PermissionResult.denied) {
      return PermissionDeniedView(
        isPermanent: false,
        permissionLabel: 'Location',
        onRetry: _requestPermission,
      );
    }

    if (_permissionResult == PermissionResult.permanentlyDenied) {
      return PermissionDeniedView(
        isPermanent: true,
        permissionLabel: 'Location',
        onRetry: _requestPermission,
        onOpenSettings: _permissionService.openSettings,
      );
    }

    final locatedItems = widget.items.where((i) => i.hasLocation).toList();

    if (locatedItems.isEmpty && _currentPosition == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.location_off_rounded,
                size: 48,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.3),
              ),
              const SizedBox(height: 12),
              Text(
                'No households with location data',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final selectedItem = _selectedHouseholdId != null
        ? widget.items.where((i) => i.id == _selectedHouseholdId).firstOrNull
        : null;

    return Stack(
      children: [
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: _initialCenter,
            initialZoom: 13,
            onTap: (_, _) => setState(() => _selectedHouseholdId = null),
            onMapReady: () {
              if (!_hasFitBounds) {
                Future.delayed(const Duration(milliseconds: 300), _fitBounds);
              }
            },
          ),
          children: [
            // OpenStreetMap standard tile server — no key required.
            // For production at scale, consider a dedicated tile
            // provider (MapTiler, Stadia Maps, etc.) per OSM's usage
            // policy: https://operations.osmfoundation.org/policies/tiles/
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName:
                  'com.elitespace.waterbillmanager', // update to your actual applicationId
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
                ...locatedItems.map(
                  (item) => Marker(
                    point: LatLng(item.latitude, item.longitude),
                    width: 40,
                    height: 40,
                    child: GestureDetector(
                      onTap: () => _onMarkerTap(item),
                      child: Icon(
                        Icons.location_on_rounded,
                        color: item.id == _selectedHouseholdId
                            ? theme.colorScheme.secondary
                            : theme.colorScheme.primary,
                        size: 40,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),

        // Marker count badge
        Positioned(
          top: 12,
          left: 12,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.location_on_rounded,
                  size: 16,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 6),
                Text(
                  '${locatedItems.length} household${locatedItems.length == 1 ? '' : 's'}',
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),

        // Fit-all button
        Positioned(
          top: 12,
          right: 12,
          child: Material(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            elevation: 2,
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: _fitBounds,
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Icon(
                  Icons.fit_screen_rounded,
                  size: 20,
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
          ),
        ),

        if (selectedItem != null)
          Positioned(
            bottom: 16,
            left: 16,
            right: 16,
            child: _MapHouseholdCard(item: selectedItem),
          ),
      ],
    );
  }
}

// ── Map bottom card ───────────────────────────────────────────────────────
// (unchanged from the google_maps_flutter version — no LatLng/Marker
// dependency in this widget, so nothing to swap here)

class _MapHouseholdCard extends StatelessWidget {
  const _MapHouseholdCard({required this.item});
  final HouseholdItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  theme.colorScheme.primary,
                  theme.colorScheme.secondary,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Center(
              child: Text(
                item.consumerName.isNotEmpty
                    ? item.consumerName[0].toUpperCase()
                    : '?',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  item.consumerName,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      Icons.speed_rounded,
                      size: 14,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        item.meterNumber,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.6,
                          ),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      size: 14,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        '${item.tole}, Ward ${item.wardNumber}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.6,
                          ),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                Text(
                  '${item.latitude.toStringAsFixed(2)}°',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '${item.longitude.toStringAsFixed(2)}°',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

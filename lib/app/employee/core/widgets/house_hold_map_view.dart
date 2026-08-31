import 'dart:async';

import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';
import 'package:water_bill_manager/app/employee/features/home/data/house_hold_model.dart';
import 'package:water_bill_manager/app/employee/core/widgets/permission_denied_view.dart';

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

  /// MapController throws if used before FlutterMap has rendered once, so
  /// every camera move is gated on this. Location can resolve faster than
  /// the first frame (a cached GPS fix returns almost immediately), which
  /// is exactly the race that used to throw.
  bool _isMapReady = false;

  /// Whether the camera has already been framed to the markers, so a later
  /// location fix doesn't yank the map out from under the user.
  bool _hasFitBounds = false;

  bool _isLocating = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _requestPermission();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _mapController.dispose();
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
    // Compare the located points, not list identity: the parent rebuilds
    // with a fresh List instance on every state change, and identity
    // comparison would re-frame the camera constantly, fighting the user's
    // panning.
    if (!_sameLocations(oldWidget.items, widget.items)) {
      _hasFitBounds = false;
      // Drop a selection whose household is no longer in the list.
      if (_selectedHouseholdId != null &&
          !widget.items.any((i) => i.id == _selectedHouseholdId)) {
        _selectedHouseholdId = null;
      }
      WidgetsBinding.instance.addPostFrameCallback((_) => _fitBounds());
    }
  }

  static bool _sameLocations(List<HouseholdItem> a, List<HouseholdItem> b) {
    if (identical(a, b)) return true;
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i].id != b[i].id ||
          a[i].latitude != b[i].latitude ||
          a[i].longitude != b[i].longitude) {
        return false;
      }
    }
    return true;
  }

  Future<void> _requestPermission() async {
    final result = await _permissionService.request(AppPermission.location);
    if (!mounted) return;
    setState(() => _permissionResult = result);

    if (result == PermissionResult.granted) {
      await _fetchCurrentPosition();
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
      // Location fetch failed (e.g. GPS off) — map still works, just
      // without the device-location marker.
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
      WidgetsBinding.instance.addPostFrameCallback((_) => _fitBounds());
    }
  }

  void _recenterOnMe() {
    final position = _currentPosition;
    if (position == null || !_isMapReady) return;
    _mapController.move(position, 16);
  }

  void _onMarkerTap(HouseholdItem item) {
    setState(() => _selectedHouseholdId = item.id);
    if (_isMapReady) {
      _mapController.move(
        LatLng(item.latitude, item.longitude),
        _mapController.camera.zoom,
      );
    }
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
    if (!_isMapReady || !mounted) return;

    final located = widget.items.where((i) => i.hasLocation).toList();
    final points = [
      ...located.map((i) => LatLng(i.latitude, i.longitude)),
      ?_currentPosition,
    ];

    if (points.isEmpty) return;

    // A single point has no extent to fit — CameraFit.bounds on a
    // degenerate box zooms to the maximum, so centre on it instead.
    if (points.length == 1) {
      _mapController.move(points.first, 16);
      _hasFitBounds = true;
      return;
    }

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
            // OSM has no tiles past z19 — without a cap, zooming further
            // just renders empty grey.
            maxZoom: 19,
            minZoom: 3,
            backgroundColor: theme.colorScheme.surfaceContainerLow,
            // Rotation is disabled deliberately: there is no compass or
            // reset control here, so a map accidentally rotated by a
            // two-finger twist is very hard for a meter reader to undo.
            interactionOptions: const InteractionOptions(
              flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
            ),
            onTap: (_, _) => setState(() => _selectedHouseholdId = null),
            onMapReady: () {
              _isMapReady = true;
              if (!_hasFitBounds) _fitBounds();
            },
          ),
          children: [
            // OpenStreetMap standard tile server — no key required.
            // For production at scale, consider a dedicated tile
            // provider (MapTiler, Stadia Maps, etc.) per OSM's usage
            // policy: https://operations.osmfoundation.org/policies/tiles/
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              // Must match the real applicationId — OSM blocks requests
              // with a missing or generic User-Agent.
              userAgentPackageName: 'com.example.water_bill_manager',
              maxNativeZoom: 19,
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
                ...locatedItems.map((item) {
                  final isSelected = item.id == _selectedHouseholdId;
                  return Marker(
                    point: LatLng(item.latitude, item.longitude),
                    width: 48,
                    height: 48,
                    // A pin points down, so its tip — not its centre — is
                    // what sits on the coordinate. Without this every pin
                    // is drawn half its height below the real location.
                    alignment: Alignment.topCenter,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => _onMarkerTap(item),
                      child: AnimatedScale(
                        duration: const Duration(milliseconds: 180),
                        curve: Curves.easeOut,
                        scale: isSelected ? 1.25 : 1,
                        alignment: Alignment.bottomCenter,
                        child: Icon(
                          Icons.location_on_rounded,
                          color: isSelected
                              ? theme.colorScheme.secondary
                              : theme.colorScheme.primary,
                          size: 40,
                          shadows: const [
                            Shadow(color: Colors.black38, blurRadius: 4),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),

            // Required by the OpenStreetMap tile usage policy. Collapsed
            // to a small info button so it never competes with the map.
            const RichAttributionWidget(
              alignment: AttributionAlignment.bottomRight,
              attributions: [
                TextSourceAttribution('OpenStreetMap contributors'),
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

        // Map controls
        Positioned(
          top: 12,
          right: 12,
          child: Column(
            children: [
              _MapControlButton(
                icon: Icons.fit_screen_rounded,
                tooltip: 'Fit all households',
                onTap: _fitBounds,
              ),
              const SizedBox(height: 8),
              _MapControlButton(
                icon: Icons.my_location_rounded,
                tooltip: 'Centre on my location',
                isBusy: _isLocating,
                onTap: () {
                  if (_currentPosition != null) {
                    _recenterOnMe();
                  } else {
                    _fetchCurrentPosition(recenter: true);
                  }
                },
              ),
            ],
          ),
        ),

        if (selectedItem != null)
          Positioned(
            // Clears the attribution button so it stays visible while a
            // household is selected.
            bottom: 44,
            left: 16,
            right: 16,
            child: _MapHouseholdCard(
              item: selectedItem,
              onClose: () => setState(() => _selectedHouseholdId = null),
            ),
          ),
      ],
    );
  }
}

// ── Map control button ────────────────────────────────────────────────────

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

// ── Map bottom card ───────────────────────────────────────────────────────

class _MapHouseholdCard extends StatelessWidget {
  const _MapHouseholdCard({required this.item, required this.onClose});

  final HouseholdItem item;
  final VoidCallback onClose;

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
          const SizedBox(width: 8),
          IconButton(
            onPressed: onClose,
            tooltip: 'Close',
            visualDensity: VisualDensity.compact,
            icon: Icon(
              Icons.close_rounded,
              size: 18,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
            ),
          ),
        ],
      ),
    );
  }
}

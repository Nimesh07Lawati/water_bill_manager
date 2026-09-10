import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';
import 'package:water_bill_manager/app/employee/features/home/data/house_hold_model.dart';
import 'package:water_bill_manager/app/employee/core/services/geocoding_service.dart';
import 'package:water_bill_manager/app/employee/core/widgets/permission_denied_view.dart';

/// Map view for a list of households, backed by OpenStreetMap tiles via
/// flutter_map (no API key / billing needed, unlike Google Maps).
/// Shows device location (fetched manually via geolocator — flutter_map
/// has no built-in "my location" layer) and a marker per household, plus a
/// search box for jumping to a household or any place on the map.
class HouseholdMapView extends StatefulWidget {
  const HouseholdMapView({
    super.key,
    required this.items,
    this.focusedHouseholdId,
  });

  final List<HouseholdItem> items;

  /// Opens on this household — selected, with its card up and the camera
  /// zoomed to it — instead of framing the whole list. Used when arriving
  /// from a consumer row, where the point of the map is that one house.
  ///
  /// The rest of [items] is still drawn, so the neighbourhood stays visible
  /// and 'Fit all households' still does something useful. Ignored when the
  /// id is not in [items] or that household has no coordinates.
  final String? focusedHouseholdId;

  @override
  State<HouseholdMapView> createState() => _HouseholdMapViewState();
}

class _HouseholdMapViewState extends State<HouseholdMapView>
    with WidgetsBindingObserver {
  final MapController _mapController = MapController();
  final _permissionService = const PermissionService();
  final _geocodingService = GeocodingService();

  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();

  /// Nominatim allows ~1 request/second, and a request per keystroke would
  /// both break that and waste the user's data.
  Timer? _searchDebounce;
  CancelToken? _searchCancelToken;

  String _searchQuery = '';
  List<PlaceResult> _placeResults = const [];
  bool _isSearching = false;
  bool _searchFailed = false;

  /// Panel visibility is explicit rather than derived from the query, so
  /// picking a result can close the list while leaving the text in place.
  bool _showSearchResults = false;

  /// The place the user searched for and picked, pinned on the map until
  /// the search is cleared.
  PlaceResult? _selectedPlace;

  String? _selectedHouseholdId;
  PermissionResult? _permissionResult;
  LatLng? _currentPosition;

  /// MapController throws if used before FlutterMap has rendered once, so
  /// every camera move is gated on this. Location can resolve faster than
  /// the first frame (a cached GPS fix returns almost immediately), which
  /// is exactly the race that used to throw.
  bool _isMapReady = false;

  /// Whether the opening camera has been applied, so a later location fix
  /// doesn't yank the map out from under the user.
  bool _hasFramedCamera = false;

  bool _isLocating = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Select it up front so the household card is already showing when the
    // map appears, rather than popping in a frame later.
    _selectedHouseholdId = widget.focusedHouseholdId;
    _requestPermission();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _searchDebounce?.cancel();
    _searchCancelToken?.cancel();
    _searchController.dispose();
    _searchFocusNode.dispose();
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
      _hasFramedCamera = false;
      // Drop a selection whose household is no longer in the list.
      if (_selectedHouseholdId != null &&
          !widget.items.any((i) => i.id == _selectedHouseholdId)) {
        _selectedHouseholdId = null;
      }
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _applyOpeningCamera(),
      );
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
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _applyOpeningCamera(),
      );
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

  // ── Search ──────────────────────────────────────────────────────────────

  /// Households whose consumer name, meter number or tole matches the
  /// query. Resolved locally and instantly: a meter reader is far more
  /// likely to be looking for a consumer than for a street name.
  List<HouseholdItem> get _householdMatches {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) return const [];

    return widget.items
        .where(
          (item) =>
              item.hasLocation &&
              (item.consumerName.toLowerCase().contains(query) ||
                  item.meterNumber.toLowerCase().contains(query) ||
                  item.tole.toLowerCase().contains(query)),
        )
        .take(4)
        .toList();
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    // Any in-flight request is for stale text now.
    _searchCancelToken?.cancel();
    _searchCancelToken = null;

    final query = value.trim();
    setState(() {
      _searchQuery = value;
      _showSearchResults = query.isNotEmpty;
      _searchFailed = false;
      _placeResults = const [];
      _isSearching = false;
    });

    if (query.isEmpty) return;

    // "27.7172, 85.3240" pasted from another app should just work, without
    // a round trip to the geocoder.
    final coordinates = _parseCoordinates(query);
    if (coordinates != null) {
      setState(() {
        _placeResults = [
          PlaceResult(
            name:
                '${coordinates.latitude.toStringAsFixed(5)}, '
                '${coordinates.longitude.toStringAsFixed(5)}',
            address: 'Coordinates',
            point: coordinates,
          ),
        ];
      });
      return;
    }

    // Below three characters the geocoder returns near-random matches.
    if (query.length < 3) return;

    setState(() => _isSearching = true);
    _searchDebounce = Timer(
      const Duration(milliseconds: 500),
      () => _runPlaceSearch(query),
    );
  }

  Future<void> _runPlaceSearch(String query) async {
    final cancelToken = CancelToken();
    _searchCancelToken = cancelToken;

    try {
      final results = await _geocodingService.search(
        query,
        near: _isMapReady ? _mapController.camera.center : null,
        cancelToken: cancelToken,
      );
      if (!mounted || cancelToken.isCancelled) return;
      // A newer keystroke already replaced this search.
      if (_searchQuery.trim() != query) return;
      setState(() {
        _placeResults = results;
        _isSearching = false;
      });
    } on DioException catch (error) {
      if (error.type == DioExceptionType.cancel || !mounted) return;
      if (_searchQuery.trim() != query) return;
      setState(() {
        _searchFailed = true;
        _isSearching = false;
      });
    } catch (_) {
      if (!mounted || _searchQuery.trim() != query) return;
      setState(() {
        _searchFailed = true;
        _isSearching = false;
      });
    }
  }

  void _onHouseholdResultTap(HouseholdItem item) {
    _dismissSearch();
    // _onMarkerTap selects and centres at the current zoom; a search
    // result should also zoom in close enough to identify the house.
    _onMarkerTap(item);
    if (_isMapReady) {
      _mapController.move(LatLng(item.latitude, item.longitude), 17);
    }
  }

  void _onPlaceResultTap(PlaceResult place) {
    _dismissSearch();
    setState(() {
      _selectedPlace = place;
      // The place card and the household card share the same slot.
      _selectedHouseholdId = null;
    });

    if (!_isMapReady) return;

    final bounds = place.bounds;
    if (bounds != null) {
      _mapController.fitCamera(
        CameraFit.bounds(
          bounds: LatLngBounds(bounds.southWest, bounds.northEast),
          padding: const EdgeInsets.all(60),
        ),
      );
    } else {
      _mapController.move(place.point, 16);
    }
  }

  /// Hides the results list but keeps the query and any pinned place.
  void _dismissSearch() {
    _searchDebounce?.cancel();
    _searchCancelToken?.cancel();
    _searchCancelToken = null;
    _searchFocusNode.unfocus();
    setState(() {
      _showSearchResults = false;
      _isSearching = false;
    });
  }

  void _clearSearch() {
    _searchController.clear();
    _searchDebounce?.cancel();
    _searchCancelToken?.cancel();
    _searchCancelToken = null;
    _searchFocusNode.unfocus();
    setState(() {
      _searchQuery = '';
      _placeResults = const [];
      _showSearchResults = false;
      _isSearching = false;
      _searchFailed = false;
      _selectedPlace = null;
    });
  }

  /// Parses "27.7172, 85.3240" (comma or whitespace separated) into a point,
  /// or null if the text is not a coordinate pair.
  static LatLng? _parseCoordinates(String raw) {
    final parts = raw
        .split(RegExp(r'[,\s]+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.length != 2) return null;

    final lat = double.tryParse(parts[0]);
    final lng = double.tryParse(parts[1]);
    if (lat == null || lng == null) return null;
    if (lat < -90 || lat > 90 || lng < -180 || lng > 180) return null;

    return LatLng(lat, lng);
  }

  /// The household [HouseholdMapView.focusedHouseholdId] points at, or null
  /// when there is no focus, the id is stale, or it has no coordinates to
  /// move the camera to.
  HouseholdItem? get _focusedItem {
    final id = widget.focusedHouseholdId;
    if (id == null) return null;
    return widget.items.where((i) => i.id == id && i.hasLocation).firstOrNull;
  }

  /// The camera the map opens with: a focused household wins over framing
  /// everything, so arriving from a consumer row lands on that house.
  void _applyOpeningCamera() {
    final focused = _focusedItem;
    if (focused == null) {
      _fitBounds();
      return;
    }

    if (!_isMapReady || !mounted) return;
    _mapController.move(LatLng(focused.latitude, focused.longitude), 17);
    _hasFramedCamera = true;
  }

  LatLng get _initialCenter {
    // Start on the focused household so the very first frame is already in
    // the right place, instead of drifting there once the map is ready.
    final focused = _focusedItem;
    if (focused != null) return LatLng(focused.latitude, focused.longitude);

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
      _hasFramedCamera = true;
      return;
    }

    _mapController.fitCamera(
      CameraFit.bounds(
        bounds: LatLngBounds.fromPoints(points),
        padding: const EdgeInsets.all(60),
      ),
    );
    _hasFramedCamera = true;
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
            // Opening on one household is a "look at this house" view; the
            // whole-list view wants to be pulled back far enough to frame it.
            initialZoom: _focusedItem != null ? 17 : 13,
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
            onTap: (_, _) {
              setState(() => _selectedHouseholdId = null);
              if (_showSearchResults) _dismissSearch();
            },
            onMapReady: () {
              _isMapReady = true;
              if (!_hasFramedCamera) _applyOpeningCamera();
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
                if (_selectedPlace != null)
                  Marker(
                    point: _selectedPlace!.point,
                    width: 48,
                    height: 48,
                    alignment: Alignment.topCenter,
                    child: Icon(
                      Icons.place_rounded,
                      color: theme.colorScheme.tertiary,
                      size: 44,
                      shadows: const [
                        Shadow(color: Colors.black38, blurRadius: 4),
                      ],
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

        // Marker count badge — sits below the search bar.
        Positioned(
          top: 68,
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
          top: 68,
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
          )
        else if (_selectedPlace != null)
          Positioned(
            bottom: 44,
            left: 16,
            right: 16,
            child: _MapPlaceCard(
              place: _selectedPlace!,
              onClose: () => setState(() => _selectedPlace = null),
            ),
          ),

        // Search bar — last in the stack so its results panel draws over
        // the badge, the controls and the map.
        Positioned(
          top: 12,
          left: 12,
          right: 12,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _MapSearchField(
                controller: _searchController,
                focusNode: _searchFocusNode,
                isBusy: _isSearching,
                onChanged: _onSearchChanged,
                onClear: _clearSearch,
                onSubmitted: (_) {
                  // Enter picks the top suggestion — the common case is
                  // typing a name and going straight there.
                  final household = _householdMatches.firstOrNull;
                  if (household != null) {
                    _onHouseholdResultTap(household);
                    return;
                  }
                  final place = _placeResults.firstOrNull;
                  if (place != null) _onPlaceResultTap(place);
                },
              ),
              if (_showSearchResults)
                _MapSearchResults(
                  households: _householdMatches,
                  places: _placeResults,
                  isBusy: _isSearching,
                  hasFailed: _searchFailed,
                  query: _searchQuery,
                  onHouseholdTap: _onHouseholdResultTap,
                  onPlaceTap: _onPlaceResultTap,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

// ── Map search ────────────────────────────────────────────────────────────

class _MapSearchField extends StatelessWidget {
  const _MapSearchField({
    required this.controller,
    required this.focusNode,
    required this.isBusy,
    required this.onChanged,
    required this.onClear,
    required this.onSubmitted,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool isBusy;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;
  final ValueChanged<String> onSubmitted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(12),
      elevation: 2,
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        textInputAction: TextInputAction.search,
        style: theme.textTheme.bodyMedium,
        decoration: InputDecoration(
          isDense: true,
          hintText: 'Search household or place',
          hintStyle: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
          ),
          prefixIcon: Icon(
            Icons.search_rounded,
            size: 20,
            color: theme.colorScheme.primary,
          ),
          prefixIconConstraints: const BoxConstraints(minWidth: 42),
          suffixIcon: isBusy
              ? const Padding(
                  padding: EdgeInsets.all(12),
                  child: SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              : ValueListenableBuilder<TextEditingValue>(
                  valueListenable: controller,
                  builder: (context, value, _) {
                    if (value.text.isEmpty) return const SizedBox.shrink();
                    return IconButton(
                      onPressed: onClear,
                      tooltip: 'Clear search',
                      visualDensity: VisualDensity.compact,
                      icon: Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.5,
                        ),
                      ),
                    );
                  },
                ),
          suffixIconConstraints: const BoxConstraints(minWidth: 42),
          border: InputBorder.none,
          focusedBorder: InputBorder.none,
          enabledBorder: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    );
  }
}

class _MapSearchResults extends StatelessWidget {
  const _MapSearchResults({
    required this.households,
    required this.places,
    required this.isBusy,
    required this.hasFailed,
    required this.query,
    required this.onHouseholdTap,
    required this.onPlaceTap,
  });

  final List<HouseholdItem> households;
  final List<PlaceResult> places;
  final bool isBusy;
  final bool hasFailed;
  final String query;
  final ValueChanged<HouseholdItem> onHouseholdTap;
  final ValueChanged<PlaceResult> onPlaceTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEmpty = households.isEmpty && places.isEmpty;

    // Nothing to show and nothing to say yet — keep the map clear rather
    // than flashing an empty panel between keystrokes.
    if (isEmpty && isBusy) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(top: 8),
      // Never taller than half the map, so results can't swallow the view.
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.4,
      ),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: isEmpty
          ? Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Text(
                hasFailed
                    ? 'Could not search places. Check your connection.'
                    : query.trim().length < 3
                    ? 'Type at least 3 characters to search places'
                    : 'No matches for "${query.trim()}"',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
            )
          : ListView(
              shrinkWrap: true,
              padding: EdgeInsets.zero,
              children: [
                if (households.isNotEmpty) ...[
                  _SectionLabel(label: 'Households'),
                  ...households.map(
                    (item) => _ResultTile(
                      icon: Icons.home_rounded,
                      iconColor: theme.colorScheme.primary,
                      title: item.consumerName,
                      subtitle:
                          '${item.meterNumber} · ${item.tole}, '
                          'Ward ${item.wardNumber}',
                      onTap: () => onHouseholdTap(item),
                    ),
                  ),
                ],
                if (places.isNotEmpty) ...[
                  _SectionLabel(label: 'Places'),
                  ...places.map(
                    (place) => _ResultTile(
                      icon: Icons.place_rounded,
                      iconColor: theme.colorScheme.tertiary,
                      title: place.name,
                      subtitle: place.address,
                      onTap: () => onPlaceTap(place),
                    ),
                  ),
                ] else if (hasFailed)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                    child: Text(
                      'Place search unavailable — check your connection.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.error,
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Text(
        label.toUpperCase(),
        style: theme.textTheme.labelSmall?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: 0.6,
          color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
        ),
      ),
    );
  }
}

class _ResultTile extends StatelessWidget {
  const _ResultTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            Icon(icon, size: 18, color: iconColor),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (subtitle.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.6,
                        ),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Searched place card ───────────────────────────────────────────────────

class _MapPlaceCard extends StatelessWidget {
  const _MapPlaceCard({required this.place, required this.onClose});

  final PlaceResult place;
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
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: theme.colorScheme.tertiary.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(Icons.place_rounded, color: theme.colorScheme.tertiary),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  place.name,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (place.address.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    place.address,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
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

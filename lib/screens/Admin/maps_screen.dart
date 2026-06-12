import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;


const String _kGoogleApiKey = 'AIzaSyAv8kz6bMEXFYMcRNtfhm_j5E5tWqknlmE';


// ── Polyline decoder (tanpa package tambahan) ─────────────────────────────────
List<LatLng> _decodePolyline(String encoded) {
  final List<LatLng> points = [];
  int index = 0;
  final int len = encoded.length;
  int lat = 0, lng = 0;
  while (index < len) {
    int shift = 0, result = 0, b;
    do {
      b = encoded.codeUnitAt(index++) - 63;
      result |= (b & 0x1F) << shift;
      shift += 5;
    } while (b >= 0x20);
    final int dLat = (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
    lat += dLat;
    shift = 0;
    result = 0;
    do {
      b = encoded.codeUnitAt(index++) - 63;
      result |= (b & 0x1F) << shift;
      shift += 5;
    } while (b >= 0x20);
    final int dLng = (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
    lng += dLng;
    points.add(LatLng(lat / 1e5, lng / 1e5));
  }
  return points;
}

// ── Data model sederhana untuk satu langkah navigasi ─────────────────────────
class NavStep {
  final String instruction; // HTML stripped
  final String distance;
  final String duration;
  final IconData icon;

  const NavStep({
    required this.instruction,
    required this.distance,
    required this.duration,
    required this.icon,
  });
}

// ── Helper: strip HTML tag dari instruction Google ────────────────────────────
String _stripHtml(String html) =>
    html.replaceAll(RegExp(r'<[^>]*>'), '').trim();

IconData _maneuverIcon(String? maneuver) {
  switch (maneuver) {
    case 'turn-left':
    case 'sharp-left':
    case 'slight-left':
    case 'uturn-left':
      return Icons.turn_left;
    case 'turn-right':
    case 'sharp-right':
    case 'slight-right':
    case 'uturn-right':
      return Icons.turn_right;
    case 'roundabout-left':
    case 'roundabout-right':
      return Icons.roundabout_left;
    case 'merge':
    case 'fork-left':
    case 'fork-right':
      return Icons.merge_type;
    case 'ramp-left':
    case 'ramp-right':
      return Icons.ramp_left;
    default:
      return Icons.straight;
  }
}

// =============================================================================
class MapsScreen extends StatefulWidget {
  final double? initialLat;
  final double? initialLng;
  final String? initialPlaceName;
  final String? initialAddress;

  const MapsScreen({
    super.key,
    this.initialLat,
    this.initialLng,
    this.initialPlaceName,
    this.initialAddress,
  });

  @override
  State<MapsScreen> createState() => _MapsScreenState();
}

class _MapsScreenState extends State<MapsScreen> with TickerProviderStateMixin {
  // ── Controllers ──
  final Completer<GoogleMapController> _mapController = Completer();
  final TextEditingController _searchController = TextEditingController();

  // ── State ──
  LatLng _currentPosition = const LatLng(-7.2575, 112.7521);
  bool _isLoading = true;
  bool _isSearching = false;
  MapType _mapType = MapType.normal;
  Set<Marker> _markers = {};
  Set<Polyline> _polylines = {};
  double _currentZoom = 15.0;

  // Bottom sheet
  bool _showPlaceDetail = false;
  bool _showNavigation = false;
  Map<String, dynamic>? _selectedPlace;

  // Navigation / Directions
  bool _isLoadingRoute = false;
  String _routeSummary = '';     // e.g. "12 menit (3,2 km)"
  List<NavStep> _navSteps = [];

  final List<Map<String, dynamic>> _nearbyPlaces = [
    {
      'id': '1',
      'name': 'Hotel Majapahit',
      'category': 'Hotel',
      'rating': 4.8,
      'distance': '0.3 km',
      'address': 'Jl. Tunjungan No.65, Surabaya',
      'lat': -7.2571,
      'lng': 112.7389,
      'icon': Icons.hotel,
      'color': Colors.blue,
    },
    {
      'id': '2',
      'name': 'Tunjungan Plaza',
      'category': 'Mall',
      'rating': 4.6,
      'distance': '0.5 km',
      'address': 'Jl. Basuki Rahmat No.8, Surabaya',
      'lat': -7.2612,
      'lng': 112.7368,
      'icon': Icons.shopping_bag,
      'color': Colors.orange,
    },
    {
      'id': '3',
      'name': 'Suroboyo Bus Stop',
      'category': 'Transport',
      'rating': 4.2,
      'distance': '0.8 km',
      'address': 'Jl. Embong Malang, Surabaya',
      'lat': -7.2588,
      'lng': 112.7410,
      'icon': Icons.directions_bus,
      'color': Colors.green,
    },
    {
      'id': '4',
      'name': 'Warung Rawon Nguling',
      'category': 'Restaurant',
      'rating': 4.9,
      'distance': '1.2 km',
      'address': 'Jl. Embong Cerme, Surabaya',
      'lat': -7.2550,
      'lng': 112.7450,
      'icon': Icons.restaurant,
      'color': Colors.red,
    },
  ];

  @override
  void initState() {
    super.initState();
    _initLocation();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ── Location ──────────────────────────────────────────────────────────────
  Future<void> _initLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      setState(() => _isLoading = false);
      return;
    }
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        setState(() => _isLoading = false);
        return;
      }
    }
    if (permission == LocationPermission.deniedForever) {
      setState(() => _isLoading = false);
      return;
    }
    try {
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      setState(() {
        _currentPosition = LatLng(position.latitude, position.longitude);
        _isLoading = false;
      });
      _addCurrentLocationMarker();
      _addNearbyMarkers();
      _animateToCurrentLocation();
    } catch (e) {
      setState(() => _isLoading = false);
      _addNearbyMarkers();
    }
  }

  void _addCurrentLocationMarker() {
    _markers.add(Marker(
      markerId: const MarkerId('current_location'),
      position: _currentPosition,
      infoWindow: const InfoWindow(title: 'Lokasi Kamu'),
      icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
    ));
    setState(() {});
  }

  void _addNearbyMarkers() {
    for (final place in _nearbyPlaces) {
      _markers.add(Marker(
        markerId: MarkerId(place['id']),
        position: LatLng(place['lat'], place['lng']),
        infoWindow: InfoWindow(
          title: place['name'],
          snippet: place['category'],
        ),
        icon: BitmapDescriptor.defaultMarkerWithHue(
            _getHueFromColor(place['color'] as Color)),
        onTap: () => _onMarkerTapped(place),
      ));
    }
    setState(() {});
  }

  double _getHueFromColor(Color color) {
    if (color == Colors.blue) return BitmapDescriptor.hueBlue;
    if (color == Colors.orange) return BitmapDescriptor.hueOrange;
    if (color == Colors.green) return BitmapDescriptor.hueGreen;
    if (color == Colors.red) return BitmapDescriptor.hueRed;
    return BitmapDescriptor.hueViolet;
  }

  Future<void> _animateToCurrentLocation() async {
    final c = await _mapController.future;
    await c.animateCamera(CameraUpdate.newCameraPosition(
      CameraPosition(target: _currentPosition, zoom: _currentZoom),
    ));
  }

  Future<void> _animateTo(LatLng target, {double zoom = 16.0}) async {
    final c = await _mapController.future;
    await c.animateCamera(CameraUpdate.newCameraPosition(
      CameraPosition(target: target, zoom: zoom),
    ));
  }

  void _onMarkerTapped(Map<String, dynamic> place) {
    setState(() {
      _selectedPlace = place;
      _showPlaceDetail = true;
      _showNavigation = false;
    });
    _animateTo(LatLng(place['lat'], place['lng']));
  }

  // ── Directions API ────────────────────────────────────────────────────────
  /// Memanggil Google Directions API, menggambar polyline nyata,
  /// dan mengisi daftar langkah navigasi.
  Future<void> _getDirections(Map<String, dynamic> place) async {
    setState(() {
      _isLoadingRoute = true;
      _navSteps = [];
      _routeSummary = '';
      _polylines = {};
    });

    final origin =
        '${_currentPosition.latitude},${_currentPosition.longitude}';
    final destination = '${place['lat']},${place['lng']}';
    final url = Uri.parse(
      'https://maps.googleapis.com/maps/api/directions/json'
      '?origin=$origin'
      '&destination=$destination'
      '&mode=driving'
      '&language=id'
      '&key=$_kGoogleApiKey',
    );

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;

        if (data['status'] == 'OK') {
          final route = (data['routes'] as List).first as Map<String, dynamic>;
          final leg = (route['legs'] as List).first as Map<String, dynamic>;

          // ── Polyline ──
          final encoded = route['overview_polyline']['points'] as String;
          final points = _decodePolyline(encoded);

          // ── Ringkasan ──
          final dist = leg['distance']['text'] as String;
          final dur = leg['duration']['text'] as String;
          final summary = route['summary'] as String? ?? '';

          // ── Steps ──
          final steps = (leg['steps'] as List)
              .map((s) => NavStep(
                    instruction: _stripHtml(s['html_instructions'] as String),
                    distance: s['distance']['text'] as String,
                    duration: s['duration']['text'] as String,
                    icon: _maneuverIcon(s['maneuver'] as String?),
                  ))
              .toList();

          setState(() {
            _polylines = {
              Polyline(
                polylineId: const PolylineId('route'),
                points: points,
                color: Colors.blue.shade700,
                width: 5,
              ),
            };
            _routeSummary =
                '$dur · $dist${summary.isNotEmpty ? ' via $summary' : ''}';
            _navSteps = steps;
            _isLoadingRoute = false;
            _showPlaceDetail = false;
            _showNavigation = true;
          });

          // Zoom to fit route
          final bounds = _boundsFromLatLngList(points);
          final c = await _mapController.future;
          await c.animateCamera(
            CameraUpdate.newLatLngBounds(bounds, 64),
          );
          return;
        }
      }
    } catch (e) {
      debugPrint('Directions API error: $e');
    }

    // Fallback: garis lurus jika API gagal
    _fallbackStraightLine(place);
  }

  void _fallbackStraightLine(Map<String, dynamic> place) {
    final dest = LatLng(place['lat'], place['lng']);
    setState(() {
      _polylines = {
        Polyline(
          polylineId: const PolylineId('route'),
          points: [_currentPosition, dest],
          color: Colors.blue.shade700,
          width: 5,
          patterns: [PatternItem.dash(20), PatternItem.gap(10)],
        ),
      };
      _routeSummary = '${place['distance']} (perkiraan garis lurus)';
      _navSteps = [
        NavStep(
          instruction: 'Menuju ${place['name']}',
          distance: place['distance'],
          duration: '-',
          icon: Icons.straight,
        ),
      ];
      _isLoadingRoute = false;
      _showPlaceDetail = false;
      _showNavigation = true;
    });
    _animateTo(
      LatLng(
        (_currentPosition.latitude + dest.latitude) / 2,
        (_currentPosition.longitude + dest.longitude) / 2,
      ),
      zoom: 14,
    );
  }

  LatLngBounds _boundsFromLatLngList(List<LatLng> list) {
    double minLat = list.first.latitude;
    double maxLat = list.first.latitude;
    double minLng = list.first.longitude;
    double maxLng = list.first.longitude;
    for (final p in list) {
      if (p.latitude < minLat) minLat = p.latitude;
      if (p.latitude > maxLat) maxLat = p.latitude;
      if (p.longitude < minLng) minLng = p.longitude;
      if (p.longitude > maxLng) maxLng = p.longitude;
    }
    return LatLngBounds(
      southwest: LatLng(minLat, minLng),
      northeast: LatLng(maxLat, maxLng),
    );
  }

  void _clearRoute() {
    setState(() {
      _polylines = {};
      _showNavigation = false;
      _navSteps = [];
      _routeSummary = '';
    });
  }

  // ── Build ─────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // ── Google Map ────────────────────────────────────────────────────
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : GoogleMap(
                  initialCameraPosition: CameraPosition(
                    target: _currentPosition,
                    zoom: _currentZoom,
                  ),
                  onMapCreated: (controller) =>
                      _mapController.complete(controller),
                  mapType: _mapType,
                  markers: _markers,
                  polylines: _polylines,
                  myLocationEnabled: true,
                  myLocationButtonEnabled: false,
                  zoomControlsEnabled: false,
                  compassEnabled: true,
                  mapToolbarEnabled: false,
                  onTap: (_) => setState(() {
                    _showPlaceDetail = false;
                    _isSearching = false;
                  }),
                ),

          // ── Search bar + chips ────────────────────────────────────────────
          if (!_showNavigation)
            SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    child: Row(
                      children: [
                        _iconBox(
                          child: const Icon(Icons.arrow_back_ios_new,
                              size: 18, color: Color(0xFF1A1A2E)),
                          onTap: () => Navigator.pop(context),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Container(
                            height: 44,
                            decoration: _cardDecor(),
                            child: TextField(
                              controller: _searchController,
                              onTap: () =>
                                  setState(() => _isSearching = true),
                              decoration: InputDecoration(
                                hintText:
                                    'Cari tempat, hotel, restoran...',
                                hintStyle: const TextStyle(
                                    fontSize: 13, color: Color(0xFFAAAAAA)),
                                prefixIcon: const Icon(Icons.search,
                                    size: 20, color: Color(0xFFAAAAAA)),
                                suffixIcon:
                                    _searchController.text.isNotEmpty
                                        ? IconButton(
                                            icon: const Icon(Icons.close,
                                                size: 18),
                                            onPressed: () {
                                              _searchController.clear();
                                              setState(() {});
                                            },
                                          )
                                        : null,
                                border: InputBorder.none,
                                contentPadding:
                                    const EdgeInsets.symmetric(vertical: 12),
                              ),
                              onChanged: (_) => setState(() {}),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!_isSearching)
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                      child: Row(
                        children: [
                          _chip(Icons.hotel, 'Hotel', Colors.blue),
                          _chip(Icons.restaurant, 'Makan', Colors.orange),
                          _chip(Icons.local_cafe, 'Kafe', Colors.brown),
                          _chip(Icons.shopping_bag, 'Belanja', Colors.purple),
                          _chip(Icons.local_hospital, 'RS', Colors.red),
                          _chip(Icons.directions_bus, 'Transport',
                              Colors.green),
                        ],
                      ),
                    ),
                  if (_isSearching) _searchSuggestionsPanel(),
                ],
              ),
            ),

          // ── Navigation top bar (active route) ────────────────────────────
          if (_showNavigation)
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade700,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: const [
                      BoxShadow(
                          color: Color(0x44000000),
                          blurRadius: 10,
                          offset: Offset(0, 4))
                    ],
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.navigation,
                          color: Colors.white, size: 22),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _selectedPlace?['name'] ?? 'Tujuan',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14),
                            ),
                            if (_routeSummary.isNotEmpty)
                              Text(
                                _routeSummary,
                                style: const TextStyle(
                                    color: Colors.white70, fontSize: 12),
                              ),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: _clearRoute,
                        child: const Icon(Icons.close,
                            color: Colors.white, size: 20),
                      ),
                    ],
                  ),
                ),
              ),
            ),

          // ── Map controls (right side) ─────────────────────────────────────
          Positioned(
            right: 16,
            bottom: _showNavigation
                ? 340
                : _showPlaceDetail
                    ? 300
                    : 130,
            child: Column(
              children: [
                _mapButton(
                    icon: Icons.layers_outlined,
                    onTap: _toggleMapType,
                    tooltip: 'Ganti tampilan peta'),
                const SizedBox(height: 10),
                _mapButton(
                    icon: Icons.my_location,
                    onTap: _animateToCurrentLocation,
                    tooltip: 'Lokasiku'),
                if (_polylines.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  _mapButton(
                    icon: Icons.close,
                    onTap: _clearRoute,
                    tooltip: 'Hapus rute',
                    color: Colors.red.shade400,
                  ),
                ],
              ],
            ),
          ),

          // ── Zoom controls ─────────────────────────────────────────────────
          Positioned(
            right: 16,
            bottom: _showNavigation
                ? 430
                : _showPlaceDetail
                    ? 390
                    : 220,
            child: Column(
              children: [
                _mapButton(
                  icon: Icons.add,
                  onTap: () async {
                    final c = await _mapController.future;
                    c.animateCamera(CameraUpdate.zoomIn());
                  },
                ),
                const SizedBox(height: 2),
                _mapButton(
                  icon: Icons.remove,
                  onTap: () async {
                    final c = await _mapController.future;
                    c.animateCamera(CameraUpdate.zoomOut());
                  },
                ),
              ],
            ),
          ),

          // ── Bottom sheets ─────────────────────────────────────────────────
          if (!_showPlaceDetail && !_showNavigation)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: _nearbySheet(),
            ),

          if (_showPlaceDetail && _selectedPlace != null && !_showNavigation)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: _placeDetailSheet(_selectedPlace!),
            ),

          if (_showNavigation)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: _navigationSheet(),
            ),

          // ── Loading indicator for route ───────────────────────────────────
          if (_isLoadingRoute)
            Container(
              color: Colors.black26,
              child: const Center(
                child: Card(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 12),
                        Text('Mencari rute terbaik...',
                            style: TextStyle(fontSize: 14)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ── Widgets ───────────────────────────────────────────────────────────────

  BoxDecoration _cardDecor({Color color = Colors.white}) => BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
              color: Color(0x22000000),
              blurRadius: 8,
              offset: Offset(0, 2)),
        ],
      );

  Widget _iconBox({required Widget child, required VoidCallback onTap}) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          width: 44,
          height: 44,
          decoration: _cardDecor(),
          child: child,
        ),
      );

  Widget _chip(IconData icon, String label, Color color) =>
      GestureDetector(
        onTap: () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Mencari $label terdekat...'),
          duration: const Duration(seconds: 1),
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        )),
        child: Container(
          margin: const EdgeInsets.only(right: 8),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: _cardDecor(),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 6),
              Text(label,
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF333333))),
            ],
          ),
        ),
      );

  Widget _mapButton({
    required IconData icon,
    required VoidCallback onTap,
    String? tooltip,
    Color? color,
  }) =>
      GestureDetector(
        onTap: onTap,
        child: Tooltip(
          message: tooltip ?? '',
          child: Container(
            width: 44,
            height: 44,
            decoration: _cardDecor(),
            child: Icon(icon,
                size: 20, color: color ?? const Color(0xFF444444)),
          ),
        ),
      );

  Widget _searchSuggestionsPanel() => Container(
        margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(color: Color(0x22000000), blurRadius: 12)
          ],
        ),
        child: ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _nearbyPlaces.length,
          separatorBuilder: (_, __) =>
              const Divider(height: 1, indent: 56, endIndent: 16),
          itemBuilder: (context, i) {
            final p = _nearbyPlaces[i];
            return ListTile(
              leading: CircleAvatar(
                backgroundColor:
                    (p['color'] as Color).withOpacity(0.15),
                child: Icon(p['icon'] as IconData,
                    color: p['color'] as Color, size: 20),
              ),
              title: Text(p['name'],
                  style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w600)),
              subtitle: Text(p['address'],
                  style: const TextStyle(fontSize: 12),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis),
              trailing: Text(p['distance'],
                  style:
                      const TextStyle(fontSize: 12, color: Colors.grey)),
              onTap: () {
                _searchController.text = p['name'];
                setState(() => _isSearching = false);
                _onMarkerTapped(p);
              },
            );
          },
        ),
      );

  // ── Nearby places sheet ───────────────────────────────────────────────────
  Widget _nearbySheet() => Container(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          boxShadow: [
            BoxShadow(
                color: Color(0x22000000),
                blurRadius: 20,
                offset: Offset(0, -4))
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                    color: const Color(0xFFDDDDDD),
                    borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 14),
            const Text('Tempat Terdekat',
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A1A2E))),
            const SizedBox(height: 12),
            // FIX: height dinaikkan dari 90 → 110 agar tidak overflow
            SizedBox(
              height: 110,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _nearbyPlaces.length,
                separatorBuilder: (_, __) =>
                    const SizedBox(width: 12),
                itemBuilder: (context, i) {
                  final p = _nearbyPlaces[i];
                  return GestureDetector(
                    onTap: () => _onMarkerTapped(p),
                    child: Container(
                      width: 140,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color:
                            (p['color'] as Color).withOpacity(0.08),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                            color: (p['color'] as Color)
                                .withOpacity(0.2)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(p['icon'] as IconData,
                                  size: 16, color: p['color'] as Color),
                              const SizedBox(width: 6),
                              Text(
                                p['distance'],
                                style: TextStyle(
                                    fontSize: 11,
                                    color: p['color'] as Color,
                                    fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Expanded(
                            child: Text(
                              p['name'],
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF1A1A2E)),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(Icons.star,
                                  size: 11, color: Colors.amber),
                              const SizedBox(width: 2),
                              Text('${p['rating']}',
                                  style:
                                      const TextStyle(fontSize: 11)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      );

  // ── Place detail sheet ────────────────────────────────────────────────────
  Widget _placeDetailSheet(Map<String, dynamic> place) => Container(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          boxShadow: [
            BoxShadow(
                color: Color(0x22000000),
                blurRadius: 20,
                offset: Offset(0, -4))
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(children: [
              const Spacer(),
              Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                      color: const Color(0xFFDDDDDD),
                      borderRadius: BorderRadius.circular(2))),
              const Spacer(),
              GestureDetector(
                onTap: () => setState(() => _showPlaceDetail = false),
                child:
                    const Icon(Icons.close, size: 20, color: Colors.grey),
              ),
            ]),
            const SizedBox(height: 16),
            Row(children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: (place['color'] as Color).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(place['icon'] as IconData,
                    color: place['color'] as Color, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(place['name'],
                        style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1A1A2E))),
                    const SizedBox(height: 4),
                    Text(place['category'],
                        style: TextStyle(
                            fontSize: 13,
                            color: place['color'] as Color,
                            fontWeight: FontWeight.w500)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                    color: Colors.amber.shade50,
                    borderRadius: BorderRadius.circular(12)),
                child: Row(children: [
                  const Icon(Icons.star, color: Colors.amber, size: 14),
                  const SizedBox(width: 4),
                  Text('${place['rating']}',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 13)),
                ]),
              ),
            ]),
            const SizedBox(height: 14),
            Row(children: [
              const Icon(Icons.location_on_outlined,
                  size: 16, color: Colors.grey),
              const SizedBox(width: 6),
              Expanded(
                child: Text(place['address'],
                    style:
                        const TextStyle(fontSize: 13, color: Colors.grey)),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                    color: const Color(0xFFF0F0F0),
                    borderRadius: BorderRadius.circular(8)),
                child: Text(place['distance'],
                    style: const TextStyle(
                        fontSize: 12, fontWeight: FontWeight.w600)),
              ),
            ]),
            const SizedBox(height: 20),
            Row(children: [
              // ── Rute button — sekarang pakai Directions API ──
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _getDirections(place),
                  icon: const Icon(Icons.directions, size: 18),
                  label: const Text('Rute'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue.shade700,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                    elevation: 0,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => ScaffoldMessenger.of(context)
                      .showSnackBar(const SnackBar(
                    content: Text('Dibagikan!'),
                    behavior: SnackBarBehavior.floating,
                  )),
                  icon: const Icon(Icons.share_outlined, size: 18),
                  label: const Text('Bagikan'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                    side: const BorderSide(color: Color(0xFFDDDDDD)),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              OutlinedButton(
                onPressed: () => ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(
                  content: Text('${place['name']} disimpan!'),
                  behavior: SnackBarBehavior.floating,
                )),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.all(14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                  side: const BorderSide(color: Color(0xFFDDDDDD)),
                ),
                child: const Icon(Icons.bookmark_border, size: 20),
              ),
            ]),
          ],
        ),
      );

  // ── Navigation sheet (step-by-step) ──────────────────────────────────────
  Widget _navigationSheet() {
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.45,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
              color: Color(0x22000000),
              blurRadius: 20,
              offset: Offset(0, -4))
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Padding(
            padding: const EdgeInsets.only(top: 12, bottom: 4),
            child: Center(
              child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                      color: const Color(0xFFDDDDDD),
                      borderRadius: BorderRadius.circular(2))),
            ),
          ),

          // Header
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.blue.shade700,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.directions,
                      color: Colors.white, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _selectedPlace?['name'] ?? 'Tujuan',
                        style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1A1A2E)),
                      ),
                      if (_routeSummary.isNotEmpty)
                        Text(_routeSummary,
                            style: const TextStyle(
                                fontSize: 12, color: Colors.grey)),
                    ],
                  ),
                ),
                TextButton.icon(
                  onPressed: _clearRoute,
                  icon: const Icon(Icons.close, size: 16),
                  label: const Text('Selesai'),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.red,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 4),
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 1),

          // Steps list
          Flexible(
            child: ListView.builder(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: _navSteps.length,
              itemBuilder: (context, i) {
                final step = _navSteps[i];
                final isLast = i == _navSteps.length - 1;
                return IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Timeline ──
                      Column(
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: isLast
                                  ? Colors.red.shade50
                                  : Colors.blue.shade50,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              isLast
                                  ? Icons.location_on
                                  : step.icon,
                              size: 17,
                              color: isLast
                                  ? Colors.red.shade400
                                  : Colors.blue.shade700,
                            ),
                          ),
                          if (!isLast)
                            Expanded(
                              child: Container(
                                width: 2,
                                color: const Color(0xFFE0E0E0),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(width: 12),
                      // ── Content ──
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                step.instruction,
                                style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: Color(0xFF1A1A2E)),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                '${step.distance}  ·  ${step.duration}',
                                style: const TextStyle(
                                    fontSize: 11, color: Colors.grey),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _toggleMapType() {
    setState(() {
      _mapType = _mapType == MapType.normal
          ? MapType.satellite
          : _mapType == MapType.satellite
              ? MapType.terrain
              : MapType.normal;
    });
    final label = _mapType == MapType.normal
        ? 'Normal'
        : _mapType == MapType.satellite
            ? 'Satelit'
            : 'Terrain';
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('Tampilan peta: $label'),
      duration: const Duration(seconds: 1),
      behavior: SnackBarBehavior.floating,
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ));
  }
}
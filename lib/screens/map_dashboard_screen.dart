import 'dart:convert';
import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import '../widgets/modern_sidebar.dart';
import '../services/auth_service.dart';

class MapDashboardScreen extends StatefulWidget {
  const MapDashboardScreen({super.key});

  @override
  State<MapDashboardScreen> createState() => _MapDashboardScreenState();
}

class MapLocation {
  final double latitude;
  final double longitude;

  const MapLocation(this.latitude, this.longitude);

  LatLng toLatLng() => LatLng(latitude, longitude);
}

class _MapDashboardScreenState extends State<MapDashboardScreen> {
  final TextEditingController _originController = TextEditingController();
  final TextEditingController _destinationController = TextEditingController();
  final MapController _mapController = MapController();

  final FocusNode _originFocusNode = FocusNode();
  final FocusNode _destinationFocusNode = FocusNode();
  TextEditingController? _focusedController;

  final List<Marker> _markers = [];
  final List<Polyline> _polylines = [];
  bool _isRouting = false;
  String? _mapMessage;
  double? _routeDistanceKm;
  String? _routeDuration;

  List<dynamic> _suggestions = [];
  bool _showDropdown = false;
  Timer? _debounceTimer;
  bool _isRouteMode = false;

  static const LatLng _initialCenter = LatLng(20.5937, 78.9629);

  @override
  void initState() {
    super.initState();
    _originController.addListener(_onOriginChanged);
    _destinationController.addListener(_onDestinationChanged);
    _originFocusNode.addListener(() {
      if (_originFocusNode.hasFocus) {
        _focusedController = _originController;
      }
    });
    _destinationFocusNode.addListener(() {
      if (_destinationFocusNode.hasFocus) {
        _focusedController = _destinationController;
      }
    });
  }

  void _onOriginChanged() {
    if (_originFocusNode.hasFocus) {
      _onTextChanged(_originController.text);
    }
  }

  void _onDestinationChanged() {
    if (_destinationFocusNode.hasFocus) {
      _onTextChanged(_destinationController.text);
    }
  }

  void _onTextChanged(String text) {
    if (_debounceTimer?.isActive ?? false) _debounceTimer!.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      final query = text.trim();
      if (query.length >= 2) {
        _fetchSuggestions(query);
      } else {
        setState(() {
          _suggestions = [];
          _showDropdown = false;
        });
      }
    });
  }

  Future<void> _fetchSuggestions(String query) async {
    try {
      final clientId = await AuthService.getClientId();
      final id = (clientId != null && clientId.isNotEmpty) ? clientId : 'CLIENT_ID';
      final url = 'https://business-management-ji66.onrender.com/map/client/$id/search?city=${Uri.encodeComponent(query)}';
      final apiUri = Uri.parse(url);
      final response = await http.get(apiUri);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true && data['suggestions'] != null) {
          setState(() {
            _suggestions = data['suggestions'];
            _showDropdown = _suggestions.isNotEmpty;
          });
          return;
        }
      }
    } catch (e) {
      debugPrint('Error fetching suggestions: $e');
    }
  }

  void _selectSuggestion(Map<String, dynamic> suggestion) {
    final name = suggestion['name'] as String;
    final lat = (suggestion['latitude'] as num).toDouble();
    final lon = (suggestion['longitude'] as num).toDouble();

    final activeController = _focusedController ?? _originController;

    if (activeController == _originController) {
      _originController.removeListener(_onOriginChanged);
      _originController.text = name;
      _originController.addListener(_onOriginChanged);
    } else {
      _destinationController.removeListener(_onDestinationChanged);
      _destinationController.text = name;
      _destinationController.addListener(_onDestinationChanged);
    }

    setState(() {
      _suggestions = [];
      _showDropdown = false;
      
      final marker = Marker(
        point: LatLng(lat, lon),
        width: 40,
        height: 40,
        builder: (ctx) => Icon(
          activeController == _originController ? Icons.my_location : Icons.location_on,
          color: activeController == _originController ? Colors.blue : Colors.red,
          size: 36,
        ),
      );

      if (!_isRouteMode) {
        _markers
          ..clear()
          ..add(marker);
        _polylines.clear();
        _routeDistanceKm = null;
        _routeDuration = null;
        _mapMessage = 'Location: $name';
        _mapController.move(LatLng(lat, lon), 13);
      } else {
        if (activeController == _originController) {
          _markers.removeWhere((m) {
            final iconWidget = m.builder(context);
            return iconWidget is Icon && iconWidget.icon == Icons.my_location;
          });
          _markers.add(marker);
        } else {
          _markers.removeWhere((m) {
            final iconWidget = m.builder(context);
            return iconWidget is Icon && iconWidget.icon == Icons.location_on;
          });
          _markers.add(marker);
        }
      }
    });
  }

  @override
  void dispose() {
    _originController.removeListener(_onOriginChanged);
    _destinationController.removeListener(_onDestinationChanged);
    _originController.dispose();
    _destinationController.dispose();
    _originFocusNode.dispose();
    _destinationFocusNode.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }

  Future<MapLocation?> _resolveLocation(String input) async {
    final trimmed = input.trim();
    if (trimmed.isEmpty) return null;

    final parts = trimmed.split(',').map((e) => double.tryParse(e.trim())).toList();
    if (parts.length == 2 && parts[0] != null && parts[1] != null) {
      return MapLocation(parts[0]!, parts[1]!);
    }

    // Native plugins (geocodeWeb / locationFromAddress) are hanging on Web 
    // due to missing API keys or JS errors. Bypass them and use HTTP fallback directly.
    return await _resolveLocationWithHttpFallback(trimmed);
  }

  Future<MapLocation?> _resolveLocationWithHttpFallback(String query) async {
    final uris = [
      Uri.https('photon.komoot.io', '/api', {
        'q': query,
        'limit': '1',
      }),
      Uri.https('nominatim.openstreetmap.org', '/search', {
        'q': query,
        'format': 'json',
        'limit': '1',
      }),
    ];

    for (final uri in uris) {
      try {
        final response = await http.get(uri).timeout(const Duration(seconds: 4));

        if (response.statusCode != 200) continue;

        final data = jsonDecode(response.body);
        
        // Handle Photon GeoJSON format
        if (uri.host.contains('photon')) {
          if (data['features'] != null && (data['features'] as List).isNotEmpty) {
            final coords = data['features'][0]['geometry']['coordinates'];
            return MapLocation(coords[1].toDouble(), coords[0].toDouble()); // Photon returns [lon, lat]
          }
          continue;
        }

        // Handle Nominatim format
        if (data is List && data.isNotEmpty) {
          final item = data.first;
          final lat = double.tryParse(item['lat']?.toString() ?? '');
          final lon = double.tryParse(item['lon']?.toString() ?? '');
          if (lat != null && lon != null) {
            return MapLocation(lat, lon);
          }
        }
      } catch (_) {
        continue;
      }
    }

    return null;
  }

  Future<void> _showRoute() async {
    setState(() {
      _isRouting = true;
      _mapMessage = null;
    });

    try {
      final originInput = _originController.text.trim();
      final destinationInput = _destinationController.text.trim();

      if (originInput.isEmpty || destinationInput.isEmpty) {
        setState(() {
          _mapMessage = 'Please enter both start and end locations.';
        });
        return;
      }

      final origin = await _resolveLocation(originInput);
      final destination = await _resolveLocation(destinationInput);

      if (origin == null || destination == null) {
        setState(() {
          _mapMessage = 'Could not resolve locations. Try different keywords.';
        });
        return;
      }

      final originMarker = Marker(
        point: origin.toLatLng(),
        width: 40,
        height: 40,
        builder: (ctx) => const Icon(Icons.location_on, color: Colors.blue, size: 36),
      );
      final destinationMarker = Marker(
        point: destination.toLatLng(),
        width: 40,
        height: 40,
        builder: (ctx) => const Icon(Icons.flag, color: Colors.red, size: 36),
      );

      // Fetch route from OSRM
      List<LatLng> routePoints = [];
      try {
        final osrmUrl = Uri.parse(
          'https://router.project-osrm.org/route/v1/driving/'
          '${origin.longitude},${origin.latitude};${destination.longitude},${destination.latitude}'
          '?overview=full&geometries=geojson'
        );
        final response = await http.get(osrmUrl);
        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          if (data['routes'] != null && data['routes'].isNotEmpty) {
            final route = data['routes'][0];
            final geometry = route['geometry'];
            final coordinates = geometry['coordinates'] as List;
            routePoints = coordinates.map((coord) => LatLng(coord[1], coord[0])).toList();

            final distanceMeters = route['distance'] as num;
            final durationSeconds = route['duration'] as num;
            
            final distanceKm = distanceMeters / 1000;
            final durationMinutes = durationSeconds / 60;
            
            setState(() {
              _routeDistanceKm = distanceKm.toDouble();
              _routeDuration = '${durationMinutes ~/ 60}h ${(durationMinutes % 60).round()}m';
              _mapMessage = 'Route ready: ${distanceKm.toStringAsFixed(1)} km • $_routeDuration';
            });
          }
        }
      } catch (e) {
        debugPrint('OSRM Error: $e');
      }

      // Fallback to straight line if OSRM fails
      if (routePoints.isEmpty) {
        routePoints = [origin.toLatLng(), destination.toLatLng()];
        _setRouteSummary(origin, destination);
      }

      final polyline = Polyline(
        points: routePoints,
        color: const Color(0xFF2575FC),
        strokeWidth: 6,
      );

      setState(() {
        _markers
          ..clear()
          ..add(originMarker)
          ..add(destinationMarker);
        _polylines
          ..clear()
          ..add(polyline);
      });

      final bounds = LatLngBounds.fromPoints(routePoints);
      _mapController.fitBounds(bounds, options: const FitBoundsOptions(padding: EdgeInsets.all(40)));
      
    } finally {
      setState(() {
        _isRouting = false;
      });
    }
  }

  void _setRouteSummary(MapLocation origin, MapLocation destination) {
    const averageSpeedKmh = 45.0;
    final distanceKm = _calculateDistanceKm(origin, destination);
    final durationMinutes = (distanceKm / averageSpeedKmh * 60).round();
    setState(() {
      _routeDistanceKm = distanceKm;
      _routeDuration = '${durationMinutes ~/ 60}h ${durationMinutes % 60}m';
      _mapMessage = 'Straight line: ${distanceKm.toStringAsFixed(1)} km • $_routeDuration';
    });
  }

  double _calculateDistanceKm(MapLocation a, MapLocation b) {
    const earthRadiusKm = 6371.0;
    final lat1 = a.latitude * pi / 180;
    final lon1 = a.longitude * pi / 180;
    final lat2 = b.latitude * pi / 180;
    final lon2 = b.longitude * pi / 180;
    final dLat = lat2 - lat1;
    final dLon = lon2 - lon1;
    final haversine = sin(dLat / 2) * sin(dLat / 2) + cos(lat1) * cos(lat2) * sin(dLon / 2) * sin(dLon / 2);
    final c = 2 * atan2(sqrt(haversine), sqrt(1 - haversine));
    return earthRadiusKm * c;
  }

  Future<void> _searchLocation() async {
    setState(() {
      _isRouting = true;
      _mapMessage = null;
    });

    try {
      final query = _originController.text.trim();
      if (query.isEmpty) {
        setState(() {
          _mapMessage = 'Enter a city to search.';
        });
        return;
      }

      // INTEGRATE BACKEND API
      String? backendMessage;
      try {
        final clientId = await AuthService.getClientId();
        final id = (clientId != null && clientId.isNotEmpty) ? clientId : 'CLIENT_ID';
        final url = 'https://business-management-ji66.onrender.com/map/client/$id/search?city=${Uri.encodeComponent(query)}';
        final apiUri = Uri.parse(url);
        final response = await http.get(apiUri);
        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          if (data['success'] == true) {
            backendMessage = 'Backend linked: ${data['city']}';
          }
        }
      } catch (e) {
        debugPrint('Backend API Error: $e');
      }

      MapLocation? location;
      try {
        location = await _resolveLocation(query).timeout(const Duration(seconds: 8));
      } catch (_) {
        location = null;
      }
      
      if (location == null) {
        setState(() {
          _mapMessage = 'Could not find that city. Try a different keyword.';
        });
        return;
      }

      final marker = Marker(
        point: location.toLatLng(),
        width: 40,
        height: 40,
        builder: (ctx) => const Icon(Icons.location_on, color: Colors.red, size: 36),
      );

      setState(() {
        _markers
          ..clear()
          ..add(marker);
        _polylines.clear();
        _routeDistanceKm = null;
        _routeDuration = null;
        _mapMessage = backendMessage ?? 'Location found: $query';
      });

      _mapController.move(location.toLatLng(), 11);
      
    } finally {
      setState(() {
        _isRouting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              center: _initialCenter,
              zoom: 4,
              maxZoom: 18.0,
              minZoom: 3.0,
            ),
            children: [
              // Base Satellite Imagery Layer
              TileLayer(
                urlTemplate: 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}',
                userAgentPackageName: 'com.example.app',
              ),
              // Labels and Boundaries Overlay (Hybrid Layer)
              TileLayer(
                urlTemplate: 'https://server.arcgisonline.com/ArcGIS/rest/services/Reference/World_Boundaries_and_Places/MapServer/tile/{z}/{y}/{x}',
                userAgentPackageName: 'com.example.app',
                backgroundColor: Colors.transparent,
              ),
              if (_polylines.isNotEmpty) PolylineLayer(polylines: _polylines),
              if (_markers.isNotEmpty) MarkerLayer(markers: _markers),
            ],
          ),
          SafeArea(
            child: Column(
              children: [
                if (!_isRouteMode)
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Builder(
                          builder: (drawerContext) {
                            return IconButton(
                              onPressed: () {
                                Scaffold.of(drawerContext).openDrawer();
                              },
                              icon: const Icon(Icons.menu, color: Colors.black87),
                            );
                          },
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            key: const ValueKey('search_origin_textfield'),
                            controller: _originController,
                            focusNode: _originFocusNode,
                            onSubmitted: (_) => _searchLocation(),
                            decoration: const InputDecoration(
                              hintText: 'Search here',
                              border: InputBorder.none,
                            ),
                          ),
                        ),
                        if (_isRouting)
                          const Padding(
                            padding: EdgeInsets.only(right: 12.0),
                            child: SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          )
                        else ...[
                          IconButton(
                            onPressed: _searchLocation,
                            icon: const Icon(Icons.search, color: Colors.black54),
                          ),
                          IconButton(
                            onPressed: () {
                              setState(() {
                                _isRouteMode = true;
                                _suggestions = [];
                                _showDropdown = false;
                                _originFocusNode.requestFocus();
                              });
                            },
                            icon: const Icon(Icons.directions, color: Color(0xFF2575FC)),
                          ),
                        ],
                      ],
                    ),
                  )
                else
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 15,
                          offset: Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            IconButton(
                              onPressed: () {
                                setState(() {
                                  _isRouteMode = false;
                                  _suggestions = [];
                                  _showDropdown = false;
                                  _focusedController = null;
                                  _originFocusNode.unfocus();
                                  _destinationFocusNode.unfocus();
                                });
                              },
                              icon: const Icon(Icons.arrow_back, color: Colors.black87),
                            ),
                            const Text(
                              'Plan Route',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1A1D26),
                              ),
                            ),
                            const Spacer(),
                            if (_isRouting)
                              const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            else
                              IconButton(
                                onPressed: _showRoute,
                                icon: const Icon(Icons.directions_outlined, color: Color(0xFF2575FC)),
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _buildRouteInput(
                          icon: Icons.my_location,
                          label: 'Start Location',
                          hint: 'Search start...',
                          controller: _originController,
                          focusNode: _originFocusNode,
                        ),
                        const SizedBox(height: 12),
                        _buildRouteInput(
                          icon: Icons.location_on,
                          label: 'End Location',
                          hint: 'Search destination...',
                          controller: _destinationController,
                          focusNode: _destinationFocusNode,
                        ),
                      ],
                    ),
                  ),
                if (_showDropdown)
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    constraints: const BoxConstraints(maxHeight: 220),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 12,
                          offset: Offset(0, 6),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: ListView.separated(
                        shrinkWrap: true,
                        padding: EdgeInsets.zero,
                        itemCount: _suggestions.length,
                        separatorBuilder: (context, index) => const Divider(height: 1, color: Color(0xFFEEEEEE)),
                        itemBuilder: (context, index) {
                          final suggestion = _suggestions[index] as Map<String, dynamic>;
                          return ListTile(
                            dense: true,
                            leading: const Icon(Icons.location_on_outlined, color: Colors.blueAccent, size: 20),
                            title: Text(
                              suggestion['name'] ?? '',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w500,
                                fontSize: 14,
                                color: Colors.black87,
                              ),
                            ),
                            onTap: () => _selectSuggestion(suggestion),
                          );
                        },
                      ),
                    ),
                  ),
                if (_mapMessage != null)
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _mapMessage!,
                      style: const TextStyle(color: Colors.redAccent, fontSize: 13, fontWeight: FontWeight.w500),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(
            heroTag: "btn_zoom_in",
            mini: true,
            backgroundColor: Colors.white,
            onPressed: () {
              try {
                _mapController.move(_mapController.center, _mapController.zoom + 1);
              } catch (_) {}
            },
            child: const Icon(Icons.add, color: Colors.black87),
          ),
          const SizedBox(height: 8),
          FloatingActionButton(
            heroTag: "btn_zoom_out",
            mini: true,
            backgroundColor: Colors.white,
            onPressed: () {
              try {
                _mapController.move(_mapController.center, _mapController.zoom - 1);
              } catch (_) {}
            },
            child: const Icon(Icons.remove, color: Colors.black87),
          ),
          const SizedBox(height: 16),
          FloatingActionButton(
            heroTag: "btn_location",
            backgroundColor: Colors.blueAccent,
            onPressed: () {
               _mapController.move(_initialCenter, 4.0);
            },
            child: const Icon(Icons.my_location, color: Colors.white),
          ),
        ],
      ),
      drawer: const ModernSidebar(currentRoute: 'Map Dashboard'),
    );
  }

  Widget _buildRouteInput({
    required IconData icon,
    required String label,
    required String hint,
    required TextEditingController controller,
    required FocusNode focusNode,
    void Function(String)? onSubmitted,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF1A1D26)),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              key: ValueKey('route_input_${label}_textfield'),
              controller: controller,
              focusNode: focusNode,
              onSubmitted: onSubmitted,
              decoration: InputDecoration(
                labelText: label,
                hintText: hint,
                border: InputBorder.none,
                isDense: true,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

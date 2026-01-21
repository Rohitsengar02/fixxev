import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:fixxev/core/theme/app_colors.dart';
import 'package:fixxev/core/theme/app_text_styles.dart';
import 'package:go_router/go_router.dart';
import 'dart:convert';

class MapScreen extends StatefulWidget {
  final bool showControls;
  const MapScreen({super.key, this.showControls = true});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  late final WebViewController _controller;
  double _radius = 500.0; // Initial radius in km (increased for demo)
  final double _maxRadius = 1000.0;
  bool _isLoading = true;
  Position? _currentPosition;
  List<Map<String, dynamic>> _filteredStations = [];

  // Mock Station Data (India)
  final List<Map<String, dynamic>> _allStations = [
    {
      'name': 'Mumbai EV Hub',
      'address': 'Bandra Kurla Complex, Mumbai',
      'points': 8,
      'image': 'assets/images/station1.jpg',
      'lat': 19.0760,
      'lng': 72.8777,
    },
    {
      'name': 'Delhi Charge Zone',
      'address': 'Connaught Place, New Delhi',
      'points': 12,
      'lat': 28.6139,
      'lng': 77.2090,
    },
    {
      'name': 'Bangalore Green Point',
      'address': 'Tech Park, Bangalore',
      'points': 6,
      'lat': 12.9716,
      'lng': 77.5946,
    },
    {
      'name': 'Ahmedabad Power Station',
      'address': 'SG Highway, Ahmedabad',
      'points': 4,
      'lat': 23.0225,
      'lng': 72.5714,
    },
    {
      'name': 'Pune Supercharger',
      'address': 'Hinjewadi, Pune',
      'points': 10,
      'lat': 18.5204,
      'lng': 73.8567,
    },
    {
      'name': 'Jaipur EV Spot',
      'address': 'Pink City, Jaipur',
      'points': 5,
      'lat': 26.9124,
      'lng': 75.7873,
    },
  ];

  @override
  void initState() {
    super.initState();
    _filteredStations = List.from(_allStations); // Initially show all
    _initWebView();
    _getUserLocation();
  }

  Future<void> _getUserLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return;
    }

    Position position = await Geolocator.getCurrentPosition();
    setState(() {
      _currentPosition = position;
    });

    _updateMapUserLocation();
    _filterStations();
  }

  void _initWebView() {
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFF1E1E1E))
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (String url) {
            setState(() {
              _isLoading = false;
            });
            _updateMapRadius(); // Initial update
            if (_currentPosition != null) {
              _updateMapUserLocation();
            }
            _updateMapStations();
          },
        ),
      )
      ..loadHtmlString(_getMapHtml());
  }

  void _updateMapUserLocation() {
    if (_currentPosition != null) {
      _controller.runJavaScript(
        'updateUserLocation(${_currentPosition!.latitude}, ${_currentPosition!.longitude})',
      );
    }
  }

  void _updateMapRadius() {
    _controller.runJavaScript('updateRadius($_radius)');
  }

  void _updateMapStations() {
    final jsonStations = jsonEncode(_filteredStations);
    _controller.runJavaScript('updateStations($jsonStations)');
  }

  void _filterStations() {
    if (_currentPosition == null) return;

    setState(() {
      _filteredStations = _allStations.where((station) {
        double distanceInMeters = Geolocator.distanceBetween(
          _currentPosition!.latitude,
          _currentPosition!.longitude,
          station['lat'],
          station['lng'],
        );
        // Add calculated properties for UI
        station['distanceVal'] = distanceInMeters / 1000;
        station['distance'] =
            '${(distanceInMeters / 1000).toStringAsFixed(1)}km';
        // Mock duration logic (assuming 40km/h avg speed)
        int minutes = ((distanceInMeters / 1000) / 40 * 60).round();
        station['duration'] = '$minutes min';

        return (distanceInMeters / 1000) <= _radius;
      }).toList();

      // Sort by distance
      _filteredStations.sort(
        (a, b) =>
            (a['distanceVal'] as double).compareTo(b['distanceVal'] as double),
      );
    });

    _updateMapStations();

    // Auto-draw route to nearest
    if (_filteredStations.isNotEmpty) {
      final nearest = _filteredStations.first;
      _controller.runJavaScript(
        'drawRoute(${nearest['lat']}, ${nearest['lng']})',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // 1. Map Layer
          WebViewWidget(
            controller: _controller,
            gestureRecognizers: {
              Factory<OneSequenceGestureRecognizer>(
                () => EagerGestureRecognizer(),
              ),
            },
          ),

          if (_isLoading)
            const Center(
              child: CircularProgressIndicator(color: AppColors.primaryBlue),
            ),

          // 2. Top Search Bar
          if (widget.showControls)
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => context.go('/app/home'),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.grid_view_rounded,
                            color: AppColors.primaryBlue,
                            size: 20,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _currentPosition != null
                              ? 'Location Found'
                              : 'Locating...',
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: Colors.grey[800],
                            fontWeight: FontWeight.w600,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const Icon(Icons.search, color: AppColors.primaryBlue),
                    ],
                  ),
                ),
              ),
            ),

          // 3. Bottom Controls (Slider + Cards)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    Colors.white.withOpacity(0.95),
                    Colors.white.withOpacity(0.8),
                    Colors.transparent,
                  ],
                  stops: const [0.4, 0.7, 1.0],
                ),
              ),
              padding: const EdgeInsets.only(bottom: 20, top: 40),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Range Slider
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Search Radius',
                              style: AppTextStyles.bodyMedium.copyWith(
                                color: AppColors.textDark,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '${_radius.toInt()} km',
                              style: AppTextStyles.bodyMedium.copyWith(
                                color: AppColors.primaryBlue,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            activeTrackColor: AppColors.primaryBlue,
                            inactiveTrackColor: Colors.grey[200],
                            thumbColor: Colors.white,
                            overlayColor: AppColors.primaryBlue.withOpacity(
                              0.2,
                            ),
                            trackHeight: 4,
                            thumbShape: const RoundSliderThumbShape(
                              enabledThumbRadius: 8,
                            ),
                            overlayShape: const RoundSliderOverlayShape(
                              overlayRadius: 16,
                            ),
                          ),
                          child: Slider(
                            value: _radius,
                            min: 10.0,
                            max: _maxRadius,
                            onChanged: (value) {
                              setState(() {
                                _radius = value;
                              });
                              _updateMapRadius(); // Update visual circle immediately
                            },
                            onChangeEnd: (value) {
                              _filterStations();
                            },
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Station Cards Carousel
                  SizedBox(
                    height: 220, // Increased height to prevent overflow
                    child: _filteredStations.isEmpty
                        ? const Center(
                            child: Text(
                              "No stations in range",
                              style: TextStyle(color: AppColors.textDark),
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            scrollDirection: Axis.horizontal,
                            itemCount: _filteredStations.length,
                            itemBuilder: (context, index) {
                              return _buildStationCard(
                                _filteredStations[index],
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          ),

          // 4. Floating 'Next' Button
          if (widget.showControls)
            Positioned(
              bottom: 340, // Positioned above the slider and carousel
              right: 20,
              child: GestureDetector(
                onTap: () => context.go('/auth/google'),
                child: Container(
                  height: 56,
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  decoration: BoxDecoration(
                    color: AppColors.accentTeal,
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.accentTeal.withOpacity(0.4),
                        blurRadius: 15,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'NEXT',
                        style: AppTextStyles.buttonText.copyWith(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.5,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.arrow_forward_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildStationCard(Map<String, dynamic> station) {
    return GestureDetector(
      onTap: () {
        _controller.runJavaScript(
          'drawRoute(${station['lat']}, ${station['lng']})',
        );
      },
      child: Container(
        width: 300,
        margin: const EdgeInsets.only(right: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.grey[200]!, width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Content
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image Placeholder or Gradient
                Container(
                  height: 90,
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(20),
                    ),
                    gradient: LinearGradient(
                      colors: [
                        AppColors.primaryBlue.withOpacity(0.1),
                        Colors.white,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.charging_station,
                      color: AppColors.primaryBlue,
                      size: 40,
                    ),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        station['name'],
                        style: AppTextStyles.h4.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        station['address'],
                        style: AppTextStyles.bodySmall.copyWith(
                          color: Colors.grey[600],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          _buildInfoBadge(
                            Icons.electrical_services,
                            '${station['points']} Points',
                          ),
                          const SizedBox(width: 8),
                          _buildInfoBadge(
                            Icons.timer,
                            station['duration'] ?? '10 min',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),

            // Navigate Button
            Positioned(
              bottom: 16,
              right: 16,
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.primaryBlue,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryBlue.withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.navigation,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),

            // Distance Badge
            Positioned(
              top: 12,
              left: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColors.primaryBlue.withOpacity(0.2),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 5,
                    ),
                  ],
                ),
                child: Text(
                  station['distance'] ?? '',
                  style: const TextStyle(
                    color: AppColors.primaryBlue,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoBadge(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey[600]),
        const SizedBox(width: 4),
        Text(
          text,
          style: AppTextStyles.bodySmall.copyWith(
            color: Colors.grey[600],
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  String _getMapHtml() {
    return '''
      <!DOCTYPE html>
      <html>
      <head>
        <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no" />
        <link rel="stylesheet" href="https://unpkg.com/leaflet@1.9.4/dist/leaflet.css" />
        <style>
          body { margin: 0; padding: 0; background-color: #ffffff; }
          #map { width: 100%; height: 100vh; }
          .leaflet-control-attribution { display: none !important; }
          
          /* Custom CSS animations for markers */
          @keyframes pulse-ring {
            0% { transform: scale(0.33); opacity: 1; }
            80%, 100% { opacity: 0; }
          }
          @keyframes pulse-dot {
            0% { transform: scale(0.8); }
            50% { transform: scale(1); }
            100% { transform: scale(0.8); }
          }
          
          .user-pulse {
             position: relative;
             width: 20px;
             height: 20px;
          }
          .user-pulse::before {
            content: '';
            position: absolute;
            height: 40px;
            width: 40px;
            background: rgba(74, 132, 241, 0.4);
            border-radius: 50%;
            top: -10px;
            left: -10px;
            animation: pulse-ring 2s cubic-bezier(0.215, 0.61, 0.355, 1) infinite;
          }
          .user-pulse::after {
            content: '';
            position: absolute;
            height: 20px;
            width: 20px;
            background: #4A84F1;
            border-radius: 50%;
            border: 2px solid white;
            box-shadow: 0 0 10px rgba(74, 132, 241, 0.5);
            animation: pulse-dot 2s cubic-bezier(0.455, 0.03, 0.515, 0.955) -0.4s infinite;
          }
          
          .station-marker-inner {
            background-color: white; 
            padding: 6px; 
            border-radius: 50%; 
            border: 2px solid #4A84F1; 
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
            display: flex; 
            align-items: center; 
            justify-content: center; 
            width: 28px; 
            height: 28px;
          }
        </style>
      </head>
      <body>
        <div id="map"></div>
        <script src="https://unpkg.com/leaflet@1.9.4/dist/leaflet.js"></script>
        <script>
          // Initialize map centered on India
          var map = L.map('map', {
            zoomControl: false,
            attributionControl: false
          }).setView([20.5937, 78.9629], 5);

          // Light Mode Tile Layer
          L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
            maxZoom: 19,
          }).addTo(map);

          // User Icon
          var userIcon = L.divIcon({
            className: 'user-marker',
            html: '<div class="user-pulse"></div>',
            iconSize: [20, 20],
            iconAnchor: [10, 10]
          });

          var stationIcon = L.divIcon({
             className: 'station-marker',
             html: '<div class="station-marker-inner"><svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="#4A84F1" width="16px" height="16px"><path d="M7 2v11h3v9l7-12h-4l4-8z"/></svg></div>',
             iconSize: [32, 32],
             iconAnchor: [16, 32]
           });

          var userMarker = null;
          var rangeCircle = null;
          var markersLayer = L.layerGroup().addTo(map);
          var routeLayer = L.layerGroup().addTo(map);

          function updateUserLocation(lat, lng) {
            if (userMarker) {
              userMarker.setLatLng([lat, lng]);
            } else {
              userMarker = L.marker([lat, lng], {icon: userIcon}).addTo(map);
              map.flyTo([lat, lng], 10, {animate: true, duration: 1.5});
            }
            
            if (rangeCircle) {
              rangeCircle.setLatLng([lat, lng]);
            } else {
              rangeCircle = L.circle([lat, lng], {
                color: '#4A84F1',
                fillColor: '#4A84F1',
                fillOpacity: 0.1,
                weight: 1.5,
                radius: ${(_radius * 1000).toInt()} 
              }).addTo(map);
            }
          }

          function updateRadius(radiusKm) {
            if (rangeCircle) {
              rangeCircle.setRadius(radiusKm * 1000);
            }
          }
          
          function updateStations(stations) {
            markersLayer.clearLayers();
            stations.forEach(function(s) {
              var m = L.marker([s.lat, s.lng], {icon: stationIcon})
               .bindPopup('<div style="color:black"><b>' + s.name + '</b><br>' + s.distance + '</div>')
               .on('click', function() {
                  drawRoute(s.lat, s.lng);
               })
               .addTo(markersLayer);
            });
          }

          function drawRoute(toLat, toLng) {
            if (!userMarker) return;
            var from = userMarker.getLatLng();
            
            routeLayer.clearLayers();
            
            var latlngs = [
                [from.lat, from.lng],
                [toLat, toLng]
            ];
            
            // Route Line
            var polyline = L.polyline(latlngs, {
                color: '#4A84F1', 
                weight: 4,
                opacity: 0.8,
                lineCap: 'round'
            }).addTo(routeLayer);
            
             map.fitBounds(polyline.getBounds(), {padding: [50, 50]});
          }
        </script>
      </body>
      </html>
    ''';
  }
}

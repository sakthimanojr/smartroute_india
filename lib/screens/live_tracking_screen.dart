import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../theme/app_theme.dart';
import '../services/socket_service.dart';

class LiveTrackingScreen extends StatefulWidget {
  final String from;
  final String to;
  final dynamic selectedRoute;

  const LiveTrackingScreen({
    super.key,
    required this.from,
    required this.to,
    this.selectedRoute,
  });

  @override
  State<LiveTrackingScreen> createState() => _LiveTrackingScreenState();
}

class _LiveTrackingScreenState extends State<LiveTrackingScreen> {
  Timer? _timer;
  List<LatLng> _routePoints = [];
  List<Marker> _markers = [];
  LatLng? _currentPosition;
  int _currentPointIndex = 0;
  double _interpolationFactor = 0.0; // Interpolation between current and next point
  
  // Simulated stats
  int _speed = 0;
  String _delayText = "On Time";
  String _etaText = "--:--";
  String _nextStopText = "Starting soon...";
  String _activeLegName = "Preparing journey...";
  IconData _activeLegIcon = Icons.directions_run;
  Color _activeLegColor = Colors.grey;
  String _platformOrBay = "";
  bool _connectionShieldActive = false;
  String _shieldMessage = "";

  @override
  void initState() {
    super.initState();
    _setupRoute();
    _startSimulation();
    _connectWebSocket();
  }

  @override
  void dispose() {
    _timer?.cancel();
    SocketService.stopTracking();
    super.dispose();
  }

  void _connectWebSocket() {
    final route = widget.selectedRoute;
    final journeyId = route != null ? route['id']?.toString() ?? 'j_demo' : 'j_demo';
    
    SocketService.trackJourney(
      journeyId,
      (data) {
        if (!mounted) return;
        setState(() {
          if (data['type'] == 'connection_delay') {
            _delayText = "45 min delay";
            _connectionShieldActive = true;
            _shieldMessage = data['message'] ?? 'Connection delayed.';
            _showConnectionDelayDialog(data['message'] ?? 'Connection delayed.');
          } else if (data['type'] == 'traffic_alert') {
            _delayText = "${data['delay_min']} min delay";
            _showTrafficAlertSnackBar(data['message'] ?? 'Heavy traffic detected.');
          } else {
            _delayText = "On Time";
          }
        });
      },
      onStarted: (data) {
        debugPrint("Tracking started: $data");
      }
    );
  }

  void _showConnectionDelayDialog(String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surface,
        title: Row(
          children: const [
            Icon(Icons.warning_amber_rounded, color: Colors.orangeAccent, size: 24),
            SizedBox(width: 8),
            Text('Connection Protection', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
        content: Text(
          message,
          style: const TextStyle(color: AppTheme.softWhite, fontSize: 14, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK', style: TextStyle(color: AppTheme.accentGreen, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _showTrafficAlertSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFFCC5E03),
        behavior: SnackBarBehavior.floating,
        content: Row(
          children: [
            const Icon(Icons.traffic, color: Colors.white, size: 16),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _setupRoute() {
    final route = widget.selectedRoute;
    if (route != null && route['legs'] != null && (route['legs'] as List).isNotEmpty) {
      final List<dynamic> legs = route['legs'];
      
      // Build route points from coordinates
      for (int i = 0; i < legs.length; i++) {
        final leg = legs[i];
        final fromCoords = leg['from_coords'];
        final toCoords = leg['to_coords'];
        
        if (fromCoords != null && fromCoords['lat'] != null && fromCoords['lng'] != null) {
          _routePoints.add(LatLng(
            (fromCoords['lat'] as num).toDouble(),
            (fromCoords['lng'] as num).toDouble(),
          ));
        }
        
        if (toCoords != null && toCoords['lat'] != null && toCoords['lng'] != null) {
          // Add end point as well
          _routePoints.add(LatLng(
            (toCoords['lat'] as num).toDouble(),
            (toCoords['lng'] as num).toDouble(),
          ));
        }
      }

      // Add stops/transfers markers
      for (int i = 0; i < legs.length; i++) {
        final leg = legs[i];
        final fromCoords = leg['from_coords'];
        final mode = leg['mode'] ?? 'Walk';
        final fromName = leg['from'] ?? leg['from_station'] ?? 'Hub';

        if (fromCoords != null && fromCoords['lat'] != null && fromCoords['lng'] != null) {
          _markers.add(Marker(
            point: LatLng(
              (fromCoords['lat'] as num).toDouble(),
              (fromCoords['lng'] as num).toDouble(),
            ),
            width: 80,
            height: 80,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: _getModeColor(mode), width: 1),
                  ),
                  child: Text(
                    fromName.length > 12 ? fromName.substring(0, 10) + '...' : fromName,
                    style: const TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold),
                  ),
                ),
                Icon(
                  i == 0 ? Icons.play_circle_fill : Icons.location_on,
                  color: i == 0 ? AppTheme.accentGreen : _getModeColor(mode),
                  size: 16,
                ),
              ],
            ),
          ));
        }

        // Final destination marker
        if (i == legs.length - 1) {
          final toCoords = leg['to_coords'];
          final toName = leg['to'] ?? leg['to_station'] ?? widget.to;
          if (toCoords != null && toCoords['lat'] != null && toCoords['lng'] != null) {
            _markers.add(Marker(
              point: LatLng(
                (toCoords['lat'] as num).toDouble(),
                (toCoords['lng'] as num).toDouble(),
              ),
              width: 80,
              height: 80,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AppTheme.surface,
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: AppTheme.accentGreen, width: 1),
                    ),
                    child: Text(
                      toName.length > 12 ? toName.substring(0, 10) + '...' : toName,
                      style: const TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const Icon(
                    Icons.flag,
                    color: Colors.red,
                    size: 18,
                  ),
                ],
              ),
            ));
          }
        }
      }
    } else {
      // Fallback coordinates for Chennai -> Bengaluru default
      _routePoints = [
        const LatLng(13.0827, 80.2707), // Chennai Central
        const LatLng(12.9281, 79.3211), // Katpadi Jn
        const LatLng(12.9716, 77.5946), // Bengaluru
      ];

      _markers = [
        Marker(
          point: const LatLng(13.0827, 80.2707),
          width: 80, height: 80,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: AppTheme.transportTrain),
                ),
                child: const Text('Chennai Central', style: TextStyle(color: Colors.white, fontSize: 8)),
              ),
              const Icon(Icons.location_on, color: AppTheme.transportTrain, size: 16),
            ],
          ),
        ),
        Marker(
          point: const LatLng(12.9716, 77.5946),
          width: 80, height: 80,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: AppTheme.accentGreen),
                ),
                child: const Text('Bengaluru', style: TextStyle(color: Colors.white, fontSize: 8)),
              ),
              const Icon(Icons.flag, color: Colors.red, size: 18),
            ],
          ),
        ),
      ];
    }

    if (_routePoints.isNotEmpty) {
      _currentPosition = _routePoints.first;
    }
  }

  void _startSimulation() {
    if (_routePoints.length < 2) return;

    _timer = Timer.periodic(const Duration(milliseconds: 1500), (timer) {
      if (!mounted) return;

      setState(() {
        // Increment interpolation
        _interpolationFactor += 0.15;
        if (_interpolationFactor >= 1.0) {
          _interpolationFactor = 0.0;
          _currentPointIndex++;
          if (_currentPointIndex >= _routePoints.length - 1) {
            _currentPointIndex = 0; // Loop simulation
          }
        }

        // Interpolate live position
        final start = _routePoints[_currentPointIndex];
        final end = _routePoints[_currentPointIndex + 1];
        
        final lat = start.latitude + (end.latitude - start.latitude) * _interpolationFactor;
        final lng = start.longitude + (end.longitude - start.longitude) * _interpolationFactor;
        _currentPosition = LatLng(lat, lng);

        // Update stats based on location/legs
        _updateSimulatedStats();
      });
    });
  }

  void _updateSimulatedStats() {
    final route = widget.selectedRoute;
    if (route != null && route['legs'] != null) {
      final List<dynamic> legs = route['legs'];
      
      // Determine which leg we are currently in based on index
      // Since routePoints list has 2*legs.length elements (from & to for each leg)
      int activeLegIndex = (_currentPointIndex ~/ 2).clamp(0, legs.length - 1);
      final leg = legs[activeLegIndex];
      final mode = leg['mode'] ?? 'Walk';
      final operator = leg['operator'] ?? leg['detail'] ?? mode;
      final number = leg['number'] ?? leg['train_number'] ?? '';
      
      _activeLegName = number.isNotEmpty ? '$number - $operator' : operator;
      _activeLegIcon = _getModeIcon(mode);
      _activeLegColor = _getModeColor(mode);
      _platformOrBay = leg['platform'] ?? leg['bay'] ?? '';

      // Speeds (auto-varied)
      if (mode == 'Walk') {
        _speed = 4;
        _nextStopText = "Arriving at ${leg['to'] ?? leg['to_station'] ?? 'next stop'} soon";
      } else if (mode == 'Train') {
        _speed = 75 + (activeLegIndex % 3) * 12;
        _nextStopText = "Next station: ${leg['to'] ?? leg['to_station']} in 15 mins";
      } else if (mode == 'Bus') {
        _speed = 55 + (activeLegIndex % 2) * 8;
        _nextStopText = "Next stop: ${leg['to'] ?? leg['to_station']} in 22 mins";
      } else if (mode == 'Metro') {
        _speed = 38;
        _nextStopText = "Next station: ${leg['to'] ?? leg['to_station']} in 3 mins";
      } else if (mode == 'Flight') {
        _speed = 720;
        _nextStopText = "Cruising at 32,000 ft. ETA is on time";
      } else {
        _speed = 45;
        _nextStopText = "Heading to destination";
      }

      _etaText = leg['arrival'] ?? '--:--';
      if (_connectionShieldActive) {
        _delayText = "45 min delay";
        _nextStopText = "⚠️ delay alert: Connection shield has rescheduled connecting cab to prevent cancellation.";
      } else {
        _delayText = activeLegIndex % 3 == 1 ? "2 min delay" : "On Time";
      }
    } else {
      // Fallback static simulation details
      _activeLegName = "12671 - KSR Bengaluru Express";
      _activeLegIcon = Icons.train;
      _activeLegColor = AppTheme.transportTrain;
      _speed = 78;
      _delayText = "5 min delay";
      _etaText = "12:45";
      _nextStopText = "Next Stop: Katpadi Jn (KPD) in 35 min";
    }
  }

  Color _getModeColor(String mode) {
    switch (mode) {
      case 'Walk':
        return AppTheme.accentGreen;
      case 'Train':
        return AppTheme.transportTrain;
      case 'Bus':
        return AppTheme.transportBus;
      case 'Metro':
        return AppTheme.transportMetro;
      case 'Flight':
        return const Color(0xFF7B61FF);
      case 'Cab':
        return const Color(0xFFFFB800);
      default:
        return AppTheme.mutedText;
    }
  }

  IconData _getModeIcon(String mode) {
    switch (mode) {
      case 'Walk':
        return Icons.directions_walk;
      case 'Train':
        return Icons.train;
      case 'Bus':
        return Icons.directions_bus;
      case 'Metro':
        return Icons.subway;
      case 'Flight':
        return Icons.flight;
      case 'Cab':
        return Icons.local_taxi;
      default:
        return Icons.directions_run;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Determine bounds/center of map
    final centerPoint = _currentPosition ?? const LatLng(13.0827, 80.2707);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.softWhite),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Live Tracking', style: TextStyle(color: AppTheme.softWhite, fontSize: 16, fontWeight: FontWeight.bold)),
        actions: [
          IconButton(icon: const Icon(Icons.share_outlined, color: AppTheme.softWhite), onPressed: () {}),
        ],
      ),
      body: Column(
        children: [
          // Top Active Leg Card
          Container(
            padding: const EdgeInsets.all(16),
            color: AppTheme.surface,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: _activeLegColor.withOpacity(0.15), borderRadius: BorderRadius.circular(8)),
                      child: Icon(_activeLegIcon, color: _activeLegColor, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_activeLegName, style: const TextStyle(color: AppTheme.softWhite, fontSize: 14, fontWeight: FontWeight.bold)),
                          Text(
                            _platformOrBay.isNotEmpty 
                              ? 'Departs from $_platformOrBay' 
                              : 'Dynamic Multi-Modal Route',
                            style: const TextStyle(color: AppTheme.mutedTextDark, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: _delayText.contains("delay") 
                          ? Colors.orange.withOpacity(0.15) 
                          : AppTheme.accentGreen.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        _delayText,
                        style: TextStyle(
                          color: _delayText.contains("delay") ? Colors.orange : AppTheme.accentGreen,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(_nextStopText, style: const TextStyle(color: AppTheme.mutedText, fontSize: 13, fontWeight: FontWeight.w500)),
              ],
            ),
          ),
          if (_connectionShieldActive) ...[
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blueAccent.withOpacity(0.08),
                border: Border.all(color: Colors.blueAccent.withOpacity(0.2)),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.shield, color: Colors.blueAccent, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Connection Shield Protected',
                          style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _shieldMessage,
                          style: const TextStyle(color: AppTheme.mutedText, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
          
          // Simulation Map area
          Expanded(
            child: Stack(
              children: [
                FlutterMap(
                  options: MapOptions(
                    initialCenter: centerPoint,
                    initialZoom: 9,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: 'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}.png',
                      subdomains: const ['a', 'b', 'c'],
                      userAgentPackageName: 'com.smartroute.india',
                    ),
                    if (_routePoints.isNotEmpty)
                      PolylineLayer(
                        polylines: [
                          Polyline(
                            points: _routePoints,
                            color: _activeLegColor.withOpacity(0.8),
                            strokeWidth: 4,
                          ),
                        ],
                      ),
                    MarkerLayer(
                      markers: [
                        ..._markers,
                        // Simulated Moving Marker representing GPS Position
                        if (_currentPosition != null)
                          Marker(
                            point: _currentPosition!,
                            width: 44,
                            height: 44,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Container(
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    color: _activeLegColor.withOpacity(0.3),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                Container(
                                  width: 14,
                                  height: 14,
                                  decoration: BoxDecoration(
                                    color: _activeLegColor,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: Colors.white, width: 2),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
                // Tracking Indicator HUD pill
                Positioned(
                  top: 16,
                  left: 16,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppTheme.surface.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppTheme.borderGlow),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'SIMULATING GPS SIGNAL',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Bottom dynamic tracking stat grid
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: AppTheme.surface,
              boxShadow: [BoxShadow(color: Color(0x0A000000), blurRadius: 10, offset: Offset(0, -4))],
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _LiveStat('Speed', '$_speed km/h'),
                    _LiveStat('Delay', _delayText.contains("delay") ? _delayText.split(" ").first + " m" : "0 m"),
                    _LiveStat('ETA', _etaText),
                    _LiveStat('Status', _speed > 0 ? 'Moving' : 'Idle'),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Notifications set! We will alert you 10 mins before arrival.'),
                          backgroundColor: AppTheme.accentGreen,
                        ),
                      );
                    },
                    icon: const Icon(Icons.notifications_active_outlined, color: AppTheme.accentGreen),
                    label: const Text('Get Alert on Arrival', style: TextStyle(color: AppTheme.accentGreen, fontWeight: FontWeight.bold)),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppTheme.accentGreen),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _LiveStat(String label, String value) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: AppTheme.mutedTextDark, fontSize: 11)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(color: AppTheme.softWhite, fontSize: 15, fontWeight: FontWeight.bold)),
      ],
    );
  }
}

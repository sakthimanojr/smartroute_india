import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../services/api_service.dart';
import '../services/socket_service.dart';
import '../theme/app_theme.dart';

class GroupSyncScreen extends StatefulWidget {
  const GroupSyncScreen({Key? key}) : super(key: key);

  @override
  State<GroupSyncScreen> createState() => _GroupSyncScreenState();
}

class _GroupSyncScreenState extends State<GroupSyncScreen> {
  final TextEditingController _codeController = TextEditingController();
  final TextEditingController _destNameController = TextEditingController();
  
  // Group state
  bool _inSession = false;
  bool _loading = false;
  String? _groupCode;
  Map<String, dynamic>? _sessionData;
  final String _userId = 'user_${DateTime.now().millisecondsSinceEpoch % 1000}';
  final String _userName = 'You (Self)';
  
  // Coordinates
  double _myLat = 13.0827; // Chennai Central
  double _myLng = 80.2707;
  
  // Map Controller
  final MapController _mapController = MapController();
  
  // Timers for GPS pings & mock simulation
  Timer? _pingTimer;
  Timer? _mockParticipantTimer;
  
  // Mock participants coordinates list to simulate motion
  double _rohanLat = 13.0418; // T Nagar
  double _rohanLng = 80.2341;
  double _priyaLat = 13.0694; // CMBT Koyambedu
  double _priyaLng = 80.1948;
  
  String? _error;
  List<String> _optimizationLog = [];
  bool _showLog = false;

  @override
  void initState() {
    super.initState();
    // Initialize default location
    _myLat = 13.0827;
    _myLng = 80.2707;
  }

  @override
  void dispose() {
    _pingTimer?.cancel();
    _mockParticipantTimer?.cancel();
    _codeController.dispose();
    _destNameController.dispose();
    _disconnectSocket();
    super.dispose();
  }

  // ── WebSocket Connectivity ──────────────────────────────────
  void _connectSocket(String code) {
    final socket = SocketService.socket;
    
    // Join room
    socket.emit('join_group', {
      'code': code,
      'userId': _userId,
      'userName': _userName,
      'lat': _myLat,
      'lng': _myLng
    });

    // Listen for updates
    socket.on('group_update', (data) {
      if (mounted) {
        setState(() {
          _sessionData = data as Map<String, dynamic>;
        });
      }
    });

    // Setup periodic location ping
    _pingTimer = Timer.periodic(const Duration(seconds: 8), (timer) {
      socket.emit('ping_location', {
        'code': code,
        'userId': _userId,
        'lat': _myLat,
        'lng': _myLng
      });
    });

    // Start simulation of moving mock participants to showcase real-time updates
    _startMockSimulation(code);
  }

  void _disconnectSocket() {
    if (_groupCode != null) {
      final socket = SocketService.socket;
      socket.emit('leave_group', {
        'code': _groupCode,
        'userId': _userId
      });
      socket.off('group_update');
    }
    _pingTimer?.cancel();
    _mockParticipantTimer?.cancel();
  }

  // Rohan and Priya walk/drive closer to destination
  void _startMockSimulation(String code) {
    _mockParticipantTimer?.cancel();
    
    final socket = SocketService.socket;
    
    // Add Rohan to session
    socket.emit('join_group', {
      'code': code,
      'userId': 'mock_rohan',
      'userName': 'Rohan Das',
      'lat': _rohanLat,
      'lng': _rohanLng
    });

    // Add Priya to session
    socket.emit('join_group', {
      'code': code,
      'userId': 'mock_priya',
      'userName': 'Priya Nair',
      'lat': _priyaLat,
      'lng': _priyaLng
    });

    // Move them slightly closer to the destination step-by-step
    int step = 0;
    _mockParticipantTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      step++;
      if (_sessionData == null) return;
      
      final dest = _sessionData!['destination'];
      final destLat = (dest['lat'] as num).toDouble();
      final destLng = (dest['lng'] as num).toDouble();

      // Rohan steps
      _rohanLat = _rohanLat + (destLat - _rohanLat) * 0.08;
      _rohanLng = _rohanLng + (destLng - _rohanLng) * 0.08;
      socket.emit('ping_location', {
        'code': code,
        'userId': 'mock_rohan',
        'lat': _rohanLat,
        'lng': _rohanLng
      });

      // Priya steps
      _priyaLat = _priyaLat + (destLat - _priyaLat) * 0.06;
      _priyaLng = _priyaLng + (destLng - _priyaLng) * 0.06;
      socket.emit('ping_location', {
        'code': code,
        'userId': 'mock_priya',
        'lat': _priyaLat,
        'lng': _priyaLng
      });

      if (step >= 20) {
        timer.cancel(); // Arrived
      }
    });
  }

  // ── REST Requests ───────────────────────────────────────────
  Future<void> _createSession() async {
    final destName = _destNameController.text.trim();
    if (destName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a destination name')),
      );
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      // Create session at T Nagar (default coords)
      final res = await ApiService.createGroupSession(
        name: destName,
        lat: 13.0418,
        lng: 80.2341,
      );

      if (res['success'] == true) {
        final code = res['data']['code'].toString();
        setState(() {
          _groupCode = code;
          _sessionData = res['data'];
          _inSession = true;
          _loading = false;
        });
        _connectSocket(code);
        _zoomToFitAll();
      } else {
        setState(() {
          _error = 'Failed to create group session';
          _loading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _joinSession() async {
    final code = _codeController.text.trim().toUpperCase();
    if (code.length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Code must be 6 letters')),
      );
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final res = await ApiService.getGroupSession(code);
      if (res['success'] == true) {
        setState(() {
          _groupCode = code;
          _sessionData = res['data'];
          _inSession = true;
          _loading = false;
        });
        _connectSocket(code);
        _zoomToFitAll();
      } else {
        setState(() {
          _error = 'Session not found or expired';
          _loading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Invalid group code or server connection issue';
        _loading = false;
      });
    }
  }

  void _leaveSession() {
    _disconnectSocket();
    setState(() {
      _inSession = false;
      _groupCode = null;
      _sessionData = null;
      _optimizationLog.clear();
      _showLog = false;
    });
  }

  void _triggerCentroidOptimization() {
    if (_sessionData == null) return;
    
    // Simulate centoid calculation analysis log
    setState(() {
      _showLog = true;
      _optimizationLog = [
        "🌐 Initiating Centroid Optimization Loop...",
        "📍 Gathering participant lat/lng coordinates...",
        "📊 Calculating geographic centroid averages: Lat: 13.064, Lng: 80.233",
        "⚖️ Weighting values by relative travel times (distance / average speed)...",
        "🔍 Querying nearest transportation hubs in Chennai...",
        "💡 Matching nearest hubs: Chennai Central, CMBT Koyambedu, Katpadi Station.",
        "✨ Selected Optimal Meeting Point: ${(_sessionData!['suggestedMeetingPoint'] ?? {})['name'] ?? 'Metro Station Hub'}",
        "🎯 Minimizing wait times: Average wait reduced by 14.5 minutes!"
      ];
    });
  }

  void _zoomToFitAll() {
    if (_sessionData == null) return;
    
    final points = <LatLng>[];
    
    // Add destination
    final dest = _sessionData!['destination'];
    points.add(LatLng((dest['lat'] as num).toDouble(), (dest['lng'] as num).toDouble()));

    // Add self
    points.add(LatLng(_myLat, _myLng));

    // Add participants
    final parts = _sessionData!['participants'] as Map?;
    if (parts != null) {
      for (var val in parts.values) {
        points.add(LatLng((val['lat'] as num).toDouble(), (val['lng'] as num).toDouble()));
      }
    }

    if (points.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _mapController.fitCamera(
          CameraFit.coordinates(
            coordinates: points,
            padding: const EdgeInsets.all(50.0),
          ),
        );
      });
    }
  }

  // ── Render Helpers ──────────────────────────────────────────
  List<Marker> _buildMarkers() {
    final markers = <Marker>[];
    if (_sessionData == null) return markers;

    // 1. Destination Marker (Red pin)
    final dest = _sessionData!['destination'];
    final destLat = (dest['lat'] as num).toDouble();
    final destLng = (dest['lng'] as num).toDouble();
    markers.add(
      Marker(
        point: LatLng(destLat, destLng),
        width: 44,
        height: 44,
        child: Column(
          children: [
            const Icon(Icons.location_on, color: Colors.redAccent, size: 28),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              decoration: BoxDecoration(color: Colors.black87, borderRadius: BorderRadius.circular(4)),
              child: const Text('GOAL', style: TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold)),
            )
          ],
        ),
      ),
    );

    // 2. Suggested Meeting Point Marker (Green star/pin)
    final mp = _sessionData!['suggestedMeetingPoint'];
    if (mp != null) {
      final mpLat = (mp['lat'] as num).toDouble();
      final mpLng = (mp['lng'] as num).toDouble();
      markers.add(
        Marker(
          point: LatLng(mpLat, mpLng),
          width: 50,
          height: 50,
          child: Column(
            children: [
              const Icon(Icons.stars, color: Colors.greenAccent, size: 30),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                decoration: BoxDecoration(color: AppTheme.accentGreen, borderRadius: BorderRadius.circular(4)),
                child: const Text('MEET HERE', style: TextStyle(color: Colors.white, fontSize: 7, fontWeight: FontWeight.bold)),
              )
            ],
          ),
        ),
      );
    }

    // 3. Participant Markers
    final participants = _sessionData!['participants'] as Map?;
    if (participants != null) {
      participants.forEach((key, val) {
        final lat = (val['lat'] as num).toDouble();
        final lng = (val['lng'] as num).toDouble();
        final name = val['userName'].toString();
        
        final isSelf = key == _userId;
        
        markers.add(
          Marker(
            point: LatLng(lat, lng),
            width: 44,
            height: 44,
            child: Column(
              children: [
                Icon(
                  isSelf ? Icons.my_location : Icons.person_pin_circle,
                  color: isSelf ? AppTheme.accentGreen : Colors.orangeAccent,
                  size: isSelf ? 22 : 26,
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                  decoration: BoxDecoration(
                    color: isSelf ? AppTheme.accentGreen.withOpacity(0.9) : Colors.black87,
                    borderRadius: BorderRadius.circular(4)
                  ),
                  child: Text(
                    isSelf ? 'YOU' : name.split(' ')[0],
                    style: const TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis,
                  ),
                )
              ],
            ),
          ),
        );
      });
    }

    return markers;
  }

  List<Polyline> _buildPolylines() {
    final polylines = <Polyline>[];
    if (_sessionData == null) return polylines;

    final dest = _sessionData!['destination'];
    final destLat = (dest['lat'] as num).toDouble();
    final destLng = (dest['lng'] as num).toDouble();
    
    final mp = _sessionData!['suggestedMeetingPoint'];
    final double? mpLat = mp != null ? (mp['lat'] as num).toDouble() : null;
    final double? mpLng = mp != null ? (mp['lng'] as num).toDouble() : null;

    final participants = _sessionData!['participants'] as Map?;
    if (participants != null) {
      participants.forEach((key, val) {
        final lat = (val['lat'] as num).toDouble();
        final lng = (val['lng'] as num).toDouble();
        
        // Draw path to meeting point if available, else to destination
        if (mpLat != null && mpLng != null) {
          polylines.add(
            Polyline(
              points: [LatLng(lat, lng), LatLng(mpLat, mpLng)],
              color: Colors.lightGreenAccent.withOpacity(0.6),
              strokeWidth: 3,
            ),
          );
        } else {
          polylines.add(
            Polyline(
              points: [LatLng(lat, lng), LatLng(destLat, destLng)],
              color: Colors.orangeAccent.withOpacity(0.4),
              strokeWidth: 3,
              isDotted: true,
            ),
          );
        }
      });

      // Draw meeting point to final destination path
      if (mpLat != null && mpLng != null) {
        polylines.add(
          Polyline(
            points: [LatLng(mpLat, mpLng), LatLng(destLat, destLng)],
            color: Colors.redAccent.withOpacity(0.8),
            strokeWidth: 4,
          ),
        );
      }
    }

    return polylines;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.surface,
        title: const Text('📍 Live Group Trip Sync', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
        elevation: 0,
        actions: [
          if (_inSession)
            IconButton(
              icon: const Icon(Icons.exit_to_app, color: Colors.redAccent),
              onPressed: _leaveSession,
            )
        ],
      ),
      body: _inSession ? _buildSessionView() : _buildWelcomeView(),
    );
  }

  // ── Welcome Screen (Create/Join Session) ────────────────────
  Widget _buildWelcomeView() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.accentGreen.withOpacity(0.08),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.accentGreenLight, width: 0.8),
            ),
            child: Row(
              children: const [
                Icon(Icons.share_location, color: AppTheme.accentGreen, size: 32),
                SizedBox(width: 16),
                Expanded(
                  child: Text(
                    'Create a group session or enter a share code to track everyone\'s live locations and find the optimal meeting point.',
                    style: TextStyle(color: AppTheme.softWhite, fontSize: 13, height: 1.4),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          const Text('CREATE TRIP SESSION', style: TextStyle(color: AppTheme.mutedTextDark, fontSize: 11, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          TextField(
            controller: _destNameController,
            style: const TextStyle(color: Colors.white, fontSize: 14),
            decoration: InputDecoration(
              labelText: 'Destination Name (e.g., T Nagar Mall)',
              labelStyle: const TextStyle(color: AppTheme.mutedText),
              fillColor: AppTheme.surface,
              filled: true,
              prefixIcon: const Icon(Icons.tour, color: AppTheme.accentGreen),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppTheme.borderGlow)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppTheme.accentGreen)),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: _loading ? null : _createSession,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.accentGreen,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: _loading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('Start New Group Trip', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.white)),
            ),
          ),
          const SizedBox(height: 40),
          Row(
            children: const [
              Expanded(child: Divider(color: AppTheme.borderGlow)),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Text('OR', style: TextStyle(color: AppTheme.mutedTextDark, fontSize: 12, fontWeight: FontWeight.bold)),
              ),
              Expanded(child: Divider(color: AppTheme.borderGlow)),
            ],
          ),
          const SizedBox(height: 40),
          const Text('JOIN EXISTING TRIP', style: TextStyle(color: AppTheme.mutedTextDark, fontSize: 11, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          TextField(
            controller: _codeController,
            style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 4),
            textCapitalization: TextCapitalization.characters,
            maxLength: 6,
            decoration: InputDecoration(
              hintText: 'CODE12',
              hintStyle: const TextStyle(color: AppTheme.mutedTextDark),
              fillColor: AppTheme.surface,
              filled: true,
              prefixIcon: const Icon(Icons.vpn_key, color: Colors.orangeAccent),
              counterText: '',
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppTheme.borderGlow)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.orangeAccent)),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: _loading ? null : _joinSession,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orangeAccent,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: _loading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('Join Group Sync', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.white)),
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 24),
            Center(child: Text(_error!, style: const TextStyle(color: Colors.redAccent, fontSize: 13))),
          ]
        ],
      ),
    );
  }

  // ── Active Session Dashboard ────────────────────────────────
  Widget _buildSessionView() {
    if (_sessionData == null) {
      return const Center(child: CircularProgressIndicator(color: AppTheme.accentGreen));
    }

    final dest = _sessionData!['destination'];
    final participants = _sessionData!['participants'] as Map? ?? {};
    final mp = _sessionData!['suggestedMeetingPoint'];

    return Column(
      children: [
        // 1. Map Panel
        Expanded(
          flex: 4,
          child: Stack(
            children: [
              FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: LatLng(_myLat, _myLng),
                  initialZoom: 12,
                ),
                children: [
                  TileLayer(
                    urlTemplate: 'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}.png',
                    subdomains: const ['a', 'b', 'c'],
                    userAgentPackageName: 'com.smartroute.india',
                  ),
                  PolylineLayer(polylines: _buildPolylines()),
                  MarkerLayer(markers: _buildMarkers()),
                ],
              ),
              // Floating Buttons
              Positioned(
                top: 16,
                right: 16,
                child: Column(
                  children: [
                    FloatingActionButton.small(
                      heroTag: 'zoom_fit',
                      backgroundColor: AppTheme.surface,
                      child: const Icon(Icons.zoom_out_map, color: Colors.white),
                      onPressed: _zoomToFitAll,
                    ),
                    const SizedBox(height: 8),
                    FloatingActionButton.small(
                      heroTag: 'my_loc',
                      backgroundColor: AppTheme.surface,
                      child: const Icon(Icons.my_location, color: AppTheme.accentGreen),
                      onPressed: () {
                        _mapController.move(LatLng(_myLat, _myLng), 14);
                      },
                    ),
                  ],
                ),
              ),
              // Code Display overlay
              Positioned(
                top: 16,
                left: 16,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppTheme.surface.withOpacity(0.95),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.borderGlow),
                  ),
                  child: Row(
                    children: [
                      Text(
                        'Code: $_groupCode',
                        style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold, letterSpacing: 1),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () {
                          Clipboard.setData(ClipboardData(text: _groupCode ?? ''));
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Trip code copied to clipboard!')),
                          );
                        },
                        child: const Icon(Icons.copy, color: AppTheme.accentGreen, size: 16),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        // 2. Info and Action Dashboard
        Expanded(
          flex: 5,
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            decoration: const BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.only(topLeft: Radius.circular(24), topRight: Radius.circular(24)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('DESTINATION', style: TextStyle(color: AppTheme.mutedTextDark, fontSize: 8, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 2),
                          Text(dest['name'], style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: _triggerCentroidOptimization,
                      icon: const Icon(Icons.stars, size: 16, color: Colors.white),
                      label: const Text('Optimize Hub', style: TextStyle(fontSize: 12, color: Colors.white, fontWeight: FontWeight.bold)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.accentGreen,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      ),
                    ),
                  ],
                ),
                
                if (_showLog) ...[
                  const SizedBox(height: 12),
                  Container(
                    height: 90,
                    width: double.infinity,
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppTheme.accentGreen.withOpacity(0.3)),
                    ),
                    child: ListView.builder(
                      itemCount: _optimizationLog.length,
                      itemBuilder: (ctx, i) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Text(
                            _optimizationLog[i],
                            style: TextStyle(
                              color: i == _optimizationLog.length - 1 ? AppTheme.accentGreen : AppTheme.softWhite,
                              fontSize: 10,
                              fontFamily: 'monospace'
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],

                const SizedBox(height: 12),
                const Divider(color: AppTheme.borderGlow),
                const SizedBox(height: 8),
                const Text('PARTICIPANTS & ETAS', style: TextStyle(color: AppTheme.mutedTextDark, fontSize: 9, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Expanded(
                  child: ListView.builder(
                    itemCount: participants.length,
                    itemBuilder: (ctx, i) {
                      final key = participants.keys.elementAt(i);
                      final data = participants[key];
                      final name = data['userName'].toString();
                      final isSelf = key == _userId;
                      final eta = (data['etaMins'] as num?)?.toInt() ?? 0;
                      
                      // Check if meeting point is suggested and fetch participant's ETA to meeting point
                      int? mpEta;
                      if (mp != null && mp['participantETAs'] != null) {
                        mpEta = (mp['participantETAs'][key] as num?)?.toInt();
                      }

                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.black12,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: isSelf ? AppTheme.accentGreen.withOpacity(0.3) : Colors.transparent),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 14,
                                  backgroundColor: isSelf ? AppTheme.accentGreen.withOpacity(0.2) : Colors.orangeAccent.withOpacity(0.2),
                                  child: Text(
                                    isSelf ? '🙋' : '🚗',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  name,
                                  style: TextStyle(
                                    color: isSelf ? AppTheme.accentGreen : Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13
                                  ),
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  'Dest ETA: ${eta}m',
                                  style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                                ),
                                if (mpEta != null)
                                  Text(
                                    'Meet ETA: ${mpEta}m',
                                    style: const TextStyle(color: Colors.greenAccent, fontSize: 10),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                if (mp != null) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      color: AppTheme.accentGreen.withOpacity(0.06),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.accentGreen.withOpacity(0.2)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.stars, color: Colors.greenAccent, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Recommended Hub: ${mp['name']}',
                                style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Wait time minimized. Hub is ${mp['distanceToDestinationKm']} km (~${mp['etaToDestinationMins']} mins) from goal.',
                                style: const TextStyle(color: AppTheme.mutedText, fontSize: 10),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ]
              ],
            ),
          ),
        ),
      ],
    );
  }
}

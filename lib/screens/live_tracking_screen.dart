import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../theme/app_theme.dart';

class LiveTrackingScreen extends StatelessWidget {
  final String from;
  final String to;

  const LiveTrackingScreen({super.key, required this.from, required this.to});

  @override
  Widget build(BuildContext context) {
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
          IconButton(icon: const Icon(Icons.more_vert, color: AppTheme.softWhite), onPressed: () {}),
        ],
      ),
      body: Column(
        children: [
          // Top Card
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
                      decoration: BoxDecoration(color: AppTheme.transportTrain.withOpacity(0.15), borderRadius: BorderRadius.circular(8)),
                      child: const Icon(Icons.train, color: AppTheme.transportTrain, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text('12671 - KSR Bengaluru Express', style: TextStyle(color: AppTheme.softWhite, fontSize: 14, fontWeight: FontWeight.bold)),
                          Text('Sleeper Class (SL)', style: TextStyle(color: AppTheme.mutedTextDark, fontSize: 12)),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: AppTheme.accentGreen.withOpacity(0.15), borderRadius: BorderRadius.circular(4)),
                      child: const Text('On Time', style: TextStyle(color: AppTheme.accentGreen, fontSize: 11, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text('Next Stop: Katpadi Jn (KPD) in 35 min', style: TextStyle(color: AppTheme.mutedText, fontSize: 13, fontWeight: FontWeight.w500)),
              ],
            ),
          ),
          
          // Map area
          Expanded(
            child: Stack(
              children: [
                FlutterMap(
                  options: const MapOptions(
                    initialCenter: LatLng(12.9716, 79.1325), // roughly Katpadi
                    initialZoom: 9,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: 'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}.png',
                      subdomains: const ['a', 'b', 'c'],
                      userAgentPackageName: 'com.smartroute.india',
                    ),
                    PolylineLayer(
                      polylines: [
                        Polyline(
                          points: const [LatLng(13.0827, 80.2707), LatLng(12.9716, 79.1325), LatLng(12.9716, 77.5946)],
                          color: AppTheme.accentGreen,
                          strokeWidth: 4,
                        ),
                      ],
                    ),
                    MarkerLayer(
                      markers: [
                        const Marker(point: LatLng(13.0827, 80.2707), child: Icon(Icons.circle, color: AppTheme.mutedTextDark, size: 14)),
                        const Marker(point: LatLng(12.9716, 77.5946), child: Icon(Icons.circle, color: AppTheme.mutedTextDark, size: 14)),
                        // Live location indicator
                        Marker(
                          point: const LatLng(13.0, 79.5),
                          width: 40, height: 40,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Container(width: 24, height: 24, decoration: BoxDecoration(color: AppTheme.secondaryCyan.withOpacity(0.3), shape: BoxShape.circle)),
                              Container(width: 14, height: 14, decoration: const BoxDecoration(color: AppTheme.secondaryCyan, shape: BoxShape.circle, border: Border.fromBorderSide(BorderSide(color: Colors.white, width: 2)))),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Bottom Info Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              boxShadow: const [BoxShadow(color: Color(0x0A000000), blurRadius: 10, offset: Offset(0, -4))],
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _LiveStat('Speed', '78 km/h'),
                    _LiveStat('Delay', '5 min'),
                    _LiveStat('ETA', '12:45'),
                    _LiveStat('Platform', '5'),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {},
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

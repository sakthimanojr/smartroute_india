import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'live_tracking_screen.dart';

class TicketScreen extends StatelessWidget {
  final String from;
  final String to;
  final int cost;
  final dynamic selectedRoute;

  const TicketScreen({
    super.key,
    required this.from,
    required this.to,
    required this.cost,
    this.selectedRoute,
  });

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
    final List<dynamic> legs = selectedRoute != null ? (selectedRoute['legs'] ?? []) : [];

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.softWhite),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('My Ticket', style: TextStyle(color: AppTheme.softWhite, fontSize: 16, fontWeight: FontWeight.bold)),
        actions: [
          IconButton(icon: const Icon(Icons.download_outlined, color: AppTheme.softWhite), onPressed: () {}),
          IconButton(icon: const Icon(Icons.share_outlined, color: AppTheme.softWhite), onPressed: () {}),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Ticket Card
            Container(
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.borderGlow),
                boxShadow: const [BoxShadow(color: Color(0x05000000), blurRadius: 10, offset: Offset(0, 4))],
              ),
              child: Column(
                children: [
                  // Header
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.accentGreen.withOpacity(0.1),
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: const [
                            Icon(Icons.check_circle, color: AppTheme.accentGreen, size: 20),
                            SizedBox(width: 8),
                            Text('Booking Confirmed', style: TextStyle(color: AppTheme.accentGreen, fontSize: 14, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(color: AppTheme.accentGreen, borderRadius: BorderRadius.circular(4)),
                          child: const Text('PNR: SR25A387C9', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ),
                  
                  // QR Code mock
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Center(
                      child: Container(
                        width: 120, height: 120,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: AppTheme.borderGlow),
                          image: const DecorationImage(
                            image: NetworkImage('https://api.qrserver.com/v1/create-qr-code/?size=150x150&data=SR25A387C9'),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Route Info
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            from,
                            style: const TextStyle(color: AppTheme.softWhite, fontSize: 16, fontWeight: FontWeight.bold),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const Icon(Icons.arrow_right_alt, color: AppTheme.mutedText),
                        Expanded(
                          child: Text(
                            to,
                            style: const TextStyle(color: AppTheme.softWhite, fontSize: 16, fontWeight: FontWeight.bold),
                            textAlign: TextAlign.end,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text('25 May 2026', style: TextStyle(color: AppTheme.mutedText, fontSize: 13)),
                  
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Divider(color: AppTheme.borderGlow, height: 1, indent: 16, endIndent: 16),
                  ),

                  // Journey Legs (Dynamic if available, else hardcoded fallback)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      children: legs.isNotEmpty
                          ? legs.map<Widget>((leg) {
                              final mode = leg['mode'] ?? 'Walk';
                              final operator = leg['operator'] ?? leg['detail'] ?? mode;
                              final number = leg['number'] ?? leg['train_number'] ?? '';
                              final startTime = leg['departure'] ?? '';
                              final endTime = leg['arrival'] ?? '';
                              final fromSt = leg['from'] ?? leg['from_station'] ?? from;
                              final toSt = leg['to'] ?? leg['to_station'] ?? to;

                              return Padding(
                                padding: const EdgeInsets.only(bottom: 16),
                                child: _TicketLeg(
                                  icon: _getModeIcon(mode),
                                  color: _getModeColor(mode),
                                  title: number.isNotEmpty ? '$number - $operator' : operator,
                                  subtitle: '$startTime $fromSt → $endTime $toSt',
                                  seatInfo: mode == 'Walk' 
                                      ? 'Walking route segment'
                                      : mode == 'Train' 
                                          ? 'Coach S4, Seat 23 (Lower)' 
                                          : mode == 'Bus' 
                                              ? 'Seat 14 (Window)' 
                                              : 'Confirmed Seat / Ticket',
                                ),
                              );
                            }).toList()
                          : [
                              const _TicketLeg(
                                icon: Icons.train,
                                color: AppTheme.transportTrain,
                                title: '12671 - KSR Bengaluru Express',
                                subtitle: '06:30 Chennai Central → 09:10 Katpadi Jn',
                                seatInfo: 'Coach S4, Seat 23 (Lower)',
                              ),
                              const SizedBox(height: 16),
                              const _TicketLeg(
                                icon: Icons.directions_bus,
                                color: AppTheme.transportBus,
                                title: 'KSRTC Express Bus',
                                subtitle: '09:35 Katpadi Bus Stand → 12:45 Majestic',
                                seatInfo: 'Seat 14 (Window)',
                              ),
                            ],
                    ),
                  ),

                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Divider(color: AppTheme.borderGlow, height: 1, indent: 16, endIndent: 16),
                  ),

                  // Total Paid
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total Paid', style: TextStyle(color: AppTheme.mutedText, fontSize: 14)),
                        Text('₹$cost', style: const TextStyle(color: AppTheme.softWhite, fontSize: 18, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Actions
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.share, size: 18, color: AppTheme.mutedTextDark),
                    label: const Text('Share Ticket', style: TextStyle(color: AppTheme.softWhite, fontWeight: FontWeight.bold)),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppTheme.borderGlow),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => LiveTrackingScreen(
                            from: from,
                            to: to,
                            selectedRoute: selectedRoute,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.location_on, size: 18),
                    label: const Text('Live Tracking', style: TextStyle(fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.accentGreen,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TicketLeg extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final String seatInfo;

  const _TicketLeg({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.seatInfo,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(8)),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(color: AppTheme.softWhite, fontSize: 13, fontWeight: FontWeight.bold)),
              const SizedBox(height: 2),
              Text(subtitle, style: const TextStyle(color: AppTheme.mutedTextDark, fontSize: 12)),
              const SizedBox(height: 4),
              Text(seatInfo, style: const TextStyle(color: AppTheme.accentGreen, fontSize: 12, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ],
    );
  }
}

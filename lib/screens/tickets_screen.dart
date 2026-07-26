import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class TicketsScreen extends StatefulWidget {
  final String? initialMode;
  const TicketsScreen({super.key, this.initialMode});

  @override
  State<TicketsScreen> createState() => _TicketsScreenState();
}

class _TicketsScreenState extends State<TicketsScreen> {
  String? _selectedCategory;

  @override
  void initState() {
    super.initState();
    if (widget.initialMode != null) {
      _selectedCategory = widget.initialMode;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_selectedCategory != null) {
      return _ProviderExplorer(
        mode: _selectedCategory!,
        onBack: widget.initialMode != null
            ? () => Navigator.pop(context)
            : () => setState(() => _selectedCategory = null),
      );
    }

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const SizedBox(height: 12),
            const Text('Booking Hub', style: TextStyle(color: AppTheme.softWhite, fontSize: 32, fontWeight: FontWeight.bold, letterSpacing: -0.5)),
            const SizedBox(height: 8),
            const Text('Where would you like to travel today?', style: TextStyle(color: AppTheme.mutedText, fontSize: 16)),
            const SizedBox(height: 30),
            Expanded(
              child: ListView(
                physics: const BouncingScrollPhysics(),
                children: [
                  _CategoryCard('Flight', 'Book Flight Tickets', Icons.flight, const Color(0xFF7B61FF), () => setState(() => _selectedCategory = 'Flight')),
                  _CategoryCard('Train', 'Book Train Tickets', Icons.directions_railway, AppTheme.accentGreen, () => setState(() => _selectedCategory = 'Train')),
                  _CategoryCard('Bus', 'Book Bus Tickets', Icons.directions_bus, AppTheme.secondaryCyan, () => setState(() => _selectedCategory = 'Bus')),
                  _CategoryCard('Cab', 'Book Cab/Ride', Icons.local_taxi, const Color(0xFFFFB800), () => setState(() => _selectedCategory = 'Cab')),
                ],
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final String mode, title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _CategoryCard(this.mode, this.title, this.icon, this.color, this.onTap);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppTheme.borderGlow),
          boxShadow: [
            BoxShadow(color: color.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, 10)),
          ],
        ),
        child: Row(children: [
          Container(
            width: 56, height: 56,
            decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(16)),
            child: Icon(icon, color: color, size: 30),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: const TextStyle(color: AppTheme.softWhite, fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Text('Compare and book $mode instantly', style: const TextStyle(color: AppTheme.mutedText, fontSize: 14)),
            ]),
          ),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: AppTheme.softWhite.withOpacity(0.05), shape: BoxShape.circle),
            child: const Icon(Icons.arrow_forward_ios, color: AppTheme.mutedText, size: 14),
          ),
        ]),
      ),
    );
  }
}

class _ProviderExplorer extends StatelessWidget {
  final String mode;
  final VoidCallback onBack;

  const _ProviderExplorer({required this.mode, required this.onBack});

  List<Map<String, dynamic>> _getProviders() {
    if (mode == 'Flight') return [
      {'name': 'MakeMyTrip', 'desc': 'Flight Booking Partner', 'color': AppTheme.errorColor, 'icon': Icons.flight_takeoff},
      {'name': 'Goibibo', 'desc': 'Travel Booking Platform', 'color': Color(0xFFFFB800), 'icon': Icons.airplane_ticket},
      {'name': 'Cleartrip', 'desc': 'Flight Tickets & Deals', 'color': Color(0xFF00D26A), 'icon': Icons.flight},
      {'name': 'Ixigo', 'desc': 'Flight Aggregator', 'color': AppTheme.secondaryCyan, 'icon': Icons.book_online},
      {'name': 'Skyscanner', 'desc': 'Global Flight Search', 'color': AppTheme.secondaryCyan, 'icon': Icons.public},
    ];
    if (mode == 'Cab') return [
      {'name': 'Ola', 'desc': 'Ride Booking Provider', 'color': const Color(0xFFD3E02A), 'icon': Icons.local_taxi},
      {'name': 'Uber', 'desc': 'Global Ride Platform', 'color': AppTheme.softWhite, 'icon': Icons.directions_car},
      {'name': 'Rapido', 'desc': 'Bike & Auto Rides', 'color': Color(0xFFFFB800), 'icon': Icons.two_wheeler},
      {'name': 'Namma Yatri', 'desc': 'Direct Driver Platform', 'color': Color(0xFFFFB800), 'icon': Icons.local_taxi},
    ];
    if (mode == 'Train' || mode == 'Metro') return [
      {'name': 'IRCTC', 'desc': 'Official Railway Booking', 'color': AppTheme.secondaryCyan, 'icon': Icons.train},
      {'name': 'RailYatri', 'desc': 'Train Tickets & PNR', 'color': AppTheme.errorColor, 'icon': Icons.directions_railway},
      {'name': 'ConfirmTkt', 'desc': 'Train Ticket Predictor', 'color': Color(0xFF00D26A), 'icon': Icons.confirmation_num},
      {'name': 'MakeMyTrip', 'desc': 'Train Booking Partner', 'color': AppTheme.errorColor, 'icon': Icons.train},
    ];
    return [
      {'name': 'RedBus', 'desc': 'Bus Ticket Platform', 'color': AppTheme.errorColor, 'icon': Icons.directions_bus},
      {'name': 'FlixBus', 'desc': 'Intercity Bus Service', 'color': Color(0xFF00D26A), 'icon': Icons.bus_alert},
      {'name': 'AbhiBus', 'desc': 'Bus Tickets & Deals', 'color': Color(0xFFFFB800), 'icon': Icons.directions_bus_filled},
      {'name': 'MakeMyTrip', 'desc': 'Bus Booking Partner', 'color': AppTheme.errorColor, 'icon': Icons.directions_bus},
    ];
  }

  @override
  Widget build(BuildContext context) {
    final providers = _getProviders();
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.background,
        elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: AppTheme.softWhite), onPressed: onBack),
        title: Text('$mode Ticket Booking', style: const TextStyle(color: AppTheme.softWhite, fontSize: 20, fontWeight: FontWeight.bold)),
      ),
      body: ListView.builder(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(24),
        itemCount: providers.length,
        itemBuilder: (ctx, i) {
          final p = providers[i];
          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppTheme.borderGlow),
            ),
            child: Row(children: [
              Container(
                width: 56, height: 56,
                decoration: BoxDecoration(color: p['color']?.withOpacity(0.15) ?? AppTheme.surface, borderRadius: BorderRadius.circular(16)),
                child: Icon(p['icon'], color: p['color'] ?? AppTheme.softWhite, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(p['name'], style: const TextStyle(color: AppTheme.softWhite, fontSize: 17, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Text(p['desc'] ?? '', style: const TextStyle(color: AppTheme.mutedText, fontSize: 13)),
                ]),
              ),
              ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Redirecting to ${p['name']}...')));
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.accentGreen,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  elevation: 0,
                ),
                child: const Text('Book Now', style: TextStyle(color: AppTheme.softWhite, fontSize: 14, fontWeight: FontWeight.bold)),
              ),
            ]),
          );
        },
      ),
    );
  }
}
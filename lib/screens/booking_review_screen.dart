import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme/app_theme.dart';
import 'ticket_screen.dart';

class BookingReviewScreen extends StatefulWidget {
  final dynamic selectedRoute;
  final String from;
  final String to;

  const BookingReviewScreen({super.key, required this.selectedRoute, required this.from, required this.to});

  @override
  State<BookingReviewScreen> createState() => _BookingReviewScreenState();
}

class _BookingReviewScreenState extends State<BookingReviewScreen> {
  final Map<int, String> _selectedSeats = {};

  // ── Booking App Configs ──────────────────────────────────────────────────────

  /// Returns the list of booking options for a given transport mode.
  /// Each option has: name, androidPackage, deepLink, webUrl, icon, color
  List<_BookingApp> _getBookingApps(String mode) {
    switch (mode) {
      case 'Train':
        return [
          _BookingApp(
            name: 'IRCTC Rail Connect',
            androidPackage: 'in.gov.irctc',
            deepLink: 'irctcconnect://',
            webUrl: 'https://www.irctc.co.in/nget/train-search',
            icon: Icons.train,
            color: AppTheme.transportTrain,
          ),
          _BookingApp(
            name: 'MakeMyTrip',
            androidPackage: 'com.makemytrip',
            deepLink: 'mmt://trains',
            webUrl: 'https://www.makemytrip.com/railways/',
            icon: Icons.train,
            color: const Color(0xFF1A73E8),
          ),
        ];
      case 'Bus':
        return [
          _BookingApp(
            name: 'RedBus',
            androidPackage: 'com.redbus.android',
            deepLink: 'redbus://',
            webUrl: 'https://www.redbus.in/',
            icon: Icons.directions_bus,
            color: AppTheme.transportBus,
          ),
          _BookingApp(
            name: 'KSRTC / State Bus',
            androidPackage: 'com.ksrtc.booking',
            deepLink: '',
            webUrl: 'https://www.redbus.in/bus-tickets/karnataka-to',
            icon: Icons.directions_bus,
            color: const Color(0xFF0BA870),
          ),
          _BookingApp(
            name: 'MakeMyTrip',
            androidPackage: 'com.makemytrip',
            deepLink: 'mmt://buses',
            webUrl: 'https://www.makemytrip.com/bus-tickets/',
            icon: Icons.directions_bus,
            color: const Color(0xFF1A73E8),
          ),
        ];
      case 'Cab':
        return [
          _BookingApp(
            name: 'Ola',
            androidPackage: 'in.juspay.olacabs',
            deepLink: 'olacabs://',
            webUrl: 'https://book.olacabs.com/',
            icon: Icons.local_taxi,
            color: const Color(0xFF1CA736),
          ),
          _BookingApp(
            name: 'Uber',
            androidPackage: 'com.ubercab',
            deepLink: 'uber://',
            webUrl: 'https://m.uber.com/ul/',
            icon: Icons.local_taxi,
            color: Colors.black,
          ),
          _BookingApp(
            name: 'Rapido',
            androidPackage: 'com.rapido.passenger',
            deepLink: 'rapido://',
            webUrl: 'https://rapido.bike/',
            icon: Icons.two_wheeler,
            color: const Color(0xFFFFD93D),
          ),
        ];
      case 'Flight':
        return [
          _BookingApp(
            name: 'IndiGo',
            androidPackage: 'com.indigo.traveller',
            deepLink: 'indigo6e://',
            webUrl: 'https://www.goindigo.in/',
            icon: Icons.flight,
            color: const Color(0xFF1C3FA6),
          ),
          _BookingApp(
            name: 'MakeMyTrip',
            androidPackage: 'com.makemytrip',
            deepLink: 'mmt://flights',
            webUrl: 'https://www.makemytrip.com/flights/',
            icon: Icons.flight,
            color: const Color(0xFF1A73E8),
          ),
          _BookingApp(
            name: 'Air India',
            androidPackage: 'com.airindia.airindia',
            deepLink: '',
            webUrl: 'https://www.airindia.com/',
            icon: Icons.flight,
            color: const Color(0xFFCC0000),
          ),
        ];
      case 'Metro':
        return [
          _BookingApp(
            name: 'Chennai Metro',
            androidPackage: 'com.cmrl.cmrl',
            deepLink: '',
            webUrl: 'https://chennaimetrorail.org/',
            icon: Icons.subway,
            color: AppTheme.transportMetro,
          ),
          _BookingApp(
            name: 'DMRC (Delhi Metro)',
            androidPackage: 'com.dmrc.dtc',
            deepLink: '',
            webUrl: 'https://www.delhimetrorail.com/',
            icon: Icons.subway,
            color: const Color(0xFF8B0000),
          ),
        ];
      default:
        return [];
    }
  }

  // ── Launch Logic ─────────────────────────────────────────────────────────────

  Future<void> _launchBooking(BuildContext context, _BookingApp app) async {
    // Try the app deep link first
    if (app.deepLink.isNotEmpty) {
      final deepUri = Uri.parse(app.deepLink);
      if (await canLaunchUrl(deepUri)) {
        await launchUrl(deepUri, mode: LaunchMode.externalApplication);
        return;
      }
    }

    // Try the Android package (Play Store install intent)
    final bool hasApp = app.androidPackage.isNotEmpty &&
        await canLaunchUrl(Uri.parse('market://details?id=${app.androidPackage}'));

    if (!hasApp && app.webUrl.isNotEmpty) {
      // App not installed — ask user: Install or open in Chrome
      if (!context.mounted) return;
      _showInstallOrWebDialog(context, app);
    } else if (!context.mounted) {
      return;
    } else {
      // Directly open web URL in Chrome/browser
      await _openInBrowser(app.webUrl);
    }
  }

  Future<void> _openInBrowser(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _openPlayStore(String packageId) async {
    final storeUri = Uri.parse('https://play.google.com/store/apps/details?id=$packageId');
    if (await canLaunchUrl(storeUri)) {
      await launchUrl(storeUri, mode: LaunchMode.externalApplication);
    }
  }

  void _showInstallOrWebDialog(BuildContext context, _BookingApp app) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: app.color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)),
            child: Icon(app.icon, color: app.color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(app.name, style: const TextStyle(color: AppTheme.softWhite, fontSize: 16, fontWeight: FontWeight.bold))),
        ]),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${app.name} is not installed on your device.',
              style: const TextStyle(color: AppTheme.mutedText, fontSize: 14, height: 1.4),
            ),
            const SizedBox(height: 8),
            const Text(
              'You can install the app or continue booking on the website.',
              style: TextStyle(color: AppTheme.mutedTextDark, fontSize: 13, height: 1.4),
            ),
          ],
        ),
        actions: [
          if (app.androidPackage.isNotEmpty)
            TextButton.icon(
              onPressed: () {
                Navigator.pop(context);
                _openPlayStore(app.androidPackage);
              },
              icon: const Icon(Icons.download_outlined, size: 18),
              label: const Text('Install App', style: TextStyle(fontWeight: FontWeight.bold)),
              style: TextButton.styleFrom(foregroundColor: AppTheme.accentGreen),
            ),
          if (app.webUrl.isNotEmpty)
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(context);
                _openInBrowser(app.webUrl);
              },
              icon: const Icon(Icons.open_in_browser, size: 18),
              label: const Text('Open Website', style: TextStyle(fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: app.color,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
        ],
      ),
    );
  }

  void _showBookingAppsSheet(BuildContext context, String mode) {
    final apps = _getBookingApps(mode);
    if (apps.isEmpty) return;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => Container(
        decoration: const BoxDecoration(
          color: AppTheme.background,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppTheme.borderGlow, borderRadius: BorderRadius.circular(2))),
            ),
            const SizedBox(height: 16),
            Text('Book $mode Ticket', style: const TextStyle(color: AppTheme.softWhite, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            const Text('Choose your preferred booking app', style: TextStyle(color: AppTheme.mutedText, fontSize: 13)),
            const SizedBox(height: 20),
            ...apps.map((app) => _AppTile(
              app: app,
              onTap: () {
                Navigator.pop(context);
                _launchBooking(context, app);
              },
            )),
          ],
        ),
      ),
    );
  }

  // ── Build ────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    List<dynamic> legs = widget.selectedRoute['legs'] ?? [];
    final totalCost = ((widget.selectedRoute['total_cost'] ?? widget.selectedRoute['cost'] ?? widget.selectedRoute['fare'] ?? 0) as num).toInt();

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.softWhite),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Review & Pay', style: TextStyle(color: AppTheme.softWhite, fontSize: 16, fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: legs.length,
              itemBuilder: (context, index) {
                final leg = legs[index];
                return _buildLegSection(context, leg, index);
              },
            ),
          ),
          // Master Pay All Footer
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: AppTheme.surface,
              boxShadow: [BoxShadow(color: Color(0x0A000000), blurRadius: 10, offset: Offset(0, -4))],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Total Fare', style: TextStyle(color: AppTheme.mutedText, fontSize: 13)),
                    Text('₹$totalCost', style: const TextStyle(color: AppTheme.softWhite, fontSize: 20, fontWeight: FontWeight.bold)),
                  ],
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => TicketScreen(from: widget.from, to: widget.to, cost: totalCost, selectedRoute: widget.selectedRoute)));
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.accentGreen,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 32),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text('Pay All ₹$totalCost', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegSection(BuildContext context, dynamic leg, int index) {
    String mode = leg['mode'] ?? 'Unknown';
    bool isBookable = mode == 'Train' || mode == 'Bus' || mode == 'Flight' || mode == 'Cab' || mode == 'Metro';
    String title = leg['operator'] ?? leg['detail'] ?? mode;

    String fromStation = leg['from_station'] ?? leg['detail']?.split(' to ').first.replaceAll('Flight from ', '').replaceAll('Cab from ', '').replaceAll('Walk from ', '').replaceAll('Walk ', '') ?? widget.from;
    String toStation = leg['to_station'] ?? leg['detail']?.split(' to ').last ?? widget.to;

    String depTime = leg['departure'] ?? leg['time'] ?? '--:--';
    String arrTime = leg['arrival'] ?? '--:--';
    String duration = leg['time'] ?? '${leg['duration_min'] ?? ''}m';
    int cost = ((leg['cost'] ?? leg['fare'] ?? 0) as num).toInt();

    IconData icon = Icons.directions_walk;
    Color color = AppTheme.mutedText;
    if (mode == 'Train') { icon = Icons.train; color = AppTheme.transportTrain; }
    else if (mode == 'Bus') { icon = Icons.directions_bus; color = AppTheme.transportBus; }
    else if (mode == 'Flight') { icon = Icons.flight; color = const Color(0xFF7B61FF); }
    else if (mode == 'Cab') { icon = Icons.local_taxi; color = const Color(0xFFFFB800); }
    else if (mode == 'Metro') { icon = Icons.subway; color = AppTheme.transportMetro; }

    final bookingApps = _getBookingApps(mode);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderGlow),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: color.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(8)),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(title, style: const TextStyle(color: AppTheme.softWhite, fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(depTime, style: const TextStyle(color: AppTheme.softWhite, fontSize: 14, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(fromStation, style: const TextStyle(color: AppTheme.mutedText, fontSize: 12), overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
              Column(
                children: [
                  Text(duration, style: const TextStyle(color: AppTheme.mutedTextDark, fontSize: 11)),
                  const SizedBox(height: 4),
                  const Icon(Icons.arrow_forward_outlined, color: AppTheme.mutedTextDark, size: 16),
                ],
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(arrTime, style: const TextStyle(color: AppTheme.softWhite, fontSize: 14, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(toStation, style: const TextStyle(color: AppTheme.mutedText, fontSize: 12), overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(color: AppTheme.borderGlow),
          const SizedBox(height: 12),

          if (isBookable && bookingApps.isNotEmpty) ...[
            const Text('Select Class / Seat', style: TextStyle(color: AppTheme.mutedText, fontSize: 12)),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildSeatSelector(index, 'Standard', color),
                  const SizedBox(width: 8),
                  _buildSeatSelector(index, 'Premium', color),
                  const SizedBox(width: 8),
                  _buildSeatSelector(index, 'First Class', color),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ] else if (!isBookable) ...[
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
              decoration: BoxDecoration(color: Colors.orange.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
              child: const Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.orange, size: 16),
                  SizedBox(width: 8),
                  Expanded(child: Text('Book on arrival. Fare is an estimate.', style: TextStyle(color: Colors.orange, fontSize: 12))),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Fare + Book Now row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Fare: ₹$cost', style: const TextStyle(color: AppTheme.softWhite, fontSize: 16, fontWeight: FontWeight.bold)),
              if (isBookable && bookingApps.isNotEmpty)
                _BookNowButton(
                  color: color,
                  icon: icon,
                  mode: mode,
                  apps: bookingApps,
                  onTap: () => _showBookingAppsSheet(context, mode),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSeatSelector(int legIndex, String className, Color color) {
    bool isSelected = _selectedSeats[legIndex] == className;
    if (_selectedSeats[legIndex] == null && className == 'Standard') {
      isSelected = true;
    }

    return GestureDetector(
      onTap: () => setState(() => _selectedSeats[legIndex] = className),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.2) : Colors.transparent,
          border: Border.all(color: isSelected ? color : AppTheme.borderGlow),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(className, style: TextStyle(
          color: isSelected ? color : AppTheme.mutedText,
          fontSize: 12,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        )),
      ),
    );
  }
}

// ── Book Now Button ───────────────────────────────────────────────────────────

class _BookNowButton extends StatefulWidget {
  final Color color;
  final IconData icon;
  final String mode;
  final List<_BookingApp> apps;
  final VoidCallback onTap;

  const _BookNowButton({required this.color, required this.icon, required this.mode, required this.apps, required this.onTap});

  @override
  State<_BookNowButton> createState() => _BookNowButtonState();
}

class _BookNowButtonState extends State<_BookNowButton> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 120));
    _scale = Tween<double>(begin: 1.0, end: 0.93).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _ctrl.forward(),
      onTapUp: (_) {
        _ctrl.reverse();
        widget.onTap();
      },
      onTapCancel: () => _ctrl.reverse(),
      child: ScaleTransition(
        scale: _scale,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: widget.color,
            borderRadius: BorderRadius.circular(10),
            boxShadow: [BoxShadow(color: widget.color.withValues(alpha: 0.3), blurRadius: 8, offset: const Offset(0, 3))],
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(widget.icon, color: Colors.white, size: 16),
            const SizedBox(width: 6),
            const Text('Book Now', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
            const SizedBox(width: 4),
            const Icon(Icons.open_in_new, color: Colors.white, size: 14),
          ]),
        ),
      ),
    );
  }
}

// ── App Tile in Bottom Sheet ──────────────────────────────────────────────────

class _AppTile extends StatelessWidget {
  final _BookingApp app;
  final VoidCallback onTap;
  const _AppTile({required this.app, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppTheme.borderGlow),
        ),
        child: Row(children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color: app.color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(app.icon, color: app.color, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(app.name, style: const TextStyle(color: AppTheme.softWhite, fontSize: 14, fontWeight: FontWeight.w600)),
            const SizedBox(height: 2),
            Text(app.deepLink.isNotEmpty ? 'Opens in app if installed' : 'Opens in browser', style: const TextStyle(color: AppTheme.mutedTextDark, fontSize: 11)),
          ])),
          Icon(Icons.arrow_forward_ios, color: AppTheme.mutedTextDark, size: 14),
        ]),
      ),
    );
  }
}

// ── Data Model ───────────────────────────────────────────────────────────────

class _BookingApp {
  final String name;
  final String androidPackage;
  final String deepLink;
  final String webUrl;
  final IconData icon;
  final Color color;

  const _BookingApp({
    required this.name,
    required this.androidPackage,
    required this.deepLink,
    required this.webUrl,
    required this.icon,
    required this.color,
  });
}

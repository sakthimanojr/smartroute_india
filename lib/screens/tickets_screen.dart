import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/api_service.dart';

class TicketsScreen extends StatefulWidget {
  final String? initialMode;
  const TicketsScreen({super.key, this.initialMode});

  @override
  State<TicketsScreen> createState() => _TicketsScreenState();
}

class _TicketsScreenState extends State<TicketsScreen> {
  String? _selectedCategory;
  int _activeTabIndex = 0; // 0: Wallet, 1: Booking Hub
  List<dynamic> _bookings = [];
  bool _loadingBookings = true;
  String? _bookingsError;

  @override
  void initState() {
    super.initState();
    if (widget.initialMode != null) {
      _selectedCategory = widget.initialMode;
      _activeTabIndex = 1; // Open Booking Hub if navigated to a mode
    }
    _loadBookings();
  }

  Future<void> _loadBookings() async {
    setState(() {
      _loadingBookings = true;
      _bookingsError = null;
    });
    try {
      final list = await ApiService.getBookings();
      setState(() {
        _bookings = list;
        _loadingBookings = false;
      });
    } catch (e) {
      setState(() {
        _bookingsError = e.toString().replaceAll('Exception: ', '');
        _loadingBookings = false;
      });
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Ticket Pass Wallet',
                    style: TextStyle(
                      color: AppTheme.softWhite,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Access your bookings, boarding passes, and connections',
                    style: TextStyle(color: AppTheme.mutedText, fontSize: 13),
                  ),
                  const SizedBox(height: 16),
                  // Segmented control tab bar
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AppTheme.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.borderGlow),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              setState(() => _activeTabIndex = 0);
                              _loadBookings();
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: _activeTabIndex == 0 ? AppTheme.accentGreen : Colors.transparent,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'Active Wallet',
                                style: TextStyle(
                                  color: _activeTabIndex == 0 ? Colors.white : AppTheme.mutedText,
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _activeTabIndex = 1),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: _activeTabIndex == 1 ? AppTheme.accentGreen : Colors.transparent,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'Book Tickets',
                                style: TextStyle(
                                  color: _activeTabIndex == 1 ? Colors.white : AppTheme.mutedText,
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: IndexedStack(
                index: _activeTabIndex,
                children: [
                  // Tab 0: Active Wallet
                  _buildWalletView(),
                  // Tab 1: Book Tickets
                  _buildBookingHubView(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWalletView() {
    if (_loadingBookings) {
      return const Center(child: CircularProgressIndicator(color: AppTheme.accentGreen));
    }
    if (_bookingsError != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: AppTheme.mutedTextDark, size: 48),
            const SizedBox(height: 12),
            Text(_bookingsError!, style: const TextStyle(color: AppTheme.mutedText)),
            TextButton(onPressed: _loadBookings, child: const Text('Try again', style: TextStyle(color: AppTheme.accentGreen))),
          ],
        ),
      );
    }
    if (_bookings.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.wallet, color: AppTheme.borderGlow, size: 56),
            const SizedBox(height: 14),
            const Text('No bookings found in wallet', style: TextStyle(color: AppTheme.mutedText, fontSize: 16)),
            const SizedBox(height: 6),
            const Text('Book a multimodal route to see it here', style: TextStyle(color: AppTheme.mutedTextDark, fontSize: 13)),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => setState(() => _activeTabIndex = 1),
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accentGreen, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
              child: const Text('Book Now', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadBookings,
      color: AppTheme.accentGreen,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        itemCount: _bookings.length,
        itemBuilder: (ctx, i) => _buildWalletCard(_bookings[i]),
      ),
    );
  }

  Widget _buildWalletCard(dynamic booking) {
    final mode = booking['mode'] ?? 'Unknown';
    final operator = booking['operator_name'] ?? mode;
    final from = booking['from_name'] ?? 'Source';
    final to = booking['to_name'] ?? 'Destination';
    final dep = booking['departure_at'] ?? '';
    final arr = booking['arrival_at'] ?? '';
    final ref = booking['booking_ref'] ?? 'N/A';
    final fare = booking['fare'] ?? 0;
    final coach = booking['coach'] ?? 'SL';
    final seat = booking['seat_no'] ?? '';
    final status = booking['status'] ?? 'confirmed';
    final checkinStatus = booking['checkin_status'] ?? 'Pending';

    Color color = AppTheme.mutedText;
    IconData icon = Icons.airplane_ticket_outlined;

    if (mode == 'Flight') {
      color = const Color(0xFF7B61FF);
      icon = Icons.flight;
    } else if (mode == 'Train') {
      color = AppTheme.transportTrain;
      icon = Icons.train;
    } else if (mode == 'Bus') {
      color = AppTheme.transportBus;
      icon = Icons.directions_bus;
    } else if (mode == 'Cab') {
      color = const Color(0xFFFFB800);
      icon = Icons.local_taxi;
    } else if (mode == 'Metro') {
      color = AppTheme.transportMetro;
      icon = Icons.subway;
    }

    bool isRescheduled = status.toString().toLowerCase() == 'rescheduled';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isRescheduled ? Colors.greenAccent.withOpacity(0.3) : AppTheme.borderGlow),
        boxShadow: const [BoxShadow(color: Color(0x05000000), blurRadius: 10, offset: Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Card Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: isRescheduled ? Colors.greenAccent.withOpacity(0.06) : color.withOpacity(0.08),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(icon, color: isRescheduled ? Colors.greenAccent : color, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      mode.toUpperCase(),
                      style: TextStyle(
                        color: isRescheduled ? Colors.greenAccent : color,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: isRescheduled ? Colors.greenAccent : AppTheme.accentGreen,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    isRescheduled ? 'SHIELD RESCHEDULED' : 'CONFIRMED',
                    style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
          // Body content
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      operator,
                      style: const TextStyle(color: AppTheme.softWhite, fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      '₹$fare',
                      style: const TextStyle(color: AppTheme.softWhite, fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(from, style: const TextStyle(color: AppTheme.softWhite, fontSize: 14, fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis),
                          const SizedBox(height: 2),
                          Text(dep, style: const TextStyle(color: AppTheme.mutedText, fontSize: 12)),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Icon(Icons.arrow_forward_outlined, color: AppTheme.mutedTextDark, size: 16),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(to, style: const TextStyle(color: AppTheme.softWhite, fontSize: 14, fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis, textAlign: TextAlign.end),
                          const SizedBox(height: 2),
                          Text(arr, style: const TextStyle(color: AppTheme.mutedText, fontSize: 12), textAlign: TextAlign.end),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Divider(color: AppTheme.borderGlow, height: 1),
                const SizedBox(height: 12),
                // Metadata and buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('BOOKING REF', style: TextStyle(color: AppTheme.mutedTextDark, fontSize: 9)),
                        const SizedBox(height: 2),
                        Text(ref, style: const TextStyle(color: AppTheme.softWhite, fontSize: 12, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    if (mode == 'Train') ...[
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('COACH / SEAT', style: TextStyle(color: AppTheme.mutedTextDark, fontSize: 9)),
                          const SizedBox(height: 2),
                          Text('$coach / ${seat.isNotEmpty ? seat : "Allocated on Charting"}', style: const TextStyle(color: AppTheme.softWhite, fontSize: 12, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ] else if (mode == 'Flight') ...[
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('CHECK-IN STATUS', style: TextStyle(color: AppTheme.mutedTextDark, fontSize: 9)),
                          const SizedBox(height: 2),
                          Text(
                            checkinStatus,
                            style: TextStyle(
                              color: checkinStatus == 'Checked In' ? AppTheme.accentGreen : Colors.orange,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ] else if (mode == 'Cab' && isRescheduled) ...[
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('SHIELD STATUS', style: TextStyle(color: AppTheme.mutedTextDark, fontSize: 9)),
                          const SizedBox(height: 2),
                          const Text('Protected (₹0 Fee)', style: TextStyle(color: Colors.greenAccent, fontSize: 12, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ],
                  ],
                ),
                if (mode == 'Flight') ...[
                  const SizedBox(height: 16),
                  if (checkinStatus == 'Pending')
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => _showCheckinSheet(context, booking['id'].toString(), ref),
                        icon: const Icon(Icons.qr_code_scanner, size: 16),
                        label: const Text('⚡ Automated Web Check-In (Open)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    )
                  else
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => _showBoardingPass(context, booking),
                        icon: const Icon(Icons.airplane_ticket_outlined, size: 16, color: AppTheme.accentGreen),
                        label: const Text('View Boarding Pass Wallet', style: TextStyle(color: AppTheme.accentGreen, fontWeight: FontWeight.bold, fontSize: 12)),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppTheme.accentGreen),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Automated Web Check-In bottom sheet
  void _showCheckinSheet(BuildContext context, String bookingId, String ref) {
    String seatPreference = 'Window';
    bool checkingIn = false;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setStateSheet) => Container(
          decoration: const BoxDecoration(
            color: AppTheme.background,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppTheme.borderGlow, borderRadius: BorderRadius.circular(2))),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: Colors.orange.withOpacity(0.12), borderRadius: BorderRadius.circular(8)),
                    child: const Icon(Icons.qr_code_scanner, color: Colors.orange, size: 20),
                  ),
                  const SizedBox(width: 12),
                  const Text('Automated Web Check-In', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Flight booking $ref is eligible for check-in. Choose your seating preference. The SmartRoute agent will automatically secure your seat and generate your boarding pass.',
                style: const TextStyle(color: AppTheme.mutedText, fontSize: 12, height: 1.4),
              ),
              const SizedBox(height: 24),
              const Text('SEATING PREFERENCE', style: TextStyle(color: AppTheme.mutedTextDark, fontSize: 10, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Row(
                children: [
                  _buildPrefChip('Window', seatPreference, (v) => setStateSheet(() => seatPreference = v)),
                  const SizedBox(width: 10),
                  _buildPrefChip('Aisle', seatPreference, (v) => setStateSheet(() => seatPreference = v)),
                  const SizedBox(width: 10),
                  _buildPrefChip('Middle', seatPreference, (v) => setStateSheet(() => seatPreference = v)),
                ],
              ),
              const SizedBox(height: 30),
              if (checkingIn) ...[
                const Center(
                  child: Column(
                    children: [
                      CircularProgressIndicator(color: AppTheme.accentGreen),
                      SizedBox(height: 16),
                      Text('Submitting seating rules to airline servers...', style: TextStyle(color: AppTheme.softWhite, fontSize: 13)),
                    ],
                  ),
                ),
              ] else ...[
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      setStateSheet(() => checkingIn = true);
                      try {
                        await ApiService.checkinBooking(bookingId, seatPreference);
                        Navigator.pop(ctx);
                        _loadBookings();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Web check-in complete! Boarding pass generated.'), backgroundColor: AppTheme.accentGreen),
                          );
                        }
                      } catch (e) {
                        setStateSheet(() => checkingIn = false);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Check-in failed: $e'), backgroundColor: AppTheme.errorColor),
                          );
                        }
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.accentGreen,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Confirm & Auto-Checkin', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPrefChip(String label, String selected, ValueChanged<String> onTap) {
    final isSelected = selected == label;
    return Expanded(
      child: GestureDetector(
        onTap: () => onTap(label),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? AppTheme.accentGreen.withOpacity(0.12) : AppTheme.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: isSelected ? AppTheme.accentGreen : AppTheme.borderGlow),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? AppTheme.accentGreen : AppTheme.softWhite,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }

  // Interactive Boarding Pass Wallet
  void _showBoardingPass(BuildContext context, dynamic booking) {
    final operator = booking['operator_name'] ?? 'IndiGo';
    final from = booking['from_name'] ?? 'MAA';
    final to = booking['to_name'] ?? 'DEL';
    final dep = booking['departure_at'] ?? '06:00';
    final seat = booking['seat_no'] ?? '14A';
    final ref = booking['booking_ref'] ?? 'SR25A387C9';
    final gate = '15';

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.transparent,
        contentPadding: EdgeInsets.zero,
        insetPadding: const EdgeInsets.all(20),
        content: Container(
          width: double.maxFinite,
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppTheme.borderGlow),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Boarding pass header
              Container(
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(
                  color: Color(0xFF1E1E2C),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.flight_takeoff, color: Colors.blueAccent, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          operator,
                          style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const Text('BOARDING PASS', style: TextStyle(color: AppTheme.mutedTextDark, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 0.8)),
                  ],
                ),
              ),
              // Body Details
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('PASSENGER NAME', style: TextStyle(color: AppTheme.mutedTextDark, fontSize: 9)),
                              const SizedBox(height: 4),
                              const Text('Traveller', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Text('CLASS', style: TextStyle(color: AppTheme.mutedTextDark, fontSize: 9)),
                            const SizedBox(height: 4),
                            const Text('ECONOMY', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('FROM', style: TextStyle(color: AppTheme.mutedTextDark, fontSize: 9)),
                            const SizedBox(height: 4),
                            Text(from.length > 20 ? from.substring(0, 15) + '...' : from, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        const Icon(Icons.swap_horiz, color: AppTheme.mutedTextDark),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Text('TO', style: TextStyle(color: AppTheme.mutedTextDark, fontSize: 9)),
                            const SizedBox(height: 4),
                            Text(to.length > 20 ? to.substring(0, 15) + '...' : to, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _passMeta('GATE', gate),
                        _passMeta('SEAT', seat),
                        _passMeta('DEPARTURE', dep),
                        _passMeta('PNR', ref),
                      ],
                    ),
                    const SizedBox(height: 24),
                    const Divider(color: AppTheme.borderGlow),
                    const SizedBox(height: 16),
                    // Simulated QR Code
                    Center(
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                        child: Image.network(
                          'https://api.qrserver.com/v1/create-qr-code/?size=150x150&data=$ref-SEAT-$seat-GATE-$gate',
                          width: 140,
                          height: 140,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => Container(
                            width: 140,
                            height: 140,
                            color: Colors.grey[200],
                            child: const Icon(Icons.qr_code, color: Colors.black, size: 80),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text('Scan this code at airport security & gate boarding', style: TextStyle(color: AppTheme.mutedText, fontSize: 10)),
                  ],
                ),
              ),
              const Divider(color: AppTheme.borderGlow, height: 1),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('Close', style: TextStyle(color: AppTheme.softWhite, fontWeight: FontWeight.bold)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Downloading boarding pass PDF offline...'), backgroundColor: AppTheme.accentGreen),
                          );
                        },
                        icon: const Icon(Icons.download_outlined, size: 18),
                        label: const Text('Save Offline PDF', style: TextStyle(fontWeight: FontWeight.bold)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.accentGreen,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _passMeta(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: AppTheme.mutedTextDark, fontSize: 9)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildBookingHubView() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SizedBox(height: 10),
        const Text('Explore Direct Bookings', style: TextStyle(color: AppTheme.softWhite, fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        const Text('Direct routing filters & external booking providers', style: TextStyle(color: AppTheme.mutedText, fontSize: 13)),
        const SizedBox(height: 20),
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
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppTheme.borderGlow),
          boxShadow: [
            BoxShadow(color: color.withOpacity(0.02), blurRadius: 15, offset: const Offset(0, 8)),
          ],
        ),
        child: Row(children: [
          Container(
            width: 48, height: 48,
            decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: const TextStyle(color: AppTheme.softWhite, fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text('Compare and book $mode instantly', style: const TextStyle(color: AppTheme.mutedText, fontSize: 12)),
            ]),
          ),
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(color: AppTheme.softWhite.withOpacity(0.04), shape: BoxShape.circle),
            child: const Icon(Icons.arrow_forward_ios, color: AppTheme.mutedText, size: 12),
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
      {'name': 'Goibibo', 'desc': 'Travel Booking Platform', 'color': const Color(0xFFFFB800), 'icon': Icons.airplane_ticket},
      {'name': 'Cleartrip', 'desc': 'Flight Tickets & Deals', 'color': const Color(0xFF00D26A), 'icon': Icons.flight},
      {'name': 'Ixigo', 'desc': 'Flight Aggregator', 'color': AppTheme.secondaryCyan, 'icon': Icons.book_online},
      {'name': 'Skyscanner', 'desc': 'Global Flight Search', 'color': AppTheme.secondaryCyan, 'icon': Icons.public},
    ];
    if (mode == 'Cab') return [
      {'name': 'Ola', 'desc': 'Ride Booking Provider', 'color': const Color(0xFFD3E02A), 'icon': Icons.local_taxi},
      {'name': 'Uber', 'desc': 'Global Ride Platform', 'color': AppTheme.softWhite, 'icon': Icons.directions_car},
      {'name': 'Rapido', 'desc': 'Bike & Auto Rides', 'color': const Color(0xFFFFB800), 'icon': Icons.two_wheeler},
      {'name': 'Namma Yatri', 'desc': 'Direct Driver Platform', 'color': const Color(0xFFFFB800), 'icon': Icons.local_taxi},
    ];
    if (mode == 'Train' || mode == 'Metro') return [
      {'name': 'IRCTC', 'desc': 'Official Railway Booking', 'color': AppTheme.secondaryCyan, 'icon': Icons.train},
      {'name': 'RailYatri', 'desc': 'Train Tickets & PNR', 'color': AppTheme.errorColor, 'icon': Icons.directions_railway},
      {'name': 'ConfirmTkt', 'desc': 'Train Ticket Predictor', 'color': const Color(0xFF00D26A), 'icon': Icons.confirmation_num},
      {'name': 'MakeMyTrip', 'desc': 'Train Booking Partner', 'color': AppTheme.errorColor, 'icon': Icons.train},
    ];
    return [
      {'name': 'RedBus', 'desc': 'Bus Ticket Platform', 'color': AppTheme.errorColor, 'icon': Icons.directions_bus},
      {'name': 'FlixBus', 'desc': 'Intercity Bus Service', 'color': const Color(0xFF00D26A), 'icon': Icons.bus_alert},
      {'name': 'AbhiBus', 'desc': 'Bus Tickets & Deals', 'color': const Color(0xFFFFB800), 'icon': Icons.directions_bus_filled},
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
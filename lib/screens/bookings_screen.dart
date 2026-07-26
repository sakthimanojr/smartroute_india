import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/api_service.dart';

class BookingsScreen extends StatefulWidget {
  const BookingsScreen({super.key});

  @override
  State<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends State<BookingsScreen> {
  List<dynamic> _bookings = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final data = await ApiService.getBookings();
      setState(() {
        _bookings = data;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString().replaceAll('Exception: ', '');
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.background,
        leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppTheme.softWhite),
            onPressed: () => Navigator.pop(context)),
        title: const Text('My bookings',
            style: TextStyle(
                color: AppTheme.softWhite,
                fontSize: 18,
                fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppTheme.mutedText),
            onPressed: () {
              setState(() => _loading = true);
              _load();
            },
          ),
        ],
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppTheme.accentGreen))
          : _error != null
              ? _ErrorView(
                  message: _error!,
                  onRetry: () {
                    setState(() {
                      _loading = true;
                      _error = null;
                    });
                    _load();
                  })
              : _bookings.isEmpty
                  ? _EmptyView()
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _bookings.length,
                      itemBuilder: (ctx, i) =>
                          _BookingCard(booking: _bookings[i]),
                    ),
    );
  }
}

class _BookingCard extends StatelessWidget {
  final dynamic booking;
  const _BookingCard({required this.booking});

  Color _modeColor(String? mode) {
    switch ((mode ?? '').toLowerCase()) {
      case 'train':
        return const Color(0xFF7B61FF);
      case 'flight':
        return AppTheme.accentGreen;
      case 'bus':
        return const Color(0xFFFFB800);
      case 'metro':
        return AppTheme.accentGreen;
      default:
        return AppTheme.secondaryCyan;
    }
  }

  IconData _modeIcon(String? mode) {
    switch ((mode ?? '').toLowerCase()) {
      case 'train':
        return Icons.directions_railway;
      case 'flight':
        return Icons.flight;
      case 'bus':
        return Icons.directions_bus;
      case 'metro':
        return Icons.train;
      default:
        return Icons.local_taxi;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _modeColor(booking['mode']);
    final status = booking['status'] ?? 'confirmed';
    final isActive = status == 'confirmed';

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
            color:
                isActive ? color.withValues(alpha: 0.4) : AppTheme.borderGlow),
      ),
      child: Column(children: [
        // Header
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
          child: Row(children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10)),
              child: Icon(_modeIcon(booking['mode']), color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(booking['operator_name'] ?? booking['mode'] ?? 'Booking',
                      style: const TextStyle(
                          color: AppTheme.softWhite,
                          fontSize: 14,
                          fontWeight: FontWeight.w600)),
                  Text('Ref: ${booking['booking_ref'] ?? 'N/A'}',
                      style: const TextStyle(
                          color: AppTheme.mutedTextDark, fontSize: 11)),
                ])),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: isActive
                    ? AppTheme.accentGreen.withValues(alpha: 0.15)
                    : AppTheme.surface,
                borderRadius: BorderRadius.circular(50),
              ),
              child: Text(
                status.toUpperCase(),
                style: TextStyle(
                  color:
                      isActive ? AppTheme.accentGreen : AppTheme.mutedTextDark,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ]),
        ),

        // Route
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
          child: Row(children: [
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(booking['from_name'] ?? 'From',
                      style: const TextStyle(
                          color: AppTheme.softWhite,
                          fontSize: 15,
                          fontWeight: FontWeight.bold),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                  if (booking['departure_at'] != null)
                    Text(booking['departure_at'].toString().substring(0, 16),
                        style: const TextStyle(
                            color: AppTheme.mutedText, fontSize: 11)),
                ])),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Icon(Icons.arrow_forward, color: color, size: 18),
            ),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                  Text(booking['to_name'] ?? 'To',
                      style: const TextStyle(
                          color: AppTheme.softWhite,
                          fontSize: 15,
                          fontWeight: FontWeight.bold),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.end),
                  if (booking['arrival_at'] != null)
                    Text(booking['arrival_at'].toString().substring(0, 16),
                        style: const TextStyle(
                            color: AppTheme.mutedText, fontSize: 11)),
                ])),
          ]),
        ),

        // Footer
        Container(
          decoration: const BoxDecoration(
            border:
                Border(top: BorderSide(color: AppTheme.borderGlow, width: 0.5)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child:
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            _meta('Fare', '₹${booking['fare'] ?? 0}'),
            _meta('Class',
                booking['coach'] ?? booking['class_type'] ?? 'General'),
            _meta('Mode', booking['mode'] ?? 'N/A'),
          ]),
        ),
      ]),
    );
  }

  Widget _meta(String label, String val) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label,
            style: const TextStyle(
                color: AppTheme.mutedTextDark,
                fontSize: 10,
                letterSpacing: 0.5)),
        const SizedBox(height: 2),
        Text(val,
            style: const TextStyle(
                color: AppTheme.softWhite,
                fontSize: 13,
                fontWeight: FontWeight.w500)),
      ]);
}

class _EmptyView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.confirmation_num_outlined,
            color: AppTheme.borderGlow, size: 56),
        SizedBox(height: 14),
        Text('No bookings yet',
            style: TextStyle(color: AppTheme.mutedTextDark, fontSize: 16)),
        SizedBox(height: 6),
        Text('Book a journey from the Plan tab',
            style: TextStyle(color: Color(0x3DFFFFFF), fontSize: 13)),
      ]),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.error_outline, color: Color(0x3DFFFFFF), size: 48),
        const SizedBox(height: 12),
        Text(message,
            style: const TextStyle(color: AppTheme.mutedText, fontSize: 13),
            textAlign: TextAlign.center),
        const SizedBox(height: 16),
        TextButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh, color: AppTheme.accentGreen),
          label: const Text('Try again',
              style: TextStyle(color: AppTheme.accentGreen)),
        ),
      ]),
    );
  }
}

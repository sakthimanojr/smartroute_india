import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'ticket_screen.dart';
import '../services/api_service.dart';

class ReviewPayScreen extends StatefulWidget {
  final int cost;
  final String from;
  final String to;
  final dynamic selectedRoute;
  final int passengers;
  final List<String> passengerNames;
  final Map<int, Set<String>> selectedSeatsPerLeg;

  const ReviewPayScreen({
    super.key, 
    required this.cost, 
    required this.from, 
    required this.to,
    this.selectedRoute,
    this.passengers = 1,
    this.passengerNames = const [],
    this.selectedSeatsPerLeg = const {},
  });

  @override
  State<ReviewPayScreen> createState() => _ReviewPayScreenState();
}

class _ReviewPayScreenState extends State<ReviewPayScreen> {
  String _paymentMethod = 'UPI';
  bool _isProcessing = false;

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
    final List<dynamic> legs = widget.selectedRoute != null ? (widget.selectedRoute['legs'] ?? []) : [];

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
      body: _isProcessing
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(color: AppTheme.accentGreen),
                  const SizedBox(height: 16),
                  const Text(
                    'Processing payment & securing bookings...', 
                    style: TextStyle(color: AppTheme.softWhite, fontSize: 14, fontWeight: FontWeight.w500)
                  ),
                ],
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Journey Summary
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppTheme.surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppTheme.borderGlow),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('${widget.from} → ${widget.to}', style: const TextStyle(color: AppTheme.softWhite, fontSize: 16, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 4),
                              Text(
                                '25 May 2026 - ${widget.passengers} Passenger${widget.passengers > 1 ? "s" : ""}', 
                                style: const TextStyle(color: AppTheme.mutedText, fontSize: 12)
                              ),
                              const SizedBox(height: 16),
                              
                              // Dynamic timeline
                              if (legs.isNotEmpty)
                                Row(
                                  children: [
                                    for (int index = 0; index < legs.length; index++) ...[
                                      Icon(_getModeIcon(legs[index]['mode'] ?? ''), color: _getModeColor(legs[index]['mode'] ?? ''), size: 16),
                                      if (index < legs.length - 1)
                                        Expanded(
                                          child: Container(
                                            height: 1,
                                            color: AppTheme.borderGlow,
                                            margin: const EdgeInsets.symmetric(horizontal: 6),
                                          ),
                                        ),
                                    ],
                                  ],
                                ),
                              const SizedBox(height: 8),
                              if (legs.isNotEmpty)
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(legs.first['from'] ?? legs.first['from_station'] ?? widget.from, style: const TextStyle(color: AppTheme.mutedTextDark, fontSize: 10)),
                                    Text(legs.last['to'] ?? legs.last['to_station'] ?? widget.to, style: const TextStyle(color: AppTheme.mutedTextDark, fontSize: 10)),
                                  ],
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        
                        // Fare Details
                        const Text('Fare Details', style: TextStyle(color: AppTheme.softWhite, fontSize: 16, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppTheme.surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppTheme.borderGlow),
                          ),
                          child: Column(
                            children: [
                              if (legs.isNotEmpty)
                                ...legs.map((leg) {
                                  final mode = leg['mode'] ?? 'Unknown';
                                  final label = leg['operator'] ?? leg['detail'] ?? mode;
                                  final fare = ((leg['cost'] ?? leg['fare'] ?? 0) as num).toInt();
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 8.0),
                                    child: _FareRow(label, '₹$fare'),
                                  );
                                }).toList(),
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 12),
                                child: Divider(color: AppTheme.borderGlow, height: 1),
                              ),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text('Total Amount', style: TextStyle(color: AppTheme.softWhite, fontSize: 14, fontWeight: FontWeight.bold)),
                                  Text('₹${widget.cost}', style: const TextStyle(color: AppTheme.accentGreen, fontSize: 16, fontWeight: FontWeight.bold)),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        
                        // Payment Method
                        const Text('Choose Payment Method', style: TextStyle(color: AppTheme.softWhite, fontSize: 16, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 12),
                        Container(
                          decoration: BoxDecoration(
                            color: AppTheme.surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppTheme.borderGlow),
                          ),
                          child: Column(
                            children: [
                              _PaymentOption(
                                title: 'UPI (GPay / PhonePe)',
                                icon: Icons.qr_code_scanner,
                                isSelected: _paymentMethod == 'UPI',
                                onTap: () => setState(() => _paymentMethod = 'UPI'),
                              ),
                              const Divider(color: AppTheme.borderGlow, height: 1),
                              _PaymentOption(
                                title: 'Credit/Debit Card',
                                icon: Icons.credit_card,
                                isSelected: _paymentMethod == 'Card',
                                onTap: () => setState(() => _paymentMethod = 'Card'),
                              ),
                              const Divider(color: AppTheme.borderGlow, height: 1),
                              _PaymentOption(
                                title: 'Net Banking',
                                icon: Icons.account_balance,
                                isSelected: _paymentMethod == 'NetBanking',
                                onTap: () => setState(() => _paymentMethod = 'NetBanking'),
                              ),
                              const Divider(color: AppTheme.borderGlow, height: 1),
                              _PaymentOption(
                                title: 'Wallets',
                                icon: Icons.account_balance_wallet,
                                isSelected: _paymentMethod == 'Wallets',
                                onTap: () => setState(() => _paymentMethod = 'Wallets'),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
                
                // Footer
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    color: AppTheme.surface,
                    boxShadow: [BoxShadow(color: Color(0x0A000000), blurRadius: 10, offset: Offset(0, -4))],
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () async {
                        setState(() => _isProcessing = true);
                        try {
                          if (widget.selectedRoute != null && widget.selectedRoute['legs'] != null) {
                            final legs = widget.selectedRoute['legs'] as List;
                            for (int i = 0; i < legs.length; i++) {
                              final leg = legs[i];
                              String mode = leg['mode'] ?? 'Unknown';
                              if (mode == 'Train' || mode == 'Bus' || mode == 'Flight' || mode == 'Cab' || mode == 'Metro') {
                                final seats = widget.selectedSeatsPerLeg[i];
                                final seatNo = seats != null && seats.isNotEmpty ? seats.join(', ') : null;
                                await ApiService.createBooking({
                                  'from_name': leg['from'] ?? leg['detail']?.split(' to ').first ?? widget.from,
                                  'to_name': leg['to'] ?? leg['detail']?.split(' to ').last ?? widget.to,
                                  'mode': mode,
                                  'operator_name': leg['operator'] ?? leg['detail'] ?? mode,
                                  'fare': ((leg['cost'] ?? leg['fare'] ?? 0) as num).toInt(),
                                  'departure_at': leg['departure'] ?? '00:00',
                                  'arrival_at': leg['arrival'] ?? '00:00',
                                  'train_no': leg['number']?.toString(),
                                  'class': leg['class']?.toString() ?? 'SL',
                                  'seat_no': seatNo,
                                });
                              }
                            }
                          }
                        } catch (e) {
                          debugPrint('Error creating bookings: $e');
                        }

                        if (mounted) {
                          setState(() => _isProcessing = false);
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) => TicketScreen(
                                from: widget.from,
                                to: widget.to,
                                cost: widget.cost,
                                selectedRoute: widget.selectedRoute,
                                passengers: widget.passengers,
                                passengerNames: widget.passengerNames,
                                selectedSeatsPerLeg: widget.selectedSeatsPerLeg,
                              ),
                            ),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.accentGreen,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text('Pay ₹${widget.cost}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _FareRow(String label, String amount) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: AppTheme.mutedText, fontSize: 13)),
        Text(amount, style: const TextStyle(color: AppTheme.softWhite, fontSize: 13, fontWeight: FontWeight.w500)),
      ],
    );
  }
}

class _PaymentOption extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _PaymentOption({
    required this.title, 
    required this.icon, 
    required this.isSelected, 
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(icon, color: AppTheme.mutedText, size: 24),
            const SizedBox(width: 16),
            Expanded(child: Text(title, style: const TextStyle(color: AppTheme.softWhite, fontSize: 14, fontWeight: FontWeight.w500))),
            Icon(
              isSelected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
              color: isSelected ? AppTheme.accentGreen : AppTheme.borderGlow,
            ),
          ],
        ),
      ),
    );
  }
}

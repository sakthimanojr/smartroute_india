import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'ticket_screen.dart';

class ReviewPayScreen extends StatefulWidget {
  final int cost;
  final String from;
  final String to;

  const ReviewPayScreen({super.key, required this.cost, required this.from, required this.to});

  @override
  State<ReviewPayScreen> createState() => _ReviewPayScreenState();
}

class _ReviewPayScreenState extends State<ReviewPayScreen> {
  String _paymentMethod = 'UPI';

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
        title: const Text('Review & Pay', style: TextStyle(color: AppTheme.softWhite, fontSize: 16, fontWeight: FontWeight.bold)),
      ),
      body: Column(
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
                        const Text('25 May 2026 - 1 Passenger', style: TextStyle(color: AppTheme.mutedText, fontSize: 12)),
                        const SizedBox(height: 16),
                        
                        // Mini timeline
                        Row(
                          children: [
                            const Text('06:30', style: TextStyle(color: AppTheme.softWhite, fontSize: 12, fontWeight: FontWeight.bold)),
                            const SizedBox(width: 8),
                            const Icon(Icons.train, color: AppTheme.transportTrain, size: 16),
                            Expanded(child: Container(height: 1, color: AppTheme.borderGlow, margin: const EdgeInsets.symmetric(horizontal: 8))),
                            const Text('09:10', style: TextStyle(color: AppTheme.mutedTextDark, fontSize: 12)),
                            Expanded(child: Container(height: 1, color: AppTheme.borderGlow, margin: const EdgeInsets.symmetric(horizontal: 8))),
                            const Icon(Icons.directions_bus, color: AppTheme.transportBus, size: 16),
                            const SizedBox(width: 8),
                            const Text('13:15', style: TextStyle(color: AppTheme.softWhite, fontSize: 12, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        const SizedBox(height: 4),
                        const Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Chennai Central', style: TextStyle(color: AppTheme.mutedTextDark, fontSize: 11)),
                            Text('Katpadi Jn', style: TextStyle(color: AppTheme.mutedTextDark, fontSize: 11)),
                            Text('KSR Bengaluru', style: TextStyle(color: AppTheme.mutedTextDark, fontSize: 11)),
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
                        _FareRow('Train (SL)', '₹360'),
                        const SizedBox(height: 8),
                        _FareRow('Bus (AC Seater)', '₹460'),
                        const SizedBox(height: 8),
                        _FareRow('Platform Fee', '₹0'),
                        const SizedBox(height: 8),
                        _FareRow('Convenience Fee', '₹0'),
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
                          title: 'UPI',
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
            decoration: BoxDecoration(
              color: AppTheme.surface,
              boxShadow: const [BoxShadow(color: Color(0x0A000000), blurRadius: 10, offset: Offset(0, -4))],
            ),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => TicketScreen(from: widget.from, to: widget.to, cost: widget.cost)));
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

  const _PaymentOption({required this.title, required this.icon, required this.isSelected, required this.onTap});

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

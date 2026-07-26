import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'booking_review_screen.dart';

class JourneyDetailScreen extends StatelessWidget {
  final String from;
  final String to;
  final dynamic selectedRoute;

  const JourneyDetailScreen({super.key, required this.from, required this.to, required this.selectedRoute});

  @override
  Widget build(BuildContext context) {
    final modes = (selectedRoute['modes_used'] as List?)?.map((m) => m.toString()).toList() ?? 
                  (selectedRoute['modes'] as List?)?.map((m) => m.toString()).toList() ?? 
                  [selectedRoute['primary_mode']?.toString() ?? 'Unknown'];

    final duration = ((selectedRoute['total_time'] ?? selectedRoute['duration_min'] ?? 0) as num).toInt();
    final cost = ((selectedRoute['total_cost'] ?? selectedRoute['cost'] ?? selectedRoute['fare'] ?? 0) as num).toInt();

    final bool isBest = selectedRoute['badge'] == 'best' || selectedRoute['best'] == true;
    final bool isFastest = selectedRoute['badge'] == 'fastest';
    final bool isCheap = selectedRoute['badge'] == 'cheapest';
    final bool isComfortable = selectedRoute['badge'] == 'comfortable';
    String badgeLabel = isBest ? 'Best Overall' : isFastest ? 'Fastest' : isCheap ? 'Cheapest' : isComfortable ? 'Most Comfortable' : '';
    Color badgeColor = isBest ? AppTheme.accentGreen 
                     : isFastest ? Colors.blue 
                     : isCheap ? Colors.orange 
                     : isComfortable ? const Color(0xFF8B5CF6)
                     : AppTheme.accentGreen;
    
    int transfers = modes.where((m) => m != 'Walk').length - 1;
    if (transfers < 0) transfers = 0;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.softWhite),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Route Details', style: TextStyle(color: AppTheme.softWhite, fontSize: 16, fontWeight: FontWeight.bold)),
        actions: [
          IconButton(icon: const Icon(Icons.share_outlined, color: AppTheme.softWhite), onPressed: () {}),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Container(
                    width: double.infinity,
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
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(modes.join(' + '), style: const TextStyle(color: AppTheme.softWhite, fontSize: 18, fontWeight: FontWeight.bold)),
                            if (badgeLabel.isNotEmpty)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(color: badgeColor.withOpacity(0.15), borderRadius: BorderRadius.circular(6)),
                                child: Text(badgeLabel, style: TextStyle(color: badgeColor, fontSize: 11, fontWeight: FontWeight.bold)),
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('${_formatDur(duration)} - ${transfers == 0 ? 'Direct' : '$transfers Transfer${transfers > 1 ? 's' : ''}'}', style: const TextStyle(color: AppTheme.mutedText, fontSize: 14)),
                            Text('from ₹$cost', style: const TextStyle(color: AppTheme.softWhite, fontSize: 16, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  // Timeline Stepper
                  _buildStepper(context),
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
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Total Distance', style: TextStyle(color: AppTheme.mutedText, fontSize: 13)),
                    const Text('Total Fare', style: TextStyle(color: AppTheme.mutedText, fontSize: 13)),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('350 km', style: TextStyle(color: AppTheme.softWhite, fontSize: 16, fontWeight: FontWeight.bold)),
                    Text('₹$cost', style: const TextStyle(color: AppTheme.softWhite, fontSize: 16, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => BookingReviewScreen(selectedRoute: selectedRoute, from: from, to: to)));
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.accentGreen,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('View Seats & Continue', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDur(int m) {
    if (m < 60) return '${m}m';
    int h = m ~/ 60;
    int rem = m % 60;
    return rem > 0 ? '${h}h ${rem}m' : '${h}h';
  }

  Widget _buildStepper(BuildContext context) {
    List<dynamic> legs = selectedRoute['legs'] ?? [];
    if (legs.isEmpty) return const SizedBox();
    
    List<Widget> children = [];
    
    for (int i = 0; i < legs.length; i++) {
      final leg = legs[i];
      final isWalk = leg['mode'] == 'Walk';
      
      String startTime = leg['departure'] ?? leg['time'] ?? '';
      String endTime = leg['arrival'] ?? '';
      
      String startStation = leg['from_station'] ?? leg['detail']?.split(' to ').first.replaceAll('Flight from ', '').replaceAll('Cab from ', '').replaceAll('Walk from ', '').replaceAll('Walk ', '') ?? from;
      if (startStation.length > 25) startStation = startStation.substring(0, 25) + '...';
      
      String endStation = leg['to_station'] ?? leg['detail']?.split(' to ').last ?? to;
      if (endStation.length > 25) endStation = endStation.substring(0, 25) + '...';

      children.add(_buildStepNode(startTime, startStation, true));
      
      IconData icon = Icons.directions_walk;
      Color color = AppTheme.mutedText;
      if (leg['mode'] == 'Train') { icon = Icons.train; color = AppTheme.transportTrain; }
      else if (leg['mode'] == 'Bus') { icon = Icons.directions_bus; color = AppTheme.transportBus; }
      else if (leg['mode'] == 'Flight') { icon = Icons.flight; color = const Color(0xFF7B61FF); }
      else if (leg['mode'] == 'Cab') { icon = Icons.local_taxi; color = const Color(0xFFFFB800); }
      else if (leg['mode'] == 'Metro') { icon = Icons.subway; color = AppTheme.transportMetro; }

      // Use emoji icon from leg if available
      final String? legEmoji = leg['icon']?.toString();
      
      String duration = leg['time'] ?? '${leg['duration_min'] ?? ''}m';
      
      bool noTimed = leg['noTimedService'] == true;
      if (isWalk) {
        String transferText = 'Walk • $duration';
        children.add(_buildTransferNode(transferText));
      } else {
        children.add(_buildLineWithCard(
          context,
          leg: leg,
          icon: icon,
          color: noTimed ? Colors.grey : color,
          startStation: startStation,
          endStation: endStation,
          startTime: startTime,
          endTime: endTime,
          duration: duration,
          noTimed: noTimed,
          legEmoji: legEmoji,
        ));
      }
      
      if (i == legs.length - 1) {
        children.add(_buildStepNode(endTime, endStation, true, isLast: true));
      }
    }
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    );
  }

  Widget _buildStepNode(String time, String station, bool isBold, {bool isLast = false}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: 40, child: Text(time, style: const TextStyle(color: AppTheme.softWhite, fontSize: 13, fontWeight: FontWeight.bold))),
        const SizedBox(width: 8),
        Column(
          children: [
            Container(
              width: 12, height: 12,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: AppTheme.softWhite, width: 3),
              ),
            ),
            if (!isLast) Container(width: 2, height: 20, color: AppTheme.borderGlow),
          ],
        ),
        const SizedBox(width: 16),
        Expanded(child: Text(station, style: TextStyle(color: AppTheme.softWhite, fontSize: 14, fontWeight: isBold ? FontWeight.bold : FontWeight.w500))),
      ],
    );
  }

  Widget _buildTransferNode(String transferText) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(width: 40),
        const SizedBox(width: 8),
        Column(
          children: [
            Container(width: 2, height: 10, color: AppTheme.borderGlow),
            const Icon(Icons.directions_walk, color: AppTheme.mutedTextDark, size: 14),
            Container(width: 2, height: 10, color: AppTheme.borderGlow),
          ],
        ),
        const SizedBox(width: 16),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Text(transferText, style: const TextStyle(color: AppTheme.mutedTextDark, fontSize: 12, fontStyle: FontStyle.italic)),
        ),
      ],
    );
  }

  Widget _buildLineWithCard(BuildContext context, {required dynamic leg, required IconData icon, required Color color, required String startStation, required String endStation, required String startTime, required String endTime, required String duration, bool noTimed = false, String? legEmoji}) {
    String mode = leg['mode'] ?? 'Unknown';
    String title = leg['operator'] ?? leg['detail'] ?? mode;
    int fare = ((leg['cost'] ?? leg['fare'] ?? 0) as num).toInt();

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(width: 40),
          const SizedBox(width: 8),
          Container(width: 2, color: color),
          const SizedBox(width: 16),
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(bottom: 20, top: 4),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: color.withOpacity(0.2)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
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
                            if (legEmoji != null)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 2),
                                child: Text(legEmoji, style: const TextStyle(fontSize: 16)),
                              ),
                            if (noTimed)
                              const Text('No service at selected time — check other timings', style: TextStyle(fontSize: 11, color: Colors.orange)),
                            if (!noTimed) Text(title, style: const TextStyle(color: AppTheme.softWhite, fontSize: 14, fontWeight: FontWeight.bold)),
                            if (noTimed) Text('${mode} available on this route', style: const TextStyle(color: Colors.grey, fontSize: 14, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                      if (!noTimed && fare > 0)
                        Text('₹$fare', style: const TextStyle(color: AppTheme.softWhite, fontSize: 14, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  if (!noTimed) ...[
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(startTime, style: const TextStyle(color: AppTheme.softWhite, fontSize: 12, fontWeight: FontWeight.bold)),
                              Text(startStation, style: const TextStyle(color: AppTheme.mutedText, fontSize: 11), overflow: TextOverflow.ellipsis),
                            ],
                          ),
                        ),
                        Column(
                          children: [
                            Text(duration, style: const TextStyle(color: AppTheme.mutedTextDark, fontSize: 10)),
                            const Icon(Icons.arrow_forward, color: AppTheme.mutedTextDark, size: 14),
                          ],
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(endTime, style: const TextStyle(color: AppTheme.softWhite, fontSize: 12, fontWeight: FontWeight.bold)),
                              Text(endStation, style: const TextStyle(color: AppTheme.mutedText, fontSize: 11), overflow: TextOverflow.ellipsis),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
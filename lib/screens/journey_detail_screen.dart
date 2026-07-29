import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'booking_review_screen.dart';
import 'live_tracking_screen.dart';

class JourneyDetailScreen extends StatefulWidget {
  final String from;
  final String to;
  final dynamic selectedRoute;
  final int passengers;

  const JourneyDetailScreen({
    super.key,
    required this.from,
    required this.to,
    required this.selectedRoute,
    required this.passengers,
  });

  @override
  State<JourneyDetailScreen> createState() => _JourneyDetailScreenState();
}

class _JourneyDetailScreenState extends State<JourneyDetailScreen> {
  // Tracks which leg's intermediate stops are expanded
  final Set<int> _expandedLegs = {};

  String _formatDur(int m) {
    if (m < 60) return '${m}m';
    int h = m ~/ 60;
    int rem = m % 60;
    return rem > 0 ? '${h}h ${rem}m' : '${h}h';
  }

  @override
  Widget build(BuildContext context) {
    final selectedRoute = widget.selectedRoute;
    final modes = (selectedRoute['modes_used'] as List?)?.map((m) => m.toString()).toList() ??
                  (selectedRoute['modes'] as List?)?.map((m) => m.toString()).toList() ??
                  [selectedRoute['primary_mode']?.toString() ?? 'Unknown'];

    final duration = ((selectedRoute['total_time'] ?? selectedRoute['duration_min'] ?? 0) as num).toInt();
    final cost = ((selectedRoute['total_cost'] ?? selectedRoute['cost'] ?? selectedRoute['fare'] ?? 0) as num).toInt();
    final distance = (selectedRoute['total_distance_km'] ?? selectedRoute['distance_km'] ?? 350).toString();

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
                  // Header Card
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
                        if (selectedRoute['junction_split'] == true) ...[
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(color: Colors.blueAccent.withOpacity(0.15), borderRadius: BorderRadius.circular(4)),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.alt_route, color: Colors.blueAccent, size: 12),
                                const SizedBox(width: 6),
                                Text(
                                  'Alternative Junction Split at ${selectedRoute['junction_name'] ?? 'Hub'}',
                                  style: const TextStyle(color: Colors.blueAccent, fontSize: 10, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                        ],
                        if (selectedRoute['luggage_warning'] != null) ...[
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: (selectedRoute['luggage_optimized'] == true ? Colors.green : Colors.redAccent).withOpacity(0.15),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  selectedRoute['luggage_optimized'] == true ? Icons.backpack_outlined : Icons.warning_amber_rounded,
                                  color: selectedRoute['luggage_optimized'] == true ? Colors.greenAccent : Colors.redAccent,
                                  size: 12,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    selectedRoute['luggage_warning'] as String,
                                    style: TextStyle(
                                      color: selectedRoute['luggage_optimized'] == true ? Colors.greenAccent : Colors.redAccent,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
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
                  
                  // Google Maps-style Vertical Timeline
                  _buildGoogleStyleTimeline(),
                ],
              ),
            ),
          ),
          
          // Footer with connected buttons
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: AppTheme.surface,
              boxShadow: [BoxShadow(color: Color(0x0A000000), blurRadius: 10, offset: Offset(0, -4))],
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
                    Text('$distance km', style: const TextStyle(color: AppTheme.softWhite, fontSize: 16, fontWeight: FontWeight.bold)),
                    Text('₹$cost', style: const TextStyle(color: AppTheme.softWhite, fontSize: 16, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    if (selectedRoute['legs'] != null && selectedRoute['legs'].isNotEmpty && selectedRoute['legs'].first['operator'] == 'Own Vehicle (Drive)')
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => LiveTrackingScreen(
                                  from: widget.from,
                                  to: widget.to,
                                  selectedRoute: selectedRoute,
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.navigation_outlined, color: Colors.white, size: 18),
                          label: const Text('Start GPS Navigation', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.accentGreen,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      )
                    else ...[
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => LiveTrackingScreen(
                                  from: widget.from,
                                  to: widget.to,
                                  selectedRoute: selectedRoute,
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.navigation_outlined, color: AppTheme.accentGreen, size: 18),
                          label: const Text('Start Journey', style: TextStyle(color: AppTheme.accentGreen, fontWeight: FontWeight.bold, fontSize: 14)),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: AppTheme.accentGreen),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => BookingReviewScreen(
                                  selectedRoute: selectedRoute,
                                  from: widget.from,
                                  to: widget.to,
                                  passengers: widget.passengers,
                                ),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.accentGreen,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text('View Seats & Continue', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGoogleStyleTimeline() {
    List<dynamic> legs = widget.selectedRoute['legs'] ?? [];
    if (legs.isEmpty) return const SizedBox();

    List<Widget> timelineWidgets = [];

    for (int i = 0; i < legs.length; i++) {
      final leg = legs[i];
      final mode = leg['mode'] ?? 'Unknown';
      final isWalk = mode == 'Walk';

      String startTime = leg['departure'] ?? leg['time'] ?? '';
      String endTime = leg['arrival'] ?? '';
      String duration = leg['time'] ?? '${leg['duration_min'] ?? ''}m';
      String startStation = leg['from'] ?? leg['from_station'] ?? widget.from;
      String endStation = leg['to'] ?? leg['to_station'] ?? widget.to;

      Color modeColor = _getModeColor(mode);

      // Start stop node for this leg
      timelineWidgets.add(_buildTimelineNode(
        time: startTime,
        stopName: startStation,
        color: modeColor,
        isFirst: i == 0,
      ));

      // Connecting leg card/detail
      if (isWalk) {
        timelineWidgets.add(_buildWalkSegment(leg: leg, color: modeColor));
      } else {
        timelineWidgets.add(_buildTransitSegment(
          legIndex: i,
          leg: leg,
          color: modeColor,
          startStation: startStation,
          endStation: endStation,
          duration: duration,
        ));
      }

      // If it's the last leg, add the final destination stop node
      if (i == legs.length - 1) {
        timelineWidgets.add(_buildTimelineNode(
          time: endTime,
          stopName: endStation,
          color: modeColor,
          isLast: true,
        ));
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: timelineWidgets,
    );
  }

  Widget _buildTimelineNode({
    required String time,
    required String stopName,
    required Color color,
    bool isFirst = false,
    bool isLast = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Time Column
        SizedBox(
          width: 50,
          child: Text(
            time,
            style: const TextStyle(
              color: AppTheme.softWhite,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(width: 8),
        // Dot & short line spacer
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: color, width: 3),
              ),
            ),
          ],
        ),
        const SizedBox(width: 16),
        // Stop Name
        Expanded(
          child: Text(
            stopName,
            style: const TextStyle(
              color: AppTheme.softWhite,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildWalkSegment({required dynamic leg, required Color color}) {
    final dist = leg['distance_km'] ?? 0.0;
    final dur = leg['duration_min'] ?? 0;
    final distText = dist < 1 ? '${(dist * 1000).toInt()} m' : '${dist.toStringAsFixed(1)} km';

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(width: 50),
          const SizedBox(width: 8),
          // Vertical dotted/line container
          SizedBox(
            width: 14,
            child: Center(
              child: Container(
                width: 2,
                color: color.withOpacity(0.4),
              ),
            ),
          ),
          const SizedBox(width: 16),
          // Walking Details
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                children: [
                  Icon(Icons.directions_walk, color: color, size: 16),
                  const SizedBox(width: 6),
                  Text(
                    'Walk $dur min ($distText)',
                    style: TextStyle(
                      color: color,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransitSegment({
    required int legIndex,
    required dynamic leg,
    required Color color,
    required String startStation,
    required String endStation,
    required String duration,
  }) {
    String mode = leg['mode'] ?? 'Unknown';
    String operator = leg['operator'] ?? leg['detail'] ?? mode;
    String number = leg['number'] ?? leg['train_number'] ?? '';
    String classLabel = leg['class_label'] ?? leg['bus_type'] ?? '';
    String platform = leg['platform'] ?? '';
    String bay = leg['bay'] ?? '';
    int fare = ((leg['cost'] ?? leg['fare'] ?? 0) as num).toInt();

    IconData modeIcon = _getModeIcon(mode);
    List<dynamic> intermediateStops = leg['intermediate_stops'] ?? [];
    bool isExpanded = _expandedLegs.contains(legIndex);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(width: 50),
          const SizedBox(width: 8),
          // Vertical line
          SizedBox(
            width: 14,
            child: Center(
              child: Container(
                width: 4,
                color: color,
              ),
            ),
          ),
          const SizedBox(width: 16),
          // Card Details
          Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.04),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: color.withOpacity(0.15)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Icon + Title + Fare
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(modeIcon, color: color, size: 18),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              number.isNotEmpty ? '$number - $operator' : operator,
                              style: const TextStyle(
                                color: AppTheme.softWhite,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (classLabel.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: Text(
                                  classLabel,
                                  style: const TextStyle(
                                    color: AppTheme.mutedTextDark,
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      if (fare > 0)
                        Text(
                          '₹$fare',
                          style: const TextStyle(
                            color: AppTheme.softWhite,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                    ],
                  ),
                  
                  // Platform / Bay pills
                  if (platform.isNotEmpty || bay.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.info_outline, color: Colors.blue, size: 12),
                          const SizedBox(width: 4),
                          Text(
                            platform.isNotEmpty ? 'Train departs from $platform' : 'Bus departs from $bay',
                            style: const TextStyle(
                              color: Colors.blue,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  // Train Waitlist Probability
                  if (mode == 'Train' && leg['seat_status'] != null) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: (leg['waitlist_prob'] ?? 100) >= 80 
                          ? Colors.green.withOpacity(0.12)
                          : Colors.orange.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.airline_seat_recline_normal, 
                            color: (leg['waitlist_prob'] ?? 100) >= 80 ? Colors.greenAccent : Colors.orangeAccent, 
                            size: 12
                          ),
                          const SizedBox(width: 4),
                          Text(
                            leg['waitlist_prob'] != null 
                              ? 'Waitlist status: ${leg['seat_status']} (Confirm Prob: ${leg['waitlist_prob']}% 🔥)'
                              : 'Seat Availability: ${leg['seat_status']}',
                            style: TextStyle(
                              color: (leg['waitlist_prob'] ?? 100) >= 80 ? Colors.greenAccent : Colors.orangeAccent,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  // Flight DigiYatra / Queue buffer
                  if (mode == 'Flight' && leg['digiyatra_enabled'] == true) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppTheme.accentGreen.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: AppTheme.accentGreen.withOpacity(0.2)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: const [
                              Icon(Icons.qr_code_scanner, color: AppTheme.accentGreen, size: 12),
                              SizedBox(width: 4),
                              Text(
                                'DigiYatra Enabled Route',
                                style: TextStyle(color: AppTheme.accentGreen, fontSize: 11, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Estimated Terminal Queues: Check-in: ${leg['checkin_wait_mins'] ?? 10}m · Security: ${leg['security_wait_mins'] ?? 8}m',
                            style: const TextStyle(color: AppTheme.softWhite, fontSize: 10),
                          ),
                          if (leg['congestion_warning'] != null) ...[
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: Colors.orangeAccent.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(color: Colors.orangeAccent.withOpacity(0.2)),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.warning_amber_rounded, color: Colors.orangeAccent, size: 12),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      leg['congestion_warning'] as String,
                                      style: const TextStyle(color: Colors.orangeAccent, fontSize: 9, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],

                  // Intermediate Stops Collapsible section
                  if (intermediateStops.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    InkWell(
                      onTap: () {
                        setState(() {
                          if (isExpanded) {
                            _expandedLegs.remove(legIndex);
                          } else {
                            _expandedLegs.add(legIndex);
                          }
                        });
                      },
                      borderRadius: BorderRadius.circular(4),
                      child: Row(
                        children: [
                          Icon(
                            isExpanded ? Icons.keyboard_arrow_down : Icons.keyboard_arrow_right,
                            color: color,
                            size: 16,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${intermediateStops.length} intermediate stops ($duration)',
                            style: TextStyle(
                              color: color,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (isExpanded) ...[
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.only(left: 6),
                        child: Column(
                          children: intermediateStops.map<Widget>((stop) {
                            final stopName = stop['name'] ?? '';
                            final arrTime = stop['arrival'] ?? '';
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                children: [
                                  // Stop sub-time
                                  SizedBox(
                                    width: 40,
                                    child: Text(
                                      arrTime,
                                      style: const TextStyle(
                                        color: AppTheme.mutedTextDark,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ),
                                  // Small stop connector dot
                                  Container(
                                    width: 6,
                                    height: 6,
                                    decoration: BoxDecoration(
                                      color: color,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      stopName,
                                      style: const TextStyle(
                                        color: AppTheme.mutedText,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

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
}
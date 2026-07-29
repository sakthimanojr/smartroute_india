import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'journey_detail_screen.dart';

class RouteResultsScreen extends StatefulWidget {
  final String from;
  final String to;
  final String date;
  final int passengers;
  final List<dynamic> results;
  final List<dynamic> tips;
  final Map<String, dynamic> hubs;

  const RouteResultsScreen({
    super.key,
    required this.from,
    required this.to,
    required this.date,
    required this.passengers,
    required this.results,
    this.tips = const [],
    this.hubs = const {},
  });

  @override
  State<RouteResultsScreen> createState() => _RouteResultsScreenState();
}

class _RouteResultsScreenState extends State<RouteResultsScreen> {
  String _selectedTab = 'Best Overall';
  final List<String> _tabs = ['Best Overall', 'Cheapest', 'Fastest'];

  void _showFlyVsRailDialog(
      BuildContext context,
      dynamic flightRoute,
      dynamic trainRoute,
      int priceDiff,
      String co2Savings,
      int flightCost,
      int trainCost,
      int flightTime,
      int trainTime,
      double flightCo2,
      double trainCo2) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        titlePadding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
        contentPadding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        title: Row(
          children: const [
            Icon(Icons.eco, color: Colors.greenAccent, size: 24),
            SizedBox(width: 8),
            Text('Fly vs. Rail Optimizer', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'For intermediate distances like this, taking a high-speed Vande Bharat train is often identical in door-to-door time, much cheaper, and significantly greener.',
              style: TextStyle(color: AppTheme.mutedText, fontSize: 13, height: 1.4),
            ),
            const SizedBox(height: 20),
            
            // Time Comparison
            _buildDialogCompareRow('Door-to-Door Time', '${flightTime ~/ 60}h ${flightTime % 60}m', '${trainTime ~/ 60}h ${trainTime % 60}m', 0.9, 0.9, Colors.blueAccent),
            const SizedBox(height: 16),
            
            // Cost Comparison
            _buildDialogCompareRow('Total Cost', '₹$flightCost', '₹$trainCost', 1.0, (trainCost / flightCost).clamp(0.1, 1.0), Colors.orangeAccent),
            const SizedBox(height: 16),
            
            // Carbon Comparison
            _buildDialogCompareRow('Carbon Footprint', '${flightCo2}kg', '${trainCo2}kg', 1.0, (trainCo2 / flightCo2).clamp(0.1, 1.0), Colors.greenAccent),
            
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.greenAccent.withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.greenAccent.withOpacity(0.2)),
              ),
              child: Text(
                'Recommendation: Take the Vande Bharat Train! You save ₹$priceDiff and prevent $co2Savings kg of carbon emissions.',
                style: const TextStyle(color: Colors.greenAccent, fontSize: 12, fontWeight: FontWeight.bold, height: 1.4),
              ),
            ),
          ],
        ),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close', style: TextStyle(color: AppTheme.softWhite)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              setState(() {
                _selectedTab = 'Best Overall';
              });
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Recommended Train routes highlighted!'),
                  backgroundColor: AppTheme.accentGreen,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.accentGreen,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Choose Eco Train', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildDialogCompareRow(String label, String flightVal, String trainVal, double flightPct, double trainPct, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: AppTheme.softWhite, fontSize: 13, fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Flight ✈️', style: TextStyle(color: AppTheme.mutedTextDark, fontSize: 11)),
                      Text(flightVal, style: const TextStyle(color: AppTheme.softWhite, fontSize: 11, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: flightPct,
                      minHeight: 6,
                      backgroundColor: AppTheme.borderGlow,
                      valueColor: const AlwaysStoppedAnimation(Colors.redAccent),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 24),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Train 🚂', style: TextStyle(color: AppTheme.mutedTextDark, fontSize: 11)),
                      Text(trainVal, style: const TextStyle(color: AppTheme.softWhite, fontSize: 11, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: trainPct,
                      minHeight: 6,
                      backgroundColor: AppTheme.borderGlow,
                      valueColor: AlwaysStoppedAnimation(color),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFlyVsRailBanner() {
    // Check if both Flight and Train exist in results
    final flightRoute = widget.results.firstWhere(
      (r) => (r['modes_used'] as List?)?.contains('Flight') == true || r['primary_mode'] == 'Flight',
      orElse: () => null,
    );
    final trainRoute = widget.results.firstWhere(
      (r) => (r['modes_used'] as List?)?.contains('Train') == true || r['primary_mode'] == 'Train',
      orElse: () => null,
    );

    if (flightRoute == null || trainRoute == null) return const SizedBox();

    final flightCost = ((flightRoute['total_cost'] ?? flightRoute['cost'] ?? 0) as num).toInt();
    final trainCost = ((trainRoute['total_cost'] ?? trainRoute['cost'] ?? 0) as num).toInt();
    final flightTime = ((flightRoute['total_time'] ?? flightRoute['duration_min'] ?? 0) as num).toInt();
    final trainTime = ((trainRoute['total_time'] ?? trainRoute['duration_min'] ?? 0) as num).toInt();
    
    final flightCo2 = (flightRoute['carbon_co2_kg'] as num?)?.toDouble() ?? 85.0;
    final trainCo2 = (trainRoute['carbon_co2_kg'] as num?)?.toDouble() ?? 8.5;

    final priceDiff = flightCost - trainCost;
    final co2Savings = (flightCo2 - trainCo2).toStringAsFixed(1);

    if (priceDiff <= 0) return const SizedBox(); // flight is somehow cheaper

    return GestureDetector(
      onTap: () => _showFlyVsRailDialog(context, flightRoute, trainRoute, priceDiff, co2Savings, flightCost, trainCost, flightTime, trainTime, flightCo2, trainCo2),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF1B3D2F), Color(0xFF0F201B)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.greenAccent.withOpacity(0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: const [
                Icon(Icons.eco_outlined, color: Colors.greenAccent, size: 18),
                SizedBox(width: 8),
                Text(
                  'FLY VS. RAIL OPTIMIZER (TAP TO COMPARE)',
                  style: TextStyle(color: Colors.greenAccent, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 0.8),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Save ₹$priceDiff and reduce CO₂ by $co2Savings kg by selecting Train instead of Flight!',
              style: const TextStyle(color: Colors.white, fontSize: 13, height: 1.4, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildCompareStat('Flight ✈️', '₹$flightCost', '${flightTime ~/ 60}h ${flightTime % 60}m', '$flightCo2 kg CO₂', Colors.redAccent.withOpacity(0.1)),
                const Icon(Icons.compare_arrows, color: AppTheme.mutedTextDark, size: 16),
                _buildCompareStat('Train 🚂', '₹$trainCost', '${trainTime ~/ 60}h ${trainTime % 60}m', '$trainCo2 kg CO₂', Colors.greenAccent.withOpacity(0.1)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompareStat(String label, String cost, String time, String co2, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
          const SizedBox(height: 2),
          Text('$cost · $time', style: const TextStyle(color: AppTheme.mutedText, fontSize: 10)),
          Text(co2, style: const TextStyle(color: AppTheme.softWhite, fontSize: 10, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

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
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${widget.from} → ${widget.to}', style: const TextStyle(color: AppTheme.softWhite, fontSize: 16, fontWeight: FontWeight.bold)),
            Text('${widget.date} • ${widget.passengers} Passenger${widget.passengers > 1 ? 's' : ''}', style: const TextStyle(color: AppTheme.mutedText, fontSize: 12)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list, color: AppTheme.softWhite),
            onPressed: () {},
          )
        ],
      ),
      body: Column(
        children: [
          // Tabs
          Container(
            color: AppTheme.surface,
            padding: const EdgeInsets.only(bottom: 12),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: _tabs.map((tab) {
                  final isSelected = _selectedTab == tab;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedTab = tab),
                    child: Container(
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected ? AppTheme.accentGreen : AppTheme.background,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: isSelected ? AppTheme.accentGreen : AppTheme.borderGlow),
                      ),
                      child: Text(
                        tab,
                        style: TextStyle(
                          color: isSelected ? Colors.white : AppTheme.mutedText,
                          fontSize: 13,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          
          _buildFlyVsRailBanner(),
          
          Expanded(
            child: widget.results.isEmpty
                ? const Center(child: Text("No routes found", style: TextStyle(color: AppTheme.mutedText)))
                : Builder(
                    builder: (context) {
                      List<dynamic> filteredResults = List.from(widget.results);
                      if (_selectedTab == 'Cheapest') {
                        filteredResults.sort((a, b) {
                          final costA = ((a['total_cost'] ?? a['cost'] ?? a['fare'] ?? 0) as num).toInt();
                          final costB = ((b['total_cost'] ?? b['cost'] ?? b['fare'] ?? 0) as num).toInt();
                          return costA.compareTo(costB);
                        });
                      } else if (_selectedTab == 'Fastest') {
                        filteredResults.sort((a, b) {
                          final durA = ((a['total_time'] ?? a['duration_min'] ?? 0) as num).toInt();
                          final durB = ((b['total_time'] ?? b['duration_min'] ?? 0) as num).toInt();
                          return durA.compareTo(durB);
                        });
                      } else {
                        filteredResults.sort((a, b) {
                          final isBestA = (a['badge'] == 'best' || a['best'] == true) ? 1 : 0;
                          final isBestB = (b['badge'] == 'best' || b['best'] == true) ? 1 : 0;
                          return isBestB.compareTo(isBestA); // Best comes first
                        });
                      }

                      return ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: filteredResults.length + _extraItemCount(),
                        itemBuilder: (context, index) {
                          // Show hubs info panel at the top
                          if (_hasHubs() && index == 0) {
                            return _buildHubsPanel();
                          }

                          final journeyIndex = _hasHubs() ? index - 1 : index;

                          // Show tips card at the bottom
                          if (journeyIndex == filteredResults.length) {
                            return _buildTipsCard();
                          }

                          final route = filteredResults[journeyIndex];
                          return _RouteResultCard(
                            route: route,
                            from: widget.from,
                            to: widget.to,
                            onTap: () {
                              Navigator.push(context, MaterialPageRoute(
                                builder: (_) => JourneyDetailScreen(
                                  from: widget.from,
                                  to: widget.to,
                                  selectedRoute: route,
                                  passengers: widget.passengers,
                                ),
                              ));
                            },
                          );
                        },
                      );
                    },
                  ),
          ),

          // Footer Explore button
          Container(
            padding: const EdgeInsets.all(16),
            color: AppTheme.surface,
            child: Column(
              children: [
                const Text("Can't find what you're looking for?", style: TextStyle(color: AppTheme.softWhite, fontSize: 13, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppTheme.accentGreen),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: const Text('Explore Other Options', style: TextStyle(color: AppTheme.accentGreen, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  bool _hasHubs() {
    return widget.hubs.isNotEmpty && (widget.hubs['from'] != null || widget.hubs['to'] != null);
  }

  bool _hasTips() {
    return widget.tips.isNotEmpty;
  }

  int _extraItemCount() {
    int extra = 0;
    if (_hasHubs()) extra++;
    if (_hasTips()) extra++;
    return extra;
  }

  Widget _buildHubsPanel() {
    final fromHub = widget.hubs['from'] as Map<String, dynamic>?;
    final toHub   = widget.hubs['to']   as Map<String, dynamic>?;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.accentGreen.withOpacity(0.3)),
        boxShadow: const [BoxShadow(color: Color(0x05000000), blurRadius: 10, offset: Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppTheme.accentGreen.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.hub_outlined, color: AppTheme.accentGreen, size: 18),
              ),
              const SizedBox(width: 10),
              const Text('Nearby Transport Hubs', style: TextStyle(color: AppTheme.softWhite, fontSize: 14, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 12),
          if (fromHub != null) _buildHubRow('From', fromHub),
          if (fromHub != null && toHub != null) const SizedBox(height: 8),
          if (toHub != null) _buildHubRow('To', toHub),
        ],
      ),
    );
  }

  Widget _buildHubRow(String label, Map<String, dynamic> hub) {
    final items = <Widget>[];

    void addItem(String icon, String? name, dynamic distKm) {
      if (name == null) return;
      items.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Row(
            children: [
              Text(icon, style: const TextStyle(fontSize: 14)),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  name,
                  style: const TextStyle(color: AppTheme.softWhite, fontSize: 12, fontWeight: FontWeight.w500),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (distKm != null)
                Text(
                  '${(distKm as num).toStringAsFixed(1)} km',
                  style: const TextStyle(color: AppTheme.mutedText, fontSize: 11),
                ),
            ],
          ),
        ),
      );
    }

    // Try common hub structure keys
    if (hub['bus_stand'] != null) {
      final bs = hub['bus_stand'];
      addItem('🚌', bs['name']?.toString(), bs['dist_km']);
    }
    if (hub['rail_station'] != null) {
      final rs = hub['rail_station'];
      addItem('🚆', rs['name']?.toString(), rs['dist_km']);
    }
    if (hub['airport'] != null) {
      final ap = hub['airport'];
      addItem('✈️', ap['name']?.toString(), ap['dist_km']);
    }
    if (hub['metro_station'] != null) {
      final ms = hub['metro_station'];
      addItem('🚇', ms['name']?.toString(), ms['dist_km']);
    }

    if (items.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$label area', style: const TextStyle(color: AppTheme.mutedText, fontSize: 11, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        ...items,
      ],
    );
  }

  Widget _buildTipsCard() {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFBBF24).withOpacity(0.3)),
        boxShadow: const [BoxShadow(color: Color(0x05000000), blurRadius: 10, offset: Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xFFFBBF24).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.lightbulb_outline, color: Color(0xFFF59E0B), size: 18),
              ),
              const SizedBox(width: 10),
              const Text('Travel Tips', style: TextStyle(color: AppTheme.softWhite, fontSize: 14, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 12),
          ...widget.tips.map((tip) => Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('💡 ', style: TextStyle(fontSize: 12)),
                Expanded(
                  child: Text(
                    tip.toString(),
                    style: const TextStyle(color: AppTheme.mutedText, fontSize: 13, height: 1.4),
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }
}

class _RouteResultCard extends StatefulWidget {
  final dynamic route;
  final String from;
  final String to;
  final VoidCallback onTap;

  const _RouteResultCard({required this.route, required this.from, required this.to, required this.onTap});

  @override
  State<_RouteResultCard> createState() => _RouteResultCardState();
}

class _RouteResultCardState extends State<_RouteResultCard> {
  bool _expanded = false;

  String _formatDur(int m) {
    if (m < 60) return '${m}m';
    int h = m ~/ 60;
    int rem = m % 60;
    return rem > 0 ? '${h}h ${rem}m' : '${h}h';
  }

  @override
  Widget build(BuildContext context) {
    final route = widget.route;
    final modes = (route['modes_used'] as List?)?.map((m) => m.toString()).toList() ?? 
                  (route['modes'] as List?)?.map((m) => m.toString()).toList() ?? 
                  [route['primary_mode']?.toString() ?? 'Unknown'];
                  
    final duration = ((route['total_time'] ?? route['duration_min'] ?? 0) as num).toInt();
    final cost = ((route['total_cost'] ?? route['cost'] ?? route['fare'] ?? 0) as num).toInt();

    final String? badge = route['badge']?.toString();
    final bool isBest = badge == 'best' || route['best'] == true;
    final bool isFastest = badge == 'fastest' || route['fastest'] == true;
    final bool isCheap = badge == 'cheapest' || route['cheapest'] == true;
    final bool isComfortable = badge == 'comfortable';
    final bool isJunctionSplit = route['junction_split'] == true;

    String badgeLabel = isJunctionSplit ? 'Alternative Junction Split (Seats Guaranteed)'
                     : isBest ? 'Best Overall' 
                     : isFastest ? 'Fastest' 
                     : isCheap ? 'Cheapest' 
                     : isComfortable ? 'Most Comfortable' 
                     : '';
    Color badgeColor = isJunctionSplit ? Colors.blueAccent
                     : isBest ? AppTheme.accentGreen 
                     : isFastest ? Colors.blue 
                     : isCheap ? Colors.orange 
                     : isComfortable ? const Color(0xFF8B5CF6) 
                     : AppTheme.accentGreen;

    // Score breakdown
    final scoreBreakdown = route['score_breakdown'] as Map<String, dynamic>?;

    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.borderGlow),
          boxShadow: const [BoxShadow(color: Color(0x05000000), blurRadius: 10, offset: Offset(0, 4))],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (badgeLabel.isNotEmpty)
                Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: badgeColor.withOpacity(0.15), borderRadius: BorderRadius.circular(6)),
                  child: Text(badgeLabel, style: TextStyle(color: badgeColor, fontSize: 11, fontWeight: FontWeight.bold)),
                ),
                
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(modes.join(' + '), style: const TextStyle(color: AppTheme.softWhite, fontSize: 16, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text(
                          modes.length > 1 ? '${modes.length - 1} Transfer${modes.length - 1 > 1 ? 's' : ''}' : 'Direct',
                          style: const TextStyle(color: AppTheme.mutedTextDark, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('from ₹$cost', style: const TextStyle(color: AppTheme.softWhite, fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(_formatDur(duration), style: const TextStyle(color: AppTheme.mutedText, fontSize: 13)),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),
              
              // Timeline logic
              _buildTimeline(route),

              // Carbon and Luggage info
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.eco_outlined, color: Colors.greenAccent, size: 14),
                      const SizedBox(width: 4),
                      Text(
                        '${route['carbon_co2_kg'] ?? 0.0} kg CO₂',
                        style: const TextStyle(color: Colors.greenAccent, fontSize: 11, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  if (route['luggage_warning'] != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: (route['luggage_optimized'] == true ? Colors.green : Colors.redAccent).withOpacity(0.12),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: (route['luggage_optimized'] == true ? Colors.greenAccent : Colors.redAccent).withOpacity(0.2)),
                      ),
                      child: Text(
                        route['luggage_warning'] as String,
                        style: TextStyle(
                          color: route['luggage_optimized'] == true ? Colors.greenAccent : Colors.redAccent, 
                          fontSize: 10, 
                          fontWeight: FontWeight.bold
                        ),
                      ),
                    ),
                ],
              ),

              // Expand/collapse for score breakdown
              if (scoreBreakdown != null) ...[
                const SizedBox(height: 12),
                GestureDetector(
                  onTap: () => setState(() => _expanded = !_expanded),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _expanded ? 'Hide Scores' : 'View Scores',
                        style: const TextStyle(color: AppTheme.accentGreen, fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                      Icon(
                        _expanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                        color: AppTheme.accentGreen, size: 18,
                      ),
                    ],
                  ),
                ),
                if (_expanded) ...[
                  const SizedBox(height: 12),
                  _buildScoreBreakdown(scoreBreakdown),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildScoreBreakdown(Map<String, dynamic> scores) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderGlow),
      ),
      child: Column(
        children: [
          _buildScoreBar('Fastest',     (scores['fastest_score']  as num?)?.toDouble() ?? 0, Colors.blue),
          const SizedBox(height: 8),
          _buildScoreBar('Cheapest',    (scores['cheapest_score'] as num?)?.toDouble() ?? 0, Colors.orange),
          const SizedBox(height: 8),
          _buildScoreBar('Best',        (scores['best_score']     as num?)?.toDouble() ?? 0, AppTheme.accentGreen),
          const SizedBox(height: 8),
          _buildScoreBar('Comfort',     (scores['comfort_score']  as num?)?.toDouble() ?? 0, const Color(0xFF8B5CF6)),
        ],
      ),
    );
  }

  Widget _buildScoreBar(String label, double value, Color color) {
    return Row(
      children: [
        SizedBox(
          width: 60,
          child: Text(label, style: const TextStyle(color: AppTheme.mutedText, fontSize: 11, fontWeight: FontWeight.w500)),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: value.clamp(0.0, 1.0),
              backgroundColor: AppTheme.borderGlow,
              valueColor: AlwaysStoppedAnimation<Color>(color),
              minHeight: 6,
            ),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 32,
          child: Text(
            '${(value * 100).round()}%',
            style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold),
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }

  Widget _buildTimeline(dynamic route) {
    // A simplified horizontal timeline to match the image
    List<dynamic> legs = route['legs'] ?? [];
    if (legs.isEmpty) {
      return Column(
        children: [
          Row(
            children: [
              const Text('06:30', style: TextStyle(color: AppTheme.softWhite, fontSize: 12, fontWeight: FontWeight.bold)),
              const SizedBox(width: 8),
              const Icon(Icons.circle, color: AppTheme.transportTrain, size: 8),
              Expanded(child: Container(height: 2, color: AppTheme.transportTrain.withOpacity(0.3))),
              const Icon(Icons.circle, color: AppTheme.transportBus, size: 8),
              const SizedBox(width: 8),
              const Text('12:15', style: TextStyle(color: AppTheme.softWhite, fontSize: 12, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(widget.from, style: const TextStyle(color: AppTheme.mutedTextDark, fontSize: 11)),
              Text(widget.to, style: const TextStyle(color: AppTheme.mutedTextDark, fontSize: 11)),
            ],
          ),
        ],
      );
    }
    
    // Attempt to extract real times
    String startTime = legs.first['departure_time'] ?? legs.first['time'] ?? '06:00';
    String endTime = legs.last['arrival_time'] ?? legs.last['time'] ?? '12:00';
    
    return Column(
      children: [
        // Leg icons row — use emoji icon field if available
        if (legs.length > 1)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (int i = 0; i < legs.length; i++) ...[
                  if (i > 0)
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 2),
                      child: Icon(Icons.arrow_forward_ios, color: AppTheme.mutedTextDark, size: 10),
                    ),
                  Text(
                    legs[i]['icon']?.toString() ?? _modeToEmoji(legs[i]['mode']?.toString()),
                    style: const TextStyle(fontSize: 16),
                  ),
                ],
              ],
            ),
          ),
        Row(
          children: [
            Text(startTime.split(' ').first, style: const TextStyle(color: AppTheme.softWhite, fontSize: 12, fontWeight: FontWeight.bold)),
            const SizedBox(width: 8),
            const Icon(Icons.circle, color: AppTheme.accentGreen, size: 8),
            Expanded(child: Container(height: 2, color: AppTheme.borderGlow)),
            const Icon(Icons.circle, color: Colors.red, size: 8),
            const SizedBox(width: 8),
            Text(endTime.split(' ').first, style: const TextStyle(color: AppTheme.softWhite, fontSize: 12, fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(legs.first['from_station']?.toString().split(' ').first ?? widget.from, style: const TextStyle(color: AppTheme.mutedTextDark, fontSize: 11)),
            Text(legs.last['to_station']?.toString().split(' ').first ?? widget.to, style: const TextStyle(color: AppTheme.mutedTextDark, fontSize: 11)),
          ],
        )
      ],
    );
  }

  String _modeToEmoji(String? mode) {
    switch (mode) {
      case 'Train': return '🚆';
      case 'Bus': return '🚌';
      case 'Metro': return '🚇';
      case 'Flight': return '✈️';
      case 'Cab': return '🚕';
      case 'Walk': return '🚶';
      default: return '🚀';
    }
  }
}

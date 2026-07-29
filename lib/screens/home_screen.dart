import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/db_service.dart';
import 'search_screen.dart';
import '../widgets/location_search_field.dart';
import '../services/location_search_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  String _userName = 'Traveller';
  List<Map<String, dynamic>> _recentRoutes = [];
  bool _loadingRecent = true;
  
  // Preference states
  bool _ownVehicle = false;
  String _priority = 'balanced';
  int _passengers = 1;
  String _luggage = 'cabin';
  String _vibe = 'default';

  final TextEditingController _destinationCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadUser();
    _loadRecentRoutes();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _destinationCtrl.dispose();
    super.dispose();
  }

  /// Refresh when user comes back to this screen (e.g. after a search)
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _loadRecentRoutes();
    }
  }

  Future<void> _loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() => _userName = prefs.getString('userName') ?? 'Traveller');
  }

  Future<void> _loadRecentRoutes() async {
    setState(() => _loadingRecent = true);
    try {
      final rows = await DbService.getRecentSearches(limit: 5);
      setState(() {
        _recentRoutes = rows;
        _loadingRecent = false;
      });
    } catch (_) {
      setState(() => _loadingRecent = false);
    }
  }

  String get _greeting {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning,';
    if (h < 17) return 'Good afternoon,';
    return 'Good evening,';
  }

  /// Map a mode string to an icon
  IconData _modeIcon(String mode) {
    switch (mode) {
      case 'Train': return Icons.train;
      case 'Bus': return Icons.directions_bus;
      case 'Metro': return Icons.subway;
      case 'Flight': return Icons.flight;
      case 'Cab': return Icons.local_taxi;
      case 'Walk': return Icons.directions_walk;
      default: return Icons.route;
    }
  }

  /// Map a mode to a color
  Color _modeColor(String mode) {
    switch (mode) {
      case 'Train': return AppTheme.transportTrain;
      case 'Bus': return AppTheme.transportBus;
      case 'Metro': return AppTheme.transportMetro;
      case 'Flight': return const Color(0xFF8B5CF6);
      case 'Cab': return const Color(0xFFFFB800);
      default: return AppTheme.accentGreen;
    }
  }

  String _formatDur(int m) {
    if (m < 60) return '${m}m';
    final h = m ~/ 60;
    final rem = m % 60;
    return rem > 0 ? '${h}h ${rem}m' : '${h}h';
  }

  String _timeAgo(int timestamp) {
    final now = DateTime.now().millisecondsSinceEpoch;
    final diff = now - timestamp;
    final mins = diff ~/ 60000;
    if (mins < 1) return 'Just now';
    if (mins < 60) return '${mins}m ago';
    final hrs = mins ~/ 60;
    if (hrs < 24) return '${hrs}h ago';
    final days = hrs ~/ 24;
    return '${days}d ago';
  }

  Widget _buildLuggageChip(String val, String label) {
    final isSel = _luggage == val;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _luggage = val),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSel ? AppTheme.accentGreen.withOpacity(0.12) : AppTheme.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: isSel ? AppTheme.accentGreen : AppTheme.borderGlow),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: isSel ? AppTheme.accentGreen : AppTheme.mutedText,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppTheme.accentGreen,
          onRefresh: _loadRecentRoutes,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              // ── Header ────────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(_greeting, style: const TextStyle(color: AppTheme.mutedText, fontSize: 16)),
                  const SizedBox(height: 4),
                  Text(_userName, style: const TextStyle(color: AppTheme.softWhite, fontSize: 28, fontWeight: FontWeight.bold, letterSpacing: -0.5)),
                  const SizedBox(height: 20),
                  
                  // Transport Mode selector (Own Vehicle vs Public Transit)
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _ownVehicle = false),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: !_ownVehicle ? AppTheme.accentGreen.withOpacity(0.15) : AppTheme.surface,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: !_ownVehicle ? AppTheme.accentGreen : AppTheme.borderGlow),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: const [
                                Icon(Icons.directions_bus, color: AppTheme.softWhite, size: 16),
                                SizedBox(width: 8),
                                Text('Public Transit', style: TextStyle(color: AppTheme.softWhite, fontSize: 13, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _ownVehicle = true),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: _ownVehicle ? AppTheme.accentGreen.withOpacity(0.15) : AppTheme.surface,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: _ownVehicle ? AppTheme.accentGreen : AppTheme.borderGlow),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: const [
                                Icon(Icons.directions_car, color: AppTheme.softWhite, size: 16),
                                SizedBox(width: 8),
                                Text('Own Vehicle', style: TextStyle(color: AppTheme.softWhite, fontSize: 13, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Search bar
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: AppTheme.borderGlow,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0x3DFFFFFF)),
                    ),
                    child: Row(children: [
                      const Icon(Icons.search, color: AppTheme.mutedTextDark, size: 18),
                      const SizedBox(width: 10),
                      Expanded(
                        child: LocationSearchField(
                          hint: 'Where do you want to go?',
                          controller: _destinationCtrl,
                          style: const TextStyle(color: AppTheme.softWhite, fontSize: 14),
                          decoration: const InputDecoration(
                            hintText: 'Where do you want to go?',
                            hintStyle: TextStyle(color: AppTheme.mutedTextDark, fontSize: 14),
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(vertical: 8),
                          ),
                          textInputAction: TextInputAction.search,
                          onSubmitted: (value) async {
                            if (value.trim().isEmpty) return;
                            double lat = 13.0827;
                            double lng = 80.2707;
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => SearchScreen(
                                    fromLat: lat,
                                    fromLng: lng,
                                    fromName: 'Current Location',
                                    toName: value.trim(),
                                    toLat: 13.0418, // default fallback
                                    toLng: 80.2341, // default fallback
                                    mode: 'all',
                                    ownVehicle: _ownVehicle,
                                    priority: _priority,
                                    passengers: _passengers,
                                    luggage: _luggage,
                                    vibe: _vibe,
                                  ),
                              ),
                            );
                            _destinationCtrl.clear();
                            // Reload after search
                            _loadRecentRoutes();
                          },
                          onLocationSelected: (LocationResult result) async {
                            double lat = 13.0827;
                            double lng = 80.2707;
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => SearchScreen(
                                    fromLat: lat,
                                    fromLng: lng,
                                    fromName: 'Current Location',
                                    toName: result.displayName,
                                    toLat: result.lat,
                                    toLng: result.lng,
                                    mode: 'all',
                                    ownVehicle: _ownVehicle,
                                    priority: _priority,
                                    passengers: _passengers,
                                    luggage: _luggage,
                                    vibe: _vibe,
                                  ),
                              ),
                            );
                            _destinationCtrl.clear();
                            _loadRecentRoutes();
                          },
                        ),
                      ),
                    ]),
                  ),
                  
                  // Expandable preferences panel if Public Transit is selected
                  if (!_ownVehicle) ...[
                    Container(
                      margin: const EdgeInsets.only(top: 14),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppTheme.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppTheme.borderGlow),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.tune, color: AppTheme.accentGreen, size: 16),
                              const SizedBox(width: 8),
                              const Text('Transit Preferences & Passengers', style: TextStyle(color: AppTheme.softWhite, fontSize: 13, fontWeight: FontWeight.bold)),
                            ],
                          ),
                          const SizedBox(height: 12),
                          // Row for Passengers, Priority and Vibe
                          Row(
                            children: [
                              // Passengers counter
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('PASSENGERS', style: TextStyle(color: AppTheme.mutedTextDark, fontSize: 9, fontWeight: FontWeight.bold)),
                                    const SizedBox(height: 6),
                                    Row(
                                      children: [
                                        GestureDetector(
                                          onTap: _passengers > 1 ? () => setState(() => _passengers--) : null,
                                          child: Container(
                                            padding: const EdgeInsets.all(4),
                                            decoration: const BoxDecoration(color: AppTheme.borderGlow, shape: BoxShape.circle),
                                            child: const Icon(Icons.remove, size: 14, color: AppTheme.softWhite),
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(horizontal: 10),
                                          child: Text('$_passengers', style: const TextStyle(color: AppTheme.softWhite, fontSize: 13, fontWeight: FontWeight.bold)),
                                        ),
                                        GestureDetector(
                                          onTap: _passengers < 10 ? () => setState(() => _passengers++) : null,
                                          child: Container(
                                            padding: const EdgeInsets.all(4),
                                            decoration: const BoxDecoration(color: AppTheme.borderGlow, shape: BoxShape.circle),
                                            child: const Icon(Icons.add, size: 14, color: AppTheme.softWhite),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              // Priority selector
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('PRIORITY', style: TextStyle(color: AppTheme.mutedTextDark, fontSize: 9, fontWeight: FontWeight.bold)),
                                    const SizedBox(height: 4),
                                    DropdownButton<String>(
                                      value: _priority,
                                      dropdownColor: AppTheme.surface,
                                      underline: const SizedBox(),
                                      isDense: true,
                                      style: const TextStyle(color: AppTheme.softWhite, fontSize: 12, fontWeight: FontWeight.bold),
                                      items: const [
                                        DropdownMenuItem(value: 'balanced', child: Text('⚖️ Balanced')),
                                        DropdownMenuItem(value: 'fastest', child: Text('⚡ Fastest')),
                                        DropdownMenuItem(value: 'cheapest', child: Text('💰 Cheapest')),
                                        DropdownMenuItem(value: 'comfortable', child: Text('🛋️ Comfort')),
                                      ],
                                      onChanged: (val) {
                                        if (val != null) setState(() => _priority = val);
                                      },
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              // Vibe selector
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('ROUTING VIBE', style: TextStyle(color: AppTheme.mutedTextDark, fontSize: 9, fontWeight: FontWeight.bold)),
                                    const SizedBox(height: 4),
                                    DropdownButton<String>(
                                      value: _vibe,
                                      dropdownColor: AppTheme.surface,
                                      underline: const SizedBox(),
                                      isDense: true,
                                      style: const TextStyle(color: AppTheme.softWhite, fontSize: 12, fontWeight: FontWeight.bold),
                                      items: const [
                                        DropdownMenuItem(value: 'default', child: Text('⚖️ Balanced')),
                                        DropdownMenuItem(value: 'scenic', child: Text('🍃 Scenic')),
                                        DropdownMenuItem(value: 'avoid_traffic_signals', child: Text('🚦 Avoid Lights')),
                                        DropdownMenuItem(value: 'quiet', child: Text('🤫 Quiet')),
                                      ],
                                      onChanged: (val) {
                                        if (val != null) setState(() => _vibe = val);
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          const Divider(color: AppTheme.borderGlow, height: 1),
                          const SizedBox(height: 12),
                          // Luggage selector
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('LUGGAGE SIZE', style: TextStyle(color: AppTheme.mutedTextDark, fontSize: 9, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  _buildLuggageChip('cabin', '💼 Cabin (7kg)'),
                                  const SizedBox(width: 8),
                                  _buildLuggageChip('checked', '🧳 Checked (15kg)'),
                                  const SizedBox(width: 8),
                                  _buildLuggageChip('heavy', '🎒 Heavy Bag'),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ]),
              ),

              // ── Stats banner ──────────────────────────────────────────
              Container(
                margin: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.accentGreen.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.accentGreenLight),
                ),
                child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
                  _statBox('35', 'Cities'),
                  _divider(),
                  _statBox('5+', 'Transport modes'),
                  _divider(),
                  _statBox('AI', 'Powered routing'),
                ]),
              ),

              // ── Recent Routes ─────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(children: [
                        const Text('Recent Routes', style: TextStyle(color: AppTheme.softWhite, fontSize: 16, fontWeight: FontWeight.w600)),
                        const SizedBox(width: 8),
                        // Live pulse indicator
                        _LivePulse(),
                      ]),
                      if (_recentRoutes.isNotEmpty)
                        GestureDetector(
                          onTap: _loadRecentRoutes,
                          child: const Icon(Icons.refresh, color: AppTheme.accentGreen, size: 18),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  if (_loadingRecent)
                    _buildSkeletonLoader()
                  else if (_recentRoutes.isEmpty)
                    _buildEmptyState()
                  else
                    ..._recentRoutes.map((r) {
                      final from = r['from_name'] as String? ?? '';
                      final to = r['to_name'] as String? ?? '';
                      final fullFrom = r['full_from'] as String? ?? from;
                      final fullTo = r['full_to'] as String? ?? to;
                      final modesStr = r['modes'] as String? ?? '';
                      final modes = modesStr.isNotEmpty ? modesStr.split(',') : <String>[];
                      final primaryMode = modes.isNotEmpty ? modes.first : 'Route';
                      final cost = r['cost'] as int? ?? 0;
                      final dur = r['duration_min'] as int? ?? 0;
                      final ts = r['timestamp'] as int? ?? 0;

                      final shortFrom = DbService.shortenName(from);
                      final shortTo = DbService.shortenName(to);

                      return _LiveRouteCard(
                        icon: _modeIcon(primaryMode),
                        iconColor: _modeColor(primaryMode),
                        title: '$shortFrom → $shortTo',
                        subtitle: modes.join(' + ') + (dur > 0 ? ' · ${_formatDur(dur)}' : ''),
                        cost: cost > 0 ? '₹$cost' : 'Free',
                        timeAgo: _timeAgo(ts),
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => SearchScreen(
                                fromName: fullFrom,
                                toName: fullTo,
                                mode: 'all',
                                vibe: _vibe,
                              ),
                            ),
                          );
                          _loadRecentRoutes();
                        },
                      );
                    }),

                  const SizedBox(height: 24),
                ]),
              ),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _statBox(String val, String label) => Column(children: [
    Text(val, style: const TextStyle(color: AppTheme.accentGreen, fontSize: 18, fontWeight: FontWeight.bold)),
    const SizedBox(height: 2),
    Text(label, style: const TextStyle(color: AppTheme.mutedText, fontSize: 11)),
  ]);

  Widget _divider() => Container(width: 1, height: 30, color: AppTheme.borderGlow);

  Widget _buildSkeletonLoader() {
    return Column(
      children: List.generate(3, (i) => Container(
        margin: const EdgeInsets.only(bottom: 10),
        height: 72,
        decoration: BoxDecoration(
          color: AppTheme.borderGlow,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(children: [
          const SizedBox(width: 14),
          Container(width: 42, height: 42, decoration: BoxDecoration(color: AppTheme.background, borderRadius: BorderRadius.circular(12))),
          const SizedBox(width: 14),
          Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(height: 10, width: 160, decoration: BoxDecoration(color: AppTheme.background, borderRadius: BorderRadius.circular(6))),
            const SizedBox(height: 6),
            Container(height: 8, width: 100, decoration: BoxDecoration(color: AppTheme.background, borderRadius: BorderRadius.circular(6))),
          ])),
        ]),
      )),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 32),
      alignment: Alignment.center,
      child: Column(children: [
        Icon(Icons.route_outlined, color: AppTheme.mutedTextDark, size: 48),
        const SizedBox(height: 12),
        const Text('No recent routes yet', style: TextStyle(color: AppTheme.mutedText, fontSize: 14, fontWeight: FontWeight.w500)),
        const SizedBox(height: 4),
        const Text('Search a route to see it here', style: TextStyle(color: AppTheme.mutedTextDark, fontSize: 12)),
      ]),
    );
  }
}

// ── Live Pulse Dot ────────────────────────────────────────────────────────────

class _LivePulse extends StatefulWidget {
  @override
  State<_LivePulse> createState() => _LivePulseState();
}

class _LivePulseState extends State<_LivePulse> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))
      ..repeat(reverse: true);
    _anim = Tween<double>(begin: 0.3, end: 1.0).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      FadeTransition(
        opacity: _anim,
        child: Container(
          width: 7, height: 7,
          decoration: const BoxDecoration(color: Colors.green, shape: BoxShape.circle),
        ),
      ),
      const SizedBox(width: 4),
      const Text('Live', style: TextStyle(color: Colors.green, fontSize: 11, fontWeight: FontWeight.bold)),
    ]);
  }
}

// ── Live Route Card ───────────────────────────────────────────────────────────

class _LiveRouteCard extends StatefulWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final String cost;
  final String timeAgo;
  final VoidCallback onTap;

  const _LiveRouteCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.cost,
    required this.timeAgo,
    required this.onTap,
  });

  @override
  State<_LiveRouteCard> createState() => _LiveRouteCardState();
}

class _LiveRouteCardState extends State<_LiveRouteCard> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 120));
    _scaleAnim = Tween<double>(begin: 1.0, end: 0.96).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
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
        scale: _scaleAnim,
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppTheme.borderGlow),
            boxShadow: const [BoxShadow(color: Color(0x06000000), blurRadius: 8, offset: Offset(0, 2))],
          ),
          child: Row(children: [
            Container(
              width: 42, height: 42,
              decoration: BoxDecoration(
                color: widget.iconColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(widget.icon, color: widget.iconColor, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(widget.title, style: const TextStyle(color: AppTheme.softWhite, fontSize: 14, fontWeight: FontWeight.w600)),
              const SizedBox(height: 2),
              Text(widget.subtitle, style: const TextStyle(color: AppTheme.mutedText, fontSize: 12), overflow: TextOverflow.ellipsis),
            ])),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text(widget.cost, style: const TextStyle(color: AppTheme.accentGreen, fontSize: 14, fontWeight: FontWeight.bold)),
              const SizedBox(height: 2),
              Text(widget.timeAgo, style: const TextStyle(color: AppTheme.mutedTextDark, fontSize: 10)),
            ]),
          ]),
        ),
      ),
    );
  }
}

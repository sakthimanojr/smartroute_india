import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/api_service.dart';
import 'route_results_screen.dart';
import '../widgets/location_search_field.dart';
import '../services/location_search_service.dart';
import '../services/db_service.dart';
import '../services/location_service.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class SearchScreen extends StatefulWidget {
  final double? fromLat;
  final double? fromLng;
  final String? fromName;
  final String? toName;
  final double? toLat;
  final double? toLng;
  final String? mode;
  final bool ownVehicle;
  final String priority;
  final int passengers;
  final String luggage;
  final String vibe;
  
  const SearchScreen({
    Key? key,
    this.fromLat,
    this.fromLng,
    this.fromName,
    this.toName,
    this.toLat,
    this.toLng,
    this.mode,
    this.ownVehicle = false,
    this.priority = 'balanced',
    this.passengers = 1,
    this.luggage = 'cabin',
    this.vibe = 'default',
  }) : super(key: key);
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _fromController = TextEditingController();
  final TextEditingController _toController = TextEditingController();

  // These hold the selected lat/lng — passed to journey planner
  double? _fromLat, _fromLng;
  double? _toLat, _toLng;

  List<dynamic> _results = [];
  List<dynamic> _tips = [];
  Map<String, dynamic> _hubs = {};
  bool _loading = false;
  bool _locatingMe = false;   // GPS locate in progress
  String? _error;

  dynamic _selectedPlan;
  final MapController _mapController = MapController();

  String _selectedDate = '25 May 2026, Sun';
  String _selectedTime = 'Anytime';

  @override
  void dispose() {
    _fromController.dispose();
    _toController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    if (widget.fromLat != null &&
        widget.fromLng != null &&
        widget.toName != null) {
      _fromLat = widget.fromLat;
      _fromLng = widget.fromLng;
      _fromController.text = widget.fromName ?? 'Current Location';
      _toController.text = widget.toName!;
      _toLat = widget.toLat;
      _toLng = widget.toLng;

      if (_toLat != null && _toLng != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _search();
        });
      }
    }
  }

  void _fitMap() {
    if (!mounted) return;
    if (_fromLat != null && _toLat != null) {
      final bounds = LatLngBounds.fromPoints([
        LatLng(_fromLat!, _fromLng!),
        LatLng(_toLat!, _toLng!),
      ]);
      _mapController.fitCamera(
          CameraFit.bounds(bounds: bounds, padding: const EdgeInsets.all(50)));
    } else if (_fromLat != null) {
      _mapController.move(LatLng(_fromLat!, _fromLng!), 13);
    } else if (_toLat != null) {
      _mapController.move(LatLng(_toLat!, _toLng!), 13);
    }
  }

  // ── Locate current GPS position ───────────────────────────────────
  Future<void> _locateMe() async {
    setState(() => _locatingMe = true);
    try {
      final loc = await LocationService.getCurrentLocation();
      final lat = loc['lat'] as double;
      final lng = loc['lng'] as double;
      setState(() {
        _fromLat = lat;
        _fromLng = lng;
        _fromController.text = 'Current Location';
        _locatingMe = false;
      });
      _fitMap();
    } catch (e) {
      setState(() => _locatingMe = false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceAll('Exception: ', ''),
            style: const TextStyle(color: Colors.white),
          ),
          backgroundColor: AppTheme.errorColor,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  Future<void> _search() async {
    if (_fromController.text.trim().isEmpty || _toController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter both From and To locations')),
      );
      return;
    }

    // Default fallback coordinates if location wasn't picked from dropdown
    _fromLat ??= 13.0827;
    _fromLng ??= 80.2707;
    _toLat ??= 13.0418;
    _toLng ??= 80.2341;

    setState(() {
      _loading = true;
      _error = null;
      _results = [];
    });

    try {
      final data = await ApiService.planJourney(
        fromLat: _fromLat!,
        fromLng: _fromLng!,
        fromName: _fromController.text,
        toLat: _toLat!,
        toLng: _toLng!,
        toName: _toController.text,
        departureTime: _selectedTime == 'Anytime' ? null : _parseTo24h(_selectedTime),
        ownVehicle: widget.ownVehicle,
        priority: widget.priority,
        passengers: widget.passengers,
        luggage: widget.luggage,
        vibe: widget.vibe,
      );

      setState(() {
        _loading = false;
        if (data['success'] == true && data['data'] != null) {
          _results = data['data']['journeys'] ?? [];
          _tips = (data['data']['tips'] as List?) ?? [];
          _hubs = (data['data']['hubs'] as Map<String, dynamic>?) ?? {};
        } else {
          _results = [];
          _tips = [];
          _hubs = {};
        }
      });

      if (mounted && _results.isNotEmpty) {
        // Save the best/first route to recent searches
        try {
          final best = _results.firstWhere(
            (r) => r['badge'] == 'best' || r['best'] == true,
            orElse: () => _results.first,
          );
          final modes = (best['modes_used'] as List?)?.map((m) => m.toString()).toList() ??
              (best['modes'] as List?)?.map((m) => m.toString()).toList() ??
              [best['primary_mode']?.toString() ?? 'Route'];
          final cost = ((best['total_cost'] ?? best['cost'] ?? best['fare'] ?? 0) as num).toInt();
          final dur = ((best['total_time'] ?? best['duration_min'] ?? 0) as num).toInt();
          await DbService.saveRecentSearch(
            from: _fromController.text,
            to: _toController.text,
            modes: modes,
            cost: cost,
            durationMin: dur,
          );
        } catch (_) {}
        if (widget.ownVehicle) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => RouteResultsScreen(
                from: _fromController.text,
                to: _toController.text,
                date: _selectedDate.split(',').first,
                passengers: widget.passengers,
                results: _results,
                tips: _tips,
                hubs: _hubs,
              ),
            ),
          );
        } else {
          _showResultsBottomSheet();
        }
      } else if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('No routes found')));
      }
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
      body: SafeArea(
        child: Column(children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back,
                              color: AppTheme.softWhite),
                          onPressed: () => Navigator.pop(context),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(left: 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: const [
                                Text('Plan Your Journey',
                                    style: TextStyle(
                                        color: AppTheme.softWhite,
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold)),
                                Text('Find the best way to travel',
                                    style: TextStyle(
                                        color: AppTheme.mutedText,
                                        fontSize: 12)),
                              ],
                            ),
                          ),
                        ),
                        const Icon(Icons.notifications_none,
                            color: AppTheme.softWhite),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppTheme.borderGlow),
                      ),
                      child: Column(
                        children: [
                          // ── Locate me button ───────────────────────────────
                          GestureDetector(
                            onTap: _locatingMe ? null : _locateMe,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                              decoration: BoxDecoration(
                                color: _locatingMe
                                    ? AppTheme.accentGreen.withValues(alpha: 0.06)
                                    : AppTheme.accentGreen.withValues(alpha: 0.10),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppTheme.accentGreen.withValues(alpha: _locatingMe ? 0.3 : 0.5),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (_locatingMe)
                                    const SizedBox(
                                      width: 16, height: 16,
                                      child: CircularProgressIndicator(
                                        color: AppTheme.accentGreen,
                                        strokeWidth: 2,
                                      ),
                                    )
                                  else
                                    const Icon(Icons.my_location,
                                        color: AppTheme.accentGreen, size: 18),
                                  const SizedBox(width: 10),
                                  Text(
                                    _locatingMe ? 'Getting your location...' : 'Use my current location',
                                    style: TextStyle(
                                      color: _locatingMe ? AppTheme.mutedText : AppTheme.accentGreen,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const Spacer(),
                                  if (!_locatingMe)
                                    const Icon(Icons.gps_fixed,
                                        color: AppTheme.accentGreen, size: 14),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          // ── From field ────────────────────────────────────
                          LocationSearchField(
                            hint: 'From — enter any place, area or city',
                            controller: _fromController,
                            prefixIcon: const Icon(Icons.radio_button_checked,
                                color: Colors.green, size: 18),
                            onLocationSelected: (LocationResult result) {
                              setState(() {
                                _fromLat = result.lat;
                                _fromLng = result.lng;
                              });
                              _fitMap();
                            },
                          ),
                          const SizedBox(height: 12),
                          LocationSearchField(
                            hint: 'To — enter any place, area or city',
                            controller: _toController,
                            prefixIcon: const Icon(Icons.location_on,
                                color: Colors.red, size: 18),
                            onLocationSelected: (LocationResult result) {
                              setState(() {
                                _toLat = result.lat;
                                _toLng = result.lng;
                              });
                              _fitMap();
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: DateTime.now(),
                              firstDate: DateTime.now(),
                              lastDate:
                                  DateTime.now().add(const Duration(days: 365)),
                              builder: (context, child) {
                                return Theme(
                                  data: Theme.of(context).copyWith(
                                    colorScheme: const ColorScheme.light(
                                      primary: AppTheme.accentGreen,
                                      onPrimary: Colors.white,
                                      onSurface: AppTheme.softWhite,
                                    ),
                                  ),
                                  child: child!,
                                );
                              },
                            );
                            if (picked != null) {
                              setState(() {
                                final months = [
                                  'Jan',
                                  'Feb',
                                  'Mar',
                                  'Apr',
                                  'May',
                                  'Jun',
                                  'Jul',
                                  'Aug',
                                  'Sep',
                                  'Oct',
                                  'Nov',
                                  'Dec'
                                ];
                                final days = [
                                  'Mon',
                                  'Tue',
                                  'Wed',
                                  'Thu',
                                  'Fri',
                                  'Sat',
                                  'Sun'
                                ];
                                _selectedDate =
                                    '${picked.day} ${months[picked.month - 1]} ${picked.year}, ${days[picked.weekday - 1]}';
                              });
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppTheme.surface,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppTheme.borderGlow),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('DEPARTURE DATE',
                                        style: TextStyle(
                                            color: AppTheme.mutedTextDark,
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold)),
                                    const SizedBox(height: 4),
                                    Text(_selectedDate,
                                        style: const TextStyle(
                                            color: AppTheme.softWhite,
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold)),
                                  ],
                                ),
                                const Icon(Icons.calendar_today_outlined,
                                    color: AppTheme.mutedText, size: 20),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ]),
                    const SizedBox(height: 12),
                    Row(children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () async {
                            final picked = await showTimePicker(
                              context: context,
                              initialTime: TimeOfDay.now(),
                              builder: (context, child) {
                                return Theme(
                                  data: Theme.of(context).copyWith(
                                    colorScheme: const ColorScheme.light(
                                      primary: AppTheme.accentGreen,
                                      onPrimary: Colors.white,
                                      onSurface: AppTheme.softWhite,
                                    ),
                                  ),
                                  child: child!,
                                );
                              },
                            );
                            if (picked != null) {
                              setState(() {
                                final hr = picked.hourOfPeriod == 0
                                    ? 12
                                    : picked.hourOfPeriod;
                                final min =
                                    picked.minute.toString().padLeft(2, '0');
                                final ampm =
                                    picked.period == DayPeriod.am ? 'AM' : 'PM';
                                _selectedTime = '$hr:$min $ampm';
                              });
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppTheme.surface,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppTheme.borderGlow),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('DEPARTURE TIME',
                                        style: TextStyle(
                                            color: AppTheme.mutedTextDark,
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold)),
                                    const SizedBox(height: 4),
                                    Text(_selectedTime,
                                        style: const TextStyle(
                                            color: AppTheme.softWhite,
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold)),
                                  ],
                                ),
                                const Icon(Icons.access_time,
                                    color: AppTheme.mutedText, size: 20),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ]),
                    if (_error != null) ...[
                      Text(_error!,
                          style: const TextStyle(
                              color: Colors.redAccent,
                              fontSize: 13,
                              fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                    ],
                    Container(
                      height: 250,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppTheme.borderGlow),
                      ),
                      clipBehavior: Clip.hardEdge,
                      child: FlutterMap(
                        mapController: _mapController,
                        options: MapOptions(
                          initialCenter: const LatLng(20.5937, 78.9629),
                          initialZoom: 4,
                        ),
                        children: [
                          TileLayer(
                            urlTemplate:
                                'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                            userAgentPackageName: 'com.smartroute.india',
                          ),
                          if (_fromLat != null &&
                              _toLat != null &&
                              _results.isNotEmpty)
                            PolylineLayer(
                              polylines: [
                                Polyline(
                                  points: _getSelectedRoutePoints(),
                                  color: AppTheme.accentGreen,
                                  strokeWidth: 4,
                                  isDotted: _selectedPlan == null,
                                ),
                              ],
                            ),
                          MarkerLayer(
                            markers: [
                              if (_fromLat != null)
                                Marker(
                                  point: LatLng(_fromLat!, _fromLng!),
                                  width: 30,
                                  height: 30,
                                  child: const Icon(Icons.location_on,
                                      color: Colors.green, size: 30),
                                ),
                              if (_toLat != null)
                                Marker(
                                  point: LatLng(_toLat!, _toLng!),
                                  width: 30,
                                  height: 30,
                                  child: const Icon(Icons.location_on,
                                      color: Colors.red, size: 30),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _search,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.surface,
                              foregroundColor: AppTheme.softWhite,
                              side:
                                  const BorderSide(color: AppTheme.borderGlow),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16)),
                              elevation: 0,
                            ),
                            child: _loading
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                        color: AppTheme.softWhite,
                                        strokeWidth: 2))
                                : const Text('Search Routes',
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14)),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _selectedPlan == null
                                ? null
                                : () {
                                    Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                            builder: (_) => RouteResultsScreen(
                                                  from: _fromController.text,
                                                  to: _toController.text,
                                                  date: _selectedDate
                                                      .split(',')
                                                      .first,
                                                  passengers: widget.passengers,
                                                  results: _results,
                                                  tips: _tips,
                                                  hubs: _hubs,
                                                )));
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _selectedPlan == null
                                  ? AppTheme.surface
                                  : AppTheme.accentGreen,
                              foregroundColor: _selectedPlan == null
                                  ? AppTheme.mutedTextDark
                                  : Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16)),
                              elevation: 0,
                            ),
                            child: const Text('View Plan',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 14)),
                          ),
                        ),
                      ],
                    ),
                  ]),
            ),
          ),
        ]),
      ),
    );
  }

  void _showResultsBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
            builder: (BuildContext context, StateSetter setSheetState) {
          return Container(
            height: MediaQuery.of(context).size.height * 0.6,
            decoration: const BoxDecoration(
              color: AppTheme.background,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                    child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                            color: AppTheme.borderGlow,
                            borderRadius: BorderRadius.circular(2)))),
                const SizedBox(height: 16),
                Text('${_results.length} Routes Found',
                    style: const TextStyle(
                        color: AppTheme.softWhite,
                        fontSize: 18,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                Expanded(
                  child: ListView.builder(
                    itemCount: _results.length,
                    itemBuilder: (context, index) {
                      final plan = _results[index];
                      final isSelected = _selectedPlan == plan;
                      final duration = ((plan['total_time'] ??
                              plan['duration_min'] ??
                              0) as num)
                          .toInt();
                      final cost = ((plan['total_cost'] ??
                              plan['cost'] ??
                              plan['fare'] ??
                              0) as num)
                          .toInt();
                      final badge = plan['badge']?.toString() ??
                          (plan['best'] == true ? 'best' : '');
                      final modes = (plan['modes_used'] as List?)
                              ?.map((m) => m.toString())
                              .toList() ??
                          (plan['modes'] as List?)
                              ?.map((m) => m.toString())
                              .toList() ??
                          [plan['primary_mode']?.toString() ?? 'Unknown'];

                      return GestureDetector(
                        onTap: () {
                          setSheetState(() => _selectedPlan = plan);
                          setState(() => _selectedPlan = plan);
                        },
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppTheme.accentGreen.withOpacity(0.1)
                                : AppTheme.surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                                color: isSelected
                                    ? AppTheme.accentGreen
                                    : AppTheme.borderGlow),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        for (var m in modes) ...[
                                          Icon(_getModeIcon(m),
                                              size: 16,
                                              color: _getModeColor(m)),
                                          const SizedBox(width: 4),
                                        ],
                                        if (badge.isNotEmpty) ...[
                                          const SizedBox(width: 8),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 6, vertical: 2),
                                            decoration: BoxDecoration(
                                                color: AppTheme.accentGreen
                                                    .withOpacity(0.2),
                                                borderRadius:
                                                    BorderRadius.circular(4)),
                                            child: Text(badge.toUpperCase(),
                                                style: const TextStyle(
                                                    color: AppTheme.accentGreen,
                                                    fontSize: 10,
                                                    fontWeight:
                                                        FontWeight.bold)),
                                          ),
                                        ],
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Text('${_formatDur(duration)} • ₹$cost',
                                        style: const TextStyle(
                                            color: AppTheme.softWhite,
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold)),
                                    if (plan['scenic_score'] != null || plan['quiet_score'] != null || plan['traffic_signals_count'] != null) ...[
                                      const SizedBox(height: 6),
                                      Wrap(
                                        spacing: 6,
                                        runSpacing: 4,
                                        children: [
                                          if (plan['scenic_score'] != null)
                                            _buildVibeIndicator('🍃 Scenic: ${plan['scenic_score']}/10', const Color(0xFF4CAF50)),
                                          if (plan['quiet_score'] != null)
                                            _buildVibeIndicator('🤫 Quiet: ${plan['quiet_score']}/10', const Color(0xFF2196F3)),
                                          if (plan['traffic_signals_count'] != null)
                                            _buildVibeIndicator('🚦 Signals: ${plan['traffic_signals_count']}', const Color(0xFFFF9800)),
                                        ],
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              Icon(
                                isSelected
                                    ? Icons.check_circle
                                    : Icons.radio_button_unchecked,
                                color: isSelected
                                    ? AppTheme.accentGreen
                                    : AppTheme.mutedTextDark,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _selectedPlan == null
                        ? null
                        : () {
                            Navigator.pop(context);
                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => RouteResultsScreen(
                                          from: _fromController.text,
                                          to: _toController.text,
                                          date: _selectedDate.split(',').first,
                                          passengers: widget.passengers,
                                          results: _results,
                                          tips: _tips,
                                          hubs: _hubs,
                                        )));
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _selectedPlan == null
                          ? AppTheme.surface
                          : AppTheme.accentGreen,
                      foregroundColor: _selectedPlan == null
                          ? AppTheme.mutedTextDark
                          : Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                      elevation: 0,
                    ),
                    child: const Text('View Plan',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 15)),
                  ),
                ),
              ],
            ),
          );
        });
      },
    );
  }

  IconData _getModeIcon(String mode) {
    if (mode == 'Train') return Icons.train;
    if (mode == 'Bus') return Icons.directions_bus;
    if (mode == 'Flight') return Icons.flight;
    if (mode == 'Cab') return Icons.local_taxi;
    if (mode == 'Metro') return Icons.subway;
    return Icons.directions_walk;
  }

  Color _getModeColor(String mode) {
    if (mode == 'Train') return AppTheme.transportTrain;
    if (mode == 'Bus') return AppTheme.transportBus;
    if (mode == 'Flight') return const Color(0xFF7B61FF);
    if (mode == 'Cab') return const Color(0xFFFFB800);
    if (mode == 'Metro') return AppTheme.transportMetro;
    return AppTheme.mutedText;
  }

  String _formatDur(int m) {
    if (m < 60) return '${m}m';
    int h = m ~/ 60;
    int rem = m % 60;
    return rem > 0 ? '${h}h ${rem}m' : '${h}h';
  }

  /// Converts "8:30 AM" / "11:45 PM" → "08:30" / "23:45"
  String? _parseTo24h(String timeStr) {
    try {
      final parts = timeStr.split(' ');
      if (parts.length != 2) return null;
      final hm = parts[0].split(':');
      int h = int.parse(hm[0]);
      final int m = int.parse(hm[1]);
      final bool isPm = parts[1].toUpperCase() == 'PM';
      if (isPm && h != 12) h += 12;
      if (!isPm && h == 12) h = 0;
      return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';
    } catch (_) {
      return null;
    }
  }

  List<LatLng> _getSelectedRoutePoints() {
    final points = <LatLng>[];
    if (_selectedPlan == null || _selectedPlan['legs'] == null) {
      if (_fromLat != null && _fromLng != null && _toLat != null && _toLng != null) {
        return [LatLng(_fromLat!, _fromLng!), LatLng(_toLat!, _toLng!)];
      }
      return [];
    }

    final legs = _selectedPlan['legs'] as List;
    for (var leg in legs) {
      final streetPoints = leg['street_points'] as List?;
      if (streetPoints != null && streetPoints.isNotEmpty) {
        for (var p in streetPoints) {
          points.add(LatLng(
            (p['lat'] as num).toDouble(),
            (p['lng'] as num).toDouble(),
          ));
        }
      } else {
        final from = leg['from_coords'];
        final to = leg['to_coords'];
        if (from != null && from['lat'] != null && from['lng'] != null) {
          points.add(LatLng((from['lat'] as num).toDouble(), (from['lng'] as num).toDouble()));
        }
        if (to != null && to['lat'] != null && to['lng'] != null) {
          points.add(LatLng((to['lat'] as num).toDouble(), (to['lng'] as num).toDouble()));
        }
      }
    }
    return points;
  }

  Widget _buildVibeIndicator(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withOpacity(0.3), width: 0.5),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 9,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class RouteModel {
  final String id;
  final String from;
  final String to;
  final List<String> modes;
  final int durationMin;
  final int cost;
  final int comfort;
  final double score;
  final List<String> departures;
  final String? type;
  final String? name;
  final String? fromStation;
  final String? toStation;
  final String? departure;
  final String? arrival;

  RouteModel({
    required this.id,
    required this.from,
    required this.to,
    required this.modes,
    required this.durationMin,
    required this.cost,
    required this.comfort,
    required this.score,
    required this.departures,
    this.type,
    this.name,
    this.fromStation,
    this.toStation,
    this.departure,
    this.arrival,
  });

  factory RouteModel.fromJson(Map<String, dynamic> j) {
    return RouteModel(
      id:          j['id']          ?? '',
      from:        j['from']        ?? '',
      to:          j['to']          ?? '',
      modes:       List<String>.from(j['modes_used'] ?? j['modes'] ?? [j['primary_mode'] ?? j['type'] ?? 'Unknown']),
      durationMin: ((j['total_time'] ?? j['duration_min'] ?? 0) as num).toInt(),
      cost:        ((j['total_cost'] ?? j['cost'] ?? j['fare'] ?? 0) as num).toInt(),
      comfort:     (j['comfort'] ?? 3) as int,
      score:       (j['score'] as num?)?.toDouble() ?? 0.0,
      departures:  List<String>.from(j['departures'] ?? []),
      type:        j['type'],
      name:        j['name'],
      fromStation: j['from_station'],
      toStation:   j['to_station'],
      departure:   j['departure'],
      arrival:     j['arrival'],
    );
  }
}
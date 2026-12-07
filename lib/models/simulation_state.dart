import 'trip_status.dart';

class SimulationState {
  String origin;
  String destination;
  Set<String> blockedRoads;
  Map<String, String> trafficLights;
  int cycleCount;
  TripStatus status;
  List<String> tripRoute;
  int position;
  List<String> traversed;
  int accumulatedCost;
  int tripCost;
  bool recorded;

  SimulationState({
    required this.origin,
    required this.destination,
    required this.blockedRoads,
    required this.trafficLights,
    this.cycleCount = 0,
    this.status = TripStatus.pronta,
    this.tripRoute = const [],
    this.position = 0,
    this.traversed = const [],
    this.accumulatedCost = 0,
    this.tripCost = 0,
    this.recorded = false,
  });

  String? get vehicleAt => tripRoute.isEmpty ? null : tripRoute[position];

  Map<String, dynamic> toJson() => {
        'origin': origin,
        'destination': destination,
        'blockedRoads': blockedRoads.toList(),
        'trafficLights': trafficLights,
        'cycleCount': cycleCount,
        'status': status.label,
        'tripRoute': tripRoute,
        'position': position,
        'traversed': traversed,
        'accumulatedCost': accumulatedCost,
        'tripCost': tripCost,
        'recorded': recorded,
      };

  factory SimulationState.fromJson(Map<String, dynamic> json) {
    return SimulationState(
      origin: json['origin'] as String,
      destination: json['destination'] as String,
      blockedRoads:
          (json['blockedRoads'] as List).map((e) => e as String).toSet(),
      trafficLights: (json['trafficLights'] as Map<String, dynamic>)
          .map((k, v) => MapEntry(k, v as String)),
      cycleCount: json['cycleCount'] as int,
      status: TripStatus.fromLabel(json['status'] as String),
      tripRoute: (json['tripRoute'] as List).map((e) => e as String).toList(),
      position: json['position'] as int,
      traversed: (json['traversed'] as List).map((e) => e as String).toList(),
      accumulatedCost: json['accumulatedCost'] as int,
      tripCost: json['tripCost'] as int,
      recorded: json['recorded'] as bool,
    );
  }
}

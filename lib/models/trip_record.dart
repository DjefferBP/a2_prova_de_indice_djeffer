class TripRecord {
  final String origin;
  final String destination;
  final List<String> traversed;
  final int cost;
  final DateTime dateTime;

  const TripRecord({
    required this.origin,
    required this.destination,
    required this.traversed,
    required this.cost,
    required this.dateTime,
  });

  Map<String, dynamic> toJson() => {
        'origin': origin,
        'destination': destination,
        'traversed': traversed,
        'cost': cost,
        'dateTime': dateTime.toIso8601String(),
      };

  factory TripRecord.fromJson(Map<String, dynamic> json) => TripRecord(
        origin: json['origin'] as String,
        destination: json['destination'] as String,
        traversed: (json['traversed'] as List).map((e) => e as String).toList(),
        cost: json['cost'] as int,
        dateTime: DateTime.parse(json['dateTime'] as String),
      );
}
